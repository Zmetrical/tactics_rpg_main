extends SceneTree
## godot --headless --path . -s res://scripts/tests/enemy_ai_test.gd  (roadmap Phase 4). Expect FAILS 0.
## The scoring brain, enemy turns, the human roster, range display and the Warlord's horn. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const AiRoles = preload("res://scripts/battle/ai_roles.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const W := 12
const H := 10

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_brain()
	_test_turns()
	_test_roster()
	_test_threat()
	_test_horn()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _grid() -> Grid:
	var g := Grid.new()
	for x in W:
		for y in H:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _item(file: String) -> Item:
	return load("res://data/items/%s.tres" % file)

## A unit of `file` with its own copy of the data, so a test can give it any role. `weapon` replaces its main hand.
func _unit(file: String, side: int, cell: Vector2i, role: StringName = &"", weapon: String = "") -> Unit:
	var data: Resource = load("res://data/units/%s.tres" % file).duplicate()
	data.ai_role = role
	var u := Unit.new(data, side, cell)
	u.ap = u.max_ap
	if weapon != "":
		u.equipment.unequip(Equipment.Slot.PRIMARY)
		u.equipment.try_equip(_item(weapon), Equipment.Slot.PRIMARY)
		u.mods.assign([u.data.str_mod, u.data.dex_mod, u.data.con_mod, u.data.int_mod, u.data.wis_mod])
	return u

func _battle(units: Array, g: Grid = null) -> Battle:
	var typed: Array[Unit] = []
	typed.assign(units)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var b := Battle.new(g if g != null else _grid(), typed, rng)
	for u: Unit in typed:
		u.height = b.grid.height_at(u.cell)
	return b

func _test_brain() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	# finishes_a_wounded_target
	var a := _unit("orc", E, Vector2i(5, 5), &"brawler")
	var healthy := _unit("fighter", P, Vector2i(5, 6))
	var hurt := _unit("fighter", P, Vector2i(4, 5))
	hurt.hp = 1
	var plan := AiBrain.plan_turn(_battle([a, healthy, hurt]), a)
	_check("finishes_a_wounded_target", plan["ability"] != null and plan["aim"] == hurt.cell)
	# hunter_prefers_the_caster
	a = _unit("goblin", E, Vector2i(5, 5), &"hunter", "dagger")
	var tank := _unit("fighter", P, Vector2i(5, 6))
	var caster := _unit("mage", P, Vector2i(4, 5))
	plan = AiBrain.plan_turn(_battle([a, tank, caster]), a)
	_check("hunter_prefers_the_caster", plan["aim"] == caster.cell)
	# marksman_takes_height
	var g := _grid()
	g.set_tile(Vector2i(3, 3), 1)
	a = _unit("goblin_archer", E, Vector2i(2, 3), &"marksman", "crossbow")
	a.ap = 1.0   # no shot left: a Crossbow can't fire after moving anyway, so the last point goes on the rise
	var far := _unit("fighter", P, Vector2i(8, 3))
	far.ap = 0.0
	plan = AiBrain.plan_turn(_battle([a, far], g), a)
	_check("marksman_takes_height", plan["cell"] == Vector2i(3, 3))
	# seeks_advantage
	a = _unit("goblin", E, Vector2i(4, 4), &"brawler", "dagger")
	var t := _unit("fighter", P, Vector2i(5, 5))
	t.facing = Vector2i(-1, 0)
	plan = AiBrain.plan_turn(_battle([a, t]), a)
	_check("seeks_advantage: stands behind", plan["cell"] == Vector2i(6, 5))
	# guard_stays_by_allies
	a = _unit("orc", E, Vector2i(5, 5), &"guard")
	var ally := _unit("goblin", E, Vector2i(5, 3))
	var distant := _unit("fighter", P, Vector2i(11, 9))
	distant.ap = 0.0
	plan = AiBrain.plan_turn(_battle([a, ally, distant]), a)
	_check("guard_stays_by_allies", Grid.distance(plan["cell"], ally.cell) == 1)
	# aoe_avoids_allies
	a = _unit("goblin", E, Vector2i(5, 3), &"caster")
	var near_foe := _unit("fighter", P, Vector2i(5, 5))
	var side_ally := _unit("goblin", E, Vector2i(4, 5))
	var arc := _fire_arc()
	var b := _battle([a, near_foe, side_ally])
	var w := AiRoles.of(a)
	_check("aoe_avoids_allies", AiBrain.action_value(b, a, a.cell, arc, Vector2i(6, 5), w) > AiBrain.action_value(b, a, a.cell, arc, Vector2i(5, 5), w))
	# hurt_archer_backs_away
	a = _unit("goblin_archer", E, Vector2i(5, 5), &"marksman", "crossbow")
	a.hp = 1
	var melee := _unit("fighter", P, Vector2i(5, 7))
	melee.ap = 0.0
	plan = AiBrain.plan_turn(_battle([a, melee]), a)
	_check("hurt_archer_backs_away", Grid.distance(plan["cell"], melee.cell) > melee.move_range + 1)
	# brain_uses_no_rng
	b = _battle([a, melee])
	var before: int = b.rng.state
	AiBrain.plan_turn(b, a)
	_check("brain_uses_no_rng", b.rng.state == before)
	_check("brain leaves the unit where it was", a.cell == Vector2i(5, 5) and not a.moved)
	# plan_turn_is_fast
	var crowd: Array = []
	for i in 6:
		crowd.append(_unit("fighter", P, Vector2i(1, 2 + i)))
		crowd.append(_unit("goblin", E, Vector2i(9, 2 + i)))
	b = _battle(crowd)
	var start := Time.get_ticks_usec()
	AiBrain.plan_turn(b, crowd[1])
	var ms := (Time.get_ticks_usec() - start) / 1000.0
	print("note  plan_turn took %.1f ms" % ms)
	_check("plan_turn_is_fast", ms < 50.0)

## Runs `u`'s AI turn; a human player's turn after it stops the chain. -> {ended, actions}
func _run_turn(b: Battle, u: Unit) -> Dictionary:
	var out := {"ended": false, "actions": 0}
	b.turn_ended.connect(func(who: Unit) -> void:
		if who == u:
			out["ended"] = true)
	b.action_executed.connect(func(user: Unit, _a: Ability, _c: Vector2i, _r: Array, _t: String) -> void:
		if user == u:
			out["actions"] += 1)
	b.current = u
	b._run_ai(u)
	return out

func _test_turns() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	var a := _unit("goblin", E, Vector2i(2, 2), &"brawler")
	a.equipment.unequip(Equipment.Slot.PRIMARY)
	var foe := _unit("fighter", P, Vector2i(9, 9))
	var r := _run_turn(_battle([a, foe]), a)
	_check("no_ability_ends_turn: turn ended", r["ended"])
	_check("no_ability_ends_turn: closes in", Grid.distance(a.cell, foe.cell) < 14)
	a = _unit("goblin", E, Vector2i(2, 2), &"caster")
	a.set_discipline_rank(&"cinder", 2)
	var lance := _pyre()   # a charged skill (Gale Lance was cut on 2026-11-11)
	a.learn(lance)
	foe = _unit("fighter", P, Vector2i(6, 2))
	var b := _battle([a, foe])
	b.current = a
	for _pip in 3:   # Pyre Burst costs 3
		a.add_energy()
	b.use_ability(a, lance, foe.cell)
	var cell := a.cell
	r = _run_turn(b, a)
	_check("charging_unit_ends_turn: turn ended", r["ended"])
	_check("charging_unit_ends_turn: stayed put", a.cell == cell)
	a = _unit("orc", E, Vector2i(5, 5), &"brawler")
	var box: Array = [a]
	for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
		box.append(_unit("fighter", P, a.cell + d))
	r = _run_turn(_battle(box), a)
	_check("boxed_in_unit_still_attacks", r["actions"] >= 1 and a.cell == Vector2i(5, 5) and r["ended"])
	a = _unit("goblin", E, Vector2i(5, 5), &"brawler")   # an orc's axe costs 3: one swing a turn
	a.ap = a.max_ap
	foe = _unit("fighter", P, Vector2i(5, 6))
	foe.max_hp = 999
	foe.hp = 999
	r = _run_turn(_battle([a, foe]), a)
	_check("enemy_acts_twice_when_it_can_pay", r["actions"] == 2)
	var fight: Array = []
	for i in 3:
		fight.append(_unit("fighter", P, Vector2i(1, 2 + i), &"brawler"))
		fight.append(_unit("goblin", E, Vector2i(10, 2 + i), &"hunter"))
	b = _battle(fight)
	b.oa_decider = func(_reactor: Unit, _mover: Unit) -> bool: return true
	var turns := [0]
	b.turn_started.connect(func(u: Unit) -> void:
		turns[0] += 1
		if turns[0] >= 200:
			b._finish(false)
		elif u.side == P:
			b._run_ai(u))
	b.start()
	print("note  whole fight took %d unit turns" % turns[0])
	_check("whole_fight_finishes", b.state == Battle.State.ENDED and turns[0] < 200)

func _test_roster() -> void:
	var roles := {"bandit": &"hunter", "deserter": &"coward", "crossbowman": &"marksman", "knight": &"guard", "hedge_mage": &"caster", "war_priest": &"caster"}
	for file: String in roles:
		var u := Unit.new(load("res://data/units/%s.tres" % file), Unit.Side.ENEMY, Vector2i.ZERO)
		_check("six_humans_load_with_role: %s" % file, u.data.ai_role == roles[file])
		_check("six_humans_load_with_sprite: %s" % file, UnitSprites.has_character(file) and UnitSprites.sheet_for(file) != null)
		_check("human has a weapon: %s" % file, u.equipment.get_item(Equipment.Slot.PRIMARY) != null)
	var knight := Unit.new(load("res://data/units/knight.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	_check("knight wears plate and a shield", knight.armor_type == 2 and Equipment.MAIN_SLOTS.any(func(s: int) -> bool: var it = knight.equipment.get_item(s); return it != null and it.off_hand_kind != &""))
	var mage := Unit.new(load("res://data/units/hedge_mage.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	_check("enemy_skills_are_learned_and_usable", mage.abilities.has(SkillCatalog.by_id(&"glare")) and mage.abilities.has(SkillCatalog.by_id(&"sandblast")))
	var bandit := Unit.new(load("res://data/units/bandit.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	_check("bandit can Exploit with its dagger", bandit.abilities.has(SkillCatalog.by_id(&"exploit")))
	_check("archer is a marksman", load("res://data/units/goblin_archer.tres").ai_role == &"marksman")
	for biome: String in ["plains", "forest", "ridge"]:
		var names: Array = load("res://data/biomes/%s.tres" % biome).enemy_roster.map(func(d) -> String: return d.resource_path.get_file().get_basename())
		_check("rosters_mix_humans: %s %s" % [biome, names], names.size() == 6 and names.any(func(n: String) -> bool: return roles.has(n)))
	_check("no_recruit_pool_change", (load("res://data/run/progression_tuning.gd") as GDScript).get_script_constant_map()["RECRUIT_POOL"].size() == 4)

func _test_threat() -> void:
	var g := _grid()
	var u := _unit("goblin", Unit.Side.ENEMY, Vector2i(5, 5), &"brawler")
	u.move_range = 2
	u.ap = 0.0
	var t := AiBrain.threat_cells(g, u, {})
	_check("threat_cells_cover_move_and_range: move", t["move"].size() == 13)   # diamond of radius 2, own tile included
	_check("threat_cells_cover_move_and_range: attack", t["attack"].size() == 25)   # diamond of radius 3
	u.moved = true
	_check("threat_uses_a_full_turn", AiBrain.threat_cells(g, u, {})["move"].size() == 13)
	u.ap = 1.0
	_check("threat_counts_the_saved_ap", AiBrain.threat_cells(g, u, {})["move"].size() == 25)   # 3 AP to walk, 2 to attack
	u.ap = 0.0
	var occ := {Vector2i(6, 5): true}
	var blocked := AiBrain.threat_cells(g, u, occ)
	_check("threat_respects_walls_and_units", not blocked["move"].has(Vector2i(6, 5)))
	var mage := _unit("mage", Unit.Side.ENEMY, Vector2i(5, 5))
	mage.move_range = 0
	var spells_only := AiBrain.threat_cells(g, mage, {})
	var reach := 1
	for a: Ability in mage.abilities:
		if a.damage_dice != "" and not (a is SpellDef):
			reach = maxi(reach, a.range_tiles)
	var far_tile := Vector2i(5, 5) + Vector2i(reach + 1, 0)
	_check("threat_cells_ignore_spells", not spells_only["attack"].has(far_tile))
	var edge := _unit("goblin", Unit.Side.ENEMY, Vector2i(0, 0), &"brawler")
	edge.move_range = 1
	_check("threat stays on the map", AiBrain.threat_cells(g, edge, {})["attack"].keys().all(func(c: Vector2i) -> bool: return g.has_tile(c)))

func _warlord_fight(g: Grid = null) -> Array:
	var boss := _unit("orc_warlord", Unit.Side.ENEMY, Vector2i(5, 5), &"brawler")
	boss.physical_armor = 0
	boss.magic_barrier = 0
	boss.physical_resistance = 0.0
	var hero := _unit("fighter", Unit.Side.PLAYER, Vector2i(5, 6) if g == null else Vector2i(1, 0))
	if g != null:
		boss.cell = Vector2i(0, 0)
	return [_battle([boss, hero], g), boss, hero]

func _test_horn() -> void:
	var f := _warlord_fight()
	var b: Battle = f[0]
	var boss: Unit = f[1]
	var hero: Unit = f[2]
	var joined: Array = []
	b.unit_joined.connect(func(u: Unit) -> void: joined.append(u))
	boss.hp = boss.max_hp / 2 + 1
	b._apply_damage(hero, boss, 1, {})
	_check("no horn above half HP", joined.is_empty() or boss.hp * 2 <= boss.max_hp)
	boss.hp = boss.max_hp / 2 + 1
	b._apply_damage(hero, boss, 5, {})
	_check("horn_sounds_at_half_hp", joined.size() == 2 and b.units.size() == 4)
	_check("horn calls orcs", joined.all(func(u: Unit) -> bool: return u.data.resource_path.ends_with("orc.tres") and u.side == Unit.Side.ENEMY))
	_check("joined units stand on free tiles", joined[0].cell != joined[1].cell and b.unit_at(joined[0].cell) == joined[0])
	_check("joined_orcs_take_turns", b.units.has(joined[0]) and joined[0].ct == 0)
	b._apply_damage(hero, boss, 1, {})
	_check("horn_sounds_once", b.units.size() == 4)
	boss.hp = 0
	_check("fight_stays_open_after_the_horn", not b.check_end())
	f = _warlord_fight()
	f[1].hp = 3
	f[0]._apply_damage(f[2], f[1], 999, {})
	_check("no_horn_if_the_hit_kills", f[0].units.size() == 2)
	var tiny := Grid.new()
	tiny.set_tile(Vector2i(0, 0), 0)
	tiny.set_tile(Vector2i(1, 0), 0)
	f = _warlord_fight(tiny)
	f[1].hp = f[1].max_hp / 2
	f[0]._apply_damage(f[2], f[1], 1, {})
	_check("horn_with_no_room", f[0].units.size() == 2)


## Flame Arc as it was, a fire area that reads Cinder's ground and catches allies (cut from the catalog on 2026-11-11).
func _fire_arc() -> SkillDef:
	var s := SkillDef.new()
	s.skill_id = &"test_flame_arc"
	s.display_name = "Test Flame Arc"
	s.discipline = &"cinder"
	s.roll = Ability.Roll.SAVE
	s.stat = Ability.Stat.INT
	s.save_stat = Ability.Stat.DEX
	s.damage_type = Ability.DamageType.MAGICAL
	s.damage_dice = "2d6"
	s.range_tiles = 2
	s.area_radius = 1
	s.cooldown_turns = 1
	s.ap_cost = 2.0
	s.ground = &"fire"
	return s


## Pyre Burst as it was: a charged fire area of Cinder's (cut from the catalog on 2026-11-12).
func _pyre() -> SkillDef:
	var s := SkillDef.new()
	s.skill_id = &"test_pyre_burst"
	s.display_name = "Test Pyre Burst"
	s.discipline = &"cinder"
	s.roll = Ability.Roll.SAVE
	s.stat = Ability.Stat.INT
	s.save_stat = Ability.Stat.DEX
	s.damage_type = Ability.DamageType.MAGICAL
	s.damage_dice = "3d6"
	s.range_tiles = 3
	s.area_radius = 2
	s.charge_speed = 18
	s.cooldown_turns = 4
	s.energy_cost = 3
	s.ap_cost = 2.0
	s.ground = &"fire"
	return s
