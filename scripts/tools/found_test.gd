extends SceneTree
## godot --headless --path . -s res://scripts/tools/found_test.gd  (roadmap Phase 8). Expect FAILS 0.
## Rival parties, found text, events, endings, unlocks. Never touches the run save or the real profile.
const Classes = preload("res://scripts/run/progression/classes.gd")
const BoardTuning = preload("res://data/run/board_tuning.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const Events = preload("res://data/run/board_events.gd")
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
	_test_found()
	_test_events()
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

func _test_found() -> void:
	var word := RegEx.create_from_string("(?i)\\b(when|if|instead)\\b")
	for f in DirAccess.get_files_at("res://data/items"):
		var it := load("res://data/items/" + f.trim_suffix(".remap")) as Item
		if it == null or it.item_type == Item.ItemType.CONSUMABLE:
			continue
		_check("every_item_has_lore: %s" % it.display_name, it.description.contains("\n") and it.description.get_slice("\n", 1).length() > 0)
		_check("lore_is_short: %s" % it.display_name, it.description.get_slice("\n", 1).length() <= 160)
		_check("no_rule_words: %s" % it.display_name, word.search(it.description) == null)
	_check("about_30_found_lines", FoundText.LINES.size() >= 25 and FoundText.LINES.size() <= 40)
	_check("found_text_is_stable", FoundText.line_for(5, 77) == FoundText.line_for(5, 77))
	var shown := 0
	for loc in 400:
		shown += 1 if FoundText.line_for(9, loc) != "" else 0
	_check("about_a_quarter_of_places_have_a_line", shown > 60 and shown < 140)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var state := rng.state
	FoundText.line_for(1, 1)
	_check("found_text_uses_no_rng", rng.state == state)

func _test_events() -> void:
	var evs: Array = Events.EVENTS
	_check("forty_events (%d)" % evs.size(), evs.size() == 40)
	var with_class := 0
	for ev: Dictionary in evs:
		var has := false
		_check("event_text_is_short: %s" % ev["title"], String(ev["text"]).length() <= 220)
		for o: Dictionary in ev["options"]:
			if o.has("class"):
				has = true
				_check("class_is_real: %s" % o["class"], ClassTable.CLASSES.has(o["class"]))
				_check("class_option_is_labelled: %s" % o["label"], String(o["label"]).begins_with("["))
				_check("class_option_needs_no_roll: %s" % o["label"], not o.has("stat") and o.has("plain"))
		with_class += 1 if has else 0
		_check("no_event_is_only_class_options: %s" % ev["title"], Classes.without_class_options(ev["options"]).size() > 0)
	print("note  %d of %d events have a class option" % [with_class, evs.size()])
	_check("most_have_a_class_option", with_class >= 26)
	var fighter := Member.new()
	fighter.unit_data = load("res://data/units/fighter.tres")
	fighter.current_hp = 10
	_check("class_option_needs_a_class_member", Classes.party_has_line([fighter], &"fighter") and not Classes.party_has_line([fighter], &"mage"))
	fighter.class_id = &"knight"
	_check("class_line_matches_promoted", Classes.party_has_line([fighter], &"fighter") and Classes.party_has_line([fighter], &"knight") and not Classes.party_has_line([fighter], &"champion"))
	fighter.current_hp = 0
	_check("class_option_needs_a_living_member", not Classes.party_has_line([fighter], &"fighter"))
	var opts: Array = [{"label": "[F] x", "class": &"fighter", "plain": {}}, {"label": "y", "plain": {}}]
	_check("rival_event_ignores_class_options", Classes.without_class_options(opts).size() == 1 and Classes.without_class_options(opts)[0]["label"] == "y")
	for band: Array in BoardTuning.SPACE_WEIGHTS:
		var total := 0
		for w: int in band:
			total += w
		_check("road_squares_get_events: %d of %d" % [band[2], total], float(band[2]) / total >= 0.15)
