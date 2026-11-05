# Game design criteria

What this game must do to be good at what it is trying to be. Check any design or build against this list; each line can be answered yes or no. Interface and scene rules are in `docs/ui/ui_game_readability.md`, and the owner's choices are in `docs/decisions/`, including `docs/decisions/direction/2026-11-02-demo-direction.md`.

**Where the ideas come from:** the owner's design books, in my own words, plus the owner's decisions. I read parts of them, not all: Juul's chapter on how games make players fail, Costikyan's design chapter, and the section headings of Sylvester, Schell, Swink and Sellers. Togelius and *The Rule Book* were not used. Treat a source name as a pointer, and check the book before leaning on a detail.

## The game in one sentence

> A hard tactical RPG where you build a small party through stats and gear, walk handcrafted dioramas on the same grid you fight on, and win by putting the right weapon in the right place on ground you made yours.

**Inspirations, and only what each one gives:**

| Game | What it gives |
|---|---|
| Final Fantasy Tactics | Attachment through a unit's stats and gear; permanent death; class growth |
| Divinity: Original Sin 2 | Surfaces and elements that combine; building through skills |
| Fire Emblem | Readable enemy ranges and forecasts; classes and promotion. Not bonds |
| Dark Souls | Hard but fair; learning from death; a story found, not told; handcrafted places |
| Diablo | The chase for a better roll |

## 1. Difficulty

The aim is hard, not unfair. Juul separates how often you fail from how much failing costs you, and fairness can come from skill, chance or time spent. This game wants skill first.

- **D1. Every loss has a cause the player can name,** and could have seen before committing.
- **D2. Failure teaches.** After a wipe, the player has a concrete idea to try next.
- **D3. Punishment fits the failure.** Losing a unit costs that unit. A wipe costs progress back to a checkpoint. A wipe with nobody left on the bench ends the run. Lost time stays proportionate: a wipe never costs more than the stretch since the last checkpoint.
- **D4. Skill beats time.** A strong player can win with weak gear. Fighting more never replaces thinking.
- **D5. Luck stays second.** Dice change a plan, but one bad roll doesn't decide a well-played fight.
- **D6. Difficulty climbs,** and the last fight is the peak, not a sudden wall.
- **D7. Measured:** a new player usually loses the first attempt; a player who has learned wins about half the time. Needs real players.

## 2. Tactics

Sylvester treats a decision's quality as what matters: it needs readable information, real consequences, and no single best answer. Costikyan warns of two opposite failures: too little uncertainty makes the right move obvious, and too much makes outcomes feel unconnected to what you did.

- **T1. Every turn has a positioning decision.** Where you stand matters as much as what you press.
- **T2. No dominant strategy.** If one approach wins every fight, it is a bug.
- **T3. The information is there.** Hit chance, damage, reach and reasons are readable before committing. Enemy plans stay hidden, by the owner's decision.
- **T4. Fights differ.** Two fights in a run ask different questions, through enemies, ground or objective.
- **T5. Enemies punish mistakes** using the same rules the player uses.
- **T6. Fight length fits.** Long enough for a plan to pay off, short enough to stay tense. Target to be set by the first timed run.
- **T7. Systems meet.** Weapon, ground and position change one another's results. A mechanic that touches nothing else is out (the roadmap's fit test).

## 3. Attachment

The owner's answer: a player cares about a unit because of its **stats and equipment**, as in Final Fantasy Tactics. No bonds, no portraits, no dialogue. So the build itself must be worth losing.

- **A1. Units grow apart.** Two units of one class differ after an hour, in numbers the player can read.
- **A2. Investment is visible.** Levels, stat gains, skills and worn gear show on the unit, and growth feels like a gain, not +3 HP.
- **A3. Loss is real and permanent.** A lost unit takes its growth with it; its gear can be recovered.
- **A4. Rescue is possible.** There is a window to save a fallen unit, and a player will take a risk to do it.
- **A5. Replacing is not free.** A new recruit is plainly weaker than what you lost.
- **A6. Choices stick.** Anything the player sets on a unit stays set.

## 4. Loot

The owner's answer: rolled number affixes by rarity and rare named uniques with extreme trade-offs. No rule-changing gear: if it needs "when", "if" or "instead", it is out.

- **L1. Finding something is exciting.** A rare drop is recognisable at a glance.
- **L2. Rolls differ.** Two items of one base can suit different units.
- **L3. Choices are real.** A 1-of-3 offer is sometimes hard, and skipping is sometimes right.
- **L4. Gear changes decisions.** Move, range, charge speed and the like change where you stand, not only a damage number.
- **L5. Nothing is dead.** Every item for sale or dropped does something in the current game.
- **L6. Comparison is instant.** You see better or worse before taking an item.

## 5. Classes and builds

The owner's rule: a class sets weapons, armor, move and home disciplines; an outside discipline stops at rank 1.

- **C1. A class is recognisable by how it plays.**
- **C2. Promotion is exciting,** and choosing between its two paths is a real choice.
- **C3. The player makes the build.** Which skills a unit carries is the player's choice, never automatic, and each choice costs something else.
- **C4. Two parties differ.** Two runs end with parties that play differently.
- **C5. Every reachable skill has a use** somewhere, and no skill is a plain upgrade of another.
- **C6. Sample or test content is not in the real game.**

## 6. Level and map design

Scene rules are in `docs/exploration/set_dressing_rules.md`. Schell's lenses on functional space and the interest curve apply here, as does Dark Souls' handcrafted sense of place.

- **M1. Each place says what happened** in one sentence, with no text.
- **M2. Each fight's ground asks a question:** height, chokepoints, surfaces, cover.
- **M3. Enemies stand where the story puts them,** in their camp, not lined up on a road.
- **M4. Walking is never empty.** Each stretch offers a fight, a find, a choice or a view. If nothing would happen, cut the square.
- **M5. Pacing has a shape.** Tension and rest alternate, climbing to the end.
- **M6. You know where you can go,** and you see where you have been.

## 7. Feel

Swink treats feel as real-time control, simulation and polish working together. This game is turn-based, so its "control" is the gap between a click and a response.

- **F1. Every input answers within a beat.**
- **F2. Hits have weight:** sound, stop, motion and number arrive together.
- **F3. Waiting is short.** Enemy turns and animations can be sped up.
- **F4. Nothing looks broken.** No clipped text, empty boxes, placeholder shapes or unreadable blobs.

## 8. Demo finish

- **P1. A stranger can install and start it.** It needs an exported build.
- **P2. A stranger can finish a fight unaided.**
- **P3. It has the basics of a game:** a title screen, pause, settings, quit, save and resume.
- **P4. It has an end:** the last fight closes the demo with a clear result.
- **P5. No crash or dead end** in a full run.

## How to use this

Mark each line pass, fail or unknown. Unknown means nobody has tested it; it does not count as a pass. Fix difficulty, tactics and attachment failures before polish, except where polish hides the design from view. The current marks are in `docs/direction/game_review_demo.md`.
