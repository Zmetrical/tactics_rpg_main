extends SceneTree
## godot --headless --path . -s res://scripts/tests/blocked_shot_test.gd  Expect FAILS 0.
## Blocked shots (docs/decisions/2026-11-27-preview-look-in-game.md). Pure rules, never touches the run save.
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var fails := 0


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


func _unit(file: String, side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/%s.tres" % file).duplicate(), side, cell)
	u.ap = u.max_ap
	return u


## A ranger at (1, 2) and a goblin at (5, 2) on a flat 8 x 5 field, with `shape` done to the grid between them.
func _setup(shape: Callable) -> Array:
	var g := Grid.new()
	for x in 8:
		for y in 5:
			g.set_tile(Vector2i(x, y), 0)
	shape.call(g)
	var archer := _unit("ranger", Unit.Side.PLAYER, Vector2i(1, 2))
	var foe := _unit("goblin", Unit.Side.ENEMY, Vector2i(5, 2))
	var units: Array[Unit] = [archer, foe]
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var b := Battle.new(g, units, rng)
	for u: Unit in units:
		u.height = g.height_at(u.cell)
	return [b, archer, foe]


func _init() -> void:
	var open := _setup(func(_g: Grid) -> void: pass)
	var b: Battle = open[0]
	var bow = (open[1] as Unit).abilities.filter(func(a) -> bool: return Battle.flies(a))
	_check("the ranger has an attack that flies", not bow.is_empty())
	var shot = bow[0]
	_check("a clear line is not blocked", b.blocked_shot(open[1], shot, Vector2i(5, 2)) == Battle.NO_STOP and b.victims_at(open[1], shot, Vector2i(5, 2)).has(open[2]))
	var cases := {
		"a wall": func(g: Grid) -> void: g.set_tile(Vector2i(3, 2), 0, true),
		"a prop that blocks shots": func(g: Grid) -> void: g.add_prop(1, [Vector2i(3, 2)], true, true, true),
		"higher ground": func(g: Grid) -> void: g.set_tile(Vector2i(3, 2), 2),
	}
	for label: String in cases:
		var s := _setup(cases[label])
		var sb: Battle = s[0]
		_check("%s blocks, there" % label, sb.blocked_shot(s[1], shot, Vector2i(5, 2)) == Vector2i(3, 2))
		_check("%s: the target is not a victim" % label, sb.victims_at(s[1], shot, Vector2i(5, 2)).is_empty())
	var low := _setup(func(g: Grid) -> void: g.add_prop(1, [Vector2i(3, 2)], true, false, true))
	_check("a prop that only blocks walking does not", (low[0] as Battle).blocked_shot(low[1], shot, Vector2i(5, 2)) == Battle.NO_STOP)
	var next := _setup(func(_g: Grid) -> void: pass)
	_check("never to the next tile", (next[0] as Battle).blocked_shot(next[1], shot, Vector2i(2, 2)) == Battle.NO_STOP)
	var area: Resource = shot.duplicate()
	area.area_radius = 1
	_check("an area is not a flying shot", not Battle.flies(area))
	# firing a blocked shot: allowed, AP spent, the target unhurt
	var fired := _setup(cases["a wall"])
	var fb: Battle = fired[0]
	var archer: Unit = fired[1]
	var foe: Unit = fired[2]
	fb.start()
	fb.current = archer
	fb.state = Battle.State.WAIT_INPUT
	archer.ap = archer.max_ap
	var hp := foe.hp
	var ap := archer.ap
	var used := fb.use_ability(archer, shot, foe.cell)
	_check("a blocked shot can be fired", used)
	_check("it costs the action and hurts nobody", archer.ap < ap and foe.hp == hp)
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
