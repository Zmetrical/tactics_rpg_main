# 2026-11-12: Push-Pull Wall is one skill; waves get safe tiles

**Push Wall and Pull Wall** (Earthshaper) are one skill, **Push-Pull Wall** (`push_pull_wall`, rank 2, memory 2, 1 / 2 / 3 Energy, cooldown 3, `stone_min` 1, `stone_max` 6). A tile of your stone 1-3 from you flies away from you (the old Push Wall); one 4-6 away flies toward you (the old Pull Wall). Damage and tiers are unchanged: 1d10 / 1d12 / 2d8. No new input: the stone you aim at decides the direction.

**Wave shapes (Quakebreaker):** each wave now leaves a tile a unit can step onto to dodge, so a telegraphed wave has counterplay.

| Wave | Shape now | Safe tiles |
|---|---|---|
| Counter-Tide | A line of 6, runs back off a wall | Any tile off the line |
| Fan Quake | A cone that grows 1 / 2 / 3 out | The middle lane past row 1 |
| Wavefront | A ring that spreads 1 / 2 / 3 out | The 4 straight lanes past ring 1 |
| Closing Fault | A ring 4 out that closes in | The ring 2 from the centre |
| Resonance Trap | Three 1x3 columns | The gaps between them |
| Creeping Fault | A crack that bends toward the nearest unit | Off its path |
| Collision Waves | A plus (tile and the 4 beside it) | The 4 corners |
| Bedrock Knock | A ring 3 from you | The centre |

**Earthshaper tick AoE** also lose their full 3x3:

| Skill | Shape now | Safe tiles |
|---|---|---|
| Rock Fall | An X: tile and 4 corners | The 4 sides |
| Rock Barrage | Plus, X, plus, X | Swaps each rock |
| Countdown Cairns | A plus on each cairn | The corners, and gaps between cairns |
| Ripple Spike | Tile at +3, 4 corners at +6 | The 4 sides |
| Millrace | Disc on a ring | The centre (unchanged) |

**Stone Stomp and Shove** lie across the caster (horizontal to it), not along the line away from it. Stomp is a 1x3 centred on the aimed tile; Shove is a 1x2 from the aimed tile. Shove still shoves units 2 tiles away from the caster.

**Tidecaller rework:** Whirlpool (pull) and Spout Lift cut; Stream Beam, Splash, a new twirling Whirlpool (light, unbound, leave water), Waterspout, Tsunami and Wave Collision (heavy, Bound, tick sequences, enemies only, spread tiles) added. See `docs/backlog/tidecaller_skills.md`, "Rework". Splash has a safe tile in front of the cup; Whirlpool has a safe centre; Waterspout leaves 12 of 16 tiles safe.

Open: numbers are unchanged, so damage per target is the same but fewer targets are hit. Check the damage against the safe tiles in play.
