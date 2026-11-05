extends Node3D
## Renders RunState.map as the flat overworld map on the block terrain: roads are painted into the voxel terrain (step 5b: tan roads / trails,
## stairs; overworld_pathvox.gd; the decor strips only remain as a flat tint ribbon on reachable / walked roads), rooms are plain coloured square slabs with a type label above
## them (step 6c2: a stamped room, see overworld_stamp.gd, gets a thin frame instead, its prefab stands on the ground), the party is a small blue cube. No run rules here: reachable nodes come from RunMap links, state
## changes go through RunState / RunFlow.
## World coordinates are the overworld layout's: layout x -> X, layout y -> Z, height -> Y.
const MapGenerator = preload("res://scripts/run/map_generator.gd")
const BoardGenerator = preload("res://scripts/run/board/board_generator.gd")   # the dice board (overworld-board-design-v5.md)
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const BoardState = preload("res://scripts/run/board/board_state.gd")
const BoardSpaces = preload("res://scripts/run/board/board_spaces.gd")
const BoardSpaceMarkers = preload("res://scripts/run/board/board_space_markers.gd")
const TurnDirector = preload("res://scripts/run/board/turn_director.gd")
const ExploreWorldScript = preload("res://scripts/explore/explore_world.gd")
const BoardTuning = preload("res://data/run/board_tuning.gd")
const BoardAI = preload("res://scripts/run/board/board_ai.gd")
const BoardRules = preload("res://scripts/run/board/board_rules.gd")
const BoardActor = preload("res://scripts/run/board/board_actor.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudTheme: Theme = preload("res://ui/theme/tactics_theme.tres")
const MapTopBar = preload("res://scripts/run/map_top_bar.gd")
const OverworldLayoutScript = preload("res://scripts/run/overworld_layout.gd")
const OverworldTerrain = preload("res://scripts/run/overworld_terrain.gd")
const OverworldDecor = preload("res://scripts/run/overworld_decor.gd")
const OverworldStyle = preload("res://data/run/overworld_style.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")   # read-only: the battle's camera and PS1 constants
const Ps1Post = preload("res://scripts/battle/ps1_post.gd")
const ColoredLineart = preload("res://scripts/run/colored_lineart.gd")
const MapPlate = preload("res://scripts/run/map_plate.gd")
const MapPixels = preload("res://data/run/map_pixels.gd")
const MapFurniture = preload("res://scripts/run/map_furniture.gd")
const OverworldSliceScript = preload("res://scripts/run/overworld/overworld_slice.gd")
const OverworldDebugConfig = preload("res://data/run/overworld_debug_config.gd")
const OverworldSitesScript = preload("res://scripts/run/overworld_sites.gd")
const OverworldSitesDebugScript = preload("res://scripts/run/overworld/overworld_sites_debug.gd")
const OverworldFlattenScript = preload("res://scripts/run/overworld_flatten.gd")
const OverworldPathsScript = preload("res://scripts/run/overworld_paths.gd")
const OverworldPathGhostScript = preload("res://scripts/run/overworld/overworld_path_ghost.gd")
const OverworldPathDotsScript = preload("res://scripts/run/overworld/overworld_path_dots.gd")
const OverworldHeadroomScript = preload("res://scripts/run/overworld_headroom.gd")
const OverworldBridgesScript = preload("res://scripts/run/overworld_bridges.gd")
const OverworldPathsDebugScript = preload("res://scripts/run/overworld/overworld_paths_debug.gd")
const OverworldCastleDebugScript = preload("res://scripts/run/overworld/overworld_castle_debug.gd")
const OverworldCastleWallScript = preload("res://scripts/run/overworld_castle_wall.gd")
const OverworldDressingDebugScript = preload("res://scripts/run/overworld/overworld_dressing_debug.gd")   # step 7b: DEBUG_KEY of data/run/overworld_dressing.gd
const OverworldAnim = preload("res://scripts/run/overworld_anim.gd")   # step 7c: smoke emitters / builder, tunables in data/run/overworld_anim.gd
const OverworldAnimDebugScript = preload("res://scripts/run/overworld/overworld_anim_debug.gd")   # step 7c: KEY of data/run/overworld_anim.gd
const OverworldPathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
const OverworldStampScript = preload("res://scripts/run/overworld_stamp.gd")
const StampCfg = preload("res://data/run/overworld_stamp.gd")
const OverworldCastleScript = preload("res://scripts/run/overworld_castle.gd")   # castle on a layered mountain (v4 section 0)
const CastleCfg = preload("res://data/run/overworld_castle_cfg.gd")
const CampaignText = preload("res://data/run/campaign_text.gd")
const FogCfg = preload("res://data/run/overworld_fog_cfg.gd")   # fog of war + road segments (docs/archive/overworld/overworld_fog_roads.md)
const RoadSegmentsScript = preload("res://scripts/run/overworld_road_segments.gd")
const RoadMarkersScript = preload("res://scripts/run/overworld_road_markers.gd")
const FogScript = preload("res://scripts/run/overworld_fog.gd")
const OverworldCacheScript = preload("res://scripts/run/overworld/overworld_cache.gd")   # built terrain kept across map reloads
const OverworldProgressScript = preload("res://scripts/run/overworld/overworld_progress.gd")
const OverworldLoadingScript = preload("res://scripts/run/overworld/overworld_loading.gd")
## Loading screen bar: where each build stage starts (0..1 of the whole build, from seed 1 timings, 33.6 s) and its label, in build order.
const LOAD_STAGES := {
	"island": [0.0, "Shaping the island"],
	"sites": [0.086, "Choosing sites"],
	"castle": [0.122, "Raising the castle"],
	"roads": [0.339, "Routing roads"],
	"roadvox": [0.476, "Laying roads and bridges"],
	"stamp": [0.479, "Building structures"],
	"fill": [0.557, "Filling voxels"],
	"mesh": [0.61, "Meshing terrain"],
	"place": [0.955, "Placing the world"],
}
const CARD_SCENE: PackedScene = preload("res://scenes/run/encounter_card.tscn")
## Id of the start pseudo-room.
const START_ID := OverworldLayoutScript.START_ID
# Camera: the battle's (Stage3D.CAM_FOV / CAM_PITCH / CAM_START_YAW, Q/E 90 degree snaps). Fixed distance, pans only.
# The map is laid out along X, so its first view is one snap (-90) away from the battle's start yaw: layers
# run up-right on screen (start bottom-left, boss top-right). Q/E still turn it in the same steps.
const START_YAW_OFFSET := -90.0
const CAMERA_MARGIN := 5.0       # world units kept free around the framed markers
const PAN_MARGIN := 3.0          # the camera centre may leave the marker bounds by this much
const PAN_PITCH_SCALE := 0.643   # sin(40 degrees): a screen pixel up is 1/this ground units
const HOME_TIME := 0.25          # Space glides back to the framed view in this many seconds
const FOCUS_TIME := 0.4          # focus_target() (map open, F) glides to the current + reachable rooms in this many seconds
const FOCUS_MARGIN := 3.0        # world units kept free around the framed rooms (tighter than CAMERA_MARGIN)
const PAN_KEY_SPEED := 0.6       # WASD pan: ground units per second per unit of camera distance (scales with zoom)
const PAN_KEY_FAST := 2.0        # Shift held: WASD speed multiplier
## Sun like the battle's (fixed in the world, no shadows: the map is far bigger than the shadow range).
const SUN_COLOR := Color(1.0, 0.92, 0.78)
const SUN_ENERGY := 1.25
const SUN_ROTATION := Vector3(-50.0, -35.0, 0.0)
## Distance fog: this density at the whole-map view (_fit_distance), scaled by fit / camera distance so the
## haze looks the same at every zoom (exponential fog depends on density * distance).
const FOG_DENSITY := 0.0003
## Party token: a small cube whose centre rides this high (its bottom clears the slab and the road strips).
const TOKEN_SIZE := 0.5
const TOKEN_LIFT := 0.5
const TOKEN_COLOR := Color("#3a5fd0")
const TOKEN_SPEED := 12.0   # world units per second
## Room slabs: flat squares of the room's footprint, this high, with a darker side.
const SLAB_HEIGHT := 0.25
const SIDE_DARKEN := 0.35
## Top colours by RunMap.NodeType: BATTLE, ELITE, CAMPFIRE, SHOP, BOSS; and the start platform.
const TYPE_TOPS: Array[Color] = [
	Color("#a05050"), Color("#7b5ea7"), Color("#b87333"), Color("#4a8a5a"), Color("#b09a4a"), Color("#8a3a6a"), Color("#4a7fb0"), Color("#606068"),
]
const START_TOP := Color("#9aa88a")
const BATTLE_REACH_TOP := Color("#e07a7a")   # the other types blink towards base.lightened(REACH_LIGHTEN)
const REACH_LIGHTEN := 0.25
const VISITED_DARKEN := 0.2
const BLINK_SPEED := 2.2                     # radians per second: a slow blink
## Road strips (built by OverworldDecor.build); only the top colour changes with the state.
const ROAD_REACH_TOP := Color("#f5e6a8")
const ROAD_VISITED_TOP := Color("#a8a493")
## Room labels: the HUD font, no outline, a little above the slab.
const TYPE_NAMES: Array[String] = ["Battle", "Elite", "Campfire", "Shop", "Boss", "Lord", "Rival Camp", "Castle Gate"]
const LABEL_FONT_SIZE := 16
const LABEL_PIXEL_SIZE := 0.03
const LABEL_LIFT := 1.4
## Picking box: invisible, the room footprint this high.
const PICK_HEIGHT := 1.0
## The name plate hangs this many pixels under the top bar.
const PLATE_GAP := 8.0
## The region plate sits this many pixels from the left edge, shows for REGION_HOLD seconds, then fades over REGION_FADE.
const REGION_PLATE_X := 16.0
## Seed plate (top right, same row as the other plates) and compass plate (bottom left): pixels from the screen edge.
const SEED_PLATE_X := 16.0
const COMPASS_MARGIN := Vector2(16.0, 16.0)
const COMPASS_PX := 64.0        # the 16 x 16 sprite drawn at 4x
## True map north as (x, z) on the ground: layers run west to east along +X (the boss end is east), so north is -Z.
const MAP_NORTH := Vector2(0.0, -1.0)
const REGION_HOLD := 2.0
const REGION_FADE := 0.6
## _hover_id when the cursor is over no room (START_ID is -1).
const NO_HOVER := -2
## Footprint frames of stamped rooms: false = always drawn (blinking when reachable), true = only while hovered or walked to.
const FRAME_ON_HOVER_ONLY := true
## A road counts as hovered when the cursor ray passes this close to it (world units).
const ROAD_HOVER_RADIUS := 0.5
## Route cost of passing through a room that is not done yet (the walk stops there), so routes keep to rooms already done when they can.
const DETOUR_PENALTY := 1000.0
## Debug, survives scene reloads: node clicks return straight to the map instead of entering the node.
static var _skip_enabled := false
## Debug, survives scene reloads: true = fog of war hidden, every room and road shown (the revealed ids keep growing underneath).
static var _fog_off := false
## Ids walked in the current run. Reset when RunState.map is a different map.
static var _visited: Array[int] = []
static var _visited_map: RunMap = null
## Yaw the player left the camera at, survives scene reloads (battle -> map) so the view doesn't spin back to the start yaw.
static var _last_yaw := NAN
## Fog of war, survives scene reloads like _visited (the mask is rebuilt from these ids). Reset when RunState.map is a different map.
static var _fog_points := {}   # road segment point id -> true
static var _fog_nodes := {}    # node id -> true
static var _fog_from := {}     # node id -> true: its outgoing roads have unfolded
@onready var camera: Camera3D = $CameraRig/Camera
@onready var _rig: Node3D = $CameraRig
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var sun: DirectionalLight3D = $Sun
@onready var top_bar: MapTopBar = $UI/TopBar
@onready var skip_button: Button = $UI/TopBar/Row/SkipButton
var fog_button: Button = null    # stacked above skip_button, made in _ready
var map: RunMap
var layout: OverworldLayoutScript.OverworldLayout
var token: MeshInstance3D
var _points: Array[Vector3] = []
var _height_fn := Callable()
var _roads := {}        # Vector2i(from_id, to_id) -> Array[Vector2i] corridor cells, door to door
var _road_tops := {}    # Vector2i -> StandardMaterial3D (the top surface of that road's mesh)
var plate: MapPlate
var region_plate: MapPlate
var seed_plate: MapPlate
var compass_plate: MapPlate
var _terrain: OverworldTerrain.Terrain
var _paths = null           # step 5a: OverworldPaths result of the placed layout, null when no sites were placed
var _bridge_plan = null     # step 5c-1: OverworldBridges (bridge decks, rails, fords), null when no sites were placed
var _stamp = null           # step 6c2: OverworldStamp (prefab per room: stand point, height, frame), null when nothing was stamped
var _castle = null          # OverworldCastle (castle on a layered mountain), null = fortress prefab / none
var _path_plan = null       # step 5b: OverworldPathVox (voxel roads / trails / stairs, floor height per path voxel), null when no sites were placed
var _card: Control          # the encounter card, open while the token waits at a room
var _walk_start := Vector3.ZERO   # where the token stood before the current walk (TURN BACK returns here)
var _hover_id := NO_HOVER
var _frames := {}                                  # room id -> footprint frame (stamped rooms), shown only on hover / walk target
var _hover_edge := Vector2i(NO_HOVER, NO_HOVER)   # road (from_id, to_id) under the cursor when no room is
var _preview: MultiMeshInstance3D = null          # dotted preview of the hovered room / road, null when nothing is hovered
var _preview_key := ""
var _walk_route: Array[int] = []                   # full route to the room that was clicked; its preview stays up while the token walks
var _road_lines := {}                              # Vector2i(from_id, to_id) -> Array[Vector3] floor-height polyline, for road hover
var _adjacency := {}                               # room id -> Array[Vector2i(neighbour id, road length in cells)], roads walk both ways
var _walk_pts: Array[Vector3] = []                 # the walk in progress (TURN BACK retraces it)
var _walk_origin_id := START_ID                    # room the walk in progress started from
var _arrive_from := START_ID                       # room before the one the walk stops at
var _token_target := NO_HOVER
var _plate_text := ""
var _token_id := START_ID
# Camera state (see "camera" below).
var yaw_degrees := Stage3D.CAM_START_YAW + START_YAW_OFFSET:
	set(value):
		yaw_degrees = value
		if _rig != null:
			_rig.rotation_degrees.y = value
var yaw_target := Stage3D.CAM_START_YAW + START_YAW_OFFSET
var _yaw_tween: Tween
var _home_tween: Tween
var _distance := 60.0       # current camera distance from the rig
var _fit_distance := 60.0   # distance that frames every marker (Space returns here)
var _rig_home := Vector3.ZERO
var _pan_min := Vector2.ZERO
var _pan_max := Vector2.ZERO
var _panning := false
var _moved := false         # the player panned or zoomed: a resize must not undo it
var _focused := false       # the last camera command was focus_target(): a resize re-frames that, not the whole slab
## id -> {top: StandardMaterial3D, base: Color, lit: Color}; reachable rooms only get blinked in _process.
var _marks := {}
var _reachable := {}    # id -> true
var _cur_from := START_ID
var _moving := false
var _time := 0.0
var _segments = null        # overworld_road_segments.gd, null when fog and segments are both off
var _road_markers: Node = null
var _fog: Node = null
var _marker_nodes := {}     # room id -> {root, body, label}
var _revealing := false     # the reveal sequence runs: input is locked, any key skips
var _cam_off := Vector3.ZERO
var _follow_tween: Tween
var _progress = null         # overworld_progress.gd while a build thread runs, null otherwise
var _build_thread: Thread = null
func _ready() -> void:
	_overview = bool(RunState.get_meta(&"overview", false)) if RunState.has_meta(&"overview") else false
	_prebuild = _overview and RunState.has_meta(&"prebuild")
	if not RunState.active:
		# Scene launched on its own; SEED=<n> in the environment pins the run (debug).
		RunState.new_run(int(OS.get_environment("SEED")) if OS.get_environment("SEED").is_valid_int() else randi())
	if RunState.map == null:
		RunState.map = BoardGenerator.generate(RunState.rng)
	map = RunState.map
	if map != _visited_map:
		_visited.clear()
		_fog_points.clear()
		_fog_nodes.clear()
		_fog_from.clear()
		_visited_map = map
		_last_yaw = NAN   # a new run starts at the start yaw
	if not is_nan(_last_yaw):
		yaw_target = _last_yaw
		yaw_degrees = _last_yaw
	var terrain: OverworldTerrain.Terrain
	var placed = null
	var cached := _cached_build()
	if cached.is_empty() and OverworldVoxel.PARITY_VOXEL_TERRAIN:
		# A new map: build it on a thread behind the loading screen, then finish here.
		OverworldCacheScript.clear()   # another map: the old run's terrain is not needed any more
		_build_look()
		await _build_with_loading_screen()
		_finish_ready(_terrain)
		return
	if not cached.is_empty():
		# Same map as the last visit (the scene reloads after every arrival): reuse the built terrain, sites, paths, castle and chunk meshes.
		layout = cached["layout"]
		_build_look()
		terrain = cached["terrain"]
		placed = cached["placed"]
		_paths = cached["paths"]
		_path_plan = cached["path_plan"]
		_bridge_plan = cached["bridge_plan"]
		_stamp = cached["stamp"]
		_castle = cached["castle"]
		add_child(terrain)
		_terrain = terrain
		_mount_terrain_debug(terrain, terrain.get_node("VoxelSlab"), cached["vt"], placed)
		print("overworld: seed %d reused from the cache" % RunState.seed)
	else:
		# Slab terrain (no voxels, PARITY_VOXEL_TERRAIN off): quick, built here, never cached.
		OverworldCacheScript.clear()
		# The first layout only sizes and places the terrain grid (terrain first). Step 4c replaces it with the layout of the placed sites.
		layout = OverworldLayoutScript.build(map, RunState.seed)
		_build_look()
		# Terrain and decoration are always shown in full.
		terrain = OverworldTerrain.build(layout, RunState.seed)
		add_child(terrain)
		_terrain = terrain
	_finish_ready(terrain)
## Everything after the terrain: roads, camera box, decor, markers, fog, token, HUD plates, reveal.
func _finish_ready(terrain: OverworldTerrain.Terrain) -> void:
	for road in layout.roads:
		_roads[Vector2i(road["from_id"], road["to_id"])] = road["cells"]
	# The camera frames the land, walls included: the corners of the bounding box of the land cells (not of the grid).
	# Default framing, Space (fit whole slab) and the WASD / pan clamps all read _points, so they follow it.
	var land_rect := _land_bounds(terrain)
	var slab_min := Vector3(land_rect.position.x, float((terrain.get_meta("min") as Vector3).y), land_rect.position.y)
	var slab_max := Vector3(land_rect.end.x, float((terrain.get_meta("max") as Vector3).y), land_rect.end.y)
	print("camera: land bounding box x[%.1f .. %.1f] z[%.1f .. %.1f], %d x %d cells (grid %d x %d)" % [
			slab_min.x, slab_max.x, slab_min.z, slab_max.z, roundi(land_rect.size.x), roundi(land_rect.size.y), terrain.nx, terrain.nz])
	for cx in [slab_min.x, slab_max.x]:
		for cy in [slab_min.y, slab_max.y]:
			for cz in [slab_min.z, slab_max.z]:
				_add_point(Vector3(cx, cy, cz))
	_height_fn = OverworldDecor.height_fn_from_terrain(terrain)
	var decor := OverworldDecor.build(layout, _height_fn, RunState.seed)
	add_child(decor)
	# Step 7b debug: props / props hidden / exclusion map (DEBUG_KEY). Read-only.
	var dress_dbg := OverworldDressingDebugScript.new()
	dress_dbg.name = "DressingDebug"
	decor.add_child(dress_dbg)
	dress_dbg.setup(decor)
	_collect_roads(decor)
	var cur = RunState.current_node
	var from_id: int = START_ID if cur == null else int(cur)
	_cur_from = from_id
	var options: Array = map.layers[0] if cur == null else map.nodes[int(cur)].next_ids
	for id in options:
		# Only a node whose road exists can be chosen.
		if _has_road(from_id, id):
			_reachable[id] = true
	if _path_plan != null:
		_install_ribbons(decor)
		_road_tops.clear()
		_collect_roads(decor)
	# Mist: drifting clouds far from the reachable rooms (see map_furniture.gd). Step 7c: they float above the stamped prefabs.
	var stamp_plan = terrain.get_meta("stamp_plan") if terrain.has_meta("stamp_plan") else null
	var furniture := MapFurniture.new()
	furniture.name = "MapFurniture"
	add_child(furniture)
	# Mist clouds removed (white blobs at the edge / on the plain). map_furniture.gd untouched; call build_mist again to bring them back.
	# Step 7c: smoke from chimneys and campfires / braziers (one draw call). Under MapFurniture, so the props toggle hides it with the mist.
	var smoke := OverworldAnim.build_smoke(OverworldAnim.stamp_emitters(stamp_plan), RunState.seed)
	furniture.add_child(smoke)
	var anim_dbg := OverworldAnimDebugScript.new()
	anim_dbg.name = "AnimDebug"
	add_child(anim_dbg)
	anim_dbg.setup(terrain.get_node_or_null("VoxelSlab"), smoke)
	for n in map.nodes:
		_build_marker(n.id, n.type)
	_build_marker(START_ID, -1)
	if _is_board():
		_setup_board()
	else:
		_setup_fog(cur, from_id)
		_build_token(cur)
	_refresh_states()
	_fit_camera(true)
	get_viewport().size_changed.connect(_fit_camera)
	top_bar.add_theme_stylebox_override("panel", HudStyle.frame())
	top_bar.resized.connect(_fit_camera)   # the bar is tall now and only gets its size after layout
	plate = MapPlate.new()
	top_bar.get_parent().add_child(plate)
	region_plate = MapPlate.new()
	region_plate.pin_left(REGION_PLATE_X)
	top_bar.get_parent().add_child(region_plate)
	seed_plate = MapPlate.new()
	seed_plate.pin_corner(Control.PRESET_TOP_RIGHT, Vector2(SEED_PLATE_X, 0.0))
	top_bar.get_parent().add_child(seed_plate)
	seed_plate.set_text("SEED %d" % RunState.seed)
	# Compass plate removed (owner). _compass_degrees() stays for a later dial.
	top_bar.resized.connect(_place_plate)
	_place_plate()
	top_bar.refresh()
	skip_button.pressed.connect(_on_skip_pressed)
	_update_skip_text()
	_add_fog_button()
	if _is_board() and _prebuild:
		_finish_prebuild()
		return
	if _is_board() and _overview:
		skip_button.visible = false
		if fog_button != null:
			fog_button.visible = false
		if RunState.has_meta(&"travel_to"):
			_walk_to_next_room(int(RunState.get_meta(&"travel_to")))
			return
		var hint := Label.new()
		hint.text = "OVERVIEW  -  tick %d  -  M or Esc: back" % RunState.board.round
		hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		hint.offset_top = -48
		hint.offset_left = -300
		hint.offset_right = 300
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		$UI.add_child(hint)
		focus_token(false)
		if OS.get_environment("EXPLORE_OVERVIEW_TEST") != "":
			# Debug: report what the overview shows, then quit.
			var shown := 0
			for id: int in _marker_nodes:
				if (_marker_nodes[id]["root"] as Node3D).visible:
					shown += 1
			print("overview: %d rooms shown, %d spaces revealed, token at space %d, tick %d" % [shown, RunState.board.revealed_spaces.size(), RunState.board.space, RunState.board.round])
			get_tree().quit()
		return
	if _is_board():
		_add_board_strip()
		focus_token(false)
		_director.resume()
		return
	focus_target(false)   # map open (the scene reloads after every arrival): start already framed, no glide from the whole slab
	_start_reveal(from_id)
func _process(delta: float) -> void:
	_time += delta
	_key_pan(delta)
	_update_fog_density()
	# Reachable rooms blink slowly between their normal and their lighter top.
	var k := 0.5 + 0.5 * sin(_time * BLINK_SPEED)
	for id in _reachable:
		var m: Dictionary = _marks[id]
		(m["top"] as StandardMaterial3D).albedo_color = (m["base"] as Color).lerp(m["lit"], k)
	_poll_hover()
	for fid: int in _frames:
		(_frames[fid] as Node3D).visible = fid == _hover_id or (_moving and fid == _token_target)
	if not _is_board():
		_update_preview()
	_update_plate()
	if compass_plate != null:
		compass_plate.set_dial_angle(_compass_degrees())
# --- world helpers -----------------------------------------------------------------------
func _ground(p: Vector2) -> float:
	return maxf(float(_height_fn.call(p)), 0.0) if _height_fn.is_valid() else 0.0
## Centre of a room's slab at ground level (the footprint centre is half-way between cells for even sides).
func _room_center(id: int) -> Vector3:
	var p: Vector2 = layout.node_pos[id]
	return Vector3(p.x, _ground(p), p.y)
## Step 6c2: where the token stands at a room: just outside the entrance of its prefab, the room centre when it has none.
func _stand_center(id: int) -> Vector3:
	if _stamp != null and _stamp.has_entry(id):
		return _stamp.stand_point(id)
	return _room_center(id)
## Step 6c2: height of the marker's top above the room's ground: the slab, or the tallest voxel of its prefab (the label hangs above it).
func _marker_top(id: int) -> float:
	if _stamp != null and _stamp.has_entry(id):
		return maxf(StampCfg.FRAME_HEIGHT, _stamp.height_world(id))
	return SLAB_HEIGHT
## Outer edge, in world x / z, of the bounding box of the land cells' blocks (Rect2: position = min corner, size in cells).
## Falls back to the whole grid when the terrain has no land.
static func _land_bounds(t: OverworldTerrain.Terrain) -> Rect2:
	var lo := Vector2i(t.nx, t.nz)
	var hi := Vector2i(-1, -1)
	for iz in t.nz:
		for ix in t.nx:
			if t.land[iz * t.nx + ix] == 1:
				lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
				hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
	if hi.x < 0:
		return Rect2(float(t.x0) - 0.5, float(t.z0) - 0.5, float(t.nx), float(t.nz))
	return Rect2(Vector2(t.x0 + lo.x, t.z0 + lo.y) - Vector2(0.5, 0.5), Vector2(hi - lo + Vector2i.ONE))
## Steps 4a - 5a. Scores and picks the sites on the finished terrain, routes the RunMap edges between the site footprints, then flattens
## footprints + aprons in the terrain arrays (OverworldFlatten) and swaps `layout` for the layout of the sites (rooms = footprints, node_pos,
## roads, doors, door_candidates, traits), so picking and tokens read the placed nodes. Returns the sites, or null when nothing was placed
## (slab terrain without exact heights, a node without a site, an edge without a road): then the old layout and terrain stay as they were.
func _place_sites(terrain: OverworldTerrain.Terrain) -> Variant:
	var total := terrain.nx * terrain.nz
	if terrain.heights_vox.size() != total:
		return null
	var t0 := Time.get_ticks_usec()
	var ledges := OverworldVoxelTerrain.ledge_cells(terrain)
	var nx := terrain.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * nx + ix] == 1
	# Section 0b: the castle elites get no site here; the castle puts them on its wards (the ones it cannot host are picked late).
	var castle_on := CastleCfg.ENABLED and StampCfg.ENABLED
	_report("sites")
	var defer: Array = OverworldCastleScript.castle_elite_ids(map) if castle_on else []
	var sites = OverworldSitesScript.build(terrain, map, RunState.seed, ledge_fn, defer)
	if not sites.failed.is_empty() or sites.sites.size() + defer.size() != map.nodes.size() + 1:
		push_warning("run_map_view: %d node(s) found no site, old room layout kept" % sites.failed.size())
		return null
	if not sites.crossings.is_empty():
		push_warning("run_map_view: %d edge crossing(s) left after the re-picks" % sites.crossings.size())
	var flat = OverworldFlattenScript.apply(terrain, sites, RunState.seed)
	# Castle: the boss mountain is raised and terraced before the paths route over it (terrain outside its zone untouched). null = fortress prefab.
	var castle = null
	_report("castle")
	if castle_on:
		castle = OverworldCastleScript.shape(terrain, sites, RunState.seed, -1.0, OverworldCastleScript.plan_elites(map, sites))
		if not castle.ok:
			push_warning("castle: %s, fortress prefab kept" % castle.why)
			castle = null
		else:
			castle.place_sites(sites)
	_castle = castle
	if not sites.deferred.is_empty():
		var late: Array = sites.deferred.keys()
		sites.pick_late(late)
		OverworldCastleScript.level_late_sites(terrain, sites, late)
	if sites.sites.size() != map.nodes.size() + 1:
		push_warning("run_map_view: %d castle elite(s) found no site, old room layout kept" % (map.nodes.size() + 1 - sites.sites.size()))
		return null
	# C9 v4.1: the outer wall is planned before the paths (they may cross it only at their own Layer 1 elite's opening).
	if castle != null and OverworldDebugConfig.CASTLE_OUTER_WALL:
		castle.wall = OverworldCastleWallScript.plan(castle, sites)
		if castle.wall.ok:
			castle.wall.write_meta(terrain)
		else:
			push_warning("castle: outer wall: %s" % castle.wall.why)
	var rooms := {}
	for id in sites.sites:
		rooms[id] = (sites.sites[id] as Object).rect
	var placed := OverworldLayoutScript.build_from_rooms(map, rooms)
	if not placed.failed.is_empty():
		# Dice board: ~100 edges between ~85 sites on the old land, the old corridor router gives up on some; the terrain A* below routes
		# them (only its failures matter). Falling back would swap in the sizing layout, whose room ids are not the board's.
		if _is_board():
			push_warning("run_map_view: %d edge(s) found no corridor between the sites, left to the A* paths: %s" % [placed.failed.size(), str(placed.failed)])
		else:
			push_warning("run_map_view: %d edge(s) found no road between the sites, old room layout kept" % placed.failed.size())
			return null
	for id in flat.recs:
		placed.traits[id] = flat.traits(id)
	# Step 5a: terrain-aware A* replaces the old corridor roads (same road structure + class / kinds / rises). Edges A* cannot route keep
	# the old corridor. Nothing is drawn differently yet: decor and tokens read the new cells.
	_report("roads")
	var routed = OverworldPathsScript.route(terrain, map, placed, RunState.seed)
	routed.apply_to(placed)
	_paths = routed
	# Step 5b: roads, trails and stairs as voxel columns (the voxel terrain reads the plan from the terrain meta), floor heights for the tokens.
	_report("roadvox")
	var vox = OverworldPathVoxScript.build(terrain, routed, placed)
	terrain.set_meta("path_plan", vox)
	_path_plan = vox
	# Step 5c-1: bridges (road) and fords (trail) over the water cells of the routed paths; writes the deck floor into the path profiles.
	var bplan = OverworldBridgesScript.build(terrain, routed, vox)
	terrain.set_meta("bridge_plan", bplan)
	_bridge_plan = bplan
	# Step 6c2: prefabs on the sites (voxel plan read from the terrain meta by the voxel terrain), stand points / heights for the markers.
	if StampCfg.ENABLED:
		_report("stamp")
		var stamp = OverworldStampScript.build(terrain, sites, routed, vox, RunState.seed, {}, castle)
		terrain.set_meta("stamp_plan", stamp)
		_stamp = stamp
		for line in stamp.explain_all():
			print("[stamp] ", line)
		for line in stamp.check(terrain):
			push_warning("stamp: " + line)
		print("stamp: %.1f ms, hash %s" % [stamp.build_ms, stamp.content_hash().substr(0, 12)])
		if castle != null:
			for line in castle.explain_all():
				print("[castle] ", line)
			print("[castle] ", castle.metrics_text())
			for line in castle.check():
				push_warning("castle: " + line)
			for line in castle.wall_check(routed):
				push_warning("castle: " + line)
			print("castle: hash %s" % castle.content_hash().substr(0, 12))
	# bridge_cells: every road cell over water (bridges, fords and the fallback corridors), as before.
	var bridges := {}
	for road in placed.roads:
		for c: Vector2i in road["cells"]:
			var wx := c.x - terrain.x0
			var wz := c.y - terrain.z0
			if wx >= 0 and wz >= 0 and wx < terrain.nx and wz < terrain.nz and terrain.water[wz * terrain.nx + wx] == 1:
				bridges[c] = true
	terrain.set_meta("bridge_cells", bridges)
	terrain.set_meta("river_crossings", OverworldTerrain.count_groups(bridges))
	layout = placed
	print("sites placed: %d, %d cells flattened, sites %.1f ms, flatten %.1f ms, total %.1f ms, hash %s / %s" % [
			sites.sites.size(), flat.changed, sites.build_ms, flat.build_ms, (Time.get_ticks_usec() - t0) / 1000.0,
			sites.content_hash().substr(0, 12), flat.content_hash().substr(0, 12)])
	for line in flat.explain_all():
		print("[flatten] ", line)
	for line in routed.explain_all():
		print("[paths] ", line)
	print("paths: A* %.1f ms, hash %s" % [routed.build_ms, routed.content_hash().substr(0, 12)])
	for line in vox.explain_all():
		print("[pathvox] ", line)
	print("pathvox: %.1f ms, hash %s" % [vox.build_ms, vox.content_hash().substr(0, 12)])
	for line in bplan.explain_all():
		print("[bridges] ", line)
	for line in bplan.check(routed, vox):
		push_warning("bridges: " + line)
	return sites
## New map behind the loading screen: _build_world runs on a thread (data and nodes outside the tree only), this coroutine draws its progress
## every frame, then adds the terrain, makes the chunk meshes (RenderingServer: here) and caches the build. Input and _process stay off.
func _build_with_loading_screen() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	var loading := OverworldLoadingScript.new(RunState.seed)
	add_child(loading)
	_progress = OverworldProgressScript.new()
	OverworldPathsScript.progress_total = 0   # an earlier build's count must not show before this one routes
	_build_thread = Thread.new()
	_build_thread.start(_build_world)
	while _build_thread.is_alive():
		var snap: Dictionary = _progress.snapshot()
		if snap["stage"] == LOAD_STAGES["roads"][1] and OverworldPathsScript.progress_total > 0:
			# The A* thread only counts edges; the bar follows them here.
			var done := OverworldPathsScript.progress_done
			var total := OverworldPathsScript.progress_total
			snap["frac"] = lerpf(LOAD_STAGES["roads"][0], LOAD_STAGES["roadvox"][0], float(done) / float(total))
			snap["detail"] = "%d / %d roads" % [done, total]
		loading.show_progress(snap)
		await get_tree().process_frame
	var built: Dictionary = _build_thread.wait_to_finish()
	_build_thread = null
	_report("place")
	loading.show_progress(_progress.snapshot())
	await get_tree().process_frame
	var t0 := Time.get_ticks_usec()
	var terrain: OverworldTerrain.Terrain = built["terrain"]
	add_child(terrain)
	_terrain = terrain
	var vt: OverworldVoxelTerrain = built["vt"]
	var view := VoxelChunkView.new()
	view.name = "VoxelSlab"
	view.position = vt.origin
	view.mesher = built["mesher"]
	terrain.add_child(view)
	view.setup(vt.world, built["jobs"])
	_mount_terrain_debug(terrain, view, vt, built["placed"])
	var slab := terrain.get_node_or_null("Slab")
	if slab != null:
		terrain.remove_child(slab)
		slab.queue_free()
	print("voxel terrain: %d x %d x %d voxels, fill %.1f ms, mounted in %.1f ms, hash %s" % [
			vt.world.size_x, vt.world.max_y, vt.world.size_z, vt.build_ms, (Time.get_ticks_usec() - t0) / 1000.0, vt.world.hash()])
	# Only a full build (sites placed) is kept; the fallback layout is rebuilt every time.
	if built["placed"] != null:
		OverworldCacheScript.put(RunState.seed, {"map": map, "terrain": terrain, "layout": layout, "placed": built["placed"], "paths": _paths,
				"path_plan": _path_plan, "bridge_plan": _bridge_plan, "stamp": _stamp, "castle": _castle, "vt": vt})
	_progress = null
	set_process(true)
	set_process_unhandled_input(true)
	loading.finish()


## Build thread: layout, terrain, sites / castle / paths / prefabs (_place_sites), voxel fill and chunk geometry. Touches no node in the tree
## and no RenderingServer mesh; sets layout and the plan members like the old synchronous build. Returns {terrain, placed, vt, mesher, jobs}.
func _build_world() -> Dictionary:
	_report("island")
	# The first layout only sizes and places the terrain grid (terrain first). Step 4c replaces it with the layout of the placed sites.
	layout = OverworldLayoutScript.build(map, RunState.seed)
	var terrain := OverworldTerrain.build(layout, RunState.seed)
	var placed = _place_sites(terrain)
	_report("fill")
	var vt := OverworldVoxelTerrain.build(terrain)
	# Step 5c-3: headroom of every path column (2 air voxels above the floor). Reported, never fixed up.
	if vt.path_plan != null:
		var head: Array[String] = OverworldHeadroomScript.check(vt.world, vt.base_vox, vt.path_plan, vt.bridge_plan)
		for line in head:
			push_warning(line)
		print("headroom: %d problems, %d tunnel columns, %d bridge voxels" % [head.size(), vt.path_tunnel, vt.bridge_voxels])
	_report("mesh")
	var mesher := VoxelChunkMesher.new()
	mesher.cull_floor = true
	mesher.face_color_fn = vt.face_color
	var from: float = LOAD_STAGES["mesh"][0]
	var to: float = LOAD_STAGES["place"][0]
	var progress = _progress
	var jobs := VoxelChunkView.build_jobs(vt.world, mesher, func(done: int, total: int) -> void:
		progress.set_count(from, to, done, total, "chunks"))
	return {"terrain": terrain, "placed": placed, "vt": vt, "mesher": mesher, "jobs": jobs}


## Loading screen: stage `key` of LOAD_STAGES starts now. No-op when no build thread runs.
func _report(key: String) -> void:
	if _progress != null:
		var keys := LOAD_STAGES.keys()
		var i := keys.find(key)
		var cap: float = LOAD_STAGES[keys[i + 1]][0] if i + 1 < keys.size() else 1.0
		_progress.set_stage(LOAD_STAGES[key][1], LOAD_STAGES[key][0], "", cap)


func _exit_tree() -> void:
	# Leaving (or quitting) mid-build: let the thread end before its members go.
	if _build_thread != null and _build_thread.is_started():
		_build_thread.wait_to_finish()
		_build_thread = null


## Debug / helper nodes under the terrain (every child but VoxelSlab). Built per scene: they hold this view, so a cached terrain drops them
## in _detach_terrain and gets new ones here.
func _mount_terrain_debug(terrain: OverworldTerrain.Terrain, view: VoxelChunkView, vt: OverworldVoxelTerrain, placed: Variant) -> void:
	# Step 5c-4: see-through floor of stairs / tunnels that land hides (F4 toggles).
	if vt.path_plan != null:
		var ghost := OverworldPathGhostScript.new()
		ghost.name = "PathGhost"
		terrain.add_child(ghost)
		ghost.setup(terrain)
	# Step 3c debug: cross-section slice + hide props (keys in data/run/overworld_debug_config.gd).
	var slice := OverworldSliceScript.new()
	slice.name = "SliceDebug"
	slice.position = vt.origin
	terrain.add_child(slice)
	slice.setup(view, vt, self)
	# Step 4a debug: candidate scores of the story / battle sites (F9 heatmap + chosen sites, F10 type). Read-only. Step 4c: shows the sites
	# that were placed; scored here (on the flattened terrain) only when none were placed.
	var sites_dbg := OverworldSitesDebugScript.new()
	sites_dbg.name = "SitesDebug"
	terrain.add_child(sites_dbg)
	sites_dbg.setup(terrain, func(): return placed if placed != null else OverworldSitesScript.build(terrain, map, RunState.seed, vt.has_ledge), placed != null or OverworldDebugConfig.SITES_BUILD_ON_LOAD)
	# Step 5a debug: routed paths coloured by class (PATHS_KEY). Read-only.
	if _paths != null:
		var paths_dbg := OverworldPathsDebugScript.new()
		paths_dbg.name = "PathsDebug"
		terrain.add_child(paths_dbg)
		paths_dbg.setup(terrain, _paths, _bridge_plan)
	# Castle debug: zone, wards by layer, elite footprints, stairs, ledge walks (CASTLE_KEY). Read-only.
	if _castle != null:
		var castle_dbg := OverworldCastleDebugScript.new()
		castle_dbg.name = "CastleDebug"
		terrain.add_child(castle_dbg)
		castle_dbg.setup(terrain, _castle, _paths)
## The cached build of this map, {} when there is none (another map, or its terrain was freed with an earlier scene).
func _cached_build() -> Dictionary:
	var c = OverworldCacheScript.get_seed(RunState.seed)
	if c is Dictionary and c["map"] == map and is_instance_valid(c["terrain"]):
		return c
	return {}
## Before leaving the map scene: takes the cached terrain out of this scene so the scene change does not free it. Its per-scene children
## (debug views) go; VoxelSlab stays with its chunk meshes.
func _detach_terrain() -> void:
	if _terrain == null or _cached_build().get("terrain") != _terrain:
		return
	for child in _terrain.get_children():
		if child.name != "VoxelSlab":
			_terrain.remove_child(child)
			child.queue_free()
	(_terrain.get_node("VoxelSlab") as VoxelChunkView).clear_clip()
	remove_child(_terrain)
func _add_point(p: Vector3) -> void:
	_points.append(p)
# --- building ----------------------------------------------------------------------------
## Step 5b: roads are voxel paint now, so the decor strips go: every voxelized road gets an empty mesh, no flat highlight. The path preview is a
## dotted line of small blue cubes (overworld_path_dots.gd) shown while the cursor is over a room or a road, see _update_preview.
## Fallback roads (no voxel profile) keep their old strip.
func _install_ribbons(decor: Node) -> void:
	var holder := decor.get_node_or_null("Roads")
	if holder == null:
		return
	for key: Vector2i in _roads:
		if not _path_plan.has_road(key.x, key.y):
			continue
		var mi := holder.get_node_or_null("road_%d_%d" % [key.x, key.y]) as MeshInstance3D
		if mi != null:
			mi.mesh = ArrayMesh.new()
## Vector2i(from_id, to_id) of every road the party has walked.
func _traveled_keys() -> Dictionary:
	var traveled := {}
	var prev := START_ID
	for id in _visited:
		traveled[Vector2i(prev, id)] = true
		prev = id
	return traveled
## Remembers the top material of every road mesh (surface 0) so _refresh_roads can recolour it.
func _collect_roads(decor: Node) -> void:
	var holder := decor.get_node_or_null("Roads")
	for key in _roads:
		var mi: MeshInstance3D = null
		if holder != null:
			mi = holder.get_node_or_null("road_%d_%d" % [key.x, key.y]) as MeshInstance3D
		if mi == null or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			if _path_plan == null or not _path_plan.has_road(key.x, key.y):
				push_warning("run_map_view: no strip for road %d -> %d" % [key.x, key.y])
			continue
		_road_tops[key] = mi.mesh.surface_get_material(0)
func _flat_material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.disable_receive_shadows = true
	return m
## Resting top colour of a room by state: visited rooms (not reachable ones) are darker.
func _state_top(id: int, base: Color) -> Color:
	if _is_board() and RunState.board != null and RunState.board.is_cleared(id):
		return base.darkened(VISITED_DARKEN)
	if _visited.has(id) and not _reachable.has(id):
		return base.darkened(VISITED_DARKEN)
	return base
## Slab + label (+ invisible pick box) for a room; type -1 is the start platform (no pick box).
func _build_marker(id: int, type: int) -> void:
	var is_start := type < 0
	var rect: Rect2i = layout.rooms[id]
	var size := Vector2(rect.size)
	var base_col: Color = START_TOP if is_start else TYPE_TOPS[type]
	var lit: Color = BATTLE_REACH_TOP if type == RunMap.NodeType.BATTLE else base_col.lightened(REACH_LIGHTEN)
	var top_col := _state_top(id, base_col)
	var root := Node3D.new()
	root.name = "Marker_%d" % id
	root.position = _room_center(id)
	add_child(root)
	var stamped: bool = _stamp != null and _stamp.has_entry(id)
	if stamped and (_stamp.entry(id).pick_vox as Rect2i).size.x > 0:
		# Castle nodes: the building stands beside its footprint; frame, label and pick box go on the building.
		var pr: Rect2 = _stamp.pick_rect(id)
		size = pr.size
		root.position.x = pr.get_center().x
		root.position.z = pr.get_center().y
	var b := OverworldDecor.new_boxes()
	if stamped:
		# Step 6c2: the slab would cover the prefab. A thin frame along the footprint edge blinks instead.
		var hx := size.x * 0.5
		var hz := size.y * 0.5
		var fw := StampCfg.FRAME_WIDTH
		var fh := StampCfg.FRAME_HEIGHT
		OverworldDecor.add_box(b, Vector3(-hx, 0.0, -hz), Vector3(hx, fh, -hz + fw))
		OverworldDecor.add_box(b, Vector3(-hx, 0.0, hz - fw), Vector3(hx, fh, hz))
		OverworldDecor.add_box(b, Vector3(-hx, 0.0, -hz + fw), Vector3(-hx + fw, fh, hz - fw))
		OverworldDecor.add_box(b, Vector3(hx - fw, 0.0, -hz + fw), Vector3(hx, fh, hz - fw))
	else:
		OverworldDecor.add_box(b, Vector3(-size.x * 0.5, 0.0, -size.y * 0.5), Vector3(size.x * 0.5, SLAB_HEIGHT, size.y * 0.5))
	var top_mat := _flat_material(top_col)
	var slab := MeshInstance3D.new()
	slab.name = "Slab"
	slab.mesh = OverworldDecor.commit_boxes(b, top_mat, _flat_material(top_col.darkened(SIDE_DARKEN)))
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(slab)
	if stamped and FRAME_ON_HOVER_ONLY:
		# The footprint frame shows only while the room is hovered or is the one the token walks to (see _process).
		slab.visible = false
		_frames[id] = slab
	var label := Label3D.new()
	label.name = "Label"
	label.text = ("Hub" if _is_board() else "Start") if is_start else TYPE_NAMES[type]
	label.font = HudTheme.default_font
	label.font_size = LABEL_FONT_SIZE
	label.pixel_size = LABEL_PIXEL_SIZE
	label.outline_size = 0
	label.modulate = Palette.INK
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	label.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	label.shaded = false
	label.double_sided = true
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.position = Vector3(0.0, _marker_top(id) + LABEL_LIFT, 0.0)
	root.add_child(label)
	# START gets a picker too: it can be hovered and walked back to.
	var body := StaticBody3D.new()
	body.set_meta("node_id", id)
	var shape := BoxShape3D.new()
	var pick_h := maxf(PICK_HEIGHT, _marker_top(id))   # step 6c2: as tall as the prefab
	shape.size = Vector3(size.x, pick_h, size.y)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.debug_color = Color(0.0, 0.0, 0.0, 0.0)   # never drawn, not even with "Visible Collision Shapes" on
	body.add_child(cs)
	body.position = Vector3(0.0, pick_h * 0.5, 0.0)
	root.add_child(body)
	if not is_start:
		_marks[id] = {"top": top_mat, "base": top_col, "lit": lit}
	_marker_nodes[id] = {"root": root, "body": body, "label": label}
	var c := root.position
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		_add_point(c + Vector3(corner.x * size.x * 0.5, 0.0, corner.y * size.y * 0.5))
	_add_point(c + Vector3(0.0, _marker_top(id) + LABEL_LIFT + 1.0, 0.0))   # the camera frame keeps room for the label
func _build_token(cur) -> void:
	token = MeshInstance3D.new()
	token.name = "PartyToken"
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * TOKEN_SIZE
	token.mesh = cube
	token.material_override = _flat_material(TOKEN_COLOR)
	token.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(token)
	_token_id = START_ID if cur == null else int(cur)
	token.position = _stand_center(_token_id) + Vector3(0.0, TOKEN_LIFT, 0.0)
# --- look: PS1 pass, background, sun ------------------------------------------------------
## The battle's render: PS1 post pass (same height, colour levels and dither as the battle's constants), coloured lineart, the
## sea colour as the flat background, the battle's sun and ambient. The UI CanvasLayer sits above the pass.
func _build_look() -> void:
	_rig.rotation_degrees = Vector3(Stage3D.CAM_PITCH, yaw_degrees, 0.0)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = Stage3D.CAM_FOV
	camera.near = 0.5
	if Stage3D.WATERCOLOR:
		_build_watercolor_look()
		return
	var post := Ps1Post.new()
	post.virtual_height = Stage3D.PS1_HEIGHT
	post.color_levels = Stage3D.PS1_COLOR_LEVELS
	post.dither_strength = Stage3D.PS1_DITHER
	add_child(post)
	if camera.get_node_or_null("ColoredLineart") == null:
		var ink := ColoredLineart.new()
		ink.virtual_height = Stage3D.PS1_HEIGHT   # lines a whole chunky pixel wide, so the PS1 pass keeps them
		camera.add_child(ink)
	var sea := OverworldStyle.sea_color()
	var env := world_env.environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = sea
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.64, 0.80)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = sea   # fog fades to the sea colour, so the horizon never shows an edge
	env.fog_density = FOG_DENSITY
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.05
	sun.light_color = SUN_COLOR
	sun.light_energy = SUN_ENERGY
	sun.rotation_degrees = SUN_ROTATION
	sun.shadow_enabled = false

## The exploration scenes' render: the watercolor pass and ink on a paper backdrop, in the same plain light.
func _build_watercolor_look() -> void:
	var layer := CanvasLayer.new()
	layer.name = "WatercolorPost"
	layer.layer = 0
	add_child(layer)
	var rect := ColorRect.new()
	layer.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = Stage3D.WATERCOLOR_SHADER
	mat.set_shader_parameter("virtual_height", Stage3D.PS1_HEIGHT)
	rect.material = mat
	if camera.get_node_or_null("GbcInk") == null:
		var ink := Stage3D.GbcInk.new()
		ink.setup(Stage3D.PS1_HEIGHT)
		camera.add_child(ink)
	var env := world_env.environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = Stage3D.PAPER_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Stage3D.WATERCOLOR_LIGHT
	env.ambient_light_energy = Stage3D.WATERCOLOR_AMBIENT_ENERGY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = false
	env.adjustment_enabled = false
	sun.light_color = Stage3D.WATERCOLOR_LIGHT
	sun.light_energy = SUN_ENERGY
	sun.rotation_degrees = SUN_ROTATION
	sun.shadow_enabled = false

# --- camera: the battle's rig (perspective, pitch, Q/E yaw snaps) + pan and Space -----------
## Frames every marker (Look 7 auto-framing) below the top bar: the distance at which the farthest marker
## just fits the perspective frustum, and the rig centre that puts the map in the part of the screen the bar
## leaves free. `reset` (or no player camera move yet) also moves the camera there.
func _fit_camera(reset := false) -> void:
	if _points.is_empty() or _rig == null:
		return
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	for p in _points:
		mn = mn.min(p)
		mx = mx.max(p)
	_pan_min = Vector2(mn.x, mn.z) - Vector2(PAN_MARGIN, PAN_MARGIN)
	_pan_max = Vector2(mx.x, mx.z) + Vector2(PAN_MARGIN, PAN_MARGIN)
	var f := _frame(_points, CAMERA_MARGIN)
	_fit_distance = f["distance"]
	camera.far = maxf(200.0, _fit_distance * 3.0)
	var d := _map_distance()
	_rig_home = _frame_rig(f, d)
	if reset or not _moved:
		if _focused and not reset:
			# A resize (the top bar gets its size after layout) keeps the focused view instead of the whole slab.
			_apply_focus("refit", _home_tween != null and _home_tween.is_running())
			return
		_distance = d
		_rig.position = _rig_home
		camera.position = Vector3(0.0, 0.0, _distance)
## Framing maths shared by the whole-slab fit and focus_target(): the distance at which `pts` (with `margin`
## world units around them) just fit the perspective frustum below the top bar, centred on their bounding box.
## Returns {center, distance (unclamped), up, shift}; _frame_rig() turns it into the rig position.
func _frame(pts: Array[Vector3], margin: float) -> Dictionary:
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	for p in pts:
		mn = mn.min(p)
		mx = mx.max(p)
	var center := (mn + mx) * 0.5
	var vp := get_viewport().get_visible_rect().size
	var aspect := vp.x / maxf(vp.y, 1.0)
	var bar := top_bar.size.y + 16.0
	var free := maxf(vp.y - bar, 1.0) / maxf(vp.y, 1.0)   # share of the height below the bar
	var tan_v := tan(deg_to_rad(Stage3D.CAM_FOV) * 0.5)
	var tan_h := tan_v * aspect
	var cam_basis := Basis.from_euler(Vector3(deg_to_rad(Stage3D.CAM_PITCH), deg_to_rad(yaw_target), 0.0), EULER_ORDER_YXZ)
	var d := 0.0
	for p in pts:
		var rel := p - center
		var depth := rel.dot(cam_basis.z)   # towards the camera
		d = maxf(d, (absf(rel.dot(cam_basis.x)) + margin) / tan_h + depth)
		d = maxf(d, (absf(rel.dot(cam_basis.y)) + margin) / (tan_v * free) + depth)
	return {"center": center, "distance": d, "up": cam_basis.y, "shift": tan_v * (1.0 - free)}
## Rig position for a frame() at camera distance `d`: it looks above the centre so the framed points sit below the bar.
func _frame_rig(f: Dictionary, d: float) -> Vector3:
	return (f["center"] as Vector3) + (f["up"] as Vector3) * (d * float(f["shift"]))
## direction: +1 or -1, one 90 degree step like the battle's Q / E.
func snap_yaw(direction: int) -> void:
	yaw_target += 90.0 * direction
	_last_yaw = yaw_target
	if _yaw_tween != null:
		_yaw_tween.kill()
	_yaw_tween = create_tween()
	_yaw_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_yaw_tween.tween_property(self, "yaw_degrees", yaw_target, Stage3D.CAM_YAW_TIME)
	_moved = true
## The map's one camera distance: it does not zoom, only pans.
func _map_distance() -> float:
	var h := MAP_VIEW_HALF
	var pts: Array[Vector3] = [Vector3(-h, 0.0, -h), Vector3(h, 0.0, -h), Vector3(-h, 0.0, h), Vector3(h, 0.0, h)]
	return float(_frame(pts, FOCUS_MARGIN)["distance"])
## Every frame (focus and recenter tweens all move camera.position.z): density * distance stays at the
## whole-map view's value, so the haze is the same at any distance.
func _update_fog_density() -> void:
	if camera == null or _fit_distance <= 0.0:
		return
	world_env.environment.fog_density = FOG_DENSITY * _fit_distance / maxf(camera.position.z, 0.01)
## Space: glide back to the framed view (the yaw stays where Q/E left it).
func recenter() -> void:
	if _home_tween != null:
		_home_tween.kill()
	_focused = false
	_moved = true   # _fit_camera() only updates the home values here; the glide below does the moving
	_fit_camera()
	_home_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_home_tween.tween_property(_rig, "position", _rig_home, HOME_TIME)
	_home_tween.tween_property(camera, "position:z", _map_distance(), HOME_TIME)
	_distance = _map_distance()
	_moved = false
## Glides to the room the token is on plus every reachable room (F, map open). Keeps the yaw, keeps the map under
## the top bar, at the map's fixed distance. With no reachable rooms (run over) it frames the token's room only.
func focus_target(animate := true) -> void:
	_focused = true
	_moved = false
	_apply_focus("focus_target" if animate else "map open", animate)
## The focus frame: {distance (the map's fixed one), rig, box_min, box_max, ids}.
func _focus_frame() -> Dictionary:
	var ids: Array[int] = [_token_id]
	for id in _reachable:
		if id != _token_id:
			ids.append(id)
	var pts: Array[Vector3] = []
	var box_min := Vector3(INF, INF, INF)
	var box_max := Vector3(-INF, -INF, -INF)
	for id in ids:
		var c := _room_center(id)
		var rect: Rect2i = layout.rooms[id]
		var half := Vector2(rect.size) * 0.5
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var corner := c + Vector3(sx * half.x, 0.0, sz * half.y)
				pts.append(corner)
				box_min = box_min.min(corner)
				box_max = box_max.max(corner)
		pts.append(c + Vector3(0.0, _marker_top(id) + LABEL_LIFT + 1.0, 0.0))   # keep room for the label
	var f := _frame(pts, FOCUS_MARGIN)
	var d := _map_distance()
	return {"distance": d, "rig": _frame_rig(f, d), "box_min": box_min, "box_max": box_max, "ids": ids}
func _apply_focus(tag: String, animate: bool) -> void:
	if _points.is_empty() or _rig == null or layout == null:
		return
	var f := _focus_frame()
	var d: float = f["distance"]
	var rig_pos: Vector3 = f["rig"]
	if _home_tween != null:
		_home_tween.kill()
	_distance = d
	if animate:
		_home_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_home_tween.tween_property(_rig, "position", rig_pos, FOCUS_TIME)
		_home_tween.tween_property(camera, "position:z", d, FOCUS_TIME)
	else:
		_rig.position = rig_pos
		camera.position = Vector3(0.0, 0.0, d)
	var bmin: Vector3 = f["box_min"]
	var bmax: Vector3 = f["box_max"]
	print("%s: rooms %s box x[%.1f .. %.1f] y[%.1f .. %.1f] z[%.1f .. %.1f] zoom %.2f (limits %.1f .. %.1f, whole slab %.2f)" % [
		tag, f["ids"], bmin.x, bmax.x, bmin.y, bmax.y, bmin.z, bmax.z, d,
		Stage3D.CAM_MIN_DIST, maxf(Stage3D.CAM_MAX_DIST, _fit_distance * 1.05), _fit_distance])
## WASD / F are camera keys for the free map only: not while the encounter card, the equipment window or a text field is open.
func _keys_blocked() -> bool:
	if _traveling or _revealing or top_bar.is_window_open():
		return true
	if _card != null and _card.is_visible_in_tree():
		return true
	var focus_owner := get_viewport().gui_get_focus_owner()
	return focus_owner is LineEdit or focus_owner is TextEdit
## Held W / A / S / D: pan on the ground plane relative to the camera yaw (W = away from the camera on screen),
## speed scales with the camera distance, Shift = double. The rig stays inside the slab bounds plus PAN_MARGIN.
func _key_pan(delta: float) -> void:
	if _rig == null or _keys_blocked():
		return
	var dir := Vector2.ZERO   # x: screen right, y: screen up (away from the camera)
	if Input.is_key_pressed(KEY_W):
		dir.y += 1.0
	if Input.is_key_pressed(KEY_S):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_A):
		dir.x -= 1.0
	if dir == Vector2.ZERO:
		return
	if _home_tween != null and _home_tween.is_running():
		_home_tween.kill()               # the player takes over from a glide
		_distance = camera.position.z
	var right := _rig.basis.x
	right.y = 0.0
	var fwd := -_rig.basis.z
	fwd.y = 0.0
	dir = dir.normalized()
	var speed := _distance * PAN_KEY_SPEED * (PAN_KEY_FAST if Input.is_key_pressed(KEY_SHIFT) else 1.0)
	var pos := _rig.position
	pos += (right.normalized() * dir.x + fwd.normalized() * dir.y) * speed * delta
	pos.x = clampf(pos.x, _pan_min.x, _pan_max.x)
	pos.z = clampf(pos.z, _pan_min.y, _pan_max.y)
	_rig.position = pos
	_moved = true
## Middle / right drag: the ground follows the cursor.
func _pan(relative: Vector2) -> void:
	var vp_h := maxf(get_viewport().get_visible_rect().size.y, 1.0)
	var per_px := 2.0 * _distance * tan(deg_to_rad(Stage3D.CAM_FOV) * 0.5) / vp_h
	var right := _rig.basis.x
	right.y = 0.0
	var fwd := -_rig.basis.z
	fwd.y = 0.0
	var pos := _rig.position
	pos -= right.normalized() * relative.x * per_px
	pos += fwd.normalized() * relative.y * per_px / PAN_PITCH_SCALE
	pos.x = clampf(pos.x, _pan_min.x, _pan_max.x)
	pos.z = clampf(pos.z, _pan_min.y, _pan_max.y)
	_rig.position = pos
	_moved = true
## Road and room looks by state; runs when the map is built (the scene reloads after every arrival).
## Reachable rooms blink in _process, visited ones are darker (see _state_top).
func _refresh_states() -> void:
	_refresh_roads()
## Road tops: the road from the current room to a reachable room is light yellow, walked roads are gray, the
## rest keep the stone top. Sides never change. Roads are not clickable.
func _refresh_roads() -> void:
	var traveled := {}
	var prev := START_ID
	for id in _visited:
		traveled[Vector2i(prev, id)] = true
		prev = id
	for key in _road_tops:
		var mat: StandardMaterial3D = _road_tops[key]
		if key.x == _cur_from and _reachable.has(key.y):
			mat.albedo_color = ROAD_REACH_TOP
		elif traveled.has(key):
			mat.albedo_color = ROAD_VISITED_TOP
		else:
			mat.albedo_color = OverworldDecor.ROAD_TOP
## Degrees clockwise from screen-up at which MAP_NORTH appears for the current camera yaw (the dial's rotation).
## Camera yaw y turns the view: screen-right on the ground is (cos y, -sin y), screen-up is (-sin y, -cos y).
## With north = -Z this is yaw itself: 0 = north up, the start view (-45) = north up-left.
func _compass_degrees() -> float:
	var yaw := deg_to_rad(yaw_degrees)
	var right := Vector2(cos(yaw), -sin(yaw))
	var up := Vector2(-sin(yaw), -cos(yaw))
	return rad_to_deg(atan2(MAP_NORTH.dot(right), MAP_NORTH.dot(up)))
# --- name plate --------------------------------------------------------------------------
func _place_plate() -> void:
	if plate != null:
		plate.place(top_bar.position.y + top_bar.size.y + PLATE_GAP)
	if region_plate != null:
		region_plate.place(top_bar.position.y + top_bar.size.y + PLATE_GAP)
	if seed_plate != null:
		seed_plate.place(top_bar.position.y + top_bar.size.y + PLATE_GAP)
## The room under the cursor, or NO_HOVER (over the UI, over nothing, while walking or with the window open). With no room under it, the
## road the cursor ray passes closest to (within ROAD_HOVER_RADIUS) is _hover_edge.
func _poll_hover() -> void:
	_hover_id = NO_HOVER
	_hover_edge = Vector2i(NO_HOVER, NO_HOVER)
	_hover_space = -1
	_hover_fork = -1
	_hover_actor = -1
	if _moving or _revealing or top_bar.is_window_open() or _panning:
		return
	var vp := get_viewport()
	if vp.gui_get_hovered_control() != null:
		return
	var pos := vp.get_mouse_position()
	if not vp.get_visible_rect().has_point(pos):
		return
	var from := camera.project_ray_origin(pos)
	var dir := camera.project_ray_normal(pos)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * camera.far))
	if not hit.is_empty():
		var body := hit["collider"] as Node
		if body != null and body.has_meta("fork_space"):
			_hover_fork = int(body.get_meta("fork_space"))
			return
		if body != null and body.has_meta("actor_id"):
			_hover_actor = int(body.get_meta("actor_id"))
			return
		if body != null and body.has_meta("node_id"):
			_hover_id = int(body.get_meta("node_id"))
			return
	if _is_board():
		_hover_space = _space_under_ray(from, dir)
		return
	_hover_edge = _road_under_ray(from, dir)
## The road whose polyline the ray passes closest to, (NO_HOVER, NO_HOVER) when none is within ROAD_HOVER_RADIUS.
func _road_under_ray(origin: Vector3, dir: Vector3) -> Vector2i:
	if _road_lines.is_empty():
		for key: Vector2i in _roads:
			var line: Array[Vector3] = []
			for p in _travel_points(key.x, key.y):
				line.append(Vector3(p.x, p.y - TOKEN_LIFT, p.z))
			_road_lines[key] = line
	var best := ROAD_HOVER_RADIUS
	var found := Vector2i(NO_HOVER, NO_HOVER)
	for key: Vector2i in _road_lines:
		if _fog != null and not _fog_off and not (_fog_nodes.has(key.x) and _fog_nodes.has(key.y)):
			continue   # a road under the fog is not hovered
		var line: Array[Vector3] = _road_lines[key]
		for i in range(line.size() - 1):
			var d := _ray_segment_distance(origin, dir, line[i], line[i + 1])
			if d < best:
				best = d
				found = key
	return found
## Shortest distance between the ray (origin + s * dir, s >= 0, dir normalised) and the segment a-b.
static func _ray_segment_distance(origin: Vector3, dir: Vector3, a: Vector3, b: Vector3) -> float:
	var v := b - a
	var w := origin - a
	var uv := dir.dot(v)
	var vv := v.dot(v)
	var uw := dir.dot(w)
	var vw := v.dot(w)
	var den := vv - uv * uv
	var t := clampf((vw - uv * uw) / den, 0.0, 1.0) if den > 0.000001 else 0.0
	var s := maxf(t * uv - uw, 0.0)
	return (origin + dir * s).distance_to(a + v * t)
func _room_name(id: int) -> String:
	return "START" if id == START_ID else TYPE_NAMES[map.nodes[id].type].to_upper()
## "ROOM: SHOP" for the hovered room (or the one the token walks to), else "NEXT: BATTLE / SHOP" for the
## reachable rooms, else nothing.
func _plate_message() -> String:
	if top_bar.is_window_open():
		return ""
	if _is_board():
		return _board_plate()
	var shown := _token_target if _moving else _hover_id
	if shown != NO_HOVER:
		return "ROOM: %s" % _room_name(shown)
	var names := PackedStringArray()
	for id in _reachable:
		var n := _room_name(id)
		if not names.has(n):
			names.append(n)
	if names.is_empty():
		return ""
	return "NEXT: %s" % " / ".join(names)
func _update_plate() -> void:
	var text := _plate_message()
	if text != _plate_text:
		_plate_text = text
		plate.set_text(text)
# --- input and travel --------------------------------------------------------------------
func _unhandled_input(event: InputEvent) -> void:
	if _traveling:
		return
	if _revealing:
		# The reveal sequence locks input; any key or click shows the rest at once.
		if (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed):
			_fog.skip()
			get_viewport().set_input_as_handled()
		return
	if top_bar.is_window_open():
		return
	if _overview and event is InputEventKey and event.pressed and not event.echo \
			and ((event as InputEventKey).keycode == KEY_M or (event as InputEventKey).keycode == KEY_ESCAPE):
		RunState.remove_meta(&"overview")
		get_viewport().set_input_as_handled()
		_detach_terrain()   # keep the built island in the overworld cache: the next M opens it at once
		RunFlow.go("explore")
		return
	# Camera: the battle's keys, plus pan and Space; no zoom. Works while the token walks.
	if event is InputEventKey:
		var key := event as InputEventKey
		if not key.pressed or key.echo:
			return
		match key.keycode:
			KEY_Q:
				snap_yaw(1)
			KEY_E:
				snap_yaw(-1)
			KEY_SPACE:
				if _is_board():
					focus_token()
				else:
					recenter()
			KEY_F:
				if not _keys_blocked():
					focus_target()
		return
	if event is InputEventMouseMotion and _panning:
		_pan(event.relative)
		return
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_MIDDLE or button.button_index == MOUSE_BUTTON_RIGHT:
			_panning = button.pressed
			return
	if _is_board():
		_board_input(event)
		return
	if _moving:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var from := camera.project_ray_origin(event.position)
		var to := from + camera.project_ray_normal(event.position) * camera.far
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
		if hit.is_empty():
			return
		var body := hit["collider"] as Node
		if body == null or not body.has_meta("node_id"):
			return
		_travel_to(int(body.get_meta("node_id")))
func _has_road(from_id: int, to_id: int) -> bool:
	return _roads.has(Vector2i(from_id, to_id))
## Where the token walks for the edge from_id -> id, from the from-room's centre: out to the door, along the
## corridor cells (only the corners are kept; the walk is a straight line between them), in to the target's
## centre. Every leg is axis-aligned.
func _travel_points(from_id: int, id: int) -> Array[Vector3]:
	var cells: Array[Vector2i] = _roads[Vector2i(from_id, id)]
	var pts: Array[Vector3] = []
	var c_from := _stand_center(from_id)
	var c_to := _stand_center(id)
	if cells.size() >= 2 and _path_plan != null and _path_plan.has_road(from_id, id):
		# Step 5b: one point per path voxel where the floor height or the direction changes: the token climbs the stairs step by step.
		pts.append(_elbow(c_from, cells[0], cells[1] - cells[0]))
		for p: Vector3 in _path_plan.token_points(from_id, id, Callable(self, "_ground")):
			pts.append(Vector3(p.x, p.y + TOKEN_LIFT, p.z))
		var m := cells.size()
		pts.append(_elbow(c_to, cells[m - 1], cells[m - 1] - cells[m - 2]))
		pts.append(Vector3(c_to.x, c_to.y + TOKEN_LIFT, c_to.z))
		return pts
	if cells.size() >= 2:
		pts.append(_elbow(c_from, cells[0], cells[1] - cells[0]))
		for i in cells.size():
			if i == 0 or i == cells.size() - 1 or cells[i + 1] - cells[i] != cells[i] - cells[i - 1]:
				pts.append(_cell_point(cells[i]))
		var n := cells.size()
		pts.append(_elbow(c_to, cells[n - 1], cells[n - 1] - cells[n - 2]))
	pts.append(Vector3(c_to.x, c_to.y + TOKEN_LIFT, c_to.z))
	return pts
func _cell_point(c: Vector2i) -> Vector3:
	return Vector3(c.x, _ground(Vector2(c)) + TOKEN_LIFT, c.y)
## The point on the room's centre line that lines up with the door cell, so the walk to the door turns once.
## `dir` is the corridor's direction through that door.
func _elbow(center: Vector3, door: Vector2i, dir: Vector2i) -> Vector3:
	if dir.x != 0:
		return Vector3(center.x, center.y + TOKEN_LIFT, door.y)
	return Vector3(door.x, center.y + TOKEN_LIFT, center.z)
## Any room can be clicked: backtracking and detours walk through the rooms already done. The walk stops (and that room's card opens) at the
## first room on the way that is not done yet.
func _travel_to(id: int) -> void:
	if id == _token_id:
		return
	var route := _route(_token_id, id)
	if route.size() < 2:
		return   # no road leads there (the token never jumps)
	var stop := route.size() - 1
	for i in range(1, route.size()):
		if not _is_done(route[i]):
			stop = i
			break
	var path: Array[int] = []
	for i in stop + 1:
		path.append(route[i])
	_walk_route = route
	_moving = true
	_token_target = path[path.size() - 1]
	_arrive_from = path[path.size() - 2]
	_walk_origin_id = _token_id
	_walk_start = token.position
	_walk_pts = _route_points(path)
	var tween := create_tween()
	var last := token.position
	for p in _walk_pts:
		var d := last.distance_to(p)
		if d < 0.001:
			continue
		tween.tween_property(token, "position", p, d / TOKEN_SPEED)
		last = p
	tween.tween_callback(_arrive.bind(_token_target))
## The party has been through room `id` (START always): its card is not shown again, the walk passes it.
func _is_done(id: int) -> bool:
	return id == START_ID or _visited.has(id)
## Walk points of the edge a -> b, both ways (a road is stored from the lower layer up; the way back is the same line reversed).
func _edge_points(a: int, b: int) -> Array[Vector3]:
	if _roads.has(Vector2i(a, b)):
		return _travel_points(a, b)
	var pts := _travel_points(b, a)
	pts.reverse()
	return pts
## Walk points along `route` (room ids), edge after edge.
func _route_points(route: Array[int]) -> Array[Vector3]:
	var pts: Array[Vector3] = []
	for i in range(route.size() - 1):
		for p in _edge_points(route[i], route[i + 1]):
			if pts.is_empty() or pts[pts.size() - 1].distance_to(p) > 0.001:
				pts.append(p)
	return pts
## Shortest chain of roads from `from_id` to `to_id` as room ids (both included), [] when there is none. Rooms not done yet (other than
## the target) cost DETOUR_PENALTY extra, so a route through done rooms wins when there is one.
func _route(from_id: int, to_id: int) -> Array[int]:
	if _adjacency.is_empty():
		for key: Vector2i in _roads:
			var n: int = (_roads[key] as Array).size()
			for pair in [[key.x, key.y], [key.y, key.x]]:
				if not _adjacency.has(pair[0]):
					_adjacency[pair[0]] = []
				(_adjacency[pair[0]] as Array).append(Vector2i(pair[1], n))
	var dist := {from_id: 0.0}
	var prev := {}
	var closed := {}
	var open: Array[int] = [from_id]
	while not open.is_empty():
		var bi := 0
		for i in open.size():
			if float(dist[open[i]]) < float(dist[open[bi]]):
				bi = i
		var u: int = open[bi]
		open.remove_at(bi)
		if closed.has(u):
			continue
		closed[u] = true
		if u == to_id:
			break
		for e: Vector2i in _adjacency.get(u, []):
			if closed.has(e.x):
				continue
			var w := float(e.y)
			if e.x != to_id and not _is_done(e.x):
				w += DETOUR_PENALTY
			var nd := float(dist[u]) + w
			if not dist.has(e.x) or nd < float(dist[e.x]):
				dist[e.x] = nd
				prev[e.x] = u
				open.append(e.x)
	var route: Array[int] = []
	if not prev.has(to_id):
		return route
	var cur := to_id
	route.append(cur)
	while cur != from_id:
		cur = int(prev[cur])
		route.push_front(cur)
	return route
## Dotted preview of the whole route (every room on the way) to the hovered room, or of the hovered road. After a click it stays up while the
## token walks; it goes when the token arrives (card opens, or the walk ends) or when nothing is hovered.
func _update_preview() -> void:
	var route: Array[int] = []
	if _moving:
		route = _walk_route
	elif _hover_id != NO_HOVER and _hover_id != _token_id:
		route = _route(_token_id, _hover_id)
	elif _hover_edge.x != NO_HOVER:
		route = [_hover_edge.x, _hover_edge.y]
	var key := ",".join(PackedStringArray(route.map(func(i: int) -> String: return str(i))))
	if key == _preview_key:
		return
	_preview_key = key
	if _preview != null:
		_preview.queue_free()
		_preview = null
	if route.size() < 2:
		return
	var rects: Array[Rect2i] = []
	for id in route:
		rects.append(layout.rooms.get(id, Rect2i()))
	_preview = OverworldPathDotsScript.build(_route_points(route), TOKEN_LIFT, rects)
	add_child(_preview)
## The token has reached room `id`: the story card opens. Nothing is spent until PRESS ON.
func _arrive(id: int) -> void:
	_walk_route = []
	if _is_done(id):
		# Backtracking: the party is back in a room it is done with, nothing opens.
		_token_id = id
		_moving = false
		_token_target = NO_HOVER
		return
	if _card == null:
		_card = CARD_SCENE.instantiate()
		$UI.add_child(_card)
		_card.press_on.connect(_on_press_on)
		_card.turn_back.connect(_on_turn_back)
	# Region plate: only when the room lies in a differently named region than the room the token came from.
	var region := _region_name(id)
	if region != "" and region != _region_name(_arrive_from):
		region_plate.show_timed(region, REGION_HOLD, REGION_FADE)
	var story := _story(id)
	_card.show_card(story["title"], story["text"], story["outcome"])
## The named region under the centre of room `id` (see OverworldTerrain.region_name_at), "" when it has none.
func _region_name(id: int) -> String:
	if not layout.rooms.has(id):
		return ""
	var fp: Rect2i = layout.rooms[id]
	return _terrain.region_name_at(fp.position + fp.size / 2)
## {title, text, outcome} for room `id`: CampaignText.pick() with the biome under the room's centre cell and an
## rng seeded from the run seed and the room id, so the same seed and room always read the same.
func _story(id: int) -> Dictionary:
	var fp: Rect2i = layout.rooms[id]
	var biome := OverworldStyle.BIOME_NAMES[_terrain.biome_at(fp.position + fp.size / 2)]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([RunState.seed, id])
	return CampaignText.pick(TYPE_NAMES[map.nodes[id].type].to_lower(), biome, rng)
## PRESS ON: enter the room as before.
func _on_press_on() -> void:
	var id := _token_target
	_card.hide()
	RunState.current_node = id
	_visited.append(id)
	_detach_terrain()
	RunFlow.go(_state_for(map.nodes[id]))
## TURN BACK: the token walks the same way back; the room stays unspent and reachable.
func _on_turn_back() -> void:
	_card.hide()
	var pts := _walk_pts.duplicate()
	pts.reverse()
	pts.append(_walk_start)
	var tween := create_tween()
	var last := token.position
	for p in pts:
		var d := last.distance_to(p)
		if d < 0.001:
			continue
		tween.tween_property(token, "position", p, d / TOKEN_SPEED)
		last = p
	tween.tween_callback(_back_home)
func _back_home() -> void:
	_walk_route = []
	_token_id = _walk_origin_id
	_moving = false
	_token_target = NO_HOVER
func _state_for(n: RunMap.MapNode) -> String:
	if _skip_enabled:
		return "victory" if n.type == RunMap.NodeType.BOSS else "map"
	match n.type:
		RunMap.NodeType.CAMPFIRE:
			return "campfire"
		RunMap.NodeType.SHOP:
			return "shop"
	return "battle"  # battle, elite, boss
func _on_skip_pressed() -> void:
	_skip_enabled = not _skip_enabled
	_update_skip_text()
func _update_skip_text() -> void:
	skip_button.text = "Skip node: %s" % ("ON" if _skip_enabled else "OFF")
## Fog of war toggle, stacked above the skip button in the top bar (both in one VBox at the skip button's slot).
func _add_fog_button() -> void:
	var row := skip_button.get_parent()
	var stack := VBoxContainer.new()
	stack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(stack)
	row.move_child(stack, skip_button.get_index())
	skip_button.reparent(stack)
	fog_button = Button.new()
	fog_button.custom_minimum_size = skip_button.custom_minimum_size
	fog_button.focus_mode = Control.FOCUS_NONE
	stack.add_child(fog_button)
	stack.move_child(fog_button, 0)
	fog_button.disabled = _fog == null
	fog_button.pressed.connect(_on_fog_pressed)
	_update_fog_text()
func _on_fog_pressed() -> void:
	_fog_off = not _fog_off
	_apply_fog_off()
	_update_fog_text()
func _update_fog_text() -> void:
	fog_button.text = "Fog of war: %s" % ("OFF" if _fog_off or _fog == null else "ON")
## Shows or hides the fog cloud and everything it keeps hidden (rooms, road studs). Revealing goes on underneath, so turning the fog back
## on shows exactly what the party has uncovered.
func _apply_fog_off() -> void:
	if _fog == null:
		return
	_fog.visible = not _fog_off
	for id: int in _marker_nodes:
		_set_room_shown(id, _fog_off or _fog_nodes.has(id))
	if _road_markers != null:
		for id in _segments.point_count():
			_road_markers.set_shown(id, _fog_off or _fog_points.has(id))
# --- fog of war + road segments (docs/archive/overworld/overworld_fog_roads.md) ---------------------------------------------------------------
## Segment points along the existing roads (read only), their stone studs, the fog mask. Revealed: START, every room the party has been in,
## the roads that unfolded and their target rooms. A map state from before the fog (no ids yet) reveals everything up to the current room.
func _setup_fog(cur, from_id: int) -> void:
	if not FogCfg.FOG_ENABLED and not FogCfg.ROAD_SEGMENTS_ENABLED:
		return
	_segments = RoadSegmentsScript.build(layout.roads, layout.rooms, Callable(self, "_path_y"), _forced_cells())
	for line in _segments.explain_all():
		print("[segments] ", line)
	for line in _segments.check(layout.rooms):
		push_warning(line)
	print("segments: hash %s" % _segments.content_hash().substr(0, 12))
	if FogCfg.ROAD_SEGMENTS_ENABLED:
		_road_markers = RoadMarkersScript.new()
		_road_markers.name = "RoadMarkers"
		add_child(_road_markers)
		_road_markers.setup(_segments, not FogCfg.FOG_ENABLED, Callable(self, "_ground"))
	if not FogCfg.FOG_ENABLED:
		return
	var node_xz := {}
	for id: int in _marker_nodes:
		var c := _room_center(id)
		node_xz[id] = Vector2(c.x, c.z)
	_fog = FogScript.new()
	_fog.name = "Fog"
	add_child(_fog)
	_fog.setup(_terrain, _segments, _road_markers, node_xz, _fog_points, _fog_nodes, _fog_top())
	_fog.node_revealed.connect(_on_fog_node)
	_fog.point_revealed.connect(_on_fog_point)
	_fog.finished.connect(_on_fog_done)
	if _fog_nodes.is_empty() and cur != null:
		var done: Array[int] = [START_ID]
		done.append_array(_visited)
		for src in done:
			_fog_nodes[src] = true
			_fog_from[src] = true
			for key: Vector2i in _roads:
				if key.x == src and _segments.edge_points.has(key):
					for id in (_segments.edge_points[key] as PackedInt32Array):
						_fog_points[id] = true
					_fog_nodes[key.y] = true
	_fog_nodes[START_ID] = true
	_fog_nodes[from_id] = true
	_fog.restore()
	for id: int in _marker_nodes:
		_set_room_shown(id, _fog_nodes.has(id))
	if _fog_off:
		_apply_fog_off()
	print("fog: top %.2f, %d of %d points and %d rooms revealed" % [_fog.fog_top, _fog_points.size(), _segments.point_count(), _fog_nodes.size()])
## Run start / room cleared: the roads out of `from_id` unfold dot by dot (once per room). The camera eases there and follows the longest road.
func _start_reveal(from_id: int) -> void:
	if _fog == null or _fog_from.has(from_id):
		return
	_fog_from[from_id] = true
	var edges: Array = []
	for key: Vector2i in _roads:
		if key.x == from_id:
			edges.append(key)
	edges.sort()
	_revealing = true
	if FogCfg.FOG_CAMERA_FOLLOW:
		var f := _focus_frame()
		_cam_off = _rig.position - ((f["box_min"] as Vector3) + (f["box_max"] as Vector3)) * 0.5
		_follow(_stand_center(from_id), FOCUS_TIME)
	_fog.unfold(edges)
## World y of the road surface at cell i of edge `key` (see RoadSegmentsScript.surface_y).
func _path_y(key: Vector2i, i: int) -> float:
	return RoadSegmentsScript.surface_y(_path_plan, key, i, _roads[key], Callable(self, "_ground"))
## World cells that always get a segment point (castle openings, gates).
func _forced_cells() -> Dictionary:
	return RoadSegmentsScript.castle_forced(_castle, _terrain.x0, _terrain.z0)
## Cloud top: just under the castle's highest terrace (pack Layer 3) floor, so the summit and spires stand above it; no castle: a share of
## the highest land.
func _fog_top() -> float:
	if _castle != null and _castle.layer_rel.size() >= 2:
		return float(_castle.foot + _castle.layer_rel[1]) * OverworldVoxel.VOXEL_SIZE - FogCfg.FOG_TOP_BELOW_LAYER3
	var top := 0
	for h in _terrain.heights_vox:
		top = maxi(top, h)
	return float(top) * OverworldVoxel.VOXEL_SIZE * FogCfg.FOG_TOP_NO_CASTLE
## A room under the fog: no slab / label / frame and no pick box (it cannot be hovered or clicked until it is revealed).
func _set_room_shown(id: int, on: bool) -> void:
	var m: Dictionary = _marker_nodes[id]
	(m["root"] as Node3D).visible = on
	(m["body"] as StaticBody3D).collision_layer = 1 if on else 0
func _on_fog_node(id: int) -> void:
	if not _marker_nodes.has(id):
		return
	_set_room_shown(id, true)
	var label := _marker_nodes[id]["label"] as Label3D
	if _revealing:
		label.modulate.a = 0.0
		create_tween().tween_property(label, "modulate:a", 1.0, FogCfg.NODE_FADE_TIME)
func _on_fog_point(id: int, lead: bool) -> void:
	if lead and FogCfg.FOG_CAMERA_FOLLOW:
		_follow(_segments.point_pos(id), FogCfg.FOG_CAMERA_STEP)
func _on_fog_done() -> void:
	_revealing = false
	if _follow_tween != null:
		_follow_tween.kill()
	if FogCfg.FOG_CAMERA_FOLLOW:
		focus_target(true)
## Glides the rig so `p` sits where the focus frame's centre was (height kept).
func _follow(p: Vector3, time: float) -> void:
	if _follow_tween != null:
		_follow_tween.kill()
	var target := Vector3(p.x + _cam_off.x, _rig.position.y, p.z + _cam_off.z)
	_follow_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_follow_tween.tween_property(_rig, "position", target, time)
# --- dice board (overworld-board-design-v5.md; scripts/run/board/) ---------------------------------------------------------
## Board mode: RunState.map is a BoardGraph. Every room and road stud is a space (board_spaces.gd), drawn as an outline ring with a mini
## prefab (board_space_markers.gd); the token steps space to space; turn_director.gd runs the turn through the encounter card and asks
## this view for fork arrows, steps, fog reveals and the top bar strip. The old click-to-travel map is off.
signal fork_picked(space_id: int)
const MAP_VIEW_HALF := 7.0            # the map's fixed view frames this many world units each way (smaller = closer)
const BOARD_FOCUS_HALF := 11.0        # world units framed around the token when its turn starts
const FORK_LIFT := 0.9                # fork arrows float this high over the road
const FORK_REACH := 0.62              # an arrow sits this share of the way to the next space
const FORK_COLOR := Color("3868d8")   # Palette.ACCENT
const DOOR_COLOR := Color("c04848")   # a fork arrow onto a closed lock: picking it tries the door
const SPACE_HOVER_RADIUS := 0.7
var _director: Node = null
## Exploration mode overview (docs/exploration_mode.md 14.2): the board map read-only. Set by RunState meta "overview" before
## RunFlow.go("overview"); no turn director, no space rings, no landmark pins; rooms show only once visited; M / Esc go back.
var _overview := false
var _traveling := false   # walking to the next room between two exploration scenes: no input
const ExploreSessionScript = preload("res://scripts/explore/explore_session.gd")
const ROOM_TRAVEL_START := 0.6    # seconds on the map before the token sets off
const ROOM_TRAVEL_TIME := 1.0     # seconds the token walks to the next room
const ROOM_TRAVEL_END := 0.6      # seconds on the map after the token stops, before the room loads
## Prebuild (RunState meta "prebuild", with "overview"): the game start builds the island here once, behind the loading screen, makes
## the exploration world from the same data (or keeps the cached one), keeps the island in the overworld cache for M, and goes on
## to the exploration scene without showing the map.
var _prebuild := false
var _board_markers: Node3D = null
var _hover_space := -1
var _hover_fork := -1
var _forks: Array[Node3D] = []
var _fork_options: Array[int] = []
var _fork_from := -1
var _fork_steps := 0
var _strip: Label = null
var _reach := {}
var _step_label: Label3D = null      # steps left, floating over the token while it walks
var _hover_actor := -1
var _figures := {}                   # actor id -> Node3D figure (rivals, wandering groups)
var _summary_panel: PanelContainer = null
var _rival_debug: Node3D = null

## The count over the token: shown while steps are left, popping on each change.
func _update_step_counter(n: int) -> void:
	if _step_label == null:
		return
	var text := str(n)
	_step_label.visible = n > 0
	if _step_label.text != text and n > 0:
		_step_label.text = text
		_step_label.scale = Vector3.ONE * 1.4
		create_tween().tween_property(_step_label, "scale", Vector3.ONE, 0.15)

func _is_board() -> bool:
	return map != null and map.has_method("is_board")

func _graph() -> BoardGraph:
	return map as BoardGraph

## Spaces from the routed roads, the board state on the first load, rings / props, fog by movement, the token and the director.
func _setup_board() -> void:
	var g := _graph()
	_segments = RoadSegmentsScript.build(layout.roads, layout.rooms, Callable(self, "_path_y"), _forced_cells())
	# Overview: the exploration world already put the spaces on the graph (same pipeline); keep them, ids and all.
	if not (_overview and g.space_count() > 0):
		for line in BoardSpaces.build(g, _segments, RunState.seed, Callable(self, "_stand_center"), Callable(self, "_cell_y")):
			push_warning("board: " + line)
	if RunState.board == null:
		RunState.board = BoardState.new()
		RunState.board.setup(RunState.party.size(), g.room_space[BoardGraph.HUB_ID])
		BoardAI.spawn_rivals(g, RunState.board, RunState.seed)
		BoardAI._respawn_monsters(g, RunState.board, RunState.seed)
	var st: BoardState = RunState.board
	print("board: %d rooms, %d spaces, round %d, phase %s" % [g.nodes.size(), g.space_count(), st.round, st.phase])
	_board_markers = BoardSpaceMarkers.new()
	_board_markers.name = "BoardSpaces"
	add_child(_board_markers)
	_board_markers.setup(g, st)
	# Fog: no road studs (the spaces are the markers); revealed spaces repaint their discs, rooms come in with their space.
	if FogCfg.FOG_ENABLED:
		var node_xz := {}
		for id: int in _marker_nodes:
			var c := _room_center(id)
			node_xz[id] = Vector2(c.x, c.z)
		_fog = FogScript.new()
		_fog.name = "Fog"
		add_child(_fog)
		_fog.setup(_terrain, _segments, null, node_xz, {}, _fog_nodes, _fog_top())
		_fog.restore()
	for sid: int in st.revealed_spaces:
		_reveal_space(sid, false)
	for id: int in _marker_nodes:
		_set_room_shown(id, _fog == null or _fog_nodes.has(id))
	if _overview:
		_board_markers.visible = false
		var visited: Dictionary = RunState.explore.visited if RunState.explore != null else {}
		for id: int in _marker_nodes:
			_set_room_shown(id, g.room_space.has(id) and visited.has(g.room_space[id]))
	else:
		_pin_landmarks()
	if _fog_off:
		_apply_fog_off()
	for id: int in st.cleared_nodes:
		_visited.append(id)
	token = MeshInstance3D.new()
	token.name = "PartyToken"
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * TOKEN_SIZE
	token.mesh = cube
	token.material_override = _flat_material(TOKEN_COLOR)
	token.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(token)
	token.position = _space_pos(st.space)
	_step_label = Label3D.new()
	_step_label.name = "StepsLeft"
	_step_label.font = HudTheme.default_font
	_step_label.font_size = LABEL_FONT_SIZE * 2
	_step_label.pixel_size = LABEL_PIXEL_SIZE
	_step_label.modulate = FORK_COLOR
	_step_label.outline_size = 0
	_step_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_step_label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_step_label.no_depth_test = true
	_step_label.position = Vector3(0.0, 1.1, 0.0)
	_step_label.visible = false
	token.add_child(_step_label)
	if _overview:
		_sync_actors()
		return
	reveal_around(st.space)
	_director = TurnDirector.new()
	_director.name = "TurnDirector"
	add_child(_director)
	if _card == null:
		_card = CARD_SCENE.instantiate()
		$UI.add_child(_card)
	_director.setup(self, g, st, _card)
	_sync_actors()
	_rival_debug = load("res://scripts/run/rival/rival_debug.gd").new()
	_rival_debug.name = "RivalDebug"
	add_child(_rival_debug)
	_rival_debug.setup(func() -> Array: return RunState.board.actors.filter(func(a) -> bool: return a.kind == &"rival"), Callable(self, "_space_pos"), $UI)

## Rival camps and the castle gate are known from turn 1 (13: pinned reveals): their label shows through the fog, their roads do not.
func _pin_landmarks() -> void:
	var g := _graph()
	var pins: Array[int] = []
	pins.append_array(g.rival_camps)
	pins.append(g.castle_gate_id)
	for id in pins:
		if not _marker_nodes.has(id) or _fog_nodes.has(id):
			continue
		var m: Dictionary = _marker_nodes[id]
		(m["root"] as Node3D).visible = true
		var label := m["label"] as Label3D
		label.no_depth_test = true
		label.render_priority = 10
		(m["root"] as Node3D).get_node("Slab").visible = false

func _space_pos(sid: int) -> Vector3:
	var s: BoardGraph.BoardSpace = _graph().spaces[sid]
	return s.pos + Vector3(0.0, TOKEN_LIFT, 0.0)

## Fog by movement (13): `sid` and every space within FOG_LOOKAHEAD steps (not along unfound hidden roads) open.
func reveal_around(sid: int) -> void:
	var g := _graph()
	var st: BoardState = RunState.board
	var frontier: Array[int] = [sid]
	var seen := {sid: true}
	for k in BoardTuning.FOG_LOOKAHEAD + 1:
		var nxt: Array[int] = []
		for s in frontier:
			_reveal_space(s, true)
			for v: Vector2i in g.links(s):
				var e: BoardGraph.BoardEdge = g.edges[v.y]
				if e.kind == BoardGraph.EdgeKind.HIDDEN and not st.found_hidden.has(e.id):
					continue
				if not e.is_road() and not _passage_shown(e):
					continue   # a closed passage shows nothing past its mouth
				if not seen.has(v.x):
					seen[v.x] = true
					nxt.append(v.x)
		frontier = nxt

func _reveal_space(sid: int, animate: bool) -> void:
	var g := _graph()
	var st: BoardState = RunState.board
	var fresh := not st.revealed_spaces.has(sid)
	st.revealed_spaces[sid] = true
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	if g.is_room_space(sid):
		var id := s.node
		if not _fog_nodes.has(id) or not animate:
			_fog_nodes[id] = true
			if _fog != null:
				_fog.paint(Vector2(s.pos.x, s.pos.z), FogCfg.FOG_NODE_RADIUS * 0.6, animate)
			if _marker_nodes.has(id):
				_set_room_shown(id, true)
				(_marker_nodes[id]["label"] as Label3D).no_depth_test = false
				(_marker_nodes[id]["root"] as Node3D).get_node("Slab").visible = not _frames.has(id)
		return
	_board_markers.set_shown(sid, true, animate and fresh)
	if _fog != null and (fresh or not animate):
		_fog.paint(Vector2(s.pos.x, s.pos.z), FogCfg.FOG_SEG_RADIUS, animate and fresh)

func refresh_space(sid: int) -> void:
	if _board_markers != null:
		_board_markers.refresh(sid)

func set_reach(reach: Dictionary) -> void:
	_reach = reach
	if _board_markers != null:
		_board_markers.set_highlight(reach, [], -1)

## Walks the token one space along the road (the road's own polyline between the two spaces; passages: a straight glide). Camera follows.
func step_token(from_sid: int, to_sid: int, time := BoardTuning.STEP_TIME) -> void:
	var pts := _step_points(from_sid, to_sid)
	_moving = true
	var tween := create_tween()
	var last := token.position
	var total := 0.0
	for i in range(1, pts.size()):
		total += pts[i - 1].distance_to(pts[i])
	for p in pts:
		var d := last.distance_to(p)
		if d < 0.001:
			continue
		tween.tween_property(token, "position", p, time * d / maxf(total, 0.001))
		last = p
	if total < 0.001:
		tween.tween_interval(0.01)
	_follow(_space_pos(to_sid), time)
	await tween.finished
	_squash()
	await get_tree().create_timer(BoardTuning.STEP_PAUSE).timeout
	_moving = false

## Between two exploration scenes: the token walks to the next room on the map, then the run moves there and that room loads. No fade at the
## end: the map stays on screen while the room builds.
func _walk_to_next_room(to: int) -> void:
	_traveling = true
	RunState.remove_meta(&"travel_to")
	RunState.remove_meta(&"overview")
	var from: int = RunState.board.space
	focus_token(false)
	await get_tree().create_timer(ROOM_TRAVEL_START).timeout
	await step_token(from, to, ROOM_TRAVEL_TIME)
	await get_tree().create_timer(ROOM_TRAVEL_END).timeout
	ExploreSessionScript.travel(from, to)
	_detach_terrain()   # keep the built island in the overworld cache
	RunFlow.go("explore")

## A little hop on landing each space.
func _squash() -> void:
	var t := create_tween()
	t.tween_property(token, "scale", Vector3(1.2, 0.75, 1.2), 0.05)
	t.tween_property(token, "scale", Vector3.ONE, 0.08)

func _step_points(from_sid: int, to_sid: int) -> Array[Vector3]:
	var g := _graph()
	var a := _space_pos(from_sid)
	var b := _space_pos(to_sid)
	var edge_id := -1
	for v: Vector2i in g.links(from_sid):
		if v.x == to_sid:
			edge_id = v.y
			break
	var out: Array[Vector3] = [a]
	if edge_id < 0 or not g.edges[edge_id].is_road():
		out.append(b)
		return out
	var e: BoardGraph.BoardEdge = g.edges[edge_id]
	# Along the road's own cells (the A* path): from the space's cell to the next one's, one cell at a time, never across the land.
	var cells := BoardSpaces.cells_ab(g, _segments, e)
	if cells.is_empty():
		out.append(b)
		return out
	var key := Vector2i(e.a, e.b) if _roads.has(Vector2i(e.a, e.b)) else Vector2i(e.b, e.a)
	var ia := BoardSpaces.index_on(g, e, from_sid, cells)
	var ib := BoardSpaces.index_on(g, e, to_sid, cells)
	var step := 1 if ib >= ia else -1
	var i := ia + step
	while i != ib:
		if i >= 0 and i < cells.size():
			var c: Vector2i = cells[i]
			out.append(Vector3(float(c.x), _cell_y(key, c) + TOKEN_LIFT, float(c.y)))
		i += step
	out.append(b)
	return out

## Road surface y on world cell `c` of the road `key` (the path voxel floor, stairs and bridge decks included).
func _cell_y(key: Vector2i, c: Vector2i) -> float:
	if not _roads.has(key):
		key = Vector2i(key.y, key.x)
	if not _roads.has(key):
		return _ground(Vector2(c))
	var i := (_roads[key] as Array).find(c)
	return _path_y(key, i) if i >= 0 else _ground(Vector2(c))

static func _nearest_index(line: Array[Vector3], p: Vector3) -> int:
	var best := 0
	var best_d := INF
	for i in line.size():
		var d := Vector2(line[i].x - p.x, line[i].z - p.z).length_squared()
		if d < best_d:
			best_d = d
			best = i
	return best

## Fork (5.3): an arrow over each road out, numbered; hovering one previews where that road leads with the steps left. Returns the space.
func choose_fork(from_sid: int, options: Array[int], steps_left: int, doors := {}) -> int:
	_clear_forks()
	_fork_from = from_sid
	_fork_options = options
	_fork_steps = steps_left
	var a := _space_pos(from_sid)
	for i in options.size():
		var b := _space_pos(options[i])
		var dir := Vector3(b.x - a.x, 0.0, b.z - a.z)
		if dir.length() < 0.001:
			dir = Vector3.FORWARD
		dir = dir.normalized()
		var root := Node3D.new()
		root.name = "Fork_%d" % i
		add_child(root)
		root.position = a.lerp(b, FORK_REACH) + Vector3(0.0, FORK_LIFT - TOKEN_LIFT, 0.0)
		root.basis = Basis.looking_at(dir, Vector3.UP)
		# A flat arrowhead pointing down the road (PrismMesh apex along +Y, laid forward), bobbing.
		var arrow := MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(0.7, 0.75, 0.16)
		arrow.mesh = prism
		arrow.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		arrow.material_override = _flat_material(DOOR_COLOR if doors.has(options[i]) else FORK_COLOR)
		arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(arrow)
		var body := StaticBody3D.new()
		body.set_meta("fork_space", options[i])
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.0, 1.0, 1.0)
		cs.shape = box
		body.add_child(cs)
		root.add_child(body)
		var bob := arrow.create_tween().set_loops()
		bob.tween_property(arrow, "position:y", 0.12, 0.45).set_trans(Tween.TRANS_SINE)
		bob.tween_property(arrow, "position:y", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
		_forks.append(root)
	if OS.get_environment("BOARD_AUTOPLAY") == "1":
		get_tree().create_timer(0.05).timeout.connect(func() -> void: fork_picked.emit(options[randi() % options.size()]))
	var pick: int = await fork_picked
	_clear_forks()
	return pick

func _clear_forks() -> void:
	_show_fork_dots([])
	for f in _forks:
		f.queue_free()
	_forks.clear()
	_fork_options = []
	_fork_from = -1

## The spaces down the road from `first` with the steps left, stopping at the next fork (what the fork arrow leads to).
func _branch_route(first: int) -> Array:
	var route: Array = [first]
	var prev := _fork_from
	var cur := first
	for k in _fork_steps - 1:
		var nxt: Array[int] = _director.legal_next(cur, prev)
		if nxt.size() != 1:
			break
		prev = cur
		cur = nxt[0]
		route.append(cur)
	return route

func _board_input(event: InputEvent) -> void:
	if _fork_options.is_empty():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _hover_fork >= 0:
		fork_picked.emit(_hover_fork)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode - KEY_1
		if k >= 0 and k < _fork_options.size():
			fork_picked.emit(_fork_options[k])
			get_viewport().set_input_as_handled()

## The revealed space whose ring the cursor ray passes closest to (within SPACE_HOVER_RADIUS), -1 = none.
func _space_under_ray(origin: Vector3, dir: Vector3) -> int:
	var g := _graph()
	var best := SPACE_HOVER_RADIUS
	var found := -1
	for sid: int in RunState.board.revealed_spaces:
		if g.is_room_space(sid):
			continue
		var p: Vector3 = g.spaces[sid].pos
		var t := (p - origin).dot(dir)
		if t <= 0.0:
			continue
		var d := (origin + dir * t).distance_to(p)
		if d < best:
			best = d
			found = sid
	return found

func _board_plate() -> String:
	if _hover_fork >= 0:
		var route := _branch_route(_hover_fork)
		_show_fork_dots(route)
		return "%d STEP(S) THIS WAY" % route.size()
	_show_fork_dots([])
	if _hover_id != NO_HOVER:
		return "%s  %s" % [room_title(_hover_id).to_upper(), _room_rule(_hover_id)]
	if _hover_space >= 0:
		return "%s  %s" % [space_title(_hover_space).to_upper(), _space_rule(_hover_space)]
	if _hover_actor >= 0:
		var a = RunState.board.actor(_hover_actor)
		if a != null:
			return ("RIVAL %s  %s" % [a.name.to_upper(), a.goal.to_upper()]) if a.kind == BoardActor.RIVAL else "WANDERING BAND  STOPS YOU - FIGHT"
	return ""

## The map's dotted route preview (overworld_path_dots.gd, as the old room hover) along the branch a fork arrow leads to; [] clears it.
func _show_fork_dots(route: Array) -> void:
	var key := "fork:" + ",".join(PackedStringArray(route.map(func(i: int) -> String: return str(i))))
	if key == _preview_key:
		return
	_preview_key = key
	if _preview != null:
		_preview.queue_free()
		_preview = null
	if route.is_empty():
		return
	var pts: Array[Vector3] = []
	var prev := _fork_from
	for sid: int in route:
		for p in _step_points(prev, sid):
			if pts.is_empty() or pts[pts.size() - 1].distance_to(p) > 0.001:
				pts.append(p)
		prev = sid
	_preview = OverworldPathDotsScript.build(pts, TOKEN_LIFT, [] as Array[Rect2i])
	add_child(_preview)

func room_title(id: int) -> String:
	if id == START_ID:
		return "Hub"
	return TYPE_NAMES[map.nodes[id].type]

func space_title(sid: int) -> String:
	var g := _graph()
	if g.is_room_space(sid):
		return room_title(g.space_node(sid))
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	if s.edge >= 0 and not g.edges[s.edge].is_road():
		return "Passage"
	if RunState.board.is_consumed(sid):
		return "Road"
	return BoardTuning.SPACE_NAMES[s.type]

func _room_rule(id: int) -> String:
	var st: BoardState = RunState.board
	if id == START_ID:
		return "SAFE - STOP WHEN PASSING"
	var t: int = map.nodes[id].type
	if st.is_cleared(id):
		return "CLEARED"
	match t:
		RunMap.NodeType.BATTLE:
			return "STOPS YOU - FIGHT"
		RunMap.NodeType.ELITE, RunMap.NodeType.MINIBOSS, RunMap.NodeType.BOSS:
			return "STOPS YOU - FIGHT"
		RunMap.NodeType.CAMPFIRE, RunMap.NodeType.SHOP:
			return "SAFE - STOP WHEN PASSING"
		RunMap.NodeType.CASTLE_GATE:
			return "STOPS YOU - 2 SIGILS TO PASS"
		RunMap.NodeType.RIVAL_CAMP:
			return "A RIVAL'S HOME"
	return ""

func _space_rule(sid: int) -> String:
	var s: BoardGraph.BoardSpace = _graph().spaces[sid]
	if RunState.board.is_consumed(sid) or s.type == BoardGraph.SpaceType.BLANK:
		return ""
	if s.type == BoardGraph.SpaceType.TRAP:
		return "LAND: EVERYONE SAVES (OR DISARM)"
	return "LAND EXACTLY TO TRIGGER"

func focus_token(animate := true) -> void:
	if token == null:
		return
	var p := token.position
	var pts: Array[Vector3] = [p + Vector3(-BOARD_FOCUS_HALF, 0.0, -BOARD_FOCUS_HALF), p + Vector3(BOARD_FOCUS_HALF, 0.0, BOARD_FOCUS_HALF)]
	var f := _frame(pts, FOCUS_MARGIN)
	var d := _map_distance()
	var rig_pos := _frame_rig(f, d)
	_cam_off = rig_pos - p
	_cam_off.y = 0.0
	if _home_tween != null:
		_home_tween.kill()
	_distance = d
	_focused = true
	if animate:
		_home_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_home_tween.tween_property(_rig, "position", rig_pos, FOCUS_TIME)
		_home_tween.tween_property(camera, "position:z", d, FOCUS_TIME)
	else:
		_rig.position = rig_pos
		camera.position = Vector3(0.0, 0.0, d)

## Top bar strip (owner: "card + top bar strip"): round, the roll and the steps left, flask charges, Sigils.
func _add_board_strip() -> void:
	var row := top_bar.get_node("Row")
	var gold := top_bar.get_node("Row/GoldLabel")
	_strip = Label.new()
	_strip.name = "BoardStrip"
	_strip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_strip.custom_minimum_size.x = 220.0
	row.add_child(_strip)
	row.move_child(_strip, gold.get_index())
	update_strip()

func update_strip() -> void:
	if _strip == null or RunState.board == null:
		return
	var st: BoardState = RunState.board
	var pips := ""
	for c in st.flask:
		pips += "o" if int(c) > 0 else "."
	var sigils := 0
	for p in RunState.bag.placements():
		if String(p.item.board_effect).begins_with("sigil_"):
			sigils += 1
	var roll := "-" if st.last_roll.is_empty() else str(int(st.last_roll.get("value", 0)))
	var abyss := "" if st.abyss() <= 0.0 else "   ABYSS +%d%%" % roundi(st.abyss() * 100.0)
	_strip.text = "ROUND %d   ROLL %s   STEPS %d\nFLASK %s   SIGILS %d/2%s" % [st.round, roll, st.steps_left, pips, sigils, abyss]
	_update_step_counter(st.steps_left)
	top_bar.refresh()

## Leaves the map for a fight or a room (the scene reloads on return; turn_director.resume() continues).
func leave_map(scene: String) -> void:
	_detach_terrain()
	# Debug: skip-node mode and BOARD_AUTOPLAY return straight to the map (the fight / room counts as done).
	RunFlow.go("map" if _skip_enabled or OS.get_environment("BOARD_AUTOPLAY") == "1" else scene)

# --- dice board B6-B9: locks, passages, actors, round summary --------------------------------------------------------------
const FIGURE_SIZE := 0.42
const SUMMARY_WIDTH := 300.0

## A passage's spaces show once it can be walked: an opened shortcut / lift / skip gate, a drop from its top.
func _passage_shown(e: BoardGraph.BoardEdge) -> bool:
	var st: BoardState = RunState.board
	match e.kind:
		BoardGraph.EdgeKind.SHORTCUT, BoardGraph.EdgeKind.LIFT:
			return BoardRules.passage_open(st, e)
		BoardGraph.EdgeKind.SKIP:
			return e.lock_id < 0 or st.opened_locks.has(e.lock_id)
		BoardGraph.EdgeKind.DROP:
			return true
	return true

## A door opened (7): its road shows past the lock.
func on_lock_opened(lock_id: int) -> void:
	var g := _graph()
	var e: BoardGraph.BoardEdge = g.edges[int(g.lock(lock_id)["edge"])]
	for sid in e.spaces:
		_reveal_space(sid, true)
	reveal_around(RunState.board.space)

## A shortcut / the lift opened: both mouths and the passage clear (7.2 "fog clears along both ends").
func on_passage_opened(e: BoardGraph.BoardEdge) -> void:
	var g := _graph()
	for sid in e.spaces:
		_reveal_space(sid, true)
	reveal_around(g.room_space[e.a])
	reveal_around(g.room_space[e.b])

func on_hidden_found(e: BoardGraph.BoardEdge) -> void:
	for sid in e.spaces:
		_reveal_space(sid, true)
	reveal_around(RunState.board.space)

## One figure per live actor: a rival is a token in its colour with its name over it, a wandering band a squat dark block. Shown only on
## spaces the party has revealed (fogged actors are hidden, 13).
func _sync_actors() -> void:
	var st: BoardState = RunState.board
	for a in st.actors:
		var fig: Node3D = _figures.get(a.id)
		if a.out:
			if fig != null:
				fig.queue_free()
				_figures.erase(a.id)
			continue
		if fig == null:
			fig = _make_figure(a)
			_figures[a.id] = fig
		fig.position = _actor_pos(a, a.space)
		fig.visible = _fog_off or st.revealed_spaces.has(a.space)

func _actor_pos(a: RefCounted, sid: int) -> Vector3:
	# Side by side with the party when sharing a space, so neither hides the other.
	var off := Vector3(0.45, 0.0, 0.0) if sid == RunState.board.space else Vector3.ZERO
	return _space_pos(sid) + off

func _make_figure(a: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.name = "Actor_%d" % a.id
	add_child(root)
	var body := MeshInstance3D.new()
	var box := BoxMesh.new()
	var rival: bool = a.kind == BoardActor.RIVAL
	box.size = Vector3(FIGURE_SIZE, FIGURE_SIZE * (1.0 if rival else 0.6), FIGURE_SIZE) if rival else Vector3(FIGURE_SIZE * 1.4, FIGURE_SIZE * 0.6, FIGURE_SIZE * 1.4)
	body.mesh = box
	body.material_override = _flat_material(a.color)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(body)
	var label := Label3D.new()
	label.text = a.name if rival else "!"
	label.font = HudTheme.default_font
	label.font_size = LABEL_FONT_SIZE
	label.pixel_size = LABEL_PIXEL_SIZE
	label.modulate = a.color.darkened(0.3) if rival else Palette.HP_RED
	label.outline_size = 0
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	label.position = Vector3(0.0, 0.7, 0.0)
	root.add_child(label)
	var pick := StaticBody3D.new()
	pick.set_meta("actor_id", a.id)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.8, 1.0, 0.8)
	cs.shape = shape
	pick.add_child(cs)
	root.add_child(pick)
	return root

## The AI phase on screen (10.2): a move that passes a revealed space within NEAR_SPACES of the party is walked out space by space, the
## rest jump straight to where they ended. Any key skips the animation (the walk finishes at once).
func play_ai(moves: Array) -> void:
	var st: BoardState = RunState.board
	var near := _near_spaces(st.space, BoardTuning.NEAR_SPACES)
	_ai_skip = false
	for mv: Dictionary in moves:
		var a = st.actor(int(mv["id"]))
		if a == null:
			continue
		var fig: Node3D = _figures.get(a.id)
		if fig == null and not a.out:
			fig = _make_figure(a)
			_figures[a.id] = fig
		if fig == null:
			continue
		var path: Array = mv["path"]
		var seen := false
		for sid: int in path:
			if near.has(sid) and (st.revealed_spaces.has(sid) or _fog_off):
				seen = true
				break
		if seen and not _ai_skip and path.size() > 1:
			fig.visible = true
			_follow(_space_pos(path[0]), 0.25)
			for i in range(1, path.size()):
				if _ai_skip:
					break
				var t := create_tween()
				t.tween_property(fig, "position", _actor_pos(a, path[i]), BoardTuning.AI_STEP_TIME)
				fig.visible = _fog_off or st.revealed_spaces.has(path[i])
				await t.finished
	_sync_actors()
	if _rival_debug != null:
		_rival_debug.refresh()
	focus_token()

var _ai_skip := false

func _unhandled_key_input(event: InputEvent) -> void:
	if _is_board() and event.is_pressed():
		_ai_skip = true

## Spaces within `n` steps of `sid` over any link.
func _near_spaces(sid: int, n: int) -> Dictionary:
	var g := _graph()
	var seen := {sid: true}
	var frontier: Array[int] = [sid]
	for k in n:
		var nxt: Array[int] = []
		for c in frontier:
			for o in g.neighbours(c):
				if not seen.has(o):
					seen[o] = true
					nxt.append(o)
		frontier = nxt
	return seen

## Round summary panel (10.2): what the party could see happen, the fog's version of the rest. Top right, under the seed plate.
func show_summary(lines: Array) -> void:
	var st: BoardState = RunState.board
	if _summary_panel == null:
		_summary_panel = PanelContainer.new()
		_summary_panel.theme = HudTheme
		_summary_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_summary_panel.add_theme_stylebox_override("panel", HudStyle.frame())
		_summary_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_summary_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		top_bar.get_parent().add_child(_summary_panel)
		var box := VBoxContainer.new()
		box.name = "Box"
		_summary_panel.add_child(box)
	var box := _summary_panel.get_node("Box") as VBoxContainer
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var shown := PackedStringArray()
	for l: Dictionary in lines:
		var sid: int = l["space"]
		var text: String = l["text"] if (_fog_off or st.revealed_spaces.has(sid)) else String(l["fog"])
		if text != "" and not shown.has(text):
			shown.append(text)
	var title := Label.new()
	title.text = "ROUND %d" % st.round
	title.theme_type_variation = &"TitleLabel"
	box.add_child(title)
	if shown.is_empty():
		shown.append("All quiet on the roads you can see.")
	for t in shown:
		var lab := Label.new()
		lab.text = t
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lab.custom_minimum_size.x = SUMMARY_WIDTH
		box.add_child(lab)
	_summary_panel.position = Vector2(get_viewport().get_visible_rect().size.x - SUMMARY_WIDTH - 40.0, top_bar.position.y + top_bar.size.y + 56.0)
	_summary_panel.reset_size()
	_summary_panel.position.x = get_viewport().get_visible_rect().size.x - _summary_panel.size.x - 16.0



## Prebuild: the exploration world from this build (the board spaces _setup_board made or kept, the routed roads, the castle, the
## regions), unless one is already loaded / cached for the seed; then back to the exploration scene, the island kept for M.
func _finish_prebuild() -> void:
	RunState.remove_meta(&"prebuild")
	RunState.remove_meta(&"overview")
	var compare := OS.get_environment("EXPLORE_PREBUILD_COMPARE") != "" and RunState.explore_world != null
	if RunState.explore_world == null or compare:
		var by_key := {}
		for road in _paths.roads:
			by_key[Vector2i(int(road["from_id"]), int(road["to_id"]))] = road
		var pipe := {"graph": map, "terrain": _terrain, "castle": _castle, "roads": by_key,
				"gates": RoadSegmentsScript.castle_forced(_castle, _terrain.x0, _terrain.z0)}
		var w = ExploreWorldScript.build(pipe, RunState.seed)
		if compare:
			# Debug: the world from this island must equal the cached (explore_pipeline.gd) one, location for location.
			print("explore: prebuild compare: %s" % ("SAME" if w.content_hash() == RunState.explore_world.content_hash() else "DIFFERENT"))
			_detach_terrain()
			RunFlow.go("explore")
			return
		var broken := 0
		for line: String in w.problems:
			print(line)
			if not line.begins_with("explore: fallback"):
				broken += 1
		if broken == 0:
			w.save_cache()
		RunState.explore_world = w
		print("explore: world built from the island for seed %d (%d locations)" % [RunState.seed, w.locations.size()])
	_detach_terrain()
	RunFlow.go("explore")
