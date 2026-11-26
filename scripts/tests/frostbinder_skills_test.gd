extends SceneTree
## godot --headless --path . -s res://scripts/tests/frostbinder_skills_test.gd  Expect FAILS 0.
## The Frostbinder after the rework of 2026-11-12 (docs/decisions/combat/2026-11-12-frostbinder-rework.md): Chilled only on
## Wet I, shard attacks that shatter, stick and reset on Chilled, held skills released as reactions, the two channels,
## Spread the Frost, Frost Shell, and the kept finishers, marks and statuses. Never touches the run save.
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
	_test_chill()
	_test_shards()
	_test_reset()
	_test_burst()
	_test_held()
	_test_channels()
	_test_spread_and_shell()
	_test_finishers()
	_test_statuses()
	_test_iceshatter()
	_test_new_four()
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

func _frost(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"torrent": 2}
	u.skill_slots = 30
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	return u

## Uses a skill with full AP and Energy. `fresh`: its cooldown is cleared first.
func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1, fresh := true) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type, u.energy_type] as Array[int]
	if fresh:
		u.cooldowns.clear()
	return b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)

## As if a stack window had opened: `u` reacts, its reaction AP already paid.
func _react(b: Battle, u: Unit, id: StringName, cell: Vector2i) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.reacting = true
	u.react_defending = false
	u.react_physical = false
	u.react_kind = &""
	var ok := b.use_ability(u, SkillCatalog.by_id(id), cell)
	u.reacting = false
	return ok

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"frostbinder" and s.personal_to == "":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Frostbinder has its 20", count == 20)
	var cut := true
	for id: StringName in [&"frost_field", &"freeze_the_pool", &"icicle_burst", &"deep_freeze", &"cold_snap", &"ice_block", &"glide", &"glaze", &"shatterpoint", &"glacial_spike", &"absolute_zero", &"cold_read", &"needle_volley", &"frostbite_mark"]:
		cut = cut and SkillCatalog.by_id(id) == null
	_check("the ice-tile and Bound skills are cut", cut)
	_check("Ice Shard is back, as a shard attack", SkillCatalog.by_id(&"ice_shard") != null and SkillCatalog.by_id(&"ice_shard").shard == &"spray")

func _test_chill() -> void:
	var u := _frost([])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	_check("chill: nothing on a dry enemy", not b._chill(e) and e.status_in(&"chilled") == &"")
	e.add_status(&"wet", 2)
	_check("chill: a Wet I enemy is Chilled I, and dry", b._chill(e) and e.status_in(&"chilled") == &"chilled_1" and not e.has_status(&"wet"))

func _test_shards() -> void:
	var u := _frost([&"ice_shard", &"cross_shatter", &"saltire_shatter"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var below := _bare(Unit.Side.ENEMY, Vector2i(4, 3))   # 2 below the target: in Ice Shard's 3
	var far := _bare(Unit.Side.ENEMY, Vector2i(4, 8))   # 7 below: only Cross Shatter reaches
	var mate := _bare(Unit.Side.PLAYER, Vector2i(4, 5))
	var b := _arena([u, e, below, far, mate])
	e.add_status(&"wet", 2)
	below.add_status(&"wet", 2)
	var hp := below.hp
	_check("ice shard: used on an enemy", _use(b, u, &"ice_shard", e.cell))
	_check("ice shard: the shatter hits the enemy 2 away, and chills it (Wet I)", below.hp < hp and below.status_in(&"chilled") == &"chilled_1")
	_check("ice shard: the main target is never chilled by its own shatter", e.status_in(&"chilled") == &"" and e.has_status(&"wet"))
	_check("ice shard: a shard sticks in the target and in the one hit", Battle.shards_in(e) == 1 and Battle.shards_in(below) == 1)
	_check("ice shard: 3 tiles only", far.hp == 400)
	below.cell = Vector2i(9, 1)   # out of the way
	var mate_hp := mate.hp
	_use(b, u, &"cross_shatter", e.cell)
	_check("cross shatter: no limit, through an ally, to the first enemy", far.hp < 400 and mate.hp == mate_hp)
	var diag := _bare(Unit.Side.ENEMY, Vector2i(7, 4))
	b.units.append(diag)
	_use(b, u, &"saltire_shatter", e.cell)
	_check("saltire shatter: along the diagonal", diag.hp < 400)

func _test_reset() -> void:
	var u := _frost([&"ice_shard"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	var shard: SkillDef = SkillCatalog.by_id(&"ice_shard")
	_use(b, u, &"ice_shard", e.cell)
	_check("reset: on a target that isn't Chilled, the cooldown runs", u.on_cooldown(shard))
	e.add_status(&"chilled_1", 2)
	_use(b, u, &"ice_shard", e.cell)
	_check("reset: on a Chilled target, the Chilled is spent and the skill is ready again", not u.on_cooldown(shard) and e.status_in(&"chilled") == &"")

func _test_burst() -> void:
	var u := _frost([&"shard_burst"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var beside := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var b := _arena([u, e, beside])
	_check("shard burst: refused with no shard in the target", not _use(b, u, &"shard_burst", e.cell))
	e.item_state[&"shards"] = 3
	beside.add_status(&"wet", 2)
	_check("shard burst: used", _use(b, u, &"shard_burst", e.cell))
	_check("shard burst: 3 shards hit it and the enemy next to it, and they are gone", e.hp <= 397 and beside.hp <= 397 and Battle.shards_in(e) == 0)
	_check("shard burst: it chills a Wet I enemy next to it", beside.status_in(&"chilled") == &"chilled_1")

func _test_held() -> void:
	var u := _frost([&"hanging_hail", &"hanging_spear", &"sleeper_shard"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	var hail: SkillDef = SkillCatalog.by_id(&"hanging_hail")
	_check("held: a held skill can't answer before it hangs", u.ready_instant(false, false) == null)
	_check("hanging hail: hung on an enemy", _use(b, u, &"hanging_hail", e.cell) and not b.held_of(u, hail).is_empty())
	_check("hanging hail: no cooldown while it hangs", not u.on_cooldown(hail))
	_check("hanging hail: not released on your own turn", not _use(b, u, &"hanging_hail", e.cell, 1, false))
	_check("hanging hail: hanging, it answers a magic stack window, for no AP of its own", u.ready_instant(false, false) == hail and u.ap_cost_of(hail) == 0.0)
	b.pass_ticks(4)
	var hp := e.hp
	u.ap = 1.0
	_check("hanging hail: released as a reaction", _react(b, u, &"hanging_hail", e.cell) and e.hp < hp and b.held_of(u, hail).is_empty())
	_check("hanging hail: released, its cooldown starts", u.on_cooldown(hail) and u.ap == 1.0)
	var line := _bare(Unit.Side.ENEMY, Vector2i(1, 4))   # 3 below the caster: on the spear's first 3 tiles
	b.units.append(line)
	_use(b, u, &"hanging_spear", Vector2i(1, 2))
	hp = line.hp
	b._frost_on_turn(u)
	_check("hanging spear: falls at the caster's next turn on the enemies on its line", line.hp < hp and b.held_of(u, SkillCatalog.by_id(&"hanging_spear")).is_empty())
	var near := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	near.add_status(&"wet", 2)
	b.units.append(near)
	_use(b, u, &"sleeper_shard", e.cell)
	hp = e.hp
	b._frost_on_turn(e)
	_check("sleeper shard: bursts at its target's turn and shatters on the enemy next to it", e.hp < hp and near.hp < 400 and near.status_in(&"chilled") == &"chilled_1")

func _test_channels() -> void:
	var u := _frost([&"winter_heart", &"ice_stream"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	e.add_status(&"wet", 4)
	_check("winter heart: channeled", _use(b, u, &"winter_heart", e.cell) and b.channels.has(u))
	b.pass_ticks(3)
	_check("winter heart: hits at 3 ticks and chills a Wet I enemy", e.hp < 400 and e.status_in(&"chilled") == &"chilled_1")
	b.pass_ticks(6)
	_check("winter heart: it ends at 9 ticks", not b.channels.has(u))
	var s := _bare(Unit.Side.ENEMY, Vector2i(1, 7))
	b.units.append(s)
	_use(b, u, &"ice_stream", Vector2i(1, 2))
	b.pass_ticks(3)
	_check("ice stream: nothing before 4 ticks", s.hp == 400)
	b.pass_ticks(1)
	_check("ice stream: every 4 ticks, every enemy on its line", s.hp < 400)
	_use(b, u, &"winter_heart", e.cell)
	_check("a frost channel goes when the caster acts", not b.board_objects.any(func(o: Dictionary) -> bool: return o["kind"] == &"frost_channel" and o["frost"] == &"stream"))

func _test_spread_and_shell() -> void:
	var u := _frost([&"spread_the_frost", &"frost_shell"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var wet := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var dry := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	var b := _arena([u, e, wet, dry])
	wet.add_status(&"wet", 2)
	_check("spread the frost: refused on an enemy that isn't Chilled", not _use(b, u, &"spread_the_frost", e.cell))
	e.add_status(&"chilled_1", 2)
	_check("spread the frost: the Chilled is spent", _use(b, u, &"spread_the_frost", e.cell) and e.status_in(&"chilled") == &"")
	_check("spread the frost: the Wet I enemy next to it is Chilled, the dry one isn't", wet.status_in(&"chilled") == &"chilled_1" and dry.status_in(&"chilled") == &"")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	b.units.append(ally)
	_check("frost shell: on an ally, 8 HP", _use(b, u, &"frost_shell", ally.cell) and ally.has_status(Tuning.STATUS_FROST_SHELL) and int(ally.item_state.get(&"shell_hp", 0)) == 8)
	b._apply_damage(e, ally, 5, {}, Ability.DamageType.PHYSICAL)
	_check("frost shell: the shell takes the hit", ally.hp == 400 and int(ally.item_state.get(&"shell_hp", 0)) == 3)
	_check("frost shell: not a target from range", b.victims_at(e, SkillCatalog.by_id(&"ice_shard"), ally.cell).is_empty())
	ally.hp = 390
	b._frost_on_turn(e)
	_check("frost shell: it heals at every unit's turn", ally.hp > 390)
	_check("frost shell: it skips its turn, and the shell melts", b._iced_turn(ally) and not ally.has_status(Tuning.STATUS_FROST_SHELL))

func _test_finishers() -> void:
	var u := _frost([&"flash_freeze"])
	var b := _arena([u])
	var t := _bare(Unit.Side.ENEMY, Vector2i(2, 4))
	t.add_status(&"wet", 2)
	b.units.append(t)
	_use(b, u, &"flash_freeze", t.cell)
	_check("flash freeze: Wet I is spent", not t.has_status(&"wet"))

func _test_statuses() -> void:
	var u := _frost([&"freeze_solid", &"brittle", &"encase"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"freeze_solid"), e, {"success": false}, {}, u)
	_check("freeze solid: Chilled II, AC 4 lower", e.status_in(&"chilled") == &"chilled_2" and Rules.chilled_ac(e) == 4)
	e.fracture_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"freeze_solid"), e, {"success": false}, {}, u)
	_check("freeze solid: Frozen III at 5", e.has_status(&"frozen_3"))
	_check("frozen III: it loses its turn", b._iced_turn(e) and not e.has_status(&"frozen_3"))
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"brittle"), e, {"success": false}, {}, u)
	var dagger: Ability = load("res://data/items/dagger.tres").ability
	_check("brittle II: the next physical hit +50%, once", b._frost_mods(u, e, dagger, 10) == 15 and b._frost_mods(u, e, dagger, 10) == 10)
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	b.units.append(ally)
	_check("encase: on an ally", _use(b, u, &"encase", ally.cell) and ally.has_status(&"encased"))
	b._apply_damage(e, ally, 20, {}, Ability.DamageType.PHYSICAL)
	_check("encased: the next hit does nothing", ally.hp == 400)
	_check("encased: it skips its turn", b._iced_turn(ally))
	var boss := _bare(Unit.Side.ENEMY, Vector2i(8, 8))
	boss.stun_resist = true
	boss.fracture_stacks = 5
	b.units.append(boss)
	b._consume_stacks(SkillCatalog.by_id(&"freeze_solid"), boss, {"success": false}, {}, u)
	_check("a boss gets Chilled II for Frozen III", boss.status_in(&"chilled") == &"chilled_2")

func _test_iceshatter() -> void:
	var i := _frost([&"iceshatter"], Vector2i(2, 2))
	i.ap = 6.0
	i.battery = [i.energy_type, i.energy_type] as Array[int]
	var hitter := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var wet := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	wet.add_status(&"wet", 2)
	var b2 := _arena([hitter, i, wet])
	var window := {"kind": &"assist", "attacker": wet, "victim": hitter, "stacks": 0, "physical": false, "melee": false}
	_check("iceshatter: ready when an ally hits a Wet I enemy", i.ready_retaliation(window) == SkillCatalog.by_id(&"iceshatter"))
	b2._note_hit(hitter, wet, SkillCatalog.by_id(&"iceshatter"))
	_check("iceshatter: an assist window opens", not b2._windows.is_empty())
	_check("iceshatter: a shard attack that splashes", SkillCatalog.by_id(&"iceshatter").shard == &"splash")

func _test_new_four() -> void:
	var u := _frost([&"long_icicle", &"splitting_shard", &"pendulum_shard", &"numbing_tether"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(9, 1))
	var b := _arena([u, e])
	var ice: SkillDef = SkillCatalog.by_id(&"long_icicle")
	_check("long icicle: reaches 10", _use(b, u, &"long_icicle", Vector2i(11, 1)) == false and _use(b, u, &"long_icicle", e.cell) and e.hp < 400)
	var raised := false
	for _try in 10:   # a step's gain can roll +0 on its own
		raised = raised or b._frost_mods(u, e, ice, 5) > 5
	e.cell = Vector2i(4, 1)
	_check("long icicle: one step up from 6 tiles, none closer", raised and b._frost_mods(u, e, ice, 5) == 5)
	var diag := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var side := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	b.units.append_array([diag, side])
	_use(b, u, &"splitting_shard", e.cell)
	_check("splitting shard: splits onto the diagonal tile, not the side one", diag.hp < 400 and side.hp == 400)
	var row := _bare(Unit.Side.ENEMY, Vector2i(6, 6))   # 2 below the caster, one tile aside
	b.units.append(row)
	u.cell = Vector2i(5, 4)
	var pend: SkillDef = SkillCatalog.by_id(&"pendulum_shard")
	_check("pendulum shard: hung 2 tiles out", _use(b, u, &"pendulum_shard", Vector2i(5, 5)) and not b.held_of(u, pend).is_empty())
	_check("pendulum shard: a row of 3, 7 at most", b._pendulum_cells(b.held_of(u, pend)).size() == 3)
	b.pass_ticks(8)
	_check("pendulum shard: wider as it hangs", b._pendulum_cells(b.held_of(u, pend)).size() == 7)
	var hp := row.hp
	u.ap = 1.0
	_check("pendulum shard: released as a reaction, hits the enemy in its row", _react(b, u, &"pendulum_shard", row.cell) and row.hp < hp)
	u.cell = Vector2i(1, 1)
	var t := _bare(Unit.Side.ENEMY, Vector2i(1, 5))
	t.add_status(&"wet", 4)
	b.units.append(t)
	_check("numbing tether: channeled to an enemy", _use(b, u, &"numbing_tether", t.cell) and b.channels.has(u))
	b.pass_ticks(3)
	_check("numbing tether: hits at 3 ticks and chills a Wet I enemy", t.hp < 400 and t.status_in(&"chilled") == &"chilled_1")
	u.learn(SkillCatalog.by_id(&"hanging_hail"))
	var b2 := _arena([u, t])
	u.reacted = false
	_use(b2, u, &"numbing_tether", t.cell)
	_use(b2, u, &"hanging_hail", t.cell)
	b2.channels[u] = []   # hanging the hail let the tether go; put it back for the test
	b2.board_objects.append({"kind": &"frost_channel", "frost": &"tether", "owner": u, "ability": SkillCatalog.by_id(&"numbing_tether"), "t": 0,
			"cell": t.cell, "from": u.cell, "dir": Vector2i.ZERO, "dice": "1d4", "target": t})
	t.fracture_stacks = 3   # any hit that leaves it at 3 or more opens the window (Unit.take_damage "crossed")
	u.ap = 2.0
	b2.pass_ticks(3)
	_check("numbing tether: its hit to 3 Fracture releases your held skill, for 1 AP", b2.held_of(u, SkillCatalog.by_id(&"hanging_hail")).is_empty() and u.ap == 1.0)
	t.cell = Vector2i(10, 8)
	b2._end_channel(u, "")
	b2.channels[u] = []
	b2.board_objects.append({"kind": &"frost_channel", "frost": &"tether", "owner": u, "ability": SkillCatalog.by_id(&"numbing_tether"), "t": 0,
			"cell": t.cell, "from": u.cell, "dir": Vector2i.ZERO, "dice": "1d4", "target": t})
	b2.pass_ticks(1)
	_check("numbing tether: breaks past 6 tiles", not b2.channels.has(u))
