extends SceneTree
## Image gate helper: renders the castle (boss room) of seed SEED at 4 yaws into OUT_DIR/castle_s<seed>_y<k>.png, fog off.
## Run windowed (not --headless): SEED=1 DIST=55 OUT_DIR=C:/shots godot --path . -s res://scripts/tools/castle_shot.gd
var _view: Node
func _initialize() -> void:
	var s := int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 1
	var out := OS.get_environment("OUT_DIR")
	root.size = Vector2i(1280, 960)
	var rs = root.get_node("RunState")
	rs.new_run(s)
	_view = (load("res://scenes/run/run_map.tscn") as PackedScene).instantiate()
	root.add_child(_view)
	for i in 10:
		await process_frame
	var boss := -1
	for n in _view.map.nodes:
		if n.type == 4 or str(n.type) == "BOSS":
			boss = n.id
	if boss < 0:
		boss = _view.map.nodes[_view.map.nodes.size() - 1].id
	if OS.get_environment("CASTLE_DEBUG") != "":
		# CASTLE_DEBUG=1: the castle overlay on (same as F11).
		var dbg := _view.find_child("CastleDebug", true, false)
		if dbg != null:
			dbg.set_enabled(true, int(OS.get_environment("CASTLE_DEBUG")))
	for we in _view.find_children("*", "WorldEnvironment", true, false):
		(we as WorldEnvironment).environment.fog_enabled = false
	if OS.get_environment("ELEV") != "":
		# ELEV=ix0,ix1,iz: print a side elevation (x along, y up) of the stamp voxels on index row iz, lane voxel 1, cells ix0..ix1.
		var e := OS.get_environment("ELEV").split(",")
		var sp = _view._stamp
		var cvx: int = sp.cell_vox
		var szv: int = sp.nz * cvx
		var vz: int = int(e[2]) * cvx + 1
		for y in range(60, 0, -1):
			var row := "%3d " % y
			for vx in range(int(e[0]) * sp.cell_vox, (int(e[1]) + 1) * sp.cell_vox):
				var col: Dictionary = sp._cols.get(vx * szv + vz, {})
				var g: int = sp._h[(vz / sp.cell_vox) * sp.nx + vx / sp.cell_vox]
				row += "#" if col.has(y) else ("." if y < g else " ")
			print(row)
	var c: Vector3 = _view._room_center(boss)
	if OS.get_environment("AT") != "":
		# AT=ix,iz: centre on that index-space cell (castle log coordinates) instead of the boss room.
		var at := OS.get_environment("AT").split(",")
		var t: Node = _view._terrain
		c = Vector3(float(at[0]) + float(t.get_meta("x0")), c.y, float(at[1]) + float(t.get_meta("z0")))
	var dist := float(OS.get_environment("DIST")) if OS.get_environment("DIST") != "" else 34.0
	for k in 4:
		_view.yaw_target = _view.yaw_target + 90.0 * (1 if k > 0 else 0)
		_view.yaw_degrees = _view.yaw_target
		_view._rig.position = c + Vector3(0, 6, 0)
		_view.camera.position = Vector3(0, 0, dist)
		for i in 6:
			await process_frame
		var img := root.get_texture().get_image()
		img.save_png("%s/castle_s%d_y%d.png" % [out, s, k])
	quit()
