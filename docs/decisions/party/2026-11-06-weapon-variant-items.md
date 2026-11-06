# Weapon-variant items: decisions

Owner answers of 2026-11-06. The design is `docs/inventory/item_design.md` rule 5 and "Weapon-variant items". The owner asked to build without more questions, so the rows marked **assumed** were chosen by Claude and are open to change. All numbers are starting values.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| The idea | Some items read the wielded weapon: a core for any weapon, one line per weapon group, an optional family twist. Full morph per family is out | Build variety without a balance load per family | Cards get too long to read |
| Groups | Light melee (Sword, Spear, Dagger), heavy melee (Axe, Mace), ranged (Bow, Crossbow), staff | How a family plays, not its matchup | A new family is added |
| Tiers | Tier 1 basic, tier 2 from tier 1 parts, tier 3 with at least one tier 2 part. These nine are tier 3 | Owner's rule | |
| No health | No healing or lifesteal on these items | Owner's request | |
| Parked | Grapple Chain, Veil of Discord, War Drum (support) | Owner's request | |
| Parts and price | **Assumed:** two tier 2 parts each, total 400, category ARTIFACT | Matches the other tier 3 items (350 to 450) | `gear_sim` disagrees |
| Cleaver Teeth | **Assumed:** hits enemies only, an exception to "shapes hit allies too" | The owner's text said so; its extra hits pick enemies rather than cover tiles | The owner wants allies at risk |
| Crossbow after moving | **Assumed:** kept for Ember Edge and Reaper's Meter at 3 stacks | The owner's text said so; both need setup first | Crossbows always take these items |
| Where the numbers live | **Assumed:** `WeaponVariants.CARDS` and the code under it, not `ItemPassive` fields | Per-group numbers don't fit one passive's fields; card and code sit in one file | A designer wants to tune them in the Inspector |
| AC down | **Assumed:** each Sundering Chain stack is +5% to hit for every attacker | The game's AC only matters above its base, so lowering AC would often do nothing | |
| Repeats and cleaves | **Assumed:** count as landed hits for the other items; never repeat or cleave again; no second Energy pip | Keeps the chain finite and readable | One build loops these too well |

## Open / deferred
- The AI doesn't plan around these items, and the forecast's damage number doesn't include their bonuses.
- Rivals' build lists (`data/rivals/build_lists.gd`) don't buy them yet.
- `gear_sim` has not been run on them.
