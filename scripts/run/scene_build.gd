extends Node
## Scene build-in (docs/decisions/2026-11-14-scene-build-in.md): moves the pieces of a BuildPlan up into place (rise) or down
## out of sight (sink). The ground is a GridMap, which cannot move one cell at a time, so during a build it is hidden and one
## MultiMeshInstance3D per mesh-library item stands in for it, an instance per cell. At the end of a rise the real GridMap
## shows again and the stand-ins are freed; nodes and controls end exactly at their home, so removing this changes nothing.
## Driven by step(delta) from _process (always, even when the tree is paused); tests call step() directly.
const Tune = preload("res://data/run/build_in_tuning.gd")
const BuildPlan = preload("res://scripts/run/build_plan.gd")
const BuildTiming = preload("res://scripts/run/build_timing.gd")

signal finished

enum Mode { IDLE, HIDDEN, RISE, SINK }

var _mode := Mode.IDLE
var _t := 0.0
var _end := 0.0
var _plan: BuildPlan = null
var _nodes: Array = []    # {node: Node3D, home: Vector3, delay: float}
var _spread := Tune.GROUND_SPREAD
var _meshes: Array = []   # {mm: MultiMesh, homes: Array[Transform3D], delays: PackedFloat32Array}: per-cell instances of a layer
var _controls: Array = [] # {node: Control, home: Vector2, enabled: bool, delay: float}
var _stands: Array = []   # {grid: GridMap, mmi: MultiMeshInstance3D, xforms: Array[Transform3D], delays: PackedFloat32Array}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if _mode == Mode.RISE or _mode == Mode.SINK:
		step(delta)

func is_running() -> bool:
	return _mode == Mode.RISE or _mode == Mode.SINK

## Same frame as the plan arrives: everything goes below its home, ready to rise.
func hide_below(plan: BuildPlan) -> void:
	_prepare(plan, false)
	_mode = Mode.HIDDEN
	_apply(0.0)

func rise(plan: BuildPlan) -> void:
	if _mode != Mode.HIDDEN or _plan != plan:
		hide_below(plan)
	_mode = Mode.RISE
	_t = 0.0

func sink(plan: BuildPlan) -> void:
	_clear_stands()
	_prepare(plan, true)
	_mode = Mode.SINK
	_t = 0.0

func step(delta: float) -> void:
	if not is_running():
		return
	_t += delta
	if _t >= _end:
		_finish()
		return
	_apply(_t)

## The plan for a scene without build_in_plan(): the visible top-level controls, directly under the root or under any
## CanvasLayer below it. They rise from the bottom centre of the screen.
static func default_plan(root: Node) -> BuildPlan:
	var plan := BuildPlan.new()
	_collect_controls(root, plan)
	if root.is_inside_tree():
		var rect := root.get_viewport().get_visible_rect()
		plan.ui_origin = Vector2(rect.get_center().x, rect.end.y)
	return plan

static func _collect_controls(node: Node, plan: BuildPlan) -> void:
	for child in node.get_children():
		if child is CanvasLayer:
			_collect_controls(child, plan)
		elif child is Control and (child as Control).visible:
			var c := child as Control
			if c.is_inside_tree() and c.size.x >= c.get_viewport_rect().size.x * 0.95 and c.size.y >= c.get_viewport_rect().size.y * 0.95:
				# Full screen: a backdrop (ColorRect, TextureRect, no children) shows through the dip and stays put;
				# a full-screen holder (CenterContainer, margins) is walked into so its contents rise.
				if c.get_child_count() > 0 and not (c is ColorRect or c is TextureRect):
					_collect_controls(c, plan)
				continue
			plan.controls.append(c)

# --- Setup -------------------------------------------------------------------

func _prepare(plan: BuildPlan, sinking: bool) -> void:
	_plan = plan
	# Stand-ins of a scene that sank and was freed since.
	_stands = _stands.filter(func(s: Dictionary) -> bool: return is_instance_valid(s["mmi"]))
	_nodes.clear()
	_meshes.clear()
	_controls.clear()
	var o := Vector2(plan.origin.x, plan.origin.z)
	_spread = plan.spread if plan.spread > 0.0 else Tune.GROUND_SPREAD
	# Ground cells first: their spread sets max_dist for everything else.
	var cells: Array = []   # per grid: {grid, items: {id: [Transform3D...]}, dists: {id: [float...]}}
	var max_dist := 0.0
	for gm in plan.grid_maps:
		if gm == null or gm.mesh_library == null:
			continue
		var by_item := {}
		var dists := {}
		for cell: Vector3i in gm.get_used_cells():
			var id := gm.get_cell_item(cell)
			var local := Transform3D(gm.get_basis_with_orthogonal_index(gm.get_cell_item_orientation(cell)), gm.map_to_local(cell))
			var at := gm.transform * local.origin
			var d := o.distance_to(Vector2(at.x, at.z))
			max_dist = maxf(max_dist, d)
			if not by_item.has(id):
				by_item[id] = []
				dists[id] = []
			by_item[id].append(local * gm.mesh_library.get_item_mesh_transform(id))
			dists[id].append(d)
		cells.append({"grid": gm, "items": by_item, "dists": dists})
	for list in [plan.props, plan.units]:
		for n: Node3D in list:
			if n != null:
				max_dist = maxf(max_dist, o.distance_to(Vector2(n.position.x, n.position.z)))
	_end = 0.0
	for c: Dictionary in cells:
		var gm: GridMap = c["grid"]
		gm.visible = false
		for id: int in c["items"].keys():
			var xforms: Array = c["items"][id]
			var delays := PackedFloat32Array()
			for d: float in c["dists"][id]:
				var delay := BuildTiming.sink_delay(d, max_dist, BuildTiming.WAVE_GROUND) if sinking else BuildTiming.ground_delay(d, max_dist, _spread)
				delays.append(delay)
				_end = maxf(_end, delay + Tune.PIECE_TIME)
			_stands.append({"grid": gm, "mmi": _make_stand_in(gm, id, xforms), "xforms": xforms, "delays": delays})
	for n: Node3D in plan.props:
		_add_node(n, o, max_dist, sinking, BuildTiming.WAVE_PROPS, Tune.PROPS_LAG)
	for n: Node3D in plan.units:
		_add_node(n, o, max_dist, sinking, BuildTiming.WAVE_UNITS, Tune.UNITS_LAG)
	for n: Node3D in plan.layers:
		if n == null:
			continue
		# Painted ground and tile layers draw one instance per cell: each instance moves with the ground cell under it (same
		# delay as that cell's block), so the texture stays on its tile. A layer with no instances moves whole, after the ground.
		var mmis: Array = n.find_children("*", "MultiMeshInstance3D", true, false)
		if n is MultiMeshInstance3D:
			mmis.append(n)
		if mmis.is_empty():
			var delay := BuildTiming.sink_delay(0.0, max_dist, BuildTiming.WAVE_PROPS) if sinking else Tune.LAYERS_DELAY
			_nodes.append({"node": n, "home": n.position, "delay": delay, "visible": n.visible})
			_end = maxf(_end, delay + Tune.PIECE_TIME)
			continue
		for mmi: MultiMeshInstance3D in mmis:
			_add_instanced(mmi, plan, o, max_dist, sinking)
	var order: Array = []
	for c: Control in plan.controls:
		if c != null:
			order.append(c)
	order.sort_custom(func(a: Control, b: Control) -> bool:
		return a.get_global_rect().get_center().distance_to(plan.ui_origin) < b.get_global_rect().get_center().distance_to(plan.ui_origin))
	for i in order.size():
		var ctl: Control = order[i]
		# Sinking: the last to rise is the first to go.
		var delay := (order.size() - 1 - i) * Tune.UI_STAGGER if sinking else i * Tune.UI_STAGGER
		_controls.append({"node": ctl, "home": ctl.offset_transform_position, "enabled": ctl.offset_transform_enabled, "delay": delay})
		ctl.offset_transform_enabled = true
		_end = maxf(_end, delay + Tune.PIECE_TIME)

func _add_node(n: Node3D, o: Vector2, max_dist: float, sinking: bool, wave: int, lag: float) -> void:
	if n == null:
		return
	var d := o.distance_to(Vector2(n.position.x, n.position.z))
	var delay := BuildTiming.sink_delay(d, max_dist, wave) if sinking else BuildTiming.ground_delay(d, max_dist, _spread) + lag
	_nodes.append({"node": n, "home": n.position, "delay": delay, "visible": n.visible})
	_end = maxf(_end, delay + Tune.PIECE_TIME)

func _add_instanced(mmi: MultiMeshInstance3D, plan: BuildPlan, o: Vector2, max_dist: float, sinking: bool) -> void:
	var mm := mmi.multimesh
	if mm == null or mm.instance_count == 0 or mm.transform_format != MultiMesh.TRANSFORM_3D:
		return
	var to_space := Transform3D.IDENTITY
	if plan.space != null and mmi.is_inside_tree() and plan.space.is_inside_tree():
		to_space = plan.space.global_transform.affine_inverse() * mmi.global_transform
	else:
		to_space = mmi.transform
	var homes: Array[Transform3D] = []
	var delays := PackedFloat32Array()
	for i in mm.instance_count:
		var x := mm.get_instance_transform(i)
		homes.append(x)
		var at := to_space * x.origin
		var d := o.distance_to(Vector2(roundf(at.x), roundf(at.z)))   # its cell, as the block stand-ins measure it
		var delay := BuildTiming.sink_delay(d, max_dist, BuildTiming.WAVE_GROUND) if sinking else BuildTiming.ground_delay(d, max_dist, _spread)
		delays.append(delay)
		_end = maxf(_end, delay + Tune.PIECE_TIME)
	_meshes.append({"mm": mm, "homes": homes, "delays": delays})

func _make_stand_in(gm: GridMap, id: int, xforms: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = gm.mesh_library.get_item_mesh(id)
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "StandIn_%d" % id
	mmi.multimesh = mm
	mmi.transform = gm.transform
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var parent := gm.get_parent()
	if parent != null:
		parent.add_child(mmi)
	return mmi

# --- Motion ------------------------------------------------------------------

func _offset(delay: float, depth: float) -> float:
	if _mode == Mode.SINK:
		return BuildTiming.sink_offset(_t if _mode != Mode.HIDDEN else 0.0, delay, depth)
	return BuildTiming.rise_offset(_t if _mode == Mode.RISE else 0.0, delay, depth)

## Out of sight while waiting below (before its rise starts) or once it has sunk: from this camera the void under the ground is
## in view, so a piece parked below would show the whole room early.
func _shown(delay: float) -> bool:
	match _mode:
		Mode.RISE:
			return _t > delay
		Mode.SINK:
			return _t < delay + Tune.PIECE_TIME
	return false

const _GONE := Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)   # an instance drawn at zero size

func _apply(_time: float) -> void:
	for s: Dictionary in _stands:
		if not is_instance_valid(s["mmi"]):
			continue
		var mm: MultiMesh = (s["mmi"] as MultiMeshInstance3D).multimesh
		var xforms: Array = s["xforms"]
		var delays: PackedFloat32Array = s["delays"]
		for i in xforms.size():
			var x: Transform3D = xforms[i]
			x.origin.y += _offset(delays[i], Tune.DEPTH_3D)
			if not _shown(delays[i]):
				x.basis = _GONE
			mm.set_instance_transform(i, x)
	for e: Dictionary in _meshes:
		var mm: MultiMesh = e["mm"]
		var homes: Array = e["homes"]
		var delays: PackedFloat32Array = e["delays"]
		if mm.instance_count != homes.size():
			continue   # rebuilt by its owner meanwhile
		for i in homes.size():
			var x: Transform3D = homes[i]
			x.origin.y += _offset(delays[i], Tune.DEPTH_3D)
			if not _shown(delays[i]):
				x.basis = _GONE
			mm.set_instance_transform(i, x)
	for e: Dictionary in _nodes:
		if is_instance_valid(e["node"]):   # a scene may free its own pieces mid-build
			var n := e["node"] as Node3D
			n.position = e["home"] + Vector3(0.0, _offset(e["delay"], Tune.DEPTH_3D), 0.0)
			n.visible = bool(e["visible"]) and _shown(e["delay"])
	for e: Dictionary in _controls:
		if is_instance_valid(e["node"]):
			# Screen y grows downwards: a piece below home has a positive offset.
			(e["node"] as Control).offset_transform_position = e["home"] + Vector2(0.0, -_offset(e["delay"], Tune.DEPTH_UI))

func _finish() -> void:
	var was := _mode
	_mode = Mode.IDLE
	if was == Mode.RISE:
		_clear_stands()
		for e: Dictionary in _nodes:
			if is_instance_valid(e["node"]):
				(e["node"] as Node3D).position = e["home"]
				(e["node"] as Node3D).visible = e["visible"]
		for e: Dictionary in _meshes:
			var mm: MultiMesh = e["mm"]
			var homes: Array = e["homes"]
			if mm.instance_count == homes.size():
				for i in homes.size():
					mm.set_instance_transform(i, homes[i])
		for e: Dictionary in _controls:
			if is_instance_valid(e["node"]):
				var c := e["node"] as Control
				c.offset_transform_position = e["home"]
				c.offset_transform_enabled = e["enabled"]
	else:
		_t = _end
		_mode = Mode.SINK
		_apply(_end)   # everything exactly at -depth; the scene is about to go
		_mode = Mode.IDLE
	_nodes.clear()
	_meshes.clear()
	_controls.clear()
	_plan = null
	finished.emit()

## Shows the real GridMaps again and frees the stand-ins.
func _clear_stands(now := true) -> void:
	for s: Dictionary in _stands:
		if is_instance_valid(s["grid"]):
			(s["grid"] as GridMap).visible = true
		if not is_instance_valid(s["mmi"]):
			continue
		var mmi := s["mmi"] as MultiMeshInstance3D
		if not now:
			mmi.queue_free()
		else:
			if mmi.get_parent() != null:
				mmi.get_parent().remove_child(mmi)
			mmi.free()
	_stands.clear()

## Leaving mid-build (its parent is being freed): show the ground, free the stand-ins later.
func _exit_tree() -> void:
	_clear_stands(false)
