extends RefCounted
## Scale, path widths and site sizes for the voxel overworld. World units unchanged: 1 unit = one old cell.
const VOXEL_SIZE := 0.5            # = Stage3D.STEP; 2 x 2 voxels per old cell, one height level = one voxel
const VOXELS_PER_CELL := 2         # 1.0 / VOXEL_SIZE
const ROAD_WIDTH_MIN := 2          # voxels, cobble, story edges
const ROAD_WIDTH_MAX := 3
const TRAIL_WIDTH := 1             # voxels, dirt, battle-to-battle edges
## Minimum landmark footprints in voxels (x, z). RunTuning.ROOM_SIZES is a minimum; these are larger.
const SITE_SIZE := {
	"START": Vector2i(8, 8),       # landing camp
	"SHOP": Vector2i(20, 20),      # village
	"CAMPFIRE": Vector2i(12, 12),  # shrine
	"BOSS": Vector2i(28, 28),      # fortress
	"RIVAL_CAMP": Vector2i(8, 8),  # dice board: a rival's home camp (same camp prefabs as START)
	"CASTLE_GATE": Vector2i(20, 20), # dice board: the castle gate (prefab castle_heavy_gatehouse, 20 x 18)
	"BATTLE": Vector2i(4, 4),      # banner / campfire / signpost / stone circle
	"ELITE": Vector2i(6, 6),       # ruined tower / braziered stone circle
	"ELITE_PASS": Vector2i(28, 28), # mountain pass set piece (prefab ruin_mountain_pass, 28 x 22, square so any turn fits)
	"ELITE_CAVE": Vector2i(16, 16), # carved cave gate massif (prefab scenery_cave_gate, 16 x 14)
	"BATTLE_ROTUNDA": Vector2i(24, 24), # ruined gothic rotunda (prefab ruin_gothic_rotunda, 24 x 24)
	"ELITE_FORT": Vector2i(26, 26), # ruined arena fortress (prefab ruin_arena_fortress, 26 x 24)
	"BATTLE_STAIRS": Vector2i(18, 18), # ruined courtyard stairway (prefab ruin_courtyard_stairway, 18 x 18)
	"BATTLE_TEMPLE": Vector2i(16, 16), # overgrown temple ruin (prefab ruin_overgrown_temple, 16 x 16)
	"BATTLE_TRUNK": Vector2i(18, 18), # overgrown hollow trunk (prefab scenery_hollow_trunk, 18 x 14)
	"BATTLE_CLIFF": Vector2i(20, 20), # cliff cave cove (prefab scenery_cliff_cave, 20 x 16)
	"BATTLE_ARCH": Vector2i(16, 16), # rock overhang with a ruined gothic arch (prefab ruin_overhang_arch, 16 x 14)
	"BATTLE_GATE": Vector2i(18, 18), # castle water gate (prefab castle_water_gate, 18 x 12)
	"BATTLE_SCAFFOLD": Vector2i(16, 16), # ruined scaffold tower courtyard (prefab ruin_scaffold_tower, 16 x 16)
	"BATTLE_TERRACE": Vector2i(16, 16), # ruined arched terrace (prefab ruin_arched_terrace, 16 x 14)
	"BATTLE_FLOOD": Vector2i(18, 18), # ruined flooded gate (prefab ruin_flooded_gate, 18 x 14)
	"BATTLE_CHAPEL": Vector2i(16, 16), # ruined chapel shrine (prefab ruin_chapel_shrine, 12 x 16)
	"BATTLE_CRAG": Vector2i(24, 24), # ruined crag castle (prefab ruin_crag_castle, 24 x 14)
	"BATTLE_HILL": Vector2i(22, 22), # ruined hilltop rotunda (prefab ruin_hilltop_rotunda, 22 x 22)
	"BATTLE_GATEHOUSE": Vector2i(20, 20), # heavy gatehouse (prefab castle_heavy_gatehouse, 20 x 18)
	"BATTLE_HALL": Vector2i(20, 20), # ruined elevated hall (prefab ruin_elevated_hall, 20 x 20)
}
## Special sites: per island, each key here takes one different node of its base type (elites: never a castle elite), picked by seed among
## the nodes build() places, and gets its set-piece prefab on its own footprint. No spot for that footprint = it falls back to the base type.
## ELITE_PASS_ENABLED = false: no special sites.
const ELITE_PASS_ENABLED := true
const SPECIAL_ELITES: Array[String] = ["ELITE_PASS", "ELITE_CAVE", "ELITE_FORT"]
const SPECIAL_BATTLES: Array[String] = ["BATTLE_ROTUNDA", "BATTLE_STAIRS", "BATTLE_TEMPLE", "BATTLE_TRUNK", "BATTLE_CLIFF", "BATTLE_ARCH", "BATTLE_GATE", "BATTLE_SCAFFOLD", "BATTLE_TERRACE", "BATTLE_FLOOD", "BATTLE_CHAPEL", "BATTLE_CRAG", "BATTLE_HILL", "BATTLE_GATEHOUSE", "BATTLE_HALL"]
## Special key -> base type key (room size, fallback).
const SPECIAL_BASE := {"ELITE_PASS": "ELITE", "ELITE_CAVE": "ELITE", "ELITE_FORT": "ELITE", "BATTLE_ROTUNDA": "BATTLE", "BATTLE_STAIRS": "BATTLE", "BATTLE_TEMPLE": "BATTLE", "BATTLE_TRUNK": "BATTLE", "BATTLE_CLIFF": "BATTLE", "BATTLE_ARCH": "BATTLE", "BATTLE_GATE": "BATTLE", "BATTLE_SCAFFOLD": "BATTLE", "BATTLE_TERRACE": "BATTLE", "BATTLE_FLOOD": "BATTLE", "BATTLE_CHAPEL": "BATTLE", "BATTLE_CRAG": "BATTLE", "BATTLE_HILL": "BATTLE", "BATTLE_GATEHOUSE": "BATTLE", "BATTLE_HALL": "BATTLE"}
const ELITE_PASS_SALT := 0x50415353
## Character regions (terrain variety without biomes).
const REGIONS: Array[String] = ["DEEP_FOREST", "CLIFF_TERRACES", "RIVER_VALLEY", "LAVENDER_GROVE", "VILLAGE_BASIN", "RUINED_HILL"]
## Per-stage seed salts: stage seed = master seed ^ salt.
const SALT_TERRAIN := 0x7E44A1
const SALT_SITES := 0x51735
const SALT_PATHS := 0x9A7B5
const SALT_PROPS := 0x960B5
## Routing grid stays on the coarse 1-unit cell grid; width is painted afterwards.
const ROUTE_CELL_VOXELS := 2

## --- Step 4a: candidate scoring (scripts/run/overworld_sites.gd) ----------------------------------------------------
## Cells below are terrain cells (1 cell = 4 voxels at OverworldVoxel.VOXEL_SIZE), heights are voxels. Footprint (cells) of a site =
## max(RunTuning.ROOM_SIZES / START_SIZE, ceil(SITE_SIZE / voxels per cell)). Each score term is 0..1; score = sum(weight * term).
## "near" (closeness to the layer / column anchor) is added per node; every other term is per type and cached as a heatmap.
const TYPE_KEYS: Array[String] = ["BATTLE", "ELITE", "CAMPFIRE", "SHOP", "BOSS", "ELITE", "RIVAL_CAMP", "CASTLE_GATE"]   # index = RunMap.NodeType (MINIBOSS: the node's site_key set piece, else ELITE)
const TYPE_START := "START"
const TYPE_ORDER: Array[String] = ["BOSS", "START", "CASTLE_GATE", "SHOP", "CAMPFIRE", "RIVAL_CAMP", "ELITE_PASS", "ELITE_CAVE", "ELITE_FORT", "ELITE", "BATTLE_ROTUNDA", "BATTLE_STAIRS", "BATTLE_TEMPLE", "BATTLE_TRUNK", "BATTLE_CLIFF", "BATTLE_ARCH", "BATTLE_GATE", "BATTLE_SCAFFOLD", "BATTLE_TERRACE", "BATTLE_FLOOD", "BATTLE_CHAPEL", "BATTLE_CRAG", "BATTLE_HILL", "BATTLE_GATEHOUSE", "BATTLE_HALL", "BATTLE"]   # greedy pick order, then by node id
## Anchors, share of the land box width (x = layer axis, west to east) and of the local land depth (z = column axis).
const ANCHOR_U_START := 0.05
const ANCHOR_U_FIRST := 0.14
const ANCHOR_U_LAST := 0.80
const ANCHOR_U_BOSS := 0.94
const ANCHOR_V_MIN := 0.20
const ANCHOR_V_MAX := 0.80
const ANCHOR_V_CENTRE := 0.5
const ANCHOR_JITTER_X := 0.12          # layer spacings per unit of MapNode.pos_jitter.x
const ANCHOR_JITTER_Z := 0.30          # column spacings per unit of MapNode.pos_jitter.y
const BAND_SMOOTH := 3                 # columns either side used for the local land depth
## Search band half-size = spacing * ORDER_FRAC (so two layers never overlap: west-east layer order), clamped.
const ORDER_FRAC_X := 0.40
const ORDER_FRAC_Z := 0.45
const RADIUS_MIN := 3
const RADIUS_X_MAX := 9
const RADIUS_Z_MAX := 9
const BOSS_NEAR_RX := 14               # cells; closeness falloff of the boss anchor when no mesa lies east
const BOSS_MESA_MIN_U := 0.55          # a mesa is a boss candidate when its centre lies east of this share of the land width
const BOSS_LAYER_GAP := 2              # cells between the last layer's search band and the boss mesa
const BOSS_EAST_BIAS := 0.45           # boss anchor = mesa centre + this share of the half width (east side)
const LAYER_SPAN_MIN := 0.30           # the layers keep at least this share of the width, whatever the mesa position
const START_BAND_FRAC := 0.16          # start site lies within this share of the land width from the west coast
const START_RADIUS_Z := 14
## Hard rules.
const RING_CLEAR := 1                  # cells around the footprint that must be land and dry (no water, no sea)
const RELIEF_MAX := {"RIVAL_CAMP": 2, "CASTLE_GATE": 2, "START": 2, "SHOP": 2, "CAMPFIRE": 2, "BATTLE": 2, "ELITE": 2, "ELITE_PASS": 3, "ELITE_CAVE": 2, "ELITE_FORT": 2, "BATTLE_ROTUNDA": 2, "BATTLE_STAIRS": 2, "BATTLE_TEMPLE": 2, "BATTLE_TRUNK": 2, "BATTLE_CLIFF": 2, "BATTLE_ARCH": 2, "BATTLE_GATE": 2, "BATTLE_SCAFFOLD": 2, "BATTLE_TERRACE": 2, "BATTLE_FLOOD": 2, "BATTLE_CHAPEL": 2, "BATTLE_CRAG": 2, "BATTLE_HILL": 2, "BATTLE_GATEHOUSE": 2, "BATTLE_HALL": 2, "BOSS": 2}   # voxels, max - min over the footprint
const RELIEF_SLACK_MAX := 1            # extra voxels the relaxation ladder may add (a cliff step is >= 3)
const MIN_GAP := 2                     # cells between two footprints
const BOSS_MIN_SIDES: Array[int] = [3, 2, 1, 0]   # cliff sides asked of the boss, relaxed in this order when nothing fits
## Term shapes.
const FLAT_REF := 8.0                  # relief over footprint + ring (voxels) that scores 0 for "flat"
const LOW_RANGE := 8.0                 # voxels above the lowland that score 0 for "low"
const WATER_NEAR_MIN := 2              # cells; "water" = 1 at this distance, 0 at WATER_NEAR_MAX and beyond
const WATER_NEAR_MAX := 8
const CROSS_MAX := 4                   # cells; "crossing" = 1 at ring distance from a river, 0 at CROSS_MAX
const SADDLE_REACH := 4                # cells either side of the centre
const SADDLE_RISE := 2                 # voxels both sides must rise
const FOOT_MAX := 5                    # cells; "foot" = 1 touching a mesa, 0 at FOOT_MAX
const HIGH_RADIUS := 6                 # cells, window for the local mean height
const HIGH_REF := 6.0                  # voxels above the local mean that score 1 for "high"
const CLIFF_DROP := 3                  # voxels; a side is a cliff when its outer ring is at least this much lower (or sea)
const SIDE_FRAC := 0.75                # share of the side's ring cells that must drop
const WEST_REACH := 0.12               # share of the land width over which "west" falls from 1 to 0
const CANDIDATES_KEPT := 16            # ranked candidates kept per node (4b re-picks from these)
const SKIPPED_KEPT := 6                # higher-ranked candidates skipped (spacing) kept for the explanation
## Weights per type. Negative = penalty. Terms: flat near region mesa low high water crossing saddle foot cliff_sides mesa_size west ledge
const WEIGHTS := {
	"START": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "low": 2.0, "west": 3.0, "region": 0.5},
	"SHOP": {"ledge": -1.0, "flat": 3.0, "near": 1.5, "region": 3.0, "low": 1.0, "water": 2.0, "mesa": -3.0},
	"CAMPFIRE": {"ledge": -1.0, "flat": 2.0, "near": 1.5, "region": 3.0, "high": 1.5, "mesa": -1.0},
	"BATTLE": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 1.0, "crossing": 1.5, "saddle": 1.0, "foot": 1.0, "mesa": -1.5},
	"ELITE": {"ledge": -1.0, "flat": 2.0, "near": 1.5, "region": 3.0, "mesa": 2.0, "crossing": 0.5, "foot": 0.5},
	"ELITE_PASS": {"ledge": -1.0, "flat": 2.0, "near": 1.5, "region": 3.0, "high": 2.0, "foot": 1.0},
	"ELITE_CAVE": {"ledge": -1.0, "flat": 2.0, "near": 1.5, "region": 3.0, "foot": 2.0, "high": 1.0},
	"ELITE_FORT": {"ledge": -1.0, "flat": 3.0, "near": 1.5, "region": 2.0, "mesa": 1.0, "crossing": 0.5},
	"BATTLE_STAIRS": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 1.5, "crossing": 1.0, "mesa": -1.0},
	"BATTLE_TEMPLE": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -1.0},
	"BATTLE_TRUNK": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -1.0},
	"BATTLE_CLIFF": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "foot": 1.5, "water": 1.0},
	"BATTLE_ARCH": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "foot": 1.5, "crossing": 0.5},
	"BATTLE_GATE": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "water": 2.0, "crossing": 1.0},
	"BATTLE_SCAFFOLD": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -1.0},
	"BATTLE_TERRACE": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -0.5},
	"BATTLE_FLOOD": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "water": 1.5, "crossing": 1.0},
	"BATTLE_CHAPEL": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -0.5},
	"BATTLE_CRAG": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "foot": 1.5, "crossing": 0.5},
	"BATTLE_HILL": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -0.5},
	"BATTLE_GATEHOUSE": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 1.5, "crossing": 2.0},
	"BATTLE_HALL": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -0.5},
	"BATTLE_ROTUNDA": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 2.0, "crossing": 1.0, "mesa": -1.0},
	"RIVAL_CAMP": {"ledge": -1.0, "flat": 2.0, "near": 3.0, "low": 1.0, "region": 0.5},
	"CASTLE_GATE": {"ledge": -1.0, "flat": 2.0, "near": 3.0, "crossing": 1.0, "region": 0.5},
	"BOSS": {"ledge": -1.0, "flat": 2.0, "near": 1.0, "mesa": 3.0, "mesa_size": 3.0, "cliff_sides": 4.0, "high": 1.0, "region": 0.5},
}
## Preferred region kinds per type: kind index (Style.REGION_*) -> 0..1. The "region" term is the share-weighted sum over footprint + ring.
const REGION_PREF := {
	"START": {4: 0.3},
	"SHOP": {4: 1.0, 2: 0.3},
	"CAMPFIRE": {3: 1.0, 1: 0.3},
	"BATTLE": {2: 0.5, 1: 0.4, 3: 0.2},
	"ELITE": {5: 1.0, 1: 0.3},
	"ELITE_PASS": {1: 1.0, 5: 0.6},
	"ELITE_CAVE": {1: 1.0, 5: 0.8, 0: 0.3},
	"ELITE_FORT": {5: 1.0, 4: 0.3},
	"BATTLE_STAIRS": {5: 1.0, 4: 0.4, 2: 0.3},
	"BATTLE_TEMPLE": {0: 1.0, 3: 0.6, 5: 0.4},
	"BATTLE_TRUNK": {0: 1.0, 2: 0.5},
	"BATTLE_CLIFF": {1: 1.0, 2: 0.6},
	"BATTLE_ARCH": {5: 1.0, 1: 0.6, 0: 0.3},
	"BATTLE_GATE": {2: 1.0, 4: 0.5},
	"BATTLE_SCAFFOLD": {4: 1.0, 5: 0.6},
	"BATTLE_TERRACE": {5: 1.0, 3: 0.5, 4: 0.3},
	"BATTLE_FLOOD": {2: 1.0, 5: 0.5},
	"BATTLE_CHAPEL": {3: 1.0, 0: 0.5, 5: 0.4},
	"BATTLE_CRAG": {1: 1.0, 5: 0.6},
	"BATTLE_HILL": {5: 1.0, 3: 0.5},
	"BATTLE_GATEHOUSE": {4: 1.0, 5: 0.5},
	"BATTLE_HALL": {5: 1.0, 4: 0.5},
	"BATTLE_ROTUNDA": {5: 1.0, 3: 0.5, 2: 0.3},
	"BOSS": {5: 0.6},
	"RIVAL_CAMP": {4: 0.3},
	"CASTLE_GATE": {5: 0.6, 4: 0.3},
}
## --- Step 4b: selection + edge-crossing check ---------------------------------------------------------------------------
const REPICK_POOL := 256               # ranked candidates per node a re-pick may choose from (CANDIDATES_KEPT is only the shown / hashed list)
const REPICK_MAX_STEPS := 64           # safety cap on re-picks per build; every re-pick lowers the crossing count, so it normally ends sooner

## --- Dice board (scripts/run/board/board_generator.gd: MapNode.uv set) ----------------------------------------------------
## A board node's band is a box of +- BOARD_BAND_R cells around its uv anchor (the old layer / column bands do not apply), grown by
## BOARD_BAND_GROW cells per extra try (BOARD_BAND_TRIES) when nothing fits. The anchor's v (0..1) spans this share of the local land depth.
const BOARD_BAND_R := 6
const BOARD_BAND_GROW := 6
const BOARD_BAND_TRIES := 3
const BOARD_U_FIRST := 0.08          # the board's u 0 (its first rooms) sits this share of the land width in (layered maps: ANCHOR_U_FIRST)
const BOARD_V_MIN := 0.06
const BOARD_V_MAX := 0.94
## Special battle set pieces (SPECIAL_BATTLES) on a board map: at most this many (the board has ~3x the rooms on the same land).
const BOARD_SPECIAL_BATTLES := 5
## Empty cells between two board footprints (MIN_GAP is 2): the shortest road between neighbouring rooms, so no road is one or two squares
## long (owner: "there should be a minimum length of road").
const BOARD_MIN_GAP := 4
## Two board rooms joined by a road keep at least this many empty cells between their footprints: the shortest road (owner: "minimum length
## of road is still small"). About 2 spaces at SEG_SPACING 4.5.
const BOARD_EDGE_GAP := 9
