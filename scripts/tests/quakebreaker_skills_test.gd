extends SceneTree
## godot --headless --path . -s res://scripts/tests/quakebreaker_skills_test.gd  Expect FAILS 0.
## The Quakebreaker after the owner's Tremor rework of 2026-11-12 (docs/backlog/quakebreaker_skills.md, "Rework"): waves and tick
## sequences, Dive and tunnels, the tremor and its charge modifiers, the wave Instants, Settle Down and Hourglass Armor.
## Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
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
	_test_catalog()
	_test_moves()
	_test_waves()
	_test_tremor()
	_test_instants()
	_test_support()
	_test_additions()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, -20, -20, 0, 0]   # DEX and CON -20: even a natural 20 fails its save
	u._uncapped_hp = 400
	u.max_hp = 400
	u.hp = 400
	u.ap = 4.0
	u.physical_armor = 0
	u.magic_barrier = 0
	return u

func _arena(units: Array) -> Battle:
	var g := Grid.new()
	for x in 14:
		for y in 10:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

func _breaker(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"tremor": 2}
	u.skill_slots = 30
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	u.reacted = false
	return b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)

func _ticks(b: Battle, n: int) -> void:
	for i in n:
		b._tick_objects()

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"quakebreaker" and s.personal_to == "" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Quakebreaker has its 27", count == 27)
	for id: StringName in [&"fissure", &"quake_zone", &"fault_line", &"epicenter", &"aftershock", &"grind", &"disrupt", &"groundbreaker", &"shatter_focus", &"faultfinder", &"funnel_wave"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	for id: StringName in [&"unsteady_1", &"shaken_2", &"cracked_1"]:
		_check("%s is gone from the statuses" % id, not Tuning.STATUS_FAMILY.has(id))

func _test_moves() -> void:
	var u := _breaker([&"rattle", &"dive", &"heavy_tread", &"slide"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var b := _arena([u, e, mate])
	_check("rattle: a 3x3, allies too", _use(b, u, &"rattle", Vector2i(3, 3)) and e.hp < 400 and mate.hp < 400)
	_check("rattle: physical, but its stacks are Fracture", e.fracture_stacks >= 1 and e.armor_shred_stacks == 0)
	var d := _breaker([&"dive"], Vector2i(1, 6))
	var near := _bare(Unit.Side.ENEMY, Vector2i(4, 7))
	var b2 := _arena([d, near])
	_check("dive: underground", _use(b2, d, &"dive", Vector2i(4, 6)) and d.has_status(Tuning.STATUS_BURROWED))
	_check("dive: no one can target you", b2.victims_at(near, SkillCatalog.by_id(&"rattle"), d.cell).is_empty())
	_ticks(b2, 6)
	_check("dive: out on the tile 6 ticks later, hitting those next to it", d.cell == Vector2i(4, 6) and not d.has_status(Tuning.STATUS_BURROWED) and near.hp < 400)
	var t := _breaker([&"heavy_tread"], Vector2i(1, 4))
	var ahead := _bare(Unit.Side.ENEMY, Vector2i(5, 5))
	var b3 := _arena([t, ahead])
	_check("heavy tread: dash 3 tiles in a line", _use(b3, t, &"heavy_tread", Vector2i(4, 4)) and t.cell == Vector2i(4, 4))
	_check("heavy tread: rubble behind, and the tile ahead's sides are hit", b3.field.surface_at(Vector2i(2, 4)) == &"rubble" and ahead.hp < 400)
	var s := _breaker([&"slide"], Vector2i(1, 8))
	var pushed := _bare(Unit.Side.ENEMY, Vector2i(3, 8))
	var b4 := _arena([s, pushed])
	_check("slide: it doesn't move at once", _use(b4, s, &"slide", pushed.cell) and pushed.cell == Vector2i(3, 8))
	_ticks(b4, 2)
	_check("slide: 2 tiles over 2 ticks", pushed.cell == Vector2i(5, 8))

func _test_waves() -> void:
	var u := _breaker([&"wavefront", &"closing_fault", &"fan_quake", &"resonance_trap", &"creeping_fault", &"collision_waves", &"bedrock_knock", &"counter_tide", &"echo_quake"], Vector2i(1, 4))
	var ring := _bare(Unit.Side.ENEMY, Vector2i(6, 4))   # 2 out on a straight lane from the wavefront's tile
	var diag := _bare(Unit.Side.ENEMY, Vector2i(5, 5))   # 2 out, off the lanes
	var b := _arena([u, ring, diag])
	_use(b, u, &"wavefront", Vector2i(4, 4))
	_ticks(b, 2)
	_check("wavefront: radius 1 first, 2 tiles out is not hit yet", diag.hp == 400)
	_ticks(b, 2)
	_check("wavefront: radius 2 at +4 hits off the lanes", diag.hp < 400)
	_check("wavefront: a straight lane is a safe tile", ring.hp == 400)
	var front := b.aim_cells(u, SkillCatalog.by_id(&"wavefront"), Vector2i(6, 5))
	_check("aim: wavefront shows its 3 rings with the lanes cut, not the centre", front.size() >= 12 and front.size() <= 16 and not front.has(Vector2i(6, 5)) and not front.has(Vector2i(8, 5)))
	_check("aim: fan quake shows its cone with a safe middle lane", b.aim_cells(u, SkillCatalog.by_id(&"fan_quake"), u.cell + Vector2i(1, 0)).size() == 13)
	_check("aim: closing fault skips the ring 2 from the centre", not b.aim_cells(u, SkillCatalog.by_id(&"closing_fault"), Vector2i(6, 4)).has(Vector2i(8, 4)))
	_check("aim: collision waves is a plus, corners safe", b.aim_cells(u, SkillCatalog.by_id(&"collision_waves"), Vector2i(5, 4)).size() == 5)
	diag.hp = 400
	_check("echo quake: the last tiles again 6 ticks later", _use(b, u, &"echo_quake", u.cell))
	_ticks(b, 6)
	_check("echo quake: it hits", diag.hp < 400)
	ring.hp = 400
	_use(b, u, &"closing_fault", Vector2i(6, 4))
	_ticks(b, 5)
	_check("closing fault: the centre waits", ring.hp == 400)
	_ticks(b, 1)
	_check("closing fault: the centre at +6", ring.hp < 400)
	ring.hp = 400
	_use(b, u, &"collision_waves", Vector2i(5, 4))
	_ticks(b, 2)
	_check("collision waves: the eruption at +2", ring.hp < 400)
	var f := _breaker([&"fan_quake", &"resonance_trap", &"creeping_fault", &"bedrock_knock", &"counter_tide"], Vector2i(2, 2))
	var cone := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var b2 := _arena([f, cone])
	_use(b2, f, &"fan_quake", Vector2i(3, 2))
	_ticks(b2, 6)
	_check("fan quake: the cone reaches 3 out", cone.hp < 400)
	cone.hp = 400
	cone.cell = Vector2i(4, 1)   # 3 from the caster
	_check("bedrock knock: a ring 3 from you", _use(b2, f, &"bedrock_knock", f.cell) and b2.field.surface_at(Vector2i(5, 2)) == &"knock")
	_ticks(b2, 1)
	_check("bedrock knock: a unit on the ring is hit", cone.hp < 400)
	var c := _breaker([&"counter_tide", &"creeping_fault", &"resonance_trap"], Vector2i(1, 7))
	var first := _bare(Unit.Side.ENEMY, Vector2i(3, 7))
	var b3 := _arena([c, first])
	b3.grid.walls[Vector2i(5, 7)] = true
	_use(b3, c, &"counter_tide", Vector2i(6, 7))
	_ticks(b3, 2)
	var once := first.hp
	_ticks(b3, 6)
	_check("counter-tide: it runs back off the wall and hits again", once < 400 and first.hp < once)
	var lone := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var b4 := _arena([_breaker([&"creeping_fault", &"resonance_trap"], Vector2i(1, 3)), lone])
	var cu: Unit = b4.units[0]
	_use(b4, cu, &"creeping_fault", Vector2i(3, 3), 3)
	_ticks(b4, 10)
	_check("creeping fault: it bends to the nearest unit and reaches it", lone.hp < 400)
	lone.hp = 400
	lone.cell = Vector2i(7, 3)
	_use(b4, cu, &"resonance_trap", Vector2i(3, 3))
	_ticks(b4, 6)
	_check("resonance trap: the third column waits for +9", lone.hp == 400)
	_ticks(b4, 3)
	_check("resonance trap: +9", lone.hp < 400)

func _test_tremor() -> void:
	var u := _breaker([&"tremor_pulse", &"skew", &"cut_short", &"late_bell", &"excavation", &"shaft"], Vector2i(4, 4))
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 5))
	var caster := _breaker([&"wavefront"], Vector2i(8, 6))
	caster.side = Unit.Side.ENEMY
	var b := _arena([u, e, caster])
	_check("bound: nothing without your tremor", not _use(b, u, &"late_bell", u.cell))
	_check("tremor pulse: your tremor within 2 of you", _use(b, u, &"tremor_pulse", u.cell) and b.own_tremor(u).size() == 13)
	_ticks(b, Tuning.PULSE_TICKS)
	_check("tremor pulse: each Pulse hits and Fractures enemies on it", e.hp < 400 and e.fracture_stacks >= 1)
	u.cell = Vector2i(4, 5)
	b._move_spring(u)
	_check("tremor pulse: it moves with you", b.own_tremor(u).has(Vector2i(4, 7)))
	e.hp = 400
	_check("an enemy wave starts on your tremor", _use(b, caster, &"wavefront", Vector2i(4, 6)))
	_check("late bell: an enemy wave on your tremor comes later", _use(b, u, &"late_bell", Vector2i(4, 5), 1))
	_ticks(b, 4)
	_check("late bell: not yet at +4", e.hp == 400)
	_check("cut short: it lands now, weaker", _use(b, u, &"cut_short", u.cell) and e.hp < 400)
	var x := _breaker([&"excavation", &"shaft"], Vector2i(1, 1))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	var b2 := _arena([x, mate])
	b2.grid.walls[Vector2i(3, 1)] = true
	_check("excavation: a tunnel past a wall", _use(b2, x, &"excavation", Vector2i(5, 1)) and b2.field.surface_at(Vector2i(5, 1)) == &"tunnel")
	x.cell = Vector2i(1, 2)
	mate.cell = Vector2i(1, 1)
	_check("excavation: an ally on one end comes out at the other", b2._through_tunnel(mate) and mate.cell == Vector2i(5, 1))
	_check("shaft: only to another height", not _use(b2, x, &"shaft", Vector2i(1, 3)))
	b2.grid.set_tile(Vector2i(2, 3), 1)
	_check("shaft: to a higher tile", _use(b2, x, &"shaft", Vector2i(2, 3)))

func _test_instants() -> void:
	var u := _breaker([&"wavefront", &"grab", &"pillar", &"calcify"], Vector2i(1, 4))
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var b := _arena([u, e])
	u.ap = 6.0
	u.battery = [u.energy_type, u.energy_type] as Array[int]
	b._wave_hit(u, e)
	_check("grab: a wave hit pulls the enemy toward you", e.cell == Vector2i(4, 4) and u.reacted)
	u.reacted = false
	u.cooldowns.clear()
	u.ap = 6.0
	var p := _breaker([&"pillar"], Vector2i(1, 7))
	var pe := _bare(Unit.Side.ENEMY, Vector2i(4, 7))
	var b2 := _arena([p, pe])
	p.ap = 6.0
	p.battery = [p.energy_type, p.energy_type] as Array[int]
	b2._wave_hit(p, pe)
	_check("pillar: a stone behind the enemy", b2.field.surface_at(Vector2i(5, 7)) == &"stone")
	var k := _breaker([&"calcify"], Vector2i(1, 1))
	var ke := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b3 := _arena([k, ke])
	k.ap = 6.0
	k.battery = [k.energy_type, k.energy_type] as Array[int]
	b3._wave_hit(k, ke)
	_check("calcify: nothing without Fracture", not ke.has_status(Tuning.STATUS_ROOTED))
	ke.fracture_stacks = 2
	b3._wave_hit(k, ke)
	_check("calcify: 1 Fracture spent, Rooted", ke.has_status(Tuning.STATUS_ROOTED) and ke.fracture_stacks == 1 and ke.walk_budget() == 0)

func _test_support() -> void:
	var u := _breaker([&"settle_down", &"hourglass_armor"])
	var a := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(9, 9))
	var b := _arena([u, a, foe])
	a.fracture_stacks = 4
	_check("settle down: 2 Fracture off an ally", _use(b, u, &"settle_down", a.cell) and a.fracture_stacks == 2)
	_check("hourglass armor: on an ally", _use(b, u, &"hourglass_armor", a.cell) and a.has_status(Tuning.STATUS_HOURGLASS))
	b._apply_damage(foe, a, 30, {}, Ability.DamageType.PHYSICAL)
	_check("hourglass armor: the big hit doesn't land at once", a.hp == 400)
	_ticks(b, 6)
	_check("hourglass armor: it lands over 6 ticks", a.hp == 370)

## The owner's additions of 2026-11-15: Fault Field, Thump, Drag Fault.
func _test_additions() -> void:
	var u := _breaker([&"fault_field", &"thump", &"drag_fault"], Vector2i(5, 5))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var next := _bare(Unit.Side.ENEMY, Vector2i(6, 3))
	var corner := _bare(Unit.Side.ENEMY, Vector2i(6, 2))
	var crack := _bare(Unit.Side.ENEMY, Vector2i(7, 7))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(9, 5))
	var b := _arena([u, foe, next, corner, crack, mate])
	u.armor_delta = -4
	_check("fault field: a channel within 3 of you", _use(b, u, &"fault_field", u.cell) and b.own_fault(u).size() == 25)
	_check("fault field: lost Armor comes back", u.armor_delta > -4)
	b._slide(u, Vector2i(1, 0), 2, null)
	_check("fault field: you are Anchored", u.cell == Vector2i(5, 5))
	u.statuses[&"stun"] = 1
	b._check_channels()
	_check("fault field: Stunned doesn't break it", b.channels.has(u))
	u.statuses.erase(&"stun")
	_check("fault field: an enemy's walk ends stepping onto it", b._fault_stops(foe, Vector2i(5, 9), Vector2i(5, 8)))
	_check("fault field: or off it", b._fault_stops(foe, Vector2i(8, 5), Vector2i(9, 5)) and not b._fault_stops(foe, Vector2i(5, 7), Vector2i(5, 6)))
	_check("fault field: allies walk free", not b._fault_stops(mate, Vector2i(9, 5), Vector2i(8, 5)))
	_check("thump: only on your field", not _use(b, u, &"thump", Vector2i(12, 5)))
	_check("thump: Bound, it keeps the field", _use(b, u, &"thump", foe.cell) and b.channels.has(u))
	_ticks(b, 2)
	_check("thump: +2, the tile and the 4 beside it; the corners are safe", foe.hp < 400 and next.hp < 400 and corner.hp == 400)
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	_check("drag fault: from a field tile, the way clicked", b.use_ability(u, SkillCatalog.by_id(&"drag_fault"), Vector2i(5, 7), false, null, Vector2i(1, 0)))
	_ticks(b, 2)
	var one := crack.hp
	_check("drag fault: +2, the 3-tile crack", one < 400)
	_ticks(b, 4)
	_check("drag fault: it pulses at +4 and +6 too", crack.hp < one and b.board_objects.filter(func(o: Dictionary) -> bool: return o["kind"] == &"seq").is_empty())
	var f := _breaker([&"fault_field"], Vector2i(5, 5))
	var fb := _arena([f])
	_use(fb, f, &"fault_field", f.cell)
	f.hp = 0
	fb._check_channels()
	_check("fault field: death breaks it", not fb.channels.has(f) and not f.item_state.has(&"fault_field"))
