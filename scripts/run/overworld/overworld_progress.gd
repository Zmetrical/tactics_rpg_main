extends RefCounted
## Progress of the overworld build, written by the build thread, read by the loading screen on the main thread (mutex guarded).
## stage = what runs now, frac = 0..1 of the whole build, detail = a live counter ("23 / 63 roads"), empty when the stage has none.

var _mutex := Mutex.new()
var _stage := ""
var _frac := 0.0
var _detail := ""
var _cap := 0.0

## `cap` = where the next stage starts: a stage with no counter creeps towards it on screen. -1 = no creep.
func set_stage(stage: String, frac: float, detail: String = "", cap: float = -1.0) -> void:
	_mutex.lock()
	_stage = stage
	_frac = frac
	_detail = detail
	_cap = cap
	_mutex.unlock()

## Inside the current stage: frac moves from `from` to `to` as done / total grows.
func set_count(from: float, to: float, done: int, total: int, unit: String) -> void:
	_mutex.lock()
	_frac = lerpf(from, to, float(done) / float(maxi(total, 1)))
	_detail = "%d / %d %s" % [done, total, unit]
	_mutex.unlock()

## {stage, frac, detail, cap}
func snapshot() -> Dictionary:
	_mutex.lock()
	var d := {"stage": _stage, "frac": _frac, "detail": _detail, "cap": _cap}
	_mutex.unlock()
	return d
