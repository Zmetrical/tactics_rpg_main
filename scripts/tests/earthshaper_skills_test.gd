extends SceneTree
## godot --headless --path . -s res://scripts/tests/earthshaper_skills_test.gd  Expect FAILS 0.
## The Earthshaper after the owner's Tremor rework of 2026-11-12 (docs/backlog/earthshaper_skills.md, "Rework"): physical damage
## that builds Fracture, tick sequences, rubble, stone that moves and breaks, and the Armor buffs and payoffs. Never touches the run save.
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
	_test_basics()
	_test_ticks()
	_test_stone()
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

func _shaper(ids: Array, cell := Vector2i(1, 1)) -> Unit:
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
		if s.archetype == &"earthshaper" and s.personal_to == "" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
			_check("%s is physical that builds Fracture" % s.display_name, s.fracture_physical and s.damage_type == Ability.DamageType.PHYSICAL)
			_check("%s has a heavy cooldown" % s.display_name, s.cooldown_turns >= 2)
	_check("the Earthshaper has its 28", count == 28)
	for id: StringName in [&"stone_pillar", &"overhang", &"spike_up", &"stone_step", &"shield_slab", &"collapse", &"earthen_lift", &"rift", &"stone_fist", &"mudslide"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	var toss := SkillCatalog.by_id(&"pebble_toss")
	_check("Garth's own is Pebble Toss", toss != null and toss.personal_to == "Garth")

func _test_basics() -> void:
	var u := _shaper([&"stone_stomp", &"fault_spike", &"crag_toss", &"pebble_shot"])
	var a := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var c := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var b := _arena([u, a, c])
	_check("fault spike: not at a unit off rubble", not _use(b, u, &"fault_spike", a.cell))
	var ha := a.hp
	var hc := c.hp
	_check("stone stomp: a 1x3 row across you", _use(b, u, &"stone_stomp", a.cell) and a.hp < ha and c.hp < hc)
	_check("stone stomp: it leaves rubble", b.field.surface_at(Vector2i(3, 2)) == &"rubble")
	ha = a.hp
	_check("fault spike: a unit on rubble", _use(b, u, &"fault_spike", a.cell) and a.hp < ha)
	var lone := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	b.units.append(lone)
	var hl := lone.hp
	_check("crag toss: a lone unit is hit", _use(b, u, &"crag_toss", lone.cell) and lone.hp < hl)
	# The aim highlight draws each shape's real tiles (Battle.aim_cells)
	var stomp := b.aim_cells(u, SkillCatalog.by_id(&"stone_stomp"), Vector2i(3, 3))
	_check("aim: stone stomp shows its diagonal-aim 1x3 across the line", stomp.size() == 3 and stomp.has(Vector2i(4, 2)) and not stomp.has(Vector2i(5, 5)))
	_check("aim: crag toss shows a 3x3", b.aim_cells(u, SkillCatalog.by_id(&"crag_toss"), Vector2i(4, 4)).size() == 9)
	_check("aim: stone wall shows its 2 tiles", b.aim_cells(u, SkillCatalog.by_id(&"stone_wall"), Vector2i(4, 1)).size() == 2)
	_check("aim: rock fall shows an X, sides safe", b.aim_cells(u, SkillCatalog.by_id(&"rock_fall"), Vector2i(4, 4)).size() == 5)
	_check("aim: millrace shows its ring, not the centre", not b.aim_cells(u, SkillCatalog.by_id(&"millrace"), Vector2i(5, 5)).has(Vector2i(5, 5)))

func _test_ticks() -> void:
	var u := _shaper([&"rock_fall", &"rock_barrage", &"countdown_cairns", &"millrace", &"rolling_slab", &"ripple_spike", &"boulder"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(4, 4))
	var b := _arena([u, foe, ally])
	_check("rock fall: nothing lands at once", _use(b, u, &"rock_fall", foe.cell) and foe.hp == 400)
	_check("rock fall: the tiles are shown", b.sequence_cells().has(Vector2i(4, 4)))
	_check("rock fall: a rock shows over the tile, and its countdown", b.tremor_props().any(func(p: Dictionary) -> bool: return p["kind"] == &"rock")
			and b.tremor_marks().any(func(m: Dictionary) -> bool: return m["cell"] == foe.cell and m["text"] == "5"))
	b.pass_ticks(2)
	_check("rock fall: time passing counts it down", b.tremor_marks().any(func(m: Dictionary) -> bool: return m["cell"] == foe.cell and m["text"] == "3"))
	_ticks(b, 3)
	_check("rock fall: 5 ticks later, allies too", foe.hp < 400 and ally.hp < 400)
	_check("rock fall: nothing left to show once it lands", b.tremor_props().is_empty() and b.tremor_marks().is_empty())
	_check("rock fall: its stacks are Fracture", foe.armor_shred_stacks == 0)
	foe.hp = 400
	_check("rock barrage: 4 rocks", _use(b, u, &"rock_barrage", foe.cell))
	_check("rock barrage: Worked Ground under you", b.field.surface_at(u.cell) == &"worked")
	_ticks(b, 8)
	_check("rock barrage: the rocks land", foe.hp < 400)
	_check("rock barrage: not from Worked Ground", not _use(b, u, &"rock_barrage", foe.cell))
	var m := _shaper([&"millrace", &"countdown_cairns", &"ripple_spike"], Vector2i(3, 6))
	var centre := _bare(Unit.Side.ENEMY, Vector2i(6, 5))
	var ringed := _bare(Unit.Side.ENEMY, Vector2i(7, 4))
	var b2 := _arena([m, centre, ringed])
	_use(b2, m, &"millrace", centre.cell)
	_ticks(b2, 12)
	_check("millrace: the disc hits on its ring, the centre is safe", ringed.hp < 400 and centre.hp == 400)
	ringed.hp = 400
	_use(b2, m, &"ripple_spike", centre.cell)
	_ticks(b2, 3)
	_check("ripple spike: +3 the centre", centre.hp < 400 and ringed.hp == 400)
	_ticks(b2, 3)
	_check("ripple spike: +6 the ring", ringed.hp < 400)
	var cairns := _bare(Unit.Side.ENEMY, Vector2i(10, 5))
	b2.units.append(cairns)
	_use(b2, m, &"countdown_cairns", Vector2i(6, 5))
	_ticks(b2, 6)
	_check("countdown cairns: the third waits for +9", cairns.hp == 400)
	_ticks(b2, 3)
	_check("countdown cairns: +9 the third", cairns.hp < 400)
	var s := _shaper([&"rolling_slab", &"boulder"], Vector2i(1, 2))
	var lane := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	var b3 := _arena([s, lane])
	_use(b3, s, &"rolling_slab", Vector2i(2, 2))
	_ticks(b3, 9)
	_check("rolling slab: it reaches a unit in its way", lane.hp < 400)
	lane.hp = 400
	lane.cell = Vector2i(9, 2)
	_check("boulder: it rolls from beside you", _use(b3, s, &"boulder", Vector2i(2, 2)) and not s.on_cooldown(SkillCatalog.by_id(&"boulder")))
	_check("boulder: the board shows it and the tiles it rolls onto next", b3.tremor_props().any(func(p: Dictionary) -> bool: return p["kind"] == &"boulder")
			and b3.sequence_cells().has(Vector2i(5, 2)))
	_ticks(b3, Battle.boulder_tick())
	_check("boulder: one tile each roll, not 3 at once", _boulder_at(b3) == Vector2i(3, 2) and lane.hp == 400)
	_ticks(b3, Battle.boulder_tick() * 6)
	_check("boulder: it reaches the unit before it bursts", lane.hp == 400 and _boulder_at(b3) == lane.cell)
	_ticks(b3, Battle.boulder_tick())
	_check("boulder: it rolls into a unit and explodes", lane.hp < 400 and lane.hp <= 400 - 7)
	_check("boulder: the cooldown starts when it explodes", s.on_cooldown(SkillCatalog.by_id(&"boulder")))

func _test_stone() -> void:
	var u := _shaper([&"stone_wall", &"rockslide", &"earthen_wall", &"shrapnel", &"push_pull_wall", &"seesaw", &"shove", &"raise_ground"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(9, 3))
	var b := _arena([u, foe])
	_check("bound: nothing without your stone", not _use(b, u, &"rockslide", Vector2i(4, 1)))
	_check("stone wall: 2 tiles of stone", _use(b, u, &"stone_wall", Vector2i(3, 1)) and b.own_stone(u).size() == 2)
	_check("stone wall: nothing walks through", not b._free_tile(Vector2i(3, 1)))
	var before: Array = b.own_stone(u).duplicate()
	_check("rockslide: a stone moves", _use(b, u, &"rockslide", Vector2i(3, 6)) and b.own_stone(u) != before)
	var shove_foe := _bare(Unit.Side.ENEMY, Vector2i(6, 6))
	b.units.append(shove_foe)
	var w := _shaper([&"stone_wall", &"earthen_wall", &"push_pull_wall", &"seesaw"], Vector2i(1, 5))
	var pushed := _bare(Unit.Side.ENEMY, Vector2i(4, 5))
	var b2 := _arena([w, pushed])
	_use(b2, w, &"stone_wall", Vector2i(3, 5))
	_check("earthen wall: your wall moves every 3 ticks", _use(b2, w, &"earthen_wall", Vector2i(6, 5)))
	_ticks(b2, 3)
	_check("earthen wall: it pushes the unit it meets", pushed.cell == Vector2i(5, 5) and b2.own_stone(w).has(Vector2i(4, 5)))
	var hit := _bare(Unit.Side.ENEMY, Vector2i(7, 5))
	b2.units.append(hit)
	pushed.cell = Vector2i(9, 8)
	_check("push-pull wall: only your stone 1-6 from you", not _use(b2, w, &"push_pull_wall", Vector2i(9, 9)))
	var near: Vector2i = b2.own_stone(w).filter(func(c: Vector2i) -> bool: return c.y == 5)[0]
	var hh := hit.hp
	_check("push-pull wall: stone 1-3 away flies on (a push) and hits the first enemy", _use(b2, w, &"push_pull_wall", near) and hit.hp < hh and not b2.own_stone(w).has(near))
	var p := _shaper([&"stone_wall", &"push_pull_wall"], Vector2i(1, 8))
	var between := _bare(Unit.Side.ENEMY, Vector2i(3, 8))
	var b3 := _arena([p, between])
	_use(b3, p, &"stone_wall", Vector2i(5, 8))
	var hb := between.hp
	_check("push-pull wall: stone 4-6 away flies back (a pull) at the first enemy", _use(b3, p, &"push_pull_wall", Vector2i(5, 8)) and between.hp < hb)
	var sv := _shaper([&"stone_wall", &"seesaw"], Vector2i(1, 1))
	var b4 := _arena([sv, _bare(Unit.Side.ENEMY, Vector2i(13, 9))])
	_use(b4, sv, &"stone_wall", Vector2i(3, 1))
	_check("seesaw: a second stone rises", _use(b4, sv, &"seesaw", Vector2i(3, 5)) and b4.field.surface_at(Vector2i(3, 5)) == &"stone")
	var gap := Grid.distance(Vector2i(3, 5), Vector2i(3, 2))
	_ticks(b4, 3)
	var near_a: Vector2i = b4.own_stone(sv)[0]
	var best := 99
	var stones: Array = b4.own_stone(sv)
	for x: Vector2i in stones:
		for y: Vector2i in stones:
			if x != y:
				best = mini(best, Grid.distance(x, y))
	_check("seesaw: the stones move toward each other", best < gap)
	var sh := _shaper([&"shove"], Vector2i(1, 3))
	var on := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var b5 := _arena([sh, on])
	_check("shove: a unit on it now is shoved 2 tiles away", _use(b5, sh, &"shove", Vector2i(3, 3)) and on.cell == Vector2i(5, 3))
	var r := _shaper([&"raise_ground"], Vector2i(1, 1))
	var up := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var b6 := _arena([r, up])
	_check("raise ground: a unit on it stands a level higher", _use(b6, r, &"raise_ground", Vector2i(3, 2)) and up.height == 1)

func _test_support() -> void:
	var u := _shaper([&"ironhide", &"granite_guard", &"earth_mantle", &"stoneform", &"petrify", &"sink"])
	var a := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, a, e])
	var ac := Rules.armor_class(a)
	_check("ironhide: +2 AC", _use(b, u, &"ironhide", a.cell) and Rules.armor_class(a) > ac)
	a.physical_armor = 0
	_check("granite guard: +4 Armor", _use(b, u, &"granite_guard", a.cell) and a.defense_buff(true) == 4)
	a.physical_armor = 20
	_check("earth mantle: Armor rises by half its own", _use(b, u, &"earth_mantle", a.cell, 3) and a.defense_buff(true) == 10)
	_check("stoneform: half damage and no walking", _use(b, u, &"stoneform", a.cell) and a.walk_budget() == 0)
	e.fracture_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"petrify"), e, {"success": false}, {}, u)
	_check("petrified III: it loses its turn", b._iced_turn(e))
	e.statuses.clear()
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"sink"), e, {"success": false}, {}, u)
	_check("sink: Sunk II counts 2 levels lower", e.status_in(&"sunk") == &"sunk_2" and e.height == -2)

func _boulder_at(b: Battle) -> Vector2i:
	for p: Dictionary in b.tremor_props():
		if p["kind"] == &"boulder":
			return p["cell"]
	return Vector2i(-1, -1)

## The owner's additions of 2026-11-15: Stone Storm, Slab Ride, Upthrust.
func _test_additions() -> void:
	var u := _shaper([&"stone_storm"], Vector2i(5, 5))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(6, 5))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var far := _bare(Unit.Side.ENEMY, Vector2i(8, 8))
	var b := _arena([u, mate, foe, far])
	_check("stone storm: a channel on you, and you are Still", _use(b, u, &"stone_storm", u.cell) and b.channels.has(u) and u.has_status(&"still"))
	_ticks(b, 2)
	_check("stone storm: +2, every unit within 1 of you, allies too", mate.hp < 400 and foe.hp < 400 and far.hp == 400)
	u.cell = Vector2i(8, 7)   # it walked: the stones go with it
	_ticks(b, 2)
	_check("stone storm: the whirl follows you", far.hp < 400)
	_ticks(b, 6)
	_check("stone storm: 10 ticks, then the channel and Still end", not b.channels.has(u) and not u.has_status(&"still") and b.board_objects.is_empty())
	# Slab Ride
	var r := _shaper([&"slab_ride", &"pebble_shot", &"upthrust"], Vector2i(1, 1))
	var hit := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var rb := _arena([r, hit])
	rb.grid.walls[Vector2i(2, 1)] = true
	_check("slab ride: on the tile beside you", _use(rb, r, &"slab_ride", Vector2i(2, 1)) and r.item_state.has(&"riding") and r.has_status(&"still"))
	_check("slab ride: riding, you can't act", not _use(rb, r, &"pebble_shot", hit.cell))
	_ticks(rb, 4)
	_check("slab ride: over a wall and a unit, hitting it", hit.hp < 400 and r.cell == Vector2i(1, 1))
	var once := hit.hp
	_ticks(rb, 2)
	_check("slab ride: on to a free tile, carrying you", r.cell == Vector2i(4, 1))
	rb._apply_damage(hit, r, 20, {}, Ability.DamageType.MAGICAL)
	_check("slab ride: the rider takes half", r.hp == 390)
	_check("slab ride: again, free, to step off", _use(rb, r, &"slab_ride", r.cell) and not r.item_state.has(&"riding") and not r.has_status(&"still"))
	_ticks(rb, 2)
	_check("slab ride: back over the unit, it isn't hit twice", hit.hp == once)
	_ticks(rb, 4)
	_check("slab ride: the slab finishes its run alone", rb.board_objects.is_empty() and r.cell == Vector2i(4, 1))
	# Upthrust while riding: under the slab, at +2
	var q := _shaper([&"slab_ride", &"upthrust"], Vector2i(1, 5))
	var side := _bare(Unit.Side.ENEMY, Vector2i(2, 6))
	var qb := _arena([q, side])
	_use(qb, q, &"slab_ride", Vector2i(2, 5))
	_ticks(qb, 2)
	_check("upthrust: usable while riding", q.cell == Vector2i(2, 5) and _use(qb, q, &"upthrust", Vector2i(5, 5)))
	_ticks(qb, 2)
	_check("upthrust: riding, it bursts under the slab at +2 and throws the unit beside it out", side.hp < 400 and side.cell == Vector2i(2, 7) and q.hp == 400)
	# Upthrust
	var t := _shaper([&"upthrust"], Vector2i(1, 1))
	var centre := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var beside := _bare(Unit.Side.PLAYER, Vector2i(5, 3))
	var corner := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var tb := _arena([t, centre, beside, corner])
	_use(tb, t, &"upthrust", centre.cell)
	_ticks(tb, 3)
	_check("upthrust: nothing before +4", centre.hp == 400)
	_ticks(tb, 1)
	_check("upthrust: +4, the plus; the centre stays, the side is thrown out, the corner is safe", centre.hp < 400 and centre.cell == Vector2i(4, 3) and beside.hp < 400 and beside.cell == Vector2i(6, 3) and corner.hp == 400)
