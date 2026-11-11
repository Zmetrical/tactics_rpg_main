# Tidecaller skills: decisions

Owner's answers of 2026-11-11 on building the Tidecaller ideas (`docs/backlog/tidecaller_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog | | Playtests |
| Bound AP (owner) | Normal AP, no cap on Bound skills a turn | AP already limits them | |
| Drench, Water Ward (owner) | Cut. The Hedge Mage uses Saturate in place of Drench. Frost Dart, Odo's own, stays | | |
| Cooldowns | Wave Crest and Whirlpool at 2, not 3, so the catalog's average stays under 2.3. The same fix as the Thunderer's and Windwalker's | | The limit keeps being met only by trimming |
| Bound | A Bound skill needs the caster's own channeled water (`Battle.own_water`); its range counts from the water tile nearest the aim (`Rules.bound_origin`); "Self" ones need only the water. It never lets the channel go. A channeling Tidecaller may still react with a Bound Instant | The backlog's origin rule | |
| "In your water" | Checked when the skill is used (`SkillDef.needs_in_water`), and by the skill itself for groups (Wellspout, Wave Crest, Whirlpool, Spout Lift) | | |
| Channel shapes | Tide Pool: the aimed tile and the 3 to its east and south. Spring: the caster's tile and the 4 around it, re-laid wherever its walk ends, keeping its ticks. Moat: the 4 tiles around the aimed unit | | |
| Water Tentacle | Aimed at a tile of your water, then a direction click: the 3 tiles beyond it in that direction | The Windwalker's direction click | |
| Spout Lift | Two clicks: the ally, then any free tile of your water (`SkillDef.aim_two`). Its tiers lower the cooldown | | |
| Shell Rise | A guard until the Tidecaller's next turn: the next enemy attack on one of its allies in its water gives that ally the Barrier first | No prompt before each attack | |
| Held | Held I: walking costs one more on every tile out of water. Held II: the tiles around its pool are blocked to it. Both feed the reach the AI and the view read (`Battle.move_costs_for`, `occupied`) | | |
| Hardwater | A physical hit on it is taken as magic while it has Magic Barrier | | |
| Tidal Focus | Its next damaging spell: an attack roll has Advantage, a save is rolled at Disadvantage, against a Wet I target. Spent on that spell | | |
| Siphon | A status on the Tidecaller | | |
