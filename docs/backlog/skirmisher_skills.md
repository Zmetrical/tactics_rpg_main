# Backlog: Skirmisher skills

Ideas gathered with the owner on 2026-11-08: Claude's proposals, an AI brainstorm run with `docs/prompts/skill_ideas_skirmisher.txt`, and the Assassin ideas that fit the Skirmisher better (`docs/backlog/assassin_skills.md`). **Built 2026-11-11, all 15,** to the tiered proposal below, which the owner approved (`docs/decisions/combat/2026-11-11-skirmisher-skills.md`). The game's Skirmisher skills today are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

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

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 15 ideas, to `docs/combat/skill_design.md` rule 7: only stack payoffs put a status on, a skill does what its idea says, and a tier raises one number (+1 Energy a tier; a weapon strike's Base costs 0 and earns a pip). "Weapon" dice are the wielded weapon's. Skills that name no weapon take any Light weapon (Dagger, Bow, Crossbow) or a Sword.

**Stride** is the tiles a unit has walked this turn; **Spread** the different enemies it has hit this turn.

| Skill | Category | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Flowing Cut | Weapon strike, Mobility | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | Attack | Weapon dice, then walk up to 2 tiles free, with no opportunity attacks this turn | 3 tiles | 4 tiles | Tiles |
| Tumble | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self | None | Walk up to 2 tiles free, with no opportunity attacks this turn | 3 tiles | 4 tiles | Tiles |
| Nick | Weapon strike | 1 | 1 | 0 / 1 / 2 | 1 | 1 | Weapon | Attack | Half the weapon dice; a hit adds 1 Armor Shred | 60% | 70% | Damage share |
| Pinwheel | Weapon strike, Area | 2 | 2 | 0 / 1 / 2 | 2 | 2 | Self, radius 1 | Attack, each enemy | Every enemy next to you, for 60% of weapon dice | 70% | 80% | Damage share |
| Needle Rain | Weapon strike, Charged, Area | 2 | 2 | 0 / 1 / 2 | 3 | 2 | 6, radius 1 | DEX save, each | Bow. Lands after 4 ticks: weapon dice two steps down, and 1 Armor Shred on each unit it hits | One step down | Weapon dice | Damage |
| Ricochet Shot | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | Attack | Bow or Crossbow. Hits the target, then the nearest other enemy within 3 for 50% | 65% | 80% | The second hit's share |
| Running Shot | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | Attack | Weapon dice. Advantage if your Stride is 3 or more | Stride 2 | Stride 1 | Stride needed (lower) |
| Build Speed | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | Attack | Weapon dice, +1 for each tile of Stride, at most +3 | At most +4 | At most +5 | The most it adds |
| Moving Target | Guard | 1 | 1 | 1 / 2 / 3 | 3 | 1 | Self | None | If your Stride is 3 or more, you are Elusive through your next turn | Stride 2 | Stride 1 | Stride needed (lower) |
| Change of Prey | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | 2 | Weapon | Attack | Weapon dice. If the target is an enemy you haven't hit this turn, 1 AP back, once a turn | One step up | Two steps up | Damage |
| Keep the Beat | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Self | None | If your Spread is 2 or more, your next turn comes 10 ticks sooner | Your next 2 turns | Your next 3 turns | Turns |
| Call the Cue | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | 2 | An ally within 4 / 6 / 8 | None | The ally's next turn comes 10 ticks sooner | Ally within 6 | Within 8 | Range |
| Harry | Stack payoff, Area | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Self, radius 1 / 2 / 3 | None | Each enemy in range spends every Armor Shred: Slow I at 1-2, Slow II at 3 or more. Never tier 3 | Radius 2 | Radius 3 | Radius |
| Knock the Wind Out | Stack payoff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Weapon | Attack | Weapon dice one step down. Spends every Armor Shred: Winded I at 1-2, Winded II at 3 or more | Weapon dice | One step up | Damage |
| Scatter Kick | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 1 | Attack | Push an adjacent enemy 1 tile, then step into the tile it left | 2 tiles | 3 tiles | Push |

- **Elusive** and **Winded I / II** are from `docs/backlog/statuses.md`: Elusive gives attacks against it Disadvantage through its next turn; Winded starts its next turn with 1 / 2 less AP.
- **Tick limit (owner, 2026-11-11):** Keep the Beat and Call the Cue bring one unit's turn at most 10 ticks sooner before its next turn, together. Their tiers were retiered to fit (owner, 2026-11-11): Keep the Beat's raise how many of your next turns come sooner, Call the Cue's its range.
- **Nick** adds 1 Shred on any hit, which keeps stacks alive cheaply (`docs/direction/power_budget.md` rule 3). Its cooldown of 1 keeps it to every other turn.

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
