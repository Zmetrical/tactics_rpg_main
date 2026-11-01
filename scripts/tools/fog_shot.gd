extends SceneTree
## Image gate helper (fog + roads): renders seed SEED with the fog on into OUT_DIR: fog_s<seed>_reveal<k>.png during the run start reveal,
## fog_s<seed>_y<k>.png at 4 yaws after it, fog_s<seed>_stair.png close on a revealed stair point, fog_s<seed>_wide.png the whole map.
## Run windowed (not --headless): SEED=1 OUT_DIR=C:/shots godot --path . -s res://scripts/tools/fog_shot.gd
var _view: Node
var _out := ""
var _seed := 1


func _initialize() -> void:
	_seed = int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 1
	_out = OS.get_environment("OUT_DIR")
	root.size = Vector2i(1280, 960)
	var rs = root.get_node("RunState")
	rs.new_run(_seed)
	_view = (load("res://scenes/run/run_map.tscn") as PackedScene).instantiate()
	root.add_child(_view)
	for we in _view.find_children("*", "WorldEnvironment", true, false):
		(we as WorldEnvironment).environment.fog_enabled = false   # the distance fog washes far shots out (castle_shot does the same)
	if OS.get_environment("FOG_HIDE") != "":
		# FOG_HIDE=1: the cloud plane hidden (the mask, studs and room hiding stay), to compare the look.
		await process_frame
		(_view.find_child("FogPlane", true, false) as Node3D).visible = false
	if OS.get_environment("FOG_DEBUG") != "":
		# FOG_DEBUG=1 / 2 / 3: the shader's debug view (mask at the ground / ground height / body).
		await process_frame
		var plane := _view.find_child("FogPlane", true, false) as MeshInstance3D
		(plane.material_override as ShaderMaterial).set_shader_parameter("debug_view", int(OS.get_environment("FOG_DEBUG")))
	for k in 3:
		await _wait(0.6)
		_shot("reveal%d" % k)
	while _view._revealing:
		await process_frame
	await _wait(0.6)
	for k in 4:
		if k > 0:
			_view.snap_yaw(1)
		await _wait(0.4)
		_shot("y%d" % k)
	var segs = _view._segments
	var stair := -1
	for id: int in _view._fog_points:
		if segs.point_kind[id] == 2:
			stair = id
			break
	if stair >= 0:
		_view._rig.position = segs.point_pos(stair) + Vector3(0, 2, 0)
		_view.camera.position = Vector3(0, 0, 14.0)
		await _wait(0.3)
		_shot("stair")
		print("stair point %d at %s" % [stair, segs.point_pos(stair)])
	# The castle under the fog: its summit / spires should stand above the cloud top.
	var boss := -1
	for n in _view.map.nodes:
		if n.type == 4:
			boss = n.id
	if boss >= 0:
		_view._rig.position = _view._room_center(boss) + Vector3(0, 6, 0)
		_view.camera.position = Vector3(0, 0, 80.0)
		await _wait(0.4)
		_shot("castle")
	# Whole island from high up (recenter() frames the underside too and sits very far out).
	var t: Node = _view._terrain
	_view._rig.position = Vector3(float(t.x0) + float(t.nx) * 0.5, 0.0, float(t.z0) + float(t.nz) * 0.5)
	_view.camera.position = Vector3(0, 0, float(OS.get_environment("WIDE")) if OS.get_environment("WIDE") != "" else 220.0)
	await _wait(0.5)
	_shot("wide")
	quit()


func _wait(sec: float) -> void:
	var end := Time.get_ticks_msec() + int(sec * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame


func _shot(tag: String) -> void:
	root.get_texture().get_image().save_png("%s/fog_s%d_%s.png" % [_out, _seed, tag])
