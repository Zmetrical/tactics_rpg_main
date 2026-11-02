# Phase 8 Found, Not Told Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task (the owner's chosen method for building from a plan). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A world the player pieces together from what they touch, wordless endings at the gate, unlocks that make a second run worth starting, and real props in place of placeholders.

**Architecture:** All text stays in data files, so the owner can edit it without touching code. Class options are one key on existing event options. Endings are a choice on the existing victory screen, and unlocks are a small `ConfigFile` profile.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility. Headless `extends SceneTree` tests with `_check` and `FAILS n`.

**Spec:** `docs/decisions/2026-11-02-found-not-told.md`, and section 6 of `docs/superpowers/specs/2026-11-02-living-battlefield-design.md` for class options.

**Pattern:** Plain const tables, as `board_events.gd` and `campaign_text.gd` already are. Rejected: a dialogue addon or quest system, because nobody talks and nothing is tracked.

## Global Constraints

- No cutscenes, no quest log, no rival portraits, taunts or dialogue. No line explains the world or names the private background outright.
- Event text is two or three lines. Item lore is at most two short sentences. Style: plain medieval words, what is here and never why.
- Item text must not use "when", "if" or "instead" in a way that reads as a rule; `reward_test.gd` already checks those words.
- Scenery only from the owner's Synty models, medieval, no statues or vases, following `docs/set_dressing_rules.md`. If no model fits, keep the placeholder and tell the owner.
- Never write, delete or run anything against the real `run_save.dat`. Test exploration on a copied user folder with `APPDATA` set to it, and checksum the real file before and after.
- `RunSave.VERSION` stays 1. The profile is separate from the run save, and starting or losing a run never changes it.
- Scripts loaded by `-s` tests must not name an autoload.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing is pushed.
- Test command: `"D:\Programs\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . -s res://scripts/tools/found_test.gd`. Passing prints `FAILS 0`. Before each commit also run the other eight test files, read the output for `SCRIPT ERROR`, and compile-check `explore_view.gd`, `turn_director.gd`, `end_screen.gd` and `run_flow.gd` through a temporary scene that is removed afterwards.

## Review Focus

1. A class option when the only qualifying member is Down or gone: it isn't offered. Test: `class_option_needs_a_living_member`.
2. Rivals reach events too (`BoardAI._event`), and they have no use for class options: they must not crash or take one. Test: `rival_event_ignores_class_options`.
3. A missing or corrupt profile file: defaults, no crash, nothing unlocked. Test: `corrupt_profile_falls_back`.
4. Choosing an ending twice, or seeing the same ending again: one unlock per distinct ending. Test: `same_ending_unlocks_once`.
5. A harder difficulty in a saved run: the tier is read once when a run starts, and it is saved with the run. Test: `difficulty_is_fixed_for_the_run`.

---

### Task 1: The rival orc

**Files:**
- Create: `scripts/tools/found_test.gd`
- Modify: `data/rivals/hunter.tres` and any other rival party listing a goblin or orc, or `scripts/run/progression/classes.gd`

The record says rivals use the same classes as the player. Replace goblin and orc entries in rival parties with human units of the same role, so nobody falls back to Fighter with a weapon it can't hold.

- [ ] **Step 1: Write the failing test:** `every_rival_member_keeps_its_weapon` (build each rival's party the way `BoardAI` does; every member has a main-hand weapon).
- [ ] **Step 2: Run the test.** Expected: failure for Kael's orc.
- [ ] **Step 3: Fix the data.**
- [ ] **Step 4: Run all tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Give rivals human parties their classes can arm".

### Task 2: The background and the words

**Files:**
- Create: `docs/world_background.md` (private; never shown in the game)
- Modify: `data/run/campaign_text.gd`, `data/items/*.tres` (descriptions only)
- Modify: scene signposts and shrines' text source in `scripts/explore/explore_content.gd`, using a new `data/run/found_text.gd`

- The background: a page. A dead king, a crown behind the gate, why the lords hold Sigils, who the Warlord is. It keeps every line consistent. It is not quoted in the game.
- Every non-consumable item gets one or two short lines of lore after its functional text.
- `found_text.gd`: about 30 gravestone, sign and shrine lines, picked by a hash of the seed and location, never a game rng.
- Rewrite `campaign_text.gd` lines to match.

- [ ] **Step 1: Write the failing tests:** `every_item_has_lore`; `lore_is_short` (at most 160 characters added); `found_text_is_stable` (same seed and location give the same line); `found_text_uses_no_rng`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Write it all.**
- [ ] **Step 4: Run all tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Add the private background, item lore and found text".

### Task 3: Forty events

**Files:**
- Modify: `data/run/board_events.gd`, `scripts/run/board/turn_director.gd`, `scripts/run/board/board_ai.gd`, `scripts/explore/explore_content.gd`, `data/run/board_tuning.gd` if road squares get too few

**Interfaces:**
- Produces: option key `"class": &"fighter"` matching a class line (Fighter, Knight, Champion), or a promoted class alone. `Classes.line_of(id) -> StringName`, `Classes.party_has_line(party, line) -> bool` (living members only). A class option's label is prefixed "[Fighter]" and needs no roll.
- Produces: `Events.pick(seed, space, is_road)`: about half the table is tagged `"road": true`.

Measure how many road squares hold an event space today, and raise it only through `board_tuning.gd`. Outcomes stay the existing kinds: gold, heal, hurt, item, text.

- [ ] **Step 1: Write the failing tests:** `forty_events`; `about_half_are_road`; `most_have_a_class_option` (at least 26 of 40); `class_option_needs_a_living_member`; `class_line_matches_promoted`; `rival_event_ignores_class_options`; `event_text_is_short` (under 220 characters); `road_squares_get_events` (over a seed's world, at least 15% of road squares).
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Write the events and implement the option key.**
- [ ] **Step 4: Run all tests and an exploration walk on a copied user folder.** Expected: `FAILS 0`, no `SCRIPT ERROR`, real save's checksum unchanged.
- [ ] **Step 5: Commit** "Grow to forty events, with class options and road events".

### Task 4: Endings and unlocks

**Files:**
- Create: `scripts/run/profile.gd`
- Modify: `scripts/run/end_screen.gd`, `scripts/run/title` via `scripts/run/stub_screen.gd`, `scripts/run/run_state.gd`, `scripts/run/encounter_builder.gd`, `data/run/progression_tuning.gd`, `scripts/explore/run_save.gd`, `scripts/run/progression/recruit_logic.gd`

**Interfaces:**
- Produces, `Profile` (static, path argument for tests): `PATH := "user://profile.cfg"`; `load_data(path) -> Dictionary`; `record_ending(id, path) -> StringName` (returns what it unlocked, or `&""`); `const UNLOCK_ORDER`: recruits, starting gear, difficulty 1, difficulty 2.
- Produces: `RunState.difficulty: int`, saved with an optional key. `EncounterBuilder` raises enemy HP and damage by a `DIFFICULTY_SCALE` per tier.

**Rules:**
- The victory screen shows three plain choices: "Take the crown", "Break it", "Leave it". One line of result for each, then the normal summary. Defeat shows no choice and unlocks nothing.
- Recruits: the base pool stays 4 classes; Bram, Hild, Sera, Odo and the like are always possible. The first unlock adds two more named people per class to the pool, in `recruits.gd`.
- Starting gear: a title-screen choice of one extra item, from a short table of common items.
- Difficulty: a title-screen choice, read once when a run starts.

- [ ] **Step 1: Write the failing tests:** `corrupt_profile_falls_back`; `each_new_ending_unlocks_one`; `same_ending_unlocks_once`; `defeat_unlocks_nothing`; `difficulty_raises_enemy_stats`; `difficulty_is_fixed_for_the_run`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests and a `scenes/run/victory.tscn` smoke load on a copied user folder.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 5: Commit** "Add wordless endings and unlocks between runs".

### Task 5: Real props

**Files:**
- Modify: `tools/make_scenes.py` only if needed, `scenes/explore/props/{chest,cache,gate,shrine,signpost,quest_giver,recruiter,pouch,sealed_door}.tscn`

Use **blender-skills:set-dressing** for placement judgement. List what the owner's library holds for each placeholder, using `tools/synty_resolved.json`. Swap only what has a fitting model, keeping `interact_kind`, footprint and rules. A first look through the library found no villager or chest in the manifest, so report anything left as a placeholder rather than making art.

- [ ] **Step 1: Write the failing test:** `interactables_keep_their_rules` (each prop still has its `interact_kind` and `use_cells`).
- [ ] **Step 2: Swap the models.**
- [ ] **Step 3: Run all tests, `scene_audit.tscn`, and an exploration walk on a copied user folder.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 4: Commit** "Replace placeholder props from the Synty library".

### Task 6: Docs and read-through

**Files:**
- Modify: `docs/STATE.md`, `docs/roadmap.md`

- [ ] **Step 1: Update docs.** `docs/roadmap.md` "Where things stand" records Phase 8 as built and awaiting the owner's read and test.
- [ ] **Step 2: Run all tests.** Expected: `FAILS 0`. Checksum `run_save.dat`: unchanged.
- [ ] **Step 3: Commit** "Record Phase 8".
- [ ] **Step 4: Owner's read-through.** Terse text can read as empty, so the owner reads `docs/world_background.md`, `data/run/board_events.gd` and `data/run/found_text.gd`. The roadmap's test can't be automated: "a player wants a second run the moment the first one ends."
