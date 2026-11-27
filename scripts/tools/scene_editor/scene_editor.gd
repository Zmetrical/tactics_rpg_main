extends Node3D
## Scene editor: the edit mode of scenes/run/explore_scene_preview.tscn (Tab). The tools tools/make_scenes.py builds scenes with, by hand:
## props (place, scatter, erase, turn, move), height (raise, lower, flatten, set, wall, hole), surface (grass, dry, stone, road), markers (starts, rival spots, slots,
## exit and entry cells), and story stamps (tools/make_scenes.py ONLY=stamps, plus the owner's own, captured from a selection).
## Edits go to a SceneDoc (scene_doc.gd); after each stroke the scene is written to user://scene_editor/ and the preview draws it the way
## exploration does. Save (Ctrl+S) writes the scene itself and marks it hand_edited, so the builder never overwrites it. Warnings from
## scene_rules.gd never block a save. Decisions: docs/decisions/exploration/2026-11-12-scene-editor.md.
const SceneDoc = preload("res://scripts/tools/scene_editor/scene_doc.gd")
const PropInfo = preload("res://scripts/tools/scene_editor/prop_info.gd")
const Rules = preload("res://scripts/tools/scene_editor/scene_rules.gd")
const StampLibrary = preload("res://scripts/tools/scene_editor/stamp_library.gd")
const Thumbs = preload("res://scripts/tools/scene_editor/thumbs.gd")
const Selection = preload("res://scripts/tools/scene_editor/selection.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Regions = preload("res://data/run/explore_regions.gd")

enum Tool { PROPS, HEIGHT, SURFACE, MARKERS, STAMPS }
const TOOL_NAMES: Array[String] = ["Props", "Height", "Surface", "Markers", "Stamps"]
const SURFACE_MODES: Array[String] = ["Grass", "Dry", "Stone", "Road", "Default"]
const PROP_MODES: Array[String] = ["Place", "Scatter", "Erase", "Turn", "Move", "Select"]
const SELECT_MODE := 5
const HEIGHT_MODES: Array[String] = ["Raise", "Lower", "Flatten", "Set level", "Wall", "Hole"]
const MARKER_KINDS: Array[String] = ["Player start", "Enemy start", "Rival spot", "Slot", "Exit cell", "Entry cell"]
const MARKER_COLORS: Array[Color] = [Color(0.3, 0.55, 1.0, 0.75), Color(1.0, 0.3, 0.25, 0.75), Color(0.75, 0.35, 1.0, 0.75),
		Color(1.0, 0.85, 0.2, 0.75), Color(1.0, 1.0, 1.0, 0.7), Color(0.3, 0.95, 0.95, 0.7)]
const BRUSH_COLOR := Color(1.0, 1.0, 1.0, 0.35)
const STAMP_COLOR := Color(0.4, 1.0, 0.4, 0.55)
const PAD_COLOR := Color(0.4, 1.0, 0.4, 0.18)
const CAPTURE_COLOR := Color(1.0, 0.85, 0.3, 0.35)
const RENDER_DIR := "user://scene_editor"
const UNDO_MAX := 100
const QUARTER := PI * 0.5
const DECOR_TURN := PI / 12.0       # 15 degrees
const SCATTER_CHANCE := 0.35        # per brush cell at 100% density
const LEAVE_WINDOW_MS := 4000
const PANEL_WIDTH := 410.0   # the pixel font is wide: every row below is sized to fit this
const WALL := 4
const NO_CELL := Stage3D.NO_CELL

var preview: Node = null            # explore_scene_preview.gd
var active := false
var doc = null                      # SceneDoc
var path := ""
var dirty := false
var tool := Tool.PROPS
var undo: Array[Dictionary] = []
var redo: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var stamps := StampLibrary.new()

var _render_n := 0
var _last_render := ""
var _leave_armed := -LEAVE_WINDOW_MS
var _hover := NO_CELL
var _hover_point := Vector3.ZERO
var _stroking := false
var _stroke_right := false
var _stroke_cells := {}             # cells this stroke already worked
var _stroke_block := {}             # cells under blocking props, kept up to date during a stroke
var _flatten_level := 1
var _dirty_before := false
var _moving := -1                   # prop index being moved
var _capture_from := NO_CELL
var _capture_to := NO_CELL
var _captured: Array = []
var _yaw := 0.0                     # placing turn
var _next_scene := ""               # the model the next place puts down (a family picks one ahead, so the ghost shows it)
var _sel_scene := ""
var _sel_family := ""
var _stamp: Dictionary = {}
var _stamp_turn := 0
var _stamp_mirror := false
var _warn_lines: Array[String] = []

# UI
var _panel: PanelContainer
var _file_label: Label
var _title_edit: LineEdit
var _mood_pick: OptionButton
var _tool_buttons: Array[Button] = []
var _boxes: Array[Control] = []
var _mode_groups := {}              # Tool -> ButtonGroup
var _brush: SpinBox
var _density: SpinBox
var _whole_family: CheckBox
var _random_turn: CheckBox
var _decor_free: CheckBox
var _erase_family: CheckBox
var _palette_search: LineEdit
var _palette: Tree
var _preview: TextureRect
var _thumbs: Node
var _selection: Node3D
var _picked: Array = []             # names of the selected props (names stay with a prop through undo and redraw)
var _move_armed := false            # the next click moves the selected prop there
var _ray_from := Vector3.ZERO
var _ray_dir := Vector3.DOWN
var _picked_label: Label
var _place_box: VBoxContainer       # the Props tool's palette, hidden while selecting
var _select_box: VBoxContainer
var _picked_view: TextureRect
var _scene_search: LineEdit
var _scene_tree: Tree
var _rows := {}                      # prop scene path -> the palette rows that show it
var _set_level: SpinBox
var _enemy_group: LineEdit
var _exit_pick: OptionButton
var _exit_new: LineEdit
var _stamp_tree: Tree
var _level_ground: CheckBox
var _capture_btn: Button
var _stamp_name: LineEdit
var _capture_label: Label
var _warnings: Label
var _status: Label
var _new_panel: PanelContainer
var _new_region: OptionButton
var _new_kind: OptionButton
var _new_theme: LineEdit
var _new_w: SpinBox
var _new_d: SpinBox
var _ghost_root: Node3D
var _ghost: Node3D = null
var _ghost_scene := ""


func setup(p_preview: Node, ui_root: Control) -> void:
	preview = p_preview
	rng.seed = Time.get_ticks_usec()
	stamps.load_all()
	_ghost_root = Node3D.new()
	_ghost_root.name = "Ghost"
	add_child(_ghost_root)
	_selection = Selection.new()
	add_child(_selection)
	_thumbs = Thumbs.new()
	add_child(_thumbs)
	_thumbs.made.connect(_on_thumb)
	_build_ui(ui_root)
	_panel.visible = false
	var fams: Dictionary = PropInfo.families()
	if fams.has("pine"):
		_select_family("pine")


# --- Open, close, render ---------------------------------------------------------------------------------------------------

func toggle() -> void:
	if active:
		if not may_leave():
			return
		active = false
		doc = null
		dirty = false
		_panel.visible = false
		_new_panel.visible = false
		_set_ghost("")
		_picked = []
		_selection.highlight(null, [])
		preview.show_scene(preview.current)
	elif preview.current >= 0:
		active = true
		_panel.visible = true
		open(preview.entries[preview.current]["path"])
		_fill_palette()
		_update_ghost()


## Unsaved edits: the first try to leave warns, a second within a few seconds drops them.
func may_leave() -> bool:
	if not active or not dirty:
		return true
	if Time.get_ticks_msec() - _leave_armed < LEAVE_WINDOW_MS:
		dirty = false
		return true
	_leave_armed = Time.get_ticks_msec()
	_say("Unsaved edits. Ctrl+S saves; do it again to drop them.")
	return false


func open(p_path: String) -> void:
	var d = SceneDoc.load_from(p_path)
	if d == null:
		_say("Cannot read %s" % p_path)
		return
	doc = d
	path = p_path
	dirty = false
	undo.clear()
	redo.clear()
	_moving = -1
	_captured.clear()
	_picked = []
	_title_edit.text = String(doc.meta.get("title", ""))
	var mood := String(doc.meta.get("mood", "noon"))
	for i in _mood_pick.item_count:
		if _mood_pick.get_item_text(i) == mood:
			_mood_pick.select(i)
	_fill_exit_names()
	if not doc.skipped.is_empty():
		_say("Not understood, will not be saved: %s" % ", ".join(doc.skipped))
	render()


## Writes the doc to a fresh temp file (a new name each time: the resource cache keeps old ones) and has the preview draw it.
func render() -> void:
	if doc == null:
		return
	var started := Time.get_ticks_msec()
	_render_n += 1
	var tmp := "%s/render_%d.tscn" % [RENDER_DIR, _render_n]
	var err: Error = doc.save(tmp, false)
	if err != OK:
		_say("Cannot write %s (%s)" % [tmp, error_string(err)])
		return
	var why: String = preview.build_path(tmp, String(doc.meta.get("region", "")), String(doc.meta.get("shape", "room")),
			String(doc.meta.get("theme", "")), path.trim_prefix("res://scenes/explore/").trim_suffix(".tscn"), true, path)
	if not _last_render.is_empty():
		DirAccess.remove_absolute(_last_render)
	_last_render = tmp
	_update_file_label()
	_check()
	_refresh_marks()
	_refresh_selection()
	if why != "":
		_say("Cannot draw: %s (Ctrl+Z undoes)" % why)
	else:
		_say("Drawn in %d ms" % (Time.get_ticks_msec() - started))


func save() -> void:
	if doc == null:
		return
	var err: Error = doc.save(path, true)
	if err != OK:
		_say("Save failed: %s" % error_string(err))
		return
	ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_REPLACE)   # the preview loads it by path later
	dirty = false
	_update_file_label()
	_say("Saved %s (hand edited: the builder will not overwrite it)" % path)


func _revert() -> void:
	if doc == null:
		return
	if dirty and Time.get_ticks_msec() - _leave_armed >= LEAVE_WINDOW_MS:
		_leave_armed = Time.get_ticks_msec()
		_say("Revert drops your unsaved edits: press again.")
		return
	open(path)


# --- Undo --------------------------------------------------------------------------------------------------------------------

func _begin_change() -> void:
	undo.append(doc.snapshot())
	if undo.size() > UNDO_MAX:
		undo.pop_front()
	redo.clear()


func _changed() -> void:
	dirty = true
	_update_file_label()


func _undo() -> void:
	if doc == null or undo.is_empty():
		return
	redo.append(doc.snapshot())
	doc.restore(undo.pop_back())
	_changed()
	render()


func _redo() -> void:
	if doc == null or redo.is_empty():
		return
	undo.append(doc.snapshot())
	doc.restore(redo.pop_back())
	_changed()
	render()


# --- Input -------------------------------------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		toggle()
		get_viewport().set_input_as_handled()
		return
	if not active or doc == null:
		return
	if event is InputEventMouseMotion:
		_pick(event.position)
		if _stroking:
			_stroke_at(_hover)
		_update_ghost()
		_refresh_marks()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT and mb.button_index != MOUSE_BUTTON_RIGHT:
			return
		get_viewport().set_input_as_handled()
		_pick(mb.position)
		if mb.pressed:
			if mb.alt_pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_eyedrop()
				return
			_begin_stroke(mb.button_index == MOUSE_BUTTON_RIGHT)
		elif _stroking:
			_end_stroke()
	elif event is InputEventKey and event.pressed:
		if _key(event as InputEventKey):
			get_viewport().set_input_as_handled()


func _key(k: InputEventKey) -> bool:
	if k.ctrl_pressed:
		match k.keycode:
			KEY_Z:
				_redo() if k.shift_pressed else _undo()
			KEY_Y:
				_redo()
			KEY_S:
				save()
			_:
				return false
		return true
	if k.echo and k.keycode != KEY_BRACKETLEFT and k.keycode != KEY_BRACKETRIGHT:
		return false
	match k.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			_set_tool(k.keycode - KEY_1)
		KEY_R:
			_turn_key(-1 if k.shift_pressed else 1)
		KEY_F:
			_stamp_mirror = not _stamp_mirror
			_refresh_marks()
		KEY_BRACKETLEFT:
			_brush.value -= 1
		KEY_BRACKETRIGHT:
			_brush.value += 1
		KEY_DELETE:
			_delete_picked()
		KEY_ESCAPE:
			_move_armed = false
			_select([])
			_moving = -1
			_capture_from = NO_CELL
			_stroking = false
			_update_ghost()
			_refresh_marks()
		_:
			return false
	return true


func _turn_key(dir: int) -> void:
	if tool == Tool.STAMPS:
		_stamp_turn = posmod(_stamp_turn + dir, 4)
	else:
		var free := _next_scene != "" and not PropInfo.blocks(_next_scene) and _decor_free.button_pressed
		_yaw = wrapf(_yaw + dir * (DECOR_TURN if free else QUARTER), -PI, PI)
	_update_ghost()
	_refresh_marks()


func _pick(screen: Vector2) -> void:
	_hover = NO_CELL
	var st = preview.stage
	if st == null or preview.grid == null or st.camera == null:
		return
	var cam: Camera3D = st.camera
	var from := cam.project_ray_origin(screen)
	var dir := cam.project_ray_normal(screen)
	_ray_from = from
	_ray_dir = dir
	_hover = Stage3D.pick_cell(from, dir, preview.grid)
	if _hover != NO_CELL and absf(dir.y) > 0.0001:
		var y := Stage3D.surface_level(preview.grid, _hover) * Stage3D.STEP
		_hover_point = from + dir * ((y - from.y) / dir.y)


func _mode() -> int:
	var g: ButtonGroup = _mode_groups.get(tool)
	if g == null or g.get_pressed_button() == null:
		return 0
	return int(g.get_pressed_button().get_meta("mode"))


func _begin_stroke(right: bool) -> void:
	if _selecting():   # a model may stand over the void: no tile needed under the mouse
		if not right:
			_select_click()
		return
	if _hover == NO_CELL and tool != Tool.STAMPS:
		return
	_stroking = true
	_stroke_right = right
	_stroke_cells.clear()
	_stroke_block = _taken()
	if tool == Tool.STAMPS and _capture_btn.button_pressed:
		_capture_from = _hover
		_capture_to = _hover
		return
	_dirty_before = dirty
	_begin_change()
	_flatten_level = doc.level(_hover) if doc.tiles.has(_hover) else 1
	if tool == Tool.PROPS and _mode() == 4 and not right:
		var at: Array = _seen_first(doc.props_at(_hover))
		_moving = at[0] if not at.is_empty() else -1
		if _moving < 0:
			_say("No prop here to move.")
		_update_ghost()
		return
	_stroke_at(_hover)


func _end_stroke() -> void:
	_stroking = false
	if tool == Tool.STAMPS and _capture_btn.button_pressed:
		_finish_capture()
		return
	if _moving >= 0 and _hover != NO_CELL:
		_move_prop(_moving, _hover)
	_moving = -1
	var changed := dirty_since_begin()
	if not changed:
		if not undo.is_empty():
			undo.pop_back()   # nothing happened: no undo step
		dirty = _dirty_before
		_update_file_label()
	_update_ghost()
	if changed:
		_changed()
		render()
	else:
		_refresh_marks()


## True when the last undo snapshot differs from the doc (the stroke changed something).
func dirty_since_begin() -> bool:
	return not undo.is_empty() and var_to_str(undo.back()) != var_to_str(doc.snapshot())


## One step of a stroke. Brush tools work each cell once per stroke; single-click tools only on the press.
func _stroke_at(cell: Vector2i) -> void:
	if cell == NO_CELL or not _stroking:
		return
	if tool == Tool.STAMPS:
		if _capture_btn.button_pressed:
			_capture_to = cell
		elif _stroke_cells.is_empty():
			_stroke_cells[cell] = true
			_apply_stamp(cell)
			_changed()
		return
	if tool == Tool.PROPS:
		match _mode():
			0:   # place: one per press, right click erases the top prop
				if not _stroke_cells.is_empty():
					return
				_stroke_cells[cell] = true
				if _stroke_right:
					_erase_at(cell, 0)
				else:
					_place_one(cell)
				_changed()
				return
			3:   # turn
				if not _stroke_cells.is_empty():
					return
				_stroke_cells[cell] = true
				_turn_prop(cell, -1 if _stroke_right else 1)
				_changed()
				return
			4:   # move: follows the hover, dropped on release
				_update_ghost()
				return
	if tool == Tool.MARKERS and _stroke_cells.has(cell):
		return
	var cells: Array[Vector2i] = [cell]
	if tool != Tool.MARKERS:
		cells = _brush_cells(cell)
	var any := false
	for c in cells:
		if _stroke_cells.has(c):
			continue
		_stroke_cells[c] = true
		any = true
		match tool:
			Tool.PROPS:
				if _mode() == 1 and not _stroke_right:
					_scatter_cell(c)
				else:
					_erase_at(c, int(_brush.value))
			Tool.HEIGHT:
				_height_cell(c)
			Tool.SURFACE:
				if doc.tiles.has(c):
					_surface_cell(c)
			Tool.MARKERS:
				_marker_cell(c)
	if any:
		_changed()


## Cells a blocking prop may not take: under another blocker, or a marker (MapLoader refuses a start inside a prop; the rest must stay
## reachable).
func _taken() -> Dictionary:
	var out := Rules.blocked(doc)
	for c in doc.player + doc.rivals + doc.slots:
		out[c] = true
	for e: Dictionary in doc.enemy:
		out[e["cell"]] = true
	return out


func _brush_cells(centre: Vector2i) -> Array[Vector2i]:
	var r := int(_brush.value)
	var out: Array[Vector2i] = []
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var c := centre + Vector2i(dx, dz)
			if dx * dx + dz * dz <= r * r + r and doc.inside(c):
				out.append(c)
	return out


# --- Props -------------------------------------------------------------------------------------------------------------------

## The model a place or a scatter puts down: the picked one, or any of its family.
func _roll_scene() -> String:
	if _whole_family.button_pressed and _sel_family != "":
		var fams: Dictionary = PropInfo.families()
		var vs: Array = fams.get(_sel_family, [])
		if not vs.is_empty():
			return vs[rng.randi_range(0, vs.size() - 1)]
	return _sel_scene


func _place_one(cell: Vector2i) -> void:
	if _next_scene == "":
		_next_scene = _roll_scene()
	if _next_scene == "":
		_say("Pick a prop in the list first.")
		return
	var yaw := _yaw
	if _random_turn.button_pressed:
		yaw = _random_yaw(_next_scene)
	if _add_prop(_next_scene, cell, _hover_point, yaw):
		_next_scene = _roll_scene()
		_update_ghost()


func _random_yaw(scene: String) -> float:
	if PropInfo.blocks(scene) or not _decor_free.button_pressed:
		return rng.randi_range(0, 3) * QUARTER
	return rng.randf_range(-PI, PI)


func _scatter_cell(c: Vector2i) -> void:
	if not doc.tiles.has(c) or int(doc.tiles[c]) == WALL or doc.road.has(c):
		return
	if rng.randf() > SCATTER_CHANCE * _density.value / 100.0:
		return
	var scene := _roll_scene()
	if scene == "":
		return
	var jitter := Vector3(rng.randf_range(-0.3, 0.3), 0.0, rng.randf_range(-0.3, 0.3))
	_add_prop(scene, c, Vector3(c.x, 0.0, c.y) + jitter, _random_yaw(scene), true)


## Adds a prop. Blocking ones snap to the cell and a quarter turn, and refuse cells taken by another blocker; decor may stand
## off the cell centre (within it) when off-grid decor is on.
func _add_prop(scene: String, cell: Vector2i, point: Vector3, yaw: float, quiet := false) -> bool:
	var block := PropInfo.blocks(scene)
	var pos := Vector2(cell)
	if block or not _decor_free.button_pressed:
		yaw = snappedf(yaw, QUARTER)
	else:
		pos = Vector2(clampf(point.x, cell.x - 0.45, cell.x + 0.45), clampf(point.z, cell.y - 0.45, cell.y + 0.45))
	if block:
		var cells := PropInfo.cells_of(scene, cell, yaw)
		for c in cells:
			if not doc.tiles.has(c) or int(doc.tiles[c]) == WALL or _stroke_block.has(c):
				if not quiet:
					_say("%s: %s is taken (prop or marker) or not ground." % [PropInfo.stem_of(scene), c])
				return false
		for c in cells:
			_stroke_block[c] = true
	elif not doc.tiles.has(cell):
		return false
	doc.props.append({"scene": scene, "x": pos.x, "z": pos.y, "yaw": yaw, "scale": 1.0, "name": ""})
	return true


## Erases props covering `c`. Radius 0: the top one only. With "picked family only", only that family.
func _erase_at(c: Vector2i, radius: int) -> void:
	var at: Array = doc.props_at(c)
	if _erase_family.button_pressed and _sel_family != "":
		at = at.filter(func(i: int) -> bool: return PropInfo.family_of(doc.props[i]["scene"]) == _sel_family)
	at = _seen_first(at)
	if radius <= 0 and at.size() > 1:
		at = [at[0]]
	at.sort()
	for k in range(at.size() - 1, -1, -1):
		doc.props.remove_at(at[k])
	if not at.is_empty():
		_stroke_block = _taken()


func _seen_first(at: Array) -> Array:
	return at.filter(func(i: int) -> bool: return _selection.is_seen(doc.props[i]["scene"])) \
			+ at.filter(func(i: int) -> bool: return not _selection.is_seen(doc.props[i]["scene"]))


func _turn_prop(c: Vector2i, dir: int) -> void:
	var at: Array = _seen_first(doc.props_at(c))
	if at.is_empty():
		return
	var p: Dictionary = doc.props[at[0]]
	var free: bool = not PropInfo.blocks(p["scene"]) and _decor_free.button_pressed
	p["yaw"] = wrapf(float(p["yaw"]) + dir * (DECOR_TURN if free else QUARTER), -PI, PI)


func _move_prop(i: int, cell: Vector2i) -> void:
	var p: Dictionary = doc.props[i]
	var block := PropInfo.blocks(p["scene"])
	var pos := Vector2(cell)
	if not block and _decor_free.button_pressed:
		pos = Vector2(clampf(_hover_point.x, cell.x - 0.45, cell.x + 0.45), clampf(_hover_point.z, cell.y - 0.45, cell.y + 0.45))
	if block:
		var others: Array = doc.props.duplicate()
		others.remove_at(i)
		var keep: Array = doc.props
		doc.props = others
		var taken := _taken()
		doc.props = keep
		for c in PropInfo.cells_of(p["scene"], cell, float(p["yaw"])):
			if not doc.tiles.has(c) or int(doc.tiles[c]) == WALL or taken.has(c):
				_say("Cannot move there: %s is taken or not ground." % c)
				return
	p["x"] = pos.x
	p["z"] = pos.y


## Alt+click: the prop under the mouse becomes the picked prop (and its family).
func _eyedrop() -> void:
	if _hover == NO_CELL:
		return
	var at: Array[int] = doc.props_at(_hover)
	if at.is_empty():
		return
	var p: Dictionary = doc.props[at[0]]
	_sel_scene = p["scene"]
	_sel_family = PropInfo.family_of(_sel_scene)
	_yaw = float(p["yaw"])
	_next_scene = _roll_scene()
	_set_tool(Tool.PROPS)
	_say("Picked %s" % PropInfo.stem_of(_sel_scene))
	_update_ghost()


# --- Select ----------------------------------------------------------------------------------------------------------------

func _picked_indices() -> Array:
	var out: Array = []
	if doc != null:
		for i in doc.props.size():
			if _picked.has(String(doc.props[i].get("name", ""))):
				out.append(i)
	return out


func _select_click() -> void:
	if _move_armed:
		_move_armed = false
		var at := _picked_indices()
		if at.size() == 1 and _hover != NO_CELL:
			var p: Dictionary = doc.props[at[0]]
			var was: int = doc.level(doc.prop_cell(p))
			_begin_change()
			_move_prop(at[0], _hover)
			_changed()
			render()
			if doc.level(_hover) != was and String(p["scene"]).get_file().begins_with("map_"):
				_say("Moved. This model was made for ground level %d: it may now float or sink." % was)
		return
	var i: int = _selection.pick(doc, _ray_from, _ray_dir)
	_select([String(doc.props[i].get("name", ""))] if i >= 0 else [])


## Selects the props with these names: paints them in the view and shows what they are.
func _select(names: Array) -> void:
	_picked = names
	_move_armed = false
	if _selection == null or _picked_label == null:
		return
	var at := _picked_indices()
	_selection.highlight(doc, at if _selecting() else [])
	if at.is_empty():
		_picked_label.text = "Nothing selected. Click a model in the view or in the list."
		_picked_view.texture = null
		return
	var p: Dictionary = doc.props[at[0]]
	var label := String(_selection.shape(p["scene"])["label"])
	_picked_label.text = "%s x %d" % [label, at.size()] if at.size() > 1 else "%s at %s" % [label, doc.prop_cell(p)]
	_picked_view.texture = _thumbs.cache.get(p["scene"])
	_thumbs.need(p["scene"])


func _delete_picked() -> void:
	var at := _picked_indices()
	if not _selecting() or at.is_empty():
		return
	_begin_change()
	at.reverse()
	for i: int in at:
		doc.props.remove_at(i)
	_picked = []
	_changed()
	render()
	_say("Deleted %d. A structure's unseen blockers and floor tiles stay. Ctrl+Z undoes." % at.size())


func _turn_picked() -> void:
	var at := _picked_indices()
	if at.is_empty():
		return
	_begin_change()
	for i: int in at:
		doc.props[i]["yaw"] = wrapf(float(doc.props[i]["yaw"]) + QUARTER, -PI, PI)
	_changed()
	render()


## The scene's models, one row a kind with a row for each one placed. Unseen blockers are left out.
func _fill_scene_tree() -> void:
	if _scene_tree == null or doc == null:
		return
	_scene_tree.clear()
	var root := _scene_tree.create_item()
	var kinds := {}
	for p: Dictionary in doc.props:
		if _selection.is_seen(p["scene"]):
			var label := String(_selection.shape(p["scene"])["label"])
			if not kinds.has(label):
				kinds[label] = []
			(kinds[label] as Array).append(p)
	var labels := kinds.keys()
	labels.sort()
	var words := _scene_search.text.to_lower().split(" ", false)
	for label: String in labels:
		if not Array(words).all(func(w: String) -> bool: return label.replace("_", " ").contains(w) or label.contains(w)):
			continue
		var row := _scene_tree.create_item(root)
		row.set_text(0, "%s (%d)" % [label.replace("_", " "), (kinds[label] as Array).size()])
		row.set_metadata(0, (kinds[label] as Array).map(func(p: Dictionary) -> String: return String(p.get("name", ""))))
		row.collapsed = true
		for p: Dictionary in kinds[label]:
			var one := _scene_tree.create_item(row)
			one.set_text(0, "at %s" % doc.prop_cell(p))
			one.set_metadata(0, [String(p.get("name", ""))])
			if _picked == one.get_metadata(0):
				row.collapsed = false


func _selecting() -> bool:
	return tool == Tool.PROPS and _mode() == SELECT_MODE


func _refresh_selection() -> void:
	if _select_box != null:
		var on := tool == Tool.PROPS and _mode() == SELECT_MODE
		_select_box.visible = on
		_place_box.visible = not on
	if _selecting():
		_fill_scene_tree()
		_select(_picked)
	elif _selection != null:
		_selection.highlight(null, [])


# --- Height, markers -------------------------------------------------------------------------------------------------------

## Grass, dry, stone or road: a cell is one of them to the eye (the road is kept in its own list, which the game reads to
## trim roads to closed exits). "Default" and a right drag clear both.
func _surface_cell(c: Vector2i) -> void:
	var pick: String = "Default" if _stroke_right else SURFACE_MODES[_mode()]
	if pick == "Road":
		doc.road[c] = true
		return
	doc.road.erase(c)
	doc.paint_surface(c, "" if pick == "Default" else pick.to_lower())


func _height_cell(c: Vector2i) -> void:
	var has: bool = doc.tiles.has(c)
	var v := int(doc.tiles.get(c, -1))
	var mode := _mode()
	if _stroke_right:
		mode = {0: 1, 1: 0, 2: 1, 3: 1, 4: 1, 5: -1}[mode]
	match mode:
		0:
			if has and v != WALL:
				doc.tiles[c] = SceneDoc.item_of(mini(doc.level(c) + 1, SceneDoc.MAX_LEVEL))
		1:
			if has:   # a wall lowers to the height it stands for
				doc.tiles[c] = SceneDoc.item_of(2 if v == WALL else maxi(doc.level(c) - 1, 0))
		2:
			doc.tiles[c] = SceneDoc.item_of(_flatten_level)
		3:
			doc.tiles[c] = SceneDoc.item_of(int(_set_level.value))
		4:
			doc.tiles[c] = WALL
		5:
			doc.tiles.erase(c)
			doc.road.erase(c)
			doc.paint_surface(c, "")
		-1:   # right click with the hole brush fills the hole
			if not has:
				doc.tiles[c] = SceneDoc.item_of(int(_set_level.value))


func _marker_list(kind: int) -> Array:
	match kind:
		0:
			return doc.player
		1:
			return doc.enemy
		2:
			return doc.rivals
		3:
			return doc.slots
	return []


func _marker_cell(c: Vector2i) -> void:
	var kind := _mode()
	if kind >= 4:
		var name := _exit_pick.get_item_text(_exit_pick.selected) if _exit_pick.selected >= 0 else ""
		if name == "":
			_say("Pick or add an exit name first.")
			return
		var table: Dictionary = doc.exits if kind == 4 else doc.entries
		var cells: Array = table.get(name, [])
		if _stroke_right:
			cells.erase(c)
		elif not cells.has(c):
			cells.append(c)
		table[name] = cells
		return
	var list := _marker_list(kind)
	if kind == 1:
		for i in range(list.size() - 1, -1, -1):
			if list[i]["cell"] == c:
				list.remove_at(i)
		if not _stroke_right:
			list.append({"cell": c, "group": _enemy_group.text.strip_edges() if _enemy_group.text.strip_edges() != "" else "camp"})
		return
	list.erase(c)
	if not _stroke_right:
		list.append(c)


# --- Stamps ------------------------------------------------------------------------------------------------------------------

## A stamp's offset turned by the stamp's mirror, then its quarter turns (the way a prop's basis turns).
func _stamp_offset(x: float, z: float) -> Vector2:
	var v := Vector2(-x if _stamp_mirror else x, z)
	for i in _stamp_turn:
		v = Vector2(v.y, -v.x)
	return v


func _stamp_yaw(deg: float) -> float:
	var y := deg_to_rad(deg)
	if _stamp_mirror:
		y = -y
	return wrapf(y + _stamp_turn * QUARTER, -PI, PI)


func _apply_stamp(anchor: Vector2i) -> void:
	if _stamp.is_empty():
		_say("Pick a stamp in the list first.")
		return
	var level: int = doc.level(anchor)
	if _level_ground.button_pressed:
		for pc in _stamp.get("pad", []):
			var o := _stamp_offset(float(pc[0]), float(pc[1]))
			var c := anchor + Vector2i(roundi(o.x), roundi(o.y))
			if doc.tiles.has(c) and doc.inside(c):
				doc.tiles[c] = SceneDoc.item_of(level)
	var placed := 0
	var skipped := 0
	for row: Dictionary in _stamp.get("props", []):
		var o := _stamp_offset(float(row["x"]), float(row["z"]))
		var cell := anchor + Vector2i(roundi(o.x), roundi(o.y))
		if not doc.inside(cell):
			skipped += 1
			continue
		if _add_prop(row["scene"], cell, Vector3(anchor.x + o.x, 0.0, anchor.y + o.y), _stamp_yaw(float(row["yaw"])), true):
			placed += 1
		else:
			skipped += 1
	_say("Stamp %s: %d props%s" % [_stamp["name"], placed, (", %d skipped (taken, edge or no ground)" % skipped) if skipped else ""])


func _stamp_cells(anchor: Vector2i) -> Dictionary:
	var out := {}
	if _stamp.is_empty() or anchor == NO_CELL:
		return out
	if _level_ground.button_pressed:
		for pc in _stamp.get("pad", []):
			var o := _stamp_offset(float(pc[0]), float(pc[1]))
			out[anchor + Vector2i(roundi(o.x), roundi(o.y))] = PAD_COLOR
	for row: Dictionary in _stamp.get("props", []):
		var o := _stamp_offset(float(row["x"]), float(row["z"]))
		var cell := anchor + Vector2i(roundi(o.x), roundi(o.y))
		for c in PropInfo.cells_of(row["scene"], cell, _stamp_yaw(float(row["yaw"]))):
			out[c] = STAMP_COLOR
	return out


func _capture_rect() -> Rect2i:
	if _capture_from == NO_CELL or _capture_to == NO_CELL:
		return Rect2i()
	var lo := Vector2i(mini(_capture_from.x, _capture_to.x), mini(_capture_from.y, _capture_to.y))
	var hi := Vector2i(maxi(_capture_from.x, _capture_to.x), maxi(_capture_from.y, _capture_to.y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)


func _finish_capture() -> void:
	var r := _capture_rect()
	_captured.clear()
	for p: Dictionary in doc.props:
		if r.has_point(doc.prop_cell(p)):
			_captured.append(p.duplicate())
	_capture_label.text = "%d props in %d x %d. Name it and save." % [_captured.size(), r.size.x, r.size.y]
	_refresh_marks()


func _save_capture() -> void:
	var r := _capture_rect()
	if _captured.is_empty():
		_say("Drag over some props first (Capture on).")
		return
	var pad: Array = []
	for z in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			pad.append(Vector2i(x, z))
	var anchor := r.position + r.size / 2
	var file := stamps.save_own(_stamp_name.text, _captured, anchor, pad)
	if file == "":
		_say("Give the stamp a name.")
		return
	_fill_stamp_tree()
	_say("Saved stamp %s" % file)


# --- Look: highlights, ghost, warnings -----------------------------------------------------------------------------------------

func _refresh_marks() -> void:
	var st = preview.stage
	if st == null or not active:
		return
	var marks := {}
	if tool == Tool.MARKERS:
		for kind in 4:
			for m in _marker_list(kind):
				marks[m["cell"] if m is Dictionary else m] = MARKER_COLORS[kind]
		for c in doc.entries.values().reduce(func(a: Array, b: Array) -> Array: return a + b, []):
			marks[c] = MARKER_COLORS[5]
		for c in doc.exits.values().reduce(func(a: Array, b: Array) -> Array: return a + b, []):
			marks[c] = MARKER_COLORS[4]
	if tool == Tool.STAMPS:
		if _capture_btn.button_pressed:
			var r := _capture_rect()
			for z in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					marks[Vector2i(x, z)] = CAPTURE_COLOR
		else:
			marks.merge(_stamp_cells(_hover), true)
	elif _hover != NO_CELL:
		var cells: Array[Vector2i] = [_hover]
		if tool != Tool.MARKERS and not (tool == Tool.PROPS and _mode() in [0, 3, 4]):
			cells = _brush_cells(_hover)
		for c in cells:
			if not marks.has(c):
				marks[c] = BRUSH_COLOR
	st.set_highlights(marks)


func _update_ghost() -> void:
	_update_preview()
	var want := ""
	var yaw := _yaw
	if active and _hover != NO_CELL and tool == Tool.PROPS:
		if _mode() == 0:
			if _next_scene == "":
				_next_scene = _roll_scene()
			want = _next_scene
		elif _mode() == 4 and _moving >= 0:
			want = doc.props[_moving]["scene"]
			yaw = float(doc.props[_moving]["yaw"])
	_set_ghost(want)
	if _ghost == null:
		return
	var block := PropInfo.blocks(want)
	var pos := Vector3(_hover.x, doc.level(_hover) * Stage3D.STEP, _hover.y)
	if not block and _decor_free.button_pressed:
		pos.x = clampf(_hover_point.x, _hover.x - 0.45, _hover.x + 0.45)
		pos.z = clampf(_hover_point.z, _hover.y - 0.45, _hover.y + 0.45)
	_ghost.transform = Transform3D(Basis(Vector3.UP, snappedf(yaw, QUARTER) if block or not _decor_free.button_pressed else yaw), pos)


func _set_ghost(scene: String) -> void:
	if scene == _ghost_scene:
		return
	_ghost_scene = scene
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
	if scene == "":
		return
	var packed := load(scene) as PackedScene
	if packed == null:
		return
	_ghost = packed.instantiate() as Node3D
	_ghost_root.add_child(_ghost)
	if _ghost.has_method(&"set_ghost"):
		_ghost.call(&"set_ghost", true)


func _check() -> void:
	var r: Dictionary = Rules.check(doc)
	_warn_lines = r["lines"]
	var head := "Walkable %d%% (target about %d%%)" % [roundi(float(r["share"]) * 100.0), roundi(Rules.share_target(doc) * 100.0)]
	_warnings.text = head + ("\n- " + "\n- ".join(_warn_lines) if not _warn_lines.is_empty() else "\nNo warnings.")


func _say(text: String) -> void:
	if _status != null:
		_status.text = text
	if preview != null and preview.info != null and not text.begins_with("Drawn"):
		preview.info.text = text


func _update_file_label() -> void:
	_file_label.text = "%s%s" % [path.trim_prefix("res://scenes/explore/"), "  (unsaved)" if dirty else ""]


# --- New scene -------------------------------------------------------------------------------------------------------------

func _create_scene() -> void:
	var region := _new_region.get_item_text(_new_region.selected)
	var kind := "room" if _new_kind.selected == 0 else "path"
	var theme_name := _new_theme.text.strip_edges().to_snake_case()
	if theme_name.is_empty():
		_say("Give the new scene a theme (battle, campfire, shop...).")
		return
	var folder := "res://scenes/explore/%s/%s" % [kind, region]
	var stem := theme_name if kind == "room" else "cross_none"
	var n := 1
	while FileAccess.file_exists("%s/%s_%d.tscn" % [folder, stem, n]):
		n += 1
	var file := "%s/%s_%d.tscn" % [folder, stem, n]
	var d = SceneDoc.blank(int(_new_w.value), int(_new_d.value), region, kind, theme_name)
	d.root_name = "%s%d" % [stem.to_pascal_case(), n]
	var err: Error = d.save(file, true)
	if err != OK:
		_say("Cannot write %s (%s)" % [file, error_string(err)])
		return
	_new_panel.visible = false
	var i: int = preview.add_entry(file)
	active = true
	_panel.visible = true
	preview.show_scene(i)
	_say("Made %s. It is hand edited: the builder leaves it alone." % file)


# --- UI ----------------------------------------------------------------------------------------------------------------------

func _set_tool(t: int) -> void:
	if t < 0 or t >= TOOL_NAMES.size():
		return
	tool = t as Tool
	for i in _tool_buttons.size():   # a key press must unpress the last one too
		_tool_buttons[i].set_pressed_no_signal(i == t)
	for i in _boxes.size():
		_boxes[i].visible = i == t
	_brush.get_parent().visible = t in [Tool.PROPS, Tool.HEIGHT, Tool.SURFACE]
	_moving = -1
	_capture_from = NO_CELL
	_update_ghost()
	_refresh_marks()
	_refresh_selection()


func _select_family(fam: String) -> void:
	var fams: Dictionary = PropInfo.families()
	_sel_family = fam
	_sel_scene = (fams.get(fam, [""]) as Array)[0]
	_next_scene = _roll_scene()
	_update_ghost()


func _build_ui(ui_root: Control) -> void:
	_panel = PanelContainer.new()
	_panel.name = "EditorPanel"
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -PANEL_WIDTH - 8.0
	_panel.offset_right = -8.0
	_panel.offset_top = 8.0
	_panel.offset_bottom = -68.0
	ui_root.add_child(_panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.clip_contents = true
	_panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	var title := Label.new()
	title.text = "Scene Editor"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_file_label = _label(box, "")
	var row := _row(box)
	_title_edit = LineEdit.new()
	_title_edit.placeholder_text = "Title"
	_title_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_edit.text_submitted.connect(func(t: String) -> void: _set_meta("title", t))
	_title_edit.focus_exited.connect(func() -> void: _set_meta("title", _title_edit.text))
	row.add_child(_title_edit)
	_mood_pick = OptionButton.new()
	for m: String in Regions.MOODS:
		_mood_pick.add_item(m)
	_mood_pick.focus_mode = Control.FOCUS_NONE
	_mood_pick.item_selected.connect(func(i: int) -> void: _set_meta("mood", _mood_pick.get_item_text(i)))
	row.add_child(_mood_pick)

	var tools := GridContainer.new()
	tools.columns = 3
	box.add_child(tools)
	var group := ButtonGroup.new()
	for i in TOOL_NAMES.size():
		var b := _toggle(tools, TOOL_NAMES[i], group)
		b.tooltip_text = "Key %d" % (i + 1)
		b.pressed.connect(_set_tool.bind(i))
		_tool_buttons.append(b)

	var brush_row := _row(box)
	_label(brush_row, "Brush")
	_brush = _spin(brush_row, 0, 8, 1)
	_brush.value_changed.connect(func(_v: float) -> void: _refresh_marks())
	_label(brush_row, "Density")
	_density = _spin(brush_row, 5, 100, 40)

	# Props
	var props_box := _tool_box(box)
	_modes(props_box, Tool.PROPS, PROP_MODES, 3)
	_place_box = VBoxContainer.new()
	props_box.add_child(_place_box)
	_whole_family = _check_box(_place_box, "Random model of the family", true)
	_whole_family.toggled.connect(func(_on: bool) -> void:
		_next_scene = _roll_scene()
		_update_ghost())
	_random_turn = _check_box(_place_box, "Random turn", false)
	_decor_free = _check_box(_place_box, "Decor off-grid, any angle", true)
	_erase_family = _check_box(_place_box, "Erase picked family only", false)
	_palette_search = LineEdit.new()
	_palette_search.placeholder_text = "Search props"
	_palette_search.text_changed.connect(func(_t: String) -> void: _fill_palette())
	_place_box.add_child(_palette_search)
	_preview = TextureRect.new()
	_preview.custom_minimum_size = Vector2(0, 160)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place_box.add_child(_preview)
	_palette = Tree.new()
	_palette.hide_root = true
	_palette.custom_minimum_size = Vector2(0, 260)
	_palette.item_selected.connect(_on_palette)
	_place_box.add_child(_palette)
	_fill_palette()

	# Height
	var height_box := _tool_box(box)
	_modes(height_box, Tool.HEIGHT, HEIGHT_MODES, 3)
	var lrow := _row(height_box)
	_label(lrow, "Level")
	_set_level = _spin(lrow, 0, SceneDoc.MAX_LEVEL, 1)
	_label(height_box, "Right drag does the opposite. Flatten takes the first cell's level. Set level and hole fill use Level.")

	# Surface
	var surface_box := _tool_box(box)
	_modes(surface_box, Tool.SURFACE, SURFACE_MODES, 2)
	_label(surface_box, "Paints the ground; edges auto-tile. Right drag or Default: the region's own ground.")

	# Markers
	var marker_box := _tool_box(box)
	_modes(marker_box, Tool.MARKERS, MARKER_KINDS, 2)
	var grow := _row(marker_box)
	_label(grow, "Enemy group")
	_enemy_group = LineEdit.new()
	_enemy_group.text = "camp"
	_enemy_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grow.add_child(_enemy_group)
	var erow := _row(marker_box)
	_label(erow, "Exit")
	_exit_pick = OptionButton.new()
	_exit_pick.focus_mode = Control.FOCUS_NONE
	_exit_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	erow.add_child(_exit_pick)
	var nrow := _row(marker_box)
	_exit_new = LineEdit.new()
	_exit_new.placeholder_text = "New exit name (N1, E0...)"
	_exit_new.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nrow.add_child(_exit_new)
	var add_exit := _button(nrow, "Add")
	add_exit.pressed.connect(_add_exit_name)
	_label(marker_box, "Click adds, right click removes. Exit and entry cells go to the exit picked above.")

	# Stamps
	var stamp_box := _tool_box(box)
	_stamp_tree = Tree.new()
	_stamp_tree.hide_root = true
	_stamp_tree.custom_minimum_size = Vector2(0, 220)
	_stamp_tree.item_selected.connect(_on_stamp)
	stamp_box.add_child(_stamp_tree)
	_fill_stamp_tree()
	_level_ground = _check_box(stamp_box, "Level the ground under it", true)
	_level_ground.toggled.connect(func(_on: bool) -> void: _refresh_marks())
	_label(stamp_box, "R: turn    F: mirror    Click: stamp")
	_capture_btn = Button.new()
	_capture_btn.text = "Capture: drag over props"
	_capture_btn.toggle_mode = true
	_capture_btn.focus_mode = Control.FOCUS_NONE
	_capture_btn.toggled.connect(func(_on: bool) -> void:
		_capture_from = NO_CELL
		_refresh_marks())
	stamp_box.add_child(_capture_btn)
	_capture_label = _label(stamp_box, "")
	var srow := _row(stamp_box)
	_stamp_name = LineEdit.new()
	_stamp_name.placeholder_text = "Stamp name"
	_stamp_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srow.add_child(_stamp_name)
	_button(srow, "Save stamp").pressed.connect(_save_capture)

	# Select, a mode of the Props tool
	_select_box = VBoxContainer.new()
	props_box.add_child(_select_box)
	var select_box := _select_box
	_picked_label = _label(select_box, "")
	_picked_view = TextureRect.new()
	_picked_view.custom_minimum_size = Vector2(0, 140)
	_picked_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picked_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	select_box.add_child(_picked_view)
	var act := _row(select_box)
	_button(act, "Delete").pressed.connect(_delete_picked)
	_button(act, "Turn").pressed.connect(_turn_picked)
	_button(act, "Move").pressed.connect(func() -> void:
		_move_armed = _picked_indices().size() == 1
		_say("Click the tile to move it to." if _move_armed else "Select one model to move."))
	_scene_search = LineEdit.new()
	_scene_search.placeholder_text = "Search this scene"
	_scene_search.text_changed.connect(func(_t: String) -> void: _fill_scene_tree())
	select_box.add_child(_scene_search)
	_scene_tree = Tree.new()
	_scene_tree.hide_root = true
	_scene_tree.custom_minimum_size = Vector2(0, 260)
	_scene_tree.item_selected.connect(func() -> void:
		var chosen := _scene_tree.get_selected()
		if chosen != null:
			_select(chosen.get_metadata(0)))
	select_box.add_child(_scene_tree)

	var actions := GridContainer.new()
	actions.columns = 2
	box.add_child(actions)
	_button(actions, "Undo").pressed.connect(_undo)
	_button(actions, "Redo").pressed.connect(_redo)
	_button(actions, "Save").pressed.connect(save)
	_button(actions, "Revert").pressed.connect(_revert)
	_button(actions, "New scene").pressed.connect(func() -> void: _new_panel.visible = not _new_panel.visible)
	_button(actions, "Close").pressed.connect(toggle)
	_status = _label(box, "")
	_warnings = _label(box, "")
	_label(box, "1-5: tool    [ ]: brush    Del: delete selected\nR: turn    Alt+click: pick prop\nCtrl+Z, Ctrl+Y: undo, redo\nCtrl+S: save    Tab: leave")
	_build_new_panel(ui_root)
	_set_tool(Tool.PROPS)


func _build_new_panel(ui_root: Control) -> void:
	_new_panel = PanelContainer.new()
	_new_panel.name = "NewScenePanel"
	_new_panel.visible = false
	_new_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_new_panel.custom_minimum_size = Vector2(320, 0)
	_new_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_new_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	ui_root.add_child(_new_panel)
	var box := VBoxContainer.new()
	_new_panel.add_child(box)
	_label(box, "New scene (blank, hand edited)")
	_new_region = OptionButton.new()
	for r in DirAccess.get_directories_at("res://scenes/explore/room"):
		_new_region.add_item(r)
	box.add_child(_new_region)
	_new_kind = OptionButton.new()
	_new_kind.add_item("Room (3 exit slots per side)")
	_new_kind.add_item("Road square (cross)")
	box.add_child(_new_kind)
	_new_theme = LineEdit.new()
	_new_theme.placeholder_text = "Theme: battle, campfire, shop, junction..."
	box.add_child(_new_theme)
	var size_row := _row(box)
	_label(size_row, "Size")
	_new_w = _spin(size_row, 9, 61, 29)
	_new_d = _spin(size_row, 9, 61, 29)
	var row := _row(box)
	_button(row, "Create").pressed.connect(_create_scene)
	_button(row, "Cancel").pressed.connect(func() -> void: _new_panel.visible = false)


func _set_meta(key: String, value: String) -> void:
	if doc == null or String(doc.meta.get(key, "")) == value:
		return
	_begin_change()
	doc.meta[key] = value
	_changed()
	if key == "mood":
		render()


func _fill_palette() -> void:
	_palette.clear()
	_rows.clear()
	var root := _palette.create_item()
	var words := _palette_search.text.to_lower().split(" ", false)
	var fams: Dictionary = PropInfo.families()
	var names := fams.keys()
	names.sort()
	for fam: String in names:
		var hit := words.is_empty() or Array(words).all(func(w: String) -> bool: return fam.contains(w))
		if not hit:
			continue
		var it := _palette.create_item(root)
		var kind := int(PropInfo.info(fams[fam][0])["kind"])
		it.set_text(0, "%s (%d)  %s" % [fam.replace("_", " "), (fams[fam] as Array).size(), ["solid", "semi", "decor"][clampi(kind, 0, 2)]])
		it.set_metadata(0, {"family": fam})
		it.collapsed = true
		for s: String in fams[fam]:
			var v := _palette.create_item(it)
			v.set_text(0, PropInfo.stem_of(s).trim_prefix("syn_"))
			v.set_metadata(0, {"scene": s, "family": fam})
			_show_thumb(v, s)
		_show_thumb(it, fams[fam][0])
		if fam == _sel_family:
			it.select(0)
	var wanted: Array[String] = []   # family rows first: they are what shows while the variants are folded
	for row in root.get_children():
		wanted.append(String(fams[row.get_metadata(0)["family"]][0]))
	for row in root.get_children():
		for v in row.get_children():
			wanted.append(String(v.get_metadata(0)["scene"]))
	if active:
		_thumbs.want(wanted)
		_thumbs.need(_next_scene)


## Puts the picture on a palette row, now or when it has been made.
func _show_thumb(row: TreeItem, scene: String) -> void:
	row.set_icon_max_width(0, 56)
	if _thumbs.cache.has(scene):
		row.set_icon(0, _thumbs.cache[scene])
	else:
		if not _rows.has(scene):
			_rows[scene] = []
		(_rows[scene] as Array).append(row)


func _on_thumb(scene: String, texture: Texture2D) -> void:
	for row in _rows.get(scene, []):
		if is_instance_valid(row):
			(row as TreeItem).set_icon(0, texture)
	_rows.erase(scene)
	if scene == _next_scene:
		_preview.texture = texture
	var at := _picked_indices()
	if not at.is_empty() and doc.props[at[0]]["scene"] == scene:
		_picked_view.texture = texture


func _update_preview() -> void:
	_preview.texture = _thumbs.cache.get(_next_scene)
	if active:
		_thumbs.need(_next_scene)


func _on_palette() -> void:
	var it := _palette.get_selected()
	if it == null:
		return
	var m: Dictionary = it.get_metadata(0)
	if m.has("scene"):
		_sel_family = m["family"]
		_sel_scene = m["scene"]
		_whole_family.set_pressed_no_signal(false)
	else:
		_select_family(m["family"])
		_whole_family.set_pressed_no_signal(true)
	_next_scene = _roll_scene()
	_update_ghost()


func _fill_stamp_tree() -> void:
	_stamp_tree.clear()
	var root := _stamp_tree.create_item()
	var groups := {}
	for i in stamps.stamps.size():
		var s: Dictionary = stamps.stamps[i]
		var g := String(s.get("group", "Stamps"))
		if not groups.has(g):
			groups[g] = _stamp_tree.create_item(root)
			(groups[g] as TreeItem).set_text(0, g)
			(groups[g] as TreeItem).set_selectable(0, false)
		var it := _stamp_tree.create_item(groups[g])
		var region := String(s.get("region", ""))
		it.set_text(0, "%s  (%d)%s" % [String(s.get("title", s["name"])), (s["props"] as Array).size(), ("  " + region.replace("_", " ")) if region != "" else ""])
		it.set_metadata(0, i)


func _on_stamp() -> void:
	var it := _stamp_tree.get_selected()
	if it == null or it.get_metadata(0) == null:
		return
	_stamp = stamps.stamps[int(it.get_metadata(0))]
	_capture_btn.button_pressed = false
	_refresh_marks()


func _fill_exit_names() -> void:
	_exit_pick.clear()
	var names: Array = doc.exits.keys()
	for n in doc.entries.keys():
		if not names.has(n):
			names.append(n)
	names.sort()
	for n: String in names:
		_exit_pick.add_item(n)


func _add_exit_name() -> void:
	var n := _exit_new.text.strip_edges().to_upper()
	if n.is_empty() or doc == null:
		return
	if not doc.exits.has(n):
		_begin_change()
		doc.exits[n] = []
		doc.entries[n] = []
		_changed()
	_fill_exit_names()
	for i in _exit_pick.item_count:
		if _exit_pick.get_item_text(i) == n:
			_exit_pick.select(i)
	_exit_new.text = ""


func _modes(parent: Control, t: int, names: Array[String], columns: int) -> void:
	var grid := GridContainer.new()
	grid.columns = columns
	parent.add_child(grid)
	var group := ButtonGroup.new()
	_mode_groups[t] = group
	for i in names.size():
		var b := _toggle(grid, names[i], group)
		b.set_meta("mode", i)
		b.button_pressed = i == 0
		b.pressed.connect(func() -> void:
			_moving = -1
			_update_ghost()
			_refresh_marks()
			_refresh_selection())


func _tool_box(parent: Control) -> VBoxContainer:
	var b := VBoxContainer.new()
	parent.add_child(b)
	_boxes.append(b)
	return b


func _toggle(parent: Control, text: String, group: ButtonGroup) -> Button:
	var b := _button(parent, text)
	b.toggle_mode = true
	b.button_group = group
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


func _button(parent: Control, text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	return b


func _label(parent: Control, text: String) -> Label:
	var l := Label.new()
	l.text = text
	if parent is HBoxContainer:
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	else:
		# Wraps to the panel. Inside a row it must not: an autowrapping label in an HBox shrinks to one letter per line.
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l


func _row(parent: Control) -> HBoxContainer:
	var r := HBoxContainer.new()
	parent.add_child(r)
	return r


func _spin(parent: Control, lo: float, hi: float, value: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 1
	s.value = value
	s.get_line_edit().focus_mode = Control.FOCUS_CLICK
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(s)
	return s


func _check_box(parent: Control, text: String, on: bool) -> CheckBox:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = on
	c.focus_mode = Control.FOCUS_NONE
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(c)
	return c
