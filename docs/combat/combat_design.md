# Combat rules design

The core rules every weapon, skill, status, item and enemy is built on, in one place, and how to judge a change to them. The detail lives in the files below. Where this file disagrees with one of them, that file wins:

- `docs/combat/combat_stats.md`: hit rolls, Advantage, cooldowns, scaling, stat effects.
- `docs/combat/action_points.md`: AP and Energy.
- `docs/combat/defense_system.md`: Armor, Barrier, stacks and status tiers.
- `docs/features.md`, "Combat" and "Ground": everything as built.
- `docs/direction/game_design_criteria.md`: what every design is checked against.

The design guides for each part: `docs/combat/class_design.md`, `docs/combat/weapon_design.md`, `docs/combat/skill_design.md`, `docs/combat/status_design.md`, `docs/inventory/item_design.md`, `docs/combat/enemy_ai_design.md`.

The "Rule ideas" section is the owner's idea list of 2026-11-07, sorted by Claude. Its verdicts are proposals, not decisions.

## What combat is about

> Weapons decide who you attack; surfaces decide where. Equal weight (`docs/direction/roadmap.md`).

- **Physical attacks read the position** through the weapon's condition.
- **Magic reads the ground** through its school.
- **Every turn has a positioning decision** (criteria T1).
- **Systems meet:** weapon, ground and position change each other's results (T7). A mechanic only gets in if it uses at least two systems the game has and changes where someone stands or what they risk. That is the roadmap's fit test.

## The core rules

| Part | Rule |
|---|---|
| Turn order | A charge timeline: a unit acts when its clock fills, faster with SPD. A round is 10 ticks, about one turn at SPD 10 (`Battlefield.ROUND_TICKS`) |
| AP | Max 5, +4 at each own turn start, so 1 can carry over. Attack, skill or spell 2, Axe 3. Dash, Jump, Disengage and skills with no real damage 1. 1 AP walks Move/2 tiles |
| Energy | 4 typed pips plus 1 Borrow slot. At most 1 pip per unit turn, from landing an action on an enemy. Skills spend it |
| Hit roll | d20 + modifier against AC. Accuracy + DEX mod x 2, -3 per AC over 10, +10 from behind, +5 from high ground, within 5 to 95%. 20 always hits and crits, 1 always misses |
| Save | The target's d20 + stat mod + PROF against the spell DC. A passed save halves the damage |
| Advantage | 2 dice, keep the better, plus one damage step. From the weapon's condition, magic's ground, or an Exposed, Restrained, Stunned or Silenced target. Sources never stack; one Advantage and one Disadvantage cancel |
| Disadvantage | Attacking uphill, an Obscured target, or shooting with an enemy adjacent |
| Damage | Scaled by resistance first. Physical Armor or Magic Barrier soaks it, then HP takes the rest. DEX and INT let a share skip the pool |
| Stacks | Impact builds Armor Shred or Fracture: one per 12% of max HP, cap 5. A type not fed since the unit's last turn is lost at its turn start |
| Status tiers | Weakened below 3 stacks, Crippled at 3, Broken at 5 (`docs/combat/status_design.md`) |
| Shapes | Hit everyone in them, allies too. The caster is never hit |
| Ground | Surfaces affect every side. Fire spreads only through oil, brambles and props. Water and cold make ice; fire on water makes smoke; lightning runs through water |
| Opportunity attack | Leaving a melee unit's side draws a swing if it saved 1 AP |
| Reaction | A hit that leaves a unit at 3 or more stacks opens a window. Each side may answer with one instant |
| Rupture | Falling with 2 or more pips bursts on everyone nearby |
| Luck | No random procs anywhere. Dice decide hits and damage only, and the forecast shows the chance |

## Rule ideas

| Idea | In the game's terms | In the game today | Verdict |
|---|---|---|---|
| Graze | A roll that misses by 1 to 3 deals half damage, adds no stacks, earns no Energy and puts on no status | A miss deals 0 and adds nothing (`docs/combat/combat_stats.md`) | Needs a decision: it changes a core rule. It fits criteria D5 (luck stays second), but it makes AC and accuracy worth less |
| Combo discount (Flow) | Using one action makes the next one cheaper this turn, such as Dash then a 1 AP attack | Ember Edge's light-melee line: the attack after a skill costs 1 less AP | Fits on items and skills, not as a core rule: a core rule would make every turn the same combo. Keep 1 AP as the floor |
| Arcs and straight shots | An arcing shot passes over units and cover; a straight shot is stopped by the first thing in its line | In: the Bow arcs over units; the Crossbow hits the first unit in its line; Chain Arc stops at the first wall or unit; Thunder ignores walls | In |
| Friendly fire in the line | An ally between the shooter and the target takes the shot | In for the Crossbow, Spear, Bolt and Chain Arc | In. A new straight-line shot should follow it |
| Hit-and-run (Pivot) | After an attack, a free walk away | Partly: the Dagger walks away with no opportunity attack | Fits as a skill or a T3 weapon effect (`docs/combat/skill_design.md`). A new weapon family needs the owner's decision first (`docs/combat/weapon_design.md`, "Adding a weapon family") |

## Changing a core rule

A core rule touches every weapon, skill, item and enemy, so:

1. **Settle it with the owner first** (`godot-prompter:godot-grill`), and record it in `docs/decisions/combat/`.
2. **Check it against the criteria,** above all D1 (a loss has a cause the player can name), D5, T1, T3 and T7.
3. **Change the code in one place.** Advantage is `Rules.get_roll_mode`, hit chance `Rules.hit_chance`, damage `Unit.take_damage`, AP `combat_tuning.gd`.
4. **Show it in the forecast** (`Rules.explain`), so the player can see it before committing.
5. **Teach the AI** (`docs/combat/enemy_ai_design.md`).
6. **Rerun the balance check:** `scripts/tests/balance_sim.gd`, against the last table in the reactions decision.
7. **Update** `docs/features.md` and the detail file the rule lives in.
