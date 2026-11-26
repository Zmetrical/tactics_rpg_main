extends RefCounted
## Scene build-in timing math, pure. Offsets are heights below (negative) the home position.
const Tune = preload("res://data/run/build_in_tuning.gd")

const WAVE_UNITS := 0
const WAVE_PROPS := 1
const WAVE_GROUND := 2
const SINK_WAVE_START := [0.0, 0.08, 0.16]   # units, props, ground
const SINK_WAVE_SPREAD := 0.08               # units and props: far first within this

## When a ground cell at `dist` from the origin starts rising.
static func ground_delay(dist: float, max_dist: float, spread := Tune.GROUND_SPREAD) -> float:
	if max_dist <= 0.0:
		return 0.0
	return spread * clampf(dist / max_dist, 0.0, 1.0)

## Arriving: -depth until `delay`, then up with a small overshoot (TRANS_BACK, EASE_OUT), exactly 0 when done.
static func rise_offset(t: float, delay: float, depth: float) -> float:
	var local := t - delay
	if local <= 0.0:
		return -depth
	if local >= Tune.PIECE_TIME:
		return 0.0
	return Tween.interpolate_value(-depth, depth, local, Tune.PIECE_TIME, Tween.TRANS_BACK, Tween.EASE_OUT)

## Leaving: 0 until `delay`, then gathers speed downwards (TRANS_CUBIC, EASE_IN), exactly -depth when done.
static func sink_offset(t: float, delay: float, depth: float) -> float:
	var local := t - delay
	if local <= 0.0:
		return 0.0
	if local >= Tune.PIECE_TIME:
		return -depth
	return Tween.interpolate_value(0.0, -depth, local, Tune.PIECE_TIME, Tween.TRANS_CUBIC, Tween.EASE_IN)

## When a piece starts sinking: units, then props, then the ground, far cells first; all done by SINK_TIME.
static func sink_delay(dist: float, max_dist: float, wave: int) -> float:
	var near := 1.0 - (clampf(dist / max_dist, 0.0, 1.0) if max_dist > 0.0 else 0.0)
	var start: float = SINK_WAVE_START[clampi(wave, 0, 2)]
	if wave == WAVE_GROUND:
		return start + near * (Tune.SINK_TIME - Tune.PIECE_TIME - start)
	return start + near * SINK_WAVE_SPREAD
