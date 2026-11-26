extends SceneTree
## godot --headless --path . -s res://scripts/tests/windwalker_skills_test.gd  Expect FAILS 0.
## The Windwalker after the owner's rework of 2026-11-14 (docs/backlog/windwalker_skills.md, "Rework"): its moves, the storms
## that move on their own, the Bound skills that change them, Return Gust and the wind statuses. Never touches the run save.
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
	_test_moves()
	_test_hurricane_and_tornado()
	_test_convergence()
	_test_gusts()
	_test_return_gust()
	_test_field()
	_test_effect()
	_test_motion()
	_test_statuses()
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

## A Windwalker that knows `ids`, with Energy for 6 uses.
func _windwalker(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"tempest": 2}
	u.skill_slots = 12
	for id: StringName in ids:
		u.learn(SkillCatalog.by_id(id))
	for i in 6:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, dir := Vector2i.ZERO, tier := 1) -> bool:
	Rules.forced_d20 = 1
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.cooldowns.clear()
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell, false, null, dir)
	Rules.forced_d20 = 0
	return ok

func _ticks(b: Battle, n: int) -> void:
	for i in n:
		b._tick_objects()

func _storms(b: Battle) -> Array:
	return b.board_objects.filter(func(o: Dictionary) -> bool: return o["kind"] == &"storm")

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"windwalker" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Windwalker has its 24", count == 24)
	for id: StringName in [&"slipstream", &"gust_swap", &"vortex_draw", &"cinder_drive", &"squall", &"sandblast", &"fogbank", &"thermal", &"counter_gust", &"redirect", &"gale_lance"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	var mage: Resource = load("res://data/units/hedge_mage.tres")
	_check("the Hedge Mage uses Rolling Gust", (mage.get("skill_ids") as Array).has(&"rolling_gust") and not (mage.get("skill_ids") as Array).has(&"sandblast"))

func _test_moves() -> void:
	var u := _windwalker([&"nudge"])
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(1, 3))
	var b := _arena([u, ally, foe])
	var e0 := u.energy_held()
	_check("nudge: needs a direction", not _use(b, u, &"nudge", ally.cell))
	_check("nudge: an ally sideways, for 0 Energy", _use(b, u, &"nudge", ally.cell, Vector2i(0, 1)) and ally.cell == Vector2i(3, 2) and u.energy_held() == e0)
	_check("nudge: an enemy toward you costs 1 Energy", _use(b, u, &"nudge", foe.cell, Vector2i(0, -1)) and foe.cell == Vector2i(1, 2) and u.energy_held() == e0 - 1)
	var h := _windwalker([&"gale_haul"])
	var far := _bare(Unit.Side.PLAYER, Vector2i(6, 2))
	var b3 := _arena([h, far, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("gale haul: an ally to the tile beside you", _use(b3, h, &"gale_haul", far.cell) and Grid.distance(far.cell, h.cell) == 1)
	var wh := _windwalker([&"whirl"], Vector2i(3, 5))
	var north := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	north.facing = Vector2i(1, 0)
	var b2 := _arena([wh, north])
	_check("whirl: a unit north of the tile steps to its east", _use(b2, wh, &"whirl", Vector2i(5, 5)) and north.cell == Vector2i(6, 5))
	_check("whirl: its facing turns with it", north.facing == Vector2i(0, 1))

func _test_hurricane_and_tornado() -> void:
	var u := _windwalker([&"hurricane"], Vector2i(1, 4))
	var near := _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(7, 4))
	var b := _arena([u, near, ally])
	_check("hurricane: planted", _use(b, u, &"hurricane", Vector2i(5, 4)) and _storms(b).size() == 1)
	_ticks(b, 3)
	_check("hurricane: nothing before 4 ticks", near.hp == 400)
	_ticks(b, 1)
	_check("hurricane: at 4 ticks it grows to radius 1 and hits", near.hp < 400 and ally.hp == 400)
	_ticks(b, 4)
	_check("hurricane: at 8 ticks radius 2 reaches the ally too", ally.hp < 400)
	_ticks(b, 4)
	_check("hurricane: gone after 12 ticks", _storms(b).is_empty())
	var t := _windwalker([&"tornado"], Vector2i(1, 4))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var b2 := _arena([t, foe])
	_check("tornado: needs a direction", not _use(b2, t, &"tornado", Vector2i(3, 4)))
	_check("tornado: planted going east", _use(b2, t, &"tornado", Vector2i(3, 4), Vector2i(1, 0)))
	_check("tornado: 5 tiles", b2.storm_cells(_storms(b2)[0]).size() == 5)
	_ticks(b2, 4)
	_check("tornado: its step hits the unit it moves over", foe.hp < 400 and _storms(b2)[0]["cell"] == Vector2i(4, 4))

func _test_convergence() -> void:
	var u := _windwalker([&"convergence"], Vector2i(1, 4))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(7, 4))
	var b := _arena([u, foe])
	_check("convergence: two lines", _use(b, u, &"convergence", Vector2i(6, 4)) and (_storms(b)[0]["paths"] as Array).size() == 2)
	var paths: Array = _storms(b)[0]["paths"]
	_check("convergence: both lines end on the tile, apart on the way", paths[0][-1] == Vector2i(6, 4) and paths[1][-1] == Vector2i(6, 4) and paths[0] != paths[1])
	_ticks(b, 2)
	_check("convergence: nothing before 3 ticks", foe.cell == Vector2i(7, 4))
	_ticks(b, 1)
	_check("convergence: the burst pushes a unit beside the tile 3 away", foe.cell == Vector2i(10, 4) and _storms(b).is_empty())

func _test_gusts() -> void:
	var u := _windwalker([&"rolling_gust"], Vector2i(1, 4))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _arena([u, foe])
	_check("rolling gust: starts beside you", _use(b, u, &"rolling_gust", Vector2i(5, 4)) and _storms(b)[0]["cell"] == Vector2i(2, 4))
	_ticks(b, Tuning.PULSE_TICKS)
	_check("rolling gust: 1 tile a Pulse", _storms(b)[0]["cell"] == Vector2i(3, 4) and foe.hp == 400)
	_ticks(b, Tuning.PULSE_TICKS)
	_check("rolling gust: hits and nudges on", foe.hp < 400 and foe.cell == Vector2i(5, 4))
	var hp := foe.hp
	_ticks(b, Tuning.PULSE_TICKS)
	_check("rolling gust: each unit once", foe.hp == hp)
	var f := _windwalker([&"fan_gale"], Vector2i(1, 4))
	var side := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var b2 := _arena([f, side])
	_check("fan gale: three gusts", _use(b2, f, &"fan_gale", Vector2i(4, 4)) and _storms(b2).size() == 3)
	_ticks(b2, Tuning.PULSE_TICKS)
	_check("fan gale: the -45 degree gust hits", side.hp < 400)
	var o := _windwalker([&"orbit_guard"], Vector2i(4, 4))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(5, 3))
	var b3 := _arena([o, mate, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("orbit guard: circles you", _use(b3, o, &"orbit_guard", o.cell) and b3.storm_cells(_storms(b3)[0]) == [Vector2i(4, 3)])
	_ticks(b3, Tuning.PULSE_TICKS)
	_check("orbit guard: a step clockwise hits an ally too", mate.hp < 400)
	var g := _windwalker([&"gust_front"], Vector2i(1, 4))
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 5))
	var b4 := _arena([g, e])
	_check("gust front: aimed beside you", _use(b4, g, &"gust_front", Vector2i(2, 4)))
	_ticks(b4, Tuning.PULSE_TICKS)
	_check("gust front: the first Pulse pushes those on it", e.cell == Vector2i(3, 5))

func _test_return_gust() -> void:
	var u := _windwalker([&"return_gust"], Vector2i(1, 4))
	var archer := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	archer.equipment.try_equip(load("res://data/items/shortbow.tres"), Equipment.Slot.PRIMARY)
	var b := _arena([archer, u])
	b.current = archer
	b.state = Battle.State.WAIT_INPUT
	Rules.forced_d20 = 20
	var shot := b.use_ability(archer, archer.weapon_for(null).ability, u.cell)
	Rules.forced_d20 = 0
	_check("return gust: the shot is blown back", shot and u.hp == 400 and archer.hp < 400 and u.reacted)

func _test_field() -> void:
	var w := _windwalker([&"gust_front", &"wind_wall"], Vector2i(1, 4))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(1, 2))
	var b := _arena([w, foe, mate])
	foe.equipment.try_equip(load("res://data/items/shortbow.tres"), Equipment.Slot.PRIMARY)
	mate.cell = Vector2i(0, 4)
	_check("wind wall: needs a moving storm", not _use(b, w, &"wind_wall", Vector2i(2, 4)))
	_use(b, w, &"gust_front", Vector2i(2, 4))
	_check("wind wall: on the front", _use(b, w, &"wind_wall", Vector2i(2, 4)))
	var wall: Array = b.board_objects.filter(func(o: Dictionary) -> bool: return o["kind"] == &"windwall")
	_check("wind wall: the storm becomes a 3-tile wall across its way", _storms(b).is_empty() and wall.size() == 1 and (wall[0]["cells"] as Array).size() == 3 \
			and (wall[0]["cells"] as Array).has(Vector2i(2, 3)) and (wall[0]["cells"] as Array).has(Vector2i(2, 5)))
	_check("wind wall: a ranged attack through it is screened (Disadvantage)", b._storm_screen_between(foe.cell, mate.cell) and not b._storm_screen_between(foe.cell, Vector2i(6, 0)))
	_check("wind wall: units walk through it", not b.occupied(foe).has(Vector2i(2, 4)))
	var d := _windwalker([&"rolling_gust", &"drift_bank", &"clear_the_air"], Vector2i(1, 4))
	var b2 := _arena([d, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_use(b2, d, &"rolling_gust", Vector2i(5, 4))
	_check("drift bank: on the gust", _use(b2, d, &"drift_bank", Vector2i(2, 4)))
	_check("drift bank: at once, smoke on its tile and the 8 round it, and the storm is gone",
			b2.field.surface_at(Vector2i(2, 4)) == &"smoke" and b2.field.surface_at(Vector2i(3, 3)) == &"smoke" and _storms(b2).is_empty())
	var c := _windwalker([&"rolling_gust", &"clear_the_air"], Vector2i(1, 6))
	var hidden := _bare(Unit.Side.ENEMY, Vector2i(3, 6))
	hidden.add_status(Tuning.STATUS_CONCEALED, 3)
	var b3 := _arena([c, hidden])
	b3.field.tiles[Vector2i(4, 6)] = {"id": &"smoke", "ticks": 30}
	_use(b3, c, &"rolling_gust", Vector2i(5, 6))
	_check("clear the air: on the gust", _use(b3, c, &"clear_the_air", Vector2i(2, 6)))
	_check("clear the air: at once, Concealed is blown off within 2", not hidden.has_status(Tuning.STATUS_CONCEALED))
	_check("clear the air: smoke within 2 is blown away, and the storm is gone", b3.field.surface_at(Vector2i(4, 6)) == &"" and _storms(b3).is_empty())

func _test_effect() -> void:
	var u := _windwalker([&"rolling_gust", &"cage"], Vector2i(1, 4))
	var caught := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var other := _bare(Unit.Side.ENEMY, Vector2i(3, 6))
	var b := _arena([u, caught, other])
	_use(b, u, &"rolling_gust", Vector2i(5, 4))
	_check("cage: on the gust", _use(b, u, &"cage", Vector2i(2, 4)))
	_check("cage: the storm closes on the unit beside it, which can't walk", _storms(b).is_empty() and caught.tiles_per_ap() == 0.0 and other.tiles_per_ap() > 0.0)
	_ticks(b, Tuning.PULSE_TICKS * 2)
	_check("cage: after 2 Pulses it lets go", caught.tiles_per_ap() > 0.0)
	var g := _windwalker([&"gust_front", &"counterspin"], Vector2i(1, 4))
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 5))
	var b2 := _arena([g, e])
	_use(b2, g, &"gust_front", Vector2i(2, 4))
	_check("counterspin: on the front", _use(b2, g, &"counterspin", Vector2i(2, 4)))
	_ticks(b2, Tuning.PULSE_TICKS)
	_check("counterspin: the push becomes a pull", e.cell == Vector2i(1, 5))
	var a := _windwalker([&"rolling_gust", &"anchor"], Vector2i(1, 4))
	var held := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var b3 := _arena([a, held])
	_use(b3, a, &"rolling_gust", Vector2i(5, 4))
	_check("anchor: on the gust", _use(b3, a, &"anchor", Vector2i(2, 4)))
	_ticks(b3, Tuning.PULSE_TICKS)
	_check("anchor: no damage, Rooted instead", held.hp == 400 and held.has_status(Tuning.STATUS_ROOTED))
	var s := _windwalker([&"rolling_gust", &"surf"], Vector2i(1, 4))
	var rider := _bare(Unit.Side.PLAYER, Vector2i(2, 5))
	var b4 := _arena([s, rider, _bare(Unit.Side.ENEMY, Vector2i(11, 0))])
	_use(b4, s, &"rolling_gust", Vector2i(5, 4))
	_check("surf: the gust becomes a wave and carries the ally 4 tiles at once", _use(b4, s, &"surf", rider.cell) and rider.cell == Vector2i(5, 4))
	_check("surf: unharmed, and the storm is gone", rider.hp == 400 and _storms(b4).is_empty())

func _test_motion() -> void:
	var u := _windwalker([&"hurricane", &"tornado", &"orbit"], Vector2i(2, 3))
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_use(b, u, &"hurricane", Vector2i(5, 4))
	_use(b, u, &"tornado", Vector2i(4, 2), Vector2i(1, 0))
	_check("orbit: the Tornado circles the Hurricane", _use(b, u, &"orbit", Vector2i(4, 2)))
	var torn: Dictionary = _storms(b).filter(func(o: Dictionary) -> bool: return o["sk"] == &"tornado")[0]
	_ticks(b, 4)
	_check("orbit: its step stays on the ring", Grid.distance(torn["cell"], Vector2i(5, 4)) == 3 and torn["cell"] != Vector2i(4, 2) and torn["cell"] != Vector2i(5, 2))
	var hh := _windwalker([&"rolling_gust", &"hold"], Vector2i(1, 4))
	var still := _bare(Unit.Side.ENEMY, Vector2i(3, 5))
	var bh := _arena([hh, still])
	_use(bh, hh, &"rolling_gust", Vector2i(5, 4))
	_check("hold: on the gust", _use(bh, hh, &"hold", Vector2i(2, 4)))
	_check("hold: the storm stills into dead air: nothing in it can be moved", _storms(bh).is_empty() and bh._anchored(still))
	_check("hold: a ranged attack out of the dead air has Disadvantage", bh._storm_screen_between(still.cell, Vector2i(9, 5)))
	_ticks(bh, Tuning.PULSE_TICKS * 2)
	_check("hold: after 2 Pulses the air moves again", not bh._anchored(still))
	var h := _windwalker([&"rolling_gust", &"veer"], Vector2i(1, 4))
	var b2 := _arena([h, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_use(b2, h, &"rolling_gust", Vector2i(5, 4))
	_check("veer: needs a direction", not _use(b2, h, &"veer", Vector2i(2, 4)))
	_check("veer: turned south", _use(b2, h, &"veer", Vector2i(2, 4), Vector2i(0, 1)))
	_ticks(b2, Tuning.PULSE_TICKS)
	_check("veer: it goes the new way", _storms(b2)[0]["cell"] == Vector2i(2, 5))

func _test_statuses() -> void:
	var u := _windwalker([&"tailwind", &"headwind", &"wind_glide"], Vector2i(1, 4))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 4))
	var archer := _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	archer.equipment.try_equip(load("res://data/items/shortbow.tres"), Equipment.Slot.PRIMARY)
	var b := _arena([u, ally, archer])
	var rate := ally.tiles_per_ap()
	_check("tailwind: an ally", _use(b, u, &"tailwind", ally.cell) and ally.has_status(Tuning.STATUS_TAILWIND))
	_check("tailwind: more Move", ally.tiles_per_ap() > rate)
	var bow := archer.weapon_for(null).ability
	var reach := Rules.range_of(archer, bow)
	_check("headwind: on the enemy", _use(b, u, &"headwind", archer.cell) and archer.has_status(Tuning.STATUS_HEADWIND))
	_check("headwind: its ranged attacks reach 2 less", Rules.range_of(archer, bow) == maxi(reach - 2, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	foe.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	b.units.append(foe)
	_check("glide: an ally is Airborne", _use(b, u, &"wind_glide", ally.cell) and ally.has_status(Tuning.STATUS_AIRBORNE))
	_check("glide: melee can't hit it", not Rules.legal_aim(foe, foe.weapon_for(null).ability, foe.cell, ally.cell))
	ally.ap = 4.0
	_check("glide: it walks over units", b.reachable_cells(ally).has(Vector2i(4, 4)))
