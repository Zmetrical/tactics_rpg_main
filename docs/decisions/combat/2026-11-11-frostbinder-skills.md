# Frostbinder skills: decisions

Owner's answers of 2026-11-11 on building the Frostbinder ideas (`docs/backlog/frostbinder_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog | | Playtests |
| Three finishers (owner) | All kept: Deep Freeze, Flash Freeze, Absolute Zero | | |
| Glacial Spike, Ice Shard (owner) | Cut | | |
| Cooldowns | Ice Block, Glaze and Frostbite Mark at 2, not 3, so the catalog's average stays under 2.3. The same fix as the last three archetypes | | |
| The 2.3 limit (owner, 2026-11-12) | Keep it. Each new archetype that pushes the average over trims its own cooldowns from 3 to 2 until it fits | | |
| Bound from ice | Bound skills start from the caster's channeled water or ice (`Battle.own_ground`), at normal AP as the Tidecaller's | The owner's Tidecaller answer | |
| Freeze the Pool | Its channel turns the water in a 3x3 to ice; when it ends, early or not, those tiles are water again with water's usual time | | |
| Ice Block | A board object that blocks its tile for everyone until the channel ends. Its tiers add blocks on the caster's free ice beside the first | | |
| Glide | The caster must stand on its ice; it slides toward the aimed tile while the next tile is its free ice, up to the tier's length, with no opportunity attacks | | |
| Glaze | The target's tile joins the channel as ice, so Torrent spells' ground condition (water or ice) is met against it | | |
| Cold Snap | Asked like an opportunity attack when an enemy steps onto the caster's ice, beside the Assassin's Ambush | | |
| Iceshatter | An assist window: when a unit hits a Wet I enemy, the attacker's side may answer with Iceshatter, aimed only at that enemy | | |
| Deep Freeze, Absolute Zero | Deep Freeze is refused unless its target is Wet I on the caster's ice; Absolute Zero charges, and does nothing if its target isn't Wet I when it lands | | |
| Frostbite Mark | A mark on the target (not a status), spent on the next hit on it or at its next turn start | | |
| Frozen III, Encased | The unit loses its next turn at its start, like Stunned III; Encased also takes no damage from the first hit before then | | |
| Brittle | Spent on the next physical hit on it | | |
| Tests | The magic tests' targets have DEX -20 so their saves can't pass; DEX -10 still passed on an 18 or better. The Tidecaller and Thunderer tests were fixed the same way | | |
