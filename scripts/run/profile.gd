extends RefCounted
## What carries between runs (docs/decisions/story/2026-11-02-found-not-told.md): endings seen and what they unlocked. Separate from the run save.
## Each new ending unlocks the next thing. Nothing here makes the base game easier by grinding.

const PATH := "user://profile.cfg"
const SECTION := "profile"
const UNLOCK_ORDER: Array[StringName] = [&"recruits", &"starting_gear", &"hard"]
## What a run can start with once starting gear is unlocked.
const START_GEAR: Array[String] = ["", "res://data/items/copper_ring.tres", "res://data/items/leather_brace.tres", "res://data/items/shortsword.tres", "res://data/items/quarterstaff.tres"]

static func load_data(path := PATH) -> Dictionary:
	var out := {"endings": [], "unlocks": []}
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return out
	var endings: Variant = cfg.get_value(SECTION, "endings", [])
	var unlocks: Variant = cfg.get_value(SECTION, "unlocks", [])
	out["endings"] = endings if endings is Array else []
	out["unlocks"] = unlocks if unlocks is Array else []
	return out

static func has_unlock(id: StringName, path := PATH) -> bool:
	return (load_data(path)["unlocks"] as Array).has(String(id))

## Records an ending. Returns what it unlocked, or &"" for an ending already seen.
static func record_ending(id: StringName, path := PATH) -> StringName:
	var data := load_data(path)
	if (data["endings"] as Array).has(String(id)):
		return &""
	data["endings"].append(String(id))
	var unlocked: StringName = &""
	for candidate: StringName in UNLOCK_ORDER:
		if not (data["unlocks"] as Array).has(String(candidate)):
			unlocked = candidate
			data["unlocks"].append(String(candidate))
			break
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "endings", data["endings"])
	cfg.set_value(SECTION, "unlocks", data["unlocks"])
	cfg.save(path)
	return unlocked
