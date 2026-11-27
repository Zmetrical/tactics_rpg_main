extends SceneTree
## godot --headless --path . -s res://scripts/tests/floors_test.gd  Expect FAILS 0.
## Two floors (docs/superpowers/plans/2026-11-27-structures-as-terrain.md). Pure rules and statics, never touches the run save.
const Grid = preload("res://scripts/battle/grid.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const KitGround = preload("res://scripts/explore/kit_ground.gd")
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const LocationLoader = preload("res://scripts/explore/location_loader.gd")
const MAP := "res://scripts/tests/maps/floors.tscn"

var fails := 0


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


## 5 x 3, ground height 1, a deck of height `deck` over x = 1..3 on row 1, a height-3 pillar at each end of that row.
func _field(deck: int) -> Grid:
	var g := Grid.new()
	for x in 5:
		for y in 3:
			g.set_tile(Vector2i(x, y), 1)
	g.set_tile(Vector2i(0, 1), 3)
	g.set_tile(Vector2i(4, 1), 3)
	for x in [1, 2, 3]:
		g.set_deck(Vector2i(x, 1), deck)
	return g


func _to(g: Grid, c: Vector2i, jump: int) -> Array:
	return g.steps_from(c, jump).map(func(s: Array) -> Vector2i: return s[0])


func _grid_tests() -> void:
	var g := _field(4)
	_check("walks under the deck", g.reach(Vector2i(1, 0), 6, 1, {})["dist"].has(Vector2i(2, 1)))
	_check("steps from the pillar onto the deck", _to(g, Vector2i(0, 1), 1).has(Grid.upper(Vector2i(1, 1))))
	_check("no climb from the ground to the deck", not _to(g, Vector2i(2, 0), 1).has(Grid.upper(Vector2i(2, 1))))
	g.add_ladder(Vector2i(2, 0), Grid.upper(Vector2i(2, 1)))
	_check("the ladder goes up for 2", g.reach(Vector2i(2, 0), 6, 1, {})["dist"].get(Grid.upper(Vector2i(2, 1))) == 2)
	_check("and down", _to(g, Grid.upper(Vector2i(2, 1)), 1).has(Vector2i(2, 0)))
	_check("same tile, other floor, is distance 1", Grid.distance(Vector2i(2, 1), Grid.upper(Vector2i(2, 1))) == 1)
	_check("distance ignores the floor otherwise", Grid.distance(Vector2i(0, 0), Grid.upper(Vector2i(2, 1))) == 3)
	_check("a cell is itself", Grid.distance(Grid.upper(Vector2i(2, 1)), Grid.upper(Vector2i(2, 1))) == 0)
	_check("base of a deck cell is its ground cell", Grid.base(Grid.upper(Vector2i(0, 1))) == Vector2i(0, 1) and Grid.is_upper(Grid.upper(Vector2i(0, 1))))
	_check("a left-edge neighbour of a deck cell is still upper", Grid.is_upper(Grid.upper(Vector2i(0, 1)) + Vector2i(-1, 0)))
	var low := _field(2)
	_check("low headroom closes the ground", not low.is_walkable(Vector2i(2, 1)) and g.is_walkable(Vector2i(2, 1)))


func _map_tests() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var r: MapLoader.MapResult = MapLoader.build(MAP, load("res://data/biomes/plains.tres"), rng, 4)
	_check("the two-floor map loads", r.valid)
	if not r.valid:
		return
	_check("three deck cells at height 4", r.decks.size() == 3 and r.decks.get(Vector2i(2, 3)) == 4)
	_check("one ladder, two bare cells", r.ladders.size() == 1 and r.bare.size() == 2)
	var g: Grid = MapLoader.grid_of(r, 2)["grid"]
	_check("heights 4 to 6 read", g.height_at(Vector2i(4, 0)) == 4 and g.height_at(Vector2i(5, 0)) == 5 and g.height_at(Vector2i(0, 1)) == 6)
	_check("the grid has the deck and the ladder", g.height_at(Grid.upper(Vector2i(3, 3))) == 4 and _to(g, Vector2i(1, 3), 1).has(Grid.upper(Vector2i(2, 3))))
	var fit = LocationLoader._Fit.new(r.width, r.height, false, 1)
	var o: MapLoader.MapResult = LocationLoader._turn_map(r, fit)
	var turned: Vector2i = fit.cell(Vector2i(2, 3))
	_check("a turned room turns its decks", o.decks.get(turned) == 4 and turned != Vector2i(2, 3))
	_check("and its ladders and bare cells", o.ladders[0] == [fit.cell(Vector2i(1, 3)), Grid.upper(turned)] and o.bare.has(fit.cell(Vector2i(5, 5))))


func _draw_tests() -> void:
	var g := _field(4)
	var up := Grid.upper(Vector2i(2, 1))
	_check("a deck cell is drawn over its tile", Stage3D.cell_to_world(up, 4) == Vector3(2, 4 * Stage3D.STEP, 1))
	var down := Vector3(0, -1, 0)
	_check("a ray from above picks the deck", Stage3D.pick_cell(Vector3(2, 10, 1), down, g) == up)
	_check("and the ground when the deck is skipped", Stage3D.pick_cell(Vector3(2, 10, 1), down, g, {up: true}) == Vector2i(2, 1))
	_check("a deck's mask bit does not widen the ground mask", KitGround.ground_mask(g, []).get_width() == 5)


func _init() -> void:
	_grid_tests()
	_map_tests()
	_draw_tests()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
