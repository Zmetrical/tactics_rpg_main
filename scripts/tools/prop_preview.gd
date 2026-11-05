extends Node3D
## Step 7a preview: scenes/run/prop_preview.tscn (run it with F6 or `godot res://scenes/run/prop_preview.tscn`).
## Two views, SPACE switches (keys and colours: data/world/overworld_props.gd, PREVIEW_*):
##  - grid: one row per species, one column per variant (every variant of every species, side by side);
##  - field: the species picked with LEFT / RIGHT on a PREVIEW_FIELD cell lawn, one prop per cell, variant from OverworldPropVariants.Picker
##    (raster order, so no two of the 8 neighbours are the same variant), yaw seeded per cell. Drawn through build_multimeshes: the label shows
##    the MultiMeshInstance3D (draw call) and instance count.
## Q / E turn the view by 90 degrees, R = next seed (variants are redrawn), wheel = zoom. Pure viewer: writes nothing.
const Cfg = preload("res://data/world/overworld_props.gd")
const Variants = preload("res://scripts/world/overworld_prop_variants.gd")

var _seed: int = Cfg.PREVIEW_SEED
var _field_view := false
var _species_at := 0
var _stage: Node3D
var _rig: Node3D
var _cam: Camera3D
var _label: Label


func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Cfg.PREVIEW_BG
	add_child(env)
	_rig = Node3D.new()
	_rig.rotation_degrees.y = Cfg.PREVIEW_YAW_START
	add_child(_rig)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.rotation_degrees.x = -Cfg.PREVIEW_PITCH
	_cam.position = Vector3(0, 0, 40).rotated(Vector3.RIGHT, deg_to_rad(-Cfg.PREVIEW_PITCH))
	_rig.add_child(_cam)
	_stage = Node3D.new()
	add_child(_stage)
	var layer := CanvasLayer.new()
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(12, 8)
	layer.add_child(_label)
	_rebuild()


func _rebuild() -> void:
	for c in _stage.get_children():
		c.queue_free()
	if _field_view:
		_build_field()
	else:
		_build_grid()


func _build_grid() -> void:
	var names := Variants.species_names()
	var cols := 0
	for sp in names:
		cols = maxi(cols, Variants.variant_count(sp))
	var gap: float = Cfg.PREVIEW_GAP
	var total_instances := 0
	for row in names.size():
		var sp := names[row]
		var z := (row - (names.size() - 1) * 0.5) * gap
		for j in Variants.variant_count(sp):
			var mi := MeshInstance3D.new()
			mi.mesh = Variants.mesh(sp, j, _seed)
			mi.material_override = Variants.material()
			mi.position = Vector3((j - (cols - 1) * 0.5) * gap, 0.0, z)
			_stage.add_child(mi)
			total_instances += 1
		_stage.add_child(_tag("%s (%d)" % [sp, Variants.variant_count(sp)], Vector3(-(cols + 1) * 0.5 * gap, 0.0, z)))
	_cam.size = maxf(maxf(cols, names.size()) * gap * 0.62, 6.0)
	_label.text = "variant grid, seed %d, %d models   [%s field view, %s/%s turn view, %s next seed, wheel zoom]" % [
		_seed, total_instances, OS.get_keycode_string(Cfg.PREVIEW_MODE_KEY),
		OS.get_keycode_string(Cfg.PREVIEW_YAW_LEFT_KEY), OS.get_keycode_string(Cfg.PREVIEW_YAW_RIGHT_KEY),
		OS.get_keycode_string(Cfg.PREVIEW_RESEED_KEY)]


func _build_field() -> void:
	var names := Variants.species_names()
	var sp := names[_species_at]
	var field: Vector2i = Cfg.PREVIEW_FIELD
	var lawn := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(field.x, 0.1, field.y)
	lawn.mesh = box
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Cfg.PREVIEW_GROUND
	lawn.material_override = mat
	lawn.position = Vector3(0, -0.05, 0)
	_stage.add_child(lawn)
	var picker := Variants.Picker.new(_seed, sp.hash(), Variants.variant_count(sp))
	var list: Array = []
	var used := {}
	for z in field.y:
		for x in field.x:
			var cell := Vector2i(x, z)
			var v := picker.pick(cell)
			used[v] = true
			var yaw := float(Variants.Picker.cell_hash(x, z, _seed ^ 0x51) % 4) * PI * 0.5
			list.append({
				"pos": Vector3(x - (field.x - 1) * 0.5, 0.0, z - (field.y - 1) * 0.5),
				"yaw": yaw,
				"variant": v,
			})
	var node := Variants.build_multimeshes({sp: list}, _seed)
	_stage.add_child(node)
	var st := Variants.stats(node)
	_cam.size = maxf(maxf(field.x, field.y) * 0.62, 6.0)
	_label.text = "field: %s (%d / %d), seed %d, %d variants used, %d draw calls, %d instances   [%s/%s species, %s grid view, %s/%s turn view, %s next seed, wheel zoom]" % [
		sp, _species_at + 1, names.size(), _seed, used.size(), st["multimeshes"], st["instances"],
		OS.get_keycode_string(Cfg.PREVIEW_PREV_KEY), OS.get_keycode_string(Cfg.PREVIEW_NEXT_KEY),
		OS.get_keycode_string(Cfg.PREVIEW_MODE_KEY),
		OS.get_keycode_string(Cfg.PREVIEW_YAW_LEFT_KEY), OS.get_keycode_string(Cfg.PREVIEW_YAW_RIGHT_KEY),
		OS.get_keycode_string(Cfg.PREVIEW_RESEED_KEY)]


func _tag(text: String, pos: Vector3) -> Label3D:
	var tag := Label3D.new()
	tag.text = text
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = 0.004
	tag.font_size = 32
	tag.no_depth_test = true
	tag.position = pos + Vector3(0, 0.1, 0)
	return tag


func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null:
		if not mb.pressed:
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cam.size = maxf(_cam.size / Cfg.PREVIEW_ZOOM_STEP, 1.0)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cam.size *= Cfg.PREVIEW_ZOOM_STEP
		return
	var ke := event as InputEventKey
	if ke == null or not ke.pressed or ke.echo:
		return
	var k: int = ke.keycode
	var n := Variants.species_names().size()
	if k == Cfg.PREVIEW_MODE_KEY:
		_field_view = not _field_view
		_rebuild()
	elif k == Cfg.PREVIEW_NEXT_KEY:
		_species_at = (_species_at + 1) % n
		_rebuild()
	elif k == Cfg.PREVIEW_PREV_KEY:
		_species_at = (_species_at - 1 + n) % n
		_rebuild()
	elif k == Cfg.PREVIEW_RESEED_KEY:
		_seed += 1
		_rebuild()
	elif k == Cfg.PREVIEW_YAW_LEFT_KEY:
		_rig.rotation_degrees.y -= 90.0
	elif k == Cfg.PREVIEW_YAW_RIGHT_KEY:
		_rig.rotation_degrees.y += 90.0
