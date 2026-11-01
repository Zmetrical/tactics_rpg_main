extends RefCounted
## Step 4a: candidate scoring for the voxel overworld. Pure logic (RefCounted), no nodes, no class_name (use preload).
## Terrain first: reads the island terrain (land, heights_vox, region_kinds, mesa_ids, water, water_kind) and the RunMap (read-only),
## never changes either. Output: per node (START = id -1 included) a scored footprint site, a ranked candidate list for step 4b,
## per-type heatmaps for the debug view. Weights and shapes: data/run/overworld_sites.gd.
## Cells are terrain cells (index space ix, iz; world cell = (x0 + ix, z0 + iz)). x = layer axis (west to east), z = column axis.
## Anchor: layer -> x share of the land width (START far west, boss far east), column -> z share of the local land depth, plus a small
## pos_jitter. Search band around the anchor is narrower than half a layer spacing, so west-east layer order holds by construction.
## Candidate = footprint rect (top-left cell). Hard rules: footprint + RING_CLEAR cells all land and dry, relief (max - min height) <=
## RELIEF_MAX (+ slack), centre in the band, MIN_GAP to other sites. Ledge cells (callable given) in the footprint only cost score ("ledge"
## term): step 4c flattens them, and a hard ban would keep every footprint off the mesa rim, so a boss could never see a cliff side.
## Score = sum(weight * term), terms 0..1 (see Cfg.WEIGHTS). Nothing fits -> relaxation ladder (boss: fewer cliff sides, then relief
## slack, then off the mesa); the rung used is recorded in Site.relax. Nothing at all -> `failed`.
## Tie-breaks: score quantised to 1e-6, then distance to the anchor, then iz, then ix. No random numbers: same terrain + RunMap = same sites.
## Step 4b: after the greedy pick, the RunMap edges (plus START -> each layer-0 node) are checked as straight segments between the chosen
## footprint centres. A crossing (or a collinear overlap; touching at a shared node is fine) re-picks one node of a crossing from its own ranked
## candidates (the best one that keeps MIN_GAP and removes every crossing at that node; failing that the one with the fewest). Node order:
## most crossings, then least important type (reverse TYPE_ORDER), then lowest id. Each re-pick lowers the total, so it ends; leftovers stay in `crossings`.
const Cfg = preload("res://data/run/overworld_sites.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")

const START_ID := -1
const NEG := -1.0e9
const KINDS := 6
const TERM_NAMES: Array[String] = ["flat", "near", "region", "mesa", "low", "high", "water", "crossing", "saddle", "foot", "cliff_sides", "mesa_size", "west", "ledge"]
const Q := 1000000.0


class Site extends RefCounted:
	var id := 0
	var type_key := ""
	var layer := -1             # -1 = start
	var col := 0
	var anchor := Vector2.ZERO  # ideal anchor, world cells
	var band := Rect2i()        # allowed centre cells, world cells (end exclusive)
	var rect := Rect2i()        # chosen footprint, world cells
	var centre := Vector2.ZERO  # same convention as OverworldLayout.node_pos
	var score := 0.0
	var terms := {}             # term -> {value, weight, contrib}
	var rank := 0               # 1-based rank in the band under the rung used
	var in_band := 0            # valid candidates in the band under the rung used
	var relax := ""             # "" = hard rules as written; else the rung used
	var skipped: Array[Dictionary] = []   # higher-ranked candidates passed over: {x, z, score, why}


var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var seed_used := 0
var build_ms := 0.0
var land_x0 := 0
var land_x1 := 0
var lowland := 0
var sites := {}                      # node id -> Site
var order: Array[int] = []           # pick order
var failed: Array[Dictionary] = []   # {id, type, why}
var candidates := {}                 # node id -> Array[Dictionary] {x, z, score}, best first, world cells (top-left)
var footprints := {}                 # type key -> Vector2i, cells
var dbg := DebugScript.new()
var edges: Array[Vector2i] = []        # step 4b: (from id, to id), RunMap edges then START -> layer 0
var crossings: Array = []              # step 4b: remaining crossing pairs [edge, edge]; empty = all edges are free
var repicks: Array[Dictionary] = []    # step 4b: {id, type, from, to, rank, before, after}
var deferred := {}                     # node id -> true: not picked by build() (castle elites)
var _specs := {}                       # node id -> planned spec (band, anchor), for pick_late()
var _pool := {}                        # node id -> {sp, rung, ri, band, cands} ranked candidates for the re-pick
var _min_gap: int = Cfg.MIN_GAP          # dice board maps: Cfg.BOARD_MIN_GAP between any two footprints
var _edge_gap := {}                      # dice board: Vector2i(a, b) (both orders) -> true for rooms joined by a road (Cfg.BOARD_EDGE_GAP apart)
var _pos2 := {}                        # node id -> Vector2i(centre * 2), exact integer geometry

var _land := PackedByteArray()
var _h := PackedInt32Array()
var _water := PackedByteArray()
var _river := PackedByteArray()
var _mesa := PackedByteArray()
var _mesa_id := PackedByteArray()
var _kind := PackedByteArray()
var _ledge := PackedByteArray()
var _sat_land := PackedInt32Array()
var _sat_water := PackedInt32Array()
var _sat_mesa := PackedInt32Array()
var _sat_ledge := PackedInt32Array()
var _sat_hsum := PackedInt32Array()
var _sat_kind: Array = []
var _d_water := PackedByteArray()
var _d_river := PackedByteArray()
var _d_mesa := PackedByteArray()
var _zmin := PackedInt32Array()
var _zmax := PackedInt32Array()
var _mesa_top_area := {}
var _mesa_top_max := 1
var _mesa_info := {}                 # mesa id -> {x0, x1, z0, z1, cx, cz, cells, top}
var boss_mesa := 0                   # mesa id the boss is anchored on (0 = none: east-end anchor)
var _u_last := 0.0
var _win := {}
var _maps := {}                      # type key -> {hard, relief, score, terms, sides}


## `t` = OverworldTerrain.Terrain (island mode), `map` = RunMap (read-only), `ledge_fn` = Callable(ix, iz) -> bool, e.g. OverworldVoxelTerrain.has_ledge.
## `defer` = node ids not picked now (the castle elites, placed on the castle wards by add_castle_site(); the ones the castle cannot host
## go through pick_late()). Their bands are planned like every other node; their edges are left out of the crossing check.
static func build(t: Object, map: RefCounted, seed: int, ledge_fn: Callable = Callable(), defer: Array = []) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/run/overworld_sites.gd") as GDScript).new()
	r.seed_used = seed
	for id in defer:
		r.deferred[int(id)] = true
	r.dbg.stage_begin("sites_fields")
	r._prepare(t, ledge_fn)
	r.dbg.stage_end("sites_fields")
	r.dbg.stage_begin("sites_scores")
	for key in Cfg.TYPE_ORDER:
		r._build_type_map(key)
	r.dbg.stage_end("sites_scores")
	r.dbg.stage_begin("sites_pick")
	r._pick_all(map)
	r.dbg.stage_end("sites_pick")
	r.dbg.stage_begin("sites_cross")
	r._resolve_crossings(map)
	r.dbg.stage_end("sites_cross")
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r


# --- public read API ------------------------------------------------------------------------------------------------------

## Per-cell base score of a type (everything except "near"), row-major, NEG where a hard rule fails. For the heatmap.
func heat(type_key: String) -> PackedFloat32Array:
	return _maps[type_key]["score"]


## Vector2(min, max) of the valid scores of a type.
func heat_range(type_key: String) -> Vector2:
	var s: PackedFloat32Array = _maps[type_key]["score"]
	var lo := INF
	var hi := -INF
	for v in s:
		if v > NEG * 0.5:
			lo = minf(lo, v)
			hi = maxf(hi, v)
	return Vector2(lo, hi) if hi > -INF else Vector2.ZERO


func type_key_of(node_type: int) -> String:
	return Cfg.TYPE_KEYS[node_type]


## One site's score breakdown as text: every term, the rung, the rank and the candidates passed over.
func explain_text(id: int) -> String:
	if not sites.has(id):
		return "site %d: none (%s)" % [id, _fail_why(id)]
	var s: Site = sites[id]
	var parts := PackedStringArray()
	for n in TERM_NAMES:
		if s.terms.has(n):
			var e: Dictionary = s.terms[n]
			parts.append("%s %.2f*%.1f=%.2f" % [n, e["value"], e["weight"], e["contrib"]])
	var out := "site %d %s rect(%d,%d %dx%d) score %.3f rank %d/%d%s :: %s" % [id, s.type_key, s.rect.position.x, s.rect.position.y,
			s.rect.size.x, s.rect.size.y, s.score, s.rank, s.in_band, "" if s.relax == "" else " relaxed[" + s.relax + "]", " ".join(parts)]
	for sk in s.skipped:
		out += "\n    passed over (%d,%d) %.3f: %s" % [sk["x"], sk["z"], sk["score"], sk["why"]]
	return out


func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array = sites.keys()
	ids.sort()
	for id in ids:
		out.append(explain_text(id))
	for f in failed:
		out.append("site %d %s: FAILED %s" % [f["id"], f["type"], f["why"]])
	for r in repicks:
		out.append("repick %d %s (%d,%d) -> (%d,%d) rank %d: crossings %d -> %d" % [r["id"], r["type"], r["from"].x, r["from"].y, r["to"].x, r["to"].y, r["rank"], r["before"], r["after"]])
	out.append("edges %d, repicks %d, crossings left %d" % [edges.size(), repicks.size(), crossings.size()])
	for p in crossings:
		out.append("    crossing %d-%d x %d-%d" % [p[0].x, p[0].y, p[1].x, p[1].y])
	return out


func content_hash() -> String:
	var ids: Array = sites.keys()
	ids.sort()
	var flat: Array = []
	for id in ids:
		var s: Site = sites[id]
		flat.append([id, s.type_key, s.rect, roundi(s.score * Q), s.rank, s.in_band, s.relax])
		var c: Array = []
		for e in candidates.get(id, []):
			c.append([e["x"], e["z"], roundi(float(e["score"]) * Q)])
		flat.append(c)
	for f in failed:
		flat.append([f["id"], f["why"]])
	flat.append([edges.size(), crossings.size()])
	for r in repicks:
		flat.append([r["id"], r["from"], r["to"], r["rank"], r["before"], r["after"]])
	return DebugScript.hash_variant(flat)


## A deferred node placed by the castle on a ward terrace: `rect` = footprint (world cells). relax "castle": check_rules() skips it (the
## castle owns its ground, height and order).
func add_castle_site(id: int, type_key: String, layer: int, col: int, rect: Rect2i) -> void:
	var s := Site.new()
	s.id = id
	s.type_key = type_key
	s.layer = layer
	s.col = col
	s.rect = rect
	s.band = rect
	s.anchor = Vector2(rect.position) + Vector2(rect.size) * 0.5
	s.centre = Vector2(rect.position) + Vector2(rect.size - Vector2i.ONE) * 0.5
	s.rank = 1
	s.in_band = 1
	s.relax = "castle"
	sites[id] = s
	_pos2[id] = _centre2(rect.position, rect.size)
	deferred.erase(id)


## Picks the deferred nodes the castle did not host, in the planned bands (greedy, id order, MIN_GAP to every site placed so far).
func pick_late(ids: Array) -> void:
	var placed: Array[Dictionary] = []
	var keys: Array = sites.keys()
	keys.sort()
	for k in keys:
		placed.append({"id": int(k), "rect": Rect2i((sites[k] as Site).rect.position - Vector2i(x0, z0), (sites[k] as Site).rect.size)})
	var list: Array = ids.duplicate()
	list.sort()
	for id in list:
		if _specs.has(int(id)) and not sites.has(int(id)):
			order.append(int(id))
			_pick_one(_specs[int(id)], placed)
			if not sites.has(int(id)):
				# Its band (crowded by the castle) has no spot: retry anywhere on the land, nearest the planned anchor first.
				for k in range(failed.size() - 1, -1, -1):
					if int(failed[k]["id"]) == int(id):
						failed.remove_at(k)
				var wide: Dictionary = (_specs[int(id)] as Dictionary).duplicate()
				wide["bx0"] = land_x0
				wide["bx1"] = land_x1
				wide["bz0"] = 0
				wide["bz1"] = nz - 1
				wide["nrx"] = float(maxi(land_x1 - land_x0, 1))
				wide["nrz"] = float(maxi(nz, 1))
				_pick_one(wide, placed)
		deferred.erase(int(id))


## Rule violations of the chosen sites, re-checked from the terrain arrays (not from the scoring caches). Empty = all rules hold.
## Castle-placed sites (relax "castle") are left out.
func check_rules(map: RefCounted) -> Array[String]:
	var bad: Array[String] = []
	var ids: Array = []
	for id in sites.keys():
		if (sites[id] as Site).relax != "castle":
			ids.append(id)
	ids.sort()
	var ring := Cfg.RING_CLEAR
	for id in ids:
		var s: Site = sites[id]
		var ix := s.rect.position.x - x0
		var iz := s.rect.position.y - z0
		var fw := s.rect.size.x
		var fh := s.rect.size.y
		var hmin := 1 << 20
		var hmax := -1
		for z in range(iz - ring, iz + fh + ring):
			for x in range(ix - ring, ix + fw + ring):
				if x < 0 or z < 0 or x >= nx or z >= nz or _land[z * nx + x] == 0:
					bad.append("%d: footprint ring off land at (%d,%d)" % [id, x + x0, z + z0])
					continue
				if _water[z * nx + x] == 1:
					bad.append("%d: water at (%d,%d)" % [id, x + x0, z + z0])
				var inside := x >= ix and x < ix + fw and z >= iz and z < iz + fh
				if inside:
					hmin = mini(hmin, _h[z * nx + x])
					hmax = maxi(hmax, _h[z * nx + x])
		var slack := 1 if s.relax.contains("slack") else 0
		if hmax - hmin > int(Cfg.RELIEF_MAX[s.type_key]) + slack:
			bad.append("%d: relief %d > %d" % [id, hmax - hmin, int(Cfg.RELIEF_MAX[s.type_key]) + slack])
		var cx := ix + (fw >> 1)
		var cz := iz + (fh >> 1)
		if cx < s.band.position.x - x0 or cx >= s.band.end.x - x0 or cz < s.band.position.y - z0 or cz >= s.band.end.y - z0:
			bad.append("%d: centre outside its band" % id)
	for a in ids:
		for b in ids:
			if int(a) < int(b):
				var ra: Rect2i = (sites[a] as Site).rect
				var rb: Rect2i = (sites[b] as Site).rect
				if ra.grow(_min_gap).intersects(rb):
					bad.append("%d and %d closer than MIN_GAP" % [a, b])
	# West-east layer order on footprint centres.
	var cxs := {}
	for id in ids:
		cxs[id] = (sites[id] as Site).centre.x
	for a in ids:
		for b in ids:
			var la := _layer_of(map, int(a))
			var lb := _layer_of(map, int(b))
			if (int(a) >= 0 and map.nodes[int(a)].uv.x >= 0.0) or (int(b) >= 0 and map.nodes[int(b)].uv.x >= 0.0):
				continue   # dice board nodes are anchored by uv, not layered
			if la < lb and not (cxs[a] < cxs[b]):
				bad.append("layer order: %d (layer %d) not west of %d (layer %d)" % [a, la, b, lb])
	return bad


# --- fields ---------------------------------------------------------------------------------------------------------------

@warning_ignore("integer_division")
func _prepare(t: Object, ledge_fn: Callable) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = roundi(1.0 / OverworldVoxel.VOXEL_SIZE)
	var total := nx * nz
	_land = t.land
	_h = PackedInt32Array()
	if t.heights_vox.size() == total:
		_h = t.heights_vox
	else:
		_h.resize(total)
		for i in total:
			_h[i] = t.levels[i] * 2 if _land[i] == 1 else -1
	_water = t.water if t.water.size() == total else PackedByteArray()
	if _water.size() != total:
		_water.resize(total)
	_river = PackedByteArray()
	_river.resize(total)
	for i in total:
		if _water[i] == 1 and (t.water_kind.size() != total or t.water_kind[i] == 1):
			_river[i] = 1
	_mesa_id = t.mesa_ids if t.mesa_ids.size() == total else PackedByteArray()
	if _mesa_id.size() != total:
		_mesa_id.resize(total)
	_mesa = PackedByteArray()
	_mesa.resize(total)
	for i in total:
		_mesa[i] = 1 if _mesa_id[i] > 0 else 0
	_kind = t.region_kinds if t.region_kinds.size() == total else PackedByteArray()
	if _kind.size() != total:
		_kind.resize(total)
		_kind.fill(255)
	_ledge = PackedByteArray()
	_ledge.resize(total)
	if ledge_fn.is_valid():
		for iz in nz:
			for ix in nx:
				if _land[iz * nx + ix] == 1 and ledge_fn.call(ix, iz):
					_ledge[iz * nx + ix] = 1
	# Land extents, local depth per column (smoothed), lowland height (most common land height).
	land_x0 = nx
	land_x1 = -1
	var zmin_c := PackedInt32Array()
	var zmax_c := PackedInt32Array()
	zmin_c.resize(nx)
	zmax_c.resize(nx)
	zmin_c.fill(nz)
	zmax_c.fill(-1)
	var hist := {}
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if _land[i] == 0:
				continue
			land_x0 = mini(land_x0, ix)
			land_x1 = maxi(land_x1, ix)
			zmin_c[ix] = mini(zmin_c[ix], iz)
			zmax_c[ix] = maxi(zmax_c[ix], iz)
			hist[_h[i]] = int(hist.get(_h[i], 0)) + 1
	var hk: Array = hist.keys()
	hk.sort()
	var best := -1
	for k in hk:
		if int(hist[k]) > best:
			best = int(hist[k])
			lowland = int(k)
	_zmin = PackedInt32Array()
	_zmax = PackedInt32Array()
	_zmin.resize(nx)
	_zmax.resize(nx)
	for ix in nx:
		var lo := nz
		var hi := -1
		for k in range(maxi(ix - Cfg.BAND_SMOOTH, 0), mini(ix + Cfg.BAND_SMOOTH, nx - 1) + 1):
			if zmax_c[k] >= 0:
				lo = mini(lo, zmin_c[k])
				hi = maxi(hi, zmax_c[k])
		_zmin[ix] = lo
		_zmax[ix] = hi
	# Flat top area per mesa (cells at the mesa's highest height).
	var mtop := {}
	for i in total:
		if _mesa_id[i] > 0:
			mtop[_mesa_id[i]] = maxi(int(mtop.get(_mesa_id[i], -1)), _h[i])
	_mesa_top_area.clear()
	_mesa_top_max = 1
	for i in total:
		var m := _mesa_id[i]
		if m > 0 and _h[i] == int(mtop[m]):
			_mesa_top_area[m] = int(_mesa_top_area.get(m, 0)) + 1
			_mesa_top_max = maxi(_mesa_top_max, int(_mesa_top_area[m]))
	_mesa_info.clear()
	for iz in nz:
		for ix in nx:
			var m := _mesa_id[iz * nx + ix]
			if m == 0:
				continue
			if not _mesa_info.has(m):
				_mesa_info[m] = {"x0": ix, "x1": ix, "z0": iz, "z1": iz, "sx": 0, "sz": 0, "cells": 0, "top": int(_mesa_top_area.get(m, 0))}
			var e: Dictionary = _mesa_info[m]
			e["x0"] = mini(e["x0"], ix)
			e["x1"] = maxi(e["x1"], ix)
			e["z0"] = mini(e["z0"], iz)
			e["z1"] = maxi(e["z1"], iz)
			e["sx"] = int(e["sx"]) + ix
			e["sz"] = int(e["sz"]) + iz
			e["cells"] = int(e["cells"]) + 1
	for m in _mesa_info.keys():
		var e: Dictionary = _mesa_info[m]
		e["cx"] = float(e["sx"]) / float(e["cells"])
		e["cz"] = float(e["sz"]) / float(e["cells"])
	_sat_land = _sat_bytes(_land)
	_sat_water = _sat_bytes(_water)
	_sat_mesa = _sat_bytes(_mesa)
	_sat_ledge = _sat_bytes(_ledge)
	var hland := PackedInt32Array()
	hland.resize(total)
	for i in total:
		hland[i] = _h[i] if _land[i] == 1 else 0
	_sat_hsum = _sat_ints(hland)
	_sat_kind.clear()
	for k in KINDS:
		var m := PackedByteArray()
		m.resize(total)
		for i in total:
			m[i] = 1 if _kind[i] == k else 0
		_sat_kind.append(_sat_bytes(m))
	_d_water = _bfs(_water)
	_d_river = _bfs(_river)
	_d_mesa = _bfs(_mesa)
	for key in Cfg.TYPE_ORDER:
		footprints[key] = _footprint(key)


func _footprint(key: String) -> Vector2i:
	var sz: Vector2i = Cfg.SITE_SIZE[key]
	var f := Vector2i(ceili(float(sz.x) / cell_vox), ceili(float(sz.y) / cell_vox))
	var room_key: String = Cfg.SPECIAL_BASE.get(key, key)
	var m: Vector2i = RunTuning.START_SIZE if key == Cfg.TYPE_START else RunTuning.ROOM_SIZES[Cfg.TYPE_KEYS.find(room_key)]
	return Vector2i(maxi(f.x, m.x), maxi(f.y, m.y))


func _sat_bytes(a: PackedByteArray) -> PackedInt32Array:
	var v := PackedInt32Array()
	v.resize(a.size())
	for i in a.size():
		v[i] = a[i]
	return _sat_ints(v)


## Summed-area table, (nx + 1) x (nz + 1): s[(z) * (nx + 1) + x] = sum over cells with ix < x and iz < z.
func _sat_ints(a: PackedInt32Array) -> PackedInt32Array:
	var w := nx + 1
	var s := PackedInt32Array()
	s.resize(w * (nz + 1))
	for iz in nz:
		var row := 0
		for ix in nx:
			row += a[iz * nx + ix]
			s[(iz + 1) * w + ix + 1] = s[iz * w + ix + 1] + row
	return s


## Sum over the rect (x, z, w, h), clamped to the grid.
func _rect(s: PackedInt32Array, x: int, z: int, w: int, h: int) -> int:
	var xa := clampi(x, 0, nx)
	var za := clampi(z, 0, nz)
	var xb := clampi(x + w, 0, nx)
	var zb := clampi(z + h, 0, nz)
	var ww := nx + 1
	return s[zb * ww + xb] - s[za * ww + xb] - s[zb * ww + xa] + s[za * ww + xa]


@warning_ignore("integer_division")
func _bfs(src: PackedByteArray) -> PackedByteArray:
	var total := nx * nz
	var d := PackedByteArray()
	d.resize(total)
	d.fill(255)
	var q := PackedInt32Array()
	for i in total:
		if src[i] == 1:
			d[i] = 0
			q.append(i)
	var head := 0
	while head < q.size():
		var i := q[head]
		head += 1
		var nd := int(d[i]) + 1
		if nd >= 255:
			continue
		var ix := i % nx
		var iz := i / nx
		if ix > 0 and d[i - 1] > nd:
			d[i - 1] = nd
			q.append(i - 1)
		if ix < nx - 1 and d[i + 1] > nd:
			d[i + 1] = nd
			q.append(i + 1)
		if iz > 0 and d[i - nx] > nd:
			d[i - nx] = nd
			q.append(i - nx)
		if iz < nz - 1 and d[i + nx] > nd:
			d[i + nx] = nd
			q.append(i + nx)
	return d


## Min / max of the height over every w x h window, indexed by the window's top-left cell. Off-land cells read -1.
func _window(w: int, h: int) -> Dictionary:
	var key := Vector2i(w, h)
	if _win.has(key):
		return _win[key]
	var total := nx * nz
	var rmn := PackedInt32Array()
	var rmx := PackedInt32Array()
	rmn.resize(total)
	rmx.resize(total)
	for iz in nz:
		for ix in nx:
			var lo := 1 << 20
			var hi := -2
			for k in range(ix, mini(ix + w, nx)):
				var v := _h[iz * nx + k]
				lo = mini(lo, v)
				hi = maxi(hi, v)
			rmn[iz * nx + ix] = lo
			rmx[iz * nx + ix] = hi
	var mn := PackedInt32Array()
	var mx := PackedInt32Array()
	mn.resize(total)
	mx.resize(total)
	for iz in nz:
		for ix in nx:
			var lo := 1 << 20
			var hi := -2
			for k in range(iz, mini(iz + h, nz)):
				lo = mini(lo, rmn[k * nx + ix])
				hi = maxi(hi, rmx[k * nx + ix])
			mn[iz * nx + ix] = lo
			mx[iz * nx + ix] = hi
	var out := {"min": mn, "max": mx}
	_win[key] = out
	return out


# --- per-type score maps --------------------------------------------------------------------------------------------------

@warning_ignore("integer_division")
func _build_type_map(key: String) -> void:
	var total := nx * nz
	var fp: Vector2i = footprints[key]
	var fw := fp.x
	var fh := fp.y
	var ring: int = Cfg.RING_CLEAR
	var ew := fw + 2 * ring
	var eh := fh + 2 * ring
	var win_r := _window(fw, fh)
	var win_e := _window(ew, eh)
	var wts: Dictionary = Cfg.WEIGHTS[key]
	var pref: Dictionary = Cfg.REGION_PREF.get(key, {})
	var hard := PackedByteArray()
	var relief := PackedByteArray()
	var sides := PackedByteArray()
	var score := PackedFloat32Array()
	hard.resize(total)
	relief.resize(total)
	relief.fill(255)
	sides.resize(total)
	score.resize(total)
	score.fill(NEG)
	var tn: Array[String] = []
	for n in TERM_NAMES:
		if n != "near" and wts.has(n):
			tn.append(n)
	var nt := tn.size()
	var tdata := PackedFloat32Array()   # [i * nt + k] = value of term tn[k] for the footprint at top-left cell i
	tdata.resize(total * nt)
	var max_relief := int(Cfg.RELIEF_MAX[key]) + int(Cfg.RELIEF_SLACK_MAX)
	var area := fw * fh
	var earea := ew * eh
	var w_x := float(maxi(land_x1 - land_x0, 1))
	for iz in range(ring, nz - fh - ring + 1):
		for ix in range(ring, nx - fw - ring + 1):
			var i := iz * nx + ix
			var ex := ix - ring
			var ez := iz - ring
			if _rect(_sat_land, ex, ez, ew, eh) != earea:
				continue
			if _rect(_sat_water, ex, ez, ew, eh) != 0:
				continue
			var hmax_r: int = win_r["max"][i]
			var rel: int = hmax_r - int(win_r["min"][i])
			if rel > max_relief:
				continue
			hard[i] = 1
			relief[i] = rel
			var cx := ix + (fw >> 1)
			var cz := iz + (fh >> 1)
			var ci := cz * nx + cx
			var total_score := 0.0
			for k in nt:
				var n := tn[k]
				var v := 0.0
				match n:
					"flat":
						var rel_e: int = int(win_e["max"][ez * nx + ex]) - int(win_e["min"][ez * nx + ex])
						v = 1.0 - clampf(float(rel_e) / Cfg.FLAT_REF, 0.0, 1.0)
					"region":
						for kk in pref.keys():
							v += float(pref[kk]) * float(_rect(_sat_kind[int(kk)], ex, ez, ew, eh)) / float(earea)
					"mesa":
						v = float(_rect(_sat_mesa, ix, iz, fw, fh)) / float(area)
					"low":
						v = 1.0 - clampf(float(hmax_r - lowland) / Cfg.LOW_RANGE, 0.0, 1.0)
					"high":
						var r: int = Cfg.HIGH_RADIUS
						var lc := _rect(_sat_land, cx - r, cz - r, 2 * r + 1, 2 * r + 1)
						if lc > 0:
							var mean := float(_rect(_sat_hsum, cx - r, cz - r, 2 * r + 1, 2 * r + 1)) / float(lc)
							v = clampf((float(hmax_r) - mean) / Cfg.HIGH_REF, 0.0, 1.0)
					"water":
						var d := _edge_dist(_d_water[ci], fw, fh)
						if d >= 0:
							v = 1.0 - clampf(float(d - int(Cfg.WATER_NEAR_MIN)) / float(Cfg.WATER_NEAR_MAX - Cfg.WATER_NEAR_MIN), 0.0, 1.0)
					"crossing":
						var d := _edge_dist(_d_river[ci], fw, fh)
						if d >= 0 and d <= Cfg.CROSS_MAX:
							v = 1.0 - clampf(float(d - 1) / float(Cfg.CROSS_MAX - 1), 0.0, 1.0)
					"saddle":
						v = _saddle(cx, cz, hmax_r)
					"foot":
						if _rect(_sat_mesa, ix, iz, fw, fh) == 0:
							var d := _edge_dist(_d_mesa[ci], fw, fh)
							if d >= 0 and d <= Cfg.FOOT_MAX:
								v = 1.0 - clampf(float(d - 1) / float(Cfg.FOOT_MAX - 1), 0.0, 1.0)
					"cliff_sides":
						v = float(sides[i]) * 0.25
					"mesa_size":
						var m := _mesa_id[ci]
						if m > 0:
							v = float(int(_mesa_top_area.get(m, 0))) / float(_mesa_top_max)
					"west":
						v = 1.0 - clampf(float(cx - land_x0) / (Cfg.WEST_REACH * w_x), 0.0, 1.0)
					"ledge":
						v = float(_rect(_sat_ledge, ix, iz, fw, fh)) / float(area)
				tdata[i * nt + k] = v
				total_score += float(wts[n]) * v
			score[i] = total_score
	_maps[key] = {"hard": hard, "relief": relief, "score": score, "tdata": tdata, "tn": tn, "nt": nt, "sides": sides}
	if tn.has("cliff_sides") or key == "BOSS":
		_fill_sides(key)


## Cliff sides need the footprint's own height, so they are a second pass over the valid cells; the "cliff_sides" term and the
## score are updated in place (the first pass left the term at 0).
func _fill_sides(key: String) -> void:
	var m: Dictionary = _maps[key]
	var hard: PackedByteArray = m["hard"]
	var sides: PackedByteArray = m["sides"]
	var score: PackedFloat32Array = m["score"]
	var tdata: PackedFloat32Array = m["tdata"]
	var tn: Array = m["tn"]
	var nt: int = m["nt"]
	var k := tn.find("cliff_sides")
	var fp: Vector2i = footprints[key]
	var win_r := _window(fp.x, fp.y)
	var w := float(Cfg.WEIGHTS[key].get("cliff_sides", 0.0))
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if hard[i] == 0:
				continue
			var hr: int = win_r["max"][i]
			var n := 0
			n += 1 if _side_cliff(ix - 1, iz, 0, 1, fp.y, hr) else 0
			n += 1 if _side_cliff(ix + fp.x, iz, 0, 1, fp.y, hr) else 0
			n += 1 if _side_cliff(ix, iz - 1, 1, 0, fp.x, hr) else 0
			n += 1 if _side_cliff(ix, iz + fp.y, 1, 0, fp.x, hr) else 0
			sides[i] = n
			if k >= 0:
				var v := float(n) * 0.25
				tdata[i * nt + k] = v
				score[i] = score[i] + w * v
	m["sides"] = sides
	m["score"] = score
	m["tdata"] = tdata


## `len` cells starting at (sx, sz) stepping (dx, dz): true when enough of them are sea or at least CLIFF_DROP below `hr`.
func _side_cliff(sx: int, sz: int, dx: int, dz: int, len: int, hr: int) -> bool:
	var drops := 0
	for k in len:
		var x := sx + dx * k
		var z := sz + dz * k
		if x < 0 or z < 0 or x >= nx or z >= nz or _land[z * nx + x] == 0 or _h[z * nx + x] <= hr - int(Cfg.CLIFF_DROP):
			drops += 1
	return float(drops) / float(len) >= Cfg.SIDE_FRAC


## Distance from the footprint's edge to the nearest source cell (BFS distance at the centre minus the half footprint), -1 = none.
func _edge_dist(d_centre: int, fw: int, fh: int) -> int:
	if d_centre >= 255:
		return -1
	return maxi(d_centre - (maxi(fw, fh) >> 1), 0)


## 1 when the centre sits between higher ground on both sides of one axis and open (not higher) on the other axis.
func _saddle(cx: int, cz: int, hc: int) -> float:
	var s: int = Cfg.SADDLE_REACH
	var rise: int = Cfg.SADDLE_RISE
	var xl := _h_at(cx - s, cz)
	var xr := _h_at(cx + s, cz)
	var zl := _h_at(cx, cz - s)
	var zr := _h_at(cx, cz + s)
	if xl < 0 or xr < 0 or zl < 0 or zr < 0:
		return 0.0
	var x_high := xl >= hc + rise and xr >= hc + rise
	var z_high := zl >= hc + rise and zr >= hc + rise
	var x_open := xl <= hc + 1 and xr <= hc + 1
	var z_open := zl <= hc + 1 and zr <= hc + 1
	return 1.0 if (x_high and z_open) or (z_high and x_open) else 0.0


func _h_at(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= nx or z >= nz:
		return -1
	return _h[z * nx + x]


# --- anchors, bands, picking ----------------------------------------------------------------------------------------------

func _layer_of(map: RefCounted, id: int) -> int:
	return -1 if id == START_ID else map.nodes[id].layer


func _fail_why(id: int) -> String:
	for f in failed:
		if int(f["id"]) == id:
			return str(f["why"])
	return "not placed"


@warning_ignore("integer_division")
func _pick_all(map: RefCounted) -> void:
	# Every layer before the boss: the regular ones and the castle elite layers (RunTuning.CASTLE_ELITES).
	var layers_n: int = map.layers.size() - 1
	_min_gap = Cfg.BOARD_MIN_GAP if map.has_method("is_board") else Cfg.MIN_GAP
	_edge_gap.clear()
	if map.has_method("is_board"):
		for n in map.nodes:
			for t in n.next_ids:
				_edge_gap[Vector2i(n.id, int(t))] = true
				_edge_gap[Vector2i(int(t), n.id)] = true
		for t in map.layers[0]:
			_edge_gap[Vector2i(START_ID, int(t))] = true
			_edge_gap[Vector2i(int(t), START_ID)] = true
	var width := float(land_x1 - land_x0 + 1)
	# Boss mesa: the largest flat top among the mesas in the east part. The regular layers are compressed to end west of it
	# (nodes are discovered on the terrain; the boss still lies east of every layer).
	boss_mesa = 0
	var best_top := -1
	var mids: Array = _mesa_info.keys()
	mids.sort()
	for m in mids:
		var e: Dictionary = _mesa_info[m]
		if (float(e["cx"]) - float(land_x0)) / width >= Cfg.BOSS_MESA_MIN_U and int(e["top"]) > best_top:
			best_top = int(e["top"])
			boss_mesa = int(m)
	_u_last = Cfg.ANCHOR_U_LAST
	var sp_x := (_u_last - Cfg.ANCHOR_U_FIRST) * width / float(maxi(layers_n - 1, 1))
	var rx := clampi(floori(sp_x * Cfg.ORDER_FRAC_X), Cfg.RADIUS_MIN, Cfg.RADIUS_X_MAX)
	if boss_mesa > 0:
		var me: Dictionary = _mesa_info[boss_mesa]
		var u_cap := (float(me["x0"]) - float(rx) - float(Cfg.BOSS_LAYER_GAP) - float(land_x0)) / width
		_u_last = clampf(minf(_u_last, u_cap), Cfg.ANCHOR_U_FIRST + Cfg.LAYER_SPAN_MIN, Cfg.ANCHOR_U_LAST)
		sp_x = (_u_last - Cfg.ANCHOR_U_FIRST) * width / float(maxi(layers_n - 1, 1))
		rx = clampi(floori(sp_x * Cfg.ORDER_FRAC_X), Cfg.RADIUS_MIN, Cfg.RADIUS_X_MAX)
	# Specs for every node, then bands.
	var specs: Array[Dictionary] = []
	specs.append({"id": START_ID, "key": Cfg.TYPE_START, "layer": -1, "col": 0, "jit": Vector2.ZERO})
	# Dice board (scripts/run/board/board_generator.gd): nodes carry a uv anchor and may name their own key (MINIBOSS set pieces).
	var board := false
	for n in map.nodes:
		var key: String = n.site_key if n.site_key != "" else Cfg.TYPE_KEYS[n.type]
		specs.append({"id": n.id, "key": key, "layer": n.layer, "col": n.col, "jit": n.pos_jitter, "uv": n.uv})
		board = board or n.uv.x >= 0.0
	for sp in specs:
		_plan_band(sp, layers_n, width, sp_x, rx)
	_fix_layer_order(specs, layers_n)
	if Cfg.ELITE_PASS_ENABLED:
		var elites: Array = []
		for sp in specs:
			if sp["key"] == "ELITE" and not deferred.has(int(sp["id"])) and not board:
				elites.append(sp)
		for k in Cfg.SPECIAL_ELITES.size():
			if elites.is_empty():
				break
			var pick: int = _hash_pass(seed_used + k * 7919, elites.size()) % elites.size()
			elites[pick]["key"] = Cfg.SPECIAL_ELITES[k]
			elites.remove_at(pick)
		var battles: Array = []
		for sp in specs:
			if sp["key"] == "BATTLE" and not deferred.has(int(sp["id"])):
				battles.append(sp)
		for k in (mini(Cfg.SPECIAL_BATTLES.size(), Cfg.BOARD_SPECIAL_BATTLES) if board else Cfg.SPECIAL_BATTLES.size()):
			if battles.is_empty():
				break
			var pick: int = _hash_pass(seed_used + (k + 64) * 7919, battles.size()) % battles.size()
			battles[pick]["key"] = Cfg.SPECIAL_BATTLES[k]
			battles.remove_at(pick)
	# Pick order: type priority, then node id.
	var by_key := {}
	for sp in specs:
		if not by_key.has(sp["key"]):
			by_key[sp["key"]] = []
		by_key[sp["key"]].append(sp)
	var placed: Array[Dictionary] = []   # {id, rect}
	order.clear()
	for key in Cfg.TYPE_ORDER:
		var list: Array = by_key.get(key, [])
		list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["id"]) < int(b["id"]))
		for sp in list:
			_specs[int(sp["id"])] = sp
			if deferred.has(int(sp["id"])):
				continue
			order.append(int(sp["id"]))
			_pick_one(sp, placed)
			if Cfg.SPECIAL_BASE.has(key) and not sites.has(int(sp["id"])):
				# The set-piece footprint fits nowhere in its band: the base type instead.
				for k in range(failed.size() - 1, -1, -1):
					if int(failed[k]["id"]) == int(sp["id"]):
						failed.remove_at(k)
				sp["key"] = Cfg.SPECIAL_BASE[key]
				_pick_one(sp, placed)
			# Board nodes sit closer together than layer bands: nothing fits -> a wider box around the same anchor.
			var tries := 0
			while (sp.get("uv", Vector2(-1.0, -1.0)) as Vector2).x >= 0.0 and not sites.has(int(sp["id"])) and tries < Cfg.BOARD_BAND_TRIES:
				tries += 1
				for k in range(failed.size() - 1, -1, -1):
					if int(failed[k]["id"]) == int(sp["id"]):
						failed.remove_at(k)
				sp["bx0"] = int(sp["bx0"]) - Cfg.BOARD_BAND_GROW
				sp["bx1"] = int(sp["bx1"]) + Cfg.BOARD_BAND_GROW
				sp["bz0"] = maxi(int(sp["bz0"]) - Cfg.BOARD_BAND_GROW, 0)
				sp["bz1"] = mini(int(sp["bz1"]) + Cfg.BOARD_BAND_GROW, nz - 1)
				if tries == Cfg.BOARD_BAND_TRIES:
					# Last resort: anywhere on the land (the "near" term still pulls it to the anchor). A board room with no site would drop
					# the whole map back to the sizing layout, whose ids do not match the board.
					sp["bx0"] = 0
					sp["bx1"] = nx - 1
					sp["bz0"] = 0
					sp["bz1"] = nz - 1
				_pick_one(sp, placed)


## Seeded pick index for a special site node (Cfg.SPECIAL_ELITES / SPECIAL_BATTLES; integer hash, no random numbers).
static func _hash_pass(seed: int, n: int) -> int:
	var x := ((seed & 0x7fffffff) * 73856093 ^ n * 19349663 ^ Cfg.ELITE_PASS_SALT) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	return (x ^ (x >> 16)) & 0x7fffffff


@warning_ignore("integer_division")
func _plan_band(sp: Dictionary, layers_n: int, width: float, sp_x: float, rx: int) -> void:
	var key: String = sp["key"]
	var layer: int = sp["layer"]
	var jit: Vector2 = sp["jit"]
	var uv: Vector2 = sp.get("uv", Vector2(-1.0, -1.0))
	if uv.x >= 0.0 and key != "BOSS":
		# Dice board: the anchor is the node's own uv (west-east along the trunk, north-south over the local land depth), the band a box.
		var bax := float(land_x0) + lerpf(Cfg.BOARD_U_FIRST, _u_last, uv.x) * width
		var baxi := clampi(roundi(bax), land_x0, land_x1)
		var bzs := _zmin[baxi]
		var bze := _zmax[baxi]
		var baz := float(bzs) + lerpf(Cfg.BOARD_V_MIN, Cfg.BOARD_V_MAX, uv.y) * float(maxi(bze - bzs, 1))
		sp["ax"] = bax
		sp["az"] = baz
		sp["bx0"] = roundi(bax) - Cfg.BOARD_BAND_R
		sp["bx1"] = roundi(bax) + Cfg.BOARD_BAND_R
		sp["bz0"] = maxi(roundi(baz) - Cfg.BOARD_BAND_R, 0)
		sp["bz1"] = mini(roundi(baz) + Cfg.BOARD_BAND_R, nz - 1)
		sp["nrx"] = float(Cfg.BOARD_BAND_R + 1)
		sp["nrz"] = float(Cfg.BOARD_BAND_R + 1)
		return
	var u := 0.0
	if key == Cfg.TYPE_START:
		u = Cfg.ANCHOR_U_START
	elif key == "BOSS":
		u = Cfg.ANCHOR_U_BOSS
	else:
		u = lerpf(Cfg.ANCHOR_U_FIRST, _u_last, float(layer) / float(maxi(layers_n - 1, 1)))
	var jx := 0.0 if key == Cfg.TYPE_START or key == "BOSS" else jit.x * Cfg.ANCHOR_JITTER_X * sp_x
	var ax := float(land_x0) + u * width + jx
	var axi := clampi(roundi(ax), land_x0, land_x1)
	var zs := _zmin[axi]
	var ze := _zmax[axi]
	var depth := float(maxi(ze - zs, 1))
	var v := Cfg.ANCHOR_V_CENTRE
	if key != Cfg.TYPE_START and key != "BOSS":
		v = lerpf(Cfg.ANCHOR_V_MIN, Cfg.ANCHOR_V_MAX, float(sp["col"]) / float(maxi(RunTuning.COLUMNS - 1, 1)))
	var sp_z := (Cfg.ANCHOR_V_MAX - Cfg.ANCHOR_V_MIN) * depth / float(maxi(RunTuning.COLUMNS - 1, 1))
	var jz := 0.0 if key == Cfg.TYPE_START or key == "BOSS" else jit.y * Cfg.ANCHOR_JITTER_Z * sp_z
	var az := float(zs) + v * depth + jz
	var rz := clampi(floori(sp_z * Cfg.ORDER_FRAC_Z), Cfg.RADIUS_MIN, Cfg.RADIUS_Z_MAX)
	sp["ax"] = ax
	sp["az"] = az
	if key == Cfg.TYPE_START:
		var hi := mini(floori(float(land_x0) + Cfg.START_BAND_FRAC * width), land_x1)
		sp["bx0"] = land_x0
		sp["bx1"] = hi
		sp["bz0"] = maxi(roundi(az) - int(Cfg.START_RADIUS_Z), 0)
		sp["bz1"] = mini(roundi(az) + int(Cfg.START_RADIUS_Z), nz - 1)
		sp["nrx"] = float(maxi(hi - land_x0 + 1, 1))
		sp["nrz"] = float(Cfg.START_RADIUS_Z)
	elif key == "BOSS":
		if boss_mesa > 0:
			# On the boss mesa: east half of it is the anchor, the whole mesa box is the band (x raised past the last layer in _fix_layer_order).
			var me: Dictionary = _mesa_info[boss_mesa]
			var half_w := maxf(float(int(me["x1"]) - int(me["x0"])) * 0.5, 1.0)
			sp["ax"] = float(me["cx"]) + Cfg.BOSS_EAST_BIAS * half_w
			sp["az"] = float(me["cz"])
			sp["bx0"] = int(me["x0"])
			sp["bx1"] = int(me["x1"])
			sp["bz0"] = int(me["z0"])
			sp["bz1"] = int(me["z1"])
			sp["nrx"] = half_w
			sp["nrz"] = maxf(float(int(me["z1"]) - int(me["z0"])) * 0.5, 1.0)
		else:
			sp["bx0"] = land_x0
			sp["bx1"] = land_x1
			sp["bz0"] = 0
			sp["bz1"] = nz - 1
			sp["nrx"] = float(Cfg.BOSS_NEAR_RX)
			sp["nrz"] = maxf(depth * 0.5, 1.0)
	else:
		sp["bx0"] = roundi(ax) - rx
		sp["bx1"] = roundi(ax) + rx
		sp["bz0"] = maxi(roundi(az) - rz, 0)
		sp["bz1"] = mini(roundi(az) + rz, nz - 1)
		sp["nrx"] = float(rx + 1)
		sp["nrz"] = float(rz + 1)


## Consecutive layers never share a centre column: overlapping bands are cut at the midpoint. START stays west of layer 0, BOSS east
## of the last regular layer.
func _fix_layer_order(specs: Array[Dictionary], layers_n: int) -> void:
	# Dice board nodes (uv anchors) are not layered west to east: they take no part in the cuts.
	var layered := specs.filter(func(sp: Dictionary) -> bool: return (sp.get("uv", Vector2(-1.0, -1.0)) as Vector2).x < 0.0)
	for l in layers_n - 1:
		var hi := -(1 << 20)
		var lo := 1 << 20
		for sp in layered:
			if sp["layer"] == l:
				hi = maxi(hi, int(sp["bx1"]))
			elif sp["layer"] == l + 1:
				lo = mini(lo, int(sp["bx0"]))
		if hi >= lo and hi > -(1 << 20) and lo < (1 << 20):
			var cut := (hi + lo) >> 1
			for sp in layered:
				if sp["layer"] == l:
					sp["bx1"] = mini(int(sp["bx1"]), cut)
				elif sp["layer"] == l + 1:
					sp["bx0"] = maxi(int(sp["bx0"]), cut + 1)
	var last_hi := -(1 << 20)
	var first_lo := 1 << 20
	for sp in specs:
		if sp["layer"] == layers_n - 1:
			last_hi = maxi(last_hi, int(sp["bx1"]))
		if sp["layer"] == 0:
			first_lo = mini(first_lo, int(sp["bx0"]))
	for sp in specs:
		if sp["key"] == "BOSS":
			sp["bx0"] = maxi(int(sp["bx0"]), last_hi + 1)
		elif sp["key"] == Cfg.TYPE_START:
			sp["bx1"] = mini(int(sp["bx1"]), first_lo - 1)


func _ladder(key: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if key == "BOSS":
		for s in Cfg.BOSS_MIN_SIDES:
			out.append({"sides": s, "slack": 0, "mesa": true, "name": "sides>=%d" % s})
		out.append({"sides": 0, "slack": int(Cfg.RELIEF_SLACK_MAX), "mesa": true, "name": "relief slack"})
		out.append({"sides": 0, "slack": int(Cfg.RELIEF_SLACK_MAX), "mesa": false, "name": "relief slack, off mesa"})
	else:
		out.append({"sides": 0, "slack": 0, "mesa": false, "name": ""})
		out.append({"sides": 0, "slack": int(Cfg.RELIEF_SLACK_MAX), "mesa": false, "name": "relief slack"})
	return out


@warning_ignore("integer_division")
func _pick_one(sp: Dictionary, placed: Array[Dictionary]) -> void:
	var key: String = sp["key"]
	var id: int = sp["id"]
	var fp: Vector2i = footprints[key]
	var m: Dictionary = _maps[key]
	var hard: PackedByteArray = m["hard"]
	var relief: PackedByteArray = m["relief"]
	var sides: PackedByteArray = m["sides"]
	var base: PackedFloat32Array = m["score"]
	var wts: Dictionary = Cfg.WEIGHTS[key]
	var w_near := float(wts.get("near", 0.0))
	var ax: float = sp["ax"]
	var az: float = sp["az"]
	var nrx: float = sp["nrx"]
	var nrz: float = sp["nrz"]
	var band := Rect2i(Vector2i(sp["bx0"], sp["bz0"]), Vector2i(maxi(int(sp["bx1"]) - int(sp["bx0"]) + 1, 0), maxi(int(sp["bz1"]) - int(sp["bz0"]) + 1, 0)))
	var rungs := _ladder(key)
	for ri in rungs.size():
		var rung: Dictionary = rungs[ri]
		var cands: Array = []   # [q, dq, iz, ix, score]
		for cz in range(int(sp["bz0"]), int(sp["bz1"]) + 1):
			for cx in range(int(sp["bx0"]), int(sp["bx1"]) + 1):
				var ix := cx - (fp.x >> 1)
				var iz := cz - (fp.y >> 1)
				if ix < 0 or iz < 0 or ix + fp.x > nx or iz + fp.y > nz:
					continue
				var i := iz * nx + ix
				if hard[i] == 0 or int(relief[i]) > int(Cfg.RELIEF_MAX[key]) + int(rung["slack"]):
					continue
				if rung["mesa"] and _rect(_sat_mesa, ix, iz, fp.x, fp.y) != fp.x * fp.y:
					continue
				if int(sides[i]) < int(rung["sides"]):
					continue
				var dx := (float(cx) - ax) / nrx
				var dz := (float(cz) - az) / nrz
				var dist := sqrt(dx * dx + dz * dz)
				var near := 1.0 - clampf(dist, 0.0, 1.0)
				var sc := float(base[i]) + w_near * near
				cands.append([roundi(sc * Q), roundi(dist * Q), iz, ix, sc])
		if cands.is_empty():
			continue
		cands.sort_custom(func(a: Array, b: Array) -> bool:
			if a[0] != b[0]:
				return a[0] > b[0]
			if a[1] != b[1]:
				return a[1] < b[1]
			if a[2] != b[2]:
				return a[2] < b[2]
			return a[3] < b[3])
		var skipped: Array[Dictionary] = []
		var chosen := -1
		for k in cands.size():
			var c: Array = cands[k]
			var rect := Rect2i(Vector2i(c[3], c[2]), fp)
			var blocker := -999
			for p in placed:
				var gap: int = Cfg.BOARD_EDGE_GAP if _edge_gap.has(Vector2i(id, int(p["id"]))) else _min_gap
				if (p["rect"] as Rect2i).grow(gap).intersects(rect):
					blocker = int(p["id"])
					break
			if blocker == -999:
				chosen = k
				break
			if skipped.size() < Cfg.SKIPPED_KEPT:
				skipped.append({"x": c[3] + x0, "z": c[2] + z0, "score": c[4], "why": "within MIN_GAP of site %d" % blocker})
		if chosen < 0:
			continue
		var c: Array = cands[chosen]
		_commit(sp, rung, ri, cands, chosen, skipped, band)
		placed.append({"id": id, "rect": Rect2i(Vector2i(int(c[3]), int(c[2])), fp)})
		var kept: Array = []
		for k in mini(cands.size(), Cfg.CANDIDATES_KEPT):
			var ck: Array = cands[k]
			kept.append({"x": int(ck[3]) + x0, "z": int(ck[2]) + z0, "score": float(ck[4])})
		candidates[id] = kept
		_pool[id] = {"sp": sp, "rung": rung, "ri": ri, "band": band, "cands": cands.slice(0, Cfg.REPICK_POOL)}
		return
	failed.append({"id": id, "type": key, "why": "no candidate in band x[%d..%d] z[%d..%d] under any rung" % [sp["bx0"], sp["bx1"], sp["bz0"], sp["bz1"]]})


## Builds the Site for candidate `chosen` of `cands` (rows [q, dq, iz, ix, score], local cells) and stores it in `sites`.
func _commit(sp: Dictionary, rung: Dictionary, ri: int, cands: Array, chosen: int, skipped: Array[Dictionary], band: Rect2i) -> void:
	var key: String = sp["key"]
	var id: int = sp["id"]
	var fp: Vector2i = footprints[key]
	var m: Dictionary = _maps[key]
	var tdata: PackedFloat32Array = m["tdata"]
	var tn: Array = m["tn"]
	var nt: int = m["nt"]
	var wts: Dictionary = Cfg.WEIGHTS[key]
	var ax: float = sp["ax"]
	var az: float = sp["az"]
	var nrx: float = sp["nrx"]
	var nrz: float = sp["nrz"]
	var c: Array = cands[chosen]
	var s := Site.new()
	s.id = id
	s.type_key = key
	s.layer = sp["layer"]
	s.col = sp["col"]
	s.anchor = Vector2(ax + x0, az + z0)
	s.band = Rect2i(band.position + Vector2i(x0, z0), band.size)
	s.rect = Rect2i(Vector2i(int(c[3]) + x0, int(c[2]) + z0), fp)
	s.centre = Vector2(s.rect.position) + Vector2(fp - Vector2i.ONE) * 0.5
	s.rank = chosen + 1
	s.in_band = cands.size()
	s.relax = "" if ri == 0 else String(rung["name"])
	s.skipped = skipped
	var i_c := int(c[2]) * nx + int(c[3])
	var cxx := int(c[3]) + (fp.x >> 1)
	var czz := int(c[2]) + (fp.y >> 1)
	var dxx := (float(cxx) - ax) / nrx
	var dzz := (float(czz) - az) / nrz
	var near_v := 1.0 - clampf(sqrt(dxx * dxx + dzz * dzz), 0.0, 1.0)
	var total := 0.0
	for n in TERM_NAMES:
		var wt := float(wts.get(n, 0.0))
		if wt == 0.0:
			continue
		var val := near_v if n == "near" else float(tdata[i_c * nt + tn.find(n)])
		s.terms[n] = {"value": val, "weight": wt, "contrib": wt * val}
		total += wt * val
	s.score = total
	sites[id] = s
	_pos2[id] = _centre2(s.rect.position, fp)


# --- step 4b: edge crossings ----------------------------------------------------------------------------------------------

## Footprint centre * 2 (integer), from the footprint's top-left cell (world cells) and size.
static func _centre2(top_left: Vector2i, fp: Vector2i) -> Vector2i:
	return top_left * 2 + fp - Vector2i.ONE


func _edge_list(map: RefCounted) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for n in map.nodes:
		if deferred.has(int(n.id)):
			continue
		var nxt: Array = n.next_ids.duplicate()
		nxt.sort()
		for t in nxt:
			if not deferred.has(int(t)):
				out.append(Vector2i(n.id, int(t)))
	var l0: Array = map.layers[0].duplicate()
	l0.sort()
	for t in l0:
		out.append(Vector2i(START_ID, int(t)))
	return out


func _resolve_crossings(map: RefCounted) -> void:
	edges = _edge_list(map)
	repicks.clear()
	var guard: int = Cfg.REPICK_MAX_STEPS
	while guard > 0:
		guard -= 1
		var pairs := _find_crossings()
		if pairs.is_empty():
			break
		var count := {}
		for p in pairs:
			var seen := {}
			for e: Vector2i in p:
				seen[e.x] = true
				seen[e.y] = true
			for k in seen.keys():
				count[k] = int(count.get(k, 0)) + 1
		var ids: Array = count.keys()
		ids.sort_custom(func(a: int, b: int) -> bool:
			if count[a] != count[b]:
				return count[a] > count[b]
			var pa := _priority(a)
			var pb := _priority(b)
			if pa != pb:
				return pa > pb
			return a < b)
		var moved := false
		for id in ids:
			if _try_repick(int(id)):
				moved = true
				break
		if not moved:
			break
	crossings = _find_crossings()


## Index in the pick order: higher = less important = moved first.
func _priority(id: int) -> int:
	return Cfg.TYPE_ORDER.find((sites[id] as Site).type_key) if sites.has(id) else 0


func _find_crossings() -> Array:
	var out: Array = []
	for i in edges.size():
		for j in range(i + 1, edges.size()):
			if _edges_cross(edges[i], edges[j]):
				out.append([edges[i], edges[j]])
	return out


## Crossing pairs that involve an edge of node `id` when its centre is `c2` (centre * 2). Restores the real position.
func _crossings_of(id: int, c2: Vector2i) -> int:
	var old: Vector2i = _pos2[id]
	_pos2[id] = c2
	var n := 0
	for i in edges.size():
		var e := edges[i]
		if e.x != id and e.y != id:
			continue
		for j in edges.size():
			if j == i:
				continue
			var f := edges[j]
			if (f.x == id or f.y == id) and j < i:
				continue
			if _edges_cross(e, f):
				n += 1
	_pos2[id] = old
	return n


## Id of the first other site whose footprint is within MIN_GAP of `rect` (world cells), -999 = none.
func _gap_blocker(id: int, rect: Rect2i) -> int:
	for other in order:
		var gap: int = Cfg.BOARD_EDGE_GAP if _edge_gap.has(Vector2i(id, int(other))) else _min_gap
		if other != id and sites.has(other) and (sites[other] as Site).rect.grow(gap).intersects(rect):
			return other
	return -999


## Moves node `id` to the best-ranked candidate that keeps MIN_GAP and has no crossing at this node; none -> the first one with the fewest
## (only when fewer than now). Returns true when it moved.
func _try_repick(id: int) -> bool:
	if not _pool.has(id) or not sites.has(id):
		return false
	var pool: Dictionary = _pool[id]
	var cur: Site = sites[id]
	var fp: Vector2i = footprints[cur.type_key]
	var cur_n := _crossings_of(id, _pos2[id])
	var cands: Array = pool["cands"]
	var best := -1
	var best_n := cur_n
	var why: Array[String] = []
	why.resize(cands.size())
	for k in cands.size():
		var c: Array = cands[k]
		var rect := Rect2i(Vector2i(int(c[3]) + x0, int(c[2]) + z0), fp)
		if rect == cur.rect:
			why[k] = "crosses %d edge(s) of node %d" % [cur_n, id]
			continue
		var blocker := _gap_blocker(id, rect)
		if blocker != -999:
			why[k] = "within MIN_GAP of site %d" % blocker
			continue
		var n := _crossings_of(id, _centre2(rect.position, fp))
		why[k] = "crosses %d edge(s) of node %d" % [n, id]
		if n < best_n:
			best = k
			best_n = n
			if n == 0:
				break
	if best < 0:
		return false
	var skipped: Array[Dictionary] = []
	for k in best:
		if skipped.size() >= Cfg.SKIPPED_KEPT:
			break
		var ck: Array = cands[k]
		skipped.append({"x": int(ck[3]) + x0, "z": int(ck[2]) + z0, "score": float(ck[4]), "why": why[k]})
	var old_pos := cur.rect.position
	_commit(pool["sp"], pool["rung"], pool["ri"], cands, best, skipped, pool["band"])
	repicks.append({"id": id, "type": cur.type_key, "from": old_pos, "to": (sites[id] as Site).rect.position, "rank": best + 1, "before": cur_n, "after": best_n})
	return true


## Do segments e and f (node id pairs) cross? Touching at a shared node does not count; a collinear overlap from a shared node does; any
## other touch or crossing does. Exact integer geometry on centre * 2.
func _edges_cross(e: Vector2i, f: Vector2i) -> bool:
	if not (_pos2.has(e.x) and _pos2.has(e.y) and _pos2.has(f.x) and _pos2.has(f.y)):
		return false
	var a: Vector2i = _pos2[e.x]
	var b: Vector2i = _pos2[e.y]
	var c: Vector2i = _pos2[f.x]
	var d: Vector2i = _pos2[f.y]
	var shared := -999
	if e.x == f.x or e.x == f.y:
		shared = e.x
	elif e.y == f.x or e.y == f.y:
		shared = e.y
	if shared != -999:
		var p: Vector2i = _pos2[shared]
		var u: Vector2i = (b if e.x == shared else a) - p
		var v: Vector2i = (d if f.x == shared else c) - p
		return u.x * v.y - u.y * v.x == 0 and u.x * v.x + u.y * v.y > 0
	var o1 := _orient(a, b, c)
	var o2 := _orient(a, b, d)
	var o3 := _orient(c, d, a)
	var o4 := _orient(c, d, b)
	if o1 != o2 and o3 != o4:
		return true
	return (o1 == 0 and _on_seg(a, b, c)) or (o2 == 0 and _on_seg(a, b, d)) or (o3 == 0 and _on_seg(c, d, a)) or (o4 == 0 and _on_seg(c, d, b))


static func _orient(a: Vector2i, b: Vector2i, c: Vector2i) -> int:
	return signi((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x))


## c is on the line through a, b: inside the segment?
static func _on_seg(a: Vector2i, b: Vector2i, c: Vector2i) -> bool:
	return c.x >= mini(a.x, b.x) and c.x <= maxi(a.x, b.x) and c.y >= mini(a.y, b.y) and c.y <= maxi(a.y, b.y)
