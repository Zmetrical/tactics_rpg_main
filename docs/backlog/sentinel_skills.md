# Backlog: Sentinel skills

Drafted with the owner on 2026-11-07, redone to the rules in `docs/combat/skill_design.md` rule 7, and updated with the owner's Sentinel list of 2026-11-08. **Built 2026-11-11, except Killing Ground and Checkpoint** (`docs/decisions/combat/2026-11-11-sentinel-skills.md`). The game's Sentinel skills today are in `docs/combat/skill_list.md`. The skills and their effects are the owner's; the numbers the owner left open (ranks, costs, cooldowns, some tiers) are Claude's proposal, to be checked before building. The new statuses are in `docs/backlog/statuses.md`.

The rules this set follows:

- **Only stack payoffs put a status on an enemy.** Challenge, Hamstring, Pin Down and Taunting Blow are the payoffs. Guards and restores act on yourself and your allies, and zones are ground, which catches both sides.
- **A skill does what its idea says, and no more.**
- **A tier upgrades one thing,** named in each row's "Tiers raise". +1 Energy a tier; a weapon strike's Base costs 0 and earns a pip.

The Sentinel: guard and deny. It holds a tile, protects allies, pins enemies where they stand, and punishes them for coming close or leaving. Profile: primary Guard and Stack payoff; secondary Denial, Weapon strike (answering hits) and Restore; rare Displacement and Mobility.

16 skills, all tiered. The full list.

Each one does something different:

| Does | Skill |
|---|---|
| Makes the worn-down enemies near you fight you | Challenge |
| Takes half an ally's damage | Shared Burden |
| Steps into a physical hit meant for an ally | Shield Wall |
| Steps to an ally when it is attacked | Vigil |
| Leaps to an ally and hardens it | Guardian Leap |
| Refills Armor around you now | Hold Fast |
| Refills chosen allies' Armor over the next turns | Shore Up |
| Hurts whoever stays in a zone | Killing Ground |
| Stops dashes and leaps into a zone | Checkpoint |
| Makes your opportunity attacks free and longer | Watchful Guard |
| Answers a hit on an ally | Reprisal |
| Answers a hit on you | Counter Cut |
| Trades a hit for your Armor | Bastion Blow |
| Slows the target | Hamstring |
| Holds the target down | Pin Down |
| Makes the target fight you | Taunting Blow |

---

## Part 1: Control skills

Each costs 1 AP. They deal no damage, except Killing Ground's fixed 1d4.

### Guard

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Challenge | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Self, radius 1 / 2 / 3 | None | Radius | Tiered, Area, Hybrid (Stack payoff) |
| Shared Burden | 2 | 1 | 1 / 2 / 3 | 2 | 2 | An ally within 2 / 3 / 4 | None | Range | Tiered |
| Shield Wall | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Allies next to you | None | Times | Tiered |
| Vigil | 1 | 1 | 1 / 2 / 3 | 2 | 1 | An ally within 4 | None | Step reach | Tiered, Hybrid (Mobility) |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Challenge | Each enemy within 1 tile of you that has 3 or more Armor Shred spends 3 and is Challenged II until your next turn | Within 2 tiles | Within 3 tiles |
| Shared Burden | Until your next turn, you take half of any damage dealt to an ally within 2 tiles | Within 3 tiles | Within 4 tiles |
| Shield Wall | Until your next turn, once: when a physical attack is aimed at an ally next to you, you swap to its tile and take the full damage | Twice | 3 times |
| Vigil | Mark an ally. Until your next turn, when it is attacked you may step next to it as a free move, up to 2 tiles | Up to 3 tiles | Up to 4 tiles |

- **Challenge only works on enemies with 3 Shred.** It can't be aimed when none in range have them. As an area payoff it gives tier 2 at most, never tier 3.
- **Shield Wall's swap** draws no opportunity attacks. After a swap the ally stands where you stood, so a second swap needs another ally next to you.

### Mobility

Rare for the Sentinel; it earns its place because it moves you to guard an ally.

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Guardian Leap | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Your Move | None | Leap reach | Tiered, Hybrid (Buff) |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Guardian Leap | Leaps to the free tile next to an ally within Move - 1 tiles, with no opportunity attacks. The ally is Guarded through its next turn | Within Move tiles | Within Move + 1 tiles |

The owner named it Pounce; it is Guardian Leap here because the Vanguard's Pounce (a leap onto an enemy) keeps that name.

### Restore

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Hold Fast | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self, radius 1 | None | Armor restored | Tiered |
| Shore Up | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Allies within 4 | None | Allies chosen | Tiered, Hybrid (Buff) |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Hold Fast | Now: you and each ally next to you restore 1d6 Armor, up to max. You can't walk this turn | 1d8 | 1d10 |
| Shore Up | An ally within 4 tiles gets Mending for 2 turns: it restores 1d6 Armor, up to max, at the start of each of its turns. You can't walk this turn | 2 allies | 3 allies |

- **Hold Fast is the burst, Shore Up the slow fill.** Hold Fast pays out at once to whoever stands next to you; Shore Up reaches far, but pays at the ally's turn starts.
- "Shore Up" is Claude's name; the owner left it open.

### Denial

Zones are ground: they catch allies the same as enemies (`power_budget.md` rule 3, "The ground"). That is how a Denial skill gives a status without being a stack payoff.

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Killing Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 3 | None | Zone size | Tiered, Area |
| Checkpoint | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 3 | None | Zone size | Tiered, Area |
| Watchful Guard | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self | None | Free opportunity attacks | Tiered |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Killing Ground | A 2x2 zone for 2 turns: a unit that ends its turn inside takes 1d4 and gets Slow I | 3x2 | 3x3 |
| Checkpoint | A 2x2 zone for 2 turns: a unit that dashes or leaps into it stops on the first tile of it | 3x2 | 3x3 |
| Watchful Guard | This round, your first opportunity attack costs nothing and can trigger up to 2 tiles away | First 2 | First 3 |

- **Checkpoint** may seldom fire: enemies rarely dash today.
- **Ground is now channeled** (`docs/combat/skill_design.md`, rule 8). Killing Ground and Checkpoint are zones that last 2 turns while the Sentinel acts freely. Open: make them channeled Ground skills (the Sentinel can only walk while they hold, durations in ticks), or keep them as Denial zones with damage only and no Slow I.
- **Watchful Guard** overlaps the Gatekeeper's Chain item and Sentinel Pike's free opportunity attack. Its AP saved counts toward the 1 AP a turn ceiling only if it comes from an item.

### Rules for all control skills

- They need a melee weapon, like every physical Warrior skill, but work the same with any of the four.
- A status that a zone gives follows the status rules: the same or a lower tier does nothing, a higher one replaces it.

---

## Part 2: Weapon skills

Each rolls the wielded weapon's own dice and bonus, uses its form and reads its condition. A die step up is +2 sides. The owner gave these without tiers; the tiers below are Claude's.

### Weapon strike

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Damage | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Reprisal | 2 | 2 (3 as a reaction) | 0 / 1 / 2 | 3 | 2 | Weapon's | Attack | Weapon dice | Damage | Tiered, Instant |
| Counter Cut | 1 | 2 (3 as a reaction) | 0 / 1 / 2 | 2 | 1 | Weapon's | Attack | Weapon dice | The bonus for standing still | Tiered, Instant |
| Bastion Blow | 2 | 2 | 0 / 1 / 2 | 2 | 2 | Weapon's | Attack | Weapon dice | Armor restored, at most | Tiered |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Reprisal | When an enemy hits an ally within your weapon's reach, strike it for weapon dice | One step up | Two steps up |
| Counter Cut | Hit an enemy that just hit you in melee. +25% if you haven't moved this turn | +35% | +50% |
| Bastion Blow | You restore Armor equal to half the damage dealt, at most 6 | At most 8 | At most 10 |

---

## Part 3: Stack payoffs

Each spends every Armor Shred stack on a target that survives; the stack table says what that buys. The tier raises the damage, never the status. Challenge (Part 1) is the fourth payoff.

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Damage | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Hamstring | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 1 | Attack | 1d4 / 1d6 / 1d8 | Damage | Tiered |
| Pin Down | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 1 | Attack (CON) | Weapon dice, one step down / weapon dice / one step up | Damage | Tiered |
| Taunting Blow | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Weapon's | Attack | Weapon dice, one step down / weapon dice / one step up | Damage | Tiered |

### What the stacks buy

| Skill | 1 or 2 stacks | 3 or 4 stacks | 5 stacks |
|---|---|---|---|
| Hamstring | Slow I | Slow II | Slow III |
| Pin Down | Restrained I | Restrained I for 2 turns | Stunned III |
| Taunting Blow | Challenged I | Challenged II | Challenged III |
| Challenge, each enemy in range | Nothing | Challenged II, spends 3 | Challenged II, spends 3 |

- **Hamstring takes the legs,** Pin Down holds the target for the party's hits, Taunting Blow makes it fight you, Challenge does that to a group.
- **Hamstring and the Vanguard's Haymaker both climb Slow I to III.** Haymaker also knocks the target back and costs 2 AP; Hamstring is the cheap 1 AP version.

---

## How the parts work together

| Skill | Pays off | Set up by |
|---|---|---|
| Counter Cut | Being attacked | Challenge, Taunting Blow |
| Reprisal | An ally being attacked | Shared Burden, Vigil, Guardian Leap |
| Hamstring, Pin Down, Taunting Blow, Challenge | Stacks | Any hits |
| The Vanguard's Lunge | Restrained I | Pin Down |
| Killing Ground, Checkpoint | Enemies standing or landing in them | The Vanguard's Chain Drag and Run Down, which drag enemies in |
| Bastion Blow | Your Armor running low | Shield Wall, Shared Burden, Challenge |

## Changes

**2026-11-08, owner's list:**
- **Challenge** became a stack payoff and an area: Challenged II on every enemy in range with 3 Shred.
- **Shield Wall** became an intercept: swap in and take a physical hit for an adjacent ally, once to 3 times. No more melee-proof tiles.
- **Shore Up** is new: Mending on up to 3 allies. **Guardian Leap** is new, the owner's ally Pounce: leap to an ally and give it Guarded.
- **Hamstring** climbs Slow I to III. **Taunting Blow** climbs Challenged I to III.
- **Forbidden Tile** was cut.

**2026-11-08, first redo:**
- Impairment is retired. Hamstring and Taunting Blow became stack payoffs; Pin Down joined them.
- Killing Ground became ground: it catches allies too. Its Slowed became Slow I.
- Every skill is tiered, each raising one number.

**Cooldowns:** the 16 average 2.25, under the 2.3 that `energy_economy_test` allows.

## Not in the list

Named in the 2026-11-07 draft but never given: Seal Strike, Pinned Prey, Interpose, Hold the Door. The game's Sentinel skills not in the list: Anchor Smash, Stagger, Punish, Take the Place, Brace, Shove, Duelist's Arena.

## Checks before building

- **Reaction triggers:** Reprisal, Counter Cut, Shield Wall and Vigil fire when an enemy attacks or hits. Today a reaction window opens only when a hit leaves a unit at 3 or more stacks. They need a new trigger.
- **Defensive Instant:** the set must keep one (enemies use it as a reaction). Brace was the defensive one and is not in the list.
- **Shield Wall and Shared Burden together** could take nearly every hit meant for one ally. Each is fine alone; check the pair in `combat_preview`.
- **New code:** damage redirect (Shared Burden), intercept and swap (Shield Wall), a move triggered by an enemy's attack (Vigil), zones as ground (Killing Ground, Checkpoint), an area payoff that needs stacks (Challenge), a stack table per payoff, and the statuses in `docs/backlog/statuses.md`.
