extends Node3D
## Step 5a debug: every routed path coloured by class (ROAD orange, TRAIL cyan), bridge cells white, long-rise cells (rise above
## MAX_STAIR_RISE, kind LONG) magenta, edges that fell back to the old corridor red. No class_name (use preload). Reads the terrain and
## the paths result (scripts/world/overworld_paths.gd), changes nothing. Add as a child of the terrain node (terrain-space coordinates:
## cell (x, z) covers x +- 0.5, z +- 0.5, top at heights_vox * VOXEL_SIZE).
## Step 5c-3 layers: stair steps (KIND_STAIR) yellow, bridge white, ford green, long rise magenta, cells with tunnel columns purple (drawn on top of
## the roof). Legend printed when turned on.
## Key (data/world/overworld_debug_config.gd): PATHS_KEY on / off; turning on prints the A* line of every edge (class, cost, ms).
const Config = preload("res://data/world/overworld_debug_config.gd")
const Cfg = preload("res://data/world/overworld_paths.gd")
const Paths = preload("res://scripts/world/overworld_paths.gd")
const BridgeCfg = preload("res://data/world/overworld_bridges.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")

var terrain: Object
var paths = null
var bridges = null            # step 5c-1: OverworldBridges (null = bridge cells drawn at the water height)
var enabled := false
var _mesh: MeshInstance3D


func setup(p_terrain: Object, p_paths: Object, p_bridges: Object = null) -> void:
	terrain = p_terrain
	paths = p_paths
	bridges = p_bridges
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh = MeshInstance3D.new()
	_mesh.name = "PathsOverlay"
	_mesh.material_override = mat
	_mesh.visible = false
	add_child(_mesh)
	if Config.PATHS_START_ON:
		set_enabled(true)


func set_enabled(on: bool) -> void:
	enabled = on
	_mesh.visible = on
	if on:
		_mesh.mesh = _build_mesh()
		for line in paths.explain_all():
			print("[paths] ", line)
		if bridges != null:
			for line in bridges.explain_all():
				print("[bridges] ", line)
		print("paths legend: road orange, trail cyan, stair yellow, bridge white, ford green, long rise magenta, tunnel purple, fallback red")
	print("paths debug: ", "on" if on else "off")


func _build_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var tunnel_cells := _tunnel_cells()
	# Trails first, roads after: a cell shared by both shows the road. Later quads sit slightly higher.
	for pass_cls in [Paths.CLASS_TRAIL, Paths.CLASS_ROAD]:
		for r in paths.roads:
			if int(r["class"]) != pass_cls:
				continue
			var cells: Array[Vector2i] = r["cells"]
			var kinds: PackedByteArray = r["kinds"]
			var base: Color = Cfg.ROAD_COLOR if pass_cls == Paths.CLASS_ROAD else Cfg.TRAIL_COLOR
			for i in cells.size():
				var c: Vector2i = cells[i]
				var ix: int = c.x - terrain.x0
				var iz: int = c.y - terrain.z0
				if ix < 0 or iz < 0 or ix >= terrain.nx or iz >= terrain.nz:
					continue
				var col := base
				if bool(r["fallback"]):
					col = Cfg.FALLBACK_COLOR
				elif kinds[i] == Paths.KIND_BRIDGE:
					col = BridgeCfg.DEBUG_FORD_COLOR if pass_cls == Paths.CLASS_TRAIL else BridgeCfg.DEBUG_BRIDGE_COLOR
				elif kinds[i] == Paths.KIND_LONG:
					col = Cfg.LONG_COLOR
				elif kinds[i] == Paths.KIND_STAIR:
					col = Cfg.STAIR_COLOR
				if tunnel_cells.has(c) and not bool(r["fallback"]):
					col = Cfg.TUNNEL_COLOR
				var top := float(maxi(terrain.heights_vox[iz * terrain.nx + ix], 0)) * OverworldVoxel.VOXEL_SIZE
				if bridges != null and kinds[i] == Paths.KIND_BRIDGE and bridges.floor_at(c) >= 0:
					top = float(bridges.floor_at(c)) * OverworldVoxel.VOXEL_SIZE
				var lift: float = Cfg.DEBUG_LIFT + (0.01 if pass_cls == Paths.CLASS_ROAD else 0.0)
				_quad(verts, norms, cols, idx, float(c.x), float(c.y), 0.5, top + lift, col)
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


## Cells with at least one tunnel column in the path plan (terrain meta "path_plan").
@warning_ignore("integer_division")
func _tunnel_cells() -> Dictionary:
	var out := {}
	if not terrain.has_meta("path_plan"):
		return out
	var plan: RefCounted = terrain.get_meta("path_plan")
	var cv: int = plan.cell_vox
	var stride: int = PathVoxScript.STRIDE
	var cols: PackedInt32Array = plan.cols
	for k in range(0, cols.size(), stride):
		if cols[k + 6] == 1:
			out[Vector2i(cols[k] / cv + terrain.x0, cols[k + 1] / cv + terrain.z0)] = true
	return out


static func _quad(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array,
		cx: float, cz: float, half: float, y: float, col: Color) -> void:
	var vi := verts.size()
	verts.append(Vector3(cx - half, y, cz - half))
	verts.append(Vector3(cx + half, y, cz - half))
	verts.append(Vector3(cx + half, y, cz + half))
	verts.append(Vector3(cx - half, y, cz + half))
	for k in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Config.PATHS_KEY:
		set_enabled(not enabled)
