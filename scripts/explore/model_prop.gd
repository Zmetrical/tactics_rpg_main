@tool
extends "res://scripts/battle/grid_prop.gd"
## Exploration scenery prop (docs/exploration_mode.md 6.5): one MapModels kind (tree, pine, bush, boulder...) drawn at battle scale
## (MapModels: 1 cell = 1 unit = 1 battle tile). A GridProp, so MapLoader reads its footprint and blocking like any map prop.
## One .tscn per kind under scenes/explore/props/ (MapLoader re-creates props from their packed scene, so per-instance overrides
## would be lost). The mesh is built in _ready and never saved into the scene.
const MapModels = preload("res://data/run/map_models.gd")

@export var model_kind := "tree"
## Extra size on top of the model's own (MapModels models are sized for the overworld's cell).
@export var model_scale := 1.0

var _mesh_node: MeshInstance3D


func _ready() -> void:
	super._ready()
	_build()


func _build() -> void:
	if _mesh_node != null:
		_mesh_node.queue_free()
	var mesh := MapModels.make(model_kind)
	if mesh == null:
		push_warning("model_prop: unknown model kind '%s'" % model_kind)
		return
	_mesh_node = MeshInstance3D.new()
	_mesh_node.mesh = mesh
	_mesh_node.scale = Vector3.ONE * model_scale
	# As the overworld draws these meshes: light baked into the vertex colours (unshaded), both sides drawn (the voxel mesher's
	# faces are not all wound the same way; prefab_preview.gd draws them this way too).
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh_node.material_override = mat
	add_child(_mesh_node)
