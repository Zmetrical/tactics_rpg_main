# Light AI zip

How to pack this project into a small zip for an AI to read, and why each file type or folder is left out.

## Make it

```bash
python tools/make_ai_zip.py
```

Output: `ai_zip/tactics_rpg_ai_<branch>_<commit>.zip` (the `ai_zip/` folder is git-ignored and `.gdignore`'d).
Preview the file list without writing anything: `python tools/make_ai_zip.py --list`.

The script starts from git's file list: tracked files, plus new files that `.gitignore` does not ignore. Anything git ignores never goes in.

## Goal

An AI reads text. It cannot use models, textures or sound, and every byte of generated or boilerplate text costs tokens without adding facts. The zip keeps every file that holds a decision (code, data, scenes made by hand, docs) and leaves out the rest.

Nothing is dropped silently. The zip holds `_AI_ZIP/EXCLUDED.txt`, which lists every left-out path, grouped by reason, with counts and sizes. So the AI still knows which assets and scenes exist, and can ask for one.

## Snapshot (2026-11-06, branch `itemization`, commit `e24bb50`)

| | Files | Size |
|---|---|---|
| Whole folder on disk | | ~880 MB |
| Tracked by git | ~2,700 | ~200 MB |
| Kept in the zip | ~750 | ~4.7 MB text, about 1.2M tokens |

Most of what is left is real code: `scripts/` is about 2.6 MB of it. Cutting more would cut context.

## What is left out, and why

### Tool and cache folders

| Path | Why |
|---|---|
| `.git/` | History. Paste `git log` output instead if the AI needs it. |
| `.godot/` | Godot's editor and import cache (git-ignored). Rebuilt on open. |
| `.claude/` | Claude Code settings and worktrees: full copies of the project, 25 MB. Dropped by the script. |
| `.superpowers/` | Subagent work folders: review diffs, logs, test save copies. Dropped by the script. |
| `ai_zip/` | The script's own output. |
| `*.tmp`, `run_save.dat`, logs | Scratch and the owner's save. `run_save.dat` lives in the user folder, not here; never share it. |

### Binary assets (listed in `EXCLUDED.txt`)

`.fbx .glb .gltf .obj .blend .png .jpg .webp .tga .bmp .svg .ico .exr .hdr .wav .ogg .mp3 .ttf .otf .fnt .ctex .asset .res .scn .dat .zip`

About 190 MB: Synty models, textures, music and sound. An AI cannot read them. The `.tscn` and `.tres` files that use them keep their paths, so references still make sense.

### Godot sidecar files

| Type | Why |
|---|---|
| `*.import` | Import settings for each asset, about 430 files of near-identical boilerplate. Include one by hand if an import setting is the question. |
| `*.uid` | One-line uid stubs, about 400 files. Every `.tscn` already gives both the uid and the path. |

### Generated scenes: one sample per kind

`tools/make_scenes.py` writes about 600 scenes under `scenes/explore/` (13 MB, about 3M tokens). They are output, not decisions: the generator, its inputs (`data/world/`, `tools/synty_manifest.txt`) and `data/run/explore_regions.gd` hold the rules.

The zip keeps the first scene of each kind, so the AI sees the format:

- `scenes/explore/room/...`
- `scenes/explore/path/...`
- `scenes/explore/castle/...`
- `scenes/explore/props/syn_*` (scenery wrappers)

Kept in full: every hand-edited scene (root has `metadata/hand_edited = true`, which the generator never overwrites) and every interactable prop (`scenes/explore/props/` without the `syn_` prefix). Scenes outside `scenes/explore/` are all kept.

### Generated lookups

| File | Why |
|---|---|
| `tools/synty_resolved.json` | 166 KB model path table, made by `tools/import_synty.py`. |
| `tools/synty_bounds.json` | Model sizes, made by `scripts/tools/synty_measure.gd`. |

`tools/synty_manifest.txt` is kept: it lists the owner's model set in a readable form.

### Folders

| Folder | Why |
|---|---|
| `addons/` | Third-party plugin TileMapLayer3D, 1.5 MB of someone else's code. `plugin.cfg` is kept so the AI knows it is installed. |
| `records/` | Draft VFX images and an HTML contact sheet. `.gdignore`'d, not game content. |
| `docs/archive/` images | Old reference pictures. The archived `.md` files are kept: they record superseded designs, which stops an AI re-proposing them. |

## What is always kept

- `README.md`, `CLAUDE.md`, `CREDITS.md`, `project.godot`, `export_presets.cfg`
- All `.gd`, `.gdshader`, `.tres`, `.py`, `.cfg`, `.md`, `.txt`, `.json` (except the two lookups above)
- All tests in `scripts/tests/`: they state how the game must behave.
- All of `docs/`, including `docs/decisions/` and `docs/direction/` (rejected ideas live there)

## Tell the AI

Paste this with the zip:

> This is a light copy of a Godot 4.7 project. Read `README.md` first, then `CLAUDE.md`. Binary assets, Godot `.import`/`.uid` sidecars, a third-party addon and most generated exploration scenes are left out. `_AI_ZIP/EXCLUDED.txt` lists every left-out file and why. Rules: `docs/ai_zip.md`.

## Change the rules

Edit the constants at the top of `tools/make_ai_zip.py` (`BINARY_EXT`, `SIDECAR_EXT`, `EXCLUDED_DIRS`, `GENERATED_FILES`, `GENERATED_SCENE_GROUPS`), then update this file to match. Check the result with `--list` and the token estimate it prints. A new big folder of generated output should get a sample rule, not a full drop, so the AI still sees its format.
