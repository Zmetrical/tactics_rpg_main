extends Node3D
## Fog + roads F3: one small stone stud per road segment point (overworld_road_segments.gd), NOT stamped into the voxel terrain: one
## MultiMeshInstance3D, one instance per point (END points get none, the room is their marker). TURN / forced points are wider and darker.
## Hidden = instance scale 0; pop() = scale 0 -> MARKER_POP_OVERSHOOT -> 1 over MARKER_POP_TIME plus a small dust puff. Stair points are narrow
## so they sit on one step. Cfg.SEG_DEBUG_KEY: dots coloured by kind (TURN red, forced blue, SPACE white) + the simplified polylines.
## No class_name (use preload).
const Cfg = preload("res://data/world/overworld_fog_cfg.gd")
const Segs = preload("res://scripts/world/overworld_road_segments.gd")

var debug := false
var _segs: RefCounted
var _mm: MultiMesh
var _inst := {}                    # point id -> instance index
var _pid := PackedInt32Array()     # instance index -> point id
var _scale := PackedFloat32Array() # instance index -> current pop scale (0 hidden, 1 shown)
var _pops := {}                    # instance index -> seconds since its pop started
var _lines: MeshInstance3D
var _ground := Callable()


## `shown` = every marker visible from the start (fog off). `ground` = Callable(Vector2 cell) -> float, for the debug polylines.
func setup(segs: RefCounted, shown: bool, ground: Callable) -> void:
	_segs = segs
	_ground = ground
	for id in segs.point_count():
		if segs.point_kind[id] == Segs.END:
			continue
		_inst[id] = _pid.size()
		_pid.append(id)
		_scale.append(1.0 if shown else 0.0)
	var cyl := CylinderMesh.new()
	cyl.top_radius = Cfg.MARKER_RADIUS
	cyl.bottom_radius = Cfg.MARKER_RADIUS
	cyl.height = Cfg.MARKER_HEIGHT
	cyl.radial_segments = Cfg.MARKER_SIDES
	cyl.rings = 1
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	cyl.material = mat
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = cyl
	_mm.instance_count = _pid.size()
	for i in _pid.size():
		_apply(i)
	_recolor()
	var mi := MultiMeshInstance3D.new()
	mi.name = "Studs"
	mi.multimesh = _mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func marker_count() -> int:
	return _pid.size()


func set_shown(id: int, on: bool) -> void:
	if not _inst.has(id):
		return
	var i: int = _inst[id]
	_pops.erase(i)
	_scale[i] = 1.0 if on else 0.0
	_apply(i)


func is_shown(id: int) -> bool:
	return _inst.has(id) and _scale[int(_inst[id])] > 0.0


## Scale 0 -> overshoot -> 1 and a dust puff. Already shown: nothing.
func pop(id: int) -> void:
	if not _inst.has(id) or is_shown(id):
		return
	_pops[int(_inst[id])] = 0.0
	_dust(_segs.point_pos(id))


## Ends every pop at once (skip).
func finish_pops() -> void:
	for i: int in _pops.keys():
		_scale[i] = 1.0
		_apply(i)
	_pops.clear()


func _process(delta: float) -> void:
	if _pops.is_empty():
		return
	var half := Cfg.MARKER_POP_TIME * 0.5
	for i: int in _pops.keys():
		var t: float = float(_pops[i]) + delta
		if t >= Cfg.MARKER_POP_TIME:
			_pops.erase(i)
			_scale[i] = 1.0
		else:
			_pops[i] = t
			_scale[i] = lerpf(0.0, Cfg.MARKER_POP_OVERSHOOT, t / half) if t < half \
					else lerpf(Cfg.MARKER_POP_OVERSHOOT, 1.0, (t - half) / half)
		_apply(i)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == Cfg.SEG_DEBUG_KEY:
		set_debug(not debug)


func set_debug(on: bool) -> void:
	debug = on
	_recolor()
	if on and _lines == null:
		_lines = _build_lines()
		add_child(_lines)
	if _lines != null:
		_lines.visible = on
	print("road segments debug: %s" % ("on" if on else "off"))


func _apply(i: int) -> void:
	var id := _pid[i]
	var r := Cfg.MARKER_STAIR_RADIUS / Cfg.MARKER_RADIUS if _segs.point_stair[id] == 1 else 1.0
	if _segs.is_fixed(id):
		r *= Cfg.MARKER_FIXED_SCALE if _segs.point_stair[id] == 0 else 1.0
	var s := _scale[i]
	var b := Basis.from_scale(Vector3(r * s, s, r * s)) if s > 0.0 else Basis.from_scale(Vector3.ZERO)
	var p: Vector3 = _segs.point_pos(id)
	_mm.set_instance_transform(i, Transform3D(b, Vector3(p.x, p.y + Cfg.MARKER_HEIGHT * 0.5 * s, p.z)))


func _recolor() -> void:
	for i in _pid.size():
		var id := _pid[i]
		var kind: int = _segs.point_kind[id]
		var col: Color
		if debug:
			col = Cfg.SEG_DEBUG_COLORS["SPACE" if kind == Segs.SPACE else ("TURN" if kind == Segs.TURN else "FORCED")]
		else:
			col = Cfg.MARKER_SPACE_COLOR if kind == Segs.SPACE else Cfg.MARKER_FIXED_COLOR
		_mm.set_instance_color(i, col)


func _dust(p: Vector3) -> void:
	var dust := CPUParticles3D.new()
	dust.one_shot = true
	dust.explosiveness = 1.0
	dust.amount = Cfg.DUST_AMOUNT
	dust.lifetime = Cfg.DUST_LIFETIME
	dust.direction = Vector3.UP
	dust.spread = 80.0
	dust.initial_velocity_min = 0.6
	dust.initial_velocity_max = 1.2
	dust.gravity = Vector3(0.0, -2.0, 0.0)
	dust.scale_amount_min = 0.6
	dust.scale_amount_max = 1.0
	var box := BoxMesh.new()
	box.size = Vector3.ONE * 0.1
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Cfg.DUST_COLOR
	box.material = mat
	dust.mesh = box
	dust.position = p + Vector3(0.0, Cfg.MARKER_HEIGHT, 0.0)
	add_child(dust)
	dust.emitting = true
	get_tree().create_timer(Cfg.DUST_LIFETIME * 2.0).timeout.connect(dust.queue_free)


func _build_lines() -> MeshInstance3D:
	var im := ImmediateMesh.new()
	var keys: Array = _segs.simplified.keys()
	for key in keys:
		var simp: Array = _segs.simplified[key]
		if simp.size() < 2:
			continue
		im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
		for c: Vector2i in simp:
			var y := float(_ground.call(Vector2(c))) if _ground.is_valid() else 0.0
			im.surface_add_vertex(Vector3(float(c.x), y + 0.3, float(c.y)))
		im.surface_end()
	var mi := MeshInstance3D.new()
	mi.name = "SegmentLines"
	mi.mesh = im
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("#ffe14a")
	mat.no_depth_test = true
	mat.render_priority = 20
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
