# Phase 3 Weapons and Classes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task (the owner's chosen method for building from a plan). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give every unit a class and every weapon a matchup and an Advantage condition, so a player moves a unit on purpose to get a named Advantage.

**Architecture:** Two data files hold the tables: `scripts/battle/weapons.gd` (weapon and armor types, matchups, staff schools) and `data/run/class_table.gd` (classes). `Rules` stays the only place that decides rolls, and gains one function that lists every bonus so the forecast can explain it. Class limits go through `Equipment.requirement_error`, the check every equip path already uses.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility. Headless `extends SceneTree` tests with `_check` and `FAILS n`.

**Spec:** `docs/decisions/2026-11-02-weapons-and-classes.md`, and Phase 3 in `docs/roadmap.md`. The record wins where they differ.

**Pattern:** Plain const tables plus static helpers, as `progression_tuning.gd` and `skill_catalog.gd` already do. Rejected: a `ClassDef` Resource per class, because 12 rows read better side by side and nobody edits them in the Inspector.

## Global Constraints

- Never write, delete or run anything against `run_save.dat`. Save tests use a copy in the test's own path. Do not run the explore scene or `EXPLORE_AUTOFIGHT`.
- Keep `RunSave.VERSION` at 1: `load_run` rejects any other version, which would kill the owner's run. New save keys are optional on load.
- Scripts loaded by `-s` tests must not name an autoload (`RunState`, `RunFlow`, `Sound`).
- Do not re-propose rejected ideas in `docs/roadmap.md` (posture break, enemy intent display, rule-changing gear and others).
- All numbers are starting values. They live in tables, not in code.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing is pushed.
- Test command: `"D:\Programs\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . -s res://scripts/tools/class_weapon_test.gd`. Passing prints `FAILS 0`. Before each commit also run `honest_rules_test.gd`, `rival_unit_test.gd` and `sound_test.gd`.

## Review Focus

1. The owner's save holds a member wearing gear the new class forbids, such as a Mage in a Longsword: the gear goes to the bag, never vanishes. Test: `load_moves_forbidden_gear_to_bag`.
2. A unit swaps away the weapon a memorized skill needs: the skill leaves the action list and comes back on re-equip, and it stays memorized. Test: `skill_returns_with_weapon`.
3. An enemy or test unit has no class: no limits apply, and nothing crashes. Test: `classless_unit_has_no_limits`.
4. A Spear attacks at range 2 with an enemy adjacent: no ranged Disadvantage, and it plays as melee. Test: `spear_is_not_ranged`.
5. Advantage and Disadvantage both apply: they cancel, and the damage step goes too. Test: `cancelled_advantage_gives_no_step`.

---

### Task 1: Weapon and armor data

**Files:**
- Create: `scripts/battle/weapons.gd`, `scripts/tools/class_weapon_test.gd`, and in `data/`: `abilities/{spear,mace,dagger,crossbow}.tres`, `items/{spear,mace,dagger,crossbow,ember_staff,storm_staff,thorn_staff,stone_staff,steel_plate}.tres`
- Modify: `scripts/inventory/item.gd`, `scripts/battle/ability.gd`, `scripts/battle/unit_data.gd`, `scripts/battle/unit.gd`, existing item, ability and unit `.tres` files

**Interfaces:**
- Produces, `Weapons`: `enum Type { NONE, SWORD, SPEAR, AXE, MACE, BOW, CROSSBOW, DAGGER, STAFF }`; `enum Armor { UNARMORED, MAIL, PLATE }`; `const STRONG := {SWORD: UNARMORED, AXE: PLATE, MACE: MAIL, BOW: UNARMORED, CROSSBOW: PLATE, DAGGER: MAIL}`; `const MATCHUP_MULT := 1.25`; `const SCHOOL_STATUS := {&"torrent": &"wet", &"tempest": &"wet", &"verdant": &"restrained"}`; `static func type_name(t: int) -> String`; `static func armor_name(a: int) -> String`.
- Produces, `Item`: `@export var weapon_type: int`, `@export var armor_type: int`, `@export var school: StringName`. `Ability`: `@export var reach := false`. `UnitData` and `Unit`: `armor_type: int`. `Unit`: `func weapon_for(a: Ability) -> Item` returns the worn item granting `a`, else main hand, else a non-off-hand weapon in the off hand, else null.

**Data, starting values:**

| Item | Type | Hands | Stat | Dice | Accuracy | Grade | Range | Other |
|---|---|---|---|---|---|---|---|---|
| Shortsword, Longsword, Goblin Blade | Sword | as today | as today | as today | as today | as today | 1 | |
| Greataxe | Axe | as today | as today | as today | as today | as today | 1 | |
| Shortbow | Bow | as today | as today | as today | as today | as today | 6 | |
| Quarterstaff | Staff | as today | as today | as today | as today | C | 1 | school torrent |
| Ember, Storm, Thorn, Stone Staff | Staff | two | INT, except Thorn and Stone WIS | 1d6 | 80 | C | 1 | school cinder, tempest, verdant, tremor |
| Spear | Spear | one | STR | 1d8 | 75 | C | 2 | reach, `req_str` 1 |
| Mace | Mace | one | STR | 1d8 | 75 | C | 1 | |
| Dagger | Dagger | one | DEX | 1d4 | 85 | B | 1 | |
| Crossbow | Crossbow | two | DEX | 1d10 | 70 | C | 6 | |

- Armor items: Iron Helm, Iron Cuirass and Iron Greaves are Mail. Leather Brace is Unarmored. Steel Plate is a new torso item: Plate, `physical_armor` 12, `req_str` 2.
- Unit armor: fighter Mail; ranger, mage, goblin and goblin archer Unarmored; orc Mail; orc warlord Plate.

Staff Advantage has no status for Cinder or Tremor until Phase 5 surfaces arrive. Their staffs simply have no condition yet.

- [ ] **Step 1: Write the failing tests:** `weapon_families_are_set` (every weapon in `data/items` has a type other than NONE, except Tower Shield and Spellbook); `new_items_load`; `enemy_armor_matches_record`; `weapon_for_finds_the_granting_item`.
- [ ] **Step 2: Run the test.** Expected: parse error, because `weapons.gd` does not exist.
- [ ] **Step 3: Add the fields, `weapons.gd` and the data.** New items reach loot and shops without code, because `Loot.base_items()` reads the folder.
- [ ] **Step 4: Run the tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Add weapon families, armor types and the missing weapons".

### Task 2: The new combat rules

**Files:**
- Modify: `scripts/battle/rules.gd`, `scripts/battle/battle.gd`, `scripts/battle/combat_tuning.gd`, `scripts/battle/combat_director.gd`
- Test: `scripts/tools/class_weapon_test.gd`

**Interfaces:**
- Consumes: `Weapons`, `Unit.weapon_for`.
- Produces, in `Rules`:
  - `static func is_behind(attacker: Unit, defender: Unit) -> bool` (strictly behind: dot product < 0)
  - `static func weapon_condition(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> String` (the condition's text when met, else "")
  - `static func matchup_mult(attacker: Unit, target: Unit, ability: Ability) -> float`
  - `static func step_dice(dice: String) -> String` and `static func step_bonus(dice: String) -> int`
  - `static func explain(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> Array[String]`
- Changes: `Tuning.HIT_BONUS_BEHIND := 10`, `Tuning.HIT_BONUS_HIGH_GROUND := 5`. `roll_damage` and `resolve_attack` gain a trailing `mode` argument defaulting to NORMAL. `ADV_VS_STATUSES` adds `restrained`.

**Rules to build:**
- `get_roll_mode`: Advantage comes only from the statuses and `weapon_condition`. Flanking and ranged high ground stop giving Advantage. Disadvantage sources stay, except a `reach` ability is not ranged.
- `hit_chance` adds the flat bonuses for all ATTACK rolls.
- `scaling_bonus`: `max(mod(ability.stat), 0)` times the grade of `weapon_for(ability)`, floored. No weapon gives 0. `ability.scaling_grade` is read only from a weapon's own ability.
- Which rules apply: physical abilities use their weapon's matchup and condition. Magical abilities have no matchup, and their only condition is the Staff rule, when `weapon_for` is a Staff.

| Weapon | Condition is met when | Text |
|---|---|---|
| Sword | target's HP, armor and barrier are all full | "target undamaged" |
| Spear | an ally of the attacker is adjacent to the attacker | "beside an ally" |
| Axe | `target.hp * 2 < target.max_hp` | "target below half HP" |
| Mace | `target.armor_shred_stacks > 0` | "target has Shred" |
| Bow | `attacker.movement >= attacker.move_range` | "didn't move" |
| Crossbow | `attacker.height > target.height` | "higher ground" |
| Dagger | `is_behind` | "behind the target" |
| Staff | target has `SCHOOL_STATUS[school]` | "target is <Status>" |

- Damage step: `1d4` to `1d6`, `1d6` to `1d8`, `1d8` to `1d10`, `1d10` to `1d12`, and `1d12` stays with `step_bonus` +2. `2d6` becomes `2d8`. `2d12` gets +2 once.
- Saves: the record's "reroll the hit" has no roll to reroll on a SAVE or AUTO spell. So on Staff Advantage a SAVE target rolls its save with Disadvantage and takes the damage step, and an AUTO spell takes the damage step only. Record this as a ruling.
- `Battle._resolve` applies `matchup_mult` to physical SAVE amounts per victim and passes the mode through. Matchups round to the nearest whole number.
- `CombatDirector.classify`: a `reach` ability is MELEE.

- [ ] **Step 1: Write the failing tests.** One assertion for each row of the condition table, met and not met; `flanking_no_longer_gives_advantage`; `behind_adds_10_high_ground_adds_5`; `step_dice_table` (every row above); `matchup_only_when_strong` (Axe vs Plate 1.25, Axe vs Mail 1.0, Staff 1.0, spell 1.0); `scaling_uses_wielded_grade` (a skill with C-grade Longsword and STR 3 adds 2; with no weapon adds 0; a spell with a B weapon uses B); `spear_is_not_ranged`; `cancelled_advantage_gives_no_step`; `staff_spell_save_has_disadvantage`.
- [ ] **Step 2: Run the test.** Expected: failures for each.
- [ ] **Step 3: Implement,** keeping every source of Advantage in `get_roll_mode` through `weapon_condition`.
- [ ] **Step 4: Run all four tests.** `honest_rules_test.gd` may need its base-chance setup updated if a flat bonus now applies; change only setup, not what it asserts. Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Apply matchups, weapon conditions and the new Advantage rule".

### Task 3: Skills need weapons

**Files:**
- Modify: `scripts/skills/skill_catalog.gd`, `scripts/skills/skill_def.gd`, `scripts/battle/unit.gd`
- Test: `scripts/tools/class_weapon_test.gd`

**Interfaces:**
- Produces: `SkillDef.required_weapons: Array[int]` (empty = none) and `Unit.can_use(a: Ability) -> bool`. `_rebuild_abilities` leaves out memorized skills whose weapon is missing, so the action list and the AI need no change.

**Owner's table to review (the record asked for this draft):**

| Skills | Requires |
|---|---|
| All Warrior skills | Sword, Spear, Axe or Mace |
| Backstab, Skirmish Cut | Dagger or Sword |
| Death Mark, Briar Trap | Dagger, Bow or Crossbow |
| Sidearm Shot | Bow, Crossbow or Dagger |
| Aimed Shot, Headshot, Snare Shot, Thorn Volley | Bow or Crossbow |
| Every magical skill | None; casting works with no weapon |

Update these effect texts, which describe old rules: Backstab ("Flanking gives it Advantage") and Aimed Shot ("High ground gives it Advantage"). New text states the wielded weapon's condition applies.

- [ ] **Step 1: Write the failing tests:** `every_physical_skill_has_a_requirement`; `spells_need_no_weapon`; `skill_returns_with_weapon` (unequip the bow: Aimed Shot leaves `abilities` and stays memorized; re-equip: it returns).
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all four tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Make physical skills require a weapon".

### Task 4: Classes

**Files:**
- Create: `data/run/class_table.gd`, `scripts/run/progression/classes.gd`
- Modify: `scripts/run/progression/progression.gd`, `scripts/run/progression/party_unit.gd`, `scripts/run/run_state.gd`, `scripts/run/board/board_actor.gd`, `scripts/inventory/equipment.gd`, `data/run/progression_tuning.gd`, `scripts/battle/unit_data.gd`, `data/units/{fighter,ranger,mage}.tres`
- Test: `scripts/tools/class_weapon_test.gd`

**Interfaces:**
- Produces, `ClassTable.CLASSES`: id to `{name, armor, weapons, disciplines, move, promotes_to, off_hand}`, with the 12 rows of the record's Classes table. Promoted classes list all their weapons, base ones included. `off_hand`: `tower_shield` for the Fighter line and War Priest; `spellbook` for the Mage and Acolyte lines.
- Produces, `Classes` (static, no autoloads):
  - `id_of(member) -> StringName` (the member's `class_id`, else `unit_data.class_id`, else `&"fighter"` for old goblin and orc recruits)
  - `apply_limits(equipment, id: StringName) -> void`
  - `can_spend(member, disc: StringName) -> bool`
  - `offered_disciplines(member) -> Array[StringName]`
  - `can_promote(member) -> bool`, `promote(member, id: StringName) -> bool`
- Produces: `class_id: StringName` on `PartyMember`, `BoardActor.Member` and `UnitData`. `P.PROMOTION_LEVEL := 4`, `P.OUTSIDE_RANK_CAP := 1`. `Equipment.allowed_weapons: Array`, `Equipment.armor_limit: int` and `Equipment.allowed_off_hand: Array`; empty or -1 means no limit.

**Rules to build:**
- `requirement_error` also returns "Knight can't use Crossbows." style messages, so every equip path refuses the same way.
- Off-hand items are matched by item file name, from `off_hand`.
- `can_spend`: a home discipline always. An outside discipline only if it is the member's one outside discipline, or they have none yet, and its total rank is below `OUTSIDE_RANK_CAP`.
- A rank above the cap that a member already holds stays. Stormcaller keeps its Cinder ranks.
- `promote` changes `class_id` only. `PartyUnit.build` sets `move_range`, `armor_type` and the limits from the class, so a promoted member's data is one field.
- Promotion adds no AC, HP or stats, because the record doesn't list any.

- [ ] **Step 1: Write the failing tests:** `class_table_matches_record` (spot-check Knight, Marksman, Stormcaller, War Priest); `class_limits_refuse_weapon_and_armor`; `classless_unit_has_no_limits`; `outside_discipline_capped_at_rank_1`; `only_one_outside_discipline`; `promotion_needs_level_4_and_a_listed_class`; `promotion_changes_move_armor_and_weapons`; `promotion_keeps_old_weapons`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all four tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Add the 12 classes, equip limits, discipline cap and promotion".

### Task 5: The Acolyte, recruits, enemies and rivals

**Files:**
- Create: `data/units/acolyte.tres`
- Modify: `data/run/progression_tuning.gd`, `scripts/battle/unit_sprites.gd`, `scripts/run/progression/progression.gd`, `scripts/run/rival/power.gd`, `scripts/run/board/board_ai.gd`
- Test: `scripts/tools/class_weapon_test.gd`

**Interfaces:**
- Consumes: `Classes.can_spend`, `Classes.can_promote`, `Classes.promote`, `Classes.apply_limits`.

**Rules to build:**
- Acolyte: `max_hp` 22, `ac` 12, `move` 4, WIS 3, CON 1, `discipline_ranks` verdant 2 and tremor 1, wearing Mace and Leather Brace. Sprite: the unused hooded figure at block (9, 0).
- `RECRUIT_POOL`: fighter, mage, ranger, acolyte.
- `auto_spend` only spends where `can_spend` allows, and then promotes to the class's first `promotes_to` when it can.
- Rival gear: `gear_gain` scores 0 for gear the class forbids, and the item is carried in `items`, as the record says.

- [ ] **Step 1: Write the failing tests:** `acolyte_loads_with_class_and_sprite`; `recruit_pool_is_human`; `auto_spend_respects_cap`; `rival_promotes_at_level_4`; `rival_ignores_forbidden_gear`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all four tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Add the Acolyte, human-only recruits and class-aware rivals".

### Task 6: Old saves

**Files:**
- Modify: `scripts/explore/run_save.gd`
- Test: `scripts/tools/class_weapon_test.gd`

**Interfaces:**
- Consumes: `Classes.id_of`, `Classes.apply_limits`.
- Produces: `_member` saves `"class"`. `_fill_member` reads it with `md.get("class", &"")`, applies limits before equipping, and returns refused items.

- The player's refused gear goes to `RunState`'s bag. A rival's goes to its `items`. If an item does not fit the bag, it is still kept: expand or use whatever the bag's overflow path is, and record a ruling if there is none.
- `RunSave` names `RunState`, so it can't compile under `-s`. Put the old-save logic in a static `Classes.restore_gear(member, gear: Array) -> Array` (returns what was refused), and test that.

- [ ] **Step 1: Write the failing tests:** `old_member_gets_class_from_unit` (fighter, ranger and mage); `old_goblin_recruit_becomes_fighter`; `load_moves_forbidden_gear_to_bag` (a Mage's Longsword comes back in the refused list and is not lost).
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.** Keep `VERSION` at 1.
- [ ] **Step 4: Run all four tests, and checksum `run_save.dat`.** Expected: `FAILS 0`, checksum unchanged.
- [ ] **Step 5: Commit** "Assign classes when loading older saves".

### Task 7: What the player sees

**Files:**
- Modify: `ui/attack_forecast.gd`, `ui/hud/unit_view.gd`, `scripts/run/board/turn_director.gd`, `scripts/explore/explore_view.gd`, `ui/equipment_window.gd`
- Test: `scripts/tools/class_weapon_test.gd`

**Interfaces:**
- Consumes: `Rules.explain`, `Classes.offered_disciplines`, `Classes.can_promote`, `Classes.promote`.

**Rules to build:**
- `Rules.explain` lists every line that applies, in this order, for example: "Advantage: target below half HP (Axe)", "Strong: Axe vs Plate +25%", "Behind +10% to hit", "High ground +5% to hit", "Target AC -18% to hit", "Disadvantage: enemy adjacent". `AttackForecast.build` puts them in `note`, and its damage numbers include the step and the matchup.
- `_level_up_cards` and `explore_view._level_up` offer only `offered_disciplines`. A member who can promote gets a card first: "Promote: <name>" with its two classes, each showing armor, added weapon and move, plus Later.
- The unit panel shows class name and armor type, so enemies can be read by class.
- The equipment window shows `requirement_error`'s message when an item is refused. Check this path already displays it; if it does, change nothing.

- [ ] **Step 1: Write the failing tests:** `forecast_explains_every_bonus`; `forecast_damage_includes_step_and_matchup`; `offered_disciplines_hides_capped_ones`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.** Compile-check `explore_view.gd` and `turn_director.gd` through a temporary scene, as in Phase 2, and remove it.
- [ ] **Step 4: Run all four tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Explain every bonus in the forecast and add the promotion card".

### Task 8: Balance and docs

**Files:**
- Modify: `scripts/tools/balance_sim.gd`, `scripts/skills/skill_catalog.gd`, `data/abilities/*.tres`, `docs/STATE.md`, `docs/roadmap.md`, `docs/combat_stats.md`, `docs/skills.md`

- [ ] **Step 1: Run `balance_sim.gd`** with the classed party. It runs 30 fights per case and never saves. Record the table in the ledger next to Phase 1's: d0 83/90, d3 ~33/43, d6 10/37, d8 7/17, elite 27/23, miniboss 23/20, boss 3/13.
- [ ] **Step 2: Retune skill dice and weapon grades in their tables.** Skills lost their own grades, so aim for fight lengths still within 20 to 55 unit turns and the boss still lowest. Don't chase exact win rates: the sim's party plays skills poorly. Also move elites above depth 8 battles in difficulty if a grade change doesn't already do so; record a ruling if it can't be done in tables alone.
- [ ] **Step 3: Update docs.** `docs/combat_stats.md` and `docs/skills.md` get the new rules, and `docs/STATE.md` the class system. `docs/roadmap.md` "Where things stand" records Phase 3 as built and awaiting the owner's test.
- [ ] **Step 4: Run all four tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Retune skills for weapon scaling and record Phase 3".
- [ ] **Step 6: Owner's test.** The roadmap's test can't be automated: "without being told, a new player moves a unit to get a named Advantage." Ask the owner to play. Only the owner can check the promotion card, the forecast's readability and class limits in play.
