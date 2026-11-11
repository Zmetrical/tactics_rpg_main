# Earthshaper skills: decisions

The owner's answers of 2026-11-12 on building the Earthshaper ideas (`docs/backlog/earthshaper_skills.md`), and the calls Claude made while building them. The owner's calls are marked. The rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog. The catalog's cooldown average still passes `energy_economy_test` | | Playtests |
| Cover and sight (owner) | Reuse the game's screens. Overhang and Shield Slab give ranged attacks Disadvantage through Wind Wall's hook (`Rules.ranged_screen`). Pillars and walls block sight through Fogbank's (`Rules.sight_block`) and block walking | | |
| Stone Skin (owner) | Cut. Ironhide and Stoneform cover it. Stone Fist (Garth) and Mudslide (a hybrid) stay | | |
| Stone ground | Channeled surfaces: `stone` (pillar, wall), `raised`, `overhang`. Bound skills start from any of them (`Battle.own_stone`, part of `own_ground`). A pillar or wall doesn't rise under a unit | | |
| Height | A surface sets it, as Thermal does: raised ground and a pillar +1, Collapse's sunken tile -1, Sunk I / II -1 / -2 (`Battle._height_of`). The map's height is back when the surface ends | The backlog's open point: no map edit mid-fight | |
| Stone Step | It can land on the caster's own pillar, which no walk can reach | So the pillar's "one higher" is reachable | |
| Shield Slab | While the guard lasts, ranged attacks at an ally next to the caster's stone are screened. Each ranged hit that lands on such an ally uses one | | |
| Rockslide, Rift | The direction comes from the aimed tile: Rockslide slides along the caster's line to it; Rift pushes each unit beside its 4-tile line straight away from the line | | |
| Boulder | Charged. As it lands, the first unit down the line from the caster toward the aim is hit and pushed 1 tile on. Pillars and walls stop it | | |
| Earthen Lift | The ally steps onto the free tile beside it with the highest map height, which then rises a level for 20 ticks | | |
| Ironhide | +2 AC, counted where Chilled lowers AC | | |
| Earth Mantle | Armor restored by any heal can reach 150% of max while it lasts; at the unit's next turn start without it, the Armor drops back to max | | |
| Stoneform, Petrified III | Half damage, rounded up. Stoneform also stops walking; Petrified III loses its next turn (a boss gets Petrified II) | | |
| Charged after-effects | A charged skill now runs the Mender, Thornweaver and Earthshaper after-effects as it lands, as Firebrand and Pyromancer ones did | Boulder's push | |
