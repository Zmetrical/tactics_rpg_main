# Room loading time

Measured in the exploration preview, 1920x1080, GTX 1660 Super (owner: "very laggy when loading to a new scene").

- A prop the kit draws no longer builds its Synty model first (`synty_prop.gd`, `KitProps.parts_for`). Same picture.
- The dither round a prop's base (`GroundPaint.dither_props_spread`) reads only the models drawn, not the hidden Synty
  ones or the ink pass's copies. The dither now follows the kit shapes (about 0.7% of pixels changed).

First room 2.7 s -> 1.0 s; a jump's freeze 1.8 s -> 0.5 s; a walked crossing's worst frame 64 ms -> 47 ms.
