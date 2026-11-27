extends SceneTree
## Checks one exploration scene and photographs it from four sides. Run it through tools/scenes/check.py, which keeps the
## owner's save out of reach. Env: SCENE (res:// path), OUT (folder for the pictures), VS (a sibling scene to compare with).
## FAIL lines are broken scenes; LOOK lines are things a person (or a reviewing agent) must judge on the pictures.

const YAWS := {"front": 0.0, "right": 90.0, "back": 180.0, "left": -90.0}
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var _fails := 0


func _initialize() -> void:
	_run()


func _fail(text: String) -> void:
	_fails += 1
	print("FAIL ", text)


func _look(text: String) -> void:
	print("LOOK ", text)


func _run() -> void:
	var path := OS.get_environment("SCENE")
	var SceneDoc: GDScript = load("res://scripts/tools/scene_editor/scene_doc.gd")
	var doc = SceneDoc.load_from(path)
	if doc == null:
		_fail("cannot read " + path)
		quit(1)
		return
	_check_reach(path, doc)
	_check_roads(doc)
	var shapes: Node3D = load("res://scripts/tools/scene_editor/selection.gd").new()
	root.add_child(shapes)
	_check_models(doc, shapes)
	_check_balance(doc, shapes)
	var other := OS.get_environment("VS")
	if other != "" and other != path:
		_check_sibling(doc, SceneDoc.load_from(other), other)
	shapes.free()
	if DisplayServer.get_name() != "headless":
		await _photograph(path)
	print("scene_check: %s, %d FAIL" % [path.get_file(), _fails])
	quit(1 if _fails > 0 else 0)


## Every exit, enemy start and raised tile is reached from the first exit with jump 1, ladders included.
func _check_reach(path: String, doc) -> void:
	var loader: GDScript = load("res://scripts/battle/map_loader.gd")
	var map = loader.build(path, load("res://data/biomes/plains.tres"), RandomNumberGenerator.new(), 3)
	if not map.valid:
		_fail("the game cannot load it: %s" % map.why)
		return
	if String(doc.meta.get("location_kind", "")) != "path":
		for name in ["N1", "S1"]:
			if not doc.exits.has(name):
				_fail("a room needs exit %s (the preview and the world map use it)" % name)
	if doc.exits.is_empty():
		_fail("no exits")
		return
	var grid = load("res://scripts/battle/battle_view.gd").grid_from_map(map)["grid"]
	var from: Vector2i = doc.exits.values()[0][0]
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	var i := 0
	while i < queue.size():
		for step: Array in grid.steps_from(queue[i], 1):
			if not seen.has(step[0]):
				seen[step[0]] = true
				queue.append(step[0])
		i += 1
	for name: String in doc.exits:
		if not (doc.exits[name] as Array).any(func(c: Vector2i) -> bool: return seen.has(c)):
			_fail("exit %s is cut off" % name)
	for c: Vector2i in map.enemy_cells:
		if not seen.has(c):
			_fail("enemy start %s is cut off" % c)
	var raised := 0
	var lost := 0
	var open := 0
	var unreached := 0
	for c: Vector2i in grid.heights:
		if not grid.is_walkable(c):
			continue
		open += 1
		unreached += int(not seen.has(c))
		if c.x >= 500:   # the upper floor
			raised += 1
			lost += int(not seen.has(c))
	if lost > 0:
		_fail("%d of %d raised tiles cannot be reached" % [lost, raised])
	if unreached > open / 10:
		_look("%d of %d open tiles cannot be reached" % [unreached, open])
	print("reach: %d open tiles, %d raised, %d unreached" % [open, raised, unreached])


## A road only runs off the map where there is an exit.
func _check_roads(doc) -> void:
	var exit_cells := {}
	for name: String in doc.exits:
		for c: Vector2i in doc.exits[name]:
			exit_cells[c] = true
	var loose: Array = []
	for c: Vector2i in doc.road:
		var edge: bool = c.x == 0 or c.y == 0 or c.x == doc.size.x - 1 or c.y == doc.size.y - 1
		if edge and not exit_cells.has(c) and not DIRS.any(func(d: Vector2i) -> bool: return exit_cells.has(c + d)):
			loose.append(c)
	if not loose.is_empty():
		_fail("road runs off the map with no exit at %s" % [loose.slice(0, 4)])


## Models buried under the ground, and ground models sunk into higher ground (placed as if the ground were level 1).
func _check_models(doc, shapes: Node3D) -> void:
	var sunk := {}
	for p: Dictionary in doc.props:
		var boxes: Array = shapes.shape(p["scene"])["boxes"]
		if boxes.is_empty():
			continue
		var at: Transform3D = shapes.place(doc, p)
		var low := INF
		var high := -INF
		for box: Array in boxes:
			var world: AABB = (at * (box[0] as Transform3D)) * (box[1] as AABB)
			low = minf(low, world.position.y)
			high = maxf(high, world.end.y)
		var ground: float = at.origin.y
		var label := String(shapes.shape(p["scene"])["label"])
		if high <= ground + 0.05 and ground > 0.0 and not String(p["scene"]).get_file().contains("_at"):
			_look("%s at %s is wholly below its ground" % [label, doc.prop_cell(p)])
		var prop := (load(p["scene"]) as PackedScene).instantiate()
		var pieces: Variant = prop.get(&"pieces")
		if pieces is Array and not (pieces as Array).is_empty() and String(p["scene"]).get_file().begins_with("map_"):
			var offset := float(pieces[0][4]) * float(prop.get(&"piece_scale"))
			if offset < -0.05 and absf((low - ground) - offset) < 0.1 and not label.contains("scarp"):
				sunk["%s %.1f" % [label, -offset]] = doc.prop_cell(p)
		prop.free()
	for key: String in sunk:
		_look("%s units below its ground at %s: meant to be sunk, or placed with hang() instead of stand()?" % [key, sunk[key]])


## Trees on both sides.
func _check_balance(doc, shapes: Node3D) -> void:
	var sides := [0, 0]
	for p: Dictionary in doc.props:
		var label := String(shapes.shape(p["scene"])["label"])
		if label.contains("tree") or label.contains("elder") or label.contains("pine"):
			sides[int(float(p["x"]) > (doc.size.x - 1) / 2.0)] += 1
	print("trees: %d left, %d right" % sides)
	if mini(sides[0], sides[1]) * 3 < maxi(sides[0], sides[1]) and maxi(sides[0], sides[1]) > 4:
		_look("trees stand mostly on one side")


## A variation must be another composition, not a reskin.
func _check_sibling(doc, other, name: String) -> void:
	if other == null:
		_look("cannot read the sibling " + name)
		return
	var same := 0
	for c: Vector2i in doc.tiles:
		same += int(other.tiles.has(c) and absi(other.level(c) - doc.level(c)) <= 1)
	var share := float(same) / maxf(1.0, doc.tiles.size())
	print("sibling: %d%% of the ground within one level of %s" % [roundi(share * 100.0), name.get_file()])
	if share > 0.7:
		_look("the landform is nearly the sibling's: is this a reskin?")


func _photograph(path: String) -> void:
	OS.set_environment("EXPLORE_SCENE", path)
	root.size = Vector2i(1600, 900)
	var preview: Node = (load("res://scenes/run/explore_scene_preview.tscn") as PackedScene).instantiate()
	root.add_child(preview)
	for i in 120:
		await process_frame
	var stage: Node = preview.get("stage")
	if stage == null:
		_fail("the preview cannot draw it")
		return
	preview.process_mode = Node.PROCESS_MODE_DISABLED   # the desktop's mouse and keys must not move the camera
	var out := OS.get_environment("OUT")
	for side: String in YAWS:
		if stage._yaw_tween != null:
			stage._yaw_tween.kill()
		stage.yaw_degrees = YAWS[side]
		stage.yaw_target = YAWS[side]
		stage._rig.position = stage._rig_home
		stage._distance = 60.0
		stage.cam_dist = 60.0
		stage._snap_camera()
		stage._fit_shadows()
		for i in 20:
			await process_frame
		var file := "%s/%s_%s.png" % [out, path.get_file().get_basename(), side]
		root.get_texture().get_image().save_png(file)
		print("picture ", file)
