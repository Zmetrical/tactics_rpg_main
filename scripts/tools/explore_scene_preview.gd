extends Node
## E1 preview (docs/exploration_mode.md 18): opens one exploration scene as a standalone battle (battle.tscn with force_map_path),
## so its tiles, props, landmark and markers can be looked at and fought in. Run scenes/run/explore_scene_preview.tscn (F6), pick the
## scene in the inspector, or `EXPLORE_SCENE=res://scenes/explore/path/deep_forest/straight_none_1.tscn godot res://scenes/run/explore_scene_preview.tscn`.
## Exits / entries / slots are not drawn yet (the exploration view does that in E3). Writes nothing.
const Regions = preload("res://data/run/explore_regions.gd")

@export_file("*.tscn") var scene_path := "res://scenes/explore/path/deep_forest/straight_none_1.tscn"


func _ready() -> void:
	var path := OS.get_environment("EXPLORE_SCENE")
	if path.is_empty():
		path = scene_path
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("explore preview: cannot load %s" % path)
		return
	var probe := packed.instantiate()
	var region := StringName(String(probe.get_meta("region", "plains")).to_upper())
	probe.free()
	var battle := (load("res://scenes/battle.tscn") as PackedScene).instantiate()
	battle.force_map_path = path
	battle.biome_path = "res://data/biomes/%s.tres" % Regions.BATTLE_BIOME.get(region, &"plains")
	add_child(battle)
	print("explore preview: %s (%s)" % [path, region])
