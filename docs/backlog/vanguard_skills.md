# Backlog: Vanguard skills

Drafted with the owner on 2026-11-07, reworked with the owner's changes of 2026-11-08. **Built so far (2026-11-11):** Chain Drag, Explosive Breach, and Shockwave Slam's stack table and damage tiers; Break Open's and Skullsplitter's stack tables. The rest is not built. The game's Vanguard skills today are in `docs/combat/skill_list.md`. Categories and tags follow `docs/combat/skill_design.md`, "Skill categories". The skills, their categories and their effects are the owner's; the tiers and numbers are Claude's proposal, to be checked before building.

This is the worked example for designing a skill set (`docs/combat/skill_design.md`, rule 7):

- **Only stack payoffs put a status on.** Every other skill moves, reaches or hits, and may read a status, but never puts one on.
- **A skill does what its idea says, and no more.** No riders added to make it worth its cost.
- **A tier upgrades one thing.** Each skill's row names that one number in "Tiers raise".
- **Statuses come in tiers by name:** Slow I to III, Vulnerable I to III (`docs/backlog/statuses.md`). The same status at the same or a lower tier does nothing; a higher one replaces it.

The Vanguard: melee control and placement. It goes in first, moves the enemy where it wants it, and cashes in the Armor Shred it builds. Profile: primary Displacement and Stack payoff; secondary Weapon strike (Area) and Mobility.

15 skills, all tiered: 6 Displacement, 1 Mobility, 4 weapon skills and 4 stack payoffs. The full list.

---

## Tiers

Every skill has a Base, a Tier 2 and a Tier 3, picked while aiming. Each tier costs 1 more Energy and raises one number. A weapon strike's Base costs 0 Energy and earns a pip like a weapon attack; its tiers don't earn.

---

## Part 1: Control skills

Each costs 1 AP. They deal no damage.

Each one moves something different:

| Moves | Skill |
|---|---|
| The enemy toward you | Chain Drag |
| The enemy with you | Run Down |
| You, through enemies | Overrun |
| The enemy away from you | Explosive Breach |
| The enemy sideways | Part the Sea |
| The enemy over you | Hip Toss |
| An ally | Anchor Toss |

### Displacement

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Chain Drag | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 3 / 4 / 5 | Attack | Range | Tiered, Hybrid (Stack payoff) |
| Explosive Breach | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self, radius 1 | STR save, each enemy | Push distance | Tiered, Area |
| Run Down | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 1, then walks | Attack | Drag distance | Tiered, Hybrid (Mobility) |
| Part the Sea | 2 | 1 | 1 / 2 / 3 | 3 | 2 | A straight line, 3 tiles | STR save, each enemy | Enemies shoved | Tiered, Area |
| Hip Toss | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 1 | Attack | Throw distance | Tiered |
| Anchor Toss | 1 | 1 | 1 / 2 / 3 | 2 | 1 | An ally next to you | None | Tiles moved | Tiered |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Chain Drag | Needs 3 Armor Shred on the target and spends 3. Pull an enemy within 3 tiles to the tile next to you | Within 4 tiles | Within 5 tiles |
| Explosive Breach | Push every enemy next to you 1 tile away | 2 tiles | 3 tiles |
| Run Down | Needs 3 Armor Shred on the target, and keeps them. Walk 2 tiles, dragging the enemy with you | 3 tiles | Up to your Move |
| Part the Sea | Shove 1 enemy in the line 1 tile aside | Up to 2 enemies | Every enemy in the line |
| Hip Toss | Throw an adjacent enemy over you, to the tile behind you | 2 tiles behind you | 3 tiles, onto any free tile in that range you choose |
| Anchor Toss | Move an ally next to you 1 tile | 2 tiles | 3 tiles |

- **Chain Drag's pull is what its stacks buy.** It puts no status on.
- **Run Down only reads the stacks,** so a payoff can follow it on the same target.

### Mobility

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Overrun | 2 | 1 | 1 / 2 / 3 | 3 | 2 | A straight line | None | Dash length | Tiered |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Overrun | Dash 2 tiles in a straight line, through any enemies in it. They get no opportunity attacks | 3 tiles | 4 tiles |

Needs a free tile at the end of the dash. It no longer Slows: it isn't a stack payoff.

### Rules for all control skills

- A failed attack roll or a passed save moves nobody, but still costs the Energy. A skill that needs stacks can't be aimed at a target without them.
- A moved unit that can't go the full way stops early. It takes the bump (3 damage) only where the skill says.
- Braced units can't be moved.
- Moving a unit onto fire, oil or other ground triggers it, the same for both sides.
- They need a melee weapon, like every physical Warrior skill, but work the same with any of the four.

---

## Part 2: Weapon skills

Each rolls the wielded weapon's own dice and bonus, uses its form (the Axe's arc, the Spear's line, the Mace's push) and reads its condition. A die step up is +2 sides.

### Weapon strike

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Damage | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Lunge | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon's +2 | Attack | Weapon dice | The bonus against Restrained I | Tiered |
| Kinetic Blast | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon's | Attack | Weapon dice | The share the units behind take | Tiered, Area |
| Delayed Eruption | 2 | 2 | 0 / 1 / 2 | 3 | 2 | 3, radius 1 | DEX save, lands after 6 ticks | Weapon dice | The most die steps | Tiered, Area, Charged |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Lunge | Strikes from 2 tiles farther than your weapon reaches. +25% against Restrained I | +35% | +50% |
| Kinetic Blast | Enemies in the 2 tiles behind the target take 50%. If you walked 2+ tiles this turn, it's 3 tiles | 75% | 100% |
| Delayed Eruption | Erupts on a tile. One die step up for each enemy beyond the first in the area, at most 2 | At most 3 | At most 4 |

### Mobility

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Damage | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Pounce | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Your Move | Attack | Weapon dice | Leap reach | Tiered, Hybrid (Weapon strike) |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Pounce | Leaps to the free tile next to an enemy within Move - 1 tiles, with no opportunity attacks, then strikes | Within Move tiles | Within Move + 1 tiles |

---

## Part 3: Stack payoffs

The only Vanguard skills that put a status on. Each spends every Armor Shred stack on the target that survives, and its stack table says what that buys. The tier raises its damage or reach, never the status.

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Damage | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Break Open | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Weapon's | Attack | Weapon dice, one step down | Damage | Tiered |
| Skullsplitter | 2 | 2 | 2 / 3 / 4 | 4 | 3 | Weapon's | Attack, -10 accuracy | Weapon dice, two steps up | Damage | Tiered |
| Haymaker | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Weapon's | Attack, -10 accuracy | Weapon dice, one step up | Knockback | Tiered, Hybrid (Displacement) |
| Shockwave Slam | 2 | 2 | 2 / 3 / 4 | 3 | 2 | 2, radius 1 | DEX save | 2d6 (its own dice) | Damage | Tiered, Area |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Break Open | Weapon dice, one step down | Weapon dice | One step up |
| Skullsplitter | Two steps up | Three steps up | Four steps up |
| Haymaker | Knocks the target 2 tiles back. Each unit it passes through takes 1d6 | 3 tiles | 4 tiles |
| Shockwave Slam | 2d6 to every unit within 1 of the target, allies too | 2d8 | 2d10 |

### What the stacks buy

| Skill | 1 or 2 stacks | 3 or 4 stacks | 5 stacks |
|---|---|---|---|
| Break Open | Vulnerable I | Slow II | Stunned III |
| Skullsplitter | Vulnerable I | Vulnerable II | Vulnerable III |
| Haymaker | Slow I | Slow II | Slow III |
| Shockwave Slam, each enemy that fails | Restrained I | Slow II | Slow II |

- **Each payoff has its own job.** Break Open stops the target, Skullsplitter opens it for the party's hits, Haymaker pins it where it lands, Shockwave Slam holds a group.
- **An area never gives a tier 3 status:** Shockwave Slam stops at Slow II, so one skill can't Stun or root several enemies at once.
- **Vulnerable I and Slow I replace Weakened I** for these skills below 3 stacks.
- **Statuses land on enemies only;** Shockwave Slam's allies take the damage, not the status.

---

## How the parts work together

| Skill | Pays off | Set up by |
|---|---|---|
| Lunge | Restrained I | The Sentinel's pins, Shockwave Slam at 1 or 2 stacks |
| Kinetic Blast | Enemies lined up behind the target | Chain Drag, Part the Sea |
| Delayed Eruption | A cluster | Explosive Breach's pushes against walls, Chain Drag pulling enemies in |
| Haymaker | Units in its path, and stacks | Run Down, Chain Drag |
| Break Open, Skullsplitter, Shockwave Slam | Stacks | Any hits |
| Chain Drag, Run Down | 3 stacks on one enemy | Any hits. Run Down keeps them for a payoff after it |
| Skullsplitter's Vulnerable | The party's next hits | Its own stacks |
| Pounce, Overrun | Getting in | They are the setup |

## Changes

**2026-11-08 (owner):**
- Only stack payoffs put a status on. Overrun, Chain Drag and Run Down no longer Slow; Haymaker's Slow moved from the units in its path to the target, by its stacks.
- Chain Drag became a stack payoff: it needs 3 stacks, spends them and pulls the enemy all the way to you. Run Down needs 3 stacks but keeps them.
- Haymaker and Shockwave Slam became stack payoffs.
- New statuses Vulnerable I to III and Slow I to III. Slowed is now Slow II.
- Every skill is tiered, and each tier raises one number. Extras that tiers used to add were cut: Chain Drag's Slow, Explosive Breach's radius 2 and self-damage, Run Down's wall bump damage and Slow, Part the Sea's corridor, Anchor Toss's +1d4, Overrun's growing target count and longer Slow.
- The profile changed: Stack payoff is primary, Weapon strike secondary.
- Delayed Eruption's Base costs 0 Energy, like every weapon strike, down from 1. Its charge is its cost.

**2026-11-07:**
- **Kept and reworked:** Lunge, Pounce, Break Open, Skullsplitter (now weapon-dice skills), Shockwave Slam, Haymaker (now knocks the target through units).
- **New:** Chain Drag, Run Down (a drag, replacing today's Run Down), Overrun, Explosive Breach, Part the Sea, Hip Toss, Anchor Toss, Kinetic Blast, Delayed Eruption.
- **Moved to the Sentinel:** Hamstring, and Duelist's Arena from the draft.
- **Cut from the draft:** Sidestep Shove (Part the Sea covers it), Backhand (replaced by Overrun), Momentum Carry (merged into Run Down).
- **Skullsplitter:** 2 Energy, down from 3.

## What building it needs

| Need | Status |
|---|---|
| Tiers on every skill: a tier count and per-tier numbers, the tier picked while aiming, the AI picking a tier | Built 2026-11-11: `SkillDef.max_tier`, `tier_values`, `at_tier()`; catalog extras `tiers` and `tier_text`. The AI picks the lowest tier that reaches or drops the target |
| Slow I, Slow III, Vulnerable I to III, and every status named with its tier (Slowed becomes Slow II, Stunned becomes Stunned III) in `ui/inventory/status_text.gd` | Built 2026-11-11, with the boss versions (`Tuning.BOSS_VERSION`) |
| A status never stacks with itself; a higher tier replaces it | Built 2026-11-11 for tiered families (`Tuning.STATUS_FAMILY`, `Unit.add_status`) |
| A stack table per payoff, in place of the one cascade every consumer shares today | Built 2026-11-11: catalog extra `stacks`. Break Open and Skullsplitter use theirs; other archetypes keep the shared cascade |
| A skill that needs stacks on its target to be aimed (Chain Drag, Run Down) | Built 2026-11-11: catalog extras `needs` and `spends_needed` |
| "Uses the weapon's dice and form", with die steps | New flag on a skill |
| Pull, push and bump | Exist (`SkillDef.pull_tiles`, `push_tiles`) |
| Leap | Exists (`SkillDef.leaps`) |
| Drag while walking (Run Down) | New |
| Dash through units (Overrun) | New |
| Sideways shove along a line (Part the Sea) | New |
| Throw over yourself (Hip Toss) | New |
| Move an ally (Anchor Toss) | New |
| Collateral behind the target (Kinetic Blast) | New |
| Knock-through (Haymaker) | New |
| Clustering die steps (Delayed Eruption) | New |
| A second aim step to pick a landing tile (Hip Toss T3, Anchor Toss) | New |
| Cooldown average | 15 skills averaging 2.4 bring the catalog to about 2.25, under the 2.3 that `energy_economy_test` allows |
