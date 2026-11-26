extends RefCounted
## Settings that aren't sound (the Sound autoload keeps its own): whether the game fills the screen, the camera lens. In user://settings.cfg, never in the run save.

const PATH := "user://settings.cfg"


static func apply_saved() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		_set_fullscreen(bool(cfg.get_value("window", "fullscreen", is_fullscreen())))


static func is_fullscreen() -> bool:
	var m := DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


static func window_label() -> String:
	return "Window: %s" % ("full screen" if is_fullscreen() else "windowed")


static func toggle_fullscreen() -> void:
	var on := not is_fullscreen()
	_set_fullscreen(on)
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("window", "fullscreen", on)
	cfg.save(PATH)


## Camera lens: perspective (the 30-degree camera, the default) or isometric (orthographic: the pixel snap holds over the whole
## screen, so a moving camera never crawls). Isometric is on trial in scenes/tools/ortho_lab.tscn (owner 2026-11-21: clicks and turning
## went wrong in the game). Read once, then kept: the stage asks every frame a camera glides.
static var _camera_ortho = null


static func camera_ortho() -> bool:
	if _camera_ortho == null:
		var cfg := ConfigFile.new()
		cfg.load(PATH)
		_camera_ortho = bool(cfg.get_value("camera", "ortho", false))
	return _camera_ortho


static func camera_label() -> String:
	return "Camera: %s" % ("isometric" if camera_ortho() else "perspective")


static func toggle_camera() -> void:
	_camera_ortho = not camera_ortho()
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("camera", "ortho", _camera_ortho)
	cfg.save(PATH)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.call_group(&"stage_lens", &"apply_lens")   # Stage3D.LENS_GROUP


static func _set_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
