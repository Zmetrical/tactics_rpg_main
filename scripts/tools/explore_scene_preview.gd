extends Node3D
## Debug browser for the exploration scenes (scenes/explore/, not props): next / previous, and a search over path, region and theme.
## The list has a tab per kind (Rooms, Road squares, Castle) and, inside a tab, an accordion per theme (rooms) or road shape. A search shows its match count on each tab.
## Each scene is drawn as the exploration view draws it: the same stage, props, ground paint and light, but with no world, run or save.
## There are no location links here: a room opens its north and south middle exits and closes the rest, a road square opens all of its own.
## Path content (chests, gates) is not placed.
## WASD pans, Q / E turn, R / F tilt (not while editing).
## Run scenes/run/explore_scene_preview.tscn (F6). `EXPLORE_SCENE=res://scenes/explore/...` opens that scene first. Writes nothing, unless
## the scene editor (Tab, scripts/tools/scene_editor/scene_editor.gd) saves an edit.
const Loader = preload("res://scripts/explore/location_loader.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const BattleView = preload("res://scripts/battle/battle_view.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const Dress = preload("res://scripts/explore/location_dress.gd")
const ForegroundFade = preload("res://scripts/explore/foreground_fade.gd")
const SceneEditor = preload("res://scripts/tools/scene_editor/scene_editor.gd")

const ROOT := "res://scenes/explore"
const PARTY_SIZE := 4
const MOVE_SPEED := 14.0   # WASD, tiles per second
const INDENT := 12
const TAB_COLUMNS := 3
## The tabs, in order, by the folder a scene sits in under scenes/explore. A folder not named here gets a tab of its own after these.
const TAB_OF := {"room": "Rooms", "path": "Road squares", "castle": "Castle"}

@export_file("*.tscn") var start_scene := ""

@onready var search: LineEdit = $UI/Root/ListPanel/Box/Search
@onready var count_label: Label = $UI/Root/ListPanel/Box/Count
@onready var scroll: ScrollContainer = $UI/Root/ListPanel/Box/Scroll
@onready var list: VBoxContainer = $UI/Root/ListPanel/Box/Scroll/List
@onready var info: Label = $UI/Root/Bar/Row/Info

var entries: Array[Dictionary] = []   # {path, label, region, theme, words, tab, leaf, button}
var shown: Array[int] = []            # entries matching the search in the tab showing, in order
var current := -1
var tab_names: Array[String] = []     # the tabs, in order
var tab_cat := ""                     # the tab showing
var tab_buttons := {}                 # tab -> its button
var leaves: Array[Dictionary] = []    # the tab's accordions, each with its "tab" title
var leaf_at := {}
var searching := false
var stage: Stage3D = null
var grid = null                       # the Grid of the scene drawn (the scene editor picks cells on it)
var editor: SceneEditor = null
var _edit_button: Button


## What the location loader reads from a world location; this one has no links.
class PreviewLocation extends RefCounted:
	var id := 0
	var scene_path := ""
	var biome := ""
	var exits := []    # PreviewExit
	var mirror := false
	var rot := 0


class PreviewExit extends RefCounted:
	var to := 0
	var scene_exit := ""

	func _init(p_to: int, p_exit: String) -> void:
		to = p_to
		scene_exit = p_exit


func _ready() -> void:
	_style_search()
	$UI/Root/Bar/Row/Prev.pressed.connect(_step.bind(-1))
	$UI/Root/Bar/Row/Next.pressed.connect(_step.bind(1))
	search.text_changed.connect(_filter)
	search.text_submitted.connect(_on_search_submitted)
	search.gui_input.connect(_on_search_input)
	_scan(ROOT)
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["label"]) < String(b["label"]))
	_order_tabs()
	for i in entries.size():
		_add_button(i)
	_build_tabs()
	_filter("")
	editor = SceneEditor.new()
	editor.name = "SceneEditor"
	add_child(editor)
	editor.setup(self, $UI/Root)
	_edit_button = Button.new()
	_edit_button.custom_minimum_size = Vector2(190, 0)
	_edit_button.focus_mode = Control.FOCUS_NONE
	_edit_button.pressed.connect(editor.toggle)
	$UI/Root/Bar/Row.add_child(_edit_button)
	$UI/Root/Bar/Row.move_child(_edit_button, 0)
	var play := Button.new()
	play.text = "Explore test (T)"
	play.custom_minimum_size = Vector2(170, 0)
	play.focus_mode = Control.FOCUS_NONE
	play.pressed.connect(explore_test)
	$UI/Root/Bar/Row.add_child(play)
	$UI/Root/Bar/Row.move_child(play, 1)
	var first := OS.get_environment("EXPLORE_SCENE")
	if first.is_empty():
		first = String(RunState.get_meta(&"preview_return", start_scene))   # back from an explore test
	var at := entries.find_custom(func(e: Dictionary) -> bool: return e["path"] == first)
	if not entries.is_empty():
		show_scene(maxi(at, 0))


func _process(delta: float) -> void:
	_edit_button.text = "Back to normal (Tab)" if editor.active else "Edit (Tab)"
	if stage != null:   # W / S pan here, so R / F tilt; while editing, R and F are the editor's
		stage.tilt_keys = [] if editor != null and editor.active else [KEY_R, KEY_F]
	if stage == null or get_viewport().gui_get_focus_owner() is LineEdit:
		return
	var move := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S)))
	if move == Vector2.ZERO:
		return
	var rig := stage.get_node("CameraRig") as Node3D
	var right := rig.global_basis.x
	var forward := Vector3(rig.global_basis.z.x, 0.0, rig.global_basis.z.z).normalized() * -1.0
	rig.position += (right * move.x + forward * move.y) * MOVE_SPEED * delta


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		search.release_focus()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT:
				_step(-1)
			KEY_RIGHT:
				_step(1)
			KEY_T:
				explore_test()
			KEY_SLASH:	
				search.grab_focus()
				search.edit()
				get_viewport().set_input_as_handled()


func _on_search_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		search.release_focus()
		search.accept_event()


func _on_search_submitted(_text: String) -> void:
	search.release_focus()
	if not shown.is_empty():
		show_scene(shown[0])


## Every scene under `dir`, read as text: instancing all of them would load every model.
func _scan(dir: String) -> void:
	for sub in DirAccess.get_directories_at(dir):
		if sub != "props":
			_scan(dir.path_join(sub))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".tscn"):
			_scan_file(dir.path_join(file))


func _scan_file(path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var region := _meta_text(text, "region")
	var theme_name := _meta_text(text, "theme")
	var label := path.trim_prefix(ROOT + "/").trim_suffix(".tscn").trim_prefix("path/")
	var title := _meta_text(text, "title")
	var shape := _meta_text(text, "shape")
	var rel := path.trim_prefix(ROOT + "/")
	var folder := rel.get_slice("/", 0)
	var tab := String(TAB_OF.get(folder, folder.capitalize()))
	var group := "General"
	if folder == "room" and rel.count("/") >= 2:
		group = rel.get_slice("/", 1).replace("_", " ").capitalize()
	elif folder == "path":
		group = shape.capitalize() if shape != "" else "Other"
	entries.append({"path": path, "label": label, "region": region, "theme": theme_name, "shape": shape, "tab": tab, "group": group,
			"words": ("%s %s %s %s %s" % [path.trim_prefix(ROOT), region, theme_name, title, tab]).to_lower()})


static func _meta_text(text: String, key: String) -> String:
	var tag := 'metadata/%s = "' % key
	var at := text.find(tag)
	if at < 0:
		return ""
	at += tag.length()
	return text.substr(at, text.find('"', at) - at)


func _add_button(i: int) -> void:
	var b := Button.new()
	b.text = String(entries[i]["label"])
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tooltip_text = "%s\n%s" % [entries[i]["path"], entries[i]["theme"]]
	b.pressed.connect(show_scene.bind(i))
	var l := _leaf_index(String(entries[i]["tab"]), String(entries[i]["group"]))
	(leaves[l]["body"] as Control).add_child(b)
	entries[i]["leaf"] = l
	entries[i]["button"] = b


## The theme has no LineEdit look: it borrows the theme's inner panel and ink.
func _style_search() -> void:
	var box := search.get_theme_stylebox(&"panel", &"InnerPanel")
	search.add_theme_stylebox_override(&"normal", box)
	search.add_theme_stylebox_override(&"read_only", box)
	search.add_theme_stylebox_override(&"focus", search.get_theme_stylebox(&"focus", &"Button"))
	var ink := search.get_theme_color(&"font_color", &"Label")
	search.add_theme_color_override(&"font_color", ink)
	search.add_theme_color_override(&"caret_color", ink)
	search.add_theme_color_override(&"font_placeholder_color", Color(ink, 0.5))


## All the words must appear somewhere in the path, region or theme ("castle gate", "forest cross").
func _filter(text: String) -> void:
	var words := text.to_lower().split(" ", false)
	searching = not words.is_empty()
	shown.clear()
	var leaf_hits := {}   # accordion -> how many of its scenes match, in the tab showing
	var tab_hits := {}    # tab -> how many of its scenes match
	for i in entries.size():
		var ok := true
		for w in words:
			if not String(entries[i]["words"]).contains(w):
				ok = false
				break
		var in_tab: bool = entries[i]["tab"] == tab_cat
		(entries[i]["button"] as Button).visible = ok and in_tab
		if ok:
			tab_hits[entries[i]["tab"]] = int(tab_hits.get(entries[i]["tab"], 0)) + 1
			if in_tab:
				shown.append(i)
				var l := int(entries[i]["leaf"])
				leaf_hits[l] = int(leaf_hits.get(l, 0)) + 1
	for l in leaves.size():
		leaves[l]["count"] = int(leaf_hits.get(l, 0))
		leaves[l]["note"] = "(%d)" % int(leaves[l]["count"])
		_draw_section(leaves[l])
	for tab: String in tab_buttons:
		(tab_buttons[tab] as Button).text = ("%s (%d)" % [tab, int(tab_hits.get(tab, 0))]) if searching else tab
	_update_count()


## The tabs in TAB_OF's order, then any other folder. The first one shows.
func _order_tabs() -> void:
	var have := {}
	for e in entries:
		have[e["tab"]] = true
	for folder: String in TAB_OF:
		if have.has(TAB_OF[folder]):
			tab_names.append(String(TAB_OF[folder]))
	for e in entries:
		if not tab_names.has(e["tab"]):
			tab_names.append(String(e["tab"]))
	if not tab_names.is_empty():
		tab_cat = tab_names[0]


## One equal-width button per tab, in a grid under the search.
func _build_tabs() -> void:
	var grid := GridContainer.new()
	grid.columns = clampi(tab_names.size(), 1, TAB_COLUMNS)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	var box := search.get_parent()
	box.add_child(grid)
	box.move_child(grid, search.get_index() + 1)
	var group := ButtonGroup.new()
	for tab in tab_names:
		var tb := Button.new()
		tb.text = tab
		tb.toggle_mode = true
		tb.button_group = group
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tb.button_pressed = tab == tab_cat
		tb.pressed.connect(_set_tab.bind(tab))
		grid.add_child(tb)
		tab_buttons[tab] = tb


func _set_tab(tab: String) -> void:
	tab_cat = tab
	(tab_buttons[tab] as Button).set_pressed_no_signal(true)
	_filter(search.text)


## The accordion for a group in a tab, made the first time it is asked for, open.
func _leaf_index(tab: String, group: String) -> int:
	var key := tab + "/" + group
	if not leaf_at.has(key):
		var sec := _section(list, group, true, INDENT)
		sec["tab"] = tab
		leaf_at[key] = leaves.size()
		leaves.append(sec)
	return int(leaf_at[key])


## One accordion section: a header that shows or hides its scenes. {title, open, count, note, head, wrap, body}.
func _section(parent: Control, title: String, open: bool, indent := 0) -> Dictionary:
	var sec := {"title": title, "open": open, "count": -1, "note": ""}
	var head := Button.new()
	head.focus_mode = Control.FOCUS_NONE
	head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.pressed.connect(func() -> void: _set_open(sec, not sec["open"]))
	parent.add_child(head)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wrap: Control = body
	if indent > 0:
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", indent)
		margin.add_child(body)
		wrap = margin
	parent.add_child(wrap)
	sec["head"] = head
	sec["wrap"] = wrap
	sec["body"] = body
	_draw_section(sec)
	return sec


func _set_open(sec: Dictionary, on: bool) -> void:
	sec["open"] = on
	_draw_section(sec)


## A section with no matches is hidden. While a search is typed, a section with a match stands open whatever its header says.
func _draw_section(sec: Dictionary) -> void:
	var live := int(sec["count"]) != 0
	var is_open := live and (bool(sec["open"]) or searching)
	var note := String(sec["note"])
	var head := sec["head"] as Button
	head.text = "%s %s%s" % ["[-]" if is_open else "[+]", sec["title"], "  " + note if note != "" else ""]
	head.visible = live
	(sec["wrap"] as Control).visible = is_open


func _update_count() -> void:
	var at := shown.find(current)
	count_label.text = "%d / %d" % [at + 1, shown.size()] if at >= 0 else "%d found" % shown.size()


## Moves through the scenes the search left, wrapping at the ends.
func _step(by: int) -> void:
	if shown.is_empty():
		return
	var at := shown.find(current)
	if at < 0:
		show_scene(shown[0])
	else:
		show_scene(shown[posmod(at + by, shown.size())])


func show_scene(i: int) -> void:
	if i != current and editor != null and not editor.may_leave():
		return
	if current >= 0:
		(entries[current]["button"] as Button).set_pressed_no_signal(false)
	current = i
	var e := entries[i]
	if e["tab"] != tab_cat:
		_set_tab(e["tab"])   # a scene named by EXPLORE_SCENE can be on another tab
	var b := e["button"] as Button
	b.set_pressed_no_signal(true)
	_set_open(leaves[int(e["leaf"])], true)   # a step by key can land in a closed accordion
	scroll.ensure_control_visible.call_deferred(b)
	_update_count()
	if editor != null and editor.active:
		editor.open(e["path"])   # draws the scene itself, from its working copy
		return
	var why := _build(e)
	if why != "":
		info.text = "%s: %s" % [e["label"], why]
		push_error("explore preview: " + why)


## A new scene from the file: adds it to the list (its tab and accordion) and returns its index. The scene editor's new scenes.
func add_entry(path: String) -> int:
	var before := entries.size()
	_scan_file(path)
	_add_button(before)
	_filter(search.text)
	return before


func _build(e: Dictionary) -> String:
	return build_path(e["path"], String(e["region"]), String(e["shape"]), String(e["theme"]), String(e["label"]), false)


## A fresh stage per scene: ground paint changes the stage's light and blocks. `keep_view` keeps the camera where it was (the scene
## editor redraws after every stroke). `scene_path` may be a working copy; `label` names the scene in the info bar; `seed_path` (the real
## scene's path) seeds the camp, ground patches and lane cover, so a working copy looks like its scene. A scene that does not load leaves
## the stage drawn before it.
func build_path(scene_path: String, region_name: String, shape: String, theme_name: String, label: String, keep_view: bool, seed_path := "") -> String:
	var seed_key := hash(seed_path if seed_path != "" else scene_path)
	var region := StringName(region_name.to_upper())
	var loc := PreviewLocation.new()
	loc.scene_path = scene_path
	loc.biome = String(Regions.BATTLE_BIOME.get(region, &"plains"))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_key
	var shape_exits := {"end": ["N0"], "straight": ["N0", "S0"], "turn": ["N0", "E0"], "t": ["N0", "E0", "S0"], "cross": ["N0", "E0", "S0", "W0"], "room": ["N1", "S1"]}
	var names: Array = shape_exits.get(shape, ["N1", "S1"])
	for k in names.size():
		loc.exits.append(PreviewExit.new(k + 1, names[k]))
	var scene: Loader.LocationScene = Loader.load_location(loc, PARTY_SIZE, rng)
	if not scene.valid:
		return scene.why
	var view := {}
	if stage != null:
		if keep_view and stage._rig != null:
			view = {"pos": stage._rig.position, "yaw": stage.yaw_degrees, "dist": stage._distance}
		stage.free()
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	grid = BattleView.grid_from_map(scene.map)["grid"]
	stage.build_map(grid, Vector2i(scene.map.width, scene.map.height))
	if not view.is_empty():
		stage._rig.position = view["pos"]
		stage._rig_home = view["pos"]
		stage.yaw_degrees = view["yaw"]
		stage.yaw_target = view["yaw"]
		stage._distance = view["dist"]
		stage.cam_dist = view["dist"]   # through the lens (an orthographic camera sizes by it)
		stage._fit_shadows()
	stage.build_props(scene.map.props)
	stage.build_prop_shadows(scene.map.grid_props, grid)
	stage.build_tile_layers(loc.scene_path)
	Dress.close_exits(stage, grid, scene, region, scene.map.grid_props.size() + 1)
	var open_cells := {}
	for k in names.size():
		for c: Vector2i in scene.exits[k + 1]:
			open_cells[c] = true
	var is_room: bool = shape == "room"
	var used := Dress.used_road(scene, is_room)
	var paint := GroundPaint.new()
	paint.name = "GroundPaint"
	stage.add_child(paint)
	paint.paint(stage, grid, region, used, seed_key, scene.mood, Vector2i(scene.map.width, scene.map.height))
	Dress.grow_over_lanes(stage, grid, scene, region, used, open_cells, seed_key)
	for rec: Dictionary in scene.interact:
		var n := (rec["scene"] as PackedScene).instantiate() as Node3D
		n.transform = rec["xform"]
		stage.add_child(n)
	var fade := ForegroundFade.new()
	stage.add_child(fade)
	fade.setup(stage, grid)
	paint.dither_props(stage, grid, Vector2i(scene.map.width, scene.map.height))
	info.text = "%s   |   %s   |   %s, %s   |   %d x %d" % [scene.title, label, theme_name.replace("_", " "), scene.mood, scene.map.width, scene.map.height]
	return ""


# --- Explore test -----------------------------------------------------------------------------------------------------------

## The real exploration on the drawn scene (scenes/run/explore_preview.tscn): the saved run's party when there is one, else a new
## run's. The save is never written there.
func explore_test() -> void:
	if current < 0 or (editor != null and editor.active):
		return
	RunState.set_meta(&"test_scene", String(entries[current]["path"]))
	RunState.active = false
	RunFlow.to_scene("res://scenes/run/explore_preview.tscn")
