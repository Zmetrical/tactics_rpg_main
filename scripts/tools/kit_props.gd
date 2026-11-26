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
const ROAD_BRIDGE := "res://art/kit/props/road_bridge/road_bridge.gltf"   # the road bridge assembly only
const PIECE_SCALE := 0.6   # the piece_scale the assembly pieces were measured and built at


## The kit model that replaces a Synty model file, or "".
static func kit_for(model_path: String) -> String:
	var file := model_path.get_file()
	for key: String in KIT_PROPS:
		if file.begins_with(key):
			return KIT_PROPS[key]
	var auto := AUTO_DIR + file.get_basename() + ".gltf"
	return auto if ResourceLoader.exists(auto) else ""


## Every prop under `root` (or `root` itself) shows its kit model in place of its Synty one: same tile, turn and blocking (the
## prop node is untouched; only what it draws is swapped). Kit models are in tiles already (16 Blockbench units = 1). They
## hang under the prop's own model node, so the see-through fade in front of units reaches them. Returns how many props
## were swapped. A prop with any model missing keeps its Synty one.
static func swap(root: Node) -> int:
	var swapped := 0
	var props: Array[Node] = [root]
	props.append_array(root.find_children("*", "Node3D", true, false))
	for prop in props:
		var drawn = prop.get("_model_root")
		if not (drawn is Node3D) or (drawn as Node3D).has_node("Kit"):
			continue
		var model := String(prop.get("model"))
		var pieces: Array = prop.get("pieces")
		var parts: Array = []   # [kit path, transform in prop space]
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
		if parts.is_empty() or parts.any(func(p: Array) -> bool: return String(p[0]).is_empty()):
			continue
		var host := drawn as Node3D
		for child in host.get_children():
			if child is Node3D:
				(child as Node3D).visible = false
		var kit := Node3D.new()
		kit.name = "Kit"
		kit.transform = host.transform.affine_inverse()   # the parts are in prop space, whatever the Synty model's scale
		host.add_child(kit)
		for p: Array in parts:
			var node := (load(String(p[0])) as PackedScene).instantiate() as Node3D
			node.transform = p[1]
			kit.add_child(node)
		_prepare(kit)
		swapped += 1
	return swapped


## Crisp texels, cut-out cards drawn from both sides, and the materials as surface overrides: synty_prop.gd set_ghost only
## fades those.
static func _prepare(kit: Node3D) -> void:
	for mi: MeshInstance3D in kit.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var m := mi.get_active_material(s) as BaseMaterial3D
			if m != null:
				m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				m.alpha_scissor_threshold = 0.5
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.set_surface_override_material(s, m)
