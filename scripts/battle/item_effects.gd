extends RefCounted
## What items do in a fight (docs/inventory/itemization.md). Static: Battle calls in, and the numbers live in the item's own data.
## An active is an Ability whose `item_effect` names one of a small set of effects, so a card can always be written from its numbers.

const Ability = preload("res://scripts/battle/ability.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemPassive = preload("res://scripts/inventory/item_passive.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")

## These act on the user, wherever it was aimed.
const ON_SELF: Array[StringName] = [&"gain_pip", &"still", &"reflect", &"haste_walk", &"spend_charges", &"lifesteal_up"]
## These reach one ally, or with effect_radius every ally around the aim, the user included.
const ON_ALLIES: Array[StringName] = [&"heal", &"restore_armor", &"restore_barrier", &"rally_ap", &"cleanse", &"obscure"]

# --- Finding the item ------------------------------------------------------------

## The Main slot holding the item behind `a`, or NONE. A backpacked item isn't found, so it can't be used.
static func holder_slot(u: Unit, a: Ability) -> int:
	for slot in Equipment.MAIN_SLOTS:
		var item: Item = u.equipment.get_item(slot)
		if item != null and item.ability == a:
			return slot
	return Equipment.Slot.NONE

## The one passive of this id it has on, the strongest if it wears copies: they never stack. Null when it has none.
static func passive(u: Unit, id: StringName) -> ItemPassive:
	var best: ItemPassive = null
	for p: ItemPassive in u.item_passives:
		if p.id == id and (best == null or p.amount > best.amount):
			best = p
	return best

static func _amount(u: Unit, id: StringName) -> int:
	var p := passive(u, id)
	return roundi(p.amount) if p != null else 0

## The strongest aura of this id reaching `unit`, from a carrier who is up: a Down, dead or backpacked one gives nothing. 0 outside a fight.
static func aura_amount(battle: Object, unit: Unit, id: StringName) -> float:
	if battle == null:
		return 0.0
	var hostile_aura := id == &"aura_enemy_slow"
	var best := 0.0
	for u: Unit in battle.units:
		if u.item_passives.is_empty() or not u.is_alive() or u.is_down() or (u.side != unit.side) != hostile_aura:
			continue
		var p := passive(u, id)
		if p != null and Grid.distance(u.cell, unit.cell) <= p.radius:
			best = maxf(best, p.amount)
	return best

## One use of a consumable comes off its stack. The last one empties the slot.
static func _consume(u: Unit, slot: int) -> void:
	var item: Item = u.equipment.get_item(slot)
	if item == null or item.item_type != Item.ItemType.CONSUMABLE:
		return
	item.count -= 1
	if item.count <= 0:
		u.equipment.unequip(slot)

## A new fight: charges, hit counts, spent uses and item cooldowns start over. Skills keep their own cooldowns.
static func on_battle_start(u: Unit) -> void:
	u.item_state.clear()
	for slot in Equipment.ALL_SLOTS:
		var item: Item = u.equipment.get_item(slot)
		if item != null and item.ability != null:
			u.cooldowns.erase(item.ability)

# --- Aiming ----------------------------------------------------------------------

## Who an active would act on from `cell`. Empty for a surface, which aims at ground.
static func targets(battle: Object, user: Unit, a: Ability, cell: Vector2i) -> Array:
	var out: Array = []
	if a.item_effect == &"spend_charges" and charges(user) <= 0:
		return out
	if ON_SELF.has(a.item_effect):
		out.append(user)
	elif ON_ALLIES.has(a.item_effect):
		if a.effect_radius > 0:
			for u: Unit in battle.units:
				if u.is_alive() and u.side == user.side and Grid.distance(u.cell, cell) <= a.effect_radius:
					out.append(u)
		else:
			var ally: Unit = battle.unit_at(cell)
			if ally != null and ally.side == user.side:
				out.append(ally)
	elif a.item_effect == &"rescue":
		var fallen: Unit = battle.down_at(cell)
		if fallen != null and fallen.side == user.side:
			out.append(fallen)
	elif a.item_effect == &"push":
		var pushed: Unit = battle.unit_at(cell)
		if pushed != null and pushed != user and (Grid.offset(pushed.cell, user.cell).x == 0 or pushed.cell.y == user.cell.y):
			out.append(pushed)
	elif a.item_effect == &"silence_save":
		var hostile: Unit = battle.unit_at(cell)
		if hostile != null and hostile.side != user.side:
			out.append(hostile)
	return out

## In range, and something there to act on.
static func can_aim(battle: Object, user: Unit, a: Ability, cell: Vector2i) -> bool:
	if not Rules.legal_aim(user, a, user.cell, cell):
		return false
	if a.item_effect == &"place_surface":
		return battle.grid.can_aim_at(cell)
	return not targets(battle, user, a, cell).is_empty()

# --- Using an active -------------------------------------------------------------

## Battle.use_ability lands here once the unit could use it. False, with nothing spent, when the item isn't in a Main slot or the aim is wrong.
static func run_active(battle: Object, user: Unit, a: Ability, cell: Vector2i) -> bool:
	var slot := holder_slot(user, a)
	if slot == Equipment.Slot.NONE:
		battle.log_message.emit("%s needs its item in a Main slot" % a.display_name)
		return false
	if not can_aim(battle, user, a, cell):
		battle.log_message.emit("No valid target there")
		return false
	var victims := targets(battle, user, a, cell)
	user.spend(a)
	user.note_item_use(a)
	user.face_toward(cell)
	battle.ability_used.emit(user, a, cell)
	battle.log_message.emit("%s uses %s" % [user.unit_name, a.display_name])
	var results := _apply(battle, user, a, cell, victims)
	WeaponVariants.on_support(battle, user, a, victims)
	_consume(user, slot)
	results.append_array(battle._take_ruptures())
	battle._undo = {}   # the AP is spent: a walk taken back must not refund it
	if not results.is_empty():
		battle.action_executed.emit(user, a, cell, results, "")
	if battle.state != battle.State.ENDED:
		battle._set_state(battle.State.WAIT_INPUT)
	battle.resources_changed.emit()
	battle.check_end()
	return true

static func _apply(battle: Object, user: Unit, a: Ability, cell: Vector2i, victims: Array) -> Array:
	var results: Array = []
	if a.item_effect == &"place_surface":
		var cells: Array[Vector2i] = battle._tiles_around(cell, a.effect_radius)
		battle.field.apply(a.surface, cells)
		battle._ground_changed()
		return results
	for v: Unit in victims:
		var row: Dictionary = _apply_to(battle, user, a, v)
		if not row.is_empty():
			results.append(row)
	return results

## One unit's share of an active. A row for the fight to show, or {} when nothing is shown.
static func _apply_to(battle: Object, user: Unit, a: Ability, v: Unit) -> Dictionary:
	var amount := a.effect_amount
	match a.item_effect:
		&"heal":
			var healed: Dictionary = battle._heal(user, v, a, amount)
			battle.log_message.emit("%s heals %s for %d" % [user.unit_name, v.unit_name, int(healed["gain"])])
			return healed
		&"restore_armor":
			v.add_defense_buff(true, amount)   # Armor Up: ids kept from when Armor was a pool
			battle.log_message.emit("%s gains +%d Armor" % [v.unit_name, v.defense_buff(true)])
			return _word_row(v, "+%d ARMOR" % v.defense_buff(true))
		&"restore_barrier":
			v.add_defense_buff(false, amount)
			battle.log_message.emit("%s gains +%d Barrier" % [v.unit_name, v.defense_buff(false)])
			return _word_row(v, "+%d BARRIER" % v.defense_buff(false))
		&"gain_pip":
			var kept := 0
			for _i in maxi(amount, 1):
				if v.add_energy():
					kept += 1
			battle.log_message.emit("%s gains %d Energy" % [v.unit_name, kept] if kept > 0 else "%s's Battery is full: Energy lost" % v.unit_name)
			return _word_row(v, "+%d ENERGY" % kept)
		&"cleanse":
			var gone := 0
			for id: StringName in Tuning.BAD_STATUSES:
				if (amount <= 0 or gone < amount) and v.statuses.erase(id):
					gone += 1
			battle.log_message.emit("%s is cleansed" % v.unit_name if gone > 0 else "%s has nothing to cleanse" % v.unit_name)
			return _word_row(v, "CLEANSED")
		&"obscure":
			v.add_status(Tuning.STATUS_OBSCURED, maxi(amount, 1))
			return _word_row(v, "OBSCURED")
		&"still":
			v.statuses[Tuning.STATUS_STILL] = 1
			return _word_row(v, "STILL")
		&"reflect":
			v.statuses[Tuning.STATUS_REFLECT] = 1
			v.item_state[&"reflect"] = amount
			return _word_row(v, "SPINES")
		&"haste_walk":
			v.item_state[&"haste"] = amount
			return _word_row(v, "HASTE")
		&"lifesteal_up":
			v.item_state[&"lifesteal_mult"] = amount
			return _word_row(v, "LIFESTEAL x%d" % amount)
		&"spend_charges":
			var spent := charges(v)
			v.item_state.erase(&"charges")
			var mended: Dictionary = battle._heal(user, v, a, spent * amount)
			v.add_defense_buff(false, spent * amount)
			battle.log_message.emit("%s spends %d charges: +%d HP, +%d Barrier" % [v.unit_name, spent, int(mended["gain"]), v.defense_buff(false)])
			return mended
		&"rally_ap":
			v.item_state[&"rally_ap"] = amount
			return _word_row(v, "+%d AP NEXT TURN" % amount)
		&"rescue":
			v.stand_up(ceili(v.max_hp * Tuning.RESCUE_HP_RATIO))
			v.standing_on = battle.field.surface_at(v.cell)
			battle.log_message.emit("%s stands %s back up" % [user.unit_name, v.unit_name])
			battle.unit_rescued.emit(v)
			return {}
		&"push":
			var row := _word_row(v, "")
			row.erase("tier_word")
			var bump := {}
			for _i in maxi(amount, 1):
				bump = battle._push(user, v, row)
				if not bump.is_empty() or not v.is_alive():
					break
			if bump.is_empty():
				return row
			if row.has("pushed_from"):   # it moved before it hit something: the bump's row carries the slide
				bump["pushed_from"] = row["pushed_from"]
				bump["pushed_height"] = row["pushed_height"]
			return bump
		&"silence_save":
			var save: Dictionary = Rules.resolve_save(Rules.roll_d20(battle.rng), user, v, a)
			battle.log_message.emit("%s rolls %d vs DC %d" % [v.unit_name, int(save["total"]), int(save["dc"])])
			if save["success"]:
				return _word_row(v, "RESISTED")
			v.add_status(Tuning.EFFECT_TIER3[Unit.StatusCategory.MAGICAL], maxi(amount, 1) + 1)   # +1: its own turn start ticks one off before it acts
			return _word_row(v, "SILENCED")
	return {}

## A row with no blow in it: only a word over the unit.
static func _word_row(v: Unit, word: String) -> Dictionary:
	return {"unit": v, "amount": 0, "effect": true, "tier_word": word, "info": {}, "died": false, "hp_after": v.hp, "report": {}}

# --- Passives in a fight ---------------------------------------------------------

## What a blow really deals, and whether it adds stacks. The target's first hit since its own turn began meets its shield and its plate.
## Round means that: the game's clock has no rounds of its own. The ground and a Rupture have no attacker and don't count.
static func before_hit(attacker: Unit, victim: Unit, amount: int, damage_type: int) -> Dictionary:
	var out := {"amount": amount, "no_stacks": false}
	if attacker == null or amount <= 0 or victim.item_state.has(&"hit_taken"):
		return out
	if not victim.item_passives.is_empty():
		out["amount"] = maxi(amount - first_hit_less(victim), 0)
		out["no_stacks"] = damage_type == Ability.DamageType.PHYSICAL and passive(victim, &"first_hit_no_shred") != null
		victim.item_state[&"hit_taken"] = true
	return out

## What the target's item would take off the next blow: 0 once it has been hit this round. The forecast reads this too.
static func first_hit_less(victim: Unit) -> int:
	return 0 if victim.item_state.has(&"hit_taken") else _amount(victim, &"first_hit_less")

## A blow landed on an enemy and did damage: on-hit effects, never a chance. Rows for what the fight should show.
## `main` and `primary`: see WeaponVariants.on_hit.
static func on_landed_hit(battle: Object, attacker: Unit, victim: Unit, a: Ability, dealt_to_core: int, main := true, primary := true) -> Array:
	var rows: Array = []
	if attacker.item_passives.is_empty():
		return rows
	var physical := a.damage_type == Ability.DamageType.PHYSICAL
	var steal := passive(attacker, &"lifesteal")
	if steal != null and physical and dealt_to_core > 0 and attacker.is_alive():
		var gain := mini(roundi(dealt_to_core * steal.amount * float(attacker.item_state.get(&"lifesteal_mult", 1))), attacker.max_hp - attacker.hp)
		if gain > 0:
			attacker.hp += gain
			battle.log_message.emit("%s drinks %d HP from the blow" % [attacker.unit_name, gain])
			rows.append({"unit": attacker, "amount": 0, "gain": gain, "healed": true, "info": {}, "died": false, "hp_after": attacker.hp, "report": {}})
	rows.append_array(WeaponVariants.on_hit(battle, attacker, victim, a, main, primary))
	if not victim.is_alive():
		return rows
	if physical:
		var first := passive(attacker, &"shred_first_hit")
		if first != null and not attacker.item_state.has(&"shred_hit"):
			attacker.item_state[&"shred_hit"] = true
			victim.add_shred(roundi(first.amount))
		var bolt := passive(attacker, &"shred_each_bolt")
		if bolt != null:
			victim.add_shred(roundi(bolt.amount))
	var rust := passive(attacker, &"resist_down_on_hit")
	if rust != null:
		var had := int(victim.item_state.get(&"rust_stacks", 0)) if victim.has_status(Tuning.STATUS_RUSTED) else 0
		if victim.add_status(Tuning.STATUS_RUSTED, rust.every):
			var stacks := mini(had + 1, maxi(rust.max_charges, 1))
			victim.item_state[&"rust_stacks"] = stacks
			victim.item_state[&"rust"] = stacks * rust.amount
	var slow := passive(attacker, &"slow_every_n")
	if slow != null and slow.every > 0:
		var count := int(attacker.item_state.get(&"slow_hits", 0)) + 1
		if count >= slow.every:
			count = 0
			if victim.add_status(Tuning.EFFECT_TIER2[Unit.StatusCategory.PHYSICAL], roundi(slow.amount) + 1):   # +1: its own turn start ticks one off before it walks
				battle.log_message.emit("%s is Slow II" % victim.unit_name)
		attacker.item_state[&"slow_hits"] = count
	return rows

## A skill or spell was used: every enemy of the user carrying a tally, close enough, gains a charge.
static func note_skill_used(battle: Object, user: Unit, a: Ability) -> void:
	if a.get("skill_id") == null and a.get("spell_id") == null:
		return
	for u: Unit in battle.units:
		if u.item_passives.is_empty() or u.side == user.side or not u.is_alive():
			continue
		var p := passive(u, &"charge_on_enemy_skill")
		if p != null and Grid.distance(u.cell, user.cell) <= p.radius:
			u.item_state[&"charges"] = mini(charges(u) + maxi(roundi(p.amount), 1), p.max_charges)

static func charges(u: Unit) -> int:
	return int(u.item_state.get(&"charges", 0))

static func holds_charges(item: Item) -> bool:
	for p: ItemPassive in item.passives:
		if p.id == &"charge_on_enemy_skill":
			return true
	return false

static func opportunity_cost(u: Unit) -> float:
	return 0.0 if passive(u, &"free_opportunity") != null and not u.item_state.has(&"free_opp") else Tuning.AP_OPPORTUNITY_COST

static func advantage_bonus(u: Unit) -> int:
	return _amount(u, &"advantage_damage") if u != null else 0

static func extra_push(u: Unit) -> int:
	return _amount(u, &"push_extra")

static func bump_damage(u: Unit) -> int:
	var extra := _amount(u, &"bump_damage")
	return extra if extra > 0 else Tuning.PUSH_BUMP_DAMAGE

static func range_bonus(u: Unit) -> int:
	return _amount(u, &"range_bonus")

## A staff's basic spell, the wielded weapon's own attack, leaves ground behind if an item says so. Hit or miss, like a skill's ground.
static func leave_spell_surface(battle: Object, user: Unit, a: Ability, cell: Vector2i) -> void:
	var p := passive(user, &"spell_leaves_surface")
	if p == null or p.surface == &"" or a.damage_type != Ability.DamageType.MAGICAL:
		return
	var weapon: Item = user.weapon_for(a)
	if weapon != null and weapon.ability == a:
		battle.field.apply(p.surface, [cell])
		battle._ground_changed()

# --- Reflect ---------------------------------------------------------------------

## Melee means a weapon's own reach: a spell or a shot never counts.
static func is_melee(a: Ability) -> bool:
	return a.slot_level == 0 and (a.range_tiles == 1 or a.reach)

## The row for what a landed melee hit sends back at `attacker`, or {}.
static func reflect_row(battle: Object, attacker: Unit, victim: Unit, a: Ability, dealt: int) -> Dictionary:
	if dealt <= 0 or attacker == null or attacker == victim or not attacker.is_alive() or not victim.has_status(Tuning.STATUS_REFLECT) or not is_melee(a):
		return {}
	var back := roundi(dealt * int(victim.item_state.get(&"reflect", 0)) / 100.0)
	if back <= 0:
		return {}
	battle.log_message.emit("%s's spines bite %s" % [victim.unit_name, attacker.unit_name])
	var row: Dictionary = battle._apply_damage(null, attacker, back, {}, Ability.DamageType.PHYSICAL)
	row["tier_word"] = "SPINES"
	return row

# --- While exploring -------------------------------------------------------------

## A healing consumable in a Main slot can be drunk outside a fight, for free.
static func free_while_exploring(u: Unit, slot: int) -> bool:
	var item: Item = u.equipment.get_item(slot)
	return Equipment.is_main_slot(slot) and item != null and item.item_type == Item.ItemType.CONSUMABLE and item.ability != null and item.ability.item_effect == &"heal"

## The first Main slot with a healing potion, or -1: what a Rescue uses up.
static func potion_slot(u: Unit) -> int:
	for slot: int in Equipment.MAIN_SLOTS:
		if free_while_exploring(u, slot):
			return slot
	return -1

static func use_potion(u: Unit) -> void:
	var slot := potion_slot(u)
	if slot >= 0:
		_consume(u, slot)

## Drinks it, if the unit is alive and hurt. False, and nothing used, otherwise.
static func use_exploring(u: Unit, slot: int) -> bool:
	if not free_while_exploring(u, slot) or u.hp <= 0 or u.hp >= u.max_hp:
		return false
	u.hp = mini(u.hp + u.equipment.get_item(slot).ability.effect_amount, u.max_hp)
	_consume(u, slot)
	return true

# --- Words -----------------------------------------------------------------------

## What the active does, written from its numbers: the card and the forecast both say this.
static func active_text(a: Ability) -> String:
	var n := a.effect_amount
	var r := a.effect_radius
	var around := "Allies within %d " % r
	var line := ""
	match a.item_effect:
		&"heal":
			line = around + "heal %d HP." % n if r > 0 else "Heals %d HP." % n
		&"restore_armor":
			line = around + "gain +%d Armor for 2 turns." % n if r > 0 else "+%d Armor for 2 turns." % n
		&"restore_barrier":
			line = around + "gain +%d Barrier for 2 turns." % n if r > 0 else "+%d Barrier for 2 turns." % n
		&"gain_pip":
			line = "Gain %d Energy of your type." % maxi(n, 1)
		&"cleanse":
			line = "Removes all bad statuses." if n <= 0 else "Removes %d bad status%s." % [n, "" if n == 1 else "es"]
		&"place_surface":
			var word := String(a.surface).capitalize()
			line = "Leaves %s, radius %d." % [word, r] if r > 0 else "Leaves %s on one tile." % word
		&"push":
			line = "Pushes a unit in a straight line, %d tile%s. Blocked, it takes a bump." % [maxi(n, 1), "" if n <= 1 else "s"]
		&"silence_save":
			line = "Target saves or is Silenced III %d turn%s." % [maxi(n, 1), "" if n <= 1 else "s"]
		&"still":
			line = "Until your next turn, you gain no stacks and no bad statuses."
		&"reflect":
			line = "Until your next turn, melee attackers take %d%% of the damage they deal." % n
		&"haste_walk":
			line = "Doubles tiles per AP this turn." if n == 2 else "%dx tiles per AP this turn." % n
		&"rally_ap":
			line = around + "start their next turn with +%d AP, up to their maximum." % n
		&"obscure":
			line = "An ally is Obscured I until their next turn."
		&"rescue":
			line = "Stands a Down ally up at %d%% HP, without using up a potion." % roundi(Tuning.RESCUE_HP_RATIO * 100.0)
		&"spend_charges":
			line = "Spends every charge: heal %d HP and gain +%d Barrier for 2 turns per charge." % [n, n]
		&"lifesteal_up":
			line = "Until your next turn, this item's lifesteal is multiplied by %d." % n
	if a.uses_per_battle == 1:
		line += " Once per battle."
	elif a.uses_per_battle > 1:
		line += " %d times per battle." % a.uses_per_battle
	return line

const ORDINALS := {2: "second", 3: "third", 4: "fourth", 5: "fifth"}

static func _percent(fraction: float) -> int:
	return roundi(fraction * 100.0)

## One sentence for an item's card, written from the passive's numbers.
static func passive_text(p: ItemPassive) -> String:
	var whole := roundi(p.amount)
	match p.id:
		&"aura_hp_regen":
			return "Aura %d: allies +%d HP each turn." % [p.radius, whole]
		&"aura_magic_resist":
			return "Aura %d: allies +%d Barrier." % [p.radius, whole]
		&"aura_physical_resist":
			return "Aura %d: allies +%d Armor." % [p.radius, whole]
		&"aura_enemy_slow":
			return "Aura %d: enemies walk %d fewer tile%s per AP." % [p.radius, whole, "" if whole == 1 else "s"]
		&"first_hit_less":
			return "The first hit each round deals %d less." % whole
		&"first_hit_no_shred":
			return "The first hit each round adds no Armor Shred."
		&"shred_first_hit":
			return "Your first landed physical hit each turn adds %d Armor Shred." % whole
		&"shred_each_bolt":
			return "Each landed physical hit adds %d Armor Shred." % whole
		&"resist_down_on_hit":
			return "A landed hit lowers the target's Armor by %d for %d turns, down to -%d." % [whole, p.every, roundi(p.amount * p.max_charges)]
		&"slow_every_n":
			return "Every %s landed hit leaves the target Slow II %d turn%s." % [ORDINALS.get(p.every, "%dth" % p.every), whole, "" if whole == 1 else "s"]
		&"lifesteal":
			return "Heals %d%% of the physical damage you deal to Core Health." % _percent(p.amount)
		&"ignore_obscured":
			return "Ignores Obscured I."
		&"tier_discount":
			return "Your first tier-up each turn costs %d less Energy." % whole
		&"no_opportunity":
			return "Walking away draws no opportunity attack."
		&"advantage_damage":
			return "A hit with Advantage deals +%d." % whole
		&"free_opportunity":
			return "The first opportunity attack each round costs no AP."
		&"push_extra":
			return "Pushes %d more tile%s." % [whole, "" if whole == 1 else "s"]
		&"bump_damage":
			return "A bump deals %d." % whole
		&"range_bonus":
			return "+%d maximum range." % whole
		&"spell_leaves_surface":
			return "The basic spell leaves %s on the target's tile." % String(p.surface).capitalize()
		&"charge_on_enemy_skill":
			return "Gains %d charge when an enemy within %d tiles uses a skill, up to %d." % [whole, p.radius, p.max_charges]
	if WeaponVariants.CARDS.has(p.id):
		return String(WeaponVariants.CARDS[p.id]["core"])
	return ""

## Every line the forecast adds for what items would do on this blow, on either side.
static func forecast_lines(attacker: Unit, target: Unit, a: Ability, all_units: Array) -> Array[String]:
	var lines: Array[String] = []
	var physical := a.damage_type == Ability.DamageType.PHYSICAL
	var hostile := attacker.side != target.side
	if hostile:
		var slow := passive(attacker, &"slow_every_n")
		if slow != null and slow.every > 0:
			lines.append("Every %s hit Slows: this is hit %d" % [ORDINALS.get(slow.every, "%dth" % slow.every), int(attacker.item_state.get(&"slow_hits", 0)) + 1])
		var steal := passive(attacker, &"lifesteal")
		if steal != null and physical:
			lines.append("Heals %d%% of Core damage" % _percent(steal.amount * float(attacker.item_state.get(&"lifesteal_mult", 1))))
		var first := passive(attacker, &"shred_first_hit")
		if first != null and physical and not attacker.item_state.has(&"shred_hit"):
			lines.append("First hit this turn: +%d Armor Shred" % roundi(first.amount))
		var bolt := passive(attacker, &"shred_each_bolt")
		if bolt != null and physical:
			lines.append("On hit: +%d Armor Shred" % roundi(bolt.amount))
		var rust := passive(attacker, &"resist_down_on_hit")
		if rust != null:
			lines.append("On hit: Armor -%d for %d turns" % [roundi(rust.amount), rust.every])
		var extra := advantage_bonus(attacker)
		if extra > 0 and Rules.get_roll_mode(attacker, target, a, all_units) == Rules.Mode.ADV:
			lines.append("Advantage: +%d damage" % extra)
		if first_hit_less(target) > 0:
			lines.append("Target's first hit this round: %d less" % first_hit_less(target))
		if physical and passive(target, &"first_hit_no_shred") != null and not target.item_state.has(&"hit_taken"):
			lines.append("Target's first hit this round: no Armor Shred")
		if target.has_status(Tuning.STATUS_REFLECT) and is_melee(a):
			lines.append("Spines: %d%% comes back at you" % int(target.item_state.get(&"reflect", 0)))
		if target.has_status(Tuning.STATUS_STILL):
			lines.append("Target is Still: no stacks")
		lines.append_array(WeaponVariants.forecast_lines(attacker, target, a, all_units))
	return lines
