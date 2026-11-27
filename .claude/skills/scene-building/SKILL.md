---
name: scene-building
description: Use when making, remaking, polishing or reviewing an exploration scene or room (showcase maps, tools/scenes, map kit models). Stages with owner approval gates, the brief, what makes a scene work, engine limits, build and check commands.
---

# Building a scene

This is context, not a template. Invent: new ideas, landforms and structures are wanted. Existing scenes show how the
tools are used, not what the next scene should look like.

The owner decides design. You propose, they approve, you build. Expect rounds.

## Stages

| Stage | What you make | Gate |
|---|---|---|
| 1 Brief | The lines below, in plain words. No files | Owner approves |
| 2 Blockout | Heights, routes, plain masses. No dressing | Owner approves four-side pictures |
| 3 Detail | Models, structures, story props | Check passes |
| 4 Polish | Ground, planting, water, light | Check passes |
| 5 Verify | The check, the pictures, the questions below | Owner reviews |

## The brief

- **Focal point**
- **Landscape**
- **Ends:** what each end or side of the map holds
- **Routes**
- **Exits:** a room needs `N1` (north) and `S1` (south)
- **Story**

A line you cannot fill is a question for the owner.

## What makes a scene work

Aims to judge by, not a checklist of things to place.

- **Spectacle:** one big idea that shapes the whole map, with secondary parts worthy of it.
- **Logic:** everything has a reason to be where it is and to be shaped as it is.
- **Readable:** each thing reads as what it is, at a glance, from the game's camera.
- **Usable:** what looks standable or climbable is, with room to fight.
- **Whole:** it holds up from every turn of the camera.
- **Distinct:** a new scene, or a variation, is a new composition and not an old one redressed.
- **Yours to propose, theirs to decide:** change only what was asked, and ask when a request could mean two things.

Fixed art direction: medieval only, no statues or vases; units are 2D sprites, only bosses 3D.

## Engine limits

| | |
|---|---|
| Room size | 23 x 21; villages 26 x 26 |
| Heights | terrain 0-10; raised floors (decks) up to 14; jump 1 (Fighter 2) |
| Floors per tile | two (ground and one deck); ground under a deck needs 3 levels of headroom |
| Models | 16 texels a tile, 8 a height level; walked tiles of a deck are at `x + 1000` |
| Unit | sprite up to 22 px: keep 28 texels or more of clearance under anything |
| Exits | connected on the **ground** (decks do not count), jump 1 |
| Blocking | a model blocks nothing by itself: `solid()` what must not be walked through |

## Building

Generated rooms: `tools/scenes/generate.py`. Hand-made scenes: `tools/scenes/showcase.py`. Models:
`workflow/art/sources/props/map_kit.js` (shapes) and `kit_builder.js` (materials).

What the owner has corrected before, and why: `docs/exploration/set_dressing_rules.md` section 16. Read it as context
to sharpen your judgement, not as rules or examples to copy.

```powershell
python tools/scenes/generate.py                 # writes scenes/explore/showcase/*.tscn; skips hand-edited files
python tools/scenes/palette.py                  # after adding or re-modelling a kit piece (editor palette)
python tools/scenes/check.py <scene>            # checks, and four pictures
python tools/scenes/check.py <scene> --vs <sibling>
```

Godot: set `GODOT` to the console executable if it is not on PATH.

Placing a model (the `Kit` class in `generate.py`): pick by where the model's zero is, or it floats or sinks.

| Call | The model's zero |
|---|---|
| `kit.stand(name, cell)` | the ground of its own tile; blocks the tile |
| `kit.hang(name, cell)` | the ground of level 1, whatever it stands over |
| `kit.at(name, cell, level)` | the walking surface of a deck |
| `kit.step(name, cell, level)` | a climbing block that makes the tile `level` |

A ladder: `s.ladders.append(((x, z), (x2 + 1000, z2)))`, take the ground cell, hang the ladder model.

Exporting a model, in Blockbench (MCP `execute_script`), after deleting the old `art/kit/props/map/<name>_0.png`,
`<name>_0.png.import` and `<name>.gltf.import`:

```js
const dir = '<project>/workflow/art/sources/props/';
const read = f => new Promise((ok, no) => { Blockbench.read([dir + f], { readtype: 'text', errorbox: false }, files => ok(files[0].content)); setTimeout(() => no(new Error('read timeout ' + f)), 5000); });
return (async () => {
	const build = new Function(await read('kit_builder.js'))();
	const kit = new Function(await read('map_kit.js'))();
	return kit(build, { only: ['c_name'] });
})();
```

Kit textures are imported uncompressed (`lossless_kit()`): import, generate, import. Pale tops on big flat surfaces
wash out to paper in the light.

## Verify

1. Run the check. Fix every `FAIL`; answer every `LOOK`: fixed, or why it is meant.
2. Look at all four pictures against "What makes a scene work", and against the brief. Say what is weak.
3. Does anything float, sit buried, clip or flicker? Do units fit under, and stay visible?
4. A second reader who did not build it helps, if the owner allows one.
5. Run `explore_test`, `floors_test`, `floors_fight_test`, `scene_editor_test`
   (`godot --headless -s res://scripts/tests/<name>.gd`).
6. Report with the pictures. Walking it (Explore test, `T`) is not done until someone has done it.

## Safety

- Never delete `run_save.dat`. Run anything that may save with `APPDATA` set to another folder (the check does).
- Never open, analyse or upload the Adventure Begins pack's images: its licence forbids feeding them to AI tools.
- Other sessions may share the folder: commit only your own files, and only when asked.
- A scene saved in the editor is `hand_edited`: the generator leaves it alone from then on.
