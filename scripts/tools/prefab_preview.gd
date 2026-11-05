extends Node3D
## Step 6a preview: scenes/run/prefab_preview.tscn (run it with F6 or `godot res://scenes/run/prefab_preview.tscn`).
## Loads every prefab of data/world/prefabs/ and draws all 8 variants of the chosen one in a grid (top row = unmirrored 0 / 90 / 180 / 270 degrees,
## bottom row = mirrored). Markers per variant: pale plate = footprint, red post = pivot cell, green block = cell in front of the door.
## Keys and colours: data/world/overworld_prefab.gd (PREVIEW_*). Pure viewer: reads prefabs, writes nothing.
const Cfg = preload("res://data/world/overworld_prefab.gd")
const Voxel = preload("res://data/world/overworld_voxel.gd")
const PrefabScript = preload("res://scripts/world/overworld_prefab.gd")

## Face order = OverworldVoxel.FACE_SHADE: +Y, -Y, +X, -X, +Z, -Z. Corners of the unit cube per face, normal step per face.
const FACE_DIRS: Array[Vector3i] = [Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
const FACE_CORNERS: Array = [
	[Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1)],
	[Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0)],
	[Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 0, 0)],
]

var _prefabs := {}
var _names: Array = []
var _index := 0
var _stage: Node3D
var _rig: Node3D
var _cam: Camera3D
var _label: Label
var _markers_on := Cfg.PREVIEW_MARKERS_START_ON
var _markers: Array[Node3D] = []


## Mesh of one prefab: hidden faces culled, flat vertex colours (OverworldVoxel.COLORS x FACE_SHADE), local origin = the pivot cell's lower
## corner on the footprint floor (layer 0), +x east, +z south. Empty mesh (no surface) for an empty prefab.
static func build_mesh(p) -> ArrayMesh:
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var s: float = Voxel.VOXEL_SIZE
	for yi in p.height:
		var layer: int = p.y_min + yi
		for z in p.depth:
			for x in p.width:
				var m: int = p.at(x, layer, z)
				if m == 0:
					continue
				var base: Color = Voxel.COLORS[m]
				for f in 6:
					var d: Vector3i = FACE_DIRS[f]
					if p.at(x + d.x, layer + d.y, z + d.z) != 0:
						continue
					var shade: float = Voxel.FACE_SHADE[f]
					var c := Color(base.r * shade, base.g * shade, base.b * shade, 1.0)
					var o := verts.size()
					for corner: Vector3 in FACE_CORNERS[f]:
						verts.append(Vector3(x - p.pivot.x + corner.x, layer + corner.y, z - p.pivot.y + corner.z) * s)
						cols.append(c)
					idx.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _ready() -> void:
	_prefabs = PrefabScript.load_dir()
	_names = _prefabs.keys()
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


@warning_ignore("integer_division")
func _rebuild() -> void:
	for c in _stage.get_children():
		c.queue_free()
	_markers.clear()
	if _names.is_empty():
		_label.text = "no prefab in %s (see the warnings)" % Cfg.DIR
		return
	var p = _prefabs[_names[_index]]
	var s: float = Voxel.VOXEL_SIZE
	var variants: Array = p.all_variants()
	var cell := maxi(p.width, p.depth) + Cfg.PREVIEW_GAP_VOX
	var cols := Cfg.PREVIEW_COLUMNS
	var rows := ceili(variants.size() / float(cols))
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in variants.size():
		var v = variants[i]
		var holder := Node3D.new()
		holder.position = Vector3((i % cols - (cols - 1) * 0.5) * cell * s, 0.0, (i / cols - (rows - 1) * 0.5) * cell * s)
		_stage.add_child(holder)
		var mi := MeshInstance3D.new()
		mi.mesh = build_mesh(v)
		mi.material_override = mat
		holder.add_child(mi)
		_add_markers(holder, v, s)
		var tag := Label3D.new()
		tag.text = "%s  door %s" % [v.variant_tag, v.entrance_name()]
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size = 0.004
		tag.font_size = 32
		tag.no_depth_test = true
		tag.position = Vector3(0, (v.y_min + v.height + 3) * s, 0)
		holder.add_child(tag)
	var span := cols * cell * s
	_cam.size = maxf(span * 0.62, 6.0)
	_label.text = "%s (%d / %d)   %s   [%s/%s prefab, %s/%s turn view, %s markers, wheel zoom]" % [
		p.name, _index + 1, _names.size(), p.summary(),
		OS.get_keycode_string(Cfg.PREVIEW_PREV_KEY), OS.get_keycode_string(Cfg.PREVIEW_NEXT_KEY),
		OS.get_keycode_string(Cfg.PREVIEW_YAW_LEFT_KEY), OS.get_keycode_string(Cfg.PREVIEW_YAW_RIGHT_KEY),
		OS.get_keycode_string(Cfg.PREVIEW_MARKERS_KEY)]


func _add_markers(holder: Node3D, v, s: float) -> void:
	var m := Node3D.new()
	m.visible = _markers_on
	holder.add_child(m)
	_markers.append(m)
	# Footprint plate just under layer 0, pivot cell = local origin.
	var plate := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(v.width * s, s * 0.2, v.depth * s)
	plate.mesh = pm
	plate.material_override = _flat(Cfg.PLATE_COLOR)
	plate.position = Vector3((v.width * 0.5 - v.pivot.x) * s, -s * 0.1, (v.depth * 0.5 - v.pivot.y) * s)
	m.add_child(plate)
	var post := MeshInstance3D.new()
	var qm := BoxMesh.new()
	qm.size = Vector3(s * 0.4, s * (v.height + 3), s * 0.4)
	post.mesh = qm
	post.material_override = _flat(Cfg.PIVOT_COLOR)
	post.position = Vector3(s * 0.5, s * (v.height + 3) * 0.5, s * 0.5)
	m.add_child(post)
	if v.entrance != PrefabScript.NONE:
		var dir: Vector2i = v.entrance_dir()
		var door := MeshInstance3D.new()
		var dm := BoxMesh.new()
		dm.size = Vector3(s, s * 0.5, s)
		door.mesh = dm
		door.material_override = _flat(Cfg.ENTRANCE_COLOR)
		door.position = Vector3((v.door.x - v.pivot.x + 0.5 + dir.x) * s, s * 0.25, (v.door.y - v.pivot.y + 0.5 + dir.y) * s)
		m.add_child(door)


func _flat(c: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = c
	if c.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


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
	if k == Cfg.PREVIEW_NEXT_KEY and not _names.is_empty():
		_index = (_index + 1) % _names.size()
		_rebuild()
	elif k == Cfg.PREVIEW_PREV_KEY and not _names.is_empty():
		_index = (_index - 1 + _names.size()) % _names.size()
		_rebuild()
	elif k == Cfg.PREVIEW_YAW_LEFT_KEY:
		_rig.rotation_degrees.y -= 90.0
	elif k == Cfg.PREVIEW_YAW_RIGHT_KEY:
		_rig.rotation_degrees.y += 90.0
	elif k == Cfg.PREVIEW_MARKERS_KEY:
		_markers_on = not _markers_on
		for m in _markers:
			m.visible = _markers_on
