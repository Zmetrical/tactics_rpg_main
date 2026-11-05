extends Node
## Loads a copy of the owner's run save, saves it as version 2, loads that, and prints what came back. Never run it on the real
## folder: it refuses unless user:// is inside an appdata_copy folder. Windows finds user:// through APPDATA:
##   APPDATA=<...>/appdata_copy godot --headless --path . res://scripts/tests/save_migration_real.tscn
## The copy ends as version 2, without its rivals (the board graph that restores them isn't built here), so copy it again to rerun.
## Expect FAILS 0.
const BoardActor = preload("res://scripts/board/board_actor.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")
const SaveMigration = preload("res://scripts/explore/save_migration.gd")
const MigrationTest = preload("res://scripts/tests/save_migration_test.gd")

const COPY_FOLDER := "appdata_copy"
const POTION := "res://data/items/health_potion.tres"
const BACKUP_DAT := "user://save_v1_backup/run_save.dat"
const OLD_ITEMS := "user://_mig_test/old"

var fails := 0


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


func _ready() -> void:
	print("user folder: %s" % OS.get_user_data_dir())
	if not OS.get_user_data_dir().contains(COPY_FOLDER):
		print("FAIL user:// is not a copy, nothing was loaded")
		fails += 1
	else:
		_run()
	print("FAILS %d" % fails)
	get_tree().quit(1 if fails > 0 else 0)


func _version() -> int:
	return int(str_to_var(FileAccess.get_file_as_string(RunSave.PATH)).get("version", 0))


func _run() -> void:
	_check("the copy starts at version 1", _version() == 1)
	var original := FileAccess.get_sha256(RunSave.PATH)
	_check("version 1 loads", RunSave.load_run())
	_check("loading wrote nothing to the save", FileAccess.get_sha256(RunSave.PATH) == original)
	_check("the backup is the old save", FileAccess.get_sha256(BACKUP_DAT) == original)
	var gold: int = RunState.gold
	_print_party()
	_check_rivals(RunState.get_meta(&"pending_actors"))
	var worn := _party_worn()
	_check("version 1 loads a second time", RunSave.load_run())
	_check("the second load gives the same run", RunState.gold == gold and _party_worn() == worn)
	_check("the second load kept the backup", FileAccess.get_sha256(BACKUP_DAT) == original)
	_check_old_items()

	var stack: Resource = load(POTION)
	stack.count = 3
	RunState.bag.add(stack)
	_check("saves as version 2", RunSave.save() == OK and _version() == 2)
	stack.count = 1
	_check("version 2 loads", RunSave.load_run())
	_check("gold is not refunded twice", RunState.gold == gold)
	_print_party()
	_check("a stack keeps its count", RunState.bag.items().size() == 1 and RunState.bag.items()[0].count == 3)
	_check("the backup is still the old save", FileAccess.get_sha256(BACKUP_DAT) == original)


## Old-format item files through the real loader and migration.
func _check_old_items() -> void:
	MigrationTest.write_old_items(OLD_ITEMS)
	var helm: Resource = RunSave._load_item(OLD_ITEMS + "/helm.tres")
	var sword: Resource = RunSave._load_item(OLD_ITEMS + "/sword.tres")
	_check("_load_item reads old files", helm != null and sword != null)
	_check("an old helm refunds through _load_item", SaveMigration.refund(helm) == 40)
	_check("an old sword matches through _load_item", SaveMigration.match_weapon(sword).resource_path.ends_with("longsword.tres"))
	var d := {"gold": 0, "party": [{"unit": "res://data/units/fighter.tres", "equip": {0: OLD_ITEMS + "/helm.tres", 4: OLD_ITEMS + "/sword.tres"}}],
			"bag": [{"item": OLD_ITEMS + "/unique.tres", "pos": Vector2i.ZERO}], "board_extra": {}, "actors": []}
	var v2 := SaveMigration.migrate_v1(d, RunSave._load_item)
	_check("old files migrate", v2["gold"] == 40 + 120 and String(v2["party"][0]["equip"].get(Equipment.Slot.PRIMARY, "")).ends_with("longsword.tres"))
	for f: String in MigrationTest.OLD_FILES:
		DirAccess.remove_absolute(OLD_ITEMS.path_join(f))
	DirAccess.remove_absolute(OLD_ITEMS)
	DirAccess.remove_absolute(OLD_ITEMS.get_base_dir())


func _party_worn() -> Array:
	return RunState.party.map(func(m) -> String: return _worn(m))


func _print_party() -> void:
	print("gold %d, stash %d, keys %d" % [RunState.gold, RunState.bag.items().size(), RunState.bag.keys().size()])
	for m in RunState.party:
		print("%s (%s, hp %d): %s" % [m.member_name, m.class_id, m.current_hp, _worn(m)])
		_check("%s has a primary" % m.member_name, m.equipment.get_item(Equipment.Slot.PRIMARY) != null)


## Fills rival members as restore_actors does, without the board graph.
func _check_rivals(actors: Array) -> void:
	for ad: Dictionary in actors:
		for md: Dictionary in ad["party"]:
			var m := BoardActor.Member.new()
			_check("%s's member takes all its gear" % ad["name"], RunSave._fill_member(m, md).is_empty())
			print("%s, gold %d: %s" % [ad["name"], ad["gold"], _worn(m)])


func _worn(m) -> String:
	var worn := PackedStringArray()
	for slot: int in Equipment.ALL_SLOTS:
		var it = m.equipment.get_item(slot)
		if it != null:
			worn.append("%s: %s" % [Equipment.slot_label(slot), it.display_name])
	return ", ".join(worn)
