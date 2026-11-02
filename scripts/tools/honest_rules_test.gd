extends SceneTree
## godot --headless -s res://scripts/tools/honest_rules_test.gd  (roadmap Phase 1). Expect FAILS 0.
## Every number on screen does something: AC lowers hit chance.
const Ability = preload("res://scripts/battle/ability.gd")
const AttackForecast = preload("res://ui/attack_forecast.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_ac()
	_test_resistance()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _fighter() -> Unit:
	return Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO)

func _test_resistance() -> void:
	var u := _fighter()
	u.magic_resistance = -0.1
	_check("Disrupt raises damage", int(u.take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 11)
	var f := _fighter()
	f.magic_resistance = Tuning.RESISTANCE_MIN
	_check("floor is 1.5x", int(f.take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 15)
	_check("zero resistance changes nothing", int(_fighter().take_damage(10, Ability.DamageType.MAGICAL)["after_resistance"]) == 10)
	var d := _fighter()
	d.magic_resistance = Tuning.RESISTANCE_MIN
	var spell := Ability.new()
	spell.damage_type = Ability.DamageType.MAGICAL
	var split: Dictionary = UnitView._soak(d, spell, 10)
	_check("forecast matches real damage at the floor", int(split["armor"]) + int(split["barrier"]) + int(split["hp"]) == 15)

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
	_check("forecast matches rules", int(AttackForecast.build(attacker, target, a, Rules.Mode.NORMAL)["hit"]) == base - 18)
