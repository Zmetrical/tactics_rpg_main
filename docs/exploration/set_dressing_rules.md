# Set dressing rules: exploration scenes

Rules for what goes in `scenes/explore/` and where. They bind the pick list (`tools/synty_manifest.txt`), the scene builder (`tools/make_scenes.py`) and any hand edit. The validator (`scripts/tests/explore_test.gd`) checks the ones marked **[checked]**.

Decisions behind sections 4 to 12: `docs/decisions/exploration/2026-11-02-scene-dioramas.md`. `tools/make_scenes.py` builds to these rules: a story's layout is a `st_*`, `rm_*` or `cs_*` function, placed by a `Stamp`.

Whether the player can read what stands there, and what it does, is `docs/ui/ui_game_readability.md`.

**Building a map from the Blockbench kit? Read section 16 first.** Where it differs from the sections above, section 16 wins.

## 1. Theme and goal

**Goal: every scene is a handcrafted diorama.** It looks like a model someone built by hand on a table: one piece of shaped land, one story, framed like a shot in a film. If a screenshot could be described as "assets on a flat board", the scene has failed, however many models it holds.

**The world:** a lived-in **European Middle Ages** kingdom in a low-poly style, **fading after a war**. An old war left ruined keeps and overgrown battlefields. Villages still work, bandits fill the gaps, and the castle holds on. Every scene's story grows from this. Magic exists in the rules of the game, not in the scenery.

Ask of every model: *could this stand in a 13th-century village, road or castle?* If not, it does not go in.

## 2. What may be used

**Source:** only the owner's models (Synty POLYGON packs in the two Unity projects). No placeholder boxes, no MapModels props. **[checked]**

| Pack | Use for |
|---|---|
| Fantasy Kingdom | buildings, village props, trees, bushes |
| Knights | everything of stone in a castle: walls, towers, gates, keep, chapel, hall (assembled, section 8) |
| Nature Biomes: Meadow Forest | grass, flowers, rocks, stone walls, camp (no bushes, birch or fruit trees: their separate leaves read as noise) |
| Nature Biomes: Enchanted Forest | small mushrooms, pebbles, logs (no trees, ferns or undergrowth: leaf cards) |
| Elven Realm, Ancient Empire | only neutral plants and flowers |
| Dungeon, Dungeon Map, Arid Desert, Tropical Jungle | not used |

**Banned [checked]** (kind or file name must not contain these):

| Banned | Why |
|---|---|
| statue, sculpture, plinth | a monument per road square is not a medieval village |
| street lamp | a poster column with a lion: not medieval, and its texture does not fit |
| vase, planter, pot | garden ornament from the palace set |
| sword-in-stone, rune stones, crystals, portals, glowing anything | fantasy set pieces |
| sunflower, cactus, palm, coral | wrong continent or climate |
| giant mushrooms, mushroom houses | fairy tale; small forest mushrooms are fine |
| columns, pillars from Ancient Empire | Roman, not medieval |
| anything modern or sci-fi | pipes, turbines, solar panels, bottles |

Elven buildings, trees and ornament are out too: their curved shapes read as fantasy.

## 3. Scale

A character is about 1 tile tall. Set in the manifest as `height`, measured from the ground, or as one scale for things that must match (`x0.42` = tiles per metre):

- **Buildings stand at x0.42**, whatever their size, so every door is about as tall as a character. A big house is big because the model is.
- **Castle pieces stand at x0.6**, so 5 m of wall is 3 tiles and walls join on the grid.
- **Ground level is the model's pivot, not its lowest point.** Buildings carry up to 3.8 m of foundation below the pivot, made to be buried. Standing one on its foundation lifts it onto a tall stone plinth (`synty_prop.gd` `ground_level`).

| Thing | Tiles tall |
|---|---|
| Ground cover, grass, flowers | 0.1 to 0.6 |
| Sack, crate, barrel, stool | 0.4 to 0.7 |
| Fence, cart, stall | 0.8 to 2 |
| Bush | 0.7 to 1.1 |
| Rock | 0.8 to 1.4 |
| Tree | 2.5 to 4.5 |
| Hut, shelter | about 3 |
| House, stables, smithy, tavern | 3 to 6.5 |
| Windmill, watch tower | 7 to 9 |
| Castle wall | 4 |
| Wall tower | 4.5 |
| Keep, tall tower | 8 to 12 |

## 4. The diorama recipe

Every scene is built in this order. A step is never skipped, and nothing is placed without a reason from an earlier step. **Random scatter is not allowed**: no prop goes down only because a tile is free.

1. **Story:** one sentence saying what happened here (section 5). It names the scene's title, shown on arrival, such as "The Burnt Mill".
2. **Landform:** one main shape of land carries the scene (section 6).
3. **Frame:** the land closes the scene on all sides (section 7).
4. **Road:** the road follows the land to the exits (section 8).
5. **Hero:** one thing the eye goes to first, sized for its importance (section 9).
6. **Story props:** 2 to 4 clusters that prove the sentence (section 10).
7. **Planting:** trees, bushes and ground cover grow where the land says they would (section 11).
8. **Light and camera:** the mood of the story (section 12).

**Check it by looking:** in a screenshot with no UI, a person should be able to say what happened here, and what the eye lands on first. Open the scene in `scenes/run/explore_scene_preview.tscn`. A rule that reads well can still look wrong.

## 5. Story

The scene's sentence must be specific, and must be provable by what stands there. "A farm" is not a story. "Raiders burnt this farm and the family buried someone by the road" is one: burnt house, fresh grave, spilled cart, fence down.

| Region | Reads as | Stories |
|---|---|---|
| Deep forest | old dark woods that hide things | outlaw hideout, charcoal burners' camp, a cart lost on the track, an old battlefield grown over |
| Lavender grove | quiet flowers over old graves | war graves among the flowers, a hermit's garden, a shrine road, a beekeeper's clearing |
| River valley | farmland coming back | ford held by a toll keeper, a mill still turning, a burnt farm, a broken bridge being repaired |
| Village basin | people making do | market day, a smith working for soldiers, a church green with new graves, houses left empty |
| Cliff terraces | high pasture, hard living | a shepherd's pen, a mountain pass with a watch post, a quarry, a rockfall on the road |
| Ruined hill | the war's bones | a siege line in the grass, a fallen keep, looters at a tower stump, an old mass of rubble |
| Castle | the last thing still held | sentries on the wall, barracks yard, castle chapel, drill ground, stores for a siege |

Each story has its own layout in `tools/make_scenes.py`, written by hand in the story's own coordinates and turned or mirrored per scene. A region's scenes take turns through its stories, so neighbours differ. **[checked: every scene has a title and a mood]**

The story is told by the scenery, plus the short title on arrival. No narration, and no paragraph interrupts play.

## 6. Landform

Each scene is designed around **one main landform**. The land is shaped first, then everything else sits on it. A flat scene is allowed only when flatness is the story (a parade ground, a market square).

| Landform | Shape | Best for |
|---|---|---|
| Hill or ridge | rounded rise of 1 to 3 levels, with ramps, trees on the crest | forest, grove, ruined hill |
| Cliff and ledge | rock-faced drop made of cliff and rock models, a path along the ledge | cliff terraces, ruined hill |
| River or pond | real water crossing or filling part of the scene, banks, reeds, a bridge or ford | river valley, grove, forest |
| Mound or hollow | sunken yards, collapsed mounds, old ditches, walls half-buried | ruined hill, battlefields |

Fight ground has shape too: walkable height changes of 2 to 3 levels that matter in combat, around one clear arena that reads at a glance.

## 7. Frame

The **land itself closes the scene**: hills, cliffs, walls of trees, or castle walls rise around the edge, and only the roads break through. Nothing ends at bare ground, and no side is left open.

- The cut earth side of the block stays visible below, as on a model on a table.
- The rim is taller at the back and lower at the front, so it does not hide the ground. The camera turns, so "front" is any side: a rim taller than about 4 tiles must fade (section 12).
- Sizes: road squares 21 to 27 tiles; land fight rooms 29 to 35; safe rooms and castle rooms 17 to 33. A bigger scene keeps the same frame and the same story: the extra is room to fight.

**Open ground, measured as walkable share of the scene:**

| Scene | Walkable |
|---|---|
| Fight rooms | about 65%, with one clear arena |
| Road squares (random encounters fight here) | about 55% |
| Safe rooms | about 45% |

The rest is landscape and set pieces. Land too steep to climb is what closes most of it: it leaves walkable ground without blocking anything by hand. `tools/make_scenes.py` prints the measured shares after every build. Castle wards are the exception, at about 70%: a garrison's yard is open ground, and no knoll belongs in it.

## 8. Roads

- **Roads wind and follow the land:** around hills and buildings, wider at yards, narrower at gates. They reach the same exits as before.
- **No ring roads and no outer loops.** A building gets a yard or a path to its door.
- Nothing blocking stands on a road, an exit, an entry or a marker **[checked: exits connected]**.
- Only the road to exits in use is painted. Grass grows over the rest.

### Landmark or road (owner, 2026-12-22)

A fight room is a landmark: never a road scene with a building beside it. Full list; every fight room meets every row.

| | Road scene | Landmark (fight room) |
|---|---|---|
| Subject | The landscape passed through | One place people built: camp, fort, barn, keep, stone ring |
| The road | The spine, exit to exit across the map | Ends at the landmark: each exit's track stops at a gate or yard; no painted road crosses the room |
| Centre | The road and its scenery | One open arena (yard, floor, court) at the foot of or inside the landmark |
| Edge | Open: the land runs on past it | Closed: a wall, palisade, bank or cliff rings the arena; it is entered by gates |
| Ground | Grass, dirt track | Worked ground: flagstones, threshing floor, trampled yard |
| Heights | Terraces as scenery | Heights for the fight: walls, lofts, towers overlooking the arena |
| Hero | A natural feature may carry it (a tree, a falls) | Always built by people; the story happened there |
| Scale | Modest: the land is the show | Extravagant: the region's main set piece, as ambitious as quarry_2 or waterfall_1. Three or more fighting tiers (ditch, yard, rampart, tower top); the hero towers over everything else in the room and the whole room is shaped around it |

**The bar is `windmill_1` (owner, 2026-12-22): a landmark is a boss room.** The hero is not in the room, it *is* the room: one structure
about nine tiles across fills the middle, taller than anything around it, and the fight is on it and inside it, across its floors (open
on one side, cut away or broken, so the camera sees in). The land round it is plain and low so the hero stays in the face of the camera.
A building beside a yard, a tower on a mound or a camp of small kit pieces is not a landmark.

A landmark must look like the place the region is remembered for, never a road scene with more fences. If the first blockout could pass for a road square with a building added, start again bigger (owner, 2026-12-22).

**Every room kind is a landmark (owner, 2026-12-31):** junctions, campfires, shops and rival camps are remade at landmark size too: the whole room is the crossroads, the camp, the market or the rival's camp, edge to edge. Their rows in the hero table below give the subject, not the size.

## 9. Hero

One thing the eye goes to first. **Size follows importance**, and a small lone tower in a field is never a landmark.

| Room | Hero | Share of the scene |
|---|---|---|
| Road square | a story piece: burnt house, bridge, way shrine | small |
| Junction | direction sign with a shrine or arch | small |
| Campfire | fire and tent in a sheltered hollow | small |
| Battle | bandit camp with tents, palisade, fire | about a quarter |
| Rival camp | rival's tents, banner, picket line | about a quarter |
| Shop | market stalls with smithy | about a quarter |
| Hub | tavern at the heart of a village | a whole village |
| **Elite** | **fortified outpost: palisade, gate, watch tower, camp** | **about a third** |
| **Miniboss** | **a whole ruined keep or fortress; the fight is in its yard** | **about half** |
| Castle gate | gatehouse with two towers, inner wall across the room | wall to wall |
| Barbican | gate with forward walls and towers | wall to wall |
| Hall | great hall, timber roof on stone | about a third |
| Bastion | tower with flanking walls, or a small fort | about a third |
| Chapel | church with its tower | about a third |
| Arcade | pillars carrying a wall walk | about a third |
| Watch | tall tower with its yard | about a quarter |
| Keep | stone block with corner towers and a spire | about half |

**Castle rules:**

- A castle is **assembled**, never a lone piece. `KITS` in `tools/make_scenes.py` snaps Knights pieces together in metres. Knights towers are 3 m slices: stack them and cap them.
- A curtain wall runs **end to end on the scene's edge**, with towers at the corners. Never a scattered single wall section.
- Path squares flank their exits with towers. Rooms do not: they have a lane at every possible exit, and the unused ones are closed with a wall section (`CLOSED` in `data/run/explore_regions.gd`).
- A castle scene's corners hold what keeps a garrison alive: stables, forge, tents, stores, a garden (`ward_life`). A yard is never bare stone.
- The pale specks on Knights walls are stone blocks in the model, not a fault. Keep the castle's ambient light high (`ambient_energy`), or they turn to white dots on the shaded faces.
- Gate squares have an inner wall with an arch the road runs through. No tile walls.
- Fantasy Kingdom's castle walls are thin tan panels and do not match Knights: do not mix them.

Buildings block their full footprint, measured from the model. A building's door faces its yard or road.

## 10. Story clusters

Props come in **clusters that prove the story**, not spread evenly: 3 to 7 props around a centre, within 2 tiles, then stop. Each cluster sits where its story would put it, such as a cart in the ditch beside the road, not on a free tile.

| Cluster | Props | Regions |
|---|---|---|
| Market corner | stall, crate stack, sack stack, barrel | village |
| Smithy yard | anvil, workbench, wood pile, barrel | village, castle |
| Farm yard | hay pile, hay cart, sack, fence | village, river |
| Woodcutter | ground logs, wood pile, log, stool | forest, village |
| Road camp | tent, fireplace, crate, sack | forest, river, cliff |
| Way sign | direction sign, torch, stone pile | any road |
| Tavern yard | table, stools, barrel stack | village |
| Fallen wall | broken wall, stone stack, stone pile, wall pillar | ruins |
| Abandoned cart | hand cart, sack, crate | river, cliff, ruins |
| War camp | battle banner, tent, crate stack, torch | castle, rival camps, fights |

Limits: a road square gets 2 clusters, a room 2 to 4. No cluster on a content slot or an entry.

Fences, hedges and walls **enclose something**: a pen, a field, a yard, a road edge. A fence with nothing to fence does not go in.

## 11. Planting

Plants grow where the land says they would, in masses with clearings:

- **Trees** pack along crests, frames and water, mixed in species and rotated. Solid low-poly crowns everywhere: no model with separate leaf cards, in any region (`docs/ui/ui_game_readability.md` O9). Crowns, bushes and rocks do not intersect (`CROWN` in `tools/make_scenes.py`). Tall in the middle of a mass, smaller at its edge.
- **Bushes** step down from trees to open ground, so a wood has an edge rather than a line.
- **Ground cover** gathers under trees, along walls and at water. It thins out towards road and arena. Lone tufts spread evenly over open ground read as noise.
- **Water** has reeds and rocks on its banks.
- **No accidents in the land:** a lone tile standing up or sunk among its neighbours, or a small pit no one can reach, is smoothed away (`tidy_land`).
- **Open ground** keeps its detail with far-apart islands: a tree or a rock with a bush and plants round it, useful as cover in a fight. None in the arena or on a road.
- **Variety:** every category in a region has at least 3 different models **[checked: region tables]**. The same model never stands within 2 tiles of itself **[builder rule]**.

**Ground paint** stays as per-tile colour patches, tuned calmer, with less contrast between neighbouring tiles. Patches follow the land rather than noise alone: worn earth by paths, darker grass under trees, stone in a castle.

## 12. Light and camera

- **Light comes from the scene's story**, within its region's palette (`LOOK` in `data/run/explore_regions.gd`): dusk at a camp, cold dawn on a battlefield, noon in a market. Strong direction, long shadows. Light may change between neighbouring squares.
- **The camera stays the same on entering a place** (owner, 2026-11-02): it keeps its turn and zoom between scenes, and no opening shot plays. A scene must read from the game's normal view.
- **Foreground framing:** branches, rocks or wall tops at the near edge frame the view like a shot in a film. They **fade** when a unit or the cursor is behind them, and as the camera turns.

## 13. Model import rules

Unity materials do not survive in an FBX, and Synty files hold more than the model. The importer and `scripts/explore/synty_prop.gd` deal with this; keep them in mind when something looks wrong:

- **Only LOD0 is drawn.** Synty files hold every LOD, ending in flat billboard cards. Drawn together they look like flat atlas squares in the trees.
- **Each surface uses the texture from its Unity prefab**, read through the `.mat` file, including prefab variants. Stretching a colour atlas on a leaf card gives sticks or squares.
- **Vertex colours are never colour.** They are wind masks for Unity's shaders, and turn models dark or black.
- **Flat models are capped in width**, so a flower patch scaled to a height cannot grow huge.
- Check that a "tower" is whole. The Knights `Castle_Tower` models are 3 m slices of a tower.
- Look for buried foundations: `tools/synty_bounds.json` measures from the ground, and a model reaching below its pivot is buried that far.

## 14. Adding a model

1. Check it against sections 1 and 2.
2. Add a line to `tools/synty_manifest.txt`, with its height from section 3 (a `*` brings a whole family).
3. Run `tools/import_synty.py`, then import in Godot, then `scripts/tools/synty_measure.gd`, then `tools/make_scenes.py`.
4. Run the validator, then look at it in `scenes/run/explore_scene_preview.tscn` (F6): next, previous and search over every scene. `EXPLORE_SHOT=<png> EXPLORE_START=<location>` saves a screenshot. A rule that reads well can still look wrong.

## 15. Editing a scene by hand

The scene editor is the edit mode of `scenes/run/explore_scene_preview.tscn` (F6, then Tab or the Edit button). It has the tools `tools/make_scenes.py` builds with. Decisions: `docs/decisions/exploration/2026-11-12-scene-editor.md`. Code: `scripts/tools/scene_editor/`.

| Tool (key) | Left drag | Right drag |
|---|---|---|
| Props (1) | Place, Scatter (brush and density), Erase, Turn, Move. Pick a family for a random model each time, or one model | Erase (Place, Scatter), turn back (Turn) |
| Height (2) | Raise, Lower, Flatten (to the first cell's level), Set level, Wall, Hole | The opposite; fills a hole |
| Road (3) | Paint road cells (ground paint) | Erase |
| Markers (4) | Add a player start, enemy start (with its group), rival spot, slot, or an exit or entry cell of the picked exit | Remove |
| Stamps (5) | Put a story down, levelling the ground under it. R turns, F mirrors. Capture saves props you drag over as your own stamp | |

- Blocking props snap to cells and quarter turns, and never take a cell under another blocker or a marker. Decor may stand off the cell centre at any angle. Alt+click picks the prop under the mouse.
- Ctrl+Z, Ctrl+Y, Ctrl+S. Save writes the scene and marks it `hand_edited`: `tools/make_scenes.py` never overwrites it again. To let the builder have it back, set `metadata/hand_edited = false` in the file.
- The panel lists warnings (walkable share, exits cut off, markers blocked or unreachable, too few starts). They never block a save; the validator (`scripts/tests/explore_test.gd`) is still the check.
- Story stamps come from the builder: after changing a story in `tools/make_scenes.py`, run `ONLY=stamps python tools/make_scenes.py` to rewrite `data/explore/stamps/stories.json`. Own stamps are in `data/explore/stamps/own/`.
- New scene makes a blank, levelled room or road square with exits, five player starts and six enemy starts, ready to shape.
- Each stroke redraws the whole scene, the way exploration draws it, so a stroke takes a moment.

## 16. Blockbench kit maps: context from past reviews

What the owner said about earlier scenes, and why. **Context for your judgement, not a pattern to build**: each note
answered one scene, and a new scene may rightly do otherwise. Don't copy the structures named here. Where a note
states an engine fact (clearance, blocking, import), that does hold. These maps use the kit in `art/kit/props/map/`,
not Synty; the first approved one is `showcase/miniboss_2` (2026-11-27).

### The two that matter most

**1. Map size: full fight-room size. Never shrink the map to make things look big.**

- Sizes follow section 7. The keep is **23 wide by 21 deep**.
- A 15 x 15 copy looked bigger only because the preview zooms to fit the map. In play the camera keeps one distance whatever the size, and the fight lost nearly half its ground.

**2. Model size: build it at its real size. Never scale a model in the engine.**

- A bigger piece is a new model in the kit (`workflow/art/sources/props/map_kit.js`), 16 texels to a tile, 8 to a height level.
- Legs and walls **fill whole tiles**, and the footprint is exactly those tiles.
- A leg **reaches down to the level it stands on**, even when the middle of the piece stands higher. An arch scaled 1.45 times in the engine floated.
- Spectacle comes from height: back masses about 1.5 times taller than the first draft (gable, windows, piers, the heart's arch).

### Ambition first

Each sample must be **as bold as the strongest one before it**. A cliff crossroads built as a flat floor with a small watchtower was turned down for it.

- Start with **one big idea that changes the shape of the whole map**: a chasm, a bridge across it, a fortress on a rock. Decide that before placing anything.
- The focal structure is **large and central to play**, not a small thing pushed to the back.
- Land is part of the idea: it drops, rises and splits. A mostly flat, mostly walkable floor is a sign the idea is missing.
- An old room's story is a **seed, not a limit**: keep what it says, never its small scale or layout.
- The checks below keep a bold map readable. None of them is a reason to make it smaller.

### Clearance and water

- A way **under** anything clears a unit with room to spare: the tallest sprite is 22 px, so keep at least 28 texels (flat over the way; no arch dip, banner or lip hanging into it). A deck three levels up is not enough by itself.
- Water is built **from its source**: where it comes out, the channel and banks it runs in, the lip, a ledge, the pool. A sheet of water stuck on a cliff face was turned down.

### Theme and living things

From the forest ruin (`forest_1()`, `showcase/forest_1`).

- The focal theme **repeats in secondary structures** (more trees, a roost in them). A secondary structure sits near the fight ground, is big enough to fight on, and **joins the focal one in a loop**. A small dead-end platform at the edge went unused.
- A living focal point gets **natural detail**: bark ridges, burls, hollows, fungi, ivy, moss, a nest, roots, small plants at its foot. Doors, pegs and lanterns on it were turned down.
- Trees come in **several shapes** (broad, tall, young, dead, willow among the pines). Leaves are uneven clusters of blocks, never stacked flat plates. Only young trees toward the camera.
- Big flat wooden floors take a dark material; pale boards wash out to paper in the light.
- Kit textures are imported **uncompressed** (`lossless_kit()` in `showcase.py`; after a re-export: import, run it, import again). Compression bled red bands across the oak's bark.

### Villages

From the owner's play of `village_1()` (2026-11-28).

- Village maps are **26 x 26**. Lanes are **one tile wide** (wide paving was turned down), every exit has one, and no door sits on the map's edge. Set `s.streets = True`, or lanes to closed exits are not painted.
- A house nobody can enter has a **thatched roof** and is turned **side-on**; houses that open face the camera with their gable. None is pushed to the edge or stands in front of another.
- A tall house beside a stair or balcony is part of that composition: removing it was turned down.
- **Blue roofs mean military or war buildings** (a watchtower, a keep). A tavern, shop, smithy or home is never blue.
- No lane runs to a blocked exit (`s.streets` takes it back to its junction).
- A room indoors is left by its **doormat**, the three front tiles; step on it, no button.
- A second storey is a **real floor in the same scene** (decks, a stair you walk), never a swap to another scene. Only the floor you stand on is shown; upper pieces are named `c_up_*`.
- A trade's sign is **small** and hangs flat **beside** its door at head height. It never covers the door or the house front.
- Nothing stands in front of an important building: no walkway, balcony or other house over its door.
- The tavern is the **largest building** and has quarters upstairs.
- **Thatch means a plain house** nobody can enter; buildings that open have tile or slate roofs.
- Plain houses are solid, gable to the camera, never a thin flat roof slab, and stand clear of the map's edges.
- Every street **runs right to its exit** and stays painted (`s.streets = True`; without it the game grows grass over roads that lead to no open exit).

### Landscape

From the owner's review of the Fallen Giant rooms (2026-11-28).

- A scene is a **focal object on a primary landscape** (a mountainside, a river in flood). A good object on flat banks was turned down.
- The landform must show its own scale: a waterfall is **much taller than the cliff it crosses**, built as a tall rock mass behind the play (models may rise above the tile height limit).
- **Nothing is cut with a ruler:** cliff lips, river banks, fords and shelf edges wander; rock lies at their feet; surfaces patch (stone, dry earth). A straight chasm or a square pool was turned down.
- Trees in a few **stands** with open ground between; a wall of trees hid the river and was turned down.
- **Readable first**: one water channel, two banks, one focal object. A busy river (island, bridge, rapids, logjam, ferry) was called incomprehensible. `mossy_brook` follows the owner's painted reference.

### Cohesion and story

Check these before calling a map done (environment-art principles; sections 4 to 10 still apply).

| Check | On the keep |
|---|---|
| **One story**, told by the ground: front to back reads as what happened | a siege wreck outside, the breached wall, a deserters' camp, the warlord's dais, the lord's hall |
| **One focal point**; everything else is quieter | the heart's arch with the great gable behind it |
| **A leading line** carries the eye to it | the road from the gate to the dais |
| **Three silhouette layers**: low front, middle, tall back | broken outer wall; arch, walkway and viaduct; gable and corner towers |
| **Rest areas** between clusters of detail | the open grass round the dais, which is also the fight ground |
| **Contrast** separates the shapes | grey stone on grass; banner and braziers the only warm spots |
| **Damage has one history**: it fell for a reason, and what fell lies below | broken upper floors with the fallen slab; rubble at the breach |
| **A character's height** is the measure for doors, arches and parapets | section 3: about 1 tile tall |
| **Reused kit pieces** on one grid and one texel density | both sides use the same tower, arches and floor |

### Composition

- Keep the view clear: what stands between the camera and the play is lower than what is behind it. This is about sight, not a fixed layout; the tallest mass may stand in the middle.
- Leave fighting room, where the idea puts it: a plaza, a bridge, a floor under it. It need not be the middle, and it need not be one level.
- **Even margins:** the same empty ground past the walls on both sides (one tile on the keep). 3 tiles on one side and 1 on the other was caught at once.
- **Nothing may look stretched.** When a side grows, give it a reason: the keep's longer west wing ends in a tower that mirrors the east one. A long flat walk gets arches under it.
- The camera starts **straight on**, not at a corner.

### Structures are places, not props

- A big structure is usable: a tower, wall or viaduct has a top to stand on, reached with a normal jump (1). A tower nobody can stand on was turned down. What cannot be stood on rises behind it or along its far edges.
- Join them up: stairs, decks, walks and bridges connect, so one climb leads to the next.
- An **arch or opening is the same both sides** and nothing hangs into it. Damage goes on top, above the opening. Stepped whole blocks read better than turned cubes.
- Every ruin belongs to a building. Broken walls trace its footings or stand on its walls. No lone columns, no single wall seen edge-on (both read as sticks).
- No thick slabs: a wall walk is one tile wide and steps down.

### Ground

- **Grass underfoot**, so grey stone has contrast. Paving only where a path or a structure needs it.
- Use the picked auto tiles and the standard ground colours. No colour overrides, and no palette change without the owner's yes.
- Grass, flowers and pebbles are strewn sparsely, off the tile centres, thicker against walls and rocks (`scatter_cover`). This replaces section 4's ban on random scatter, for ground cover only. Sparse: the dense first pass was cut by half.

### From the river crossing (`river_1()`, `showcase/battle_1`)

**Goal:** 4 to 5 hand-made sample scenes, then generate the rest automatically from what they share. Samples so far: the tall keep, the river crossing.

**Focal structure**
- One structure owns the scene, long or tall enough to be seen as such. For a bridge, the player's bank shrinks to **2 tiles** so the bridge can be long.
- **Spires and roofs are wanted**, at full size: a turret is 2 x 2 tiles, windows and doors are a unit's size. Small roofs on small bodies were turned down.
- A defended end gets a **gatehouse**: two matching towers joined by an arched bridge. A walk under it clears a unit easily (the underside sits just below the turrets' roof cones), and an arched walk rises in its **tile heights**, not only in its look.
- Damage is an uneven bite with torn edges and debris below, never a straight slot.

**Walking and fighting on it**
- Railings stand **outside** the deck, so every walkable tile stays whole.
- Stairs may **turn** toward where they lead; check every one is reachable.
- The path runs right up to the structure.
- Barricades are solid, plain plank walls two tiles long.
- **A model placed by hand blocks nothing by itself:** use `solid()` for every wall, leg and house. Walking into a wall was caught in play.
- Blocking an upper-floor tile is not possible yet: props up there are looks only.

**Land and items**
- Banks are never flat: terraces, crags, an uneven shore, rocks in the water.
- Usable items stand where someone would leave them, against a wall by the story they belong to. No campfire unless asked.

**Check before calling it done:** open the scene in the preview, press **Explore test**, and walk the whole map with the party.

### Working on an approved scene

- Change only what was asked for. A bigger idea goes in a **copy** of the scene, and the original stays.
- When a request could mean two things ("the space", "these stairs"), ask which before changing.
- Run `m.check_floors` on every climbable cell, then look at it in `scenes/run/explore_scene_preview.tscn`.

### The Overgrown Watch rooms (2026-11-28)

| What was rejected | What the owner was after |
|---|---|
| A second variation with the same tower, spot and layout, in a burnt biome | A different composition and landform; the biome kept unless asked |
| Roads to all four sides | A road only where it leads somewhere |
| A siege tower toppled flat | A secondary structure as much a spectacle as the main tower |
| Ground patches everywhere; then plants cut to calm it | Calm ground, dense plants |
| A roof sitting on one corner; later a thin roof slab, and extra rafters | One coherent head, or none; nothing added that was not asked for |
| A tower that was mostly its back wall | A tower solid from every turn of the camera |
| A platform on posts with an outside stair; then a one-tile ledge | A climb that suits a watchtower (a ladder), and a floor deep enough to use |
| Trees along one side | Both sides furnished |

