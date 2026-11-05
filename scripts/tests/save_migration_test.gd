extends SceneTree
## godot --headless --path . -s res://scripts/tests/save_migration_test.gd  Expect FAILS 0.
## A version 1 save turned into version 2 (docs/inventory/itemization.md "Old saves"), on a fixture dictionary.
## Never touches the run save: the only files are in user://_mig_test, which it removes.
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const SaveMigration = preload("res://scripts/explore/save_migration.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

const LONGSWORD := "res://data/items/longsword.tres"
const DAGGER := "res://data/items/dagger.tres"
const SHORTSWORD := "res://data/items/shortsword.tres"
const RAPIER := "res://data/items/rapier.tres"
const SPEAR := "res://data/items/spear.tres"
const MACE := "res://data/items/mace.tres"
const HATCHET := "res://data/items/hatchet.tres"
const HELM := "res://data/items/iron_helm.tres"       # price 18
const CUIRASS := "res://data/items/iron_cuirass.tres" # price 25
const POTION := "res://data/items/health_potion.tres" # price 10
const GONE := "res://data/items/removed_long_ago.tres"

const TMP := "user://_mig_test"

# Gold the fixture's party earns: helm 18, Kingsbane 120 (30 x 4), rare ring 33 (22 x 1.5), cuirass 25, missing legs 18 by slot,
# potion 10, crystal ring 33, no gold for the key.
const EXPECTED_REFUND := 18 + 120 + 33 + 25 + 18 + 10 + 33

var fails := 0
var _user_items := {}


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


func _init() -> void:
	_user_items = {
		"user://f/swift_dagger.tres": _rolled("Swift Dagger of Haste", Weapons.Type.DAGGER),
		"user://f/kingsbane.tres": _old(0, 3, "Kingsbane", Weapons.Type.AXE),
		"user://f/rare_ring.tres": _old(5, 1, "Fine Ring"),
		"user://f/iron_key.tres": _old(8, 0, "Iron Key"),
		"user://f/swift_mace.tres": _rolled("Heavy Mace", Weapons.Type.MACE),
	}
	_test_values()
	_test_party()
	_test_bag_and_pouch()
	_test_containers()
	_test_rivals()
	_test_full_stash()
	_test_real_save_shape()
	_test_stack_copy()
	_test_backup()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)


# --- helpers -------------------------------------------------------------------------------------------------------------

## A rolled weapon as an old save's user:// file comes back: no path, raw old fields.
func _rolled(name: String, weapon_type: int) -> Item:
	var it := Item.new()
	it.display_name = name
	it.weapon_type = weapon_type
	it.set_meta("rarity", 1)
	return it


## A loaded old rolled item: item_type is the raw old int (1 head ... 8 key), no price.
func _old(raw_type: int, rarity: int, name := "Old", weapon_type := 0) -> Item:
	var it := Item.new()
	it.display_name = name
	it.set("item_type", raw_type)
	it.weapon_type = weapon_type
	it.set_meta("rarity", rarity)
	return it


func _fake_loader(path: String) -> Item:
	if path.begins_with("res://"):
		return load(path) if ResourceLoader.exists(path) else null
	return _user_items.get(path)


func _member(equip: Dictionary) -> Dictionary:
	return {"unit": "res://data/units/fighter.tres", "hp": 10, "level": 1, "equip": equip}


func fixture_v1() -> Dictionary:
	return {
		"version": 1, "seed": 7, "gold": 100,
		"party": [
			_member({0: HELM, 4: LONGSWORD, 5: "user://f/swift_dagger.tres"}),
			_member({4: "user://f/kingsbane.tres", 6: "user://f/rare_ring.tres", 1: CUIRASS, 2: GONE}),
			_member({4: SHORTSWORD, 9: RAPIER, 10: SPEAR, 11: MACE, 12: HATCHET}),
		],
		"bag": [
			{"item": "user://f/iron_key.tres", "pos": Vector2i(0, 0)},
			{"item": "user://f/swift_mace.tres", "pos": Vector2i(1, 0)},
			{"item": POTION, "pos": Vector2i(2, 0)},
		],
		"board_extra": {
			"caches": {5: {"name": "Stash", "gold": 7, "items": [SPEAR, HELM]}},
			"crystals": {0: [{"name": "Aldric", "cell": Vector2i(3, 3), "items": [LONGSWORD, "user://f/rare_ring.tres", "user://f/iron_key.tres"]}]},
		},
		"actors": [
			{"id": 1, "kind": &"rival", "gold": 50, "items": ["user://f/rare_ring.tres", DAGGER], "party": [_member({0: HELM, 4: LONGSWORD})]},
			{"id": 2, "kind": &"monster", "gold": 0, "items": [], "party": []},
		],
	}


func _slot(v2: Dictionary, member: int, slot: int) -> String:
	return String(v2["party"][member]["equip"].get(slot, ""))


func _migrated() -> Dictionary:
	return SaveMigration.migrate_v1(fixture_v1(), _fake_loader)


# --- tests ---------------------------------------------------------------------------------------------------------------

func _test_values() -> void:
	_check("rolled weapon matches its base", SaveMigration.match_weapon(_rolled("Swift Longsword of Haste", Weapons.Type.SWORD)).resource_path.ends_with("longsword.tres"))
	_check("the longest name wins", SaveMigration.match_weapon(_rolled("Keen Hand Crossbow", Weapons.Type.CROSSBOW)).resource_path.ends_with("hand_crossbow.tres"))
	_check("a name with the wrong family does not match", SaveMigration.match_weapon(_rolled("Swift Longsword", Weapons.Type.AXE)) == null)
	_check("a unique with no base refunds", SaveMigration.match_weapon(_rolled("Kingsbane", Weapons.Type.AXE)) == null)
	_check("a plain weapon matches itself", SaveMigration.match_weapon(load(LONGSWORD)).resource_path == LONGSWORD)
	_check("armor matches nothing", SaveMigration.match_weapon(load(HELM)) == null)
	_check("rare helm refund", SaveMigration.refund(_old(1, 2)) == 40)  # 18 x 2.2 rounded
	_check("a converted item refunds its own old price", SaveMigration.refund(load(CUIRASS)) == 25)
	_check("a key refunds nothing", SaveMigration.refund(_old(8, 0)) == 0)
	var stack: Item = _old(7, 0)
	stack.count = 3
	_check("a stack refunds each one", SaveMigration.refund(stack) == 30)


func _test_party() -> void:
	var v2 := _migrated()
	_check("version", v2["version"] == 2)
	_check("plain weapon stays primary", _slot(v2, 0, Equipment.Slot.PRIMARY) == LONGSWORD)
	_check("rolled off hand becomes the base in secondary", _slot(v2, 0, Equipment.Slot.SECONDARY) == DAGGER)
	_check("helm is gone from the member", v2["party"][0]["equip"].size() == 2)
	_check("unique in the main hand refunds, leaving nothing", v2["party"][1]["equip"].is_empty())
	_check("third member keeps primary", _slot(v2, 2, Equipment.Slot.PRIMARY) == SHORTSWORD)
	_check("other weapons fill the backpack", _slot(v2, 2, Equipment.Slot.BACK_1) == RAPIER and _slot(v2, 2, Equipment.Slot.BACK_2) == SPEAR and _slot(v2, 2, Equipment.Slot.BACK_3) == MACE)
	_check("then the stash", v2["bag"].has(HATCHET))
	_check("gold rises by every refund", v2["gold"] == fixture_v1()["gold"] + EXPECTED_REFUND)
	_check("the input is not changed", fixture_v1() == _migrate_and_return_input())


func _migrate_and_return_input() -> Dictionary:
	var input := fixture_v1()
	SaveMigration.migrate_v1(input, _fake_loader)
	return input


func _test_bag_and_pouch() -> void:
	var v2 := _migrated()
	_check("keys move to pouch", v2["keys"] == ["user://f/iron_key.tres"])
	_check("bag weapon becomes its base, entries are plain paths", v2["bag"].has(MACE))
	_check("bag potion refunds", not v2["bag"].has(POTION))
	_check("stash holds only the matched weapons", v2["bag"].size() == 2)


func _test_containers() -> void:
	var v2 := _migrated()
	var crystal: Dictionary = v2["board_extra"]["crystals"][0][0]
	_check("crystal keeps matched weapon and its key", crystal["items"] == [LONGSWORD, "user://f/iron_key.tres"])
	_check("crystal keeps its name and cell", crystal["name"] == "Aldric" and crystal["cell"] == Vector2i(3, 3))
	var cache: Dictionary = v2["board_extra"]["caches"][5]
	_check("cache keeps matched weapon", cache["items"] == [SPEAR])
	_check("cache refund is cache gold", cache["gold"] == 7 + 18)


func _test_rivals() -> void:
	var v2 := _migrated()
	var rival: Dictionary = v2["actors"][0]
	_check("rival member is migrated", String(rival["party"][0]["equip"].get(Equipment.Slot.PRIMARY, "")) == LONGSWORD)
	_check("rival armor is gone", rival["party"][0]["equip"].size() == 1)
	_check("rival refunds are the rival's gold", rival["gold"] == 50 + 18 + 33)
	_check("rival loot keeps matched weapons only", rival["items"] == [DAGGER])
	_check("a monster is left alone", v2["actors"][1] == fixture_v1()["actors"][1])


func _test_full_stash() -> void:
	var d := fixture_v1()
	d["party"] = [_member({4: LONGSWORD})]
	d["board_extra"] = {"caches": {}, "crystals": {}}
	d["actors"] = []
	d["bag"] = []
	for i in 14:
		d["bag"].append({"item": SPEAR, "pos": Vector2i(i, 0)})
	var v2 := SaveMigration.migrate_v1(d, _fake_loader)
	_check("the stash never passes 12", v2["bag"].size() == 12)
	_check("weapons past a full stash refund", v2["gold"] == 100 + 2 * SaveMigration.refund(load(SPEAR)))


## The shape of the owner's real file: board and explore pass through, no caches, no bag.
func _test_real_save_shape() -> void:
	var d := fixture_v1()
	d["party"] = [_member({0: HELM, 1: CUIRASS, 4: LONGSWORD})]
	d["bag"] = []
	d["board"] = {"round": 4, "space": 88}
	d["board_extra"] = {"caches": {}, "crystals": {}, "next_actor_id": 7}
	d["explore"] = {"location": 88}
	d["actors"] = []
	var v2 := SaveMigration.migrate_v1(d, _fake_loader)
	_check("board passes through", v2["board"] == d["board"] and v2["explore"] == d["explore"])
	_check("other extras pass through", v2["board_extra"]["next_actor_id"] == 7)
	_check("empty pouch and stash", v2["keys"].is_empty() and v2["bag"].is_empty())
	_check("worn armor pays its old price", v2["gold"] == 100 + 18 + 25)


func _test_stack_copy() -> void:
	var one: Item = load(POTION)
	_check("a single res:// item saves by path", one.saves_by_path())
	var stack: Item = one.duplicate()
	stack.resource_path = POTION + "_not_a_file"
	stack.count = 3
	_check("a stack does not save by path", not stack.saves_by_path())
	var fresh := Item.new()
	_check("an in-memory item does not save by path", not fresh.saves_by_path())
	DirAccess.make_dir_recursive_absolute(TMP)
	var path := TMP + "/stack.tres"
	var copy: Item = one.duplicate()
	copy.count = 3
	_check("stack file saved", ResourceSaver.save(copy, path) == OK)
	var back: Item = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	_check("the copy keeps its count", back != null and back.count == 3)
	_remove_tmp()


func _test_backup() -> void:
	_check("backup never overwrites", _backup_twice_keeps_first())
	_remove_tmp()
	_check("the test folder is gone", not DirAccess.dir_exists_absolute(TMP))


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _backup_twice_keeps_first() -> bool:
	var from := TMP + "/from"
	var to := TMP + "/to"
	DirAccess.make_dir_recursive_absolute(from + "/items")
	_write(from + "/items/a.txt", "first")
	if SaveMigration.backup_once(from, to) != OK:
		return false
	var nested_ok := FileAccess.get_file_as_string(to + "/items/a.txt") == "first"
	_write(from + "/items/a.txt", "second")
	_write(from + "/b.txt", "new")
	if SaveMigration.backup_once(from, to) != OK:
		return false
	return nested_ok and FileAccess.get_file_as_string(to + "/items/a.txt") == "first" and not FileAccess.file_exists(to + "/b.txt")


func _remove_tmp() -> void:
	_remove_dir(TMP)


func _remove_dir(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for sub in DirAccess.get_directories_at(dir):
		_remove_dir(dir.path_join(sub))
	DirAccess.remove_absolute(dir)
