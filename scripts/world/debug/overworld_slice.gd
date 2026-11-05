extends Node3D
## Step 3c debug: cross-section slice through the voxel island + toggle to hide props. No class_name (use preload).
## Slice: keeps voxel rows z <= row, clips the rest in the chunk shader (VoxelChunkView.set_clip_z) and draws the cut face as one
## mesh of merged vertical quads (colours = OverworldVoxelTerrain.slice_color). Look at it from the +Z side (Q / E turn the camera).
## Keys (data/world/overworld_debug_config.gd): F7 slice on / off, [ and ] move the cut one cell row (Shift: one voxel row), F8 props.
## Props = OverworldDecor (roads, trees), MapFurniture (mist), Marker_* (rooms), PartyToken. They are hidden, not freed: picking
## still works. Position this node like the chunk view (terrain-space voxel origin).
const Config = preload("res://data/world/overworld_debug_config.gd")

const PROP_NAMES: Array[String] = ["OverworldDecor", "MapFurniture", "PartyToken"]
const PROP_PREFIX := "Marker_"

var view: VoxelChunkView
var vt: OverworldVoxelTerrain
var props_root: Node
var enabled := false
var props_visible := true
var row := 0               # last voxel row (z) kept; the cut face is the +Z side of this row
var row_min := 0
var row_max := 0
var cap_quads := 0
var cap_ms := 0.0

var _cap: MeshInstance3D
var _cap_mat: StandardMaterial3D


func setup(p_view: VoxelChunkView, p_vt: OverworldVoxelTerrain, p_props_root: Node) -> void:
	view = p_view
	vt = p_vt
	props_root = p_props_root
	var rows := vt.land_rows()
	row_min = rows.x
	row_max = maxi(rows.y, rows.x)
	row = default_row()
	_cap_mat = StandardMaterial3D.new()
	_cap_mat.vertex_color_use_as_albedo = true
	_cap_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cap = MeshInstance3D.new()
	_cap.name = "SliceCap"
	_cap.material_override = _cap_mat
	_cap.visible = false
	add_child(_cap)
	if Config.SLICE_START_ON:
		set_enabled(true)
	if Config.PROPS_START_HIDDEN:
		# The view adds decor, mist and markers after the terrain: hide them on the next frame.
		call_deferred("set_props_visible", false)


## Through the middle of the first waterfall when there is one, else through the middle of the land.
func default_row() -> int:
	if vt.waterfalls != null and not vt.waterfalls.falls.is_empty():
		return clampi(int(vt.waterfalls.falls[0]["row_z"]), row_min, row_max)
	return (row_min + row_max) / 2


func set_enabled(on: bool) -> void:
	enabled = on
	if on:
		_apply_row()
	else:
		view.clear_clip()
		_cap.visible = false
	print("slice: %s, row %d (cell row %d)" % ["on" if on else "off", row, row / vt.cell_vox])


func set_row(r: int) -> void:
	row = clampi(r, row_min, row_max)
	if enabled:
		_apply_row()
		print("slice: row %d (cell row %d), %d quads, %.1f ms" % [row, row / vt.cell_vox, cap_quads, cap_ms])


func set_props_visible(on: bool) -> void:
	props_visible = on
	var n := 0
	if props_root != null:
		for c in props_root.get_children():
			if c.name in PROP_NAMES or String(c.name).begins_with(PROP_PREFIX):
				(c as Node3D).visible = on
				n += 1
	print("props: %s (%d nodes)" % ["shown" if on else "hidden", n])


func _apply_row() -> void:
	var vs := OverworldVoxel.VOXEL_SIZE
	view.set_clip_z(float(row + 1) * vs)
	_cap.mesh = _build_cap()
	_cap.visible = true


## The cut face: for every column, the solid voxels of row `row` as quads on the plane z = (row + 1) * VOXEL_SIZE facing +Z,
## vertical runs of equal colour merged.
func _build_cap() -> ArrayMesh:
	var t0 := Time.get_ticks_usec()
	var world := vt.world
	var vs := OverworldVoxel.VOXEL_SIZE
	var z := float(row + 1) * vs
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for x in world.size_x:
		var runs := world.column_runs(x, row)
		var y := 0
		var seg_y0 := 0
		var seg_y1 := 0
		var seg_col := Color.BLACK
		for k in range(0, runs.size(), 2):
			var m := runs[k]
			var n := runs[k + 1]
			if m != VoxelWorld.AIR:
				for yy in range(y, y + n):
					var c := vt.slice_color(x, yy, row, m)
					if seg_y1 == yy and seg_y1 > seg_y0 and c == seg_col:
						seg_y1 = yy + 1
						continue
					_quad(verts, normals, colors, indices, x, seg_y0, seg_y1, z, seg_col, vs)
					seg_y0 = yy
					seg_y1 = yy + 1
					seg_col = c
			y += n
		_quad(verts, normals, colors, indices, x, seg_y0, seg_y1, z, seg_col, vs)
	var mesh := ArrayMesh.new()
	if not verts.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	cap_quads = indices.size() / 6
	cap_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return mesh


## Same corner order as VoxelChunkMesher face 4 (+Z).
func _quad(verts: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array,
		x: int, y0: int, y1: int, z: float, col: Color, vs: float) -> void:
	if y1 <= y0:
		return
	var vi := verts.size()
	verts.append(Vector3(x * vs, y0 * vs, z))
	verts.append(Vector3(x * vs, y1 * vs, z))
	verts.append(Vector3((x + 1) * vs, y1 * vs, z))
	verts.append(Vector3((x + 1) * vs, y0 * vs, z))
	for i in 4:
		normals.append(Vector3(0, 0, 1))
		colors.append(col)
	indices.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	var step := 1 if k.shift_pressed else vt.cell_vox
	if k.keycode == Config.SLICE_KEY:
		set_enabled(not enabled)
	elif k.keycode == Config.SLICE_PREV_KEY:
		if enabled:
			set_row(row - step)
	elif k.keycode == Config.SLICE_NEXT_KEY:
		if enabled:
			set_row(row + step)
	elif k.keycode == Config.PROPS_KEY:
		set_props_visible(not props_visible)
