# Roadmap to 10

Fixes the findings of the first game review (November 2026, now only in git history). Written 2026-11-02. Each phase gets its own spec and task plan when you start it; this file sets the direction and the order.

**A 10 means best in its class at what this game is trying to be,** not the most content of any game in the genre.

## Start here (new session)

**Read in this order:** `docs/features.md` for what the game does today, this file, `docs/decisions/combat/2026-11-02-living-battlefield-design.md`, `docs/exploration/set_dressing_rules.md` for scenery, `docs/ui/ui_game_readability.md` and `docs/direction/game_design_criteria.md` for what every design is checked against, `docs/direction/game_review_demo.md` for the current demo list.

**Where things stand:**
- **Phase 1 is built except the export test,** which the owner deferred until a shareable build is wanted. `export_presets.cfg` is committed but untested, because no 4.7.2 export templates are installed. Its playtest hasn't happened. AC now lowers hit chance and resistance is on. The living battlefield design is approved by the owner.
- **Weapons and classes are decided:** `docs/decisions/combat/2026-11-02-weapons-and-classes.md`. It replaces this file's Advantage proposal and weapon table where they differ, and its open list needs answers before the Phase 3 plan.
- **Phase 2 (sound) is built and awaits the owner's ear test.** Every cue has a CC0 file (`audio/CREDITS.md`). The files were picked by name, without being heard, so some may need swapping in `scripts/audio/sound_catalog.gd`.
- **Phase 3 (weapons and classes) is built and awaits the owner's test.**
- **Phase 4 (enemies that think) is built and awaits the owner's test.** Decisions: `docs/decisions/combat/2026-11-02-enemies-that-think.md`.
- **Phase 5 (surfaces and the battlefield) is built and awaits the owner's test.** Physical attacks read the weapon's condition; magic reads the ground: `docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`. How surfaces look at the game's camera has not been checked by anyone.
- **Phase 6 (rewards and builds) is built and awaits the owner's test.** Decisions: `docs/decisions/party/2026-11-02-rewards-and-builds.md`.
- **Phase 7 (death that matters) is built and awaits the owner's test.** Decisions: `docs/decisions/party/2026-11-02-death-that-matters.md`.
- **Phase 8 (campaign and replay) is built as found, not told, and awaits the owner's read and test.** No plot told, no rival faces or lines: `docs/decisions/story/2026-11-02-found-not-told.md`.
- **The AP and Energy economy is built and awaits the owner's test:** `docs/decisions/combat/2026-11-03-ap-energy-economy.md`, rules as built in `docs/combat/action_points.md`.
- **Itemization is designed and not yet built,** on branch `itemization`: `docs/inventory/itemization.md`, decisions in `docs/decisions/party/2026-11-05-itemization.md`. It replaces the Phase 6 gear and reverses the rejection of rule-changing gear.
- **Next step: `docs/direction/polish_roadmap.md`,** which takes over from Phase 9 (draft for the owner's review).

**This roadmap alone reaches about 7.5, not 10** (an estimate, not a measurement). Six gaps had no design when this was written:
1. **Exploring road squares.** About 300 of about 388 locations are road squares, and nothing says what makes walking them interesting beyond fights and class events. Partly answered 2026-11-17: a road loads at most 2 scenes, the rest are folded (`docs/decisions/exploration/2026-11-17-road-encounters.md`).
2. **Attachment without bonds.** Permadeath only hurts if players care about the unit.
3. **Loot's hook.** Rule-changing gear was rejected and nothing replaced it, so what makes 1 of 3 choices feel different? Decided 2026-11-05: the owner reversed that rejection, see `docs/inventory/itemization.md`.
4. **Weapons and classes.** Half the combat identity; should come before surfaces. Decided, see `docs/decisions/combat/2026-11-02-weapons-and-classes.md`.
5. **Production plan.** Who makes sprites, portraits, animation, effects and music.
6. **Length targets.** Target run length and fight length.

| Area | Now | After this roadmap (estimate) |
|---|---|---|
| Core rules | 6.5 | 8.5 |
| World | 7.5 | 8.5 |
| DOS2 essence | 2 | 8 |
| Audio | 0 | 8 |
| Enemy AI | 2 | 8 |
| Combat feedback | 6 | 8 |
| Interface | 5 | 8 |
| Enemy variety | 2.5 | 7.5 |
| Balance | 3 | 7.5 |
| Run structure | 5.5 | 6.5 |
| Character art | 4 | 6 |
| Campaign | 3 | 6 |
| Loot | 3 | 5.5 |
| Fire Emblem essence | 2.5 | 5.5 |

From 8 to 10 comes from watching real people play.

**How the owner wants to work:**
- New mechanics must grow out of existing systems and never feel shoved in. Question them on design choices before building.
- Be fully critical. Don't assume "FE" or other short names: confirm them.
- Don't re-propose rejected ideas: traps as a mechanic (2026-11-08), posture break, punish the wind-up, plan the fight before it starts, bonds, enemy intent display, XCOM, Battle Brothers, Hades.
- Undecided, not rejected: shove and knock off ledges, spend less act sooner, weather from moods, weak points by facing, scars that stay, party composition traits.

**Careful with:**
- **`run_save.dat` is the owner's save.** The explore scene and `EXPLORE_AUTOFIGHT` write to it, and it must never be deleted. `EXPLORE_SHOT` and the scene preview don't save.
- `art/explore/` is in git today, about 730 files. `tools/import_synty.py` rebuilds it from the owner's Unity projects.
- Check `git status` for what's uncommitted before assuming anything is saved.

## The game this roadmap builds

> You walk a diorama on the same grid you fight on, then win by putting the right weapon in the right place, on ground you've turned to your advantage. Lose someone, and their crystal stays on the island for a rival to take.

**Combat signature, equal weight:** weapons decide who you attack, surfaces decide where.

### Your decisions

| Topic | Decision |
|---|---|
| Weapon conditions | Wargroove's conditional crits become **Advantage** in this game |
| Surfaces | Equal partner to weapons, from DOS2 |
| Death | Permanent, **inspired by Final Fantasy Tactics**, not Fire Emblem |
| Bonds | **None** |
| Enemies | **No intent display.** They read like Fire Emblem and think like DOS2 |
| Rewards | Slay the Spire style: choose equipment from a set |
| Classes | Fire Emblem style class system |
| Not used | XCOM, Battle Brothers, Hades |

**Assumption to correct:** I read "FE tactics" as Fire Emblem. All references to other games come from my memory, so check details before copying a rule exactly.

## Fix the Advantage rule first

Your rule is good for this idea, because `Rules.get_roll_mode` is "the single place" that decides Advantage. But today it would make weapon conditions nearly worthless, for three reasons:

1. **Flanking already gives Advantage,** and sources never stack. A flanking spear gains nothing from its own condition.
2. **Advantage only rerolls the hit.** It takes 75% to 94%, and it barely matters on an accurate weapon. Damage stays the same.
3. **Facing makes flanking too easy.** `is_flanking` counts beside and behind, so half the tiles around a target already qualify.

**Proposed change:**
- Advantage also raises damage by one step, so it pays off even when you would have hit. Crit chance already rises through the second roll.
- Flanking becomes **behind only**, or gets its own smaller bonus.
- Each weapon's condition becomes the main Advantage source, so it's worth planning for.
- The forecast names the reason: "Advantage: braced beside ally".

## Weapons

Every weapon has a **matchup** and a **condition**. Matchups use armor type: unarmored, mail, plate, mounted. This needs new data, since `Item` has no weapon family today.

| Weapon | Strong against | Advantage when |
|---|---|---|
| Sword | Unarmored | The target already acted since your last turn, or you hit first this round |
| Spear | Mounted | Beside an ally with a spear |
| Axe | Plate | The target is below half HP |
| Mace | Mail | The target has Shred stacks |
| Bow | Unarmored | You didn't move this turn |
| Crossbow | Plate | Firing from higher ground |
| Dagger | Mail | Behind the target |
| Staff (magic) | By element | The target stands on a matching surface |

These are starting values for testing.

**Surfaces connect here:** water makes targets Wet, ice breaks footing, and a Staff gets Advantage on a matching surface. Weapons and surfaces then feed each other instead of competing.

## Mechanics from outside the genre

**The fit test.** A mechanic only gets in if it uses at least two systems you already have and changes where someone stands or what they risk. Anything else is shoved in.

**Approved by you,** designed in `docs/decisions/combat/2026-11-02-living-battlefield-design.md`:

| Mechanic | Borrowed from |
|---|---|
| Crystals on the island (gear only) | Final Fantasy Tactics, Dark Souls, Shadow of Mordor |
| Elements meet materials | Breath of the Wild |
| Scene opportunities | Hitman |
| Class-only event choices | FTL |

**Rejected by you:** plan the fight before it starts, posture break, punish the wind-up. Rule-changing gear was rejected too, then reversed on 2026-11-05 (`docs/decisions/party/2026-11-05-itemization.md`).

**Not yet decided:** spend less, act sooner (FF Tactics), weather from your moods (Advance Wars), weak points by facing (Monster Hunter), scars that stay (Noita), party composition traits (Teamfight Tactics).

## Track A: game design fundamentals

These decide whether the game is good.

| Area | Now | What a 10 looks like | Phase |
|---|---|---|---|
| Core rules | 6.5 | Every number matters; every turn has a positioning decision | 1, 3 |
| Weapons and classes | 4 | You can recognise a class by how it plays; every promotion is exciting | 3 |
| Enemy AI | 2 | Enemies punish mistakes, protect casters, use height and avoid fire | 4 |
| Enemy variety | 2.5 | Each type asks a different question, and bosses are remembered | 4 |
| DOS2 essence | 2 | Players retell fights as stories | 5 |
| Balance | 3 | Difficulty climbs steadily, and the boss is the peak | 1, then every phase |
| Loot | 3 | Choosing between rewards is a real decision | 6 |
| Death and stakes | n/a | A lost unit hurts, and you go back for them | 7 |
| Run structure | 5.5 | Two runs end with different parties and different stories | 6, 8 |
| Campaign | 3 | The kingdom's story is told through scenes, events and rivals | 8 |

## Track B: polish

These make a good game feel finished. Most wait until the design is proven, except sound.

| Area | Now | What a 10 looks like | Phase |
|---|---|---|---|
| Audio | 0 | Hits feel heavy with your eyes closed; each region sounds different | 2 |
| Combat feedback | 6 | Attack, hit and death animations; spells worth watching | 9 |
| Character art | 4 | Sprites and portraits belong with the scenery; four-way facing | 9 |
| Interface | 5 | Settings, pause, undo move, danger ranges, clear reasons on every forecast | 3, 9 |
| Onboarding | 0 | A first fight teaches matchups, Advantage and posture by doing | 9 |
| World and scenery | 7.5 | No placeholder boxes; each region is unmistakable | 8, 9 |

## Phases

Estimates are rough guesses. **Each phase ends with a playtest,** and a failed test means fix it before moving on.

### Phase 1: honest rules (Fundamentals, days)
- Remove AC or make it matter. Turn resistance on, or remove it.
- Fix the boss curve, and cap how fast enemy count grows.
- Give the Warlord a sprite. Open or cut the 13 locked skills (Phase 3 replaces this access with classes).
- Make an export preset so others can play.

**Test:** every number on screen does something, and the boss is the hardest fight in the sim.

### Phase 2: sound (Polish, about a week)
Hits, crits, kills, misses, footsteps, UI, one spell set, region ambience, and combat and exploring music.

**Test:** a fight is readable with your eyes closed.

### Phase 3: weapons and classes (Fundamentals, 2 to 3 weeks)
- The new Advantage rule, weapon families, armor types, matchups and conditions.
- **Classes, Fire Emblem style:** each sets weapon families, armor, movement and disciplines, with promotion at a set level. The current level cap is 8, so class tiers must fit or the cap must rise.
- Forecast explains every bonus.

**Test:** without being told, a new player moves a unit to get a named Advantage.

### Phase 4: enemies that think (Fundamentals, 2 to 3 weeks)
- **AI scored like DOS2:** it weighs targets, position, height, surfaces, Advantage and survival, and it uses its abilities.
- **Readable like Fire Emblem:** no intent display. Instead you can check an enemy's move and attack range at any time.
- Human roster first: bandit, deserter, crossbowman, knight, hedge mage, war priest. Aim for 12 to 15 types.
- Bosses with mechanics tied to their scenes.

**Test:** you lose a unit because the enemy made a good decision, and you can see how you should have prevented it.

### Phase 5: surfaces and the battlefield (Fundamentals, 3 to 4 weeks)
- Surfaces, reactions and material tags on props, then scene opportunities (design doc steps 1 to 5).
- Healing and cleanse.
- Shove and falling are still undecided.

**Test:** players retell a fight as a story. Surfaces stay readable at the game's camera distance and pixel level. **This is the riskiest phase for clarity, so prototype it on one scene first.**

### Phase 6: rewards and builds (Fundamentals, 2 weeks)
- Choose 1 of 3 equipment rewards. Aim for 40 or more items that differ by more than stats (rule-changing gear was rejected, so this needs its own design).
- Cursed items with a trade-off.

**Test:** two runs end with obviously different parties.

### Phase 7: death that matters (Fundamentals, 1 to 2 weeks)
- FF Tactics countdown and rescue with a flask charge; crystals hold gear only.
- Crystals stay on the island, and rivals can take them.
- Named recruits with portraits and a personal skill. No bonds.

**Test:** a player goes out of their way to recover a crystal.

### Phase 8: campaign and replay (3 weeks or more)
- A simple plot told through scenes, with two or three endings.
- 40 or more events, with class-only choices.
- Rivals with faces and taunts, who react to what you did.
- Replace placeholder chests, gates, shrines and villagers.
- Unlocks between runs. Hades is out as a model, so this stays simple: recruits, starting gear and difficulty.

**Test:** a player wants a second run the moment the first one ends.

### Phase 9: final polish (Polish, ongoing)
Animations, spell effects, tutorial first fight, settings, undo move, sprite and portrait pass, and a balance sim that uses real skills. Measure run length and tune it to a target you choose.

**Test:** someone who has never seen the game finishes a fight without help.

## Rules for the whole roadmap

1. **Playtest every phase.** The sim shows the shape of balance, not the fun.
2. **Clarity beats depth.** Every Advantage, matchup and surface effect must be visible before you commit to the move.
3. **New mechanics pass the fit test,** or they don't go in.
4. **Fundamentals before polish,** except sound.
5. **Don't build all of it at once.** After Phase 5, stop and ask if the game already plays the way you imagined.
