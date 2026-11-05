extends SceneTree
## godot --headless --path . -s res://scripts/tests/m3_test.gd  (docs/direction/polish_roadmap.md M3). Expect FAILS 0
## Random growth, rolled affixes and uniques, the bench's EXP. Never touches the run save.
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Loot = preload("res://scripts/run/loot.gd")
const P = preload("res://data/run/progression_tuning.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const RunStateScript = preload("res://scripts/run/run_state.gd")

var fails := 0


func _check(label: String, ok: bool) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _member(path: String):
	var m = RunStateScript.PartyMember.new()
	m.unit_data = load(path)
	m.current_hp = m.unit_data.max_hp
	m.known_skills = []
	m.equipment = Equipment.new()
	return m


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for id: StringName in ClassTable.CLASSES:
		_check("class %s has growth odds" % id, P.GROWTH.has(id))

	# Two Fighters from the same start should not end up alike.
	var a = _member("res://data/units/fighter.tres")
	var b = _member("res://data/units/fighter.tres")
	Progression.grant([a], 350, rng)
	Progression.grant([b], 350, rng)
	_check("reached the level cap", a.level == P.LEVEL_EXP.size())
	var gains := 0
	for st: StringName in a.stat_bonus:
		gains += int(a.stat_bonus[st])
	_check("every level gave at least one stat (%d in %d levels)" % [gains, a.level - 1], gains >= a.level - 1)
	_check("no chosen stat points on the random rule", a.stat_points == 0)
	_check("a level owes a skill pick", a.skill_picks == a.level - 1)
	_check("the card has a note to show", a.growth_note.contains("Level 2"))
	_check("two Fighters differ: %s vs %s" % [str(a.stat_bonus), str(b.stat_bonus)], str(a.stat_bonus) != str(b.stat_bonus) or a.hp_bonus != b.hp_bonus)

	var rival = _member("res://data/units/fighter.tres")
	Progression.grant([rival], 90)
	_check("without an rng the fixed rule still holds", rival.hp_bonus == (rival.level - 1) * P.LEVEL_HP)

	var field = _member("res://data/units/fighter.tres")
	var bench = _member("res://data/units/fighter.tres")
	bench.benched = true
	Progression.grant([field, bench], 10, rng)
	_check("the bench earns half", field.exp == 10 and bench.exp == 5)

	# Rolls: names, numbers, uniques.
	var by_rarity := {0: 0, 1: 0, 2: 0, 3: 0}
	var plain_common := true
	var rolled_rare := true
	var unique_names := {}
	var same_base_differ := {}
	for i in 4000:
		var it = Loot.roll_item(rng, 11, 6)
		var r := int(it.get_meta("rarity"))
		by_rarity[r] += 1
		if r == 0 and it.display_name.begins_with("Common"):
			plain_common = false
		if r == 2 and it.stat_summary() == "":
			rolled_rare = false
		if r == 3:
			unique_names[it.display_name] = true
		if r == 2:
			same_base_differ[it.display_name] = true
	print("rarities %s, %d different rare names, uniques %s" % [str(by_rarity), same_base_differ.size(), str(unique_names.keys())])
	_check("no item is called Common", plain_common)
	_check("every rare shows rolled numbers", rolled_rare)
	_check("rares have many different rolls", same_base_differ.size() > 50)
	_check("every unique can drop", unique_names.size() == Loot.UNIQUES.size())
	for path: String in Loot.UNIQUES:
		_check("unique base exists: %s" % path, ResourceLoader.exists(path))

	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
