extends Node
## Trailer fight capture (scenes/run/capture_fight.tscn): a real fight in the combat preview's Full fight mode, the AI
## playing both sides, with the whole battle HUD (turn order, hotbar, profiles, skill cards, dice, damage numbers), recorded
## to an AVI for the trailer. The bench's own panels are hidden; the game camera is the game's.
##   CAPTURE_OUT=<path>.avi [CAPTURE_SECONDS=45] [CAPTURE_DIST=24] [COMBAT_PREVIEW_SCENE="River Valley: Battle 1"] [CAPTURE_LEVEL=4]
##   godot --path . --fixed-fps 30 scenes/run/capture_fight.tscn

const AviWriter = preload("res://scripts/tools/avi_writer.gd")
const SIZE := Vector2i(1920, 1080)
const FPS := 30

@onready var bench = owner
var _avi: AviWriter
var _recording := false


func _ready() -> void:
	var win := get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = SIZE
	await get_tree().create_timer(0.5).timeout
	bench.show_fight_setup()   # as the Full fight tab opens it: the One skill bench's own stage (and its lights) cleared first,
	await get_tree().process_frame   # or the scene is lit twice and washes out to paper
	bench.choice["pilot"] = "The AI"
	bench.choice["die_fight"] = "Random"
	bench.choice["level"] = OS.get_environment("CAPTURE_LEVEL") if OS.get_environment("CAPTURE_LEVEL") != "" else "4"
	bench.start_fight()
	await get_tree().create_timer(0.3).timeout
	if bench.view == null:
		print("capture: the fight did not start")
		get_tree().quit(1)
		return
	for n in bench.get_children():   # the bench's own panels; the battle HUD lives under the view
		if n is CanvasLayer:
			(n as CanvasLayer).visible = false
	bench.view.set_process_unhandled_input(false)   # a mouse resting over the window must not hover
	if OS.get_environment("CAPTURE_DIST").is_valid_float():   # closer than the fit-the-map battle view, so the units read in a trailer
		bench.view.stage._distance = float(OS.get_environment("CAPTURE_DIST"))
		bench.view.stage.camera.position.z = bench.view.stage._distance
	await get_tree().create_timer(1.0).timeout
	_avi = AviWriter.new()
	if not _avi.open(OS.get_environment("CAPTURE_OUT"), SIZE, FPS):
		get_tree().quit(1)
		return
	_recording = true
	_record_loop()
	var secs := float(OS.get_environment("CAPTURE_SECONDS")) if OS.get_environment("CAPTURE_SECONDS").is_valid_float() else 45.0
	var t := 0.0
	while t < secs and bench.view != null:
		await get_tree().process_frame
		t += get_process_delta_time()
	_recording = false
	print("capture: %d frames" % _avi.close())
	get_tree().quit()


func _record_loop() -> void:
	while _recording:
		await RenderingServer.frame_post_draw
		if _recording:
			_avi.add_frame(get_viewport().get_texture().get_image())
