extends SceneTree
## godot --headless --path . -s res://scripts/tests/build_in_test.gd  Expect FAILS 0.
## Scene build-in (docs/decisions/2026-11-14-scene-build-in.md): timing math, SceneBuild stand-ins, RunFlow plans.
const Tune = preload("res://data/run/build_in_tuning.gd")
const BuildPlan = preload("res://scripts/run/build_plan.gd")
const BuildTiming = preload("res://scripts/run/build_timing.gd")
const SceneBuild = preload("res://scripts/run/scene_build.gd")
const PathView = preload("res://scripts/explore/path_view.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_test_timing()
	_test_stand_ins()
	_test_nodes_home()
	await _test_controls_home()
	_test_sink()
	_test_empty()
	_test_default_plan()
	_test_layers_last()
	_test_path_reveal()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _test_timing() -> void:
	_check("ground delay at origin is 0", is_equal_approx(BuildTiming.ground_delay(0.0, 10.0), 0.0))
	_check("ground delay at the far edge is the spread", is_equal_approx(BuildTiming.ground_delay(10.0, 10.0), Tune.GROUND_SPREAD))
	_check("ground delay with no spread is 0", is_equal_approx(BuildTiming.ground_delay(3.0, 0.0), 0.0))
	_check("rise starts at -depth", is_equal_approx(BuildTiming.rise_offset(0.0, 0.2, 3.0), -3.0))
	_check("rise ends exactly at 0", BuildTiming.rise_offset(0.2 + Tune.PIECE_TIME + 0.01, 0.2, 3.0) == 0.0)
	var overshoot := false
	for i in 30:
		if BuildTiming.rise_offset(0.2 + Tune.PIECE_TIME * i / 30.0, 0.2, 3.0) > 0.0:
			overshoot = true
	_check("rise overshoots a little (back ease)", overshoot)
	_check("sink starts at 0", BuildTiming.sink_offset(0.0, 0.1, 3.0) == 0.0)
	_check("sink ends exactly at -depth", BuildTiming.sink_offset(1.0, 0.1, 3.0) == -3.0)
	_check("ground sinks far cells first", BuildTiming.sink_delay(10.0, 10.0, 2) < BuildTiming.sink_delay(0.0, 10.0, 2))
	var fits := true
	for wave in 3:
		for d in [0.0, 5.0, 10.0]:
			if BuildTiming.sink_delay(d, 10.0, wave) + Tune.PIECE_TIME > Tune.SINK_TIME + 0.0001:
				fits = false
	_check("every sink fits in SINK_TIME", fits)
	_check("units sink before ground", BuildTiming.sink_delay(0.0, 10.0, 0) < BuildTiming.sink_delay(0.0, 10.0, 2))
	_check("a new plan is empty", BuildPlan.new().is_empty())

# --- SceneBuild -------------------------------------------------------------

func _play(sb: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		sb.step(0.05)
		t += 0.05

func _grid_map() -> GridMap:
	var lib := MeshLibrary.new()
	for id in 2:
		lib.create_item(id)
		lib.set_item_mesh(id, BoxMesh.new())
	var gm := GridMap.new()
	gm.mesh_library = lib
	for i in 6:
		gm.set_cell_item(Vector3i(i, 0, 0), 0)
	for i in 3:
		gm.set_cell_item(Vector3i(i, 0, 2), 1)
	return gm

func _stand_ins(parent: Node) -> Array:
	var out := []
	for c in parent.get_children():
		if c is MultiMeshInstance3D:
			out.append(c)
	return out

func _test_stand_ins() -> void:
	var root := Node3D.new()
	get_root().add_child(root)
	var gm := _grid_map()
	root.add_child(gm)
	var plan := BuildPlan.new()
	plan.grid_maps.append(gm)
	var sb := SceneBuild.new()
	root.add_child(sb)
	var count := [0]
	sb.finished.connect(func() -> void: count[0] += 1)
	sb.hide_below(plan)
	_check("hide_below hides the GridMap", not gm.visible)
	var stands := _stand_ins(root)
	var sizes := []
	for s in stands:
		sizes.append((s as MultiMeshInstance3D).multimesh.instance_count)
	sizes.sort()
	_check("one stand-in per used item, 3 and 6 instances (got %s)" % str(sizes), sizes == [3, 6])
	sb.rise(plan)
	_play(sb, 1.5)
	_check("after the rise the GridMap shows again", gm.visible)
	_check("after the rise no stand-ins remain", _stand_ins(root).is_empty())
	_check("finished emitted once (got %d)" % count[0], count[0] == 1)
	root.free()

func _test_nodes_home() -> void:
	var sb := SceneBuild.new()
	var prop := Node3D.new()
	prop.position = Vector3(2, 1, 3)
	var unit := Node3D.new()
	unit.position = Vector3(-1, 2, 0)
	var plan := BuildPlan.new()
	plan.props.append(prop)
	plan.units.append(unit)
	sb.hide_below(plan)
	_check("hide_below puts a prop DEPTH_3D below home", is_equal_approx(prop.position.y, 1.0 - Tune.DEPTH_3D))
	_check("a prop waiting below is out of sight", not prop.visible)
	sb.rise(plan)
	_play(sb, 2.0)
	_check("prop back exactly home", prop.position == Vector3(2, 1, 3))
	_check("prop shown again after its rise", prop.visible)
	_check("unit back exactly home", unit.position == Vector3(-1, 2, 0))
	sb.free()
	prop.free()
	unit.free()

func _test_controls_home() -> void:
	var box := VBoxContainer.new()
	box.size = Vector2(200, 200)
	var a := Button.new()
	var b := Button.new()
	box.add_child(a)
	box.add_child(b)
	get_root().add_child(box)
	await process_frame
	var pa := a.position
	var pb := b.position
	var sb := SceneBuild.new()
	var plan := BuildPlan.new()
	plan.controls.append(a)
	plan.controls.append(b)
	sb.hide_below(plan)
	_check("hidden control sits DEPTH_UI lower", is_equal_approx(a.offset_transform_position.y, Tune.DEPTH_UI))
	sb.rise(plan)
	_play(sb, 2.0)
	_check("controls end with no offset", a.offset_transform_position == Vector2.ZERO and b.offset_transform_position == Vector2.ZERO)
	_check("controls' layout position untouched", a.position == pa and b.position == pb)
	sb.free()
	box.free()

func _test_sink() -> void:
	var sb := SceneBuild.new()
	var prop := Node3D.new()
	prop.position = Vector3(4, 1, 0)
	var plan := BuildPlan.new()
	plan.props.append(prop)
	var done := [false]
	sb.finished.connect(func() -> void: done[0] = true)
	sb.sink(plan)
	_play(sb, 1.0)
	_check("sunk prop sits DEPTH_3D below home", is_equal_approx(prop.position.y, 1.0 - Tune.DEPTH_3D))
	_check("sink finished and stopped", done[0] and not sb.is_running())
	sb.free()
	prop.free()

func _test_empty() -> void:
	var sb := SceneBuild.new()
	var done := [false]
	sb.finished.connect(func() -> void: done[0] = true)
	sb.rise(BuildPlan.new())
	sb.step(0.016)
	_check("an empty plan finishes on the first step", done[0])
	sb.free()

# --- Default plan (RunFlow, scenes without build_in_plan) ----------------------------------------------------------------

func _test_default_plan() -> void:
	var root := Control.new()
	var layer := CanvasLayer.new()
	var panel := Panel.new()
	var hidden := Label.new()
	hidden.visible = false
	layer.add_child(panel)
	layer.add_child(hidden)
	root.add_child(layer)
	var button := Button.new()
	root.add_child(button)
	var plan: BuildPlan = SceneBuild.default_plan(root)
	_check("default plan takes the CanvasLayer panel and the direct button", plan.controls.size() == 2 and panel in plan.controls and button in plan.controls)
	_check("default plan skips hidden controls", not hidden in plan.controls)
	root.free()

## Review fix: painted layers rise whole, so they arrive after the ground wave instead of floating over unrisen cells.
func _test_layers_last() -> void:
	var sb := SceneBuild.new()
	var layer := Node3D.new()
	var plan := BuildPlan.new()
	plan.layers.append(layer)
	sb.rise(plan)
	_play(sb, Tune.GROUND_SPREAD)
	_check("a layer is still below while the ground wave runs", layer.position.y < -Tune.DEPTH_3D * 0.9)
	_play(sb, 1.0)
	_check("a layer ends exactly home", layer.position == Vector3.ZERO)
	sb.free()
	layer.free()

## Seamless world: path tiles rise only as far as they are revealed; the rest wait below.
func _test_path_reveal() -> void:
	var lib := MeshLibrary.new()
	lib.create_item(0)
	lib.set_item_mesh(0, BoxMesh.new())
	var cells: Array[Vector2i] = []
	for i in 6:
		cells.append(Vector2i(10 + i, 4))
	var path := PathView.new()
	path.setup(cells, 0, lib)
	path.reveal_up_to(2)
	for i in 20:
		path._process(0.05)
	var up := true
	for i in 3:
		up = up and is_equal_approx(path.tile_offset(i), 0.0)
	var down := true
	for i in range(3, 6):
		down = down and is_equal_approx(path.tile_offset(i), -Tune.DEPTH_3D)
	_check("revealed path tiles are up", up)
	_check("unrevealed path tiles wait below", down)
	var sunk := [false]
	path.sunk.connect(func() -> void: sunk[0] = true)
	path.sink()
	for i in 20:
		path._process(0.05)
	_check("a sunk path stays below and says so", sunk[0] and is_equal_approx(path.tile_offset(0), -Tune.DEPTH_3D))
	_check("path cell 4 is known as a path cell", path.has_cell(Vector2i(14, 4)) and not path.has_cell(Vector2i(9, 4)))
	path.free()

