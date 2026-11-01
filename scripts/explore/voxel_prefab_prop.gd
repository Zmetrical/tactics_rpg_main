@tool
extends "res://scripts/battle/grid_prop.gd"
## An overworld voxel prefab (data/run/prefabs/<name>.txt: village, shrine, camp, tower, castle ward...) drawn in an exploration scene
## at ExploreTuning.PREFAB_TILE_PER_VOXEL tiles per voxel, so the island's landmarks appear up close (D19). A GridProp: the footprint
## is every tile under a prefab column with a voxel on layer >= 0, computed from the prefab (works headless, MapLoader never adds
## the node to the tree). The node's position is the tile under the prefab's pivot column; rotate it in 90 degree steps on Y.
## One .tscn per prefab under scenes/explore/props/ (see model_prop.gd for why).
const PrefabScript = preload("res://scripts/run/overworld_prefab.gd")
const PrefabCfg = preload("res://data/run/overworld_prefab.gd")
const PrefabPreview = preload("res://scripts/tools/prefab_preview.gd")
const Voxel = preload("res://data/run/overworld_voxel.gd")
const Tune = preload("res://data/run/explore_tuning.gd")

@export var prefab := "battle_campfire"
## The island's prefabs are tiny hollow shells with baked-in ruin gaps and window holes; seen up close at battle scale you look
## through them into nothing. On (default): every column is filled solid from layer 0 up to its highest voxel, each gap taking the
## material of the voxel above it, so walls, towers and ruins read as solid masses. Off = the prefab exactly as on the island.
@export var solid_fill := true

var _prefab_data: RefCounted
var _fitted := false
var _mesh_node: MeshInstance3D


func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint() or is_inside_tree():
		_build()


func _data() -> RefCounted:
	if _prefab_data == null:
		_prefab_data = PrefabScript.load_file("%s/%s.txt" % [PrefabCfg.DIR, prefab])
		if solid_fill and _prefab_data != null and _prefab_data.ok():
			_fill_columns(_prefab_data)
	return _prefab_data


## Fills every empty voxel of a column between layer 0 and the column's highest voxel with the material of the nearest voxel above
## it (this prop's own loaded copy; the prefab files and the island are untouched).
static func _fill_columns(p) -> void:
	for z in p.depth:
		for x in p.width:
			var above := 0
			for yi in range(p.height - 1, -1, -1):
				var layer: int = p.y_min + yi
				var i: int = (yi * p.depth + z) * p.width + x
				var m: int = p.cells[i]
				if m != 0:
					above = m
				elif above != 0 and layer >= 0:
					p.cells[i] = above


## Tile offsets of the pivot's tile for every blocking prefab column (before the node's rotation).
func prefab_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var p = _data()
	if p == null or not p.ok():
		return out
	var t := Tune.PREFAB_TILE_PER_VOXEL
	for z in p.depth:
		for x in p.width:
			var n := 0
			for yi in p.height:
				var layer: int = p.y_min + yi
				if layer >= 0 and p.at(x, layer, z) != 0:
					n += 1
			if n < Tune.PREFAB_BLOCK_MIN_VOXELS:
				continue
			var c := Vector2i(roundi((x - p.pivot.x) * t), roundi((z - p.pivot.y) * t))
			if not out.has(c):
				out.append(c)
	out.sort_custom(func(l: Vector2i, r: Vector2i) -> bool: return l.y < r.y or (l.y == r.y and l.x < r.x))
	return out


func _fit() -> void:
	if _fitted:
		return
	_fitted = true
	var cells := prefab_cells()
	if not cells.is_empty():
		footprint = cells


func world_cells() -> Array[Vector2i]:
	_fit()
	return super.world_cells()


func _build() -> void:
	_fit()
	if _mesh_node != null:
		_mesh_node.queue_free()
	var p = _data()
	if p == null or not p.ok():
		push_warning("voxel_prefab_prop: cannot load prefab '%s'" % prefab)
		return
	var k := Tune.PREFAB_TILE_PER_VOXEL / Voxel.VOXEL_SIZE
	_mesh_node = MeshInstance3D.new()
	_mesh_node.mesh = PrefabPreview.build_mesh(p)
	_mesh_node.scale = Vector3.ONE * k
	# build_mesh puts the pivot column's lower corner on the origin; centre that column on this tile.
	_mesh_node.position = Vector3(-0.5, 0.0, -0.5) * Tune.PREFAB_TILE_PER_VOXEL
	# As the overworld draws these meshes: light baked into the vertex colours (unshaded), both sides drawn (the voxel mesher's
	# faces are not all wound the same way; prefab_preview.gd draws them this way too).
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh_node.material_override = mat
	add_child(_mesh_node)
