# Phase 6 Rewards and Builds Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task (the owner's chosen method for building from a plan). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** After a fight you choose 1 of 3 items, from about 40 that push different numbers, so two runs end with different parties.

**Architecture:** `Item` gains plain stat fields, and `Unit` applies them whenever gear changes. `Loot.offer` builds the three cards, and `reward_screen.gd` shows them. All new items are data, so `Loot.base_items()` finds them by folder.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility. Headless `extends SceneTree` tests with `_check` and `FAILS n`.

**Spec:** `docs/decisions/2026-11-02-rewards-and-builds.md`, and Phase 6 in `docs/roadmap.md`.

**Pattern:** Flat fields on `Item`, as `physical_armor` already is. Rejected: a modifier Resource list per item, because every effect here is one number on one stat, and rule-changing gear is out.

## Global Constraints

- No item may need "when", "if" or "instead". Every effect is a number on a stat line.
- No hidden effects on cursed items. They are always removable and always labelled.
- Never write, delete or run anything against `run_save.dat`. Do not run the explore scene or `EXPLORE_AUTOFIGHT`.
- `RunSave.VERSION` stays 1. Saved items are `.tres` copies, so new fields save by themselves.
- Scripts loaded by `-s` tests must not name an autoload.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing is pushed.
- Test command: `"D:\Programs\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . -s res://scripts/tools/reward_test.gd`. Passing prints `FAILS 0`. Before each commit also run `surface_test.gd`, `class_weapon_test.gd`, `honest_rules_test.gd`, `enemy_ai_test.gd`, `rival_unit_test.gd` and `sound_test.gd`.
- Script errors don't fail these tests on their own. Before each commit, read the output for `SCRIPT ERROR`, and load `reward_screen.gd`, `explore_view.gd`, `battle_view.gd` and `run_flow.gd` through a temporary scene that is removed afterwards.

## Review Focus

1. Swapping gear back and forth: stats return exactly, and it can't heal or stack. Test: `swapping_gear_changes_nothing_permanent`.
2. A cursed -HP item on a unit with low HP: it clamps to 1 HP, never kills, and comes back when removed. Test: `hp_penalty_never_kills`.
3. The bag is full when you take a card: the item isn't lost, and the card says so. Test: `full_bag_keeps_the_offer`.
4. A party with one class left, or a pool with too few usable items: the offer still fills, without repeats or a hang. Test: `offer_always_fills`.
5. A promoted unit's Move: class move plus gear, in either order. Test: `gear_move_stacks_on_class_move`.

---

### Task 1: Stats on gear

**Files:**
- Create: `scripts/tools/reward_test.gd`
- Modify: `scripts/inventory/item.gd`, `scripts/inventory/equipment.gd`, `scripts/battle/unit.gd`, `scripts/run/progression/classes.gd`, `ui/bag_grid.gd`

**Interfaces:**
- Produces, `Item`: `move_bonus`, `jump_bonus`, `spd_bonus`, `memory_bonus`, `ac_bonus`, `hp_bonus` (ints); `ap_regen_bonus`, `charge_bonus` (percent faster), `physical_resist`, `magic_resist` (floats); `cursed: bool`; `stat_summary() -> String`.
- Produces, `Equipment.total_stat(field: StringName) -> float`.
- Produces, `Unit`: base values kept apart from gear (`base_move`, `base_spd`, `base_jump`, `base_ac`, `base_max_hp`, `base_slots`), and `_sync_gear_stats()` run on every gear change. `Classes.apply_to_unit` sets `base_move`.

`start_turn` adds `ap_regen_bonus`. Charged abilities read `charge_bonus` when the cast starts. `Rules.take` resistances use the unit's resist fields plus gear. Off-hand and rings count like any worn item. `defense_summary` stays; tooltips show `stat_summary` as well.

- [ ] **Step 1: Write the failing tests:** one per stat; `swapping_gear_changes_nothing_permanent`; `hp_penalty_never_kills`; `gear_move_stacks_on_class_move`; `cursed_is_labelled_in_the_summary`.
- [ ] **Step 2: Run the test.** Expected: parse error.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests and the temporary compile scene.** Expected: `FAILS 0`, no `SCRIPT ERROR`.
- [ ] **Step 5: Commit** "Let gear move more stats than damage and armor".

### Task 2: About 40 items

**Files:**
- Create: `data/abilities/*.tres` and `data/items/*.tres` for the rows below
- Test: `scripts/tools/reward_test.gd`

Starting values. Today's items stay. Weapons stay inside the band pinned by `class_weapon_test.gd`, widened for these to 5.0 to 7.5, because the trade-off is the point.

| Item | Family | Pulls toward |
|---|---|---|
| Bastard Sword / Rapier | Sword | 1d10, accuracy 65 / 1d6, accuracy 90 |
| Halberd / Javelin Spear | Spear | 1d10, accuracy 65 / 1d6, accuracy 85, range 3 |
| War Hammer / Cudgel | Mace | 1d10, accuracy 65 / 1d6, accuracy 85 |
| Hatchet | Axe | 1d8, accuracy 75, one-handed |
| Stiletto | Dagger | 1d3, accuracy 95, grade A |
| Longbow / Hunting Bow | Bow | range 8, accuracy 65 / range 5, accuracy 85 |
| Arbalest / Hand Crossbow | Crossbow | 2d6, accuracy 60 / 1d6, one-handed, range 4 |
| Swift Staff | Staff | charge +25%, school Tempest |

| Item | Slot | Number |
|---|---|---|
| Boots of Haste | Legs | +1 Move |
| Climbing Hooks | Brace | +1 Jump |
| Quickening Ring | Ring | +3 SPD |
| Mind Ring | Ring | +1 memory slot |
| Stamina Charm | Amulet | +0.25 AP regen |
| Warded Cloak | Torso (Unarmored) | 15% magic resist |
| Chain Coat | Torso (Mail) | 10% physical resist |

| Cursed item | Slot | Upside | Cost |
|---|---|---|---|
| Blood Ring | Ring | +4 flat damage through STR/DEX stat bonus | -2 AC |
| Heavy Plate | Torso (Plate) | +16 armor | -1 Move |
| Reckless Boots | Legs | +2 Move | -3 AC |
| Glass Charm | Amulet | +0.5 AP regen | -8 HP |
| Hollow Crown | Head | +2 memory slots | -6 HP |
| Leaden Ring | Ring | +6 armor | -4 SPD |

- [ ] **Step 1: Write the failing tests:** `about_40_items` (38 to 45 non-consumable bases); `every_family_has_a_heavy_and_a_light`; `no_item_uses_rule_text` (no description contains "when", "if" or "instead"); `every_cursed_item_has_upside_and_cost`; `wide_band_holds`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Generate the `.tres` files.**
- [ ] **Step 4: Run all tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Add weapon variants, stat gear and cursed trade-offs".

### Task 3: The offer

**Files:**
- Modify: `scripts/run/loot.gd`, `scripts/run/shop_logic.gd`
- Test: `scripts/tools/reward_test.gd`

**Interfaces:**
- Produces: `Loot.offer(rng, node, party: Array, count := 3) -> Array[Item]`; `Loot.skip_gold(node) -> int`; `Loot.usable_by(item, party) -> bool`; `const CURSED_CHANCE := 1.0 / 6.0`, `const USABLE_MIN := 2`.

Each card rolls cursed at `CURSED_CHANCE`, else from the normal pool. At least `USABLE_MIN` cards pass `usable_by` for a living member. No base appears twice in one offer. Cursed items keep no rarity prefix, and rarity applies as today. Shops don't stock cursed items. Elites keep their rarity bonus. `skip_gold` is half of `gold_for`'s battle base.

- [ ] **Step 1: Write the failing tests:** `offer_has_three_different_items`; `at_least_two_usable`; `about_one_in_six_cursed` (over 600 seeded cards, 12% to 22%); `offer_always_fills`; `shops_stock_no_cursed`; `offer_uses_the_passed_rng`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run all tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** "Roll a three-card offer after fights".

### Task 4: The reward screen

**Files:**
- Modify: `scripts/run/reward_screen.gd`, `scenes/run/reward.tscn` only if a node is needed
- Test: `scripts/tools/reward_test.gd`

Gold is paid as today. Normal and elite fights show 3 cards with a Take button each, plus "Skip (+N gold)". After a choice, the others disable. The boss keeps its bigger reward: all `BOSS_ROLLS` items go to the bag, with no choice, as today. A full bag leaves the card selectable after you free room through the equipment window. Continue stays locked until you take or skip, so a stray click can't lose a reward. Cursed cards show their name and both numbers in a warning colour.

The offer must survive save and reload only if the screen can be left unresolved: it can't, because Continue is locked. Record that as a ruling if the code disagrees.

- [ ] **Step 1: Move the choice into a static helper, `Loot.take(item, bag) -> bool`, and write the failing test:** `full_bag_keeps_the_offer`; `take_adds_to_the_bag`.
- [ ] **Step 2: Run the test.** Expected: failures.
- [ ] **Step 3: Implement the helper and the screen.**
- [ ] **Step 4: Run all tests, the temporary compile scene and a `scenes/run/reward.tscn` smoke load.** That scene starts a throwaway run with `RunState.new_run` and does not save; checksum `run_save.dat` before and after. Expected: `FAILS 0`, no `SCRIPT ERROR`, checksum unchanged.
- [ ] **Step 5: Commit** "Choose one of three rewards after a fight".

### Task 5: Balance and docs

**Files:**
- Modify: `docs/STATE.md`, `docs/roadmap.md`, `docs/game_review_2026-11.md` is left alone

- [ ] **Step 1: Run `balance_sim.gd` once.** The sim's party stays in starting gear, so it can't show builds; this only checks that nothing broke. Expected: numbers close to Phase 5's. Record them.
- [ ] **Step 2: Update docs.** `docs/STATE.md` gets gear stats and the offer. `docs/roadmap.md` "Where things stand" records Phase 6 as built and awaiting the owner's test.
- [ ] **Step 3: Run all tests and the temporary compile scene.** Expected: `FAILS 0`. Checksum `run_save.dat`: unchanged.
- [ ] **Step 4: Commit** "Record Phase 6".
- [ ] **Step 5: Owner's test.** The roadmap's test can't be automated: "two runs end with obviously different parties." Ask the owner to play.
