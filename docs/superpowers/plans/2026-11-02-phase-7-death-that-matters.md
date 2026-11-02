# Phase 7 Death That Matters Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task (the owner's chosen method for building from a plan). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A fallen unit counts down, can be rescued with a flask charge, and otherwise becomes a crystal on the island holding its gear, which rivals can take.

**Architecture:** `Unit` gains a Down state beside `is_alive()`, so the 43 existing `is_alive()` checks keep meaning "can act". `Battle` owns the countdown, the hit on Down units and the rescue action. Crystals live on `BoardState`, keyed by location, because rivals have no `RunState`. Named recruits are one table.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility. Headless `extends SceneTree` tests with `_check` and `FAILS n`.

**Spec:** `docs/decisions/2026-11-02-death-that-matters.md`, and section 5 of `docs/superpowers/specs/2026-11-02-living-battlefield-design.md`.

**Pattern:** The rescue is an `Ability` added beside a Down ally, as scene opportunities are. Rejected: a new "Down" status in `statuses`, because statuses tick on the unit's own turn and are cleared by Cleanse.

## Global Constraints

- Never write, delete or run anything against the real `run_save.dat`. To test exploration or a save, copy the user folder and set `APPDATA` to the copy for that run. Checksum the real file before and after.
- `RunSave.VERSION` stays 1. New save keys are optional on load.
- Scripts loaded by `-s` tests must not name an autoload.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing is pushed.
- Test command: `"D:\Programs\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . -s res://scripts/tools/death_test.gd`. Passing prints `FAILS 0`. Before each commit also run the other seven test files, read the output for `SCRIPT ERROR`, and compile-check `explore_view.gd`, `battle_view.gd`, `run_save.gd` and `run_flow.gd` through a temporary scene that is removed afterwards.

## Review Focus

1. A unit is Down on fire or in a fight's last hit: no double death, and no crash. Test: `fire_on_a_down_unit_does_nothing`.
2. The last living unit goes Down while another is still Down: the run is lost once. Test: `all_down_loses_once`.
3. `board.flask` is parallel to the party, and a crystal removes a member: every flask stays with its owner. Test: `flasks_stay_with_their_owners`.
4. A bag too full to collect a crystal: nothing is lost, and the crystal stays. Test: `full_bag_leaves_the_crystal`.
5. `_write_back` builds a new `Equipment` with no class limits or stats: members lose their limits after every fight. Test: `write_back_keeps_limits` (found while planning; fix it here).

---

### Task 1: Down in a fight

**Files:**
- Create: `scripts/tools/death_test.gd`
- Modify: `scripts/battle/unit.gd`, `scripts/battle/battle.gd`, `scripts/battle/combat_tuning.gd`, `scripts/battle/ai_brain.gd`, `scripts/battle/combat_director.gd`, `scripts/battle/stage_3d.gd`, `scripts/battle/battle_view.gd`

**Interfaces:**
- Produces, `Unit`: `var down_turns := 0`, `is_down() -> bool`, `is_gone() -> bool`, `go_down(turns)`, `stand_up(hp)`. `Tuning.DOWN_TURNS := 3`, `Tuning.RESCUE_AP := 2.0`, `Tuning.RESCUE_HP_RATIO := 0.25`.
- Produces, `Battle`: `can_go_down: Callable` or simply player side; `signal unit_downed(unit)`, `signal unit_crystal(unit)`, `signal unit_rescued(unit)`; `var rescue_flask: Callable` (returns true and spends a charge for the rescuer).

**Rules:**
- A player unit at 0 HP goes Down instead of dying; it holds its tile, and `occupied` counts it. Enemies die as now.
- A Down unit's turn still comes round on the clock: `down_turns` falls by one, and at 0 it becomes a crystal: `unit_crystal` fires, and the tile frees.
- A hostile single-target attack can aim at a Down unit, and a landed hit takes one off the counter. Area and ground damage don't.
- `check_end`: no living player unit means the fight is lost. Down units don't stop a win.
- Rescue: a unit beside a Down ally gets a "Rescue" action for 2 AP and one charge of its own flask. The ally stands at 25% of max HP. No charge means it isn't offered.
- `AiBrain`: a hit on a Down unit is worth `DOWN_HIT_VALUE := 6.0`, lower than a typical attack on a living target.
- Drawing: a Down unit stays visible, tinted, with its counter as a label. The stage hides it only on crystal, and draws a crystal marker there.

- [ ] **Step 1: Write the failing tests:** `player_goes_down_not_dead`; `enemy_still_dies`; `counter_falls_on_its_own_turn`; `zero_becomes_crystal`; `down_holds_its_tile`; `hit_takes_one_off_the_counter`; `area_doesnt_hit_down`; `fire_on_a_down_unit_does_nothing`; `all_down_loses_once`; `win_with_someone_down`; `rescue_stands_at_25_percent`; `rescue_needs_a_flask_and_2_ap`; `rescue_only_beside`; `ai_prefers_a_living_target`; `ai_finishes_down_when_nothing_else`.
- [ ] **Step 2: Run the test.** Expected: parse error.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests, the compile scene and the smoke load.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 5: Commit** "Let fallen party members go Down, count down and be rescued".

### Task 2: Crystals on the island

**Files:**
- Modify: `scripts/run/board/board_state.gd`, `scripts/explore/explore_view.gd`, `scripts/explore/explore_content.gd`, `scripts/run/board/board_ai.gd`, `scripts/explore/run_save.gd`, `scripts/run/run_tuning.gd`

**Interfaces:**
- Produces, `BoardState`: `var crystals := {}` (location id to Array of `{name, cell, items}`), saved through `to_dict` / `from_dict` with optional keys.
- Produces: a pure `Crystals` helper in `scripts/run/progression/crystals.gd`: `drop(board, location, member, cell)`, `collect(board, location, index, bag) -> bool`, `rival_takes(board, actor, location)`.

**Rules:**
- `_write_back`: on a win, Down units stand at 1 HP, replacing `REVIVE_HP`. A unit that turned to a crystal leaves `RunState.party`, and its flask entry goes with it. Its worn gear goes to the crystal. Keep class limits and stats on the rebuilt `Equipment`.
- Fleeing with someone Down: the warning appears first; on leaving they become crystals.
- Crystals are walk-over props in exploration, using the existing prop flow in `explore_content.gd`. Collecting moves gear to the bag. If it doesn't all fit, what doesn't fit stays.
- Rivals: reaching a location with a crystal takes it through `_gain_item`. A hoarder personality heads for known crystals. Beating that rival returns the gear through its existing loot, which must be checked.
- Whole-party loss still ends the run.

- [ ] **Step 1: Write the failing tests:** `crystal_holds_worn_gear`; `crystal_is_saved_and_loaded` (through `to_dict`); `flasks_stay_with_their_owners`; `full_bag_leaves_the_crystal`; `rival_takes_a_crystal_on_arrival`; `rival_wears_what_it_can_and_carries_the_rest`; `write_back_keeps_limits`; `down_survives_a_win_at_1_hp`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests and the compile scene, then run an exploration fight on a copied user folder that loses a unit to a crystal.** Expected: `FAILS 0`, no `SCRIPT ERROR`, and the real save's checksum unchanged.
- [ ] **Step 5: Commit** "Leave crystals on the island, for you or a rival to collect".

### Task 3: Named recruits

**Files:**
- Create: `data/run/recruits.gd`
- Modify: `scripts/run/progression/recruit_logic.gd`, `scripts/run/progression/party_unit.gd`, `scripts/run/run_state.gd`, `scripts/run/board/board_actor.gd`, `scripts/explore/run_save.gd`, `scripts/skills/skill_catalog.gd`, `scripts/run/board/turn_director.gd`, `ui/hud/unit_view.gd`

**Interfaces:**
- Produces, `Recruits.TABLE`: eight rows of `{name, unit, skill}`, two per base class. Plus three names for the starting Fighter, Scout and Mage.
- Produces: `member_name: String` on `PartyMember` and `BoardActor.Member`, saved with an optional key. An old save's unnamed member draws a name on load from a fixed list, without touching any game rng.
- Produces: eight new catalog skills, numbers only, each usable only by its recruit through a `SkillDef.personal_to` field that `PartyUnit` checks.
- `Unit.unit_name` becomes "Name, Class"; the panel, logs and crystal use it. The panel shows a portrait: the sprite's standing front frame, enlarged.

- [ ] **Step 1: Write the failing tests:** `eight_recruits_two_per_class`; `personal_skill_is_only_theirs`; `no_personal_skill_uses_rule_text`; `recruit_gets_their_name`; `old_member_gets_a_name_without_rng`; `name_survives_save_keys`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests and the compile scene.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 5: Commit** "Give recruits names, personal skills and a face".

### Task 4: Balance and docs

**Files:**
- Modify: `scripts/tools/balance_sim.gd`, `docs/STATE.md`, `docs/roadmap.md`

- [ ] **Step 1: Teach `balance_sim.gd` to report units lost per win, and to rescue with flasks.** Win rates alone can't show this phase.
- [ ] **Step 2: Run it once.** Record the table. Expected: wins close to Phase 6's or higher, since a win no longer needs everyone alive, with some units lost per win. Retune only `DOWN_TURNS` or `DOWN_HIT_VALUE`, once, if nearly every win loses a unit.
- [ ] **Step 3: Update docs.** `docs/STATE.md` gets the rules, and `docs/roadmap.md` records Phase 7 as built and awaiting the owner's test.
- [ ] **Step 4: Run all tests, then load a copy of the real save.** Expected: `FAILS 0`, members named, nobody lost, real save's checksum unchanged.
- [ ] **Step 5: Commit** "Record Phase 7".
- [ ] **Step 6: Owner's test.** The roadmap's test can't be automated: "a player goes out of their way to recover a crystal." Ask the owner to play.
