# Seamless world (no load screens) — decisions

The owner wants no load screen anywhere: the whole run feels like one scene, Bastion-style. This supersedes the
"every `RunFlow.go()` sinks, dips through black, rises" approach in `2026-11-14-scene-build-in.md`. That approach
was built (SceneBuild, BuildPlan, RunFlow transition) and its motion is reused here.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Room to room | Next room builds ahead, beyond the exit, while the old room falls away behind; the camera follows, never cuts | Most Bastion | — |
| Between rooms | A path of tiles forms under the party as it crosses the void to the next room | Hides the next room's build time | — |
| Crossing control | Automatic: from the exit strip, the party walks the path, arrives and walks a few cells into the next room on its own; input waits until that walk ends | Owner (2026-11-14) after manual steering was buggy; replaces "player steers" | a reason to steer on the path appears |
| Map walk | Dropped; the island overview stays on M only | You walk room to room in the world | — |
| Going back | Old rooms always fall away; returning builds the room again from saved state | Memory stays flat | instant return is wanted |
| Shop, campfire, reward, spoils | No scene change and no world rise/sink motion; drawn as spatial panels beside their world anchor (see `2026-11-14-spatial-ui.md`, which replaces the dimmed flat overlay) | Owner (2026-11-14) | — |
| Island build (~25 s per new seed) | One wait at run start, behind the title menu; never on screen after that | Building on a thread is risky | — |
| Title | The menu floats over the run's first room; New Run drops the menu and play starts there | Seamless from the first frame | — |
| Victory / defeat | Plain UI over the room; the world does not move; Continue builds the title room again | Owner (2026-11-14): these are just UI (replaces "room sinks, panel rises") | — |
| Reuse | Keep SceneBuild (GridMap stand-ins, waves, rise/sink); drop the black dip and per-room scene reloads | Motion is already built and tested | — |

| Stage structure | Room nodes + recentre: each room's ground, props, paint, dressing, content under a RoomView; logic uses the active room at the origin; on arrival one frame shifts the world and camera | Clean, one live scene; no global offsets | — |
| Old room falls | When the leader is 2 tiles onto the path; no turning back mid-crossing | One room + path alive while the next builds | — |
| Overview (M) | Island built once at run start (same wait), kept hidden; M swaps the camera to it | No load on M | memory is too high |

## Open / deferred
- Title over the first room and the kept in-scene M overview: built, then **reverted** (owner, 2026-11-14). The title is `scenes/run/title.tscn` again and M switches to the island scene.
- Path shape — **assumed**: tiles form only inside a corridor from the exit to the next room's entrance; the void outside it blocks movement. Revisit if steering feels pointless.
- How the next room is placed — **assumed**: its entrance cell is aligned to the path's end, the room offset in world space so the whole run shares one coordinate space.
- Combat inside a room is already in place; unchanged.
- The just-built RunFlow sink/dip/rise stays only as the fallback for non-run debug scenes.
