# Quakebreaker skills: decisions

The owner's answers of 2026-11-12 on building the Quakebreaker ideas (`docs/backlog/quakebreaker_skills.md`), and the calls Claude made while building them. The owner's calls are marked. The rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog. The catalog's cooldown average still passes `energy_economy_test` | | Playtests |
| Groundbreaker (owner) | As proposed: it tears up only the channeled tiles in its square (3x3 / 5x5 / 7x7), either side's, cooldown 3. A channel left with no tiles ends | | |
| Old skills (owner) | Seismic Jolt, Rending Quake and Ground Snap cut. The War Priest casts Rattle instead of Seismic Jolt. Tests that used Rending Quake as a stack consumer use Flash; `surface_test`'s rubble check uses Stone Fist | | |
| Quake ground | Channeled surfaces: `fissure` (a 4-tile line from the aimed tile) and `quake` (a 3x3). Bound skills start from them (`Battle.own_quake`, part of `own_ground`). A unit stepping or standing on a Fissure is Unsteady I; a unit walking from a Quake zone walks 1 tile less per AP | | |
| Unsteady I, Shaken I | Added to a charge's ticks as it starts: +2 / +3 | | |
| Shaken II / III | II ends the unit's channel as it lands and blocks channel skills; III also blocks magic skills that don't swing a weapon. A boss gets II | | |
| Cracked | After each damaging hit on it, 1 (I) or 2 (II) more Fracture | | |
| Aftershock | The caster remembers the tiles its last Fault Line, Epicenter or Rattle covered as it landed. Aftershock is charged and hits whoever stands on them then, rolling that quake's dice at the tier's share | | |
| Tremor Pulse | A channel on the caster's tile with a board object that, each Pulse, hits every enemy within 2 of the caster | | |
| Caster Hunter | A unit counts as a caster from the moment it starts a charge or a channel, or uses a magic skill, until its own next turn starts | | |
| Barrier Breaker | Its damage, doubled, goes straight into Magic Barrier and stops there: no pierce, nothing to HP | "Nothing past it" | |
| Disrupt | It fires on its own when an enemy within 4 starts a channel or a charge, if the Quakebreaker can pay it as a reaction (AP, Energy, not reacted yet). There's no prompt | The trigger happens inside the enemy's action | When reactions get a shared prompt for this |
| Upend | Only at an enemy standing higher than the caster. It is thrown 1 tile to a free tile lower than where it stood, away from the caster first | | |
| Burrow | A jump to any free tile in range, past units and walls, with no opportunity attacks | | |
| Seismic Lag | Bound to the Quake zone; uses the Thornweaver's delay and its 10-tick limit a round | | |
