extends RefCounted
## Path preview: a dotted line of small blue cubes along a route between rooms, evenly spaced. No class_name (use preload). One
## MultiMeshInstance3D per preview, flat unshaded colour, no collision. Shown by run_map_view only while the cursor is over a room or a road.
## Input is the walk polyline (run_map_view._route_points, token height included), the lift to take off it, and the footprints in cells of
## the rooms on the route: dots inside a footprint are left out, the preview only covers the way between the rooms.

const DOT_COLOR := Color("#3d8bff")
const DOT_SIZE := 0.14           # cube edge, world units (a cell is 1.0)
const DOT_SPACING := 0.9         # distance between dots along the path; big on purpose, a few dots are enough
const DOT_LIFT := 0.03           # over the floor


## `pts` = polyline (world, token height), `lift` = TOKEN_LIFT to subtract, `rects` = footprints in cells (Rect2i) to keep free of dots.
static func build(pts: Array[Vector3], lift: float, rects: Array[Rect2i]) -> MultiMeshInstance3D:
	var xforms: Array[Transform3D] = []
	var half := DOT_SIZE * 0.5
	var carry := 0.0   # distance into the next segment of the next dot: one even lattice along the whole polyline
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var seg := b - a
		var seg_len := seg.length()
		if seg_len < 0.0001:
			continue
		var t := carry
		while t <= seg_len:
			var p := a + seg * (t / seg_len)
			if not _in_any(p, rects):
				xforms.append(Transform3D(Basis.from_scale(Vector3.ONE * DOT_SIZE), Vector3(p.x, p.y - lift + half + DOT_LIFT, p.z)))
			t += DOT_SPACING
		carry = t - seg_len
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = DOT_COLOR
	mat.disable_receive_shadows = true
	box.material = mat
	mm.mesh = box
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = "PathDots"
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static func _in_any(p: Vector3, rects: Array[Rect2i]) -> bool:
	for r in rects:
		if Rect2(Vector2(r.position) - Vector2(0.5, 0.5), Vector2(r.size)).has_point(Vector2(p.x, p.z)):
			return true
	return false
