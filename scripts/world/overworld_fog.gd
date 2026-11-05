extends Node3D
## Fog + roads F4 / F5: fog of war over the overworld. Presentation only: it hides, never blocks (RunMap reachability is run_map_view's).
## Mask: Image FORMAT_R8, one pixel per Cfg.FOG_CELL voxel columns over the terrain grid (0 = fogged, 255 = clear, between = soft edge),
## wrapped in an ImageTexture. Reveal sources paint soft discs (max blend): nodes Cfg.FOG_NODE_RADIUS, segment points FOG_SEG_RADIUS, the
## cells of a revealed segment FOG_ROAD_PAD. Animated discs grow from 0 over FOG_REVEAL_TIME; only their bounding boxes are repainted, the
## texture is uploaded once per frame when something changed. Look: shaders/overworld_fog.gdshader (cloud plane at fog_top, option A).
## Reveal sequence: unfold(edges) reveals the points of every edge in order from its source, one every SEG_REVEAL_STEP (all edges together, or
## one after another with FOG_REVEAL_SEQUENTIAL); the last point reveals the edge's target node. skip() finishes it at once.
## The revealed ids live in the two dictionaries handed to setup() (run_map_view keeps them across scene reloads); the mask is never saved,
## restore() repaints it from the ids. No class_name (use preload).
const Cfg = preload("res://data/world/overworld_fog_cfg.gd")
const SHADER := preload("res://shaders/overworld_fog.gdshader")

signal point_revealed(id: int, lead: bool)
signal node_revealed(id: int)
signal finished

var running := false
var fog_top := 0.0
var revealed_points: Dictionary   # point id -> true
var revealed_nodes: Dictionary    # node id -> true
var _segs: RefCounted
var _markers: Node                # overworld_road_markers.gd, null when ROAD_SEGMENTS_ENABLED is off
var _node_xz := {}                # node id -> Vector2 world xz of the room centre
var _seg_of := {}                 # point id -> Array of [edge, segment index, other end point id]
var _img: Image
var _tex: ImageTexture
var _data := PackedByteArray()
var _w := 0
var _h := 0
var _origin := Vector2.ZERO       # world xz of the mask's min corner
var _px := 0.5                    # world units per mask pixel
var _dirty := false
var _discs: Array = []            # {c: Vector2, r: float, t: float} growing discs
var _tracks: Array = []           # {key: Vector2i, k: int, lead: bool, done: bool}
var _clock := 0.0
var _plane: MeshInstance3D


func setup(terrain: Object, segs: RefCounted, markers: Node, node_xz: Dictionary, points: Dictionary, nodes: Dictionary, top: float) -> void:
	_segs = segs
	_markers = markers
	_node_xz = node_xz
	revealed_points = points
	revealed_nodes = nodes
	fog_top = top
	for key: Vector2i in segs.edge_points:
		var ids: PackedInt32Array = segs.edge_points[key]
		for k in range(ids.size() - 1):
			for e in [[ids[k], ids[k + 1]], [ids[k + 1], ids[k]]]:
				if not _seg_of.has(e[0]):
					_seg_of[e[0]] = []
				(_seg_of[e[0]] as Array).append([key, k, e[1]])
	var nx: int = terrain.nx
	var nz: int = terrain.nz
	_px = float(Cfg.FOG_CELL) * OverworldVoxel.VOXEL_SIZE
	_origin = Vector2(float(terrain.x0) - 0.5, float(terrain.z0) - 0.5)
	_w = maxi(1, ceili(float(nx) / _px))
	_h = maxi(1, ceili(float(nz) / _px))
	_data.resize(_w * _h)
	_data.fill(0)
	_img = Image.create_from_data(_w, _h, false, Image.FORMAT_R8, _data)
	_tex = ImageTexture.create_from_image(_img)
	var hv := PackedFloat32Array()
	hv.resize(nx * nz)
	var heights: PackedInt32Array = terrain.heights_vox
	for i in hv.size():
		hv[i] = maxf(0.0, float(heights[i]) * OverworldVoxel.VOXEL_SIZE) if i < heights.size() else 0.0
	var htex := ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RF, hv.to_byte_array()))
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	var size := Vector2(float(nx), float(nz))
	var plane_pos := _origin - Vector2.ONE * Cfg.FOG_PLANE_MARGIN
	var plane_size := size + Vector2.ONE * Cfg.FOG_PLANE_MARGIN * 2.0
	mat.set_shader_parameter("mask_tex", _tex)
	mat.set_shader_parameter("height_tex", htex)
	mat.set_shader_parameter("mask_pos", _origin)
	mat.set_shader_parameter("mask_size", Vector2(float(_w), float(_h)) * _px)
	mat.set_shader_parameter("height_pos", _origin)
	mat.set_shader_parameter("height_size", size)
	mat.set_shader_parameter("plane_pos", plane_pos)
	mat.set_shader_parameter("plane_size", plane_size)
	mat.set_shader_parameter("fog_bottom", 0.0)
	mat.set_shader_parameter("thick", Cfg.FOG_THICK)
	mat.set_shader_parameter("max_alpha", Cfg.FOG_MAX_ALPHA)
	mat.set_shader_parameter("edge_fade", Cfg.FOG_PLANE_MARGIN * 0.5)
	mat.set_shader_parameter("cloud_color", Cfg.FOG_CLOUD_COLOR)
	mat.set_shader_parameter("shade_color", Cfg.FOG_SHADE_COLOR)
	mat.set_shader_parameter("noise_scale", Cfg.FOG_NOISE_SCALE)
	var watercolor_stage := preload("res://scripts/battle/stage_3d.gd")
	if watercolor_stage.WATERCOLOR:
		# The unexplored island fades into the page.
		mat.set_shader_parameter("cloud_color", watercolor_stage.PAPER_COLOR)
		mat.set_shader_parameter("shade_color", watercolor_stage.PAPER_COLOR)
		mat.set_shader_parameter("solid", true)
		mat.set_shader_parameter("virtual_height", watercolor_stage.PS1_HEIGHT)
	mat.set_shader_parameter("wind", Cfg.FOG_WIND)
	mat.set_shader_parameter("steps", Cfg.FOG_MARCH_STEPS)
	var pm := PlaneMesh.new()
	pm.size = plane_size
	_plane = MeshInstance3D.new()
	_plane.name = "FogPlane"
	_plane.mesh = pm
	_plane.material_override = mat
	_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_plane.position = Vector3(plane_pos.x + plane_size.x * 0.5, fog_top, plane_pos.y + plane_size.y * 0.5)
	add_child(_plane)


## Repaints the mask from the revealed ids, no animation: every revealed node and point, and every segment with both ends revealed.
func restore() -> void:
	for id: int in revealed_nodes:
		if _node_xz.has(id):
			_stamp(_node_xz[id], Cfg.FOG_NODE_RADIUS)
	for id: int in revealed_points:
		var c: Vector2i = _segs.point_cell[id]
		_stamp(Vector2(c), Cfg.FOG_SEG_RADIUS)
		if _markers != null:
			_markers.set_shown(id, true)
	for key: Vector2i in _segs.edge_points:
		var ids: PackedInt32Array = _segs.edge_points[key]
		for k in range(ids.size() - 1):
			if revealed_points.has(ids[k]) and revealed_points.has(ids[k + 1]):
				for c: Vector2i in (_segs.segment_cells[key] as Array)[k]:
					_stamp(Vector2(c), Cfg.FOG_ROAD_PAD)
	_upload()


## Mask value (0 .. 1) at world xz.
func clear_at(xz: Vector2) -> float:
	var p := Vector2i(((xz - _origin) / _px).floor())
	if p.x < 0 or p.y < 0 or p.x >= _w or p.y >= _h:
		return 0.0
	return float(_data[p.y * _w + p.x]) / 255.0


func reveal_node(id: int, animate: bool) -> void:
	if revealed_nodes.has(id):
		return
	revealed_nodes[id] = true
	if _node_xz.has(id):
		_disc(_node_xz[id], Cfg.FOG_NODE_RADIUS, animate)
	node_revealed.emit(id)


## Unfolds `edges` (Vector2i(from, to), points ordered from `from`) from their source. The lead edge (most points) is the one the camera follows.
func unfold(edges: Array) -> void:
	_tracks.clear()
	var lead := -1
	var most := -1
	for key: Vector2i in edges:
		if not _segs.edge_points.has(key):
			continue
		var n: int = (_segs.edge_points[key] as PackedInt32Array).size()
		if n > most:
			most = n
			lead = _tracks.size()
		_tracks.append({"key": key, "k": 0, "lead": false, "done": false})
	if _tracks.is_empty():
		finished.emit()
		return
	_tracks[lead]["lead"] = true
	running = true
	_clock = Cfg.SEG_REVEAL_STEP   # the first point goes at once


## Reveals everything the running sequence still has to show, without animation.
func skip() -> void:
	if not running:
		return
	for tr: Dictionary in _tracks:
		while not tr["done"]:
			_advance(tr, false)
	for d: Dictionary in _discs:
		_stamp(d["c"], d["r"])
	_discs.clear()
	if _markers != null:
		_markers.finish_pops()
	_end()


func _process(delta: float) -> void:
	# The cloud top stays under the camera (a close zoom would otherwise look out from under the clouds and see no fog).
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_plane.position.y = minf(fog_top, cam.global_position.y - Cfg.FOG_CAMERA_CLEAR)
	if running:
		_clock += delta
		while running and _clock >= Cfg.SEG_REVEAL_STEP:
			_clock -= Cfg.SEG_REVEAL_STEP
			_step()
	if not _discs.is_empty():
		var keep: Array = []
		for d: Dictionary in _discs:
			d["t"] = float(d["t"]) + delta
			var k := clampf(float(d["t"]) / Cfg.FOG_REVEAL_TIME, 0.0, 1.0)
			_stamp(d["c"], float(d["r"]) * (1.0 - (1.0 - k) * (1.0 - k)))
			if k < 1.0:
				keep.append(d)
		_discs = keep
	if _dirty:
		_upload()


func _step() -> void:
	var any := false
	for tr: Dictionary in _tracks:
		if tr["done"]:
			continue
		any = true
		_advance(tr, true)
		if Cfg.FOG_REVEAL_SEQUENTIAL:
			break
	if not any:
		_end()


## Shows the next point of the track that is not revealed yet (already revealed ones are passed in the same step); past the last point the
## target node is revealed.
func _advance(tr: Dictionary, animate: bool) -> void:
	var key: Vector2i = tr["key"]
	var ids: PackedInt32Array = _segs.edge_points[key]
	while int(tr["k"]) < ids.size():
		var k: int = tr["k"]
		var id := ids[k]
		tr["k"] = k + 1
		if revealed_points.has(id):
			continue
		revealed_points[id] = true
		_disc(Vector2(_segs.point_cell[id]), Cfg.FOG_SEG_RADIUS, animate)
		# Every segment (of any edge) whose two ends are now revealed opens along its cells, the same rule restore() uses.
		for sk: Array in _seg_of.get(id, []):
			if revealed_points.has(int(sk[2])):
				for c: Vector2i in (_segs.segment_cells[sk[0]] as Array)[int(sk[1])]:
					_disc(Vector2(c), Cfg.FOG_ROAD_PAD, animate)
		if _markers != null:
			if animate:
				_markers.pop(id)
			else:
				_markers.set_shown(id, true)
		point_revealed.emit(id, bool(tr["lead"]))
		if animate:
			return
	tr["done"] = true
	reveal_node(key.y, animate)


func _end() -> void:
	running = false
	_tracks.clear()
	finished.emit()


## Dice board: clears a soft disc at world xz (growing when `animate`). The board keeps its own revealed space ids
## (board_state.gd revealed_spaces) and repaints them with this after restore().
func paint(xz: Vector2, r: float, animate: bool) -> void:
	_disc(xz, r, animate)


func _disc(c: Vector2, r: float, animate: bool) -> void:
	if animate:
		_discs.append({"c": c, "r": r, "t": 0.0})
	else:
		_stamp(c, r)


## Max-blends a soft disc (full inside r - FOG_SOFT, 0 at r) into the mask; only its bounding box is touched.
func _stamp(c: Vector2, r: float) -> void:
	if r <= 0.0:
		return
	var lo := Vector2i(((c - Vector2.ONE * r - _origin) / _px).floor())
	var hi := Vector2i(((c + Vector2.ONE * r - _origin) / _px).ceil())
	lo = lo.clamp(Vector2i.ZERO, Vector2i(_w - 1, _h - 1))
	hi = hi.clamp(Vector2i.ZERO, Vector2i(_w - 1, _h - 1))
	var soft := minf(Cfg.FOG_SOFT, r)
	for py in range(lo.y, hi.y + 1):
		var wz := _origin.y + (float(py) + 0.5) * _px
		for px in range(lo.x, hi.x + 1):
			var wx := _origin.x + (float(px) + 0.5) * _px
			var d := Vector2(wx, wz).distance_to(c)
			if d >= r:
				continue
			var v := int(clampf((r - d) / soft, 0.0, 1.0) * 255.0)
			var i := py * _w + px
			if v > _data[i]:
				_data[i] = v
				_dirty = true


func _upload() -> void:
	_img.set_data(_w, _h, false, Image.FORMAT_R8, _data)
	_tex.update(_img)
	_dirty = false
