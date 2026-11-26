# Polish roadmap: from systems to a finished game

**Draft for the owner's review, written 2026-11-02, with milestone status updated as work lands.** It takes over from `docs/direction/roadmap.md` after Phase 8: that file built the systems, and this one makes them a game. Checks are the IDs in `docs/direction/game_design_criteria.md` and `docs/ui/ui_game_readability.md`. Current faults are in `docs/direction/game_review_demo.md`.

## The goal

> **A hard tactical RPG where you build a small party through stats and gear, walk handcrafted dioramas on the same grid you fight on, and win by putting the right weapon in the right place on ground you made yours.**

**What the player should feel:**

| Essence | From | The player says |
|---|---|---|
| Difficulty | Dark Souls | "I lost, and I know what I'll do differently" |
| Attachment | Final Fantasy Tactics | "I built that unit. I'm going back for its gear" |
| Tactical strategy | Divinity: Original Sin 2, Fire Emblem | "I made that fire, pulled them into it, and it nearly went wrong" |
| Loot | Diablo | "That roll changes who carries what" |
| Level and map design | Dark Souls | "I want to see what's past that wall" |
| Classes and builds | Fire Emblem, Divinity: Original Sin 2 | "Next run I'll promote differently" |

**Two finish lines:**

1. **The demo:** the game as it stands, on its whole generated island, polished. A stranger installs it, loses, understands why, and wants another try. The owner's call on 2026-11-03: the map stays as generated, with no region limit and no length target.
2. **The full game:** more content on that base, held to the same standard.

## How the books shape this plan

My own summary, from the parts I read. Check the book before relying on a detail.

| Idea | Source | What it changes here |
|---|---|---|
| **Failure and punishment are different things.** Failing often is fine when each failure costs little time and invites a new approach | Juul, ch. 4 | Short runs, a checkpoint and fast restarts come before any added difficulty |
| **Success can come from skill, chance or time spent.** Each makes a different promise | Juul, ch. 4 | Test that a good player wins with weak gear, so levels never replace thinking |
| **Too little uncertainty makes the move obvious; too much disconnects results from choices** | Costikyan, ch. 6 | Dice stay, and forecasts stay exact. Tune by watching for both failures |
| **A degenerate strategy** is one option that is plainly best, and it often hides in how systems combine | Sylvester, Balance | Run a hunt for one before tuning anything else |
| **A real choice is balanced so the answer isn't obvious,** often by making players guess the future | Sylvester, Balance | Fix loot and skill offers by adding trade-offs, not power |
| **Flow gaps:** any stretch where the mind has nothing to work on, including animations and menu transitions | Sylvester, Decisions | Measure time spent waiting. Everything can be sped up or skipped |
| **Micromanagement and analysis paralysis** are the two classic turn-based failures, from decisions scoped too small or too large | Sylvester, Decisions | Watch both. Long enemy phases and many-unit shuffling are the risks here |
| **Smarter AI isn't automatically better,** because a predictable enemy lets the player plan ahead | Sylvester, Predictability | With no intent display, enemies must be learnable. Added as a test in M4 |
| **Starving players of information turns play into guessing** | Sylvester, Predictability | Hidden intent is fine only if ranges, rules and habits are all readable |
| **An experience has an interest curve** that can be drawn and judged | Schell, ch. 16 | Draw the demo's curve in M5 and fix its flat stretches |
| **Results should match what the player meant to do,** and every element should support one consistent feel | Swink, ch. 17 | Sets the bar for the feel pass in M7 |
| **Reinforcing loops reward whoever is ahead; balancing loops pull things back** | Sellers, ch. 2 | Check the loot and level loop can't run away, and that a lost unit can't start a death spiral with no way back |
| **Plan too little and work is wasted; plan too much and the plan breaks on reality** | Sylvester, Planning | Near milestones are detailed; far ones stay rough on purpose |

## Rules for the whole road

1. **A milestone ends with its exit test, not with its task list.** A failed test means more work on that milestone.
2. **Play it.** Every milestone from M2 on ends with a timed play session, and notes go in the review.
3. **Unknown isn't a pass.** A test nobody ran counts as failed.
4. **Fix what's there first.** Add a feature only if a failed test needs it.
5. **Cut before stretching.** If a milestone runs long, shrink the demo, not the standard.
6. **Respect what's decided.** Still out: bonds, rule-changing gear, enemy intent display, posture break, punish the wind-up, plan the fight before it starts, XCOM, Battle Brothers, Hades. Reopening one is the owner's call.

## The demo road

Time guesses are rough, for one owner working with Claude. Real numbers come after M2.

### M0. Make choices last (days)
**Built 2026-11-02. Passed in headless runs; the skill card and offers have not been seen on screen or played.**

**Why first:** nothing about builds can be judged while choices vanish.
- Store memory slot choices on the party member and in the save (review bug 1).
- Turn off sample spells and auto-learned skills; pick 1 of 3 at level-up (bug 2).
- Add `.gitignore`, remove tracked `.godot` and stray files, and repair the two tests that can't load (bugs 11, 13, 15).
- Run the unverified items from the last pass: two fights in one scene, the four prop actions, the equipment window while exploring.

**Exit test:** set a build, cross three locations and two fights, save, load: the build is unchanged. Passes A6 and C6.

### M1. Nothing looks broken (days)
**Built 2026-11-03.** Still open: the exit test's 1280 x 720 check (shots came out at 1920 x 1080), and charred `house_debris` still reads as a black lump in Ruined Hill scenes.

**Why now:** a broken-looking screen hides the design from anyone testing it.
- Unit panel: clip-free text, a readable HP bar, no AP or MV while exploring (bugs 3, 4, 8).
- Readable gear slots, and remove the unused row (bug 9).
- Enemies stand in their camps (bug 5). Audit scene centres for unreadable heroes (bug 6).
- Remove dead shop items (bug 7). Replace or remove the remaining placeholder boxes in the demo's region.

**Exit test:** 10 screenshots at 1280 x 720 show no clipped text, empty box, placeholder shape or unnamed lump. Passes F4, U10, O3.

### M2. Time it (a sitting)
**Why now:** this is the first time there's a whole thing to judge.
- **Play a full run from the editor (F5).** The game records it in `user://playtest_log.txt`: each location, fight length, unit turns, party HP, units lost. Add notes on boredom and confusion.

**Exit test:** a full run has no crash or dead end, and the targets below have first real numbers. Passes P4, P5.

### M3. The owner's rules (1 to 2 weeks)
**Built 2026-11-03; checked by tests and headless scenarios. The exit test needs play.**

**Why now:** these are the essence the owner named, and M2 shows how they should be sized.
- **Bench and checkpoint:** 4 in the field, the bench at the campfire last rested. A wipe loses the fallen and their gear, and the bench takes over there; with nobody on it, the run ends.
- **Rolled affixes and named uniques,** number trade-offs only. Rare drops recognisable at a glance.
- **Random growth by class, Fire Emblem style:** levels that visibly separate two units of a class. The sim says 3 levels add only 10 to 17 win-rate points.
- **Loop check:** can a strong party run away with it? Can one loss spiral into a hopeless run?

**Exit test:** after an hour, two units of one class play differently, and the player names which unit they least want to lose. Passes A1, A2, A5, L1, L2, L6, D3.

### M4. Hard and fair (2 to 3 weeks)
**Sim pass done 2026-11-03; the exit test below is still the owner's.** Mend and Cleanse cost more and recover slower, enemies are more numerous and tougher with depth, and the boss has more HP and a magic barrier. Balanced party at level 4 in the sim: depth 6 wins 90%, a lord 65%, the boss 35%; at level 7: 100%, 100%, 85%. Three Mages and an Acolyte still beat the boss 95% at level 4. The sim plays badly, so a person should do better than these numbers.

**The owner's break-it sheet** (write down what happens):
1. Try to win every fight the same way: one class, one weapon, fire every time. Does it keep working?
2. Fight the same enemy type three times. Can you say roughly what it will do next?
3. Each time a unit dies, say why in one sentence. "Bad luck" and "I didn't know" are bugs.
4. Skip gear rewards for a stretch. Can you still win by playing well?
5. Note any turn where you only shuffled units, or froze for a long time.

**Why now:** tuning before the rules above exist would be wasted.
- **Degenerate strategy hunt:** try to win every fight one way (one class, one weapon, fire every time). Anything that keeps working gets fixed.
- **Is the enemy learnable?** After three fights, can a player say roughly what an enemy type will do? No intent display, so habits must be readable.
- **Every death has a named cause.** Log each death in testing and write the reason down. "Bad luck" and "didn't know" are bugs.
- **Skill over gear:** a strong player wins the first half in weak gear.
- **Decision pacing:** note where turns feel like shuffling, or where you freeze too long.
- Tune the curve so the lord is the peak, with no wall before it.

**Exit test:** passes D1, D2, D4, D5, D6, T1 to T5, by an owner who is trying to break it.

### M5. A place worth walking (1 to 2 weeks)
**Why now:** the fights are settled, so pacing around them can be set.
- **Draw the interest curve** from M2's notes: hook, rests, rising tension, peak. Fix the flat stretches.
- **Road squares:** at most 2 road scenes between two stops; the other squares are folded (passed, a tick each). The map is unchanged. Built 2026-11-17: `docs/decisions/exploration/2026-11-17-road-encounters.md`.
- **Each fight's ground asks a question.** Check surfaces at the game's camera, which nobody has done yet.
- Decide what the first 5 minutes show.

**Exit test:** nobody asks "where do I go?" and no stretch over 2 minutes has no decision in it. Passes M1 to M6.

### M6. The basics of a game (about a week)
**Built 2026-11-03; tests pass. The exit test needs a person. Title screen is plain: a flat colour, and "TACTICS RPG" is still a placeholder name.**

- Title screen, pause, settings (audio, window), quit, save and resume. Key rebinding isn't in yet.
- Found text on the first roads teaches weapon conditions, ground and retreat (owner: no hints, no staged fight).
- Undo move.
- Remaining hover lines in fights.

**Exit test:** a person who hasn't seen the game finishes a fight unaided. Passes P2, P3, U2 to U5.

### M7. Feel (2 to 4 weeks; the main production risk)
**Code motion built 2026-11-03: it runs, but nobody has judged how it feels. The ear test is still the owner's.**

- **Art plan decided 2026-11-03: code motion, no new art.** The 32 px sprites stay, and still clash somewhat with the Synty scenery.
- Body motion for attacks, hits, deaths and heals; spell effects worth watching.
- **Ear test of every sound.** They were picked by file name.
- **Flow gap pass:** time enemy phases and transitions, then shorten or make them skippable.
- Music and ambience per area.

**Exit test:** a fight reads with eyes closed, and with sound off. Passes F1 to F3.

### M8. Strangers (ongoing, about 2 weeks minimum)
- Install export templates and make a build. Only people without Godot need it.
- Give the build to 3 to 5 people who haven't seen it. Watch without helping. Write down each first question.
- Fix the top problems, and repeat with new people.

**Exit test: the demo is done when** the targets below are met by people who aren't the owner.

## Demo targets

Starting values for the owner to confirm. M2 replaces the guesses.

| Measure | Target |
|---|---|
| Full run, learned player | Measure in M2. No limit set |
| Average fight | To set in M2. The sim shows 17 to 44 unit turns, likely too wide |
| First attempt | Usually lost |
| Learned player | Wins about half the time |
| Can name why they lost | Nearly always |
| Wants another try right after losing | Most testers |
| Finishes first fight unaided | All testers |
| Longest stretch with no decision | Under 2 min walking; under 15 s in a fight |
| Crashes or dead ends | None |

## After the demo: the full game

Deliberately rough. The demo will change these.

| Milestone | What | Exit test |
|---|---|---|
| **M9. Regions** | Each region given its own enemies and stories, one at a time | Each is recognisable from a screenshot and asks new questions |
| **M10. Content breadth** | Enemy variety (12 to 15 types was the roadmap's aim), items, events, class and promotion tuning across the whole run | Two full runs end with different parties and different stories |
| **M11. The long run** | Run length target, castle, final boss curve, endings, rivals' pacing, the island map and its failing overworld tests | The boss is the peak, not a wall |
| **M12. Replay** | Unlocks and difficulty tiers checked across many runs | A player starts run two by choice |
| **M13. Release** | Platform builds, performance, accessibility, store page, credits and licence checks | A stranger buys, installs and finishes it without contacting you |

## Open decisions

| # | Question | Blocks | My suggestion |
|---|---|---|---|
| 4 | **Average fight length** | M4 | Set after M2 |
| 7 | **Reaching strangers:** where do testers come from? | M8 | Friends first, then a small community |

## Not on this road

- New systems without a failed test behind them.
- Undecided roadmap ideas (shove and ledges, weather, weak points by facing, scars, party traits), unless a test calls for one.
- Fixing the overworld tests before M11; they affect the M map at most.
