class_name VoxelChunkView
extends Node3D
## One MeshInstance3D per chunk. Rebuilds only dirty chunks on VoxelWorld edits.
## Debug: F6 toggles chunk wireframe (or set debug_wireframe).
## Step 3c: set_clip_z(z) hides everything beyond local z (cross-section view, scripts/world/debug/overworld_slice.gd),
## clear_clip() restores the plain look.
## Step 7c: one ShaderMaterial (shaders/overworld_voxel_anim.gdshader) for every chunk: vertex colour, unshaded, the clip plane, and the water
## shimmer / waterfall flow / foam flicker of the faces the mesher tags in UV.x. set_animated(false) freezes it. No extra draw call.

const DEBUG_KEY := KEY_F6
const Cfg = preload("res://data/world/overworld_anim.gd")
const SHADER_PATH := "res://shaders/overworld_voxel_anim.gdshader"
const NO_CLIP := 1.0e9

var world: VoxelWorld
var mesher := VoxelChunkMesher.new()
var debug_wireframe := false:
	set(v):
		debug_wireframe = v
		if _wire_root:
			_wire_root.visible = v

var _chunks: Dictionary = {}  # Vector2i -> MeshInstance3D
var _dirty: Dictionary = {}   # Vector2i -> true
var _material: ShaderMaterial
var animated := true:
	set(v):
		animated = v
		if _material:
			_material.set_shader_parameter("anim_on", 1.0 if v else 0.0)
var _clipped := false
var _wire_root: Node3D


## `prebuilt` = build_jobs() result made earlier (on a build thread): its geometry is used instead of meshing again. {} = mesh now.
func setup(p_world: VoxelWorld, prebuilt: Dictionary = {}) -> void:
	world = p_world
	_material = _make_material()
	animated = Cfg.ENABLED
	_wire_root = Node3D.new()
	_wire_root.name = "ChunkWire"
	_wire_root.visible = debug_wireframe
	add_child(_wire_root)
	world.voxel_changed.connect(_on_voxel_changed)
	if prebuilt.is_empty():
		rebuild_all()
	else:
		apply_jobs(prebuilt)


## Cross-section: fragments with local z beyond `z` are discarded. Chunk meshes are in this node's local space (voxel * VOXEL_SIZE).
func set_clip_z(z: float) -> void:
	_clipped = true
	_material.set_shader_parameter("clip_z", z)


func clear_clip() -> void:
	_clipped = false
	_material.set_shader_parameter("clip_z", NO_CLIP)


## true while a cross-section clip is set.
func is_clipped() -> bool:
	return _clipped


## Step 7c: water / waterfall / foam animation on (true) or frozen (false).
func set_animated(on: bool) -> void:
	animated = on


## Step 7c: number of chunk meshes whose surface carries animated faces (UV array present), and the animated vertex count.
func anim_stats() -> Dictionary:
	var chunks := 0
	var verts := 0
	for inst: MeshInstance3D in _chunks.values():
		if inst.mesh == null or inst.mesh.get_surface_count() == 0:
			continue
		var arr := inst.mesh.surface_get_arrays(0)
		var uv: Variant = arr[Mesh.ARRAY_TEX_UV]
		if uv == null or (uv as PackedVector2Array).is_empty():
			continue
		chunks += 1
		for v in (uv as PackedVector2Array):
			if v.x > 0.5:
				verts += 1
	return {"chunks": chunks, "verts": verts, "draw_calls": _chunks.size()}


func _make_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADER_PATH) as Shader
	m.set_shader_parameter("clip_z", NO_CLIP)
	m.set_shader_parameter("voxel", OverworldVoxel.VOXEL_SIZE)
	m.set_shader_parameter("wave_speed", Cfg.WAVE_SPEED)
	m.set_shader_parameter("wave_amp", Cfg.WAVE_AMP)
	m.set_shader_parameter("sparkle_rate", Cfg.SPARKLE_RATE)
	m.set_shader_parameter("sparkle_density", Cfg.SPARKLE_DENSITY)
	m.set_shader_parameter("sparkle_mix", Cfg.SPARKLE_MIX)
	m.set_shader_parameter("fall_speed", Cfg.FALL_SPEED)
	m.set_shader_parameter("fall_period", Cfg.FALL_PERIOD)
	m.set_shader_parameter("fall_duty", Cfg.FALL_DUTY)
	m.set_shader_parameter("fall_amp", Cfg.FALL_AMP)
	m.set_shader_parameter("foam_rate", Cfg.FOAM_RATE)
	m.set_shader_parameter("foam_dip", Cfg.FOAM_DIP)
	if preload("res://scripts/battle/stage_3d.gd").WATERCOLOR:
		m.set_shader_parameter("wash_grass", true)
		m.set_shader_parameter("shadow_hue_mix", 0.0)   # the filter reads a material from its hue: a tinted side would turn into another material
	return m


## Every chunk: geometry on WorkerThreadPool threads (one mesher copy per chunk, the world is only read), meshes made on this thread in
## the old chunk order. Same meshes as rebuild_chunk one by one.
func rebuild_all() -> void:
	apply_jobs(build_jobs(world, mesher))


## Geometry of every chunk of `p_world` with copies of `p_mesher` on WorkerThreadPool threads. Any thread (no nodes, no RenderingServer).
## `report` (optional) = Callable(done, total), polled while the chunks are meshed. Returns {coords, jobs, ms} for apply_jobs.
static func build_jobs(p_world: VoxelWorld, p_mesher: VoxelChunkMesher, report: Callable = Callable()) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var counts := VoxelChunkMesher.chunk_counts(p_world)
	var coords: Array[Vector2i] = []
	var jobs: Array[VoxelChunkMesher] = []
	for cx in counts.x:
		for cz in counts.y:
			coords.append(Vector2i(cx, cz))
			jobs.append(p_mesher.copy_settings())
	var task := WorkerThreadPool.add_group_task(func(i: int) -> void: jobs[i].build_arrays(p_world, coords[i].x, coords[i].y), coords.size())
	if report.is_valid():
		while not WorkerThreadPool.is_group_task_completed(task):
			report.call(WorkerThreadPool.get_group_processed_element_count(task), coords.size())
			OS.delay_msec(30)
	WorkerThreadPool.wait_for_group_task_completion(task)
	return {"coords": coords, "jobs": jobs, "ms": (Time.get_ticks_usec() - t0) / 1000.0}


## Chunk meshes from build_jobs() geometry, in chunk order. Main thread.
func apply_jobs(built: Dictionary) -> void:
	var t0 := Time.get_ticks_usec()
	var coords: Array[Vector2i] = built["coords"]
	var jobs: Array[VoxelChunkMesher] = built["jobs"]
	var tris := 0
	for i in coords.size():
		_set_mesh(coords[i], VoxelChunkMesher.mesh_from(jobs[i].last_arrays))
		tris += jobs[i].last_triangles
		_ensure_wire(coords[i])
	print("voxel meshing: %d chunks, %d tris, geometry %.1f ms, meshes %.1f ms" % [coords.size(), tris, float(built["ms"]),
			(Time.get_ticks_usec() - t0) / 1000.0])


## Rebuilds exactly one chunk. Returns {chunk, triangles, ms}.
func rebuild_chunk(c: Vector2i, log: bool = true) -> Dictionary:
	_set_mesh(c, mesher.build(world, c.x, c.y))
	var stats := {"chunk": c, "triangles": mesher.last_triangles, "ms": mesher.last_ms}
	if log:
		print("chunk (%d,%d): %d tris, %.2f ms" % [c.x, c.y, stats["triangles"], stats["ms"]])
	return stats


func _set_mesh(c: Vector2i, mesh: ArrayMesh) -> void:
	var inst: MeshInstance3D = _chunks.get(c)
	if inst == null:
		inst = MeshInstance3D.new()
		inst.name = "Chunk_%d_%d" % [c.x, c.y]
		inst.material_override = _material
		add_child(inst)
		_chunks[c] = inst
	inst.mesh = mesh


func _on_voxel_changed(x: int, _y: int, z: int) -> void:
	var counts := VoxelChunkMesher.chunk_counts(world)
	for c in VoxelChunkMesher.chunks_touching(x, z):
		if c.x >= 0 and c.y >= 0 and c.x < counts.x and c.y < counts.y:
			_dirty[c] = true


func _process(_delta: float) -> void:
	if _dirty.is_empty():
		return
	var keys := _dirty.keys()
	keys.sort()
	_dirty.clear()
	for c: Vector2i in keys:
		rebuild_chunk(c)


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and not k.echo and k.keycode == DEBUG_KEY:
		debug_wireframe = not debug_wireframe


func _ensure_wire(c: Vector2i) -> void:
	var s := OverworldVoxel.VOXEL_SIZE
	var lo := Vector3(c.x * VoxelChunkMesher.CHUNK, 0, c.y * VoxelChunkMesher.CHUNK) * s
	var hi := Vector3(
		mini((c.x + 1) * VoxelChunkMesher.CHUNK, world.size_x), world.max_y,
		mini((c.y + 1) * VoxelChunkMesher.CHUNK, world.size_z)) * s
	var p := PackedVector3Array()
	for i in 8:
		p.append(Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z))
	var edges := [0, 1, 2, 3, 4, 5, 6, 7, 0, 2, 1, 3, 4, 6, 5, 7, 0, 4, 1, 5, 2, 6, 3, 7]
	var idx := PackedInt32Array(edges)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = p
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 0.9, 0.2)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	_wire_root.add_child(mi)
