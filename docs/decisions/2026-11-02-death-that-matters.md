# Death that matters — decisions

Owner answers of 2026-11-02 for roadmap Phase 7. The core rules are in `docs/superpowers/specs/2026-11-02-living-battlefield-design.md` section 5. All numbers are starting values for testing.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Who goes Down | Only the player's party. Enemies and rivals die at 0 HP | Rival Down rules would double the AI's work for something rarely seen, and it keeps fights short | Rivals feel too fragile |
| Everyone Down | The run is lost, because nobody can rescue | | Never expected |
| Fleeing with someone Down | They become a crystal at once, with a warning before you leave | The spec's "abandon them" choice, made visible | Never expected |
| AI against Down units | Moderate: it finishes a Down unit when nothing better is in reach, and otherwise prefers living threats | A brutal setting loses units faster than a player can learn the rules. It is one weight to raise | Death doesn't feel threatening |
| Named recruits | Eight, two per class, each with a name and one personal skill from the catalog. No bonds. Personal skills are plain skills, not rule-changers | Roadmap goal without a new system | The production plan exists |
| Portraits | The sprite's face, enlarged | Nobody is assigned to make portraits | The production plan exists |
| Starting units | The starting Fighter, Scout and Mage get names too | The first death should hurt | Never expected |
| Old saves | Unnamed members get a name on load. A fallen member on an old save stays alive rather than becoming a crystal | The owner's run stays playable | Never expected |

## Open / deferred
- The roadmap's test, "a player goes out of their way to recover a crystal", needs the owner's playtest.
- How often rivals reach a crystal is untuned; the spec expects it to be rare.
