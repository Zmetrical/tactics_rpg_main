extends Node3D
## Model preview: one Blockbench glTF from art/models/ on the game's stage, so it gets the battle's filter and lighting,
## either on a plain lawn or in an exploration scene from scenes/explore/, drawn as the exploration view draws it.
## It is lit like a unit (the unit layer and its camera light).
## 2D / 3D picks the game's sprite units, drawn by the stage as in battle with the same motions, or the models. It opens on a sprite (owner); `MODEL_UNITS=3d` or `MODEL_PREVIEW` opens on a model.
## Owner, 2026-11-26: units will be sprites and bosses 3D Blockbench models; the preview keeps both.
## The models are figurines: every motion moves, leans, squashes or stretches the whole model, never a limb, with the
## battle's own timings (combat_director.gd, stage_3d.gd). Decisions: docs/decisions/2026-11-26-model-preview-motion.md.
##   Pickers, [ / ]: switch model, , / .: switch scene.   1-6: walk, melee, shoot, cast, hit, idle.
##   Left / Right: turn the model a quarter.   Q / E: turn the camera a quarter.   Wheel: zoom.
## The view is square to the grid and looks down at 40 degrees; W / S tilt it (hold to glide).
## The "effects room" scene is a lawn with a patch of every ground effect the battle draws, named (`MODEL_SCENE=effects`).
## Run scenes/run/model_preview.tscn (F6). `MODEL_PREVIEW=res://art/models/<name>/<name>.gltf` picks the first model,
## `MODEL_SCENE=res://scenes/explore/...` the first scene (`lawn` = the lawn). Writes nothing.
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const Loader = preload("res://scripts/explore/location_loader.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const BattleView = preload("res://scripts/battle/battle_view.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const Dress = preload("res://scripts/explore/location_dress.gd")
const ForegroundFade = preload("res://scripts/explore/foreground_fade.gd")
const ScenePreview = preload("res://scripts/tools/explore_scene_preview.gd")
const TerrainTiles = preload("res://scripts/battle/terrain_tiles.gd")
const TilePicker = preload("res://scripts/tools/tile_picker.gd")
const KitProps = preload("res://scripts/tools/kit_props.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")

const THEME := "res://ui/theme/tactics_theme.tres"
const LAWN := Vector2i(7, 7)
const MODELS_DIR := "res://art/models"
const SCENES_DIR := "res://scenes/explore"
const PARTY_SIZE := 4
const WALK_SIDE := 2   # the walk goes round a square this many tiles a side and ends where it started
const BREATH_TIME := 0.6
const BREATH := Vector2(0.98, 1.04)
## Both lights together over-light the texture (the top went pink-white); x0.75 keeps the palette's colours and x0.6 read
## dark again (concepts/kobold/compare/light_options_sun.png). With wrapped diffuse, owner's pick of four
## (concepts/fox/compare/light_no_angle_options.png, option 4): plain diffuse left the side away from the sun dark brown.
const LIGHT_GAIN := 0.75
## The unit blob is sized for a slim sprite (0.8 of a tile); a figurine's body is wider and hid it. x1.4 (about 1.1 tiles)
## shows its rim round the feet; x1.8 spread past the tile.
const BLOB_SCALE := 1.4
@export_file("*.gltf", "*.glb") var model_path := "res://art/models/fox/fox.gltf"

var stage: Stage3D
var grid: Grid
var home_cell := LAWN / 2
var figure: Node3D   # moves and turns: the battle's unit holder
var model: Node3D    # squashes and stretches from its feet, inside `figure`
var facing := 2      # quarter turns; 0 = the model's front (-Z) looks down the lawn, 2 = toward the opening camera
var camera_tilt := 40   # degrees down from level, the battle's (owner: better than the 50 tried first)
const TILT_KEY_STEP := 2
const TILT_MIN := 30
const TILT_MAX := 75
var paths: PackedStringArray
var picker: OptionButton
var scenes: Array[Dictionary] = []   # {path, region, shape, theme, label}; the lawn is item 0 of the scene picker
var scene_picker: OptionButton
var motion: Tween
## 2D sprite units instead of the 3D models; `unit` is the sprite one on the stage now, and `_last_pick` the other list's choice.
var units_2d := false
var unit: Unit
var _last_pick := 0
## Art migration test kit (docs/direction/art_migration.md, phase 2): the blocks drawn from the Adventure Begins sheet
## (terrain_tiles.gd TILES) instead of the flat painted ground. On by default (owner, 2026-11-26); `MODEL_KIT=0` starts with it off.
var use_kit := true
const FIRST_SCENE := "res://scenes/explore/path/village_basin/end_none_1.tscn"
## Parts of the stage's finish that can be switched off to look at what each does: label -> shown. `MODEL_SHADERS_OFF=palette,dither`
## starts with those off.
const SHADER_PARTS := {"palette": "Colour palette", "paper": "Paper highlights", "dither": "Dither", "pixels": "Chunky pixels",
	"ink": "Outlines"}
## Part -> true when switched off. All on by default (owner, 2026-11-26).
var shader_off := {}
## Outline widths in screen pixels by what is outlined, 0 = none; tiles and props are outlined in white, units in the backdrop brown (owner, 2026-11-26).
## `MODEL_OUTLINE=5,3,3` (tiles, props, units) sets them for renders.
var line_tiles := 5
var line_props := 3
var line_units := 3
## Size sliders, in screen pixels. 0 = as the game: the watercolor pass's chunky pixel for this window. A line thinner than a
## chunky pixel breaks up, because the pass keeps one sample per chunky pixel. `MODEL_PIXEL` sets it for renders.
var pixel_size := 0
const SIZE_MAX := 8
## The camera is square to the grid, not the battle's diagonal (owner, 2026-11-26: the sprites are drawn top-down, four ways).
const CAM_YAW := 0.0
## The figure grows as the camera zooms out, so it keeps more pixels (owner, 2026-11-26: "the scale kinda follows").
## The preview opens at the closest zoom (owner: "this zoom is the default"), where the figure is its normal size.
## grow_size: its size at the farthest zoom, percent of normal. It grows evenly from the opening zoom to there.
var grow_size := 125
## Behind the land: the ink brown (gbc_ink.gdshader `ink`), which the watercolor pass keeps as it is (owner, 2026-11-26).
const BACKDROP := Color("453b2f")


func _ready() -> void:
	use_kit = OS.get_environment("MODEL_KIT") != "0"
	for part: String in OS.get_environment("MODEL_SHADERS_OFF").split(",", false):
		shader_off[part] = true
	pixel_size = clampi(OS.get_environment("MODEL_PIXEL").to_int(), 0, SIZE_MAX)
	var widths := OS.get_environment("MODEL_OUTLINE").split(",", false)
	if widths.size() == 3:
		line_tiles = clampi(widths[0].to_int(), 0, SIZE_MAX)
		line_props = clampi(widths[1].to_int(), 0, SIZE_MAX)
		line_units = clampi(widths[2].to_int(), 0, SIZE_MAX)
	var env_path := OS.get_environment("MODEL_PREVIEW")
	if not env_path.is_empty():
		model_path = env_path
	paths = _find_models()
	if not paths.has(model_path):
		paths.insert(0, model_path)
	units_2d = OS.get_environment("MODEL_UNITS") != "3d" and env_path.is_empty()
	RenderingServer.frame_pre_draw.connect(_frame_outlined_sprite)   # before the stage's own, which copies the frame to the mask
	_scan_scenes(SCENES_DIR)
	scenes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["label"]) < String(b["label"]))
	scenes.push_front({"path": EFFECTS_ROOM, "region": "", "shape": "", "theme": "", "label": "effects room"})
	_build_ui()
	Stage3D._kept_yaw = CAM_YAW
	Stage3D._kept_distance = Stage3D.CAM_MIN_DIST   # the opening zoom; the wheel's zoom is then kept across scenes
	var first := OS.get_environment("MODEL_SCENE")
	if first.is_empty():
		first = FIRST_SCENE
	var at := scenes.find_custom(func(e: Dictionary) -> bool: return e["path"] == first)
	_set_scene(at + 1)   # not found: -1 + 1 = the lawn
	_select(0 if units_2d else paths.find(model_path))


func _process(_delta: float) -> void:
	if stage != null:
		_place_effect_names()
	if stage != null and is_instance_valid(figure):
		var t := clampf(inverse_lerp(Stage3D.CAM_MIN_DIST, Stage3D.CAM_MAX_DIST, stage.cam_dist), 0.0, 1.0)
		figure.scale = Vector3.ONE * lerpf(1.0, grow_size / 100.0, t)


# --- The ground: the lawn, or an exploration scene -------------------------------------------------------------------

## Every scene under `dir` but the props, read as text as the scene preview reads them (instancing them would load every model).
func _scan_scenes(dir: String) -> void:
	for sub in DirAccess.get_directories_at(dir):
		if sub != "props":
			_scan_scenes(dir.path_join(sub))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".tscn"):
			var path := dir.path_join(file)
			var text := FileAccess.get_file_as_string(path)
			scenes.append({"path": path, "region": ScenePreview._meta_text(text, "region"), "shape": ScenePreview._meta_text(text, "shape"),
				"theme": ScenePreview._meta_text(text, "theme"), "label": path.trim_prefix(SCENES_DIR + "/").trim_suffix(".tscn")})


## 0 = the lawn; i > 0 = scenes[i - 1]. A fresh stage each time (ground paint changes the stage's light), the model kept.
func _set_scene(i: int) -> void:
	i = posmod(i, scenes.size() + 1)
	scene_picker.select(i)
	_stop()
	model = null
	unit = null
	_clear_effect_names()
	if stage != null:
		stage.free()
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	var drawn := i != 0 and _build_scene(scenes[i - 1]) == ""
	if drawn:
		stage.use_kept_view()               # the exploration view's distance, not the whole scene's
		stage.pin_camera_home(_home())      # and centred on the figure, as exploration centres on the party
	else:
		if i != 0:
			stage.free()
			stage = Stage3D.new()
			stage.name = "Stage"
			add_child(stage)
		grid = Grid.new()
		for y in LAWN.y:
			for x in LAWN.x:
				grid.set_tile(Vector2i(x, y), 0)
		stage.build_map(grid, LAWN)
		stage.use_kept_view()
		if use_kit:
			stage.terrain.mesh_library = TerrainTiles.build_library(Stage3D.STEP, Stage3D.BASE_DEPTH, Stage3D.WALL_LEVEL, true)
		home_cell = LAWN / 2
	(stage.get_node("WorldEnvironment") as WorldEnvironment).environment.background_color = BACKDROP
	figure = Node3D.new()
	figure.name = "Figure"
	stage.add_child(figure)
	# A battle unit's shadow: the stage's blob on the tile (stage_3d.gd add_unit), not a sun shadow of the model.
	var blob := MeshInstance3D.new()
	blob.name = "Blob"
	blob.mesh = stage._blob_mesh
	blob.position = Vector3(0.0, Stage3D.BLOB_LIFT, 0.0)
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blob.scale = Vector3(BLOB_SCALE, 1.0, BLOB_SCALE)
	figure.add_child(blob)
	if picker != null and picker.selected >= 0:
		_show(_entries()[picker.selected])
	_apply_shader_parts()
	if i != 0 and scenes[i - 1]["path"] == EFFECTS_ROOM:
		# The whole room in view, without changing the zoom the other scenes keep.
		stage._distance = EFFECTS_ROOM_DIST
		stage.cam_dist = EFFECTS_ROOM_DIST
		stage._fit_shadows()


## Draws a scene as the exploration view does and picks the figure's tile. Returns why it failed, or "".
## shortcut: a copy of explore_scene_preview.gd build_path (minus the editor's camera keeping and the info bar), because that
## one writes the scene preview's own UI; share one function when either changes.
func _build_scene(e: Dictionary) -> String:
	var scene_path := String(e["path"])
	if scene_path == EFFECTS_ROOM:
		_build_effects_room()
		return ""
	var shape := String(e["shape"])
	var seed_key := hash(scene_path)
	var region := StringName(String(e["region"]).to_upper())
	var loc := ScenePreview.PreviewLocation.new()
	loc.scene_path = scene_path
	loc.biome = String(Regions.BATTLE_BIOME.get(region, &"plains"))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_key
	var shape_exits := {"end": ["N0"], "straight": ["N0", "S0"], "turn": ["N0", "E0"], "t": ["N0", "E0", "S0"], "cross": ["N0", "E0", "S0", "W0"], "room": ["N1", "S1"]}
	var names: Array = shape_exits.get(shape, ["N1", "S1"])
	for k in names.size():
		loc.exits.append(ScenePreview.PreviewExit.new(k + 1, names[k]))
	var scene: Loader.LocationScene = Loader.load_location(loc, PARTY_SIZE, rng)
	if not scene.valid:
		push_error("model preview: %s: %s" % [scene_path, scene.why])
		return scene.why
	var size := Vector2i(scene.map.width, scene.map.height)
	grid = BattleView.grid_from_map(scene.map)["grid"]
	stage.build_map(grid, size)
	stage.build_props(scene.map.props)
	stage.build_prop_shadows(scene.map.grid_props, grid)
	stage.build_tile_layers(loc.scene_path)
	Dress.close_exits(stage, grid, scene, region, scene.map.grid_props.size() + 1)
	var open_cells := {}
	for k in names.size():
		for c: Vector2i in scene.exits[k + 1]:
			open_cells[c] = true
	var used := Dress.used_road(scene, shape == "room")
	var paint := GroundPaint.new()
	paint.name = "GroundPaint"
	stage.add_child(paint)
	paint.paint(stage, grid, region, used, seed_key, scene.mood, size)
	Dress.grow_over_lanes(stage, grid, scene, region, used, open_cells, seed_key)
	for rec: Dictionary in scene.interact:
		var n := (rec["scene"] as PackedScene).instantiate() as Node3D
		n.transform = rec["xform"]
		stage.add_child(n)
	var fade := ForegroundFade.new()
	stage.add_child(fade)
	fade.setup(stage, grid)
	paint.dither_props(stage, grid, size)
	if use_kit:
		_apply_kit(paint)
		_apply_picks(paint, used)
		KitProps.swap(stage)
	home_cell = _pick_home(size)
	return ""


## A flat lawn with a 2x2 patch of every ground effect, each laid as the battle lays it (stage_3d.gd set_surfaces).
func _build_effects_room() -> void:
	var rows := ceili(float(EFFECTS.size()) / EFFECT_COLUMNS)
	var size := Vector2i(EFFECT_COLUMNS * 3 + 1, rows * 4 + 1)   # two clear rows between patches, for the tags
	grid = Grid.new()
	for y in size.y:
		for x in size.x:
			grid.set_tile(Vector2i(x, y), 0)
	stage.build_map(grid, size)
	var surfaces := {}
	for k in EFFECTS.size():
		var corner := Vector2i(1 + (k % EFFECT_COLUMNS) * 3, 1 + (k / EFFECT_COLUMNS) * 4)
		for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			surfaces[corner + d] = EFFECTS[k]
		var tag := Label.new()
		tag.text = String(EFFECTS[k]).capitalize()
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_stylebox_override("normal", _effect_names.theme.get_stylebox("normal", "Button"))
		_effect_names.add_child(tag)
		# over the patch's near edge, so a tall effect does not hide behind its own name
		_effect_tags.append({"label": tag, "at": Stage3D.cell_to_world(corner, 0) + Vector3(0.5, 0.0, 1.7)})
	stage.set_surfaces(surfaces)
	home_cell = Vector2i(size.x / 2, 4 * (rows / 2 + 1))   # a bare lane near the middle


func _clear_effect_names() -> void:
	for tag: Dictionary in _effect_tags:
		(tag["label"] as Node).queue_free()
	_effect_tags.clear()


func _place_effect_names() -> void:
	for tag: Dictionary in _effect_tags:
		var label: Label = tag["label"]
		label.position = stage.camera.unproject_position(tag["at"]) - Vector2(label.size.x * 0.5, 0.0)


## The test kit (owner: "keep the colour of the first, and for the texture use the sprite"): every surface keeps the colour
## ground paint gives it, and takes only the light and dark of the Adventure Begins tiles that terrain_tiles.gd TILES maps
## to it. Tops: the painted ground (its grass, road and patch colours) patterned by height 0's grass tiles, roads by height
## 2's sand. Sides: the region's earth or stone, patterned by each block's side tiles. Water and light stay ground paint's.
func _apply_kit(paint: Node) -> void:
	var sheet := TerrainTiles._load_sheet()
	if sheet == null:
		return
	var img := sheet.get_image()
	var lib: MeshLibrary = stage.terrain.mesh_library
	var kit := TerrainTiles.build_library(Stage3D.STEP, Stage3D.BASE_DEPTH, Stage3D.WALL_LEVEL, true)
	for id in kit.get_item_list():
		var old := (lib.get_item_mesh(id) as Mesh).surface_get_material(0) as BaseMaterial3D
		var mat := (kit.get_item_mesh(id) as Mesh).surface_get_material(0) as ShaderMaterial
		mat.set_shader_parameter("detail_only", true)
		mat.set_shader_parameter("detail_color", old.albedo_color if old != null else Color(0.5, 0.45, 0.4))
		mat.set_shader_parameter("detail_mean", _mean_luma(img, TerrainTiles.TILES[id]["side"]))
		mat.set_shader_parameter("tint", Color.WHITE)
	stage.terrain.mesh_library = kit
	var wash: ShaderMaterial = paint._wash
	var grass: Rect2i = TerrainTiles.TILES[0]["top"]
	var road: Rect2i = TerrainTiles.TILES[2]["top"]
	wash.set_shader_parameter("detail_on", true)
	wash.set_shader_parameter("detail_atlas", sheet)
	wash.set_shader_parameter("detail_grass_rect", Vector4i(grass.position.x, grass.position.y, grass.size.x, grass.size.y))
	wash.set_shader_parameter("detail_road_rect", Vector4i(road.position.x, road.position.y, road.size.x, road.size.y))
	wash.set_shader_parameter("detail_grass_mean", _mean_luma(img, grass))
	wash.set_shader_parameter("detail_road_mean", _mean_luma(img, road))


## The tiles picked in the "Tile picker" tool over the pack's defaults: auto-tiled ground and road, and the cliff sides.
## A surface not picked keeps the plain pattern. `TILE_PICKS` reads another file (tests).
func _apply_picks(paint: Node, road_cells: Array) -> void:
	var path := OS.get_environment("TILE_PICKS")
	var cfg := ConfigFile.new()
	if cfg.load(TilePicker.CFG if path.is_empty() else path) != OK:
		return
	var wash: ShaderMaterial = paint._wash
	var tone: Color = wash.get_shader_parameter("ground_color")
	var ground := "grass" if tone.is_equal_approx(GroundPaint.WASH_GRASS) else ("stone" if tone.is_equal_approx(GroundPaint.WASH_STONE) else "dry")
	var tiles: Array = []
	var extras: Array = []
	tiles.resize(26)
	tiles.fill(Vector2i.ZERO)
	extras.resize(16)
	extras.fill(Vector2i.ZERO)
	var counts := Vector2i.ZERO
	var means := Vector2(0.5, 0.5)
	for set_index in 2:
		var id: String = [ground, "road"][set_index]
		var picked: Array = cfg.get_value(id, "tiles", [])
		var sheet := _picked_sheet(cfg, id)
		if picked.size() != 13 or sheet == null:
			continue
		var extra: Array = cfg.get_value(id, "extra", [])
		extra = extra.slice(0, 8)
		for i in 13:
			tiles[set_index * 13 + i] = picked[i]
		for i in extra.size():
			extras[set_index * 8 + i] = extra[i]
		counts[set_index] = extra.size()
		means[set_index] = _mean_luma(sheet.get_image(), Rect2i(picked[0], Vector2i.ONE))
		wash.set_shader_parameter("auto_%s_atlas" % ["ground", "road"][set_index], sheet)
		wash.set_shader_parameter("auto_%s_on" % ["ground", "road"][set_index], true)
	wash.set_shader_parameter("auto_tiles", tiles)
	wash.set_shader_parameter("auto_extra", extras)
	wash.set_shader_parameter("auto_extra_count", counts)
	wash.set_shader_parameter("auto_mean", means)
	wash.set_shader_parameter("auto_mask", ImageTexture.create_from_image(ground_mask(grid, road_cells)))
	var lib: MeshLibrary = stage.terrain.mesh_library
	for item in lib.get_item_list():
		var mat := (lib.get_item_mesh(item) as Mesh).surface_get_material(0) as ShaderMaterial
		if mat == null:
			continue
		var stone := (mat.get_shader_parameter("detail_color") as Color).is_equal_approx(GroundPaint.WASH_SIDE_STONE)
		var id := "stone_side" if stone else "earth_side"
		var rect: Rect2i = cfg.get_value(id, "rect", Rect2i())
		var sheet := _picked_sheet(cfg, id)
		if rect.size == Vector2i.ZERO or sheet == null:
			continue
		mat.set_shader_parameter("side_atlas", sheet)
		mat.set_shader_parameter("side_rect", Vector4i(rect.position.x, rect.position.y, rect.size.x, rect.size.y))
		mat.set_shader_parameter("side_mean", _mean_luma(sheet.get_image(), rect))
		mat.set_shader_parameter("side_own_atlas", true)


func _picked_sheet(cfg: ConfigFile, id: String) -> Texture2D:
	var path := String(cfg.get_value(id, "sheet", ""))
	if path.is_empty():
		return null
	if not ResourceLoader.exists(path):
		push_error("model preview: the picked sheet is gone: %s; pick %s again" % [path, id])
		return null
	return load(path) as Texture2D


## One byte per map cell: which of the eight neighbours is the same surface (on the map, not a wall, road beside road or
## ground beside ground, the same height).
static func ground_mask(map_grid: Grid, road_cells: Array) -> Image:
	var size := Vector2i.ONE
	for c: Vector2i in map_grid.heights:
		size = size.max(c + Vector2i.ONE)
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_R8)
	var around: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0),
		Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)]
	for c: Vector2i in map_grid.heights:
		if c.x < 0 or c.y < 0:
			continue
		var bits := 0
		for i in around.size():
			var n := c + around[i]
			if map_grid.heights.has(n) and not map_grid.walls.has(n) and road_cells.has(n) == road_cells.has(c) and map_grid.height_at(n) == map_grid.height_at(c):
				bits |= 1 << i
		img.set_pixel(c.x, c.y, Color8(bits, 0, 0))
	return img


## Green copies of every prop's drawn meshes in the stage's unit mask, so the ink pass can tell props from terrain (units
## are already marked, by their red copy). The watercolor pass reads only the mask's red, so green changes nothing there.
var _green: StandardMaterial3D

func _mark_props() -> void:
	if _green == null:
		_green = StandardMaterial3D.new()
		_green.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_green.albedo_color = Color.GREEN
		_green.cull_mode = BaseMaterial3D.CULL_DISABLED
	for prop in stage.find_children("*", "Node3D", true, false):
		if not (prop.get("_model_root") is Node3D):
			continue
		for mi: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null or mi.layers == Stage3D.MASK_LAYER_BIT or mi.has_meta(&"marked") or not mi.is_visible_in_tree():
				continue
			mi.set_meta(&"marked", true)
			var copy := MeshInstance3D.new()
			copy.mesh = mi.mesh
			copy.material_override = _green
			copy.layers = Stage3D.MASK_LAYER_BIT
			copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.add_child(copy)


## A labelled slider; `text` makes the label from the value, `store` keeps it.
func _slider(box: Control, value: int, lo: int, hi: int, step: int, text: Callable, store: Callable) -> void:
	var label := _plain("")
	box.add_child(label)
	var slider := HSlider.new()
	slider.min_value = lo
	slider.max_value = hi
	slider.step = step
	slider.value = value
	slider.focus_mode = Control.FOCUS_NONE   # keep arrow keys for turning the model
	label.text = text.call(value)
	slider.value_changed.connect(func(v: float) -> void:
		store.call(int(v))
		label.text = text.call(int(v))
		_apply_shader_parts())
	box.add_child(slider)


## A size slider from 0 (`zero` says what that means) to SIZE_MAX screen pixels.
func _size_slider(box: Control, title: String, value: int, store: Callable, zero := "game") -> void:
	_slider(box, value, 0, SIZE_MAX, 1, func(v: int) -> String: return "%s: %s" % [title, zero if v == 0 else "%d px" % v], store)


## The checked parts on, the others off, on the stage drawn now (each scene builds a new one).
func _apply_shader_parts() -> void:
	if stage == null or stage._ps1_mat == null:
		return
	stage._rig.rotation_degrees.x = -camera_tilt
	stage._snap_camera()
	var mat: ShaderMaterial = stage._ps1_mat
	var dither := not shader_off.has("dither")
	mat.set_shader_parameter("palette_on", not shader_off.has("palette"))
	mat.set_shader_parameter("paper_on", not shader_off.has("paper"))
	mat.set_shader_parameter("checker_width", 0.035 if dither else 0.0)
	mat.set_shader_parameter("hatch_width", 0.07 if dither else 0.0)
	mat.set_shader_parameter("figure_band", 0.30 if dither else 0.0)
	var rows := get_viewport().get_visible_rect().size.y * get_viewport().get_final_transform().get_scale().y
	var height := Stage3D.PS1_HEIGHT if pixel_size == 0 else rows / pixel_size
	if shader_off.has("pixels"):
		height = 100000.0   # a huge height makes one chunky pixel one screen pixel
	mat.set_shader_parameter("virtual_height", height)
	var ground := stage.get_node_or_null("GroundPaint")
	if ground != null and ground._wash != null:
		# The ground draws its own checkers: shadows, the dither round prop bases, and road / grass bleeding into each other.
		var wash: ShaderMaterial = ground._wash
		wash.set_shader_parameter("shadow_checker", 0.2 if dither else 0.0)
		wash.set_shader_parameter("prop_dither_strength", 0.7 if dither else 0.0)
		wash.set_shader_parameter("bleed_width", 0.2 if dither else 0.0)
	var ink := stage.camera.get_node_or_null("GbcInk") as MeshInstance3D
	if ink != null:
		ink.visible = not shader_off.has("ink")
		(ink.material_override as ShaderMaterial).set_shader_parameter("virtual_height", height)
		var mat_ink := ink.material_override as ShaderMaterial
		var by_kind := stage._mask_vp != null
		if by_kind:
			_mark_props()
			mat_ink.set_shader_parameter("unit_mask", stage._mask_vp.get_texture())
			mat_ink.set_shader_parameter("tile_px", float(line_tiles))
			mat_ink.set_shader_parameter("prop_px", float(line_props))
			mat_ink.set_shader_parameter("unit_px", float(line_units))
		mat_ink.set_shader_parameter("by_kind", by_kind)
		# Tile effects carry no outline (owner): in their room, nothing above the flat ground takes the ground's lines.
		mat_ink.set_shader_parameter("effect_floor", Stage3D.cell_to_world(Vector2i.ZERO, 0).y + 0.04 if not _effect_tags.is_empty() else 1000000.0)


## Mean linear luminance of a rect of 16 px tiles: the shaders scale each texel by its luminance over this, so the
## painted colour stays the average and the tile adds only its light and dark.
static func _mean_luma(img: Image, r: Rect2i) -> float:
	var sum := 0.0
	var n := 0
	for y in range(r.position.y * 16, r.end.y * 16):
		for x in range(r.position.x * 16, r.end.x * 16):
			var c := img.get_pixel(x, y).srgb_to_linear()
			sum += c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722
			n += 1
	return maxf(sum / maxi(n, 1), 0.001)


## The walkable tile nearest the middle with room round it for the walk's square, whichever way the model faces;
## failing that, the walkable tile nearest the middle.
func _pick_home(size: Vector2i) -> Vector2i:
	var mid := size / 2
	var best := mid
	var best_d := 1 << 30
	var roomy := false
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if not grid.is_walkable(c):
				continue
			var free := true
			for dy in range(-WALK_SIDE, WALK_SIDE + 1):
				for dx in range(-WALK_SIDE, WALK_SIDE + 1):
					if not grid.is_walkable(c + Vector2i(dx, dy)):
						free = false
			var d := (c - mid).length_squared()
			if (free and not roomy) or (free == roomy and d < best_d):
				best = c
				best_d = d
				roomy = free
	return best


## Every glTF / glb one folder down in art/models/ (art/models/<name>/<name>.gltf).
func _find_models() -> PackedStringArray:
	var found := PackedStringArray()
	for sub in DirAccess.get_directories_at(MODELS_DIR):
		for f in DirAccess.get_files_at(MODELS_DIR.path_join(sub)):
			if f.get_extension() in ["gltf", "glb"]:
				found.append(MODELS_DIR.path_join(sub).path_join(f))
	found.sort()
	return found


# --- The panel, in the other preview scenes' look (combat_preview.gd) -------------------------------------------------

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var shell := Control.new()
	shell.set_anchors_preset(Control.PRESET_FULL_RECT)
	shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.theme = load(THEME)
	layer.add_child(shell)
	_effect_names = Control.new()   # first, so the panels draw over the tags
	_effect_names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_effect_names.theme = shell.theme
	shell.add_child(_effect_names)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = 8.0
	panel.offset_top = 8.0
	panel.offset_right = 8.0 + 300.0
	shell.add_child(panel)
	_build_tools(shell)
	var box := VBoxContainer.new()
	panel.add_child(box)
	box.add_child(_title("Unit"))
	var unit_row := HBoxContainer.new()   # 2D or 3D, then which one
	box.add_child(unit_row)
	var kind := OptionButton.new()
	kind.add_item("3D")
	kind.add_item("2D")
	kind.select(1 if units_2d else 0)
	kind.focus_mode = Control.FOCUS_NONE
	kind.item_selected.connect(func(i: int) -> void: _set_units(i == 1))
	unit_row.add_child(kind)
	picker = OptionButton.new()
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.fit_to_longest_item = false
	picker.clip_text = true
	_fill_picker()
	picker.item_selected.connect(func(i: int) -> void: _show(_entries()[i]))
	picker.focus_mode = Control.FOCUS_NONE   # keep arrow keys for turning the model
	unit_row.add_child(picker)
	box.add_child(_title("Scene"))
	scene_picker = OptionButton.new()
	scene_picker.add_item("lawn")
	for e: Dictionary in scenes:
		scene_picker.add_item(String(e["label"]))
	scene_picker.item_selected.connect(_set_scene)
	scene_picker.focus_mode = Control.FOCUS_NONE
	scene_picker.fit_to_longest_item = false
	box.add_child(scene_picker)
	var kit := CheckBox.new()
	kit.text = "Pack tiles"
	kit.focus_mode = Control.FOCUS_NONE
	kit.button_pressed = use_kit
	kit.toggled.connect(func(on: bool) -> void:
		use_kit = on
		_set_scene(scene_picker.selected))
	box.add_child(kit)
	box.add_child(_title("Shaders"))
	var parts := GridContainer.new()
	parts.columns = 1
	box.add_child(parts)
	for part: String in SHADER_PARTS:
		var check := CheckBox.new()
		check.text = SHADER_PARTS[part]
		check.focus_mode = Control.FOCUS_NONE
		check.button_pressed = not shader_off.has(part)
		check.toggled.connect(func(on: bool) -> void:
			if on:
				shader_off.erase(part)
			else:
				shader_off[part] = true
			_apply_shader_parts())
		parts.add_child(check)
	_size_slider(box, "Pixel size", pixel_size, func(v: int) -> void: pixel_size = v)
	_size_slider(box, "Tile outline", line_tiles, func(v: int) -> void: line_tiles = v, "off")
	_size_slider(box, "Prop outline", line_props, func(v: int) -> void: line_props = v, "off")
	_size_slider(box, "Unit outline", line_units, func(v: int) -> void: line_units = v, "off")
	_slider(box, grow_size, 100, 200, 5, func(v: int) -> String: return "Unit size far out: %.2fx" % (v / 100.0),
		func(v: int) -> void: grow_size = v)
	box.add_child(_title("Motion"))
	var moves := GridContainer.new()
	moves.columns = 2
	box.add_child(moves)
	for row: Array in [["Walk", walk], ["Melee", melee], ["Shoot", shoot], ["Cast", cast], ["Hit", hit], ["Idle", idle]]:
		var b := Button.new()
		b.text = String(row[0])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(row[1])
		moves.add_child(b)
	var keys := _plain("[ / ]: model\n, / .: scene\n1-6: motion\nLeft / Right: turn\nQ / E: camera\nW / S: tilt\nWheel: zoom")
	keys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(keys)


## The "Tools" container on the right, one tab per tool, hidden until its button is pressed so the map stays in view.
func _build_tools(shell: Control) -> void:
	var toggle := Button.new()
	toggle.text = "Tools"
	toggle.toggle_mode = true
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	toggle.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	toggle.offset_left = -108.0
	toggle.offset_right = -8.0
	toggle.offset_top = 8.0
	shell.add_child(toggle)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.55
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_right = -8.0
	panel.offset_top = 44.0
	panel.offset_bottom = -8.0
	panel.visible = false
	shell.add_child(panel)
	var tabs := TabContainer.new()
	tabs.name = "Tools"
	tabs.get_tab_bar().focus_mode = Control.FOCUS_NONE
	_style_tabs(tabs, shell.theme)
	panel.add_child(tabs)
	var tile_picker := TilePicker.new()
	tile_picker.name = "Tile picker"   # the tab's title
	tile_picker.saved.connect(func() -> void: _set_scene.call_deferred(scene_picker.selected))
	tabs.add_child(tile_picker)
	toggle.toggled.connect(func(on: bool) -> void: panel.visible = on)


## The theme has no tab look, so the tabs wear its buttons': the open tab dark like a pressed button, the others paper.
func _style_tabs(tabs: TabContainer, theme: Theme) -> void:
	for pair: Array in [["tab_selected", "pressed"], ["tab_unselected", "normal"], ["tab_hovered", "hover"]]:
		tabs.add_theme_stylebox_override(pair[0], theme.get_stylebox(pair[1], "Button"))
	for pair: Array in [["font_selected_color", "font_pressed_color"], ["font_unselected_color", "font_color"], ["font_hovered_color", "font_hover_color"]]:
		tabs.add_theme_color_override(pair[0], theme.get_color(pair[1], "Button"))
	tabs.add_theme_stylebox_override("tab_focus", StyleBoxEmpty.new())
	tabs.add_theme_stylebox_override("tabbar_background", StyleBoxEmpty.new())
	tabs.add_theme_constant_override("side_margin", 0)   # flush with the content's left edge
	var gap := StyleBoxEmpty.new()
	gap.content_margin_top = 10.0
	tabs.add_theme_stylebox_override("panel", gap)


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


# --- The model ----------------------------------------------------------------------------------------------------------

## What the Model picker lists: the glTF paths, or the sprite units' names.
func _entries() -> PackedStringArray:
	return PackedStringArray(UnitSprites.CHARACTERS.keys()) if units_2d else paths


func _fill_picker() -> void:
	picker.clear()
	for e in _entries():
		picker.add_item(e.get_file().get_basename())


func _set_units(sprites: bool) -> void:
	if sprites == units_2d:
		return
	var other := _last_pick
	_last_pick = picker.selected
	units_2d = sprites
	_fill_picker()
	_select(other)


func _select(i: int) -> void:
	i = posmod(i, _entries().size())
	picker.select(i)
	_show(_entries()[i])


func _show(path: String) -> void:
	_stop()
	if unit != null:
		stage.remove_unit(unit)   # its sprite goes with `model` below
		unit = null
	if model != null:
		model.queue_free()
		model = null
	# A figurine's body is wider than a sprite and needs a wider blob; a sprite keeps the battle's.
	var blob_scale := 1.0 if units_2d else BLOB_SCALE
	(figure.get_node("Blob") as Node3D).scale = Vector3(blob_scale, 1.0, blob_scale)
	if units_2d:
		_show_sprite(path)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("model preview: cannot load " + path)
		return
	model = packed.instantiate() as Node3D
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		# Lit by the unit light (from the camera, so no angle leaves it dark) and the scene's sun (so it sits in the scene's light).
		mi.layers = Stage3D.SPRITE_LAYER_BIT | Stage3D.MAIN_LAYER_BIT
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # owner: lit by the sun, but only the blob for a shadow
		for s in mi.mesh.get_surface_count():
			var m := mi.get_active_material(s) as BaseMaterial3D
			if m != null:
				m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST   # crisp texels, as the art workflow asks
				m.albedo_color = Color(LIGHT_GAIN, LIGHT_GAIN, LIGHT_GAIN)
				m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP   # light wraps round, so the side away from the sun darkens only a little
		_add_mask_copy(mi)
	figure.add_child(model)
	_rest()


## A battle unit made by the stage (its sheet, frames and mask copy, as in battle), then moved into `model`, so the preview's
## motions carry it as they carry a 3D model. The stage's own holder and blob stay behind, hidden.
func _show_sprite(unit_name: String) -> void:
	var data := load("res://data/units/%s.tres" % unit_name)
	if data == null:
		push_error("model preview: no unit data for " + unit_name)
		return
	_sheet_name = ""
	unit = Unit.new(data, Unit.Side.PLAYER, home_cell)
	unit.height = grid.height_at(home_cell)
	stage.add_unit(unit)
	var holder: Node3D = stage._holders[unit]
	holder.visible = false
	model = Node3D.new()
	figure.add_child(model)
	var sprite := stage.sprite_of(unit)
	var parts: Array = [sprite]
	var textures: Array = []
	if sprite.region_enabled:   # a unit with a sheet (the others are a plain placeholder blob)
		textures = _outlined(sprite.texture)
		sprite.texture = textures[0]
		# Only the preview sets the frame. With the stage writing its own too (the 32 px grid, on this 34 px sheet), a wrong
		# slice of the sheet showed for one drawn frame at every switch: a flicker. Without its sheet name it leaves it alone.
		_sheet_name = String(stage._file_names[unit])
		stage._file_names[unit] = ""
		_rim = sprite.duplicate(0) as Sprite3D   # same size, billboard and layer
		for child in _rim.get_children():
			_rim.remove_child(child)
			child.free()
		_rim.texture = textures[1]
		_rim.shaded = false
		parts.append(_rim)
	if stage._proxies.has(unit):
		if sprite.region_enabled:
			(stage._proxies[unit] as Sprite3D).texture = stage._silhouette(textures[2])
		parts.append(stage._proxies[unit])
	for part: Node3D in parts:
		if part.get_parent() != null:
			part.get_parent().remove_child(part)
		model.add_child(part)
	_rest()


const OUTLINED_FRAME := UnitSprites.FRAME + 2   # a frame with room for the outline on every side
var _outlined_sheets := {}   # the game's sheet -> [the art in 34 px frames, the outline alone, both (for the mask)]
var _rim: Sprite3D           # the outline of the sprite on show, drawn beside it
const EFFECTS_ROOM := "effects"
## Every ground effect stage_3d.gd draws (SURFACE_LOOK), in rows of EFFECT_COLUMNS, each a 2x2 patch a tile apart.
const EFFECTS: Array[StringName] = [&"water", &"fire", &"oil", &"ice", &"smoke", &"brambles",
	&"rubble", &"crystal", &"grove", &"light", &"stone", &"raised",
	&"tremor", &"fault", &"worked", &"knock", &"tunnel", &"shove"]
const EFFECT_COLUMNS := 6
const EFFECTS_ROOM_DIST := 32.0
var _effect_names: Control                # the name tags, on the UI so the low-res pass leaves them readable
var _effect_tags: Array[Dictionary] = []  # {label, at: the world point it hangs over}
var _sheet_name := ""        # the unit whose sheet frames the preview picks; "" = no sheet


## A white line one art pixel wide round every figure, as thick as its own line art (owner, 2026-11-26). It is a picture of
## its own, drawn unlit by a second sprite, so it stays full white while the art takes the light. The two share no pixel.
func _outlined(sheet: Texture2D) -> Array:
	if _outlined_sheets.has(sheet):
		return _outlined_sheets[sheet]
	var src := sheet.get_image()
	if src.is_compressed():
		src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	var parts := outline_sheet(src)
	var both: Image = parts[1].duplicate()
	both.blend_rect(parts[0], Rect2i(Vector2i.ZERO, both.get_size()), Vector2i.ZERO)
	var textures := [ImageTexture.create_from_image(parts[0]), ImageTexture.create_from_image(parts[1]), ImageTexture.create_from_image(both)]
	_outlined_sheets[sheet] = textures
	return textures


## [art, outline]: each 32 px frame of `src` in a 34 px one, and apart from it every clear pixel beside a drawn one (not
## diagonally) in white.
static func outline_sheet(src: Image) -> Array[Image]:
	var f := UnitSprites.FRAME
	var count := src.get_size() / f
	var art := Image.create_empty(count.x * OUTLINED_FRAME, count.y * OUTLINED_FRAME, false, Image.FORMAT_RGBA8)
	var rim := Image.create_empty(art.get_width(), art.get_height(), false, Image.FORMAT_RGBA8)
	for fy in count.y:
		for fx in count.x:
			var frame := src.get_region(Rect2i(fx * f, fy * f, f, f))   # on its own: a neighbour frame must not outline into this one
			var at := Vector2i(fx, fy) * OUTLINED_FRAME + Vector2i.ONE
			art.blit_rect(frame, Rect2i(0, 0, f, f), at)
			for y in range(-1, f + 1):
				for x in range(-1, f + 1):
					if _drawn(frame, x, y):
						continue
					if _drawn(frame, x - 1, y) or _drawn(frame, x + 1, y) or _drawn(frame, x, y - 1) or _drawn(frame, x, y + 1):
						rim.set_pixel(at.x + x, at.y + y, Color.WHITE)
	return [art, rim]


static func _drawn(frame: Image, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < frame.get_width() and y < frame.get_height() and frame.get_pixel(x, y).a > 0.5


## Which of the sheet's four rows shows a unit heading `facing` to a camera looking along `cam_forward` (both world x/z). The
## battle only shows front and back (unit_sprites.gd row_for); the camera here is square to the grid, so all four match.
static func row_of(facing: Vector2, cam_forward: Vector2) -> int:
	var right := Vector2(-cam_forward.y, cam_forward.x)   # screen right
	var degrees := rad_to_deg(atan2(facing.dot(right), facing.dot(-cam_forward)))   # 0 = toward the camera, 90 = screen right
	return [UnitSprites.Row.FRONT, UnitSprites.Row.RIGHT, UnitSprites.Row.BACK, UnitSprites.Row.LEFT][posmod(roundi(degrees / 90.0), 4)]


## Picked each frame, in place of the stage's choice: the row above and the walk frame, on the outlined sheet's 34 px grid.
func _frame_outlined_sprite() -> void:
	if unit == null or stage == null or _sheet_name.is_empty() or not stage._facing.has(unit):
		return
	var sprite := stage.sprite_of(unit)
	_lean([sprite, _rim, stage._proxies.get(unit)])
	var cam := stage.camera.global_transform.basis
	var row := row_of(stage._facing[unit], Vector2(-cam.z.x, -cam.z.z).normalized())
	var picked := UnitSprites.frame_rect(_sheet_name, row, stage._step_frame[unit])
	var region := Rect2(picked.position / UnitSprites.FRAME * OUTLINED_FRAME, Vector2.ONE * OUTLINED_FRAME)
	for part: Sprite3D in [sprite, _rim, stage._proxies.get(unit)]:
		if is_instance_valid(part):
			part.region_rect = region


## How far a sprite leans back, in degrees, for a camera `tilt`: upright at the lowest view, only a slight lean at the usual
## one so the shadow shows, and facing the camera at the full tilt, as a top-down view. It is the tilt times the way from the
## lowest tilt to the highest.
static func lean_of(tilt: float) -> float:
	return tilt * clampf(inverse_lerp(TILT_MIN, TILT_MAX, tilt), 0.0, 1.0)


## How far forward, toward the camera, a sprite's picture (not its shadow, owner) is drawn from the tile's middle, in tiles: none at the lowest
## view, up to SLIDE_MAX (just inside the front edge) at the full tilt, so a tall figure reaches less over the tile behind
## (owner, 2026-11-27). The picture only: the unit stands where it did.
const SLIDE_MAX := 0.45
static func slide_of(tilt: float) -> float:
	return SLIDE_MAX * clampf(inverse_lerp(TILT_MIN, TILT_MAX, tilt), 0.0, 1.0)


## The sprite, its outline and its mask turned to the camera's side, leaned by lean_of about the feet and slid by slide_of.
func _lean(parts: Array) -> void:
	var lean := deg_to_rad(lean_of(camera_tilt))
	var yaw := deg_to_rad(stage.yaw_degrees) - figure.rotation.y   # local to the figure, which turns with the unit's facing
	# Toward the camera, in the figure's space, which the zoom also scales.
	var slide := Vector3(sin(yaw), 0.0, cos(yaw)) * (slide_of(camera_tilt) / figure.scale.x)
	for part: Sprite3D in parts:
		if is_instance_valid(part):
			part.billboard = BaseMaterial3D.BILLBOARD_DISABLED
			# Just over the blob shadow: from the ground itself, the leaning art's lowest rows lay under it and showed through.
			part.position = slide + Vector3(0.0, Stage3D.BLOB_LIFT + 0.01, 0.0)
			part.offset = Vector2(0.0, UnitSprites.FRAME * 0.5)
			part.rotation = Vector3(-lean, yaw, 0.0)


## Which way the sprite looks and which walk frame it shows (stage_3d.gd picks the sheet's front or back from the camera).
func _sprite_pose(dir: Vector3, frame := UnitSprites.IDLE_FRAME) -> void:
	if unit == null:
		return
	stage._facing[unit] = Vector2(dir.x, dir.z).normalized()
	stage._step_frame[unit] = frame
	_frame_outlined_sprite()


## The watercolor pass (gbc_watercolor.gdshader) repaints everything not in the stage's unit mask, so a model without a copy
## there is washed like ground: pale parts turn to paper, red to roof. A unit's sprite gets a white copy (stage_3d.gd
## _add_mask_proxy) and stays sharp; this copy is red, which the pass reads as a figurine: the wash's pixels, steps and
## crosshatch on the model's own colours. It rides inside the mesh, so it follows every motion.
func _add_mask_copy(mi: MeshInstance3D) -> void:
	var copy := MeshInstance3D.new()
	copy.mesh = mi.mesh
	copy.material_override = _mask_red()
	copy.layers = Stage3D.MASK_LAYER_BIT
	copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_child(copy)


var _red: StandardMaterial3D

func _mask_red() -> StandardMaterial3D:
	if _red == null:
		_red = StandardMaterial3D.new()
		_red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_red.albedo_color = Color.RED
	return _red


func _unhandled_input(event: InputEvent) -> void:
	# Repeats too, so holding a key glides the tilt.
	if event is InputEventKey and event.pressed and event.keycode in [KEY_W, KEY_S]:
		camera_tilt = clampi(camera_tilt + (TILT_KEY_STEP if event.keycode == KEY_W else -TILT_KEY_STEP), TILT_MIN, TILT_MAX)
		_apply_shader_parts()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT:
				_turn(1)
			KEY_RIGHT:
				_turn(-1)
			KEY_BRACKETLEFT:
				_select(picker.selected - 1)
			KEY_BRACKETRIGHT:
				_select(picker.selected + 1)
			KEY_COMMA:
				_set_scene(scene_picker.selected - 1)
			KEY_PERIOD:
				_set_scene(scene_picker.selected + 1)
			KEY_1:
				walk()
			KEY_2:
				melee()
			KEY_3:
				shoot()
			KEY_4:
				cast()
			KEY_5:
				hit()
			KEY_6:
				idle()


func _turn(by: int) -> void:
	facing = posmod(facing + by, 4)
	_rest()


# --- Motions: one at a time, each ends at rest --------------------------------------------------------------------------

func _home() -> Vector3:
	return _cell_world(home_cell)


func _cell_world(cell: Vector2i) -> Vector3:
	return Stage3D.cell_to_world(cell, grid.height_at(cell))


## The figure's forward on the lawn, in tiles, for a number of quarter turns (0 = -Z, toward the lawn's top row).
static func _forward_cell(quarters: int) -> Vector2i:
	return [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)][posmod(quarters, 4)]


func _forward() -> Vector3:
	var f := _forward_cell(facing)
	return Vector3(f.x, 0.0, f.y)


## Ends any motion and puts the figure back on its tile, upright and facing the way it was turned.
func _rest() -> void:
	_stop()
	figure.position = _home()
	figure.rotation.y = facing * PI * 0.5
	if model != null:
		model.scale = Vector3.ONE
		model.position = Vector3.ZERO
	_sprite_pose(_forward())


func _stop() -> void:
	if motion != null and motion.is_valid():
		motion.kill()
	motion = null


func _begin() -> Tween:
	_rest()
	motion = create_tween()
	return motion


## Squash or stretch from the feet: `shape` is (width, height), as the battle's sprites take it.
func _shape(v: Vector2) -> void:
	if model != null:
		model.scale = Vector3(v.x, v.y, v.x)


func _face(dir: Vector3) -> void:
	figure.rotation.y = atan2(-dir.x, -dir.z)


## One hop a tile round a square (forward, right, back, left), as stage_3d.gd hops a unit: HOP_TIME a tile, an arc
## HOP_HEIGHT high, facing the way it goes. It turns back to its facing when it is home. As in battle, the figure slides
## along the ground and only the model rises, so the blob shadow stays on the ground.
func walk() -> void:
	var t := _begin()
	var cell := home_cell
	var at := _home()
	var steps := 0
	for side in [0, -1, 2, 1]:   # forward, right, back, left
		var step := _forward_cell(facing + side)
		for i in WALK_SIDE:
			cell += step
			var from := at
			var to := _cell_world(cell)
			t.tween_callback(_face.bind(to - from))
			t.tween_callback(_sprite_pose.bind(to - from, UnitSprites.STEP_FRAMES[steps % UnitSprites.STEP_FRAMES.size()]))
			steps += 1
			t.tween_method(func(p: float) -> void:
				figure.position = from.lerp(to, p)
				model.position.y = Stage3D.HOP_HEIGHT * sin(p * PI),
				0.0, 1.0, Stage3D.HOP_TIME)
			at = to
	t.tween_callback(_rest)


## The battle's melee (_stage_melee and _recover): crouch and lean back, then stretch and lunge, then settle home.
func melee() -> void:
	var t := _begin()
	var home := _home()
	var fwd := _forward()
	t.tween_method(_shape, Vector2.ONE, CombatDirector.SQUASH_CROUCH, CombatDirector.MELEE_WINDUP) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(figure, "position", home - fwd * CombatDirector.MELEE_BACKSWING, CombatDirector.MELEE_WINDUP) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_method(_shape, CombatDirector.SQUASH_CROUCH, CombatDirector.SQUASH_STRETCH, CombatDirector.MELEE_STRIKE) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(figure, "position", home + fwd * CombatDirector.MELEE_LUNGE_MAX, CombatDirector.MELEE_STRIKE) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_method(_shape, CombatDirector.SQUASH_STRETCH, Vector2.ONE, CombatDirector.RECOVER_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(figure, "position", home, CombatDirector.RECOVER_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The battle's bow shot (_stage_arrow and _recoil): lean back, release with a stretch and a kick back, settle.
func shoot() -> void:
	var t := _begin()
	var home := _home()
	var fwd := _forward()
	t.tween_property(figure, "position", home - fwd * 0.1, CombatDirector.ARROW_WINDUP) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(figure, "position", home - fwd * 0.2, 0.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_method(_shape, Vector2.ONE, CombatDirector.SQUASH_STRETCH, 0.05) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(figure, "position", home, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.parallel().tween_method(_shape, CombatDirector.SQUASH_STRETCH, Vector2.ONE, CombatDirector.RECOVER_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The battle's spell (_cast_pose, then the release and _recover): rise through the windup, stretch on release, sink.
## No spell colour: the battle tints a flat sprite, and a 3D figurine keeps its own colours.
func cast() -> void:
	var t := _begin()
	t.tween_property(model, "position:y", 0.14, CombatDirector.SPELL_WINDUP * 0.7) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)   # the model rises, its blob stays on the ground, as in battle
	t.tween_interval(CombatDirector.SPELL_WINDUP * 0.3)
	t.tween_method(_shape, Vector2.ONE, CombatDirector.SQUASH_STRETCH, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_method(_shape, CombatDirector.SQUASH_STRETCH, Vector2.ONE, CombatDirector.RECOVER_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(model, "position:y", 0.0, CombatDirector.RECOVER_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The battle's knockback: struck from the front, it is shoved back and springs home.
func hit() -> void:
	var t := _begin()
	var home := _home()
	t.tween_property(figure, "position", home - _forward() * CombatDirector.KNOCKBACK_DIST, 0.06) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(figure, "position", home, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## One slow breath: a little taller and narrower, then back. The battle has no idle; this one is the preview's own.
func idle() -> void:
	var t := _begin()
	t.tween_method(_shape, Vector2.ONE, BREATH, BREATH_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(_shape, BREATH, Vector2.ONE, BREATH_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
