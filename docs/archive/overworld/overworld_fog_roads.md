# Overworld Fog of War + Road Segments: Prompt Pack v1

Same workflow as the castle pack: one step per session, "Done when" must pass, overwrite `docs/STATE.md` after every step. Steps run after the castle pack (or alongside it: they touch different files). Reference: Super Mario World / Super Mario Bros. 3 overworld maps (path made of dots / tiles between level nodes, the path unfolds dot by dot after a level is cleared).

## 0. Goal

Today: each RunMap edge is drawn as one long road, and the whole map is visible from the start.

Target:
- **Fog of war** covers the overworld. The player sees START, the nodes they can reach next, and the roads they have unlocked. Everything else sits under fog (low cloud sea, BotW style). Tall landmarks (castle summit, main spire) poke above the fog as the goal.
- **Road segments**: every existing road gets segment points (SMW-style dots / stepping stones) along it. Points sit at an even spacing AND at every turn. The road itself is not rebuilt: same path columns, same voxels, same hash. Points are metadata + small markers on top.
- **Slow reveal**: when a node is cleared, each outgoing road unfolds one segment at a time from that node. Each new point pops in and clears a small disc of fog around it. When the last segment reaches the next node, that node is revealed. No more "whole long road appears at once".

## 1. Rules (override anything below)

- Do NOT recreate, reroute or re-stamp roads. Read the existing path columns in order and add points. Path cells, bridges, stairs, voxel output and the overworld hash stay identical with the feature on or off.
- Fog and segments are presentation only. RunMap logic (which nodes are reachable) does not change; fog only hides what is not yet unlocked.
- Deterministic: points come from path geometry only (no RNG). Same seed = same points.
- Every turn gets a point. A 1-2 cell staircase jog on a diagonal stretch is NOT a turn (no dot on every cell).
- Points never float: y = top solid voxel of the path column (stairs and bridges included).
- Shared road cells (two edges overlap) get one shared point, revealed once.
- Toggles in cfg: `FOG_ENABLED`, `ROAD_SEGMENTS_ENABLED`. Both off = current game exactly.
- STOP AND ASK before: editing `overworld_paths.gd`, `map_generator.gd`, `run_map.gd`, `run_tuning.gd`, changing the save format version, deleting files.

## 2. How it works (implementation design)

### 2a. Segment points (data)

New file `scripts/world/overworld_road_segments.gd` (RefCounted, no nodes). Input: per RunMap edge, the ordered list of path cells from `overworld_paths.gd` output (C0 finds where this lives; if paths only exist as an unordered column set, rebuild the order by walking neighbours from the source node footprint to the target footprint, read-only).

Per edge:
1. **Ordered polyline**: cell centres from the source node footprint edge to the target footprint edge.
2. **Simplify** with Ramer-Douglas-Peucker, epsilon `SEG_SIMPLIFY_EPS` (1.5 cells). This removes staircase jogs, so a diagonal stretch reads as one straight run.
3. **Turn points**: every simplified vertex where the direction changes by >= `SEG_TURN_MIN_DEG` (30). Snap each to the nearest real path cell.
4. **Forced points** (also always a point): stair bottom and top, bridge start and end, castle outer-wall opening cell, ward gate, a fork where two edges split.
5. **Spacing points**: between two consecutive fixed points (turn / forced / ends), arc length L. Count n = max(0, round(L / SEG_SPACING) - 1). Place n points at equal arc spacing, so dots on one run are evenly spaced (not "spacing + leftover stub").
6. **Crowding**: drop a spacing point closer than `SEG_MIN_GAP` to a fixed point. Fixed points are never dropped. Two turn points closer than `SEG_MIN_GAP` merge into one at the sharper turn.
7. **Dedup**: points on the same cell across edges share one id.
8. Output per edge: `points: Array[int]` (point ids, source to target order). Global: `point_cell[id] -> Vector2i`, `point_y[id]`, `point_kind[id]` (END, TURN, STAIR, BRIDGE, GATE, FORK, SPACE), `segment_cells[edge][k]` (the path cells between point k and k+1, used for fog).

### 2b. Segment markers (look)

- Each point = small marker on the road surface: flat round stone stud (3x3 voxels, 1 high) or a painted dot decal. TURN / FORCED points slightly larger or a different tint so turns read clearly. END points = none (the node itself).
- Markers are a separate MultiMeshInstance3D (one instance per point), NOT stamped into the voxel terrain. So terrain and hash stay untouched.
- Hidden markers: instance scale 0. Reveal: pop tween (scale 0 -> 1.2 -> 1.0, 0.15 s) plus a small dust puff.
- Unrevealed but visible road segments (fog cleared, not yet unlocked) are not possible by design: road is under fog until its segments reveal.

### 2c. Fog of war

- **Fog mask**: `Image` FORMAT_R8, one pixel per voxel column (or per `FOG_CELL` columns if the map is large; C0 decides), wrapped in an `ImageTexture`. 0 = fogged, 255 = clear. Values between = soft edge.
- **Reveal sources** (each paints a soft disc into the mask, max-blend):
  - START and every visited/cleared node: radius `FOG_NODE_RADIUS`.
  - Reachable-next nodes: revealed when the last segment of the road to them reveals (radius `FOG_NODE_RADIUS`).
  - Each revealed segment point: radius `FOG_SEG_RADIUS`, plus the segment's cells widened by `FOG_ROAD_PAD`.
  - Castle: summit and spires stay visible above the fog (height rule below), the massif base stays fogged until a Layer 1 elite road reaches it.
- **Rendering** (pick in F0 based on what exists today; the castle pack mentions a mist system, reuse it if possible):
  - Option A, cloud layer (BotW look, preferred): one large plane (or a few stacked planes) at height `FOG_TOP` over the map with a scrolling noise cloud shader. Alpha = (1 - mask) x cloud noise. Anything taller than `FOG_TOP` (castle summit, spire, tall towers) pokes through as a landmark.
  - Option B, terrain tint: terrain / voxel material samples the mask by world xz and blends fogged areas to a flat desaturated cloud colour. Cheaper, no landmarks poking out.
  - Both: node icons / sprites under fog are hidden (alpha from mask at their xz).
- **Reveal animation**: the shader reads a second channel or a time texture: `reveal_time` per pixel. Edge dissolves with noise over `FOG_REVEAL_TIME` (0.4 s) instead of hard pops. Simple version: tween the disc radius from 0 to full.
- **Update cost**: only repaint the bounding box of the new disc, then `ImageTexture.update(image)`. No full-mask rebuild per frame.

### 2d. Reveal sequence (SMW3 feel)

On node cleared (hook into the existing "node completed / return to map" event; F0 finds it):
1. Camera eases to the cleared node.
2. For each outgoing edge (all in parallel, or one after another if `FOG_REVEAL_SEQUENTIAL`): reveal points in order from the cleared node, one every `SEG_REVEAL_STEP` (0.12 s). Each point: marker pops, fog disc opens around it and along its segment cells.
3. Camera follows the head of the longest unfolding road (optional, `FOG_CAMERA_FOLLOW`).
4. Last point reached: target node reveals (fog disc + node icon fade in + small chime).
5. Input is locked during the sequence; any key skips (reveal everything of this step instantly).

On run start: reveal START, then unfold START's outgoing edges with the same sequence.

Branching: a node with 2-3 outgoing edges unfolds all of them, so the player sees the choice like SMW forks.

### 2e. Save / load

- Save only ids: `revealed_points: PackedInt32Array`, `revealed_nodes`. Do NOT save the mask image.
- On load: rebuild points from the seed (deterministic), repaint the mask from the saved ids with no animation.
- If the save format has a version, this adds fields: STOP AND ASK before bumping it. Old saves without the field: reveal everything up to the current node (no animation).

## 3. CORE addendum (append to `docs/CORE.md`)

```
FOG OF WAR + ROAD SEGMENTS: presentation layer over the overworld.
- Files: scripts/world/overworld_road_segments.gd (point data, RefCounted), scripts/world/overworld_fog.gd (mask + reveal, Node), scripts/world/overworld_road_markers.gd (MultiMesh markers), shaders/overworld_fog.gdshader. Tunables ONLY in data/world/overworld_fog_cfg.gd.
- Roads are never rebuilt. Points are read from existing path cells. Overworld voxel hash identical with the feature on or off.
- Points at even spacing + every turn + forced points (stairs, bridges, wall openings, gates, forks). Staircase jogs are not turns.
- Fog hides, never blocks. RunMap reachability unchanged.
- Save stores revealed point and node ids only; the mask is rebuilt.
- DO NOT: stamp markers into terrain, change path cells, add RNG to point placement, full-mask rebuild per frame.
```

## 4. Steps

### F0. Audit (no code changes)

```
STEP F0: read only. Report in docs/STATE.md:
1. Where are road paths stored after generation (overworld_paths.gd output)? Per edge ordered cells, or one column set? How are stairs and bridges marked?
2. Do two edges share path cells? Where do they fork?
3. How is the road drawn today (stamped voxels, separate mesh, decal)?
4. What mist / fog / cloud system exists now (castle pack C0 mentions mist)? Can it take a mask texture?
5. Overworld size in columns; is a 1 px per column R8 mask fine (memory, upload)?
6. Terrain material: one shader or many? Can it sample one global texture by world xz?
7. Node icons: how are they drawn, can they fade by mask?
8. The event fired when a node is cleared and the map is shown again. The run start event.
9. Camera controller: can it be driven by a tween for the reveal sequence?
10. Save format: where is run state saved, is there a version field?
Done when: STATE.md answers all 10 and picks fog Option A or B.
```

### F1. Config

```
STEP F1: data/world/overworld_fog_cfg.gd with the keys in section 5. No behaviour change.
Done when: game runs, hash unchanged.
```

### F2. Segment points (data + debug draw)

```
STEP F2: overworld_road_segments.gd per section 2a.
Debug: draw points coloured by kind (TURN red, FORCED blue, SPACE white), simplified polyline as lines.
Done when: 20 seeds: every turn >= SEG_TURN_MIN_DEG has a point; no staircase jog gets a dot per cell; spacing per run equal (+-1 cell); no two points closer than SEG_MIN_GAP except fixed+fixed merged; every stair / bridge / gate has a point; path cells and hash identical to before.
```

### F3. Markers

```
STEP F3: overworld_road_markers.gd per 2b. All markers visible (no fog yet).
Done when: 4 yaws show even dots along every road, clear dots at turns, markers on stairs sit on the steps, none float or sink, hash unchanged.
```

### F4. Fog mask + render

```
STEP F4: overworld_fog.gd + shader per 2c. Static reveal only: START + its neighbours + their road segments.
Done when: map starts fogged except START area; castle summit pokes above (Option A); node icons under fog hidden; FOG_ENABLED off = current look; frame time change < 1 ms.
```

### F5. Reveal sequence

```
STEP F5: section 2d. Hook node-cleared and run-start events.
Done when: clearing a node unfolds each outgoing road dot by dot from that node, fog opens with each dot, next node appears at the end; forks unfold together; skip key works; no road shows before its dots.
```

### F6. Save / load

```
STEP F6: section 2e.
Done when: save mid-run, reload: same points revealed, same fog, no animation replay; old save loads without crash.
```

### F7. Validator

```
STEP F7: add checks (20 seeds, SPACING_SCALE 0.7 / 1.0 / 1.6):
- path cells and voxel hash identical with ROAD_SEGMENTS_ENABLED on vs off
- every simplified turn >= SEG_TURN_MIN_DEG has a point within 1 cell
- every stair top/bottom, bridge end, wall opening, ward gate, fork has a point
- spacing on each run within SEG_SPACING +-40%; no gap above SEG_SPACING x 1.5
- every point y = top solid voxel of its column
- every edge's points ordered source -> target, first and last next to the node footprints
- after revealing all points of a path to node N, N is revealed (mask at N centre = 255)
- save -> load round trip gives identical revealed ids and mask
```

## 5. Numbers (cfg)

| Key | Value |
|---|---|
| SEG_SPACING | 6 x SPACING_SCALE columns |
| SEG_MIN_GAP | 3 columns |
| SEG_TURN_MIN_DEG | 30 |
| SEG_SIMPLIFY_EPS | 1.5 cells |
| SEG_REVEAL_STEP | 0.12 s per point |
| FOG_CELL | 1 column per mask pixel (2-4 if map is large) |
| FOG_NODE_RADIUS | 14 x SPACING_SCALE |
| FOG_SEG_RADIUS | 7 x SPACING_SCALE |
| FOG_ROAD_PAD | 3 columns |
| FOG_REVEAL_TIME | 0.4 s edge dissolve |
| FOG_TOP | just below castle Layer 3 height + foot (so summit + spires poke through) |
| FOG_REVEAL_SEQUENTIAL | false (forks unfold together) |
| FOG_CAMERA_FOLLOW | true |
| FOG_ENABLED / ROAD_SEGMENTS_ENABLED | true / true (both off = current game) |

## 6. Open questions for F0

1. Paths: are cells stored per edge in order? If not, OK to rebuild the order read-only in the new file (no `overworld_paths.gd` edit)?
2. Fog look: Option A (cloud sea, landmarks poke through) or Option B (terrain tint)?
3. Should fogged areas show faint terrain silhouettes (SMW3 shows the whole map) or full white-out (true fog of war)? Default: faint silhouette at 15% under the cloud.
4. Reveal on clear only, or also reveal roads to nodes the player can see but has not chosen (all outgoing edges of the current node)? Default: all outgoing edges.
5. Save format version bump OK?
