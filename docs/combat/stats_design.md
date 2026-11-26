# Stats design

What a unit's numbers are, how they grow, and how the AP and Energy economy spends them. This is the reference for balancing: before a skill, item or level-up adds a number, check here what that number already does. The limits on how much any one build may stack are in `docs/direction/power_budget.md`.

This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/combat/combat_stats.md`: hit rolls, Advantage, scaling grades, stat effects.
- `docs/combat/action_points.md`: AP and Energy as built.
- `docs/decisions/combat/2026-11-03-ap-energy-economy.md` and `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`: the owner's AP and Energy decisions.
- `data/run/progression_tuning.gd`, `scripts/progression/progression.gd`: levels and growth.
- `scripts/battle/combat_tuning.gd`: every number below. When this file and the code disagree, the code wins: fix this file.

Read from the code on 2026-11-07.

## 1. The stats

A stat is a **mod**, not a score. "+1 STR" on an item or a level-up adds 1 to the STR mod. Only positive mods count for the effects below; a negative mod adds nothing.

| Stat | What it does | Per point | Cap |
|---|---|---|---|
| STR | Damage on STR weapons and skills (through the weapon's grade). Shred bonus: physical impact into Armor Shred | Grade x 1; +10% impact | Pen and Shred have no cap of their own |
| DEX | Damage on DEX weapons and skills. Hit chance. Pierce: bonus damage, a share of the physical hit that Armor never cuts | Grade x 1; +2% to hit; 5% pierce | Pierce 50% (`PEN_MAX`) |
| CON | Fracture bonus: magic impact needed per Fracture stack. Scales a few skills (Iron Rebuke) | +8% impact needed | 50% |
| INT | Damage on INT staffs and spells. Magic Pen: bonus damage, a share of the magic hit that Barrier never cuts | Grade x 1; 5% pen | Pen 50% |
| WIS | Damage on WIS staffs and spells. Resolve: less impact taken, so stacks build slower. Saves | Grade x 1; -5% impact | Resolve 50% |

- **Scaling bonus** = floor(stat mod x grade multiplier) + flat gear damage, once per hit, not doubled on a crit. The grade is the wielded weapon's (E 0.25 to S 2.0; a staff casts its own school at B or better).
- **Saves** use the target's d20 + stat mod + PROF against the spell DC.

### Other numbers on a unit

| Number | What it does | Where it comes from |
|---|---|---|
| HP | Core Health. 0 is Down (party) or dead | Class unit data (Mage 18 to Fighter 32), +2 to +4 a level, items |
| Armor, Barrier | Resistance in points: a hit of that type is cut by A / (A + 15) | Class armor baseline (Unarmored 2/4, Mail 8/3, Plate 14/2), items |
| AC | Hit chance against you: -3% per point above 10 | Unit data (12 to 16), items up to +2 |
| Resistance | Scales a hit's damage down by type | Items only, up to `RESISTANCE_MAX` 90% |
| SPD | How fast the turn clock fills (+SPD a tick, act at 100) | Unit data (10 to 12), items |
| Move | Tiles a full 2 AP walk buys | Class, items |
| Memory | Skill slots (4, Mage 6) | Unit data, items |
| Charge speed | Shortens a charged skill's ticks | Items |

### Starting stats (party units)

| Unit | HP | AC | STR | DEX | CON | INT | WIS | SPD |
|---|---|---|---|---|---|---|---|---|
| Fighter | 32 | 16 | 3 | 1 | 2 | 0 | 0 | 10 |
| Ranger | 24 | 14 | 1 | 3 | 1 | 0 | 2 | 11 |
| Mage | 18 | 12 | -1 | 2 | 1 | 3 | 1 | 12 |
| Acolyte | 22 | 12 | 0 | 0 | 1 | 0 | 3 | 10 |

## 2. Growth

| Rule | Value |
|---|---|
| Levels | 1 to 8 (`LEVEL_EXP` 0, 20, 50, 90, 140, 200, 270, 350) |
| Each level | +1 discipline point and a skill pick |
| Player party | Random growth by class, Fire Emblem style: +2 HP, plus 0 to 2 more by the class's HP odds, and each stat +1 by its odds. About 0.8 stats a level. A level that rolls nothing gives the class's best stat |
| Rivals | Fixed: +3 HP a level, and +1 stat point at levels 3, 5 and 7 |
| Promotion | At level 4, to one of the class's two promoted classes |
| Disciplines | A class's home disciplines rise freely; an outside one stops at rank 1 |

Class odds per level (`GROWTH`):

| Class | HP | STR | DEX | CON | INT | WIS |
|---|---|---|---|---|---|---|
| Fighter | 0.7 | 0.45 | 0.15 | 0.35 | 0 | 0.05 |
| Knight | 0.9 | 0.35 | 0.05 | 0.5 | 0 | 0.1 |
| Champion | 0.7 | 0.55 | 0.25 | 0.2 | 0 | 0 |
| Scout | 0.4 | 0.15 | 0.5 | 0.1 | 0.05 | 0.2 |
| Assassin | 0.35 | 0.2 | 0.6 | 0.05 | 0 | 0.1 |
| Marksman | 0.45 | 0.05 | 0.55 | 0.15 | 0 | 0.2 |
| Mage | 0.25 | 0 | 0.1 | 0.05 | 0.55 | 0.2 |
| Battlemage | 0.55 | 0.25 | 0.05 | 0.2 | 0.4 | 0 |
| Stormcaller | 0.25 | 0 | 0.15 | 0 | 0.6 | 0.15 |
| Acolyte | 0.45 | 0.05 | 0 | 0.2 | 0.15 | 0.5 |
| Druid | 0.4 | 0 | 0.15 | 0.05 | 0.2 | 0.5 |
| War Priest | 0.8 | 0.25 | 0 | 0.4 | 0 | 0.35 |

**What a level 8 unit looks like**, on average: about 4 points in its class's best stat (0.55 x 7 levels), 1 to 2 in its second, and +14 to +28 HP. A Mage reaches about INT 7 before items.

## 3. Where a stat can come from

Every source of a stat, so a new one can be checked against the total (`docs/direction/power_budget.md`, rule 2):

| Source | How much | Limit |
|---|---|---|
| Starting unit data | -1 to 3 | Fixed per unit |
| Level-up growth | About 4 in the best stat by level 8 | Random; levels cap at 8 |
| Items | +1 a basic, up to +2 an upgrade | At most +3 per stat from all items (`Equipment.MAX_ITEM_STAT`) |
| Buffs (Battle Hymn, Stone Skin) | +2 to listed mods through the next turn | A named buff doesn't stack with itself |
| All of these together | | A stat mod is at most 10 (`MOD_MAX`) |
| Flat damage (items, not a stat) | +1 to +5 per item | Item effects plus worn flat damage add at most +8 to one hit, and never more than the hit itself (`BONUS_FLAT_MAX`) |
| AC from items | | At most +2 |

## 4. The AP economy

| Rule | Value |
|---|---|
| Max AP | 5 (`AP_MAX`), plus or minus gear's `ap_max_bonus` |
| Each own turn | +4 (`AP_REGEN`), capped at the max, so 1 can carry over |
| First turn | Starts with 4 |
| Weapon attack, skill, spell | 2 (Axe 3) |
| Dash, Jump, Disengage, skills with no real damage | 1 |
| Walking | 1 AP buys Move/2 tiles |
| Opportunity attack | 1 saved AP |
| Reaction | 1 AP plus the instant's own cost and any walking |
| Item active | Its own cost, 1 or 2 |
| Weapon swap, moving an item | 1 AP each |

Items may give back or save at most 1 AP in a unit's turn, all together (`ITEM_AP_PER_TURN`).

**A typical turn** is a 2 AP walk and an attack, or two attacks. Carrying 1 AP over is a choice: 5 AP next turn, or a threat now. Every AP an item or skill gives back (Reaper's Meter, Courier's Satchel, Rally) buys almost half an attack, so it is priced like damage.

## 5. The Energy economy

| Rule | Value |
|---|---|
| Battery | 4 own pips plus 1 Borrow slot |
| Type | The unit's class line: Combat, Technique, Arcane, Divine |
| Earning | At most 1 pip per unit turn, from an action that lands on an enemy and spent no Energy. Reactions earn none |
| Drained | A unit that has yielded 3 pips yields no more until its own turn (a kill still gives 1) |
| Full Battery | A new pip is lost (Overflow Phial turns it into damage) |
| Spending | `energy_cost` 0 to 3; the first pip must be the skill's type or the user's own |
| Passing | 0 AP, own turn, into an ally's empty Borrow slot. A borrowed pip can be spent, not passed on |
| Rupture | Falling with 2 or 3 pips: 1d8, radius 1. With 4 or more: 2d8, radius 2. Hits everyone |

**What Energy is for:** a pip is one turn's earning, so a 3 Energy skill is three turns of landed hits. Energy is the class resource: items never make or spend it directly (item rule 3), except the few that react to it (Overflow Phial, Courier's Satchel).

## 6. Scale: what a number is worth

For judging any new number. From the catalog and `docs/decisions/party/2026-11-07-weapon-variant-remake.md`.

| Thing | Size |
|---|---|
| A T1 weapon hit | About 1d8+1, 5 to 6 damage |
| A level 8 carry's hit | About 10 to 14, with grade bonus and flat gear damage |
| Plain enemy HP | 10 to 32 |
| Boss HP | 85 |
| One attack | 2 of the 4 AP a turn |
| +1 flat damage | About +15% on a T1 hit |
| +6 flat damage | About +80% on a T1 hit |
| +1 AP | Almost half an attack |
| +1 Move | Half a tile more per AP |
| +1 stat mod | About +1 damage on a grade B weapon, +2% to hit (DEX), 5% pen (DEX, INT) |
| Advantage | 75% to hit becomes 94%, and the dice step up |
