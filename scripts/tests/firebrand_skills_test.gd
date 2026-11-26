extends SceneTree
## godot --headless --path . -s res://scripts/tests/firebrand_skills_test.gd  Expect FAILS 0.
## The Firebrand after the rework of 2026-11-15, the duelist mage (docs/backlog/firebrand_skills.md, "Rework"): Sweet Spot
## shapes, Advantage on fire, the Aura and Nova Orbs, the Strikes and sprays, the moves and the payoffs. Never touches the run save.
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
	_test_shapes()
	_test_advantage()
	_test_orbs()
	_test_sprays()
	_test_bound()
	_test_moves()
	_test_aim()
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

func _brand(ids: Array, cell := Vector2i(1, 4)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"cinder": 2}
	u.skill_slots = 40
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, dir := Vector2i.ZERO) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	Rules.forced_d20 = 1
	var ok := b.use_ability(u, SkillCatalog.by_id(id), cell, false, null, dir)
	Rules.forced_d20 = 0
	return ok

func _ticks(b: Battle, n: int) -> void:
	for i in n:
		b._tick_objects()

func _sk(id: StringName) -> SkillDef:
	return SkillCatalog.by_id(id)

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"firebrand" and s.personal_to == "" and not s.instant:
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Firebrand has its 26", count == 26)
	for id: StringName in [&"halo", &"lighthouse", &"glare", &"noon_beam", &"eclipse", &"dazzle_turn", &"moth_to_flame", &"afterimage", &"transfix", &"overexposure"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	_check("Flash stays", SkillCatalog.by_id(&"flash") != null)

func _test_shapes() -> void:
	var u := _brand([&"flame_sweep"])
	var b := _arena([u])
	var east := Vector2i(5, 4)
	var sweep := b.duel_shape(u, _sk(&"flame_sweep"), east)
	_check("flame sweep: 3 then 5 wide; row 2 is the Sweet Spot", sweep["cells"].size() == 8 and sweep["sweet"].size() == 5 and sweep["sweet"].has(Vector2i(3, 6)))
	var pincer := b.duel_shape(u, _sk(&"pincer_spray"), east)
	_check("pincer spray: two 3-tile arms; the tips are Sweet Spots", pincer["cells"].size() == 6 and pincer["sweet"] == [Vector2i(4, 7), Vector2i(4, 1)])
	b._aim_dir = Vector2i(0, -1)
	var corner := b.duel_shape(u, _sk(&"corner_flare"), Vector2i(3, 4))
	_check("corner flare: an L of 4, the corner the Sweet Spot, the side clicked", corner["cells"] == [Vector2i(2, 4), Vector2i(3, 4), Vector2i(3, 3), Vector2i(3, 2)] and corner["sweet"] == [Vector2i(3, 4)])
	var mid := _brand([&"hollow_ring"], Vector2i(5, 4))
	var ring := _arena([mid]).duel_shape(mid, _sk(&"hollow_ring"), mid.cell)
	_check("hollow ring: a square ring 2 out, 16 tiles, all Sweet Spots", ring["cells"].size() == 16 and ring["sweet"].size() == 16 and ring["cells"].has(mid.cell + Vector2i(2, 2)) and not ring["cells"].has(mid.cell + Vector2i(1, 1)))
	var oven: Dictionary = b.duel_shape(u, _sk(&"slow_roast"), east)["strikes"][0]
	_check("slow roast: a 3x3 oven centred 3 ahead, its middle the Sweet Spot", oven["cells"].size() == 9 and oven["sweet"] == [u.cell + Vector2i(3, 0)] and oven["cells"].has(u.cell + Vector2i(2, 1)) and oven["cells"].has(u.cell + Vector2i(4, -1)))
	var fork: Dictionary = b.duel_shape(u, _sk(&"fanning_flames"), east)["strikes"][0]
	_check("fanning flames: a fork of 3 prongs from 2 ahead, the tips Sweet Spots", fork["cells"].size() == 7 and fork["sweet"].size() == 3 and fork["sweet"].has(u.cell + Vector2i(4, 2)) and fork["sweet"].has(u.cell + Vector2i(4, 0)))
	var hairpin: Array = b.duel_shape(u, _sk(&"boomerang_arc"), east)["strikes"]
	_check("boomerang arc: out 3 straight, back on the line beside it", hairpin[0]["cells"] == [u.cell + Vector2i(1, 0), u.cell + Vector2i(2, 0), u.cell + Vector2i(3, 0)] and (hairpin[1]["cells"] as Array).all(func(c: Vector2i) -> bool: return absi(c.y - u.cell.y) == 1))
	var cres := b.duel_shape(u, _sk(&"crescent"), east)
	_check("crescent: 5 tiles 2 away, the middle 3 Sweet Spots", cres["cells"].size() == 5 and cres["sweet"].size() == 3)
	var near := _bare(Unit.Side.ENEMY, Vector2i(2, 4))
	var spot := _bare(Unit.Side.ENEMY, Vector2i(3, 6))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 5))
	var hb := _arena([u, near, spot, mate])
	_check("flame sweep: hits the enemies in it, not allies", _use(hb, u, &"flame_sweep", east) and near.hp < 400 and spot.hp < 400 and mate.hp == 400)
	hb._sweet_now = [spot.cell]
	_check("a Sweet Spot hit is two die steps up (1d6 to 1d10); off it, none", Rules.steps_dice("1d6", Tuning.SWEET_STEPS) == "1d10" and hb._radiant_mods(u, near, _sk(&"flame_sweep"), 3) == 3)
	hb._sweet_now = []

func _test_advantage() -> void:
	var u := _brand([&"flame_sweep"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var all := [u, e]
	e.standing_on = &"fire"
	_check("advantage: a target on fire", Rules.weapon_condition(u, e, _sk(&"flame_sweep"), all) != "")
	e.standing_on = &"oil"
	_check("advantage: not on oil", Rules.weapon_condition(u, e, _sk(&"flame_sweep"), all) == "")
	e.add_status(&"kindled", 2)
	_check("advantage: Kindled counts as fire", Rules.weapon_condition(u, e, _sk(&"flame_sweep"), all) != "")

func _test_orbs() -> void:
	var u := _brand([&"conjure_aura_orb", &"conjure_nova_orb", &"flame_sweep"], Vector2i(1, 4))
	var by := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var b := _arena([u, by])
	_check("aura orb: on a free tile within 3", _use(b, u, &"conjure_aura_orb", Vector2i(2, 2)) and not b._free_tile(Vector2i(2, 2)) and b.occupied().has(Vector2i(2, 2)))
	_ticks(b, Tuning.PULSE_TICKS)
	_check("aura orb: each Pulse it flashes the tiles beside it", by.hp < 400)
	_ticks(b, Tuning.PULSE_TICKS * 2)
	_check("aura orb: 3 HP, 1 lost every 10 ticks", b.orbs_of(u).is_empty())
	# detonator
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var db := _arena([u, foe])
	_use(db, u, &"conjure_aura_orb", Vector2i(3, 4))
	_use(db, u, &"flame_sweep", Vector2i(5, 4))   # row 2 passes through the orb
	_check("aura orb: a Firebrand spell through it detonates it, a Nova on the enemies near", db.orbs_of(u, &"aura_orb").is_empty() and foe.hp < 400)
	# extender
	var far := _bare(Unit.Side.ENEMY, Vector2i(6, 5))
	var eb := _arena([u, far])
	_use(eb, u, &"conjure_nova_orb", Vector2i(4, 4))
	_check("nova orb: a Sweet Spot spell aimed nearer it starts from it", eb.duel_shape(u, _sk(&"flame_sweep"), Vector2i(8, 4))["origin"] == Vector2i(4, 4))
	_use(eb, u, &"flame_sweep", Vector2i(8, 4))
	_check("nova orb: the shape reaches from it", far.hp < 400 and not eb.orbs_of(u, &"nova_orb").is_empty())
	var nova: Dictionary = eb.orbs_of(u, &"nova_orb")[0]
	var hp := int(nova["hp"])
	eb._orb_pass(u, [nova["cell"]])
	_check("nova orb: a spell through it costs it 1 HP; it doesn't explode", int(nova["hp"]) == hp - 1 and eb.board_objects.has(nova))

func _test_sprays() -> void:
	var u := _brand([&"catherine_wheel", &"slow_roast", &"crossfire", &"conjure_nova_orb", &"conjure_aura_orb", &"spiral_lick"])
	var a := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var c := _bare(Unit.Side.ENEMY, Vector2i(1, 7))
	var b := _arena([u, a, c])
	_check("catherine wheel: Strikes on the timeline", _use(b, u, &"catherine_wheel", Vector2i(5, 4)))
	_ticks(b, 4)
	_check("catherine wheel: the spoke sweeps ahead round to the side", a.hp < 400 and c.hp < 400)
	var r := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var rb := _arena([u, r])
	_use(rb, u, &"slow_roast", Vector2i(5, 4))
	_ticks(rb, Tuning.ROAST_TICKS - 1)
	_check("slow roast: nothing before 6 ticks", r.hp == 400)
	_ticks(rb, 1)
	_check("slow roast: then the fan, with nothing left on the ground", r.hp < 400 and rb.board_objects.filter(func(o: Dictionary) -> bool: return o["kind"] == &"seq").is_empty() and rb.field.surface_at(r.cell) == &"")
	var x := _bare(Unit.Side.ENEMY, Vector2i(2, 4))
	var xb := _arena([u, x])
	_check("crossfire: needs an orb", not _use(xb, u, &"crossfire", Vector2i(5, 4)))
	_use(xb, u, &"conjure_aura_orb", Vector2i(2, 2))
	var ash := xb.duel_shape(u, _sk(&"crossfire"), Vector2i(5, 4))
	_check("crossfire: the Aura Orb works too", not ash.is_empty() and ash["strikes"][0]["sweet"] == [Vector2i(2, 4)])
	xb.board_objects.clear()
	_use(xb, u, &"conjure_nova_orb", Vector2i(2, 2))
	var sh := xb.duel_shape(u, _sk(&"crossfire"), Vector2i(5, 4))
	_check("crossfire: the lines cross; the crossing is the Sweet Spot", not sh.is_empty() and sh["strikes"][0]["sweet"] == [Vector2i(2, 4)])
	_use(xb, u, &"crossfire", Vector2i(5, 4))
	_ticks(xb, Tuning.SPRAY_TICKS)
	_check("crossfire: both lines burst together", x.hp < 400)

func _test_bound() -> void:
	var u := _brand([&"conjure_aura_orb", &"conjure_nova_orb", &"closing_nova", &"flicker_lines", &"wheel_nova"], Vector2i(1, 1))
	var ring3 := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var b := _arena([u, ring3])
	_use(b, u, &"conjure_aura_orb", Vector2i(2, 3))
	_check("flicker lines: on your Aura Orb", _use(b, u, &"flicker_lines", Vector2i(2, 3)) and b.orbs_of(u, &"aura_orb")[0]["mode"] == &"flicker")
	_check("closing nova: detonates your Aura Orb", _use(b, u, &"closing_nova", Vector2i(2, 3)) and b.orbs_of(u, &"aura_orb").is_empty())
	_ticks(b, 1)
	_check("closing nova: the ring at radius 3 first", ring3.hp < 400)
	_check("closing nova: needs an Aura Orb", not _use(b, u, &"closing_nova", Vector2i(2, 3)))
	var w := _bare(Unit.Side.ENEMY, Vector2i(6, 2))
	var v := _brand([&"conjure_nova_orb", &"wheel_nova"], Vector2i(5, 4))
	var wb := _arena([v, w])
	_use(wb, v, &"conjure_nova_orb", Vector2i(6, 4))
	_check("wheel nova: on your Nova Orb", _use(wb, v, &"wheel_nova", Vector2i(6, 4)))
	_ticks(wb, Tuning.PULSE_TICKS)
	_check("wheel nova: the half-ring 2 round it", w.hp < 400)

func _test_moves() -> void:
	var u := _brand([&"conjure_nova_orb", &"orb_throw", &"recall", &"twin_orbs", &"light_step", &"pyre_rush", &"flare_hop", &"decoy_orb"], Vector2i(1, 4))
	var e := _bare(Unit.Side.ENEMY, Vector2i(6, 5))
	var line := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var b := _arena([u, e, line])
	_use(b, u, &"conjure_nova_orb", Vector2i(4, 4))
	_check("orb throw: your orb, then a tile within 4", _use(b, u, &"orb_throw", Vector2i(4, 4), Vector2i(2, 0)) and b.orbs_of(u)[0]["cell"] == Vector2i(6, 4) and e.hp < 400)
	_check("recall: the orb flies back along the line, hitting on the way", _use(b, u, &"recall", Vector2i(6, 4)) and line.hp < 400 and Grid.distance(b.orbs_of(u)[0]["cell"], u.cell) == 1)
	var orb_cell: Vector2i = b.orbs_of(u)[0]["cell"]
	_check("twin orbs: a second Nova Orb near yours", _use(b, u, &"twin_orbs", orb_cell + Vector2i(0, 2)) and b.orbs_of(u, &"nova_orb").size() == 2)
	b._ranger_turn_end(u)
	_check("twin orbs: the twin goes when your turn ends", b.orbs_of(u, &"nova_orb").size() == 1)
	var start := u.cell
	orb_cell = b.orbs_of(u)[0]["cell"]
	_check("light step: you and the orb trade places", _use(b, u, &"light_step", orb_cell) and u.cell == orb_cell and b.orbs_of(u)[0]["cell"] == start)
	_check("decoy orb: on your orb", _use(b, u, &"decoy_orb", b.orbs_of(u)[0]["cell"]))
	var hp := int(b.orbs_of(u)[0]["hp"])
	_check("decoy orb: the next hit on you lands on the orb", b._decoy_takes(u) and int(b.orbs_of(u)[0]["hp"]) == hp - 1 and not b._decoy_takes(u))
	var r := _brand([&"pyre_rush", &"flare_hop"], Vector2i(1, 1))
	var crossed := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var rb := _arena([r, crossed])
	_check("pyre rush: a dash through a line, striking whoever you cross", _use(rb, r, &"pyre_rush", Vector2i(4, 1)) and r.cell == Vector2i(4, 1) and crossed.hp < 400)
	_check("pyre rush: not past 3 tiles", not _use(rb, r, &"pyre_rush", Vector2i(8, 1)))
	_check("flare hop: leap over a unit to a free tile", _use(rb, r, &"flare_hop", Vector2i(1, 1)) and r.cell == Vector2i(1, 1))

## What aiming offers: orb skills only your orb, conjures only a free tile, Twin Orbs near your Nova Orb, Throw's landings.
func _test_aim() -> void:
	var u := _brand([&"conjure_nova_orb", &"orb_throw", &"recall", &"twin_orbs", &"flame_sweep"], Vector2i(1, 4))
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var b := _arena([u, e])
	_check("aim: orb throw has nothing to aim at with no orb", not Rules.legal_aim(u, _sk(&"orb_throw"), u.cell, Vector2i(2, 4)))
	_check("aim: a conjure can't go on a unit", not Rules.legal_aim(u, _sk(&"conjure_nova_orb"), u.cell, e.cell))
	_check("aim: a conjure goes on a free tile in range", Rules.legal_aim(u, _sk(&"conjure_nova_orb"), u.cell, Vector2i(2, 5)))
	_use(b, u, &"conjure_nova_orb", Vector2i(4, 4))
	_check("aim: orb throw takes your orb", Rules.legal_aim(u, _sk(&"orb_throw"), u.cell, Vector2i(4, 4)))
	_check("aim: orb throw refuses a tile with no orb", not Rules.legal_aim(u, _sk(&"orb_throw"), u.cell, Vector2i(2, 4)))
	_check("aim: recall refuses a tile with no orb", not Rules.legal_aim(u, _sk(&"recall"), u.cell, e.cell))
	_check("aim: twin orbs near your Nova Orb, not near you", Rules.legal_aim(u, _sk(&"twin_orbs"), u.cell, Vector2i(5, 5)) and not Rules.legal_aim(u, _sk(&"twin_orbs"), u.cell, Vector2i(1, 5)))
	_check("aim: a spell can't aim at your own tile", not Rules.legal_aim(u, _sk(&"flame_sweep"), u.cell, u.cell))
	var u2 := _brand([&"conjure_aura_orb", &"closing_nova", &"flicker_lines"], Vector2i(1, 1))
	var b2 := _arena([u2])
	_use(b2, u2, &"conjure_aura_orb", Vector2i(3, 2))
	var ao: Dictionary = b2.orbs_of(u2)[0]
	_check("aim: an Aura Orb's next Pulse is the 4 tiles beside it, one countdown on the orb", b2.orb_pulse_cells(ao).size() == 4 and b2.orb_pulse_tiles().size() == 4 and b2.tremor_marks().filter(func(m: Dictionary) -> bool: return m["cell"] == ao["cell"]).size() == 1)
	var closing := b2.duel_shape(u2, _sk(&"closing_nova"), Vector2i(3, 2))
	_check("aim: closing nova previews its 3 rings, a Pulse apart", (closing["strikes"] as Array).size() == 3 and b2.aim_marks(u2, _sk(&"closing_nova"), Vector2i(3, 2)).size() > 0)
	_check("aim: flicker lines previews the lines through the orb", b2.aim_cells(u2, _sk(&"flicker_lines"), Vector2i(3, 2)).size() >= 6)
	_check("aim: a Sweet Spot spell aimed near the Nova Orb shows it starts there", b.aim_origins(u, _sk(&"flame_sweep"), Vector2i(6, 4)) == [Vector2i(4, 4)] and b.aim_origins(u, _sk(&"flame_sweep"), Vector2i(1, 6)).is_empty())
	var lands := b.throw_landings(Vector2i(4, 4))
	_check("aim: throw lands on free tiles within 4 of the orb", not lands.is_empty() and not lands.has(e.cell) and not lands.has(Vector2i(4, 4)) and lands.all(func(c: Vector2i) -> bool: return Grid.distance(c, Vector2i(4, 4)) <= 4))

func _test_payoffs() -> void:
	var u := _brand([&"cauterize", &"kindle", &"flame_veil"], Vector2i(1, 4))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 5))
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _arena([u, mate, e])
	mate.add_status(&"exposed", 2)
	mate.add_status(&"wet", 2)
	e.fracture_stacks = 3
	_check("cauterize: hits and spends every Fracture", _use(b, u, &"cauterize", e.cell) and e.hp < 400 and e.fracture_stacks == 0)
	_check("cauterize: at 3 or more, the ally's bad statuses all end", not mate.has_status(&"exposed") and not mate.has_status(&"wet"))
	e.fracture_stacks = 1
	_use(b, u, &"kindle", e.cell)
	_check("kindle: Kindled at 1-2", e.has_status(&"kindled"))
	_check("flame veil: +4 Barrier until your next turn", _use(b, u, &"flame_veil", u.cell) and u.defense_buff(false) == 4)
