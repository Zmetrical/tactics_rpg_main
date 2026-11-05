# Demo review

**A snapshot of 2026-11-02.** Many faults listed here were fixed by milestones M0 to M7 in `docs/direction/polish_roadmap.md`. For what exists today, read `docs/features.md`.

Reviewed 2026-11-02 against `docs/direction/game_design_criteria.md`. Replaces the scores of the first review, which came before Phases 1 to 8.

**How this was reviewed, and its limits.** I read the code, ran 27 test scripts, the balance sim and 20 forced fights in headless runs (seeds 1 to 3), and looked at 3 screenshots. **I have not played the game, and nobody has played Phases 1 to 8 for the roadmap's tests.** Fun, difficulty and pacing are therefore marked unknown, not passed. The sim's party is driven by enemy AI, so its numbers show only the shape.

## Verdict

**The systems are there. The demo isn't yet.** Rules, AI, surfaces, classes and death are built and their tests pass. But three things stand between this and a demo:

1. **A build choice doesn't last.** Memory slot choices reset at every location, and skills arrive automatically. This undercuts the build freedom and attachment you asked for.
2. **It looks unfinished on first sight.** Clipped HUD text, a full HP bar that looks empty, and no title screen, pause or settings.
3. **Nobody has timed a run.** The whole island is the demo (owner's decision), and there is no bench or checkpoint yet.

## Marks against the criteria

| Section | Mark | Why |
|---|---|---|
| Difficulty | Unknown, one failure | Rules support it. Checkpoint and bench don't exist (D3). The final boss wins 90 to 97% in the sim, next to 50 to 63% for a miniboss (D6) |
| Tactics | Unknown | Forecast, ranges, weapons, surfaces and AI are built. T1, T2 and T4 need play |
| Attachment | **Fails A6, weak A1 and A2** | Memory choices don't persist. A level gives +3 HP and a stat point only sometimes. Permadeath and crystals are built |
| Loot | **Fails L2 and L5; L1 weak** | Rarity adds flat numbers, with names like "Common Iron Helm". No affixes or uniques yet. Dead items in the shop |
| Classes and builds | **Fails C3 and C6** | Skills are learned automatically, and sample spells are granted in real play. Classes and promotion are built |
| Level and map | Mixed | Diorama stories are strong. M3 and M4 have problems (see below) |
| Feel | **Fails F4** | Hit-stop and sound exist. HUD and scene faults are visible at once |
| Demo finish | **Fails P1, P2, P3, P4** | No export test, tutorial, pause, settings or real title screen. No demo ending |

## Bugs

Each was seen in a run, a screenshot or the code.

### High

| # | Bug | Where | Evidence |
|---|---|---|---|
| 1 | **Memory slot choices are lost** at every new location and after every fight or level-up. They live only on the `Unit`, which is rebuilt, and neither the member nor the save stores them. My in-place fight end rebuilds Units too, so it adds more resets | `scripts/battle/unit.gd:80`, `scripts/progression/party_unit.gd`, `scripts/explore/run_save.gd` | Code; no field stores them |
| 2 | **Skills and sample spells are given automatically in real play.** `grant_class_skills` and `grant_sample_spells` default to true, and `scenes/run/explore.tscn` doesn't turn them off. "Sample content" is running in the real game | `scripts/battle/battle_view.gd:107`, `:110` | Code. How many spells each caster really gets needs a check in play |
| 3 | **A full HP bar draws near black,** so 32/32 looks empty | `ui/hud/unit_panel_3d.gd` | Screenshot. Cause not traced |
| 4 | **Unit panel text is clipped:** "ALDRIC, FIGHTER MF", "SH", "BARRIE". The panel also covers the scene right beside the party | `ui/hud/unit_panel_3d.gd:20` (`FLAT_W`) | Screenshot |

### Medium

| # | Bug | Where | Evidence |
|---|---|---|---|
| 5 | **Enemies stand single file by the road,** not in their camp, in the one camp room I looked at | Location 1, seed 1, `battle_2.tscn` | Screenshot |
| 6 | **A scene's centre can be unreadable:** a black spiky lump and a dithered mass of thin lines | Location 81, seed 1, `t_none_1.tscn` | Screenshot. Which models isn't traced |
| 7 | **The shop sells dead items.** Dice items have no use without the dice board, and the navigation record says they should be out of stock. A mana potion is sold, though nothing else in the game code mentions mana | `scripts/run/run_tuning.gd` (`SHOP_CONSUMABLES`) | Code and search |
| 8 | **Exploring shows combat values:** "AP 0/8", "MV 0/4" on the unit panel, and an Esc button that does nothing | `ui/hud/battle_ui.gd` `show_exploring` | Screenshot. From my HUD work |
| 9 | **Gear slots show cryptic initials:** "LO", "OH", "IR", "LG". A row of empty slots above them is never used | `ui/hud/hotbar.gd` | Screenshot |
| 10 | **A tent turns see-through with nothing clearly behind it.** May be the cursor's position | `scripts/explore/foreground_fade.gd` | Screenshot, unconfirmed |
| 11 | **Two tests can't load.** `board_sim_test.gd` and `rival_fairness_test.gd` fail on `Identifier not found: RunState`, so rival fairness and the board sim aren't being tested | Through `scripts/battle/battle_view.gd:151` | Test run |

### Low (not in the demo's path, or repo health)

| # | Bug | Where |
|---|---|---|
| 12 | Overworld tests fail: `overworld_tunnels_test` (every checked tunnel column wrong on 2 seeds), `overworld_castle_test` (4), `overworld_anim_test` (3), `overworld_prefab_test` (1), plus failures printed before timeouts in the dressing and fog runs. These affect the M map at most. 7 overworld tests hit my 240 s limit, so they are only part-run | `scripts/tools/overworld_*_test.gd` |
| 13 | No `.gitignore`: 1973 `.godot` files are tracked, so every editor session dirties git | Repo root |
| 14 | The roadmap says `art/explore/` isn't in git, but 730 of its files are | `docs/direction/roadmap.md` |
| 15 | Leftovers: `scenes/run/run_map.tscn4928098491.tmp` is tracked, and `scripts/tools/map_preview.gd` is a stale stub | |

### Fixed since this review (M0)
Bugs 1, 2, 11, 13 and 15. Bug 14's roadmap line is corrected. Sample spells are off and skills are picked, so real fights now start with fewer skills: the balance sim doesn't cover this.

**Also found in M1:** potions have no effect at all, and the equipment window still shows four consumable slots with nothing to put in them.

### Fixed during this review
Both were my own faults from the last pass: the empty white box at the top of the screen, and clipped bar labels ("LASI", "ROUI"). The new labels haven't been seen on screen yet.

## Unfinished

**Missing for a demo:**
- Bench and checkpoint (your new rule)
- Rolled affixes and named uniques (your new rule)
- Skill choice for the player
- Title screen: it uses `stub_screen.gd`, labelled in its own code as a placeholder
- Pause, settings, quit to menu, tutorial or first-fight teaching, undo move
- Attack, hit and death animations; spell effects are still code-built placeholders

**Built but never tested by a person (roadmap tests still open):**
- Phases 1 to 8, including sound, which was picked by file name without being heard
- How surfaces look at the game's camera
- The export: `export_presets.cfg` is untested, and no 4.7.2 export templates are installed
- Run length, the first number the demo needs

**From my last pass, still unverified on screen:** title card, reward popup, the shared HUD in a real fight, the equipment window while exploring, the four new prop actions, and two fights in one scene.

**Placeholder boxes left:** gate, ward, sealed door, lift, ledge, plate.

**Road squares (roadmap gap 1):** about 300 of 388 locations. M4 needs an answer.

## Balance snapshot

Sim party is AI-driven with starting gear, 30 fights per case. Shape only.

| Fight | Level 4: win, HP left | Level 7: win, HP left |
|---|---|---|
| Battle, depth 0 | 100%, 69% | 100%, 75% |
| Battle, depth 3 | 67%, 29% | 80%, 45% |
| Battle, depth 6 | 50%, 14% | 67%, 27% |
| Battle, depth 8 | 37%, 9% | 47%, 19% |
| Elite, depth 5 | 53%, 22% | 63%, 36% |
| Miniboss | 50%, 23% | 63%, 33% |
| Final boss | 3%, 1% | 10%, 3% |

**Reading it:** the curve now climbs, which fixes the old inversion. Levels still add little: 3 levels move a win rate about 10 to 17 points. That agrees with attachment being weak. An elite is no harder than a depth 6 battle. The final boss jumps sharply, but it's outside the demo. Fights run 17 to 44 unit turns, so check that against a stopwatch.

**Update after M4's sim pass (2026-11-03):** with 4 in the field and one skill pick a level, depth 6 is 90% and 100% at levels 4 and 7, a lord 65% and 100%, the boss 35% and 85%. The table above is from before that.

## Polish order

Ordered so each step makes the next one testable.

**1. Make choices last (days).** Fix bug 1. Turn off auto-learn and sample spells (bug 2); skill choice needs one design answer first.

**2. Fix what looks broken (days).** Bugs 3, 4, 5, 6, 8, 9. Remove dead shop items (7). Add `.gitignore` (13).

**3. Time it.** The map stays as generated. Export templates and a build wait until strangers test it.

**4. Play it with a stopwatch.** This is the most useful single step. Nothing past here can be judged without it, and it answers run length, fight length and difficulty.

**5. Build the owner's new rules (1 to 2 weeks).** Bench and checkpoint, then rolled affixes and uniques, then stronger level growth, so A1 and A2 can pass.

**6. The basics (about a week).** Title screen, pause, settings, teaching in the first fight, undo move.

**7. Feel (ongoing).** Attack, hit and death animations; spell effects; the sound check.

**8. Give it to someone who has never seen it,** and watch without helping.

## Questions for the owner

1. **Bench:** answered, see `docs/decisions/direction/2026-11-02-demo-direction.md`.
2. **Skill choice:** today every skill your ranks allow is learned, and you choose what to memorize. Should learning also be a choice (for example, 1 of 3 at level-up), or should memory slots be the only choice?
