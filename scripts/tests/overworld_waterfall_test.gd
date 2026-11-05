extends SceneTree
## godot --headless -s res://scripts/tests/overworld_waterfall_test.gd [-- <seed> <seed> ...]
## Step 3c. Per seed: every river that reaches the rim has a sheet, plan + voxel world hash equal over two builds, sheet columns
## are sea columns next to the rim, top flush with the river surface, FALL runs unbroken down to FOAM, foam at the foot, nothing
## outside the grid, fast mesher == slow mesher on a fall chunk, chunk mesh has FALL colour faces, slice cap builds and the
## clip toggles, props toggle hides and shows. Prints counts + timing.
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const WfStyle = preload("res://data/world/overworld_waterfall.gd")
const SliceScript = preload("res://scripts/world/debug/overworld_slice.gd")


func _init() -> void:
	var seeds: Array[int] = [12345, 777, 1, 42]
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		seeds.clear()
		for a in args:
			if a.is_valid_int():
				seeds.append(int(a))
	var fails := 0
	fails += _check("3+ sheet tones, 2+ foam tones", WfStyle.FALL_TONES.size() >= 3 and WfStyle.FOAM_TONES.size() >= 2)
	fails += _check("FALL / FOAM have palette keys", OverworldVoxel.MATERIAL_KEYS.size() == OverworldVoxel.COLORS.size()
			and OverworldVoxel.MATERIAL_KEYS[OverworldVoxel.FALL] == "fall" and OverworldVoxel.MATERIAL_KEYS[OverworldVoxel.FOAM] == "foam")
	for sd in seeds:
		fails += _seed_checks(sd)
	print("FAILS: ", fails)
	quit(1 if fails > 0 else 0)


func _seed_checks(sd: int) -> int:
	var fails := 0
	var tag := "seed %d: " % sd
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var map = MapGen.generate(rng)
	var lay = Layout.build(map, sd)
	var ter = Terrain.build(lay, sd)
	var a := OverworldVoxelTerrain.build(ter)
	var b := OverworldVoxelTerrain.build(ter)
	var wf = a.waterfalls
	fails += _check(tag + "terrain carries a waterfall plan", wf != null)
	if wf == null:
		ter.free()
		return fails + 1
	wf.print_summary()
	var rim_rivers := 0
	for rv in ter.rivers:
		if rv["reaches_rim"]:
			rim_rivers += 1
	fails += _check(tag + "%d rim rivers, %d waterfalls (equal)" % [rim_rivers, wf.falls.size()], rim_rivers == wf.falls.size())
	fails += _check(tag + "at least one waterfall", wf.falls.size() >= 1)
	fails += _check(tag + "build twice: same plan hash", wf.content_hash() == b.waterfalls.content_hash())
	fails += _check(tag + "build twice: same world hash", a.world.hash() == b.world.hash())
	var cv := a.cell_vox
	var world := a.world
	var vs := OverworldVoxel.VOXEL_SIZE
	var bad_sea := 0
	var bad_run := 0
	var bad_foot := 0
	var bad_fit := 0
	var fall_cols := 0
	var foam_only := 0
	var cols: PackedInt32Array = wf.cols
	for k in range(0, cols.size(), wf.STRIDE):
		var vx := cols[k]
		var vz := cols[k + 1]
		var y_lo := cols[k + 2]
		var foam_h := cols[k + 3]
		var fall_h := cols[k + 4]
		if vx < 0 or vz < 0 or vx >= world.size_x or vz >= world.size_z:
			bad_fit += 1
			continue
		if ter.land[(vz / cv) * ter.nx + vx / cv] != 0:
			bad_sea += 1
		if y_lo + foam_h + fall_h > world.max_y:
			bad_fit += 1
		var runs := world.column_runs(vx, vz)
		if runs.is_empty() or runs[2] == OverworldVoxel.ROCK:
			continue   # a loose rock kept its column
		if runs.size() < 4 or runs[0] != OverworldVoxel.AIR or runs[1] != y_lo or runs[2] != OverworldVoxel.FOAM or runs[3] != foam_h:
			bad_run += 1
			continue
		if fall_h > 0:
			fall_cols += 1
			if runs.size() != 6 or runs[4] != OverworldVoxel.FALL or runs[5] != fall_h:
				bad_run += 1
			if foam_h < 1:
				bad_foot += 1
		else:
			foam_only += 1
	fails += _check(tag + "all sheet / foam columns are sea columns (%d bad)" % bad_sea, bad_sea == 0)
	fails += _check(tag + "runs are [AIR, FOAM, FALL] bottom-up, sheet has a foam foot (%d bad runs, %d no foot)" % [bad_run, bad_foot], bad_run == 0 and bad_foot == 0)
	fails += _check(tag + "columns inside grid and MAX_HEIGHT (%d bad)" % bad_fit, bad_fit == 0)
	fails += _check(tag + "%d sheet columns, %d foam-only columns" % [fall_cols, foam_only], fall_cols >= 1 and foam_only >= 1)
	# Each fall: top flush with the river surface, sheet touches the rim face, length rule.
	for f in wf.falls:
		var d: Vector2i = f["dir"]
		var mx: int = f["mx"]
		var mz: int = f["mz"]
		var cell: int = f["cell"]
		var surface_top: int = a.base_vox + ter.heights_vox[cell]
		fails += _check(tag + "fall river %d: mouth cell is river water" % f["river"], ter.water[cell] == 1 and ter.water_kind[cell] == 1)
		fails += _check(tag + "fall river %d: sea cell in direction (%d, %d)" % [f["river"], d.x, d.y], ter.land[(mz + d.y) * ter.nx + mx + d.x] == 0)
		fails += _check(tag + "fall river %d: length %d >= %d" % [f["river"], f["length"], WfStyle.FALL_MIN_VOX], int(f["length"]) >= WfStyle.FALL_MIN_VOX)
		# Mouth cell column row 0 of the sheet: topmost FALL voxel is flush with the mouth water top.
		var lat_mid: int = (int(f["lat_lo"]) + int(f["lat_hi"])) / 2
		var vx := lat_mid
		var vz := lat_mid
		if d.x != 0:
			vx = (mx + d.x) * cv + (0 if d.x > 0 else cv - 1)
		else:
			vz = (mz + d.y) * cv + (0 if d.y > 0 else cv - 1)
		var top := world.ground_height_at(vx, vz)
		var top_ok := world.get_voxel(vx, top - 1, vz) == OverworldVoxel.FALL
		var tops_match := false
		# The mouth cell's own lateral position may sit beside the trimmed sheet; compare against the mouth cell when it is covered.
		var m_lat := mx if d.x == 0 else mz
		if int(f["lat_lo"]) <= m_lat * cv + cv / 2 and m_lat * cv + cv / 2 < int(f["lat_hi"]):
			tops_match = top == surface_top
		else:
			tops_match = true
		fails += _check(tag + "fall river %d: sheet top voxel is FALL, flush with the river surface (top %d, surface %d)" % [f["river"], top, surface_top], top_ok and tops_match)
		# Sheet shows in the mesh: find its chunk, mesh it fast and slow, compare, count FALL-coloured faces.
		var chunk := Vector2i(vx / OverworldVoxel.CHUNK_SIZE, vz / OverworldVoxel.CHUNK_SIZE)
		var fast := VoxelChunkMesher.new()
		fast.cull_floor = true
		fast.face_color_fn = a.face_color
		var m_fast := fast.build(world, chunk.x, chunk.y)
		var slow := VoxelChunkMesher.new()
		slow.cull_floor = true
		slow.use_fast_path = false
		slow.face_color_fn = a.face_color
		slow.build(world, chunk.x, chunk.y)
		fails += _check(tag + "fall river %d: fast mesher == slow mesher (%d vs %d tris)" % [f["river"], fast.last_triangles, slow.last_triangles], fast.last_triangles == slow.last_triangles)
		fails += _check(tag + "fall river %d: fall chunk meshes %d tris in %.1f ms" % [f["river"], fast.last_triangles, fast.last_ms], fast.last_triangles > 0 and m_fast.get_surface_count() == 1)
		var colors: PackedColorArray = m_fast.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var tone_hits := 0
		var foam_hits := 0
		var side_cols := {}
		var foam_cols := {}
		for fc in 6:
			for c: Color in a._fall_tone[fc]:
				side_cols[c.to_rgba32()] = true   # mesh colours are stored as 8-bit
			for c: Color in a._foam_tone[fc]:
				foam_cols[c.to_rgba32()] = true
		for c in colors:
			if side_cols.has(c.to_rgba32()):
				tone_hits += 1
			if foam_cols.has(c.to_rgba32()):
				foam_hits += 1
		fails += _check(tag + "fall river %d: mesh has sheet colours (%d verts) and foam colours (%d verts)" % [f["river"], tone_hits, foam_hits], tone_hits > 0 and foam_hits > 0)
		# Colours: blue-ish, light.
		var c0: Color = a.face_color(vx, top - 1, vz, 2, OverworldVoxel.FALL)
		fails += _check(tag + "fall river %d: sheet colour is light blue" % f["river"], c0.b > c0.r and c0.b > 0.5)
		var c1: Color = a.face_color(vx, top - 1, vz, 0, OverworldVoxel.FALL)
		fails += _check(tag + "fall river %d: sheet top = river surface colour" % f["river"], c1 == a._water_top)
	# Slice + props.
	fails += _slice_checks(tag, ter, a)
	ter.free()
	return fails


func _slice_checks(tag: String, ter: Node, a: OverworldVoxelTerrain) -> int:
	var fails := 0
	var root := Node3D.new()
	root.name = "ViewRoot"
	get_root().add_child(root)
	var view := VoxelChunkView.new()
	view.mesher.cull_floor = true
	view.mesher.face_color_fn = a.face_color
	root.add_child(view)
	view.setup(a.world)
	for n in ["OverworldDecor", "MapFurniture", "PartyToken", "Marker_3", "Other"]:
		var c := Node3D.new()
		c.name = n
		root.add_child(c)
	var slice = SliceScript.new()
	slice.position = a.origin
	root.add_child(slice)
	slice.setup(view, a, root)
	fails += _check(tag + "slice default row %d inside land rows %d .. %d" % [slice.row, slice.row_min, slice.row_max], slice.row >= slice.row_min and slice.row <= slice.row_max)
	slice.set_enabled(true)
	fails += _check(tag + "slice cap built: %d quads in %.1f ms" % [slice.cap_quads, slice.cap_ms], slice.cap_quads > 0 and slice.get_node("SliceCap").visible)
	# Step 7c: the chunk material is always the animated ShaderMaterial; a clip shows as view.is_clipped() and the clip_z uniform.
	var any_clip := view.is_clipped()
	for c in view.get_children():
		var mi := c as MeshInstance3D
		if mi != null and mi.material_override is ShaderMaterial:
			any_clip = any_clip and float((mi.material_override as ShaderMaterial).get_shader_parameter("clip_z")) < 1.0e8
			break
	fails += _check(tag + "slice clips the chunk meshes", any_clip)
	var r0: int = slice.row
	slice.set_row(r0 + a.cell_vox)
	fails += _check(tag + "slice row moves one cell row (%d -> %d)" % [r0, slice.row], slice.row == mini(r0 + a.cell_vox, slice.row_max))
	slice.set_row(-5)
	fails += _check(tag + "slice row clamps to the land", slice.row == slice.row_min)
	slice.set_enabled(false)
	var any_plain := not view.is_clipped()
	for c in view.get_children():
		var mi := c as MeshInstance3D
		if mi != null and mi.material_override is ShaderMaterial:
			if float((mi.material_override as ShaderMaterial).get_shader_parameter("clip_z")) < 1.0e8:
				any_plain = false
	fails += _check(tag + "slice off restores the plain material, cap hidden", any_plain and not slice.get_node("SliceCap").visible)
	slice.set_props_visible(false)
	var hidden_ok := not (root.get_node("OverworldDecor") as Node3D).visible and not (root.get_node("MapFurniture") as Node3D).visible \
			and not (root.get_node("PartyToken") as Node3D).visible and not (root.get_node("Marker_3") as Node3D).visible \
			and (root.get_node("Other") as Node3D).visible
	fails += _check(tag + "props hidden (decor, mist, token, markers), other nodes kept", hidden_ok)
	slice.set_props_visible(true)
	fails += _check(tag + "props shown again", (root.get_node("OverworldDecor") as Node3D).visible and (root.get_node("Marker_3") as Node3D).visible)
	root.free()
	return fails


func _check(label: String, ok: bool) -> int:
	print(("ok   " if ok else "FAIL ") + label)
	return 0 if ok else 1
