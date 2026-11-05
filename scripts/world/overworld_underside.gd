extends RefCounted
## Step 3b: island underside profile. Pure logic (RefCounted), no nodes. Inputs: land mask, grid size, voxels per cell,
## skirt depth. Output per voxel column (x * size_z + z): depth below the level-0 plane (voxels, 0 off land), strand length
## (root / drip, hangs below the body), plus a flat list of loose rock voxels in sea columns. `base_vox` = voxels from the
## lowest strand tip to the plane: the voxel world's plane index and the terrain meta min.y.
## Deterministic: seeded noise (UnderStyle.SALT), integer hashes of column coords, loops in fixed order, no global random.
const UnderStyle = preload("res://data/world/overworld_underside.gd")
const Debug = preload("res://scripts/world/debug/overworld_debug.gd")

var size_x := 0                      # voxel columns
var size_z := 0
var cell_vox := 4
var skirt_vox := 12
var enabled := true
var depth := PackedInt32Array()      # per column, voxels below the plane, 0 = no land
var strand := PackedByteArray()      # per column, extra voxels hanging below depth (0 = none)
var rocks := PackedInt32Array()      # flat [x, z, k, n]: loose rock at column (x, z), k voxels below the plane, n voxels tall
var rock_cols := {}                  # Vector2i(x, z) -> true for every loose rock column (tests / pick code skip them)
var dist := PackedFloat32Array()     # per column, voxels in from the coast (land columns only)
var base_vox := 12                   # lowest strand tip below the plane
var max_depth := 0
var depth_target := 0                # D before noise
var taper_radius := 0.0
var short_side_vox := 0
var strand_count := 0
var build_ms := 0.0


## land: 1 per cell, row-major (iz * nx + ix). Returns a filled profile; with UNDERSIDE_ENABLED = false a flat skirt.
static func build(land: PackedByteArray, nx: int, nz: int, p_cell_vox: int, p_skirt_vox: int) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var u = (load("res://scripts/world/overworld_underside.gd") as GDScript).new()
	u._setup(land, nx, nz, p_cell_vox, p_skirt_vox)
	u.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return u


func _setup(land: PackedByteArray, nx: int, nz: int, p_cell_vox: int, p_skirt_vox: int) -> void:
	cell_vox = p_cell_vox
	skirt_vox = p_skirt_vox
	enabled = UnderStyle.UNDERSIDE_ENABLED
	size_x = nx * cell_vox
	size_z = nz * cell_vox
	depth.resize(size_x * size_z)
	depth.fill(0)
	strand.resize(size_x * size_z)
	strand.fill(0)
	dist.resize(size_x * size_z)
	dist.fill(0.0)
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	for iz in nz:
		for ix in nx:
			if land[iz * nx + ix] == 1:
				lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
				hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
	if hi.x < 0:
		base_vox = skirt_vox
		return
	var box := hi - lo + Vector2i.ONE
	short_side_vox = mini(box.x, box.y) * cell_vox
	var in_d := _cell_dist(land, nx, nz, 0)   # land cell -> cells to the nearest sea cell
	if not enabled:
		for x in size_x:
			for z in size_z:
				if land[(z / cell_vox) * nx + x / cell_vox] == 1:
					depth[x * size_z + z] = skirt_vox
		max_depth = skirt_vox
		base_vox = skirt_vox
		return
	depth_target = clampi(roundi(UnderStyle.DEPTH_FRAC * short_side_vox), UnderStyle.DEPTH_MIN, UnderStyle.DEPTH_MAX)
	depth_target = maxi(depth_target, skirt_vox + 8)
	taper_radius = maxf(UnderStyle.TAPER_RADIUS_FRAC * short_side_vox * 0.5, 4.0)
	var noise := FastNoiseLite.new()
	noise.seed = UnderStyle.SALT
	noise.frequency = UnderStyle.RAG_FREQ
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var clump := FastNoiseLite.new()
	clump.seed = UnderStyle.SALT ^ 0x5A5A5
	clump.frequency = UnderStyle.DRIP_CLUMP_FREQ
	clump.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var drip_chance := roundi(UnderStyle.DRIP_CHANCE * 1000.0)
	var span := float(depth_target - skirt_vox)
	var deepest := 0
	for x in size_x:
		for z in size_z:
			if land[(z / cell_vox) * nx + x / cell_vox] == 0:
				continue
			var i := x * size_z + z
			var d := _column_dist(in_d, nx, nz, x, z)
			dist[i] = d
			var n := noise.get_noise_2d(x, z)
			var t := clampf((d + n * UnderStyle.RAG_EDGE_VOX) / taper_radius, 0.0, 1.0)
			var dep := float(skirt_vox) + span * (1.0 - pow(1.0 - t, UnderStyle.TAPER_POWER)) + n * UnderStyle.RAG_DEPTH_VOX
			var di := clampi(roundi(dep), UnderStyle.SKIRT_MIN, depth_target + roundi(UnderStyle.RAG_DEPTH_VOX))
			depth[i] = di
			var tail := 0
			if UnderStyle.DRIP_ENABLED and d <= float(UnderStyle.DRIP_BAND) and clump.get_noise_2d(x, z) > UnderStyle.DRIP_CLUMP_MIN:
				var fade := 1.0 - d / float(UnderStyle.DRIP_BAND)
				var r := _hash(x, z, 11, UnderStyle.SALT)
				if float(r % 1000) < float(drip_chance) * fade:
					tail = UnderStyle.DRIP_MIN + (r / 1000) % (UnderStyle.DRIP_MAX - UnderStyle.DRIP_MIN + 1)
					strand[i] = tail
					strand_count += 1
			deepest = maxi(deepest, di + tail)
			max_depth = maxi(max_depth, di)
	base_vox = maxi(deepest, skirt_vox)
	if UnderStyle.LOOSE_ENABLED:
		_scatter_rocks(land, nx, nz)


## Loose rock voxels: sea columns LOOSE_MIN_OUT .. LOOSE_MAX_OUT voxels from the coast, never two touching.
func _scatter_rocks(land: PackedByteArray, nx: int, nz: int) -> void:
	var out_d := _cell_dist(land, nx, nz, 1)   # sea cell -> cells to the nearest land cell
	var chance := roundi(UnderStyle.LOOSE_CHANCE * 100000.0)
	var used := PackedByteArray()
	used.resize(size_x * size_z)
	used.fill(0)
	var k_span := base_vox - UnderStyle.LOOSE_MIN_DEPTH + 1
	if k_span < 1:
		return
	for x in size_x:
		for z in size_z:
			if land[(z / cell_vox) * nx + x / cell_vox] == 1:
				continue
			var r := _hash(x, z, 23, UnderStyle.SALT)
			if r % 100000 >= chance:
				continue
			var d := _column_dist(out_d, nx, nz, x, z)
			if d < float(UnderStyle.LOOSE_MIN_OUT) or d > float(UnderStyle.LOOSE_MAX_OUT):
				continue
			if _rock_near(used, x, z):
				continue
			used[x * size_z + z] = 1
			var k := UnderStyle.LOOSE_MIN_DEPTH + (r / 100000) % k_span
			var tall := 2 if _hash(x, z, 29, UnderStyle.SALT) % 100 < UnderStyle.LOOSE_TALL_PCT else 1
			rocks.append_array(PackedInt32Array([x, z, k, tall]))
			rock_cols[Vector2i(x, z)] = true


func _rock_near(used: PackedByteArray, x: int, z: int) -> bool:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var jx := x + dx
			var jz := z + dz
			if jx >= 0 and jz >= 0 and jx < size_x and jz < size_z and used[jx * size_z + jz] == 1:
				return true
	return false


func rock_count() -> int:
	return rocks.size() / 4


## Voxels from the plane down to the column's body bottom (0 off land).
func depth_at(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= size_x or z >= size_z:
		return 0
	return depth[x * size_z + z]


func strand_at(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= size_x or z >= size_z:
		return 0
	return strand[x * size_z + z]


## Lowest solid voxel y of the column in the voxel world (plane index = base_vox). Off land: -1.
func floor_y(x: int, z: int) -> int:
	if depth_at(x, z) == 0:
		return -1
	return base_vox - depth_at(x, z) - strand_at(x, z)


func content_hash() -> String:
	return Debug.hash_variant([size_x, size_z, base_vox, depth, strand, rocks])


func print_summary() -> void:
	print("underside: %s, short side %d voxels, depth target %d (%.0f%%), max depth %d, base %d, taper radius %.0f, %d strands, %d loose rocks, %.1f ms, hash %s" % [
			"on" if enabled else "OFF (flat skirt)", short_side_vox, depth_target,
			100.0 * depth_target / maxf(float(short_side_vox), 1.0), max_depth, base_vox, taper_radius, strand_count, rock_count(), build_ms,
			content_hash().substr(0, 12)])


## Distance in cells from every cell to the nearest cell whose mask value == `target` (0 on the target cells), 8-way chamfer
## (1 / 1.4142). Cells with no target in the grid keep a large value.
static func _cell_dist(mask: PackedByteArray, nx: int, nz: int, target: int) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	d.resize(nx * nz)
	var inf := 1.0e6
	for i in nx * nz:
		d[i] = 0.0 if mask[i] == target else inf
	var diag := 1.4142
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			var v := d[i]
			if ix > 0:
				v = minf(v, d[i - 1] + 1.0)
			if iz > 0:
				v = minf(v, d[i - nx] + 1.0)
				if ix > 0:
					v = minf(v, d[i - nx - 1] + diag)
				if ix < nx - 1:
					v = minf(v, d[i - nx + 1] + diag)
			d[i] = v
	for iz in range(nz - 1, -1, -1):
		for ix in range(nx - 1, -1, -1):
			var i := iz * nx + ix
			var v := d[i]
			if ix < nx - 1:
				v = minf(v, d[i + 1] + 1.0)
			if iz < nz - 1:
				v = minf(v, d[i + nx] + 1.0)
				if ix < nx - 1:
					v = minf(v, d[i + nx + 1] + diag)
				if ix > 0:
					v = minf(v, d[i + nx - 1] + diag)
			d[i] = v
	return d


## Voxels from column (x, z) to the nearest target cell's edge: bilinear between cell centres, minus the half cell to the edge.
func _column_dist(cd: PackedFloat32Array, nx: int, nz: int, x: int, z: int) -> float:
	var fx := (x + 0.5) / cell_vox - 0.5
	var fz := (z + 0.5) / cell_vox - 0.5
	var ix := floori(fx)
	var iz := floori(fz)
	var tx := fx - ix
	var tz := fz - iz
	var x0 := clampi(ix, 0, nx - 1)
	var x1 := clampi(ix + 1, 0, nx - 1)
	var z0 := clampi(iz, 0, nz - 1)
	var z1 := clampi(iz + 1, 0, nz - 1)
	var a := lerpf(cd[z0 * nx + x0], cd[z0 * nx + x1], tx)
	var b := lerpf(cd[z1 * nx + x0], cd[z1 * nx + x1], tx)
	return maxf(lerpf(a, b, tz) - 0.5, 0.0) * cell_vox


## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff.
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
