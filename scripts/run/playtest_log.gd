extends RefCounted
## A plain text record of a play session, for the stopwatch run (docs/direction/polish_roadmap.md M2): when each location, fight, loss and ending
## happened, so run length and fight length are measured rather than remembered. Appends to user://playtest_log.txt. Never touches the save.

const PATH := "user://playtest_log.txt"

static var _start_ms := -1
static var fights_won := 0
static var units_lost := 0


static func start_run(seed_value: int) -> void:
	_start_ms = Time.get_ticks_msec()
	fights_won = 0
	units_lost = 0
	event("=== new run, seed %d, %s" % [seed_value, Time.get_datetime_string_from_system()])


## Minutes played since the run started in this session; 0 after a Continue, which restarts the clock.
static func minutes() -> float:
	return 0.0 if _start_ms < 0 else float(Time.get_ticks_msec() - _start_ms) / 60000.0


static func event(text: String) -> void:
	if _start_ms < 0:
		_start_ms = Time.get_ticks_msec()   # a Continue: the clock starts here
	var f := FileAccess.open(PATH, FileAccess.READ_WRITE if FileAccess.file_exists(PATH) else FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	var secs := (Time.get_ticks_msec() - _start_ms) / 1000
	f.store_line("[%02d:%02d] %s" % [secs / 60, secs % 60, text])
