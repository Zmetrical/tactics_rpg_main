extends SceneTree
## godot --headless --path . -s res://scripts/tests/floors_fight_test.gd  Expect FAILS 0 and no "SCRIPT ERROR ... battle/".
## Every skill aimed across two floors, then AI turns on the same field: no cell comes back from nowhere, no two units share one.
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")

var fails := 0


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


## 11 x 9 at height 1, a 3 x 5 deck of height 4 in the middle, a stair of tiles up to it on the west.
func _field() -> Grid:
	var g := Grid.new()
	for x in 11:
		for y in 9:
			g.set_tile(Vector2i(x, y), 1)
	for x in [4, 5, 6]:
		for y in range(2, 7):
			g.set_deck(Vector2i(x, y), 4)
	g.set_tile(Vector2i(2, 4), 2)
	g.set_tile(Vector2i(3, 4), 3)
	return g


func _unit(file: String, side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/%s.tres" % file).duplicate(), side, cell)
	u.ap = u.max_ap
	return u


func _battle(g: Grid, units: Array) -> Battle:
	var typed: Array[Unit] = []
	typed.assign(units)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var b := Battle.new(g, typed, rng)
	for u: Unit in typed:
		u.height = g.height_at(u.cell)
		u.hp = 400
	return b


## A cell of either floor that is really on or beside the map: tile arithmetic gone wrong lands near +-1000.
func _sane(c: Vector2i) -> bool:
	var at := Grid.base(c)
	return at.x > -40 and at.x < 60 and at.y > -40 and at.y < 60


func _aims() -> void:
	var up := func(x: int, y: int) -> Vector2i: return Grid.upper(Vector2i(x, y))
	var bad := {}
	var count := 0
	for from: Vector2i in [up.call(5, 4), Vector2i(1, 4), Vector2i(5, 3)]:
		for skill in SkillCatalog.all():
			var g := _field()
			var user := _unit("mage", Unit.Side.PLAYER, from)
			var foes := [_unit("goblin", Unit.Side.ENEMY, up.call(5, 5)), _unit("goblin", Unit.Side.ENEMY, Vector2i(7, 4)), _unit("orc", Unit.Side.ENEMY, Vector2i(5, 6))]
			var b := _battle(g, [user] + foes)
			for cell: Vector2i in g.heights.keys():
				if Grid.distance(from, cell) > 4:
					continue
				count += 1
				b.victims_at(user, skill, cell)
				for c: Vector2i in b.aim_cells(user, skill, cell) + b._ground_cells(skill, cell):
					if not _sane(c):
						bad[skill.skill_id] = "%s -> %s gave %s" % [from, cell, c]
	for id in bad:
		print("     %s: %s" % [id, bad[id]])
	_check("every skill's cells are real (%d aims)" % count, bad.is_empty())
	var g := _field()
	var b := _battle(g, [_unit("mage", Unit.Side.PLAYER, up.call(4, 2))])
	var area: Resource = null
	for skill in SkillCatalog.all():
		if skill.area_radius > 0 and not b._ground_cells(skill, up.call(5, 4)).is_empty():
			area = skill
			break
	if area != null:
		_check("an area aimed on a deck stays on it (%s)" % area.skill_id, b._ground_cells(area, up.call(5, 4)).filter(func(c: Vector2i) -> bool: return g.has_tile(c)).all(func(c: Vector2i) -> bool: return Grid.is_upper(c)))


## Aimed due south from a deck at a ground tile, a skill points the same way as on one floor (tile arithmetic across floors
## that forgets the floor offset swings it west).
func _directions() -> void:
	var swung := {}
	for skill in SkillCatalog.all():
		var shapes: Array = []
		for from: Vector2i in [Vector2i(5, 2), Grid.upper(Vector2i(5, 2))]:
			var g := _field()
			var user := _unit("mage", Unit.Side.PLAYER, from)
			var b := _battle(g, [user, _unit("goblin", Unit.Side.ENEMY, Vector2i(5, 8))])
			var xs := {}
			var to := Vector2i(5, 6) if Grid.is_upper(from) else from + Vector2i(0, 4)
			for c: Vector2i in b.aim_cells(user, skill, to) + b._ground_cells(skill, to):
				xs[signi(Grid.base(c).x - 5)] = true
			shapes.append(xs)
		if shapes[1].has(-1) and not shapes[0].has(-1):
			swung[skill.skill_id] = true
	if not swung.is_empty():
		print("     swung: %s" % [swung.keys()])
	_check("a cross-floor aim keeps its direction", swung.is_empty())
	_check("dir8 between floors", Battle.dir8(Grid.offset(Vector2i(5, 6), Grid.upper(Vector2i(5, 2)))) == Vector2i(0, 1))


func _turns() -> void:
	var g := _field()
	var up := func(x: int, y: int) -> Vector2i: return Grid.upper(Vector2i(x, y))
	var units := [_unit("fighter", Unit.Side.PLAYER, Vector2i(1, 4)), _unit("ranger", Unit.Side.PLAYER, up.call(4, 4)),
			_unit("mage", Unit.Side.PLAYER, Vector2i(1, 6)), _unit("goblin", Unit.Side.ENEMY, up.call(6, 3)),
			_unit("orc", Unit.Side.ENEMY, Vector2i(9, 4)), _unit("goblin_archer", Unit.Side.ENEMY, Vector2i(5, 4))]
	var b := _battle(g, units)
	var problems: Array[String] = []
	var floors := {}
	for turn in 60:
		var u: Unit = units[turn % units.size()]
		if not u.is_alive():
			continue
		u.ap = u.max_ap
		b.current = u
		b._run_ai(u)
		var seen := {}
		for o: Unit in units:
			if not o.is_alive():
				continue
			floors[Grid.is_upper(o.cell)] = true
			if seen.has(o.cell):
				problems.append("turn %d: two units on %s" % [turn, o.cell])
			seen[o.cell] = true
			if not g.has_tile(o.cell):
				problems.append("turn %d: %s on a missing cell %s" % [turn, o.unit_name, o.cell])
	for p in problems.slice(0, 8):
		print("     " + p)
	_check("60 AI turns keep everyone on a tile of their own", problems.is_empty())
	_check("units were seen on both floors", floors.size() == 2)


func _init() -> void:
	_aims()
	_directions()
	_turns()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
