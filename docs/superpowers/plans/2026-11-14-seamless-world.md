# Seamless World Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A run is one live scene: rooms build ahead and fall away behind, a path forms underfoot between them, and shop, campfire, reward, results, title and the overview open over the world. No load screen after the one island build at run start.

**Architecture:** Each room's ground, props, paint, dressing and content live under a `RoomView` node inside the stage. Game logic only uses the active room, which always sits at the origin; on arrival one frame shifts the world and camera so the new room is at the origin. `RunFlow.go()` routes to `explore.route(state)` while exploration is live. Motion reuses `SceneBuild` (GridMap stand-ins, rise/sink waves) from the scene build-in work.

**Tech Stack:** Godot 4.7, GDScript, GL Compatibility. Tests: `extends SceneTree` scripts in `scripts/tests/`, no framework.

**Spec:** `docs/decisions/2026-11-14-seamless-world.md` (decisions, supersedes the black-dip parts of `2026-11-14-scene-build-in.md`) plus the design agreed in the 2026-11-14 session, restated per phase below.

## Global Constraints

- Godot: `D:/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe`. Test: `... --headless --path . -s res://scripts/tests/<name>.gd`, expect `FAILS 0`.
- Scripts that reference autoloads (`RunState`, `RunFlow`, `Sound`, explore and stage code) cannot be compiled from `-s` tests. Put testable maths in pure scripts (`room_link.gd`); check the rest with a windowed smoke run.
- Windowed runs: `APPDATA` pointed at a copied user folder; `md5sum` `run_save.dat` before and after; it must be unchanged. Never delete it.
- Do not run the full test list; only the tests a task names (owner rule).
- Motion: arrivals `TRANS_BACK` + `EASE_OUT`, leaving `TRANS_CUBIC` + `EASE_IN`; Controls move by `offset_transform_position` only (`docs/ui/motion_rules.md`).
- Only the owner's Synty models for any new scenery (path tiles reuse the room's terrain mesh library; no new art).
- No commits unless the owner asks (the branch holds the owner's uncommitted work).
- Each phase ends playable: the game runs room to room with no regressions before the next phase starts.

## Review Focus

1. Leader reaches the path end before the next room is built → leader stops one tile short and waits; never steps into void or a half-built room. Test in Task 3.1 (`corridor_cells` never includes the entrance until `ready`), manual in 3.3.
2. A save written during or right after a crossing resumes in a valid room with every member on a walkable cell. Manual check in 3.3 (quit mid-crossing, Continue).
3. Repeated arrivals do not drift: active room at exactly `Vector3.ZERO`, camera framing unchanged across the recentre frame. Test in Task 3.1 (`recentre_shift` integer cells), manual in 3.3.
4. Opening shop/campfire/overview mid-room and closing it returns to the same room, same positions, same mode, input working. Manual in 4.2 and 5.2.
5. Wipe to bench camp, victory and defeat while exploration is live never leave input blocked or a black cover up. Manual in 2.2 and 4.2.

---

## Phase 1 — Rooms inside the stage (no visible change)

### Task 1.1: RoomView and stage delegation

Skills: `godot-prompter:scene-organization`, `godot-prompter:3d-essentials`

**Files:**
- Create: `scripts/explore/room_view.gd`
- Modify: `scripts/battle/stage_3d.gd` (`terrain`, `_props_root`, `_prop_shadows_root`, `_tile_layers_root`, `_build_terrain_node`, `build_map`, `build_props`, `build_prop_shadows`, `build_tile_layers`, `collect_plan`; 57 uses)

**Interfaces:**
- Produces `RoomView` (`extends Node3D`):
  - `var terrain: GridMap`, `var props_root: Node3D`, `var shadows_root: Node3D`, `var layers_root: Node3D`, `var dressing_root: Node3D` (paint, dressing, content, foreground fade go here)
  - `var loc` (location record), `var scene` (`LocationScene`), `var grid: Grid` (set by Phase 2)
  - `func setup(mesh_library: MeshLibrary, cell_size: Vector3) -> void` — makes the five children (names `Terrain`, `Props`, `PropShadows`, `TileLayers`, `Dressing`).
  - `func plan(origin: Vector3, units: Array[Node3D]) -> BuildPlan` — same split as today's `stage.collect_plan` (props, layers incl. `GroundPaint`, grid map), plus every child of `dressing_root`.
- Stage:
  - `var rooms_root: Node3D` (name `Rooms`), `var active_room: RoomView`; `_ready` makes one RoomView and sets it active.
  - `terrain` becomes a getter returning `active_room.terrain` (keep the name: battle and explore read it). Same for the three roots.
  - `func new_room() -> RoomView` (added under `rooms_root`, not active), `func set_active_room(r: RoomView) -> void`.
  - `collect_plan(origin)` delegates to `active_room.plan(origin, holders)`.

- [ ] **Step 1:** Implement RoomView and the stage changes.
- [ ] **Step 2:** `build_in_test` still `FAILS 0`.
- [ ] **Step 3:** Smoke: windowed `combat_preview.tscn` fight one round; windowed explore `SEED=1` walk one room exit. No script errors; looks as before.

### Task 1.2: Explore parents room nodes under the room

**Files:**
- Modify: `scripts/explore/explore_view.gd:190,220` (GroundPaint, ForegroundFade), `scripts/explore/location_dress.gd:78,99`, `scripts/explore/explore_content.gd:168,241,262`

**Interfaces:**
- Consumes: `stage.active_room.dressing_root`.
- Every `stage.add_child(x)` listed becomes `stage.active_room.dressing_root.add_child(x)`. `stage_3d.collect_plan`'s "direct children" scan (review fix #2) is removed: `RoomView.plan` covers it.

- [ ] **Step 1:** Change the call sites.
- [ ] **Step 2:** Smoke as 1.1 step 3, plus a cache pickup and a camp fight in a room (content markers still work, foreground fade still fades).

## Phase 2 — Jump room changes (no scene reloads)

### Task 2.1: Split explore `_ready`

Skills: `godot-prompter:gdscript-advanced` (coroutines)

**Files:**
- Modify: `scripts/explore/explore_view.gd` (`_ready` lines 102–261, `_build_location` 326)
- Modify: `scripts/explore/room_view.gd`

**Interfaces:**
- `RoomView.build(loc, rng: RandomNumberGenerator, stage) -> bool` — coroutine; one `await get_tree().process_frame` between steps: `Loader.load_location` → grid + `build_map` + props + shadows + tile layers + `Dress.close_exits` → `GroundPaint.paint` → `Dress.grow_over_lanes` → `paint.dither_props`. Builds into itself (uses its own terrain/roots), sets `loc`, `scene`, `grid`. Returns false with `push_error` when the location fails. Stage methods `build_map` etc. gain an optional `room: RoomView = null` (default `active_room`).
- `explore_view.gd`:
  - `func _start_run() -> void` — today's lines 116–162 (run state, `Session.ensure`, debug envs), then `_jump_to(RunState.explore.location)`.
  - `func _enter_location(room: RoomView) -> void` — today's lines 163–217 minus visual building: camp, party, content, actors, HUD lines, foreground fade, highlights, `RunSave.save()`. Adopts `room.scene`, `room.grid`, `room.loc`.
  - `func _leave_location() -> void` — tears down the active room's logic: units off the stage, content freed, `exit_to`/`locked`/`deploy` cleared.
  - `_ready` = wiring (lines 103–115) + `_start_run()`.
- Keep `_built`/`built`/`build_in_plan` working for RunFlow's boot rise.

- [ ] **Step 1:** Implement; keep behaviour identical (still one room per scene load at this step).
- [ ] **Step 2:** Smoke: explore `SEED=1`, two exits, a camp fight, `EXPLORE_START=<id>`; log shows `explore: location ...` for each; no errors.

### Task 2.2: Jumps replace `RunFlow.go("explore")`

**Files:**
- Modify: `scripts/explore/explore_view.gd` (`_go_to_room` ~733, wipe ~1271, flee ~1170, line 286), `scripts/run/run_flow.gd` (router)

**Interfaces:**
- `explore_view.gd`: `func _jump_to(loc_id: int) -> void` — old room `SceneBuild.sink` (its `RoomView.plan`), `_leave_location()`, free old room, `stage.new_room()`, `await room.build(...)`, `set_active_room`, `_enter_location(room)`, `SceneBuild.hide_below` + `rise`. Input blocked meanwhile (`mode = Mode.TRANSITION`).
  - `func route(state: String) -> bool` — `"explore"` → `_jump_to(RunState.explore.location)`; returns true when handled, false otherwise. Later phases add states.
- `RunFlow.go()`: if `get_tree().current_scene.has_method(&"route")` and `route(state)` returns true → done (no transition). Else today's path.
- Walking an exit still uses the overview map walk until Phase 3 (`_go_to_room` keeps the `_island_kept()` branch); the non-island branch and the wipe use `_jump_to`.

- [ ] **Step 1:** Implement.
- [ ] **Step 2:** Smoke: wipe (debug `EXPLORE_GRANT_EXP` not needed; lose a camp fight with `EXPLORE_AUTOFIGHT=lose`) lands in the bench camp with no scene reload (log has no second `explore.tscn` boot line) and input works (Review Focus 5).

## Phase 3 — Walking between rooms

### Task 3.1: Room link maths (pure, tested)

Skills: `godot-prompter:math-essentials`

**Files:**
- Create: `scripts/explore/room_link.gd`
- Test: `scripts/tests/room_link_test.gd`

**Interfaces:**
- `room_link.gd` (`extends RefCounted`, static only):
  - `static func exit_direction(strip: Array[Vector2i], size: Vector2i) -> Vector2i` — outward unit step of an exit strip on the room's border (the side the strip touches).
  - `static func corridor_cells(strip: Array[Vector2i], dir: Vector2i, length: int) -> Array[Vector2i]` — cells from the strip's middle outward, `length` cells, 1 wide (2 when the strip is 2+ wide: the middle pair), in walk order.
  - `static func room_offset(path_end: Vector2i, dir: Vector2i, entrance: Array[Vector2i]) -> Vector2i` — offset to add to the new room's cells so the entrance strip's middle cell (`strip[(strip.size() - 1) / 2]`, strip sorted by x then y) sits at `path_end + dir`.
  - `static func recentre_shift(offset: Vector2i) -> Vector2i` — `-offset` (cells; world shift is `Vector3(-offset.x, -dy, -offset.y)` with `dy` from the entrance height).
  - `const PATH_LENGTH := 6`, `const FALL_AFTER := 2` (leader cells onto the path before the old room sinks), `const WAIT_SHORT := 1` (path stops this many cells short until the next room is ready).
- [ ] **Step 1: Write failing tests** `room_link_test.gd`:
  - strip `[(9,4),(9,5)]` in size `(10,10)` → `exit_direction == (1,0)`; strip on row 0 → `(0,-1)`.
  - `corridor_cells([(9,4),(9,5)], (1,0), 6)` → 12 cells, first pair x=10, last pair x=15, no cell inside the room.
  - `room_offset((15,4), (1,0), [(0,7),(0,8)])` → `(16,-3)`: entrance middle lands at `(16,4)`.
  - `recentre_shift((16,-3)) == (-16,3)`; applying it twice to `(16,4)` stays integral (Review Focus 3).
- [ ] **Step 2:** Run; expect parse error.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run; expect `FAILS 0`.

### Task 3.2: PathView

**Files:**
- Create: `scripts/explore/path_view.gd`

**Interfaces:**
- `PathView` (`extends Node3D`): `func setup(cells: Array[Vector2i], height: int, lib: MeshLibrary, item: int) -> void` (one `MultiMeshInstance3D`, every instance starts at `-DEPTH_3D`), `func reveal_up_to(index: int) -> void` (cells `0..index` rise with `BuildTiming.rise_offset`, each from its own reveal time), `func sink() -> void`, `signal sunk`. Driven by `_process`. Tile item = the exit cell's terrain item.

- [ ] **Step 1:** Implement.
- [ ] **Step 2:** Extend `build_in_test.gd` with `test_path_reveal()`: 6 cells; after `reveal_up_to(2)` and 1.0 s of `_process(0.05)` calls, instances 0–2 at height, 3–5 still at `-DEPTH_3D`. Run; `FAILS 0`.

### Task 3.3: Crossing and arrival

**Files:**
- Modify: `scripts/explore/explore_view.gd` (`_try_exit`, `_leave`, `_go_to_room`, movement input, new mode `CROSSING`)
- Modify: `scripts/battle/stage_3d.gd` (`func shift_world(by: Vector3) -> void`: moves `rooms_root` children, path, camera rig and its home; unit holders by the same)

**Interfaces:**
- Consumes: `RoomLink.*`, `PathView`, `RoomView.build`, `_enter_location`, `_leave_location`.
- Flow (leader on an exit strip, `_gathered()` true):
  1. `mode = Mode.CROSSING`; corridor cells join `grid` as walkable at the exit height; `PathView.setup`; `reveal_up_to(1)`; start `RoomView.build` for `to` (not active) placed at `room_offset(...)`.
  2. Each leader step on the path: `reveal_up_to(step + 1)`, capped at `PATH_LENGTH - 1 - WAIT_SHORT` while the room is not ready (Review Focus 1). At step `FALL_AFTER`: old room `SceneBuild.sink`, path cells behind the leader sink, then the old room is freed.
  3. Room ready: `SceneBuild.rise` of its plan, origin at its entrance; cap lifted.
  4. Leader steps onto an entrance cell: in one frame — `stage.shift_world(-offset_world)`, unit cells += `recentre_shift`, `set_active_room(room)`, `_leave_location()` of the old room's logic, `Session.travel(old, to)`, `_enter_location(room)` with members kept where they stand, path freed, `mode = Mode.EXPLORE`.
- `_go_to_room` stops using the overview walk (`RunState.set_meta(&"travel_to")` path removed); `run_map_view._walk_to_next_room` stays for now but is no longer reached from explore.
- Preload: on `_enter_location`, `ResourceLoader.load_threaded_request` each neighbour's `scene_path`.

- [ ] **Step 1: Profile first.** Time each `RoomView.build` step for 5 rooms of `SEED=1` (print ms per step). If any single step > 50 ms, split it before Step 2 (ledger the numbers).
- [ ] **Step 2:** Implement the flow.
- [ ] **Step 3:** Smoke, windowed `SEED=1`: walk 5 exits in a row; check no frame hitch you can see, camera never jumps on arrival, members land on walkable cells, combat in the new room works. Quit mid-crossing and Continue: resumes in the old room (Review Focus 2). Save md5 unchanged.

## Phase 4 — Screens as overlays

### Task 4.1: Overlay host

Skills: `godot-prompter:godot-ui`

**Files:**
- Modify: `scripts/explore/explore_view.gd` (Overlays `CanvasLayer`, `route`), `scenes/run/explore.tscn` (add `Overlays` CanvasLayer, layer 3)
- Modify: `scripts/run/shop_screen.gd:30`, `scripts/run/campfire_screen.gd:24`, `scripts/run/reward_screen.gd:153`, `scripts/run/end_screen.gd:91`, `scripts/explore/explore_content.gd:408,581`

**Interfaces:**
- `explore_view.gd`: `func show_overlay(scene_path: String) -> Control` — instances the screen scene under `Overlays`, rises it with `SceneBuild.default_plan` (its root's children), `mode = Mode.TRANSITION` while open; `signal overlay_closed(state: String)`; `func close_overlay(next_state: String) -> void` sinks it, frees it, then `route(next_state)` or back to `Mode.EXPLORE`.
- `route()` adds `"shop"`, `"campfire"`, `"reward"` → `show_overlay(SCENES[state])`; `"victory"`, `"defeat"` → active room sinks (`SceneBuild.sink`), `RunSave.delete()` (as `RunFlow.go` does), overlay rises.
- Screens: their `RunFlow.go(x)` calls stay; RunFlow's router sends them to `explore.route(x)`. When an overlay is open, `route("map"|"explore")` means `close_overlay`.
- [ ] **Step 1:** Implement.
- [ ] **Step 2:** Smoke: a shop room, a campfire room, a camp reward, a victory (debug autofight boss if available) and a defeat: each opens over the world, closes back to the same positions, input works (Review Focus 4, 5). Save md5 unchanged.

## Phase 5 — Title and overview

### Task 5.1: Title over the first room

**Files:**
- Modify: `project.godot` (`run/main_scene` → `res://scenes/run/explore.tscn`), `scripts/explore/explore_view.gd` (`_start_run`, `route("title")`), `scripts/run/stub_screen.gd` (title buttons)

**Interfaces:**
- Boot: if a run save exists, load it and build its island and room; else roll a seed and build it (the one wait; busy line on the HUD). Then `show_overlay("res://scenes/run/title.tscn")` with `mode = Mode.TRANSITION`.
- Title Continue → `close_overlay("explore")`. New Run while a saved room shows → active room sinks, `RunState.new_run(seed)`, island build (busy line), `_jump_to(start)`.
- `route("title")` (end screens' Continue) → same as New Run from the end panel.
- [ ] **Step 1:** Implement.
- [ ] **Step 2:** Smoke: fresh copied APPDATA without a save (first boot builds, title over the room, New Run plays); with a save (Continue resumes). Save md5 of the real save unchanged.

### Task 5.2: Overview island kept

**Files:**
- Modify: `scripts/explore/explore_view.gd` (`open_overview` ~1578), `scripts/world/run_map_view.gd` (`_ready` 229, overview `RunFlow.go("explore")` sites 1259, 1925, 2428, 2440)

**Interfaces:**
- At `_start_run`, instance `run_map.tscn` under Explore with meta `overview` set, hidden, its camera not current, its processing off.
- `explore.show_overview()`: hide stage, show the map, its camera current, processing on. `run_map_view` in overview mode calls `get_tree().current_scene.hide_overview()` instead of `RunFlow.go("explore")` when it is not the current scene.
- `route("overview")` → `show_overview()`.
- Measure memory (`Performance.get_monitor(Performance.MEMORY_STATIC)`) with and without the kept island; ledger it. If it grows by more than 500 MB, stop and ask the owner (decision record "revisit when").
- [ ] **Step 1:** Implement.
- [ ] **Step 2:** Smoke: M opens instantly, M/Esc returns to the same room and positions, input works.

### Task 5.3: Docs

**Files:**
- Modify: `docs/decisions/2026-11-14-scene-build-in.md` (mark superseded rows), `docs/exploration/exploration_mode.md` (room change section), `README.md` (main scene is explore)
- [ ] **Step 1:** Update the three docs; one paragraph each, rule first.

---

## Self-review notes

- Spec rows: room to room (3.3), path underfoot + player steers (3.1–3.3), map walk dropped (3.3), going back rebuilds (jump/walk always rebuild, 2.2/3.3), overlays (4.1), island wait at run start (5.1), title over first room (5.1), victory/defeat sink + panel (4.1), reuse SceneBuild (2.2, 3.2, 3.3, 4.1), room nodes + recentre (1.1, 3.3), old room falls at 2 tiles (3.1 `FALL_AFTER`, 3.3), overview kept (5.2).
- Assumed (decision record "Open"): corridor-only path tiles; room offset aligned to path end.
- Highest risk: Task 2.1 (splitting a 160-line `_ready` that many debug envs depend on) and Task 3.3 (recentre). Both end with a windowed smoke run.
