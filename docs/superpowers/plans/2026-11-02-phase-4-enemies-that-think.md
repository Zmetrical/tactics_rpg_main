# Phase 4 Enemies That Think Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task (the owner's chosen method for building from a plan). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Enemies pick targets, positions and abilities by scoring them, so you lose a unit to a good decision and can see how you should have prevented it.

**Architecture:** A pure static scorer, `scripts/battle/ai_brain.gd`, returns the best `{cell, ability, aim}` for a unit; `Battle._run_ai` only carries it out. A table of roles (`scripts/battle/ai_roles.gd`) gives each enemy type its weights. The same brain supplies the tiles the range display shows.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility. Headless `extends SceneTree` tests with `_check` and `FAILS n`.

**Spec:** `docs/decisions/2026-11-02-enemies-that-think.md`, and Phase 4 in `docs/roadmap.md`.

**Pattern:** Utility scoring in one pure file. Rejected: a behavior tree or LimboAI, because the roadmap asks for DOS2-style scoring, and a new addon would add a dependency for one decision a turn. Rejected: one script per enemy type, because the owner chose one brain with different weights.

## Global Constraints

- The brain sees only what the player sees and uses the forecast's chances. It never reads upcoming rolls and never draws from a battle's `rng`, so seeds keep repeating. Ties go to the first candidate.
- No intent display: the range display shows what an enemy can reach, never what it will do. It's a rejected idea in `docs/roadmap.md`.
- Same intelligence at every depth. No difficulty setting in the brain.
- Surfaces are not scored, because they don't exist until Phase 5.
- Never write, delete or run anything against `run_save.dat`. Do not run the explore scene or `EXPLORE_AUTOFIGHT`.
- `battle.gd`, `ai_brain.gd` and `ai_roles.gd` load under `-s`, so they must not name an autoload.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing is pushed.
- Test command: `"D:\Programs\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . -s res://scripts/tools/enemy_ai_test.gd`. Passing prints `FAILS 0`. Before each commit also run `class_weapon_test.gd`, `honest_rules_test.gd`, `rival_unit_test.gd` and `sound_test.gd`.
- Script errors don't fail these tests on their own, and `-s` can't see scripts that name autoloads. Before each commit, read the output for `SCRIPT ERROR`, and load `battle_view.gd`, `explore_view.gd` and `run_flow.gd` through a temporary scene that is removed afterwards (Phase 3 lost a commit to this).

## Review Focus

1. A unit has no usable ability, no AP, or only spells: it moves sensibly, ends its turn, and the fight doesn't hang. Test: `no_ability_ends_turn`.
2. A unit is mid-charge, so `move_unit` refuses it: its turn still ends. Test: `charging_unit_ends_turn`.
3. A unit is boxed in, with nowhere to move: it attacks from where it stands. Test: `boxed_in_unit_still_attacks`.
4. The Warlord's horn sounds with no free tile near him: fewer orcs arrive, or none, with no crash. Test: `horn_with_no_room`.
5. A large fight on a big map: the brain doesn't stall the frame. Test: `plan_turn_is_fast` (12 units on a 12 by 10 map, under 50 ms in headless).

---

### Task 1: The scoring brain

**Files:**
- Create: `scripts/battle/ai_roles.gd`, `scripts/battle/ai_brain.gd`, `scripts/tools/enemy_ai_test.gd`
- Modify: `scripts/battle/unit_data.gd`

**Interfaces:**
- Produces, `AiRoles`: `const ROLES: Dictionary` of role id to weights; `static func of(unit) -> Dictionary` (`unit.data.ai_role`, else `&"brawler"`).
- Produces, `UnitData`: `@export var ai_role: StringName = &""`.
- Produces, `AiBrain`, all static:
  - `plan_turn(battle, unit) -> Dictionary`: `{cell: Vector2i, ability: Ability or null, aim: Vector2i, score: float}`
  - `action_value(battle, unit, cell, ability, aim, weights) -> float`
  - `position_value(battle, unit, cell, weights) -> float`
  - `threat_at(battle, unit, cell) -> float`: expected damage from hostiles that can reach `cell` next turn

**Starting weights:**

| Role | damage | kill | wounded | caster | height | safety | stay_near | keep_away | Used by |
|---|---|---|---|---|---|---|---|---|---|
| brawler | 1.0 | 15 | 3 | 0 | 1 | 0.2 | 0 | 0 | goblin, orc, Warlord, sim party |
| hunter | 1.0 | 20 | 10 | 10 | 1 | 0.3 | 0 | 0 | bandit |
| coward | 1.0 | 15 | 5 | 0 | 1 | 1.0 | 0 | 0 | deserter |
| marksman | 1.0 | 15 | 3 | 3 | 6 | 0.6 | 0 | 2 | crossbowman, goblin archer |
| guard | 0.8 | 10 | 2 | 0 | 1 | 0.1 | 4 | 0 | knight |
| caster | 1.2 | 15 | 3 | 3 | 2 | 0.8 | 0 | 3 | hedge mage, war priest |

**Rules to build:**
- Candidates: every reachable cell plus the current one, times every entry in `unit.abilities` the unit `can_use`, times every aim in range from that cell. `SpellDef` abilities are skipped, as they are today; enemy casters use catalog skills (Task 3). Also one "no action" candidate per cell.
- `action_value`, per victim of `battle.victims_at`: `damage * hit% * average damage`, using `AttackForecast.build` for hit and damage, with the mode from `Rules.get_roll_mode` evaluated as if the unit stood on `cell`. Add `kill` if the average damage reaches the victim's HP, `wounded * (1 - hp / max_hp)`, and `caster` if the victim's class or unit has a magical skill memorized. An ally hit counts as negative, at twice its damage. A charged ability counts at 0.6, because the target can walk away.
- `position_value`: `height * cell height`, `-safety * threat_at`, `stay_near * adjacent allies`, and `keep_away * distance to the nearest hostile, capped at 5`. Below half HP, a unit with a ranged ability doubles `safety` (the record's "hurt ranged enemies back away"). Leaving a tile next to a hostile costs `safety * that hostile's expected damage`, for the opportunity attack.
- With nothing in reach, add `-2 * distance to the nearest hostile`, so a unit always closes in or holds its ground.

- [ ] **Step 1: Write the failing tests** on a real `Battle` with a flat grid (copy `_flat_grid` from `balance_sim.gd`): `finishes_a_wounded_target` (two targets in reach: picks the one it can kill); `hunter_prefers_the_caster`; `marksman_takes_height`; `seeks_advantage` (a Dagger unit picks the tile behind its target when both reach); `guard_stays_by_allies`; `aoe_avoids_allies` (won't centre an area ability on an ally when a clean aim exists); `hurt_archer_backs_away`; `brain_uses_no_rng` (`rng.state` unchanged after `plan_turn`); `plan_turn_is_fast`.
- [ ] **Step 2: Run the test.** Expected: parse error, because `ai_brain.gd` doesn't exist.
- [ ] **Step 3: Implement.** Temporarily set the unit's cell to evaluate a candidate, restoring it before returning, because `Rules` reads `attacker.cell` and `height`.
- [ ] **Step 4: Run all tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Add a scoring brain with per-role weights".

### Task 2: Enemies use the brain

**Files:**
- Modify: `scripts/battle/battle.gd`, `scripts/battle/combat_tuning.gd`
- Test: `scripts/tools/enemy_ai_test.gd`

**Interfaces:**
- Consumes: `AiBrain.plan_turn`.
- Produces: `Tuning.AI_MAX_ACTIONS := 2`.

`_run_ai` loops up to `AI_MAX_ACTIONS` times: plan, move if the cell differs, use the ability with the existing lineup and presentation waits, then stop when the plan has no ability. Remove `_ai_score`, `_nearest_hostile` and `_first_damaging` if nothing else uses them. A charging unit ends its turn at once. Every exit path reaches `end_turn`.

- [ ] **Step 1: Write the failing tests:** `no_ability_ends_turn`; `charging_unit_ends_turn`; `boxed_in_unit_still_attacks`; `enemy_acts_twice_when_it_can_pay`; `whole_fight_finishes` (a full AI-against-AI fight ends inside the turn limit).
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests and the `scenes/battle.tscn` smoke load.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 5: Commit** "Run enemy turns through the brain".

### Task 3: The human roster

**Files:**
- Create: `tools/make_human_recolors.py`, `art/units/Adv_Adv_demo_humans.png`, `data/units/{bandit,deserter,crossbowman,knight,hedge_mage,war_priest}.tres`
- Modify: `scripts/battle/unit_sprites.gd`, `scripts/battle/unit_data.gd`, `scripts/battle/unit.gd`, `data/biomes/{plains,forest,ridge}.tres`, `data/units/{goblin,goblin_archer,orc,orc_warlord}.tres`
- Test: `scripts/tools/enemy_ai_test.gd`

**Interfaces:**
- Produces: `UnitData.skill_ids: Array[StringName]`. `Unit._init` learns those from `SkillCatalog`, and the unit needs matching `discipline_ranks`.

**Starting values:**

| Unit | HP | AC | Armor | Move | Role | Mods | Gear | Skills | Recolor of |
|---|---|---|---|---|---|---|---|---|---|
| bandit | 14 | 12 | Unarmored | 5 | hunter | DEX 2 | Dagger, Leather Brace | backstab | ranger, brown |
| deserter | 20 | 13 | Mail | 4 | coward | STR 2 | Spear, Iron Helm | none | fighter, grey |
| crossbowman | 14 | 12 | Mail | 4 | marksman | DEX 2 | Crossbow | aimed_shot | ranger, green |
| knight | 32 | 16 | Plate | 3 | guard | STR 2, CON 2 | Mace, Tower Shield, Steel Plate | anchor_smash | fighter, steel blue |
| hedge_mage | 14 | 11 | Unarmored | 4 | caster | INT 3 | Ember Staff | flame_arc, gale_lance | mage, purple |
| war_priest | 26 | 14 | Plate | 3 | caster | WIS 2, CON 1 | Mace, Iron Helm | thorn_lash, seismic_jolt | hooded figure, crimson |

Existing enemies get roles from the Task 1 table. Rosters:

| Biome | Roster, in spawn order |
|---|---|
| plains | bandit, bandit, deserter, goblin, crossbowman, hedge_mage |
| forest | goblin, bandit, goblin_archer, hedge_mage, deserter, war_priest |
| ridge | orc, crossbowman, knight, goblin, crossbowman, war_priest |

No enemy heals, because nothing heals until Phase 5. Hue shifts follow `tools/make_orc_red.py`, and the Warlord's sheet stays.

- [ ] **Step 1: Write the failing tests:** `six_humans_load_with_role_and_sprite`; `enemy_skills_are_learned_and_usable` (the hedge mage has Flame Arc in `abilities`); `rosters_mix_humans`; `no_recruit_pool_change` (still four classes).
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.** Generate the sheet, run `--import`, and add the `CHARACTERS` entries.
- [ ] **Step 4: Run all tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Add six human enemies with roles and recolored sprites".

### Task 4: Reading enemy range

**Files:**
- Modify: `scripts/battle/ai_brain.gd`, `scripts/battle/battle_view.gd`, `scripts/explore/explore_view.gd`
- Test: `scripts/tools/enemy_ai_test.gd`

**Interfaces:**
- Produces: `AiBrain.threat_cells(grid, unit, occupied: Dictionary) -> Dictionary`: `{move: Dictionary, attack: Dictionary}`, for a full turn's movement (`move_range`), whatever the unit has left this turn. `attack` covers every tile within range of a `move` tile, for each ability it could use. Spells don't count, because enemies don't cast them.

**Rules to build:**
- Hovering any enemy in `battle_view._rebuild_highlights` adds its `move` in `HL_REACH` and its `attack` in `HL_RANGE`, under the current unit's own highlights, whenever it isn't the executing state.
- Holding V adds the combined `attack` of all living enemies, in `HL_RANGE`. Check V is free first; if not, pick a free key and record a ruling.
- `explore_view` does the same for enemies visible before a fight, using its own hover and `stage.set_highlights`.

- [ ] **Step 1: Write the failing tests:** `threat_cells_cover_move_and_range` (a unit with move 2 and range 1 on an open grid: exact tile counts); `threat_uses_a_full_turn` (`movement = 0` changes nothing); `threat_respects_walls_and_units`; `threat_cells_ignore_spells`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests and the temporary compile scene.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 5: Commit** "Show enemy move and attack range on hover, and all of it on V".

### Task 5: The Warlord's horn

**Files:**
- Modify: `scripts/battle/battle.gd`, `scripts/battle/unit_data.gd`, `scripts/battle/battle_view.gd`, `data/units/orc_warlord.tres`
- Test: `scripts/tools/enemy_ai_test.gd`

**Interfaces:**
- Produces: `UnitData.horn_unit: UnitData`, `UnitData.horn_count := 0`; `signal unit_joined(unit: Unit)` on `Battle`; `Battle.add_reinforcement(data: UnitData, near: Vector2i) -> Unit` (`null` when no free walkable tile exists).

**Rules to build:**
- Once per fight, when a unit with a `horn_unit` first falls to half HP or below and survives the hit, `horn_count` orcs join on the nearest free walkable tiles, and the log says "The Warlord sounds his horn!". The Warlord's values: orc, 2.
- A joined unit starts with `ct` 0 and is a normal turn-order member. `battle_view` connects `unit_joined` to `stage.add_unit`.
- Reinforcements aren't depth-scaled, because `Battle` doesn't know the encounter's scale. Record this as a ruling.

- [ ] **Step 1: Write the failing tests:** `horn_sounds_at_half_hp`; `horn_sounds_once`; `no_horn_if_the_hit_kills`; `horn_with_no_room`; `joined_orcs_take_turns`; `fight_stays_open_after_the_horn` (`check_end` counts them).
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests and the smoke load.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 5: Commit** "Give the Warlord a horn that calls two orcs".

### Task 6: Balance and docs

**Files:**
- Modify: `data/units/*.tres`, `scripts/run/encounter_builder.gd`, `docs/STATE.md`, `docs/roadmap.md`

The sim's party also runs on the brain now, so its win rates can't be compared directly with Phase 3's. Read the shape, as before.

- [ ] **Step 1: Run `balance_sim.gd`.** Record the table in the ledger.
- [ ] **Step 2: Retune enemy stats only,** up to two passes. Targets from the record: the boss is winnable (above 0 at level 7) and still the lowest, and fights stay within 20 to 55 unit turns. Try to put elites below depth 8 battles in win rate, and record a ruling if that takes more than unit stats.
- [ ] **Step 3: Update docs.** `docs/STATE.md` gets the brain, roles, roster, range display and horn. `docs/roadmap.md` "Where things stand" records Phase 4 as built and awaiting the owner's test.
- [ ] **Step 4: Run all tests and the temporary compile scene.** Expected: `FAILS 0`, no `SCRIPT ERROR`. Checksum `run_save.dat`: unchanged.
- [ ] **Step 5: Commit** "Retune enemies for the new brain and record Phase 4".
- [ ] **Step 6: Owner's test.** The roadmap's test can't be automated: "you lose a unit because the enemy made a good decision, and you can see how you should have prevented it." Ask the owner to play. Only the owner can check how enemy turns feel, the range display, the recolors and the horn.
