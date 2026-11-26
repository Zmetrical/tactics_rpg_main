extends SceneTree
## Scene editor (scripts/tools/scene_editor/): a scene read into a SceneDoc and written back is the same scene. Per scene sampled:
## the written text equals the original line for line (only hand_edited differs), the reread doc matches, and MapLoader.build loads it.
## Also: a blank new room loads, and every exported story stamp names a prop scene that exists.
## Writes only under user://scene_editor_test/. Run: godot --headless --path . -s res://scripts/tests/scene_editor_test.gd   (ALL=1: every scene)
const SceneDoc = preload("res://scripts/tools/scene_editor/scene_doc.gd")
const Stamps = preload("res://scripts/tools/scene_editor/stamp_library.gd")
const MapLoader = preload("res://scripts/battle/map_loader.gd")

const ROOT := "res://scenes/explore"
const OUT := "user://scene_editor_test"
const SAMPLE := ["room/deep_forest/battle_1.tscn", "room/village_basin/hub_1.tscn", "castle/keep_1.tscn", "path/river_valley/straight_bridge_1.tscn"]

var fails := 0
var done := 0   # checks that ran to their end: a script error stops one without a FAIL line


func _init() -> void:
	var paths: Array[String] = []
	if OS.get_environment("ALL") == "1":
		_scan(ROOT, paths)
	else:
		for p in SAMPLE:
			paths.append(ROOT.path_join(p))
	for p in paths:
		_round_trip(p)
	_blank()
	_stamps()
	if done != paths.size() + 2:
		_fail("only %d of %d checks ran to their end" % [done, paths.size() + 2])
	print("scene_editor_test: %d scenes, %s" % [paths.size(), "PASS" if fails == 0 else "%d FAIL" % fails])
	quit(1 if fails else 0)


func _fail(msg: String) -> void:
	fails += 1
	print("FAIL ", msg)


func _scan(dir: String, out: Array[String]) -> void:
	for sub in DirAccess.get_directories_at(dir):
		if sub != "props":
			_scan(dir.path_join(sub), out)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn"):
			out.append(dir.path_join(f))


func _round_trip(path: String) -> void:
	if not FileAccess.file_exists(path):
		_fail("%s missing" % path)
		return
	var doc = SceneDoc.load_from(path)
	if doc == null:
		_fail("%s does not load" % path)
		return
	if not doc.skipped.is_empty():
		_fail("%s: children not understood: %s" % [path, doc.skipped])
	var out := OUT.path_join(path.get_file())
	doc.save(out, false)
	var a := FileAccess.get_file_as_string(path).replace("\r", "").split("\n")
	var b := FileAccess.get_file_as_string(out).split("\n")
	var shown := 0
	for i in maxi(a.size(), b.size()):
		var la := a[i] if i < a.size() else "<end>"
		var lb := b[i] if i < b.size() else "<end>"
		if la != lb:
			if shown == 0:
				_fail("%s: written text differs" % path)
			if shown < 3:
				print("  line %d\n    was: %s\n    now: %s" % [i + 1, la.left(160), lb.left(160)])
			shown += 1
	var again = SceneDoc.load_from(out)
	if var_to_str(again.snapshot()) != var_to_str(doc.snapshot()):
		_fail("%s: reread doc differs" % path)
	var r: MapLoader.MapResult = MapLoader.build(out, load("res://data/biomes/forest.tres"), RandomNumberGenerator.new(), 4)
	if not r.valid:
		_fail("%s: MapLoader.build fails on the written scene" % path)
	done += 1


func _blank() -> void:
	var doc = SceneDoc.blank(29, 29, "deep_forest", "room", "battle")
	var out := OUT.path_join("blank.tscn")
	doc.save(out)
	var r: MapLoader.MapResult = MapLoader.build(out, load("res://data/biomes/forest.tres"), RandomNumberGenerator.new(), 4)
	if not r.valid or r.width != 29:
		_fail("blank room does not load")
	if not FileAccess.get_file_as_string(out).contains("metadata/hand_edited = true"):
		_fail("blank room is not marked hand_edited")
	done += 1


func _stamps() -> void:
	var lib := Stamps.new()
	lib.load_all()
	if lib.stamps.size() < 40:
		_fail("only %d stamps" % lib.stamps.size())
	for s: Dictionary in lib.stamps:
		for p: Dictionary in s["props"]:
			if not ResourceLoader.exists(p["scene"]):
				_fail("stamp %s: no %s" % [s["name"], p["scene"]])
				return
	done += 1
