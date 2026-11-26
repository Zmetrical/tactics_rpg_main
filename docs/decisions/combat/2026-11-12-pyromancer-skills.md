# Pyromancer skills: decisions

**Superseded 2026-11-15** by the rework, `docs/decisions/combat/2026-11-15-pyromancer-rework.md`. Kept for the record.

Owner's answers of 2026-11-12 on building the Pyromancer ideas (`docs/backlog/pyromancer_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog. Its cooldowns sit at 2 where they can, so the catalog's 2.3 average held with no trimming | | Playtests |
| Three payoffs (owner) | All kept: Ignite, Spreading Burn, Scorch | | |
| Pyre Burst (owner) | Cut. Tests that used it build a copy of their own. Cinder Dart (Sera), Ember Lash (Ivo) and Steam Burst (a hybrid) stay | | |
| Fire damage | Every Pyromancer skill (`SkillDef.fire`), fire on the ground, Burning and Engulfed. Fireproof stops it; Scorched raises it | | |
| Bound from fire | Bound skills also start from the caster's channeled fire or oil (`Battle.own_fire`) | | |
| Firebreak | Bound: it needs the caster's fire down, so using it doesn't let the channel go. It is a status on the caster that blocks its enemies from pathing through its fire | Acting otherwise lets a channel go | |
| Wildfire | A board object that, each Pulse, turns the oil and brambles beside the channel's fire into more of its fire | | |
| Fuel Line | Oil on the 4 tiles in a line from the caster, toward the tile aimed beside it | | |
| Backdraft Jet | Asked like an opportunity attack when an enemy steps onto a tile beside the caster's fire | | |
| Combust | Spends the target's Burning: one die step per step (Burning I 1, II 2, Engulfed III 3) | | |
| Flashover, Detonate | Flashover hits units standing on fire within 3 of the caster, then puts that fire out. Detonate hits units on oil in its 3x3, then the oil is gone | | |
| Cinder Rain | Charged; its oil and brambles catch fire when it lands, even with nobody in the area | | |
| Burnout | Ends the caster's channel and Burns it Out: no fire skill on its next turn | | |
| Contagion | A mark until the target's next turn; if it falls while Burning, by a hit or its own burn, the nearest other unit of its side catches its Burning | | |
| Spreading | At its turn start, before it burns, its Burning spreads to 1 (Spreading I) or every (II) unit next to it, either side | The status backlog: "units next to it" | |
| The loop's ceiling | Burning deals at most 2 a turn; Combust adds at most three die steps | The backlog's open question about the power budget | |
