extends RefCounted
## Stamps for the scene editor: a group of props in its own coordinates, with the cells it levels.
## stories.json is written by tools/make_scenes.py (ONLY=stamps) from the builder's own story layouts; never edit it by hand.
## The owner's stamps are saved one file each under own/, from a selection in the editor.
## A stamp: {name, group, region, title, props: [{scene, x, z, yaw (degrees)}], pad: [[x, z]], file}.

const DIR := "res://data/explore/stamps"
const STORIES := DIR + "/stories.json"
const OWN_DIR := DIR + "/own"

var stamps: Array[Dictionary] = []


func load_all() -> void:
	stamps.clear()
	_read(STORIES)
	if DirAccess.dir_exists_absolute(OWN_DIR):
		var files := DirAccess.get_files_at(OWN_DIR)
		files.sort()
		for f in files:
			if f.ends_with(".json"):
				_read(OWN_DIR.path_join(f))


func _read(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and data.has("stamps"):
		for s: Dictionary in data["stamps"]:
			s["file"] = path
			stamps.append(s)


## Saves props (cell-relative to `anchor`) as a stamp of the owner's. Returns the file, or "" when it could not be written.
func save_own(name: String, props: Array, anchor: Vector2i, pad: Array) -> String:
	var clean := name.strip_edges().to_snake_case().validate_filename()
	if clean.is_empty():
		return ""
	var rows: Array = []
	for p: Dictionary in props:
		rows.append({"scene": p["scene"], "x": snappedf(float(p["x"]) - anchor.x, 0.001), "z": snappedf(float(p["z"]) - anchor.y, 0.001),
				"yaw": snappedf(rad_to_deg(float(p["yaw"])), 0.1)})
	var pad_rows: Array = []
	for c: Vector2i in pad:
		pad_rows.append([c.x - anchor.x, c.y - anchor.y])
	var stamp := {"name": clean, "group": "My stamps", "region": "", "title": name.strip_edges(), "props": rows, "pad": pad_rows}
	DirAccess.make_dir_recursive_absolute(OWN_DIR)
	var path := OWN_DIR.path_join(clean + ".json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(JSON.stringify({"stamps": [stamp]}, " "))
	f.close()
	load_all()
	return path
