extends RefCounted
## THE connection point between your unit data and the new HUD.
##
## Every HUD widget (unit panel, hover preview, target panel, action menu) renders plain
## Dictionaries and never sees a Unit. To feed the HUD from different data, change only this file.
## Field mapping, all read from scripts/battle/unit.gd:
##   hp / max_hp                      -> unit.hp / unit.max_hp
##   barrier / max_barrier (Magic Barrier) -> unit.magic_barrier / unit.max_magic_barrier
##   armor / max_armor                -> unit.physical_armor / unit.max_physical_armor
##   fracture (0-7, counters Magic Barrier) -> unit.fracture_stacks
##   shred (0-7, counters Armor)        -> unit.armor_shred_stacks
##   ap / max_ap                      -> unit.ap, unit.max_ap
##   energy, yielded, drained         -> unit.energy_held(), unit.yielded, unit.is_drained()

const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const AttackForecast = preload("res://ui/hud/attack_forecast.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const SideTint = preload("res://ui/shared/side_tint.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const SPELL_SLOTS := 12   # Hotbar.SPELL_COLS * ROWS

## Everything the unit panel, hover preview and target panel draw.
static func build(u: Unit) -> Dictionary:
	var view := {
		"name": "%s, DOWN %d" % [u.unit_name, u.down_turns] if u.is_down() else u.unit_name,
		"team": String((u.title + " " + Weapons.armor_name(u.armor_type)) if u.title != "" and u.title != u.unit_name else Weapons.armor_name(u.armor_type)).to_upper(),   # class and armor, in the side's colour
		"accent": SideTint.color_for(u.side),
		"letter": u.unit_name.substr(0, 1).to_upper(),
		"hp": u.hp, "max_hp": u.max_hp,
		"barrier": u.magic_barrier, "max_barrier": u.max_magic_barrier,
		"armor": u.physical_armor, "max_armor": u.max_physical_armor,
		"fracture": u.fracture_stacks,
		"shred": u.armor_shred_stacks,
		"max_stacks": Tuning.MAX_STACKS,
		"ap": u.ap, "max_ap": u.max_ap,
		"energy": u.energy_held(), "yielded": u.yielded, "drained": u.is_drained(),
		"skills_used": u.skill_slots_used(), "skills_max": u.skill_slots,
		"sprite_tex": null,
		"sprite_rect": Rect2(),
	}
	# Same lookup stage_3d.gd uses to pick the unit's sprite block.
	var file_name := u.data.resource_path.get_file().get_basename()
	var tex := UnitSprites.sheet_for(file_name)
	if tex != null:
		view["sprite_tex"] = tex
		view["sprite_rect"] = UnitSprites.frame_rect(file_name, UnitSprites.Row.FRONT, UnitSprites.IDLE_FRAME)
	return view

## Stand-in for an area / tile-locked cast aimed at a tile with no unit on it.
static func tile(cell: Vector2i, accent: Color) -> Dictionary:
	return {
		"name": "TILE %d,%d" % [cell.x, cell.y], "team": "AREA", "accent": accent, "letter": "+",
		"hp": 0, "max_hp": 0, "barrier": 0, "max_barrier": 0, "armor": 0, "max_armor": 0,
		"fracture": 0, "shred": 0, "max_stacks": Tuning.MAX_STACKS,
		"ap": 0.0, "max_ap": 0.0, "energy": 0, "yielded": 0, "drained": false, "skills_used": 0, "skills_max": 0, "sprite_tex": null, "sprite_rect": Rect2(),
	}

## Action-menu rows, in the unit's own ability order. `id` is the index into unit.abilities
## (Ability has no id field, so the index is the action_id; see BattleUI.action_chosen).
static func actions(u: Unit, can_act: bool) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for i in u.abilities.size():
		var a: Ability = u.abilities[i]
		rows.append({
			"id": i,
			"name": a.display_name,
			"cost": AbilityText.cost_name(a),
			"usable": can_act and u.can_use(a),
			"cooldown": u.cooldown_left(a),
			"spell": AbilityText.is_spell(a),
			"detail": AbilityText.brief(a),
		})
	return rows

## Short text for a slot that has no icon: "MAIN" for an empty Main slot.
const SLOT_SHORT := {
	Equipment.Slot.PRIMARY: "PRIM", Equipment.Slot.SECONDARY: "SEC",
	Equipment.Slot.MAIN_1: "MAIN", Equipment.Slot.MAIN_2: "MAIN", Equipment.Slot.MAIN_3: "MAIN",
	Equipment.Slot.MAIN_4: "MAIN", Equipment.Slot.MAIN_5: "MAIN", Equipment.Slot.MAIN_6: "MAIN",
	Equipment.Slot.BACK_1: "BACK", Equipment.Slot.BACK_2: "BACK", Equipment.Slot.BACK_3: "BACK",
}

## Everything the bottom hotbar draws for the current unit. Plain data, no Unit inside:
##   weapons         Primary + Secondary cells (big slots)
##   weapon_actions  abilities granted by worn weapons, in the unit's own order
##   spells          every other ability
##   items           the 6 Main cells
##   backpack        the 3 Backpack cells
##   battery, borrowed  the Battery bar
##   walk_text  the AP bar's tooltip
## An ability row: id (index into unit.abilities), name, short, cost, usable, icon, tip (tooltip data).
## A gear cell: slot, has_item, short, long, icon, tip.
static func hotbar(u: Unit, can_act: bool) -> Dictionary:
	var granted := u.equipment.granted_abilities()
	var item_actives := u.equipment.item_actives()
	var weapon_rows: Array[Dictionary] = []
	var spell_rows: Array[Dictionary] = []
	var move_rows: Array[Dictionary] = []
	for i in u.abilities.size():
		var a: Ability = u.abilities[i]
		if item_actives.has(a):
			continue   # it shows on its item's cell
		var row := _ability_row(u, a, i, can_act)
		if granted.has(a):
			weapon_rows.append(row)
		elif Opportunities.is_move_action(a):
			move_rows.append(row)
		else:
			spell_rows.append(row)
	# Dash, Jump, Disengage and Pass end the bar, in the same place whatever the unit has learned.
	while spell_rows.size() < SPELL_SLOTS - move_rows.size():
		spell_rows.append({})
	spell_rows.append_array(move_rows)
	return {
		"weapons": _gear_cells(u, Equipment.WEAPON_SLOTS, can_act), "weapon_actions": weapon_rows, "spells": spell_rows,
		"items": _gear_cells(u, Equipment.MAIN_SLOTS, can_act), "backpack": _gear_cells(u, Equipment.BACK_SLOTS, can_act),
		"battery": u.battery.duplicate(), "borrowed": u.borrowed, "walk_text": _walk_text(u),
		"ap": u.ap, "max_ap": u.max_ap,
		"skills_used": u.skill_slots_used(), "skills_max": u.skill_slots,
	}

## What a walk costs: "2.5 TILES/AP", and any tile already paid for.
static func _walk_text(u: Unit) -> String:
	var line := "%s TILES/AP" % AbilityText.ap_str(u.tiles_per_ap())
	var paid := floori(u.stride)
	return "%d PAID  %s" % [paid, line] if paid > 0 else line

static func _ability_row(u: Unit, a: Ability, index: int, can_act: bool) -> Dictionary:
	var icon: Texture2D = null
	for slot in Equipment.ALL_SLOTS:
		var worn: Item = u.equipment.get_item(slot)
		if worn != null and worn.ability == a:
			icon = worn.icon
			break
	# AP cost of each tier the ability has (index 0 = Base). A plain attack has just one entry.
	var tier_costs: Array[float] = []
	var tier_pips: Array = []
	for t in range(1, AbilityText.tier_count(a) + 1):
		tier_costs.append(a.ap_cost_for_tier(t))
		tier_pips.append(u.pips_for(a, t))
	return {
		"id": index,
		"name": a.display_name,
		"short": _short(a.display_name),
		"cost": AbilityText.ap_str(a.ap_cost_for_tier(1)),
		"ap_cost": a.ap_cost_for_tier(1),
		"tier_costs": tier_costs,
		"tier_pips": tier_pips,
		"usable": can_act and u.can_use(a),
		"cooldown": u.cooldown_left(a),
		"icon": icon,
		"tip": AbilityText.tooltip(u, a, can_act),
	}

static func _gear_cells(u: Unit, slots: Array[int], can_act: bool) -> Array[Dictionary]:
	var cells: Array[Dictionary] = []
	for slot in slots:
		cells.append(_gear_cell(u, slot, can_act))
	return cells

## A Main item with an active aims like an ability: action_id is its index into unit.abilities, -1 for anything else.
static func _gear_cell(u: Unit, slot: int, can_act: bool) -> Dictionary:
	var item: Item = u.equipment.get_item(slot)
	var active: Ability = item.ability if item != null and Equipment.is_main_slot(slot) and item.ability != null else null
	return {
		"slot": slot,
		"has_item": item != null,
		"short": _short(item.display_name) if item != null else SLOT_SHORT[slot],
		"long": slot_name(item.display_name) if item != null else Equipment.slot_label(slot),
		"icon": item.icon if item != null else null,
		"tip": _gear_tip(slot, item, _wielded(u)),
		"action_id": u.abilities.find(active) if active != null else -1,
		"usable": active != null and can_act and u.can_use(active),
		"cooldown": u.cooldown_left(active) if active != null else 0,
		"charged": item != null and ItemEffects.holds_charges(item),
		"count": ItemEffects.charges(u) if item != null and ItemEffects.holds_charges(item) else (item.count if item != null else 0),
		"ap_cost": active.ap_cost_for_tier(1) if active != null else 0.0,
	}

## Secondary and the Backpack give nothing, and their cards say so.
## The wielded weapon's family, so a weapon-variant item's card shows only its live line.
static func _wielded(u: Unit) -> int:
	var primary: Item = u.equipment.get_item(Equipment.Slot.PRIMARY)
	return primary.weapon_type if primary != null else 0

static func _gear_tip(slot: int, item: Item, wielded := -1) -> Dictionary:
	var carried := slot == Equipment.Slot.SECONDARY or Equipment.is_back_slot(slot)
	if item == null:
		return {
			"title": Equipment.slot_label(slot),
			"subtitle": "EMPTY",
			"body": "%sClick to open the equipment window." % ("Gives nothing until moved. " if carried else ""),
		}
	var tip := ItemText.tooltip(item, wielded)
	if carried:
		var footer: Array = tip["footer"]
		footer.append("Carried in %s: gives nothing until moved." % Equipment.slot_label(slot))
	return tip

## A name without its rarity word, for a slot big enough to hold it.
static func _plain_name(text: String) -> String:
	for rarity: String in ["Common ", "Uncommon ", "Rare "]:
		if text.begins_with(rarity):
			return text.trim_prefix(rarity)
	return text

## A name for a big slot, which holds about this many letters a line: a longer word is split in two with a hyphen, so it never breaks anywhere.
const SLOT_LINE := 8
const WORD_ENDS: Array[String] = ["sword", "staff", "blade", "warden", "glass", "cairn", "bane"]   # a compound splits here; anything else at its middle

static func slot_name(text: String) -> String:
	var out := PackedStringArray()
	for word in _plain_name(text).split(" ", false):
		if word.length() > SLOT_LINE:
			var cut := word.length() / 2
			for end in WORD_ENDS:
				if word.to_lower().ends_with(end) and word.length() > end.length():
					cut = word.length() - end.length()
			out.append("%s-\n%s" % [word.substr(0, cut), word.substr(cut)])
		else:
			out.append(word)
	return " ".join(out)

## Two stacked 4-letter words for a small slot, which a player can read: "Fire Bolt" -> "FIRE\nBOLT", "Common Iron Helm" -> "IRON\nHELM".
static func _short(text: String) -> String:
	var words := _plain_name(text).strip_edges().split(" ", false)
	var lines := PackedStringArray()
	for i in range(maxi(words.size() - 2, 0), words.size()):
		lines.append(words[i].substr(0, 4).to_upper())
	return "\n".join(lines)

## Attack preview for the target panel. `row` is an AttackForecast.build() dictionary (plus an
## optional "scale" for spell echoes). Display only: the soak order mirrors Unit.take_damage
## (resistance if enabled, then the matching ablative pool, the rest hits HP) on the AVERAGE roll.
static func forecast(row: Dictionary, ability: Ability, tier: int, extra_targets: int, foot: String) -> Dictionary:
	var defender: Unit = row["defender"]
	var scale: float = float(row.get("scale", 1.0))
	var attacker: Unit = row.get("attacker")
	var lo := roundi(int(row["dmg_min"]) * scale)
	var hi := roundi(int(row["dmg_max"]) * scale)
	var avg: int = int(row["dmg"])
	var core := _core_damage(defender, ability, avg, attacker)
	var split := _soak(defender, ability, avg, attacker)
	return {
		"ability": ability.display_name,
		"tier": tier,
		"tiered": AbilityText.tier_count(ability) > 1,
		"chance_label": String(row["chance_label"]).to_upper(),
		"chance_text": row["chance_text"],
		"hit": int(row["hit"]),
		"crit": int(row["crit"]),
		"dmg_min": lo, "dmg_max": hi,
		"hp_now": defender.hp,
		"hp_after": maxi(defender.hp - core, 0),
		# What the average roll takes off each bar (armor / barrier first, the rest hits HP).
		"to_armor": split["armor"], "to_barrier": split["barrier"], "to_hp": mini(split["hp"], defender.hp),
		"extra_targets": extra_targets,
		"foot": foot,
		"no_damage": ability.item_effect != &"" and ability.damage_dice == "",
		# Charged casts commit to a tile or to the unit standing on it; the box shows the Tile / Unit buttons and the lock line.
		"lockable": ability.is_charged(), "lock_ticks": ability.charge_ticks(),
	}

## Forecast for a cast aimed at a tile with nobody on it (charged / area spells).
static func forecast_empty(ability: Ability, tier: int, foot: String) -> Dictionary:
	var dice := _dice(ability.damage_dice)
	return {
		"ability": ability.display_name, "tier": tier, "tiered": AbilityText.tier_count(ability) > 1, "chance_label": "HIT", "hit": -1, "crit": -1,
		"dmg_min": maxi(dice.x + ability.damage_bonus, 0), "dmg_max": maxi(dice.x * dice.y + ability.damage_bonus, 0),
		"hp_now": 0, "hp_after": 0, "to_armor": 0, "to_barrier": 0, "to_hp": 0, "extra_targets": 0, "foot": foot,
		"no_damage": ability.item_effect != &"" and ability.damage_dice == "",
		"lockable": ability.is_charged(), "lock_ticks": ability.charge_ticks(),
	}

## What the forecast box shows the moment an ability is SELECTED, before any target is picked: its name, its tier
## (tiered spells only) and the damage range. `aim` tells the box to hide the hit / HP numbers and ask for a target.
static func aim_forecast(ability: Ability, tier: int) -> Dictionary:
	var fc := forecast_empty(ability, tier, "PICK A TARGET" if ability.item_effect == &"" else "PICK A TARGET\n" + ItemEffects.active_text(ability))
	fc["aim"] = true
	return fc

static func _dice(text: String) -> Vector2i:
	if text == "":
		return Vector2i.ZERO
	var parts := text.to_lower().split("d")
	return Vector2i(parts[0].to_int(), parts[1].to_int())

## How `amount` splits across the defender's bars (mirrors Unit.take_damage): {armor, barrier, hp}.
static func _soak(defender: Unit, ability: Ability, amount: int, attacker: Unit = null) -> Dictionary:
	var physical := ability.damage_type == Ability.DamageType.PHYSICAL
	var dealt := amount
	if Tuning.APPLY_RESISTANCE_IN_TAKE_DAMAGE:
		dealt = maxi(roundi(amount * (1.0 - defender.resistance(physical))), 0)
	var defense := defender.physical_armor if physical else defender.magic_barrier
	var absorbed := mini(dealt - defender.pierced_amount(attacker, dealt, ability.damage_type), defense)
	return {
		"armor": absorbed if physical else 0,
		"barrier": 0 if physical else absorbed,
		"hp": dealt - absorbed,
	}

static func _core_damage(defender: Unit, ability: Ability, amount: int, attacker: Unit = null) -> int:
	var physical := ability.damage_type == Ability.DamageType.PHYSICAL
	var dealt := amount
	if Tuning.APPLY_RESISTANCE_IN_TAKE_DAMAGE:
		dealt = maxi(roundi(amount * (1.0 - defender.resistance(physical))), 0)
	var defense := defender.physical_armor if physical else defender.magic_barrier
	return dealt - mini(dealt - defender.pierced_amount(attacker, dealt, ability.damage_type), defense)
