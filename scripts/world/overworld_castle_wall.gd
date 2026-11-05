extends RefCounted
@warning_ignore_start("integer_division")
## C9 (prompt pack v4.1) Outer Wall phase: a tall ruined curtain on the GROUND around the castle hill (BotW Hyrule Castle outer wall). NOT
## part of the castle: its own module, toggle CASTLE_OUTER_WALL in data/world/overworld_debug_config.gd (off = castle output unchanged).
## Pure logic, no nodes, no class_name. Tunables in data/world/overworld_castle_cfg.gd (WALL_*, BONFIRE_CLEAR, OPENING_*, GATE / BREACH sizes).
## Two calls:
##   plan(castle, sites)   after the castle hosted its elites and the late sites were picked, BEFORE the paths. The outline: the ring of
##                         cells at WALL_GAP (noise around the hill) from the massif zone, bent inward around every bonfire (BONFIRE_CLEAR) and
##                         every other site (SITE_CLEAR), never under WALL_GAP_MIN (dropped there instead). Ring cells on water, at a cliff
##                         or the grid edge are gaps. Openings: one per hosted Layer 1 elite on its own side (GRAND gate for the elite facing
##                         START, then BREACH, then SIDE gate), OPENING_MIN_SPACING apart, plus DECOR_BREACHES. write_meta(t) puts
##                         terrain meta "wall_cells" (0 free, -1 barrier, id + 2 = opening of elite id) that overworld_paths.gd reads: a path
##                         crosses the wall only at an opening, and only at its own Layer 1 elite's opening.
##   build(builder)        from the castle wards build (after the castle, before the merge), writing through its column API: wall runs 3
##                         thick with an arcade of pointed bays and buttress piers on the outer face, crenellated walk, towers (all heights
##                         different, under every ward's top), gatehouses, breach rubble ramps, ruin (WALL_BREAK_PCT collapsed to rubble
##                         mounds, eroded top, moss, ivy). Path columns are never written (the stamp refuses them).
## check(paths, stamp) = the C10 outer wall lines.
const Cfg = preload("res://data/world/overworld_castle_cfg.gd")
const PATH := "res://scripts/world/overworld_castle_wall.gd"
const STONE := 3
const ROOF := 8
const BUSH := 11
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const FREE := 0
const INSIDE := 1
const BARRIER := -1
const ST_WALL := 1
const ST_GAP := 2
const ST_OPEN := 3
const ST_DECOR := 4

var c = null                       # the castle
var ok := false
var why := ""
var nx := 0
var nz := 0
var cv := 4
var scale := 1.0
var region := {}                   # Vector2i -> true: the castle side of the wall (zone + bailey)
var ring := {}                     # Vector2i -> ST_*: the outline cells
var ring_keys: Array[Vector2i] = []
var dist := {}                     # Vector2i -> float cells to the zone
var bonfires: Array[Rect2i] = []   # bonfire footprints (index space)
var others: Array[Rect2i] = []     # other non-castle site footprints
var openings: Array = []           # {elite, kind, cells: Array[Vector2i], centre: Vector2i, angle}
var towers: Array = []             # {box: Rect2i (voxels), top: int}
var wall_voxels := 0
var written := 0
var break_share := 0.0             # share of the WALL ring cells collapsed by the ruin
var _owner := {}                   # Vector2i -> elite id (opening cells)
var _tower_hs := {}                # Vector2i(size, h) used

static func plan(castle: RefCounted, sites: RefCounted) -> RefCounted:
	var w = (load(PATH) as GDScript).new()
	w._plan(castle, sites)
	return w

# --- plan -------------------------------------------------------------------------------------------------------------------
func _vc(v: int) -> float:
	return float(v) * scale / float(cv)
func _plan(castle: RefCounted, sites: RefCounted) -> void:
	c = castle
	nx = c.nx
	nz = c.nz
	cv = c.cell_vox
	scale = c.spacing_scale
	var off := Vector2i(c.x0, c.z0)
	var ids: Array = sites.sites.keys()
	ids.sort()
	for id in ids:
		if c.hosts(int(id)):
			continue
		var s = sites.sites[id]
		var r := Rect2i(s.rect.position - off, s.rect.size)
		if String(s.type_key) == "CAMPFIRE":
			bonfires.append(r)
		else:
			others.append(r)
	var gap_max := _vc(Cfg.WALL_GAP.y)
	var reach := ceili(gap_max + _vc(Cfg.BONFIRE_CLEAR)) + 3
	_distance_field(reach)
	# Region: zone + every cell within the gap (noise by angle around the summit).
	for p: Vector2i in dist:
		if float(dist[p]) <= _gap_at(p):
			region[p] = true
	# Bend around bonfires and other sites: their footprint + clearance and the wedge behind them (away from the hill) leave the region,
	# never the cells within WALL_GAP_MIN of the zone (the wall is dropped there instead).
	var gmin := _vc(Cfg.WALL_GAP_MIN)
	var drop := {}
	for r: Rect2i in bonfires:
		_carve(r, _vc(Cfg.BONFIRE_CLEAR), gmin, drop)
	for r: Rect2i in others:
		_carve(r, _vc(Cfg.SITE_CLEAR), gmin, drop)
	# Ring = region cells with a 4-neighbour outside the region (zone cells never).
	var keys: Array = region.keys()
	keys.sort()
	for p: Vector2i in keys:
		if c.zone[p.y * nx + p.x] == 1:
			continue
		var edge := false
		for d in DIRS:
			if not region.has(p + d):
				edge = true
				break
		if not edge:
			continue
		ring[p] = _ring_state(p, drop)
		ring_keys.append(p)
	if ring_keys.is_empty():
		why = "no outline"
		return
	_place_openings()
	ok = true
## Multi-source BFS (4 neighbours) from the zone; dist = Euclid cells to the nearest zone cell it was reached from.
func _distance_field(reach: int) -> void:
	var src := {}
	var q: Array[Vector2i] = []
	var r: Rect2i = c.zone_rect.grow(reach).intersection(Rect2i(0, 0, nx, nz))
	for iz in range(r.position.y, r.end.y):
		for ix in range(r.position.x, r.end.x):
			if c.zone[iz * nx + ix] == 1:
				var p := Vector2i(ix, iz)
				dist[p] = 0.0
				src[p] = p
				q.append(p)
	var qi := 0
	while qi < q.size():
		var p: Vector2i = q[qi]
		qi += 1
		for d in DIRS:
			var n: Vector2i = p + d
			if not r.has_point(n) or dist.has(n):
				continue
			var s: Vector2i = src[p]
			var dd := Vector2(n - s).length()
			if dd > float(reach):
				continue
			dist[n] = dd
			src[n] = s
			q.append(n)
func _angle(p: Vector2i) -> float:
	return fposmod(rad_to_deg(atan2(p.y + 0.5 - c.centre.y, p.x + 0.5 - c.centre.x)), 360.0)
func _gap_at(p: Vector2i) -> float:
	var t: float = c._vnoise(_angle(p) / Cfg.WALL_GAP_NOISE_DEG, 0.0, 1.0, 701)
	return lerpf(_vc(Cfg.WALL_GAP.x), _vc(Cfg.WALL_GAP.y), t)
## A site's footprint + clearance, and the wedge behind it (cells farther from the hill within its angular spread), leave the region; cells
## closer than WALL_GAP_MIN stay (marked `drop`: no wall is built on the ring there).
func _carve(r: Rect2i, clear: float, gmin: float, drop: Dictionary) -> void:
	var g := r.grow(ceili(clear))
	var mid := Vector2(r.position) + Vector2(r.size) * 0.5
	var a0 := fposmod(rad_to_deg(atan2(mid.y - c.centre.y, mid.x - c.centre.x)), 360.0)
	var near := INF
	for z in range(g.position.y, g.end.y):
		for x in range(g.position.x, g.end.x):
			var p := Vector2i(x, z)
			if dist.has(p):
				near = minf(near, float(dist[p]))
	var span := rad_to_deg(atan2(float(maxi(g.size.x, g.size.y)) * 0.5, maxf(Vector2(mid).distance_to(c.centre), 1.0)))
	var keys: Array = region.keys()
	for p: Vector2i in keys:
		var dp := float(dist[p])
		var inside := g.has_point(p)
		if not inside:
			var da := absf(fposmod(_angle(p) - a0 + 180.0, 360.0) - 180.0)
			inside = da <= span and dp >= near
		if not inside:
			continue
		if dp < gmin or c.zone[p.y * nx + p.x] == 1:
			drop[p] = true
			continue
		region.erase(p)
func _ring_state(p: Vector2i, drop: Dictionary) -> int:
	if drop.has(p) or not c.is_land(p) or p.x < 1 or p.y < 1 or p.x >= nx - 1 or p.y >= nz - 1:
		return ST_GAP
	var h: int = c.height(p)
	for d in DIRS:
		var n: Vector2i = p + d
		if not c.in_grid(n) or not c.is_land(n) or absi(c.height(n) - h) >= Cfg.WALL_CLIFF:
			return ST_GAP
	for r: Rect2i in bonfires:
		if r.grow(ceili(_vc(Cfg.BONFIRE_CLEAR))).has_point(p):
			return ST_GAP
	return ST_WALL
## One opening per hosted Layer 1 elite (terrace 3) on its own side, spaced; GRAND for the elite facing START, then BREACH, then SIDE.
func _place_openings() -> void:
	var l1: Array = []
	for w in c.wards:
		if w.layer == 3 and w.elite_id >= 0:
			l1.append(w)
	var front: float = c.front_deg if not is_nan(c.front_deg) else c.gentle_deg
	l1.sort_custom(func(a, b) -> bool:
		return absf(fposmod(a.angle - front + 180.0, 360.0) - 180.0) < absf(fposmod(b.angle - front + 180.0, 360.0) - 180.0))
	var kinds: Array[String] = ["GRAND", "BREACH", "SIDE"]
	var spacing := _vc(Cfg.OPENING_MIN_SPACING)
	for k in l1.size():
		var w = l1[k]
		var kind := kinds[mini(k, kinds.size() - 1)]
		var best := Vector2i(-1, -1)
		var best_sc := INF
		for tol in [Cfg.OPENING_ANGLE_TOL, Cfg.OPENING_ANGLE_TOL * 3.0]:
			for p: Vector2i in ring_keys:
				if int(ring[p]) != ST_WALL:
					continue
				var da := absf(fposmod(_angle(p) - w.angle + 180.0, 360.0) - 180.0)
				if da > tol:
					continue
				var far := true
				for o: Dictionary in openings:
					if Vector2(o["centre"]).distance_to(Vector2(p)) < spacing:
						far = false
				if not far:
					continue
				var sc := da + Vector2(p).distance_to(Vector2(w.anchor)) * 0.1
				if sc < best_sc:
					best_sc = sc
					best = p
			if best.x >= 0:
				break
		if best.x < 0:
			continue
		var width: int = 0
		match kind:
			"GRAND":
				width = _pick(Cfg.GRAND_GATE_W, best, 711)
			"SIDE":
				width = _pick(Cfg.SIDE_GATE_W, best, 713)
			_:
				width = _pick(Cfg.BREACH_W, best, 717)
		var cells := _ring_run(best, maxi(ceili(float(width) / float(cv)), 1))
		for cell in cells:
			ring[cell] = ST_OPEN
			_owner[cell] = int(w.elite_id)
		openings.append({"elite": int(w.elite_id), "kind": kind, "cells": cells, "centre": best, "angle": _angle(best), "width": width})
	# Decor breaches (looks only; still a barrier for the paths).
	var n_decor := _pick(Cfg.DECOR_BREACHES, Vector2i(c.boss_id, 7), 719)
	var placed := 0
	var cands: Array[Vector2i] = []
	for p: Vector2i in ring_keys:
		if int(ring[p]) == ST_WALL:
			cands.append(p)
	cands.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var ha: int = c._hash(a.x, a.y, 723, Cfg.SALT_CASTLE)
		var hb: int = c._hash(b.x, b.y, 723, Cfg.SALT_CASTLE)
		return ha < hb if ha != hb else a < b)
	for p in cands:
		if placed >= n_decor:
			break
		var far := true
		for o: Dictionary in openings:
			if Vector2(o["centre"]).distance_to(Vector2(p)) < spacing * 0.5:
				far = false
		if not far:
			continue
		for cell in _ring_run(p, 2):
			if int(ring[cell]) == ST_WALL:
				ring[cell] = ST_DECOR
		openings.append({"elite": -1, "kind": "DECOR", "cells": _ring_run(p, 2), "centre": p, "angle": _angle(p), "width": 2 * cv})
		placed += 1
func _pick(rg: Vector2i, p: Vector2i, salt: int) -> int:
	return rg.x + int(c._hash(p.x, p.y, salt, Cfg.SALT_CASTLE) % (rg.y - rg.x + 1))
## `n` ring cells around `p` along the ring (breadth-first over ring neighbours, 8-connected), p first.
func _ring_run(p: Vector2i, n: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = [p]
	var q: Array[Vector2i] = [p]
	var seen := {p: true}
	var qi := 0
	while qi < q.size() and out.size() < n:
		var cur: Vector2i = q[qi]
		qi += 1
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				var m := cur + Vector2i(dx, dz)
				if seen.has(m) or not ring.has(m) or int(ring[m]) == ST_GAP:
					continue
				seen[m] = true
				q.append(m)
				if out.size() < n:
					out.append(m)
	return out
## Terrain meta "wall_cells" for overworld_paths.gd: 0 outside, 1 inside (zone + bailey, gap cells of the ring included), -1 barrier (wall and
## decor breach cells), elite id + 2 = that elite's opening (inside). A path steps between outside and inside only through an opening.
func write_meta(t: Object) -> void:
	var cells := PackedInt32Array()
	cells.resize(nx * nz)
	for p: Vector2i in region:
		cells[p.y * nx + p.x] = INSIDE
	for p: Vector2i in ring_keys:
		var st: int = ring[p]
		if st == ST_WALL or st == ST_DECOR:
			cells[p.y * nx + p.x] = BARRIER
		elif st == ST_OPEN:
			cells[p.y * nx + p.x] = int(_owner[p]) + 2
	t.set_meta("wall_cells", cells)

# --- build ------------------------------------------------------------------------------------------------------------------
var b = null                       # the wards builder (column API)
func build(builder: RefCounted) -> void:
	b = builder
	if not ok:
		return
	var bay: int = _pick(Cfg.WALL_BAY_EVERY, Vector2i(c.boss_id, 3), 731)
	var arch_w: int = _pick(Cfg.WALL_ARCH_W, Vector2i(c.boss_id, 5), 733)
	var grand := {}
	for o: Dictionary in openings:
		if o["kind"] == "GRAND":
			for cell: Vector2i in o["cells"]:
				for dz in range(-3, 4):
					for dx in range(-3, 4):
						grand[cell + Vector2i(dx, dz)] = true
	var brk: float = float(_pick(Cfg.WALL_BREAK_PCT, Vector2i(c.boss_id, 9), 737)) / 100.0
	# The collapsed share by rank of a low-frequency noise (runs, not single cells), the grand gate's neighbourhood never.
	var noise_of := {}
	var vals: Array[float] = []
	for p: Vector2i in ring_keys:
		if int(ring[p]) == ST_WALL and not grand.has(p):
			var nv: float = c._vnoise(float(p.x), float(p.y), 3.0, 741)
			noise_of[p] = nv
			vals.append(nv)
	vals.sort()
	var n_all := 0
	for p: Vector2i in ring_keys:
		if int(ring[p]) == ST_WALL:
			n_all += 1
	var cut_n := clampi(roundi(brk * float(n_all)), 0, vals.size())
	var thr: float = vals[cut_n - 1] if cut_n > 0 else -1.0
	var n_wall := 0
	var n_broken := 0
	for p: Vector2i in ring_keys:
		var st: int = ring[p]
		if st == ST_WALL:
			n_wall += 1
			var collapsed: bool = noise_of.has(p) and float(noise_of[p]) <= thr
			if collapsed:
				n_broken += 1
				_rubble_cell(p, 2)
			else:
				_wall_cell(p, bay, arch_w)
		elif st == ST_DECOR:
			_rubble_cell(p, 2)
	break_share = float(n_broken) / float(maxi(n_wall, 1))
	_towers()
	for o: Dictionary in openings:
		match String(o["kind"]):
			"GRAND":
				_gate(o, 2, Cfg.GRAND_TOWER_SIZE)
				b._arch_over(o["cells"], c.height(o["centre"]), c.height(o["centre"]) + Cfg.WALL_H.y)   # arched gateway (owner reference)
			"SIDE":
				_gate(o, 1, Cfg.WALL_TOWER_SIZE.x)
				b._arch_over(o["cells"], c.height(o["centre"]), c.height(o["centre"]) + Cfg.WALL_H.x)
			_:
				for cell: Vector2i in o["cells"]:
					_rubble_cell(cell, 3)
	_drop_floating()
## CORE "no floating voxels": every voxel written so far (castle and wall) not connected (6 neighbours) to the ground or a terrain face is
## removed (a wall voxel whose support column was refused, a corner of an arch bay).
func _drop_floating() -> void:
	var own := {}
	for key: int in b._cols:
		var vx: int = key / b.sz
		var vz: int = key % b.sz
		for y: int in (b._cols[key] as Dictionary):
			own[Vector3i(vx, y, vz)] = true
	var seen := {}
	var q: Array[Vector3i] = []
	for p: Vector3i in own:
		var g: int = b._ground(p.x, p.z)
		var on := p.y <= g
		if not on:
			for d in DIRS:
				var gx: int = p.x + d.x
				var gz: int = p.z + d.y
				if gx >= 0 and gz >= 0 and gx < b.sx and gz < b.sz and b._ground(gx, gz) > p.y:
					on = true
					break
		if on:
			seen[p] = true
			q.append(p)
	var steps: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
	var qi := 0
	while qi < q.size():
		var p: Vector3i = q[qi]
		qi += 1
		for s in steps:
			var n: Vector3i = p + s
			if own.has(n) and not seen.has(n):
				seen[n] = true
				q.append(n)
	for p: Vector3i in own:
		if not seen.has(p):
			var col: Dictionary = b._cols[b._key(p.x, p.z)]
			col.erase(p.y)
## Outward directions of a ring cell (neighbours off the region).
func _outward(p: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in DIRS:
		if not region.has(p + d):
			out.append(d)
	return out
## Voxel offset (0..cv-1) of a column inside its cell, measured from the cell edge facing `d`.
func _from_edge(vx: int, vz: int, d: Vector2i) -> int:
	var lx := vx % cv
	var lz := vz % cv
	if d.x > 0:
		return cv - 1 - lx
	if d.x < 0:
		return lx
	if d.y > 0:
		return cv - 1 - lz
	return lz
func _wall_cell(p: Vector2i, bay: int, arch_w: int) -> void:
	var outs := _outward(p)
	if outs.is_empty():
		return
	var g0: int = c.height(p)
	var hgt: int = Cfg.WALL_H.x + int(c._vnoise(float(p.x), float(p.y), 6.0, 743) * float(Cfg.WALL_H.y - Cfg.WALL_H.x + 1))
	hgt = hgt / Cfg.GRID * Cfg.GRID   # prefab style: heights on the GRID
	var top := g0 + hgt
	for lz in cv:
		for lx in cv:
			var vx := p.x * cv + lx
			var vz := p.y * cv + lz
			var face_d := Vector2i.ZERO
			var e := cv
			for d in outs:
				var fe := _from_edge(vx, vz, d)
				if fe < e:
					e = fe
					face_d = d
			if e >= Cfg.WALL_THICK:
				continue
			var key: int = b._key(vx, vz)
			if not b._free(vx, vz) or b._cols.has(key):
				continue
			var g: int = b._ground(vx, vz)
			var outer := e == 0
			var along := vz if face_d.x != 0 else vx
			var ph := posmod(along, bay)
			var ctop := top - int(c._hash(vx, vz, 747, Cfg.SALT_CASTLE) % (Cfg.WALL_EROSION + 1))
			if outer and ph == 0:
				ctop = maxi(ctop, top - 1)
			for y in range(g, ctop):
				# Outer face: a pointed arch bay (recessed 1) between buttress piers.
				if outer and ph >= 1 and ph <= arch_w and y >= g + 1:
					var mid := ph == (arch_w + 1) / 2
					if y < g + hgt - 3 + (1 if mid else 0):
						continue
				var m := STONE
				if outer and c._hash(vx, y * 31 + vz, 751, Cfg.SALT_CASTLE) % 100 < Cfg.WALL_IVY_PCT and y > g + 1:
					m = BUSH
				if b._put(vx, vz, y, m):
					written += 1
					wall_voxels += 1
			# Crenels on the walk (outer row), moss on the walk.
			if outer and ((along / Cfg.GRID) % 2) == 0 and b._put(vx, vz, ctop, STONE):
				written += 1
				wall_voxels += 1
			elif not outer and c._hash(vx, vz, 753, Cfg.SALT_CASTLE) % 100 < Cfg.MOSS_PCT and b._put(vx, vz, ctop - 1, BUSH):
				written += 1
			# Buttress pier: one column proud of the outer face between the bays.
			if outer and ph == 0:
				var bx := vx + face_d.x
				var bz := vz + face_d.y
				var bkey: int = b._key(bx, bz)
				if b._free(bx, bz) and not b._cols.has(bkey) and not region.has(Vector2i(bx / cv, bz / cv)):
					var bg: int = b._ground(bx, bz)
					for y in range(bg, ctop - 2):
						if b._put(bx, bz, y, STONE):
							written += 1
							wall_voxels += 1
## Collapsed wall: rubble mound in the cell (stone / moss, 1..h high, thinning to the edges) and spill both sides.
func _rubble_cell(p: Vector2i, h: int) -> void:
	for lz in cv:
		for lx in cv:
			var vx := p.x * cv + lx
			var vz := p.y * cv + lz
			var key: int = b._key(vx, vz)
			if not b._free(vx, vz) or b._cols.has(key):
				continue
			var g: int = b._ground(vx, vz)
			var hh := 1 + int(c._hash(vx, vz, 757, Cfg.SALT_CASTLE) % h)
			for y in range(g, g + hh):
				if b._put(vx, vz, y, BUSH if c._hash(vx, y, 761, Cfg.SALT_CASTLE) % 100 < Cfg.MOSS_PCT else STONE):
					written += 1
## Towers every WALL_TOWER_EVERY along the wall and at its ends (next to a gap / opening): square, proud of the line, heights all different and
## under every castle ward's top; a cone, a crenellated top or a snapped stump.
func _towers() -> void:
	var cap := 1 << 20
	for w in c.wards:
		cap = mini(cap, int(w.floor_y) + int(w.tallest) - 1)
	var every := _vc(_pick(Cfg.WALL_TOWER_EVERY, Vector2i(c.boss_id, 11), 763))
	var chosen: Array[Vector2i] = []
	for p: Vector2i in ring_keys:
		if int(ring[p]) != ST_WALL:
			continue
		var end := false
		for d in DIRS:
			var n: Vector2i = p + d
			if ring.has(n) and int(ring[n]) != ST_WALL:
				end = true
		var far := true
		for q in chosen:
			if Vector2(q).distance_to(Vector2(p)) < (every * 0.5 if end else every):
				far = false
				break
		if far:
			chosen.append(p)
	for p in chosen:
		var size: int = _pick(Cfg.WALL_TOWER_SIZE, p, 767)
		_tower(p, size, cap)
## A square tower centred on ring cell p, pushed half a size outward.
func _tower(p: Vector2i, size: int, cap: int) -> void:
	var outs := _outward(p)
	var push := Vector2i.ZERO
	for d in outs:
		push += d
	var cx := p.x * cv + cv / 2 + push.x * (size / 3)
	var cz := p.y * cv + cv / 2 + push.y * (size / 3)
	var box := Rect2i(cx - size / 2, cz - size / 2, size, size)
	var g: int = c.height(p)
	var h: int = _pick(Cfg.WALL_TOWER_H, p, 769)
	while _tower_hs.has(Vector2i(size, h)) and h < Cfg.WALL_TOWER_H.y + 6:
		h += 1
	h = mini(h, cap - g)
	if h < 4:
		return
	_tower_hs[Vector2i(size, h)] = true
	var vox := {}
	# Round (ROUND_TOWERS, owner reference) or square shell, 2 thick, crenels on the rim.
	var cen := Vector2(box.position) + Vector2(box.size) * 0.5
	var rad := float(size) * 0.5
	for z in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var dc := (Vector2(x, z) + Vector2(0.5, 0.5)).distance_to(cen)
			if Cfg.ROUND_TOWERS and dc > rad + 0.2:
				continue
			var edge: bool = (dc > rad - 1.8) if Cfg.ROUND_TOWERS else (x == box.position.x or z == box.position.y or x == box.end.x - 1 or z == box.end.y - 1)
			var gg: int = b._ground(x, z)
			var tt := g + h if edge else g
			for y in range(gg, tt):
				vox[Vector3i(x, y, z)] = STONE
			if edge and ((x / Cfg.GRID + z / Cfg.GRID) % 2) == 0:
				vox[Vector3i(x, g + h, z)] = STONE
	var roll := int(c._hash(p.x, p.y, 771, Cfg.SALT_CASTLE) % 100)
	if roll < Cfg.WALL_TOWER_ROOF_PCT:
		b._top_cap(vox, box, g + h)   # round slate cone (or the stepped square cap)
	elif roll > 80:
		# Snapped: the top quarter gone along a slant.
		for k: Vector3i in vox.keys():
			if k.y > g + h - h / 4 - (k.x - box.position.x) / 2:
				vox.erase(k)
	for k: Vector3i in vox:
		if b._put(k.x, k.z, k.y, vox[k]):
			written += 1
	towers.append({"box": box, "top": g + h})
## Gatehouse at an opening: `n` flanking towers (2 grand, 1 side) at the ring cells just beyond the opening's ends.
func _gate(o: Dictionary, n: int, size: int) -> void:
	var cells: Array = o["cells"]
	var ends: Array[Vector2i] = []
	for cell: Vector2i in cells:
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				var m := cell + Vector2i(dx, dz)
				if ring.has(m) and int(ring[m]) == ST_WALL and not ends.has(m):
					ends.append(m)
	ends.sort()
	var cap := 1 << 20
	for w in c.wards:
		cap = mini(cap, int(w.floor_y) + int(w.tallest) - 1)
	for k in mini(n, ends.size()):
		var e: Vector2i = ends[0] if k == 0 else ends[ends.size() - 1]
		_tower(e, size, cap)

# --- checks -----------------------------------------------------------------------------------------------------------------
## C10 outer wall lines. `paths` = the routed paths, `l1_edges` = RunMap edges bonfire -> hosted Layer 1 elite (Vector2i).
func check(paths: RefCounted, l1_edges: Array) -> Array[String]:
	var out: Array[String] = []
	if not ok:
		out.append("outer wall: none (%s)" % why)
		return out
	var n_ring := ring_keys.size()
	var n_wall := 0
	for p in ring_keys:
		if int(ring[p]) == ST_WALL:
			n_wall += 1
		if c.zone[p.y * nx + p.x] == 1:
			out.append("outer wall: ring cell %s inside the massif zone" % p)
	var cover := float(n_wall) * 100.0 / float(maxi(n_ring, 1))
	if cover < float(Cfg.WALL_COVER.x) or cover > float(Cfg.WALL_COVER.y):
		out.append("outer wall: covers %.0f%% of the outline (want %d-%d)" % [cover, Cfg.WALL_COVER.x, Cfg.WALL_COVER.y])
	var bk := break_share * 100.0
	if bk < float(Cfg.WALL_BREAK_PCT.x) - 5.0 or bk > float(Cfg.WALL_BREAK_PCT.y) + 5.0:
		out.append("outer wall: %.0f%% broken (want %d-%d)" % [bk, Cfg.WALL_BREAK_PCT.x, Cfg.WALL_BREAK_PCT.y])
	var cells: Array[Vector2i] = []
	cells.assign(region.keys())
	var cpt: float = c._compactness(cells)
	if cpt > 0.7:
		out.append("outer wall: outline compactness %.2f > 0.70" % cpt)
	# Bonfires: outside the region, BONFIRE_CLEAR from wall cells.
	var clear := _vc(Cfg.BONFIRE_CLEAR)
	for r: Rect2i in bonfires:
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if region.has(Vector2i(x, z)):
					out.append("outer wall: bonfire at %s inside the wall" % r.position)
		for p in ring_keys:
			if int(ring[p]) != ST_WALL:
				continue
			var dx := maxf(maxf(float(r.position.x - p.x), float(p.x - (r.end.x - 1))), 0.0)
			var dz := maxf(maxf(float(r.position.y - p.y), float(p.y - (r.end.y - 1))), 0.0)
			if Vector2(dx, dz).length() < clear:
				out.append("outer wall: wall cell %s within BONFIRE_CLEAR of the bonfire at %s" % [p, r.position])
				break
	# Openings: one per hosted Layer 1 elite, spaced.
	var own := {}
	for o: Dictionary in openings:
		if int(o["elite"]) >= 0:
			own[int(o["elite"])] = int(own.get(int(o["elite"]), 0)) + 1
	for w in c.wards:
		if w.layer == 3 and w.elite_id >= 0 and int(own.get(w.elite_id, 0)) != 1:
			out.append("outer wall: Layer 1 elite %d has %d openings" % [w.elite_id, int(own.get(w.elite_id, 0))])
	var spacing := _vc(Cfg.OPENING_MIN_SPACING)
	for a in openings.size():
		for bb in range(a + 1, openings.size()):
			if int(openings[a]["elite"]) < 0 or int(openings[bb]["elite"]) < 0:
				continue
			if Vector2(openings[a]["centre"]).distance_to(Vector2(openings[bb]["centre"])) < spacing:
				out.append("outer wall: openings of elites %d and %d closer than OPENING_MIN_SPACING" % [openings[a]["elite"], openings[bb]["elite"]])
	# Routes: each bonfire -> Layer 1 path crosses the wall once, at its elite's opening.
	if paths != null:
		for road in paths.roads:
			var e := Vector2i(int(road["from_id"]), int(road["to_id"]))
			if not l1_edges.has(e):
				continue
			var crossings := 0
			var wrong := 0
			var rc: Array = road["cells"]
			for i in range(1, rc.size()):
				var pa: Vector2i = (rc[i - 1] as Vector2i) - Vector2i(c.x0, c.z0)
				var pb: Vector2i = (rc[i] as Vector2i) - Vector2i(c.x0, c.z0)
				if region.has(pa) != region.has(pb):
					crossings += 1
					var inside: Vector2i = pb if region.has(pb) else pa
					if int(_owner.get(inside, -1)) != e.y:
						wrong += 1
			if crossings != 1 or wrong > 0:
				out.append("outer wall: route %d -> %d crosses the wall %d time(s), %d not at its own opening" % [e.x, e.y, crossings, wrong])
	# Towers under every ward top, heights all different.
	var cap := 1 << 20
	for w in c.wards:
		cap = mini(cap, int(w.floor_y) + int(w.tallest))
	for t: Dictionary in towers:
		if int(t["top"]) >= cap:
			out.append("outer wall: tower at %s reaches %d, over the lowest ward top %d" % [(t["box"] as Rect2i).position, t["top"], cap])
	return out
## Meta: outline cells, openings, towers (C9 output).
func meta() -> Dictionary:
	return {"outline": ring_keys, "openings": openings, "towers": towers, "bailey_cells": region.size()}
func explain() -> String:
	var kinds := {}
	for o: Dictionary in openings:
		kinds[o["kind"]] = int(kinds.get(o["kind"], 0)) + 1
	return "outer wall: %s, ring %d cells, region %d, openings %s, towers %d, wall voxels %d, broken %.0f%%" % [
			"ok" if ok else "none (" + why + ")", ring_keys.size(), region.size(), str(kinds), towers.size(), wall_voxels, break_share * 100.0]
