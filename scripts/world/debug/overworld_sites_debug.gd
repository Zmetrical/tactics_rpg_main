extends Node3D
## Step 4a debug: score heatmap of one site type + every chosen site. No class_name (use preload). Reads the terrain and the sites result
## (scripts/world/overworld_sites.gd), changes nothing. Add as a child of the terrain node (terrain-space coordinates, cell (x, z) covers
## x +- 0.5, z +- 0.5, top at heights_vox * VOXEL_SIZE).
## Keys (data/world/overworld_debug_config.gd): F9 on / off, F10 next type (START, SHOP, CAMPFIRE, BATTLE, ELITE, BOSS).
## Step 4b: white ribbons = RunMap edges between the chosen sites (red = still crossing), drawn at pillar height; F9 also prints the re-picks.
## Heat: dark blue = lowest valid score of the type, yellow = highest, grey = a hard rule fails (water, cliff, rim). The heat is the type's
## base score; the per-node "near" term is not in it. Chosen sites: solid footprint in the type colour with a pillar; F9 prints the
## explanation of every site (terms, weights, rank, relaxation).
const Config = preload("res://data/world/overworld_debug_config.gd")
const Cfg = preload("res://data/world/overworld_sites.gd")

const HEAT_LIFT := 0.04
const SITE_LIFT := 0.09
const PILLAR_W := 0.08
const PILLAR_H := 1.2
const TYPE_COLORS := {
	"START": Color("ffffff"), "SHOP": Color("ffd23f"), "CAMPFIRE": Color("ff7a1a"), "RIVAL_CAMP": Color("4ad0ff"), "CASTLE_GATE": Color("555555"),
	"BATTLE": Color("e8453c"), "BATTLE_ROTUNDA": Color("e8453c"), "BATTLE_STAIRS": Color("e8453c"), "BATTLE_TEMPLE": Color("e8453c"), "BATTLE_TRUNK": Color("e8453c"), "BATTLE_CLIFF": Color("e8453c"), "BATTLE_ARCH": Color("e8453c"), "BATTLE_GATE": Color("e8453c"), "BATTLE_SCAFFOLD": Color("e8453c"), "BATTLE_TERRACE": Color("e8453c"), "BATTLE_FLOOD": Color("e8453c"), "BATTLE_CHAPEL": Color("e8453c"), "BATTLE_CRAG": Color("e8453c"), "BATTLE_HILL": Color("e8453c"), "BATTLE_GATEHOUSE": Color("e8453c"), "BATTLE_HALL": Color("e8453c"), "ELITE": Color("b04cff"), "ELITE_PASS": Color("b04cff"), "ELITE_CAVE": Color("b04cff"), "ELITE_FORT": Color("b04cff"), "BOSS": Color("111111"),
}
const EDGE_LIFT := 1.25
const EDGE_W := 0.05
const EDGE_OK := Color(1.0, 1.0, 1.0, 0.9)
const EDGE_BAD := Color(1.0, 0.1, 0.1, 1.0)
const SHOWN_TYPES: Array[String] = ["START", "SHOP", "CAMPFIRE", "BATTLE", "ELITE", "BOSS"]

var terrain: Object
var sites = null
var enabled := false
var type_index := 1
var build_ms := 0.0
var _builder := Callable()
var _heat: MeshInstance3D
var _chosen: MeshInstance3D
var _mat: StandardMaterial3D


## `builder` = Callable() -> sites result; called once, on the first show (or at once when `build_now`).
func setup(p_terrain: Object, p_builder: Callable, build_now := false) -> void:
	terrain = p_terrain
	_builder = p_builder
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_heat = MeshInstance3D.new()
	_heat.name = "SiteHeat"
	_heat.material_override = _mat
	_heat.visible = false
	add_child(_heat)
	_chosen = MeshInstance3D.new()
	_chosen.name = "SiteChosen"
	_chosen.material_override = _mat
	_chosen.visible = false
	add_child(_chosen)
	if build_now or Config.SITES_START_ON:
		_ensure_sites()
	if Config.SITES_START_ON:
		set_enabled(true)


func set_enabled(on: bool) -> void:
	if on and not _ensure_sites():
		return
	enabled = on
	_heat.visible = on
	_chosen.visible = on
	if on:
		_rebuild()
		for line in sites.explain_all():
			print("[sites] ", line)
	print("sites debug: %s%s" % ["on" if on else "off", ", heat " + SHOWN_TYPES[type_index] if on else ""])


func cycle_type() -> void:
	type_index = (type_index + 1) % SHOWN_TYPES.size()
	if enabled:
		_rebuild()
		var r: Vector2 = sites.heat_range(SHOWN_TYPES[type_index])
		print("sites debug: heat %s, valid score %.2f .. %.2f" % [SHOWN_TYPES[type_index], r.x, r.y])


func _ensure_sites() -> bool:
	if sites == null and _builder.is_valid():
		var t0 := Time.get_ticks_usec()
		sites = _builder.call()
		build_ms = (Time.get_ticks_usec() - t0) / 1000.0
		print("sites: %d placed, %d failed, %.1f ms" % [sites.sites.size(), sites.failed.size(), build_ms])
	return sites != null


func _rebuild() -> void:
	_heat.mesh = _heat_mesh(SHOWN_TYPES[type_index])
	_chosen.mesh = _chosen_mesh()


func _top(ix: int, iz: int) -> float:
	return float(terrain.heights_vox[iz * terrain.nx + ix]) * OverworldVoxel.VOXEL_SIZE


func _heat_mesh(type_key: String) -> ArrayMesh:
	var nx: int = terrain.nx
	var nz: int = terrain.nz
	var score: PackedFloat32Array = sites.heat(type_key)
	var r: Vector2 = sites.heat_range(type_key)
	var span := maxf(r.y - r.x, 0.0001)
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if terrain.land[i] == 0 or terrain.heights_vox[i] < 0:
				continue
			var c := Color(0.5, 0.5, 0.55, 0.35)
			if score[i] > -1.0e8:
				c = _ramp((score[i] - r.x) / span)
			_quad(verts, norms, cols, idx, float(terrain.x0 + ix), float(terrain.z0 + iz), 0.5, _top(ix, iz) + HEAT_LIFT, c)
	return _mesh(verts, norms, cols, idx)


func _chosen_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var ids: Array = sites.sites.keys()
	ids.sort()
	for id in ids:
		var s = sites.sites[id]
		var col: Color = TYPE_COLORS[s.type_key]
		var top := 0.0
		for z in range(s.rect.position.y, s.rect.end.y):
			for x in range(s.rect.position.x, s.rect.end.x):
				top = maxf(top, _top(x - terrain.x0, z - terrain.z0))
		for z in range(s.rect.position.y, s.rect.end.y):
			for x in range(s.rect.position.x, s.rect.end.x):
				_quad(verts, norms, cols, idx, float(x), float(z), 0.5, top + SITE_LIFT, Color(col, 0.85))
		var c := s.centre as Vector2
		_box(verts, norms, cols, idx, Vector3(c.x, top + SITE_LIFT + PILLAR_H * 0.5, c.y), Vector3(PILLAR_W, PILLAR_H * 0.5, PILLAR_W), col)
	# Step 4b: RunMap edges (+ START -> layer 0) as straight ribbons between the footprint centres; any edge still crossing another is red.
	var bad := {}
	for p in sites.crossings:
		bad[p[0]] = true
		bad[p[1]] = true
	for e: Vector2i in sites.edges:
		if not (sites.sites.has(e.x) and sites.sites.has(e.y)):
			continue
		_ribbon(verts, norms, cols, idx, sites.sites[e.x].centre, sites.sites[e.y].centre, EDGE_BAD if bad.has(e) else EDGE_OK)
	return _mesh(verts, norms, cols, idx)


## Flat ribbon from centre `a` to centre `b` (terrain-space x, z), at the pillar top height.
func _ribbon(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array, a: Vector2, b: Vector2, col: Color) -> void:
	var top := 0.0
	for v in [a, b]:
		top = maxf(top, _top(clampi(roundi(v.x) - terrain.x0, 0, terrain.nx - 1), clampi(roundi(v.y) - terrain.z0, 0, terrain.nz - 1)))
	var y := top + EDGE_LIFT
	var d := (b - a)
	if d.length() < 0.001:
		return
	var n := Vector2(-d.y, d.x).normalized() * EDGE_W
	var vi := verts.size()
	verts.append(Vector3(a.x - n.x, y, a.y - n.y))
	verts.append(Vector3(a.x + n.x, y, a.y + n.y))
	verts.append(Vector3(b.x + n.x, y, b.y + n.y))
	verts.append(Vector3(b.x - n.x, y, b.y - n.y))
	for k in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])


## Dark blue -> teal -> yellow.
static func _ramp(t: float) -> Color:
	var u := clampf(t, 0.0, 1.0)
	if u < 0.5:
		return Color(0.10, 0.12, 0.45, 0.6).lerp(Color(0.10, 0.65, 0.60, 0.6), u * 2.0)
	return Color(0.10, 0.65, 0.60, 0.6).lerp(Color(1.0, 0.92, 0.15, 0.6), (u - 0.5) * 2.0)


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


static func _box(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array,
		c: Vector3, h: Vector3, col: Color) -> void:
	var corners := [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(-1, 1, 1)]
	var faces := [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]
	for f in faces:
		var vi := verts.size()
		for k in f:
			verts.append(c + (corners[k] as Vector3) * h)
			norms.append(Vector3.UP)
			cols.append(col)
		idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])


static func _mesh(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array) -> ArrayMesh:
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


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Config.SITES_KEY:
		set_enabled(not enabled)
	elif k.keycode == Config.SITES_TYPE_KEY:
		if not enabled:
			set_enabled(true)
		cycle_type()
