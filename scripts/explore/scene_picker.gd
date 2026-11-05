extends RefCounted
## Picks a location's scene variant (docs/exploration/exploration_mode.md 6.3). Static, deterministic: the sorted candidates of the location's
## set, indexed by hash([seed, SALT_SCENE, location id]). Fallbacks, each logged as an `explore: fallback` line in `problems`:
## path: same shape without the modifier -> the region's FALLBACK regions (modifier, then none); gate squares use path/castle/;
## rooms: same type in the FALLBACK regions; hub / shop -> village_basin; castle rooms -> castle/; elite -> battle.
## Empty string = nothing found (validator FAIL).
const Regions = preload("res://data/run/explore_regions.gd")
const Tune = preload("res://data/run/explore_tuning.gd")

const ROOT := "res://scenes/explore"
const CASTLE_SETS: Array[String] = ["castle_gate", "keep", "barbican", "hall", "chapel", "arcade", "watch", "bastion"]

static var _listing := {}        # folder -> sorted file names (.tscn)


static func files(folder: String) -> Array:
	if _listing.has(folder):
		return _listing[folder]
	var out: Array = []
	if DirAccess.dir_exists_absolute(folder):
		for f in DirAccess.get_files_at(folder):
			var file := f.trim_suffix(".remap")   # exported builds list <name>.tscn.remap
			if file.ends_with(".tscn") and not out.has(file):
				out.append(file)
	out.sort()
	_listing[folder] = out
	return out


static func _candidates(folder: String, prefix: String) -> Array:
	var out: Array = []
	for f: String in files(folder):
		if f.begins_with(prefix):
			out.append("%s/%s" % [folder, f])
	return out


static func _region_chain(region: StringName) -> Array:
	var out: Array = [region]
	out.append_array(Regions.FALLBACK.get(region, []))
	return out


static func pick(l, seed: int, problems: Array[String]) -> String:
	var tries: Array = []          # [folder, prefix]
	if l.kind == &"room":
		var rt: String = l.room_type
		if CASTLE_SETS.has(rt):
			tries.append(["%s/castle" % ROOT, rt + "_"])
		else:
			for r: StringName in _region_chain(l.region):
				tries.append(["%s/room/%s" % [ROOT, Regions.FOLDER[r]], rt + "_"])
			if rt == "hub" or rt == "shop":
				tries.append(["%s/room/village_basin" % ROOT, rt + "_"])
			if rt == "elite":
				tries.append(["%s/room/%s" % [ROOT, Regions.FOLDER[l.region]], "battle_"])
	elif l.shape == &"junction":
		for r: StringName in _region_chain(l.region):
			tries.append(["%s/room/%s" % [ROOT, Regions.FOLDER[r]], "junction_"])
	else:
		var shape := String(l.shape)
		var mod := String(l.modifier)
		if mod == "gate":
			tries.append(["%s/path/castle" % ROOT, "%s_gate_" % shape])
		for r: StringName in _region_chain(l.region):
			var folder := "%s/path/%s" % [ROOT, Regions.FOLDER[r]]
			if mod != "none" and mod != "gate":
				tries.append([folder, "%s_%s_" % [shape, mod]])
			tries.append([folder, "%s_none_" % shape])
		for r: StringName in _region_chain(&"RIVER_VALLEY"):
			tries.append(["%s/path/%s" % [ROOT, Regions.FOLDER[r]], "%s_none_" % shape])
	for i in tries.size():
		var c := _candidates(tries[i][0], tries[i][1])
		if c.is_empty():
			continue
		if i > 0:
			problems.append("explore: fallback location %d (%s %s %s %s) -> %s%s*" % [l.id, l.kind, l.room_type, l.shape, l.modifier,
					String(tries[i][0]).trim_prefix(ROOT + "/"), tries[i][1]])
		return c[absi(hash([seed, Tune.SALT_SCENE, l.id])) % c.size()]
	problems.append("explore: no scene for location %d (%s %s %s %s)" % [l.id, l.kind, l.room_type, l.shape, l.modifier])
	return ""
