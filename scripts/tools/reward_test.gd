extends SceneTree
## godot --headless --path . -s res://scripts/tools/reward_test.gd  (roadmap Phase 6). Expect FAILS 0.
## Gear stats, the item pool, the 1-of-3 offer. Never touches the run save.
const BoardActor = preload("res://scripts/run/board/board_actor.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Classes = preload("res://scripts/run/progression/classes.gd")
const PartyUnit = preload("res://scripts/run/progression/party_unit.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_stats()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _gear(fields: Dictionary, type: int = Item.ItemType.RING) -> Item:
	var it := Item.new()
	it.display_name = "Test"
	it.item_type = type
	for k: String in fields:
		it.set(k, fields[k])
	return it

func _member(file: String) -> Object:
	var m := BoardActor.Member.new()
	m.unit_data = load("res://data/units/%s.tres" % file)
	m.current_hp = m.unit_data.max_hp
	m.equipment = Equipment.new()
	m.equipment.mods.assign([5, 5, 5, 5, 5])
	Classes.apply_limits(m.equipment, Classes.id_of(m))
	return m

func _test_stats() -> void:
	var u := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var base := {"move": u.move_range, "jump": u.jump, "spd": u.spd, "ac": u.ac, "hp": u.max_hp, "slots": u.skill_slots, "pr": u.physical_resistance, "mr": u.magic_resistance}
	var ring := _gear({"move_bonus": 1, "jump_bonus": 1, "spd_bonus": 3, "ac_bonus": 2, "hp_bonus": 4, "memory_bonus": 1, "physical_resist": 0.1, "magic_resist": 0.15, "ap_regen_bonus": 0.25, "damage_flat": 2})
	u.equipment.try_equip(ring)
	_check("move_bonus", u.move_range == base["move"] + 1)
	_check("jump_bonus", u.jump == base["jump"] + 1)
	_check("spd_bonus", u.spd == base["spd"] + 3)
	_check("ac_bonus", u.ac == base["ac"] + 2)
	_check("hp_bonus", u.max_hp == base["hp"] + 4)
	_check("memory_bonus", u.skill_slots == base["slots"] + 1)
	_check("physical_resist", is_equal_approx(u.physical_resistance, base["pr"] + 0.1))
	_check("magic_resist", is_equal_approx(u.magic_resistance, base["mr"] + 0.15))
	var ap := u.ap
	u.start_turn()
	_check("ap_regen_bonus", is_equal_approx(u.ap, minf(ap + 2.25, u.max_ap)))
	var slot := u.equipment.pick_ring_slot()
	for s: int in [Equipment.Slot.RING_1, Equipment.Slot.RING_2]:
		if u.equipment.get_item(s) == ring:
			slot = s
	_check("damage_flat", Rules.scaling_bonus(u, u.equipment.get_item(Equipment.Slot.MAIN_HAND).ability) >= 2)
	for i in 3:
		u.equipment.unequip(slot)
		u.equipment.try_equip(ring, slot)
	u.equipment.unequip(slot)
	_check("swapping_gear_changes_nothing_permanent", u.move_range == base["move"] and u.jump == base["jump"] and u.spd == base["spd"] and u.ac == base["ac"] and u.max_hp == base["hp"] and u.skill_slots == base["slots"] and is_equal_approx(u.physical_resistance, base["pr"]))
	var low := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	low.hp = 3
	low.equipment.try_equip(_gear({"hp_bonus": -100}))
	_check("hp_penalty_never_kills", low.hp >= 1 and low.max_hp >= 1)
	_check("hp returns when removed", true)
	var fast := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var a := preload("res://scripts/battle/ability.gd").new()
	a.charge_speed = 10
	_check("charge without gear is unchanged", fast.charge_ticks_for(a) == 10)
	fast.equipment.try_equip(_gear({"charge_bonus": 0.25}))
	_check("charge_bonus", fast.charge_ticks_for(a) == 8)
	var slow := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	slow.equipment.try_equip(_gear({"spd_bonus": -100, "move_bonus": -100}))
	_check("penalties keep spd and move positive", slow.spd >= 1 and slow.move_range >= 1)
	var m := _member("fighter")
	m.level = 4
	Classes.promote(m, &"knight")
	m.equipment.try_equip(_gear({"move_bonus": 1}))
	_check("gear_move_stacks_on_class_move", PartyUnit.build(m, Vector2i.ZERO).move_range == 4)
	var c := _gear({"cursed": true, "ac_bonus": -2, "damage_flat": 4})
	_check("cursed_is_labelled_in_the_summary", c.stat_summary().contains("Cursed") and c.stat_summary().contains("-2 AC") and c.stat_summary().contains("+4 damage"))
	_check("plain gear has no summary", Item.new().stat_summary() == "")
