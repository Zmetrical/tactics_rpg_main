extends SceneTree
## godot --headless --path . -s res://scripts/tools/build_choice_test.gd  (docs/polish_roadmap.md M0). Expect FAILS 0
## A member's picked skills and memory slots last through rebuilt Units. Never touches the run save.
const Classes = preload("res://scripts/run/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const PartyUnit = preload("res://scripts/run/progression/party_unit.gd")
const Progression = preload("res://scripts/run/progression/progression.gd")
const RunStateScript = preload("res://scripts/run/run_state.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")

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
	m.skill_picks = 1
	m.equipment = Equipment.new()
	Classes.apply_limits(m.equipment, Classes.id_of(m))
	for item in m.unit_data.starting_equipment:
		m.equipment.try_equip(item)
	return m


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var m = _member("res://data/units/fighter.tres")
	var base := PartyUnit.build(m, Vector2i.ZERO).learned_skills().size()
	var offer: Array = PartyUnit.skill_offer(m, rng)
	_check("a new member is offered 1 to 3 skills (%d)" % offer.size(), offer.size() >= 1 and offer.size() <= 3)
	_check("a new member has learned nothing from the catalog by itself", PartyUnit.build(m, Vector2i.ZERO).learned_skills().filter(func(a) -> bool: return a in SkillCatalog.all()).is_empty())
	var weapons: Array = Classes.def_of(m)["weapons"]
	_check("every offer works with a weapon the class can hold", offer.all(func(s) -> bool: return s.required_weapons.is_empty() or s.required_weapons.any(func(w: int) -> bool: return weapons.has(w))))

	var skill = offer[0]
	PartyUnit.take_skill(m, skill)
	var u := PartyUnit.build(m, Vector2i.ZERO)
	_check("the picked skill is known", u.knows(skill) and u.learned_skills().size() == base + 1)
	_check("the pick is spent", m.skill_picks == 0)
	_check("a known skill is not offered again", not PartyUnit.skill_offer(m, rng, 99).has(skill))

	u.unmemorize(skill)
	PartyUnit.remember(m, u)
	var again := PartyUnit.build(m, Vector2i.ZERO)
	_check("taken out of memory stays out in a rebuilt Unit", again.knows(skill) and not again.is_memorized(skill))
	again.memorize(skill)
	PartyUnit.remember(m, again)
	_check("put back in memory stays in", PartyUnit.build(m, Vector2i.ZERO).is_memorized(skill))

	Progression.grant([m], 20)
	_check("a level owes a pick", m.level == 2 and m.skill_picks == 1)

	var old = _member("res://data/units/fighter.tres")
	old.known_skills = null
	_check("an older save's member keeps what its ranks allow", PartyUnit.build(old, Vector2i.ZERO).learned_skills().size() > base)

	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)
