# Windwalker skills: decisions

Owner's answers of 2026-11-11 on building the Windwalker ideas (`docs/backlog/windwalker_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

**Superseded on 2026-11-14** by the owner's rework (`docs/decisions/combat/2026-11-14-windwalker-rework.md`): of these skills only Nudge, Gale Haul, Whirl and Gust Front are left as they were.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog | | Playtests |
| Direction (owner) | A second click on one of the 4 tiles beside the target picks the direction (Nudge, Slipstream, Cinder Drive, Redirect). `Battle.use_ability` takes it as `dir`; Esc undoes the first click | "Any direction" | |
| Gale Lance (owner) | Cut. The Hedge Mage uses Sandblast in its place | | |
| Cooldowns | Gale Haul, Vortex Draw, Whirl, Thermal and Drift Bank at 2, not 3, so the catalog's average stays under the 2.3 `energy_economy_test` allows. The same fix the owner chose for the Thunderer | | Each new archetype pushes the average up: raise the limit or keep trimming |
| Energy on an enemy | Nudge and Gust Swap cost one Energy more when an enemy is moved, paid as the next tier's cost | "Costs Energy on an enemy" | |
| Slipstream | Also takes a direction click; the ally lands on the farthest free tile within its glide, over units | "In a straight line": the line is the chosen direction | |
| Gust Swap | The unit aimed at and the first unit behind it on the straight line from the caster | | |
| Whirl | The four units beside the tile step one place clockwise per tier step; blocked steps are skipped. Facings turn with them without counting as the units' own turns | | |
| Walls | Fogbank and Wind Wall: 3 tiles crosswise to the line from the caster to the aimed tile | | |
| Thick smoke | Blocks targeting through it (`Rules.sight_block`), and units in it are Obscured I like any smoke | | |
| Wind Wall | Its caster's enemies can't path through it (`Battle.occupied`); a ranged attack (more than 1 tile) through it has Disadvantage both ways (`Rules.ranged_screen`) | Owner's exception to "ground affects both sides" | |
| Thermal | A unit on it has its height raised by 1 while it stands there | | |
| Drift Bank | Its channeled smoke moves one tile along the Wind Heading each Pulse. The Wind Heading starts east and nothing turns it | The backlog's open point | A skill turns the wind |
| Gust Front | A board object: a 5-tile wall starting beside the caster that pushes everyone on it 1 tile on each Pulse, then moves on | | |
| Counter-Gust | A guard until the caster's next turn, cancelling the next pushes or pulls by enemies on allies within 4 | No prompt before each push | |
| Redirect | Aimed at the tile an enemy charge will land on (or the unit it follows), then a direction; the charge is unlocked from its unit | | |
