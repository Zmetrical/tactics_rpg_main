# Scene automation — decisions

Generating exploration scenes from what the five approved samples share (`miniboss_2`, `battle_1`, `junction_1`,
`forest_1`, `village_1` in `tools/scenes/showcase.py`; rules in `docs/exploration/set_dressing_rules.md` section 16).

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| First batch | Fight rooms only | Played most; the samples teach them best | Fight rooms are approved |
| Variety | Hand-made "big idea" skeletons per region; the generator builds the detail, dressing and variations on them | The big idea is what the owner approves or rejects, and a script is weakest at inventing it | A region's skeletons feel repetitive |
| When | Ahead of time, into scene files that can be previewed and hand-edited (`metadata/hand_edited` is never overwritten) | Each one can be checked | — |
| Start | One region, 2 rooms, then the owner reviews | A wrong rule costs 2 scenes | — |
| First region | Deep forest | `forest_1` gave trees, roots and platforms to build from | — |
| First big idea | **The Fallen Giant**: a ravine with a colossal fallen tree across it as a high bridge, an upturned root wall at one end, a stream below | Reshapes the whole map, two levels to fight on, unlike the oak chapel | — |
| What the 2 rooms prove | One idea generated twice, so the variation can be judged | Tests the generating itself | — |

**Replaces** "Hand design: all 279 scenes get their own layout" in `2026-11-27-map-redesign.md`.

## Open / deferred
- Fight room size — **assumed** 23 x 21, as the keep, river, gorge and forest samples.
- Road pieces, other room kinds and the other regions — deferred; no road piece has a sample yet.
- Output — **assumed** the scene preview's showcase tab until approved, then they replace the old room scenes (the recorded rollout rule).

## Built
- 2026-11-28: `python tools/scenes/generate.py` writes `showcase/giant_1` and `giant_2` (The Fallen Giant, seeds 14 and 18, picked to differ). Awaiting the owner's review.
- 2026-11-28 (later): the owner asked for a focal object **on a primary landscape**; `giant_1` is now The Mountain Crossing and `giant_2` The Flood Ford.
- 2026-11-28 (later): second idea, The Overgrown Watch, written as `showcase/watch_1` (flooded ditch round a rock hill, forest) and `watch_2` The Split Watch (burnt, rock ravine, fallen turret). The second environment was assumed, not asked. Awaiting the owner's review.
- 2026-11-28 (review): the owner rejected that pair (roads on every side, biome changed unasked, the second a reskin). Now: both forest, `ways N and S` only; `watch_1` polished (siege tower, wreckage, hill face), `watch_2` remade as The Fallen Watch (the tower lying across a gully).
- 2026-11-28 (second review): standing siege tower (drawbridge onto the hill) replaces the toppled slope; one broken roof over the whole watchtower head; plain ground patches with the foliage kept; `watch_2` banks two levels higher and trees on both sides.
- 2026-11-28 (third review): the `watch_1` tower looked small; remade seven tiles wide with two storeys that can be stood on (hall on the knoll, upper floor at level 10) and an outside stair.
- 2026-11-28 (fourth review): no stair or platform on posts, no extra rafters on the broken roof; the second storey is a watch ledge at level 14 up a ladder. **Replaces** the height cap of 10 for decks only (`MapLoader.MAX_DECK_ITEM`).
- 2026-11-28 (fifth review): no roof; `watch_1` tower is open-topped with solid sides and back and a crenellated parapet, the fighting top two tiles deep (ten tiles) at level 14. **Replaces** the one-tile ledge and the roofed head.
- 2026-11-28 (sixth review): the tower still looked thin from the side; one tile deeper (z1..5), the fighting top 5 x 3.
