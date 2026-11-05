extends RefCounted
@warning_ignore_start("integer_division")
## Castle on a layered mountain (prompt pack v4, section 0 NATURAL RULES). Pure logic (RefCounted), no nodes, no class_name (use preload).
## Tunables ONLY in data/world/overworld_castle_cfg.gd. Seeded with SALT_CASTLE (local RNG + integer hash), every loop over sorted keys / index order.
## Two calls:
##   shape(t, sites, seed)   after OverworldFlatten, before the paths. Raises an asymmetric rock massif around the BOSS footprint and terraces it:
##                           summit (L0, the boss footprint grown irregularly), terrace layers L1..L3 that follow the slope contour (their flat share
##                           is noise along the ledge, so a ledge is wide here, a sliver or gone there), faces sheer / stepped / jagged, ridged rock
##                           noise, one cliff side and one long-slope side, a mass that leans away from the boss anchor. Winding stair spines are
##                           cut / built into the cells so the routed paths can climb. Wards are picked on the terrace layers. Writes heights_vox,
##                           levels (+ meta levels / max) and flat_no_ledge in place. Terrain outside `zone` is untouched. ok = false: nothing
##                           was written (the boss keeps the fortress prefab).
##   stamp_into(stamp, paths) from OverworldStamp._run, after the story prefabs and before the scenery ruins: builds the summit keep and the ward
##                           clusters (scripts/world/overworld_castle_wards.gd), stair treads, wall-walks, retaining walls, talus and rock bulges into
##                           the stamp plan, marks the castle columns (castle tones) and puts a stamp Entry for the boss (stand point, pick rect,
##                           height) so the markers read it like a prefab.
## check() = the C10 natural-rule validator (compactness, ellipse fit, centroid offset, ledge width spread, structures per ward, tower uniqueness,
## mirror test, layer gaps). Lines are reported, the castle is never removed for them.
## RunMap is never touched. The castle is scenery: the real routes are the path edges.
## Section 0b: the castle elite nodes (RunTuning.CASTLE_ELITES, RunMap layers after the bonfires) are hosted on the wards: 3 wards on the lowest
## terrace layer (around the massif, the main one facing the approach), 2 on the middle one (opposite flanks), 1 on the highest (cliff side).
## plan_elites(map, sites) collects them before shape(); shape() puts each on a ward (elite_sites: footprint on the ward floor), carves a
## stair per RunMap edge (lower ward up to the upper ward / summit) and one stair from each lowest ward down to the foot on its own side.
## place_sites(sites) hands the footprints to the sites (add_castle_site); `unplaced` = castle elites no ward could host (sites.pick_late).
const Cfg = preload("res://data/world/overworld_castle_cfg.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const DebugScript = preload("res://scripts/world/debug/overworld_debug.gd")
const WardsScript = preload("res://scripts/world/overworld_castle_wards.gd")
const StampScript = preload("res://scripts/world/overworld_stamp.gd")
const PATH := "res://scripts/world/overworld_castle.gd"
const NONE := 255
const FACE := 4
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
class Ward extends RefCounted:
	var layer := 0                     # 0 summit, 1..3 terraces (1 highest)
	var kind := ""
	var anchor := Vector2i.ZERO        # cell (index space)
	var angle := 0.0                   # degrees around the summit centre
	var floor_y := 0                   # voxels above the sea plane
	var cells: Array[Vector2i] = []    # flat cells of the ward (index space), sorted
	var link: Array[Vector2i] = []     # wall-walk cells to the nearest spine (index space)
	var structures: Array = []         # wards script: {kind, shape, box, height, size}
	var gate := Vector2i(-1, -1)       # gatehouse door voxel column
	var tallest := 0                   # tallest voxel above floor_y
	var elite_id := -1                 # castle ELITE node hosted here, -1 = scenery ward
	var site := Rect2i()               # the elite's footprint (index space cells), on the ward floor
	var prefab_rect := Rect2i()        # footprint (voxel columns) of the ward's prefab building, empty = procedural; the node's hover frame
	var stair_head := Vector2i(-1, -1) # first cell of the ward's own approach stair (its gate faces it), -1 = none
	var descent := false               # has its own way down (a descent to the foot or a stair to a summit spine)
	var ledges: Array = []             # section 1 lateral links: Array[Array[Vector2i]] ledge walks to the next ward of its layer
var ok := false
var why := ""
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var seed_used := 0
var spacing_scale := 1.0
var build_ms := 0.0
var stamp_ms := 0.0
var boss_id := -1
var boss_rect := Rect2i()               # index-space cells
var centre := Vector2.ZERO              # boss footprint centre, index-space cells (cell centres at +0.5)
var foot := 0                           # foot height, voxels above the sea plane
var layer_rel: Array[int] = []          # L0..L3 above the foot
var steep_deg := 0.0
var gentle_deg := 0.0
var radius_cells := 0.0                 # base foot radius beyond the summit edge
var top_cap := 0                        # highest voxel y any castle voxel may take
var zone := PackedByteArray()           # per cell: 1 = massif / apron / spine (height may differ from the original)
var zone_rect := Rect2i()               # index space
var zone_cells := 0
var massif := PackedByteArray()         # per cell: 1 = inside the foot radius
var layer_of := PackedByteArray()       # per cell: 0..3 flat layer, FACE, NONE
var orig := PackedInt32Array()          # heights_vox before the castle
var spines: Array = []                  # Array[Array[Vector2i]] summit -> foot (index space)
var spine_mask := PackedByteArray()
var wards: Array[Ward] = []             # terrace wards, layer 3 first
var summit: Ward = null
var changed := 0
var centroid := Vector2.ZERO            # raised mass centroid (cells)
var towers: Array[Vector2i] = []        # (size, height) of every tower / spire, filled by the wards build
var layout_cols := {}                   # voxel column key -> true: structure columns (mirror test)
var castle_voxels := 0
var detail_voxels := 0                  # talus + bulges
var stair_voxels := 0
var wall_voxels := 0
var bridges: Array = []                 # [a, b] cell pairs of the arched bridges, filled by the wards build
var trees := 0                          # foot / low-ledge trees, filled by the wards build
var elite_plan := {}                    # plan_elites(): {layers: id -> terrace layer, cols: id -> col, edges, approach (world cells), fp}
var approach_deg := NAN                 # angle of the approach: the front (towards START) when known, else the last regular layer's sites
var front_deg := NAN                    # angle from the summit towards the player's spawn (START site), NAN = unknown
var ward_stairs: Array = []             # {from: ward index, to: ward index (-1 summit, -2 foot), cells} of every carved ward stair
var base_spines := 0                    # summit-to-foot spines (the first entries of `spines`; ward stairs follow)
var floating_count := 0                 # castle voxels not connected to the ground, set by floating_voxels()
var openings: Array = []                # C5: {ward (index, -1 summit), cell (index), dir (outward), paths: [Vector2i], kind}
var main_top := -1                      # C6: dominant spire shaft top (voxel y), -1 = none built
var archetype := "HYRULE"               # C8: Cfg.ARCHETYPES key, seeded
var road_cells: Array[Vector2i] = []    # every routed path cell (index space), set in stamp_into (C9 watchtowers stand by roads)
var perimeter_towers := 0               # C9: outlying watchtowers built
var perimeter_wall := 0                 # C9: outer wall voxels
var wall = null                         # C9 v4.1: the outer wall plan (scripts/world/overworld_castle_wall.gd), null = none
var tower_tops: Array[int] = []         # C6: shaft tops of every other tower / spire
var unplaced: Array[int] = []           # castle elites no ward hosts (sites.pick_late places them)
var site_doors := {}                    # elite id -> Array[Vector2i] path door cells (index space), set in stamp_into
var _h := PackedInt32Array()
var _land := PackedByteArray()
var _water := PackedByteArray()
var _excl := PackedByteArray()
var _harm: Array = []                   # [[amp, phase]] radius wobble
var _grow_phase := 0.0
var _rng := RandomNumberGenerator.new()
## `scale` < 0 = Cfg.SPACING_SCALE (the test sweeps other scales without editing the cfg). `elites` = plan_elites() ({} = v4 scenery wards).
static func shape(t: Object, sites: RefCounted, p_seed: int, scale := -1.0, elites := {}) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load(PATH) as GDScript).new()
	r.seed_used = p_seed
	r.spacing_scale = scale if scale > 0.0 else Cfg.SPACING_SCALE
	r.elite_plan = elites
	r._run(t, sites)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
## Node ids of the castle elites (RunMap layers RunTuning.LAYERS .. boss layer - 1, type ELITE), sorted. sites.build(defer = these).
static func castle_elite_ids(map: RefCounted) -> Array:
	var out: Array = []
	for l in range(RunTuning.LAYERS, map.layers.size() - 1):
		for id in map.layers[l]:
			if int(map.nodes[id].type) == 1:   # RunMap.NodeType.ELITE
				out.append(int(id))
	out.sort()
	return out
## The castle elites for shape(): terrace layer per id (pack Layer 1 = the lowest = terrace 3 .. Layer 3 = terrace 1; the rule "farthest from
## the boss = lowest" is the RunMap layer order), column, the RunMap edges among them and to the boss, the approach (centroid of the last
## regular layer's sites, world cells) and the ELITE footprint (cells).
static func plan_elites(map: RefCounted, sites: RefCounted) -> Dictionary:
	var layers := {}
	var cols := {}
	var map_layer := {}
	var n_layers: int = map.layers.size() - 1 - RunTuning.LAYERS
	for l in range(RunTuning.LAYERS, map.layers.size() - 1):
		# The castle layer next to the boss is terrace 1, the one below it 2, ...
		var terrace: int = 1 + (n_layers - 1 - (l - RunTuning.LAYERS))
		if terrace < 1 or terrace > 3:
			continue
		for id in map.layers[l]:
			if int(map.nodes[id].type) == 1:
				layers[int(id)] = terrace
				cols[int(id)] = int(map.nodes[id].col)
				map_layer[int(id)] = l
	var edges: Array[Vector2i] = []
	var ids: Array = layers.keys()
	ids.sort()
	for id in ids:
		var nxt: Array = map.nodes[id].next_ids.duplicate()
		nxt.sort()
		for nid in nxt:
			if layers.has(int(nid)) or int(nid) == int(map.boss_id):
				edges.append(Vector2i(int(id), int(nid)))
	var acc := Vector2.ZERO
	var n := 0
	for id in map.layers[RunTuning.LAYERS - 1]:
		if sites.sites.has(id):
			acc += (sites.sites[id] as Object).centre
			n += 1
	var front := Vector2.INF
	if sites.sites.has(-1):
		front = (sites.sites[-1] as Object).centre
	# C9: RunMap edges into the Layer 1 (lowest) castle elites from outside the castle (the bonfires).
	var l1_in: Array[Vector2i] = []
	for node in map.nodes:
		if layers.has(int(node.id)):
			continue
		for nid in node.next_ids:
			if layers.has(int(nid)) and int(layers[int(nid)]) == 3:
				l1_in.append(Vector2i(int(node.id), int(nid)))
	l1_in.sort()
	return {"layers": layers, "cols": cols, "map_layer": map_layer, "edges": edges, "boss": int(map.boss_id), "front": front, "l1_in": l1_in,
			"approach": acc / float(n) if n > 0 else Vector2.INF, "fp": Cfg.ELITE_SITE_CELLS}
## Hands every hosted elite footprint to the sites (world cells). Call after shape() when ok.
func place_sites(sites: RefCounted) -> void:
	var cols: Dictionary = elite_plan.get("cols", {})
	var ml: Dictionary = elite_plan.get("map_layer", {})
	for w in wards:
		if w.elite_id < 0:
			continue
		sites.add_castle_site(w.elite_id, "ELITE", int(ml.get(w.elite_id, RunTuning.LAYERS)), int(cols.get(w.elite_id, 0)),
				Rect2i(w.site.position + Vector2i(x0, z0), w.site.size))
## Late-picked castle elites (no ward could host them) sit on unflattened ground: their footprint cells go to the median height (levels too),
## so the stamp's prefab platform is flat. `ids` = the late ones.
static func level_late_sites(t: Object, sites: RefCounted, ids: Array) -> void:
	var h: PackedInt32Array = t.heights_vox
	var levels: PackedInt32Array = t.levels
	var level_vox := roundi(Stage3D.STEP / OverworldVoxel.VOXEL_SIZE)
	for id in ids:
		if not sites.sites.has(id):
			continue
		var r: Rect2i = (sites.sites[id] as Object).rect
		var vals: Array[int] = []
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				vals.append(h[(z - t.z0) * t.nx + (x - t.x0)])
		vals.sort()
		var m: int = vals[vals.size() / 2]
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var i: int = (z - t.z0) * t.nx + (x - t.x0)
				h[i] = m
				levels[i] = (m + level_vox - 1) / level_vox
	t.heights_vox = h
	t.levels = levels
	t.set_meta("levels", levels)
## The ward hosting `id`, null = none.
func ward_of(id: int) -> Ward:
	for w in wards:
		if w.elite_id == id:
			return w
	return null
# --- public read API ------------------------------------------------------------------------------------------------------
func all_wards() -> Array[Ward]:
	var out: Array[Ward] = []
	if summit != null:
		out.append(summit)
	out.append_array(wards)
	return out
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	if not ok:
		out.append("castle: none (%s)" % why)
		return out
	out.append("castle archetype %s" % archetype)
	out.append("castle: boss %d, foot %d, layers L0..L3 +%s, front (to START) %.0f deg, cliff %.0f deg, slope %.0f deg, radius %.1f cells, zone %d cells (%d changed) rect %s, centroid offset %.1f vox, %.1f ms" % [
			boss_id, foot, str(layer_rel), front_deg, steep_deg, gentle_deg, radius_cells, zone_cells, changed, zone_rect,
			centroid.distance_to(centre) * cell_vox, build_ms])
	for k in spines.size():
		var s: Array = spines[k]
		out.append("castle spine %d: %d cells, %s -> %s" % [k, s.size(), s[0] if not s.is_empty() else Vector2i(-1, -1),
				s[s.size() - 1] if not s.is_empty() else Vector2i(-1, -1)])
	for w in all_wards():
		var kinds: Array[String] = []
		for st: Dictionary in w.structures:
			kinds.append("%s/%s" % [st["kind"], st["shape"]])
		out.append("castle ward L%d %s anchor %s angle %.0f floor %d, %d cells, link %d, ledge walks %d, gate %s, tallest %d, elite %d site %s%s, %d structures: %s" % [
				w.layer, w.kind, w.anchor, w.angle, w.floor_y, w.cells.size(), w.link.size(), w.ledges.size(), w.gate, w.tallest, w.elite_id, w.site,
				" descent" if w.descent else "", w.structures.size(), ", ".join(kinds)])
	for s: Dictionary in ward_stairs:
		out.append("castle ward stair %d -> %s: %d cells" % [int(s["from"]), _stair_target(int(s["to"])),
				(s["cells"] as Array).size()])
	if not unplaced.is_empty():
		out.append("castle elites with no ward: %s" % str(unplaced))
	out.append("castle voxels: %d (structures + walls %d, stairs %d, talus / bulges / ivy / trees %d), stamp %.1f ms" % [
			castle_voxels, wall_voxels, stair_voxels, detail_voxels, stamp_ms])
	out.append("castle bridges %d %s, foot trees %d" % [bridges.size(), str(bridges), trees])
	var kinds_n := {}
	for o: Dictionary in openings:
		kinds_n[o["kind"]] = int(kinds_n.get(o["kind"], 0)) + 1
	out.append("castle openings %d %s, dominant spire top %d, next shaft top %d" % [openings.size(), str(kinds_n), main_top,
			tower_tops.max() if not tower_tops.is_empty() else -1])
	out.append("castle outlying ruins (C9): %d watchtowers" % perimeter_towers)
	if wall != null:
		out.append("castle " + String(wall.explain()))
	return out
func content_hash() -> String:
	var flat: Array = [ok, boss_id, boss_rect, foot, layer_rel, steep_deg, gentle_deg, radius_cells, zone_rect, zone, layer_of, spines, archetype]
	for w in all_wards():
		flat.append([w.layer, w.kind, w.anchor, w.floor_y, w.cells, w.link, w.structures, w.gate, w.tallest, w.elite_id, w.site, w.descent, w.ledges])
	flat.append([ward_stairs, unplaced])
	flat.append([towers, castle_voxels])
	return DebugScript.hash_variant(flat)
## Index-space cell of a world cell.
func to_index(c: Vector2i) -> Vector2i:
	return Vector2i(c.x - x0, c.y - z0)
func in_grid(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < nx and c.y < nz
func height(c: Vector2i) -> int:
	return _h[c.y * nx + c.x]
func is_land(c: Vector2i) -> bool:
	return in_grid(c) and _land[c.y * nx + c.x] == 1 and _water[c.y * nx + c.x] == 0
# --- shape ----------------------------------------------------------------------------------------------------------------
func _run(t: Object, sites: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = roundi(1.0 / OverworldVoxel.VOXEL_SIZE)
	var total := nx * nz
	if t.heights_vox.size() != total:
		why = "terrain has no exact heights"
		return
	_h = t.heights_vox
	_land = t.land
	_water = t.water
	var ids: Array = sites.sites.keys()
	ids.sort()
	for id in ids:
		if (sites.sites[id] as Object).type_key == "BOSS":
			boss_id = id
			var r: Rect2i = (sites.sites[id] as Object).rect
			boss_rect = Rect2i(r.position - Vector2i(x0, z0), r.size)
			break
	if boss_id < 0:
		why = "no BOSS site"
		return
	_rng.seed = (seed_used ^ Cfg.SALT_CASTLE) & 0x7fffffff
	centre = Vector2(boss_rect.position) + Vector2(boss_rect.size) * 0.5
	var base_vox := 0
	if "underside" in t and t.underside != null:
		base_vox = int(t.underside.base_vox)
	top_cap = OverworldVoxel.MAX_HEIGHT - base_vox - Cfg.MAX_TOP_MARGIN
	_pick_layers()
	_build_exclusion(sites, ids)
	if _excl[(boss_rect.position.y + boss_rect.size.y / 2) * nx + boss_rect.position.x + boss_rect.size.x / 2] != 0:
		why = "boss footprint excluded"
		return
	steep_deg = _rng.randf_range(0.0, 360.0)
	gentle_deg = fposmod(steep_deg + 180.0 + _rng.randf_range(-Cfg.MASSIF_GENTLE_JITTER_DEG, Cfg.MASSIF_GENTLE_JITTER_DEG), 360.0)
	# The castle faces the player's spawn: the long slope (grand stair, main ward, main road) towards START, the cliff behind it.
	var front: Vector2 = elite_plan.get("front", Vector2.INF)
	if front.is_finite():
		front_deg = fposmod(rad_to_deg(atan2(front.y - float(z0) + 0.5 - centre.y, front.x - float(x0) + 0.5 - centre.x)), 360.0)
		gentle_deg = fposmod(front_deg + fposmod(steep_deg, 2.0 * Cfg.FRONT_JITTER_DEG) - Cfg.FRONT_JITTER_DEG, 360.0)
		steep_deg = fposmod(gentle_deg + 180.0 + fposmod(steep_deg * 7.0, 2.0 * Cfg.MASSIF_GENTLE_JITTER_DEG) - Cfg.MASSIF_GENTLE_JITTER_DEG, 360.0)
	radius_cells = maxf(float(_rng.randi_range(Cfg.MASSIF_FOOT_RADIUS.x, Cfg.MASSIF_FOOT_RADIUS.y)) * spacing_scale / cell_vox,
			float(Cfg.MASSIF_MIN_CLIFF_CELLS + Cfg.SUMMIT_GROW.y + 2))
	# C8 archetype (seeded, own hash so the other rolls stay as they were).
	var roll := _hash(seed_used & 0xffff, 7, 503, Cfg.SALT_CASTLE) % 100
	var acc := 0
	archetype = Cfg.ARCHETYPE_NAMES[0]
	for k in Cfg.ARCHETYPE_NAMES.size():
		acc += Cfg.ARCHETYPE_WEIGHTS[k]
		if roll < acc:
			archetype = Cfg.ARCHETYPE_NAMES[k]
			break
	var arch: Dictionary = Cfg.ARCHETYPES[archetype]
	_harm.clear()
	for k in Cfg.MASSIF_HARMONICS:
		_harm.append([_rng.randf_range(0.4, 1.0) * Cfg.MASSIF_WOBBLE * float(arch["massif_wobble"]), _rng.randf_range(0.0, TAU)])
	_grow_phase = _rng.randf_range(0.0, TAU)
	var apron_cells := float(_rng.randi_range(Cfg.APRON.x, Cfg.APRON.y)) * spacing_scale / cell_vox
	orig = _h.duplicate()
	foot = _pick_foot(apron_cells)
	var nh := orig.duplicate()
	massif.resize(total)
	massif.fill(0)
	zone.resize(total)
	zone.fill(0)
	var reach := ceili(radius_cells * (1.0 + Cfg.MASSIF_GENTLE_STRETCH + Cfg.MASSIF_WOBBLE * Cfg.MASSIF_HARMONICS) + apron_cells) + 2
	var box := boss_rect.grow(reach).intersection(Rect2i(0, 0, nx, nz))
	for iz in range(box.position.y, box.end.y):
		for ix in range(box.position.x, box.end.x):
			var i := iz * nx + ix
			var c := Vector2i(ix, iz)
			if boss_rect.has_point(c):
				nh[i] = foot + layer_rel[0]
				massif[i] = 1
				continue
			if _excl[i] != 0:
				continue
			var v := Vector2(ix + 0.5, iz + 0.5) - centre
			var deg := fposmod(rad_to_deg(atan2(v.y, v.x)), 360.0)
			var d := _rect_dist(c)
			var g := _summit_grow(deg)
			if d <= g:
				nh[i] = foot + layer_rel[0]
				massif[i] = 1
				continue
			var rr := _radius(deg)
			var u := (d - g) / maxf(rr - g, 1.0)
			if u < 1.0:
				massif[i] = 1
				var p := lerpf(Cfg.PROFILE_POW_GENTLE, Cfg.PROFILE_POW_STEEP, _steepness(deg))
				var m := float(layer_rel[0]) * lerpf(1.0 - pow(u, p), pow(1.0 - u, Cfg.PROFILE_POW_BLOCK), Cfg.SUMMIT_BLOCK)
				m += Cfg.RIDGE_AMP * (_ridged(ix, iz) * 2.0 - 1.0) * 4.0 * u * (1.0 - u)
				var tr := _terrace(m, ix, iz)
				var new_h := foot + tr.x
				if new_h >= orig[i] or (tr.y != FACE and tr.y != NONE and u < 0.9):
					nh[i] = new_h
				continue
			var ad := d - rr
			if ad < apron_cells and foot > orig[i]:
				var w := 1.0 - ad / apron_cells
				nh[i] = orig[i] + roundi(float(foot - orig[i]) * w)
	_relieve_holes(nh, box)
	_carve_spines(nh)
	# Zone: every cell whose height differs, plus the massif.
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	for i in total:
		if nh[i] != orig[i]:
			changed += 1
			zone[i] = 1
		if massif[i] == 1:
			zone[i] = 1
		if zone[i] == 1:
			zone_cells += 1
			var c := Vector2i(i % nx, i / nx)
			lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
			hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	if zone_cells < Cfg.MIN_ZONE_CELLS:
		why = "only %d massif cells (land too short)" % zone_cells
		return
	zone_rect = Rect2i(lo, hi - lo + Vector2i.ONE)
	# Commit to the terrain (in place).
	for i in total:
		_h[i] = nh[i]
	_layers_from_heights()
	_pick_wards()
	_assign_elites()
	_carve_ward_stairs()
	_ledge_links()
	_grow_zone()
	_despike()
	_layers_from_heights()
	changed = 0
	for i in total:
		if _h[i] != orig[i]:
			changed += 1
	_centroid()
	_commit_bookkeeping(t)
	ok = true
## Sites, rivers (their kept rings) inside the massif would sit in pits. Every massif cell is capped at the nearest kept cell's height +
## HOLE_SLOPE per cell (city-block distance, two-pass transform), never below its original height: scree slopes climb from every pit, so the
## paths of the sites around the mountain can always leave them. The summit stays.
func _relieve_holes(nh: PackedInt32Array, box: Rect2i) -> void:
	var w := box.size.x
	var hgt := box.size.y
	var big := 1 << 28
	var cap := PackedInt32Array()
	cap.resize(w * hgt)
	for z in hgt:
		for x in w:
			var i := (box.position.y + z) * nx + box.position.x + x
			cap[z * w + x] = orig[i] if _excl[i] == 2 else big
	var d := Cfg.HOLE_SLOPE
	for z in hgt:
		for x in w:
			var k := z * w + x
			if x > 0:
				cap[k] = mini(cap[k], cap[k - 1] + d)
			if z > 0:
				cap[k] = mini(cap[k], cap[k - w] + d)
	for z in range(hgt - 1, -1, -1):
		for x in range(w - 1, -1, -1):
			var k := z * w + x
			if x < w - 1:
				cap[k] = mini(cap[k], cap[k + 1] + d)
			if z < hgt - 1:
				cap[k] = mini(cap[k], cap[k + w] + d)
	var summit_h := foot + layer_rel[0]
	for z in hgt:
		for x in w:
			var c := Vector2i(box.position.x + x, box.position.y + z)
			var i := c.y * nx + c.x
			if _excl[i] != 0 or boss_rect.has_point(c) or nh[i] == orig[i]:
				continue
			if nh[i] == summit_h and _rect_dist(c) <= float(Cfg.SUMMIT_GROW.y) + 1.0:
				continue
			nh[i] = maxi(orig[i], mini(nh[i], cap[z * w + x]))
## Layer heights above the foot: seeded integers in the ranges, each >= LAYER_MIN_GAP_H above the one below. L3 first.
func _pick_layers() -> void:
	var rel: Array[int] = [0, 0, 0, 0]
	var below := 0
	for k in range(3, -1, -1):
		var rg: Vector2i = Cfg.LAYER_HEIGHTS[k]
		var lo := maxi(rg.x, below + Cfg.LAYER_MIN_GAP_H) if k < 3 else rg.x
		var hi := maxi(rg.y, lo)
		rel[k] = _rng.randi_range(lo, hi)
		below = rel[k]
	layer_rel = rel
## Cells the castle never touches: off land / grid border (1), water + ring and other footprints + ring (2: the massif slopes down to them).
func _build_exclusion(sites: RefCounted, ids: Array) -> void:
	var total := nx * nz
	_excl.resize(total)
	_excl.fill(0)
	var wr := Cfg.WATER_CLEAR_CELLS
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if _land[i] == 0 or ix < Cfg.BORDER_CELLS or iz < Cfg.BORDER_CELLS or ix >= nx - Cfg.BORDER_CELLS or iz >= nz - Cfg.BORDER_CELLS:
				_excl[i] = 1
				continue
			if _water[i] == 1:
				for dz in range(-wr, wr + 1):
					for dx in range(-wr, wr + 1):
						var jx := ix + dx
						var jz := iz + dz
						if jx >= 0 and jz >= 0 and jx < nx and jz < nz:
							if _excl[jz * nx + jx] == 0:
								_excl[jz * nx + jx] = 2
	for id in ids:
		if id == boss_id:
			continue
		var r: Rect2i = (sites.sites[id] as Object).rect
		var g := Rect2i(r.position - Vector2i(x0, z0), r.size).grow(Cfg.KEEP_OFF_CELLS).intersection(Rect2i(0, 0, nx, nz))
		for iz in range(g.position.y, g.end.y):
			for ix in range(g.position.x, g.end.x):
				if _excl[iz * nx + ix] == 0:
					_excl[iz * nx + ix] = 2
## Foot = median original height of the land ring just outside the foot radius (cells that may change).
func _pick_foot(apron_cells: float) -> int:
	var vals: Array[int] = []
	var reach := ceili(radius_cells * (1.0 + Cfg.MASSIF_GENTLE_STRETCH + Cfg.MASSIF_WOBBLE * Cfg.MASSIF_HARMONICS) + apron_cells) + 2
	var box := boss_rect.grow(reach).intersection(Rect2i(0, 0, nx, nz))
	for iz in range(box.position.y, box.end.y):
		for ix in range(box.position.x, box.end.x):
			var i := iz * nx + ix
			if _excl[i] != 0 or _land[i] == 0:
				continue
			var v := Vector2(ix + 0.5, iz + 0.5) - centre
			var deg := fposmod(rad_to_deg(atan2(v.y, v.x)), 360.0)
			var d := _rect_dist(Vector2i(ix, iz)) - _radius(deg)
			if d >= 0.0 and d < apron_cells + 1.0:
				vals.append(orig[i])
	if vals.is_empty():
		var c := boss_rect.position + boss_rect.size / 2
		return orig[c.y * nx + c.x]
	vals.sort()
	return maxi(vals[vals.size() / 2], 1)
## Euclid distance (cells) from the cell centre to the boss footprint (0 inside).
func _rect_dist(c: Vector2i) -> float:
	var px := float(c.x) + 0.5
	var pz := float(c.y) + 0.5
	var dx := maxf(maxf(float(boss_rect.position.x) - px, px - float(boss_rect.end.x)), 0.0)
	var dz := maxf(maxf(float(boss_rect.position.y) - pz, pz - float(boss_rect.end.y)), 0.0)
	return sqrt(dx * dx + dz * dz)
## Summit plateau grow beyond the footprint (cells), per angle: SUMMIT_GROW.x .. .y by a slow angular wave + cell-size wobble.
func _summit_grow(deg: float) -> float:
	var a := deg_to_rad(deg)
	var s := 0.5 + 0.35 * sin(a * 2.0 + _grow_phase) + 0.15 * sin(a * 5.0 + _grow_phase * 1.7)
	return lerpf(float(Cfg.SUMMIT_GROW.x), float(Cfg.SUMMIT_GROW.y) + 0.6, clampf(s, 0.0, 1.0))
## 0 on the long-slope side, 1 on the cliff side.
func _steepness(deg: float) -> float:
	return clampf(0.5 - 0.5 * cos(deg_to_rad(deg - steep_deg)), 0.0, 1.0)
## Foot radius beyond the summit edge (cells) at angle `deg`: stretched on the long-slope side, shrunk on the cliff side, wobbled.
func _radius(deg: float) -> float:
	var a := deg_to_rad(deg)
	var s := 1.0 + Cfg.MASSIF_GENTLE_STRETCH * maxf(cos(a - deg_to_rad(gentle_deg)), 0.0) \
			- Cfg.MASSIF_STEEP_SHRINK * maxf(cos(a - deg_to_rad(steep_deg)), 0.0)
	for k in _harm.size():
		s += float(_harm[k][0]) * sin(a * float(k + 2) + float(_harm[k][1]))
	return maxf(radius_cells * s, float(Cfg.MASSIF_MIN_CLIFF_CELLS + Cfg.SUMMIT_GROW.y))
## Profile height m (voxels above the foot) -> Vector2i(terraced height above the foot, layer: 0..3 flat, FACE, NONE = foot).
## Levels A = [0, L3, L2, L1, L0]. Inside interval k the first `share` of it is the flat terrace of A[k] (share = noise along the ledge), the rest is
## the face: 0..FACE_STEPS_MAX intermediate steps (noise per cell) + jitter. Terrace tops are exact.
func _terrace(m: float, ix: int, iz: int) -> Vector2i:
	var a: Array[int] = [0, layer_rel[3], layer_rel[2], layer_rel[1], layer_rel[0]]
	if m >= float(a[4]):
		return Vector2i(a[4], 0)
	if m <= 0.0:
		return Vector2i(0, NONE)
	var k := 0
	while k < 3 and m >= float(a[k + 1]):
		k += 1
	var span := a[k + 1] - a[k]
	var t := (m - float(a[k])) / float(span)
	var share := lerpf(Cfg.TERRACE_SHARE.x, Cfg.TERRACE_SHARE.y, _vnoise(float(ix), float(iz), Cfg.TERRACE_SHARE_CELLS, 11 + k))
	if t < share:
		return Vector2i(a[k], NONE if k == 0 else 4 - k)
	var s := (t - share) / maxf(1.0 - share, 0.001)
	var steps := mini(int(_vnoise(float(ix), float(iz), 3.0, 23 + k) * float(Cfg.FACE_STEPS_MAX + 1)), Cfg.FACE_STEPS_MAX)
	var h := a[k] + int(floor(s * float(steps + 1))) * span / (steps + 1)
	h += _hash(ix, iz, 31, Cfg.SALT_CASTLE) % (Cfg.FACE_JITTER * 2 + 1) - Cfg.FACE_JITTER
	h = clampi(h, a[k] + 1, a[k + 1] - 1)
	return Vector2i(h, FACE)
## Winding stair spines from the summit edge down to the foot. Each step moves one cell (axis-aligned), drops at most SPINE_DROP_MAX voxels
## (the cell is cut or built to fit), keeps its heading for a seeded run, prefers moving outward and the ground's own drop.
func _carve_spines(nh: PackedInt32Array) -> void:
	var total := nx * nz
	spine_mask.resize(total)
	spine_mask.fill(0)
	var base_deg := fposmod(gentle_deg + _rng.randf_range(-25.0, 25.0), 360.0)
	for k in Cfg.SPINES:
		var deg := base_deg
		if k > 0:
			var side := 1.0 if _rng.randi_range(0, 1) == 0 else -1.0
			deg = fposmod(base_deg + side * _rng.randf_range(Cfg.SPINE_BACK_ANGLE_DEG.x, Cfg.SPINE_BACK_ANGLE_DEG.y) * k, 360.0)
		var path: Array[Vector2i] = []
		for attempt in 6:
			var trial := deg + float((attempt + 1) / 2) * Cfg.SPINE_TRY_STEP_DEG * (1.0 if attempt % 2 == 1 else -1.0)
			path = _walk_spine(nh.duplicate(), trial, k)
			if path.size() >= 4:
				path = _walk_spine(nh, trial, k)
				break
		if path.size() >= 2:
			spines.append(path)
			for c in path:
				spine_mask[c.y * nx + c.x] = 1
	base_spines = spines.size()
func _walk_spine(nh: PackedInt32Array, deg: float, k: int) -> Array[Vector2i]:
	var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
	# Start: the summit cell outside the footprint that lies furthest along `dir`.
	var start := Vector2i(-1, -1)
	var best := -INF
	var summit_h := foot + layer_rel[0]
	var box := boss_rect.grow(Cfg.SUMMIT_GROW.y + 2).intersection(Rect2i(0, 0, nx, nz))
	for iz in range(box.position.y, box.end.y):
		for ix in range(box.position.x, box.end.x):
			var c := Vector2i(ix, iz)
			var i := iz * nx + ix
			if boss_rect.has_point(c) or massif[i] == 0 or nh[i] != summit_h or spine_mask[i] == 1:
				continue
			var sc := (Vector2(ix + 0.5, iz + 0.5) - centre).dot(dir)
			if sc > best:
				best = sc
				start = c
	if start.x < 0:
		return []
	return _walk_from(nh, start, deg, k, {})
## The spine walk from `start` (kept as the first cell, height unchanged) outward along `deg` down to the foot; `blocked` cells are never entered.
func _walk_from(nh: PackedInt32Array, start: Vector2i, deg: float, k: int, blocked: Dictionary) -> Array[Vector2i]:
	var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
	var summit_h := foot + layer_rel[0]
	var out: Array[Vector2i] = []
	var visited := {}
	out.append(start)
	visited[start] = true
	var cur := start
	var hp := nh[start.y * nx + start.x]
	var heading := _axis_of(dir)
	var run := _rng.randi_range(Cfg.SPINE_RUN.x, Cfg.SPINE_RUN.y)
	for step in Cfg.SPINE_MAX_CELLS:
		var pick := -1
		var pick_score := -INF
		for di in DIRS.size():
			var n: Vector2i = cur + DIRS[di]
			if not in_grid(n) or visited.has(n) or boss_rect.has_point(n) or blocked.has(n):
				continue
			var j := n.y * nx + n.x
			if _excl[j] != 0 or _land[j] == 0 or _water[j] == 1 or spine_mask[j] == 1:
				continue
			if massif[j] == 1 and nh[j] == summit_h:
				continue
			var radial := (Vector2(n.x + 0.5, n.y + 0.5) - centre).normalized()
			var sc := Vector2(DIRS[di]).dot(radial) * 1.2
			if DIRS[di] == heading:
				sc += 1.0 if run > 0 else -0.8
			if DIRS[di] == -heading:
				sc -= 1.5
			if nh[j] == hp and massif[j] == 1:
				sc += 0.5   # walk along a ledge before the next flight
			var need := hp - nh[j]
			if need > Cfg.SPINE_DROP_MAX:
				sc -= float(need - Cfg.SPINE_DROP_MAX) * 0.15
			elif need < 0:
				sc -= float(-need) * 0.2
			sc += float(_hash(n.x, n.y, 41 + k, Cfg.SALT_CASTLE) % 60) / 100.0
			if sc > pick_score:
				pick_score = sc
				pick = di
		if pick < 0:
			break
		if DIRS[pick] != heading:
			heading = DIRS[pick]
			run = _rng.randi_range(Cfg.SPINE_RUN.x, Cfg.SPINE_RUN.y)
		else:
			run -= 1
		cur = cur + DIRS[pick]
		var ci := cur.y * nx + cur.x
		var nv := clampi(nh[ci], hp - Cfg.SPINE_DROP_MAX, hp)
		nh[ci] = nv
		hp = nv
		visited[cur] = true
		out.append(cur)
		if hp <= foot + 1 or (massif[ci] == 0 and nv == orig[ci]):
			break
	return out
static func _axis_of(v: Vector2) -> Vector2i:
	if absf(v.x) >= absf(v.y):
		return Vector2i(1 if v.x >= 0.0 else -1, 0)
	return Vector2i(0, 1 if v.y >= 0.0 else -1)
## layer_of from the final heights: massif cells at exactly foot + L_k are layer k, other massif cells FACE, the rest NONE.
func _layers_from_heights() -> void:
	var total := nx * nz
	layer_of.resize(total)
	layer_of.fill(NONE)
	for i in total:
		if massif[i] == 0:
			continue
		layer_of[i] = FACE
		for k in 4:
			if _h[i] == foot + layer_rel[k]:
				layer_of[i] = k
				break
## Centroid of the raised mass (weight = height gained over the original), index-space cells.
func _centroid() -> void:
	var sw := 0.0
	var acc := Vector2.ZERO
	for i in nx * nz:
		var w := float(maxi(_h[i] - orig[i], 0))
		if w <= 0.0:
			continue
		acc += Vector2(i % nx + 0.5, i / nx + 0.5) * w
		sw += w
	centroid = acc / sw if sw > 0.0 else centre
## Wards: one per terrace layer (WARDS_PER_LAYER), layer 3 first near the grand stair, the others ~WARD_ANGLE_SPREAD around the summit.
## A ward = flat cells of its layer flood-filled from the best anchor (enough flat ground, angle near its target), spine cells left out.
func _pick_wards() -> void:
	var used := {}
	var target := gentle_deg
	if not spines.is_empty():
		var s0: Array = spines[0]
		var mid: Vector2i = s0[s0.size() / 2]
		target = fposmod(rad_to_deg(atan2(mid.y + 0.5 - centre.y, mid.x + 0.5 - centre.x)), 360.0)
	# Section 0b: the main lowest ward faces the approach (the last regular layer's sites).
	var app: Vector2 = elite_plan.get("approach", Vector2.INF)
	if not is_nan(front_deg):
		approach_deg = front_deg
		target = approach_deg
	elif app.is_finite():
		approach_deg = fposmod(rad_to_deg(atan2(app.y - float(z0) + 0.5 - centre.y, app.x - float(x0) + 0.5 - centre.x)), 360.0)
		target = approach_deg
	var targets := {}
	targets[3] = [target]
	for s in [1.0, -1.0]:
		targets[3].append(fposmod(target + s * (Cfg.LOW_SPREAD + _rng.randf_range(-Cfg.LOW_JITTER, Cfg.LOW_JITTER)), 360.0))
	var mid0 := fposmod(target + Cfg.MID_OFFSET + _rng.randf_range(-Cfg.MID_JITTER, Cfg.MID_JITTER), 360.0)
	targets[2] = [mid0, fposmod(mid0 + Cfg.MID_SPREAD + _rng.randf_range(-Cfg.MID_JITTER, Cfg.MID_JITTER), 360.0)]
	targets[1] = [steep_deg]
	for layer in [3, 2, 1]:
		var kinds: Array[String] = []
		if layer == 1:
			kinds.append(Cfg.TOP_WARD_KIND)
		else:
			kinds.assign(Cfg.ELITE_KINDS)
			for i in range(kinds.size() - 1, 0, -1):
				var j := _rng.randi_range(0, i)
				var tmp := kinds[i]
				kinds[i] = kinds[j]
				kinds[j] = tmp
		for n in Cfg.WARDS_PER_LAYER[layer]:
			var tl: Array = targets[layer]
			var w := _pick_ward(layer, float(tl[n % tl.size()]), used)
			if w == null:
				continue
			w.kind = kinds[n % kinds.size()]
			for c in w.cells:
				used[c] = true
			w.link = _link_to_spine(w)
			wards.append(w)
	summit = Ward.new()
	summit.layer = 0
	summit.kind = Cfg.SUMMIT_KIND
	# The summit gatehouse faces the grand stair (spine 0, on the front).
	if not spines.is_empty() and (spines[0] as Array).size() > 1:
		summit.stair_head = spines[0][1]
	summit.floor_y = foot + layer_rel[0]
	summit.anchor = boss_rect.position + boss_rect.size / 2
	for i in nx * nz:
		if layer_of[i] == 0 and spine_mask[i] == 0:
			summit.cells.append(Vector2i(i % nx, i / nx))
func _pick_ward(layer: int, target: float, used: Dictionary) -> Ward:
	var best: Vector2i = Vector2i(-1, -1)
	var best_score := -INF
	var r: int = Cfg.WARD_RADIUS_OF_LAYER[layer]
	var min_cells: int = Cfg.WARD_MIN_CELLS_OF_LAYER[layer]
	# Section 4: the ward's bounding box is at most WARD_SIZE_OF_LAYER.y voxels a side.
	var box_n: int = maxi((Cfg.WARD_SIZE_OF_LAYER[layer].y + Cfg.WARD_SIZE_SLACK) / cell_vox, 2)
	var floor_y := foot + layer_rel[layer]
	for iz in range(zone_rect.position.y, zone_rect.end.y):
		for ix in range(zone_rect.position.x, zone_rect.end.x):
			var i := iz * nx + ix
			if layer_of[i] != layer or spine_mask[i] == 1 or used.has(Vector2i(ix, iz)):
				continue
			# Ground the ward could stand on: its own ledge plus face cells close to its height (the pad), whatever the outline.
			var cnt := 0
			for dz in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if _pad_ok(Vector2i(ix + dx, iz + dz), layer, floor_y, used):
						cnt += 1 if layer_of[(iz + dz) * nx + ix + dx] != layer else 2
			if cnt < min_cells * 2:
				continue
			var deg := fposmod(rad_to_deg(atan2(iz + 0.5 - centre.y, ix + 0.5 - centre.x)), 360.0)
			var off := absf(fposmod(deg - target + 180.0, 360.0) - 180.0)
			var sc := float(cnt) * 0.5 - off / 4.0 + float(_hash(ix, iz, 51 + layer, Cfg.SALT_CASTLE) % 100) / 200.0
			for w in wards:
				if Vector2(w.anchor).distance_to(Vector2(ix, iz)) < float(r * 2):
					sc -= 40.0
				# Section 0b: wards of one layer spread around the summit.
				var sep := absf(fposmod(w.angle - deg + 180.0, 360.0) - 180.0)
				if w.layer == layer and sep < float(Cfg.LOW_MIN_SEP if layer == 3 else Cfg.MID_MIN_SEP):
					sc -= 200.0
			if sc > best_score:
				best_score = sc
				best = Vector2i(ix, iz)
	if best.x < 0:
		return null
	var w := Ward.new()
	w.layer = layer
	w.anchor = best
	w.angle = fposmod(rad_to_deg(atan2(best.y + 0.5 - centre.y, best.x + 0.5 - centre.x)), 360.0)
	w.floor_y = floor_y
	# Pad within the section 4 size box; a ward that cannot get enough ground in it takes its full pad (an elite host beats the size rule; the
	# validator reports the size).
	w.cells = _flood_pad(best, layer, floor_y, used, r, box_n)
	var probe := Ward.new()
	probe.cells = w.cells
	probe.anchor = best
	if w.cells.size() < min_cells or _site_rect(probe, Cfg.ELITE_SITE_CELLS).size.x == 0:
		w.cells = _flood_pad(best, layer, floor_y, used, r, 1 << 10)
	if w.cells.size() < min_cells:
		return null
	for c in w.cells:
		_h[c.y * nx + c.x] = floor_y
		layer_of[c.y * nx + c.x] = layer
	w.cells.sort()
	return w
## Section 0b: castle elites onto the wards of their terrace layer. Wards ordered by their angle from the approach, elites by column, paired
## in order (so stairs between neighbouring layers do not cross). An elite whose layer has no free ward, or whose ward has no room for its
## footprint, goes to `unplaced`.
func _assign_elites() -> void:
	var layers: Dictionary = elite_plan.get("layers", {})
	if layers.is_empty():
		return
	var cols: Dictionary = elite_plan.get("cols", {})
	var fp: Vector2i = elite_plan.get("fp", Vector2i(2, 2))
	var ref := approach_deg if not is_nan(approach_deg) else gentle_deg
	for layer in [3, 2, 1]:
		var es: Array = []
		for id in layers:
			if int(layers[id]) == layer:
				es.append(int(id))
		es.sort_custom(func(a: int, b: int) -> bool:
			if int(cols.get(a, 0)) != int(cols.get(b, 0)):
				return int(cols.get(a, 0)) < int(cols.get(b, 0))
			return a < b)
		var ws: Array = []
		for w in wards:
			if w.layer == layer:
				ws.append(w)
		ws.sort_custom(func(a: Ward, b: Ward) -> bool:
			return fposmod(a.angle - ref + 180.0, 360.0) < fposmod(b.angle - ref + 180.0, 360.0))
		var k := 0
		for id in es:
			var host: Ward = null
			while k < ws.size() and host == null:
				var w: Ward = ws[k]
				k += 1
				var rect := _site_rect(w, fp)
				if rect.size.x > 0:
					w.site = rect
					w.elite_id = id
					host = w
			if host == null:
				unplaced.append(id)
	unplaced.sort()
## Footprint rect (index space) fully on the ward's cells, most ring cells on the ward too (doors open onto the ward), then nearest the anchor.
## Rect2i() = no room.
func _site_rect(w: Ward, fp: Vector2i) -> Rect2i:
	var set := {}
	for c in w.cells:
		set[c] = true
	var best := Rect2i()
	var best_sc := -INF
	for c in w.cells:
		var ok := true
		for dz in fp.y:
			for dx in fp.x:
				if not set.has(c + Vector2i(dx, dz)):
					ok = false
		if not ok:
			continue
		var ring := 0
		for dz in range(-1, fp.y + 1):
			for dx in range(-1, fp.x + 1):
				if (dx < 0 or dz < 0 or dx >= fp.x or dz >= fp.y) and set.has(c + Vector2i(dx, dz)):
					ring += 1
		var mid := Vector2(c) + Vector2(fp) * 0.5
		var sc := float(ring) * 2.0 - mid.distance_to(Vector2(w.anchor) + Vector2(0.5, 0.5))
		if sc > best_sc:
			best_sc = sc
			best = Rect2i(c, fp)
	return best
## Section 0b stairs (kept as spines: the wards build lays treads): every RunMap edge between two hosted elites (lower ward up to the upper
## ward) or to the boss (up to the summit), then from every lowest-layer ward a stair down to the foot on its own side (cells within
## DESCENT_CONE_DEG of its angle). Routed by _route_stair (shortest, with a detour when it is too short for the drop), heights cut / built
## linearly so each step drops <= SPINE_DROP_MAX. A ward's stair_head = the first cell of its descent, else of a stair arriving from below.
func _carve_ward_stairs() -> void:
	var edges: Array = elite_plan.get("edges", [])
	var boss: int = int(elite_plan.get("boss", -1))
	var blocked := {}
	for w in all_wards():
		for c in w.cells:
			blocked[c] = true
	for e: Vector2i in edges:
		var lo := ward_of(e.x)
		var hi: Ward = summit if e.y == boss else ward_of(e.y)
		if lo == null or hi == null or hi.floor_y <= lo.floor_y:
			continue
		var goal := {}
		for c in lo.cells:
			if lo.site.size.x == 0 or not lo.site.has_point(c):
				goal[c] = lo.floor_y
		var path := _route_stair(_free_cells(hi), hi.floor_y, goal, blocked, NAN)
		ward_stairs.append({"from": wards.find(lo), "to": -1 if hi == summit else wards.find(hi), "cells": path})
		if path.is_empty():
			continue
		_apply_stair(path)
		if hi != summit and hi.stair_head.x < 0:
			hi.stair_head = path[1]
	for w in wards:
		if w.layer != 3 or w.elite_id < 0:
			continue
		# Goal: open ground at the foot on the ward's side.
		var goal := {}
		var box := zone_rect.grow(Cfg.DESCENT_REACH_CELLS).intersection(Rect2i(0, 0, nx, nz))
		for iz in range(box.position.y, box.end.y):
			for ix in range(box.position.x, box.end.x):
				var c := Vector2i(ix, iz)
				var i := iz * nx + ix
				if massif[i] == 1 or blocked.has(c) or spine_mask[i] == 1 or _excl[i] != 0 or _land[i] == 0 or _water[i] == 1:
					continue
				if _h[i] > foot + Cfg.SPINE_DROP_MAX or not _in_cone(c, w.angle, Cfg.DESCENT_CONE_DEG):
					continue
				goal[c] = _h[i]
		var path := _route_stair(_free_cells(w), w.floor_y, goal, blocked, w.angle)
		ward_stairs.append({"from": wards.find(w), "to": -2, "cells": path})
		if path.is_empty():
			continue
		_apply_stair(path)
		w.descent = true
		w.stair_head = path[1]
	# Higher elite wards with no wall-walk to a spine: their own stair to the nearest summit spine (never only reachable through another elite).
	for w in wards:
		if w.layer == 3 or w.elite_id < 0 or not w.link.is_empty():
			continue
		var goal := {}
		for k in base_spines:
			for c: Vector2i in spines[k]:
				goal[c] = _h[c.y * nx + c.x]
		var path := _route_stair(_free_cells(w), w.floor_y, goal, blocked, NAN)
		ward_stairs.append({"from": wards.find(w), "to": -3, "cells": path})
		if path.is_empty():
			continue
		_apply_stair(path)
		w.descent = true
		if w.stair_head.x < 0:
			w.stair_head = path[1]
## Section 1 lateral links: on every layer with two or more wards, each ward to the next one around the summit (angle order, the last back to
## the first when there are three or more): a ledge walk over massif cells (BFS, |dh| per step <= LINK_STEP_MAX, at most LEDGE_MAX_CELLS,
## never into another ward, a stair or the boss footprint). Heights are not changed; the wards build lays a broken wall-walk on it.
func _ledge_links() -> void:
	for layer in [3, 2, 1]:
		var ws: Array = []
		for w in wards:
			if w.layer == layer:
				ws.append(w)
		if ws.size() < 2:
			continue
		ws.sort_custom(func(a: Ward, b: Ward) -> bool: return a.angle < b.angle)
		var pairs := ws.size() if ws.size() >= 3 else 1
		for k in pairs:
			var a: Ward = ws[k]
			var b: Ward = ws[(k + 1) % ws.size()]
			var run := _ledge_bfs(a, b)
			if not run.is_empty():
				a.ledges.append(run)
func _ledge_bfs(a: Ward, b: Ward) -> Array[Vector2i]:
	var goal := {}
	for c in b.cells:
		goal[c] = true
	var others := {}
	for w in all_wards():
		if w != a and w != b:
			for c in w.cells:
				others[c] = true
	var prev := {}
	var depth := {}
	var q: Array[Vector2i] = []
	for c in a.cells:
		prev[c] = c
		depth[c] = 0
		q.append(c)
	var qi := 0
	var hit := Vector2i(-1, -1)
	while qi < q.size() and hit.x < 0:
		var c: Vector2i = q[qi]
		qi += 1
		if int(depth[c]) >= Cfg.LEDGE_MAX_CELLS:
			continue
		for d in DIRS:
			var n: Vector2i = c + d
			if prev.has(n) or not in_grid(n) or others.has(n) or boss_rect.has_point(n):
				continue
			var j := n.y * nx + n.x
			if massif[j] == 0 or _excl[j] != 0 or _water[j] == 1 or (spine_mask[j] == 1 and not goal.has(n)):
				continue
			if absi(_h[j] - _h[c.y * nx + c.x]) > Cfg.LINK_STEP_MAX:
				continue
			prev[n] = c
			depth[n] = int(depth[c]) + 1
			if goal.has(n):
				hit = n
				break
			q.append(n)
	var out: Array[Vector2i] = []
	if hit.x < 0:
		return out
	var c := hit
	while not a.cells.has(c):
		out.append(c)
		c = prev[c]
	out.append(c)
	out.reverse()
	return out
## Ward cells a stair may leave from: off the elite footprint.
func _free_cells(w: Ward) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in w.cells:
		if w.site.size.x == 0 or not w.site.has_point(c):
			out.append(c)
	return out
## Within `cone` degrees of `deg` around the summit centre.
func _in_cone(c: Vector2i, deg: float, cone: float) -> bool:
	var a := fposmod(rad_to_deg(atan2(c.y + 0.5 - centre.y, c.x + 0.5 - centre.x)), 360.0)
	return absf(fposmod(a - deg + 180.0, 360.0) - 180.0) <= cone
## Stair route from one of `starts` (floor `top_h`) to a cell of `goal` (cell -> its height): [start, inner cells.., goal cell], every inner
## cell free (not blocked, no spine / stair, not excluded, dry land, off the boss footprint; inside STAIR_CONE_DEG of `cone_deg` when given).
## BFS distances from the starts and from the goals; the waypoint with the fewest inner cells whose route is long enough for the drop
## (inner + 1 >= ceil(drop / SPINE_DROP_MAX)) wins, ties by cell order. A route that would reuse a cell is skipped. The inner heights are set
## here (linear from top_h to the goal height). [] = none within WARD_STAIR_MAX_CELLS.
func _route_stair(starts: Array[Vector2i], top_h: int, goal: Dictionary, blocked: Dictionary, cone_deg: float) -> Array[Vector2i]:
	if starts.is_empty() or goal.is_empty():
		return []
	var start_set := {}
	for s in starts:
		start_set[s] = true
	var free := func(c: Vector2i) -> bool:
		if not in_grid(c) or blocked.has(c) or goal.has(c) or start_set.has(c) or boss_rect.has_point(c):
			return false
		var i := c.y * nx + c.x
		if spine_mask[i] == 1 or _excl[i] != 0 or _land[i] == 0 or _water[i] == 1:
			return false
		return is_nan(cone_deg) or _in_cone(c, cone_deg, Cfg.STAIR_CONE_DEG)
	# From the starts: ds[c] = inner index (1 = next to a start), ps = parent (a start cell for index 1).
	var ds := {}
	var ps := {}
	var q: Array[Vector2i] = []
	for s in starts:
		for d in DIRS:
			var n: Vector2i = s + d
			if not ds.has(n) and free.call(n):
				ds[n] = 1
				ps[n] = s
				q.append(n)
	var qi := 0
	while qi < q.size():
		var c: Vector2i = q[qi]
		qi += 1
		if int(ds[c]) >= Cfg.WARD_STAIR_MAX_CELLS:
			continue
		for d in DIRS:
			var n: Vector2i = c + d
			if not ds.has(n) and free.call(n):
				ds[n] = int(ds[c]) + 1
				ps[n] = c
				q.append(n)
	# From the goals: dg[c] = steps to a goal cell (1 = next to one), pg = next cell towards it, gh = that goal's height.
	var dg := {}
	var pg := {}
	var gh := {}
	q.clear()
	var gkeys: Array = goal.keys()
	gkeys.sort()
	for g: Vector2i in gkeys:
		for d in DIRS:
			var n: Vector2i = g + d
			if not dg.has(n) and ds.has(n):
				dg[n] = 1
				pg[n] = g
				gh[n] = int(goal[g])
				q.append(n)
	qi = 0
	while qi < q.size():
		var c: Vector2i = q[qi]
		qi += 1
		for d in DIRS:
			var n: Vector2i = c + d
			if not dg.has(n) and ds.has(n):
				dg[n] = int(dg[c]) + 1
				pg[n] = c
				gh[n] = gh[c]
				q.append(n)
	# Waypoint: fewest inner cells that still fit the drop.
	var cands: Array = []
	for w: Vector2i in dg:
		var inner: int = int(ds[w]) + int(dg[w]) - 1
		var need: int = _stair_steps(absi(top_h - int(gh[w]))) - 1
		if inner >= maxi(need, 1) and inner <= Cfg.WARD_STAIR_MAX_CELLS:
			cands.append([inner, w])
	cands.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] < b[0]
		return (a[1] as Vector2i) < (b[1] as Vector2i))
	for cand: Array in cands.slice(0, 64):
		var w: Vector2i = cand[1]
		var head: Array[Vector2i] = []
		var c := w
		while ds.has(c):
			head.append(c)
			c = ps[c]
		var start := c
		head.reverse()
		var tail: Array[Vector2i] = []
		c = pg.get(w, w)
		while not goal.has(c):
			tail.append(c)
			c = pg[c]
		var end := c
		var seen := {}
		var ok := true
		for x in head + tail:
			if seen.has(x):
				ok = false
				break
			seen[x] = true
		if not ok:
			continue
		var path: Array[Vector2i] = [start]
		path.append_array(head)
		path.append_array(tail)
		path.append(end)
		var m := path.size() - 2
		var low: int = int(goal[end])
		var hs := _stair_heights(top_h, low, m + 1)
		for k in range(1, m + 1):
			_h[path[k].y * nx + path[k].x] = hs[k]
		return path
	return []
## Cell steps a stair needs for a height difference `dh`: the drop steps (<= SPINE_DROP_MAX each) plus a landing after every LANDING_EVERY.
static func _stair_steps(dh: int) -> int:
	if dh <= 0:
		return 1
	var drops := ceili(float(dh) / float(Cfg.SPINE_DROP_MAX))
	var landings := maxi(ceili(float(dh) / float(Cfg.LANDING_EVERY)) - 1, 0)
	return drops + landings
## Heights along a stair of `n` steps from `top_h` to `low` (index 0 = top_h, n = low): the landings (flat steps, as many as the drop needs, spread
## evenly) and the drop shared evenly over the other steps.
static func _stair_heights(top_h: int, low: int, n: int) -> PackedInt32Array:
	var dh := top_h - low
	var landings := maxi(ceili(float(absi(dh)) / float(Cfg.LANDING_EVERY)) - 1, 0)
	landings = mini(landings, maxi(n - ceili(float(absi(dh)) / float(Cfg.SPINE_DROP_MAX)), 0))
	var flat := {}
	for j in landings:
		flat[clampi(roundi(float(j + 1) * float(n) / float(landings + 1)), 1, n - 1)] = true
	var moving := n - flat.size()
	var out := PackedInt32Array()
	out.resize(n + 1)
	out[0] = top_h
	var done := 0
	for s in range(1, n + 1):
		# Step s runs from out[s - 1] to out[s]; a landing keeps the height.
		if not flat.has(s):
			done += 1
		out[s] = top_h - roundi(float(done) * float(dh) / float(maxi(moving, 1)))
	return out
## Marks a routed stair (heights already set by _route_stair) in the spine mask and keeps it as a spine. Its end cells (ward / summit floors,
## open ground) are not marked.
func _apply_stair(path: Array[Vector2i]) -> void:
	for k in range(1, path.size() - 1):
		spine_mask[path[k].y * nx + path[k].x] = 1
	spines.append(path)
## Name of a ward stair's upper / outer end: -1 summit, -2 foot, -3 spine, else a ward index.
static func _stair_target(to: int) -> String:
	return ["spine", "foot", "summit"][to + 3] if to < 0 else "ward %d" % to
## Cells changed by the ward stairs join the zone (terrain outside the zone stays identical).
func _grow_zone() -> void:
	var lo := zone_rect.position
	var hi := zone_rect.end - Vector2i.ONE
	for i in nx * nz:
		if _h[i] != orig[i] and zone[i] == 0:
			zone[i] = 1
			zone_cells += 1
			var c := Vector2i(i % nx, i / nx)
			lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
			hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	zone_rect = Rect2i(lo, hi - lo + Vector2i.ONE)
## Pad: flood from the anchor over the ledge and the face cells within PAD_TOL of it (cut / filled to the floor), inside r cells and a box of
## box_n cells a side. The noise bites the outline beyond PAD_CORE cells, so the pad follows the ledge, never a disc or a square.
func _flood_pad(best: Vector2i, layer: int, floor_y: int, used: Dictionary, r: int, box_n: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var seen := {best: true}
	var queue: Array[Vector2i] = [best]
	var qi := 0
	while qi < queue.size():
		var c: Vector2i = queue[qi]
		qi += 1
		out.append(c)
		for d in DIRS:
			var n: Vector2i = c + d
			if seen.has(n) or absi(n.x - best.x) > r or absi(n.y - best.y) > r:
				continue
			seen[n] = true
			if not _pad_ok(n, layer, floor_y, used):
				continue
			if n.x < best.x - (box_n - 1) / 2 or n.x > best.x + box_n / 2 or n.y < best.y - (box_n - 1) / 2 or n.y > best.y + box_n / 2:
				continue
			var far := maxi(absi(n.x - best.x), absi(n.y - best.y))
			if far > Cfg.PAD_CORE and _vnoise(float(n.x), float(n.y), 2.5, 71 + layer) > 0.62:
				continue
			queue.append(n)
	return out
## A cell a ward pad may take: massif, not spine / boss / another ward, its own ledge or a face cell within PAD_TOL of the floor.
func _pad_ok(c: Vector2i, layer: int, floor_y: int, used: Dictionary) -> bool:
	if not in_grid(c) or used.has(c) or boss_rect.has_point(c):
		return false
	var i := c.y * nx + c.x
	if massif[i] == 0 or spine_mask[i] == 1 or _excl[i] != 0:
		return false
	if layer_of[i] == layer:
		return true
	return layer_of[i] == FACE and absi(_h[i] - floor_y) <= Cfg.PAD_TOL
## Wall-walk from the ward to the nearest spine cell: BFS over zone cells, |dh| per step <= LINK_STEP_MAX, at most LINK_MAX_CELLS.
func _link_to_spine(w: Ward) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var prev := {}
	var queue: Array[Vector2i] = []
	for c in w.cells:
		prev[c] = c
		queue.append(c)
	var depth := {}
	for c in w.cells:
		depth[c] = 0
	var qi := 0
	var hit := Vector2i(-1, -1)
	while qi < queue.size() and hit.x < 0:
		var c: Vector2i = queue[qi]
		qi += 1
		if int(depth[c]) >= Cfg.LINK_MAX_CELLS:
			continue
		for d in DIRS:
			var n: Vector2i = c + d
			if prev.has(n) or not in_grid(n):
				continue
			var j := n.y * nx + n.x
			if zone[j] == 0 or _excl[j] != 0 or _water[j] == 1 or boss_rect.has_point(n):
				continue
			if absi(_h[j] - _h[c.y * nx + c.x]) > Cfg.LINK_STEP_MAX:
				continue
			prev[n] = c
			depth[n] = int(depth[c]) + 1
			if spine_mask[j] == 1:
				hit = n
				break
			queue.append(n)
	if hit.x < 0:
		return out
	var c := hit
	while not w.cells.has(c):
		out.append(c)
		c = prev[c]
	out.reverse()
	return out
## levels (ceil, tokens never sink), meta levels / max, no ledge on the zone (+1 ring).
func _commit_bookkeeping(t: Object) -> void:
	var level_vox := roundi(Stage3D.STEP / OverworldVoxel.VOXEL_SIZE)
	var levels: PackedInt32Array = t.levels
	var max_level := 0
	for i in nx * nz:
		if _land[i] == 1 and _h[i] != orig[i]:
			levels[i] = (_h[i] + level_vox - 1) / level_vox
		if _land[i] == 1:
			max_level = maxi(max_level, levels[i])
	t.levels = levels
	t.set_meta("levels", levels)
	# C5 entry zones for the paths: ward k -> k + 1, summit -> wards.size() + 1 (overworld_paths spreads the ways in).
	var zones := PackedInt32Array()
	zones.resize(nx * nz)
	for k in wards.size():
		for c in wards[k].cells:
			zones[c.y * nx + c.x] = k + 1
	if summit != null:
		for c in summit.cells:
			zones[c.y * nx + c.x] = wards.size() + 1
	t.set_meta("entry_zones", zones)
	if t.has_meta("max"):
		var mx: Vector3 = t.get_meta("max")
		t.set_meta("max", Vector3(mx.x, maxf(mx.y, float(max_level) * Stage3D.STEP), mx.z))
	# Flatten's retaining-wall cells (cut sites) inside the zone are no longer cut: their faces are rock again.
	if "flat_wall" in t and t.flat_wall.size() == nx * nz:
		var fw: PackedByteArray = t.flat_wall
		for i in nx * nz:
			if zone[i] == 1 and _h[i] != orig[i]:
				fw[i] = 0
		t.flat_wall = fw
	if "flat_no_ledge" in t and t.flat_no_ledge.size() == nx * nz:
		var nl: PackedByteArray = t.flat_no_ledge
		for iz in nz:
			for ix in nx:
				if zone[iz * nx + ix] == 0:
					continue
				for dz in range(-1, 2):
					for dx in range(-1, 2):
						var jx := ix + dx
						var jz := iz + dz
						if jx >= 0 and jz >= 0 and jx < nx and jz < nz:
							nl[jz * nx + jx] = 1
		t.flat_no_ledge = nl
# --- stamp ----------------------------------------------------------------------------------------------------------------
## Called by OverworldStamp._run (stamp = that builder, mid-build). Writes the castle voxels into stamp._cols, marks stamp.castle_cols and adds the boss Entry.
func stamp_into(stamp: RefCounted, paths: RefCounted) -> void:
	var t0 := Time.get_ticks_usec()
	var doors: Array = []
	if paths != null:
		for d: Vector3i in paths.doors.get(boss_id, []):
			doors.append(Vector2i(d.x - x0, d.y - z0))
	doors.sort()
	site_doors.clear()
	for w in wards:
		if w.elite_id < 0:
			continue
		var sd: Array = []
		if paths != null:
			for d: Vector3i in paths.doors.get(w.elite_id, []):
				sd.append(Vector3i(d.x - x0, d.y - z0, d.z))
		sd.sort()
		site_doors[w.elite_id] = sd
	_find_openings(paths)
	var b = WardsScript.new()
	b.setup(self, stamp, doors)
	b.build()
	castle_voxels = b.written + b.stair_written
	detail_voxels = b.detail_written
	stair_voxels = b.stair_written
	wall_voxels = b.written - b.detail_written
	layout_cols = b.layout_cols
	bridges = b.bridges
	trees = b.trees
	_add_boss_entry(stamp, doors)
	for w in wards:
		if w.elite_id >= 0:
			_add_elite_entry(stamp, w)
	stamp_ms = (Time.get_ticks_usec() - t0) / 1000.0
func _add_boss_entry(stamp: RefCounted, doors: Array) -> void:
	var cv := cell_vox
	var vs := OverworldVoxel.VOXEL_SIZE
	var e = StampScript.Entry.new()
	e.id = boss_id
	e.type_key = "BOSS"
	e.prefab = "castle"
	e.variant = summit.kind.to_lower()
	e.floor_y = foot + layer_rel[0]
	e.rect_vox = Rect2i(boss_rect.position * cv, boss_rect.size * cv)
	e.box = e.rect_vox
	e.pick_vox = summit.prefab_rect   # the hover frame on the castle building (empty = the footprint)
	e.entrance = -1
	e.top = summit.tallest
	for w in wards:
		e.top = maxi(e.top, w.tallest + w.floor_y - e.floor_y)
	e.voxels = castle_voxels
	var sv: Vector2i = e.rect_vox.position + e.rect_vox.size / 2
	if not doors.is_empty():
		var dc: Vector2i = doors[0]
		sv = dc * cv + Vector2i(cv / 2, cv / 2)
		e.door = sv
	e.stand_vox = sv
	e.stand = Vector3(float(x0) - 0.5 + (float(sv.x) + 0.5) * vs, float(e.floor_y) * vs, float(z0) - 0.5 + (float(sv.y) + 0.5) * vs)
	stamp.entries[boss_id] = e
## C5: every place a routed path steps from outside into a ward or the summit (the first cell inside). One opening per (ward, cell); `paths` =
## the roads using it (Vector2i(from_id, to_id)), sorted. The kind (GATE / POSTERN / BREACH) is set by the wards build once the gates exist.
func _find_openings(paths: RefCounted) -> void:
	openings.clear()
	road_cells.clear()
	if paths == null:
		return
	var seen := {}
	for road in paths.roads:
		for wc: Vector2i in road["cells"]:
			var ic: Vector2i = wc - Vector2i(x0, z0)
			if not seen.has(ic):
				seen[ic] = true
				road_cells.append(ic)
	road_cells.sort()
	var owner := {}
	for k in wards.size():
		for c in wards[k].cells:
			owner[c] = k
	for c in summit.cells:
		owner[c] = -1
	var at := {}
	for road in paths.roads:
		var cells: Array = road["cells"]
		var rk := Vector2i(int(road["from_id"]), int(road["to_id"]))
		for i in range(1, cells.size()):
			var p: Vector2i = (cells[i - 1] as Vector2i) - Vector2i(x0, z0)
			var q: Vector2i = (cells[i] as Vector2i) - Vector2i(x0, z0)
			for pair in [[p, q], [q, p]]:
				var outside: Vector2i = pair[0]
				var inside: Vector2i = pair[1]
				if not owner.has(inside) or (owner.has(outside) and owner[outside] == owner[inside]):
					continue
				var key := Vector3i(int(owner[inside]), inside.x, inside.y)
				if not at.has(key):
					at[key] = {"ward": int(owner[inside]), "cell": inside, "dir": outside - inside, "paths": [], "kind": ""}
				if not (at[key]["paths"] as Array).has(rk):
					(at[key]["paths"] as Array).append(rk)
	var keys: Array = at.keys()
	keys.sort()
	for key in keys:
		(at[key]["paths"] as Array).sort()
		openings.append(at[key])
## Stamp Entry of a hosted elite: pick rect = its footprint, floor = the ward floor, height = the ward's tallest voxel, stand point = its first
## path door (else the footprint centre).
func _add_elite_entry(stamp: RefCounted, w: Ward) -> void:
	var cv := cell_vox
	var vs := OverworldVoxel.VOXEL_SIZE
	var e = StampScript.Entry.new()
	e.id = w.elite_id
	e.type_key = "ELITE"
	e.prefab = "castle"
	e.variant = w.kind.to_lower()
	e.floor_y = w.floor_y
	e.rect_vox = Rect2i(w.site.position * cv, w.site.size * cv)
	e.box = e.rect_vox
	e.pick_vox = w.prefab_rect
	e.entrance = -1
	e.top = maxi(w.tallest, 1)
	var sv: Vector2i = e.rect_vox.position + e.rect_vox.size / 2
	var sd: Array = site_doors.get(w.elite_id, [])
	if not sd.is_empty():
		var dc := Vector2i((sd[0] as Vector3i).x, (sd[0] as Vector3i).y)
		sv = dc * cv + Vector2i(cv / 2, cv / 2)
		e.door = sv
	e.stand_vox = sv
	e.stand = Vector3(float(x0) - 0.5 + (float(sv.x) + 0.5) * vs, float(e.floor_y) * vs, float(z0) - 0.5 + (float(sv.y) + 0.5) * vs)
	stamp.entries[w.elite_id] = e
## C4 graph check: wards (index), summit, foot and the summit spines joined by every built link (ward stairs, ledge walks, wall-walks to a
## spine; a summit spine joins the summit and the foot). Returns the ward indices NOT connected to the summit and the foot (-1 = the summit
## itself cut off from the foot).
func unreachable_wards() -> Array[int]:
	var nw := wards.size()
	var summit_n := nw
	var foot_n := nw + 1
	var parent: Array[int] = []
	for k in nw + 2 + base_spines:
		parent.append(k)
	var find := func(a: int) -> int:
		while parent[a] != a:
			parent[a] = parent[parent[a]]
			a = parent[a]
		return a
	var join := func(a: int, b: int) -> void:
		parent[find.call(a)] = find.call(b)
	var spine_of := func(c: Vector2i) -> int:
		for k in base_spines:
			if (spines[k] as Array).has(c):
				return nw + 2 + k
		return -1
	var ward_at := func(c: Vector2i) -> int:
		for k in nw:
			if wards[k].cells.has(c):
				return k
		return -1
	for k in base_spines:
		join.call(nw + 2 + k, summit_n)
		join.call(nw + 2 + k, foot_n)
	for s: Dictionary in ward_stairs:
		var cells: Array = s["cells"]
		if cells.is_empty():
			continue
		var to := int(s["to"])
		var other := summit_n if to == -1 else (foot_n if to == -2 else to)
		if to == -3:
			other = spine_of.call(cells[cells.size() - 1])
		if other >= 0:
			join.call(int(s["from"]), other)
	for k in nw:
		var w: Ward = wards[k]
		for ledge: Array in w.ledges:
			var b: int = ward_at.call(ledge[ledge.size() - 1])
			if b >= 0:
				join.call(k, b)
		if not w.link.is_empty():
			var sp: int = spine_of.call(w.link[w.link.size() - 1])
			if sp >= 0:
				join.call(k, sp)
	var out: Array[int] = []
	if find.call(summit_n) != find.call(foot_n):
		out.append(-1)
	for k in nw:
		if find.call(k) != find.call(foot_n):
			out.append(k)
	return out
## C3 output: face segments (retaining wall candidates). Every zone cell edge where the cell stands >= FACE_MIN_DROP over its neighbour:
## Vector4i(x, z, dir index into DIRS, drop), index space, x / z / dir order.
func face_segments() -> Array[Vector4i]:
	var out: Array[Vector4i] = []
	for iz in range(zone_rect.position.y, zone_rect.end.y):
		for ix in range(zone_rect.position.x, zone_rect.end.x):
			var i := iz * nx + ix
			if zone[i] == 0 or _land[i] == 0:
				continue
			for di in DIRS.size():
				var n := Vector2i(ix, iz) + DIRS[di]
				if not in_grid(n):
					continue
				var drop := _h[i] - _h[n.y * nx + n.x]
				if drop >= Cfg.FACE_MIN_DROP:
					out.append(Vector4i(ix, iz, di, drop))
	return out
## C3 "no spikes": every spike cell (see spikes()) goes down to its highest neighbour. Lowering never makes a new spike.
func _despike() -> void:
	for c in spikes():
		var i := c.y * nx + c.x
		var hi := -(1 << 20)
		for d in DIRS:
			var n: Vector2i = c + d
			if in_grid(n):
				hi = maxi(hi, _h[n.y * nx + n.x])
		_h[i] = hi
## C3 "no spikes": zone cells (off the summit, the wards and the stairs) standing >= SPIKE_MIN over all four neighbours. Index space, sorted.
func spikes() -> Array[Vector2i]:
	var keep := {}
	for w in all_wards():
		for c in w.cells:
			keep[c] = true
	var out: Array[Vector2i] = []
	for iz in range(zone_rect.position.y, zone_rect.end.y):
		for ix in range(zone_rect.position.x, zone_rect.end.x):
			var c := Vector2i(ix, iz)
			var i := iz * nx + ix
			if zone[i] == 0 or keep.has(c) or boss_rect.has_point(c) or spine_mask[i] == 1:
				continue
			var low := 1 << 20
			for d in DIRS:
				var n: Vector2i = c + d
				if in_grid(n):
					low = mini(low, _h[i] - _h[n.y * nx + n.x])
			if low >= Cfg.SPIKE_MIN:
				out.append(c)
	return out
## CORE "no floating voxels": castle voxels (stamp columns marked castle_cols) not connected to the ground. A voxel is grounded when it sits
## on or in the terrain of its column (y <= cell height) or touches a terrain face sideways (a neighbour column's ground is above it);
## grounding spreads through the castle voxels (6 neighbours), so eaves, lintels, bridge decks and tree crowns count when carried.
## Returns the floating voxel positions (vx, y, vz), sorted, at most `limit`.
func floating_voxels(stamp: RefCounted, limit := 64) -> Array[Vector3i]:
	var cv := cell_vox
	var szv := nz * cv
	var occ := {}
	var cols: PackedByteArray = stamp.castle_cols
	var keys: Array = stamp._cols.keys()
	keys.sort()
	for key: int in keys:
		if key >= cols.size() or cols[key] != 1:
			continue
		var col: Dictionary = stamp._cols[key]
		for y: int in col:
			occ[Vector3i(key / szv, y, key % szv)] = true
	var ground := func(vx: int, vz: int) -> int:
		if vx < 0 or vz < 0 or vx >= nx * cv or vz >= szv:
			return -1
		return _h[(vz / cv) * nx + vx / cv]
	var q: Array[Vector3i] = []
	var seen := {}
	for p: Vector3i in occ:
		var on := p.y <= int(ground.call(p.x, p.z))
		if not on:
			for d in DIRS:
				if int(ground.call(p.x + d.x, p.z + d.y)) > p.y:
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
			if occ.has(n) and not seen.has(n):
				seen[n] = true
				q.append(n)
	var out: Array[Vector3i] = []
	for p: Vector3i in occ:
		if not seen.has(p):
			out.append(p)
	out.sort()
	if out.size() > limit:
		out.resize(limit)
	floating_count = occ.size() - seen.size()
	return out
## CORE output meta of a hosted node (the boss = summit, a castle elite = its ward), {} when not hosted. World cells for rects and stair
## cells, voxel columns (index space) for the gate:
## {kind, layer, floor, gate, stand (world point, from the stamp Entry when built), pick_rect, tallest, towers: [{kind, box, height}],
##  stairs: [[cells..]] (the stairs touching this ward / summit), zone_rect}.
func site_meta(id: int, stamp: RefCounted = null) -> Dictionary:
	var w: Ward = summit if id == boss_id else ward_of(id)
	if w == null:
		return {}
	var off := Vector2i(x0, z0)
	var pick := Rect2i(boss_rect.position + off, boss_rect.size) if w == summit else Rect2i(w.site.position + off, w.site.size)
	var towers: Array = []
	for st: Dictionary in w.structures:
		if st["kind"] in ["tower", "spire", "main_spire"]:
			towers.append({"kind": st["kind"], "box": st["box"], "height": st["height"]})
	var cells := {}
	for c in w.cells:
		cells[c] = true
	var stairs: Array = []
	for k in spines.size():
		var s: Array = spines[k]
		# The summit spines start on a summit stair cell (kept out of summit.cells), so they count by index.
		var touches := (w == summit and k < base_spines) or (not s.is_empty() and (cells.has(s[0]) or cells.has(s[s.size() - 1])))
		if not touches:
			continue
		var ws: Array[Vector2i] = []
		for c: Vector2i in s:
			ws.append(c + off)
		stairs.append(ws)
	var stand := Vector3.INF
	if stamp != null and stamp.has_entry(id):
		stand = stamp.stand_point(id)
	return {"kind": w.kind, "layer": w.layer, "floor": w.floor_y, "gate": w.gate, "stand": stand, "pick_rect": pick, "tallest": w.tallest,
			"towers": towers, "stairs": stairs, "zone_rect": Rect2i(zone_rect.position + off, zone_rect.size)}
## C9 v4.1 outer wall lines (empty without a wall): bonfire -> hosted Layer 1 elite routes checked against their own openings.
func wall_check(paths: RefCounted) -> Array[String]:
	if wall == null:
		return []
	var l1: Array = []
	for e: Vector2i in elite_plan.get("l1_in", []):
		if ward_of(e.y) != null:
			l1.append(e)
	return wall.check(paths, l1)
## True when the castle hosts node `id` (the stamp gives it no prefab).
func hosts(id: int) -> bool:
	return id == boss_id or ward_of(id) != null
# --- validator (C10, section 0 additions) ---------------------------------------------------------------------------------
func check() -> Array[String]:
	var out: Array[String] = []
	if not ok:
		return out
	# Layer gaps.
	for k in 3:
		if layer_rel[k] - layer_rel[k + 1] < Cfg.LAYER_MIN_GAP_H:
			out.append("layers L%d / L%d only %d apart" % [k, k + 1, layer_rel[k] - layer_rel[k + 1]])
	out.append_array(_check_elites())
	# Section 4 numbers: ward size per layer and ward height.
	for w in wards:
		var lo := Vector2i(1 << 20, 1 << 20)
		var hi := Vector2i(-1, -1)
		for c in w.cells:
			lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
			hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
		var side := (maxi(hi.x - lo.x, hi.y - lo.y) + 1) * cell_vox
		var rg: Vector2i = Cfg.WARD_SIZE_OF_LAYER[w.layer]
		if side < rg.x or side > rg.y + Cfg.WARD_SIZE_SLACK:
			out.append("ward L%d %s size %d voxels outside %d-%d (+%d slack)" % [w.layer, w.kind, side, rg.x, rg.y, Cfg.WARD_SIZE_SLACK])
		if w.tallest < Cfg.WARD_HEIGHT.x or w.tallest > Cfg.WARD_HEIGHT.y:
			out.append("ward L%d %s height %d outside %d-%d" % [w.layer, w.kind, w.tallest, Cfg.WARD_HEIGHT.x, Cfg.WARD_HEIGHT.y])
	# C6: the dominant spire over every other shaft top by MAIN_SPIRE_OVER; the summit gatehouse facing the grand stair.
	if main_top < 0:
		out.append("summit has no dominant spire")
	elif not tower_tops.is_empty() and main_top - tower_tops.max() < Cfg.MAIN_SPIRE_OVER:
		out.append("dominant spire only %d over the next shaft top (< %d)" % [main_top - tower_tops.max(), Cfg.MAIN_SPIRE_OVER])
	if summit.gate.x >= 0 and summit.stair_head.x >= 0:
		var mid := (Vector2(summit.anchor) + Vector2(0.5, 0.5)) * float(cell_vox)
		var to_gate := Vector2(summit.gate) - mid
		var to_stair := (Vector2(summit.stair_head) + Vector2(0.5, 0.5)) * float(cell_vox) - mid
		if to_gate.dot(to_stair) <= 0.0:
			out.append("summit gatehouse does not face the grand stair")
	# Massif centroid offset.
	var off := centroid.distance_to(centre) * float(cell_vox)
	if off < Cfg.CHECK_CENTROID_MIN:
		out.append("massif centroid %.1f voxels from the boss anchor (< %d)" % [off, Cfg.CHECK_CENTROID_MIN])
	# Terrace outlines: compactness, ellipse fit, ledge width spread (all cells of the layer).
	for layer in [1, 2, 3]:
		var comp := _layer_cells(layer)
		if comp.size() < 6:
			continue
		var cpt := _compactness(comp)
		if cpt > Cfg.CHECK_COMPACTNESS_MAX:
			out.append("L%d terrace compactness %.2f > %.2f" % [layer, cpt, Cfg.CHECK_COMPACTNESS_MAX])
		var iou := _ellipse_iou(comp)
		if iou > Cfg.CHECK_ELLIPSE_IOU_MAX:
			out.append("L%d terrace outline within %.0f%% of its ellipse (IoU %.2f)" % [layer, (1.0 - Cfg.CHECK_ELLIPSE_IOU_MAX) * 100.0, iou])
		var ratio := _ledge_ratio(layer)
		if ratio < Cfg.CHECK_LEDGE_RATIO_MIN:
			out.append("L%d ledge width spread %.1fx < %.1fx" % [layer, ratio, Cfg.CHECK_LEDGE_RATIO_MIN])
	# Structures per ward, shapes, towers.
	for w in all_wards():
		if w.structures.size() < Cfg.CHECK_MIN_STRUCTURES:
			out.append("ward L%d %s has %d structures (< %d)" % [w.layer, w.kind, w.structures.size(), Cfg.CHECK_MIN_STRUCTURES])
		var all_rect := true
		for st: Dictionary in w.structures:
			if st["shape"] != "rect":
				all_rect = false
		if all_rect and not w.structures.is_empty():
			out.append("ward L%d %s: every footprint is a rectangle" % [w.layer, w.kind])
	var seen := {}
	for tv in towers:
		if seen.has(tv):
			out.append("two towers share size %d and height %d" % [tv.x, tv.y])
		seen[tv] = true
	var mir := mirror_overlap()
	if mir >= Cfg.CHECK_MIRROR_MAX:
		out.append("layout mirror overlap %.2f >= %.2f" % [mir, Cfg.CHECK_MIRROR_MAX])
	return out
## Section 0b validator: elites per layer (3 / 2 / 1 of the plan, fill order), angle spread on a layer, gates facing different ways, >= 2
## foot-to-summit routes, every elite ward reachable on its own (a descent, or a wall-walk to a stair spine), layer heights ordered.
func _check_elites() -> Array[String]:
	var out: Array[String] = []
	var layers: Dictionary = elite_plan.get("layers", {})
	if layers.is_empty():
		return out
	for layer in [3, 2, 1]:
		var want := 0
		for id in layers:
			if int(layers[id]) == layer:
				want += 1
		var got: Array[Ward] = []
		for w in wards:
			if w.layer == layer and w.elite_id >= 0:
				got.append(w)
		if got.size() < want:
			out.append("terrace %d hosts %d of %d elites" % [layer, got.size(), want])
		var min_sep := 360.0
		for a in got.size():
			for b in range(a + 1, got.size()):
				min_sep = minf(min_sep, absf(fposmod(got[a].angle - got[b].angle + 180.0, 360.0) - 180.0))
		var need := float(Cfg.LOW_SPREAD - Cfg.LOW_JITTER) if layer == 3 else float(Cfg.MID_SPREAD - Cfg.MID_JITTER)
		if got.size() >= 2 and min_sep < need:
			out.append("terrace %d elites only %.0f deg apart (< %.0f)" % [layer, min_sep, need])
		var dirs := {}
		for w in got:
			if w.gate.x < 0:
				continue
			var gd := Vector2(w.gate) - (Vector2(w.anchor) + Vector2(0.5, 0.5)) * float(cell_vox)
			var key := _axis_of(gd)
			if dirs.has(key) and got.size() <= 4:
				out.append("terrace %d: two elite gates face %s" % [layer, key])
			dirs[key] = true
	# Foot-to-summit routes: spines from the summit (reach the foot by construction) + summit stairs whose lower ward reaches the foot.
	var foot_ok := {}
	for w in wards:
		if w.descent or not w.link.is_empty():
			foot_ok[wards.find(w)] = true
	for pass_i in 3:
		for s: Dictionary in ward_stairs:
			if (s["cells"] as Array).is_empty():
				continue
			if int(s["to"]) >= 0 and foot_ok.has(int(s["from"])):
				foot_ok[int(s["to"])] = true
	var routes := base_spines
	for s: Dictionary in ward_stairs:
		if int(s["to"]) == -1 and not (s["cells"] as Array).is_empty() and foot_ok.has(int(s["from"])):
			routes += 1
	if routes < 2:
		out.append("only %d foot-to-summit route(s)" % routes)
	for w in wards:
		if w.elite_id >= 0 and not w.descent and w.link.is_empty():
			out.append("elite %d ward (terrace %d) has no own way down (no descent, no wall-walk to a spine)" % [w.elite_id, w.layer])
	for s: Dictionary in ward_stairs:
		if (s["cells"] as Array).is_empty():
			out.append("no stair from ward %d to %s" % [int(s["from"]), _stair_target(int(s["to"]))])
	# C5 entry spread: with ENTRY_SPREAD_MIN_PATHS+ paths into a ward, no opening serves more than ENTRY_SPREAD_MAX_PCT of them.
	var per_ward := {}
	for o: Dictionary in openings:
		var lst: Array = per_ward.get(int(o["ward"]), [])
		lst.append(o)
		per_ward[int(o["ward"])] = lst
	var wkeys: Array = per_ward.keys()
	wkeys.sort()
	for wk in wkeys:
		var all := {}
		for o: Dictionary in per_ward[wk]:
			for p in o["paths"]:
				all[p] = true
		if all.size() < Cfg.ENTRY_SPREAD_MIN_PATHS:
			continue
		# Openings within ENTRY_GROUP_CELLS of each other are one way in (one gap in the wall).
		var lst: Array = per_ward[wk]
		var group: Array[int] = []
		for k in lst.size():
			group.append(k)
		for a in lst.size():
			for b in range(a + 1, lst.size()):
				var ca: Vector2i = lst[a]["cell"]
				var cb: Vector2i = lst[b]["cell"]
				if absi(ca.x - cb.x) + absi(ca.y - cb.y) <= Cfg.ENTRY_GROUP_CELLS:
					var ga := group[a]
					var gb := group[b]
					for k in lst.size():
						if group[k] == gb:
							group[k] = ga
		var served := {}
		var where := {}
		for k in lst.size():
			var g := group[k]
			if not served.has(g):
				served[g] = {}
				where[g] = lst[k]["cell"]
			for p in lst[k]["paths"]:
				served[g][p] = true
		var gks: Array = served.keys()
		gks.sort()
		for g in gks:
			var n: int = (served[g] as Dictionary).size()
			if n * 100 > all.size() * Cfg.ENTRY_SPREAD_MAX_PCT:
				out.append("%s: way in at %s serves %d of %d paths (> %d%%)" % ["summit" if int(wk) == -1 else "ward %d" % int(wk), where[g],
						n, all.size(), Cfg.ENTRY_SPREAD_MAX_PCT])
	return out
## Metrics as one line (the validator thresholds next to them).
func metrics_text() -> String:
	var parts: Array[String] = []
	for layer in [1, 2, 3]:
		var comp := _layer_cells(layer)
		if comp.size() < 6:
			parts.append("L%d -" % layer)
			continue
		parts.append("L%d cpt %.2f iou %.2f ledge %.1fx" % [layer, _compactness(comp), _ellipse_iou(comp), _ledge_ratio(layer)])
	return "castle metrics: %s, centroid %.1f vox, mirror %.2f, towers %d" % [
			", ".join(parts), centroid.distance_to(centre) * cell_vox, mirror_overlap(), towers.size()]
## Every cell of a terrace layer (its whole outline: all ledge pieces around the massif).
func _layer_cells(layer: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for iz in range(zone_rect.position.y, zone_rect.end.y):
		for ix in range(zone_rect.position.x, zone_rect.end.x):
			if layer_of[iz * nx + ix] == layer:
				out.append(Vector2i(ix, iz))
	return out
## 4 pi A / P^2 on the cell outline.
func _compactness(comp: Array[Vector2i]) -> float:
	var cellset := {}
	for c in comp:
		cellset[c] = true
	var per := 0
	for c in comp:
		for d in DIRS:
			if not cellset.has(c + d):
				per += 1
	return 4.0 * PI * float(comp.size()) / float(per * per) if per > 0 else 1.0
## IoU of the region with the ellipse of the same centre, covariance and area.
func _ellipse_iou(comp: Array[Vector2i]) -> float:
	var n := float(comp.size())
	var m := Vector2.ZERO
	for c in comp:
		m += Vector2(c) + Vector2(0.5, 0.5)
	m /= n
	var sxx := 0.0
	var szz := 0.0
	var sxz := 0.0
	for c in comp:
		var v := Vector2(c) + Vector2(0.5, 0.5) - m
		sxx += v.x * v.x
		szz += v.y * v.y
		sxz += v.x * v.y
	sxx /= n
	szz /= n
	sxz /= n
	var det := sxx * szz - sxz * sxz
	if det <= 0.0001:
		return 0.0
	# Points inside: v^T C^-1 v <= k, with k chosen so the ellipse area (pi k sqrt(det)) equals the region area.
	var kk := n / (PI * sqrt(det))
	var cellset := {}
	for c in comp:
		cellset[c] = true
	var lo := Vector2i(comp[0])
	var hi := Vector2i(comp[0])
	for c in comp:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	var pad := maxi(hi.x - lo.x, hi.y - lo.y) / 2 + 2
	var inter := 0
	var uni := 0
	for iz in range(lo.y - pad, hi.y + pad + 1):
		for ix in range(lo.x - pad, hi.x + pad + 1):
			var v := Vector2(ix + 0.5, iz + 0.5) - m
			var q := (szz * v.x * v.x - 2.0 * sxz * v.x * v.y + sxx * v.y * v.y) / det
			var in_e := q <= kk
			var in_r := cellset.has(Vector2i(ix, iz))
			if in_e and in_r:
				inter += 1
			if in_e or in_r:
				uni += 1
	return float(inter) / float(uni) if uni > 0 else 0.0
## Ledge width (radial thickness in voxels) per angular sector around the summit; max / min over the sectors the ledge reaches.
func _ledge_ratio(layer: int) -> float:
	var n := Cfg.CHECK_SECTORS
	var lo: Array[float] = []
	var hi: Array[float] = []
	lo.resize(n)
	hi.resize(n)
	lo.fill(INF)
	hi.fill(-INF)
	for iz in range(zone_rect.position.y, zone_rect.end.y):
		for ix in range(zone_rect.position.x, zone_rect.end.x):
			if layer_of[iz * nx + ix] != layer:
				continue
			var v := Vector2(ix + 0.5, iz + 0.5) - centre
			var s := int(fposmod(rad_to_deg(atan2(v.y, v.x)), 360.0) / 360.0 * float(n)) % n
			var d := v.length()
			lo[s] = minf(lo[s], d)
			hi[s] = maxf(hi[s], d)
	var wmin := INF
	var wmax := 0.0
	for s in n:
		if hi[s] < 0.0:
			continue
		var wv := (hi[s] - lo[s] + 1.0) * float(cell_vox)
		wmin = minf(wmin, wv)
		wmax = maxf(wmax, wv)
	return wmax / wmin if wmin < INF and wmin > 0.0 else 0.0
## Share of the structure columns that land on a structure column when the layout is mirrored left / right (x) or front / back (z) across the
## centre of its bounding box. The larger of the two.
func mirror_overlap() -> float:
	if layout_cols.is_empty():
		return 0.0
	var sz := nz * cell_vox
	var lo := Vector2i(1 << 30, 1 << 30)
	var hi := Vector2i(-1, -1)
	for key: int in layout_cols:
		var p := Vector2i(key / sz, key % sz)
		lo = Vector2i(mini(lo.x, p.x), mini(lo.y, p.y))
		hi = Vector2i(maxi(hi.x, p.x), maxi(hi.y, p.y))
	var hx := 0
	var hz := 0
	for key: int in layout_cols:
		var p := Vector2i(key / sz, key % sz)
		if layout_cols.has((lo.x + hi.x - p.x) * sz + p.y):
			hx += 1
		if layout_cols.has(p.x * sz + (lo.y + hi.y - p.y)):
			hz += 1
	return float(maxi(hx, hz)) / float(layout_cols.size())
# --- noise ----------------------------------------------------------------------------------------------------------------
## Value noise 0..1, feature size `cells`, bilinear over hashed lattice values.
func _vnoise(x: float, z: float, cells: float, salt: int) -> float:
	var fx := x / cells
	var fz := z / cells
	var ix := floori(fx)
	var iz := floori(fz)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	tx = tx * tx * (3.0 - 2.0 * tx)
	tz = tz * tz * (3.0 - 2.0 * tz)
	var s := (seed_used & 0x7fffffff) ^ (salt * 0x9E3779B1 & 0x7fffffff)
	var a := float(_hash(ix, iz, salt, s) % 1024) / 1023.0
	var b := float(_hash(ix + 1, iz, salt, s) % 1024) / 1023.0
	var c := float(_hash(ix, iz + 1, salt, s) % 1024) / 1023.0
	var d := float(_hash(ix + 1, iz + 1, salt, s) % 1024) / 1023.0
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)
## Ridged noise 0..1 (two octaves): sharp crests, spurs.
func _ridged(ix: int, iz: int) -> float:
	var n1 := 1.0 - absf(_vnoise(float(ix), float(iz), Cfg.RIDGE_CELLS, 61) * 2.0 - 1.0)
	var n2 := 1.0 - absf(_vnoise(float(ix), float(iz), Cfg.RIDGE_CELLS * 0.5, 67) * 2.0 - 1.0)
	return clampf(n1 * n1 * 0.7 + n2 * 0.3, 0.0, 1.0)
## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff (same as OverworldStamp._hash).
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
