# Backlog: Skirmisher skills

Ideas gathered with the owner on 2026-11-08: Claude's proposals, an AI brainstorm run with `docs/prompts/skill_ideas_skirmisher.txt`, and the Assassin ideas that fit the Skirmisher better (`docs/backlog/assassin_skills.md`). **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Skirmisher skills today are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Skirmisher: hit-and-run. Cheap hits every turn, never standing still. Unlike the Assassin, it wears down whoever is near.

15 ideas, the full list after merging the duplicates.

| Skill | Category | Effect |
|---|---|---|
| Flowing Cut | Hybrid (Weapon strike, Mobility) | Strike, then walk up to 2 tiles with no opportunity attacks, with any weapon |
| Tumble | Mobility | Move up to 2 tiles with no opportunity attacks. Needs no hit first |
| Nick | Weapon strike | 1 AP: half the weapon dice, and builds a stack as a full hit would. Cheap and spreadable |
| Pinwheel | Weapon strike | A melee strike on every enemy next to you, each weaker than a normal hit. Builds Armor Shred across a cluster |
| Needle Rain | Weapon strike, Charged, Area | Bow. A 2x2 area lands a few ticks later: small damage, but a stack on everyone it hits |
| Ricochet Shot | Weapon strike | Bow or Crossbow. Hits the target, then the nearest other enemy for half |
| Running Shot | Weapon strike | Any weapon. Has Advantage if your Stride this turn is at least 3, so moving gives Advantage instead of the weapon's position |
| Build Speed | Weapon strike | +1 damage for each tile of Stride before attacking this turn, at most +3 |
| Moving Target | Guard | If your Stride this turn is at least 3, you gain Elusive |
| Change of Prey | Weapon strike | Gives back 1 AP if the target raises your Spread: an enemy you haven't hit yet this turn |
| Keep the Beat | Tempo | If your Spread this turn is at least 2, your next turn comes sooner by some ticks |
| Call the Cue | Tempo | Move an ally's next turn sooner by some ticks, so its payoff lands on your stacks before the enemy acts |
| Harry | Stack payoff, Area | Each enemy next to you spends its Shred: 1-2 stacks Slow I, 3 or more Slow II. Never tier 3 |
| Knock the Wind Out | Stack payoff | Spends Armor Shred for Winded: 1-2 stacks Winded I, 3 or more Winded II |
| Scatter Kick | Displacement | Push an adjacent enemy 1 tile and step into its tile |

## Merged or cut (2026-11-08)

| Idea | Went to | Why |
|---|---|---|
| Ricochet Bolt | Ricochet Shot | The same skill |
| Snap Volley | Cut | A third way to split one attack over several enemies |
| Sweep the Field | Harry | Same job; it also gave Slow III to a whole area, and an area never gives tier 3 |
| Nail Down | Cut | Its Pinned III is Slow III, which Hamstring already gives at 5 stacks |
| Running Cut | Running Shot | Advantage from walking, now for any weapon |
| Hit and Run | Flowing Cut, Tumble | Strike-then-leave is Flowing Cut; leaving freely is Tumble |
| Mend on the Move | Cut | A fourth Stride reward; Build Speed, Running Shot and Moving Target are enough |

## Open

- **Change of Prey** refunds 1 AP, like the Assassin's Exploit. Once per turn, so a unit can't chain it.
- **Keep the Beat and Call the Cue** move turns on the timeline. Put a limit on how many ticks one unit can gain in a round before building.
- **Nick** builds a full stack for half damage. Stacks reset when a unit isn't fed, so it keeps them alive cheaply: check it against `docs/direction/power_budget.md` rule 3.
