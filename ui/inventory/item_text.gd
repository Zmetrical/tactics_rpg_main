extends RefCounted
## The one hover card for an item, wherever it shows: bag, paper doll, hotbar, rewards (ui/hud/tooltip_card.gd draws it).
## Order is what the player decides with: what it is, what it is good against, when it is better, what it adds, what it needs, then the words.
## The rules are written from the item's own numbers, so they cannot drift. The description adds only the words.

const AbilityText = preload("res://ui/shared/ability_text.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
## Where a long item name can split in two.
const COMPOUND_ENDS: Array[String] = ["SWORD", "STAFF", "BOOK", "BOW", "AXE", "HAMMER", "BLADE"]

const ARMOR_PIECES: Array[int] = [Item.ItemType.HEAD, Item.ItemType.TORSO, Item.ItemType.LEGS, Item.ItemType.BRACE]

static func tooltip(item: Item) -> Dictionary:
	var sections: Array[Dictionary] = []
	var keywords: Array[String] = []
	var subtitle := item.kind_label().to_upper()
	var stats := ""
	if item.is_weapon() and item.weapon_type != Weapons.Type.NONE:
		subtitle = "%s %s %s" % [Weapons.type_name(item.weapon_type).to_upper(), AbilityText.DOT, Item.HAND_NAMES[item.handedness].to_upper()]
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
	elif ARMOR_PIECES.has(item.item_type):
		subtitle = "%s %s %s" % [item.kind_label().to_upper(), AbilityText.DOT, Weapons.armor_name(item.armor_type).to_upper()]
	var worn: Array[String] = []
	for line in [item.defense_summary(), item.stat_summary()]:
		if line != "":
			worn.append(line)
	_add(sections, "WHILE WORN", Palette.INK_LIGHT, worn)
	if item.physical_armor != 0:
		keywords.append("Physical")
	if item.magic_barrier != 0:
		keywords.append("Magical")
	if item.requirement_summary() != "":
		_add(sections, "REQUIRES", Palette.INK_LIGHT, [item.requirement_summary()])
	if item.ability != null:
		_add(sections, "GRANTS", Palette.ACCENT, ["%s (%s AP)" % [item.ability.display_name, AbilityText.ap_str(item.ability.ap_cost)]])
	var words := lore(item)
	return {
		"title": item.display_name,
		"subtitle": subtitle,
		"stats": stats,
		"sections": sections,
		"keywords": keywords,
		"footer": [words] if words != "" else [],
	}

## "1D8 . RANGE 1 . 1.5 AP"
## An item's name for its box in the bag, as lines that fit `max_chars` wide and `max_lines` tall. Whole words where they fit. A word that
## doesn't is cut, never carried over a letter at a time, and a compound splits where it joins: SPELL / BOOK, SHOR / BOW. A box too small
## for all that keeps its main words: "Boots of Haste" becomes BOOT / HAST.
static func bag_label(item_name: String, max_chars: int, max_lines: int) -> Array[String]:
	var words := item_name.to_upper().split(" ", false)
	var width := maxi(max_chars, 1)
	var lines: Array[String] = []
	for word in words:
		if lines.size() > 0 and lines[-1].length() + 1 + word.length() <= width:
			lines[-1] += " " + word
			continue
		for part in _word_parts(word, width):
			lines.append(part)
	if lines.size() <= maxi(max_lines, 1):
		return lines
	lines.clear()
	for word in words:
		if word.length() > 2:   # "of", "the"
			lines.append(word.left(width))
	return lines.slice(maxi(lines.size() - maxi(max_lines, 1), 0))

static func _word_parts(word: String, width: int) -> Array[String]:
	if word.length() <= width:
		return [word]
	for tail: String in COMPOUND_ENDS:
		if word.ends_with(tail) and word.length() > tail.length():
			return [word.left(word.length() - tail.length()).left(width), tail.left(width)]
	return [word.left(width)]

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
