# Mender skills: decisions

The owner's answers of 2026-11-12 on building the Mender ideas (`docs/backlog/mender_skills.md`), and the calls Claude made while building them. The owner's calls are marked. The rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog. Its cooldowns sit at 2 where they can, so the catalog's 2.3 average held with no trimming | | Playtests |
| Mend and Cleanse (owner) | Cut. The War Priest casts Triage instead of Mend. `surface_test`'s healing check uses Triage and Purge | | |
| Battle Hymn (owner) | Kept as it is, untiered. Soft Mend (Lume) stays | | |
| Grove | A channeled 2x2 surface, `grove`. Any unit ending its turn on it restores 1d4 HP, either side. Bound skills start from it (`Battle.own_grove`, part of `own_ground`) | The backlog: "enemies too" | |
| One heal path | All Mender healing goes through `Battle._heal_hp`, which applies Wilted: half (I) or nothing (II) | So no heal skips Wilted | |
| Triage | It heals the ally with the lowest HP in range, wherever it is aimed. A Down ally doesn't count | | |
| Mend Chain | The jumps go to the nearest other ally within 2 of the last one, each for half | | |
| Bud | A charged heal locked on a tile: whoever stands there when it lands is healed. If the ally moved off, it misses | | |
| Graft | It moves HP the caster has, and the caster keeps at least 1 | | |
| Purge, Absorb Affliction | Both pick the highest-tier bad statuses. Absorb puts the same family's next tier down on the caster, for the turns left. A tier I one, or one with no family, is gone | | |
| Root Mend, Last Leaf | Guards until the Mender's next turn. Root Mend fires when an ally in its Grove drops below half HP. Last Leaf keeps an ally in range at 1 HP instead of going Down | | |
| Last Leaf, once a battle | `Ability.uses_per_battle` = 1, counted when it is cast, against the skill at any tier (`Unit.root_of`) | The game had no per-battle count for skills | |
| Empower | A status on the ally. Its next tiered skill below Tier 3 is used one tier higher and pays its own tier's AP and Energy. Cooldown 3 | The backlog's open point: no cheap Tier 3 every turn | |
| Quickening | Bound: the ally must stand in the Mender's Grove. It shares the 10-tick limit with Call the Cue | Sets it apart from the Skirmisher's | |
| Pollen, Lifebond, Healing | Statuses carry their tier's number on the unit: Pollen's steps on its next hit on an enemy, Lifebond's HP per damaging hit, Healing's dice at its turn start | | |
| Ward Seed | While it lasts, a tier I bad status doesn't land | | |
| Thorn Prick | Base costs no Energy, so its hit earns a pip like a weapon strike | | |
