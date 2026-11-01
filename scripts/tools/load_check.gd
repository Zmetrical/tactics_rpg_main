extends SceneTree
func _init() -> void:
	for p in ["res://data/rivals/hunter.tres", "res://data/rivals/hoarder.tres", "res://data/rivals/pathfinder.tres"]:
		var r = load(p)
		print(p, " -> ", r, " ", r.display_name if r != null else "")
	quit()
