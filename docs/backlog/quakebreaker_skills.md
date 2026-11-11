# Backlog: Quakebreaker skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_quakebreaker.txt`, cut to the best 20. **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Quakebreaker skills today are Seismic Jolt, Rending Quake and Ground Snap (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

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

## Bench

Upheaval, Heave, Rumble, Pressure Point (close to the Thunderer's Resonance), Sunder Mind (duplicates Fracture's own Strained II and Silenced III), Topple (close to the Earthshaper's Sunk), Seismic Sense, Stable Footing, Grounded Mind, Quake Echo, Tectonic Shift, Shockline, Ground Pound, Stonebreaker, Rubble Burst.

## Open

- **Groundbreaker** ends parts of any channeled surface, the Tidecaller's water and the Pyromancer's fire included. It is the hard counter to the whole channel system; check it isn't too strong against casters who rely on it.
- **Disrupt** reacts to any channel or charge in range, close to the Deadeye's Snap Interrupt. Disrupt builds Fracture; Snap Interrupt delays the charge.
- **Seismic Lag** delays enemies at no stack cost, only inside the Quake Zone. Check it against the turn-order ceilings.
- **Tremor Pulse** is a damaging channel, like the Thunderer's orb. It builds Fracture on enemies only; the quake still makes allies walk less in the Quake Zone if both are used.
