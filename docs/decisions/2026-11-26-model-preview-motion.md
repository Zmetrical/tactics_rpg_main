# Model preview motion and UI — decisions

`scenes/run/model_preview.tscn` (`scripts/tools/model_preview.gd`) shows one Blockbench glTF from `art/models/`.
Owner answers, 2026-11-26.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Motions | Walk, melee attack, ranged / cast, hit, idle | Owner wants to see every motion a unit makes | a motion is added to battle |
| How they move | Whole-figurine motion only: hops, leans, squash and stretch, lunges. No skeletal animation, no posed limbs | The models are figurines, like the battle's sprites | real rigged animation is wanted |
| Timing | Reuse the battle's numbers (`combat_director.gd` melee windup/strike/backswing/lunge, squash shapes, `stage_3d.gd` hop) | The preview should show what the battle will look like | battle timing changes |
| Sprites | 3D models only; no sprite in the preview | "Same with sprite" meant: move the models the way the sprites already move | a side-by-side sprite check is wanted |
| UI | `tactics_theme.tres`, framed panel at top left like `combat_preview.gd` and `explore_preview.gd`: title, model list, motion buttons, key help at the foot | Owner: the old picker and label did not fit the other scenes | the preview tools get a shared shell |
| Ground | A Scene picker: the plain lawn, or any exploration scene from `scenes/explore/` (not props), drawn as the scene preview draws it, camera at the exploration distance and centred on the model | Owner wants to see the models in a scene | battle arenas are wanted too |
| Look in the scene | "Effect and own colour": the watercolor pass's pixel size, brightness steps and crosshatch on the model's own colours, no ramp swap and no paper. The model's mask copy is red; `gbc_watercolor.gdshader` reads red as a figurine (`figure_wash`), white as a sprite unit | Owner: sharp unit-style models looked out of place; fully washed ones lost their colours | the models become battle units (the stage's `add_unit` would need the red copy too) |
| Light | The unit light (from the camera) plus the scene's sun and ambient, with the model's colour at x0.75 (`LIGHT_GAIN`) so the two lights together don't blow the texture out, and wrapped diffuse (`DIFFUSE_LAMBERT_WRAP`) so the side away from the sun darkens only a little | Owner: the unit light alone left the models dark; plain diffuse left a dark sun-side ("angled shadow"); unshaded and unshaded-plus-unit-light mixes were turned down, and camera-side light only was the other finalist | the models become battle units, or a scene's mood makes them too bright or dark |
| Shadow | No sun shadow from the model (it is still lit by the sun); only the battle unit's blob on its tile, scaled x1.4 (`BLOB_SCALE`) so its rim shows round a figurine's wider body. Hops and the cast's rise lift the model, not the figure, so the blob stays on the ground as in battle | Owner did not like the long sun shadow | the models become battle units |
| Playback | Buttons only: one press plays a motion once, then the figure stands | Owner's pick | looping is wanted for capture |

## Open / deferred
- Hotkeys for the motions are **assumed** (1 to 6: walk, melee, shoot, cast, hit, idle; "ranged / cast" became two
  buttons because the battle stages them differently); overrule if they clash.
- Idle is **assumed** to be one breath cycle per press, like the other buttons. The battle has no idle, so its
  numbers (0.6 s each way, 4% taller) are the preview's own.
- Cast leaves out the spell tint the battle puts on a flat sprite; the figurine keeps its own colours.
- Walk is **assumed** to go round a 2-tile square (forward, right, back, left) and end where it started.

## 2D sprite units (2026-11-26)
Owner: an option for 2D sprite units or 3D units. The "Units" picker switches the model list between the glTF models and the
battle's sprite units. A sprite is made by the stage (`add_unit`), so sheet, frames, mask and blob are the battle's, and it
takes the same figurine motions, the walk alternating its two step frames. Reverses "3D models only" of the same day.
The preview opens on a sprite. A sprite's outline is white and one art pixel wide, as thick as its line art, on a picture of its
own drawn unlit by a second sprite (lit with the art it read grey), made from its sheet (the "Unit outline" slider is for the 3D models only).
Sprites show all four rows of their sheet (the battle shows front and back only).

## Camera square to the grid (2026-11-26)
Owner, after asking why tactics games use the diagonal view: the sprites are drawn top-down in four directions, and on the
diagonal they only ever looked side-on. The preview's camera is now square to the grid (Q / E turn it 90 degrees) with a
W / S keys (a "Camera tilt" slider was removed 2026-11-27), default 40, the battle's (owner preferred it to 50, tried first). The preview only; the game keeps the diagonal. Turned down on the way: 45
degree camera steps, and front / back rows for head-on views only. Open: maps were dressed for the diagonal view; a steeper
tilt shows an upright sprite shorter.
A sprite leans back more as the camera tilts more (`lean_of`): upright at 30 degrees, a slight lean about the feet at 40 (the
shadow shows), facing the camera at 75, like a top-down view, where hiding the shadow is fine; always about the feet (owner,
2026-11-27: picked over sliding the pivot to the middle, which covered the tile in front, and over shrinking to fit a tile). As the camera tilts up the picture alone, not its shadow (owner), also slides toward the
front edge of the tile (`slide_of`: 0 at 30 degrees, 0.45 tile at 75), so the body reaches less over the tile behind. Turned down first: facing the camera at every tilt; leaning up to a fixed 45 degrees; upright at its own size
(flattened at high tilts); upright drawn taller.

Only the preview sets a sprite's frame (2026-11-27): the stage writing its own too showed a wrong slice of the sheet for one
drawn frame at each switch, the flicker the owner saw.

## Effects room (2026-11-27)
Owner: "i want to see all tile effects, can you create a room". "effects room" in the preview's Scene picker: a lawn with a 2x2
patch of each of the 18 ground effects the battle draws, named, opened zoomed out to fit. The effects have no white outline (owner);
their own dark voxel edges stay.
