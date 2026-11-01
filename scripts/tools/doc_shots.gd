extends SceneTree
## Docs screenshots: title, overworld board (start view + wide), battle, reward, shop, campfire, victory, defeat into OUT_DIR.
## Run windowed (not --headless): SEED=1 OUT_DIR=C:/shots godot --path . -s res://scripts/tools/doc_shots.gd
const RunMap = preload("res://scripts/run/run_map.gd")

var _out := ""
var _cur: Node


func _initialize() -> void:
	var seed := int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 1
	_out = OS.get_environment("OUT_DIR")
	root.size = Vector2i(1600, 900)
	await _show("res://scenes/run/title.tscn", 1.5)
	_shot("01_title")
	var rs = root.get_node("RunState")
	rs.new_run(seed)
	var view := await _show("res://scenes/run/run_map.tscn", 2.0)
	while view._build_thread == null:
		await process_frame
	while view._build_thread != null:
		await process_frame
	await _wait(1.0)
	while view._revealing:
		await process_frame
	await _wait(1.5)
	_shot("02_map")
	var zoom: Vector3 = view.camera.position
	view._on_fog_pressed()   # fog of war off for the overview
	for we in view.find_children("*", "WorldEnvironment", true, false):
		(we as WorldEnvironment).environment.fog_enabled = false
	view.camera.position = zoom * 2.6
	await _wait(1.0)
	_shot("03_map_wide")
	view.camera.position = zoom
	view._on_fog_pressed()
	var by_type := {}
	for n in rs.map.nodes:
		if not by_type.has(n.type):
			by_type[n.type] = n.id
	rs.current_node = by_type.get(RunMap.NodeType.BATTLE, 0)
	await _show("res://scenes/battle.tscn", 4.0)
	_shot("04_battle")
	await _show("res://scenes/run/reward.tscn", 1.0)
	_shot("05_reward")
	rs.current_node = by_type.get(RunMap.NodeType.SHOP, 0)
	await _show("res://scenes/run/shop.tscn", 1.0)
	_shot("06_shop")
	rs.current_node = by_type.get(RunMap.NodeType.CAMPFIRE, 0)
	await _show("res://scenes/run/campfire.tscn", 1.0)
	_shot("07_campfire")
	await _show("res://scenes/run/victory.tscn", 1.0)
	_shot("08_victory")
	await _show("res://scenes/run/defeat.tscn", 1.0)
	_shot("09_defeat")
	quit()


func _show(path: String, settle: float) -> Node:
	if _cur != null:
		_cur.queue_free()
		await process_frame
	_cur = (load(path) as PackedScene).instantiate()
	root.add_child(_cur)
	current_scene = _cur
	await _wait(settle)
	return _cur


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _shot(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(_out.path_join(name + ".png"))
	print("shot ", name)
