extends SceneTree
## godot --headless -s res://scripts/tests/ability_card_test.gd  Every ability's hover card: real numbers, whole AP, no marks left, and how tall it gets.
## Prints PASS / FAIL lines.

const Ability = preload("res://scripts/battle/ability.gd")
const AbilityCard = preload("res://ui/hud/ability_card.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const CostPips = preload("res://ui/hud/cost_pips.gd")
const ElectricSpells = preload("res://scripts/spells/aeromancy/electric_spells.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var failed := 0

func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var fighter := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	var mage := Unit.new(load("res://data/units/mage.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	var abilities: Array = []
	abilities.append_array(SkillCatalog.all())
	abilities.append_array(ElectricSpells.all())
	abilities.append_array(fighter.abilities)
	abilities.append_array(mage.abilities)
	for skill in SkillCatalog.all():   # every catalog skill, not only the two units' own
		if not abilities.has(skill):
			abilities.append(skill)
	_check("found abilities (%d)" % abilities.size(), abilities.size() > 10)

	var tallest := 0.0
	var tallest_name := ""
	var over: Array[String] = []
	var marks: Array[String] = []
	var half: Array[String] = []
	var empty_tier: Array[String] = []
	for a: Ability in abilities:
		if a.ap_cost != floorf(a.ap_cost):
			half.append(a.display_name)
		for who: Unit in [fighter, mage]:
			var tip := AbilityText.tooltip(who, a)
			for page in tip["pages"]:
				if "[" in String(page) or "{" in String(page):
					marks.append(a.display_name)
			for i in range(1, tip["pages"].size()):
				if String(tip["pages"][i]) == "":
					empty_tier.append(a.display_name)
			var card: Control = TooltipCard.build(tip)
			root.add_child(card)
			await process_frame
			var fits := card.get_combined_minimum_size()
			if fits.y > tallest:
				tallest = fits.y
				tallest_name = a.display_name
			if fits.y > AbilityCard.CARD_H or fits.x > AbilityCard.CARD_W:
				over.append("%s %s" % [a.display_name, fits])
			card.free()
	print("tallest card: %s, %d px (portrait %d)" % [tallest_name, tallest, AbilityCard.CARD_H])
	_check("every card keeps the portrait size, for both units: %s" % str(over), over.is_empty())
	_check("no [ or { left on a card: %s" % str(marks), marks.is_empty())
	_check("every AP cost is whole: %s" % str(half), half.is_empty())
	_check("every tier page has text: %s" % str(empty_tier), empty_tier.is_empty())

	var arc := ElectricSpells.chain_arc()
	var tip := AbilityText.tooltip(mage, arc)
	_check("three pages for three tiers", tip["pages"].size() == 3)
	_check("first page is the description, not a tier line", String(tip["pages"][0]).begins_with("One enemy with a clear line.") and not "Bounce" in String(tip["pages"][0]))
	_check("damage is not repeated in the description", not "Deals" in String(tip["pages"][0]))
	_check("base tier needs no Energy: dashed pip", tip["page_pips"][0] == [CostPips.NONE])
	_check("second tier spends one pip", tip["page_pips"][1].size() == 1)
	_check("third tier spends two, the extra one any", tip["page_pips"][2].size() == 2 and tip["page_pips"][2][1] == CostPips.ANY)
	_check("banner has one box per AP", tip["cost"].size() == ceili(arc.ap_cost) and tip["cost"].count(CostPips.AP) == ceili(arc.ap_cost))
	var damage := ""
	for row: Array in tip["stat_rows"]:
		if row[0] == "Damage":
			damage = row[1]
	var bonus := Rules.scaling_bonus(mage, arc)
	_check("damage is a range with the bonus in it: %s" % damage, damage == "%d-%d magic" % [2 + bonus, 12 + bonus])

	var card: AbilityCard = TooltipCard.build(tip)
	root.add_child(card)
	_check("card opens on the description", card.tier == 0)
	var key := InputEventKey.new()
	key.keycode = KEY_3
	key.pressed = true
	card._on_window_input(key)
	_check("3 opens the third tier", card.tier == 2)
	card.free()

	var panel: Control = load("res://ui/hud/unit_panel_3d.tscn").instantiate()
	root.add_child(panel)
	await process_frame
	var profile_size: Vector2 = panel.size
	var preview := AbilityText.tooltip(mage, arc)
	preview["start_tier"] = 2
	panel.show_card(preview)
	await process_frame
	await process_frame
	_check("the card replaces the profile, tall enough to fit", panel.has_card() and panel.size.y > profile_size.y and panel.size.x == AbilityCard.CARD_W)
	var shown: Control = _find_card(panel)
	_check("the tilted card opens on the aimed tier", shown != null and shown.tier == 1)
	print("tilted card: %s, panel %s" % [shown.size, panel.size])
	_check("the tilted card fits its viewport", shown != null and shown.size.x <= AbilityCard.CARD_W and shown.size.y + float(panel.LIFT) <= panel.size.y)
	key.keycode = KEY_3
	Input.parse_input_event(key)
	await process_frame
	await process_frame
	_check("keys don't turn the tilted card", shown != null and shown.tier == 1)
	panel.set_card_tier(3)
	_check("the owner turns it", shown != null and shown.tier == 2)
	panel.clear_card()
	await process_frame
	_check("clearing brings the profile back at its own size", not panel.has_card() and panel.size == profile_size)
	panel.free()

	print("failed: %d" % failed)
	quit(1 if failed > 0 else 0)

func _find_card(node: Node) -> AbilityCard:
	if node is AbilityCard:
		return node
	for child in node.get_children(true):
		var found := _find_card(child)
		if found != null:
			return found
	return null
