extends RefCounted
@warning_ignore_start("integer_division")
## Castle builds (prompt pack v4, section 0 NATURAL RULES, buildings). Pure logic (RefCounted), no nodes, no class_name. Used by
## scripts/world/overworld_castle.gd (stamp_into) while OverworldStamp builds; tunables in data/world/overworld_castle_cfg.gd.
## Per ward (summit included) a cluster of WARD_STRUCTURES structures picked from the ward kind's list (gatehouse, hall, chapel, arcade, court wall,
## tower, spire; the summit adds the dominant spire). Footprints are L, T or irregular masks (towers / spires square), turned and mirrored by the
## seed, placed on the ward's flat columns set back from the edge (towers and gatehouses may overhang the edge on a foundation down to the ground).
## Every structure stands on the ground as found: its columns are filled with STONE from the ground up to the floor.
## Roofs: steep (ROOF_PITCH up per voxel in), blue-grey; ROOF_MISSING_PCT gone. Towers / spires: no two share size and height (heights bumped).
## Ruin per structure: an amount of the height cut by low-frequency noise (big missing chunks, tapering ends); INTACT_PCT keep everything. Removed
## stone falls as rubble around it, some rubble and cut wall tops carry moss, some roofless halls / courts grow a tree.
## Retaining parapet + stone face on every ward edge that drops, broken here and there. Stair treads on the spines, wall-walks on the links,
## talus piles and rock bulges at the foot of the massif faces. Nothing is written on path columns, prefab columns, connector paint, water or sea.
const Cfg = preload("res://data/world/overworld_castle_cfg.gd")
const DebugConfig = preload("res://data/world/overworld_debug_config.gd")
const PerimeterScript = preload("res://scripts/world/overworld_castle_perimeter.gd")
const PrefabScript = preload("res://scripts/world/overworld_prefab.gd")
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const STONE := 3
const ROOF := 8
const WOOD := 7
const CLAY := 2
const ROCK := 9
const BUSH := 11
const ACCENT := 10           # prefab style accents (terracotta corner blocks); the ROOT material, castle tone in CastleCfg.TONES
const BLOSSOM := 14         # pink blossom crowns (PLANK material, castle-only pink tone in CastleCfg.TONES)
const FLOOR := 15            # prefab style paved floors of the wards and the summit; the FORD material, castle tone in CastleCfg.TONES
## Structure lists per ward kind, in pick order (the first ones always come when they fit).
const KINDS := {
	"SUMMIT": ["main_spire", "gate", "hall", "spire", "chapel", "spire", "tower", "spire", "hall", "spire", "tower", "court", "spire", "chapel"],
	"BASTION": ["tower", "gate", "spire", "tower", "spire", "court", "spire", "hall"],
	"HALL": ["hall", "gate", "tower", "chapel", "arcade", "court", "spire"],
	"BARBICAN": ["tower", "gate", "tower", "court", "arcade", "spire", "gate"],
	"CHAPEL_COURT": ["chapel", "gate", "tower", "court", "chapel", "arcade", "spire"],
	"ARCADE": ["hall", "gate", "arcade", "tower", "arcade", "court", "spire"],
	"WATCH_KEEP": ["tower", "gate", "tower", "spire", "court", "hall", "spire"],
}
## Small structures tried when a narrow ward has fewer than CHECK_MIN_STRUCTURES.
const FILLERS: Array[String] = ["spire", "court", "spire", "arcade", "spire", "court"]
var c = null                 # the castle (overworld_castle.gd)
var stamp = null             # OverworldStamp mid-build
var doors: Array = []        # boss path door cells (index space)
var cv := 4
var sz := 0
var sx := 0
var written := 0
var detail_written := 0
var stair_written := 0
var bridges: Array = []      # [a, b] cell pairs of the built bridges
var trees := 0               # trees placed at the foot / on the low ledges
var layout_cols := {}        # voxel column key -> true: structure columns
var _cols := {}              # key -> Dictionary(y -> material)
var _occ := {}               # key -> true: structure columns
var _reserved := {}          # key -> true: stairs, links, door corridors
var _rng := RandomNumberGenerator.new()
var _seen_towers := {}
var _main_h := 0             # dominant spire height
var _main_top := 0           # dominant spire shaft top (voxel y); every other tower / spire shaft top stays MAIN_SPIRE_OVER under it
func setup(castle: RefCounted, p_stamp: RefCounted, p_doors: Array) -> void:
	c = castle
	stamp = p_stamp
	doors = p_doors
	cv = c.cell_vox
	sz = c.nz * cv
	sx = c.nx * cv
	_rng.seed = (c.seed_used ^ Cfg.SALT_CASTLE ^ 0x57415244) & 0x7fffffff
func build() -> void:
	_reserve_doors()
	# C8: the grand stair (spine 0) stays whole (one intact route to the summit); the other stairs lose STAIR_BREAK_PCT of their flights.
	for k in c.spines.size():
		_stairs(c.spines[k], Cfg.STAIR_WIDTH.y, false, k > 0)
	for w in c.wards:
		if not w.link.is_empty():
			var run: Array = [w.cells[_nearest(w.cells, w.link[0])]]
			run.append_array(w.link)
			_stairs(run, 2, true)
		# Section 1 lateral links: ledge walks to the next ward of the layer (broken wall-walks).
		for ledge: Array in w.ledges:
			_stairs(ledge, 2, true)
	_covers()
	_build_ward(c.summit)
	for w in c.wards:
		_build_ward(w)
	for w in c.all_wards():
		_floors(w)
	_bridges()
	for w in c.all_wards():
		_retaining(w)
	_openings()
	_talus_and_bulges()
	_foot_trees()
	# C9 (v4.1): the outer wall and the outlying ruins (separate modules, not part of the castle; toggle CASTLE_OUTER_WALL).
	if DebugConfig.CASTLE_OUTER_WALL:
		if c.wall != null:
			c.wall.build(self)
			c.perimeter_wall = c.wall.wall_voxels
			written += c.wall.written
		var per = PerimeterScript.new()
		per.build(self, c.road_cells)
		c.perimeter_towers = per.towers.size()
		written += per.written
	_merge()
# --- helpers --------------------------------------------------------------------------------------------------------------
func _key(vx: int, vz: int) -> int:
	return vx * sz + vz
func _ground(vx: int, vz: int) -> int:
	return c._h[(vz / cv) * c.nx + vx / cv]
## A column the castle may write: inside the grid, dry land, no path, no prefab voxel, no connector paint.
func _free(vx: int, vz: int) -> bool:
	if vx < 0 or vz < 0 or vx >= sx or vz >= sz:
		return false
	var i: int = (vz / cv) * c.nx + vx / cv
	if c._land[i] == 0 or c._water[i] == 1:
		return false
	var key := _key(vx, vz)
	return not (stamp._path_cols.has(key) or stamp._cols.has(key) or stamp._paint.has(key))
func _put(vx: int, vz: int, y: int, m: int) -> bool:
	if y < 0 or y > c.top_cap or not _free(vx, vz):
		return false
	var key := _key(vx, vz)
	var col: Dictionary = _cols.get(key, {})
	if col.is_empty():
		_cols[key] = col
	col[y] = m
	return true
func _h01(a: int, b: int, salt: int) -> float:
	return float(c._hash(a, b, salt, Cfg.SALT_CASTLE ^ (c.seed_used & 0x7fffffff)) % 1000) / 1000.0
func _nearest(cells: Array, to: Vector2i) -> int:
	var best := 0
	var bd := 1 << 30
	for k in cells.size():
		var d: int = absi((cells[k] as Vector2i).x - to.x) + absi((cells[k] as Vector2i).y - to.y)
		if d < bd:
			bd = d
			best = k
	return best
## Path door cells of the boss (and one ring) stay free on the summit. Section 0b: the same for every hosted elite, plus its footprint.
func _reserve_doors() -> void:
	var ring := Cfg.DOOR_RING_CELLS
	for d: Vector2i in doors:
		for vz in range((d.y - ring) * cv, (d.y + ring + 1) * cv):
			for vx in range((d.x - ring) * cv, (d.x + ring + 1) * cv):
				_reserved[_key(vx, vz)] = true
	# Elite doors: the door cell and the cell outside it (wards are small; a whole ring would leave no room for the buildings).
	for id in c.site_doors:
		for d: Vector3i in c.site_doors[id]:
			var out_dir: Vector2i = DIRS[d.z] if d.z >= 0 and d.z < 4 else Vector2i.ZERO
			for cell: Vector2i in [Vector2i(d.x, d.y), Vector2i(d.x, d.y) + out_dir]:
				for vz in range(cell.y * cv, (cell.y + 1) * cv):
					for vx in range(cell.x * cv, (cell.x + 1) * cv):
						_reserved[_key(vx, vz)] = true
	for w in c.wards:
		if w.elite_id < 0:
			continue
		for vz in range(w.site.position.y * cv, w.site.end.y * cv):
			for vx in range(w.site.position.x * cv, w.site.end.x * cv):
				_reserved[_key(vx, vz)] = true
# --- stairs and wall-walks ------------------------------------------------------------------------------------------------
## Treads along a cell run: between two cells of different height, 1-voxel steps are built up in the lower cell from the edge it shares with
## the higher one; equal heights get a paving row. Width uneven (STAIR_WIDTH, `wmax` caps it). `walk` = wall-walk: a low parapet on one side,
## broken by LEDGE_BREAK_PCT.
## `breakable` (C8): flights whose run noise is under STAIR_BREAK_PCT lose their treads and get a rubble heap instead (the cut cells stay, so
## the way is still passable).
func _stairs(run: Array, wmax: int, walk: bool, breakable := false) -> void:
	for k in range(1, run.size()):
		var a: Vector2i = run[k - 1]
		var b: Vector2i = run[k]
		if not c.in_grid(a) or not c.in_grid(b):
			continue
		if breakable and c._vnoise(float(b.x), float(b.y), 3.0, 491) < float(Cfg.STAIR_BREAK_PCT) / 100.0:
			_stair_rubble(a, b)
			continue
		var ha: int = c.height(a)
		var hb: int = c.height(b)
		var lo_cell := b if hb <= ha else a
		var hi_h := maxi(ha, hb)
		var lo_h := mini(ha, hb)
		var dir := (b - a) if hb <= ha else (a - b)   # from the high cell into the low one
		var wdt := clampi(Cfg.STAIR_WIDTH.x + int(_h01(b.x, b.y, 71) * float(Cfg.STAIR_WIDTH.y - Cfg.STAIR_WIDTH.x + 1)), 1, wmax)
		var off := clampi((cv - wdt) / 2 + int(_h01(a.x, b.y, 73) * 3.0) - 1, 0, cv - wdt)
		var broken := walk and _h01(b.x, b.y, 79) < float(Cfg.LEDGE_BREAK_PCT) / 100.0
		for t in cv:
			for l in cv:
				var vx := 0
				var vz := 0
				# t runs from the edge shared with the high cell into the low cell.
				if dir.x != 0:
					vx = lo_cell.x * cv + (t if dir.x > 0 else cv - 1 - t)
					vz = lo_cell.y * cv + l
				else:
					vz = lo_cell.y * cv + (t if dir.y > 0 else cv - 1 - t)
					vx = lo_cell.x * cv + l
				var on := l >= off and l < off + wdt
				var key := _key(vx, vz)
				if on:
					_reserved[key] = true
					if hi_h == lo_h:
						if _put(vx, vz, lo_h - 1, STONE):
							stair_written += 1
					else:
						var top := maxi(lo_h, hi_h - 1 - t)
						for y in range(lo_h, top):
							if _put(vx, vz, y, STONE):
								stair_written += 1
				elif walk and not broken and l == off + wdt:
					var g := _ground(vx, vz)
					var top2 := maxi(lo_h, hi_h - 1 - t) if hi_h != lo_h else lo_h
					for y in range(g, top2 + 1):
						if _put(vx, vz, y, STONE):
							stair_written += 1
## Section 1 covered stairs: on every stair / spine cell cut >= COVER_CUT voxels under its original height, a stone lintel 2 voxels thick,
## COVER_H over the cell floor, across the whole cell (the cut walls carry it). Path columns stay open (the stamp skips them).
func _covers() -> void:
	var done := {}
	for s: Array in c.spines:
		for k in range(1, s.size() - 1):
			var cell: Vector2i = s[k]
			if done.has(cell) or not c.in_grid(cell):
				continue
			done[cell] = true
			var i: int = cell.y * c.nx + cell.x
			var h: int = c._h[i]
			if int(c.orig[i]) - h < Cfg.COVER_CUT:
				continue
			for vz in range(cell.y * cv, (cell.y + 1) * cv):
				for vx in range(cell.x * cv, (cell.x + 1) * cv):
					for y in range(h + Cfg.COVER_H, mini(h + Cfg.COVER_H + 2, int(c.orig[i]))):
						if _put(vx, vz, y, STONE):
							stair_written += 1
## C8: a broken flight between cells a and b: a low stone / moss heap in the lower cell against the higher one (1-2 voxels, thinning out).
func _stair_rubble(a: Vector2i, b: Vector2i) -> void:
	var ha: int = c.height(a)
	var hb: int = c.height(b)
	if ha == hb:
		return
	var lo_cell := b if hb < ha else a
	var dir := (b - a) if hb < ha else (a - b)
	var lo_h := mini(ha, hb)
	for t in 2:
		for l in cv:
			var vx := 0
			var vz := 0
			if dir.x != 0:
				vx = lo_cell.x * cv + (t if dir.x > 0 else cv - 1 - t)
				vz = lo_cell.y * cv + l
			else:
				vz = lo_cell.y * cv + (t if dir.y > 0 else cv - 1 - t)
				vx = lo_cell.x * cv + l
			var key := _key(vx, vz)
			if _reserved.has(key) or _occ.has(key):
				continue
			var hgt := (2 - t) if _h01(vx, vz, 493) > 0.3 else 1 - t
			for y in range(lo_h, lo_h + hgt):
				if _put(vx, vz, y, BUSH if _h01(vx + y, vz, 497) < float(Cfg.MOSS_PCT) / 100.0 else STONE):
					detail_written += 1
					written += 1
			_reserved[key] = true
# --- wards ----------------------------------------------------------------------------------------------------------------
func _build_ward(w: RefCounted) -> void:
	var list: Array = (KINDS.get(w.kind, KINDS["HALL"]) as Array).duplicate()
	var want := _rng.randi_range(Cfg.WARD_STRUCTURES.x, Cfg.WARD_STRUCTURES.y)
	if w.kind == "SUMMIT":
		want = _rng.randi_range(Cfg.SUMMIT_STRUCTURES.x, Cfg.SUMMIT_STRUCTURES.y)
	# C8 archetype: Shell builds its spires as fat towers; Broken Crown adds thin spires.
	var arch: Dictionary = Cfg.ARCHETYPES[c.archetype]
	if bool(arch["spire_as_tower"]):
		for i in list.size():
			if list[i] == "spire":
				list[i] = "tower"
	for i in int(arch["extra_spires"]):
		list.insert(mini(2 + i * 2, list.size()), "spire")
	want += int(arch["extra_spires"])
	var setback := _rng.randi_range(Cfg.WARD_SETBACK.x, Cfg.WARD_SETBACK.y)
	var cols := {}                       # ward column key -> true
	for cell: Vector2i in w.cells:
		for dz in cv:
			for dx in cv:
				cols[_key(cell.x * cv + dx, cell.y * cv + dz)] = true
	# Owner: the castle buildings are prefabs like the node structures; the procedural cluster below only where no prefab fits.
	if Cfg.PREFABS and _prefab_ward(w, cols, _approach(w)):
		return
	var inner := _inner_cols(cols, setback)
	# C7: a small ward (few free columns once the elite footprint, doors and stairs are kept clear) builds up to its edge.
	var free_n := 0
	for key: int in inner:
		if not _reserved.has(key):
			free_n += 1
	if free_n < Cfg.MIN_INNER_COLS and setback > 0:
		inner = _inner_cols(cols, 0)
	var inner_keys: Array = inner.keys()
	inner_keys.sort()
	if inner_keys.is_empty():
		return
	var approach := _approach(w)
	var k := 0
	while w.structures.size() < want and k < list.size() * 2:
		var kind: String = list[k % list.size()]
		k += 1
		if k > list.size() and (kind == "main_spire" or kind == "gate"):
			continue
		var st := _structure(w, kind, cols, inner, inner_keys, approach)
		if not st.is_empty():
			w.structures.append(st)
	# A narrow ward still gets a cluster: small fillers until CHECK_MIN_STRUCTURES.
	for f in FILLERS.size():
		if w.structures.size() >= Cfg.CHECK_MIN_STRUCTURES:
			break
		var st2 := _structure(w, FILLERS[f], cols, inner, inner_keys, approach)
		if not st2.is_empty():
			w.structures.append(st2)
## --- prefab buildings ------------------------------------------------------------------------------------------------------
## Loaded castle prefabs (name -> OverworldPrefab), shared by every build.
static var _prefabs := {}
func _prefab(nm: String) -> RefCounted:
	if not _prefabs.has(nm):
		var p = PrefabScript.load_file(Cfg.PREFAB_DIR.path_join(nm + ".txt"))
		_prefabs[nm] = p if p.ok() else null
		if not p.ok():
			push_warning("[castle] prefab %s: %s" % [nm, ", ".join(p.errors)])
	return _prefabs[nm]
## Places the ward's prefab (its kind's list, then the small fallbacks; the summit only its keeps). Like a node structure it is the node: tried
## first with its door way stepping onto the node footprint (the elite footprint / the boss footprint, which are path platforms: the building
## stands beside them, the footprint is its forecourt, any turn), then with the door on the node's path door, then the turn facing the approach
## nearest the footprint. The node's hover frame is set to the building (prefab_rect). Fills foundations, writes the voxels, records the pieces as
## the ward's structures, the door as its gate. false = nothing fitted (the caller builds procedurally).
func _prefab_ward(w: RefCounted, cols: Dictionary, approach: Vector2i) -> bool:
	var focus := Vector2.ZERO
	for key: int in cols:
		focus += Vector2(key / sz, key % sz)
	focus /= float(maxi(cols.size(), 1))
	var face := Vector2(approach) - focus
	var site := Rect2i()                     # node footprint (voxels)
	var door_cell := Rect2i()                # path door cell (voxels)
	var own := {}                            # reserved columns the prefab may cover (its own footprint)
	if w.kind == Cfg.SUMMIT_KIND:
		site = Rect2i(c.boss_rect.position * cv, c.boss_rect.size * cv)
		if not doors.is_empty():
			var dc: Vector2i = doors[0]
			door_cell = Rect2i(dc * cv, Vector2i(cv, cv))
	elif w.elite_id >= 0:
		site = Rect2i(w.site.position * cv, w.site.size * cv)
		var door_keys := {}
		var sd: Array = c.site_doors.get(w.elite_id, [])
		if not sd.is_empty():
			var d: Vector3i = sd[0]
			if d.z >= 0 and d.z < 4:
				door_cell = Rect2i(Vector2i(d.x, d.y) * cv, Vector2i(cv, cv))
		for dd: Vector3i in sd:
			for vz in range(dd.y * cv, (dd.y + 1) * cv):
				for vx in range(dd.x * cv, (dd.x + 1) * cv):
					door_keys[_key(vx, vz)] = true
		for vz in range(site.position.y, site.end.y):
			for vx in range(site.position.x, site.end.x):
				if not door_keys.has(_key(vx, vz)):
					own[_key(vx, vz)] = true
	if site.size.x > 0:
		focus = Vector2(site.position) + Vector2(site.size) * 0.5
	if door_cell.size.x > 0:
		face = Vector2(_axis(Vector2(door_cell.get_center()) - focus))
	var names: Array = (Cfg.PREFAB_KINDS.get(w.kind, []) as Array).duplicate()
	if names.is_empty():
		return false
	if w.kind == Cfg.SUMMIT_KIND:
		var first := _rng.randi_range(0, names.size() - 1)
		names = names.slice(first) + names.slice(0, first)
	else:
		for nm: String in Cfg.PREFAB_FALLBACK:
			if not names.has(nm):
				names.append(nm)
	var mirror := _rng.randi_range(0, 1) == 1
	for nm: String in names:
		var base_p = _prefab(nm)
		if base_p == null or w.floor_y + base_p.y_min + base_p.height - 1 > c.top_cap:
			continue
		for mode in 3:
			var target: Rect2i = [site, door_cell, Rect2i()][mode]
			if mode < 2 and target.size.x == 0:
				continue
			# Turns: on the footprint any; on the path door the one facing it; else every turn not facing away from the approach.
			var turns: Array = []
			for r in 4:
				var d: float = Vector2(base_p.variant(r, false).entrance_dir()).dot(face)
				if mode == 0 or (d > 0.5 if mode == 1 else d >= 0.0):
					turns.append([d, r])
			turns.sort_custom(func(a, b): return a[0] > b[0])
			var best := {}
			for t: Array in turns:
				for m in [mirror, not mirror]:
					var p = base_p.variant(int(t[1]), m)
					var fit := _prefab_fit(p, cols, focus, target, own)
					if fit.is_empty():
						continue
					fit["p"] = p
					fit["rot"] = int(t[1])
					fit["mirror"] = m
					if best.is_empty() or int(fit["score"]) < int(best["score"]):
						best = fit
				if not best.is_empty() and mode > 0:
					break
			if not best.is_empty():
				_prefab_commit(w, nm, best["p"], best["rot"], best["mirror"], best["base"], best["drop"])
				return true
	return false
## Best fit: {"base": top-left voxel column, "drop": {Vector2i: true} columns left out, "score"}, {} = none. With `door_cell` (a path door
## cell, or a node footprint: its edge columns) the door way (door + entrance step) lands in it (every spot tried, fewest dropped columns then
## nearest its centre wins); else the first spot by footprint centre nearest `centre` that
## fits. A structure column (a voxel on layer >= 0) must be free, unused, unreserved (`own` columns excepted) and on the ward (PREFAB_OVERHANG_PCT
## may sit within PREFAB_OVERHANG_REACH of it); up to PREFAB_DROP_PCT of them that are not are left out (a broken edge: a stair, a path or the
## ward edge cuts the prefab). The door and its way out stay whole and clear.
func _prefab_fit(p: RefCounted, cols: Dictionary, centre: Vector2, door_cell := Rect2i(), own := {}) -> Dictionary:
	var solid: Array[Vector2i] = []
	for x in p.width:
		for z in p.depth:
			for layer in range(0, p.y_min + p.height):
				if p.at(x, layer, z) != 0:
					solid.append(Vector2i(x, z))
					break
	var door: Vector2i = p.door
	var out_dir: Vector2i = p.entrance_dir()
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := Vector2i(-1, -1)
	for key: int in cols:
		lo = Vector2i(mini(lo.x, key / sz), mini(lo.y, key % sz))
		hi = Vector2i(maxi(hi.x, key / sz), maxi(hi.y, key % sz))
	var reach := Cfg.PREFAB_OVERHANG_REACH
	var cands: Array = []
	if door_cell.size.x > 0:
		if door.x < 0:
			return {}
		var dmid := Vector2(door_cell.position) + Vector2(door_cell.size - Vector2i.ONE) * 0.5
		var big := door_cell.size.x > cv
		for tz in range(door_cell.position.y, door_cell.end.y):
			for tx in range(door_cell.position.x, door_cell.end.x):
				# A footprint target: only its edge columns (the building stands outside it, its door way steps in).
				if big and tx > door_cell.position.x and tz > door_cell.position.y and tx < door_cell.end.x - 1 and tz < door_cell.end.y - 1:
					continue
				cands.append([Vector2(tx, tz).distance_squared_to(dmid), Vector2i(tx, tz) - door - out_dir])
	else:
		for bz in range(lo.y - reach - p.depth, hi.y + reach + 1):
			for bx in range(lo.x - reach - p.width, hi.x + reach + 1):
				var mid := Vector2(bx, bz) + Vector2(p.width, p.depth) * 0.5
				cands.append([mid.distance_squared_to(centre), Vector2i(bx, bz)])
	cands.sort_custom(func(a, b): return a[0] < b[0])
	var allow := solid.size() * Cfg.PREFAB_OVERHANG_PCT / 100
	var max_drop := solid.size() * Cfg.PREFAB_DROP_PCT / 100
	var best := {}
	for cand: Array in cands:
		var base: Vector2i = cand[1]
		if door.x >= 0:
			var ok := true
			for k in range(0, Cfg.DOOR_CLEAR_VOX + 1):
				var o := base + door + out_dir * k
				var ok_key := _key(o.x, o.y)
				if not _free(o.x, o.y) and k == 0 or _occ.has(ok_key) or not (cols.has(ok_key) or _reserved.has(ok_key)):
					ok = false
			if not ok:
				continue
		var outside := 0
		var drop := {}
		for s in solid:
			var v := base + s
			var key := _key(v.x, v.y)
			var bad := not _free(v.x, v.y) or _occ.has(key) or (_reserved.has(key) and not own.has(key))
			if not bad and not cols.has(key):
				outside += 1
				bad = outside > allow or not _near_ward(v, cols, reach)
			if bad:
				drop[v] = true
				if drop.size() > max_drop:
					break
		if drop.size() > max_drop or drop.has(base + door):
			continue
		var score := drop.size() * 1000 + int(cand[0])
		if best.is_empty() or score < int(best["score"]):
			best = {"base": base, "drop": drop, "score": score}
		if door_cell.size.x == 0:
			break
	return best
## Writes a placed prefab and its records (structures, gate, tallest, towers, the dominant spire on the summit).
func _prefab_commit(w: RefCounted, nm: String, p: RefCounted, rot: int, mirror: bool, base: Vector2i, drop: Dictionary) -> void:
	var floor_y: int = w.floor_y
	var vox := {}
	var list: PackedInt32Array = p.voxel_list(base.x + p.pivot.x, base.y + p.pivot.y, floor_y)
	var solid := {}
	for i in range(0, list.size(), PrefabScript.STRIDE):
		var v := Vector2i(list[i], list[i + 1])
		if list[i + 2] >= floor_y and not drop.has(v):
			solid[v] = true
	# Foundations: structure columns filled from the ground up to the floor (piers under an overhang); paving only on the ward itself.
	for v: Vector2i in solid:
		for y in range(_ground(v.x, v.y), floor_y):
			vox[Vector3i(v.x, y, v.y)] = STONE
	for i in range(0, list.size(), PrefabScript.STRIDE):
		if not drop.has(Vector2i(list[i], list[i + 1])):
			vox[Vector3i(list[i], list[i + 2], list[i + 1])] = list[i + 3]
	for q: Vector3i in vox.keys():
		if q.y < 0 or q.y > c.top_cap or not _free(q.x, q.z):
			vox.erase(q)
		elif w.kind != Cfg.SUMMIT_KIND and q.y >= floor_y + Cfg.WARD_HEIGHT.y:
			vox.erase(q)
	_drop_unsupported(vox, floor_y)
	var col_top := {}
	for q: Vector3i in vox:
		if _put(q.x, q.z, q.y, vox[q]):
			written += 1
			var v := Vector2i(q.x, q.z)
			col_top[v] = maxi(int(col_top.get(v, 0)), q.y + 1 - floor_y)
	for v: Vector2i in solid:
		var key := _key(v.x, v.y)
		_occ[key] = true
		layout_cols[key] = true
	for v: Vector2i in col_top:
		w.tallest = maxi(w.tallest, int(col_top[v]))
	w.prefab_rect = Rect2i(base, Vector2i(p.width, p.depth))
	# Gate: the prefab door, its way out kept clear.
	if p.entrance != PrefabScript.NONE:
		var door: Vector2i = base + p.door
		w.gate = door
		for k in range(1, Cfg.DOOR_CLEAR_VOX + 1):
			var o: Vector2i = door + p.entrance_dir() * k
			_reserved[_key(o.x, o.y)] = true
	# Pieces (validator / meta): boxes turned like the prefab.
	var size0 := Vector2i(p.width, p.depth) if rot % 2 == 0 else Vector2i(p.depth, p.width)
	for piece: Array in Cfg.PREFAB_PIECES.get(nm, []):
		var box := _turn_rect(piece[2], size0, rot, mirror)
		box.position += base
		var top := 0
		for v: Vector2i in col_top:
			if box.has_point(v):
				top = maxi(top, int(col_top[v]))
		var kind: String = piece[0]
		w.structures.append({"kind": kind, "shape": piece[1], "box": box, "height": top, "size": box.size, "prefab": nm})
		var tower_d: int = piece[3]
		if tower_d <= 0:
			continue
		var shaft: int = piece[4]
		var tv := Vector2i(tower_d, shaft)
		# A prefab used on two wards repeats its towers by design: each (size, height) is listed once.
		if not c.towers.has(tv):
			c.towers.append(tv)
		_seen_towers[tv] = true
		if kind == "main_spire":
			_main_h = shaft
			_main_top = floor_y + shaft
			c.main_top = _main_top
		else:
			c.tower_tops.append(floor_y + shaft)
## A rect of the unturned prefab (footprint `size0`) after the prefab's mirror and `rot` quarter turns clockwise (OverworldPrefab.variant:
## mirror x first, then (x, z) -> (depth - 1 - z, x) per turn).
func _turn_rect(r: Rect2i, size0: Vector2i, rot: int, mirror: bool) -> Rect2i:
	var wd := size0
	var a := r.position
	var b := r.position + r.size - Vector2i.ONE
	if mirror:
		a = Vector2i(wd.x - 1 - a.x, a.y)
		b = Vector2i(wd.x - 1 - b.x, b.y)
	for i in posmod(rot, 4):
		a = Vector2i(wd.y - 1 - a.y, a.x)
		b = Vector2i(wd.y - 1 - b.y, b.x)
		wd = Vector2i(wd.y, wd.x)
	var lo := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
	var hi := Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)
## Ward columns at least `setback` voxels from the ward edge (key -> true).
func _inner_cols(cols: Dictionary, setback: int) -> Dictionary:
	var inner := {}
	for key: int in cols:
		var p := Vector2i(key / sz, key % sz)
		var ok := true
		for dz in range(-setback, setback + 1):
			for dx in range(-setback, setback + 1):
				if not cols.has(_key(p.x + dx, p.y + dz)):
					ok = false
		if ok:
			inner[key] = true
	return inner
## Prefab style courtyard: the free ground of a ward (not a building, a stair, a door way or the elite footprint) is paved: its top voxel takes
## the pale FLOOR, with a terracotta ACCENT tile on every third GRID block (the fortress prefab's floor).
func _floors(w: RefCounted) -> void:
	for cell: Vector2i in w.cells:
		for dz in cv:
			for dx in cv:
				var vx := cell.x * cv + dx
				var vz := cell.y * cv + dz
				var key := _key(vx, vz)
				if _occ.has(key) or _reserved.has(key) or _cols.has(key) or not _free(vx, vz):
					continue
				# Owner: no terracotta dots on the paving (was an ACCENT tile on every third GRID block).
				if _put(vx, vz, int(w.floor_y) - 1, FLOOR):
					written += 1
## Voxel column the ward is approached from: the start of its wall-walk, else the grand stair head (summit), else the spine cell nearest.
func _approach(w: RefCounted) -> Vector2i:
	var target := Vector2i(-1, -1)
	if w.stair_head.x >= 0:
		target = w.stair_head   # section 0b: the gate faces the ward's own approach stair
	elif not w.link.is_empty():
		target = w.link[0]
	elif not c.spines.is_empty():
		var best := 1 << 30
		for s: Array in c.spines:
			for cell: Vector2i in s:
				var d: int = absi(cell.x - w.anchor.x) + absi(cell.y - w.anchor.y)
				if d < best:
					best = d
					target = cell
	if target.x < 0:
		target = w.anchor
	return target * cv + Vector2i(cv / 2, cv / 2)
## One structure: shape + size, placed (shrinking on failure), built into a local voxel map, ruined, committed. {} = nothing fitted.
func _structure(w: RefCounted, kind: String, cols: Dictionary, inner: Dictionary, inner_keys: Array, approach: Vector2i) -> Dictionary:
	var scale := 1.0
	for attempt in 3:
		var spec := _spec(w, kind, scale)
		var mask: Array[Vector2i] = spec["mask"]
		var near := Vector2i(-1, -1)
		var reach := 1 << 20
		if kind == "gate":
			near = approach
			reach = cv * Cfg.GATE_REACH_CELLS
		elif kind == "main_spire":
			var dir := Vector2(cos(deg_to_rad(c.steep_deg)), sin(deg_to_rad(c.steep_deg)))
			near = Vector2i((c.centre + dir * float(c.boss_rect.size.x) * Cfg.MAIN_SPIRE_OFFSET) * float(cv))
			reach = cv * Cfg.MAIN_SPIRE_REACH_CELLS
		elif kind == "spire" or kind == "tower":
			# Spires cluster: near the last tower / spire of this ward when there is one.
			var has_tower := false
			for st: Dictionary in w.structures:
				if st["kind"] in ["spire", "tower", "main_spire"]:
					near = (st["box"] as Rect2i).get_center()
					reach = cv * Cfg.CLUSTER_REACH_CELLS
				if st["kind"] == "tower":
					has_tower = true
			# Section 1: the ward's first tower guards its stair head.
			if kind == "tower" and not has_tower and w.stair_head.x >= 0:
				near = approach
				reach = Cfg.STAIR_TOWER_REACH
		var overhang: bool = kind in ["gate", "tower", "spire", "main_spire"]
		var origin := _place(mask, near, reach, cols, inner, inner_keys, overhang)
		if origin.x >= 0:
			return _commit(w, kind, spec, mask, origin, approach)
		scale *= 0.75
	return {}
## Size, heights, mask and shape tag of a structure kind.
func _spec(w: RefCounted, kind: String, scale: float) -> Dictionary:
	var out := {"kind": kind}
	var sw := 0
	var sd := 0
	var shape := "rect"
	var arch: Dictionary = Cfg.ARCHETYPES[c.archetype]
	match kind:
		"hall":
			sw = roundi(float(_rng.randi_range(Cfg.HALL_SIZE.x, Cfg.HALL_SIZE.y)) * float(arch["hall_size"]))
			sd = roundi(float(_rng.randi_range(Cfg.HALL_SIZE.x - 2, Cfg.HALL_SIZE.y - 4)) * float(arch["hall_size"]))
			out["wall_h"] = _rng.randi_range(Cfg.HALL_WALL_H.x, Cfg.HALL_WALL_H.y)
			shape = ["L", "T", "irregular"][_rng.randi_range(0, 2)]
		"chapel":
			sw = _rng.randi_range(Cfg.CHAPEL_SIZE.x, Cfg.CHAPEL_SIZE.y)
			sd = _rng.randi_range(Cfg.CHAPEL_SIZE.x - 1, Cfg.CHAPEL_SIZE.y - 3)
			out["wall_h"] = _rng.randi_range(Cfg.CHAPEL_WALL_H.x, Cfg.CHAPEL_WALL_H.y)
			shape = ["T", "irregular"][_rng.randi_range(0, 1)]
		"gate":
			sw = _rng.randi_range(Cfg.GATE_SIZE.x, Cfg.GATE_SIZE.y)
			sd = _rng.randi_range(Cfg.GATE_SIZE.x - 1, Cfg.GATE_SIZE.y)
			out["wall_h"] = _rng.randi_range(Cfg.GATE_WALL_H.x, Cfg.GATE_WALL_H.y)
			shape = ["irregular", "L"][_rng.randi_range(0, 1)]
		"arcade":
			sw = _rng.randi_range(Cfg.ARCADE_LEN.x, Cfg.ARCADE_LEN.y)
			sd = _rng.randi_range(4, 7)
			out["wall_h"] = _rng.randi_range(Cfg.ARCADE_H.x, Cfg.ARCADE_H.y)
			shape = "L_strip"
		"court":
			sw = _rng.randi_range(Cfg.COURT_LEN.x, Cfg.COURT_LEN.y)
			sd = _rng.randi_range(4, 8)
			out["wall_h"] = _rng.randi_range(Cfg.COURT_H.x, Cfg.COURT_H.y)
			shape = "L_wall"
		"tower":
			sw = _rng.randi_range(Cfg.TOWER_SIZE.x, Cfg.TOWER_SIZE.y) + int(arch["tower_size"])
			sd = sw
			var th := _rng.randi_range(Cfg.TOWER_H.x, Cfg.TOWER_H.y)
			if w.kind == "BASTION" and w.structures.is_empty():
				th = _rng.randi_range(Cfg.BASTION_CENTRE_H.x, Cfg.BASTION_CENTRE_H.y)   # Bastion centre tower
			out["wall_h"] = th
		"spire":
			sw = _rng.randi_range(Cfg.SPIRE_SIZE.x, Cfg.SPIRE_SIZE.y)
			sd = sw
			out["wall_h"] = _rng.randi_range(Cfg.SPIRE_H.x, Cfg.SPIRE_H.y)
		"main_spire":
			sw = maxi(_rng.randi_range(Cfg.MAIN_SPIRE_SIZE.x, Cfg.MAIN_SPIRE_SIZE.y) + int(arch["main_size"]), 3)
			sd = sw
			var mh := roundi(float(_rng.randi_range(Cfg.MAIN_SPIRE_H.x, Cfg.MAIN_SPIRE_H.y)) * float(arch["spire_h"]))
			out["wall_h"] = mini(mh, c.top_cap - w.floor_y - 6)
	if kind not in ["tower", "spire", "main_spire"]:
		sw = maxi(int(float(sw) * scale), 4)
		sd = maxi(int(float(sd) * scale), 3)
	# Section 4: on a ward (not the summit) a tower / spire shaft leaves room for its cone under WARD_HEIGHT.
	if w.kind != Cfg.SUMMIT_KIND and kind in ["tower", "spire"]:
		out["wall_h"] = mini(int(out["wall_h"]), maxi(Cfg.WARD_HEIGHT.y - _cap_h(sw), 4))
	if kind in ["tower", "spire"] and _main_h > 0:
		out["wall_h"] = mini(int(out["wall_h"]), _main_top - Cfg.MAIN_SPIRE_OVER - int(w.floor_y))
	# Prefab style: sizes and heights on the GRID (the mask is laid out in GRID blocks). Round towers / spires (owner reference): a disc of the
	# cfg size at voxel resolution (an odd diameter keeps it symmetric), heights still on the GRID.
	var gr := maxi(Cfg.GRID, 1)
	var round_kind: bool = Cfg.ROUND_TOWERS and kind in ["tower", "spire", "main_spire"]
	if round_kind:
		shape = "disc"
		sw = sw | 1
		sd = sw
	else:
		sw = maxi(sw / gr, 1) * gr
		sd = maxi(sd / gr, 1) * gr
	out["wall_h"] = maxi(int(out["wall_h"]) / gr * gr, gr)
	out["w"] = sw
	out["d"] = sd
	out["mask"] = _mask(shape, sw, sd, 1) if round_kind else _mask(shape, sw / gr, sd / gr)
	out["shape"] = "rect" if shape == "rect" else ("L" if shape.begins_with("L") else shape)
	return out
## Footprint mask (offsets from 0,0) of a shape, then turned 0..3 quarter turns and maybe mirrored.
func _mask(shape: String, sw: int, sd: int, grid := Cfg.GRID) -> Array[Vector2i]:
	var cells := {}
	match shape:
		"disc":
			var cen := Vector2(float(sw), float(sw)) * 0.5
			for z in sw:
				for x in sw:
					if (Vector2(x, z) + Vector2(0.5, 0.5)).distance_to(cen) <= float(sw) * 0.5 + 0.2:
						cells[Vector2i(x, z)] = true
		"rect":
			for z in sd:
				for x in sw:
					cells[Vector2i(x, z)] = true
		"L":
			var cw := maxi(int(float(sw) * _rng.randf_range(0.4, 0.6)), 2)
			var cd := maxi(int(float(sd) * _rng.randf_range(0.4, 0.6)), 2)
			for z in sd:
				for x in sw:
					if not (x >= sw - cw and z < cd):
						cells[Vector2i(x, z)] = true
		"T":
			var bar := maxi(int(float(sd) * _rng.randf_range(0.35, 0.5)), 2)
			var stem := maxi(int(float(sw) * _rng.randf_range(0.35, 0.5)), 3)
			var s0 := (sw - stem) / 2 + _rng.randi_range(-1, 1)
			for z in sd:
				for x in sw:
					if z < bar or (x >= s0 and x < s0 + stem):
						cells[Vector2i(x, z)] = true
		"irregular":
			var aw := maxi(int(float(sw) * _rng.randf_range(0.55, 0.75)), 3)
			var bd := maxi(int(float(sd) * _rng.randf_range(0.5, 0.7)), 3)
			for z in sd:
				for x in aw:
					cells[Vector2i(x, z)] = true
			var bx := sw - aw
			for z in range(_rng.randi_range(0, sd - bd), sd):
				for x in range(aw - 1, aw + bx):
					if z < sd and cells.size() < sw * sd:
						cells[Vector2i(x, z)] = true
			# A bitten corner.
			var nb := _rng.randi_range(1, 2)
			for z in nb:
				for x in nb:
					cells.erase(Vector2i(x, z))
		"L_strip", "L_wall":
			var thick := 2 if shape == "L_strip" else 1
			var bend := _rng.randi_range(0, 99) < 70
			for x in sw:
				for z in thick:
					cells[Vector2i(x, z)] = true
			if bend:
				for z in sd:
					for x in thick:
						cells[Vector2i(x, z)] = true
	var turn := _rng.randi_range(0, 3)
	var mirror := _rng.randi_range(0, 1) == 1
	var out: Array[Vector2i] = []
	var lo := Vector2i(1 << 20, 1 << 20)
	for p: Vector2i in cells:
		var q := Vector2i(-p.x, p.y) if mirror else p
		for r in turn:
			q = Vector2i(-q.y, q.x)
		out.append(q)
		lo = Vector2i(mini(lo.x, q.x), mini(lo.y, q.y))
	for i in out.size():
		out[i] -= lo
	# Prefab style: the shape was laid out on the GRID (sizes / GRID); every cell becomes a GRID x GRID block.
	if grid > 1:
		var big: Array[Vector2i] = []
		for p in out:
			for dz in grid:
				for dx in grid:
					big.append(p * grid + Vector2i(dx, dz))
		out = big
	out.sort()
	return out
## Origin (voxel column) where every mask column is on the ward's inner columns (or, with `overhang`, on ward / free land columns within 2 of
## the ward, filled down to the ground), free, unused, unreserved. Tries near `near` first when given. (-1, -1) = no fit.
func _place(mask: Array[Vector2i], near: Vector2i, reach: int, cols: Dictionary, inner: Dictionary, inner_keys: Array, overhang: bool) -> Vector2i:
	var ext := Vector2i.ZERO
	for p in mask:
		ext = Vector2i(maxi(ext.x, p.x), maxi(ext.y, p.y))
	for t in Cfg.WARD_TRIES:
		var base := Vector2i.ZERO
		if near.x >= 0 and t < Cfg.WARD_TRIES / 2:
			base = near + Vector2i(_rng.randi_range(-reach, reach), _rng.randi_range(-reach, reach)) - ext / 2
		else:
			var key: int = inner_keys[_rng.randi_range(0, inner_keys.size() - 1)]
			base = Vector2i(key / sz, key % sz) - ext / 2
		# Prefab style: origins on the GRID.
		base = Vector2i(base.x - posmod(base.x, Cfg.GRID), base.y - posmod(base.y, Cfg.GRID))
		var good := true
		var outside := 0
		for p in mask:
			var v := base + p
			var key := _key(v.x, v.y)
			if not _free(v.x, v.y) or _occ.has(key) or _reserved.has(key):
				good = false
				break
			if inner.has(key):
				continue
			if overhang and (cols.has(key) or _near_ward(v, cols, 2)):
				outside += 1
				continue
			good = false
			break
		if good and outside * 2 <= mask.size():
			return base
	return Vector2i(-1, -1)
func _near_ward(v: Vector2i, cols: Dictionary, r: int) -> bool:
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if cols.has(_key(v.x + dx, v.y + dz)):
				return true
	return false
## Builds the structure into a local voxel map (Vector3i -> material), ruins it, commits it. Returns its record.
func _commit(w: RefCounted, kind: String, spec: Dictionary, mask: Array[Vector2i], origin: Vector2i, approach: Vector2i) -> Dictionary:
	var floor_y: int = w.floor_y
	var wall_h: int = spec["wall_h"]
	var mset := {}
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := Vector2i(-1, -1)
	for p in mask:
		var v := origin + p
		mset[v] = true
		lo = Vector2i(mini(lo.x, v.x), mini(lo.y, v.y))
		hi = Vector2i(maxi(hi.x, v.x), maxi(hi.y, v.y))
	var box := Rect2i(lo, hi - lo + Vector2i.ONE)
	var vox := {}
	# Foundations: every column filled from the ground up to the floor (cut into the slope, piers under an overhang).
	for v: Vector2i in mset:
		for y in range(_ground(v.x, v.y), floor_y):
			vox[Vector3i(v.x, y, v.y)] = STONE
	var dist := _edge_dist(mset)
	var roof := _rng.randi_range(0, 99) >= Cfg.ROOF_MISSING_PCT
	var door_dir := _axis(Vector2(approach - box.get_center()))
	var top_h := wall_h
	match kind:
		"spire", "main_spire":
			wall_h = _unique_tower(box.size.x, wall_h, _spire_cap(kind, floor_y))
			top_h = _spire(vox, mset, dist, floor_y, wall_h, box, kind == "main_spire", roof or kind == "main_spire")
			if kind == "main_spire":
				_main_h = wall_h
				_main_top = floor_y + wall_h
		"tower":
			wall_h = _unique_tower(box.size.x, wall_h, _spire_cap(kind, floor_y))
			# Crenels when open, else a cone cap over an eave lip (castle_ref.png), like the spires.
			top_h = _shell(vox, mset, dist, floor_y, wall_h, false, not roof)
			if roof:
				top_h = maxi(top_h, _top_cap(vox, box, floor_y + wall_h) - floor_y)
			if not Cfg.ROUND_TOWERS:
				_corner_accents(vox, box, floor_y + wall_h - 1)
		"arcade":
			top_h = _arcade(vox, mset, floor_y, wall_h, roof)
		"court":
			for v: Vector2i in mset:
				var crenel := 1 if (v.x + v.y) % 3 == 0 else 0
				for y in range(floor_y, floor_y + wall_h + crenel):
					vox[Vector3i(v.x, y, v.y)] = STONE
		_:
			var roofed := roof
			if w.kind == "HALL" and kind == "hall":
				roofed = false
			top_h = _shell(vox, mset, dist, floor_y, wall_h, roofed, false)
			if kind == "hall" or kind == "chapel":
				_windows(vox, mset, dist, floor_y, wall_h)
			if w.kind == "HALL" and kind == "hall":
				_hall_columns(vox, mset, dist, floor_y, wall_h, box)
			if kind == "chapel":
				# Small spire on the chapel front (the cell furthest along the door direction).
				var front := _extreme(mset, door_dir)
				top_h = maxi(top_h, _small_spire(vox, front, floor_y + wall_h))
	if kind in ["gate", "hall", "chapel", "tower"]:
		var door := _door(vox, mset, door_dir, floor_y, mini(wall_h - 1, 4 if kind == "gate" else 3), kind == "gate")
		if kind == "gate" or (w.gate.x < 0 and door.x >= 0):
			w.gate = door
			# Passage kept clear out of the door.
			for k in range(1, Cfg.DOOR_CLEAR_VOX + 1):
				var o := door + door_dir * k
				_reserved[_key(o.x, o.y)] = true
	# Voxels the stamp will refuse (path columns, prefab / paint columns, water, out of range) go first, so the support pass below sees what
	# is really built (a roof over a refused shaft column would float).
	for p: Vector3i in vox.keys():
		if p.y < 0 or p.y > c.top_cap or not _free(p.x, p.z):
			vox.erase(p)
	# A ward's first structure (its main building) and its gatehouses stay intact (owner: the wards read as buildings, not rubble).
	var removed := 0 if (w.structures.is_empty() or kind == "gate") else _ruin(vox, mset, floor_y, kind)
	# Section 4: nothing on a ward rises over WARD_HEIGHT (a roof / cone that would is cut there, a snapped top).
	if w.kind != Cfg.SUMMIT_KIND:
		for p: Vector3i in vox.keys():
			if p.y >= floor_y + Cfg.WARD_HEIGHT.y:
				vox.erase(p)
				removed += 1
	removed += _drop_unsupported(vox, floor_y)
	_rubble(vox, box, floor_y, removed)
	if (kind == "hall" or kind == "court") and not roof and _rng.randi_range(0, 99) < Cfg.TREE_PCT:
		_tree(vox, mset, dist, floor_y)
	var top := 0
	for p: Vector3i in vox:
		if _put(p.x, p.z, p.y, vox[p]):
			written += 1
			top = maxi(top, p.y + 1 - floor_y)
	for v: Vector2i in mset:
		var key := _key(v.x, v.y)
		_occ[key] = true
		layout_cols[key] = true
	w.tallest = maxi(w.tallest, top)
	if kind in ["tower", "spire", "main_spire"]:
		c.towers.append(Vector2i(box.size.x, wall_h))
		# C6: absolute shaft tops (the dominant spire's apart).
		if kind == "main_spire":
			c.main_top = floor_y + wall_h
		else:
			c.tower_tops.append(floor_y + wall_h)
	return {"kind": kind, "shape": spec["shape"], "box": box, "height": top_h, "size": box.size}
## C6 cap of a tower / spire shaft (above its floor): MAIN_SPIRE_OVER under the dominant spire's shaft top; none for the dominant spire itself.
func _spire_cap(kind: String, floor_y: int) -> int:
	if kind == "main_spire" or _main_h <= 0:
		return 1 << 20
	return _main_top - Cfg.MAIN_SPIRE_OVER - floor_y
## Next free height for a tower / spire of this size (no two share size and height).
## `cap` (C6): the highest height allowed (the dominant spire margin); a taken height moves down first, then up while it stays under the cap.
func _unique_tower(size: int, h: int, cap := 1 << 20) -> int:
	var hh := clampi(h, 4, maxi(cap, 4))
	var k := 0
	while _seen_towers.has(Vector2i(size, hh)):
		k += 1
		var down := hh - k * Cfg.GRID
		var up := hh + k * Cfg.GRID
		if down >= 4 and not _seen_towers.has(Vector2i(size, down)):
			hh = down
			break
		if up <= cap and not _seen_towers.has(Vector2i(size, up)):
			hh = up
			break
		if down < 4 and up > cap:
			hh = up   # no free height under the cap: uniqueness wins
			break
	_seen_towers[Vector2i(size, hh)] = true
	return hh
## Chebyshev-free 4-neighbour distance to the mask edge (1 = edge column).
func _edge_dist(mset: Dictionary) -> Dictionary:
	var dist := {}
	var queue: Array[Vector2i] = []
	for v: Vector2i in mset:
		for d in DIRS:
			if not mset.has(v + d):
				dist[v] = 1
				queue.append(v)
				break
	var qi := 0
	while qi < queue.size():
		var v: Vector2i = queue[qi]
		qi += 1
		for d in DIRS:
			var n: Vector2i = v + d
			if mset.has(n) and not dist.has(n):
				dist[n] = int(dist[v]) + 1
				queue.append(n)
	return dist
static func _axis(v: Vector2) -> Vector2i:
	if v.length_squared() < 0.0001:
		return Vector2i(0, 1)
	if absf(v.x) >= absf(v.y):
		return Vector2i(1 if v.x >= 0.0 else -1, 0)
	return Vector2i(0, 1 if v.y >= 0.0 else -1)
## Mask column furthest along `dir` (ties: lowest lateral).
func _extreme(mset: Dictionary, dir: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var bs := -(1 << 30)
	var keys: Array = mset.keys()
	keys.sort()
	for v: Vector2i in keys:
		var s := v.x * dir.x + v.y * dir.y
		if s > bs:
			bs = s
			best = v
	return best
## Hollow walls on the mask edge, paved floor inside, steep roof (ROOF_PITCH per voxel in, 2-voxel shell). Returns the height reached.
## Prefab style: walls GRID thick, crenels one GRID block every other, roof a solid stepped gable along the long side of the footprint (like
## the village roofs: one step of ROOF_PITCH per voxel in from a long edge, the ridge along the middle).
func _shell(vox: Dictionary, mset: Dictionary, dist: Dictionary, floor_y: int, wall_h: int, roof: bool, crenel: bool) -> int:
	var top := wall_h
	var gr := maxi(Cfg.GRID, 1)
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := Vector2i(-(1 << 20), -(1 << 20))
	for v: Vector2i in mset:
		lo = Vector2i(mini(lo.x, v.x), mini(lo.y, v.y))
		hi = Vector2i(maxi(hi.x, v.x), maxi(hi.y, v.y))
	var long_x := (hi.x - lo.x) >= (hi.y - lo.y)
	for v: Vector2i in mset:
		var dd: int = dist[v]
		if dd <= gr:
			var extra := gr if crenel and not roof and dd == 1 and ((v.x / gr + v.y / gr) % 2) == 0 else 0
			for y in range(floor_y, floor_y + wall_h + extra):
				vox[Vector3i(v.x, y, v.y)] = STONE
		else:
			vox[Vector3i(v.x, floor_y - 1, v.y)] = STONE
		if roof:
			# Distance in from the nearer long edge of the footprint (1 = on it).
			var d := (mini(v.y - lo.y, hi.y - v.y) if long_x else mini(v.x - lo.x, hi.x - v.x)) + 1
			var rt := floor_y + wall_h + Cfg.ROOF_PITCH * d
			for y in range(floor_y + wall_h, rt):
				vox[Vector3i(v.x, y, v.y)] = ROOF
			top = maxi(top, rt - floor_y)
	return top
## Solid thin spire (tapered for the dominant one), cone cap (castle_ref.png).
func _spire(vox: Dictionary, mset: Dictionary, dist: Dictionary, floor_y: int, h: int, box: Rect2i, main: bool, roof: bool) -> int:
	var top := h
	var rings := maxi((box.size.x + 1) / 2, 1)
	for v: Vector2i in mset:
		var dd: int = dist[v]
		var ch := h
		if main:
			# Taper: outer ring stops at 55% of the height, the core runs to the top under a wide cone. Hollow below the taper.
			if dd == 1 and rings > 1:
				ch = int(float(h) * 0.55)
			if ch < h:
				# Taper ledges carry a short hipped roof row (the lower roofs of the keep in the reference).
				vox[Vector3i(v.x, floor_y + ch, v.y)] = ROOF
				top = maxi(top, ch + 1)
		for y in range(floor_y, floor_y + ch):
			if main and dd > 1 and y < floor_y + int(float(h) * 0.5) and dd < rings:
				continue
			vox[Vector3i(v.x, y, v.y)] = STONE
	if roof:
		# The dominant spire keeps its cone on the part of the shaft that runs to the top; the others get the stepped prefab cap.
		var shrink := mini(1, rings - 1) if main else 0
		if main:
			if Cfg.ROUND_TOWERS:
				top = maxi(top, _round_cone(vox, box.grow(-shrink), floor_y + h) - floor_y)
			else:
				top = maxi(top, _cone(vox, box.grow(-shrink), floor_y + h) - floor_y)
		else:
			top = maxi(top, _top_cap(vox, box, floor_y + h) - floor_y)
			if not Cfg.ROUND_TOWERS:
				_corner_accents(vox, box, floor_y + h - 1)
	return top
## The roof of a tower / spire: a round slate cone (ROUND_TOWERS, owner reference) or the stepped square prefab cap.
func _top_cap(vox: Dictionary, box: Rect2i, base_y: int) -> int:
	return _round_cone(vox, box, base_y) if Cfg.ROUND_TOWERS else _cap(vox, box, base_y)
## Round cone over a round shaft (diameter = box side): an eave lip one wider, then discs shrinking one voxel of radius every CONE_PITCH rows,
## then a CONE_TIP needle. Returns the first y above it.
func _round_cone(vox: Dictionary, box: Rect2i, base_y: int) -> int:
	var cen := Vector2(box.position) + Vector2(box.size) * 0.5
	var r := float(box.size.x) * 0.5
	var y := base_y
	for v in _disc(cen, r + 1.0):
		vox[Vector3i(v.x, y, v.y)] = ROOF
	y += 1
	var rr := r
	while rr > 0.9:
		for k in Cfg.CONE_PITCH:
			for v in _disc(cen, rr):
				vox[Vector3i(v.x, y, v.y)] = ROOF
			y += 1
		rr -= 1.0
	var tip := Vector2i(floori(cen.x), floori(cen.y))
	for k in Cfg.CONE_TIP:
		vox[Vector3i(tip.x, y, tip.y)] = ROOF
		y += 1
	return y
## Voxel columns whose centres lie within r of `cen` (voxel coordinates).
static func _disc(cen: Vector2, r: float) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in range(floori(cen.y - r) - 1, ceili(cen.y + r) + 1):
		for x in range(floori(cen.x - r) - 1, ceili(cen.x + r) + 1):
			if (Vector2(x, z) + Vector2(0.5, 0.5)).distance_to(cen) <= r + 0.2:
				out.append(Vector2i(x, z))
	return out
## Prefab style cap (the village roof steps): an eave lip one wider per side, then the shaft square, shrinking one voxel per side each row
## down to 2 x 2 (or 1 x 1), solid. Returns the first y above it.
func _cap(vox: Dictionary, box: Rect2i, base_y: int) -> int:
	var y := base_y
	for v in _rect_cells(box.grow(1)):
		vox[Vector3i(v.x, y, v.y)] = ROOF
	y += 1
	var r := box
	while r.size.x > 0 and r.size.y > 0:
		for v in _rect_cells(r):
			vox[Vector3i(v.x, y, v.y)] = ROOF
		y += 1
		if r.size.x <= 2 or r.size.y <= 2:
			break
		r = r.grow(-1)
	return y
## Prefab accent (the elite tower's orange corner blocks): the four corner columns of `box` at height y take the accent material.
func _corner_accents(vox: Dictionary, box: Rect2i, y: int) -> void:
	for v in [box.position, Vector2i(box.end.x - 1, box.position.y), Vector2i(box.position.x, box.end.y - 1), box.end - Vector2i.ONE]:
		var p := Vector3i(v.x, y, v.y)
		if vox.has(p) and vox[p] == STONE:
			vox[p] = ACCENT
## Rows a _cap over a shaft of side `s` takes (eave lip, then s, s - 2, ... down to 2).
static func _cap_h(s: int) -> int:
	if Cfg.ROUND_TOWERS:
		return 1 + ceili(float(s) * 0.5 - 0.9) * Cfg.CONE_PITCH + Cfg.CONE_TIP
	return 1 + maxi((s + 1) / 2, 1)
## Rows a _cone over a shaft of side `s` takes (eave lip, the shrinking squares, the tip).
static func _cone_h(s: int) -> int:
	return 1 + (s / 2) * Cfg.CONE_PITCH + Cfg.CONE_TIP + (1 if s <= 2 else 0)
## Pointed cone over a square shaft top `top_box`, from `base_y`: an eave lip CONE_LIP wider per side, then the square shrinks one voxel per side
## every CONE_PITCH rows down to 1x1, then a CONE_TIP needle. Returns the first y above the cone.
func _cone(vox: Dictionary, top_box: Rect2i, base_y: int) -> int:
	var y := base_y
	var r := top_box.grow(Cfg.CONE_LIP)
	for v in _rect_cells(r):
		vox[Vector3i(v.x, y, v.y)] = ROOF
	y += 1
	r = top_box
	while r.size.x > 1 and r.size.y > 1:
		for k in Cfg.CONE_PITCH:
			for v in _rect_cells(r):
				vox[Vector3i(v.x, y, v.y)] = ROOF
			y += 1
		r = r.grow(-1)
		if r.size.x <= 0 or r.size.y <= 0:
			r = Rect2i(r.position, Vector2i.ONE)
	var tip := r.get_center() if r.size.x > 1 else r.position
	for k in Cfg.CONE_TIP + (1 if top_box.size.x <= 2 else 0):
		vox[Vector3i(tip.x, y, tip.y)] = ROOF
		y += 1
	return y
static func _rect_cells(r: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for z in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			out.append(Vector2i(x, z))
	return out
func _small_spire(vox: Dictionary, at: Vector2i, base_y: int) -> int:
	var h := _rng.randi_range(4, 8)
	for y in range(base_y, base_y + h):
		vox[Vector3i(at.x, y, at.y)] = STONE
	for y in range(base_y + h, base_y + h + 3):
		vox[Vector3i(at.x, y, at.y)] = ROOF
	return base_y + h + 3
## Piers every 2nd column along the strip, a lintel row on top, a thin roof (or none).
## Colonnade (owner reference: a ruined arcade of round arches): bays of ARCADE_BAY voxels along the strip, a GRID-wide pier then an opening
## whose underside rises towards the middle (a round arch), a 2-row entablature on top, a thin roof (or none).
func _arcade(vox: Dictionary, mset: Dictionary, floor_y: int, h: int, roof: bool) -> int:
	var bay := Cfg.ARCADE_BAY
	for v: Vector2i in mset:
		var p := posmod(v.x + v.y, bay)
		var top := floor_y + h + 2
		var under := floor_y
		if p >= Cfg.GRID:
			# Opening: distance to the nearer pier, 1 at the sides.
			var d := mini(p - Cfg.GRID + 1, bay - p)
			under = floor_y + h - 2 + mini(d - 1, 2)
		for y in range(under, top):
			vox[Vector3i(v.x, y, v.y)] = STONE
		if roof:
			vox[Vector3i(v.x, top, v.y)] = ROOF
	return h + (3 if roof else 2)
## Arched window rows (castle_ref.png halls): on straight wall runs (both neighbours along the run are wall too; corners stay solid) an opening
## WINDOW_W wide every WINDOW_EVERY voxels, from WINDOW_SILL above the floor, WINDOW_H tall, its top row open in the middle column only.
func _windows(vox: Dictionary, mset: Dictionary, dist: Dictionary, floor_y: int, wall_h: int) -> void:
	if wall_h < Cfg.WINDOW_MIN_WALL:
		return
	var wh := mini(Cfg.WINDOW_H, wall_h - Cfg.WINDOW_SILL - 1)
	if wh < 2:
		return
	for v: Vector2i in mset:
		if int(dist[v]) != 1:
			continue
		var along := 0
		if int(dist.get(v + Vector2i(1, 0), 0)) == 1 and int(dist.get(v - Vector2i(1, 0), 0)) == 1:
			along = v.x
		elif int(dist.get(v + Vector2i(0, 1), 0)) == 1 and int(dist.get(v - Vector2i(0, 1), 0)) == 1:
			along = v.y
		else:
			continue
		var ph := posmod(along, Cfg.WINDOW_EVERY)
		if ph >= Cfg.WINDOW_W:
			continue
		var y0 := floor_y + Cfg.WINDOW_SILL
		for y in range(y0, y0 + wh - 1):
			vox.erase(Vector3i(v.x, y, v.y))
		if ph == Cfg.WINDOW_W / 2:
			vox.erase(Vector3i(v.x, y0 + wh - 1, v.y))
## Ruined Hall: free-standing columns in the roofless nave, and one roofed bay at one end.
func _hall_columns(vox: Dictionary, mset: Dictionary, dist: Dictionary, floor_y: int, wall_h: int, box: Rect2i) -> void:
	var long_x := box.size.x >= box.size.y
	for v: Vector2i in mset:
		var dd: int = dist[v]
		if dd >= 2 and (v.x % 3 == 0) and (v.y % 3 == 0):
			for y in range(floor_y, floor_y + wall_h - _rng.randi_range(0, 3)):
				vox[Vector3i(v.x, y, v.y)] = STONE
		var along := (v.x - box.position.x) if long_x else (v.y - box.position.y)
		var span := box.size.x if long_x else box.size.y
		if along * 10 < span * 3:
			var rt := floor_y + wall_h + Cfg.ROOF_PITCH * dd
			for y in range(maxi(floor_y + wall_h, rt - 2), rt):
				vox[Vector3i(v.x, y, v.y)] = ROOF
## Door opening (2 wide) in the wall facing `dir`. Returns the door column.
func _door(vox: Dictionary, mset: Dictionary, dir: Vector2i, floor_y: int, h: int, through: bool) -> Vector2i:
	var face: Array[Vector2i] = []
	for v: Vector2i in mset:
		if not mset.has(v + dir):
			face.append(v)
	if face.is_empty():
		return Vector2i(-1, -1)
	face.sort()
	var mid: Vector2i = face[face.size() / 2]
	var lat := Vector2i(absi(dir.y), absi(dir.x))
	for v in [mid, mid + lat]:
		for y in range(floor_y, floor_y + maxi(h, 2)):
			vox.erase(Vector3i(v.x, y, v.y))
		if through:
			# Gatehouse: the passage runs through to the far wall.
			var inn: Vector2i = v - dir
			while mset.has(inn):
				for y in range(floor_y, floor_y + maxi(h, 2)):
					vox.erase(Vector3i(inn.x, y, inn.y))
				inn -= dir
	return mid + dir
## Top-down ruin by low-frequency noise. Foundations (below the floor) stay. Returns the removed count.
func _ruin(vox: Dictionary, mset: Dictionary, floor_y: int, kind: String) -> int:
	if kind == "main_spire" or _rng.randi_range(0, 99) < Cfg.INTACT_PCT:
		return 0
	var amount := minf(_rng.randf_range(Cfg.RUIN_AMOUNT.x, Cfg.RUIN_AMOUNT.y) + float(Cfg.ARCHETYPES[c.archetype]["ruin"]), 0.95)
	var hmax := 0
	for p: Vector3i in vox:
		hmax = maxi(hmax, p.y - floor_y + 1)
	if hmax <= 2:
		return 0
	var salt := _rng.randi_range(1, 9999)
	var cut := {}
	var gr := maxi(Cfg.GRID, 1)
	for v: Vector2i in mset:
		# Prefab style: the cut is one height per GRID block, a multiple of GRID (stepped broken tops, no per-column noise).
		var bv := Vector2i(v.x / gr * gr, v.y / gr * gr)
		var n: float = c._vnoise(float(bv.x), float(bv.y), Cfg.RUIN_CELLS * 2.0, 200 + salt)
		var n2: float = c._vnoise(float(bv.x), float(bv.y), Cfg.RUIN_CELLS * 0.7, 300 + salt)
		var lose := amount * clampf(n * 0.75 + n2 * 0.45, 0.0, 1.0)
		var keep := maxi(hmax - roundi(float(hmax) * lose), 1)
		cut[v] = floor_y + maxi(keep / gr * gr, gr)
	var removed := 0
	var keys: Array = vox.keys()
	for p: Vector3i in keys:
		var v := Vector2i(p.x, p.z)
		if p.y < floor_y or not cut.has(v):
			continue
		if p.y >= int(cut[v]):
			vox.erase(p)
			removed += 1
	# A roof whose walls lost a lot goes with them.
	if amount > 0.6:
		for p: Vector3i in vox.keys():
			if vox[p] == ROOF:
				vox.erase(p)
				removed += 1
	# Moss on cut tops, a whole GRID block at a time (clumps, not dots).
	for v: Vector2i in mset:
		var t := int(cut[v]) - 1
		if vox.get(Vector3i(v.x, t, v.y), 0) == STONE and _h01(v.x / gr, v.y / gr, 83 + salt) < float(Cfg.MOSS_PCT) / 100.0:
			vox[Vector3i(v.x, t, v.y)] = BUSH
	return removed
## CORE "no floating voxels": after the ruin, every voxel of the structure not connected (6 neighbours) to its foundations / floor
## (y <= floor_y) falls (eave rings and roof bits over a cut shaft). Returns the count removed.
func _drop_unsupported(vox: Dictionary, floor_y: int) -> int:
	var seen := {}
	var q: Array[Vector3i] = []
	for p: Vector3i in vox:
		if p.y <= floor_y:
			seen[p] = true
			q.append(p)
	var steps: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
	var qi := 0
	while qi < q.size():
		var p: Vector3i = q[qi]
		qi += 1
		for s in steps:
			var n: Vector3i = p + s
			if vox.has(n) and not seen.has(n):
				seen[n] = true
				q.append(n)
	var removed := 0
	for p: Vector3i in vox.keys():
		if not seen.has(p):
			vox.erase(p)
			removed += 1
	return removed
## Fallen stone (and moss) on the ground around the structure.
func _rubble(vox: Dictionary, box: Rect2i, floor_y: int, removed: int) -> void:
	# Prefab style: a few GRID x GRID rubble blocks, one voxel high, on the GRID.
	var n := removed * Cfg.RUBBLE_PER_100 / 100
	var g := box.grow(Cfg.RUBBLE_REACH)
	var gr := maxi(Cfg.GRID, 1)
	for k in n:
		var v := Vector2i(_rng.randi_range(g.position.x, g.end.x - 1), _rng.randi_range(g.position.y, g.end.y - 1))
		v = Vector2i(v.x - posmod(v.x, gr), v.y - posmod(v.y, gr))
		var y := _ground(v.x, v.y)
		if absi(y - floor_y) > 2:
			continue
		var ok := true
		for dz in gr:
			for dx in gr:
				var w := v + Vector2i(dx, dz)
				var key := _key(w.x, w.y)
				if not _free(w.x, w.y) or _reserved.has(key) or _occ.has(key) or _cols.has(key) or box.has_point(w) or _ground(w.x, w.y) != y \
						or vox.has(Vector3i(w.x, y, w.y)):
					ok = false
		if not ok:
			continue
		var m := BUSH if _rng.randi_range(0, 99) < Cfg.MOSS_PCT else STONE
		for dz in gr:
			for dx in gr:
				vox[Vector3i(v.x + dx, y, v.y + dz)] = m
func _tree(vox: Dictionary, mset: Dictionary, dist: Dictionary, floor_y: int) -> void:
	var inner: Array[Vector2i] = []
	for v: Vector2i in mset:
		if int(dist[v]) >= 3:
			inner.append(v)
	if inner.is_empty():
		return
	inner.sort()
	var at: Vector2i = inner[_rng.randi_range(0, inner.size() - 1)]
	var h := _rng.randi_range(4, 7)
	for y in range(floor_y, floor_y + h):
		vox[Vector3i(at.x, y, at.y)] = WOOD
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for y in range(floor_y + h - 1, floor_y + h + 1):
				if dx == 0 and dz == 0 and y < floor_y + h:
					continue
				vox[Vector3i(at.x + dx, y, at.y + dz)] = BUSH
	vox[Vector3i(at.x, floor_y + h + 1, at.y)] = BUSH
# --- bridges --------------------------------------------------------------------------------------------------------------
## Arched bridges between rock blocks: candidate cell pairs (a, b) on one axis, same height >= the L3 floor, BRIDGE_SPAN_CELLS apart, every cell
## between them land and >= BRIDGE_CLEAR lower. Longest first (hash tie-break), every column of the bridge free, BRIDGE_GAP_CELLS between bridges.
func _bridges() -> void:
	var low_floor: int = c.foot + int(c.layer_rel[3])
	var cands: Array = []
	var r: Rect2i = c.zone_rect
	for iz in range(r.position.y, r.end.y):
		for ix in range(r.position.x, r.end.x):
			var a := Vector2i(ix, iz)
			if c.zone[iz * c.nx + ix] == 0 or not c.is_land(a):
				continue
			var ha: int = c.height(a)
			if ha < low_floor:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				for k in range(Cfg.BRIDGE_SPAN_CELLS.x, Cfg.BRIDGE_SPAN_CELLS.y + 1):
					var b: Vector2i = a + d * k
					if not c.in_grid(b) or not c.is_land(b) or c.height(b) != ha:
						continue
					var clear := true
					for m in range(1, k):
						var mc: Vector2i = a + d * m
						if not c.is_land(mc) or c.height(mc) > ha - Cfg.BRIDGE_CLEAR:
							clear = false
							break
					if clear:
						cands.append([k * 1000 + int(_h01(a.x, a.y, 461 + k) * 999.0), a, b, d])
	cands.sort_custom(func(p: Array, q: Array) -> bool:
		if p[0] != q[0]:
			return p[0] > q[0]
		return (p[1] as Vector2i) < (q[1] as Vector2i))
	for cand: Array in cands:
		if bridges.size() >= Cfg.BRIDGES:
			break
		var a: Vector2i = cand[1]
		var b: Vector2i = cand[2]
		var mid := (a + b) / 2
		var near := false
		for br: Array in bridges:
			var m2: Vector2i = ((br[0] as Vector2i) + (br[1] as Vector2i)) / 2
			if absi(m2.x - mid.x) + absi(m2.y - mid.y) < Cfg.BRIDGE_GAP_CELLS:
				near = true
		if not near and _bridge(a, b, cand[3]):
			bridges.append([a, b])
## One bridge from cell a to cell b along d (positive axis). false (nothing written) when a column is not free.
func _bridge(a: Vector2i, b: Vector2i, d: Vector2i) -> bool:
	var deck: int = c.height(a)                   # walking surface, top voxel at deck - 1
	var span := (b.x - a.x + b.y - a.y - 1) * cv  # gap voxels between the two cells
	var start := (a.x + 1) * cv if d.x != 0 else (a.y + 1) * cv
	var lane := a.y * cv if d.x != 0 else a.x * cv
	var cols: Array[Vector2i] = []
	for t in span:
		for l in cv:
			var v := Vector2i(start + t, lane + l) if d.x != 0 else Vector2i(lane + l, start + t)
			var key := _key(v.x, v.y)
			if not _free(v.x, v.y) or _occ.has(key) or _reserved.has(key) or _cols.has(key):
				return false
			cols.append(v)
	var bays := maxi(1, roundi(float(span) / float(_rng.randi_range(Cfg.BRIDGE_BAY.x, Cfg.BRIDGE_BAY.y))))
	# C1: no bay (span between supports) longer than GALLERY_SPAN_MAX.
	while float(span) / float(bays) > float(Cfg.GALLERY_SPAN_MAX):
		bays += 1
	var bay := float(span) / float(bays)
	var half := bay * 0.5
	for v in cols:
		var t := (v.x if d.x != 0 else v.y) - start
		var l := (v.y if d.x != 0 else v.x) - lane
		# Distance to the nearest bay boundary (0 and span are the rock faces, the others piers).
		var j := roundi((float(t) + 0.5) / bay)
		var s := absf(float(t) + 0.5 - float(j) * bay)
		var g := _ground(v.x, v.y)
		var lo := deck - 2
		if j > 0 and j < bays and s < float(Cfg.BRIDGE_PIER) * 0.5:
			lo = g                                 # pier down to the ground
		else:
			# Round arch: radius = half the bay, crown under the deck mid-bay, springing at the piers.
			var rise := mini(roundi(half), deck - 2 - g)
			var off := clampf(half - s, 0.0, float(rise))
			lo = deck - 2 - roundi(float(rise) - sqrt(maxf(float(rise * rise) - off * off, 0.0)))
		for y in range(maxi(lo, g), deck):
			if _put(v.x, v.y, y, WOOD if y == deck - 1 else STONE):   # plank deck (prefab wood accent)
				written += 1
		if (l == 0 or l == cv - 1) and _h01(v.x, v.y, 467) >= float(Cfg.LEDGE_BREAK_PCT) / 200.0:
			if _put(v.x, v.y, deck, STONE):
				written += 1
		_reserved[_key(v.x, v.y)] = true
	return true
# --- trees ----------------------------------------------------------------------------------------------------------------
## Groves at the foot and on the low ledges (zone cells no higher than the L3 floor, flat, off wards / spines / bridges / paths).
func _foot_trees() -> void:
	var top: int = c.foot + int(c.layer_rel[3])
	var ward_cells := {}
	for w in c.all_wards():
		for cell: Vector2i in w.cells:
			ward_cells[cell] = true
	var placed: Array[Vector2i] = []
	var r: Rect2i = c.zone_rect
	for iz in range(r.position.y, r.end.y):
		for ix in range(r.position.x, r.end.x):
			var a := Vector2i(ix, iz)
			var i: int = iz * c.nx + ix
			if c.zone[i] == 0 or not c.is_land(a) or c.spine_mask[i] == 1 or ward_cells.has(a):
				continue
			var h: int = c.height(a)
			if h > top:
				continue
			var flat := true
			for d in DIRS:
				var n: Vector2i = a + d
				if not c.in_grid(n) or absi(c.height(n) - h) > 1:
					flat = false
			if not flat:
				continue
			if c._vnoise(float(ix * cv), float(iz * cv), 14.0, 457) <= 1.0 - float(Cfg.FOOT_TREE_PCT) / 100.0:
				continue
			var at := Vector2i(ix * cv + 1 + int(_h01(ix, iz, 463) * float(cv - 2)), iz * cv + 1 + int(_h01(iz, ix, 465) * float(cv - 2)))
			var far := true
			for p in placed:
				if absi(p.x - at.x) + absi(p.y - at.y) < Cfg.FOOT_TREE_SPACING:
					far = false
					break
			if far and _foot_tree(at, _ground(at.x, at.y)):
				placed.append(at)
				trees += 1
## Pine (stacked shrinking squares), round crown, or blossom (wide pink crown, owner reference). false when a column is taken.
func _foot_tree(at: Vector2i, g: int) -> bool:
	var roll := _h01(at.x, at.y, 471) * 100.0
	var kind := "blossom" if roll < float(Cfg.BLOSSOM_PCT) else ("pine" if roll < float(Cfg.BLOSSOM_PCT + Cfg.PINE_PCT) else "round")
	var h := Cfg.FOOT_TREE_H.x + int(_h01(at.x, at.y, 473) * float(Cfg.FOOT_TREE_H.y - Cfg.FOOT_TREE_H.x + 1))
	var vox := {}
	var trunk := 2 if kind == "pine" else maxi(h - 3, 2)
	for y in range(g, g + trunk):
		vox[Vector3i(at.x, y, at.y)] = WOOD
	match kind:
		"pine":
			# Layers of radius 2, 1, 0, two rows each (more when tall).
			var y := g + trunk
			var rows := maxi(h / 3, 1)
			for rad in [2, 1, 0]:
				for k in rows:
					for dz in range(-rad, rad + 1):
						for dx in range(-rad, rad + 1):
							if rad == 2 and absi(dx) == 2 and absi(dz) == 2:
								continue
							vox[Vector3i(at.x + dx, y, at.y + dz)] = BUSH
					y += 1
			vox[Vector3i(at.x, y, at.y)] = BUSH
		"round":
			for y in range(g + trunk - 1, g + trunk + 2):
				for dz in range(-1, 2):
					for dx in range(-1, 2):
						vox[Vector3i(at.x + dx, y, at.y + dz)] = BUSH
			vox[Vector3i(at.x, g + trunk + 2, at.y)] = BUSH
		_:
			for y in range(g + trunk, g + trunk + 2):
				for dz in range(-2, 3):
					for dx in range(-2, 3):
						if absi(dx) == 2 and absi(dz) == 2:
							continue
						vox[Vector3i(at.x + dx, y, at.y + dz)] = BLOSSOM
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					vox[Vector3i(at.x + dx, g + trunk + 2, at.y + dz)] = BLOSSOM
	for p: Vector3i in vox:
		var key := _key(p.x, p.z)
		if not _free(p.x, p.z) or _occ.has(key) or _reserved.has(key) or _cols.has(key):
			return false
	for p: Vector3i in vox:
		if _put(p.x, p.z, p.y, vox[p]):
			written += 1
			detail_written += 1
	for p: Vector3i in vox:
		_reserved[_key(p.x, p.z)] = true
	return true
# --- retaining walls ------------------------------------------------------------------------------------------------------
## Every ward column on the ward edge that looks down onto lower ground (>= 3) gets a stone face (3-8 deep, stepped with the ground below) and a
## parapet (crenels irregular). Runs broken where the edge noise says so.
func _retaining(w: RefCounted) -> void:
	var cells := {}
	for cell: Vector2i in w.cells:
		cells[cell] = true
	var floor_y: int = w.floor_y
	for cell: Vector2i in w.cells:
		for d in DIRS:
			var nb: Vector2i = cell + d
			if cells.has(nb):
				continue
			var low := 0
			if c.is_land(nb):
				low = c.height(nb)
			if floor_y - low < 3:
				continue
			for k in cv:
				var vx := 0
				var vz := 0
				if d.x != 0:
					vx = cell.x * cv + (cv - 1 if d.x > 0 else 0)
					vz = cell.y * cv + k
				else:
					vz = cell.y * cv + (cv - 1 if d.y > 0 else 0)
					vx = cell.x * cv + k
				var key := _key(vx, vz)
				if _occ.has(key) or _reserved.has(key):
					continue
				var brk: float = c._vnoise(float(vx), float(vz), 6.0, 401)
				if brk < float(Cfg.LEDGE_BREAK_PCT) / 100.0 * 0.6:
					# Section 1: a collapsed run. Some are breaches (rubble ramp from near the floor down the face), the rest a low rubble slope.
					_rubble_ramp(vx, vz, d, floor_y, low)
					continue
				var depth := Cfg.RETAIN_HEIGHT.x + int(c._vnoise(float(vx), float(vz), 5.0, 409) * float(Cfg.RETAIN_HEIGHT.y - Cfg.RETAIN_HEIGHT.x + 1))
				for y in range(maxi(floor_y - depth, low), floor_y):
					if _put(vx, vz, y, STONE):
						written += 1
				if brk < float(Cfg.LEDGE_BREAK_PCT) / 100.0:
					continue
				if _put(vx, vz, floor_y, STONE):
					written += 1
				if ((vx / Cfg.GRID + vz / Cfg.GRID) % 2) == 0:   # crenels in GRID blocks
					if _put(vx, vz, floor_y + 1, STONE):
						written += 1
## Arch over a way (owner reference: arched gates): every voxel column of the index `cells` gets stone from its underside up to `top_y`. The
## underside is ARCH_CLEAR over `base_y` at the opening's sides and rises (up to 2) towards the middle (distance to the nearest column outside
## the opening). Over a path column only when ARCH_CLEAR above the path floor (never over a tunnel); elsewhere as any castle voxel.
func _arch_over(cells: Array, base_y: int, top_y: int) -> void:
	var set := {}
	for cell: Vector2i in cells:
		set[cell] = true
	var inside := func(vx: int, vz: int) -> bool: return set.has(Vector2i(vx / cv, vz / cv))
	for cell: Vector2i in cells:
		for dz in cv:
			for dx in cv:
				var vx := cell.x * cv + dx
				var vz := cell.y * cv + dz
				var d := 3
				for s in range(1, 3):
					for dd in DIRS:
						if not inside.call(vx + dd.x * s, vz + dd.y * s):
							d = mini(d, s)
				var under := base_y + Cfg.ARCH_CLEAR + mini(d - 1, 2)
				for y in range(under, top_y):
					if _put_arch(vx, vz, y, STONE):
						written += 1
## _put, but a path column takes the voxel when it is ARCH_CLEAR above the path floor (an arch over the way).
func _put_arch(vx: int, vz: int, y: int, m: int) -> bool:
	var key := _key(vx, vz)
	if not stamp._path_cols.has(key):
		return _put(vx, vz, y, m)
	if y < int(stamp._path_floor.get(key, 1 << 20)) + Cfg.ARCH_CLEAR or y > c.top_cap or stamp._cols.has(key) or stamp._paint.has(key):
		return false
	var col: Dictionary = _cols.get(key, {})
	if col.is_empty():
		_cols[key] = col
	col[y] = m
	return true
## C5 openings where a path crosses into a ward / the summit (castle.openings). Next to the ward's gatehouse = GATE: a pier each side of the
## path on the ward edge, GATE_PIER_H tall with a roof cap; elsewhere POSTERN (piers POSTERN_PIER_H, crenel) or BREACH (rubble heaps each
## side). The path columns stay open (the stamp never writes them).
func _openings() -> void:
	for o: Dictionary in c.openings:
		var wi: int = o["ward"]
		var w = c.summit if wi < 0 else c.wards[wi]
		var cell: Vector2i = o["cell"]
		var dir: Vector2i = o["dir"]
		var kind := "BREACH"
		if w.gate.x >= 0 and absi(w.gate.x / cv - cell.x) + absi(w.gate.y / cv - cell.y) <= Cfg.GATE_NEAR_CELLS:
			kind = "GATE"
		elif _h01(cell.x, cell.y, 481) * 100.0 < float(Cfg.POSTERN_PCT):
			kind = "POSTERN"
		o["kind"] = kind
		# Edge columns of the cell on the outward side, along the edge.
		var cols: Array[Vector2i] = []
		for k in cv:
			if dir.x != 0:
				cols.append(Vector2i(cell.x * cv + (cv - 1 if dir.x > 0 else 0), cell.y * cv + k))
			else:
				cols.append(Vector2i(cell.x * cv + k, cell.y * cv + (cv - 1 if dir.y > 0 else 0)))
		for k in cols.size():
			var v: Vector2i = cols[k]
			var key := _key(v.x, v.y)
			if stamp._path_cols.has(key) or _occ.has(key):
				continue
			# Only the columns next to the path (the opening's jambs).
			var jamb := false
			for s in [-1, 1]:
				if k + s >= 0 and k + s < cols.size() and stamp._path_cols.has(_key(cols[k + s].x, cols[k + s].y)):
					jamb = true
			if not jamb:
				continue
			var fl: int = w.floor_y
			match kind:
				"GATE":
					for y in range(fl, fl + Cfg.GATE_PIER_H):
						if _put(v.x, v.y, y, STONE):
							written += 1
					if _put(v.x, v.y, fl + Cfg.GATE_PIER_H, ROOF):
						written += 1
				"POSTERN":
					for y in range(fl, fl + Cfg.POSTERN_PIER_H + (1 if (v.x + v.y) % 2 == 0 else 0)):
						if _put(v.x, v.y, y, STONE):
							written += 1
				_:
					for y in range(fl, fl + 1 + int(_h01(v.x, v.y, 487) * 2.0)):
						if _put(v.x, v.y, y, STONE if (y + v.x) % 3 != 0 else BUSH):
							written += 1
		# Owner reference: gates and posterns are arched over the way, GRID thick (the edge row and the row inside it).
		if kind == "GATE" or kind == "POSTERN":
			var top: int = int(w.floor_y) + (Cfg.GATE_PIER_H if kind == "GATE" else Cfg.POSTERN_PIER_H)
			for k in cols.size():
				var d := 3
				for k2 in cols.size():
					if not stamp._path_cols.has(_key(cols[k2].x, cols[k2].y)):
						d = mini(d, absi(k2 - k))
				if k == 0 or k == cols.size() - 1:
					d = mini(d, 1)
				var under: int = int(w.floor_y) + Cfg.ARCH_CLEAR + clampi(d - 1, 0, 2)
				for row in Cfg.GRID:
					var v2: Vector2i = cols[k] - dir * row
					for y in range(under, top):
						if _put_arch(v2.x, v2.y, y, STONE):
							written += 1
## Rubble below a collapsed retaining wall column (vx, vz) facing `d`: a breach (BREACH_PCT, by a noise run so neighbouring columns agree)
## heaps stone from floor_y - 2 down to the low ground over BREACH_LEN voxels; otherwise a 1-2 voxel rubble slope. Columns taken stay as they are.
func _rubble_ramp(vx: int, vz: int, d: Vector2i, floor_y: int, low: int) -> void:
	var breach: bool = c._vnoise(float(vx), float(vz), 8.0, 421) < float(Cfg.BREACH_PCT) / 100.0
	var run_len := Cfg.BREACH_LEN.x + int(_h01(vx / 4, vz / 4, 423) * float(Cfg.BREACH_LEN.y - Cfg.BREACH_LEN.x + 1)) if breach else 2
	var top0 := (floor_y - 2) if breach else (low + 2)
	for j in range(1, run_len + 1):
		var px := vx + d.x * j
		var pz := vz + d.y * j
		var key := _key(px, pz)
		if _occ.has(key) or _reserved.has(key) or _cols.has(key) or not _free(px, pz):
			return
		var g := _ground(px, pz)
		if g > low + 1:
			return
		var top := roundi(lerpf(float(top0), float(g), float(j - 1) / float(run_len)))
		for y in range(g, top):
			if _put(px, pz, y, STONE if (y + px + pz) % 5 != 0 else BUSH):
				written += 1
				detail_written += 1
# --- terrain detail -------------------------------------------------------------------------------------------------------
## Talus piles (CLAY, thinning outward) and rock bulges (ROCK, glued to the face, on the ground) on the low side of every massif face >= 4.
func _talus_and_bulges() -> void:
	var r: Rect2i = c.zone_rect
	for iz in range(r.position.y, r.end.y):
		for ix in range(r.position.x, r.end.x):
			var a := Vector2i(ix, iz)
			if c.zone[iz * c.nx + ix] == 0 or not c.is_land(a):
				continue
			var ha: int = c.height(a)
			for d in DIRS:
				var b: Vector2i = a + d
				if not c.is_land(b):
					continue
				var hb: int = c.height(b)
				if hb - ha < 4:
					continue
				if hb - ha >= Cfg.VINE_MIN_DROP:
					for k in cv:
						# Face column: edge column of b facing a.
						if d.x != 0:
							_vine(b.x * cv + (0 if d.x > 0 else cv - 1), iz * cv + k, hb, ha)
						else:
							_vine(ix * cv + k, b.y * cv + (0 if d.y > 0 else cv - 1), hb, ha)
				for k in cv:
					# Edge column of a facing b, then inward (away from the face).
					var ex := 0
					var ez := 0
					if d.x != 0:
						ex = ix * cv + (cv - 1 if d.x > 0 else 0)
						ez = iz * cv + k
					else:
						ez = iz * cv + (cv - 1 if d.y > 0 else 0)
						ex = ix * cv + k
					var nb: float = c._vnoise(float(ex), float(ez), Cfg.DETAIL_NOISE_VOX, 431)
					var nt: float = c._vnoise(float(ex), float(ez), Cfg.DETAIL_NOISE_VOX * 1.4, 437)
					if nb > 1.0 - float(Cfg.BULGE_PCT) / 100.0:
						var q := maxi(int(float(hb - ha) * (0.25 + (nb - 0.85) * 3.0)), 1)
						for s in 2:
							_detail_column(ex - d.x * s, ez - d.y * s, ha, maxi(q - s * 2, 1), ROCK)
					elif nt > 1.0 - float(Cfg.TALUS_PCT) / 100.0:
						var p := clampi(1 + int((nt - (1.0 - float(Cfg.TALUS_PCT) / 100.0)) / (float(Cfg.TALUS_PCT) / 100.0) * float(Cfg.TALUS_MAX)), 1, Cfg.TALUS_MAX)
						for s in p:
							_detail_column(ex - d.x * s, ez - d.y * s, ha, p - s, CLAY)
## Ivy run hanging from the face top `top_h` (first free y) down the face column, never below `foot_h` + 1. Painted over the face voxels (BUSH),
## a retaining wall face included; structure columns and stairs keep their stone.
func _vine(vx: int, vz: int, top_h: int, foot_h: int) -> void:
	var key := _key(vx, vz)
	if _occ.has(key) or _reserved.has(key):
		return
	var n: float = c._vnoise(float(vx / Cfg.GRID * Cfg.GRID), float(vz / Cfg.GRID * Cfg.GRID), Cfg.DETAIL_NOISE_VOX * 0.6, 443)   # GRID-wide runs
	if n <= 1.0 - float(Cfg.VINE_PCT) / 100.0:
		return
	var run_len := Cfg.VINE_LEN.x + int(_h01(vx / Cfg.GRID, vz / Cfg.GRID, 449) * float(Cfg.VINE_LEN.y - Cfg.VINE_LEN.x + 1))
	run_len = mini(run_len, top_h - foot_h - 1)
	for y in range(top_h - run_len, top_h):
		if _put(vx, vz, y, BUSH):
			written += 1
			detail_written += 1
func _detail_column(vx: int, vz: int, ground_h: int, n: int, m: int) -> void:
	var key := _key(vx, vz)
	if _occ.has(key) or _reserved.has(key) or _cols.has(key):
		return
	if _ground(vx, vz) != ground_h:
		return
	for y in range(ground_h, ground_h + n):
		if _put(vx, vz, y, m):
			written += 1
			detail_written += 1
# --- merge ----------------------------------------------------------------------------------------------------------------
## Castle voxels into the stamp plan columns (sorted), castle columns marked for the castle tones.
func _merge() -> void:
	var total := sx * sz
	if stamp.castle_cols.size() != total:
		stamp.castle_cols.resize(total)
		stamp.castle_cols.fill(0)
	var keys: Array = _cols.keys()
	keys.sort()
	for key: int in keys:
		var col: Dictionary = stamp._col(key)
		var src: Dictionary = _cols[key]
		var ys: Array = src.keys()
		ys.sort()
		for y: int in ys:
			col[y] = src[y]
		stamp.castle_cols[key] = 1
