extends RefCounted
## Mutable exploration run data (docs/exploration/exploration_mode.md 15.1), owned by RunState.explore. The exploration scene is rebuilt on
## every location change and after every RunFlow screen, so everything it must resume from lives here. World time is
## RunState.board.round (one tick per location entered, D7); board state (locks, quests, actors, flask) stays in BoardState.

var location := -1                     # current location id (mirrors board.space)
var came_from := -1                    # location the party entered from (-1 = run start); its exit is the entry
var leader := 0                        # party index the camera follows and the others trail
var member_cells: Array[Vector2i] = [] # resume positions, party order; empty = place on the entry
var split: Array[bool] = []            # party order: true = out of the trail (moved on its own)
var visits := {}                       # location id -> times entered
var safe_until := {}                   # location id -> tick until which it never rolls an encounter
var visited := {}                      # location id -> true (rooms show on the overview only once visited, D2)
var bench_camp := -1                   # the campfire last rested at, where the bench waits; -1 = the hub, before any rest
var loc_state := {}                    # location id -> {opened: [], noticed: [], fired: [], dead_camp: []}


func setup(start_location: int, party_size: int) -> void:
	location = start_location
	came_from = -1
	leader = 0
	member_cells.clear()
	split.clear()
	split.resize(party_size)
	split.fill(false)
	visits.clear()
	safe_until.clear()
	visited.clear()
	bench_camp = -1
	loc_state.clear()


## Called when the party enters `loc` from `from`: one more visit, visited, resume cells cleared (place on the entry).
func enter(loc: int, from: int) -> void:
	location = loc
	came_from = from
	visits[loc] = int(visits.get(loc, 0)) + 1
	visited[loc] = true
	member_cells.clear()
	split.fill(false)


func to_dict() -> Dictionary:
	var cells := []
	for c in member_cells:
		cells.append([c.x, c.y])
	return {"bench_camp": bench_camp, "location": location, "came_from": came_from, "leader": leader, "cells": cells, "split": split.duplicate(),
			"visits": visits.duplicate(), "safe_until": safe_until.duplicate(), "visited": visited.duplicate(), "loc_state": loc_state.duplicate(true)}


func from_dict(d: Dictionary) -> void:
	location = int(d["location"])
	came_from = int(d["came_from"])
	bench_camp = int(d.get("bench_camp", -1))
	leader = int(d["leader"])
	member_cells.clear()
	for c: Array in d["cells"]:
		member_cells.append(Vector2i(int(c[0]), int(c[1])))
	split.clear()
	for b in d["split"]:
		split.append(bool(b))
	visits = _int_keys(d["visits"])
	safe_until = _int_keys(d["safe_until"])
	visited = _int_keys(d["visited"])
	loc_state = _int_keys(d["loc_state"])


## JSON turns int keys into strings; put them back.
static func _int_keys(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		out[int(k)] = d[k]
	return out
