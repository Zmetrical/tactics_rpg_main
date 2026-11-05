extends Node
## Autoload "RunFlow". Scene switching for the run loop.

const ExploreTuning = preload("res://data/run/explore_tuning.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")

const SCENES := {
	"title": "res://scenes/run/title.tscn",
	"map": "res://scenes/run/run_map.tscn",
	"explore": "res://scenes/run/explore.tscn",
	# Exploration overview (read-only board map); run_map_view checks RunState meta "overview".
	"overview": "res://scenes/run/run_map.tscn",
	"battle": "res://scenes/battle.tscn",
	"reward": "res://scenes/run/reward.tscn",
	"campfire": "res://scenes/run/campfire.tscn",
	"shop": "res://scenes/run/shop.tscn",
	"victory": "res://scenes/run/victory.tscn",
	"defeat": "res://scenes/run/defeat.tscn",
}

func go(state_name: String) -> void:
	# Exploration mode replaces the dice board (docs/exploration/exploration_mode.md): every way back to "the map" lands in the exploration scene.
	if state_name == "map" and ExploreTuning.EXPLORE_MODE:
		state_name = "explore"
	if state_name == "victory" or state_name == "defeat":
		RunSave.delete()   # the run is over: no Continue
	if not SCENES.has(state_name):
		push_error("RunFlow.go: unknown state '%s'" % state_name)
		return
	if state_name == "victory" or state_name == "defeat":
		Sound.set_music(&"")
		Sound.set_ambience(&"")
	elif state_name != "battle":   # a battle starts its own music
		Sound.set_music(&"explore")
	get_tree().change_scene_to_file(SCENES[state_name])
