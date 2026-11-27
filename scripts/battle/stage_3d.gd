extends Node3D
## The 3D world only: terrain, unit sprites, highlights, camera rig, light, tilt-shift.
## No rules and no UI. battle_view.gd feeds it a Grid and Units and tells it what to show.

const Grid = preload("res://scripts/battle/grid.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const TerrainTiles = preload("res://scripts/battle/terrain_tiles.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const FIRE_MOUND_SHADER := preload("res://shaders/fire_mound.gdshader")
const FIRE_MOUND_OUTLINE_SHADER := preload("res://shaders/fire_mound_outline.gdshader")
const WATER_SURFACE_SHADER := preload("res://shaders/water_surface.gdshader")
## Water ground: a sheet of voxel columns that fills the tile (so a pool of tiles is one sheet), drawn the way burning ground is,
## with no painted tile. Its look and motion are shaders/water_surface.gdshader's; the colours are Torrent's water (CombatDirector's
## WATER_DEEP and WATER_COLOR), one step brighter at the crest and kept under the paper step of the watercolor pass.
const POOL_COLUMNS := 8                      # columns along a tile's side
const POOL_TROUGH := Color(0.10, 0.34, 0.85)
const POOL_LOW := Color(0.17, 0.47, 0.93)
const POOL_HIGH := Color(0.25, 0.60, 1.0)
const POOL_CREST := Color(0.40, 0.74, 1.0)
## A unit standing in water: the sheet on its tile sinks to this share of its height (the unit's blob shadow lies just over the ground).
const POOL_UNDER_UNIT := 0.2
## Burning ground: low mounds of the attacks' own flame cubes round the tile's edge (voxels, solid), with more of those cubes
## licking up off them on a gentle loop (CombatDirector._make_flame's, slower). The middle stays clear for a unit standing in
## the fire. No flat ground tile: the watercolor pass turns a painted red to pink, lilac or a pale patch on grass.
## Owner, 2026-11-15: 3D like voxels, but it must look like the effects; earlier voxel slabs and tongues did not.
## The mounds: [x, z on the tile, height in cubes]. Each tile turns them a quarter so a wall of fire does not look stamped.
## Each mound is a cluster, not a column (owner, 2026-11-15: single-cube pillars read as a fence of posts): a base 3 or 4
## cubes wide, 1 or 2 above it, a single tip, each level leaning a little outward. [x, z on the tile, height in levels,
## which base shape]. Loose ember cubes lie between them, so the ring reads as one burning band with gaps.
const FIRE_MOUNDS := [
	[-0.32, -0.3, 3, 0], [0.04, -0.34, 2, 1], [0.33, -0.28, 3, 2], [0.34, 0.06, 2, 0],
	[0.3, 0.32, 3, 1], [-0.02, 0.34, 2, 2], [-0.32, 0.3, 3, 0], [-0.35, 0.0, 2, 1],
]
## The base shapes, in cubes from the mound's centre; the level above uses FIRE_MID.
const FIRE_BASES := [
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0)],
]
const FIRE_MID := [Vector2i(0, 0), Vector2i(1, 0)]
const FIRE_LEAN := 0.35   # outward, in cubes per level
const FIRE_EMBERS := [[-0.16, -0.38], [0.2, -0.36], [0.38, -0.12], [0.38, 0.2], [0.14, 0.38], [-0.18, 0.37], [-0.38, 0.16], [-0.38, -0.15]]
## Fire's colours, one set for the attacks' flames (CombatDirector._make_flame) and burning ground, so the two match: yellow
## at the hot end, then orange, red, and a dark red going out.
const FLAME_YELLOW := Color(1.0, 0.75, 0.1)
const FLAME_ORANGE := Color(1.0, 0.55, 0.05)
const FLAME_RED := Color(1.0, 0.42, 0.08)
const FLAME_EMBER := Color(0.7, 0.08, 0.02)
## The mound cubes' colours by level, base first; the cube on top this beat is yellow (fire_mound.gdshader's tip_color).
const FIRE_MOUND_COLORS := [FLAME_EMBER, FLAME_RED, FLAME_ORANGE]
const FIRE_EDGE := 0.34        # how far from the middle the flames stand
const FIRE_POINTS := 14        # where they lick up from, round the edge
const FIRE_CUBE := 0.07        # the mounds' cube: smaller than the attack's 0.1, burning ground sits under everything
## The cubes rising off the mounds: bigger than the mounds' and shrinking less, or in flight they are a pixel or two and their
## outline is lost (owner, 2026-11-15).
const FIRE_SPARK_CUBE := 0.09
## The shadow under burning ground: the units' blob tint (WATERCOLOR_BLOB_TINT), a soft square under the whole fire.
const FIRE_SHADOW_ALPHA := 0.45
## The flame cubes' outline: an inverted hull in the ink's brown (gbc_ink.gdshader). It goes before its cube does: a fading
## cube's outline, left on its own, read as a dark grey square.
const FIRE_OUTLINE_CODE := """shader_type spatial;
render_mode unshaded, cull_front, blend_mix, shadows_disabled;
void vertex() { VERTEX += NORMAL * 0.032; }   // as thick as the ink pass's line: thinner is lost in the watercolor pass
void fragment() { ALBEDO = vec3(0.271, 0.231, 0.184); ALPHA = step(0.5, COLOR.a); }
"""
## A unit standing in fire: its tile's flames squash to this share of their height, so the unit stays in full view.
const FIRE_UNDER_UNIT := 0.6

# --- Coordinates -------------------------------------------------------------
const STEP := 0.5            # world units per height level (the one place this lives)
const WALL_LEVEL := 2        # walls are stored and drawn two levels high
const NO_CELL := Vector2i(-99, -99)
const BASE_DEPTH := STEP     # blocks reach this far below y = 0 so height-0 tiles have volume

# --- Terrain -----------------------------------------------------------------
## Block ids match GridMap items 0-4 in the map scenes. Which tile draws each one is decided in
## terrain_tiles.gd.
enum Block { H0, H1, H2, H3, WALL, H4, H5, H6 }

# --- Units -------------------------------------------------------------------
## One sprite pixel = one terrain texel (a 16 px tile is 1 world unit), so characters and ground share
## the same pixel density. Which character draws which unit is in unit_sprites.gd.
const PIXEL_SIZE := 1.0 / 16.0
const HOP_TIME := 0.09       # whole step, must stay <= 0.1 s
const HOP_HEIGHT := 0.12
## A Jump (a unit carrying the &"jump" meta when it moves): a crouch, a high arc, a landing squash. Shapes are (x, y).
const JUMP_CROUCH := 0.07
const JUMP_TIME := 0.32
const JUMP_LAND := 0.1
const JUMP_HEIGHT := 0.85          # over the higher of the two tiles
const JUMP_CROUCH_SHAPE := Vector2(1.18, 0.78)
const JUMP_AIR_SHAPE := Vector2(0.88, 1.14)
## A Dash (the &"sprint" meta: steps left): low, long and leaning into the run, then a skid that rocks back on the last step.
const SPRINT_HOP := 0.08
const SPRINT_SKID := 0.14
const SPRINT_BOB := 0.07
const SPRINT_LEAN := 0.3           # radians about the feet, toward where it runs on screen
const SPRINT_SHAPE := Vector2(1.08, 0.9)
const SPRINT_SKID_SHAPE := Vector2(1.18, 0.84)
var _leaning := {}                 # units a sprint left posed
## A hop never advances by more than this per rendered frame, so it always spans at least three frames. A long frame
## (clearing the blue tiles on the first step of a walk) used to swallow a whole hop and the unit skipped a tile.
const HOP_MAX_DT := HOP_TIME / 3.0
const ARRIVE_GRACE := 0.12   # after the last hop, how long before the unit goes back to its standing frame
const BLOB_SIZE := 0.8
const BLOB_LIFT := 0.05   # above the painted ground of an exploration scene (ground_paint.gd LIFT)
const HIGHLIGHT_SIZE := 0.94
const HIGHLIGHT_LIFT := 0.05
## Grounds (water, fire, ice...) lie over the ground paint (GroundPaint.LIFT 0.03) and under the highlights: lower, the paint hid them.
const SURFACE_LIFT := 0.04
const RING_BAR := 0.09             # the hover ring's bars: how wide and how tall
const RING_HEIGHT := 0.14
const RING_COLOR := Color("453b2f")      # ink brown with a white rim, as the move arrow (owner, 2026-11-27)
const RING_RIM := 0.035                  # the white showing each side of the bars
## The face-off's source rings (a hovered chip's cells): near-ink, the house outline, so the paper pass cannot wash them out
## (a bright gold went pale).
const SOURCE_RING_COLOR := Color(0.16, 0.12, 0.09)
const ARROW_LIFT := 0.1
const ARROW_WIDTH := 0.16
const ARROW_HEAD := 0.46
const ARROW_HEAD_LENGTH := 0.3     # back from the last tile's centre
const ARROW_TIP := 0.18            # past it
const ARROW_START_GAP := 0.3       # clear of the unit's feet
const ARROW_EDGE := 0.04           # a white rim round a dark arrow (owner, 2026-11-27), so it reads on any ground
const ARROW_EDGE_DROP := 0.01
const ARROW_COLOR := Color("453b2f")   # the ink brown, which the watercolor pass keeps as it is
const ARROW_EDGE_COLOR := Color.WHITE

# --- Camera ------------------------------------------------------------------
const CAM_FOV := 30.0
const CAM_PITCH := -40.0
const CAM_START_YAW := 45.0   # the run map's view
## The battle and exploration view is square to the grid (owner, 2026-11-27: the sprites are drawn four ways), W / S tilt it.
const VIEW_YAW := 0.0
const TILT_MIN := 30.0
const TILT_MAX := 75.0
const TILT_STEP := 2.0
## How a sprite follows the tilt (the model preview's, owner 2026-11-27): it leans back about its feet by the tilt times the
## way from TILT_MIN to TILT_MAX, its picture slides toward the camera by up to SLIDE_MAX tiles, and it grows to ZOOM_GROW
## at the farthest zoom.
const SLIDE_MAX := 0.45
const ZOOM_GROW := 1.25
# Over the ground paint, the preview tiles and the blob shadow. Lower, they hid the art's lowest rows but not the unit mask
# (it draws no paint), so raw, unwashed ground showed there as a lime strip (owner, 2026-11-27).
const POSE_LIFT := BLOB_LIFT + 0.01
const CAM_MIN_DIST := 12.0
const CAM_MAX_DIST := 60.0
const CAM_YAW_TIME := 0.18
## Exploration's starting zoom: one distance for every location, so entering a scene never changes the view.
const CAM_EXPLORE_DIST := 38.0
## How far past the camera's focus the sun's shadows reach: the far side of the largest scene, past the shadow's fade-out.
const SHADOW_REACH := 40.0
const ZOOM_FACTOR := 0.9
const PIVOT_HEIGHT := 0.5
const CAM_FOCUS_MIN_DIST := 8.0   # combat push-in never gets closer than this
const SHAKE_REFERENCE_DIST := 30.0  # shake strengths are tuned at this distance and scale with it
const CAM_EDGE_MARGIN := 3.0   # tiles the camera centre may stay inside the map edge (0 = can reach the edge)

# --- PS1 look (3D world only; the UI sits on a higher layer and stays sharp) --
## The 3D picture is point-sampled down to this many rows, so every edge is a hard stair-step like a
## PS1 frame buffer. Lower = chunkier (180 very rough, 240 classic, 360 mild). 0 turns the look off.
const PS1_HEIGHT := 340.0
## Colour steps per channel (32 = the PS1's 15-bit colour). 256 = no banding.
const PS1_COLOR_LEVELS := 32.0
## 0..1 strength of the ordered dither that hides the banding (the PS1 dither pattern).
const PS1_DITHER := 0.5
## Unit sprites skip the PS1 filter and stay at full resolution. Needs a hidden second render of the
## scene (a flat white/black mask of the units); set false to filter everything again.
const PS1_UNITS_SHARP := true
## Shows the mask instead of the game, to check it lines up with the units (white = unit).
const PS1_DEBUG_MASK := false
## The mask is drawn on visual layer 2 by its own camera; the main camera only sees layer 1.
const MAIN_LAYER_BIT := 1
const MASK_LAYER_BIT := 2
## The mask is rendered at this fraction of the window size. 0.5 = a quarter of the pixels; edges of the
## full-resolution unit cut-out move by at most 1 px at 1080p. Set 1.0 for the old pixel-exact mask.
const MASK_SCALE := 0.5
## Unit sprites sit on their own visual layer (4). The sun ignores that layer, so terrain shadows and the
## sun's direction can no longer darken a unit when the camera turns. Instead a light that rides on the
## camera lights units, so they look the same from all four angles.
const SPRITE_LAYER_BIT := 4
const SPRITE_LIGHT_ENERGY := 0.7
## GBC watercolor look: shaders/gbc_watercolor.gdshader and gbc_ink.gdshader replace the PS1 and tilt-shift pass. False = the old look.
const WATERCOLOR := true
const WATERCOLOR_SHADER := preload("res://shaders/gbc_watercolor.gdshader")
const GbcInk := preload("res://scripts/battle/gbc_ink.gd")
const BuildPlan = preload("res://scripts/run/build_plan.gd")
const RoomView = preload("res://scripts/explore/room_view.gd")
var _mesh_library: MeshLibrary
const PAPER_COLOR := Color("f5eed1")
## Behind the land: the ink brown, which the watercolor pass keeps as it is. With it, the land and the scenery are outlined in
## white, widths in screen pixels at 1080 rows (owner, 2026-11-27: the model preview's look in the game).
const BACKDROP := Color("453b2f")
const LINE_TILE_PX := 5.0
const LINE_PROP_PX := 3.0
const LINE_UNIT_PX := 3.0
var _effect_map: ImageTexture   # which cells carry a ground effect and at what level: no outline there (gbc_ink.gdshader)
## One white light for sun and ambient: the filter reads a material from its hue, so a face out of the sun must keep the hue it has in the sun.
const WATERCOLOR_LIGHT := Color.WHITE
const WATERCOLOR_AMBIENT_ENERGY := 0.27
const WATERCOLOR_BLOB_TINT := Color("453b2f")   # the shadow under a unit: warm ink, never black

const TILT_SHIFT_SHADER := """
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float focus_center = 0.52;      // screen-space y of the sharp band (0 top, 1 bottom)
uniform float focus_half_height = 0.16; // half the band's height
uniform float falloff = 0.30;           // distance past the band until full blur
uniform float max_blur_px = 2.5;
uniform float ps1_height = 360.0;        // rows of the fake low-res frame buffer; 0 = off
uniform float color_levels = 32.0;       // colour steps per channel
uniform float dither_strength = 1.0;
uniform sampler2D unit_mask : filter_nearest, repeat_disable;   // white where a unit is visible
uniform bool use_unit_mask = false;
uniform bool debug_mask = false;

// 4x4 ordered (Bayer) dither, the pattern the PS1 GPU used.
const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0);

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 low_cell = vec2(0.0);
	bool pixelate = ps1_height > 0.0;
	if (pixelate && use_unit_mask && textureLod(unit_mask, SCREEN_UV, 0.0).r > 0.5) {
		pixelate = false;   // this pixel belongs to a unit: leave it at full resolution
	}
	if (pixelate) {
		// Snap to the centre of a low-res pixel: hard, aliased stair-steps, no smoothing.
		float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
		vec2 res = vec2(ps1_height * aspect, ps1_height);
		low_cell = floor(uv * res);
		uv = (low_cell + 0.5) / res;
		// The snapped sample point landed on a unit: use this pixel's own colour instead, so
		// unit colours do not leak into a fringe of chunky blocks around the unit.
		if (use_unit_mask && textureLod(unit_mask, uv, 0.0).r > 0.5) {
			pixelate = false;
			uv = SCREEN_UV;
		}
	}
	float away = max(abs(uv.y - focus_center) - focus_half_height, 0.0);
	float amount = smoothstep(0.0, falloff, away);
	vec3 col;
	if (amount < 0.02) {
		// In the sharp band: one tap instead of 25 (most of the screen on a typical view).
		col = textureLod(screen_tex, uv, 0.0).rgb;
	} else {
		// 3x3 Gaussian-ish kernel at a wider step. The picture is posterised to ps1_height rows right
		// after, so the missing taps are not visible.
		vec2 step_uv = SCREEN_PIXEL_SIZE * max_blur_px * amount * 1.75;
		vec3 sum = textureLod(screen_tex, uv, 0.0).rgb * 4.0;
		sum += textureLod(screen_tex, uv + vec2(step_uv.x, 0.0), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv - vec2(step_uv.x, 0.0), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv + vec2(0.0, step_uv.y), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv - vec2(0.0, step_uv.y), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv + step_uv, 0.0).rgb;
		sum += textureLod(screen_tex, uv - step_uv, 0.0).rgb;
		sum += textureLod(screen_tex, uv + vec2(step_uv.x, -step_uv.y), 0.0).rgb;
		sum += textureLod(screen_tex, uv + vec2(-step_uv.x, step_uv.y), 0.0).rgb;
		col = sum / 16.0;
	}
	if (pixelate) {
		ivec2 c = ivec2(low_cell) % 4;
		float d = (BAYER[c.y * 4 + c.x] + 0.5) / 16.0 - 0.5;   // -0.5 .. 0.5
		float steps = max(color_levels - 1.0, 1.0);
		col = floor(col * steps + 0.5 + d * dither_strength) / steps;
	}
	if (debug_mask) {
		col = vec3(textureLod(unit_mask, SCREEN_UV, 0.0).r);
	}
	COLOR = vec4(col, 1.0);
}
"""

var camera: Camera3D
## Rooms (docs/decisions/2026-11-14-seamless-world.md): each room's ground, props, shadows and painted layers live under a
## RoomView. These names read the active room, so battle and exploration code use them as before.
var rooms_root: Node3D
var active_room: RoomView
var terrain: GridMap:
	get: return active_room.terrain if active_room != null else null
## Unbounded on purpose (45, 135, 225 ...) so the tween never takes the long way round.
var yaw_degrees := VIEW_YAW:
	set(value):
		yaw_degrees = value
		if _rig != null:
			_rig.rotation_degrees.y = value
			_snap_camera()   # the yaw tween runs after _process: the turned rig's axes need a fresh snap this frame
var yaw_target := VIEW_YAW
static var _kept_tilt := -CAM_PITCH
## Degrees the camera looks down from level.
var tilt := _kept_tilt:
	set(value):
		tilt = clampf(value, TILT_MIN, TILT_MAX)
		_kept_tilt = tilt
		if _rig != null:
			_rig.rotation_degrees.x = -tilt
			_snap_camera()
var _poses := {}   # unit -> the node between its holder and its sprite that leans, slides and grows
var _rims := {}    # unit -> the sprite drawing its white outline
## Exploration's turn and zoom between locations (each location is a new scene). A negative distance = nothing kept yet.
static var _kept_yaw := VIEW_YAW
static var _kept_distance := -1.0

var _sun: DirectionalLight3D
var _rig: Node3D
var _map_size := Vector2i.ZERO
var _rig_home := Vector3.ZERO     # where the rig rests when no combat focus is active
var _cam_tween: Tween
var _shake_tween: Tween
var _distance := 30.0
var _grid: Grid
var _yaw_tween: Tween
var _holders: Dictionary = {}   # Unit -> Node3D at the tile top
var _sprites: Dictionary = {}   # Unit -> Sprite3D
var _labels: Dictionary = {}    # Unit -> Label3D
var _hop: Dictionary = {}       # Unit -> {"from": Vector3, "to": Vector3, "t": float} the hop being played
var _hop_queue: Dictionary = {} # Unit -> Array[Vector3] hops still waiting (one per step the game has taken)
var _stand_in: Dictionary = {}  # Unit -> seconds until the unit goes back to its standing frame
var _file_names: Dictionary = {}   # Unit -> unit .tres file name (key into UnitSprites.CHARACTERS)
var _frame_h: Dictionary = {}   # Unit -> height of the sprite frame in world units
var _body_h: Dictionary = {}    # Unit -> height of the drawn character in world units
var _facing: Dictionary = {}    # Unit -> Vector2 world x/z direction it looks in (none = shows the front)
var _step_frame: Dictionary = {}   # Unit -> frame currently shown (0..2)
var _step_parity: Dictionary = {}  # Unit -> which walking step comes next
var _shown_rect: Dictionary = {}   # Unit -> Rect2 currently on the sprite (skip redundant updates)
var _placeholders: Dictionary = {}  # Unit.Side -> ImageTexture
var _blob_mesh: PlaneMesh
var _mask_vp: SubViewport          # hidden render of the units (white) over the terrain (black)
var _mask_cam: Camera3D
var _mask_terrain: Node3D          # black, unlit copy of the terrain on the mask layer
var _mask_black: StandardMaterial3D
var _mask_meshes: Dictionary = {}  # block id -> BoxMesh
var _proxies: Dictionary = {}      # Unit -> white silhouette Sprite3D on the mask layer
var _silhouettes: Dictionary = {}  # Texture2D -> ImageTexture (all opaque pixels white)
var _ps1_mat: ShaderMaterial
var _last_cam_z := Vector3.INF
const SURFACE_LOOK := {&"water": [Color(0.15, 0.45, 0.95), 0], &"fire": [Color(1.0, 0.45, 0.05), 1], &"oil": [Color(0.3, 0.1, 0.4), 2],
		&"ice": [Color(0.7, 0.95, 1.0), 3], &"smoke": [Color(0.75, 0.75, 0.75), 4], &"brambles": [Color(0.33, 0.42, 0.2), 5], &"rubble": [Color(0.5, 0.38, 0.25), 6], &"crystal": [Color(0.55, 0.9, 1.0), 3],
		# The channeled grounds of the archetype skills (2026-11-11 / 12)
		&"grove": [Color(0.45, 0.9, 0.35), 4], &"light": [Color(1.0, 0.95, 0.55), 0],
		&"stone": [Color(0.58, 0.55, 0.5), 3],
		&"raised": [Color(0.7, 0.55, 0.35), 6], &"tremor": [Color(0.8, 0.6, 0.35), 4], &"fault": [Color(0.55, 0.45, 0.6), 4], &"worked": [Color(0.42, 0.32, 0.22), 3],
		&"knock": [Color(0.75, 0.5, 0.25), 1], &"tunnel": [Color(0.15, 0.12, 0.1), 2], &"shove": [Color(0.6, 0.55, 0.45), 0]}
## Grounds that stand above the map (Tuning.SURFACE_HEIGHT > 0) get an earth column under their overlay.
const COLUMN_COLOR := Color(0.5, 0.42, 0.32)
const STONE_COLUMN := Color(0.55, 0.53, 0.5)   # Stone Wall's block
const RAISED_TURF := Color(0.55, 0.72, 0.36)   # Raise Ground's top: the map's grass, so it reads as ground and not a wall
const SMOKE_GREY := Color(0.3, 0.27, 0.25)   # owner, 2026-11-16: the casts' smoke colour (CombatDirector._make_smoke), dark charcoal
const SMOKE_DARK := Color(0.25, 0.23, 0.22)   # and what it fades to
var _column_kind := {}   # cell -> the ground its column lifts
const DOWN_TINT := Color(0.45, 0.45, 0.55)
var _down := {}
var _surface_root: Node3D
var _surface_pool: Array[MeshInstance3D] = []
var _columns := {}   # cell -> the earth column standing there (raised ground, stone)
const COLUMN_TIME := 0.3   # a column rises, slides one tile or sinks in this long
var _surface_materials := {}
var _embers := {}   # burning cell -> its fire: voxel flames and an ember emitter, under one Node3D
var _fire_material: StandardMaterial3D = null
var _fire_mounds: MultiMesh = null
var _fire_shadow: PlaneMesh = null
var _fire_mound_material: ShaderMaterial = null
var _pools := {}   # watered cell -> its sheet of voxel columns, under one Node3D
var _drained: Array[Node3D] = []   # sheets whose water is gone, sinking out of the ground
var _pool_columns: MultiMesh = null
var _pool_material: ShaderMaterial = null
var _ground_label: Label3D
var _highlight_mesh: PlaneMesh
var _highlight_root: Node3D
var _highlight_pool: Array[MeshInstance3D] = []
var _props_root: Node3D:
	get: return active_room.props_root if active_room != null else null
var _prop_shadows_root: Node3D:
	get: return active_room.shadows_root if active_room != null else null
var _tile_layers_root: Node3D:
	get: return active_room.layers_root if active_room != null else null
var _cast_label_pool: Array[Label3D] = []

func _ready() -> void:
	_build_light_and_environment()
	_build_terrain_node()
	_build_camera_rig()
	_build_shared_meshes()
	_highlight_root = Node3D.new()
	_highlight_root.name = "Highlights"
	add_child(_highlight_root)
	if PS1_UNITS_SHARP and PS1_HEIGHT > 0.0:
		_build_unit_mask()
		_outline_by_kind()
	_build_tilt_shift()

## The ink pass draws by what a pixel is, as the unit mask says: black = land, green = scenery (synty_prop.gd), else units.
func _outline_by_kind() -> void:
	var ink := camera.get_node_or_null("GbcInk") as MeshInstance3D
	if ink == null or _mask_vp == null:
		return
	var mat := ink.material_override as ShaderMaterial
	mat.set_shader_parameter("by_kind", true)
	mat.set_shader_parameter("unit_mask", _mask_vp.get_texture())
	var fit := func() -> void:
		var k := get_viewport().get_visible_rect().size.y * get_viewport().get_final_transform().get_scale().y / 1080.0
		for line: Array in [["tile_px", LINE_TILE_PX], ["prop_px", LINE_PROP_PX], ["unit_px", LINE_UNIT_PX]]:
			mat.set_shader_parameter(line[0], maxf(roundf(float(line[1]) * k), 1.0))
	fit.call()
	var win := get_window()
	if win != null:
		win.size_changed.connect(fit)


## One texel a cell: red = a ground effect lies there, green = the cell's height level.
func _map_effects(surfaces: Dictionary) -> void:
	var ink := camera.get_node_or_null("GbcInk") as MeshInstance3D
	if ink == null or _grid == null:
		return
	var mat := ink.material_override as ShaderMaterial
	var size := Vector2i.ONE
	for c: Vector2i in surfaces:
		size = size.max(Grid.base(c) + Vector2i.ONE)
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RG8)
	for c: Vector2i in surfaces:
		var at := Grid.base(c)
		if at.x >= 0 and at.y >= 0 and _grid.has_tile(c):
			img.set_pixel(at.x, at.y, Color8(255, surface_level(_grid, c), 0))
	_effect_map = ImageTexture.create_from_image(img)
	mat.set_shader_parameter("effect_map", _effect_map)
	mat.set_shader_parameter("use_effect_map", not surfaces.is_empty())
	mat.set_shader_parameter("level_step", STEP)


func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_sync_unit_mask):
		RenderingServer.frame_pre_draw.disconnect(_sync_unit_mask)

func _process(delta: float) -> void:
	_advance_hops(minf(delta, HOP_MAX_DT), delta)
	_squash_fire_under_units(delta)
	_ease_pools(delta)
	_snap_camera()
	_pose_units()
	# The camera can be rotated at any time, so which side of a unit we see changes without the unit doing anything.
	# Only re-check when the camera has actually turned.
	if camera != null:
		var cam_z := camera.global_transform.basis.z
		if not cam_z.is_equal_approx(_last_cam_z):
			_last_cam_z = cam_z
			for u: Unit in _sprites.keys():
				_apply_frame(u)

# --- Coordinates and picking (static, no scene needed) -----------------------

static func cell_to_world(cell: Vector2i, level: int) -> Vector3:
	var at := Grid.base(cell)
	return Vector3(at.x, level * STEP, at.y)

## Height level of the surface you stand on / click: walls use their top at WALL_LEVEL.
static func surface_level(grid: Grid, cell: Vector2i) -> int:
	if grid.walls.has(cell):
		return WALL_LEVEL
	return grid.height_at(cell)

## Ray vs. the top plane of every cell. Nearest hit wins. Tile bounds are half-open so a ray
## on a shared edge belongs to exactly one tile. Holes are absent from grid.heights. Cells in `skip` are looked through
## (a faded deck with a unit under it).
static func pick_cell(ray_origin: Vector3, ray_dir: Vector3, grid: Grid, skip: Dictionary = {}) -> Vector2i:
	var best := NO_CELL
	var best_t := INF
	if absf(ray_dir.y) < 0.000001:
		return best
	for cell: Vector2i in grid.heights.keys():
		if skip.has(cell):
			continue
		var top_y := surface_level(grid, cell) * STEP
		var t := (top_y - ray_origin.y) / ray_dir.y
		if t < 0.0 or t >= best_t:
			continue
		var hit := ray_origin + ray_dir * t
		var at := Grid.base(cell)
		if hit.x >= at.x - 0.5 and hit.x < at.x + 0.5 and hit.z >= at.y - 0.5 and hit.z < at.y + 0.5:
			best_t = t
			best = cell
	return best

static func block_level(block: int) -> int:
	return TerrainTiles.level_of(block, WALL_LEVEL)

# --- Map ---------------------------------------------------------------------

func build_map(grid: Grid, size: Vector2i) -> void:
	fill_terrain(grid)
	adopt_grid(grid, size)
	_rig.position = Vector3((size.x - 1) * 0.5, PIVOT_HEIGHT, (size.y - 1) * 0.5)
	_rig_home = _rig.position
	_distance = clampf(maxf(size.x, size.y) * 1.8 + 4.0, CAM_MIN_DIST, CAM_MAX_DIST)
	camera.position = Vector3.ZERO
	cam_dist = _distance
	_fit_shadows()

## The active room's ground blocks from a grid (no camera, no stage state): a room built ahead of arrival uses this alone.
func fill_terrain(grid: Grid) -> void:
	terrain.clear()
	for cell: Vector2i in grid.heights.keys():
		if grid.bare.has(cell):
			continue
		if Grid.is_upper(cell):   # a deck with no model of its own: a slab one level thick at its height
			var at := Grid.base(cell)
			terrain.set_cell_item(Vector3i(at.x, grid.height_at(cell), at.y), TerrainTiles.DECK_BLOCK)
			continue
		var block: int = Block.WALL
		if not grid.walls.has(cell):
			block = TerrainTiles.block_of(grid.height_at(cell))
		terrain.set_cell_item(Vector3i(cell.x, 0, cell.y), block)

## The grid the stage reads (heights, the camera's bounds, the unit mask), without moving the camera.
func adopt_grid(grid: Grid, size: Vector2i) -> void:
	_grid = grid
	_map_size = size
	_build_mask_terrain(grid)

## Seamless world: while the party crosses between rooms the camera follows freely (no clamp to the room it left).
func free_camera() -> void:
	_map_size = Vector2i.ZERO

## Seamless world: the arrived room goes back to the origin. Rooms, the path, unit holders and the camera rig move together,
## so the picture does not change.
func shift_world(by: Vector3) -> void:
	for child in rooms_root.get_children():
		(child as Node3D).position += by
	for holder: Node3D in _holders.values():
		holder.position += by
	# Hops in flight and queued are world positions: they move too, so a unit mid-step carries on walking.
	for u: Unit in _hop.keys():
		_hop[u]["from"] = (_hop[u]["from"] as Vector3) + by
		_hop[u]["to"] = (_hop[u]["to"] as Vector3) + by
	for u: Unit in _hop_queue.keys():
		var queue: Array = _hop_queue[u]
		for i in queue.size():
			queue[i] = (queue[i] as Vector3) + by
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	_rig.position += by
	_rig_home += by

## Exploration: the same view as the last location, whatever this one's size (owner: the camera stays the same on entering).
func use_kept_view() -> void:
	_distance = _kept_distance if _kept_distance > 0.0 else CAM_EXPLORE_DIST
	cam_dist = _distance
	yaw_degrees = _kept_yaw
	yaw_target = _kept_yaw
	_kept_distance = _distance
	_fit_shadows()

## The sun only draws shadows within its max distance of the camera, so that distance must grow with the zoom. A fixed 40 left the
## ground shadowless once the camera stood further away than that.
func _fit_shadows() -> void:
	if _sun != null:
		_sun.directional_shadow_max_distance = _distance * _lens_k() + SHADOW_REACH

## Re-creates the decoration from the map scene (see MapLoader.MapResult.props) with its authored transform.
func build_props(props: Array) -> void:
	RoomView.clear(_props_root)
	for p: Dictionary in props:
		var node := (p["scene"] as PackedScene).instantiate() as Node3D
		if node == null:
			continue
		node.transform = p["xform"]
		_props_root.add_child(node)

## Scene build-in (docs/decisions/2026-11-14-scene-build-in.md): what rises or sinks, read live at the time of the call, so a
## unit that walked since its spawn sinks from where it stands. The active room decides what is a prop and what is a layer (RoomView.plan).
func collect_plan(origin: Vector3) -> BuildPlan:
	var holders: Array[Node3D] = []
	for holder: Node3D in _holders.values():
		holders.append(holder)
	return active_room.plan(origin, holders)

## Soft ground shadow under each GridProp (record key "drop_shadow"), shaped like its footprint. Same two
## tones as the units' blob (0.4 core, 0.2 edge) so props and units read as one style. One small texture
## and one flat quad per prop; the texture is rasterised from the footprint cells with a gaussian falloff
## so neighbouring cells merge into one shape instead of a row of discs.
const PROP_SHADOW_PX := 8          # texels per cell: chunky on purpose, like the unit blob
const PROP_SHADOW_SIGMA := 0.38    # falloff width around each footprint cell centre, in cells
const PROP_SHADOW_CORE := 0.45
const PROP_SHADOW_EDGE := 0.10

func build_prop_shadows(grid_props: Array, grid: Grid) -> void:
	RoomView.clear(_prop_shadows_root)
	for rec: Dictionary in grid_props:
		if not bool(rec.get("drop_shadow", false)):
			continue
		var cells: Array = rec["cells"]
		if cells.is_empty():
			continue
		var lo: Vector2i = cells[0]
		var hi: Vector2i = cells[0]
		var top := -INF
		for c: Vector2i in cells:
			lo = lo.min(c)
			hi = hi.max(c)
			top = maxf(top, cell_to_world(c, surface_level(grid, c)).y)
		# One empty cell of margin all round, so the soft edge has room.
		var span := hi - lo + Vector2i(3, 3)
		var quad := MeshInstance3D.new()
		quad.name = "Shadow_%s" % String(rec["name"])
		quad.mesh = _prop_shadow_mesh(span, _prop_shadow_texture(cells, lo, span))
		quad.position = Vector3(lo.x + span.x * 0.5 - 1.5, top + BLOB_LIFT, lo.y + span.y * 0.5 - 1.5)
		quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_prop_shadows_root.add_child(quad)

func _prop_shadow_texture(cells: Array, lo: Vector2i, span: Vector2i) -> ImageTexture:
	var px := PROP_SHADOW_PX
	var img := Image.create(span.x * px, span.y * px, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var two_sigma_sq := 2.0 * PROP_SHADOW_SIGMA * PROP_SHADOW_SIGMA
	for ix in img.get_width():
		for iy in img.get_height():
			# Pixel centre in grid-cell units (a cell's centre is its integer coordinate).
			var p := Vector2((ix + 0.5) / px - 1.5 + lo.x, (iy + 0.5) / px - 1.5 + lo.y)
			var density := 0.0
			for c: Vector2i in cells:
				var d2 := p.distance_squared_to(Vector2(c))
				if d2 < 4.0:
					density += exp(-d2 / two_sigma_sq)
			if density >= PROP_SHADOW_CORE:
				img.set_pixel(ix, iy, Color(0, 0, 0, 0.4))
			elif density >= PROP_SHADOW_EDGE:
				img.set_pixel(ix, iy, Color(0, 0, 0, 0.2))
	return ImageTexture.create_from_image(img)

## A flat quad centred on its node, with explicit UVs so the image maps x -> columns, z -> rows.
func _prop_shadow_mesh(span: Vector2i, tex: Texture2D) -> ArrayMesh:
	var hx := span.x * 0.5
	var hz := span.y * 0.5
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(-hx, 0, -hz), Vector3(hx, 0, -hz), Vector3(hx, 0, hz), Vector3(-hx, 0, hz)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mesh.surface_set_material(0, mat)
	return mesh

## TileMapLayer3D nodes painted in the map scene. The map scene is freed after loading (see MapLoader), so
## this instances it again and keeps only the TileMapLayer3D nodes. They rebuild their own meshes in _ready.
## Their shaders are unshaded, so sun, ambient light and shadows do not change their colour.
func build_tile_layers(scene_path: String) -> void:
	RoomView.clear(_tile_layers_root)
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return
	var root := packed.instantiate()
	for child in root.get_children():
		var script := child.get_script() as Script
		if script == null or not script.resource_path.ends_with("tilemap_layer_3d.gd"):
			continue
		root.remove_child(child)
		_tile_layers_root.add_child(child)
	root.free()

func _build_terrain_node() -> void:
	rooms_root = Node3D.new()
	rooms_root.name = "Rooms"
	add_child(rooms_root)
	_mesh_library = _build_mesh_library()
	set_active_room(new_room())

## A new, empty room under Rooms (not active). Exploration builds the next room into one while the current one stands.
func new_room() -> RoomView:
	var room := RoomView.new()
	room.name = "Room"
	rooms_root.add_child(room)
	room.setup(_mesh_library, Vector3(1.0, STEP, 1.0))
	return room

func set_active_room(room: RoomView) -> void:
	active_room = room

## Tileset-textured blocks, from -BASE_DEPTH up to their top. Built by terrain_tiles.gd, which is
## also what data/maps/tile_library.tres is baked from, so the editor and the battle match.
func _build_mesh_library() -> MeshLibrary:
	return TerrainTiles.build_library(STEP, BASE_DEPTH, WALL_LEVEL)

# --- Units -------------------------------------------------------------------

func add_unit(u: Unit) -> void:
	var file_name := u.data.resource_path.get_file().get_basename()
	var tex := _unit_texture(u, file_name)
	var animated := UnitSprites.sheet_for(file_name) != null
	var frame_px := UnitSprites.FRAME if animated else tex.get_height()
	var textures: Array = UnitSprites.outlined(tex) if animated else []
	if animated:
		tex = textures[0]
	var sprite_h := frame_px * PIXEL_SIZE
	_file_names[u] = file_name if animated else ""
	_frame_h[u] = sprite_h
	_body_h[u] = (UnitSprites.body_height_px(file_name) if animated else frame_px) * PIXEL_SIZE
	_step_frame[u] = UnitSprites.IDLE_FRAME
	_step_parity[u] = 0

	var holder := Node3D.new()
	holder.position = cell_to_world(u.cell, u.height)
	add_child(holder)

	var blob := MeshInstance3D.new()
	blob.mesh = _blob_mesh
	blob.position = Vector3(0.0, BLOB_LIFT, 0.0)
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(blob)

	var sprite := Sprite3D.new()
	sprite.texture = tex
	sprite.pixel_size = PIXEL_SIZE
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.shaded = true
	sprite.layers = SPRITE_LAYER_BIT
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	sprite.double_sided = true
	sprite.region_enabled = animated   # the sheet holds many frames; show one 32x32 region of it
	# A billboarded sprite casts an odd, camera-dependent shadow; the blob does that job.
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.position = Vector3(0.0, sprite_h * 0.5, 0.0)  # bottom edge on the tile top
	var pose := Node3D.new()
	holder.add_child(pose)
	pose.add_child(sprite)
	if animated:   # faces the pose, which turns to the camera and leans
		sprite.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		var rim := sprite.duplicate(0) as Sprite3D
		rim.texture = textures[1]
		rim.shaded = false
		rim.position = Vector3.ZERO
		sprite.add_child(rim)   # follows its squash, hops and visibility
		_rims[u] = rim
	_poses[u] = pose
	_add_mask_proxy(u, pose, sprite, textures[2] if animated else tex)

	# HP is shown in the HUD panels, not above the unit. The node stays (hidden) because the
	# combat director feeds it the animation-timed HP and tests read it back.
	var label := Label3D.new()
	label.visible = false
	sprite.add_child(label)

	_holders[u] = holder
	_sprites[u] = sprite
	_labels[u] = label
	_apply_frame(u)
	_pose_units()
	update_hp(u)

## `hp_override` >= 0 shows that value instead of u.hp, so a queued animation can show the HP as
## it was at that moment of the fight rather than the already-final number.
func update_hp(u: Unit, hp_override: int = -1) -> void:
	var label: Label3D = _labels[u]
	label.text = "%d/%d" % [u.hp if hp_override < 0 else hp_override, u.max_hp]

## Hop to u.cell / u.height in HOP_TIME. Steps queue up and play one after the other.
func move_unit(u: Unit, cell := Vector2i(-999, -999), height := 0) -> void:
	# One hop per step the game takes, queued. They play strictly one after the other, so every tile of a walk is
	# visited even when the game takes steps faster than frames are drawn. `cell` / `height`: a step the view held back
	# (a push during a cast), played later from where it was then rather than where the unit is now.
	var queue: Array = _hop_queue.get(u, [])
	var target: Vector3 = cell_to_world(u.cell, u.height) if cell.x == -999 else cell_to_world(cell, height)
	var left := int(u.get_meta(&"sprint", 0))
	if u.has_meta(&"jump"):
		queue.append({"to": target, "kind": &"jump"})
		u.remove_meta(&"jump")
	elif left > 0:
		queue.append({"to": target, "kind": &"sprint", "last": left == 1})
		if left > 1:
			u.set_meta(&"sprint", left - 1)
		else:
			u.remove_meta(&"sprint")
	else:
		queue.append(target)
	_hop_queue[u] = queue
	_stand_in.erase(u)
	if not _hop.has(u):
		_start_next_hop(u)

## Starts the next queued hop of `u` from wherever it stands now.
func _start_next_hop(u: Unit) -> void:
	var queue: Array = _hop_queue.get(u, [])
	if queue.is_empty():
		return
	var holder: Node3D = _holders[u]
	var next: Variant = queue.pop_front()
	var move: Dictionary = next if next is Dictionary else {"to": next, "kind": &"walk"}
	var target: Vector3 = move["to"]
	var heading := Vector2(target.x - holder.position.x, target.z - holder.position.z)
	if heading.length() > 0.01:
		_facing[u] = heading.normalized()
	# Alternate the two walking frames on each step; the unit stands again when the last hop ends.
	_step_frame[u] = UnitSprites.STEP_FRAMES[int(_step_parity[u]) % UnitSprites.STEP_FRAMES.size()]
	_step_parity[u] = int(_step_parity[u]) + 1
	_apply_frame(u)
	var across := (target - holder.position).dot(camera.global_basis.x)
	_hop[u] = {"from": holder.position, "to": target, "t": 0.0, "kind": move["kind"], "last": move.get("last", false),
			"lean": -SPRINT_LEAN * signf(across) if absf(across) > 0.01 else 0.0}
	if move["kind"] != &"sprint":
		_unlean(u)

## `dt` moves the hops (capped, see HOP_MAX_DT); `real_dt` runs the stand-up timer.
func _advance_hops(dt: float, real_dt: float) -> void:
	for u: Unit in _hop.keys():
		if not _holders.has(u):
			continue
		var holder: Node3D = _holders[u]
		var sprite: Sprite3D = _sprites[u]
		var rest_y: float = _frame_h[u] * 0.5
		var hop: Dictionary = _hop[u]
		hop["t"] = float(hop["t"]) + dt
		var p := clampf(float(hop["t"]) / HOP_TIME, 0.0, 1.0)
		if hop["kind"] == &"jump":
			p = _pose_jump(holder, sprite, rest_y, hop)
		elif hop["kind"] == &"sprint":
			_leaning[u] = true
			p = _pose_sprint(holder, sprite, rest_y, hop)
		else:
			holder.position = (hop["from"] as Vector3).lerp(hop["to"] as Vector3, p)
			sprite.position.y = rest_y + HOP_HEIGHT * sin(p * PI)
		if p >= 1.0:
			holder.position = hop["to"]
			if hop["kind"] != &"sprint":
				sprite.position.y = rest_y
			if hop["kind"] == &"jump":
				sprite.scale = Vector3.ONE
			elif hop["last"]:
				_unlean(u)
			_hop.erase(u)
			if (_hop_queue.get(u, []) as Array).is_empty():
				_stand_in[u] = ARRIVE_GRACE   # keeps the walk frame from flashing to the standing one between steps
			else:
				_start_next_hop(u)
	for u: Unit in _stand_in.keys():
		_stand_in[u] = float(_stand_in[u]) - real_dt
		if float(_stand_in[u]) <= 0.0:
			_stand_in.erase(u)
			_stand(u)

## One frame of a jump. The holder (and its blob shadow) travels flat along the ground; the sprite alone arcs over it.
## Returns the progress of the whole jump, 1 when it has landed and settled.
func _pose_jump(holder: Node3D, sprite: Sprite3D, rest_y: float, hop: Dictionary) -> float:
	var from: Vector3 = hop["from"]
	var to: Vector3 = hop["to"]
	var t: float = hop["t"]
	var air := clampf((t - JUMP_CROUCH) / JUMP_TIME, 0.0, 1.0)
	var land := clampf((t - JUMP_CROUCH - JUMP_TIME) / JUMP_LAND, 0.0, 1.0)
	var shape: Vector2
	if t < JUMP_CROUCH:
		shape = Vector2.ONE.lerp(JUMP_CROUCH_SHAPE, t / JUMP_CROUCH)
	elif air < 1.0:
		shape = JUMP_AIR_SHAPE.lerp(Vector2.ONE, air)
	else:
		shape = JUMP_CROUCH_SHAPE.lerp(Vector2.ONE, land)
	holder.position = from.lerp(to, air)
	var over := (JUMP_HEIGHT + absf(to.y - from.y) * 0.5) * sin(air * PI)
	sprite.scale = Vector3(shape.x, shape.y, 1.0)
	sprite.position.y = rest_y * shape.y + over
	return clampf(t / (JUMP_CROUCH + JUMP_TIME + JUMP_LAND), 0.0, 1.0)

## One frame of a dash step; returns its progress. The pose holds between steps, so a run reads as one movement.
func _pose_sprint(holder: Node3D, sprite: Sprite3D, rest_y: float, hop: Dictionary) -> float:
	var t: float = hop["t"]
	var run := clampf(t / SPRINT_HOP, 0.0, 1.0)
	holder.position = (hop["from"] as Vector3).lerp(hop["to"] as Vector3, run)
	var lean: float = hop["lean"]
	var shape := SPRINT_SHAPE
	var bob := SPRINT_BOB * sin(run * PI)
	var whole := SPRINT_HOP
	if hop["last"]:
		whole += SPRINT_SKID
		if t >= SPRINT_HOP:
			var skid := clampf((t - SPRINT_HOP) / SPRINT_SKID, 0.0, 1.0)
			lean = lerpf(-lean * 0.6, 0.0, skid)
			shape = SPRINT_SKID_SHAPE.lerp(Vector2.ONE, skid)
			bob = 0.0
	var half := rest_y * shape.y
	sprite.scale = Vector3(shape.x, shape.y, 1.0)
	sprite.rotation.z = lean
	sprite.position.x = -sin(lean) * half   # turned about its feet, not its middle
	sprite.position.y = cos(lean) * half + bob
	return clampf(t / whole, 0.0, 1.0)

## Upright again after a dash, however it ended.
func _unlean(u: Unit) -> void:
	if not _leaning.erase(u) or not _sprites.has(u):
		return
	var sprite: Sprite3D = _sprites[u]
	sprite.scale = Vector3.ONE
	sprite.rotation.z = 0.0
	sprite.position.x = 0.0
	sprite.position.y = _frame_h[u] * 0.5

## Standing frame, still facing the way it last looked. Safe to call late: does nothing for a unit that was removed.
func _stand(u: Unit) -> void:
	if not _sprites.has(u):
		return
	_unlean(u)
	_step_frame[u] = UnitSprites.IDLE_FRAME
	_apply_frame(u)

## A Down unit stays drawn, greyed. Off again on rescue.
func set_unit_down(u: Unit, down: bool) -> void:
	if not _sprites.has(u):
		return
	if down:
		_down[u] = true
	else:
		_down.erase(u)
	(_sprites[u] as Sprite3D).modulate = DOWN_TINT if down else Color.WHITE

func hide_unit(u: Unit) -> void:
	_kill_tween(u)
	var holder: Node3D = _holders[u]
	holder.visible = false

## Takes a unit off the stage for good (exploration swaps Units in place after a fight and a level-up).
## Puts a unit's figure away (or brings it back) without removing it: a room that shows one floor at a time.
func set_unit_shown(u: Unit, on: bool) -> void:
	if _holders.has(u):
		(_holders[u] as Node3D).visible = on

func remove_unit(u: Unit) -> void:
	if not _holders.has(u):
		return
	_kill_tween(u)
	(_holders[u] as Node3D).queue_free()
	if _proxies.has(u) and is_instance_valid(_proxies[u]):
		(_proxies[u] as Node).queue_free()
	for d: Dictionary in [_holders, _sprites, _labels, _proxies, _file_names, _frame_h, _body_h, _facing, _step_frame, _step_parity, _shown_rect, _down, _poses, _rims]:
		d.erase(u)

func _kill_tween(u: Unit) -> void:
	_hop.erase(u)
	_hop_queue.erase(u)
	_stand_in.erase(u)

## The character sheet for this unit (see unit_sprites.gd), else the generated placeholder.
func _unit_texture(u: Unit, file_name: String) -> Texture2D:
	var sheet := UnitSprites.sheet_for(file_name)
	if sheet != null:
		return sheet
	if not _placeholders.has(u.side):
		var color := Color(0.25, 0.5, 0.95) if u.side == Unit.Side.PLAYER else Color(0.9, 0.3, 0.25)
		_placeholders[u.side] = _make_placeholder_texture(color)
	return _placeholders[u.side]

func _make_placeholder_texture(color: Color) -> ImageTexture:
	var w := 12
	var h := 16
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in w:
		for y in h:
			var e := pow((x + 0.5 - w * 0.5) / (w * 0.5), 2.0) + pow((y + 0.5 - h * 0.5) / (h * 0.5), 2.0)
			if e <= 1.0:
				img.set_pixel(x, y, color.darkened(0.4) if e > 0.78 else color)
	return ImageTexture.create_from_image(img)

func _build_shared_meshes() -> void:
	var blob_img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	blob_img.fill(Color(0, 0, 0, 0))
	var blob_tint := Color(WATERCOLOR_BLOB_TINT, 0.6) if WATERCOLOR else Color(0, 0, 0, 0.4)
	for x in 16:
		for y in 16:
			var d := Vector2(x + 0.5 - 8.0, y + 0.5 - 8.0).length() / 8.0
			if d <= 0.6:
				blob_img.set_pixel(x, y, blob_tint)
			elif d <= 1.0:
				blob_img.set_pixel(x, y, Color(blob_tint, blob_tint.a * 0.5))
	var blob_mat := StandardMaterial3D.new()
	blob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob_mat.albedo_texture = ImageTexture.create_from_image(blob_img)
	blob_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_blob_mesh = PlaneMesh.new()
	_blob_mesh.size = Vector2(BLOB_SIZE, BLOB_SIZE)
	_blob_mesh.material = blob_mat

	_highlight_mesh = PlaneMesh.new()
	_highlight_mesh.size = Vector2(HIGHLIGHT_SIZE, HIGHLIGHT_SIZE)

# --- Combat presentation hooks (used by combat_director.gd) -------------------
# The stage only exposes handles and camera moves; what plays on them lives in the director.

func has_unit(u: Unit) -> bool:
	return _holders.has(u)

func holder_of(u: Unit) -> Node3D:
	return _holders[u]

func sprite_of(u: Unit) -> Sprite3D:
	return _sprites[u]

## World position of the unit's feet when it is standing still on its tile.
func unit_rest(u: Unit) -> Vector3:
	if _held_rest.has(u):
		return _held_rest[u]
	return cell_to_world(u.cell, u.height)

## The rules have already moved this unit (a push), but the animation hasn't: it stands here until release_rest().
func hold_rest(u: Unit, cell: Vector2i, height: int) -> void:
	_held_rest[u] = cell_to_world(cell, height)

func release_rest(u: Unit) -> void:
	_held_rest.erase(u)

## Drops `u`'s hops, playing and queued: it stays where its holder is now (a Cinder teleport takes over from there).
func stop_hops(u: Unit) -> void:
	_hop.erase(u)
	_hop_queue.erase(u)

## True while `u` has hops playing or waiting.
func is_moving(u: Unit) -> bool:
	return _hop.has(u) or not (_hop_queue.get(u, []) as Array).is_empty()

## Holds `u` where it is drawn right now (its steps are waiting to play), whatever its rules tile is: settle_unit and the
## height sync leave it there until release_rest().
func hold_where_drawn(u: Unit) -> void:
	if _holders.has(u) and not _held_rest.has(u):
		_held_rest[u] = (_holders[u] as Node3D).position

## Local y of the sprite node while the unit is standing still.
func sprite_rest_y(u: Unit) -> float:
	return _frame_h[u] * 0.5

## Roughly torso height: where hits, numbers and projectiles aim.
func unit_chest(u: Unit) -> Vector3:
	return unit_rest(u) + Vector3(0.0, _body_h[u] * 0.55, 0.0)

## Just over the head as the sprite is drawn (its pose leans, slides and grows with the camera): where the shot path starts
## and ends, so it does not cross the sprite (owner, 2026-11-27).
const HEAD_GAP := 0.15
func unit_head(u: Unit) -> Vector3:
	var pose: Node3D = _poses.get(u)
	if pose == null:
		return unit_rest(u) + Vector3(0.0, _body_h[u] + HEAD_GAP, 0.0)
	return pose.global_transform * Vector3(0.0, _body_h[u] + HEAD_GAP, 0.0)


## Top surface of a tile in world space (walls use their top).
func cell_top(cell: Vector2i) -> Vector3:
	var level := surface_level(_grid, cell) if _grid != null else 0
	return cell_to_world(cell, level)

## Drops any hop still playing or queued and snaps the unit back to a clean standing pose on its tile.
func settle_unit(u: Unit) -> void:
	_kill_tween(u)
	_holders[u].position = unit_rest(u)
	var sprite: Sprite3D = _sprites[u]
	sprite.position.y = sprite_rest_y(u)
	sprite.modulate = DOWN_TINT if _down.has(u) else Color.WHITE
	sprite.shaded = true
	_stand(u)

## Turn the unit to look toward `world`. Which of the sheet's four facings that shows depends on the
## camera, so it is worked out from the camera every frame (see _apply_frame).
func face_toward(u: Unit, world: Vector3) -> void:
	var from: Vector3 = _holders[u].global_position
	var heading := Vector2(world.x - from.x, world.z - from.z)
	if heading.length() > 0.01:
		_facing[u] = heading.normalized()
		_apply_frame(u)

## Shows the right frame of the sheet for the unit's facing, current step and the camera's yaw.
func _apply_frame(u: Unit) -> void:
	var file_name: String = _file_names.get(u, "")
	if file_name == "" or camera == null:
		return
	var cam_basis := camera.global_transform.basis
	var cam_forward := Vector2(-cam_basis.z.x, -cam_basis.z.z).normalized()
	var row := UnitSprites.Row.FRONT
	if _facing.has(u):
		row = UnitSprites.row_for(_facing[u], cam_forward)
	var rect := UnitSprites.frame_rect(file_name, row, _step_frame[u])
	if _shown_rect.get(u) != rect:
		_shown_rect[u] = rect
		var region := UnitSprites.outlined_rect(rect)
		(_sprites[u] as Sprite3D).region_rect = region
		if _rims.has(u):
			(_rims[u] as Sprite3D).region_rect = region

## The way from the lowest tilt to the highest, 0..1.
func _tilt_way() -> float:
	return clampf(inverse_lerp(TILT_MIN, TILT_MAX, tilt), 0.0, 1.0)


## Each sprite's pose turned to the camera, leaned about the feet, slid toward the camera and grown with the zoom. The
## picture only: the holder, the shadow and the rules' tile stay.
func _pose_units() -> void:
	var way := _tilt_way()
	var yaw := deg_to_rad(yaw_degrees)
	var slide := Vector3(sin(yaw), 0.0, cos(yaw)) * (SLIDE_MAX * way)
	var grow := lerpf(1.0, ZOOM_GROW, clampf(inverse_lerp(CAM_MIN_DIST, CAM_MAX_DIST, cam_dist), 0.0, 1.0))
	for u: Unit in _poses.keys():
		var pose: Node3D = _poses[u]
		if not is_instance_valid(pose) or _file_names.get(u, "") == "":
			continue
		var turn := (pose.get_parent() as Node3D).global_rotation.y
		pose.transform = Transform3D(Basis.from_euler(Vector3(-deg_to_rad(tilt * way), yaw - turn, 0.0)).scaled_local(Vector3.ONE * grow),
				Basis(Vector3.UP, -turn) * slide + Vector3(0.0, POSE_LIFT, 0.0))


## Pan the camera rig to `world` and push in by `zoom_factor` (< 1 = closer). Nothing in the
## game reads the camera, so this is purely visual.
## `lift_px` > 0 frames the point that many pixels above the screen's centre (the face-off's decision panel needs room below).
func camera_focus(world: Vector3, zoom_factor: float, time: float, lift_px := 0.0) -> void:
	if _cam_tween != null:
		_cam_tween.kill()
	if lift_px != 0.0:
		world = lifted(world, lift_px)
	focus_point = world
	var c := _clamp_to_map(world)
	var target := Vector3(c.x, PIVOT_HEIGHT + world.y, c.z)
	_cam_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_property(_rig, "position", target, time)
	_cam_tween.tween_property(self, "cam_dist", maxf(_distance * zoom_factor, CAM_FOCUS_MIN_DIST), time).from(_camera_dist())
	_cam_tween.tween_method(_resnap, 0.0, 1.0, time)   # last: re-snaps after the rig moved this frame (see _resnap)

## The last point camera_focus framed (tests).
var focus_point := Vector3.ZERO

## The camera point that puts `world` `lift_px` above the screen's centre: nearer the camera on the ground reads lower.
func lifted(world: Vector3, lift_px: float) -> Vector3:
	var toward := camera.global_transform.basis.z
	toward.y = 0.0
	if toward.length() < 0.01:
		return world
	toward = toward.normalized()
	var dy := camera.unproject_position(world + toward).y - camera.unproject_position(world).y
	return world if dy <= 1.0 else world + toward * (lift_px / dy)

## Make `world` the place the camera rests (what camera_release returns to). With glide = true the
## camera also moves there now. The battle view points this at the current unit.
func set_camera_home(world: Vector3, glide: bool, time: float) -> void:
	var c := _clamp_to_map(world)
	_rig_home = Vector3(c.x, PIVOT_HEIGHT + world.y, c.z)
	if glide:
		camera_release(time)

## Make `world` the camera's rest and put the camera there now, no glide: a point that moves every frame (a run screen's aim
## turning round its member with the camera, screen_host.gd) is followed exactly.
func pin_camera_home(world: Vector3) -> void:
	var c := _clamp_to_map(world)
	_rig_home = Vector3(c.x, PIVOT_HEIGHT + world.y, c.z)
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	_rig.position = _rig_home
	_snap_camera()   # the caller may run after this stage's _process: snap the new place now, not next frame

## Keeps the camera centre near the map so the view never shows mostly empty space.
## Maps smaller than 2 * margin just stay centred.
func _clamp_to_map(world: Vector3) -> Vector3:
	if _map_size == Vector2i.ZERO:
		return world
	var out := world
	out.x = _clamp_axis(world.x, float(_map_size.x - 1))
	out.z = _clamp_axis(world.z, float(_map_size.y - 1))
	return out

func _clamp_axis(value: float, max_value: float) -> float:
	var lo := CAM_EDGE_MARGIN
	var hi := max_value - CAM_EDGE_MARGIN
	if lo > hi:
		return max_value * 0.5
	return clampf(value, lo, hi)

## World position of the map centre (the HUD uses it to pick which side its panels sit on).
func map_center() -> Vector3:
	return Vector3((_map_size.x - 1) * 0.5, PIVOT_HEIGHT, (_map_size.y - 1) * 0.5)

func camera_release(time: float) -> void:
	if _cam_tween != null:
		_cam_tween.kill()
	_cam_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_property(_rig, "position", _rig_home, time)
	_cam_tween.tween_property(self, "cam_dist", _distance, time).from(_camera_dist())
	_cam_tween.tween_method(_resnap, 0.0, 1.0, time)   # last: re-snaps after the rig moved this frame (see _resnap)

## Decaying screen shake through the camera's own frustum offset (does not move the rig).
func camera_shake(strength: float, time: float) -> void:
	if _shake_tween != null:
		_shake_tween.kill()
	var scale_with_distance := _camera_dist() / SHAKE_REFERENCE_DIST
	_shake_tween = create_tween()
	_shake_tween.tween_method(func(t: float) -> void:
		var k := (1.0 - t) * (1.0 - t) * strength * scale_with_distance
		camera.h_offset = randf_range(-k, k)
		camera.v_offset = randf_range(-k, k), 0.0, 1.0, time)
	_shake_tween.tween_callback(func() -> void:
		camera.h_offset = 0.0
		camera.v_offset = 0.0)

# --- Highlights --------------------------------------------------------------

## colors: cell -> Color. Cells that are not tiles are skipped. Quads are pooled.
func set_highlights(colors: Dictionary) -> void:
	var used := 0
	if _grid != null:
		for cell: Vector2i in colors.keys():
			if not _grid.has_tile(cell):
				continue
			var quad := _highlight_quad(used)
			used += 1
			var mat: StandardMaterial3D = quad.material_override
			mat.albedo_color = colors[cell]
			quad.position = cell_to_world(cell, surface_level(_grid, cell)) + Vector3(0.0, HIGHLIGHT_LIFT, 0.0)
			quad.visible = true
	for i in range(used, _highlight_pool.size()):
		_highlight_pool[i].visible = false
	_flatten_ground(colors.keys())

var _held_rest := {}    # Unit -> world position, see hold_rest()
var _hover_ring: Node3D = null
var _move_arrow: MeshInstance3D = null

## A raised square ring around the tile under the mouse. NO_CELL hides it.
func set_hover_cell(cell: Vector2i) -> void:
	if _hover_ring == null:
		_build_hover_ring()
	_hover_ring.visible = _grid != null and cell != NO_CELL and _grid.has_tile(cell)
	if _hover_ring.visible:
		_hover_ring.position = cell_top(cell)

func _build_hover_ring() -> void:
	_hover_ring = _make_ring(RING_COLOR, Color.WHITE)
	_hover_ring.name = "HoverRing"

var _source_rings: Array[Node3D] = []

## The face-off (owner, 2026-11-18): rings on the cells a hovered reason comes from (chip_sources.gd). Empty clears them.
func set_source_cells(cells: Array) -> void:
	var used := 0
	for cell: Vector2i in cells:
		if _grid == null or not _grid.has_tile(cell):
			continue
		if used >= _source_rings.size():
			_source_rings.append(_make_ring(SOURCE_RING_COLOR))
		var ring := _source_rings[used]
		ring.position = cell_top(cell)
		ring.visible = true
		used += 1
	for i in range(used, _source_rings.size()):
		_source_rings[i].visible = false

func source_cells_shown() -> int:
	return _source_rings.filter(func(r: Node3D) -> bool: return r.visible).size()

## A raised square ring of bars at a tile's edge, in `color`.
## A square frame round a tile in `color`. `rim` (clear = none) shows each side of it: a wider, lower frame underneath.
func _make_ring(color: Color, rim := Color.TRANSPARENT) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	var half := HIGHLIGHT_SIZE * 0.5
	var layers: Array = [[color, RING_BAR, RING_HEIGHT, 0.0]]   # colour, bar width, height, how far past the tile's edge
	if rim.a > 0.0:
		layers.append([rim, RING_BAR + RING_RIM * 2.0, RING_HEIGHT * 0.7, RING_RIM])
	for layer: Array in layers:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = layer[0]
		var width: float = layer[1]
		var height: float = layer[2]
		var out: float = half + float(layer[3])
		for side: Vector2 in [Vector2(0.0, -1.0), Vector2(0.0, 1.0), Vector2(-1.0, 0.0), Vector2(1.0, 0.0)]:
			var bar := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(out * 2.0 if side.x == 0.0 else width, height, out * 2.0 if side.y == 0.0 else width)
			box.material = mat
			bar.mesh = box
			bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bar.position = Vector3(side.x * (out - width * 0.5), height * 0.5, side.y * (out - width * 0.5))
			root.add_child(bar)
	return root

## The aimed shot's flight (as DOS2 shows it): an arc, or straight for a line shot, ink brown with a white rim and drawn over
## everything. `stop` (the top of the tile that blocks it) ends it there instead of at `to`, with a cross. `from` == `to` hides it.
const SHOT_WIDTH := 0.07
const SHOT_RIM := 0.03
const SHOT_ARC := 0.25       # the arc's rise, as a share of the distance along the ground
const SHOT_PIECES := 20
const SHOT_CROSS := 0.34
const SHOT_HEAD := 0.46        # the arrowhead's length back from the target
var _shot: Node3D

func set_shot_path(from: Vector3, to: Vector3, arc: bool, stop := Vector3.INF) -> void:
	if _shot != null:
		_shot.queue_free()
		_shot = null
	if from.is_equal_approx(to):
		return
	_shot = Node3D.new()
	_shot.name = "ShotPath"
	add_child(_shot)
	if stop != Vector3.INF:
		to = stop + Vector3.UP * 0.4   # into the obstacle itself, not the air over it
	var flat := Vector2(to.x - from.x, to.z - from.z).length()
	var rise := flat * SHOT_ARC if arc else 0.0
	var at := func(t: float) -> Vector3: return from.lerp(to, t) + Vector3.UP * rise * 4.0 * t * (1.0 - t)
	for i in SHOT_PIECES:
		var a: float = float(i) / SHOT_PIECES
		var b: float = float(i + 1) / SHOT_PIECES
		_shot_bar(at.call(a), at.call(b))
	if stop != Vector3.INF:
		var end := to
		var side := camera.global_basis.x * SHOT_CROSS * 0.5
		var up := camera.global_basis.y * SHOT_CROSS * 0.5
		_shot_bar(end - side - up, end + side + up)
		_shot_bar(end - side + up, end + side - up)
	else:
		# An arrowhead at the target, flat to the camera so it never shows edge-on.
		var along: Vector3 = (to - (at.call(1.0 - 1.0 / SHOT_PIECES) as Vector3)).normalized()
		_shot_arrowhead(to + along * SHOT_HEAD * 0.2, along)

## A solid triangle with its point at `tip`: a white one a rim larger, and the dark one over it in draw order.
func _shot_arrowhead(tip: Vector3, along: Vector3) -> void:
	var across := along.cross(camera.global_basis.z).normalized()
	var base := tip - along * SHOT_HEAD
	var corners: Array[Vector3] = [tip, base + across * SHOT_HEAD * 0.36, base - across * SHOT_HEAD * 0.36]
	var middle: Vector3 = (corners[0] + corners[1] + corners[2]) / 3.0
	for layer: Array in [[Color.WHITE, SHOT_RIM * 2.6, 22], [RING_COLOR, 0.0, 23]]:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = layer[0]
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.no_depth_test = true
		mat.render_priority = layer[2]
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var points := PackedVector3Array()
		for c in corners:
			points.append(c + (c - middle).normalized() * float(layer[1]))
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(0, mat)
		var head := MeshInstance3D.new()
		head.mesh = mesh
		head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_shot.add_child(head)

## One piece: a white box, and over it in draw order the dark core, so the white shows round it from any side.
func _shot_bar(a: Vector3, b: Vector3) -> void:
	var length := a.distance_to(b)
	if length < 0.001:
		return
	var dir := (b - a) / length
	var basis := Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
	for layer: Array in [[Color.WHITE, SHOT_WIDTH + SHOT_RIM * 2.0, 20], [RING_COLOR, SHOT_WIDTH, 21]]:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = layer[0]
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA   # so render_priority orders the two
		mat.no_depth_test = true
		mat.render_priority = layer[2]
		var box := BoxMesh.new()
		box.size = Vector3(layer[1], layer[1], length + float(layer[1]) * 0.5)
		box.material = mat
		var bar := MeshInstance3D.new()
		bar.mesh = box
		bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_shot.add_child(bar)
		bar.transform = Transform3D(basis, (a + b) * 0.5)

## An arrow along `path`, the cells a unit would walk, its own cell first. Fewer than 2 cells hides it.
func set_move_arrow(path: Array) -> void:
	if _move_arrow == null:
		_move_arrow = MeshInstance3D.new()
		_move_arrow.name = "MoveArrow"
		_move_arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_move_arrow)
	_move_arrow.visible = path.size() >= 2 and _grid != null
	if not _move_arrow.visible:
		return
	var points: Array[Vector3] = []
	for c: Vector2i in path:
		points.append(cell_top(c) + Vector3.UP * ARROW_LIFT)
	var mesh := ArrayMesh.new()
	_add_arrow_surface(mesh, points, ARROW_WIDTH + ARROW_EDGE * 2.0, ARROW_HEAD + ARROW_EDGE * 2.0, ARROW_EDGE_COLOR, -ARROW_EDGE_DROP)
	_add_arrow_surface(mesh, points, ARROW_WIDTH, ARROW_HEAD, ARROW_COLOR, 0.0)
	_move_arrow.mesh = mesh

## One flat ribbon through `points`, each corner squared off, ending in a triangle on the last tile.
func _add_arrow_surface(mesh: ArrayMesh, points: Array[Vector3], width: float, head_width: float, color: Color, lift: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = color
	st.set_material(mat)
	var up := Vector3.UP * lift
	for i in points.size() - 1:
		var from := points[i] + up
		var to := points[i + 1] + up
		var dir := Vector3(to.x - from.x, 0.0, to.z - from.z).normalized()
		var last := i == points.size() - 2
		var start := from - dir * width * 0.5 if i > 0 else from + dir * ARROW_START_GAP
		var finish := to - dir * ARROW_HEAD_LENGTH if last else to + dir * width * 0.5
		if last:
			finish.y = to.y
		var side := dir.cross(Vector3.UP) * width * 0.5
		_tri(st, start - side, start + side, finish + side)
		_tri(st, start - side, finish + side, finish - side)
		if last:
			var wing := dir.cross(Vector3.UP) * head_width * 0.5
			var tip := to + dir * ARROW_TIP
			_tri(st, finish - wing, finish + wing, tip)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays())
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat)

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

## The painted ground under preview tiles loses its pattern (owner, 2026-11-27: "preview tiles is getting affected by texture").
func _flatten_ground(cells: Array) -> void:
	var size := Vector2i.ONE
	for c: Vector2i in cells:
		size = size.max(c + Vector2i.ONE)
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_R8)
	for c: Vector2i in cells:
		if c.x >= 0 and c.y >= 0:
			img.set_pixel(c.x, c.y, Color.RED)
	var tex := ImageTexture.create_from_image(img)
	for paint in find_children("*", "Node3D", true, false):
		var wash = paint.get("_wash")
		if wash is ShaderMaterial:
			(wash as ShaderMaterial).set_shader_parameter("flat_cells", tex)
			(wash as ShaderMaterial).set_shader_parameter("use_flat_cells", not cells.is_empty())


## cell -> surface id (Battlefield), drawn as one tile overlay each, under the highlights. A distinct colour AND shape, for the 340 px image.
func set_surfaces(surfaces: Dictionary) -> void:
	if _surface_root == null:
		_surface_root = Node3D.new()
		_surface_root.name = "Surfaces"
		add_child(_surface_root)
	var used := 0
	var want := {}
	for cell: Vector2i in surfaces.keys():
		if _grid == null or not _grid.has_tile(cell):
			continue
		if used >= _surface_pool.size():
			var q := MeshInstance3D.new()
			q.mesh = _highlight_mesh
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_surface_root.add_child(q)
			_surface_pool.append(q)
		var quad := _surface_pool[used]
		var lift := maxi(int(Tuning.SURFACE_HEIGHT.get(surfaces[cell], 0)), 0)   # raised ground, a pillar: one level up
		if lift > 0:
			want[cell] = lift
			_column_kind[cell] = surfaces[cell]
		used += 1
		quad.material_override = _surface_material(surfaces[cell])
		quad.position = cell_to_world(cell, surface_level(_grid, cell) + lift) + Vector3(0.0, SURFACE_LIFT, 0.0)
		quad.visible = true
	for i in range(used, _surface_pool.size()):
		_surface_pool[i].visible = false
	_update_columns(want)
	_update_embers(surfaces)
	_update_pools(surfaces)
	_update_ground_voxels(surfaces)
	_map_effects(surfaces)

## Water ground rises out of the tile as a sheet of voxel columns, and drains back into it when the water is gone.
func _update_pools(surfaces: Dictionary) -> void:
	for c: Vector2i in _pools.keys():
		if surfaces.get(c) != &"water":
			_drained.append(_pools[c])
			_pools.erase(c)
	for c: Vector2i in surfaces.keys():
		if surfaces[c] != &"water" or _pools.has(c) or _grid == null or not _grid.has_tile(c):
			continue
		var pool := make_water_pool()
		_surface_root.add_child(pool)
		pool.position = cell_to_world(c, surface_level(_grid, c)) + Vector3(0.0, SURFACE_LIFT, 0.0)
		pool.scale.y = 0.05   # it rises out of the ground (_ease_pools eases it up)
		_pools[c] = pool

## A new sheet of water for one tile, not yet placed: the ground's (_update_pools), or the one Torrent's casts raise over a tile
## (CombatDirector._water_swell). Every sheet shares one mesh and one material, so a pool of them is one wave.
func make_water_pool() -> Node3D:
	if _pool_columns == null:
		_pool_material = ShaderMaterial.new()
		_pool_material.shader = WATER_SURFACE_SHADER
		_pool_material.set_shader_parameter("trough_color", POOL_TROUGH)
		_pool_material.set_shader_parameter("low_color", POOL_LOW)
		_pool_material.set_shader_parameter("high_color", POOL_HIGH)
		_pool_material.set_shader_parameter("crest_color", POOL_CREST)
		var column := BoxMesh.new()   # one unit tall: the shader stretches it to the surface's height
		column.size = Vector3(1.0 / POOL_COLUMNS, 1.0, 1.0 / POOL_COLUMNS)
		_pool_columns = MultiMesh.new()
		_pool_columns.transform_format = MultiMesh.TRANSFORM_3D
		_pool_columns.use_custom_data = true
		_pool_columns.mesh = column
		_pool_columns.instance_count = POOL_COLUMNS * POOL_COLUMNS
		for i in POOL_COLUMNS * POOL_COLUMNS:
			var at := Vector2((float(i % POOL_COLUMNS) + 0.5) / POOL_COLUMNS - 0.5, (float(i / POOL_COLUMNS) + 0.5) / POOL_COLUMNS - 0.5)
			_pool_columns.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(at.x, 0.0, at.y)))
			_pool_columns.set_instance_custom_data(i, Color(at.x, at.y, 0.0, 0.0))
	var pool := Node3D.new()
	var columns := MultiMeshInstance3D.new()
	columns.multimesh = _pool_columns
	columns.material_override = _pool_material
	columns.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.add_child(columns)
	return pool

## A unit standing in water: the sheet on its tile sinks low (POOL_UNDER_UNIT), and rises again once it leaves. A sheet whose
## water is gone sinks out of sight and is freed. Eased, so a unit walking through doesn't make them pop.
func _ease_pools(delta: float) -> void:
	for i in range(_drained.size() - 1, -1, -1):
		var gone := _drained[i]
		if not is_instance_valid(gone):
			_drained.remove_at(i)
			continue
		gone.scale.y = move_toward(gone.scale.y, 0.0, delta * 5.0)
		if gone.scale.y <= 0.02:
			gone.queue_free()
			_drained.remove_at(i)
	if _pools.is_empty():
		return
	var taken := {}
	for u: Unit in _holders.keys():
		var h := _holders[u] as Node3D
		taken[Vector2i(roundi(h.position.x), roundi(h.position.z))] = true
	for c: Vector2i in _pools.keys():
		var pool := _pools[c] as Node3D
		var want := POOL_UNDER_UNIT if taken.has(c) else 1.0
		pool.scale.y = move_toward(pool.scale.y, want, delta * 6.0)

## Burning ground stands up as voxel flames with a few embers rising off them, so fire reads as fire from the side too, not
## only as a painted tile.
func _update_embers(surfaces: Dictionary) -> void:
	for c: Vector2i in _embers.keys():
		if surfaces.get(c) != &"fire":
			(_embers[c] as Node3D).queue_free()
			_embers.erase(c)
	for c: Vector2i in surfaces.keys():
		if surfaces[c] != &"fire" or _embers.has(c) or _grid == null or not _grid.has_tile(c):
			continue
		_embers[c] = _make_ember(c)

## Sets a tile burning now: the skill's fire just reached it (CombatDirector._catch), ahead of the ground drawn after the cast,
## which keeps it (or clears it, if the rules didn't make it burn after all).
func ignite(c: Vector2i) -> void:
	if _embers.has(c) or _grid == null or not _grid.has_tile(c):
		return
	if _surface_root == null:
		_surface_root = Node3D.new()
		_surface_root.name = "Surfaces"
		add_child(_surface_root)
	_embers[c] = _make_ember(c)

## One burning tile's fire: its shadow, mounds and flames, rising out of the ground (_squash_fire_under_units eases it up).
func _make_ember(c: Vector2i) -> Node3D:
	var fire := Node3D.new()
	var shadow := MeshInstance3D.new()
	shadow.mesh = _fire_shadow_mesh()
	shadow.position = Vector3(0.0, BLOB_LIFT - SURFACE_LIFT, 0.0)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire.add_child(shadow)
	var mounds := MultiMeshInstance3D.new()
	mounds.multimesh = _fire_mound_mesh()
	mounds.material_override = _fire_mound_material
	mounds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mounds.rotation.y = PI * 0.5 * posmod(c.x * 7 + c.y * 13, 4)
	fire.add_child(mounds)
	fire.add_child(_fire_flames(c))
	_surface_root.add_child(fire)
	fire.position = cell_to_world(c, surface_level(_grid, c)) + Vector3(0.0, SURFACE_LIFT, 0.0)
	fire.scale.y = 0.05   # it rises out of the ground (_squash_fire_under_units eases it up)
	return fire

## Every other ground in the house style of fire's mounds and water's columns (owner, 2026-11-16: smoke, and "what other
## tiles that have not been updated also update them"; the Verdant grounds, brambles and grove, left for later): outlined
## cubes on the tile, each ground its own, laid out by the tile so a field of it doesn't look stamped. What moves moves small
## and slow, so ground stays ambient and does not pull the eye (docs/ui/motion_rules.md, rule 3).
##   smoke: soft puffs rising slowly, swelling and fading;  oil: a dark slick of flat patches, a bubble swelling and popping;
##   ice: pale plates with a few small shards;  crystal: tall shards standing up;  rubble: broken stones lying about;
##   stone: nothing on its block, the block is the wall;  raised: a turf top, ground you stand on;  tremor: dark cracks, a clod or two trembling;
##   fault: purple cracks glowing slowly;  worked: tilled rows of earth;  knock: low lumps of ground heaving slowly;
##   tunnel: a dark pit ringed with dug earth;  shove: tilted plates of stone pushed up;
##   brambles (the Verdant grounds, owner 2026-11-16): low tangles of dark green with thorns poking out, swaying a little;
##   grove: tufts of grass blades standing up, a flower or two, swaying slowly.
const VOXEL_GROUNDS: Array[StringName] = [&"smoke", &"oil", &"ice", &"crystal", &"rubble", &"stone", &"raised", &"tremor",
		&"fault", &"worked", &"knock", &"tunnel", &"shove", &"brambles", &"grove"]
const VOXEL_OUTLINE := Color(0.1, 0.05, 0.04)   # the effects' ink outline (CombatDirector.OUTLINE_COLOR)
var _ground_voxels := {}   # cell -> [id, node]
var _voxel_mats := {}   # colour -> material

func _update_ground_voxels(surfaces: Dictionary) -> void:
	for c: Vector2i in _ground_voxels.keys():
		if surfaces.get(c) != (_ground_voxels[c] as Array)[0]:
			((_ground_voxels[c] as Array)[1] as Node3D).queue_free()
			_ground_voxels.erase(c)
	for c: Vector2i in surfaces.keys():
		var id: StringName = surfaces[c]
		if not VOXEL_GROUNDS.has(id) or _ground_voxels.has(c) or _grid == null or not _grid.has_tile(c):
			continue
		_ground_voxels[c] = [id, _place_ground_voxels(id, c)]

## Sets a tile's ground growing now: the skill's effect just reached it (CombatDirector._grow), ahead of the ground drawn after
## the cast, which keeps it (or clears it, if the rules laid something else). Brambles, grove and the other voxel grounds.
func grow_ground(c: Vector2i, id: StringName) -> void:
	if not VOXEL_GROUNDS.has(id) or _grid == null or not _grid.has_tile(c):
		return
	if _ground_voxels.has(c) and (_ground_voxels[c] as Array)[0] == id:
		return
	if _surface_root == null:
		_surface_root = Node3D.new()
		_surface_root.name = "Surfaces"
		add_child(_surface_root)
	if _ground_voxels.has(c):
		((_ground_voxels[c] as Array)[1] as Node3D).queue_free()
	_ground_voxels[c] = [id, _place_ground_voxels(id, c)]

## One tile's voxel ground, placed and rising out of the tile (owner, 2026-11-20: ground "spawns out of thin air"): it grows
## up from flat with a small overshoot instead of appearing whole.
func _place_ground_voxels(id: StringName, c: Vector2i) -> Node3D:
	var node := _make_ground_voxels(id, c)
	_surface_root.add_child(node)
	var lift := maxi(int(Tuning.SURFACE_HEIGHT.get(id, 0)), 0)
	node.position = cell_to_world(c, surface_level(_grid, c) + lift) + Vector3(0.0, SURFACE_LIFT, 0.0)
	node.scale = Vector3(0.6, 0.05, 0.6)
	var t := node.create_tween()
	t.tween_property(node, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return node

## An outlined cube's material in `color` (unshaded, an inverted hull for the ink edge), shared by colour.
func _voxel_mat(color: Color) -> StandardMaterial3D:
	var key := color.to_html(true)
	if _voxel_mats.has(key):
		return _voxel_mats[key]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	var edge := StandardMaterial3D.new()
	edge.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	edge.albedo_color = VOXEL_OUTLINE
	edge.cull_mode = BaseMaterial3D.CULL_FRONT
	edge.grow = true
	edge.grow_amount = 0.015
	mat.next_pass = edge
	_voxel_mats[key] = mat
	return mat

## One outlined cube of `size` at `at` in `parent`, turned `yaw`.
func _voxel(parent: Node3D, at: Vector3, size: Vector3, color: Color, yaw := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = _voxel_mat(color)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = at
	mi.rotation.y = yaw
	parent.add_child(mi)
	return mi

## A slow loop on `node`'s `prop` between its value and `by` more, `time` s each way, started `delay` s in.
func _voxel_loop(node: Node3D, prop: String, by: Variant, time: float, delay := 0.0) -> void:
	var t := node.create_tween().set_loops()
	if delay > 0.0:
		t.tween_interval(delay)
	t.tween_property(node, prop, by, time).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(node, prop, -by, time).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _make_ground_voxels(id: StringName, c: Vector2i) -> Node3D:
	var root := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(c) ^ hash(id)   # the same tile always lays out the same, and its neighbours differ
	var spot := func(r: float) -> Vector3: return Vector3(rng.randf_range(-r, r), 0.0, rng.randf_range(-r, r))
	match id:
		&"smoke":   # soft puffs rising slowly off the tile, swelling as they rise and fading away (solid cubes read as rocks)
			var puff := CPUParticles3D.new()
			puff.amount = 9
			puff.lifetime = 2.6
			puff.preprocess = 2.6   # already smoking when it appears
			puff.local_coords = true   # in the tile's own space: simulated before the tile is placed, world space left it in the map's corner
			puff.randomness = 0.5
			puff.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			puff.emission_box_extents = Vector3(0.36, 0.05, 0.36)
			puff.direction = Vector3.UP
			puff.spread = 25.0
			puff.initial_velocity_min = 0.06
			puff.initial_velocity_max = 0.16
			puff.gravity = Vector3.ZERO
			puff.angular_velocity_min = -20.0
			puff.angular_velocity_max = 20.0
			puff.scale_amount_min = 1.6
			puff.scale_amount_max = 2.4
			var swell := Curve.new()
			swell.add_point(Vector2(0.0, 0.45))
			swell.add_point(Vector2(1.0, 1.25))
			puff.scale_amount_curve = swell
			var ramp := Gradient.new()
			ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.7, 1.0])
			ramp.colors = PackedColorArray([Color(SMOKE_GREY, 0.0), Color(SMOKE_GREY, 0.9), Color(SMOKE_DARK, 0.8), Color(SMOKE_DARK, 0.0)])
			puff.color_ramp = ramp
			var cube := BoxMesh.new()
			cube.size = Vector3.ONE * 0.12
			puff.mesh = cube
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.vertex_color_use_as_albedo = true
			puff.material_override = mat
			puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			puff.position = Vector3(0.0, 0.12, 0.0)
			root.add_child(puff)
			puff.emitting = true
		&"oil":   # a dark slick of flat patches, a bubble swelling and popping
			for i in 4:
				_voxel(root, spot.call(0.25) + Vector3(0.0, 0.015, 0.0), Vector3(rng.randf_range(0.2, 0.36), 0.03, rng.randf_range(0.18, 0.3)),
						Color(0.2, 0.08, 0.28) if i % 2 == 0 else Color(0.28, 0.12, 0.36), rng.randf() * TAU)
			var bubble := _voxel(root, spot.call(0.2) + Vector3(0.0, 0.05, 0.0), Vector3.ONE * 0.08, Color(0.36, 0.18, 0.46))
			var t := bubble.create_tween().set_loops()
			t.tween_interval(rng.randf_range(0.5, 2.0))
			t.tween_property(bubble, "scale", Vector3.ONE * 1.4, 0.8).set_trans(Tween.TRANS_SINE)
			t.tween_property(bubble, "scale", Vector3.ONE * 0.05, 0.12)
			t.tween_interval(0.6)
			t.tween_property(bubble, "scale", Vector3.ONE, 0.2)
		&"ice", &"crystal":   # pale plates and a few shards; crystal's shards stand tall
			var tall := id == &"crystal"
			for i in 3:
				_voxel(root, spot.call(0.22) + Vector3(0.0, 0.02, 0.0), Vector3(rng.randf_range(0.25, 0.4), 0.04, rng.randf_range(0.25, 0.4)),
						Color(0.45, 0.72, 0.92) if i % 2 == 0 else Color(0.36, 0.62, 0.86), rng.randf() * TAU)
			for i in (4 if tall else 2):
				var h := rng.randf_range(0.3, 0.6) if tall else rng.randf_range(0.12, 0.22)
				var shard := _voxel(root, spot.call(0.3) + Vector3(0.0, h * 0.5, 0.0), Vector3(0.08, h, 0.08), Color(0.3, 0.56, 0.84), PI * 0.25)
				shard.rotation.z = rng.randf_range(-0.25, 0.25)
		&"rubble":   # broken stones lying about
			for i in 6:
				var sz := rng.randf_range(0.08, 0.2)
				var g := rng.randf_range(0.4, 0.56)
				var stone := _voxel(root, spot.call(0.35) + Vector3(0.0, sz * 0.4, 0.0), Vector3(sz, sz * 0.8, sz * 1.1), Color(g + 0.06, g, g - 0.06), rng.randf() * TAU)
				stone.rotation.x = rng.randf_range(-0.3, 0.3)
		&"stone":
			pass   # its outlined block is all of it (_update_columns): nothing on top
		&"raised":   # ground you stand on, not a wall: a turf top like the map's grass on its earth block (owner, 2026-11-16)
			_voxel(root, Vector3(0.0, 0.02, 0.0), Vector3(0.98, 0.05, 0.98), RAISED_TURF)
		&"tremor", &"fault":   # cracks; tremor's clods tremble, fault's cracks glow slowly
			var crack := Color(0.24, 0.17, 0.11) if id == &"tremor" else Color(0.5, 0.36, 0.6)
			var at := Vector3(-0.35, 0.012, rng.randf_range(-0.2, 0.2))
			for i in 4:
				var step := Vector3(0.2, 0.0, rng.randf_range(-0.12, 0.12))
				var seg := _voxel(root, at + step * 0.5, Vector3(0.22, 0.02, 0.05), crack, -atan2(step.z, step.x))
				if id == &"fault":
					_voxel_loop(seg, "scale:z", 0.6, 1.4, float(i) * 0.2)
				at += step
			if id == &"tremor":
				for i in 2:
					var clod := _voxel(root, spot.call(0.3) + Vector3(0.0, 0.05, 0.0), Vector3.ONE * 0.09, Color(0.45, 0.34, 0.22), rng.randf() * TAU)
					_voxel_loop(clod, "position:y", 0.03, 0.12, rng.randf() * 0.5)
		&"worked":   # tilled rows of earth
			for i in 3:
				_voxel(root, Vector3(0.0, 0.03, -0.28 + 0.28 * i), Vector3(0.78, 0.06, 0.1), Color(0.36, 0.26, 0.17))
		&"knock":   # low lumps of ground heaving slowly
			for i in 4:
				var lump := _voxel(root, spot.call(0.28) + Vector3(0.0, 0.05, 0.0), Vector3(0.22, 0.1, 0.22), Color(0.62, 0.42, 0.22), rng.randf() * TAU)
				_voxel_loop(lump, "position:y", 0.05, 0.9, float(i) * 0.25)
		&"tunnel":   # a dark pit ringed with dug earth
			_voxel(root, Vector3(0.0, 0.01, 0.0), Vector3(0.62, 0.02, 0.62), Color(0.08, 0.06, 0.05))
			for i in 8:
				var a := TAU * float(i) / 8.0
				_voxel(root, Vector3(cos(a) * 0.38, 0.05, sin(a) * 0.38), Vector3.ONE * rng.randf_range(0.09, 0.13), Color(0.42, 0.31, 0.2), a)
		&"shove":   # tilted plates of stone pushed up
			for i in 2:
				var plate := _voxel(root, Vector3(-0.18 + 0.36 * i, 0.08, 0.0), Vector3(0.3, 0.04, 0.5), Color(0.56, 0.52, 0.46))
				plate.rotation.z = 0.35 if i == 0 else -0.35
		&"brambles":   # the Thornweaver's bramble clumps, as its casts draw them (owner, 2026-11-17: bark and moss): a mound of
			# moss on a bark root, pale wood thorns jutting out
			for i in 4:
				var clump := Node3D.new()
				clump.position = spot.call(0.28)
				root.add_child(clump)
				_voxel(clump, Vector3(0.0, 0.03, 0.0), Vector3(0.24, 0.05, 0.24), Color(0.42, 0.28, 0.16), rng.randf() * TAU)   # bark root
				for j in 3:
					_voxel(clump, Vector3(rng.randf_range(-0.08, 0.08), 0.09 + 0.09 * j, rng.randf_range(-0.08, 0.08)), Vector3.ONE * rng.randf_range(0.16, 0.21) * (1.0 - 0.2 * j),
							Color(0.33, 0.42, 0.2) if j % 2 == 0 else Color(0.19, 0.24, 0.11), rng.randf() * TAU)
				for j in 3:   # thorns of pale wood
					var thorn := _voxel(clump, Vector3(rng.randf_range(-0.11, 0.11), rng.randf_range(0.1, 0.26), rng.randf_range(-0.11, 0.11)), Vector3(0.035, 0.09, 0.035), Color(0.76, 0.68, 0.5))
					thorn.rotation = Vector3(rng.randf_range(-0.9, 0.9), 0.0, rng.randf_range(-0.9, 0.9))
				_voxel_loop(clump, "rotation:z", 0.06, rng.randf_range(1.6, 2.4), rng.randf())
		&"grove":   # tufts of grass blades standing up, flowers among them (more of both: 2026-11-20, a grove read as a few flowers)
			for i in 8:
				var tuft := Node3D.new()
				tuft.position = spot.call(0.32)
				root.add_child(tuft)
				for j in 3:
					var h := rng.randf_range(0.2, 0.34)
					var blade := _voxel(tuft, Vector3(rng.randf_range(-0.06, 0.06), h * 0.5, rng.randf_range(-0.06, 0.06)), Vector3(0.065, h, 0.065),
							Color(0.3, 0.62, 0.22) if j % 2 == 0 else Color(0.38, 0.7, 0.26))
					blade.rotation.z = rng.randf_range(-0.25, 0.25)
				_voxel_loop(tuft, "rotation:z", 0.08, rng.randf_range(1.4, 2.0), rng.randf())
			for i in 4:
				var at: Vector3 = spot.call(0.34)
				_voxel(root, at + Vector3(0.0, 0.17, 0.0), Vector3(0.05, 0.34, 0.05), Color(0.3, 0.58, 0.2))
				_voxel(root, at + Vector3(0.0, 0.37, 0.0), Vector3.ONE * 0.14, [Color(0.92, 0.66, 0.12), Color(0.82, 0.34, 0.5), Color(0.48, 0.66, 0.86), Color(0.86, 0.48, 0.6)][i])
	root.rotation.y = PI * 0.5 * posmod(c.x * 7 + c.y * 13, 4)
	return root

## A unit standing in fire: the flames on its tile sink low (FIRE_UNDER_UNIT), and rise again once it leaves. Eased, so a
## unit walking through doesn't make them pop.
func _squash_fire_under_units(delta: float) -> void:
	if _embers.is_empty():
		return
	var taken := {}
	for u: Unit in _holders.keys():
		var h := _holders[u] as Node3D
		taken[Vector2i(roundi(h.position.x), roundi(h.position.z))] = true
	for c: Vector2i in _embers.keys():
		var fire := _embers[c] as Node3D
		var want := FIRE_UNDER_UNIT if taken.has(c) else 1.0
		fire.scale.y = move_toward(fire.scale.y, want, delta * 6.0)

## A burning tile's flames: CombatDirector._make_flame's cubes, colours and fade, but looping and gentle (slow, low, few at a
## time), so burning ground stays ambient and does not pull the eye (docs/ui/motion_rules.md, rule 3). They rise from points
## round the tile's edge, turned a little per tile so a wall of fire does not look stamped.
func _fire_flames(c: Vector2i) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 14   # accents over the mounds: more, and the ring read as confetti (11 read as specks at play distance, 2026-11-20)
	p.lifetime = 0.9
	p.randomness = 0.5
	p.local_coords = true   # a unit standing in the fire squashes them with the tile (_squash_fire_under_units)
	var points := PackedVector3Array()
	var turn := float(posmod(c.x * 7 + c.y * 13, 5)) / FIRE_POINTS
	for i in FIRE_POINTS:
		var a := TAU * (float(i) + turn) / FIRE_POINTS
		var r := FIRE_EDGE * (0.9 + 0.2 * float(posmod(i * 3 + c.x + c.y, 4)) / 3.0)
		points.append(Vector3(cos(a) * r, FIRE_CUBE * 1.2, sin(a) * r))   # off the mounds' tops
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINTS
	p.emission_points = points
	p.direction = Vector3.UP
	p.spread = 12.0
	p.initial_velocity_min = 0.45
	p.initial_velocity_max = 0.85
	p.gravity = Vector3(0.0, 0.4, 0.0)   # heat rises
	p.scale_amount_min = 0.9
	p.scale_amount_max = 1.5
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.45))
	p.scale_amount_curve = shrink
	# The attacks' flame colours (FLAME_*), yellow to red. Solid all their life, then gone at the very end, like the mounds: a
	# cube fading slowly lost its outline (owner, 2026-11-15). They shrink anyway.
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 0.9, 1.0])
	ramp.colors = PackedColorArray([FLAME_YELLOW, FLAME_ORANGE, FLAME_RED, FLAME_EMBER, Color(FLAME_EMBER, 0.0)])
	p.color_ramp = ramp
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * FIRE_SPARK_CUBE
	p.mesh = cube
	p.material_override = _fire_cube_material()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.preprocess = p.lifetime   # already burning when it appears
	p.emitting = true
	return p

## The shadow every burning tile shares: as the units' blob is made (_build_shared_meshes), a 16 px texture in the blob's
## warm ink, but a soft rounded square the size of the tile, darker where the fire stands at its edge.
func _fire_shadow_mesh() -> PlaneMesh:
	if _fire_shadow != null:
		return _fire_shadow
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in 16:
		for y in 16:
			var d := maxf(absf(x + 0.5 - 8.0), absf(y + 0.5 - 8.0)) / 8.0   # 0 in the middle, 1 at the edge
			if d <= 0.95:
				var a := FIRE_SHADOW_ALPHA * (1.0 if d > 0.55 else 0.6)   # darker under the ring of fire
				img.set_pixel(x, y, Color(WATERCOLOR_BLOB_TINT, a))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_fire_shadow = PlaneMesh.new()
	_fire_shadow.size = Vector2(HIGHLIGHT_SIZE, HIGHLIGHT_SIZE)
	_fire_shadow.material = mat
	return _fire_shadow

## The mounds every burning tile shares: one solid cube per voxel, its colour by its level, with the effects' ink outline (an
## inverted hull; solid cubes hide it but at the rim).
func _fire_mound_mesh() -> MultiMesh:
	if _fire_mounds != null:
		return _fire_mounds
	_fire_mound_material = ShaderMaterial.new()   # the mounds move: fire_mound.gdshaderinc
	_fire_mound_material.shader = FIRE_MOUND_SHADER
	_fire_mound_material.set_shader_parameter("tip_color", FLAME_YELLOW)
	var edge := ShaderMaterial.new()
	edge.shader = FIRE_MOUND_OUTLINE_SHADER
	_fire_mound_material.next_pass = edge
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * FIRE_CUBE
	var rows: Array = []
	for i in FIRE_MOUNDS.size():
		var m: Array = FIRE_MOUNDS[i]
		var h := int(m[2])
		var centre := Vector2(float(m[0]), float(m[1]))
		var out := centre.normalized()
		var turn := i % 4   # each mound turns its shape a quarter, so no two match
		for level in h + 1:   # one above rest: the tip that comes and goes
			var cells: Array = FIRE_BASES[int(m[3])] if level == 0 else (FIRE_MID if level == 1 and h >= 2 else [Vector2i(0, 0)])
			var lean := out * FIRE_LEAN * level * FIRE_CUBE
			for cell: Vector2i in cells:
				var q := cell
				for _t in turn:
					q = Vector2i(-q.y, q.x)
				var at := centre + Vector2(q) * FIRE_CUBE + lean
				rows.append([Vector3(at.x, (level + 0.5) * FIRE_CUBE, at.y), FIRE_MOUND_COLORS[mini(level, FIRE_MOUND_COLORS.size() - 1)],
						Color(float(i), float(level), float(h), 0.0)])
	for j in FIRE_EMBERS.size():   # loose embers: one cube on the ground, never the tip (height 3 keeps them under it)
		var e: Array = FIRE_EMBERS[j]
		rows.append([Vector3(float(e[0]), 0.5 * FIRE_CUBE, float(e[1])), FLAME_RED, Color(float(FIRE_MOUNDS.size() + j), 0.0, 3.0, 0.0)])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = cube
	mm.instance_count = rows.size()
	for i in rows.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, rows[i][0]))
		mm.set_instance_color(i, rows[i][1])
		mm.set_instance_custom_data(i, rows[i][2])
	_fire_mounds = mm
	return mm

## The flame cubes' material: unshaded vertex colour, with the effects' dark outline (an inverted hull that fades with the
## cube's alpha), as CombatDirector._glow_material and _outline_material make it.
func _fire_cube_material() -> StandardMaterial3D:
	if _fire_material != null:
		return _fire_material
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var edge := ShaderMaterial.new()   # the ink's brown at the cube's own alpha: a StandardMaterial would tint it by the cube
	edge.shader = Shader.new()
	edge.shader.code = FIRE_OUTLINE_CODE
	edge.render_priority = 0   # the outline first, the cube over it: the cube writes no depth, so drawn after it the
	mat.render_priority = 1    # outline showed through the cube as a dark blob; this way only its rim shows
	mat.next_pass = edge
	_fire_material = mat
	return mat

## Earth columns follow the ground: a new one rises, one whose stone moved a tile slides there (Rockslide, Earthen Wall,
## Seesaw), one whose stone went sinks (Shrapnel, Pull / Push Wall, a channel ending).
func _update_columns(want: Dictionary) -> void:
	var gone: Array = _columns.keys().filter(func(c: Vector2i) -> bool: return not want.has(c))
	var fresh: Array = want.keys().filter(func(c: Vector2i) -> bool: return not _columns.has(c))
	for c: Vector2i in fresh:
		var from := Vector2i(-999, -999)
		for g: Vector2i in gone:
			if absi(g.x - c.x) + absi(g.y - c.y) == 1:
				from = g
				break
		if from.x != -999:   # the stone moved one tile: slide its column over
			gone.erase(from)
			var col: MeshInstance3D = _columns[from]
			_columns.erase(from)
			_columns[c] = col
			_column_size(col, c, int(want[c]))
			var to := col.position
			col.position = cell_to_world(from, surface_level(_grid, from)) + Vector3(0.0, STEP * int(want[c]) * 0.5, 0.0)
			create_tween().tween_property(col, "position", to, COLUMN_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		else:   # a new stone: it rises out of the ground
			var box := MeshInstance3D.new()
			box.mesh = BoxMesh.new()
			# the voxel style, not a lit box (owner, 2026-11-16: the wall "looks really different from the rest"): outlined, flat
			box.material_override = _voxel_mat(STONE_COLUMN if _column_kind.get(c) == &"stone" else COLUMN_COLOR)
			_surface_root.add_child(box)
			_columns[c] = box
			_column_size(box, c, int(want[c]))
			box.scale = Vector3(1.0, 0.05, 1.0)
			var top := box.position
			box.position = top - Vector3(0.0, STEP * int(want[c]) * 0.5, 0.0)
			var tw := create_tween().set_parallel(true)
			tw.tween_property(box, "scale:y", 1.0, COLUMN_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(box, "position", top, COLUMN_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for c: Vector2i in gone:   # the stone went: its column sinks away
		var col: MeshInstance3D = _columns[c]
		_columns.erase(c)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(col, "scale:y", 0.05, COLUMN_TIME)
		tw.tween_property(col, "position:y", col.position.y - col.scale.y * (col.mesh as BoxMesh).size.y * 0.5, COLUMN_TIME)
		tw.chain().tween_callback(col.queue_free)
	for c: Vector2i in want.keys():   # a column whose height changed (raised ground under stone)
		if not fresh.has(c):
			_column_size(_columns[c], c, int(want[c]))

func _column_size(col: MeshInstance3D, cell: Vector2i, lift: int) -> void:
	(col.mesh as BoxMesh).size = Vector3(0.98, STEP * lift, 0.98)
	col.position = cell_to_world(cell, surface_level(_grid, cell)) + Vector3(0.0, STEP * lift * 0.5, 0.0)

## After the ground changes: a standing unit whose height the ground changed (raised, sunken, a pillar) moves up or down to it.
func sync_heights() -> void:
	for u: Unit in _holders.keys():
		if _hop.has(u) or not (_hop_queue.get(u, []) as Array).is_empty() or _held_rest.has(u):
			continue
		var rest := unit_rest(u)
		var at := (_holders[u] as Node3D).position
		# Height only, on the tile the unit is drawn on: a unit the rules moved elsewhere (a push still to play) keeps its place
		# until its hop plays, or it would jump there before the animation.
		if is_equal_approx(at.x, rest.x) and is_equal_approx(at.z, rest.z) and not is_equal_approx(at.y, rest.y):
			(_holders[u] as Node3D).position.y = rest.y

## One 16 px pattern per surface, generated: no art file needed.
func _surface_material(id: StringName) -> Material:
	if _surface_materials.has(id):
		return _surface_materials[id]
	if id == &"fire" or id == &"water" or id == &"stone" or id == &"raised" or id == &"smoke":   # no painted tile: the fire is its voxel mounds and flame cubes (_update_embers), the water its sheet of columns (_update_pools), stone its block
		var none := StandardMaterial3D.new()
		none.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		none.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
		_surface_materials[id] = none
		return none
	var look: Array = SURFACE_LOOK.get(id, [Color.WHITE, 2])
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var base: Color = look[0]
	for y in 16:
		for x in 16:
			var on: bool
			match int(look[1]):
				0: on = (y + (x / 4) % 2 * 2) % 4 < 2             # water: waves
				1: on = (x + y) % 8 < 4                            # fire: slashes
				2: on = (x / 4 + y / 4) % 2 == 0                   # oil: blotches
				3: on = x % 8 == 0 or y % 8 == 0                   # ice: a grid of cracks
				4: on = (x % 6 < 2 and y % 6 < 2)                  # smoke: puffs
				5: on = absi(x - y) % 8 < 2 or absi(x + y - 15) % 8 < 2   # brambles: crosses
				_: on = (x * 7 + y * 13) % 5 == 0                  # rubble: specks
			var faint := 0.45 if VOXEL_GROUNDS.has(id) else 1.0   # under a voxel ground: only a tint, the voxels are the look
			img.set_pixel(x, y, Color(base.r, base.g, base.b, (0.85 if on else 0.3) * faint))
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_surface_materials[id] = mat
	return mat

## A prop burnt or toppled: its model goes. Props are matched by the tile they stand on.
func hide_props_at(cells: Array) -> void:
	if _props_root == null:
		return
	for node in _props_root.get_children():
		var n3 := node as Node3D
		if n3 != null and cells.has(Vector2i(roundi(n3.position.x), roundi(n3.position.z))):
			n3.visible = false

## One floating line over a tile: what is on the ground, or what a path would cost. Empty text hides it.
func set_ground_label(cell: Vector2i, text: String) -> void:
	if _ground_label == null:
		_ground_label = Label3D.new()
		_ground_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_ground_label.no_depth_test = true
		_ground_label.fixed_size = true
		_ground_label.pixel_size = 0.0015
		add_child(_ground_label)
	_ground_label.visible = text != "" and _grid != null and _grid.has_tile(cell)
	if _ground_label.visible:
		_ground_label.text = text
		_ground_label.position = cell_to_world(cell, surface_level(_grid, cell)) + Vector3(0.0, 0.6, 0.0)

var _ghost_label_pool: Array[Label3D] = []

## The face-off, step 4: over each extra target of an area, what the hit takes ("-8~15 KO?"). entries: [{"cell", "text"}];
## empty clears them.
func set_ghost_labels(entries: Array) -> void:
	var used := 0
	for e: Dictionary in entries:
		var cell: Vector2i = e["cell"]
		if _grid == null or not _grid.has_tile(cell):
			continue
		if used >= _ghost_label_pool.size():
			var l := Label3D.new()
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.font_size = 48   # the cast labels' size: a crisp step of the pixel font (docs/ui/hud_style_rules.md)
			l.pixel_size = 0.005
			l.outline_size = 10
			l.outline_modulate = Color(0.1, 0.07, 0.05)
			l.modulate = Color(0.75, 0.2, 0.15)   # a deep red: the paper pass washes a bright one out
			_highlight_root.add_child(l)
			_ghost_label_pool.append(l)
		var label := _ghost_label_pool[used]
		label.text = str(e["text"])
		label.position = cell_to_world(cell, surface_level(_grid, cell)) + Vector3(0.0, 1.5, 0.0)
		label.visible = true
		used += 1
	for i in range(used, _ghost_label_pool.size()):
		_ghost_label_pool[i].visible = false

func ghost_labels_shown() -> int:
	return _ghost_label_pool.filter(func(l: Label3D) -> bool: return l.visible).size()

## entries: [{"cell": Vector2i, "text": String}]. Floating countdown over each locked tile.
func set_cast_labels(entries: Array) -> void:
	if _grid == null:
		return
	var used := 0
	for e: Dictionary in entries:
		var cell: Vector2i = e["cell"]
		if not _grid.has_tile(cell):
			continue
		var label := _cast_label(used)
		used += 1
		label.text = str(e["text"])
		label.position = cell_to_world(cell, surface_level(_grid, cell)) + Vector3(0.0, 1.2, 0.0)
		label.visible = true
	for i in range(used, _cast_label_pool.size()):
		_cast_label_pool[i].visible = false

func _cast_label(index: int) -> Label3D:
	if index < _cast_label_pool.size():
		return _cast_label_pool[index]
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 48
	label.pixel_size = 0.005
	label.outline_size = 12
	label.modulate = Color(0.85, 0.6, 1.0)
	_highlight_root.add_child(label)
	_cast_label_pool.append(label)
	return label

func _highlight_quad(index: int) -> MeshInstance3D:
	if index < _highlight_pool.size():
		return _highlight_pool[index]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := MeshInstance3D.new()
	quad.mesh = _highlight_mesh
	quad.material_override = mat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_highlight_root.add_child(quad)
	_highlight_pool.append(quad)
	return quad

# --- Camera ------------------------------------------------------------------

func _build_camera_rig() -> void:
	_rig = Node3D.new()
	_rig.name = "CameraRig"
	_rig.rotation_degrees = Vector3(-tilt, yaw_degrees, 0.0)
	add_child(_rig)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = CAM_FOV
	camera.near = 0.5
	camera.far = 200.0
	camera.cull_mask = MAIN_LAYER_BIT | SPRITE_LAYER_BIT   # the mask copies live on layer 2 and are not drawn here
	_rig.add_child(camera)
	cam_dist = _distance
	add_to_group(LENS_GROUP)
	camera.current = true
	# Lights units only (layer 4), always from the camera's side, so no camera angle leaves a unit in the dark.
	var unit_light := DirectionalLight3D.new()
	unit_light.name = "UnitLight"
	unit_light.light_color = Color(1.0, 0.95, 0.88)
	unit_light.light_energy = SPRITE_LIGHT_ENERGY
	unit_light.light_cull_mask = SPRITE_LAYER_BIT
	unit_light.shadow_enabled = false
	camera.add_child(unit_light)
	if WATERCOLOR:
		var ink := GbcInk.new()
		ink.setup(PS1_HEIGHT)
		camera.add_child(ink)

## The lens. Orthographic (owner, 2026-11-21): a low-res pixel is the same world size at every depth, so the pixel snap holds
## over the whole screen and a moving camera never crawls; a perspective camera snaps exactly only at the focus distance.
## The focus is framed exactly as a CAM_FOV perspective camera would frame it. The player picks it in Settings (Camera: isometric /
## perspective, GameSettings.camera_ortho). Debug: CAM_LENS env = "ortho" or a field of view in degrees, over the setting.
const GameSettings = preload("res://scripts/run/game_settings.gd")
const LENS_GROUP := &"stage_lens"   # GameSettings.toggle_camera calls apply_lens on every stage in it

## A tool's own lens over everything else (scripts/tools/ortho_lab.gd): "ortho" or degrees; "" = none.
static var lens_override := ""

## "ortho", or a perspective field of view in degrees.
static func _lens() -> String:
	if lens_override != "":
		return lens_override
	var env := OS.get_environment("CAM_LENS")
	if env != "":
		return env
	return "ortho" if GameSettings.camera_ortho() else str(CAM_FOV)

## The framing distance: how far a CAM_FOV camera would stand. Everything zooms and glides this; the lens turns it into the camera.
var cam_dist := 0.0:
	set(value):
		cam_dist = value
		if camera == null:
			return
		var lens := _lens()
		if lens == "ortho":
			camera.projection = Camera3D.PROJECTION_ORTHOGONAL
			camera.size = 2.0 * value * tan(deg_to_rad(CAM_FOV) * 0.5)
			camera.position.z = value
		else:
			camera.projection = Camera3D.PROJECTION_PERSPECTIVE
			camera.fov = lens.to_float() if lens.is_valid_float() else CAM_FOV
			camera.far = 200.0 * _lens_k()
			camera.position.z = value * _lens_k()

## The setting changed: the camera takes the new lens now, framing the same place.
func apply_lens() -> void:
	if camera == null:
		return
	cam_dist = cam_dist
	_fit_shadows()
	_snap_camera()

## How much further a narrower perspective camera stands than a CAM_FOV one (1 for CAM_FOV and ortho).
static func _lens_k() -> float:
	var lens := _lens()
	if not lens.is_valid_float():
		return 1.0
	return tan(deg_to_rad(CAM_FOV) * 0.5) / tan(deg_to_rad(lens.to_float()) * 0.5)

## The framing distance as the camera stands now (tools set camera.position.z directly).
func _camera_dist() -> float:
	return camera.position.z / _lens_k()

## [steeper, flatter]. A tool that pans with W / S sets its own; empty = no tilting.
var tilt_keys: Array = [KEY_W, KEY_S]

## direction: +1 or -1. Only the camera moves; nothing in the game reads it.
func snap_yaw(direction: int) -> void:
	yaw_target += 90.0 * direction
	_kept_yaw = yaw_target
	if _yaw_tween != null:
		_yaw_tween.kill()
	_yaw_tween = create_tween()
	_yaw_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_yaw_tween.tween_property(self, "yaw_degrees", yaw_target, CAM_YAW_TIME)

func zoom(factor: float) -> void:
	_distance = clampf(_distance * factor, CAM_MIN_DIST, CAM_MAX_DIST)
	cam_dist = _distance
	_kept_distance = _distance
	_snap_camera()   # a low-res pixel is a new size in world units now
	_fit_shadows()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and key.keycode in tilt_keys:   # repeats too: holding glides
			tilt += TILT_STEP if key.keycode == tilt_keys[0] else -TILT_STEP
		if key.pressed and not key.echo:
			match key.keycode:
				KEY_Q:
					snap_yaw(1)
				KEY_E:
					snap_yaw(-1)
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed:
			match button.button_index:
				MOUSE_BUTTON_WHEEL_UP:
					zoom(ZOOM_FACTOR)
				MOUSE_BUTTON_WHEEL_DOWN:
					zoom(1.0 / ZOOM_FACTOR)

# --- Look: light, environment, tilt-shift ------------------------------------

func _build_light_and_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.92, 0.78)
	sun.light_energy = 1.25
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_cull_mask = MAIN_LAYER_BIT
	sun.shadow_enabled = true
	sun.shadow_blur = 1.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_sun = sun
	_fit_shadows()
	add_child(sun)

	var sky := Color(0.70, 0.80, 0.90)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.64, 0.80)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = false   # threshold 1.0 on an LDR Compatibility frame never triggers, but the passes cost full-screen blurs
	env.glow_intensity = 0.5
	env.glow_strength = 0.9
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.fog_enabled = true
	env.fog_light_color = sky
	env.fog_density = 0.006
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.05
	if WATERCOLOR:
		# The filter works on plain colours: a paper backdrop, nothing that shifts them on the way.
		env.background_color = BACKDROP
		sun.light_color = WATERCOLOR_LIGHT
		env.ambient_light_color = WATERCOLOR_LIGHT
		env.ambient_light_energy = WATERCOLOR_AMBIENT_ENERGY
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		env.fog_enabled = false
		env.adjustment_enabled = false
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

## Compatibility has no DoF blur, so blur by screen-space distance from a horizontal band.
## Layer 0 sits below the UI CanvasLayer (layer 1), so the UI stays sharp.
func _build_tilt_shift() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TiltShift"
	layer.layer = 0
	add_child(layer)
	var rect := ColorRect.new()
	layer.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = TILT_SHIFT_SHADER
	var mat := ShaderMaterial.new()
	if WATERCOLOR:
		mat.shader = WATERCOLOR_SHADER
		mat.set_shader_parameter("virtual_height", PS1_HEIGHT)
		if OS.get_environment("TILT_BLUR") != "":   # debug: try the tilt-shift blur (gbc_watercolor.gdshader tilt_blur_px)
			mat.set_shader_parameter("tilt_blur_px", float(OS.get_environment("TILT_BLUR")))
	else:
		mat.shader = shader
		mat.set_shader_parameter("ps1_height", PS1_HEIGHT)
		mat.set_shader_parameter("color_levels", PS1_COLOR_LEVELS)
		mat.set_shader_parameter("dither_strength", PS1_DITHER)
	if _mask_vp != null:
		mat.set_shader_parameter("unit_mask", _mask_vp.get_texture())
		mat.set_shader_parameter("use_unit_mask", true)
		mat.set_shader_parameter("debug_mask", PS1_DEBUG_MASK)
	_ps1_mat = mat
	rect.material = mat

## Pixel jitter (the reel's fix): the camera only moves in whole low-res pixels, so every edge keeps its pixels instead of
## picking new ones each frame; the finished picture is slid by the leftover (gbc_watercolor.gdshader), so motion stays smooth.
## The rig glides freely; the camera inside it steps back to the last whole pixel, measured at the focus distance (exact there,
## close around it: the camera keeps its perspective). screen_slide: that slide in viewport units, for whatever puts UI where a
## 3D thing is drawn (subtract it from unproject_position) or reads the mouse (add it before project_ray_*).
static var screen_slide := Vector2.ZERO

## Godot steps tweens AFTER every node's _process, so the snap in _process measured where a gliding rig was last frame:
## the camera sat off the whole-pixel grid by one frame's glide and edges crawled (explore's follow camera glides all the time).
## Each camera tween ends with this method tweener, which runs after its property tweeners in the same step.
func _resnap(_t: float) -> void:
	_snap_camera()

func _snap_camera() -> void:
	if _ps1_mat == null or camera == null or not WATERCOLOR or PS1_HEIGHT <= 0.0:
		return
	if OS.get_environment("PIXEL_SNAP") == "0":
		return   # debug: the old behaviour, to compare
	var rows_px := float(get_viewport().get_texture().get_size().y)
	if rows_px <= 0.0:
		return
	var cell := maxf(roundf(rows_px / PS1_HEIGHT), 1.0)   # screen pixels per low-res pixel, as the shader
	var texel := 2.0 * camera.position.z * tan(deg_to_rad(camera.fov) * 0.5) * cell / rows_px   # a low-res pixel, in world units at the focus
	if camera.projection == Camera3D.PROJECTION_ORTHOGONAL:
		texel = camera.size * cell / rows_px   # the same size at every depth: the snap is exact everywhere
	if texel <= 0.0:
		return
	var b := _rig.global_transform.basis
	var gx := _rig.global_position.dot(b.x.normalized()) / texel
	var gy := _rig.global_position.dot(b.y.normalized()) / texel
	var fx := gx - floorf(gx)
	var fy := gy - floorf(gy)
	camera.position.x = -fx * texel   # back to the last whole pixel (rig-local: x right, y up)
	camera.position.y = -fy * texel
	_ps1_mat.set_shader_parameter("snap_shift", Vector2(fx, -fy))
	_ps1_mat.set_shader_parameter("cam_cell", Vector2(floorf(gx), -floorf(gy)))
	var vp := get_viewport().get_visible_rect().size
	screen_slide = Vector2(fx, -fy) * cell * vp.y / rows_px

# --- Unit mask (keeps units out of the PS1 filter) ---------------------------
# A second camera in a hidden SubViewport re-draws the scene as flat shapes: terrain in black,
# unit silhouettes in white. Because the terrain copy is drawn too, a unit behind a wall is hidden
# in the mask exactly as it is in the real picture. The tilt-shift/PS1 shader reads this mask and
# leaves white pixels alone.

func _window_pixels() -> Vector2i:
	var win := get_window()
	var px := Vector2i(win.size) if win != null else Vector2i(1280, 720)
	return Vector2i(maxi(int(px.x * MASK_SCALE), 2), maxi(int(px.y * MASK_SCALE), 2))

func _build_unit_mask() -> void:
	_mask_vp = SubViewport.new()
	_mask_vp.name = "UnitMask"
	_mask_vp.own_world_3d = false          # draws the same world as the main view
	_mask_vp.transparent_bg = false
	_mask_vp.msaa_3d = Viewport.MSAA_DISABLED
	_mask_vp.gui_disable_input = true
	_mask_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_mask_vp.size = _window_pixels()
	add_child(_mask_vp)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.BLACK
	_mask_cam = Camera3D.new()
	_mask_cam.environment = env
	_mask_cam.cull_mask = MASK_LAYER_BIT   # only the flat copies
	_mask_vp.add_child(_mask_cam)
	_mask_cam.current = true

	_mask_black = StandardMaterial3D.new()
	_mask_black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mask_black.albedo_color = Color.BLACK
	_mask_terrain = Node3D.new()
	_mask_terrain.name = "MaskTerrain"
	add_child(_mask_terrain)

	var win := get_window()
	if win != null:
		win.size_changed.connect(func() -> void: _mask_vp.size = _window_pixels())
	RenderingServer.frame_pre_draw.connect(_sync_unit_mask)

## Black, unlit boxes the same size and place as the terrain blocks (see terrain_tiles.gd).
## One MultiMesh per block type (5 draw calls) instead of one node and draw call per tile.
func _build_mask_terrain(grid: Grid) -> void:
	if _mask_terrain == null:
		return
	for child in _mask_terrain.get_children():
		child.queue_free()
	var by_block: Dictionary = {}   # block id -> Array[Transform3D]
	for cell: Vector2i in grid.heights.keys():
		if Grid.is_upper(cell) or grid.bare.has(cell):
			continue
		var block: int = Block.WALL
		if not grid.walls.has(cell):
			block = TerrainTiles.block_of(grid.height_at(cell))
		var top := block_level(block) * STEP
		if not by_block.has(block):
			by_block[block] = []
		(by_block[block] as Array).append(Transform3D(Basis.IDENTITY, Vector3(cell.x, (top - BASE_DEPTH) * 0.5, cell.y)))
	for block: int in by_block.keys():
		var xforms: Array = by_block[block]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _mask_mesh(block)
		mm.instance_count = xforms.size()
		for i in xforms.size():
			mm.set_instance_transform(i, xforms[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.layers = MASK_LAYER_BIT
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mask_terrain.add_child(mmi)

func _mask_mesh(block: int) -> BoxMesh:
	if not _mask_meshes.has(block):
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.0, block_level(block) * STEP + BASE_DEPTH, 1.0)
		mesh.material = _mask_black
		_mask_meshes[block] = mesh
	return _mask_meshes[block]

## A white copy of the unit's sprite on the mask layer, riding on the same holder.
func _add_mask_proxy(u: Unit, holder: Node3D, sprite: Sprite3D, tex: Texture2D) -> void:
	if _mask_vp == null:
		return
	var white := _silhouette(tex)
	if white == null:
		return
	var proxy := Sprite3D.new()
	proxy.texture = white
	proxy.pixel_size = sprite.pixel_size
	proxy.billboard = sprite.billboard
	proxy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	proxy.shaded = false
	proxy.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	proxy.double_sided = true
	proxy.region_enabled = sprite.region_enabled
	proxy.region_rect = sprite.region_rect
	proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	proxy.layers = MASK_LAYER_BIT
	proxy.position = sprite.position
	holder.add_child(proxy)
	_proxies[u] = proxy

## Same pixels as `tex`, every visible one turned white.
func _silhouette(tex: Texture2D) -> Texture2D:
	if _silhouettes.has(tex):
		return _silhouettes[tex]
	var img := tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var data := img.get_data()
	for i in range(0, data.size(), 4):
		data[i] = 255
		data[i + 1] = 255
		data[i + 2] = 255
	var white := ImageTexture.create_from_image(Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, data))
	_silhouettes[tex] = white
	return white

## Runs right before each frame is drawn, so the mask uses this frame's camera and sprite poses
## (not last frame's) and cannot trail behind during hops, zooms and shakes.
func _sync_unit_mask() -> void:
	if _mask_cam == null or camera == null:
		return
	_mask_cam.global_transform = camera.global_transform
	_mask_cam.projection = camera.projection
	_mask_cam.fov = camera.fov
	_mask_cam.size = camera.size
	_mask_cam.near = camera.near
	_mask_cam.far = camera.far
	_mask_cam.h_offset = camera.h_offset
	_mask_cam.v_offset = camera.v_offset
	for u: Unit in _proxies.keys():
		var proxy: Sprite3D = _proxies[u]
		var sprite: Sprite3D = _sprites[u]
		proxy.position = sprite.position
		proxy.rotation = sprite.rotation
		proxy.scale = sprite.scale
		# A hidden or faded unit leaves no mask: else the full-resolution ground showed through where it was, a green sliver
		# (owner, 2026-11-20, Light Step's dissolve).
		proxy.visible = sprite.visible and sprite.modulate.a > 0.5
		proxy.flip_h = sprite.flip_h
		proxy.flip_v = sprite.flip_v
		if _rims.has(u):
			var rim: Sprite3D = _rims[u]
			rim.modulate = sprite.modulate
			rim.flip_h = sprite.flip_h
			rim.flip_v = sprite.flip_v
		if proxy.region_rect != sprite.region_rect:
			proxy.region_rect = sprite.region_rect
