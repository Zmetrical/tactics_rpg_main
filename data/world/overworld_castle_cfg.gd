extends RefCounted
## Castle on a layered mountain (prompt pack v4, section 0 NATURAL RULES). Tunables ONLY; code in scripts/world/overworld_castle.gd (massif plan,
## heightfield, wards, stairs, validator) and scripts/world/overworld_castle_wards.gd (structure builds, ruin). Cells are terrain cells (4 voxels),
## heights and sizes are voxels unless the name says CELLS. Every distance = base x SPACING_SCALE (x multiplier).
## false = no castle: the boss keeps the fortress prefab, terrain / plan hashes are the same as before the castle existed.
const ENABLED := true
const SALT_CASTLE := 0x43535446
const SPACING_SCALE := 1.0
## --- Massif (section 0 terrain) ------------------------------------------------------------------------------------------------
## Foot radius (voxels) of the rock mass, seeded in this range. The radius is not a circle: it is stretched on the long-slope side, shrunk on the
## cliff side, then wobbled by MASSIF_HARMONICS low-frequency angle harmonics. The summit stays on the boss footprint, so the mass (and its
## centroid) leans away from the boss anchor.
const MASSIF_FOOT_RADIUS := Vector2i(40, 70)
const MASSIF_GENTLE_STRETCH := 0.9          # radius x (1 + this) on the long-slope side
const MASSIF_STEEP_SHRINK := 0.5            # radius x (1 - this) on the cliff side
const MASSIF_GENTLE_JITTER_DEG := 40        # long-slope direction = cliff direction + 180 +- this
## The castle faces the player's spawn (START site): long-slope side = the direction to START +- FRONT_JITTER_DEG, cliff behind it.
const FRONT_JITTER_DEG := 15.0
const MASSIF_HARMONICS := 3
const MASSIF_WOBBLE := 0.18                 # amplitude of each harmonic (share of the radius)
const MASSIF_MIN_CLIFF_CELLS := 3           # cliff-side radius never closer than this to the summit edge
## Height profile along the radius u (0 summit edge .. 1 foot): h = L0 x (1 - u^p). p is high on the cliff side (stays high, then a sheer drop),
## near 1 on the long-slope side (long even slope).
const PROFILE_POW_STEEP := 4.0
const PROFILE_POW_GENTLE := 1.15
## Summit block (castle_ref.png: the keep stands on a tall sheer rock block, the ward layers stack around its base; no wide flat top). Share of
## the profile taken by (1 - u)^PROFILE_POW_BLOCK, which drops fast just outside the summit. 0 = the plain profile above (wide mesa top).
const SUMMIT_BLOCK := 0.6
const PROFILE_POW_BLOCK := 3.0
## Ridged rock noise on top of the profile (voxels), zero at the summit edge and at the foot, so neither moves.
const RIDGE_AMP := 7.0
const RIDGE_CELLS := 7.0                    # feature size in cells
## Blend ring (voxels) outside the foot radius where the mass fades back into the original ground.
const APRON := Vector2i(6, 10)
## Summit plateau: the boss footprint grown by SUMMIT_GROW cells, the grow picked per angle by noise (irregular outline, never a disc).
const SUMMIT_GROW := Vector2i(1, 2)
## Layers above the foot (voxels): L0 summit, L1 highest ward terrace, L2, L3 lowest. Seeded inside the ranges, all >= LAYER_MIN_GAP_H apart.
## Picked as random integers, never forced to multiples of anything.
const LAYER_HEIGHTS: Array[Vector2i] = [Vector2i(30, 44), Vector2i(22, 30), Vector2i(14, 22), Vector2i(7, 12)]
const LAYER_MIN_GAP_H := 6
## Terraces are the flat share of each height interval of the profile. The share is noise along the ledge, so a ledge is wide in one place and a
## sliver (or gone) in another. Range of the flat share:
const TERRACE_SHARE := Vector2(0.08, 0.9)
const TERRACE_SHARE_CELLS := 5.0            # noise feature size along the ledge, cells
## Faces between terraces: 0..FACE_STEPS_MAX intermediate steps per face (noise per cell: sheer in one place, stepped in another), plus a 1-2
## voxel jitter on face cells. Terrace tops stay flat (+-0).
const FACE_STEPS_MAX := 2
const FACE_JITTER := 1
## Cells kept untouched: other site footprints grown by KEEP_OFF_CELLS, water grown by WATER_CLEAR_CELLS, the grid border.
const KEEP_OFF_CELLS := 3
## Scree slope (voxels per cell) climbing out of every kept cell (sites, rivers) inside the massif: no site ends in a pit (<= MAX_STAIR_RISE).
const HOLE_SLOPE := 4
const WATER_CLEAR_CELLS := 1
const BORDER_CELLS := 2
## Fewer massif cells than this = no castle (fallback to the fortress prefab).
const MIN_ZONE_CELLS := 120
## Talus: peach rock piles at the foot of faces (1..TALUS_MAX high on the lower cell, thinning outward). Runs where the edge noise is above
## 1 - TALUS_PCT / 100, so piles are continuous heaps, not single voxels.
const TALUS_PCT := 30
const TALUS_MAX := 3
## Rock bulges: runs of face-foot columns (edge noise above 1 - BULGE_PCT / 100) with rock pushed out of the face, standing on the ground.
const BULGE_PCT := 12
const DETAIL_NOISE_VOX := 5.0               # feature size of the talus / bulge runs along the face, voxels
## --- Stairs (spines) --------------------------------------------------------------------------------------------------------------
## Routes from the summit to the foot, cut / built into the heightfield so the routed paths (MAX_STAIR_RISE) can climb them. Spine 0 = grand stair
## on the long-slope side, spine 1 = back stair on another flank. A spine winds: it keeps a heading for a seeded run, then turns.
const SPINES := 2
const SPINE_BACK_ANGLE_DEG := Vector2i(110, 160)   # back stair angle from the grand stair, seeded, either side
const SPINE_DROP_MAX := 4                   # voxels per cell step (< MAX_STAIR_RISE of data/world/overworld_paths.gd)
const SPINE_RUN := Vector2i(2, 5)           # cells before a turn
const SPINE_MAX_CELLS := 90
const STAIR_WIDTH := Vector2i(3, 4)         # voxels, uneven along the stair (C4: 3-4 wide)
const SPINE_TRY_STEP_DEG := 35.0            # a spine that cannot leave the summit retries this much either side, wider each try
## Placement reaches (cells, x the cell size in voxels): the gatehouse near its approach, towers / spires near the last one of their ward,
## the dominant spire near its cliff-side spot (MAIN_SPIRE_OFFSET = share of the boss footprint width from the centre towards the cliff).
const GATE_REACH_CELLS := 3
const CLUSTER_REACH_CELLS := 3
const MAIN_SPIRE_REACH_CELLS := 3
const MAIN_SPIRE_OFFSET := 0.45
## Path doors kept clear of structures: the boss door cell plus DOOR_RING_CELLS around it; a gatehouse door keeps DOOR_CLEAR_VOX voxels free
## in front of it.
const DOOR_RING_CELLS := 1
const DOOR_CLEAR_VOX := 2
## --- Wards --------------------------------------------------------------------------------------------------------------------
## Section 0b (6 elites, multi-directional). Index = terrace layer of this file: 0 summit, 1 highest ward layer .. 3 lowest. The pack's names:
## Layer 1 (lowest, entry) = index 3, Layer 2 = index 2, Layer 3 (highest, last fight before the boss) = index 1.
## Ward terraces per layer: 3 on the lowest, 2, 1 on the highest. Each ward hosts one castle ELITE node (RunTuning.CASTLE_ELITES).
const WARDS_PER_LAYER: Array[int] = [0, 1, 2, 3]
## Kinds: the highest ward is always the Bastion; the others are drawn from ELITE_KINDS, no two on one layer share a kind.
const SUMMIT_KIND := "SUMMIT"
const TOP_WARD_KIND := "BASTION"
const ELITE_KINDS: Array[String] = ["BARBICAN", "HALL", "CHAPEL_COURT", "ARCADE", "WATCH_KEEP"]
## Angles (degrees around the summit). Lowest layer: the main ward faces the approach (towards the last regular layer's sites), the others
## LOW_SPREAD apart, +- LOW_JITTER each. Middle layer: two wards MID_OFFSET from the lowest ones and MID_SPREAD apart (opposite flanks),
## +- MID_JITTER. Highest ward: on the cliff side.
const LOW_SPREAD := 120
const LOW_JITTER := 25
const MID_OFFSET := 60
const MID_SPREAD := 180
const MID_JITTER := 30
const WARD_ANGLE_SPREAD := 120              # (v4 one-ward layout) degrees between wards around the summit
const WARD_ANGLE_JITTER := 20
## Flood reach from the ward anchor (cells) and cells a ward needs, per layer (wards get wider higher up: 14-18, 16-20, 18-24 voxels).
const WARD_RADIUS_OF_LAYER: Array[int] = [0, 3, 3, 3]
const WARD_MIN_CELLS_OF_LAYER: Array[int] = [0, 12, 10, 10]
## Section 4 numbers (validator lines): ward footprint size per terrace layer (voxels, the longer side of the ward's bounding box; 0b: Layer 3
## 18-24, Layer 2 16-20, Layer 1 14-18) and ward height (tallest voxel over the ward floor) 10-20 (the Bastion's centre tower 14-20).
const WARD_SIZE_OF_LAYER: Array[Vector2i] = [Vector2i(0, 0), Vector2i(18, 24), Vector2i(16, 20), Vector2i(14, 18)]
const WARD_HEIGHT := Vector2i(10, 20)
const WARD_SIZE_SLACK := 4                  # voxels a ward may run over WARD_SIZE_OF_LAYER.y (owner: more elites get a ward)
const WARD_RADIUS_CELLS := 4                # (v4) flood reach from the ward anchor
const WARD_MIN_CELLS := 12                  # (v4) cells a ward needs (its ledge + pad)
## Ward stairs (0b): every RunMap edge between two castle elites is a stair from the lower ward up to the upper one, an edge to the boss a
## stair up to the summit, and every lowest-layer ward gets its own stair down to the foot on its side (its own approach). Each step one cell,
## <= SPINE_DROP_MAX voxels (cut / built), at most WARD_STAIR_MAX_CELLS cells, WARD_STAIR_TRIES headings tried.
## Footprint (cells) of a castle elite site on its ward: the node's room (paths, marker, pick rect). Smaller than the ELITE site footprint
## (4 x 4 cells), which is as big as a whole ward; still larger than SITE_SIZE ELITE (6 x 6 voxels).
const ELITE_SITE_CELLS := Vector2i(2, 2)
## Wards of one layer stay this far apart around the summit (degrees; the ward pick penalises closer anchors heavily).
const LOW_MIN_SEP := 95
const MID_MIN_SEP := 150
const WARD_STAIR_MAX_CELLS := 40
## Descents: the foot cell they end on lies within DESCENT_CONE_DEG of the ward's angle, every cell within STAIR_CONE_DEG; the search reaches
## DESCENT_REACH_CELLS beyond the zone.
const DESCENT_CONE_DEG := 45.0
const STAIR_CONE_DEG := 70.0
const DESCENT_REACH_CELLS := 8
## Ward pad: face cells within PAD_TOL voxels of the ward floor are cut / filled to it, so a ward has room while its outline still follows the
## ledge. Beyond PAD_CORE cells from the anchor the outline is bitten by noise.
const PAD_TOL := 5
const PAD_CORE := 1
const WARD_SETBACK := Vector2i(1, 2)        # voxels between a structure and the terrace edge (retaining wall shows)
const MIN_INNER_COLS := 64                  # C7: fewer free set-back columns than this = the ward builds up to its edge
const WARD_STRUCTURES := Vector2i(2, 4)     # structures per ward terrace (prefab style: fewer, bigger pieces; was 4-8)
## Summit: castle_ref.png crowns the whole top of the rock with a dense keep (hall, chapel, 5-7 capped towers / spires, curtain on the cliff edge),
## no bare plateau left. More structures than a ward terrace.
const SUMMIT_STRUCTURES := Vector2i(5, 7)   # prefab style (was 10-14)
const WARD_TRIES := 60                      # anchor tries per structure
## Lateral links: ward -> nearest stair spine, a wall-walk along the flank (cells, |dh| per step <= LINK_STEP_MAX).
const LINK_MAX_CELLS := 14
const LINK_STEP_MAX := 6
const LEDGE_BREAK_PCT := 40                 # share of wall-walk / parapet runs broken
const LEDGE_MAX_CELLS := 30                 # section 1 lateral links: ledge walk between neighbouring wards of one layer, cells
## Section 1 vertical links. Ward stairs get a flat landing cell after every LANDING_EVERY voxels of drop (a landing per flight). Stair cells cut
## at least COVER_CUT voxels into the rock get a covered run (stone lintel COVER_H voxels over the treads, 2 thick) where no path column sits.
const LANDING_EVERY := 4                    # (C1 LANDING_EVERY) voxels of drop per flight
## C1 keys. RETAIN_HEIGHT: retaining wall face depth under a ward edge (voxels, noise along the edge). GALLERY_SPAN_MAX: longest unsupported
## bridge / gallery span (voxels): a bay between two piers never exceeds it. STAIR_BREAK_PCT: share of stair runs the ruin breaks (C8; at least
## one intact route to the summit stays).
const RETAIN_HEIGHT := Vector2i(3, 8)
## C3: a face segment = a zone cell edge dropping >= FACE_MIN_DROP voxels (retaining wall candidate); a spike = a zone cell (off summit, wards,
## stairs) standing >= SPIKE_MIN over all four neighbours (test FAIL).
const FACE_MIN_DROP := 3
const SPIKE_MIN := 3
const GALLERY_SPAN_MAX := 10
const STAIR_BREAK_PCT := 30
const COVER_CUT := 4
const COVER_H := 3
## Section 1 towers: the first tower of a ward stands at its stair head (the ward's approach), within STAIR_TOWER_REACH voxels.
const STAIR_TOWER_REACH := 8
## Section 1 entries / ruin: BREACH_PCT of the retaining wall runs that are broken get a rubble ramp on the low side (stone heap from near the
## ward floor down, BREACH_LEN voxels out), the rest drop a low rubble slope.
const BREACH_PCT := 35
## C5 openings: where a routed path crosses into a ward / the summit. Next to the ward's gatehouse (GATE_NEAR_CELLS) = GATE (flanking piers
## GATE_PIER_H tall, roofed); elsewhere POSTERN_PCT = POSTERN (piers POSTERN_PIER_H), the rest BREACH (rubble heaps). ENTRY_SPREAD_MAX_PCT:
## with ENTRY_SPREAD_MIN_PATHS or more paths into one ward, no opening may serve more than this share (validator line).
const GATE_NEAR_CELLS := 1
const GATE_PIER_H := 8
const POSTERN_PIER_H := 6
## Arches over the ways (owner reference): the underside stays this many voxels over the path floor (the token walks under it).
const ARCH_CLEAR := 4
const POSTERN_PCT := 60
const ENTRY_SPREAD_MAX_PCT := 40
const ENTRY_SPREAD_MIN_PATHS := 4
const ENTRY_GROUP_CELLS := 2                # openings this close (city-block cells) are one way in
const BREACH_LEN := Vector2i(3, 6)
## Arched bridges (castle_ref.png: a stone viaduct spans the gap between two rock blocks). Between two massif cells of the same height (>= the
## L3 floor) on one axis, BRIDGE_SPAN_CELLS apart, every cell between them at least BRIDGE_CLEAR voxels lower. Longest spans first, BRIDGES at most,
## BRIDGE_GAP_CELLS apart. Deck one cell wide, parapets broken by LEDGE_BREAK_PCT / 2. Piers BRIDGE_PIER thick split the span into bays of about
## BRIDGE_BAY voxels; each bay is an arch (deck thickens towards the piers).
const BRIDGES := 2
const BRIDGE_SPAN_CELLS := Vector2i(2, 6)
const BRIDGE_CLEAR := 5
const BRIDGE_GAP_CELLS := 8
const BRIDGE_BAY := Vector2i(7, 9)
const BRIDGE_PIER := 2
## --- Structures (section 0 buildings) -----------------------------------------------------------------------------------------
## Sizes in voxels. Footprints are L, T or irregular masks; rectangles only for towers and spires.
const HALL_SIZE := Vector2i(9, 15)
const HALL_WALL_H := Vector2i(6, 9)
const CHAPEL_SIZE := Vector2i(7, 12)
const CHAPEL_WALL_H := Vector2i(7, 10)
const GATE_SIZE := Vector2i(6, 8)
const GATE_WALL_H := Vector2i(6, 8)
const ARCADE_LEN := Vector2i(7, 13)
const ARCADE_H := Vector2i(6, 10)            # tall colonnades (owner reference; was 4-6)
const ARCADE_BAY := 6                        # pier GRID + round-arch opening
const COURT_LEN := Vector2i(8, 16)
const COURT_H := Vector2i(2, 4)
const TOWER_SIZE := Vector2i(5, 7)          # round towers: odd diameters (owner reference)
## Round towers / spires / wall towers (owner reference): disc footprints, slate round cones (or crenellated flat tops).
const ROUND_TOWERS := true
const TOWER_H := Vector2i(8, 16)
const BASTION_CENTRE_H := Vector2i(14, 20)   # C7: the Bastion's first (centre) tower
const SPIRE_SIZE := Vector2i(5, 5)          # round, no thin spires (was 2-3)
const SPIRE_H := Vector2i(12, 26)
## Dominant summit spire: off-centre, its top above every other tower / spire top by >= MAIN_SPIRE_OVER. Capped by the world height (MAX_TOP_MARGIN).
## castle_ref.png: the keep tower rises about 0.5-0.7 x the summit cliff height above the summit, its cone roof about a third of that. 32-44
## (v4 table) read as a skyscraper next to a 30-44 mountain.
const MAIN_SPIRE_SIZE := Vector2i(7, 7)
const MAIN_SPIRE_H := Vector2i(18, 26)
const MAIN_SPIRE_OVER := 8                  # C6: >= 8 over every other tower / spire shaft top
## Cone caps on spires (castle_ref.png: every slender tower ends in a pointed blue-grey cone over a 1-voxel eave lip). The cone shrinks one
## voxel per side every CONE_PITCH rows, then a 1x1 needle of CONE_TIP rows. Ward towers keep the hipped ROOF_PITCH roof.
const CONE_PITCH := 2
const CONE_TIP := 2
const CONE_LIP := 1                         # eave overhang, voxels per side
const MAX_TOP_MARGIN := 12                  # voxels kept free under OverworldVoxel.MAX_HEIGHT
## Arched window rows on hall and chapel walls (castle_ref.png): openings WINDOW_W wide every WINDOW_EVERY voxels along a straight wall, sill
## WINDOW_SILL above the floor, WINDOW_H tall; the top row keeps only the middle column open (the arch). Walls under WINDOW_MIN_WALL stay blind.
const WINDOW_W := 3
const WINDOW_EVERY := 5
const WINDOW_SILL := 2
const WINDOW_H := 4
const WINDOW_MIN_WALL := 6
## Roofs: steep pointed / gabled, ROOF_PITCH voxels up per voxel in. ROOF_MISSING_PCT of the roofs are gone.
const ROOF_PITCH := 1                       # prefab style: 45 degree stepped gables like the village roofs (was 2)
const ROOF_MISSING_PCT := 30
## --- C9 outer perimeter (NOT part of the castle; scripts/world/overworld_castle_perimeter.gd, toggle CASTLE_PERIMETER in
## data/world/overworld_debug_config.gd) -------------------------------------------------------------------------------------------------
## Lone watchtowers on flat dry ground next to a road, OUTLYING_DISTANCE cells (x SPACING_SCALE) beyond the castle zone, WATCHTOWER_SPACING
## cells apart, each with a short wall stub; WATCHTOWER_BROKEN share of each is gone (top-down). Outer wall: low, 1 thick, on the zone ring
## OUTER_WALL_GAP cells out, only on the front arc (OUTER_WALL_ARC_DEG around the facing), broken by OUTER_WALL_BREAK_PCT, stops at water and
## cliffs (a drop >= OUTER_WALL_CLIFF between neighbour cells). Roads cut it (no gates).
const WATCHTOWERS := Vector2i(4, 10)
const OUTLYING_DISTANCE := Vector2i(4, 14)
const WATCHTOWER_SPACING := 6
const WATCHTOWER_SIZE := 4
const WATCHTOWER_H := Vector2i(8, 12)
const WATCHTOWER_BROKEN := Vector2(0.5, 0.7)
const STUB_LEN := Vector2i(4, 9)
const STUB_H := Vector2i(3, 4)
const BONFIRE_CLEAR_TOWERS := 6             # voxels (x SPACING_SCALE) an outlying ruin keeps from a bonfire footprint
## --- C9 v4.1 Outer Wall phase (scripts/world/overworld_castle_wall.gd, toggle CASTLE_OUTER_WALL in data/world/overworld_debug_config.gd) --------
## Distances in voxels x SPACING_SCALE (converted to cells in the code). The wall runs on the ground outside the massif zone (+ apron) at a gap
## of WALL_GAP from the zone edge (noise around the hill), bends inward around every bonfire (BONFIRE_CLEAR from its footprint, never under
## WALL_GAP_MIN; dropped there when it cannot) and around every other site (SITE_CLEAR). Openings: one per hosted Layer 1 elite on its own side
## (OPENING_ANGLE_TOL of its ward angle, OPENING_MIN_SPACING apart): GRAND gate (the elite facing START), then BREACH, then SIDE gate; plus
## DECOR_BREACHES. Paths may only cross the wall at an opening, and only at the opening of their own Layer 1 elite (terrain meta "wall_cells").
const WALL_GAP := Vector2i(14, 26)
const WALL_GAP_MIN := 8
const WALL_GAP_NOISE_DEG := 50.0             # angular feature size of the gap noise
const BONFIRE_CLEAR := 6
const SITE_CLEAR := 8                         # other (non-castle) sites
const WALL_CLIFF := 4                         # a ring cell next to a drop this big is a gap (the wall ends there)
const WALL_COVER := Vector2i(65, 85)          # % of the outline the wall covers (validator)
const WALL_H := Vector2i(7, 11)
const WALL_THICK := 3
const WALL_BAY_EVERY := Vector2i(4, 6)
const WALL_ARCH_W := Vector2i(2, 3)
const WALL_TOWER_EVERY := Vector2i(18, 30)
const WALL_TOWER_SIZE := Vector2i(5, 7)        # round (owner reference)
const WALL_TOWER_H := Vector2i(11, 16)
const WALL_TOWER_ROOF_PCT := 50               # towers with a cone; the rest crenellated, some snapped
const OPENING_MIN_SPACING := 24
const OPENING_ANGLE_TOL := 20.0
const GRAND_GATE_W := Vector2i(4, 5)
const SIDE_GATE_W := Vector2i(3, 4)
const BREACH_W := Vector2i(5, 9)
const GRAND_TOWER_SIZE := 7
const DECOR_BREACHES := Vector2i(1, 3)
const WALL_BREAK_PCT := Vector2i(25, 45)
const WALL_INTACT_RUN := 30                   # voxels: at least one stretch this long mostly intact per side (validator)
const WALL_EROSION := 0                       # prefab style: no per-column erosion, the ruin steps by GRID (was 3)
const WALL_IVY_PCT := 6
## --- C8 archetypes -------------------------------------------------------------------------------------------------------------
## One per castle, seeded (weights ARCHETYPE_WEIGHTS). HYRULE: tall central spire, tiered terraces (the defaults). SHELL: low keep (dominant
## spire x spire_h), fat towers (+tower_size), spires built as towers; massif_wobble kept at 1.0 (a rounder massif, 0.5 / 0.8, left too few
## ward ledges: seed 5 hosted 3 of 6 elites instead of 5). BROKEN_CROWN:
## many thin towers (extra_spires more per ward, spire base - 0 / dominant spire thinner), a big ruined hall (hall_size x), heavier ruin (+ruin).
const ARCHETYPES := {
	"HYRULE": {"massif_wobble": 1.0, "spire_h": 1.0, "tower_size": 0, "spire_as_tower": false, "extra_spires": 0, "main_size": 0, "hall_size": 1.0, "ruin": 0.0},
	"SHELL": {"massif_wobble": 1.0, "spire_h": 0.6, "tower_size": 2, "spire_as_tower": true, "extra_spires": 0, "main_size": 2, "hall_size": 1.0, "ruin": 0.0},
	"BROKEN_CROWN": {"massif_wobble": 1.0, "spire_h": 0.9, "tower_size": 0, "spire_as_tower": false, "extra_spires": 3, "main_size": -2, "hall_size": 1.3, "ruin": 0.15},
}
const ARCHETYPE_NAMES: Array[String] = ["HYRULE", "SHELL", "BROKEN_CROWN"]
const ARCHETYPE_WEIGHTS: Array[int] = [50, 25, 25]
## --- Ruin ----------------------------------------------------------------------------------------------------------------------
## Per structure a ruin amount in RUIN_AMOUNT (share of the wall height that can be gone); INTACT_PCT of the structures keep 0 (intact wings).
## The cut height follows low-frequency noise: big missing chunks, tapering wall ends.
const RUIN_AMOUNT := Vector2(0.1, 0.4)        # prefab style: lighter (owner: read as buildings, not rubble; was 0.25-0.9)
const INTACT_PCT := 50                       # (was 30); a ward's first structure and its gatehouse are always intact
const RUIN_CELLS := 3.0                     # noise feature size of the cut, voxels x this
const RUBBLE_PER_100 := 6                   # rubble 2x2 blocks dropped per 100 voxels removed (prefab style: few, chunky)
const RUBBLE_REACH := 4                     # voxels from the structure
const MOSS_PCT := 8                        # ruined wall tops / rubble that carry moss (BUSH)
const TREE_PCT := 35                        # roofless halls / courts with a tree growing through
## Ivy (castle_ref.png: green runs hanging down the cliff faces under the wards and on the walls). Painted into the face columns (BUSH), from the
## face top down VINE_LEN voxels, where the vine noise is above 1 - VINE_PCT / 100 (runs, not single voxels). Faces >= VINE_MIN_DROP only.
const VINE_PCT := 10
const VINE_LEN := Vector2i(2, 7)
const VINE_MIN_DROP := 5
## Trees at the foot and on the low ledges (castle_ref.png: pines, round crowns and wide blossom crowns around the base, none on the summit;
## blossom crowns pink again (owner reference), PLANK material with a castle-only pink tone). Massif zone
## cells no higher than the L3 floor, flat (4 neighbours within 1), off wards, spines, bridges, paths. Placed where the grove noise is above
## 1 - FOOT_TREE_PCT / 100 (groves, not a carpet), FOOT_TREE_SPACING voxels apart. Kinds by hash: pine / round / blossom (BLOSSOM_PCT).
const FOOT_TREE_PCT := 45
const FOOT_TREE_SPACING := 4
const FOOT_TREE_H := Vector2i(4, 8)
const BLOSSOM_PCT := 0                      # owner: no pink trees (was 35)
const PINE_PCT := 45
## --- Validator (C10 natural additions) ------------------------------------------------------------------------------------------
const CHECK_COMPACTNESS_MAX := 0.7
const CHECK_ELLIPSE_IOU_MAX := 0.85         # outline within 15% of its fitted ellipse = fail
const CHECK_CENTROID_MIN := 8               # voxels
const CHECK_LEDGE_RATIO_MIN := 3.0
const CHECK_SECTORS := 16
const CHECK_MIRROR_MAX := 0.6
const CHECK_MIN_STRUCTURES := 2             # prefab style (owner): fewer, bigger pieces (was 4)
## --- Colours (castle voxels only; StampCfg.TONES stay for the prefabs) ---------------------------------------------------------
## Grey stone, slate roofs, peach rock, moss. TONE_COURSES false (owner): castle voxels take the first tone only (the second tone's course
## bands and top speckle read as a checker); true = the prefab-style courses.
## Prefab style grid: structure sizes, heights, origins and ruin steps snap to this many voxels.
const GRID := 2
const TONE_COURSES := true                  # two-tone rows (no column shift: no checker)
const TONES := {
	3: [Color("b4b4b9"), Color("a2a2a8")],   # STONE: grey (owner; was warm sandstone cbbfa8 / b5a78f)
	14: [Color("f2b6cf"), Color("dc94b6")],  # PLANK: pink blossom crowns (castle columns only; castle bridges use WOOD)
	15: [Color("ddd5c4"), Color("cfc6b3")],  # FORD: pale paved floors of the wards and the summit (prefab courtyards)
	10: [Color("d9825f"), Color("c6704f")],  # ROOT: terracotta accents (tower corner blocks, floor tiles), the prefab roof tone
	8: [Color("7d8ea3"), Color("6f7f94")],   # ROOF: darker slate blue, values with the rest of the overworld (was a3b6c9 / 8c9fb4)
	7: [Color("9c7a5c"), Color("8a6b50")],   # WOOD
	9: [Color("e8b896"), Color("d9a382")],   # ROCK: bulges
	2: [Color("f0c4a4"), Color("e2ad8c")],   # CLAY: talus
	11: [Color("6fa06a"), Color("5c8d58")],  # BUSH: moss, tree crowns
}

## --- Castle prefabs (owner: "for my structure nodes it is created prefab so do that as well") ---------------------------------------
## The summit keep and each ward's buildings are hand-authored prefabs (data/world/prefabs/castle_*.txt, made by tools/make_prefabs.py
## castle_prefabs()), placed by scripts/world/overworld_castle_wards.gd: turned so the entrance faces the ward's approach, set on the ward's
## columns, foundations filled to the ground. A ward where no prefab fits falls back to the procedural structures (KINDS in the wards script).
const PREFABS := true
const PREFAB_DIR := "res://data/world/prefabs"
## Prefab names per ward kind, tried in order (the summit picks its first by seed); then PREFAB_FALLBACK (smaller pieces).
const PREFAB_KINDS := {
	"SUMMIT": ["castle_keep_a", "castle_keep_b"],
	"BARBICAN": ["castle_barbican"],
	"HALL": ["castle_hall"],
	"BASTION": ["castle_bastion"],
	"CHAPEL_COURT": ["castle_chapel"],
	"ARCADE": ["castle_arcade"],
	"WATCH_KEEP": ["castle_watch"],
}
const PREFAB_FALLBACK: Array[String] = ["castle_watch", "castle_arcade", "castle_turret", "castle_gatelet"]
const PREFAB_OVERHANG_PCT := 45             # structure columns allowed off the ward (within PREFAB_OVERHANG_REACH of it, on foundations)
const PREFAB_OVERHANG_REACH := 3            # voxels
const PREFAB_DROP_PCT := 15                  # structure columns a prefab may lose where a stair / path / the ward edge cuts it (a broken edge)
## Pieces of each prefab for the validator / ward meta, in prefab coordinates (entrance S, before turning): [kind, shape, Rect2i, tower
## diameter, shaft height]. Generated: tools/make_prefabs.py castle writes data/world/castle_prefab_pieces.txt, paste it here. A keep's main_spire piece is the dominant spire.
const PREFAB_PIECES := {
	"castle_keep_a": [["court", "L", Rect2i(0, 0, 28, 22), 0, 0], ["gate", "irregular", Rect2i(6, 20, 16, 2), 0, 0], ["tower", "disc", Rect2i(0, 21, 6, 7), 6, 11], ["tower", "disc", Rect2i(22, 21, 6, 7), 6, 12], ["tower", "disc", Rect2i(0, 0, 6, 6), 6, 10], ["tower", "disc", Rect2i(22, 0, 6, 6), 6, 9], ["hall", "rect", Rect2i(1, 7, 7, 11), 0, 0], ["chapel", "rect", Rect2i(20, 7, 7, 11), 0, 0], ["hall", "rect", Rect2i(9, 5, 10, 11), 0, 0], ["main_spire", "disc", Rect2i(10, 7, 8, 7), 7, 22], ["tower", "disc", Rect2i(8, 4, 3, 3), 3, 14], ["tower", "disc", Rect2i(17, 4, 3, 3), 3, 14], ["tower", "disc", Rect2i(8, 14, 3, 3), 3, 14], ["tower", "disc", Rect2i(17, 14, 3, 3), 3, 14]],
	"castle_keep_b": [["court", "L", Rect2i(0, 0, 28, 22), 0, 0], ["gate", "irregular", Rect2i(6, 20, 16, 2), 0, 0], ["tower", "disc", Rect2i(0, 21, 6, 7), 6, 12], ["tower", "disc", Rect2i(22, 21, 6, 7), 6, 11], ["tower", "disc", Rect2i(22, 0, 6, 6), 5, 10], ["hall", "rect", Rect2i(2, 2, 12, 11), 0, 0], ["main_spire", "disc", Rect2i(9, 1, 7, 7), 7, 22], ["tower", "disc", Rect2i(1, 1, 3, 3), 3, 14], ["tower", "disc", Rect2i(1, 11, 3, 3), 3, 14], ["tower", "disc", Rect2i(12, 11, 3, 3), 3, 14], ["hall", "rect", Rect2i(16, 3, 10, 8), 0, 0], ["chapel", "rect", Rect2i(17, 12, 8, 7), 0, 0], ["spire", "disc", Rect2i(13, 15, 3, 4), 3, 12]],
	"castle_barbican": [["gate", "irregular", Rect2i(4, 6, 6, 6), 0, 0], ["tower", "disc", Rect2i(0, 6, 5, 5), 5, 12], ["tower", "disc", Rect2i(9, 6, 5, 5), 5, 13], ["court", "L", Rect2i(0, 1, 14, 3), 0, 0], ["spire", "disc", Rect2i(5, 0, 4, 4), 3, 14]],
	"castle_hall": [["hall", "rect", Rect2i(1, 2, 11, 8), 0, 0], ["tower", "disc", Rect2i(9, 0, 5, 5), 5, 13]],
	"castle_bastion": [["tower", "disc", Rect2i(1, 1, 12, 11), 11, 13], ["spire", "disc", Rect2i(5, 5, 4, 3), 3, 15], ["court", "L", Rect2i(0, 13, 14, 1), 0, 0]],
	"castle_chapel": [["chapel", "rect", Rect2i(2, 3, 8, 10), 0, 0], ["spire", "disc", Rect2i(4, 0, 4, 4), 4, 13]],
	"castle_arcade": [["arcade", "L", Rect2i(0, 0, 14, 11), 0, 0], ["tower", "disc", Rect2i(9, 5, 5, 5), 5, 13]],
	"castle_watch": [["hall", "rect", Rect2i(3, 1, 6, 7), 0, 0], ["tower", "disc", Rect2i(1, 0, 4, 3), 3, 14], ["tower", "disc", Rect2i(7, 0, 4, 3), 3, 14], ["tower", "disc", Rect2i(1, 6, 4, 4), 3, 14], ["tower", "disc", Rect2i(7, 6, 4, 4), 3, 14], ["court", "L", Rect2i(0, 11, 12, 1), 0, 0]],
	"castle_turret": [["tower", "disc", Rect2i(1, 0, 7, 8), 7, 11], ["spire", "disc", Rect2i(3, 2, 3, 4), 3, 14], ["court", "L", Rect2i(0, 8, 9, 1), 0, 0]],
	"castle_gatelet": [["gate", "irregular", Rect2i(2, 3, 6, 5), 0, 0], ["tower", "disc", Rect2i(0, 3, 3, 4), 3, 11], ["tower", "disc", Rect2i(7, 3, 3, 4), 3, 12], ["court", "L", Rect2i(0, 1, 10, 1), 0, 0]],
}
