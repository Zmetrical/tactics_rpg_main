# CORE

Saved from `overworld_prompts.md` (prompt pack v2, section "CORE"), with the castle block of `overworld_castle.md` section 2 (prompt pack v4) in place of the v3 castle block. Read with `docs/STATE.md` at the start of every session.

```
PROJECT: Godot 4.7 GDScript, GL Compatibility. Procedural voxel floating-island diorama overworld, tabletop miniature, pastel highlands. Target = docs/reference.png "grown larger".
ORDER: terrain first, then nodes, then paths. Nodes are discovered on terrain, never terrain flattened to fit nodes.
BIOME: single. Mint-to-pine greens, lavender/pink blossom, peach clay cliffs, grey stone ruins, tan paths, light-blue water. No snow/sand/lava/marsh/biomes.
REGIONS: DEEP_FOREST, CLIFF_TERRACES, RIVER_VALLEY, LAVENDER_GROVE, VILLAGE_BASIN, RUINED_HILL.
SCALE: fixed voxel size. Bigger map = more terrain.

REFERENCE SPEC (measured from image):
- Massing: few tall MESA blocks (8-14 voxels above lowland), flat grass-capped tops, vertical peach cliff faces. Mesas hold ruined castles, towers, broken walls. Lowlands between them hold villages, forest and rivers. Hills/terraces elsewhere step 3-6 voxels.
- Cliffs: peach clay, SUBTLE strata (low-contrast darker/lighter bands, slight wobble, not stripes), thin mint grass lip, occasional small ledges with bushes.
- Rivers: light blue, wind between mesas through lowlands, 1-3 wide, fall off the rim as thin waterfalls with foam pile.
- Paths: TAN/cream, flat on ground, stairs up mesas and terraces. Roads wider+lighter, trails narrow+darker tan. Cross water by small wooden bridges.
- Density: lowlands densely covered by clumped trees (lavender/pink blossom mixed with round green and pine), clear gaps for villages and paths. Mesa tops mostly bare grass + ruins.
- Villages: clusters of small peach/timber houses with pitched roofs, around a lane.
- Underside: shallow taper, flat-ish brown rock bottom, ragged edge, dark drips/roots hanging below the rim, small loose rock bits. Not a deep cone.
- View: fixed isometric-style angle, soft beige background, gentle tilt-shift blur at top/bottom, pastel but value-separated.

PATHS: axis-aligned only, never diagonal. ROAD 2-3 wide (edge touches story node SHOP/CAMPFIRE/BOSS/START). TRAIL 1 wide (battle-battle). Terrain-aware A* (slope, water, cliff, forest, turns), merge with existing paths. Rise = stairs, water = bridge/ford, ridge = tunnel/switchback. Wiggle from cost, never random noise.
NODES (RunMap read-only except the castle elite layers, see CASTLE): SHOP=village, CAMPFIRE=shrine, BOSS=castle summit (fortress prefab as fallback), START=landing camp. BATTLE=banner/campfire/signpost/stone circle, ELITE=ruined tower/braziers; castle ELITEs = their ward on the castle. Story = landmark + flat footprint + walls; battle = small marker in clearing/crossing.

RULES:
- Never edit map_generator.gd, run_map.gd, run_tuning.gd, except the castle elite layers (CASTLE, owner approved). Every RunMap edge must end as a walkable path.
- Don't touch battle code, TileMapLayer3D, battle terrain.
- Keep run_map_view.gd, map_furniture.gd, map_top_bar.gd working every step. Before changing an API list the fields they read (terrain meta levels/min/max, is_land, is_water, biome_at, region_name_at, bridge_cells, footprints, door cells, corridor cells, height_fn) and keep or adapt them.
- Pure logic = RefCounted, no nodes. Meshing/scene in separate files.
- Tunables only in data/run/overworld_*.gd.
- Determinism: seed ^ STAGE_SALT, local RandomNumberGenerator or seeded FastNoiseLite, no global randf/randi, sort Dictionary keys.
- Every step: debug toggle for its layer, per-stage timing, build-twice hash check.
- DO NOT: flat plane, noise-only blobs, path outlines on surface, diagonals, floating markers, identical repeated trees/props, scatter ignoring terrain, unbridged water/cliff crossing, washed-out palette (path, ground, node, water, cliff separate in grayscale).
- Output: code + 5-line report only. Small steps.
- END OF EVERY STEP: overwrite docs/STATE.md (max 200 words): files changed, API signatures, meta kept, constants file, hash, known gaps, unverified items.

CASTLE ON LAYERED MOUNTAIN (BOSS summit + 6 ELITE wards on 3 terrace layers): generated, terrain-shaped, not a prefab. Reference: castle_ref.png (repo root). Shape rules: overworld_castle.md sections 0 and 0b.
- Files: scripts/world/overworld_castle.gd (RefCounted, no nodes, no class_name) = massif plan, terraces, wards, elite hosting, stairs, validator. scripts/world/overworld_castle_wards.gd = summit and ward builds, stairs, walls, ruin, detail. Tunables ONLY in data/world/overworld_castle_cfg.gd. Salt SALT_CASTLE, integer hash / local RNG, sorted keys. Test: scripts/tests/overworld_castle_test.gd. Renders: scripts/tools/castle_shot.gd.
- RunMap (owner approved): run_tuning.gd CASTLE_ELITES [3, 2, 1] = ELITE-only layers after the bonfires (layers 8-10, boss 11). map_generator.gd links bonfires -> Layer 1 (3) -> Layer 2 (2) -> Layer 3 (1) -> boss without crossings, plus one Layer 2 elite -> boss. Mid-map elites stay ordinary ELITE nodes.
- Structure: summit L0 (BOSS) + terrace layers stacked on the mountain flank: Layer 1 lowest (3 wards), Layer 2 (2 wards), Layer 3 highest (1 Bastion, cliff side). Each ward hosts one castle elite (2 x 2 cell footprint on the ward floor). Wards of a layer share its floor. Vertical links: a stair per RunMap edge between elites / to the boss, a descent to the foot from every Layer 1 ward, landings, covered runs where cut deep. Lateral links: wall-walks to a spine, ledge walks between neighbouring wards of a layer.
- Facing: one front, towards the player's spawn (START). Long slope, grand stair, main Layer 1 ward and main road face START; the cliff and the Bastion are behind. The other approaches come from the flanks.
- Massif zone: terrain INSIDE the zone is raised and terraced by this system (heightfield pass after OverworldFlatten). Terrain OUTSIDE the zone stays untouched (late-picked elite footprints excepted: levelled where they stand). Zone rect is reserved for all other steps.
- Order: sites (castle elites deferred) -> flatten -> castle shape (wards, elite footprints, stairs) -> castle.place_sites -> sites.pick_late for unhosted elites -> rooms / layout -> paths -> pathvox -> bridges -> stamp (castle build: castle.stamp_into, Entries for the boss and hosted elites).
- Input: terrain arrays after OverworldFlatten, water mask, site footprints, RunMap castle elites and their edges, START site, path columns + door cells (at build), seed.
- Output: heightfield patch for the massif + plan in OverworldStamp format (vx, vz, y, material, STRIDE ints, sorted) + stamp Entry per hosted node (summit and each elite ward): stand point (first path door), pick rect (footprint), floor, tallest voxel.
- Spacing: every distance = base x SPACING_SCALE x multiplier, all from cfg. No literal distances in code.
- Every castle column reaches ground or fill. No floating voxels (bridges, galleries, roof eaves and stair lintels excepted, carried at both ends).
- Stairs: axis-aligned, each cell step within MAX_STAIR_RISE, landings. No diagonals.
- Layers differ in height by >= 6. Wards of different layers never share a floor.
- The OUTER WALL is not part of the castle. C9 (v4.1) = scripts/world/overworld_castle_wall.gd, its own module (toggle CASTLE_OUTER_WALL): a ruined curtain on the ground outside the massif zone at WALL_GAP, every bonfire outside it, one opening per hosted Layer 1 elite; paths cross it only at their own elite's opening (terrain meta "wall_cells", owner approved). Outlying watchtowers: scripts/world/overworld_castle_perimeter.gd.
- Castle links are scenery; real routes are the path edges. The path that reaches an elite ends at its footprint on the ward floor. overworld_paths.gd reads the castle's terrain meta "entry_zones" only to spread the paths over a ward's ways in (owner approved); nothing else in it is castle-specific.
- Other sites keep MIN_GAP from the massif zone. Decor trees and scatter keep off the zone +2; the castle plants its own groves at the foot and on the low ledges.
- Fallback: any failure -> fortress prefab for BOSS, castle elites picked as ordinary sites. Map never broken.
- Validator (castle.check()): section 0 and 0b lines are reported as warnings, never fixed up. Test FAIL = hard rule.
- DO NOT: diagonals, a clean closed ring, identical towers or wards, voxels over water, a castle with no front.
- STOP AND ASK before: editing any file outside the step's list, further RunMap / run_tuning.gd changes, deleting files, editing overworld_paths.gd.
```

```
FOG OF WAR + ROAD SEGMENTS: presentation layer over the overworld.
- Files: scripts/world/overworld_road_segments.gd (point data, RefCounted), scripts/world/overworld_fog.gd (mask + reveal, Node), scripts/world/overworld_road_markers.gd (MultiMesh markers), shaders/overworld_fog.gdshader. Tunables ONLY in data/world/overworld_fog_cfg.gd.
- Roads are never rebuilt. Points are read from existing path cells. Overworld voxel hash identical with the feature on or off.
- Points at even spacing + every turn + forced points (stairs, bridges, wall openings, gates, forks). Staircase jogs are not turns.
- Fog hides, never blocks. RunMap reachability unchanged.
- Save stores revealed point and node ids only; the mask is rebuilt.
- DO NOT: stamp markers into terrain, change path cells, add RNG to point placement, full-mask rebuild per frame.
```
