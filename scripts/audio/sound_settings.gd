extends RefCounted
## Slider values (0..1), saved apart from the run save: volume belongs to the player, not the run.

const PATH := "user://settings.cfg"
const SECTION := "audio"
const DEFAULTS := {"master": 1.0, "music": 0.7, "sfx": 1.0, "ui": 1.0, "ambience": 1.0}

## A missing or corrupt file gives the defaults; a value out of range is clamped.
static func load_volumes(path := PATH) -> Dictionary:
	var out := DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return out
	for key: String in DEFAULTS:
		var v: Variant = cfg.get_value(SECTION, key, DEFAULTS[key])
		if v is float or v is int:
			out[key] = clampf(float(v), 0.0, 1.0)
	return out

static func save_volumes(volumes: Dictionary, path := PATH) -> void:
	var cfg := ConfigFile.new()
	for key: String in DEFAULTS:
		cfg.set_value(SECTION, key, float(volumes.get(key, DEFAULTS[key])))
	cfg.save(path)
