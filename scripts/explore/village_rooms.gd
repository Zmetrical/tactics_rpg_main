extends RefCounted
## The village's tavern, shop and smithy (docs/decisions/exploration/2026-11-27-village-signs-interiors.md). A door drops the
## village away and builds the trade's room in its place; the room's other door brings the village back.
## shortcut: runs only in the scene preview's explore test (the room is swapped through its "test_scene"); wiring into the real
## run's shop and village rooms waits for the owner's approval of the sample.
const Item = preload("res://scripts/inventory/item.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")

const ROOMS := "res://scenes/explore/showcase/interior_%s_%d.tscn"
const LAYOUTS := 2
const LOWER_FLOOR := 2
const UPPER_FLOOR := 6
const TOP_OF_STAIR := 5
## The doormat: a room's three front tiles. Stepping on one leaves for the village.
const EXIT_CELLS: Array[Vector2i] = [Vector2i(4, 8), Vector2i(5, 8), Vector2i(6, 8)]
const DOOR_CELLS: Array[Vector2i] = [Vector2i(5, 7), Vector2i(4, 7), Vector2i(6, 7), Vector2i(5, 6), Vector2i(4, 6)]
const LINES := {
	&"door_tavern": "The Millrace Tavern. Press F to go in.", &"door_shop": "Miller's Goods. Press F to go in.",
	&"door_smithy": "The Millyard Forge. Press F to go in.",
	&"keeper_tavern": "The innkeeper.", &"keeper_shop": "The shopkeeper: buy and sell.", &"keeper_smithy": "The smith: weapons and armour.",
	&"seat": "Someone looking for work.",
	&"seat_up": "Someone looking for work.",
}
## Who may stand behind a counter; one is picked per village and trade, so it is the same face on every visit.
const KEEPERS := {
	&"keeper_tavern": ["acolyte", "deserter", "hedge_mage"], &"keeper_shop": ["hedge_mage", "war_priest", "acolyte"],
	&"keeper_smithy": ["fighter", "knight", "deserter"],
}
const SMITH_STOCK := [Item.Category.WEAPONS, Item.Category.ARMOR, Item.Category.WEAPON_LINE]


static func roll(loc_id: int, what: String, n: int) -> int:
	return posmod(hash([RunState.seed, loc_id, what]), n)


static func go_in(view, door: StringName) -> void:
	if not (view.preview and RunState.has_meta(&"test_scene")):
		view.hud.say("The door is shut.")
		return
	view.store_positions()
	RunState.set_meta(&"village_back", {"scene": RunState.get_meta(&"test_scene"), "cells": RunState.explore.member_cells.duplicate()})
	var trade := String(door).trim_prefix("door_")
	RunState.set_meta(&"test_scene", ROOMS % [trade, 1 + roll(view.loc.id, trade, LAYOUTS)])
	var cells: Array[Vector2i] = []
	for i in RunState.party.size():
		cells.append(DOOR_CELLS[i % DOOR_CELLS.size()])
	_swap(view, cells)


## Called after each step: the leader on the doormat leaves the room; indoors, the floor in view follows the leader.
static func step(view) -> void:
	var file := String(view.loc.scene_path).get_file()
	var lead = view.units[view.trail.leader]
	if file.begins_with("interior_") and EXIT_CELLS.has(lead.cell):
		view.orders.clear()
		view.mode = view.Mode.TRANSITION
		go_out(view)
		return
	show_floor(view)


## A two-floor room shows one floor: the upper one (every piece named c_up_*, its people and markers) only while the
## leader is at the top of the stair or above. The other floor's people are put away, and the mouse looks through it.
static func show_floor(view) -> void:
	view.floor_skip.clear()
	if view.grid == null or view.units.is_empty() or not view.grid.heights.keys().any(Grid.is_upper) \
			or not String(view.loc.scene_path).get_file().begins_with("interior_"):
		return
	var up: bool = view.grid.height_at(view.units[view.trail.leader].cell) >= TOP_OF_STAIR
	for node: Node in view.stage.active_room.props_root.get_children():
		if node.scene_file_path.contains("/map_c_up_"):
			(node as Node3D).visible = up
	for u in view.units + view.content.people:
		# On the stair (a raised ground tile) you are between the floors, and always seen.
		var between: bool = not Grid.is_upper(u.cell) and view.grid.height_at(u.cell) > LOWER_FLOOR
		view.stage.set_unit_shown(u, between or Grid.is_upper(u.cell) == up)
	for rec: Dictionary in view.content.props:
		if rec.has("floor_cell"):
			(rec["node"] as Node3D).visible = up
	for c: Vector2i in view.grid.heights:
		if (Grid.is_upper(c) and not up) or (not Grid.is_upper(c) and up and view.grid.heights.has(Grid.upper(c))):
			view.floor_skip[c] = true


static func go_out(view) -> void:
	if not RunState.has_meta(&"village_back"):
		view.hud.say("This door leads nowhere here: enter from the village.")
		return
	var back: Dictionary = RunState.get_meta(&"village_back")
	RunState.remove_meta(&"village_back")
	RunState.set_meta(&"test_scene", back["scene"])
	var cells: Array[Vector2i] = []
	cells.assign(back["cells"])
	_swap(view, cells)


static func _swap(view, cells: Array[Vector2i]) -> void:
	RunState.explore.member_cells.assign(cells)
	var split: Array = []
	split.resize(cells.size())
	split.fill(false)
	RunState.explore.split.assign(split)
	view._jump_to.call_deferred()   # after the card that asked has closed: the room (and that card) is rebuilt


## The shop's one deal of this village: an item at a quarter off until it is bought.
static func deal(stock: Array, loc_id: int, key: StringName) -> Item:
	var pool := stock.filter(func(i: Item) -> bool: return i.total_price() >= 4)
	return null if pool.is_empty() else pool[roll(loc_id, String(key), pool.size())]


## A person drawn as a unit sprite on `cell`; they take no part in turns or the party's trail.
static func person(view, unit_file: String, cell: Vector2i):
	var member = RunState.PartyMember.new()
	member.unit_data = load("res://data/units/%s.tres" % unit_file)
	member.equipment = Equipment.new()
	member.current_hp = member.unit_data.max_hp
	member.known_skills = []
	var u = view.BattleView.run_unit(member, cell)
	u.height = view.grid.height_at(cell)
	view.stage.add_unit(u)
	return u
