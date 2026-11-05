extends RefCounted
## Step 7b: placement of trees and props by region with noise clumping. Pure logic (RefCounted), no nodes, no class_name (use preload / load).
## Tunables: data/world/overworld_dressing.gd. Applied by scripts/world/overworld_decor.gd (_dressing), drawn as MultiMeshInstance3D per species and chunk.
## Deterministic: seeded FastNoiseLite, a hash roll per cell and sorted candidate lists; no global random numbers.
##
## Input (Inputs): the grids of the terrain node (land, water, region_kinds, mesa_ids, heights_vox, flat_wall) and four sets of cells (Vector2i -> true):
## path columns (stairs and tunnel mouths included), bridge / ford cells, site footprints, other stamped columns.
## Output (Plan): per species and chunk a PackedFloat32Array of (x, y, z, yaw, scale) quintuples, y = ground height (heights_vox * VOXEL_SIZE).
## One prop per cell at most.
##
## Group of a cell: GROUP_MESA when it has a mesa id, else its region kind. Per group (see PROFILES):
##   1. exclusion mask `block` (reason per cell): water, path +PATH_RING, bridge +BRIDGE_RING, footprint +FOOT_RING, stamp +STAMP_RING, steep
##      (foot of a cliff, retaining wall), outer ring of the grid. Lips (a lower land neighbour) are flagged: only LIP_SPECIES stand there.
##   2. clearings: the lowest clearing noise cells of the group (share `clear`), plus round camps in DEEP_FOREST.
##   3. trees: the free cells with the best clump score (clump noise + bank / lip bonus + a small roll), exactly round(cover * dry cells) of them
##      (fewer when the group has fewer free cells). Species from a rank-uniform smooth noise mixed with a roll, so clumps share a species and
##      borders mix; a tree never takes the species AND scale tier of its west or north neighbour.
##   4. village fields (rows of flowers), standing stones, camp boulder rings, lanterns just outside the footprint ring.
##   5. understory per free cell: boulder, mushroom (next to a tree), bush, flowers (clumped).
const Cfg = preload("res://data/world/overworld_dressing.gd")
const Style = preload("res://data/world/overworld_style.gd")

const REASON_NONE := 0
const REASON_WATER := 1
const REASON_PATH := 2
const REASON_BRIDGE := 3
const REASON_FOOT := 4
const REASON_STAMP := 5
const REASON_STEEP := 6
const REASON_EDGE := 7
const REASON_NAMES: Array[String] = ["free", "water", "path", "bridge", "footprint", "stamp", "steep", "edge"]
const STRIDE := 5
const D4: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]


class Inputs extends RefCounted:
	var rseed := 0
	var nx := 0
	var nz := 0
	var x0 := 0
	var z0 := 0
	var land := PackedByteArray()
	var water := PackedByteArray()          # 1 = river / pond cell (may be empty: no water)
	var region_kinds := PackedByteArray()   # Style.REGION_* per cell, 255 off land
	var mesa_ids := PackedByteArray()       # 0 = no mesa
	var heights_vox := PackedInt32Array()   # top height in voxels per cell
	var flat_wall := PackedByteArray()      # 1 = cell cut by a retaining wall (may be empty)
	var path_cells := {}                    # Vector2i -> true
	var bridge_cells := {}                  # Vector2i -> true
	var foot_cells := {}                    # Vector2i -> true
	var stamp_cells := {}                   # Vector2i -> true

	func valid() -> bool:
		var n := nx * nz
		return n > 0 and land.size() == n and region_kinds.size() == n and mesa_ids.size() == n and heights_vox.size() == n


class Plan extends RefCounted:
	var nx := 0
	var nz := 0
	var x0 := 0
	var z0 := 0
	var block := PackedByteArray()     # REASON_* per cell, 0 = free
	var lip := PackedByteArray()       # 1 = lip cell
	var clear := PackedByteArray()     # 1 = clearing / camp cell
	var group := PackedByteArray()     # group id per cell, 255 = none
	var heights := PackedInt32Array()  # heights_vox of the input (the debug view draws on it)
	var by_cell := {}                  # Vector2i -> species
	var chunks := {}                   # species -> {chunk key -> PackedFloat32Array of STRIDE floats per prop}
	var counts := {}                   # species -> instances
	var stats := {}                    # group id -> {cells, dry, trees, free, cover}
	var camps: Array[Vector2i] = []
	var build_ms := 0.0

	func total() -> int:
		var t := 0
		for sp in counts:
			t += int(counts[sp])
		return t

	## Draw calls the plan costs: one per species and chunk.
	func draw_calls() -> int:
		var t := 0
		for sp in chunks:
			t += (chunks[sp] as Dictionary).size()
		return t

	func trees() -> int:
		return int(counts.get("round", 0)) + int(counts.get("pine", 0)) + int(counts.get("blossom", 0))

	func content_hash() -> int:
		var h := hash([nx, nz, x0, z0])
		for sp in Cfg.SPECIES:
			if not chunks.has(sp):
				continue
			var by_chunk: Dictionary = chunks[sp]
			var keys: Array = by_chunk.keys()
			keys.sort()
			for k in keys:
				h = hash([h, sp, k, by_chunk[k]])
		return h

	func reason_at(cell: Vector2i) -> int:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
			return REASON_EDGE
		return block[iz * nx + ix]

	func explain() -> Array[String]:
		var out: Array[String] = []
		var parts := PackedStringArray()
		for sp in Cfg.SPECIES:
			if counts.has(sp):
				parts.append("%s %d" % [sp, counts[sp]])
		out.append("dressing: %d props (%s), %d draw calls (species x chunks), %.1f ms" % [total(), ", ".join(parts), draw_calls(), build_ms])
		for g in range(0, Cfg.GROUP_NAMES.size()):
			if not stats.has(g):
				continue
			var s: Dictionary = stats[g]
			out.append("  %s: %d cells, %d dry, %d free, %d trees, tree cover %.2f" % [Cfg.GROUP_NAMES[g], s["cells"], s["dry"], s["free"], s["trees"], s["cover"]])
		out.append("  camps %d" % camps.size())
		return out


static func chunk_key(cx: int, cz: int) -> int:
	return cz * 1024 + cx


@warning_ignore("integer_division")
static func chunk_of(key: int) -> Vector2i:
	return Vector2i(key % 1024, key / 1024)


@warning_ignore("integer_division")
static func build(inp: Inputs) -> Plan:
	var t0 := Time.get_ticks_usec()
	var plan := Plan.new()
	if not inp.valid() or not Cfg.ENABLED:
		return plan
	var nx := inp.nx
	var nz := inp.nz
	var n := nx * nz
	plan.nx = nx
	plan.nz = nz
	plan.x0 = inp.x0
	plan.z0 = inp.z0
	var rseed := inp.rseed ^ Cfg.SALT
	var has_water := inp.water.size() == n
	var has_wall := inp.flat_wall.size() == n

	var block := PackedByteArray()
	block.resize(n)
	var lip := PackedByteArray()
	lip.resize(n)
	var clear := PackedByteArray()
	clear.resize(n)
	var group := PackedByteArray()
	group.resize(n)
	group.fill(255)
	var dry := PackedByteArray()   # land and not water
	dry.resize(n)
	var cells_of := {}   # group -> land cells
	var dry_of := {}     # group -> dry cells
	for i in n:
		if inp.land[i] == 0:
			continue
		var kind: int = inp.region_kinds[i]
		if inp.mesa_ids[i] != 0:
			group[i] = Cfg.GROUP_MESA
		elif kind < Cfg.GROUP_MESA:
			group[i] = kind
		var g: int = group[i]
		if g == 255:
			continue
		cells_of[g] = int(cells_of.get(g, 0)) + 1
		if not (has_water and inp.water[i] == 1):
			dry[i] = 1
			dry_of[g] = int(dry_of.get(g, 0)) + 1

	# 1. Exclusions. First reason wins; the order of the calls below is the order of precedence.
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if inp.land[i] == 0:
				continue
			if ix < 1 or iz < 1 or ix >= nx - 1 or iz >= nz - 1:
				block[i] = REASON_EDGE
			elif has_water and inp.water[i] == 1:
				block[i] = REASON_WATER
	_mark_ring(block, inp, inp.path_cells, Cfg.PATH_RING, REASON_PATH)
	_mark_ring(block, inp, inp.bridge_cells, Cfg.BRIDGE_RING, REASON_BRIDGE)
	_mark_ring(block, inp, inp.foot_cells, Cfg.FOOT_RING, REASON_FOOT)
	_mark_ring(block, inp, inp.stamp_cells, Cfg.STAMP_RING, REASON_STAMP)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if inp.land[i] == 0:
				continue
			var h: int = inp.heights_vox[i]
			var up := 0
			var down := 0
			for d in D4:
				var jx := ix + d.x
				var jz := iz + d.y
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz or inp.land[jz * nx + jx] == 0:
					continue
				var dh: int = inp.heights_vox[jz * nx + jx] - h
				up = maxi(up, dh)
				down = maxi(down, -dh)
			if up >= Cfg.STEEP_VOX or (has_wall and inp.flat_wall[i] == 1):
				if block[i] == 0:
					block[i] = REASON_STEEP
			elif down >= Cfg.STEEP_VOX:
				lip[i] = 1

	# Noise fields (per land cell) and their uniform ranks.
	var cn := PackedFloat32Array()
	cn.resize(n)
	var cl := PackedFloat32Array()
	cl.resize(n)
	var sn := PackedFloat32Array()
	sn.resize(n)
	var fn := PackedFloat32Array()
	fn.resize(n)
	var n_clump := _noise(rseed ^ 0x11, Cfg.CLUMP_FREQ, Cfg.CLUMP_OCTAVES)
	var n_clear := _noise(rseed ^ 0x22, Cfg.CLEAR_FREQ, 2)
	var n_spec := _noise(rseed ^ 0x33, Cfg.SPECIES_FREQ, 2)
	var n_field := _noise(rseed ^ 0x44, Cfg.FIELD_FREQ, 2)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if inp.land[i] == 0:
				continue
			var wx := float(inp.x0 + ix)
			var wz := float(inp.z0 + iz)
			cn[i] = n_clump.get_noise_2d(wx, wz)
			cl[i] = n_clear.get_noise_2d(wx, wz)
			sn[i] = n_spec.get_noise_2d(wx, wz)
			fn[i] = n_field.get_noise_2d(wx, wz)
	var clump_rank := _rank(cn, inp.land)
	var clear_rank := _rank(cl, inp.land)
	var spec_rank := _rank(sn, inp.land)
	var field_rank := _rank(fn, inp.land)

	# Banks: cells within BANK_REACH (Chebyshev) of water.
	var bank := PackedByteArray()
	bank.resize(n)
	if has_water:
		for iz in nz:
			for ix in nx:
				if inp.water[iz * nx + ix] != 1:
					continue
				for dz in range(-Cfg.BANK_REACH, Cfg.BANK_REACH + 1):
					for dx in range(-Cfg.BANK_REACH, Cfg.BANK_REACH + 1):
						var jx := ix + dx
						var jz := iz + dz
						if jx >= 0 and jz >= 0 and jx < nx and jz < nz:
							bank[jz * nx + jx] = 1

	var slot := PackedStringArray()   # species per cell, "" = empty
	slot.resize(n)
	var jit_x := PackedFloat32Array()
	jit_x.resize(n)
	var jit_z := PackedFloat32Array()
	jit_z.resize(n)
	var yaw_of := PackedFloat32Array()
	yaw_of.resize(n)
	var scale_of := PackedFloat32Array()
	scale_of.resize(n)
	var tier_of := PackedByteArray()
	tier_of.resize(n)

	# 2. Clearings and camps.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g):
			continue
		var prof: Dictionary = Cfg.PROFILES[g]
		var share: float = prof["clear"]
		if share > 0.0:
			var ranked: Array = []
			for i in n:
				if group[i] == g and dry[i] == 1 and block[i] == 0:
					ranked.append(Vector2(clear_rank[i], i))
			ranked.sort_custom(_asc)
			var k := mini(floori(share * float(dry_of.get(g, 0))), ranked.size())
			for q in k:
				clear[int((ranked[q] as Vector2).y)] = 1
		if g == Style.REGION_DEEP_FOREST:
			_camps(plan, inp, group, block, clear, lip, g, int(dry_of.get(g, 0)), rseed)

	# 3. Trees.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g):
			continue
		var prof: Dictionary = Cfg.PROFILES[g]
		var cover: float = prof["cover"]
		if cover <= 0.0:
			continue
		var lip_trees: bool = prof["lip_trees"]
		var scored: Array = []
		for i in n:
			if group[i] != g or dry[i] == 0 or block[i] != 0 or clear[i] == 1:
				continue
			if lip[i] == 1 and not lip_trees:
				continue
			var score: float = clump_rank[i] + Cfg.SCORE_JITTER * _roll(rseed, i, 0x51)
			if bank[i] == 1:
				score += float(prof["bank"])
			if lip[i] == 1:
				score += float(prof["lip"])
			scored.append(Vector2(score, i))
		scored.sort_custom(_desc)
		var want := mini(roundi(cover * float(dry_of.get(g, 0))), scored.size())
		var is_tree := PackedByteArray()
		is_tree.resize(n)
		for q in want:
			is_tree[int((scored[q] as Vector2).y)] = 1
		var mix: Dictionary = prof["mix"]
		for i in n:
			if is_tree[i] == 0:
				continue
			var s := clampf(spec_rank[i] * (1.0 - Cfg.SPECIES_ROLL_W) + _roll(rseed, i, 0x52) * Cfg.SPECIES_ROLL_W, 0.0, 0.9999)
			var sp := _pick_species(mix, s)
			var tier := int(_roll(rseed, i, 0x53) * float(Cfg.SCALE_TIERS.size())) % Cfg.SCALE_TIERS.size()
			var ix := i % nx
			var iz := (i - ix) / nx
			var tries := 0
			while tries < Cfg.SCALE_TIERS.size() and (_same(slot, tier_of, ix - 1, iz, nx, sp, tier) or _same(slot, tier_of, ix, iz - 1, nx, sp, tier)):
				tier = (tier + 1) % Cfg.SCALE_TIERS.size()
				tries += 1
			_put(slot, jit_x, jit_z, yaw_of, scale_of, i, sp, rseed, Cfg.SCALE_TIERS[tier] * (0.96 + 0.08 * _roll(rseed, i, 0x54)))
			tier_of[i] = tier

	# 4a. Village fields: rows of flowers.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g) or not bool((Cfg.PROFILES[g] as Dictionary)["fields"]):
			continue
		var ranked: Array = []
		for i in n:
			if group[i] == g and dry[i] == 1 and block[i] == 0 and clear[i] == 0 and lip[i] == 0 and slot[i] == "":
				ranked.append(Vector2(-field_rank[i], i))
		ranked.sort_custom(_asc)
		var k := mini(roundi(Cfg.FIELD_SHARE * float(dry_of.get(g, 0))), ranked.size())
		var field := PackedByteArray()
		field.resize(n)
		for q in k:
			field[int((ranked[q] as Vector2).y)] = 1
		var kept := field.duplicate()
		for i in n:
			if field[i] == 0:
				continue
			var ix := i % nx
			var iz := (i - ix) / nx
			var mates := 0
			for d in D4:
				var jx := ix + d.x
				var jz := iz + d.y
				if jx >= 0 and jz >= 0 and jx < nx and jz < nz and field[jz * nx + jx] == 1:
					mates += 1
			if mates < Cfg.FIELD_MIN_NEIGHBOURS:
				kept[i] = 0
		for i in n:
			if kept[i] == 0:
				continue
			var ix := i % nx
			if posmod(inp.x0 + ix, 2) == 0:
				_put(slot, jit_x, jit_z, yaw_of, scale_of, i, "flowers", rseed, 1.0)

	# 4b. Standing stones.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g):
			continue
		var per100: float = (Cfg.PROFILES[g] as Dictionary)["stones"]
		if per100 <= 0.0:
			continue
		var want := roundi(per100 * float(dry_of.get(g, 0)) / 100.0)
		if want < 1 and int(dry_of.get(g, 0)) >= 40:
			want = 1
		var order: Array = []
		for i in n:
			if group[i] == g and dry[i] == 1 and block[i] == 0 and clear[i] == 0 and lip[i] == 0 and slot[i] == "":
				order.append(Vector2(_roll(rseed, i, 0x61), i))
		order.sort_custom(_asc)
		var taken: Array[Vector2] = []
		for q in order.size():
			if taken.size() >= want:
				break
			var i := int((order[q] as Vector2).y)
			var p := Vector2(i % nx, i / nx)
			var far := true
			for t in taken:
				if t.distance_to(p) < float(Cfg.STONES_SPACING):
					far = false
					break
			if far:
				taken.append(p)
				_put(slot, jit_x, jit_z, yaw_of, scale_of, i, "stones", rseed, 1.0)

	# 4c. Camp boulder rings.
	for c in plan.camps:
		for d in D4:
			var jx := c.x - inp.x0 + d.x * 2
			var jz := c.y - inp.z0 + d.y * 2
			if jx < 1 or jz < 1 or jx >= nx - 1 or jz >= nz - 1:
				continue
			var j := jz * nx + jx
			if inp.land[j] == 1 and dry[j] == 1 and block[j] == 0 and lip[j] == 0 and slot[j] == "":
				_put(slot, jit_x, jit_z, yaw_of, scale_of, j, "boulder", rseed, 1.0)

	# 4d. Lanterns just outside the footprint ring.
	var near_foot := PackedByteArray()
	near_foot.resize(n)
	_mark_ring(near_foot, inp, inp.foot_cells, Cfg.FOOT_RING + 1, 1)
	var lanterns: Array[Vector2] = []
	for i in n:
		if near_foot[i] == 0 or block[i] != 0 or clear[i] == 1 or lip[i] == 1 or slot[i] != "" or dry[i] == 0:
			continue
		var g: int = group[i]
		if g != Style.REGION_VILLAGE_BASIN and g != Style.REGION_LAVENDER_GROVE:
			continue
		if _roll(rseed, i, 0x71) >= Cfg.LANTERN_CHANCE:
			continue
		var p := Vector2(i % nx, i / nx)
		var far := true
		for t in lanterns:
			if t.distance_to(p) < float(Cfg.LANTERN_SPACING):
				far = false
				break
		if far:
			lanterns.append(p)
			_put(slot, jit_x, jit_z, yaw_of, scale_of, i, "lantern", rseed, 1.0)

	# 5. Understory on the free cells left.
	for i in n:
		if slot[i] != "" or dry[i] == 0 or block[i] != 0:
			continue
		var g: int = group[i]
		if not Cfg.PROFILES.has(g):
			continue
		var prof: Dictionary = Cfg.PROFILES[g]
		var ix := i % nx
		var iz := (i - ix) / nx
		var u := _roll(rseed, i, 0x81)
		var p_boulder: float = prof["boulder"]
		var p_mush: float = prof["mushroom"] if _next_to_tree(slot, ix, iz, nx, nz) else 0.0
		var p_bush: float = float(prof["bush"]) * (0.4 + 1.2 * clump_rank[i])
		var p_flow: float = float(prof["flowers"]) * 4.0 * smoothstep(0.5, 0.95, clump_rank[i])
		if lip[i] == 1:
			p_boulder = 0.0
			p_mush = 0.0
			p_flow = float(prof["lip_flowers"])
		elif clear[i] == 1:
			p_boulder *= 0.5
			p_mush = 0.0
			p_bush = 0.0
			p_flow = maxf(p_flow * 2.0, 0.04)
		var t := p_boulder
		var sp := ""
		if u < t:
			sp = "boulder"
		else:
			t += p_mush
			if u < t:
				sp = "mushroom"
			else:
				t += p_bush
				if u < t:
					sp = "bush"
				else:
					t += p_flow
					if u < t:
						sp = "flowers"
		if sp != "":
			_put(slot, jit_x, jit_z, yaw_of, scale_of, i, sp, rseed, 0.9 + 0.2 * _roll(rseed, i, 0x82))

	# Assemble: cell index order, so the arrays are the same every time.
	var stat_trees := {}
	for i in n:
		var sp := slot[i]
		if sp == "":
			continue
		var ix := i % nx
		var iz := (i - ix) / nx
		var cx := ix / Cfg.CHUNK_CELLS
		var cz := iz / Cfg.CHUNK_CELLS
		if not plan.chunks.has(sp):
			plan.chunks[sp] = {}
		var by_chunk: Dictionary = plan.chunks[sp]
		var key := chunk_key(cx, cz)
		if not by_chunk.has(key):
			by_chunk[key] = PackedFloat32Array()
		var arr: PackedFloat32Array = by_chunk[key]
		arr.push_back(float(inp.x0 + ix) + jit_x[i])
		arr.push_back(float(inp.heights_vox[i]) * OverworldVoxel.VOXEL_SIZE)
		arr.push_back(float(inp.z0 + iz) + jit_z[i])
		arr.push_back(yaw_of[i])
		arr.push_back(scale_of[i])
		by_chunk[key] = arr
		plan.counts[sp] = int(plan.counts.get(sp, 0)) + 1
		plan.by_cell[Vector2i(inp.x0 + ix, inp.z0 + iz)] = sp
		if Cfg.TREE_SPECIES.has(sp):
			stat_trees[int(group[i])] = int(stat_trees.get(int(group[i]), 0)) + 1
	for g in cells_of:
		var free := 0
		for i in n:
			if group[i] == g and dry[i] == 1 and block[i] == 0:
				free += 1
		var d: int = dry_of.get(g, 0)
		var tr: int = stat_trees.get(g, 0)
		plan.stats[g] = {"cells": cells_of[g], "dry": d, "free": free, "trees": tr, "cover": (float(tr) / float(d)) if d > 0 else 0.0}
	plan.block = block
	plan.lip = lip
	plan.clear = clear
	plan.group = group
	plan.heights = inp.heights_vox
	plan.build_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	return plan


## --- helpers -------------------------------------------------------------------------------------------------------------------

static func _noise(rseed: int, freq: float, octaves: int) -> FastNoiseLite:
	var fnl := FastNoiseLite.new()
	fnl.seed = rseed
	fnl.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fnl.frequency = freq
	fnl.fractal_type = FastNoiseLite.FRACTAL_FBM
	fnl.fractal_octaves = octaves
	return fnl


## Hash roll 0 .. 1 of (rseed, cell index, salt). No global random numbers.
static func _roll(rseed: int, i: int, salt: int) -> float:
	var h: int = (rseed * 0x9E3779B1) ^ (i * 0x85EBCA6B) ^ (salt * 0xC2B2AE35)
	h = (h ^ (h >> 15)) * 0x2C1B3C6D
	h = (h ^ (h >> 12)) * 0x297A2D39
	h = h ^ (h >> 15)
	return float(h & 0xFFFFFF) / 16777216.0


static func _asc(a: Vector2, b: Vector2) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)


static func _desc(a: Vector2, b: Vector2) -> bool:
	return a.x > b.x or (a.x == b.x and a.y < b.y)


## Uniform rank 0 .. 1 of every masked value (ties broken by index).
static func _rank(v: PackedFloat32Array, mask: PackedByteArray) -> PackedFloat32Array:
	var order: Array = []
	for i in v.size():
		if mask[i] == 1:
			order.append(Vector2(v[i], i))
	order.sort_custom(_asc)
	var out := PackedFloat32Array()
	out.resize(v.size())
	var m := order.size()
	for k in m:
		out[int((order[k] as Vector2).y)] = (float(k) + 0.5) / float(m)
	return out


## Marks every cell within `r` (Chebyshev) of a key of `cells` with `code`, when it is still 0.
static func _mark_ring(arr: PackedByteArray, inp: Inputs, cells: Dictionary, r: int, code: int) -> void:
	for key in cells:
		var c: Vector2i = key
		for dz in range(-r, r + 1):
			var iz := c.y - inp.z0 + dz
			if iz < 0 or iz >= inp.nz:
				continue
			for dx in range(-r, r + 1):
				var ix := c.x - inp.x0 + dx
				if ix < 0 or ix >= inp.nx:
					continue
				var i := iz * inp.nx + ix
				if arr[i] == 0:
					arr[i] = code


static func _pick_species(mix: Dictionary, s: float) -> String:
	var total := 0.0
	for sp in Cfg.TREE_SPECIES:
		total += float(mix.get(sp, 0.0))
	if total <= 0.0:
		return "round"
	var acc := 0.0
	for sp in Cfg.TREE_SPECIES:
		acc += float(mix.get(sp, 0.0)) / total
		if s < acc:
			return sp
	return Cfg.TREE_SPECIES[Cfg.TREE_SPECIES.size() - 1]


## true when cell (ix, iz) holds a tree of species `sp` and scale tier `tier`.
static func _same(slot: PackedStringArray, tier_of: PackedByteArray, ix: int, iz: int, nx: int, sp: String, tier: int) -> bool:
	if ix < 0 or iz < 0:
		return false
	var j := iz * nx + ix
	return slot[j] == sp and tier_of[j] == tier


static func _next_to_tree(slot: PackedStringArray, ix: int, iz: int, nx: int, nz: int) -> bool:
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var jx := ix + dx
			var jz := iz + dz
			if (dx != 0 or dz != 0) and jx >= 0 and jz >= 0 and jx < nx and jz < nz and Cfg.TREE_SPECIES.has(slot[jz * nx + jx]):
				return true
	return false


static func _put(slot: PackedStringArray, jit_x: PackedFloat32Array, jit_z: PackedFloat32Array, yaw_of: PackedFloat32Array,
		scale_of: PackedFloat32Array, i: int, sp: String, rseed: int, scale: float) -> void:
	slot[i] = sp
	jit_x[i] = (_roll(rseed, i, 0x91) - 0.5) * 2.0 * Cfg.JITTER
	jit_z[i] = (_roll(rseed, i, 0x92) - 0.5) * 2.0 * Cfg.JITTER
	yaw_of[i] = float(int(_roll(rseed, i, 0x93) * 4.0) % 4) * PI * 0.5
	scale_of[i] = scale


@warning_ignore("integer_division")
## Round clearings with a ring of boulders (placed later): flat ground, one group, no exclusion inside, CAMP_SPACING apart.
static func _camps(plan: Plan, inp: Inputs, group: PackedByteArray, block: PackedByteArray, clear: PackedByteArray, lip: PackedByteArray,
		g: int, dry_cells: int, rseed: int) -> void:
	if dry_cells < Cfg.CAMP_MIN_CELLS:
		return
	var want := maxi(1, dry_cells / Cfg.CAMP_PER_CELLS)
	var nx := inp.nx
	var nz := inp.nz
	var order: Array = []
	for i in nx * nz:
		if group[i] == g and block[i] == 0 and lip[i] == 0:
			order.append(Vector2(_roll(rseed, i, 0xA1), i))
	order.sort_custom(_asc)
	var tries := 0
	for q in order.size():
		if plan.camps.size() >= want or tries >= Cfg.CAMP_TRIES:
			break
		tries += 1
		var i := int((order[q] as Vector2).y)
		var ix := i % nx
		var iz := (i - ix) / nx
		var c := Vector2i(inp.x0 + ix, inp.z0 + iz)
		var far := true
		for o in plan.camps:
			if Vector2(o).distance_to(Vector2(c)) < float(Cfg.CAMP_SPACING):
				far = false
				break
		if not far:
			continue
		var h: int = inp.heights_vox[i]
		var r := Cfg.CAMP_RADIUS
		var disk: Array[int] = []
		var ok := true
		for dz in range(-r - 2, r + 3):
			for dx in range(-r - 2, r + 3):
				var jx := ix + dx
				var jz := iz + dz
				var d2 := dx * dx + dz * dz
				if d2 > (r + 2) * (r + 2):
					continue
				if jx < 1 or jz < 1 or jx >= nx - 1 or jz >= nz - 1:
					ok = false
					break
				var j := jz * nx + jx
				if group[j] != g or block[j] != 0 or lip[j] == 1 or absi(inp.heights_vox[j] - h) > 2:
					ok = false
					break
				if d2 <= r * r:
					disk.append(j)
			if not ok:
				break
		if not ok:
			continue
		for j in disk:
			clear[j] = 1
		plan.camps.append(c)
