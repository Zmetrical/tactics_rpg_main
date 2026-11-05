extends Node3D
## Step 5c-4: see-through path floor for stairs / tunnels hidden behind land. No class_name (use preload). Reads the voxel path plan (terrain meta
## "path_plan"), changes nothing. Child of the terrain node (terrain-space coordinates, like the ribbons): voxel (vx, vz) covers
## x0 - 0.5 + vx * VOXEL_SIZE .. + VOXEL_SIZE. Drawn columns: every plan column with at least Cfg.GHOST_MIN_CUT voxels of ground over its floor or a
## tunnel flag. Runs of equal floor along z become one quad. The material ignores depth (drawn over land), unshaded, alpha Cfg.GHOST_ALPHA.
## Key Cfg.GHOST_KEY toggles it.
const Cfg = preload("res://data/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")

var enabled := false
var quad_count := 0
var _mesh: MeshInstance3D


func setup(terrain: Object) -> void:
	_mesh = MeshInstance3D.new()
	_mesh.name = "PathGhost"
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.render_priority = 20
	mat.disable_receive_shadows = true
	_mesh.material_override = mat
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	if terrain.has_meta("path_plan"):
		_mesh.mesh = _build(terrain.get_meta("path_plan"), int(terrain.x0), int(terrain.z0))
	set_enabled(Cfg.GHOST_ENABLED)


func set_enabled(on: bool) -> void:
	enabled = on
	_mesh.visible = on


func _build(plan: RefCounted, x0: int, z0: int) -> ArrayMesh:
	var cols: PackedInt32Array = plan.cols
	var stride: int = PathVoxScript.STRIDE
	var vs := OverworldVoxel.VOXEL_SIZE
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var colors := PackedColorArray()
	var n := cols.size()
	var i := 0
	while i < n:
		if not _drawn(cols, i):
			i += stride
			continue
		var j := i
		while j + stride < n and _drawn(cols, j + stride) and cols[j + stride] == cols[i] and cols[j + stride + 1] == cols[j + 1] + 1 \
				and cols[j + stride + 2] == cols[i + 2] and cols[j + stride + 5] == cols[i + 5]:
			j += stride
		var road := cols[i + 3] == OverworldVoxel.ROAD
		var col: Color = Cfg.ROAD_TOP_COLOR if road else Cfg.TRAIL_TOP_COLOR
		col = col.darkened(0.1)
		col.a = Cfg.GHOST_ALPHA
		var xa := float(x0) - 0.5 + float(cols[i]) * vs
		var xb := xa + vs
		var za := float(z0) - 0.5 + float(cols[i + 1]) * vs
		var zb := float(z0) - 0.5 + float(cols[j + 1] + 1) * vs
		var y := float(cols[i + 2]) * vs + Cfg.GHOST_LIFT
		var va := Vector3(xa, y, za)
		var vb := Vector3(xb, y, za)
		var vc := Vector3(xb, y, zb)
		var vd := Vector3(xa, y, zb)
		for v in [va, vb, vc, va, vc, vd]:
			verts.append(v)
			norms.append(Vector3.UP)
			colors.append(col)
		quad_count += 1
		i = j + stride
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Column at index i (start of its STRIDE ints) is drawn: tunnel, or enough ground over the floor.
static func _drawn(cols: PackedInt32Array, i: int) -> bool:
	return cols[i + 6] == 1 or cols[i + 4] - cols[i + 2] >= Cfg.GHOST_MIN_CUT


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Cfg.GHOST_KEY:
		set_enabled(not enabled)
		print("path ghost: ", "on" if enabled else "off", " (", quad_count, " quads)")
