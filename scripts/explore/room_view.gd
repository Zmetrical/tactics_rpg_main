extends Node3D
## One room's world under the stage (docs/decisions/2026-11-14-seamless-world.md): its ground (GridMap), props, prop shadows,
## painted tile layers, and everything exploration adds to the room (ground paint, dressing, content, foreground fade).
## The stage keeps the shared parts (camera rig, sun, sky, highlights, units). Game logic only uses the active room, which sits
## at the origin; a room being left or arriving may sit offset.
const BuildPlan = preload("res://scripts/run/build_plan.gd")

var terrain: GridMap
var props_root: Node3D
var shadows_root: Node3D
var layers_root: Node3D
var dressing_root: Node3D

var loc = null     # the location record (explore); null in a plain battle
var scene = null   # LocationScene (explore)
var grid = null    # Grid of this room (explore)
var paint = null   # GroundPaint of a room built ahead (explore)

func setup(mesh_library: MeshLibrary, cell_size: Vector3) -> void:
	terrain = GridMap.new()
	terrain.name = "Terrain"
	terrain.cell_size = cell_size
	terrain.cell_center_x = false
	terrain.cell_center_y = false
	terrain.cell_center_z = false
	terrain.mesh_library = mesh_library
	add_child(terrain)
	props_root = _root("Props")
	shadows_root = _root("PropShadows")
	layers_root = _root("TileLayers")
	dressing_root = _root("Dressing")

func _root(root_name: String) -> Node3D:
	var n := Node3D.new()
	n.name = root_name
	add_child(n)
	return n

## Frees every child of one of the roots (a rebuild of props, shadows or layers).
static func clear(root: Node3D) -> void:
	for child in root.get_children():
		root.remove_child(child)
		child.queue_free()

## Scene build-in: what rises or sinks, read live at the time of the call. Painted layers and the ground paint are one slab
## each, so they go with the layers (after the ground wave); everything else rises with the ground under it.
func plan(origin: Vector3, units: Array[Node3D]) -> BuildPlan:
	var p := BuildPlan.new()
	p.origin = origin
	p.space = self
	p.grid_maps.append(terrain)
	for root: Node3D in [props_root, shadows_root]:
		for child in root.get_children():
			if child is Node3D:
				p.props.append(child)
	for child in layers_root.get_children():
		if child is Node3D:
			p.layers.append(child)
	for child in dressing_root.get_children():
		if child is Node3D:
			if child.name == &"GroundPaint":
				p.layers.append(child)
			else:
				p.props.append(child)
	for u in units:
		if is_instance_valid(u):
			p.units.append(u)
	return p
