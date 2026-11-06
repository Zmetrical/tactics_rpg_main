# Backlog: Sentinel skills

Drafted with the owner on 2026-11-07, from another AI's answer to the Sentinel prompt. **Not built, and not complete:** only part of the answer was pasted. The game's Sentinel skills today are in `docs/combat/skill_design.md`, "Skills in the game". Categories and tags follow `docs/combat/skill_design.md`, "Skill categories".

The Sentinel: guard and deny. It holds a tile, protects allies, pins enemies where they stand, and punishes them for coming close or leaving. Profile: primary Guard and Impairment; secondary Denial, Weapon strike (answering hits) and Restore; rare Displacement and Mobility.

The draft's own notes:
- Challenge is the core of the archetype: cheap, scaling cleanly across tiers, and feeding Taunting Blow, Counter Cut, Reprisal and Seal Strike. Its Tier 3 turns it into crowd control with no damage.
- Hamstring into Pinned Prey is the cleanest setup and payoff, and it also feeds the Vanguard's Lunge. Pin Down fills a similar slot at a higher cost, so the two give a choice between cheap and committed.

---

## Part 1: Control skills (Energy, tiered)

Base 1 AP and 1 Energy, +1 Energy per tier, unless a row says otherwise. Names in *italics* are placeholders: the draft gave these only as a sentence.

### Guard

| Skill | Effect (from the draft) | Tags | Notes |
|---|---|---|---|
| *Shared Burden* | Until your next turn, you take half of any damage dealt to a chosen ally | Tiered? | A split, not a cut, like Guardian's Pledge. Needs new code: redirect from a skill |
| *Shield Wall* | Allies directly behind you can't be targeted by melee attacks until your next turn | | Strong: check it against the 40% damage-cut ceiling's intent (melee can't reach them at all). Needs new code |
| *Vigil* | Mark an ally. When it is attacked, you may step next to it as a free move | Hybrid (Mobility) | Needs new code: a move triggered by an enemy's attack |

### Impairment

| Skill | Effect (from the draft) | Tags | Notes |
|---|---|---|---|
| Hamstring | Deals 1d4, and the target is Restrained for 1 turn | | Moved here from the Vanguard. Sets up Pinned Prey and the Vanguard's Lunge. Today it is 1 AP, 0 Energy, cooldown 2, rank 1. As a control skill it would cost 1 Energy and could be tiered (for example Tier 3: Restrained for 2 turns), unless it stays a cheap rank 1 exception |

### Restore

| Skill | Effect (from the draft) | Tags | Notes |
|---|---|---|---|
| *Hold Fast* | You and each ally next to you gain 1d6 Armor. You can't move this turn | | Restores, so up to each unit's max. The no-move cost fits a Sentinel |

### Denial

| Skill | Rank | AP | Energy (Base / T2 / T3) | Cooldown | Memory | Range | Roll | Base | Tier 2 | Tier 3 | Question | Pairs with | Loses when |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Forbidden Tile | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 3 | None | One tile: an enemy entering it ends its move and is Restrained for 1 turn, until your next turn | 2 tiles | 3 tiles in a line | Which tile must they not touch? | The Vanguard's Chain Drag and Run Down, which drag enemies onto it | Enemies walk around it |

| Skill | Effect (from the draft) | Tags | Notes |
|---|---|---|---|
| *Killing Ground* | A 2x2 zone for 2 turns. Enemies that end their turn inside take damage and are Slowed | Area | A control skill may deal only a small fixed amount: 1d4. Needs new code: a zone |
| *Checkpoint* | A 2x2 zone for 2 turns. An enemy that dashes onto it (from a skill or anything) is interrupted | Area | Enemies rarely dash today, so it may seldom fire. Needs new code: a zone and an interrupt |
| *Watchful Guard* | This round, your opportunity attacks cost nothing and trigger up to 2 tiles away | | Overlaps the Gatekeeper's Chain item and Sentinel Pike's free opportunity attack. Its AP saved counts toward the 1 AP a turn ceiling only if it comes from an item |

---

## Part 2: Weapon skills (damage)

Each rolls the wielded weapon's own dice and bonus, uses its form and reads its condition.

### Weapon strike

| Status | Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Damage | Effect | Question | Pairs with | Loses when |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| New | Reprisal | Instant | 2 | 2 (3 as a reaction) | 0 | 3 | 2 | Weapon reach | Attack | Weapon dice | When an enemy hits an ally within your weapon's reach, strike it: {dmg} | Whom do I answer for? | Interpose, Hold the Door | You're out of reach, or have no AP for the reaction |
| Reworked | Counter Cut | Instant | 1 | 2 (3 as a reaction) | 0 | 2 | 1 | Weapon | Attack | Weapon dice | Hit an enemy that just hit you in melee: {dmg}; +25% if you haven't moved this turn | Do I hold still or move? | Answers; pays off Challenge | The attacker is ranged, or you moved |

### Hybrid (Weapon strike + Impairment)

| Status | Skill | Effect (from the draft) | Notes |
|---|---|---|---|
| New | Taunting Blow | A weapon hit that leaves the target Challenged until the end of its next turn | A hybrid pays both ways, so 1 Energy. It overlaps Challenge: Challenge is the ranged, no-damage version (range 3), Taunting Blow the melee one that also hits |

### Hybrid (Weapon strike + Restore)

| Status | Skill | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Damage | Effect | Question | Pairs with | Loses when |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| New | Bastion Blow | 2 | 2 | 1 | 2 | 2 | Weapon | Attack | Weapon dice | {dmg}; you restore Armor equal to half the damage dealt, at most 6 | Do I trade a hit for my Armor? | Interpose | The target has high Armor: small damage, small gain |

---

## Missing from the paste

Named in the draft but not given: **Challenge** (its tiers), **Seal Strike**, **Pinned Prey**, **Interpose**, **Hold the Door**, and the rest of **Pin Down**. Not mentioned at all: Anchor Smash, Stagger, Punish, Take the Place, Brace, Shove, Duelist's Arena.

## Checks before building

- **Reaction triggers:** Reprisal and Counter Cut fire "when an enemy hits an ally" or "hits you". Today a reaction window opens only when a hit leaves a unit at 3 or more stacks. They need a new trigger, or must wait for a window.
- **Two zones:** Killing Ground and Checkpoint are both 2x2 Denial zones for 2 turns. They do different jobs (ending a turn inside, against dashing in), so both can stay, but the uniqueness checklist should say so.
- **The uniqueness checklist** (what each control skill protects, pins, denies or answers) wasn't in the paste.
- **Cooldowns:** Reprisal and Forbidden Tile are cooldown 3; keep the rest at 2 to hold the catalog average under 2.3.
- **Defensive Instant:** the set must keep one (enemies use it as a reaction). Brace was the defensive one and is not in the paste.
