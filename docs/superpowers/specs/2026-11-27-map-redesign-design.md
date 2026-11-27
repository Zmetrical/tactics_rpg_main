# Map redesign: design and build order

Decisions: `docs/decisions/exploration/2026-11-27-map-redesign.md`. Status: **awaiting the owner's review; nothing built.**

## 1. Two floors

**Pick: the upper floor is stored as extra cells.** A deck cell is `Vector2i(x + UPPER, z)`, `UPPER` a large offset.
- `Grid` gains `is_upper(c)`, `base(c)`, and one neighbour function that knows where a deck meets the ground (its ends and stairs).
- Because the offset survives `cell + direction`, areas, pushes and paths on a deck stay on that deck without changes.
- Anything that compares two floors goes through helpers: `Grid.distance`, `SpellGeometry.line / ray / snap_dir`, and every cell-to-world conversion (`Stage3D.cell_to_world`, `cell_top`, about 20 direct `Vector3(cell...)` uses, mostly `combat_director.gd` and `stage_3d.gd`).

**Rejected:** `Vector3i` positions (hundreds of lines in `battle.gd` and `combat_director.gd` alone); a second `Grid` per floor (every caller would have to pick one).

**Risk:** code that does its own tile arithmetic (`a - b`, `abs(a.x - b.x)`) gives nonsense across floors. Task 1 finds these on a test map before anything is built on top.

| What | Rule |
|---|---|
| Authoring | The `Tiles` GridMap's layer y = 1 holds deck cells, item = height. `MapLoader` stops refusing `y != 0` for it |
| Headroom | A deck needs at least 3 levels over the ground cell under it to leave that cell walkable |
| Moving | Floors connect only where heights differ by no more than the unit's jump at a deck end or stair |
| Shots and sight | A deck between shooter and target stops the shot (added to `battle.gd` `shot_stop`) |
| Areas | The aimed floor only |
| Falling | Pushed over an open edge: lands on the floor below, damage per level beyond the first |
| Picking | `Stage3D.pick_cell` already takes the nearest surface hit, so decks come out on top |
| Seeing under | A deck fades when a unit, the cursor or a highlight is under it (`foreground_fade.gd`) |

## 2. Height and water

| What | Rule |
|---|---|
| Levels | Items 0 to 3 stay height, 4 stays wall; new items carry levels 4 to 6 and shallow water |
| Backdrop | Cliffs and towers above level 6 are tall non-walkable props with fade, not tiles |
| Shallow water | Walkable, drawn with the combat water surface (`shaders/water_surface.gdshader`) |
| Deep water | Not walkable, same surface, lower. A push into it stops at the bank |
| Waterfalls | Scenery props with a moving texture |

## 2b. References

- **Owner's Synty library** (`D:/Workshop/Asset_Models/My Model Fantasy/`: Fantasy Kingdom, Knights, Nature Biomes, Ancient
  Empire, Elven Realm, Dungeon): inspiration for what a piece is and its silhouette, remodelled in Blockbench. The theme
  bans in the set dressing rules stay. `My Models/` holds only sci-fi packs and is not used.
- **Final Fantasy Tactics and Tactics Advance 2** (owner's picture sheet): direction only, never traced or fed to the
  Blockbench tools. Taken from it: stepped stone columns, timber walkways on stilts, plank bridges, gatehouses
  with banners, half-timbered houses with slate roofs, fences along terraces, tall thin trees, a clean cut block edge.

## 3. New pieces (Blockbench, 16 texels per tile, medieval only)

Full list for the showcases; later batches add more per region.

| Group | Pieces |
|---|---|
| Bridges | stone arch (2 spans), deck, parapet, broken end, timber walkway, rock arch |
| Castle and ruins | round tower segments and caps, square ruined tower, arcade, broken wall (3 heights), great arch, stairs, wall walk, rose window ruin, rubble slope, hanging ivy |
| Mountains | cliff spire (3 sizes), strata face, cave mouth, ledge, boulder pile, cliff pine |
| Water | waterfall (3 heights), foam, banks, stepping stones, reeds |
| Village and timber | gatehouse with banners, half-timbered houses with slate roofs, stilt walkway and ramp, fence runs, tall thin tree |

## 4. How a scene is made

Each scene is a hand-written layout of its own: no shared story template and no random placement of structures. Layouts stay as
code for `tools/make_scenes.py` (one file per region under `tools/scenes/`, so batches don't collide), with the scene editor for
touch-ups. Random choice is left only for small ground cover. A scene keeps its file name, title, story, exits and slots, so the
run map and saves don't change.

Each layout starts from a one-line brief: story, hero structure, the two or three levels of the fight, what the lower floor is for.

## 5. Build order

| # | Work | Done when | Skills |
|---|---|---|---|
| 0 | The other session's uncommitted changes are committed (they touch `battle.gd`, `stage_3d.gd`, `explore_view.gd` and others) | clean tree on `itemization` | |
| 1 | Spike: two floors on a small bridge map in the combat preview | move over and under, shoot, push off; the list of cell arithmetic to fix | `godot-prompter:godot-testing` |
| 2 | Two floors in full: movement, targeting, shots, AI, pushes and falls, picking, camera, fade, party walking | a test per rule in `scripts/tests/` | `ai-navigation`, `camera-system`, `godot-testing` |
| 3 | Levels 4 to 6 and water; the scene editor learns floors and water; validator updated | `explore_test.gd` accepts a two-floor map | `shader-basics` |
| 4 | The showcase pieces | each seen in the prop preview and approved | `assets-pipeline`, `3d-essentials` |
| 5 | The four showcase scenes, in the scene preview only | the owner walks and fights each one | |
| 6 | Batches by region and kind, replacing old scenes on approval | all 279 replaced | |

Steps 3 and 4 can start before step 2 ends; step 4 does not wait for step 0. The first showcase that needs no deck or water (the
keep or the miniboss) can be shown early for the look.

## Watch
- **Size:** `CAM_MAX_DIST` (60) may need raising; loading was just brought to about 1 s per room and bigger scenes will raise it. Measure on the first showcase.
- **Effort:** 279 individual layouts is by far the largest part. No estimate until the four showcases are measured.
- Old and new scenes sit side by side in the game during step 6.
- Set dressing rules (`docs/exploration/set_dressing_rules.md` sections 2, 6, 7) are rewritten after the showcases are approved.
