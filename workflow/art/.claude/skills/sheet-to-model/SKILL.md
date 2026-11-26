---
name: sheet-to-model
description: Build a Blockbench model for this game from the owner's character sheet in workflow/art/concepts/<name>/. Use when the owner says "build <name>", "model <name> from the sheet", or drops a sheet (front / side / back / top views) and asks for a model. The sheet sets the shape only; colours, scale, texel density and detail come from this project's rules (style_direction.md) so every model matches.
---

# Sheet to model

The owner draws or collects a character sheet. Sheets come in different art styles, so the
sheet decides **shape and which material goes where**, and nothing else. Everything that must
match across models comes from the project:

- `style_direction.md`: texel density, shapes, face patterns, painted light.
- `house_palette.json`: the only colours a model may use.

Use the `blockbench-mcp-modeling` skill for the tools and its modeling doctrine, with the
overrides below. Where the two disagree, this skill wins.

## Overrides to blockbench-mcp-modeling

- **No web references.** Skip `find_references`. These are original characters; web results
  would pull the design toward someone else's.
- **No palette from the sheet.** Do not call `make_palette` on the sheet image. Texture with the
  exact hex values from `house_palette.json`. `make_palette {colors}` takes one colour per key
  and builds its own ramp, which will not match the file's steps, so if you use `$material`
  names, check them with `get_palette` and fall back to the file's hex where they differ.
  The file's ramps run highlight, light, base, shadow, deep (index 0 to 4).
- **Same size, more layers** (owner, 2026-11-25). Heights stay this game's (table below), but
  build every model in the 4 layers of blockbench-mcp-modeling: body, then plates, belts and
  straps standing proud of it, then fringes and silhouette breakers, then 1-texel rivets,
  buckles and stitching. If `audit_complexity` says `too_primitive`, add layers, not height.
- **Drawn pixel art on every face** (owner, 2026-11-26). Each face carries its material's pattern
  as small clean shapes, as `style_direction.md` lists them: planks and grain, framed panels,
  stone courses, fur clumps, cloth folds, plates and rivets. No noise; the blockbench skill's
  material engine is a starting point at most, never the finish.
- **Light painted from above only** (owner, 2026-11-26). Upward faces a step lighter, sides at the
  base, undersides and crevices a step darker, a lit row along each form's top edge and a dark
  row along a face's bottom. Never a lit side: the camera turns in quarter turns.

## Scale (16 Blockbench units = 1 tile = 1 Godot unit)

One texel per Blockbench unit, 16 texels per tile, on every face (`style_direction.md`). Units are
3D figures about 24 units (1.5 tiles) tall.

| Category | Height | Cubes |
|---|---|---|
| Small prop (crate, barrel, sign) | 8-16 | 20-60 |
| Unit-size character | 18-24 | 80-150 |
| Large creature or big prop | 24-48 | 120-220 |
| Boss or building | 48+ | 200-350 |

Full list. Chibi proportions: the head is about 40% of a character's height.

## Steps

1. **Intake.** Read `concepts/<name>/`. Expect `sheet.png` (views in any layout) and an
   optional `notes.md` (category, which material goes where, anything the sheet does not show).
   If the category or a material is unclear, ask the owner in one short question before building.
2. **Cut the views.** Crop each view (front, side, back, top) from the sheet into
   `concepts/<name>/views/<view>.png`, then `load_reference {path}` each one.
3. **Blockout.** A unit-size creature starts from `sources/_templates/creature_body.bbmodel` (the fox's body, owner 2026-11-25): open it, save it as `sources/<name>/<name>.bbmodel`, reshape it to the sheet, and put species parts in its attach groups. Anything else: build the big masses at the scale above. `compare_reference` per view until
   `match_percent >= 85` on front and side (top and back if given).
4. **Detail.** Add the layers the blockbench skill describes, within the cube budget.
5. **Texture.** `pack_uv` at 1 texel per unit, then a texture the same size as the UV layout,
   painted from the house palette. No painted outline: the
   game's ink pass draws it.
6. **Style check.** Run the checklist at the end of `style_direction.md`, plus: height
   and cube count inside the table, every colour from the palette, `check_model` clean
   (no z-fighting, no off-grid parts). Show the owner a `screenshot_views` front, side and
   three-quarter, and wait for their OK before export.
7. **Export.** Save the Blockbench project as `sources/<name>/<name>.bbmodel` (stays in this
   workspace) and the game file with
   `export_model {path: "C:/Users/bersa/Downloads/tactics_rpg_main/art/models/<name>/<name>.gltf"}`.
   Only the `.gltf` goes into the game. In Godot, check the texture
   imports with nearest filtering (crisp pixels, not blurred); if it is blurred, set the
   material's texture filter to nearest.

## Rules

- Paths in this skill are relative to `workflow/art/`. Blockbench resolves file paths from its own
  folder, so every path passed to a Blockbench tool (`load_reference`, `export_model`, saving the
  project) must be absolute, e.g. `C:/Users/bersa/Downloads/tactics_rpg_main/workflow/art/concepts/<name>/views/front.png`.

- Never use the Adventure Begins images as a reference or palette source (licence, see
  `style_direction.md`).
- Never add a colour outside `house_palette.json`. If a design needs one, propose the new ramp
  to the owner first and add it to the file once approved.
