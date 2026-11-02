extends SceneTree
## godot --headless --path . -s res://scripts/tools/found_test.gd  (roadmap Phase 8). Expect FAILS 0.
## Rival parties, found text, events, endings, unlocks. Never touches the run save or the real profile.
const Classes = preload("res://scripts/run/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const FoundText = preload("res://data/run/found_text.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Member = preload("res://scripts/run/board/board_actor.gd").Member

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_rivals()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _test_rivals() -> void:
	for rival: String in ["hunter", "hoarder", "pathfinder"]:
		for path: String in load("res://data/rivals/%s.tres" % rival).party:
			var m := Member.new()
			m.unit_data = load(path)
			m.equipment = Equipment.new()
			m.equipment.mods.assign([m.unit_data.str_mod, m.unit_data.dex_mod, m.unit_data.con_mod, m.unit_data.int_mod, m.unit_data.wis_mod])
			Classes.apply_limits(m.equipment, Classes.id_of(m))
			for it in m.unit_data.starting_equipment:
				m.equipment.try_equip(it)
			_check("every_rival_member_keeps_its_weapon: %s %s" % [rival, path.get_file()], m.equipment.get_item(Equipment.Slot.MAIN_HAND) != null)
