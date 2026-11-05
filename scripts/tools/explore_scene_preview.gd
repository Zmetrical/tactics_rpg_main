extends Node3D
## Debug browser for the exploration scenes (scenes/explore/, not props): next / previous, and a search over path, region and theme.
## Each scene is drawn as the exploration view draws it: the same stage, props, ground paint and light, but with no world, run or save.
## There are no location links here: a room opens its north and south middle exits and closes the rest, a road square opens all of its own.
## Path content (chests, gates) is not placed.
## Run scenes/run/explore_scene_preview.tscn (F6). `EXPLORE_SCENE=res://scenes/explore/...` opens that scene first. Writes nothing.
const Loader = preload("res://scripts/explore/location_loader.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const BattleView = preload("res://scripts/battle/battle_view.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const Dress = preload("res://scripts/explore/location_dress.gd")
const ForegroundFade = preload("res://scripts/explore/foreground_fade.gd")

const ROOT := "res://scenes/explore"
const PARTY_SIZE := 4
const MOVE_SPEED := 14.0   # WASD, tiles per second

@export_file("*.tscn") var start_scene := ""

@onready var search: LineEdit = $UI/Root/ListPanel/Box/Search
@onready var count_label: Label = $UI/Root/ListPanel/Box/Count
@onready var scroll: ScrollContainer = $UI/Root/ListPanel/Box/Scroll
@onready var list: VBoxContainer = $UI/Root/ListPanel/Box/Scroll/List
@onready var info: Label = $UI/Root/Bar/Row/Info

var entries: Array[Dictionary] = []   # {path, label, region, theme, words, button}
var shown: Array[int] = []            # entries matching the search, in order
var current := -1
var stage: Stage3D = null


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
	for i in entries.size():
		_add_button(i)
	_filter("")
	var first := OS.get_environment("EXPLORE_SCENE")
	if first.is_empty():
		first = start_scene
	var at := entries.find_custom(func(e: Dictionary) -> bool: return e["path"] == first)
	if not entries.is_empty():
		show_scene(maxi(at, 0))


func _process(delta: float) -> void:
	if stage == null or search.has_focus():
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
		if not file.ends_with(".tscn"):
			continue
		var path := dir.path_join(file)
		var text := FileAccess.get_file_as_string(path)
		var region := _meta_text(text, "region")
		var theme_name := _meta_text(text, "theme")
		var label := path.trim_prefix(ROOT + "/").trim_suffix(".tscn").trim_prefix("path/")
		var title := _meta_text(text, "title")
		entries.append({"path": path, "label": label, "region": region, "theme": theme_name, "shape": _meta_text(text, "shape"),
				"words": ("%s %s %s %s" % [path.trim_prefix(ROOT), region, theme_name, title]).to_lower()})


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
	list.add_child(b)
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
	shown.clear()
	for i in entries.size():
		var ok := true
		for w in words:
			if not String(entries[i]["words"]).contains(w):
				ok = false
				break
		(entries[i]["button"] as Button).visible = ok
		if ok:
			shown.append(i)
	_update_count()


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
	if current >= 0:
		(entries[current]["button"] as Button).set_pressed_no_signal(false)
	current = i
	var e := entries[i]
	var b := e["button"] as Button
	b.set_pressed_no_signal(true)
	scroll.ensure_control_visible.call_deferred(b)
	_update_count()
	var why := _build(e)
	if why != "":
		info.text = "%s: %s" % [e["label"], why]
		push_error("explore preview: " + why)


## A fresh stage per scene: ground paint changes the stage's light and blocks.
func _build(e: Dictionary) -> String:
	if stage != null:
		stage.free()
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	var region := StringName(String(e["region"]).to_upper())
	var loc := PreviewLocation.new()
	loc.scene_path = e["path"]
	loc.biome = String(Regions.BATTLE_BIOME.get(region, &"plains"))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(loc.scene_path)
	var shape_exits := {"end": ["N0"], "straight": ["N0", "S0"], "turn": ["N0", "E0"], "t": ["N0", "E0", "S0"], "cross": ["N0", "E0", "S0", "W0"], "room": ["N1", "S1"]}
	var names: Array = shape_exits.get(String(e["shape"]), ["N1", "S1"])
	for k in names.size():
		loc.exits.append(PreviewExit.new(k + 1, names[k]))
	var scene: Loader.LocationScene = Loader.load_location(loc, PARTY_SIZE, rng)
	if not scene.valid:
		return scene.why
	var grid = BattleView.grid_from_map(scene.map)["grid"]
	stage.build_map(grid, Vector2i(scene.map.width, scene.map.height))
	stage.build_props(scene.map.props)
	stage.build_prop_shadows(scene.map.grid_props, grid)
	stage.build_tile_layers(loc.scene_path)
	Dress.close_exits(stage, grid, scene, region, scene.map.grid_props.size() + 1)
	var open_cells := {}
	for k in names.size():
		for c: Vector2i in scene.exits[k + 1]:
			open_cells[c] = true
	var is_room: bool = String(e["shape"]) == "room"
	var used := Dress.used_road(scene, is_room)
	var paint := GroundPaint.new()
	paint.name = "GroundPaint"
	stage.add_child(paint)
	paint.paint(stage, grid, region, used, hash(loc.scene_path), scene.mood, Vector2i(scene.map.width, scene.map.height))
	Dress.grow_over_lanes(stage, grid, scene, region, used, open_cells, hash(loc.scene_path))
	for rec: Dictionary in scene.interact:
		var n := (rec["scene"] as PackedScene).instantiate() as Node3D
		n.transform = rec["xform"]
		stage.add_child(n)
	var fade := ForegroundFade.new()
	stage.add_child(fade)
	fade.setup(stage, grid)
	paint.dither_props(stage, grid, Vector2i(scene.map.width, scene.map.height))
	info.text = "%s   |   %s   |   %s, %s   |   %d x %d" % [scene.title, e["label"], String(e["theme"]).replace("_", " "), scene.mood, scene.map.width, scene.map.height]
	return ""
