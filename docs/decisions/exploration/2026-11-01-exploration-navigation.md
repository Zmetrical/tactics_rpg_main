# Exploration navigation (replaces the dice board) — decisions

Grilled with the owner on 2026-11-01. Spec: `docs/exploration/exploration_mode.md`. Read this before changing that spec; never re-ask a row here.

| # | Decision | Choice | Why | Revisit when |
|---|---|---|---|---|
| 1 | Dice board | Dice movement removed (roll card, steps, fork arrows, landing). Checks stay, now triggered inside the scenes. | Owner dislikes the current navigation. | — |
| 2 | Overview map | Read-only world map (key M). Shows revealed roads and fog. Rooms (nodes) are drawn ONLY once the party has been in them. You travel by walking, never by clicking the map. | Skald-style map screen; discovery by walking. | fast travel is wanted |
| 3 | World stitching | One hand-made scene per location (room node or road space), joined by exits, short transition. No streaming world. | Reuses the battle map loader and grid. | scenes feel too chopped |
| 4 | Exploration movement | Tile by tile on the battle grid: click-to-move pathfinding. (WASD steps removed 2026-11-02, see `docs/decisions/exploration/2026-11-02-seamless-explore-readable-props.md`.) | No grid snapping at combat start; reuses Stage3D / Grid. | — |
| 5 | Party on screen | Leader + followers trailing one tile behind each (Octopath Traveler style). | Everyone is already on the map when combat starts. | — |
| 6 | Combat start / positioning | Same scene, controls switch. DOS2-style: when you see the enemy first you may split the party and move members one by one, then attack first for a surprise round. When a fight triggers on you (random encounter, ambush, spotted, band arrives) a deployment phase opens on highlighted tiles. | Planning rewarded; random spawns stay fair. | — |
| 7 | World time | Entering a new location = 1 world tick. Rivals and wandering bands move one location per tick (personality may grant rare bonus moves). Nothing ticks inside a scene or in combat (fleeing costs 1 tick). Old round tuning converts at 1 round = 4 ticks. | Step-based, deterministic, fits turn-based combat. | ticks feel too slow / fast |
| 8 | Who is in a scene | A rival or band whose location is yours stands in the scene. A location holding a rival or band never rolls a random encounter. | Owner rule. | — |
| 9 | Systems kept | All: rivals (GOAP), wandering bands, abyss clock, Sigils, locks / keys / quests, castle gate + castle wards + boss, EXP / levels, recruit, shop, campfire. | Owner: keep all. | — |
| 10 | Path squares | Each road space is a small scene that always loads. Entering rolls a random encounter: rolls on every entry, chance decays per revisit down to a floor, a won fight makes it safe for N ticks. | Real random-encounter feel, no grind loops. | — |
| 11 | Scene variant pick | By connection shape (exits) + overworld region + modifier (stair / bridge / gate), deterministic from seed. | Same seed, same world. | — |
| 12 | Scene look per region | Every scene looks like the overworld region it sits in (6 regions + castle). Battle rosters still come from the 3 battle biomes until more exist. | Owner: "matching the scene of the overworld to the navigation". | new biome rosters exist |
| 13 | Content spaces | EVENT / TREASURE / GOLD / TRAP / SHRINE become path-square scenes with an interactable prop; they still roll encounters unless the content says no. Shrine squares never roll. | Keeps the board content. | — |
| 14 | Visible enemies in rooms | Fight rooms show their enemies from the start. Fight starts when you attack (surprise round) or a member enters aggro radius ~4 with line of sight (no surprise). | Skald / DOS2 feel. | — |
| 15 | Checks | Interact with the object (door, gate, rubble, cracked wall, bush, plate) -> existing encounter card -> pick member -> d20 + stat vs DC (checks.gd rules). | Card and rules exist; only the trigger changes. | — |
| 16 | Traps | Hidden until noticed: passive WIS (party best) when a member comes within 2 tiles. Noticed = disarm or walk around; unnoticed = fires. | Exploration tension. | — |
| 17 | Fleeing | Move every living member onto an exit tile. Costs 1 tick, opportunity attacks apply. No fleeing ELITE / MINIBOSS / BOSS / castle fights. | — | — |
| 18 | Scene authoring | Builder script `tools/make_scenes.py` writes real `.tscn` files the owner can hand-tweak. First pass: 2 variants per node type, 3 per path shape per region. | Owner asked the AI to create node, prefab and path scenes. | look approved -> add variants |
| 19 | Scene look | Battle block tiles + PS1 post, with the existing overworld voxel prefabs (village houses, ruins, castle keep / wards, shrine) as props. | Overworld landmarks seen up close at matching scale. | — |
| 20 | Rival meeting | Rival party stands in the scene; Fight / Negotiate card opens when you walk next to it or it reaches you. Hunters start the talk; others let you pass. | — | — |
| 21 | Overview controls | M = full-screen read-only map; no minimap; small compass strip showing the current scene's exits. | — | — |
| 22 | Saving | Autosave at every scene change (tick boundary). No mid-fight saves: loading returns to the scene entry. | — | — |
| 23 | Build phases | E0-E8, STOP after E5 for the owner to play. | Same rhythm as board B0-B5. | — |

| 24 | Room exit slots | Up to 3 exits per side (12 max; seeds 1-3 max 7). | E0: 7 rooms per seed have 3+ exits on one side. | — |
| 25 | 5+ exit path squares | Use a small junction scene (room-style template, slots per side). | E0: rare (1 on seed 1). | — |
| 26 | Location modifier | Stair / bridge / gate from the road segment cells to each neighbour, placed between the entry and that exit. | E0: TURN / STAIR / BRIDGE / GATE points are walked over, not spaces. | — |
| 27 | Castle locations | Tagged from the castle plan (zone / hosted wards), region set CASTLE. | E0: no castle region kind in terrain. | — |
| 28 | Rival landing | Rivals resolve content on every location they enter (camps, ambush lairs, chests, traps...) and meet bands / rivals there. They never roll random encounters: those belong to the player's walk; rivals live on the board map and fight only what stands on it (owner, 2026-11-01: "should feel natural"). | Natural encounters; the E7 sim showed random rolls killing most rivals early. | — |

## Open / deferred
- Save (E8): rivals' plans and sightings are **not** saved; a loaded rival re-plans from what it sees. Revisit if loads change rival behaviour noticeably.
- Dice items (double / short / fixed / lucky die): **assumed** sell-only (no movement use, out of shop stock), first option offered; owner said "accept" without picking. Revisit when a new effect is wanted.
- Shop / campfire screens: **assumed** to stay separate screens via RunFlow, resuming the exploration scene at the stored location and member cells. Revisit when an in-scene overlay is wanted. Spoils became a popup over the scene on 2026-11-02.
- Roads on the overview: **assumed** revealed = roads you walked + one location ahead along each exit of the current location. Revisit if the map should show less.
- Encounter numbers (base chance, decay, floor, safe ticks): **assumed** values in the spec section 11; tune after E5 play.
- Battle code edits (surprise round, deployment, building a Battle from a live scene) are required by this feature and are **assumed** approved within the files the spec lists.
- Overview build cost (map build ~18 s on seed 1): **assumed** the overworld cache makes reopening fast; E0 must confirm.
