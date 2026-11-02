# Phase 1: Honest Rules Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every number on screen does something, every skill can be reached, the boss is the hardest fight in the sim, and others can play a build.

**Architecture:** Small edits to existing rules and data, checked by one headless test script. A new headless balance sim drives the real `Battle`, `Rules` and `Unit` code and never touches `RunState` saving.

**Tech Stack:** Godot 4.7.2, GDScript, headless `SceneTree` test scripts in `scripts/tools/`, Python with Pillow for the sprite tool.

**Spec:** `docs/roadmap.md` (Phase 1), `docs/game_review_2026-11.md` (balance findings), `docs/decisions/2026-11-02-weapons-and-classes.md` (locked skills decision).

## Global Constraints

- **Never delete `user://run_save.dat`.** Don't run `EXPLORE_AUTOFIGHT` or the explore scene headless. No task here needs them.
- `godot` is not on PATH in PowerShell. Get the executable path from the Godot MCP server or ask the owner, and use it wherever these steps say `godot`.
- Tests follow the existing style: `extends SceneTree`, a `_check(label, ok)` helper, and a final `FAILS n` line, as in `scripts/tools/rival_unit_test.gd`.
- No renders or test sweeps beyond the commands listed here.
- End commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

- A unit whose memory slots are full gains more skills: the extras go to its library and none are lost. Pinned in Task 3.
- `battle_view` and `run_unit` both learn skills for the same unit: no skill appears twice. Pinned in Task 3.
- Disrupt at the `RESISTANCE_MIN` floor: the forecast matches the real damage. Pinned in Task 2.
- A boss biome with a short roster: the warlord still gets every escort. Pinned in Task 5.
- A very high AC can't push hit chance outside `HIT_CHANCE_MIN` and `HIT_CHANCE_MAX`, and AC below 10 gives no bonus to attackers. Pinned in Task 1.

---

### Task 1: Make AC matter

AC does nothing, because `Rules.hit_chance` ignores it. Owner decision: AC lowers hit chance by 3% per point above 10. Saves ignore it, so spells that use saves stay the answer to armored units.

**Files:**
- Create: `scripts/tools/honest_rules_test.gd`
- Modify: `scripts/battle/combat_tuning.gd:21-23`, `scripts/battle/rules.gd:50-53,113-114`, `ui/attack_forecast.gd:3,12,30`, `ui/equipment_window.gd:60`, `ui/stat_tooltip.gd:84-90`, `docs/combat_stats.md:44`

**Interfaces:**
- Produces: `Rules.hit_chance(attacker: Unit, target: Unit, ability: Ability) -> int`; `Tuning.AC_BASE := 10`; `Tuning.HIT_PENALTY_PER_AC := 3`.
- Produces: `honest_rules_test.gd` with `_check(label: String, ok: bool)`, extended by later tasks.

- [ ] **Step 1: Commit the approved design docs on their own**

```bash
git add docs/roadmap.md docs/decisions/2026-11-02-weapons-and-classes.md docs/superpowers/specs/2026-11-02-living-battlefield-design.md docs/superpowers/plans/2026-11-02-phase-1-honest-rules.md
git commit -m "Record weapon and class decisions, approve living battlefield design, plan Phase 1"
```

- [ ] **Step 2: Write the failing test `_test_ac()`**

```gdscript
var attacker := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
var target := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ONE)
var a := Ability.new()
a.accuracy = 80
var base := 80 + attacker.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX
target.ac = 10
_check("AC 10 has no effect", Rules.hit_chance(attacker, target, a) == base)
target.ac = 16
_check("AC 16 costs 18%", Rules.hit_chance(attacker, target, a) == base - 18)
target.ac = 5
_check("low AC gives no bonus", Rules.hit_chance(attacker, target, a) == base)
target.ac = 99
_check("hit chance floor holds", Rules.hit_chance(attacker, target, a) == Tuning.HIT_CHANCE_MIN)
target.ac = 16
_check("forecast matches rules", int(AttackForecast.build(attacker, target, a, Rules.Mode.NORMAL)["hit"]) == base - 18)
```

Read the forecast's key name from the dictionary `AttackForecast.build` returns, and adjust the last check if it differs.

- [ ] **Step 3: Run it to see it fail**

Run: `godot --headless -s res://scripts/tools/honest_rules_test.gd`
Expected: an error on the `Rules.hit_chance` argument count.

- [ ] **Step 4: Implement**

Hit chance = accuracy + DEX bonus − `maxi(target.ac - AC_BASE, 0) * HIT_PENALTY_PER_AC`, then the existing clamp. `resolve_attack` passes its target, renaming `_target` to `target`, and `attack_forecast.gd:30` passes `defender`. Leave `rival/power.gd:43` alone, because it estimates strength without a target. Rewrite the AC text in `equipment_window.gd:60` and `stat_tooltip.gd:88-89` to state the real rule, reading the numbers from `Tuning`. Fix the stale comments in `rules.gd:50` and `attack_forecast.gd:3,12`, and add AC to `docs/combat_stats.md`.

- [ ] **Step 5: Run the test and the parse check**

Run: `godot --headless -s res://scripts/tools/honest_rules_test.gd`
Expected: `FAILS 0`.
Run: `godot --headless -s res://scripts/tools/parse_check.gd`
Expected: no parse errors.

- [ ] **Step 6: Commit**

```bash
git add scripts ui docs/combat_stats.md
git commit -m "Make AC lower hit chance"
```

### Task 2: Turn resistance on

**Files:**
- Modify: `scripts/battle/combat_tuning.gd:95-97`, `scripts/battle/unit.gd:38-39`, `docs/defense_system.md:9`
- Test: `scripts/tools/honest_rules_test.gd`

**Interfaces:**
- Consumes: `Unit.take_damage(amount: int, type: int, attacker) -> Dictionary`, whose report has `after_resistance`.

- [ ] **Step 1: Write the failing test `_test_resistance()`**

```gdscript
var u := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
u.magic_resistance = -0.1
_check("Disrupt raises damage", int(u.take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 11)
var f := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
f.magic_resistance = Tuning.RESISTANCE_MIN
_check("floor is 1.5x", int(f.take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 15)
_check("zero resistance changes nothing", int(Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO).take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 10)
```

Add one assertion that the `ui/hud/unit_view.gd` forecast for a floor-resistance target gives the same post-resistance damage as `take_damage`. Use the forecast function around `unit_view.gd:249`.

- [ ] **Step 2: Run it to see it fail**

Run: `godot --headless -s res://scripts/tools/honest_rules_test.gd`
Expected: `FAIL Disrupt raises damage`.

- [ ] **Step 3: Set `APPLY_RESISTANCE_IN_TAKE_DAMAGE := true`**

Rewrite the comments in `combat_tuning.gd`, `unit.gd` and `docs/defense_system.md` so they no longer say resistance does nothing.

- [ ] **Step 4: Run the test**

Expected: `FAILS 0`.

- [ ] **Step 5: Commit**

```bash
git add scripts docs/defense_system.md
git commit -m "Turn resistance on so Disrupt has an effect"
```

### Task 3: Make every skill reachable in exploration fights

**Two faults here.** `DISCIPLINES` offers only 4 of 8 disciplines. Also, only `battle_view.gd:211-215` learns catalog skills, and exploration fights build units with `run_unit` without it, so level-up ranks don't reach skills there.

**Files:**
- Modify: `data/run/progression_tuning.gd:21-22`, `scripts/battle/battle_view.gd:303-320`, `docs/skills.md:46`
- Test: `scripts/tools/honest_rules_test.gd`

**Interfaces:**
- Produces: `BattleView.run_unit(member, cell)` returns a Unit that has learned every catalog skill it qualifies for.

- [ ] **Step 1: Write the failing test `_test_skills_reachable()`**

Build a member as `_member()` does in `rival_unit_test.gd`.

```gdscript
_check("8 disciplines", P.DISCIPLINES.size() == 8)
for id in Discipline.ids():
	_check("%s offered" % id, P.DISCIPLINES.has(id))
var m := _member("res://data/units/fighter.tres")
m.rank_bonus[&"rogue"] = 1
var u := BattleView.run_unit(m, Vector2i.ZERO)
var names := u.learned_skills().map(func(a): return a.display_name)
_check("rank reaches a skill", names.has("Backstab"))
_check("rank 2 stays locked", not names.has("Death Mark"))
var before := u.learned_skills().size()
for s in SkillCatalog.all():
	u.learn(s)
_check("no duplicates", u.learned_skills().size() == before)
m.rank_bonus[&"warrior"] = 5
m.rank_bonus[&"rogue"] = 5
m.rank_bonus[&"ranger"] = 5
var full := BattleView.run_unit(m, Vector2i.ZERO)
_check("full memory loses nothing", full.learned_skills().size() > full.memorized_skills().size())
```

- [ ] **Step 2: Run it to see it fail**

Expected: `FAIL 8 disciplines`.

- [ ] **Step 3: Implement**

`DISCIPLINES` lists all 8 in `Discipline.DEFS` order, and its comment no longer says "the project's". At the end of `run_unit`, learn every `SkillCatalog.all()` entry, as `battle_view.gd:214-215` does. The level-up card already switches to a numbered column when options pass `ROW_MAX`, so it needs no change. Update `docs/skills.md:46`.

- [ ] **Step 4: Run the test**

Expected: `FAILS 0`.

- [ ] **Step 5: Commit**

```bash
git add data/run/progression_tuning.gd scripts docs/skills.md
git commit -m "Open all disciplines and learn skills in exploration fights"
```

### Task 4: Balance sim

The review's simulation was not kept in the repo, so this rebuilds it.

**Files:**
- Create: `scripts/tools/balance_sim.gd`

**Interfaces:**
- Consumes: `EncounterBuilder.build`, `scaled_biome`, `scale_enemy`; `Progression.set_level`; `BattleView.run_unit`; `Battle.new(grid, units, rng)`.
- Produces: a printed table, one row per case: `case | level | win% | HP left% | avg unit turns`.

- [ ] **Step 1: Write `balance_sim.gd`**

- **Party:** Fighter, Ranger and Mage in starting gear, set with `Progression.set_level` to level 4 and level 7.
- **Cases, 30 fights each:** battle at depth 0, 3, 6 and 8; elite at depth 5; miniboss; boss. Use a `RunMap.MapNode` with `board_depth` and `type` set.
- **Map:** a flat grid, with sides on opposite edges.
- **Control:** leave `battle.tree` null, so `_pace` doesn't wait. Connect `turn_started` so player units also call `battle._run_ai(unit)`.
- **Fight limit:** stop at 150 unit turns and count that as a loss. This also keeps the synchronous turn chain within the call stack limit.
- **Saving:** never touch `RunSave`.

- [ ] **Step 2: Run the baseline and keep the table for Task 5**

Run: `godot --headless -s res://scripts/tools/balance_sim.gd`
Expected: all 14 rows print, and the boss wins more often than depth 6, matching the review's inverted curve. AC now causes more misses, so compare avg unit turns with the review's 20 to 55, and report any big rise to the owner. Read the shape only.

- [ ] **Step 3: Commit**

```bash
git add scripts/tools/balance_sim.gd
git commit -m "Add a headless balance sim on the real battle rules"
```

### Task 5: Fix the boss curve and cap enemy count

**Files:**
- Modify: `scripts/run/encounter_builder.gd:24-30,75,97-100`
- Test: `scripts/tools/honest_rules_test.gd`

**Interfaces:**
- Produces: `EncounterBuilder.MAX_EXTRA_ENEMIES: int`, and `BOSS_ESCORTS` as a tuned value.

- [ ] **Step 1: Write the failing test `_test_encounter_curve()`**

```gdscript
var deep := RunMap.MapNode.new()
deep.board_depth = 50
var enc := EncounterBuilder.build(deep, RandomNumberGenerator.new())
_check("extra enemies capped", enc["enemy_scale"]["extra_enemies"] == EncounterBuilder.MAX_EXTRA_ENEMIES)
var short := load("res://data/biomes/ridge.tres").duplicate()
short.enemy_roster = [load("res://data/units/goblin.tres")]
var boss := EncounterBuilder.scaled_biome(short, {"boss": true, "extra_enemies": 0, "roster": []})
_check("short roster still fills escorts", boss.enemy_roster.size() == 1 + EncounterBuilder.BOSS_ESCORTS)
_check("warlord leads", boss.enemy_roster[0].resource_path == EncounterBuilder.BOSS_UNIT)
```

- [ ] **Step 2: Run it to see it fail**

Expected: a parse or lookup failure on `MAX_EXTRA_ENEMIES`.

- [ ] **Step 3: Implement with starting values**

Add `const MAX_EXTRA_ENEMIES := 1`, because the review shows the wall arrives at 2 extras. Clamp `extra_enemies` to it. Set `BOSS_ESCORTS := 4`. In the boss branch of `scaled_biome`, lengthen the roster as the non-boss branch does.

- [ ] **Step 4: Run the test**

Expected: `FAILS 0`.

- [ ] **Step 5: Tune with the sim**

Run: `godot --headless -s res://scripts/tools/balance_sim.gd`
Pass when, at both levels, the boss win% is the lowest of all cases, and at level 7 the boss win% is above 0. If it fails, change only `BOSS_ESCORTS`, `MAX_EXTRA_ENEMIES` and `HP_PER_LAYER`, one at a time, for at most 5 runs. If it still fails, report the table to the owner instead of adding new mechanics.

- [ ] **Step 6: Record the final table in `docs/STATE.md` and commit**

```bash
git add scripts/run/encounter_builder.gd scripts/tools/honest_rules_test.gd docs/STATE.md
git commit -m "Cap enemy count and make the boss the hardest fight"
```

### Task 6: Warlord sprite

**Files:**
- Create: `tools/make_orc_red.py`, `art/units/Adv_Adv_demo_orc_red.png`
- Modify: `scripts/battle/unit_sprites.gd:19-31`
- Test: `scripts/tools/honest_rules_test.gd`

- [ ] **Step 1: Write the failing test `_test_warlord_sprite()`**

```gdscript
_check("warlord has a character", UnitSprites.has_character("orc_warlord"))
_check("warlord sheet loads", UnitSprites.sheet_for("orc_warlord") != null)
```

- [ ] **Step 2: Run it to see it fail**

Expected: `FAIL warlord has a character`.

- [ ] **Step 3: Generate the sheet**

Copy the structure of `tools/make_goblin_green.py`. Use the orc block at cell (6, 0), and shift its brown hue to dark red. Run it from the project root, then import the new PNG with `godot --headless --import`.

- [ ] **Step 4: Add the entry**

Add `const SHEET_ORC_RED` and `"orc_warlord": {"sheet": SHEET_ORC_RED, "block": Vector2i(0, 0)}`.

- [ ] **Step 5: Run the test**

Expected: `FAILS 0`. How the sprite looks is left to the owner's playtest.

- [ ] **Step 6: Commit**

```bash
git add tools/make_orc_red.py art/units scripts
git commit -m "Give the Orc Warlord its own sprite"
```

### Task 7: Export preset

**Files:**
- Create: `export_presets.cfg`

- [ ] **Step 1: Check that 4.7.2 export templates are installed**

Look in `%APPDATA%/Godot/export_templates/4.7.2.stable/`. If they're missing, stop and ask the owner: downloading them needs permission.

- [ ] **Step 2: Add a `Windows Desktop` preset**

Exclude `scripts/tools/*`, `tools/*` and `docs/*`. Set the output path outside the project, at `../tactics_builds/tactics_rpg.exe`, because this project has no `.gitignore`.

- [ ] **Step 3: Export**

Run: `godot --headless --export-release "Windows Desktop" ../tactics_builds/tactics_rpg.exe`
Expected: exit code 0 and the `.exe` exists. Report its size, since `art/explore/` alone is about 200 MB.

- [ ] **Step 4: Commit**

```bash
git add export_presets.cfg
git commit -m "Add a Windows export preset"
```

### Phase 1 playtest (owner)

The roadmap's test: every number on screen does something, and the boss is the hardest fight in the sim. The sim half is Task 5. The owner should also play one fight to check the new stat row, the Warlord sprite, and skills on the hotbar in exploration fights. Those need a real run, and the stopwatch run can double as this.
