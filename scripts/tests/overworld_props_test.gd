extends SceneTree
## godot --headless -s res://scripts/tests/overworld_props_test.gd [-- <seed> <seed> ...]
## Step 7a. Per seed (6 by default), for every species of data/world/overworld_props.gd:
##  - 5..8 variants, the count named in VARIANTS, all voxel hashes different (no two variants alike);
##  - every model has voxels, stands on the ground (lowest voxel y = 0), is at most 8 voxels either side of the centre and 16 voxels tall,
##    and no voxel floats (all 6-connected to the ground layer);
##  - the mesh has faces, 4 vertices / 6 indices per face, starts on y = 0, no face between two voxels (face count = open voxel sides);
##  - build twice (cache cleared) = same hashes.
## Picker: raster fill of 40 x 40 cells per species, no cell shares its variant with any of its 8 neighbours, at least 4 variants show up,
##  asking a cell twice gives the same variant, two pickers with the same seed agree, another seed gives another field.
## Instances: build_multimeshes over three chunks gives one MultiMeshInstance3D per (species, variant, chunk), every instance once, same names twice;
##  an unknown species / out-of-range variant is skipped, not a crash.
## Different seeds give different models (at least one hash differs). Prints one hash line per species and the build time.
## Written, NOT run in the authoring sandbox (no Godot).
const Cfg = preload("res://data/world/overworld_props.gd")
const Variants = preload("res://scripts/world/overworld_prop_variants.gd")
const Voxel = preload("res://data/world/overworld_voxel.gd")

const MAX_HALF := 8
const MAX_HEIGHT := 16
const FIELD := 40


func _init() -> void:
	var seeds: Array[int] = [12345, 777, 1, 42, 2024, 31337]
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		seeds.clear()
		for a in args:
			if a.is_valid_int():
				seeds.append(int(a))
	var fails := 0
	for sd in seeds:
		fails += _seed_checks(sd)
	fails += _seed_sensitivity()
	fails += _instance_checks()
	print("FAILS: ", fails)
	quit(1 if fails > 0 else 0)


func _check(label: String, ok: bool) -> int:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	return 0 if ok else 1


func _seed_checks(sd: int) -> int:
	var fails := 0
	Variants.clear_cache()
	var t0 := Time.get_ticks_usec()
	var first := {}   # species -> Array of hashes
	for sp in Variants.species_names():
		var n := Variants.variant_count(sp)
		var hashes: Array = []
		var seen := {}
		var tag := "seed %d %s: " % [sd, sp]
		fails += _check(tag + "5..8 variants, count = VARIANTS (%d)" % n, n >= 5 and n <= 8 and n == int(Cfg.VARIANTS[sp]))
		var empty := 0
		var off_ground := 0
		var too_wide := 0
		var too_tall := 0
		var floating := 0
		var bad_mesh := 0
		for i in n:
			var vox := Variants.voxels(sp, i, sd)
			var h := Variants.voxel_hash(vox)
			hashes.append(h)
			seen[h] = true
			if vox.is_empty():
				empty += 1
				continue
			var ext := Variants.extent(vox)
			var lo: Vector3i = ext[0]
			var hi: Vector3i = ext[1]
			if lo.y != 0:
				off_ground += 1
			if absi(lo.x) > MAX_HALF or absi(lo.z) > MAX_HALF or absi(hi.x) > MAX_HALF or absi(hi.z) > MAX_HALF:
				too_wide += 1
			if hi.y + 1 > MAX_HEIGHT:
				too_tall += 1
			floating += _floating(vox)
			bad_mesh += _mesh_problems(Variants.mesh(sp, i, sd), vox)
		fails += _check(tag + "all variants differ (%d unique of %d)" % [seen.size(), n], seen.size() == n)
		fails += _check(tag + "no empty model", empty == 0)
		fails += _check(tag + "every model stands on y = 0", off_ground == 0)
		fails += _check(tag + "within %d voxels of the centre, at most %d tall" % [MAX_HALF, MAX_HEIGHT], too_wide == 0 and too_tall == 0)
		fails += _check(tag + "no floating voxel", floating == 0)
		fails += _check(tag + "meshes: faces, 4 vertices / 6 indices each, on y = 0, hidden faces culled", bad_mesh == 0)
		first[sp] = hashes
		fails += _picker_checks(sd, sp)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	# Build twice.
	Variants.clear_cache()
	var same := true
	for sp in Variants.species_names():
		for i in Variants.variant_count(sp):
			if Variants.voxel_hash(Variants.voxels(sp, i, sd)) != first[sp][i]:
				same = false
	fails += _check("seed %d: build twice = same voxel hashes" % sd, same)
	if Cfg.DEBUG_HASH:
		var parts := PackedStringArray()
		for sp in Variants.species_names():
			var h := 0
			for x: int in first[sp]:
				h = ((h ^ x) * 16777619) & 0xFFFFFFFF
			parts.append("%s %08x" % [sp, h])
		print("props hash seed %d: %s" % [sd, ", ".join(parts)])
	if Cfg.PRINT_TIMING:
		print("props build seed %d: %.1f ms (all species, all variants, meshes included)" % [sd, ms])
	return fails


## Voxels not 6-connected to the ground layer.
func _floating(vox: Dictionary) -> int:
	var reached := {}
	var todo: Array[Vector3i] = []
	for k: Vector3i in vox:
		if k.y == 0:
			reached[k] = true
			todo.append(k)
	while not todo.is_empty():
		var k: Vector3i = todo.pop_back()
		for n: Vector3i in Variants.FACE_NORMALS:
			var nb := k + n
			if vox.has(nb) and not reached.has(nb):
				reached[nb] = true
				todo.append(nb)
	return vox.size() - reached.size()


## 0 when the mesh is sound: one surface, vertices = 4 per open voxel side, indices = 6 per face, lowest vertex on y = 0.
func _mesh_problems(m: ArrayMesh, vox: Dictionary) -> int:
	var faces := 0
	for k: Vector3i in vox:
		for n: Vector3i in Variants.FACE_NORMALS:
			if not vox.has(k + n):
				faces += 1
	if m.get_surface_count() != 1:
		return 1
	var arrays := m.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	if verts.size() != faces * 4 or idx.size() != faces * 6:
		return 1
	if absf(m.get_aabb().position.y) > 0.0001:
		return 1
	return 0


func _picker_checks(sd: int, sp: String) -> int:
	var fails := 0
	var n := Variants.variant_count(sp)
	var tag := "seed %d %s picker: " % [sd, sp]
	var pk = Variants.Picker.new(sd, sp.hash(), n)
	var pk2 = Variants.Picker.new(sd, sp.hash(), n)
	var pk3 = Variants.Picker.new(sd + 1, sp.hash(), n)
	var grid := {}
	var other := {}
	var used := {}
	var again := true
	var twin := true
	for z in FIELD:
		for x in FIELD:
			var c := Vector2i(x, z)
			var v: int = pk.pick(c)
			grid[c] = v
			used[v] = true
			other[c] = pk3.pick(c)
			if pk.pick(c) != v:
				again = false
			if pk2.pick(c) != v:
				twin = false
	var clashes := 0
	var out_of_range := 0
	for c: Vector2i in grid:
		if grid[c] < 0 or grid[c] >= n:
			out_of_range += 1
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				if dx == 0 and dz == 0:
					continue
				var nb := Vector2i(c.x + dx, c.y + dz)
				if grid.has(nb) and grid[nb] == grid[c]:
					clashes += 1
	var differs := false
	for c: Vector2i in grid:
		if other[c] != grid[c]:
			differs = true
	fails += _check(tag + "variants in range, no cell shares a variant with a neighbour (clashes %d)" % clashes, out_of_range == 0 and clashes == 0)
	fails += _check(tag + "at least 4 variants used (%d of %d), same cell = same answer, same seed = same field, other seed = other field" % [used.size(), n],
			used.size() >= 4 and again and twin and differs)
	return fails


func _seed_sensitivity() -> int:
	Variants.clear_cache()
	var differ := false
	for sp in Variants.species_names():
		for i in Variants.variant_count(sp):
			if Variants.voxel_hash(Variants.voxels(sp, i, 1)) != Variants.voxel_hash(Variants.voxels(sp, i, 2)):
				differ = true
	return _check("seeds 1 and 2 give different models", differ)


func _instance_checks() -> int:
	var fails := 0
	Variants.clear_cache()
	var step: float = Cfg.CHUNK_CELLS
	var places := {"round_tree": [], "pine": [], "ghost": [{"pos": Vector3.ZERO, "yaw": 0.0, "variant": 0}]}
	var groups := {}
	var total := 0
	for i in 30:
		var variant := i % 3
		var pos := Vector3((i % 3) * step + 1.0, 0.0, 2.0 + float(i % 2) * step)
		places["round_tree"].append({"pos": pos, "yaw": 0.0, "variant": variant})
		groups["round_tree:%d:%d:%d" % [variant, floori(pos.x / step), floori(pos.z / step)]] = true
		total += 1
	places["pine"].append({"pos": Vector3(-3.0, 0.0, -3.0), "yaw": 1.0, "variant": 2})
	places["pine"].append({"pos": Vector3(-2.0, 0.0, -2.0), "yaw": 2.0, "variant": 99})   # out of range: skipped
	groups["pine:2:-1:-1"] = true
	total += 1
	var root := Variants.build_multimeshes(places, 5)
	var st := Variants.stats(root)
	fails += _check("multimeshes: one per (species, variant, chunk) (%d, want %d)" % [st["multimeshes"], groups.size()], st["multimeshes"] == groups.size())
	fails += _check("multimeshes: every valid instance once (%d, want %d), unknown species and variant skipped" % [st["instances"], total], st["instances"] == total)
	var names_a := PackedStringArray()
	for c in root.get_children():
		names_a.append(c.name)
	var root2 := Variants.build_multimeshes(places, 5)
	var names_b := PackedStringArray()
	for c in root2.get_children():
		names_b.append(c.name)
	fails += _check("multimeshes: same node names in the same order twice", names_a == names_b and names_a.size() > 0)
	root.free()
	root2.free()
	return fails
