extends SceneTree
## godot --headless -s res://scripts/tests/parse_check.gd: loads every board / rival / progression script so parse errors show at once.
func _init() -> void:
	for dir in ["res://scripts/board", "res://scripts/rival", "res://scripts/rival/goap", "res://scripts/progression"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd"):
				var s = load(dir + "/" + f)
				print("%s %s" % ["ok  " if s != null and s.can_instantiate() else "FAIL", f])
	quit()
