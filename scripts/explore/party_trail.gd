extends RefCounted
## The party trail (docs/exploration/exploration_mode.md 8.1, D5): followers walk the leader's recent cells, one tile apart, like a train.
## Pure logic on the battle Grid: the view asks where everyone steps next and plays the hops. Split members are out of the trail
## (they only move on their own orders) until regroup().
const Grid = preload("res://scripts/battle/grid.gd")

var leader := 0
var history: Array[Vector2i] = []      # the leader's previous cells, most recent first
var split: Array[bool] = []            # party order


func reset(party_size: int, p_leader: int, p_split: Array[bool]) -> void:
	leader = p_leader
	history.clear()
	split.clear()
	split.resize(party_size)
	split.fill(false)
	for i in mini(p_split.size(), party_size):
		split[i] = p_split[i]
	split[leader] = false


## Trail order: the followers still in the trail, party order (rank 0 walks right behind the leader).
func followers() -> Array[int]:
	var out: Array[int] = []
	for i in split.size():
		if i != leader and not split[i]:
			out.append(i)
	return out


## The leader left `from_cell`.
func leader_stepped(from_cell: Vector2i) -> void:
	history.push_front(from_cell)
	while history.size() > split.size():
		history.pop_back()


## Cell follower `i` wants to stand on: the leader's cell `rank + 1` steps ago; `fallback` until the history is that long.
func target_of(i: int, fallback: Vector2i) -> Vector2i:
	var rank := followers().find(i)
	if rank < 0 or rank >= history.size():
		return fallback
	return history[rank]


func regroup() -> void:
	split.fill(false)


## One step from `from` towards `to` for a unit with `jump`, avoiding `blocked` (cell -> true). `from` when there is no way.
static func step_toward(grid: Grid, from: Vector2i, to: Vector2i, jump: int, blocked: Dictionary) -> Vector2i:
	if from == to:
		return from
	var b := blocked.duplicate()
	b.erase(to)
	var r: Dictionary = grid.reach(from, 64, jump, b)
	if not r["dist"].has(to):
		return from
	var path: Array[Vector2i] = grid.path_to(r["prev"], from, to)
	return path[0] if not path.is_empty() else from
