# Backlog: Quakebreaker skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_quakebreaker.txt`, cut to the best 20. **Built 2026-11-12** to the tiered proposal below (`docs/decisions/combat/2026-11-12-quakebreaker-skills.md`). Seismic Jolt, Rending Quake and Ground Snap are cut. The game's skills are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Quakebreaker: the caster-breaker. Quakes that tear the ground and build Fracture on the casters standing on it, until their magic fails. Unlike the Thunderer, it shuts down the enemy's magic.

**How it plays:** every caster in this game channels surfaces and charges spells, and the Quakebreaker breaks both. It loads Fracture fast (Rattle, Grind), punishes casters (Caster Hunter, Disrupt), tears up enemy surfaces (Groundbreaker), and cashes the Fracture in with Shatter Focus. It channels its own quake (Fissure, Quake Zone) and strikes from it with Bound skills.

20 ideas, the full list.

| Skill | Tags | Effect |
|---|---|---|
| Fissure | Ground | Channel a 4-tile crack. Units standing on it are Unsteady I, both sides |
| Quake Zone | Ground | Channel a 3x3 of rumbling ground: each AP walks 1 tile less in it, both sides |
| Fault Spike | Spell, Bound | A spike erupts from your crack or zone, hitting a unit on it or next to it |
| Edge Collapse | Displacement, Bound | Every unit next to your Fissure is pulled 1 tile onto it |
| Fault Line | Spell, Charged | A quake down a line, landing 5 ticks later |
| Epicenter | Spell, Charged | The biggest quake: radius 2, 8 ticks later, allies too |
| Aftershock | Spell, Charged | Your last quake hits the same tiles again 5 ticks later, for half |
| Tremor Pulse | Spell, channeled | While you channel, every Pulse deals small damage and 1 Fracture to each enemy within 2 |
| Rattle | Spell | Small damage to everyone in a 3x3, allies too, with 1 Fracture each |
| Grind | Spell | Small damage to one target, building 2 Fracture |
| Caster Hunter | Spell | One damage step up against a unit that cast a spell since your last turn |
| Barrier Breaker | Spell | Deals double damage to Magic Barrier; nothing past it |
| Disrupt | Spell, Instant | When an enemy within 4 starts a channel or a charge, it takes small damage and 2 Fracture |
| Groundbreaker | Spell | Tears up every channeled surface in a 3x3, enemy or ally: those tiles are gone, and their channels lose them |
| Upend | Displacement | An enemy on higher ground is thrown 1 tile down off it |
| Burrow | Mobility | Travel underground up to 3 tiles, with no opportunity attacks |
| Seismic Lag | Tempo | Every enemy standing in your Quake Zone has its next turn 5 ticks later |
| Shared Tremor | Buff | Until your next turn, allies' hits on a Shaken enemy are one step up |
| Shatter Focus | Stack payoff | Spends Fracture: 1-2 stacks Shaken I, 3-4 Shaken II, 5 Shaken III |
| Faultfinder | Stack payoff | Spends Fracture: 1-2 stacks Cracked I, 3 or more Cracked II |

**The Tremor school (owner, 2026-11-12):** mid range, heavy cooldowns, friendly fire and tick sequences. A magic class (WIS) whose damage is physical: Physical Armor takes it, but its hits build Fracture, not Armor Shred. A tick-sequence hit is telegraphed and lands with no roll: step out of it to dodge. Tremor cooldowns sit at 3 to 4 and are exempt from the catalog's 2.0 average (they keep their own, about 3).

## Rework (owner, 2026-11-12): the skills that replace the list above

**The Quakebreaker:** mid range, big areas that hit every unit on their tiles, heavy cooldowns, waves and tick sequences, and Instants that fire off its own waves. Ground and sand-time. The owner's list is the full list; the numbers are Claude's proposal, for the owner's check. A tier raises one number (+1 Energy a tier). A **wave** is any of the Quakebreaker's tick-sequence hits.

| Skill | Tags | Rank | AP | Energy | Cooldown | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|
| Rattle | Spell | 1 | 2 | 1 / 2 / 3 | 3 | 4 | 1d4 and 1 Fracture to every unit in a 3x3, allies too | 1d6 | 1d8 | Damage |
| Dive | Mobility, Tick | 1 | 2 | 1 / 2 / 3 | 3 | 4 | Go underground (no one can target you, you can't act) and burst out on the tile 6 ticks later: 1d6 to every unit next to it | 1d8 | 1d10 | Damage |
| Heavy Tread | Mobility | 1 | 2 | 1 / 2 / 3 | 3 | 3 | Dash up to 3 tiles in a line, leaving rubble; at each step, 1d4 to the units on the tile ahead and the two beside it | 1d6 | 1d8 | Damage |
| Slide | Displacement, Tick | 1 | 1 | 1 / 2 / 3 | 3 | 4 | A unit slides 2 tiles away from you, one tile a tick | 3 tiles | 4 tiles | Tiles |
| Bedrock Knock | Spell, Tick | 2 | 2 | 1 / 2 / 3 | 3 | Self | A ring 3 from you rises for 6 ticks: 1d4 to a unit on it now or stepping on it. The centre is safe | 1d6 | 1d8 | Damage |
| Counter-Tide | Spell, Wave | 2 | 2 | 1 / 2 / 3 | 3 | A line of 6 | A wave runs down the line, a tile a tick: 1d8 to each unit it passes. If it reaches a wall or stone, it runs back for half | 1d10 | 1d12 | Damage |
| Funnel Wave | Spell, Wave | 2 | 2 | 1 / 2 / 3 | 4 | A 3-wide band of 5 | A wave 3 wide runs out from you: 1d8 to each unit in it at +2 ticks. A unit behind a wall or stone is hit at +4 instead of being safe | 1d10 | 1d12 | Damage |
| Fan Quake | Spell, Wave | 2 | 2 | 2 / 3 / 4 | 4 | Self | A cone grows the way you face: radius 1 at +2, 2 at +4, 3 at +6 ticks, 1d8 to each unit as it reaches them | 1d10 | 1d12 | Damage |
| Wavefront | Spell, Wave | 1 | 2 | 1 / 2 / 3 | 3 | 5 | A ring spreads from a tile: radius 1 at +2, 2 at +4, 3 at +6 ticks, 1d8 to each unit it passes over | 1d10 | 1d12 | Damage |
| Closing Fault | Spell, Wave | 2 | 2 | 2 / 3 / 4 | 4 | 5 | A ring 4 from a tile closes in, one radius every tick from +2: 1d6 on each ring, 3d6 on the centre at +6 | 1d8 / 3d8 | 1d10 / 3d10 | Damage |
| Resonance Trap | Spell, Wave | 2 | 2 | 1 / 2 / 3 | 3 | 5 | Three 1x3 columns 2 tiles apart, from the tile the way you pick, at +3, +6 and +9 ticks: 1d8 each | 1d10 | 1d12 | Damage |
| Creeping Fault | Spell, Wave | 1 | 2 | 1 / 2 / 3 | 3 | 5 | A crack grows from a tile 1 tile every 2 ticks, 3 tiles long, bending toward the nearest unit: 1d8 to the unit on each new tile | 4 tiles | 5 tiles | Length |
| Collision Waves | Spell, Wave | 2 | 2 | 2 / 3 / 4 | 4 | 5 | Two waves meet on a tile at +2 ticks and erupt: 3d8 to every unit within 1 | 3d10 | 3d12 | Damage |
| Tremor Pulse | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Self | Channel your tremor on the tiles within 2 of you, moving with you, 20 ticks: each Pulse, 1d4 and 1 Fracture to each enemy on it. It is the Quakebreaker's ground | 30 ticks | 40 ticks | Duration |
| Excavation | Utility | 1 | 2 | 1 / 2 / 3 | 4 | 6 | A tunnel from your tile to a tile within 6, past walls and cliffs, 20 ticks. An ally stepping on one end comes out at the other | 8 | 10 | Range |
| Shaft | Utility | 1 | 1 | 1 / 2 / 3 | 3 | 2 | A short tunnel from your tile to a tile of another height within 2, 20 ticks | 30 ticks | 40 ticks | Duration |
| Skew | Bound | 2 | 1 | 1 / 2 / 3 | 3 | Your tremor | A charge or wave landing on your tremor shifts 1 tile the way you pick | 2 tiles | 3 tiles | Tiles |
| Cut Short | Bound | 2 | 1 | 1 / 2 / 3 | 4 | Your tremor | Every charge and wave landing on your tremor lands now, at half damage | 60% | 75% | Share |
| Late Bell | Bound | 1 | 1 | 1 / 2 / 3 | 3 | Your tremor | Every charge and wave landing in a 3x3 of your tremor lands 3 ticks later | 4 ticks | 5 ticks | Ticks |
| Echo Quake | Spell, Tick | 2 | 1 | 1 / 2 / 3 | 4 | Your last quake | Your last tick sequence's tiles are hit again 6 ticks later, at half its damage, allies too | 75% | Full | Share |
| Grab | Instant, Wave | 1 | 1 | 1 / 2 / 3 | 3 | Your waves | When your wave hits an enemy, pull it 1 tile toward you | 2 tiles | 3 tiles | Tiles |
| Pillar | Instant, Wave | 2 | 1 | 1 / 2 / 3 | 3 | Your waves | When your wave hits an enemy, a stone rises on the tile behind it for 20 ticks | 30 ticks | 40 ticks | Duration |
| Calcify | Instant, Wave | 2 | 1 | 1 / 2 / 3 | 3 | Your waves | When your wave hits a unit with Fracture, spend 1: it is Rooted (can't walk) through its next turn | 1d4 too | 1d6 too | Damage |
| Settle Down | Restore | 1 | 1 | 1 / 2 / 3 | 3 | 4 | An ally loses 2 Fracture | 3 | All | Stacks |
| Hourglass Armor | Guard | 2 | 1 | 1 / 2 / 3 | 4 | 4 | Until its next turn, an ally's next physical hit of 10 or more is split in three and lands over 6 ticks | 8 or more | 6 or more | Threshold |

- **Instants from waves** need no channel: they fire, as a reaction, when one of the Quakebreaker's own waves hits. Like Disrupt, they fire on their own when the Quakebreaker can pay the reaction.
- **Charge modifiers** (Skew, Cut Short, Late Bell) act on enemy charged spells and on waves, either side's.
- **Cut:** every Quakebreaker skill not on this list (Fissure, Quake Zone, Fault Spike, Edge Collapse, Fault Line, Epicenter, Aftershock, Grind, Caster Hunter, Barrier Breaker, Disrupt, Groundbreaker, Upend, Burrow, Seismic Lag, Shared Tremor, Shatter Focus, Faultfinder). Fault Spike moves to the Earthshaper.
- **Statuses:** Rooted is new. Unsteady, Shaken, Cracked and the Fissure, Quake zone, Overhang and sunken grounds go if no skill uses them.

## Tiered proposal (Claude, 2026-11-12): superseded by the rework above

Ranks, costs, cooldowns and tiers for the 20 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a bad status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). Bound skills work from the Quakebreaker's own Fissure or Quake Zone, at normal AP. Magic: WIS. Cooldowns sit at 2 where they can, so the catalog's 2.3 average holds.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Fissure | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel a 4-tile crack for 20 ticks. Units standing on it are Unsteady I (their charged spells land 2 ticks later), both sides | 30 ticks | 40 ticks | Duration |
| Quake Zone | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | Channel a 3x3 of rumbling ground for 20 ticks: each AP walks 1 tile less in it, both sides | 30 ticks | 40 ticks | Duration |
| Fault Spike | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | 1 | On or next to your quake | 1d8 to a unit on your crack or zone, or next to it | 1d10 | 1d12 | Damage |
| Edge Collapse | Displacement, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Your Fissure | Every unit next to your Fissure is pulled 1 tile onto it | Within 2 of it | Within 3 of it | Reach |
| Fault Line | Spell, Charged | 1 | 2 | 1 / 2 / 3 | 2 | 1 | A line of 5 | Lands 5 ticks later: 2d6 to every unit on the line, allies too | 2d8 | 2d10 | Damage |
| Epicenter | Spell, Charged | 2 | 2 | 2 / 3 / 4 | 3 | 3 | 5 | Lands 8 ticks later: 3d8 to every unit within 2 of the tile, allies too | 3d10 | 3d12 | Damage |
| Aftershock | Spell, Charged | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Your last quake | Your last Fault Line, Epicenter or Rattle lands again on the same tiles 5 ticks later, for half | 75% | Full | Share |
| Tremor Pulse | Spell, Ground | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | Channel for 20 ticks: each Pulse, 1d4 and 1 Fracture to every enemy within 2 of you | 30 ticks | 40 ticks | Duration |
| Rattle | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | 1d4 and 1 Fracture to every unit in a 3x3, allies too | 1d6 | 1d8 | Damage |
| Grind | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | 1d4 and 2 Fracture to one target | 3 Fracture | 4 Fracture | Stacks |
| Caster Hunter | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d8, a die step up against a unit that cast a spell since your last turn | 1d10 | 1d12 | Damage |
| Barrier Breaker | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 2d6, doubled against Magic Barrier; nothing past the Barrier | 2d8 | 2d10 | Damage |
| Disrupt | Spell, Instant | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | When an enemy within 4 starts a channel or a charge: 1d4 and 2 Fracture | 1d6 | 1d8 | Damage |
| Groundbreaker | Spell | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 5 | Tears up every channeled surface in a 3x3, either side's: those tiles are gone from their channels | 5x5 | 7x7 | Area |
| Upend | Displacement | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | 1d6 to an enemy on higher ground than you; it is thrown 1 tile down off it | 1d8 | 1d10 | Damage |
| Burrow | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 3 | Travel underground to a free tile within 3, past units and walls, with no opportunity attacks | Within 4 | Within 5 | Range |
| Seismic Lag | Tempo, Bound | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Your Quake Zone | Every enemy in your Quake Zone: its next turn comes 5 ticks later (within the 10-tick limit) | 7 ticks | 10 ticks | Ticks |
| Shared Tremor | Buff | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | Until your next turn, allies' hits on a Shaken enemy are one die step up | Two steps | Three steps | Steps |
| Shatter Focus | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Shaken I at 1-2, II at 3-4, III at 5 | 1d8 | 1d10 | Damage |
| Faultfinder | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Cracked I at 1-2, Cracked II at 3 or more | 1d8 | 1d10 | Damage |

- **The open points:** Groundbreaker has cooldown 3 and takes tiles away rather than ending whole channels, so a caster keeps what lies outside its area. Disrupt builds Fracture; the Deadeye's Snap Interrupt delays the charge. Seismic Lag is Bound to the Quake Zone and shares the 10-tick limit (a delay). Tremor Pulse builds Fracture on enemies only.
- **Statuses** (`docs/backlog/statuses.md`): Unsteady I, Shaken I / II / III, Cracked I / II, and the Fissure and Quake zone surfaces.
- **The old skills:** Seismic Jolt, Rending Quake and Ground Snap.

## Bench

Upheaval, Heave, Rumble, Pressure Point (close to the Thunderer's Resonance), Sunder Mind (duplicates Fracture's own Strained II and Silenced III), Topple (close to the Earthshaper's Sunk), Seismic Sense, Stable Footing, Grounded Mind, Quake Echo, Tectonic Shift, Shockline, Ground Pound, Stonebreaker, Rubble Burst.

## Open

- **Groundbreaker** ends parts of any channeled surface, the Tidecaller's water and the Pyromancer's fire included. It is the hard counter to the whole channel system; check it isn't too strong against casters who rely on it.
- **Disrupt** reacts to any channel or charge in range, close to the Deadeye's Snap Interrupt. Disrupt builds Fracture; Snap Interrupt delays the charge.
- **Seismic Lag** delays enemies at no stack cost, only inside the Quake Zone. Check it against the turn-order ceilings.
- **Tremor Pulse** is a damaging channel, like the Thunderer's orb. It builds Fracture on enemies only; the quake still makes allies walk less in the Quake Zone if both are used.
