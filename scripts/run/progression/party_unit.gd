extends RefCounted
## Builds the battle Unit for a party member: level-up growth, worn gear and current HP. Static, pure, no RunState, so headless tools can use it.
## Shared by battle_view and explore_view (through BattleView.run_unit).
const Classes = preload("res://scripts/run/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Unit = preload("res://scripts/battle/unit.gd")

static func build(member, cell: Vector2i) -> Unit:
	var u := Unit.new(member.unit_data, Unit.Side.PLAYER, cell)
	# Level-up growth (rival spec v2 8.3): HP, stat mods and discipline ranks on top of the shared UnitData.
	if "hp_bonus" in member:
		u.max_hp += int(member.hp_bonus)
		u._uncapped_hp = u.max_hp
		var stats: Array[StringName] = [&"str", &"dex", &"con", &"int", &"wis"]
		for k in stats.size():
			u.mods[k] += int(member.stat_bonus.get(stats[k], 0))
		for d in member.rank_bonus:
			u.discipline_ranks[d] = int(u.discipline_ranks.get(d, 0)) + int(member.rank_bonus[d])
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	Classes.apply_to_unit(u, Classes.id_of(member))
	for slot in Equipment.ALL_SLOTS:
		var worn: Item = member.equipment.get_item(slot)
		if worn != null:
			u.equipment.try_equip(worn, slot)
	u.refill_defense()   # gear went back on above: a fight starts with its armor and barrier up
	u.hp = clampi(member.current_hp, 1, u.max_hp)
	var who := String(member.member_name)
	if who != "":
		u.unit_name = who
	# Rivals and members from older saves have no picks: they know what their ranks allow. A personal skill always comes with its owner.
	var picked = member.known_skills if "known_skills" in member else null
	for skill in SkillCatalog.all():
		if skill.personal_to != "" and skill.personal_to != who:
			continue
		if picked != null and skill.personal_to == "" and not picked.has(skill.skill_id):
			continue
		u.learn(skill)  # silently skipped when requirements say no; past the memory slots it stays learned, not memorized
	if "memory" in member and member.memory != null:
		for a in u.memorized_skills():
			u.unmemorize(a)
		for a in u.learned_skills():
			if member.memory.has(a.display_name):
				u.memorize(a)
	return u

## What the player set on a Unit goes back on the member, because Units are rebuilt at every location, fight and level-up.
static func remember(member, u: Unit) -> void:
	if "memory" in member:
		var names: Array = []
		for a in u.memorized_skills():
			names.append(a.display_name)
		member.memory = names

## Up to `count` skills this member could pick now: ranks met, usable with a weapon its class can hold, not already known.
static func skill_offer(member, rng: RandomNumberGenerator, count := 3) -> Array:
	var u := build(member, Vector2i.ZERO)
	var weapons: Array = Classes.def_of(member)["weapons"]
	var pool: Array = []
	for skill in SkillCatalog.all():
		if skill.personal_to != "" or u.knows(skill) or not u.can_learn(skill):
			continue
		if not skill.required_weapons.is_empty() and not skill.required_weapons.any(func(w: int) -> bool: return weapons.has(w)):
			continue
		pool.append(skill)
	var out: Array = []
	while not pool.is_empty() and out.size() < count:
		out.append(pool.pop_at(rng.randi() % pool.size()))
	return out

## The member takes this skill, into memory when a slot is free.
static func take_skill(member, skill) -> void:
	var u := build(member, Vector2i.ZERO)
	u.learn(skill)
	member.known_skills.append(skill.skill_id)
	member.skill_picks = maxi(int(member.skill_picks) - 1, 0)
	if member.memory != null:
		remember(member, u)
