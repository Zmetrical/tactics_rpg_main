@tool
extends "res://scripts/battle/grid_prop.gd"
## Exploration scenery from the owner's model library (Synty POLYGON packs copied by tools/import_synty.py into art/explore/synty/).
## Instances the imported FBX with only its best LOD (Synty files hold every LOD, down to flat billboard cards), scales it so it stands
## `height` tiles above the ground (the packs are in metres), centres it on this tile with buried foundations below the ground, and gives each surface the texture
## its Unity material used (`surfaces`, read from the model's Unity prefab: FBX materials carry none). A GridProp: blocking comes from
## `kind` and `footprint`. One .tscn per model (scenes/explore/props/syn_<kind>.tscn, made by tools/make_scenes.py).

const KitProps = preload("res://scripts/explore/kit_props.gd")
const MASK_LAYER := 2   # Stage3D.MASK_LAYER_BIT: seen by the unit-mask camera only

@export_file("*.fbx", "*.glb", "*.gltf") var model := ""
## Height above the ground in battle tiles after scaling (a unit is about 1 tile tall).
@export var height := 2.5
## Mesh node name -> [[texture path, alpha mode "none" / "scissor" / "blend"], ...] per surface.
@export var surfaces := {}
## Texture for surfaces `surfaces` does not list (the pack's colour atlas).
@export_file("*.png", "*.tga") var fallback_texture := ""

## An assembly instead of one model (castle pieces, tools/make_scenes.py KITS): rows of [model, surfaces, fallback texture, x, y, z, yaw degrees]
## with x, y, z in metres from this tile on the ground, all at `piece_scale`.
@export var pieces := []
@export var piece_scale := 0.6

var _model_root: Node3D
var _ghost := false
const GHOST_ALPHA := 0.28
static var _ghosts := {}      # material -> its see-through twin
static var _materials := {}   # "texture|alpha" -> StandardMaterial3D, shared by every prop of a session


func _ready() -> void:
	super._ready()
	_build()
	if not Engine.is_editor_hint():
		KitProps.swap(self)
		_mark_for_ink()


static var _mark: StandardMaterial3D
static var _cut_marks := {}   # texture -> the mask material cut out as the model is
const CUT_MARK := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D cut : filter_nearest, repeat_enable, hint_default_white;
void fragment() {
	if (texture(cut, UV).a < 0.5) {
		discard;
	}
	ALBEDO = vec3(0.0, 1.0, 0.0);
}
"""
static var _cut_shader: Shader

## A green copy of every mesh drawn, on the mask layer: the ink pass outlines scenery in its own width (stage_3d.gd).
func _mark_for_ink() -> void:
	if _model_root == null:
		return
	if _mark == null:
		_mark = StandardMaterial3D.new()
		_mark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mark.albedo_color = Color.GREEN
		_mark.cull_mode = BaseMaterial3D.CULL_DISABLED
	for mi: MeshInstance3D in _model_root.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or not mi.visible:
			continue
		var copy := MeshInstance3D.new()
		copy.mesh = mi.mesh
		_paint_mark(copy, mi)
		copy.layers = MASK_LAYER
		copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(copy)


## A flat card (leaves, grass) is a quad with holes: its mask has the same holes, or the ink pass sees a solid square and
## the silhouette lines (gbc_ink.gdshader prop_silhouette) have nothing to run round.
static func _paint_mark(copy: MeshInstance3D, mi: MeshInstance3D) -> void:
	var cuts: Array[Texture2D] = []
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i) as BaseMaterial3D
		cuts.append(m.albedo_texture if m != null and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED else null)
	if cuts.all(func(t: Texture2D) -> bool: return t == null):
		copy.material_override = _mark
		return
	if _cut_shader == null:
		_cut_shader = Shader.new()
		_cut_shader.code = CUT_MARK
	for i in cuts.size():
		if not _cut_marks.has(cuts[i]):
			var mat := ShaderMaterial.new()
			mat.shader = _cut_shader
			if cuts[i] != null:
				mat.set_shader_parameter("cut", cuts[i])
			_cut_marks[cuts[i]] = mat
		copy.set_surface_override_material(i, _cut_marks[cuts[i]])


func _build() -> void:
	if _model_root != null:
		_model_root.queue_free()
		_model_root = null
	# A prop the kit draws never builds its Synty model: it was loaded, textured and then hidden, a large part of a room's load.
	if KitProps.enabled and not Engine.is_editor_hint() and not KitProps.parts_for(self).is_empty():
		_model_root = Node3D.new()
		_model_root.name = "Model"
		add_child(_model_root)
		return
	if not pieces.is_empty():
		_build_pieces()
		return
	if model == "":
		return   # nothing to draw: an unseen blocker (tools/scenes/showcase.py solid)
	var packed := load(model) as PackedScene
	if packed == null:
		push_warning("synty_prop: cannot load model '%s'" % model)
		return
	var inst := packed.instantiate() as Node3D
	strip_lods(inst)
	_model_root = Node3D.new()
	_model_root.name = "Model"
	_model_root.add_child(inst)
	add_child(_model_root)
	var box := bounds(inst)
	var above := standing_height(box)
	if above <= 0.0001:
		return
	var k := height / above
	_model_root.scale = Vector3.ONE * k
	# Centre the footprint on this tile, ground level on the ground (see ground_level).
	_model_root.position = Vector3(-(box.position.x + box.size.x * 0.5) * k, -ground_level(box) * k, -(box.position.z + box.size.z * 0.5) * k)
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		_apply_materials(mi as MeshInstance3D, surfaces, fallback_texture)


func _build_pieces() -> void:
	_model_root = Node3D.new()
	_model_root.name = "Model"
	_model_root.scale = Vector3.ONE * piece_scale
	add_child(_model_root)
	for row: Array in pieces:
		var packed := load(String(row[0])) as PackedScene
		if packed == null:
			push_warning("synty_prop: cannot load piece '%s'" % row[0])
			continue
		var inst := packed.instantiate() as Node3D
		strip_lods(inst)
		_model_root.add_child(inst)
		inst.position = Vector3(float(row[3]), float(row[4]), float(row[5]))
		inst.rotation_degrees.y = float(row[6])
		for mi in inst.find_children("*", "MeshInstance3D", true, false):
			_apply_materials(mi as MeshInstance3D, row[1], String(row[2]))


## Where the ground is in the model: the Synty pivot (y = 0) when the model reaches below it, since building foundations (up to 3.8 m of
## stone) are made to be buried; otherwise the model's own base.
static func ground_level(box: AABB) -> float:
	return maxf(box.position.y, 0.0)


## Metres of the model above the ground.
static func standing_height(box: AABB) -> float:
	return box.end.y - ground_level(box)


## Foreground fade (scripts/explore/foreground_fade.gd): see-through while it stands between the camera and something that matters.
func set_ghost(on: bool) -> void:
	if on == _ghost or _model_root == null:
		return
	_ghost = on
	for n in _model_root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for s in mi.get_surface_override_material_count():
			var m := mi.get_surface_override_material(s) as StandardMaterial3D
			if m != null:
				mi.set_surface_override_material(s, _ghost_of(m) if on else m.get_meta(&"solid", m))


static func _ghost_of(m: StandardMaterial3D) -> StandardMaterial3D:
	if not _ghosts.has(m):
		var g := m.duplicate() as StandardMaterial3D
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.albedo_color.a = GHOST_ALPHA
		g.set_meta(&"solid", m)
		_ghosts[m] = g
	return _ghosts[m]


## An extra LOD mesh: _LOD1 and up (the last ones are flat cards).
static func is_extra_lod(node_name: String) -> bool:
	var i := node_name.rfind("_LOD")
	return i >= 0 and node_name.substr(i + 4).is_valid_int() and node_name.substr(i + 4).to_int() > 0


static func strip_lods(root: Node) -> void:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		if is_extra_lod(String(mi.name)):
			mi.get_parent().remove_child(mi)
			mi.free()


## Bounds of every mesh under `root`, in root's space (works outside the tree too).
static func bounds(root: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if is_extra_lod(String(mi.name)):
			continue
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var b: AABB = xf * mi.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


func _apply_materials(mi: MeshInstance3D, table: Dictionary, fallback: String) -> void:
	if mi.mesh == null:
		return
	var rows: Array = table.get(String(mi.name), table.get("*", []))
	for s in mi.mesh.get_surface_count():
		var tex := fallback
		var alpha := "none"
		if s < rows.size() and String(rows[s][0]) != "":
			tex = String(rows[s][0])
			alpha = String(rows[s][1])
		mi.set_surface_override_material(s, _material(tex, alpha))


static func _material(tex: String, alpha: String) -> StandardMaterial3D:
	var key := "%s|%s" % [tex, alpha]
	if _materials.has(key):
		return _materials[key]
	# Synty vertex colours are wind / tint masks for their own shaders, not colour: never albedo.
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = false
	m.roughness = 1.0
	if tex != "":
		m.albedo_texture = load(tex)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	match alpha:
		"scissor":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.5
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"blend":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_materials[key] = m
	return m
