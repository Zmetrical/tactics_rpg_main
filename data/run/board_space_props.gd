extends RefCounted
## Dice board space looks (overworld-board-design-v5.md 4.1, owner: "outline ring + mini prefab"). Consts only.
## Every space is a flat square outline on the road, the same frame as a room's hover / walk-target frame (FRAME_WIDTH / FRAME_HEIGHT of
## data/world/overworld_stamp.gd), axis-aligned like it (owner: "make the circles square"). A content space also carries a mini prefab in its ring once revealed: a few voxels in
## the prefab text style (data/world/prefabs/*.txt): one layer per block, bottom first, rows north to south, "." = air, keys in PROP_COLORS.

const RING_RADIUS := 0.62          # outer half-diagonal, world units (a road cell is 1): 4 segments at 45 deg = a 0.88 wide square
const RING_WIDTH := 0.14
const RING_HEIGHT := 0.12
const RING_SEGMENTS := 4
const RING_ANGLE := PI * 0.25      # first corner angle: sides along the world axes
const ROOM_RING_RADIUS := 0.0      # rooms are spaces too but keep their own frame (no ring)
const PROP_VOXEL := 0.12           # world size of one mini prefab voxel
const LIFT := 0.02                 # rings float this much over the road surface

## Ring colours by BoardGraph.SpaceType (BLANK, AMBUSH, EVENT, TREASURE, GOLD, TRAP, SHRINE); room tones of run_map_view where they match.
const RING_COLORS: Array[Color] = [
	Color("#e9dfc4"), Color("#c04848"), Color("#4a7fb0"), Color("#b08a3a"), Color("#e3b341"), Color("#7b5ea7"), Color("#4a8a5a"),
]
const PASSAGE_COLOR := Color("#787880")     # SHORTCUT / SKIP / DROP / LIFT spaces (Palette.INK_LIGHT)
## Owner: every square takes the road outline tone (the trail top darkened like data/world/overworld_paths.gd OUTLINE_DARKEN); the space
## type reads from its mini prefab. RING_COLORS stays for other uses (hover text, debug).
const RING_ROAD_COLOR := Color("c3a46c")
const RING_ROAD_DARKEN := 0.22
const CONSUMED_DARKEN := 0.45               # a one-shot space after it triggered: BLANK, darker
## Highlight: the spaces the roll can reach blink towards REACH_COLOR, the landing space under the cursor / the chosen route is LIT.
const REACH_COLOR := Color("#f5e6a8")       # run_map_view ROAD_REACH_TOP
const LANDING_COLOR := Color("#3f6f96")     # Palette.ACCENT
const BLINK_SPEED := 2.2                    # run_map_view BLINK_SPEED
const POP_TIME := 0.15

const PROP_COLORS := {
	"W": Color("#8a5a34"),   # wood
	"S": Color("#9a9a9f"),   # stone
	"R": Color("#b8423a"),   # red cloth
	"G": Color("#e3b341"),   # gold
	"B": Color("#6b4226"),   # chest wood
	"M": Color("#5d6470"),   # metal
	"L": Color("#e9dfc4"),   # light stone / paper
	"V": Color("#4a8a5a"),   # moss
}

## Mini prefabs by space type name. Each layer is 4 x 4.
const PROPS := {
	"AMBUSH": [
		"....|.W..|....|....",
		"....|.W..|....|....",
		"....|.WRR|....|....",
		"....|.WRR|....|....",
	],
	"EVENT": [
		"....|.W..|....|....",
		"....|.W..|....|....",
		"....|LLL.|....|....",
		"....|.W..|....|....",
	],
	"TREASURE": [
		"....|BBBB|BBBB|....",
		"....|BGGB|BBBB|....",
		"....|BBBB|BBBB|....",
	],
	"GOLD": [
		"....|.GG.|GGG.|....",
		"....|..G.|.G..|....",
	],
	"TRAP": [
		"M..M|....|....|M..M",
		"M..M|.M..|..M.|M..M",
	],
	"SHRINE": [
		"....|.SS.|.SS.|....",
		"....|.SS.|.SV.|....",
		"....|.LL.|.SS.|....",
		"....|.L..|....|....",
	],
}
