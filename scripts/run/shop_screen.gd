extends Control
## Shop: the catalog by category with each recipe tree, buy, sell and combine, for one party member at a time, and the
## equipment window with the stash. Every shop sells the same fixed list (ShopLogic.stock); artifacts from depth 6.

const CampCounter = preload("res://scripts/run/camp_counter.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const WINDOW_SCENE: PackedScene = preload("res://ui/inventory/equipment_window.tscn")

@onready var gold_label: Label = $Center/Panel/Box/GoldLabel
@onready var rows: VBoxContainer = $Center/Panel/Box/Rows
@onready var leave_button: Button = $Center/Panel/Box/LeaveButton

var counter: CampCounter

func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	var node := RunMap.MapNode.new()  # no map node: a throwaway shop at layer 0
	if RunState.node_for_encounter() != null:
		node = RunState.node_for_encounter()
	var window = WINDOW_SCENE.instantiate()
	add_child(window)
	window.visible = false
	counter = CampCounter.new()
	rows.add_child(counter)
	counter.setup(node.depth(), true, window)
	counter.gold_changed.connect(func() -> void:
		Sound.play(&"ui_gold")
		_refresh())
	leave_button.pressed.connect(func() -> void: RunFlow.go("map"))
	_refresh()

func _refresh() -> void:
	gold_label.text = "Gold: %d" % RunState.gold
