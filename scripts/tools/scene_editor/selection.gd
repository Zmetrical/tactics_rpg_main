extends Node3D
## The Select tool's eyes: which model is under the mouse (by its own boxes, not its tile, so a tall tower is picked by its
## flag), what to call it, and a see-through paint over the ones selected.

const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const PAINT := Color(0.05, 0.25, 0.9, 0.55)

var _shapes := {}              # prop scene path -> {label, boxes: [[Transform3D, AABB]]}
var _paint: StandardMaterial3D


## What a prop scene looks like: its name for the list and the boxes of its meshes, in the prop's own space.
## No boxes: an unseen blocker.
func shape(path: String) -> Dictionary:
	if _shapes.has(path):
		return _shapes[path]
	var out := {"label": path.get_file().get_basename(), "boxes": []}
	var packed := load(path) as PackedScene
	if packed != null:
		var prop := packed.instantiate() as Node3D
		add_child(prop)
		var pieces: Variant = prop.get(&"pieces")
		if String(out["label"]).begins_with("map_scatter"):
			out["label"] = "ground plants"
		elif pieces is Array and not (pieces as Array).is_empty() and String(pieces[0][0]).ends_with(".gltf"):
			out["label"] = String(pieces[0][0]).get_file().get_basename()
		var back := prop.global_transform.affine_inverse()
		for n in prop.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh != null and mi.is_visible_in_tree() and mi.layers == 1:
				(out["boxes"] as Array).append([back * mi.global_transform, mi.get_aabb()])
		prop.free()
	_shapes[path] = out
	return out


func is_seen(path: String) -> bool:
	return not (shape(path)["boxes"] as Array).is_empty()


## Where a document prop stands, as the stage draws it.
static func place(doc, p: Dictionary) -> Transform3D:
	var basis := Basis(Vector3.UP, float(p["yaw"])).scaled(Vector3.ONE * float(p.get("scale", 1.0)))
	return Transform3D(basis, Vector3(float(p["x"]), doc.level(doc.prop_cell(p)) * Stage3D.STEP, float(p["z"])))


## Index of the nearest prop the ray meets, or -1.
func pick(doc, from: Vector3, dir: Vector3) -> int:
	var best := -1
	var near := INF
	for i in doc.props.size():
		var at := place(doc, doc.props[i])
		for box: Array in shape(doc.props[i]["scene"])["boxes"]:
			var world: Transform3D = at * (box[0] as Transform3D)
			var back := world.affine_inverse()
			var hit: Variant = (box[1] as AABB).intersects_ray(back * from, back.basis * dir)
			if hit == null:
				continue
			var far := ((world * (hit as Vector3)) - from).dot(dir)
			if far < near:
				near = far
				best = i
	return best


## Paints the given document props, through whatever stands in front of them; nothing clears it.
func highlight(doc, indices: Array) -> void:
	for child in get_children():
		child.free()
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_paint.albedo_color = PAINT
		_paint.no_depth_test = true
	for i: int in indices:
		var packed := load(doc.props[i]["scene"]) as PackedScene
		if packed == null:
			continue
		var prop := packed.instantiate() as Node3D
		add_child(prop)
		prop.transform = place(doc, doc.props[i])
		for n in prop.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.layers != 1:
				mi.visible = false
			else:
				mi.material_override = _paint
