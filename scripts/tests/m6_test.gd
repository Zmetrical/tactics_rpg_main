extends SceneTree
## godot --headless --path . -s res://scripts/tests/m6_test.gd  (docs/direction/polish_roadmap.md M6). Expect FAILS 0
## Undo move and the found lessons. Never touches the run save.
const Battle = preload("res://scripts/battle/battle.gd")
const FoundText = preload("res://data/run/found_text.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var fails := 0


func _check(label: String, ok: bool) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var g := Grid.new()
	for x in 12:
		for y in 12:
			g.set_tile(Vector2i(x, y), 0)
	var p := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i(1, 1))
	var e := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i(10, 10))
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var b := Battle.new(g, [p, e], rng)
	b.current = p
	b.state = Battle.State.WAIT_INPUT
	p.ap = 4.0
	_check("nothing to take back before walking", not b.can_undo_move() and not b.undo_move())
	await b.move_unit(p, Vector2i(3, 1))
	_check("the walk happened", p.cell == Vector2i(3, 1) and p.ap < 4.0)
	await b.move_unit(p, Vector2i(3, 2))
	_check("a second walk spends more", p.cell == Vector2i(3, 2) and p.moved)
	_check("it can be taken back", b.can_undo_move())
	_check("undo works", b.undo_move())
	_check("the whole turn's walking comes back", p.cell == Vector2i(1, 1) and p.ap == 4.0 and not p.moved)
	_check("only once", not b.undo_move())

	await b.move_unit(p, Vector2i(2, 1))
	p.hp -= 1
	_check("hurt on the way: no undo", not b.undo_move() and p.cell == Vector2i(2, 1))
	p.hp += 1

	var seen := {}
	for i in 40:
		var line := FoundText.lesson_for(i)
		if line != "":
			seen[line] = true
	_check("every lesson comes up once", seen.size() == FoundText.LESSONS.size())
	_check("the first place has no lesson", FoundText.lesson_for(1) == "")
	_check("past the last lesson there are none", FoundText.lesson_for(200) == "")

	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
