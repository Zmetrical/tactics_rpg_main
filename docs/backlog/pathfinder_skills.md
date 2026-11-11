# Backlog: Pathfinder skills

Ideas gathered with the owner on 2026-11-08: Claude's proposals the owner kept, an AI brainstorm run with `docs/prompts/skill_ideas_pathfinder.txt`, and the Deadeye ideas that fit the Pathfinder better (`docs/backlog/deadeye_skills.md`). **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Pathfinder skills today are in `docs/combat/skill_list.md`; they are being replaced, and Briar Trap goes (no traps). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Pathfinder: mobility and peeling. It never stays in one place, and keeps enemies off its allies. Unlike the Windwalker, it moves itself and shoots enemies off its allies.

11 ideas, the full list after merging the duplicates.

| Skill | Category | Effect |
|---|---|---|
| Escape Route | Mobility | 1 AP: move to any tile of your Trail, however far |
| Overtake | Mobility | Walk past an enemy that is Closing In and stop between it and the ally, with no opportunity attack from it |
| Tether | Mobility | Tether yourself to an ally. Until your next turn, when it walks, you may walk the same number of tiles, up to 3, for free |
| Trail Runner | Buff | Until your next turn, allies walking on your Trail spend half AP for those tiles |
| Lend an Eye | Buff | An ally gains Long Eye |
| Drive Back | Displacement | Shoot an enemy next to an ally: it is pushed 1 tile directly away from that ally |
| Interdict Shot | Weapon strike, Instant | When an enemy is Closing In on an ally, shoot it before it can attack. It still rolls to hit |
| Disengage Volley | Weapon strike | Shoot every enemy next to one ally, each for half damage |
| Hound | Weapon strike | One damage step up against an enemy that walked 3 or more tiles since your last turn |
| Intercept | Guard, Instant | When an ally you can see is targeted by a ranged attack, you shoot the projectile down and the attack deals less damage |
| Spooking Shot | Stack payoff | Spends Armor Shred: 1-2 stacks Spooked I, 3-4 Spooked II, 5 Spooked III |

- **Trail** is the tiles the Pathfinder walked this turn, until its next turn. It does nothing on its own; Escape Route and Trail Runner read it.

## Balanced before adding (2026-11-08)

| Idea | Was | Now | Why |
|---|---|---|---|
| Lend an Eye (Long Eye) | The ally's ranged attacks from maximum range have Advantage, whatever its weapon, on top of its own | The ally's Bow or Crossbow uses the maximum-range condition in place of its own | On top, it hands out a second Advantage condition |
| Trail | Two meanings: allies on it draw no opportunity attacks, or walking on it costs no AP for either side | Just the tiles walked; the skills that read it say what it does | One mechanic, one meaning |

## Merged or cut (2026-11-08)

| Idea | Went to | Why |
|---|---|---|
| Vantage Shift | Cut | A plain leap; Escape Route and Overtake move with a purpose |
| Recoil Shot | Cut | A third way to get away |
| Head Them Off | Overtake | Both put you in an incoming enemy's way |
| Lend Legs | Trail Runner | Both make allies move farther or cheaper |
| Covering Shot | Disengage Volley | Both hit enemies next to an ally |
| Held Breath | Cut | It only boosted Interdict Shot and Intercept |
| Overwatch | Interdict Shot | Both are reaction shots at an enemy coming in; Interdict follows an ally |
| Puncture | Cut | Armor-breaking is the Deadeye's Sunder Bolt |
| Hold Them Off | Drive Back | Both push an enemy away; Drive Back does it for an ally |
| Cut Them Off | Interdict Shot | Both shoot an enemy closing in on an ally |
| Running Shot (brainstorm) | Cut | The Skirmisher already has a Running Shot |
| Needling Shot | Cut | Challenged is the Sentinel's Taunting Blow |
| Rattling Shot (Fumbling) | Cut | Taking reactions away is the Assassin's Slip the Reflex and the Deadeye's Foul the Reflex |
| Flare Arrow (Dazzled) | Cut | Cutting the enemy's reach is the Deadeye's Suppressing Fire job |
| Second Wind | Cut | It made Energy from walking; Energy only comes from hitting (`docs/direction/power_budget.md` rule 3) |
| Stand-by | Cut | The game already pays for reactions with AP saved from the unit's own turn |
| Leashed, Flinching, Winded (brainstorm), Slipped, Long Opportunity | Cut | Leashed is Slow, Flinching is the cut Unsettled, Winded's name is the Skirmisher's, and no skill used Slipped or Long Opportunity |
| Momentum | Stride | Merged on the Skirmisher already |
| Borrowed AP, Rally Flag, Decoy, Cut Off, Steadied, Pathfinding | Cut | Their skills were cut |

## Open

- **Drive Back and Spooking Shot** both move an enemy away. Drive Back acts now; Spooking Shot spends stacks and moves it on its own turn. Drop Drive Back if the set runs long.
- **Tether** is close to the Sentinel's Vigil (step to an ally). Different archetypes, so it can stay, but it isn't unique.
- **Intercept's cut** counts toward the 40% damage-cut ceiling.
