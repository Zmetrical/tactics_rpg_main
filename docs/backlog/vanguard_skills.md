# Backlog: Vanguard skills

Drafted with the owner on 2026-11-07. **Not built.** The game's Vanguard skills today are in `docs/combat/skill_design.md`, "Skills in the game". Categories and tags follow `docs/combat/skill_design.md`, "Skill categories". The numbers are Claude's proposal, to be checked before building.

The Vanguard: melee control and placement. It goes in first, moves the enemy where it wants it, and hits areas. Profile: primary Displacement and Weapon strike (Area); secondary Mobility and Stack payoff.

15 skills: 7 control skills (Energy, tiered) and 8 weapon skills.

---

## Part 1: Control skills (Energy, tiered)

Each costs 1 AP and 1 Energy at Base, +1 Energy per tier. Tiers add tiles, targets, range or duration, never damage, and never a Stun.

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

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tags |
|---|---|---|---|---|---|---|---|---|
| Chain Drag | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 3 (T3: 5) | Attack | Tiered |
| Explosive Breach | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self, radius 1 (T3: 2) | STR save, each enemy | Tiered, Area |
| Run Down | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 1, then walks | Attack | Tiered, Hybrid (Mobility) |
| Part the Sea | 2 | 1 | 1 / 2 / 3 | 3 | 2 | A straight line, 3 tiles | STR save, each enemy | Tiered, Area |
| Hip Toss | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 1 | Attack | Tiered |
| Anchor Toss | 1 | 1 | 1 / 2 / 3 | 2 | 1 | An ally next to you | None | Tiered. Moves an ally; its T3 buff is a rare category for the Vanguard |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Chain Drag | Pull 1 enemy 1 tile toward you | Pull 2 tiles | Range 5, pull 3 tiles; if it ends next to you, it's Slowed for 1 turn |
| Explosive Breach | Push every enemy next to you 1 tile away | Push 2 tiles | Radius 2, push 2 tiles; you take 1d4 |
| Run Down | Step 1 tile, dragging the enemy with you | Drag 2 tiles | Drag up to your Move; if it ends against a wall, unit or rise, it takes 2d6 and is Slowed for 1 turn |
| Part the Sea | Shove 1 enemy in the line 1 tile aside | Shove up to 2 enemies aside | Shove every enemy in the line aside, opening a corridor; allies walking it draw no opportunity attacks this turn |
| Hip Toss | Throw an adjacent enemy over you, to the tile behind you | 2 tiles behind you | 3 tiles, onto any free tile in that range you choose |
| Anchor Toss | Move an ally next to you 1 tile | 2 tiles | 3 tiles, and its next hit this round deals +1d4 |

### Mobility

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tags |
|---|---|---|---|---|---|---|---|---|
| Overrun | 2 | 1 | 1 / 2 / 3 | 3 | 2 | A straight line, 2 / 3 / your Move | STR save, each enemy passed | Tiered, Hybrid (Impairment) |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Overrun | Dash 2 tiles in a straight line through 1 enemy; it's Slowed for 1 turn | Dash 3 tiles through up to 2 enemies; each is Slowed | Dash up to your Move through every enemy in the line; each is Slowed for 2 turns. No opportunity attacks |

Needs a free tile at the end of the dash.

### Rules for all control skills

- A failed attack roll or a passed save moves nobody and applies nothing, but still costs the Energy.
- A moved unit that can't go the full way stops early. It takes the bump (3 damage) only where the skill says.
- Braced units can't be moved.
- Moving a unit onto fire, oil or other ground triggers it, the same for both sides.
- They need a melee weapon, like every physical Warrior skill, but work the same with any of the four.

---

## Part 2: Weapon skills (damage)

Each rolls the wielded weapon's own dice and bonus, uses its form (the Axe's arc, the Spear's line, the Mace's push) and reads its condition. A die step up is +2 sides. No tiers. Those that cost 0 Energy earn Energy like a weapon attack.

### Weapon strike

| Skill | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Damage | Effect | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Lunge | 1 | 2 | 0 | 2 | 1 | Weapon's +2 | Attack | Weapon dice | Strikes from 2 tiles farther than your weapon reaches. +25% vs Restrained | |
| Kinetic Blast | 1 | 2 | 0 | 2 | 1 | Weapon's | Attack | Weapon dice | Enemies in the 2 tiles behind the target take 50%. If you walked 2+ tiles this turn, it's 3 tiles | Area |
| Haymaker | 2 | 2 | 1 | 2 | 2 | Weapon's | Attack, -10 accuracy | Weapon dice, one step up | Knocks the target 2 tiles back. Each unit it passes through takes 1d6 and is Slowed for 1 turn | Hybrid (Displacement, Impairment) |
| Shockwave Slam | 2 | 2 | 2 | 3 | 2 | 2, radius 1 | DEX save | 2d6 (its own dice) | Every unit within 1 of the target, allies too. Enemies that fail are Restrained for 1 turn | Area, Hybrid (Impairment) |
| Delayed Eruption | 2 | 2 | 1 | 3 | 2 | 3, radius 1 | DEX save, lands after 6 ticks | Weapon dice | Erupts on a tile. One die step up for each enemy beyond the first in the area, at most two | Area, Charged |

### Mobility

| Skill | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Damage | Effect | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Pounce | 2 | 2 | 1 | 2 | 2 | Your Move | Attack | Weapon dice | Leaps to the free tile next to an enemy within Move - 1 tiles, with no opportunity attacks, then strikes | Hybrid (Weapon strike) |

### Stack payoff

| Skill | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Damage | Effect | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Break Open | 1 | 1 | 1 | 2 | 1 | Weapon's | Attack | Weapon dice, one step down | Spends stacks: Slowed at 3, Stunned at 5 | |
| Skullsplitter | 2 | 2 | 2 | 4 | 3 | Weapon's | Attack, -10 accuracy | Weapon dice, two steps up | Spends stacks: Slowed at 3, Stunned at 5 | |

---

## How the two parts work together

| Weapon skill | Pays off | Set up by |
|---|---|---|
| Lunge | Restrained | The Sentinel's pins, Shockwave Slam |
| Kinetic Blast | Enemies lined up behind the target | Chain Drag, Part the Sea |
| Haymaker | Units in its path | Run Down, Chain Drag |
| Delayed Eruption | A cluster | Chain Drag pulling enemies together |
| Break Open, Skullsplitter | Stacks | Any hits, and Overrun's Slowed |
| Pounce | Getting in | It is the setup itself |

## Changes from the game today

- **Kept and reworked:** Lunge, Pounce, Break Open, Skullsplitter (now weapon-dice skills), Shockwave Slam (unchanged), Haymaker (now knocks the target through units).
- **New:** Chain Drag, Run Down (a drag, replacing today's Run Down), Overrun, Explosive Breach, Part the Sea, Hip Toss, Anchor Toss, Kinetic Blast, Delayed Eruption.
- **Moved to the Sentinel:** Hamstring, and Duelist's Arena from the draft.
- **Cut from the draft:** Sidestep Shove (Part the Sea covers it), Backhand (replaced by Overrun), Momentum Carry (merged into Run Down).
- **Fixed from the draft:** Run Down's Stun became Slowed plus 2d6 (a Stun needs 5 stacks); Hip Toss's tier 3 uses the skill tier system.
- **Skullsplitter:** 2 Energy, down from 3.

## What building it needs

| Need | Status |
|---|---|
| Tiers on skills: a tier count and per-tier numbers, the tier picked while aiming, the AI picking a tier | New. Tiers exist only on the sample spells today |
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
