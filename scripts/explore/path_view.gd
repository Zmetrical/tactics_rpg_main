extends Node3D
## The path between two rooms (docs/decisions/2026-11-14-seamless-world.md): terrain blocks over the void that rise under the
## party as it crosses. One MultiMeshInstance3D; a cell's block rises from below when revealed and sinks when the path goes.
## Positions are in the room space of the room the path leaves (cells as GridMap cells, y = 0, the block item gives the height).
const Tune = preload("res://data/run/build_in_tuning.gd")
const BuildTiming = preload("res://scripts/run/build_timing.gd")

signal sunk

var _cells: Array[Vector2i] = []
var _index := {}                         # cell -> instance index
var _home: Array[Transform3D] = []
var _reveal_at := PackedFloat32Array()   # time each cell started rising, INF until revealed
var _sink_at := -1.0                     # time the whole path started sinking, -1 while standing
var _t := 0.0
var _gone := false                       # sunk: every tile stays below
var _mmi: MultiMeshInstance3D
var _paint: MultiMeshInstance3D = null   # the road's paint quad on each tile (ground_paint.gd), moving with it
var _paint_home: Array[Transform3D] = []

func setup(cells: Array[Vector2i], item: int, lib: MeshLibrary) -> void:
	_cells = cells.duplicate()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = lib.get_item_mesh(item)
	mm.instance_count = cells.size()
	for i in cells.size():
		var c := cells[i]
		_index[c] = i
		var home := Transform3D(Basis(), Vector3(c.x, 0.0, c.y)) * lib.get_item_mesh_transform(item)
		_home.append(home)
		_reveal_at.append(INF)
		var below := home
		below.origin.y -= Tune.DEPTH_3D
		mm.set_instance_transform(i, below)
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "PathTiles"
	_mmi.multimesh = mm
	add_child(_mmi)

## The road's look on every tile: the paint quad of `source` (a GroundPaint "Ground" multimesh) and the colour of its
## instance `from_index` (the exit's road cell). `tops`: world-space top of each cell, as the room's paint sits.
func paint_like(source: MultiMesh, from_index: int, tops: Array[Vector3]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = source.use_colors
	mm.use_custom_data = source.use_custom_data
	mm.mesh = source.mesh
	mm.instance_count = _cells.size()
	for i in _cells.size():
		var home := Transform3D(Basis(), tops[i])
		_paint_home.append(home)
		var below := home
		below.origin.y -= Tune.DEPTH_3D
		mm.set_instance_transform(i, below)
		if source.use_colors:
			mm.set_instance_color(i, source.get_instance_color(from_index))
		if source.use_custom_data:
			mm.set_instance_custom_data(i, source.get_instance_custom_data(from_index))
	_paint = MultiMeshInstance3D.new()
	_paint.name = "PathPaint"
	_paint.multimesh = mm
	_paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_paint)

func multimesh() -> MultiMesh:
	return _mmi.multimesh

func has_cell(c: Vector2i) -> bool:
	return _index.has(c)

func cells() -> Array[Vector2i]:
	return _cells

## Cells 0..index (walk order) start rising if they have not yet.
func reveal_up_to(index: int) -> void:
	for i in range(0, mini(index + 1, _cells.size())):
		if _reveal_at[i] == INF:
			_reveal_at[i] = _t

## The whole path rises front to back, one step every `step_gap` seconds (`lanes` cells a step).
func reveal_wave(step_gap: float, lanes: int) -> void:
	for i in _cells.size():
		if _reveal_at[i] == INF:
			_reveal_at[i] = _t + float(i / maxi(lanes, 1)) * step_gap

func is_revealed(c: Vector2i) -> bool:
	return _index.has(c) and _reveal_at[_index[c]] != INF

## The whole path sinks; `sunk` when it is gone from view.
func sink() -> void:
	if _sink_at < 0.0:
		_sink_at = _t

## Height of tile i against its home (0 = in place, -DEPTH_3D = out of sight below).
func tile_offset(i: int) -> float:
	if _gone:
		return -Tune.DEPTH_3D
	if _sink_at >= 0.0:
		var from := BuildTiming.rise_offset(_sink_at, _reveal_at[i], Tune.DEPTH_3D) if _reveal_at[i] != INF else -Tune.DEPTH_3D
		return minf(from, BuildTiming.sink_offset(_t, _sink_at, Tune.DEPTH_3D))
	if _reveal_at[i] == INF:
		return -Tune.DEPTH_3D
	return BuildTiming.rise_offset(_t, _reveal_at[i], Tune.DEPTH_3D)

func _process(delta: float) -> void:
	_t += delta
	var mm := _mmi.multimesh
	for i in _cells.size():
		var off := tile_offset(i)
		var x := _home[i]
		x.origin.y += off
		var hidden := _gone or _reveal_at[i] == INF or _t <= _reveal_at[i]   # waiting below would be in view from this camera
		if hidden:
			x.basis = Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
		mm.set_instance_transform(i, x)
		if _paint != null:
			var p := _paint_home[i]
			p.origin.y += off
			if hidden:
				p.basis = Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
			_paint.multimesh.set_instance_transform(i, p)
	if not _gone and _sink_at >= 0.0 and _t - _sink_at >= Tune.PIECE_TIME:
		_gone = true
		sunk.emit()
