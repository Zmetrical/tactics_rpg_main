extends Node
## Loads a copy of the owner's run save, saves it as version 2, loads that, and prints what came back. Never run it on the real
## folder: it refuses unless user:// is inside an appdata_copy folder. Windows finds user:// through APPDATA:
##   APPDATA=<...>/appdata_copy godot --headless --path . res://scripts/tests/save_migration_real.tscn
## The copy ends as version 2, without its rivals (the board graph that restores them isn't built here), so copy it again to rerun.
## Expect FAILS 0.
const BoardActor = preload("res://scripts/board/board_actor.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")

const COPY_FOLDER := "appdata_copy"
const POTION := "res://data/items/health_potion.tres"
const BACKUP_DAT := "user://save_v1_backup/run_save.dat"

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
