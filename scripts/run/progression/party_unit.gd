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
	for skill in SkillCatalog.all():
		if skill.personal_to != "" and skill.personal_to != who:
			continue
		u.learn(skill)  # silently skipped when requirements say no; past the memory slots it stays learned, not memorized
	return u
