extends Control
## Exploration preview panel (scenes/run/explore_preview.tscn): test room crossings and the run screens without starting a run
## from the title. The scene is explore.tscn with `preview` on: no 3D island is built first (so M does nothing), and the run
## save is never written or deleted. The world for a seed comes from its cache (only a seed never played before takes ~25 s).
## Built like the combat preview's panels (scripts/tools/combat_preview.gd): the game theme, TitleLabel heads, filling buttons.

const THEME := "res://ui/theme/tactics_theme.tres"
const WIDTH := 300.0

@onready var view = owner

var _info: Label
var _loc_box: SpinBox
var _seed_box: SpinBox

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = load(THEME)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.offset_left = -WIDTH - 8.0
	panel.offset_right = -8.0
	panel.offset_top = 8.0
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_title("Exploration preview"))
	_info = _plain("")
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_info)

	if RunState.has_meta(&"test_scene"):
		_button(box, "Back to scene preview", _back_to_scenes)

	box.add_child(_title("Rooms"))
	_button(box, "Walk to next exit", func() -> void: view.walk_to_exit())
	var jump := HBoxContainer.new()
	box.add_child(jump)
	_loc_box = _number(jump, 0, 999)
	_button(jump, "Jump", func() -> void: view.preview_jump(int(_loc_box.value)))
	_button(box, "Rebuild this room", func() -> void: view.preview_jump(RunState.explore.location))

	box.add_child(_title("Screens"))
	var flow := HFlowContainer.new()
	box.add_child(flow)
	for pair: Array in [["shop", "Shop"], ["campfire", "Campfire"], ["reward", "Reward"], ["victory", "Victory"], ["defeat", "Defeat"]]:
		var state: String = pair[0]
		_button(flow, String(pair[1]), func() -> void: RunFlow.go(state))
	_button(box, "Close screen", func() -> void: RunFlow.go("map"))

	box.add_child(_title("Run"))
	var seed_row := HBoxContainer.new()
	box.add_child(seed_row)
	_seed_box = _number(seed_row, 0, 999999)
	_seed_box.value = view.preview_seed
	_button(seed_row, "New run", _new_run)
	var keys := _plain("The save is never written here.\nM (overview) is off: no island is built.")
	keys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(keys)
	if OS.get_environment("EXPLORE_PROBE_HOLD") != "":
		_probe_hold()

## EXPLORE_PROBE_HOLD=1: a fight's held log line (an attack's last line, waiting for the press) and then a hover hint from the
## explore HUD, as the mouse crossing a tile sends it; prints whether the line survived, then quits. Bug check, owner
## 2026-11-19: in an explore fight "after one attack, then this stuck".
func _probe_hold() -> void:
	while view.loc == null or view.mode != view.Mode.EXPLORE:
		await get_tree().process_frame
	var lg = view.battle_view.hud.log_box()
	lg.hold_last = true
	lg.push_line("Hit! Orc Brute takes 5 damage")
	lg.advance_input()
	var before: bool = lg.is_holding()
	view.hud.hint("Sand")   # the explore HUD's hover hint, into the same tab
	await get_tree().process_frame
	print("probe hold: waiting before %s, after the hint %s, text '%s'" % [before, lg.is_holding(), lg.visible_text()])
	var done := [false]
	lg.finished.connect(func() -> void: done[0] = true, CONNECT_ONE_SHOT)
	lg.advance_input()
	print("probe hold: the press ends it %s" % done[0])
	get_tree().quit()

func _process(_delta: float) -> void:
	if view.loc == null:
		_info.text = "Loading..."
		return
	_info.text = "Seed %d   location %d\n%s%s" % [RunState.seed, view.loc.id, String(view.loc.scene_path).get_file(),
			"\nCrossing..." if not view._cross.is_empty() else ""]

## Leaves an explore test: the scene preview opens on the scene that was tried.
func _back_to_scenes() -> void:
	RunState.set_meta(&"preview_return", RunState.get_meta(&"test_scene"))
	RunState.remove_meta(&"test_scene")
	RunState.remove_meta(&"test_room")
	RunState.active = false
	RunFlow.to_scene("res://scenes/run/explore_scene_preview.tscn")

## A fresh run on the chosen seed, from its hub. Reloads this preview scene (the run state is new).
func _new_run() -> void:
	RunState.active = false
	view.preview_seed = int(_seed_box.value)
	RunState.new_run(int(_seed_box.value))
	get_tree().reload_current_scene()

func _title(text: String) -> Label:
	var l := _plain(text)
	l.theme_type_variation = &"TitleLabel"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _plain(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE   # keys stay with the game
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	parent.add_child(b)
	return b

## A number field. The theme has no LineEdit look: it borrows the inner panel and ink, as the combat preview's search does.
func _number(parent: Control, lo: int, hi: int) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = lo
	s.max_value = hi
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(s)
	var edit := s.get_line_edit()
	edit.add_theme_stylebox_override(&"normal", s.get_theme_stylebox(&"panel", &"InnerPanel"))
	edit.add_theme_stylebox_override(&"focus", s.get_theme_stylebox(&"focus", &"Button"))
	var ink := s.get_theme_color(&"font_color", &"Label")
	edit.add_theme_color_override(&"font_color", ink)
	edit.add_theme_color_override(&"caret_color", ink)
	return s
