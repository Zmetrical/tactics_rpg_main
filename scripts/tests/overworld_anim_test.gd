extends SceneTree
## godot --headless -s res://scripts/tests/overworld_anim_test.gd [-- <seed> <seed> ...]
## Step 7c. Pure checks first (no map):
##  - the mesher tags WATER / FALL / FOAM faces in UV.x (1 / 2 / 3), pads the rest with 0, and leaves a chunk without them with no UV array;
##    triangle counts and colours do not depend on the tag;
##  - both shader files load and carry the parameters the code sets; VoxelChunkView uses one ShaderMaterial for every chunk, set_animated()
##    moves anim_on, set_clip_z() / clear_clip() move clip_z, anim_stats() counts the tagged chunks;
##  - smoke sources found in all 8 variants (4 turns x mirror) of every prefab: villages have a chimney and no fire, campfire / braziers / camp
##    have fires, a shrine has exactly one flame, prefabs outside Cfg.SMOKE_RULES none; emitters sit on top of the source voxel;
##  - build_smoke: instance count = puffs, custom data in range, same seed = same data, no emitter = no instance.
## Then per seed (5 by default): terrain -> sites -> paths -> stamp plan like run_map_view, and
##  - every emitter lies inside the box of its site on a stamped voxel of the right material, every village has a chimney (when its prefab has
##    one), build twice = same emitters; counts printed;
##  - mist built with the prefab boxes: every cloud track has ground relief <= MIST_MAX_RELIEF, lies over land, and a cloud over a prefab floats above its top.
## Written, NOT run in the authoring sandbox (no Godot).
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const BridgesScript = preload("res://scripts/world/overworld_bridges.gd")
const StampScript = preload("res://scripts/world/overworld_stamp.gd")
const DecorScript = preload("res://scripts/world/overworld_decor.gd")
const PrefabScript = preload("res://scripts/world/overworld_prefab.gd")
const Anim = preload("res://scripts/world/overworld_anim.gd")
const Furniture = preload("res://scripts/world/map_furniture.gd")
const Cfg = preload("res://data/world/overworld_anim.gd")


class FakeEntry extends RefCounted:
	var id := 0
	var prefab := ""
	var box := Rect2i()


func _init() -> void:
	var seeds: Array[int] = [12345, 777, 1, 42, 2]
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		seeds.clear()
		for a in args:
			if a.is_valid_int():
				seeds.append(int(a))
	var fails := 0
	fails += _mesher_checks()
	fails += _shader_checks()
	fails += _view_checks()
	fails += _prefab_checks()
	fails += _smoke_checks()
	for sd in seeds:
		fails += _seed_checks(sd)
	print("FAILS: ", fails)
	quit(1 if fails > 0 else 0)


func _check(label: String, ok: bool) -> int:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	return 0 if ok else 1


# --- mesher ------------------------------------------------------------------------------------------------------------------

func _mesher_checks() -> int:
	var fails := 0
	var keys := PackedStringArray(OverworldVoxel.MATERIAL_KEYS)
	var mesher := VoxelChunkMesher.new()
	fails += _check("anim_kind: WATER 1, FALL 2, FOAM 3, GRASS / ROAD / ROOF 0", VoxelChunkMesher.anim_kind(OverworldVoxel.WATER) == 1.0 \
			and VoxelChunkMesher.anim_kind(OverworldVoxel.FALL) == 2.0 and VoxelChunkMesher.anim_kind(OverworldVoxel.FOAM) == 3.0 \
			and VoxelChunkMesher.anim_kind(OverworldVoxel.GRASS) == 0.0 and VoxelChunkMesher.anim_kind(OverworldVoxel.ROAD) == 0.0 \
			and VoxelChunkMesher.anim_kind(OverworldVoxel.ROOF) == 0.0)

	# A chunk of grass only: no UV array.
	var plain := VoxelWorld.new(8, 8, 8, keys)
	plain.set_column(2, 2, PackedInt32Array([OverworldVoxel.GRASS, 2]))
	var m_plain := mesher.build(plain, 0, 0)
	var arr_plain := m_plain.surface_get_arrays(0)
	fails += _check("no animated voxel: no UV array", arr_plain[Mesh.ARRAY_TEX_UV] == null or (arr_plain[Mesh.ARRAY_TEX_UV] as PackedVector2Array).is_empty())
	var tris_plain := mesher.last_triangles

	# Water on top of grass, a FALL sheet and FOAM beside it.
	var w := VoxelWorld.new(8, 8, 8, keys)
	w.set_column(2, 2, PackedInt32Array([OverworldVoxel.GRASS, 2, OverworldVoxel.WATER, 1]))
	w.set_column(5, 5, PackedInt32Array([OverworldVoxel.FALL, 2]))
	w.set_column(6, 5, PackedInt32Array([OverworldVoxel.FOAM, 1]))
	w.set_column(5, 2, PackedInt32Array([OverworldVoxel.GRASS, 1]))
	var m := mesher.build(w, 0, 0)
	var arr := m.surface_get_arrays(0)
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	fails += _check("animated chunk: UV array as long as the vertex array (%d / %d)" % [uv.size(), verts.size()], uv.size() == verts.size() and verts.size() > 0)
	var seen := {0.0: 0, 1.0: 0, 2.0: 0, 3.0: 0}
	for i in verts.size():
		seen[uv[i].x] = int(seen.get(uv[i].x, 0)) + 1
	fails += _check("tags present: water %d, fall %d, foam %d, other %d vertices" % [seen[1.0], seen[2.0], seen[3.0], seen[0.0]], seen[1.0] > 0 and seen[2.0] > 0 and seen[3.0] > 0 and seen[0.0] > 0)
	fails += _check("every tagged face has four equal tags", _quads_equal(uv))
	# Same shape without tags: swap the animated materials for plain ones and compare triangles and colours.
	var w2 := VoxelWorld.new(8, 8, 8, keys)
	w2.set_column(2, 2, PackedInt32Array([OverworldVoxel.GRASS, 2, OverworldVoxel.GRASS, 1]))
	w2.set_column(5, 5, PackedInt32Array([OverworldVoxel.GRASS, 2]))
	w2.set_column(6, 5, PackedInt32Array([OverworldVoxel.GRASS, 1]))
	w2.set_column(5, 2, PackedInt32Array([OverworldVoxel.GRASS, 1]))
	# One quad per voxel face on both sides: greedy merges plain faces but never animated ones, so it would count them differently.
	var per_face := VoxelChunkMesher.new()
	per_face.greedy = false
	var m2 := per_face.build(w2, 0, 0)
	var tris_a: int = (per_face.build(w, 0, 0).surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	var tris_b: int = (m2.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	fails += _check("tags do not change the geometry (%d vs %d triangles)" % [tris_a, tris_b], tris_a == tris_b)
	# 2-voxel grass column: top + bottom + 8 side faces; greedy merges each side pair into one quad (6 quads).
	fails += _check("plain chunk keeps its triangles (%d)" % tris_plain, tris_plain == (12 if mesher.greedy else 20))
	# Slow path (an edit exists) gives the same tags.
	w.set_voxel(0, 0, 0, OverworldVoxel.GRASS)
	var ms := VoxelChunkMesher.new().build(w, 0, 0)
	var uv_s: Variant = ms.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	fails += _check("slow path (edited world) tags faces too", uv_s != null and (uv_s as PackedVector2Array).size() == ms.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size())
	return fails


func _quads_equal(uv: PackedVector2Array) -> bool:
	for i in range(0, uv.size(), 4):
		if uv[i] != uv[i + 1] or uv[i] != uv[i + 2] or uv[i] != uv[i + 3]:
			return false
	return true


# --- shaders and chunk view --------------------------------------------------------------------------------------------------

func _shader_checks() -> int:
	var fails := 0
	var vox := load("res://shaders/overworld_voxel_anim.gdshader") as Shader
	var smoke := load("res://shaders/overworld_smoke.gdshader") as Shader
	fails += _check("chunk shader loads", vox != null)
	fails += _check("smoke shader loads", smoke != null)
	if vox != null:
		var names: Array = []
		for u in vox.get_shader_uniform_list():
			names.append(u["name"])
		var need := ["clip_z", "anim_on", "voxel", "wave_speed", "wave_amp", "sparkle_rate", "sparkle_density", "sparkle_mix", "fall_speed", "fall_period", "fall_duty", "fall_amp", "foam_rate", "foam_dip"]
		var missing := []
		for n in need:
			if not names.has(n):
				missing.append(n)
		fails += _check("chunk shader has every uniform VoxelChunkView sets (missing %s)" % [missing], missing.is_empty())
	if smoke != null:
		var names2: Array = []
		for u in smoke.get_shader_uniform_list():
			names2.append(u["name"])
		var need2 := ["life", "rise", "wind", "drift", "wobble", "size_from", "size_to", "alpha_max", "voxel", "chimney_from", "chimney_to", "fire_ember", "fire_from", "fire_to"]
		var missing2 := []
		for n in need2:
			if not names2.has(n):
				missing2.append(n)
		fails += _check("smoke shader has every uniform build_smoke sets (missing %s)" % [missing2], missing2.is_empty())
	return fails


func _view_checks() -> int:
	var fails := 0
	var keys := PackedStringArray(OverworldVoxel.MATERIAL_KEYS)
	var w := VoxelWorld.new(36, 20, 16, keys)
	for x in 36:
		for z in 20:
			w.set_column(x, z, PackedInt32Array([OverworldVoxel.GRASS, 2]))
	w.set_column(3, 3, PackedInt32Array([OverworldVoxel.GRASS, 1, OverworldVoxel.WATER, 1]))   # chunk (0, 0) only
	var root := Node3D.new()
	get_root().add_child(root)
	var view := VoxelChunkView.new()
	root.add_child(view)
	view.setup(w)
	var mats := {}
	var n := 0
	for c in view.get_children():
		var mi := c as MeshInstance3D
		if mi != null and mi.name.begins_with("Chunk_"):
			n += 1
			mats[mi.material_override] = true
	fails += _check("one ShaderMaterial shared by all %d chunks" % n, n == 6 and mats.size() == 1 and mats.keys()[0] is ShaderMaterial)
	var mat := mats.keys()[0] as ShaderMaterial
	fails += _check("animation starts as in Cfg.ENABLED", (float(mat.get_shader_parameter("anim_on")) > 0.5) == Cfg.ENABLED)
	view.set_animated(false)
	fails += _check("set_animated(false) freezes the shader", float(mat.get_shader_parameter("anim_on")) < 0.5 and not view.animated)
	view.set_animated(true)
	fails += _check("set_animated(true) runs it", float(mat.get_shader_parameter("anim_on")) > 0.5)
	view.set_clip_z(1.5)
	fails += _check("set_clip_z sets clip_z and is_clipped", view.is_clipped() and is_equal_approx(float(mat.get_shader_parameter("clip_z")), 1.5))
	view.clear_clip()
	fails += _check("clear_clip restores it", not view.is_clipped() and float(mat.get_shader_parameter("clip_z")) > 1.0e8)
	var st := view.anim_stats()
	fails += _check("anim_stats: 1 of %d chunks animated, %d tagged vertices" % [st["draw_calls"], st["verts"]], st["chunks"] == 1 and st["verts"] > 0 and st["draw_calls"] == 6)
	root.free()
	return fails


# --- smoke sources in the prefabs --------------------------------------------------------------------------------------------

func _prefab_checks() -> int:
	var fails := 0
	var prefabs := PrefabScript.load_dir()
	fails += _check("prefabs loaded (%d)" % prefabs.size(), prefabs.size() > 0)
	var vs := OverworldVoxel.VOXEL_SIZE
	var village_chimneys := 0
	for name in prefabs:
		var base = prefabs[name]
		var rule: String = Cfg.SMOKE_RULES.get(name, "")
		var counts := {}
		for v in base.all_variants():
			var list: PackedInt32Array = v.voxel_list(2, 3, 10)
			var e := FakeEntry.new()
			e.id = 1
			e.prefab = name
			e.box = v.footprint_rect(2, 3)
			var found := Anim.find_emitters(list, [e], 100, 200)
			var ch := 0
			var fi := 0
			for em in found:
				if int(em["kind"]) == Anim.CHIMNEY:
					ch += 1
				else:
					fi += 1
				# The emitter sits on top of its voxel, in world space.
				var vv: Vector3i = em["vox"]
				var p: Vector3 = em["pos"]
				var want := Vector3(100.0 - 0.5 + (float(vv.x) + 0.5) * vs, float(vv.y + 1) * vs, 200.0 - 0.5 + (float(vv.z) + 0.5) * vs)
				if not p.is_equal_approx(want):
					fails += _check("%s: emitter position %s = %s" % [name, p, want], false)
			counts[Vector2i(ch, fi)] = true
			if rule == "chimney":
				village_chimneys += ch
		var summary := ""
		for k in counts:
			summary += " (chimneys %d, fires %d)" % [k.x, k.y]
		print("   %-16s rule %-12s variants give%s" % [name, rule if rule != "" else "-", summary])
		if rule == "":
			fails += _check("%s: no rule, no smoke" % name, counts.size() == 1 and counts.has(Vector2i(0, 0)))
		elif rule == "chimney":
			fails += _check("%s: chimney rule, same count in all variants, no fire" % name, counts.size() == 1 and (counts.keys()[0] as Vector2i).y == 0)
		elif rule == "fire":
			fails += _check("%s: fire rule, same count in all variants, at least one flame, no chimney" % name, counts.size() == 1 and (counts.keys()[0] as Vector2i).y >= 1 and (counts.keys()[0] as Vector2i).x == 0)
		elif rule == "fire_centre":
			fails += _check("%s: shrine has exactly one flame in all variants" % name, counts.size() == 1 and counts.has(Vector2i(0, 1)))
	fails += _check("villages have chimneys in the prefab data (%d over all variants)" % village_chimneys, village_chimneys > 0)
	return fails


# --- smoke node ---------------------------------------------------------------------------------------------------------------

func _smoke_checks() -> int:
	var fails := 0
	var em: Array[Dictionary] = [
		{"kind": Anim.CHIMNEY, "pos": Vector3(1, 2, 3), "entry": 1, "prefab": "village_a", "vox": Vector3i(0, 0, 0)},
		{"kind": Anim.FIRE, "pos": Vector3(4, 2, 3), "entry": 2, "prefab": "battle_campfire", "vox": Vector3i(1, 0, 1)},
	]
	var a := Anim.build_smoke(em, 99)
	var b := Anim.build_smoke(em, 99)
	var c := Anim.build_smoke(em, 100)
	var want: int = Cfg.PUFFS_CHIMNEY + Cfg.PUFFS_FIRE
	fails += _check("instance count = puffs (%d)" % want, a.multimesh.instance_count == want and a.get_meta("smoke_stats")["puffs"] == want)
	fails += _check("one draw call, shader material set", a.get_meta("smoke_stats")["draw_calls"] == 1 and a.material_override is ShaderMaterial)
	var same := true
	var diff := false
	var range_ok := true
	for i in want:
		var da := a.multimesh.get_instance_custom_data(i)
		if da != b.multimesh.get_instance_custom_data(i):
			same = false
		if da != c.multimesh.get_instance_custom_data(i):
			diff = true
		if da.r < 0.0 or da.r >= 1.0 or da.g < 0.8 or da.g > 1.2 or da.b < 0.7 or da.b > 1.3 or (da.a != 0.0 and da.a != 1.0):
			range_ok = false
	fails += _check("custom data: phase in [0, 1), speed / size factors in range, kind 0 or 1", range_ok)
	fails += _check("same seed = same data, other seed = other data", same and diff)
	var kinds_ok := true
	for i in want:
		var kd := a.multimesh.get_instance_custom_data(i).a
		if (i < Cfg.PUFFS_CHIMNEY and kd != 0.0) or (i >= Cfg.PUFFS_CHIMNEY and kd != 1.0):
			kinds_ok = false
	fails += _check("chimney puffs are kind 0, fire puffs kind 1", kinds_ok)
	var none := Anim.build_smoke([], 1)
	fails += _check("no emitter: no instance, 0 draw calls", none.multimesh.instance_count == 0 and none.get_meta("smoke_stats")["draw_calls"] == 0)
	fails += _check("report lines name the smoke", Anim.report_lines(null, a).size() == 1)
	a.free()
	b.free()
	c.free()
	none.free()
	return fails


# --- whole map ----------------------------------------------------------------------------------------------------------------

## One full placement up to the stamp plan, like run_map_view.
func _place(map, lay, sd: int) -> Dictionary:
	var ter = Terrain.build(lay, sd)
	var ledges := OverworldVoxelTerrain.ledge_cells(ter)
	var nx: int = ter.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * nx + ix] == 1
	var sites = SitesScript.build(ter, map, sd, ledge_fn)
	var rooms := {}
	for id in sites.sites:
		rooms[id] = sites.sites[id].rect
	var placed = Layout.build_from_rooms(map, rooms)
	FlatScript.apply(ter, sites, sd)
	var paths = PathsScript.route(ter, map, placed, sd)
	paths.apply_to(placed)
	var vox = PathVoxScript.build(ter, paths, placed)
	ter.set_meta("path_plan", vox)
	var bplan = BridgesScript.build(ter, paths, vox)
	ter.set_meta("bridge_plan", bplan)
	var stamp = StampScript.build(ter, sites, paths, vox, sd)
	ter.set_meta("stamp_plan", stamp)
	return {"ter": ter, "placed": placed, "stamp": stamp}


func _seed_checks(sd: int) -> int:
	var fails := 0
	var tag := "seed %d: " % sd
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var map = MapGen.generate(rng)
	var lay = Layout.build(map, sd)
	var a := _place(map, lay, sd)
	var ter = a["ter"]
	var stamp = a["stamp"]
	var placed = a["placed"]
	var em := Anim.stamp_emitters(stamp)
	var em2 := Anim.stamp_emitters(stamp)
	var chimneys := 0
	var fires := 0
	var inside := true
	var on_voxel := true
	var by_key := {}
	for k in range(0, stamp.vox.size(), StampScript.STRIDE):
		by_key[Vector3i(stamp.vox[k], stamp.vox[k + 2], stamp.vox[k + 1])] = stamp.vox[k + 3]
	for e in em:
		var v: Vector3i = e["vox"]
		var entry = stamp.entries[e["entry"]]
		if not (entry.box as Rect2i).has_point(Vector2i(v.x, v.z)):
			inside = false
		var m: int = by_key.get(v, -1)
		if int(e["kind"]) == Anim.CHIMNEY:
			chimneys += 1
			on_voxel = on_voxel and m == OverworldVoxel.STONE
		else:
			fires += 1
			on_voxel = on_voxel and m == OverworldVoxel.ROOF
	print("   %d emitters: %d chimneys, %d fires, %d sites" % [em.size(), chimneys, fires, stamp.entries.size()])
	fails += _check(tag + "every emitter inside its site box", inside)
	fails += _check(tag + "every emitter on a stamped STONE (chimney) / ROOF (flame) voxel", on_voxel)
	fails += _check(tag + "same plan = same emitters", em == em2)
	var villages := 0
	var villages_smoking := 0
	var smoking := {}
	for e in em:
		smoking[e["entry"]] = true
	for id in stamp.entries:
		var ent = stamp.entries[id]
		if String(ent.prefab).begins_with("village_"):
			villages += 1
			if smoking.has(id):
				villages_smoking += 1
	fails += _check(tag + "every village has a chimney (%d / %d)" % [villages_smoking, villages], villages_smoking == villages)

	# Obstacles and mist.
	var obstacles := Anim.stamp_obstacles(stamp)
	fails += _check(tag + "one obstacle per site and ruin (%d)" % obstacles.size(), obstacles.size() == stamp.entries.size() + stamp.ruins.size())
	var fn: Callable = DecorScript.height_fn_from_terrain(ter)
	var lo := Vector2i(ter.nx, ter.nz)
	var hi := Vector2i(-1, -1)
	for iz in ter.nz:
		for ix in ter.nx:
			if ter.land[iz * ter.nx + ix] == 1:
				lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
				hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
	var smin := Vector3(float(ter.x0 + lo.x) - 0.5, 0.0, float(ter.z0 + lo.y) - 0.5)
	var smax := Vector3(float(ter.x0 + hi.x) + 0.5, 0.0, float(ter.z0 + hi.y) + 0.5)
	var furn := Furniture.new()
	get_root().add_child(furn)
	furn.build_mist(placed, [], smin, smax, fn, sd, Callable(ter, "is_land"), obstacles)
	var relief_ok := true
	var above_ok := true
	var land_ok := true
	for cl in furn._clouds:
		var home: Vector2 = cl["home"]
		if furn._relief(home) > Cfg.MIST_MAX_RELIEF + 0.0001:
			relief_ok = false
		if not furn._over_land(home):
			land_ok = false
		var s: Sprite3D = cl["sprite"]
		var p2 := Vector2(s.position.x, s.position.z)
		var disc := Rect2(p2 - Vector2(furn._radius, furn._radius) * 0.7, Vector2(furn._radius, furn._radius) * 1.4)
		for o in obstacles:
			if disc.intersects(o["rect"] as Rect2) and s.position.y - furn._half_height < float(o["top"]) + Cfg.MIST_OBSTACLE_CLEAR - 0.0001 - Furniture.MIST_BOTTOM:
				above_ok = false
	fails += _check(tag + "%d clouds, every track relief <= %.1f" % [furn._clouds.size(), Cfg.MIST_MAX_RELIEF], relief_ok)
	fails += _check(tag + "every cloud track over land", land_ok)
	fails += _check(tag + "a cloud over a prefab floats above its top", above_ok)
	furn.queue_free()
	ter.free()
	return fails
