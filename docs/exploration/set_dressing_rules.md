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

## 16. Blockbench kit maps: important notes

Approved by the owner on 2026-11-27 on the tall Broken Keep (`miniboss_2()` in `tools/scenes/showcase.py`, preview `showcase/miniboss_2`). The model to copy is that scene. These maps are hand-laid and use the kit in `art/kit/props/map/`, not Synty.

**Proportion: height does the work**

- Little ground, tall mass: about **15 x 15**. The 23 x 21 version of the same story read as basic, with dead air above it.
- Scale the big masses up until the height fills the frame. A few large shapes beat many small pieces.
- Heights climb from front to back: low yard in front, the tallest mass behind. A front wall stays low enough that the courtyard still shows over it.
- The camera starts **straight on**, not at a corner.

**Structures are places, not props**

- A big structure is usable: a tower, wall or viaduct has a top to stand on, reached with a normal jump (1). What cannot be stood on rises behind it or along its far edges.
- Join them up: stairs, decks and walks connect, so one climb leads to the next.
- Every ruin belongs to a building. Broken walls trace its footings or stand on its walls. No lone columns, no single wall seen edge-on (both read as sticks).
- No thick slabs: a wall walk is one tile wide and steps down.

**Ground**

- **Grass underfoot**, so grey stone has contrast. Paving only where a path or a structure needs it.
- Use the picked auto tiles and the standard ground colours. No colour overrides, and no palette change without the owner's yes.
- Grass, flowers and pebbles are strewn sparsely, off the tile centres, thicker against walls and rocks (`scatter_cover`). This replaces section 4's ban on random scatter, for ground cover only. Sparse: the dense first pass was cut by half.

**Working on an approved scene**

- Change only what was asked for. A bigger idea goes in a **copy** of the scene, and the original stays.
- Run `m.check_floors` on every climbable cell, then look at it in `scenes/run/explore_scene_preview.tscn`.

