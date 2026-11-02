extends SceneTree
## godot --headless --path . -s res://scripts/tools/death_test.gd  (roadmap Phase 7). Expect FAILS 0.
## Down, rescue, crystals, named recruits. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const E := Unit.Side.ENEMY
const P := Unit.Side.PLAYER

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_down()
	_test_rescue()
	_test_ai()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _grid() -> Grid:
	var g := Grid.new()
	for x in 12:
		for y in 10:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _unit(file: String, side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/%s.tres" % file), side, cell)
	u.movement = u.move_range
	u.ap = u.max_ap
	return u

func _battle(units: Array) -> Battle:
	var typed: Array[Unit] = []
	typed.assign(units)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	return Battle.new(_grid(), typed, rng)

## Brings `u` to 0 HP through the real damage path.
func _fell(b: Battle, u: Unit) -> Dictionary:
	u.physical_armor = 0
	u.magic_barrier = 0
	u.physical_resistance = 0.0
	u.magic_resistance = 0.0
	return b._apply_damage(null, u, u.hp + 50, {})

func _test_down() -> void:
	var a := _unit("fighter", P, Vector2i(2, 2))
	var ally := _unit("mage", P, Vector2i(9, 9))
	var foe := _unit("orc", E, Vector2i(3, 2))
	var b := _battle([a, ally, foe])
	var r := _fell(b, a)
	_check("player_goes_down_not_dead", a.is_down() and not a.is_alive() and a.down_turns == Tuning.DOWN_TURNS)
	_check("a_downed_result_doesnt_hide_the_unit", not r["died"] and r["downed"])
	_check("down_holds_its_tile", b.occupied().has(a.cell))
	var e2 := _unit("orc", E, Vector2i(5, 5))
	var b2 := _battle([_unit("fighter", P, Vector2i.ZERO), e2])
	_check("enemy_still_dies", _fell(b2, e2)["died"] and not e2.is_down())
	var turns := a.down_turns
	a.ct = 100
	b._begin_turn(a)
	_check("counter_falls_on_its_own_turn", a.down_turns == turns - 1 and a.ct < 100)
	# fire does nothing to the Down
	b.field.apply(&"fire", [a.cell])
	var hp := a.hp
	var before := a.down_turns
	b._enter_ground(a, true)
	_check("fire_on_a_down_unit_does_nothing", a.hp == hp and a.down_turns == before and a.is_down())
	# Hits
	var axe: Ability = foe.abilities[0]
	_check("down_can_be_targeted_by_a_single_attack", b.victims_at(foe, axe, a.cell).has(a))
	var arc := SkillCatalog.by_id(&"flame_arc")
	_check("area_doesnt_hit_down", not b.victims_at(foe, arc, a.cell).has(a))
	var left := a.down_turns
	var hit := false
	for i in 40:
		foe.ap = foe.max_ap
		b.current = foe
		b._resolve(foe, axe, [a], a.cell)
		if a.down_turns < left or a.is_crystal:
			hit = true
			break
	_check("hit_takes_one_off_the_counter", hit)
	# Crystal
	var c := _unit("fighter", P, Vector2i(4, 4))
	var d := _unit("mage", P, Vector2i(7, 7))
	var f := _unit("orc", E, Vector2i(9, 2))
	var bc := _battle([c, d, f])
	var crystals := []
	bc.unit_crystal.connect(func(u: Unit) -> void: crystals.append(u))
	_fell(bc, c)
	for i in Tuning.DOWN_TURNS:
		c.ct = 100
		bc.current = null
		bc._begin_turn_for_down(c)
	_check("zero_becomes_crystal", c.is_crystal and not c.is_down() and crystals == [c])
	_check("a_crystal_frees_the_tile", not bc.occupied().has(c.cell))
	_check("crystal_cells_are_listed", bc.crystal_cells().has(Vector2i(4, 4)))
	# Ends
	var x := _unit("fighter", P, Vector2i(1, 1))
	var y := _unit("mage", P, Vector2i(1, 2))
	var z := _unit("orc", E, Vector2i(9, 9))
	var be := _battle([x, y, z])
	var endings := []
	be.battle_ended.connect(func(won: bool) -> void: endings.append(won))
	_fell(be, x)
	_check("one_down_doesnt_end_it", not be.check_end())
	_fell(be, y)
	be.check_end()
	be.check_end()
	_check("all_down_loses_once", endings == [false])
	var w := _unit("fighter", P, Vector2i(1, 1))
	var v := _unit("mage", P, Vector2i(1, 2))
	var t := _unit("orc", E, Vector2i(9, 9))
	var bw := _battle([w, v, t])
	endings = []
	bw.battle_ended.connect(func(won: bool) -> void: endings.append(won))
	_fell(bw, w)
	_fell(bw, t)
	bw.check_end()
	_check("win_with_someone_down", endings == [true] and w.is_down())

func _flasked(b: Battle, charges: Dictionary) -> void:
	b.rescue_flask = func(u: Unit, spend: bool) -> bool:
		if int(charges.get(u, 0)) <= 0:
			return false
		if spend:
			charges[u] -= 1
		return true

func _test_rescue() -> void:
	var fallen := _unit("fighter", P, Vector2i(5, 5))
	var helper := _unit("mage", P, Vector2i(5, 6))
	var far := _unit("mage", P, Vector2i(9, 9))
	var foe := _unit("orc", E, Vector2i(0, 0))
	var b := _battle([fallen, helper, far, foe])
	_fell(b, fallen)
	var charges := {helper: 1}
	b._refresh_scene_action(helper)
	_check("no_flask_callback_no_rescue", b.rescue_action_for(helper) == null)
	_flasked(b, charges)
	b.current = helper
	helper.ap = helper.max_ap
	b._refresh_scene_action(helper)
	var action: Ability = b.rescue_action_for(helper)
	_check("rescue_only_beside: offered", action != null and helper.abilities.has(action))
	b._refresh_scene_action(far)
	_check("rescue_only_beside: not from afar", b.rescue_action_for(far) == null)
	_check("rescue_needs_a_flask", b.rescue_action_for(_unit("mage", P, Vector2i(5, 4))) == null)
	helper.ap = 1.0
	_check("rescue_needs_2_ap", not b.use_ability(helper, action, fallen.cell))
	helper.ap = helper.max_ap
	var ap := helper.ap
	_check("rescue_works", b.use_ability(helper, action, fallen.cell))
	_check("rescue_stands_at_25_percent", fallen.is_alive() and not fallen.is_down() and fallen.hp == ceili(fallen.max_hp * Tuning.RESCUE_HP_RATIO))
	_check("rescue_spends_ap_and_flask", is_equal_approx(helper.ap, ap - Tuning.RESCUE_AP) and charges[helper] == 0)
	b._refresh_scene_action(helper)
	_check("rescue_is_gone_after", not helper.abilities.has(action))

func _test_ai() -> void:
	var foe := _unit("orc", E, Vector2i(5, 5))
	var fallen := _unit("fighter", P, Vector2i(5, 6))
	var healthy := _unit("fighter", P, Vector2i(4, 5))
	var b := _battle([foe, fallen, healthy])
	_fell(b, fallen)
	var plan := AiBrain.plan_turn(b, foe)
	_check("ai_prefers_a_living_target", plan["aim"] == healthy.cell)
	var lone := _unit("orc", E, Vector2i(5, 5))
	var down2 := _unit("fighter", P, Vector2i(5, 6))
	var other := _unit("fighter", P, Vector2i(11, 9))
	var b2 := _battle([lone, down2, other])
	_fell(b2, down2)
	plan = AiBrain.plan_turn(b2, lone)
	_check("ai_finishes_down_when_nothing_else", plan["aim"] == down2.cell and plan["ability"] != null)
	var saver := _unit("mage", P, Vector2i(3, 3))
	var hurt := _unit("fighter", P, Vector2i(3, 6))
	var far_foe := _unit("orc", E, Vector2i(11, 9))
	var b3 := _battle([saver, hurt, far_foe])
	_fell(b3, hurt)
	_flasked(b3, {saver: 1})
	plan = AiBrain.plan_turn(b3, saver)
	_check("ai_party_rescues", plan["ability"] != null and plan["aim"] == hurt.cell)
