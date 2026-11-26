# Road encounters: decisions

The owner's answers, 2026-11-17, after a play test. **Goal: walking a road between two stops loads at most 1-2 scenes (road encounters). The map does not change.** Each encounter should matter to the run, and the walk between stops is about provisioning (the HP and flasks you carry into the next fight), not about things to do.

**What the play test found (seed 1):** 388 locations, 81 rooms and 307 road squares. Roads between two rooms by length: 1 square 16, 2 squares 60, 3 squares 18, 4 squares 19, 5 squares 6, 11 squares 2. So 45 of 121 roads load more than 2 scenes. Every road scene rolls a random fight (20-35%), and the party crossed 5 to 10 scenes before its first real fight.

**"Hades" was an example of weight, not a model:** each encounter matters to the run. The roadmap's "Hades: not used" stands. Exits do not preview what lies ahead.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| The map | Unchanged. The island, its roads and every road dot on the overview (M) stay as generated | Owner: "do not shorten the road on the map, just the encounter" | |
| Road scenes | At most 2 scenes per road between two stops. A longer road's other squares are folded: the party passes them without loading their scene | Owner: "lessen it to 1-2" | a road needs a third scene to read |
| World time | A folded square still costs its tick: crossing it moves rivals and bands as before | Owner: rival timing stays as tuned | |
| Rewards | Same run total of EXP and gold: fewer road scenes mean fewer road fights, so each one pays more | Owner: in the play test units were still level 1 after 3 fights | the first timed run |
| Road scenes otherwise | Unchanged: random rolls, lairs, content props and rival meetings work as before, on the scenes that load | The owner asked for fewer road scenes, not new road rules | road fights feel too rare or too common |
| Existing saves | Keep working: folding is worked out from the world when it loads, so the save and the world cache don't change | Protects the run in progress | |

## Open / deferred
- **Assumed:** a rival or wandering band standing on a folded square stops the party there, and that scene loads. Actors are not one of a road's 1-2 scenes.
- **Assumed:** which squares stay as scenes: squares that must (a lock, a gate, bridge or stair, a junction of 3+ roads) first, then squares with content (lair, event, chest, gold, shrine, trap), then evenly spaced plain squares, up to 2. A road with more than 2 must-keep squares keeps them all.
- **Assumed:** content on a folded square is skipped. With 2 scenes per road, most content fits.
- **Assumed:** the Abyss start (round 40) and rival pacing stay as tuned.
- The reward multiplier is set from a count of road fight chances per run before and after folding, not guessed.
