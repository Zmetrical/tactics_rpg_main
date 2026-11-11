extends RefCounted
## The ground of one fight: the surface on each tile, burning props, and every reaction. Pure logic like Grid, no nodes:
## Battle owns one and a view draws it. docs/decisions/combat/2026-11-02-living-battlefield-design.md.
## Surfaces don't care whose side you are on. Fire does not spread on bare ground, only through oil, brambles and props.

const ROUND_TICKS := 10        # a "round" on the charge timeline: about one unit's turn at SPD 10
const FOREVER := -1
## Surface -> how long it lasts, in rounds.
const LASTS := {&"water": 3, &"oil": 4, &"fire": 2, &"ice": 2, &"smoke": 2, &"brambles": 3, &"rubble": FOREVER,
		# The Windwalker's channeled surfaces: a channel sets their real ticks (Battle._start_channel).
		&"thick_smoke": 2, &"thermal": 2, &"wind_wall": 2, &"light": 2, &"grove": 2, &"stone": 2, &"raised": 2, &"tremor": 2, &"worked": FOREVER, &"knock": 2, &"tunnel": 2, &"shove": 2}
## Surfaces that cost one more movement to step on.
const SLOW: Array[StringName] = [&"oil", &"ice", &"rubble"]
## Material -> rounds a prop burns before it is destroyed. Stone is absent: it doesn't burn.
const BURNS := {&"wood": 2, &"cloth": 1, &"living": 3}
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Scene name words -> material, first match wins. Unlisted props don't burn.
const MATERIAL_WORDS := [
	[&"cloth", ["tent", "hay", "sack", "banner", "market_stall", "crop"]],
	[&"living", ["tree", "bush", "hedge", "fern", "meadow"]],
	[&"wood", ["palisade", "cart", "fence", "hut", "crate", "barrel", "log", "sign", "ballista", "catapult", "cage", "bridge_wood", "boat"]],
]

var grid
var tiles := {}      # cell -> {id, ticks} (ticks FOREVER = until the fight ends)
var props := {}      # prop id -> {material, cells, burning (ticks left, 0 = not burning)}
var revision := 0    # goes up on every change; Battle's reach cache reads it

func _init(p_grid) -> void:
	grid = p_grid

static func material_of(scene_path: String) -> StringName:
	var stem := scene_path.get_file().to_lower()
	for row: Array in MATERIAL_WORDS:
		for word: String in row[1]:
			if stem.contains(word):
				return row[0]
	return &""

## Grid prop records (MapLoader) -> burnable props. Props on walls or without aimable tiles frame the diorama, so they never burn.
func register_props(records: Array) -> void:
	for rec: Dictionary in records:
		var material := material_of(String(rec.get("scene_path", "")))
		if material == &"" or not bool(rec.get("targetable", true)) or (rec["cells"] as Array).is_empty():
			continue
		var on_rim := false
		for c: Vector2i in rec["cells"]:
			if grid.walls.has(c) or not grid.has_tile(c):
				on_rim = true
		if not on_rim:
			props[int(rec["id"])] = {"material": material, "cells": rec["cells"], "burning": 0}

func surface_at(cell: Vector2i) -> StringName:
	return tiles[cell]["id"] if tiles.has(cell) else &""

## Whole rounds left, FOREVER for rubble, 0 for bare ground.
func rounds_left(cell: Vector2i) -> int:
	if not tiles.has(cell):
		return 0
	var ticks: int = tiles[cell]["ticks"]
	return FOREVER if ticks == FOREVER else ceili(float(ticks) / ROUND_TICKS)

## Cell -> extra movement, for Grid.reach.
func move_costs() -> Dictionary:
	var out := {}
	for c: Vector2i in tiles:
		if SLOW.has(tiles[c]["id"]):
			out[c] = 1
	return out

## Every tile joined to `cell` through the same surface.
func connected(cell: Vector2i, id: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if surface_at(cell) != id:
		return out
	var seen := {cell: true}
	var queue: Array[Vector2i] = [cell]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		out.append(c)
		for d in DIRS:
			var n: Vector2i = c + d
			if not seen.has(n) and surface_at(n) == id:
				seen[n] = true
				queue.append(n)
	return out

## One element landing on tiles. `wind_dir` pushes fire for &"wind". Elements: fire, water, cold, oil, brambles, rubble, smoke, wind, lightning.
func apply(element: StringName, cells: Array, wind_dir := Vector2i.ZERO) -> void:
	if element == &"lightning":
		return   # it damages through connected water (Battle.victims_at) and leaves nothing
	for c: Vector2i in cells:
		if grid.has_tile(c) and not grid.walls.has(c):
			_land(element, c, wind_dir)
	revision += 1

func _land(element: StringName, c: Vector2i, wind_dir: Vector2i) -> void:
	var here := surface_at(c)
	match element:
		&"fire":
			_ignite(c)
		&"water":
			if here == &"fire":
				_put(c, &"smoke")
			elif here != &"ice":
				_put(c, &"water")
		&"cold":
			if here == &"water":
				_put(c, &"ice")
		&"oil":
			if here == &"fire":
				_ignite(c)
			else:
				_put(c, &"oil")
		&"brambles":
			if here != &"fire":
				_put(c, &"brambles")
		&"wind":
			if here == &"smoke":
				tiles.erase(c)
			elif here == &"fire" and wind_dir != Vector2i.ZERO:
				tiles.erase(c)
				var to: Vector2i = c + wind_dir
				if grid.has_tile(to) and not grid.walls.has(to):
					_ignite(to)
		_:
			_put(c, element)

func _ignite(c: Vector2i) -> void:
	match surface_at(c):
		&"oil":
			_burn_through(c, &"oil")
		&"brambles":
			_burn_through(c, &"brambles")
		&"water":
			_put(c, &"smoke")
		&"ice":
			_put(c, &"water")
		&"rubble":
			pass
		_:
			_set_fire(c)

func _burn_through(c: Vector2i, id: StringName) -> void:
	for t in connected(c, id):
		_set_fire(t)

func _set_fire(c: Vector2i) -> void:
	_put(c, &"fire")
	var near: Array[Vector2i] = [c]
	for d in DIRS:
		near.append(c + d)
	for id: int in props:
		for n in near:
			if (props[id]["cells"] as Array).has(n):
				ignite_prop(id)
				break

func _put(c: Vector2i, id: StringName) -> void:
	var rounds: int = LASTS[id]
	tiles[c] = {"id": id, "ticks": FOREVER if rounds == FOREVER else rounds * ROUND_TICKS}

func ignite_prop(id: int) -> void:
	var p: Dictionary = props[id]
	if int(p["burning"]) > 0 or not BURNS.has(p["material"]):
		return
	p["burning"] = int(BURNS[p["material"]]) * ROUND_TICKS
	revision += 1
	if p["material"] == &"cloth":   # cloth lights the tiles around it
		for c: Vector2i in p["cells"]:
			for d in DIRS:
				var n: Vector2i = c + d
				if grid.is_walkable(n) and surface_at(n) != &"fire":
					_ignite(n)

func is_burning(id: int) -> bool:
	return props.has(id) and int(props[id]["burning"]) > 0

## Cells of every burning prop, for drawing.
func burning_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for id: int in props:
		if int(props[id]["burning"]) > 0:
			out.append_array(props[id]["cells"])
	return out

## Removes a prop now (burnt out, or toppled): paths and lines of fire open. Returns its cells.
func destroy_prop(id: int) -> Array:
	var cells: Array = props[id]["cells"] if props.has(id) else []
	props.erase(id)
	grid.remove_prop(id)
	revision += 1
	return cells

## One tick of the charge timeline. Returns the cells of props that burnt out, one array per prop.
func tick() -> Array:
	var gone: Array = []
	for c: Vector2i in tiles.keys():
		var ticks: int = tiles[c]["ticks"]
		if ticks == FOREVER:
			continue
		if ticks <= 1:
			tiles.erase(c)
			revision += 1
		else:
			tiles[c]["ticks"] = ticks - 1
	for id: int in props.keys():
		var left: int = props[id]["burning"]
		if left <= 0:
			continue
		props[id]["burning"] = left - 1
		if left == 1:
			gone.append(destroy_prop(id))
	return gone
