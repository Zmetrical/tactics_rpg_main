# Art migration plan

Every 3D piece of the game (terrain, scenery, bosses) moves to one look: blocky low-poly tile dioramas, modelled and
textured in Blockbench, 16 texels per tile, light painted in, the house palette, under the watercolor pass. Terrain and
props take the scene's sun and the full wash like the world today; units get their own readable treatment. Decisions:
`docs/decisions/direction/2026-11-26-art-migration.md`. Status: phase 2 in progress (2026-11-26). Every prop in the prop preview (327, 144 families, castle and church pieces
included) now has a Blockbench kit model: 13 hand-built families plus `art/kit/props/auto/`, one per Synty model, built
by `workflow/art/sources/props/kit_builder.js` from measured sizes. Swapped by `scripts/explore/kit_props.gd` in the preview
tools only; the game still draws Synty. One unit tried (`art/models/fox_kit/`). Left: the owner's read, then phase 3.

## What moves

| Area | Today | Becomes |
|---|---|---|
| Terrain | Adventure Begins tiles (`scripts/battle/terrain_tiles.gd`) | A terrain kit per biome: painted tops, cliff and step faces, slopes, stairs, water edges, the dark base under the map |
| Scenery | 135 prop families in `tools/synty_manifest.txt`, 328 imported Synty models in `art/explore/synty/` | The same families made in Blockbench, each keeping its name, block type (box, solid, semi, decor), height and clearance |
| Scenes | 279 scenes in `scenes/explore/`, built by `tools/make_scenes.py` from those families | Rebuilt by the same tool once the families are swapped; no scene is redone by hand |
| Units | Battle sprites | Stay sprites. Only bosses become 3D Blockbench figures, moving as figurines (`scripts/tools/model_preview.gd`). Owner, 2026-11-26; the phases below that make unit models now mean boss models |
| Rules | `workflow/art/style_direction.md`, `docs/exploration/set_dressing_rules.md`, its validator `scripts/tests/explore_test.gd` | Rewritten for the new look and source |

Scenes ask for families, not files. That is the lever: swap a family and every scene using it follows.

## Phases

Each phase ends at a check with the owner; the next one starts only after it passes.

1. **Write the look down.** Rewrite `style_direction.md` for 16 texels per tile, painted light and the Blockbench face
   patterns (planks, panels, fur, stripes, rivets, lit top row, dark bottom row). Check: the owner reads it.
2. **One-scene test.** Pick one scene. Make its terrain kit, the 10 to 15 families it uses and one unit, and see it at the
   game's camera beside the current look, through the watercolor pass: terrain and props lit and washed like the world,
   the unit in its own readable treatment (as in the model preview). Check: the owner likes the scene and the unit reads.
3. **Pipeline.** Blockbench to glTF to the game, with an import step like `tools/import_synty.py` that carries each
   family's footprint and block type; the stage's `add_unit` takes a 3D figure (its mask copy and blob shadow, as in the
   model preview); both kits switchable by family so nothing breaks mid-way; the validator taught the new source.
   Check: the test scene builds from the new kit with `make_scenes.py`.
4. **Kit production, biome by biome.** Room themes (deep forest, village basin, cliff terraces, lavender grove, river
   valley, ruined hill), then road squares, then the castle. Inside a biome, the most-placed families first (the castle
   wall and towers alone are about 200 placements). Units alongside, class by class. Check per biome: the owner walks it.
5. **Retire the old art.** Remove the Synty imports and their pick list, the old tiles and sprites, and the rules that
   name them.

## Unknowns
- How long a family, a terrain kit and a unit take to make and approve. Phase 2 measures it; no estimate before then.
- Whether the watercolor pass and 16-texel pixel art agree at every zoom (the lawn view is closer than exploration).
