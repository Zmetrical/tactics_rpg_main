extends SceneTree
## Measures every model of tools/synty_resolved.json after Godot imported it: width / depth in tiles at its manifest height, surfaces,
## triangles (best LOD only). Writes tools/synty_bounds.json for tools/make_scenes.py (footprints of `box` props, plot
## sizes for buildings). Run after tools/import_synty.py and a Godot import:
##   godot --headless -s res://scripts/tools/synty_measure.gd
const Prop = preload("res://scripts/explore/synty_prop.gd")

const RESOLVED := "res://tools/synty_resolved.json"
const BOUNDS := "res://tools/synty_bounds.json"


func _initialize() -> void:
	var resolved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RESOLVED))["models"]
	var out := {}
	var keys: Array = resolved.keys()
	keys.sort()
	var bad := 0
	for kind: String in keys:
		var rec: Dictionary = resolved[kind]
		var ps := load(String(rec["model"])) as PackedScene
		if ps == null:
			print("NOT IMPORTED %s: %s" % [kind, rec["model"]])
			bad += 1
			continue
		var inst := ps.instantiate() as Node3D
		Prop.strip_lods(inst)
		var box: AABB = Prop.bounds(inst)
		var above: float = Prop.standing_height(box)
		var k: float = float(rec["scale"]) if rec.has("scale") else float(rec["height"]) / maxf(above, 0.0001)
		var surfaces := 0
		var tris := 0
		for mi in inst.find_children("*", "MeshInstance3D", true, false):
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			if mesh == null:
				continue
			tris += mesh.get_faces().size() / 3
			for s in mesh.get_surface_count():
				surfaces += 1
		inst.free()
		out[kind] = {"w": snappedf(box.size.x * k, 0.01), "d": snappedf(box.size.z * k, 0.01), "h": snappedf(above * k, 0.01), "metres": snappedf(above, 0.01),
				"tris": tris, "surfaces": surfaces}
		print("%-18s %5.1f x %4.1f tiles, %5.1f m tall, %6d tris, %2d surfaces" % [kind, box.size.x * k, box.size.z * k, above, tris, surfaces])
	var f := FileAccess.open(BOUNDS, FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " ", true))
	print("synty measure: %d models, %d not imported" % [out.size(), bad])
	quit(1 if bad > 0 else 0)
