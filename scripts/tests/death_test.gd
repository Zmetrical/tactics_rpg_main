extends SceneTree
## godot --headless --path . -s res://scripts/tests/death_test.gd  (roadmap Phase 7). Expect FAILS 0.
## Down, rescue, crystals, named recruits. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const BoardAI = preload("res://scripts/board/board_ai.gd")
const BoardState = preload("res://scripts/board/board_state.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Crystals = preload("res://scripts/progression/crystals.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const Recruit = preload("res://scripts/progression/recruit_logic.gd")
const Recruits = preload("res://data/run/recruits.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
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
	_test_crystals()
	_test_names()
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
	var arc := _fire_arc()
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

func _member(file: String) -> Object:
	var m := BoardActor.Member.new()
	m.unit_data = load("res://data/units/%s.tres" % file)
	m.current_hp = m.unit_data.max_hp
	m.equipment = Equipment.new()
	Classes.apply_limits(m.equipment, Classes.id_of(m))
	return m

func _item(file: String) -> Resource:
	return load("res://data/items/%s.tres" % file)

func _test_crystals() -> void:
	var board := BoardState.new()
	var ring := _item("copper_ring")
	Crystals.drop(board, 7, "Bram", Vector2i(2, 2), [ring])
	_check("crystal_holds_worn_gear", board.crystals[7][0]["items"] == [ring] and board.crystals[7][0]["name"] == "Bram")
	var bag := Inventory.new()
	_check("collecting_moves_gear_to_the_bag", Crystals.collect(board, 7, board.crystals[7][0], bag) and bag.items().size() == 1 and not board.crystals.has(7))
	var full := Inventory.new()
	while full.add(_item("greataxe").duplicate()) != null:
		pass
	var axe: Resource = _item("greataxe").duplicate()
	Crystals.drop(board, 8, "Hild", Vector2i.ZERO, [axe])
	_check("full_bag_leaves_the_crystal", not Crystals.collect(board, 8, board.crystals[8][0], full) and board.crystals[8][0]["items"] == [axe])
	var rival := BoardActor.new()
	rival.party = [_member("mage")]
	Crystals.drop(board, 9, "Kit", Vector2i.ZERO, [_item("longsword").duplicate(), _item("quarterstaff").duplicate()])
	var taken := Crystals.rival_takes(board, 9)
	for it in taken:
		BoardAI._gain_item(rival, it)
	_check("rival_takes_a_crystal_on_arrival", taken.size() == 2 and not board.crystals.has(9))
	_check("taken_gear_is_marked_for_return", taken[0].has_meta(Crystals.FROM_CRYSTAL))
	_check("rival_wears_what_it_can_and_carries_the_rest", rival.items.any(func(it) -> bool: return it.display_name == "Longsword"))
	var party := ["a", "b", "c"]
	var flasks := [1, 2, 3]
	Crystals.remove_member(party, flasks, 1)
	_check("flasks_stay_with_their_owners", party == ["a", "c"] and flasks == [1, 3])
	var m := _member("mage")
	var u := PartyUnit.build(m, Vector2i.ZERO)
	var worn: Object = Classes.rebuild_worn(m, u)
	_check("write_back_keeps_limits", worn.limit_label == "Mage" and not worn.try_equip(_item("longsword"), Equipment.Slot.PRIMARY).ok)

func _test_names() -> void:
	_check("eight_recruits_two_per_class", Recruits.TABLE.size() == 8)
	for path: String in ["fighter", "ranger", "mage", "acolyte"]:
		_check("two_of: %s" % path, Recruits.TABLE.filter(func(r) -> bool: return r["unit"] == "res://data/units/%s.tres" % path).size() == 2)
	var word := RegEx.create_from_string("(?i)\\b(when|if|instead)\\b")
	for row: Dictionary in Recruits.TABLE:
		var skill := SkillCatalog.by_id(row["skill"])
		_check("personal_skill_exists: %s" % row["name"], skill != null and skill.personal_to == row["name"])
		_check("no_personal_skill_uses_rule_text: %s" % row["name"], skill != null and word.search(skill.effect_text) == null)
	var bram := _member("fighter")
	bram.member_name = "Bram"
	var other := _member("fighter")
	other.member_name = "Hild"
	var bash := SkillCatalog.by_id(&"shield_bash")
	_check("personal_skill_is_only_theirs", PartyUnit.build(bram, Vector2i.ZERO).knows(bash) and not PartyUnit.build(other, Vector2i.ZERO).knows(bash))
	var hire := BoardActor.Member.new()
	hire.equipment = Equipment.new()
	Recruit.fill(hire, {"unit": "res://data/units/mage.tres", "level": 1, "price": 0, "taken": false}, ["Sera"])
	_check("recruit_gets_their_name", hire.member_name == "Odo")
	var third := BoardActor.Member.new()
	third.equipment = Equipment.new()
	Recruit.fill(third, {"unit": "res://data/units/mage.tres", "level": 1, "price": 0, "taken": false}, ["Sera", "Odo"])
	_check("after_both_a_spare_name", third.member_name != "" and third.member_name != "Sera")
	var named := PartyUnit.build(bram, Vector2i.ZERO)
	_check("unit_shows_name_and_class", named.unit_name == "Bram" and named.title == "Fighter")
	_check("spare_names_use_no_rng", Recruits.spare_name(1) == Recruits.spare_name(1 + Recruits.SPARE_NAMES.size()))
	_check("starting_units_are_named", Recruits.STARTING.size() == 3)


## Flame Arc as it was, a fire area that reads Cinder's ground and catches allies (cut from the catalog on 2026-11-11).
func _fire_arc() -> SkillDef:
	var s := SkillDef.new()
	s.skill_id = &"test_flame_arc"
	s.display_name = "Test Flame Arc"
	s.discipline = &"cinder"
	s.roll = Ability.Roll.SAVE
	s.stat = Ability.Stat.INT
	s.save_stat = Ability.Stat.DEX
	s.damage_type = Ability.DamageType.MAGICAL
	s.damage_dice = "2d6"
	s.range_tiles = 2
	s.area_radius = 1
	s.cooldown_turns = 1
	s.ap_cost = 2.0
	s.ground = &"fire"
	return s
