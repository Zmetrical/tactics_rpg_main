extends RefCounted
## Step 7a: voxel variants of the overworld's trees and props. Pure logic, no nodes except in build_multimeshes.
## Species (data/world/overworld_props.gd SPECIES): round_tree, pine, blossom_tree, bush, flower_patch, boulder_cluster, fence, lantern, mushroom.
## Each species has 5..8 variants, all drawn from a seeded rule: trunk height, crown size / shape / lobes, colour tier. A variant that equals an
## earlier one is re-rolled, so the voxel hashes of one species are always different.
##
## Model = Dictionary Vector3i -> Color (colour before face shading). Voxel (0, 0, 0) is centred on x = z = 0 and sits on y = 0.
## Mesh = hidden faces culled, vertex colour x OverworldVoxel.FACE_SHADE, unshaded material (same look as the voxel terrain).
##
## Public API:
##   species_names() -> Array[String]              variant_count(species) -> int
##   voxels(species, index, seed) -> Dictionary    mesh(species, index, seed) -> ArrayMesh    material() -> StandardMaterial3D
##   voxel_hash(vox) -> int                          extent(vox) -> Array (min Vector3i, max Vector3i)
##   Picker.new(seed, species_salt, count).pick(cell) -> int    variant per cell, never equal to an already picked 8-neighbour while a free variant exists
##   build_multimeshes(places, seed) -> Node3D      places: species -> Array of {"pos": Vector3, "yaw": float, "variant": int}
##   stats(root) -> Dictionary                       {"multimeshes", "instances"}
const Cfg = preload("res://data/world/overworld_props.gd")
const Voxel = preload("res://data/world/overworld_voxel.gd")

## Same face order and corner winding as VoxelChunkMesher: +Y, -Y, +X, -X, +Z, -Z, corners clockwise seen from outside.
const FACE_NORMALS: Array[Vector3i] = [
	Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1),
]
const FACE_CORNERS: Array = [
	[Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, 0)],
	[Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(0, 0, 1)],
	[Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0)],
]

static var _sets := {}      # "species:seed" -> Array of Dictionary (voxels per variant)
static var _meshes := {}    # "species:seed:index" -> ArrayMesh
static var _material: StandardMaterial3D


static func species_names() -> Array[String]:
	return Cfg.SPECIES


static func variant_count(species: String) -> int:
	return int(Cfg.VARIANTS.get(species, 0))


## The voxel model of variant `index` (0 .. variant_count - 1). Cached per (species, seed); do not edit the result.
static func voxels(species: String, index: int, seed: int) -> Dictionary:
	var sets := _voxel_sets(species, seed)
	if index < 0 or index >= sets.size():
		push_error("OverworldPropVariants.voxels: no variant %d of '%s'" % [index, species])
		return {}
	return sets[index]


static func mesh(species: String, index: int, seed: int) -> ArrayMesh:
	var key := "%s:%d:%d" % [species, seed, index]
	if _meshes.has(key):
		return _meshes[key]
	var m := build_mesh(voxels(species, index, seed))
	_meshes[key] = m
	return m


## Unshaded, vertex colour as albedo. One shared instance.
static func material() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.vertex_color_use_as_albedo = true
	return _material


static func clear_cache() -> void:
	_sets.clear()
	_meshes.clear()


static func _voxel_sets(species: String, seed: int) -> Array:
	var key := "%s:%d" % [species, seed]
	if _sets.has(key):
		return _sets[key]
	var out: Array = []
	var seen := {}
	for i in variant_count(species):
		var vox := {}
		for attempt in Cfg.REROLL_TRIES:
			vox = _generate(species, i, seed, attempt)
			if not seen.has(voxel_hash(vox)):
				break
		seen[voxel_hash(vox)] = true
		out.append(vox)
	_sets[key] = out
	return out


static func _generate(species: String, index: int, seed: int, attempt: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ Cfg.SALT ^ species.hash() ^ (index * 0x9E3779B1) ^ (attempt * 0x85EBCA6B)
	var vox := {}
	match species:
		"round_tree":
			_round_tree(vox, rng, index)
		"pine":
			_pine(vox, rng, index)
		"blossom_tree":
			_blossom_tree(vox, rng, index)
		"bush":
			_bush(vox, rng, index)
		"flower_patch":
			_flower_patch(vox, rng, index)
		"boulder_cluster":
			_boulder_cluster(vox, rng, index)
		"fence":
			_fence(vox, rng, index)
		"lantern":
			_lantern(vox, rng, index)
		"mushroom":
			_mushroom(vox, rng, index)
		_:
			push_error("OverworldPropVariants: unknown species '%s'" % species)
	_prune_floating(vox)
	return vox


## Erases every voxel that is not 6-connected to a voxel on the ground layer (y = 0), e.g. a crown lobe that ended up detached.
static func _prune_floating(vox: Dictionary) -> void:
	var reached := {}
	var todo: Array[Vector3i] = []
	for k: Vector3i in vox:
		if k.y == 0:
			reached[k] = true
			todo.append(k)
	while not todo.is_empty():
		var k: Vector3i = todo.pop_back()
		for n: Vector3i in FACE_NORMALS:
			var nb := k + n
			if vox.has(nb) and not reached.has(nb):
				reached[nb] = true
				todo.append(nb)
	for k: Vector3i in vox.keys():
		if not reached.has(k):
			vox.erase(k)


# --- species ---------------------------------------------------------------------------------------------------------------------
## Trunk 2..4 voxels, crown = one ellipsoid. Form by index: 0 ball, 1 ball + side lobe, 2 wide and flat, 3 tall oval.
static func _round_tree(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var tier := 1 + (index + rng.randi_range(0, 1)) % 3
	var form := index % 4
	var rx: float = [2.0, 2.5, 3.0][rng.randi_range(0, 2)]
	var ry: float = [1.5, 2.0, 2.5][rng.randi_range(0, 2)]
	match form:
		2:
			rx += 0.5
			ry = maxf(ry - 0.5, 1.5)
		3:
			rx = maxf(rx - 0.5, 1.5)
			ry += 0.5
	var th := maxi(2 + rng.randi_range(0, 2), ceili(ry * 0.4) + 1)
	var trunk: Color = Cfg.TRUNK_TONES[rng.randi_range(0, Cfg.TRUNK_TONES.size() - 1)]
	var cy := th + ry * 0.6
	for y in th + 1:
		vox[Vector3i(0, y, 0)] = trunk
	_ellipsoid(vox, Vector3(0, cy, 0), Vector3(rx, ry, rx), ramp, tier, rng, 0.12)
	if form == 1:
		var side := 1.0 if rng.randi_range(0, 1) == 0 else -1.0
		var axis := rng.randi_range(0, 1)
		var off := Vector3(side * (rx - 0.5) if axis == 0 else 0.0, 1.0, side * (rx - 0.5) if axis == 1 else 0.0)
		_ellipsoid(vox, Vector3(0, cy, 0) + off, Vector3(rx - 0.5, ry - 0.5, rx - 0.5), ramp, tier, rng, 0.12)


## Trunk 1..2, 3..5 stacked discs shrinking to a 1-voxel tip. Tiers by index % 3, the rest seeded. Upper two tiers one step lighter.
static func _pine(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var tiers := 3 + index % 3
	var r0: float = [2.0, 2.5, 3.0][rng.randi_range(0, 2)]
	var gap := 1 + rng.randi_range(0, 1)
	var th := 1 + rng.randi_range(0, 1)
	var base := 3 + rng.randi_range(0, 1)
	var trunk: Color = Cfg.TRUNK_TONES[rng.randi_range(0, Cfg.TRUNK_TONES.size() - 1)]
	var top_y := th
	for t in tiers:
		var r := r0 - float(t) * (r0 - 0.5) / float(tiers - 1)
		var y := th + t * gap
		var col: Color = ramp[clampi(base - (1 if t >= tiers - 2 else 0), 0, ramp.size() - 1)]
		_disc(vox, y, r, col)
		top_y = y
		if gap == 2 and r > 1.0:
			_disc(vox, y + 1, r - 0.8, col)
			top_y = y + 1
	for y in th:
		vox[Vector3i(0, y, 0)] = trunk
	vox[Vector3i(0, top_y + 1, 0)] = ramp[clampi(base - 2, 0, ramp.size() - 1)]


## Trunk 2..4, crown = a cluster of 3..5 chunky balls (count by index % 3), each ball one tier off the base tier, lavender or pink.
static func _blossom_tree(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.BLOSSOM_RAMPS[(index + rng.randi_range(0, 1)) % Cfg.BLOSSOM_RAMPS.size()]
	var tier := rng.randi_range(0, ramp.size() - 1)
	var th := 2 + rng.randi_range(0, 2)
	var trunk: Color = Cfg.TRUNK_TONES[rng.randi_range(0, Cfg.TRUNK_TONES.size() - 1)]
	var cy := float(th + 2)
	for y in th + 2:
		vox[Vector3i(0, y, 0)] = trunk
	var r0: float = [2.0, 2.5][rng.randi_range(0, 1)]
	_ellipsoid(vox, Vector3(0, cy, 0), Vector3(r0, r0, r0), ramp, tier, rng, 0.0)
	for k in 2 + index % 3:
		var c := Vector3(rng.randi_range(-2, 2), cy + rng.randi_range(-1, 2), rng.randi_range(-2, 2))
		var r: float = [1.5, 2.0][rng.randi_range(0, 1)]
		_ellipsoid(vox, c, Vector3(r, r, r), ramp, clampi(tier + rng.randi_range(-1, 1), 0, ramp.size() - 1), rng, 0.0)


## 1..3 low balls of deep green. From variant 3 on a few berries sit on top.
static func _bush(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var tier := 2 + rng.randi_range(0, 1)
	var n := 1 + index % 3
	for k in n:
		var r: float = [1.0, 1.5, 1.8][rng.randi_range(0, 2)]
		var c := Vector3(0, r * 0.55, 0)
		if k > 0:
			c.x = float(rng.randi_range(-2, 2))
			c.z = float(rng.randi_range(-2, 2))
		_ellipsoid(vox, c, Vector3(r, r * 0.8, r), ramp, tier, rng, 0.1)
	if index >= 3:
		var berry: Color = Cfg.BERRY_COLORS[rng.randi_range(0, Cfg.BERRY_COLORS.size() - 1)]
		for k in 2 + rng.randi_range(0, 1):
			var x := rng.randi_range(-2, 2)
			var z := rng.randi_range(-2, 2)
			var top := _column_top(vox, x, z)
			if top >= 0:
				vox[Vector3i(x, top + 1, z)] = berry


## A ragged dark-green patch one voxel high with 4..8 stems (blossom on top). Two blossom colours per variant, patch radius by index.
static func _flower_patch(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var r: float = 1.5 + 0.25 * float(index % 4)
	var cols: Array[Color] = []
	var first := rng.randi_range(0, Cfg.FLOWER_COLORS.size() - 1)
	cols.append(Cfg.FLOWER_COLORS[first])
	cols.append(Cfg.FLOWER_COLORS[(first + 1 + rng.randi_range(0, Cfg.FLOWER_COLORS.size() - 2)) % Cfg.FLOWER_COLORS.size()])
	var cells: Array[Vector2i] = []
	var ri := ceili(r)
	for z in range(-ri, ri + 1):
		for x in range(-ri, ri + 1):
			if Vector2(x, z).length() <= r and (Vector2(x, z).length() < r - 0.6 or rng.randf() < 0.6):
				vox[Vector3i(x, 0, z)] = ramp[3]
				cells.append(Vector2i(x, z))
	var stems := 4 + rng.randi_range(0, 4)
	for k in stems:
		var c := cells[rng.randi_range(0, cells.size() - 1)]
		vox[Vector3i(c.x, 1, c.y)] = ramp[2]
		vox[Vector3i(c.x, 2, c.y)] = cols[k % 2]


## 2..4 squashed stone blobs (count by index % 3), the biggest in the middle. Tops one tier lighter.
static func _boulder_cluster(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.STONE_RAMP
	var n := 2 + index % 3
	var main_r: float = [1.5, 1.8, 2.2][rng.randi_range(0, 2)]
	_ellipsoid(vox, Vector3(0, main_r * 0.45, 0), Vector3(main_r, main_r * 0.7, main_r), ramp, 1 + rng.randi_range(0, 1), rng, 0.08)
	for k in n - 1:
		var r: float = [1.0, 1.3, 1.6][rng.randi_range(0, 2)]
		var ang := rng.randf() * TAU
		var dist := main_r + r * 0.4 + rng.randf_range(0.0, 0.8)
		var c := Vector3(roundf(cos(ang) * dist), r * 0.4, roundf(sin(ang) * dist))
		_ellipsoid(vox, c, Vector3(r, r * 0.7, r), ramp, 1 + rng.randi_range(0, 1), rng, 0.08)


## Fence segment along x. Five forms: length 5 / 7 / 9 / 7 / 9 voxels, posts at both ends and the middle, 1 or 2 rails, the last form has a gap.
@warning_ignore("integer_division")
static func _fence(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var forms: Array = [[5, 3, 1, false], [7, 3, 2, false], [9, 4, 2, false], [7, 4, 1, false], [9, 3, 2, true]]
	var f: Array = forms[index % forms.size()]
	var length: int = f[0]
	var post_h: int = f[1]
	var rails: int = f[2]
	var broken: bool = f[3]
	var tone := rng.randi_range(0, Cfg.WOOD_TONES.size() - 1)
	var post_col := Cfg.WOOD_DARK
	var rail_col: Color = Cfg.WOOD_TONES[tone]
	var half := (length - 1) / 2
	for x in range(-half, half + 1):
		var is_post := x == -half or x == 0 or x == half
		if is_post:
			for y in post_h:
				vox[Vector3i(x, y, 0)] = post_col
		else:
			vox[Vector3i(x, 1, 0)] = rail_col
			if rails == 2:
				vox[Vector3i(x, 2, 0)] = rail_col
	if broken:
		var gap := rng.randi_range(1, 2)
		for x in range(gap, gap + 2):
			vox.erase(Vector3i(x, 1, 0))
			vox.erase(Vector3i(x, 2, 0))


## Wooden post with a glowing voxel. Forms by index: 0..2 lamp on top (post 4 / 5 / 6, cap 3x3 / 1 / none), 3 hanging lamp on an arm, 4 same on a stone base.
static func _lantern(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var glow: Color = Cfg.LANTERN_GLOW[rng.randi_range(0, Cfg.LANTERN_GLOW.size() - 1)]
	var wood: Color = Cfg.WOOD_TONES[rng.randi_range(0, Cfg.WOOD_TONES.size() - 1)]
	var dark := Cfg.WOOD_DARK
	var form := index % 5
	var ph := 4 + form % 3
	if form >= 3:
		ph = 5 + (form - 3)
	for y in ph:
		vox[Vector3i(0, y, 0)] = wood
	if form < 3:
		vox[Vector3i(0, ph, 0)] = glow
		if form == 0:
			for z in range(-1, 2):
				for x in range(-1, 2):
					vox[Vector3i(x, ph + 1, z)] = dark
		elif form == 1:
			vox[Vector3i(0, ph + 1, 0)] = dark
	else:
		vox[Vector3i(0, ph, 0)] = dark
		vox[Vector3i(1, ph - 1, 0)] = wood
		vox[Vector3i(2, ph - 1, 0)] = wood
		vox[Vector3i(2, ph - 2, 0)] = glow
		if form == 4:
			for z in range(-1, 2):
				for x in range(-1, 2):
					vox[Vector3i(x, 0, z)] = Cfg.STONE_RAMP[1]
			vox[Vector3i(0, 0, 0)] = wood


## 1..3 mushrooms (count by index % 3): cream stem 1..3 high, round cap of radius 1..2 in a pink / peach / lavender tier, one spot on caps of radius >= 1.5.
static func _mushroom(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var count := 1 + index % 3
	var cap_col: Color = Cfg.MUSHROOM_CAPS[(index + rng.randi_range(0, 1)) % Cfg.MUSHROOM_CAPS.size()]
	var spots: Array[Vector2i] = [Vector2i(0, 0), Vector2i(3, 1), Vector2i(-2, -3)]
	for k in count:
		var o: Vector2i = spots[k]
		var sh := 1 + rng.randi_range(0, 2)
		var r: float = [1.0, 1.5, 2.0][rng.randi_range(0, 2)]
		for y in sh:
			vox[Vector3i(o.x, y, o.y)] = Cfg.MUSHROOM_STEM
		_disc(vox, sh, r, cap_col, o)
		if r >= 1.5:
			_disc(vox, sh + 1, r - 1.0, cap_col, o)
			vox[Vector3i(o.x + 1, sh + 1, o.y)] = Cfg.MUSHROOM_SPOT if r >= 2.0 else cap_col


# --- shape helpers ---------------------------------------------------------------------------------------------------------------
## Filled ellipsoid, centre `c` in voxel units (y = height of the centre above the ground, voxel (x, y, z) has its centre at (x, y + 0.5, z)).
## Voxels whose upper neighbour is outside use ramp[tier - 1] (a lighter top). `drop` = chance to leave out a voxel of the outer shell.
static func _ellipsoid(vox: Dictionary, c: Vector3, r: Vector3, ramp: Array, tier: int, rng: RandomNumberGenerator, drop: float) -> void:
	for y in range(floori(c.y - r.y) - 1, ceili(c.y + r.y) + 1):
		if y < 0:
			continue
		for z in range(floori(c.z - r.z) - 1, ceili(c.z + r.z) + 2):
			for x in range(floori(c.x - r.x) - 1, ceili(c.x + r.x) + 2):
				var d := Vector3((x - c.x) / r.x, (y + 0.5 - c.y) / r.y, (z - c.z) / r.z)
				var d2 := d.length_squared()
				if d2 > 1.0:
					continue
				if drop > 0.0 and d2 > 0.55 and rng.randf() < drop:
					continue
				var up := Vector3(d.x, (y + 1.5 - c.y) / r.y, d.z)
				var t := tier - (1 if up.length_squared() > 1.0 else 0)
				vox[Vector3i(x, y, z)] = ramp[clampi(t, 0, ramp.size() - 1)]


## One layer at height y: every voxel within radius r of `centre` (xz).
static func _disc(vox: Dictionary, y: int, r: float, col: Color, centre: Vector2i = Vector2i.ZERO) -> void:
	var ri := ceili(r)
	for z in range(-ri, ri + 1):
		for x in range(-ri, ri + 1):
			if Vector2(x, z).length() <= r:
				vox[Vector3i(centre.x + x, y, centre.y + z)] = col


## Highest voxel y of column (x, z), -1 when the column is empty.
static func _column_top(vox: Dictionary, x: int, z: int) -> int:
	var top := -1
	for k: Vector3i in vox:
		if k.x == x and k.z == z and k.y > top:
			top = k.y
	return top


# --- hash, extent, mesh ----------------------------------------------------------------------------------------------------------
static func _key_less(a: Vector3i, b: Vector3i) -> bool:
	if a.y != b.y:
		return a.y < b.y
	if a.z != b.z:
		return a.z < b.z
	return a.x < b.x


static func _sorted_keys(vox: Dictionary) -> Array:
	var keys := vox.keys()
	keys.sort_custom(_key_less)
	return keys


## FNV-1a over the voxels sorted by (y, z, x): position and colour.
static func voxel_hash(vox: Dictionary) -> int:
	var h := 2166136261
	for k: Vector3i in _sorted_keys(vox):
		var col: Color = vox[k]
		for v: int in [k.x, k.y, k.z, col.to_rgba32()]:
			h = ((h ^ (v & 0xFFFFFFFF)) * 16777619) & 0xFFFFFFFF
	return h


## [min, max] voxel (both Vector3i, max inclusive). Empty model: [Vector3i.ZERO, Vector3i(-1, -1, -1)].
static func extent(vox: Dictionary) -> Array:
	if vox.is_empty():
		return [Vector3i.ZERO, Vector3i(-1, -1, -1)]
	var lo := Vector3i(1 << 30, 1 << 30, 1 << 30)
	var hi := Vector3i(-(1 << 30), -(1 << 30), -(1 << 30))
	for k: Vector3i in vox:
		lo = Vector3i(mini(lo.x, k.x), mini(lo.y, k.y), mini(lo.z, k.z))
		hi = Vector3i(maxi(hi.x, k.x), maxi(hi.y, k.y), maxi(hi.z, k.z))
	return [lo, hi]


## Hidden faces culled; vertex colour = voxel colour x FACE_SHADE; voxel (0, 0, 0) centred on the origin in x / z, bottom on y = 0.
## No surface for an empty model.
static func build_mesh(vox: Dictionary) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var s: float = Voxel.VOXEL_SIZE
	var shift := Vector3(0.5, 0.0, 0.5)
	for k: Vector3i in _sorted_keys(vox):
		var base: Color = vox[k]
		for f in 6:
			var n: Vector3i = FACE_NORMALS[f]
			if vox.has(k + n):
				continue
			var shade: float = Voxel.FACE_SHADE[f]
			var c := Color(base.r * shade, base.g * shade, base.b * shade, 1.0)
			var o := verts.size()
			for corner: Vector3 in FACE_CORNERS[f]:
				verts.append((Vector3(k) + corner - shift) * s)
				normals.append(Vector3(n))
				cols.append(c)
			idx.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	var m := ArrayMesh.new()
	if verts.is_empty():
		return m
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


# --- variant picker --------------------------------------------------------------------------------------------------------------
## Variant per grid cell. Start variant = hash of (cell, seed, salt); it is moved on to the next variant while an already picked 8-neighbour
## uses it. With `count` > number of already picked neighbours there is always a free variant, so in raster order (4 picked neighbours) any
## species with 5+ variants never gets two identical neighbours, diagonals included. Cells keep their pick (asked twice = same answer).
class Picker extends RefCounted:
	var _seed := 0
	var _count := 1
	var _assigned := {}   # Vector2i -> int

	func _init(p_seed: int, species_salt: int, p_count: int) -> void:
		_seed = p_seed ^ species_salt
		_count = maxi(p_count, 1)

	func pick(cell: Vector2i) -> int:
		if _assigned.has(cell):
			return _assigned[cell]
		var used := {}   # variant -> how many picked neighbours hold it
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				var n := Vector2i(cell.x + dx, cell.y + dz)
				if (dx != 0 or dz != 0) and _assigned.has(n):
					var v: int = _assigned[n]
					used[v] = int(used.get(v, 0)) + 1
		var start := cell_hash(cell.x, cell.y, _seed) % _count
		var best := start
		var best_used := 1 << 30
		for j in _count:
			var v := (start + j) % _count
			var u := int(used.get(v, 0))
			if u == 0:
				best = v
				break
			if u < best_used:
				best = v
				best_used = u
		_assigned[cell] = best
		return best

	static func cell_hash(x: int, z: int, s: int) -> int:
		var h := ((x * 73856093) ^ (z * 19349663) ^ s) & 0xFFFFFFFF
		h = ((h ^ (h >> 15)) * 2246822519) & 0xFFFFFFFF
		h = ((h ^ (h >> 13)) * 3266489917) & 0xFFFFFFFF
		return h ^ (h >> 16)


# --- instances -------------------------------------------------------------------------------------------------------------------
## Node3D "PropInstances" with one MultiMeshInstance3D per species, variant and chunk (chunk = Cfg.CHUNK_CELLS world units; a MultiMesh holds one
## mesh, so the variants of a species cannot share one). Names "<species>_v<variant>_c<cx>_<cz>". Order is sorted, so the node list is deterministic.
## `places`: species -> Array of {"pos": Vector3 (ground point), "yaw": float, "variant": int}. Unknown species / variants are skipped with a warning.
static func build_multimeshes(places: Dictionary, seed: int) -> Node3D:
	var root := Node3D.new()
	root.name = "PropInstances"
	var species_keys := places.keys()
	species_keys.sort()
	for species: String in species_keys:
		var count := variant_count(species)
		if count == 0:
			push_warning("OverworldPropVariants: unknown species '%s', skipped" % species)
			continue
		var groups := {}   # Vector3i(cx, cz, variant) -> Array of instances
		for inst: Dictionary in places[species]:
			var variant: int = inst["variant"]
			if variant < 0 or variant >= count:
				push_warning("OverworldPropVariants: variant %d of '%s' out of range, skipped" % [variant, species])
				continue
			var pos: Vector3 = inst["pos"]
			var key := Vector3i(floori(pos.x / Cfg.CHUNK_CELLS), floori(pos.z / Cfg.CHUNK_CELLS), variant)
			if not groups.has(key):
				groups[key] = []
			groups[key].append(inst)
		var gkeys := groups.keys()
		gkeys.sort_custom(_group_less)
		for key: Vector3i in gkeys:
			var list: Array = groups[key]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh(species, key.z, seed)
			mm.instance_count = list.size()
			for i in list.size():
				var inst: Dictionary = list[i]
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(inst["yaw"])), inst["pos"]))
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_v%d_c%d_%d" % [species, key.z, key.x, key.y]
			mmi.multimesh = mm
			mmi.material_override = material()
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(mmi)
	return root


static func _group_less(a: Vector3i, b: Vector3i) -> bool:
	if a.x != b.x:
		return a.x < b.x
	if a.y != b.y:
		return a.y < b.y
	return a.z < b.z


## {"multimeshes": MultiMeshInstance3D count (= draw calls), "instances": total instance count} under `root`.
static func stats(root: Node) -> Dictionary:
	var mmis := 0
	var inst := 0
	for n in root.get_children():
		var m := n as MultiMeshInstance3D
		if m != null:
			mmis += 1
			inst += m.multimesh.instance_count
	return {"multimeshes": mmis, "instances": inst}
