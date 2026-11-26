extends SceneTree
## Measures the road fight multiplier for road encounters (docs/decisions/exploration/2026-11-17-road-encounters.md): the sum of
## first-visit fight chances over every road square (before) and over the squares that keep their scene (after). Road fights
## pay before / after so a run's EXP and gold totals hold. Prints only; not a pass / fail test. Reads cached worlds, never writes.
## godot --headless --path . -s res://scripts/tests/road_fold_pay.gd
const World = preload("res://scripts/explore/explore_world.gd")
const RoadFold = preload("res://scripts/explore/road_fold.gd")
const EncounterRoll = preload("res://scripts/explore/encounter_roll.gd")


class StubBoard extends RefCounted:
	var round := 0
	func is_consumed(_id: int) -> bool:
		return false
	func abyss() -> float:
		return 0.0


class StubExplore extends RefCounted:
	var safe_until := {}


func _init() -> void:
	var board := StubBoard.new()
	var explore := StubExplore.new()
	var ratios: Array[float] = []
	for sd in [1, 2, 3]:
		var w = World.load_cache(sd)
		if w == null:
			print("seed %d: no cached world" % sd)
			continue
		var fold := RoadFold.folded(w)
		var before := 0.0
		var after := 0.0
		for id in w.ids():
			var p := EncounterRoll.chance(w.location(id), board, explore, 0, 0)
			before += p
			if not fold.has(id):
				after += p
		ratios.append(before / after)
		print("seed %d: road fight chance before %.1f, after %.1f, ratio %.3f" % [sd, before, after, before / after])
	var mean := 0.0
	for r in ratios:
		mean += r
	mean /= maxf(ratios.size(), 1.0)
	print("multiplier: mean %.3f, rounded to 0.25: %.2f" % [mean, roundf(mean * 4.0) / 4.0])
	quit()
