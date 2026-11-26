# Exploration mode — the battle grid becomes the navigation

**Status: built (phases E0 to E8).** Kept as the design record. Steps below that write `docs/STATE.md` or an E0 audit no longer apply; the old log is `docs/archive/build_log.md`, and the old overworld rules are `docs/archive/overworld/CORE.md`. The build as it stands is in `docs/features.md`: WASD, the opening shot and separate exploration actions were later removed (`docs/decisions/exploration/2026-11-02-seamless-explore-readable-props.md`).

Spec v1, 2026-11-01. Owner decisions: `docs/decisions/exploration/2026-11-01-exploration-navigation.md` (rows are referred to as **D1..D23**). Read that file first and never re-ask a row. Read `docs/archive/build_log.md` and `docs/archive/overworld/CORE.md` too: their rules still hold unless this spec overrides them (section 19).

Inspiration is a genre, not a game to copy: isometric party RPGs where you walk the same view you fight in, and the controls change when combat starts (Skald, Ultima-likes, DOS2 positioning, Octopath party trail). Nothing here copies another game's content, names or maps.

---

## 0. How an AI should use this file

1. Work one phase at a time (section 18). Each phase lists its files, its done checks and what it must not touch.
2. Before a phase, read the files it names. Do not guess an API: the "Existing code you build on" table (section 2) names the real ones.
3. Small steps. After each phase overwrite `docs/STATE.md` (max 200 words, same format as now).
4. **STOP after E5** and wait for the owner to play.
5. No renders and no test sweeps unless the owner asks (owner memory). Run the single headless validator of the phase, once.
6. STOP AND ASK before: deleting files, editing a file not in the phase's list, changing RunMap / map_generator.gd / run_tuning.gd, changing overworld generation (terrain, sites, paths, castle).

---

## 1. What changes, in one picture

```
BEFORE                                   AFTER
Title -> voxel island board              Title -> exploration scene (HUB village)
  roll dice, walk spaces, fork arrows      walk tile by tile, party trails the leader
  land -> leave map -> battle scene         step on an exit -> next location scene (1 tick)
  -> reward -> back to the board            enemies seen / rolled -> SAME scene switches to combat
                                            M -> overview map (read-only, fog, visited rooms only)
```

- The **board graph is kept** as the world's skeleton: every room node and every road space becomes a **location**; the links between spaces become **exits**.
- The **voxel island is kept** as the overview map and as the source of each location's region, height kind (stair / bridge / gate) and exit directions.
- The **battle grid, Stage3D, Battle, CombatDirector and HUD are kept** and become the exploration view too.
- **Removed from play** (files stay, not deleted): dice roll, roll card, step-by-step board walk, fork arrows, landing rings, the turn director's player turn.

---

## 2. Existing code you build on

| Need | Real code | Notes |
|---|---|---|
| World skeleton | `scripts/board/board_graph.gd` (`BoardGraph extends RunMap`) | `spaces: Array[BoardSpace]`, `links(space_id)` -> `[Vector2i(neighbour, edge_id)]`, `neighbours()`, `room_space`, `space_node()`, `is_room_space()`, `edge_between()`, `lock(id)`, `EdgeKind`, `SpaceType`, `LockKind`. |
| Space data | `BoardGraph.BoardSpace` | `id, edge, node, type (SpaceType), point, fixed, dropped, depth, biome, pos (set by the view!)`. |
| Board state | `scripts/board/board_state.gd` (`RunState.board`) | `round, space, cleared_nodes, consumed_spaces, opened_locks, found_hidden, revealed_spaces, quests*, flask, actors, wander_respawns, caches, truces, race_over, log_lines`, `abyss()`, `to_dict()/from_dict()`. |
| Movement rules | `scripts/board/board_rules.gd` | Shared by every actor: locks, gate Sigils, stops. Reuse for "may I take this exit". |
| AI phase | `scripts/board/board_ai.gd` | Rivals then bands. Today driven by dice; becomes 1 location per tick (section 13). |
| Rival brain | `scripts/rival/*` (`rival_brain.gd`, `rival_controller.gd`, `goap/`, `belief_map.gd`, `negotiation.gd`) + `scripts/board/belief_feed.gd` | Brain never reads the board directly; keep that. |
| Checks | `scripts/board/checks.gd` | Pick-one d20 + stat mod + prof vs DC, nat 20 / nat 1, everyone-rolls hazards, hard requirements. |
| Events | `data/run/board_events.gd` | Event content stays; the trigger changes. |
| Card UI | `scripts/run/encounter_card.gd`, `scenes/run/encounter_card.tscn` | Roll / check / stop prompts. Reused for every check and rival talk. |
| Battle rules | `scripts/battle/battle.gd` (`Battle.new(grid, units, rng)`, `start()`, `State`, `presenting`, `battle_ended(player_won)`) | Pure loop, no rendering. |
| Battle view | `scripts/battle/battle_view.gd` (`_ready` builds the encounter, grid, stage, units, Battle, director, HUD) | Its setup is what the exploration view splits into "build scene" and "start combat". |
| Stage | `scripts/battle/stage_3d.gd` | `build_map`, `build_props`, `build_tile_layers`, `add_unit`, camera (yaw steps, zoom, focus, shake), hop movement. |
| Grid | `scripts/battle/grid.gd` | `set_tile, is_walkable, is_open, reach(start, pool, jump, blocked), path_to(prev, start, goal), add_prop/remove_prop, distance`. |
| Map scenes | `scripts/battle/map_loader.gd` | Format: `Tiles` GridMap (items 0-3 height, 4 wall, absent = hole), `PlayerStarts`, `EnemyStarts` (Marker3D), props, `GridProp` nodes. `MapLoader.build(path, biome, rng, player_count)`. |
| Encounter | `scripts/run/encounter_builder.gd` | `build(node, rng)`, `scaled_biome`, `scale_enemy`. Depth / abyss scaling. |
| Scene switching | `scripts/run/run_flow.gd` (`RunFlow.go(name)`) | Add `"explore"` and `"overview"`. |
| Overworld | `scripts/world/run_map_view.gd` + `scripts/world/overworld_*` | Builds the island, sites, roads, road segments, board spaces, fog. Becomes the overview. |
| Region at a point | terrain meta `region_name_at` (CORE.md API list) | DEEP_FOREST, CLIFF_TERRACES, RIVER_VALLEY, LAVENDER_GROVE, VILLAGE_BASIN, RUINED_HILL; castle zone is its own set. |
| Prefab models | `data/world/prefabs`, `tools/make_prefabs.py`, `data/world/map_models.gd` | Village houses, ruins, castle keep / wards, shrine. Used as props in scenes (D19). |
| Progression | `scripts/progression/*` | EXP on return to exploration after a won fight; level-up card. |

---

## 3. Glossary

- **Location**: one place the party can stand in, = one scene. Two kinds: **room** (a board node: HUB, SHOP, CAMPFIRE, BATTLE, ELITE, MINIBOSS, RIVAL_CAMP, CASTLE_GATE, castle ward, BOSS) and **path square** (a road space: BLANK, AMBUSH, EVENT, TREASURE, GOLD, TRAP, SHRINE, plus fixed STAIR / BRIDGE / GATE / FORK / TURN points).
- **Location id** = the board space id (`BoardSpace.id`). Rooms are spaces too (`room_space`), so one id space covers everything.
- **Exit**: a side of a scene that leads to a neighbouring location. One exit per board link.
- **Tick**: world time. +1 each time the party enters a different location.
- **Mode**: what the controls do right now: EXPLORE, DEPLOY, COMBAT, CARD, TRANSITION (section 8).
- **Leader**: the party member the camera follows and the others trail.
- **Region**: overworld region of the location's world position; decides the scene's look.
- **Shape**: the set of exit directions of a location (dead end, straight, turn, T, cross).
- **Modifier**: STAIR / BRIDGE / GATE / NONE, from the road cell kinds under the location.

---

## 4. Player experience (target)

1. Run starts in the **HUB village scene**. Party of 3 stands at the entry. Leader in front, two followers behind.
2. Click a tile: the leader walks there by the shortest path, followers trail one tile behind each. Q / E rotate the camera 90°.
3. The village has a trader (opens the shop), a recruiter, a quest giver (gatekeeper skip quest) and exits on its sides. Walking onto an exit strip moves the party to the next location: short fade, new scene, party enters from the matching side. **Tick +1.** Rivals and bands move.
4. Most locations are **path squares**: a small piece of road in its region (pine forest track, cliff stair, river bridge, lavender grove, ruined hill). On entry a hidden roll decides whether enemies spawn. If they do: deployment tiles light up near the party, you place the members, press Start, combat runs on the same tiles.
5. Some squares hold content: a chest, a coin pouch, a shrine, a signpost or traveller with an event, a hidden pressure plate.
6. **Rooms** are bigger hand-made scenes. A battle room shows its enemy camp from the start: you can split the party, sneak members to high ground, then attack first for a surprise round. Walk into their sight and they attack you instead (deployment phase, no surprise).
7. Locked ways are objects in the scene: a gate (key), a barricade (STR check), a ward (quest), a cracked wall or thick bush (hidden road, WIS search). Interact -> the encounter card -> pick a member -> roll.
8. A rival party may stand in the location you enter. Walk up to talk (Fight / Negotiate). Hunter rivals come to you.
9. Press M for the overview: the island, fog, roads you have walked, rooms you have been in, your marker, rivals you can currently see. Read-only.
10. Goal unchanged: 2 Sigils from biome lords -> castle gate -> castle wards -> boss, before a rival.

---

## 5. World model: locations and exits

### 5.1 Building the location list (`scripts/explore/explore_world.gd`, RefCounted, pure)

Built once per run, right after the board graph and the overworld data exist, cached on `RunState.explore_world`. For every `BoardSpace` that is not `dropped`:

```
class Location:
    id: int                 # = BoardSpace.id
    room_node: int          # node id, or -9 for a path square
    kind: StringName        # &"room" / &"path"
    node_type: int          # RunMap.NodeType for rooms, -1 for path squares
    space_type: int         # BoardGraph.SpaceType for path squares (rooms: BLANK)
    fixed_kind: StringName  # &"stair" / &"bridge" / &"gate" / &"fork" / &"turn" / &"" (from the road segment point)
    castle_ward: int        # -1, or the castle ward index when the room is a hosted castle elite / the summit
    region: StringName      # region_name_at(pos); castle zone -> &"CASTLE"
    biome: StringName       # battle roster biome (section 6.4)
    depth: int              # BoardSpace.depth (encounter scaling)
    pos: Vector3            # world position on the island (overview marker, exit directions)
    exits: Array[Exit]      # one per board link, sorted by direction then neighbour id
    shape: StringName       # &"end" / &"straight" / &"turn" / &"t" / &"cross" / &"room"
    modifier: StringName    # &"stair" / &"bridge" / &"gate" / &"none"
    scene_path: String      # picked variant (section 6.3)

class Exit:
    dir: int                # 0 N, 1 E, 2 S, 3 W (scene-local compass, section 5.2)
    slot: int               # 0 or 1 when two exits share a side (rooms only)
    to: int                 # neighbour location id
    edge_id: int            # BoardEdge id (locks, hidden, shortcut, lift, drop)
    lock_id: int            # -1 or the lock on that edge
    edge_kind: int          # BoardGraph.EdgeKind
```

**E0 must confirm** how to get `BoardSpace.pos` and the region without the view (today `pos` is set by `run_map_view`). `board_world_test.gd` runs "the real pipeline + spaces" headless, so the data exists without rendering. If it needs the voxel build, cache the result (seed-keyed, like `overworld_cache.gd`) so the overworld is built once per seed.

### 5.2 Exit directions

- Compass is the overview's world axes: N = -Z, E = +X, S = +Z, W = -X. Scenes are authored in the same frame, so walking out of a scene's east exit lands you on the west side of the next scene, and the overview agrees.
- Direction of a link = the world vector from this location's `pos` to the neighbour's `pos`, snapped to the nearest compass direction. Roads are axis-aligned (CORE), so most snaps are clean.
- Path squares: if two links snap to the same side, the second (higher neighbour id) moves to the nearest free side, clockwise first. A path square with 5+ links (E0: rare) uses a **junction** scene: a small room-style template with slots per side (D25).
- Rooms: up to 3 exits per side (`slot` 0/1/2), 12 total (D24; seeds 1-3 max 7). More = validator FAIL.
- The **entry** in the next scene is the Entries group of ITS exit back to the location you came from (`LocationScene.entries[from_id]`), not "the opposite side": collision shifts mean the two sides need not be opposite.
- One exit per neighbour: when two board edges link the same pair of spaces, the exit uses the edge without a lock, else the lowest edge id (as built, `explore_world.gd`).

### 5.3 Shape and modifier

- Path square shape from its exit set: 1 = `end`, 2 opposite = `straight`, 2 adjacent = `turn`, 3 = `t`, 4 = `cross`. Rooms: `room`.
- Modifier (D26): TURN / STAIR / BRIDGE / GATE segment points are walked over, not spaces, so read the road cells of the segments from this location to each neighbour (`segs.segment_cells`, first half of each segment): any stair / long cell -> `stair` (the exit with the lower floor is the bottom of the stair); bridge cell -> `bridge`; castle opening (`castle_forced` / terrain meta `wall_cells`) -> `gate`; else `none`. Priority gate > bridge > stair.
- Castle (D27): locations inside the castle zone or hosted by a ward get region `CASTLE` from the castle plan, not from `region_kinds`.
- Scenes are authored for one canonical orientation per shape (straight = N-S, turn = N-E, t = N-E-S, end = N). The loader rotates the scene in 90° steps (grid + markers + props) to fit the real exits. Rotation must be exact on integer cells.

### 5.4 Passages

| Edge kind | In scenes |
|---|---|
| ROAD / LINK | Normal exit. |
| HIDDEN | Exit exists but is hidden behind a cracked wall / thick bush prop until found (WIS search, section 12). Found -> `found_hidden[edge] = true`, prop replaced by an opening. |
| SHORTCUT / LIFT | Exit blocked by a sealed door / lift cage at the shallow end; opened from the deep end by interacting (card), as today. Passage spaces are path squares like any other. |
| SKIP | Gatekeeper quest: a locked gate prop with the quest requirement. |
| DROP | One-way: a ledge exit you can jump down; no way back up (exit absent on the lower side). |

---

## 6. Scenes

### 6.1 Scene file format (extends the battle map format)

A location scene is a battle map scene plus extra nodes. Everything `map_loader.gd` reads stays as it is, so any location scene also loads as a plain battle map.

```
<Root> Node3D            script: none (data only), meta "location_kind" = "room"/"path", "shape", "modifier", "region"
  Tiles        GridMap   as battle maps: item 0-3 height, 4 wall, absent = hole
  (TileMapLayer3D layers, optional, as battle maps)
  PlayerStarts Node3D    Marker3D children: fallback party cells (used when no entry fits)
  EnemyStarts  Node3D    Marker3D children: enemy cells for a room's camp / spawn cells for random encounters
                         meta "group" on each marker: "camp", "near_N", "near_E", ... (spawn groups by side)
  Exits        Node3D    one Node3D per side+slot, name "N0", "E0", "E1", "E2"...; Marker3D children = the exit strip cells
                         (cells on the scene border, walkable). Stepping the leader onto one = leave by that exit.
  Entries      Node3D    same names as Exits; Marker3D children = where leader + followers appear (3-5 cells, leader first)
  Deploy       Node3D    optional Marker3D children = extra deployment tiles (DEPLOY mode adds them to the auto zone)
  Interact     Node3D    rooms: interactable instances (trader, recruiter, quest_giver, shrine); path squares: one Marker3D "Slot0"
                         where the view puts the space's content (chest, pouch, shrine, signpost, plate) at runtime
  RivalSpots   Node3D    Marker3D children: where a rival party / band stands when present (3-4)
  <props>                scenery and the landmark: instances of scenes/explore/props/model_*.tscn / prefab_*.tscn DIRECTLY under the
                         root (MapLoader only collects root children, and re-creates them from their packed scene, so every look is
                         its own .tscn). They are GridProps: blocking comes from their footprint.
```

Rules for every scene (validator, section 17):
- Every exit strip cell is walkable and on the border; every exit has an Entries group with >= 4 walkable cells.
- Every pair of exits is connected by a walkable path for a unit with jump 1 (stairs step 1 level).
- Path squares: 10 x 10 to 14 x 14 tiles. Rooms: battle "medium" to "large" (16 x 16 to 24 x 24). Castle summit / boss: up to 28 x 28.
- At least 8 walkable tiles within 3 of each entry for deployment.
- EnemyStarts: rooms with a camp >= enemy count of the room's encounter; path squares >= 6 spawn cells split over at least 2 sides.
- No floating tiles; heights 0-3 as battle maps.

### 6.2 Folders

```
scenes/explore/path/<region>/<shape>_<modifier>_<n>.tscn     e.g. scenes/explore/path/deep_forest/straight_none_1.tscn
scenes/explore/room/<region>/<node_type>_<n>.tscn            e.g. scenes/explore/room/village_basin/hub_1.tscn
scenes/explore/castle/<ward_kind>_<n>.tscn                   barbican / hall / bastion / chapel / arcade / watch / keep (boss)
scenes/explore/props/<kind>.tscn                             interactables (section 12)
```

Regions as folder names: `deep_forest`, `cliff_terraces`, `river_valley`, `lavender_grove`, `village_basin`, `ruined_hill`.

### 6.3 Variant pick (`scripts/explore/scene_picker.gd`, static, pure)

- Candidates = files in the folder matching kind + region + shape + modifier (+ node type for rooms).
- Fallbacks, in order, when there is no candidate: same shape with modifier `none` -> same shape in the nearest region set (table in `data/run/explore_regions.gd`) -> the plain battle map folder for the biome (rooms) -> validator FAIL. Every fallback prints one `explore: fallback` line.
- Pick = `candidates[hash(seed ^ SALT_SCENE ^ location_id) % size]` over the sorted list. No global randi (CORE determinism).
- The pick is stored in `Location.scene_path` once at world build, so it never changes in a run.

### 6.4 Region look and battle biome

`data/run/explore_regions.gd` (tunables only):

| Region | Look (builder dressing) | Battle roster biome |
|---|---|---|
| DEEP_FOREST | dense trees, pine + round green, dark grass, roots | forest |
| LAVENDER_GROVE | lavender bushes, soft clearing, stones | forest |
| CLIFF_TERRACES | peach clay steps, 2-3 height levels, ledges | ridge |
| RUINED_HILL | grey stone ruin walls, broken pillars, rubble | ridge |
| RIVER_VALLEY | water (holes / wall-height edges as river), reeds, plank bridge | plains |
| VILLAGE_BASIN | lanes, fences, peach / timber houses (village prefab pieces) | plains |
| CASTLE | stone floors, terracotta tiles, castle prefab pieces | ridge (castle rosters as today) |

Colours come from the overworld palette (`data/world/overworld_palette.gd`, `overworld_style.gd`) so a scene matches its region on the overview.

### 6.5 What the builder must produce (first pass, D18)

`tools/make_scenes.py` (Python, same style as `tools/make_prefabs.py`): writes `.tscn` text directly (GridMap cell data, Marker3D nodes, prefab instances by `res://` path). Seeded, so re-running gives the same files. One layout template per shape / node type, dressed per region.

| Set | Count |
|---|---|
| Path squares: shapes end, straight, turn, t, cross x modifier none, 3 variants each, x 6 regions | 90 |
| Path squares: straight + turn with stair / bridge, 3 variants, x 6 regions (bridge only where a river can be: river_valley, deep_forest, lavender_grove, village_basin) | about 50 |
| Castle gate squares (`gate` modifier): straight, turn, 3 variants | 6 |
| Rooms: HUB (village_basin only), SHOP, CAMPFIRE (shrine), BATTLE, ELITE, MINIBOSS (lord arena), RIVAL_CAMP, CASTLE_GATE: 2 variants each, in the regions they can sit in | about 60 |
| Castle: one per ward kind + summit / boss keep, 2 variants | 14 |
| Interactable props | 12 (section 12) |

The owner hand-tweaks any file in the editor afterwards. **The builder must never overwrite a file whose meta `hand_edited = true`**; it prints a skip line instead.

---

## 7. Exploration view (`scenes/run/explore.tscn` + `scripts/explore/explore_view.gd`)

One scene for every location. Children:

```
Explore (Node3D, explore_view.gd)
  Stage3D               reused: map, props, tile layers, units, camera
  ExploreHUD (CanvasLayer)   party portraits, top strip, compass, interact prompt, mode banner
  BattleUI   (CanvasLayer)   the existing ui/hud battle_ui, hidden outside COMBAT / DEPLOY
  EncounterCard              the existing card scene
  Fader                      ColorRect for transitions
```

Lifecycle:
1. `_ready`: read `RunState.explore` (section 15) for the current location, member cells, mode.
2. Load the location scene with `scripts/explore/location_loader.gd`: calls `MapLoader.build(path, biome, rng, party_size)` for tiles / props / grid props (does not change map_loader), then reads Exits / Entries / Deploy / Interact / RivalSpots and applies the rotation (5.3). Returns a `LocationScene` data object (no nodes kept from the packed scene, like MapResult).
3. Build the Grid and stage exactly as `battle_view._build_grid` + `stage.build_map / build_props / build_tile_layers`.
4. Place party units (Unit objects, side PLAYER, made from `RunState.party` like `battle_view._make_player_unit`) on the entry cells, or the stored cells when resuming.
5. Restore location state (section 15.2): opened chests, disarmed traps, dead camp, opened doors.
6. Place present actors (rivals / bands) on RivalSpots.
7. Run the arrival pipeline (section 9.3).

**Code reuse rule:** split `battle_view.gd`'s `_ready` into reusable helpers rather than copying it: `build_location(map_result)` and `start_battle(units, enemies, opts)`. `battle.tscn` keeps working as today (old flow + tests) by calling both in a row.

---

## 8. Modes (enum FSM in explore_view)

```
enum Mode { EXPLORE, CARD, DEPLOY, COMBAT, TRANSITION }
```

| Mode | Input | Leaves to |
|---|---|---|
| EXPLORE | click tile = move selected (leader by default); Q/E camera; 1-5 / portrait click = select member; Tab = select next; G = regroup (all trail the leader again); F or click on interactable = interact; M = overview; Esc = menu | CARD (interact, rival talk, prompts), DEPLOY (fight triggered on you), COMBAT (you attack first), TRANSITION (leader on exit) |
| CARD | encounter card only | back to EXPLORE, or DEPLOY / COMBAT if the card starts a fight |
| DEPLOY | click member then tile (or drag); Start button / Enter | COMBAT |
| COMBAT | the existing battle input (battle_view / battle_ui), unchanged | EXPLORE on win, defeat screen on loss, TRANSITION on flee |
| TRANSITION | none (any key skips the fade) | EXPLORE in the next location |

Inputs are new Input Map actions (`explore_move_*`, `explore_interact`, `explore_regroup`, `explore_overview`, `explore_select_*`), so they can be rebound. Camera actions reuse the battle's.

### 8.1 Moving and the party trail (`scripts/explore/party_trail.gd`)

- Pathfinding: `grid.reach(start, BIG_POOL, jump, blocked)` then `grid.path_to`. Jump = the unit's jump stat (same rules as combat), so the walk respects heights.
- Walk speed: Stage3D hop per tile (HOP_TIME), chained without the combat pause. Holding a click target re-paths each tile.
- **Trail (formation)**: the trail keeps the leader's last N cells (N = party size). Follower i stands on the cell the leader held i steps ago. Followers hop when the leader hops. If a follower's trail cell is blocked (closing door, unit), it paths to the nearest free cell next to the trail and rejoins.
- **Split (D6)**: selecting a non-leader member and giving it a move order takes it out of the trail (portrait shows a "split" mark). The leader can still walk; split members stay. G regroups: split members path back into the trail.
- Leaving a location needs the whole party: when the leader steps on an exit while members are split and more than TRAIL_GATHER_DIST tiles away, a card asks "Gather the party and go?" -> they walk to the exit, then transition.
- Units never overlap; no unit may stand on an exit strip except during the leave step.
- Nothing ticks while walking inside a scene.

### 8.2 Camera

Same Stage3D camera: follows the leader (or the selected member) with ease; Q/E 90° yaw; zoom wheel; clamp to the scene. On scene enter it starts on the leader, yaw kept from the last scene so directions feel stable.

---

## 9. Ticks and transitions

**Room changes are seamless** (rule first; `docs/decisions/2026-11-14-seamless-world.md`). Exploration is one live scene: no
location reloads it. Walking off an exit grows a path of tiles while the next room builds ahead and rises; the room behind falls
away; on arrival the world shifts so the new room sits at the origin (`explore_view._begin_crossing` .. `_arrive`). A wipe, a
flee or a rebuild swaps the room in place (`_jump_to`). Run screens (shop, campfire, reward, events, inventory, level-up)
are spatial panels beside their world thing (`docs/ui/spatial_ui.md`), opened by `RunFlow.go` through `explore_view.route`.

### 9.1 What a tick is (D7)

`tick` = entering a different location. Combat, interacting, walking inside a scene and opening the overview never tick. Fleeing a fight ticks once (you arrive in the neighbour location).

`BoardState.round` becomes the tick counter (rename in code comments; keep the field name so saves and rival code keep working). Every tunable measured in rounds converts at **1 round = 4 ticks** (`ROUNDS_TO_TICKS := 4` in `data/run/explore_tuning.gd`):

| Old (board_tuning.gd) | New meaning |
|---|---|
| `ABYSS_START_ROUND 40` | abyss starts at tick 160 |
| `ABYSS_SCALE_PER_ROUND 0.05` | 0.0125 per tick |
| `WANDER_RESPAWN_ROUNDS 4` | 16 ticks |
| `WANDER_SCALE_ROUNDS 10` | 40 ticks |
| truce lengths, quest timers, rival tuning in rounds | x 4 |

Do the conversion in one place (a helper reading the old constant x ROUNDS_TO_TICKS), not by editing every constant.

### 9.2 Leaving a location

1. Leader steps on an exit strip cell (whole party present, 8.1).
2. Exit checks with `board_rules.gd` (lock open, gate Sigils, one-way drop). A closed lock never lets the leader onto the strip: the lock prop blocks it (section 12).
3. Mode TRANSITION. Fade out (EXPLORE_FADE 0.25 s).
4. **Autosave** (section 15.3) of the location being left.
5. `RunState.board.space = exit.to`, `came_from` = this location, tick += 1.
6. World tick (section 13): rivals and bands move one location each; respawns; abyss.
7. Load the next scene; party appears on the Entries group of the matching side.
8. Fade in; arrival pipeline.

Target: steps 3-8 under 400 ms on the owner's PC. Pre-load the neighbour scenes of the current location with `ResourceLoader.load_threaded_request` while exploring.

### 9.3 Arrival pipeline (order matters)

1. Mark `revealed` / `visited` (section 14).
2. Actors present? Place them. Band present -> it has already seen you: **DEPLOY** (no surprise). Rival present -> it stands; Hunter rival walks to you (talk card on contact, section 13.3).
3. Room with a live camp? Enemies stand on their camp markers in EXPLORE (section 10.2).
4. No actor present and the location may roll? Encounter roll (section 11). Hit -> spawn -> **DEPLOY**.
5. Passive trap notice for members in range (section 12.3).
6. Pass-over stops of the old board become arrival prompts: HUB / SHOP / CAMPFIRE give no prompt (you walk to the NPC / fire); the castle gate checks Sigils on its exit lock.

---

## 10. Combat inside the scene

### 10.1 Starting a battle (`scripts/explore/combat_switch.gd`)

`start_battle(trigger, enemies)` where trigger is `&"surprise"`, `&"spotted"`, `&"ambush"`, `&"band"`, `&"rival"`, `&"room"`:

1. Freeze exploration input. Clear the trail (members keep their cells).
2. Enemies: room camps are already on the grid; spawned groups appear on EnemyStarts markers (fade-in pop).
3. `trigger != surprise` -> **DEPLOY** (10.3) first.
4. Build `Battle.new(grid, party_units + enemy_units, rng)` on the **live grid** (the same Grid object exploration uses), give it the CombatDirector and the battle HUD exactly as battle_view does today, then `battle.start()`.
5. Surprise: player units act first and enemies skip their first turn (new `Battle` option `surprise_side`, the only rules change in battle.gd).

The fight uses every battle rule unchanged (AP, hit chance, reactions, spells, seamless director). Exits are not exits during COMBAT, except fleeing.

### 10.2 Visible enemies in rooms (D14)

- Camp enemies stand idle on their markers, facing out. Each has an aggro diamond of radius AGGRO_RADIUS (4) with line of sight (`grid.can_aim_at` style LOS from the enemy's cell; walls and tall props block).
- Show the aggro area as a faint red tile tint when any member is within AGGRO_RADIUS + 2 (toggle in tuning).
- A member entering it -> trigger `spotted` (DEPLOY, no surprise).
- **Attack first**: in EXPLORE, selecting a member and clicking an enemy within that member's basic attack / spell range opens a "Start the fight?" confirm -> trigger `surprise`. The first action is the attack you clicked.
- Split members already positioned stay where they are: that is the DOS2-style setup.

### 10.3 Deployment phase (D6)

- Deploy zone = walkable tiles within DEPLOY_RADIUS (3) of the party's cells, plus the scene's `Deploy` markers, minus tiles within 2 of any enemy, minus exit strips. Shown as blue tiles (the battle move-range highlight).
- Members start on their current cells (moved into the zone if outside). Click member + click tile swaps / moves. Start button (and Enter) begins combat.
- Ambush (`ambush` trigger, AMBUSH space or a band hunting you) halves the zone radius and enemies get the first turn.

### 10.4 Ending a battle

- **Won**: HP and gear written back to `RunState.party` (same as `battle_view._leave_battle`), EXP (progression.gd), loot -> the Spoils screen via RunFlow, then back to this location in EXPLORE (resume, section 15.1). Room fights mark `cleared_nodes`; a won random encounter sets `safe_until` (section 11). Dead enemies removed from the location state.
- **Lost**: defeat screen as today.
- **Fled (D17)**: every living member on the strip **or entry cells** of one exit (a strip is 3 cells, a party up to 5) at the end of a player turn -> confirm -> TRANSITION through that exit (tick +1). Opportunity attacks happen on the way as normal. Not allowed in ELITE / MINIBOSS / BOSS / castle fights (exit strips show red). Enemies of a random encounter vanish; a camp or band stays with its HP.
- Units killed in a fled fight stay dead (as today's death rules).

---

## 11. Random encounters on path squares (D10)

**Road encounters (2026-11-17):** a road between two stops loads at most 2 scenes; its other squares are folded and never roll (`scripts/explore/road_fold.gd`, `docs/decisions/exploration/2026-11-17-road-encounters.md`). The rules below apply to the road scenes that load.

`scripts/explore/encounter_roll.gd` (static, pure). Tunables in `data/run/explore_tuning.gd`.

```
p = 0                                   if the location holds a rival or band
p = 0                                   if tick < safe_until[loc]
p = 0                                   if space_type == SHRINE, or fixed_kind == gate, or a room
p = 1                                   if space_type == AMBUSH and it is the first visit (a known lair)
else p = max(ENC_FLOOR, ENC_BASE[depth_band] * ENC_DECAY ^ visits[loc]) * (1 + abyss_bonus)
roll = hash(seed ^ SALT_ENC ^ loc ^ tick) -> [0, 1)          # deterministic, no global rng
```

Starting values (tune after E5): `ENC_BASE = [0.20, 0.28, 0.35]` for depth bands shallow / mid / deep, `ENC_DECAY 0.6`, `ENC_FLOOR 0.06`, `SAFE_TICKS 6`, abyss bonus = `abyss() * 0.5`.

- `visits[loc]` counts entries before this one.
- Enemy group: the old AMBUSH encounter (`EncounterBuilder` with the location's biome + depth, small group). Spawn group = EnemyStarts markers away from the side the party entered.
- Won -> `safe_until[loc] = tick + SAFE_TICKS`.
- Content squares (EVENT, TREASURE, GOLD, TRAP) roll like BLANK squares (D13).
- Log line `explore: roll loc=.. p=.. r=.. hit=..` for the debug overlay.

---

## 12. Interactables and checks

### 12.1 The interactable node (`scripts/explore/interactable.gd`, `scenes/explore/props/<kind>.tscn`)

`Node3D` with exports: `kind: StringName`, `cells: Array[Vector2i]` (from its position + footprint), `blocks_move`, `blocks_shots`, `one_shot := true`, `lock_id := -1`, `edge_id := -1`. Registers a GridProp-like block on the grid while closed. Interaction range: a member adjacent (distance 1). F key or click.

| Kind | Comes from | Interaction | Result |
|---|---|---|---|
| `chest` | TREASURE space | open (TRAP chance per board rules) | loot as today -> `consumed_spaces` |
| `pouch` | GOLD space | pick up | gold -> consumed |
| `shrine` | SHRINE space, CAMPFIRE room | pray / rest | SHRINE heal as today; CAMPFIRE opens the campfire screen |
| `signpost` / `traveller` | EVENT space | read / talk | event from `board_events.gd` on the card -> consumed |
| `plate` | TRAP space | hidden; see 12.3 | disarm card or it fires |
| `gate` | lock GATE / castle gate | open: key / Sigils requirement on the card | `opened_locks` |
| `rubble` | lock BARRICADE | clear: STR check DC + 2 (as today) | opened |
| `ward` | lock WARD / SKIP | quest requirement on the card | opened |
| `cracked_wall` / `thick_bush` | HIDDEN edge | search: WIS check (as today) | `found_hidden`, exit appears |
| `sealed_door` / `lift` | SHORTCUT / LIFT | open from the deep end only | opened for everyone |
| `trader` / `recruiter` / `quest_giver` | HUB, SHOP | talk | shop / recruit / quest screens and cards as today |
| `ledge` | DROP edge | jump down (confirm) | one-way exit |

Lock props stand ON the exit strip, so a closed lock physically blocks that exit.

### 12.2 Check flow (D15)

Interact -> `encounter_card` with the check (requirement, DC, who meets it, odds per member) -> pick a member -> roll with `checks.gd` -> result line -> prop changes state. Everyone-rolls hazards (trap fired) roll per living member. Hard requirements show met / not met, no roll. The card is the same scene and code as the board; only who opens it changes.

### 12.3 Traps (D16)

- A `plate` is invisible until noticed.
- When any member moves to within TRAP_NOTICE_DIST (2) tiles, one passive check: the party's best WIS (`checks.gd` pick-one formula without a roll card, DC from the trap). Pass -> the plate shows (outline + "!" pop); it is now a normal obstacle you can walk around, or interact to disarm (DEX check card).
- A member stepping on an unnoticed plate fires it: the board TRAP effect (everyone-rolls save), plate consumed.
- Each trap gets one passive check per visit.

---

## 13. Rivals and wandering bands (D7, D8, D9, D20)

### 13.1 Movement per tick

- `board_ai.gd` runs once per tick (not per round). Each actor moves **one location** along its plan instead of rolling a die. Personality traits may grant a bonus move (`EXTRA_MOVE_CHANCE` per personality in `rival_tuning.gd`, default 0.1 Pathfinder, 0 others).
- `rival_controller.gd`: the dice item / roll logic is bypassed by a `steps := 1` path; forks, locks, stops, checks, events, flask stay as they are. GOAP costs in spaces stay valid (1 space = 1 tick).
- Bands hunt as today, also 1 location per tick.
- Belief feed: `R.VISION` stays in spaces (= locations).

### 13.2 Presence in scenes

- An actor whose `space == current location` is spawned on RivalSpots (party units from `BoardActor.Member` data, same sprites as battle).
- Present actor -> no random roll (D8).
- An actor moving INTO the player's location during a tick = it arrived with you: band -> `band` fight with DEPLOY; rival -> stands on its spot.
- An actor leaving: it walks to an exit and fades during the next transition (cosmetic).

### 13.3 Rival talk (D20)

- Walking adjacent to any rival member opens the existing Fight / Negotiate card (`negotiation.gd`: Pass, Toll, Trade, Truce + tip; proposals Accept / Refuse).
- Hunter personality: on arrival it walks toward the party and opens the card itself on contact.
- Others: if you do not talk, they ignore you; on the next tick they move on.
- Fight -> `rival` trigger -> DEPLOY -> battle with the rival party as enemies (power / gear as today).
- Truce greys out Fight (as today).

### 13.4 Rival vs rival, caches, race end

Unchanged (`board_ai.gd` auto-resolve, caches dropped on the location -> a `chest`-like `cache` prop, `race_over` -> defeat screen).

---

## 14. Fog, discovery and the overview map (D2, D21)

### 14.1 State

- `revealed_spaces` (existing): locations whose road is shown on the overview.
- `visited` (new, `RunState.explore.visited`): locations the party has stood in. **Only visited rooms are drawn as rooms on the overview** (D2).
- On entering a location: mark it visited + revealed; also reveal each exit's neighbour (one location ahead, road only).

### 14.2 Overview scene (`RunFlow.go("overview")`, read-only)

- Reuse `run_map_view.gd` in a new **overview mode**: board turn director off, roll card off, space markers off, input = camera only (pan, rotate, zoom), M / Esc returns to exploration.
- Fog: the existing fog (`overworld_fog.gd`) driven by `revealed_spaces` (unchanged save contract: revealed point and node ids only).
- Road markers / studs: hidden. Draw the revealed roads only (the fog already hides the rest).
- Room sites (prefab, label, footprint frame): hidden unless `visited`. Rival camps and the castle gate label are no longer pinned unless visited (D2 overrides the board rule).
- Party marker on the current location's `pos`; seen rivals (in belief range this tick) as small banners.
- Must use the overworld cache so opening it does not rebuild the island (target < 1.5 s; E0 measures).

### 14.3 Compass strip (exploration HUD)

A small bar at the top: the current scene's exits as arrows (N E S W, two per side for rooms) with the neighbour's name if visited ("Hub", "Lord of the Ridge", "?" otherwise) and a lock icon when locked.

---

## 15. State, resume and save

### 15.1 `RunState.explore` (`scripts/explore/explore_state.gd`, RefCounted, `to_dict / from_dict`)

```
location: int                         # mirrors board.space
leader: int                           # party index
member_cells: Array[Vector2i]         # resume positions (party order); empty = use the entry
split: Array[bool]
mode_on_resume: StringName            # &"explore" (after spoils / shop / campfire)
visits: Dictionary                    # loc -> int
safe_until: Dictionary                # loc -> tick
visited: Dictionary                   # loc -> true
loc_state: Dictionary                 # loc -> {dead_camp: [marker idx], opened: [interact idx], noticed: [idx], fired: [idx]}
entered_from: int                     # exit dir used to enter (entry side on reload)
```

Board state keeps everything it has (locks, quests, actors, flask, caches...). `BoardState.phase` AWAY is replaced by `mode_on_resume`.

### 15.2 Leaving to another screen and back

Spoils, shop, campfire, recruit screens stay separate RunFlow screens (assumed, decision record). Before leaving, store `member_cells`; the screens return with `RunFlow.go("explore")`; the view rebuilds the same location from the same `scene_path` and state. No tick.

### 15.3 Save file (D22)

- Autosave at every transition (after step 5 of 9.2, before the world tick runs: the saved tick is the arrival tick, the AI phase is deterministic so it replays identically on load). Also after returning from a screen.
- File `user://run_save.json`: `RunState` party / gold / bag, `board.to_dict()`, `explore.to_dict()`, seed. The world, location list and scene picks are rebuilt from the seed.
- No saving in COMBAT / DEPLOY: loading puts you at the location entry in EXPLORE with the fight's start conditions (random encounters re-roll the same value because the roll is seeded by loc + tick).

---

## 16. Tunables (only here)

`data/run/explore_tuning.gd`: ROUNDS_TO_TICKS 4, EXPLORE_FADE 0.25, TRAIL_GATHER_DIST 6, AGGRO_RADIUS 4, AGGRO_TINT on, DEPLOY_RADIUS 3, AMBUSH_DEPLOY_RADIUS 1, TRAP_NOTICE_DIST 2, ENC_BASE, ENC_DECAY, ENC_FLOOR, SAFE_TICKS, ABYSS_ENC_MULT 0.5, SALT_SCENE, SALT_ENC, PRELOAD_NEIGHBOURS on, debug toggles (`EXPLORE_DEBUG` overlay: location id, shape, region, scene file, last roll, actors here).

`data/run/explore_regions.gd`: region -> folder, battle biome, fallback region order, dressing lists (for the builder, mirrored as a JSON the Python reads, or duplicated with a comment pointing at the other copy).

No literal numbers for these in code.

---

## 17. Validator (`scripts/tests/explore_test.gd`, headless)

`godot --headless -s res://scripts/tests/explore_test.gd` (`SEEDS=1,2,3` to widen). Per seed:
- Every non-dropped board space has a Location with a scene path that exists and loads.
- Exit counts match board links; no direction collisions left; rooms <= 8 exits.
- For every scene file: section 6.1 rules (exits on border and walkable, entries >= 4 cells, exits connected for jump 1, spawn markers, deploy room).
- Rotation: a rotated scene still passes the rules.
- Exit pairing: for every link A -> B, B has an exit back to A on the opposite side (DROP excepted).
- Determinism: world built twice -> same location list + scene picks hash.
- Encounter roll determinism and p = 0 cases (shrine, actor present, safe).
- Save -> load round trip of `explore` + `board` equal.
- Prints `FAILS n`. Expect `FAILS 0`.

---

## 18. Build phases

Each phase ends with: validator once, `docs/STATE.md` overwritten, 5-line report. **STOP after E5.**

### E0 — Audit (no game code changes)
Answer in `docs/explore_e0_audit.md`:
1. How to get `BoardSpace.pos`, region and road cell kinds without the view; cost; cache plan.
2. Exit direction collisions per seed 1-3 (counts), max exits per room.
3. Can `battle_view._ready` be split into build-location / start-battle without breaking `battle.tscn` and its tests? List the fields and signals it wires.
4. Does Stage3D render a map with no TileMapLayer3D layers (GridMap only)? If not, what the builder must emit.
5. Every place that reads `BoardState.phase`, the dice, the turn director or `round` (grep list) and what each becomes.
6. Overview open time with the cache.

### E1 — Scene builder and props
Files: `tools/make_scenes.py`, `scenes/explore/**`, `scenes/explore/props/*.tscn`, `scripts/explore/interactable.gd`, `data/run/explore_regions.gd`.
Done: all scene sets from 6.5 written; each loads with `MapLoader.build`; validator's per-scene rules pass; a preview tool (`scripts/tools/explore_scene_preview.gd`, like `map_preview.gd`) opens any scene by path.

### E2 — World and location list
Files: `scripts/explore/explore_world.gd`, `scripts/explore/scene_picker.gd`, `scripts/explore/location_loader.gd`, `data/run/explore_tuning.gd`, `scripts/tests/explore_test.gd`.
Done: validator world checks pass seeds 1-3, deterministic hash.

### E3 — Exploration view, movement, transitions, ticks
Files: `scenes/run/explore.tscn`, `scripts/explore/explore_view.gd`, `party_trail.gd`, `explore_state.gd`, `ui/explore/explore_hud.gd` (+ .tscn), `scripts/run/run_flow.gd` (add scenes), `scripts/run/run_state.gd` (explore field, new run starts in the HUB location), `scripts/battle/battle_view.gd` + `stage_3d.gd` (split helpers only).
Done: new run opens the HUB scene; click movement with trail and split / regroup; exits move between locations with tick +1; compass strip; resume after a RunFlow screen. Rivals / bands still frozen (E7).

### E4 — Combat switch and positioning
Files: `scripts/explore/combat_switch.gd`, `scripts/battle/battle.gd` (`surprise_side` only), explore_view, HUD.
Done: room camps visible with aggro; attack-first surprise round; DEPLOY phase; win / lose / flee; spoils and EXP; room cleared state persists.

### E5 — Encounters, interactables, checks, traps
Files: `scripts/explore/encounter_roll.gd`, interactable wiring in explore_view, card hookup.
Done: random encounters per 11; every interactable in 12.1 works with the card; locks block exits until opened; traps notice / fire; events / chests consumed; shrine / campfire / shop / HUB NPCs.
**STOP. Owner plays.**

### E6 — Overview map
Files: `scripts/world/run_map_view.gd` (overview mode), `scripts/world/overworld_fog.gd` wiring, explore HUD (M key).
Done: section 14.2.

### E7 — Rivals and bands in ticks
Files: `scripts/board/board_ai.gd`, `scripts/rival/rival_controller.gd`, `data/run/rival_tuning.gd`, tick conversions, explore_view actor placement / talk.
Done: section 13; headless sim (`BOARD_AUTOPLAY` equivalent: `EXPLORE_AUTOPLAY=1`) runs a race with 1 move per tick; old round tunables converted through ROUNDS_TO_TICKS.

### E8 — Castle and save
Files: castle scenes hookup (gate Sigils, ward rooms, boss keep), save file (15.3).
Done: castle route playable to the boss; autosave / load round trip; validator save check.

---

## 19. Rules (override / extend CORE.md for this feature)

- This feature MAY edit, within the phase's file list: `battle_view.gd` and `stage_3d.gd` (split into reusable helpers, no behaviour change for `battle.tscn`), `battle.gd` (only the `surprise_side` option). This overrides CORE's "Don't touch battle code" for these items only.
- Still never edit: map_generator.gd, run_map.gd, run_tuning.gd, board_generator.gd, overworld terrain / sites / paths / castle generation, TileMapLayer3D addon.
- Do not delete board files (dice.gd, turn_director.gd, board_space_markers.gd): unused by new runs, kept for tests and the old map. Mark them in their header comment.
- Pure logic = RefCounted, no nodes. Scene / view code in separate files.
- Determinism: `seed ^ SALT_*`, local RNG or integer hash, sorted Dictionary keys, no global randf / randi.
- Tunables only in `data/run/explore_*.gd`.
- Every scene loads as a plain battle map too (section 6.1).
- Each phase: a debug toggle for its layer (EXPLORE_DEBUG), per-stage timing printed (world build, scene load, tick).
- END OF EVERY PHASE: overwrite docs/STATE.md (max 200 words): files changed, API signatures, constants file, known gaps, unverified items.

---

## 20. Not in this spec (later)

- In-scene overlays for spoils / shop / campfire (decision record: assumed separate screens).
- More battle roster biomes (river, village, grove enemies).
- Day / night, light radius, stealth stat beyond "attack first".
- Fast travel on the overview.
- Hand-made unique scenes for each lord and rival camp (first pass uses the builder's room templates).
