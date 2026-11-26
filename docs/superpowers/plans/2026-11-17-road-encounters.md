# Road Encounters Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Walking a road between two stops loads at most 2 road scenes; the map, the world cache and the save stay as they are.

**Architecture:** A pure static module, `RoadFold`, reads the explore world and marks which road squares are *folded* (passed without loading a scene). When the party leaves a location toward a folded square, `explore_view.gd` walks the run through the folded squares one `Session.travel` at a time (each costs its tick, so rivals move as before) and crosses straight to the next square that keeps its scene. It stops early on a folded square where a rival or band stands. Road fights pay more so the run's EXP and gold totals hold.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility. Tests are `extends SceneTree` scripts in `scripts/tests/`, run with `D:/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://scripts/tests/<name>.gd`; they print `PASS`/`FAIL` lines and a final `failed: N`.

**Spec:** `docs/decisions/exploration/2026-11-17-road-encounters.md`

## Global Constraints

- The map does not change: no edit to `scripts/board/`, `scripts/world/`, `data/run/board_tuning.gd` or the world cache format (`explore_world.gd` `to_dict()` stays version 2).
- At most 2 scenes per road (`ROAD_SCENES_MAX := 2`); a road with more must-keep squares keeps them all.
- A folded square still costs 1 tick (one `Session.travel` per square).
- Never write or delete `user://run_save.dat`: run anything that may save with `APPDATA` pointed at a copied user folder (README "Protect the save"), and checksum the real file before and after.
- Tests run under `-s` have no autoloads: keep `RoadFold` free of `RunState`, `Sound` and other autoloads.
- The README says to check `git status` first: this branch carries much uncommitted owner work. Commit only this plan's files, by path.

## Review Focus

- **A rival standing on a folded square:** the party must stop there and that scene loads (test in Task 2).
- **A save made while standing on a folded square:** Continue must load that scene normally; folding only affects leaving (test in Task 2).
- **Walking back along a folded road:** the fold must work in both directions and stop at the same kept squares (test in Task 1).
- **A lock, gate, bridge or stair on a road:** that square is never folded, so no lock is skipped (test in Task 1).
- **Fleeing a fight onto a folded square:** `_go_to_room` must use the same pass-through as a walk (test in Task 2).

---

### Task 1: RoadFold, the pure fold rule

**Files:**
- Create: `scripts/explore/road_fold.gd`
- Modify: `data/run/explore_tuning.gd` (add `ROAD_SCENES_MAX := 2` beside the encounter constants)
- Test: `scripts/tests/road_fold_test.gd`

**Interfaces:**
- Consumes: `ExploreWorld` (`scripts/explore/explore_world.gd`): `location(id) -> Location`, `ids() -> Array`, `Location.kind` (`&"room"`/`&"path"`), `.shape` (`&"junction"` for 3+ ways), `.modifier` (`&"none"` or stair/bridge/gate), `.space_type` (0 = plain), `.exits: Array[Exit]`, `Exit.to`, `Exit.lock_id` (-1 = none).
- Produces:
  - `static func folded(world) -> Dictionary` — location id -> `true` for every folded road square. Pure and deterministic; cache the result on the world with `world.set_meta(&"road_fold", ...)`.
  - `static func is_folded(world, id: int) -> bool`
  - `static func next_kept(world, from_id: int, to_id: int) -> Array[int]` — the folded squares walked from `from_id` through `to_id` onward, in order, up to (not including) the first square that keeps its scene; `[]` when `to_id` is not folded.

- [ ] **Step 1: Write the failing test** `scripts/tests/road_fold_test.gd`. Load worlds with `ExploreWorld.load_cache(seed)` for seeds 1, 2, 3 (skip a seed with no cache and print it). A *road* is a maximal run of path squares with exactly 2 exits and shape other than junction, between two locations that are not such squares. Checks:
  - `"at most 2 scenes per road"`: for every road, kept count `<= ROAD_SCENES_MAX`, or every kept square is must-keep.
  - `"rooms and junctions never fold"`, `"locks, gates, bridges and stairs never fold"` (a square with `modifier != &"none"` or any exit with `lock_id >= 0`).
  - `"content is kept before plain squares"`: on a road with content squares (`space_type != 0`) and room left under the cap, every content square is kept.
  - `"roads of 1 or 2 squares are untouched"`.
  - `"the same both ways"`: for a folded road A..B, `next_kept(w, A, first)` reversed equals the folded part of `next_kept(w, B, last)`.
  - `"deterministic"`: two calls on fresh loads give equal dictionaries.
  - `"the map is untouched"`: location count before and after `folded()` is equal, and no location is removed or changed.
- [ ] **Step 2: Run it and see it fail**
  Run: `D:/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://scripts/tests/road_fold_test.gd`
  Expected: parse error, `road_fold.gd` not found.
- [ ] **Step 3: Implement `road_fold.gd`.** Keep order per road: must-keep squares, then content squares (in road order), then plain squares at evenly spaced positions (`floor((i + 0.5) * n / k)`, as `board_spaces.gd` `_cap_road` drops), until `ROAD_SCENES_MAX` kept. Everything else on the road is folded.
- [ ] **Step 4: Run the test**: Expected `failed: 0`, plus a printed line per seed: roads, roads folded, squares folded.
- [ ] **Step 5: Commit** `scripts/explore/road_fold.gd`, `scripts/tests/road_fold_test.gd`, `data/run/explore_tuning.gd` with message `Road encounters: fold road squares past 2 scenes per road`.

Skills: `godot-prompter:gdscript-patterns`, `godot-prompter:godot-testing`

### Task 2: Walk through folded squares

**Files:**
- Modify: `scripts/explore/explore_view.gd` (`_leave`, `_go_to_room`, `_begin_crossing`)
- Test: `scripts/tests/road_fold_test.gd` (live section), and a smoke run in `scenes/run/explore_preview.tscn`

**Interfaces:**
- Consumes: `RoadFold.next_kept(world, from_id, to_id) -> Array[int]`, `Session.travel(from, to)` (+1 tick, moves the party, reveals, runs the world tick), `RunState.board.actors_at(id) -> Array`.
- Produces: `func _pass_folded(to: int) -> int` in `explore_view.gd`. It travels the run through each folded square in order and returns the location to cross to: the first kept square, or the folded square where an actor now stands. It returns `to` unchanged when nothing is folded.

- [ ] **Step 1: Add the failing live checks** to `road_fold_test.gd`, using the world and board without a scene (no autoload needed: call the static parts). Checks:
  - `"a folded road costs a tick per square"`: simulate `_pass_folded`'s loop with a stub board, and the tick count equals folded squares + 1.
  - `"an actor on a folded square stops the walk there"`.
  If the loop can't run without autoloads, move it into `RoadFold.walk(world, from_id, to_id, has_actor: Callable) -> Dictionary` (`{"path": Array[int], "stop": int}`), test that, and have `_pass_folded` call it, so the logic stays testable.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.** `_leave(to)` and `_go_to_room(to)` call `to = _pass_folded(to)` first. `_begin_crossing` then crosses from the current scene's exit strip for the original exit (keep it as `strip_to`) to the returned location. Each folded square goes through `Session.travel(prev, s)`, so ticks, fog, visits and autosaves match a normal walk. The arriving scene's entry side comes from `came_from`, which is now the last folded square, a real neighbour of the kept square.
- [ ] **Step 4: Run the tests**: Expected `failed: 0`.
- [ ] **Step 5: Smoke run** with a copied user folder (README "Protect the save"; checksum `run_save.dat` before and after):
  `APPDATA=<scratch copy> EXPLORE_AUTOWALK=12 SEED=1 D:/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe --path . res://scenes/run/explore_preview.tscn`
  Expected: log lines `explore: crossing to <id>` never name a folded id except where an actor stands, ticks rise by folded squares + 1 per crossing, and there are no `SCRIPT ERROR` lines.
  Then start on a folded square, as a save made there would: `EXPLORE_START=<a folded id from Task 1's printout>` with `EXPLORE_AUTOWALK=2`. Expected: that scene loads, and the next walk passes the rest of the road's folded squares.
  Then flee: `EXPLORE_START=<a road square next to a folded one> EXPLORE_FORCE_ENC=1 EXPLORE_AUTOFIGHT=flee`. Expected: the flee lands on a kept square, or on a folded one only where an actor stands.
- [ ] **Step 6: Commit** `scripts/explore/explore_view.gd`, `scripts/tests/road_fold_test.gd` with message `Road encounters: pass folded road squares without loading them`.

Skills: `godot-prompter:gdscript-patterns`

### Task 3: Road fights pay to keep the run total

**Files:**
- Create: `scripts/tests/road_fold_pay.gd` (a measuring script, not a pass/fail test)
- Modify: `data/run/progression_tuning.gd` (`EXP_BY_SOURCE[&"ambush"]`), `scripts/run/run_tuning.gd` (add `ROAD_GOLD_MULT`), `scripts/explore/screen_host.gd` `open_reward` (apply it for a road fight), `scripts/explore/explore_view.gd` (`_show_spoils` passes whether the fight was a road fight: read `fight["source"] == &"ambush"` before `_clear_fight()` clears it)
- Test: `scripts/tests/reward_test.gd` (add checks)

**Interfaces:**
- Consumes: `RoadFold.folded(world)`, `EncounterRoll.chance(l, board, explore, 0, 0)` for a first visit.
- Produces: `const ROAD_GOLD_MULT: float` in `run_tuning.gd`, and the new `EXP_BY_SOURCE[&"ambush"]` value.

- [ ] **Step 1: Measure.** `road_fold_pay.gd` prints, for seeds 1-3, the sum of first-visit fight chance over every road square (before) and over kept squares only (after), and `multiplier = before / after`. Use one multiplier: the mean over the seeds, rounded to 0.25.
- [ ] **Step 2: Write the failing checks** in `reward_test.gd`: `"a road fight pays EXP_BY_SOURCE ambush"`, equal to `round(6 * multiplier)`; `"a road fight's gold is multiplied"`, `ROAD_GOLD_MULT == multiplier`; `"a room fight's pay is unchanged"`.
- [ ] **Step 3: Run it and see it fail.**
- [ ] **Step 4: Set the values** from Step 1 and apply `ROAD_GOLD_MULT` in `open_reward` only for a road fight.
- [ ] **Step 5: Run** `reward_test.gd` and `road_fold_test.gd`: Expected `failed: 0`.
- [ ] **Step 6: Commit** the files above with message `Road encounters: road fights pay more to keep the run total`.

Skills: `godot-prompter:gdscript-patterns`

### Task 4: Docs

**Files:**
- Modify: `docs/features.md` (Exploration table: a "Road scenes" row; Random encounters row), `docs/exploration/exploration_mode.md` (the path squares section), `docs/direction/polish_roadmap.md` (M5 "Road squares" line), `docs/direction/roadmap.md` (gap 1: point to the decision)

- [ ] **Step 1:** Write each change as the rule now stands: at most 2 road scenes per road, folded squares cost their tick, the map unchanged, road fight pay. Link `docs/decisions/exploration/2026-11-17-road-encounters.md`.
- [ ] **Step 2:** Check that no doc still says every road square loads or rolls: `grep -rn "every road square\|each road square" docs --include=*.md` finds nothing outside `docs/archive/` and `docs/decisions/`.
- [ ] **Step 3: Commit** the docs with message `Road encounters: docs`.
