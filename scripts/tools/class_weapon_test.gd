extends SceneTree
## godot --headless --path . -s res://scripts/tools/class_weapon_test.gd  (roadmap Phase 3). Expect FAILS 0.
## Weapons, matchups, Advantage, skills, classes. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_weapon_data()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _unit(file: String, side: int = Unit.Side.PLAYER) -> Unit:
	return Unit.new(load("res://data/units/%s.tres" % file), side, Vector2i.ZERO)

func _item(file: String) -> Item:
	return load("res://data/items/%s.tres" % file)

func _test_weapon_data() -> void:
	for f in DirAccess.get_files_at("res://data/items"):
		var it := load("res://data/items/" + f.trim_suffix(".remap")) as Item
		if it != null and it.is_weapon() and it.handedness != Item.Handedness.OFF_HAND_ONLY:
			_check("weapon_families_are_set: %s" % f, it.weapon_type != Weapons.Type.NONE)
	var want := {"spear": Weapons.Type.SPEAR, "mace": Weapons.Type.MACE, "dagger": Weapons.Type.DAGGER, "crossbow": Weapons.Type.CROSSBOW,
			"ember_staff": Weapons.Type.STAFF, "storm_staff": Weapons.Type.STAFF, "thorn_staff": Weapons.Type.STAFF, "stone_staff": Weapons.Type.STAFF,
			"longsword": Weapons.Type.SWORD, "greataxe": Weapons.Type.AXE, "shortbow": Weapons.Type.BOW, "quarterstaff": Weapons.Type.STAFF}
	for f: String in want:
		_check("new_items_load: %s" % f, _item(f) != null and _item(f).weapon_type == want[f] and _item(f).ability != null)
	_check("spear has reach 2", _item("spear").ability.reach and _item("spear").ability.range_tiles == 2)
	_check("quarterstaff is Torrent", _item("quarterstaff").school == &"torrent")
	_check("ember staff is Cinder", _item("ember_staff").school == &"cinder")
	_check("steel plate is Plate", _item("steel_plate").armor_type == Weapons.Armor.PLATE)
	_check("iron cuirass is Mail", _item("iron_cuirass").armor_type == Weapons.Armor.MAIL)
	var armor := {"fighter": Weapons.Armor.MAIL, "ranger": Weapons.Armor.UNARMORED, "mage": Weapons.Armor.UNARMORED,
			"goblin": Weapons.Armor.UNARMORED, "goblin_archer": Weapons.Armor.UNARMORED, "orc": Weapons.Armor.MAIL, "orc_warlord": Weapons.Armor.PLATE}
	for f: String in armor:
		_check("enemy_armor_matches_record: %s" % f, _unit(f).armor_type == armor[f])
	var u := _unit("fighter")
	var sword := u.equipment.get_item(Equipment.Slot.MAIN_HAND)
	_check("weapon_for_finds_the_granting_item", u.weapon_for(sword.ability) == sword)
	_check("weapon_for a skill falls back to main hand", u.weapon_for(Ability.new()) == sword)
	u.equipment.unequip(Equipment.Slot.MAIN_HAND)
	_check("weapon_for with nothing wielded is null", u.weapon_for(Ability.new()) == null)
