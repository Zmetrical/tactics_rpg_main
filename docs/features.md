# Features of the current build

Everything the game does today, checked against the code on 2026-11-05 (branch `exploration-mode`, including uncommitted work). When this file and a code constant disagree, the code wins: fix this file. Why each choice was made is in `docs/decisions/`.

**How far this is proven:** most of it passes test scripts and headless runs. The owner has played exploration phases E0 to E5. The later systems still await the owner's test, as `docs/direction/roadmap.md` lists. Numbers are starting values.

## The run

1. **Title:** New Run, Continue (when a save exists), Settings, Quit. Unlocked extras appear here.
2. **World build:** a new seed generates the island once, behind a loading screen (about 25 seconds), then caches it.
3. **Explore** locations on foot. Each exit you take is one world tick, and rivals and bands move on ticks.
4. **Fight** on the same grid, in place. Win spoils, EXP and levels.
5. **Take 2 Sigils** from region lords to pass the castle gate, climb the wards, and fight the Orc Warlord in the keep.
6. **End:** after the Warlord, a wordless choice: take the crown, break it, or leave it. Losing ends the run; so does a rival killing the boss first.

The run starts with 3 named units (Aldric the Fighter, Kit the Scout, Ysolde the Mage) and 80 gold.

## Exploration

| Feature | How it works | Code |
|---|---|---|
| Locations | 279 authored scenes: 86 rooms, 177 road squares, 16 castle, picked per location by seed | `scenes/explore/`, `scripts/explore/scene_picker.gd` |
| World | One location per board space, about 370 to 410 per seed, with exits joined by the generated graph | `scripts/explore/explore_world.gd` |
| Movement | Click to walk. No WASD. Followers walk the leader's trail, and members can split up | `scripts/explore/explore_view.gd`, `party_trail.gd` |
| Regions | Six looks, plus the castle: Deep Forest, Cliff Terraces, River Valley, Lavender Grove, Village Basin, Ruined Hill | `data/run/explore_regions.gd` |
| Scenery | Handcrafted dioramas from the owner's Synty models; tall props fade when in front of a unit | `docs/exploration/set_dressing_rules.md`, `foreground_fade.gd` |
| Camps | Enemies stand in fight rooms and spot you within 4 tiles with line of sight | `scripts/explore/combat_switch.gd` |
| Starting a fight | Being spotted opens a title card, then Deploy. Clicking an enemy twice within 8 tiles attacks first: they lose their first turn and Deploy is skipped | `combat_switch.gd`, `ui/explore/encounter_title.gd` |
| Road scenes | A road between two stops loads at most 2 scenes (`ROAD_SCENES_MAX`). Its other squares are folded: the party passes them without loading their scene, still a tick each, and stops on one only where a rival or band stands. Kept first: locks, gates, bridges, stairs; then content squares; then evenly spaced. The map is unchanged. Decision: `docs/decisions/exploration/2026-11-17-road-encounters.md` | `scripts/explore/road_fold.gd`, `explore_view.gd` `_pass_folded` |
| Random encounters | Road scenes only (folded squares never roll): 20%, 28% or 35% by depth, falling with visits, never under 6%. A won fight keeps a square quiet for 6 ticks | `scripts/explore/encounter_roll.gd` |
| Fleeing | Get every living member onto an exit strip at the end of a player turn. Not from elite, lord or castle fights | `explore_view.gd` |
| Usable props | Chest, pouch, cache, shrine, signpost, traveller, trader, recruiter, quest board, fallen crystal. Each has a bobbing marker and a hover line | `scripts/explore/explore_content.gd`, `interactable.gd`, `use_marker.gd` |
| Scene props | Search carts and crates, drink at a well, warm at a campfire, take from a weapon rack. Each kind once per location | `explore_content.gd` |
| Traps | Hidden plates: a WIS check within 2 tiles notices them, and stepping on one makes everyone save DEX | `explore_content.gd` |
| Locks | Rubble, gates, wards, sealed doors, lifts and ledges; keys and quests; hidden roads to search for; the castle gate needs 2 Sigils | `explore_content.gd`, `scripts/board/board_rules.gd` |
| Events | 40 written events, many with class-only options | `data/run/board_events.gd` |
| Overview map | M shows the voxel island: visited rooms and revealed roads, read-only, under fog of war | `scripts/world/run_map_view.gd` |
| Saving | Written at every location change and whenever the scene settles. Deleted on victory or defeat | `scripts/explore/run_save.gd` |

## Combat

Details: `docs/combat/combat_stats.md`, `docs/combat/action_points.md`, `docs/combat/defense_system.md`.

| Feature | How it works |
|---|---|
| Rolls | Tabletop terms: d20 + modifier against AC, or the target's d20 + modifier against a DC. 5% a point. 20 always hits and crits, 1 always misses. Dice show on the profile cards; Space speeds them up |
| Action Points | Max 5, +4 a turn. Attacks, skills and spells 2, axe 3. Dash, Jump, Disengage 1. Walking: 1 AP buys Move/2 tiles |
| Energy | Battery of 4 typed pips plus 1 Borrow slot. Earn at most 1 pip a turn by landing an action on an enemy. Falling with 2 or more pips Ruptures, hitting everyone nearby |
| Armor and Barrier | Resistance in points: a hit is cut by A / (A + 15). Skills and items give Armor Up / Barrier Up buffs |
| Stacks | Damage builds Armor Shred (physical) or Fracture (magical), cap 5. A type not fed since the unit's last turn is lost at its turn start |
| Status tiers | Some skills spend stacks: Weakened below 3, Crippled at 3 (Slowed or Strained), Broken at 5 (Stunned or Silenced) |
| Reactions | A hit that leaves a unit at 3 or more stacks opens a window. Each side may answer with one Instant: 1 AP plus the Instant's cost. Instants: `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md` |
| Opportunity attacks | Leaving a melee unit's side draws a swing if it saved 1 AP. A prompt asks the player |
| Move actions | Dash, Jump, Disengage and Pass Energy always take the last 4 bar slots |
| Undo move | Esc takes back this turn's walk until an action happens or HP is lost |
| Danger view | Hover an enemy for its move and attack tiles. Hold W for every enemy attack tile. There is no intent display |
| Charged skills | Some land after a delay, on a tile or following a unit (L, or the TILE / UNIT buttons) |
| Playback | Attacks play on the live map, with no scene swap: `docs/combat/seamless_combat.md` |

### Weapons

Strong matchup: +25% damage. A met condition gives Advantage: 2 dice keep the better, plus a damage step. Source: `scripts/battle/weapons.gd`, `Rules.weapon_condition`.

| Weapon | Attack | Strong against | Advantage when |
|---|---|---|---|
| Sword | 1 tile | Unarmored | No one else is next to the target |
| Spear | Every tile of a straight line, allies too | None | An ally is beside you |
| Axe | 3-tile arc in front, allies too; 3 AP | Plate | 2 or more enemies are next to you |
| Mace | 1 tile, pushes 1 tile; 3 damage instead if blocked | Mail | The target's back is blocked |
| Dagger | 1 tile; walking away afterward draws no attack | Mail | You stand behind the target |
| Bow | Arcs over units; not adjacent | Unarmored | The target is at maximum range |
| Crossbow | First unit in a straight line; not adjacent, not after moving | Plate | You shoot from higher ground |
| Staff | Free basic spell of its school, range 4, no Energy | None | The target stands on the school's ground |

From behind gives +10% to hit, and high ground +5%. Disadvantage comes from attacking uphill, an obscured target, or a ranged attack with an enemy adjacent.

### Ground

Source: `scripts/battle/battlefield.gd`. Surfaces affect every side. Fire spreads only through oil, brambles and props, not bare ground.

| Surface | Lasts (rounds) | Slows | Advantage for |
|---|---|---|---|
| Water | 3 | No | Torrent, Tempest |
| Oil | 4 | Yes | Cinder |
| Fire (1d6 on entry and at turn start) | 2 | No | Cinder |
| Ice | 2 | Yes | Torrent |
| Smoke | 2 | No | Tempest |
| Brambles | 3 | No | Verdant |
| Rubble | Whole fight | Yes | Tremor |

- **How they draw:** fire is voxel mounds and flame cubes (`Stage3D._update_embers`). Water is a sheet of voxel columns that fills the tile, so a pool is one wave: it moves in whole colour steps, rings spread from drops, and it sinks low under a unit (`Stage3D._update_pools`, `shaders/water_surface.gdshader`). A Torrent water cast raises the same sheet over its tiles (`CombatDirector._water_swell`). The rest are a painted tile each.
- **Burning props:** wood, cloth and living props burn, by scene name. Stone doesn't.
- **Scene opportunities** (`scripts/battle/opportunities.gd`): at most one per scene, 2 AP, from beside the object, and enemies use them too. Fire the Engine, Topple the Wall, Spill the Barrels, Open the Sluice, Cut the Bridge, Fire the Stacks. The last check found no room with sluice or wood bridge objects as grid props, so those two may not appear.

## Party and builds

| Feature | How it works | Code |
|---|---|---|
| Classes | 4 lines of 3: Fighter to Knight or Champion, Scout to Assassin or Marksman, Mage to Battlemage or Stormcaller, Acolyte to Druid or War Priest. Promotion at level 4 | `data/run/class_table.gd`, `scripts/progression/classes.gd` |
| Levels | Cap 8. EXP by fight type. Random growth by class, Fire Emblem style; a level that rolls nothing gives the class's best stat | `data/run/progression_tuning.gd`, `progression.gd` |
| Disciplines | 8: Warrior, Rogue, Ranger, Tempest, Torrent, Cinder, Verdant, Tremor. A class sets its home disciplines; an outside one stops at rank 1 | `scripts/skills/discipline.gd` |
| Skills | Pick 1 of up to 3 at each level, and one to start. Memory slots decide what a unit carries. Details: `docs/combat/skills.md` | `scripts/skills/skill_catalog.gd`, `party_unit.gd` |
| Recruits | 2 offers at hubs and shops, 40 + 15 x level gold. Named people with one personal skill. No portraits, no bonds | `data/run/recruits.gd`, `recruit_logic.gd` |
| Field and bench | Party cap 5, 4 in the field. The bench waits at the campfire last rested, or the hub, and gets half EXP | `RunState`, `explore_view.gd` |
| Permanent death | At 0 HP a player unit goes Down and counts down 3 of its turns. A rescue costs 2 AP and the rescuer's flask charge, and restores 25% HP. At 0 it becomes a crystal that holds its gear; rivals can take it | `scripts/progression/crystals.gd` |
| Party wipe | The fallen and their gear are lost, and the bench takes over at its campfire. With nobody on the bench, the run ends | `explore_view.gd` |
| Flask | 1 charge per unit, heals 50%, refilled by resting (H) | `data/run/board_tuning.gd` |
| Campfire | Rest heals 40% of max HP once per visit and refills flasks. Combining from parts in hand, and the stash | `scripts/run/campfire_screen.gd` |

## Loot and gear

Items are fixed: there is no rarity, no affixes and no rolled names. Slots, stash, key pouch, item effects, recipes, shops and reward tiers are built (`docs/inventory/itemization.md`, Stages 1 to 3). The full catalog of new items follows in Stage 4: until then the current items carry a category and tier, the nine T2 weapons build from their T1 (T1 + 60 gold, 90 in all), and one stand-in artifact, Last Light, exists.

| Feature | How it works | Code |
|---|---|---|
| Rewards | Choose 1 of 3 cards, or skip for gold. A card is upgraded 15% of the time at the start, rising to 40% at the boss's depth, else basic. At least 2 are usable, about 1 in 6 is cursed, and artifacts never appear. A taken card goes to the first member with a free slot, else the stash; with no room the card stays open. The boss gives everything. Events, chests and digs draw from the same pool, never cursed | `scripts/run/loot.gd`, `reward_screen.gd` |
| Gold | Start 80. A battle pays 50 to 75 plus 12 a layer, an elite double, the boss 100. A road fight pays 1.25 times (`ROAD_GOLD_MULT`) and 8 EXP instead of 6, for the folded road squares. Rivals start with 80 too | `scripts/run/run_tuning.gd` |
| Cursed items | A labelled number trade-off, always removable. Never in shops | `loot.gd` |
| Equipment | Primary and Secondary weapons, 6 Main slots, 3 Backpack slots, a shared 12-slot stash and a key pouch. Only Primary and Main count. In a fight a swap or a move costs 1 AP on the unit's own turn. While exploring moves are free, also between units. The stash opens at campfires and shops | `scripts/inventory/`, `ui/inventory/equipment_window.gd` |
| Item actives | Click an item's cell on the hotbar to aim its active, like an ability. It costs AP, has a cooldown shown on the cell and earns no Energy. Surfaces use the usual reactions. The AI scores them too | `scripts/battle/item_effects.gd`, `ui/hud/hotbar.gd` |
| Consumables | Item actives that use up their stack, shown on the cell. A healing one is free while exploring. Only the Health Potion has an effect so far | `item_effects.gd`, `data/abilities/items/` |
| Passives and auras | Always on from Primary or Main: auras, first-hit effects, deterministic on-hit effects, charges. Copies don't stack. The card and forecast state them. No item in a real run has one until the catalog arrives; `combat_preview` gives samples. Rules: `docs/combat/combat_stats.md` | `scripts/inventory/item_passive.gd`, `item_effects.gd` |
| Shops | Every shop sells the same list, unlimited: every basic and consumable and every upgrade, plus artifacts from depth 6. Never cursed or enemy-only items. A catalog by category shows the item, what it builds from and into, and buttons to Buy, Combine, or Buy missing and combine. Selling pays half the total price, a stack whole. One party member at a time; Gear and stash opens the equipment window | `scripts/run/shop_logic.gd`, `camp_counter.gd`, `ui/inventory/catalog_panel.gd` |
| Combining | Parts come from the member's slots first, then the stash, and the fee is paid then. Primary and Secondary only feed a weapon line. The result takes the slot a part left, else the stash. A combine works with every slot and the stash full. Shops and campfires only; a campfire can't buy missing parts | `scripts/inventory/recipes.gd`, `catalog.gd` |

## Enemies and rivals

| Feature | How it works | Code |
|---|---|---|
| Roster | Goblin, Goblin Archer, Orc Brute, Orc Warlord (boss), Bandit, Deserter, Crossbowman, Knight, Hedge Mage, War Priest | `data/units/`, `data/biomes/` |
| AI | One scoring brain with 6 role weightings: brawler, hunter, coward, marksman, guard, caster. It weighs targets, position, height, ground and safety | `scripts/battle/ai_brain.gd`, `ai_roles.gd` |
| Rivals | Kael, Mira and Sable race you for the Sigils and the boss, with GOAP planning and fog of their own. No faces or dialogue. At a shop each member buys the next affordable step of its class's build list, combining as it goes; only the party's first member buys the artifact at the end. A weapon step is bought only when it hits harder than the Primary, and is then wielded. The lists name current items until the catalog arrives | `scripts/rival/`, `data/rivals/build_lists.gd`, `board_ai.gd` |
| Meeting a rival | Fight, or negotiate: Pass, Toll, Trade, Truce. Beaten rivals drop gold, keys, Sigils and gear | `scripts/rival/negotiation.gd` |
| Wandering bands | Groups that spawn out of sight, move on ticks and hunt | `scripts/board/board_ai.gd` |
| Abyss | From round 40, the boss grows 5% a round up to double, and encounters rise. 4 ticks make a round | `data/run/board_tuning.gd` |

## Story and replay

| Feature | How it works | Code |
|---|---|---|
| Found, not told | Item descriptions, arrival lines and events. No cutscenes, quest log or tutorial screens | `data/run/found_text.gd` |
| Private lore | Keeps the text consistent. Never quoted in the game | `docs/story/world_background.md` |
| Endings and unlocks | Each new ending unlocks one thing, in order: more recruits, a starting item, the hard road. Stored outside the run save | `scripts/run/profile.gd` |

## Interface

| Feature | How it works | Code |
|---|---|---|
| One HUD | The same bar while exploring and fighting. Exploring, abilities are greyed and the big button reads USE. Details: `docs/ui/hotbar.md` | `ui/hud/` |
| Forecast | Attack preview with every reason for its numbers, also shown for 1 second before an enemy strikes | `ui/hud/forecast_box.gd`, `Rules.explain` |
| Cards | One hover card per item and skill, written from its numbers | `ui/inventory/item_text.gd`, `ui/hud/ability_card.gd` |
| Pause and settings | Esc pauses. Settings hold volume and window mode, on every screen with F10 | `ui/shared/pause_menu.gd`, `ui/shared/sound_panel.gd` |
| Sound | Hits, UI, music for exploring and combat, ambience by biome. All CC0, picked by file name and not yet ear-tested | `scripts/audio/sound_catalog.gd`, `audio/CREDITS.md` |

### Controls

| Input | While exploring | In a fight |
|---|---|---|
| Left click | Walk, select, use a prop | Choose, aim, confirm |
| Esc / right click | Back, pause | Back one aim step, undo the walk, pause |
| Mouse wheel | Zoom | Zoom |
| 1 to 5, Tab | Select a member, next member | |
| A S D F G H, Z X C V B N | | Pick a skill cell: the skill block's top and bottom rows. Each cell shows its key (`Hotbar.SPELL_KEYS`). Q and E turn the camera, so no skill sits on them |
| 1 2, 3 4 | | Pick a weapon cell: the weapon block's top and bottom rows (`Hotbar.WEAPON_KEYS`) |
| Alt (hold) | | The skill card beside the unit shows its full rules; let go for its compact top |
| 1, 2, 3 | | Spell tier while a tiered spell is aimed (before they are weapon keys) |
| F | Use the prop beside the selected member | |
| G | Regroup | |
| H | Drink a flask | |
| L | Level-up cards | Tile or unit lock on a charged skill |
| K | | Overwound Spring: wind up a charged skill (also the WIND button) |
| M | Overview map | |
| I | Gear and skills | Gear and skills |
| W | | Hold to show every enemy attack tile |
| Click the log tab | | Open or close the battle log above it: a fixed height, the lines grouped under one header per unit turn ("TURN 5 · YSOLDE"); the wheel jumps a turn at a time (`ui/hud/log_history.gd`) |
| Space | | Speed up dice and enemy previews |
| F10 | Settings | Settings |

## World generator

The voxel island is built from the board graph: terrain, regions, sites, castle, roads, then fog. The game shows it as the overview map, and the exploration world is built from the same data. Its rules and history are in `docs/archive/overworld/`.

## Built but not used by new runs

- **Dice board play:** `dice.gd` and `board_space_markers.gd` remain for tests. `EXPLORE_MODE` in `data/run/explore_tuning.gd` sends new runs to exploration. `turn_director.gd` is marked the same way, but exploration still reuses its handlers.
- **Sample Aeromancy spells:** off in real play. The spell framework stays: `docs/combat/spell_system.md`.
- **Dice items:** the items exist, but shops don't stock them. Mana Potion is stocked but has no effect yet.

## Dev tools

| Tool | Use |
|---|---|
| `scenes/run/combat_preview.tscn` | Combat test bench with no world or save |
| `scenes/run/explore_scene_preview.tscn` | Browse exploration scenes; Tab edits them (scene editor) |
| `scripts/run/playtest_log.gd` | Records each session to `user://playtest_log.txt` |
| `EXPLORE_SHOT=<png>` | Screenshot a location |
| `EXPLORE_START=<location>`, `SEED=<n>` | Start at a location or seed |
| `EXPLORE_AUTOWALK=<n>`, `EXPLORE_AUTOFIGHT=win\|lose\|flee\|surprise` | Scripted smoke runs. They can write the save: read "Protect the save" in `README.md` |
| F11, F12 | Castle and rival debug overlays on the overview map |

## Known gaps

- **Not played:** most systems since exploration E5, how surfaces read at the game's camera, and every sound.
- **Export:** the preset is untested, because no 4.7.2 export templates are installed.
- **Art:** the 32 px sprites still clash somewhat with the Synty scenery. Attack motion is code only.
- **Title:** "TACTICS RPG" is a placeholder name, on a plain screen.
- **AI:** it doesn't set up ground for later attacks or plan to build stacks, and its reactions stay rare.
- **Island generator:** some of its tests fail, deferred to milestone M11 in `docs/direction/polish_roadmap.md`.
- **Assumed rules:** each decision file lists its own under "Open / deferred".
- **Key rebinding:** not built.
