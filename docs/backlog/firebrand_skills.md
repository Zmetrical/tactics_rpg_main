# Backlog: Firebrand skills

Ideas gathered with the owner on 2026-11-09, from 60 proposals in two rounds of 30, run with `docs/prompts/skill_ideas_firebrand.txt`, after the Firebrand became radiance (`docs/decisions/combat/2026-11-09-firebrand-radiance.md`). **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Firebrand skills today are Flame Arc, Flash and Ember Lash (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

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
