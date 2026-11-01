# E0 audit — exploration mode

Answers to `docs/exploration_mode.md` section 18 / E0. 2026-11-01. No game code changed.
Probe: `scripts/tools/explore_e0_probe.gd` (reports only). Run: `SEEDS=1,2,3 godot --headless -s res://scripts/tools/explore_e0_probe.gd`.
(The headless run prints `Identifier not found: RunState` compile errors from a dependent script: autoloads do not exist under `-s`. Same as the existing board tests; the pipeline still runs.)

## 1. Space position, region, road kind without the view

**Yes, all available headless.** `board_world_test.gd` already runs the full data pipeline with no view: board graph -> layout -> terrain -> sites -> flatten -> castle (+ wall) -> layout from rooms -> A* paths -> pathvox -> bridges -> stamp -> road segments -> `BoardSpaces.build`.

| Need | Source | Units |
|---|---|---|
| `BoardSpace.pos` | set by `BoardSpaces.build` from `room_pos` (Callable) and `segs.point_pos(pid)` | **path cells** (x, z), y = road surface. 1 cell = 4 voxel columns. Not world metres. |
| Room position | test: room rect centre; `run_map_view._stand_center(id)` = stamp stand point when stamped | cells |
| Region | `terrain.region_kinds` (PackedByteArray, `Style.REGION_*` per cell, 255 off land), index `(z - z0) * nx + (x - x0)`; key names `Style.REGION_KEY_NAMES` | — |
| Region display name | `terrain.region_name_at(cell)` ("THE DARK WOOD"...), from `Style.REGION_KIND_NAMES` | — |
| Road cell kind | `routed.roads[i]["kinds"]` per cell: `PathsScript.KIND_FLAT / STAIR / BRIDGE / LONG` | — |
| Fixed point kind | `segs.point_kind[pid]`: END / TURN / STAIR / BRIDGE / GATE / FORK / SPACE | — |

**Important difference from the spec:** TURN / STAIR / BRIDGE / GATE points are **not spaces** (`board_spaces.gd`: only SPACE points and true FORKs become spaces; the others are walked over). So a location's modifier must come from the **road cells between it and its neighbours**, not from its own point. The probe uses "a stair / bridge cell within 2 cells of the space" as a stand-in. E2 should use the cells of the segments to each neighbour (`segs.segment_cells`) and put the stair / bridge in the scene between this location's entry and the exit facing that neighbour.

**Castle region:** there is no CASTLE region kind; castle spaces read the region under them. E2 must tag castle locations from the castle plan (massif zone / ward hosting: `CastleScript` `hosts(id)`, zone rect) instead.

**Cost (headless, this PC):** 23-28 s per seed. paths 12.7-18.2 s, sites + castle 3.2-3.9 s, graph + terrain 2.6-3.9 s, pathvox + bridges + stamp 2.5-3.9 s, segments + spaces ~25 ms.
**Cache plan:** `overworld/overworld_cache.gd` is an in-memory static dictionary (lost on restart). Exploration needs the location list at every scene load and after a save / load, so E2 should:
- build the `ExploreWorld` (location list, exits, regions, modifiers, scene picks) once per run and keep it on `RunState`;
- also write it to `user://explore_world_<seed>.json` (plain data, small: ~400 locations) so a reloaded save does not rerun the 25 s pipeline;
- the overview keeps using `overworld_cache` for the voxel build (rebuild only after a restart, with the existing loading screen).

## 2. Exit directions (seeds 1-3)

| Seed | Rooms | Path spaces | Path exits (count: spaces) | Side collisions (path) | Path > 4 exits | Room max exits | Rooms with a side of 3+ exits |
|---|---|---|---|---|---|---|---|
| 1 | 81 | 306 | 2: 272, 3: 21, 4: 12, 5: 1 | 33 (11%) | 1 | 7 | 7 |
| 2 | 80 | 327 | 2: 309, 3: 7, 4: 11 | 14 (4%) | 0 | 7 | 7 |
| 3 | 90 | 282 | 2: 271, 3: 4, 4: 7 | 10 (4%) | 0 | 6 | 7 |

- No zero-length links.
- ~90% of path squares are 2-exit (straight / turn): the scene set should weight those.
- Side collisions 4-11%: the clockwise-shift rule (spec 5.2) is needed. The seed 1 five-exit space needs the spec's "drop to overview only" fallback, or better, a 5-exit `junction` room-style scene (recommended: reuse a small room template with 2 slots per side).
- **Rooms: 7 per seed have 3+ exits on one side.** The spec's "2 per side" rule would fail. Recommend 3 slots per side for rooms (12 max; seen max 7), or spread to the nearest free side as for path squares. Decide in E2 (spec 5.2 / 6.1 edit).

Regions under spaces vary a lot per seed (seed 1: RIVER_VALLEY 156, DEEP_FOREST 14, CLIFF_TERRACES 11). Every region appears on every seed, so all 6 scene sets are needed.

Modifiers (path spaces with a stair / bridge cell within 2 cells): stair 53 / 113 / 117, bridge 3 / 6 / 6. Stairs are common (17-40% of path squares): stair scenes are a first-class set, bridge scenes can stay few.

## 3. Splitting `battle_view._ready`

Feasible without changing `battle.tscn` behaviour. `_ready` does, in order:
1. rng (RunState.rng / map_seed); 2. encounter (`EncounterBuilder.build(RunState.node_for_encounter())`, biome, size, force path, boss flag); 3. `MapLoader.load_map / build` -> MapResult; 4. banner map info; 5. `_build_grid` -> grid + P / E starts; 6. `stage.build_map / build_props / build_tile_layers`; 7. units (`_make_player_unit`, enemies + `scale_enemy`); 8. sample spells / class skills; 9. `Battle.new(grid, units, rng)`, `battle.tree`, unit heights, `stage.add_unit`, `_face_opponents`; 10. CombatDirector setup + `finished` / `unit_hit` hooks, `action_executed`, `attack_lineup(_ended)`, `log_gate`; 11. HUD setup + 9 hud signals, reaction prompt; 12. party bag, equipment window; 13. 14 battle signals; 14. `battle.start()`.

Split proposal:
- `build_location(map_result) -> starts` = steps 4-6 (grid + stage).
- `make_party_units(cells)` / enemy creation = step 7-8.
- `start_battle(units)` = steps 9-14, each connection made once per Battle (Battle is a new object per fight; the HUD / director connections must be disconnected or the director recreated when a second fight happens in the same scene).
- `_leave_battle` writes HP / gear back and calls `RunFlow.go(...)` after RESULT_HOLD: exploration needs a variant that returns to EXPLORE instead of changing scene on a win (reward screen still via RunFlow per the decision record).

Battle facts that help: `Battle.new(grid, units, rng)` takes any grid and units; `start()` sets heights, faces, picks the first turn. `Grid` has no map-size state. Units must not be in two Battles; party units can be reused across fights (HP lives on the Unit until written back).
Watch: `battle.tree = get_tree()`; HUD `setup(stage.camera, anchor, ..., stage.map_center)` once per scene; `stage.build_map` repositions the camera rig to the map centre (exploration wants the leader instead).

## 4. Stage3D without TileMapLayer3D

**Works.** `stage.build_map(grid, size)` draws the terrain from the Grid into its own GridMap with the `TerrainTiles` mesh library (H0-H3 blocks + WALL). `build_tile_layers(scene_path)` only copies optional `tilemap_layer_3d.gd` children for detail; a scene without them just gets an empty `TileLayers` node. The builder (`tools/make_scenes.py`) can emit **GridMap `Tiles` + markers + prop instances only**. Existing battle maps (e.g. meadow.tscn) do use TileMapLayer3D for detail; generated scenes will look plainer until hand-tweaked.
Movement: `stage.move_unit(u)` queues one hop per call (u.cell / u.height already set); usable as-is for exploration walking.

## 5. Board-only code that changes

| What | Where | Becomes |
|---|---|---|
| `BoardState.phase` | turn_director.gd (9 uses), run_map_view.gd:1660 (log) | `RunState.explore.mode_on_resume`; turn director unused in new runs. |
| Dice | `board/dice.gd`; `board_ai.gd:140` (`Dice.roll` = rival steps); `turn_director.gd`; `inventory/item.gd` (dice item `board_effect`) | rival steps = 1 (+ bonus move chance); dice items: no movement use. **Open: what dice items do now** (sell value only, remove from shops, or new effect). |
| Rival pre-roll | `board_ai._rival_turn` -> `Ctl.pre_roll` (flask + dice item) | flask use kept, dice item skipped. |
| Turn director | `run_map_view.gd`, `board_state.gd` (reference) | Not created in explore mode; run_map_view overview mode skips it. |
| `st.round` | board_ai.gd (13), belief_feed.gd (3), rival_brain.gd (3), rival_controller.gd (1), goals.gd (1), run_map_view.gd (3: log, top strip, round banner), board_sim_test / rival_fairness_test | tick counter (field name kept). |
| Round constants | board_tuning: WANDER_RESPAWN_ROUNDS 4, WANDER_SCALE_ROUNDS 10, ABYSS_START_ROUND 40, ABYSS_SCALE_PER_ROUND 0.05; rival_tuning: REPLAN_ROUNDS 3, TRUCE_ROUNDS 5, TRUCE_UTILITY_PER_ROUND 4.0, LOSS_WEIGHT 30 / EXPLORE_PENALTY 2 ("rounds" as GOAP cost) | x ROUNDS_TO_TICKS (4). |
| Literal round numbers | board_ai.gd:577 and rival_brain.gd:134 (`> 3` sighting age), rival_controller.gd:70 (`<= 1`), goals.gd:62 (`/ 40.0`) | move to tuning, x 4. |
| Rival landing | `board_ai._land` runs on the space where the roll ends | **Open for E7:** with 1 move per tick every space is a landing. Recommend: rivals resolve content on every entry and roll the same random-encounter formula as the player (auto-resolve), so rivals and player play the same rules. |
| Meet rule | `board_ai` breaks the walk when `st.space == next` | Same check per tick; becomes "present in the player's location" (spec 13.2). |
| Fog lookahead | `FOG_LOOKAHEAD 2` (board) | 1 location ahead (spec 14.1). |

## 6. Overview open time

**Not measured in game** (no renders without the owner's ask). From the probe: the data pipeline alone is 23-28 s per seed; the map scene adds voxel meshing on top. `overworld_cache` keeps the built bundle in memory, so after the first build the overview should reopen without the pipeline (map reload after a room already relies on this). Risk: the first overview open of a session (and after loading a save) pays the full build. Recommend: build the overworld once at run start behind the existing loading screen (`overworld/overworld_loading.gd`) so both the location list and the overview come from one build; measure in E6.

## Spec changes to decide before E1 / E2
1. Room exits per side: 3 slots (recommended) instead of 2.
2. Path squares with 5+ links: small junction scene (recommended) instead of hiding a link.
3. Modifier source: segment cells to each neighbour (not the space's own point).
4. Castle locations tagged from the castle plan, not a region.
5. Dice items: what they become.
6. Rival landing rule under 1 move per tick (E7).
