# Scene build-in (Bastion-style) — decisions

**Superseded in part (2026-11-14):** `2026-11-14-seamless-world.md` replaces the scene-switch dip through black for every room
change, screen and the title; the RunFlow sink / dip / rise stays only for scene changes that still happen (the M overview,
debug scenes). SceneBuild's motion (stand-ins, waves, hide-below) is reused there.

**Changed (owner, 2026-11-14):** the scene switches that remain (the M map, the title, debug scenes) only fade through black;
nothing sinks or rises, neither the 3D world nor the UI. The rise / sink rows below now apply to room changes inside
exploration only.

Every scene switch builds the next scene in piece by piece instead of popping in.
Hook point today: `RunFlow.go()` in `scripts/run/run_flow.gd` (one `change_scene_to_file`).

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Scenes covered | Every scene (3D dioramas and 2D UI scenes) | Owner wants one consistent feel | a scene's build-in hurts readability |
| Trigger | Sweep on entry, outward from the party start | No exploration gameplay change | land-forms-as-you-walk is wanted |
| Motion | Pieces rise from below (`TRANS_BACK` + `EASE_OUT` arrival per motion_rules) | Owner's pick over drop-from-above | the look reads as too calm |
| Loading | Threaded background load of the next scene, then build in | Screen stays alive, no hitch | — |
| 3D order | Ground tiles, then props/scenery, then units | Land forms first, characters arrive on finished ground | — |
| Units | Rise with their tile wave, short delay after props | Consistent with ground motion | — |
| Exit | Old scene sinks out in reverse sweep (`TRANS_CUBIC` + `EASE_IN`) while next loads | Continuous transition | — |
| UI scenes | Top-level panels/buttons rise in, staggered | Matches 3D rise; motion moves the `Screen` child, never layout | — |
| Skip | Never skippable, no setting | Owner's pick | players report it drags on repeat |
| Duration | ~1.2 s full 3D sweep | Readable without dragging on repeat | playtest feel |
| Ground technique | Stand-ins: hide GridMap, rise per-cell MultiMesh copies, swap the real GridMap back | No material or add-on changes; removing it changes nothing | painted layers must follow per tile |
| Painted layers | Each TileMapLayer3D layer rises whole with the props wave | Add-on layers are one mesh each | — |
| Backdrop | Dip through black: old backdrop darkens in the last ~0.2 s of the sink, new one brightens in the first ~0.2 s of the rise | No hard cut between two skies; covers the load gap | — |
| Motion rule 4 | Amend `docs/ui/motion_rules.md`: scene transitions are a named exception to "never make the player wait" | Unskippable build-in otherwise breaks rule 4 | — |

## Open / deferred
- Exit sink duration — **assumed** same scale as entry (~0.8–1.2 s); tune in playtest.
- Battle's existing intro and camera — must be checked so they do not fight the build-in.
