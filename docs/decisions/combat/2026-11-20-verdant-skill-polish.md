# Verdant skill polish: decisions

Owner, 2026-11-20: "now for verdant first it has the same problem as cinder where it just looks like the tile spawn out on
thin air instead of the skill causes it", and "these 2 archetypes have lots of problems, very unpolished". Same process and
recorded calls as `2026-11-20-fighter-skill-polish.md` and `2026-11-20-cinder-skill-polish.md`. The looks stay as
`2026-11-17-mender-look.md` and `2026-11-17-thornweaver-look.md` set them.

## Ground (done first, as asked)

| Fix | Where |
|---|---|
| A tile's brambles grow in the moment a bramble clump heaves up on it, and a grove tile with the Mender's sprout on it (`CombatDirector._grow` from `_tw_clump_rise` and `_sprout` -> `Stage3D.grow_ground`), only where the rules laid that ground | `combat_director.gd`, `stage_3d.gd` |
| Every voxel ground (brambles, grove, smoke, ice, rubble and the rest) rises out of its tile with a small overshoot instead of appearing whole (`_place_ground_voxels`) | `stage_3d.gd` |

Overgrowth (owner: "overgrowth still has that problem"): its staging read your brambles after the rules had spread them, so
every tile looked old and no root reached the new ones. The director now keeps your brambles as they stood when the skill
was used (`_tw_before`, from `Battle.ability_used`); the roots run from those, and clumps (and the ground) rise on the new
tiles. Left: each tile's faint outline quad is still drawn with the rest of the ground after the cast.

## Audit (2026-11-20)

Filmed in the Sandbox (`captures/audit_verdant/`), camera at 16, no HUD; payoffs laid their ground (Grove, Bramble Patch)
first. 37 of 42 filmed.

Faults by kind (full list, not examples):

| Code | Fault |
|---|---|
| V1 | Too small and too short to read at play distance: a blossom or a few petals over a head for under a second |
| V2 | Pale or flat: Moonglow's moon is a flat pale square (the paper cut-off); seed marks are plain white rings that sit for turns |
| V3 | Nothing visible at all happens |
| V4 | The caster's body doesn't react to its own cast |
| V5 | A grove reads as a few tiny flowers; Grove Drift's move doesn't show |

| Skill | Faults |
|---|---|
| Dewdrop, Extend, Graft, Kindred Link, Swift Bloom, Ward Seed, Thorn Prick, Wilt | V1, V4 |
| Moonglow | V2, V4 |
| Grove, Grove Drift | V5, V4 |
| Cocoon, Leaf Leap | V4 |
| Mass Sprout, Rescue Vine | V3, V4 |
| Mirror Thorn, Snare, Spore Burst, Parasite Seed, Leash | V1, V4 |
| Sow Seed, Sap Blob, Seed Spit | V2, V4 |
| Taproot, Disarm | V4 |
| Bramble Patch, Creeping Vines, Grasping Roots, Harvest, Hedge Line, Lash Back, Overgrowth, Thorn Burst, Bramble Bloom, Reaching Vine, Vine Lasso, Vine Link | V4 (the brambles themselves read well) |
| Bloom Burst, Pollen Lift, Pitcher Bloom, Sprout, Burrow Step | not filmed: no cast in the Sandbox's layout |

## Fixes (2026-11-20; owner: "fix all")

| Fault | Fix |
|---|---|
| V1 | `MEND_SCALE` 1.5: every Mender growth (blossoms, sprouts, the moon, pods) through `_mend_root` is half again as big; `MEND_HOLD` 1.6: blossoms and sprouts stand 60% longer |
| V2 | Moonglow's moon in solid blues (`MOON_LIT`, `MOON_SHADE`) instead of pale dew; a Verdant seed's or bloom's ground mark in moss (`ground_color`), not a pale ring |
| V3 | Mass Sprout with no Seeds known plays its pod on its own tile; Rescue Vine's ring of brambles stands longer, with a moss ring, and the ally jolts as it is caught |
| V4 | `_verdant_pose`: every Mender and Thornweaver cast draws the caster up, lit a little green, leaves turning up round its feet; it settles in `_recover` |
| V5 | A grove tile: 8 tufts (was 5) and 4 flowers in four colours (was 2); Grove Drift's buds come up bigger and longer with V1 |

Checked by frames: Moonglow, Swift Bloom, Grove. Mass Sprout still shows little in the Sandbox, which sows no Seeds for it.

## Open / deferred
- The five unfilmed skills: check in a fight.
- Each bramble tile's faint outline quad still appears with the ground after the cast.
