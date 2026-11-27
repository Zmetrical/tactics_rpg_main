# Structures as Terrain Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A gatehouse test map where units walk through the arch, climb to the wall tops by stairs or ladder, fight from both floors and can be pushed off.

**Architecture:** One `Grid`, with the upper floor stored as cells offset by `Grid.UPPER_X`, so `cell + direction` stays on its floor. Floors connect wherever a neighbouring tile's height is within the unit's jump, plus explicit ladders. A structure is map data (heights, deck cells, ladders) drawn by a model fitted to that data, with the terrain blocks under it not drawn.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility; Blockbench kit (`workflow/art/sources/props/map_kit.js`); Python (`tools/scenes/showcase.py`).

**Spec:** `docs/superpowers/specs/2026-11-27-map-redesign-design.md`; decisions `docs/decisions/exploration/2026-11-27-map-redesign.md` (the record wins where they differ).

**Later plans, not here:** breakable pieces, levers (portcullis, drawbridge), dropping stones (plan 2); entering buildings at rest and shop places (plan 3); water; the scene editor and validator; then the Broken Keep rework on top of this plan.

## Global Constraints

- Godot: `D:/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe`. Tests are `extends SceneTree` scripts: `<godot> --headless --path . -s res://scripts/tests/<name>.gd`, each ending `FAILS <n>`.
- Never write or delete `run_save.dat`: set `APPDATA` to an empty scratch folder for every Godot run and checksum the real file before and after.
- A cell stays a `Vector2i`. `Stage3D.STEP` = 0.5 world units per level.
- Heights 0 to 6. `Tiles` GridMap layer y = 0: items 0-3 heights 0-3, item 4 wall, items 5-7 heights 4-6. Layer y = 1: deck cells, same height items.
- A deck needs at least 3 levels over the ground under it for that ground to stay walkable.
- Jump is 1; the Fighter line (`data/units/fighter.tres`; promotions keep its jump) is 2. **Assumed** enemy with 2: `orc.tres`. Leap skills reach `jump + Tuning.JUMP_EXTRA_HEIGHT`, so the Fighter's rise too.
- Falling: 1d4 for each level dropped beyond the first, both sides. Areas hit the aimed floor only. A deck between shooter and target stops a shot.
- A ladder step costs 1 extra movement.
- Scenery is medieval; the Adventure Begins images are never opened.
- Existing maps load and play unchanged.
- Commit only this plan's files.

## Review Focus

- Two units on the same tile, one above the other: distance is 1, never 0; no skill treats one as the caster's own tile.
- A push at a deck's end where the next ground tile is level with the deck: the unit steps across, takes no fall damage.
- A unit pushed off a deck onto an occupied tile: it is blocked as by any unit (bump damage), never stacked.
- The mouse over a deck with a unit beneath: that unit can still be targeted.
- A room turned or mirrored by `LocationLoader`: decks and ladders turn with the ground.

---

### Task 1: Floors in `Grid`

**Files:**
- Modify: `scripts/battle/grid.gd`
- Test: `scripts/tests/floors_test.gd` (new, shaped like `blocked_shot_test.gd`)

**Interfaces (Produces):**
- `const UPPER_X := 1000`
- `static func is_upper(c: Vector2i) -> bool` (`c.x >= UPPER_X / 2`)
- `static func base(c: Vector2i) -> Vector2i`; `static func upper(c: Vector2i) -> Vector2i`
- `var ladders: Dictionary` (cell -> Array[Vector2i], both directions); `func add_ladder(a: Vector2i, b: Vector2i) -> void`
- `func set_deck(cell: Vector2i, height: int) -> void` (`cell` is the ground coordinate)
- `func steps_from(c: Vector2i, jump: int) -> Array` of `[Vector2i, int extra_cost]`
- `static func distance(a, b)`: Manhattan of the bases, and 1 when the bases match but the floors differ

- [ ] **Step 1: Write the failing tests** on a 5 x 3 field: ground height 1, a deck of height 4 over x = 1..3 on row 1, a height-3 pillar tile at (0, 1) and at (4, 1).

```gdscript
_check("walks under the deck", g.reach(Vector2i(1, 0), 6, 1, {})["dist"].has(Vector2i(2, 1)))
_check("steps from the pillar onto the deck", _to(g, Vector2i(0, 1), 1).has(Grid.upper(Vector2i(1, 1))))
_check("no climb from the ground to the deck", not _to(g, Vector2i(2, 0), 1).has(Grid.upper(Vector2i(2, 1))))
g.add_ladder(Vector2i(2, 0), Grid.upper(Vector2i(2, 1)))
_check("the ladder goes up for 2", g.reach(Vector2i(2, 0), 6, 1, {})["dist"][Grid.upper(Vector2i(2, 1))] == 2)
_check("same tile, other floor, is distance 1", Grid.distance(Vector2i(2, 1), Grid.upper(Vector2i(2, 1))) == 1)
_check("low headroom closes the ground", not low.is_walkable(Vector2i(2, 1)))   # a second grid, deck height 2
```
`_to(g, c, jump)` maps `steps_from` to its cells.

- [ ] **Step 2: Run `floors_test.gd`.** Expected: parse errors or FAIL lines.
- [ ] **Step 3: Implement.** `steps_from` offers, for each of `DIRS`, both floors of `base(c) + dir` that are walkable and within `jump`, then the ladders. `reach` walks `steps_from`.
- [ ] **Step 4: Run `floors_test.gd`, `blocked_shot_test.gd`, `m3_test.gd`.** Expected: `FAILS 0` each.
- [ ] **Step 5: Commit** `feat: two floors in the battle grid`.

### Task 2: Map data

**Files:**
- Modify: `scripts/battle/map_loader.gd`, `scripts/battle/battle_view.gd` (`grid_from_map`), `scripts/explore/location_loader.gd` (`_turn_map`), `data/maps/tile_library.tres`
- Test: `scripts/tests/floors_test.gd`

**Interfaces:**
- Consumes: Task 1.
- Produces: `MapResult.decks: Dictionary` (ground cell -> height), `MapResult.ladders: Array` of `[Vector2i, Vector2i]`, `MapResult.bare: Dictionary` (ground cells whose block is not drawn).
- Scene format: a `Ladders` node with one child per ladder, metadata `from`, `to` (Vector2i, `to` may be an upper cell); root metadata `bare` (PackedVector2Array).

- [ ] **Step 1: Failing test:** build `res://scripts/tests/maps/floors.tscn` (hand-written, 6 x 6: heights 0..6, a 3-tile deck, one ladder, two bare cells) and assert `r.valid`, `r.decks.size() == 3`, a height-6 tile reads 6, and that a rot-1 turn through `_turn_map` moves a known deck cell and ladder to the rotated coordinates.
- [ ] **Step 2: Run.** Expected: `MapLoader.build` rejects the file.
- [ ] **Step 3: Implement.** Add MeshLibrary items 5-7; item 4 stays wall; `grid_from_map` calls `set_deck` and `add_ladder`. Markers stay on the ground floor.
- [ ] **Step 4: Run `floors_test.gd` and `explore_test.gd`** (note failures that exist before this task by running it first). Expected: no new failures.
- [ ] **Step 5: Commit** `feat: decks, ladders and levels 4 to 6 in map scenes`.

### Task 3: Drawing and picking

**Files:**
- Modify: `scripts/battle/stage_3d.gd`, `scripts/explore/ground_paint.gd`, `scripts/explore/kit_ground.gd`, `scripts/battle/combat_director.gd`
- Test: `scripts/tests/floors_test.gd`

**Interfaces:**
- Produces: `Stage3D.cell_to_world` places by `Grid.base(cell)`; `pick_cell(ray_origin, ray_dir, grid, skip := {}) -> Vector2i` ignores cells in `skip`; `Stage3D.bare: Dictionary` read by `fill_terrain` and `_build_mask_terrain`.

- [ ] **Step 1: Failing tests:** `cell_to_world(Grid.upper(Vector2i(2, 1)), 4) == Vector3(2, 2.0, 1)`; a straight-down ray over a deck picks the upper cell, and picks the ground cell when the deck cell is in `skip`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Find every direct use with `grep -nE "Vector3\([^)]*(cell|c|at|to|from)[a-z_]*\.[xy]" scripts/battle scripts/explore -r` and route it through `cell_to_world` or `base`. Blocks are drawn for ground cells not in `bare`; a deck cell not in `bare` is a one-level slab.
- [ ] **Step 4: Run the tests.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** `feat: draw and pick two floors`.

### Task 4: Shots, pushes, falls, jump

**Files:**
- Modify: `scripts/battle/battle.gd` (`shot_stop`, `_push`), `scripts/spells/spell_geometry.gd` (`line`, `snap_dir` callers), `scripts/battle/rules.gd` (`back_blocked`), `data/units/fighter.tres`, `orc.tres`
- Test: `scripts/tests/floors_test.gd`

**Interfaces:**
- Produces: `Grid.landing(from: Vector2i, dir: Vector2i) -> Vector2i` (same floor of the next tile if it exists, else the other floor if lower, else `from`); `Battle.FALL_DIE := 4`.

- [ ] **Step 1: Failing tests:**
  - a shot from a deck to the unit under it, and from the ground to a unit on a deck beyond a nearer deck tile, is stopped;
  - a shot along a deck is not stopped;
  - `SpellGeo.line` between floors returns cells that all pass `has_tile`;
  - a mace push off a 3-level-high deck moves the victim to the ground and takes between 2 and 8 damage (2d4);
  - a push at a level deck end deals none; a push onto an occupied landing tile deals bump damage and does not move;
  - `fighter.jump == 2`, `ranger.jump == 1`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** A deck over any tile of the line, ends included, stops the shot when the shooter's and target's heights are on opposite sides of the deck's height. Fall dice are rolled with the battle's rng.
- [ ] **Step 4: Run `floors_test.gd`, `blocked_shot_test.gd`, `combat_feel_test.gd`, `push` cases in `earthshaper_skills_test.gd`.** Expected: no new failures.
- [ ] **Step 5: Commit** `feat: cover, falls and jump on two floors`.

### Task 5: Everything else that does tile arithmetic

**Files:**
- Modify: whatever the test finds in `battle.gd`, `ai_brain.gd`, `combat_director.gd`, `weapon_variants.gd`, `explore_view.gd`
- Test: `scripts/tests/floors_fight_test.gd` (new)

- [ ] **Step 1: Write the test:** on `floors.tscn`, every ranger, fighter, mage and acolyte skill is aimed from a deck cell and from a ground cell at every tile in range; assert no script error, every returned cell passes `has_tile`, and an area aimed on a deck returns no ground cell. Then run 20 seeded AI-against-AI turns and assert no unit shares a cell and none stands on a missing cell.
- [ ] **Step 2: Run.** Record each failure.
- [ ] **Step 3: Fix each with `Grid.base` / `Grid.distance`**; a raw `a - b` or `abs(a.x - b.x)` between two units takes bases.
- [ ] **Step 4: Run both floor tests and `enemy_ai_test.gd`.** Expected: `FAILS 0`.
- [ ] **Step 5: Commit** `fix: tile arithmetic across floors`.

### Task 6: The gatehouse and its test map

**Files:**
- Modify: `workflow/art/sources/props/map_kit.js` (piece `s_gatehouse`), `tools/scenes/showcase.py`, `scripts/explore/foreground_fade.gd`
- Create: `scenes/explore/showcase/gate_test.tscn` (written by `showcase.py`), `scenes/explore/props/map_s_gatehouse.tscn`

**Interfaces:**
- Consumes: the scene format of Task 2.
- Produces: a `STRUCTURES` table in `showcase.py`: `name -> {model, heights: {(x, z): level}, decks: {(x, z): level}, ladders: [((x, z, floor), (x, z, floor))]}` and `Map.structure(name, x, z)`, which writes those into the scene and marks the cells `bare`.

Layout, 17 x 15, ground level 1, after the owner's picture: two towers 3 x 3 with walkable tops at level 6; a passage 3 wide between them with a deck at level 5 joining the tops; stairs along the inner west wall (levels 2, 3, 4, 5) up to the west tower; one ladder up the east tower; a timber house as a plain structure with a level-3 walkable roof walk, reached by jump 2 (the Fighter line).

- [ ] **Step 1: Model** the gatehouse so every walkable surface is exactly 8 texels per level above the ground, with battlements on the outer edges only and never over a walkable tile.
- [ ] **Step 2: Add `Map.structure`** and an assert in it: every structure cell is reachable from the map's exits for jump 1, ladders included.
- [ ] **Step 3: Run `python tools/scenes/showcase.py`.** Expected: `gate_test: 17x15` and no `REFUSED`.
- [ ] **Step 4: Fade** the structure's deck and any wall between the camera and a unit or the cursor, and pass faded deck cells to `pick_cell` as `skip` when a unit stands beneath.
- [ ] **Step 5: Screenshot** in the scene preview from all four quarter turns and show the owner.
- [ ] **Step 6: Commit** `feat: gatehouse test map`.

### Task 7: Play it

**Files:**
- Modify: `scripts/tools/combat_preview.gd` (load a map scene by path: `COMBAT_PREVIEW_MAP`)

- [ ] **Step 1:** Load `gate_test.tscn` in the combat preview with a party of four against goblins.
- [ ] **Step 2:** With the owner or by driving it: walk under the deck, climb by stairs and by ladder, shoot down, push a goblin off, cast an area on the deck. Note what reads badly.
- [ ] **Step 3:** Record the findings in the decision record and commit.
