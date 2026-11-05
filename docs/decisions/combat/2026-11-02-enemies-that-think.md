# Enemies that think — decisions

Owner answers of 2026-11-02 for roadmap Phase 4. All numbers are starting values for testing.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| New enemy types | Six humans now: bandit, deserter, crossbowman, knight, hedge mage, war priest | Roadmap's first roster; the rest of the 12 to 15 waits | The production plan exists |
| Enemy art | Recolors of existing sheet characters, as the goblin and Warlord do | Nobody is assigned to make sprites yet | The production plan exists |
| AI brain | One shared scorer with different weights per type | Each type asks a different question without a separate AI for each | Types feel alike in play |
| Example weights | Bandits hunt the weakest unit, knights hold the front, crossbowmen seek height, hedge mages keep their distance | | Playtests |
| AI by depth | Same intelligence at every depth. Difficulty comes from enemy stats and numbers | A mistake is punished the same way all run, so players can learn | Early fights feel unfair |
| What the AI knows | Only what the player can see, with the same hit chances as the forecast. It never knows upcoming rolls | The player can reason about what it will do | Never expected |
| How ruthless | No mercy: it may focus fire, finish wounded units and go for casters. Hurt ranged enemies back away | The roadmap's test is losing a unit to a good decision | Permadeath feels unfair in play |
| Checking enemy range | Hovering any enemy shows its move and attack tiles, at any time. Holding one key shows the combined danger zone of all enemies. No intent display | Fire Emblem's readability; intent display stays rejected | Never expected |
| Bosses now | The Warlord gets one mechanic: at half HP his horn calls two orcs into his scene | Other scene-tied bosses need Phase 5 surfaces | Phase 5 |
| Difficulty | Lower enemy stats so the boss is winnable in the sim and fights stay within 20 to 55 unit turns | The sim already had the boss at 0 wins of 30 before smarter AI | The owner's playtest |

## Code today

`Battle._run_ai` walks to the nearest hostile and uses the first usable damaging non-spell ability, then ends its turn. It ignores targets, height, Advantage and survival. It never casts `SpellDef` spells. No enemy-range display was found in `battle_view.gd`.

## Open / deferred
- Surfaces in the AI's scoring wait for Phase 5, which adds them.
- The remaining enemy types of the 12 to 15 wait for the production plan.
- The owner has not played Phases 1 to 3, so the difficulty target rests on the sim alone.
