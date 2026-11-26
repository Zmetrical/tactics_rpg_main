extends RefCounted

const Ability = preload("res://scripts/battle/ability.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Energy = preload("res://scripts/battle/energy.gd")
const Grid = preload("res://scripts/battle/grid.gd")

enum Side { PLAYER, ENEMY }
## Which kind of status an attacker is applying. Values match Ability.DamageType.
enum StatusCategory { PHYSICAL, MAGICAL }
enum StatusTier { NONE, WEAKENED, CRIPPLED, BROKEN }

var data: UnitData
var unit_name: String
var side: int
var cell: Vector2i
var height: int = 0
## Tile direction (a unit step) this unit faces. ZERO = not set yet. Flanking reads it.
var facing: Vector2i = Vector2i.ZERO
var max_hp: int
var hp: int
## Spec names for Core Health. Aliases of max_hp / hp so the HUD and existing code keep working.
var max_core_health: int:
	get: return max_hp
	set(value): max_hp = value
var current_core_health: int:
	get: return hp
	set(value): hp = value
## Armor (physical) and Barrier (magic): resistance in points, UnitData + class + worn gear. resist_points adds what
## is on it right now; resistance turns that into the cut (docs/decisions/combat/2026-11-13-armor-barrier-as-resistance.md).
var physical_armor: int = 0
var magic_barrier: int = 0
var _gear_physical_armor: int = 0
var _gear_magic_barrier: int = 0
var _class_physical_armor := 0   # the class baseline inside the totals
var _class_magic_barrier := 0
## Points Weakened took off this fight (negative).
var armor_delta: int = 0
var barrier_delta: int = 0
## Armor Up / Barrier Up: the points of the one buff of each type on it (STATUS_ARMOR_UP / STATUS_BARRIER_UP keep the turns).
var armor_buff: int = 0
var barrier_buff: int = 0
## Impact trackers: progress toward the next stack. Cleared when this unit starts its turn.
var physical_impact_pool: float = 0.0
var magic_impact_pool: float = 0.0
var armor_shred_stacks: int = 0
## Phantom Tide: HP shown greyed on the bar. Not real HP: it turns real if the unit hits an enemy on its next turn, else it is lost.
var phantom_hp: int = 0
## Set when a turn begins with Phantom Health, so only that turn can shatter it.
var phantom_armed := false
var fracture_stacks: int = 0
## Gained a stack of that type since its own turn last began. Unfed stacks are lost when the next turn begins.
var shred_fed := false
var fracture_fed := false
## Reactions: it has reacted since its own turn began, and it is reacting right now (only instants are usable).
var reacted := false
var reacting := false
## What the reaction under way may cast (instant_fits).
var react_defending := false
var react_physical := false
## The Sentinel's guards, set on its turn and kept until its next turn starts: &"burden" -> range (Shared Burden),
## &"wall" -> swaps left (Shield Wall), &"vigil" -> [ally, reach] (Vigil), &"watch" -> free opportunity attacks left (Watchful Guard).
var guards: Dictionary = {}
## The window a reaction under way answers: &"" for a stack window, &"hit" for a hit (Counter Cut, Reprisal). Its attacker.
var react_kind: StringName = &""
var react_attacker: Object = null   # a Unit; this script can not name its own class
## Earned its one pip this turn.
var earned_energy := false
## The AI took an action this turn: a further one must leave the AP for a reaction.
var acted := false
## Tier 2/3 effects currently on this unit: effect id (StringName) -> turns remaining.
var statuses: Dictionary = {}
## What its items remember in this fight, never on the shared Item: uses spent, charges, hit counts, an active still running (ItemEffects).
var item_state: Dictionary = {}
## What item_state forgets when this unit's turn begins: this turn's or this round's "first" flags and what its actives keep going until then.
const TURN_STATE: Array[StringName] = [&"rally_ap", &"haste", &"lifesteal_mult", &"hit_taken", &"shred_hit", &"free_opp", &"tier_up_used",
		# WeaponVariants: this turn's walk, firsts, a lit Ember Edge, and what a drop gave until the turn ends
		&"walked", &"fury_first", &"sunder_first", &"ember", &"ember_used", &"attacked", &"reap_move", &"reap_reach", &"reap_xbow_used",
		&"reap_ap", &"surge_lit", &"anvil_used", &"grudge_used", &"rampart_spent", &"spited", &"gate_shot",
		&"windstep", &"windstep_used", &"torment_first", &"overflow_move", &"schools_used",
		&"horn_first", &"sand_first", &"lantern_used", &"courier_move_now", &"ap_given", &"no_walk", &"turned", &"exploit_used",
		# The Skirmisher: Stride (tiles walked), Spread (enemies hit), a refund used, ticks gained from tempo skills
		&"stride", &"spread", &"prey_used", &"ticks_gained",
		# The Pathfinder: its Trail (tiles walked this turn, kept until its next) and the ally it is Closing In on
		&"trail", &"closing_in", &"momentum_move_now",
		# The Pyromancer: who marked it with Contagion, until its next turn
		&"contagion"]
## The passives of what it wears in Primary and Main (ItemEffects.passive). Kept here because the AI asks thousands of times a turn.
var item_passives: Array = []
var _fight: WeakRef = null   # Battle, for the auras around it. Weak: a Battle holds its Units.
## Stun costs this unit AP instead of its turn (the boss: EncounterBuilder.scale_enemy).
var stun_resist := false
## Attacked with a Dagger this turn: walking away draws no opportunity attack.
var free_walk := false
var standing_on: StringName = &""   # the surface under it; Battle keeps it current, Rules reads it
var _scene_actions: Array[Ability] = []
var title := ""   # the class name beside a person's name
var down_turns := 0
var is_crystal := false
var ac: int
const GEAR_STATS: Array[StringName] = [&"move_bonus", &"jump_bonus", &"spd_bonus", &"memory_bonus", &"hp_bonus", &"damage_flat",
		&"ap_max_bonus", &"charge_bonus"]
const MIN_MOVE := 1
const MIN_SPD := 1
var _gear_stats := {}
var _uncapped_move := 0     # before the floor, so a cursed -Move comes back exactly
var _uncapped_spd := 0
var _uncapped_hp := 0
var _track_gear_caps := false
var gear_damage := 0
## Gear to-hit (percent points) and crit range (a d20 of 20 - this crits), set by _sync_gear_stats.
var gear_accuracy := 0
var gear_crit_range := 0
var _gear_mods: Array[int] = [0, 0, 0, 0, 0]
var _gear_ac := 0
var gear_ap_max := 0.0
var gear_charge := 0.0
var armor_type: int = 0   # Weapons.Armor; set by class, not by what is worn
var prof: int
var spd: int
var move_range: int
var jump: int
var mods: Array[int] = []
var abilities: Array[Ability] = []
## Paper-doll gear. Worn weapons put their attack at the front of `abilities`; changing gear
## rebuilds the list on its own.
var equipment := Equipment.new()
var _innate_abilities: Array[Ability] = []   # every skill / spell this unit has learned
var _memorized: Array[Ability] = []          # the learned subset in memory slots; only these are usable
## Ability -> own turns left before it is ready again. Missing key = ready.
var cooldowns: Dictionary = {}
## Memory slots. Each memorized skill / spell takes its `memory_cost` (1-3) of them. Weapon attacks do not count.
var skill_slots: int = Tuning.DEFAULT_SKILL_SLOTS
## Discipline id -> rank. Gates learning SkillDefs (see can_learn). Starts from UnitData.discipline_ranks.
var discipline_ranks: Dictionary = {}

var ct: int = 0
## Action Points: attacks, walking and bonus actions spend them, +AP_REGEN at the start of this unit's turn.
## Starts at 0, so a unit's first turn begins with AP_REGEN.
var ap: float = 0.0
## What it held when this turn's regen came in: where the HUD's refill starts from.
var ap_before_turn: float = 0.0
var max_ap: float = Tuning.AP_MAX
## Part of a tile's worth of walking already paid for this turn. Gone when the turn ends.
var stride := 0.0
## Walked, dashed or jumped this turn: a Crossbow can't fire.
var moved := false
var dashed := false
## Energy this unit made, oldest first (Energy.Type), and one pip passed to it (-1 = none), which can be spent but not passed on.
var battery: Array[int] = []
var borrowed := -1
var energy_type: int = Energy.Type.COMBAT
## Pips hostile hits have taken from this unit since its own turn began. At YIELD_MAX it is Drained.
var yielded := 0

func _init(p_data: UnitData, p_side: int, p_cell: Vector2i) -> void:
	data = p_data
	unit_name = p_data.display_name
	side = p_side
	cell = p_cell
	max_hp = p_data.max_hp
	hp = p_data.max_hp
	ac = p_data.ac
	armor_type = p_data.armor_type
	energy_type = Energy.of_data(p_data)
	physical_armor = p_data.physical_armor
	magic_barrier = p_data.magic_barrier
	prof = p_data.prof
	spd = p_data.spd
	move_range = p_data.move
	jump = p_data.jump
	_uncapped_move = move_range
	_uncapped_spd = spd
	_uncapped_hp = max_hp
	_track_gear_caps = true
	if p_data.skill_slots >= 0:
		skill_slots = p_data.skill_slots
	mods = [p_data.str_mod, p_data.dex_mod, p_data.con_mod, p_data.int_mod, p_data.wis_mod]
	_innate_abilities.assign(p_data.abilities)
	# Starting skills begin memorized, in order, for as long as their memory cost still fits.
	for a in _innate_abilities:
		if a.memory_cost <= skill_slots_free():
			_memorized.append(a)
	discipline_ranks = p_data.discipline_ranks.duplicate()
	for id in p_data.skill_ids:
		learn(SkillCatalog.by_id(id))
	for item in p_data.starting_equipment:
		equipment.try_equip(item)
	equipment.slot_changed.connect(_on_equipment_changed)
	_sync_gear_defense()
	_sync_gear_stats()
	_rebuild_abilities()

## Adds a spell or skill that stays no matter what is equipped. Returns false (and learns nothing)
## when its requirements aren't met. Already known = true. Learning is not capped by memory slots:
## the new skill is memorized right away if enough slots are free, otherwise it is only learned (and can't be used).
func learn(a: Ability) -> bool:
	if a == null:   # a cut skill's id in old data (SkillCatalog.RENAMED)
		return false
	if _innate_abilities.has(a):
		return true
	if learn_block_reason(a) != "":
		return false
	_innate_abilities.append(a)
	if a.memory_cost <= skill_slots_free():
		_memorized.append(a)
	_rebuild_abilities()
	return true

# --- Disciplines ---------------------------------------------------------------

func discipline_rank(id: StringName) -> int:
	return int(discipline_ranks.get(id, 0))

## Sets the rank outright (training, level-up, tests). Negative clamps to 0.
func set_discipline_rank(id: StringName, rank: int) -> void:
	if rank <= 0:
		discipline_ranks.erase(id)
	else:
		discipline_ranks[id] = rank

## Why `a` can't be learned right now, or "" when it can. Plain abilities and spells have no requirement.
## A SkillDef needs its discipline rank. Slots don't matter here, only memorizing is slot-limited.
func learn_block_reason(a: Ability) -> String:
	if _innate_abilities.has(a):
		return ""
	var owner_name: Variant = a.get("personal_to")
	if owner_name != null and owner_name != "" and owner_name != unit_name:
		return "%s is %s's own." % [a.display_name, owner_name]
	if a.has_method("all_requirements"):
		var reqs: Dictionary = a.call("all_requirements")
		for d: StringName in reqs:
			if discipline_rank(d) < int(reqs[d]):
				return "%s needs %d %s (has %d)." % [a.display_name, int(reqs[d]), Discipline.display_name(d), discipline_rank(d)]
	return ""

func can_learn(a: Ability) -> bool:
	return learn_block_reason(a) == ""

func knows(a: Ability) -> bool:
	return _innate_abilities.has(a)

## Everything learned, memorized or not, in the order it was learned.
func learned_skills() -> Array[Ability]:
	return _innate_abilities.duplicate()

## The learned skills currently in memory slots (the ones the hotbar and AI can use).
func memorized_skills() -> Array[Ability]:
	return _memorized.duplicate()

func is_memorized(a: Ability) -> bool:
	return _memorized.has(a)

## Puts a learned skill into memory. False when it isn't learned or too few slots are free for its memory cost.
## Already memorized = true.
func memorize(a: Ability) -> bool:
	if _memorized.has(a):
		return true
	if not _innate_abilities.has(a) or a.memory_cost > skill_slots_free():
		return false
	_memorized.append(a)
	_rebuild_abilities()
	return true

## Takes a skill out of memory (it stays learned). False when it wasn't memorized.
func unmemorize(a: Ability) -> bool:
	if not _memorized.has(a):
		return false
	_memorized.erase(a)
	_rebuild_abilities()
	return true

## Memory slots taken: the sum of the memorized skills' memory costs.
func skill_slots_used() -> int:
	var total := 0
	for a in _memorized:
		total += a.memory_cost
	return total

func skill_slots_free() -> int:
	return maxi(skill_slots - skill_slots_used(), 0)

func cooldown_left(a: Ability) -> int:
	return int(cooldowns.get(root_of(a), 0))

## The ability a tiered copy was made from (SkillDef.at_tier), else `a`. Cooldowns and memory belong to it.
static func root_of(a: Ability) -> Ability:
	var src: Variant = a.get("tier_source") if a != null else null
	return src if src != null else a

func on_cooldown(a: Ability) -> bool:
	return cooldown_left(a) > 0

## Worn weapon attacks first (so the AI and the command menu lead with them), then innate extras.
## The weapon behind `a`: the Primary item granting it, else whatever is in Primary, else null.
func weapon_for(a: Ability) -> Item:
	var primary: Item = equipment.get_item(Equipment.Slot.PRIMARY)
	return primary

## False when `a` is a skill that needs a weapon type this unit isn't holding. It stays memorized.
func has_weapon_for(a: Ability) -> bool:
	var needs: Variant = a.get("required_weapons")
	if needs == null or (needs as Array).is_empty():
		return true
	var weapon := weapon_for(a)
	return weapon != null and (needs as Array).has(weapon.weapon_type)

## A scene object's action while this unit stands beside it (Battle._refresh_scene_action).
func set_scene_actions(list: Array[Ability]) -> void:
	_scene_actions = list
	_rebuild_abilities()

## The fight it is in: Battle sets this. Null outside one, where no aura reaches it.
func set_fight(battle: Object) -> void:
	_fight = weakref(battle)

## Restrained I, or Snared (which is Restrained I and more).
func is_restrained() -> bool:
	return has_status(&"restrained") or status_in(&"snared") != &""

## A weapon attack, or a skill that swings the weapon (Disarmed).
func uses_weapon(a: Ability) -> bool:
	if a == null:
		return false
	if a.get("weapon_dice") == true:
		return true
	var needs: Variant = a.get("required_weapons")
	if needs != null and not (needs as Array).is_empty():
		return true
	var w := weapon_for(a)
	return w != null and w.ability == a

## Grapple: the Thornweaver holding this unit, while its guard lasts. Untyped: this script can't name its own class.
func grappled_by():
	var by: Variant = item_state.get(&"grappled_by")
	if by == null or not is_instance_valid(by) or not by.is_alive():
		return null
	var hold: Variant = by.guards.get(&"grapple")
	return by if hold is Array and hold[0] == self else null

func fight() -> Object:
	return _fight.get_ref() if _fight != null else null

func _rebuild_abilities() -> void:
	item_passives = equipment.active_passives()
	abilities.clear()
	abilities.append_array(_scene_actions)
	for a in equipment.granted_abilities():
		if not abilities.has(a):
			abilities.append(a)
	for a in _memorized:
		if not abilities.has(a) and has_weapon_for(a):
			abilities.append(a)
	# Last, so skills keep their places when an item comes and goes.
	for a in equipment.item_actives():
		if not abilities.has(a):
			abilities.append(a)

func _on_equipment_changed(_slot: int) -> void:
	_rebuild_abilities()
	_sync_gear_defense()
	_sync_gear_stats()

## Moves stats by what changed in worn gear, as _sync_gear_defense does, so class and level values underneath stay put.
func _sync_gear_stats() -> void:
	var now := {}
	for field: StringName in GEAR_STATS:
		now[field] = equipment.total_defense(field)
	var old := _gear_stats
	_gear_stats = now
	var delta := func(field: StringName) -> float: return float(now[field]) - float(old.get(field, 0.0))
	_uncapped_move += roundi(delta.call(&"move_bonus"))
	_uncapped_spd += roundi(delta.call(&"spd_bonus"))
	_uncapped_hp += roundi(delta.call(&"hp_bonus"))
	if _track_gear_caps:
		move_range = maxi(_uncapped_move, MIN_MOVE)
		spd = maxi(_uncapped_spd, MIN_SPD)
		max_hp = maxi(_uncapped_hp, 1)
		hp = clampi(hp, mini(hp, 1), max_hp)
	jump = maxi(jump + roundi(delta.call(&"jump_bonus")), 0)
	var ac_now := equipment.total_ac_bonus()
	ac += ac_now - _gear_ac
	_gear_ac = ac_now
	for i in mods.size():
		var stat_now := equipment.total_stat_bonus(i)
		mods[i] += stat_now - _gear_mods[i]
		_gear_mods[i] = stat_now
	gear_accuracy = roundi(equipment.total_defense(&"accuracy_bonus"))
	gear_crit_range = roundi(equipment.total_defense(&"crit_range"))
	skill_slots = maxi(skill_slots + roundi(delta.call(&"memory_bonus")), 0)
	gear_damage = roundi(now[&"damage_flat"])
	gear_ap_max = now[&"ap_max_bonus"]
	max_ap = maxf(Tuning.AP_MAX + gear_ap_max, Tuning.AP_ATTACK_COST)
	gear_charge = now[&"charge_bonus"]

## Sets the class Armor / Barrier baseline underneath gear: called once when a member's unit is built.
func set_class_pools(armor: int, barrier: int) -> void:
	physical_armor += armor - _class_physical_armor
	magic_barrier += barrier - _class_magic_barrier
	_class_physical_armor = armor
	_class_magic_barrier = barrier

## Sets class move underneath worn gear (Classes.apply_to_unit).
func set_base_move(value: int) -> void:
	_uncapped_move = value + roundi(float(_gear_stats.get(&"move_bonus", 0.0)))
	move_range = maxi(_uncapped_move, MIN_MOVE)

## Ticks a charged ability takes for this unit: its gear can shorten the wait.
func charge_ticks_for(a: Ability) -> int:
	return maxi(ceili(a.charge_ticks() * (1.0 - gear_charge - WeaponVariants.charge_bonus(self))), 1) if a.is_charged() else 0

## A new fight: gear points brought up to date, and the last fight's Weakened gone.
func refill_defense() -> void:
	_sync_gear_defense()
	armor_delta = 0
	barrier_delta = 0

## Worn gear moves Armor and Barrier by what it adds.
func _sync_gear_defense() -> void:
	var new_physical_armor := roundi(equipment.total_defense(&"physical_armor"))
	var new_magic_barrier := roundi(equipment.total_defense(&"magic_barrier"))
	physical_armor += new_physical_armor - _gear_physical_armor
	magic_barrier += new_magic_barrier - _gear_magic_barrier
	_gear_physical_armor = new_physical_armor
	_gear_magic_barrier = new_magic_barrier

## Turns toward `target` along the longer axis.
func face_toward(target: Vector2i) -> void:
	var d := target - cell
	if d == Vector2i.ZERO:
		return
	turn_to(Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y)))

## Whether this unit faces `cell`: the tile lies in the half of the board in front of it.
func faces(cell_to: Vector2i) -> bool:
	var d := cell_to - cell
	return facing != Vector2i.ZERO and d.x * facing.x + d.y * facing.y > 0

## Every turn a unit makes, walking or attacking. Stiff Neck I lets it turn once on its turn, Stiff Neck II not at all.
func turn_to(dir: Vector2i) -> void:
	if dir == facing or dir == Vector2i.ZERO:
		return
	if status_in(&"transfixed") == &"transfixed_2":
		return   # Transfixed II: it can't turn away
	statuses.erase(Tuning.STATUS_BLINDED)   # turning away ends Blinded
	match status_tier_in(&"stiff_neck"):
		2:
			return
		1:
			if item_state.has(&"turned"):
				return
			item_state[&"turned"] = true
	facing = dir

func has_status(id: StringName) -> bool:
	return int(statuses.get(id, 0)) > 0

## The one way a status lands from outside. A longer one already there stays. False when Still turned a bad one away.
## Dragging pushes its next turn back at once: CT for the ticks it names.
## A tiered status (Tuning.STATUS_FAMILY) never stacks with itself: the same or a lower tier of its family does nothing,
## turns included, and a higher tier replaces the lower one. A boss gets Tuning.BOSS_VERSION of a tier 3 status.
func add_status(id: StringName, turns: int) -> bool:
	if has_status(Tuning.STATUS_STILL) and Tuning.BAD_STATUSES.has(id):
		return false
	if has_status(Tuning.STATUS_WARD_SEED) and Tuning.BAD_STATUSES.has(id) and Tuning.status_tier_any(id) == 1:
		return false   # Ward Seed: no tier I bad status
	if stun_resist:
		id = Tuning.BOSS_VERSION.get(id, id)
	var family := Tuning.status_family(id)
	if family != &"":
		var held := status_in(family)
		if held != &"" and Tuning.status_tier(held) >= Tuning.status_tier(id):
			return false
		if held != &"":
			statuses.erase(held)
		statuses[id] = turns
		if family == &"dragging":
			ct -= int(Tuning.DRAG_TICKS[id]) * spd - (int(Tuning.DRAG_TICKS[held]) * spd if held != &"" else 0)
		return true
	statuses[id] = maxi(int(statuses.get(id, 0)), turns)
	return true

## The status of `family` this unit has (Tuning.STATUS_FAMILY), or &"" when it has none.
func status_in(family: StringName) -> StringName:
	for id: StringName in statuses.keys():
		if int(statuses[id]) > 0 and Tuning.status_family(id) == family:
			return id
	return &""

## The tier of `family` this unit has, 0 when it has none.
func status_tier_in(family: StringName) -> int:
	return Tuning.status_tier(status_in(family))

func is_alive() -> bool:
	return hp > 0

## Fallen but not gone: holds its tile and counts down. Can't act.
func is_down() -> bool:
	return down_turns > 0

func go_down(turns: int) -> void:
	down_turns = turns
	WeaponVariants.on_down(self)

func stand_up(new_hp: int) -> void:
	down_turns = 0
	hp = new_hp

func mod(stat: int) -> int:
	var value := mods[stat]
	for id: StringName in Tuning.BUFF_MODS:
		if has_status(id):
			value += int(Tuning.BUFF_MODS[id].get(stat, 0))
	return mini(value, Tuning.MOD_MAX)   # power budget

## Phase 1. Order: (1) Armor (physical) or Barrier (magic) cut the hit, DEX Pierce / INT Magic Pen add damage on top,
## (2) threshold accumulation, (3) stack generation. Returns a report for the log/HUD.
## `attacker` (optional) brings its STR Shred bonus, DEX Pierce and INT Magic Pen into it.
## `no_stacks`: an item made this one hit add none. Damage still lands.
## `cut_by`: the type whose points cut it, when not its own (Sandblast: Armor; Hardwater: Barrier). -1 = its own type.
func take_damage(amount: int, type: int = Ability.DamageType.PHYSICAL, attacker = null, no_stacks := false, cut_by := -1) -> Dictionary:  # attacker is a Unit (untyped: a script can't name itself as a type)
	var report := {"incoming": amount, "after_resistance": 0, "to_core": 0, "cut": 0, "stacks_gained": 0, "pierced": 0, "crossed": 0, "new_mark": 0}
	if amount <= 0 or not is_alive():
		return report
	var physical := type == Ability.DamageType.PHYSICAL

	# 1. The points cut it; Pierce / Magic Pen add what they can't cut.
	var by_armor := physical if cut_by < 0 else cut_by == Ability.DamageType.PHYSICAL
	var dealt := amount
	if Tuning.APPLY_RESISTANCE_IN_TAKE_DAMAGE:
		dealt = maxi(roundi(amount * (1.0 - resistance(by_armor))), 0)
	var pierced := pierced_amount(attacker, amount, type)
	report["cut"] = maxi(amount - dealt, 0)
	dealt += pierced
	report["after_resistance"] = dealt
	hp = maxi(hp - dealt, 0)
	report["to_core"] = dealt
	report["pierced"] = pierced

	# 2. Accumulate. A Still unit takes in nothing.
	var impact := float(dealt)
	if attacker != null and physical:
		impact *= 1.0 + attacker.shred_bonus()
	impact *= 1.0 - resolve()
	if has_status(Tuning.STATUS_STILL) or no_stacks:
		impact = 0.0
	if physical:
		physical_impact_pool += impact
	else:
		magic_impact_pool += impact

	# 3. Stacks: 1 per full threshold in the pool; the remainder stays until the
	# unit's next turn starts. Thresholds are consumed even when the cap swallows the stack.
	var threshold := clampf(max_hp * Tuning.THRESHOLD_FRACTION, Tuning.STACK_IMPACT_MIN, Tuning.STACK_IMPACT_MAX)
	if not physical:
		threshold *= 1.0 + fracture_threshold_bonus()
	if threshold > 0.0:
		var pool := physical_impact_pool if physical else magic_impact_pool
		var full := floori(pool / threshold + Tuning.THRESHOLD_EPSILON)
		if full > 0:
			pool = maxf(pool - full * threshold, 0.0)
			var before := armor_shred_stacks if physical else fracture_stacks
			var after := mini(before + full, Tuning.MAX_STACKS)
			if physical:
				armor_shred_stacks = after
				physical_impact_pool = pool
				shred_fed = true
			else:
				fracture_stacks = after
				magic_impact_pool = pool
				fracture_fed = true
			report["stacks_gained"] = after - before
			for mark: int in [Tuning.TIER3_STACK_COST, Tuning.TIER2_STACK_COST]:
				if before < mark and after >= mark:
					report["new_mark"] = mark
					break
	# Any hit that leaves it at Tier 2 or above opens a reaction window (Battle._note_crossing).
	var stacks_now := armor_shred_stacks if physical else fracture_stacks
	if dealt > 0 and stacks_now >= Tuning.TIER2_STACK_COST:
		report["crossed"] = stacks_now
	return report

## Armor (physical) or Barrier (magic) points right now: its own, Weakened, its buff, the strongest aura around it, Guarded,
## Rusted and Dented.
func resist_points(physical: bool) -> int:
	var value := (physical_armor + armor_delta) if physical else (magic_barrier + barrier_delta)
	value += defense_buff(physical)
	value += roundi(ItemEffects.aura_amount(fight(), self, &"aura_physical_resist" if physical else &"aura_magic_resist"))
	if has_status(Tuning.STATUS_GUARDED):
		value += Tuning.GUARDED_POINTS
	if physical and has_status(Tuning.STATUS_RUSTED):
		value -= roundi(float(item_state.get(&"rust", 0.0)))
	if physical and has_status(Tuning.STATUS_DENTED):
		value -= Tuning.DENTED_POINTS
	return value

## Points under its own Armor or Barrier right now (Weakened, Rusted, Dented). Seam Strike reads it.
func resist_lost(physical: bool) -> int:
	return maxi((physical_armor if physical else magic_barrier) - resist_points(physical), 0)

## The cut its points make on a hit, as a fraction.
func resistance(physical: bool) -> float:
	return cut_for(resist_points(physical))

## A / (A + K), or A / (K - A) for negative points (more damage), within the caps.
static func cut_for(points: int) -> float:
	var a := float(points)
	var cut := a / (a + Tuning.RESIST_K) if a >= 0.0 else a / (Tuning.RESIST_K - a)
	return clampf(cut, Tuning.RESISTANCE_MIN, Tuning.RESISTANCE_MAX)

## The Armor Up / Barrier Up points on it now (0 once it ran out).
func defense_buff(physical: bool) -> int:
	if physical:
		return armor_buff if has_status(Tuning.STATUS_ARMOR_UP) else 0
	return barrier_buff if has_status(Tuning.STATUS_BARRIER_UP) else 0

## Armor Up / Barrier Up: one of each. A higher buff replaces the one on it, an equal one refreshes its turns, a lower one
## does nothing. Returns how many points it rose by.
func add_defense_buff(physical: bool, points: int, turns: int = Tuning.DEFENSE_BUFF_TURNS) -> int:
	if points <= 0 or not is_alive():
		return 0
	var had := defense_buff(physical)
	if points < had:
		return 0
	var id := Tuning.STATUS_ARMOR_UP if physical else Tuning.STATUS_BARRIER_UP
	statuses[id] = maxi(int(statuses.get(id, 0)), turns) if points == had else turns
	if physical:
		armor_buff = points
	else:
		barrier_buff = points
	return points - had

## An item adds Armor Shred directly. Still turns it away.
func add_shred(stacks: int) -> void:
	if has_status(Tuning.STATUS_STILL) or stacks <= 0:
		return
	armor_shred_stacks = mini(armor_shred_stacks + stacks, Tuning.MAX_STACKS)
	shred_fed = true

# --- Stat effects (values in combat_tuning.gd) -----------------------------
## STR: extra physical impact fed to Armor Shred by this unit's hits (0.2 = +20%).
func shred_bonus() -> float:
	return maxi(mod(Ability.Stat.STR), 0) * Tuning.SHRED_PER_STR

## DEX / INT: fraction of this unit's physical / magical damage that skips the defense pool.
func pierce_fraction(type: int) -> float:
	var physical := type == Ability.DamageType.PHYSICAL
	var raw := maxi(mod(Ability.Stat.DEX), 0) * Tuning.PIERCE_PER_DEX if physical else maxi(mod(Ability.Stat.INT), 0) * Tuning.MAGIC_PEN_PER_INT
	return minf(raw, Tuning.PEN_MAX)

## DEX Pierce / INT Magic Pen: bonus damage on top of `amount` that Armor and Barrier never cut. 0 for a null attacker.
func pierced_amount(attacker, amount: int, type: int) -> int:  # attacker: Unit or null
	if attacker == null:
		return 0
	return mini(floori(amount * attacker.pierce_fraction(type)), amount)

## WIS: fraction of incoming impact this unit shrugs off.
func resolve() -> float:
	return minf(maxi(mod(Ability.Stat.WIS), 0) * Tuning.RESOLVE_PER_WIS, Tuning.RESOLVE_MAX)

## CON: extra magical impact needed per Fracture stack (0.16 = +16%).
func fracture_threshold_bonus() -> float:
	return minf(maxi(mod(Ability.Stat.CON), 0) * Tuning.FRACTURE_THRESHOLD_PER_CON, Tuning.FRACTURE_THRESHOLD_BONUS_MAX)

## The tier a skill that consumes stacks would land on this unit right now.
func status_tier_for(category: int) -> int:
	var stacks := armor_shred_stacks if category == StatusCategory.PHYSICAL else fracture_stacks
	if stacks >= Tuning.TIER3_STACK_COST:
		return StatusTier.BROKEN
	if stacks >= Tuning.TIER2_STACK_COST:
		return StatusTier.CRIPPLED
	return StatusTier.WEAKENED

## Phase 2. Called on the TARGET. Evaluates Broken -> Crippled -> Weakened and stops at the first
## tier that applies. Returns {tier, effect, stacks_consumed, resistance_delta}.
func apply_cascading_status(category: int) -> Dictionary:
	var physical := category == StatusCategory.PHYSICAL
	var stacks := armor_shred_stacks if physical else fracture_stacks
	var result := {"tier": StatusTier.NONE, "effect": &"", "stacks_consumed": 0, "resistance_delta": 0.0}

	# Tier 3 Broken: the stack check. Ignores the defense pool entirely.
	if stacks >= Tuning.TIER3_STACK_COST:
		if physical:
			armor_shred_stacks -= Tuning.TIER3_STACK_COST
		else:
			fracture_stacks -= Tuning.TIER3_STACK_COST
		var effect: StringName = Tuning.EFFECT_TIER3[category]
		statuses[effect] = Tuning.TIER3_TURNS
		result["tier"] = StatusTier.BROKEN
		result["effect"] = effect
		result["stacks_consumed"] = Tuning.TIER3_STACK_COST
		return result

	# Tier 2 Crippled: enough stacks (but not enough for Broken).
	if stacks >= Tuning.TIER2_STACK_COST:
		if physical:
			armor_shred_stacks -= Tuning.TIER2_STACK_COST
		else:
			fracture_stacks -= Tuning.TIER2_STACK_COST
		var effect: StringName = Tuning.EFFECT_TIER2[category]
		statuses[effect] = Tuning.TIER2_TURNS
		result["tier"] = StatusTier.CRIPPLED
		result["effect"] = effect
		result["stacks_consumed"] = Tuning.TIER2_STACK_COST
		return result

	# Tier 1 Weakened: guaranteed fallback. Strips the OPPOSITE type's points to reward hybrid parties.
	var old_value := resistance(not physical)
	if physical:
		barrier_delta -= Tuning.WEAKENED_POINTS
	else:
		armor_delta -= Tuning.WEAKENED_POINTS
	result["tier"] = StatusTier.WEAKENED
	result["effect"] = &"weakened"
	result["resistance_delta"] = resistance(not physical) - old_value
	return result

## Turn start: +AP_REGEN, the walk starts over, Drained clears.
func start_turn() -> void:
	# Unfinished Armor Shred / Fracture progress (less than one full threshold) does not survive
	# into the unit's own turn. Earned stacks stay only if that type gained one since the last turn.
	physical_impact_pool = 0.0
	magic_impact_pool = 0.0
	guards.clear()   # the Sentinel's guards last until its next turn
	if not shred_fed:
		armor_shred_stacks = 0
	if not fracture_fed:
		fracture_stacks = 0
	shred_fed = false
	fracture_fed = false
	reacted = false
	earned_energy = false
	acted = false
	ap_before_turn = ap
	var rally := minf(float(item_state.get(&"rally_ap", 0)), Tuning.ITEM_AP_PER_TURN)   # power budget: ITEM_AP_PER_TURN
	ap = minf(ap + Tuning.AP_REGEN + rally, max_ap)
	for key: StringName in TURN_STATE:
		item_state.erase(key)
	if rally > 0.0:
		item_state[&"ap_given"] = rally
	if is_alive():
		hp = mini(hp + roundi(equipment.total_defense(&"hp_regen") + ItemEffects.aura_amount(fight(), self, &"aura_hp_regen")), max_hp)
	free_walk = false
	stride = 0.0
	moved = false
	dashed = false
	yielded = 0
	_tick_cooldowns()
	_tick_statuses()

## Tiles one AP buys. An item's haste multiplies it, an enemy's aura takes tiles off, though never below one tile.
## Slow I takes SLOW1_TILES off (never below one tile), Slow II halves it, Slow III stops all walking.
func tiles_per_ap() -> float:
	var tail := int(item_state.get(&"tailwind", 0)) if has_status(Tuning.STATUS_TAILWIND) else 0   # Tailwind: more Move this turn
	tail += int(item_state.get(&"momentum_move_now", 0))   # Momentum: Move from last turn's hits
	var rate := float(move_range + WeaponVariants.move_bonus(self) + tail) * Tuning.AP_WALK_PER_MOVE * float(item_state.get(&"haste", 1))
	rate = maxf(rate - ItemEffects.aura_amount(fight(), self, &"aura_enemy_slow"), minf(rate, 1.0))
	if item_state.has(&"no_walk"):   # Hold Fast, Shore Up: it can't walk this turn
		return 0.0
	if item_state.has(&"wind_caged"):   # Cage: the wind holds it in
		return 0.0
	if fight() != null and (fight().get("idle_units") as Array).has(self):   # a Sandbox dummy stands still
		return 0.0
	if status_tier_in(&"snared") >= 2 or guards.has(&"grapple") or grappled_by() != null:   # Snared II, Grapple: no walking
		return 0.0
	if status_tier_in(&"petrified") >= 2 or has_status(Tuning.STATUS_STONEFORM) or has_status(Tuning.STATUS_ROOTED):   # Petrified II, Stoneform, Rooted
		return 0.0
	if status_in(&"petrified") == &"petrified_1":
		rate = maxf(rate - 1.0, minf(rate, 1.0))   # Petrified I: each AP walks 1 tile less
	match status_tier_in(&"slow"):
		1:
			return maxf(rate - Tuning.SLOW1_TILES, minf(rate, 1.0))
		2:
			return rate * 0.5
		3:
			return 0.0
	return rate

## How far every AP left would take it, part-tile included.
func walk_budget() -> int:
	return floori(stride + ap * tiles_per_ap() + Tuning.THRESHOLD_EPSILON)

## AP a walk of `tiles` would cost, after what is already paid for.
func ap_for_tiles(tiles: int) -> float:
	var rate := tiles_per_ap()
	if rate <= 0.0:
		return 0.0 if tiles <= 0 else INF
	return maxf(ceilf((float(tiles) - stride) / rate - Tuning.THRESHOLD_EPSILON), 0.0)

## Pays for a walk of `tiles`. Callers check walk_budget() first. Walking ends Planted and the Deadeye's aim at its Quarry.
func pay_walk(tiles: int) -> void:
	statuses.erase(Tuning.STATUS_PLANTED)
	item_state.erase(&"quarry_streak")
	var buy := ap_for_tiles(tiles)
	ap = maxf(ap - buy, 0.0)
	stride = maxf(stride + buy * tiles_per_ap() - float(tiles), 0.0)
	moved = true
	WeaponVariants.on_walk(self, tiles)

## How far it could walk on its next turn and still attack: what the threat tint shows.
func threat_tiles() -> int:
	return floori(maxf(minf(ap + Tuning.AP_REGEN, max_ap) - Tuning.AP_ATTACK_COST, 0.0) * tiles_per_ap())

# --- Energy ------------------------------------------------------------------

## A new pip of this unit's own type. False: the Battery is full and the pip is lost.
func add_energy() -> bool:
	if battery.size() >= Tuning.BATTERY_SLOTS:
		return false
	battery.append(energy_type)
	return true

func energy_held() -> int:
	return battery.size() + (1 if borrowed >= 0 else 0)

## Drained: it gives no more pips until its own turn, except to a killing blow.
func is_drained() -> bool:
	return yielded >= Tuning.YIELD_MAX

## The pips `a` at `tier` would spend, as Battery indices (BATTERY_SLOTS = the Borrow slot), or [] if it can't pay or costs none.
## The first must match the skill's type or be this unit's own. The borrowed pip goes first, since it can't be passed on.
func pips_for(a: Ability, tier: int = 1) -> Array[int]:
	var out: Array[int] = []
	var cost := energy_cost_of(a, tier)
	if cost <= 0 or energy_held() < cost:
		return out
	var order: Array[int] = []
	if borrowed >= 0:
		order.append(Tuning.BATTERY_SLOTS)
	for i in battery.size():
		order.append(i)
	var wanted := Energy.of_ability(a)
	for i in order:
		var type: int = borrowed if i == Tuning.BATTERY_SLOTS else battery[i]
		if wanted == Energy.ANY or type == wanted or type == energy_type:
			out.append(i)
			break
	if out.is_empty():
		return out
	for i in order:
		if out.size() < cost and not out.has(i):
			out.append(i)
	return out

func can_pay_energy(a: Ability, tier: int = 1) -> bool:
	return energy_cost_of(a, tier) <= 0 or not pips_for(a, tier).is_empty()

## What `a` at `tier` costs this unit: an item can take Energy off its first tier-up each turn.
func energy_cost_of(a: Ability, tier: int = 1) -> int:
	if holds(a):
		return 0   # paid when it was hung
	var cost := a.energy_cost_for_tier(tier)
	if tier > 1 and not item_state.has(&"tier_up_used"):
		var discount = ItemEffects.passive(self, &"tier_discount")
		if discount != null:
			cost = maxi(cost - roundi(discount.amount), 0)
	return cost

func _pay_energy(a: Ability, tier: int) -> void:
	var used := pips_for(a, tier)
	if tier > 1:
		item_state[&"tier_up_used"] = true
	used.sort()
	used.reverse()
	for i in used:
		if i == Tuning.BATTERY_SLOTS:
			borrowed = -1
		else:
			battery.remove_at(i)

## Statuses last N of this unit's own turns, then drop.
func _tick_statuses() -> void:
	for id: StringName in statuses.keys():
		var left: int = int(statuses[id]) - 1
		if left <= 0:
			statuses.erase(id)
		else:
			statuses[id] = left

func _tick_cooldowns() -> void:
	for a: Ability in cooldowns.keys():
		var left: int = cooldowns[a] - 1
		if left <= 0:
			cooldowns.erase(a)
		else:
			cooldowns[a] = left

## True when this unit has `cost` AP to spend.
func can_afford(cost: float) -> bool:
	return ap >= cost

## Base-tier check: enough AP to start using `a` at all.
func can_use(a: Ability) -> bool:
	if a.get("leaps") == true and status_tier_in(&"slow") >= 3:   # Slow III: no Mobility skills
		return false
	if (dashed and a.get("op") == &"dash") or (battery.is_empty() and a.get("op") == &"pass"):
		return false
	if a.uses_per_battle > 0 and int(item_state.get(&"uses", {}).get(root_of(a), 0)) >= a.uses_per_battle:
		return false
	if status_in(&"disarmed") == &"disarmed_2" and uses_weapon(a):   # Disarmed II: no weapon attacks or skills
		return false
	if reacting and not instant_fits(a, react_defending, react_physical):
		return false
	return is_available(a) and not silenced_from(a) and not on_cooldown(a) and can_afford(ap_cost_of(a, 1)) and can_pay_energy(a)

## Whether `a` can answer this window. The hit unit's side casts only defensive instants, the attacker's side only damage of the window's type.
func instant_fits(a: Ability, defending: bool, physical: bool) -> bool:
	if not a.instant:
		return false
	if is_held_skill(a) and not holds(a):
		return false   # a held skill answers only once it hangs (Hanging Spear, Hanging Hail, Sleeper Shard)
	var answers_hits: bool = a.get("retaliates") != null and a.get("retaliates") != &""
	if reacting and react_kind != &"":
		return answers(a, react_kind)   # a hit or adjacency window takes only what answers it
	if answers_hits:
		return false   # a retaliation never answers a stack window
	var defensive: bool = a.get("heals") == true or a.get("defensive") == true
	if defending:
		return defensive
	return not defensive and (a.damage_type == Ability.DamageType.PHYSICAL) == physical

## An instant that fits the window and that it could react with right now, activation cost included. Walking comes out of what is left. Null = none.
func ready_instant(defending: bool, physical: bool) -> Ability:
	for a: Ability in abilities:
		if instant_fits(a, defending, physical) and is_available(a) and not silenced_from(a) and not on_cooldown(a) and can_pay_energy(a) and ap >= Tuning.REACTION_AP + ap_cost_of(a):
			return a
	return null

## Tiles walked this turn (Stride) and the different enemies hit this turn (Spread): the Skirmisher's skills read them.
func stride_walked() -> int:
	return int(item_state.get(&"stride", 0))

func spread_count() -> int:
	return (item_state.get(&"spread", []) as Array).size()

## Keep the Beat, Call the Cue: the next turn comes `ticks` sooner, within TEMPO_TICKS_MAX until this unit's next turn. -> ticks gained.
## Strangling Growth: its next turn comes `ticks` later, within the same 10-tick limit. -> the ticks it lost.
func delay(ticks: int) -> int:
	var room := maxi(Tuning.TEMPO_TICKS_MAX - int(item_state.get(&"ticks_lost", 0)), 0)
	var loss := mini(ticks, room)
	if loss > 0:
		ct -= loss * spd
		item_state[&"ticks_lost"] = int(item_state.get(&"ticks_lost", 0)) + loss
	return loss

func hurry(ticks: int) -> int:
	var room := maxi(Tuning.TEMPO_TICKS_MAX - int(item_state.get(&"ticks_gained", 0)), 0)
	var gain := mini(ticks, room)
	if gain > 0:
		ct += gain * spd
		item_state[&"ticks_gained"] = int(item_state.get(&"ticks_gained", 0)) + gain
	return gain

## A window kind a retaliation answers: hit windows take &"self" and &"ally", adjacency windows &"adjacent".
static func answers(a: Ability, window_kind: StringName) -> bool:
	var kind: Variant = a.get("retaliates")
	if kind == null or kind == &"":
		return false
	if window_kind == &"hit":
		return kind == &"self" or kind == &"ally" or kind == &"lash"
	return kind == window_kind   # &"adjacent" (Slip the Net), &"closing" (Interdict Shot), &"assist" (Iceshatter)

## A retaliation (SkillDef.retaliates) that answers this hit window right now, activation cost included, or null.
## Counter Cut: this unit was hit in melee. Reprisal: an ally was, by an attacker within this unit's reach.
func ready_retaliation(window: Dictionary) -> Ability:
	var attacker = window["attacker"]   # Units; this script can't name its own class
	var victim = window["victim"]
	for a: Ability in abilities:
		var kind: Variant = a.get("retaliates")
		if not a.instant or not answers(a, window.get("kind", &"hit")):
			continue
		if kind == &"adjacent" and victim != self:
			continue
		if kind == &"closing" and (victim == self or victim.side != side or Grid.distance(cell, attacker.cell) > reach_of(a)):
			continue
		if kind == &"assist" and (victim == self or victim.side != side or Grid.distance(cell, attacker.cell) > reach_of(a)):
			continue
		if kind == &"self" and (victim != self or not window.get("melee", false)):
			continue
		if kind == &"ally" and (victim == self or victim.side != side or Grid.distance(cell, attacker.cell) > reach_of(a)):
			continue
		if kind == &"lash" and (victim == self or victim.side != side or fight() == null \
				or not fight().own_brambles(self).any(func(c: Vector2i) -> bool: return Grid.distance(c, victim.cell) <= 1)):
			continue   # Lash Back: an ally next to (or in) your brambles
		if is_available(a) and has_weapon_for(a) and not silenced_from(a) and not on_cooldown(a) and can_pay_energy(a) and ap >= Tuning.REACTION_AP + ap_cost_of(a):
			return a
	return null

## How far `a` reaches with no walking: a range of 0 on a weapon-dice skill means the wielded weapon's (Rules.range_of).
func reach_of(a: Ability) -> int:
	if a.get("weapon_dice") == true and a.range_tiles == 0:
		var weapon := weapon_for(a)
		return weapon.ability.range_tiles if weapon != null and weapon.ability != null else 1
	return a.range_tiles

## AP that keeps a reaction possible: what its cheapest instant that is off cooldown and payable needs. 0 = no such instant.
func reaction_reserve() -> float:
	var best := 0.0
	for a: Ability in abilities:
		if a.instant and is_available(a) and not silenced_from(a) and not on_cooldown(a) and can_pay_energy(a) and not (is_held_skill(a) and not holds(a)):
			var need := Tuning.REACTION_AP + ap_cost_of(a)
			best = need if best == 0.0 else minf(best, need)
	return best

## One instant by energy type, if it holds a weapon for it and knows none: enemies, which have no skill picks, and the combat preview's party.
func grant_role_instant() -> void:
	for a: Ability in _innate_abilities:
		if a.instant:
			return
	const BY_TYPE := {
		Energy.Type.COMBAT: [&"counter_cut", &"brace"],
		Energy.Type.TECHNIQUE: [],   # Pin Shot was cut with the Deadeye's old set (2026-11-11)
		Energy.Type.ARCANE: [&"flash"],   # Spark was cut with the Thunderer's old kit (2026-11-15)
		Energy.Type.DIVINE: [&"swift_bloom"],   # Battle Hymn was cut with the Mender's old kit (2026-11-15)
	}
	for id: StringName in BY_TYPE[energy_type]:
		var skill: Ability = SkillCatalog.by_id(id)
		if has_weapon_for(skill):
			_innate_abilities.append(skill)
			_memorized.append(skill)
			_rebuild_abilities()
			return

## Hanging Spear, Hanging Hail, Sleeper Shard, Pendulum Shard: cast on a turn, then released as a reaction.
static func is_held_skill(a: Ability) -> bool:
	return a.get("frost_kind") in [&"spear", &"hail", &"sleeper", &"pendulum"]

## This unit has `a` hanging on the board: using it now releases it, for no AP or Energy of its own.
func holds(a: Ability) -> bool:
	return is_held_skill(a) and fight() != null and not fight().held_of(self, a).is_empty()

## What `a` costs this unit at `tier`, Strained included.
func ap_cost_of(a: Ability, tier: int = 1) -> float:
	if holds(a):
		return 0.0   # the release: only the reaction's own AP
	return maxf(a.ap_cost_for_tier(tier) - WeaponVariants.ap_discount(self, a), 0.0) + (Tuning.STRAINED_AP if has_status(Tuning.EFFECT_TIER2[StatusCategory.MAGICAL]) else 0.0)

## Silence: no magic while it lasts.
func silenced_from(a: Ability) -> bool:
	return has_status(Tuning.EFFECT_TIER3[StatusCategory.MAGICAL]) and (a.damage_type == Ability.DamageType.MAGICAL or a.slot_level > 0)

## A learned skill / spell that is not in a memory slot can't be used (Divinity: Original Sin 2 style).
## Weapon attacks come from gear, not from learning, so they are always available.
func is_available(a: Ability) -> bool:
	a = root_of(a)
	return not _innate_abilities.has(a) or _memorized.has(a)

## Highest tier (1..max_tier) of `a` this unit can pay for right now, or 0 if it can't use it at all.
func max_affordable_tier(a: Ability, max_tier: int = 3) -> int:
	var best := 0
	if not is_available(a) or silenced_from(a) or on_cooldown(a):
		return best
	for tier in range(1, max_tier + 1):
		if can_afford(ap_cost_of(a, tier)) and can_pay_energy(a, tier):
			best = tier
	return best

## Pays for one use of `a` at `tier`. Callers check can_afford() first.
func spend(a: Ability, tier: int = 1) -> void:
	var saved := WeaponVariants.ap_discount(self, a)
	ap = maxf(ap - ap_cost_of(a, tier), 0.0)
	if saved > 0.0:
		WeaponVariants.note_ap(self, saved)   # power budget: counts toward ITEM_AP_PER_TURN
	_pay_energy(a, tier)
	# +1: the tick at the start of this unit's next turn eats one, so cooldown 1 skips one turn.
	var cd := a.cooldown_turns
	if cd > 0:
		cooldowns[root_of(a)] = cd + 1

## Counts toward Ability.uses_per_battle. ItemEffects.on_battle_start clears it.
func note_item_use(a: Ability) -> void:
	var uses: Dictionary = item_state.get_or_add(&"uses", {})
	uses[a] = int(uses.get(a, 0)) + 1

## The ability waits its full cooldown, as after spend(): an item just moved into Main.
func start_full_cooldown(a: Ability) -> void:
	if a != null and a.cooldown_turns > 0:
		cooldowns[a] = a.cooldown_turns + 1

## A higher status tier landed: `a` comes back `extra` turns later. Works on a skill with no cooldown of its own too.
func lengthen_cooldown(a: Ability, extra: int) -> void:
	if extra > 0:
		cooldowns[root_of(a)] = mini((cooldown_left(a) if on_cooldown(a) else 1) + extra, Tuning.COOLDOWN_MAX + 1)
