extends SceneTree
## godot --headless --path . -s res://scripts/tests/warrior_skills_test.gd  Expect FAILS 0.
## The Warrior line's skill set of 2026-11-07 (docs/combat/skill_design.md) and its new riders: push, SPD cut, Challenge, swap, leap.
## Pure logic, never touches the run save.
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const WV = preload("res://scripts/battle/weapon_variants.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_catalog()
	_test_shove()
	_test_stagger()
	_test_challenge()
	_test_swap()
	_test_pounce()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, 0, 0, 0, 0]
	u._uncapped_hp = 400
	u.max_hp = 400
	u.hp = 400
	u.ap = 4.0
	return u

func _arena(units: Array) -> Battle:
	var g := Grid.new()
	for x in 9:
		for y in 9:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

## A Warrior holding a longsword that knows `id`, with Energy to pay for it.
func _warrior(id: StringName, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	u.discipline_ranks = {&"warrior": 2}
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i) -> bool:
	Rules.forced_d20 = 20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id), cell)
	Rules.forced_d20 = 0
	return ok

func _test_catalog() -> void:
	var set := 0
	for s: SkillDef in SkillCatalog.all():
		if s.discipline == &"warrior" and s.personal_to == "" and not s.instant:
			set += 1
	_check("the Warrior set has 15 skills, besides instants and personal ones", set == 15)
	_check("Leaping Strike's old id finds Lunge", SkillCatalog.by_id(&"leaping_strike") != null and SkillCatalog.by_id(&"leaping_strike").skill_id == &"lunge")
	_check("Iron Rebuke is cut", SkillCatalog.by_id(&"iron_rebuke") == null)
	_check("Counter Cut and Brace stay", SkillCatalog.by_id(&"counter_cut") != null and SkillCatalog.by_id(&"brace") != null)
	_check("Break Open and Skullsplitter spend stacks", SkillCatalog.by_id(&"break_open").consumes_stacks and SkillCatalog.by_id(&"skullsplitter").consumes_stacks)
	_check("Wide Cut pushes 2", SkillCatalog.by_id(&"wide_cut").push_tiles == 2)

func _test_shove() -> void:
	var u := _warrior(&"shove")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v])
	_check("shove: it can be used", _use(b, u, &"shove", v.cell))
	_check("shove: the target is pushed 1 tile straight back", v.cell == Vector2i(3, 1))

func _test_stagger() -> void:
	var u := _warrior(&"stagger")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v])
	var spd := v.spd
	_use(b, u, &"stagger", v.cell)
	_check("stagger: SPD 3 lower", v.spd == spd - 3)

func _test_challenge() -> void:
	var u := _warrior(&"challenge")
	var v := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	v.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	var ally := _bare(Unit.Side.PLAYER, Vector2i(6, 6))
	var b := _arena([u, v, ally])
	_check("challenge: it can be aimed 3 tiles away", _use(b, u, &"challenge", v.cell))
	_check("challenge: the target is Challenged by the user", WV.challenger_of(v) == u)
	_check("challenge: 25% less to anyone else", WV.incoming(b, v, ally, v.weapon_for(null).ability, 20) == 15)

func _test_swap() -> void:
	var u := _warrior(&"take_the_place")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(1, 4))
	var b := _arena([u, ally, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	_check("take the place: it swaps with an ally in a clear line", _use(b, u, &"take_the_place", ally.cell))
	_check("take the place: they trade tiles", u.cell == Vector2i(1, 4) and ally.cell == Vector2i(1, 1))
	var blocked := _warrior(&"take_the_place", Vector2i(3, 3))
	var far := _bare(Unit.Side.PLAYER, Vector2i(3, 6))
	var wall := _bare(Unit.Side.ENEMY, Vector2i(3, 5))
	b = _arena([blocked, far, wall])
	_check("take the place: not through a unit", not _use(b, blocked, &"take_the_place", far.cell))

func _test_pounce() -> void:
	var u := _warrior(&"pounce")
	var v := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, v])
	var hp := v.hp + v.physical_armor
	_check("pounce: it reaches an enemy Move tiles away", _use(b, u, &"pounce", v.cell))
	_check("pounce: it lands on the free tile next to it", u.cell == Vector2i(4, 1))
	_check("pounce: then strikes", v.hp + v.physical_armor < hp)
