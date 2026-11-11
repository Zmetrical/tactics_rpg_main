# Backlog: Windwalker skills

Ideas gathered with the owner on 2026-11-08 and 2026-11-09: Claude's proposals and two AI brainstorms run with `docs/prompts/skill_ideas_windwalker.txt`, cut to the best 15, plus the ideas the owner picked. **Built 2026-11-11, all 16,** to the tiered proposal below, which the owner approved, with five cooldowns lowered to keep the catalog's average under 2.3 (`docs/decisions/combat/2026-11-11-windwalker-skills.md`). The game's Windwalker skill today is Gale Lance (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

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

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 16 ideas, to `docs/combat/skill_design.md` rule 7: a skill does what its idea says and a tier raises one number (+1 Energy a tier). Magic: INT, a DEX save unless named. **"Costs Energy on an enemy"** means one more Energy when an enemy is moved, on top of the tier's. Ground skills channel (rule 8): the tier raises the duration.

| Skill | Category | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Nudge | Displacement | 1 | 1 | 0 / 1 / 2, +1 on an enemy | 1 | 1 | 3 | Move a unit 1 tile in a chosen direction | 2 tiles | 3 tiles | Tiles |
| Slipstream | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 3 | An ally glides up to 4 tiles in a straight line, over units and ground, to the last free tile | 6 tiles | 8 tiles | Glide |
| Gale Haul | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 6 / 8 / 10 | Pull an ally to a free tile beside you, over units and ground | Within 8 | Within 10 | Range |
| Gust Swap | Displacement | 2 | 1 | 1 / 2 / 3, +1 if an enemy is in it | 2 | 2 | 4 / 5 / 6 | The unit aimed at and the next unit behind it on the same straight line trade places | Within 5 | Within 6 | Range |
| Vortex Draw | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | Every unit within 1 of a tile is pulled 1 tile toward it, allies too | Radius 2 | Radius 3 | Radius |
| Whirl | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | Every unit next to a tile steps one place clockwise around it; facings turn with them | Two places | Three places | Places turned |
| Cinder Drive | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | Slide the joined surface (fire, oil, water or smoke) on a tile 2 tiles in a chosen direction, keeping its ticks | 3 tiles | 4 tiles | Slide |
| Squall | Spell, Area | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4, 3x3 | 1d4 and 1 Fracture to every unit in a 3x3, allies too | 1d6 | 1d8 | Damage |
| Sandblast | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d8 magic that wears down Physical Armor in place of Magic Barrier | 1d10 | 1d12 | Damage |
| Gust Front | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | 2 | A straight line | A 5-tile wall of wind beside you sweeps forward 1 tile each Pulse for 3 Pulses, pushing everyone it passes 1 tile, allies too | 4 Pulses | 5 Pulses | Pulses |
| Fogbank | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | Channel a 3-tile wall of thick smoke for 20 ticks: nothing can target through it | 30 ticks | 40 ticks | Duration |
| Drift Bank | Ground | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | Channel smoke on a tile and the 4 around it for 20 ticks; it drifts 1 tile along the Wind Heading each Pulse | 30 ticks | 40 ticks | Duration |
| Thermal | Ground | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | Channel a tile and the 4 around it for 20 ticks: units on it count as one height higher. Both sides | 30 ticks | 40 ticks | Duration |
| Wind Wall | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | Channel a 3-tile wall for 20 ticks: your enemies can't walk through it, allies can. Ranged attacks through it have Disadvantage, both ways | 30 ticks | 40 ticks | Duration |
| Counter-Gust | Guard, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Allies within 4 | Until your next turn, cancel the next enemy push or pull on an ally within 4 | The next 2 | The next 3 | Cancels |
| Redirect | Tempo, Instant | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 6 | Move the marked tile of an enemy's charged skill 2 tiles in a chosen direction; it lands there, on whoever stands there | 3 tiles | 4 tiles | Shift |

- **Walls** (Fogbank, Wind Wall) lie crosswise to the line from the caster to the aimed tile, centered on it.
- **Wind Heading** starts east on every board; nothing turns it yet (an open point).
- **Squall's Fracture** loads stacks for another unit's payoff: the set has none of its own.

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
