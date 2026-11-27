# Village signs and interiors — decisions

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Scope | Tavern, shop and smithy only, with signs and interiors, on the village sample (`showcase/village_1`) first. Every other house is decor | Owner: only the important ones open | The three work and the look is approved |
| Signs | A model sign above the door with the trade's pixel glyph, facing the camera; lit door and warm windows, awning, goods outside; a name card when the party walks up | Octopath-style model signage; a side-hung sign is edge-on from the fixed camera | The camera turns |
| Going inside | The village drops away and the interior builds around the party, as in the room-to-room crossing (`2026-11-14-seamless-world.md`). Leaving brings the village back | Seamless; the room may be bigger than the house outside | — |
| Variety | One reused room per trade with spots for keeper, tables, shelves and goods; two or three layouts; props, goods and people rolled from a seed, so a village stays the same on return | Owner: reuse scenes, change values | A trade needs its own mechanics |
| Tavern | The recruits already rolled for the place (`recruit_offers`) sit at the tables | Changing the units changes who you see | — |
| Shop stock | The same full list everywhere (unchanged), plus one random featured deal per shop: 25% off, buyable once | Recipes need every part buyable | — |
| Smithy | The shop panel showing only weapons and armour. No forging mechanic | A use without a new system | A forging mechanic is wanted |
| People inside | Keepers and recruits shown as the 2D unit sprites. **Replaces** "People: no figures" in `2026-11-02-seamless-explore-readable-props.md` for interiors | Sprites exist now | — |
| Village layout | Rearranged so the three doors and signs face the camera, unblocked | The tall house's door and the smithy are partly hidden | — |
| Playable where | The village sample through Explore test first; the real run's shop and village rooms only after approval | The owner's run stays safe | Approved |
| Village size | 26 x 26 (**2026-11-28**) | Comfortable to walk; doors away from the edges | — |
| Signs (changed) | About half the first size, flat beside the door at head height (**2026-11-28**) | The first ones covered the house fronts | — |
| Tavern building | The great mill in the middle, with a stair to quarters upstairs where some recruits stay. No resting there | The largest building; resting would change the healing balance | A paid rest is wanted |
| Tavern's second floor (replaces the separate quarters scene) | A real floor in the tavern's own scene, up a walkable stair; only the floor the leader stands on is shown (**2026-11-28**) | Owner: an actual 2nd floor, focus on the current floor | Another building needs two floors |

## Open / deferred
- Wiring into the real run (shop and village rooms, save of the featured deal) — deferred until the sample is approved.
- Fights inside interiors — **assumed** none; they are safe rooms.
