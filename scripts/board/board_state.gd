extends RefCounted
## Mutable dice-board run data (overworld-board-design-v5.md section 15), owned by RunState.board. The map scene reloads after every
## battle / campfire / shop, so every bit of turn state lives here and turn_director.gd resumes from `phase`.
## The player's party, gold and bag stay in RunState (existing code reads them); the player actor is implied (rivals: spec 2 / B9).
## No save file yet: to_dict() / from_dict() exist so one can be added without a redesign.
const T = preload("res://data/run/board_tuning.gd")

## Turn phases: PRE = the roll card is next; MOVE = steps left to walk (a resume after a stop prompt); AWAY = the party left the map for a
## room or a fight that ends the turn on return; END = the turn is over, the next round starts on resume.
const PRE := &"pre"
const AWAY := &"away"
const END := &"end"

var round := 1
var phase: StringName = PRE
var space := -1                 # the player's space (graph space id); -1 = not placed yet (the HUB's on start)
var came_from := -1             # the space stepped from last, never stepped back onto during a roll
var steps_left := 0
var last_roll := {}             # dice.gd result of this turn
var away_node := -1             # AWAY: the room the party entered (cleared on return when it was a fight)
var away_space := -1            # AWAY: an AMBUSH space being fought
var cleared_nodes := {}         # node id -> true (cleared BATTLE / ELITE / MINIBOSS are plain spaces for everyone)
var consumed_spaces := {}       # space id -> true (one-shot spaces now BLANK)
var opened_locks := {}          # lock id -> actor id (0 = the player)
var found_hidden := {}          # edge id -> true
var revealed_spaces := {}       # space id -> true (fog: what the party has seen)
var quests := {}                # actor id -> Array of quest records (7.4)
var crystals := {}              # location id -> [{name, cell, items}], scripts/progression/crystals.gd; run_save.gd saves them
var flask := []                 # charges per party member, party order (11.1)
var actors: Array = []          # BoardActor: the rivals (B9 stub) and wandering monster groups (B8)
var next_actor_id := 1
var wander_respawns: Array[int] = []   # rounds at which a beaten group's replacement spawns
var caches := {}                # space id -> {name, gold, items}: what a rival beaten by monsters / a room left (rival spec 5.3)
var quests_taken := {}          # quest id -> true (the player accepted it)
var quests_done := {}           # quest id -> true (the player completed it; locks it opened are in opened_locks)
var away_actor := -1            # AWAY: the rival / monster group the player is fighting
var summary: Array = []         # the last AI phase: {text, space, fog} (the view shows `text` when it can see `space`, else `fog`)
var truces := {}                # "a:b" (actor ids, 0 = the player) -> last round of the truce (rival spec 7.2)
var race_over := ""             # "" = running; else why it ended (a rival killed the boss)
var log_lines: Array[String] = []   # the last turn's events (top bar strip)

func setup(party_size: int, hub_space: int) -> void:
	space = hub_space
	flask.clear()
	for i in party_size:
		flask.append(T.FLASK_CHARGES_PER_UNIT)

func is_cleared(node_id: int) -> bool:
	return cleared_nodes.has(node_id)

func is_consumed(space_id: int) -> bool:
	return consumed_spaces.has(space_id)

func flask_total() -> int:
	var n := 0
	for c in flask:
		n += int(c)
	return n

func actor(id: int) -> RefCounted:
	for a in actors:
		if a.id == id:
			return a
	return null

## Live actors (not out), optionally of one kind.
func live_actors(kind := &"") -> Array:
	return actors.filter(func(a) -> bool: return not a.out and (kind == &"" or a.kind == kind))

## Live actors on `space_id`.
## Exploration mode (docs/exploration/exploration_mode.md 9.1): `round` counts ticks (one per location entered) and every round-based tuning
## reads clock() = round / ticks_per_round instead (ROUNDS_TO_TICKS, set by explore_session.gd). The dice board keeps 1.
var ticks_per_round := 1

func clock() -> int:
	return round / maxi(ticks_per_round, 1)

func actors_at(space_id: int) -> Array:
	return actors.filter(func(a) -> bool: return not a.out and a.space == space_id)

## The boss's Abyss scale (11.3): 0 before ABYSS_START_ROUND, then ABYSS_SCALE_PER_ROUND per round, capped.
func abyss() -> float:
	if clock() < T.ABYSS_START_ROUND:
		return 0.0
	return minf(float(clock() - T.ABYSS_START_ROUND + 1) * T.ABYSS_SCALE_PER_ROUND, T.ABYSS_SCALE_MAX)

func log(line: String) -> void:
	log_lines.append(line)
	while log_lines.size() > 6:
		log_lines.remove_at(0)

func to_dict() -> Dictionary:
	return {"round": round, "ticks_per_round": ticks_per_round, "phase": phase, "space": space, "came_from": came_from, "steps_left": steps_left, "last_roll": last_roll,
			"away_node": away_node, "away_space": away_space, "cleared_nodes": cleared_nodes.keys(), "consumed_spaces": consumed_spaces.keys(),
			"opened_locks": opened_locks, "found_hidden": found_hidden.keys(), "revealed_spaces": revealed_spaces.keys(), "quests": quests,
			"flask": flask, "log_lines": log_lines}

func from_dict(d: Dictionary) -> void:
	round = int(d.get("round", 1))
	ticks_per_round = int(d.get("ticks_per_round", 1))
	phase = StringName(d.get("phase", PRE))
	space = int(d.get("space", -1))
	came_from = int(d.get("came_from", -1))
	steps_left = int(d.get("steps_left", 0))
	last_roll = d.get("last_roll", {})
	away_node = int(d.get("away_node", -1))
	away_space = int(d.get("away_space", -1))
	cleared_nodes = _set_of(d.get("cleared_nodes", []))
	consumed_spaces = _set_of(d.get("consumed_spaces", []))
	opened_locks = d.get("opened_locks", {})
	found_hidden = _set_of(d.get("found_hidden", []))
	revealed_spaces = _set_of(d.get("revealed_spaces", []))
	quests = d.get("quests", {})
	flask = d.get("flask", [])
	log_lines.assign(d.get("log_lines", []))

static func _set_of(a: Array) -> Dictionary:
	var out := {}
	for k in a:
		out[int(k)] = true
	return out
