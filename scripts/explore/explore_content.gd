extends Node
## E5 (docs/exploration_mode.md 12, D13-D18): the things you use in a location. Places the interactable props (the square's content on
## its slot, lock / hidden-road / passage props on exit strips, the room's people) and resolves using them with the dice board's own
## handlers (scripts/run/board/turn_director.gd: _land, _door, _search_hidden, _offer_passages, _enter_safe) on the encounter card.
## This node is the "view" those handlers call back (room_title, refresh_space, update_strip, leave_map, on_lock_opened...).
## Traps: a hidden plate is noticed by a passive WIS check (12.3) or fires when stepped on (everyone saves DEX).
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const Rules = preload("res://scripts/run/board/board_rules.gd")
const Checks = preload("res://scripts/run/board/checks.gd")
const BoardTune = preload("res://data/run/board_tuning.gd")
const Crystals = preload("res://scripts/run/progression/crystals.gd")
const TurnDirector = preload("res://scripts/run/board/turn_director.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Tune = preload("res://data/run/explore_tuning.gd")
const CARD_SCENE: PackedScene = preload("res://scenes/run/encounter_card.tscn")

const PROPS := "res://scenes/explore/props/%s.tscn"
const ROOM_NAMES: Array[String] = ["Battle", "Elite", "Campfire", "Shop", "Boss", "Lord", "Rival Camp", "Castle Gate"]
const LOCK_PROPS := {BoardGraph.LockKind.BARRICADE: "rubble", BoardGraph.LockKind.GATE: "gate", BoardGraph.LockKind.WARD: "ward", BoardGraph.LockKind.SKIP: "gate"}
const BUSH_REGIONS: Array[StringName] = [&"DEEP_FOREST", &"LAVENDER_GROVE", &"RIVER_VALLEY", &"VILLAGE_BASIN"]

var view                 # explore_view.gd
var director: Node       # turn_director.gd, used for its content handlers only
var card: Control
var props: Array[Dictionary] = []   # {node, kind, action, cells, use, grid_id, hidden, ...}
var reload_after := false           # a lock / passage / hidden road opened: rebuild the location after the card
var _next_grid_id := 1000


func setup(p_view) -> void:
	view = p_view
	card = CARD_SCENE.instantiate()
	view.get_node("UI").add_child(card)
	director = TurnDirector.new()
	director.name = "ContentHandlers"
	add_child(director)
	director.setup(self, RunState.map, RunState.board, card)


# --- Placing --------------------------------------------------------------------------------------------------------------

func place() -> void:
	var l = view.loc
	var g = RunState.map
	var st = RunState.board
	# Exit strips: closed locks, unfound hidden roads (room ends), shut passages (room ends), a drop seen from below.
	for x in l.exits:
		var strip: Array = view.scene.exits.get(x.to, [])
		if strip.is_empty():
			continue
		var e = g.edges[x.edge_id]
		var lock_id: int = Rules.closed_lock(st, e)
		var at_room: bool = l.kind == &"room"
		if lock_id >= 0:
			_exit_prop(strip, x.dir, LOCK_PROPS.get(int(g.lock(lock_id)["kind"]), "gate"), {"action": &"lock", "lock": lock_id})
		elif at_room and e.kind == BoardGraph.EdgeKind.HIDDEN and not st.found_hidden.has(e.id):
			_exit_prop(strip, x.dir, "thick_bush" if BUSH_REGIONS.has(l.region) else "cracked_wall", {"action": &"hidden"})
		elif at_room and (e.kind == BoardGraph.EdgeKind.SHORTCUT or e.kind == BoardGraph.EdgeKind.LIFT) and not Rules.passage_open(st, e):
			_exit_prop(strip, x.dir, "lift" if e.kind == BoardGraph.EdgeKind.LIFT else "sealed_door",
					{"action": &"passage", "deep": e.open_side == l.room_node, "solid": true})
		elif at_room and e.kind == BoardGraph.EdgeKind.DROP and e.open_side != l.room_node:
			_exit_prop(strip, x.dir, "ledge", {"action": &"climb", "solid": true})
		elif not Rules.can_step(g, st, l.id, x.to, x.edge_id, &"player", director._sigils()):
			# Into the castle without 2 Sigils (11.2): the gate stays shut for you.
			_exit_prop(strip, x.dir, "gate", {"action": &"castle"})
	# The square's content on its slot (D13); a rival's dropped pack anywhere.
	if l.kind == &"path" and not view.scene.slots.is_empty():
		var slot: Vector2i = view.scene.slots[0]
		if st.caches.has(l.id):
			_slot_prop(slot, "cache", {"action": &"land"})
		elif not st.is_consumed(l.id):
			match l.space_type:
				BoardGraph.SpaceType.TREASURE: _slot_prop(slot, "chest", {"action": &"land"})
				BoardGraph.SpaceType.GOLD: _slot_prop(slot, "pouch", {"action": &"land"})
				BoardGraph.SpaceType.SHRINE: _slot_prop(slot, "shrine", {"action": &"land"})
				BoardGraph.SpaceType.EVENT: _slot_prop(slot, "traveller" if hash([RunState.seed, l.id]) % 2 == 0 else "signpost", {"action": &"land"})
				BoardGraph.SpaceType.TRAP: _place_plate(slot)
	# Room people (hub, shop) and the campfire shrine: the safe-room menu.
	for rec: Dictionary in view.scene.interact:
		var n := (rec["scene"] as PackedScene).instantiate() as Node3D
		n.transform = rec["xform"]
		_register(n, {"action": &"safe"})
	_place_crystals()
	_mark_blocked()
	if not props.is_empty():
		var kinds := PackedStringArray()
		for rec in props:
			kinds.append("%s%s" % [rec["kind"], "(hidden)" if rec.get("hidden", false) else ""])
		print("explore: props at location %d: %s" % [l.id, ", ".join(kinds)])


func _exit_prop(strip: Array, dir: int, kind: String, extra: Dictionary) -> void:
	var mid: Vector2i = strip[strip.size() / 2]
	var n := (load(PROPS % kind) as PackedScene).instantiate() as Node3D
	n.position = Stage3D.cell_to_world(mid, view.grid.height_at(mid))
	if dir == 1 or dir == 3:
		n.rotation.y = PI / 2.0
	if extra.get("solid", false):
		n.set(&"kind", 0)   # ledge / lift block their strip like a door
	extra["strip"] = strip
	_register(n, extra)


func _slot_prop(cell: Vector2i, kind: String, extra: Dictionary) -> void:
	var n := (load(PROPS % kind) as PackedScene).instantiate() as Node3D
	n.position = Stage3D.cell_to_world(cell, view.grid.height_at(cell))
	_register(n, extra)


## The trap plate goes on the road next to the slot (where feet go), hidden until noticed.
func _place_plate(slot: Vector2i) -> void:
	var centre := Vector2i(view.scene.map.width / 2, view.scene.map.height / 2)
	var best := slot
	var bd := 1 << 20
	for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
		var c := slot + d
		if view.grid.is_walkable(c) and not view.exit_to.has(c) and Grid.distance(c, centre) < bd:
			bd = Grid.distance(c, centre)
			best = c
	var noticed: bool = _loc_flag(&"noticed")
	var n := (load(PROPS % "plate") as PackedScene).instantiate() as Node3D
	n.position = Stage3D.cell_to_world(best, view.grid.height_at(best))
	_register(n, {"action": &"land", "trap": true, "hidden": not noticed, "checked": false})


## Crystals left here earlier stand as props you walk up to and collect.
func _place_crystals() -> void:
	for entry: Dictionary in RunState.board.crystals.get(view.loc.id, []):
		var c: Vector2i = entry["cell"]
		var n := (load(PROPS % "cache") as PackedScene).instantiate() as Node3D
		n.set(&"interact_kind", &"crystal")
		n.position = Stage3D.cell_to_world(c, view.grid.height_at(c))
		_register(n, {"action": &"crystal", "entry": entry})


func _register(n: Node3D, rec: Dictionary) -> void:
	view.stage.add_child(n)
	rec["node"] = n
	rec["kind"] = n.get(&"interact_kind")
	var rules: Dictionary = n.call(&"prop_rules")
	rec["cells"] = rules["cells"] if not (rules["cells"] as Array).is_empty() else [Vector2i(roundi(n.position.x), roundi(n.position.z))]
	rec["use"] = n.call(&"use_cells")
	if (rec["use"] as Array).is_empty():
		rec["use"] = [rec["cells"][0]]
	rec["grid_id"] = -1
	if rec.get("trap", false):
		n.visible = not rec["hidden"]
		if not rec["hidden"]:
			_block(rec)   # a noticed plate is walked around
	elif rules["blocks_movement"]:
		_block(rec)
	props.append(rec)


func _block(rec: Dictionary) -> void:
	if rec["grid_id"] >= 0:
		return
	rec["grid_id"] = _next_grid_id
	_next_grid_id += 1
	view.grid.add_prop(rec["grid_id"], rec["cells"], true, false, false)


func _remove(rec: Dictionary) -> void:
	if rec["grid_id"] >= 0:
		view.grid.remove_prop(rec["grid_id"])
	(rec["node"] as Node3D).queue_free()
	props.erase(rec)


## Exit strips a prop keeps shut: the view refuses to walk there and tints them red.
func _mark_blocked() -> void:
	for rec in props:
		if rec.has("strip"):
			for c: Vector2i in rec["strip"]:
				view.locked[c] = rec["action"]


func _loc_flag(key: StringName) -> bool:
	var ls: Dictionary = RunState.explore.loc_state.get(view.loc.id, {})
	return bool(ls.get(key, false))


func _set_loc_flag(key: StringName) -> void:
	var ls: Dictionary = RunState.explore.loc_state.get(view.loc.id, {})
	ls[key] = true
	RunState.explore.loc_state[view.loc.id] = ls


# --- Finding and using ----------------------------------------------------------------------------------------------------

## The prop on `cell` (its own cells or its strip), or {}.
func prop_at(cell: Vector2i) -> Dictionary:
	for rec in props:
		if rec.get("hidden", false):
			continue
		if (rec["cells"] as Array).has(cell) or (rec.has("strip") and (rec["strip"] as Array).has(cell)):
			return rec
	return {}


## The usable prop next to `cell`, or {}.
func prop_near(cell: Vector2i) -> Dictionary:
	for rec in props:
		if rec.get("hidden", false):
			continue
		if (rec["use"] as Array).has(cell) or (rec["cells"] as Array).has(cell):
			return rec
	return {}


func reason(action: StringName) -> String:
	match action:
		&"lock": return "It's locked. Walk up to it and press F."
		&"hidden": return "Nothing there... or is there? Press F next to it."
		&"passage": return "Shut. Press F next to it."
		&"climb": return "Too high to climb back up."
		&"castle": return "The castle gate. Two Sigils open it; press F next to it."
	return "Blocked."


## Uses `rec` (the view is in CARD mode meanwhile). Returns when the card is closed.
func use(rec: Dictionary) -> void:
	var l = view.loc
	match rec["action"]:
		&"land":
			await director._land(l.id)
			if RunState.board.is_consumed(l.id) or not RunState.board.caches.has(l.id) and rec["kind"] == &"cache":
				_remove(rec)
		&"crystal":
			var entry: Dictionary = rec["entry"]
			var done := Crystals.collect(RunState.board, l.id, entry, RunState.bag)
			view.hud.say("%s's gear recovered." % entry["name"] if done else "%s's crystal: the bag is full, some gear stays." % entry["name"])
			if done:
				_remove(rec)
		&"lock":
			await director._door(int(rec["lock"]))
		&"hidden":
			await director._search_hidden(l.room_node)
		&"passage":
			if rec["deep"]:
				await director._offer_passages(l.room_node)
			else:
				view.hud.say("Barred from the other side.")
		&"climb":
			view.hud.say(reason(&"climb"))
		&"castle":
			await director._castle_gate()
		&"safe":
			var size_before: int = RunState.party.size()
			await director._enter_safe(l.room_node)
			if RunState.party.size() != size_before:
				reload_after = true   # a recruit joined: rebuild so they stand with the party
	card.hide()
	if reload_after:
		reload_after = false
		view.store_positions()
		RunFlow.go("explore")


# --- Traps (12.3) ---------------------------------------------------------------------------------------------------------

## After the party moved: a passive WIS check for each unchecked hidden plate in range (once per visit), and a plate stepped on fires.
func after_step() -> void:
	for rec in props.duplicate():
		if not rec.get("trap", false):
			continue
		var cell: Vector2i = rec["cells"][0]
		if rec["hidden"]:
			for u in view.units:
				if u.cell == cell:
					await _fire(rec, u)
					return
			if not rec["checked"]:
				for u in view.units:
					if Grid.distance(u.cell, cell) <= Tune.TRAP_NOTICE_DIST:
						rec["checked"] = true
						var seen := _notice_roll()
						print("explore: trap check at location %d -> %s" % [view.loc.id, "noticed" if seen else "missed"])
						if seen:
							_reveal(rec)
							view.hud.say("Trap spotted! Walk around it, or press F next to it to disarm.")
						break


## The party's passive check: any living member's WIS roll against the square's DC.
func _notice_roll() -> bool:
	var dc := Checks.dc_for(view.loc.depth)
	for m in RunState.party:
		if m.current_hp > 0 and Checks.roll_pick(m, &"wis", dc, RunState.rng)["pass"]:
			return true
	return false


func _reveal(rec: Dictionary) -> void:
	rec["hidden"] = false
	(rec["node"] as Node3D).visible = true
	_set_loc_flag(&"noticed")
	_block(rec)
	view.refresh_highlights()


## Stepped on, unnoticed: everyone saves DEX or is hurt (the board's sprung trap). The plate shows now and stays until disarmed.
func _fire(rec: Dictionary, who) -> void:
	print("explore: trap fired at location %d" % view.loc.id)
	view.set_card_mode(true)
	var dc := Checks.dc_for(view.loc.depth)
	var lines := PackedStringArray()
	for r in Checks.roll_all(RunState.party, &"dex", dc, RunState.rng):
		var m = r["member"]
		if r["pass"]:
			lines.append("%s %d - dodged" % [m.unit_data.display_name, int(r["total"])])
		else:
			lines.append("%s %d - hit, -%d HP" % [m.unit_data.display_name, int(r["total"]), Checks.hurt(m, BoardTune.TRAP_DAMAGE)])
	_reveal(rec)
	await director._notice("Trap Sprung", "%s steps on a loose stone. Click.\n%s" % [who.data.display_name, "\n".join(lines)],
			"It stays until someone disarms it.")
	card.hide()
	view.sync_hp()
	view.set_card_mode(false)


# --- What turn_director.gd calls back -------------------------------------------------------------------------------------

func room_title(id: int) -> String:
	if id == BoardGraph.HUB_ID:
		return "Hub"
	return ROOM_NAMES[RunState.map.nodes[id].type]


func space_title(sid: int) -> String:
	var g = RunState.map
	return room_title(g.space_node(sid)) if g.is_room_space(sid) else "Road"


func refresh_space(_sid: int) -> void:
	pass


func update_strip() -> void:
	view.sync_hp()


func leave_map(scene_name: String) -> void:
	# A rival / band meet that ends in a fight: fought here, on this map (D20), not in the battle scene.
	if scene_name == "battle" and RunState.board.away_actor >= 0:
		view.start_actor_fight()
		return
	view.store_positions()
	RunFlow.go(scene_name)


## Back from a fight / room the board way (BoardState.phase AWAY: camp, rival, band, safe room): EXP, room cleared, a lord's
## Sigil, a key drop, quests, a beaten rival's loot, the band's respawn (turn_director._return_from_away). Returns its notes.
func finish_away() -> Array[String]:
	if RunState.board.phase != &"away":
		return []
	director._return_from_away()
	var notes: Array[String] = director._pending_notes.duplicate()
	director._pending_notes.clear()
	return notes


func on_lock_opened(_lock_id: int) -> void:
	reload_after = true


func on_passage_opened(_e) -> void:
	reload_after = true


func on_hidden_found(_e) -> void:
	reload_after = true
