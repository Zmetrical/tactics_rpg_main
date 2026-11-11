# Backlog: Windwalker skills

Ideas gathered with the owner on 2026-11-08 and 2026-11-09: Claude's proposals and two AI brainstorms run with `docs/prompts/skill_ideas_windwalker.txt`, cut to the best 15, plus the ideas the owner picked. **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Windwalker skill today is Gale Lance (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Windwalker: utility. It moves units with wind and hides them in smoke. Unlike the Pathfinder, it moves everyone else.

16 ideas, the full list after merging the duplicates.

| Skill | Category | Effect |
|---|---|---|
| Nudge | Displacement | Move any unit 1 tile in any direction. Costs Energy on an enemy |
| Slipstream | Displacement | Send an ally gliding in a straight line a long way, over units and ground |
| Gale Haul | Displacement | Pull an ally from far across the field to a free tile beside you, over units and ground |
| Gust Swap | Displacement | Two units in a straight line trade places, friend or foe. Costs Energy if an enemy is involved |
| Vortex Draw | Displacement | Every unit in a small area is pulled 1 tile toward its center, allies too. Costs Energy |
| Whirl | Displacement | Every unit within 1 tile of a target tile moves one step around it, clockwise. Positions and facings scramble together |
| Cinder Drive | Displacement | Slide an existing surface (fire, oil, water or smoke) a few tiles in one direction. It keeps its remaining ticks |
| Squall | Spell | Small damage to every unit in a 3x3, allies too, building Fracture on each |
| Sandblast | Spell | Magic damage that wears down Physical Armor instead of Magic Barrier |
| Gust Front | Spell, Charged | A 5-tile wall of wind sweeps forward 1 tile each Pulse for 3 Pulses, pushing everyone it passes 1 tile |
| Fogbank | Ground | Channel a short wall of thick smoke. Nothing can target through it |
| Drift Bank | Ground | Channel smoke that drifts 1 tile along the Wind Heading each round: a moving screen |
| Thermal | Ground | Channel a small patch where units count as standing one height higher |
| Wind Wall | Ground | Channel a wall 3 tiles long. Enemies can't walk through it; allies can. Ranged attacks through it have Disadvantage |
| Counter-Gust | Guard, Instant | Cancel one enemy push or pull aimed at an ally |
| Redirect | Tempo, Instant | Move the marked landing tile of an enemy's charged skill a couple of tiles. It lands there instead, allies included |

- **Nudge, Whirl, Cinder Drive and Wind Wall's Disadvantage** are the owner's picks (2026-11-09).
- **Wind Wall stops only enemies** (owner, 2026-11-09). It is an exception to "ground affects both sides" (`docs/combat/skill_design.md` rule 8, `docs/direction/power_budget.md` rule 3); the Disadvantage on ranged attacks still works both ways.
- **Cinder Drive moves a surface at once,** without channeling. It doesn't make one, so the channel rule for Ground skills doesn't apply.

## Merged or cut

| Idea | Went to | Why |
|---|---|---|
| Deflecting Screen | Wind Wall | The owner made it a channeled wall; Wind Wall was the same wall. Ranged attacks through it now have Disadvantage |
| Wind Ward | Wind Wall | Both blunt ranged attacks; the wall does it by where allies stand |
| Twin Gusts, Crosswind, Pry Loose | Nudge | Small pushes in a chosen direction |
| Tailwind Hand, Lift Off (Claude's), Swap Currents, Updraft Lift, Updraft (both) | Slipstream, Gust Swap, Thermal | The same moves |
| Gather | Vortex Draw | Both pull an area together |
| Calm Eye, Brace | Anchor | All make units unmovable; Brace is already a Warrior instant's name |
| Smoke Veil, Smoke Corridor, Smoke Ring | Fogbank, Drift Bank | The same smoke jobs |
| Borrowed Time | Borrowed Breath | The same trade |
| Lofted Strike, Sweep Aside, Clip the Wings, Whirl Down, Lift Off (payoff), Choke the Horizon, Dead Calm, Cross Wind | Unmoor | One payoff; Shortsighted and Dragging already exist or were cut |
| Borrowed Breath, Slip the Leash, Unmoor, Weathervane, Cloak of Mist, Anchor | Cut (owner, 2026-11-09) | Back on the bench. Fogbank, Drift Bank, Counter-Gust, Sandblast and Squall were added from the bench in their place |
| Stormcall, Squall Line | Cut | The Thunderer's and Tidecaller's jobs |
| Smoke Door | Cut | Moving itself is the Pathfinder's job |
| Second Wind, Hand Off | Cut | Energy without hitting, and a free AP |
| Veil, Stall Landing, Doldrums, Reorder | Cut | Veil is the Assassin's Unseen, Stall Landing is Snap Interrupt, and Doldrums and Reorder move turns at no cost to the caster |

## Open

- **7 of the 16 are Displacement.** That is the Windwalker's job, but check that each one gets picked in `combat_preview` once tiered.
- **Cinder Drive and Redirect** both shift something a few tiles, but different things: Cinder Drive moves a surface already on the ground, Redirect moves where an enemy's charged skill will land.
- **Drift Bank needs a Wind Heading:** one wind direction for the whole board, shown on it. Nothing in the set turns it yet.
- **Squall builds Fracture, but the set has no stack payoff.** It loads stacks for another unit's payoff, such as the Thunderer's.
- **Fogbank and Drift Bank** are both smoke makers: a fixed wall that blocks targeting, and a screen that moves. Keep both only if both get used.
- **Redirect** can drop an enemy's spell on its own allies. That is the point; the new landing tile shows on the board.
