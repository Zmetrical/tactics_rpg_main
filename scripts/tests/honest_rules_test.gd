extends SceneTree
## godot --headless -s res://scripts/tests/honest_rules_test.gd  (roadmap Phase 1). Expect FAILS 0.
## Every number on screen does something: AC lowers hit chance.
const Ability = preload("res://scripts/battle/ability.gd")
const AttackForecast = preload("res://ui/hud/attack_forecast.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const ActorScript = preload("res://scripts/board/board_actor.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const P = preload("res://data/run/progression_tuning.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_ac()
	_test_resistance()
	_test_skills_reachable()
	_test_encounter_curve()
	_test_warlord_sprite()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _fighter() -> Unit:
	return Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO)

func _test_resistance() -> void:
	var u := _fighter()
	u.magic_barrier = 0
	u.barrier_delta = -Tuning.WEAKENED_POINTS
	_check("Weakened raises damage", int(u.take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 12)
	var f := _fighter()
	f.magic_barrier = -1000
	_check("floor is 1.5x", int(f.take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 15)
	var z := _fighter()
	z.magic_barrier = 0
	_check("zero Barrier changes nothing", int(z.take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 10)
	var a := _fighter()
	a.physical_armor = 15
	_check("15 Armor halves a physical hit", int(a.take_damage(10)["after_resistance"]) == 5)
	_check("the curve: 14 points cut 48%", roundi(Unit.cut_for(14) * 100.0) == 48)
	var d := _fighter()
	d.magic_barrier = -1000
	var spell := Ability.new()
	spell.damage_type = Ability.DamageType.MAGICAL
	var core: int = UnitView._core_damage(d, spell, 10)
	_check("forecast matches real damage at the floor", core == 15 and int(d.take_damage(10, Ability.DamageType.MAGICAL)["to_core"]) == core)

func _member(path: String) -> Object:
	var m := ActorScript.Member.new()
	m.unit_data = load(path)
	m.current_hp = int(m.unit_data.max_hp)
	m.equipment = Equipment.new()
	return m

func _test_skills_reachable() -> void:
	_check("8 disciplines", P.DISCIPLINES.size() == 8)
	for id in Discipline.ids():
		_check("%s offered" % id, P.DISCIPLINES.has(id))
	var m := _member("res://data/units/fighter.tres")
	m.rank_bonus[&"rogue"] = 1
	var u: Unit = PartyUnit.build(m, Vector2i.ZERO)
	var names := u.learned_skills().map(func(a): return a.display_name)
	_check("rank reaches a skill", names.has("Exploit"))
	_check("rank 2 stays locked", not names.has("Vanish"))
	var before := u.learned_skills().size()
	for s in SkillCatalog.all():
		u.learn(s)
	_check("no duplicates", u.learned_skills().size() == before)
	m.rank_bonus[&"warrior"] = 5
	m.rank_bonus[&"rogue"] = 5
	m.rank_bonus[&"ranger"] = 5
	var full: Unit = PartyUnit.build(m, Vector2i.ZERO)
	_check("full memory loses nothing", full.learned_skills().size() > full.memorized_skills().size())

func _test_encounter_curve() -> void:
	var deep := RunMap.MapNode.new()
	deep.board_depth = 50
	var enc := EncounterBuilder.build(deep, RandomNumberGenerator.new())
	_check("extra enemies capped", enc["enemy_scale"]["extra_enemies"] == EncounterBuilder.MAX_EXTRA_ENEMIES)
	var short: Resource = load("res://data/biomes/ridge.tres").duplicate()
	var one: Array[Resource] = [load("res://data/units/goblin.tres")]
	short.enemy_roster = one
	var boss := EncounterBuilder.scaled_biome(short, {"boss": true, "extra_enemies": 0, "roster": []})
	_check("short roster still fills escorts", boss.enemy_roster.size() == 1 + EncounterBuilder.BOSS_ESCORTS)
	_check("warlord leads", boss.enemy_roster[0].resource_path == EncounterBuilder.BOSS_UNIT)

func _test_warlord_sprite() -> void:
	_check("warlord has a character", UnitSprites.has_character("orc_warlord"))
	_check("warlord sheet loads", UnitSprites.sheet_for("orc_warlord") != null)

func _test_ac() -> void:
	var attacker := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var target := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ONE)
	var a := Ability.new()
	a.accuracy = 80
	var base := 80 + attacker.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX
	target.ac = 10
	_check("AC 10 has no effect", Rules.hit_chance(attacker, target, a) == base)
	target.ac = 16
	_check("AC 16 costs 18%", Rules.hit_chance(attacker, target, a) == base - 18)
	target.ac = 5
	_check("low AC gives no bonus", Rules.hit_chance(attacker, target, a) == base)
	target.ac = 99
	_check("hit chance floor holds", Rules.hit_chance(attacker, target, a) == Tuning.HIT_CHANCE_MIN)
	target.ac = 16
	_check("forecast matches rules", int(AttackForecast.build(attacker, target, a, Rules.Mode.NORMAL)["hit"]) == Rules.d20_chance(attacker, target, a))
