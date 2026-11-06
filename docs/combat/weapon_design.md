# Weapon design and balance

How to add a weapon to an existing family, or a new weapon family, and how to check its balance. This file collects rules that are decided elsewhere. Where it disagrees with one of the files below, that file wins:

- `docs/decisions/combat/2026-11-03-weapon-identity.md`: the identity of each family (form, weakness, condition). It wins over `2026-11-02-weapons-and-classes.md`.
- `docs/decisions/combat/2026-11-03-ap-energy-economy.md`: AP costs.
- `docs/inventory/itemization.md`, "Weapon lines": tiers, prices and the T3 effects.
- `docs/combat/combat_stats.md`: scaling grades, stat effects, item effects and class limits.

The numbers in "Current weapons" were read from `data/abilities/` on 2026-11-06. The patterns drawn from them are observations, not owner rules. **Balance has not been rerun since the weapon identity changes.**

## The rules

### 1. A family is an identity, not a stat line

Each family has three parts (weapon identity decision):

| Part | What it is | Where it lives |
|---|---|---|
| Form | How the family's own attack hits: shape, push, minimum range, "can't fire after moving", slip | `Weapons.FORMS`, read through `Rules.form_of` |
| Weakness | The cost of the form: a 3 AP Axe, a 5% less accurate Mace, a Dagger's low damage, no point-blank shots | The form, the ability's `ap_cost` and `accuracy`, or the dice |
| Condition | A position that gives Advantage: 2 dice, keep the better, plus a damage step. A crit stays a natural 20 | `Rules.weapon_condition`, with the words in `Weapons.ADVANTAGE_WHEN` |

A good condition **changes where you stand**. Examples: alone with the target, beside an ally, at maximum range, behind the target, on higher ground. Don't use conditions about the target's HP or statuses. The 2026-11-02 table had those, and the 2026-11-03 decision replaced them.

Shapes hit everyone in them, allies too. Where allies stand becomes a decision, and enemies follow the same rule.

A form shapes the weapon's own attack only. A skill keeps its own aim, but it reads the wielded weapon's condition and matchup.

### 2. Matchup

A family may be strong against one armor type (Unarmored, Mail or Plate) for ×1.25 (`Weapons.STRONG`, `MATCHUP_MULT`). Spear and Staff have none. Today each armor type has two strong families:

| Armor | Strong families |
|---|---|
| Unarmored | Sword, Bow |
| Mail | Mace, Dagger |
| Plate | Axe, Crossbow |

A new family should keep this spread even, or have no matchup.

### 3. Tiers

From itemization "Weapon lines":

| Tier | Price | How it is made | Its attack |
|---|---|---|---|
| T1 | 30 | Bought or found | Hand-authored |
| T2 | 90 (T1 + 60) | From one T1 | Hand-authored. A staff's rod is the T1 attack +1 damage (`tools/make_items.py` `RODS`) |
| T3 | 240 (T2 + War Pick Head + 100) | From one T2 | The T2 one die step up and +1 damage, plus **one** effect (`tools/make_items.py` `T3`) |

- Every tier keeps its family's form and weakness.
- A die step is +2 sides (`derived_attack`). That is why odd dice exist: Kingsbane 1d14, The Widow's Edge 1d5.
- Today's T3 effects do one of two things, and these are examples of each. Some push the family's identity further (Gravel Maul pushes 2, Stormwatch Bow +1 range, staffs leave their school's ground). Others trade a cost for power (Kingsbane +5 damage, -1 max AP; The Widow's Edge +4 damage, -6 HP). A new T3 may do something else, as long as it keeps the family's form and weakness.
- Itemization prices T3 for the carry: the one unit a run builds around.

### 4. Who can use it

Only the class limits a weapon (`data/run/class_table.gd` `weapons`). Weapons have no stat requirements and no handedness. A weapon counts only in Primary. Secondary and the Backpack give nothing.

### 5. Scaling

Bonus damage = floor(stat mod × grade multiplier) + flat gear damage, once per hit, not doubled on a crit (`combat_stats.md`). The grade is the **wielded weapon's**:

| `scaling_grade` value | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Grade | E | D | C | B | A | S |
| Multiplier | 0.25 | 0.5 | 0.75 | 1.0 | 1.5 | 2.0 |

A staff casts its own school at grade B or better (`Weapons.OWN_SCHOOL_GRADE`).

`stat` picks the attacking stat: 0 STR, 1 DEX, 3 INT, 4 WIS. Physical weapons use STR or DEX. Staffs use INT (cinder, torrent, tempest) or WIS (verdant, tremor).

## Current weapons

Read from the code on 2026-11-07 (`scripts/battle/weapons.gd`, `data/run/class_table.gd`, `tools/make_items.py`). When this file and the code disagree, the code wins: fix this file.

### Families

| Family | Form (its own attack) | Weakness | Advantage when | Strong against | Classes |
|---|---|---|---|---|---|
| Sword | One tile, no tricks: the all-rounder | None beyond its plain form | No one else is next to the target | Unarmored | Fighter, Knight, Champion, Assassin, Battlemage, War Priest |
| Spear | Hits every tile of a straight line, allies too | Allies in the line are hit | You stand beside an ally | None | Fighter, Knight, Champion, Druid |
| Axe | Hits 3 tiles in an arc in front, allies too | Costs 3 AP | 2 or more enemies are next to you | Plate | Champion |
| Mace | Pushes the target back 1 tile. If it can't move, it takes 3 more | 5% less accurate than its peers | The target's back is against a wall, a rise or a unit | Mail | Knight, Acolyte, Druid, War Priest |
| Dagger | After attacking, walking away draws no opportunity attack | The smallest dice | You stand behind the target | Mail | Scout, Assassin, Marksman, Stormcaller |
| Bow | Arcs over units. Can't hit next to you | No point-blank shots | The target is at your maximum range | Unarmored | Scout, Assassin, Marksman |
| Crossbow | Straight line: the first unit in it is hit. Can't fire after moving, or next to you | Can't fire after moving | You shoot from higher ground | Plate | Marksman |
| Staff | A free basic spell of its school, range 4. Costs no Energy, and earns it | Grade C outside its own school | The target stands on the school's ground | None | Mage, Battlemage, Stormcaller, Acolyte, Druid, War Priest |

### Skills each family can use

A physical skill lists the weapon groups it needs (`required_weapons`). Magic skills need no weapon, so every family can cast them. The full skill table is in `docs/combat/skill_design.md`.

| Group | Families | Skills |
|---|---|---|
| MELEE | Sword, Spear, Axe, Mace | Leaping Strike, Shockwave Slam, Iron Rebuke, Anchor Smash, Counter Cut, Brace; personal: Shield Bash, Wide Cut, Hook Cut |
| BLADES | Dagger, Sword | Backstab, Skirmish Cut, Opening Slash; personal: Low Stab |
| LIGHT | Dagger, Bow, Crossbow | Death Mark, Sidearm Shot, Briar Trap, Oil Flask |
| SHOTS | Bow, Crossbow | Aimed Shot, Headshot, Snare Shot, Pin Shot, Thorn Volley; personal: Quick Shot, Snap Shot |

| Family | Groups |
|---|---|
| Sword | MELEE, BLADES |
| Spear, Axe, Mace | MELEE |
| Dagger | BLADES, LIGHT |
| Bow, Crossbow | LIGHT, SHOTS |
| Staff | None: magic only |

### T3 effects

| Weapon | From | Effect |
|---|---|---|
| Oathblade | Bastard Sword | A hit with Advantage deals +2 |
| Sentinel Pike | Halberd | The first opportunity attack each round costs no AP |
| Kingsbane | Greataxe | +5 damage, -1 max AP |
| Gravel Maul | War Hammer | Pushes 1 more tile; a bump deals 5 |
| The Widow's Edge | Stiletto | +4 damage, -6 HP |
| Stormwatch Bow | Longbow | +1 maximum range |
| Siegebreaker | Arbalest | Each landed physical hit adds 1 Armor Shred |
| Ashheart | Cinder Rod | The basic spell leaves fire on the target's tile |
| Deepwater | Tidal Rod | The basic spell leaves water on the target's tile |
| Stormglass | Swift Staff | +30% charge speed, -5 HP |
| Elderroot | Briar Rod | The basic spell leaves brambles on the target's tile |
| Mountain's Word | Quake Rod | The basic spell leaves rubble on the target's tile |

### Staffs by school

| School | T1 | T2 | T3 |
|---|---|---|---|
| Cinder | Ember Staff | Cinder Rod | Ashheart |
| Torrent | Quarterstaff | Tidal Rod | Deepwater |
| Tempest | Storm Staff | Swift Staff | Stormglass |
| Verdant | Thorn Staff | Briar Rod | Elderroot |
| Tremor | Stone Staff | Quake Rod | Mountain's Word |

### Numbers

Ability defaults when a `.tres` leaves a field out: `accuracy` 75, `range_tiles` 1, `ap_cost` 2 (`CombatTuning.AP_ATTACK_COST`), `stat` STR, physical damage.

| Family | Weapon | Tier | Dice + bonus | Accuracy | Range | Grade | Stat | AP |
|---|---|---|---|---|---|---|---|---|
| Sword | Shortsword | 1 | 1d6+2 | 80 | 1 | C | DEX | 2 |
| | Longsword | 1 | 1d8+1 | 75 | 1 | B | STR | 2 |
| | Rapier | 2 | 1d6+1 | 90 | 1 | C | DEX | 2 |
| | Bastard Sword | 2 | 1d10+1 | 65 | 1 | C | STR | 2 |
| | Oathblade | 3 | 1d12+2 | 65 | 1 | C | STR | 2 |
| Spear | Javelin Spear | 1 | 1d6+1 | 85 | 3 | C | STR | 2 |
| | Spear | 1 | 1d8+1 | 75 | 2 | C | STR | 2 |
| | Halberd | 2 | 1d10+1 | 65 | 2 | C | STR | 2 |
| | Sentinel Pike | 3 | 1d12+2 | 65 | 2 | C | STR | 2 |
| Axe | Hatchet | 1 | 1d8+1 | 75 | 1 | C | STR | 3 |
| | Greataxe | 2 | 1d12+2 | 65 | 1 | C | STR | 3 |
| | Kingsbane | 3 | 1d14+3 | 65 | 1 | C | STR | 3 |
| Mace | Cudgel | 1 | 1d6+1 | 80 | 1 | C | STR | 2 |
| | Mace | 1 | 1d8+2 | 70 | 1 | C | STR | 2 |
| | War Hammer | 2 | 1d10+2 | 60 | 1 | C | STR | 2 |
| | Gravel Maul | 3 | 1d12+3 | 60 | 1 | C | STR | 2 |
| Dagger | Dagger | 1 | 1d4+2 | 85 | 1 | B | DEX | 2 |
| | Stiletto | 2 | 1d3+0 | 95 | 1 | A | DEX | 2 |
| | The Widow's Edge | 3 | 1d5+1 | 95 | 1 | A | DEX | 2 |
| Bow | Hunting Bow | 1 | 1d6+1 | 85 | 5 | C | DEX | 2 |
| | Shortbow | 1 | 1d6+1 | 75 | 6 | B | DEX | 2 |
| | Longbow | 2 | 1d8+1 | 65 | 8 | B | DEX | 2 |
| | Stormwatch Bow | 3 | 1d10+2 | 65 | 8 | B | DEX | 2 |
| Crossbow | Hand Crossbow | 1 | 1d6+1 | 80 | 4 | C | DEX | 2 |
| | Crossbow | 1 | 1d10+1 | 70 | 6 | C | DEX | 2 |
| | Arbalest | 2 | 2d6+1 | 60 | 6 | C | DEX | 2 |
| | Siegebreaker | 3 | 2d8+2 | 60 | 6 | C | DEX | 2 |
| Staff | Each school's T1 staff | 1 | 1d8+0 | 80 | 4 | C (B in its school) | INT / WIS | 2 |
| | Each school's T2 rod | 2 | 1d8+1 (Swift Staff +0) | 80 | 4 | C | INT / WIS | 2 |
| | Each school's T3 | 3 | 1d10+2 (Stormglass +1) | 80 | 4 | C | INT / WIS | 2 |

Goblin Blade (Sword, 1d6+2, 80, grade E) is enemy-only.

### What the numbers show (observed, not decided)

- **Accuracy bands.** A T1 sits at 70 to 85. Heavy T2 and T3 drop to 60 or 65. Light ones rise to 90 or 95 (Rapier, Stiletto). Accuracy is what a tier gives up for its bigger die.
- **Two T1s per family pull apart.** One is light, accurate or long-ranged (Shortsword, Javelin Spear, Cudgel, Hunting Bow, Hand Crossbow). The other is heavier (Longsword, Spear, Mace, Shortbow, Crossbow).
- **The Mace line runs 5 accuracy under its peers**: Mace 70 against 75, War Hammer and Gravel Maul 60 against 65. That is its weakness. The Cudgel doesn't follow this; it is at 80, like the Shortsword.
- **Dagger trades dice for grade.** It has the smallest dice and the best grade (B to A, DEX), so it grows with DEX more than any other family.
- **A T3 averages 2 more damage per hit than its T2** (Siegebreaker 3), before its effect.

## Adding a weapon to an existing family

1. **Pick its place in the line.** It can be a second T1, a T2 from a T1, or a T3 from a T2. A family's T3 is its only T3 today.
2. **Write the attack**, `data/abilities/<file>.tres`. Copy a weapon of the same family and change `display_name`, `damage_dice`, `damage_bonus`, `accuracy`, `range_tiles`, `scaling_grade` and `stat`. Keep the family's AP cost (3 for an Axe) and damage type.
3. **Write the item**, `data/items/<file>.tres`: `weapon_type` (the family's number in `Weapons.Type`), `category = 12` (WEAPON_LINE), `tier`, `ability`, a `description` that names its matchup, and a staff's `school`. A T2 or T3 also needs `recipe` and `combine_gold`.
   - T2 rods and every T3 come from `tools/make_items.py` (`RODS`, `T3`). Add a row there and rerun it rather than hand-writing the file.
   - A T3 effect is a passive (`pas(...)`, read by `scripts/inventory/item_passive.gd`) or a stat line (`damage_flat`, `ap_max_bonus`, `hp_bonus`...). A new passive needs code in `ItemEffects` and a line on the card and in the forecast. The forecast is written from the item's number, so the two can't drift.
4. **Add it to the spec.** Add its row to itemization "Weapon lines", and to `T2_EXISTING` in `make_items.py` if it is a hand-authored T2.
5. **Check it:** see "Checking balance".

## Adding a weapon family

This is a design decision. Settle the form, weakness, condition, matchup and classes with the owner first (`godot-prompter:godot-grill`), and record them in a new `docs/decisions/combat/` file.

Then change, in this order:

| What | Where |
|---|---|
| The family | `scripts/battle/weapons.gd`: **append** to `enum Type`. Items store `weapon_type` as a number, so inserting in the middle renumbers every weapon. Add to `TYPE_NAMES`, `STRONG` (or leave it out), `FORMS`, `STRIKES` and `ADVANTAGE_WHEN` |
| The condition | `Rules.weapon_condition` in `scripts/battle/rules.gd`: one `match` branch. Its words go in `ADVANTAGE_WHEN` |
| A new form key | A new key (not `shape`, `push`, `min_range`, `still` or `slip`) needs its rule in the Battle and the aim check (`Rules.legal_aim`), plus AI support in `scripts/battle/ai_brain.gd`, which reads `Rules.form_of`. The AI must use every form the player can (weapon identity decision: "nothing is one-sided") |
| Sound | `scripts/battle/combat_director.gd`: swing and impact cues per family |
| Energy type | `scripts/battle/energy.gd` `CLASS_TYPE` fallback: which units count as technique, arcane or divine by weapon |
| Skills | `scripts/skills/skill_catalog.gd`: `MELEE`, `BLADES`, `LIGHT`, `SHOTS`, the families a skill accepts |
| Classes | `data/run/class_table.gd` `weapons`. Keep the rule that promoted classes list every weapon of their base class |
| The weapons | At least one T1, ideally two (light and heavy), a T2 and a T3, as in "Adding a weapon to an existing family" |
| Starting kits and enemies | `KITS` in `tools/make_items.py`, if a unit should start with it |
| Rival buying | `data/rivals/build_lists.gd`, so rivals and the level-7 sim can buy it |
| Docs | Weapon identity table, itemization "Weapon lines", `docs/features.md` |
| Tests | `scripts/tests/weapon_form_test.gd` (its form on the real Battle), `scripts/tests/class_weapon_test.gd` (items load with the right family, class limits) |

## Checking balance

A weapon is one piece of a build: the ceilings it counts toward with items, skills and stats are in `docs/direction/power_budget.md`.

All of these run on the real Battle code and never touch the run save. Read the shape of the results, not the absolute numbers: the AI party plays worse than a human.

| Check | Command | Use |
|---|---|---|
| Form test | `godot --headless --path . -s res://scripts/tests/weapon_form_test.gd` | Each family's form works. Expect `FAILS 0` |
| Class and item test | `godot --headless --path . -s res://scripts/tests/class_weapon_test.gd` | Items load, classes may wield them |
| Family against family | `SIM_WEAPON=<item file> godot --headless --path . -s res://scripts/tests/balance_sim.gd` | Arms the party's first member with the weapon on the same seeds. Run it once per weapon you compare, and once without |
| By hand | `scenes/run/combat_preview.tscn` (F6) | Try the attack, its forecast, its condition and its card |

`gear_sim.gd` skips line weapons: it compares main-slot items only.

What to look for:
- **Win% and HP left against the family's other tiers.** A tier step should win more, but no tier should make the others pointless.
- **Against other families' weapons of the same tier.** No family is never worth picking. The weapon identity decision says to revisit a family that playtests show is never picked.
- **Its condition.** If the AI almost never meets it, it's too hard to set up. If it's met nearly every attack, it isn't a position choice.
- **The weakness.** The weakness should actually cost something in the sim (the Axe's AP, the Crossbow's "can't fire after moving").
