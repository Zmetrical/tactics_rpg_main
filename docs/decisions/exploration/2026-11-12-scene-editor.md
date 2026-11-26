# Scene editor: decisions

The owner's answers, 2026-11-12. Goal: the tools the scene builder (`tools/make_scenes.py`) uses, by hand, so a scene can be shaped and dressed by eye.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Where | Edit mode inside `scenes/run/explore_scene_preview.tscn` (runtime, F6) | Edits show the exact explore light, ground paint and camera | the editor needs Godot's own undo or gizmos |
| Tools | Prop paint, height / landform, road and markers, story stamps | Owner picked all four: the same tools `make_scenes.py` uses | |
| Prop paint | One prop or a family (random variant), click to place or brush-scatter by radius and density; erase, turn, move | Mirrors `place_fam`, `cover`, `wood` in the builder | |
| Placement | Blocking props snap to cells and 90-degree turns; non-blocking decor (grass, flowers, pebbles) may sit off-cell at any angle | Footprints stay exact for walking; decor looks handmade | decor off-cell causes visual overlap with blockers |
| Save | Overwrite the scene's `.tscn` and set `metadata/hand_edited = true`; undo while editing | `make_scenes.py` already never overwrites a hand-edited scene | |
| Rule checks | Warn in the panel, never block saving | The validator stays the gate; the editor only informs | |
| Stamps | Both: `make_scenes.py` exports every `st_` / `rm_` / `cs_` story to a data file the editor reads, and the owner can save a selection of props as a stamp | No hand port of the Python layouts; new stamps by eye | |
| New scenes | Edit existing, and also make a blank new scene from size, region and kind | Owner's choice | |

## Open / deferred
- Water: no surface exists for exploration scenes yet (2026-11-02 record), so the height tool paints 0-3, wall and hole only.
- Ground tones stay procedural from the scene seed; the editor paints road cells only.
- A blank new scene starts with exits on the middle of each side, five player starts and six enemy starts (MapLoader refuses a scene without them); the owner moves them. **assumed**
- Own stamps are saved under `data/explore/stamps/own/`; the builder's stories under `data/explore/stamps/stories.json` (`ONLY=stamps`). **assumed**
- Blocking props may not cover a marker cell: MapLoader refuses a start inside a prop. **assumed**
- Every stroke redraws the whole scene from a working copy (user://scene_editor/), so the look is exact but each stroke costs a redraw. Revisit if strokes feel slow.
