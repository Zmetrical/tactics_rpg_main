# Backlog: Sentinel skills

Drafted with the owner on 2026-11-07, from another AI's answer to the Sentinel prompt, and redone on 2026-11-08 to the rules in `docs/combat/skill_design.md`, rule 7, following `docs/backlog/vanguard_skills.md`. **Not built, and not complete:** only part of the draft was pasted. The game's Sentinel skills today are in `docs/combat/skill_design.md`, "Skills in the game". The skill ideas are the draft's; the tiers, numbers and the changes the rules forced are Claude's proposal, to be checked before building.

The rules this set follows:

- **Only stack payoffs put a status on an enemy.** The Sentinel's pins and taunts are now stack payoffs, its guards act on itself and its allies, and its zones are ground, which catches both sides.
- **A skill does what its idea says, and no more.**
- **A tier upgrades one thing,** named in each row's "Tiers raise". +1 Energy a tier; a weapon strike's Base costs 0 and earns a pip.

The Sentinel: guard and deny. It holds a tile, protects allies, pins enemies where they stand, and punishes them for coming close or leaving. Profile: primary Guard and Stack payoff; secondary Denial, Weapon strike (answering hits) and Restore; rare Displacement and Mobility.

15 skills, all tiered: 4 Guard, 1 Restore, 4 Denial, 3 weapon skills and 3 stack payoffs. The full list of this draft.

Each one does something different:

| Does | Skill |
|---|---|
| Makes enemies near you hit others less | Challenge |
| Takes half an ally's damage | Shared Burden |
| Keeps melee off the allies behind you | Shield Wall |
| Steps to an ally when it is attacked | Vigil |
| Refills Armor around you | Hold Fast |
| Stops whoever walks onto a tile | Forbidden Tile |
| Hurts whoever stays in a zone | Killing Ground |
| Stops dashes and leaps into a zone | Checkpoint |
| Makes your opportunity attacks free and longer | Watchful Guard |
| Answers a hit on an ally | Reprisal |
| Answers a hit on you | Counter Cut |
| Trades a hit for your Armor | Bastion Blow |
| Cuts the legs, cheaply | Hamstring |
| Holds the target down | Pin Down |
| Makes the target fight you | Taunting Blow |

---

## Part 1: Control skills

Each costs 1 AP. They deal no damage, except Killing Ground's fixed 1d4.

### Guard

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Challenge | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Self, radius 1 / 2 / 3 | None | Radius | Tiered |
| Shared Burden | 2 | 1 | 1 / 2 / 3 | 2 | 2 | An ally within 2 / 3 / 4 | None | Range | Tiered |
| Shield Wall | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | None | Tiles covered | Tiered |
| Vigil | 1 | 1 | 1 / 2 / 3 | 2 | 1 | An ally within 4 | None | Step reach | Tiered, Hybrid (Mobility) |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Challenge | Until your next turn, enemies within 1 tile of you deal 25% less to anyone but you, and favour you as a target | Within 2 tiles | Within 3 tiles |
| Shared Burden | Until your next turn, you take half of any damage dealt to an ally within 2 tiles | Within 3 tiles | Within 4 tiles |
| Shield Wall | Until your next turn, an ally on the tile directly behind you can't be targeted by melee attacks | The 2 tiles behind you in a line | 3 tiles |
| Vigil | Mark an ally. Until your next turn, when it is attacked you may step next to it as a free move, up to 2 tiles | Up to 3 tiles | Up to 4 tiles |

- **Challenge no longer puts Challenged on an enemy:** it is a positive status on you, an aura. Taunting Blow is the skill that puts Challenged on (Part 3). One Challenge at a time.
- **Shield Wall** is strong: melee can't reach those allies at all. Check it against the 40% damage-cut ceiling's intent (`docs/direction/power_budget.md` rule 2).

### Restore

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Hold Fast | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self, radius 1 | None | Armor restored | Tiered |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Hold Fast | You and each ally next to you restore 1d6 Armor, up to max. You can't walk this turn | 1d8 | 1d10 |

### Denial

Zones are ground: they catch allies the same as enemies (`power_budget.md` rule 3, "The ground"). That is how a Denial skill gives a status without being a stack payoff.

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|
| Forbidden Tile | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 3 | None | Tiles | Tiered |
| Killing Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 3 | None | Zone size | Tiered, Area |
| Checkpoint | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 3 | None | Zone size | Tiered, Area |
| Watchful Guard | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self | None | Free opportunity attacks | Tiered |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Forbidden Tile | One tile, until your next turn: a unit that walks onto it ends its move and is Restrained for 1 turn | 2 tiles in a line | 3 tiles in a line |
| Killing Ground | A 2x2 zone for 2 turns: a unit that ends its turn inside takes 1d4 and gets Slow I | 3x2 | 3x3 |
| Checkpoint | A 2x2 zone for 2 turns: a unit that dashes or leaps into it stops on the first tile of it | 3x2 | 3x3 |
| Watchful Guard | This round, your first opportunity attack costs nothing and can trigger up to 2 tiles away | First 2 | First 3 |

- **Checkpoint** may seldom fire: enemies rarely dash today.
- **Watchful Guard** overlaps the Gatekeeper's Chain item and Sentinel Pike's free opportunity attack. Its AP saved counts toward the 1 AP a turn ceiling only if it comes from an item.

### Rules for all control skills

- They need a melee weapon, like every physical Warrior skill, but work the same with any of the four.
- A status that a zone gives follows the status rules: the same or a lower tier does nothing, a higher one replaces it.

---

## Part 2: Weapon skills

Each rolls the wielded weapon's own dice and bonus, uses its form and reads its condition. A die step up is +2 sides.

### Weapon strike

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Damage | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Reprisal | 2 | 2 (3 as a reaction) | 0 / 1 / 2 | 3 | 2 | Weapon's | Attack | Weapon dice | Damage | Tiered, Instant |
| Counter Cut | 1 | 2 (3 as a reaction) | 0 / 1 / 2 | 2 | 1 | Weapon's | Attack | Weapon dice | The bonus for standing still | Tiered, Instant |
| Bastion Blow | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Weapon's | Attack | Weapon dice | Armor restored, at most | Tiered, Hybrid (Restore) |

| Skill | Base | Tier 2 | Tier 3 |
|---|---|---|---|
| Reprisal | When an enemy hits an ally within your weapon's reach, strike it for weapon dice | One step up | Two steps up |
| Counter Cut | Hit an enemy that just hit you in melee. +25% if you haven't moved this turn | +35% | +50% |
| Bastion Blow | You restore Armor equal to half the damage dealt, at most 6 | At most 8 | At most 10 |

Bastion Blow is a hybrid, so its Base costs 1 Energy and earns none.

---

## Part 3: Stack payoffs

The only Sentinel skills that put a status on an enemy. Each spends every Armor Shred stack on a target that survives; the stack table says what that buys. The tier raises the damage, never the status.

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Damage | Tiers raise | Tags |
|---|---|---|---|---|---|---|---|---|---|---|
| Hamstring | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 1 | Attack | 1d4 / 1d6 / 1d8 | Damage | Tiered |
| Pin Down | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 1 | Attack (CON) | Weapon dice, one step down / weapon dice / one step up | Damage | Tiered |
| Taunting Blow | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Weapon's | Attack | Weapon dice, one step down / weapon dice / one step up | Damage | Tiered |

### What the stacks buy

| Skill | 1 or 2 stacks | 3 or 4 stacks | 5 stacks |
|---|---|---|---|
| Hamstring | Restrained | Slow II | Slow III |
| Pin Down | Restrained | Restrained for 2 turns | Stunned |
| Taunting Blow | Challenged | Challenged | Challenged |

- **Hamstring is the cheap one:** 1 AP and small damage. It takes the legs away.
- **Pin Down is the committed one:** 2 AP and weapon dice. It holds the target down for the party, and at 5 stacks it Stuns.
- **Taunting Blow** puts Challenged on until the end of the target's next turn: it deals 25% less to anyone but you, and favours you as a target. Any stack count buys the same, so spend it on a target with few stacks.

---

## How the parts work together

| Skill | Pays off | Set up by |
|---|---|---|
| Counter Cut | Being attacked | Challenge, Taunting Blow |
| Reprisal | An ally being attacked | Shared Burden, Shield Wall pushing attacks onto others |
| Hamstring, Pin Down | Stacks | Any hits |
| The Vanguard's Lunge | Restrained | Hamstring, Pin Down, Forbidden Tile |
| Forbidden Tile, Killing Ground | Enemies walking or standing on them | The Vanguard's Chain Drag and Run Down, which drag enemies in |
| Bastion Blow | Your Armor running low | Shared Burden, Challenge |

## Changes from the draft (2026-11-08)

- **Impairment is retired.** Hamstring and Taunting Blow became stack payoffs; Pin Down joined them.
- **Challenge became an aura on you:** it no longer puts Challenged on an enemy. Its draft note, "Tier 3 turns it into crowd control", is gone: its tiers raise only the radius.
- **Hamstring** gives Restrained only with stacks, so it no longer sets up Lunge for free.
- **Forbidden Tile and Killing Ground became ground:** they catch allies too. Killing Ground's Slowed became Slow I.
- **Every skill is tiered,** each raising one number.
- **Cooldowns:** the 15 average 2.27, under the 2.3 that `energy_economy_test` allows. Shared Burden, Shield Wall, Checkpoint and Pin Down are 2 for that.

## Missing from the paste

Named in the draft but not given: **Seal Strike**, **Pinned Prey**, **Interpose**, **Hold the Door**. Not mentioned at all: Anchor Smash, Stagger, Punish, Take the Place, Brace, Shove, Duelist's Arena. Under rule 7, Pinned Prey (a hit against Restrained) would be a weapon strike that reads the status, and Stagger's SPD cut would need to be a stack payoff.

## Checks before building

- **Reaction triggers:** Reprisal and Counter Cut fire "when an enemy hits an ally" or "hits you". Today a reaction window opens only when a hit leaves a unit at 3 or more stacks. They need a new trigger, or must wait for a window.
- **Two zones:** Killing Ground and Checkpoint are both Denial zones. They do different jobs (ending a turn inside, against dashing in), so both stay.
- **Defensive Instant:** the set must keep one (enemies use it as a reaction). Brace was the defensive one and is not in the paste.
- **Challenge on the player's units:** "favour you as a target" steers the AI only, so an enemy Sentinel's Challenge gives the player its 25% cut and nothing else.
- **New code:** an aura (Challenge), damage redirect (Shared Burden), melee-proof tiles (Shield Wall), a move triggered by an enemy's attack (Vigil), zones as ground (Forbidden Tile, Killing Ground, Checkpoint), a stack table per payoff, Slow I to III.
