extends Node
## Step 7c debug: AnimDebug under the map view. No class_name (use preload). Read-only except the animation switch.
## Key (data/world/overworld_anim.gd KEY, F1): animation on / off (water, waterfalls, foam, smoke; the mist keeps drifting) and a draw-call line.
## When the map opens (Cfg.REPORT_ON_START) it waits Cfg.REPORT_FRAMES frames, reads the draw calls of the last frame with animation on, turns it
## off, waits again, reads them, turns it on again and prints both. The difference is the cost of the animation: the smoke multimesh.
const Cfg = preload("res://data/world/overworld_anim.gd")
const Anim = preload("res://scripts/world/overworld_anim.gd")

var view: Object          # VoxelChunkView or null
var smoke: Node3D         # node of OverworldAnim.build_smoke or null
var on := true

var _stage := 0           # 1 = measuring with animation on, 2 = measuring with it off, 3 = one reading after the key
var _wait := 0
var _calls_on := 0


func setup(p_view: Object, p_smoke: Node3D) -> void:
	view = p_view
	smoke = p_smoke
	on = Cfg.ENABLED
	for line in Anim.report_lines(view, smoke):
		print("[anim] ", line)
	set_process(false)
	if Cfg.REPORT_ON_START and Cfg.ENABLED:
		_start(1)


func set_on(v: bool) -> void:
	on = v
	if view != null and view.has_method("set_animated"):
		view.set_animated(v)
	if smoke != null:
		smoke.visible = v


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == Cfg.KEY:
		set_on(not on)
		print("[anim] animation %s" % ("on" if on else "off"))
		_start(3)


func _start(stage: int) -> void:
	_stage = stage
	_wait = Cfg.REPORT_FRAMES
	set_process(true)


func _process(_delta: float) -> void:
	_wait -= 1
	if _wait > 0:
		return
	var calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	match _stage:
		1:
			_calls_on = calls
			set_on(false)
			_start(2)
		2:
			set_on(true)
			print("[anim] draw calls per frame: %d with animation, %d without (animation adds %d: the smoke multimesh; water and waterfalls reuse the chunk draw calls)" % [_calls_on, calls, _calls_on - calls])
			set_process(false)
		3:
			print("[anim] draw calls in the last frame: %d" % calls)
			set_process(false)
