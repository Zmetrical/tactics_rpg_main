extends RefCounted
## The combat preview's scene picker (owner, 2026-11-19: "terrain should pick one of my scenes"): every room and castle scene
## under scenes/explore, loaded as the exploration view loads them, with no world, run or save.
##   Full fight: the whole scene is the map; the party and enemies stand on its start tiles.
##   One skill: the bench is an 11x7 field built around fixed tiles, so it takes the scene's best 11x7 window (cut()) and
##   shows the scene's props shifted to it (dress()).

const Loader = preload("res://scripts/explore/location_loader.gd")
const BattleView = preload("res://scripts/battle/battle_view.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const Dress = preload("res://scripts/explore/location_dress.gd")
const ForegroundFade = preload("res://scripts/explore/foreground_fade.gd")

const FLAT := "Flat field"
const ROOT := "res://scenes/explore"

## A stand-in location for the loader: a room opens its north and south middle exits, as the scene preview does.
class SceneLocation extends RefCounted:
	var id := 0
	var scene_path := ""
	var biome := ""
	var exits := []
	var mirror := false
	var rot := 0

class SceneExit extends RefCounted:
	var to := 0
	var scene_exit := ""
	func _init(p_to: int, p_exit: String) -> void:
		to = p_to
		scene_exit = p_exit

## {label, path, region}: the flat field first, then every room scene by region, then the castle's.
static func options() -> Array[Dictionary]:
	var out: Array[Dictionary] = [{"label": FLAT, "path": "", "region": &"RIVER_VALLEY"}]
	for region: StringName in Regions.FOLDER.keys():
		var folder: String = Regions.FOLDER[region]
		var dir := "%s/%s/" % [ROOT, folder] if region == &"CASTLE" else "%s/room/%s/" % [ROOT, folder]
		var files := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".tscn"))
		files.sort()
		for f: String in files:
			out.append({"label": "%s: %s" % [folder.capitalize(), f.get_basename().capitalize()], "path": dir + f, "region": region})
	var show := ROOT + "/showcase/"   # the redesigned maps' drafts and test maps
	for f: String in DirAccess.get_files_at(show):
		if f.ends_with(".tscn"):
			out.append({"label": "Showcase: %s" % f.get_basename().capitalize(), "path": show + f, "region": &"VILLAGE_BASIN"})
	return out

static func find(label: String) -> Dictionary:
	for o: Dictionary in options():
		if o["label"] == label:
			return o
	return options()[0]

## The scene at `option` loaded for a fight: {valid, why, grid, size, map, region, mood, players, enemies, path}.
static func load_scene(option: Dictionary, party_count: int) -> Dictionary:
	var loc := SceneLocation.new()
	loc.scene_path = option["path"]
	loc.biome = String(Regions.BATTLE_BIOME.get(option["region"], &"plains"))
	loc.exits = [SceneExit.new(1, "N1"), SceneExit.new(2, "S1")]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(loc.scene_path)
	var scene: Loader.LocationScene = Loader.load_location(loc, party_count, rng)
	if not scene.valid:
		return {"valid": false, "why": scene.why}
	var built: Dictionary = BattleView.grid_from_map(scene.map)
	var starts: Dictionary = built["starts"]
	return {"valid": true, "why": "", "grid": built["grid"], "size": Vector2i(scene.map.width, scene.map.height), "map": scene.map,
		"region": option["region"], "mood": scene.mood, "path": loc.scene_path, "scene": scene,
		"players": (starts["P"] as Array) + scene.map.player_cells, "enemies": (starts["E"] as Array) + scene.map.enemy_cells}

## The offset where an `size` window of `src` fits best: every `must` tile walkable, then the most walkable tiles, then the
## flattest. Vector2i(-1, -1) when no window has the `must` tiles free.
static func window(src: Grid, src_size: Vector2i, size: Vector2i, must: Array[Vector2i]) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_score := -1
	for oy in range(0, maxi(src_size.y - size.y, 0) + 1):
		for ox in range(0, maxi(src_size.x - size.x, 0) + 1):
			var o := Vector2i(ox, oy)
			if must.any(func(c: Vector2i) -> bool: return not src.is_walkable(c + o)):
				continue
			var base := src.height_at(must[0] + o) if not must.is_empty() else 0
			var score := 0
			for y in size.y:
				for x in size.x:
					var c := Vector2i(x, y) + o
					if src.is_walkable(c):
						score += 2 if src.height_at(c) == base else 1
			if score > best_score:
				best_score = score
				best = o
	return best

## The `size` window of `src` at `offset`, moved to (0, 0): heights, walls and props.
static func cut(src: Grid, offset: Vector2i, size: Vector2i) -> Grid:
	var out := Grid.new()
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			var s := c + offset
			if not src.has_tile(s):
				continue
			out.set_tile(c, src.height_at(s), src.walls.has(s))
			for layer in ["blocked", "solid", "untargetable"]:
				var from: Dictionary = src.get(layer)
				if from.has(s):
					(out.get(layer) as Dictionary)[c] = from[s]
	return out

## Draws the scene on `stage`, whose map is `grid` (the scene's own, or a cut() window at `offset`), as the exploration view
## draws it (owner, 2026-11-27: "match them"): props shifted by -offset, their shadows, the scene's tile layers (whole scene
## only: they can't shift), roads to its open exits, closed exits, grown-over lanes, interactables, the region's ground paint
## and light, prop dither and the see-through fade. On the whole scene the closing scenery blocks its tiles, as in the game;
## on a window it is for show, so it can never block the bench's fixed tiles.
static func dress(stage: Stage3D, sc: Dictionary, grid: Grid, offset: Vector2i, size: Vector2i) -> void:
	var shift := Vector3(-offset.x, 0.0, -offset.y)
	var props: Array = []
	for p: Dictionary in sc["map"].props:
		var xform: Transform3D = p["xform"]
		var at := xform.origin + shift
		if at.x < -0.5 or at.z < -0.5 or at.x > size.x - 0.5 or at.z > size.y - 0.5:
			continue   # outside the window: off the board it would float
		var moved := p.duplicate()
		moved["xform"] = Transform3D(xform.basis, at)
		props.append(moved)
	stage.build_props(props)
	stage.build_prop_shadows(window_props(sc, offset, size), grid)
	if offset == Vector2i.ZERO:
		stage.build_tile_layers(sc["path"])
	var scene: Loader.LocationScene = sc["scene"]
	var shown := shifted(scene, offset, grid)
	var used: Array[Vector2i] = []
	for c: Vector2i in Dress.used_road(scene, true):
		if grid.has_tile(c - offset):
			used.append(c - offset)
	var open_cells := {}
	for to in scene.exits:
		for c: Vector2i in scene.exits[to]:
			open_cells[c - offset] = true
	var whole := offset == Vector2i.ZERO and size == Vector2i(scene.map.width, scene.map.height)
	Dress.close_exits(stage, grid if whole else cut(grid, Vector2i.ZERO, size), shown, sc["region"], scene.map.grid_props.size() + 1)
	var paint := GroundPaint.new()
	paint.name = "GroundPaint"
	stage.add_child(paint)
	paint.paint(stage, grid, sc["region"], used, hash(sc["path"]), sc["mood"], size)
	Dress.grow_over_lanes(stage, grid, shown, sc["region"], used, open_cells, hash(sc["path"]))
	for rec: Dictionary in scene.interact:
		var xform: Transform3D = rec["xform"]
		var at := xform.origin + shift
		if at.x < -0.5 or at.z < -0.5 or at.x > size.x - 0.5 or at.z > size.y - 0.5:
			continue
		var n := (rec["scene"] as PackedScene).instantiate() as Node3D
		n.transform = Transform3D(xform.basis, at)
		stage.add_child(n)
	var fade := ForegroundFade.new()
	stage.add_child(fade)
	fade.setup(stage, grid)
	paint.dither_props(stage, grid, size)


## The road and closed exit strips of `scene`, moved by -offset and kept to the tiles `grid` has.
static func shifted(scene: Loader.LocationScene, offset: Vector2i, grid: Grid) -> Loader.LocationScene:
	var out := Loader.LocationScene.new()
	for c: Vector2i in scene.road:
		if grid.has_tile(c - offset):
			out.road.append(c - offset)
	for strip: Array in scene.closed:
		var moved: Array[Vector2i] = []
		for c: Vector2i in strip:
			if grid.has_tile(c - offset):
				moved.append(c - offset)
		out.closed.append(moved)
	return out


## The grid props of a cut() window, shifted (the battle's prop records: what blocks, burns, can be hit).
static func window_props(sc: Dictionary, offset: Vector2i, size: Vector2i) -> Array:
	var out: Array = []
	for rec: Dictionary in sc["map"].grid_props:
		var cells: Array = []
		for c: Vector2i in rec["cells"]:
			var m := c - offset
			if m.x >= 0 and m.y >= 0 and m.x < size.x and m.y < size.y:
				cells.append(m)
		if not cells.is_empty():
			var moved: Dictionary = rec.duplicate()
			moved["cells"] = cells
			out.append(moved)
	return out
