extends SceneTree
## godot --headless --path . -s res://scripts/tests/windwalker_skills_test.gd  Expect FAILS 0.
## The Windwalker's skills of 2026-11-11 (docs/backlog/windwalker_skills.md): the wind's moves with their direction click,
## the channeled walls and patches, Gust Front, Counter-Gust, Redirect, Squall and Sandblast. Never touches the run save.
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
	_test_group_moves()
	_test_surfaces()
	_test_walls()
	_test_front_and_guards()
	_test_spells()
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

func _windwalker(id: StringName, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"tempest": 2}
	u.skill_slots = 12
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, dir := Vector2i.ZERO, tier := 1) -> bool:
	Rules.forced_d20 = 1
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell, false, null, dir)
	Rules.forced_d20 = 0
	return ok

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"windwalker" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Windwalker has its 16", count == 16)
	_check("Gale Lance is cut", SkillCatalog.by_id(&"gale_lance") == null)

func _test_moves() -> void:
	var u := _windwalker(&"nudge")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(1, 3))
	var b := _arena([u, ally, foe])
	_check("nudge: needs a direction", not _use(b, u, &"nudge", ally.cell))
	_check("nudge: an ally sideways, for 0 Energy", _use(b, u, &"nudge", ally.cell, Vector2i(0, 1)) and ally.cell == Vector2i(3, 2) and u.energy_held() == 3)
	u.cooldowns.clear()
	_check("nudge: an enemy toward you costs 1 Energy", _use(b, u, &"nudge", foe.cell, Vector2i(0, -1)) and foe.cell == Vector2i(1, 2) and u.energy_held() == 2)
	var s := _windwalker(&"slipstream")
	var glider := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	var blocker := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b2 := _arena([s, glider, blocker])
	_check("slipstream: glides over units to the farthest free tile", _use(b2, s, &"slipstream", glider.cell, Vector2i(1, 0)) and glider.cell == Vector2i(6, 1))
	var h := _windwalker(&"gale_haul")
	var far := _bare(Unit.Side.PLAYER, Vector2i(6, 2))
	var b3 := _arena([h, far, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("gale haul: an ally to the tile beside you", _use(b3, h, &"gale_haul", far.cell) and Grid.distance(far.cell, h.cell) == 1)
	var w := _windwalker(&"gust_swap")
	var near := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var back := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b4 := _arena([w, near, back])
	_check("gust swap: the unit and the next one behind it trade places", _use(b4, w, &"gust_swap", near.cell) and near.cell == Vector2i(5, 1) and back.cell == Vector2i(3, 1))
	_check("gust swap: with an enemy, 1 more Energy", w.energy_held() == 1)

func _test_group_moves() -> void:
	var u := _windwalker(&"vortex_draw", Vector2i(2, 2))
	var a := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var c := _bare(Unit.Side.PLAYER, Vector2i(4, 4))
	var b := _arena([u, a, c])
	_check("vortex draw: everyone near a tile pulled toward it", _use(b, u, &"vortex_draw", Vector2i(4, 3)) and a.cell == Vector2i(4, 3) or c.cell == Vector2i(4, 3))
	var wh := _windwalker(&"whirl", Vector2i(3, 5))
	var north := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	north.facing = Vector2i(1, 0)
	var b2 := _arena([wh, north])
	_check("whirl: a unit north of the tile steps to its east", _use(b2, wh, &"whirl", Vector2i(5, 5)) and north.cell == Vector2i(6, 5))
	_check("whirl: its facing turns with it", north.facing == Vector2i(0, 1))

func _test_surfaces() -> void:
	var u := _windwalker(&"cinder_drive")
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	b.field.apply(&"oil", [Vector2i(3, 3), Vector2i(3, 4)])
	var ticks: int = b.field.tiles[Vector2i(3, 3)]["ticks"]
	_check("cinder drive: oil slides 2 tiles east", _use(b, u, &"cinder_drive", Vector2i(3, 3), Vector2i(1, 0)) and b.field.surface_at(Vector2i(5, 3)) == &"oil" and b.field.surface_at(Vector2i(3, 3)) == &"")
	_check("cinder drive: it keeps its ticks", int(b.field.tiles[Vector2i(5, 3)]["ticks"]) == ticks)
	var t := _windwalker(&"thermal", Vector2i(2, 3))
	var stander := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var b2 := _arena([t, stander])
	var h := stander.height
	_check("thermal: channeled", _use(b2, t, &"thermal", Vector2i(4, 4)) and b2.channels.has(t))
	_check("thermal: units on it count one higher", stander.height == h + 1)
	var d := _windwalker(&"drift_bank", Vector2i(2, 3))
	var b3 := _arena([d, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("drift bank: smoke channeled", _use(b3, d, &"drift_bank", Vector2i(4, 4)) and b3.field.surface_at(Vector2i(4, 4)) == &"smoke")
	for i in Tuning.PULSE_TICKS:
		b3._tick_objects()
	_check("drift bank: it drifts east on the Pulse", b3.field.surface_at(Vector2i(6, 4)) == &"smoke" and b3.field.surface_at(Vector2i(3, 4)) == &"")

func _test_walls() -> void:
	var u := _windwalker(&"fogbank")
	var e := _bare(Unit.Side.ENEMY, Vector2i(7, 1))
	var b := _arena([u, e])
	_check("fogbank: a 3-tile wall", _use(b, u, &"fogbank", Vector2i(4, 1)) and b.field.surface_at(Vector2i(4, 0)) == &"thick_smoke" and b.field.surface_at(Vector2i(4, 2)) == &"thick_smoke")
	e.equipment.try_equip(load("res://data/items/shortbow.tres"), Equipment.Slot.PRIMARY)
	_check("fogbank: nothing targets through it", not Rules.legal_aim(e, e.weapon_for(null).ability, e.cell, u.cell))
	var w := _windwalker(&"wind_wall")
	var foe := _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 4))
	var b2 := _arena([w, foe, mate])
	w.cell = Vector2i(1, 4)
	_check("wind wall: a 3-tile wall", _use(b2, w, &"wind_wall", Vector2i(4, 4)))
	_check("wind wall: enemies can't walk through, allies can", b2.occupied(foe).has(Vector2i(4, 4)) and not b2.occupied(mate).has(Vector2i(4, 4)))
	foe.equipment.try_equip(load("res://data/items/shortbow.tres"), Equipment.Slot.PRIMARY)
	_check("wind wall: a ranged attack through it has Disadvantage", Rules.get_roll_mode(foe, mate, foe.weapon_for(null).ability, b2.units) == Rules.Mode.DIS)

func _test_front_and_guards() -> void:
	var u := _windwalker(&"gust_front", Vector2i(1, 4))
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 5))
	var b := _arena([u, e])
	_check("gust front: aimed beside you", _use(b, u, &"gust_front", Vector2i(2, 4)))
	for i in Tuning.PULSE_TICKS:
		b._tick_objects()
	_check("gust front: the first Pulse pushes those on the wall", e.cell == Vector2i(3, 5))
	var g := _windwalker(&"counter_gust")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var b2 := _arena([g, ally, foe])
	_check("counter-gust: set", _use(b2, g, &"counter_gust", g.cell) and int(g.guards.get(&"counter", 0)) == 1)
	_check("counter-gust: an enemy push on the ally is cancelled", b2._gust_cancels(foe, ally) and not b2._gust_cancels(foe, ally))
	var r := _windwalker(&"redirect")
	var caster := _bare(Unit.Side.ENEMY, Vector2i(8, 1))
	var b3 := _arena([r, caster])
	var cast := Battle.PendingCast.new()
	cast.caster = caster
	cast.ability = SkillCatalog.by_id(&"squall")
	cast.cell = Vector2i(3, 3)
	cast.ticks_left = 5
	b3.pending_casts.append(cast)
	_check("redirect: the enemy's landing tile moves 2 tiles", _use(b3, r, &"redirect", Vector2i(3, 3), Vector2i(0, 1)) and cast.cell == Vector2i(3, 5))

func _test_spells() -> void:
	var u := _windwalker(&"squall")
	var corner := _bare(Unit.Side.ENEMY, Vector2i(5, 5))
	var b := _arena([u, corner, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("squall: a 3x3 reaches the corner", b.victims_at(u, SkillCatalog.by_id(&"squall"), Vector2i(4, 4)).has(corner))
	var s := _windwalker(&"sandblast")
	var t := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	t.max_physical_armor = 20
	t.physical_armor = 20
	t.magic_barrier = 20
	var b2 := _arena([s, t])
	_use(b2, s, &"sandblast", t.cell)
	_check("sandblast: wears down Armor, not Barrier", t.physical_armor < 20 and t.magic_barrier == 20)
