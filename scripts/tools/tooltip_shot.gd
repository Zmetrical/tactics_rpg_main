extends SceneTree
## Debug: draws the hover cards and the forecast box side by side and saves a picture, since a tooltip only shows on a real mouse hover.
## TOOLTIP_SHOT=<path> godot --path . --resolution 1920x1080 -s res://scripts/tools/tooltip_shot.gd

const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const ForecastBox = preload("res://ui/hud/forecast_box.tscn")
const ItemText = preload("res://ui/inventory/item_text.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const THEME := "res://ui/theme/tactics_theme.tres"


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var page := VBoxContainer.new()
	page.theme = load(THEME)
	root.add_child(page)
	var items := HBoxContainer.new()
	page.add_child(items)
	for file: String in ["longsword", "ember_staff", "iron_cuirass"]:
		var card := TooltipCard.build(ItemText.tooltip(load("res://data/items/%s.tres" % file)))
		card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		items.add_child(card)
	var abilities := HBoxContainer.new()
	page.add_child(abilities)
	for file: String in ["fighter", "mage"]:
		var u := Unit.new(load("res://data/units/%s.tres" % file), Unit.Side.PLAYER, Vector2i.ZERO)
		print(file, " abilities: ", u.abilities.size())
		if not u.abilities.is_empty():
			var card := TooltipCard.build(AbilityText.tooltip(u, u.abilities[0] as Ability))
			card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			abilities.add_child(card)
	var box := ForecastBox.instantiate()
	page.add_child(box)
	box.show_forecast({"ability": "Slash", "tier": 1, "tiered": false, "chance_label": "HIT", "chance_text": "Roll +4 vs AC 14 (75%)", "hit": 94, "crit": 10, "dmg_min": 3, "dmg_max": 10,
			"foot": "Advantage: target undamaged (Sword)\nDisadvantage: uphill\nStrong: Sword vs Unarmored +25%", "extra_targets": 0, "lockable": false})
	for _i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("TOOLTIP_SHOT"))
	quit()
