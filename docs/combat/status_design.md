# Status design

How to add a status effect, which tier it belongs to, and what the game already has. This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/combat/defense_system.md`: Armor Shred, Fracture and the cascading tiers.
- `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`: tier names, the stack reset and reactions.
- `docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`: statuses scale skill damage; they don't give magic Advantage.
- `docs/combat/combat_stats.md`, "Advantage": which statuses give attackers Advantage.

The "Status ideas" section is the owner's idea list of 2026-11-07, sorted by Claude. Its tiers and verdicts are proposals, not decisions.

## Negative and positive

| Kind | What it is | Rules |
|---|---|---|
| **Negative** | Put on a unit by its enemy, to take something away | Rules 1 to 4. Has a tier. Cleanse removes it and Still blocks it (`Tuning.BAD_STATUSES`) |
| **Positive** | Put on a unit by itself or an ally, to give it something | Rule 5. No tier. Cleanse and Still leave it alone |

Every table below says which kind it holds.

## The rules

**How to read the tables in this guide.** A table headed "in the game" or "today", or that says it is the full list, holds everything the game has now. Every other table of names is examples: it shows the idea, and a new design may use anything that follows the rule above it.

### 1. Negative statuses come in three tiers

The tier is **how severe the status is** (owner, 2026-11-07). The game's stack tiers already climb this way (`Unit.apply_cascading_status`):

| Tier | How severe | The test | Today |
|---|---|---|---|
| 1 | Mild | The unit still plays its turn as it planned, a little worse | Weakened: -10% resist of the hit's type |
| 2 | Serious | The unit has to change its plan: it walks less, acts less, or hits much less | Crippled, 3 stacks: Slowed (half the tiles per AP) or Strained (abilities cost +1 AP) |
| 3 | Severe | The unit loses its turn, a whole kind of action, or control of what it does | Broken, 5 stacks: Stunned (loses the next turn) or Silenced (no magic next turn). Both give attackers Advantage |

The "Today" column shows the game's stack tiers as examples of each tier. When unsure, ask how much of the victim's next turn is gone. A little is tier 1, a lot is tier 2, all of it or a whole kind of action is tier 3.

- **A status that comes in steps carries its tier in its name** (owner, 2026-11-08): Slow I, Slow II, Slow III; Vulnerable I, II, III. The numeral is the tier, so the player reads how bad it is at a glance.
- A tier 3 status lasts **one turn** of the victim. It takes the turn or a whole kind of action, so longer is too much.
- A tier 3 status comes only from 5 stacks or from a combination (rule 4). One cheap hit never gives it.
- A boss resists losing its turn: a Stun takes 2 AP instead (`STUN_RESIST_AP_LOSS`). Every new tier 3 status needs its boss version.

### 2. How a status is put on

The ways the game has today. A new way (an aura, a reaction, a scene object) is fine if it follows the bullets below.

| Way | Rule | Where |
|---|---|---|
| Stacks | 3 stacks for tier 2, 5 for tier 3, spent by a skill in `SkillCatalog.CONSUMERS` that lands on a victim that survives. A landed tier 2 adds 1 to the skill's cooldown, a tier 3 adds 2 | `Battle._consume_stacks` |
| A skill | `SkillDef.apply_status` and `apply_status_turns` put it on each victim hit. From 2026-11-08 only stack payoffs may (see below); the skills that break this are listed in `docs/combat/skill_design.md`, "Where the catalog falls short today" | `docs/combat/skills.md` |
| The ground | Standing in water makes a unit Wet; fire deals 1d6 on entry and at turn start | `scripts/battle/battlefield.gd` |
| An item | An on-hit passive, such as Rusted | `docs/inventory/item_design.md` |

- Never a chance. A status lands when its hit lands or its save fails.
- A miss or a passed save puts nothing on and spends no stacks.
- **Only a stack payoff skill puts a negative status on,** in every archetype (owner, 2026-11-08; `docs/combat/skill_design.md`, rule 7). The ground and items still do. Other skills may read a status, such as Lunge's bonus against Restrained, but never put one on.
- **A status never stacks with itself** (owner, 2026-11-08). Putting the same status on at the same or a lower tier does nothing: no second copy and no fresh turns. A higher tier replaces the lower one. Slow I on a unit that has Slow I does nothing; Slow II on it replaces it with Slow II.

### 3. What every status must be

- **One sentence on its card,** in `ui/inventory/status_text.gd` `INFO`, with a 4-letter short name for its icon.
- **Visible on the unit,** with turns left in the corner. The enemy's statuses show the same way.
- **A number the player can read.** "Each AP walks half as far", not "slowed".
- **Cleanse removes a bad status, and Still blocks one** (`docs/combat/combat_stats.md`, "Item effects"). A new bad status follows both.
- **Statuses scale skill damage.** A skill may deal more to a status (`vs_status`), as Glacial Spike does to Wet. A status gives Advantage only if it is Exposed, Restrained, Stunned or Silenced; a new one needs the owner's yes.
- **It uses the game's own terms.** For example, the game has no dodge, so "dodging" is AC or hit chance. It has two resistances, physical and magic, not one per element. "Movement speed" is tiles per AP.

### 4. Combinations

The ground already combines: water and cold make ice, fire on water makes smoke, lightning runs through connected water (`Battlefield._land`). A status combination follows the same idea:

- **Two tier 1 or 2 statuses can make a tier 3 one,** such as Wet then Shocked making Stunned. Both parts must be visible first, so the player sees it coming.
- **The combination spends both parts,** like stacks are spent.
- **It uses two systems the game has** (a status and the ground, or a status and stacks). That is the roadmap's fit test.

### 5. Positive statuses

Proposed rules, drawn from the buffs the game has (Battle Hymn, Stone Skin, Still, Spines). Not owner decisions yet.

- **It gives one thing, as a number,** such as a stat mod, max Armor or Barrier, Move, range, hit chance, or a refill each turn.
- **It lasts through the unit's next turn,** like Battle Hymn, unless its card says how many turns.
- **The same buff doesn't stack:** the strongest counts, as with item effects. Two different buffs do stack.
- **A stat buff is a mod, not a score.** Battle Hymn gives +2 to the STR, DEX and INT mods. The item limit of +3 per stat counts items only, not buffs.
- **Positive statuses have no tiers.** A buff that gives a whole extra action or turn is too strong for one status. Make it a skill or an item active with a cooldown instead.
- **Refills each turn** (HP, Armor, Barrier) follow the item rule: added at the unit's own turn start, up to its maximum. Items that ban health (weapon-variant items) can't give the HP one.
- **The enemy sees it.** It shows on the unit, with turns left, like a negative status.

## Statuses in the game

From `ui/inventory/status_text.gd` and `docs/combat/defense_system.md`.

### Negative

| Status | Tier | Comes from | Effect |
|---|---|---|---|
| Armor Shred, Fracture | Stacks | Physical or magic impact, 12% of max HP a stack, cap 5 | Spent for tiers 2 and 3. Lost at the unit's turn start if none were added since its last turn |
| Weakened | 1 | Any consuming skill below 3 stacks | -10% resist of that type, floor -50% |
| Rusted | 1 | An item's hits | Lower physical resist, stacking to the item's limit |
| Wet | 1 | Water | Some water and ice skills deal more |
| Obscured | 1 | Smoke, items | Attacks against it have Disadvantage |
| Exposed, Restrained | 1 | Skills | Attacks against it have Advantage |
| Slowed | 2 | 3 Shred | Each AP walks half as far, next turn |
| Strained | 2 | 3 Fracture | Abilities cost 1 more AP, next turn |
| Stunned | 3 | 5 Shred | Loses its next turn; attackers have Advantage. A boss loses 2 AP |
| Silenced | 3 | 5 Fracture | No magic next turn; attackers have Advantage. Item actives still work |

Obscured helps the unit that has it, but the code lists it in `Tuning.BAD_STATUSES`, so Cleanse removes it and Still blocks it. Moving it to the positive kind needs a code change.

### Positive

| Status | Comes from | Effect |
|---|---|---|
| Still | Item active | No stacks, no impact and no bad statuses until its next turn. Damage still lands |
| Spines | Item active | Melee attackers take a share of the damage they deal, until its next turn |
| Battle Hymn | Verdant instant | +2 to the STR, DEX and INT mods through its next turn |
| Stone Skin | Tremor instant | +2 to the CON and WIS mods through its next turn |

These 13 are every status id the code puts on a unit (`Unit.statuses`, `Tuning.BAD_STATUSES`, `SkillCatalog` riders), checked on 2026-11-07. Weakened is listed above but is not stored as a status: it lowers resist directly, so it shows no icon.

### States that act like statuses

Kept elsewhere on the unit, not in `Unit.statuses`, so they don't show in the Status row.

| State | Kind | What it does | Where |
|---|---|---|---|
| Down | Negative | A party unit at 0 HP: can't act, can be rescued, Ruptures on going Down | `Unit.is_down` |
| Drained | Negative | Has yielded 3 pips; yields no more until its own turn starts | `Unit.yielded` |
| Charging | Neither | Has a charged cast waiting; its turn clock keeps building, and it can't react | `Battle.is_charging` |
| Sundered | Negative | Sundering Chain stacks: +5% to hit against it per stack | `Unit.item_state` |
| Item haste | Positive | Double tiles per AP this turn | `Unit.item_state` |
| Rally | Positive | +AP at the start of the next turn | `Unit.item_state` |
| Item stacks | Positive (Focused and Sundered: negative) | Focus Engine, Reaper's Meter, Stormcoil, Ember Edge and Spellsurge Crown. They show in the Status row (`StatusText.ITEM_STATES`) | `Unit.item_state` |

## Negative status ideas

The owner's list, put in tiers by how severe each one is (rule 1) and written in the game's terms. "Needs a decision" means it touches a rule only the owner can change.

### Tier 1: mild

| Idea | In the game's terms | Verdict |
|---|---|---|
| Burning | Fire damage at turn start while it lasts, -15% magic resist | Fits. Today fire is ground only; a Burning status would follow a unit off the fire |
| Diseased | -3 CON mod, so lower max HP while it lasts | Fits. Max HP comes back when it ends |

### Tier 2: serious

| Idea | In the game's terms | Verdict |
|---|---|---|
| Shocked | -1 AP at the next turn start, and -2 AC. Shocked again, or Wet while Shocked, makes Stunned | Fits rule 4: water and lightning already meet on the ground |
| Chilled | Each AP walks a third less, and -2 AC. Chilled again, or Wet while Chilled, makes Frozen | Fits rule 4: water and cold already make ice |
| Weak | -2 STR mod and -50% weapon damage | Fits |
| Blinded | -2 range and -35% hit chance | Fits |
| Crippled (rooted) | Can't walk or use Dash or Jump; can still attack | Became Slow III (2026-11-08), tier 3, see "Slow and Vulnerable" |
| Tethered | Can't walk away from a tile or a unit; can still attack | Fits. It is Rooted with an anchor |
| Slowed (-50% walking, -1 AP) | The game's Slowed already halves walking | Became Slow II (2026-11-08). The -1 AP part is Shocked's, so it stays out |
| Decaying | Healing deals damage instead | Fits. It takes healing away from the unit's side, and needs the AI to know it |

### Tier 3: severe

| Idea | In the game's terms | Verdict |
|---|---|---|
| Frozen | From Chilled and Wet: loses its next turn, attackers have Advantage. A boss loses 2 AP | Fits: Stunned's magic twin, from the ground |
| Muted | No spells next turn | In, as Silenced. Scrolls are item actives, and those ignore Silence today |
| Atrophy | No weapon attacks or weapon skills next turn; spells and item actives still work | Fits: Silenced's physical twin |
| Locked (Disable) | The last skill it used can't be used next turn | Fits |
| Taunted | Can't use skills that heal, buff or protect | Fits. The owner's 3 turns is longer than the one turn of other tier 3 statuses: needs a decision |
| Encore | Must repeat its last action next turn, if it can | Needs a decision: it takes the enemy's choice away, and the AI must handle it |
| Delayed | Its next turn comes later on the charge timeline | Fits. Turn order is the charge timeline (`ROUND_TICKS`), so "later" is a number of ticks |
| Preserver | Muted, Atrophied, Tethered and cut off from the ground at once: no spells, no weapon actions, no walking away, no help from surfaces or height (the game has no cover), no ally buffs | The most severe status. It needs the rarest source, such as 5 stacks of both types, and a boss version |

Swap and Pull are skills, not statuses: see `docs/combat/skill_design.md`.

## Slow and Vulnerable

Owner's statuses of 2026-11-08, from the Vanguard rework (`docs/backlog/vanguard_skills.md`). **Not built.** The names and tiers are the owner's; the numbers are Claude's proposal. Full list of both.

| Status | Tier | Effect | Boss version |
|---|---|---|---|
| Slow I | 1 | Each AP walks 1 tile less (at least 1), next turn | Same |
| Slow II | 2 | Each AP walks half as far, and Mobility skills cost 1 more AP, next turn. Replaces today's Slowed | Same |
| Slow III | 3 | Can't walk or use Mobility skills next turn. It can still attack, and others can still move it | Slow II instead |
| Vulnerable I | 1 | Takes 10% more damage from every hit, next turn | Same |
| Vulnerable II | 2 | Takes 20% more damage | Same |
| Vulnerable III | 3 | Takes 30% more damage | Vulnerable II instead |

- **Slow III is not Restrained.** Restrained gives attackers Advantage and is tier 1. Slow III only takes the walking away.
- **Vulnerable's bonus counts toward the +50% damage-percent ceiling** together with the attacker's item effects (`power_budget.md` rule 2), so it can't push one hit past it.
- **Vulnerable I overlaps Weakened** (-10% resist of the hit's type, from a consuming skill below 3 stacks). The Vanguard's payoffs use Vulnerable I in its place. Whether Weakened goes is open.
- Both come only from stack payoffs (rule 2). Which skill gives which tier is in the payoff's own stack table.

## Positive status ideas

The owner's list of 2026-11-07, written in the game's terms by rule 5.

| Idea | In the game's terms | Verdict |
|---|---|---|
| Courage | +2 CON mod | Fits. Stone Skin already gives +2 CON and WIS; Courage would be its one-stat version |
| Enlightened | +2 INT mod | Fits. Battle Hymn already includes +2 INT |
| Farsight | +2 range and +10% hit chance on ranged weapons and skills | Fits at smaller numbers. The game counts tiles, not metres, so "3m" is about 2 tiles. +50% hit chance would make almost every shot land, so try +10%. The item passive `range_bonus` already does the range part |
| Fortified | +6 max Physical Armor, and fills that much | Fits. "Max" alone does nothing until the pool refills, so it fills the new part too. When it ends, Armor above the max is lost |
| Magic Shell | +6 max Magic Barrier, and fills that much | Fits, as Fortified's magic twin. The game calls it Magic Barrier, not Magic Armor |
| Hasted | +2 Move | Fits. 1 AP walks Move/2 tiles, so +2 Move is +1 tile per AP. Item haste already doubles tiles per AP for a turn |
| Healing | +HP at each own turn start | Fits, like the `aura_hp_regen` aura and `hp_regen` items |
| Mending | +Physical Armor at each own turn start | Fits, like `armor_regen` |
| Soothing Cold | +Magic Barrier at each own turn start | Fits, like `barrier_regen`. Fits Torrent's water and ice |
| Hastened (Action Advance) | The ally's next turn comes sooner on the charge timeline | Out as a status by rule 5: a sooner turn is near a whole extra turn. It fits as a skill or item active with a cooldown (`docs/combat/skill_design.md`) |

## Adding a status

1. **Pick its kind.** A negative status gets its tier by rule 1 and its source by rule 2. A positive one follows rule 5.
2. **Add it to `INFO`** in `ui/inventory/status_text.gd`: name, 4-letter short name, one sentence.
3. **Store it in `Unit.statuses`** (id -> turns left) and read it where it acts: walking in `Unit.tiles_per_ap`, AP in `Unit.start_turn`, Advantage in `Rules.get_roll_mode`, actions in the Battle's action list.
4. **A negative status goes in `Tuning.BAD_STATUSES`,** so Cleanse removes it and Still blocks it. A positive one stays out.
5. **Teach the AI** in `scripts/battle/ai_brain.gd`: what landing it is worth (`TIER_VALUE`), and what having it stops.
6. **Give tier 3 its boss version.**
7. **Test it** on the real Battle.
