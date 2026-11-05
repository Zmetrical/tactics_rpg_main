extends Node
## Run as a scene (autoloads needed): godot --headless --path . res://scripts/tests/scene_audit.tscn
## Counts, across every exploration room, which scene opportunities and burnable props really exist. Never touches the run save.
## Also checks that a burnable prop's model stands on one of its own cells, which is how Stage3D.hide_props_at finds it.
const Battlefield = preload("res://scripts/battle/battlefield.gd")
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")

func _ready() -> void:
	var rooms: Array[String] = []
	_collect("res://scenes/explore/room", rooms)
	var ops := {}
	var burnable := {}
	var none := 0
	var mismatch := 0
	var empty_op_cells := 0
	for path in rooms:
		var scene := (load(path) as PackedScene).instantiate()
		var records: Array = MapLoader._collect_grid_props(scene)
		var op := Opportunities.find(records)
		if op.is_empty():
			none += 1
		else:
			ops[op["op"]] = int(ops.get(op["op"], 0)) + 1
		var i := 0
		for child in scene.get_children():
			if not MapLoader._is_grid_prop(child):
				continue
			var rec: Dictionary = records[i]
			i += 1
			var mat := Battlefield.material_of(String(rec["scene_path"]))
			if mat != &"":
				burnable[mat] = int(burnable.get(mat, 0)) + 1
				var at := Vector2i(roundi(child.position.x), roundi(child.position.z))
				if not (rec["cells"] as Array).has(at) and not (rec["cells"] as Array).is_empty():
					mismatch += 1
			if Opportunities.op_for(String(rec["scene_path"])) != &"" and (rec["cells"] as Array).is_empty():
				empty_op_cells += 1
		scene.free()
	print("AUDIT rooms %d, no opportunity %d" % [rooms.size(), none])
	print("AUDIT opportunities %s" % ops)
	print("AUDIT burnable grid props %s" % burnable)
	print("AUDIT props whose model is off their cells %d, opportunity props with no cells %d" % [mismatch, empty_op_cells])
	get_tree().quit()

func _collect(dir: String, out: Array[String]) -> void:
	for d in DirAccess.get_directories_at(dir):
		_collect(dir + "/" + d, out)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn"):
			out.append(dir + "/" + f)
