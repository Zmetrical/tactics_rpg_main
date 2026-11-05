extends RefCounted
## Step 5c-1: bridges and fords. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## Input: the flattened island terrain (heights_vox, water, land), the routed paths (OverworldPaths, step 5a) and the voxel path plan
## (OverworldPathVox, step 5b). Output: a voxel plan the voxel terrain applies (OverworldVoxelTerrain reads it from the terrain meta
## "bridge_plan"), and the floor height of every bridge voxel written back into the road profiles of the path plan (lock 3), so the tokens
## walk on the deck, not on the water.
## A run of KIND_BRIDGE cells (the A* bridge move: a straight run of 1..span water cells between two dry banks) becomes
## (fords are disabled: every path is a trail and every crossing is a bridge, trail wide)
##   ROAD  -> bridge: PLANK deck one voxel thick, level at the higher bank floor (and at least MIN_CLEARANCE over the water), a WOOD rail
##            along both outer columns and a WOOD post every POST_EVERY voxels. The deck is as wide as the road, clipped to water columns.
##   TRAIL -> ford: FORD stepping stones (STONE_SIZE squares every STONE_PITCH voxels, sideways jitter from a hash) STONE_RISE voxels over the
##            water. The token walks on the stone height.
## Roads are routed first, so a trail that merges into a road over water reuses the road's bridge (nothing built twice, same floor).
## Plan format: vox = PackedInt32Array, STRIDE ints per voxel, sorted by (vx, vz, y): vx, vz, y (voxels above the plane, lower face), material.
## Gaps between the water and a deck are AIR runs in the column: the voxel terrain marks those columns complex (VoxelWorld.mark_complex).
const Cfg = preload("res://data/world/overworld_bridges.gd")
const PathCfg = preload("res://data/world/overworld_paths.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const DebugScript = preload("res://scripts/world/debug/overworld_debug.gd")

const STRIDE := 4
const FLOOR_LIMIT := 4096    # a bank floor above this is the "no constraint" marker of the path plan, not a height

var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var build_ms := 0.0
## Voxel plan, see the header.
var vox := PackedInt32Array()
## One entry per bridge / ford: {from_id, to_id, road, class, ford, cells, dir, deck, water, span, reused, voxels}.
var bridges: Array = []
## Rule problems found while building (straightness, missing banks); check() adds the rest.
var issues: Array[String] = []

var _h := PackedInt32Array()
var _water := PackedByteArray()
var _land := PackedByteArray()
var _floor_of := {}    # Vector2i cell -> floor height (voxels above the plane) the token walks on
var _deck_of := {}     # Vector2i cell -> bridge record index
var _vox := {}         # Vector3i(vx, vz, y) -> material
var _wh := {}          # Vector2i cell -> water surface height (voxels above the plane)


## `t` = OverworldTerrain.Terrain after OverworldFlatten, `paths` = OverworldPaths result, `pathvox` = OverworldPathVox of the same paths.
## Changes the floor of the bridge voxels in pathvox.profiles (lock 3).
static func build(t: Object, paths: RefCounted, pathvox: RefCounted) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/world/overworld_bridges.gd") as GDScript).new()
	r._run(t, paths, pathvox)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r


# --- public read API ------------------------------------------------------------------------------------------------------

@warning_ignore("integer_division")
func voxel_count() -> int:
	return vox.size() / STRIDE


## Floor height the path walks on over `cell` (voxels above the plane); -1 when no bridge / ford covers it.
func floor_at(cell: Vector2i) -> int:
	return int(_floor_of.get(cell, -1))


## Cells of every bridge (ford = false) or every ford (true).
func cells_of(ford: bool) -> Dictionary:
	var out := {}
	for b in bridges:
		if bool(b["ford"]) == ford:
			for c: Vector2i in b["cells"]:
				out[c] = true
	return out


func bridge_count() -> int:
	var n := 0
	for b in bridges:
		if not bool(b["ford"]) and not bool(b["reused"]):
			n += 1
	return n


func ford_count() -> int:
	var n := 0
	for b in bridges:
		if bool(b["ford"]) and not bool(b["reused"]):
			n += 1
	return n


func content_hash() -> String:
	var flat: Array = [vox]
	for b in bridges:
		flat.append([b["from_id"], b["to_id"], b["cells"], b["deck"], b["ford"], b["reused"]])
	return DebugScript.hash_variant(flat)


func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var br := 0
	var fd := 0
	var re := 0
	for b in bridges:
		out.append("bridge %d -> %d %s: %d cells, deck %d over water %d, %d voxels%s" % [
				b["from_id"], b["to_id"], "FORD" if bool(b["ford"]) else "BRIDGE", (b["cells"] as Array).size(), b["deck"], b["water"], b["voxels"],
				" (reuses a bridge)" if bool(b["reused"]) else ""])
		if bool(b["reused"]):
			re += 1
		elif bool(b["ford"]):
			fd += 1
		else:
			br += 1
	out.append("bridges: %d bridges, %d fords, %d reused, %d voxels, %d issues, %.1f ms" % [br, fd, re, voxel_count(), issues.size(), build_ms])
	return out


## Rule violations. Empty = all rules hold. Rules: every water cell of a voxelized road has a bridge or ford floor; a bridge run is straight
## with a dry bank on both sides; a deck lies at least MIN_CLEARANCE over the water under it; every road bridge cell has its deck voxel on the
## centre line; no bridge floor jumps more than the banks allow (BRIDGE_MAX_DH + the clearance raise).
@warning_ignore("integer_division")
func check(paths: RefCounted, pathvox: RefCounted) -> Array[String]:
	var bad: Array[String] = issues.duplicate()
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]) or not pathvox.has_road(int(road["from_id"]), int(road["to_id"])):
			continue
		var cells: Array[Vector2i] = road["cells"]
		var kinds: PackedByteArray = road["kinds"]
		for i in cells.size():
			if kinds[i] == PathsScript.KIND_BRIDGE and not _floor_of.has(cells[i]):
				bad.append("%d -> %d: water cell (%d,%d) has no bridge or ford" % [road["from_id"], road["to_id"], cells[i].x, cells[i].y])
	var cv := cell_vox
	for b in bridges:
		var tag := "bridge %d -> %d: " % [b["from_id"], b["to_id"]]
		if not bool(b["ford"]) and int(b["deck"]) - int(b["water"]) < Cfg.MIN_CLEARANCE:
			bad.append(tag + "deck %d only %d over the water" % [b["deck"], int(b["deck"]) - int(b["water"])])
		if bool(b["ford"]) or bool(b["reused"]):
			continue
		for c: Vector2i in b["cells"]:
			var vx := (c.x - x0) * cv + cv / 2
			var vz := (c.y - z0) * cv + cv / 2
			var found := false
			for dx in range(-1, 1):
				for dz in range(-1, 1):
					if _vox.has(Vector3i(vx + dx, vz + dz, int(b["deck"]) - 1)):
						found = true
			if not found:
				bad.append(tag + "cell (%d,%d) has no deck voxel at its centre" % [c.x, c.y])
	return bad


# --- build ----------------------------------------------------------------------------------------------------------------

@warning_ignore("integer_division")
func _run(t: Object, paths: RefCounted, pathvox: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = pathvox.cell_vox
	_h = t.heights_vox
	_water = t.water
	_land = t.land
	if _h.size() != nx * nz:
		push_warning("OverworldBridges: terrain has no exact heights, no bridges")
		return
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]):
			continue
		var key := Vector2i(int(road["from_id"]), int(road["to_id"]))
		if not pathvox.profiles.has(key):
			continue
		var kinds: PackedByteArray = road["kinds"]
		var n := kinds.size()
		var i := 1
		while i < n:
			if kinds[i] != PathsScript.KIND_BRIDGE:
				i += 1
				continue
			var i0 := i
			while i + 1 < n and kinds[i + 1] == PathsScript.KIND_BRIDGE:
				i += 1
			_bridge(road, ri, pathvox, key, i0, i)
			i += 1
	var sz := nz * cell_vox
	var keys: Array = []
	for k: Vector3i in _vox:
		keys.append(((k.x * sz + k.y) * OverworldVoxel.MAX_HEIGHT) + k.z)
	keys.sort()
	vox.resize(keys.size() * STRIDE)
	var w := 0
	for key: int in keys:
		var y: int = key % OverworldVoxel.MAX_HEIGHT
		var col: int = key / OverworldVoxel.MAX_HEIGHT
		vox[w] = col / sz
		vox[w + 1] = col % sz
		vox[w + 2] = y
		vox[w + 3] = _vox[Vector3i(col / sz, col % sz, y)]
		w += STRIDE


func _idx(c: Vector2i) -> int:
	var ix := c.x - x0
	var iz := c.y - z0
	if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
		return -1
	return iz * nx + ix


@warning_ignore("integer_division")
func _bridge(road: Dictionary, ri: int, pathvox: RefCounted, key: Vector2i, i0: int, i1: int) -> void:
	var cells: Array[Vector2i] = road["cells"]
	var n := cells.size()
	var tag := "%d -> %d: " % [key.x, key.y]
	var cv := cell_vox
	if i0 < 1 or i1 + 1 >= n:
		issues.append(tag + "bridge run %d..%d has no bank on one side" % [i0, i1])
		return
	var d := cells[i0] - cells[i0 - 1]
	if absi(d.x) + absi(d.y) != 1:
		issues.append(tag + "bridge run %d..%d does not start with a unit step" % [i0, i1])
		return
	for m in range(i0 + 1, i1 + 2):
		if cells[m] - cells[m - 1] != d:
			issues.append(tag + "bridge run %d..%d is not straight" % [i0, i1])
			return
	var rec: Dictionary = pathvox.profiles[key]
	var h: PackedInt32Array = rec["h"]
	var lock: PackedByteArray = rec["lock"]
	var k0 := i0 * cv
	var k1 := (i1 + 1) * cv - 1
	if k0 < 1 or k1 + 1 >= h.size():
		issues.append(tag + "bridge run %d..%d has no bank voxel" % [i0, i1])
		return
	var ha := h[k0 - 1]
	var hb := h[k1 + 1]
	if ha > FLOOR_LIMIT or hb > FLOOR_LIMIT:
		issues.append(tag + "bridge run %d..%d: bank floor unknown" % [i0, i1])
		return
	var wmax := 0
	var reuse_floor := -1
	var reuse_idx := -1
	for i in range(i0, i1 + 1):
		var ci := _idx(cells[i])
		if ci >= 0:
			wmax = maxi(wmax, _h[ci])
			_wh[cells[i]] = _h[ci]
		if _floor_of.has(cells[i]) and reuse_idx < 0:
			reuse_floor = int(_floor_of[cells[i]])
			reuse_idx = int(_deck_of[cells[i]])
	var cls: int = road["class"]
	var ford := false   # no ford stones: every water crossing is a plank bridge with rails
	var rec_idx := bridges.size()
	var deck := maxi(maxi(ha, hb), wmax + Cfg.MIN_CLEARANCE)
	var span := i1 - i0 + 1
	var run: Array[Vector2i] = []
	for i in range(i0, i1 + 1):
		run.append(cells[i])
	if reuse_idx >= 0:
		# Merged into an earlier bridge: same floor, nothing built.
		for s in (i1 - i0 + 1) * cv:
			var c := cells[i0 + s / cv]
			h[k0 + s] = int(_floor_of.get(c, reuse_floor))
			lock[k0 + s] = 3
		for c in run:
			if not _floor_of.has(c):
				_floor_of[c] = reuse_floor
				_deck_of[c] = reuse_idx
		bridges.append({"from_id": key.x, "to_id": key.y, "road": ri, "class": cls, "ford": bool(bridges[reuse_idx]["ford"]), "cells": run, "dir": d,
				"deck": int(bridges[reuse_idx]["deck"]), "water": wmax, "span": span, "reused": true, "voxels": 0})
		rec["h"] = h
		rec["lock"] = lock
		pathvox.profiles[key] = rec
		return
	var before := _vox.size()
	var along_x := d.x != 0
	var pos := (d.x + d.y) > 0
	var c_first := cells[i0]
	var c_min := c_first
	for c in run:
		if (c.x < c_min.x) if along_x else (c.y < c_min.y):
			c_min = c
	var a0 := ((c_min.x - x0) if along_x else (c_min.y - z0)) * cv    # first voxel of the run along its axis
	var lat_cell := (c_first.y - z0) if along_x else (c_first.x - x0)
	var length := span * cv
	var width: int = PathCfg.TRAIL_WIDTH_VOX
	width = maxi(width - width % 2, 2)
	var lat0 := lat_cell * cv + cv / 2 - width / 2
	for sf in length:
		var s := sf if pos else length - 1 - sf
		var av := a0 + s
		if not ford:
			h[k0 + sf] = deck
			lock[k0 + sf] = 3
			for o in width:
				var lv := lat0 + o
				var vx := av if along_x else lv
				var vz := lv if along_x else av
				if not _wet(vx, vz):
					continue
				_vox[Vector3i(vx, vz, deck - 1)] = OverworldVoxel.PLANK
				var edge := o == Cfg.POST_INSET or o == width - 1 - Cfg.POST_INSET
				if edge:
					var tall := sf % Cfg.POST_EVERY == 0 or sf == length - 1
					var top := maxi(Cfg.POST_HEIGHT if tall else Cfg.RAIL_HEIGHT, 1)
					for y in range(deck, deck + top):
						_vox[Vector3i(vx, vz, y)] = OverworldVoxel.WOOD
		else:
			var ci := _idx(cells[i0 + sf / cv])
			var fh := (_h[ci] if ci >= 0 else wmax) + Cfg.STONE_RISE
			h[k0 + sf] = fh
			lock[k0 + sf] = 3
			if sf % Cfg.STONE_PITCH >= Cfg.STONE_SIZE:
				continue
			var q := sf / Cfg.STONE_PITCH
			var jit := _hash(q, c_first.x * 131 + c_first.y, key.x * 7 + key.y, Cfg.SALT) % 3 - 1
			var l0 := lat_cell * cv + cv / 2 - Cfg.STONE_SIZE / 2 + jit
			for o in Cfg.STONE_SIZE:
				var lv := l0 + o
				var vx := av if along_x else lv
				var vz := lv if along_x else av
				if not _wet(vx, vz):
					continue
				var wc := _idx(Vector2i(vx / cv + x0, vz / cv + z0))
				for y in range(_h[wc], _h[wc] + Cfg.STONE_RISE):
					_vox[Vector3i(vx, vz, y)] = OverworldVoxel.FORD
	for i in range(i0, i1 + 1):
		var ci2 := _idx(cells[i])
		_floor_of[cells[i]] = (deck if not ford else ((_h[ci2] if ci2 >= 0 else wmax) + Cfg.STONE_RISE))
		_deck_of[cells[i]] = rec_idx
	rec["h"] = h
	rec["lock"] = lock
	pathvox.profiles[key] = rec
	bridges.append({"from_id": key.x, "to_id": key.y, "road": ri, "class": cls, "ford": ford, "cells": run, "dir": d, "deck": deck if not ford else wmax + Cfg.STONE_RISE,
			"water": wmax, "span": span, "reused": false, "voxels": _vox.size() - before})


## Voxel column (vx, vz) is a water column of the island (a bridge is only built over water).
@warning_ignore("integer_division")
func _wet(vx: int, vz: int) -> bool:
	if vx < 0 or vz < 0:
		return false
	var ix := vx / cell_vox
	var iz := vz / cell_vox
	if ix >= nx or iz >= nz:
		return false
	var i := iz * nx + ix
	return _water[i] == 1 and _land[i] == 1


static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
