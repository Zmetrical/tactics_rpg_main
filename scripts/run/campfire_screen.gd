extends Control
## Campfire: Rest heals the party once per visit, Continue returns to the map. Gear can be combined here from parts
## in hand (the catalog without buying), and the equipment window reaches the stash.

const CampCounter = preload("res://scripts/run/camp_counter.gd")
const CampfireLogic = preload("res://scripts/run/campfire_logic.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const WINDOW_SCENE: PackedScene = preload("res://ui/inventory/equipment_window.tscn")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const StatBar = preload("res://ui/hud/stat_bar.gd")
const NAME_W := 110.0

@onready var rest_button: Button = $Center/Panel/Box/RestButton
@onready var report: VBoxContainer = $Center/Panel/Box/Report
@onready var continue_button: Button = $Center/Panel/Box/ContinueButton

var _rested := false
var counter: CampCounter

func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	rest_button.pressed.connect(_on_rest)
	continue_button.pressed.connect(func() -> void: RunFlow.go("map"))
	var node := RunMap.MapNode.new()
	if RunState.node_for_encounter() != null:
		node = RunState.node_for_encounter()
	var window = WINDOW_SCENE.instantiate()
	add_child(window)
	window.visible = false
	counter = CampCounter.new()
	var box := continue_button.get_parent()
	box.add_child(counter)
	box.move_child(counter, continue_button.get_index())
	counter.setup(node.depth(), false, window)

func _on_rest() -> void:
	if _rested:
		return
	_rested = true
	rest_button.disabled = true
	for row in CampfireLogic.rest(RunState.party):
		report.add_child(_make_row(row))
	# Dice board: resting refills every flask (overworld-board-design-v5.md 11.1).
	if RunState.board != null:
		CampfireLogic.refill_flasks(RunState.board)

## Name + the HUD's HP bar, filling from the old value to the healed one.
func _make_row(row: Dictionary) -> HBoxContainer:
	var line := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = row.name
	name_label.custom_minimum_size.x = NAME_W
	line.add_child(name_label)
	var bar: StatBar = StatBar.new()
	bar.fill_color = Palette.hp_color(float(row.after) / maxf(float(row.max), 1.0))
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size.x = 240.0
	line.add_child(bar)
	bar.set_values(row.before, row.max, true)
	bar.set_values(row.after, row.max, false)
	return line
