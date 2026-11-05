extends RefCounted
## Step 5a tunables: path routing (scripts/world/overworld_paths.gd). Cells are terrain cells, heights are voxels (heights_vox).
## One cell step = the move between two 4-adjacent cells. Costs are path cost units; one plain flat step costs STEP_COST.
## Terrain steps are 0 or 3..6 voxels (Style.ISLAND_STEP_*), mesa faces 8..14, so MAX_STAIR_RISE = one terrace step.

## --- Cost ------------------------------------------------------------------------------------------------------------------
const STEP_COST := 1.0
const TURN_COST := 0.6                 # heading change: the wiggle of a path comes from this and the terrain terms, never from noise
## Rise per cell step |dh|. 0 = flat. 1..RISE_SMALL_MAX: cheap. RISE_SMALL_MAX+1..MAX_STAIR_RISE: stairs, expensive.
## Above MAX_STAIR_RISE: forbidden in the strict pass; later passes allow up to TUNNEL_MAX_RISE as kind LONG (step 5c: tunnel / switchback).
const RISE_SMALL_MAX := 2
const RISE_SMALL_COST := 0.5           # per voxel
const MAX_STAIR_RISE := 6
const RISE_LARGE_BASE := 2.0           # added once to a stair step
const RISE_LARGE_COST := 1.5           # per voxel above RISE_SMALL_MAX
const TUNNEL_MAX_RISE := 14            # = Style.MESA_RISE_MAX
const TUNNEL_BASE_COST := 12.0
const TUNNEL_COST := 3.0               # per voxel
## Terrain terms, added to a step onto a cell no earlier path uses.
const FOREST_COST := 0.8               # biome FOREST
const DEEP_FOREST_EXTRA := 0.5         # region DEEP_FOREST on top
const ROCK_COST := 0.3                 # biome ROCK
## Cell of an earlier path: the step costs STEP_COST * REUSE_MULT (rise included), terrain terms waived: paths merge.
## Keep <= 1: the A* heuristic assumes no step is cheaper than STEP_COST * REUSE_MULT.
const REUSE_MULT := 0.5
## Dice board maps: every board edge must keep its own spaces (a merged road would join routes the board keeps apart: locks, one-way
## drops, dead-end spurs), so a cell of an earlier path costs this much more instead. > 1 keeps the A* heuristic admissible.
const BOARD_REUSE_MULT := 8.0
## Dice board maps: extra cost of a free cell 4-adjacent to an earlier road (roads keep a lane apart instead of hugging).
const BOARD_NEAR_COST := 3.0
## Dice board max road length: a road longer than BOARD_DETOUR_MAX x the city-block distance between its rooms + BOARD_DETOUR_PAD cells is
## routed again with the plain costs and the shorter path is kept.
const BOARD_DETOUR_MAX := 1.8
const BOARD_DETOUR_PAD := 12.0
## A door cell an earlier path already leaves by costs this much per earlier use (spreads doors, still allows reuse).
const DOOR_REUSE_COST := 3.0
## Entry zones (terrain meta "entry_zones", written by the castle: one id per ward / summit cell, 0 = none). A step from outside a zone into it
## costs ENTRY_REUSE_COST per earlier path that entered that zone within ENTRY_SPREAD_CELLS (city-block) of the cell: later paths spread over
## other ways in (castle C5: no opening serves more than 40% of the paths), still allowed to share one when nothing else exists.
const ENTRY_REUSE_COST := 12.0
const ENTRY_SPREAD_CELLS := 2
## Cells within FOREIGN_RING_CELLS of a footprint that is not one of the path's ends cost this much extra (never hard blocked).
const FOREIGN_RING_CELLS := 1
const FOREIGN_RING_COST := 2.0

## --- Water -----------------------------------------------------------------------------------------------------------------
## Water is never entered cell by cell. A straight run of 1..span water cells with dry land on the far side is one bridge move.
## Bank to bank height difference must be <= BRIDGE_MAX_DH. Cost = BRIDGE_BASE_COST + span * BRIDGE_CELL_COST (+ landing terrain term).
const MAX_BRIDGE_SPAN := 3
const MAX_BRIDGE_SPAN_RELAXED := 6     # last pass only
const BRIDGE_MAX_DH := 2
const BRIDGE_BASE_COST := 4.0
const BRIDGE_CELL_COST := 2.0

## --- Search ----------------------------------------------------------------------------------------------------------------
## First try inside both footprints grown by BOX_PAD cells, then the whole grid.
const BOX_PAD := 10

## --- Debug (overlay: scripts/world/debug/overworld_paths_debug.gd) ------------------------------------------------------
const ROAD_COLOR := Color(1.0, 0.55, 0.1, 0.85)
const TRAIL_COLOR := Color(0.1, 0.85, 0.95, 0.85)
const BRIDGE_COLOR := Color(1.0, 1.0, 1.0, 0.9)
const LONG_COLOR := Color(1.0, 0.1, 0.8, 0.9)
const FALLBACK_COLOR := Color(1.0, 0.1, 0.1, 0.9)
const DEBUG_LIFT := 0.12

## --- Step 5c-2: tunnels (scripts/world/overworld_pathvox.gd, applied in overworld_voxel_terrain.gd) ----------------------------------------------
## A KIND_LONG step (rise above MAX_STAIR_RISE, only routed when no stair-able slope exists, pass 1) is a tunnel through the higher ground instead
## of an open trench: the stair floor is kept, TUNNEL_HEAD voxels of air are carved above it and the ground above stays as the roof. Switchbacks
## need no extra code: the strict A* pass (rise <= MAX_STAIR_RISE per step) already zigzags up terraces whenever it can; LONG is the fallback.
## A column is a tunnel column when it lies in the reach of a LONG step and the ground above the floor is at least TUNNEL_HEAD + TUNNEL_ROOF
## voxels thick. Where the ground is thinner (the mouth) the stair stays an open trench, so the portal is the end of the roof.
const TUNNEL_HEAD := 3                 # air voxels above the floor (the 5c-3 headroom rule needs 2)
const TUNNEL_ROOF := 1                 # ground voxels left above the air
## false (owner): a climb through higher ground is cut open as a stair trench instead of a roofed tunnel, so the stairs are seen, not just the
## road stubs at both ends. The plan still flags the columns; only the roof is not kept.
const TUNNELS_ENABLED := false
const TUNNEL_REACH_EXTRA := 2          # path voxels beyond the stair (rise + landings) that still count as the LONG step's reach

## --- Step 5c-3: headroom + debug colours ------------------------------------------------------------------------------------
## Every walkable path voxel column (road / trail floor, bridge deck centre) has HEADROOM_VOX air voxels above it (scripts/world/overworld_headroom.gd).
## Props of the decor keep out of every cell a path column touches (the path plan's cells) plus one ring.
const HEADROOM_VOX := 2
## Overlay (F6, overworld_paths_debug.gd): stair steps and tunnel cells. Bridge / ford / long colours are above and in data/world/overworld_bridges.gd.
const STAIR_COLOR := Color(1.0, 0.95, 0.2, 0.85)
const TUNNEL_COLOR := Color(0.6, 0.3, 1.0, 0.9)

## --- Step 5c-4: path ghost (scripts/world/overworld_path_ghost.gd) -------------------------------------------------------------------
## Stairs are cut into the higher ground, so from the low side the plateau can hide them. The ghost redraws the floor of every cut column (and every
## tunnel column) as a see-through tan quad that ignores depth, so the path stays readable behind land. GHOST_KEY toggles it.
const GHOST_ENABLED := false           # owner: the see-through stair stripes read as stray stairs over the open trench
const GHOST_MIN_CUT := 2               # voxels of ground over the floor from which a column is drawn (1 = every shallow stair too)
const GHOST_ALPHA := 0.55
const GHOST_LIFT := 0.02               # world units over the floor
const GHOST_KEY := KEY_F4

## --- Step 5b: voxelized roads, trails, stairs (scripts/world/overworld_pathvox.gd) ---------------------------------------------
## Everything here is in voxels (VOXEL_SIZE 0.25, one terrain cell = 4 voxels). Paths are painted into the voxel columns as surface material
## (OverworldVoxel.ROAD / TRAIL), never raised. A height change is a stair of 1 voxel per step along the path (cut into the higher ground, so
## the unchanged columns beside it stand as side walls), with a flat landing after every LANDING_EVERY steps when there is room.
const ROAD_WIDTH_VOX := 8              # across the path, rounded down to an even number. 8 = 2 cells, 12 = 3 cells (CORE: roads 2-3 wide)
const TRAIL_WIDTH_VOX := 4             # 1 cell
const LANDING_EVERY := 4               # a flat landing after this many 1-voxel steps (only the room on the upper plateau is used)
const LANDING_LEN := 2                 # voxels long
## A stair that has to climb onto a flat site platform the approach cell does not reach (apron lower than the platform) is built UP in the
## approach columns, at most this many voxels above the terrain there. Beyond that a gap is left and check() reports it.
const FILL_MAX := 4
## Tan paint. Roads lighter, trails darker; risers / side faces take the face light and SIDE_DARKEN on top.
const ROAD_TOP_COLOR := Color("ecdcb2")
const ROAD_ALT_COLOR := Color("e2d0a2")    # speckle, ALT_PCT of the columns
const TRAIL_TOP_COLOR := Color("c3a46c")
## Road outline (owner): the rim voxels of a road top are this much darker, where it meets ground (OUTLINE_GROUND) and where it runs next
## to another road that shares no room with it, so two roads side by side read as two.
const OUTLINE_ENABLED := false          # owner: outline removed (kept as a switch)
const OUTLINE_DARKEN := 0.22
const OUTLINE_GROUND := true
const TRAIL_ALT_COLOR := Color("b79862")
const SIDE_DARKEN := 0.12
const ALT_PCT := 14
const SALT := 0x50415448
## Reachable / walked road tint (run_map_view.gd): a flat ribbon of the road's top columns this far above them, in world units.
const RIBBON_LIFT := 0.03
