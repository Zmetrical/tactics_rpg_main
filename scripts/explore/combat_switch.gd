extends RefCounted
## E4 combat rules for exploration (docs/exploration/exploration_mode.md 10): which rooms hold a camp, the camp's encounter, aggro (radius +
## line of sight), the deployment zone, fleeing, the EXP source. Static, pure (Grid + data in, answers out); the exploration view
## owns the modes, the units and the battle view.
const Grid = preload("res://scripts/battle/grid.gd")
const BiomeData = preload("res://scripts/battle/biome_data.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Tune = preload("res://data/run/explore_tuning.gd")
const RunMapScript = preload("res://scripts/world/run_map.gd")

## Room types (explore_world.gd room_type) that hold a camp, -> Progression EXP source.
const CAMP_SOURCE := {"battle": &"battle", "elite": &"elite", "miniboss": &"miniboss", "keep": &"boss",
		"barbican": &"elite", "hall": &"elite", "chapel": &"elite", "arcade": &"elite", "watch": &"elite", "bastion": &"elite"}
## Fights you cannot flee (D17).
const NO_FLEE: Array[String] = ["elite", "miniboss", "keep", "barbican", "hall", "chapel", "arcade", "watch", "bastion"]


## {node, enc (EncounterBuilder.build), biome (scaled BiomeData)} for a room whose camp still stands, {} otherwise.
static func camp_of(l, g, board, rng: RandomNumberGenerator) -> Dictionary:
	if l.kind != &"room" or not CAMP_SOURCE.has(l.room_type) or l.room_node < 0:
		return {}
	if board.is_cleared(l.room_node):
		return {}
	var node = g.nodes[l.room_node]
	if CAMP_SOURCE[l.room_type] == &"boss":
		node.abyss = board.abyss()
	var enc: Dictionary = EncounterBuilder.build(node, rng)
	var base: BiomeData = load("res://data/biomes/%s.tres" % l.biome)
	return {"node": node, "enc": enc, "biome": EncounterBuilder.scaled_biome(base, enc["enemy_scale"])}


## A random encounter on road square `l` (11): the board's AMBUSH fight (small group, the square's depth and roster biome).
## {node (transient MapNode for the spoils screen), enc, biome}.
static func random_encounter(l, rng: RandomNumberGenerator) -> Dictionary:
	var n := RunMapScript.MapNode.new()
	n.type = RunMapScript.NodeType.BATTLE
	n.board_depth = l.depth
	n.biome = l.biome
	n.area_kind = &"ambush"
	var enc: Dictionary = EncounterBuilder.build(n, rng)
	var base: BiomeData = load("res://data/biomes/%s.tres" % l.biome)
	return {"node": n, "enc": enc, "biome": EncounterBuilder.scaled_biome(base, enc["enemy_scale"])}


## Line of sight between two cells: no wall or projectile-blocking prop strictly between them (holes do not block).
static func sees(grid: Grid, a: Vector2i, b: Vector2i) -> bool:
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in range(1, n):
		var t := float(i) / float(n)
		var c := Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t)))
		if c == a or c == b:
			continue
		if grid.walls.has(c) or grid.solid.has(c):
			return false
	return true


## The first party unit a living camp enemy spots (within AGGRO_RADIUS, line of sight), or null.
static func spotted(grid: Grid, enemies: Array, party: Array):
	for e in enemies:
		if not e.is_alive():
			continue
		for p in party:
			if Grid.distance(e.cell, p.cell) <= Tune.AGGRO_RADIUS and sees(grid, e.cell, p.cell):
				return p
	return null


## Cells a party member may be placed on before the fight (10.3): walkable, within `radius` of a party cell (or a Deploy marker),
## at least DEPLOY_ENEMY_GAP from every enemy, not an exit strip.
static func deploy_zone(grid: Grid, party_cells: Array, enemy_cells: Array, extra: Array, exit_cells: Dictionary, radius: int) -> Dictionary:
	var zone := {}
	var seeds: Array = party_cells + extra
	for s: Vector2i in seeds:
		for dz in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				var c := s + Vector2i(dx, dz)
				if absi(dx) + absi(dz) > radius or not grid.is_walkable(c) or exit_cells.has(c):
					continue
				var near_enemy := false
				for e: Vector2i in enemy_cells:
					if Grid.distance(c, e) < Tune.DEPLOY_ENEMY_GAP:
						near_enemy = true
						break
				if not near_enemy:
					zone[c] = true
	for c: Vector2i in party_cells:
		zone[c] = true
	return zone


## The neighbour whose exit (strip + its entry cells) holds every living party unit, -1 when they are not all on one exit (D17).
static func flee_target(party: Array, exit_cells_by_to: Dictionary) -> int:
	for to: int in exit_cells_by_to:
		var cells: Dictionary = exit_cells_by_to[to]
		var all_on := true
		var any := false
		for p in party:
			if not p.is_alive():
				continue
			any = true
			if not cells.has(p.cell):
				all_on = false
				break
		if any and all_on:
			return to
	return -1
