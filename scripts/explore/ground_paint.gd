extends Node3D
## Paints the ground of an exploration location (docs/exploration/set_dressing_rules.md 7): one flat quad on every tile top, coloured from the region's
## palette (data/run/explore_regions.gd LOOK) with soft patches, a road tone on the road cells and a blend at its edge. One MultiMesh, per
## instance colour. The tile blocks underneath get the region's earth colour for their sides. Look only: the Grid is untouched.
const KitGround = preload("res://scripts/explore/kit_ground.gd")
const KitProps = preload("res://scripts/explore/kit_props.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")

const WATER_TOP := -0.12
const LIFT := 0.03    # clear of the block tops at any camera distance; highlights are lifted over it (see paint())
const TUFTS_SHADER := preload("res://shaders/ground_tufts.gdshader")
# Watercolor look: the filter reads a material from its hue, so the ground is painted on a known one, flat, on one step. Each region's tone picks
# a family; the road sits one step paler. Colours are sRGB, as ground_tufts.gdshader reads them.
const WASH_GRASS := Color("98d556")
const WASH_TAN := Color("baa666")
const WASH_STONE := Color("a09d90")
const WASH_ROAD_TAN := Color("f5e6a0")
const WASH_ROAD_STONE := Color("e0dccb")
const WASH_SIDE_EARTH := Color("6b5644")
const WASH_SIDE_STONE := Color("828278")
# Sun strength times the sine of its height: the ground stays on its step at any time of day.
const WASH_SUN_ON_GROUND := 0.87
# A low sun lays long shadows over the whole scene: the sun never sinks below this.
const WASH_SUN_MIN_HEIGHT := 50.0
# The dither around a prop's base (dither_props).
const SyntyProp = preload("res://scripts/explore/synty_prop.gd")
const PROP_MASK_PX := 16         # mask texels per tile
const PROP_DITHER_REACH := 0.22  # tiles the dither spreads from the model
const PROP_BASE_HEIGHT := 0.06   # tiles above the ground where the model's outline is cut

static var _base_outlines := {}  # "mesh id|transform" -> the mesh's outline on the ground: pairs of points, in prop space
var _wash: ShaderMaterial = null


func paint(stage: Stage3D, grid, region: StringName, road_cells: Array, seed_value: int, mood := "noon", map_size := Vector2i.ZERO) -> void:
	var look: Dictionary = Regions.LOOK.get(region, Regions.LOOK[&"RIVER_VALLEY"])
	var road := {}
	for c: Vector2i in road_cells:
		road[c] = true
	var tones: Array = look["ground"]
	var cells: Array[Vector2i] = []
	for c: Vector2i in grid.heights.keys():
		if grid.bare.has(c):
			continue
		if not grid.walls.has(c):
			cells.append(c)
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	quad.material = mat
	if Stage3D.WATERCOLOR:
		var wash := ShaderMaterial.new()
		wash.shader = TUFTS_SHADER
		wash.set_shader_parameter("ground_color", _wash_tone(tones[0], false))
		wash.set_shader_parameter("road_color", _wash_tone(tones[0], true))
		wash.set_shader_parameter("virtual_height", Stage3D.PS1_HEIGHT)
		quad.material = wash
		_wash = wash
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = Stage3D.WATERCOLOR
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
		if Stage3D.WATERCOLOR:
			col = _wash_tone(tones[0], road.has(c))
			if grid.surface.has(c) and not road.has(c):
				col = {"grass": WASH_GRASS, "dry": WASH_TAN, "stone": WASH_STONE}[grid.surface[c]]
			mm.set_instance_custom_data(i, _bleed_sides(grid, road, c))
		mm.set_instance_color(i, col)
	var inst := MultiMeshInstance3D.new()
	inst.name = "Ground"
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)
	# The blocks' sides: the region's earth or stone.
	var side := StandardMaterial3D.new()
	side.albedo_color = _wash_side(look["side"]) if Stage3D.WATERCOLOR else look["side"]
	side.roughness = 1.0
	if Stage3D.WATERCOLOR:   # the same shade facing any way (kit_ground.gd does this for the pack's cliffs)
		side.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		side.albedo_color = side.albedo_color * KitGround.SIDE_LIGHT
		side.albedo_color.a = 1.0
	var lib: MeshLibrary = stage.terrain.mesh_library
	for id in lib.get_item_list():
		var mesh: Mesh = lib.get_item_mesh(id)
		for s in mesh.get_surface_count():
			mesh.surface_set_material(s, side)
	_paint_water(grid, look, map_size)
	if Stage3D.WATERCOLOR and KitProps.enabled:
		KitGround.apply(stage, grid, _wash, road_cells, WASH_GRASS, WASH_STONE, WASH_SIDE_STONE, WASH_TAN)
	_apply_light(stage, look, Regions.MOODS.get(mood, Regions.MOODS["noon"]))
	# Depth precision for the far camera of a big scene, so the paint never fights the block tops.
	stage.camera.near = 3.0


## Bakes the mask for the dither around each prop's base (ground_tufts.gdshader). Call once every prop of the location is in the tree.
func dither_props(stage: Stage3D, grid, map_size: Vector2i) -> void:
	await dither_props_spread(stage.active_room, grid, map_size, 0)

## The same, for the props under `root` only (this room: another may stand beside it). `per_frame` > 0 stamps that many props
## a frame (a room built ahead while the party walks must not stall a frame); 0 does them all at once.
func dither_props_spread(root: Node3D, grid, map_size: Vector2i, per_frame: int) -> void:
	if _wash == null or map_size.x <= 0 or map_size.y <= 0:
		return
	var mask := PackedByteArray()
	mask.resize(map_size.x * PROP_MASK_PX * map_size.y * PROP_MASK_PX)
	mask.fill(0)
	var done := 0
	for n in root.find_children("*", "Node3D", true, false):
		if n is SyntyProp:
			for mi: MeshInstance3D in (n as Node3D).find_children("*", "MeshInstance3D", true, false):
				if mi.layers != Stage3D.MASK_LAYER_BIT and _drawn(mi, n):   # not the ink pass's copies, nor a hidden model
					_stamp_base(n as Node3D, mi as MeshInstance3D, grid, mask, map_size)
			done += 1
			if per_frame > 0 and done % per_frame == 0:
				await get_tree().process_frame
				if not is_instance_valid(root):
					return
	var img := Image.create_from_data(map_size.x * PROP_MASK_PX, map_size.y * PROP_MASK_PX, false, Image.FORMAT_R8, mask)
	_wash.set_shader_parameter("prop_mask", ImageTexture.create_from_image(img))
	_wash.set_shader_parameter("prop_mask_tiles", Vector2(map_size))


## Shown, up to its prop (a room built ahead is hidden as a whole, so is_visible_in_tree would say no to all of it).
static func _drawn(mi: Node3D, prop: Node) -> bool:
	var at: Node = mi
	while at != null and at != prop:
		if at is Node3D and not (at as Node3D).visible:
			return false
		at = at.get_parent()
	return true


## One mesh's outline on the ground into the mask.
func _stamp_base(prop: Node3D, mi: MeshInstance3D, grid, mask: PackedByteArray, map_size: Vector2i) -> void:
	if mi.mesh == null:
		return
	var outline := _base_outline(mi.mesh, prop.global_transform.affine_inverse() * mi.global_transform)
	var ground_y := prop.global_position.y
	for i in range(0, outline.size(), 2):
		var a := prop.global_transform * Vector3(outline[i].x, 0.0, outline[i].y)
		var b := prop.global_transform * Vector3(outline[i + 1].x, 0.0, outline[i + 1].y)
		_stamp_segment(Vector2(a.x, a.z), Vector2(b.x, b.z), ground_y, grid, mask, map_size)


## One piece of outline: 1 on the line, falling to 0 at the end of the reach. Only on tiles at the prop's own height: a ledge has its own edge.
func _stamp_segment(a: Vector2, b: Vector2, ground_y: float, grid, mask: PackedByteArray, map_size: Vector2i) -> void:
	var lo := a.min(b) - Vector2.ONE * PROP_DITHER_REACH
	var hi := a.max(b) + Vector2.ONE * PROP_DITHER_REACH
	var w_px := map_size.x * PROP_MASK_PX
	var h_px := map_size.y * PROP_MASK_PX
	for y in range(maxi(floori((lo.y + 0.5) * PROP_MASK_PX), 0), mini(ceili((hi.y + 0.5) * PROP_MASK_PX), h_px)):
		for x in range(maxi(floori((lo.x + 0.5) * PROP_MASK_PX), 0), mini(ceili((hi.x + 0.5) * PROP_MASK_PX), w_px)):
			var p := Vector2((x + 0.5) / PROP_MASK_PX - 0.5, (y + 0.5) / PROP_MASK_PX - 0.5)
			var value := int((1.0 - p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) / PROP_DITHER_REACH) * 255.0)
			var i := y * w_px + x
			if value <= mask[i]:
				continue
			var cell := Vector2i(roundi(p.x), roundi(p.y))
			if grid.heights.has(cell) and absf(Stage3D.cell_to_world(cell, grid.height_at(cell)).y - ground_y) <= Stage3D.STEP * 0.5:
				mask[i] = value


## Where a mesh meets the ground: its triangles cut at PROP_BASE_HEIGHT, as pairs of points in prop space. Empty when it does not reach the ground.
## Most props repeat a model, so each is read once.
func _base_outline(mesh: Mesh, to_prop: Transform3D) -> PackedVector2Array:
	var key := "%d|%s" % [mesh.get_instance_id(), to_prop]
	if _base_outlines.has(key):
		return _base_outlines[key]
	var outline := PackedVector2Array()
	var faces := mesh.get_faces()
	for i in range(0, faces.size() - 2, 3):
		var tri: Array[Vector3] = [to_prop * faces[i], to_prop * faces[i + 1], to_prop * faces[i + 2]]
		var cut := PackedVector2Array()
		for k in 3:
			var p := tri[k]
			var q := tri[(k + 1) % 3]
			if (p.y - PROP_BASE_HEIGHT) * (q.y - PROP_BASE_HEIGHT) < 0.0:
				var at := p.lerp(q, (PROP_BASE_HEIGHT - p.y) / (q.y - p.y))
				cut.append(Vector2(at.x, at.z))
		if cut.size() == 2:
			outline.append_array(cut)
	_base_outlines[key] = outline
	return outline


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
	if Stage3D.WATERCOLOR:
		if we != null:
			we.environment.background_color = Stage3D.BACKDROP
			we.environment.adjustment_enabled = false
		if sun != null:
			var height := maxf(-float(m["angle"].x), WASH_SUN_MIN_HEIGHT)
			sun.rotation_degrees.x = -height
			sun.light_color = Stage3D.WATERCOLOR_LIGHT
			sun.light_energy = WASH_SUN_ON_GROUND / sin(deg_to_rad(height))
		if we != null:
			we.environment.ambient_light_color = Stage3D.WATERCOLOR_LIGHT
			we.environment.ambient_light_energy = Stage3D.WATERCOLOR_AMBIENT_ENERGY


## The blocks' sides: the region's earth or stone family, at a brightness in the middle of a step, so a flat face never sits on a dither threshold.
func _wash_side(tone: Color) -> Color:
	return WASH_SIDE_STONE if maxf(tone.r, maxf(tone.g, tone.b)) - minf(tone.r, minf(tone.g, tone.b)) < 0.08 else WASH_SIDE_EARTH


## Which sides of a tile (north, east, south, west as r, g, b, a) touch the other colour at the same height. A ledge has its own edge and no blend.
func _bleed_sides(grid, road: Dictionary, c: Vector2i) -> Color:
	var sides: Array[float] = []
	for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
		var n: Vector2i = c + d
		var open: bool = grid.heights.has(n) and not grid.walls.has(n) and grid.height_at(n) == grid.height_at(c)
		sides.append(1.0 if open and road.has(n) != road.has(c) else 0.0)
	return Color(sides[0], sides[1], sides[2], sides[3])


## The flat colour of a tile: the family of the region's ground tone (green, grey or tan), and its road.
func _wash_tone(tone: Color, is_road: bool) -> Color:
	var grey := maxf(tone.r, maxf(tone.g, tone.b)) - minf(tone.r, minf(tone.g, tone.b)) < 0.06
	if grey:
		return WASH_ROAD_STONE if is_road else WASH_STONE
	if is_road:
		return WASH_ROAD_TAN
	return WASH_GRASS if tone.g > tone.r * 1.02 else WASH_TAN
