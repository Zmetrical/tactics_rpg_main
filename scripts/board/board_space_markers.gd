extends Node3D
## Not used by new runs while data/run/explore_tuning.gd EXPLORE_MODE is on (exploration mode, docs/exploration/exploration_mode.md); kept for the dice board and its tests.
## B3 view: one outline ring per board space (rooms keep their own frame) and a mini prefab in the ring of each content space
## (data/run/board_space_props.gd). Rings: one MultiMesh, colour per instance (type tone; BLANK when consumed, darker); props: one
## MultiMesh per space type. Hidden = scale 0 (fog). set_highlight() makes the spaces the roll can reach blink and lights the landing /
## route like a room's hover frame. Display only: what is revealed / consumed comes from the board state.
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const P = preload("res://data/run/board_space_props.gd")
const T = preload("res://data/run/board_tuning.gd")

var _g: BoardGraph
var _state: RefCounted
var _rings: MultiMesh
var _ring_of := {}        # space id -> ring instance
var _ring_space := PackedInt32Array()
var _props := {}          # type -> MultiMesh
var _prop_of := {}        # space id -> [type, instance]
var _shown := {}          # space id -> true
var _scale := {}          # space id -> pop scale 0..1 (animating)
var _pops := {}           # space id -> seconds since pop
var _reach := {}          # space id -> true
var _route := {}          # space id -> true
var _landing := -1
var _time := 0.0

func setup(g: BoardGraph, state: RefCounted) -> void:
	_g = g
	_state = state
	for s in g.spaces:
		if g.is_room_space(s.id) or s.dropped:
			continue
		_ring_of[s.id] = _ring_space.size()
		_ring_space.append(s.id)
	_rings = MultiMesh.new()
	_rings.transform_format = MultiMesh.TRANSFORM_3D
	_rings.use_colors = true
	_rings.mesh = _ring_mesh()
	_rings.instance_count = _ring_space.size()
	var mi := MultiMeshInstance3D.new()
	mi.name = "SpaceRings"
	mi.multimesh = _rings
	mi.material_override = _vertex_material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# Mini prefabs per type.
	var per_type := {}
	for s in g.spaces:
		if g.is_room_space(s.id) or s.dropped or s.type == BoardGraph.SpaceType.BLANK:
			continue
		if not per_type.has(s.type):
			per_type[s.type] = []
		(per_type[s.type] as Array).append(s.id)
	for type: int in per_type:
		var key: String = T.SPACE_NAMES[type].to_upper()
		if not P.PROPS.has(key):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _prop_mesh(P.PROPS[key])
		var ids: Array = per_type[type]
		mm.instance_count = ids.size()
		for i in ids.size():
			_prop_of[int(ids[i])] = [type, i]
		_props[type] = mm
		var pmi := MultiMeshInstance3D.new()
		pmi.name = "Props_%s" % key
		pmi.multimesh = mm
		pmi.material_override = _vertex_material()
		pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pmi)
	for sid: int in _ring_of:
		_apply(sid)

## Shows (pop when `animate`) or hides a space's ring and prop.
func set_shown(space_id: int, on: bool, animate := false) -> void:
	if not _ring_of.has(space_id):
		return
	if on == _shown.has(space_id):
		return
	if on:
		_shown[space_id] = true
		if animate:
			_pops[space_id] = 0.0
			_scale[space_id] = 0.0
		else:
			_scale[space_id] = 1.0
	else:
		_shown.erase(space_id)
		_pops.erase(space_id)
		_scale[space_id] = 0.0
	_apply(space_id)

func is_shown(space_id: int) -> bool:
	return _shown.has(space_id)

## Re-reads one space's state (consumed -> BLANK look, prop gone).
func refresh(space_id: int) -> void:
	if _ring_of.has(space_id):
		_apply(space_id)

## `reach` = space ids the roll can land on, `route` = the walk preview, `landing` = the space under the cursor / the walk's end.
func set_highlight(reach: Dictionary, route: Array, landing: int) -> void:
	var touched := {}
	for d in [_reach, _route, reach]:
		for k in d:
			touched[k] = true
	for k in route:
		touched[k] = true
	if _landing >= 0:
		touched[_landing] = true
	if landing >= 0:
		touched[landing] = true
	_reach = reach.duplicate()
	_route.clear()
	for k in route:
		_route[k] = true
	_landing = landing
	for k in touched:
		if _ring_of.has(k):
			_apply(int(k))

func _process(delta: float) -> void:
	_time += delta
	for sid: int in _pops.keys():
		var t: float = float(_pops[sid]) + delta
		if t >= P.POP_TIME:
			_pops.erase(sid)
			_scale[sid] = 1.0
		else:
			_pops[sid] = t
			_scale[sid] = lerpf(0.0, 1.25, t / (P.POP_TIME * 0.5)) if t < P.POP_TIME * 0.5 else lerpf(1.25, 1.0, (t - P.POP_TIME * 0.5) / (P.POP_TIME * 0.5))
		_apply(sid)
	if not _reach.is_empty():
		for sid: int in _reach:
			if _ring_of.has(sid) and _shown.has(sid):
				_rings.set_instance_color(_ring_of[sid], _color(sid))

func _base_color(sid: int) -> Color:
	var s: BoardGraph.BoardSpace = _g.spaces[sid]
	if s.edge >= 0 and not _g.edges[s.edge].is_road():
		return P.PASSAGE_COLOR
	return P.RING_ROAD_COLOR.darkened(P.RING_ROAD_DARKEN)

func _color(sid: int) -> Color:
	var c := _base_color(sid)
	if sid == _landing:
		return P.LANDING_COLOR
	if _route.has(sid):
		return c.lerp(P.LANDING_COLOR, 0.55)
	if _reach.has(sid):
		var k := 0.5 + 0.5 * sin(_time * P.BLINK_SPEED * 2.0)
		return c.lerp(P.REACH_COLOR, k)
	return c

func _apply(sid: int) -> void:
	var s: BoardGraph.BoardSpace = _g.spaces[sid]
	var sc: float = float(_scale.get(sid, 0.0)) if _shown.has(sid) else 0.0
	var big := 1.18 if (sid == _landing or _route.has(sid)) else 1.0
	var b := Basis.from_scale(Vector3(sc * big, maxf(sc, 0.001), sc * big)) if sc > 0.0 else Basis.from_scale(Vector3.ZERO)
	var pos := s.pos + Vector3(0.0, P.LIFT, 0.0)
	_rings.set_instance_transform(_ring_of[sid], Transform3D(b, pos))
	_rings.set_instance_color(_ring_of[sid], _color(sid))
	if _prop_of.has(sid):
		var pr: Array = _prop_of[sid]
		var mm: MultiMesh = _props[pr[0]]
		var on: bool = sc > 0.0 and not (_state != null and _state.is_consumed(sid))
		var pb := Basis.from_scale(Vector3.ONE * sc) if on else Basis.from_scale(Vector3.ZERO)
		mm.set_instance_transform(pr[1], Transform3D(pb, pos))

static func _vertex_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.disable_receive_shadows = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

## Flat outline ring: top annulus plus outer and inner walls, white (instance colour tints it).
static func _ring_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color.WHITE)
	var ro := P.RING_RADIUS
	var ri := P.RING_RADIUS - P.RING_WIDTH
	var h := P.RING_HEIGHT
	for k in P.RING_SEGMENTS:
		var a0 := P.RING_ANGLE + TAU * float(k) / float(P.RING_SEGMENTS)
		var a1 := P.RING_ANGLE + TAU * float(k + 1) / float(P.RING_SEGMENTS)
		var d0 := Vector3(cos(a0), 0.0, sin(a0))
		var d1 := Vector3(cos(a1), 0.0, sin(a1))
		var o0 := d0 * ro
		var o1 := d1 * ro
		var i0 := d0 * ri
		var i1 := d1 * ri
		var up := Vector3(0.0, h, 0.0)
		_quad(st, i0 + up, o0 + up, o1 + up, i1 + up, Color.WHITE)
		_quad(st, o0 + up, o0, o1, o1 + up, Color(0.62, 0.62, 0.62))
		_quad(st, i1 + up, i1, i0, i0 + up, Color(0.62, 0.62, 0.62))
	return st.commit()

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	st.set_color(col)
	for v in [a, b, c, a, c, d]:
		st.add_vertex(v)

## One mini prefab as boxes (one per voxel, sides darker), centred on the space, bottom at y 0.
static func _prop_mesh(layers: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v := P.PROP_VOXEL
	for y in layers.size():
		var rows: PackedStringArray = String(layers[y]).split("|")
		var nz := rows.size()
		for z in nz:
			var row := rows[z]
			for x in row.length():
				var ch := row[x]
				if ch == "." or not P.PROP_COLORS.has(ch):
					continue
				var col: Color = P.PROP_COLORS[ch]
				var p0 := Vector3((float(x) - float(row.length()) * 0.5) * v, float(y) * v, (float(z) - float(nz) * 0.5) * v)
				_box(st, p0, p0 + Vector3(v, v, v), col)
	return st.commit()

static func _box(st: SurfaceTool, lo: Vector3, hi: Vector3, col: Color) -> void:
	var side := col.darkened(0.3)
	var c := [Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(lo.x, lo.y, hi.z),
			Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z), Vector3(lo.x, hi.y, hi.z)]
	_quad(st, c[4], c[5], c[6], c[7], col)          # top
	_quad(st, c[0], c[1], c[5], c[4], side)         # north
	_quad(st, c[2], c[3], c[7], c[6], side)         # south
	_quad(st, c[3], c[0], c[4], c[7], side)         # west
	_quad(st, c[1], c[2], c[6], c[5], side)         # east
