# Scenes zip

A small copy of a Godot 4.7 tactics RPG, for building its **exploration scenes**: the hand-sized 3D dioramas the party walks
through. Made by `python tools/make_zip.py --scenes` (the owner: see "Make it" at the end). The full project is far bigger; this
zip holds only what scene work reads, about 5% of it. `_ZIP/FILES.txt` names every other text file in the project: if you need
one, ask for it by path instead of guessing what it says.

## Read in this order

1. `docs/exploration/set_dressing_rules.md`: what a scene must look like, and which models may be used. The owner's rules; they
   win over your own taste.
2. `tools/make_scenes.py`, its opening comment: the scene format, the compass, exit slots, and the checks every scene must pass.
3. One sample scene of each kind under `scenes/explore/` (a room, a path square, a scenery prop `syn_*`, an interactable prop).
   Castle scenes use the same format; ask for one if you work on them.
4. How scenes are used in play is in `docs/exploration/exploration_mode.md` (not in this zip: ask for it when you need it).

## Hard rules

- **Only the owner's Synty models**, listed in `tools/synty_manifest.txt`. No new models, no placeholders, nothing else.
  Medieval only; no statues or vases (`set_dressing_rules.md` 2).
- **Story and landform first**: every scene is a handcrafted diorama with something that happened there
  (`set_dressing_rules.md` 4 to 6), not props spread evenly.
- **Generated scenes are output.** Change most scenes by changing `tools/make_scenes.py` (its `REGIONS`, layouts and stories),
  and say in your notes to run it. Do not hand-write a generated `.tscn` unless asked.
- **A scene made or changed by hand** gets `metadata/hand_edited = true` on its root node, so the generator never overwrites it.
  Follow `set_dressing_rules.md` 15.
- Model sizes are in `tools/synty_bounds.json`; place by them so nothing floats, sinks or overlaps.
- Region keys used at runtime live in `data/run/explore_regions.gd`; keep them in step with `REGIONS` in `make_scenes.py`.

## How the game reads a scene

- `scripts/battle/map_loader.gd` turns a scene into a grid (heights, walls, props, starts). It refuses a scene with no player or
  enemy starts, or a start inside a blocking prop.
- `scripts/explore/location_loader.gd` loads a location, rotates path squares into place and opens or closes exits.
- `scripts/explore/location_dress.gd`, `ground_paint.gd`: dressing and ground colour added at runtime from the scene's seed.
- `scripts/tools/explore_scene_preview.gd` (scene browser) and `scripts/tools/scene_editor/` (in-game editor): how the owner looks
  at and edits scenes. Both draw through the game's 3D stage (`scripts/battle/stage_3d.gd`), which is not in this zip.

## Make it (owner)

```bash
python tools/make_zip.py --scenes
```

Output: `zip/tactics_rpg_scenes_<branch>_<commit>.zip`. `--scenes --list` prints what goes in without writing. The file list is
`SCENE_FILES` in `tools/make_zip.py`; when scene work starts to read a new file, add it there and here. A patch the AI sends back
deploys like any other: `python tools/apply_patch.py --dry-run`, then `python tools/apply_patch.py` (docs/make_zip.md).
