# Itemization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the paper doll, bag grid, rarity and affixes with fixed items, 6 main and 3 backpack slots, primary and secondary weapons, item effects and recipes.

**Architecture:** Items stay `Resource` data, with a small set of typed effect kinds run by one engine (`item_effects.gd`), so 79 items need no per-item scripts. `Equipment` owns slots and what counts as active. `RunState.bag` keeps its name but becomes a plain stash plus key pouch, which avoids rewriting its many callers.

**Tech Stack:** Godot 4.7.2, GDScript, headless `SceneTree` test scripts in `scripts/tests/` (no framework), Python tools in `tools/`.

**Spec:** `docs/inventory/itemization.md`. Decisions: `docs/decisions/party/2026-11-05-itemization.md`.

## Global Constraints

- Before writing Godot code, load the matching `godot-prompter:*` skill named in the task. Applies to subagents too.
- Slots are fixed: Primary 1, Secondary 1, Main 6, Backpack 3, stash 12. Key pouch has no limit.
- Never delete `run_save.dat`. Any run that may save sets `APPDATA` to a copied user folder first. `scripts/tests/` scripts in this plan must not touch the real save.
- Run only the tests a task names. No full test sweeps and no renders unless the owner asks. The one allowed sim run is Task 18.
- Combat is tested in `scenes/run/combat_preview.tscn`, not by generating a world.
- HUD and combat motion follow `docs/ui/motion_rules.md`. Card dip and lean on Confirm stays rejected.
- Item names, flavor and scenery stay medieval. No statues or vases. Don't copy Dota item names.
- No random procs. Every item effect a player can trigger must appear in the forecast or the item card.
- Numbers live in `scripts/battle/combat_tuning.gd`, `scripts/run/run_tuning.gd` and item data. All are starting values.
- Each stage ends with `docs/features.md` and affected system docs describing what is now built, with their "planned" notes removed.
- `godot` is not on the Bash `PATH` here. Use the owner's Godot 4.7.2 executable, found through the `mcp__godot__get_godot_version` tool or by asking.
- Commit messages end with the attribution line the session gives.

Test command form:

```bash
godot --headless --path . -s res://scripts/tests/itemization_test.gd
```

`Identifier not found: RunState` compile errors from dependent scripts are expected under `-s` (README). A test that needs autoloads runs as a `.tscn`, as `scripts/tests/roll_hint_test.tscn` does. Pass means `FAILS 0`.

## Review Focus

1. **An old save with rolled items, crystals and rival gear.** It loads once, keeps matching weapons, refunds the rest, and never re-backs-up over the first backup. Test in Task 6.
2. **A swap with too little AP, with an empty primary, or while aiming.** It is refused without side effects, an empty primary is allowed, and aiming is cancelled. Test in Task 3.
3. **Moving a defense item to the backpack and back.** The pool clamps down and never refills. Test in Task 3.
4. **Full slots and a full stash.** Gains are refused without being lost, and a combine whose parts free a slot still succeeds when every slot is full. Tests in Tasks 4 and 12.
5. **An aura carrier who goes Down, dies or backpacks the item.** The aura stops at once. Test in Task 10.

---

# Stage 1: Slots and stats

The game plays with the current items, mapped across.

### Task 1: Item model and data conversion

**Files:**
- Modify: `scripts/inventory/item.gd`
- Create: `tools/convert_items_v2.py`, `scripts/tests/itemization_test.gd`
- Modify: all `data/items/*.tres` (through the tool)

**Interfaces:**
- Produces: `Item.ItemType { WEAPON = 0, MAIN = 1, CONSUMABLE = 7, KEY = 8 }`; `Item.Category { NONE, CONSUMABLE, ATTRIBUTE, EQUIPMENT, MISC, ACCESSORY, SUPPORT, MAGICAL, ARMOR, WEAPONS, ARTIFACT, CURSED, WEAPON_LINE }`
- Produces exports: `category: int`, `tier: int`, `price: int`, `recipe: Array[Item]`, `combine_gold: int`, `count: int = 1`, `str_bonus`, `dex_bonus`, `con_bonus`, `int_bonus`, `wis_bonus`, `accuracy_bonus`, `crit_range`, `hp_regen`, `armor_regen`, `barrier_regen` (all int)
- Produces: `Item.stack_limit() -> int`, `Item.total_price() -> int`, `Item.stat_bonuses() -> Array[int]` (Ability.Stat order)
- Removes: `handedness`, `Handedness`, `HAND_NAMES`, `is_two_handed()`, `grid_size`, `bag_size()`, `armor_type`, `req_*`, `requirements()`, `requirement_summary()`
- Keeps: `off_hand_kind`, `ability`, all existing number fields, `board_effect`

Skill: `godot-prompter:inventory-system`.

- [ ] **Step 1: Commit the approved spec and this plan**

```bash
git add README.md docs/
git commit -m "Design itemization and plan its build"
```

- [ ] **Step 2: Write the failing test in `itemization_test.gd`, with `_test_item_model()`**

```gdscript
var shield: Item = load("res://data/items/tower_shield.tres")
_check("shield is a main item", shield.item_type == Item.ItemType.MAIN)
_check("shield keeps its kind", shield.off_hand_kind == &"shield")
_check("armor is a main item", (load("res://data/items/iron_helm.tres") as Item).item_type == Item.ItemType.MAIN)
_check("a greataxe is still a weapon", (load("res://data/items/greataxe.tres") as Item).is_weapon())
_check("consumables stack to 3", (load("res://data/items/health_potion.tres") as Item).stack_limit() == 3)
_check("gear doesn't stack", shield.stack_limit() == 1)
var built := Item.new(); built.combine_gold = 18
var part := Item.new(); part.price = 30
built.recipe = [part, part]
_check("recipe price adds up", built.total_price() == 78)
_check("every item has a price", _all_items().all(func(i: Item) -> bool: return i.total_price() > 0 or i.item_type == Item.ItemType.KEY))
```

- [ ] **Step 3: Run it and see it fail**, on missing `stack_limit`.

- [ ] **Step 4: Change `item.gd`, then write and run `tools/convert_items_v2.py`.** The tool, for each `.tres`: maps `item_type` 1 to 6 to 1. Sets an off-hand item (`handedness = 2`) to `item_type = 1`. Strips `handedness`, `grid_size`, `armor_type` and `req_*`. Sets `price` from the old `SLOT_BASE_PRICE` by old type (`[30, 18, 25, 18, 10, 22, 22, 10, 0]`). Leaves `data/items/board/` alone except for the stripped fields.

- [ ] **Step 5: Run the test.** The test script's own checks pass. Other scripts may not compile until Task 2, which is why this task commits together with Task 2's first green run.

### Task 2: Equipment slots

**Files:**
- Modify: `scripts/inventory/equipment.gd`, `scripts/tests/itemization_test.gd`

**Interfaces:**
- Consumes: Task 1's `Item`.
- Produces: `Equipment.Slot { NONE = -1, PRIMARY, SECONDARY, MAIN_1, MAIN_2, MAIN_3, MAIN_4, MAIN_5, MAIN_6, BACK_1, BACK_2, BACK_3 }`; consts `WEAPON_SLOTS`, `MAIN_SLOTS`, `BACK_SLOTS`, `ACTIVE_SLOTS` (Primary and Main), `ALL_SLOTS`
- Produces: `try_equip(item, target_slot := Slot.NONE) -> Result`, `move(from_slot, to_slot) -> Result`, `swap_weapons() -> void`, `unequip(slot) -> Item`, `preview(item, target_slot) -> Result`, `first_free_for(item) -> int`, `equip_error(item) -> String`, `can_equip(item, slot) -> bool`, `carried() -> Array[Item]`
- Produces: `total_defense(property)` sums `ACTIVE_SLOTS` only, `granted_abilities()` returns the Primary's attack only, `item_actives() -> Array[Ability]` returns `MAIN_SLOTS` abilities, `total_stat_bonus(stat: int) -> int` capped at `MAX_ITEM_STAT = 3`, `total_ac_bonus() -> int` capped at `MAX_ITEM_AC = 2`
- Removes: lock states, `is_locked`, `pick_ring_slot`, `pick_consumable_slot`, `fixed_slot_for`, `mods`, `requirement_error`, `armor_limit`, `try_equip_weapon`

Rules: a weapon fits Primary, Secondary or Backpack. A non-weapon fits Main or Backpack. A consumable dropped on the same consumable merges up to `stack_limit()`, and the rest is returned in `displaced`. Class weapon family limits apply to Primary and Secondary and not to the backpack. `off_hand_kind` limits apply to Main and not to the backpack.

- [ ] **Step 1: Write the failing `_test_slots()`**

```gdscript
var eq := Equipment.new()
var axe: Item = load("res://data/items/greataxe.tres")
var shield: Item = load("res://data/items/tower_shield.tres")
_check("two-hander goes to primary", eq.try_equip(axe).slot == Equipment.Slot.PRIMARY)
_check("shield goes to main with a two-hander", eq.try_equip(shield).slot == Equipment.Slot.MAIN_1)
_check("a weapon can't take a main slot", not eq.can_equip(axe, Equipment.Slot.MAIN_2))
_check("shield counts in main", eq.total_defense(&"physical_armor") == shield.physical_armor)
eq.move(Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1)
_check("backpack counts for nothing", eq.total_defense(&"physical_armor") == 0.0)
var sword: Item = load("res://data/items/longsword.tres")
eq.try_equip(sword, Equipment.Slot.SECONDARY)
_check("secondary grants no attack", eq.granted_abilities() == [axe.ability])
eq.swap_weapons()
_check("swap makes it active", eq.get_item(Equipment.Slot.PRIMARY) == sword)
var a := _potion(2); var b := _potion(2)
eq.try_equip(a, Equipment.Slot.MAIN_2)
var r := eq.try_equip(b, Equipment.Slot.MAIN_2)
_check("stacks merge to 3", a.count == 3 and r.displaced.size() == 1 and r.displaced[0].count == 1)
var cap := Equipment.new()
for i in 4:
	cap.try_equip(_stat_item(Ability.Stat.STR, 1))
_check("item stats cap at 3", cap.total_stat_bonus(Ability.Stat.STR) == 3)
```

- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Rewrite `equipment.gd` to these interfaces.** Keep the rule that displaced items are handed back to the caller.
- [ ] **Step 4: Run it. Expected `FAILS 0` for the script's own checks.**
- [ ] **Step 5: Commit.** `git add scripts/inventory data/items tools/convert_items_v2.py scripts/tests/itemization_test.gd`

### Task 3: Unit stats, class baselines, battle swaps

**Files:**
- Modify: `scripts/battle/unit.gd`, `scripts/battle/battle.gd`, `scripts/battle/combat_tuning.gd`, `scripts/battle/rules.gd`, `scripts/progression/classes.gd`, `scripts/progression/party_unit.gd`, `scripts/progression/progression.gd`, `data/run/class_table.gd`, `scripts/tests/class_weapon_test.gd`

**Interfaces:**
- Consumes: Task 2's `Equipment`.
- Produces: `ClassTable.POOL_BASELINE := {NONE: [2, 4], MAIL: [8, 3], PLATE: [14, 2]}`, value order `[armor, barrier]`
- Produces: `Tuning.AP_SWAP_COST := 1.0`, `Tuning.AP_ITEM_MOVE_COST := 1.0`
- Produces: `Battle.swap_weapons(unit: Unit) -> bool`, `Battle.move_item(unit: Unit, from_slot: int, to_slot: int) -> bool`, `Unit.start_full_cooldown(a: Ability) -> void`
- Produces: `Unit.mods` includes `equipment.total_stat_bonus` for each stat. `Unit.ac` includes `total_ac_bonus`. `start_turn` applies `hp_regen`, `armor_regen`, `barrier_regen` up to maximums, summed over `ACTIVE_SLOTS`. `accuracy_bonus` feeds `Rules.hit_chance`, and `crit_range` feeds the crit check in `Rules`.

Skill: `godot-prompter:ability-system`. Both battle functions refuse when the unit can't afford the cost, cancel any targeting, and start the moved item's active on full cooldown when moving into Main.

- [ ] **Step 1: Write the failing `_test_battle_slots()`** (Review Focus 2 and 3)

```gdscript
var u := _test_unit(&"fighter")      # no run, no save
_check("Mail baseline", u.max_physical_armor == 8 and u.max_magic_barrier == 3)
u.ap = 0.0
_check("no AP, no swap", not battle.swap_weapons(u))
_check("refused swap changes nothing", u.equipment.get_item(Equipment.Slot.PRIMARY) == sword)
u.ap = 4.0
_check("swap costs 1 AP", battle.swap_weapons(u) and is_equal_approx(u.ap, 3.0))
_check("empty primary after swap is allowed", u.equipment.get_item(Equipment.Slot.PRIMARY) == null)
u.equipment.try_equip(plates_8, Equipment.Slot.MAIN_1)
u.physical_armor = u.max_physical_armor
battle.move_item(u, Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1)
_check("ceiling drops and clamps", u.physical_armor == 8)
battle.move_item(u, Equipment.Slot.BACK_1, Equipment.Slot.MAIN_1)
_check("moving back never refills", u.physical_armor == 8)
_check("stat item feeds mods", _mod_with(u, str_item, Ability.Stat.STR) == base_str + 1)
_check("moved active starts on cooldown", u.cooldown_left(active) == active.cooldown_turns)
```

- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement to the interfaces.** Classes add the baseline to `max_physical_armor` and `max_magic_barrier` underneath gear, the same way `set_class_move` sits under gear. Remove `armor_limit` and stat checks from `Classes.apply_limits` and `usable_by`.
- [ ] **Step 4: Update `class_weapon_test.gd` for the new slots and remove its armor limit, stat requirement and Off Hand lock checks. Run `itemization_test` and `class_weapon_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 4: Stash and key pouch

**Files:**
- Modify: `scripts/inventory/inventory.gd`, `scripts/run/run_state.gd`, `scripts/board/turn_director.gd`, `scripts/board/board_ai.gd`, `scripts/board/checks.gd`, `scripts/progression/crystals.gd`, `scripts/explore/explore_content.gd`, `scripts/run/end_screen.gd`, `scripts/run/reward_screen.gd`

**Interfaces:**
- Produces: `Inventory.SIZE := 12`, `add(item) -> Item` (the item, or null when full; KEY items always go to the pouch and always succeed; consumables merge first), `remove(item) -> void`, `items() -> Array[Item]`, `keys() -> Array[Item]`, `has_key(id: StringName) -> bool`, `is_full() -> bool`, `signal changed`
- Removes: `Placement`, `placements()`, `place`, `move`, `find_space`, `can_fit_all`, `COLS`, `ROWS`, `NO_SPACE`
- Produces: `RunState.give(unit_or_null, item) -> bool`: the unit's first free slot, else the stash, false when both are full.

Callers that used `bag.add(x) != null` stay as they are. Callers that used `placements()` move to `items()` and `keys()`.

- [ ] **Step 1: Write the failing `_test_stash()`** (Review Focus 4)

```gdscript
var s := Inventory.new()
for i in 12:
	_check_add(s, _gear())
_check("13th refused", s.add(_gear()) == null and s.items().size() == 12)
_check("keys ignore a full stash", s.add(_key(&"iron_key_r1")) != null and s.has_key(&"iron_key_r1"))
_check("keys take no stash slot", s.items().size() == 12)
var entry := {"name": "Aldric", "cell": Vector2i.ZERO, "items": [_gear()]}
_check("a full stash leaves the crystal holding it", not Crystals.collect(board, 0, entry, s) and entry["items"].size() == 1)
```

- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Rewrite `inventory.gd` and update its callers.**
- [ ] **Step 4: Run `itemization_test` and `death_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 5: Remove rolls

**Files:**
- Modify: `scripts/run/loot.gd`, `scripts/run/shop_logic.gd`, `scripts/run/shop_screen.gd`, `scripts/run/run_tuning.gd`, `scripts/run/reward_screen.gd`, `data/run/board_events.gd`, `scripts/tests/reward_test.gd`, `scripts/tests/m3_test.gd`, `scripts/tests/build_choice_test.gd`

**Interfaces:**
- Produces: `Loot.roll_item(rng, layer, bonus := 0) -> Item` returns a plain `duplicate()` of a base item. Same signature, so `turn_director.gd` is unchanged. `Loot.offer` stays and uses it. `ShopLogic.price_of(item) -> int` returns `item.total_price()`.
- Removes: `Rarity`, `RARITY_NAMES`, `ODDS_*`, `DEFENSE_BONUS`, `DAMAGE_BONUS`, `AFFIX*`, `ARMOR_TYPES`, `JEWEL_TYPES`, `UNIQUES`, `UNIQUE_CHANCE`, `roll_rarity`, `_roll_from`, `_roll_affixes`, `rarity_bonus_for`, `SLOT_BASE_PRICE`, `RARITY_PRICE_MULT`

- [ ] **Step 1: Write the failing `_test_no_rolls()`**: two `roll_item` calls with the same base give equal numbers and the base's name, `has_meta("rarity")` is false, and the shop price of `iron_helm` equals its `price`.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Cut the code above and update `reward_test`, `m3_test`, `build_choice_test`.** Remove their rarity and affix checks. Keep the 1-of-3 and usable-card checks.
- [ ] **Step 4: Run `itemization_test`, `reward_test`, `build_choice_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 6: Save version 2 and migration

**Files:**
- Create: `scripts/explore/save_migration.gd`, `scripts/tests/save_migration_test.gd`
- Modify: `scripts/explore/run_save.gd`, `scripts/progression/classes.gd`

**Interfaces:**
- Produces: `RunSave.VERSION := 2`
- Produces: `SaveMigration.backup_once(from_dir: String, to_dir: String) -> Error` (does nothing if `to_dir` exists); `SaveMigration.migrate_v1(data: Dictionary, loader: Callable) -> Dictionary` (pure: returns version 2 data with `gold` raised and refunded items gone; `loader` is `path -> Item`); `SaveMigration.match_weapon(item: Item) -> Item` (the `res://` base weapon, or null); `SaveMigration.refund(item: Item) -> int`
- Consts in `save_migration.gd`, copied from today's code so they survive its removal: `OLD_SLOT_PRICE := [30, 18, 25, 18, 10, 22, 22, 10, 0]`, `OLD_RARITY_MULT := [1.0, 1.5, 2.2, 4.0]`, and old slot ints `OLD_MAIN_HAND := 4`, `OLD_OFF_HAND := 5`

`match_weapon`: a `res://data/items/` path that still exists matches directly. A rolled `user://` weapon matches the base whose `display_name` appears inside its rolled name, longest name first, with the same `weapon_type`. Otherwise null.

Order for each party member and rival member: matched Main Hand to Primary, matched Off Hand to Secondary, other matched weapons to Backpack, then to the stash. Worn and bag non-weapons refund. Bag KEY items go to the pouch list. Crystal and cache items follow the same refund rule: matched weapons stay in the crystal, other items become crystal gold when the entry has gold, else party gold. Migration runs in memory on load, and the file is rewritten only by the next normal save.

- [ ] **Step 1: Write failing tests in `save_migration_test.gd`** against a fixture dictionary, with no file in `user://` (Review Focus 1):

```gdscript
var v2 := SaveMigration.migrate_v1(fixture_v1(), _fake_loader)
_check("version", v2["version"] == 2)
_check("plain weapon stays primary", _slot(v2, 0, Equipment.Slot.PRIMARY) == "res://data/items/longsword.tres")
_check("rolled weapon matches its base", SaveMigration.match_weapon(_rolled("Swift Longsword of Haste", SWORD)).resource_path.ends_with("longsword.tres"))
_check("a unique with no base refunds", SaveMigration.match_weapon(_rolled("Kingsbane", AXE)) == null)
_check("rare helm refund", SaveMigration.refund(_old(1, 2)) == 40)  # 18 x 2.2 rounded
_check("gold rises by every refund", v2["gold"] == fixture_v1()["gold"] + expected_refund)
_check("keys move to pouch", v2["keys"].size() == 1)
_check("crystal keeps matched weapon", v2["board"]["crystals"]["0"][0]["items"].size() == 1)
_check("rival member is migrated", _rival_primary(v2) != "")
var tmp := "user://_mig_test/"
_check("backup never overwrites", _backup_twice_keeps_first(tmp))
```

The backup check uses its own folder and removes it afterwards.

- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement `save_migration.gd`, and change `RunSave`.** `load_run` accepts versions 1 and 2. On 1 it calls `backup_once("user://save", "user://save_v1_backup")`, also copying `run_save.dat`, then `migrate_v1`. It saves slots by the new ints, and `pouch` next to `bag`.
- [ ] **Step 4: Run `save_migration_test`. Expected `FAILS 0`.** Then copy the owner's user folder, set `APPDATA` to the copy, load the save through `scenes/run/title.tscn`, and confirm it continues. Checksum the real `run_save.dat` before and after: it must not change.
- [ ] **Step 5: Commit.**

### Task 7: Equipment window, hotbar, unit view

**Files:**
- Modify: `ui/inventory/equipment_window.gd`, `ui/inventory/equipment_window.tscn`, `ui/inventory/equipment_slot.gd`, `ui/inventory/item_button.gd`, `ui/inventory/item_text.gd`, `ui/hud/hotbar.gd`, `ui/hud/hotbar_slot.gd`, `ui/hud/unit_view.gd`, `scripts/battle/battle_view.gd`, `scripts/world/map_top_bar.gd`, `scripts/explore/explore_view.gd`, `scripts/tools/combat_preview.gd`
- Delete: `ui/inventory/paper_doll.gd`, `ui/inventory/paper_doll.tscn`, `ui/inventory/bag_grid.gd`
- Create: `scripts/tests/itemization_ui_test.gd`, `.tscn`
- Modify docs: `docs/ui/hotbar.md`, `docs/features.md`, `docs/combat/combat_stats.md`, `docs/combat/defense_system.md`

**Interfaces:**
- Consumes: Tasks 2, 3, 4.
- Produces: `UnitView.hotbar()` data keys `weapons` (2 cells), `items` (6 cells), `backpack` (3 cells), replacing `hands`, `armor`, `jewelry`. Each cell is as today, `slot`, `has_item`, `short`, `icon`, `tip`, with `locked` removed.
- Produces: `EquipmentWindow.open(unit, stash, editable: bool, stash_open: bool = false)`.

Layout, from the spec: two weapon cells, a 3 by 2 main grid, one row of 3 dim backpack cells. The window also shows the stash list when `stash_open`. In battle, drags between slots go through `Battle.swap_weapons` and `Battle.move_item`, the stash is hidden, and moves between units are refused. Exploring passes `stash_open = false`, and moves between units are free. Clicking a swap button or a backpack cell follows motion rule 1 (answer inside 100 ms).

Skills: `godot-prompter:godot-ui`, `godot-prompter:hud-system`.

- [ ] **Step 1: Write the failing `itemization_ui_test`**: the window opens headless on a test unit with no save; it finds 2 weapon slots, 6 main slots, 3 backpack slots and no `PaperDoll`; hotbar data has `items.size() == 6` and `backpack.size() == 3`; in battle mode a drag from main to backpack costs 1 AP; with `stash_open = false` the stash list is hidden.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Build the window and hotbar, then delete the old scripts.** Grep for `PaperDoll` and `BagGrid` and expect no hits.
- [ ] **Step 4: Run `itemization_ui_test`, `roll_hint_test.tscn`, `ability_card_test`, `combat_feel_test`. Expected all pass.** Open `combat_preview.tscn` and confirm a battle starts with no script errors in the debug output.
- [ ] **Step 5: Update the stage's docs: features "Equipment" row, hotbar page, stat and defense pages. Remove the "planned" notes those stages cover.**
- [ ] **Step 6: Commit.**

### Task 8: Rival power and remaining callers

**Files:**
- Modify: `scripts/rival/power.gd`, `scripts/board/board_ai.gd`, `scripts/tests/rival_unit_test.gd`, `scripts/tests/enemy_ai_test.gd`, `scripts/tests/surface_test.gd`, `scripts/tests/death_test.gd`, `scripts/tests/found_test.gd`, `scripts/tests/weapon_form_test.gd`, `scripts/tests/honest_rules_test.gd`, `scripts/tests/reaction_test.gd`, `scripts/skills/skill_catalog.gd`

**Interfaces:**
- Produces: `Power.defense(m)` adds the class baseline and sums `ACTIVE_SLOTS`. `Power._abilities(m)` reads `Slot.PRIMARY`.

- [ ] **Step 1: Add `_test_rival_power()`**: a Fighter with a helm in the backpack has the same `Power.defense` as one without it, and a helm in Main raises it by the helm's armor. See it fail.
- [ ] **Step 2: Fix `power.gd` and every remaining compile error.** `grep -rnE "MAIN_HAND|OFF_HAND|Slot\.(HEAD|TORSO|LEGS|BRACE|RING|AMULET|CONSUMABLE)|placements\(\)|handedness|req_str" scripts ui data` must list only `save_migration.gd`.
- [ ] **Step 3: Run the tests named in Files. Expected all pass.** Then run `combat_preview.tscn` once. This closes Stage 1.
- [ ] **Step 4: Commit.**

---

# Stage 2: Item effects

### Task 9: Actives and consumables

**Files:**
- Modify: `scripts/battle/ability.gd`, `scripts/battle/battle.gd`, `scripts/battle/unit.gd`, `scripts/battle/ai_brain.gd`, `ui/hud/unit_view.gd`, `ui/shared/ability_text.gd`, `ui/inventory/item_text.gd`
- Create: `scripts/battle/item_effects.gd`

**Interfaces:**
- Produces on `Ability`: `item_effect: StringName`, `effect_amount: int`, `effect_radius: int`, `surface: StringName`, `uses_per_battle: int = 0`, `earns_energy: bool = true` (false on all item actives)
- Produces: `ItemEffects.run_active(battle, user: Unit, ability: Ability, cell: Vector2i) -> bool`. `Battle.use_ability` dispatches here when `ability.item_effect != &""`.
- `item_effect` ids: `&"heal"`, `&"restore_armor"`, `&"restore_barrier"`, `&"gain_pip"`, `&"cleanse"`, `&"place_surface"`, `&"push"`, `&"silence_save"`, `&"still"`, `&"reflect"`, `&"haste_walk"`, `&"rally_ap"`, `&"obscure"`, `&"spend_charges"`, `&"rescue"`, `&"lifesteal_up"`
- Uses: `_heal` for healing, `_push` for pushes, `Battlefield.apply` for surfaces, `Unit.statuses` for statuses, `_use_rescue` logic without the flask.
- Produces: consumables decrement `count` and leave the slot at 0. Consumables and actives can't be used from Backpack (`Equipment.item_actives` already excludes it).
- Produces: `AiBrain` scores item actives through `action_value` and `_support_value`.

Skill: `godot-prompter:ability-system`. Hotbar item cells become clickable: an active aims like an ability and shows its cooldown like a skill slot.

- [ ] **Step 1: Write failing `_test_actives()`**: Draught heals 10 and takes 1 AP, count drops from 2 to 1, and the slot empties at 0; a Draught in the backpack isn't offered; an active goes on its cooldown and earns no pip; a `surface = oil` active places oil on radius 1; a once-per-battle active refuses a second use; `still` blocks stack gain and bad statuses until the next own turn; `reflect` returns 30% of a melee hit; `haste_walk` doubles `tiles_per_ap` this turn; `rally_ap` gives +1 AP at next `start_turn` up to the max; `rescue` raises a Down ally at 25% with flask untouched.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `itemization_test`, `enemy_ai_test`, `energy_economy_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 10: Passives, auras, charges, on-hit

**Files:**
- Create: `scripts/inventory/item_passive.gd`
- Modify: `scripts/inventory/item.gd`, `scripts/battle/item_effects.gd`, `scripts/battle/battle.gd`, `scripts/battle/unit.gd`, `scripts/battle/rules.gd`, `ui/inventory/item_text.gd`

**Interfaces:**
- Produces: `ItemPassive extends Resource` with `id: StringName`, `radius: int`, `amount: float`, `every: int`, `max_charges: int`. `Item.passives: Array[ItemPassive]`.
- Passive ids: `aura_hp_regen`, `aura_magic_resist`, `aura_physical_resist`, `aura_enemy_slow`, `first_hit_less`, `first_hit_no_shred`, `shred_first_hit`, `shred_each_bolt`, `resist_down_on_hit`, `slow_every_n`, `lifesteal`, `ignore_obscured`, `tier_discount`, `no_opportunity`, `advantage_damage`, `free_opportunity`, `push_extra`, `bump_damage`, `range_bonus`, `spell_leaves_surface`, `charge_on_enemy_skill`
- Produces: `ItemEffects.passive(unit: Unit, id: StringName) -> ItemPassive` (one found in `ACTIVE_SLOTS`, strongest `amount`, so copies don't stack); `ItemEffects.aura_amount(battle, unit: Unit, id: StringName) -> float` (strongest in range from a living, not Down, carrier on the right side); `ItemEffects.on_landed_hit(battle, attacker, victim, ability, dealt_to_core: int)`; `ItemEffects.on_battle_start(unit)` resets charges and hit counters; `ItemEffects.forecast_lines(attacker, target, ability) -> Array[String]`, added to `Rules.explain`.
- Charges and hit counts live on the `Unit`, in `item_state: Dictionary`, not on the shared `Item`.

Hooks: `Battle._apply_damage` (first-hit, lifesteal, on-hit), `Unit.start_turn` (aura regen, reset per-round flags), `Unit.tiles_per_ap` (aura slow), `Battle._can_opportunity_attack` (no_opportunity), `Battle._push` (push, bump), spell tier cost (tier_discount), `Rules.get_roll_mode` (ignore_obscured).

- [ ] **Step 1: Write failing `_test_passives()`** (Review Focus 5)

```gdscript
var h := _ally_with_aura(&"aura_hp_regen", 2, 1.0)
_check("aura reaches 2 tiles", ItemEffects.aura_amount(b, near, &"aura_hp_regen") == 1.0)
_check("aura stops at 3", ItemEffects.aura_amount(b, far, &"aura_hp_regen") == 0.0)
_check("copies don't stack", ItemEffects.aura_amount(b, near_two_carriers, &"aura_hp_regen") == 1.0)
h.equipment.move(aura_slot, Equipment.Slot.BACK_1)
_check("backpacked aura stops", ItemEffects.aura_amount(b, near, &"aura_hp_regen") == 0.0)
_go_down(h2)
_check("a Down carrier's aura stops", ItemEffects.aura_amount(b, near2, &"aura_hp_regen") == 0.0)
_check("every third hit slows", _three_hits_slow_on_third())
_check("a miss doesn't count", _miss_keeps_counter())
_check("lifesteal heals 20% of core damage", _lifesteal_heal(10, 0.2) == 2)
_check("charges cap and spend", _tally(8, 6) == 6 and _tally_spent() == 0)
_check("charges reset each battle", _tally_after_restart() == 0)
_check("first hit deals 3 less, then normal", _first_hit_less() == [5, 8])
_check("forecast names the third hit", _forecast_text_has("third"))
```

- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `itemization_test`, `honest_rules_test`, `weapon_form_test`, `surface_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 11: Stage 2 docs and AI aura care

**Files:**
- Modify: `scripts/battle/ai_brain.gd`, `docs/features.md`, `docs/combat/combat_stats.md`, `docs/combat/action_points.md`

- [ ] **Step 1: Add `_test_ai_items()`**: an enemy with a low-HP ally in range and a heal active chooses the active over a weak attack; an enemy holding `still` with 4 Armor Shred stacks uses it.
- [ ] **Step 2: Run it and see it fail, then add scores through `_support_value`.**
- [ ] **Step 3: Run `itemization_test`, `enemy_ai_test`. Expected `FAILS 0`.**
- [ ] **Step 4: Write item actives, swap and backpack costs into `action_points.md`, and passives into `combat_stats.md` and `features.md`.**
- [ ] **Step 5: Commit.**

---

# Stage 3: Recipes and shops

### Task 12: Recipes logic

**Files:**
- Create: `scripts/inventory/recipes.gd`, `scripts/inventory/catalog.gd`

**Interfaces:**
- Produces: `Catalog.all() -> Array[Item]`, `Catalog.by_category(cat: int) -> Array[Item]`, `Catalog.builds_into(item: Item) -> Array[Item]`, `Catalog.upgrades() -> Array[Item]`. Items are matched by `resource_path` of their base.
- Produces: `Recipes.missing(target: Item, unit, stash) -> Array[Item]`, `Recipes.can_combine(target, unit, stash, gold: int) -> bool`, `Recipes.combine(target, unit, stash, gold: int) -> int` (gold left, unchanged when refused), `Recipes.buy_missing_cost(target, unit, stash) -> int`, `Recipes.buy_and_combine(target, unit, stash, gold: int) -> int`
- Items carry a `base_path` meta set at `duplicate` time by a new helper `Item.instance() -> Item`, so a duplicate still matches its recipe part. All code that duplicates catalog items uses it.

`combine` takes parts from the unit's slots first, then the stash. Parts in Primary or Secondary aren't taken for a main-slot item unless the target is a weapon line. The result goes to the slot of the first part taken, or the stash.

- [ ] **Step 1: Write failing `_test_recipes()`** (Review Focus 4)

```gdscript
_check("needs its parts", not Recipes.can_combine(bracer, u, s, 999))
_give(u, gauntlet); s.add(token)
_check("parts may come from the stash", Recipes.can_combine(bracer, u, s, 18))
_check("needs the gold", not Recipes.can_combine(bracer, u, s, 17))
var left := Recipes.combine(bracer, u, s, 50)
_check("pays only the combine", left == 32 and _has(u, bracer))
_check("parts are gone", not _has(u, gauntlet) and s.items().is_empty())
_fill_all_slots_and_stash(u2, s2, [gauntlet2, token2])
_check("combining works when everything is full", Recipes.combine(bracer, u2, s2, 18) == 0)
_check("nested tree cost", Recipes.buy_missing_cost(gravewarden, empty_u, empty_s) == 400)
_check("a refused buy spends nothing", Recipes.buy_and_combine(gravewarden, empty_u, empty_s, 399) == 399)
```

- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.** `buy_missing_cost` walks the recipe tree, using owned parts at every depth.
- [ ] **Step 4: Run it. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 13: Shop catalog and campfire combining

**Files:**
- Modify: `scripts/run/shop_logic.gd`, `scripts/run/shop_screen.gd`, `scripts/run/campfire_screen.gd`, `scripts/run/run_tuning.gd`, `scripts/world/run_map.gd` (stock field), `ui/inventory/equipment_window.gd`
- Create: `ui/inventory/catalog_panel.gd`

**Interfaces:**
- Produces: `ShopLogic.stock(depth: int) -> Array[Item]` (all basics and consumables, all upgrades, artifacts when `depth >= RunTuning.ARTIFACT_MIN_DEPTH`, which is 6), `ShopLogic.buy(item, unit, stash, gold) -> int`, `ShopLogic.sell(item, unit, stash, gold) -> int`, `ShopLogic.sell_price(item) -> int` (50%, rounded down)
- Produces: `CatalogPanel` with `show(stock, unit, stash, gold, can_buy: bool)`, `signal bought(item)`, `signal combined(item)`, `signal sold(item)`. Categories as tabs. A selected item shows what it builds from and into.
- Removes: `MapNode.shop_stock` random roll. An old value in a save is ignored.
- Campfire and shop open the equipment window with `stash_open = true`. The campfire's panel has `can_buy = false`, and combining refuses missing parts.

Skills: `godot-prompter:godot-ui`, `godot-prompter:responsive-ui`.

- [ ] **Step 1: Write failing `_test_shop()`**: stock at depth 5 has no artifact and at depth 6 has `last_light`; basics are unlimited, bought twice; `sell_price` of a 60 item is 30, and of 15 is 7; a sale adds gold and removes the item; a campfire panel never offers Buy. In `itemization_ui_test`: the panel opens, shows 10 category tabs, and shows the tree for an artifact.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `itemization_test`, `itemization_ui_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 14: Reward cards and gold

**Files:**
- Modify: `scripts/run/loot.gd`, `scripts/run/reward_screen.gd`, `scripts/run/run_tuning.gd`, `scripts/board/turn_director.gd`, `scripts/explore/explore_content.gd`, `scripts/tests/reward_test.gd`

**Interfaces:**
- Produces: `Loot.offer(rng, node, party, count := 3)` draws basics or upgraded by `Loot.upgraded_chance(depth) -> float`, which is `lerp(0.15, 0.40, depth / BOSS_LAYER)`. Never artifacts. About 1 in 6 cursed. `USABLE_MIN` stays 2.
- Produces: `Loot.roll_item(rng, layer, bonus := 0)` for events: same pool, `bonus > 0` adds 0.2 to the upgraded chance.
- Sets: `START_GOLD := 80`, `BATTLE_GOLD_MIN := 50`, `BATTLE_GOLD_MAX := 75`, `GOLD_PER_LAYER := 12`
- Produces: `RunState.give(null, item)` at the reward screen. When false, the card stays open as today.

- [ ] **Step 1: Write failing checks in `reward_test`**: over 2,000 offers at depth 0, upgraded is 15% within 3 points, and at `BOSS_LAYER` it is 40% within 3; no artifact ever appears; cursed is 1 in 6 within 3; at least 2 usable cards; a full stash and slots leave the card open and the item kept.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `reward_test`, `build_choice_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 15: Rivals buy, Stage 3 docs

**Files:**
- Create: `data/rivals/build_lists.gd`
- Modify: `scripts/board/board_ai.gd`, `scripts/board/board_actor.gd`, `scripts/rival/power.gd`, `scripts/tests/rival_unit_test.gd`, `docs/features.md`

**Interfaces:**
- Produces: `BuildLists.FOR_CLASS: Dictionary` of class id to ordered `Array[String]` of item paths, ending in one artifact for the party's first member. `BoardAI.buy_next(actor) -> bool` buys the next affordable step at a shop through `Recipes.buy_and_combine`.

The build lists can only name items that exist, so Task 15 lists the current items and Task 16 rewrites the lists with the catalog.

- [ ] **Step 1: Write the failing check in `rival_unit_test`**: a rival at a shop with 200 gold buys the first list step, gold drops by its price, and `Power` rises; with 0 gold nothing changes.
- [ ] **Step 2: Run it and see it fail, then implement.**
- [ ] **Step 3: Run `rival_unit_test`, `rival_fairness_test`. Expected pass.**
- [ ] **Step 4: Rewrite the features "Loot and gear" section for Stage 3.**
- [ ] **Step 5: Commit.**

---

# Stage 4: Catalog and balance

### Task 16: Generate the catalog

**Files:**
- Create: `tools/make_items.py`, `data/items/*.tres` (new), `data/abilities/items/*.tres`, `scripts/tests/catalog_test.gd`
- Delete: old non-weapon, non-cursed items the catalog replaces, once nothing references them
- Modify: `data/rivals/build_lists.gd`, `data/abilities/*.tres` for new T2 and T3 weapons

The tool holds every row of the spec's Catalog section as data and writes `.tres` files. Rerunning it is safe. Consumables, Attributes, Equipment, Miscellaneous, Accessories, Support, Magical, Armor, Weapons, Artifacts, Cursed and Weapon lines use the spec's names, numbers, parts and prices verbatim.

- [ ] **Step 1: Write failing `catalog_test.gd`**

```gdscript
var want := {Item.Category.CONSUMABLE: 9, Item.Category.ATTRIBUTE: 6, Item.Category.EQUIPMENT: 11, Item.Category.MISC: 11,
		Item.Category.ACCESSORY: 8, Item.Category.SUPPORT: 6, Item.Category.MAGICAL: 8, Item.Category.ARMOR: 7,
		Item.Category.WEAPONS: 7, Item.Category.ARTIFACT: 6, Item.Category.CURSED: 6}
for c in want:
	_check("count %d" % c, Catalog.by_category(c).size() == want[c])
for row in PRICES:   # [path, total], every upgraded row from the spec
	_check(row[0], (load(row[0]) as Item).total_price() == row[1])
_check("12 weapon lines with a T3", _t3_count() == 12)
_check("T1 30, T2 90, T3 240", _weapon_prices_ok())
_check("no active costs Energy", _actives().all(func(a) -> bool: return a.energy_cost == 0 and not a.earns_energy))
_check("cooldowns 2 to 4", _actives().all(func(a) -> bool: return a.uses_per_battle > 0 or a.cooldown_turns in [2, 3, 4]))
_check("no recipe cycles", _no_cycles())
_check("no duplicate names", _names_unique())
_check("no two-slot types remain", Catalog.all().all(func(i) -> bool: return i.item_type in [0, 1, 7, 8]))
_check("all effect ids are known", _ids_known())
_check("all cards render", Catalog.all().all(func(i) -> bool: return not ItemText.tooltip(i).is_empty()))
```

- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Write and run the tool.** Grep for loads of deleted paths, and keep any item that `data/units/`, events or tests still name until Task 17.
- [ ] **Step 4: Run `catalog_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit.**

### Task 17: Kits, enemies, icons

**Files:**
- Modify: `data/units/*.tres`, `data/run/class_table.gd`, `tools/make_gbc_assets.py` or new `tools/make_item_icons.py`, `art/` icons folder, `scripts/tests/gear_sim.gd`, `scripts/tests/balance_sim.gd`

Starting kits are from the spec's table: Fighter Longsword, Iron Plates, Healing Draught x2. Scout Shortbow, Stout Boots, Oil Flask x2. Mage Quarterstaff, Field Primer, Spark Vial x1. Acolyte Mace, Warding Thread, Healing Draught x2. Plain enemies: 0 to 2 stat items. Elites and bosses: Orc Warlord and each castle elite get 1 to 2 actives.

- [ ] **Step 1: Write failing `_test_kits()` in `catalog_test`**: each table row matches its unit file, the secondary is empty, each plain enemy has at most 2 items and no active, and every elite and boss has 1 or 2 actives. Every catalog item has an icon.
- [ ] **Step 2: Run it and see it fail, then implement.** Icons are generated pixel art in `ui/theme/gbc_palette.gd` colors, per category.
- [ ] **Step 3: Rewrite `gear_sim` and `balance_sim` for the new slots and items. Don't run them yet.**
- [ ] **Step 4: Run `catalog_test`, then `combat_preview.tscn` once. Expected pass and no script errors.**
- [ ] **Step 5: Commit.**

### Task 18: Balance pass and final docs

**Files:**
- Modify: item data through `tools/make_items.py`, `scripts/run/run_tuning.gd`, `docs/inventory/itemization.md`, `docs/features.md`, `docs/direction/roadmap.md`, `README.md`

- [ ] **Step 1: Run `balance_sim` and `gear_sim` once. This is the one allowed sim run.** Record output in the task notes.

Targets: gold over a run is about 2,000. A castle party can hold 3 or 4 upgraded per unit and one artifact. No single category beats all others by the sim's measure. Note in `README.md`: `balance_sim` judges shape only.

- [ ] **Step 2: Change only numbers, through the tool and tuning files. Don't rerun without asking the owner.** Record each change and why in the spec's numbers.
- [ ] **Step 3: Set the spec's Status to built. List what remains for the owner's test in `roadmap.md` "Start here". Update README test table with `itemization_test`, `itemization_ui_test`, `save_migration_test`, `catalog_test`.**
- [ ] **Step 4: Run `itemization_test`, `catalog_test`, `save_migration_test`. Expected `FAILS 0`.**
- [ ] **Step 5: Commit, then hand to the owner for a playtest on a copied user folder.**
