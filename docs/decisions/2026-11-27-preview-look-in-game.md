# The model preview's look and camera in the game (2026-11-27)

Owner: "apply features from this model preview to all; 3D models should not be implemented". Exploration and battle both.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| What moves in | The look (brown backdrop, white land and scenery outlines, white sprite outline, none on tile effects), the camera, four-way sprites, pack tiles and the Blockbench scenery props | Owner's picks | the owner walks it and turns one down |
| 3D units | Not in the game: units and bosses stay sprites. 3D scenery props are in | Owner: "only no 3D units" | boss models are asked for |
| Camera | Square to the grid; Q / E turn 90, W / S tilt 30 to 75 degrees (opens at 40) | Sprites are drawn four ways | maps read badly square-on |
| Sprites with tilt | Lean about the feet, picture slid toward the camera (shadow and tile stay), grown to 1.25x at the farthest zoom | Owner's picks in the preview | — |
| Skill keys | R T Y U I O over F G H J K L (were A S D F G H over Z X C V B N) | Owner: keep W / S for the tilt | — |
| Keys moved out of the way | Danger view V (was W), bag B (was I), tile / unit lock Z (was L), wind X (was K) | Their keys became skill keys | the owner wants others |
| Run map | Unchanged (its own camera) | Not asked | — |

Code: `scripts/battle/stage_3d.gd` (view, pose, outline widths, effect map), `unit_sprites.gd` (four rows, outlined sheet),
`scripts/explore/kit_ground.gd`, `kit_props.gd`, `synty_prop.gd` (scenery mask), `shaders/gbc_ink.gdshader`.
Picked tiles: `data/run/tile_picks.cfg` (not a resource: listed in `export_presets.cfg` `include_filter`).

## Prop meshes merged (2026-11-27)
Owner asked how optimized the prop models are. Each kit model holds every cube as its own mesh (median 9, up to 52), so a scene
took about 4,700 draw calls against 350 to 700 with Synty. `kit_props.gd` `merged` now makes one mesh per prop at load (cached);
the model files are unchanged. Measured after: 350 to 580.

## Blue preview tiles near solid (2026-11-27)
Owner: change the see-through tile opacity so it still shows blue. Reach 0.85 to 0.95 (was 0.35 to 0.5), Dash / Jump range 0.9,
target 1.0, deploy 0.85: at the old strengths the watercolor pass read a faint blue over grass as yellow-green. Red, gold and
yellow tiles are unchanged.

## Sprite edges and move arrow (2026-11-27)
The lime strip under sprites was raw ground seen through the unit mask where the painted ground hid the sprite: sprites now
stand over the paint, have no outline row under the feet, and the pixels beside a unit are washed. The move arrow is ink brown
with a white rim (owner; was pale with a dark rim, which the filter washed out).
The destination marker (the ring on the tile under the mouse) follows: ink brown with a white rim (was pale yellow).

## Blocked shots and the shot path (2026-11-27)
Owner: show an attack's trajectory and collision like DOS2, in the same dark and white outline.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Collision | A rule, not only a picture: walls, props that block shots, and ground higher than both ends stop a shot. Units do not | Owner: "add real blocking" | fights turn into hiding, or a map has no angle |
| Which attacks | Single-target ranged ones that fly from the attacker: bows, crossbows, staff bolts, flying spells. Not areas, heals, reach, or the lines whose skills fall or rise (thunderer, quakebreaker, earthshaper, thornweaver, mender, tidecaller, frostbinder but its shards) | Owner: bows plus spell bolts; the list is the assistant's reading | a skill is in the wrong group |
| A blocked shot | May still be fired: it hits what is in the way, the target is unharmed, the AP is spent | Owner | players fire blocked shots by mistake |
| Path | Arc, straight for line shots; ink brown with a white rim, drawn over everything, from head to head (from the chests it crossed the sprites), with an arrowhead at the target (owner), cut at the obstacle with a cross instead | Owner | — |

Not covered: skills aimed in several steps (spell sessions) and the Pathfinder / Skirmisher special moves keep their own rules.
Code: `battle.gd` `flies`, `shot_stop`, `blocked_shot` (checked in `victims_at`, so the AI and the forecast follow),
`stage_3d.gd` `set_shot_path`. Test: `scripts/tests/blocked_shot_test.gd`.

## Hover locks on a picked target (2026-11-27)
Owner: "if already selected the hover should lock to the target". While the Confirm panel is open the tile marker and the hover
readouts stay on the pick; they follow the mouse again on cancel or confirm.

## Combat profiles and card (2026-11-27)
Owner: remove the Alt rules from the attack preview card; fix which side the unit panels sit on. The card beside the acting unit
is compact only. With a pair on screen each profile opens away from the other unit, never between them.

## No camera move on hover (2026-11-27)
Owner: framing the hovered target moved the camera under the mouse, so the hover slid to the next tile. The camera now stays put
while aiming; it still frames the pair once a target is clicked (the Confirm panel), and returns on cancel. Reverses the framing
on hover.
