extends RefCounted
## Scene build-in timing (docs/decisions/2026-11-14-scene-build-in.md). Seconds unless named otherwise.

const GROUND_SPREAD := 0.7   # the ground wave: the farthest cell starts rising this long after the origin's
const PIECE_TIME := 0.35     # one piece's own rise or sink
const WALK_IN_SPREAD := 1.6  # a room the party walks into forms outward from its entrance over this long, around the party
const PROPS_LAG := 0.15      # props start after the ground cell they stand on
const UNITS_LAG := 0.25      # units start after the ground cell they stand on
const LAYERS_DELAY := 0.875  # painted layers (one slab each) start once the far ground is half up, so they never float over a gap
const SINK_TIME := 0.8       # the whole sink, units first, ground last (far cells first)
const DEPTH_3D := 3.0        # world units below the home position
const DEPTH_UI := 120.0      # pixels below the layout position
const COVER_TIME := 0.2      # the dip through black, at the end of the sink and the start of the rise
const UI_STAGGER := 0.06     # between one top-level control and the next

## Off in headless runs (tests, sims), screenshot debug runs and with BUILD_IN=0: scenes switch at once, as before.
static func enabled() -> bool:
	if DisplayServer.get_name() == "headless" or OS.get_environment("BUILD_IN") == "0":
		return false
	for shot in ["EXPLORE_SHOT", "EXPLORE_SHOT_BAG", "EXPLORE_SHOT_PAUSE", "EXPLORE_SHOT_CARD"]:
		if OS.get_environment(shot) != "":
			return false
	return true
