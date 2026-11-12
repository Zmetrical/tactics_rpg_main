# Tremor rework: decisions

The owner replaced both Tremor kits on 2026-11-12 with new lists (`docs/backlog/earthshaper_skills.md` and `docs/backlog/quakebreaker_skills.md`, "Rework"). The owner's calls are marked. The rest are Claude's readings of the owner's text, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| The school (owner) | Mid range, heavy cooldowns, friendly fire, tick sequences; a magic class (WIS) dealing physical damage | | |
| Heavy cooldowns (owner) | Tremor cooldowns sit at 3-4 and are exempt from the catalog's 2.0 average; `energy_economy_test` gives Tremor its own (about 3) | | |
| Stacks (owner) | Physical damage that builds and spends Fracture (`SkillDef.fracture_physical`, `Battle.uses_shred`): Armor takes the hits, but Rattle, Petrify, Sink and Settle Down keep Fracture | | |
| Cleanup (owner) | Any status or ground no skill uses goes: Unsteady, Shaken, Cracked, Fissure, Quake zone, Overhang, sunken ground, Stone Skin | | |
| Build order (owner) | Both kits in one build | | |
| Numbers (owner) | Claude's tiered proposal, as written in the backlogs | | Playtests |
| Old extras (owner) | Stone Fist and Mudslide cut. Garth's personal skill is now Pebble Toss (1d6, range 4, leaves rubble) | Every named recruit needs one | |
| Tick sequences | One engine (`Battle._start_sequence`): stages of tiles that land at set ticks with no roll, shown on the board (`Battle.sequence_cells`). A Quakebreaker sequence is a wave | | |
| Waves and Instants | Grab, Pillar and Calcify fire on their own, as a reaction the Quakebreaker can pay, when its own wave hits an enemy. One reaction a round, as for every unit | The trigger is inside a tick, not a turn | |
| The Quakebreaker's ground | Tremor Pulse channels the tremor on the tiles within 2 of the caster, moving with it; Skew, Cut Short and Late Bell work from it | "Bound" needs a ground | |
| Charge modifiers | Act on enemy charged spells and on sequences of either side whose tiles touch the tremor. Cut Short lands them now at its share; Skew shifts them toward the aim | | |
| Boulder | Rolls 3 tiles a Pulse, up to 9; explodes on a unit, a wall or stone, at 9 tiles, or when Boulder is used again (free). Damage dice + 1 a tile; radius 0 under 3 tiles, 1 under 6, 2 from 6. Its cooldown starts when it explodes | "Manual detonation" | |
| Countdown Cairns, Resonance Trap | The order and the columns run from the aimed tile on away from the caster | One click picks the order | A second aim click is wanted |
| Millrace | The disc rolls round the 8 tiles 2 from the tile, 6 of them in 12 ticks | | |
| Dive | The caster is Burrowed: it can't be targeted, sequences miss it, its turns pass. It bursts out after 6 ticks on the aimed tile, or the nearest free one | | |
| Excavation, Shaft | A tunnel pair (`tunnel` ground) for 20 ticks. A unit of the digger's side whose walk steps onto one end comes out at the other, and its walk ends | "Spend 1 Movement Point" | |
| Calcify | Rooted: no walking through its next turn | "The root breaks after their turn starts" | |
| Hourglass Armor | Its next physical hit of 10 (8, 6) or more lands as three parts at +2, +4, +6 ticks | "Massive" | |
| Stone | Stone Wall's stone and Raise Ground's raised ground are the Earthshaper's stone; stone blocks walking and sight and stands one level up | | |
| Funnel Wave (owner) | Cut on 2026-11-12: it felt redundant beside the other waves. The Quakebreaker has 24 | | |
