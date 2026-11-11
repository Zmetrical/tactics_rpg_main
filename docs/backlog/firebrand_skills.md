# Backlog: Firebrand skills

Ideas gathered with the owner on 2026-11-09, from 60 proposals in two rounds of 30, run with `docs/prompts/skill_ideas_firebrand.txt`, after the Firebrand became radiance (`docs/decisions/combat/2026-11-09-firebrand-radiance.md`). **Built 2026-11-11, all 18,** to the tiered proposal below, which the owner approved, with seven cooldowns trimmed for the catalog's 2.3 average (`docs/decisions/combat/2026-11-11-firebrand-skills.md`). The game's Firebrand skills today are Flame Arc, Flash and Ember Lash (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Firebrand: the radiant battlemage. It stands in the fight, glowing: sun and light, not fire. Glare blinds enemies that face it, heat flashes burn around it, and its light clears smoke. Unlike the Pyromancer, it is light around itself, up close.

**How it plays:** its spells have Advantage against enemies facing it, so every enemy chooses between facing the Firebrand (and its glare) or turning away (and showing its back to the party). It channels a Halo of light around itself and strikes from it with Bound skills. Light doesn't burn allies, but allies facing it are blinded.

18 ideas, the full list. Flash stays as it is.

| Skill | Tags | Effect |
|---|---|---|
| Halo | Ground | Channel light on the tiles within 1 of you; it moves as you walk. Nobody inside can be Obscured |
| Lighthouse | Ground | Channel a beam of light 5 tiles long from you in one direction; turn it 90 degrees once each turn. Nobody in it can be Obscured |
| Corona Lash | Spell, Bound | A ray from a tile of your light hits a unit within 2 of it |
| Solar Flare | Spell, Bound | Every enemy in your light that is facing you is hit |
| Glint | Spell, Bound, Instant | When an enemy in your light turns to face you, it takes a small hit |
| Glare | Spell | A beam at one enemy. Against a target facing you it has Advantage, like all your light |
| Noon Beam | Spell, Charged | A line from you that lands 4 ticks later, hitting every unit on it; those facing you take one step more |
| Eclipse | Spell, Charged | The biggest hit in the kit: 8 ticks later, every enemy within 3 that is facing you is hit |
| Dazzle Turn | Displacement | Every enemy within 2 turns to face you. Sets up your glare, and their backs for your allies |
| Moth to Flame | Displacement | Pull an enemy that is facing you 2 tiles toward you |
| Afterimage | Mobility | Step 2 tiles; enemies facing your old tile keep facing it |
| Dispel the Shadows | Spell | Clears the smoke in a 3x3, and ends Obscured I and Concealed on everyone in it |
| Shaded Eyes | Buff | Allies within 2 can't be blinded by your light, through your next turn |
| Radiant Ward | Guard | Until your next turn, melee attacks against you from an enemy facing you have Disadvantage |
| Pincer Light | Buff | Until your next turn, allies' hits from behind an enemy that is facing you are one step up |
| Warm Glow | Restore | Until your next turn, you restore 1 HP at your turn start for each enemy facing you |
| Transfix | Stack payoff | Spends Fracture: 1-2 stacks Transfixed I, 3-4 Transfixed II, 5 Transfixed III |
| Overexposure | Stack payoff | Spends Fracture: 1-2 stacks Washed Out I, 3 or more Washed Out II |

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 18 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). Bound skills work from the Firebrand's own light, at normal AP. Magic: INT, a DEX save unless named.

**Facing:** a unit faces the Firebrand when the Firebrand stands in the half of the board in front of it. **Glare** (the radiance record's proposal): the Firebrand's spells meet their condition (Advantage, or the target saves at Disadvantage) against a target facing it, in place of Cinder's ground. **Light doesn't burn allies:** the Firebrand's spells skip its allies, and an ally in the area that faces the Firebrand is **Blinded**: its attacks have Disadvantage until it turns. **Light** ground: nobody on it is Obscured or Concealed.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Halo | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | Self | Channel light on your tile and the 4 around it for 20 ticks; it moves with you | 30 ticks | 40 ticks | Duration |
| Lighthouse | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | A direction | Channel a 5-tile beam from you for 20 ticks; at each of your turn starts it turns 90 degrees clockwise | 30 ticks | 40 ticks | Duration |
| Corona Lash | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 2 from your light | 1d8 to a unit | 1d10 | 1d12 | Damage |
| Solar Flare | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Your light | 1d8 to every enemy in your light that faces you | 1d10 | 1d12 | Damage |
| Glint | Spell, Bound, Instant | 1 | 1 (2 as a reaction) | 1 / 2 / 3 | 2 | 1 | Your light | When an enemy in your light turns to face you, it takes 1d4 (asked, like an opportunity attack) | 1d6 | 1d8 | Damage |
| Glare | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d10 to one enemy | 1d12 | 2d8 | Damage |
| Noon Beam | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 2 | 2 | A 5-tile line | Lands 4 ticks later: 1d10 to every unit on the line; those facing you take it one die step up | 1d12 | 2d8 | Damage |
| Eclipse | Spell, Charged | 2 | 2 | 2 / 3 / 4 | 4 | 3 | Self, radius 3 | Lands 8 ticks later: 3d8 to every enemy within 3 of where you cast it that faces you | 3d10 | 3d12 | Damage |
| Dazzle Turn | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self, radius 2 | Every enemy within 2 turns to face you | Radius 3 | Radius 4 | Radius |
| Moth to Flame | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | Pull an enemy that faces you 2 tiles toward you | 3 tiles | 4 tiles | Pull |
| Afterimage | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 2 / 3 / 4 | Dart to a free tile; enemies facing your old tile keep facing it | Within 3 | Within 4 | Range |
| Dispel the Shadows | Spell | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4, 3x3 | Clears the smoke in a 3x3 and ends Obscured I and Concealed on everyone in it | 5x5 | 7x7 | Area |
| Shaded Eyes | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self, radius 2 | Allies within 2 can't be Blinded by your light, through your next turn | Radius 3 | Radius 4 | Radius |
| Radiant Ward | Guard | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | Until your next turn, the next melee attack on you from an enemy facing you has Disadvantage | The next 2 | The next 3 | Attacks |
| Pincer Light | Buff | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | Until your next turn, allies' hits from behind an enemy that faces you are one die step up | Two steps | Three steps | Steps |
| Warm Glow | Restore | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self | At your next turn start, restore 1 HP for each enemy facing you | 2 HP each | 3 HP each | HP |
| Transfix | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Transfixed I / II / III at 1-2 / 3-4 / 5 | 1d8 | 1d10 | Damage |
| Overexposure | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Washed Out I at 1-2, Washed Out II at 3 or more | 1d8 | 1d10 | Damage |

- **Statuses** (`docs/backlog/statuses.md`): Transfixed I (it turns to face the Firebrand at its turn start), II (and can't turn away that turn), III (loses its next turn; a boss gets II); Washed Out I (no Advantage from position: weapon conditions, behind, height), II (no Advantage at all); Shaded Eyes; Blinded.
- **Lighthouse** turns by itself, so enemies can read where it will point next. Steering it would need a new action.

## The Firebrand's skills today

| Skill | Becomes |
|---|---|
| Flash | Stays |
| Flame Arc | Reworked as light, or replaced: Solar Flare does its "hit everyone around me" job |
| Ember Lash | Moves to the Pyromancer: it is fire |

## Improved from the first round (2026-11-09)

| Out | In | Why |
|---|---|---|
| Sunburn | Overexposure | Damage over time is the Pyromancer's job now; taking enemies' Advantage away is new |
| Sunspot | Lighthouse | Light at range, but a beam you sweep each turn, not a patch |
| Beacon | Pincer Light | Uses the core choice: an enemy facing you shows its back to your allies |
| (added) | Warm Glow | The battlemage had no way to last in the fight; it heals from the enemies it glares at |

## Bench

Sunspot, Beacon, Sunburn, Blinding Guard (enemies facing you attack allies with Disadvantage), Searing Gaze, Evening Glow, Solar Wind, Spotlight, Afterglow, Sunset Retreat, Mirror Ally, Dawn Cut, Sunburst (enemies within 1; allies facing you are blinded), Heat Flash (hit and push adjacent enemies), Radiant Riposte, Heat Shimmer, Prism, Lens (an ally's next ranged attack counts as from higher ground), Sear (a staff hit that earns Energy), Backheat (hits the backs of enemies within 1).

## Open

- **The facing condition** needs code: today Advantage comes from each school's ground (`Weapons.SCHOOL_GROUND`), not per archetype.
- **Blinding allies:** what "blinded" means for an ally facing the Firebrand. Proposed: its attacks have Disadvantage until it turns away. Shaded Eyes is the answer.
- **Dazzle Turn and Transfix** both control facing. Dazzle Turn turns enemies now; Transfix holds them on their own turn. Keep both only if both get used.
- **Halo and Lighthouse** both make light; one moves with you, one is a beam you aim.
