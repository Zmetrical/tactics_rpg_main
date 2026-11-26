extends SceneTree
## godot --headless --path . -s res://scripts/tests/class_weapon_test.gd  (roadmap Phase 3). Expect FAILS 0.
## Weapons, matchups, Advantage, skills, classes. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const P = preload("res://data/run/progression_tuning.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const BoardAI = preload("res://scripts/board/board_ai.gd")
const Power = preload("res://scripts/rival/power.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Recruit = preload("res://scripts/progression/recruit_logic.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const AttackForecast = preload("res://ui/hud/attack_forecast.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_weapon_data()
	_test_conditions()
	_test_flat_bonuses()
	_test_steps()
	_test_matchups()
	_test_scaling()
	_test_edges()
	_test_skill_weapons()
	_test_classes()
	_test_recruits_and_rivals()
	_test_old_saves()
	_test_forecast()
	_test_weapon_band()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _unit(file: String, side: int = Unit.Side.PLAYER) -> Unit:
	return Unit.new(load("res://data/units/%s.tres" % file), side, Vector2i.ZERO)

func _item(file: String) -> Item:
	return load("res://data/items/%s.tres" % file)

func _test_weapon_data() -> void:
	for f in DirAccess.get_files_at("res://data/items"):
		var it := load("res://data/items/" + f.trim_suffix(".remap")) as Item
		if it != null and it.is_weapon():
			_check("weapon_families_are_set: %s" % f, it.weapon_type != Weapons.Type.NONE)
	var want := {"spear": Weapons.Type.SPEAR, "mace": Weapons.Type.MACE, "dagger": Weapons.Type.DAGGER, "crossbow": Weapons.Type.CROSSBOW,
			"ember_staff": Weapons.Type.STAFF, "storm_staff": Weapons.Type.STAFF, "thorn_staff": Weapons.Type.STAFF, "stone_staff": Weapons.Type.STAFF,
			"longsword": Weapons.Type.SWORD, "greataxe": Weapons.Type.AXE, "shortbow": Weapons.Type.BOW, "quarterstaff": Weapons.Type.STAFF}
	for f: String in want:
		_check("new_items_load: %s" % f, _item(f) != null and _item(f).weapon_type == want[f] and _item(f).ability != null)
	_check("spear has reach 2", _item("spear").ability.reach and _item("spear").ability.range_tiles == 2)
	_check("quarterstaff is Torrent", _item("quarterstaff").school == &"torrent")
	_check("ember staff is Cinder", _item("ember_staff").school == &"cinder")
	var armor := {"fighter": Weapons.Armor.MAIL, "ranger": Weapons.Armor.UNARMORED, "mage": Weapons.Armor.UNARMORED,
			"goblin": Weapons.Armor.UNARMORED, "goblin_archer": Weapons.Armor.UNARMORED, "orc": Weapons.Armor.MAIL, "orc_warlord": Weapons.Armor.PLATE}
	for f: String in armor:
		_check("enemy_armor_matches_record: %s" % f, _unit(f).armor_type == armor[f])
	var u := _unit("fighter")
	var sword := u.equipment.get_item(Equipment.Slot.PRIMARY)
	_check("weapon_for_finds_the_granting_item", u.weapon_for(sword.ability) == sword)
	_check("weapon_for a skill falls back to main hand", u.weapon_for(Ability.new()) == sword)
	u.equipment.unequip(Equipment.Slot.PRIMARY)
	_check("weapon_for with nothing wielded is null", u.weapon_for(Ability.new()) == null)

## A fighter wielding `weapon` against a goblin in front of it. Both at full health, flat ground.
func _duel(weapon: String) -> Array:
	var a := _unit("fighter")
	var t := _unit("goblin", Unit.Side.ENEMY)
	a.equipment.unequip(Equipment.Slot.PRIMARY)
	a.equipment.try_equip(_item(weapon), Equipment.Slot.PRIMARY)
	a.cell = Vector2i(1, 0)
	t.cell = Vector2i(0, 0)
	t.facing = Vector2i(1, 0)
	a.facing = Vector2i(-1, 0)
	return [a, t]

func _cond(label: String, pair: Array, want: bool, others: Array = []) -> void:
	var a: Unit = pair[0]
	var ab: Ability = a.equipment.get_item(Equipment.Slot.PRIMARY).ability
	var units: Array = [a, pair[1]] + others
	_check("weapon condition: %s" % label, (Rules.weapon_condition(a, pair[1], ab, units) != "") == want)
	_check("get_roll_mode: %s" % label, (Rules.get_roll_mode(a, pair[1], ab, units) == Rules.Mode.ADV) == want)

func _test_conditions() -> void:
	Rules.map = null   # no battle here: nothing but units blocks a push
	var d := _duel("longsword")
	_cond("sword, alone with the target", d, true)
	var crowd := _unit("goblin", Unit.Side.ENEMY)
	crowd.cell = Vector2i(-1, 0)
	_cond("sword, someone else next to the target", d, false, [crowd])
	d = _duel("spear")
	_cond("spear, alone", d, false)
	var ally := _unit("mage")
	ally.cell = Vector2i(1, 1)
	_cond("spear, beside an ally", d, true, [ally])
	ally.hp = 0
	_cond("spear, beside a dead ally", d, false, [ally])
	d = _duel("greataxe")
	_cond("axe, one enemy close", d, false)
	var second := _unit("goblin", Unit.Side.ENEMY)
	second.cell = Vector2i(2, 0)
	_cond("axe, two enemies close", d, true, [second])
	d = _duel("mace")
	_cond("mace, open behind", d, false)
	_cond("mace, unit behind", d, true, [crowd])
	d = _duel("shortbow")
	d[1].cell = Vector2i(5, 0)   # not adjacent: a bow beside its target has Disadvantage too
	_cond("bow, inside its range", d, false)
	d[1].cell = d[0].cell + Vector2i(d[0].equipment.get_item(Equipment.Slot.PRIMARY).ability.range_tiles, 0)
	_cond("bow, at maximum range", d, true)
	d = _duel("crossbow")
	d[1].cell = Vector2i(5, 0)
	_cond("crossbow, level", d, false)
	d[0].height = 1
	_cond("crossbow, higher", d, true)
	d = _duel("dagger")
	_cond("dagger, in front", d, false)
	d[1].facing = Vector2i(-1, 0)
	_cond("dagger, behind", d, true)
	d = _duel("quarterstaff")
	d[1].cell = Vector2i(5, 0)   # a ranged staff beside an enemy has Disadvantage too
	_cond("torrent staff, dry", d, false)
	d[1].standing_on = &"water"
	_cond("torrent staff, on water", d, true)
	d = _duel("ember_staff")
	d[1].cell = Vector2i(5, 0)
	d[1].standing_on = &"water"
	_cond("cinder staff ignores water", d, false)
	# Another unit beside the target, so only the tested source can give Advantage.
	d = _duel("longsword")
	d[1].facing = Vector2i(0, 1)
	_cond("flanking_no_longer_gives_advantage", d, false, [crowd])
	for id: StringName in [&"exposed", &"restrained", &"stun", &"silence"]:
		d = _duel("longsword")
		d[1].statuses[id] = 1
		_check("status gives Advantage: %s" % id, Rules.get_roll_mode(d[0], d[1], d[0].equipment.get_item(Equipment.Slot.PRIMARY).ability, [d[0], d[1], crowd]) == Rules.Mode.ADV)

func _test_flat_bonuses() -> void:
	var d := _duel("longsword")
	var a: Unit = d[0]
	var t: Unit = d[1]
	var ab := Ability.new()
	ab.accuracy = 50
	var base := Rules.hit_chance(a, t, ab)
	t.facing = Vector2i(-1, 0)
	_check("behind_adds_10", Rules.hit_chance(a, t, ab) == base + 10)
	t.facing = Vector2i(1, 0)
	a.height = 1
	_check("high_ground_adds_5", Rules.hit_chance(a, t, ab) == base + 5)
	t.facing = Vector2i(-1, 0)
	_check("both add up", Rules.hit_chance(a, t, ab) == base + 15)

func _test_steps() -> void:
	var table := {"1d4": "1d6", "1d6": "1d8", "1d8": "1d10", "1d10": "1d12", "1d12": "1d12", "2d6": "2d8", "3d8": "3d10", "2d12": "2d12", "": ""}
	for dice: String in table:
		_check("step_dice_table: %s" % dice, Rules.step_dice(dice) == table[dice])
	_check("d12 steps to +2", Rules.step_bonus("1d12") == 2 and Rules.step_bonus("2d12") == 2)
	_check("other dice have no step bonus", Rules.step_bonus("1d10") == 0)

func _test_matchups() -> void:
	var d := _duel("greataxe")
	var a: Unit = d[0]
	var t: Unit = d[1]
	var axe: Ability = _item("greataxe").ability
	t.armor_type = Weapons.Armor.PLATE
	_check("matchup_only_when_strong: axe vs plate", is_equal_approx(Rules.matchup_mult(a, t, axe), 1.25))
	t.armor_type = Weapons.Armor.MAIL
	_check("matchup_only_when_strong: axe vs mail", is_equal_approx(Rules.matchup_mult(a, t, axe), 1.0))
	var staff := _duel("quarterstaff")
	staff[1].armor_type = Weapons.Armor.PLATE
	_check("matchup_only_when_strong: staff has none", is_equal_approx(Rules.matchup_mult(staff[0], staff[1], _item("quarterstaff").ability), 1.0))
	var spell := Ability.new()
	spell.damage_type = Ability.DamageType.MAGICAL
	t.armor_type = Weapons.Armor.PLATE
	_check("matchup_only_when_strong: spell has none", is_equal_approx(Rules.matchup_mult(a, t, spell), 1.0))

func _test_scaling() -> void:
	var u := _unit("fighter")
	u.mods = [3, 0, 0, 0, 0]
	var skill := Ability.new()
	skill.stat = Ability.Stat.STR
	skill.scaling_grade = Ability.Grade.S
	_check("scaling_uses_wielded_grade: B longsword, STR 3", Rules.scaling_bonus(u, skill) == 3)
	u.equipment.unequip(Equipment.Slot.PRIMARY)
	_check("scaling_uses_wielded_grade: no weapon", Rules.scaling_bonus(u, skill) == 0)
	u.equipment.try_equip(_item("dagger"), Equipment.Slot.PRIMARY)
	var spell := Ability.new()
	spell.stat = Ability.Stat.STR
	spell.damage_type = Ability.DamageType.MAGICAL
	_check("scaling_uses_wielded_grade: spell with B dagger", Rules.scaling_bonus(u, spell) == 3)

func _test_edges() -> void:
	var d := _duel("spear")
	var spear: Ability = _item("spear").ability
	var a: Unit = d[0]
	var t: Unit = d[1]
	t.cell = Vector2i(3, 0)
	var near := _unit("goblin", Unit.Side.ENEMY)
	near.cell = Vector2i(0, 0)
	_check("spear_is_not_ranged: no Disadvantage with an enemy adjacent", Rules.get_roll_mode(a, t, spear, [a, t, near]) != Rules.Mode.DIS)
	_check("spear_is_not_ranged: plays as melee", CombatDirector.classify(spear) == CombatDirector.Kind.MELEE)
	d = _duel("longsword")
	a = d[0]
	t = d[1]
	var sword: Ability = a.equipment.get_item(Equipment.Slot.PRIMARY).ability
	t.height = 1   # uphill Disadvantage against the undamaged-target Advantage
	var mode := Rules.get_roll_mode(a, t, sword, [a, t])
	_check("cancelled_advantage_gives_no_step: mode", mode == Rules.Mode.NORMAL)
	var plain := Ability.new()
	plain.damage_dice = "1d12"
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var lo := 99
	for i in 40:
		lo = mini(lo, Rules.roll_damage(rng, plain, false, null, Rules.Mode.ADV))
	_check("Advantage adds the d12 bonus", lo >= 3)
	lo = 99
	for i in 40:
		lo = mini(lo, Rules.roll_damage(rng, plain, false, null, mode))
	_check("cancelled_advantage_gives_no_step: damage", lo < 3)
	var w := _duel("quarterstaff")
	w[1].standing_on = &"water"
	var s := Ability.new()
	s.roll = Ability.Roll.SAVE
	s.stat = Ability.Stat.INT
	s.damage_type = Ability.DamageType.MAGICAL
	_check("staff_spell_condition applies to a save", Rules.save_mode(w[0], w[1], s, [w[0], w[1]]) == Rules.Mode.DIS)
	w[1].standing_on = &""
	_check("no condition, normal save", Rules.save_mode(w[0], w[1], s, [w[0], w[1]]) == Rules.Mode.NORMAL)

func _test_skill_weapons() -> void:
	for skill in SkillCatalog.all():
		# A magic school needs no weapon even when it hits physically: Tremor is WIS magic dealing physical damage
		# (docs/decisions/combat/2026-11-12-tremor-rework.md).
		var magic := Discipline.branch_of(skill.discipline) >= Discipline.Branch.ARCANE
		if skill.damage_type == Ability.DamageType.PHYSICAL and not magic:
			_check("every_physical_skill_has_a_requirement: %s" % skill.skill_id, not skill.required_weapons.is_empty())
		else:
			_check("spells_need_no_weapon: %s" % skill.skill_id, skill.required_weapons.is_empty())
	var aimed := SkillCatalog.by_id(&"unbroken_aim")
	_check("unbroken aim takes a bow or crossbow", aimed.required_weapons == [Weapons.Type.BOW, Weapons.Type.CROSSBOW])
	var u := _unit("ranger")
	_check("ranger learns unbroken aim", u.learn(aimed))
	_check("skill_returns_with_weapon: usable with a bow", u.has_weapon_for(aimed) and u.abilities.has(aimed))
	var bow := u.equipment.get_item(Equipment.Slot.PRIMARY)
	u.equipment.unequip(Equipment.Slot.PRIMARY)
	_check("skill_returns_with_weapon: gone without it", not u.has_weapon_for(aimed) and not u.abilities.has(aimed))
	_check("skill_returns_with_weapon: stays memorized", u.is_memorized(aimed))
	u.equipment.try_equip(bow, Equipment.Slot.PRIMARY)
	_check("skill_returns_with_weapon: back on re-equip", u.abilities.has(aimed))
	var caster := _unit("mage")
	var arc := _fire_arc()
	caster.learn(arc)
	caster.equipment.unequip(Equipment.Slot.PRIMARY)
	_check("casting works with no weapon", caster.abilities.has(arc))

func _member(file: String, class_id: StringName = &"") -> Object:
	var m := BoardActor.Member.new()
	m.unit_data = load("res://data/units/%s.tres" % file)
	m.current_hp = m.unit_data.max_hp
	m.class_id = class_id
	m.equipment = Equipment.new()
	Classes.apply_limits(m.equipment, Classes.id_of(m))
	return m

func _test_classes() -> void:
	var T := Weapons.Type
	var C: Dictionary = ClassTable.CLASSES
	_check("class_table: 12 classes", C.size() == 12)
	var knight: Dictionary = C[&"knight"]
	_check("class_table_matches_record: Knight", knight["armor"] == Weapons.Armor.PLATE and knight["move"] == 3 and knight["weapons"].has(T.MACE) and knight["weapons"].has(T.SWORD))
	var marksman: Dictionary = C[&"marksman"]
	_check("class_table_matches_record: Marksman", marksman["armor"] == Weapons.Armor.MAIL and marksman["move"] == 4 and marksman["weapons"].has(T.CROSSBOW) and marksman["weapons"].has(T.BOW))
	var storm: Dictionary = C[&"stormcaller"]
	_check("class_table_matches_record: Stormcaller", storm["disciplines"] == [&"torrent", &"tempest"] and storm["weapons"].has(T.DAGGER) and storm["weapons"].has(T.STAFF))
	var priest: Dictionary = C[&"war_priest"]
	_check("class_table_matches_record: War Priest", priest["armor"] == Weapons.Armor.PLATE and priest["move"] == 3 and priest["weapons"].has(T.SWORD) and priest["off_hand"].has(&"shield") and priest["off_hand"].has(&"tome"))
	_check("every promotion target exists", C.keys().all(func(k) -> bool: return C[k]["promotes_to"].all(func(p) -> bool: return C.has(p))))
	var mage := _member("mage")
	_check("mage's class comes from its unit", Classes.id_of(mage) == &"mage")
	_check("old goblin recruit is a Fighter", Classes.id_of(_member("goblin")) == &"fighter")
	var refused: Equipment.Result = mage.equipment.try_equip(_item("longsword"), Equipment.Slot.PRIMARY)
	_check("class_limits_refuse_weapon", not refused.ok and refused.reason.contains("Mage"))
	_check("class_limits_allow_staff", mage.equipment.try_equip(_item("quarterstaff")).ok)
	var fighter := _member("fighter")
	_check("preview keeps the limits", not _member("mage").equipment.preview(_item("longsword"), Equipment.Slot.PRIMARY).ok)
	var goblin := _unit("goblin", Unit.Side.ENEMY)
	goblin.equipment.unequip(Equipment.Slot.PRIMARY)
	_check("classless_unit_has_no_limits", goblin.equipment.try_equip(_item("crossbow")).ok and goblin.equipment.try_equip(_item("steel_plate")).ok)
	var f := _member("fighter")
	_check("home discipline always", Classes.can_spend(f, &"warrior"))
	_check("first outside discipline allowed", Classes.can_spend(f, &"rogue"))
	f.rank_bonus[&"rogue"] = 1
	_check("outside_discipline_capped_at_rank_1", not Classes.can_spend(f, &"rogue"))
	_check("only_one_outside_discipline", not Classes.can_spend(f, &"ranger"))
	_check("offered_disciplines is home only now", Classes.offered_disciplines(f) == [&"warrior"])
	var g := _member("fighter")
	_check("promotion_needs_level_4", not Classes.can_promote(g))
	g.level = P.PROMOTION_LEVEL
	_check("promotion at level 4", Classes.can_promote(g))
	_check("promotion_needs_a_listed_class", not Classes.promote(g, &"stormcaller") and Classes.id_of(g) == &"fighter")
	_check("promotes", Classes.promote(g, &"knight") and Classes.id_of(g) == &"knight")
	_check("no second promotion", not Classes.can_promote(g))
	g.equipment.try_equip(_item("mace"), Equipment.Slot.PRIMARY)
	var u := PartyUnit.build(g, Vector2i.ZERO)
	_check("promotion_changes_move_armor", u.move_range == 3 and u.armor_type == Weapons.Armor.PLATE)
	_check("promotion adds the weapon", u.equipment.get_item(Equipment.Slot.PRIMARY) != null)
	_check("promotion_keeps_old_weapons", g.equipment.try_equip(_item("longsword"), Equipment.Slot.PRIMARY).ok)
	var plain := PartyUnit.build(_member("ranger"), Vector2i.ZERO)
	_check("scout moves 5, unarmored", plain.move_range == 5 and plain.armor_type == Weapons.Armor.UNARMORED)

func _test_recruits_and_rivals() -> void:
	var aco := _member("acolyte")
	_check("acolyte_loads_with_class", Classes.id_of(aco) == &"acolyte" and aco.unit_data.discipline_ranks.get(&"verdant") == 2)
	_check("acolyte_has_a_sprite", UnitSprites.has_character("acolyte") and UnitSprites.sheet_for("acolyte") != null)
	_check("acolyte starts with a mace", _unit("acolyte").equipment.get_item(Equipment.Slot.PRIMARY).weapon_type == Weapons.Type.MACE)
	_check("recruit_pool_is_human", P.RECRUIT_POOL.size() == 4 and P.RECRUIT_POOL.has("res://data/units/acolyte.tres") and not P.RECRUIT_POOL.has("res://data/units/orc.tres") and not P.RECRUIT_POOL.has("res://data/units/goblin.tres") and not P.RECRUIT_POOL.has("res://data/units/goblin_archer.tres"))
	var f := _member("fighter")
	f.discipline_points = 3
	f.rank_bonus[&"rogue"] = 1
	Progression.auto_spend(f, [&"con"], &"rogue")
	_check("auto_spend_respects_cap", f.discipline_points == 0 and int(f.rank_bonus[&"rogue"]) == 1 and int(f.rank_bonus[&"warrior"]) == 3)
	_check("spend_discipline refuses past the cap", not Progression.spend_discipline(_with_point(f), &"rogue"))
	var r := _member("fighter")
	r.level = P.PROMOTION_LEVEL
	Progression.auto_spend(r, [&"con"])
	_check("rival_promotes_at_level_4", Classes.id_of(r) == &"knight")
	var young := _member("fighter")
	Progression.auto_spend(young, [&"con"])
	_check("rival stays base below level 4", Classes.id_of(young) == &"fighter")
	var mage := _member("mage")
	var long := _item("longsword")
	_check("rival_ignores_forbidden_gear: no gain", Power.gear_gain([mage], long) == 0.0)
	_check("rival_ignores_forbidden_gear: not worn", Power.auto_equip([mage], long) == null)
	var band := BoardActor.new()
	band.party = [mage]
	BoardAI._gain_item(band, long)
	_check("rival_ignores_forbidden_gear: carried", band.items.has(long))
	var offer := {"unit": "res://data/units/mage.tres", "level": 1, "price": 0, "taken": false}
	var hire := BoardActor.Member.new()
	hire.equipment = Equipment.new()
	Recruit.fill(hire, offer)
	_check("a recruit gets class limits", hire.equipment.limit_label == "Mage")

func _with_point(m: Object) -> Object:
	m.discipline_points = 1
	return m

func _test_old_saves() -> void:
	for pair: Array in [["fighter", &"fighter"], ["ranger", &"scout"], ["mage", &"mage"]]:
		_check("old_member_gets_class_from_unit: %s" % pair[0], Classes.id_of(_member(pair[0])) == pair[1])
	_check("old_goblin_recruit_becomes_fighter", Classes.id_of(_member("orc")) == &"fighter")
	var m := _member("mage")
	var long := _item("longsword")
	var staff := _item("quarterstaff")
	var gear := [{"item": long, "slot": Equipment.Slot.PRIMARY}, {"item": staff, "slot": Equipment.Slot.SECONDARY}]
	var refused: Array = Classes.restore_gear(m, gear)
	_check("load_moves_forbidden_gear_to_bag: refused", refused.size() == 1 and refused[0]["item"] == long and refused[0]["slot"] == Equipment.Slot.PRIMARY)
	_check("load_moves_forbidden_gear_to_bag: legal gear worn", m.equipment.get_item(Equipment.Slot.SECONDARY) == staff)
	Classes.keep_worn(m, refused[0])
	_check("gear with no bag room stays on the member", m.equipment.get_item(Equipment.Slot.PRIMARY) == long or m.equipment.get_item(Equipment.Slot.SECONDARY) == long)

func _has_line(lines: Array, part: String) -> bool:
	return lines.any(func(l: String) -> bool: return l.contains(part))

func _test_forecast() -> void:
	var d := _duel("greataxe")
	var a: Unit = d[0]
	var t: Unit = d[1]
	var axe: Ability = _item("greataxe").ability
	t.hp = 1
	t.armor_type = Weapons.Armor.PLATE
	t.ac = 16
	a.height = 1
	t.facing = Vector2i(-1, 0)
	var near := _unit("goblin", Unit.Side.ENEMY)
	near.cell = a.cell + Vector2i(1, 0)
	var lines: Array = Array(Rules.explain(a, t, axe, [a, t, near]))
	_check("forecast_explains_every_bonus: Advantage names its cause", _has_line(lines, "Advantage: 2 enemies next to you (Axe)"))
	_check("forecast_explains_every_bonus: matchup", _has_line(lines, "Strong: Axe vs Plate +25%"))
	_check("forecast_explains_every_bonus: behind", _has_line(lines, "Behind: +2"))
	_check("forecast_explains_every_bonus: high ground", _has_line(lines, "High ground: +1"))
	_check("forecast_explains_every_bonus: AC", Rules.armor_class(t) == 14)
	t.statuses[&"exposed"] = 1
	_check("forecast names a status", _has_line(Array(Rules.explain(a, t, axe, [a, t])), "Advantage: target is Exposed I"))
	t.statuses.clear()
	var e := _duel("longsword")
	e[1].hp -= 1
	e[0].height = 0
	e[1].height = 1
	_check("forecast names Disadvantage", _has_line(Array(Rules.explain(e[0], e[1], e[0].equipment.get_item(Equipment.Slot.PRIMARY).ability, [e[0], e[1]])), "Disadvantage: uphill"))
	var plain := _duel("mace")
	plain[0].mods.assign([0, 0, 0, 0, 0])
	plain[1].armor_type = Weapons.Armor.UNARMORED
	var mace: Ability = _item("mace").ability
	var row := AttackForecast.build(plain[0], plain[1], mace, Rules.Mode.NORMAL, [plain[0], plain[1]])
	_check("forecast damage is the plain dice", row["dmg_min"] == 3 and row["dmg_max"] == 10)
	var adv := AttackForecast.build(plain[0], plain[1], mace, Rules.Mode.ADV, [plain[0], plain[1]])
	_check("forecast_damage_includes_step", adv["dmg_min"] == 3 and adv["dmg_max"] == 12)
	plain[1].armor_type = Weapons.Armor.MAIL
	var strong := AttackForecast.build(plain[0], plain[1], mace, Rules.Mode.NORMAL, [plain[0], plain[1]])
	_check("forecast_damage_includes_matchup", strong["dmg_max"] == 13)
	var f := _member("fighter")
	_check("offered_disciplines shows every discipline at first", Classes.offered_disciplines(f).size() == P.DISCIPLINES.size())
	f.rank_bonus[&"rogue"] = 1
	_check("offered_disciplines_hides_capped_ones", not Classes.offered_disciplines(f).has(&"rogue") and Classes.offered_disciplines(f).has(&"warrior"))
	var u := PartyUnit.build(_member("ranger"), Vector2i.ZERO)
	_check("a party unit is named by its class", u.unit_name == "Scout")

## Weapons sit close together, so matchups and conditions decide the choice. Expected damage at +3 in the weapon's stat, against AC 10.
func _expected_at_3(a: Ability) -> float:
	var parts := a.damage_dice.split("d")
	var average: float = parts[0].to_int() * (parts[1].to_int() + 1) / 2.0 + a.damage_bonus + floori(3 * Tuning.grade_multiplier(a.scaling_grade))
	return average * a.accuracy / 100.0

func _test_weapon_band() -> void:
	var E := {}
	for f: String in ["longsword", "shortsword", "greataxe", "spear", "mace", "dagger", "shortbow", "crossbow"]:
		E[f] = _expected_at_3(_item(f).ability)
		print("note  %s expects %.1f" % [f, E[f]])
		_check("weapon_band: %s within 5.5 to 7.0" % f, E[f] >= 5.5 and E[f] <= 7.0)
	_check("two-handed Greataxe tops the band", E["greataxe"] >= E["longsword"])
	_check("ranged sits below the best melee", E["shortbow"] < E["longsword"] and E["crossbow"] < E["longsword"])
	for f: String in ["quarterstaff", "ember_staff", "storm_staff", "thorn_staff", "stone_staff"]:
		_check("staffs_cast_alike: %s is grade C" % f, _item(f).ability.scaling_grade == Ability.Grade.C)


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
