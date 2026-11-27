extends RefCounted
## Loads one exploration location (docs/exploration/exploration_mode.md 7): MapLoader.build for tiles / props / grid props / start markers (the
## location scene is a plain battle map), then the exploration groups (Exits, Entries, Interact, RivalSpots, EnemyStarts groups), then
## the location's fit: mirror on x, then rot x 90 degrees clockwise (explore_world.gd side_of). Rotation is exact on integer cells.
## Returns a LocationScene of plain data keyed by neighbour location id; no node of the packed scene is kept. Headless-safe.
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const BiomeData = preload("res://scripts/battle/biome_data.gd")
const World = preload("res://scripts/explore/explore_world.gd")

const SIDE_NAMES: Array[String] = ["N", "E", "S", "W"]


class LocationScene extends RefCounted:
	var valid := false
	var why := ""
	var location_id := -1
	var map: MapLoader.MapResult      # transformed: rows, width, height, player / enemy cells, start_heights, props, grid_props
	var exits := {}                   # neighbour location id -> Array[Vector2i] exit strip
	var entries := {}                 # neighbour location id -> Array[Vector2i] where the party appears coming FROM it, leader first
	var closed := []                  # Array[Array[Vector2i]]: room exit strips no board link uses (the view closes them)
	var spawns := {}                  # EnemyStarts group ("camp", "near_N", ...; sides already turned) -> Array[Vector2i]
	var slots: Array[Vector2i] = []   # content slots (path squares)
	var rival_spots: Array[Vector2i] = []
	var road: Array[Vector2i] = []    # road cells (ground paint)
	var streets := false              # a village: every road is a street and stays, whichever exits are open
	var title := ""                   # the story's short title, shown on arrival
	var mood := "noon"                # light (Regions.MOODS)
	var interact: Array[Dictionary] = []   # {scene: PackedScene, xform: Transform3D, kind: StringName}


## `rng` decides the camp's enemy picks (MapLoader); pass one seeded per location so a camp is the same every visit.
## `biome` overrides the location's roster biome (a camp room passes EncounterBuilder.scaled_biome for its node).
static func load_location(l, party_count: int, rng: RandomNumberGenerator, biome: BiomeData = null) -> LocationScene:
	var out := LocationScene.new()
	out.location_id = l.id
	if l.scene_path.is_empty():
		out.why = "location %d has no scene" % l.id
		return out
	if biome == null:
		biome = load("res://data/biomes/%s.tres" % l.biome)
	var r: MapLoader.MapResult = MapLoader.build(l.scene_path, biome, rng, party_count)
	if not r.valid:
		out.why = "MapLoader.build failed for %s" % l.scene_path
		return out
	var packed := load(l.scene_path) as PackedScene
	var root := packed.instantiate()
	var scene_exits := {}
	var scene_entries := {}
	for g in root.get_node("Exits").get_children():
		scene_exits[String(g.name)] = _cells(g)
	for g in root.get_node("Entries").get_children():
		scene_entries[String(g.name)] = _cells(g)
	var groups := {}
	for m in root.get_node("EnemyStarts").get_children():
		var gname := String(m.get_meta("group", ""))
		if not groups.has(gname):
			groups[gname] = [] as Array[Vector2i]
		(groups[gname] as Array).append(Vector2i(roundi(m.position.x), roundi(m.position.z)))
	var inter := root.get_node_or_null("Interact")
	var slot_cells := _cells(inter)
	var inter_recs: Array[Dictionary] = []
	if inter != null:
		for n in inter.get_children():
			if n is Node3D and not (n as Node3D).scene_file_path.is_empty():
				inter_recs.append({"scene": load(n.scene_file_path), "xform": (n as Node3D).transform, "kind": n.get(&"interact_kind")})
	var rivals := _cells(root.get_node_or_null("RivalSpots"))
	var road_points: PackedVector2Array = root.get_meta("road", PackedVector2Array())
	out.title = String(root.get_meta("title", ""))
	out.mood = String(root.get_meta("mood", "noon"))
	out.streets = bool(root.get_meta("streets", false))
	root.free()

	var fit := _Fit.new(r.width, r.height, l.mirror, l.rot)
	out.map = _turn_map(r, fit)
	var used := {}
	for x in l.exits:
		if not scene_exits.has(x.scene_exit):
			out.why = "%s has no exit %s (location %d)" % [l.scene_path, x.scene_exit, l.id]
			return out
		used[x.scene_exit] = true
		out.exits[x.to] = fit.cells(scene_exits[x.scene_exit])
		out.entries[x.to] = fit.cells(scene_entries.get(x.scene_exit, []))
	for name: String in scene_exits:
		if not used.has(name):
			out.closed.append(fit.cells(scene_exits[name]))
	for gname: String in groups:
		var turned := gname
		if gname.begins_with("near_") and SIDE_NAMES.has(gname.substr(5)):
			turned = "near_" + SIDE_NAMES[World.side_of(SIDE_NAMES.find(gname.substr(5)), l.mirror, l.rot)]
		out.spawns[turned] = fit.cells(groups[gname])
	out.slots = fit.cells(slot_cells)
	out.rival_spots = fit.cells(rivals)
	for rp in road_points:
		out.road.append(fit.cell(Vector2i(rp)))
	for rec in inter_recs:
		out.interact.append({"scene": rec["scene"], "xform": fit.xform * (rec["xform"] as Transform3D), "kind": rec["kind"]})
	out.valid = true
	return out


static func _cells(group: Node) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if group == null:
		return out
	for m in group.get_children():
		if m is Marker3D:
			out.append(Vector2i(roundi(m.position.x), roundi(m.position.z)))
	return out


## Mirror on x, then rot quarter turns clockwise (N -> E): cell (x, z) of a w x d scene -> (d - 1 - z, x) per turn.
class _Fit extends RefCounted:
	var w := 0
	var d := 0
	var mirror := false
	var rot := 0
	var out_w := 0
	var out_d := 0
	var xform := Transform3D.IDENTITY

	func _init(p_w: int, p_d: int, p_mirror: bool, p_rot: int) -> void:
		w = p_w
		d = p_d
		mirror = p_mirror
		rot = p_rot % 4
		var cw := w
		var cd := d
		if mirror:
			xform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)), Vector3(cw - 1, 0, 0)) * xform
		for i in rot:
			xform = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(cd - 1, 0, 0)) * xform
			var t := cw
			cw = cd
			cd = t
		out_w = cw
		out_d = cd

	func cell(c: Vector2i) -> Vector2i:
		var x := c.x
		var z := c.y
		var cw := w
		var cd := d
		if mirror:
			x = cw - 1 - x
		for i in rot:
			var nx := cd - 1 - z
			z = x
			x = nx
			var t := cw
			cw = cd
			cd = t
		return Vector2i(x, z)

	func cells(list: Array) -> Array[Vector2i]:
		var out: Array[Vector2i] = []
		for c: Vector2i in list:
			out.append(cell(c))
		return out


static func _turn_map(r: MapLoader.MapResult, fit: _Fit) -> MapLoader.MapResult:
	if not fit.mirror and fit.rot == 0:
		return r
	var o := MapLoader.MapResult.new()
	o.valid = true
	o.scene_path = r.scene_path
	o.size_name = r.size_name
	o.width = fit.out_w
	o.height = fit.out_d
	var grid: Array = []   # Array of Array[String]: packed arrays are values, so rows must be plain Arrays to edit in place
	for z in o.height:
		var row: Array[String] = []
		row.resize(o.width)
		row.fill(".")
		grid.append(row)
	for z in r.rows.size():
		var row: String = r.rows[z]
		for x in row.length():
			var c := fit.cell(Vector2i(x, z))
			(grid[c.y] as Array)[c.x] = row[x]
	for row: Array in grid:
		o.rows.append("".join(PackedStringArray(row)))
	o.player_cells = fit.cells(r.player_cells)
	# Enemies stay row-major (battle_view scans 'E' tiles in that order), units parallel.
	var pairs: Array = []
	for i in r.enemy_cells.size():
		pairs.append([fit.cell(r.enemy_cells[i]), r.enemy_units[i]])
	pairs.sort_custom(func(a: Array, b: Array) -> bool:
		var ca: Vector2i = a[0]
		var cb: Vector2i = b[0]
		return ca.y < cb.y or (ca.y == cb.y and ca.x < cb.x))
	for p in pairs:
		o.enemy_cells.append(p[0])
		o.enemy_units.append(p[1])
	for c: Vector2i in r.start_heights:
		o.start_heights[fit.cell(c)] = r.start_heights[c]
	for p: Dictionary in r.props:
		o.props.append({"scene": p["scene"], "xform": fit.xform * (p["xform"] as Transform3D)})
	for gp: Dictionary in r.grid_props:
		var rec := gp.duplicate()
		rec["cells"] = fit.cells(gp["cells"])
		o.grid_props.append(rec)
	for c: Vector2i in r.surface:
		o.surface[fit.cell(c)] = r.surface[c]
	for c: Vector2i in r.decks:
		o.decks[fit.cell(c)] = r.decks[c]
	for c: Vector2i in r.bare:
		o.bare[Grid.upper(fit.cell(Grid.base(c))) if Grid.is_upper(c) else fit.cell(c)] = true
	for pair: Array in r.ladders:
		o.ladders.append(pair.map(func(c: Vector2i) -> Vector2i: return Grid.upper(fit.cell(Grid.base(c))) if Grid.is_upper(c) else fit.cell(c)))
	return o
