extends SceneTree
## godot --headless -s res://scripts/tests/status_tier_test.gd  Expect FAILS 0.
## Skills that consume stacks: what each tier spends, what it does, and what it adds to the cooldown (docs/combat/defense_system.md).
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var fails := 0


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


func _init() -> void:
	_test_spending()
	_test_effects()
	_test_cooldown()
	_test_stun()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)


func _unit(file: String, side: int, cell := Vector2i.ZERO) -> Unit:
	return Unit.new(load("res://data/units/%s.tres" % file), side, cell)


func _battle(units: Array) -> Battle:
	var g := Grid.new()
	for x in 6:
		for y in 6:
			g.set_tile(Vector2i(x, y), 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	return Battle.new(g, units, rng)


func _test_spending() -> void:
	var u := _unit("goblin", Unit.Side.ENEMY)
	u.armor_shred_stacks = 7
	_check("7 stacks land Broken", int(u.apply_cascading_status(Unit.StatusCategory.PHYSICAL)["tier"]) == Unit.StatusTier.BROKEN)
	_check("Broken spends 5", u.armor_shred_stacks == 2)
	u.fracture_stacks = 3
	_check("3 stacks land Crippled", int(u.apply_cascading_status(Unit.StatusCategory.MAGICAL)["tier"]) == Unit.StatusTier.CRIPPLED)
	_check("Crippled spends 3", u.fracture_stacks == 0)
	var before := u.magic_resistance
	u.armor_shred_stacks = 2
	_check("2 stacks land Weakened", int(u.apply_cascading_status(Unit.StatusCategory.PHYSICAL)["tier"]) == Unit.StatusTier.WEAKENED)
	_check("Weakened spends nothing", u.armor_shred_stacks == 2)
	_check("Weakened lowers the other resistance", u.magic_resistance < before)


func _test_effects() -> void:
	var u := _unit("mage", Unit.Side.PLAYER)
	var spell := SkillCatalog.by_id(&"glacial_spike")
	var cost := spell.ap_cost_for_tier(1)
	u.statuses[&"movement_cripple"] = Tuning.TIER2_TURNS
	u.start_turn()
	_check("Slowed halves the tiles per AP", is_equal_approx(u.tiles_per_ap(), u.move_range * 0.25))
	u.start_turn()
	_check("Slowed is gone a turn later", is_equal_approx(u.tiles_per_ap(), u.move_range * 0.5))
	u.statuses[&"cast_cripple"] = Tuning.TIER2_TURNS
	_check("Strained adds AP", is_equal_approx(u.ap_cost_of(spell), cost + Tuning.STRAINED_AP))
	u.statuses.erase(&"cast_cripple")
	u.ap = 8.0
	u.statuses[&"silence"] = Tuning.TIER3_TURNS
	_check("Silence blocks magic", u.silenced_from(spell))
	_check("Silence leaves physical skills", not u.silenced_from(SkillCatalog.by_id(&"exploit")))
	u.start_turn()
	_check("Silence lasts through the next turn", u.has_status(&"silence"))
	u.start_turn()
	_check("Silence ends after it", not u.has_status(&"silence"))


## A physical skill on the shared cascade with a cooldown of 2, so the extra the tier adds stays under COOLDOWN_MAX.
func _cascade_consumer() -> SkillDef:
	var s := SkillDef.new()
	s.display_name = "Test Consumer"
	s.roll = Ability.Roll.ATTACK
	s.damage_type = Ability.DamageType.PHYSICAL
	s.damage_dice = "1d6"
	s.range_tiles = 1
	s.cooldown_turns = 2
	s.consumes_stacks = true
	return s

func _test_cooldown() -> void:
	for row: Array in [[0, 0], [3, 1], [5, 2]]:
		var user := _unit("fighter", Unit.Side.PLAYER)
		var target := _unit("orc", Unit.Side.ENEMY, Vector2i(1, 0))
		target.max_hp = 500
		target.hp = 500
		var b := _battle([user, target])
		var skill := _cascade_consumer()
		var landed := false
		for _i in 40:
			target.armor_shred_stacks = row[0]
			target.statuses.clear()
			user.cooldowns.clear()
			user.spend(skill)
			var before: int = user.cooldown_left(skill)
			var spent: Array = [false]
			b.damage_dealt.connect(func(_a, _v, _n, info: Dictionary) -> void: spent[0] = info["hit"], CONNECT_ONE_SHOT)
			b._resolve(user, skill, [target], target.cell)
			if spent[0]:
				landed = true
				_check("%d stacks: cooldown +%d" % [row[0], row[1]], user.cooldown_left(skill) == before + row[1])
				break
			_check("a miss spends nothing and adds nothing", target.armor_shred_stacks == row[0] and user.cooldown_left(skill) == before)
		_check("a hit landed with %d stacks" % row[0], landed)
	var no_cd := _unit("fighter", Unit.Side.PLAYER)
	var free := SkillCatalog.by_id(&"exploit")
	no_cd.lengthen_cooldown(free, 2)
	no_cd.start_turn()
	_check("a skill with no cooldown of its own still waits", no_cd.on_cooldown(free))
	no_cd.start_turn()
	no_cd.start_turn()
	_check("and comes back", not no_cd.on_cooldown(free))


func _test_stun() -> void:
	var u := _unit("fighter", Unit.Side.PLAYER)
	var other := _unit("orc", Unit.Side.ENEMY, Vector2i(3, 3))
	var b := _battle([u, other])
	u.statuses[&"stun"] = Tuning.TIER3_TURNS
	u.ct = 100
	other.ct = 100   # due next, whichever unit is faster
	var first: Array = [null]
	b.turn_started.connect(func(who: Unit) -> void:
		if first[0] == null:
			first[0] = who)
	b._begin_turn(u)
	_check("Stun loses the turn: the next unit goes first", first[0] == other)
	_check("Stun ends with the lost turn", not u.has_status(&"stun"))
	var boss := _unit("fighter", Unit.Side.PLAYER)
	boss.stun_resist = true
	boss.statuses[&"stun"] = Tuning.TIER3_TURNS
	boss.ap = 8.0
	var b2 := _battle([boss, _unit("orc", Unit.Side.ENEMY, Vector2i(3, 3))])
	var boss_turn: Array = [false]
	b2.turn_started.connect(func(who: Unit) -> void: boss_turn[0] = boss_turn[0] or who == boss)
	b2._begin_turn(boss)
	_check("A boss keeps its turn", boss_turn[0])
	_check("A boss loses AP instead", boss.ap < 8.0)
	_check("Consumers are tagged", SkillCatalog.by_id(&"glacial_spike").consumes_stacks and not SkillCatalog.by_id(&"lunge").consumes_stacks)
