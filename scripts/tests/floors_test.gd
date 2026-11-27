extends SceneTree
## godot --headless --path . -s res://scripts/tests/floors_test.gd  Expect FAILS 0.
## Two floors (docs/superpowers/plans/2026-11-27-structures-as-terrain.md). Pure rules and statics, never touches the run save.
const Grid = preload("res://scripts/battle/grid.gd")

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


func _init() -> void:
	_grid_tests()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
