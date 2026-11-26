# Backlog: Windwalker skills

Ideas gathered with the owner on 2026-11-08 and 2026-11-09: Claude's proposals and two AI brainstorms run with `docs/prompts/skill_ideas_windwalker.txt`, cut to the best 15, plus the ideas the owner picked. **Built 2026-11-11, all 16,** to the tiered proposal below, which the owner approved, with five cooldowns lowered to keep the catalog's average under 2.3 (`docs/decisions/combat/2026-11-11-windwalker-skills.md`). The kit was replaced on 2026-11-14 ("Rework" below); the list after it is the old kit. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Windwalker: utility. It moves units with wind and hides them in smoke. Unlike the Pathfinder, it moves everyone else.

## Rework (owner, 2026-11-14): storms and Bound skills

**Built 2026-11-14, all 24,** to the numbers below, which the owner approved (`docs/decisions/combat/2026-11-14-windwalker-rework.md`, `scripts/tests/windwalker_skills_test.gd`). The owner replaced the kit with this list on 2026-11-14.

**The Windwalker after the rework:** it plants storms that move on their own, on the tick timeline, and changes them with Bound skills: what they leave on their tiles (Field), what they do to units (Effect) and how they travel (Motion). It still moves single units by hand, and it buffs allies and slows enemy ranged attacks with wind statuses.

**Owner's answers of 2026-11-14:**

- **Process:** this proposal first, then the build. Built to it the same day.
- **Hedge Mage:** uses Rolling Gust in place of Sandblast.
- **Bound skills** pick any Windwalker's storm on the board (the caster's or an ally Windwalker's), never an enemy's.
- **Hurricane doesn't pull.** It grows and hits. Counterspin flips Cage's pull, Convergence's push and the turn of Orbit and Orbit Guard.

**Kept from the old kit:** Nudge, Gale Haul, Whirl and Gust Front, unchanged. Wind Wall and Drift Bank keep their names but become Bound skills on a storm. **Cut:** Slipstream, Gust Swap, Vortex Draw, Cinder Drive, Squall, Sandblast, Fogbank, Thermal, Counter-Gust and Redirect. With them go the grounds no skill uses any more: thick smoke, Thermal, the old Wind Wall ground and the Wind Heading. 24 skills.

### Words used below

- **A storm** is any wind object a Windwalker skill puts on the board: Hurricane, Tornado, Convergence's two lines, Rolling Gust, Fan Gale's gusts, Orbit Guard and Gust Front. It shows on the board and on the tick timeline.
- **A moving storm** is every storm except the Hurricane, which stays where it is planted.
- **Its tiles** are the tiles a storm stands on now. **The tiles it crosses** are every tile it has stood on.
- **A Pulse** is 10 ticks (`Tuning.PULSE_TICKS`). The owner's "every 4 ticks" stays 4 ticks.
- **Allies too:** every storm that hits hits both sides, as the owner's text says for Hurricane and Orbit Guard.

### New and changed skills, the full list

A tier raises one number (+1 Energy a tier), to `docs/combat/skill_design.md` rule 7. Magic: INT, a DEX save. Bound skills: 1 AP, aimed at a storm within the range given, and they last for the rest of that storm's life unless the row says otherwise.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Nudge | Displacement | 1 | 1 | 0 / 1 / 2, +1 on an enemy | 1 | 1 | 3 | Move a unit 1 tile in the direction you pick | 2 tiles | 3 tiles | Tiles |
| Gale Haul | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 6 / 8 / 10 | Pull an ally to a free tile beside you, over units and ground | Within 8 | Within 10 | Range |
| Whirl | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | Every unit next to a tile steps one place clockwise around it; facings turn with them | Two places | Three places | Places turned |
| Hurricane | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 5 | Plant a storm on a tile for 12 ticks. At +4, +8 and +12 ticks it grows one ring (up to radius 2) and hits every unit inside for 1d4, allies too | 1d6 | 1d8 | Damage |
| Tornado | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 4 | Plant a tornado on a tile and the 4 around it, then pick its direction. Every 4 ticks, 4 times, it steps 1 tile and hits every unit it moves over for 1d6, allies too | 1d8 | 1d10 | Damage |
| Convergence | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 6 | Two lines of wind leave you at +30° and -30° and meet on the tile after 3 ticks. Every unit within 1 of it is pushed 3 tiles away from it | 4 tiles | 5 tiles | Push |
| Rolling Gust | Spell, Storm | 1 | 2 | 1 / 2 / 3 | 2 | 1 | A line of 6 | A gust leaves you the way you pick and moves 1 tile each Pulse for 6 tiles. Each unit it meets takes 1d6 once and is nudged 1 tile on | 1d8 | 1d10 | Damage |
| Fan Gale | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Lines of 4 | Three gusts leave you at -45°, 0° and +45° and move 1 tile each Pulse for 4 tiles. Each unit a gust meets takes 1d4 once | 1d6 | 1d8 | Damage |
| Orbit Guard | Spell, Storm | 1 | 1 | 1 / 2 / 3 | 2 | 1 | You | A gust circles you on the 8 tiles beside you, 1 tile each Pulse for 3 Pulses, moving with you. It hits every unit it steps onto for 1d6, allies too | 1d8 | 1d10 | Damage |
| Gust Front | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | 2 | A straight line | A 5-tile line of wind beside you sweeps 1 tile each Pulse, pushing everyone it passes 1 tile, allies too | 4 Pulses | 5 Pulses | Pulses |
| Return Gust | Guard, Reaction | 2 | 2 as a reaction | 1 / 2 / 3 | 3 | 2 | You | When an enemy ranged attack targets you (asked, like an opportunity attack): you take none of it, and the attacker takes half its damage | Three quarters | All of it | Share returned |
| Wind Wall | Bound, Field | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A storm within 6 | The storm stands up into a 3-tile wall across its way, where it is, and is gone. Ranged attacks through the wall have Disadvantage, both ways. Units walk through it freely. Lasts 20 ticks | 30 ticks | 40 ticks | Duration |
| Drift Bank | Bound, Field | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A storm within 6 | At once, the storm bursts into smoke on its tile and the 8 around it, for 20 ticks, and is gone | 30 ticks | 40 ticks | Smoke duration |
| Clear the Air | Bound, Field | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A storm within 6 | At once, the storm blows out and is gone: smoke, Concealed, Lurking, Rubble and Worked Ground are stripped from every tile within 2 of it, your own smoke too. Stone and walls stay | Within 3 | Within 4 | Reach |
| Cage | Bound, Effect | 2 | 1 | 1 / 2 / 3 | 2 | 2 | A storm within 6 | The storm closes into a cage on the unit on its tiles or beside them (nearest its middle), and is gone. That unit can't walk for 2 Pulses | 3 Pulses | 4 Pulses | Pulses |
| Counterspin | Bound, Effect, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A storm within 6 | Reverse the storm's turn: its pulls push and its pushes pull, by the same tiles; Orbit and Orbit Guard circle the other way | +1 tile | +2 tiles | Tiles moved |
| Anchor | Bound, Effect | 2 | 1 | 1 / 2 / 3 | 2 | 2 | A storm within 6 | The storm stops dealing damage. Every unit it hits is Rooted for 1 Pulse instead | 2 Pulses | 3 Pulses | Rooted |
| Surf | Bound, Effect | 2 | 1 | 1 / 2 / 3 | 2 | 2 | An ally next to a moving storm within 6 | The storm becomes a wave under the ally and is gone: it carries the ally up to 4 tiles along its way at once, unharmed. Then it makes a free attack with +1 damage for every tile ridden | +2 a tile | +3 a tile | Bonus a tile |
| Orbit | Bound, Motion | 2 | 1 | 1 / 2 / 3 | 3 | 2 | A Tornado within 6, and a Hurricane within 3 of it | The Tornado stops going straight and circles the Hurricane at its distance now, one step on the ring each time it would step | Hurricane within 4 | Within 5 | Reach |
| Hold | Bound, Motion, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A moving storm within 6 | The storm stills into dead air on its tile and the 8 around it for 2 Pulses, and is gone. Units in it can't be pushed or pulled, and ranged attacks out of it have Disadvantage | 3 Pulses | 4 Pulses | Pulses |
| Veer | Bound, Motion, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A moving storm within 4 | Turn the storm to the direction you pick | Within 6 | Within 8 | Range |
| Tailwind | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally gets +2 Move on its next turn only | +3 | +4 | Move |
| Headwind | Spell, Area | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 5 | Enemies within 1 of a tile get -2 range on their ranged attacks until the end of their next turn | Radius 2 | Radius 3 | Radius |
| Glide | Mobility, Buff | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | An ally is Airborne until its next turn ends: on that turn it moves up to 4 tiles over units and ground, and melee can't hit it | 5 tiles | 6 tiles | Tiles |

### Claude's readings of the owner's text, for the check

- **Convergence's lines on a square grid:** each line runs from you to a bend tile at ±30° off the line to the target, then on to the target, so the two meet there at +3 ticks. They hit nobody on the way. They are storms, so Bound skills can change them.
- **The storm becomes something else** (owner, 2026-11-16): Wind Wall, Hold, Cage, Drift Bank, Clear the Air and Surf use the storm up and turn it into a new thing (a wall, dead air, a cage, a smoke bank, a clearing blast, a wave). Drift Bank and Clear the Air act at once. Counterspin, Veer, Anchor and Orbit still change the storm in place.
- **Tornado's fixed direction and Veer:** "the direction can't be changed" means the Tornado skill can't steer it. Veer and Orbit still can. Rolling Gust's fixed direction reads the same way.
- **Orbit Guard** steps 3 tiles in its 3 Pulses, so it covers 3 of the 8 tiles around you. It moves with you, so walking changes which units it meets.
- **Cage's pull:** units "adjacent" to a unit are already beside it, so the pull reaches units within 2.
- **Cover and stealth** in Clear the Air: the game has no cover, and its stealth is Concealed and Lurking (`docs/backlog/statuses.md`). "Fog" is smoke.
- **Return Gust** is the Windwalker's one reaction a round, as Glint is the Firebrand's. Built, it fires on its own when it fits, without a prompt (see the decisions).
- **Hurricane's rotation pattern** shows on its tiles and changes nothing (no pull), to the owner's answer.
- **Rule 7 exception:** Headwind puts a bad status on without being a stack payoff, as the owner's list asks. Anchor's Rooted is the same.
- **New statuses:** Tailwind (good, +Move next turn), Headwind (bad, -range), Airborne (good: walks over units and ground, melee can't target it). Rooted exists (Tremor rework).
- **Cooldowns:** seven at 3 (Hurricane, Tornado, Convergence, Gust Front, Return Gust, Orbit, Glide), one at 1 (Nudge), the rest at 2: the Windwalker averages 2.25. `energy_economy_test` checks the catalog stays inside 2.0 ± 0.3 at the build; if not, Glide and Orbit drop to 2 first.

### Open

- **Pulses are slow:** Rolling Gust takes 60 ticks to run its 6 tiles, Fan Gale 40. If that feels slow in `combat_preview`, a step every 4 ticks (as the Tornado's) is the first fix.
- **11 of the 24 are Bound.** They need a storm on the board, so a Windwalker that learns few storms can't use them. Check the mix in the sandbox.
- **Surf and Glide** both carry an ally a long way; Surf needs a storm, Glide doesn't.

## Before the rework: 16 ideas, the full list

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
