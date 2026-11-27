extends SceneTree
## Exploration validator (docs/exploration/exploration_mode.md 17). E1 part: every location scene under scenes/explore/ (path, room, castle).
## Each scene must load through MapLoader.build (as a plain battle map, party of 5) and keep the 6.1 rules: exit strips on the border
## and walkable, >= 4 walkable entry cells per exit, every exit connected to the others for jump 1, deploy room around each entry,
## markers on reachable open tiles, interactables usable (a reachable neighbour cell). Props and interactables block like in battle.
## E2 part (`_check_world`): the real pipeline per seed -> ExploreWorld; every space has a location with an existing scene, exits
## match links, no side / slot used twice, every exit has a way back (DROP excepted), fits found, deterministic build, cache round
## trip, and every location loaded through location_loader.gd (mirrored / turned) still has its exits on the right border side,
## connected, with entries and markers reachable. ~25 s pipeline per seed.
## Dressing rules (docs/exploration/set_dressing_rules.md): scenes use only the owner's models (syn_*) and interactables, nothing banned, and every
## region dresses each category with at least 3 models (tools/make_scenes.py prints the table it was built from).
## Run: godot --headless -s res://scripts/tests/explore_test.gd           (seed 1; SEEDS=1,2,3; ONLY=scenes|world|path|room|castle)
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const BiomeData = preload("res://scripts/battle/biome_data.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const Pipeline = preload("res://scripts/explore/explore_pipeline.gd")
const World = preload("res://scripts/explore/explore_world.gd")
const Loader = preload("res://scripts/explore/location_loader.gd")
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const BoardGen = preload("res://scripts/board/board_generator.gd")

const ROOT := "res://scenes/explore"
const PARTY := 5
const MIN_ENTRY := 4
const MIN_DEPLOY := 8
const MIN_SPAWNS := 6
const SIDES := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
## Rules section 2: no model whose kind or file name contains one of these.
const BANNED: Array[String] = ["street_lamp", "statue", "sculpture", "plinth", "vase", "planter", "sword_stone", "runes", "crystal", "portal", "glowing", "sunflower", "cactus",
		"palm", "coral", "mushroomhouse", "pipe", "turbine", "solar", "bottle"]

var fails := 0
var checked := 0


func _initialize() -> void:
	var only := OS.get_environment("ONLY")
	var t0 := Time.get_ticks_msec()
	for set_name in ["path", "room", "castle"]:
		if only != "" and only != set_name and only != "scenes":
			continue
		for path in _scenes("%s/%s" % [ROOT, set_name]):
			_check_scene(path)
	print("explore test: %d scenes in %d ms" % [checked, Time.get_ticks_msec() - t0])
	_check_manifest()
	if only == "" or only == "world":
		var seeds: Array[int] = [1]
		if OS.get_environment("SEEDS") != "":
			seeds.clear()
			for s in OS.get_environment("SEEDS").split(","):
				seeds.append(int(s))
		for s in seeds:
			_check_world(s)
	print("explore test: FAILS %d" % fails)
	quit(1 if fails > 0 else 0)


## E2 world checks (17): locations, exits, pairing, fits, picks, determinism, cache, every turned location loaded and checked.
func _check_world(sd: int) -> void:
	var tag := "seed %d" % sd
	var pipe: Dictionary = Pipeline.run(sd)
	if not pipe["ok"]:
		_fail(tag, "pipeline: %s" % pipe["why"])
		if pipe.get("terrain") is Node:
			(pipe["terrain"] as Node).free()
		return
	var g = pipe["graph"]
	var w = World.build(pipe, sd)
	var w2 = World.build(pipe, sd)
	if w.content_hash() != w2.content_hash():
		_fail(tag, "world build not deterministic")
	var back = World.from_dict(JSON.parse_string(JSON.stringify(w.to_dict())))
	if back.content_hash() != w.content_hash():
		_fail(tag, "cache round trip changed the world")
	# A cached run rebuilds the graph with BoardGen.generate + restore_spaces (explore_session.gd): it must equal the pipeline's.
	var rng0 := RandomNumberGenerator.new()
	rng0.seed = sd
	var g2 = BoardGen.generate(rng0)
	if not back.restore_spaces(g2) or World.graph_hash(g2) != World.graph_hash(g):
		_fail(tag, "graph restored from the cache differs from the pipeline's")
	var fallbacks := 0
	var fb_kinds := {}
	for line: String in w.problems:
		if line.begins_with("explore: fallback"):
			fallbacks += 1
			var k := line.get_slice("(", 1).get_slice(")", 0) + " -> " + line.get_slice("-> ", 1).get_slice("/", 0) + "/" + line.get_slice("-> ", 1).get_slice("/", 1)
			fb_kinds[k] = int(fb_kinds.get(k, 0)) + 1
		else:
			_fail(tag, line)
	if not fb_kinds.is_empty():
		print("%s fallbacks: %s" % [tag, str(fb_kinds)])
	var shapes := {}
	var mods := {}
	var turned := 0
	var n_loaded := 0
	var t_load := Time.get_ticks_msec()
	for s in g.spaces:
		if s.dropped:
			continue
		var l = w.location(s.id)
		if l == null:
			_fail(tag, "space %d has no location" % s.id)
			continue
		var key := "%s/%s" % [l.kind, l.shape]
		shapes[key] = int(shapes.get(key, 0)) + 1
		mods[String(l.modifier)] = int(mods.get(String(l.modifier), 0)) + 1
		if l.mirror or l.rot != 0:
			turned += 1
		var nbs := {}
		for lk: Vector2i in g.links(s.id):
			if not g.spaces[lk.x].dropped:
				nbs[lk.x] = true
		var links := nbs.size()
		if links != l.exits.size():
			_fail(tag, "location %d: %d links, %d exits" % [l.id, links, l.exits.size()])
		var seen := {}
		for x in l.exits:
			if seen.has(x.name()):
				_fail(tag, "location %d: exit %s used twice" % [l.id, x.name()])
			seen[x.name()] = true
			var back_x = w.location(x.to).exit_to(l.id) if w.location(x.to) != null else null
			if back_x == null and x.edge_kind != BoardGraph.EdgeKind.DROP:
				_fail(tag, "location %d -> %d has no way back" % [l.id, x.to])
		if l.scene_path.is_empty() or not ResourceLoader.exists(l.scene_path):
			_fail(tag, "location %d: scene '%s' missing" % [l.id, l.scene_path])
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([sd, l.id])
		var ls = Loader.load_location(l, PARTY, rng)
		n_loaded += 1
		if not ls.valid:
			_fail(tag, "location %d: %s" % [l.id, ls.why])
			continue
		_check_loaded(tag, l, ls)
	print("%s: %d locations %s, modifiers %s, %d turned, %d fallbacks, world build %.0f ms, pipeline %s, %d loads in %d ms" % [
			tag, w.locations.size(), str(shapes), str(mods), turned, fallbacks, w.build_ms, str(pipe["ms"]), n_loaded,
			Time.get_ticks_msec() - t_load])
	(pipe["terrain"] as Node).free()


## A loaded (and turned) location keeps the 6.1 rules: exits on the border, connected, entries and markers reachable, and every
## exit strip lies on the world side its Exit says.
func _check_loaded(tag: String, l, ls) -> void:
	var r: MapLoader.MapResult = ls.map
	var grid := _grid_from(r, [])
	var first: Array = ls.exits.values()[0] if not ls.exits.is_empty() else []
	if first.is_empty():
		return
	var reach: Dictionary = grid.reach(first[0], 1 << 20, 1, {})["dist"]
	for x in l.exits:
		var strip: Array = ls.exits[x.to]
		for c: Vector2i in strip:
			var on_side: bool = [c.y == 0, c.x == r.width - 1, c.y == r.height - 1, c.x == 0][x.dir]
			if not on_side:
				_fail(tag, "location %d (%s): exit to %d cell %s not on side %s" % [l.id, l.scene_path.get_file(), x.to, c, World.SIDE_NAMES[x.dir]])
				break
			if not reach.has(c):
				_fail(tag, "location %d: exit to %d not connected" % [l.id, x.to])
				break
		var ok := 0
		for c: Vector2i in ls.entries[x.to]:
			if reach.has(c):
				ok += 1
		if ok < MIN_ENTRY:
			_fail(tag, "location %d: %d entry cells from %d" % [l.id, ok, x.to])
	for c: Vector2i in r.player_cells + ls.slots + ls.rival_spots:
		if not reach.has(c):
			_fail(tag, "location %d: marker %s unreachable" % [l.id, c])


func _fail(path: String, msg: String) -> void:
	fails += 1
	print("FAIL %s: %s" % [path.trim_prefix(ROOT + "/"), msg])


func _scenes(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return out
	var subs := dir.get_directories()
	for s in subs:
		out.append_array(_scenes(dir_path + "/" + s))
	for f in dir.get_files():
		if f.ends_with(".tscn"):
			out.append(dir_path + "/" + f)
	out.sort()
	return out


## Rules 2: nothing banned in the pick list.
func _check_manifest() -> void:
	var resolved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/synty_resolved.json"))["models"]
	for kind: String in resolved:
		for word: String in BANNED:
			if kind.to_lower().contains(word) or String(resolved[kind]["model"]).get_file().to_lower().contains(word):
				_fail("manifest", "banned model %s" % kind)


## Rules 2: every prop the scene instances is one of the owner's models or an interactable, none banned.
func _check_dressing(path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	# Every scene has a story (docs/exploration/set_dressing_rules.md 4): a title and a mood the light knows.
	if not text.contains('metadata/title = "') or text.contains('metadata/title = ""'):
		_fail(path, "no story title")
	if not Regions.MOODS.has(text.get_slice('metadata/mood = "', 1).get_slice('"', 0)):
		_fail(path, "unknown mood")
	for line in text.split("
"):
		if not line.begins_with("[ext_resource") or not line.contains("/props/"):
			continue
		var file := line.get_slice("path=\"", 1).get_slice("\"", 0).get_file()
		if file.begins_with("model_") or file.begins_with("prefab_"):
			_fail(path, "placeholder prop %s" % file)
		for word: String in BANNED:
			if file.to_lower().contains(word):
				_fail(path, "banned prop %s" % file)


## Grid as battle_view._build_grid, plus every blocking prop and interactable.
static func _grid_from(r: MapLoader.MapResult, extra: Array) -> Grid:
	var grid := Grid.new()
	for y in r.rows.size():
		var row: String = r.rows[y]
		for x in row.length():
			var ch := row[x]
			var cell := Vector2i(x, y)
			if ch == ".":
				continue
			elif ch == "#":
				grid.set_tile(cell, 2, true)
			elif ch == "P" or ch == "E":
				grid.set_tile(cell, int(r.start_heights.get(cell, 0)))
			else:
				grid.set_tile(cell, ch.hex_to_int())
	var pid := 0
	for rec: Dictionary in r.grid_props + extra:
		if rec["blocks_movement"]:
			grid.add_prop(pid, rec["cells"], true, rec["blocks_projectiles"], rec["targetable"])
		pid += 1
	return grid


static func _cells(group: Node) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if group == null:
		return out
	for m in group.get_children():
		if m is Marker3D:
			out.append(Vector2i(roundi(m.position.x), roundi(m.position.z)))
	return out


func _check_scene(path: String) -> void:
	checked += 1
	var packed := load(path) as PackedScene
	if packed == null:
		_fail(path, "cannot load")
		return
	_check_dressing(path)
	var root := packed.instantiate()
	var region := StringName(String(root.get_meta("region", "")).to_upper())
	var kind := String(root.get_meta("location_kind", ""))
	var biome_name: StringName = Regions.BATTLE_BIOME.get(region, &"")
	if biome_name == &"" or kind == "":
		_fail(path, "meta region '%s' / location_kind '%s' missing or unknown" % [region, kind])
		root.free()
		return
	# Read the exploration groups before the scene is freed.
	var exits := {}
	var entries := {}
	for g in root.get_node("Exits").get_children():
		exits[String(g.name)] = _cells(g)
	for g in root.get_node("Entries").get_children():
		entries[String(g.name)] = _cells(g)
	var slots := _cells(root.get_node_or_null("Interact"))
	var rivals := _cells(root.get_node_or_null("RivalSpots"))
	var interact: Array[Dictionary] = []
	var inter := root.get_node_or_null("Interact")
	if inter != null:
		for n in inter.get_children():
			if n.has_method(&"prop_rules"):
				interact.append(n.call(&"prop_rules"))
	var groups := {}
	for m in root.get_node("EnemyStarts").get_children():
		groups[String(m.get_meta("group", ""))] = int(groups.get(String(m.get_meta("group", "")), 0)) + 1
	root.free()

	var biome: BiomeData = load("res://data/biomes/%s.tres" % biome_name)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var r: MapLoader.MapResult = MapLoader.build(path, biome, rng, PARTY)
	if not r.valid:
		_fail(path, "MapLoader.build failed (see the error above)")
		return
	var grid := _grid_from(r, interact)

	if exits.is_empty():
		_fail(path, "no exits")
		return
	var names: Array = exits.keys()
	names.sort()
	var start: Vector2i = (exits[names[0]] as Array)[0]
	var reach: Dictionary = grid.reach(start, 1 << 20, 1, {})["dist"]
	for n: String in names:
		var strip: Array = exits[n]
		if strip.size() < 1:
			_fail(path, "exit %s empty" % n)
			continue
		for c: Vector2i in strip:
			if c.x != 0 and c.y != 0 and c.x != r.width - 1 and c.y != r.height - 1:
				_fail(path, "exit %s cell %s not on the border" % [n, c])
			elif not reach.has(c):
				_fail(path, "exit %s cell %s not walkable / not connected" % [n, c])
				break
		var ent: Array = entries.get(n, [])
		var ok := 0
		for c: Vector2i in ent:
			if reach.has(c):
				ok += 1
		if ok < MIN_ENTRY:
			_fail(path, "exit %s: %d entry cells" % [n, ok])
		if not ent.is_empty():
			var room := 0
			for c: Vector2i in reach:
				if Grid.distance(c, ent[0]) <= 3:
					room += 1
			if room < MIN_DEPLOY:
				_fail(path, "exit %s: deploy room %d" % [n, room])
	for c: Vector2i in r.player_cells + r.enemy_cells + slots + rivals:
		if not reach.has(c):
			_fail(path, "marker %s unreachable" % c)
	var spawns := 0
	for g: String in groups:
		spawns += int(groups[g])
	if spawns < MIN_SPAWNS:
		_fail(path, "%d enemy markers" % spawns)
	if kind == "path" and slots.size() != 1:
		_fail(path, "%d content slots" % slots.size())
	for rec: Dictionary in interact:
		var usable := false
		for c: Vector2i in rec["cells"]:
			for d: Vector2i in SIDES:
				if reach.has(c + d):
					usable = true
		if not usable and not (rec["cells"] as Array).is_empty():
			_fail(path, "interactable %s not usable" % rec["name"])
