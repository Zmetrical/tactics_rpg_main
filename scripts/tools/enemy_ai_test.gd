extends SceneTree
## godot --headless --path . -s res://scripts/tools/enemy_ai_test.gd  (roadmap Phase 4). Expect FAILS 0.
## The scoring brain, enemy turns, the human roster, range display and the Warlord's horn. Never touches the run save.
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const AiRoles = preload("res://scripts/battle/ai_roles.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const W := 12
const H := 10

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_brain()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _grid() -> Grid:
	var g := Grid.new()
	for x in W:
		for y in H:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _item(file: String) -> Item:
	return load("res://data/items/%s.tres" % file)

## A unit of `file` with its own copy of the data, so a test can give it any role. `weapon` replaces its main hand.
func _unit(file: String, side: int, cell: Vector2i, role: StringName = &"", weapon: String = "") -> Unit:
	var data: Resource = load("res://data/units/%s.tres" % file).duplicate()
	data.ai_role = role
	var u := Unit.new(data, side, cell)
	u.movement = u.move_range
	u.ap = u.max_ap
	if weapon != "":
		u.equipment.mods.assign([5, 5, 5, 5, 5])
		u.equipment.unequip(Equipment.Slot.MAIN_HAND)
		u.equipment.try_equip(_item(weapon), Equipment.Slot.MAIN_HAND)
		u.mods.assign([u.data.str_mod, u.data.dex_mod, u.data.con_mod, u.data.int_mod, u.data.wis_mod])
	return u

func _battle(units: Array, g: Grid = null) -> Battle:
	var typed: Array[Unit] = []
	typed.assign(units)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var b := Battle.new(g if g != null else _grid(), typed, rng)
	for u: Unit in typed:
		u.height = b.grid.height_at(u.cell)
	return b

func _test_brain() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	# finishes_a_wounded_target
	var a := _unit("orc", E, Vector2i(5, 5), &"brawler")
	var healthy := _unit("fighter", P, Vector2i(5, 6))
	var hurt := _unit("fighter", P, Vector2i(4, 5))
	hurt.hp = 1
	var plan := AiBrain.plan_turn(_battle([a, healthy, hurt]), a)
	_check("finishes_a_wounded_target", plan["ability"] != null and plan["aim"] == hurt.cell)
	# hunter_prefers_the_caster
	a = _unit("goblin", E, Vector2i(5, 5), &"hunter", "dagger")
	var tank := _unit("fighter", P, Vector2i(5, 6))
	var caster := _unit("mage", P, Vector2i(4, 5))
	plan = AiBrain.plan_turn(_battle([a, tank, caster]), a)
	_check("hunter_prefers_the_caster", plan["aim"] == caster.cell)
	# marksman_takes_height
	var g := _grid()
	g.set_tile(Vector2i(3, 3), 1)
	a = _unit("goblin_archer", E, Vector2i(2, 3), &"marksman", "crossbow")
	var far := _unit("fighter", P, Vector2i(8, 3))
	plan = AiBrain.plan_turn(_battle([a, far], g), a)
	_check("marksman_takes_height", plan["cell"] == Vector2i(3, 3))
	# seeks_advantage
	a = _unit("goblin", E, Vector2i(4, 4), &"brawler", "dagger")
	var t := _unit("fighter", P, Vector2i(5, 5))
	t.facing = Vector2i(-1, 0)
	plan = AiBrain.plan_turn(_battle([a, t]), a)
	_check("seeks_advantage: stands behind", plan["cell"] == Vector2i(6, 5))
	# guard_stays_by_allies
	a = _unit("orc", E, Vector2i(5, 5), &"guard")
	var ally := _unit("goblin", E, Vector2i(5, 3))
	var distant := _unit("fighter", P, Vector2i(11, 9))
	plan = AiBrain.plan_turn(_battle([a, ally, distant]), a)
	_check("guard_stays_by_allies", Grid.distance(plan["cell"], ally.cell) == 1)
	# aoe_avoids_allies
	a = _unit("goblin", E, Vector2i(5, 3), &"caster")
	var near_foe := _unit("fighter", P, Vector2i(5, 5))
	var side_ally := _unit("goblin", E, Vector2i(4, 5))
	var arc := SkillCatalog.by_id(&"flame_arc")
	var b := _battle([a, near_foe, side_ally])
	var w := AiRoles.of(a)
	_check("aoe_avoids_allies", AiBrain.action_value(b, a, a.cell, arc, Vector2i(6, 5), w) > AiBrain.action_value(b, a, a.cell, arc, Vector2i(5, 5), w))
	# hurt_archer_backs_away
	a = _unit("goblin_archer", E, Vector2i(5, 5), &"marksman", "crossbow")
	a.hp = 1
	var melee := _unit("fighter", P, Vector2i(5, 7))
	plan = AiBrain.plan_turn(_battle([a, melee]), a)
	_check("hurt_archer_backs_away", Grid.distance(plan["cell"], melee.cell) > melee.move_range + 1)
	# brain_uses_no_rng
	b = _battle([a, melee])
	var before: int = b.rng.state
	AiBrain.plan_turn(b, a)
	_check("brain_uses_no_rng", b.rng.state == before)
	_check("brain leaves the unit where it was", a.cell == Vector2i(5, 5) and a.movement == a.move_range)
	# plan_turn_is_fast
	var crowd: Array = []
	for i in 6:
		crowd.append(_unit("fighter", P, Vector2i(1, 2 + i)))
		crowd.append(_unit("goblin", E, Vector2i(9, 2 + i)))
	b = _battle(crowd)
	var start := Time.get_ticks_usec()
	AiBrain.plan_turn(b, crowd[1])
	var ms := (Time.get_ticks_usec() - start) / 1000.0
	print("note  plan_turn took %.1f ms" % ms)
	_check("plan_turn_is_fast", ms < 50.0)
