# Thornweaver skills: decisions

The owner's answers of 2026-11-12 on building the Thornweaver ideas (`docs/backlog/thornweaver_skills.md`), and the calls Claude made while building them. The owner's calls are marked. The rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog. The catalog's cooldown average still passes `energy_economy_test` | | Playtests |
| Three payoffs (owner) | All kept: Snare, Disarm, Vine Link | | |
| Old skills (owner) | Thorn Lash, Vine Snare and Thorn Flick cut. The War Priest casts Snag and Bramble Patch in their place. `surface_test`'s ground check uses Thorn Touch (Mor's), which stays | | |
| Brambles | Channeled brambles are the old bramble surface. A unit stepping into them or starting its turn in them is Restrained I, either side, unless it has Briar Ward. Bound skills start from them (`Battle.own_brambles`, part of `own_ground`) | The backlog: "units standing in them" | |
| Hedge Line | A 4-tile line from the aimed tile, on away from the caster. A walk that enters it stops there (the walk is still paid) | | |
| Thorn Harvest | Made Bound, so using it doesn't let the brambles go before it hits | Acting otherwise lets a channel go | |
| Pulls | Grasping Roots and Vine Lasso step the target toward the caster's nearest bramble tile and stop once it is in brambles. With no brambles down, Vine Lasso pulls toward the caster | | |
| Pull Together | The target and the nearest other unit of its side within reach each step 1 tile toward the other | | |
| Grapple | A guard on the caster: until its next turn, neither it nor the held enemy can walk, and the enemy AI attacks only the caster. Its tiers make the held enemy's hits on the caster die steps down | The backlog's open point: it holds both units, unlike Challenged III | |
| Barbed Hold | An Instant guard. The next enemy to step from the caster's brambles to a tile outside them takes the barbs and its walk ends | | |
| Lash Back | A hit-window retaliation: the hit ally must stand in or next to the caster's brambles | | |
| Barbs | A magic skill that builds Armor Shred, not Fracture (`SkillDef.shreds_armor`) | The backlog's open point, kept as an exception | |
| Strangling Growth | Only at a Restrained (or Snared) target. It pushes the next turn back within a 10-tick limit a round, like Call the Cue's | | |
| Snared | I counts as Restrained I. II also can't walk. III loses its next turn; a boss gets II | | |
| Disarmed | I: weapon attacks and weapon skills a die step down. II: it can't use them | | |
| Tangled | Tied to the nearest other unit of its side when it lands. After the Tangled unit walks, the tied one is dragged 1 (I) or 2 (II) tiles after it | | |
