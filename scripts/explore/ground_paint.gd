extends Node3D
## Paints the ground of an exploration location (docs/set_dressing_rules.md 7): one flat quad on every tile top, coloured from the region's
## palette (data/run/explore_regions.gd LOOK) with soft patches, a road tone on the road cells and a blend at its edge. One MultiMesh, per
## instance colour. The tile blocks underneath get the region's earth colour for their sides. Look only: the Grid is untouched.
const Regions = preload("res://data/run/explore_regions.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")

const WATER_TOP := -0.12
const LIFT := 0.03    # clear of the block tops at any camera distance; highlights are lifted over it (see paint())


func paint(stage: Stage3D, grid, region: StringName, road_cells: Array, seed_value: int, mood := "noon", map_size := Vector2i.ZERO) -> void:
	var look: Dictionary = Regions.LOOK.get(region, Regions.LOOK[&"RIVER_VALLEY"])
	var road := {}
	for c: Vector2i in road_cells:
		road[c] = true
	var tones: Array = look["ground"]
	var cells: Array[Vector2i] = []
	for c: Vector2i in grid.heights.keys():
		if not grid.walls.has(c):
			cells.append(c)
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = cells.size()
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.09
	for i in cells.size():
		var c := cells[i]
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Stage3D.cell_to_world(c, grid.height_at(c)) + Vector3(0.0, LIFT, 0.0)))
		# Soft patches between the palette's tones, a little grain per tile.
		var n := clampf(noise.get_noise_2d(c.x, c.y) * 1.4 + 0.5, 0.0, 0.999)
		var f := n * float(tones.size() - 1)
		var a: Color = tones[int(f)]
		var b: Color = tones[mini(int(f) + 1, tones.size() - 1)]
		var col := a.lerp(b, f - floorf(f))
		var grain := float(absi(hash([seed_value, c.x, c.y])) % 100) / 100.0 - 0.5
		# Calm patches (rules 11): little grain, high ground a touch paler, low ground a touch darker.
		col = col.lightened(0.02 * grain) if grain > 0.0 else col.darkened(0.02 * -grain)
		col = col.lightened(0.03 * float(grid.height_at(c) - 1)) if grid.height_at(c) > 1 else col.darkened(0.05 * float(1 - grid.height_at(c)))
		if road.has(c):
			var edge := 0
			for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
				if not road.has(c + d):
					edge += 1
			col = (look["road"] as Color).lerp(col, 0.35 if edge > 0 else 0.0)
		mm.set_instance_color(i, col)
	var inst := MultiMeshInstance3D.new()
	inst.name = "Ground"
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)
	# The blocks' sides: the region's earth or stone.
	var side := StandardMaterial3D.new()
	side.albedo_color = look["side"]
	side.roughness = 1.0
	var lib: MeshLibrary = stage.terrain.mesh_library
	for id in lib.get_item_list():
		var mesh: Mesh = lib.get_item_mesh(id)
		for s in mesh.get_surface_count():
			mesh.surface_set_material(s, side)
	_paint_water(grid, look, map_size)
	_apply_light(stage, look, Regions.MOODS.get(mood, Regions.MOODS["noon"]))
	# Depth precision for the far camera of a big scene, so the paint never fights the block tops.
	stage.camera.near = 3.0


## Water: every cell of the scene without a tile, a solid column with its top just under the land, like resin poured into a model.
func _paint_water(grid, look: Dictionary, map_size: Vector2i) -> void:
	var cells: Array[Vector2i] = []
	for z in map_size.y:
		for x in map_size.x:
			if not grid.heights.has(Vector2i(x, z)):
				cells.append(Vector2i(x, z))
	if cells.is_empty():
		return
	var box := BoxMesh.new()
	box.size = Vector3(1.0, Stage3D.BASE_DEPTH, 1.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = look.get("water", Color("3f7186"))
	mat.roughness = 0.25
	mat.metallic_specular = 0.7
	box.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = box
	mm.instance_count = cells.size()
	for i in cells.size():
		var p := Stage3D.cell_to_world(cells[i], 0)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(p.x, WATER_TOP - Stage3D.BASE_DEPTH * 0.5, p.z)))
	var inst := MultiMeshInstance3D.new()
	inst.name = "Water"
	inst.multimesh = mm
	add_child(inst)


## Exploration light: the battle stage's fog would fade the models towards the sky at this camera distance.
func _apply_light(stage: Stage3D, look: Dictionary, m: Dictionary) -> void:
	var we := stage.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we != null:
		var env := we.environment
		# Stone must stay stone: a region can take its mood's colour only partly.
		var strength := float(look.get("mood_strength", 1.0))
		env.background_color = (look["sky"] as Color).lerp(m["sky"], float(m["mix"]) * strength)
		env.fog_enabled = false
		env.ambient_light_color = (look["ambient"] as Color).lerp(m["ambient"], float(m["mix"]) * strength)
		env.ambient_light_energy = float(look.get("ambient_energy", 0.55))
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		env.adjustment_saturation = 1.0
		env.adjustment_contrast = 1.08
	var sun := stage.get_node_or_null("Sun") as DirectionalLight3D
	if sun != null:
		sun.light_color = (look["sun"] as Color).lerp(m["sun"], 0.8 * float(look.get("mood_strength", 1.0)))
		sun.light_energy = float(look["sun_energy"]) * float(m["energy"])
		sun.rotation_degrees = m["angle"]
