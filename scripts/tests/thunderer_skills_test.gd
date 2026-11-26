extends SceneTree
## godot --headless --path . -s res://scripts/tests/thunderer_skills_test.gd  Expect FAILS 0.
## The Thunderer's kit after the rework of 2026-11-15 (docs/backlog/thunderer_skills.md, "Rework"): the shapes (Carom's
## bounces, the drawn paths, the fork, Rebound), the chains, the board objects (Storm Cell, Live Wire, Picket Line,
## Thunderclap's burst, Reverb's ring) and the statuses. Never touches the run save.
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
	_test_long_range()
	_test_paths()
	_test_fork_and_bounce()
	_test_chains()
	_test_channels()
	_test_ticks()
	_test_picket()
	_test_kept()
	_test_statuses()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, -20, 0, 0, 0]   # DEX -20: even a natural 20 fails its save, so the checks don't hang on the dice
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

func _thunderer(id: StringName, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"tempest": 2}
	u.skill_slots = 12
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, dir := Vector2i.ZERO) -> bool:
	Rules.forced_d20 = 1   # saves fail
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id), cell, false, null, dir)
	Rules.forced_d20 = 0
	return ok

func _hurt(u: Unit) -> bool:
	return u.hp < 400

func _ticks(b: Battle, n: int) -> void:
	for i in n:
		b._tick_objects()

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"thunderer":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
			_check("%s is lightning" % s.display_name, s.lightning)
	_check("the Thunderer has its 20", count == 20)
	for id: StringName in [&"crowd_surge", &"thunderhead", &"ground_fault", &"smoke_arc", &"resonance", &"sheet_lightning", &"discharge", &"ball_lightning", &"borrowed_lightning", &"spark", &"storm_surge"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)

func _test_long_range() -> void:
	var u := _thunderer(&"far_bolt")
	var near := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var far := _bare(Unit.Side.ENEMY, Vector2i(9, 1))
	var b := _arena([u, near, far])
	_check("far bolt: up to 8 tiles", _use(b, u, &"far_bolt", far.cell))
	_check("far bolt: +3 at most past 2 tiles (1d8 + 3, at least 4)", 400 - far.hp >= 4)
	# Carom: down the row, off the map edge and back past the caster
	var c := _thunderer(&"carom", Vector2i(8, 1))
	var on := _bare(Unit.Side.ENEMY, Vector2i(10, 1))
	var back := _bare(Unit.Side.ENEMY, Vector2i(6, 1))
	var cb := _arena([c, on, back])
	var hit := cb.victims_at(c, SkillCatalog.by_id(&"carom"), Vector2i(11, 1))
	_check("carom: bounces off the edge and hits what it passes once", hit.size() == 2 and hit.has(on) and hit.has(back))
	_check("carom: 8 tiles in all", cb.carom_path(c.cell, Vector2i(1, 0), 8, 2).size() == 8)
	var diag := cb.carom_path(Vector2i(9, 7), Vector2i(1, 1), 3, 2)
	_check("carom: a diagonal flips the side it meets", diag == [Vector2i(10, 8), Vector2i(11, 7), Vector2i(10, 6)])
	# Storm Cell: a bolt each Pulse on the unit nearest the mark
	var s := _thunderer(&"storm_cell")
	var marked := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var close := _bare(Unit.Side.PLAYER, Vector2i(6, 2))
	var sb := _arena([s, marked, close])
	_check("storm cell: on a unit's tile", _use(sb, s, &"storm_cell", marked.cell) and sb.channels.has(s))
	_ticks(sb, Tuning.PULSE_TICKS)
	_check("storm cell: a bolt on the unit nearest the mark", _hurt(marked) and not _hurt(close))
	marked.cell = Vector2i(10, 8)
	_ticks(sb, Tuning.PULSE_TICKS)
	_check("storm cell: allies too, when they are nearest", _hurt(close))
	_ticks(sb, Tuning.PULSE_TICKS)
	_check("storm cell: 30 ticks, then the channel ends", sb.board_objects.is_empty() and not sb.channels.has(s))

func _test_paths() -> void:
	var u := _thunderer(&"trident")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var past := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var b := _arena([u, ally, foe, past])
	_check("path: a leg is straight, at most its tiles", b.path_leg_cells(Vector2i(1, 1), Vector2i(1, 4), 3).size() == 3 and b.path_leg_cells(Vector2i(1, 1), Vector2i(1, 5), 3).is_empty() and b.path_leg_cells(Vector2i(1, 1), Vector2i(2, 3), 3).is_empty())
	b.aim_path = [Vector2i(1, 3), Vector2i(2, 3), Vector2i(5, 3)]   # round the ally, then along the row
	_check("trident: the first unit on the path only", b.victims_at(u, SkillCatalog.by_id(&"trident"), Vector2i(5, 3)) == [foe])
	_check("trident: used along the drawn path", _use(b, u, &"trident", Vector2i(5, 3)) and _hurt(foe) and not _hurt(ally) and not _hurt(past))
	b.aim_path = [Vector2i(1, 5), Vector2i(2, 3), Vector2i(5, 3)]
	_check("path: a broken leg hits nothing", b.victims_at(u, SkillCatalog.by_id(&"trident"), Vector2i(5, 3)).is_empty())
	var w := _thunderer(&"winding_bolt")
	var wb := _arena([w, ally, foe, past])
	wb.aim_path = [Vector2i(3, 1), Vector2i(3, 3), Vector2i(5, 3)]
	var all := wb.victims_at(w, SkillCatalog.by_id(&"winding_bolt"), Vector2i(5, 3))
	_check("winding bolt: every unit on the path, allies too", all.size() == 3)
	wb.aim_path = []
	_check("path: without clicks it routes toward the tile", wb.bolt_path(w, SkillCatalog.by_id(&"winding_bolt"), Vector2i(4, 1)) == [Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1)])

func _test_fork_and_bounce() -> void:
	var u := _thunderer(&"forked_lightning", Vector2i(1, 4))
	var t := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var row1 := _bare(Unit.Side.ENEMY, Vector2i(4, 5))
	var row2 := _bare(Unit.Side.PLAYER, Vector2i(5, 2))
	var deep := _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	var b := _arena([u, t, row1, row2, deep])
	var fan := b.victims_at(u, SkillCatalog.by_id(&"forked_lightning"), t.cell)
	_check("forked lightning: the target and a fan 2 rows deep behind it, allies too", fan.size() == 3 and fan[0] == t and not fan.has(deep))
	_check("forked lightning: a third row at Tier 2", b.victims_at(u, SkillCatalog.by_id(&"forked_lightning").at_tier(2), t.cell).has(deep))
	var r := _thunderer(&"rebound")
	var mate := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var side := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var ahead := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var rb := _arena([r, mate, side, ahead])
	rb._aim_dir = Vector2i.ZERO
	_check("rebound: straight on by default", rb.victims_at(r, SkillCatalog.by_id(&"rebound"), mate.cell) == [mate, ahead])
	rb._aim_dir = Vector2i(0, 1)
	_check("rebound: the exit clicked beside it", rb.victims_at(r, SkillCatalog.by_id(&"rebound"), mate.cell) == [mate, side])
	rb._aim_dir = Vector2i(-1, 0)
	_check("rebound: never back toward you", rb.rebound_exit(r, mate.cell) == Vector2i(1, 0))
	_check("rebound: used on an ally, the exit hit lands", _use(rb, r, &"rebound", mate.cell, Vector2i(0, 1)) and _hurt(mate) and _hurt(side) and not _hurt(ahead))

func _test_chains() -> void:
	var u := _thunderer(&"crescendo")
	var a := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var c := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var d := _bare(Unit.Side.PLAYER, Vector2i(6, 3))
	var b := _arena([u, a, c, d])
	_check("crescendo: jumps like Arc Jump", b.victims_at(u, SkillCatalog.by_id(&"crescendo"), a.cell) == [a, c, d])
	_check("crescendo: every jump lands", _use(b, u, &"crescendo", a.cell) and _hurt(a) and _hurt(c) and _hurt(d))
	_check("crescendo: a die step up a jump", Rules.steps_dice("1d4", 3) == "1d10")
	# Live Wire
	var w := _thunderer(&"live_wire")
	var first := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var second := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var lb := _arena([w, first, second])
	_check("live wire: on an enemy, channeled", _use(lb, w, &"live_wire", first.cell) and lb.channels.has(w))
	var cd := int(w.cooldowns.get(Unit.root_of(SkillCatalog.by_id(&"live_wire")), 0))
	_ticks(lb, Tuning.PULSE_TICKS)
	_check("live wire: a Pulse grows a link, and every link takes the hit", _hurt(first) and _hurt(second))
	var before := second.hp
	_ticks(lb, Tuning.PULSE_TICKS * 2)
	_check("live wire: when it ends, the last link takes the big hit", lb.board_objects.is_empty() and not lb.channels.has(w) and second.hp < before)
	_check("live wire: it landed, so the cooldown is 1 shorter", int(w.cooldowns.get(Unit.root_of(SkillCatalog.by_id(&"live_wire")), 0)) == cd - 1)
	var s := _thunderer(&"live_wire")
	var runner := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var sb := _arena([s, runner])
	_use(sb, s, &"live_wire", runner.cell)
	runner.cell = Vector2i(10, 6)
	_ticks(sb, Tuning.PULSE_TICKS)
	_check("live wire: it snaps past 6 tiles from you", sb.board_objects.is_empty() and not _hurt(runner))

func _test_channels() -> void:
	var u := _thunderer(&"storm_cell")
	u.learn(SkillCatalog.by_id(&"far_bolt"))
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, e])
	_use(b, u, &"storm_cell", e.cell)
	_use(b, u, &"far_bolt", e.cell)
	_check("storm cell: using another skill lets the channel go", b.board_objects.is_empty() and not b.channels.has(u))

func _test_ticks() -> void:
	var u := _thunderer(&"thunderclap")
	var t := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var near := _bare(Unit.Side.PLAYER, Vector2i(5, 3))
	var beside := _bare(Unit.Side.ENEMY, Vector2i(9, 4))
	var b := _arena([u, t, near, beside])
	t.add_status(&"conductive_1", 2)
	_check("thunderclap: locks on and waits", _use(b, u, &"thunderclap", t.cell) and b.pending_casts.size() == 1 and b.pending_casts[0].target == t)
	t.cell = Vector2i(8, 4)   # it follows the unit
	b._sync_follow_casts(t)
	Rules.forced_d20 = 1
	for i in 5:
		b._tick_casts()
	Rules.forced_d20 = 0
	_check("thunderclap: 5 ticks later, the target and every other unit within 2", _hurt(t) and _hurt(beside) and not _hurt(near))
	var after := t.hp
	var mid := beside.hp
	_ticks(b, Tuning.CLAP_BURST_TICKS)
	_check("thunderclap: a Conductive enemy bursts 5 ticks later on every unit within 1", beside.hp < mid and t.hp == after)

func _test_picket() -> void:
	var u := _thunderer(&"picket_line")
	var a := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var c := _bare(Unit.Side.PLAYER, Vector2i(3, 7))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 5))
	var b := _arena([u, a, c, foe])
	_check("picket line: an ally, then a second within 5", _use(b, u, &"picket_line", a.cell, c.cell - a.cell))
	b._objects_on_turn(foe)
	_check("picket line: at an enemy's turn start, the line between them", _hurt(foe) and not _hurt(a) and not _hurt(c))
	a.cell = Vector2i(10, 1)
	b._objects_on_turn(foe)
	_check("picket line: it snaps past 6 tiles apart", b.board_objects.is_empty())
	var far := _bare(Unit.Side.PLAYER, Vector2i(9, 8))
	var fb := _arena([_thunderer(&"picket_line"), a, far])
	_check("picket line: not past 5 apart", not _use(fb, fb.units[0], &"picket_line", a.cell, far.cell - a.cell))

func _test_kept() -> void:
	var u := _thunderer(&"thunder_orb")
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, e])
	_check("thunder orb: still down a line", _use(b, u, &"thunder_orb", Vector2i(4, 1)) and _hurt(e))
	var r := _thunderer(&"rolling_thunder")
	var first := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var rb := _arena([r, first])
	_use(rb, r, &"rolling_thunder", Vector2i(2, 1))
	_ticks(rb, 3)
	_check("rolling thunder: still rolls", _hurt(first))
	var eye := _arena([_thunderer(&"eyewall"), _bare(Unit.Side.ENEMY, Vector2i(5, 5)), _bare(Unit.Side.ENEMY, Vector2i(5, 4))])
	_check("eyewall: still the ring, not its center", eye.victims_at(eye.units[0], SkillCatalog.by_id(&"eyewall"), Vector2i(5, 5)).size() == 1)

func _test_statuses() -> void:
	var u := _thunderer(&"tuning_fork")
	u.learn(SkillCatalog.by_id(&"far_bolt"))
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, e])
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"tuning_fork"), e, {"success": false}, {}, u)
	_check("tuning fork: Reverb II at 3", e.status_in(&"reverb") == &"reverb_2" and e.fracture_stacks == 0)
	_use(b, u, &"far_bolt", e.cell)
	var after := e.hp
	_check("reverb: the next lightning hit sets the ring, and the status goes", e.status_in(&"reverb") == &"" and b.board_objects.size() == 1)
	_ticks(b, Tuning.REVERB_TICKS)
	_check("reverb II: 10 ticks later it rings in full", 400 - e.hp == 2 * (400 - after) and b.board_objects.is_empty())
	var rod := _thunderer(&"lightning_rod")
	var x := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var y := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var rb := _arena([rod, x, y])
	x.fracture_stacks = 3
	rb._consume_stacks(SkillCatalog.by_id(&"lightning_rod"), x, {"success": false}, {}, rod)
	_check("conductive II: lightning on it reaches enemies within 2", rb._lightning_reach(rod, [x]).has(y))
	y.add_status(&"insulated", 2)
	_check("insulated: lightning passes it by", not rb._lightning_reach(rod, [x, y]).has(y))
	var mage := _bare(Unit.Side.ENEMY, Vector2i(2, 2))
	mage.energy_type = Unit.Energy.Type.ARCANE
	mage.grant_role_instant()
	_check("an Arcane enemy's role Instant is Flash now", mage.abilities.any(func(a: Ability) -> bool: return a.get("skill_id") == &"flash"))
