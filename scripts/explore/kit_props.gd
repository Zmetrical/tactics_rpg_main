extends RefCounted
## The art migration's test kit of props (docs/direction/art_migration.md, phase 2): Blockbench models that stand in for the Synty
## models in the preview tools only. The game itself still draws Synty until the pipeline phase.
## Used by scripts/tools/model_preview.gd ("Pack tiles") and scripts/tools/explore_prop_preview.gd ("Kit", K).
## A model is picked by the Synty file it replaces: first the hand-built table below, then art/kit/props/auto/<same name>.gltf
## (workflow/art/sources/props/kit_builder.js). Multi-piece assemblies (castle, church) swap piece by piece.

## Hand-built kit models by the start of the Synty model file name they replace.
const KIT_PROPS := {
	"SM_Env_Tree_Round_": "res://art/kit/props/tree_round/tree_round.gltf",
	"SM_Env_Tree_Thin_": "res://art/kit/props/tree_thin/tree_thin.gltf",
	"SM_Env_Tree_Large_01": "res://art/kit/props/tree_big/tree_big_01.gltf",
	"SM_Env_Tree_Large_02": "res://art/kit/props/tree_big/tree_big_02.gltf",
	"SM_Env_Bush_Cluster_": "res://art/kit/props/bush_cluster/bush_cluster.gltf",
	"SM_Env_Bush_Small_": "res://art/kit/props/bush_small/bush_small.gltf",
	"SM_Env_Hedge_01": "res://art/kit/props/hedge/hedge_01.gltf",
	"SM_Env_Hedge_02": "res://art/kit/props/hedge/hedge_02.gltf",
	"SM_Env_Hedge_03": "res://art/kit/props/hedge/hedge_03.gltf",
	"SM_Env_Hedge_04": "res://art/kit/props/hedge/hedge_04.gltf",
	"SM_Env_Grass_Tuft_": "res://art/kit/props/grass_tuft/grass_tuft.gltf",
	"SM_Env_Rock_Round_": "res://art/kit/props/rock_round/rock_round.gltf",
	"SM_Prop_StonePile_": "res://art/kit/props/stone_pile/stone_pile.gltf",
	"SM_Prop_Torch_": "res://art/kit/props/torch/torch.gltf",
	"SM_Prop_Direction_Sign_": "res://art/kit/props/direction_sign/direction_sign.gltf",
	"SM_Prop_Ruins_04": "res://art/kit/props/old_ruin/old_ruin.gltf",
}
const AUTO_DIR := "res://art/kit/props/auto/"
const MAP_DIR := "res://art/kit/props/map/"
const ROAD_BRIDGE := "res://art/kit/props/road_bridge/road_bridge.gltf"   # the road bridge assembly only
const PIECE_SCALE := 0.6   # the piece_scale the assembly pieces were measured and built at


## The art-migration look: these props, and the pack's ground and cliff patterns (kit_ground.gd). On in the game (owner,
## 2026-11-27); the model preview's "Pack tiles" switch turns it off to compare.
static var enabled := true


## The kit model that replaces a Synty model file, or "".
static func kit_for(model_path: String) -> String:
	if model_path.begins_with(MAP_DIR):
		return model_path   # the redesigned maps' structures are kit models already
	var file := model_path.get_file()
	for key: String in KIT_PROPS:
		if file.begins_with(key):
			return KIT_PROPS[key]
	var auto := AUTO_DIR + file.get_basename() + ".gltf"
	return auto if ResourceLoader.exists(auto) else ""


## The kit parts ([kit path, transform in prop space]) that draw `prop`, or [] when any model of it has none.
static func parts_for(prop: Node) -> Array:
	var model := String(prop.get("model"))
	var pieces: Array = prop.get("pieces")
	var parts: Array = []
	if not pieces.is_empty():
		var k: float = prop.get("piece_scale")
		var bridge: bool = pieces.size() == 1 and String(pieces[0][0]).get_file().begins_with("SM_Prop_Bridge_")
		if bridge:
			parts.append([ROAD_BRIDGE, Transform3D.IDENTITY])
		else:
			for row: Array in pieces:
				var basis := Basis(Vector3.UP, deg_to_rad(float(row[6]))).scaled(Vector3.ONE * (k / PIECE_SCALE))
				parts.append([kit_for(String(row[0])), Transform3D(basis, Vector3(float(row[3]), float(row[4]), float(row[5])) * k)])
	elif not model.is_empty():
		parts.append([kit_for(model), Transform3D.IDENTITY])
	if parts.any(func(p: Array) -> bool: return String(p[0]).is_empty()):
		return []
	return parts


## Every prop under `root` (or `root` itself) shows its kit model in place of its Synty one: same tile, turn and blocking (the
## prop node is untouched; only what it draws is swapped). Kit models are in tiles already (16 Blockbench units = 1). They
## hang under the prop's own model node, so the see-through fade in front of units reaches them. Returns how many props
## were swapped. A prop with any model missing keeps its Synty one.
static func swap(root: Node) -> int:
	if not enabled:
		return 0
	var swapped := 0
	var props: Array[Node] = [root]
	props.append_array(root.find_children("*", "Node3D", true, false))
	for prop in props:
		var drawn = prop.get("_model_root")
		if not (drawn is Node3D) or (drawn as Node3D).has_node("Kit"):
			continue
		var parts := parts_for(prop)
		if parts.is_empty():
			continue
		var host := drawn as Node3D
		for child in host.get_children():
			if child is Node3D:
				(child as Node3D).visible = false
		var kit := Node3D.new()
		kit.name = "Kit"
		kit.transform = host.transform.affine_inverse()   # the parts are in prop space, whatever the Synty model's scale
		host.add_child(kit)
		var drawn_as := MeshInstance3D.new()
		drawn_as.mesh = merged(parts)
		for i in drawn_as.mesh.get_surface_count():   # as overrides: synty_prop.gd set_ghost only fades those
			drawn_as.set_surface_override_material(i, drawn_as.mesh.surface_get_material(i))
		kit.add_child(drawn_as)
		swapped += 1
	return swapped


static var _merged := {}   # the parts of a prop -> its one mesh, shared by every prop made of the same parts


## The parts ([kit path, transform]) as one mesh, a surface per texture. The kit models hold every cube as its own mesh (5 to
## 50 a prop), which cost a scene thousands of draw calls (owner, 2026-11-27: "how optimized are the model props"); merged
## here at load, so the model files stay as Blockbench exports them.
static func merged(parts: Array) -> ArrayMesh:
	var key := str(parts)
	if _merged.has(key):
		return _merged[key]
	var tools := {}   # material -> SurfaceTool
	for p: Array in parts:
		var root := (load(String(p[0])) as PackedScene).instantiate() as Node3D
		var meshes := root.find_children("*", "MeshInstance3D", true, false)
		if root is MeshInstance3D:
			meshes.append(root)
		for mi: MeshInstance3D in meshes:
			var xf := Transform3D.IDENTITY   # of the mesh inside the part
			var node: Node3D = mi
			while node != root:
				xf = node.transform * xf
				node = node.get_parent() as Node3D
			for i in mi.mesh.get_surface_count():
				var material := mi.get_active_material(i)
				if not tools.has(material):
					var tool := SurfaceTool.new()
					tool.begin(Mesh.PRIMITIVE_TRIANGLES)
					tools[material] = tool
				(tools[material] as SurfaceTool).append_from(mi.mesh, i, (p[1] as Transform3D) * xf)
		root.free()
	var mesh := ArrayMesh.new()
	for material: Material in tools:
		_prepare(material as BaseMaterial3D)
		(tools[material] as SurfaceTool).set_material(material)
		(tools[material] as SurfaceTool).commit(mesh)
	_merged[key] = mesh
	return mesh


## Crisp texels, and cut-out cards drawn from both sides.
static func _prepare(m: BaseMaterial3D) -> void:
	if m == null:
		return
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
