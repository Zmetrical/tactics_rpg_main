extends RefCounted
## Settings that aren't sound (the Sound autoload keeps its own): whether the game fills the screen. In user://settings.cfg, never in the run save.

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


static func _set_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
