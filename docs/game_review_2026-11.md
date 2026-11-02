# Game review and polish roadmap

Reviewed 2026-11-02, against the vision: a grid-based tactical RPG roguelike with the essence of Divinity: Original Sin 2 and Fire Emblem, on a medieval campaign.

**How this was reviewed, and its limits.** I read the code, data and design docs, looked at about 60 scene screenshots, and ran a combat simulation on the game's real rules. I have not played the game. Game feel scores are read from code and stills, so your own playtest overrides them. No game-review skill exists, so the structure below is my own.

## Verdict

**Overall: 4.5 / 10 against the vision.** It's a strong engine and a beautiful world with not enough game inside yet.

The rule systems are more ambitious than most indie tactics games, and the dioramas could carry a store page. But the player meets 5 enemies with one attack each, 16 pieces of gear with no effects, no characters, no story and **no sound at all**. Today it reads as a tech demo of a great game, and the gap is content and identity, not architecture.

It doesn't yet capture either inspiration. DOS2 is defined by surfaces and elemental chaos, and none exist. Fire Emblem is defined by characters you fear losing, and there are none.

## Scorecard

| Area | Score | One-line reason |
|---|---|---|
| **World and scenery** | 7.5 | Dioramas with stories and landforms; the real strength |
| **Core tactical rules** | 6.5 | Deep on paper, with parts that do nothing |
| **Combat feedback (visual)** | 6 | Real hit-stop, shake, knockback; no unit animation |
| **Run structure** | 5.5 | Generated world and rival race are original; little varies between runs |
| **Interface and clarity** | 5 | Good forecasts; no settings, pause menu or tutorial |
| **Party building** | 4 | Half the skills unreachable, and no real choices |
| **Character art** | 4 | 32 px two-way sprites, hue swaps, and they clash with the 3D |
| **Campaign and story** | 3 | Titles and 6 events; no plot, quests or dialogue |
| **Balance** | 3 | Difficulty curve is inverted and enemies barely scale |
| **Loot** | 3 | Flat stat bonuses only; nothing changes how you play |
| **Enemy variety** | 2.5 | 5 unit types, each with one attack |
| **Fire Emblem essence** | 2.5 | No named cast, bonds, or weight to losing someone |
| **DOS2 essence** | 2 | No surfaces, no environmental combos |
| **Enemy AI** | 2 | Walks to the nearest unit and hits it |
| **Audio** | 0 | 0 sound files and 0 audio players in the project |

## Game design

### Core tactics: 6.5

**Works:** action points, a charge-time turn order with delayed spells, facing and flanking, high ground, two-pool armor (physical and magic) that feeds Shred and Fracture stacks into cascading statuses, opportunity attacks, and hybrid spells that need two schools. That's a distinctive rule set.

**Broken or fake:**
- **AC does nothing.** `Rules.hit_chance` ignores it, yet it's on the equipment and tooltip screens, and `scale_enemy` raises it as if it mattered. This misleads players and wastes a scaling lever.
- **Resistance does nothing.** `APPLY_RESISTANCE_IN_TAKE_DAMAGE` is false, so the Disrupt status lowers a number nothing reads.
- **Missing verbs,** by your own `docs/skills.md`: pushes, leaps, taunt, stealth, overwatch, terrain creation, healing and cleanse. Of 26 catalog skills, **none heals**, and nearly all are "deal damage, maybe add a status".
- **Depth players may never notice.** Stacks, tiers and charge timing need the game to teach them, and there's no tutorial.

### Party building: 4

- **13 of the 26 skills can't be reached.** `DISCIPLINES` only offers warrior, ranger, cinder and torrent, so Rogue, Tempest, Verdant and Tremor can't be raised. Their skills exist and nobody can get them.
- **No skill choice.** `grant_class_skills` silently learns everything your ranks allow at battle start. Picking a build is the heart of DOS2, and here it happens to you.
- **Recruits have no identity.** The pool is the same 3 classes plus goblins and an orc.
- **Levels are thin:** +3 HP, and a stat point at levels 3, 5 and 7.

### Loot: 3

16 base items with 3 rarities that add flat numbers. No item has an effect, a set or a build hook, and rings differ only by barrier size. Roguelikes live on the item that changes your plan, and this game has none. The excitement of opening a chest is currently a +2.

### Enemies: 2.5 (variety), 2 (AI)

- Goblin, Goblin Archer, Orc, Orc Warlord, plus rival parties. Each has a single basic attack and no spells or skills.
- **The final boss is a stat block:** one attack, 90 HP. **It also has no sprite entry,** so it should draw as the placeholder.
- **AI** (`_run_ai`) picks the nearest hostile and its first damaging ability, moves to range and attacks. No focus fire, flanking, height use, kiting, retreat or objectives. Your flanking and high-ground rules are only ever used by the player, so fights are puzzles against a sleepwalker.
- **Theme mismatch:** the world is a human kingdom fading after a war, full of siege lines and bandit camps, but you fight goblins and orcs. There are no soldiers, bandits, knights or deserters.

### Run structure: 5.5

**The best original idea here:** rivals racing you for Sigils on a generated island, with the Abyss clock pushing the end. Exploring the same grid you fight on, as in Skald, also works well.

**Weak points:**
- Nothing persists between runs: no unlocks, no meta progression. Roguelikes need a reason to start run 2.
- With so little content, seeds change the layout but not the decisions.
- The rivals barely exist on screen. In one seed, Mira was out at tick 40 and Kael at tick 150. They need faces, dialogue and grudges to be a story.
- **Pacing is unmeasured.** The world has about 388 locations, and fights took 20 to 55 unit turns in the simulation. I can't tell you the length of a run. That's the first number you need.

### Campaign and story: 3

Scene titles and arrival lines give good flavour, but there are only **6 events**, no plot, no quests (`quest_giver` is a coloured box), no dialogue, no portraits and no ending beyond a screen. "Fading after a war" lives only in the scenery right now.

## Game balance: 3

The simulation used the real `Battle`, `Rules` and `Unit` code. It ran 30 fights per case on a flat map, with the 3 starting units in starting gear and the party also driven by enemy AI. A human with skills, gear and recruits will do far better, so **read the shape, not the absolute numbers**.

| Fight | Level 4 party: win, HP left | Level 7 party: win, HP left |
|---|---|---|
| Battle, depth 0 | 100%, 79% | 100%, 85% |
| Battle, depth 3 | 73%, 39% | 96%, 64% |
| Battle, depth 6 | 3%, 0% | 30%, 10% |
| Battle, depth 8 | 0%, 2% | 16%, 2% |
| Elite (depth 5) | 0%, 0% | 6%, 2% |
| Miniboss | 0%, 1% | 0%, 1% |
| **Final boss** | **70%, 27%** | **100%, 53%** |

(At level 1: depth 0 won 92%, depth 3 won 27%, from separate runs.)

**Findings:**
1. **The difficulty curve is inverted.** The boss is far easier than a late normal fight, because it brings only 2 escorts while depth adds extra enemies. The boss skips HP scaling, and the climax is a relief.
2. **Enemy count is the real difficulty.** `extra_enemies = depth / 3` hits a wall between depths 3 and 6. Extra bodies multiply incoming damage in a way +3 HP per level can't answer.
3. **Enemy damage never grows,** only HP and numbers, so late fights get longer and not more interesting.
4. **Levels and gear are weak answers.** Levels 4 to 7 add little at depth 6 and beyond. Real answers need to come from builds, which don't exist yet.
5. **Fights may run long.** Late fights took 40 to 55 unit turns with this dumb AI. Watch that in play.

## Game feel

### Combat feedback: 6

**Good:** `combat_director.gd` has real craft, with hit-stop on hit, crit and kill, kill slow-motion, camera shake, knockback, lunges, recoil, tile flashes and a hold-to-speed-up.

**Missing:** characters don't animate beyond walk frames. No attack, hit or death frames: a lunge is a sliding sprite, and death looks like hiding the unit. Spell effects are simple quads and particles built in code.

### Audio: 0

**This is the single largest feel problem in the game.** Half of all hit impact is sound. Hit-stop without a thump feels like lag. A quiet game also reads as unfinished within seconds, whatever the visuals do.

### Art direction: 4 for units, 7.5 for world

The scenery and characters come from different games: 32 px sprites with two facing directions against textured Synty 3D. Chests, gates, shrines and villagers are still coloured boxes. A Fire Emblem-style attachment needs faces, so even simple portraits would change the game.

### Interface: 5

The forecast box, battle log and aim undo are good. Missing: **settings, audio and key options, a pause menu, a tutorial, move undo, and an export preset** (the project has no `export_presets.cfg`, so nobody else can play it yet).

## Does it hit the vision?

| Pillar | Status | What's missing |
|---|---|---|
| **Tactical grid combat** | Partly | The rules exist; enemies don't use them |
| **DOS2: systemic chaos** | No | Surfaces, element combos, shoving, skill freedom |
| **DOS2: build freedom** | Half | Classless ranks exist; the choice doesn't |
| **Fire Emblem: attachment** | No | Named cast, portraits, bonds, real loss |
| **Fire Emblem: readability** | Partly | Forecasts are good; danger ranges unverified |
| **Roguelike replayability** | Partly | Generation works; content and meta don't |
| **Medieval campaign** | Visual only | Human enemies, story, factions |

## Roadmap

Ordered by value for effort. Each phase ends with something you can test by playing.

### Phase 0: stop the game lying (days)
1. Remove AC from the UI and `scale_enemy`, or make it matter. Decide the same for resistance. Recommended: turn resistance on, since Disrupt then does something, and remove AC.
2. Open up the 13 locked skills, or cut them.
3. Give the Warlord a sprite.
4. Fix the boss curve: more escorts and phases, and cap regular fights so they don't outgrow it.
5. Make an export preset and hand a build to one person.

**Done when:** every number on screen does something, and the boss is the hardest fight in the sim.

### Phase 1: sound (about a week)
Hit, crit, kill, miss, footsteps, UI clicks, one spell set, ambience per region, and one combat and one exploring music track. Licensed packs are fine.

**Done when:** a fight feels different with your eyes closed.

### Phase 2: enemies that fight back (1 to 2 weeks)
1. **AI:** target scoring (low HP, casters, flanks), archers keeping distance and seeking height, and melee protecting and surrounding.
2. **Roster:** human enemies first, to match the world: bandit, deserter, crossbowman, knight, hedge mage, war priest. Aim for 12 to 15 types, each with one signature ability.
3. **Bosses with phases and mechanics,** tied to their dioramas: the outpost warlord calls reinforcements, the fallen keep's knight uses its ruins.

**Done when:** you lose a fight because the enemy did something clever.

### Phase 3: the DOS2 layer (2 to 3 weeks; the biggest identity win)
1. **Surfaces:** fire, oil, water, ice, poison, steam, with reactions (oil + fire, water + lightning). You already have Wet and hybrid spells to build on.
2. **Shove and knock off ledges,** which your new heights and water make great.
3. Scenery in fights: explosive barrels, burnable tents and palisades.
4. Healing, cleanse and support skills.

**Done when:** players retell a fight as a story.

### Phase 4: builds and loot (2 weeks)
1. Let players choose skills at level-up, Slay the Spire style: pick 1 of 3.
2. Replace flat rarity with effects: "first attack each fight is a crit", "ignite on hit".
3. Aim for 40 or more items with 15 or more that change play, plus a few cursed trade-offs.

**Done when:** two runs end with obviously different parties.

### Phase 5: characters (2 to 3 weeks; the Fire Emblem layer)
1. 6 to 8 named recruits, each with a portrait, a personal skill, and a short backstory.
2. Campfire conversations and bonds that grant combat bonuses when adjacent.
3. Permanent death for the run, with a wound or rescue option. Decide this deliberately: it's the source of the tension you want.
4. Give the rivals portraits, taunts and a grudge if they beat you.

**Done when:** a player reloads, or wants to, because someone died.

### Phase 6: campaign and replay (3 weeks or more)
1. A simple plot, an inciting event, three acts and two or three endings.
2. Events: 6 to 40 or more, with choices that change later scenes and link to the scene stories.
3. Quests through the hub.
4. Meta progression: unlock recruits, starting items and difficulty tiers.
5. Replace the placeholder chests, gates, shrines and villagers.

### Phase 7: finish
Tutorial first fight, settings, pause, move undo, attack and death animations, spell effects, and a balance sim that plays with real skills. Measure run length and tune it to your target.

## Your first three moves

1. **Play one full run with a stopwatch** and note where you got bored. That's the one thing I can't do, and it tests everything here.
2. **Do Phase 0 and Phase 1.** Together they're the cheapest big jump the game will ever get.
3. **Pick your pillar for the next month.** Enemies and surfaces make it a great tactics game; characters make it a memorable one. I'd do surfaces first, since your scenes are already built to show them off.
