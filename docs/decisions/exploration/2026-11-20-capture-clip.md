# Capture clip — decisions

A scene made only for recording one trailer clip with Godot Movie Maker (`--write-movie`).

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Scope | One-off clip, hardcoded shots | Owner wants one clip first | more clips are wanted: move shots into a shot-list file |
| Content | Exploration room | Owner choice | a combat clip is wanted |
| Base scene | Built on `explore_preview` (explore.tscn, `preview` on) | No island build, run save never written | — |
| Room | Any; fixed seed + room in the script | Owner: "any would do" | owner picks a favourite room |
| Party | Stands still | Owner choice | a walking or encounter clip is wanted |
| Camera | Slow wide orbit of the diorama, then ease in on the party | Owner choice; party stands still, so "follow" means a push-in to them | — |
| HUD | Hidden while the camera moves; once it stops, each piece slides out from its home edge (party bar top, hotbar bottom, place panel right, member panel from its unit), then a 2 s hold. Preview tools panel never shown | Owner, 2026-11-20: clean diorama in motion, real gameplay at the end; motion_rules.md: tabs, no fade-ins | — |
| Output | 1920x1080, 30 fps, ~15 s, Motion-JPEG `.avi`, no audio | Standard trailer clip | vertical or 60 fps is wanted |
| Recorder | The scene writes its own AVI (`scripts/tools/avi_writer.gd`) under `--fixed-fps 30`, not Movie Maker | Movie Maker records from frame 0 (the room loading) at the window override's 1280x720, and no ffmpeg is installed to trim | ffmpeg is installed, or Movie Maker can start mid-run |

## Biome walk clips (2026-11-20)

`CAPTURE_ROOM=<id>` on the same scene. Files: `captures/biome_<region>.avi`.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Regions | River Valley 8 (shop), Lavender Grove 31 (battle), Deep Forest 76 (elite), Cliff Terraces 68 (campfire), Castle 42 (gate) | Owner: the most varied five. Deep Forest 61 and 62 had no open kept square beside them | another seed or room looks better |
| Walk | Start on a kept road square beside the room, walk in through the seamless crossing; the clip ends 2.5 s after the walk-in, once the room and its camp have risen | Owner: end when the scene is fully built, not on arrival | — |
| Enemies | Mix of calm and camp rooms; camps stand but never spot (`explore_view.capture_mode`), no arrival encounters | Owner: camps visible, no fight | — |
| Camera / HUD | Game follow camera at distance 30 with a slow 20° drift; no HUD and no "[F]" prompt tags | Owner: follow, no HUD | — |

## Scenery shots (2026-11-20)

`CAPTURE_SCENERY="<room>:<move>:<yaw>,..."` and `CAPTURE_PREFIX`. Files: `captures/scenery_<region>_0<n>.avi`, 6 s each.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Shots | Two per biome, in other rooms than the walk clips where the region has them | Owner: scenery, not the walk rooms | — |
| Party | Hidden; camps stay | Owner: the player need not show | — |
| Moves | `glide_low`, `orbit_high`, `crane_up`, `push_in`, `telephoto` (pitch, height, FOV and dolly vary; `SHOTS` in capture_clip.gd) | Owner: experiment with angles | a move reads badly in a room |
| Clean frame | Foreground fade off (no ghosted props), camp watch tint cleared | Both read as glitches with no party in shot | — |

| Region | Shot 1 | Shot 2 |
|---|---|---|
| River Valley | room 9 `glide_low` | room 8 `orbit_high` |
| Lavender Grove | room 35 `crane_up` | room 31 `telephoto` |
| Deep Forest | room 76 `glide_low` | room 62 `push_in` |
| Cliff Terraces | room 59 `crane_up` | room 69 `telephoto` |
| Castle | room 42 `glide_low` | room 75 `push_in` |

## Open / deferred
- Shot-list file for reusable clips: deferred.
