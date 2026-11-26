# Scene Build-In Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every `RunFlow.go()` scene switch sinks the old scene away and rises the new one in piece by piece (Bastion-style), with the next scene loaded in the background.

**Architecture:** `RunFlow` (autoload) runs the sequence and owns a black cover layer. A new `SceneBuild` node moves the pieces listed in a `BuildPlan`. The ground is a `GridMap`, so during a build it is hidden and per-cell `MultiMeshInstance3D` stand-ins rise in its place, then the real `GridMap` shows again. Props, painted layers and unit holders tween `position`; UI controls tween `offset_transform_position`. Scenes opt in with `build_in_plan()`; scenes without it get a default plan of their top-level Controls.

**Tech Stack:** Godot 4.7, GDScript, GL Compatibility. Tests are `extends SceneTree` scripts in `scripts/tests/`, no framework (README "Test it").

**Spec:** `docs/decisions/2026-11-14-scene-build-in.md` (decision record) plus the three design sections agreed in the 2026-11-14 session, restated in this plan.

## Global Constraints

- Godot binary: `D:/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe` (not on PATH).
- Run a test: `"D:/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe" --headless --path . -s res://scripts/tests/<name>.gd`, expect `FAILS 0`.
- Never delete or overwrite `run_save.dat`. Checksum it before and after any test or game run that might write it; run the game with `APPDATA` pointed at a copied user folder.
- Motion: arrivals `TRANS_BACK` + `EASE_OUT`; leaving `TRANS_CUBIC` + `EASE_IN` (`docs/ui/motion_rules.md`). Motion never owns layout: Controls move by `offset_transform_position` only.
- Not skippable, no settings toggle.
- Timing values (all in `data/run/build_in_tuning.gd`): rise total ≈ 1.2 s; ground wave delay 0–0.7 s by distance from origin; each piece rises over 0.35 s; props wave starts +0.15 s after ground, units +0.25 s; sink ≈ 0.8 s; rise/sink depth 3.0 world units (UI: 120 px); cover dip 0.2 s.
- Build-in is off (plain `change_scene_to_file`, today's behaviour) when `DisplayServer.get_name() == "headless"` or env `BUILD_IN=0`.
- Comments and docs follow the project's existing style; keep every existing comment in edited files.
- Do not run the full test list; run only the tests named in each task (owner rule: no test sweeps).

## Review Focus

1. `RunFlow.go("defeat")` called while a sink or rise is running → it must still happen, right after (latest pending request wins), never dropped. Test in Task 3.
2. Explore fails to build (`hud.busy(...)` error return, `_needs_prebuild()` return) → `built` still emits, RunFlow rises an empty plan and input comes back. Test in Task 5 (manual check list) and Task 3 (empty plan path).
3. First visit of a seed (≈25 s world build) → the busy line must be readable on top of the black cover. Task 3 adds `RunFlow.cover_note()`, Task 5 routes the busy line there.
4. A unit that walked before the exit sinks from where it stands now, not from its spawn → `collect_plan` reads live positions at call time. Test in Task 4.
5. UI controls inside containers end exactly where layout put them → final `offset_transform_position == Vector2.ZERO`, `position` never written. Test in Task 2.

---

### Task 1: Tuning, BuildPlan and timing math

**Files:**
- Create: `data/run/build_in_tuning.gd`
- Create: `scripts/run/build_plan.gd`
- Create: `scripts/run/build_timing.gd`
- Test: `scripts/tests/build_in_test.gd`

**Interfaces:**
- Produces:
  - `build_in_tuning.gd` (`extends RefCounted`, consts only): `GROUND_SPREAD := 0.7`, `PIECE_TIME := 0.35`, `PROPS_LAG := 0.15`, `UNITS_LAG := 0.25`, `SINK_TIME := 0.8`, `DEPTH_3D := 3.0`, `DEPTH_UI := 120.0`, `COVER_TIME := 0.2`, `UI_STAGGER := 0.06`. Plus `static func enabled() -> bool` (false when headless or `BUILD_IN=0`).
  - `BuildPlan` (`class_name BuildPlan extends RefCounted`): `var origin: Vector3`, `var grid_maps: Array[GridMap]`, `var props: Array[Node3D]` (prop roots' children, shadow quads, TileMapLayer3D layers), `var units: Array[Node3D]` (unit holders), `var controls: Array[Control]`, `var ui_origin: Vector2`, `func is_empty() -> bool`.
  - `BuildTiming` (`extends RefCounted`, static only):
    - `static func ground_delay(dist: float, max_dist: float) -> float` → `GROUND_SPREAD * dist / max_dist`, 0 when `max_dist <= 0`.
    - `static func rise_offset(t: float, delay: float, depth: float) -> float` → `-depth` before `delay`, eases to `0.0` over `PIECE_TIME` with back-out, exactly `0.0` after. Use `Tween.interpolate_value` with `TRANS_BACK`, `EASE_OUT`.
    - `static func sink_offset(t: float, delay: float, depth: float) -> float` → `0.0` before `delay`, to `-depth` over `PIECE_TIME` with cubic-in, exactly `-depth` after.
    - `static func sink_delay(dist: float, max_dist: float, wave: int) -> float` → waves in order units (0), props (1), ground (2) packed into `SINK_TIME - PIECE_TIME`; ground far-to-near (far cells first).

- [ ] **Step 1: Write the failing test** `build_in_test.gd` with `test_timing()`:
  - `ground_delay(0, 10) == 0.0`, `ground_delay(10, 10) == 0.7`, `ground_delay(3, 0) == 0.0`
  - `rise_offset(0.0, 0.2, 3.0) == -3.0`; `rise_offset(0.2 + 0.35 + 0.01, 0.2, 3.0) == 0.0`; some sample inside `(0.2, 0.55)` is `> 0.0` (back overshoot) for at least one t
  - `sink_offset(0.0, 0.1, 3.0) == 0.0`; `sink_offset(1.0, 0.1, 3.0) == -3.0`
  - `sink_delay(10, 10, 2) < sink_delay(0, 10, 2)` (far first); every sink delay `+ PIECE_TIME <= SINK_TIME`
  - `BuildPlan.new().is_empty() == true`
  - print `FAILS %d` at the end, `quit()`.
- [ ] **Step 2: Run** the test; expect parse error / FAILS > 0.
- [ ] **Step 3: Implement** the three files to the interfaces above.
- [ ] **Step 4: Run** the test; expect `FAILS 0`.
- [ ] **Step 5: Commit** `Scene build-in: tuning, plan and timing math`.

### Task 2: SceneBuild node (stand-ins, nodes, controls)

Skills: `godot-prompter:tween-animation`, `godot-prompter:3d-essentials`

**Files:**
- Create: `scripts/run/scene_build.gd`
- Test: `scripts/tests/build_in_test.gd` (add cases)

**Interfaces:**
- Consumes: `BuildPlan`, `BuildTiming`, `build_in_tuning.gd` (Task 1).
- Produces: `SceneBuild` (`class_name SceneBuild extends Node`, `process_mode = PROCESS_MODE_ALWAYS`):
  - `signal finished`
  - `func hide_below(plan: BuildPlan) -> void` — same frame: hides each GridMap, creates stand-ins at `-DEPTH_3D`, offsets every node/control to its start depth. Records each piece's home (`position` for Node3D, `Vector2.ZERO` for controls).
  - `func rise(plan: BuildPlan) -> void` and `func sink(plan: BuildPlan) -> void` — start a run; `sink` creates stand-ins itself (GridMap hidden at start).
  - `func step(delta: float) -> void` — advances the run; `_process` calls it. Tests call it directly.
  - `func is_running() -> bool`
  - At rise end: real GridMaps visible, stand-ins freed, every Node3D back at its exact home, every control `offset_transform_position == Vector2.ZERO`, emit `finished`. At sink end: everything left sunk (scene is about to be freed), emit `finished`.
- Stand-ins: one `MultiMeshInstance3D` per mesh-library item used, `transform_format = TRANSFORM_3D`, mesh `= lib.get_item_mesh(id)`, instance transform = `grid_map.map_to_local(cell)`-based cell transform combined with `get_cell_item_basis(cell)` and `lib.get_item_mesh_transform(id)`, parented next to the GridMap so it shares its global transform; `cast_shadow` on. Delay per cell = `ground_delay(distance on XZ from plan.origin, max distance in plan)`.
- Props delay = their ground cell's delay + `PROPS_LAG`; units + `UNITS_LAG`; TileMapLayer3D layers use `PROPS_LAG` (rise whole). Controls: delay `= i * UI_STAGGER` sorted by distance of their global rect centre from `plan.ui_origin` (nearest first), depth `DEPTH_UI` downward (+Y on screen).

- [ ] **Step 1: Write failing tests** in `build_in_test.gd`:
  - `test_stand_ins()`: GridMap with a 2-item `MeshLibrary` (BoxMesh items), 6 cells of item 0 and 3 of item 1, under a root added to the tree. `hide_below` → GridMap `visible == false`, exactly 2 `MultiMeshInstance3D` children with `instance_count` 6 and 3. `rise`, then `step(0.1)` ×20 → GridMap `visible == true`, 0 stand-ins remain, `finished` emitted once.
  - `test_nodes_home()`: a Node3D at `(2, 1, 3)` in `plan.props` and one in `plan.units`; after `hide_below` its `position.y == 1 - 3.0`; after `rise` + 2.0 s of steps `position == Vector3(2, 1, 3)` exactly.
  - `test_controls_home()` (Review Focus 5): a `VBoxContainer` with two `Button`s in `plan.controls`; record each button's `position`; after `rise` + steps: `offset_transform_position == Vector2.ZERO` and `position` unchanged.
  - `test_sink()`: after `sink` + 1.0 s of steps every Node3D `position.y == home.y - 3.0`, `finished` emitted, `is_running() == false`.
  - `test_empty()`: `rise(BuildPlan.new())` emits `finished` on the first `step`.
- [ ] **Step 2: Run**; expect FAILS > 0.
- [ ] **Step 3: Implement** `scene_build.gd` to the interface. Read `docs/ui/motion_rules.md` first.
- [ ] **Step 4: Run**; expect `FAILS 0`.
- [ ] **Step 5: Commit** `Scene build-in: SceneBuild with GridMap stand-ins`.

### Task 3: RunFlow transition, cover, queue; motion rule

Skills: `godot-prompter:scene-organization`, `godot-prompter:multithreading` (threaded loading), `godot-prompter:godot-ui` (cover layer)

**Files:**
- Modify: `scripts/run/run_flow.gd` (whole `go()`, add `_ready`)
- Modify: `docs/ui/motion_rules.md` (rule 4)
- Test: `scripts/tests/build_in_test.gd` (add cases)

**Interfaces:**
- Consumes: `SceneBuild`, `BuildPlan`, `build_in_tuning.gd`.
- Produces on `RunFlow`:
  - `func go(state_name: String) -> void` — keeps today's state mapping, run-save deletion and music lines unchanged. When `not enabled()`: today's `change_scene_to_file`, nothing else.
  - `func cover_note(text: String) -> void` — shows `text` centred on the cover (empty string hides it).
  - `static func default_plan(root: Node) -> BuildPlan` — controls = visible direct Control children of every `CanvasLayer` under `root` (recursive over CanvasLayers only) plus direct Control children of `root`; `ui_origin` = bottom centre of the viewport.
  - `var _busy: bool`, `var _pending: String` (latest wins).
- Cover: `CanvasLayer` layer 128 child of RunFlow, full-rect black `ColorRect` (`mouse_filter` STOP while busy) + centred `Label` for `cover_note`.
- Sequence of an enabled `go()` (exact order):
  1. If `_busy`: `_pending = state_name`, return.
  2. `_busy = true`; `ResourceLoader.load_threaded_request(path)`; `get_tree().root.set_disable_input(true)` (verify the 4.7 name; fall back to the cover's STOP filter alone if absent).
  3. `old_plan = await _plan_of(current_scene)`; `scene_build.sink(old_plan)`; await `finished`; tween cover alpha 0→1 over `COVER_TIME`.
  4. Await frames until `load_threaded_get_status` is `THREAD_LOAD_LOADED`; on `FAILED`/`INVALID_RESOURCE`: `push_error`, then `change_scene_to_file(path)` instead of step 5.
  5. `change_scene_to_packed(load_threaded_get(path))`; await `get_tree().scene_changed`.
  6. `plan = await _plan_of(current_scene)`; in the same frame `scene_build.hide_below(plan)`; `cover_note("")`.
  7. Tween cover 1→0 over `COVER_TIME` while `scene_build.rise(plan)` runs; await `finished`.
  8. Enable input; `_busy = false`; if `_pending != ""`: take it, clear it, `go(it)`.
  - `_plan_of(node)`: `await node.build_in_plan()` if the method exists, else `default_plan(node)`.
- `_ready`: if enabled, defer a boot rise of the current scene (steps 6–8, cover starting at alpha 1).
- `motion_rules.md` rule 4: add one sentence naming scene transitions (`RunFlow.go`, ≈0.8 s sink + ≈1.2 s rise, not skippable) as the one exception, pointing to `docs/decisions/2026-11-14-scene-build-in.md`.

- [ ] **Step 1: Write failing tests**:
  - `test_default_plan()`: root `Control` with a `CanvasLayer` holding a `Panel` and a hidden `Label`, plus a direct `Button` child → `default_plan(root).controls` has the Panel and the Button, not the hidden Label.
  - `test_queue()` (Review Focus 1): load `run_flow.gd` as an instance not in the tree, set `_busy = true`, call `go("defeat")` then `go("victory")` → `_pending == "victory"` and no scene change happened.
- [ ] **Step 2: Run**; expect FAILS > 0.
- [ ] **Step 3: Implement** RunFlow and edit `motion_rules.md`.
- [ ] **Step 4: Run** `build_in_test`; expect `FAILS 0`.
- [ ] **Step 5: Manual check** with the windowed game (title is the main scene, no run needed): boot rises the title panels; New Run → title sinks, cover dips, next scene appears. Note anything that pops.
- [ ] **Step 6: Commit** `Scene build-in: RunFlow sinks, loads in background and rises`.

### Task 4: Stage plan and standalone battle

Skills: `godot-prompter:3d-essentials`

**Files:**
- Modify: `scripts/battle/stage_3d.gd` (add `collect_plan` near `build_props`, ~line 347)
- Modify: `scripts/battle/battle_view.gd` (add `build_in_plan`)
- Test: `scripts/tests/build_in_test.gd` (add case)

**Interfaces:**
- Consumes: `BuildPlan`.
- Produces:
  - `stage_3d.gd`: `func collect_plan(origin: Vector3) -> BuildPlan` — synchronous, reads live state: `grid_maps = [terrain]`; `props` = children of `_props_root`, `_prop_shadows_root`, `_tile_layers_root`, and the `GroundPaint` child's 3D children if present; `units` = values of `_holders`. Null roots are skipped.
  - `battle_view.gd`: `func build_in_plan() -> BuildPlan` → `stage.collect_plan(origin)` with origin = mean world position of the player start cells (`stage.cell_to_world`); returns `BuildPlan.new()` when `external` or the map failed to build.

- [ ] **Step 1: Write failing test** `test_stage_plan()` (Review Focus 4): instance `scenes/battle.tscn` standalone (`RunState` inactive), add to tree, await two frames → `build_in_plan()` has 1 grid map, `props.size() > 0`, `units.size() > 0`. Move one unit holder by `+2` on X, call again → that holder is in `units` with the new position (same node, live read).
- [ ] **Step 2: Run**; expect FAILS > 0.
- [ ] **Step 3: Implement** both methods.
- [ ] **Step 4: Run**; expect `FAILS 0`.
- [ ] **Step 5: Commit** `Scene build-in: stage plan and standalone battle`.

### Task 5: Exploration opts in

Skills: none new (existing code); read `docs/exploration/exploration_mode.md` section on transitions if unsure.

**Files:**
- Modify: `scripts/explore/explore_view.gd` (`_ready` lines 102–218, `_leave` ~718, the fade before `RunFlow.go` at ~1170, wipe ~1266)
- Modify: `ui/explore/explore_hud.gd` (add `func clear_fade() -> void` setting `_fader.color.a = 0.0`)

**Interfaces:**
- Consumes: `stage.collect_plan(origin)`, `RunFlow.cover_note(text)`.
- Produces on `explore_view.gd`: `signal built`, `var _built := false`, `func build_in_plan() -> BuildPlan` — if not `_built`, `await built`; then `hud.clear_fade()` and return `stage.collect_plan(world position of the leader's cell)`, or `BuildPlan.new()` if the location failed.
- Changes:
  - Replace `await hud.fade(0.0, Tune.EXPLORE_FADE)` at line 218 with `_built = true; built.emit()` when RunFlow build-in is enabled; keep the old fade when it is not (headless and screenshot runs unchanged).
  - Every early `return` in `_ready` after line 120 also sets `_built` and emits `built` (Review Focus 2).
  - The `Session.ensure` busy callback also calls `RunFlow.cover_note(...)` with the same text; the failure `hud.busy(...)` lines likewise (Review Focus 3).
  - Remove the `await hud.fade(1.0, ...)` that directly precedes a `RunFlow.go` in `_leave`, the line-1170 path and the wipe path, only when build-in is enabled. Fades for in-place combat stay.

- [ ] **Step 1: Implement** the changes.
- [ ] **Step 2: Parse check**: run `build_in_test` (it loads the scripts); expect `FAILS 0`.
- [ ] **Step 3: Manual check** — checksum `run_save.dat`, point `APPDATA` at a copied user folder, run the game windowed with `SEED=1` and walk room to room. Check: ground rises outward from the party, then props, then the party; leaving a room sinks units first; first visit of a new seed shows the busy line on black; `EXPLORE_START=<bad id>` (failed location) gives input back. Checksum `run_save.dat` again: unchanged.
- [ ] **Step 4: Commit** `Scene build-in: exploration rises from the party`.

---

## Self-review notes

- Spec rows covered: scenes (T3 default plan, T4, T5), trigger/origin (T2, T4, T5), motion and order (T1, T2), loading (T3), exit sink (T2, T3), UI stagger (T2, T3), never skippable (no toggle anywhere), duration (T1), rule 4 (T3), stand-ins (T2), painted layers whole (T2, T4), dip through black (T3 cover), edge cases: queue (T3), load fail (T3), explore fail (T5), empty plan (T2), boot (T3), headless off (T1, T3), paused tree (T2), unit holders (T4), shadows (T2), combat preview untouched (not loaded via RunFlow).
- Open: the exact 4.7 name of the viewport input switch is checked in Task 3 step 3.
