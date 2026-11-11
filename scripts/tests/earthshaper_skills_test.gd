extends SceneTree
## godot --headless --path . -s res://scripts/tests/earthshaper_skills_test.gd  Expect FAILS 0.
## The Earthshaper's skills of 2026-11-12 (docs/backlog/earthshaper_skills.md): channeled stone (pillar, wall, raised ground,
## overhang) and Bound skills from it, height, pushes, Armor, and Petrified, Sunk, Ironhide, Earth Mantle and Stoneform.
## Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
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
	_test_catalog()
	_test_ground()
	_test_bound()
	_test_spells()
	_test_support()
	_test_payoffs()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, -20, 0, 0, 0]   # DEX -20: even a natural 20 fails its save
	u._uncapped_hp = 400
	u.max_hp = 400
	u.hp = 400
	u.ap = 4.0
	u.physical_armor = 0
	u.max_physical_armor = 20
	u.magic_barrier = 0
	return u

func _arena(units: Array) -> Battle:
	var g := Grid.new()
	for x in 12:
		for y in 9:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

func _shaper(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"tremor": 2}
	u.skill_slots = 20
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	return b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"earthshaper" and s.personal_to == "" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Earthshaper has its 20", count == 20)
	_check("Stone Skin is cut", SkillCatalog.by_id(&"stone_skin") == null)
	_check("Stone Fist (Garth) and Mudslide stay", SkillCatalog.by_id(&"stone_fist") != null and SkillCatalog.by_id(&"mudslide") != null)

func _test_ground() -> void:
	var u := _shaper([&"stone_pillar"])
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("stone pillar: a channeled tile of stone", _use(b, u, &"stone_pillar", Vector2i(3, 1)) and b.field.surface_at(Vector2i(3, 1)) == &"stone")
	_check("stone pillar: nothing walks through it", b.occupied(u).has(Vector2i(3, 1)) and not b._free_tile(Vector2i(3, 1)))
	_check("stone pillar: nothing sees through it", b._fog_between(Vector2i(1, 1), Vector2i(5, 1)))
	var w := _shaper([&"earthen_wall"])
	var b2 := _arena([w, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("earthen wall: 3 tiles across", _use(b2, w, &"earthen_wall", Vector2i(4, 1)) and b2.own_stone(w).size() == 3)
	var r := _shaper([&"raise_ground", &"overhang"])
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var b3 := _arena([r, ally, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("raise ground: a unit on it stands a level higher", _use(b3, r, &"raise_ground", Vector2i(3, 2)) and ally.height == 1)
	var o := _shaper([&"overhang"])
	var under := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var b4 := _arena([o, under, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_use(b4, o, &"overhang", Vector2i(3, 2))
	_check("overhang: ranged attacks at units under it are screened", b4._wind_wall_between(Vector2i(9, 2), under.cell))

func _test_bound() -> void:
	var u := _shaper([&"stone_pillar", &"spike_up", &"stone_step", &"shrapnel", &"shield_slab", &"raise_ground", &"rockslide"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, foe])
	_check("bound: nothing without your stone", not _use(b, u, &"spike_up", foe.cell))
	_use(b, u, &"stone_pillar", Vector2i(3, 1))
	var hp := foe.hp
	_check("spike up: a unit next to your stone", _use(b, u, &"spike_up", foe.cell) and foe.hp < hp)
	_check("stone step: up onto your pillar, a level higher", _use(b, u, &"stone_step", Vector2i(3, 1)) and u.cell == Vector2i(3, 1) and u.height == 1)
	u.cell = Vector2i(1, 1)
	u.height = 0
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	b.units.append(ally)
	_check("shield slab: a guard", _use(b, u, &"shield_slab", u.cell) and u.guards.has(&"slab"))
	_check("shield slab: ranged attacks at an ally by your stone are screened", b._wind_wall_between(Vector2i(9, 2), ally.cell))
	var archer := _bare(Unit.Side.ENEMY, Vector2i(9, 2))
	b._spend_slab(archer, ally)
	_check("shield slab: one attack uses it", not u.guards.has(&"slab"))
	var h2 := foe.hp
	_check("shrapnel: break your stone, hitting those next to it", _use(b, u, &"shrapnel", Vector2i(3, 1)) and foe.hp < h2 and b.field.surface_at(Vector2i(3, 1)) == &"")
	var r := _shaper([&"raise_ground", &"rockslide"], Vector2i(1, 6))
	var on := _bare(Unit.Side.ENEMY, Vector2i(4, 6))
	var b2 := _arena([r, on])
	_use(b2, r, &"raise_ground", Vector2i(3, 6))
	_check("rockslide: units on your raised ground slide off", _use(b2, r, &"rockslide", Vector2i(8, 6), 2) and on.cell == Vector2i(6, 6))

func _test_spells() -> void:
	var u := _shaper([&"boulder", &"collapse", &"pebble_shot", &"rift"])
	var first := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var second := _bare(Unit.Side.ENEMY, Vector2i(6, 1))
	var b := _arena([u, first, second])
	_check("boulder: it charges", _use(b, u, &"boulder", Vector2i(7, 1)) and b.is_charging(u))
	var h1 := first.hp
	var h2 := second.hp
	b._resolve_cast(b.pending_cast_of(u))
	_check("boulder: the first unit down the line is hit and pushed", first.hp < h1 and second.hp == h2 and first.cell == Vector2i(5, 1))
	_check("collapse: the tile under it sinks a level", _use(b, u, &"collapse", second.cell) and b.field.surface_at(second.cell) == &"sunken" and second.height == -1)
	u.battery.clear()
	b.current = u
	u.ap = 4.0
	u.earned_energy = false
	var hp := first.hp
	_check("pebble shot: a small hit that earns a pip", b.use_ability(u, SkillCatalog.by_id(&"pebble_shot"), first.cell) and first.hp < hp and u.energy_held() == 1)
	var r := _shaper([&"rift"], Vector2i(1, 5))
	var above := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var below := _bare(Unit.Side.ENEMY, Vector2i(4, 6))
	var b2 := _arena([r, above, below])
	_check("rift: units next to the line are pushed away from it", _use(b2, r, &"rift", Vector2i(4, 5)) and above.cell == Vector2i(3, 3) and below.cell == Vector2i(4, 7))

func _test_support() -> void:
	var u := _shaper([&"earthen_lift", &"ironhide", &"granite_guard", &"earth_mantle", &"stoneform"])
	var a := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var b := _arena([u, a, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("earthen lift: onto a tile beside it, raised a level", _use(b, u, &"earthen_lift", a.cell) and a.cell != Vector2i(3, 1) and a.height == 1)
	var ac := Rules.armor_class(a)
	_check("ironhide: +2 AC", _use(b, u, &"ironhide", a.cell) and Rules.armor_class(a) > ac)
	a.physical_armor = 0
	_check("granite guard: Physical Armor back", _use(b, u, &"granite_guard", a.cell) and a.physical_armor > 0)
	a.physical_armor = 20
	_check("earth mantle: Armor over its max", _use(b, u, &"earth_mantle", a.cell, 3) and a.physical_armor > 20 and a.physical_armor <= 30)
	_check("stoneform: on an ally", _use(b, u, &"stoneform", a.cell) and a.has_status(Tuning.STATUS_STONEFORM))
	_check("stoneform: it can't walk", a.walk_budget() == 0)
	a.physical_armor = 0
	a.hp = 400
	b._apply_damage(null, a, 20, {}, Ability.DamageType.MAGICAL)
	_check("stoneform: half damage", a.hp == 390)

func _test_payoffs() -> void:
	var u := _shaper([&"petrify", &"sink"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	e.fracture_stacks = 1
	b._consume_stacks(SkillCatalog.by_id(&"petrify"), e, {"success": false}, {}, u)
	var walk := e.walk_budget()
	e.statuses.clear()
	_check("petrified I: it walks less", walk < e.walk_budget())
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"petrify"), e, {"success": false}, {}, u)
	_check("petrified II: it can't walk", e.status_in(&"petrified") == &"petrified_2" and e.walk_budget() == 0)
	e.statuses.clear()
	e.fracture_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"petrify"), e, {"success": false}, {}, u)
	e.hp = 400
	b._apply_damage(null, e, 20, {}, Ability.DamageType.MAGICAL)
	_check("petrified III: half damage until its turn", e.hp == 390)
	_check("petrified III: it loses its turn", b._iced_turn(e))
	var boss := _bare(Unit.Side.ENEMY, Vector2i(9, 8))
	boss.stun_resist = true
	boss.fracture_stacks = 5
	b.units.append(boss)
	b._consume_stacks(SkillCatalog.by_id(&"petrify"), boss, {"success": false}, {}, u)
	_check("a boss gets Petrified II for III", boss.status_in(&"petrified") == &"petrified_2")
	e.statuses.clear()
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"sink"), e, {"success": false}, {}, u)
	_check("sink: Sunk II counts 2 levels lower", e.status_in(&"sunk") == &"sunk_2" and e.height == -2)
