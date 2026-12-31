# Style direction

Every 3D piece of the game, terrain, props and units alike, is a **blocky low-poly tactics diorama** made in Blockbench:
simple cubes with designed pixel art painted on each face. The land is built from tile columns, the props are chunky
solids standing on it, and the units are small 3D figures. This replaces the 2026-11-25 direction (no painted light, the
Adventure Begins pack as the model to match). Decisions: `docs/decisions/direction/2026-11-26-art-migration.md`; the
migration plan: `docs/direction/art_migration.md`.

Rule of thumb: **simple boxes, rich faces.** The shape stays a few readable blocks; the detail lives in the pixel art.

## Visual direction: the Adventure Begins pack

The pixel work and textures take their inspiration from the Adventure Begins pack (`art/tilesets/adventure_begins/`, by
Zaebucca), the 16x16 tileset the battle already uses. **A direction, not a rule:** new art may use colours, materials and
shapes the pack does not have. What it points toward (examples, not the full list):

- **Chunky and rounded.** Trees as clusters of round leaf clumps; rocks and cliffs as stacked rounded bands; roofs thick
  and soft at the eaves.
- **Clustered marks, not noise.** Cobbles, leaf clumps, brick courses and planks drawn as small clean shapes; almost no
  dithering, no per-pixel speckle.
- **A pale highlight along the top edge of a form:** a cliff lip, a roof ridge, the top of a leaf clump.
- **Hue-shifted ramps:** lights warm toward yellow, shadows cool toward blue or purple.
- **Warm and sunny:** high value, fairly saturated, a light yellow cast. Grass yellow-green to teal-green; stone cream and
  tan to lavender-grey; dirt pale yellow to warm brown; wood orange-tan to red-brown; water bright turquoise with foam.

**Licence.** The pack's licence forbids using its assets in an AI project. Its images are never opened, analysed or fed
to an AI tool: no `load_reference`, `make_palette` or `find_references`, no generator, no img2img, no training. The
direction reaches AI-made art only through the owner and the notes above. The game must credit Zaebucca.

## Other references

Pictures of other games and of other creators' Blockbench work show the direction too. They are never traced, copied
piece for piece, or fed to a tool, as above. Every piece is the game's own.

## Scale and grid

| Measure | Value |
|---|---|
| One tile | 16 Blockbench units = 1 Godot unit |
| Texel density | **1 texel per unit = 16 texels per tile**, the Adventure Begins pack's 16x16 tiles, on every face of every piece. Never finer, never coarser: a piece with other-sized pixels looks pasted on |
| Height step | Half a tile, 8 units (`Stage3D.STEP` = 0.5). Terrain heights H0 to H3; walls are two steps |
| Face sizes | Whole texels: every cube edge a whole number of units. Positions may sit on the half unit |
| A unit | About 1.5 tiles tall, 24 units, built on `sources/_templates/creature_body.bbmodel` (20 units to the head's top, ears or horns on `head_top`) |

Full list.

## Shapes

- **Blocks first.** A few large readable masses, then smaller blocks for detail. No thin spindly parts that vanish at the
  game's camera, about 37 low-res pixels to a tile at exploration zoom.
- **Rotated cubes are allowed** for poses, bevels and leaning parts, in Blockbench's 22.5 degree steps. Most cubes stay
  upright.
- **Chibi proportions** for units: a big head, about 40 percent of the height, and big hands and feet.
- **Terrain is tile columns.** Every tile is a column to its height, with half-step heights, slopes and stairs as the
  only in-between shapes. Cliffs are the sides of those columns, not sculpted rock.
- **Props are as wide as the tiles they block:** one tile, two, a building's footprint. A family keeps its footprint,
  block type and height from `tools/synty_manifest.txt` when it is remade.

## Game scale for props and buildings

Chosen by the owner on 2026-12-31, against a sample in `tools/scenes/scale_sample.py`. Real-world proportions made
props look small and their parts thin, like models scaled into the game. Props and buildings are **designed at game
scale**, never scaled up from a smaller model.

| Measure | Value |
|---|---|
| Props (stall, well, cart, crate stack) | About **three units tall**, 55 to 65 texels at the tallest part; a market stall is three tiles by two |
| Fences and rails | One tile long, so runs join; about 30 texels tall; a capped post and two rails, the gap left open |
| A cottage | About **two units to the eaves**, five tiles by four, two storeys, roof to about 100 texels |
| Sticks: posts, rails, slats, handles, spokes, lines | **At least 5 texels both ways** (owner: thinner reads as "the thinnest") |
| Boards, panels, trim | At least 3 texels thick |
| Goods on a prop | 5 to 10 texels each |
| Doors | About 28 texels, taller than a unit |
| Interior furniture (shelves, hearth, bed) | Tall pieces about **two units**, 45 to 50 texels; tables and counters about one unit; the same part sizes |

Examples, not a full list: other props follow the same part sizes.

- **Parts keep a fixed size; a bigger object gets more parts, not fatter ones.** Multiplying a model's sizes reads as
  scaled: posts and goods swell together. The minimums are enforced in code: `thicken` in the game-scale block of
  `map_kit.js` grows any thinner part about its own middle, so gaps stay open.
- **One big mass, a few medium parts, then accents.** The counter and awning are a stall; the shelves, baskets and
  valance are its accents.
- **Dress the tops.** The camera looks down: goods on counters, load in carts, water and a bucket in the well, lids on
  crates.
- **Tall parts at the back**, so the prop does not hide the play space behind it.
- **Rounds are stepped**: three straight boxes as a pixel circle (wells, casks, wheels). Two squares crossed at 45
  degrees read as a star and turn the texels diagonal.
- **Every side holds up**: windows on all four walls of a house, since the camera turns.
- **Round ends face the camera** on anything lying down (casks, logs, wheels); the cut faces read pale so the shape
  shows, a barrel seen from the side reads as a fence.

The game-scale set is every `c_gs_*` piece in `map_kit.js`, 50 in all; `tools/scenes/gs_batch.py <batch>` lays out each
batch for review (1 village and yard, 2 camp and war, 3 and 3b work and odd, 4 interiors). They replace the older
`c_*` props when a scene is reworked; the older ones stay until then.

## Texture: pixel art on every face

Each face is drawn, not filled. Detail is made of small clean shapes, not noise.

Patterns the style uses (examples, not the full list):

| Material | Drawn as |
|---|---|
| Wood | Planks 2 to 4 texels wide with grain lines and a darker seam between planks; end grain as rings on cut faces |
| Panels and frames | A border one or two texels wide in a darker step, an inset field inside, rivets or nails at the corners |
| Stone and brick | Courses of blocks offset row to row, mortar lines a step darker, a few chipped corners |
| Fur, hair, grass | Clumps and tufts of 2 to 4 texels in two or three steps, never single scattered pixels |
| Cloth | Folds as long soft stripes of one step, a hem or trim along edges |
| Metal | Flat plates with a one-texel light edge, rivets, a darker rim |

Rules for every face:

- **Painted light, from above.** Upward faces are a step lighter, sides at the base, undersides a step darker. Crevices
  (under a brim, between plates, where a block meets another) get a darker band. The lit top edge of a form (a roof
  ridge, a cliff lip, a plank's top) gets a one-texel highlight row; the bottom edge of a face a one-texel darker row.
- **No light from a side.** The camera turns in quarter turns, so a lit left side would face the wrong way three times
  out of four. Paint only what stays true from every angle: up is light, down is dark.
- **No painted silhouette outline.** The game's ink pass draws the outlines. Lines inside a face (plank seams, panel
  borders) are a darker step of the same ramp, never black.
- **Clusters, almost no dithering.** Shapes of two or more texels; no per-pixel random speckle.
- **Faces that tile** (terrain tops and sides, walls) tile seamlessly at 16 texels per tile, with a few variants so a
  field of them does not repeat visibly. Check a face as a 3x3 before shading it heavily.
- **No pillow shading, banding or staircase lines.** A ramp starts at the midtone, then one shadow and one highlight,
  then more steps only if the form needs them.

## Building the Blockbench look

How the style gets its look, from Blockbench's own style guide
(`https://www.blockbench.net/wiki/guides/minecraft-style-guide`) and the owner's reference pictures (2026-11-26).
Examples, not the full list.

- **The model gives the shape, the texture gives the detail.** Few elements; a round thing (a barrel, a log, a pumpkin)
  is one element, not a ring of slats.
- **No mixels.** No element thinner than one unit, no other texel size on a face, inflate only a little.
- **Rotations when they earn it.** A leaning post, a fallen beam, a tilted roof. Never a staircase of cubes for a
  slope or a curve: rotate one element instead.
- **Planes with cut-out pixels for what is thin and ragged.** One flat card with transparent pixels beats many small
  cubes. Grass is crossed blade cards in two or three greens with a dry tan; a pine's tiers are skirts of cards with a
  ragged pixel bottom edge and a lighter band along it; leaves are cards around a trunk. Cut-outs are hard (on or off),
  never soft alpha.
- **A ragged grass disc at the foot** of a tree, a rock or a post ties it to the ground.
- **Bark, stone and planks as drawn plates:** bark in long vertical plates with darker seams, a few knots; a trunk's
  top and roots a step lighter and darker.
- **Saturated, restricted, hue-shifted.** Three to five steps per material, lights warm, shadows cool, enough contrast
  that the form reads.

Check with care: cut-out cards are what the old pick list banned for Synty trees ("they break into dithered specks at
the game's camera", `tools/synty_manifest.txt`). Keep cards' cut-out shapes chunky (clusters of 2 texels or more), and
check every card-built piece in the game through the watercolor pass before making more.

## Colour for terrain and props: chosen for the watercolor pass

Terrain and props go through the pass's full wash (`shaders/gbc_watercolor.gdshader`), which keeps nothing of a texture's
own colour: it picks a material family by the pixel's **hue** (red / green, blue / green), a step by its **brightness**
over the family's base, then paints the family's own colour. So a prop's colours are picked by those rules, not from
`house_palette.json` (owner, 2026-11-26, after the round tree test: house greens went to paper and specks, house browns to
roof orange).

- **Hue on a family's key**, so the pass picks the family meant and does not drift toward the pixel's own hue. Keys
  (`HUE_KEYS`): grass (0.70, 0.35), foliage (0.95, 0.62), path (1.12, 0.60), stone (1.02, 0.92), roof (1.55, 0.60),
  wood (1.25, 0.80), water (0.50, 1.12), cloth (1.20, 1.50). Full list.
- **Three or four tones** per material, a step apart (shade, base, light), never near paper: nothing brighter than about
  luma 0.6 in the texture.
- **Big shapes.** Marks the pass must keep are 4 to 8 texels; 1- and 2-texel detail turns to specks under its dither.
- Tones that work, measured on the round tree (examples, not the full list): leaves `#808754` light, `#676c43` base,
  `#494d30` shade, `#31331f` deep (foliage key); bark `#977a61`, `#735c49`, `#504033`, `#3a2e25` (wood key); grass
  `#95d64a`, `#76a83b`, `#557a2a` (grass key). Painted by `sources/props/tree_round.bbmodel`'s paint script.

## Colour

For units (they keep their own colours through the pass's figurine branch):

- Use only the colours in `house_palette.json` (next to this file): 5-step ramps, highlight to deep. A design that needs
  a colour outside it proposes a new ramp to the owner first, and the ramp is added once approved.
- Ramps shift hue: lights warm (toward yellow), shadows cool (toward blue or purple), not only darker.
- The mood is warm and sunny: high value, fairly saturated.
- Enemies and magic may use strong accents (red, magenta, purple) against the warm land.
- The game's watercolor pass turns anything brighter than luma 0.88 into paper on terrain and props
  (`shaders/gbc_watercolor.gdshader`, `paper_luma`). Keep their highlights below it unless paper is wanted.

## In the game

| Piece | Lit by | Shadow | Watercolor pass |
|---|---|---|---|
| Terrain and props | The scene's sun and ambient light, like the world today | Cast and received, the sun's | The full wash: the scene's ramps, steps and paper |
| Units | The unit light plus the sun, wrapped diffuse, colour x0.75, for readability | None cast; the unit blob on its tile | The figurine branch: the wash's pixel size and steps on the unit's own colours |

Full list. The unit treatment is the model preview's (`scripts/tools/model_preview.gd`).

## Files

- Source: `sources/<name>/<name>.bbmodel` (this workspace). Sheets and notes: `concepts/<name>/`.
- Game file: `art/models/<name>/<name>.gltf`, feet at y = 0, facing -Z, nearest filtering.
- Units start from `sources/_templates/creature_body.bbmodel`: its bones and empty attach groups (`head_top`, `face`,
  `back`, `tail`, `hand_right`, `hand_left`, `waist`) are what the game will move.

## Checklist for a new piece

1. 16 texels per tile (1 per unit) on every face; face edges in whole texels.
2. Silhouette reads at the game's camera; no part thinner than a texel or two can carry.
3. Every face drawn with the style's patterns; no noise.
4. Light painted from above only: top light, sides base, bottom and crevices dark, lit top-edge row, dark bottom-edge row.
5. No painted outline; inner lines a darker step of the same ramp.
6. Every colour from `house_palette.json`; terrain and prop highlights below the paper cut-off.
7. Terrain: tile columns, half-step heights, tiling faces. Props: the family's footprint, block type and height. Units:
   built on the body template, about 24 units tall.
