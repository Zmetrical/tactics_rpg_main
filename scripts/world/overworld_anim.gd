extends RefCounted
## Step 7c: smoke for the overworld. No class_name (use preload). Pure logic except build_smoke(), which makes one node.
## Water shimmer, waterfall flow and foam flicker live in the chunk shader (shaders/overworld_voxel_anim.gdshader, VoxelChunkView): nothing to
## build here. Tunables: data/world/overworld_anim.gd.
##
## find_emitters(vox, entries, x0, z0) reads the stamped prefab voxels (OverworldStamp.vox: vx, vz, y, material) of the sites whose prefab is in
## Cfg.SMOKE_RULES and returns one Dictionary per smoke source: {kind CHIMNEY / FIRE, pos world top of the source voxel, entry id, prefab,
## vox Vector3i(vx, y, vz)}. Sorted by site id, then column. `entries` is any array of objects with id, prefab, box (Rect2i, voxel columns).
## build_smoke(emitters, seed) -> MultiMeshInstance3D: PUFFS_* cubes per emitter, one draw call in total.
## stamp_emitters(plan) / stamp_obstacles(plan) are the same for an OverworldStamp (null = none).
const Cfg = preload("res://data/world/overworld_anim.gd")

const STRIDE := 4                 # OverworldStamp.STRIDE
const CHIMNEY := 0
const FIRE := 1
const SHADER_PATH := "res://shaders/overworld_smoke.gdshader"
const KEY_MUL := 65536
const SIDES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


static func stamp_emitters(plan) -> Array[Dictionary]:
	var none: Array[Dictionary] = []
	if plan == null:
		return none
	var ids: Array = plan.entries.keys()
	ids.sort()
	var entries: Array = []
	for id in ids:
		entries.append(plan.entries[id])
	return find_emitters(plan.vox, entries, plan.x0, plan.z0)


## World rect (x, z) and top height of every stamped site and ruin: {rect: Rect2, top: float}. The mist floats above these.
static func stamp_obstacles(plan) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if plan == null:
		return out
	var vs := OverworldVoxel.VOXEL_SIZE
	var all: Array = plan.entries.values()
	all.append_array(plan.ruins)
	for e in all:
		var b: Rect2i = e.box
		if b.size.x <= 0 or b.size.y <= 0:
			continue
		out.append({
			"rect": Rect2(float(plan.x0) - 0.5 + float(b.position.x) * vs, float(plan.z0) - 0.5 + float(b.position.y) * vs, float(b.size.x) * vs, float(b.size.y) * vs),
			"top": float(e.floor_y + e.top) * vs,
		})
	return out


static func find_emitters(vox: PackedInt32Array, entries: Array, x0: int, z0: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var vs := OverworldVoxel.VOXEL_SIZE
	var owner := {}                       # column key -> entry index, only inside the box of a smoking prefab
	var cols: Array[Dictionary] = []      # per entry index: column key -> Dictionary(y -> material)
	var rules: Array[String] = []
	for i in entries.size():
		var e = entries[i]
		var rule: String = Cfg.SMOKE_RULES.get(e.prefab, "")
		rules.append(rule)
		cols.append({})
		if rule == "":
			continue
		var b: Rect2i = e.box
		for vx in range(b.position.x, b.end.x):
			for vz in range(b.position.y, b.end.y):
				owner[_key(vx, vz)] = i
	if owner.is_empty():
		return out
	for k in range(0, vox.size(), STRIDE):
		var key := _key(vox[k], vox[k + 1])
		if not owner.has(key):
			continue
		var c: Dictionary = cols[owner[key]]
		var col: Dictionary = c.get(key, {})
		col[vox[k + 2]] = vox[k + 3]
		c[key] = col
	for i in entries.size():
		if rules[i] == "":
			continue
		var e = entries[i]
		var c: Dictionary = cols[i]
		var keys: Array = c.keys()
		keys.sort()
		var found: Array[Dictionary] = []
		for key: int in keys:
			var col: Dictionary = c[key]
			var top := _top(col)
			var m: int = col[top]
			var hit := false
			if rules[i] == "chimney":
				hit = m == OverworldVoxel.STONE and _roof_beside(c, key, top)
			else:
				hit = m == OverworldVoxel.ROOF and _is_flame(c, col, key, top)
			if hit:
				found.append(_emitter(e, key, top, x0, z0, vs, CHIMNEY if rules[i] == "chimney" else FIRE))
		if rules[i] == "fire_centre" and found.size() > 1:
			var b: Rect2i = e.box
			var mid := Vector2(b.position) + Vector2(b.size) * 0.5
			var best := 0
			var best_d := INF
			for j in found.size():
				var v: Vector3i = found[j]["vox"]
				var d := (Vector2(float(v.x) + 0.5, float(v.z) + 0.5) - mid).length_squared()
				if d < best_d:
					best_d = d
					best = j
			var keep: Array[Dictionary] = [found[best]]
			found = keep
		if found.size() > Cfg.SMOKE_PER_ENTRY_MAX:
			found.resize(Cfg.SMOKE_PER_ENTRY_MAX)
		out.append_array(found)
	return out


## One MultiMeshInstance3D "Smoke": a voxel cube per puff, moved / grown / faded in shaders/overworld_smoke.gdshader. Node meta "smoke_stats":
## {emitters, chimneys, fires, puffs, draw_calls}. Empty emitters = a node with no instance (0 draw calls).
static func build_smoke(emitters: Array, p_seed: int) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.name = "Smoke"
	var vs := OverworldVoxel.VOXEL_SIZE
	var mesh := BoxMesh.new()
	mesh.size = Vector3(vs, vs, vs)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	var puffs := 0
	var chimneys := 0
	var fires := 0
	for e in emitters:
		if int(e["kind"]) == CHIMNEY:
			puffs += Cfg.PUFFS_CHIMNEY
			chimneys += 1
		else:
			puffs += Cfg.PUFFS_FIRE
			fires += 1
	mm.instance_count = puffs
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed ^ Cfg.SMOKE_SALT
	var i := 0
	for e in emitters:
		var kind := int(e["kind"])
		var n: int = Cfg.PUFFS_CHIMNEY if kind == CHIMNEY else Cfg.PUFFS_FIRE
		var shift := rng.randf()
		for j in n:
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, e["pos"]))
			var phase := fposmod((float(j) + rng.randf_range(-0.2, 0.2)) / float(n) + shift, 1.0)
			mm.set_instance_custom_data(i, Color(phase, rng.randf_range(0.85, 1.15), rng.randf_range(0.8, 1.2), float(kind)))
			i += 1
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = Cfg.SMOKE_RISE + Cfg.SMOKE_DRIFT + 2.0
	var sh := load(SHADER_PATH) as Shader
	if sh != null:
		var mat := ShaderMaterial.new()
		mat.shader = sh
		mat.set_shader_parameter("life", Cfg.SMOKE_LIFE)
		mat.set_shader_parameter("rise", Cfg.SMOKE_RISE)
		mat.set_shader_parameter("wind", Cfg.SMOKE_WIND.normalized())
		mat.set_shader_parameter("drift", Cfg.SMOKE_DRIFT)
		mat.set_shader_parameter("wobble", Cfg.SMOKE_WOBBLE)
		mat.set_shader_parameter("size_from", Cfg.SMOKE_SIZE_FROM)
		mat.set_shader_parameter("size_to", Cfg.SMOKE_SIZE_TO)
		mat.set_shader_parameter("alpha_max", Cfg.SMOKE_ALPHA)
		mat.set_shader_parameter("voxel", vs)
		mat.set_shader_parameter("chimney_from", Cfg.SMOKE_CHIMNEY_FROM)
		mat.set_shader_parameter("chimney_to", Cfg.SMOKE_CHIMNEY_TO)
		mat.set_shader_parameter("fire_ember", Cfg.SMOKE_FIRE_EMBER)
		mat.set_shader_parameter("fire_from", Cfg.SMOKE_FIRE_FROM)
		mat.set_shader_parameter("fire_to", Cfg.SMOKE_FIRE_TO)
		node.material_override = mat
	node.visible = Cfg.ENABLED
	node.set_meta("smoke_stats", {"emitters": emitters.size(), "chimneys": chimneys, "fires": fires, "puffs": puffs, "draw_calls": 1 if puffs > 0 else 0})
	return node


## One line per figure of the animation, for the printed report. `view` = VoxelChunkView (or null), `smoke` = the node of build_smoke (or null).
static func report_lines(view: Object, smoke: Node) -> PackedStringArray:
	var lines := PackedStringArray()
	if view != null and view.has_method("anim_stats"):
		var a: Dictionary = view.anim_stats()
		lines.append("water / waterfall / foam: %d animated vertices in %d of %d chunk meshes, shader only, 0 extra draw calls" % [a["verts"], a["chunks"], a["draw_calls"]])
	if smoke != null and smoke.has_meta("smoke_stats"):
		var s: Dictionary = smoke.get_meta("smoke_stats")
		lines.append("smoke: %d emitters (%d chimneys, %d fires), %d puffs, %d draw call" % [s["emitters"], s["chimneys"], s["fires"], s["puffs"], s["draw_calls"]])
	return lines


static func _key(vx: int, vz: int) -> int:
	return vx * KEY_MUL + vz


static func _top(col: Dictionary) -> int:
	var t := -1073741824
	for y: int in col:
		t = maxi(t, y)
	return t


@warning_ignore("integer_division")
static func _emitter(e, key: int, top: int, x0: int, z0: int, vs: float, kind: int) -> Dictionary:
	var vx := key / KEY_MUL
	var vz := key % KEY_MUL
	return {
		"kind": kind,
		"pos": Vector3(float(x0) - 0.5 + (float(vx) + 0.5) * vs, float(top + 1) * vs, float(z0) - 0.5 + (float(vz) + 0.5) * vs),
		"entry": e.id,
		"prefab": e.prefab,
		"vox": Vector3i(vx, top, vz),
	}


## A ROOF voxel on a WOOD / STONE voxel, nothing beside it at its height.
static func _is_flame(c: Dictionary, col: Dictionary, key: int, top: int) -> bool:
	var below: int = col.get(top - 1, OverworldVoxel.AIR)
	if below != OverworldVoxel.WOOD and below != OverworldVoxel.STONE:
		return false
	for s in SIDES:
		var nc: Variant = c.get(key + s.x * KEY_MUL + s.y)
		if nc != null and (nc as Dictionary).has(top):
			return false
	return true


## true when a column beside this one ends in a ROOF voxel lower than `top`: the stone column is a chimney standing out of the roof.
static func _roof_beside(c: Dictionary, key: int, top: int) -> bool:
	for s in SIDES:
		var nc: Variant = c.get(key + s.x * KEY_MUL + s.y)
		if nc == null:
			continue
		var nt := _top(nc as Dictionary)
		if nt < top and int((nc as Dictionary)[nt]) == OverworldVoxel.ROOF:
			return true
	return false
