# Thunderer rework: decisions

The owner replaced the Thunderer kit on 2026-11-15 with a new list: long range, drawn paths, forks, chains, bounces, tick strikes, friendly fire and Fracture payoffs (`docs/backlog/thunderer_skills.md`, "Rework"). Built 2026-11-15 to Claude's tiered proposal there, which the owner approved. The owner's calls are marked. The rest are Claude's readings of the owner's text and calls made while building, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Claude's tiered proposal, as written in the backlog | | Playtests |
| Path aim (owner) | Trident and Winding Bolt always take 3 legs: a click at the end of each | | |
| Spark and Storm Surge (owner) | Cut, with the 9 old skills | Only the 20 listed skills remain | |
| Cut | Crowd Surge, Thunderhead, Ground Fault, Smoke Arc, Resonance, Sheet Lightning, Discharge, Ball Lightning, Borrowed Lightning, Spark, Storm Surge. With them went Charge, Arcing, the held charge (`head`) and the ball objects | Nothing uses them any more | |
| Arcane role Instant | Flash, in place of Spark (`Unit.grant_role_instant`) | Arcane enemies kept one Instant; Flash has Spark's numbers | Arcane gets its own Instant |
| Kept | Eyewall, Arc Jump, Bridge, Thunder Orb, Rolling Thunder, Faraday Veil, Lightning Rod, Linked Current: unchanged | | |
| 8 directions | The nearest of the 4 grid lines and 4 diagonals to the aim (`Battle.dir8`) | | |
| Far Bolt | Range 8; the bonus counts tiles to the target, Manhattan, like every range | | |
| Carom | Bounces off walls and the map edge only. A diagonal flips the side it meets; a corner sends it back. It hits each unit once and passes its caster | The owner's text names walls and the edge | |
| Path aim | Each leg is straight, in one of 8 directions, up to the leg's tiles, through no wall. Esc takes back the last leg. Without clicks (the AI) the path routes itself toward the aimed tile. Range: 18 and 30, so any legal path's end is in range | | The view draws the legs |
| Forked Lightning | The fan opens along the 8-direction line from the caster to the target: 3 wide, then 5, never wider | | |
| Crescendo | Jumps like Arc Jump, never back to a unit already hit; each jump is its own roll, one die step up (`Rules.steps_dice`) | | |
| Rebound | Exit by a second click beside the target: left, right or straight on; anything else is straight on. The exit hit is 150% of the same roll. It flies past the caster | | |
| Thunderclap | Always locks on the aimed unit (`SkillDef.locks_on`). Half the roll to every other unit within 2 of it, never the caster. The burst hits every unit within 1 of the Conductive enemy, not it, and is not lightning: no Insulated check, no Reverb | | |
| Storm Cell, Live Wire | Channels: using another skill lets them go; walking keeps them. Their bolts never hit the caster | Like every channel | |
| Live Wire | Its end hit lands when the channel runs out or is let go; snapping or losing the channel gives none. "Lands" = it dealt damage, since board objects roll flat with no save | | |
| Picket Line | Any two units of your side, you included, within 5 of each other. It strikes at each enemy's turn start; the two ends aren't hit | | |
| Reverb | On the next lightning hit, from a skill or a board object, it rings 10 ticks later for 50% / 100% of what that hit dealt, building no stacks. The status goes on the hit | | |
| Damage | Board objects (Storm Cell, Live Wire, Picket Line, the burst, the ring) roll flat, magic, with no save, like the old ones | | |
| On the board | Storm Cell's mark, Live Wire's links and Picket Line's line show as rune circles (`Battle.tremor_props`) | | The owner wants lightning drawn |
| AI | No planning for the new aims: the AI uses a path skill along its own route and doesn't pick Rebound's exit or Picket Line's second ally | | Enemies get Thunderer skills |
