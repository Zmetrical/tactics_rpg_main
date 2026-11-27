# Walking, exits and enemy numbers while exploring

Owner, 2026-11-27.

- Walking tints no tiles: the arrow and ring show it. Both stay on the destination until the unit arrives; right click
  calls the walk off. (Dash and Jump still tint the tiles they can reach.)
- Each open exit has the bobbing ink-and-white arrowhead of usable things, pointing out of the map, in place of the
  green tiles. A locked exit stays red.
- Hovering an enemy while exploring or placing units no longer tints its reach (V still shows every attack tile). An
  enemy's profile ends in a Range and Move row. Fights dropped the hover tint too.

## Cliff sides

The sides under a map ignore the sun and show one shade facing any way (`terrain_block.gdshader` `side_light`,
`KitGround.SIDE_LIGHT` 0.6). A low sun had washed one side almost white.

## Prop outlines: silhouettes only

A prop was lined at every depth step, so each block inside a tree had its own white line and a forest read as a web.
`gbc_ink.gdshader` `prop_silhouette`: a prop pixel is lined only where it meets what is not a prop, or stands more than
`prop_gap` (0.6) world units in front of another prop. White stays; frame time unchanged (about 2 ms here, both ways).

Flat card plants then lost their lines: their outline mask was the whole solid quad. The mask is now cut out by the
card's own alpha (`synty_prop.gd` `_paint_mark`).
