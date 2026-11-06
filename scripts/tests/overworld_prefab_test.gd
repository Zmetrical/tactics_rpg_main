extends SceneTree
## godot --headless -s res://scripts/tests/overworld_prefab_test.gd
## Step 6a. Checks, on data/world/prefabs/sample_hut.txt and on small inline prefabs:
##  - the sample loads (no errors), footprint 5x5, layers 0..5, 71 voxels, pivot 2,2, entrance S, door 2,4;
##  - rotation: 90 degrees clockwise moves cell (x, z) to (depth - 1 - z, x), entrance N -> E -> S -> W, door and pivot follow, 4 turns = identity,
##    a non-square prefab swaps its footprint;
##  - mirror: x flips, E <-> W, N / S stay, 2 mirrors = identity; voxel count never changes;
##  - the sample's 8 variants are all different (hash) and unique_variants() keeps all 8, a symmetric prefab keeps fewer;
##  - voxel_list: STRIDE 4, sorted by (vx, vz, y), pivot lands on the origin, layer 0 on floor_y, count = solid voxels;
##  - bad files give errors, never a crash (ragged row, unknown key, unknown material, bad entrance, door off its side, pivot outside, no layer);
##  - load_dir finds the sample; building twice gives the same hashes;
##  - the preview mesh (map_prefab_preview.gd build_mesh) has faces, 4 vertices per face, and every variant has the same face count.
## Step 6b adds (_story_checks), for the 14 files named in data/world/overworld_prefab.gd KINDS:
##  - all load, story prefabs have an entrance (S) and a door with 2 free voxels above the door floor, scenery has none;
##  - no floating voxels: every solid voxel is 6-connected to a voxel on layer <= 0 (also after rotation / mirror);
##  - all 14 differ (hash); villages >= 20 wide and >= 400 voxels; fortresses >= 1500 voxels and 10..16 tall; lone tower 3x3 and 8..12 tall.
## Written, NOT run in the authoring sandbox (no Godot).
const PrefabScript = preload("res://scripts/world/overworld_prefab.gd")
const PreviewScript = preload("res://scripts/tools/map_prefab_preview.gd")
const Voxel = preload("res://data/world/overworld_voxel.gd")

const SAMPLE := "res://data/world/prefabs/sample_hut.txt"
## 3 wide, 2 deep, door on the east side: swaps its footprint when rotated.
const SLAB := "palette: A=stone B=wood\nentrance: E\nlayer 0\nAB.\n.BA\nlayer 1\n...\nA..\n"
## Fully symmetric: every rotation and mirror is the same prefab.
const CUBE := "palette: A=stone\nlayer 0\nAAA\nAAA\nAAA\n"


func _init() -> void:
	var fails := 0
	fails += _sample_checks()
	fails += _transform_checks()
	fails += _variant_checks()
	fails += _voxel_list_checks()
	fails += _error_checks()
	fails += _dir_checks()
	fails += _mesh_checks()
	fails += _story_checks()
	print("FAILS: ", fails)
	quit(1 if fails > 0 else 0)


func _check(label: String, ok: bool) -> int:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	return 0 if ok else 1


func _sample_checks() -> int:
	var fails := 0
	var p = PrefabScript.load_file(SAMPLE)
	fails += _check("sample loads without errors (%s)" % ", ".join(p.errors), p.ok())
	fails += _check("sample name = file name", p.name == "sample_hut")
	fails += _check("sample footprint 5x5", p.width == 5 and p.depth == 5)
	fails += _check("sample layers 0..5", p.y_min == 0 and p.height == 6)
	fails += _check("sample 71 voxels", p.solid_count() == 71)
	fails += _check("sample pivot 2,2, entrance S, door 2,4", p.pivot == Vector2i(2, 2) and p.entrance == PrefabScript.S and p.door == Vector2i(2, 4))
	fails += _check("sample materials: hearth stone, wall wood, roof roof",
		p.at(1, 0, 1) == Voxel.STONE and p.at(0, 0, 0) == Voxel.WOOD and p.at(0, 3, 0) == Voxel.ROOF)
	fails += _check("sample door gap is air", p.at(2, 0, 3) == 0 and p.at(2, 1, 3) == 0)
	fails += _check("outside the box is air", p.at(-1, 0, 0) == 0 and p.at(0, -1, 0) == 0 and p.at(0, 6, 0) == 0 and p.at(5, 0, 0) == 0)
	return fails


func _transform_checks() -> int:
	var fails := 0
	var p = PrefabScript.load_file(SAMPLE)
	var r = p.rotated_cw()
	# Original (1,1) hearth stone -> (3,1); original (1,3) wall wood -> (1,1).
	fails += _check("rotate: hearth (1,1) -> (3,1)", r.at(3, 0, 1) == Voxel.STONE and r.at(1, 0, 1) == Voxel.WOOD)
	fails += _check("rotate: entrance S -> W, door 2,4 -> 0,2, pivot 2,2 -> 2,2", r.entrance == PrefabScript.W and r.door == Vector2i(0, 2) and r.pivot == Vector2i(2, 2))
	fails += _check("rotate keeps the voxel count", r.solid_count() == p.solid_count())
	var side = p
	var sides := []
	for i in 4:
		sides.append(side.entrance)
		side = side.rotated_cw()
	fails += _check("rotate: entrance cycles S, W, N, E", sides == [PrefabScript.S, PrefabScript.W, PrefabScript.N, PrefabScript.E])
	fails += _check("rotate x4 = identity", side.content_hash() == p.content_hash())
	var m = p.mirrored_x()
	fails += _check("mirror: hearth (1,1) -> (3,1), (1,1) now air", m.at(3, 0, 1) == Voxel.STONE and m.at(1, 0, 1) == 0)
	fails += _check("mirror: entrance S stays, door 2,4 stays", m.entrance == PrefabScript.S and m.door == Vector2i(2, 4))
	fails += _check("mirror keeps the voxel count", m.solid_count() == p.solid_count())
	fails += _check("mirror x2 = identity", m.mirrored_x().content_hash() == p.content_hash())
	var e = PrefabScript.parse(SLAB, "slab")
	fails += _check("slab parses (%s)" % ", ".join(e.errors), e.ok() and e.width == 3 and e.depth == 2)
	fails += _check("slab: entrance E, default door = middle of the east side (2,1)", e.entrance == PrefabScript.E and e.door == Vector2i(2, 1))
	var er = e.rotated_cw()
	fails += _check("slab rotated: footprint 2x3, entrance S, door (0,2), pivot follows",
		er.width == 2 and er.depth == 3 and er.entrance == PrefabScript.S and er.door == Vector2i(0, 2) and er.pivot == Vector2i(e.depth - 1 - e.pivot.y, e.pivot.x))
	fails += _check("slab rotated: A at (0,0) -> (1,0), B at (1,0) -> (1,1)", er.at(1, 0, 0) == Voxel.STONE and er.at(1, 0, 1) == Voxel.WOOD)
	var em = e.mirrored_x()
	fails += _check("slab mirrored: entrance E -> W, door (0,1)", em.entrance == PrefabScript.W and em.door == Vector2i(0, 1))
	fails += _check("slab variant(1, true) = mirror then rotate", e.variant(1, true).content_hash() == e.mirrored_x().rotated_cw().content_hash())
	fails += _check("variant(5, false) wraps to a quarter turn", e.variant(5, false).content_hash() == e.rotated_cw().content_hash())
	return fails


func _variant_checks() -> int:
	var fails := 0
	var p = PrefabScript.load_file(SAMPLE)
	var all: Array = p.all_variants()
	var seen := {}
	for v in all:
		seen[v.content_hash()] = true
	fails += _check("sample: 8 variants, all different", all.size() == 8 and seen.size() == 8)
	fails += _check("sample: unique_variants keeps 8", p.unique_variants().size() == 8)
	fails += _check("variant tags", all[0].variant_tag == "r0" and all[1].variant_tag == "r90" and all[4].variant_tag == "r0m" and all[7].variant_tag == "r270m")
	fails += _check("variant(0, false) equals the base", all[0].content_hash() == p.content_hash())
	var c = PrefabScript.parse(CUBE, "cube")
	fails += _check("symmetric prefab: unique_variants = 1", c.ok() and c.unique_variants().size() == 1)
	return fails


func _voxel_list_checks() -> int:
	var fails := 0
	var p = PrefabScript.load_file(SAMPLE)
	var list: PackedInt32Array = p.voxel_list(100, 200, 10)
	var n := list.size() / PrefabScript.STRIDE
	fails += _check("voxel_list: %d voxels, STRIDE 4" % n, list.size() % PrefabScript.STRIDE == 0 and n == p.solid_count())
	var sorted := true
	for i in range(1, n):
		var a := i - 1
		var ka := [list[a * 4], list[a * 4 + 1], list[a * 4 + 2]]
		var kb := [list[i * 4], list[i * 4 + 1], list[i * 4 + 2]]
		if not (ka < kb):
			sorted = false
			break
	fails += _check("voxel_list sorted by (vx, vz, y), no duplicates", sorted)
	# Footprint (0,0) layer 0 is wood: pivot (2,2) on (100,200), floor_y 10 -> (98, 198, 10).
	var found := false
	var top := -1
	var rect_ok := true
	var r: Rect2i = p.footprint_rect(100, 200)
	for i in n:
		var vx := list[i * 4]
		var vz := list[i * 4 + 1]
		var vy := list[i * 4 + 2]
		if vx == 98 and vz == 198 and vy == 10 and list[i * 4 + 3] == Voxel.WOOD:
			found = true
		top = maxi(top, vy)
		if not r.has_point(Vector2i(vx, vz)):
			rect_ok = false
	fails += _check("voxel_list: footprint cell (0,0) layer 0 -> (98,198,10)", found)
	fails += _check("voxel_list: top voxel at floor_y + 5, all inside footprint_rect", top == 15 and rect_ok and r == Rect2i(98, 198, 5, 5))
	fails += _check("door_vox = door cell in voxel columns (100, 202)", p.door_vox(100, 200) == Vector2i(100, 202))
	var rot = p.rotated_cw()
	var rl: PackedInt32Array = rot.voxel_list(100, 200, 10)
	fails += _check("rotated voxel_list: same count, pivot voxel column still the origin", rl.size() == list.size() and rot.footprint_rect(100, 200).has_point(Vector2i(100, 200)))
	return fails


func _error_checks() -> int:
	var fails := 0
	var good := "palette: A=stone\nlayer 0\nAAA\nAAA\n"
	fails += _check("good inline prefab", PrefabScript.parse(good, "g").ok())
	fails += _check("error: ragged row", not PrefabScript.parse("palette: A=stone\nlayer 0\nAAA\nAA\n", "e").ok())
	fails += _check("error: key not in palette", not PrefabScript.parse("palette: A=stone\nlayer 0\nAAB\n", "e").ok())
	fails += _check("error: unknown material", not PrefabScript.parse("palette: A=lava\nlayer 0\nAAA\n", "e").ok())
	fails += _check("error: '.' as palette key", not PrefabScript.parse("palette: .=stone\nlayer 0\nAAA\n", "e").ok())
	fails += _check("error: bad entrance", not PrefabScript.parse("palette: A=stone\nentrance: up\nlayer 0\nAAA\n", "e").ok())
	fails += _check("error: door off the entrance side", not PrefabScript.parse("palette: A=stone\nentrance: S\ndoor: 1,0\nlayer 0\nAAA\nAAA\n", "e").ok())
	fails += _check("error: pivot outside", not PrefabScript.parse("palette: A=stone\npivot: 9,9\nlayer 0\nAAA\n", "e").ok())
	fails += _check("error: no layer", not PrefabScript.parse("palette: A=stone\n", "e").ok())
	fails += _check("error: layers of different depth", not PrefabScript.parse("palette: A=stone\nlayer 0\nAAA\nAAA\nlayer 1\nAAA\n", "e").ok())
	fails += _check("error: duplicate layer", not PrefabScript.parse("palette: A=stone\nlayer 0\nAAA\nlayer 0\nAAA\n", "e").ok())
	fails += _check("error: unknown header", not PrefabScript.parse("palette: A=stone\ncolour: red\nlayer 0\nAAA\n", "e").ok())
	fails += _check("error: only air", not PrefabScript.parse("palette: A=stone\nlayer 0\n...\n", "e").ok())
	var gap := PrefabScript.parse("palette: A=stone\nlayer -1\nAA\nlayer 2\nAA\n", "gap")
	fails += _check("layers -1 and 2: 4 layers, missing ones air", gap.ok() and gap.y_min == -1 and gap.height == 4 and gap.at(0, 0, 0) == 0 and gap.at(0, -1, 0) == Voxel.STONE and gap.at(1, 2, 0) == Voxel.STONE)
	var none := PrefabScript.parse("palette: A=stone\nentrance: none\nlayer 0\nAA\n", "none")
	fails += _check("entrance none: no door, rotation keeps it none", none.ok() and none.entrance == PrefabScript.NONE and none.rotated_cw().entrance == PrefabScript.NONE and none.door_vox(5, 5) == Vector2i(-1, -1))
	var crlf := PrefabScript.parse("palette: A=stone\r\nlayer 0\r\nAAA\r\n", "crlf")
	fails += _check("CRLF line ends", crlf.ok() and crlf.width == 3)
	return fails


func _dir_checks() -> int:
	var fails := 0
	var a: Dictionary = PrefabScript.load_dir()
	var b: Dictionary = PrefabScript.load_dir()
	fails += _check("load_dir finds sample_hut", a.has("sample_hut"))
	var ha := []
	var hb := []
	for k in a:
		ha.append([k, a[k].content_hash()])
	for k in b:
		hb.append([k, b[k].content_hash()])
	fails += _check("load_dir twice: same names, same order, same hashes", ha == hb)
	var sorted_keys: Array = a.keys()
	var copy := sorted_keys.duplicate()
	copy.sort()
	fails += _check("load_dir keys in sorted order", sorted_keys == copy)
	fails += _check("file read = inline parse of the same text",
		PrefabScript.parse(FileAccess.get_file_as_string(SAMPLE), "sample_hut").content_hash() == a["sample_hut"].content_hash())
	return fails


func _mesh_checks() -> int:
	var fails := 0
	var p = PrefabScript.load_file(SAMPLE)
	var mesh: ArrayMesh = PreviewScript.build_mesh(p)
	fails += _check("mesh has one surface", mesh.get_surface_count() == 1)
	if mesh.get_surface_count() != 1:
		return fails + 1
	var verts: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	fails += _check("mesh: %d vertices = 4 per face" % verts.size(), verts.size() > 0 and verts.size() % 4 == 0)
	var faces := verts.size() / 4
	var same := true
	for v in p.all_variants():
		var vm: ArrayMesh = PreviewScript.build_mesh(v)
		var vv: PackedVector3Array = vm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		if vv.size() / 4 != faces:
			same = false
	fails += _check("all 8 variants have the same face count (%d)" % faces, same)
	# The pivot cell's lower corner is the mesh origin: the lowest vertex is at y = 0 (layer 0), none below.
	var min_y := 1e9
	for v in verts:
		min_y = minf(min_y, v.y)
	fails += _check("mesh sits on y = 0", is_equal_approx(min_y, 0.0))
	return fails


## Voxels not 6-connected to a voxel on layer <= 0.
func _floating(p) -> int:
	var seen := {}
	var stack: Array[Vector3i] = []
	for yi in p.height:
		for z in p.depth:
			for x in p.width:
				if p.cells[(yi * p.depth + z) * p.width + x] != 0 and p.y_min + yi <= 0:
					var v := Vector3i(x, p.y_min + yi, z)
					seen[v] = true
					stack.append(v)
	var dirs: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
	while not stack.is_empty():
		var c: Vector3i = stack.pop_back()
		for d in dirs:
			var q := c + d
			if not seen.has(q) and p.at(q.x, q.y, q.z) != 0:
				seen[q] = true
				stack.append(q)
	return p.solid_count() - seen.size()


func _tallest(p) -> int:
	var top: int = p.y_min - 1
	for yi in p.height:
		for i in p.width * p.depth:
			if p.cells[yi * p.width * p.depth + i] != 0:
				top = p.y_min + yi
	return top + 1


func _story_checks() -> int:
	var fails := 0
	var Cfg = load("res://data/world/overworld_prefab.gd")
	var all: Dictionary = PrefabScript.load_dir()
	var hashes := {}
	for kind: String in Cfg.KINDS:
		for nm: String in Cfg.KINDS[kind]:
			if not all.has(nm):
				fails += _check("%s loads" % nm, false)
				continue
			var p = all[nm]
			fails += _check("%s: no floating voxels" % nm, _floating(p) == 0)
			var worst := 0
			for v in p.all_variants():
				worst = maxi(worst, _floating(v))
			fails += _check("%s: no floating voxels in all 8 variants" % nm, worst == 0)
			hashes[p.content_hash()] = true
			if kind == "scenery":
				fails += _check("%s: scenery has no entrance" % nm, p.entrance == PrefabScript.NONE)
			else:
				fails += _check("%s: entrance S" % nm, p.entrance == PrefabScript.S)
				var d: Vector2i = p.door
				fails += _check("%s: door cell has 2 free voxels above layer 0" % nm, p.at(d.x, 1, d.y) == 0 and p.at(d.x, 2, d.y) == 0)
	fails += _check("22 prefabs, all different", hashes.size() == 22)
	for nm: String in Cfg.KINDS["village"]:
		if all.has(nm):
			fails += _check("%s: village size and voxel count" % nm, all[nm].width == 20 and all[nm].depth <= 20 and all[nm].solid_count() >= 400)
	for nm: String in Cfg.KINDS["fortress"]:
		if all.has(nm):
			var p = all[nm]
			var tall := _tallest(p)
			fails += _check("%s: fortress >= 1500 voxels, %d tall (10..16)" % [nm, tall], p.solid_count() >= 1500 and tall >= 10 and tall <= 16)
	var lim := {"village": 20, "shrine": 12, "fortress": 28, "start": 8, "battle": 12, "elite": 16}
	for kind: String in lim:
		for nm: String in Cfg.KINDS[kind]:
			if all.has(nm):
				fails += _check("%s: fits %d voxels in every rotation" % [nm, lim[kind]], maxi(all[nm].width, all[nm].depth) <= lim[kind])
	if all.has("ruin_tower"):
		var t = all["ruin_tower"]
		fails += _check("ruin_tower: 3x3, 8..12 tall", t.width == 3 and t.depth == 3 and _tallest(t) >= 8 and _tallest(t) <= 12)
	return fails
