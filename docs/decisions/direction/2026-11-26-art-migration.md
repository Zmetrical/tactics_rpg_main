# Art migration — decisions

The owner wants the whole game's 3D art (terrain, scenery and units) in one look: blocky, low-poly tactics dioramas built
from tile-sized blocks, in the Blockbench style (simple cubes with pixel art painted on each face), made in Blockbench.
The Synty scenery and the battle sprites are both to be replaced. Owner answers, 2026-11-26. Plan:
`docs/direction/art_migration.md`.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Direction | Low-poly blocky tile dioramas (land as stepped tile columns, slopes and stairs; chunky props), the genre's classic isometric tactics approach, in the game's own art | Synty scenes feel out of place; the owner wants one coherent tactics look | the one-scene test fails |
| Model style | The Blockbench style: cubes (some rotated for poses and bevels) with designed pixel art per face: plank grain, framed panels, fur clumps, stripes, rivets, a lit row along top edges, a darker row along bottoms | Owner: "distinct 3D modelling and 2D sprite texturing" | — |
| Units | **Units stay 2D sprites; bosses are 3D Blockbench models** (changed the same day from "3D figures replace the battle sprites"). A note for now: nothing in the game or the preview is removed, and the model preview shows both | Owner: "for units its gonna be sprites and for bosses its gonna be 3d block bench" | — |
| Texel density | **16 texels per tile** (1 per Blockbench unit at 16 units a tile), the Adventure Begins pack's 16x16 tiles. First set to 32, changed the same day by the owner | Matches the pack the visuals take their direction from. At the exploration camera a tile covers about 37 of the watercolor pass's low-res pixels, so each texel is about two of them | the one-scene test shows the faces too plain |
| Terrain textures | Painted colours with the Adventure Begins pattern: every surface keeps the colour ground paint gives it (the region's grass, road and patch tones; earth or stone sides) and takes only the light and dark of the pack tiles `scripts/battle/terrain_tiles.gd` `TILES` maps to it (grass tops from height 0, roads from height 2's sand, each block's side tiles), at normal strength (`detail_strength` 1). Shaders: `ground_tufts.gdshader` `detail_on`, `terrain_block.gdshader` `detail_only`; tried with the model preview's "Pack tiles" switch on `room/village_basin/junction_2`. Turned down the same day: a drawn 16-texel sheet (`art/kit/terrain/village_basin.png`, "not quite"), the pack's tiles in their own colours, and double strength | Owner: "keep the colour of the first and for the texture use the sprite"; normal strength | the watercolor pass hides too much of the pattern (it changed 9% of the frame), or roads need tiles of their own |
| Visual direction | The Adventure Begins pack (`art/tilesets/adventure_begins/`, Zaebucca) inspires the textures and pixel work: a direction, not a rule. Its licence forbids AI use, so its images are never opened or analysed by an AI tool; the direction is carried by the owner and the written notes in `workflow/art/style_direction.md` | Owner | — |
| Light | Painted into the textures (lit top rows, dark bottom and crevice rows, as the style does), on every piece | Owner: yes to baked light | — |
| Terrain and props in game | Lit by the scene's sun like the world today: its shading, its shadows, and the watercolor pass's full wash | Owner: "for environment and props the sun should be good" | — |
| Units in game | Their own treatment, for readability: lit by the unit light plus the sun with wrapped diffuse at x0.75, no sun shadow (the unit blob, scaled for a figure), and the pass's figurine branch (its pixel size and steps on the unit's own colours). As built in the model preview (`scripts/tools/model_preview.gd`, decisions `docs/decisions/2026-11-26-model-preview-motion.md`) | Owner: "I only care about units for readability" | units stop reading against the new terrain |
| Watercolor pass | Kept | Owner | the test shows it eats the pixel art |
| Palette | `workflow/art/house_palette.json` kept; ramps added as needed, each with the owner's OK | Owner | — |
| Prop and terrain colours | Chosen for the watercolor pass, not from the house palette: hue on the family key the pass should pick, three or four tones a step apart and below paper, marks 4 to 8 texels big (`workflow/art/style_direction.md`) | Owner: "Recolour for wash", after the round tree in house colours went to paper, specks and roof orange. The other option, props kept in their own colours like units, was turned down | props lose too much of their pixel art |
| References | Other games' and creators' pictures are direction only: never traced, copied map for map, or fed to the Blockbench tools (`load_reference`, `make_palette`, `find_references`) | Their licence, as with the Adventure Begins pack | — |

## Reverses
- This record's own first answer on units (all 3D figures): see the Units row.
- `workflow/art/style_direction.md` (2026-11-25): **16 texels per unit** becomes 32 per tile (2 per unit), and **no
  painted light direction** becomes painted light. The 2026-11-25 "modern Blockbench look" that was reverted had soft
  gradients and rounded forms; this one is crisp pixels on boxy forms.
- `docs/exploration/set_dressing_rules.md` section 2, "only the owner's Synty models", once the new kit is in.

## Open / deferred
- The Adventure Begins terrain tiles: **assumed** replaced by the new terrain kit, since the land is now part of the look.
- No style test now (owner): the Blockbench style is noted for the migration and tried in the one-scene test.

## Finish tried in the model preview (2026-11-26)
Owner, after the preview's shader switches and size sliders: **dither on** (all the finish's parts, with "Pack tiles"; first "no dither", changed the same day), and outlines by kind in screen pixels (at
1920x1080): **terrain tiles 5 and props 3 in white, units 3 in the backdrop brown**, on a **brown backdrop** (#453b2f, the old tile ink). Replaces the same day's "terrain only" and brown tile lines. Set as the model preview's default, opening on `path/village_basin/end_none_1`; the preview opens at the closest zoom, and units grow from there as the camera zooms out (one slider: the size at the farthest zoom, default 1.25x, lowered from 1.5x on 2026-11-27); the game is unchanged until the owner says to apply it.

## Picked tiles and auto-tiling (2026-11-26, model preview)
Owner: use a grass block from the Adventure Begins pack, with proper auto-tiling. `ground_tufts.gdshader` `auto_on` builds each
tile from four 8 px quarters, so 13 tiles (middle, 4 edges, 4 outer corners, 4 inner corners, plus optional flower middles) cover
every shape; an edge is any neighbour that is not grass at the same height. The owner picks the tiles by clicking them in
the preview's "Tools" container, "Tile picker" tab (owner; it replaced a scene of its own, the same day; the licence: no AI tool
looks at the sheet), which writes `scripts/tools/tile_picks.cfg`. Surfaces (all of them): grass, dry ground, stone ground and road
(auto-tiled), earth and stone cliff sides (a dragged rect). Water is not pickable yet.
Colour: the painted colour with the tiles' light and dark by default; The tiles' own colours were an option for a short while; removed (owner: "always off").
