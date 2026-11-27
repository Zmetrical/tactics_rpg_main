# Tactics RPG

A hard tactical RPG roguelike in Godot 4.7 (GDScript, GL Compatibility renderer).

> You walk a diorama on the same grid you fight on, then win by putting the right weapon in the right place, on ground you've turned to your advantage. Lose someone, and their crystal stays on the island for a rival to take.

## The game

A party explores a generated island, one handcrafted location at a time, and races rival parties. Exploring and fighting share one grid, with no scene swap. Two Sigils from region lords open the castle gate, and killing the castle's boss wins the run.

**Every feature of the current build is listed in [`docs/features.md`](docs/features.md),** with its rules, controls and code.

## Where it stands

Roadmap Phases 1 to 8 and the AP and Energy economy are built. Most still await the owner's test, and the export test is deferred. The next step is `docs/direction/polish_roadmap.md`, a draft for the owner's review. Status per phase is in `docs/direction/roadmap.md`, under "Start here". Current faults are in `docs/direction/game_review_demo.md`.

## Run it

Requires Godot 4.7.2. Open the folder in the editor, or run:

```bash
godot --path .
```

The main scene is `scenes/run/title.tscn`. A new seed generates a world first, which takes about 25 seconds.

| Scene (run with F6) | Use |
|---|---|
| `scenes/run/combat_preview.tscn` | Combat test bench: no world, no run, no save. Build new combat here first. |
| `scenes/run/explore_preview.tscn` | Exploration test bench: walk exits, jump to a location, open every run screen. No island build, never writes the save. |
| `scenes/run/explore_scene_preview.tscn` | Browse every exploration scene. Set `EXPLORE_SCENE=<path>` to open one first. Tab opens the scene editor (`docs/exploration/set_dressing_rules.md` section 15). |
| `scenes/run/explore_prop_preview.tscn` | Browse every exploration prop (scenery, kits, interactables) a family at a time, with footprints. Set `EXPLORE_PROP=<path>` to open its family first. |
| `scenes/run/map_prefab_preview.tscn` | Browse the overview map's voxel prefabs (sites, set pieces, castle) with every variant and the footprint, pivot and door markers. Set `MAP_PREFAB=<name>` to open one first. |

## Protect the save

**`run_save.dat` holds the owner's run. Never delete it.** The explore scene and `EXPLORE_AUTOFIGHT` write to it. To run anything that may save, copy the user folder and set `APPDATA` to the copy for that run. `EXPLORE_SHOT` and the scene preview don't save.

Check `git status` before assuming work is saved: this branch often carries a lot of uncommitted work.

## Test it

Tests and sims are scripts in `scripts/tests/`, with no test framework. Run one like this:

```bash
godot --headless --path . -s res://scripts/tests/surface_test.gd
```

| Area | Scripts |
|---|---|
| Rules and combat | `honest_rules_test`, `class_weapon_test`, `weapon_form_test`, `energy_economy_test`, `reaction_test`, `status_tier_test`, `skill_tier_test`, `warrior_skills_test`, `assassin_skills_test`, `skirmisher_skills_test`, `deadeye_skills_test`, `pathfinder_skills_test`, `thunderer_skills_test`, `windwalker_skills_test`, `tidecaller_skills_test`, `frostbinder_skills_test`, `firebrand_skills_test`, `pyromancer_skills_test`, `mender_skills_test`, `thornweaver_skills_test`, `earthshaper_skills_test`, `quakebreaker_skills_test`, `surface_test`, `combat_feel_test`, `death_test` |
| Enemies and balance | `enemy_ai_test`, `balance_sim` (shape only), `gear_sim` |
| Rewards, UI, story, sound | `reward_test`, `build_choice_test`, `ability_card_test`, `ability_card_live_test`, `found_test`, `sound_test` |
| Exploration | `explore_test` (validator, `SEEDS=1,2,3`), `explore_tick_sim`, `scene_audit`, `scene_editor_test` (`ALL=1`: every scene), `scene_editor_live_test` |
| Board and rivals | `board_graph_test`, `board_world_test`, `board_sim_test`, `rival_unit_test`, `rival_fairness_test` |
| Island generator | `overworld_castle_test`, `overworld_fog_test`, and the other `overworld_*_test` scripts |

Scripts run under `-s` don't have autoloads, so `Identifier not found: RunState` compile errors from dependent scripts are expected there.

## Folders

| Folder | Holds |
|---|---|
| `scenes/` | `run/` screens and previews, `explore/` generated locations and props, `maps/` battle maps |
| `scripts/battle/` | Battle loop, rules, tuning (`combat_tuning.gd`), AI, battlefield surfaces |
| `scripts/explore/` | Exploration view, world, location loading, saves (`run_save.gd`) |
| `scripts/run/` | Run state and flow, loot, shop, campfire and end screens |
| `scripts/world/` | Island generator, castle, roads, fog and the overview map. `debug/` holds its overlays |
| `scripts/board/` | World rules and state shared by every actor: movement, locks, bands, events |
| `scripts/rival/` | Rival AI: beliefs, GOAP planning, negotiation |
| `scripts/progression/` | Classes, levels, recruits, crystals |
| `scripts/spells/`, `scripts/skills/`, `scripts/inventory/`, `scripts/audio/` | Spells, skills, items and gear, sound |
| `scripts/tests/` | Tests, sims and checks. Not part of the game. |
| `scripts/tools/` | Previews, screenshots and measuring tools. Not part of the game. |
| `ui/` | `hud/` battle HUD, `explore/` exploration HUD, `inventory/` gear and stat windows, `shared/` used everywhere, `theme/` look |
| `data/` | `abilities/`, `items/`, `units/`, `biomes/`, `rivals/`, `run/` game tuning and text, `world/` island tuning and prefabs |
| `art/`, `audio/`, `shaders/` | Assets. `art/explore/` is rebuilt from the owner's Unity projects by `tools/import_synty.py`. |
| `tools/` | Offline Python: `make_scenes.py` builds the exploration scenes, others make prefabs and sprites |
| `records/` | Draft VFX sheets from `scripts/tools/vfx_drafts.gd` |
| `addons/` | TileMapLayer3D, third party |

Asset credits: `CREDITS.md`, `audio/CREDITS.md`.

## Docs

**Direction.** Read `docs/direction/roadmap.md` first, section "Start here". It also lists ideas the owner rejected, so don't re-propose them.

| Doc | Use |
|---|---|
| `docs/direction/roadmap.md` | Systems roadmap, phases 1 to 8, how the owner wants to work |
| `docs/direction/polish_roadmap.md` | The next step: from systems to a finished game |
| `docs/direction/game_review_demo.md` | Review snapshot of 2026-11-02; many of its faults are since fixed |

**Check designs against these.**

| Doc | Use |
|---|---|
| `docs/direction/game_design_criteria.md` | What the game must do to be good |
| `docs/ui/ui_game_readability.md` | Interface and scene checklist |
| `docs/ui/motion_rules.md` | Read before adding HUD or combat animation |
| `docs/ui/spatial_ui.md` | Section 0: the run-screen layout rule (centre = the thing, left = the preview, right = the member). Read before adding or moving a screen |
| `docs/exploration/set_dressing_rules.md` | Scenery: theme, banned list, scale, composition |
| `.claude/skills/scene-building/SKILL.md` | How to build a scene: brief, stages, approval gates, `tools/scenes/check.py`. Any AI or person starts here |
| `docs/story/world_background.md` | Private lore. Never quote it in the game. |

**How systems work.**

| Doc | Covers |
|---|---|
| `docs/features.md` | Every feature of the current build. Start here |
| `docs/combat/action_points.md` | AP and Energy |
| `docs/combat/combat_stats.md` | Hit chance, cooldowns, gear requirements |
| `docs/direction/power_budget.md` | Ceilings and checklist so items, skills, stats and levels never stack into a broken build. Read before tuning any of them |
| `docs/combat/stats_design.md` | Stats, growth, level-ups, the AP and Energy economy, and what a number is worth |
| `docs/combat/class_design.md` | The 12 classes, what a class sets, how to design and add one |
| `docs/combat/combat_design.md` | The core combat rules in one place, rule ideas, and how to change a core rule |
| `docs/combat/weapon_design.md` | Rules and checklist for adding or balancing a weapon or weapon family |
| `docs/combat/skill_design.md` | Rules and checklist for adding a skill, plus skill ideas |
| `docs/combat/skill_list.md` | Every skill the game has, by archetype, and where the catalog falls short |
| `docs/combat/status_design.md` | Status tiers 1 to 3, the statuses in the game, status ideas, checklist |
| `docs/combat/enemy_ai_design.md` | How the AI chooses, its fairness rules, AI ideas, checklist |
| `docs/combat/defense_system.md` | Armor and barrier pools, cascading status |
| `docs/combat/skills.md` | Disciplines and learning requirements |
| `docs/combat/spell_system.md` | Spell framework |
| `docs/ui/hotbar.md` | Battle hotbar |
| `docs/combat/seamless_combat.md` | On-map attack playback |
| `docs/inventory/itemization.md` | Slots, recipes and item catalog: designed, not yet built |
| `docs/inventory/item_design.md` | Rules, prices and checklist for adding or balancing an item |
| `docs/exploration/exploration_mode.md` | Exploration design and phases |
| `docs/art/terrain_tileset.md`, `docs/art/unit_sprites.md` | Terrain tiles, unit sprites |
| `workflow/art/` | Art workflow: character sheet to Blockbench model (style rules, palette, skills); exports land in `art/models/` |
| `docs/make_zip.md` | Pack a light zip for an AI to read (`tools/make_zip.py`), what it leaves out, and deploy the `feature_patch.zip` it sends back (`tools/apply_patch.py`) |

**Decisions.** `docs/decisions/` records the owner's choices and why, in folders by topic: `combat/`, `exploration/`, `party/`, `story/`, `audio/`, `direction/`. Don't re-ask what's answered there. A later file wins over an earlier one where it says so, and each lists what is assumed or open. These are history: for how the game works now, read `docs/features.md`.

**Archive.** Out of date as guides, kept because the code they describe still runs.

| Doc | Holds |
|---|---|
| `docs/archive/build_log.md` | Old build log with as-built notes per feature, including the sims per phase |
| `docs/archive/overworld/` | Prompt packs and rules for the island generator, castle and fog, plus `castle_ref.png` and `landscape_ref.png`, which code comments name |
