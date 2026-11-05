extends RefCounted
## Step 4c: flatten the chosen sites. Pure logic (RefCounted), no nodes, no class_name (use preload).
## Input: the island terrain (OverworldTerrain.Terrain, island mode: heights_vox) and the sites of step 4a / 4b (OverworldSites). The
## terrain was generated first and the sites discovered on it; this step only touches the footprint cells and a thin apron.
## Per site: flat height = the lower median of the footprint heights, raised when water lies within the apron reach (water cells sit one
## voxel below the bank, a cut under them would put the river above its bank), never under Cfg.MIN_FLAT. Footprint cells are set to it
## (cut = lowered, fill = raised). Apron: the Cfg.APRON_CELLS ring around the footprint is clamped to flat +- Cfg.APRON_STEP, using the
## ORIGINAL heights, footprints first so a footprint cell is never an apron cell. Water cells are never changed.
## Wall cells: cells cut by more than Cfg.WALL_MIN_CUT. The voxel terrain draws the faces of higher neighbours onto them as stone.
## No-ledge cells: footprint + apron + 1 cell around them, so no ledge strip is carved over a platform or a retaining wall.
## Writes into the terrain (in place): heights_vox, levels (+ meta "levels", meta "max"), flat_region, flat_wall, flat_no_ledge.
## No random numbers: same terrain + sites = same result. Site traits (type, flat height, cut / fill, region kind, mesa, cliff sides) are
## kept per node for the later steps (paths, prefabs); rooms() gives the footprints in the shape of OverworldLayout.rooms.
const Cfg = preload("res://data/world/overworld_flatten.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const DebugScript = preload("res://scripts/world/debug/overworld_debug.gd")

const REGION_NONE := 0
const REGION_FOOT := 1
const REGION_APRON := 2
const NO_KIND := 255


class Rec extends RefCounted:
	var id := 0
	var type_key := ""
	var rect := Rect2i()       # footprint, world cells (same as OverworldSites.Site.rect)
	var median := 0            # lower median of the original footprint heights
	var water_floor := 0       # lowest flat height the nearby water allows (0 = no water near)
	var flat := 0              # chosen flat height, voxels
	var cut_cells := 0
	var fill_cells := 0
	var cut_max := 0           # voxels
	var fill_max := 0          # voxels
	var apron_cells := 0
	var wall_cells := 0        # footprint + apron cells cut by more than Cfg.WALL_MIN_CUT
	var cliff_sides := 0       # 0..4, footprint sides whose outer ring drops by Cfg.CLIFF_DROP or more (original heights)
	var region_kind := NO_KIND # most common Style.REGION_* kind over the footprint
	var on_mesa := false       # more than half of the footprint lies on a mesa


var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var build_ms := 0.0
var seed_used := 0
var recs := {}                          # node id -> Rec
var region := PackedByteArray()         # per cell: REGION_NONE / REGION_FOOT / REGION_APRON
var wall := PackedByteArray()           # per cell: 1 = cut by more than Cfg.WALL_MIN_CUT
var no_ledge := PackedByteArray()       # per cell: 1 = no ledge strip may be carved
var changed := 0                        # cells whose height changed
var dbg := DebugScript.new()
var _orig := PackedInt32Array()         # heights_vox before the step
var _h := PackedInt32Array()            # heights_vox after the step (same array as the terrain's)
var _owner := PackedInt32Array()        # per cell: node id + 2 of the site whose footprint / apron the cell is, 0 = none


## `t` = OverworldTerrain.Terrain (island mode), `sites` = OverworldSites result. Changes `t` in place (see the header).
static func apply(t: Object, sites: RefCounted, p_seed: int) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/world/overworld_flatten.gd") as GDScript).new()
	r.seed_used = p_seed
	r.dbg.stage_begin("flatten")
	r._run(t, sites)
	r.dbg.stage_end("flatten")
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r


# --- public read API ------------------------------------------------------------------------------------------------------

## node id -> Rect2i footprint (world cells), START (-1) included: the shape of OverworldLayout.rooms.
func rooms() -> Dictionary:
	var out := {}
	var ids: Array = recs.keys()
	ids.sort()
	for id in ids:
		out[id] = (recs[id] as Rec).rect
	return out


## Site traits of one node: {type, rect, flat, level, cut_max, fill_max, cut_cells, fill_cells, apron_cells, wall_cells, cliff_sides, region_kind, on_mesa}.
func traits(id: int) -> Dictionary:
	if not recs.has(id):
		return {}
	var r: Rec = recs[id]
	return {"type": r.type_key, "rect": r.rect, "flat": r.flat, "level": (r.flat + 1) >> 1, "cut_max": r.cut_max, "fill_max": r.fill_max,
			"cut_cells": r.cut_cells, "fill_cells": r.fill_cells, "apron_cells": r.apron_cells, "wall_cells": r.wall_cells,
			"cliff_sides": r.cliff_sides, "region_kind": r.region_kind, "on_mesa": r.on_mesa}


func explain_text(id: int) -> String:
	if not recs.has(id):
		return "flatten %d: none" % id
	var r: Rec = recs[id]
	return "flatten %d %s rect(%d,%d %dx%d) flat %d (median %d, water floor %d) cut %d cells max %d, fill %d cells max %d, apron %d, wall %d, cliff sides %d" % [
			id, r.type_key, r.rect.position.x, r.rect.position.y, r.rect.size.x, r.rect.size.y, r.flat, r.median, r.water_floor,
			r.cut_cells, r.cut_max, r.fill_cells, r.fill_max, r.apron_cells, r.wall_cells, r.cliff_sides]


func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array = recs.keys()
	ids.sort()
	for id in ids:
		out.append(explain_text(id))
	out.append("flatten: %d cells changed" % changed)
	return out


func content_hash() -> String:
	var ids: Array = recs.keys()
	ids.sort()
	var flat: Array = []
	for id in ids:
		var r: Rec = recs[id]
		flat.append([id, r.type_key, r.rect, r.median, r.water_floor, r.flat, r.cut_cells, r.fill_cells, r.cut_max, r.fill_max,
				r.apron_cells, r.wall_cells, r.cliff_sides, r.region_kind, r.on_mesa])
	flat.append([changed, _h, region, wall, no_ledge])
	return DebugScript.hash_variant(flat)


## Rule violations re-checked from the terrain arrays. Empty = all rules hold.
@warning_ignore("integer_division")
func check(t: Object) -> Array[String]:
	var bad: Array[String] = []
	var total := nx * nz
	var h: PackedInt32Array = t.heights_vox
	var land: PackedByteArray = t.land
	var water: PackedByteArray = t.water
	var levels: PackedInt32Array = t.levels
	var level_vox := roundi(Stage3D.STEP / OverworldVoxel.VOXEL_SIZE)
	var ids: Array = recs.keys()
	ids.sort()
	for id in ids:
		var r: Rec = recs[id]
		for z in range(r.rect.position.y, r.rect.end.y):
			for x in range(r.rect.position.x, r.rect.end.x):
				var fx := x - x0
				var fz := z - z0
				if fx < 0 or fz < 0 or fx >= nx or fz >= nz or land[fz * nx + fx] == 0:
					bad.append("%d: footprint cell (%d,%d) is not land" % [id, x, z])
					continue
				var fi := fz * nx + fx
				if h[fi] != r.flat:
					bad.append("%d: footprint cell (%d,%d) height %d != flat %d" % [id, x, z, h[fi], r.flat])
				if region[fi] != REGION_FOOT:
					bad.append("%d: footprint cell (%d,%d) not marked" % [id, x, z])
	for i in total:
		var cx := i % nx + x0
		var cz := i / nx + z0
		if region[i] == REGION_NONE and h[i] != _orig[i]:
			bad.append("height changed outside footprint / apron at (%d,%d)" % [cx, cz])
		if water.size() == total and water[i] == 1 and h[i] != _orig[i]:
			bad.append("water cell changed at (%d,%d)" % [cx, cz])
		if region[i] == REGION_APRON:
			var own := _owner[i] - 2
			if not recs.has(own):
				bad.append("apron cell (%d,%d) has no owner" % [cx, cz])
			else:
				var fl: int = (recs[own] as Rec).flat
				var lifted := water.size() == total and _water_floor_at(water, i % nx, i / nx) > 0
				if absi(h[i] - fl) > Cfg.APRON_STEP and not lifted:
					bad.append("apron cell (%d,%d) height %d is more than %d from flat %d" % [cx, cz, h[i], Cfg.APRON_STEP, fl])
		if wall[i] == 1 and _orig[i] - h[i] <= Cfg.WALL_MIN_CUT:
			bad.append("wall cell (%d,%d) was cut only %d" % [cx, cz, _orig[i] - h[i]])
		if wall[i] == 0 and region[i] != REGION_NONE and _orig[i] - h[i] > Cfg.WALL_MIN_CUT:
			bad.append("cut cell (%d,%d) not marked as wall" % [cx, cz])
		if h[i] != _orig[i] and levels[i] != (h[i] + level_vox - 1) / level_vox:
			bad.append("level of (%d,%d) is %d, expected %d" % [cx, cz, levels[i], (h[i] + level_vox - 1) / level_vox])
		if region[i] != REGION_NONE and no_ledge[i] != 1:
			bad.append("no_ledge missing on (%d,%d)" % [cx, cz])
	return bad


# --- build ----------------------------------------------------------------------------------------------------------------

@warning_ignore("integer_division")
func _run(t: Object, sites: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	var total := nx * nz
	var h: PackedInt32Array = t.heights_vox
	var land: PackedByteArray = t.land
	var water: PackedByteArray = t.water
	var wet := water.size() == total
	var kinds: PackedByteArray = t.region_kinds
	var mesas: PackedByteArray = t.mesa_ids
	_orig = h.duplicate()
	region.resize(total)
	region.fill(REGION_NONE)
	wall.resize(total)
	wall.fill(0)
	no_ledge.resize(total)
	no_ledge.fill(0)
	_owner.resize(total)
	_owner.fill(0)
	var ids: Array = sites.sites.keys()
	ids.sort()
	# Pass 1: flat height and footprint, every site. Heights are read from the original array only.
	for id in ids:
		var s = sites.sites[id]
		var rec := Rec.new()
		rec.id = id
		rec.type_key = s.type_key
		rec.rect = s.rect
		recs[id] = rec
		var ix0 := rec.rect.position.x - x0
		var iz0 := rec.rect.position.y - z0
		var vals: Array[int] = []
		var kind_n := {}
		var mesa_n := 0
		for iz in range(iz0, iz0 + rec.rect.size.y):
			for ix in range(ix0, ix0 + rec.rect.size.x):
				if ix < 0 or iz < 0 or ix >= nx or iz >= nz or land[iz * nx + ix] == 0:
					continue
				var i := iz * nx + ix
				vals.append(_orig[i])
				if kinds.size() == total:
					kind_n[kinds[i]] = int(kind_n.get(kinds[i], 0)) + 1
				if mesas.size() == total and mesas[i] > 0:
					mesa_n += 1
		if vals.is_empty():
			push_warning("OverworldFlatten: site %d has no land in its footprint" % id)
			rec.flat = Cfg.MIN_FLAT
			continue
		vals.sort()
		rec.median = vals[(vals.size() - 1) >> 1]
		rec.on_mesa = mesa_n * 2 > vals.size()
		var best := 0
		var ks: Array = kind_n.keys()
		ks.sort()
		for k in ks:
			if int(kind_n[k]) > best:
				best = int(kind_n[k])
				rec.region_kind = int(k)
		var need := 0
		if wet:
			var reach := Cfg.APRON_CELLS + 1
			for iz in range(iz0 - reach, iz0 + rec.rect.size.y + reach):
				for ix in range(ix0 - reach, ix0 + rec.rect.size.x + reach):
					if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
						continue
					if water[iz * nx + ix] == 1:
						need = maxi(need, _orig[iz * nx + ix] + 1)
		rec.water_floor = need
		rec.flat = maxi(maxi(rec.median, need), Cfg.MIN_FLAT)
		rec.cliff_sides = _cliff_sides(rec, land)
		for iz in range(iz0, iz0 + rec.rect.size.y):
			for ix in range(ix0, ix0 + rec.rect.size.x):
				if ix < 0 or iz < 0 or ix >= nx or iz >= nz or land[iz * nx + ix] == 0:
					continue
				var i := iz * nx + ix
				var d := _orig[i] - rec.flat
				if d > 0:
					rec.cut_cells += 1
					rec.cut_max = maxi(rec.cut_max, d)
				elif d < 0:
					rec.fill_cells += 1
					rec.fill_max = maxi(rec.fill_max, -d)
				if d != 0:
					h[i] = rec.flat
					changed += 1
				region[i] = REGION_FOOT
				_owner[i] = id + 2
				if d > Cfg.WALL_MIN_CUT:
					wall[i] = 1
					rec.wall_cells += 1
	# Pass 2: aprons. A cell already claimed (any footprint, an earlier apron) is skipped.
	for id in ids:
		var rec: Rec = recs[id]
		var ring := rec.rect.grow(Cfg.APRON_CELLS)
		for iz in range(ring.position.y - z0, ring.end.y - z0):
			for ix in range(ring.position.x - x0, ring.end.x - x0):
				if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
					continue
				var i := iz * nx + ix
				if region[i] != REGION_NONE or land[i] == 0 or (wet and water[i] == 1):
					continue
				var o := _orig[i]
				var n := clampi(o, rec.flat - Cfg.APRON_STEP, rec.flat + Cfg.APRON_STEP)
				if wet:
					n = maxi(n, _water_floor_at(water, ix, iz))
				region[i] = REGION_APRON
				_owner[i] = id + 2
				rec.apron_cells += 1
				if n != o:
					h[i] = n
					changed += 1
				if o - n > Cfg.WALL_MIN_CUT:
					wall[i] = 1
					rec.wall_cells += 1
	# No-ledge cells: footprint + apron + 1 cell around them.
	for iz in nz:
		for ix in nx:
			if region[iz * nx + ix] == REGION_NONE:
				continue
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					var jx := ix + dx
					var jz := iz + dz
					if jx >= 0 and jz >= 0 and jx < nx and jz < nz:
						no_ledge[jz * nx + jx] = 1
	# Terrain bookkeeping: levels (ceil, tokens never sink), meta, masks for the voxel terrain.
	var levels: PackedInt32Array = t.levels
	var level_vox := roundi(Stage3D.STEP / OverworldVoxel.VOXEL_SIZE)
	var max_level := 0
	for i in total:
		if land[i] == 0:
			continue
		if h[i] != _orig[i]:
			levels[i] = (h[i] + level_vox - 1) / level_vox
		max_level = maxi(max_level, levels[i])
	_h = h
	t.heights_vox = h
	t.levels = levels
	t.set_meta("levels", levels)
	var mx: Vector3 = t.get_meta("max")
	t.set_meta("max", Vector3(mx.x, float(max_level) * Stage3D.STEP, mx.z))
	t.flat_region = region
	t.flat_wall = wall
	t.flat_no_ledge = no_ledge


## Height floor from river cells 4-adjacent to (ix, iz): the bank stays one voxel above the water. 0 = no water beside the cell.
func _water_floor_at(water: PackedByteArray, ix: int, iz: int) -> int:
	var f := 0
	for d in 4:
		var jx := ix + (1 if d == 0 else (-1 if d == 1 else 0))
		var jz := iz + (1 if d == 2 else (-1 if d == 3 else 0))
		if jx >= 0 and jz >= 0 and jx < nx and jz < nz and water[jz * nx + jx] == 1:
			f = maxi(f, _orig[jz * nx + jx] + 1)
	return f


## Footprint sides (0..4) whose 1-cell outer ring is sea or drops by Cfg.CLIFF_DROP or more below the flat height (original heights).
func _cliff_sides(rec: Rec, land: PackedByteArray) -> int:
	var n := 0
	var r := rec.rect
	for side in 4:
		var len_cells := r.size.y if side < 2 else r.size.x
		var drops := 0
		for k in len_cells:
			var x := 0
			var z := 0
			match side:
				0:
					x = r.end.x
					z = r.position.y + k
				1:
					x = r.position.x - 1
					z = r.position.y + k
				2:
					x = r.position.x + k
					z = r.end.y
				_:
					x = r.position.x + k
					z = r.position.y - 1
			var ix := x - x0
			var iz := z - z0
			if ix < 0 or iz < 0 or ix >= nx or iz >= nz or land[iz * nx + ix] == 0 or rec.flat - _orig[iz * nx + ix] >= Cfg.CLIFF_DROP:
				drops += 1
		if drops * Cfg.SIDE_FRAC_DEN >= len_cells * Cfg.SIDE_FRAC_NUM:
			n += 1
	return n
