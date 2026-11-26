# Thunderer skills: decisions

**Superseded 2026-11-15** by the rework, `docs/decisions/combat/2026-11-15-thunderer-rework.md`. Kept for the record.

Owner's answers of 2026-11-11 on building the Thunderer ideas (`docs/backlog/thunderer_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog | | Playtests |
| Scope (owner) | All 17, with a board-object system for the orb, the held charge, the rolling strike and the ball | | |
| Cooldowns (owner) | Crowd Surge, Bridge, Eyewall and Resonance at 2, not 3, so the catalog's average stays under the 2.3 `energy_economy_test` allows | | Later archetypes push the average up again |
| Old skills (owner) | Static Field cut. Spark stays, the Arcane role Instant; Storm Surge, the Tempest + Torrent hybrid, waits for the hybrid rework | | |
| Built as catalog skills | Like every other archetype, not the sample spells in `scripts/spells/` | The Thunderer's skills were catalog skills already | The spell system replaces skills |
| Lightning | Every Thunderer skill and Spark (`SkillDef.lightning`) | | |
| Board objects | `Battle.board_objects`, ticked on the timeline with pending casts: orb, head (held charge), roll, ball | | |
| Thunder Orb | Channeled: the orb blocks its tile while it rests. Using another skill lets it vanish without returning; walking keeps it. After 5 ticks it flies back along the grid line to wherever the caster stands, hitting everyone on the way until a wall | The backlog's Thunder Orb notes | |
| Thunderhead's release | It breaks by itself when an enemy of the caster starts its turn or ends a walk in that water, or when the hold ends | No prompt in the middle of an enemy's turn | Players want to choose the moment |
| Rolling Thunder | Aimed at the tile beside the caster for its direction. Its path isn't drawn on the board yet | | The view gets object highlights |
| Ball Lightning | It doesn't block its tile | | |
| Bridge | The second enemy is found by the game: the nearest other enemy within 4 of the target | Aiming at two units needs a new aim step | |
| Sheet Lightning | A band crosswise to the line from the caster to the target, centered on the target | | |
| Charge | One at the end of each turn of a unit that knows Discharge, with no lightning cast that turn; at most 3 | The backlog's cap | |
| Arcing | The strike's damage times the share, to every other unit in the target's joined water, allies too, once | | |
| Linked | Tied to the nearest other unit on the target's side when it lands | | |
