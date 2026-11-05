extends Node3D
## Castle debug (CORE: a debug toggle per layer): the massif zone, the summit and every ward coloured by terrace layer, the castle elite
## footprints, the summit spines, the ward stairs and the ledge walks, as flat quads just over the terrain. No class_name (use preload).
## Reads the castle (scripts/world/overworld_castle.gd) and the terrain, changes nothing. Add as a child of the terrain node (terrain-space
## coordinates: cell (x, z) covers x +- 0.5, z +- 0.5, top at heights_vox * VOXEL_SIZE).
## Key (data/world/overworld_debug_config.gd): CASTLE_KEY cycles off -> plan (above) -> heights (C3: zone cells as a height ramp foot..summit,
## face segments highlighted) -> off; turning on prints the castle lines, the metrics and the validator lines.
const Config = preload("res://data/world/overworld_debug_config.gd")
const MODE_PLAN := 1
const MODE_HEIGHTS := 2
const MODE_WALL := 3              # C9 v4.1: bailey, outline, openings coloured by elite, routes bonfire -> opening -> ward
const MODES := 4

var terrain: Object
var castle = null
var paths = null
var enabled := false
var mode := 0
var _mesh: MeshInstance3D


func setup(p_terrain: Object, p_castle: RefCounted, p_paths: RefCounted = null) -> void:
	terrain = p_terrain
	castle = p_castle
	paths = p_paths
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh = MeshInstance3D.new()
	_mesh.name = "CastleOverlay"
	_mesh.material_override = mat
	_mesh.visible = false
	add_child(_mesh)
	if Config.CASTLE_START_ON:
		set_enabled(true)


func set_enabled(on: bool, p_mode := MODE_PLAN) -> void:
	enabled = on
	mode = p_mode if on else 0
	_mesh.visible = on
	if on:
		if mode == MODE_PLAN:
			_mesh.mesh = _build_mesh()
		elif mode == MODE_HEIGHTS:
			_mesh.mesh = _build_heights()
		else:
			_mesh.mesh = _build_wall()
		for line in castle.explain_all():
			print("[castle] ", line)
		print("[castle] ", castle.metrics_text())
		for line in castle.check():
			print("[castle] check: ", line)
		if mode == MODE_PLAN:
			print("castle legend: zone grey, summit red, terrace 1 orange, terrace 2 yellow, terrace 3 green, elite footprint white, spine cyan, ward stair blue, ledge walk purple")
		elif mode == MODE_HEIGHTS:
			print("castle legend: height ramp foot (dark) .. summit (light), face segments red (%d)" % castle.face_segments().size())
		else:
			print("castle legend: bailey faint, wall grey, gap dark, decor breach orange, openings + their routes one colour per Layer 1 elite")
			if castle.wall != null:
				print("[castle] ", castle.wall.explain())
				for line in castle.wall_check(paths):
					print("[castle] check: ", line)
	print("castle debug: ", ["off", "plan", "heights", "wall"][mode])


## C9 v4.1 view: the bailey, the outline by state, every opening and the routes bonfire -> Layer 1 elite in the opening's colour.
func _build_wall() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var w = castle.wall
	if w != null and w.ok:
		for p: Vector2i in w.region:
			_cell(verts, norms, cols, idx, p, Config.CASTLE_BAILEY_COLOR, 0.0)
		for p: Vector2i in w.ring_keys:
			var st: int = w.ring[p]
			var col: Color = Config.CASTLE_WALL_COLOR if st == w.ST_WALL else (Config.CASTLE_GAP_COLOR if st == w.ST_GAP else Config.CASTLE_DECOR_COLOR)
			_cell(verts, norms, cols, idx, p, col, 0.02)
		var elite_col := {}
		for k in w.openings.size():
			var o: Dictionary = w.openings[k]
			if int(o["elite"]) < 0:
				continue
			var col2: Color = Config.CASTLE_OPENING_COLORS[elite_col.size() % Config.CASTLE_OPENING_COLORS.size()]
			elite_col[int(o["elite"])] = col2
			for cell: Vector2i in o["cells"]:
				_cell(verts, norms, cols, idx, cell, col2, 0.05)
		if paths != null:
			for road in paths.roads:
				var to_id := int(road["to_id"])
				if not elite_col.has(to_id):
					continue
				var rc: Color = elite_col[to_id]
				rc.a = 0.55
				for wc: Vector2i in road["cells"]:
					_cell(verts, norms, cols, idx, wc - Vector2i(castle.x0, castle.z0), rc, 0.04)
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


## C3 view: every zone cell coloured by its height between the foot and the summit, every face segment's high cell red on top.
func _build_heights() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var nx: int = castle.nx
	var lo := float(castle.foot)
	var hi := float(castle.foot + castle.layer_rel[0])
	for i in nx * castle.nz:
		if castle.zone[i] == 1:
			var t := clampf((float(terrain.heights_vox[i]) - lo) / maxf(hi - lo, 1.0), 0.0, 1.0)
			_cell(verts, norms, cols, idx, Vector2i(i % nx, i / nx), Config.CASTLE_RAMP_LOW.lerp(Config.CASTLE_RAMP_HIGH, t), 0.0)
	var seen := {}
	for f: Vector4i in castle.face_segments():
		var c := Vector2i(f.x, f.y)
		if not seen.has(c):
			seen[c] = true
			_cell(verts, norms, cols, idx, c, Config.CASTLE_FACE_COLOR, 0.02)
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


func _build_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var nx: int = castle.nx
	# Layers drawn bottom to top: zone, wards, stairs, footprints (each a little higher, so the later one shows).
	for i in nx * castle.nz:
		if castle.zone[i] == 1:
			_cell(verts, norms, cols, idx, Vector2i(i % nx, i / nx), Config.CASTLE_ZONE_COLOR, 0.0)
	for w in castle.all_wards():
		var col: Color = Config.CASTLE_LAYER_COLORS[clampi(w.layer, 0, Config.CASTLE_LAYER_COLORS.size() - 1)]
		for c: Vector2i in w.cells:
			_cell(verts, norms, cols, idx, c, col, 0.01)
	for k in castle.spines.size():
		var col2: Color = Config.CASTLE_SPINE_COLOR if k < castle.base_spines else Config.CASTLE_STAIR_COLOR
		for c: Vector2i in castle.spines[k]:
			_cell(verts, norms, cols, idx, c, col2, 0.02)
	for w in castle.wards:
		for ledge: Array in w.ledges:
			for c: Vector2i in ledge:
				_cell(verts, norms, cols, idx, c, Config.CASTLE_LEDGE_COLOR, 0.025)
		if w.elite_id >= 0:
			for z in range(w.site.position.y, w.site.end.y):
				for x in range(w.site.position.x, w.site.end.x):
					_cell(verts, norms, cols, idx, Vector2i(x, z), Config.CASTLE_SITE_COLOR, 0.03)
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


## One index-space castle cell as a quad over its terrain top.
func _cell(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array, c: Vector2i, col: Color, lift: float) -> void:
	if not castle.in_grid(c):
		return
	var top := float(maxi(terrain.heights_vox[c.y * terrain.nx + c.x], 0)) * OverworldVoxel.VOXEL_SIZE + Config.CASTLE_DEBUG_LIFT + lift
	var cx := float(c.x + castle.x0)
	var cz := float(c.y + castle.z0)
	var vi := verts.size()
	verts.append(Vector3(cx - 0.5, top, cz - 0.5))
	verts.append(Vector3(cx + 0.5, top, cz - 0.5))
	verts.append(Vector3(cx + 0.5, top, cz + 0.5))
	verts.append(Vector3(cx - 0.5, top, cz + 0.5))
	for k in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Config.CASTLE_KEY:
		var nxt := (mode + 1) % MODES
		set_enabled(nxt != 0, nxt)
