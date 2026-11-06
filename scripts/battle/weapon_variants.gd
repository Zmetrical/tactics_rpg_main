extends RefCounted
## Tier 3 items that play differently with each weapon (docs/inventory/item_design.md rule 5, "Weapon-variant items").
## Three layers: a core that works with any weapon, one line per weapon group, and a short twist for some families.
## Each item is one ItemPassive whose id is a key of CARDS. The numbers sit in the code beside the words in CARDS, so the card says what the code does.
## Static, like ItemEffects: Battle, Rules and Unit call in. What an item remembers in a fight is kept in Unit.item_state.

const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

enum Group { NONE, LIGHT, HEAVY, RANGED, STAFF }
const GROUP_OF := {Weapons.Type.SWORD: Group.LIGHT, Weapons.Type.SPEAR: Group.LIGHT, Weapons.Type.DAGGER: Group.LIGHT,
		Weapons.Type.AXE: Group.HEAVY, Weapons.Type.MACE: Group.HEAVY, Weapons.Type.BOW: Group.RANGED, Weapons.Type.CROSSBOW: Group.RANGED,
		Weapons.Type.STAFF: Group.STAFF}
const GROUP_NAMES := {Group.LIGHT: "Light melee", Group.HEAVY: "Heavy melee", Group.RANGED: "Ranged", Group.STAFF: "Staff"}
const GROUP_FAMILIES := {Group.LIGHT: [Weapons.Type.SWORD, Weapons.Type.SPEAR, Weapons.Type.DAGGER], Group.HEAVY: [Weapons.Type.AXE, Weapons.Type.MACE],
		Group.RANGED: [Weapons.Type.BOW, Weapons.Type.CROSSBOW], Group.STAFF: [Weapons.Type.STAFF]}

const FURY := &"fury_engine"
const REAPER := &"reapers_meter"
const COIL := &"stormcoil"
const EMBER := &"ember_edge"
const TWIN := &"twinstrike"
const CLEAVER := &"cleaver_teeth"
const BRAZIER := &"radiant_brazier"
const SUNDER := &"sundering_chain"
const SURGE := &"spellsurge_crown"

## Every card: the core, then per group its line and, per family, the twist. "condition" = the family's own Advantage position.
const CARDS := {
	FURY: {"core": "Each attack that lands on the same enemy as your last one gives a Focus stack: +2 damage against it, up to +8. Hitting another enemy, or dropping it, starts again. The target shows as Focused.",
		Group.LIGHT: ["Your first landed hit each turn gives 2 stacks.", {0: "3 when your condition is met."}],
		Group.HEAVY: ["A hit gives 2 stacks when your condition is met.", {}],
		Group.RANGED: ["Hitting another enemy keeps half your stacks.", {}],
		Group.STAFF: ["Stacks come from landed spells only.", {0: "2 stacks when your condition is met."}]},
	REAPER: {"core": "Each enemy you drop gives +1 damage until the battle ends, up to +4. Your first drop each turn gives back 1 AP. Going Down loses every stack.",
		Group.LIGHT: ["Each drop gives +1 Move this turn.", {Weapons.Type.SPEAR: "Also +1 reach this turn.", Weapons.Type.DAGGER: "You are also Obscured until your next turn."}],
		Group.HEAVY: ["Each drop adds 1 Armor Shred to the enemy nearest the victim.", {Weapons.Type.AXE: "2 Armor Shred when your condition is met.", Weapons.Type.MACE: "That enemy is also pushed 1 tile."}],
		Group.RANGED: ["At 3 stacks, +1 range.", {Weapons.Type.BOW: "At 3 stacks, also +10% accuracy.", Weapons.Type.CROSSBOW: "At 3 stacks, you can fire after moving, once per turn."}],
		Group.STAFF: ["Each stack also gives +5% charge speed.", {}]},
	COIL: {"core": "Every third attack that lands stores a charge, up to 2. A landed hit with another enemy within 3 tiles of its target spends one: it arcs to up to 3 of them for 5 magic damage each.",
		Group.LIGHT: ["As the core.", {Weapons.Type.SPEAR: "Arcs reach 4 tiles.", Weapons.Type.DAGGER: "An attack from behind counts as two."}],
		Group.HEAVY: ["Every second attack that lands stores a charge.", {Weapons.Type.AXE: "Arcs hit every enemy within 2 tiles.", Weapons.Type.MACE: "Each arc pushes its target 1 tile."}],
		Group.RANGED: ["Arcs reach 4 tiles but deal 4.", {0: "An attack when your condition is met counts as two."}],
		Group.STAFF: ["Counts landed spells, deals 6, and the targets become Wet.", {0: "A Tempest staff's arcs deal +3 to Wet targets."}]},
	EMBER: {"core": "After you use a skill or spell, your next weapon attack this turn deals +6. Once per turn.",
		Group.LIGHT: ["That attack costs 1 less AP.", {Weapons.Type.SWORD: "It deals +2 more.", Weapons.Type.SPEAR: "It gets +1 reach.", Weapons.Type.DAGGER: "Your condition counts as met."}],
		Group.HEAVY: ["That attack adds 1 Armor Shred.", {Weapons.Type.AXE: "2 Armor Shred when your condition is met.", Weapons.Type.MACE: "It also pushes 1 more tile."}],
		Group.RANGED: ["That attack gets +2 range.", {Weapons.Type.BOW: "It ignores Disadvantage from adjacent enemies.", Weapons.Type.CROSSBOW: "It can fire after moving."}],
		Group.STAFF: ["Instead, your next spell this turn deals +6 and adds 1 Fracture.", {0: "+2 more when your condition is met."}]},
	TWIN: {"core": "After you walk 2 or more tiles, your first weapon attack this turn repeats once, free, at 60%.",
		Group.LIGHT: ["The repeat can't miss.", {Weapons.Type.SWORD: "It repeats on the same target.", Weapons.Type.SPEAR: "It repeats on a different enemy in reach.", Weapons.Type.DAGGER: "It counts as from behind."}],
		Group.HEAVY: ["The repeat deals 50% and hits more than one enemy.", {Weapons.Type.AXE: "It hits every enemy next to you.", Weapons.Type.MACE: "It hits the target and the enemies next to it, and pushes 1 more tile."}],
		Group.RANGED: ["The repeat is a second shot, at 40%.", {Weapons.Type.BOW: "It also repeats when you fire at maximum range.", Weapons.Type.CROSSBOW: "It repeats when you have not moved, instead of after walking."}],
		Group.STAFF: ["The repeat is an echo at 50% on an enemy next to the target.", {0: "The echo leaves your school's ground there."}]},
	CLEAVER: {"core": "Your weapon attacks also hit another enemy next to the target, for 40%. Allies are never hit.",
		Group.LIGHT: ["Cleaves up to 2 other enemies.", {Weapons.Type.SWORD: "Up to 2 enemies next to the target.", Weapons.Type.SPEAR: "Instead, the enemy just past the end of your line, at 50%.", Weapons.Type.DAGGER: "Instead, one enemy next to both you and the target."}],
		Group.HEAVY: ["Hits around you instead of around the target.", {Weapons.Type.AXE: "Every enemy next to you.", Weapons.Type.MACE: "30% to every enemy next to you, and pushes them 1 tile."}],
		Group.RANGED: ["Hits past the target.", {Weapons.Type.BOW: "Pierces to the enemy directly behind it.", Weapons.Type.CROSSBOW: "Bursts on every enemy within 1 tile of it."}],
		Group.STAFF: ["Your basic spell splashes to every enemy next to the target.", {}]},
	BRAZIER: {"core": "Aura 2: enemies within 2 tiles take 3 magic damage at the start of their turn.",
		Group.LIGHT: ["Radius 2, 3 damage.", {Weapons.Type.SPEAR: "Radius 3, 2 damage.", Weapons.Type.DAGGER: "Radius 1, 5 damage."}],
		Group.HEAVY: ["Radius 1, 5 damage.", {Weapons.Type.AXE: "+1 per other enemy in the aura, up to +3.", Weapons.Type.MACE: "+2 to an enemy whose back is blocked."}],
		Group.RANGED: ["Radius 3, 2 damage.", {Weapons.Type.BOW: "+2 to an enemy at your maximum range.", Weapons.Type.CROSSBOW: "+2 to an enemy below you."}],
		Group.STAFF: ["Radius 2, 3 damage. Enemies in it take +1 from your spells.", {0: "+2 instead when your condition is met."}]},
	SUNDER: {"core": "Each landed hit gives the target -1 AC, up to -4, for 2 of its turns. Everyone hits it more often.",
		Group.LIGHT: ["Your first landed hit each turn gives 2 stacks.", {0: "3 when your condition is met."}],
		Group.HEAVY: ["The cap is -5.", {Weapons.Type.AXE: "A hit also gives 1 stack to every other enemy next to you.", Weapons.Type.MACE: "2 stacks when your condition is met."}],
		Group.RANGED: ["Stacks last 3 turns.", {0: "2 stacks when your condition is met."}],
		Group.STAFF: ["Instead, each stack lowers the target's saves by 1.", {0: "2 stacks when your condition is met."}]},
	SURGE: {"core": "A skill or spell that costs 2 or more Energy deals +25%. A tier counts toward its cost.",
		Group.LIGHT: ["After such a skill, your next weapon attack this turn deals +2.", {}],
		Group.HEAVY: ["After such a skill, your next weapon attack this turn deals +2.", {}],
		Group.RANGED: ["Your skills get +1 range.", {}],
		Group.STAFF: ["As the core.", {0: "+35% instead when your condition is met."}]},
}

## The unit an echo is resolving for: its condition counts as met (Rules.weapon_condition), and a light weapon's echo can't miss (Rules.resolve_attack).
static var echo_unit: Object = null
static var echo_sure := false
static var echo_condition := false
static var echo_push := 0

# --- Who is holding what -------------------------------------------------------------------------------------

static func has(u: Unit, id: StringName) -> bool:
	if u == null:
		return false
	for p in u.item_passives:
		if p.id == id:
			return true
	return false

static func family(u: Unit) -> int:
	var w = u.weapon_for(null)
	return w.weapon_type if w != null else Weapons.Type.NONE

static func group(u: Unit) -> int:
	return GROUP_OF.get(family(u), Group.NONE)

static func is_weapon_attack(u: Unit, a: Ability) -> bool:
	var w = u.weapon_for(a)
	return w != null and a != null and w.ability == a

static func is_skill(a: Ability) -> bool:
	return a.get("skill_id") != null or a.get("spell_id") != null

## A magic blow: a spell or a staff's basic spell. An item's active is never one.
static func is_spell(a: Ability) -> bool:
	return a.damage_type == Ability.DamageType.MAGICAL and a.item_effect == &""

static func _cond(battle: Object, u: Unit, target: Unit, a: Ability) -> bool:
	return target != null and Rules.weapon_condition(u, target, a, battle.units if battle != null else []) != ""

static func _stacks(u: Unit, key: StringName) -> int:
	return int(u.item_state.get(key, 0))

static func _enemies(battle: Object, u: Unit) -> Array:
	var out: Array = []
	for e: Unit in battle.units:
		if e.side != u.side and e.is_alive() and not e.is_down():
			out.append(e)
	return out

static func _primed(u: Unit) -> bool:
	return has(u, EMBER) and u.item_state.has(&"ember")

## What spends a lit Ember Edge: a weapon attack, or on a staff any spell.
static func _ember_consumer(u: Unit, a: Ability) -> bool:
	return is_spell(a) if group(u) == Group.STAFF else is_weapon_attack(u, a)

# --- Card ----------------------------------------------------------------------------------------------------

## The card's lines: the core, then the live group line and twist. `weapon_type` -1 shows every group, for the catalog.
static func card_lines(id: StringName, weapon_type: int = -1) -> Array[String]:
	var card: Dictionary = CARDS[id]
	var lines: Array[String] = [card["core"]]
	var groups: Array = [GROUP_OF.get(weapon_type, Group.NONE)] if weapon_type >= 0 else [Group.LIGHT, Group.HEAVY, Group.RANGED, Group.STAFF]
	for g: int in groups:
		if not card.has(g):
			continue
		var row: Array = card[g]
		var line := "%s: %s" % [GROUP_NAMES[g], row[0]]
		var twists: Dictionary = row[1]
		if twists.has(0):
			line += " " + String(twists[0])
		elif weapon_type >= 0 and twists.has(weapon_type):
			line += " " + String(twists[weapon_type])
		elif weapon_type < 0:
			for fam: int in GROUP_FAMILIES[g]:
				if twists.has(fam):
					line += " %s: %s" % [Weapons.type_name(fam), twists[fam]]
		lines.append(line)
	return lines

# --- Damage --------------------------------------------------------------------------------------------------

## What a blow on an enemy deals after these items: stacks, a primed Ember Edge, the Crown, a Brazier on a staff. Battle._resolve calls it per victim.
## `amount` is already scaled for a cleave or an echo; `scale` is that fraction, so the flat bonuses shrink with it. `tier` is the cast's tier.
static func damage(battle: Object, user: Unit, v: Unit, a: Ability, amount: int, scale := 1.0, tier := 1) -> int:
	if user == null or user.item_passives.is_empty() or amount <= 0 or v.side == user.side:
		return amount
	var g := group(user)
	var weapon_attack := is_weapon_attack(user, a)
	var spell := is_spell(a)
	var add := 0
	var mult := 1.0
	if has(user, FURY) and _focused_on(user, v):
		add += 2 * _stacks(user, &"fury")
	if has(user, REAPER):
		add += _stacks(user, &"reaper")
	if _primed(user) and _ember_consumer(user, a):
		if g == Group.STAFF:
			add += 6 + (2 if _cond(battle, user, v, a) else 0)
		else:
			add += 6 + (2 if family(user) == Weapons.Type.SWORD else 0)
	if has(user, SURGE):
		if not weapon_attack and (is_skill(a) or spell) and _big_cast(a, tier):
			mult += 0.35 if g == Group.STAFF and _cond(battle, user, v, a) else 0.25
		elif weapon_attack and user.item_state.has(&"surge_lit"):
			add += 2
	if has(user, BRAZIER) and g == Group.STAFF and spell and Grid.distance(user.cell, v.cell) <= _brazier(battle, user, v)[0]:
		add += 2 if _cond(battle, user, v, a) else 1
	return maxi(roundi((amount + add * scale) * mult), 0)

## Spellsurge Crown: the cast's Energy cost, its tier included and before any discount, is 2 or more.
static func _big_cast(a: Ability, tier: int) -> bool:
	return a.energy_cost_for_tier(tier) >= 2

## Focus Engine: `v` is the enemy `user`'s stacks are on.
static func _focused_on(user: Unit, v: Unit) -> bool:
	return user.item_state.get(&"focus_target") == v

# --- A landed hit --------------------------------------------------------------------------------------------

## A blow by `user` landed on enemy `v` and did damage (ItemEffects.on_landed_hit). Rows for what the fight should show.
## `main`: the blow is the unit's own action, not a cleave or an echo, which build no stacks. `primary`: `v` is that action's
## target, so an action that hits several enemies counts once for the counters (Focus, Stormcoil).
static func on_hit(battle: Object, user: Unit, v: Unit, a: Ability, main := true, primary := true) -> Array:
	var rows: Array = []
	if user.item_passives.is_empty() or not main:
		return rows
	var g := group(user)
	var fam := family(user)
	var c := _cond(battle, user, v, a)
	var spell := is_spell(a)
	var dropped := not v.is_alive() or v.is_down()
	if has(user, FURY) and primary and (g != Group.STAFF or spell):
		_focus(user, v, g, c, dropped)
	if has(user, SUNDER) and v.is_alive():
		var n := 1
		match g:
			Group.LIGHT:
				if not user.item_state.has(&"sunder_first"):
					user.item_state[&"sunder_first"] = true
					n = 3 if c else 2
			Group.HEAVY:
				n = 2 if fam == Weapons.Type.MACE and c else 1
			Group.RANGED, Group.STAFF:
				n = 2 if c else 1
		var cap := 5 if g == Group.HEAVY else 4
		var turns := 3 if g == Group.RANGED else 2
		_sunder(v, n, cap, turns, g == Group.STAFF and spell)
		if fam == Weapons.Type.AXE:
			for e: Unit in _enemies(battle, user):
				if e != v and Grid.distance(e.cell, user.cell) == 1:
					_sunder(e, 1, cap, turns, false)
	if _primed(user) and _ember_consumer(user, a) and v.is_alive():
		if g == Group.HEAVY:
			v.add_shred(2 if fam == Weapons.Type.AXE and c else 1)
		elif g == Group.STAFF:
			_add_fracture(v, 1)
	if has(user, COIL) and primary and (g != Group.STAFF or spell):
		var every := 2 if g == Group.HEAVY else 3
		var double := g == Group.RANGED and c or fam == Weapons.Type.DAGGER and Rules.is_behind(user, v)
		var hits := _stacks(user, &"coil") + (2 if double else 1)
		var charges := _stacks(user, &"coil_charges")
		while hits >= every and charges < COIL_MAX:
			hits -= every
			charges += 1
		if charges >= COIL_MAX:
			hits = 0
		if charges > 0 and not _arc_targets(battle, user, v).is_empty():
			charges -= 1
			rows.append_array(_arcs(battle, user, v))
		user.item_state[&"coil"] = hits
		user.item_state[&"coil_charges"] = charges
	if has(user, REAPER) and dropped:
		rows.append_array(_reap(battle, user, v, a))
	return rows

const FOCUS_MAX := 4
const COIL_MAX := 2
const REAPER_MAX := 4

## Focus Engine: a landed hit on the focused enemy adds stacks; on another enemy it starts again (ranged keeps half). A drop ends it.
static func _focus(user: Unit, v: Unit, g: int, c: bool, dropped: bool) -> void:
	var stacks := _stacks(user, &"fury")
	var last: Variant = user.item_state.get(&"focus_target")
	if last != v:
		if last is Unit and is_instance_valid(last):
			(last as Unit).item_state.erase(&"focused")
		stacks = stacks / 2 if g == Group.RANGED else 0
	var gain := 1
	match g:
		Group.LIGHT:
			if not user.item_state.has(&"fury_first"):
				user.item_state[&"fury_first"] = true
				gain = 3 if c else 2
		Group.HEAVY, Group.STAFF:
			gain = 2 if c else 1
	if dropped:
		user.item_state.erase(&"focus_target")
		user.item_state[&"fury"] = 0
		v.item_state.erase(&"focused")
		return
	stacks = mini(stacks + gain, FOCUS_MAX)
	user.item_state[&"focus_target"] = v
	user.item_state[&"fury"] = stacks
	v.item_state[&"focused"] = stacks

static func _sunder(v: Unit, n: int, cap: int, turns: int, saves: bool) -> void:
	if v.has_status(Tuning.STATUS_STILL):
		return
	var key := &"sunder_save" if saves else &"sunder_ac"
	v.item_state[key] = mini(_stacks(v, key) + n, cap)
	v.item_state[&"sunder_turns"] = maxi(_stacks(v, &"sunder_turns"), turns)

static func _add_fracture(v: Unit, stacks: int) -> void:
	if v.has_status(Tuning.STATUS_STILL):
		return
	v.fracture_stacks = mini(v.fracture_stacks + stacks, Tuning.MAX_STACKS)
	v.fracture_fed = true

## Who Stormcoil's arcs from `v` would hit, nearest enemy first.
static func _arc_targets(battle: Object, user: Unit, v: Unit) -> Array:
	var fam := family(user)
	var reach := 4 if fam == Weapons.Type.SPEAR or group(user) == Group.RANGED else 3
	var most := 3
	if fam == Weapons.Type.AXE:
		reach = 2
		most = 99
	var near: Array = []
	for e: Unit in _enemies(battle, user):
		if e != v and Grid.distance(e.cell, v.cell) <= reach:
			near.append(e)
	near.sort_custom(func(x: Unit, y: Unit) -> bool: return Grid.distance(x.cell, v.cell) < Grid.distance(y.cell, v.cell))
	return near.slice(0, most)

## Stormcoil's arcs from the target, spending one stored charge.
static func _arcs(battle: Object, user: Unit, v: Unit) -> Array:
	var rows: Array = []
	var g := group(user)
	var fam := family(user)
	var dmg := 4 if g == Group.RANGED else (6 if g == Group.STAFF else 5)
	var near := _arc_targets(battle, user, v)
	var tempest := g == Group.STAFF and user.weapon_for(null).school == &"tempest"
	if not near.is_empty():
		battle.log_message.emit("%s's Stormcoil arcs" % user.unit_name)
	for e: Unit in near:
		var row: Dictionary = battle._apply_damage(null, e, dmg + (3 if tempest and e.has_status(Tuning.STATUS_WET) else 0), {}, Ability.DamageType.MAGICAL)
		row["tier_word"] = "ARC"
		rows.append(row)
		if g == Group.STAFF and e.is_alive():
			e.add_status(Tuning.STATUS_WET, Tuning.GROUND_STATUS_TURNS)
		if fam == Weapons.Type.MACE and e.is_alive():
			var bump: Dictionary = battle._push(user, e, row)
			if not bump.is_empty():
				rows.append(bump)
	return rows

## Reaper's Meter: a drop.
static func _reap(battle: Object, user: Unit, v: Unit, a: Ability) -> Array:
	var rows: Array = []
	user.item_state[&"reaper"] = mini(_stacks(user, &"reaper") + 1, REAPER_MAX)
	battle.log_message.emit("%s's Reaper's Meter: %d" % [user.unit_name, _stacks(user, &"reaper")])
	if not user.item_state.has(&"reap_ap"):
		user.item_state[&"reap_ap"] = true
		user.ap = minf(user.ap + 1.0, user.max_ap)
	var fam := family(user)
	match group(user):
		Group.LIGHT:
			user.item_state[&"reap_move"] = _stacks(user, &"reap_move") + 1
			if fam == Weapons.Type.SPEAR:
				user.item_state[&"reap_reach"] = 1
			elif fam == Weapons.Type.DAGGER:
				user.add_status(Tuning.STATUS_OBSCURED, 1)
		Group.HEAVY:
			var nearest: Unit = null
			for e: Unit in _enemies(battle, user):
				if e != v and (nearest == null or Grid.distance(e.cell, v.cell) < Grid.distance(nearest.cell, v.cell)):
					nearest = e
			if nearest != null:
				nearest.add_shred(2 if fam == Weapons.Type.AXE and _cond(battle, user, v, a) else 1)
				if fam == Weapons.Type.MACE:
					var row := {"unit": nearest, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": nearest.hp, "report": {}}
					var bump: Dictionary = battle._push(user, nearest, row)
					rows.append(bump if not bump.is_empty() else row)
	return rows

# --- After an action -----------------------------------------------------------------------------------------

## Battle._resolve, once a player's or enemy's own action is done (not a reaction, a cleave or an echo): Ember Edge, Cleaver Teeth, Twinstrike.
static func after_action(battle: Object, user: Unit, a: Ability, victims: Array, cell: Vector2i, tier := 1) -> void:
	if user.item_passives.is_empty() or not user.is_alive() or battle.state == battle.State.ENDED:
		return
	var weapon_attack := is_weapon_attack(user, a)
	var g := group(user)
	if has(user, SURGE) and (g == Group.LIGHT or g == Group.HEAVY):
		if weapon_attack:
			user.item_state.erase(&"surge_lit")
		elif is_skill(a) and _big_cast(a, tier):
			user.item_state[&"surge_lit"] = true
	if has(user, EMBER):
		if user.item_state.has(&"ember") and _ember_consumer(user, a):
			user.item_state.erase(&"ember")
			user.item_state[&"ember_used"] = true
		elif not weapon_attack and is_skill(a) and not user.item_state.has(&"ember_used"):
			user.item_state[&"ember"] = true
			battle.log_message.emit("%s's Ember Edge is lit" % user.unit_name)
	if not weapon_attack:
		return
	if family(user) == Weapons.Type.CROSSBOW and user.moved:
		user.item_state[&"reap_xbow_used"] = true
	var target: Unit = battle.unit_at(cell)
	if target == null or target.side == user.side:
		target = null
		for v: Unit in victims:
			if v.side != user.side:
				target = v
				break
	if target == null:
		return
	if has(user, CLEAVER):
		_cleave(battle, user, a, victims, target, cell)
	var first := not user.item_state.has(&"attacked")
	user.item_state[&"attacked"] = true
	if has(user, TWIN) and first and battle.state != battle.State.ENDED:
		_twin(battle, user, a, target, cell)

static func _cleave(battle: Object, user: Unit, a: Ability, victims: Array, target: Unit, cell: Vector2i) -> void:
	var picked := cleave_targets(_enemies(battle, user), user, a, victims, cell)
	var extra: Array = picked[0]
	if extra.is_empty():
		return
	var scales := {}
	for e: Unit in extra:
		scales[e] = picked[1]
	battle.log_message.emit("%s's Cleaver Teeth bite on" % user.unit_name)
	battle._resolve(user, a, extra, cell, "cleave", scales)

## [the enemies Cleaver Teeth would hit, their share]. `enemies`: the living hostiles; `victims`: who the attack already hit.
static func cleave_targets(enemies: Array, user: Unit, a: Ability, victims: Array, cell: Vector2i) -> Array:
	var fam := family(user)
	var dir := (cell - user.cell).clampi(-1, 1)
	var extra: Array = []
	var scale := 0.4
	var pool: Array = []
	for e: Unit in enemies:
		if not victims.has(e):
			pool.append(e)
	var next_to := func(c: Vector2i, most: int) -> Array:
		var out: Array = []
		for e: Unit in pool:
			if Grid.distance(e.cell, c) == 1 and out.size() < most:
				out.append(e)
		return out
	var at := func(c: Vector2i) -> Array:
		var out: Array = []
		for e: Unit in pool:
			if e.cell == c:
				out.append(e)
		return out
	match fam:
		Weapons.Type.SWORD:
			extra = next_to.call(cell, 2)
		Weapons.Type.SPEAR:
			extra = at.call(user.cell + dir * (Rules.range_of(user, a) + 1))   # the line already hits every tile up to its range
			scale = 0.5
		Weapons.Type.DAGGER:
			for e: Unit in pool:
				if Grid.distance(e.cell, cell) == 1 and Grid.distance(e.cell, user.cell) == 1:
					extra = [e]
					break
		Weapons.Type.AXE:
			extra = next_to.call(user.cell, 99)
		Weapons.Type.MACE:
			extra = next_to.call(user.cell, 99)
			scale = 0.3
		Weapons.Type.BOW:
			extra = at.call(cell + dir)
		Weapons.Type.CROSSBOW:
			for e: Unit in pool:
				if Grid.distance(e.cell, cell) <= 1:
					extra.append(e)
		Weapons.Type.STAFF:
			extra = next_to.call(cell, 99)
		_:
			extra = next_to.call(cell, 1)
	return [extra, scale]

static func _twin(battle: Object, user: Unit, a: Ability, target: Unit, cell: Vector2i) -> void:
	var fam := family(user)
	var g := group(user)
	var go := _stacks(user, &"walked") >= 2
	if fam == Weapons.Type.BOW:
		go = go or Grid.distance(user.cell, cell) >= Rules.range_of(user, a)
	elif fam == Weapons.Type.CROSSBOW:
		go = not user.moved
	if not go:
		return
	var list: Array = []
	var scale := 0.5 if g == Group.HEAVY or g == Group.STAFF else (0.4 if g == Group.RANGED else 0.6)
	var alive := target.is_alive() and not target.is_down()
	match fam:
		Weapons.Type.SPEAR:
			for e: Unit in _enemies(battle, user):
				if e != target and Rules.legal_aim(user, a, user.cell, e.cell, true):
					list = [e]
					break
			if list.is_empty() and alive:
				list = [target]
		Weapons.Type.AXE:
			for e: Unit in _enemies(battle, user):
				if Grid.distance(e.cell, user.cell) == 1:
					list.append(e)
		Weapons.Type.MACE:
			if alive:
				list.append(target)
			for e: Unit in _enemies(battle, user):
				if e != target and Grid.distance(e.cell, target.cell) == 1:
					list.append(e)
		Weapons.Type.STAFF:
			for e: Unit in _enemies(battle, user):
				if e != target and Grid.distance(e.cell, cell) == 1:
					list = [e]
					break
		_:
			if alive:
				list = [target]
	if list.is_empty():
		return
	var scales := {}
	for e: Unit in list:
		scales[e] = scale
	echo_unit = user
	echo_sure = g == Group.LIGHT
	echo_condition = fam == Weapons.Type.DAGGER
	echo_push = 1 if fam == Weapons.Type.MACE else 0
	battle.log_message.emit("%s strikes again" % user.unit_name)
	var aim: Vector2i = list[0].cell
	battle._resolve(user, a, list, aim, "echo", scales)
	echo_unit = null
	echo_sure = false
	echo_condition = false
	echo_push = 0
	if fam == Weapons.Type.STAFF:
		var ground: Array = Weapons.SCHOOL_GROUND.get(user.weapon_for(a).school, [])
		if not ground.is_empty():
			battle.field.apply(ground[0], [aim])
			battle._ground_changed()

# --- A unit's own turn ---------------------------------------------------------------------------------------

## Battle._begin_turn, once the unit's turn state is reset: its sunder stacks tick down, and enemy Braziers burn it. Rows for ground_hurt.
static func on_turn_start(battle: Object, unit: Unit) -> Array:
	var rows: Array = []
	if unit.item_state.has(&"sunder_turns"):
		var left := _stacks(unit, &"sunder_turns") - 1
		if left <= 0:
			for key: StringName in [&"sunder_turns", &"sunder_ac", &"sunder_save"]:
				unit.item_state.erase(key)
		else:
			unit.item_state[&"sunder_turns"] = left
	var best := 0
	for w: Unit in battle.units:
		if w.side == unit.side or not w.is_alive() or w.is_down() or not has(w, BRAZIER):
			continue
		var aura := _brazier(battle, w, unit)
		if Grid.distance(w.cell, unit.cell) <= aura[0]:
			best = maxi(best, aura[1])
	if best > 0:
		battle.log_message.emit("%s is scorched by a Radiant Brazier" % unit.unit_name)
		var row: Dictionary = battle._apply_damage(null, unit, best, {}, Ability.DamageType.MAGICAL)
		row["tier_word"] = "BRAZIER"
		rows.append(row)
	return rows

## [radius, damage] of `w`'s Brazier on `unit`.
static func _brazier(battle: Object, w: Unit, unit: Unit) -> Array:
	var radius := 2
	var dmg := 3
	match family(w):
		Weapons.Type.SPEAR:
			radius = 3
			dmg = 2
		Weapons.Type.DAGGER:
			radius = 1
			dmg = 5
		Weapons.Type.AXE, Weapons.Type.MACE:
			radius = 1
			dmg = 5
		Weapons.Type.BOW, Weapons.Type.CROSSBOW:
			radius = 3
			dmg = 2
	match family(w):
		Weapons.Type.AXE:
			var others := 0
			for e: Unit in _enemies(battle, w):
				if e != unit and Grid.distance(e.cell, w.cell) <= radius:
					others += 1
			dmg += mini(others, 3)
		Weapons.Type.MACE:
			if Rules.back_blocked(w, unit, battle.units):
				dmg += 2
		Weapons.Type.BOW:
			var bow = w.weapon_for(null)
			if bow.ability != null and Grid.distance(w.cell, unit.cell) >= Rules.range_of(w, bow.ability):
				dmg += 2
		Weapons.Type.CROSSBOW:
			if unit.height < w.height:
				dmg += 2
	return [radius, dmg]

## Unit.pay_walk: tiles walked this turn, for Twinstrike Bracer.
static func on_walk(u: Unit, tiles: int) -> void:
	if u.item_passives.is_empty():
		return
	u.item_state[&"walked"] = _stacks(u, &"walked") + tiles

## Unit.go_down: Reaper's Meter loses every stack.
static func on_down(u: Unit) -> void:
	u.item_state.erase(&"reaper")

# --- Numbers Rules and Unit read -----------------------------------------------------------------------------

static func range_bonus(u: Unit, a: Ability) -> int:
	if u == null or a == null or u.item_passives.is_empty():
		return 0
	var bonus := 0
	var fam := family(u)
	if is_weapon_attack(u, a):
		if has(u, REAPER):
			bonus += _stacks(u, &"reap_reach")
			if group(u) == Group.RANGED and _stacks(u, &"reaper") >= 3:
				bonus += 1
		if _primed(u):
			if fam == Weapons.Type.SPEAR:
				bonus += 1
			elif group(u) == Group.RANGED:
				bonus += 2
	elif has(u, SURGE) and group(u) == Group.RANGED and is_skill(a):
		bonus += 1
	return bonus

## Percent points to hit: Reaper's Meter on a Bow, Sundering Chain stacks on the target.
static func accuracy(attacker: Unit, target: Unit) -> int:
	var total := 0
	if attacker != null and has(attacker, REAPER) and _stacks(attacker, &"reaper") >= 3 and family(attacker) == Weapons.Type.BOW:
		total += 10
	if target != null:
		total += 5 * _stacks(target, &"sunder_ac")
	return total

static func save_penalty(target: Unit) -> int:
	return _stacks(target, &"sunder_save") if target != null else 0

static func ap_discount(u: Unit, a: Ability) -> float:
	return 1.0 if _primed(u) and group(u) == Group.LIGHT and is_weapon_attack(u, a) else 0.0

static func move_bonus(u: Unit) -> int:
	return _stacks(u, &"reap_move")

static func charge_bonus(u: Unit) -> float:
	return 0.05 * _stacks(u, &"reaper") if has(u, REAPER) and group(u) == Group.STAFF else 0.0

static func extra_push(u: Unit, a: Ability) -> int:
	var extra := echo_push if echo_unit == u else 0
	if _primed(u) and family(u) == Weapons.Type.MACE and is_weapon_attack(u, a):
		extra += 1
	return extra

## A Crossbow that may shoot after moving: a primed Ember Edge, or Reaper's Meter at 3 stacks once a turn.
static func may_fire_after_moving(u: Unit, a: Ability) -> bool:
	if family(u) != Weapons.Type.CROSSBOW or not is_weapon_attack(u, a):
		return false
	return _primed(u) or has(u, REAPER) and _stacks(u, &"reaper") >= 3 and not u.item_state.has(&"reap_xbow_used")

static func ignores_adjacent_disadvantage(u: Unit, a: Ability) -> bool:
	return _primed(u) and family(u) == Weapons.Type.BOW and is_weapon_attack(u, a)

## A reason the family's condition counts as met without its position: an echo from behind, or a primed Ember Edge on a Dagger. "" otherwise.
static func forced_condition(u: Unit, a: Ability) -> String:
	if echo_unit == u and echo_condition:
		return "the repeat counts as from behind"
	if _primed(u) and family(u) == Weapons.Type.DAGGER and is_weapon_attack(u, a):
		return "Ember Edge"
	return ""

static func sure_hit(u: Unit) -> bool:
	return echo_unit == u and echo_sure

# --- Forecast ------------------------------------------------------------------------------------------------

## `units`: everyone in the fight, for Cleaver Teeth's targets.
static func forecast_lines(attacker: Unit, target: Unit, a: Ability, units: Array = []) -> Array[String]:
	var lines: Array[String] = []
	var hostile := target != null and attacker.side != target.side
	if has(attacker, FURY) and hostile:
		if _focused_on(attacker, target):
			lines.append("Focus: +%d damage (Focused x%d)" % [2 * _stacks(attacker, &"fury"), _stacks(attacker, &"fury")])
		elif _stacks(attacker, &"fury") > 0:
			lines.append("Focus: a new target starts again")
	if has(attacker, REAPER) and _stacks(attacker, &"reaper") > 0:
		lines.append("Reaper's Meter: +%d damage" % _stacks(attacker, &"reaper"))
	if _primed(attacker) and _ember_consumer(attacker, a):
		lines.append("Ember Edge: +6 damage")
	if has(attacker, COIL):
		lines.append("Stormcoil: %d charge%s, %d/%d to the next" % [_stacks(attacker, &"coil_charges"), "" if _stacks(attacker, &"coil_charges") == 1 else "s",
				_stacks(attacker, &"coil"), 2 if group(attacker) == Group.HEAVY else 3])
	if has(attacker, SURGE):
		if not is_weapon_attack(attacker, a) and (is_skill(a) or is_spell(a)) and _big_cast(a, 1):
			lines.append("Spellsurge Crown: +25%")
		elif is_weapon_attack(attacker, a) and attacker.item_state.has(&"surge_lit"):
			lines.append("Spellsurge Crown: +2 damage")
	if has(attacker, CLEAVER) and hostile and is_weapon_attack(attacker, a) and not units.is_empty():
		var enemies: Array = []
		for e: Unit in units:
			if e.side != attacker.side and e.is_alive() and not e.is_down():
				enemies.append(e)
		var picked := cleave_targets(enemies, attacker, a, [target], target.cell)
		if not (picked[0] as Array).is_empty():
			var names: Array[String] = []
			for e: Unit in picked[0]:
				names.append(e.unit_name)
			lines.append("Cleaver Teeth: also %s for %d%%" % [", ".join(names), roundi(100 * float(picked[1]))])
	if target != null and _stacks(target, &"sunder_ac") > 0:
		lines.append("Sundered: -%d AC" % _stacks(target, &"sunder_ac"))
	if target != null and _stacks(target, &"sunder_save") > 0:
		lines.append("Sundered: -%d to saves" % _stacks(target, &"sunder_save"))
	return lines
