extends RefCounted
## The one hover card for an item, wherever it shows: stash, equipment window, hotbar, rewards (ui/hud/tooltip_card.gd draws it).
## Order is what the player decides with: what it is, what it is good against, when it is better, what it adds, then the words.
## The rules are written from the item's own numbers, so they cannot drift. The description adds only the words.

const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")

## `wielded`: the family in the wearer's Primary (Weapons.Type), so a weapon-variant item shows only its live line. -1: no wearer, every line shows.
static func tooltip(item: Item, wielded := -1) -> Dictionary:
	var sections: Array[Dictionary] = []
	var keywords: Array[String] = []
	var subtitle := item.kind_label().to_upper()
	var stats := ""
	if item.is_weapon() and item.weapon_type != Weapons.Type.NONE:
		subtitle = Weapons.type_name(item.weapon_type).to_upper()
		stats = _attack_stats(item)
		_add(sections, "HOW IT STRIKES", Palette.ACCENT, [Weapons.STRIKES.get(item.weapon_type, "")])
		var strong := Weapons.strong_against(item.weapon_type)
		_add(sections, "STRONG AGAINST", Palette.ACCENT, ["%s: +%d%% damage" % [strong, roundi((Weapons.MATCHUP_MULT - 1.0) * 100.0)]] if strong != "" else ["Nothing in particular"])
		var when := Weapons.advantage_text(item.weapon_type, item.school)
		if when != "":
			_add(sections, "ADVANTAGE WHEN", Palette.ACCENT, [when[0].to_upper() + when.substr(1)])
			keywords.append("Advantage")
		if item.school != &"":
			_add(sections, "SCHOOL", Palette.INK_LIGHT, [String(item.school).capitalize()])
	var worn: Array[String] = []
	for line in [item.defense_summary(), item.stat_summary()]:
		if line != "":
			worn.append(line)
	_add(sections, "WHILE WORN", Palette.INK_LIGHT, worn)
	if item.physical_armor != 0:
		keywords.append("Physical")
	if item.magic_barrier != 0:
		keywords.append("Magical")
	var effects: Array[String] = []
	for p in item.passives:
		if WeaponVariants.CARDS.has(p.id):
			effects.append_array(WeaponVariants.card_lines(p.id, wielded))
		else:
			effects.append(ItemEffects.passive_text(p))
	_add(sections, "EFFECTS", Palette.ACCENT, effects)
	if item.ability != null and item.ability.item_effect != &"":
		_add(sections, "ACTIVE", Palette.ACCENT, [_active_line(item.ability)])
	elif item.ability != null:
		_add(sections, "GRANTS", Palette.ACCENT, ["%s (%s AP)" % [item.ability.display_name, AbilityText.ap_str(item.ability.ap_cost)]])
	var words := lore(item)
	return {
		"title": item.display_name if item.count <= 1 else "%s x%d" % [item.display_name, item.count],
		"subtitle": subtitle,
		"stats": stats,
		"sections": sections,
		"keywords": keywords,
		"footer": [words] if words != "" else [],
	}

## "Healing Draught: 1 AP. Heals 10 HP." with the range and cooldown when it has them: all from its numbers.
static func _active_line(a: Ability) -> String:
	var costs: Array[String] = ["%s AP" % AbilityText.ap_str(a.ap_cost)]
	if a.cooldown_turns > 0:
		costs.append("cooldown %s" % AbilityText.turns_str(a.cooldown_turns))
	if a.range_tiles > 0:
		costs.append("range %d" % a.range_tiles)
	return "%s: %s. %s" % [a.display_name, ", ".join(costs), ItemEffects.active_text(a)]

## "1D8 . RANGE 1 . 1.5 AP"
static func _attack_stats(item: Item) -> String:
	if item.ability == null:
		return ""
	var parts: Array[String] = ["RANGE %d" % item.ability.range_tiles, "%s AP" % AbilityText.ap_str(item.ability.ap_cost)]
	if item.ability.damage_dice != "":
		parts.push_front(item.ability.damage_dice.to_upper())
	return (" %s " % AbilityText.DOT).join(parts)

## A weapon's description opens with a line of rules ("One-handed. Strong against Mail."), which the card already says.
static func lore(item: Item) -> String:
	var lines := item.description.split("\n", false)
	if item.is_weapon() and item.weapon_type != Weapons.Type.NONE and lines.size() > 1:
		lines.remove_at(0)
	return "\n".join(lines)

static func _add(sections: Array[Dictionary], heading: String, marker: Color, lines: Array) -> void:
	if not lines.is_empty():
		sections.append({"heading": heading, "marker": marker, "lines": lines})
