extends RefCounted
## What items do in a fight (docs/inventory/itemization.md). Static: Battle calls in, and the numbers live in the item's own data.
## An active is an Ability whose `item_effect` names one of a small set of effects, so a card can always be written from its numbers.

const Ability = preload("res://scripts/battle/ability.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")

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
		if pushed != null and pushed != user and (pushed.cell.x == user.cell.x or pushed.cell.y == user.cell.y):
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
			var armor := mini(amount, v.max_physical_armor - v.physical_armor)
			v.physical_armor += armor
			battle.log_message.emit("%s restores %d Armor" % [v.unit_name, armor])
			return _word_row(v, "+%d ARMOR" % armor)
		&"restore_barrier":
			var barrier := mini(amount, v.max_magic_barrier - v.magic_barrier)
			v.magic_barrier += barrier
			battle.log_message.emit("%s restores %d Barrier" % [v.unit_name, barrier])
			return _word_row(v, "+%d BARRIER" % barrier)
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
			return bump if not bump.is_empty() else row
		&"silence_save":
			var save: Dictionary = Rules.resolve_save(Rules.roll_d20(battle.rng), user, v, a)
			battle.log_message.emit("%s rolls %d vs DC %d" % [v.unit_name, int(save["total"]), int(save["dc"])])
			if save["success"]:
				return _word_row(v, "RESISTED")
			v.add_status(Tuning.EFFECT_TIER3[Unit.StatusCategory.MAGICAL], maxi(amount, 1))
			return _word_row(v, "SILENCED")
	return {}

## A row with no blow in it: only a word over the unit.
static func _word_row(v: Unit, word: String) -> Dictionary:
	return {"unit": v, "amount": 0, "effect": true, "tier_word": word, "info": {}, "died": false, "hp_after": v.hp, "report": {}}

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
			line = around + "restore %d Physical Armor." % n if r > 0 else "Restores %d Physical Armor." % n
		&"restore_barrier":
			line = around + "restore %d Magic Barrier." % n if r > 0 else "Restores %d Magic Barrier." % n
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
			line = "Target saves or is Silenced %d turn%s." % [maxi(n, 1), "" if n <= 1 else "s"]
		&"still":
			line = "Until your next turn, you gain no stacks and no bad statuses."
		&"reflect":
			line = "Until your next turn, melee attackers take %d%% of the damage they deal." % n
		&"haste_walk":
			line = "Doubles tiles per AP this turn." if n == 2 else "%dx tiles per AP this turn." % n
		&"rally_ap":
			line = around + "start their next turn with +%d AP, up to their maximum." % n
		&"obscure":
			line = "An ally is Obscured until their next turn."
		&"rescue":
			line = "Stands a Down ally up at %d%% HP, with no flask charge." % roundi(Tuning.RESCUE_HP_RATIO * 100.0)
	if a.uses_per_battle == 1:
		line += " Once per battle."
	elif a.uses_per_battle > 1:
		line += " %d times per battle." % a.uses_per_battle
	return line
