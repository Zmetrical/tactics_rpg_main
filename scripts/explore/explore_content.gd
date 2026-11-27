extends Node
## E5 (docs/exploration/exploration_mode.md 12, D13-D18): the things you use in a location. Places the interactable props (the square's content on
## its slot, lock / hidden-road / passage props on exit strips, the room's people) and resolves using them with the dice board's own
## handlers (scripts/board/turn_director.gd: _land, _door, _search_hidden, _offer_passages, _enter_safe) on the encounter card.
## This node is the "view" those handlers call back (room_title, refresh_space, update_strip, leave_map, on_lock_opened...).
## Traps: a hidden plate is noticed by a passive WIS check (12.3) or fires when stepped on (everyone saves DEX).
const Rooms = preload("res://scripts/explore/village_rooms.gd")
const RecruitLogic = preload("res://scripts/progression/recruit_logic.gd")
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const Rules = preload("res://scripts/board/board_rules.gd")
const Checks = preload("res://scripts/board/checks.gd")
const BoardTune = preload("res://data/run/board_tuning.gd")
const Crystals = preload("res://scripts/progression/crystals.gd")
const TurnDirector = preload("res://scripts/board/turn_director.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Tune = preload("res://data/run/explore_tuning.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const UseMarker = preload("res://scripts/explore/use_marker.gd")
const CARD_SCENE: PackedScene = preload("res://scenes/run/encounter_card.tscn")

const PROPS := "res://scenes/explore/props/%s.tscn"
const ROOM_NAMES: Array[String] = ["Battle", "Elite", "Campfire", "Shop", "Boss", "Lord", "Rival Camp", "Castle Gate"]
const LOCK_PROPS := {BoardGraph.LockKind.BARRICADE: "rubble", BoardGraph.LockKind.GATE: "gate", BoardGraph.LockKind.WARD: "ward", BoardGraph.LockKind.SKIP: "gate"}
const BUSH_REGIONS: Array[StringName] = [&"DEEP_FOREST", &"LAVENDER_GROVE", &"RIVER_VALLEY", &"VILLAGE_BASIN"]
## Things a scene's story already holds that the party can use (docs/decisions/exploration/2026-11-02-seamless-explore-readable-props.md): words in the
## prop's file name, marker height, each kind once per location. Hay and barrels belong to a fight (Opportunities).
const SCENE_USES := [
	[&"search", ["cart_", "camp_crate", "crate_stack"], 1.7],
	[&"well", ["syn_well"], 2.1],
	[&"warm", ["camp_fire", "firepit"], 1.0],
	[&"rack", ["weapon_rack"], 1.6],
]
const USE_LINES := {
	&"search": "Abandoned load: search it (WIS check) for gold or gear. Once.",
	&"well": "Well: holds one healing potion. Once.",
	&"warm": "Fire still burning: warms the party, a small heal. Once.",
	&"rack": "Weapon rack: take what is left (STR or DEX check). Once.",
}
const KIND_LINES := {
	&"chest": "Chest: open it.", &"pouch": "A dropped pouch: pick it up.", &"cache": "A dropped pack: take it.", &"crystal": "A fallen member's crystal: recover the gear.",
	&"shrine": "Shrine: stop here.", &"signpost": "Signpost: read it.", &"traveller": "A traveller's fire: see who is about.", &"plate": "A trap: walk around it, or disarm it.",
	&"trader": "Trader's cart: buy and sell.", &"recruiter": "Recruiter's banner: hire someone.", &"quest_giver": "Quest board: take a job.",
}
## Short names for hover lines; anything else is its file name.
const SCENERY_NAMES := {"tree": "Tree", "pine": "Pine", "wood": "Tree", "bush": "Bush", "hedge": "Hedge", "rock": "Rock", "cliff": "Cliff", "fence": "Fence", "meadow_fence": "Fence", "wall": "Wall"}

var view                 # explore_view.gd
var director: Node       # turn_director.gd, used for its content handlers only
var card: Control
var props: Array[Dictionary] = []   # {node, kind, action, cells, use, grid_id, hidden, ...}
var reload_after := false           # a lock / passage / hidden road opened: rebuild the location after the card
var _next_grid_id := 1000
var _scenery := {}                  # cell -> the scene's grid prop record standing there (hover lines)
var _opportunity := {}              # Opportunities.find() on this scene: its prop is marked for a fight
var _fight_marker: Node3D = null


var people: Array = []              # village keepers and would-be recruits drawn as sprites (village_rooms.gd)


func setup(p_view) -> void:
	view = p_view
	card = CARD_SCENE.instantiate()
	view._screens.attach_card(card)   # a speech panel beside whoever speaks (docs/ui/spatial_ui.md 4.4)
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
	# A tavern's recruits are split between the common room (even offers) and the floor upstairs (odd ones).
	var seats := {"seat": 0, "seat_up": 1}
	for rec: Dictionary in view.scene.interact:
		var n := (rec["scene"] as PackedScene).instantiate() as Node3D
		n.transform = rec["xform"]
		var kind := String(n.get(&"interact_kind"))
		var cell := Vector2i(roundi(n.position.x), roundi(n.position.z))
		if kind.begins_with("door_"):
			_register(n, {"action": &"door"})
		elif kind.begins_with("keeper_"):
			_register(n, {"action": &"keeper"})
			var who: Array = Rooms.KEEPERS[StringName(kind)]
			people.append(Rooms.person(view, who[Rooms.roll(l.id, kind, who.size())], cell))
		elif kind == "seat" or kind == "seat_up":
			var offers: Array = RecruitLogic.offers_for(RunState.map.nodes[l.room_node], RunState.map.depth_of(l.room_node), director.rng)
			var k: int = seats[kind]
			seats[kind] = k + 2
			if k >= offers.size() or offers[k]["taken"]:
				n.free()
				continue
			var entry := {"action": &"hire", "offer": offers[k]}
			if kind == "seat_up":
				cell = Grid.upper(cell)
				entry["floor_cell"] = cell
				n.position.y = Rooms.UPPER_FLOOR * Stage3D.STEP
			_register(n, entry)
			people.append(Rooms.person(view, String(offers[k]["unit"]).get_file().get_basename(), cell))
		else:
			_register(n, {"action": &"safe"})
	_place_crystals()
	_read_scenery()
	Rooms.show_floor(view)
	_place_scene_uses()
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
	view.stage.active_room.dressing_root.add_child(n)
	rec["node"] = n
	rec["kind"] = n.get(&"interact_kind")
	if rec["action"] != &"climb":
		_add_marker(n, rec, _top_of(n))
	var rules: Dictionary = n.call(&"prop_rules")
	rec["cells"] = rules["cells"] if not (rules["cells"] as Array).is_empty() else [Vector2i(roundi(n.position.x), roundi(n.position.z))]
	rec["use"] = n.call(&"use_cells")
	if rec.has("floor_cell"):   # on an upper floor: its own tile and neighbours are that floor's
		var at: Vector2i = rec["floor_cell"]
		rec["cells"] = [at]
		rec["use"] = [at + Vector2i(0, -1), at + Vector2i(1, 0), at + Vector2i(0, 1), at + Vector2i(-1, 0)]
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


## The top of a prop above its own feet, so its marker clears it.
static func _top_of(n: Node3D) -> float:
	var top := 0.9
	for m in n.find_children("*", "MeshInstance3D", true, false):
		top = maxf(top, ((m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()).end.y - n.global_position.y)
	return top


func _add_marker(n: Node3D, rec: Dictionary, top: float) -> void:
	var mark := UseMarker.new()
	mark.setup()
	mark.position.y = top + 0.3
	n.add_child(mark)
	rec["marker"] = mark


## Usable things show their markers except during a fight's turns.
func set_markers(on: bool) -> void:
	for rec in props:
		if rec.has("marker") and is_instance_valid(rec["marker"]):
			(rec["marker"] as Node3D).visible = on


func clear_fight_marker() -> void:
	if _fight_marker != null:
		_fight_marker.queue_free()
		_fight_marker = null


func _read_scenery() -> void:
	for rec: Dictionary in view.scene.map.grid_props:
		for c: Vector2i in rec["cells"]:
			_scenery[c] = rec
	_opportunity = Opportunities.find(view.scene.map.grid_props)
	if not _opportunity.is_empty() and not _loc_flag(&"opportunity_used"):
		var c: Vector2i = _opportunity["cells"][0]
		var holder := Node3D.new()
		holder.position = Stage3D.cell_to_world(c, view.grid.height_at(c))
		view.stage.active_room.dressing_root.add_child(holder)
		_add_marker(holder, {}, 1.6)   # stays up in a fight: this is where it matters
		_fight_marker = holder


## One prop of each kind in SCENE_USES that a member can reach becomes usable, unless already used this run.
func _place_scene_uses() -> void:
	for row: Array in SCENE_USES:
		var kind: StringName = row[0]
		if _loc_flag(StringName("used_%s" % kind)):
			continue
		for rec: Dictionary in view.scene.map.grid_props:
			var path := String(rec.get("scene_path", ""))
			if Opportunities.op_for(path) != &"" or not (row[1] as Array).any(func(w: String) -> bool: return path.get_file().contains(w)):
				continue
			var use := _cells_around(rec["cells"])
			if use.is_empty():
				continue
			var at: Vector2i = rec["cells"][0]
			var holder := Node3D.new()
			holder.position = Stage3D.cell_to_world(at, view.grid.height_at(at))
			view.stage.active_room.dressing_root.add_child(holder)
			var entry := {"node": holder, "kind": kind, "action": &"scene_use", "use_kind": kind, "cells": rec["cells"], "use": use, "grid_id": -1}
			_add_marker(holder, entry, float(row[2]))
			props.append(entry)
			break


func _cells_around(cells: Array) -> Array:
	var out: Array = []
	for c: Vector2i in cells:
		for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
			var n := c + d
			if not cells.has(n) and not out.has(n) and view.grid.is_walkable(n):
				out.append(n)
	return out


## What a usable prop is and does, for the hover line and the bar's tooltip.
func line_for(rec: Dictionary) -> String:
	if rec.is_empty():
		return ""
	if rec["action"] == &"scene_use":
		return USE_LINES[rec["use_kind"]]
	if rec["action"] == &"hire":
		var o: Dictionary = rec["offer"]
		return "%s, level %d: %d gold to hire. Press F." % [load(String(o["unit"])).display_name, int(o["level"]), int(o["price"])]
	if Rooms.LINES.has(rec["kind"]):
		return Rooms.LINES[rec["kind"]]
	if rec.has("strip"):
		return reason(rec["action"])
	return KIND_LINES.get(rec["kind"], "Use it.")


## What a piece of scenery does: a blocker says what it blocks; the scene's one fight object says what it does in a fight; decor says nothing.
func scenery_line(cell: Vector2i) -> String:
	if not _scenery.has(cell):
		return ""
	var rec: Dictionary = _scenery[cell]
	var name_ := _scenery_name(String(rec.get("scene_path", "")))
	if not _opportunity.is_empty() and int(_opportunity["prop_id"]) == int(rec["id"]) and not _loc_flag(&"opportunity_used"):
		var text: Array = Opportunities.TEXT[_opportunity["op"]]
		return "%s. In a fight, beside it: %s. %s" % [name_, text[0], String(text[1]).replace("{dmg}", Opportunities.DAMAGE_DICE)]
	if not bool(rec.get("blocks_movement", false)):
		return ""
	return "%s: blocks walking%s." % [name_, " and shots" if bool(rec.get("blocks_projectiles", false)) else "; shots pass"]


static func _scenery_name(path: String) -> String:
	var stem := path.get_file().get_basename().trim_prefix("syn_")
	var parts := stem.split("_")
	if parts.size() > 1 and parts[-1].is_valid_int():
		parts.remove_at(parts.size() - 1)
	var bare := "_".join(parts)
	if SCENERY_NAMES.has(bare):
		return SCENERY_NAMES[bare]
	if SCENERY_NAMES.has(parts[0]):
		return SCENERY_NAMES[parts[0]]
	return bare.replace("_", " ").capitalize()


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
		&"door":
			Rooms.go_in(view, rec["kind"])
		&"keeper":
			if rec["kind"] == &"keeper_tavern":
				view.hud.say("Sit with someone: they are looking for work.")
			else:
				view._screens.open_shop(rec["node"], Rooms.SMITH_STOCK if rec["kind"] == &"keeper_smithy" else [], true)
		&"hire":
			if await director.hire(rec["offer"]):
				_remove(rec)
				reload_after = true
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
		&"scene_use":
			if await _use_scene_prop(rec):
				_set_loc_flag(StringName("used_%s" % rec["use_kind"]))
				_remove(rec)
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


## The prop gives what its USE_LINES says. Returns false when nothing was spent (nobody needed it, or the party walked away).
func _use_scene_prop(rec: Dictionary) -> bool:
	var depth: int = view.loc.depth
	var dc := Checks.dc_for(depth)
	match rec["use_kind"]:
		&"search":
			var outcome := await _try_check("Abandoned Load", "Someone left this in a hurry. It might be worth going through.", [&"wis"], dc)
			if outcome < 0:
				return false
			if outcome == 0:
				await director._notice("Abandoned Load", "Rags and rot. Whoever was here took what mattered.", "Nothing")
				return true
			var got := ""
			if RunState.rng.randf() < Tune.SEARCH_ITEM_CHANCE:
				var item = Loot.roll_item(RunState.rng, depth, 0)
				if item != null and RunState.give(null, item):
					got = item.display_name
			if got == "":
				var gold := roundi(float(RunState.rng.randi_range(Tune.SEARCH_GOLD_MIN, Tune.SEARCH_GOLD_MAX)) * (1.0 + BoardTune.GOLD_DEPTH_SCALE * float(depth)))
				RunState.gold += gold
				got = "+%d gold" % gold
			await director._notice("Abandoned Load", "Under the top layer, something worth carrying.", got)
		&"well":
			var potion: Item = load("res://data/items/healing_draught.tres")
			if not RunState.give(null, potion.instance()):
				await director._notice("Well", "A stoppered bottle hangs on the rope, and your packs have no room for it.", "Nothing taken")
				return false
			await director._notice("Well", "A stoppered bottle hangs on the rope, cold from the water.", "+1 %s" % potion.display_name)
		&"warm":
			var healed := 0
			for m in RunState.field_party():
				if m.current_hp > 0:
					healed += Checks.heal(m, Tune.WARM_HEAL)
			if healed == 0:
				await director._notice("Fire", "The embers still give heat, but nobody needs it.", "Nothing spent")
				return false
			await director._notice("Fire", "The embers still give heat. The party sits a while.", "+%d HP in all" % healed)
		&"rack":
			var outcome := await _try_check("Weapon Rack", "Most of it is rust. One piece is held fast, and might be worth the effort.", [&"str", &"dex"], dc)
			if outcome < 0:
				return false
			if outcome == 0:
				await director._notice("Weapon Rack", "It comes apart in the hand.", "Nothing")
				return true
			var item = Loot.roll_item(RunState.rng, depth, 0)
			var took: bool = item != null and RunState.give(null, item)
			await director._notice("Weapon Rack", "It comes free, and it is still good." if took else "It comes free, but the bag is full.", item.display_name if took else "Nothing taken")
	return true


## Who tries, with each member's better stat of `stats`: 1 passed, 0 failed, -1 nobody tried.
func _try_check(title: String, text: String, stats: Array, dc: int) -> int:
	var opts: Array = []
	var stat_of := {}
	for m in RunState.field_party():
		if m.current_hp <= 0:
			continue
		var best: StringName = stats[0]
		for st: StringName in stats:
			if Checks.mod(m, st) > Checks.mod(m, best):
				best = st
		var id := StringName(str(RunState.party.find(m)))
		stat_of[id] = best
		opts.append({"id": id, "label": "%s  %s" % [m.unit_data.display_name, Checks.chance_text(m, best, dc)]})
	opts.append({"id": &"leave", "label": "Leave it"})
	var pick: StringName = await director._choose(title, text, "DC %d" % dc, opts)
	if pick == &"leave":
		return -1
	var who = RunState.party[int(String(pick))]
	var r := Checks.roll_pick(who, stat_of[pick], dc, RunState.rng)
	card.tumble(20, director._roll_line(r, stat_of[pick], dc))
	await card.tumble_done
	await get_tree().create_timer(0.6).timeout
	return 1 if r["pass"] else 0


# --- Traps (12.3) ---------------------------------------------------------------------------------------------------------

## After the party moved: a passive WIS check for each unchecked hidden plate in range (once per visit), and a plate stepped on fires.
func after_step() -> void:
	Rooms.step(view)
	if view.mode != view.Mode.EXPLORE:
		return
	# Walking up to a door names the place (the village's signage in words).
	var lead = view.units[view.trail.leader]
	for rec in props:
		if rec["action"] == &"door" and (rec["use"] as Array).has(lead.cell):
			view.hud.say(Rooms.LINES[rec["kind"]])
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
	for m in RunState.field_party():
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
	for r in Checks.roll_all(RunState.field_party(), &"dex", dc, RunState.rng):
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


## A swap with the bench: rebuild so the right people stand on the map.
func on_party_changed() -> void:
	reload_after = true


func on_lock_opened(_lock_id: int) -> void:
	reload_after = true


func on_passage_opened(_e) -> void:
	reload_after = true


func on_hidden_found(_e) -> void:
	reload_after = true
