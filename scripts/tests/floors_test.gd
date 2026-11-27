extends SceneTree
## godot --headless --path . -s res://scripts/tests/floors_test.gd  Expect FAILS 0.
## Two floors (docs/superpowers/plans/2026-11-27-structures-as-terrain.md). Pure rules and statics, never touches the run save.
const Grid = preload("res://scripts/battle/grid.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const KitGround = preload("res://scripts/explore/kit_ground.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const SpellGeo = preload("res://scripts/spells/spell_geometry.gd")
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
	# a tile with no surface of its own is the region's ground: no edge between it and a tile named so
	g.surface[Vector2i(2, 0)] = "grass"
	_check("unnamed ground joins the named", int(KitGround.ground_mask(g, [], "grass").get_pixel(1, 0).r * 255.0 + 0.5) & 2 != 0)
	_check("and stays apart from another ground", int(KitGround.ground_mask(g, [], "dry").get_pixel(1, 0).r * 255.0 + 0.5) & 2 == 0)


func _battle(g: Grid, a_cell: Vector2i, b_cell: Vector2i) -> Array:
	var a := Unit.new(load("res://data/units/ranger.tres").duplicate(), Unit.Side.PLAYER, a_cell)
	var b := Unit.new(load("res://data/units/goblin.tres").duplicate(), Unit.Side.ENEMY, b_cell)
	var units: Array[Unit] = [a, b]
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var battle := Battle.new(g, units, rng)
	for u: Unit in units:
		u.height = g.height_at(u.cell)
		u.hp = 40
	return [battle, a, b]


## 8 x 3, ground 1, a deck of height 4 over x = 2..4 on row 1.
func _span() -> Grid:
	var g := Grid.new()
	for x in 8:
		for y in 3:
			g.set_tile(Vector2i(x, y), 1)
	for x in [2, 3, 4]:
		g.set_deck(Vector2i(x, 1), 4)
	return g


func _rule_tests() -> void:
	var g := _span()
	var up := func(x: int) -> Vector2i: return Grid.upper(Vector2i(x, 1))
	var b: Battle = _battle(g, Vector2i(0, 0), Vector2i(7, 0))[0]
	_check("a deck stops a shot at the unit under it", b.shot_stop(up.call(3), Vector2i(3, 1)) != Battle.NO_STOP)
	_check("and one from under it at a deck further on", b.shot_stop(Vector2i(2, 1), up.call(4)) != Battle.NO_STOP)
	_check("a shot along the deck is clear", b.shot_stop(up.call(2), up.call(4)) == Battle.NO_STOP)
	_check("a shot under the deck is clear", b.shot_stop(Vector2i(0, 1), Vector2i(6, 1)) == Battle.NO_STOP)
	_check("a unit at a deck's near edge can be shot from the ground", b.shot_stop(Vector2i(0, 1), up.call(2)) == Battle.NO_STOP)
	var across := SpellGeo.line(up.call(2), Vector2i(7, 1))
	_check("a line between floors has tiles and ends at its target", across.size() == 5 and across[-1] == Vector2i(7, 1) and across.all(func(c: Vector2i) -> bool: return g.has_tile(c)))
	_check("a line on a deck stays on it", SpellGeo.line(up.call(2), up.call(4)) == [up.call(3), up.call(4)])
	# pushed off the side of the deck: one tile, two levels of fall past the first
	var fall := _battle(_span(), Vector2i(0, 0), Vector2i(7, 0))
	var fb: Battle = fall[0]
	var pusher: Unit = fall[1]
	var victim: Unit = fall[2]
	pusher.cell = up.call(3) + Vector2i(0, 0)
	pusher.height = 4
	victim.cell = up.call(4)
	victim.height = 4
	var before := victim.hp + victim.physical_armor
	fb._push(pusher, victim, {})
	var lost := before - victim.hp - victim.physical_armor
	_check("pushed off a deck's end, it lands on the ground", victim.cell == Vector2i(5, 1) and victim.height == 1)
	_check("a three level drop hurts 2d4", lost >= 2 and lost <= 8)
	var level := _span()
	level.set_tile(Vector2i(5, 1), 4)
	var even := _battle(level, Vector2i(0, 0), Vector2i(7, 0))
	(even[1] as Unit).cell = up.call(3)
	(even[1] as Unit).height = 4
	(even[2] as Unit).cell = up.call(4)
	(even[2] as Unit).height = 4
	var hp := (even[2] as Unit).hp
	(even[0] as Battle)._push(even[1], even[2], {})
	_check("a level tile at the deck's end: it steps across, unhurt", (even[2] as Unit).cell == Vector2i(5, 1) and (even[2] as Unit).hp == hp)
	var full := _battle(_span(), Vector2i(0, 0), Vector2i(5, 1))
	var third := Unit.new(load("res://data/units/goblin.tres").duplicate(), Unit.Side.ENEMY, up.call(4))
	third.height = 4
	(full[0] as Battle).units.append(third)
	(full[1] as Unit).cell = up.call(3)
	(full[1] as Unit).height = 4
	(full[0] as Battle)._push(full[1], third, {})
	_check("an occupied landing blocks the push", third.cell == up.call(4))
	_check("the fighter line jumps 2, the ranger 1", load("res://data/units/fighter.tres").jump == 2 and load("res://data/units/ranger.tres").jump == 1 and load("res://data/units/orc.tres").jump == 2)


func _init() -> void:
	var tall := MapLoader.MapResult.new()
	tall.rows = MapLoader._rows(3, 1, {Vector2i(0, 0): 10, Vector2i(1, 0): 9, Vector2i(2, 0): 10}, {}, tall)
	var tg: Grid = MapLoader.grid_of(tall, 2)["grid"]
	_check("height 10 survives the row text", tg.height_at(Vector2i(0, 0)) == 10 and tg.height_at(Vector2i(1, 0)) == 9 and tg.height_at(Vector2i(2, 0)) == 10)
	# A lane to a blocked exit goes back to its junction; the rest of the village's streets stay.
	var lanes: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(2, 2), Vector2i(2, 3)]
	var kept := preload("res://scripts/explore/location_dress.gd")._without_closed(lanes, [[Vector2i(0, 1)]])
	_check("a blocked exit takes its lane back to the junction", kept.size() == 5 and not kept.has(Vector2i(1, 1)) and kept.has(Vector2i(2, 1)))
	_grid_tests()
	_map_tests()
	_draw_tests()
	_rule_tests()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
