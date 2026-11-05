extends RefCounted
## Random encounters on path squares (docs/exploration/exploration_mode.md 11, D10, D8). Static, pure, deterministic: the roll is a hash of
## (seed, SALT_ENC, location, tick), so reloading a save re-rolls the same value.
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const Tune = preload("res://data/run/explore_tuning.gd")


## Chance of a fight on entering `l` now. `visits_before` = entries before this one; `actors_here` = rivals / bands standing there.
static func chance(l, board, explore, visits_before: int, actors_here: int) -> float:
	if l.kind != &"path" or l.shape == &"junction":
		return 0.0
	if actors_here > 0:
		return 0.0
	if int(explore.safe_until.get(l.id, -1)) > int(board.round):
		return 0.0
	if l.space_type == BoardGraph.SpaceType.SHRINE or l.modifier == &"gate":
		return 0.0
	if board.is_consumed(l.id) and l.space_type == BoardGraph.SpaceType.AMBUSH:
		pass   # a cleared lair rolls like a plain road
	elif l.space_type == BoardGraph.SpaceType.AMBUSH and visits_before == 0:
		return 1.0
	var band := BoardGraph.band_of(l.depth)
	var base: float = Tune.ENC_BASE[clampi(band, 0, Tune.ENC_BASE.size() - 1)]
	var p := maxf(Tune.ENC_FLOOR, base * pow(Tune.ENC_DECAY, visits_before))
	return clampf(p * (1.0 + board.abyss() * Tune.ABYSS_ENC_MULT), 0.0, 1.0)


## The roll in [0, 1).
static func roll(seed: int, loc_id: int, tick: int) -> float:
	return float(absi(hash([seed, Tune.SALT_ENC, loc_id, tick])) % 1000000) / 1000000.0


## A lair (AMBUSH space, first visit) springs on you: enemies act first.
static func is_lair(l, board, visits_before: int) -> bool:
	return l.space_type == BoardGraph.SpaceType.AMBUSH and visits_before == 0 and not board.is_consumed(l.id)
