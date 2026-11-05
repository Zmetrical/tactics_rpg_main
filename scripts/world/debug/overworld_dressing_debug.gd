extends Node3D
## Step 7b debug: DressingDebug under the decor node (terrain-space coordinates, identity transform). No class_name (use preload). Read-only.
## Key (data/world/overworld_dressing.gd DEBUG_KEY) cycles: 0 props shown, 1 props hidden, 2 props + exclusion map. The map colours every cell that
## keeps props away by reason (water blue, path orange, bridge white, footprint magenta, stamp yellow, steep red, grid edge grey), clearings
## and camps green, lips cyan. Turning the map on prints the legend and the plan report (instance counts, draw calls, tree cover per group).
const Cfg = preload("res://data/world/overworld_dressing.gd")
const Dressing = preload("res://scripts/world/overworld_dressing.gd")

var mode := 0
var _decor: Node3D
var _dressing: Node3D
var _plan = null
var _overlay: MeshInstance3D


func setup(decor: Node3D) -> void:
	_decor = decor
	_dressing = decor.get_node_or_null("Dressing")
	if _dressing == null or not _dressing.has_meta("dressing_plan"):
		return
	_plan = _dressing.get_meta("dressing_plan")
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_overlay = MeshInstance3D.new()
	_overlay.name = "ExclusionMap"
	_overlay.material_override = mat
	_overlay.visible = false
	add_child(_overlay)


func set_mode(m: int) -> void:
	if _plan == null:
		return
	mode = posmod(m, 3)
	_dressing.visible = mode != 1
	_overlay.visible = mode == 2
	if mode == 2:
		_overlay.mesh = _build_mesh()
		print("dressing legend: water blue, path orange, bridge white, footprint magenta, stamp yellow, steep red, grid edge grey, clearing green, lip cyan")
		for line in _plan.explain():
			print("[dressing] ", line)
	print("dressing debug: ", ["props", "props hidden", "props + exclusion map"][mode])


func _build_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var p = _plan
	for iz in p.nz:
		for ix in p.nx:
			var i: int = iz * p.nx + ix
			if p.group[i] == 255:
				continue
			var col := Color(0, 0, 0, 0)
			var reason: int = p.block[i]
			if reason != 0:
				col = Cfg.REASON_COLORS.get(reason, Color(1, 0, 1, 0.5))
			elif p.clear[i] == 1:
				col = Cfg.CLEAR_COLOR
			elif p.lip[i] == 1:
				col = Cfg.LIP_COLOR
			if col.a == 0.0:
				continue
			var top: float = float(p.heights[i]) * OverworldVoxel.VOXEL_SIZE + Cfg.DEBUG_LIFT
			_quad(verts, norms, cols, idx, float(p.x0 + ix), float(p.z0 + iz), top, col)
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## One flat quad covering the cell (cx, cz), 0.45 cells to each side, at height y.
func _quad(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array, cx: float, cz: float,
		y: float, col: Color) -> void:
	var k := verts.size()
	var h := 0.45
	verts.append(Vector3(cx - h, y, cz - h))
	verts.append(Vector3(cx + h, y, cz - h))
	verts.append(Vector3(cx + h, y, cz + h))
	verts.append(Vector3(cx - h, y, cz + h))
	for q in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array(PackedInt32Array([k, k + 1, k + 2, k, k + 2, k + 3]))


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Cfg.DEBUG_KEY:
		set_mode(mode + 1)
