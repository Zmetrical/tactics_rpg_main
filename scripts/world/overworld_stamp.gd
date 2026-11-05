extends RefCounted
## Step 6c2: prefabs stamped on the placed sites. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## Input: the flattened island terrain (heights_vox, land, water), the sites (OverworldSites result: footprint rect + type per node, START = -1
## included), the routed paths (doors, road classes) and the voxel path plan (columns the roads already hold). Prefabs: data/world/prefabs via
## OverworldPrefab.load_dir(), names by kind in data/world/overworld_prefab.gd KINDS; type -> kind in data/world/overworld_stamp.gd KIND_OF_TYPE.
## Per node (kind picked by site type):
##   variant  the kind's prefab names are dealt out to the nodes of that kind in node id order, starting at a seeded offset, so same-kind nodes differ
##            (villages) while there are fewer nodes than names. The mirror flag is a seeded hash of the node id.
##   rotation the door of the node (paths.doors; story roads first, then the door whose entrance lines up best) decides the side: the prefab is turned
##            until its entrance faces that side. A prefab that does not fit the footprint at that turn tries the next door; none fits = `failed`.
##   place    centred in the footprint, floor on the platform height (every footprint cell has the same height after OverworldFlatten). Prefab layers
##            below 0 replace ground voxels, layers from 0 up sit on the platform.
##   skirt    footprint edge columns whose outside neighbour is lower by SKIRT_MIN_DROP or more get STONE over the exposed face (a filled side).
##   paint    a ROAD / TRAIL band from the prefab door out of the footprint and along its outside edge to the door cell of the path; every other door
##            gets a short stub. Paint replaces the top voxel only, on dry columns as high as the platform that nothing else holds.
## Plan format: vox = PackedInt32Array, STRIDE ints per voxel, sorted by column key then y: vx, vz, y (voxels above the sea plane, lower face), material.
## A voxel replaces whatever the column holds at that y. paint = PAINT_STRIDE ints per column, sorted: vx, vz, material (the top voxel takes it).
## OverworldVoxelTerrain applies both after the paths and bridges (meta "stamp_plan") and colours the stamped voxels (StampCfg.TONES).
## Step 6c3: after the story prefabs, OverworldScatter (scripts/world/overworld_scatter.gd) picks 6-12 scenery ruins (KINDS["scenery"]) on mesa tops and
## RUINED_HILL ground, away from footprints, path columns and stamped columns. They are written into the same plan (`vox`), listed in `ruins`.
## Castle (prompt pack v4): build(..., castle) with a shaped OverworldCastle (scripts/world/overworld_castle.gd). The BOSS node gets no prefab: after the
## connectors the castle writes the summit keep, wards, stairs, walls and terrain detail into the same columns (castle.stamp_into) and puts the BOSS
## Entry itself; `castle_cols` marks its columns (castle tones in OverworldVoxelTerrain). The scenery ruins keep off the castle zone. castle = null:
## everything as before.
const Cfg = preload("res://data/world/overworld_stamp.gd")
const PrefabScript = preload("res://scripts/world/overworld_prefab.gd")
const PrefabCfg = preload("res://data/world/overworld_prefab.gd")
const SitesCfg = preload("res://data/world/overworld_sites.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const ScatterScript = preload("res://scripts/world/overworld_scatter.gd")
const DebugScript = preload("res://scripts/world/debug/overworld_debug.gd")
const PATH := "res://scripts/world/overworld_stamp.gd"
const STRIDE := 4
const PAINT_STRIDE := 3
const START_ID := -1
## OverworldPaths side (DIRS index: +x, -x, +z, -z) -> prefab side (N = 0, E = 1, S = 2, W = 3).
const PATH_TO_PREFAB: Array[int] = [1, 3, 2, 0]
## Prefabs and their variants never change: loaded and turned once per run of the program.
static var _prefab_cache: Dictionary = {}
static var _variant_cache: Dictionary = {}
class Entry extends RefCounted:
	var id := 0
	var type_key := ""
	var prefab := ""
	var variant := ""          # variant_tag of the placed prefab ("r90m", ...)
	var floor_y := 0           # platform height, voxels above the sea plane
	var rect_vox := Rect2i()   # footprint of the site, voxel columns
	var box := Rect2i()        # footprint of the prefab, voxel columns
	var pick_vox := Rect2i()   # hover / pick rect when it is not `box` (castle nodes: the building beside its footprint), empty = box
	var entrance := -1         # prefab side the door faces (N, E, S, W) or -1
	var door := Vector2i(-1, -1)   # door voxel column (on the box edge)
	var door_side := -1        # OverworldPaths side of the door the prefab was turned to, -1 = none
	var stand_vox := Vector2i.ZERO # token stand column, outside the entrance
	var stand := Vector3.ZERO  # world position of the stand
	var top := 0               # voxels the tallest prefab voxel stands above the platform
	var voxels := 0            # prefab voxels written
	var clipped := 0           # prefab voxels outside the grid / on water (never expected)
	var skirt := 0             # stone skirt voxels
	var painted := 0           # connector columns painted
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var seed_used := 0
var build_ms := 0.0
var entries := {}                       # node id -> Entry
var failed: Array[String] = []          # one line per node that got no prefab
var ruins: Array[Entry] = []            # step 6c3: scenery ruins (Entry: id = running number, type_key "RUIN", rect_vox = box)
var scatter_want := 0                   # step 6c3: seeded target count
var scatter_level := 0                  # step 6c3: relax rung the scatter ended on (0 = rules as written)
var scatter_cells := 0                  # step 6c3: cells that could start a ruin
var scatter_ms := 0.0
var vox := PackedInt32Array()
var paint := PackedInt32Array()
var castle_cols := PackedByteArray()    # per voxel column (vx * size_z + vz): 1 = written by the castle; empty = no castle
var pass_cols := PackedByteArray()      # per voxel column: 1 = a special site prefab (SitesCfg.SPECIAL_BASE, Cfg.PASS_TONES); empty = none
var castle = null                       # the OverworldCastle merged into this plan, null = none
var _h := PackedInt32Array()
var _land := PackedByteArray()
var _water := PackedByteArray()
var _fp := PackedInt32Array()           # node id + 2 of the footprint the cell is in, 0 = none
var _path_cols := {}                    # column key (vx * size_z + vz) -> true: a road / trail column
var _path_floor := {}                   # column key -> path floor height (voxels); the castle may arch over it (CastleCfg.ARCH_CLEAR above)
var _door_class := {}                   # Vector3i(door cell x, z, side) -> best OverworldPaths class at that door
var _cols := {}                         # column key -> Dictionary(y -> material)
var _paint := {}                        # column key -> material
var _connectors: Array = []             # [Rect2i, material, floor_y, node id], painted once every prefab is in
## `t` = OverworldTerrain.Terrain after OverworldFlatten, `sites` = OverworldSites result, `paths` = OverworldPaths result, `path_plan` = OverworldPathVox
## (null = no path columns known). `prefabs` = name -> OverworldPrefab (empty = load the folder once).
static func build(t: Object, sites: RefCounted, paths: RefCounted, path_plan: RefCounted, p_seed: int, prefabs: Dictionary = {},
		p_castle: RefCounted = null) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load(PATH) as GDScript).new()
	r.seed_used = p_seed
	r.castle = p_castle
	r._run(t, sites, paths, path_plan, prefabs if not prefabs.is_empty() else _load_prefabs())
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
static func _load_prefabs() -> Dictionary:
	if _prefab_cache.is_empty():
		_prefab_cache = PrefabScript.load_dir()
	return _prefab_cache
# --- public read API ------------------------------------------------------------------------------------------------------
func has_entry(id: int) -> bool:
	return entries.has(id)
func entry(id: int) -> Entry:
	return entries.get(id)
## World point the token stands on at node `id`: outside the prefab entrance, on the ground. Vector3.ZERO without an entry.
func stand_point(id: int) -> Vector3:
	return (entries[id] as Entry).stand if entries.has(id) else Vector3.ZERO
## World height of the tallest prefab voxel above the platform; 0 without an entry.
func height_world(id: int) -> float:
	return float((entries[id] as Entry).top) * OverworldVoxel.VOXEL_SIZE if entries.has(id) else 0.0
## World rect (x, z) of the prefab footprint; empty without an entry.
func pick_rect(id: int) -> Rect2:
	if not entries.has(id):
		return Rect2()
	var e: Entry = entries[id]
	var vs := OverworldVoxel.VOXEL_SIZE
	var b := e.pick_vox if e.pick_vox.size.x > 0 else e.box
	return Rect2(Vector2(float(x0) - 0.5 + float(b.position.x) * vs, float(z0) - 0.5 + float(b.position.y) * vs), Vector2(b.size) * vs)
func voxel_count() -> int:
	@warning_ignore("integer_division")
	return vox.size() / STRIDE
func paint_count() -> int:
	@warning_ignore("integer_division")
	return paint.size() / PAINT_STRIDE
func explain_text(id: int) -> String:
	if not entries.has(id):
		return "stamp %d: none" % id
	var e: Entry = entries[id]
	return "stamp %d %s %s %s floor %d box(%d,%d %dx%d) entrance %s door side %d, %d voxels, height %d, skirt %d, painted %d" % [
			id, e.type_key, e.prefab, e.variant, e.floor_y, e.box.position.x, e.box.position.y, e.box.size.x, e.box.size.y,
			PrefabScript.SIDE_NAMES[e.entrance] if e.entrance >= 0 else "none", e.door_side, e.voxels, e.top, e.skirt, e.painted]
func ruin_count() -> int:
	return ruins.size()
## Step 6c3: ruin `k` as one line.
func ruin_text(k: int) -> String:
	var e: Entry = ruins[k]
	return "ruin %d %s %s floor %d box(%d,%d %dx%d) %d voxels, height %d" % [
			k, e.prefab, e.variant, e.floor_y, e.box.position.x, e.box.position.y, e.box.size.x, e.box.size.y, e.voxels, e.top]
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array = entries.keys()
	ids.sort()
	for id in ids:
		out.append(explain_text(id))
	for f in failed:
		out.append("stamp failed: " + f)
	for k in ruins.size():
		out.append(ruin_text(k))
	out.append("stamp: %d prefabs, %d ruins (want %d, %d cells, relax %d, %.1f ms), %d voxels, %d painted columns" % [
			entries.size(), ruins.size(), scatter_want, scatter_cells, scatter_level, scatter_ms, voxel_count(), paint_count()])
	return out
func content_hash() -> String:
	var ids: Array = entries.keys()
	ids.sort()
	var flat: Array = []
	for id in ids:
		var e: Entry = entries[id]
		flat.append([id, e.type_key, e.prefab, e.variant, e.floor_y, e.rect_vox, e.box, e.entrance, e.door, e.door_side, e.stand_vox, e.top,
				e.voxels, e.clipped, e.skirt, e.painted])
	for e in ruins:
		flat.append([e.id, e.prefab, e.variant, e.floor_y, e.box, e.voxels, e.clipped, e.top])
	flat.append([vox, paint, failed])
	return DebugScript.hash_variant(flat)
## Rule violations re-checked from the plan and the terrain arrays. Empty = all rules hold.
@warning_ignore("integer_division")
func check(t: Object) -> Array[String]:
	var out: Array[String] = []
	var cv := cell_vox
	var sz := nz * cv
	var ids: Array = entries.keys()
	ids.sort()
	for id in ids:
		var e: Entry = entries[id]
		if not e.rect_vox.encloses(e.box):
			out.append("%d: prefab box %s outside the footprint %s" % [id, e.box, e.rect_vox])
		if e.entrance >= 0 and (not e.box.has_point(e.door)):
			out.append("%d: door voxel %s outside the prefab box" % [id, e.door])
		if e.clipped > 0:
			out.append("%d: %d prefab voxels clipped" % [id, e.clipped])
		for vz in range(e.rect_vox.position.y, e.rect_vox.end.y, cv):
			for vx in range(e.rect_vox.position.x, e.rect_vox.end.x, cv):
				var c := (vz / cv) * nx + (vx / cv)
				if _h[c] != e.floor_y:
					out.append("%d: footprint cell height %d, platform %d" % [id, _h[c], e.floor_y])
					break
	out.append_array(_check_ruins())
	for i in range(0, vox.size(), STRIDE):
		var vx := vox[i]
		var vz := vox[i + 1]
		if vx < 0 or vz < 0 or vx >= nx * cv or vz >= sz:
			out.append("voxel (%d, %d) outside the grid" % [vx, vz])
			continue
		var c := (vz / cv) * nx + (vx / cv)
		if _land[c] == 0 or _water[c] == 1:
			out.append("voxel (%d, %d, %d) on water or sea" % [vx, vox[i + 2], vz])
		if vox[i + 2] < 0 or vox[i + 2] >= OverworldVoxel.MAX_HEIGHT - 8:
			out.append("voxel (%d, %d, %d) outside the world height" % [vx, vox[i + 2], vz])
	for i in range(0, paint.size(), PAINT_STRIDE):
		var key := paint[i] * sz + paint[i + 1]
		if _path_cols.has(key):
			out.append("paint (%d, %d) on a path column" % [paint[i], paint[i + 1]])
		if _cols.has(key):
			out.append("paint (%d, %d) on a stamped column" % [paint[i], paint[i + 1]])
	return out
## Step 6c3 rules for the scenery ruins: box inside the grid, nothing clipped, flat ground the prefab floor sits on (every column reaches it), clear of
## every footprint and path column by SCATTER_CLEAR cells, spaced from the other ruins, no ruin column on a path column or in a footprint.
@warning_ignore("integer_division")
func _check_ruins() -> Array[String]:
	var out: Array[String] = []
	var cv := cell_vox
	var sz := nz * cv
	var gap: int = cv * Cfg.SCATTER_CLEAR
	for k in ruins.size():
		var e: Entry = ruins[k]
		var tag := "ruin %d (%s): " % [k, e.prefab]
		if e.box.position.x < 0 or e.box.position.y < 0 or e.box.end.x > nx * cv or e.box.end.y > sz:
			out.append(tag + "box %s outside the grid" % e.box)
			continue
		if e.clipped > 0:
			out.append(tag + "%d voxels clipped" % e.clipped)
		var bad := false
		for cz in range(e.box.position.y / cv, (e.box.end.y - 1) / cv + 1):
			for cx in range(e.box.position.x / cv, (e.box.end.x - 1) / cv + 1):
				var c := cz * nx + cx
				if _h[c] != e.floor_y:
					bad = true
				if _fp[c] != 0:
					out.append(tag + "cell (%d, %d) inside a site footprint" % [cx, cz])
		if bad:
			out.append(tag + "ground not flat at height %d, a column does not reach the floor" % e.floor_y)
		for id in entries:
			var o: Entry = entries[id]
			if e.box.intersects(o.rect_vox.grow(gap)):
				out.append(tag + "closer than %d voxels to the footprint of node %d" % [gap, id])
		for key: int in _path_cols:
			if e.box.grow(gap).has_point(Vector2i(key / sz, key % sz)):
				out.append(tag + "closer than %d voxels to a path column" % gap)
				break
		for j in range(k):
			var o: Entry = ruins[j]
			var space: int = Cfg.SCATTER_SPACING - (1 if scatter_level > 0 else 0)
			if e.box.intersects(o.box.grow(maxi(space, 0) * cv)):
				out.append(tag + "closer than %d cells to ruin %d" % [space, j])
	return out
# --- build ----------------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _run(t: Object, sites: RefCounted, paths: RefCounted, path_plan: RefCounted, prefabs: Dictionary) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = roundi(1.0 / OverworldVoxel.VOXEL_SIZE)
	_h = t.heights_vox
	_land = t.land
	_water = t.water
	var total := nx * nz
	if _h.size() != total:
		failed.append("terrain has no exact heights, nothing stamped")
		return
	var sz := nz * cell_vox
	_fp.resize(total)
	_fp.fill(0)
	var ids: Array = sites.sites.keys()
	ids.sort()
	for id in ids:
		var id_i: int = id
		var r: Rect2i = (sites.sites[id_i] as Object).rect
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz:
					_fp[iz * nx + ix] = id_i + 2
	if path_plan != null:
		var pc: PackedInt32Array = path_plan.cols
		for k in range(0, pc.size(), PathVoxScript.STRIDE):
			_path_cols[pc[k] * sz + pc[k + 1]] = true
			_path_floor[pc[k] * sz + pc[k + 1]] = pc[k + 2] if pc[k + 6] == 0 else (1 << 20)   # tunnel columns: never under an arch
	if paths != null:
		for road in paths.roads:
			var cells: Array[Vector2i] = road["cells"]
			if cells.size() < 2:
				continue
			var cls: int = road["class"]
			_note_door(cells[0], cells[1] - cells[0], cls)
			_note_door(cells[cells.size() - 1], cells[cells.size() - 2] - cells[cells.size() - 1], cls)
	# Kind of every node, nodes of a kind in id order.
	var by_kind := {}
	for id in ids:
		var key: String = (sites.sites[id] as Object).type_key
		var kind: String = Cfg.KIND_OF_TYPE.get(key, "")
		if kind.is_empty() or not PrefabCfg.KINDS.has(kind):
			continue
		if castle != null and castle.hosts(id):
			continue   # the boss and the castle elites (section 0b): the castle writes their Entry
		var list: Array = by_kind.get(kind, [])
		list.append(id)
		by_kind[kind] = list
	var kinds: Array = by_kind.keys()
	kinds.sort()
	for ki in kinds.size():
		var kind: String = kinds[ki]
		var avail: Array[String] = []
		for nm: String in PrefabCfg.KINDS[kind]:
			if prefabs.has(nm):
				avail.append(nm)
		var members: Array = by_kind[kind]
		if avail.is_empty():
			for id in members:
				failed.append("%d: no prefab of kind '%s' loaded" % [id, kind])
			continue
		var off := _hash(seed_used & 0x7fffffff, ki, 1, Cfg.SALT) % avail.size()
		for k in members.size():
			var id: int = members[k]
			var nm := avail[(off + k) % avail.size()]
			var mirror := _hash(id + 7, k, 2, Cfg.SALT ^ (seed_used & 0x7fffffff)) % 2 == 1
			var doors: Array = (paths.doors.get(id, []) if paths != null else []).duplicate()
			doors.sort_custom(func(a: Vector3i, b: Vector3i) -> bool:
				if a.x != b.x:
					return a.x < b.x
				if a.y != b.y:
					return a.y < b.y
				return a.z < b.z)
			_stamp_node(id, sites.sites[id], prefabs[nm], mirror, doors)
	_mark_pass_cols()
	_paint_connectors()
	if castle != null:
		castle.stamp_into(self, paths)
	if Cfg.SCATTER_ENABLED:
		_scatter(t, prefabs)
	_write_plan()
## Step 6c3: scenery ruins on mesa tops and RUINED_HILL. The cells already held (footprints, path columns, stamped columns, connector paint) are
## handed to OverworldScatter, which picks the spots; the voxels go into the plan like a story prefab (`_add_voxel`).
@warning_ignore("integer_division")
func _scatter(t: Object, prefabs: Dictionary) -> void:
	var total := nx * nz
	var cv := cell_vox
	var bases: Array = []
	for nm: String in PrefabCfg.KINDS.get("scenery", []):
		if prefabs.has(nm):
			bases.append(prefabs[nm])
	if bases.is_empty():
		failed.append("no scenery prefab loaded, no ruins")
		return
	var mesa_ids: PackedByteArray = t.mesa_ids
	var region_kinds: PackedByteArray = t.region_kinds
	if mesa_ids.size() != total or region_kinds.size() != total:
		failed.append("terrain has no mesa / region data, no ruins")
		return
	var block := _held_cells()
	var sc = ScatterScript.new()
	sc.nx = nx
	sc.nz = nz
	sc.cv = cv
	sc.seed_used = seed_used
	sc.h = _h
	sc.land = _land
	sc.water = _water
	sc.mesa = mesa_ids
	sc.kind = region_kinds
	sc.block = block
	sc.run(bases)
	scatter_want = sc.want
	scatter_level = sc.level
	scatter_cells = sc.eligible
	scatter_ms = sc.build_ms
	for k in sc.picked.size():
		var p: Dictionary = sc.picked[k]
		var pv: RefCounted = p["pv"]
		var e := Entry.new()
		e.id = k
		e.type_key = "RUIN"
		e.prefab = p["name"]
		e.variant = p["tag"]
		e.floor_y = p["floor_y"]
		e.box = p["box"]
		e.rect_vox = e.box
		var o: Vector2i = p["origin"]
		var list: PackedInt32Array = pv.voxel_list(o.x, o.y, e.floor_y)
		for j in range(0, list.size(), PrefabScript.STRIDE):
			_add_voxel(e, list[j], list[j + 1], list[j + 2], list[j + 3])
		ruins.append(e)
## Marks the box columns of the special site nodes in `pass_cols` (its own tones, Cfg.PASS_TONES).
func _mark_pass_cols() -> void:
	var sz := nz * cell_vox
	for id in entries:
		var e: Entry = entries[id]
		if not SitesCfg.SPECIAL_BASE.has(e.type_key):
			continue
		if pass_cols.is_empty():
			pass_cols.resize(nx * cell_vox * sz)
			pass_cols.fill(0)
		for vx in range(e.box.position.x, e.box.end.x):
			for vz in range(e.box.position.y, e.box.end.y):
				pass_cols[vx * sz + vz] = 1
## Cells already held (1): site footprints, path columns, stamped columns, connector paint and the castle zone.
@warning_ignore("integer_division")
func _held_cells() -> PackedByteArray:
	var total := nx * nz
	var cv := cell_vox
	var sz := nz * cv
	var block := PackedByteArray()
	block.resize(total)
	block.fill(0)
	for i in total:
		if _fp[i] != 0:
			block[i] = 1
	for key: int in _path_cols:
		block[((key % sz) / cv) * nx + (key / sz) / cv] = 1
	for key: int in _cols:
		block[((key % sz) / cv) * nx + (key / sz) / cv] = 1
	for key: int in _paint:
		block[((key % sz) / cv) * nx + (key / sz) / cv] = 1
	if castle != null:
		for i in total:
			if castle.zone[i] == 1:
				block[i] = 1
	return block
func _note_door(cell: Vector2i, outward: Vector2i, cls: int) -> void:
	var side := PathsScript.DIRS.find(outward)
	if side < 0:
		return
	var key := Vector3i(cell.x, cell.y, side)
	_door_class[key] = mini(int(_door_class.get(key, 9)), cls)
@warning_ignore("integer_division")
func _stamp_node(id: int, site: Object, base: RefCounted, mirror: bool, doors: Array) -> void:
	var cv := cell_vox
	var rect: Rect2i = site.rect
	var rv := Rect2i((rect.position.x - x0) * cv, (rect.position.y - z0) * cv, rect.size.x * cv, rect.size.y * cv)
	if rv.position.x < 0 or rv.position.y < 0 or rv.end.x > nx * cv or rv.end.y > nz * cv:
		failed.append("%d: footprint outside the grid" % id)
		return
	var e := Entry.new()
	e.id = id
	e.type_key = site.type_key
	e.prefab = base.name
	e.rect_vox = rv
	var cc := rect.position + rect.size / 2
	e.floor_y = _h[(cc.y - z0) * nx + (cc.x - x0)]
	# Orientation: the best door whose turned prefab fits.
	var best_score := 1 << 30
	var pv: RefCounted = null
	var origin := Vector2i.ZERO
	var best_door := Vector3i(-1, -1, -1)
	for d: Vector3i in doors:
		var cand := _variant(base, mirror, _steps(base, mirror, PATH_TO_PREFAB[d.z]))
		if cand.width > rv.size.x or cand.depth > rv.size.y:
			continue
		var o := _origin(cand, rv)
		var dv: Vector2i = cand.door_vox(o.x, o.y)
		var dir: Vector2i = cand.entrance_dir()
		var score := int(_door_class.get(d, 9)) * 100000 + absi(_lat(dv, dir) - _door_lat(d))
		if score < best_score:
			best_score = score
			pv = cand
			origin = o
			best_door = d
	if pv == null:
		var plain := _variant(base, mirror, 0)
		if plain.width > rv.size.x or plain.depth > rv.size.y:
			failed.append("%d: %s (%dx%d) does not fit the %dx%d footprint" % [id, base.name, plain.width, plain.depth, rv.size.x, rv.size.y])
			return
		pv = plain
		origin = _origin(plain, rv)
	e.variant = pv.variant_tag
	e.entrance = pv.entrance
	e.box = pv.footprint_rect(origin.x, origin.y)
	e.door = pv.door_vox(origin.x, origin.y)
	if best_door.z >= 0:
		e.door_side = best_door.z
	var list: PackedInt32Array = pv.voxel_list(origin.x, origin.y, e.floor_y)
	for k in range(0, list.size(), PrefabScript.STRIDE):
		_add_voxel(e, list[k], list[k + 1], list[k + 2], list[k + 3])
	if Cfg.SKIRT_ENABLED:
		_skirt(e, rv)
	# Stand point and connectors.
	var vs := OverworldVoxel.VOXEL_SIZE
	var stand_vox := e.box.position + e.box.size / 2
	if e.entrance >= 0:
		var dir: Vector2i = pv.entrance_dir()
		stand_vox = e.door + dir * Cfg.STAND_OUT
		if best_door.z >= 0:
			_connect(e, dir, rv, doors, best_door)
	e.stand_vox = stand_vox
	var sc := Vector2i(stand_vox.x / cv, stand_vox.y / cv)
	var sy := e.floor_y
	if sc.x >= 0 and sc.y >= 0 and sc.x < nx and sc.y < nz and _land[sc.y * nx + sc.x] == 1 and _water[sc.y * nx + sc.x] == 0:
		sy = _h[sc.y * nx + sc.x]
	e.stand = Vector3(float(x0) - 0.5 + (float(stand_vox.x) + 0.5) * vs, float(sy) * vs, float(z0) - 0.5 + (float(stand_vox.y) + 0.5) * vs)
	entries[id] = e
@warning_ignore("integer_division")
func _add_voxel(e: Entry, vx: int, vz: int, y: int, m: int) -> void:
	var cv := cell_vox
	if vx < 0 or vz < 0 or vx >= nx * cv or vz >= nz * cv or y < 0:
		e.clipped += 1
		return
	var c := (vz / cv) * nx + (vx / cv)
	if _land[c] == 0 or _water[c] == 1:
		e.clipped += 1
		return
	_col(vx * (nz * cv) + vz)[y] = m
	e.voxels += 1
	e.top = maxi(e.top, y - e.floor_y + 1)
func _col(key: int) -> Dictionary:
	var col: Dictionary = _cols.get(key, {})
	if col.is_empty():
		_cols[key] = col
	return col
## STONE over the exposed face of the footprint edge columns that look down onto a lower neighbour.
func _skirt(e: Entry, rv: Rect2i) -> void:
	var x_lo := rv.position.x
	var x_hi := rv.end.x - 1
	var z_lo := rv.position.y
	var z_hi := rv.end.y - 1
	for vz in range(z_lo, z_hi + 1):
		if vz == z_lo or vz == z_hi:
			for vx in range(x_lo, x_hi + 1):
				e.skirt += _skirt_column(e, vx, vz, rv)
		else:
			e.skirt += _skirt_column(e, x_lo, vz, rv)
			e.skirt += _skirt_column(e, x_hi, vz, rv)
@warning_ignore("integer_division")
func _skirt_column(e: Entry, vx: int, vz: int, rv: Rect2i) -> int:
	var cv := cell_vox
	var sz := nz * cv
	var low := e.floor_y
	for d: Vector2i in PrefabScript.SIDE_DIRS:
		var ox := vx + d.x
		var oz := vz + d.y
		if rv.has_point(Vector2i(ox, oz)) or ox < 0 or oz < 0 or ox >= nx * cv or oz >= sz:
			continue
		if _path_cols.has(ox * sz + oz):
			return 0
		var j := (oz / cv) * nx + (ox / cv)
		if _water[j] == 1:
			continue
		low = mini(low, _h[j] if _land[j] == 1 else 0)
	if e.floor_y - low < Cfg.SKIRT_MIN_DROP:
		return 0
	var col := _col(vx * sz + vz)
	var n := 0
	for y in range(maxi(low, e.floor_y - Cfg.SKIRT_DEPTH), e.floor_y):
		if col.has(y):
			continue
		col[y] = OverworldVoxel.STONE
		n += 1
	return n
## Connector from the prefab door out of the footprint (band A), along the outside edge to the path door cell (band B, same side) and a stub for
## every door on another side. Painted later, when every prefab is in.
func _connect(e: Entry, dir: Vector2i, rv: Rect2i, doors: Array, main: Vector3i) -> void:
	var s := dir.x + dir.y
	var edge := _edge_row(rv, dir)
	var main_cls := int(_door_class.get(main, 1))
	var cw := Cfg.CONNECT_WIDTH_ROAD if main_cls == PathsScript.CLASS_ROAD else Cfg.CONNECT_WIDTH_TRAIL
	var mat := OverworldVoxel.ROAD if main_cls == PathsScript.CLASS_ROAD else OverworldVoxel.TRAIL
	var l_dv := _lat(e.door, dir)
	_connectors.append([_run_rect(dir, _along(e.door, dir) + s, edge + s * cw, _band_lo(l_dv, cw), _band_hi(l_dv, cw)), mat, e.floor_y, e.id])
	for d: Vector3i in doors:
		var cls := int(_door_class.get(d, 1))
		var w := Cfg.CONNECT_WIDTH_ROAD if cls == PathsScript.CLASS_ROAD else Cfg.CONNECT_WIDTH_TRAIL
		var m := OverworldVoxel.ROAD if cls == PathsScript.CLASS_ROAD else OverworldVoxel.TRAIL
		var ddir: Vector2i = PathsScript.DIRS[d.z]
		var l_d := _door_lat(d)
		if ddir == dir:
			var lo := mini(_band_lo(l_dv, cw), _band_lo(l_d, w))
			var hi := maxi(_band_hi(l_dv, cw), _band_hi(l_d, w))
			_connectors.append([_run_rect(dir, edge + s, edge + s * w, lo, hi), m, e.floor_y, e.id])
		else:
			var sd := ddir.x + ddir.y
			var ed := _edge_row(rv, ddir)
			_connectors.append([_run_rect(ddir, ed - sd * (Cfg.STUB_DEPTH - 1), ed, _band_lo(l_d, w), _band_hi(l_d, w)), m, e.floor_y, e.id])
@warning_ignore("integer_division")
func _paint_connectors() -> void:
	var cv := cell_vox
	var sz := nz * cv
	for c: Array in _connectors:
		var rr: Rect2i = c[0]
		var mat: int = c[1]
		var fy: int = c[2]
		var id: int = c[3]
		for vz in range(rr.position.y, rr.end.y):
			for vx in range(rr.position.x, rr.end.x):
				if vx < 0 or vz < 0 or vx >= nx * cv or vz >= sz:
					continue
				var cell := (vz / cv) * nx + (vx / cv)
				if _land[cell] == 0 or _water[cell] == 1 or _h[cell] != fy:
					continue
				if _fp[cell] != 0 and _fp[cell] != id + 2:
					continue
				var key := vx * sz + vz
				if _path_cols.has(key) or _cols.has(key) or _paint.has(key):
					continue
				_paint[key] = mat
				(entries[id] as Entry).painted += 1
func _write_plan() -> void:
	var sz := nz * cell_vox
	var keys: Array = _cols.keys()
	keys.sort()
	var n := 0
	for key: int in keys:
		n += (_cols[key] as Dictionary).size()
	vox.resize(n * STRIDE)
	var w := 0
	for key: int in keys:
		var col: Dictionary = _cols[key]
		var ys: Array = col.keys()
		ys.sort()
		for y: int in ys:
			@warning_ignore("integer_division")
			vox[w] = key / sz
			vox[w + 1] = key % sz
			vox[w + 2] = y
			vox[w + 3] = col[y]
			w += STRIDE
	var pk: Array = _paint.keys()
	pk.sort()
	paint.resize(pk.size() * PAINT_STRIDE)
	w = 0
	for key: int in pk:
		@warning_ignore("integer_division")
		paint[w] = key / sz
		paint[w + 1] = key % sz
		paint[w + 2] = _paint[key]
		w += PAINT_STRIDE
# --- orientation helpers --------------------------------------------------------------------------------------------------
## Variant of `base` (mirrored first when `mirror`, then turned `steps` quarter turns clockwise), cached.
static func _variant(base: RefCounted, mirror: bool, steps: int) -> RefCounted:
	var key := "%s|%d|%d" % [base.name, 1 if mirror else 0, steps]
	var v: Variant = _variant_cache.get(key)
	if v == null:
		v = base.variant(steps, mirror)
		_variant_cache[key] = v
	return v
## Quarter turns that make the entrance of the (mirrored) prefab face `side`; 0 for a prefab without a door.
static func _steps(base: RefCounted, mirror: bool, side: int) -> int:
	var m := _variant(base, mirror, 0)
	return 0 if m.entrance == PrefabScript.NONE else posmod(side - m.entrance, 4)
## Pivot cell that centres prefab `p` in voxel rect `rv`.
@warning_ignore("integer_division")
static func _origin(p: RefCounted, rv: Rect2i) -> Vector2i:
	return Vector2i(rv.position.x + (rv.size.x - p.width) / 2 + p.pivot.x, rv.position.y + (rv.size.y - p.depth) / 2 + p.pivot.y)
static func _along(v: Vector2i, dir: Vector2i) -> int:
	return v.x if dir.x != 0 else v.y
static func _lat(v: Vector2i, dir: Vector2i) -> int:
	return v.y if dir.x != 0 else v.x
## Last voxel row of `rv` on the side `dir` looks at, in the along coordinate.
static func _edge_row(rv: Rect2i, dir: Vector2i) -> int:
	if dir.x != 0:
		return rv.end.x - 1 if dir.x > 0 else rv.position.x
	return rv.end.y - 1 if dir.y > 0 else rv.position.y
## Lateral coordinate of the path door cell: the centre line of the cell (voxel cv / 2 - 1; a band of width w starts at _band_lo).
@warning_ignore("integer_division")
func _door_lat(d: Vector3i) -> int:
	var dir: Vector2i = PathsScript.DIRS[d.z]
	return (d.y - z0) * cell_vox + cell_vox / 2 - 1 if dir.x != 0 else (d.x - x0) * cell_vox + cell_vox / 2 - 1
@warning_ignore("integer_division")
static func _band_lo(l: int, width: int) -> int:
	return l - (width - 1) / 2
@warning_ignore("integer_division")
static func _band_hi(l: int, width: int) -> int:
	return l - (width - 1) / 2 + width - 1
## Rect of the voxels with along coordinate a0..a1 and lateral coordinate l0..l1 (each pair in any order, inclusive), `dir` says which axis is along.
static func _run_rect(dir: Vector2i, a0: int, a1: int, l0: int, l1: int) -> Rect2i:
	var lo_a := mini(a0, a1)
	var hi_a := maxi(a0, a1)
	var lo_l := mini(l0, l1)
	var hi_l := maxi(l0, l1)
	if dir.x != 0:
		return Rect2i(lo_a, lo_l, hi_a - lo_a + 1, hi_l - lo_l + 1)
	return Rect2i(lo_l, lo_a, hi_l - lo_l + 1, hi_a - lo_a + 1)
## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff (same as OverworldVoxelTerrain._hash).
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
