extends RefCounted
## What the scene editor needs to know about a prop scene (scenes/explore/props/*.tscn), read from its text so no model loads:
## its blocking kind (scripts/explore/synty_prop.gd: 0 solid, 1 semi, 2 decor), its footprint at yaw 0, and its family
## (the stem without its _NN variant number, as tools/synty_resolved.json groups them).

const PROPS_DIR := "res://scenes/explore/props"
const SOLID := 0
const SEMI := 1
const DECOR := 2

static var _cache := {}       # scene path -> {kind, footprint, family, stem}
static var _listing: Array = []


## Every syn_* (the owner's models) and kit_* (the Blockbench map kit, tools/scenes/palette.py) prop scene, sorted. Interactables (chest, gate...) are path content, not scenery: they are left out.
static func all_props() -> Array:
	if _listing.is_empty():
		for f in DirAccess.get_files_at(PROPS_DIR):
			var file := f.trim_suffix(".remap")
			if (file.begins_with("syn_") or file.begins_with("kit_")) and file.ends_with(".tscn") and not _listing.has(PROPS_DIR.path_join(file)):
				_listing.append(PROPS_DIR.path_join(file))
		_listing.sort()
	return _listing


## The family -> its variants (scene paths), in name order.
static func families() -> Dictionary:
	var out := {}
	for p: String in all_props():
		var fam := family_of(p)
		if not out.has(fam):
			out[fam] = []
		(out[fam] as Array).append(p)
	return out


static func stem_of(path: String) -> String:
	return path.get_file().get_basename()


## syn_bush_cluster_03 -> bush_cluster; syn_ballista -> ballista.
static func family_of(path: String) -> String:
	var stem := stem_of(path).trim_prefix("syn_")
	if stem.begins_with("kit_"):
		return stem   # each kit model is its own family
	var parts := stem.split("_")
	if parts.size() > 1 and parts[-1].is_valid_int():
		parts.remove_at(parts.size() - 1)
	return "_".join(parts)


static func info(path: String) -> Dictionary:
	if _cache.has(path):
		return _cache[path]
	var rec := {"kind": DECOR, "footprint": [Vector2i.ZERO], "family": family_of(path), "stem": stem_of(path)}
	var text := FileAccess.get_file_as_string(path)
	var at := text.find("\nkind = ")
	if at >= 0:
		rec["kind"] = text.substr(at + 8, 2).strip_edges().to_int()
	at = text.find("\nfootprint = ")
	if at >= 0:
		var line := text.substr(at + 13, text.find("\n", at + 1) - at - 13)
		var cells: Array = []
		var rx := RegEx.create_from_string("Vector2i\\((-?\\d+), (-?\\d+)\\)")
		for m in rx.search_all(line):
			cells.append(Vector2i(m.get_string(1).to_int(), m.get_string(2).to_int()))
		if not cells.is_empty():
			rec["footprint"] = cells
	_cache[path] = rec
	return rec


static func blocks(path: String) -> bool:
	return int(info(path)["kind"]) != DECOR


## The cells a prop covers standing on `cell`, turned `yaw` radians (snapped to quarter turns, as footprints only turn that way).
static func cells_of(path: String, cell: Vector2i, yaw: float) -> Array[Vector2i]:
	var steps := posmod(roundi(yaw / (PI * 0.5)), 4)
	var out: Array[Vector2i] = []
	for c: Vector2i in info(path)["footprint"]:
		out.append(cell + turn(c, steps))
	return out


## A cell offset turned by quarter turns about +Y, the way Basis(Vector3.UP, steps * PI / 2) turns a point: (x, z) -> (z, -x).
static func turn(c: Vector2i, steps: int) -> Vector2i:
	var v := c
	for i in posmod(steps, 4):
		v = Vector2i(v.y, -v.x)
	return v
