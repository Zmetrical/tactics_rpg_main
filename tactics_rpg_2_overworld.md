# tactics_rpg OVERWORLD / RUN MAP (scripts/run, data/run incl. prefab grids, scenes/run, overworld shaders)
Godot 4.7 tactics RPG. Packed source. Blank lines stripped; tscn/tres uid= and unique_id= removed.
Excluded: .git, .godot, addons/TileMapLayer3D (3rd-party), images, *.uid, *.import, *.tmp, tests, bake tools, preview scenes, historical docs.

## Files
- overworld_castle.md (83 tok)
- data/run/campaign_text.gd (836 tok)
- data/run/map_models.gd (2481 tok)
- data/run/map_pixels.gd (887 tok)
- data/run/overworld_anim.gd (1057 tok)
- data/run/overworld_bridges.gd (566 tok)
- data/run/overworld_debug_config.gd (437 tok)
- data/run/overworld_dressing.gd (1903 tok)
- data/run/overworld_flatten.gd (362 tok)
- data/run/overworld_palette.gd (598 tok)
- data/run/overworld_paths.gd (1884 tok)
- data/run/overworld_prefab.gd (598 tok)
- data/run/overworld_props.gd (883 tok)
- data/run/overworld_sites.gd (1795 tok)
- data/run/overworld_stamp.gd (1067 tok)
- data/run/overworld_strata.gd (401 tok)
- data/run/overworld_style.gd (4592 tok)
- data/run/overworld_underside.gd (697 tok)
- data/run/overworld_voxel.gd (446 tok)
- data/run/overworld_water.gd (877 tok)
- data/run/overworld_waterfall.gd (530 tok)
- data/run/prefabs/battle_banner.txt (200 tok)
- data/run/prefabs/battle_campfire.txt (126 tok)
- data/run/prefabs/battle_circle.txt (160 tok)
- data/run/prefabs/battle_signpost.txt (171 tok)
- data/run/prefabs/elite_braziers.txt (392 tok)
- data/run/prefabs/elite_tower.txt (304 tok)
- data/run/prefabs/fortress_a.txt (2612 tok)
- data/run/prefabs/fortress_b.txt (2239 tok)
- data/run/prefabs/fortress_c.txt (2813 tok)
- data/run/prefabs/ruin_arch.txt (129 tok)
- data/run/prefabs/ruin_circle.txt (234 tok)
- data/run/prefabs/ruin_terraces.txt (337 tok)
- data/run/prefabs/ruin_tower.txt (112 tok)
- data/run/prefabs/ruin_wall.txt (81 tok)
- data/run/prefabs/sample_hut.txt (219 tok)
- data/run/prefabs/shrine_a.txt (236 tok)
- data/run/prefabs/shrine_b.txt (385 tok)
- data/run/prefabs/shrine_c.txt (305 tok)
- data/run/prefabs/start_camp_a.txt (200 tok)
- data/run/prefabs/start_camp_b.txt (183 tok)
- data/run/prefabs/village_a.txt (1030 tok)
- data/run/prefabs/village_b.txt (840 tok)
- data/run/prefabs/village_c.txt (981 tok)
- docs/STATE.md (744 tok)
- scenes/run/battle.tscn (232 tok)
- scenes/run/campfire.tscn (430 tok)
- scenes/run/defeat.tscn (259 tok)
- scenes/run/encounter_card.tscn (1141 tok)
- scenes/run/map.tscn (232 tok)
- scenes/run/reward.tscn (526 tok)
- scenes/run/run_map.tscn (539 tok)
- scenes/run/shop.tscn (424 tok)
- scenes/run/title.tscn (380 tok)
- scenes/run/victory.tscn (259 tok)
- scripts/run/campfire_logic.gd (163 tok)
- scripts/run/campfire_screen.gd (381 tok)
- scripts/run/encounter_builder.gd (959 tok)
- scripts/run/end_screen.gd (569 tok)
- scripts/run/loot.gd (1036 tok)
- scripts/run/map_furniture.gd (2559 tok)
- scripts/run/map_generator.gd (2104 tok)
- scripts/run/map_layout.gd (4209 tok)
- scripts/run/map_plate.gd (1123 tok)
- scripts/run/map_top_bar.gd (1681 tok)
- scripts/run/overworld/island_height.gd (61 tok)
- scripts/run/overworld/island_mask.gd (61 tok)
- scripts/run/overworld/overworld_anim_debug.gd (564 tok)
- scripts/run/overworld/overworld_cache.gd (201 tok)
- scripts/run/overworld/overworld_debug.gd (847 tok)
- scripts/run/overworld/overworld_dressing_debug.gd (931 tok)
- scripts/run/overworld/overworld_path_dots.gd (608 tok)
- scripts/run/overworld/overworld_path_ghost.gd (917 tok)
- scripts/run/overworld/overworld_paths_debug.gd (1397 tok)
- scripts/run/overworld/overworld_sites_debug.gd (2225 tok)
- scripts/run/overworld/overworld_slice.gd (1444 tok)
- scripts/run/overworld/voxel_grid.gd (427 tok)
- scripts/run/overworld_anim.gd (2331 tok)
- scripts/run/overworld_bridges.gd (3475 tok)
- scripts/run/overworld_decor.gd (10575 tok)
- scripts/run/overworld_dressing.gd (5829 tok)
- scripts/run/overworld_flatten.gd (3653 tok)
- scripts/run/overworld_headroom.gd (659 tok)
- scripts/run/overworld_island.gd (4915 tok)
- scripts/run/overworld_layout.gd (5784 tok)
- scripts/run/overworld_mesas.gd (5190 tok)
- scripts/run/overworld_paths.gd (6047 tok)
- scripts/run/overworld_pathvox.gd (5146 tok)
- scripts/run/overworld_prefab.gd (3675 tok)
- scripts/run/overworld_prop_variants.gd (5737 tok)
- scripts/run/overworld_scatter.gd (1987 tok)
- scripts/run/overworld_sites.gd (10510 tok)
- scripts/run/overworld_stamp.gd (7237 tok)
- scripts/run/overworld_style.gd (4541 tok)
- scripts/run/overworld_terrain.gd (17403 tok)
- scripts/run/overworld_underside.gd (2388 tok)
- scripts/run/overworld_voxel_terrain.gd (10462 tok)
- scripts/run/overworld_water.gd (5494 tok)
- scripts/run/overworld_waterfall.gd (2653 tok)
- scripts/run/reward_screen.gd (981 tok)
- scripts/run/run_flow.gd (154 tok)
- scripts/run/run_map.gd (330 tok)
- scripts/run/run_map_view.gd (14078 tok)
- scripts/run/run_state.gd (310 tok)
- scripts/run/run_tuning.gd (1211 tok)
- scripts/run/run_ui.gd (249 tok)
- scripts/run/shop_logic.gd (439 tok)
- scripts/run/shop_screen.gd (670 tok)
- scripts/run/stub_screen.gd (148 tok)
- scripts/run/voxel_chunk_mesher.gd (1996 tok)
- scripts/run/voxel_chunk_view.gd (1538 tok)
- scripts/run/voxel_world.gd (1530 tok)
- scripts/run/voxel_world_fill.gd (201 tok)
- shaders/overworld_smoke.gdshader (529 tok)
- shaders/overworld_voxel_anim.gdshader (582 tok)

=== overworld_castle.md ===
```md
Fog of War

More
Caves/Tunnel
Mountains

Darksouls style Map Design

Roaming Encounter
Soldies/Sleeping Troll

Quest/Bounty

Sub Meter
Potions/

Towers
Castles
Ruins

Wall Checkpoints
Bridges

Not just fab but scenery(Elite)
Goblin Camps
Cave Waterfall

Stairs Fixes on Mountains
Path not making sense
Non encounter
Secret pathways
```

=== data/run/campaign_text.gd ===
```gdscript
extends RefCounted
## Campaign text for the run map: what the player reads on arriving at a room. Data only.
## A line comes from the room's type (what is here) and one from the biome around it (where it is).
## Room types are the lowercase RunMap.NodeType names; biomes are OverworldStyle.BIOME_NAMES.
## Room type -> lines about the room. 3-4 each.
const ROOM_LINES := {
	"battle": [
		"Fresh tracks cross the ground, and they are not yours.",
		"Something stirs ahead. Steel rattles in the quiet.",
		"The way is blocked by those who mean to hold it.",
	],
	"elite": [
		"Whatever lives here has not lost a fight in a long time.",
		"The ground is scarred. Nothing small made these marks.",
		"A hard silence hangs over the place, like a held breath.",
		"Lesser creatures keep their distance from this spot.",
	],
	"campfire": [
		"A ring of stones, still warm, waits for a fire.",
		"The wind drops here, and the ground is dry and soft.",
		"Someone left firewood stacked beside the old ashes.",
	],
	"shop": [
		"A lone trader has spread a worn cloth across the ground.",
		"A cart sits by the road, its wares laid out in rows.",
		"Lanterns and bundles hang from a wagon. The seller waves you over.",
	],
	"boss": [
		"The road ends here. Everything that came before led to this.",
		"The air is heavy and the land is bare. Nothing else will move.",
		"A shadow much larger than any you have met falls across the ground.",
		"There is no path beyond this place, and no way to go around.",
	],
}
## Room type -> the one-line outcome shown with it.
const OUTCOME_LINES := {
	"battle": "Prepare for battle",
	"elite": "Something powerful waits here",
	"campfire": "A place to rest",
	"shop": "Goods for sale",
	"boss": "The final stand",
}
## Biome -> 2 opening lines.
const BIOME_LINES := {
	"meadow": [
		"The grass is long and bright, and the wind carries it in waves.",
		"Open ground stretches in every direction under a wide sky.",
	],
	"forest": [
		"The trees press close and the light turns green.",
		"Branches knit overhead, and every step falls soft on old leaves.",
	],
	"rock": [
		"Bare stone rises on all sides, cold and grey.",
		"Loose rock shifts underfoot, and your footsteps echo off the cliffs.",
	],
}
## One biome line and one room line for a room of `room_type` standing in `biome`. The biome line is drawn first,
## then the room line, so the same rng state, room type and biome always give the same result.
## Returns {title, text, outcome}: title is the room type's name ("Battle"), text is both lines, outcome is the
## room type's outcome line. Unknown room type or biome: push_warning and an empty entry for that part.
static func pick(room_type: String, biome: String, rng: RandomNumberGenerator) -> Dictionary:
	var parts: PackedStringArray = []
	if BIOME_LINES.has(biome):
		var lines: Array = BIOME_LINES[biome]
		parts.append(lines[rng.randi_range(0, lines.size() - 1)])
	else:
		push_warning("CampaignText: unknown biome '%s'" % biome)
	if not ROOM_LINES.has(room_type):
		push_warning("CampaignText: unknown room type '%s'" % room_type)
		return {"title": "", "text": " ".join(parts), "outcome": ""}
	var room: Array = ROOM_LINES[room_type]
	parts.append(room[rng.randi_range(0, room.size() - 1)])
	return {"title": room_type.capitalize(), "text": " ".join(parts), "outcome": OUTCOME_LINES[room_type]}
```

=== data/run/map_models.gd ===
```gdscript
extends RefCounted
## Voxel-style 3D props for the overworld, never hand-authored: MapModels.make(kind) returns one ArrayMesh per
## kind. If res://art/map/<kind>.glb exists, its first mesh is used. Otherwise a placeholder is built from a box
## spec [size, centre, palette colour], all boxes merged into one mesh, flat vertex colours, no texture.
## Scale: 1 cell = 1 unit, the base sits on y = 0 and the model is centred on x / z. Draw it with a MultiMesh.
## Colours are the key colours of map_pixels.gd (gbc_palette.gd shades), nothing else.
## Kinds now: pine, tree, spire (props), stones, arch, tower, skull (landmarks, one each per map), boulder and flowers (micro props).
## Step 7b adds blossom, bush, fence, lantern, mushroom (single placeholder models; the seeded variants come with 7a, OverworldDressing scales them by tier).
const MapPixels = preload("res://data/run/map_pixels.gd")
const GLB_DIR := "res://art/map/"
static var _cache := {}
## The ArrayMesh for `kind` ("pine", "tree", "spire", "stones", "arch", "tower", "skull", "boulder", "flowers", "blossom", "bush", "fence", "lantern" or "mushroom"), cached. null for an unknown kind.
static func make(kind: String) -> ArrayMesh:
	if _cache.has(kind):
		return _cache[kind]
	var mesh := _from_glb(kind)
	if mesh == null:
		var boxes := _spec(kind)
		if boxes.is_empty():
			push_error("MapModels.make: unknown kind '%s'" % kind)
			return null
		mesh = _merge(boxes)
	_cache[kind] = mesh
	return mesh
## Box specs: [size Vector3, centre Vector3 (base of the model at y = 0), Color].
static func _spec(kind: String) -> Array:
	var k := MapPixels.key_colors()
	var leaf: Color = k["g"]
	var trunk: Color = k["t"]
	var stone: Color = k["r"]
	var pale: Color = k["w"]
	var ink: Color = k["o"]
	var yellow: Color = k["l"]
	match kind:
		"pine":   # trunk + 3 shrinking tiers
			return [
				[Vector3(0.2, 0.3, 0.2), Vector3(0.0, 0.15, 0.0), trunk],
				[Vector3(0.8, 0.25, 0.8), Vector3(0.0, 0.425, 0.0), leaf.darkened(0.25)],
				[Vector3(0.6, 0.25, 0.6), Vector3(0.0, 0.675, 0.0), leaf],
				[Vector3(0.4, 0.25, 0.4), Vector3(0.0, 0.925, 0.0), leaf.lightened(0.1)],
			]
		"tree":   # trunk + one cube
			return [
				[Vector3(0.2, 0.4, 0.2), Vector3(0.0, 0.2, 0.0), trunk],
				[Vector3(0.7, 0.6, 0.7), Vector3(0.0, 0.7, 0.0), leaf],
			]
		"spire":  # 3 stacked tapering boxes
			return [
				[Vector3(1.2, 0.9, 1.2), Vector3(0.0, 0.45, 0.0), stone.darkened(0.15)],
				[Vector3(0.8, 0.9, 0.8), Vector3(0.0, 1.35, 0.0), stone],
				[Vector3(0.4, 0.9, 0.4), Vector3(0.0, 2.25, 0.0), pale],
			]
		"stones":  # a tall standing stone ringed by four shorter ones
			return [
				[Vector3(0.3, 1.3, 0.3), Vector3(0.0, 0.65, 0.0), stone],
				[Vector3(0.3, 0.2, 0.3), Vector3(0.0, 1.4, 0.0), pale],
				[Vector3(0.22, 0.7, 0.22), Vector3(-0.35, 0.35, -0.3), stone.darkened(0.15)],
				[Vector3(0.22, 0.9, 0.22), Vector3(0.35, 0.45, -0.3), stone],
				[Vector3(0.22, 0.6, 0.22), Vector3(-0.3, 0.3, 0.35), stone],
				[Vector3(0.22, 0.8, 0.22), Vector3(0.3, 0.4, 0.35), stone.darkened(0.15)],
			]
		"arch":   # two pillars, a lintel and a tuft of grass on top
			return [
				[Vector3(0.25, 1.2, 0.35), Vector3(-0.4, 0.6, 0.0), stone],
				[Vector3(0.25, 1.2, 0.35), Vector3(0.4, 0.6, 0.0), stone],
				[Vector3(1.05, 0.25, 0.35), Vector3(0.0, 1.325, 0.0), pale],
				[Vector3(0.4, 0.1, 0.3), Vector3(0.0, 1.5, 0.0), leaf],
			]
		"tower":  # base, shaft, battlement with four merlons and a dark window
			return [
				[Vector3(0.9, 0.5, 0.9), Vector3(0.0, 0.25, 0.0), stone.darkened(0.15)],
				[Vector3(0.6, 1.4, 0.6), Vector3(0.0, 1.2, 0.0), stone],
				[Vector3(0.8, 0.25, 0.8), Vector3(0.0, 2.025, 0.0), pale],
				[Vector3(0.2, 0.2, 0.2), Vector3(-0.3, 2.25, -0.3), pale],
				[Vector3(0.2, 0.2, 0.2), Vector3(0.3, 2.25, -0.3), pale],
				[Vector3(0.2, 0.2, 0.2), Vector3(-0.3, 2.25, 0.3), pale],
				[Vector3(0.2, 0.2, 0.2), Vector3(0.3, 2.25, 0.3), pale],
				[Vector3(0.2, 0.3, 0.08), Vector3(0.0, 1.3, 0.3), ink],
			]
		"skull":  # a stone mound under a bone-pale skull with dark eye sockets
			return [
				[Vector3(1.0, 0.35, 1.0), Vector3(0.0, 0.175, 0.0), stone.darkened(0.15)],
				[Vector3(0.5, 0.25, 0.5), Vector3(0.0, 0.475, 0.0), pale.darkened(0.15)],
				[Vector3(0.7, 0.5, 0.6), Vector3(0.0, 0.85, 0.0), pale],
				[Vector3(0.16, 0.16, 0.08), Vector3(-0.17, 0.9, 0.3), ink],
				[Vector3(0.16, 0.16, 0.08), Vector3(0.17, 0.9, 0.3), ink],
				[Vector3(0.1, 0.12, 0.08), Vector3(0.0, 0.7, 0.3), ink],
			]
		"boulder":  # a lumpy rock: body, a lighter top and one small stone beside it
			return [
				[Vector3(0.6, 0.4, 0.5), Vector3(0.0, 0.2, 0.0), stone.darkened(0.1)],
				[Vector3(0.4, 0.2, 0.35), Vector3(-0.05, 0.5, 0.0), stone],
				[Vector3(0.25, 0.2, 0.25), Vector3(0.3, 0.1, 0.25), stone.darkened(0.25)],
			]
		"flowers":  # a low grass patch with five stems, blossoms alternating yellow and pale
			return [
				[Vector3(0.6, 0.06, 0.6), Vector3(0.0, 0.03, 0.0), leaf.darkened(0.2)],
				[Vector3(0.04, 0.2, 0.04), Vector3(-0.25, 0.16, -0.2), leaf],
				[Vector3(0.12, 0.1, 0.12), Vector3(-0.25, 0.31, -0.2), yellow],
				[Vector3(0.04, 0.2, 0.04), Vector3(0.2, 0.16, -0.25), leaf],
				[Vector3(0.12, 0.1, 0.12), Vector3(0.2, 0.31, -0.25), pale],
				[Vector3(0.04, 0.2, 0.04), Vector3(0.0, 0.16, 0.05), leaf],
				[Vector3(0.12, 0.1, 0.12), Vector3(0.0, 0.31, 0.05), yellow],
				[Vector3(0.04, 0.2, 0.04), Vector3(-0.2, 0.16, 0.25), leaf],
				[Vector3(0.12, 0.1, 0.12), Vector3(-0.2, 0.31, 0.25), pale],
				[Vector3(0.04, 0.2, 0.04), Vector3(0.28, 0.16, 0.2), leaf],
				[Vector3(0.12, 0.1, 0.12), Vector3(0.28, 0.31, 0.2), yellow],
			]
		"blossom":  # trunk under a chunky cluster of green cubes (was lavender / pink; green like the round tree, see overworld_props.gd BLOSSOM_RAMPS)
			var lo := leaf.lightened(0.08)
			var hi := leaf.lightened(0.18)
			return [
				[Vector3(0.2, 0.4, 0.2), Vector3(0.0, 0.2, 0.0), trunk],
				[Vector3(0.8, 0.5, 0.8), Vector3(0.0, 0.65, 0.0), leaf],
				[Vector3(0.5, 0.4, 0.5), Vector3(0.0, 1.05, 0.0), hi],
				[Vector3(0.4, 0.35, 0.4), Vector3(-0.38, 0.55, 0.2), lo],
				[Vector3(0.4, 0.35, 0.4), Vector3(0.36, 0.8, -0.22), hi],
				[Vector3(0.3, 0.3, 0.3), Vector3(0.1, 0.95, 0.38), lo],
			]
		"bush":  # three overlapping leaf cubes
			return [
				[Vector3(0.6, 0.35, 0.6), Vector3(0.0, 0.175, 0.0), leaf.darkened(0.1)],
				[Vector3(0.4, 0.25, 0.4), Vector3(0.1, 0.45, 0.0), leaf],
				[Vector3(0.3, 0.2, 0.3), Vector3(-0.2, 0.15, 0.25), leaf.lightened(0.1)],
			]
		"fence":  # one cell long along x: two posts and two rails
			return [
				[Vector3(0.1, 0.5, 0.1), Vector3(-0.45, 0.25, 0.0), trunk],
				[Vector3(0.1, 0.5, 0.1), Vector3(0.45, 0.25, 0.0), trunk],
				[Vector3(1.0, 0.08, 0.06), Vector3(0.0, 0.2, 0.0), trunk.lightened(0.15)],
				[Vector3(1.0, 0.08, 0.06), Vector3(0.0, 0.4, 0.0), trunk.lightened(0.15)],
			]
		"lantern":  # post, lit box, dark cap
			return [
				[Vector3(0.1, 0.7, 0.1), Vector3(0.0, 0.35, 0.0), trunk],
				[Vector3(0.22, 0.22, 0.22), Vector3(0.0, 0.81, 0.0), yellow],
				[Vector3(0.3, 0.06, 0.3), Vector3(0.0, 0.95, 0.0), ink],
			]
		"mushroom":  # two red caps on pale stems
			var red: Color = k["n"]
			return [
				[Vector3(0.1, 0.2, 0.1), Vector3(0.0, 0.1, 0.0), pale],
				[Vector3(0.34, 0.14, 0.34), Vector3(0.0, 0.27, 0.0), red],
				[Vector3(0.07, 0.12, 0.07), Vector3(0.22, 0.06, 0.15), pale],
				[Vector3(0.2, 0.09, 0.2), Vector3(0.22, 0.165, 0.15), red],
			]
	return []
## First MeshInstance3D mesh of res://art/map/<kind>.glb, or null when the file is missing or has no mesh.
static func _from_glb(kind: String) -> ArrayMesh:
	var path := GLB_DIR + kind + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var root := scene.instantiate()
	var found: ArrayMesh = null
	var todo: Array[Node] = [root]
	while not todo.is_empty() and found == null:
		var n: Node = todo.pop_front()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh is ArrayMesh:
			found = (n as MeshInstance3D).mesh
		todo.append_array(n.get_children())
	root.free()
	return found
## All boxes in one surface: five faces each (the bottom is never seen), flat vertex colours, lit.
static func _merge(boxes: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in boxes:
		var size: Vector3 = b[0]
		var c: Vector3 = b[1]
		var col: Color = b[2]
		var lo := c - size * 0.5
		var hi := c + size * 0.5
		_quad(st, Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(lo.x, hi.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3.UP, col)
		_quad(st, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3.FORWARD, col)
		_quad(st, Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3.BACK, col)
		_quad(st, Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, hi.y, hi.z), Vector3.LEFT, col)
		_quad(st, Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z), Vector3.RIGHT, col)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.metallic_specular = 0.0
	st.set_material(mat)
	return st.commit()
## Quad a, b / c, d (rows) facing `outward`; the winding is flipped if needed (Godot front faces are clockwise).
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward: Vector3, col: Color) -> void:
	_tri(st, a, b, c, outward, col)
	_tri(st, b, d, c, outward, col)
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3, col: Color) -> void:
	if (b - a).cross(c - a).dot(outward) > 0.0:
		var t := b
		b = c
		c = t
	for v in [a, b, c]:
		st.set_color(col)
		st.set_normal(outward)
		st.add_vertex(v)
```

=== data/run/map_pixels.gd ===
```gdscript
extends RefCounted
## Tiny pixel-art strings for the overworld's trees and rocks (and the map's compass), turned into textures at runtime.
## One character = one pixel; '.' is transparent. Colours come from gbc_palette.gd (see key_colors()).
## Drawn at Stage3D.PIXEL_SIZE (1/16 world unit per pixel), like the unit sprites.
const Palette = preload("res://ui/theme/gbc_palette.gd")
## 12 x 16: two-tier crown (o outline, g leaf, l highlight) on a trunk (t).
const TREE: PackedStringArray = [
	"....oooo....",
	"..oogllgoo..",
	".ogglgggggo.",
	"oggggggglggo",
	"ogglgggggggo",
	".oggggggggo.",
	"..oooooooo..",
	".oggglggggo.",
	"oggggggglggo",
	".oooooooooo.",
	"....otto....",
	"....otto....",
	"....otto....",
	"....otto....",
	"...otttto...",
	"...oooooo...",
]
## 10 x 8: o outline, w light face, r body.
const ROCK: PackedStringArray = [
	"...oooo...",
	"..owwwrro.",
	".owwwrrrro",
	"owwrrrrrro",
	"orrrrrrrro",
	"orrrrrrrro",
	"orrrrrrroo",
	".oooooooo.",
]
## 16 x 16 placeholder compass, north up: o ring, w face, n north needle (red), r south needle, o hub.
const COMPASS: PackedStringArray = [
	".......oo.......",
	"....ooowwooo....",
	"...owwwnnwwwo...",
	"..owwwwnnwwwwo..",
	".owwwwnnnnwwwwo.",
	".owwwwnnnnwwwwo.",
	".owwwnnnnnnwwwo.",
	"owwwwnnoonnwwwwo",
	"owwwwrroorrwwwwo",
	".owwwrrrrrrwwwo.",
	".owwwwrrrrwwwwo.",
	".owwwwrrrrwwwwo.",
	"..owwwwrrwwwwo..",
	"...owwwrrwwwo...",
	"....ooowwooo....",
	".......oo.......",
]
## 32 x 14 mist cloud, drawn translucent: m body, b paler fringe. Ragged outline, nothing touches the sprite's
## border and no edge runs straight for more than 3 pixels.
const MIST: PackedStringArray = [
	"................................",
	"..............b.b...............",
	"...........bbbmbmb..............",
	".......bb.bmmmmmmmbbb...........",
	".....bbmmbmmmmmmmmmmmbbb........",
	"....bmmmmmmmmmmmmmmmmmmmbb......",
	"....bmmmmmmmmmmmmmmmmmmmmb.bbb..",
	"...bbmmmmmmmmmmmmmmmmmmmmmbmb...",
	".....bmmmmmbmmmmmmmmmmmmmmmb....",
	"....bmmmmmb.bmbmmmmmmmbmmbb.b...",
	".....bmmmb...b.bbbmmmb.bb.......",
	"......bbb.........bbb...........",
	"................................",
	"................................",
]
static var _cache := {}
## Texture of a named sprite: "tree", "rock", "compass" or "mist" (cached, use nearest filtering). null for an unknown name.
static func sprite(kind: String) -> ImageTexture:
	match kind:
		"tree":
			return texture(TREE)
		"rock":
			return texture(ROCK)
		"compass":
			return texture(COMPASS)
		"mist":
			return texture(MIST)
	push_error("MapPixels.sprite: unknown sprite '%s'" % kind)
	return null
## char -> Color. Palette colours only; the trunk is the palette's orange pushed dark.
static func key_colors() -> Dictionary:
	return {
		"o": Palette.INK,
		"g": Palette.HP_GREEN,
		"l": Palette.HP_YELLOW,
		"t": Palette.ARMOR_SHRED.darkened(0.5),
		"w": Palette.DISABLED_FILL,
		"r": Palette.INK_LIGHT,
		"n": Palette.HP_RED,
		"m": Palette.PANEL,
		"b": Palette.BG,
	}
## ImageTexture for TREE or ROCK (cached). Use with nearest filtering.
static func texture(rows: PackedStringArray) -> ImageTexture:
	var key := rows[0] + str(rows.size())
	if _cache.has(key):
		return _cache[key]
	var colors := key_colors()
	var img := Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in rows.size():
		var row := rows[y]
		for x in row.length():
			var ch := row[x]
			if colors.has(ch):
				img.set_pixel(x, y, colors[ch])
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex
```

=== data/run/overworld_anim.gd ===
```gdscript
extends RefCounted
## Step 7c tunables: cheap animation of the overworld (scripts/run/overworld_anim.gd, shaders/overworld_voxel_anim.gdshader,
## shaders/overworld_smoke.gdshader, scripts/run/map_furniture.gd for the mist). Distances are world units (1 unit = 4 voxels), times are seconds.
## Nothing here changes geometry or the voxel hash: water, waterfall and foam are animated in the chunk shader only.
# --- toggle ---
const ENABLED := true                 # false = everything starts frozen (water, waterfalls) and no smoke is built
const KEY := KEY_F1                   # debug: animation on / off, prints the draw calls of the last frame
const REPORT_ON_START := true         # after the map opens: measure draw calls with animation on and off, print both
const REPORT_FRAMES := 3              # frames to wait before each measurement
# --- water shimmer (WATER top faces): slow diagonal bands in 3 brightness steps + short white glints on single voxels ---
const WAVE_SPEED := 1.4               # radians per second
const WAVE_AMP := 0.07                # +- brightness of the bands
const SPARKLE_RATE := 3.0             # glint cells are re-rolled this many times per second
const SPARKLE_DENSITY := 0.03         # share of water voxels lit at one time
const SPARKLE_MIX := 0.5              # how far a lit voxel goes to white
# --- waterfall flow (FALL faces): lighter streaks run down the sheet, each column at its own speed ---
const FALL_SPEED := 9.0               # voxels per second
const FALL_PERIOD := 5.0              # voxels between two streaks
const FALL_DUTY := 0.38               # share of the period that is lit
const FALL_AMP := 0.22                # how far a lit voxel goes to white
# --- foam (FOAM faces): voxels flicker between the two tones ---
const FOAM_RATE := 4.0
const FOAM_DIP := 0.10                # darker by this much on a dim tick
# --- smoke: one MultiMeshInstance3D of voxel-sized cubes, moved and faded in the vertex shader (1 draw call) ---
const SMOKE_SALT := 0x53304B45
const SMOKE_LIFE := 3.4               # seconds from emitter to gone
const SMOKE_RISE := 1.5               # units the puff climbs in its life
const SMOKE_WIND := Vector2(0.8, 0.6) # same direction as the mist (map_furniture.gd MIST_WIND)
const SMOKE_DRIFT := 0.8              # units the puff leans along the wind in its life
const SMOKE_WOBBLE := 0.10
const SMOKE_SIZE_FROM := 0.7          # cube scale at birth / at death (1 = one voxel)
const SMOKE_SIZE_TO := 1.9
const SMOKE_ALPHA := 0.6
const PUFFS_CHIMNEY := 4
const PUFFS_FIRE := 5
const SMOKE_PER_ENTRY_MAX := 4        # emitters kept per site (a village with more chimneys keeps the first ones in column order)
const SMOKE_CHIMNEY_FROM := Color("f4f1ec")
const SMOKE_CHIMNEY_TO := Color("c9c9d0")
const SMOKE_FIRE_EMBER := Color("ffa040")
const SMOKE_FIRE_FROM := Color("8c8782")
const SMOKE_FIRE_TO := Color("c4c2c0")
## Prefab name -> how its smoke sources are found in the stamped voxels (scripts/run/overworld_anim.gd find_emitters):
##   chimney      a STONE column top that stands higher than a ROOF voxel next to it
##   fire         every ROOF voxel on top of a WOOD / STONE voxel with air on its four sides (campfire flame, brazier flame)
##   fire_centre  the same, but only the flame nearest the middle of the footprint (the shrine's sacred flame, not its lanterns)
## Prefabs not listed here never smoke.
const SMOKE_RULES := {
	"village_a": "chimney", "village_b": "chimney", "village_c": "chimney",
	"battle_campfire": "fire", "start_camp_a": "fire", "elite_braziers": "fire", "elite_tower": "fire",
	"shrine_a": "fire_centre", "shrine_b": "fire_centre", "shrine_c": "fire_centre",
}
# --- mist (map_furniture.gd) adapted to the voxel island ---
## A mist track is dropped where the ground under its disc varies by more than this (a flat sprite over a cliff floats far above the foot).
const MIST_MAX_RELIEF := 2.0
## A cloud floats this far above the top of any prefab (house, tower, wall) its disc overlaps, so it never cuts through one.
const MIST_OBSTACLE_CLEAR := 0.3
## Land bounds are used as given, but a cloud's track keeps at most this share of the land width / depth as inset on each side.
const MIST_MAX_INSET_SHARE := 0.4
```

=== data/run/overworld_bridges.gd ===
```gdscript
extends RefCounted
## Step 5c-1 tunables: bridges and fords (scripts/run/overworld_bridges.gd). Heights and widths are voxels (VOXEL_SIZE 0.25, one cell = 4 voxels).
## A run of KIND_BRIDGE cells of a ROAD becomes a wooden bridge: a PLANK deck one voxel thick, level at the higher bank floor, with a railing
## along both outer edges. The same run on a TRAIL becomes a ford: FORD stepping stones one voxel above the water. The deck is level; the
## 1-voxel-per-step rule of the stairs does not apply across it (banks differ by at most Paths.BRIDGE_MAX_DH).
## --- Bridge (road) ---------------------------------------------------------------------------------------------------------
const RAIL_HEIGHT := 1                 # voxels above the deck floor: a solid rail along each outer column
const POST_HEIGHT := 2                 # voxels above the deck floor: a post every POST_EVERY voxels along the span
const POST_EVERY := 4
const POST_INSET := 0                  # 0 = rail and posts on the outermost deck column
## A bridge is not allowed to lie lower than this many voxels above the water surface under it (deck floor - water top).
const MIN_CLEARANCE := 1
## --- Ford (trail) ----------------------------------------------------------------------------------------------------------
## Stones are STONE_SIZE x STONE_SIZE voxel squares, one per STONE_PITCH voxels along the crossing, centred on the path, one voxel above the
## water surface. The bank voxel next to the first / last stone is the path itself.
const STONE_SIZE := 2
const STONE_PITCH := 3
const STONE_RISE := 1                  # voxels above the water surface
## --- Colours (lit per face in OverworldVoxelTerrain) -----------------------------------------------------------------------
const PLANK_TOP_COLOR := Color("b0804c")
const PLANK_ALT_COLOR := Color("a07242")     # speckle, ALT_PCT of the columns
const PLANK_SIDE_COLOR := Color("7a5430")
const RAIL_COLOR := Color("8a6038")
const FORD_COLORS: Array[Color] = [Color("a4a6b0"), Color("8c90a0")]
const ALT_PCT := 22
const SALT := 0x42524447
## Debug overlay colours (scripts/run/overworld/overworld_paths_debug.gd, bridge layer).
const DEBUG_BRIDGE_COLOR := Color(1.0, 1.0, 1.0, 0.9)
const DEBUG_FORD_COLOR := Color(0.2, 1.0, 0.4, 0.9)
```

=== data/run/overworld_debug_config.gd ===
```gdscript
extends RefCounted
## Tunables for the overworld harness (overworld_debug.gd, overworld_cache.gd).
const PRINT_TIMING := true
## Whole-build budget the brief asks for (interactive speed), milliseconds.
const BUDGET_MS := 2500.0
## Key that cycles OverworldDebug.Layer in the view (wired in a later phase).
const LAYER_KEY := KEY_F3
## Maps kept in the static cache; oldest dropped first.
const CACHE_MAX := 2
## Step 3c debug keys, read by scripts/run/overworld/overworld_slice.gd (node SliceDebug under the terrain).
## SLICE_KEY toggles the cross-section; SLICE_PREV_KEY / SLICE_NEXT_KEY move the cut one cell row (Shift: one voxel row).
## PROPS_KEY hides / shows props: decor (roads, trees), mist, room markers, party token.
const SLICE_KEY := KEY_F7
const SLICE_PREV_KEY := KEY_BRACKETLEFT
const SLICE_NEXT_KEY := KEY_BRACKETRIGHT
const PROPS_KEY := KEY_F8
const SLICE_START_ON := false
const PROPS_START_HIDDEN := false
## Step 4a debug keys, read by scripts/run/overworld/overworld_sites_debug.gd (node SitesDebug under the terrain).
## SITES_KEY toggles the heatmap + chosen sites, SITES_TYPE_KEY cycles the heatmap through the site types (START .. BOSS).
const SITES_KEY := KEY_F9
const SITES_TYPE_KEY := KEY_F10
const SITES_START_ON := false
## Step 4c: the sites are always built when the map opens (they place and flatten the nodes); the debug view reuses that result. Unused otherwise.
const SITES_BUILD_ON_LOAD := true
## Step 5a debug key, read by scripts/run/overworld/overworld_paths_debug.gd (node PathsDebug under the terrain).
## PATHS_KEY toggles the routed paths coloured by class (ROAD / TRAIL; bridge, long rise, fallback marked) and prints the A* line of every edge.
const PATHS_KEY := KEY_F6
const PATHS_START_ON := false
```

=== data/run/overworld_dressing.gd ===
```gdscript
extends RefCounted
## Step 7b tunables: region placement + noise clumping of trees and props (scripts/run/overworld_dressing.gd, applied by overworld_decor.gd).
## All distances are cells unless noted. Heights are voxels (OverworldVoxel.VOXEL_SIZE world units each).
const Style = preload("res://data/run/overworld_style.gd")
## false = the old biome based pines / trees / spires / micro props are used instead.
const ENABLED := true
const SALT := 0x44525353
## Debug key (read by scripts/run/overworld/overworld_dressing_debug.gd): cycles dressing on / dressing hidden / exclusion map.
const DEBUG_KEY := KEY_F2
## One MultiMeshInstance3D per species and chunk of CHUNK_CELLS x CHUNK_CELLS cells.
const CHUNK_CELLS := 16
## Offset of a prop inside its cell, +- this many cells (props never leave their cell).
const JITTER := 0.15
## Species -> MapModels kind (data/run/map_models.gd). A tree takes one of the SCALE_TIERS (height / width factor) by a seeded roll and never
## gets the same species AND tier as its west or north neighbour.
const SPECIES: Array[String] = ["round", "pine", "blossom", "bush", "flowers", "boulder", "fence", "lantern", "mushroom", "stones"]
const MODEL_OF := {
	"round": "tree", "pine": "pine", "blossom": "blossom", "bush": "bush", "flowers": "flowers", "boulder": "boulder",
	"fence": "fence", "lantern": "lantern", "mushroom": "mushroom", "stones": "stones",
}
const TREE_SPECIES: Array[String] = ["pine", "round", "blossom"]
const SCALE_TIERS: Array[float] = [0.85, 1.0, 1.2]
## Exclusions: a prop never stands on water, never on a cell closer than these many cells to:
const PATH_RING := 1       # path columns of the voxel path plan (roads, trails, stairs, tunnel mouths)
const BRIDGE_RING := 1     # bridge / ford cells
const FOOT_RING := 2       # site footprints (layout rooms and stamp plan footprints)
const STAMP_RING := 1      # every other stamped column (prefab voxels, skirts, connector paint, ruins)
## Steep faces: a cell with a land neighbour (4-way) at least STEEP_VOX voxels HIGHER is the foot of a cliff and stays empty; so does a cell
## flagged flat_wall (retaining wall). A cell with a neighbour at least STEEP_VOX voxels LOWER (or the sea) is a lip: only LIP_SPECIES stand there.
const STEEP_VOX := 3
const LIP_SPECIES: Array[String] = ["bush", "flowers", "pine", "round"]
## Noise
const CLUMP_FREQ := 0.16       # tree clump noise, about 5-6 cell clumps
const CLUMP_OCTAVES := 2
const CLEAR_FREQ := 0.055      # clearing noise, big soft patches
const SPECIES_FREQ := 0.11     # species mix noise (smooth: neighbours tend to share a species, a seeded roll mixes them)
const SPECIES_ROLL_W := 0.3    # share of the species pick that comes from the per-cell roll
const FIELD_FREQ := 0.09
const BANK_REACH := 3          # cells from water that count as a bank
const SCORE_JITTER := 0.12     # per-cell roll added to the clump score
## Camps (DEEP_FOREST): round clearings with a ring of boulders.
const CAMP_PER_CELLS := 450    # one camp per this many cells of a forest group (at least one when the group has CAMP_MIN_CELLS)
const CAMP_MIN_CELLS := 120
const CAMP_RADIUS := 3
const CAMP_SPACING := 12
const CAMP_TRIES := 40
## Standing stones (LAVENDER_GROVE): cells between two stone groups.
const STONES_SPACING := 7
## Village basin fields: rows of flowers.
const FIELD_SHARE := 0.30      # share of the group's cells that become field (tree cells and exclusions drop out)
const FIELD_MIN_NEIGHBOURS := 1   # a field cell with fewer field neighbours (4-way) is dropped
## Lanterns: just outside the footprint ring, in VILLAGE_BASIN and LAVENDER_GROVE.
const LANTERN_CHANCE := 0.10
const LANTERN_SPACING := 4
## Group = region kind (Style.REGION_*), GROUP_MESA = any cell with a mesa id (mesa tops and rims, whatever the region says).
const GROUP_MESA := 6
const GROUP_NAMES: Array[String] = ["DEEP_FOREST", "CLIFF_TERRACES", "RIVER_VALLEY", "LAVENDER_GROVE", "VILLAGE_BASIN", "RUINED_HILL", "MESA_TOP"]
## Groups the test reads as "lowland" (tree cover LOWLAND_MIN .. LOWLAND_MAX) and the mesa tops (at most MESA_MAX).
const LOWLAND_GROUPS: Array[int] = [Style.REGION_DEEP_FOREST, Style.REGION_RIVER_VALLEY]
const LOWLAND_MIN := 0.45
const LOWLAND_MAX := 0.60
const MESA_MAX := 0.08
## Groups smaller than this many dry cells are not asserted on by the test.
const TEST_MIN_CELLS := 60
## Per group profile.
##  cover        target share of the group's dry land cells that hold a tree (best clump score first, so exact up to what is free)
##  clear        share of the group's cells that become clearings (lowest clearing noise), no tree there
##  mix          tree species weights (normalised)
##  bank / lip   score bonus for bank cells / lip cells (0 = none); lip_trees: trees may stand on lips
##  bush, boulder, mushroom, flowers   chance per free cell (one prop per cell, in that order); flowers follow the clump noise
##  lip_flowers  chance of a flower on a lip cell (flower strips)
##  stones       standing stones per 100 cells of the group
##  fields       flower fields
const PROFILES := {
	Style.REGION_DEEP_FOREST: {
		"cover": 0.56, "clear": 0.14, "mix": {"pine": 0.45, "round": 0.40, "blossom": 0.15},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.10, "boulder": 0.015, "mushroom": 0.05, "flowers": 0.0, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
	Style.REGION_LAVENDER_GROVE: {
		"cover": 0.30, "clear": 0.0, "mix": {"pine": 0.10, "round": 0.20, "blossom": 0.70},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.03, "boulder": 0.0, "mushroom": 0.0, "flowers": 0.22, "lip_flowers": 0.0, "stones": 0.9, "fields": false,
	},
	Style.REGION_RIVER_VALLEY: {
		"cover": 0.52, "clear": 0.10, "mix": {"pine": 0.25, "round": 0.35, "blossom": 0.40},
		"bank": 0.5, "lip": 0.0, "lip_trees": false,
		"bush": 0.08, "boulder": 0.02, "mushroom": 0.0, "flowers": 0.03, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
	Style.REGION_CLIFF_TERRACES: {
		"cover": 0.10, "clear": 0.0, "mix": {"pine": 0.50, "round": 0.40, "blossom": 0.10},
		"bank": 0.0, "lip": 1.0, "lip_trees": true,
		"bush": 0.06, "boulder": 0.02, "mushroom": 0.0, "flowers": 0.02, "lip_flowers": 0.5, "stones": 0.0, "fields": false,
	},
	Style.REGION_VILLAGE_BASIN: {
		"cover": 0.06, "clear": 0.0, "mix": {"pine": 0.10, "round": 0.60, "blossom": 0.30},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.02, "boulder": 0.0, "mushroom": 0.0, "flowers": 0.0, "lip_flowers": 0.0, "stones": 0.0, "fields": true,
	},
	Style.REGION_RUINED_HILL: {
		"cover": 0.05, "clear": 0.0, "mix": {"pine": 0.30, "round": 0.40, "blossom": 0.30},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.07, "boulder": 0.08, "mushroom": 0.0, "flowers": 0.01, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
	GROUP_MESA: {
		"cover": 0.05, "clear": 0.0, "mix": {"pine": 0.30, "round": 0.40, "blossom": 0.30},
		"bank": 0.0, "lip": 0.0, "lip_trees": false,
		"bush": 0.06, "boulder": 0.05, "mushroom": 0.0, "flowers": 0.02, "lip_flowers": 0.0, "stones": 0.0, "fields": false,
	},
}
## Debug overlay colours of the exclusion map, by reason (REASON_* of scripts/run/overworld_dressing.gd).
const REASON_COLORS := {
	1: Color(0.25, 0.55, 1.0, 0.55),    # WATER
	2: Color(1.0, 0.55, 0.1, 0.55),     # PATH
	3: Color(1.0, 1.0, 1.0, 0.55),      # BRIDGE
	4: Color(0.9, 0.2, 0.9, 0.55),      # FOOT
	5: Color(0.95, 0.85, 0.2, 0.55),    # STAMP
	6: Color(0.9, 0.15, 0.15, 0.55),    # STEEP
	7: Color(0.4, 0.4, 0.4, 0.55),      # EDGE
}
const CLEAR_COLOR := Color(0.3, 1.0, 0.5, 0.35)
const LIP_COLOR := Color(0.3, 0.9, 0.9, 0.35)
const DEBUG_LIFT := 0.04
```

=== data/run/overworld_flatten.gd ===
```gdscript
extends RefCounted
## Step 4c tunables: flattening of the chosen sites (scripts/run/overworld_flatten.gd). Heights are voxels, cells are terrain cells.
## Cells of a footprint all take one height (cut / fill). A ring of APRON_CELLS cells around it is clamped to within APRON_STEP voxels
## of that height, so the ground reaches the platform in steps of at most 1-2 voxels. Where a cell was cut by more than WALL_MIN_CUT
## voxels, the faces of higher neighbours onto it are drawn as stone retaining wall (WALL_COLORS, two courses).
const APRON_CELLS := 1                 # must not exceed RING_CLEAR in data/run/overworld_sites.gd: that ring is guaranteed dry land
const APRON_STEP := 2                  # voxels the apron may differ from the flat height
const WALL_MIN_CUT := 1                # a cell cut by more than this is a wall cell
const MIN_FLAT := 1                    # lowest flat height (voxels): never at or under the sea plane
const CLIFF_DROP := 3                  # voxels; a footprint side is a cliff side when its outer ring is at least this much lower (or sea)
const SIDE_FRAC_NUM := 3               # a side is a cliff side when SIDE_FRAC_NUM / SIDE_FRAC_DEN of its ring cells drop
const SIDE_FRAC_DEN := 4
## Retaining wall face colours (lit per face by the voxel terrain). Courses alternate every WALL_COURSE_VOX voxels of height.
const WALL_COLORS: Array[Color] = [Color("9a9a9f"), Color("85858c")]
const WALL_COURSE_VOX := 2
```

=== data/run/overworld_palette.gd ===
```gdscript
extends RefCounted
## World colours of the voxel overworld. HUD / plates / Label3D keep gbc_palette; only world geometry reads this.
## Material ids index MATERIALS and are stored per top voxel in VoxelGrid.mat.
enum Mat { NONE, GRASS_MINT, GRASS_PINE, BLOSSOM, CLIFF_PEACH, STONE, WATER, COBBLE, DIRT }
const GRASS_MINT := [Color("a8dcb0"), Color("7cc494"), Color("54a874"), Color("3a8460"), Color("286248")]   # mint to deep pine
const LAVENDER := [Color("e4d4f4"), Color("c8aee8"), Color("a88cd0")]
const CLIFF_PEACH := [Color("f8d8c0"), Color("f0c0a0"), Color("e0a484"), Color("c88868")]                 # strata bands
const STONE := [Color("8c90a0"), Color("6c7288"), Color("50566c")]
const WATER := [Color("b0e0f4"), Color("80c4ec"), Color("5ca8dc")]
const COBBLE := [Color("f0e8dc"), Color("dcd4c8")]
const DIRT := [Color("7c5c3c"), Color("684c30")]
const SEA := Color("e8f4fc")
## Named single colours read by overworld_style.gd. Each repeats a step of the ramps above.
const GRASS_LIGHT := Color("a8dcb0")
const GRASS_MID := Color("7cc494")
const GRASS_DARK := Color("54a874")
const FOLIAGE_LIGHT := Color("3a8460")
const FOLIAGE_MID := Color("286248")
const STONE_LIGHT := Color("8c90a0")
const STONE_MID := Color("6c7288")
const STONE_DARK := Color("50566c")
const ROCK_DARK := Color("7c5c3c")
const WATER_MID := Color("80c4ec")
const WATER_DARK := Color("5ca8dc")
const FOAM_DARK := Color("f0e8dc")
## Grayscale gate: min luminance gap between path, ground, node and water ramps.
const MIN_LUMA_GAP := 0.08
static func luma(c: Color) -> float:
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
static func mean_luma(ramp: Array) -> float:
	var s := 0.0
	for c in ramp:
		s += luma(c)
	return s / float(ramp.size())
## Prints the separation of path (cobble, dirt), ground (mint), node (stone) and water. Returns true when
## every pair differs by at least MIN_LUMA_GAP.
static func grayscale_gate() -> bool:
	var named := {"cobble": COBBLE, "dirt": DIRT, "ground": GRASS_MINT, "stone": STONE, "water": WATER}
	var names := named.keys()
	names.sort()
	var ok := true
	for i in names.size():
		for j in range(i + 1, names.size()):
			var gap := absf(mean_luma(named[names[i]]) - mean_luma(named[names[j]]))
			var pass_ := gap >= MIN_LUMA_GAP
			ok = ok and pass_
			print("[palette] %s vs %s luma gap %.3f %s" % [names[i], names[j], gap, "ok" if pass_ else "TOO CLOSE"])
	return ok
```

=== data/run/overworld_paths.gd ===
```gdscript
extends RefCounted
## Step 5a tunables: path routing (scripts/run/overworld_paths.gd). Cells are terrain cells, heights are voxels (heights_vox).
## One cell step = the move between two 4-adjacent cells. Costs are path cost units; one plain flat step costs STEP_COST.
## Terrain steps are 0 or 3..6 voxels (Style.ISLAND_STEP_*), mesa faces 8..14, so MAX_STAIR_RISE = one terrace step.
## --- Cost ------------------------------------------------------------------------------------------------------------------
const STEP_COST := 1.0
const TURN_COST := 0.6                 # heading change: the wiggle of a path comes from this and the terrain terms, never from noise
## Rise per cell step |dh|. 0 = flat. 1..RISE_SMALL_MAX: cheap. RISE_SMALL_MAX+1..MAX_STAIR_RISE: stairs, expensive.
## Above MAX_STAIR_RISE: forbidden in the strict pass; later passes allow up to TUNNEL_MAX_RISE as kind LONG (step 5c: tunnel / switchback).
const RISE_SMALL_MAX := 2
const RISE_SMALL_COST := 0.5           # per voxel
const MAX_STAIR_RISE := 6
const RISE_LARGE_BASE := 2.0           # added once to a stair step
const RISE_LARGE_COST := 1.5           # per voxel above RISE_SMALL_MAX
const TUNNEL_MAX_RISE := 14            # = Style.MESA_RISE_MAX
const TUNNEL_BASE_COST := 12.0
const TUNNEL_COST := 3.0               # per voxel
## Terrain terms, added to a step onto a cell no earlier path uses.
const FOREST_COST := 0.8               # biome FOREST
const DEEP_FOREST_EXTRA := 0.5         # region DEEP_FOREST on top
const ROCK_COST := 0.3                 # biome ROCK
## Cell of an earlier path: the step costs STEP_COST * REUSE_MULT (rise included), terrain terms waived: paths merge.
## Keep <= 1: the A* heuristic assumes no step is cheaper than STEP_COST * REUSE_MULT.
const REUSE_MULT := 0.5
## A door cell an earlier path already leaves by costs this much per earlier use (spreads doors, still allows reuse).
const DOOR_REUSE_COST := 3.0
## Cells within FOREIGN_RING_CELLS of a footprint that is not one of the path's ends cost this much extra (never hard blocked).
const FOREIGN_RING_CELLS := 1
const FOREIGN_RING_COST := 2.0
## --- Water -----------------------------------------------------------------------------------------------------------------
## Water is never entered cell by cell. A straight run of 1..span water cells with dry land on the far side is one bridge move.
## Bank to bank height difference must be <= BRIDGE_MAX_DH. Cost = BRIDGE_BASE_COST + span * BRIDGE_CELL_COST (+ landing terrain term).
const MAX_BRIDGE_SPAN := 3
const MAX_BRIDGE_SPAN_RELAXED := 6     # last pass only
const BRIDGE_MAX_DH := 2
const BRIDGE_BASE_COST := 4.0
const BRIDGE_CELL_COST := 2.0
## --- Search ----------------------------------------------------------------------------------------------------------------
## First try inside both footprints grown by BOX_PAD cells, then the whole grid.
const BOX_PAD := 10
## --- Debug (overlay: scripts/run/overworld/overworld_paths_debug.gd) ------------------------------------------------------
const ROAD_COLOR := Color(1.0, 0.55, 0.1, 0.85)
const TRAIL_COLOR := Color(0.1, 0.85, 0.95, 0.85)
const BRIDGE_COLOR := Color(1.0, 1.0, 1.0, 0.9)
const LONG_COLOR := Color(1.0, 0.1, 0.8, 0.9)
const FALLBACK_COLOR := Color(1.0, 0.1, 0.1, 0.9)
const DEBUG_LIFT := 0.12
## --- Step 5c-2: tunnels (scripts/run/overworld_pathvox.gd, applied in overworld_voxel_terrain.gd) ----------------------------------------------
## A KIND_LONG step (rise above MAX_STAIR_RISE, only routed when no stair-able slope exists, pass 1) is a tunnel through the higher ground instead
## of an open trench: the stair floor is kept, TUNNEL_HEAD voxels of air are carved above it and the ground above stays as the roof. Switchbacks
## need no extra code: the strict A* pass (rise <= MAX_STAIR_RISE per step) already zigzags up terraces whenever it can; LONG is the fallback.
## A column is a tunnel column when it lies in the reach of a LONG step and the ground above the floor is at least TUNNEL_HEAD + TUNNEL_ROOF
## voxels thick. Where the ground is thinner (the mouth) the stair stays an open trench, so the portal is the end of the roof.
const TUNNEL_HEAD := 3                 # air voxels above the floor (the 5c-3 headroom rule needs 2)
const TUNNEL_ROOF := 1                 # ground voxels left above the air
const TUNNEL_REACH_EXTRA := 2          # path voxels beyond the stair (rise + landings) that still count as the LONG step's reach
## --- Step 5c-3: headroom + debug colours ------------------------------------------------------------------------------------
## Every walkable path voxel column (road / trail floor, bridge deck centre) has HEADROOM_VOX air voxels above it (scripts/run/overworld_headroom.gd).
## Props of the decor keep out of every cell a path column touches (the path plan's cells) plus one ring.
const HEADROOM_VOX := 2
## Overlay (F6, overworld_paths_debug.gd): stair steps and tunnel cells. Bridge / ford / long colours are above and in data/run/overworld_bridges.gd.
const STAIR_COLOR := Color(1.0, 0.95, 0.2, 0.85)
const TUNNEL_COLOR := Color(0.6, 0.3, 1.0, 0.9)
## --- Step 5c-4: path ghost (scripts/run/overworld/overworld_path_ghost.gd) -------------------------------------------------------------------
## Stairs are cut into the higher ground, so from the low side the plateau can hide them. The ghost redraws the floor of every cut column (and every
## tunnel column) as a see-through tan quad that ignores depth, so the path stays readable behind land. GHOST_KEY toggles it.
const GHOST_ENABLED := true
const GHOST_MIN_CUT := 2               # voxels of ground over the floor from which a column is drawn (1 = every shallow stair too)
const GHOST_ALPHA := 0.55
const GHOST_LIFT := 0.02               # world units over the floor
const GHOST_KEY := KEY_F4
## --- Step 5b: voxelized roads, trails, stairs (scripts/run/overworld_pathvox.gd) ---------------------------------------------
## Everything here is in voxels (VOXEL_SIZE 0.25, one terrain cell = 4 voxels). Paths are painted into the voxel columns as surface material
## (OverworldVoxel.ROAD / TRAIL), never raised. A height change is a stair of 1 voxel per step along the path (cut into the higher ground, so
## the unchanged columns beside it stand as side walls), with a flat landing after every LANDING_EVERY steps when there is room.
const ROAD_WIDTH_VOX := 8              # across the path, rounded down to an even number. 8 = 2 cells, 12 = 3 cells (CORE: roads 2-3 wide)
const TRAIL_WIDTH_VOX := 4             # 1 cell
const LANDING_EVERY := 4               # a flat landing after this many 1-voxel steps (only the room on the upper plateau is used)
const LANDING_LEN := 2                 # voxels long
## A stair that has to climb onto a flat site platform the approach cell does not reach (apron lower than the platform) is built UP in the
## approach columns, at most this many voxels above the terrain there. Beyond that a gap is left and check() reports it.
const FILL_MAX := 4
## Tan paint. Roads lighter, trails darker; risers / side faces take the face light and SIDE_DARKEN on top.
const ROAD_TOP_COLOR := Color("ecdcb2")
const ROAD_ALT_COLOR := Color("e2d0a2")    # speckle, ALT_PCT of the columns
const TRAIL_TOP_COLOR := Color("c3a46c")
const TRAIL_ALT_COLOR := Color("b79862")
const SIDE_DARKEN := 0.12
const ALT_PCT := 14
const SALT := 0x50415448
## Reachable / walked road tint (run_map_view.gd): a flat ribbon of the road's top columns this far above them, in world units.
const RIBBON_LIFT := 0.03
```

=== data/run/overworld_prefab.gd ===
```gdscript
extends RefCounted
## Step 6a tunables: prefab files (scripts/run/overworld_prefab.gd) and their preview (scenes/run/prefab_preview.tscn, scripts/tools/prefab_preview.gd).
## A prefab is one text file in DIR, see the header of scripts/run/overworld_prefab.gd for the format.
## Folder scanned by OverworldPrefab.load_dir(). Only files with extension EXT are read, sorted by file name.
## An exported build must include these files (Export > Resources > filters: data/run/prefabs/*).
const DIR := "res://data/run/prefabs"
const EXT := "txt"
## Print one line per loaded prefab (size, voxel count, hash) and the load time.
const DEBUG_HASH := true
const PRINT_TIMING := true
## --- Step 6b: prefab names by kind (file names without extension; files made by tools/make_prefabs.py) ----------------------------
## Story kinds sit on node footprints (6c picks a variant by seed), scenery is scattered by terrain. All story prefabs face S and have a door.
const KINDS := {
	"village": ["village_a", "village_b", "village_c"],
	"shrine": ["shrine_a", "shrine_b", "shrine_c"],
	"fortress": ["fortress_a", "fortress_b", "fortress_c"],
	"start": ["start_camp_a", "start_camp_b"],
	"battle": ["battle_banner", "battle_campfire", "battle_circle", "battle_signpost"],
	"elite": ["elite_tower", "elite_braziers"],
	"scenery": ["ruin_arch", "ruin_wall", "ruin_tower", "ruin_circle", "ruin_terraces"],
}
## --- Preview ---------------------------------------------------------------------------------------------------------------
## Left / right = previous / next prefab, Q / E = turn the view 90 degrees, P = show / hide footprint, pivot and entrance markers,
## mouse wheel = zoom. All 8 variants (4 rotations x mirror) are laid out in a grid: top row unmirrored, bottom row mirrored.
const PREVIEW_PREV_KEY := KEY_LEFT
const PREVIEW_NEXT_KEY := KEY_RIGHT
const PREVIEW_YAW_LEFT_KEY := KEY_Q
const PREVIEW_YAW_RIGHT_KEY := KEY_E
const PREVIEW_MARKERS_KEY := KEY_P
const PREVIEW_MARKERS_START_ON := true
const PREVIEW_COLUMNS := 4
const PREVIEW_GAP_VOX := 4            # empty voxels between two variants
const PREVIEW_BG := Color("e8dcc4")
const PREVIEW_YAW_START := 45.0       # degrees
const PREVIEW_PITCH := 35.0           # degrees looking down
const PREVIEW_ZOOM_STEP := 1.1
const PLATE_COLOR := Color(1.0, 1.0, 1.0, 0.35)
const PIVOT_COLOR := Color("d03030")
const ENTRANCE_COLOR := Color("30b050")
```

=== data/run/overworld_props.gd ===
```gdscript
extends RefCounted
## Step 7a tunables: tree / prop variants (scripts/run/overworld_prop_variants.gd) and their preview
## (scenes/run/prop_preview.tscn, scripts/tools/prop_preview.gd).
## A species has VARIANTS[species] voxel models, each made from a seeded rule (trunk height, crown size / shape, colour tier).
## One voxel = OverworldVoxel.VOXEL_SIZE (0.25), so 4 voxels = 1 cell. Model origin = ground centre (x, z centred on voxel 0,0; y = 0 is the ground).
const Pal = preload("res://data/run/overworld_palette.gd")
const Voxel = preload("res://data/run/overworld_voxel.gd")
const SALT := 0x7A9F0E
## Print one line per species (variant count, voxel counts, hash) and the build time.
const DEBUG_HASH := true
const PRINT_TIMING := true
## Species names, in preview row order. 7b picks the species by region.
const SPECIES: Array[String] = [
	"round_tree", "pine", "blossom_tree", "bush", "flower_patch", "boulder_cluster", "fence", "lantern", "mushroom",
]
## Variants per species (5..8).
const VARIANTS := {
	"round_tree": 8, "pine": 8, "blossom_tree": 8, "bush": 6, "flower_patch": 6,
	"boulder_cluster": 6, "fence": 5, "lantern": 5, "mushroom": 6,
}
## A variant equal (same voxels) to an earlier one of its species is re-rolled with a new rng stream, at most this many times.
const REROLL_TRIES := 12
## MultiMeshInstance3D grouping (per species, per variant, per chunk). Chunk = CHUNK_CELLS x CHUNK_CELLS world units (1 cell = 1 unit).
## Bigger = fewer draw calls, coarser culling.
const CHUNK_CELLS := 16
## --- Colours. Ramps are light -> dark; "tier" = ramp index of the body colour, the top voxels of a crown / rock use tier - 1. -------------------
const LEAF_RAMP: Array = Pal.GRASS_MINT         # mint .. deep pine
const LAVENDER_RAMP: Array = Pal.LAVENDER
const PINK_RAMP: Array = [Color("fbdce8"), Color("f2b0cc"), Color("de88ae")]
## Blossom crowns are green now (same ramp as the round tree). Put [LAVENDER_RAMP, PINK_RAMP] back for the lavender / pink look.
const BLOSSOM_RAMPS: Array = [LEAF_RAMP]
const TRUNK_TONES: Array[Color] = [Color("7c5c3c"), Color("684c30")]
const STONE_RAMP: Array = Pal.STONE
const WOOD_TONES: Array[Color] = [Color("b0804c"), Color("a9774d")]
const WOOD_DARK := Color("684c30")
const FLOWER_COLORS: Array[Color] = [Color("f8e070"), Color("fff4f0"), Color("f088b0"), Color("c8aee8"), Color("f8b890")]
const BERRY_COLORS: Array[Color] = [Color("f088b0"), Color("f8e070")]
const LANTERN_GLOW: Array[Color] = [Color("ffe9a0"), Color("ffd080"), Color("fff4c8")]
const MUSHROOM_CAPS: Array[Color] = [Color("e8788c"), Color("f0a090"), Color("c8aee8")]
const MUSHROOM_STEM := Color("fff0dc")
const MUSHROOM_SPOT := Color("fff8f0")
## --- Preview ----------------------------------------------------------------------------------------------------------------------
const PREVIEW_PREV_KEY := KEY_LEFT      # species (field view)
const PREVIEW_NEXT_KEY := KEY_RIGHT
const PREVIEW_MODE_KEY := KEY_SPACE     # variant grid <-> neighbour field
const PREVIEW_YAW_LEFT_KEY := KEY_Q
const PREVIEW_YAW_RIGHT_KEY := KEY_E
const PREVIEW_RESEED_KEY := KEY_R       # next seed
const PREVIEW_GAP := 1.75               # world units between two variants (grid view), centre to centre
const PREVIEW_FIELD := Vector2i(16, 10) # cells (field view): one prop per cell, picked with the no-identical-neighbour rule
const PREVIEW_BG := Color("e8dcc4")
const PREVIEW_GROUND := Color("a8dcb0")
const PREVIEW_SEED := 12345
const PREVIEW_YAW_START := 35.0
const PREVIEW_PITCH := 35.0
const PREVIEW_ZOOM_STEP := 1.1
```

=== data/run/overworld_sites.gd ===
```gdscript
extends RefCounted
## Scale, path widths and site sizes for the voxel overworld. World units unchanged: 1 unit = one old cell.
const VOXEL_SIZE := 0.5            # = Stage3D.STEP; 2 x 2 voxels per old cell, one height level = one voxel
const VOXELS_PER_CELL := 2         # 1.0 / VOXEL_SIZE
const ROAD_WIDTH_MIN := 2          # voxels, cobble, story edges
const ROAD_WIDTH_MAX := 3
const TRAIL_WIDTH := 1             # voxels, dirt, battle-to-battle edges
## Minimum landmark footprints in voxels (x, z). RunTuning.ROOM_SIZES is a minimum; these are larger.
const SITE_SIZE := {
	"START": Vector2i(8, 8),       # landing camp
	"SHOP": Vector2i(20, 20),      # village
	"CAMPFIRE": Vector2i(12, 12),  # shrine
	"BOSS": Vector2i(28, 28),      # fortress
	"BATTLE": Vector2i(4, 4),      # banner / campfire / signpost / stone circle
	"ELITE": Vector2i(6, 6),       # ruined tower / braziered stone circle
}
## Character regions (terrain variety without biomes).
const REGIONS: Array[String] = ["DEEP_FOREST", "CLIFF_TERRACES", "RIVER_VALLEY", "LAVENDER_GROVE", "VILLAGE_BASIN", "RUINED_HILL"]
## Per-stage seed salts: stage seed = master seed ^ salt.
const SALT_TERRAIN := 0x7E44A1
const SALT_SITES := 0x51735
const SALT_PATHS := 0x9A7B5
const SALT_PROPS := 0x960B5
## Routing grid stays on the coarse 1-unit cell grid; width is painted afterwards.
const ROUTE_CELL_VOXELS := 2
## --- Step 4a: candidate scoring (scripts/run/overworld_sites.gd) ----------------------------------------------------
## Cells below are terrain cells (1 cell = 4 voxels at OverworldVoxel.VOXEL_SIZE), heights are voxels. Footprint (cells) of a site =
## max(RunTuning.ROOM_SIZES / START_SIZE, ceil(SITE_SIZE / voxels per cell)). Each score term is 0..1; score = sum(weight * term).
## "near" (closeness to the layer / column anchor) is added per node; every other term is per type and cached as a heatmap.
const TYPE_KEYS: Array[String] = ["BATTLE", "ELITE", "CAMPFIRE", "SHOP", "BOSS"]   # index = RunMap.NodeType
const TYPE_START := "START"
const TYPE_ORDER: Array[String] = ["BOSS", "START", "SHOP", "CAMPFIRE", "ELITE", "BATTLE"]   # greedy pick order, then by node id
## Anchors, share of the land box width (x = layer axis, west to east) and of the local land depth (z = column axis).
const ANCHOR_U_START := 0.05
const ANCHOR_U_FIRST := 0.14
const ANCHOR_U_LAST := 0.80
const ANCHOR_U_BOSS := 0.94
const ANCHOR_V_MIN := 0.20
const ANCHOR_V_MAX := 0.80
const ANCHOR_V_CENTRE := 0.5
const ANCHOR_JITTER_X := 0.12          # layer spacings per unit of MapNode.pos_jitter.x
const ANCHOR_JITTER_Z := 0.30          # column spacings per unit of MapNode.pos_jitter.y
const BAND_SMOOTH := 3                 # columns either side used for the local land depth
## Search band half-size = spacing * ORDER_FRAC (so two layers never overlap: west-east layer order), clamped.
const ORDER_FRAC_X := 0.40
const ORDER_FRAC_Z := 0.45
const RADIUS_MIN := 3
const RADIUS_X_MAX := 9
const RADIUS_Z_MAX := 9
const BOSS_NEAR_RX := 14               # cells; closeness falloff of the boss anchor when no mesa lies east
const BOSS_MESA_MIN_U := 0.55          # a mesa is a boss candidate when its centre lies east of this share of the land width
const BOSS_LAYER_GAP := 2              # cells between the last layer's search band and the boss mesa
const BOSS_EAST_BIAS := 0.45           # boss anchor = mesa centre + this share of the half width (east side)
const LAYER_SPAN_MIN := 0.30           # the layers keep at least this share of the width, whatever the mesa position
const START_BAND_FRAC := 0.16          # start site lies within this share of the land width from the west coast
const START_RADIUS_Z := 14
## Hard rules.
const RING_CLEAR := 1                  # cells around the footprint that must be land and dry (no water, no sea)
const RELIEF_MAX := {"START": 2, "SHOP": 2, "CAMPFIRE": 2, "BATTLE": 2, "ELITE": 2, "BOSS": 2}   # voxels, max - min over the footprint
const RELIEF_SLACK_MAX := 1            # extra voxels the relaxation ladder may add (a cliff step is >= 3)
const MIN_GAP := 2                     # cells between two footprints
const BOSS_MIN_SIDES: Array[int] = [3, 2, 1, 0]   # cliff sides asked of the boss, relaxed in this order when nothing fits
## Term shapes.
const FLAT_REF := 8.0                  # relief over footprint + ring (voxels) that scores 0 for "flat"
const LOW_RANGE := 8.0                 # voxels above the lowland that score 0 for "low"
const WATER_NEAR_MIN := 2              # cells; "water" = 1 at this distance, 0 at WATER_NEAR_MAX and beyond
const WATER_NEAR_MAX := 8
const CROSS_MAX := 4                   # cells; "crossing" = 1 at ring distance from a river, 0 at CROSS_MAX
const SADDLE_REACH := 4                # cells either side of the centre
const SADDLE_RISE := 2                 # voxels both sides must rise
const FOOT_MAX := 5                    # cells; "foot" = 1 touching a mesa, 0 at FOOT_MAX
const HIGH_RADIUS := 6                 # cells, window for the local mean height
const HIGH_REF := 6.0                  # voxels above the local mean that score 1 for "high"
const CLIFF_DROP := 3                  # voxels; a side is a cliff when its outer ring is at least this much lower (or sea)
const SIDE_FRAC := 0.75                # share of the side's ring cells that must drop
const WEST_REACH := 0.12               # share of the land width over which "west" falls from 1 to 0
const CANDIDATES_KEPT := 16            # ranked candidates kept per node (4b re-picks from these)
const SKIPPED_KEPT := 6                # higher-ranked candidates skipped (spacing) kept for the explanation
## Weights per type. Negative = penalty. Terms: flat near region mesa low high water crossing saddle foot cliff_sides mesa_size west ledge
const WEIGHTS := {
	"START": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "low": 2.0, "west": 3.0, "region": 0.5},
	"SHOP": {"ledge": -1.0, "flat": 3.0, "near": 1.5, "region": 3.0, "low": 1.0, "water": 2.0, "mesa": -3.0},
	"CAMPFIRE": {"ledge": -1.0, "flat": 2.0, "near": 1.5, "region": 3.0, "high": 1.5, "mesa": -1.0},
	"BATTLE": {"ledge": -1.0, "flat": 2.0, "near": 2.0, "region": 1.0, "crossing": 1.5, "saddle": 1.0, "foot": 1.0, "mesa": -1.5},
	"ELITE": {"ledge": -1.0, "flat": 2.0, "near": 1.5, "region": 3.0, "mesa": 2.0, "crossing": 0.5, "foot": 0.5},
	"BOSS": {"ledge": -1.0, "flat": 2.0, "near": 1.0, "mesa": 3.0, "mesa_size": 3.0, "cliff_sides": 4.0, "high": 1.0, "region": 0.5},
}
## Preferred region kinds per type: kind index (Style.REGION_*) -> 0..1. The "region" term is the share-weighted sum over footprint + ring.
const REGION_PREF := {
	"START": {4: 0.3},
	"SHOP": {4: 1.0, 2: 0.3},
	"CAMPFIRE": {3: 1.0, 1: 0.3},
	"BATTLE": {2: 0.5, 1: 0.4, 3: 0.2},
	"ELITE": {5: 1.0, 1: 0.3},
	"BOSS": {5: 0.6},
}
## --- Step 4b: selection + edge-crossing check ---------------------------------------------------------------------------
const REPICK_POOL := 256               # ranked candidates per node a re-pick may choose from (CANDIDATES_KEPT is only the shown / hashed list)
const REPICK_MAX_STEPS := 64           # safety cap on re-picks per build; every re-pick lowers the crossing count, so it normally ends sooner
```

=== data/run/overworld_stamp.gd ===
```gdscript
extends RefCounted
## Step 6c2 tunables: prefab stamping (scripts/run/overworld_stamp.gd, applied in overworld_voxel_terrain.gd, markers in run_map_view.gd).
const Voxel = preload("res://data/run/overworld_voxel.gd")
## false = no prefab is stamped, the old room slabs stay.
const ENABLED := true
const SALT := 0x53544D50
## Site type key (OverworldSites TYPE_KEYS + START) -> prefab kind (data/run/overworld_prefab.gd KINDS).
const KIND_OF_TYPE := {
	"START": "start", "BATTLE": "battle", "ELITE": "elite", "CAMPFIRE": "shrine", "SHOP": "village", "BOSS": "fortress",
}
## --- Entrance connector (painted ROAD / TRAIL from the prefab door to the path) ---------------------------------------------
## Width in voxels of the painted band: ROAD for a story road at that door, TRAIL otherwise. Painted only on dry land columns as high as the
## platform that no path, prefab voxel or other footprint already holds; never raised or lowered.
const CONNECT_WIDTH_ROAD := 4
const CONNECT_WIDTH_TRAIL := 2
## A door on another side than the entrance gets a stub this deep (voxels) inward from the footprint edge (prefab voxels keep their columns).
const STUB_DEPTH := 4
## The token stands this many voxels outside the entrance.
const STAND_OUT := 3
## --- Stone skirt ---------------------------------------------------------------------------------------------------------------
## Edge columns of the footprint whose outside neighbour is at least SKIRT_MIN_DROP voxels lower (a filled side) get STONE voxels over
## the face, at most SKIRT_DEPTH deep from the platform top. Columns beside a path column and voxels a prefab already holds are kept.
const SKIRT_ENABLED := true
const SKIRT_MIN_DROP := 2
const SKIRT_DEPTH := 8
## --- Colours of stamped voxels (face_color of OverworldVoxelTerrain) -------------------------------------------------------------
## Material id -> tones. Top faces use tone 1 for ALT_PCT of the columns, side faces alternate tone by COURSE_VOX rows of height.
## ROAD / TRAIL use the path colours, WATER the river colours.
const ALT_PCT := 18
const COURSE_VOX := 2
const TONES := {
	Voxel.GRASS: [Color("8fcf8a"), Color("82c07d")],
	Voxel.CLAY: [Color("e8b08c"), Color("dca27e")],
	Voxel.STONE: [Color("9a9a9f"), Color("8a8a91")],
	Voxel.WOOD: [Color("a9774d"), Color("96683f")],
	Voxel.ROOF: [Color("d9825f"), Color("c6704f")],
	Voxel.ROCK: [Color("7a5a45"), Color("6b4e3b")],
	Voxel.ROOT: [Color("4a3a30"), Color("3d2f26")],
	Voxel.BUSH: [Color("3f8f58"), Color("357f4c")],
	Voxel.PLANK: [Color("b0804c"), Color("a1733f")],
	Voxel.FORD: [Color("a4a6b0"), Color("969aa4")],
}
## --- Markers (run_map_view.gd) ------------------------------------------------------------------------------------------------
## A stamped room has no slab (it would cover the prefab): a thin frame along the footprint edge takes its place and blinks like the slab did.
const FRAME_WIDTH := 0.2
const FRAME_HEIGHT := 0.12
## --- Step 6c3: ruin scatter (scripts/run/overworld_scatter.gd, applied by OverworldStamp after the story prefabs) -----------------
## Scenery prefabs (data/run/overworld_prefab.gd KINDS["scenery"]) stand on mesa tops and RUINED_HILL ground. All numbers are cells unless noted.
## false = no scenery ruins.
const SCATTER_ENABLED := true
const SCATTER_SALT := 0x52554E53
## Ruins placed per island: a seeded count in SCATTER_MIN .. SCATTER_MAX (fewer only when the ground runs out, the test then fails).
const SCATTER_MIN := 6
const SCATTER_MAX := 12
## Cells kept free around every site footprint, path column and stamped column (connector, skirt).
const SCATTER_CLEAR := 1
## Cells kept free between two ruins. Relaxed by one cell when fewer than SCATTER_MIN fit.
const SCATTER_SPACING := 2
## Seeded offset of the ruin inside its start cell, +- this many voxels.
const SCATTER_JITTER := 1
## --- Step 6c3: decor (scripts/run/overworld_decor.gd) ---------------------------------------------------------------------------
## false = the old landmark models (stones, arch, tower, skull) are not picked while the terrain carries a stamp plan.
const DECOR_OLD_LANDMARKS := false
## true = pines, trees, spires and micro props keep one cell away from every stamped column (prefabs, skirts, connectors, ruins).
const DECOR_KEEP_OFF_STAMPS := true
```

=== data/run/overworld_strata.gd ===
```gdscript
extends RefCounted
## Step 3a tunables: cliff strata, grass lip, ledges + bushes (scripts/run/overworld_voxel_terrain.gd). Heights / depths are voxels.
## Palette colours arrive in 8a; until then tones derive from WaterStyle.CLAY_COLOR (dba27e).
const STRATA_SALT := 0x57A7A3
const LEDGE_SALT := 0x1ED6E5
# --- toggles (debug: false = step 2c look) ---
const STRATA_ENABLED := true          # banded cliff faces + grass lip row on cliffs / rim
const LEDGES_ENABLED := true          # small ledges with bushes on cliff faces
# --- strata: bands by ABSOLUTE voxel height, 3 close tones, never the same tone twice in a row ---
const TONES: Array[Color] = [Color("e3ad8a"), Color("dba27e"), Color("cf9672")]
const BAND_MIN := 2
const BAND_MAX := 4
const WOBBLE_VOX := 1.5               # band edge shifts by round(noise * this) voxels per column
const WOBBLE_FREQ := 0.11             # noise frequency per voxel
# --- grass lip: top voxel row of every cliff / rim face ---
const LIP_LIGHTEN := 0.12             # Style.grass_top_color() lightened by this
# --- ledges: one per cell at most, on a face with a land (or sea) drop, never over water ---
const LEDGE_CHANCE := 0.22            # per eligible cell face
const LEDGE_MIN_DROP := 8             # face drop (voxels) needed
const LEDGE_DEPTH := 2                # voxels out from the wall
const LEDGE_MIN_ABOVE_FOOT := 3       # ledge top at least this far above the foot ...
const LEDGE_MIN_BELOW_TOP := 4        # ... and this far below the cliff top
const BUSH_CHANCE := 0.45             # per back-row ledge column
const BUSH_COLOR := Color("3f8f58")
```

=== data/run/overworld_style.gd ===
```gdscript
extends RefCounted
## Look of one overworld biome: terrain numbers. overworld_terrain.gd reads a style dictionary, so a new
## biome is another const with the same keys. Distances are overworld units (1 unit = 1 block).
## Colours are not stored here: they come from gbc_palette.gd (or shades of it) through the static
## functions below.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const TerrainTiles = preload("res://scripts/battle/terrain_tiles.gd")
const BattleView = preload("res://scripts/battle/battle_view.gd")
const Pal = preload("res://data/run/overworld_palette.gd")   # step 8a: world colours (grass, forest, rock, soil, water, bank) read it; the battle palette is untouched
## Noise seed = run seed ^ this. Never the layer index.
const NOISE_SALT := 0xC0FFEE
## Baked slab light, from the top-left of the screen: share of the colour kept by top faces and by wall /
## step faces that face the left or the right of the screen. Seen from the map's first camera yaw, which is
## Stage3D.CAM_START_YAW + this offset (the same -90 as RunMapView.START_YAW_OFFSET).
const LIGHT_TOP := 1.0
const LIGHT_LEFT := 0.85
const LIGHT_RIGHT := 0.70
const VIEW_YAW_OFFSET := -90.0
## Biome ids, as returned by the terrain's biome_at(cell).
const MEADOW := 0
const FOREST := 1
const ROCK := 2
const BIOME_NAMES: Array[String] = ["meadow", "forest", "rock"]
## Stored in the terrain's per-cell biome array for cells outside the land mask (no block there). Not a biome:
## it has no entry in BIOME_NAMES, and terrain.biome_at(cell) returns "" for such cells.
const NONE := 3
## Land mask (overworld_terrain.gd, step 19). A cell is land when its distance d to the nearest room footprint or
## corridor cell is below COAST_R0 + n * COAST_A, n = 2-octave noise (seed ^ NOISE_SALT) in -1..1. Cells nearer than
## COAST_FORCE_D are always land, which keeps every room / corridor cell at least COAST_MIN_CLEAR cells from the coast
## (d is a chamfer distance, up to ~8% above the true distance: 3.6 / 1.0824 = 3.3 >= 3).
const COAST_R0 := 8.0
const COAST_A := 5.0
const COAST_NOISE_FREQ := 0.07
const COAST_OCTAVES := 2
const COAST_NOISE_OFFSET := 3000.0   # noise sample offset, so the coast does not follow the hill noise
const COAST_MIN_CLEAR := 3.0
const COAST_FORCE_D := 3.6
## Extra radius towards the boss (east) end of the layout, ramped in from the layout's centre. 0 = off (the brief's
## numbers as given). Raise it if the main range has too little land east of the boss room to rise.
const COAST_EAST_BONUS := 0.0
## Spire props (overworld_decor.gd): only on rock at or above this level (massif summits and upper slopes), in clumps.
const SPIRE_MIN_LEVEL := 4
const SPIRE_DENSITY := 0.3       # chance per qualifying cell at the centre of a clump
const SPIRE_CLUMP_FREQ := 0.22   # clump noise: roughly 4-5 cell clumps
const SPIRE_CLUMP_FROM := 0.50   # clump noise (0..1) where the density starts / is full
const SPIRE_CLUMP_TO := 0.70
const SPIRE_LONE_RADIUS := 3     # a spire with no other spire within this many cells (8-way, out to this radius) is dropped
const GRASSLAND := {
	# --- heightmap (sampled once per 1x1 block, then quantized to Stage3D.STEP levels) ---
	"vertex_step": 1.0,         # one sample per block; keep at 1.0
	"margin": 12.0,             # terrain extends this far past layout.bounds
	"level_max": 3,             # blocks are 0..3 levels high, like the battle's H0..H3
	"hill_amp": 1.5,            # = level_max * STEP, so the hills use every level
	"hill_freq": 0.07,
	"hill_octaves": 2,
	"hill_floor": 0.30,         # noise (0..1) below this is flat meadow, above it hills rise to hill_peak
	"hill_peak": 0.85,
	# Hills grow with smoothstep(0, mask_radius, distance - flat radius). Cells whose centre lies within
	# the flat radius are level 0 (a cell centre is at most 0.71 from a road point, road_flat is 1.1).
	"mask_radius": 3.0,
	"road_flat": 1.1,
	"node_flat": 2.0,
	# --- diorama slab (overworld_terrain.gd): a block of land with a natural silhouette (land mask, COAST_* above) ---
	# The grid the mask lives on is layout.bounds grown by max(slab_margin, COAST_R0 + COAST_A + COAST_EAST_BONUS + 2); slab_margin and
	# slab_extra_east now only define the "old rectangle" the build log compares the land cell count with.
	"slab_margin": 9.0,         # slab = layout.bounds grown by this; keep >= decor_margin + tree_radius so nothing hangs off the edge
	"slab_level": 1,            # flat height level of every cell (top at level * Stage3D.STEP); heights never depend on colour
	"slab_depth": 3.0,          # side wall height below the level-0 plane (y = 0)
	"slab_lip": 0.3,            # grass lip: the top band of the side wall; soil below it
	# --- rolling height (levels 1..roll_level_max, from noise; hill_freq / hill_octaves set the noise) ---
	"roll_level_max": 2,
	"roll_from": 0.40,          # noise (0..1) below this stays level 1; above roll_to it reaches roll_level_max (before rounding)
	"roll_to": 0.60,
	"flat_blend": 4.0,          # cells over which height blends to level 1 around every room / corridor cell (smoothstep)
	# --- biomes (overworld_terrain.gd). Levels below are absolute (meadow rolls 1..roll_level_max) ---
	"meadow_share_min": 0.62,   # meadow is a random share in this range of all land cells; forests fill what the massifs leave
	"meadow_share_max": 0.68,
	# --- massifs (overworld_terrain.gd): rock masses that rise from a wide base ---
	"slab_extra_east": 7.0,     # extra slab margin on the boss (east) side, so the main range can be 8-12 cells deep clear of the boss room
	"massif_clear": 4.0,        # no massif cell within this distance of a room or corridor cell (= flat_blend: the blend zone stays free)
	"massif_depth_min": 8,      # main range: a band along the boss edge of the slab, this many cells deep (random in range)
	"massif_depth_max": 12,
	"massif_taper": 6.0,        # the main range's two ends taper over this many cells along the edge
	"massif_small_min": 2,      # smaller massifs elsewhere on the slab
	"massif_small_max": 3,
	"massif_small_r_min": 7.5,  # their base radius, in cells (before the outline noise)
	"massif_small_r_max": 10.0,
	"massif_len_min": 0.75,     # the main range keeps at least this share of the edge length when fitting the rock share
	"massif_small_scale_min": 0.8,   # smallest size factor the small massifs shrink to (below it they would not reach the summit levels)
	"massif_foot_level": 2,     # height at the outer ring of every massif
	"massif_peak_min": 5,       # summit height varies between these (ridged noise)
	"massif_peak_max": 6,
	"massif_step_min": 1.5,     # cells inward per level; the slope is fitted to each massif's depth inside this range
	"massif_step_max": 2.0,
	"massif_freq": 0.09,        # ridged noise (seed ^ NOISE_SALT) for outline and summit
	"massif_octaves": 3,
	"massif_edge_amp": 3.5,     # outline wobble, cells
	"massif_level_noise": 0.8,  # summit wobble, +- levels
	"massif_min_cells": 24,     # a rock patch smaller than this (cut off by the blend zone) is dropped
	"rock_share_min": 0.13,     # share of all cells that is rock; the brief asks 12-18%, this leaves room for the notches below
	"rock_share_max": 0.17,
	"border_max_run": 8,        # no biome border runs straight for more than this many cells
	"forest_count_min": 3,
	"forest_count_max": 5,
	"forest_min_cells": 40,
	"forest_clear": 2.0,        # forest cells are at least this far from a room or corridor cell (never within 1 cell)
	"forest_edge_noise": 3.0,   # raggedness of the region edge, in cells
	"forest_noise_freq": 0.15,
	# --- road tiles and decoration (overworld_decor.gd) ---
	"road_lift": 0.01,          # road tiles sit this far above the block tops (battle HIGHLIGHT_LIFT)
	"decor_margin": 8.0,        # scatter area = layout.bounds grown by this
	"max_slope": 0.7,           # no trees/rocks where the ground is steeper (rise over run)
	"tree_count": 380,          # targets; fewer are placed when the grass runs out
	"tree_radius": 0.65,        # spacing: two things never overlap (radius sum)
	"tree_h_min": 0.2,          # only on grass: ground height between these
	"tree_h_max": 2.0,
	"tree_road_clear": 1.5,
	"tree_node_clear": 3.0,
	"tree_noise_freq": 0.09,    # density noise: clumps and forests
	"tree_dens_from": 0.50,     # noise (0..1) where density starts / is full
	"tree_dens_to": 0.72,
	"tree_base_density": 0.04,  # chance floor outside the clumps (lone trees)
	"tree_scale_min": 0.8,      # scatter still draws these (keeps the rng stream), sprites ignore them
	"tree_scale_max": 1.35,
	"rock_count": 60,
	"rock_radius": 0.8,
	"rock_h_min": 0.2,
	"rock_h_max": 2.4,
	"rock_road_clear": 1.5,
	"rock_node_clear": 3.0,
	"rock_noise_freq": 0.13,
	"rock_dens_from": 0.55,
	"rock_dens_to": 0.80,
	"rock_base_density": 0.03,
	"rock_scale_min": 0.6,
	"rock_scale_max": 1.2,
}
## Slab colours, all shades of gbc_palette colours. Top: meadow green. Lip: the same green, darker (side wall,
## upper band). Soil: the palette's orange pulled dark to a brown (side wall, lower band).
static func grass_top_color() -> Color:
	return Pal.GRASS_MID
static func grass_lip_color() -> Color:
	return Pal.GRASS_DARK
## Ground colour of a cell's top. Meadow alternates two grass tiles (alt = checker parity); forest is a dark
## green; rock is the palette's gray, lighter than its side.
static func top_color(biome: int, alt: bool, level: int = 0) -> Color:
	match biome:
		FOREST:
			return Pal.FOLIAGE_LIGHT
		ROCK:
			# Rock tops drawn as meadow grass: the pale grey tops read as white patches on the massif. rock_top_color() kept, unused.
			return Pal.GRASS_LIGHT if alt else Pal.GRASS_MID
		_:
			return Pal.GRASS_LIGHT if alt else Pal.GRASS_MID
## Rock top: the palette's gray, lighter the higher the cell stands (massif summits read as pale caps).
const ROCK_LIGHTEN := 0.4             # at ROCK_LIGHTEN_FROM_LEVEL and below
const ROCK_LIGHTEN_FROM_LEVEL := 2
const ROCK_LIGHTEN_PER_LEVEL := 0.1
const ROCK_LIGHTEN_MAX := 0.8
static func rock_top_color(level: int) -> Color:
	# 8a: STONE_MID at and below ROCK_LIGHTEN_FROM_LEVEL, towards STONE_LIGHT as the level rises (same steps as the old lightening).
	var t := clampf(ROCK_LIGHTEN_PER_LEVEL * float(maxi(level - ROCK_LIGHTEN_FROM_LEVEL, 0)) / (ROCK_LIGHTEN_MAX - ROCK_LIGHTEN), 0.0, 1.0)
	return Pal.STONE_MID.lerp(Pal.STONE_LIGHT, t)
## Colour of the cliff face below a cell of that biome (meadow: grass lip, as the slab wall's top band).
static func face_color(biome: int) -> Color:
	match biome:
		FOREST:
			return Pal.FOLIAGE_MID
		ROCK:
			return Pal.STONE_DARK
		_:
			return grass_lip_color()
static func soil_color() -> Color:
	return Pal.ROCK_DARK
## Map background: the palette's PANEL pulled 30% towards ACCENT. A light blue in the family
## of the battle backdrop (0.70, 0.80, 0.90), built only from palette colours.
static func sea_color() -> Color:
	return Palette.PANEL.lerp(Palette.ACCENT, 0.3)
## --- water (overworld_terrain.gd) ---
## Water top: the palette's ACCENT blue darkened by this share. Darker than the meadow and the sand, and more
## saturated than both, so it survives the PS1 colour-level quantization. Keep the blue channel well ahead of green.
const WATER_DARKEN := 0.4
## Side face of a water block (a step down the river): the water colour darkened by this share.
const WATER_SIDE_DARKEN := 0.35
## Bank lip: the palette's PANEL white pulled this far towards ACCENT. Lighter than every ground colour and than the water.
const BANK_LIP_TINT := 0.15
## Width of the lip strip along the top edge of a bank block that faces water (overworld units, 1 = one block).
const BANK_LIP_WIDTH := 0.18
## The strip sits this far above the block top, under the road tiles (road_lift 0.01), so neither z-fights.
const BANK_LIP_LIFT := 0.005
## Flat top colour of a water cell. The terrain draws it unshaded with no baked light and no checker.
static func water_color() -> Color:
	return Palette.ACCENT.darkened(WATER_DARKEN)   # your overworld_palette.gd has no WATER_MID
static func water_side_color() -> Color:
	return water_color().darkened(WATER_SIDE_DARKEN)   # no WATER_DARK in your palette
## Light shoreline colour of a bank block (the strip on its top edge and its face turned to the water).
static func bank_lip_color() -> Color:
	return Palette.PANEL.lerp(Palette.ACCENT, BANK_LIP_TINT)   # no FOAM_DARK in your palette
## Road tile colour: the battle's sand block (height_2) top colour.
static func road_color() -> Color:
	return TerrainTiles.TILES[2]["color"]
## A road the player can take: the battle's blue "where you can walk" highlight laid over the sand tile,
## with the highlight's own alpha, the way the battle draws it.
static func road_option_color() -> Color:
	var hl: Color = BattleView.HL_REACH
	return road_color().lerp(Color(hl.r, hl.g, hl.b), hl.a)
## A road already walked: the palette's dark "spent" gray (the battle's movement-preview colour) over the sand.
static func road_walked_color() -> Color:
	return road_color().lerp(Palette.SPENT_PREVIEW, 0.6)
# --- Island mask + base height (step 2a, scripts/run/overworld_island.gd). The generator sees only a grid size and a seed. ---
## true = OverworldTerrain.build makes the land from OverworldIsland (needs OverworldVoxel.PARITY_VOXEL_TERRAIN); false = old coast + hills.
const ISLAND_ENABLED := true
const ISLAND_SALT := 0x15A4D
## Long axis (X, the layer axis) : short axis (Z) of the island ellipse.
const ISLAND_ASPECT := 2.0
## Share of the half grid size the plain ellipse reaches. The rest is room for warp, lobes and ragged coast (no land on the grid border).
const ISLAND_FILL := 0.74
## Caller sizing only (OverworldTerrain): ellipse half-width = FIT * half of the extent it must cover.
const ISLAND_FIT := 1.55
## Domain warp of the sample position, as a share of the ellipse radius; noise frequency in cells.
const ISLAND_WARP_AMP := 0.10
const ISLAND_WARP_FREQ := 0.030
## Lobes: radius limit = 1 + AMP * noise on the unit circle (RADIUS = how far round the noise field the angle walks, more = more lobes).
const ISLAND_LOBE_AMP := 0.12
const ISLAND_LOBE_RADIUS := 1.1
## Ragged rim: fine noise added to the distance, in ellipse radii; frequency in cells.
const ISLAND_RAG_AMP := 0.05
const ISLAND_RAG_FREQ := 0.10
## Cleanup rounds (thin cells peeled, one piece kept, holes filled) before giving up.
const ISLAND_CLEAN_ROUNDS := 10
## Heights are voxels above the level-0 plane. BASE_H = lowland, CONT_RISE = extra inland on the broad continental swell.
const ISLAND_BASE_H := 4
const ISLAND_CONT_RISE := 2.0
const ISLAND_CONT_FALLOFF := 14.0     # cells from the coast over which the swell builds up
## Rolling hills: fbm noise (0..1) between FROM and TO becomes 0..AMP voxels on top of the base, no hills in the outer COAST_CALM cells.
const ISLAND_HILL_FREQ := 0.045
const ISLAND_HILL_OCTAVES := 3
const ISLAND_HILL_FROM := 0.40
const ISLAND_HILL_TO := 0.78
const ISLAND_HILL_AMP := 22.0
const ISLAND_COAST_CALM := 3.0
## Terrace steps: every step between two neighbouring terraces is STEP_MIN..STEP_MAX voxels (seeded), TERRACES of them, vertical faces only.
const ISLAND_STEP_MIN := 3
const ISLAND_STEP_MAX := 6
const ISLAND_TERRACES := 5
const ISLAND_SMOOTH_PASSES := 2       # 3x3 mode filter on the terrace index
const ISLAND_MIN_TERRACE_CELLS := 14  # a flat patch smaller than this joins its neighbour
## Debug: true = voxel terrain tops (and walls) coloured by height (blue low, red high) instead of biome colours.
const ISLAND_DEBUG_RAMP := false
const ISLAND_RAMP_MAX_H := 30
# --- step 2b: mesas + regions (overworld_mesas.gd) ---
const MESA_SALT := 0x3E5A7
const MESA_COUNT_MIN := 2
const MESA_COUNT_MAX := 4
const MESA_RISE_MIN := 8              # voxels above the lowland (terrace 0)
const MESA_RISE_MAX := 14
const MESA_RX_FRAC := 0.09            # mesa half-width as a share of the island box width
const MESA_RZ_FRAC := 0.15            # mesa half-depth as a share of the island box depth
const MESA_MIN_R := 5.0               # cells
const MESA_WARP_AMP := 0.18
const MESA_WARP_FREQ := 0.05
const MESA_RAG_AMP := 0.06
const MESA_COAST_MARGIN := 3          # cells between a mesa and the sea
const MESA_GAP := 7                   # cells between two mesas (the river valley)
const MESA_TRIES := 60                # centre candidates per mesa and attempt
const MESA_MIN_FILL := 0.6            # share of the nominal ellipse that must survive the clip
const MESA_VALLEY_R := 5              # ground this close to a mesa is lowland
const MESA_VALLEY_TERRACE := 0        # terrace index of the lowland
const MESA_OVER_HILL := 3             # a mesa top is at least this far above the highest hill
const MESA_LEDGE_W := 2               # ledge width in cells
const MESA_LEDGE_DROP_MIN := 3
const MESA_LEDGE_DROP_MAX := 5
const MESA_LEDGE_ARC := 0.75          # radians
const MESA_LEDGE_MAX := 2
const REGION_DEEP_FOREST := 0
const REGION_CLIFF_TERRACES := 1
const REGION_RIVER_VALLEY := 2
const REGION_LAVENDER_GROVE := 3
const REGION_VILLAGE_BASIN := 4
const REGION_RUINED_HILL := 5
const REGION_KEY_NAMES: Array[String] = ["DEEP_FOREST", "CLIFF_TERRACES", "RIVER_VALLEY", "LAVENDER_GROVE", "VILLAGE_BASIN", "RUINED_HILL"]
const REGION_KIND_NAMES: Array = [
	["THE DARK WOOD", "HOLLOW PINES", "THE TANGLE"],
	["THE STEPS", "PEACH TERRACES", "CLAYFALL LEDGES"],
	["THE WINDING DALE", "BLUE REACH", "SILVERRUN"],
	["LAVENDER GROVE", "BLOSSOM VEIL", "THE PINK GLADE"],
	["HEARTHVALE", "THE LOW FIELDS", "MARKET BASIN"],
	["THE BROKEN KEEP", "FALLEN CROWN", "GREY SPIRES"],
]
const REGION_COUNT_MIN := 6
const REGION_COUNT_MAX := 9
const REGION_TRIES := 400             # sampled land cells per centre
const REGION_SPACING_W := 0.6         # score per cell of distance to the nearest centre ...
const REGION_SPACING_CAP := 40.0      # ... up to this many cells
const REGION_JITTER := 4.0
const REGION_WARP_AMP := 4.0          # cells, border wobble
const REGION_WARP_FREQ := 0.05
const REGION_BIAS := 8.0
const REGION_MESA_PENALTY := 40.0     # other kinds on a mesa
const REGION_RUIN_LOW_PENALTY := 25.0 # RUINED_HILL off a mesa
## Debug view: terrain top colour = region colour (mesa cells lightened). ISLAND_DEBUG_RAMP wins when both are on.
const ISLAND_DEBUG_REGIONS := false
const REGION_COLORS: Array[Color] = [
	Color("2f7d4f"), Color("e08a4a"), Color("4aa3e0"), Color("b07ad8"), Color("e0c84a"), Color("8a8a95"),
]
```

=== data/run/overworld_underside.gd ===
```gdscript
extends RefCounted
## Step 3b tunables: island underside (shallow taper, ragged brown bottom, root / drip strands, loose rock bits).
## Logic: scripts/run/overworld_underside.gd. Colours: scripts/run/overworld_voxel_terrain.gd. Heights / depths are voxels.
## Palette colours arrive in 8a; until then the tones below are placeholders.
const SALT := 0x0DE45D3
# --- toggle (debug: false = step 3a look, flat 12-voxel soil skirt, no strands, no loose rocks) ---
const UNDERSIDE_ENABLED := true
# --- depth: total voxels below the level-0 plane, rim skirt included ---
const DEPTH_FRAC := 0.30              # of the island's SHORT side (land box, voxels). Brief: 25-35% of island width
const DEPTH_MIN := 28
const DEPTH_MAX := 96                 # cap: keeps the world inside OverworldVoxel.MAX_HEIGHT
const SKIRT_MIN := 6                  # shallowest rim depth after noise
# --- taper: depth(d) = skirt + (D - skirt) * (1 - (1 - t)^TAPER_POWER), t = clamp((d + rag) / R, 0, 1) ---
# d = voxels inwards from the coast. R = TAPER_RADIUS_FRAC * half of the short side. Beyond R the bottom is flat-ish.
const TAPER_RADIUS_FRAC := 0.45
const TAPER_POWER := 1.5
const RAG_EDGE_VOX := 7.0             # noise shifts d by +- this: ragged outline where taper meets the flat bottom
const RAG_DEPTH_VOX := 2.0            # noise adds +- this to depth: flat-ish, not billiard-flat
const RAG_FREQ := 0.07                # noise frequency per voxel
# --- drip / root strands: 1-voxel columns hanging below the underside, in sparse clusters near the rim ---
const DRIP_ENABLED := true
const DRIP_BAND := 9                  # only columns this many voxels (or fewer) from the coast
const DRIP_CLUMP_FREQ := 0.06         # cluster noise frequency
const DRIP_CLUMP_MIN := 0.12          # cluster noise (-1..1) must exceed this: sparse clusters
const DRIP_CHANCE := 0.55             # per column inside a cluster, at the coast line; fades to 0 at DRIP_BAND
const DRIP_MIN := 3                   # strand length, voxels
const DRIP_MAX := 12
# --- loose rock bits: single voxels floating in the sea columns just outside the rim, below the plane ---
const LOOSE_ENABLED := true
const LOOSE_CHANCE := 0.006           # per eligible column
const LOOSE_MIN_OUT := 2              # voxels from the coast
const LOOSE_MAX_OUT := 14
const LOOSE_MIN_DEPTH := 8            # voxels below the plane
const LOOSE_TALL_PCT := 30            # % of rocks that are 2 voxels tall
# --- colours: ROCK below the plane, light (near the rim) to dark (bottom), then ROOT strands ---
const TONES: Array[Color] = [Color("8d6d54"), Color("77593f"), Color("62483a")]
const TONE_JITTER := 0.7              # noise (tone units) added before the tone is picked: ragged bands
const ROOT_TONES: Array[Color] = [Color("3b2d26"), Color("2d221d")]
```

=== data/run/overworld_voxel.gd ===
```gdscript
class_name OverworldVoxel
extends RefCounted
## Tunables for VoxelWorld (step 1a). Phase 0 budget may change VOXEL_SIZE / MAX_HEIGHT.
const VOXEL_SIZE := 0.25
## Step 3b: the underside hangs up to ~110 voxels below the plane, the tallest mesa adds ~50: column budget.
const MAX_HEIGHT := 224
const STAGE_SALT := 0x564F5845
const DEBUG_HASH := true
## Step 1c debug toggle: true = overworld terrain is drawn from VoxelWorld + mesher, false = the old Slab mesh.
const PARITY_VOXEL_TERRAIN := true
const AIR := 0
const GRASS := 1
const CLAY := 2
const STONE := 3
const ROAD := 4
const TRAIL := 5
const WATER := 6
const WOOD := 7
const ROOF := 8
const ROCK := 9
const ROOT := 10
const BUSH := 11
const FALL := 12   # step 3c: waterfall sheet (sea columns beside the rim)
const FOAM := 13   # step 3c: foam pile and spray at the end of a waterfall
const PLANK := 14  # step 5c-1: bridge deck (WOOD = rails and posts)
const FORD := 15   # step 5c-1: ford stepping stone over the water
## id -> palette key. Index = id. Palette colours arrive in 8a.
const MATERIAL_KEYS: Array[String] = [
	"air", "grass", "clay", "stone", "road", "trail",
	"water", "wood", "roof", "rock", "root", "bush",
	"fall", "foam", "plank", "ford",
]
## Placeholder colours, index = material id. Replaced by overworld_palette.gd in 8a.
const COLORS: Array[Color] = [
	Color(0, 0, 0, 0),
	Color("8fcf8a"), Color("e8b08c"), Color("9a9a9f"), Color("e6d5a8"), Color("b8a070"),
	Color("8ec9ea"), Color("a9774d"), Color("d9825f"), Color("7a5a45"), Color("4a3a30"), Color("3f8f58"),
	Color("a6dcf3"), Color("f6fcff"), Color("b0804c"), Color("a4a6b0"),
]
## Per-face shade, order = VoxelChunkMesher face order: +Y, -Y, +X, -X, +Z, -Z.
const FACE_SHADE: Array[float] = [1.0, 0.5, 0.8, 0.65, 0.72, 0.58]
const CHUNK_SIZE := 16
```

=== data/run/overworld_water.gd ===
```gdscript
extends RefCounted
## Step 2c tunables: rivers, ponds, surface materials (scripts/run/overworld_water.gd). Distances are cells, heights are voxels.
## Costs are integers, one plain step = STEP_COST.
const WATER_SALT := 0x57A7E5
# --- rivers ---
const RIVERS_MIN := 1
const RIVERS_MAX := 2
const RIVER_MIN_LEN := 14             # a route shorter than this is dropped
const SOURCE_DIST_MIN := 2            # source cell: 4-way distance to the mesa it starts under
const SOURCE_DIST_MAX := 3
const SOURCE_DIST_RELAX := 6          # used when no cell fits the range above
const SOURCE_COAST_MIN := 4           # source is at least this far from the sea
const MESA_CLEAR := 2                 # river cells (path and width) are at least this far from every mesa
const RIVER_GAP := 3                  # a second river keeps this many cells from the first
const MOUTH_TRIES := 6                # rim cells tried per river, nearest to the valley ray first
const MOUTH_SPACING := 6              # tried rim cells are at least this far apart
const MOUTH_GAP := 12                 # a second mouth is at least this far from the first
const STEP_COST := 10
const MEANDER_AMP := 18               # extra cost 0..AMP from smooth noise: the river bends round the bumps
const MEANDER_FREQ := 0.08
const OFF_VALLEY_FROM := 6            # cells from the nearest mesa where the valley ends ...
const OFF_VALLEY_COST := 4            # ... extra cost per cell beyond, up to the cap
const OFF_VALLEY_CAP := 8
const UPHILL_COST := 12               # per voxel of rise into a higher cell (a gorge through a hill, only when needed)
const RIM_COST := 40                  # cost to enter a rim cell: the route does not skim along the coast
# Channel: depth below the bank steps 1 -> 2 -> 3 voxels down the river, width 1 -> 2 -> 3 cells, at seeded fractions of its length.
const DEPTH_MAX := 3
const DEPTH2_FROM_MIN := 0.30
const DEPTH2_FROM_MAX := 0.45
const DEPTH3_FROM_MIN := 0.62
const DEPTH3_FROM_MAX := 0.78
const WIDTH2_FROM_MIN := 0.25
const WIDTH2_FROM_MAX := 0.40
const WIDTH3_FROM_MIN := 0.60
const WIDTH3_FROM_MAX := 0.75
# --- ponds ---
const PONDS_MIN := 1
const PONDS_MAX := 3
const POND_TRIES := 400               # sampled centres
const POND_R_MIN := 2.0               # ellipse radii, cells
const POND_R_MAX := 4.0
const POND_WOBBLE := 0.30             # outline noise added to the squared radius ratio
const POND_NOISE_FREQ := 0.35
const POND_MIN_CELLS := 8
const POND_COAST_MIN := 5
const POND_MESA_CLEAR := 3
const POND_RIVER_CLEAR := 4
const POND_SPACING := 18.0
const POND_DEPTH_MIN := 1
const POND_DEPTH_MAX := 2
const POND_BASIN_BONUS := 10.0        # centre in a VILLAGE_BASIN or RIVER_VALLEY region
# --- surface materials ---
const CLIFF_DROP := 3                 # height step (voxels) that counts as a cliff face
const STONE_FREQ := 0.11
const STONE_FOOT_FROM := 0.42         # noise (0..1) from which a cliff-foot cell turns grey stone
const SCREE_FROM := 0.55              # noise from which a cell next to a stone foot cell joins it
const RUIN_FREQ := 0.07
const RUIN_STONE_FROM := 0.58         # noise from which a RUINED_HILL cell (not on a cliff edge) turns grey stone
## Cliff face colour (peach clay). Strata arrive in 3a, palette in 8a.
const CLAY_COLOR := Color("dba27e")
# --- debug: water only ---
const DEBUG_WATER := false
const DEBUG_RIVER_COLOR := Color("1f5fe0")
const DEBUG_POND_COLOR := Color("1fc0d8")
const DEBUG_LAND_COLOR := Color("5a5a5a")
const DEBUG_MESA_COLOR := Color("8a8a8a")
```

=== data/run/overworld_waterfall.gd ===
```gdscript
extends RefCounted
## Step 3c tunables: waterfalls (scripts/run/overworld_waterfall.gd). Distances are voxels unless noted.
## Colours are placeholders until 8a (overworld_palette.gd).
const SALT := 0x3A7FA11
# --- toggle (debug: false = no waterfalls, rivers stop at the rim like 3b) ---
const WATERFALLS_ENABLED := true
# --- sheet: a thin voxel column on the rim face, as wide as the river where it leaves the island ---
const FALL_THICK_VOX := 1             # voxels out from the rim face (must be <= voxels per cell)
const FALL_MAX_VOX := 8               # widest sheet; a wider river end is trimmed, centred
const FALL_RUN_MAX_CELLS := 2         # river cells taken on each side of the mouth cell
const FALL_MIN_VOX := 4               # a sheet shorter than this is dropped
const TAIL_MIN := 3                   # sheet hangs this many voxels below the lowest rim floor ...
const TAIL_MAX := 8                   # ... up to this many (seeded per river)
const TAIL_JITTER := 2                # per column: up to this many extra voxels down, ragged end
# --- foam pile at the end of the sheet ---
const FOAM_SPREAD := 1                # voxels beside the sheet
const FOAM_OUT := 2                   # voxels outward from the sheet row (rows 0 .. FOAM_OUT)
const FOAM_H_MAX := 3                 # pile height in the middle, falls by 1 per voxel away from the sheet
const FOAM_JITTER_PCT := 25           # % of pile columns that are one voxel lower
const SPRAY_MAX := 6                  # loose foam voxels per sheet, above and around the pile
const SPRAY_CHANCE := 0.18            # per free column around the pile
const SPRAY_RISE_MAX := 4             # voxels above the pile top
# --- colours: sheet = light blue, 3 tones in flow streaks; foam = near white, 2 tones ---
const FALL_TONES: Array[Color] = [Color("a6dcf3"), Color("8ec9ea"), Color("c2e9f8")]
const FALL_STREAK_PCT := 38           # % of columns drawn in the lighter / darker streak tone
const FALL_STREAK_PERIOD := 5         # voxels: streak tones step down the sheet with this period
const FOAM_TONES: Array[Color] = [Color("f6fcff"), Color("d8ecf5")]
```

=== data/run/prefabs/battle_banner.txt ===
```
// Step 6b: battle, banner on a stone cairn
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 3,3
entrance: S
layer -1
.......
.......
.......
.......
.......
...T...
...T...
layer 0
.......
.S...S.
..SSS..
..SSS..
..SSS..
.S...S.
.......
layer 1
.......
.......
.......
...S...
.......
.......
.......
layer 2
.......
.......
.......
...W...
.......
.......
.......
layer 3
.......
.......
.......
...W...
.......
.......
.......
layer 4
.......
.......
.......
...W...
.......
.......
.......
layer 5
.......
.......
.......
...WRR.
.......
.......
.......
layer 6
.......
.......
.......
...WRR.
.......
.......
.......
layer 7
.......
.......
.......
...WRR.
.......
.......
.......
```

=== data/run/prefabs/battle_campfire.txt ===
```
// Step 6b: battle, camp: a fire, two log seats and a tent
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 4,4
entrance: S
layer -1
.........
.........
.........
.........
.........
.........
....T....
....T....
layer 0
RRRRR...B
RR.RR....
RR.RR....
....SSSW.
....SWSW.
.WWWSSSW.
.........
.........
layer 1
.RRR.....
.RRR.....
.RRR.....
.........
.....R...
.........
.........
.........
```

=== data/run/prefabs/battle_circle.txt ===
```
// Step 6b: battle, small standing-stone circle with an altar slab
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 4,4
entrance: S
layer -1
.........
.........
.........
...SSS...
...SSS...
...STS...
....T....
....T....
....T....
layer 0
....S....
.S.....S.
.........
.........
S...S...S
......S..
.........
.S.....S.
.........
layer 1
....S....
.S.....S.
.........
.........
S.......S
.........
.........
.S.....S.
.........
layer 2
....S....
.S.......
.........
.........
........S
.........
.........
.S.......
.........
```

=== data/run/prefabs/battle_signpost.txt ===
```
// Step 6b: battle, signpost at a crossing of trails
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 3,3
entrance: S
layer -1
...T...
...T...
...T...
TTTTTTT
...T...
...T...
...T...
layer 0
.......
.B.....
..SSS..
..SSS..
..SSS..
.....B.
.......
layer 1
.......
.......
.......
...W...
.......
.......
.......
layer 2
.......
.......
.......
...W...
.......
.......
.......
layer 3
.......
.......
.......
.PPW...
.......
.......
.......
layer 4
.......
.......
.......
...WPP.
.......
.......
.......
layer 5
.......
.......
.......
...W...
.......
.......
.......
```

=== data/run/prefabs/elite_braziers.txt ===
```
// Step 6b: elite, ring of braziers round a raised dais
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 6,6
entrance: S
layer -1
.............
.............
.............
.............
....SSSSS....
....SSSSS....
....SSSSS....
....SSSSS....
....SSSSS....
.....SSS.....
......T......
......T......
......T......
layer 0
.............
......S......
..S.......S..
.............
.........S...
.....SSS.....
.S...SSS...S.
.....SSS.....
.............
....S........
..S.......S..
.............
.............
layer 1
.............
......S......
..S.......S..
.............
.........S...
.............
.S....R....S.
.............
.............
....S........
..S.......S..
.............
.............
layer 2
.............
......S......
..S.......S..
.............
.........S...
.............
.S.........S.
.............
.............
....S........
..S.......S..
.............
.............
layer 3
.............
......R......
..R.......R..
.............
.........S...
.............
.R.........R.
.............
.............
....S........
..R.......R..
.............
.............
layer 4
.............
.............
.............
.............
.........S...
.............
.............
.............
.............
....S........
.............
.............
.............
layer 5
.............
.............
.............
.............
.........S...
.............
.............
.............
.............
....S........
.............
.............
.............
```

=== data/run/prefabs/elite_tower.txt ===
```
// Step 6b: elite, ruined tower base with four braziers
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 5,5
entrance: S
layer -1
...........
.SSSSSSSSS.
.SSSSSSSSS.
.SSSSSSSSS.
.SSSSSSSSS.
.SSSSSSSSS.
.SSSSSSSSS.
.SSSSSSSSS.
.SSSSSSSSS.
.SSSSTSSSS.
.....T.....
layer 0
...........
.S.......S.
..SSSSSSS..
..S.....S..
..S.S...S..
..S...S.S..
..S..S..S..
..S.....S..
..SSSSSSS..
.S.......S.
...........
layer 1
...........
.S.......S.
..SSSSSSS..
..S.....S..
..S.....S..
..S.....S..
..S.....S..
..S.....S..
..SSS.SSS..
.S.......S.
...........
layer 2
...........
.R.......R.
..S.S.SSS..
..S........
..S.....S..
..S.....S..
..S........
..S.....S..
..SSS.SSS..
.R.......R.
...........
layer 3
...........
...........
..S...SS...
...........
..S.....S..
..S.....S..
..S........
...........
..SS.SSSS..
...........
...........
layer 4
...........
...........
..S...S....
...........
..S.....S..
........S..
..S........
...........
..SS..S.S..
...........
...........
layer 5
...........
...........
...........
...........
..S........
...........
..S........
...........
......S.S..
...........
...........
```

=== data/run/prefabs/fortress_a.txt ===
```
// Step 6b: fortress, four corner towers and a central keep
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone C=clay R=roof W=wood B=bush T=trail ==road
pivot: 13,12
entrance: S
layer 0
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSS
SCSSSSCSSSSCSSSSCSSSSCSSSSC
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSS
SCSSSSCSSSSCSSSSCSSSSCSSSSC
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSS
SCSSSSCSSSSCSSSSCSSSSCSSSSC
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSS
SCSSSSCSSSSCSSSSCSSSSCSSSSC
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
...........SSSSS...........
...........SS=SS...........
layer 1
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSS
SCSSSSCSSSSCSSSSCSSSSCSSSSC
.SSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSS.
SCSSSSCSSSSCSSSSCSSSSCSSSSC
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCS.
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSS.
SCSSSSCSSSSCSSSSCSSSSCSSSS.
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSS
SCSSSSCSSSSCSSSSCSSSSCSSSSC
CSSSSCSSSSCSSSSCSSSSCSSSSCS
SSS.C.SSSC.SS.CSSSSCSSSSCSS
...........SS=SS...........
...........................
layer 2
SSSSSSSSSSSSSSSSSSS..SSSSSS
SSSSS.S............S..SSSSS
SSSSS.B.SSSSSSSSSSS...SSSSS
SSSSSB..SSSSSSSSSSS..SSSSSS
SSSSS...SSSSSSSSSSS...SSSSS
S.......SSSSSSSSSSS..S....S
.S......SSSSSSSSSSS......S.
S.......SSSSSSSSSSS...B..S.
........SSSSSSSSSSS........
S.......SSSSSSSSSSS.......S
SS......SSSSSSSSSSS.......S
S..............B...B......S
S...S.S.......B..B........S
S........B................S
S.........B......S.....SS..
S........S................S
S.............S.......SS.SS
SSSSSB............SB..SSSSS
SSSSS..S......SS......SSSSS
SSSSS....S...........BSSSSS
SSSSS.................SSSSS
SSSSSSSSSSS....SS.SSSSSSSSS
...........................
...........................
layer 3
SSSSSSS.SSSSSSSS.S...SSSSSS
SSS.S.................SS.SS
S...S...SSSSSSSSSSS...S...S
S...S...S....S....S...S...S
SSSSS...S.S.......S...SSSSS
S.......S..SS.....S.......S
........SSS.S..S..S........
S.......S.........S........
........S.SS......S........
........S....S....S.......S
........SSSSS.SSSSS.......S
..........................S
S.........................S
S.........................S
S..........................
S.........................S
S..........................
SSSSS.................SSSSS
S...S.................SSS.S
S...S.................S.S.S
S.S.S.................S..SS
SSSSSSSSS......SS.SSSSSSSSS
...........................
...........................
layer 4
SS.SSSS.SSSSSSSS.S...SSS.SS
S...S.................S...S
S...S...SSSSSSSSSSS...S...S
S...S...S.........S...S...S
SS.SS...S.........S...SS.SS
........S.........S.......S
........S.........S........
S.......S.........S........
........S.........S........
........S.........S.......S
........SSSSS.SSSSS.......S
..........................S
S.........................S
S.........................S
S..........................
S.........................S
...........................
SS.SS.................SS.SS
S...S.................S...S
S...S.................S...S
S...S.................S...S
SS.SSSSSS......S...S.SSS.SS
...........................
...........................
layer 5
SSSSSSS.SS...SSS.S...SSSSSS
S...S.................S...S
S...S...SS.SSSSS.SS...S...S
S...S...S.........S...S...S
SSSSS...S.........S...SSSSS
........S.........S.......S
........S.........S........
S.......S.........S........
........S.........S........
........S.........S.......S
........SSSSS.SSSSS.......S
..........................S
S.........................S
..........................S
S..........................
S.........................S
...........................
SSSSS.................SSSSS
S...S.................S...S
S...S.................S...S
S...S.................S...S
SSSSSSSSS......S...S.SSSSSS
...........................
...........................
layer 6
SSSSS.S.S.....S.......SSSSS
S...S.................S...S
S...S...SSSSS.SSSSS...S...S
S...S...S.........S...S...S
SSSSS.............S...SSSSS
........S.........S........
........S.........S........
..................S........
........S.........S........
........S.........S........
........SSSSSSSSSSS.......S
...........................
S.........................S
...........................
S..........................
...........................
...........................
.SS.S.................SSSSS
S.....................S...S
S...S.................S...S
S...S.................S...S
SSSSSS.S.......S...S.SSSSSS
...........................
...........................
layer 7
SS.SS.................SS.SS
S...S.................S...S
S...S...SSSSS.SSSSS...S...S
S...S...SWWW......S...S...S
SS.SS....WWW......S...SS.SS
........SWWW......S........
........SWWW......S........
.........WWW......S........
........SWWW......S........
........SWWW......S........
........SSSSSSSSSSS........
...........................
...........................
...........................
...........................
...........................
...........................
.S..S.................SS.SS
S.....................S...S
S...S.................S...S
S...S.................S...S
SSSSS.................SS.SS
...........................
...........................
layer 8
SSSSS.................SSSSS
S...S.................S...S
S.......SS.S..SSS.S...S...S
S...S...S.........S...S...S
SSSSS.................SSSSS
........S..................
..................S........
..................S........
........S..................
........S..................
........SSSS.S...SS........
...........................
...........................
...........................
...........................
...........................
...........................
....S.................SSSSS
S.....................S...S
S...S.................S...S
....S.................S...S
.S..S.................SSSSS
...........................
...........................
layer 9
SSSSS.................S.SSS
S...S.................S....
S.......S.....SSS.S...S...S
S...S...S.............S...S
SSSSS..................SSSS
........S..................
..................S........
...........................
........S..................
........S..................
........S.S..S....S........
...........................
...........................
...........................
...........................
...........................
...........................
.......................SSSS
......................S...S
S...S.................S...S
....S.....................S
....S.................S..SS
...........................
...........................
layer 10
S.S.S.................S.SSS
......................S....
S...............S.....S...S
S...S.................S...S
.SSSS..................SSSS
...........................
...........................
...........................
........S..................
...........................
........S..................
...........................
...........................
...........................
...........................
...........................
...........................
.......................S.SS
..........................S
..........................S
....S......................
....S.................S..SS
...........................
...........................
layer 11
S.....................S.S..
...........................
S.....................S...S
S...S.....................S
.SS.S..................SSS.
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
.......................S.SS
..........................S
..........................S
....S......................
.........................SS
...........................
...........................
layer 12
S.......................S..
...........................
S.....................S...S
S...S.....................S
.SS.S..................SSS.
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
.........................S.
...........................
...........................
...........................
.........................S.
...........................
...........................
layer 13
S.......................S..
...........................
......................S...S
...........................
....S...................SS.
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
layer 14
...........................
...........................
......................S...S
...........................
........................S..
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
...........................
```

=== data/run/prefabs/fortress_b.txt ===
```
// Step 6b: fortress, gate towers, west keep and a broken east tower
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone C=clay R=roof W=wood B=bush T=trail ==road
pivot: 12,11
entrance: S
layer 0
CSSSSCSSSSCSSSSCSSSSCSSSS
SSSSCSSSSCSSSSCSSSSCSSSSC
SSSCSSSSCSSSSCSSSSCSSSSCS
SSCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSCSSSSCSSSSCSSSSCSSS
CSSSSCSSSSCSSSSCSSSSCSSSS
SSSSCSSSSCSSSSCSSSSCSSSSC
SSSCSSSSCSSSSCSSSSCSSSSCS
SSCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSCSSSSCSSSSCSSSSCSSS
CSSSSCSSSSCSSSSCSSSSCSSSS
SSSSCSSSSCSSSSCSSSSCSSSSC
SSSCSSSSCSSSSCSSSSCSSSSCS
SSCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSCSSSSCSSSSCSSSSCSSS
CSSSSCSSSSCSSSSCSSSSCSSSS
SSSSCSSSSCSSSSCSSSSCSSSSC
SSSCSSSSCSSSSCSSSSCSSSSCS
SSCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSCSSSSCSSSSCSSSSCSSS
..........SSSSS..........
..........SS=SS..........
layer 1
..SSSCSSSSCSSSSCSSSSCSSS.
SSSSCSSSSCSSSSCSSSSCSSSSC
SSSCSSSSCSSSSCSSSSCSSSSCS
SSCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSCSSSSCSSSSCSSSSCSSS
CSSSSCSSSSCSSSSCSSSSCSSSS
SSSSCSSSSCSSSSCSSSSCSSSSC
SSSCSSSSCSSSSCSSSSCSSSSCS
SSCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSCSSSSCSSSSCSSSSCSS.
CSSSSCSSSSCSSSSCSSSSCSSSS
SSSSCSSSSCSSSSCSSSSCSSSS.
SSSCSSSSCSSSSCSSSSCSSSSCS
SSCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSCSSSSCSSSSCSSSSCSSS
CSSSSCSSSSCSSSSCSSSSCSSSS
SSSSCSSSSCSSSSCSSSSCSSSSC
SSSCSSSSCSSSSCSSSSCSSSSCS
.SCSSSSCSSSSCSSSSCSSSSCSS
SCSSSSC.SSSCSSSSC.SSSCSSS
..........SS=SS..........
.........................
layer 2
SSSSSSSSSS.S.SSSSSSSSSSSS
S......S..SS.......SSSSSS
S...SSSSSSSSSSSS...SSSSSS
SS..SSSSSSSSSSSS...SSSSSS
S.S.SSSSSSSSSSSS...SSSSSS
S...SSSSSSSSSSSS..SSSSSSS
S.B.SSSSSSSSSSSS....S...S
S...SSSSSSSSSSSS........S
SS..SSSSSSSSSSSS........S
....SSSSSSSSSSSSSB......S
........................S
......SB........B.......S
S....B...B...........S..S
S..B...SB...............S
S.....S..................
S...SSSSS.S.....SSSSS...S
S...SSSSS.......SSSSS...S
S...SSSSS...B...SSSSS...S
S...SSSSS.......SSSSS...S
S...SSSSS.......SSSSSSSSS
.........................
.........................
layer 3
SSSSSSSSSS.S.SSSSSSSSSSSS
S..................S..S.S
S...SSSSSSSSSSSS...S..S.S
S...SS.S..S.S..S...S...SS
S...S.SSS......S...SSS.SS
S...S........S.S...SSSSSS
S...S.....S..S.S........S
S...S.S........S........S
S...S..........S........S
....SSSSSS.SSSSS........S
........................S
........................S
S.......................S
S.......................S
S........................
S...SSSSS.......SSSSS...S
S...SSS.S.......SSS.S...S
S...S...S.......S..SS...S
S...S.S.S.......S..SS...S
....SSSSS.......SSSSSSSSS
.........................
.........................
layer 4
SSS.S.SS.....S.SSSSSSS.SS
S..................S....S
....SSSSSSSSSSSS...S....S
....S..........S...S....S
S...S..........S...S....S
S...S..........S...SSS.SS
S...S..........S........S
....S..........S........S
....S..........S........S
....SSSSSS.SSSSS........S
........................S
........................S
........................S
S.......................S
S........................
....SS.SS.......SS.SS...S
....S...S.......S...S...S
S...S...S.......S...S...S
....S...S.......S...S...S
....SS.SS.......SS.SS.SSS
.........................
.........................
layer 5
S...S.SS.....S.SSSSSSSSSS
S..................S....S
....SS.SSSSSS.SS...S....S
....S..........S...S....S
S...S..........S...S....S
S...S..........S...SSSSSS
S...S..........S........S
....S..........S........S
....S..........S........S
....SSSSSS.SSSSS........S
........................S
........................S
........................S
S.......................S
S........................
....SSSSS.......SSSSS...S
....S...S.......S...S...S
....S...S.......S...S...S
....S...S.......S...S...S
....SSSSS.......SSSSS.SSS
.........................
.........................
layer 6
S...S.S.........S.SSSSSSS
...................S....S
....SSSSSSSSSSSS...S....S
....S..........S...S....S
S...S..........S...S....S
....S..........S...SSSSSS
S...S..........S........S
....S..........S.........
....S..........S........S
....SSSSSSSSSSSS.........
........................S
.........................
........................S
.........................
S........................
....SSSSS.......SSSSS....
....S...S.......S...S...S
....S...S.......S...S....
....S...S.......S...S...S
....SSSSS.......SSSSS..S.
.........................
.........................
layer 7
...................SSS.SS
...................S....S
....SSSSSS.SSSSS...S....S
....S..........S...S....S
....S..........S...S....S
....S..........S...SSS.SS
....S....................
....S..........S.........
....S..........S.........
....SSSS.SSS.SSS.........
.........................
.........................
.........................
.........................
.........................
....SS.S........SS.SS....
....S...S.......S...S....
........S.......S...S....
....S...S.......S...S....
....SS.SS.......SS.SS....
.........................
.........................
layer 8
...................SSSSSS
...................S....S
....SSSSSS.SSSSS...S....S
....SWWW.......S...S....S
....SWWW.......S...S....S
....SWWW.......S...SSSSSS
....SWWW.................
....SWWW.......S.........
....SWWW.......S.........
....SSSS.SSS.SSS.........
.........................
.........................
.........................
.........................
.........................
....SS.S........SSSSS....
....S...S.......S...S....
........S.......S...S....
....S...S...........S....
....SSSSS.......SSSSS....
.........................
.........................
layer 9
...................S.SS.S
...................S....S
....SSSSSS.S.SSS...S.....
....S..........S...S....S
....S..........S...S....S
....S..........S...SSSSSS
.........................
....S..........S.........
.........................
.....S.S.....S.S.........
.........................
.........................
.........................
.........................
.........................
....S..S........SSSSS....
....S...S.......S...S....
........S.......S...S....
....S...............S....
.....S.SS.......SSSSS....
.........................
.........................
layer 10
...................S.SS.S
...................S....S
....S.S.SS.S.SSS...S.....
....S..........S...S....S
....S..............S....S
...............S...SSSSSS
.........................
...............S.........
.........................
.....S.S.....S.S.........
.........................
.........................
.........................
.........................
.........................
.................SSSS....
....S...........S........
................S........
....S...............S....
.......SS.......SSS.S....
.........................
.........................
layer 11
...................S.S..S
...................S....S
....S....................
...............S........S
....S..............S....S
...............S....SSSSS
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
..................SSS....
....S...........S........
................S........
....S...............S....
.......S........SSS......
.........................
.........................
layer 12
...................S.S..S
...................S....S
.........................
........................S
...................S....S
.......................S.
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
..................SS.....
................S........
................S........
....................S....
.......S........SS.......
.........................
.........................
layer 13
...................S....S
...................S.....
.........................
........................S
...................S....S
.......................S.
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
....................S....
.........................
.........................
.........................
layer 14
.........................
...................S.....
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
.........................
```

=== data/run/prefabs/fortress_c.txt ===
```
// Step 6b: fortress, shell keep in the courtyard, four ragged towers
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone C=clay R=roof W=wood B=bush T=trail ==road
pivot: 14,12
entrance: S
layer 0
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSSC
SCSSSSCSSSSCSSSSCSSSSCSSSSCS
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSSC
SCSSSSCSSSSCSSSSCSSSSCSSSSCS
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSSC
SCSSSSCSSSSCSSSSCSSSSCSSSSCS
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSSC
SCSSSSCSSSSCSSSSCSSSSCSSSSCS
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
SSSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
............SSSSS...........
............SS=SS...........
layer 1
CSSSS.SSSSCSSSSCSS.SCS.SSCSS
SSSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSSC
SCSSSSCSSSSCSSSSCSSSSCSSSSC.
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
.SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSSC
SCSSSSCSSSSCSSSSCSSSSCSSSSCS
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
.SSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
SSCSSSSCSSSSCSSSSCSSSSCSSSSC
.CSSSSCSSSSCSSSSCSSSSCSSSSCS
.SSSSCSSSSCSSSSCSSSSCSSSSCS.
SSSSCSSSSCSSSSCSSSSCSSSSCSSS
SSSCSSSSCSSSSCSSSSCSSSSCSSSS
.SCSSSSCSSSSCSSSSCSSSSCSSSSC
SCSSSSCSSSSCSSSSCSSSSCSSSSCS
CSSSSCSSSSCSSSSCSSSSCSSSSCSS
.SSSCSSSSCSSSSCSSSSCSSSSCSSS
SS.CSSSSCSSSS.SSSSC.S.S.SSSS
............SS=SS...........
............................
layer 2
SSSSSSSSSSSS.SSS.SS..SSSSSSS
SSSSS.......B..........SSSSS
SSSSS.........B........SSSSS
SSSSS........S.........SSSSS
SSSSSSB..S...S.........SSSSS
S..........................S
S.....................B....S
S............S.............S
......S..SSSSSSSSSSB...S....
.........SSSSSSSSSS........S
S........SSSSSSSSSS..S.....S
S.......SSSSSSSSSSS...S.....
S....S...SSSSSSSSSS......S.S
S........SSSSSSSSSSB.......S
S........SSSSSSSSSS..S......
S........SSSSSSSSSSB.......S
S.......S...............S..S
SS..................S......S
SSSSS.S............SB..SSSSS
SSSSS..........S.......SSSSS
SSSSS.B...B.....B......SSSSS
SSSSSS.........B......SSSSSS
SSSSSSSSSSSSS...S.S.SSSSSSSS
............................
............................
layer 3
SSSSSSSSSSS...SS.SS..SSSSSSS
S...S..................S...S
S...S..................S...S
SS..S..................SS..S
SSSSS..................SSSSS
S..........................S
S..........................S
S..........................S
.........SSSSSSSSSS.........
.........S.S....S.S........S
S........S.......SS........S
S........SS....S..S.........
S........S.....S.SS........S
S........S..SS.S..S........S
S........S...S..SSS.........
S........SSSSS.SSSS........S
S..........................S
S..........................S
SSSSS..................SSSSS
S.SSS..................S...S
SS..S..................S...S
S.SSS..................SSSSS
SSSSSSSSSSSSS.....S.SSSSSSSS
............................
............................
layer 4
SS.SSSSSSSS...SS.....SSSS.SS
S...S..................S...S
S...S..................S...S
S...S..................S...S
SS.SS..................SS.SS
S..........................S
S..........................S
S...........................
.........SSSSSSSSSS.........
.........S........S.........
.........S........S........S
S........S........S.........
.........S........S.........
S........S........S.........
S........S........S.........
S........SSSSS.SSSS.........
S..........................S
S..........................S
SS.SS..................SS.SS
S...S..................S...S
S...S..................S...S
S...S..................S...S
SS.SS.SSSSSSS.....S.SSSSS.SS
............................
............................
layer 5
SSSSSSSSSSS...SS.....SSSSSSS
S...S..................S...S
S...S..................S...S
S...S..................S...S
SSSSS..................SSSSS
S..........................S
S..........................S
S...........................
.........SS.S.SS.SS.........
..................S.........
.........S........S........S
S........S........S.........
.........S........S.........
S........S........S.........
S........S........S.........
S........S.S.S.SSSS.........
S..........................S
S...........................
SSSSS..................SSS.S
S...S..................S...S
S...S......................S
S...S..................S...S
SSSSS.SSSSSSS.....S.SS..SSSS
............................
............................
layer 6
SSSSS.S.S.S...S.......SSSSSS
S...S..................S...S
S...S..................S...S
S...S..................S...S
SSSSS..................SSSSS
...........................S
S...........................
............................
.........SSSS.SSSSS.........
..........WWW.....S.........
.........SWWW.....S.........
.........SWWW.....S.........
.........SWWW.....S.........
.........SWWW.....S.........
S........SWWW.....S.........
.........S.S.SSSSSS.........
S...........................
............................
SSSSS..................SSS.S
S...S..................S...S
S...S......................S
S...S..................S...S
SSSSS.S.S.S.S.....S.S...SSSS
............................
............................
layer 7
SS.SS..................SS.SS
S...S..................S...S
....S..................S...S
S......................S...S
SS.SS..................SS.SS
............................
............................
............................
...........S..SS............
..................S.........
............................
.........S........S.........
..................S.........
..................S.........
.........S........S.........
.............SS..SS.........
............................
............................
SS.SS.......................
S...S..................S...S
S...S.......................
S...S..................S...S
SS.SS...................SS.S
............................
............................
layer 8
SSSSS..................SSSSS
S...S..................S...S
....S..................S...S
S......................S...S
SSSSS..................SSSSS
............................
............................
............................
..............SS............
............................
............................
.........S..................
..................S.........
............................
..................S.........
.............S...S..........
............................
............................
.SSSS.......................
S......................S....
....S.......................
S...S..................S...S
.SSSS...................S..S
............................
............................
layer 9
SSSSS...................SSSS
S......................S...S
....S..................S....
S......................S...S
SSSS...................SSSSS
............................
............................
............................
............................
............................
............................
.........S..................
............................
............................
..................S.........
.................S..........
............................
............................
.SSSS.......................
S......................S....
....S.......................
S...S..................S...S
.SSSS...................S..S
............................
............................
layer 10
SS.SS...................SSSS
.......................S...S
.......................S....
S......................S...S
S.SS...................SSSSS
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
.S.S........................
.......................S....
....S.......................
....S.......................
.S......................S...
............................
............................
layer 11
SS.SS...................SSS.
.......................S...S
.......................S....
S......................S...S
S.SS...................SSSS.
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
....S.......................
.S..........................
............................
............................
layer 12
.........................SS.
.......................S...S
............................
.......................S....
S.S.....................SSS.
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
.S..........................
............................
............................
layer 13
..........................S.
.......................S...S
............................
.......................S....
........................SSS.
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
layer 14
............................
.......................S...S
............................
............................
..........................S.
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
............................
```

=== data/run/prefabs/ruin_arch.txt ===
```
// Step 6b: scenery, ruined arch with one fallen shoulder
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone B=bush C=clay
pivot: 4,1
entrance: none
layer 0
SS...S.SB
SB..S..SS
SS.....SS
layer 1
SS.....SS
SS.....SS
SS.....SS
layer 2
SS.....SS
SS.....SS
SS.....SS
layer 3
SS.....SS
SS.....SS
SS.....SS
layer 4
SS.....SS
SS.....SS
SS.....SS
layer 5
SSS...SSS
SSS...SSS
SSS....SS
layer 6
..SS..SSS
..SS..SSS
..SS..SSS
layer 7
...SSS...
...SSS.S.
...SSS...
```

=== data/run/prefabs/ruin_circle.txt ===
```
// Step 6b: scenery, standing-stone circle with a fallen stone and an altar slab
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone B=bush C=clay
pivot: 5,5
entrance: none
layer -1
...........
...........
...........
...........
....SSS....
....SSS....
....SSS....
...........
...........
...........
...........
layer 0
.....S.....
........S..
.S.........
...........
..........S
.....S.....
S..........
..........S
........SS.
..B......B.
...S...S...
layer 1
.....S.....
........S..
.S.........
...........
..........S
...........
S..........
..........S
...........
...........
...S...S...
layer 2
.....S.....
........S..
.S.........
...........
..........S
...........
...........
...........
...........
...........
...S...S...
layer 3
.....S.....
...........
...........
...........
..........S
...........
...........
...........
...........
...........
.......S...
```

=== data/run/prefabs/ruin_terraces.txt ===
```
// Step 6b: scenery, stepped ruin terraces with broken edges
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone B=bush C=clay
pivot: 6,5
entrance: none
layer 0
SSCCCCCCCCCSC
CSSSSSSSSSSSC
SSSSSSSSSSSSS
CSSCSCCCCCSSC
CSSCCSSSCCSSC
CSSCCSSSCCSSC
SSSSCSSSCCSSS
CSSSCCCCSCSSC
CSSSSSSSSSSSC
CSSSSSSSSSSSS
CSCCCSCCCSCCS
layer 1
.............
.SSSSSSSS.S..
.SSSSSSSSS.S.
.S.CSCCCCC...
.S.CCSSSCCSS.
..SCCSSSCC...
.SSSCSSSCCS..
.SSSCCCCSCSS.
.SSSSS..SSSS.
..SSSS.SSSS..
.............
layer 2
.............
.............
..B..........
...CSCCCCC...
...CCSSSCC...
...CCSSSCC...
....CSSS.C...
...SC.CCSC...
..........B..
.............
.............
layer 3
.............
.............
.............
.............
.....SSS.....
.....SSS.....
.....SSS.....
.............
.............
.............
.............
layer 4
.............
.............
.............
.............
.....S.S.....
.............
.....S.S.....
.............
.............
.............
.............
layer 5
.............
.............
.............
.............
.....S.......
.............
.......S.....
.............
.............
.............
.............
layer 6
.............
.............
.............
.............
.............
.............
.......S.....
.............
.............
.............
.............
```

=== data/run/prefabs/ruin_tower.txt ===
```
// Step 6b: scenery, lone tower, 3 wide, 8 to 11 tall
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone B=bush C=clay
pivot: 1,1
entrance: none
layer 0
SSS
SSS
SSS
layer 1
SSS
SSS
SSS
layer 2
SSS
S.S
SSS
layer 3
SSS
S.S
SSS
layer 4
SSS
S.S
SSS
layer 5
S.S
S.S
S.S
layer 6
SSS
S.S
SSS
layer 7
SSS
..S
SSS
layer 8
SSS
S..
.SS
layer 9
SSS
S..
..S
layer 10
S.S
...
..S
layer 11
S.S
...
...
```

=== data/run/prefabs/ruin_wall.txt ===
```
// Step 6b: scenery, broken wall run with a window gap
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone B=bush C=clay
pivot: 7,1
entrance: none
layer 0
SSSSSSSSSSSSSS
SSBSSSSSSSSSSS
layer 1
SSS.....SSS...
S........SB...
layer 2
S........S....
S.............
```

=== data/run/prefabs/sample_hut.txt ===
```
// Step 6a sample prefab: small timber hut with a stone chimney and a door step.
// One character per voxel. Rows = z (north at the top), columns = x. "." = air.
// "layer N" = voxels N above the footprint floor (0 = first voxel over the ground, negative = foundation below it).
// Missing layers are air. All layers need the same number of rows and the same row length (that rectangle is the footprint).
// pivot = footprint cell that lands on the placement point (default: centre). entrance = N / E / S / W / none.
// door = footprint cell on the entrance side (default: middle of that side).
palette: W=wood S=stone R=roof
pivot: 2,2
entrance: S
layer 0
WWWWW
WS..W
W...W
WW.WW
..S..
layer 1
WWWWW
WS..W
W...W
WW.WW
.....
layer 2
WWWWW
WS..W
W...W
WWWWW
.....
layer 3
RRRRR
RSRRR
RRRRR
RRRRR
.....
layer 4
.....
.SRR.
.RRR.
.....
.....
layer 5
.....
.S...
.....
.....
.....
```

=== data/run/prefabs/shrine_a.txt ===
```
// Step 6b: shrine, stone ring with altar and 4 lanterns
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay ==road
pivot: 5,5
entrance: S
layer -1
...........
...........
..SSSSSSS..
..SSSSSSS..
..SSSSSSS..
..SSSSSSS..
..SSSSSSS..
..SSSSSSS..
..SSSSSSS..
.....T.....
.....T.....
layer 0
...........
.....S.....
..S.....S..
...W...W...
....SSS....
.S..SSS..S.
....SSS....
...W...W...
..S.....S..
...........
...........
layer 1
...........
.....S.....
..S.....S..
...W...W...
...........
.S...R...S.
...........
...W...W...
..S.....S..
...........
...........
layer 2
...........
.....S.....
..S.....S..
...R...R...
...........
.S.......S.
...........
...R...R...
..S.....S..
...........
...........
layer 3
...........
.....S.....
...........
...........
...........
.........S.
...........
...........
..S........
...........
...........
```

=== data/run/prefabs/shrine_b.txt ===
```
// Step 6b: shrine, small temple with plinth, pillars, roof and lanterns
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay ==road
pivot: 4,6
entrance: S
layer -1
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
...SSS...
...SSS...
....T....
layer 0
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
.SSSSSSS.
...S.S...
..W...W..
.........
layer 1
.........
..SSSSS..
..SSSSS..
..SSSSS..
..SSSSS..
..SSSSS..
..SSSSS..
..SSSSS..
...S.S...
.........
..W...W..
.........
layer 2
.........
..SSSSS..
..SSSSS..
..S...S..
.........
.........
.........
..S...S..
.........
.........
..R...R..
.........
layer 3
.........
..SSSSS..
..SSRSS..
..S...S..
.........
.........
.........
..S...S..
.........
.........
.........
.........
layer 4
.........
..S...S..
.........
.........
.........
.........
.........
..S...S..
.........
.........
.........
.........
layer 5
.........
..S...S..
.........
.........
.........
.........
.........
..S...S..
.........
.........
.........
.........
layer 6
.........
..RRRRR..
..RRRRR..
..RRRRR..
..RRRRR..
..RRRRR..
..RRRRR..
..RRRRR..
.........
.........
.........
.........
layer 7
.........
...RRR...
...RRR...
...RRR...
...RRR...
...RRR...
...RRR...
...RRR...
.........
.........
.........
.........
layer 8
.........
....R....
....R....
....R....
....R....
....R....
....R....
....R....
.........
.........
.........
.........
```

=== data/run/prefabs/shrine_c.txt ===
```
// Step 6b: shrine, lantern garden with a small hall
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay ==road
pivot: 5,5
entrance: S
layer -1
...........
.TTTSSSTTT.
.TTTSSSTTT.
.TTTSSSTTT.
.TTTSSSTTT.
.TTTTSTTTT.
.TTTTSTTTT.
.TTTTSTTTT.
.TTTTSTTTT.
.TTTTSTTTT.
.....S.....
layer 0
...........
...PPPPP...
.B.P.S.P.B.
...P...P...
...PP.PP...
...W...W...
..W.....W..
...........
.B..B.B..B.
..W.....W..
SSSS...SSSS
layer 1
...........
...PPPPP...
...P...P...
...P...P...
...PP.PP...
...W...W...
..W.....W..
...........
...........
..W.....W..
...........
layer 2
...........
...PPPPP...
...P...P...
...P...P...
...PPPPP...
...R...R...
..R.....R..
...........
...........
..R.....R..
...........
layer 3
...........
...RRRRR...
...RRRRR...
...RRRRR...
...RRRRR...
...........
...........
...........
...........
...........
...........
layer 4
...........
....RRR....
....RRR....
....RRR....
....RRR....
...........
...........
...........
...........
...........
...........
layer 5
...........
.....R.....
.....R.....
.....R.....
.....R.....
...........
...........
...........
...........
...........
...........
```

=== data/run/prefabs/start_camp_a.txt ===
```
// Step 6b: start, landing camp: tent, fire, crates, flag
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 4,4
entrance: S
layer -1
........
........
........
........
...TT...
...TT...
...TT...
...TT...
layer 0
WRRRRRR.
.RR..RR.
.RR..RR.
.RR..RR.
....SSS.
WW..SWS.
WW..SSS.
........
layer 1
W.RRRR..
..R..R..
..R..R..
..R..R..
........
WW...R..
WW......
........
layer 2
W.RRRR..
..RRRR..
..RRRR..
..RRRR..
........
........
........
........
layer 3
WR......
........
........
........
........
........
........
........
layer 4
WR......
........
........
........
........
........
........
........
layer 5
WR......
........
........
........
........
........
........
........
```

=== data/run/prefabs/start_camp_b.txt ===
```
// Step 6b: start, landing stones: plank pad, four posts, banner, trail
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: S=stone W=wood R=roof T=trail B=bush P=plank C=clay
pivot: 4,4
entrance: S
layer -1
........
..PPPP..
..PPPP..
..PPPP..
..PPPP..
...TT...
...TT...
...TT...
layer 0
.W....W.
........
......W.
........
........
.W....W.
.......B
B.......
layer 1
.W....W.
........
......W.
........
........
.W....W.
........
........
layer 2
.W....W.
........
......WR
........
........
.W....W.
........
........
layer 3
.R....R.
........
......WR
........
........
.R....R.
........
........
layer 4
........
........
......WR
........
........
........
........
........
```

=== data/run/prefabs/village_a.txt ===
```
// Step 6b: village, straight lane: 4 houses, well, stall, low walls
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: C=clay W=wood R=roof S=stone ==road T=trail P=plank B=bush A=water
pivot: 10,10
entrance: S
layer -1
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
......========......
......===A====......
......========......
......========......
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
layer 0
....................
.WCCCCW.............
.C....C......WCCCW..
.C...........C...C..
.C....C.B....C...C..
.WCCCCW..........C..
...........B.C...C..
.............WCCCW..
........SSS.........
S.......S.S........S
S.......SSS........S
S..................S
............B.......
..WCCCW......WCCCCW.
..C...C......C....C.
..C.....B.........C.
..C...C......C....C.
..WCCCW......WCCCCW.
...........WPW......
SSSSSSSS...WPWSSSSSS
layer 1
....................
.WCC.CW.............
.C....C......WC.CW..
.C...........C...C..
.C....C......C...C..
.WCCCCW..........C..
.............C...C..
.............WCCCW..
........W.W.........
S...................
S.......W.W.........
....................
....................
..WC.CW......WCC.CW.
..C...C......C....C.
..C...............C.
..C...C......C....C.
..WCCCW......WCCCCW.
...........W.W......
...........W.W.SSS..
layer 2
....................
.WCCCCW.............
.C....C......WCCCW..
.C....W......C...C..
.C....C......C...C..
.WCCCCW......W...C..
.............C...C..
.............WCCCW..
........W.W.........
....................
........W.W.........
....................
....................
..WCCCW......WCCCCW.
..C...C......C....C.
..C...W......W....C.
..C...C......C....C.
..WCCCW......WCCCCW.
...........W.W......
...........W.W......
layer 3
....................
.RRRRRR.............
.RRRRRR......RRRRR..
.RRRRRR......RRRRR..
.RSRRRR......RRRRR..
.RRRRRR......RRRRR..
.............RRRRR..
.............RRRRR..
........RRR.........
........RRR.........
........RRR.........
....................
....................
..RRRRR......RRRRRR.
..RRRRR......RRRRRR.
..RRRRR......RRRRRR.
..RRRRR......RSRRRR.
..RRRRR......RRRRRR.
...........RRR......
...........RRR......
layer 4
....................
....................
.RRRRRR.......RRR...
.RRRRRR.......RRR...
.RSRRRR.......RRR...
..............RRR...
..............RRR...
..............RRR...
....................
.........R..........
....................
....................
....................
...RRR..............
...RRR.......RRRRRR.
...RRR.......RRRRRR.
...RRR.......RSRRRR.
...RRR..............
....................
....................
layer 5
....................
....................
...............R....
.RRRRRR........R....
..S............R....
...............R....
...............R....
...............R....
....................
....................
....................
....................
....................
....R...............
....R...............
....R........RRRRRR.
....R.........S.....
....R...............
....................
....................
layer 6
....................
....................
....................
....................
..S.................
....................
....................
....................
....................
....................
....................
....................
....................
....................
....................
....................
..............S.....
....................
....................
....................
layer 7
....................
....................
....................
....................
..S.................
....................
....................
....................
....................
....................
....................
....................
....................
....................
....................
....................
..............S.....
....................
....................
....................
```

=== data/run/prefabs/village_b.txt ===
```
// Step 6b: village, round green: 5 houses round a plaza, well, low walls
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: C=clay W=wood R=roof S=stone ==road T=trail P=plank B=bush A=water
pivot: 10,9
entrance: S
layer -1
....................
....................
....................
....................
....................
.....==========.....
.....==========.....
....============....
....=====A======....
....============....
.....==========.....
.....==========.....
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
layer 0
.WCCCCW.WCCCW.WCCCW.
.C....C.C...C.C...C.
.C....C.C...C.C...C.
.WCC.CW.WC.CW.WC.CW.
......B......B......
....................
WCCW............WCCW
C..C....SSS.....C..C
C.......S.S........C
C..C....SSS.....C..C
WCCW............WCCW
....................
....................
S....B.........B...S
S...........WPW....S
S...........WPW....S
S..................S
SSSSSSSS....SSSSSSSS
layer 1
.W.CCCW.W.CCW.W.CCW.
.C....C.C...C.C...C.
.C....C.C...C.C...C.
.WCC.CW.WC.CW.WC.CW.
....................
....................
WC.W............WC.W
C..C....W.W.....C..C
C..................C
C..C....W.W.....C..C
WCCW............WCCW
....................
....................
S..................S
S...........W.W.....
S...........W.W.....
...................S
......SS..........S.
layer 2
.WCCCCW.WCCCW.WCCCW.
.C....C.C...C.C...C.
.C....C.C...C.C...C.
.WCCWCW.WCWCW.WCWCW.
....................
....................
WCCW............WCCW
C..C....W.W.....C..C
C..W............W..C
C..C....W.W.....C..C
WCCW............WCCW
....................
....................
....................
............W.W.....
............W.W.....
....................
....................
layer 3
.RRRRRR.RRRRR.RRRRR.
.RRRRRR.RRRRR.RRRRR.
.RSRRRR.RRRRR.RSRRR.
.RRRRRR.RRRRR.RRRRR.
....................
....................
WCCW............RRRR
C..C....RRR.....RRSR
C..C....RRR.....RRRR
C..C....RRR.....RRRR
WCCW............RRRR
....................
....................
....................
............RRR.....
............RRR.....
....................
....................
layer 4
....................
.RRRRRR.RRRRR.RRRRR.
.RSRRRR.RRRRR.RSRRR.
....................
....................
....................
RRRR.............RR.
RRRR.............RS.
RRRR.....R.......RR.
RRRR.............RR.
RRRR.............RR.
....................
....................
....................
....................
....................
....................
....................
layer 5
....................
....................
..S............S....
....................
....................
....................
.RR.................
.RR...............S.
.RR.................
.RR.................
.RR.................
....................
....................
....................
....................
....................
....................
....................
layer 6
....................
....................
..S............S....
....................
....................
....................
....................
..................S.
....................
....................
....................
....................
....................
....................
....................
....................
....................
....................
```

=== data/run/prefabs/village_c.txt ===
```
// Step 6b: village, crossroads: 5 houses, well, stall, walls
// Generated by tools/make_prefabs.py (hand edits are fine, the .txt is the source once written).
palette: C=clay W=wood R=roof S=stone ==road T=trail P=plank B=bush A=water
pivot: 10,9
entrance: S
layer -1
....................
....................
....................
....................
....................
....................
====================
====================
.......======.......
.......======.......
.......==A===.......
.......======.......
.......======.......
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
.........==.........
layer 0
.WCCCW.WCCCCW.WCCCW.
.C...C.C....C.C...C.
.C...C.C....C.C...C.
.C...C.C....C.C...C.
.WC.CW.WCC.CW.WC.CW.
....................
....................
....................
....................
......B.SSS..B......
........S.S.........
.WCCCW..SSS...WCCCW.
.C...C........C...C.
.C................C.
.C...C.B......C...C.
.WCCCW.....WW.WCCCW.
...........PP......S
S..........WW...B..S
SSSSSSSS....SSSSSSSS
layer 1
.W.CCW.W.CCCW.W.CCW.
.C...C.C....C.C...C.
.C...C.C....C.C...C.
.C...C.C....C.C...C.
.WC.CW.WCC.CW.WC.CW.
....................
....................
....................
....................
........W.W.........
....................
.WC.CW..W.W...WC.CW.
.C...C........C...C.
.C................C.
.C...C........C...C.
.WCCCW.....WW.WCCCW.
...................S
...........WW.......
....S..........SS..S
layer 2
.WCCCW.WCCCCW.WCCCW.
.C...C.C....C.C...C.
.C...C.C....C.C...C.
.C...C.C....C.C...C.
.WCWCW.WCCWCW.WCWCW.
....................
....................
....................
....................
........W.W.........
....................
.WCCCW..W.W...WCCCW.
.C...C........C...C.
.C...W........W...C.
.C...C........C...C.
.WCCCW.....WW.WCCCW.
....................
...........WW.......
....................
layer 3
.RRRRR.RRRRRR.RRRRR.
.RRRRR.RRRRRR.RRRRR.
.RRRRR.RRRRRR.RRRRR.
.RRRRR.RSRRRR.RRRRR.
.RRRRR.RRRRRR.RRRRR.
....................
....................
....................
....................
........RRR.........
........RRR.........
.RRRRR..RRR...RRRRR.
.RRRSR........RRRRR.
.RRRRR........RRRRR.
.RRRRR........RRRRR.
.RRRRR.....RR.RRRRR.
...........RR.......
...........RR.......
....................
layer 4
..RRR..........RRR..
..RRR..RRRRRR..RRR..
..RRR..RRRRRR..RRR..
..RRR..RSRRRR..RRR..
..RRR..........RRR..
....................
....................
....................
....................
....................
.........R..........
..RRR..........RRR..
..RRS..........RRR..
..RRR..........RRR..
..RRR..........RRR..
..RRR..........RRR..
....................
....................
....................
layer 5
...R............R...
...R............R...
...R...RRRRRR...R...
...R....S.......R...
...R............R...
....................
....................
....................
....................
....................
....................
...R............R...
...RS...........R...
...R............R...
...R............R...
...R............R...
....................
....................
....................
layer 6
....................
....................
....................
........S...........
....................
....................
....................
....................
....................
....................
....................
....................
....S...............
....................
....................
....................
....................
....................
....................
layer 7
....................
....................
....................
........S...........
....................
....................
....................
....................
....................
....................
....................
....................
....S...............
....................
....................
....................
....................
....................
....................
```

=== docs/STATE.md ===
```md
# STATE
Last step done: 7c (animation). Written, NOT run: no Godot in the authoring sandbox. Run with Godot 4.7: `godot --headless -s res://scripts/tools/overworld_anim_test.gd` (expect FAILS 0; read the per-prefab lines for the smoke sources), `overworld_waterfall_test.gd` (its slice checks changed, see below), `overworld_dressing_test.gd`, `overworld_stamp_test.gd`. Then open the map: the console prints `[anim]` lines (animated vertices, emitters, puffs, draw calls with / without animation); F1 switches the animation on / off. The Image gate is due now (after 7c).
Files new: data/run/overworld_anim.gd (tunables, SMOKE_RULES per prefab), shaders/overworld_voxel_anim.gdshader (chunk shader: vertex colour, unshaded, clip plane, water shimmer, waterfall streaks, foam flicker), shaders/overworld_smoke.gdshader, scripts/run/overworld_anim.gd (OverworldAnim: find_emitters, stamp_emitters, stamp_obstacles, build_smoke, report_lines; pure logic), scripts/run/overworld/overworld_anim_debug.gd (F1 + draw-call report), scripts/tools/overworld_anim_test.gd.
Files changed: scripts/run/voxel_chunk_mesher.gd (faces of WATER / FALL / FOAM carry UV.x = 1 / 2 / 3; a chunk without them gets no UV array; geometry and colours unchanged), scripts/run/voxel_chunk_view.gd (one ShaderMaterial for all chunks replaces the StandardMaterial3D and the separate clip material; set_animated(), is_clipped(), anim_stats(); set_clip_z / clear_clip kept), scripts/run/map_furniture.gd (mist: obstacles argument, relief limit, inset guard), scripts/run/run_map_view.gd (obstacles to the mist, Smoke node under MapFurniture, AnimDebug node), scripts/tools/overworld_waterfall_test.gd (slice checks read view.is_clipped() / the clip_z uniform instead of "is a ShaderMaterial").
Public API: `OverworldAnim.stamp_emitters(plan) -> Array[Dictionary]` ({kind CHIMNEY / FIRE, pos, entry, prefab, vox}); `OverworldAnim.build_smoke(emitters, seed) -> MultiMeshInstance3D` (meta smoke_stats); `VoxelChunkView.set_animated(bool)`; `MapFurniture.build_mist(..., is_land, obstacles)`.
Contract kept: decor children Roads, Bridges, Landmarks; height_fn; terrain meta untouched; voxel hash and mesh geometry unchanged; F8 props toggle hides smoke with the mist (it is a child of MapFurniture).
Draw calls: water, waterfalls and foam add none (same chunk draw calls, new material). Smoke adds 1 (one MultiMesh for every chimney and fire). Mist is unchanged (up to 6 sprites).
Known gaps: smoke sources come from prefab voxel patterns (chimney = stone column above a roof, flame = isolated ROOF voxel on WOOD / STONE), listed per prefab in data/run/overworld_anim.gd SMOKE_RULES; a new prefab needs an entry. Water has no flow direction (bands and glints only). The mist rises over prefabs but not over tree canopies. Shader colours work on the placeholder palette; 8a will change COLORS, not the shader. Mist may place fewer clouds than before where relief is high (MIST_MAX_RELIEF): read the `mist` lines.
```

=== scenes/run/battle.tscn ===
```
[gd_scene load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/run/stub_screen.gd" id="1_stub"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[node name="Stub" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_stub")
title_text = "Battle (stub)"
button_text = "Continue"
next_state = "reward"
starts_run = false
[node name="Box" type="VBoxContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -150.0
offset_top = -60.0
offset_right = 150.0
offset_bottom = 60.0
grow_horizontal = 2
grow_vertical = 2
[node name="Label" type="Label" parent="Box"]
layout_mode = 2
horizontal_alignment = 1
[node name="Button" type="Button" parent="Box"]
layout_mode = 2
```

=== scenes/run/campfire.tscn ===
```
[gd_scene load_steps=4 format=3]
[ext_resource type="Script" path="res://scripts/run/campfire_screen.gd" id="1_s"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[ext_resource type="Script" path="res://ui/hud/hud_divider.gd" id="3_div"]
[node name="Campfire" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_s")
[node name="Bg" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.784314, 0.815686, 0.752941, 1)
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
[node name="Panel" type="PanelContainer" parent="Center"]
layout_mode = 2
[node name="Box" type="VBoxContainer" parent="Center/Panel"]
custom_minimum_size = Vector2(380, 0)
layout_mode = 2
theme_override_constants/separation = 10
[node name="TitleLabel" type="Label" parent="Center/Panel/Box"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Campfire"
horizontal_alignment = 1
[node name="Divider" type="Control" parent="Center/Panel/Box"]
layout_mode = 2
script = ExtResource("3_div")
vertical = false
[node name="RestButton" type="Button" parent="Center/Panel/Box"]
layout_mode = 2
text = "Rest (heal 40%)"
[node name="Report" type="VBoxContainer" parent="Center/Panel/Box"]
layout_mode = 2
theme_override_constants/separation = 4
[node name="ContinueButton" type="Button" parent="Center/Panel/Box"]
layout_mode = 2
text = "Continue"
```

=== scenes/run/defeat.tscn ===
```
[gd_scene load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/run/end_screen.gd" id="1_s"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[node name="Defeat" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_s")
victory = false
[node name="Bg" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.784314, 0.815686, 0.752941, 1)
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
[node name="Panel" type="PanelContainer" parent="Center"]
layout_mode = 2
[node name="Box" type="VBoxContainer" parent="Center/Panel"]
custom_minimum_size = Vector2(420, 0)
layout_mode = 2
theme_override_constants/separation = 10
```

=== scenes/run/encounter_card.tscn ===
```
[gd_scene load_steps=3 format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[sub_resource type="GDScript" id="GDScript_card"]
script/source = "extends Control
## The story card shown when the token reaches a room: a framed 1-bit panel (frame_box.gd, the HUD theme's font)
## with the room type as title, the text typed out, the outcome line and two buttons. Display only: it knows
## nothing about the run. run_map_view.gd calls show_card() and listens for press_on / turn_back.
## Typing runs at CHARS_PER_SECOND; any key press shows all the text at once (and every key press is eaten
## while the card is open, so Q / E / Space do not move the camera under it). The mouse (wheel, pan) still works.
signal press_on
signal turn_back
const FrameBox = preload(\"res://ui/hud/frame_box.gd\")
const Palette = preload(\"res://ui/theme/gbc_palette.gd\")
const CHARS_PER_SECOND := 40.0
const MARGIN_X := 16.0
const MARGIN_Y := 12.0
const TEXT_WIDTH := 420.0
const BOTTOM_GAP := 24.0
@onready var _panel: PanelContainer = $Panel
@onready var _title: Label = $Panel/Box/Title
@onready var _text: Label = $Panel/Box/Text
@onready var _outcome: Label = $Panel/Box/Outcome
@onready var _press: Button = $Panel/Box/Buttons/PressOn
@onready var _back: Button = $Panel/Box/Buttons/TurnBack
var _progress := 0.0
var _typing := false
func _ready() -> void:
	var box := FrameBox.new()
	box.face = Palette.PANEL
	box.edge = Palette.INK
	box.edge_w = 2
	box.ring = true
	box.ring_color = Palette.INK
	box.set_content_margin(SIDE_LEFT, MARGIN_X)
	box.set_content_margin(SIDE_RIGHT, MARGIN_X)
	box.set_content_margin(SIDE_TOP, MARGIN_Y)
	box.set_content_margin(SIDE_BOTTOM, MARGIN_Y)
	_panel.add_theme_stylebox_override(\"panel\", box)
	_panel.offset_bottom = -BOTTOM_GAP
	_text.custom_minimum_size.x = TEXT_WIDTH
	# Keys belong to \"show all\" while the card is open, so the buttons are mouse-only (no focus, no Enter).
	_press.focus_mode = Control.FOCUS_NONE
	_back.focus_mode = Control.FOCUS_NONE
	_press.pressed.connect(func() -> void: press_on.emit())
	_back.pressed.connect(func() -> void: turn_back.emit())
	visible = false
	set_process(false)
## Opens the card. The full text is laid out at once (so the card never resizes) and revealed character by character.
func show_card(title: String, text: String, outcome: String) -> void:
	_title.text = title.to_upper()
	_text.text = text
	_text.visible_characters = 0
	_outcome.text = outcome
	_outcome.modulate.a = 0.0
	_progress = 0.0
	_typing = true
	visible = true
	set_process(true)
func is_typing() -> bool:
	return _typing
## Shows all the text and the outcome line now.
func finish_typing() -> void:
	_typing = false
	_text.visible_characters = -1
	_outcome.modulate.a = 1.0
	set_process(false)
func visible_text() -> String:
	return _text.text.substr(0, _text.get_total_character_count() if _text.visible_characters < 0 else _text.visible_characters)
func _process(delta: float) -> void:
	_progress += CHARS_PER_SECOND * delta
	_text.visible_characters = int(_progress)
	if _text.visible_characters >= _text.get_total_character_count():
		finish_typing()
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if _typing:
			finish_typing()
		get_viewport().set_input_as_handled()
"
[node name="EncounterCard" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
theme = ExtResource("1_theme")
script = SubResource("GDScript_card")
[node name="Panel" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_bottom = -24.0
grow_horizontal = 2
grow_vertical = 0
[node name="Box" type="VBoxContainer" parent="Panel"]
layout_mode = 2
theme_override_constants/separation = 10
[node name="Title" type="Label" parent="Panel/Box"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
horizontal_alignment = 1
[node name="Text" type="Label" parent="Panel/Box"]
layout_mode = 2
autowrap_mode = 3
[node name="Outcome" type="Label" parent="Panel/Box"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
[node name="Buttons" type="HBoxContainer" parent="Panel/Box"]
layout_mode = 2
theme_override_constants/separation = 12
alignment = 1
[node name="PressOn" type="Button" parent="Panel/Box/Buttons"]
layout_mode = 2
text = "PRESS ON"
[node name="TurnBack" type="Button" parent="Panel/Box/Buttons"]
layout_mode = 2
text = "TURN BACK"
```

=== scenes/run/map.tscn ===
```
[gd_scene load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/run/stub_screen.gd" id="1_stub"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[node name="Stub" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_stub")
title_text = "Run Map (stub)"
button_text = "Continue"
next_state = "battle"
starts_run = false
[node name="Box" type="VBoxContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -150.0
offset_top = -60.0
offset_right = 150.0
offset_bottom = 60.0
grow_horizontal = 2
grow_vertical = 2
[node name="Label" type="Label" parent="Box"]
layout_mode = 2
horizontal_alignment = 1
[node name="Button" type="Button" parent="Box"]
layout_mode = 2
```

=== scenes/run/reward.tscn ===
```
[gd_scene load_steps=5 format=3]
[ext_resource type="Script" path="res://scripts/run/reward_screen.gd" id="1_s"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[ext_resource type="Script" path="res://ui/hud/hud_divider.gd" id="3_div"]
[ext_resource type="PackedScene" path="res://ui/equipment_window.tscn" id="4_window"]
[node name="Reward" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_s")
[node name="Bg" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.784314, 0.815686, 0.752941, 1)
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
[node name="Panel" type="PanelContainer" parent="Center"]
layout_mode = 2
[node name="Box" type="VBoxContainer" parent="Center/Panel"]
custom_minimum_size = Vector2(420, 0)
layout_mode = 2
theme_override_constants/separation = 10
[node name="TitleLabel" type="Label" parent="Center/Panel/Box"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Spoils"
horizontal_alignment = 1
[node name="GoldLabel" type="Label" parent="Center/Panel/Box"]
layout_mode = 2
horizontal_alignment = 1
[node name="Divider" type="Control" parent="Center/Panel/Box"]
layout_mode = 2
script = ExtResource("3_div")
vertical = false
[node name="Cards" type="VBoxContainer" parent="Center/Panel/Box"]
layout_mode = 2
theme_override_constants/separation = 6
[node name="Buttons" type="HBoxContainer" parent="Center/Panel/Box"]
layout_mode = 2
alignment = 1
[node name="EquipButton" type="Button" parent="Center/Panel/Box/Buttons"]
layout_mode = 2
text = "Equip gear"
[node name="ContinueButton" type="Button" parent="Center/Panel/Box/Buttons"]
layout_mode = 2
text = "Continue"
[node name="EquipmentWindow" parent="." instance=ExtResource("4_window")]
layout_mode = 1
```

=== scenes/run/run_map.tscn ===
```
[gd_scene format=3]
[ext_resource type="Script" path="res://scripts/run/run_map_view.gd" id="1_view"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[ext_resource type="Script" path="res://scripts/run/map_top_bar.gd" id="3_bar"]
[ext_resource type="Script" path="res://ui/hud/hud_divider.gd" id="4_divider"]
[ext_resource type="PackedScene" path="res://ui/equipment_window.tscn" id="5_window"]
[sub_resource type="Environment" id="Environment_map"]
background_mode = 1
background_color = Color(0.746667, 0.803137, 0.934902, 1)
ambient_light_source = 2
ambient_light_color = Color(0.58, 0.64, 0.8, 1)
ambient_light_energy = 0.6
tonemap_mode = 2
fog_enabled = true
fog_light_color = Color(0.746667, 0.803137, 0.934902, 1)
fog_density = 0.006
adjustment_enabled = true
adjustment_contrast = 1.05
adjustment_saturation = 1.15
[node name="RunMapView" type="Node3D"]
script = ExtResource("1_view")
[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment_map")
[node name="Sun" type="DirectionalLight3D" parent="."]
[node name="CameraRig" type="Node3D" parent="."]
[node name="Camera" type="Camera3D" parent="CameraRig"]
current = true
fov = 30.0
near = 0.5
far = 200.0
[node name="UI" type="CanvasLayer" parent="."]
[node name="TopBar" type="PanelContainer" parent="UI"]
anchors_preset = 10
anchor_right = 1.0
offset_left = 8.0
offset_top = 8.0
offset_right = -8.0
grow_horizontal = 2
theme = ExtResource("2_theme")
script = ExtResource("3_bar")
[node name="Row" type="HBoxContainer" parent="UI/TopBar"]
layout_mode = 2
[node name="Party" type="HBoxContainer" parent="UI/TopBar/Row"]
layout_mode = 2
size_flags_horizontal = 3
[node name="Divider" type="Control" parent="UI/TopBar/Row"]
layout_mode = 2
script = ExtResource("4_divider")
[node name="GoldLabel" type="Label" parent="UI/TopBar/Row"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Gold 0"
[node name="SkipButton" type="Button" parent="UI/TopBar/Row"]
custom_minimum_size = Vector2(190, 0)
layout_mode = 2
size_flags_vertical = 4
[node name="EquipmentWindow" parent="UI" instance=ExtResource("5_window")]
```

=== scenes/run/shop.tscn ===
```
[gd_scene load_steps=4 format=3]
[ext_resource type="Script" path="res://scripts/run/shop_screen.gd" id="1_s"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[ext_resource type="Script" path="res://ui/hud/hud_divider.gd" id="3_div"]
[node name="Shop" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_s")
[node name="Bg" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.784314, 0.815686, 0.752941, 1)
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
[node name="Panel" type="PanelContainer" parent="Center"]
layout_mode = 2
[node name="Box" type="VBoxContainer" parent="Center/Panel"]
custom_minimum_size = Vector2(560, 0)
layout_mode = 2
theme_override_constants/separation = 10
[node name="TitleLabel" type="Label" parent="Center/Panel/Box"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Shop"
horizontal_alignment = 1
[node name="GoldLabel" type="Label" parent="Center/Panel/Box"]
layout_mode = 2
horizontal_alignment = 1
[node name="Divider" type="Control" parent="Center/Panel/Box"]
layout_mode = 2
script = ExtResource("3_div")
vertical = false
[node name="Rows" type="VBoxContainer" parent="Center/Panel/Box"]
layout_mode = 2
theme_override_constants/separation = 6
[node name="LeaveButton" type="Button" parent="Center/Panel/Box"]
layout_mode = 2
text = "Leave"
```

=== scenes/run/title.tscn ===
```
[gd_scene load_steps=4 format=3]
[ext_resource type="Script" path="res://scripts/run/stub_screen.gd" id="1_s"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[ext_resource type="Script" path="res://ui/hud/hud_divider.gd" id="3_div"]
[node name="Title" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_s")
title_text = "TACTICS RPG"
button_text = "Start"
next_state = "map"
starts_run = true
[node name="Bg" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.784314, 0.815686, 0.752941, 1)
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
[node name="Panel" type="PanelContainer" parent="Center"]
layout_mode = 2
[node name="Box" type="VBoxContainer" parent="Center/Panel"]
custom_minimum_size = Vector2(360, 0)
layout_mode = 2
theme_override_constants/separation = 10
[node name="Label" type="Label" parent="Center/Panel/Box"]
layout_mode = 2
theme_type_variation = &"BannerLabel"
horizontal_alignment = 1
[node name="Divider" type="Control" parent="Center/Panel/Box"]
layout_mode = 2
script = ExtResource("3_div")
vertical = false
[node name="Button" type="Button" parent="Center/Panel/Box"]
layout_mode = 2
```

=== scenes/run/victory.tscn ===
```
[gd_scene load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/run/end_screen.gd" id="1_s"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="2_theme"]
[node name="Victory" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("2_theme")
script = ExtResource("1_s")
victory = true
[node name="Bg" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
color = Color(0.784314, 0.815686, 0.752941, 1)
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
[node name="Panel" type="PanelContainer" parent="Center"]
layout_mode = 2
[node name="Box" type="VBoxContainer" parent="Center/Panel"]
custom_minimum_size = Vector2(420, 0)
layout_mode = 2
theme_override_constants/separation = 10
```

=== scripts/run/campfire_logic.gd ===
```gdscript
extends RefCounted
## Campfire rule: heal every living party unit. Pure logic, no nodes.
const RunTuning = preload("res://scripts/run/run_tuning.gd")
## Heals each living member (hp > 0) by CAMPFIRE_HEAL of max HP, capped at max HP.
## Returns [{name, before, after, max}] in party order.
static func rest(party: Array) -> Array:
	var out: Array = []
	for m in party:
		var max_hp: int = m.unit_data.max_hp
		var before: int = m.current_hp
		if before > 0:
			m.current_hp = mini(max_hp, before + ceili(max_hp * RunTuning.CAMPFIRE_HEAL))
		out.append({"name": m.unit_data.display_name, "before": before, "after": m.current_hp, "max": max_hp})
	return out
```

=== scripts/run/campfire_screen.gd ===
```gdscript
extends Control
## Campfire: one choice. Rest heals the party once per visit, Continue returns to the map.
const CampfireLogic = preload("res://scripts/run/campfire_logic.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const StatBar = preload("res://ui/hud/stat_bar.gd")
const NAME_W := 110.0
@onready var rest_button: Button = $Center/Panel/Box/RestButton
@onready var report: VBoxContainer = $Center/Panel/Box/Report
@onready var continue_button: Button = $Center/Panel/Box/ContinueButton
var _rested := false
func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	rest_button.pressed.connect(_on_rest)
	continue_button.pressed.connect(func() -> void: RunFlow.go("map"))
func _on_rest() -> void:
	if _rested:
		return
	_rested = true
	rest_button.disabled = true
	for row in CampfireLogic.rest(RunState.party):
		report.add_child(_make_row(row))
## Name + the HUD's HP bar, filling from the old value to the healed one.
func _make_row(row: Dictionary) -> HBoxContainer:
	var line := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = row.name
	name_label.custom_minimum_size.x = NAME_W
	line.add_child(name_label)
	var bar: StatBar = StatBar.new()
	bar.fill_color = Palette.hp_color(float(row.after) / maxf(float(row.max), 1.0))
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size.x = 240.0
	line.add_child(bar)
	bar.set_values(row.before, row.max, true)
	bar.set_values(row.after, row.max, false)
	return line
```

=== scripts/run/encounter_builder.gd ===
```gdscript
extends RefCounted
## Turns a map node into battle settings. Pure data, no nodes, no rendering.
## Shared .tres files are never touched: the biome is duplicated, and enemy stats are scaled on the
## Unit after it is built (a duplicated UnitData has no resource_path, and stage_3d.gd picks the
## sprite from that path).
const BiomeData = preload("res://scripts/battle/biome_data.gd")
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const BIOMES := {
	"plains": "res://data/biomes/plains.tres",
	"forest": "res://data/biomes/forest.tres",
	"ridge": "res://data/biomes/ridge.tres",
}
const PLAINS_LAST_LAYER := 2
const FOREST_LAST_LAYER := 5
const SIZES: Array[String] = ["large", "medium", "small"]
const SMALL_LAST_LAYER := 2
const BOSS_UNIT := "res://data/units/orc_warlord.tres"
const BOSS_MAP := "res://scenes/maps/ridge/large/spine.tscn"
## Enemies next to the warlord.
const BOSS_ESCORTS := 2
## Enemy stats grow per layer of depth.
const HP_PER_LAYER := 0.12
const LAYERS_PER_AC := 3
const LAYERS_PER_EXTRA_ENEMY := 3
## An elite fights as if it sat this many layers deeper.
const ELITE_DEPTH_BONUS := 3
## -> {biome_path, map_size, enemy_scale, force_map_path, is_boss}
## enemy_scale = {hp_mult, ac_bonus, extra_enemies, boss}. force_map_path is "" unless it is the boss.
## `rng` is unused for now: every choice here is a function of the node.
static func build(node: RunMap.MapNode, _rng: RandomNumberGenerator) -> Dictionary:
	var is_boss := node.type == RunMap.NodeType.BOSS
	var is_elite := node.type == RunMap.NodeType.ELITE
	var biome_name := "plains"
	if node.layer > FOREST_LAST_LAYER:
		biome_name = "ridge"
	elif node.layer > PLAINS_LAST_LAYER:
		biome_name = "forest"
	var wanted := "small" if node.layer <= SMALL_LAST_LAYER else "medium"
	if is_elite or is_boss:
		wanted = "large"
	# Not every biome has every size (only ridge has large); fall back to the next smaller one.
	var size := wanted
	for i in range(SIZES.find(wanted), SIZES.size()):
		if not MapLoader.list_maps(biome_name, SIZES[i]).is_empty():
			size = SIZES[i]
			break
	var depth := node.layer + (ELITE_DEPTH_BONUS if is_elite else 0)
	return {
		"biome_path": BIOMES[biome_name],
		"map_size": size,
		"enemy_scale": {
			"hp_mult": 1.0 + HP_PER_LAYER * depth,
			"ac_bonus": floori(float(depth) / LAYERS_PER_AC),
			"extra_enemies": floori(float(depth) / LAYERS_PER_EXTRA_ENEMY),
			"boss": is_boss,
		},
		"force_map_path": BOSS_MAP if is_boss else "",
		"is_boss": is_boss,
	}
## A duplicate of `biome` with the enemy count raised (or, for the boss, the warlord first). The roster is
## the list of shared UnitData the biome already uses; it is only re-ordered or repeated, never edited.
static func scaled_biome(biome: BiomeData, enemy_scale: Dictionary) -> BiomeData:
	var b := biome.duplicate() as BiomeData
	var roster: Array[Resource] = []
	roster.assign(biome.enemy_roster)
	if enemy_scale["boss"]:
		roster.insert(0, load(BOSS_UNIT))
		b.enemy_count_min = 1 + BOSS_ESCORTS
		b.enemy_count_max = b.enemy_count_min
	else:
		var extra: int = enemy_scale["extra_enemies"]
		b.enemy_count_min = biome.enemy_count_min + extra
		b.enemy_count_max = biome.enemy_count_max + extra
		var i := 0
		while roster.size() < b.enemy_count_max:  # the first N roster entries spawn, so lengthen it
			roster.append(biome.enemy_roster[i % biome.enemy_roster.size()])
			i += 1
	b.enemy_roster = roster
	return b
## Scales one freshly built enemy Unit. The warlord is already tuned as the boss.
static func scale_enemy(u: Unit, enemy_scale: Dictionary) -> void:
	if u.data.resource_path == BOSS_UNIT:
		return
	u.max_hp = maxi(1, roundi(u.max_hp * float(enemy_scale["hp_mult"])))
	u.hp = u.max_hp
	u.ac += int(enemy_scale["ac_bonus"])
```

=== scripts/run/end_screen.gd ===
```gdscript
extends Control
## Victory / defeat summary: seed, nodes cleared, gold, gear worn by each unit. New Run -> title.
## Same script for both scenes; `victory` picks the heading.
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const RunUi = preload("res://scripts/run/run_ui.gd")
const RunMapView = preload("res://scripts/run/run_map_view.gd")
@export var victory := true
@onready var box: VBoxContainer = $Center/Panel/Box
func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	var heading := RunUi.label(box, "VICTORY" if victory else "DEFEAT", Palette.ACCENT if victory else Palette.HP_RED)
	heading.theme_type_variation = &"BannerLabel"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(RunUi.divider())
	var stats := GridContainer.new()
	stats.columns = 2
	box.add_child(stats)
	_stat(stats, "Seed", str(RunState.seed))
	_stat(stats, "Nodes cleared", str(_nodes_cleared()))
	_stat(stats, "Gold", str(RunState.gold))
	RunUi.label(box, "Gear worn")
	for member in RunState.party:
		var names: Array[String] = []
		for slot in Equipment.ARMOR_SLOTS + Equipment.GEAR_SLOTS:
			var item = member.equipment.get_item(slot)
			if item != null:
				names.append(item.display_name)
		var card := RunUi.card()
		var col := VBoxContainer.new()
		card.add_child(col)
		RunUi.label(col, member.unit_data.display_name, Palette.ACCENT)
		var gear := RunUi.label(col, ", ".join(names) if not names.is_empty() else "nothing", Palette.INK_LIGHT)
		gear.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		gear.custom_minimum_size.x = 380.0
		box.add_child(card)
	var button := Button.new()
	button.text = "New Run"
	button.pressed.connect(_on_new_run)
	box.add_child(button)
## The map view records every node entered. After a defeat the last one was the lost fight.
func _nodes_cleared() -> int:
	var entered: int = RunMapView._visited.size()
	return entered if victory else maxi(0, entered - 1)
func _stat(grid: GridContainer, key: String, value: String) -> void:
	var k := RunUi.label(grid, key, Palette.INK_LIGHT)
	k.custom_minimum_size.x = 160.0
	RunUi.label(grid, value)
func _on_new_run() -> void:
	RunState.end_run()
	RunFlow.go("title")
```

=== scripts/run/loot.gd ===
```gdscript
extends RefCounted
## Gear rolls and gold for a won encounter. Static, pure logic, every roll comes from the rng you pass in.
## The base items in data/items/*.tres are never touched: a roll works on a duplicate().
## Item has no rarity field, so the rolled rarity is kept as metadata on the copy: item.get_meta("rarity").
const Ability = preload("res://scripts/battle/ability.gd")
const Item = preload("res://scripts/inventory/item.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
enum Rarity { COMMON, UNCOMMON, RARE }
const RARITY_NAMES: Array[String] = ["Common", "Uncommon", "Rare"]
## Rarity weights [common, uncommon, rare] at depth 0 and at the boss layer. Linear in between.
const ODDS_SHALLOW: Array[float] = [80.0, 18.0, 2.0]
const ODDS_DEEP: Array[float] = [30.0, 45.0, 25.0]
## Flat bonus per rarity: to every defense pool the base item already has, and to a damaging weapon's damage_bonus.
const DEFENSE_BONUS: Array[int] = [0, 2, 5]
const DAMAGE_BONUS: Array[int] = [0, 1, 3]
## An elite or boss rolls as if it sat this many layers deeper.
const ELITE_RARITY_BONUS := 3
const BOSS_RARITY_BONUS := 6
const BOSS_ROLLS := 3
const ITEMS_DIR := "res://data/items"
static var _bases: Array[Item] = []
## Every non-consumable base item, sorted by path so the same rng gives the same pick.
static func base_items() -> Array[Item]:
	if not _bases.is_empty():
		return _bases
	var files: Array[String] = []
	for f in DirAccess.get_files_at(ITEMS_DIR):
		var file := f.trim_suffix(".remap")  # exported builds list resources as <n>.tres.remap
		if file.ends_with(".tres"):
			files.append(file)
	files.sort()
	for file in files:
		var item := load("%s/%s" % [ITEMS_DIR, file]) as Item
		if item != null and item.item_type != Item.ItemType.CONSUMABLE:
			_bases.append(item)
	return _bases
## A Rarity value. `rarity_bonus` counts as extra layers of depth.
static func roll_rarity(rng: RandomNumberGenerator, layer: int, rarity_bonus: int = 0) -> int:
	var t := clampf(float(layer + rarity_bonus) / RunTuning.BOSS_LAYER, 0.0, 1.0)
	var weights: Array[float] = []
	var total := 0.0
	for i in RARITY_NAMES.size():
		weights.append(lerpf(ODDS_SHALLOW[i], ODDS_DEEP[i], t))
		total += weights[i]
	var roll := rng.randf() * total
	for i in weights.size():
		roll -= weights[i]
		if roll < 0.0:
			return i
	return weights.size() - 1
static func roll_item(rng: RandomNumberGenerator, layer: int, rarity_bonus: int = 0) -> Item:
	var bases := base_items()
	var base: Item = bases[rng.randi() % bases.size()]
	var rarity := roll_rarity(rng, layer, rarity_bonus)
	var item := base.duplicate() as Item
	var defense: int = DEFENSE_BONUS[rarity]
	if item.physical_armor > 0:
		item.physical_armor += defense
	if item.magic_barrier > 0:
		item.magic_barrier += defense
	if item.physical_armor == 0 and item.magic_barrier == 0 and not item.is_weapon():
		item.magic_barrier = defense  # a bare ring or amulet gains a barrier
	var damage: int = DAMAGE_BONUS[rarity]
	if damage > 0 and item.ability != null and not item.ability.damage_dice.is_empty():
		var ability := item.ability.duplicate() as Ability  # the base's Ability stays as it was
		ability.damage_bonus += damage
		item.ability = ability
	item.display_name = "%s %s" % [RARITY_NAMES[rarity], base.display_name]
	item.set_meta("rarity", rarity)
	return item
## Gold for winning at `node`: battle 15-25 + 5 per layer, elite x2, boss flat.
static func gold_for(node: RunMap.MapNode, rng: RandomNumberGenerator) -> int:
	if node.type == RunMap.NodeType.BOSS:
		return RunTuning.BOSS_GOLD
	var gold := rng.randi_range(RunTuning.BATTLE_GOLD_MIN, RunTuning.BATTLE_GOLD_MAX) + RunTuning.GOLD_PER_LAYER * node.layer
	if node.type == RunMap.NodeType.ELITE:
		gold *= RunTuning.ELITE_GOLD_MULT
	return gold
static func rolls_for(node: RunMap.MapNode) -> int:
	return BOSS_ROLLS if node.type == RunMap.NodeType.BOSS else RunTuning.REWARD_ITEMS
static func rarity_bonus_for(node: RunMap.MapNode) -> int:
	match node.type:
		RunMap.NodeType.ELITE:
			return ELITE_RARITY_BONUS
		RunMap.NodeType.BOSS:
			return BOSS_RARITY_BONUS
	return 0
```

=== scripts/run/map_furniture.gd ===
```gdscript
extends Node3D
## Things that sit on the overworld without being part of it. Now: mist.
##
## Mist: at most MIST_COUNT large translucent billboards (Sprite3D, the 32 x 14 "mist" pixel sprite, which has a
## ragged outline and no straight edge), each drifting MIST_SPEED units per second along MIST_WIND over its own
## track and fading in and out at the track's ends, so nothing ever pops. Rules:
## - A mist cloud only exists on ground more than MIST_CLEAR cells from every reachable room, counting the cloud's
##   own radius: its opacity follows how far its nearest edge is past that line, over MIST_FADE_BAND, and chases that
##   value at 1 / MIST_FADE_TIME per second, so a room that becomes reachable (set_reachable) fades the cloud out.
## - A cloud and its whole track stay clear of the slab edge, so it is never drawn over a slab wall.
## - A cloud's home and every point of its track, with the four sides of its disc, lie over land cells (the is_land
##   callable passed to build_mist): no mist over the plain background beyond the coast.
## - Opacity never exceeds MIST_ALPHA (<= 0.4): at least 60% of the terrain colour shows through. Tracks are spaced
##   so two clouds never overlap in the world (they may still cross on screen, where the camera lines them up).
## Same (layout, seed) gives the same clouds. Build with build_mist() once, after the terrain.
## Step 7c (voxel island, mesas 8 - 14 voxels high, prefabs on the ground): the bounds are the land box the view passes in, the track inset
## never takes more than MIST_MAX_INSET_SHARE of the land on a side, a track is dropped where the ground under its disc varies by more than
## MIST_MAX_RELIEF (a flat cloud over a cliff floats far above the foot), and a cloud floats MIST_OBSTACLE_CLEAR above the top of every
## prefab its disc overlaps (the `obstacles` argument: {rect: Rect2 in world x / z, top: float}, see OverworldAnim.stamp_obstacles).
const MapPixels = preload("res://data/run/map_pixels.gd")
const Layout = preload("res://scripts/run/overworld_layout.gd")
const AnimCfg = preload("res://data/run/overworld_anim.gd")
## These belong in overworld_style.gd by the project rule; that file is not part of this step.
const SALT := 0x315A
const MIST_COUNT := 6              # at most this many clouds (4 to this many are tried)
const MIST_MIN := 4
const MIST_WIDTH := 9.0            # world units across; the sprite is 32 px wide
const MIST_ALPHA := 0.35           # top opacity; keep <= 0.4
const MIST_SPEED := 1.0            # units per second
const MIST_TRACK := 5.0            # half the length of a drift track
const MIST_EDGE := 2.0             # units at each end of a track over which the cloud fades in / out
const MIST_CLEAR := 8.0            # no mist this close to a reachable room
const MIST_FADE_BAND := 3.0        # opacity ramps up over this many units past MIST_CLEAR
const MIST_FADE_TIME := 1.5        # seconds a cloud needs to fade fully in or out when rooms change
const MIST_BOTTOM := 0.4           # lowest edge of a cloud above the highest ground under it
const MIST_WIND := Vector2(0.8, 0.6)
const MIST_TRIES := 600
var _rooms: Array[Rect2] = []      # reachable rooms in world units (x / z), edges at cell borders
var _clouds: Array[Dictionary] = []   # {sprite, home: Vector2, phase: float, fade: float}
var _wind := MIST_WIND.normalized()
var _radius := MIST_WIDTH * 0.5
var _half_height := 0.0
var _height_fn := Callable()
var _is_land := Callable()   # Vector2i cell -> bool; invalid = every cell counts as land
var _obstacles: Array = []   # step 7c: {rect: Rect2, top: float}; the cloud floats above these
var _time := 0.0
## Places the clouds. `reachable` = ids of the rooms the player can go to next, `slab_min` / `slab_max` the terrain's
## meta boxes (only x / z are read), `height_fn` the Vector2 -> ground height function, `is_land` the Vector2i cell -> bool
## land test (terrain.is_land), `obstacles` the prefab boxes (step 7c, may be empty). Prints what it placed.
@warning_ignore("shadowed_global_identifier")
func build_mist(layout: Layout.OverworldLayout, reachable: Array, slab_min: Vector3, slab_max: Vector3,
		height_fn: Callable, seed: int, is_land := Callable(), obstacles: Array = []) -> void:
	_height_fn = height_fn
	_is_land = is_land
	_obstacles = obstacles
	_rooms = _room_rects(layout, reachable)
	var tex := MapPixels.sprite("mist")
	if tex == null:
		return
	var pixel := MIST_WIDTH / float(tex.get_width())
	_half_height = tex.get_height() * pixel * 0.5
	var inset := _radius + MIST_TRACK + 1.0
	inset = minf(inset, minf(slab_max.x - slab_min.x, slab_max.z - slab_min.z) * AnimCfg.MIST_MAX_INSET_SHARE)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ SALT
	var want := rng.randi_range(mini(MIST_MIN, MIST_COUNT), MIST_COUNT)
	var spacing := MIST_WIDTH + 2.0 * MIST_TRACK   # tracks (and the clouds on them) never overlap
	var homes: Array[Vector2] = []
	for t in MIST_TRIES:
		if homes.size() >= want:
			break
		var p := Vector2(rng.randf_range(slab_min.x + inset, slab_max.x - inset), rng.randf_range(slab_min.z + inset, slab_max.z - inset))
		if _room_distance(p) < _radius + MIST_TRACK + MIST_CLEAR or not _over_land(p) or _relief(p) > AnimCfg.MIST_MAX_RELIEF:
			continue
		var apart := true
		for h in homes:
			if h.distance_to(p) < spacing:
				apart = false
		if apart:
			homes.append(p)
	for h in homes:
		var s := Sprite3D.new()
		s.name = "Mist%d" % _clouds.size()
		s.texture = tex
		s.pixel_size = pixel
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.modulate = Color(1.0, 1.0, 1.0, 0.0)
		add_child(s)
		_clouds.append({"sprite": s, "home": h, "phase": rng.randf_range(0.0, 2.0 * MIST_TRACK), "fade": _room_fade(h)})
	_time = 0.0
	_update(0.0)
	var where := PackedStringArray()
	for h in homes:
		where.append("(%.0f, %.0f)" % [h.x, h.y])
	print("mist: %d clouds, %d reachable rooms kept clear by %.0f cells, at %s" % [homes.size(), _rooms.size(), MIST_CLEAR, ", ".join(where)])
	var off := 0
	for h in homes:
		if not _over_land(h):
			off += 1
	print("mist clouds not over land: %d" % off)
	var steep := 0
	for h in homes:
		if _relief(h) > AnimCfg.MIST_MAX_RELIEF:
			steep += 1
	print("mist clouds over ground varying more than %.1f units: %d (%d prefab boxes avoided)" % [AnimCfg.MIST_MAX_RELIEF, steep, _obstacles.size()])
## The reachable rooms changed: clouds near the new ones fade out over MIST_FADE_TIME.
@warning_ignore("shadowed_global_identifier")
func set_reachable(layout: Layout.OverworldLayout, reachable: Array) -> void:
	_rooms = _room_rects(layout, reachable)
func _process(delta: float) -> void:
	_update(delta)
## Moves every cloud along its track and sets its opacity: MIST_ALPHA x track-end envelope x room fade.
func _update(delta: float) -> void:
	_time += delta
	var length := 2.0 * MIST_TRACK
	for c in _clouds:
		var along := fposmod(_time * MIST_SPEED + float(c["phase"]), length)
		var p: Vector2 = c["home"] + _wind * (along - MIST_TRACK)
		var env := smoothstep(0.0, MIST_EDGE, along) * smoothstep(0.0, MIST_EDGE, length - along)
		c["fade"] = move_toward(float(c["fade"]), _room_fade(p), delta / MIST_FADE_TIME)
		var s: Sprite3D = c["sprite"]
		var a := minf(MIST_ALPHA, 0.4) * env * float(c["fade"])
		s.modulate.a = a
		s.visible = a > 0.005
		s.position = Vector3(p.x, _ground_top(p) + MIST_BOTTOM + _half_height, p.y)
## true when a cloud homed at `p` is over land cells along its whole track: the centre, and the four sides of the disc
## (70% of its radius), sampled every unit from one end of the track to the other.
func _over_land(p: Vector2) -> bool:
	if not _is_land.is_valid():
		return true
	for t in range(-int(MIST_TRACK), int(MIST_TRACK) + 1):
		var c := p + _wind * float(t)
		for d in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var q: Vector2 = c + d * _radius * 0.7
			if not bool(_is_land.call(Vector2i(roundi(q.x), roundi(q.y)))):
				return false
	return true
## Highest ground under the cloud's disc (centre and four points on 70% of its radius), so it floats clear of it.
func _ground_top(p: Vector2) -> float:
	var top := 0.0
	if _height_fn.is_valid():
		top = float(_height_fn.call(p))
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			top = maxf(top, float(_height_fn.call(p + d * _radius * 0.7)))
	# Step 7c: above the top of every prefab the disc overlaps.
	var disc := Rect2(p - Vector2(_radius, _radius) * 0.7, Vector2(_radius, _radius) * 1.4)
	for o in _obstacles:
		if disc.intersects(o["rect"] as Rect2):
			top = maxf(top, float(o["top"]) + AnimCfg.MIST_OBSTACLE_CLEAR - MIST_BOTTOM)
	return top
## Step 7c: spread (highest - lowest) of the ground under a cloud's disc over its whole track, sampled like _over_land. 0 without a height function.
func _relief(p: Vector2) -> float:
	if not _height_fn.is_valid():
		return 0.0
	var lo := INF
	var hi := -INF
	for t in range(-int(MIST_TRACK), int(MIST_TRACK) + 1):
		var c := p + _wind * float(t)
		for d in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var h := float(_height_fn.call(c + d * _radius * 0.7))
			lo = minf(lo, h)
			hi = maxf(hi, h)
	return hi - lo
## 0 within MIST_CLEAR of a reachable room (measured from the cloud's nearest edge), 1 from MIST_FADE_BAND further.
func _room_fade(p: Vector2) -> float:
	if _rooms.is_empty():
		return 1.0
	return smoothstep(0.0, MIST_FADE_BAND, _room_distance(p) - _radius - MIST_CLEAR)
## Distance from `p` to the nearest reachable room's footprint (INF with none).
func _room_distance(p: Vector2) -> float:
	var best := INF
	for r in _rooms:
		var dx := maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
		var dz := maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
		best = minf(best, Vector2(dx, dz).length())
	return best
@warning_ignore("shadowed_global_identifier")
static func _room_rects(layout: Layout.OverworldLayout, reachable: Array) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for id in reachable:
		if layout.rooms.has(id):
			var fp: Rect2i = layout.rooms[id]
			out.append(Rect2(Vector2(fp.position) - Vector2(0.5, 0.5), Vector2(fp.size)))
	return out
```

=== scripts/run/map_generator.gd ===
```gdscript
extends RefCounted
## Builds a RunMap from one RandomNumberGenerator. Same rng state in, same map out (only `rng` is used).
## Numbers live in run_tuning.gd; the two below are generator-only.
## Every layer has one node per column (a layer may drop one column), edges never cross, and each
## layer branches. Layers 0..LAYERS-1 are regular, the boss layer follows.
const RunMap = preload("res://scripts/run/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
## pos_jitter is rolled in [-JITTER, JITTER] on each axis.
const JITTER := 0.25
const MAX_ATTEMPTS := 10
## At least this many nodes per layer must have two forward edges.
const MIN_BRANCHING := 2
static func generate(rng: RandomNumberGenerator) -> RunMap:
	var map: RunMap = null
	for attempt in MAX_ATTEMPTS:
		map = _generate_once(rng)
		if _validate(map):
			break
		if attempt == MAX_ATTEMPTS - 1:
			push_warning("MapGenerator: map failed validation %d times, using the last one" % MAX_ATTEMPTS)
	# Layout jitter, one roll pair per node in id order.
	for node in map.nodes:
		node.pos_jitter = Vector2(rng.randf_range(-JITTER, JITTER), rng.randf_range(-JITTER, JITTER))
	return map
static func _generate_once(rng: RandomNumberGenerator) -> RunMap:
	var last := RunTuning.LAYERS - 1
	# 1. Columns present in each layer.
	var layer_cols: Array = []
	for l in RunTuning.LAYERS:
		var cols: Array[int] = []
		for c in RunTuning.COLUMNS:
			cols.append(c)
		var forced_full := l == 0 or RunTuning.CAMPFIRE_LAYERS.has(l)
		if not forced_full and rng.randf() >= RunTuning.FULL_LAYER_CHANCE:
			cols.remove_at(rng.randi() % cols.size())
		layer_cols.append(cols)
	# 2. Edges, layer by layer. edges[l] = Array[Vector2i(from_col, to_col)] into layer l+1.
	var edges: Array = []
	for l in last:
		edges.append(_edges_between(layer_cols[l], layer_cols[l + 1], rng))
	# 3. Nodes and links.
	var map := RunMap.new()
	var id_at := {}  # Vector2i(layer, col) -> id
	for l in layer_cols.size():
		var ids: Array[int] = []
		for c in layer_cols[l]:
			var node := RunMap.MapNode.new()
			node.id = map.nodes.size()
			node.layer = l
			node.col = c
			id_at[Vector2i(l, c)] = node.id
			map.nodes.append(node)
			ids.append(node.id)
		map.layers.append(ids)
	var boss := RunMap.MapNode.new()
	boss.id = map.nodes.size()
	boss.layer = RunTuning.BOSS_LAYER
	boss.col = (RunTuning.COLUMNS - 1) >> 1
	boss.type = RunMap.NodeType.BOSS
	map.nodes.append(boss)
	map.layers.append([boss.id] as Array[int])
	map.boss_id = boss.id
	for l in last:
		for e: Vector2i in edges[l]:
			(map.nodes[id_at[Vector2i(l, e.x)]] as RunMap.MapNode).next_ids.append(id_at[Vector2i(l + 1, e.y)])
	for id in map.layers[last]:
		map.nodes[id].next_ids.append(boss.id)
	# 4. Types.
	for l in RunTuning.LAYERS:
		_assign_types(map, l, rng)
	return map
# --- edges -------------------------------------------------------------------------------
static func _nearest(cols: Array, c: int) -> int:
	var best: int = cols[0]
	for x: int in cols:
		if absi(x - c) < absi(best - c):
			best = x
	return best
## a->b and c->d cross when (a_col - c_col) * (b_col - d_col) < 0.
static func _crosses(edges: Array, a: int, b: int) -> bool:
	for e: Vector2i in edges:
		if (a - e.x) * (b - e.y) < 0:
			return true
	return false
static func _add_edge(edges: Array, a: int, b: int) -> bool:
	if edges.has(Vector2i(a, b)) or _crosses(edges, a, b):
		return false
	edges.append(Vector2i(a, b))
	return true
static func _out_count(edges: Array, a: int) -> int:
	var n := 0
	for e: Vector2i in edges:
		if e.x == a:
			n += 1
	return n
static func _edges_between(from_cols: Array, to_cols: Array, rng: RandomNumberGenerator) -> Array:
	var edges: Array = []
	# a. One forward edge per node: same column 50%, each neighbour 25%. Left to right, never below
	# the highest target so far, so nothing crosses.
	var floor_col := 0
	for c: int in from_cols:
		var r := rng.randf()
		var want := c if r < 0.5 else (c - 1 if r < 0.75 else c + 1)
		var allowed: Array[int] = []
		for x: int in to_cols:
			if x >= floor_col:
				allowed.append(x)
		var pick := _nearest(allowed, want)
		_add_edge(edges, c, pick)
		floor_col = pick
	# b. Every target with no incoming edge gets one from the nearest source that does not cross.
	for t: int in to_cols:
		var has_in := false
		for e: Vector2i in edges:
			if e.y == t:
				has_in = true
		if has_in:
			continue
		var order: Array[int] = []
		order.assign(from_cols)
		order.sort_custom(func(x: int, y: int) -> bool:
			return absi(x - t) < absi(y - t) or (absi(x - t) == absi(y - t) and x < y))
		for s in order:
			if _add_edge(edges, s, t):
				break
	# c. Second edge to a neighbouring column with EXTRA_EDGE_CHANCE.
	for c: int in from_cols:
		if _out_count(edges, c) == 1 and rng.randf() < RunTuning.EXTRA_EDGE_CHANCE:
			_try_second_edge(edges, c, to_cols, rng)
	# Guarantee MIN_BRANCHING nodes with two edges.
	var two := 0
	for c: int in from_cols:
		if _out_count(edges, c) >= 2:
			two += 1
	if two < MIN_BRANCHING:
		var singles: Array[int] = []
		for c: int in from_cols:
			if _out_count(edges, c) == 1:
				singles.append(c)
		_shuffle(singles, rng)
		for c in singles:
			if two >= MIN_BRANCHING:
				break
			if _try_second_edge(edges, c, to_cols, rng):
				two += 1
	return edges
static func _try_second_edge(edges: Array, c: int, to_cols: Array, rng: RandomNumberGenerator) -> bool:
	var opts: Array[int] = []
	for t in [c - 1, c, c + 1]:
		if to_cols.has(t):
			opts.append(t)
	_shuffle(opts, rng)
	for t in opts:
		if _add_edge(edges, c, t):
			return true
	return false
static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp
# --- types -------------------------------------------------------------------------------
static func _assign_types(map: RunMap, l: int, rng: RandomNumberGenerator) -> void:
	var ids: Array = map.layers[l]
	if l == 0:
		for id in ids:
			map.nodes[id].type = RunMap.NodeType.BATTLE
	elif l == RunTuning.LAYERS - 1:
		for id in ids:
			map.nodes[id].type = RunMap.NodeType.CAMPFIRE
	elif RunTuning.CAMPFIRE_LAYERS.has(l):
		var fires := 0
		for id in ids:
			var t: int = RunMap.NodeType.BATTLE
			if rng.randf() < RunTuning.CAMPFIRE_LAYER_CHANCE:
				t = RunMap.NodeType.CAMPFIRE
				fires += 1
			map.nodes[id].type = t
		if fires < 2:
			var spare: Array = []
			for id in ids:
				if map.nodes[id].type != RunMap.NodeType.CAMPFIRE:
					spare.append(id)
			_shuffle(spare, rng)
			for id in spare:
				if fires >= 2:
					break
				map.nodes[id].type = RunMap.NodeType.CAMPFIRE
				fires += 1
	else:
		var elites := 0
		var shops := 0
		for id in ids:
			var types: Array[int] = [RunMap.NodeType.BATTLE]
			var weights: Array[int] = [RunTuning.WEIGHT_BATTLE]
			if l >= RunTuning.ELITE_MIN_LAYER and elites < 1:
				types.append(RunMap.NodeType.ELITE)
				weights.append(RunTuning.WEIGHT_ELITE)
			if l >= RunTuning.SHOP_MIN_LAYER and shops < 1:
				types.append(RunMap.NodeType.SHOP)
				weights.append(RunTuning.WEIGHT_SHOP)
			var total := 0
			for w in weights:
				total += w
			var roll := int(rng.randi() % total)
			var pick: int = types[0]
			for i in types.size():
				roll -= weights[i]
				if roll < 0:
					pick = types[i]
					break
			if pick == RunMap.NodeType.ELITE:
				elites += 1
			elif pick == RunMap.NodeType.SHOP:
				shops += 1
			map.nodes[id].type = pick
# --- validation --------------------------------------------------------------------------
static func _validate(map: RunMap) -> bool:
	var last := RunTuning.LAYERS - 1
	var has_in := {}
	for l in RunTuning.LAYERS:
		var ids: Array = map.layers[l]
		if ids.size() < 3 or ids.size() > RunTuning.COLUMNS:
			return false
		if l == 0 and ids.size() != RunTuning.COLUMNS:
			return false
		var seen: Array[Vector2i] = []
		for id in ids:
			var n: RunMap.MapNode = map.nodes[id]
			if n.next_ids.is_empty():
				return false
			for nid in n.next_ids:
				has_in[nid] = true
				var m: RunMap.MapNode = map.nodes[nid]
				if l == last:
					if nid != map.boss_id:
						return false
					continue
				if m.layer != l + 1:
					return false
				for e in seen:
					if (n.col - e.x) * (m.col - e.y) < 0:
						return false
				seen.append(Vector2i(n.col, m.col))
	for l in range(1, RunTuning.LAYERS):
		for id in map.layers[l]:
			if not has_in.has(id):
				return false
	return has_in.has(map.boss_id)
```

=== scripts/run/map_layout.gd ===
```gdscript
extends RefCounted
## Spatial layout on top of a RunMap: rooms on a flat grid, 1-cell corridors. Pure logic, no
## randomness: the same RunMap always gives the same MapLayout. The RunMap is read-only here.
## Grid: x = layer axis, z = column axis. Cells are Vector2i(x, z).
const RunMap = preload("res://scripts/run/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
## Index = direction; d ^ 1 is the opposite.
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Room id of the starting platform. Not a RunMap node: it has no node, no edges, only corridors out.
const START_ID := -1
class Room extends RefCounted:
	var origin := Vector2i.ZERO
	var size := Vector2i.ZERO
	## "" = a RunMap node room, "start" = the starting platform.
	var kind := ""
	func rect() -> Rect2i:
		return Rect2i(origin, size)
	@warning_ignore("integer_division")
	func center_cell() -> Vector2i:
		return origin + size / 2
class MapLayout extends RefCounted:
	## node_id -> Room
	var rooms := {}
	## [{from_id, to_id, cells: Array[Vector2i]}]; cells run door to door, (x, z).
	var corridors: Array = []
	## [from_id, to_id] pairs no road was found for (a push_warning is raised, no road is drawn). Should stay empty.
	var failed: Array = []
	## Grid bounds (x, z) over rooms and corridors, end-exclusive.
	func bounds() -> Rect2i:
		var r := Rect2i()
		var first := true
		for id in rooms:
			var rr: Rect2i = (rooms[id] as Room).rect()
			r = rr if first else r.merge(rr)
			first = false
		for c in corridors:
			for cell in c["cells"]:
				var cr := Rect2i(cell.x, cell.y, 1, 1)
				r = cr if first else r.merge(cr)
				first = false
		return r
static func build(map: RunMap) -> MapLayout:
	var layout := _place(map)
	_add_start_room(layout, map)
	var occ := {}    # Vector2i(x, z) -> Array[Vector2i(from_id, to_id)], road cells of finished corridors (never doors)
	var doors := {}  # room id -> Array[Vector3i], door cells already taken
	# One list: every RunMap edge plus one road from the Start room to each layer-0 room.
	# Shortest Manhattan distance first; ties by (from_id, to_id), so one RunMap gives one layout.
	var edges: Array = []   # [from_id, to_id, distance]
	for node in map.nodes:
		for nid in node.next_ids:
			edges.append([node.id, nid, _edge_len(layout, node.id, nid)])
	for id in map.layers[0]:
		edges.append([START_ID, id, _edge_len(layout, START_ID, id)])
	edges.sort_custom(func(a: Array, b: Array) -> bool:
		if a[2] != b[2]:
			return a[2] < b[2]
		if a[0] != b[0]:
			return a[0] < b[0]
		return a[1] < b[1])
	for e in edges:
		_route_edge(layout, e[0], e[1], occ, doors)
	return layout
static func _edge_len(layout: MapLayout, from_id: int, to_id: int) -> int:
	var d := (layout.rooms[from_id] as Room).center_cell() - (layout.rooms[to_id] as Room).center_cell()
	return absi(d.x) + absi(d.y)
static func _route_edge(layout: MapLayout, from_id: int, to_id: int, occ: Dictionary, doors: Dictionary) -> void:
	var c := _corridor(layout, from_id, to_id, occ, doors)
	if c.is_empty():
		push_warning("MapLayout: no road for edge %d -> %d (not drawn)" % [from_id, to_id])
		layout.failed.append([from_id, to_id])
	else:
		layout.corridors.append(c)
# --- rooms -------------------------------------------------------------------------------
@warning_ignore("integer_division")
static func _place(map: RunMap) -> MapLayout:
	var out := MapLayout.new()
	var placed: Array[Rect2i] = []
	var jc := RunTuning.ROOM_JITTER_CELLS
	for n in map.nodes:
		var room := Room.new()
		room.size = RunTuning.ROOM_SIZES[n.type]
		# pos_jitter.x is the column axis, .y the layer axis (same as the old view).
		var off_x := clampi(roundi(n.pos_jitter.y * RunTuning.LAYER_STEP), -jc, jc)
		var off_z := clampi(roundi(n.pos_jitter.x * RunTuning.COL_STEP), -jc, jc)
		var cx: int = n.layer * RunTuning.LAYER_STEP + off_x
		var cz: int = n.col * RunTuning.COL_STEP + off_z
		room.origin = Vector2i(cx - room.size.x / 2, cz - room.size.y / 2)
		# Nudge +z, one cell at a time, until clear of every earlier room plus margin.
		var guard := 0
		while guard < 500 and _hits(Rect2i(room.origin, room.size), placed):
			room.origin.y += 1
			guard += 1
		placed.append(room.rect())
		out.rooms[n.id] = room
	return out
## The starting platform: START_GAP empty cells before the layer-0 rooms on X, centered on their
## average Z. Created before any road so every road keeps clear of it.
static func _add_start_room(layout: MapLayout, map: RunMap) -> void:
	var ids: Array[int] = map.layers[0]
	var min_x := 1 << 30
	var sum_cz := 0.0
	for id in ids:
		var r: Room = layout.rooms[id]
		min_x = mini(min_x, r.origin.x)
		sum_cz += r.origin.y + r.size.y * 0.5
	var room := Room.new()
	room.kind = "start"
	room.size = RunTuning.START_SIZE
	room.origin = Vector2i(min_x - RunTuning.START_GAP - room.size.x,
			roundi(sum_cz / ids.size() - room.size.y * 0.5))
	layout.rooms[START_ID] = room
static func _hits(r: Rect2i, placed: Array[Rect2i]) -> bool:
	var grown := r.grow(RunTuning.ROOM_MARGIN)
	for p in placed:
		if grown.intersects(p):
			return true
	return false
# --- corridors ---------------------------------------------------------------------------
## Side indices (DIRS) of `room` to try, nearest-facing first.
static func _side_order(room: Room, other: Room) -> Array[int]:
	var d := other.center_cell() - room.center_cell()
	var order: Array[int] = []
	var xs := 0 if d.x > 0 else 1
	var zs := 2 if d.y > 0 else 3
	if absi(d.x) >= absi(d.y):
		order = [xs, zs, zs ^ 1, xs ^ 1]
	else:
		order = [zs, xs, xs ^ 1, zs ^ 1]
	return order
const NO_DOOR := Vector2i(-99999, -99999)
## Door on `side` of `room`: the free footprint-edge cell nearest the other room's centre. `taken` holds
## Vector3i(x, z, side) of doors already used. Strict mode: never a cell used as a door on any side and never
## 4-adjacent to one (roads keep a gap). Relaxed mode: only the same cell on the same side is refused, so a
## corner cell of a small room can serve two sides. NO_DOOR when the side has none.
static func _pick_door(room: Room, other: Room, side: int, taken: Array, strict: bool) -> Vector2i:
	var o := room.origin
	var e := room.origin + room.size - Vector2i.ONE
	var cand: Array[Vector2i] = []
	match side:
		0:
			for z in range(o.y, e.y + 1):
				cand.append(Vector2i(e.x, z))
		1:
			for z in range(o.y, e.y + 1):
				cand.append(Vector2i(o.x, z))
		2:
			for x in range(o.x, e.x + 1):
				cand.append(Vector2i(x, e.y))
		_:
			for x in range(o.x, e.x + 1):
				cand.append(Vector2i(x, o.y))
	var t := other.center_cell()
	var best := NO_DOOR
	var best_d := 1 << 30
	for c in cand:
		if taken.has(Vector3i(c.x, c.y, side)):
			continue
		if strict:
			var close := false
			for k: Vector3i in taken:
				if absi(k.x - c.x) + absi(k.y - c.y) <= 1:
					close = true
			if close:
				continue
		var d := absi(c.x - t.x) + absi(c.y - t.y)
		if d < best_d:
			best_d = d
			best = c
	return best
## Routes one edge. Order: (1) corridor clearance 1, gapped doors then plain doors; fallback a: clearance 0
## (roads may touch, never share a cell); fallback b: a cell of another road may be crossed at
## +ROAD_CROSS_COST. Room clearance never relaxes. Fallbacks a and b push_warning. {} = no road.
static func _corridor(layout: MapLayout, from_id: int, to_id: int, occ: Dictionary, doors: Dictionary) -> Dictionary:
	var gap := RunTuning.ROAD_CORRIDOR_CLEARANCE
	for strict in [true, false]:
		var c := _corridor_try(layout, from_id, to_id, occ, doors, gap, false, strict)
		if not c.is_empty():
			return c
	if gap > 0:
		var ca := _corridor_try(layout, from_id, to_id, occ, doors, 0, false, false)
		if not ca.is_empty():
			push_warning("MapLayout: edge %d -> %d routed with fallback a (roads touch, corridor clearance 0)" % [from_id, to_id])
			return ca
	var cb := _corridor_try(layout, from_id, to_id, occ, doors, 0, true, false)
	if not cb.is_empty():
		push_warning("MapLayout: edge %d -> %d routed with fallback b (crosses another road, +%s)" % [from_id, to_id, str(RunTuning.ROAD_CROSS_COST)])
		return cb
	return {}
static func _corridor_try(layout: MapLayout, from_id: int, to_id: int, occ: Dictionary, doors: Dictionary,
		corr_clear: int, allow_cross: bool, strict: bool) -> Dictionary:
	var a: Room = layout.rooms[from_id]
	var b: Room = layout.rooms[to_id]
	var sa := _side_order(a, b)
	var sb := _side_order(b, a)
	# Side pairs, best first: (0,0), (0,1), (1,0), ... by combined preference rank.
	var pairs: Array[Vector2i] = []
	for s in 7:
		for i in 4:
			var j := s - i
			if j >= 0 and j < 4:
				pairs.append(Vector2i(i, j))
	var others: Array[Rect2i] = []
	for id in layout.rooms:
		if id != from_id and id != to_id:
			others.append((layout.rooms[id] as Room).rect())
	var taken_a: Array = doors.get(from_id, [])
	var taken_b: Array = doors.get(to_id, [])
	# One grid (blocked cells + connected components) per try, shared by all door pairs.
	var grid := _build_grid(a, b, Vector2i(from_id, to_id), others, occ, corr_clear, allow_cross, strict)
	for p in pairs:
		var da := sa[p.x]
		var db := sb[p.y]
		var door_a := _pick_door(a, b, da, taken_a, strict)
		var door_b := _pick_door(b, a, db, taken_b, strict)
		if door_a == NO_DOOR or door_b == NO_DOOR:
			continue
		var path := _route(grid, door_a + DIRS[da], da, door_b + DIRS[db])
		if path.is_empty():
			continue
		var cells: Array[Vector2i] = [door_a]
		for cell in path:
			var owners: Array = occ.get(cell, [])
			owners.append(Vector2i(from_id, to_id))
			occ[cell] = owners
			cells.append(cell)
		cells.append(door_b)
		taken_a.append(Vector3i(door_a.x, door_a.y, da))
		taken_b.append(Vector3i(door_b.x, door_b.y, db))
		doors[from_id] = taken_a
		doors[to_id] = taken_b
		return {"from_id": from_id, "to_id": to_id, "cells": cells}
	return {}
const F_ROOM := 1   # inside an endpoint footprint, or within ROAD_ROOM_CLEARANCE of another room
const F_USED := 2   # a cell of an earlier road
const F_NEAR := 4   # 4-adjacent to a cell of an earlier road that shares no endpoint room with this edge
static func _passable(f: int, corr_clear: int, allow_cross: bool) -> bool:
	if f & F_ROOM:
		return false
	if f & F_USED:
		return allow_cross
	if corr_clear > 0 and (f & F_NEAR):
		return false
	return true
## Search grid for one edge: {box, w, flags, comp}. Hard-blocked: both endpoint footprints (entered only
## through the door), every other room grown by ROAD_ROOM_CLEARANCE, every cell of an earlier road (unless
## `allow_cross`), and with `corr_clear` > 0 every cell next to an earlier road that shares no endpoint room
## with this edge (`ids` = from_id, to_id). `comp` labels 4-connected passable regions (0 = impassable), so a
## door pair with no route is rejected without running A*. `strict` = false widens the search box.
@warning_ignore("integer_division")
static func _build_grid(a: Room, b: Room, ids: Vector2i, others: Array[Rect2i], occ: Dictionary,
		corr_clear: int, allow_cross: bool, strict: bool) -> Dictionary:
	var pad := RunTuning.CORRIDOR_SEARCH_PAD + (0 if strict else 8)
	var box := a.rect().merge(b.rect()).grow(pad)
	var w := box.size.x
	var h := box.size.y
	var flags := PackedByteArray()
	flags.resize(w * h)
	var rects: Array[Rect2i] = [a.rect(), b.rect()]
	for r in others:
		rects.append(r.grow(RunTuning.ROAD_ROOM_CLEARANCE))
	for r in rects:
		var ov := r.intersection(box)
		for x in range(ov.position.x, ov.end.x):
			for z in range(ov.position.y, ov.end.y):
				flags[(z - box.position.y) * w + (x - box.position.x)] |= F_ROOM
	# Cells one step outside the box can still make a cell inside it "near".
	var wide := box.grow(1)
	for cell: Vector2i in occ:
		if not wide.has_point(cell):
			continue
		var foreign := false
		for o: Vector2i in occ[cell]:
			if o.x != ids.x and o.x != ids.y and o.y != ids.x and o.y != ids.y:
				foreign = true
				break
		if box.has_point(cell):
			flags[(cell.y - box.position.y) * w + (cell.x - box.position.x)] |= F_USED
		if foreign:
			for d in 4:
				var nc: Vector2i = cell + DIRS[d]
				if box.has_point(nc):
					flags[(nc.y - box.position.y) * w + (nc.x - box.position.x)] |= F_NEAR
	# Connected components of passable cells (iterative flood fill).
	var comp := PackedInt32Array()
	comp.resize(w * h)
	var label := 0
	for i in w * h:
		if comp[i] != 0 or not _passable(flags[i], corr_clear, allow_cross):
			continue
		label += 1
		comp[i] = label
		var stack: Array[int] = [i]
		while not stack.is_empty():
			var cur: int = stack.pop_back()
			var cx := cur % w
			var cz := cur / w
			if cx > 0 and comp[cur - 1] == 0 and _passable(flags[cur - 1], corr_clear, allow_cross):
				comp[cur - 1] = label
				stack.append(cur - 1)
			if cx < w - 1 and comp[cur + 1] == 0 and _passable(flags[cur + 1], corr_clear, allow_cross):
				comp[cur + 1] = label
				stack.append(cur + 1)
			if cz > 0 and comp[cur - w] == 0 and _passable(flags[cur - w], corr_clear, allow_cross):
				comp[cur - w] = label
				stack.append(cur - w)
			if cz < h - 1 and comp[cur + w] == 0 and _passable(flags[cur + w], corr_clear, allow_cross):
				comp[cur + w] = label
				stack.append(cur + w)
	return {"box": box, "w": w, "flags": flags, "comp": comp}
## A* over (cell, heading) on a grid from _build_grid. 4-connected, no reversing. Step 1, turn
## +CORRIDOR_TURN_COST, a cell of another road (allow_cross only) +ROAD_CROSS_COST. Returns the cells from
## `start` to `goal`, or [] when there is no route.
@warning_ignore("integer_division")
static func _route(grid: Dictionary, start: Vector2i, start_dir: int, goal: Vector2i) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	var box: Rect2i = grid["box"]
	var w: int = grid["w"]
	var flags: PackedByteArray = grid["flags"]
	var comp: PackedInt32Array = grid["comp"]
	if not box.has_point(start) or not box.has_point(goal):
		return none
	var start_idx := (start.y - box.position.y) * w + (start.x - box.position.x)
	var goal_idx := (goal.y - box.position.y) * w + (goal.x - box.position.x)
	if comp[start_idx] == 0 or comp[start_idx] != comp[goal_idx]:
		return none
	var turn := RunTuning.CORRIDOR_TURN_COST
	var cross := RunTuning.ROAD_CROSS_COST
	var states := box.size.x * box.size.y * 4
	var g := PackedFloat32Array()
	g.resize(states)
	g.fill(INF)
	var parent := PackedInt32Array()
	parent.resize(states)
	var closed := PackedByteArray()
	closed.resize(states)
	var start_key := (start_idx << 2) | start_dir
	g[start_key] = 0.0
	parent[start_key] = -1
	var heap := _Heap.new()
	heap.push(float(absi(start.x - goal.x) + absi(start.y - goal.y)), start_key)
	var goal_key := -1
	while not heap.is_empty():
		var key := heap.pop()
		if closed[key] == 1:
			continue
		closed[key] = 1
		var pd := key & 3
		var idx := key >> 2
		var cx := idx % w + box.position.x
		var cz := idx / w + box.position.y
		if cx == goal.x and cz == goal.y:
			goal_key = key
			break
		var cur_g: float = g[key]
		for d in 4:
			if d == (pd ^ 1):
				continue
			var nx := cx + DIRS[d].x
			var nz := cz + DIRS[d].y
			if nx < box.position.x or nz < box.position.y or nx >= box.end.x or nz >= box.end.y:
				continue
			var nidx := (nz - box.position.y) * w + (nx - box.position.x)
			if comp[nidx] == 0:
				continue
			var nf: int = flags[nidx]
			var cost := 1.0
			if d != pd:
				cost += turn
			if nf & F_USED:
				cost += cross
			var nkey := (nidx << 2) | d
			var ng := cur_g + cost
			if closed[nkey] == 1 or g[nkey] <= ng:
				continue
			g[nkey] = ng
			parent[nkey] = key
			heap.push(ng + float(absi(nx - goal.x) + absi(nz - goal.y)), nkey)
	if goal_key < 0:
		return none
	var cells: Array[Vector2i] = []
	var k: int = goal_key
	while k != -1:
		var idx := k >> 2
		cells.append(Vector2i(idx % w + box.position.x, idx / w + box.position.y))
		k = parent[k]
	cells.reverse()
	return cells
## Min-heap of int keys by (priority, insertion order): equal priorities pop in push order.
class _Heap extends RefCounted:
	var _f: Array[float] = []
	var _s: Array[int] = []
	var _k: Array[int] = []
	var _seq := 0
	func is_empty() -> bool:
		return _k.is_empty()
	func _less(i: int, j: int) -> bool:
		return _f[i] < _f[j] or (_f[i] == _f[j] and _s[i] < _s[j])
	func _swap(i: int, j: int) -> void:
		var f := _f[i]
		_f[i] = _f[j]
		_f[j] = f
		var s := _s[i]
		_s[i] = _s[j]
		_s[j] = s
		var k := _k[i]
		_k[i] = _k[j]
		_k[j] = k
	func push(f: float, key: int) -> void:
		_f.append(f)
		_s.append(_seq)
		_k.append(key)
		_seq += 1
		var i := _k.size() - 1
		while i > 0:
			var p := (i - 1) >> 1
			if not _less(i, p):
				break
			_swap(i, p)
			i = p
	func pop() -> int:
		var top := _k[0]
		var n := _k.size() - 1
		_swap(0, n)
		_f.pop_back()
		_s.pop_back()
		_k.pop_back()
		var i := 0
		while true:
			var l := 2 * i + 1
			var r := l + 1
			var m := i
			if l < n and _less(l, m):
				m = l
			if r < n and _less(r, m):
				m = r
			if m == i:
				break
			_swap(i, m)
			i = m
		return top
```

=== scripts/run/map_plate.gd ===
```gdscript
extends PanelContainer
## The map's name plate: a framed label at the top centre, like the battle's "BIOME: PLAINS" plate.
## frame_box.gd is a StyleBox (it cannot sit in the scene tree), so this small PanelContainer wraps it:
## the flat 1-bit ink border with its inner ring, the HUD theme's font, no shadow. Display only.
##
## run_map_view.gd adds it to its UI layer, calls place(y) under the top bar and set_text() whenever the
## hovered / reachable room changes. An empty text hides it.
## A second instance is the region plate: pin_left() puts it in the top left corner and show_timed() shows a name
## for a few seconds, then fades it out. pin_corner() pins a plate to any screen corner (the seed plate, the compass),
## make_dial() turns a plate into a framed picture that set_dial_angle() rotates (the compass).
const FrameBox = preload("res://ui/hud/frame_box.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudTheme: Theme = preload("res://ui/theme/tactics_theme.tres")
const MARGIN_X := 16.0
const MARGIN_Y := 8.0
var _label: Label
var _fade: Tween
var _dial: TextureRect
func _init() -> void:
	theme = HudTheme
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	var box := FrameBox.new()
	box.face = Palette.PANEL
	box.edge = Palette.INK
	box.edge_w = 2
	box.ring = true
	box.ring_color = Palette.INK
	box.set_content_margin(SIDE_LEFT, MARGIN_X)
	box.set_content_margin(SIDE_RIGHT, MARGIN_X)
	box.set_content_margin(SIDE_TOP, MARGIN_Y)
	box.set_content_margin(SIDE_BOTTOM, MARGIN_Y)
	add_theme_stylebox_override("panel", box)
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
## Shows `text` (already upper case); "" hides the plate.
func set_text(text: String) -> void:
	_stop_fade()
	_label.text = text
	visible = text != ""
	reset_size()
## Pins the plate to the top left corner, `x` pixels from the left edge (instead of the top centre). Call once,
## before place().
func pin_left(x: float) -> void:
	pin_corner(Control.PRESET_TOP_LEFT, Vector2(x, 0.0))
## Pins the plate to a screen corner: `preset` is PRESET_TOP_LEFT, PRESET_TOP_RIGHT, PRESET_BOTTOM_LEFT or
## PRESET_BOTTOM_RIGHT, `margin` the pixels to keep from both edges. The plate grows away from that corner.
## place(y) afterwards moves a top plate down to y.
func pin_corner(preset: Control.LayoutPreset, margin: Vector2) -> void:
	var at_right := preset == Control.PRESET_TOP_RIGHT or preset == Control.PRESET_BOTTOM_RIGHT
	var at_bottom := preset == Control.PRESET_BOTTOM_LEFT or preset == Control.PRESET_BOTTOM_RIGHT
	set_anchors_preset(preset)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN if at_right else Control.GROW_DIRECTION_END
	grow_vertical = Control.GROW_DIRECTION_BEGIN if at_bottom else Control.GROW_DIRECTION_END
	offset_left = -margin.x if at_right else margin.x
	offset_right = offset_left
	offset_top = -margin.y if at_bottom else margin.y
	offset_bottom = offset_top
	reset_size()
## Turns the plate into a dial: `tex` (nearest filtered, `px` x `px` pixels) replaces the label inside the same frame.
func make_dial(tex: Texture2D, px: float) -> void:
	_label.visible = false
	_dial = TextureRect.new()
	_dial.texture = tex
	_dial.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dial.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dial.stretch_mode = TextureRect.STRETCH_SCALE
	_dial.custom_minimum_size = Vector2(px, px)
	_dial.pivot_offset = Vector2(px, px) * 0.5
	_dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dial)
	visible = true
	reset_size()
## Turns the dial picture clockwise by `degrees` around its centre.
func set_dial_angle(degrees: float) -> void:
	if _dial != null:
		_dial.rotation_degrees = degrees
## Shows `text` at full strength for `hold` seconds, then fades it out over `fade` seconds and hides it.
## A new call restarts the timer; "" hides the plate at once.
func show_timed(text: String, hold: float = 2.0, fade: float = 0.6) -> void:
	set_text(text)
	if text == "":
		return
	_fade = create_tween()
	_fade.tween_interval(hold)
	_fade.tween_property(self, "modulate:a", 0.0, fade)
	_fade.tween_callback(hide)
func _stop_fade() -> void:
	if _fade != null:
		_fade.kill()
		_fade = null
	modulate.a = 1.0
## Top edge of the plate, in UI pixels.
func place(y: float) -> void:
	offset_top = y
	offset_bottom = y
	reset_size()
```

=== scripts/run/map_top_bar.gd ===
```gdscript
extends PanelContainer
## Top bar of the run map: one battle unit panel (ui/hud/unit_panel_3d.tscn, docked) per party member,
## a separator, then the gold. Clicking a panel opens the battle's equipment window (ui/equipment_window.tscn,
## Stats / Skills, paper doll and bag; without its unit tabs or grey overlay here) on that member.
## No run rules here: data comes from RunState and gear edits are written back to RunState.party.
## The window edits RunState.bag in place. RunState has no signals, so the bar compares a small signature
## every frame (while the window is closed) and refreshes itself after a fight, a campfire or a shop.
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const PanelScript = preload("res://ui/hud/unit_panel_3d.gd")
const PanelScene = preload("res://ui/hud/unit_panel_3d.tscn")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const WindowScript = preload("res://ui/equipment_window.gd")
## Click target around one docked panel; draws the highlight border while selected.
class PartySlot extends Control:
	const Pal = preload("res://ui/theme/gbc_palette.gd")
	const BORDER := 3.0
	signal clicked
	var selected := false:
		set(value):
			selected = value
			queue_redraw()
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			clicked.emit()
	func _draw() -> void:
		if selected:
			draw_rect(Rect2(Vector2.ONE, size - Vector2(2.0, 2.0)), Pal.ACCENT, false, BORDER)
@onready var _party: HBoxContainer = $Row/Party
@onready var _gold: Label = $Row/GoldLabel
@onready var _window: WindowScript = $"../EquipmentWindow"
var _members: Array = []          # the PartyMember each slot was built for
var _units: Array[Unit] = []      # one lightweight Unit per member (the window edits these)
var _slots: Array[PartySlot] = []
var _panels: Array[PanelScript] = []
var _selected := -1               # index of the member the window shows, -1 = window closed
var _sig: Array = []
func _ready() -> void:
	# Map look: no grey overlay, no unit tabs (set_party() is never called, so the strip stays hidden),
	# and the window ignores the mouse outside its panel so the party panels stay clickable.
	(_window.get_node("Dim") as CanvasItem).visible = false
	_window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.equipment_changed.connect(_on_equipment_changed)
	_window.closed.connect(_on_window_closed)
func is_window_open() -> bool:
	return _selected >= 0
func _process(_delta: float) -> void:
	if not RunState.active or _selected >= 0:
		return
	var sig := _signature()
	if sig != _sig:
		_sig = sig
		refresh(true)
func _unhandled_input(event: InputEvent) -> void:
	if _selected < 0:
		return
	var key := event as InputEventKey
	var close: bool = event.is_action_pressed("ui_cancel") \
			or (key != null and key.pressed and not key.echo and key.keycode in [KEY_ESCAPE, KEY_I])
	if close:
		_window.close()
		get_viewport().set_input_as_handled()
## Redraws gold and every panel from RunState. `reload_gear` re-reads worn gear into the Units
## (pass false when the Units already hold it, as after a window edit).
func refresh(reload_gear := true) -> void:
	_gold.text = "Gold %d" % RunState.gold
	var party := RunState.party
	var same := party.size() == _members.size()
	if same:
		for i in party.size():
			if party[i] != _members[i]:
				same = false
				break
	if not same:
		_rebuild_slots()
	else:
		for i in party.size():
			if reload_gear:
				_load_gear(_units[i], party[i])
			_units[i].hp = clampi(party[i].current_hp, 0, _units[i].max_hp)
	for i in _panels.size():
		_panels[i].set_view(_view_for(_units[i]), same)
	_sig = _signature()
# --- panels --------------------------------------------------------------------------------
func _rebuild_slots() -> void:
	if _window.visible:
		_window.close()
	for slot in _slots:
		_party.remove_child(slot)
		slot.queue_free()
	_members.clear()
	_units.clear()
	_slots.clear()
	_panels.clear()
	for i in RunState.party.size():
		var member = RunState.party[i]
		var slot := PartySlot.new()
		slot.custom_minimum_size = Vector2(PanelScript.FLAT_W, PanelScript.H_BASE)
		var panel: PanelScript = PanelScene.instantiate()
		panel.docked = true
		slot.add_child(panel)
		_party.add_child(slot)
		panel.show_panel()
		slot.clicked.connect(_on_slot_clicked.bind(i))
		_members.append(member)
		_units.append(_make_unit(member))
		_slots.append(slot)
		_panels.append(panel)
## Same keys as UnitView.build(). The AP / MV line means nothing on the map, so it is switched off.
func _view_for(unit: Unit) -> Dictionary:
	var view := UnitView.build(unit)
	view["max_ap"] = 0.0
	return view
func _make_unit(member) -> Unit:
	var u := Unit.new(member.unit_data, Unit.Side.PLAYER, Vector2i.ZERO)
	_load_gear(u, member)
	u.hp = clampi(member.current_hp, 0, u.max_hp)
	return u
## Unit wears exactly what the party member wears.
func _load_gear(u: Unit, member) -> void:
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	for slot in Equipment.ALL_SLOTS:
		var worn: Item = member.equipment.get_item(slot)
		if worn != null:
			u.equipment.try_equip(worn, slot)
func _signature() -> Array:
	var s: Array = [RunState.gold, RunState.party.size(), RunState.bag.placements().size()]
	for m in RunState.party:
		s.append(m.get_instance_id())
		s.append(m.current_hp)
		for slot in Equipment.ALL_SLOTS:
			var item: Item = m.equipment.get_item(slot)
			s.append(item.get_instance_id() if item != null else 0)
	return s
# --- equipment window ----------------------------------------------------------------------
func _on_slot_clicked(i: int) -> void:
	if _selected == i:
		_window.close()
		return
	_open(i)
func _open(i: int) -> void:
	_selected = i
	_update_highlight()
	_window.open(_units[i], RunState.bag, true)
func _on_window_closed() -> void:
	_selected = -1
	_update_highlight()
	_sig = _signature()
func _update_highlight() -> void:
	for i in _slots.size():
		_slots[i].selected = i == _selected
## The window already edited the Unit's gear and RunState.bag; copy the gear back into the party member.
func _on_equipment_changed(unit: Unit) -> void:
	var i := _units.find(unit)
	if i < 0:
		return
	var worn := Equipment.new()
	for slot in Equipment.ALL_SLOTS:
		var item: Item = unit.equipment.get_item(slot)
		if item != null:
			worn.try_equip(item, slot)
	RunState.party[i].equipment = worn
	_refresh_later.call_deferred()
func _refresh_later() -> void:
	refresh(false)
```

=== scripts/run/overworld/island_height.gd ===
```gdscript
## Stale stub. Superseded by scripts/run/overworld_island.gd (constants in overworld_style.gd, ISLAND_* second block).
## Old version used removed ISLAND_NX / ISLAND_H_* constants and broke parsing. Safe to delete this file.
extends RefCounted
```

=== scripts/run/overworld/island_mask.gd ===
```gdscript
## Stale stub. Superseded by scripts/run/overworld_island.gd (constants in overworld_style.gd, ISLAND_* second block).
## Old version used removed ISLAND_NX / ISLAND_H_* constants and broke parsing. Safe to delete this file.
extends RefCounted
```

=== scripts/run/overworld/overworld_anim_debug.gd ===
```gdscript
extends Node
## Step 7c debug: AnimDebug under the map view. No class_name (use preload). Read-only except the animation switch.
## Key (data/run/overworld_anim.gd KEY, F1): animation on / off (water, waterfalls, foam, smoke; the mist keeps drifting) and a draw-call line.
## When the map opens (Cfg.REPORT_ON_START) it waits Cfg.REPORT_FRAMES frames, reads the draw calls of the last frame with animation on, turns it
## off, waits again, reads them, turns it on again and prints both. The difference is the cost of the animation: the smoke multimesh.
const Cfg = preload("res://data/run/overworld_anim.gd")
const Anim = preload("res://scripts/run/overworld_anim.gd")
var view: Object          # VoxelChunkView or null
var smoke: Node3D         # node of OverworldAnim.build_smoke or null
var on := true
var _stage := 0           # 1 = measuring with animation on, 2 = measuring with it off, 3 = one reading after the key
var _wait := 0
var _calls_on := 0
func setup(p_view: Object, p_smoke: Node3D) -> void:
	view = p_view
	smoke = p_smoke
	on = Cfg.ENABLED
	for line in Anim.report_lines(view, smoke):
		print("[anim] ", line)
	set_process(false)
	if Cfg.REPORT_ON_START and Cfg.ENABLED:
		_start(1)
func set_on(v: bool) -> void:
	on = v
	if view != null and view.has_method("set_animated"):
		view.set_animated(v)
	if smoke != null:
		smoke.visible = v
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == Cfg.KEY:
		set_on(not on)
		print("[anim] animation %s" % ("on" if on else "off"))
		_start(3)
func _start(stage: int) -> void:
	_stage = stage
	_wait = Cfg.REPORT_FRAMES
	set_process(true)
func _process(_delta: float) -> void:
	_wait -= 1
	if _wait > 0:
		return
	var calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	match _stage:
		1:
			_calls_on = calls
			set_on(false)
			_start(2)
		2:
			set_on(true)
			print("[anim] draw calls per frame: %d with animation, %d without (animation adds %d: the smoke multimesh; water and waterfalls reuse the chunk draw calls)" % [_calls_on, calls, _calls_on - calls])
			set_process(false)
		3:
			print("[anim] draw calls in the last frame: %d" % calls)
			set_process(false)
```

=== scripts/run/overworld/overworld_cache.gd ===
```gdscript
extends RefCounted
## Static cache of built overworld results keyed by seed. The map scene reloads after every arrival, so a
## slow build must not rerun per node. Values are opaque to the cache (a built bundle). Not a node.
const Config = preload("res://data/run/overworld_debug_config.gd")
static var _items := {}          # seed -> value
static var _order: Array[int] = []   # insertion order, oldest first
static func has_seed(seed: int) -> bool:
	return _items.has(seed)
static func get_seed(seed: int) -> Variant:
	return _items.get(seed)
static func put(seed: int, value: Variant) -> void:
	if not _items.has(seed):
		_order.append(seed)
	_items[seed] = value
	while _order.size() > Config.CACHE_MAX:
		_items.erase(_order.pop_front())
static func clear() -> void:
	_items.clear()
	_order.clear()
```

=== scripts/run/overworld/overworld_debug.gd ===
```gdscript
extends RefCounted
## Phase harness: per-stage timing, content hash, double-build determinism check, debug layer enum.
## Pure logic, no nodes. Every later phase calls stage_begin / stage_end around its stages and
## determinism_check at the end of its build.
const Config = preload("res://data/run/overworld_debug_config.gd")
## One debug layer per phase. View code reads this and shows only that layer (ALL = normal view).
enum Layer { ALL, TERRAIN, SITES, PATHS, MESH, PROPS, LOOK }
var layer: int = Layer.ALL
var timings: Array[Dictionary] = []   # [{name, ms}] in call order
var _open := {}                       # name -> start usec
func stage_begin(stage_name: String) -> void:
	_open[stage_name] = Time.get_ticks_usec()
func stage_end(stage_name: String) -> float:
	var t0: int = _open.get(stage_name, Time.get_ticks_usec())
	_open.erase(stage_name)
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	timings.append({"name": stage_name, "ms": ms})
	if Config.PRINT_TIMING:
		print("[overworld] %-24s %8.1f ms" % [stage_name, ms])
	return ms
func total_ms() -> float:
	var s := 0.0
	for t in timings:
		s += float(t["ms"])
	return s
func print_summary(label: String) -> void:
	var over := total_ms() > Config.BUDGET_MS
	print("[overworld] %s total %.1f ms (budget %.0f ms)%s" % [label, total_ms(), Config.BUDGET_MS, "  OVER BUDGET" if over else ""])
## SHA-256 hex of any Variant. Arrays keep order; Dictionaries keep insertion order, so the caller
## must insert in sorted-key order (or use hash_dict_sorted).
static func hash_variant(v: Variant) -> String:
	return hash_bytes(var_to_bytes(v))
static func hash_bytes(b: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(b)
	return ctx.finish().hex_encode()
## Hash of a Dictionary independent of insertion order: keys sorted first.
static func hash_dict_sorted(d: Dictionary) -> String:
	var keys := d.keys()
	keys.sort()
	var flat: Array = []
	for k in keys:
		flat.append(k)
		flat.append(d[k])
	return hash_variant(flat)
## Build twice with the same seed and compare hashes. `builder` is Callable(seed:int) -> String (hash of
## its outputs). Returns {ok, hash_a, hash_b}. Prints a one-line verdict.
static func determinism_check(label: String, builder: Callable, seed: int) -> Dictionary:
	var a: String = builder.call(seed)
	var b: String = builder.call(seed)
	var ok := a == b
	if ok:
		print("[overworld] determinism %s OK %s" % [label, a.substr(0, 12)])
	else:
		push_error("[overworld] determinism %s FAILED %s != %s" % [label, a.substr(0, 12), b.substr(0, 12)])
	return {"ok": ok, "hash_a": a, "hash_b": b}
## Hash of the OverworldLayout contract fields (rooms, node_pos, roads, failed, bounds), keys sorted.
static func hash_layout(layout: RefCounted) -> String:
	var rooms_ids: Array = layout.rooms.keys()
	rooms_ids.sort()
	var rooms_flat: Array = []
	for id in rooms_ids:
		rooms_flat.append([id, layout.rooms[id], layout.node_pos.get(id)])
	var roads_flat: Array = []
	for r in layout.roads:
		roads_flat.append([r["from_id"], r["to_id"], r["cells"]])
	return hash_variant([rooms_flat, roads_flat, layout.failed, layout.bounds])
## Hash of the OverworldTerrain.Terrain data arrays.
static func hash_terrain(t: Node) -> String:
	return hash_variant([t.x0, t.z0, t.nx, t.nz, t.land, t.levels, t.biomes, t.water, t.ridge, t.region_ids, t.region_names])
```

=== scripts/run/overworld/overworld_dressing_debug.gd ===
```gdscript
extends Node3D
## Step 7b debug: DressingDebug under the decor node (terrain-space coordinates, identity transform). No class_name (use preload). Read-only.
## Key (data/run/overworld_dressing.gd DEBUG_KEY) cycles: 0 props shown, 1 props hidden, 2 props + exclusion map. The map colours every cell that
## keeps props away by reason (water blue, path orange, bridge white, footprint magenta, stamp yellow, steep red, grid edge grey), clearings
## and camps green, lips cyan. Turning the map on prints the legend and the plan report (instance counts, draw calls, tree cover per group).
const Cfg = preload("res://data/run/overworld_dressing.gd")
const Dressing = preload("res://scripts/run/overworld_dressing.gd")
var mode := 0
var _decor: Node3D
var _dressing: Node3D
var _plan = null
var _overlay: MeshInstance3D
func setup(decor: Node3D) -> void:
	_decor = decor
	_dressing = decor.get_node_or_null("Dressing")
	if _dressing == null or not _dressing.has_meta("dressing_plan"):
		return
	_plan = _dressing.get_meta("dressing_plan")
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_overlay = MeshInstance3D.new()
	_overlay.name = "ExclusionMap"
	_overlay.material_override = mat
	_overlay.visible = false
	add_child(_overlay)
func set_mode(m: int) -> void:
	if _plan == null:
		return
	mode = posmod(m, 3)
	_dressing.visible = mode != 1
	_overlay.visible = mode == 2
	if mode == 2:
		_overlay.mesh = _build_mesh()
		print("dressing legend: water blue, path orange, bridge white, footprint magenta, stamp yellow, steep red, grid edge grey, clearing green, lip cyan")
		for line in _plan.explain():
			print("[dressing] ", line)
	print("dressing debug: ", ["props", "props hidden", "props + exclusion map"][mode])
func _build_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var p = _plan
	for iz in p.nz:
		for ix in p.nx:
			var i: int = iz * p.nx + ix
			if p.group[i] == 255:
				continue
			var col := Color(0, 0, 0, 0)
			var reason: int = p.block[i]
			if reason != 0:
				col = Cfg.REASON_COLORS.get(reason, Color(1, 0, 1, 0.5))
			elif p.clear[i] == 1:
				col = Cfg.CLEAR_COLOR
			elif p.lip[i] == 1:
				col = Cfg.LIP_COLOR
			if col.a == 0.0:
				continue
			var top: float = float(p.heights[i]) * OverworldVoxel.VOXEL_SIZE + Cfg.DEBUG_LIFT
			_quad(verts, norms, cols, idx, float(p.x0 + ix), float(p.z0 + iz), top, col)
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
## One flat quad covering the cell (cx, cz), 0.45 cells to each side, at height y.
func _quad(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array, cx: float, cz: float,
		y: float, col: Color) -> void:
	var k := verts.size()
	var h := 0.45
	verts.append(Vector3(cx - h, y, cz - h))
	verts.append(Vector3(cx + h, y, cz - h))
	verts.append(Vector3(cx + h, y, cz + h))
	verts.append(Vector3(cx - h, y, cz + h))
	for q in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array(PackedInt32Array([k, k + 1, k + 2, k, k + 2, k + 3]))
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Cfg.DEBUG_KEY:
		set_mode(mode + 1)
```

=== scripts/run/overworld/overworld_path_dots.gd ===
```gdscript
extends RefCounted
## Path preview: a dotted line of small blue cubes along a route between rooms, evenly spaced. No class_name (use preload). One
## MultiMeshInstance3D per preview, flat unshaded colour, no collision. Shown by run_map_view only while the cursor is over a room or a road.
## Input is the walk polyline (run_map_view._route_points, token height included), the lift to take off it, and the footprints in cells of
## the rooms on the route: dots inside a footprint are left out, the preview only covers the way between the rooms.
const DOT_COLOR := Color("#3d8bff")
const DOT_SIZE := 0.14           # cube edge, world units (a cell is 1.0)
const DOT_SPACING := 0.9         # distance between dots along the path; big on purpose, a few dots are enough
const DOT_LIFT := 0.03           # over the floor
## `pts` = polyline (world, token height), `lift` = TOKEN_LIFT to subtract, `rects` = footprints in cells (Rect2i) to keep free of dots.
static func build(pts: Array[Vector3], lift: float, rects: Array[Rect2i]) -> MultiMeshInstance3D:
	var xforms: Array[Transform3D] = []
	var half := DOT_SIZE * 0.5
	var carry := 0.0   # distance into the next segment of the next dot: one even lattice along the whole polyline
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var seg := b - a
		var seg_len := seg.length()
		if seg_len < 0.0001:
			continue
		var t := carry
		while t <= seg_len:
			var p := a + seg * (t / seg_len)
			if not _in_any(p, rects):
				xforms.append(Transform3D(Basis.from_scale(Vector3.ONE * DOT_SIZE), Vector3(p.x, p.y - lift + half + DOT_LIFT, p.z)))
			t += DOT_SPACING
		carry = t - seg_len
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = DOT_COLOR
	mat.disable_receive_shadows = true
	box.material = mat
	mm.mesh = box
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = "PathDots"
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
static func _in_any(p: Vector3, rects: Array[Rect2i]) -> bool:
	for r in rects:
		if Rect2(Vector2(r.position) - Vector2(0.5, 0.5), Vector2(r.size)).has_point(Vector2(p.x, p.z)):
			return true
	return false
```

=== scripts/run/overworld/overworld_path_ghost.gd ===
```gdscript
extends Node3D
## Step 5c-4: see-through path floor for stairs / tunnels hidden behind land. No class_name (use preload). Reads the voxel path plan (terrain meta
## "path_plan"), changes nothing. Child of the terrain node (terrain-space coordinates, like the ribbons): voxel (vx, vz) covers
## x0 - 0.5 + vx * VOXEL_SIZE .. + VOXEL_SIZE. Drawn columns: every plan column with at least Cfg.GHOST_MIN_CUT voxels of ground over its floor or a
## tunnel flag. Runs of equal floor along z become one quad. The material ignores depth (drawn over land), unshaded, alpha Cfg.GHOST_ALPHA.
## Key Cfg.GHOST_KEY toggles it.
const Cfg = preload("res://data/run/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
var enabled := false
var quad_count := 0
var _mesh: MeshInstance3D
func setup(terrain: Object) -> void:
	_mesh = MeshInstance3D.new()
	_mesh.name = "PathGhost"
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.render_priority = 20
	mat.disable_receive_shadows = true
	_mesh.material_override = mat
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	if terrain.has_meta("path_plan"):
		_mesh.mesh = _build(terrain.get_meta("path_plan"), int(terrain.x0), int(terrain.z0))
	set_enabled(Cfg.GHOST_ENABLED)
func set_enabled(on: bool) -> void:
	enabled = on
	_mesh.visible = on
func _build(plan: RefCounted, x0: int, z0: int) -> ArrayMesh:
	var cols: PackedInt32Array = plan.cols
	var stride: int = PathVoxScript.STRIDE
	var vs := OverworldVoxel.VOXEL_SIZE
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var colors := PackedColorArray()
	var n := cols.size()
	var i := 0
	while i < n:
		if not _drawn(cols, i):
			i += stride
			continue
		var j := i
		while j + stride < n and _drawn(cols, j + stride) and cols[j + stride] == cols[i] and cols[j + stride + 1] == cols[j + 1] + 1 \
				and cols[j + stride + 2] == cols[i + 2] and cols[j + stride + 5] == cols[i + 5]:
			j += stride
		var road := cols[i + 3] == OverworldVoxel.ROAD
		var col: Color = Cfg.ROAD_TOP_COLOR if road else Cfg.TRAIL_TOP_COLOR
		col = col.darkened(0.1)
		col.a = Cfg.GHOST_ALPHA
		var xa := float(x0) - 0.5 + float(cols[i]) * vs
		var xb := xa + vs
		var za := float(z0) - 0.5 + float(cols[i + 1]) * vs
		var zb := float(z0) - 0.5 + float(cols[j + 1] + 1) * vs
		var y := float(cols[i + 2]) * vs + Cfg.GHOST_LIFT
		var va := Vector3(xa, y, za)
		var vb := Vector3(xb, y, za)
		var vc := Vector3(xb, y, zb)
		var vd := Vector3(xa, y, zb)
		for v in [va, vb, vc, va, vc, vd]:
			verts.append(v)
			norms.append(Vector3.UP)
			colors.append(col)
		quad_count += 1
		i = j + stride
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
## Column at index i (start of its STRIDE ints) is drawn: tunnel, or enough ground over the floor.
static func _drawn(cols: PackedInt32Array, i: int) -> bool:
	return cols[i + 6] == 1 or cols[i + 4] - cols[i + 2] >= Cfg.GHOST_MIN_CUT
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Cfg.GHOST_KEY:
		set_enabled(not enabled)
		print("path ghost: ", "on" if enabled else "off", " (", quad_count, " quads)")
```

=== scripts/run/overworld/overworld_paths_debug.gd ===
```gdscript
extends Node3D
## Step 5a debug: every routed path coloured by class (ROAD orange, TRAIL cyan), bridge cells white, long-rise cells (rise above
## MAX_STAIR_RISE, kind LONG) magenta, edges that fell back to the old corridor red. No class_name (use preload). Reads the terrain and
## the paths result (scripts/run/overworld_paths.gd), changes nothing. Add as a child of the terrain node (terrain-space coordinates:
## cell (x, z) covers x +- 0.5, z +- 0.5, top at heights_vox * VOXEL_SIZE).
## Step 5c-3 layers: stair steps (KIND_STAIR) yellow, bridge white, ford green, long rise magenta, cells with tunnel columns purple (drawn on top of
## the roof). Legend printed when turned on.
## Key (data/run/overworld_debug_config.gd): PATHS_KEY on / off; turning on prints the A* line of every edge (class, cost, ms).
const Config = preload("res://data/run/overworld_debug_config.gd")
const Cfg = preload("res://data/run/overworld_paths.gd")
const Paths = preload("res://scripts/run/overworld_paths.gd")
const BridgeCfg = preload("res://data/run/overworld_bridges.gd")
const PathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
var terrain: Object
var paths = null
var bridges = null            # step 5c-1: OverworldBridges (null = bridge cells drawn at the water height)
var enabled := false
var _mesh: MeshInstance3D
func setup(p_terrain: Object, p_paths: Object, p_bridges: Object = null) -> void:
	terrain = p_terrain
	paths = p_paths
	bridges = p_bridges
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh = MeshInstance3D.new()
	_mesh.name = "PathsOverlay"
	_mesh.material_override = mat
	_mesh.visible = false
	add_child(_mesh)
	if Config.PATHS_START_ON:
		set_enabled(true)
func set_enabled(on: bool) -> void:
	enabled = on
	_mesh.visible = on
	if on:
		_mesh.mesh = _build_mesh()
		for line in paths.explain_all():
			print("[paths] ", line)
		if bridges != null:
			for line in bridges.explain_all():
				print("[bridges] ", line)
		print("paths legend: road orange, trail cyan, stair yellow, bridge white, ford green, long rise magenta, tunnel purple, fallback red")
	print("paths debug: ", "on" if on else "off")
func _build_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var tunnel_cells := _tunnel_cells()
	# Trails first, roads after: a cell shared by both shows the road. Later quads sit slightly higher.
	for pass_cls in [Paths.CLASS_TRAIL, Paths.CLASS_ROAD]:
		for r in paths.roads:
			if int(r["class"]) != pass_cls:
				continue
			var cells: Array[Vector2i] = r["cells"]
			var kinds: PackedByteArray = r["kinds"]
			var base: Color = Cfg.ROAD_COLOR if pass_cls == Paths.CLASS_ROAD else Cfg.TRAIL_COLOR
			for i in cells.size():
				var c: Vector2i = cells[i]
				var ix: int = c.x - terrain.x0
				var iz: int = c.y - terrain.z0
				if ix < 0 or iz < 0 or ix >= terrain.nx or iz >= terrain.nz:
					continue
				var col := base
				if bool(r["fallback"]):
					col = Cfg.FALLBACK_COLOR
				elif kinds[i] == Paths.KIND_BRIDGE:
					col = BridgeCfg.DEBUG_FORD_COLOR if pass_cls == Paths.CLASS_TRAIL else BridgeCfg.DEBUG_BRIDGE_COLOR
				elif kinds[i] == Paths.KIND_LONG:
					col = Cfg.LONG_COLOR
				elif kinds[i] == Paths.KIND_STAIR:
					col = Cfg.STAIR_COLOR
				if tunnel_cells.has(c) and not bool(r["fallback"]):
					col = Cfg.TUNNEL_COLOR
				var top := float(maxi(terrain.heights_vox[iz * terrain.nx + ix], 0)) * OverworldVoxel.VOXEL_SIZE
				if bridges != null and kinds[i] == Paths.KIND_BRIDGE and bridges.floor_at(c) >= 0:
					top = float(bridges.floor_at(c)) * OverworldVoxel.VOXEL_SIZE
				var lift: float = Cfg.DEBUG_LIFT + (0.01 if pass_cls == Paths.CLASS_ROAD else 0.0)
				_quad(verts, norms, cols, idx, float(c.x), float(c.y), 0.5, top + lift, col)
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
## Cells with at least one tunnel column in the path plan (terrain meta "path_plan").
@warning_ignore("integer_division")
func _tunnel_cells() -> Dictionary:
	var out := {}
	if not terrain.has_meta("path_plan"):
		return out
	var plan: RefCounted = terrain.get_meta("path_plan")
	var cv: int = plan.cell_vox
	var stride: int = PathVoxScript.STRIDE
	var cols: PackedInt32Array = plan.cols
	for k in range(0, cols.size(), stride):
		if cols[k + 6] == 1:
			out[Vector2i(cols[k] / cv + terrain.x0, cols[k + 1] / cv + terrain.z0)] = true
	return out
static func _quad(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array,
		cx: float, cz: float, half: float, y: float, col: Color) -> void:
	var vi := verts.size()
	verts.append(Vector3(cx - half, y, cz - half))
	verts.append(Vector3(cx + half, y, cz - half))
	verts.append(Vector3(cx + half, y, cz + half))
	verts.append(Vector3(cx - half, y, cz + half))
	for k in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Config.PATHS_KEY:
		set_enabled(not enabled)
```

=== scripts/run/overworld/overworld_sites_debug.gd ===
```gdscript
extends Node3D
## Step 4a debug: score heatmap of one site type + every chosen site. No class_name (use preload). Reads the terrain and the sites result
## (scripts/run/overworld_sites.gd), changes nothing. Add as a child of the terrain node (terrain-space coordinates, cell (x, z) covers
## x +- 0.5, z +- 0.5, top at heights_vox * VOXEL_SIZE).
## Keys (data/run/overworld_debug_config.gd): F9 on / off, F10 next type (START, SHOP, CAMPFIRE, BATTLE, ELITE, BOSS).
## Step 4b: white ribbons = RunMap edges between the chosen sites (red = still crossing), drawn at pillar height; F9 also prints the re-picks.
## Heat: dark blue = lowest valid score of the type, yellow = highest, grey = a hard rule fails (water, cliff, rim). The heat is the type's
## base score; the per-node "near" term is not in it. Chosen sites: solid footprint in the type colour with a pillar; F9 prints the
## explanation of every site (terms, weights, rank, relaxation).
const Config = preload("res://data/run/overworld_debug_config.gd")
const Cfg = preload("res://data/run/overworld_sites.gd")
const HEAT_LIFT := 0.04
const SITE_LIFT := 0.09
const PILLAR_W := 0.08
const PILLAR_H := 1.2
const TYPE_COLORS := {
	"START": Color("ffffff"), "SHOP": Color("ffd23f"), "CAMPFIRE": Color("ff7a1a"),
	"BATTLE": Color("e8453c"), "ELITE": Color("b04cff"), "BOSS": Color("111111"),
}
const EDGE_LIFT := 1.25
const EDGE_W := 0.05
const EDGE_OK := Color(1.0, 1.0, 1.0, 0.9)
const EDGE_BAD := Color(1.0, 0.1, 0.1, 1.0)
const SHOWN_TYPES: Array[String] = ["START", "SHOP", "CAMPFIRE", "BATTLE", "ELITE", "BOSS"]
var terrain: Object
var sites = null
var enabled := false
var type_index := 1
var build_ms := 0.0
var _builder := Callable()
var _heat: MeshInstance3D
var _chosen: MeshInstance3D
var _mat: StandardMaterial3D
## `builder` = Callable() -> sites result; called once, on the first show (or at once when `build_now`).
func setup(p_terrain: Object, p_builder: Callable, build_now := false) -> void:
	terrain = p_terrain
	_builder = p_builder
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_heat = MeshInstance3D.new()
	_heat.name = "SiteHeat"
	_heat.material_override = _mat
	_heat.visible = false
	add_child(_heat)
	_chosen = MeshInstance3D.new()
	_chosen.name = "SiteChosen"
	_chosen.material_override = _mat
	_chosen.visible = false
	add_child(_chosen)
	if build_now or Config.SITES_START_ON:
		_ensure_sites()
	if Config.SITES_START_ON:
		set_enabled(true)
func set_enabled(on: bool) -> void:
	if on and not _ensure_sites():
		return
	enabled = on
	_heat.visible = on
	_chosen.visible = on
	if on:
		_rebuild()
		for line in sites.explain_all():
			print("[sites] ", line)
	print("sites debug: %s%s" % ["on" if on else "off", ", heat " + SHOWN_TYPES[type_index] if on else ""])
func cycle_type() -> void:
	type_index = (type_index + 1) % SHOWN_TYPES.size()
	if enabled:
		_rebuild()
		var r: Vector2 = sites.heat_range(SHOWN_TYPES[type_index])
		print("sites debug: heat %s, valid score %.2f .. %.2f" % [SHOWN_TYPES[type_index], r.x, r.y])
func _ensure_sites() -> bool:
	if sites == null and _builder.is_valid():
		var t0 := Time.get_ticks_usec()
		sites = _builder.call()
		build_ms = (Time.get_ticks_usec() - t0) / 1000.0
		print("sites: %d placed, %d failed, %.1f ms" % [sites.sites.size(), sites.failed.size(), build_ms])
	return sites != null
func _rebuild() -> void:
	_heat.mesh = _heat_mesh(SHOWN_TYPES[type_index])
	_chosen.mesh = _chosen_mesh()
func _top(ix: int, iz: int) -> float:
	return float(terrain.heights_vox[iz * terrain.nx + ix]) * OverworldVoxel.VOXEL_SIZE
func _heat_mesh(type_key: String) -> ArrayMesh:
	var nx: int = terrain.nx
	var nz: int = terrain.nz
	var score: PackedFloat32Array = sites.heat(type_key)
	var r: Vector2 = sites.heat_range(type_key)
	var span := maxf(r.y - r.x, 0.0001)
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if terrain.land[i] == 0 or terrain.heights_vox[i] < 0:
				continue
			var c := Color(0.5, 0.5, 0.55, 0.35)
			if score[i] > -1.0e8:
				c = _ramp((score[i] - r.x) / span)
			_quad(verts, norms, cols, idx, float(terrain.x0 + ix), float(terrain.z0 + iz), 0.5, _top(ix, iz) + HEAT_LIFT, c)
	return _mesh(verts, norms, cols, idx)
func _chosen_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var ids: Array = sites.sites.keys()
	ids.sort()
	for id in ids:
		var s = sites.sites[id]
		var col: Color = TYPE_COLORS[s.type_key]
		var top := 0.0
		for z in range(s.rect.position.y, s.rect.end.y):
			for x in range(s.rect.position.x, s.rect.end.x):
				top = maxf(top, _top(x - terrain.x0, z - terrain.z0))
		for z in range(s.rect.position.y, s.rect.end.y):
			for x in range(s.rect.position.x, s.rect.end.x):
				_quad(verts, norms, cols, idx, float(x), float(z), 0.5, top + SITE_LIFT, Color(col, 0.85))
		var c := s.centre as Vector2
		_box(verts, norms, cols, idx, Vector3(c.x, top + SITE_LIFT + PILLAR_H * 0.5, c.y), Vector3(PILLAR_W, PILLAR_H * 0.5, PILLAR_W), col)
	# Step 4b: RunMap edges (+ START -> layer 0) as straight ribbons between the footprint centres; any edge still crossing another is red.
	var bad := {}
	for p in sites.crossings:
		bad[p[0]] = true
		bad[p[1]] = true
	for e: Vector2i in sites.edges:
		if not (sites.sites.has(e.x) and sites.sites.has(e.y)):
			continue
		_ribbon(verts, norms, cols, idx, sites.sites[e.x].centre, sites.sites[e.y].centre, EDGE_BAD if bad.has(e) else EDGE_OK)
	return _mesh(verts, norms, cols, idx)
## Flat ribbon from centre `a` to centre `b` (terrain-space x, z), at the pillar top height.
func _ribbon(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array, a: Vector2, b: Vector2, col: Color) -> void:
	var top := 0.0
	for v in [a, b]:
		top = maxf(top, _top(clampi(roundi(v.x) - terrain.x0, 0, terrain.nx - 1), clampi(roundi(v.y) - terrain.z0, 0, terrain.nz - 1)))
	var y := top + EDGE_LIFT
	var d := (b - a)
	if d.length() < 0.001:
		return
	var n := Vector2(-d.y, d.x).normalized() * EDGE_W
	var vi := verts.size()
	verts.append(Vector3(a.x - n.x, y, a.y - n.y))
	verts.append(Vector3(a.x + n.x, y, a.y + n.y))
	verts.append(Vector3(b.x + n.x, y, b.y + n.y))
	verts.append(Vector3(b.x - n.x, y, b.y - n.y))
	for k in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])
## Dark blue -> teal -> yellow.
static func _ramp(t: float) -> Color:
	var u := clampf(t, 0.0, 1.0)
	if u < 0.5:
		return Color(0.10, 0.12, 0.45, 0.6).lerp(Color(0.10, 0.65, 0.60, 0.6), u * 2.0)
	return Color(0.10, 0.65, 0.60, 0.6).lerp(Color(1.0, 0.92, 0.15, 0.6), (u - 0.5) * 2.0)
static func _quad(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array,
		cx: float, cz: float, half: float, y: float, col: Color) -> void:
	var vi := verts.size()
	verts.append(Vector3(cx - half, y, cz - half))
	verts.append(Vector3(cx + half, y, cz - half))
	verts.append(Vector3(cx + half, y, cz + half))
	verts.append(Vector3(cx - half, y, cz + half))
	for k in 4:
		norms.append(Vector3.UP)
		cols.append(col)
	idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])
static func _box(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array,
		c: Vector3, h: Vector3, col: Color) -> void:
	var corners := [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(-1, 1, 1)]
	var faces := [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]
	for f in faces:
		var vi := verts.size()
		for k in f:
			verts.append(c + (corners[k] as Vector3) * h)
			norms.append(Vector3.UP)
			cols.append(col)
		idx.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])
static func _mesh(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, idx: PackedInt32Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == Config.SITES_KEY:
		set_enabled(not enabled)
	elif k.keycode == Config.SITES_TYPE_KEY:
		if not enabled:
			set_enabled(true)
		cycle_type()
```

=== scripts/run/overworld/overworld_slice.gd ===
```gdscript
extends Node3D
## Step 3c debug: cross-section slice through the voxel island + toggle to hide props. No class_name (use preload).
## Slice: keeps voxel rows z <= row, clips the rest in the chunk shader (VoxelChunkView.set_clip_z) and draws the cut face as one
## mesh of merged vertical quads (colours = OverworldVoxelTerrain.slice_color). Look at it from the +Z side (Q / E turn the camera).
## Keys (data/run/overworld_debug_config.gd): F7 slice on / off, [ and ] move the cut one cell row (Shift: one voxel row), F8 props.
## Props = OverworldDecor (roads, trees), MapFurniture (mist), Marker_* (rooms), PartyToken. They are hidden, not freed: picking
## still works. Position this node like the chunk view (terrain-space voxel origin).
const Config = preload("res://data/run/overworld_debug_config.gd")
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
```

=== scripts/run/overworld/voxel_grid.gd ===
```gdscript
extends RefCounted
## Column storage for the voxel island: per (x, z) column a top height and a bottom height (the tapered
## underside), plus a material id for the top voxel. Heights are in voxels; world size comes from
## OverworldSites.VOXEL_SIZE. Pure logic, no nodes. Out of range reads return empty (top < bottom).
const Debug = preload("res://scripts/run/overworld/overworld_debug.gd")
const NONE_MAT := 0
var nx := 0
var nz := 0
var top := PackedInt32Array()      # top surface height (exclusive), voxels
var bottom := PackedInt32Array()   # underside height (inclusive), voxels; bottom >= top means empty
var mat := PackedByteArray()       # material of the top voxel, see overworld_palette.gd ids
func _init(size_x: int = 0, size_z: int = 0) -> void:
	resize(size_x, size_z)
func resize(size_x: int, size_z: int) -> void:
	nx = size_x
	nz = size_z
	top.resize(nx * nz)
	bottom.resize(nx * nz)
	mat.resize(nx * nz)
	top.fill(0)
	bottom.fill(0)
	mat.fill(NONE_MAT)
func in_range(x: int, z: int) -> bool:
	return x >= 0 and z >= 0 and x < nx and z < nz
func idx(x: int, z: int) -> int:
	return z * nx + x
func is_solid(x: int, z: int) -> bool:
	return in_range(x, z) and top[idx(x, z)] > bottom[idx(x, z)]
func top_at(x: int, z: int) -> int:
	return top[idx(x, z)] if in_range(x, z) else 0
func bottom_at(x: int, z: int) -> int:
	return bottom[idx(x, z)] if in_range(x, z) else 0
func set_column(x: int, z: int, bottom_h: int, top_h: int, material: int) -> void:
	if not in_range(x, z):
		return
	var i := idx(x, z)
	bottom[i] = bottom_h
	top[i] = top_h
	mat[i] = material
## Content hash for the determinism check.
func content_hash() -> String:
	return Debug.hash_variant([nx, nz, top, bottom, mat])
```

=== scripts/run/overworld_anim.gd ===
```gdscript
extends RefCounted
## Step 7c: smoke for the overworld. No class_name (use preload). Pure logic except build_smoke(), which makes one node.
## Water shimmer, waterfall flow and foam flicker live in the chunk shader (shaders/overworld_voxel_anim.gdshader, VoxelChunkView): nothing to
## build here. Tunables: data/run/overworld_anim.gd.
##
## find_emitters(vox, entries, x0, z0) reads the stamped prefab voxels (OverworldStamp.vox: vx, vz, y, material) of the sites whose prefab is in
## Cfg.SMOKE_RULES and returns one Dictionary per smoke source: {kind CHIMNEY / FIRE, pos world top of the source voxel, entry id, prefab,
## vox Vector3i(vx, y, vz)}. Sorted by site id, then column. `entries` is any array of objects with id, prefab, box (Rect2i, voxel columns).
## build_smoke(emitters, seed) -> MultiMeshInstance3D: PUFFS_* cubes per emitter, one draw call in total.
## stamp_emitters(plan) / stamp_obstacles(plan) are the same for an OverworldStamp (null = none).
const Cfg = preload("res://data/run/overworld_anim.gd")
const STRIDE := 4                 # OverworldStamp.STRIDE
const CHIMNEY := 0
const FIRE := 1
const SHADER_PATH := "res://shaders/overworld_smoke.gdshader"
const KEY_MUL := 65536
const SIDES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
static func stamp_emitters(plan) -> Array[Dictionary]:
	var none: Array[Dictionary] = []
	if plan == null:
		return none
	var ids: Array = plan.entries.keys()
	ids.sort()
	var entries: Array = []
	for id in ids:
		entries.append(plan.entries[id])
	return find_emitters(plan.vox, entries, plan.x0, plan.z0)
## World rect (x, z) and top height of every stamped site and ruin: {rect: Rect2, top: float}. The mist floats above these.
static func stamp_obstacles(plan) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if plan == null:
		return out
	var vs := OverworldVoxel.VOXEL_SIZE
	var all: Array = plan.entries.values()
	all.append_array(plan.ruins)
	for e in all:
		var b: Rect2i = e.box
		if b.size.x <= 0 or b.size.y <= 0:
			continue
		out.append({
			"rect": Rect2(float(plan.x0) - 0.5 + float(b.position.x) * vs, float(plan.z0) - 0.5 + float(b.position.y) * vs, float(b.size.x) * vs, float(b.size.y) * vs),
			"top": float(e.floor_y + e.top) * vs,
		})
	return out
static func find_emitters(vox: PackedInt32Array, entries: Array, x0: int, z0: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var vs := OverworldVoxel.VOXEL_SIZE
	var owner := {}                       # column key -> entry index, only inside the box of a smoking prefab
	var cols: Array[Dictionary] = []      # per entry index: column key -> Dictionary(y -> material)
	var rules: Array[String] = []
	for i in entries.size():
		var e = entries[i]
		var rule: String = Cfg.SMOKE_RULES.get(e.prefab, "")
		rules.append(rule)
		cols.append({})
		if rule == "":
			continue
		var b: Rect2i = e.box
		for vx in range(b.position.x, b.end.x):
			for vz in range(b.position.y, b.end.y):
				owner[_key(vx, vz)] = i
	if owner.is_empty():
		return out
	for k in range(0, vox.size(), STRIDE):
		var key := _key(vox[k], vox[k + 1])
		if not owner.has(key):
			continue
		var c: Dictionary = cols[owner[key]]
		var col: Dictionary = c.get(key, {})
		col[vox[k + 2]] = vox[k + 3]
		c[key] = col
	for i in entries.size():
		if rules[i] == "":
			continue
		var e = entries[i]
		var c: Dictionary = cols[i]
		var keys: Array = c.keys()
		keys.sort()
		var found: Array[Dictionary] = []
		for key: int in keys:
			var col: Dictionary = c[key]
			var top := _top(col)
			var m: int = col[top]
			var hit := false
			if rules[i] == "chimney":
				hit = m == OverworldVoxel.STONE and _roof_beside(c, key, top)
			else:
				hit = m == OverworldVoxel.ROOF and _is_flame(c, col, key, top)
			if hit:
				found.append(_emitter(e, key, top, x0, z0, vs, CHIMNEY if rules[i] == "chimney" else FIRE))
		if rules[i] == "fire_centre" and found.size() > 1:
			var b: Rect2i = e.box
			var mid := Vector2(b.position) + Vector2(b.size) * 0.5
			var best := 0
			var best_d := INF
			for j in found.size():
				var v: Vector3i = found[j]["vox"]
				var d := (Vector2(float(v.x) + 0.5, float(v.z) + 0.5) - mid).length_squared()
				if d < best_d:
					best_d = d
					best = j
			var keep: Array[Dictionary] = [found[best]]
			found = keep
		if found.size() > Cfg.SMOKE_PER_ENTRY_MAX:
			found.resize(Cfg.SMOKE_PER_ENTRY_MAX)
		out.append_array(found)
	return out
## One MultiMeshInstance3D "Smoke": a voxel cube per puff, moved / grown / faded in shaders/overworld_smoke.gdshader. Node meta "smoke_stats":
## {emitters, chimneys, fires, puffs, draw_calls}. Empty emitters = a node with no instance (0 draw calls).
static func build_smoke(emitters: Array, p_seed: int) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.name = "Smoke"
	var vs := OverworldVoxel.VOXEL_SIZE
	var mesh := BoxMesh.new()
	mesh.size = Vector3(vs, vs, vs)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	var puffs := 0
	var chimneys := 0
	var fires := 0
	for e in emitters:
		if int(e["kind"]) == CHIMNEY:
			puffs += Cfg.PUFFS_CHIMNEY
			chimneys += 1
		else:
			puffs += Cfg.PUFFS_FIRE
			fires += 1
	mm.instance_count = puffs
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed ^ Cfg.SMOKE_SALT
	var i := 0
	for e in emitters:
		var kind := int(e["kind"])
		var n: int = Cfg.PUFFS_CHIMNEY if kind == CHIMNEY else Cfg.PUFFS_FIRE
		var shift := rng.randf()
		for j in n:
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, e["pos"]))
			var phase := fposmod((float(j) + rng.randf_range(-0.2, 0.2)) / float(n) + shift, 1.0)
			mm.set_instance_custom_data(i, Color(phase, rng.randf_range(0.85, 1.15), rng.randf_range(0.8, 1.2), float(kind)))
			i += 1
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = Cfg.SMOKE_RISE + Cfg.SMOKE_DRIFT + 2.0
	var sh := load(SHADER_PATH) as Shader
	if sh != null:
		var mat := ShaderMaterial.new()
		mat.shader = sh
		mat.set_shader_parameter("life", Cfg.SMOKE_LIFE)
		mat.set_shader_parameter("rise", Cfg.SMOKE_RISE)
		mat.set_shader_parameter("wind", Cfg.SMOKE_WIND.normalized())
		mat.set_shader_parameter("drift", Cfg.SMOKE_DRIFT)
		mat.set_shader_parameter("wobble", Cfg.SMOKE_WOBBLE)
		mat.set_shader_parameter("size_from", Cfg.SMOKE_SIZE_FROM)
		mat.set_shader_parameter("size_to", Cfg.SMOKE_SIZE_TO)
		mat.set_shader_parameter("alpha_max", Cfg.SMOKE_ALPHA)
		mat.set_shader_parameter("voxel", vs)
		mat.set_shader_parameter("chimney_from", Cfg.SMOKE_CHIMNEY_FROM)
		mat.set_shader_parameter("chimney_to", Cfg.SMOKE_CHIMNEY_TO)
		mat.set_shader_parameter("fire_ember", Cfg.SMOKE_FIRE_EMBER)
		mat.set_shader_parameter("fire_from", Cfg.SMOKE_FIRE_FROM)
		mat.set_shader_parameter("fire_to", Cfg.SMOKE_FIRE_TO)
		node.material_override = mat
	node.visible = Cfg.ENABLED
	node.set_meta("smoke_stats", {"emitters": emitters.size(), "chimneys": chimneys, "fires": fires, "puffs": puffs, "draw_calls": 1 if puffs > 0 else 0})
	return node
## One line per figure of the animation, for the printed report. `view` = VoxelChunkView (or null), `smoke` = the node of build_smoke (or null).
static func report_lines(view: Object, smoke: Node) -> PackedStringArray:
	var lines := PackedStringArray()
	if view != null and view.has_method("anim_stats"):
		var a: Dictionary = view.anim_stats()
		lines.append("water / waterfall / foam: %d animated vertices in %d of %d chunk meshes, shader only, 0 extra draw calls" % [a["verts"], a["chunks"], a["draw_calls"]])
	if smoke != null and smoke.has_meta("smoke_stats"):
		var s: Dictionary = smoke.get_meta("smoke_stats")
		lines.append("smoke: %d emitters (%d chimneys, %d fires), %d puffs, %d draw call" % [s["emitters"], s["chimneys"], s["fires"], s["puffs"], s["draw_calls"]])
	return lines
static func _key(vx: int, vz: int) -> int:
	return vx * KEY_MUL + vz
static func _top(col: Dictionary) -> int:
	var t := -1073741824
	for y: int in col:
		t = maxi(t, y)
	return t
@warning_ignore("integer_division")
static func _emitter(e, key: int, top: int, x0: int, z0: int, vs: float, kind: int) -> Dictionary:
	var vx := key / KEY_MUL
	var vz := key % KEY_MUL
	return {
		"kind": kind,
		"pos": Vector3(float(x0) - 0.5 + (float(vx) + 0.5) * vs, float(top + 1) * vs, float(z0) - 0.5 + (float(vz) + 0.5) * vs),
		"entry": e.id,
		"prefab": e.prefab,
		"vox": Vector3i(vx, top, vz),
	}
## A ROOF voxel on a WOOD / STONE voxel, nothing beside it at its height.
static func _is_flame(c: Dictionary, col: Dictionary, key: int, top: int) -> bool:
	var below: int = col.get(top - 1, OverworldVoxel.AIR)
	if below != OverworldVoxel.WOOD and below != OverworldVoxel.STONE:
		return false
	for s in SIDES:
		var nc: Variant = c.get(key + s.x * KEY_MUL + s.y)
		if nc != null and (nc as Dictionary).has(top):
			return false
	return true
## true when a column beside this one ends in a ROOF voxel lower than `top`: the stone column is a chimney standing out of the roof.
static func _roof_beside(c: Dictionary, key: int, top: int) -> bool:
	for s in SIDES:
		var nc: Variant = c.get(key + s.x * KEY_MUL + s.y)
		if nc == null:
			continue
		var nt := _top(nc as Dictionary)
		if nt < top and int((nc as Dictionary)[nt]) == OverworldVoxel.ROOF:
			return true
	return false
```

=== scripts/run/overworld_bridges.gd ===
```gdscript
extends RefCounted
## Step 5c-1: bridges and fords. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## Input: the flattened island terrain (heights_vox, water, land), the routed paths (OverworldPaths, step 5a) and the voxel path plan
## (OverworldPathVox, step 5b). Output: a voxel plan the voxel terrain applies (OverworldVoxelTerrain reads it from the terrain meta
## "bridge_plan"), and the floor height of every bridge voxel written back into the road profiles of the path plan (lock 3), so the tokens
## walk on the deck, not on the water.
## A run of KIND_BRIDGE cells (the A* bridge move: a straight run of 1..span water cells between two dry banks) becomes
## (fords are disabled: every path is a trail and every crossing is a bridge, trail wide)
##   ROAD  -> bridge: PLANK deck one voxel thick, level at the higher bank floor (and at least MIN_CLEARANCE over the water), a WOOD rail
##            along both outer columns and a WOOD post every POST_EVERY voxels. The deck is as wide as the road, clipped to water columns.
##   TRAIL -> ford: FORD stepping stones (STONE_SIZE squares every STONE_PITCH voxels, sideways jitter from a hash) STONE_RISE voxels over the
##            water. The token walks on the stone height.
## Roads are routed first, so a trail that merges into a road over water reuses the road's bridge (nothing built twice, same floor).
## Plan format: vox = PackedInt32Array, STRIDE ints per voxel, sorted by (vx, vz, y): vx, vz, y (voxels above the plane, lower face), material.
## Gaps between the water and a deck are AIR runs in the column: the voxel terrain marks those columns complex (VoxelWorld.mark_complex).
const Cfg = preload("res://data/run/overworld_bridges.gd")
const PathCfg = preload("res://data/run/overworld_paths.gd")
const PathsScript = preload("res://scripts/run/overworld_paths.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")
const STRIDE := 4
const FLOOR_LIMIT := 4096    # a bank floor above this is the "no constraint" marker of the path plan, not a height
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var build_ms := 0.0
## Voxel plan, see the header.
var vox := PackedInt32Array()
## One entry per bridge / ford: {from_id, to_id, road, class, ford, cells, dir, deck, water, span, reused, voxels}.
var bridges: Array = []
## Rule problems found while building (straightness, missing banks); check() adds the rest.
var issues: Array[String] = []
var _h := PackedInt32Array()
var _water := PackedByteArray()
var _land := PackedByteArray()
var _floor_of := {}    # Vector2i cell -> floor height (voxels above the plane) the token walks on
var _deck_of := {}     # Vector2i cell -> bridge record index
var _vox := {}         # Vector3i(vx, vz, y) -> material
var _wh := {}          # Vector2i cell -> water surface height (voxels above the plane)
## `t` = OverworldTerrain.Terrain after OverworldFlatten, `paths` = OverworldPaths result, `pathvox` = OverworldPathVox of the same paths.
## Changes the floor of the bridge voxels in pathvox.profiles (lock 3).
static func build(t: Object, paths: RefCounted, pathvox: RefCounted) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/run/overworld_bridges.gd") as GDScript).new()
	r._run(t, paths, pathvox)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
# --- public read API ------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func voxel_count() -> int:
	return vox.size() / STRIDE
## Floor height the path walks on over `cell` (voxels above the plane); -1 when no bridge / ford covers it.
func floor_at(cell: Vector2i) -> int:
	return int(_floor_of.get(cell, -1))
## Cells of every bridge (ford = false) or every ford (true).
func cells_of(ford: bool) -> Dictionary:
	var out := {}
	for b in bridges:
		if bool(b["ford"]) == ford:
			for c: Vector2i in b["cells"]:
				out[c] = true
	return out
func bridge_count() -> int:
	var n := 0
	for b in bridges:
		if not bool(b["ford"]) and not bool(b["reused"]):
			n += 1
	return n
func ford_count() -> int:
	var n := 0
	for b in bridges:
		if bool(b["ford"]) and not bool(b["reused"]):
			n += 1
	return n
func content_hash() -> String:
	var flat: Array = [vox]
	for b in bridges:
		flat.append([b["from_id"], b["to_id"], b["cells"], b["deck"], b["ford"], b["reused"]])
	return DebugScript.hash_variant(flat)
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var br := 0
	var fd := 0
	var re := 0
	for b in bridges:
		out.append("bridge %d -> %d %s: %d cells, deck %d over water %d, %d voxels%s" % [
				b["from_id"], b["to_id"], "FORD" if bool(b["ford"]) else "BRIDGE", (b["cells"] as Array).size(), b["deck"], b["water"], b["voxels"],
				" (reuses a bridge)" if bool(b["reused"]) else ""])
		if bool(b["reused"]):
			re += 1
		elif bool(b["ford"]):
			fd += 1
		else:
			br += 1
	out.append("bridges: %d bridges, %d fords, %d reused, %d voxels, %d issues, %.1f ms" % [br, fd, re, voxel_count(), issues.size(), build_ms])
	return out
## Rule violations. Empty = all rules hold. Rules: every water cell of a voxelized road has a bridge or ford floor; a bridge run is straight
## with a dry bank on both sides; a deck lies at least MIN_CLEARANCE over the water under it; every road bridge cell has its deck voxel on the
## centre line; no bridge floor jumps more than the banks allow (BRIDGE_MAX_DH + the clearance raise).
@warning_ignore("integer_division")
func check(paths: RefCounted, pathvox: RefCounted) -> Array[String]:
	var bad: Array[String] = issues.duplicate()
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]) or not pathvox.has_road(int(road["from_id"]), int(road["to_id"])):
			continue
		var cells: Array[Vector2i] = road["cells"]
		var kinds: PackedByteArray = road["kinds"]
		for i in cells.size():
			if kinds[i] == PathsScript.KIND_BRIDGE and not _floor_of.has(cells[i]):
				bad.append("%d -> %d: water cell (%d,%d) has no bridge or ford" % [road["from_id"], road["to_id"], cells[i].x, cells[i].y])
	var cv := cell_vox
	for b in bridges:
		var tag := "bridge %d -> %d: " % [b["from_id"], b["to_id"]]
		if not bool(b["ford"]) and int(b["deck"]) - int(b["water"]) < Cfg.MIN_CLEARANCE:
			bad.append(tag + "deck %d only %d over the water" % [b["deck"], int(b["deck"]) - int(b["water"])])
		if bool(b["ford"]) or bool(b["reused"]):
			continue
		for c: Vector2i in b["cells"]:
			var vx := (c.x - x0) * cv + cv / 2
			var vz := (c.y - z0) * cv + cv / 2
			var found := false
			for dx in range(-1, 1):
				for dz in range(-1, 1):
					if _vox.has(Vector3i(vx + dx, vz + dz, int(b["deck"]) - 1)):
						found = true
			if not found:
				bad.append(tag + "cell (%d,%d) has no deck voxel at its centre" % [c.x, c.y])
	return bad
# --- build ----------------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _run(t: Object, paths: RefCounted, pathvox: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = pathvox.cell_vox
	_h = t.heights_vox
	_water = t.water
	_land = t.land
	if _h.size() != nx * nz:
		push_warning("OverworldBridges: terrain has no exact heights, no bridges")
		return
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]):
			continue
		var key := Vector2i(int(road["from_id"]), int(road["to_id"]))
		if not pathvox.profiles.has(key):
			continue
		var kinds: PackedByteArray = road["kinds"]
		var n := kinds.size()
		var i := 1
		while i < n:
			if kinds[i] != PathsScript.KIND_BRIDGE:
				i += 1
				continue
			var i0 := i
			while i + 1 < n and kinds[i + 1] == PathsScript.KIND_BRIDGE:
				i += 1
			_bridge(road, ri, pathvox, key, i0, i)
			i += 1
	var sz := nz * cell_vox
	var keys: Array = []
	for k: Vector3i in _vox:
		keys.append(((k.x * sz + k.y) * OverworldVoxel.MAX_HEIGHT) + k.z)
	keys.sort()
	vox.resize(keys.size() * STRIDE)
	var w := 0
	for key: int in keys:
		var y: int = key % OverworldVoxel.MAX_HEIGHT
		var col: int = key / OverworldVoxel.MAX_HEIGHT
		vox[w] = col / sz
		vox[w + 1] = col % sz
		vox[w + 2] = y
		vox[w + 3] = _vox[Vector3i(col / sz, col % sz, y)]
		w += STRIDE
func _idx(c: Vector2i) -> int:
	var ix := c.x - x0
	var iz := c.y - z0
	if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
		return -1
	return iz * nx + ix
@warning_ignore("integer_division")
func _bridge(road: Dictionary, ri: int, pathvox: RefCounted, key: Vector2i, i0: int, i1: int) -> void:
	var cells: Array[Vector2i] = road["cells"]
	var n := cells.size()
	var tag := "%d -> %d: " % [key.x, key.y]
	var cv := cell_vox
	if i0 < 1 or i1 + 1 >= n:
		issues.append(tag + "bridge run %d..%d has no bank on one side" % [i0, i1])
		return
	var d := cells[i0] - cells[i0 - 1]
	if absi(d.x) + absi(d.y) != 1:
		issues.append(tag + "bridge run %d..%d does not start with a unit step" % [i0, i1])
		return
	for m in range(i0 + 1, i1 + 2):
		if cells[m] - cells[m - 1] != d:
			issues.append(tag + "bridge run %d..%d is not straight" % [i0, i1])
			return
	var rec: Dictionary = pathvox.profiles[key]
	var h: PackedInt32Array = rec["h"]
	var lock: PackedByteArray = rec["lock"]
	var k0 := i0 * cv
	var k1 := (i1 + 1) * cv - 1
	if k0 < 1 or k1 + 1 >= h.size():
		issues.append(tag + "bridge run %d..%d has no bank voxel" % [i0, i1])
		return
	var ha := h[k0 - 1]
	var hb := h[k1 + 1]
	if ha > FLOOR_LIMIT or hb > FLOOR_LIMIT:
		issues.append(tag + "bridge run %d..%d: bank floor unknown" % [i0, i1])
		return
	var wmax := 0
	var reuse_floor := -1
	var reuse_idx := -1
	for i in range(i0, i1 + 1):
		var ci := _idx(cells[i])
		if ci >= 0:
			wmax = maxi(wmax, _h[ci])
			_wh[cells[i]] = _h[ci]
		if _floor_of.has(cells[i]) and reuse_idx < 0:
			reuse_floor = int(_floor_of[cells[i]])
			reuse_idx = int(_deck_of[cells[i]])
	var cls: int = road["class"]
	var ford := false   # no ford stones: every water crossing is a plank bridge with rails
	var rec_idx := bridges.size()
	var deck := maxi(maxi(ha, hb), wmax + Cfg.MIN_CLEARANCE)
	var span := i1 - i0 + 1
	var run: Array[Vector2i] = []
	for i in range(i0, i1 + 1):
		run.append(cells[i])
	if reuse_idx >= 0:
		# Merged into an earlier bridge: same floor, nothing built.
		for s in (i1 - i0 + 1) * cv:
			var c := cells[i0 + s / cv]
			h[k0 + s] = int(_floor_of.get(c, reuse_floor))
			lock[k0 + s] = 3
		for c in run:
			if not _floor_of.has(c):
				_floor_of[c] = reuse_floor
				_deck_of[c] = reuse_idx
		bridges.append({"from_id": key.x, "to_id": key.y, "road": ri, "class": cls, "ford": bool(bridges[reuse_idx]["ford"]), "cells": run, "dir": d,
				"deck": int(bridges[reuse_idx]["deck"]), "water": wmax, "span": span, "reused": true, "voxels": 0})
		rec["h"] = h
		rec["lock"] = lock
		pathvox.profiles[key] = rec
		return
	var before := _vox.size()
	var along_x := d.x != 0
	var pos := (d.x + d.y) > 0
	var c_first := cells[i0]
	var c_min := c_first
	for c in run:
		if (c.x < c_min.x) if along_x else (c.y < c_min.y):
			c_min = c
	var a0 := ((c_min.x - x0) if along_x else (c_min.y - z0)) * cv    # first voxel of the run along its axis
	var lat_cell := (c_first.y - z0) if along_x else (c_first.x - x0)
	var length := span * cv
	var width: int = PathCfg.TRAIL_WIDTH_VOX
	width = maxi(width - width % 2, 2)
	var lat0 := lat_cell * cv + cv / 2 - width / 2
	for sf in length:
		var s := sf if pos else length - 1 - sf
		var av := a0 + s
		if not ford:
			h[k0 + sf] = deck
			lock[k0 + sf] = 3
			for o in width:
				var lv := lat0 + o
				var vx := av if along_x else lv
				var vz := lv if along_x else av
				if not _wet(vx, vz):
					continue
				_vox[Vector3i(vx, vz, deck - 1)] = OverworldVoxel.PLANK
				var edge := o == Cfg.POST_INSET or o == width - 1 - Cfg.POST_INSET
				if edge:
					var tall := sf % Cfg.POST_EVERY == 0 or sf == length - 1
					var top := maxi(Cfg.POST_HEIGHT if tall else Cfg.RAIL_HEIGHT, 1)
					for y in range(deck, deck + top):
						_vox[Vector3i(vx, vz, y)] = OverworldVoxel.WOOD
		else:
			var ci := _idx(cells[i0 + sf / cv])
			var fh := (_h[ci] if ci >= 0 else wmax) + Cfg.STONE_RISE
			h[k0 + sf] = fh
			lock[k0 + sf] = 3
			if sf % Cfg.STONE_PITCH >= Cfg.STONE_SIZE:
				continue
			var q := sf / Cfg.STONE_PITCH
			var jit := _hash(q, c_first.x * 131 + c_first.y, key.x * 7 + key.y, Cfg.SALT) % 3 - 1
			var l0 := lat_cell * cv + cv / 2 - Cfg.STONE_SIZE / 2 + jit
			for o in Cfg.STONE_SIZE:
				var lv := l0 + o
				var vx := av if along_x else lv
				var vz := lv if along_x else av
				if not _wet(vx, vz):
					continue
				var wc := _idx(Vector2i(vx / cv + x0, vz / cv + z0))
				for y in range(_h[wc], _h[wc] + Cfg.STONE_RISE):
					_vox[Vector3i(vx, vz, y)] = OverworldVoxel.FORD
	for i in range(i0, i1 + 1):
		var ci2 := _idx(cells[i])
		_floor_of[cells[i]] = (deck if not ford else ((_h[ci2] if ci2 >= 0 else wmax) + Cfg.STONE_RISE))
		_deck_of[cells[i]] = rec_idx
	rec["h"] = h
	rec["lock"] = lock
	pathvox.profiles[key] = rec
	bridges.append({"from_id": key.x, "to_id": key.y, "road": ri, "class": cls, "ford": ford, "cells": run, "dir": d, "deck": deck if not ford else wmax + Cfg.STONE_RISE,
			"water": wmax, "span": span, "reused": false, "voxels": _vox.size() - before})
## Voxel column (vx, vz) is a water column of the island (a bridge is only built over water).
@warning_ignore("integer_division")
func _wet(vx: int, vz: int) -> bool:
	if vx < 0 or vz < 0:
		return false
	var ix := vx / cell_vox
	var iz := vz / cell_vox
	if ix >= nx or iz >= nz:
		return false
	var i := iz * nx + ix
	return _water[i] == 1 and _land[i] == 1
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
```

=== scripts/run/overworld_decor.gd ===
```gdscript
extends RefCounted
## Roads and decoration on the block terrain (overworld_terrain.gd): each road is a strip one cell wide and
## ROAD_HEIGHT high, built from merged box meshes along its corridor cells (one MeshInstance3D per road, surface 0
## = top with its own material so the view can recolour it, surface 1 = sides); props are voxel-style
## meshes from MapModels (data/run/map_models.gd), one MultiMeshInstance3D per kind: dense pines in forest,
## sparse trees in meadow, spires on massif summits and upper slopes (rock at or above Style.SPIRE_MIN_LEVEL), in
## clumps and never alone. Placed per cell by a seeded rng, random
## yaw in 90 degree steps, never within 1 cell of a corridor or a room.
## Landmarks: 3-4 big models (stones on a meadow hilltop, an arch on a forest edge, a tower on the ridge foot, a skull on
## rock near the boss end), one cell each, picked by score (see _pick_landmarks), in the child "Landmarks".
## Step 6c3: while the terrain carries a stamp plan (meta "stamp_plan") the old landmarks are not picked (StampCfg.DECOR_OLD_LANDMARKS) and every prop
## keeps one cell off the cells the plan touches (prefab voxels, skirts, connector paint, scenery ruins; StampCfg.DECOR_KEEP_OFF_STAMPS).
## Step 7b: when the terrain carries region data (island mode) and DressCfg.ENABLED, trees and props are placed by region with noise clumping
## (scripts/run/overworld_dressing.gd, data/run/overworld_dressing.gd) into the child "Dressing" (one MultiMeshInstance3D per species and chunk,
## meta "dressing_plan") and the old pines / trees / spires / micro props are not built. The old path below stays for terrain without regions.
## Micro props: 6-10 boulders and flower patches on meadow or forest, node "MicroProps" (see _micro_props).
## Where the river crosses a corridor (the terrain's meta "bridge_cells") the road strip is replaced by a plank
## bridge at normal road height: one MeshInstance3D per crossing in the child "Bridges". Props never stand on water.
## Coordinates match overworld_terrain.gd; the returned node's transform is identity.
const Layout = preload("res://scripts/run/overworld_layout.gd")
const Style = preload("res://data/run/overworld_style.gd")
const StampCfg = preload("res://data/run/overworld_stamp.gd")
const DressCfg = preload("res://data/run/overworld_dressing.gd")
const Dressing = preload("res://scripts/run/overworld_dressing.gd")
const MapModels = preload("res://data/run/map_models.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const SEED_SALT := 0xF0125
## Props (these belong in overworld_style.gd by the project rule; that file was not part of this step).
const PINE_DENSITY := 0.6      # chance per forest cell
const TREE_DENSITY := 0.04     # chance per meadow cell
const PROP_JITTER := 0.15      # +- offset of a prop inside its cell
const PROP_KINDS := ["pine", "tree", "spire"]
## Landmarks (these belong in overworld_style.gd by the project rule; that file is not part of this step).
const LANDMARK_SALT := 0x1A4D
const LANDMARK_KINDS := ["stones", "arch", "tower", "skull"]
const LANDMARK_MIN := 3
const LANDMARK_MAX := 4
const LANDMARK_CLEAR := 4.0      # at least this far from every room footprint cell, corridor cell and water cell
const LANDMARK_SPACING := 9.0    # at least this far from every other landmark
const LANDMARK_JITTER := 0.3     # random tie-break added to a score
## Micro props (these belong in overworld_style.gd by the project rule; that file is not part of this step).
const MICRO_SALT := 0x31C0
const MICRO_KINDS := ["boulder", "flowers"]
const MICRO_NAMES := {"boulder": "Boulders", "flowers": "Flowers"}
const MICRO_MIN := 6
const MICRO_MAX := 10
const MICRO_SPACING := 3.0       # at least this far from each other
const MICRO_JITTER := 0.15
const LANDMARK_D4: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
## Road strips: one cell wide, this high, light stone top and darker side (flat unshaded colours).
const ROAD_HEIGHT := 0.2
const PathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
const ROAD_TOP := Color("#c8c3b4")
const ROAD_SIDE := Color("#8a8678")
## Plank bridges (these belong in overworld_style.gd by the project rule; that file is not part of this step).
const PLANK_TOP := Color("#9a6b3c")
const PLANK_SIDE := Color("#5e4023")
const PLANKS_PER_CELL := 4
const PLANK_LENGTH := 0.2      # along the road; the gaps between planks share the rest of the cell evenly
## Ground height at Vector2(x, z): the top of the block under that point (river water: its own lower level, but a
## bridge cell reads as the road's ground level, so tokens cross on the planks). Reads the terrain's
## meta, so pass the node OverworldTerrain.build returned. Pass the result as terrain_height_fn.
static func height_fn_from_terrain(terrain: Node3D) -> Callable:
	if not terrain.has_meta("levels"):
		push_warning("OverworldDecor: terrain has no block levels, heights read as 0")
		return Callable()
	var sampler := _Sampler.new()
	if "biomes" in terrain:
		sampler.biomes = terrain.biomes
	if "water" in terrain:
		sampler.water = terrain.water
	if "ridge" in terrain:
		sampler.ridge = terrain.ridge
	if "land" in terrain:
		sampler.land = terrain.land
	if terrain.has_meta("path_plan"):
		sampler.path_cells = _path_cells(terrain.get_meta("path_plan"), int(terrain.get_meta("x0")), int(terrain.get_meta("z0")))
	if terrain.has_meta("stamp_plan") and terrain.get_meta("stamp_plan") != null:
		var plan: RefCounted = terrain.get_meta("stamp_plan")
		sampler.stamped = true
		sampler.stamp_all = _stamp_cells(plan, int(terrain.get_meta("x0")), int(terrain.get_meta("z0")))
		sampler.foot_cells = _foot_cells(plan, int(terrain.get_meta("x0")), int(terrain.get_meta("z0")))
		if StampCfg.DECOR_KEEP_OFF_STAMPS:
			sampler.stamp_cells = sampler.stamp_all
	# Step 7b: the grids the dressing reads (island mode only).
	var n_cells := int(terrain.get_meta("nx")) * int(terrain.get_meta("nz"))
	if "region_kinds" in terrain and terrain.region_kinds.size() == n_cells and "heights_vox" in terrain and terrain.heights_vox.size() == n_cells:
		sampler.region_kinds = terrain.region_kinds
		sampler.mesa_ids = terrain.mesa_ids
		sampler.heights_vox = terrain.heights_vox
		if "flat_wall" in terrain and terrain.flat_wall.size() == n_cells:
			sampler.flat_wall = terrain.flat_wall
		if "surface" in terrain and terrain.surface.size() == n_cells:
			sampler.surface = terrain.surface
		if "water_kind" in terrain and terrain.water_kind.size() == n_cells:
			sampler.water_kind = terrain.water_kind
	if terrain.has_meta("bridge_plan") and terrain.get_meta("bridge_plan") != null:
		var bp: RefCounted = terrain.get_meta("bridge_plan")
		sampler.bridge_all = bp.cells_of(false)
		sampler.bridge_all.merge(bp.cells_of(true))
	sampler.voxel_bridges = terrain.has_meta("bridge_plan")   # step 5c-1: bridges are voxels now, no plank boxes
	if terrain.has_meta("bridge_cells"):
		sampler.bridge = terrain.get_meta("bridge_cells")
		sampler.crossings = int(terrain.get_meta("river_crossings"))
		sampler.ground_level = int(terrain.get_meta("slab_level"))
	sampler.levels = terrain.get_meta("levels")
	sampler.x0 = int(terrain.get_meta("x0"))
	sampler.z0 = int(terrain.get_meta("z0"))
	sampler.nx = int(terrain.get_meta("nx"))
	sampler.nz = int(terrain.get_meta("nz"))
	# A Callable does not keep a RefCounted alive: the terrain node holds the sampler so the Callable stays valid.
	terrain.set_meta("height_sampler", sampler)
	return Callable(sampler, "sample")
## Step 5c-3: every cell a column of the voxel path plan touches (Vector2i -> true). Props keep out of these cells and one ring around them.
@warning_ignore("integer_division")
static func _path_cells(plan: RefCounted, x0: int, z0: int) -> Dictionary:
	var out := {}
	var cv: int = plan.cell_vox
	var stride: int = PathVoxScript.STRIDE
	var cols: PackedInt32Array = plan.cols
	for k in range(0, cols.size(), stride):
		out[Vector2i(cols[k] / cv + x0, cols[k + 1] / cv + z0)] = true
	return out
## Step 6c3: every cell the stamp plan touches (Vector2i -> true): prefab / skirt / ruin voxel columns, connector paint columns and the site
## footprints of the entries. Props keep one cell away from these.
@warning_ignore("integer_division")
static func _stamp_cells(plan: RefCounted, x0: int, z0: int) -> Dictionary:
	var out := {}
	var cv: int = plan.cell_vox
	var v: PackedInt32Array = plan.vox
	for k in range(0, v.size(), plan.STRIDE):
		out[Vector2i(v[k] / cv + x0, v[k + 1] / cv + z0)] = true
	var p: PackedInt32Array = plan.paint
	for k in range(0, p.size(), plan.PAINT_STRIDE):
		out[Vector2i(p[k] / cv + x0, p[k + 1] / cv + z0)] = true
	for id in plan.entries:
		var r: Rect2i = plan.entries[id].rect_vox
		for z in range(r.position.y / cv, (r.end.y - 1) / cv + 1):
			for x in range(r.position.x / cv, (r.end.x - 1) / cv + 1):
				out[Vector2i(x + x0, z + z0)] = true
	return out
## Step 7b: the site footprints of the stamp plan entries (Vector2i -> true).
@warning_ignore("integer_division")
static func _foot_cells(plan: RefCounted, x0: int, z0: int) -> Dictionary:
	var out := {}
	var cv: int = plan.cell_vox
	for id in plan.entries:
		var r: Rect2i = plan.entries[id].rect_vox
		for z in range(r.position.y / cv, (r.end.y - 1) / cv + 1):
			for x in range(r.position.x / cv, (r.end.x - 1) / cv + 1):
				out[Vector2i(x + x0, z + z0)] = true
	return out
class _Sampler extends RefCounted:
	var levels := PackedInt32Array()
	var biomes := PackedByteArray()   # Style.MEADOW / FOREST / ROCK per cell, same layout as levels
	var water := PackedByteArray()    # 1 = river cell, same layout as levels (empty: no river)
	var ridge := PackedByteArray()    # 1 = ridge cell, same layout as levels
	var land := PackedByteArray()    # 1 = land (has a block), same layout as levels (empty: every cell counts as land)
	var bridge := {}                  # Vector2i -> true: corridor cells under water
	var crossings := 0
	var path_cells := {}              # step 5c-3: cells touched by a voxel path column
	var stamped := false              # step 6c3: the terrain carries a stamp plan
	var stamp_cells := {}             # step 6c3: cells the stamp plan touches (Vector2i -> true)
	var stamp_all := {}               # step 7b: the same, whatever DECOR_KEEP_OFF_STAMPS says
	var foot_cells := {}              # step 7b: site footprints of the stamp plan entries
	var bridge_all := {}              # step 7b: bridge and ford cells of the bridge plan
	var region_kinds := PackedByteArray()   # step 7b: Style.REGION_* per cell (island mode)
	var mesa_ids := PackedByteArray()
	var heights_vox := PackedInt32Array()   # step 7b: exact top height in voxels per cell
	var flat_wall := PackedByteArray()
	var surface := PackedByteArray()        # step 7b: OverworldVoxel material of the top voxel per cell (WATER = pond / river)
	var water_kind := PackedByteArray()     # step 7b: 0 none, 1 river, 2 pond
	var voxel_bridges := false        # step 5c-1: the voxel terrain carries the bridges, _bridges() builds nothing
	var ground_level := 1             # level of the road ground, where bridges stand
	var x0 := 0
	var z0 := 0
	var nx := 1
	var nz := 1
	func sample(p: Vector2) -> float:
		var ix := clampi(roundi(p.x) - x0, 0, nx - 1)
		var iz := clampi(roundi(p.y) - z0, 0, nz - 1)
		var lv := levels[iz * nx + ix]
		if bridge.has(Vector2i(x0 + ix, z0 + iz)):
			lv = ground_level
		return -1.0 if lv < 0 else lv * Stage3D.STEP
	## true when grid index `i` is land (no land array: every cell is).
	func is_land_i(i: int) -> bool:
		return land.size() != nx * nz or land[i] == 1
	## true when the cell is inside the grid and land.
	func is_land(cell: Vector2i) -> bool:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
			return false
		return is_land_i(iz * nx + ix)
	func is_water(cell: Vector2i) -> bool:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if water.size() != nx * nz or ix < 0 or iz < 0 or ix >= nx or iz >= nz:
			return false
		return water[iz * nx + ix] == 1
## Node3D "OverworldDecor" with child "Roads" (one MeshInstance3D "road_<from>_<to>" per road, each with its
## own top material so the view can recolor it), "Bridges" (one MeshInstance3D per river crossing) and MultiMeshInstance3Ds "Pines", "Trees" and "Spires".
## `terrain_height_fn` takes a Vector2(x, z) and returns the ground height (see height_fn_from_terrain).
@warning_ignore("shadowed_global_identifier")
static func build(layout: Layout.OverworldLayout, terrain_height_fn: Callable, seed: int, style: Dictionary = {}) -> Node3D:
	var s: Dictionary = style if not style.is_empty() else Style.GRASSLAND
	var base := seed ^ SEED_SALT
	var root := Node3D.new()
	root.name = "OverworldDecor"
	# Roads.
	var roads := Node3D.new()
	roads.name = "Roads"
	root.add_child(roads)
	var taken := {}   # cell -> true: a cell shared by two roads is drawn by the first one only
	for road in layout.roads:
		roads.add_child(_road_mesh(road, layout, terrain_height_fn, taken))
	root.add_child(_bridges(layout, terrain_height_fn))
	var picks := _pick_landmarks(layout, terrain_height_fn, seed)
	root.add_child(_landmark_nodes(picks, terrain_height_fn, seed))
	var occupied := {}   # Vector2i -> true: cells holding a pine, tree or spire
	var dressing := _dressing(layout, terrain_height_fn, seed)
	if dressing != null:
		root.add_child(dressing)
	else:
		for mmi in _props(layout, terrain_height_fn, seed, picks, occupied):
			root.add_child(mmi)
		root.add_child(_micro_props(layout, terrain_height_fn, seed, picks, occupied))
	return root
# --- step 7b: dressing -------------------------------------------------------------------------------
## Node3D "Dressing" with one MultiMeshInstance3D per species and chunk ("<species>_<cx>_<cz>"), meta "dressing_plan" (OverworldDressing.Plan).
## null when the dressing is off or the terrain has no region data (the caller then builds the old props). Prints the instance counts and the
## draw calls (species x chunks). Props stand on heights_vox * VOXEL_SIZE.
@warning_ignore("shadowed_global_identifier")
@warning_ignore("integer_division")
static func _dressing(layout: Layout.OverworldLayout, height_fn: Callable, seed: int) -> Node3D:
	if not DressCfg.ENABLED:
		return null
	var sm := height_fn.get_object() as _Sampler if height_fn.is_valid() else null
	if sm == null or sm.region_kinds.size() != sm.nx * sm.nz or sm.heights_vox.size() != sm.nx * sm.nz:
		return null
	var inp := Dressing.Inputs.new()
	inp.rseed = seed ^ SEED_SALT
	inp.nx = sm.nx
	inp.nz = sm.nz
	inp.x0 = sm.x0
	inp.z0 = sm.z0
	inp.land = sm.land if sm.land.size() == sm.nx * sm.nz else PackedByteArray()
	if inp.land.is_empty():
		inp.land.resize(sm.nx * sm.nz)
		inp.land.fill(1)
	# Water = river cells, pond cells and any cell whose top voxel is water.
	var n_cells := sm.nx * sm.nz
	inp.water = sm.water.duplicate() if sm.water.size() == n_cells else PackedByteArray()
	if inp.water.is_empty():
		inp.water.resize(n_cells)
	for i in n_cells:
		if (sm.water_kind.size() == n_cells and sm.water_kind[i] != 0) or (sm.surface.size() == n_cells and sm.surface[i] == OverworldVoxel.WATER):
			inp.water[i] = 1
	inp.region_kinds = sm.region_kinds
	inp.mesa_ids = sm.mesa_ids
	inp.heights_vox = sm.heights_vox
	inp.flat_wall = sm.flat_wall
	inp.path_cells = sm.path_cells.duplicate()
	for road in layout.roads:
		if sm.path_cells.is_empty():   # no voxel path plan: the old corridor cells stand in
			for c: Vector2i in road["cells"]:
				inp.path_cells[c] = true
	inp.bridge_cells = sm.bridge_all.duplicate()
	for c in sm.bridge:
		inp.bridge_cells[c] = true
	inp.foot_cells = sm.foot_cells.duplicate()
	for id in layout.rooms:
		var fp: Rect2i = layout.rooms[id]
		for x in range(fp.position.x, fp.end.x):
			for z in range(fp.position.y, fp.end.y):
				inp.foot_cells[Vector2i(x, z)] = true
	inp.stamp_cells = sm.stamp_all
	var plan := Dressing.build(inp)
	var root := Node3D.new()
	root.name = "Dressing"
	root.set_meta("dressing_plan", plan)
	for sp in DressCfg.SPECIES:
		if not plan.chunks.has(sp):
			continue
		var mesh := MapModels.make(DressCfg.MODEL_OF[sp])
		if mesh == null:
			continue
		var by_chunk: Dictionary = plan.chunks[sp]
		var keys: Array = by_chunk.keys()
		keys.sort()
		for key in keys:
			var data: PackedFloat32Array = by_chunk[key]
			var count := data.size() / Dressing.STRIDE
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = count
			for k in count:
				var o := k * Dressing.STRIDE
				var sc := data[o + 4]
				var basis := Basis(Vector3.UP, data[o + 3]).scaled(Vector3(sc, sc, sc))
				mm.set_instance_transform(k, Transform3D(basis, Vector3(data[o], data[o + 1], data[o + 2])))
			var mmi := MultiMeshInstance3D.new()
			var ch := Dressing.chunk_of(int(key))
			mmi.name = "%s_%d_%d" % [sp, ch.x, ch.y]
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(mmi)
	for line in plan.explain():
		print(line)
	return root
# --- roads -------------------------------------------------------------------------------
## One MeshInstance3D per road: the corridor cells (door to door) merged into straight runs, one box per run.
## Cells inside the two end rooms' footprints are left to the room slabs, cells already drawn by an earlier
## road and river cells are skipped (a bridge spans those). A run also ends where the ground height changes, so every box stands on
## the ground. Surface 0 is the top (own material), surface 1 the sides.
static func _road_mesh(road: Dictionary, layout: Layout.OverworldLayout, height_fn: Callable, taken: Dictionary) -> MeshInstance3D:
	var from_rect: Rect2i = layout.rooms.get(road["from_id"], Rect2i())
	var to_rect: Rect2i = layout.rooms.get(road["to_id"], Rect2i())
	var cells: Array[Vector2i] = []
	var ys: Array[float] = []
	for cell: Vector2i in road["cells"]:
		if from_rect.has_point(cell) or to_rect.has_point(cell) or taken.has(cell):
			continue
		if _water_at(height_fn, cell):
			continue   # river: the bridge (see _bridges) carries the road across
		var y: float = (height_fn.call(Vector2(cell)) if height_fn.is_valid() else 0.0)
		if y < 0.0:
			continue
		taken[cell] = true
		cells.append(cell)
		ys.append(y)
	var b := new_boxes()
	var any := false
	var i := 0
	while i < cells.size():
		var j := i
		if i + 1 < cells.size() and (cells[i + 1] - cells[i]).abs() in [Vector2i(1, 0), Vector2i(0, 1)]:
			var dir := cells[i + 1] - cells[i]
			while j + 1 < cells.size() and cells[j + 1] - cells[j] == dir and is_equal_approx(ys[j + 1], ys[i]):
				j += 1
		var lo := Vector3(minf(cells[i].x, cells[j].x) - 0.5, ys[i], minf(cells[i].y, cells[j].y) - 0.5)
		var hi := Vector3(maxf(cells[i].x, cells[j].x) + 0.5, ys[i] + ROAD_HEIGHT, maxf(cells[i].y, cells[j].y) + 0.5)
		add_box(b, lo, hi)
		any = true
		i = j + 1
	var mi := MeshInstance3D.new()
	mi.name = "road_%d_%d" % [road["from_id"], road["to_id"]]
	mi.mesh = commit_boxes(b, _flat_material(ROAD_TOP), _flat_material(ROAD_SIDE)) if any else ArrayMesh.new()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
# --- bridges -----------------------------------------------------------------------------
static func _water_at(height_fn: Callable, cell: Vector2i) -> bool:
	var sm := height_fn.get_object() as _Sampler if height_fn.is_valid() else null
	return sm != null and sm.is_water(cell)
## Node3D "Bridges": one MeshInstance3D "bridge_<n>" per river crossing (4-way connected group of corridor cells
## under water). Each cell carries PLANKS_PER_CELL planks across the road, deck top at the road strip's top
## (ground level + ROAD_HEIGHT), so the road reads as unbroken. Prints the crossing and bridge counts.
static func _bridges(layout: Layout.OverworldLayout, height_fn: Callable) -> Node3D:
	var node := Node3D.new()
	node.name = "Bridges"
	var sm := height_fn.get_object() as _Sampler if height_fn.is_valid() else null
	if sm != null and sm.voxel_bridges:
		return node
	if sm == null or sm.bridge.is_empty():
		print("river: crossings %d, bridges 0" % (sm.crossings if sm != null else 0))
		return node
	# Road direction at each bridge cell (neighbours along the road; the larger axis wins at a corner).
	var along := {}   # Vector2i -> true when the road runs along X at that cell
	for road in layout.roads:
		var cells: Array = road["cells"]
		for i in cells.size():
			var c: Vector2i = cells[i]
			if not sm.bridge.has(c) or along.has(c):
				continue
			var a: Vector2i = cells[maxi(i - 1, 0)]
			var b: Vector2i = cells[mini(i + 1, cells.size() - 1)]
			var d := b - a
			along[c] = absi(d.x) >= absi(d.y)
	# Group the bridge cells.
	var seen := {}
	var base := float(sm.ground_level) * Stage3D.STEP
	var count := 0
	var off_land := 0   # bridge cells on non-land cells that were skipped (a bridge is only ever built over land cells)
	for start: Vector2i in sm.bridge:
		if seen.has(start):
			continue
		var group: Array[Vector2i] = []
		var stack: Array[Vector2i] = [start]
		seen[start] = true
		while not stack.is_empty():
			var cur: Vector2i = stack.pop_back()
			group.append(cur)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nb: Vector2i = cur + d
				if sm.bridge.has(nb) and not seen.has(nb):
					seen[nb] = true
					stack.append(nb)
		var b := new_boxes()
		var gap := (1.0 - PLANKS_PER_CELL * PLANK_LENGTH) / (PLANKS_PER_CELL + 1)
		var any_land := false
		for c in group:
			if not sm.is_land(c):
				off_land += 1
				continue   # never a plank over the background
			any_land = true
			var x_run: bool = along.get(c, true)
			for k in PLANKS_PER_CELL:
				var t0 := -0.5 + gap + k * (PLANK_LENGTH + gap)
				var lo := Vector3(c.x - 0.5, base, c.y - 0.5)
				var hi := Vector3(c.x + 0.5, base + ROAD_HEIGHT, c.y + 0.5)
				if x_run:
					lo.x = c.x + t0
					hi.x = c.x + t0 + PLANK_LENGTH
				else:
					lo.z = c.y + t0
					hi.z = c.y + t0 + PLANK_LENGTH
				add_box(b, lo, hi)
		if not any_land:
			continue
		var mi := MeshInstance3D.new()
		mi.name = "bridge_%d" % count
		mi.mesh = commit_boxes(b, _flat_material(PLANK_TOP), _flat_material(PLANK_SIDE))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
		count += 1
	print("river: crossings %d, bridges %d" % [sm.crossings, count])
	print("bridge cells on non-land cells: %d" % off_land)
	return node
static func _flat_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.disable_receive_shadows = true
	return mat
# --- boxes (also used by run_map_view.gd for the room slabs) -----------------------------------
## Two SurfaceTools [tops, sides] to fill with add_box and turn into a mesh with commit_boxes.
static func new_boxes() -> Array[SurfaceTool]:
	var tops := SurfaceTool.new()
	tops.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := SurfaceTool.new()
	sides.begin(Mesh.PRIMITIVE_TRIANGLES)
	return [tops, sides]
## Adds the axis-aligned box lo..hi: its top to surface 0, its four sides to surface 1 (the bottom is never seen).
static func add_box(b: Array[SurfaceTool], lo: Vector3, hi: Vector3) -> void:
	var top: SurfaceTool = b[0]
	var side: SurfaceTool = b[1]
	_quad(top, Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(lo.x, hi.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3.UP)
	_quad(side, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3.FORWARD)
	_quad(side, Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3.BACK)
	_quad(side, Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, hi.y, hi.z), Vector3.LEFT)
	_quad(side, Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z), Vector3.RIGHT)
## Surface 0 = tops with top_mat, surface 1 = sides with side_mat. Call only after at least one add_box.
static func commit_boxes(b: Array[SurfaceTool], top_mat: Material, side_mat: Material) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	b[0].commit(mesh)
	b[1].commit(mesh)
	mesh.surface_set_material(0, top_mat)
	mesh.surface_set_material(1, side_mat)
	return mesh
## A quad a, b, c, d (a b / c d rows) facing `outward`.
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward: Vector3) -> void:
	_tri(st, a, b, c, outward, Color.WHITE)
	_tri(st, b, d, c, outward, Color.WHITE)
# --- landmarks ---------------------------------------------------------------------------
## Picks 3-4 landmarks: [{kind, cell: Vector2i, biome: int}], printed one per line. The kinds are tried in a seeded
## order and every kind is used at most once; a kind with no qualifying cell is skipped for the next one, so there
## are fewer than LANDMARK_MIN only when too few cells qualify. A cell qualifies when it is at least
## LANDMARK_CLEAR from every room footprint cell, corridor cell and water cell, at least LANDMARK_SPACING from the
## landmarks already placed, and not on the slab's outer ring; the best score of the kind wins (see _landmark_score).
@warning_ignore("shadowed_global_identifier")
static func _pick_landmarks(layout: Layout.OverworldLayout, height_fn: Callable, seed: int) -> Array[Dictionary]:
	var picks: Array[Dictionary] = []
	var sm := height_fn.get_object() as _Sampler if height_fn.is_valid() else null
	if sm == null or sm.biomes.size() != sm.nx * sm.nz or sm.ridge.size() != sm.nx * sm.nz or sm.water.size() != sm.nx * sm.nz:
		push_warning("OverworldDecor: no terrain lookups, no landmarks")
		return picks
	if sm.stamped and not StampCfg.DECOR_OLD_LANDMARKS:
		print("landmarks: none, the stamped prefabs and ruins replace them")
		return picks
	var nx := sm.nx
	var nz := sm.nz
	# Cells too close to a room, corridor or water.
	var near := PackedByteArray()
	near.resize(nx * nz)
	for id in layout.rooms:
		var fp: Rect2i = layout.rooms[id]
		for x in range(fp.position.x, fp.end.x):
			for z in range(fp.position.y, fp.end.y):
				_mark_near(near, sm, Vector2i(x, z))
	for road in layout.roads:
		for c: Vector2i in road["cells"]:
			_mark_near(near, sm, c)
	for i in nx * nz:
		if sm.water.size() == nx * nz and sm.water[i] == 1:
			_mark_near(near, sm, Vector2i(sm.x0 + i % nx, sm.z0 + i / nx))
	# The boss end: the room furthest along X.
	var boss := Vector2(-INF, 0.0)
	for id in layout.node_pos:
		var pos: Vector2 = layout.node_pos[id]
		if pos.x > boss.x:
			boss = pos
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ SEED_SALT ^ LANDMARK_SALT
	var want := rng.randi_range(LANDMARK_MIN, LANDMARK_MAX)
	var order: Array = LANDMARK_KINDS.duplicate()
	for k in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, k)
		var tmp = order[k]
		order[k] = order[j]
		order[j] = tmp
	for kind: String in order:
		if picks.size() >= want:
			break
		var best := -INF
		var best_i := -1
		for iz in range(1, nz - 1):
			for ix in range(1, nx - 1):
				var i := iz * nx + ix
				if near[i] == 1 or not sm.is_land_i(i):
					continue
				var cell := Vector2i(sm.x0 + ix, sm.z0 + iz)
				var far := true
				for p in picks:
					if Vector2(cell).distance_to(Vector2(p["cell"])) < LANDMARK_SPACING:
						far = false
						break
				if not far:
					continue
				var sc := _landmark_score(kind, sm, ix, iz, boss)
				if sc == -INF:
					continue
				sc += rng.randf() * LANDMARK_JITTER
				if sc > best:
					best = sc
					best_i = i
		if best_i < 0:
			continue
		picks.append({"kind": kind, "cell": Vector2i(sm.x0 + best_i % nx, sm.z0 + best_i / nx), "biome": sm.biomes[best_i]})
	var lm_off := 0
	for p in picks:
		if not sm.is_land(p["cell"]):
			lm_off += 1
	print("landmarks on non-land cells: %d" % lm_off)
	for p in picks:
		var c: Vector2i = p["cell"]
		print("landmark: %s, biome %s, cell (%d, %d)" % [p["kind"], Style.BIOME_NAMES[p["biome"]], c.x, c.y])
	if picks.is_empty():
		print("landmarks: none qualify")
	return picks
## Marks every cell closer than LANDMARK_CLEAR to `cell` in `near` (grid layout of the sampler).
static func _mark_near(near: PackedByteArray, sm: _Sampler, cell: Vector2i) -> void:
	var r := int(ceilf(LANDMARK_CLEAR))
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if Vector2(dx, dz).length() >= LANDMARK_CLEAR:
				continue
			var ix := cell.x + dx - sm.x0
			var iz := cell.y + dz - sm.z0
			if ix >= 0 and iz >= 0 and ix < sm.nx and iz < sm.nz:
				near[iz * sm.nx + ix] = 1
## Score of grid cell (ix, iz) for a landmark `kind`, or -INF when it cannot hold that kind. The cell is never on
## the slab's outer ring. Slope = the largest level difference to the 4 neighbours; every kind prefers gentle slopes.
## - stones: meadow, above the base level, no higher cell within 2 (a hilltop); higher is better.
## - arch: forest with meadow beside it (a forest edge); best with 3 of its 8 neighbours meadow (a straight edge).
## - tower: rock with a non-rock neighbour (a rock edge); a ridge cell counts as ridge foot (+4), lower is better.
## - skull: rock; the closer to the boss room the better.
static func _landmark_score(kind: String, sm: _Sampler, ix: int, iz: int, boss: Vector2) -> float:
	var nx := sm.nx
	var i := iz * nx + ix
	var lv := sm.levels[i]
	var biome := sm.biomes[i]
	var slope := 0
	for d in LANDMARK_D4:
		slope = maxi(slope, absi(lv - sm.levels[(iz + d.y) * nx + ix + d.x]))
	match kind:
		"stones":
			if biome != Style.MEADOW or lv <= sm.ground_level:
				return -INF
			var lower := 0
			for dz in range(-2, 3):
				for dx in range(-2, 3):
					var jx := ix + dx
					var jz := iz + dz
					if jx < 0 or jz < 0 or jx >= nx or jz >= sm.nz:
						continue
					var other := sm.levels[jz * nx + jx]
					if other > lv:
						return -INF
					if other < lv:
						lower += 1
			return lv * 3.0 + lower * 0.1 - slope * 2.0
		"arch":
			if biome != Style.FOREST:
				return -INF
			var meadow := 0
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					var j := (iz + dz) * nx + ix + dx
					if (dx != 0 or dz != 0) and sm.biomes[j] == Style.MEADOW and sm.water[j] == 0:
						meadow += 1
			if meadow == 0:
				return -INF
			return 5.0 - absf(meadow - 3.0) - slope * 2.0
		"tower":
			if biome != Style.ROCK:
				return -INF
			var edge := false
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					if sm.biomes[(iz + dz) * nx + ix + dx] != Style.ROCK:
						edge = true
			if not edge:
				return -INF
			return (4.0 if sm.ridge[i] == 1 else 0.0) - lv * 0.5 - slope * 1.5
		"skull":
			if biome != Style.ROCK:
				return -INF
			return -Vector2(sm.x0 + ix, sm.z0 + iz).distance_to(boss) * 0.3 - slope * 1.5 - lv * 0.2
	return -INF
## Node3D "Landmarks": one MeshInstance3D per pick, named after its kind, standing on the block's top with a
## random yaw in 90 degree steps.
@warning_ignore("shadowed_global_identifier")
static func _landmark_nodes(picks: Array[Dictionary], height_fn: Callable, seed: int) -> Node3D:
	var node := Node3D.new()
	node.name = "Landmarks"
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ SEED_SALT ^ LANDMARK_SALT ^ 0x55
	for p in picks:
		var mesh := MapModels.make(p["kind"])
		var yaw := rng.randi_range(0, 3) * PI * 0.5
		if mesh == null:
			continue
		var cell: Vector2i = p["cell"]
		var mi := MeshInstance3D.new()
		mi.name = p["kind"]
		mi.mesh = mesh
		mi.position = Vector3(cell.x, float(height_fn.call(Vector2(cell))), cell.y)
		mi.rotation.y = yaw
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)
	return node
# --- micro props -------------------------------------------------------------------------
## Node3D "MicroProps" with a MultiMeshInstance3D "Boulders" and one "Flowers" (when used). MICRO_MIN..MICRO_MAX
## props, kinds alternating from a random start; flowers on meadow, boulders on meadow or forest. A cell qualifies
## when it is at least 2 cells from every corridor cell, room footprint cell, water cell and landmark, holds no
## pine / tree / spire (`occupied`), is not on the slab's outer ring and is MICRO_SPACING from the micro props
## already placed; fewer are placed when the cells run out. Prints the count.
@warning_ignore("shadowed_global_identifier")
static func _micro_props(layout: Layout.OverworldLayout, height_fn: Callable, seed: int, picks: Array[Dictionary],
		occupied: Dictionary) -> Node3D:
	var node := Node3D.new()
	node.name = "MicroProps"
	var sm := height_fn.get_object() as _Sampler if height_fn.is_valid() else null
	if sm == null or sm.biomes.size() != sm.nx * sm.nz or sm.water.size() != sm.nx * sm.nz:
		push_warning("OverworldDecor: no terrain lookups, no micro props")
		return node
	var flat := {}   # Vector2i -> true: every room footprint cell and corridor cell
	for id in layout.rooms:
		var fp: Rect2i = layout.rooms[id]
		for x in range(fp.position.x, fp.end.x):
			for z in range(fp.position.y, fp.end.y):
				flat[Vector2i(x, z)] = true
	for road in layout.roads:
		for c: Vector2i in road["cells"]:
			flat[c] = true
	for c: Vector2i in sm.path_cells:
		flat[c] = true
	for c: Vector2i in sm.stamp_cells:
		flat[c] = true
	var landmark_cells := {}
	for p in picks:
		landmark_cells[p["cell"]] = true
	var cands: Array[Vector2i] = []
	for iz in range(1, sm.nz - 1):
		for ix in range(1, sm.nx - 1):
			if not sm.is_land_i(iz * sm.nx + ix):
				continue
			var biome := sm.biomes[iz * sm.nx + ix]
			if biome != Style.MEADOW and biome != Style.FOREST:
				continue
			var cell := Vector2i(sm.x0 + ix, sm.z0 + iz)
			if occupied.has(cell) or _near(flat, cell, 1) or _near(landmark_cells, cell, 1):
				continue
			var wet := false
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					wet = wet or sm.is_water(Vector2i(cell.x + dx, cell.y + dz))
			if not wet:
				cands.append(cell)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ SEED_SALT ^ MICRO_SALT
	var want := rng.randi_range(MICRO_MIN, MICRO_MAX)
	var kind_at := rng.randi_range(0, 1)
	var places := {"boulder": [], "flowers": []}
	var yaws := {"boulder": [], "flowers": []}
	var chosen: Array[Vector2i] = []
	var k := 0
	while chosen.size() < want and not cands.is_empty():
		var kind: String = MICRO_KINDS[(kind_at + k) % MICRO_KINDS.size()]
		k += 1
		var pool: Array[Vector2i] = []
		for c in cands:
			if kind == "boulder" or sm.biomes[(c.y - sm.z0) * sm.nx + c.x - sm.x0] == Style.MEADOW:
				pool.append(c)
		if pool.is_empty():
			if k > 2 * MICRO_KINDS.size():
				break   # neither kind fits any cell left
			continue
		var cell := pool[rng.randi_range(0, pool.size() - 1)]
		var jx := rng.randf_range(-MICRO_JITTER, MICRO_JITTER)
		var jz := rng.randf_range(-MICRO_JITTER, MICRO_JITTER)
		var yaw := rng.randi_range(0, 3) * PI * 0.5
		chosen.append(cell)
		var keep: Array[Vector2i] = []
		for c in cands:
			if Vector2(c).distance_to(Vector2(cell)) >= MICRO_SPACING:
				keep.append(c)
		cands = keep
		places[kind].append(Vector3(cell.x + jx, float(height_fn.call(Vector2(cell))), cell.y + jz))
		yaws[kind].append(yaw)
	var counts := PackedStringArray()
	for kind: String in MICRO_KINDS:
		var list: Array = places[kind]
		counts.append("%s %d" % [kind, list.size()])
		var mesh := MapModels.make(kind)
		if mesh == null or list.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaws[kind][i]), list[i]))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = MICRO_NAMES[kind]
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mmi)
	print("micro props: %d (%s)" % [chosen.size(), ", ".join(counts)])
	var micro_off := 0
	for c in chosen:
		if not sm.is_land(c):
			micro_off += 1
	print("micro props on non-land cells: %d" % micro_off)
	return node
# --- props -------------------------------------------------------------------------------
## One MultiMeshInstance3D per kind in PROP_KINDS ("Pines", "Trees", "Spires"). Cells are visited in order and
## each rolls its biome's density: pine on forest, tree on meadow (not next to another tree), spire on
## rock at summit and upper-slope level (Style.SPIRE_*): density follows a clump noise, a spire is never next to another
## one, and a spire with no other spire within Style.SPIRE_LONE_RADIUS cells is dropped. A cell within 1 cell (8 neighbours) of a corridor cell or
## room footprint, on river water, within 1 cell of a landmark, or on the slab's outer ring, stays empty. Needs the height fn of height_fn_from_terrain
## (it carries the biomes); without it there are no props. Prints the instance count per kind.
@warning_ignore("shadowed_global_identifier")
static func _props(layout: Layout.OverworldLayout, height_fn: Callable, seed: int, picks: Array[Dictionary] = [],
		occupied: Dictionary = {}) -> Array[MultiMeshInstance3D]:
	var out: Array[MultiMeshInstance3D] = []
	var sm := height_fn.get_object() as _Sampler if height_fn.is_valid() else null
	if sm == null or sm.biomes.size() != sm.nx * sm.nz:
		push_warning("OverworldDecor: no terrain biomes, no props")
		return out
	var flat := {}   # Vector2i -> true: every room footprint cell and corridor cell
	for id in layout.rooms:
		var fp: Rect2i = layout.rooms[id]
		for x in range(fp.position.x, fp.end.x):
			for z in range(fp.position.y, fp.end.y):
				flat[Vector2i(x, z)] = true
	for road in layout.roads:
		for c: Vector2i in road["cells"]:
			flat[c] = true
	for c: Vector2i in sm.path_cells:
		flat[c] = true
	for c: Vector2i in sm.stamp_cells:
		flat[c] = true
	var spire_noise := FastNoiseLite.new()
	spire_noise.seed = seed ^ Style.NOISE_SALT ^ 0x5B17E
	spire_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	spire_noise.frequency = Style.SPIRE_CLUMP_FREQ
	var spire_cells: Array[Vector2i] = []   # cells holding a spire, in the order of places["spire"]
	var landmark_cells := {}   # Vector2i -> true: a landmark's cell; props keep 1 cell away from it
	for p in picks:
		landmark_cells[p["cell"]] = true
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ Style.NOISE_SALT
	var places := {"pine": [], "tree": [], "spire": []}   # kind -> [Vector3(x, y, z) + yaw in a parallel array]
	var yaws := {"pine": [], "tree": [], "spire": []}
	var taken := {}   # Vector2i -> true: cells holding a tree or spire (they keep one cell apart)
	for iz in range(1, sm.nz - 1):
		for ix in range(1, sm.nx - 1):
			var i := iz * sm.nx + ix
			if not sm.is_land_i(i):
				continue   # no block here: no prop
			var biome := sm.biomes[i]
			var kind := ""
			var chance := 0.0
			if biome == Style.FOREST:
				kind = "pine"
				chance = PINE_DENSITY
			elif biome == Style.MEADOW:
				kind = "tree"
				chance = TREE_DENSITY
			elif biome == Style.ROCK and sm.levels[i] >= Style.SPIRE_MIN_LEVEL:
				kind = "spire"
				var clump := smoothstep(Style.SPIRE_CLUMP_FROM, Style.SPIRE_CLUMP_TO,
						spire_noise.get_noise_2d(sm.x0 + ix, sm.z0 + iz) * 0.5 + 0.5)
				chance = Style.SPIRE_DENSITY * clump
			if kind == "":
				continue
			var cell := Vector2i(sm.x0 + ix, sm.z0 + iz)
			# The rng is drawn for every candidate cell, so a change elsewhere does not reshuffle the rest.
			var roll := rng.randf()
			var jx := rng.randf_range(-PROP_JITTER, PROP_JITTER)
			var jz := rng.randf_range(-PROP_JITTER, PROP_JITTER)
			var yaw := rng.randi_range(0, 3) * PI * 0.5
			if roll >= chance or _near(flat, cell, 1) or sm.is_water(cell) or _near(landmark_cells, cell, 1):
				continue
			if kind != "pine" and _near(taken, cell, 1):
				continue
			if kind != "pine":
				taken[cell] = true
			occupied[cell] = true
			places[kind].append(Vector3(cell.x + jx, sm.levels[i] * Stage3D.STEP, cell.y + jz))
			yaws[kind].append(yaw)
			if kind == "spire":
				spire_cells.append(cell)
	# Spires come in clusters: drop every spire with no other spire within SPIRE_LONE_RADIUS cells.
	var spire_set := {}
	for c in spire_cells:
		spire_set[c] = true
	var kept_places: Array = []
	var kept_yaws: Array = []
	for k in spire_cells.size():
		var c := spire_cells[k]
		var has_mate := false
		for dx in range(-Style.SPIRE_LONE_RADIUS, Style.SPIRE_LONE_RADIUS + 1):
			for dz in range(-Style.SPIRE_LONE_RADIUS, Style.SPIRE_LONE_RADIUS + 1):
				if (dx != 0 or dz != 0) and spire_set.has(Vector2i(c.x + dx, c.y + dz)):
					has_mate = true
		if has_mate:
			kept_places.append(places["spire"][k])
			kept_yaws.append(yaws["spire"][k])
		else:
			occupied.erase(c)
			taken.erase(c)
	places["spire"] = kept_places
	yaws["spire"] = kept_yaws
	var counts := PackedStringArray()
	for kind: String in PROP_KINDS:
		var mesh := MapModels.make(kind)
		var list: Array = places[kind]
		counts.append("%s %d" % [kind, list.size()])
		if mesh == null or list.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for k in list.size():
			mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, yaws[kind][k]), list[k]))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = kind.capitalize() + "s"
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		out.append(mmi)
	print("props: ", ", ".join(counts))
	var props_off := 0
	for kind: String in PROP_KINDS:
		for pos: Vector3 in places[kind]:
			if not sm.is_land(Vector2i(roundi(pos.x), roundi(pos.z))):
				props_off += 1
	print("props (pines, trees, spires) on non-land cells: %d" % props_off)
	return out
## true when `cell` or one of its 8 neighbours (out to `r` cells) is a key of `cells`.
static func _near(cells: Dictionary, cell: Vector2i, r: int) -> bool:
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			if cells.has(Vector2i(cell.x + dx, cell.y + dz)):
				return true
	return false
## One flat triangle. `outward` is a direction the front face must look towards; the winding is
## flipped if needed (Godot front faces are clockwise).
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3, col: Color) -> void:
	var n := (c - a).cross(b - a)
	if n.dot(outward) < 0.0:
		var t := b
		b = c
		c = t
		n = -n
	n = n.normalized()
	for v in [a, b, c]:
		st.set_normal(n)
		st.set_color(col)
		st.add_vertex(v)
```

=== scripts/run/overworld_dressing.gd ===
```gdscript
extends RefCounted
## Step 7b: placement of trees and props by region with noise clumping. Pure logic (RefCounted), no nodes, no class_name (use preload / load).
## Tunables: data/run/overworld_dressing.gd. Applied by scripts/run/overworld_decor.gd (_dressing), drawn as MultiMeshInstance3D per species and chunk.
## Deterministic: seeded FastNoiseLite, a hash roll per cell and sorted candidate lists; no global random numbers.
##
## Input (Inputs): the grids of the terrain node (land, water, region_kinds, mesa_ids, heights_vox, flat_wall) and four sets of cells (Vector2i -> true):
## path columns (stairs and tunnel mouths included), bridge / ford cells, site footprints, other stamped columns.
## Output (Plan): per species and chunk a PackedFloat32Array of (x, y, z, yaw, scale) quintuples, y = ground height (heights_vox * VOXEL_SIZE).
## One prop per cell at most.
##
## Group of a cell: GROUP_MESA when it has a mesa id, else its region kind. Per group (see PROFILES):
##   1. exclusion mask `block` (reason per cell): water, path +PATH_RING, bridge +BRIDGE_RING, footprint +FOOT_RING, stamp +STAMP_RING, steep
##      (foot of a cliff, retaining wall), outer ring of the grid. Lips (a lower land neighbour) are flagged: only LIP_SPECIES stand there.
##   2. clearings: the lowest clearing noise cells of the group (share `clear`), plus round camps in DEEP_FOREST.
##   3. trees: the free cells with the best clump score (clump noise + bank / lip bonus + a small roll), exactly round(cover * dry cells) of them
##      (fewer when the group has fewer free cells). Species from a rank-uniform smooth noise mixed with a roll, so clumps share a species and
##      borders mix; a tree never takes the species AND scale tier of its west or north neighbour.
##   4. village fields (rows of flowers), standing stones, camp boulder rings, lanterns just outside the footprint ring.
##   5. understory per free cell: boulder, mushroom (next to a tree), bush, flowers (clumped).
const Cfg = preload("res://data/run/overworld_dressing.gd")
const Style = preload("res://data/run/overworld_style.gd")
const REASON_NONE := 0
const REASON_WATER := 1
const REASON_PATH := 2
const REASON_BRIDGE := 3
const REASON_FOOT := 4
const REASON_STAMP := 5
const REASON_STEEP := 6
const REASON_EDGE := 7
const REASON_NAMES: Array[String] = ["free", "water", "path", "bridge", "footprint", "stamp", "steep", "edge"]
const STRIDE := 5
const D4: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
class Inputs extends RefCounted:
	var rseed := 0
	var nx := 0
	var nz := 0
	var x0 := 0
	var z0 := 0
	var land := PackedByteArray()
	var water := PackedByteArray()          # 1 = river / pond cell (may be empty: no water)
	var region_kinds := PackedByteArray()   # Style.REGION_* per cell, 255 off land
	var mesa_ids := PackedByteArray()       # 0 = no mesa
	var heights_vox := PackedInt32Array()   # top height in voxels per cell
	var flat_wall := PackedByteArray()      # 1 = cell cut by a retaining wall (may be empty)
	var path_cells := {}                    # Vector2i -> true
	var bridge_cells := {}                  # Vector2i -> true
	var foot_cells := {}                    # Vector2i -> true
	var stamp_cells := {}                   # Vector2i -> true
	func valid() -> bool:
		var n := nx * nz
		return n > 0 and land.size() == n and region_kinds.size() == n and mesa_ids.size() == n and heights_vox.size() == n
class Plan extends RefCounted:
	var nx := 0
	var nz := 0
	var x0 := 0
	var z0 := 0
	var block := PackedByteArray()     # REASON_* per cell, 0 = free
	var lip := PackedByteArray()       # 1 = lip cell
	var clear := PackedByteArray()     # 1 = clearing / camp cell
	var group := PackedByteArray()     # group id per cell, 255 = none
	var heights := PackedInt32Array()  # heights_vox of the input (the debug view draws on it)
	var by_cell := {}                  # Vector2i -> species
	var chunks := {}                   # species -> {chunk key -> PackedFloat32Array of STRIDE floats per prop}
	var counts := {}                   # species -> instances
	var stats := {}                    # group id -> {cells, dry, trees, free, cover}
	var camps: Array[Vector2i] = []
	var build_ms := 0.0
	func total() -> int:
		var t := 0
		for sp in counts:
			t += int(counts[sp])
		return t
	## Draw calls the plan costs: one per species and chunk.
	func draw_calls() -> int:
		var t := 0
		for sp in chunks:
			t += (chunks[sp] as Dictionary).size()
		return t
	func trees() -> int:
		return int(counts.get("round", 0)) + int(counts.get("pine", 0)) + int(counts.get("blossom", 0))
	func content_hash() -> int:
		var h := hash([nx, nz, x0, z0])
		for sp in Cfg.SPECIES:
			if not chunks.has(sp):
				continue
			var by_chunk: Dictionary = chunks[sp]
			var keys: Array = by_chunk.keys()
			keys.sort()
			for k in keys:
				h = hash([h, sp, k, by_chunk[k]])
		return h
	func reason_at(cell: Vector2i) -> int:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
			return REASON_EDGE
		return block[iz * nx + ix]
	func explain() -> Array[String]:
		var out: Array[String] = []
		var parts := PackedStringArray()
		for sp in Cfg.SPECIES:
			if counts.has(sp):
				parts.append("%s %d" % [sp, counts[sp]])
		out.append("dressing: %d props (%s), %d draw calls (species x chunks), %.1f ms" % [total(), ", ".join(parts), draw_calls(), build_ms])
		for g in range(0, Cfg.GROUP_NAMES.size()):
			if not stats.has(g):
				continue
			var s: Dictionary = stats[g]
			out.append("  %s: %d cells, %d dry, %d free, %d trees, tree cover %.2f" % [Cfg.GROUP_NAMES[g], s["cells"], s["dry"], s["free"], s["trees"], s["cover"]])
		out.append("  camps %d" % camps.size())
		return out
static func chunk_key(cx: int, cz: int) -> int:
	return cz * 1024 + cx
@warning_ignore("integer_division")
static func chunk_of(key: int) -> Vector2i:
	return Vector2i(key % 1024, key / 1024)
@warning_ignore("integer_division")
static func build(inp: Inputs) -> Plan:
	var t0 := Time.get_ticks_usec()
	var plan := Plan.new()
	if not inp.valid() or not Cfg.ENABLED:
		return plan
	var nx := inp.nx
	var nz := inp.nz
	var n := nx * nz
	plan.nx = nx
	plan.nz = nz
	plan.x0 = inp.x0
	plan.z0 = inp.z0
	var rseed := inp.rseed ^ Cfg.SALT
	var has_water := inp.water.size() == n
	var has_wall := inp.flat_wall.size() == n
	var block := PackedByteArray()
	block.resize(n)
	var lip := PackedByteArray()
	lip.resize(n)
	var clear := PackedByteArray()
	clear.resize(n)
	var group := PackedByteArray()
	group.resize(n)
	group.fill(255)
	var dry := PackedByteArray()   # land and not water
	dry.resize(n)
	var cells_of := {}   # group -> land cells
	var dry_of := {}     # group -> dry cells
	for i in n:
		if inp.land[i] == 0:
			continue
		var kind: int = inp.region_kinds[i]
		if inp.mesa_ids[i] != 0:
			group[i] = Cfg.GROUP_MESA
		elif kind < Cfg.GROUP_MESA:
			group[i] = kind
		var g: int = group[i]
		if g == 255:
			continue
		cells_of[g] = int(cells_of.get(g, 0)) + 1
		if not (has_water and inp.water[i] == 1):
			dry[i] = 1
			dry_of[g] = int(dry_of.get(g, 0)) + 1
	# 1. Exclusions. First reason wins; the order of the calls below is the order of precedence.
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if inp.land[i] == 0:
				continue
			if ix < 1 or iz < 1 or ix >= nx - 1 or iz >= nz - 1:
				block[i] = REASON_EDGE
			elif has_water and inp.water[i] == 1:
				block[i] = REASON_WATER
	_mark_ring(block, inp, inp.path_cells, Cfg.PATH_RING, REASON_PATH)
	_mark_ring(block, inp, inp.bridge_cells, Cfg.BRIDGE_RING, REASON_BRIDGE)
	_mark_ring(block, inp, inp.foot_cells, Cfg.FOOT_RING, REASON_FOOT)
	_mark_ring(block, inp, inp.stamp_cells, Cfg.STAMP_RING, REASON_STAMP)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if inp.land[i] == 0:
				continue
			var h: int = inp.heights_vox[i]
			var up := 0
			var down := 0
			for d in D4:
				var jx := ix + d.x
				var jz := iz + d.y
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz or inp.land[jz * nx + jx] == 0:
					continue
				var dh: int = inp.heights_vox[jz * nx + jx] - h
				up = maxi(up, dh)
				down = maxi(down, -dh)
			if up >= Cfg.STEEP_VOX or (has_wall and inp.flat_wall[i] == 1):
				if block[i] == 0:
					block[i] = REASON_STEEP
			elif down >= Cfg.STEEP_VOX:
				lip[i] = 1
	# Noise fields (per land cell) and their uniform ranks.
	var cn := PackedFloat32Array()
	cn.resize(n)
	var cl := PackedFloat32Array()
	cl.resize(n)
	var sn := PackedFloat32Array()
	sn.resize(n)
	var fn := PackedFloat32Array()
	fn.resize(n)
	var n_clump := _noise(rseed ^ 0x11, Cfg.CLUMP_FREQ, Cfg.CLUMP_OCTAVES)
	var n_clear := _noise(rseed ^ 0x22, Cfg.CLEAR_FREQ, 2)
	var n_spec := _noise(rseed ^ 0x33, Cfg.SPECIES_FREQ, 2)
	var n_field := _noise(rseed ^ 0x44, Cfg.FIELD_FREQ, 2)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if inp.land[i] == 0:
				continue
			var wx := float(inp.x0 + ix)
			var wz := float(inp.z0 + iz)
			cn[i] = n_clump.get_noise_2d(wx, wz)
			cl[i] = n_clear.get_noise_2d(wx, wz)
			sn[i] = n_spec.get_noise_2d(wx, wz)
			fn[i] = n_field.get_noise_2d(wx, wz)
	var clump_rank := _rank(cn, inp.land)
	var clear_rank := _rank(cl, inp.land)
	var spec_rank := _rank(sn, inp.land)
	var field_rank := _rank(fn, inp.land)
	# Banks: cells within BANK_REACH (Chebyshev) of water.
	var bank := PackedByteArray()
	bank.resize(n)
	if has_water:
		for iz in nz:
			for ix in nx:
				if inp.water[iz * nx + ix] != 1:
					continue
				for dz in range(-Cfg.BANK_REACH, Cfg.BANK_REACH + 1):
					for dx in range(-Cfg.BANK_REACH, Cfg.BANK_REACH + 1):
						var jx := ix + dx
						var jz := iz + dz
						if jx >= 0 and jz >= 0 and jx < nx and jz < nz:
							bank[jz * nx + jx] = 1
	var slot := PackedStringArray()   # species per cell, "" = empty
	slot.resize(n)
	var jit_x := PackedFloat32Array()
	jit_x.resize(n)
	var jit_z := PackedFloat32Array()
	jit_z.resize(n)
	var yaw_of := PackedFloat32Array()
	yaw_of.resize(n)
	var scale_of := PackedFloat32Array()
	scale_of.resize(n)
	var tier_of := PackedByteArray()
	tier_of.resize(n)
	# 2. Clearings and camps.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g):
			continue
		var prof: Dictionary = Cfg.PROFILES[g]
		var share: float = prof["clear"]
		if share > 0.0:
			var ranked: Array = []
			for i in n:
				if group[i] == g and dry[i] == 1 and block[i] == 0:
					ranked.append(Vector2(clear_rank[i], i))
			ranked.sort_custom(_asc)
			var k := mini(floori(share * float(dry_of.get(g, 0))), ranked.size())
			for q in k:
				clear[int((ranked[q] as Vector2).y)] = 1
		if g == Style.REGION_DEEP_FOREST:
			_camps(plan, inp, group, block, clear, lip, g, int(dry_of.get(g, 0)), rseed)
	# 3. Trees.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g):
			continue
		var prof: Dictionary = Cfg.PROFILES[g]
		var cover: float = prof["cover"]
		if cover <= 0.0:
			continue
		var lip_trees: bool = prof["lip_trees"]
		var scored: Array = []
		for i in n:
			if group[i] != g or dry[i] == 0 or block[i] != 0 or clear[i] == 1:
				continue
			if lip[i] == 1 and not lip_trees:
				continue
			var score: float = clump_rank[i] + Cfg.SCORE_JITTER * _roll(rseed, i, 0x51)
			if bank[i] == 1:
				score += float(prof["bank"])
			if lip[i] == 1:
				score += float(prof["lip"])
			scored.append(Vector2(score, i))
		scored.sort_custom(_desc)
		var want := mini(roundi(cover * float(dry_of.get(g, 0))), scored.size())
		var is_tree := PackedByteArray()
		is_tree.resize(n)
		for q in want:
			is_tree[int((scored[q] as Vector2).y)] = 1
		var mix: Dictionary = prof["mix"]
		for i in n:
			if is_tree[i] == 0:
				continue
			var s := clampf(spec_rank[i] * (1.0 - Cfg.SPECIES_ROLL_W) + _roll(rseed, i, 0x52) * Cfg.SPECIES_ROLL_W, 0.0, 0.9999)
			var sp := _pick_species(mix, s)
			var tier := int(_roll(rseed, i, 0x53) * float(Cfg.SCALE_TIERS.size())) % Cfg.SCALE_TIERS.size()
			var ix := i % nx
			var iz := (i - ix) / nx
			var tries := 0
			while tries < Cfg.SCALE_TIERS.size() and (_same(slot, tier_of, ix - 1, iz, nx, sp, tier) or _same(slot, tier_of, ix, iz - 1, nx, sp, tier)):
				tier = (tier + 1) % Cfg.SCALE_TIERS.size()
				tries += 1
			_put(slot, jit_x, jit_z, yaw_of, scale_of, i, sp, rseed, Cfg.SCALE_TIERS[tier] * (0.96 + 0.08 * _roll(rseed, i, 0x54)))
			tier_of[i] = tier
	# 4a. Village fields: rows of flowers.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g) or not bool((Cfg.PROFILES[g] as Dictionary)["fields"]):
			continue
		var ranked: Array = []
		for i in n:
			if group[i] == g and dry[i] == 1 and block[i] == 0 and clear[i] == 0 and lip[i] == 0 and slot[i] == "":
				ranked.append(Vector2(-field_rank[i], i))
		ranked.sort_custom(_asc)
		var k := mini(roundi(Cfg.FIELD_SHARE * float(dry_of.get(g, 0))), ranked.size())
		var field := PackedByteArray()
		field.resize(n)
		for q in k:
			field[int((ranked[q] as Vector2).y)] = 1
		var kept := field.duplicate()
		for i in n:
			if field[i] == 0:
				continue
			var ix := i % nx
			var iz := (i - ix) / nx
			var mates := 0
			for d in D4:
				var jx := ix + d.x
				var jz := iz + d.y
				if jx >= 0 and jz >= 0 and jx < nx and jz < nz and field[jz * nx + jx] == 1:
					mates += 1
			if mates < Cfg.FIELD_MIN_NEIGHBOURS:
				kept[i] = 0
		for i in n:
			if kept[i] == 0:
				continue
			var ix := i % nx
			if posmod(inp.x0 + ix, 2) == 0:
				_put(slot, jit_x, jit_z, yaw_of, scale_of, i, "flowers", rseed, 1.0)
	# 4b. Standing stones.
	for g in range(0, Cfg.GROUP_NAMES.size()):
		if not Cfg.PROFILES.has(g) or not cells_of.has(g):
			continue
		var per100: float = (Cfg.PROFILES[g] as Dictionary)["stones"]
		if per100 <= 0.0:
			continue
		var want := roundi(per100 * float(dry_of.get(g, 0)) / 100.0)
		if want < 1 and int(dry_of.get(g, 0)) >= 40:
			want = 1
		var order: Array = []
		for i in n:
			if group[i] == g and dry[i] == 1 and block[i] == 0 and clear[i] == 0 and lip[i] == 0 and slot[i] == "":
				order.append(Vector2(_roll(rseed, i, 0x61), i))
		order.sort_custom(_asc)
		var taken: Array[Vector2] = []
		for q in order.size():
			if taken.size() >= want:
				break
			var i := int((order[q] as Vector2).y)
			var p := Vector2(i % nx, i / nx)
			var far := true
			for t in taken:
				if t.distance_to(p) < float(Cfg.STONES_SPACING):
					far = false
					break
			if far:
				taken.append(p)
				_put(slot, jit_x, jit_z, yaw_of, scale_of, i, "stones", rseed, 1.0)
	# 4c. Camp boulder rings.
	for c in plan.camps:
		for d in D4:
			var jx := c.x - inp.x0 + d.x * 2
			var jz := c.y - inp.z0 + d.y * 2
			if jx < 1 or jz < 1 or jx >= nx - 1 or jz >= nz - 1:
				continue
			var j := jz * nx + jx
			if inp.land[j] == 1 and dry[j] == 1 and block[j] == 0 and lip[j] == 0 and slot[j] == "":
				_put(slot, jit_x, jit_z, yaw_of, scale_of, j, "boulder", rseed, 1.0)
	# 4d. Lanterns just outside the footprint ring.
	var near_foot := PackedByteArray()
	near_foot.resize(n)
	_mark_ring(near_foot, inp, inp.foot_cells, Cfg.FOOT_RING + 1, 1)
	var lanterns: Array[Vector2] = []
	for i in n:
		if near_foot[i] == 0 or block[i] != 0 or clear[i] == 1 or lip[i] == 1 or slot[i] != "" or dry[i] == 0:
			continue
		var g: int = group[i]
		if g != Style.REGION_VILLAGE_BASIN and g != Style.REGION_LAVENDER_GROVE:
			continue
		if _roll(rseed, i, 0x71) >= Cfg.LANTERN_CHANCE:
			continue
		var p := Vector2(i % nx, i / nx)
		var far := true
		for t in lanterns:
			if t.distance_to(p) < float(Cfg.LANTERN_SPACING):
				far = false
				break
		if far:
			lanterns.append(p)
			_put(slot, jit_x, jit_z, yaw_of, scale_of, i, "lantern", rseed, 1.0)
	# 5. Understory on the free cells left.
	for i in n:
		if slot[i] != "" or dry[i] == 0 or block[i] != 0:
			continue
		var g: int = group[i]
		if not Cfg.PROFILES.has(g):
			continue
		var prof: Dictionary = Cfg.PROFILES[g]
		var ix := i % nx
		var iz := (i - ix) / nx
		var u := _roll(rseed, i, 0x81)
		var p_boulder: float = prof["boulder"]
		var p_mush: float = prof["mushroom"] if _next_to_tree(slot, ix, iz, nx, nz) else 0.0
		var p_bush: float = float(prof["bush"]) * (0.4 + 1.2 * clump_rank[i])
		var p_flow: float = float(prof["flowers"]) * 4.0 * smoothstep(0.5, 0.95, clump_rank[i])
		if lip[i] == 1:
			p_boulder = 0.0
			p_mush = 0.0
			p_flow = float(prof["lip_flowers"])
		elif clear[i] == 1:
			p_boulder *= 0.5
			p_mush = 0.0
			p_bush = 0.0
			p_flow = maxf(p_flow * 2.0, 0.04)
		var t := p_boulder
		var sp := ""
		if u < t:
			sp = "boulder"
		else:
			t += p_mush
			if u < t:
				sp = "mushroom"
			else:
				t += p_bush
				if u < t:
					sp = "bush"
				else:
					t += p_flow
					if u < t:
						sp = "flowers"
		if sp != "":
			_put(slot, jit_x, jit_z, yaw_of, scale_of, i, sp, rseed, 0.9 + 0.2 * _roll(rseed, i, 0x82))
	# Assemble: cell index order, so the arrays are the same every time.
	var stat_trees := {}
	for i in n:
		var sp := slot[i]
		if sp == "":
			continue
		var ix := i % nx
		var iz := (i - ix) / nx
		var cx := ix / Cfg.CHUNK_CELLS
		var cz := iz / Cfg.CHUNK_CELLS
		if not plan.chunks.has(sp):
			plan.chunks[sp] = {}
		var by_chunk: Dictionary = plan.chunks[sp]
		var key := chunk_key(cx, cz)
		if not by_chunk.has(key):
			by_chunk[key] = PackedFloat32Array()
		var arr: PackedFloat32Array = by_chunk[key]
		arr.push_back(float(inp.x0 + ix) + jit_x[i])
		arr.push_back(float(inp.heights_vox[i]) * OverworldVoxel.VOXEL_SIZE)
		arr.push_back(float(inp.z0 + iz) + jit_z[i])
		arr.push_back(yaw_of[i])
		arr.push_back(scale_of[i])
		by_chunk[key] = arr
		plan.counts[sp] = int(plan.counts.get(sp, 0)) + 1
		plan.by_cell[Vector2i(inp.x0 + ix, inp.z0 + iz)] = sp
		if Cfg.TREE_SPECIES.has(sp):
			stat_trees[int(group[i])] = int(stat_trees.get(int(group[i]), 0)) + 1
	for g in cells_of:
		var free := 0
		for i in n:
			if group[i] == g and dry[i] == 1 and block[i] == 0:
				free += 1
		var d: int = dry_of.get(g, 0)
		var tr: int = stat_trees.get(g, 0)
		plan.stats[g] = {"cells": cells_of[g], "dry": d, "free": free, "trees": tr, "cover": (float(tr) / float(d)) if d > 0 else 0.0}
	plan.block = block
	plan.lip = lip
	plan.clear = clear
	plan.group = group
	plan.heights = inp.heights_vox
	plan.build_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	return plan
## --- helpers -------------------------------------------------------------------------------------------------------------------
static func _noise(rseed: int, freq: float, octaves: int) -> FastNoiseLite:
	var fnl := FastNoiseLite.new()
	fnl.seed = rseed
	fnl.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fnl.frequency = freq
	fnl.fractal_type = FastNoiseLite.FRACTAL_FBM
	fnl.fractal_octaves = octaves
	return fnl
## Hash roll 0 .. 1 of (rseed, cell index, salt). No global random numbers.
static func _roll(rseed: int, i: int, salt: int) -> float:
	var h: int = (rseed * 0x9E3779B1) ^ (i * 0x85EBCA6B) ^ (salt * 0xC2B2AE35)
	h = (h ^ (h >> 15)) * 0x2C1B3C6D
	h = (h ^ (h >> 12)) * 0x297A2D39
	h = h ^ (h >> 15)
	return float(h & 0xFFFFFF) / 16777216.0
static func _asc(a: Vector2, b: Vector2) -> bool:
	return a.x < b.x or (a.x == b.x and a.y < b.y)
static func _desc(a: Vector2, b: Vector2) -> bool:
	return a.x > b.x or (a.x == b.x and a.y < b.y)
## Uniform rank 0 .. 1 of every masked value (ties broken by index).
static func _rank(v: PackedFloat32Array, mask: PackedByteArray) -> PackedFloat32Array:
	var order: Array = []
	for i in v.size():
		if mask[i] == 1:
			order.append(Vector2(v[i], i))
	order.sort_custom(_asc)
	var out := PackedFloat32Array()
	out.resize(v.size())
	var m := order.size()
	for k in m:
		out[int((order[k] as Vector2).y)] = (float(k) + 0.5) / float(m)
	return out
## Marks every cell within `r` (Chebyshev) of a key of `cells` with `code`, when it is still 0.
static func _mark_ring(arr: PackedByteArray, inp: Inputs, cells: Dictionary, r: int, code: int) -> void:
	for key in cells:
		var c: Vector2i = key
		for dz in range(-r, r + 1):
			var iz := c.y - inp.z0 + dz
			if iz < 0 or iz >= inp.nz:
				continue
			for dx in range(-r, r + 1):
				var ix := c.x - inp.x0 + dx
				if ix < 0 or ix >= inp.nx:
					continue
				var i := iz * inp.nx + ix
				if arr[i] == 0:
					arr[i] = code
static func _pick_species(mix: Dictionary, s: float) -> String:
	var total := 0.0
	for sp in Cfg.TREE_SPECIES:
		total += float(mix.get(sp, 0.0))
	if total <= 0.0:
		return "round"
	var acc := 0.0
	for sp in Cfg.TREE_SPECIES:
		acc += float(mix.get(sp, 0.0)) / total
		if s < acc:
			return sp
	return Cfg.TREE_SPECIES[Cfg.TREE_SPECIES.size() - 1]
## true when cell (ix, iz) holds a tree of species `sp` and scale tier `tier`.
static func _same(slot: PackedStringArray, tier_of: PackedByteArray, ix: int, iz: int, nx: int, sp: String, tier: int) -> bool:
	if ix < 0 or iz < 0:
		return false
	var j := iz * nx + ix
	return slot[j] == sp and tier_of[j] == tier
static func _next_to_tree(slot: PackedStringArray, ix: int, iz: int, nx: int, nz: int) -> bool:
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var jx := ix + dx
			var jz := iz + dz
			if (dx != 0 or dz != 0) and jx >= 0 and jz >= 0 and jx < nx and jz < nz and Cfg.TREE_SPECIES.has(slot[jz * nx + jx]):
				return true
	return false
static func _put(slot: PackedStringArray, jit_x: PackedFloat32Array, jit_z: PackedFloat32Array, yaw_of: PackedFloat32Array,
		scale_of: PackedFloat32Array, i: int, sp: String, rseed: int, scale: float) -> void:
	slot[i] = sp
	jit_x[i] = (_roll(rseed, i, 0x91) - 0.5) * 2.0 * Cfg.JITTER
	jit_z[i] = (_roll(rseed, i, 0x92) - 0.5) * 2.0 * Cfg.JITTER
	yaw_of[i] = float(int(_roll(rseed, i, 0x93) * 4.0) % 4) * PI * 0.5
	scale_of[i] = scale
@warning_ignore("integer_division")
## Round clearings with a ring of boulders (placed later): flat ground, one group, no exclusion inside, CAMP_SPACING apart.
static func _camps(plan: Plan, inp: Inputs, group: PackedByteArray, block: PackedByteArray, clear: PackedByteArray, lip: PackedByteArray,
		g: int, dry_cells: int, rseed: int) -> void:
	if dry_cells < Cfg.CAMP_MIN_CELLS:
		return
	var want := maxi(1, dry_cells / Cfg.CAMP_PER_CELLS)
	var nx := inp.nx
	var nz := inp.nz
	var order: Array = []
	for i in nx * nz:
		if group[i] == g and block[i] == 0 and lip[i] == 0:
			order.append(Vector2(_roll(rseed, i, 0xA1), i))
	order.sort_custom(_asc)
	var tries := 0
	for q in order.size():
		if plan.camps.size() >= want or tries >= Cfg.CAMP_TRIES:
			break
		tries += 1
		var i := int((order[q] as Vector2).y)
		var ix := i % nx
		var iz := (i - ix) / nx
		var c := Vector2i(inp.x0 + ix, inp.z0 + iz)
		var far := true
		for o in plan.camps:
			if Vector2(o).distance_to(Vector2(c)) < float(Cfg.CAMP_SPACING):
				far = false
				break
		if not far:
			continue
		var h: int = inp.heights_vox[i]
		var r := Cfg.CAMP_RADIUS
		var disk: Array[int] = []
		var ok := true
		for dz in range(-r - 2, r + 3):
			for dx in range(-r - 2, r + 3):
				var jx := ix + dx
				var jz := iz + dz
				var d2 := dx * dx + dz * dz
				if d2 > (r + 2) * (r + 2):
					continue
				if jx < 1 or jz < 1 or jx >= nx - 1 or jz >= nz - 1:
					ok = false
					break
				var j := jz * nx + jx
				if group[j] != g or block[j] != 0 or lip[j] == 1 or absi(inp.heights_vox[j] - h) > 2:
					ok = false
					break
				if d2 <= r * r:
					disk.append(j)
			if not ok:
				break
		if not ok:
			continue
		for j in disk:
			clear[j] = 1
		plan.camps.append(c)
```

=== scripts/run/overworld_flatten.gd ===
```gdscript
extends RefCounted
## Step 4c: flatten the chosen sites. Pure logic (RefCounted), no nodes, no class_name (use preload).
## Input: the island terrain (OverworldTerrain.Terrain, island mode: heights_vox) and the sites of step 4a / 4b (OverworldSites). The
## terrain was generated first and the sites discovered on it; this step only touches the footprint cells and a thin apron.
## Per site: flat height = the lower median of the footprint heights, raised when water lies within the apron reach (water cells sit one
## voxel below the bank, a cut under them would put the river above its bank), never under Cfg.MIN_FLAT. Footprint cells are set to it
## (cut = lowered, fill = raised). Apron: the Cfg.APRON_CELLS ring around the footprint is clamped to flat +- Cfg.APRON_STEP, using the
## ORIGINAL heights, footprints first so a footprint cell is never an apron cell. Water cells are never changed.
## Wall cells: cells cut by more than Cfg.WALL_MIN_CUT. The voxel terrain draws the faces of higher neighbours onto them as stone.
## No-ledge cells: footprint + apron + 1 cell around them, so no ledge strip is carved over a platform or a retaining wall.
## Writes into the terrain (in place): heights_vox, levels (+ meta "levels", meta "max"), flat_region, flat_wall, flat_no_ledge.
## No random numbers: same terrain + sites = same result. Site traits (type, flat height, cut / fill, region kind, mesa, cliff sides) are
## kept per node for the later steps (paths, prefabs); rooms() gives the footprints in the shape of OverworldLayout.rooms.
const Cfg = preload("res://data/run/overworld_flatten.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")
const REGION_NONE := 0
const REGION_FOOT := 1
const REGION_APRON := 2
const NO_KIND := 255
class Rec extends RefCounted:
	var id := 0
	var type_key := ""
	var rect := Rect2i()       # footprint, world cells (same as OverworldSites.Site.rect)
	var median := 0            # lower median of the original footprint heights
	var water_floor := 0       # lowest flat height the nearby water allows (0 = no water near)
	var flat := 0              # chosen flat height, voxels
	var cut_cells := 0
	var fill_cells := 0
	var cut_max := 0           # voxels
	var fill_max := 0          # voxels
	var apron_cells := 0
	var wall_cells := 0        # footprint + apron cells cut by more than Cfg.WALL_MIN_CUT
	var cliff_sides := 0       # 0..4, footprint sides whose outer ring drops by Cfg.CLIFF_DROP or more (original heights)
	var region_kind := NO_KIND # most common Style.REGION_* kind over the footprint
	var on_mesa := false       # more than half of the footprint lies on a mesa
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var build_ms := 0.0
var seed_used := 0
var recs := {}                          # node id -> Rec
var region := PackedByteArray()         # per cell: REGION_NONE / REGION_FOOT / REGION_APRON
var wall := PackedByteArray()           # per cell: 1 = cut by more than Cfg.WALL_MIN_CUT
var no_ledge := PackedByteArray()       # per cell: 1 = no ledge strip may be carved
var changed := 0                        # cells whose height changed
var dbg := DebugScript.new()
var _orig := PackedInt32Array()         # heights_vox before the step
var _h := PackedInt32Array()            # heights_vox after the step (same array as the terrain's)
var _owner := PackedInt32Array()        # per cell: node id + 2 of the site whose footprint / apron the cell is, 0 = none
## `t` = OverworldTerrain.Terrain (island mode), `sites` = OverworldSites result. Changes `t` in place (see the header).
static func apply(t: Object, sites: RefCounted, p_seed: int) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/run/overworld_flatten.gd") as GDScript).new()
	r.seed_used = p_seed
	r.dbg.stage_begin("flatten")
	r._run(t, sites)
	r.dbg.stage_end("flatten")
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
# --- public read API ------------------------------------------------------------------------------------------------------
## node id -> Rect2i footprint (world cells), START (-1) included: the shape of OverworldLayout.rooms.
func rooms() -> Dictionary:
	var out := {}
	var ids: Array = recs.keys()
	ids.sort()
	for id in ids:
		out[id] = (recs[id] as Rec).rect
	return out
## Site traits of one node: {type, rect, flat, level, cut_max, fill_max, cut_cells, fill_cells, apron_cells, wall_cells, cliff_sides, region_kind, on_mesa}.
func traits(id: int) -> Dictionary:
	if not recs.has(id):
		return {}
	var r: Rec = recs[id]
	return {"type": r.type_key, "rect": r.rect, "flat": r.flat, "level": (r.flat + 1) >> 1, "cut_max": r.cut_max, "fill_max": r.fill_max,
			"cut_cells": r.cut_cells, "fill_cells": r.fill_cells, "apron_cells": r.apron_cells, "wall_cells": r.wall_cells,
			"cliff_sides": r.cliff_sides, "region_kind": r.region_kind, "on_mesa": r.on_mesa}
func explain_text(id: int) -> String:
	if not recs.has(id):
		return "flatten %d: none" % id
	var r: Rec = recs[id]
	return "flatten %d %s rect(%d,%d %dx%d) flat %d (median %d, water floor %d) cut %d cells max %d, fill %d cells max %d, apron %d, wall %d, cliff sides %d" % [
			id, r.type_key, r.rect.position.x, r.rect.position.y, r.rect.size.x, r.rect.size.y, r.flat, r.median, r.water_floor,
			r.cut_cells, r.cut_max, r.fill_cells, r.fill_max, r.apron_cells, r.wall_cells, r.cliff_sides]
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array = recs.keys()
	ids.sort()
	for id in ids:
		out.append(explain_text(id))
	out.append("flatten: %d cells changed" % changed)
	return out
func content_hash() -> String:
	var ids: Array = recs.keys()
	ids.sort()
	var flat: Array = []
	for id in ids:
		var r: Rec = recs[id]
		flat.append([id, r.type_key, r.rect, r.median, r.water_floor, r.flat, r.cut_cells, r.fill_cells, r.cut_max, r.fill_max,
				r.apron_cells, r.wall_cells, r.cliff_sides, r.region_kind, r.on_mesa])
	flat.append([changed, _h, region, wall, no_ledge])
	return DebugScript.hash_variant(flat)
## Rule violations re-checked from the terrain arrays. Empty = all rules hold.
@warning_ignore("integer_division")
func check(t: Object) -> Array[String]:
	var bad: Array[String] = []
	var total := nx * nz
	var h: PackedInt32Array = t.heights_vox
	var land: PackedByteArray = t.land
	var water: PackedByteArray = t.water
	var levels: PackedInt32Array = t.levels
	var level_vox := roundi(Stage3D.STEP / OverworldVoxel.VOXEL_SIZE)
	var ids: Array = recs.keys()
	ids.sort()
	for id in ids:
		var r: Rec = recs[id]
		for z in range(r.rect.position.y, r.rect.end.y):
			for x in range(r.rect.position.x, r.rect.end.x):
				var fx := x - x0
				var fz := z - z0
				if fx < 0 or fz < 0 or fx >= nx or fz >= nz or land[fz * nx + fx] == 0:
					bad.append("%d: footprint cell (%d,%d) is not land" % [id, x, z])
					continue
				var fi := fz * nx + fx
				if h[fi] != r.flat:
					bad.append("%d: footprint cell (%d,%d) height %d != flat %d" % [id, x, z, h[fi], r.flat])
				if region[fi] != REGION_FOOT:
					bad.append("%d: footprint cell (%d,%d) not marked" % [id, x, z])
	for i in total:
		var cx := i % nx + x0
		var cz := i / nx + z0
		if region[i] == REGION_NONE and h[i] != _orig[i]:
			bad.append("height changed outside footprint / apron at (%d,%d)" % [cx, cz])
		if water.size() == total and water[i] == 1 and h[i] != _orig[i]:
			bad.append("water cell changed at (%d,%d)" % [cx, cz])
		if region[i] == REGION_APRON:
			var own := _owner[i] - 2
			if not recs.has(own):
				bad.append("apron cell (%d,%d) has no owner" % [cx, cz])
			else:
				var fl: int = (recs[own] as Rec).flat
				var lifted := water.size() == total and _water_floor_at(water, i % nx, i / nx) > 0
				if absi(h[i] - fl) > Cfg.APRON_STEP and not lifted:
					bad.append("apron cell (%d,%d) height %d is more than %d from flat %d" % [cx, cz, h[i], Cfg.APRON_STEP, fl])
		if wall[i] == 1 and _orig[i] - h[i] <= Cfg.WALL_MIN_CUT:
			bad.append("wall cell (%d,%d) was cut only %d" % [cx, cz, _orig[i] - h[i]])
		if wall[i] == 0 and region[i] != REGION_NONE and _orig[i] - h[i] > Cfg.WALL_MIN_CUT:
			bad.append("cut cell (%d,%d) not marked as wall" % [cx, cz])
		if h[i] != _orig[i] and levels[i] != (h[i] + level_vox - 1) / level_vox:
			bad.append("level of (%d,%d) is %d, expected %d" % [cx, cz, levels[i], (h[i] + level_vox - 1) / level_vox])
		if region[i] != REGION_NONE and no_ledge[i] != 1:
			bad.append("no_ledge missing on (%d,%d)" % [cx, cz])
	return bad
# --- build ----------------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _run(t: Object, sites: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	var total := nx * nz
	var h: PackedInt32Array = t.heights_vox
	var land: PackedByteArray = t.land
	var water: PackedByteArray = t.water
	var wet := water.size() == total
	var kinds: PackedByteArray = t.region_kinds
	var mesas: PackedByteArray = t.mesa_ids
	_orig = h.duplicate()
	region.resize(total)
	region.fill(REGION_NONE)
	wall.resize(total)
	wall.fill(0)
	no_ledge.resize(total)
	no_ledge.fill(0)
	_owner.resize(total)
	_owner.fill(0)
	var ids: Array = sites.sites.keys()
	ids.sort()
	# Pass 1: flat height and footprint, every site. Heights are read from the original array only.
	for id in ids:
		var s = sites.sites[id]
		var rec := Rec.new()
		rec.id = id
		rec.type_key = s.type_key
		rec.rect = s.rect
		recs[id] = rec
		var ix0 := rec.rect.position.x - x0
		var iz0 := rec.rect.position.y - z0
		var vals: Array[int] = []
		var kind_n := {}
		var mesa_n := 0
		for iz in range(iz0, iz0 + rec.rect.size.y):
			for ix in range(ix0, ix0 + rec.rect.size.x):
				if ix < 0 or iz < 0 or ix >= nx or iz >= nz or land[iz * nx + ix] == 0:
					continue
				var i := iz * nx + ix
				vals.append(_orig[i])
				if kinds.size() == total:
					kind_n[kinds[i]] = int(kind_n.get(kinds[i], 0)) + 1
				if mesas.size() == total and mesas[i] > 0:
					mesa_n += 1
		if vals.is_empty():
			push_warning("OverworldFlatten: site %d has no land in its footprint" % id)
			rec.flat = Cfg.MIN_FLAT
			continue
		vals.sort()
		rec.median = vals[(vals.size() - 1) >> 1]
		rec.on_mesa = mesa_n * 2 > vals.size()
		var best := 0
		var ks: Array = kind_n.keys()
		ks.sort()
		for k in ks:
			if int(kind_n[k]) > best:
				best = int(kind_n[k])
				rec.region_kind = int(k)
		var need := 0
		if wet:
			var reach := Cfg.APRON_CELLS + 1
			for iz in range(iz0 - reach, iz0 + rec.rect.size.y + reach):
				for ix in range(ix0 - reach, ix0 + rec.rect.size.x + reach):
					if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
						continue
					if water[iz * nx + ix] == 1:
						need = maxi(need, _orig[iz * nx + ix] + 1)
		rec.water_floor = need
		rec.flat = maxi(maxi(rec.median, need), Cfg.MIN_FLAT)
		rec.cliff_sides = _cliff_sides(rec, land)
		for iz in range(iz0, iz0 + rec.rect.size.y):
			for ix in range(ix0, ix0 + rec.rect.size.x):
				if ix < 0 or iz < 0 or ix >= nx or iz >= nz or land[iz * nx + ix] == 0:
					continue
				var i := iz * nx + ix
				var d := _orig[i] - rec.flat
				if d > 0:
					rec.cut_cells += 1
					rec.cut_max = maxi(rec.cut_max, d)
				elif d < 0:
					rec.fill_cells += 1
					rec.fill_max = maxi(rec.fill_max, -d)
				if d != 0:
					h[i] = rec.flat
					changed += 1
				region[i] = REGION_FOOT
				_owner[i] = id + 2
				if d > Cfg.WALL_MIN_CUT:
					wall[i] = 1
					rec.wall_cells += 1
	# Pass 2: aprons. A cell already claimed (any footprint, an earlier apron) is skipped.
	for id in ids:
		var rec: Rec = recs[id]
		var ring := rec.rect.grow(Cfg.APRON_CELLS)
		for iz in range(ring.position.y - z0, ring.end.y - z0):
			for ix in range(ring.position.x - x0, ring.end.x - x0):
				if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
					continue
				var i := iz * nx + ix
				if region[i] != REGION_NONE or land[i] == 0 or (wet and water[i] == 1):
					continue
				var o := _orig[i]
				var n := clampi(o, rec.flat - Cfg.APRON_STEP, rec.flat + Cfg.APRON_STEP)
				if wet:
					n = maxi(n, _water_floor_at(water, ix, iz))
				region[i] = REGION_APRON
				_owner[i] = id + 2
				rec.apron_cells += 1
				if n != o:
					h[i] = n
					changed += 1
				if o - n > Cfg.WALL_MIN_CUT:
					wall[i] = 1
					rec.wall_cells += 1
	# No-ledge cells: footprint + apron + 1 cell around them.
	for iz in nz:
		for ix in nx:
			if region[iz * nx + ix] == REGION_NONE:
				continue
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					var jx := ix + dx
					var jz := iz + dz
					if jx >= 0 and jz >= 0 and jx < nx and jz < nz:
						no_ledge[jz * nx + jx] = 1
	# Terrain bookkeeping: levels (ceil, tokens never sink), meta, masks for the voxel terrain.
	var levels: PackedInt32Array = t.levels
	var level_vox := roundi(Stage3D.STEP / OverworldVoxel.VOXEL_SIZE)
	var max_level := 0
	for i in total:
		if land[i] == 0:
			continue
		if h[i] != _orig[i]:
			levels[i] = (h[i] + level_vox - 1) / level_vox
		max_level = maxi(max_level, levels[i])
	_h = h
	t.heights_vox = h
	t.levels = levels
	t.set_meta("levels", levels)
	var mx: Vector3 = t.get_meta("max")
	t.set_meta("max", Vector3(mx.x, float(max_level) * Stage3D.STEP, mx.z))
	t.flat_region = region
	t.flat_wall = wall
	t.flat_no_ledge = no_ledge
## Height floor from river cells 4-adjacent to (ix, iz): the bank stays one voxel above the water. 0 = no water beside the cell.
func _water_floor_at(water: PackedByteArray, ix: int, iz: int) -> int:
	var f := 0
	for d in 4:
		var jx := ix + (1 if d == 0 else (-1 if d == 1 else 0))
		var jz := iz + (1 if d == 2 else (-1 if d == 3 else 0))
		if jx >= 0 and jz >= 0 and jx < nx and jz < nz and water[jz * nx + jx] == 1:
			f = maxi(f, _orig[jz * nx + jx] + 1)
	return f
## Footprint sides (0..4) whose 1-cell outer ring is sea or drops by Cfg.CLIFF_DROP or more below the flat height (original heights).
func _cliff_sides(rec: Rec, land: PackedByteArray) -> int:
	var n := 0
	var r := rec.rect
	for side in 4:
		var len_cells := r.size.y if side < 2 else r.size.x
		var drops := 0
		for k in len_cells:
			var x := 0
			var z := 0
			match side:
				0:
					x = r.end.x
					z = r.position.y + k
				1:
					x = r.position.x - 1
					z = r.position.y + k
				2:
					x = r.position.x + k
					z = r.end.y
				_:
					x = r.position.x + k
					z = r.position.y - 1
			var ix := x - x0
			var iz := z - z0
			if ix < 0 or iz < 0 or ix >= nx or iz >= nz or land[iz * nx + ix] == 0 or rec.flat - _orig[iz * nx + ix] >= Cfg.CLIFF_DROP:
				drops += 1
		if drops * Cfg.SIDE_FRAC_DEN >= len_cells * Cfg.SIDE_FRAC_NUM:
			n += 1
	return n
```

=== scripts/run/overworld_headroom.gd ===
```gdscript
extends RefCounted
## Step 5c-3: headroom check. Static, no state, no class_name (use preload). Reads the finished voxel world, changes nothing.
## Rule: every walkable path voxel column has Cfg.HEADROOM_VOX AIR voxels directly above its floor voxel. Walkable = every column of the path plan
## whose floor voxel is the planned ROAD / TRAIL voxel (columns skipped by the voxel terrain, e.g. on a ledge strip, are not checked), plus the
## centre line of every bridge deck (the rails and posts on the outer columns are the bridge itself). Stairs are cut into the higher ground, so the
## columns of a trench or a tunnel (3 air voxels) pass by construction; this catches a prop, a bush or a roof that ends up too low.
const Cfg = preload("res://data/run/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
## Rule violations, at most `limit` messages (the count is always exact in the last line when over the limit). `bridges` may be null.
@warning_ignore("integer_division")
static func check(world: VoxelWorld, base_vox: int, pathvox: RefCounted, bridges: RefCounted = null, limit: int = 40) -> Array[String]:
	var bad: Array[String] = []
	var n := 0
	var cols: PackedInt32Array = pathvox.cols
	var stride: int = PathVoxScript.STRIDE
	for k in range(0, cols.size(), stride):
		var vx := cols[k]
		var vz := cols[k + 1]
		var y0 := base_vox + cols[k + 2]
		if world.get_voxel(vx, y0 - 1, vz) != cols[k + 3]:
			continue
		for y in range(y0, y0 + Cfg.HEADROOM_VOX):
			if world.get_voxel(vx, y, vz) != VoxelWorld.AIR:
				n += 1
				if bad.size() < limit:
					bad.append("headroom: column (%d,%d) floor %d blocked at +%d by material %d" % [vx, vz, cols[k + 2], y - y0, world.get_voxel(vx, y, vz)])
				break
	if bridges != null:
		var cv: int = pathvox.cell_vox
		for b in bridges.bridges:
			if bool(b["ford"]) or bool(b["reused"]):
				continue
			var deck: int = b["deck"]
			for c: Vector2i in b["cells"]:
				var vx: int = (c.x - int(bridges.x0)) * cv + cv / 2
				var vz: int = (c.y - int(bridges.z0)) * cv + cv / 2
				for dx in range(-1, 1):
					for dz in range(-1, 1):
						if world.get_voxel(vx + dx, base_vox + deck - 1, vz + dz) != OverworldVoxel.PLANK:
							continue
						for y in range(base_vox + deck, base_vox + deck + Cfg.HEADROOM_VOX):
							if world.get_voxel(vx + dx, y, vz + dz) != VoxelWorld.AIR:
								n += 1
								if bad.size() < limit:
									bad.append("headroom: bridge %d -> %d cell (%d,%d) blocked above the deck" % [b["from_id"], b["to_id"], c.x, c.y])
								break
	if n > bad.size():
		bad.append("headroom: %d blocked columns in all" % n)
	return bad
```

=== scripts/run/overworld_island.gd ===
```gdscript
class_name OverworldIsland
extends RefCounted
## Step 2a: island mask + base height. Pure logic (RefCounted), no nodes. It knows nothing about rooms, nodes or paths:
## the only inputs are a grid size and a seed. Same (nx, nz, seed) gives the same island (noise seeds = seed ^ Style.ISLAND_SALT).
## Tunables: data/run/overworld_style.gd, ISLAND_*.
##
## Mask: a distorted ellipse (long axis X = the layer axis, ISLAND_ASPECT : 1). The sample position is domain-warped, the
## radius limit gets angular lobes, and fine noise roughens the rim. Then, until nothing changes: cells that are not part of
## any 2x2 block of land are peeled (spurs, 1-wide necks and ridges), only the biggest 4-connected piece is kept, and holes
## the sea cannot reach become land. Finally the arrays are cropped to the land box (+1 cell of sea): `crop_origin` is the
## number of cells cut from the west / north edge, add it to the caller's grid origin.
##
## Base height (voxels above the level-0 plane, Style.ISLAND_BASE_H = lowland): a low continental swell (grows with the
## distance to the coast) plus rolling fbm hills (calm near the coast), snapped DOWN to one of ISLAND_TERRACES terrace
## heights whose steps are seeded ISLAND_STEP_MIN..ISLAND_STEP_MAX voxels. The terrace index is smoothed (3x3 mode) and
## flat patches under ISLAND_MIN_TERRACE_CELLS join their neighbour, so every height change between two neighbouring
## cells is at least STEP_MIN voxels: vertical faces, never slopes.
##
## Step 2b (overworld_mesas.gd, run at the end of build): 2-4 flat-topped mesas with vertical faces, valleys between them,
## and 6-9 tagged regions. Fills mesa_ids / mesa_info / region_* and rewrites heights_vox and terrace.
##
## Step 2c (overworld_water.gd, run after the mesas): 1-2 rivers from mesa feet through the valleys to the rim, 1-3 ponds,
## surface materials. Carves heights_vox (water sits below its banks) and fills water / water_kind / surface_mat / rivers / ponds.
##
## Output arrays are row-major, index = iz * nx + ix, after the crop.
const Style = preload("res://data/run/overworld_style.gd")
const Debug = preload("res://scripts/run/overworld/overworld_debug.gd")
const Config = preload("res://data/run/overworld_debug_config.gd")
var nx := 0
var nz := 0
var land := PackedByteArray()            # 1 = land
var terrace := PackedByteArray()         # terrace index per land cell, 255 off land
var heights_vox := PackedInt32Array()    # top height in voxels above the level-0 plane, -1 off land
var terrace_heights: Array[int] = []     # height of each terrace index
var terrace_counts: Array[int] = []      # land cells per terrace index
var crop_origin := Vector2i.ZERO         # cells cut from the west / north of the generated grid
var box := Rect2i()                      # land cells' box (end exclusive); the whole grid after the crop minus the sea margin
var count := 0                           # land cells
var components := 0                      # 4-connected land pieces (must be 1)
var peeled := 0                          # cells removed as spurs / necks
var dropped := 0                         # cells removed as separate pieces
var holes := 0                           # sea cells turned into land
var clean_rounds := 0
var border_land := 0                     # land cells on the grid border (must be 0)
var merged_cells := 0                    # cells moved to a neighbouring terrace (smoothing + small patches)
var mesa_ids := PackedByteArray()        # 0 = no mesa, 1.. = mesa number (step 2b)
var mesa_info: Array[Dictionary] = []    # per mesa: {cells, rise, top, ledges, index, centre: Vector2i, radius}
var lowland_h := 0                       # voxel height of the lowland (terrace 0)
var region_ids := PackedInt32Array()     # per cell: index into region_names / region_centres, -1 off land
var region_kinds := PackedByteArray()    # per cell: Style.REGION_* kind, 255 off land
var region_names: Array[String] = []     # one per region centre
var region_centres: Array[Vector2i] = [] # cell of each centre (island index space)
var region_centre_kinds: Array[int] = []
var water := PackedByteArray()           # 1 = water (river or pond), step 2c
var water_kind := PackedByteArray()      # 0 none, 1 river, 2 pond
var surface_mat := PackedByteArray()     # OverworldVoxel material of the top voxel per land cell (GRASS / STONE / WATER), 0 off land
var rivers: Array[Dictionary] = []       # per river: {index, path, surface, source, mouth, reaches_rim, cells, max_width, end_surface}
var ponds: Array[Dictionary] = []        # per pond: {index, centre, cells, surface, depth, region_kind}
var stage_ms := {}                       # stage name -> ms, in call order
var build_ms := 0.0
var _idx := PackedByteArray()            # working terrace index, same layout as land
## Builds an island on a grid of grid_nx x grid_nz cells. Aspect is ISLAND_ASPECT along X when grid_nx / grid_nz is about that too.
static func build(grid_nx: int, grid_nz: int, island_seed: int) -> OverworldIsland:
	var t_all := Time.get_ticks_usec()
	var r := OverworldIsland.new()
	r.nx = grid_nx
	r.nz = grid_nz
	var base_seed := island_seed ^ Style.ISLAND_SALT
	var t := Time.get_ticks_usec()
	r._make_mask(base_seed)
	t = r._lap("mask", t)
	r._clean_mask()
	t = r._lap("cleanup", t)
	r._make_heights(base_seed)
	t = r._lap("heights", t)
	r._crop()
	r._lap("crop", t)
	r._measure()
	OverworldMesas.apply(r, base_seed)
	OverworldWater.apply(r, base_seed)
	r.build_ms = float(Time.get_ticks_usec() - t_all) / 1000.0
	return r
## true when the cell (index space of this island, after the crop) is land.
func is_land_at(ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < nx and iz < nz and land[iz * nx + ix] == 1
## SHA-256 over size, land and heights.
func content_hash() -> String:
	return Debug.hash_variant([nx, nz, land, heights_vox, mesa_ids, region_ids, water, water_kind, surface_mat])
## Height colour ramp for the debug view: blue (low) through green and yellow to red (high).
static func ramp_color(h_vox: int) -> Color:
	var t := clampf(float(h_vox - Style.ISLAND_BASE_H) / float(maxi(Style.ISLAND_RAMP_MAX_H - Style.ISLAND_BASE_H, 1)), 0.0, 1.0)
	return Color.from_hsv(lerpf(0.60, 0.0, t), 0.75, 0.95)
@warning_ignore("integer_division")
func print_summary() -> void:
	var parts := PackedStringArray()
	for k in terrace_heights.size():
		parts.append("%d:%d@%d" % [k, terrace_counts[k], terrace_heights[k]])
	print("island: %d x %d cells (cropped, origin +%d,+%d), land %d (%.1f%%), box %d x %d (aspect %.2f)" % [
			nx, nz, crop_origin.x, crop_origin.y, count, 100.0 * count / maxf(nx * nz, 1.0), box.size.x, box.size.y,
			float(box.size.x) / maxf(box.size.y, 1.0)])
	print("island: pieces %d (must be 1), peeled %d, dropped %d, holes filled %d, cleanup rounds %d, border land %d (must be 0)" % [
			components, peeled, dropped, holes, clean_rounds, border_land])
	print("island: terraces idx:cells@height_vox  %s, cells moved by smoothing %d" % [" ".join(parts), merged_cells])
	var mp := PackedStringArray()
	for m in mesa_info.size():
		mp.append("#%d %d cells top %d (rise %d) ledges %d" % [m + 1, mesa_info[m]["cells"], mesa_info[m]["top"], mesa_info[m]["rise"], mesa_info[m]["ledges"]])
	print("island: %d mesas, lowland %d vox: %s" % [mesa_info.size(), lowland_h, " | ".join(mp)])
	var rp := PackedStringArray()
	for r in region_names.size():
		rp.append("%s(%s)" % [region_names[r], Style.REGION_KEY_NAMES[region_centre_kinds[r]]])
	print("island: %d regions: %s" % [region_names.size(), ", ".join(rp)])
	var wn := 0
	var stone_n := 0
	for i in nx * nz:
		wn += water[i]
		if surface_mat[i] == OverworldVoxel.STONE:
			stone_n += 1
	var wp := PackedStringArray()
	for rv in rivers:
		wp.append("#%d len %d, %d cells, width<=%d, mouth %s%s" % [int(rv["index"]) + 1, (rv["path"] as PackedInt32Array).size(), rv["cells"], rv["max_width"],
				str(Vector2i(int(rv["mouth"]) % nx, int(rv["mouth"]) / nx)), " (rim)" if rv["reaches_rim"] else " (NOT rim)"])
	print("island: water %d cells, %d rivers: %s | %d ponds, stone %d cells" % [wn, rivers.size(), " | ".join(wp), ponds.size(), stone_n])
	print("island: hash %s, %.1f ms" % [content_hash().substr(0, 12), build_ms])
# --- stages ----------------------------------------------------------------------------------------
func _lap(stage_name: String, t0: int) -> int:
	var now := Time.get_ticks_usec()
	var ms := float(now - t0) / 1000.0
	stage_ms[stage_name] = ms
	if Config.PRINT_TIMING:
		print("[overworld] island %-10s %8.1f ms" % [stage_name, ms])
	return now
static func _noise(noise_seed: int, freq: float, octaves: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_type = FastNoiseLite.FRACTAL_FBM if octaves > 1 else FastNoiseLite.FRACTAL_NONE
	n.fractal_octaves = octaves
	return n
## Distorted ellipse. Noise is sampled in grid cell coordinates, so the shape does not depend on where the grid sits in the world.
func _make_mask(base_seed: int) -> void:
	var warp_a := _noise(base_seed + 1, Style.ISLAND_WARP_FREQ, 2)
	var warp_b := _noise(base_seed + 2, Style.ISLAND_WARP_FREQ, 2)
	var lobes := _noise(base_seed + 3, 1.0, 2)
	var rag := _noise(base_seed + 4, Style.ISLAND_RAG_FREQ, 2)
	var rx := float(nx) * 0.5 * Style.ISLAND_FILL
	var rz := minf(float(nz) * 0.5 * Style.ISLAND_FILL, rx / Style.ISLAND_ASPECT)
	var cx := float(nx) * 0.5
	var cz := float(nz) * 0.5
	land.resize(nx * nz)
	land.fill(0)
	# The outer ring is always sea, so the mask never meets the border.
	for iz in range(1, nz - 1):
		for ix in range(1, nx - 1):
			var px := float(ix) + 0.5
			var pz := float(iz) + 0.5
			var u := (px - cx) / rx + Style.ISLAND_WARP_AMP * warp_a.get_noise_2d(px, pz)
			var v := (pz - cz) / rz + Style.ISLAND_WARP_AMP * warp_b.get_noise_2d(px, pz)
			var e := sqrt(u * u + v * v)
			var ang := atan2(v, u)
			var lobe := lobes.get_noise_2d(cos(ang) * Style.ISLAND_LOBE_RADIUS, sin(ang) * Style.ISLAND_LOBE_RADIUS)
			var limit := 1.0 + Style.ISLAND_LOBE_AMP * lobe
			var rough := Style.ISLAND_RAG_AMP * rag.get_noise_2d(px, pz)
			if e + rough < limit:
				land[iz * nx + ix] = 1
## Peel thin cells, keep one piece, fill holes; repeat until a round changes nothing.
func _clean_mask() -> void:
	for round_i in Style.ISLAND_CLEAN_ROUNDS:
		var changed := 0
		var p := _peel_thin()
		var d := _keep_largest()
		var h := _fill_holes()
		peeled += p
		dropped += d
		holes += h
		changed = p + d + h
		clean_rounds = round_i + 1
		if changed == 0:
			break
## A land cell stays only when it lies in at least one 2x2 block of land. Removes spurs, 1-wide necks and 1-wide diagonal ridges.
func _peel_thin() -> int:
	var removed := 0
	var out := land.duplicate()
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			if not _in_block(ix, iz):
				out[i] = 0
				removed += 1
	land = out
	return removed
func _on(ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < nx and iz < nz and land[iz * nx + ix] == 1
func _in_block(ix: int, iz: int) -> bool:
	for oz in range(-1, 1):
		for ox in range(-1, 1):
			if _on(ix + ox, iz + oz) and _on(ix + ox + 1, iz + oz) and _on(ix + ox, iz + oz + 1) and _on(ix + ox + 1, iz + oz + 1):
				return true
	return false
## Keeps the biggest 4-connected piece (first found wins a tie). Returns the number of cells removed.
func _keep_largest() -> int:
	var label := _label_pieces()
	var sizes: Array[int] = label["sizes"]
	if sizes.size() <= 1:
		return 0
	var best := 0
	for k in sizes.size():
		if sizes[k] > sizes[best]:
			best = k
	var labels: PackedInt32Array = label["labels"]
	var removed := 0
	for i in nx * nz:
		if land[i] == 1 and labels[i] != best:
			land[i] = 0
			removed += 1
	return removed
## {labels: PackedInt32Array (-1 = sea), sizes: Array[int]}. Pieces are numbered in scan order.
func _label_pieces() -> Dictionary:
	var total := nx * nz
	var labels := PackedInt32Array()
	labels.resize(total)
	labels.fill(-1)
	var sizes: Array[int] = []
	var queue := PackedInt32Array()
	for start in total:
		if land[start] == 0 or labels[start] != -1:
			continue
		var id := sizes.size()
		queue.clear()
		queue.append(start)
		labels[start] = id
		var head := 0
		while head < queue.size():
			var i := queue[head]
			head += 1
			for j in _neighbours4(i):
				if land[j] == 1 and labels[j] == -1:
					labels[j] = id
					queue.append(j)
		sizes.append(queue.size())
	return {"labels": labels, "sizes": sizes}
## Sea cells (4-way) not reachable from the grid border become land. Returns the number of cells filled.
@warning_ignore("integer_division")
func _fill_holes() -> int:
	var total := nx * nz
	var sea := PackedByteArray()
	sea.resize(total)
	var queue := PackedInt32Array()
	for i in total:
		var ix := i % nx
		var iz := i / nx
		if land[i] == 0 and (ix == 0 or iz == 0 or ix == nx - 1 or iz == nz - 1):
			sea[i] = 1
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _neighbours4(i):
			if land[j] == 0 and sea[j] == 0:
				sea[j] = 1
				queue.append(j)
	var filled := 0
	for i in total:
		if land[i] == 0 and sea[i] == 0:
			land[i] = 1
			filled += 1
	return filled
## Cell indices of the (up to 4) neighbours of index i that lie inside the grid.
@warning_ignore("integer_division")
func _neighbours4(i: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var ix := i % nx
	var iz := i / nx
	if ix > 0:
		out.append(i - 1)
	if ix < nx - 1:
		out.append(i + 1)
	if iz > 0:
		out.append(i - nx)
	if iz < nz - 1:
		out.append(i + nx)
	return out
## Base height: swell + hills -> terrace index -> smoothing -> small patches merged -> heights.
func _make_heights(base_seed: int) -> void:
	var total := nx * nz
	# Terrace heights: seeded steps.
	var rng := RandomNumberGenerator.new()
	rng.seed = base_seed ^ 0x7E44
	terrace_heights.clear()
	var h: int = Style.ISLAND_BASE_H
	terrace_heights.append(h)
	for k in range(1, Style.ISLAND_TERRACES):
		h += rng.randi_range(Style.ISLAND_STEP_MIN, Style.ISLAND_STEP_MAX)
		terrace_heights.append(h)
	var dist := _coast_distance()
	var hills := _noise(base_seed + 5, Style.ISLAND_HILL_FREQ, Style.ISLAND_HILL_OCTAVES)
	var warp_x := _noise(base_seed + 6, 0.02, 1)
	var warp_z := _noise(base_seed + 7, 0.02, 1)
	_idx.resize(total)
	_idx.fill(255)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			var d := float(dist[i])
			var sx := float(ix) + 7.0 * warp_x.get_noise_2d(ix, iz)
			var sz := float(iz) + 7.0 * warp_z.get_noise_2d(ix, iz)
			var n01 := hills.get_noise_2d(sx, sz) * 0.5 + 0.5
			var hill := smoothstep(Style.ISLAND_HILL_FROM, Style.ISLAND_HILL_TO, n01) * Style.ISLAND_HILL_AMP
			var calm := smoothstep(0.0, Style.ISLAND_COAST_CALM, d - 1.0)
			var swell := Style.ISLAND_CONT_RISE * smoothstep(0.0, Style.ISLAND_CONT_FALLOFF, d)
			var rel := swell + calm * hill
			var k := 0
			for t in range(terrace_heights.size() - 1, 0, -1):
				if rel >= float(terrace_heights[t] - terrace_heights[0]):
					k = t
					break
			_idx[i] = k
	for _p in Style.ISLAND_SMOOTH_PASSES:
		merged_cells += _smooth_mode()
	merged_cells += _merge_small_patches()
	heights_vox.resize(total)
	heights_vox.fill(-1)
	terrace.resize(total)
	terrace.fill(255)
	for i in total:
		if land[i] == 1:
			terrace[i] = _idx[i]
			heights_vox[i] = terrace_heights[_idx[i]]
## Manhattan distance (4-way) from every cell to the nearest sea cell; 0 on sea, 1 on the rim.
func _coast_distance() -> PackedInt32Array:
	var total := nx * nz
	var dist := PackedInt32Array()
	dist.resize(total)
	dist.fill(-1)
	var queue := PackedInt32Array()
	for i in total:
		if land[i] == 0:
			dist[i] = 0
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _neighbours4(i):
			if dist[j] == -1:
				dist[j] = dist[i] + 1
				queue.append(j)
	return dist
## One 3x3 mode pass over the terrace index (land cells only); a cell keeps its own index unless another one is strictly more common.
func _smooth_mode() -> int:
	var out := _idx.duplicate()
	var counts := PackedInt32Array()
	counts.resize(terrace_heights.size())
	var changed := 0
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			counts.fill(0)
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					if _on(ix + dx, iz + dz):
						counts[_idx[(iz + dz) * nx + ix + dx]] += 1
			var best: int = _idx[i]
			var best_n := counts[best]
			for k in counts.size():
				if counts[k] > best_n:
					best = k
					best_n = counts[k]
			if best != _idx[i]:
				out[i] = best
				changed += 1
	_idx = out
	return changed
## Flat patches (4-connected, same terrace) under ISLAND_MIN_TERRACE_CELLS take the terrace most common along their border
## (ties: the lower one). Two sweeps, because a merge can leave a new small patch.
func _merge_small_patches() -> int:
	var total := nx * nz
	var moved := 0
	var counts := PackedInt32Array()
	counts.resize(terrace_heights.size())
	for _sweep in 2:
		var seen := PackedByteArray()
		seen.resize(total)
		var queue := PackedInt32Array()
		for start in total:
			if land[start] == 0 or seen[start] == 1:
				continue
			queue.clear()
			queue.append(start)
			seen[start] = 1
			counts.fill(0)
			var head := 0
			while head < queue.size():
				var i := queue[head]
				head += 1
				for j in _neighbours4(i):
					if land[j] == 0:
						continue
					if _idx[j] == _idx[start]:
						if seen[j] == 0:
							seen[j] = 1
							queue.append(j)
					else:
						counts[_idx[j]] += 1
			if queue.size() >= Style.ISLAND_MIN_TERRACE_CELLS:
				continue
			var best := -1
			for k in counts.size():
				if counts[k] > 0 and (best == -1 or counts[k] > counts[best]):
					best = k
			if best == -1:
				continue
			for i in queue:
				_idx[i] = best
			moved += queue.size()
	return moved
## Cuts every array to the land box plus one cell of sea.
func _crop() -> void:
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	for iz in nz:
		for ix in nx:
			if land[iz * nx + ix] == 1:
				lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
				hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
	if hi.x < 0:
		return   # no land at all: leave the grid as it is
	var x_from := maxi(lo.x - 1, 0)
	var z_from := maxi(lo.y - 1, 0)
	var x_to := mini(hi.x + 1, nx - 1)
	var z_to := mini(hi.y + 1, nz - 1)
	var new_nx := x_to - x_from + 1
	var new_nz := z_to - z_from + 1
	var new_land := PackedByteArray()
	var new_terrace := PackedByteArray()
	var new_heights := PackedInt32Array()
	new_land.resize(new_nx * new_nz)
	new_terrace.resize(new_nx * new_nz)
	new_heights.resize(new_nx * new_nz)
	for iz in new_nz:
		for ix in new_nx:
			var src := (iz + z_from) * nx + ix + x_from
			var dst := iz * new_nx + ix
			new_land[dst] = land[src]
			new_terrace[dst] = terrace[src]
			new_heights[dst] = heights_vox[src]
	land = new_land
	terrace = new_terrace
	heights_vox = new_heights
	crop_origin = Vector2i(x_from, z_from)
	nx = new_nx
	nz = new_nz
func _measure() -> void:
	count = 0
	border_land = 0
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	terrace_counts.clear()
	for _k in terrace_heights.size():
		terrace_counts.append(0)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				continue
			count += 1
			if ix == 0 or iz == 0 or ix == nx - 1 or iz == nz - 1:
				border_land += 1
			lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
			hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
			terrace_counts[terrace[i]] += 1
	box = Rect2i(lo, hi - lo + Vector2i.ONE) if hi.x >= 0 else Rect2i()
	components = (_label_pieces()["sizes"] as Array).size()
```

=== scripts/run/overworld_layout.gd ===
```gdscript
extends RefCounted
## Grid layout of a RunMap for the overworld: rooms on whole cells, 1-cell-wide corridors with right-angle
## turns. Pure logic, no nodes. The same (RunMap, seed) always gives the same OverworldLayout; the RunMap
## is read-only here. Cells are Vector2i(x, z): x = layer axis, z = column axis. A cell's centre in world
## units is Vector2(x, z) (block centres lie on whole numbers).
const RunMap = preload("res://scripts/run/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
## Id of the start pseudo-room (same as MapLayout.START_ID).
const START_ID := -1
## Index = direction; d ^ 1 is the opposite.
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Door candidates kept per room end (best first); pairs are tried by combined rank.
const _DOOR_TRIES := 8
## Reachable door pairs routed per edge; the cheapest path wins. Stops early on a path within _GOOD_SLACK of
## the straight Manhattan distance between its two exit cells.
const _PAIR_TRIES := 6
const _GOOD_SLACK := 3.0
class OverworldLayout extends RefCounted:
	## node_id -> Vector2: centre of the room's footprint (x = layer axis, y = column axis). Includes the
	## start pseudo-room, id -1. Half-way between cells for rooms with an even side.
	var node_pos := {}
	## node_id -> Rect2i: the room's footprint in whole cells.
	var rooms := {}
	## [{from_id: int, to_id: int, cells: Array[Vector2i], points: PackedVector2Array}]. `cells` run from the
	## from room's door cell to the to room's door cell, each step one orthogonal cell. `points` is the same
	## path as Vector2(cell) (for the view and decor, which read points).
	var roads: Array = []
	## Vector2i(from_id, to_id) of every edge no corridor was found for (a push_warning was raised, nothing is drawn).
	var failed: Array[Vector2i] = []
	## Rect2 over every room cell centre and every corridor cell centre.
	var bounds := Rect2()
	## Layer and column spacing added to the RunTuning values for this layout (0 unless routing had to retry).
	var spacing_extra := 0.0
	## Step 4c. node_id -> Array[Vector3i(x, z, side)]: the doors (footprint edge cell + side, DIRS index) the routed roads use.
	var doors := {}
	## Step 4c, build_from_rooms only. node_id -> Array[{cell, side, exit}]: free door cells of the footprint toward its neighbours,
	## best first, as the router would rank them on an empty grid. Empty for layouts made by build().
	var door_candidates := {}
	## Step 4c, filled by the caller (run_map_view). node_id -> site traits (OverworldFlatten.traits): type, flat height, region, ...
	var traits := {}
@warning_ignore("shadowed_global_identifier")
static func build(map: RunMap, seed: int) -> OverworldLayout:
	var out: OverworldLayout = null
	for attempt in RunTuning.SPACING_RETRIES + 1:
		out = _build_once(map, seed, attempt * RunTuning.SPACING_RETRY_STEP)
		if out.failed.is_empty():
			break
		for e in out.failed:
			push_warning("OverworldLayout: no corridor for edge %d -> %d (spacing +%s)%s" % [e.x, e.y,
					str(out.spacing_extra), "; raising layer and column spacing" if attempt < RunTuning.SPACING_RETRIES else "; giving up, edge not drawn"])
	if "--print-road" in OS.get_cmdline_user_args() and not out.roads.is_empty():
		print(road_debug(out.roads[0]))
	return out
## Step 4c: the same layout contract with the rooms given (node id -> Rect2i footprint in whole cells, START_ID included), e.g. the
## flattened sites. Rooms are not moved or jittered. Edges are routed by the same corridor router as build(), so picking, doors and tokens
## read it unchanged; terrain-aware routing is step 5. A failed edge is in `failed` (push_warning raised) and has no road.
@warning_ignore("shadowed_global_identifier")
static func build_from_rooms(map: RunMap, rooms: Dictionary) -> OverworldLayout:
	var out := OverworldLayout.new()
	var ids: Array = rooms.keys()
	ids.sort()
	for id in ids:
		out.rooms[id] = rooms[id]
	_finish(out, map)
	for e in out.failed:
		push_warning("OverworldLayout: no corridor for edge %d -> %d (rooms given)" % [e.x, e.y])
	# Door candidates per room on an empty grid, toward every room it has an edge with.
	var grid := _Grid.new(out.rooms)
	var nbrs := {}   # room id -> Array of neighbour ids, edge order
	for road in out.roads:
		var a: int = road["from_id"]
		var b: int = road["to_id"]
		var la: Array = nbrs.get(a, [])
		la.append(b)
		nbrs[a] = la
		var lb: Array = nbrs.get(b, [])
		lb.append(a)
		nbrs[b] = lb
	for id in ids:
		var seen := {}
		var list: Array = []
		for oid in nbrs.get(id, []):
			for d in _door_candidates(grid, out.rooms[id], out.rooms[oid], [], id):
				var key := Vector3i(d["cell"].x, d["cell"].y, d["side"])
				if seen.has(key):
					continue
				seen[key] = true
				list.append({"cell": d["cell"], "side": d["side"], "exit": d["exit"]})
		out.door_candidates[id] = list
	return out
## One line: the road's ids and its straight runs as (x,z)->(x,z), e.g. "road 2 -> 5, 14 cells, 3 runs: ...".
static func road_debug(road: Dictionary) -> String:
	var cells: Array[Vector2i] = road["cells"]
	var runs: Array[String] = []
	var run_start := 0
	var i := 1
	while i <= cells.size():
		var turn := i == cells.size() or (i >= 2 and cells[i] - cells[i - 1] != cells[i - 1] - cells[i - 2])
		if turn:
			if i - 1 > run_start:
				runs.append("(%d,%d)->(%d,%d)" % [cells[run_start].x, cells[run_start].y, cells[i - 1].x, cells[i - 1].y])
			run_start = i - 1
		i += 1
	return "road %d -> %d, %d cells, %d runs: %s" % [road["from_id"], road["to_id"], cells.size(), runs.size(), " ".join(runs)]
# --- one layout attempt ------------------------------------------------------------------
@warning_ignore("integer_division")
static func _build_once(map: RunMap, seed: int, extra: float) -> OverworldLayout:
	var out := OverworldLayout.new()
	out.spacing_extra = extra
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ RunTuning.OVERWORLD_SEED_SALT
	# Rooms: layer -> X, column -> Z, plus whole-cell jitter; centre cell snapped, footprint around it.
	var layer_sp := RunTuning.LAYER_SPACING + extra
	var col_sp := RunTuning.COL_SPACING + extra
	var jit: int = RunTuning.JITTER
	var placed: Array[Rect2i] = []
	for n in map.nodes:
		var size: Vector2i = RunTuning.ROOM_SIZES[n.type]
		var cx := roundi(n.layer * layer_sp) + rng.randi_range(-jit, jit)
		var cz := roundi(n.col * col_sp) + rng.randi_range(-jit, jit)
		var rect := Rect2i(Vector2i(cx - size.x / 2, cz - size.y / 2), size)
		var guard := 0
		while guard < 500 and _hits(rect, placed):
			rect.position.y += 1
			guard += 1
		placed.append(rect)
		out.rooms[n.id] = rect
	_add_start_room(out, map)
	return _finish(out, map)
## Everything after the rooms exist: node centres, one road per edge, doors, bounds. Shared by _build_once and build_from_rooms.
static func _finish(out: OverworldLayout, map: RunMap) -> OverworldLayout:
	for id in out.rooms:
		var r: Rect2i = out.rooms[id]
		out.node_pos[id] = Vector2(r.position) + Vector2(r.size - Vector2i.ONE) * 0.5
	# Edges: one road per RunMap edge plus start -> each layer-0 room. Shortest Manhattan distance first,
	# ties by (from_id, to_id), so one RunMap always routes in the same order.
	var edges: Array = []   # [from_id, to_id, distance]
	for n in map.nodes:
		for nid in n.next_ids:
			edges.append([n.id, nid, _edge_len(out, n.id, nid)])
	for id in map.layers[0]:
		edges.append([START_ID, id, _edge_len(out, START_ID, id)])
	edges.sort_custom(func(a: Array, b: Array) -> bool:
		if a[2] != b[2]:
			return a[2] < b[2]
		if a[0] != b[0]:
			return a[0] < b[0]
		return a[1] < b[1])
	var grid := _Grid.new(out.rooms)
	var doors := {}   # room id -> Array[Vector3i(x, z, side)] of doors already used
	for e in edges:
		var road := _route_edge(out, grid, doors, e[0], e[1])
		if road.is_empty():
			out.failed.append(Vector2i(e[0], e[1]))
		else:
			out.roads.append(road)
	out.doors = doors
	# Bounds over room cell centres and corridor cells.
	var first := true
	var b := Rect2()
	for id in out.rooms:
		var r: Rect2i = out.rooms[id]
		var rr := Rect2(Vector2(r.position), Vector2(r.size - Vector2i.ONE))
		b = rr if first else b.merge(rr)
		first = false
	for road in out.roads:
		for p: Vector2 in road["points"]:
			b = b.expand(p)
	out.bounds = b
	return out
## The starting platform: START_GAP empty cells before the layer-0 rooms on X, centred on their average Z.
@warning_ignore("integer_division")
static func _add_start_room(out: OverworldLayout, map: RunMap) -> void:
	var ids: Array[int] = map.layers[0]
	var min_x := 1 << 30
	var sum_cz := 0.0
	for id in ids:
		var r: Rect2i = out.rooms[id]
		min_x = mini(min_x, r.position.x)
		sum_cz += r.position.y + r.size.y * 0.5
	var size: Vector2i = RunTuning.START_SIZE
	out.rooms[START_ID] = Rect2i(Vector2i(min_x - RunTuning.START_GAP - size.x,
			roundi(sum_cz / ids.size() - size.y * 0.5)), size)
static func _hits(r: Rect2i, placed: Array[Rect2i]) -> bool:
	var grown := r.grow(RunTuning.ROOM_MARGIN)
	for p in placed:
		if grown.intersects(p):
			return true
	return false
@warning_ignore("integer_division")
static func _center_cell(r: Rect2i) -> Vector2i:
	return r.position + r.size / 2
static func _edge_len(out: OverworldLayout, from_id: int, to_id: int) -> int:
	var d := _center_cell(out.rooms[from_id]) - _center_cell(out.rooms[to_id])
	return absi(d.x) + absi(d.y)
# --- corridors ---------------------------------------------------------------------------
## Routes one edge door to door. {} = no route. Reachable door pairs are tried by combined rank (closest doors
## first), up to _PAIR_TRIES of them, and the cheapest path is kept, so a taken door never forces a wrap-around
## when another door gives a direct road. A pair whose exit cells are not connected is skipped without A*. The
## search box is the two rooms plus CORRIDOR_SEARCH_PAD; when it finds nothing the whole grid is searched.
static func _route_edge(out: OverworldLayout, grid: _Grid, doors: Dictionary, from_id: int, to_id: int) -> Dictionary:
	var ra: Rect2i = out.rooms[from_id]
	var rb: Rect2i = out.rooms[to_id]
	var cand_a := _door_candidates(grid, ra, rb, doors.get(from_id, []), from_id)
	var cand_b := _door_candidates(grid, rb, ra, doors.get(to_id, []), to_id)
	var local := ra.merge(rb).grow(RunTuning.CORRIDOR_SEARCH_PAD).intersection(grid.box)
	var boxes: Array[Rect2i] = [local]
	if local != grid.box:
		boxes.append(grid.box)
	# Pass 0: corridors never share a cell. Pass 1 (only when pass 0 finds nothing, e.g. an earlier road wrapped
	# round a room and sealed it in): a cell of another corridor may be crossed at +CORRIDOR_CROSS_COST.
	for pass_i in 2:
		grid.allow_cross = pass_i == 1
		var road := _route_in_boxes(out, grid, doors, from_id, to_id, boxes, cand_a, cand_b)
		if not road.is_empty():
			if pass_i == 1:
				push_warning("OverworldLayout: edge %d -> %d crosses another corridor (no free route)" % [from_id, to_id])
			grid.allow_cross = false
			return road
	grid.allow_cross = false
	return {}
static func _route_in_boxes(out: OverworldLayout, grid: _Grid, doors: Dictionary, from_id: int, to_id: int,
		boxes: Array[Rect2i], cand_a: Array[Dictionary], cand_b: Array[Dictionary]) -> Dictionary:
	for box in boxes:
		var comp := grid.components(box)
		var best_cost := INF
		var best_path: Array[Vector2i] = []
		var best_da := {}
		var best_db := {}
		var tried := 0
		var done := false
		for s in range(0, 2 * _DOOR_TRIES - 1):
			if done:
				break
			for i in _DOOR_TRIES:
				var j := s - i
				if j < 0 or j >= _DOOR_TRIES or i >= cand_a.size() or j >= cand_b.size():
					continue
				var da: Dictionary = cand_a[i]
				var db: Dictionary = cand_b[j]
				var out_a: Vector2i = da["exit"] + DIRS[da["side"]]
				var out_b: Vector2i = db["exit"] + DIRS[db["side"]]
				if not box.has_point(out_a) or not box.has_point(out_b):
					continue
				if comp[grid.box_index(box, out_a)] != comp[grid.box_index(box, out_b)]:
					continue
				var path := _astar(grid, box, da["exit"], da["side"], db["exit"], from_id, to_id)
				if path.is_empty():
					continue
				tried += 1
				if grid.last_cost < best_cost:
					best_cost = grid.last_cost
					best_path = path
					best_da = da
					best_db = db
				var ideal := absi(da["exit"].x - db["exit"].x) + absi(da["exit"].y - db["exit"].y)
				if best_cost <= ideal + _GOOD_SLACK or tried >= _PAIR_TRIES:
					done = true
					break
		if best_path.is_empty():
			continue
		var cells: Array[Vector2i] = [best_da["cell"]]
		cells.append_array(best_path)
		cells.append(best_db["cell"])
		grid.add_corridor(best_path)
		var ta: Array = doors.get(from_id, [])
		ta.append(Vector3i(best_da["cell"].x, best_da["cell"].y, best_da["side"]))
		doors[from_id] = ta
		var tb: Array = doors.get(to_id, [])
		tb.append(Vector3i(best_db["cell"].x, best_db["cell"].y, best_db["side"]))
		doors[to_id] = tb
		var pts := PackedVector2Array()
		for c in cells:
			pts.append(Vector2(c))
		return {"from_id": from_id, "to_id": to_id, "cells": cells, "points": pts}
	return {}
## Footprint edge cells of `room` that can be a door toward `other`: [{cell, side, exit}], closest first.
## The exit is the cell just outside the footprint in direction DIRS[side]; the road runs from exit to exit.
## Doors are (cell, side): a corner cell of a small room can serve two sides, but a (cell, side) is used once, and
## a cell that is not a door yet always ranks before one that is. The exit must be a free cell of the room's own border and
## the cell beyond it must be open, so every road runs straight out of its door for two cells before it may turn.
static func _door_candidates(grid: _Grid, room: Rect2i, other: Rect2i, taken: Array, room_id: int) -> Array[Dictionary]:
	var o := room.position
	var e := room.position + room.size - Vector2i.ONE
	var target := _center_cell(other)
	var list: Array[Dictionary] = []
	for side in 4:
		var cells: Array[Vector2i] = []
		match side:
			0:
				for z in range(o.y, e.y + 1):
					cells.append(Vector2i(e.x, z))
			1:
				for z in range(o.y, e.y + 1):
					cells.append(Vector2i(o.x, z))
			2:
				for x in range(o.x, e.x + 1):
					cells.append(Vector2i(x, e.y))
			_:
				for x in range(o.x, e.x + 1):
					cells.append(Vector2i(x, o.y))
		for c in cells:
			if taken.has(Vector3i(c.x, c.y, side)):
				continue
			var ex := c + DIRS[side]
			if not grid.exit_ok(ex, room_id) or not grid.open(ex + DIRS[side]):
				continue
			var d := absi(ex.x - target.x) + absi(ex.y - target.y)
			var reused := 0
			for k: Vector3i in taken:
				if k.x == c.x and k.y == c.y:
					reused = 1
			list.append({"cell": c, "side": side, "exit": ex, "dist": d, "reused": reused})
	# Stable sort: Array.sort_custom is not stable, so break ties by the insertion index.
	for i in list.size():
		list[i]["i"] = i
	list.sort_custom(func(p: Dictionary, q: Dictionary) -> bool:
		if p["reused"] != q["reused"]:
			return p["reused"] < q["reused"]
		if p["dist"] != q["dist"]:
			return p["dist"] < q["dist"]
		return p["i"] < q["i"])
	return list.slice(0, _DOOR_TRIES)
## 2D A* over (cell, heading), 4-connected, no reversing. Step 1, a turn +CORRIDOR_TURN_COST, a cell next to
## another corridor +CORRIDOR_NEAR_COST, a cell next to another room's border (not one of its two ends)
## +CORRIDOR_ROOM_NEAR_COST, a cell of another corridor (only while the grid allows crossing) +CORRIDOR_CROSS_COST.
## Never enters a footprint, a room's border (except the start and goal exit
## cells) or a corridor cell.
## Returns the cells from `start` to `goal` (both included), or [] when there is no route.
@warning_ignore("integer_division")
static func _astar(grid: _Grid, box: Rect2i, start: Vector2i, start_dir: int, goal: Vector2i, a_id: int, b_id: int) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	if not box.has_point(start) or not box.has_point(goal):
		return none
	var w := box.size.x
	var turn := RunTuning.CORRIDOR_TURN_COST
	var near_cost := RunTuning.CORRIDOR_NEAR_COST
	var hug_cost := RunTuning.CORRIDOR_ROOM_NEAR_COST
	var cross_cost := RunTuning.CORRIDOR_CROSS_COST
	var states := box.size.x * box.size.y * 4
	var g := PackedFloat32Array()
	g.resize(states)
	g.fill(INF)
	var parent := PackedInt32Array()
	parent.resize(states)
	var closed := PackedByteArray()
	closed.resize(states)
	var start_key := (((start.y - box.position.y) * w + (start.x - box.position.x)) << 2) | start_dir
	g[start_key] = 0.0
	parent[start_key] = -1
	var heap := _Heap.new()
	heap.push(float(absi(start.x - goal.x) + absi(start.y - goal.y)), start_key)
	var goal_key := -1
	while not heap.is_empty():
		var key := heap.pop()
		if closed[key] == 1:
			continue
		closed[key] = 1
		var pd := key & 3
		var idx := key >> 2
		var cx := idx % w + box.position.x
		var cz := idx / w + box.position.y
		if cx == goal.x and cz == goal.y:
			goal_key = key
			break
		var cur_g: float = g[key]
		for d in 4:
			if d == (pd ^ 1):
				continue
			var nc := Vector2i(cx + DIRS[d].x, cz + DIRS[d].y)
			if not box.has_point(nc) or not (nc == goal or grid.open(nc)):
				continue
			var cost := 1.0
			if d != pd:
				cost += turn
			if grid.is_near(nc):
				cost += near_cost
			if grid.is_used(nc):
				cost += cross_cost
			var hug := grid.hugged_room(nc)
			if hug != 0 and hug != a_id + 2 and hug != b_id + 2:
				cost += hug_cost
			var nkey := (((nc.y - box.position.y) * w + (nc.x - box.position.x)) << 2) | d
			var ng := cur_g + cost
			if closed[nkey] == 1 or g[nkey] <= ng:
				continue
			g[nkey] = ng
			parent[nkey] = key
			heap.push(ng + float(absi(nc.x - goal.x) + absi(nc.y - goal.y)), nkey)
	if goal_key < 0:
		return none
	grid.last_cost = g[goal_key]
	var cells: Array[Vector2i] = []
	var k: int = goal_key
	while k != -1:
		var i := k >> 2
		cells.append(Vector2i(i % w + box.position.x, i / w + box.position.y))
		k = parent[k]
	cells.reverse()
	return cells
## Blocked and costed cells for all edges of one layout: footprints, room borders, finished corridors.
@warning_ignore("integer_division")
class _Grid extends RefCounted:
	var box := Rect2i()
	## Cost of the path the last successful _astar returned.
	var last_cost := 0.0
	## True during the crossing pass: open() then accepts cells of finished corridors.
	var allow_cross := false
	var _w := 0
	var _fp := PackedByteArray()      # 1 = inside a footprint
	var _owner := PackedInt32Array()  # room id + 2 of the border (1 cell around a footprint) the cell is in, 0 = none
	var _used := PackedByteArray()    # 1 = cell of a finished corridor
	var _near := PackedByteArray()    # 1 = 4-adjacent to a cell of a finished corridor
	var _hug := PackedInt32Array()    # room id + 2 whose border this open cell touches (4-adjacent), 0 = none
	func _init(rooms: Dictionary) -> void:
		var first := true
		for id in rooms:
			var r: Rect2i = rooms[id]
			box = r if first else box.merge(r)
			first = false
		# Room: ring + search pad on every side so a road can go round the outside.
		box = box.grow(RunTuning.CORRIDOR_SEARCH_PAD + RunTuning.ROAD_ROOM_CLEARANCE)
		_w = box.size.x
		var n := box.size.x * box.size.y
		_fp.resize(n)
		_owner.resize(n)
		_used.resize(n)
		_near.resize(n)
		_hug.resize(n)
		for id in rooms:
			var r: Rect2i = rooms[id]
			var ring := r.grow(RunTuning.ROAD_ROOM_CLEARANCE)
			for x in range(ring.position.x, ring.end.x):
				for z in range(ring.position.y, ring.end.y):
					_owner[_i(Vector2i(x, z))] = id + 2
			for x in range(r.position.x, r.end.x):
				for z in range(r.position.y, r.end.y):
					_fp[_i(Vector2i(x, z))] = 1
		# Open cells right outside a border: the outward cells of the doors, and the lane roads would hug.
		for id in rooms:
			var ring: Rect2i = (rooms[id] as Rect2i).grow(RunTuning.ROAD_ROOM_CLEARANCE)
			for x in range(ring.position.x - 1, ring.end.x + 1):
				for z in range(ring.position.y - 1, ring.end.y + 1):
					var c := Vector2i(x, z)
					if box.has_point(c) and not ring.has_point(c) and _hug[_i(c)] == 0:
						_hug[_i(c)] = id + 2
	func _i(c: Vector2i) -> int:
		return (c.y - box.position.y) * _w + (c.x - box.position.x)
	## Free for any road: inside the grid, not in a footprint, not in a room's border, and not a corridor cell
	## unless `allow_cross` (no merging).
	func open(c: Vector2i) -> bool:
		if not box.has_point(c):
			return false
		var i := _i(c)
		return _fp[i] == 0 and (_used[i] == 0 or allow_cross) and _owner[i] == 0
	func is_used(c: Vector2i) -> bool:
		return _used[_i(c)] == 1
	## A cell of room `room_id`'s own border that no corridor uses yet: where a road may leave that room.
	func exit_ok(c: Vector2i, room_id: int) -> bool:
		if not box.has_point(c):
			return false
		var i := _i(c)
		return _fp[i] == 0 and _used[i] == 0 and _owner[i] == room_id + 2
	## Index of cell `c` in an array laid out over `b` (row by row along x).
	func box_index(b: Rect2i, c: Vector2i) -> int:
		return (c.y - b.position.y) * b.size.x + (c.x - b.position.x)
	## Label of the 4-connected region of open cells each cell of `b` is in (0 = not open).
	func components(b: Rect2i) -> PackedInt32Array:
		var w := b.size.x
		var comp := PackedInt32Array()
		comp.resize(w * b.size.y)
		var label := 0
		for i in comp.size():
			if comp[i] != 0:
				continue
			var c0 := Vector2i(i % w + b.position.x, i / w + b.position.y)
			if not open(c0):
				continue
			label += 1
			comp[i] = label
			var stack: Array[int] = [i]
			while not stack.is_empty():
				var cur: int = stack.pop_back()
				var cc := Vector2i(cur % w + b.position.x, cur / w + b.position.y)
				for d in 4:
					var nc: Vector2i = cc + DIRS[d]
					if not b.has_point(nc):
						continue
					var ni := box_index(b, nc)
					if comp[ni] == 0 and open(nc):
						comp[ni] = label
						stack.append(ni)
		return comp
	## Room id + 2 of a room whose border this cell touches, 0 = none.
	func hugged_room(c: Vector2i) -> int:
		return _hug[_i(c)]
	func is_near(c: Vector2i) -> bool:
		return _near[_i(c)] == 1
	func add_corridor(cells: Array[Vector2i]) -> void:
		for c in cells:
			_used[_i(c)] = 1
		for c in cells:
			for d in 4:
				var nc: Vector2i = c + DIRS[d]
				if box.has_point(nc):
					_near[_i(nc)] = 1
## Min-heap of int keys by (priority, insertion order): equal priorities pop in push order.
class _Heap extends RefCounted:
	var _f: Array[float] = []
	var _s: Array[int] = []
	var _k: Array[int] = []
	var _seq := 0
	func is_empty() -> bool:
		return _k.is_empty()
	func _less(i: int, j: int) -> bool:
		return _f[i] < _f[j] or (_f[i] == _f[j] and _s[i] < _s[j])
	func _swap(i: int, j: int) -> void:
		var f := _f[i]
		_f[i] = _f[j]
		_f[j] = f
		var s := _s[i]
		_s[i] = _s[j]
		_s[j] = s
		var k := _k[i]
		_k[i] = _k[j]
		_k[j] = k
	func push(f: float, key: int) -> void:
		_f.append(f)
		_s.append(_seq)
		_k.append(key)
		_seq += 1
		var i := _k.size() - 1
		while i > 0:
			var p := (i - 1) >> 1
			if not _less(i, p):
				break
			_swap(i, p)
			i = p
	func pop() -> int:
		var top := _k[0]
		var n := _k.size() - 1
		_swap(0, n)
		_f.pop_back()
		_s.pop_back()
		_k.pop_back()
		var i := 0
		while true:
			var l := 2 * i + 1
			var r := l + 1
			var m := i
			if l < n and _less(l, m):
				m = l
			if r < n and _less(r, m):
				m = r
			if m == i:
				break
			_swap(i, m)
			i = m
		return top
```

=== scripts/run/overworld_mesas.gd ===
```gdscript
class_name OverworldMesas
extends RefCounted
## Step 2b: mesas + regions, run by OverworldIsland.build() on the finished island (mask + terraces). Pure logic, no nodes.
## Sees only the island arrays, never rooms, nodes or paths. Noise seeds = island seed ^ Style.MESA_SALT.
## Tunables: data/run/overworld_style.gd, MESA_* and REGION_*.
##
## Mesas: 2-4 (MESA_COUNT_*). The first sits near the east end (boss side), the others use farthest-point sampling over
## seeded candidates, so they spread out. Each is a warped ellipse (sized from the island box), clipped to land that is at
## least MESA_COAST_MARGIN cells from the sea, cleaned to one piece with no thin cells, and kept at least MESA_GAP cells
## from every other mesa (the gap is the river valley). Top = lowland + MESA_RISE_MIN..MAX voxels, one flat height, vertical
## faces. 0-MESA_LEDGE_MAX ledges per mesa: a 2 cell wide band along the rim over one arc, MESA_LEDGE_DROP_MIN..MAX lower.
##
## Lowland = terrace 0. Non-mesa ground is capped at a hill terrace (the highest one that keeps every mesa MESA_OVER_HILL
## voxels taller), and ground within MESA_VALLEY_R cells of a mesa is capped at MESA_VALLEY_TERRACE, so mesas are the tallest
## massing and valleys run between them. Terrace values are discrete, so every height step stays 0 or >= ISLAND_STEP_MIN.
##
## Regions: 6-9 centres, each tagged with one of the 6 kinds (Style.REGION_*), all 6 kinds always present. Every land cell
## belongs to the nearest centre (warped distance + a kind bias: mesa cells favour RUINED_HILL, rims favour CLIFF_TERRACES,
## non-mesa ground avoids RUINED_HILL). Output goes into the island: mesa_ids, mesa_info, region_ids, region_kinds,
## region_names, region_centres, region_centre_kinds, lowland_h.
const Style = preload("res://data/run/overworld_style.gd")
const Config = preload("res://data/run/overworld_debug_config.gd")
var _isl: OverworldIsland
var _nx := 0
var _nz := 0
var _total := 0
var _rng := RandomNumberGenerator.new()
var _seed := 0
var _coast := PackedInt32Array()    # 4-way distance to the nearest sea cell, 1 on the rim
var _edge := PackedInt32Array()     # mesa cells: 4-way distance to the nearest non-mesa cell (1 = rim); 0 elsewhere
var _dmesa := PackedInt32Array()    # all cells: 4-way distance to the nearest mesa cell, 0 on a mesa; -1 when there is none
var _mesa := PackedByteArray()      # 0 = none, 1.. = mesa number
var _lowland := 0
var _covered := PackedByteArray()   # per mesa number: 1 once a RUINED_HILL / CLIFF_TERRACES centre sits on it
## Runs on `isl` (already cropped and measured). Changes isl.heights_vox, isl.terrace, isl.terrace_counts and fills the mesa
## and region fields.
static func apply(isl: OverworldIsland, base_seed: int) -> void:
	var m := OverworldMesas.new()
	m._run(isl, base_seed)
func _run(isl: OverworldIsland, base_seed: int) -> void:
	_isl = isl
	_nx = isl.nx
	_nz = isl.nz
	_total = _nx * _nz
	_seed = base_seed ^ Style.MESA_SALT
	_rng.seed = _seed
	_lowland = isl.terrace_heights[mini(Style.MESA_VALLEY_TERRACE, isl.terrace_heights.size() - 1)]
	isl.lowland_h = _lowland
	var t := Time.get_ticks_usec()
	_coast = _dist(isl.land, 0)
	_mesa.resize(_total)
	_mesa.fill(0)
	_dmesa.resize(_total)
	_dmesa.fill(-1)
	isl.mesa_info.clear()
	_place_mesas()
	t = isl._lap("mesas", t)
	_apply_heights()
	t = isl._lap("mesa_heights", t)
	_assign_regions()
	isl._lap("regions", t)
	isl.mesa_ids = _mesa
# --- mesas -----------------------------------------------------------------------------------------
func _place_mesas() -> void:
	var box := _isl.box
	var count := _rng.randi_range(Style.MESA_COUNT_MIN, Style.MESA_COUNT_MAX)
	var centres: Array[Vector2] = []
	var radii: Array[float] = []
	for k in count:
		var rx := maxf(Style.MESA_MIN_R, float(box.size.x) * Style.MESA_RX_FRAC * _rng.randf_range(0.85, 1.15))
		var rz := maxf(Style.MESA_MIN_R, float(box.size.y) * Style.MESA_RZ_FRAC * _rng.randf_range(0.85, 1.15))
		var warp_a := _noise(_seed + 10 + k * 3, Style.MESA_WARP_FREQ)
		var warp_b := _noise(_seed + 11 + k * 3, Style.MESA_WARP_FREQ)
		var rag := _noise(_seed + 12 + k * 3, Style.MESA_WARP_FREQ * 2.2)
		var done := false
		var scale := 1.0
		for _attempt in 3:
			var best := PackedInt32Array()
			var best_score := -1.0e20
			for _try in Style.MESA_TRIES:
				var c := _candidate(k, box)
				var ci := int(c.y) * _nx + int(c.x)
				if _isl.land[ci] == 0 or _coast[ci] < Style.MESA_COAST_MARGIN + 2:
					continue
				var score := float(_coast[ci]) * 0.1
				if k > 0:
					var mind := 1.0e9
					for j in centres.size():
						mind = minf(mind, c.distance_to(centres[j]) - radii[j])
					score = mind
				if score <= best_score:
					continue
				var cells := _raster(c, rx * scale, rz * scale, warp_a, warp_b, rag)
				if cells.is_empty():
					continue
				best = cells
				best_score = score
			if not best.is_empty():
				var id := _commit(best, k)
				var cx := 0.0
				var cz := 0.0
				for i in best:
					cx += float(i % _nx)
					cz += float(i / _nx)
				centres.append(Vector2(cx / best.size(), cz / best.size()))
				radii.append(0.5 * (rx + rz) * scale)
				_isl.mesa_info[id - 1]["centre"] = Vector2i(roundi(centres[-1].x), roundi(centres[-1].y))
				_isl.mesa_info[id - 1]["radius"] = radii[-1]
				done = true
				break
			scale *= 0.8
		if not done and Config.PRINT_TIMING:
			print("[overworld] mesa %d: no room, skipped" % k)
## Candidate centre for mesa k: the first one in the east part of the island, the others anywhere.
func _candidate(k: int, box: Rect2i) -> Vector2:
	var fx := _rng.randf_range(0.72, 0.88) if k == 0 else _rng.randf_range(0.10, 0.90)
	var fz := _rng.randf_range(0.30, 0.70) if k == 0 else _rng.randf_range(0.12, 0.88)
	return Vector2(floorf(box.position.x + fx * box.size.x), floorf(box.position.y + fz * box.size.y))
## Cells of a warped ellipse around c, clipped and cleaned. Empty when it does not fit (too small after the clip, or closer
## than MESA_GAP to a placed mesa).
func _raster(c: Vector2, rx: float, rz: float, warp_a: FastNoiseLite, warp_b: FastNoiseLite, rag: FastNoiseLite) -> PackedInt32Array:
	var mask := PackedByteArray()
	mask.resize(_total)
	var x_lo := maxi(int(c.x - rx * 1.6), 1)
	var x_hi := mini(int(c.x + rx * 1.6), _nx - 2)
	var z_lo := maxi(int(c.y - rz * 1.6), 1)
	var z_hi := mini(int(c.y + rz * 1.6), _nz - 2)
	var any_mesa := _has_mesa()
	var n := 0
	for iz in range(z_lo, z_hi + 1):
		for ix in range(x_lo, x_hi + 1):
			var i := iz * _nx + ix
			if _isl.land[i] == 0 or _mesa[i] != 0 or _coast[i] < Style.MESA_COAST_MARGIN:
				continue
			var px := float(ix) + 0.5
			var pz := float(iz) + 0.5
			var u := (px - c.x) / rx + Style.MESA_WARP_AMP * warp_a.get_noise_2d(px, pz)
			var v := (pz - c.y) / rz + Style.MESA_WARP_AMP * warp_b.get_noise_2d(px, pz)
			if sqrt(u * u + v * v) + Style.MESA_RAG_AMP * rag.get_noise_2d(px, pz) < 1.0:
				if any_mesa and _dmesa[i] >= 0 and _dmesa[i] < Style.MESA_GAP:
					return PackedInt32Array()
				mask[i] = 1
				n += 1
	var nominal := PI * rx * rz
	if float(n) < Style.MESA_MIN_FILL * nominal:
		return PackedInt32Array()
	for _r in 3:
		n -= _peel(mask)
	n -= _keep_largest(mask)
	if float(n) < Style.MESA_MIN_FILL * nominal:
		return PackedInt32Array()
	var cells := PackedInt32Array()
	for i in _total:
		if mask[i] == 1:
			cells.append(i)
	return cells
func _has_mesa() -> bool:
	return not _isl.mesa_info.is_empty()
## Marks `cells` as mesa k + 1 and refreshes the distance fields. Returns the mesa number.
func _commit(cells: PackedInt32Array, k: int) -> int:
	var id := _isl.mesa_info.size() + 1
	for i in cells:
		_mesa[i] = id
	var rise := _rng.randi_range(Style.MESA_RISE_MIN, Style.MESA_RISE_MAX)
	_isl.mesa_info.append({"cells": cells.size(), "rise": rise, "top": 0, "ledges": 0, "index": k})
	var on := PackedByteArray()
	on.resize(_total)
	for i in _total:
		on[i] = 1 if _mesa[i] != 0 else 0
	_dmesa = _dist(on, 1)
	return id
## A mesa cell stays only when it lies in a 2x2 block of cells of the same mask. Returns the number removed.
func _peel(mask: PackedByteArray) -> int:
	var out := mask.duplicate()
	var removed := 0
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if mask[i] == 0:
				continue
			if not _in_block(mask, ix, iz):
				out[i] = 0
				removed += 1
	for i in _total:
		mask[i] = out[i]
	return removed
func _on(mask: PackedByteArray, ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < _nx and iz < _nz and mask[iz * _nx + ix] == 1
func _in_block(mask: PackedByteArray, ix: int, iz: int) -> bool:
	for oz in range(-1, 1):
		for ox in range(-1, 1):
			if _on(mask, ix + ox, iz + oz) and _on(mask, ix + ox + 1, iz + oz) and _on(mask, ix + ox, iz + oz + 1) and _on(mask, ix + ox + 1, iz + oz + 1):
				return true
	return false
## Keeps the biggest 4-connected piece of the mask (first found wins a tie). Returns the number of cells removed.
func _keep_largest(mask: PackedByteArray) -> int:
	var label := PackedInt32Array()
	label.resize(_total)
	label.fill(-1)
	var sizes: Array[int] = []
	var queue := PackedInt32Array()
	for start in _total:
		if mask[start] == 0 or label[start] != -1:
			continue
		var id := sizes.size()
		queue.clear()
		queue.append(start)
		label[start] = id
		var head := 0
		while head < queue.size():
			var i := queue[head]
			head += 1
			for j in _nb4(i):
				if mask[j] == 1 and label[j] == -1:
					label[j] = id
					queue.append(j)
		sizes.append(queue.size())
	if sizes.size() <= 1:
		return 0
	var best := 0
	for k in sizes.size():
		if sizes[k] > sizes[best]:
			best = k
	var removed := 0
	for i in _total:
		if mask[i] == 1 and label[i] != best:
			mask[i] = 0
			removed += 1
	return removed
# --- heights ---------------------------------------------------------------------------------------
func _apply_heights() -> void:
	var isl := _isl
	var th := isl.terrace_heights
	# Highest terrace that still leaves every mesa MESA_OVER_HILL voxels taller at the largest rise.
	var hill_cap := 0
	for k in th.size():
		if th[k] <= _lowland + Style.MESA_RISE_MAX - Style.MESA_OVER_HILL:
			hill_cap = k
	hill_cap = maxi(hill_cap, mini(Style.MESA_VALLEY_TERRACE, th.size() - 1))
	var valley_cap := mini(Style.MESA_VALLEY_TERRACE, th.size() - 1)
	var hill_top: int = th[hill_cap]
	for i in _total:
		if isl.land[i] == 0 or _mesa[i] != 0:
			continue
		var k: int = mini(isl.terrace[i], hill_cap)
		if _dmesa[i] >= 0 and _dmesa[i] <= Style.MESA_VALLEY_R:
			k = mini(k, valley_cap)
		isl.terrace[i] = k
		isl.heights_vox[i] = th[k]
	# Mesa tops.
	for m in isl.mesa_info.size():
		var info: Dictionary = isl.mesa_info[m]
		var top := maxi(_lowland + int(info["rise"]), hill_top + Style.MESA_OVER_HILL)
		info["top"] = top
		info["rise"] = top - _lowland
	for i in _total:
		if _mesa[i] != 0:
			isl.heights_vox[i] = int(isl.mesa_info[_mesa[i] - 1]["top"])
			isl.terrace[i] = 255
	var on := PackedByteArray()
	on.resize(_total)
	for i in _total:
		on[i] = 1 if _mesa[i] != 0 else 0
	_edge = _dist(on, 0)
	for i in _total:
		if _mesa[i] == 0:
			_edge[i] = 0
	_ledges()
	for k in isl.terrace_counts.size():
		isl.terrace_counts[k] = 0
	for i in _total:
		if isl.land[i] == 1 and isl.terrace[i] != 255:
			isl.terrace_counts[isl.terrace[i]] += 1
## 0..MESA_LEDGE_MAX ledges per mesa: rim band (MESA_LEDGE_W cells) over one arc, lowered by MESA_LEDGE_DROP_MIN..MAX.
## Skipped when the ledge would sit less than ISLAND_STEP_MIN above the lowland. Pieces without a 2x2 block go back to the top.
func _ledges() -> void:
	var isl := _isl
	for m in isl.mesa_info.size():
		var info: Dictionary = isl.mesa_info[m]
		var centre: Vector2i = info["centre"]
		var top: int = info["top"]
		var n_ledges := _rng.randi_range(1, Style.MESA_LEDGE_MAX)
		var made := 0
		for _l in n_ledges:
			var drop := _rng.randi_range(Style.MESA_LEDGE_DROP_MIN, Style.MESA_LEDGE_DROP_MAX)
			var a0 := _rng.randf_range(-PI, PI)
			if top - drop - _lowland < Style.ISLAND_STEP_MIN:
				continue
			var mask := PackedByteArray()
			mask.resize(_total)
			for i in _total:
				if _mesa[i] != m + 1 or _edge[i] > Style.MESA_LEDGE_W or isl.heights_vox[i] != top:
					continue
				var ang := atan2(float(i / _nx - centre.y), float(i % _nx - centre.x))
				if absf(wrapf(ang - a0, -PI, PI)) <= Style.MESA_LEDGE_ARC * 0.5 and not _next_to_lower(i, top):
					mask[i] = 1
			for _r in 2:
				_peel(mask)
			var got := 0
			for i in _total:
				if mask[i] == 1:
					isl.heights_vox[i] = top - drop
					got += 1
			if got > 0:
				made += 1
		info["ledges"] = made
## true when a 4-way neighbour of cell i is a ledge (a height other than `top` on the same mesa). Keeps two ledges of different
## drops from touching, so no step is smaller than ISLAND_STEP_MIN.
func _next_to_lower(i: int, top: int) -> bool:
	for j in _nb4(i):
		if _mesa[j] == _mesa[i] and _isl.heights_vox[j] != top:
			return true
	return false
# --- regions ---------------------------------------------------------------------------------------
func _assign_regions() -> void:
	var isl := _isl
	_covered.resize(isl.mesa_info.size() + 1)
	_covered.fill(0)
	var land_cells := PackedInt32Array()
	for i in _total:
		if isl.land[i] == 1:
			land_cells.append(i)
	var target := _rng.randi_range(Style.REGION_COUNT_MIN, Style.REGION_COUNT_MAX)
	var kinds: Array[int] = [Style.REGION_RUINED_HILL, Style.REGION_CLIFF_TERRACES, Style.REGION_VILLAGE_BASIN,
			Style.REGION_RIVER_VALLEY, Style.REGION_DEEP_FOREST, Style.REGION_LAVENDER_GROVE]
	var extra: Array[int] = [Style.REGION_DEEP_FOREST, Style.REGION_LAVENDER_GROVE, Style.REGION_RIVER_VALLEY,
			Style.REGION_VILLAGE_BASIN, Style.REGION_RUINED_HILL, Style.REGION_DEEP_FOREST, Style.REGION_LAVENDER_GROVE]
	# One RUINED_HILL / CLIFF_TERRACES centre per mesa at least (the first two are in the base list).
	for m in maxi(_isl.mesa_info.size() - 2, 0):
		kinds.append(Style.REGION_RUINED_HILL if m % 2 == 0 else Style.REGION_CLIFF_TERRACES)
	while kinds.size() < target:
		kinds.append(extra[_rng.randi_range(0, extra.size() - 1)])
	var centres: Array[Vector2i] = []
	var centre_cells: Array[int] = []
	for kind in kinds:
		var cell := _pick_centre(kind, land_cells, centre_cells)
		if _mesa[cell] != 0 and (kind == Style.REGION_RUINED_HILL or kind == Style.REGION_CLIFF_TERRACES):
			_covered[_mesa[cell]] = 1
		centre_cells.append(cell)
		centres.append(Vector2i(cell % _nx, cell / _nx))
	isl.region_centres = centres
	isl.region_centre_kinds = kinds
	# Names: each kind's list shuffled once, handed out in centre order.
	var pools: Array = []
	for k in Style.REGION_KIND_NAMES.size():
		var list: Array = (Style.REGION_KIND_NAMES[k] as Array).duplicate()
		for a in range(list.size() - 1, 0, -1):
			var b := _rng.randi_range(0, a)
			var tmp: Variant = list[a]
			list[a] = list[b]
			list[b] = tmp
		pools.append(list)
	var used: Array[int] = [0, 0, 0, 0, 0, 0]
	isl.region_names.clear()
	for kind in kinds:
		var pool: Array = pools[kind]
		isl.region_names.append(str(pool[used[kind] % pool.size()]))
		used[kind] += 1
	# Voronoi with warped distance and kind bias.
	var wx := _noise(_seed + 40, Style.REGION_WARP_FREQ)
	var wz := _noise(_seed + 41, Style.REGION_WARP_FREQ)
	isl.region_ids.resize(_total)
	isl.region_ids.fill(-1)
	isl.region_kinds.resize(_total)
	isl.region_kinds.fill(255)
	for i in land_cells:
		var ix := i % _nx
		var iz := i / _nx
		var p := Vector2(float(ix) + Style.REGION_WARP_AMP * wx.get_noise_2d(ix, iz), float(iz) + Style.REGION_WARP_AMP * wz.get_noise_2d(ix, iz))
		var best := -1
		var best_c := 1.0e20
		for r in centres.size():
			var c := p.distance_to(Vector2(centres[r])) + _bias(kinds[r], i)
			if c < best_c:
				best_c = c
				best = r
		isl.region_ids[i] = best
		isl.region_kinds[i] = kinds[best]
	for r in centres.size():
		var ci: int = centre_cells[r]
		isl.region_ids[ci] = r
		isl.region_kinds[ci] = kinds[r]
## Cost added to the distance from a cell to a centre of `kind`.
func _bias(kind: int, i: int) -> float:
	var on_mesa := _mesa[i] != 0
	if on_mesa:
		if kind == Style.REGION_RUINED_HILL:
			return -Style.REGION_BIAS if _edge[i] >= 3 else 0.0
		if kind == Style.REGION_CLIFF_TERRACES:
			return -Style.REGION_BIAS if _edge[i] <= Style.MESA_LEDGE_W else 0.0
		return Style.REGION_MESA_PENALTY
	if kind == Style.REGION_RUINED_HILL:
		return Style.REGION_RUIN_LOW_PENALTY
	if kind == Style.REGION_CLIFF_TERRACES and (_dmesa[i] < 0 or _dmesa[i] > Style.MESA_VALLEY_R):
		return Style.REGION_BIAS
	return 0.0
## Best sampled cell for a centre of `kind`; rules loosen (relax 0..2) until some sample qualifies.
func _pick_centre(kind: int, land_cells: PackedInt32Array, taken: Array[int]) -> int:
	var samples := PackedInt32Array()
	for _s in Style.REGION_TRIES:
		samples.append(land_cells[_rng.randi_range(0, land_cells.size() - 1)])
	for relax in 3:
		var best := -1
		var best_s := -1.0e20
		for i in samples:
			if taken.has(i):
				continue
			var s := _eligible(kind, i, relax)
			if s < -1.0e19:
				continue
			var mind := Style.REGION_SPACING_CAP
			for c in taken:
				mind = minf(mind, Vector2(i % _nx, i / _nx).distance_to(Vector2(c % _nx, c / _nx)))
			s += Style.REGION_SPACING_W * mind + _rng.randf() * Style.REGION_JITTER
			if s > best_s:
				best_s = s
				best = i
		if best >= 0:
			return best
	return land_cells[0]
## Score of cell i as a centre of `kind`, -1e20 when it does not qualify.
func _eligible(kind: int, i: int, relax: int) -> float:
	var NO := -1.0e20
	var mesa := _mesa[i] != 0
	var dm := _dmesa[i]
	var co := _coast[i]
	match kind:
		Style.REGION_RUINED_HILL:
			if mesa and (_edge[i] >= 3 or relax >= 1):
				return float(_edge[i]) * 0.3 + _cover_bonus(i)
			return 0.0 if relax >= 2 else NO
		Style.REGION_CLIFF_TERRACES:
			if mesa and (_edge[i] <= Style.MESA_LEDGE_W or relax >= 1):
				return _cover_bonus(i)
			return 0.0 if relax >= 2 else NO
		Style.REGION_RIVER_VALLEY:
			if mesa:
				return NO
			var lo := 3 if relax == 0 else 2
			var hi := 6 if relax == 0 else 9
			if relax < 2 and (dm < lo or dm > hi or co < 3):
				return NO
			return -_between(i) * 3.0
		Style.REGION_VILLAGE_BASIN:
			if mesa:
				return NO
			var need_d := 4 if relax == 0 else 2
			var need_c := 6 if relax == 0 else 4
			if relax < 2 and (dm < need_d or co < need_c):
				return NO
			return _flat_fraction(i, 4) * 12.0
		Style.REGION_LAVENDER_GROVE:
			if mesa:
				return NO
			if relax == 0 and (dm < 3 or co < 4):
				return NO
			return 0.0
		_:
			if mesa:
				return NO
			var need := 6 if relax == 0 else 3
			if relax < 2 and (dm < need or co < 4):
				return NO
			return float(dm) * 0.5
	return NO
## Bonus for a mesa cell whose mesa has no RUINED_HILL / CLIFF_TERRACES centre yet.
func _cover_bonus(i: int) -> float:
	return 100.0 if _mesa[i] != 0 and _covered[_mesa[i]] == 0 else 0.0
## Sum of the two smallest (distance to mesa centre / mesa radius): small between two mesas.
func _between(i: int) -> float:
	var p := Vector2(i % _nx, i / _nx)
	var g1 := 1.0e9
	var g2 := 1.0e9
	for info: Dictionary in _isl.mesa_info:
		var g := p.distance_to(Vector2(info["centre"] as Vector2i)) / maxf(float(info["radius"]), 1.0)
		if g < g1:
			g2 = g1
			g1 = g
		elif g < g2:
			g2 = g
	if g2 > 1.0e8:
		g2 = g1 + 1.0
	return g1 + g2
## Share of land cells in the (2r+1)^2 window around i with the same height as i.
func _flat_fraction(i: int, r: int) -> float:
	var ix := i % _nx
	var iz := i / _nx
	var h := _isl.heights_vox[i]
	var same := 0
	var all := 0
	for dz in range(-r, r + 1):
		for dx in range(-r, r + 1):
			all += 1
			var jx := ix + dx
			var jz := iz + dz
			if jx >= 0 and jz >= 0 and jx < _nx and jz < _nz and _isl.heights_vox[jz * _nx + jx] == h:
				same += 1
	return float(same) / float(all)
# --- helpers ---------------------------------------------------------------------------------------
static func _noise(noise_seed: int, freq: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_type = FastNoiseLite.FRACTAL_NONE
	return n
## 4-way distance from the nearest cell whose mask value is `source_value` (0 on the sources). -1 when there is no source.
func _dist(mask: PackedByteArray, source_value: int) -> PackedInt32Array:
	var d := PackedInt32Array()
	d.resize(_total)
	d.fill(-1)
	var queue := PackedInt32Array()
	for i in _total:
		if mask[i] == source_value:
			d[i] = 0
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _nb4(i):
			if d[j] == -1:
				d[j] = d[i] + 1
				queue.append(j)
	return d
func _nb4(i: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var ix := i % _nx
	var iz := i / _nx
	if ix > 0:
		out.append(i - 1)
	if ix < _nx - 1:
		out.append(i + 1)
	if iz > 0:
		out.append(i - _nx)
	if iz < _nz - 1:
		out.append(i + _nx)
	return out
```

=== scripts/run/overworld_paths.gd ===
```gdscript
extends RefCounted
## Step 5a: terrain-aware A* for the RunMap edges. Pure logic (RefCounted), no nodes, no class_name (use preload). No voxel changes.
## Input: the flattened island terrain (heights_vox, land, water, biomes, region_kinds), the RunMap (read-only) and the layout of the
## placed sites (rooms = footprints). Output per edge: the cell list door to door + a class, in the road structure run_map_view reads.
## Search: 4-direction A* over (cell, heading), all door cells of the from footprint are start states, all door cells of the to
## footprint are goals, so the best door pair is found by the search itself.
## Class: always TRAIL (the wide ROAD class is no longer assigned). Routing order is unchanged,
## each shortest centre-to-centre first, ties by (from_id, to_id), so later paths merge into earlier ones.
## Costs (data/run/overworld_paths.gd): step 1; rise per voxel (small cheap, stair expensive); rise above MAX_STAIR_RISE forbidden in
## the strict pass; water never entered cell by cell, only crossed by a straight bridge move of <= MAX_BRIDGE_SPAN cells; forest / rock
## terms; turn penalty; cells of earlier paths cost REUSE_MULT; other nodes' footprints are blocked, their ring costs extra.
## Passes per edge, first that finds a path wins: 0 strict (local box, then whole grid), 1 long rises allowed (kind LONG, step 5c
## turns them into tunnels / switchbacks), 2 long bridges too. An edge no pass routes keeps the old corridor road (flag "fallback").
## Road dictionary (superset of OverworldLayout.roads): {from_id, to_id, cells, points, class, kinds, rises, cost, fallback}.
## cells run door cell (inside the from footprint) .. door cell (inside the to footprint), every step one orthogonal cell, bridge cells
## included. kinds / rises are parallel to cells: kind of the step INTO that cell (KIND_*), height change in voxels.
## No random numbers: same terrain + RunMap + sites = same paths.
const Cfg = preload("res://data/run/overworld_paths.gd")
const Style = preload("res://data/run/overworld_style.gd")
const RunMapScript = preload("res://scripts/run/run_map.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")
const START_ID := -1
## Index = direction; d ^ 1 is the opposite (same order as OverworldLayout.DIRS).
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const CLASS_ROAD := 0
const CLASS_TRAIL := 1
const CLASS_NAMES: Array[String] = ["ROAD", "TRAIL"]
const KIND_FLAT := 0
const KIND_STAIR := 1
const KIND_BRIDGE := 2
const KIND_LONG := 3
const KIND_NAMES: Array[String] = ["flat", "stair", "bridge", "long"]
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var build_ms := 0.0
var seed_used := 0
## Routed roads in routing order (roads first, then trails). One per RunMap edge (+ START -> each layer-0 node).
var roads: Array = []
## Per road, same order: {from_id, to_id, class, len, cost, ms, expanded, pass, box, stairs, bridges, bridge_cells, long_cells, fallback}.
var edges: Array = []
## Vector2i(from_id, to_id) of every edge that has no road at all (not even the old corridor).
var failed: Array[Vector2i] = []
## node id -> Array[Vector3i(x, z, side)]: door cell + outward side (DIRS index) of every road end.
var doors := {}
var bounds := Rect2()
var dbg := DebugScript.new()
var _rooms := {}
var _h := PackedInt32Array()
var _land := PackedByteArray()
var _water := PackedByteArray()
var _fp := PackedInt32Array()      # node id + 2 of the footprint the cell is in, 0 = none
var _ring := PackedInt32Array()    # node id + 2 of the footprint whose ring (FOREIGN_RING_CELLS) the cell is in, 0 = none
var _extra := PackedFloat32Array() # per cell terrain term (forest, rock)
var _used := PackedByteArray()     # 0 = no path, 1 = a road, 2 = a trail uses the cell
var _door_uses := {}               # Vector2i door cell -> paths that leave by it
## `t` = OverworldTerrain.Terrain (island mode, after OverworldFlatten), `map` = RunMap, `layout` = OverworldLayout of the sites
## (rooms + the old roads, kept as the fallback). Changes nothing; call apply_to(layout) to swap the layout's roads.
static func route(t: Object, map: RefCounted, layout: RefCounted, p_seed: int) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/run/overworld_paths.gd") as GDScript).new()
	r.seed_used = p_seed
	r.dbg.stage_begin("paths")
	r._run(t, map, layout)
	r.dbg.stage_end("paths")
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
## Replaces layout.roads / doors / bounds / failed with this result. node_pos, rooms, door_candidates and traits stay.
func apply_to(layout: RefCounted) -> void:
	layout.roads = roads
	layout.doors = doors
	layout.bounds = bounds
	layout.failed = failed
# --- public read API ------------------------------------------------------------------------------------------------------
## Edges routed by A* (not the fallback corridor).
func routed_count() -> int:
	var n := 0
	for e in edges:
		if not bool(e["fallback"]):
			n += 1
	return n
## One line per edge: class, length, cost, what the path crosses, which pass found it, search size and time.
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var total_ms := 0.0
	for e in edges:
		total_ms += float(e["ms"])
		out.append("path %d -> %d %s len %d cost %.1f stairs %d bridges %d (%d cells) long %d, pass %d %s, %d expanded, %.2f ms%s" % [
				e["from_id"], e["to_id"], CLASS_NAMES[int(e["class"])], e["len"], e["cost"], e["stairs"], e["bridges"], e["bridge_cells"],
				e["long_cells"], e["pass"], e["box"], e["expanded"], e["ms"], "  FALLBACK (old corridor)" if bool(e["fallback"]) else ""])
	out.append("paths: %d edges, %d routed by A*, %d failed, A* %.1f ms total" % [edges.size(), routed_count(), failed.size(), total_ms])
	return out
func content_hash() -> String:
	var flat: Array = []
	for r in roads:
		flat.append([r["from_id"], r["to_id"], r["class"], r["cells"], r["kinds"], r["rises"], r["fallback"]])
	flat.append(failed)
	return DebugScript.hash_variant(flat)
## Rule violations re-checked from the terrain arrays and the layout. Empty = all rules hold. Fallback roads are reported, not checked.
func check(t: Object, map: RefCounted) -> Array[String]:
	var bad: Array[String] = []
	for r in roads:
		var a: int = r["from_id"]
		var b: int = r["to_id"]
		var tag := "%d -> %d: " % [a, b]
		if bool(r["fallback"]):
			bad.append(tag + "no A* path, old corridor kept")
			continue
		var cells: Array[Vector2i] = r["cells"]
		var kinds: PackedByteArray = r["kinds"]
		var cls := _class_for(map, a, b)
		if int(r["class"]) != cls:
			bad.append(tag + "class %s, expected %s" % [CLASS_NAMES[int(r["class"])], CLASS_NAMES[cls]])
		var ra: Rect2i = _rooms[a]
		var rb: Rect2i = _rooms[b]
		if cells.size() < 3 or not ra.has_point(cells[0]) or not rb.has_point(cells[cells.size() - 1]):
			bad.append(tag + "does not run door to door")
			continue
		for i in cells.size():
			var c: Vector2i = cells[i]
			var ix := c.x - x0
			var iz := c.y - z0
			if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
				bad.append(tag + "cell (%d,%d) outside the grid" % [c.x, c.y])
				continue
			var ci := iz * nx + ix
			if i > 0:
				var d := c - cells[i - 1]
				if absi(d.x) + absi(d.y) != 1:
					bad.append(tag + "step %d is not one orthogonal cell" % i)
			var f := _fp[ci]
			if f != 0 and not ((i == 0 and f == a + 2) or (i == cells.size() - 1 and f == b + 2)):
				bad.append(tag + "cell (%d,%d) inside the footprint of node %d" % [c.x, c.y, f - 2])
			if _land[ci] == 0 and _water[ci] == 0:
				bad.append(tag + "cell (%d,%d) is not land" % [c.x, c.y])
			if _water[ci] == 1 and kinds[i] != KIND_BRIDGE:
				bad.append(tag + "water cell (%d,%d) without a bridge" % [c.x, c.y])
			if _water[ci] == 0 and kinds[i] == KIND_BRIDGE:
				bad.append(tag + "dry cell (%d,%d) marked bridge" % [c.x, c.y])
		# Bridge runs: straight, <= the relaxed span, dry banks of similar height.
		var b0 := 1
		while b0 < cells.size():
			if kinds[b0] != KIND_BRIDGE:
				b0 += 1
				continue
			var b1 := b0
			while b1 + 1 < cells.size() and kinds[b1 + 1] == KIND_BRIDGE:
				b1 += 1
			var dir := cells[b0] - cells[b0 - 1]
			if b1 + 1 >= cells.size() or cells[b1 + 1] - cells[b1] != dir:
				bad.append(tag + "bridge at step %d is not straight / has no far bank" % b0)
			for bk in range(b0 + 1, b1 + 1):
				if cells[bk] - cells[bk - 1] != dir:
					bad.append(tag + "bridge at step %d turns" % b0)
					break
			if b1 - b0 + 1 > Cfg.MAX_BRIDGE_SPAN_RELAXED:
				bad.append(tag + "bridge span %d > %d" % [b1 - b0 + 1, Cfg.MAX_BRIDGE_SPAN_RELAXED])
			if b1 + 1 < cells.size():
				var h0 := _h[(cells[b0 - 1].y - z0) * nx + (cells[b0 - 1].x - x0)]
				var h1 := _h[(cells[b1 + 1].y - z0) * nx + (cells[b1 + 1].x - x0)]
				if absi(h1 - h0) > Cfg.BRIDGE_MAX_DH:
					bad.append(tag + "bridge banks differ by %d voxels" % absi(h1 - h0))
			b0 = b1 + 1
		var rises: PackedInt32Array = r["rises"]
		for i2 in cells.size():
			var ar := absi(rises[i2])
			if ar > Cfg.TUNNEL_MAX_RISE or (ar > Cfg.MAX_STAIR_RISE and kinds[i2] != KIND_LONG):
				bad.append(tag + "rise %d at step %d" % [ar, i2])
	return bad
# --- build ----------------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _run(t: Object, map: RefCounted, layout: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	var total := nx * nz
	_h = t.heights_vox
	_land = t.land
	_water = t.water
	_rooms = layout.rooms
	var ids: Array = _rooms.keys()
	ids.sort()
	_fp.resize(total)
	_ring.resize(total)
	_used.resize(total)
	_extra.resize(total)
	for id in ids:
		var id_i: int = id
		var r: Rect2i = _rooms[id_i]
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz:
					_fp[iz * nx + ix] = id_i + 2
	for id in ids:
		var id_i: int = id
		var g: Rect2i = (_rooms[id_i] as Rect2i).grow(Cfg.FOREIGN_RING_CELLS)
		for z in range(g.position.y, g.end.y):
			for x in range(g.position.x, g.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz and _fp[iz * nx + ix] == 0 and _ring[iz * nx + ix] == 0:
					_ring[iz * nx + ix] = id_i + 2
	var biomes: PackedByteArray = t.biomes
	var kinds: PackedByteArray = t.region_kinds
	for i in total:
		var e := 0.0
		if biomes.size() == total:
			if biomes[i] == Style.FOREST:
				e += Cfg.FOREST_COST
			elif biomes[i] == Style.ROCK:
				e += Cfg.ROCK_COST
		if kinds.size() == total and kinds[i] == Style.REGION_DEEP_FOREST:
			e += Cfg.DEEP_FOREST_EXTRA
		_extra[i] = e
	# Edges: every RunMap edge plus START -> each layer-0 node, roads before trails, short before long, then by ids.
	var list: Array[Dictionary] = []
	for n in map.nodes:
		var from_id: int = n.id
		for nid in n.next_ids:
			var to_id: int = nid
			list.append({"a": from_id, "b": to_id})
	for nid in map.layers[0]:
		var to_id0: int = nid
		list.append({"a": START_ID, "b": to_id0})
	for e in list:
		var ca := _centre(_rooms[e["a"]])
		var cb := _centre(_rooms[e["b"]])
		e["cls"] = _class_for(map, e["a"], e["b"])
		e["len"] = absi(ca.x - cb.x) + absi(ca.y - cb.y)
	list.sort_custom(func(p: Dictionary, q: Dictionary) -> bool:
		if p["cls"] != q["cls"]:
			return p["cls"] < q["cls"]
		if p["len"] != q["len"]:
			return p["len"] < q["len"]
		if p["a"] != q["a"]:
			return p["a"] < q["a"]
		return p["b"] < q["b"])
	var old := {}
	for r in layout.roads:
		old[Vector2i(r["from_id"], r["to_id"])] = r
	for e in list:
		var a: int = e["a"]
		var b: int = e["b"]
		var cls: int = e["cls"]
		var t0 := Time.get_ticks_usec()
		var res := _route_edge(a, b, cls)
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		var road := {}
		var fallback := false
		if not res.is_empty():
			var path: Array[Vector2i] = res["path"]
			road = _make_road(a, b, cls, path, float(res["cost"]), false)
			_mark_used(path, cls)
		else:
			var key := Vector2i(a, b)
			if old.has(key):
				var oc: Array[Vector2i] = (old[key] as Dictionary)["cells"]
				road = _make_road(a, b, cls, oc, 0.0, true)
				fallback = true
				push_warning("OverworldPaths: no A* path for edge %d -> %d, old corridor kept" % [a, b])
			else:
				failed.append(Vector2i(a, b))
				push_warning("OverworldPaths: no path and no corridor for edge %d -> %d" % [a, b])
		if road.is_empty():
			continue
		roads.append(road)
		var kinds_r: PackedByteArray = road["kinds"]
		var st := 0
		var br := 0
		var brc := 0
		var lg := 0
		for i in kinds_r.size():
			if kinds_r[i] == KIND_STAIR:
				st += 1
			elif kinds_r[i] == KIND_LONG:
				lg += 1
			elif kinds_r[i] == KIND_BRIDGE:
				brc += 1
				if i == 0 or kinds_r[i - 1] != KIND_BRIDGE:
					br += 1
		edges.append({"from_id": a, "to_id": b, "class": cls, "len": (road["cells"] as Array).size(), "cost": road["cost"], "ms": ms,
				"expanded": int(res.get("expanded", 0)), "pass": int(res.get("pass", -1)), "box": String(res.get("box", "-")),
				"stairs": st, "bridges": br, "bridge_cells": brc, "long_cells": lg, "fallback": fallback})
	_collect_doors()
	_compute_bounds()
## Path of one edge, {} when no pass finds one. {path, cost, expanded, pass, box}.
func _route_edge(a: int, b: int, cls: int) -> Dictionary:
	var ra: Rect2i = _rooms[a]
	var rb: Rect2i = _rooms[b]
	var grid := Rect2i(x0, z0, nx, nz)
	var local := ra.merge(rb).grow(Cfg.BOX_PAD).intersection(grid)
	var passes: Array[Vector2i] = [
		Vector2i(Cfg.MAX_STAIR_RISE, Cfg.MAX_BRIDGE_SPAN),
		Vector2i(Cfg.TUNNEL_MAX_RISE, Cfg.MAX_BRIDGE_SPAN),
		Vector2i(Cfg.TUNNEL_MAX_RISE, Cfg.MAX_BRIDGE_SPAN_RELAXED),
	]
	var expanded := 0
	for pi in passes.size():
		for bi in 2:
			if bi == 1 and local == grid:
				continue
			var res := _search(a, b, passes[pi].x, passes[pi].y, local if bi == 0 else grid)
			expanded += int(res.get("expanded", 0))
			if res.has("path"):
				res["expanded"] = expanded
				res["pass"] = pi
				res["box"] = "local" if bi == 0 else "grid"
				return res
	return {}
## A* from every door cell of `a` to every door cell of `b`, inside `box` (world cells). {} = no path, else {path, cost, expanded}.
@warning_ignore("integer_division")
func _search(a_id: int, b_id: int, rise_max: int, span_max: int, box: Rect2i) -> Dictionary:
	var ra: Rect2i = _rooms[a_id]
	var rb: Rect2i = _rooms[b_id]
	var bx0 := box.position.x - x0
	var bz0 := box.position.y - z0
	var bx1 := box.end.x - 1 - x0
	var bz1 := box.end.y - 1 - z0
	var rbx0 := rb.position.x - x0
	var rbx1 := rb.end.x - 1 - x0
	var rbz0 := rb.position.y - z0
	var rbz1 := rb.end.y - 1 - z0
	var hmin := Cfg.STEP_COST * minf(1.0, Cfg.REUSE_MULT)
	var states := nx * nz * 4
	var g := PackedFloat32Array()
	g.resize(states)
	g.fill(INF)
	var parent := PackedInt32Array()
	parent.resize(states)
	var closed := PackedByteArray()
	closed.resize(states)
	# Goals: door cells of b with the entry directions they accept (a door on side s is entered moving in direction s ^ 1).
	var goal := {}
	for side in 4:
		for c in _edge_cells(rb, side):
			var ci := (c.y - z0) * nx + (c.x - x0)
			goal[ci] = int(goal.get(ci, 0)) | (1 << (side ^ 1))
	var heap := _Heap.new()
	for side in 4:
		for c in _edge_cells(ra, side):
			var e := c + DIRS[side]
			var ex := e.x - x0
			var ez := e.y - z0
			if ex < bx0 or ex > bx1 or ez < bz0 or ez > bz1:
				continue
			var ei := ez * nx + ex
			var ci := (c.y - z0) * nx + (c.x - x0)
			if not _walk(ei) or absi(_h[ei] - _h[ci]) > rise_max:
				continue
			var key := ei * 4 + side
			var g0 := Cfg.DOOR_REUSE_COST * float(int(_door_uses.get(c, 0)))
			g[key] = g0
			parent[key] = -1
			var dx0 := maxi(maxi(rbx0 - ex, ex - rbx1), 0)
			var dz0 := maxi(maxi(rbz0 - ez, ez - rbz1), 0)
			heap.push(g0 + float(dx0 + dz0) * hmin, key)
	var goal_key := -1
	var expanded := 0
	while not heap.is_empty():
		var key := heap.pop()
		if closed[key] == 1:
			continue
		closed[key] = 1
		expanded += 1
		var pd := key & 3
		var idx := key >> 2
		if _fp[idx] == b_id + 2 and ((int(goal.get(idx, 0)) >> pd) & 1) == 1:
			goal_key = key
			break
		var ix := idx % nx
		var iz := idx / nx
		var cur_g: float = g[key]
		var cur_h := _h[idx]
		for d in 4:
			if d == (pd ^ 1):
				continue
			var jx := ix + DIRS[d].x
			var jz := iz + DIRS[d].y
			if jx < bx0 or jx > bx1 or jz < bz0 or jz > bz1:
				continue
			var j := jz * nx + jx
			var add := 0.0
			if _fp[j] != 0:
				# Only a door of the goal footprint, entered the right way.
				if _fp[j] != b_id + 2 or ((int(goal.get(j, 0)) >> d) & 1) == 0:
					continue
				var ar0 := absi(_h[j] - cur_h)
				if ar0 > rise_max:
					continue
				add = Cfg.STEP_COST + _rise_cost(ar0)
			elif _water[j] == 1:
				# Bridge: straight over 1..span_max water cells onto dry land.
				var span := 0
				var kx := jx
				var kz := jz
				while kx >= bx0 and kx <= bx1 and kz >= bz0 and kz <= bz1 and _water[kz * nx + kx] == 1:
					span += 1
					if span > span_max:
						break
					kx += DIRS[d].x
					kz += DIRS[d].y
				if span > span_max or kx < bx0 or kx > bx1 or kz < bz0 or kz > bz1:
					continue
				var l := kz * nx + kx
				if not _walk(l) or absi(_h[l] - cur_h) > Cfg.BRIDGE_MAX_DH:
					continue
				j = l
				add = Cfg.BRIDGE_BASE_COST + float(span) * Cfg.BRIDGE_CELL_COST
				if _used[l] == 0:
					add += _extra[l]
			elif _land[j] == 0 or _h[j] < 0:
				continue
			else:
				var ar := absi(_h[j] - cur_h)
				if ar > rise_max:
					continue
				if _used[j] != 0:
					add = (Cfg.STEP_COST + _rise_cost(ar)) * Cfg.REUSE_MULT
				else:
					add = Cfg.STEP_COST + _rise_cost(ar) + _extra[j]
					var ro := _ring[j]
					if ro != 0 and ro - 2 != a_id and ro - 2 != b_id:
						add += Cfg.FOREIGN_RING_COST
			if d != pd:
				add += Cfg.TURN_COST
			var nkey := j * 4 + d
			var ng := cur_g + add
			if closed[nkey] == 1 or g[nkey] <= ng:
				continue
			g[nkey] = ng
			parent[nkey] = key
			var hx := j % nx
			var hz := j / nx
			var dxh := maxi(maxi(rbx0 - hx, hx - rbx1), 0)
			var dzh := maxi(maxi(rbz0 - hz, hz - rbz1), 0)
			heap.push(ng + float(dxh + dzh) * hmin, nkey)
	if goal_key < 0:
		return {"expanded": expanded}
	var seq: Array[int] = []
	var k := goal_key
	while k != -1:
		seq.append(k)
		k = parent[k]
	seq.reverse()
	var cells: Array[Vector2i] = []
	var root: int = seq[0]
	var ri := root >> 2
	var root_cell := Vector2i(ri % nx + x0, ri / nx + z0)
	cells.append(root_cell - DIRS[root & 3])
	cells.append(root_cell)
	for s in range(1, seq.size()):
		var si: int = seq[s] >> 2
		var c := Vector2i(si % nx + x0, si / nx + z0)
		var prev: Vector2i = cells[cells.size() - 1]
		var step := c - prev
		var dist := absi(step.x) + absi(step.y)
		if dist > 1:
			# A bridge move: the water cells in between.
			var u := Vector2i(signi(step.x), signi(step.y))
			for m in range(1, dist):
				cells.append(prev + u * m)
		cells.append(c)
	return {"path": cells, "cost": float(g[goal_key]), "expanded": expanded}
func _rise_cost(a: int) -> float:
	if a == 0:
		return 0.0
	if a <= Cfg.RISE_SMALL_MAX:
		return float(a) * Cfg.RISE_SMALL_COST
	if a <= Cfg.MAX_STAIR_RISE:
		return float(Cfg.RISE_SMALL_MAX) * Cfg.RISE_SMALL_COST + float(a - Cfg.RISE_SMALL_MAX) * Cfg.RISE_LARGE_COST + Cfg.RISE_LARGE_BASE
	return Cfg.TUNNEL_BASE_COST + float(a) * Cfg.TUNNEL_COST
## Dry land, not in any footprint.
func _walk(i: int) -> bool:
	return _land[i] == 1 and _water[i] == 0 and _h[i] >= 0 and _fp[i] == 0
## Footprint edge cells on `side` (the cells a door can be; the exit is the cell one step further in DIRS[side]).
static func _edge_cells(r: Rect2i, side: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var ex := r.end.x - 1
	var ez := r.end.y - 1
	match side:
		0:
			for z in range(r.position.y, ez + 1):
				cells.append(Vector2i(ex, z))
		1:
			for z in range(r.position.y, ez + 1):
				cells.append(Vector2i(r.position.x, z))
		2:
			for x in range(r.position.x, ex + 1):
				cells.append(Vector2i(x, ez))
		_:
			for x in range(r.position.x, ex + 1):
				cells.append(Vector2i(x, r.position.y))
	return cells
@warning_ignore("integer_division")
static func _centre(r: Rect2i) -> Vector2i:
	return r.position + r.size / 2
func _class_for(map: RefCounted, a: int, b: int) -> int:
	# Wide roads are gone: every edge is a 1-cell trail (CLASS_ROAD stays defined but is never assigned).
	return CLASS_TRAIL
func _is_story(map: RefCounted, id: int) -> bool:
	if id == START_ID:
		return true
	var ty: int = map.nodes[id].type
	return ty == RunMapScript.NodeType.CAMPFIRE or ty == RunMapScript.NodeType.SHOP or ty == RunMapScript.NodeType.BOSS
func _idx(c: Vector2i) -> int:
	var ix := c.x - x0
	var iz := c.y - z0
	if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
		return -1
	return iz * nx + ix
func _make_road(a: int, b: int, cls: int, cells: Array[Vector2i], cost: float, fallback: bool) -> Dictionary:
	var kinds := PackedByteArray()
	kinds.resize(cells.size())
	var rises := PackedInt32Array()
	rises.resize(cells.size())
	var prev := -1
	for i in cells.size():
		var ci := _idx(cells[i])
		if ci < 0:
			prev = -1
			continue
		if i > 0 and _water[ci] == 1:
			kinds[i] = KIND_BRIDGE
			continue
		if prev >= 0 and i > 0:
			var dh := _h[ci] - _h[prev]
			rises[i] = dh
			var ad := absi(dh)
			kinds[i] = KIND_FLAT if ad == 0 else (KIND_STAIR if ad <= Cfg.MAX_STAIR_RISE else KIND_LONG)
		prev = ci
	var pts := PackedVector2Array()
	for c in cells:
		pts.append(Vector2(c))
	return {"from_id": a, "to_id": b, "cells": cells, "points": pts, "class": cls, "kinds": kinds, "rises": rises, "cost": cost, "fallback": fallback}
func _mark_used(cells: Array[Vector2i], cls: int) -> void:
	var mark := 1 if cls == CLASS_ROAD else 2
	for i in cells.size():
		var ci := _idx(cells[i])
		if ci < 0 or _fp[ci] != 0:
			continue
		if _used[ci] == 0 or mark < int(_used[ci]):
			_used[ci] = mark
	_door_uses[cells[0]] = int(_door_uses.get(cells[0], 0)) + 1
	_door_uses[cells[cells.size() - 1]] = int(_door_uses.get(cells[cells.size() - 1], 0)) + 1
## doors: for every road end the door cell and its outward side (towards the first / last path cell).
func _collect_doors() -> void:
	doors.clear()
	for r in roads:
		var cells: Array[Vector2i] = r["cells"]
		if cells.size() < 2:
			continue
		_add_door(int(r["from_id"]), cells[0], cells[1] - cells[0])
		_add_door(int(r["to_id"]), cells[cells.size() - 1], cells[cells.size() - 2] - cells[cells.size() - 1])
func _add_door(id: int, cell: Vector2i, outward: Vector2i) -> void:
	var side := DIRS.find(outward)
	if side < 0:
		return
	var key := Vector3i(cell.x, cell.y, side)
	var list: Array = doors.get(id, [])
	if not list.has(key):
		list.append(key)
	doors[id] = list
## Rect2 over every room cell centre and every path cell (the OverworldLayout.bounds convention).
func _compute_bounds() -> void:
	var first := true
	var b := Rect2()
	var ids: Array = _rooms.keys()
	ids.sort()
	for id in ids:
		var r: Rect2i = _rooms[id]
		var rr := Rect2(Vector2(r.position), Vector2(r.size - Vector2i.ONE))
		b = rr if first else b.merge(rr)
		first = false
	for r in roads:
		for p: Vector2 in r["points"]:
			b = b.expand(p)
	bounds = b
## Min-heap of int keys by (priority, insertion order): equal priorities pop in push order.
class _Heap extends RefCounted:
	var _f: Array[float] = []
	var _s: Array[int] = []
	var _k: Array[int] = []
	var _seq := 0
	func is_empty() -> bool:
		return _k.is_empty()
	func _less(i: int, j: int) -> bool:
		return _f[i] < _f[j] or (_f[i] == _f[j] and _s[i] < _s[j])
	func _swap(i: int, j: int) -> void:
		var f := _f[i]
		_f[i] = _f[j]
		_f[j] = f
		var s := _s[i]
		_s[i] = _s[j]
		_s[j] = s
		var k := _k[i]
		_k[i] = _k[j]
		_k[j] = k
	func push(f: float, key: int) -> void:
		_f.append(f)
		_s.append(_seq)
		_k.append(key)
		_seq += 1
		var i := _k.size() - 1
		while i > 0:
			var p := (i - 1) >> 1
			if not _less(i, p):
				break
			_swap(i, p)
			i = p
	func pop() -> int:
		var top := _k[0]
		var n := _k.size() - 1
		_swap(0, n)
		_f.pop_back()
		_s.pop_back()
		_k.pop_back()
		var i := 0
		while true:
			var l := 2 * i + 1
			var r := l + 1
			var m := i
			if l < n and _less(l, m):
				m = l
			if r < n and _less(r, m):
				m = r
			if m == i:
				break
			_swap(i, m)
			i = m
		return top
```

=== scripts/run/overworld_pathvox.gd ===
```gdscript
extends RefCounted
## Step 5b: roads, trails and stairs as voxel columns. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## Input: the flattened island terrain (heights_vox, land, water), the routed paths (OverworldPaths result, step 5a) and the layout of the
## placed sites (rooms = footprints). Output: a column plan the voxel terrain applies (OverworldVoxelTerrain reads it from the terrain meta
## "path_plan"), a floor height per path voxel (tokens follow it), and a flat ribbon mesh per road for the reachable / walked tint.
## Scale: 1 cell = cell_vox voxels (4), heights are voxels above the sea plane (heights_vox).
## Per road, along the path one voxel at a time (index k = cell_index * cell_vox + j):
##   T[k]   terrain height of the path cell (bridge cells: no constraint, footprint cells: the platform height).
##   H[k]   floor height of the path: the highest 1-Lipschitz profile (|H[k+1] - H[k]| <= 1, i.e. 1 voxel per step) that stays <= T. A rise
##          of R voxels between two cells is therefore a stair of R steps cut into the HIGHER ground, one voxel run per voxel rise.
##   fill   where the profile has to climb onto a site platform the approach does not reach, it is built up (<= FILL_MAX over the terrain).
##   landing after every LANDING_EVERY steps of a climb a flat run of LANDING_LEN voxels, as far as the upper plateau has room (the stair
##          then ends later along the path, never earlier; footprints and bridges are never touched).
## Columns: a width x width voxel square around the centre of every path cell (width = ROAD_WIDTH_VOX / TRAIL_WIDTH_VOX), so the strip has the
## width and corners fill. A column is part of the path only when its cell is land, dry, outside every footprint and as high as the path
## cell it belongs to (clipped at cliffs, banks and platforms). It takes the floor height of the voxel of the path it is nearest to. A column
## already taken by an earlier road keeps that road (roads are routed first, so a trail never overwrites a road).
## Step 5c-2: a path voxel within the reach of a KIND_LONG step (rise + landings + TUNNEL_REACH_EXTRA voxels either side of the cell boundary) whose
## column has at least TUNNEL_HEAD + TUNNEL_ROOF voxels of ground above the floor is a tunnel column (flag in the plan): the voxel terrain carves
## TUNNEL_HEAD air voxels above the floor and keeps the ground above as the roof.
## Plan format: cols = PackedInt32Array, STRIDE ints per column, sorted by column key: vx, vz, floor_h (voxels above the plane), material,
## terrain_h, road index, tunnel flag (0 / 1). cell_mask = 1 for every cell a path runs through (the voxel terrain carves no ledge there).
const Cfg = preload("res://data/run/overworld_paths.gd")
const PathsScript = preload("res://scripts/run/overworld_paths.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")
const STRIDE := 7
const BIG := 1 << 20
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var build_ms := 0.0
## Column plan, see the header.
var cols := PackedInt32Array()
var cell_mask := PackedByteArray()
## Vector2i(from_id, to_id) -> {h: PackedInt32Array floor height per path voxel, cells, lock: PackedByteArray (1 footprint, 2 bridge / outside), road: index}.
var profiles := {}
## One entry per voxelized road: {from_id, to_id, class, cells, steps, landings, gaps, max_rise, cols, cut, fill, ms}.
var edges: Array = []
var skipped := 0   # fallback roads (old corridor, not voxelized)
var _h := PackedInt32Array()
var _land := PackedByteArray()
var _water := PackedByteArray()
var _fp := PackedInt32Array()       # node id + 2 of the footprint the cell is in, 0 = none
var _tun := {}                      # column key -> 1: tunnel column (step 5c-2)
var _cols := {}                     # column key (vx * size_z + vz) -> Vector4i(floor_h, material, terrain_h, road index)
var _landings := 0
## `t` = OverworldTerrain.Terrain after OverworldFlatten, `paths` = OverworldPaths result (step 5a), `layout` = layout of the placed sites.
static func build(t: Object, paths: RefCounted, layout: RefCounted) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/run/overworld_pathvox.gd") as GDScript).new()
	r._run(t, paths, layout)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
# --- public read API ------------------------------------------------------------------------------------------------------
func has_road(from_id: int, to_id: int) -> bool:
	return profiles.has(Vector2i(from_id, to_id))
@warning_ignore("integer_division")
func column_count() -> int:
	return cols.size() / STRIDE
## Columns flagged as tunnel (step 5c-2).
func tunnel_count() -> int:
	var n := 0
	for k in range(6, cols.size(), STRIDE):
		n += cols[k]
	return n
## Floor height (voxels above the plane) of the path at the centre of cell i of road from -> to; -1 when the road is not voxelized.
@warning_ignore("integer_division")
func cell_height(from_id: int, to_id: int, i: int) -> int:
	var pr: Variant = profiles.get(Vector2i(from_id, to_id))
	if pr == null:
		return -1
	var h: PackedInt32Array = (pr as Dictionary)["h"]
	return h[clampi(i * cell_vox + cell_vox / 2, 0, h.size() - 1)]
## World points the token walks along the road from -> to, door cell to door cell, one per path voxel where the height or the direction
## changes (every voxel of a stair). Y is the floor height; bridge cells ask `bridge_y` (Callable(Vector2 cell) -> float: the bridge deck level).
## Empty when the road is not voxelized. The caller adds its own lift.
func token_points(from_id: int, to_id: int, bridge_y: Callable) -> PackedVector3Array:
	var out := PackedVector3Array()
	var pr: Variant = profiles.get(Vector2i(from_id, to_id))
	if pr == null:
		return out
	var rec: Dictionary = pr
	var h: PackedInt32Array = rec["h"]
	var lock: PackedByteArray = rec["lock"]
	var cells: Array[Vector2i] = rec["cells"]
	var n := cells.size()
	var vs := OverworldVoxel.VOXEL_SIZE
	var samples: Array[Vector3] = []
	for i in n:
		var c := cells[i]
		var din := (c - cells[i - 1]) if i > 0 else (cells[1] - c)
		var dout := (cells[i + 1] - c) if i < n - 1 else din
		for j in cell_vox:
			var k := i * cell_vox + j
			var a := (float(j) + 0.5 - float(cell_vox) * 0.5) * vs
			var d := din if a < 0.0 else dout
			var y := float(h[k]) * vs
			if lock[k] == 2 and bridge_y.is_valid():
				y = float(bridge_y.call(Vector2(c)))
			samples.append(Vector3(float(c.x) + float(d.x) * a, y, float(c.y) + float(d.y) * a))
	var m := samples.size()
	for s in m:
		if s == 0 or s == m - 1:
			out.append(samples[s])
			continue
		var prev := samples[s] - samples[s - 1]
		var next := samples[s + 1] - samples[s]
		if not is_equal_approx(samples[s].y, samples[s - 1].y) or not is_equal_approx(samples[s].y, samples[s + 1].y) \
				or prev.cross(next).length_squared() > 0.000001:
			out.append(samples[s])
	return out
## Flat top-face ribbon over the columns of road from -> to (surface 0, no material set), lifted Cfg.RIBBON_LIFT above them.
## Runs of columns of equal height along z are merged into one quad. Empty mesh when the road is not voxelized.
func ribbon_mesh(from_id: int, to_id: int) -> ArrayMesh:
	var pr: Variant = profiles.get(Vector2i(from_id, to_id))
	if pr == null:
		return ArrayMesh.new()
	var ri: int = (pr as Dictionary)["road"]
	var vs := OverworldVoxel.VOXEL_SIZE
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	var n := column_count()
	var i := 0
	while i < n:
		var b := i * STRIDE
		if cols[b + 5] != ri:
			i += 1
			continue
		var j := i
		while j + 1 < n:
			var p := j * STRIDE
			var q := (j + 1) * STRIDE
			if cols[q] == cols[b] and cols[q + 1] == cols[p + 1] + 1 and cols[q + 2] == cols[b + 2] and cols[q + 5] == ri:
				j += 1
			else:
				break
		var e := j * STRIDE
		var xa := float(x0) - 0.5 + float(cols[b]) * vs
		var xb := xa + vs
		var za := float(z0) - 0.5 + float(cols[b + 1]) * vs
		var zb := float(z0) - 0.5 + float(cols[e + 1] + 1) * vs
		var y := float(cols[b + 2]) * vs + Cfg.RIBBON_LIFT
		var va := Vector3(xa, y, za)
		var vb := Vector3(xb, y, za)
		var vc := Vector3(xb, y, zb)
		var vd := Vector3(xa, y, zb)
		for v in [va, vb, vc, va, vc, vd]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
		any = true
		i = j + 1
	return st.commit() if any else ArrayMesh.new()
func content_hash() -> String:
	var keys: Array = profiles.keys()
	keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var flat: Array = [cols, cell_mask]
	for k: Vector2i in keys:
		flat.append([k, (profiles[k] as Dictionary)["h"]])
	return DebugScript.hash_variant(flat)
## One line per voxelized road + a total line.
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var steps := 0
	var lands := 0
	var gaps := 0
	for e in edges:
		steps += int(e["steps"])
		lands += int(e["landings"])
		gaps += int(e["gaps"])
		out.append("pathvox %d -> %d %s: %d cells, %d columns (%d cut, %d fill), %d stair steps, max rise %d, %d landings, %d gaps, %d tunnel columns, %.2f ms" % [
				e["from_id"], e["to_id"], PathsScript.CLASS_NAMES[int(e["class"])], e["cells"], e["cols"], e["cut"], e["fill"], e["steps"],
				e["max_rise"], e["landings"], e["gaps"], e["tunnels"], e["ms"]])
	out.append("pathvox: %d roads, %d skipped (fallback), %d columns (%d tunnel), %d stair steps, %d landings, %d gaps, %.1f ms" % [
			edges.size(), skipped, column_count(), tunnel_count(), steps, lands, gaps, build_ms])
	return out
## Rule violations. Empty = all rules hold. Rules: every routed road has a profile; 1 voxel per step (no jump between neighbouring path
## voxels except across bridges / footprints); every dry path cell is painted (by its own road or an earlier one); floors inside the world.
func check(paths: RefCounted) -> Array[String]:
	var bad: Array[String] = []
	var sz := nz * cell_vox
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]):
			continue
		var key := Vector2i(int(road["from_id"]), int(road["to_id"]))
		var tag := "%d -> %d: " % [key.x, key.y]
		if not profiles.has(key):
			bad.append(tag + "no voxel profile")
			continue
		var rec: Dictionary = profiles[key]
		var h: PackedInt32Array = rec["h"]
		var lock: PackedByteArray = rec["lock"]
		for k in range(0, h.size() - 1):
			if lock[k] != 0 or lock[k + 1] != 0:
				continue
			var d := absi(h[k + 1] - h[k])
			if d > 1:
				bad.append(tag + "stair step of %d voxels at path voxel %d" % [d, k])
		var cells: Array[Vector2i] = rec["cells"]
		for i in cells.size():
			if lock[i * cell_vox] != 0:
				continue
			var ix := cells[i].x - x0
			var iz := cells[i].y - z0
			var missing := 0
			for dz in cell_vox:
				for dx in cell_vox:
					if not _cols.has((ix * cell_vox + dx) * sz + iz * cell_vox + dz):
						missing += 1
			if missing > 0:
				bad.append(tag + "cell (%d,%d): %d of %d columns not painted" % [cells[i].x, cells[i].y, missing, cell_vox * cell_vox])
	for k in range(0, cols.size(), STRIDE):
		if cols[k + 2] < 1 or cols[k + 2] > OverworldVoxel.MAX_HEIGHT - 8:
			bad.append("column (%d,%d): floor height %d outside the world" % [cols[k], cols[k + 1], cols[k + 2]])
		if cols[k + 6] == 1 and cols[k + 4] - cols[k + 2] < Cfg.TUNNEL_HEAD + Cfg.TUNNEL_ROOF:
			bad.append("column (%d,%d): tunnel with only %d voxels of ground over the floor" % [cols[k], cols[k + 1], cols[k + 4] - cols[k + 2]])
	return bad
# --- build ----------------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _run(t: Object, paths: RefCounted, layout: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = roundi(1.0 / OverworldVoxel.VOXEL_SIZE)
	_h = t.heights_vox
	_land = t.land
	_water = t.water
	var total := nx * nz
	cell_mask.resize(total)
	cell_mask.fill(0)
	_fp.resize(total)
	_fp.fill(0)
	var rooms: Dictionary = layout.rooms
	var ids: Array = rooms.keys()
	ids.sort()
	for id in ids:
		var id_i: int = id
		var r: Rect2i = rooms[id_i]
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz:
					_fp[iz * nx + ix] = id_i + 2
	if _h.size() != total:
		push_warning("OverworldPathVox: terrain has no exact heights, nothing voxelized")
		return
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]):
			skipped += 1
			continue
		_voxelize(road, ri)
	var keys: Array = _cols.keys()
	keys.sort()
	var sz := nz * cell_vox
	cols.resize(keys.size() * STRIDE)
	var w := 0
	for key: int in keys:
		var v: Vector4i = _cols[key]
		cols[w] = key / sz
		cols[w + 1] = key % sz
		cols[w + 2] = v.x
		cols[w + 3] = v.y
		cols[w + 4] = v.z
		cols[w + 5] = v.w
		cols[w + 6] = int(_tun.get(key, 0))
		w += STRIDE
func _idx(c: Vector2i) -> int:
	var ix := c.x - x0
	var iz := c.y - z0
	if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
		return -1
	return iz * nx + ix
@warning_ignore("integer_division")
func _voxelize(road: Dictionary, ri: int) -> void:
	var t0 := Time.get_ticks_usec()
	var cells: Array[Vector2i] = road["cells"]
	var kinds: PackedByteArray = road["kinds"]
	var n := cells.size()
	if n < 3:
		return
	var cls: int = road["class"]
	var mat := OverworldVoxel.ROAD if cls == PathsScript.CLASS_ROAD else OverworldVoxel.TRAIL
	var width: int = Cfg.ROAD_WIDTH_VOX if cls == PathsScript.CLASS_ROAD else Cfg.TRAIL_WIDTH_VOX
	width = maxi(width - width % 2, 2)
	var cv := cell_vox
	var total := n * cv
	var sz := nz * cv
	# Terrain height T and lock per path voxel. lock 1 = footprint (platform height, never touched), 2 = bridge / outside (no constraint).
	var t_h := PackedInt32Array()
	t_h.resize(total)
	var lock := PackedByteArray()
	lock.resize(total)
	var cell_ci := PackedInt32Array()
	cell_ci.resize(n)
	for i in n:
		var ci := _idx(cells[i])
		cell_ci[i] = ci
		var th := BIG
		var lk := 0
		if ci < 0:
			lk = 2
		elif _fp[ci] != 0:
			lk = 1
			th = _h[ci]
		elif kinds[i] == PathsScript.KIND_BRIDGE or _water[ci] == 1 or _land[ci] == 0:
			lk = 2
		else:
			th = _h[ci]
		for j in cv:
			t_h[i * cv + j] = th
			lock[i * cv + j] = lk
	var h := _envelope(t_h)
	_anchor_ends(h, t_h, lock)
	_landings = 0
	_insert_all_landings(h, lock)
	# Reach of every LONG step (step 5c-2): path voxels around the cell boundary where the stair of the step is.
	var reach := PackedByteArray()
	reach.resize(total)
	var rises: PackedInt32Array = road["rises"]
	for i in range(1, n):
		if kinds[i] != PathsScript.KIND_LONG:
			continue
		var rise := absi(rises[i])
		var rr := rise + ((rise - 1) / Cfg.LANDING_EVERY) * Cfg.LANDING_LEN + Cfg.TUNNEL_REACH_EXTRA
		for k in range(maxi(i * cv - rr, 0), mini(i * cv + rr, total)):
			if lock[k] == 0:
				reach[k] = 1
	# Columns: a width x width square around the centre of every dry path cell, each column on the nearest path cell.
	var lo := (cv - width) / 2
	var best := {}   # column key -> Vector3i(chebyshev distance in half voxels, cell index, path voxel index)
	for i in n:
		var ci := cell_ci[i]
		if ci < 0 or lock[i * cv] != 0:
			continue
		var c := cells[i]
		var din := (c - cells[i - 1]) if i > 0 else (cells[1] - c)
		var dout := (cells[i + 1] - c) if i < n - 1 else din
		var ix := c.x - x0
		var iz := c.y - z0
		var own_t := t_h[i * cv]
		cell_mask[ci] = 1
		for lz in range(lo, lo + width):
			for lx in range(lo, lo + width):
				var vx := ix * cv + lx
				var vz := iz * cv + lz
				if vx < 0 or vz < 0 or vx >= nx * cv or vz >= sz:
					continue
				var j := (vz / cv) * nx + (vx / cv)
				if j != ci and (_land[j] == 0 or _water[j] == 1 or _fp[j] != 0 or _h[j] != own_t):
					continue
				var ou := 2 * lx + 1 - cv
				var ov := 2 * lz + 1 - cv
				var cheb := maxi(absi(ou), absi(ov))
				var key := vx * sz + vz
				if best.has(key):
					var cur: Vector3i = best[key]
					if cur.x <= cheb:
						continue
				# Position along the path in half voxels: before the cell centre along the way in, after it along the way out.
				var pin := ou * din.x + ov * din.y
				var pout := ou * dout.x + ov * dout.y
				var s2 := 2 * cv * i + cv + mini(pin, 0) + maxi(pout, 0)
				best[key] = Vector3i(cheb, i, clampi(floori(float(s2) / 2.0), 0, total - 1))
	var added := 0
	var cut := 0
	var fill := 0
	var tunnels := 0
	for key: int in best:
		if _cols.has(key):
			continue
		var v: Vector3i = best[key]
		var vx := key / sz
		var vz := key % sz
		var terrain_h := _h[(vz / cv) * nx + (vx / cv)]
		var floor_h := h[v.z]
		if floor_h < terrain_h:
			cut += 1
		elif floor_h > terrain_h:
			fill += 1
		_cols[key] = Vector4i(floor_h, mat, terrain_h, ri)
		if reach[v.z] == 1 and terrain_h - floor_h >= Cfg.TUNNEL_HEAD + Cfg.TUNNEL_ROOF:
			_tun[key] = 1
			tunnels += 1
		added += 1
	profiles[Vector2i(int(road["from_id"]), int(road["to_id"]))] = {"h": h, "cells": cells, "lock": lock, "road": ri}
	var steps := 0
	var gaps := 0
	var max_rise := 0
	for k in range(0, total - 1):
		if lock[k] != 0 or lock[k + 1] != 0:
			continue
		var d := absi(h[k + 1] - h[k])
		if d == 1:
			steps += 1
		elif d > 1:
			gaps += 1
	for i in range(1, n):
		max_rise = maxi(max_rise, absi(int(road["rises"][i])))
	edges.append({"from_id": road["from_id"], "to_id": road["to_id"], "class": cls, "cells": n, "steps": steps, "landings": _landings,
			"gaps": gaps, "max_rise": max_rise, "cols": added, "cut": cut, "fill": fill, "tunnels": tunnels, "ms": (Time.get_ticks_usec() - t0) / 1000.0})
## Highest profile H <= T with |H[k+1] - H[k]| <= 1: H[k] = min over j of T[j] + |k - j| (two passes).
func _envelope(t_h: PackedInt32Array) -> PackedInt32Array:
	var f := t_h.duplicate()
	var m := f.size()
	for k in range(1, m):
		f[k] = mini(f[k], f[k - 1] + 1)
	for k in range(m - 2, -1, -1):
		f[k] = mini(f[k], f[k + 1] + 1)
	return f
## Footprint ends: the profile must meet the platform height at the footprint edge. Where the envelope stays lower (the approach is below
## the platform) it is raised along a 1-voxel-per-step cone out of the platform edge: a stair built up in the approach columns, capped at
## Cfg.FILL_MAX over the terrain (a bigger gap is left and reported by check()).
func _anchor_ends(h: PackedInt32Array, t_h: PackedInt32Array, lock: PackedByteArray) -> void:
	var m := h.size()
	var k := 0
	while k < m and lock[k] == 1:
		k += 1
	if k > 0 and k < m:
		var plat := t_h[k - 1]
		var d := 1
		for q in range(k, m):
			var a := plat - d
			if a <= h[q] or lock[q] != 0:
				break
			h[q] = mini(a, t_h[q] + Cfg.FILL_MAX)
			d += 1
	var e := m - 1
	while e >= 0 and lock[e] == 1:
		e -= 1
	if e < m - 1 and e >= 0:
		var plat2 := t_h[e + 1]
		var d2 := 1
		for q in range(e, -1, -1):
			var a2 := plat2 - d2
			if a2 <= h[q] or lock[q] != 0:
				break
			h[q] = mini(a2, t_h[q] + Cfg.FILL_MAX)
			d2 += 1
## Left to right over the profile: every climb of more than LANDING_EVERY unit steps gets landings (see _insert_landings).
func _insert_all_landings(h: PackedInt32Array, lock: PackedByteArray) -> void:
	var m := h.size()
	var k := 0
	while k < m - 1:
		var s := h[k + 1] - h[k]
		if absi(s) != 1:
			k += 1
			continue
		var b := k
		while b + 1 < m and h[b + 1] - h[b] == s:
			b += 1
		if b - k > Cfg.LANDING_EVERY:
			b = _insert_landings(h, lock, k, b, s)
		k = b
## The run a..b (unit steps of sign s along the path) is rewritten from its lower end outwards: a LANDING_LEN flat after every LANDING_EVERY
## steps, as many as the flat upper plateau beyond the upper end has room for (never into a footprint or bridge voxel). The run grows
## into the plateau only. Returns the index where the scan continues.
@warning_ignore("integer_division")
func _insert_landings(h: PackedInt32Array, lock: PackedByteArray, a: int, b: int, s: int) -> int:
	var steps := b - a
	var up_dir := 1 if s > 0 else -1   # index direction from the lower end to the upper end
	var lo := a if s > 0 else b
	var hi := b if s > 0 else a
	var top := h[hi]
	var room := 0
	var q := hi + up_dir
	while q >= 0 and q < h.size() and h[q] == top and lock[q] == 0:
		room += 1
		q += up_dir
	var n_land := mini((steps - 1) / Cfg.LANDING_EVERY, room / Cfg.LANDING_LEN)
	if n_land <= 0:
		return b
	var v := h[lo]
	var idx := 0
	var used := 0
	for st in range(1, steps + 1):
		v += 1
		idx += 1
		h[lo + up_dir * idx] = v
		if st % Cfg.LANDING_EVERY == 0 and st < steps and used < n_land:
			for l in Cfg.LANDING_LEN:
				idx += 1
				h[lo + up_dir * idx] = v
			used += 1
	_landings += used
	return (lo + up_dir * idx) if s > 0 else b
```

=== scripts/run/overworld_prefab.gd ===
```gdscript
extends RefCounted
## Step 6a: data-driven prefabs. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## One prefab = one text file in data/run/prefabs/ (Cfg.DIR, extension Cfg.EXT); the file name (no extension) is the prefab name.
##   // comment                      whole-line comment (rows may use any other character)
##   palette: W=wood S=stone ...      one key char = one material name of OverworldVoxel.MATERIAL_KEYS; "." is always air
##   pivot: x,z                       footprint cell that lands on the placement point (default: centre, width / 2, depth / 2)
##   entrance: N | E | S | W | none   side of the footprint the door faces (N = -z, E = +x, S = +z, W = -x); none = scenery with no door
##   door: x,z                        footprint cell on the entrance side (default: middle of that side)
##   layer N                          then one row per z, one char per x. N = voxels above the footprint floor (0 = first voxel over the ground,
##                                    negative = foundation). Layers may come in any order, missing layers are air.
## Header lines come before the first "layer". Every layer has the same row count and row length: that rectangle is the footprint.
## Rotation is 90 degrees clockwise seen from above (north up, +z down): N -> E -> S -> W, cell (x, z) -> (depth - 1 - z, x).
## Mirror flips x: E <-> W, N and S stay. variant(rot, mirror) = mirror first, then rotate. Transforms return new prefabs, never edit.
## Plan format of voxel_list(): PackedInt32Array, STRIDE ints per voxel, sorted by (vx, vz, y): vx, vz, y (voxels above the plane, lower face),
## material id (OverworldVoxel). Same shape as the bridge plan, so the stamping step (6c) can merge it into the voxel world.
const Cfg = preload("res://data/run/overworld_prefab.gd")
const Voxel = preload("res://data/run/overworld_voxel.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")
const PATH := "res://scripts/run/overworld_prefab.gd"
const STRIDE := 4
const N := 0
const E := 1
const S := 2
const W := 3
const NONE := -1
const SIDE_NAMES: Array[String] = ["N", "E", "S", "W"]
## Outward step of each side in footprint cells (x, z).
const SIDE_DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
var name := ""
var source := ""
var width := 0           # footprint size in voxels along x
var depth := 0           # footprint size in voxels along z
var y_min := 0           # lowest layer
var height := 0          # layer count (y_min .. y_min + height - 1)
var pivot := Vector2i.ZERO
var entrance := NONE     # N / E / S / W / NONE
var door := Vector2i(-1, -1)
var variant_tag := ""    # set by variant(): "r0", "r90m", ...; empty on the base prefab and on raw transforms
var errors := PackedStringArray()
var build_ms := 0.0
## Dense material ids, index = ((layer - y_min) * depth + z) * width + x. 0 = air.
var cells := PackedInt32Array()
## --- Loading ---------------------------------------------------------------------------------------------------------------
static func parse(text: String, p_name := "", p_source := "") -> RefCounted:
	var p = load(PATH).new()
	p.name = p_name
	p.source = p_source
	p._parse(text)
	return p
static func load_file(path: String) -> RefCounted:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		var p = load(PATH).new()
		p.name = path.get_file().get_basename()
		p.source = path
		p.errors.append("cannot open (error %d)" % FileAccess.get_open_error())
		return p
	return parse(f.get_as_text(), path.get_file().get_basename(), path)
## Name -> prefab of every valid file in dir, keys in sorted file-name order. A file with errors is reported with push_warning and skipped.
static func load_dir(dir := Cfg.DIR) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var out := {}
	var files := Array(DirAccess.get_files_at(dir))
	files.sort()
	for f: String in files:
		if f.get_extension() != Cfg.EXT:
			continue
		var p = load_file(dir.path_join(f))
		if not p.ok():
			for e in p.errors:
				push_warning("[prefab] %s: %s" % [f, e])
			continue
		out[p.name] = p
		if Cfg.DEBUG_HASH:
			print("[prefab] ", p.summary())
	if Cfg.PRINT_TIMING:
		print("[prefab] %d loaded from %s in %.1f ms" % [out.size(), dir, (Time.get_ticks_usec() - t0) / 1000.0])
	return out
func ok() -> bool:
	return errors.is_empty() and not cells.is_empty()
@warning_ignore("integer_division")
func _parse(text: String) -> void:
	var t0 := Time.get_ticks_usec()
	var palette := {}                 # key char -> material id
	var layers := {}                  # layer -> Array of [row, line number]
	var cur := 0
	var in_layers := false
	var pivot_txt := ""
	var entrance_txt := ""
	var door_txt := ""
	var ln := 0
	for raw: String in text.split("\n"):
		ln += 1
		var line := raw.strip_edges(false, true)
		if line.is_empty() or line.begins_with("//"):
			continue
		if line.begins_with("layer ") or line.begins_with("layer\t"):
			var num := line.substr(6).strip_edges()
			if not num.is_valid_int():
				errors.append("line %d: bad layer number '%s'" % [ln, num])
				in_layers = false
				continue
			cur = int(num)
			if layers.has(cur):
				errors.append("line %d: layer %d given twice" % [ln, cur])
			else:
				layers[cur] = []
			in_layers = true
			continue
		if in_layers:
			if not layers.has(cur):
				continue
			layers[cur].append([line, ln])
			continue
		var colon := line.find(":")
		if colon < 0:
			errors.append("line %d: expected 'key: value' or 'layer N', got '%s'" % [ln, line])
			continue
		var key := line.substr(0, colon).strip_edges()
		var val := line.substr(colon + 1).strip_edges()
		match key:
			"palette":
				_parse_palette(val, palette, ln)
			"pivot":
				pivot_txt = val
			"entrance":
				entrance_txt = val
			"door":
				door_txt = val
			_:
				errors.append("line %d: unknown header '%s'" % [ln, key])
	if layers.is_empty():
		errors.append("no layer")
		return
	# Footprint = the first row of the lowest layer; every other row has to match.
	var layer_ids: Array = layers.keys()
	layer_ids.sort()
	var first_rows: Array = layers[layer_ids[0]]
	depth = first_rows.size()
	width = String(first_rows[0][0]).length() if depth > 0 else 0
	if width == 0 or depth == 0:
		errors.append("layer %d has no rows" % layer_ids[0])
		return
	y_min = layer_ids[0]
	height = layer_ids[layer_ids.size() - 1] - y_min + 1
	cells.resize(width * depth * height)
	cells.fill(0)
	for li: int in layer_ids:
		var rows: Array = layers[li]
		if rows.size() != depth:
			errors.append("layer %d has %d rows, expected %d" % [li, rows.size(), depth])
			continue
		for z in depth:
			var row: String = rows[z][0]
			if row.length() != width:
				errors.append("line %d: row has %d chars, expected %d" % [rows[z][1], row.length(), width])
				continue
			for x in width:
				var ch := row[x]
				if ch == ".":
					continue
				if not palette.has(ch):
					errors.append("line %d: key '%s' not in palette" % [rows[z][1], ch])
					continue
				cells[((li - y_min) * depth + z) * width + x] = palette[ch]
	_parse_pivot_door(pivot_txt, entrance_txt, door_txt)
	if errors.is_empty() and solid_count() == 0:
		errors.append("no solid voxel")
	build_ms = (Time.get_ticks_usec() - t0) / 1000.0
func _parse_palette(val: String, palette: Dictionary, ln: int) -> void:
	for tok in val.split(" ", false):
		var eq := tok.find("=", 1)   # key may itself be "="
		if eq != 1:
			errors.append("line %d: palette entry '%s' must look like K=material" % [ln, tok])
			continue
		var key := tok.substr(0, 1)
		var mat_name := tok.substr(2)
		var id := Voxel.MATERIAL_KEYS.find(mat_name)
		if id < 0:
			errors.append("line %d: unknown material '%s'" % [ln, mat_name])
			continue
		if key == ".":
			errors.append("line %d: '.' is reserved for air" % ln)
			continue
		if palette.has(key):
			errors.append("line %d: palette key '%s' given twice" % [ln, key])
			continue
		palette[key] = id
@warning_ignore("integer_division")
func _parse_pivot_door(pivot_txt: String, entrance_txt: String, door_txt: String) -> void:
	pivot = Vector2i(width / 2, depth / 2)
	if not pivot_txt.is_empty():
		var v := _parse_cell(pivot_txt)
		if v.x < 0:
			errors.append("pivot '%s' must look like x,z" % pivot_txt)
		else:
			pivot = v
	if pivot.x >= width or pivot.y >= depth:
		errors.append("pivot %d,%d outside the %dx%d footprint" % [pivot.x, pivot.y, width, depth])
	match entrance_txt.to_upper():
		"", "NONE":
			entrance = NONE
		"N":
			entrance = N
		"E":
			entrance = E
		"S":
			entrance = S
		"W":
			entrance = W
		_:
			errors.append("entrance '%s' must be N, E, S, W or none" % entrance_txt)
	if entrance == NONE:
		door = Vector2i(-1, -1)
		if not door_txt.is_empty():
			errors.append("door given but entrance is none")
		return
	match entrance:
		N:
			door = Vector2i(width / 2, 0)
		E:
			door = Vector2i(width - 1, depth / 2)
		S:
			door = Vector2i(width / 2, depth - 1)
		W:
			door = Vector2i(0, depth / 2)
	if not door_txt.is_empty():
		var d := _parse_cell(door_txt)
		if d.x < 0:
			errors.append("door '%s' must look like x,z" % door_txt)
		else:
			door = d
	if not _on_side(door, entrance):
		errors.append("door %d,%d is not on the %s side of the %dx%d footprint" % [door.x, door.y, SIDE_NAMES[entrance], width, depth])
## "x,z" -> Vector2i, (-1, -1) when it does not parse or is negative.
func _parse_cell(txt: String) -> Vector2i:
	var parts := txt.split(",")
	if parts.size() != 2 or not parts[0].strip_edges().is_valid_int() or not parts[1].strip_edges().is_valid_int():
		return Vector2i(-1, -1)
	var v := Vector2i(int(parts[0]), int(parts[1]))
	if v.x < 0 or v.y < 0:
		return Vector2i(-1, -1)
	return v
func _on_side(c: Vector2i, side: int) -> bool:
	if c.x < 0 or c.y < 0 or c.x >= width or c.y >= depth:
		return false
	match side:
		N:
			return c.y == 0
		E:
			return c.x == width - 1
		S:
			return c.y == depth - 1
		W:
			return c.x == 0
	return false
## --- Access ----------------------------------------------------------------------------------------------------------------
## Material id at footprint cell (x, z), absolute layer. 0 (air) outside the box.
func at(x: int, layer: int, z: int) -> int:
	var yi := layer - y_min
	if x < 0 or z < 0 or yi < 0 or x >= width or z >= depth or yi >= height:
		return 0
	return cells[(yi * depth + z) * width + x]
func solid_count() -> int:
	var n := 0
	for m in cells:
		if m != 0:
			n += 1
	return n
func footprint() -> Vector2i:
	return Vector2i(width, depth)
## Footprint rectangle in voxel columns when the pivot is placed on (origin_vx, origin_vz).
func footprint_rect(origin_vx: int, origin_vz: int) -> Rect2i:
	return Rect2i(origin_vx - pivot.x, origin_vz - pivot.y, width, depth)
## Door cell in voxel columns, Vector2i(-1, -1) with no entrance.
func door_vox(origin_vx: int, origin_vz: int) -> Vector2i:
	if entrance == NONE:
		return Vector2i(-1, -1)
	return Vector2i(origin_vx - pivot.x + door.x, origin_vz - pivot.y + door.y)
## Outward step of the entrance side (x, z), Vector2i.ZERO with no entrance.
func entrance_dir() -> Vector2i:
	return SIDE_DIRS[entrance] if entrance != NONE else Vector2i.ZERO
func entrance_name() -> String:
	return SIDE_NAMES[entrance] if entrance != NONE else "none"
## Voxel plan (see the header): pivot on (origin_vx, origin_vz), layer 0 on floor_y.
func voxel_list(origin_vx: int, origin_vz: int, floor_y: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(solid_count() * STRIDE)
	var o := 0
	for x in width:
		for z in depth:
			for yi in height:
				var m := cells[(yi * depth + z) * width + x]
				if m == 0:
					continue
				out[o] = origin_vx - pivot.x + x
				out[o + 1] = origin_vz - pivot.y + z
				out[o + 2] = floor_y + y_min + yi
				out[o + 3] = m
				o += STRIDE
	return out
func content_hash() -> String:
	return DebugScript.hash_variant([width, depth, y_min, height, pivot, entrance, door, cells])
func summary() -> String:
	return "%s %dx%d footprint, layers %d..%d, %d voxels, pivot %d,%d, entrance %s, hash %s" % [
		name if variant_tag.is_empty() else "%s %s" % [name, variant_tag], width, depth, y_min, y_min + height - 1, solid_count(),
		pivot.x, pivot.y, entrance_name(), content_hash().substr(0, 12)]
## --- Transforms ------------------------------------------------------------------------------------------------------------
## 90 degrees clockwise seen from above. Footprint swaps to depth x width.
func rotated_cw() -> RefCounted:
	var q = _blank()
	q.width = depth
	q.depth = width
	q.cells.resize(cells.size())
	q.cells.fill(0)
	for yi in height:
		for z in depth:
			for x in width:
				var m := cells[(yi * depth + z) * width + x]
				if m != 0:
					q.cells[(yi * q.depth + x) * q.width + (depth - 1 - z)] = m
	q.pivot = Vector2i(depth - 1 - pivot.y, pivot.x)
	if entrance != NONE:
		q.entrance = (entrance + 1) % 4
		q.door = Vector2i(depth - 1 - door.y, door.x)
	return q
## Flip along x (west <-> east). Footprint size stays.
func mirrored_x() -> RefCounted:
	var q = _blank()
	q.width = width
	q.depth = depth
	q.cells.resize(cells.size())
	q.cells.fill(0)
	for yi in height:
		for z in depth:
			for x in width:
				var m := cells[(yi * depth + z) * width + x]
				if m != 0:
					q.cells[(yi * depth + z) * width + (width - 1 - x)] = m
	q.pivot = Vector2i(width - 1 - pivot.x, pivot.y)
	if entrance != NONE:
		q.entrance = W if entrance == E else (E if entrance == W else entrance)
		q.door = Vector2i(width - 1 - door.x, door.y)
	return q
## rot_steps quarter turns clockwise (any int, wrapped to 0..3) after an optional mirror.
func variant(rot_steps: int, mirror: bool) -> RefCounted:
	var steps := posmod(rot_steps, 4)
	var p = mirrored_x() if mirror else _blank_copy()
	for i in steps:
		p = p.rotated_cw()
	p.variant_tag = "r%d%s" % [steps * 90, "m" if mirror else ""]
	return p
## The 8 variants: rotations 0..3 unmirrored, then rotations 0..3 mirrored. Symmetric prefabs repeat; see unique_variants().
func all_variants() -> Array:
	var out := []
	for m in [false, true]:
		for r in 4:
			out.append(variant(r, m))
	return out
## all_variants() without duplicates (same content hash), first occurrence kept.
func unique_variants() -> Array:
	var out := []
	var seen := {}
	for v in all_variants():
		var h: String = v.content_hash()
		if seen.has(h):
			continue
		seen[h] = true
		out.append(v)
	return out
func _blank() -> RefCounted:
	var q = load(PATH).new()
	q.name = name
	q.source = source
	q.y_min = y_min
	q.height = height
	q.errors = errors.duplicate()
	return q
func _blank_copy() -> RefCounted:
	var q = _blank()
	q.width = width
	q.depth = depth
	q.cells = cells.duplicate()
	q.pivot = pivot
	q.entrance = entrance
	q.door = door
	return q
```

=== scripts/run/overworld_prop_variants.gd ===
```gdscript
extends RefCounted
## Step 7a: voxel variants of the overworld's trees and props. Pure logic, no nodes except in build_multimeshes.
## Species (data/run/overworld_props.gd SPECIES): round_tree, pine, blossom_tree, bush, flower_patch, boulder_cluster, fence, lantern, mushroom.
## Each species has 5..8 variants, all drawn from a seeded rule: trunk height, crown size / shape / lobes, colour tier. A variant that equals an
## earlier one is re-rolled, so the voxel hashes of one species are always different.
##
## Model = Dictionary Vector3i -> Color (colour before face shading). Voxel (0, 0, 0) is centred on x = z = 0 and sits on y = 0.
## Mesh = hidden faces culled, vertex colour x OverworldVoxel.FACE_SHADE, unshaded material (same look as the voxel terrain).
##
## Public API:
##   species_names() -> Array[String]              variant_count(species) -> int
##   voxels(species, index, seed) -> Dictionary    mesh(species, index, seed) -> ArrayMesh    material() -> StandardMaterial3D
##   voxel_hash(vox) -> int                          extent(vox) -> Array (min Vector3i, max Vector3i)
##   Picker.new(seed, species_salt, count).pick(cell) -> int    variant per cell, never equal to an already picked 8-neighbour while a free variant exists
##   build_multimeshes(places, seed) -> Node3D      places: species -> Array of {"pos": Vector3, "yaw": float, "variant": int}
##   stats(root) -> Dictionary                       {"multimeshes", "instances"}
const Cfg = preload("res://data/run/overworld_props.gd")
const Voxel = preload("res://data/run/overworld_voxel.gd")
## Same face order and corner winding as VoxelChunkMesher: +Y, -Y, +X, -X, +Z, -Z, corners clockwise seen from outside.
const FACE_NORMALS: Array[Vector3i] = [
	Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1),
]
const FACE_CORNERS: Array = [
	[Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, 0)],
	[Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(0, 0, 1)],
	[Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0)],
]
static var _sets := {}      # "species:seed" -> Array of Dictionary (voxels per variant)
static var _meshes := {}    # "species:seed:index" -> ArrayMesh
static var _material: StandardMaterial3D
static func species_names() -> Array[String]:
	return Cfg.SPECIES
static func variant_count(species: String) -> int:
	return int(Cfg.VARIANTS.get(species, 0))
## The voxel model of variant `index` (0 .. variant_count - 1). Cached per (species, seed); do not edit the result.
static func voxels(species: String, index: int, seed: int) -> Dictionary:
	var sets := _voxel_sets(species, seed)
	if index < 0 or index >= sets.size():
		push_error("OverworldPropVariants.voxels: no variant %d of '%s'" % [index, species])
		return {}
	return sets[index]
static func mesh(species: String, index: int, seed: int) -> ArrayMesh:
	var key := "%s:%d:%d" % [species, seed, index]
	if _meshes.has(key):
		return _meshes[key]
	var m := build_mesh(voxels(species, index, seed))
	_meshes[key] = m
	return m
## Unshaded, vertex colour as albedo. One shared instance.
static func material() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.vertex_color_use_as_albedo = true
	return _material
static func clear_cache() -> void:
	_sets.clear()
	_meshes.clear()
static func _voxel_sets(species: String, seed: int) -> Array:
	var key := "%s:%d" % [species, seed]
	if _sets.has(key):
		return _sets[key]
	var out: Array = []
	var seen := {}
	for i in variant_count(species):
		var vox := {}
		for attempt in Cfg.REROLL_TRIES:
			vox = _generate(species, i, seed, attempt)
			if not seen.has(voxel_hash(vox)):
				break
		seen[voxel_hash(vox)] = true
		out.append(vox)
	_sets[key] = out
	return out
static func _generate(species: String, index: int, seed: int, attempt: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ Cfg.SALT ^ species.hash() ^ (index * 0x9E3779B1) ^ (attempt * 0x85EBCA6B)
	var vox := {}
	match species:
		"round_tree":
			_round_tree(vox, rng, index)
		"pine":
			_pine(vox, rng, index)
		"blossom_tree":
			_blossom_tree(vox, rng, index)
		"bush":
			_bush(vox, rng, index)
		"flower_patch":
			_flower_patch(vox, rng, index)
		"boulder_cluster":
			_boulder_cluster(vox, rng, index)
		"fence":
			_fence(vox, rng, index)
		"lantern":
			_lantern(vox, rng, index)
		"mushroom":
			_mushroom(vox, rng, index)
		_:
			push_error("OverworldPropVariants: unknown species '%s'" % species)
	_prune_floating(vox)
	return vox
## Erases every voxel that is not 6-connected to a voxel on the ground layer (y = 0), e.g. a crown lobe that ended up detached.
static func _prune_floating(vox: Dictionary) -> void:
	var reached := {}
	var todo: Array[Vector3i] = []
	for k: Vector3i in vox:
		if k.y == 0:
			reached[k] = true
			todo.append(k)
	while not todo.is_empty():
		var k: Vector3i = todo.pop_back()
		for n: Vector3i in FACE_NORMALS:
			var nb := k + n
			if vox.has(nb) and not reached.has(nb):
				reached[nb] = true
				todo.append(nb)
	for k: Vector3i in vox.keys():
		if not reached.has(k):
			vox.erase(k)
# --- species ---------------------------------------------------------------------------------------------------------------------
## Trunk 2..4 voxels, crown = one ellipsoid. Form by index: 0 ball, 1 ball + side lobe, 2 wide and flat, 3 tall oval.
static func _round_tree(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var tier := 1 + (index + rng.randi_range(0, 1)) % 3
	var form := index % 4
	var rx: float = [2.0, 2.5, 3.0][rng.randi_range(0, 2)]
	var ry: float = [1.5, 2.0, 2.5][rng.randi_range(0, 2)]
	match form:
		2:
			rx += 0.5
			ry = maxf(ry - 0.5, 1.5)
		3:
			rx = maxf(rx - 0.5, 1.5)
			ry += 0.5
	var th := maxi(2 + rng.randi_range(0, 2), ceili(ry * 0.4) + 1)
	var trunk: Color = Cfg.TRUNK_TONES[rng.randi_range(0, Cfg.TRUNK_TONES.size() - 1)]
	var cy := th + ry * 0.6
	for y in th + 1:
		vox[Vector3i(0, y, 0)] = trunk
	_ellipsoid(vox, Vector3(0, cy, 0), Vector3(rx, ry, rx), ramp, tier, rng, 0.12)
	if form == 1:
		var side := 1.0 if rng.randi_range(0, 1) == 0 else -1.0
		var axis := rng.randi_range(0, 1)
		var off := Vector3(side * (rx - 0.5) if axis == 0 else 0.0, 1.0, side * (rx - 0.5) if axis == 1 else 0.0)
		_ellipsoid(vox, Vector3(0, cy, 0) + off, Vector3(rx - 0.5, ry - 0.5, rx - 0.5), ramp, tier, rng, 0.12)
## Trunk 1..2, 3..5 stacked discs shrinking to a 1-voxel tip. Tiers by index % 3, the rest seeded. Upper two tiers one step lighter.
static func _pine(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var tiers := 3 + index % 3
	var r0: float = [2.0, 2.5, 3.0][rng.randi_range(0, 2)]
	var gap := 1 + rng.randi_range(0, 1)
	var th := 1 + rng.randi_range(0, 1)
	var base := 3 + rng.randi_range(0, 1)
	var trunk: Color = Cfg.TRUNK_TONES[rng.randi_range(0, Cfg.TRUNK_TONES.size() - 1)]
	var top_y := th
	for t in tiers:
		var r := r0 - float(t) * (r0 - 0.5) / float(tiers - 1)
		var y := th + t * gap
		var col: Color = ramp[clampi(base - (1 if t >= tiers - 2 else 0), 0, ramp.size() - 1)]
		_disc(vox, y, r, col)
		top_y = y
		if gap == 2 and r > 1.0:
			_disc(vox, y + 1, r - 0.8, col)
			top_y = y + 1
	for y in th:
		vox[Vector3i(0, y, 0)] = trunk
	vox[Vector3i(0, top_y + 1, 0)] = ramp[clampi(base - 2, 0, ramp.size() - 1)]
## Trunk 2..4, crown = a cluster of 3..5 chunky balls (count by index % 3), each ball one tier off the base tier, lavender or pink.
static func _blossom_tree(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.BLOSSOM_RAMPS[(index + rng.randi_range(0, 1)) % Cfg.BLOSSOM_RAMPS.size()]
	var tier := rng.randi_range(0, ramp.size() - 1)
	var th := 2 + rng.randi_range(0, 2)
	var trunk: Color = Cfg.TRUNK_TONES[rng.randi_range(0, Cfg.TRUNK_TONES.size() - 1)]
	var cy := float(th + 2)
	for y in th + 2:
		vox[Vector3i(0, y, 0)] = trunk
	var r0: float = [2.0, 2.5][rng.randi_range(0, 1)]
	_ellipsoid(vox, Vector3(0, cy, 0), Vector3(r0, r0, r0), ramp, tier, rng, 0.0)
	for k in 2 + index % 3:
		var c := Vector3(rng.randi_range(-2, 2), cy + rng.randi_range(-1, 2), rng.randi_range(-2, 2))
		var r: float = [1.5, 2.0][rng.randi_range(0, 1)]
		_ellipsoid(vox, c, Vector3(r, r, r), ramp, clampi(tier + rng.randi_range(-1, 1), 0, ramp.size() - 1), rng, 0.0)
## 1..3 low balls of deep green. From variant 3 on a few berries sit on top.
static func _bush(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var tier := 2 + rng.randi_range(0, 1)
	var n := 1 + index % 3
	for k in n:
		var r: float = [1.0, 1.5, 1.8][rng.randi_range(0, 2)]
		var c := Vector3(0, r * 0.55, 0)
		if k > 0:
			c.x = float(rng.randi_range(-2, 2))
			c.z = float(rng.randi_range(-2, 2))
		_ellipsoid(vox, c, Vector3(r, r * 0.8, r), ramp, tier, rng, 0.1)
	if index >= 3:
		var berry: Color = Cfg.BERRY_COLORS[rng.randi_range(0, Cfg.BERRY_COLORS.size() - 1)]
		for k in 2 + rng.randi_range(0, 1):
			var x := rng.randi_range(-2, 2)
			var z := rng.randi_range(-2, 2)
			var top := _column_top(vox, x, z)
			if top >= 0:
				vox[Vector3i(x, top + 1, z)] = berry
## A ragged dark-green patch one voxel high with 4..8 stems (blossom on top). Two blossom colours per variant, patch radius by index.
static func _flower_patch(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.LEAF_RAMP
	var r: float = 1.5 + 0.25 * float(index % 4)
	var cols: Array[Color] = []
	var first := rng.randi_range(0, Cfg.FLOWER_COLORS.size() - 1)
	cols.append(Cfg.FLOWER_COLORS[first])
	cols.append(Cfg.FLOWER_COLORS[(first + 1 + rng.randi_range(0, Cfg.FLOWER_COLORS.size() - 2)) % Cfg.FLOWER_COLORS.size()])
	var cells: Array[Vector2i] = []
	var ri := ceili(r)
	for z in range(-ri, ri + 1):
		for x in range(-ri, ri + 1):
			if Vector2(x, z).length() <= r and (Vector2(x, z).length() < r - 0.6 or rng.randf() < 0.6):
				vox[Vector3i(x, 0, z)] = ramp[3]
				cells.append(Vector2i(x, z))
	var stems := 4 + rng.randi_range(0, 4)
	for k in stems:
		var c := cells[rng.randi_range(0, cells.size() - 1)]
		vox[Vector3i(c.x, 1, c.y)] = ramp[2]
		vox[Vector3i(c.x, 2, c.y)] = cols[k % 2]
## 2..4 squashed stone blobs (count by index % 3), the biggest in the middle. Tops one tier lighter.
static func _boulder_cluster(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var ramp: Array = Cfg.STONE_RAMP
	var n := 2 + index % 3
	var main_r: float = [1.5, 1.8, 2.2][rng.randi_range(0, 2)]
	_ellipsoid(vox, Vector3(0, main_r * 0.45, 0), Vector3(main_r, main_r * 0.7, main_r), ramp, 1 + rng.randi_range(0, 1), rng, 0.08)
	for k in n - 1:
		var r: float = [1.0, 1.3, 1.6][rng.randi_range(0, 2)]
		var ang := rng.randf() * TAU
		var dist := main_r + r * 0.4 + rng.randf_range(0.0, 0.8)
		var c := Vector3(roundf(cos(ang) * dist), r * 0.4, roundf(sin(ang) * dist))
		_ellipsoid(vox, c, Vector3(r, r * 0.7, r), ramp, 1 + rng.randi_range(0, 1), rng, 0.08)
## Fence segment along x. Five forms: length 5 / 7 / 9 / 7 / 9 voxels, posts at both ends and the middle, 1 or 2 rails, the last form has a gap.
@warning_ignore("integer_division")
static func _fence(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var forms: Array = [[5, 3, 1, false], [7, 3, 2, false], [9, 4, 2, false], [7, 4, 1, false], [9, 3, 2, true]]
	var f: Array = forms[index % forms.size()]
	var length: int = f[0]
	var post_h: int = f[1]
	var rails: int = f[2]
	var broken: bool = f[3]
	var tone := rng.randi_range(0, Cfg.WOOD_TONES.size() - 1)
	var post_col := Cfg.WOOD_DARK
	var rail_col: Color = Cfg.WOOD_TONES[tone]
	var half := (length - 1) / 2
	for x in range(-half, half + 1):
		var is_post := x == -half or x == 0 or x == half
		if is_post:
			for y in post_h:
				vox[Vector3i(x, y, 0)] = post_col
		else:
			vox[Vector3i(x, 1, 0)] = rail_col
			if rails == 2:
				vox[Vector3i(x, 2, 0)] = rail_col
	if broken:
		var gap := rng.randi_range(1, 2)
		for x in range(gap, gap + 2):
			vox.erase(Vector3i(x, 1, 0))
			vox.erase(Vector3i(x, 2, 0))
## Wooden post with a glowing voxel. Forms by index: 0..2 lamp on top (post 4 / 5 / 6, cap 3x3 / 1 / none), 3 hanging lamp on an arm, 4 same on a stone base.
static func _lantern(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var glow: Color = Cfg.LANTERN_GLOW[rng.randi_range(0, Cfg.LANTERN_GLOW.size() - 1)]
	var wood: Color = Cfg.WOOD_TONES[rng.randi_range(0, Cfg.WOOD_TONES.size() - 1)]
	var dark := Cfg.WOOD_DARK
	var form := index % 5
	var ph := 4 + form % 3
	if form >= 3:
		ph = 5 + (form - 3)
	for y in ph:
		vox[Vector3i(0, y, 0)] = wood
	if form < 3:
		vox[Vector3i(0, ph, 0)] = glow
		if form == 0:
			for z in range(-1, 2):
				for x in range(-1, 2):
					vox[Vector3i(x, ph + 1, z)] = dark
		elif form == 1:
			vox[Vector3i(0, ph + 1, 0)] = dark
	else:
		vox[Vector3i(0, ph, 0)] = dark
		vox[Vector3i(1, ph - 1, 0)] = wood
		vox[Vector3i(2, ph - 1, 0)] = wood
		vox[Vector3i(2, ph - 2, 0)] = glow
		if form == 4:
			for z in range(-1, 2):
				for x in range(-1, 2):
					vox[Vector3i(x, 0, z)] = Cfg.STONE_RAMP[1]
			vox[Vector3i(0, 0, 0)] = wood
## 1..3 mushrooms (count by index % 3): cream stem 1..3 high, round cap of radius 1..2 in a pink / peach / lavender tier, one spot on caps of radius >= 1.5.
static func _mushroom(vox: Dictionary, rng: RandomNumberGenerator, index: int) -> void:
	var count := 1 + index % 3
	var cap_col: Color = Cfg.MUSHROOM_CAPS[(index + rng.randi_range(0, 1)) % Cfg.MUSHROOM_CAPS.size()]
	var spots: Array[Vector2i] = [Vector2i(0, 0), Vector2i(3, 1), Vector2i(-2, -3)]
	for k in count:
		var o: Vector2i = spots[k]
		var sh := 1 + rng.randi_range(0, 2)
		var r: float = [1.0, 1.5, 2.0][rng.randi_range(0, 2)]
		for y in sh:
			vox[Vector3i(o.x, y, o.y)] = Cfg.MUSHROOM_STEM
		_disc(vox, sh, r, cap_col, o)
		if r >= 1.5:
			_disc(vox, sh + 1, r - 1.0, cap_col, o)
			vox[Vector3i(o.x + 1, sh + 1, o.y)] = Cfg.MUSHROOM_SPOT if r >= 2.0 else cap_col
# --- shape helpers ---------------------------------------------------------------------------------------------------------------
## Filled ellipsoid, centre `c` in voxel units (y = height of the centre above the ground, voxel (x, y, z) has its centre at (x, y + 0.5, z)).
## Voxels whose upper neighbour is outside use ramp[tier - 1] (a lighter top). `drop` = chance to leave out a voxel of the outer shell.
static func _ellipsoid(vox: Dictionary, c: Vector3, r: Vector3, ramp: Array, tier: int, rng: RandomNumberGenerator, drop: float) -> void:
	for y in range(floori(c.y - r.y) - 1, ceili(c.y + r.y) + 1):
		if y < 0:
			continue
		for z in range(floori(c.z - r.z) - 1, ceili(c.z + r.z) + 2):
			for x in range(floori(c.x - r.x) - 1, ceili(c.x + r.x) + 2):
				var d := Vector3((x - c.x) / r.x, (y + 0.5 - c.y) / r.y, (z - c.z) / r.z)
				var d2 := d.length_squared()
				if d2 > 1.0:
					continue
				if drop > 0.0 and d2 > 0.55 and rng.randf() < drop:
					continue
				var up := Vector3(d.x, (y + 1.5 - c.y) / r.y, d.z)
				var t := tier - (1 if up.length_squared() > 1.0 else 0)
				vox[Vector3i(x, y, z)] = ramp[clampi(t, 0, ramp.size() - 1)]
## One layer at height y: every voxel within radius r of `centre` (xz).
static func _disc(vox: Dictionary, y: int, r: float, col: Color, centre: Vector2i = Vector2i.ZERO) -> void:
	var ri := ceili(r)
	for z in range(-ri, ri + 1):
		for x in range(-ri, ri + 1):
			if Vector2(x, z).length() <= r:
				vox[Vector3i(centre.x + x, y, centre.y + z)] = col
## Highest voxel y of column (x, z), -1 when the column is empty.
static func _column_top(vox: Dictionary, x: int, z: int) -> int:
	var top := -1
	for k: Vector3i in vox:
		if k.x == x and k.z == z and k.y > top:
			top = k.y
	return top
# --- hash, extent, mesh ----------------------------------------------------------------------------------------------------------
static func _key_less(a: Vector3i, b: Vector3i) -> bool:
	if a.y != b.y:
		return a.y < b.y
	if a.z != b.z:
		return a.z < b.z
	return a.x < b.x
static func _sorted_keys(vox: Dictionary) -> Array:
	var keys := vox.keys()
	keys.sort_custom(_key_less)
	return keys
## FNV-1a over the voxels sorted by (y, z, x): position and colour.
static func voxel_hash(vox: Dictionary) -> int:
	var h := 2166136261
	for k: Vector3i in _sorted_keys(vox):
		var col: Color = vox[k]
		for v: int in [k.x, k.y, k.z, col.to_rgba32()]:
			h = ((h ^ (v & 0xFFFFFFFF)) * 16777619) & 0xFFFFFFFF
	return h
## [min, max] voxel (both Vector3i, max inclusive). Empty model: [Vector3i.ZERO, Vector3i(-1, -1, -1)].
static func extent(vox: Dictionary) -> Array:
	if vox.is_empty():
		return [Vector3i.ZERO, Vector3i(-1, -1, -1)]
	var lo := Vector3i(1 << 30, 1 << 30, 1 << 30)
	var hi := Vector3i(-(1 << 30), -(1 << 30), -(1 << 30))
	for k: Vector3i in vox:
		lo = Vector3i(mini(lo.x, k.x), mini(lo.y, k.y), mini(lo.z, k.z))
		hi = Vector3i(maxi(hi.x, k.x), maxi(hi.y, k.y), maxi(hi.z, k.z))
	return [lo, hi]
## Hidden faces culled; vertex colour = voxel colour x FACE_SHADE; voxel (0, 0, 0) centred on the origin in x / z, bottom on y = 0.
## No surface for an empty model.
static func build_mesh(vox: Dictionary) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var s: float = Voxel.VOXEL_SIZE
	var shift := Vector3(0.5, 0.0, 0.5)
	for k: Vector3i in _sorted_keys(vox):
		var base: Color = vox[k]
		for f in 6:
			var n: Vector3i = FACE_NORMALS[f]
			if vox.has(k + n):
				continue
			var shade: float = Voxel.FACE_SHADE[f]
			var c := Color(base.r * shade, base.g * shade, base.b * shade, 1.0)
			var o := verts.size()
			for corner: Vector3 in FACE_CORNERS[f]:
				verts.append((Vector3(k) + corner - shift) * s)
				normals.append(Vector3(n))
				cols.append(c)
			idx.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	var m := ArrayMesh.new()
	if verts.is_empty():
		return m
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m
# --- variant picker --------------------------------------------------------------------------------------------------------------
## Variant per grid cell. Start variant = hash of (cell, seed, salt); it is moved on to the next variant while an already picked 8-neighbour
## uses it. With `count` > number of already picked neighbours there is always a free variant, so in raster order (4 picked neighbours) any
## species with 5+ variants never gets two identical neighbours, diagonals included. Cells keep their pick (asked twice = same answer).
class Picker extends RefCounted:
	var _seed := 0
	var _count := 1
	var _assigned := {}   # Vector2i -> int
	func _init(p_seed: int, species_salt: int, p_count: int) -> void:
		_seed = p_seed ^ species_salt
		_count = maxi(p_count, 1)
	func pick(cell: Vector2i) -> int:
		if _assigned.has(cell):
			return _assigned[cell]
		var used := {}   # variant -> how many picked neighbours hold it
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				var n := Vector2i(cell.x + dx, cell.y + dz)
				if (dx != 0 or dz != 0) and _assigned.has(n):
					var v: int = _assigned[n]
					used[v] = int(used.get(v, 0)) + 1
		var start := cell_hash(cell.x, cell.y, _seed) % _count
		var best := start
		var best_used := 1 << 30
		for j in _count:
			var v := (start + j) % _count
			var u := int(used.get(v, 0))
			if u == 0:
				best = v
				break
			if u < best_used:
				best = v
				best_used = u
		_assigned[cell] = best
		return best
	static func cell_hash(x: int, z: int, s: int) -> int:
		var h := ((x * 73856093) ^ (z * 19349663) ^ s) & 0xFFFFFFFF
		h = ((h ^ (h >> 15)) * 2246822519) & 0xFFFFFFFF
		h = ((h ^ (h >> 13)) * 3266489917) & 0xFFFFFFFF
		return h ^ (h >> 16)
# --- instances -------------------------------------------------------------------------------------------------------------------
## Node3D "PropInstances" with one MultiMeshInstance3D per species, variant and chunk (chunk = Cfg.CHUNK_CELLS world units; a MultiMesh holds one
## mesh, so the variants of a species cannot share one). Names "<species>_v<variant>_c<cx>_<cz>". Order is sorted, so the node list is deterministic.
## `places`: species -> Array of {"pos": Vector3 (ground point), "yaw": float, "variant": int}. Unknown species / variants are skipped with a warning.
static func build_multimeshes(places: Dictionary, seed: int) -> Node3D:
	var root := Node3D.new()
	root.name = "PropInstances"
	var species_keys := places.keys()
	species_keys.sort()
	for species: String in species_keys:
		var count := variant_count(species)
		if count == 0:
			push_warning("OverworldPropVariants: unknown species '%s', skipped" % species)
			continue
		var groups := {}   # Vector3i(cx, cz, variant) -> Array of instances
		for inst: Dictionary in places[species]:
			var variant: int = inst["variant"]
			if variant < 0 or variant >= count:
				push_warning("OverworldPropVariants: variant %d of '%s' out of range, skipped" % [variant, species])
				continue
			var pos: Vector3 = inst["pos"]
			var key := Vector3i(floori(pos.x / Cfg.CHUNK_CELLS), floori(pos.z / Cfg.CHUNK_CELLS), variant)
			if not groups.has(key):
				groups[key] = []
			groups[key].append(inst)
		var gkeys := groups.keys()
		gkeys.sort_custom(_group_less)
		for key: Vector3i in gkeys:
			var list: Array = groups[key]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh(species, key.z, seed)
			mm.instance_count = list.size()
			for i in list.size():
				var inst: Dictionary = list[i]
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(inst["yaw"])), inst["pos"]))
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_v%d_c%d_%d" % [species, key.z, key.x, key.y]
			mmi.multimesh = mm
			mmi.material_override = material()
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(mmi)
	return root
static func _group_less(a: Vector3i, b: Vector3i) -> bool:
	if a.x != b.x:
		return a.x < b.x
	if a.y != b.y:
		return a.y < b.y
	return a.z < b.z
## {"multimeshes": MultiMeshInstance3D count (= draw calls), "instances": total instance count} under `root`.
static func stats(root: Node) -> Dictionary:
	var mmis := 0
	var inst := 0
	for n in root.get_children():
		var m := n as MultiMeshInstance3D
		if m != null:
			mmis += 1
			inst += m.multimesh.instance_count
	return {"multimeshes": mmis, "instances": inst}
```

=== scripts/run/overworld_scatter.gd ===
```gdscript
extends RefCounted
## Step 6c3: scenery ruin scatter. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers (seeded integer hash).
## Input (fill the fields, then run(bases)): the island grid (nx, nz, cv = voxels per cell, h = top height in voxels per cell, land, water,
## mesa = mesa id per cell, kind = Style.REGION_* per cell) and `block` = cells already held by a site footprint, a path column or a stamped
## column (1 = held). `bases` = the scenery OverworldPrefab list. Output: `picked`, one Dictionary per ruin:
##   name, tag (variant_tag), pv (turned prefab), box (Rect2i voxel columns), origin (pivot column), floor_y, mesa, region, level (relax rung).
## Rules (Cfg in data/run/overworld_stamp.gd):
##   ground   every cell under the box is land, dry, on a mesa top (cell height = top of its mesa) or in RUINED_HILL, and all of them have the
##            same height: the prefab floor sits on the ground, every column reaches it.
##   clear    no cell under the box lies within SCATTER_CLEAR cells of `block`; the ring of cells around the box is land, dry and not lower
##            than the floor (no overhang past a rim). Relax rung 2 drops the "not lower" part.
##   spacing  SCATTER_SPACING cells between two ruins (rung 1 and 2: one less).
##   count    seeded in SCATTER_MIN .. SCATTER_MAX. Pass 1 puts one ruin on each mesa first, pass 2 fills up from the shuffled cells.
##   variant  the least used prefab of the list first, then a seeded order; rotation, mirror and the offset inside the cell are seeded hashes.
## Candidate cells are sorted by a seeded hash of the cell index: same terrain + seed = same ruins.
const Cfg = preload("res://data/run/overworld_stamp.gd")
const Style = preload("res://data/run/overworld_style.gd")
var nx := 0
var nz := 0
var cv := 4
var seed_used := 0
var h := PackedInt32Array()
var land := PackedByteArray()
var water := PackedByteArray()
var mesa := PackedByteArray()
var kind := PackedByteArray()
var block := PackedByteArray()
var picked: Array[Dictionary] = []
var want := 0                  # seeded target count
var eligible := 0              # cells that may start a ruin
var level := 0                 # relax rung reached (0 = rules as written)
var build_ms := 0.0
var _elig := PackedByteArray()
var _used := PackedByteArray()
var _mtop := PackedInt32Array()
var _variants := {}            # "name|steps|mirror" -> turned prefab
func run(bases: Array) -> void:
	var t0 := Time.get_ticks_usec()
	var total := nx * nz
	if bases.is_empty() or total <= 0 or h.size() != total or land.size() != total or water.size() != total \
			or mesa.size() != total or kind.size() != total or block.size() != total:
		return
	var sd := seed_used & 0x7fffffff
	_mtop.resize(256)
	_mtop.fill(-1)
	for i in total:
		if land[i] == 1 and mesa[i] != 0:
			_mtop[mesa[i]] = maxi(_mtop[mesa[i]], h[i])
	var near := _dilate(block, Cfg.SCATTER_CLEAR)
	_elig.resize(total)
	_elig.fill(0)
	var keys: Array[int] = []
	for i in total:
		if land[i] == 0 or water[i] == 1 or near[i] == 1:
			continue
		var on_top := mesa[i] != 0 and h[i] == _mtop[mesa[i]]
		if on_top or kind[i] == Style.REGION_RUINED_HILL:
			_elig[i] = 1
			keys.append(_hash(i, 0, 3, Cfg.SCATTER_SALT ^ sd) * total + i)
	eligible = keys.size()
	keys.sort()
	var cands: Array[int] = []
	for k in keys:
		cands.append(k % total)
	want = Cfg.SCATTER_MIN + _hash(sd, 1, 5, Cfg.SCATTER_SALT) % (Cfg.SCATTER_MAX - Cfg.SCATTER_MIN + 1)
	_used.resize(total)
	_used.fill(0)
	var uses := {}
	for b in bases:
		uses[b.name] = 0
	level = 0
	while level <= 2:
		var spacing: int = Cfg.SCATTER_SPACING if level == 0 else maxi(Cfg.SCATTER_SPACING - 1, 0)
		var strict := level < 2
		if level == 0:
			# Pass 1: one ruin per mesa, mesa numbers ascending.
			var ids := {}
			for c in cands:
				if mesa[c] != 0:
					ids[mesa[c]] = true
			var order: Array = ids.keys()
			order.sort()
			for m: int in order:
				if picked.size() >= want:
					break
				for c in cands:
					if mesa[c] == m and _try_cell(c, bases, uses, spacing, strict):
						break
		# Pass 2: the shuffled cells.
		for c in cands:
			if picked.size() >= want:
				break
			_try_cell(c, bases, uses, spacing, strict)
		if picked.size() >= Cfg.SCATTER_MIN:
			break
		level += 1
	build_ms = (Time.get_ticks_usec() - t0) / 1000.0
## Tries the prefabs of `bases` at cell `c` (least used first). true = a ruin was placed.
@warning_ignore("integer_division")
func _try_cell(c: int, bases: Array, uses: Dictionary, spacing: int, strict: bool) -> bool:
	var sd := seed_used & 0x7fffffff
	var salt: int = Cfg.SCATTER_SALT ^ sd
	var keys: Array[int] = []
	for i in bases.size():
		keys.append((int(uses[bases[i].name]) * 1000 + _hash(c, i, 7, salt) % 1000) * 16 + i)
	keys.sort()
	var cx := c % nx
	var cz := c / nx
	var jr: int = Cfg.SCATTER_JITTER
	for key in keys:
		var i := key % 16
		var base: RefCounted = bases[i]
		var mirror := _hash(c, i, 11, salt) % 2 == 1
		var steps := _hash(c, i, 13, salt) % 4
		var pv := _variant(base, mirror, steps)
		var jx := _hash(c, i, 17, salt) % (2 * jr + 1) - jr
		var jz := _hash(c, i, 19, salt) % (2 * jr + 1) - jr
		var box := Rect2i(cx * cv + cv / 2 - pv.width / 2 + jx, cz * cv + cv / 2 - pv.depth / 2 + jz, pv.width, pv.depth)
		var fy := _fits(box, strict)
		if fy < 0:
			continue
		_mark(box, spacing)
		uses[base.name] = int(uses[base.name]) + 1
		picked.append({"name": base.name, "tag": pv.variant_tag, "pv": pv, "box": box, "floor_y": fy,
				"origin": Vector2i(box.position.x + pv.pivot.x, box.position.y + pv.pivot.y), "mesa": mesa[c], "region": kind[c], "level": level})
		return true
	return false
## Floor height when the ruin box fits (see the header), -1 when not.
@warning_ignore("integer_division")
func _fits(box: Rect2i, strict: bool) -> int:
	if box.position.x < 0 or box.position.y < 0 or box.end.x > nx * cv or box.end.y > nz * cv:
		return -1
	var x_lo := box.position.x / cv
	var z_lo := box.position.y / cv
	var x_hi := (box.end.x - 1) / cv
	var z_hi := (box.end.y - 1) / cv
	if x_lo < 1 or z_lo < 1 or x_hi > nx - 2 or z_hi > nz - 2:
		return -1
	var fy := h[z_lo * nx + x_lo]
	for z in range(z_lo, z_hi + 1):
		for x in range(x_lo, x_hi + 1):
			var i := z * nx + x
			if _elig[i] == 0 or h[i] != fy or _used[i] == 1:
				return -1
	for z in range(z_lo - 1, z_hi + 2):
		for x in range(x_lo - 1, x_hi + 2):
			var i := z * nx + x
			if land[i] == 0 or water[i] == 1:
				return -1
			if strict and h[i] < fy:
				return -1
	return fy
## Marks the cells of `box` plus `spacing` cells around as used.
@warning_ignore("integer_division")
func _mark(box: Rect2i, spacing: int) -> void:
	var x_lo := maxi(box.position.x / cv - spacing, 0)
	var z_lo := maxi(box.position.y / cv - spacing, 0)
	var x_hi := mini((box.end.x - 1) / cv + spacing, nx - 1)
	var z_hi := mini((box.end.y - 1) / cv + spacing, nz - 1)
	for z in range(z_lo, z_hi + 1):
		for x in range(x_lo, x_hi + 1):
			_used[z * nx + x] = 1
func _variant(base: RefCounted, mirror: bool, steps: int) -> RefCounted:
	var key := "%s|%d|%d" % [base.name, steps, 1 if mirror else 0]
	var v: Variant = _variants.get(key)
	if v == null:
		v = base.variant(steps, mirror)
		_variants[key] = v
	return v
## `src` with every 1 grown by `r` cells (square).
func _dilate(src: PackedByteArray, r: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(nx * nz)
	out.fill(0)
	for z in nz:
		for x in nx:
			if src[z * nx + x] == 0:
				continue
			for dz in range(maxi(z - r, 0), mini(z + r, nz - 1) + 1):
				for dx in range(maxi(x - r, 0), mini(x + r, nx - 1) + 1):
					out[dz * nx + dx] = 1
	return out
## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff (same as OverworldStamp._hash).
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
```

=== scripts/run/overworld_sites.gd ===
```gdscript
extends RefCounted
## Step 4a: candidate scoring for the voxel overworld. Pure logic (RefCounted), no nodes, no class_name (use preload).
## Terrain first: reads the island terrain (land, heights_vox, region_kinds, mesa_ids, water, water_kind) and the RunMap (read-only),
## never changes either. Output: per node (START = id -1 included) a scored footprint site, a ranked candidate list for step 4b,
## per-type heatmaps for the debug view. Weights and shapes: data/run/overworld_sites.gd.
## Cells are terrain cells (index space ix, iz; world cell = (x0 + ix, z0 + iz)). x = layer axis (west to east), z = column axis.
## Anchor: layer -> x share of the land width (START far west, boss far east), column -> z share of the local land depth, plus a small
## pos_jitter. Search band around the anchor is narrower than half a layer spacing, so west-east layer order holds by construction.
## Candidate = footprint rect (top-left cell). Hard rules: footprint + RING_CLEAR cells all land and dry, relief (max - min height) <=
## RELIEF_MAX (+ slack), centre in the band, MIN_GAP to other sites. Ledge cells (callable given) in the footprint only cost score ("ledge"
## term): step 4c flattens them, and a hard ban would keep every footprint off the mesa rim, so a boss could never see a cliff side.
## Score = sum(weight * term), terms 0..1 (see Cfg.WEIGHTS). Nothing fits -> relaxation ladder (boss: fewer cliff sides, then relief
## slack, then off the mesa); the rung used is recorded in Site.relax. Nothing at all -> `failed`.
## Tie-breaks: score quantised to 1e-6, then distance to the anchor, then iz, then ix. No random numbers: same terrain + RunMap = same sites.
## Step 4b: after the greedy pick, the RunMap edges (plus START -> each layer-0 node) are checked as straight segments between the chosen
## footprint centres. A crossing (or a collinear overlap; touching at a shared node is fine) re-picks one node of a crossing from its own ranked
## candidates (the best one that keeps MIN_GAP and removes every crossing at that node; failing that the one with the fewest). Node order:
## most crossings, then least important type (reverse TYPE_ORDER), then lowest id. Each re-pick lowers the total, so it ends; leftovers stay in `crossings`.
const Cfg = preload("res://data/run/overworld_sites.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")
const START_ID := -1
const NEG := -1.0e9
const KINDS := 6
const TERM_NAMES: Array[String] = ["flat", "near", "region", "mesa", "low", "high", "water", "crossing", "saddle", "foot", "cliff_sides", "mesa_size", "west", "ledge"]
const Q := 1000000.0
class Site extends RefCounted:
	var id := 0
	var type_key := ""
	var layer := -1             # -1 = start
	var col := 0
	var anchor := Vector2.ZERO  # ideal anchor, world cells
	var band := Rect2i()        # allowed centre cells, world cells (end exclusive)
	var rect := Rect2i()        # chosen footprint, world cells
	var centre := Vector2.ZERO  # same convention as OverworldLayout.node_pos
	var score := 0.0
	var terms := {}             # term -> {value, weight, contrib}
	var rank := 0               # 1-based rank in the band under the rung used
	var in_band := 0            # valid candidates in the band under the rung used
	var relax := ""             # "" = hard rules as written; else the rung used
	var skipped: Array[Dictionary] = []   # higher-ranked candidates passed over: {x, z, score, why}
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var seed_used := 0
var build_ms := 0.0
var land_x0 := 0
var land_x1 := 0
var lowland := 0
var sites := {}                      # node id -> Site
var order: Array[int] = []           # pick order
var failed: Array[Dictionary] = []   # {id, type, why}
var candidates := {}                 # node id -> Array[Dictionary] {x, z, score}, best first, world cells (top-left)
var footprints := {}                 # type key -> Vector2i, cells
var dbg := DebugScript.new()
var edges: Array[Vector2i] = []        # step 4b: (from id, to id), RunMap edges then START -> layer 0
var crossings: Array = []              # step 4b: remaining crossing pairs [edge, edge]; empty = all edges are free
var repicks: Array[Dictionary] = []    # step 4b: {id, type, from, to, rank, before, after}
var _pool := {}                        # node id -> {sp, rung, ri, band, cands} ranked candidates for the re-pick
var _pos2 := {}                        # node id -> Vector2i(centre * 2), exact integer geometry
var _land := PackedByteArray()
var _h := PackedInt32Array()
var _water := PackedByteArray()
var _river := PackedByteArray()
var _mesa := PackedByteArray()
var _mesa_id := PackedByteArray()
var _kind := PackedByteArray()
var _ledge := PackedByteArray()
var _sat_land := PackedInt32Array()
var _sat_water := PackedInt32Array()
var _sat_mesa := PackedInt32Array()
var _sat_ledge := PackedInt32Array()
var _sat_hsum := PackedInt32Array()
var _sat_kind: Array = []
var _d_water := PackedByteArray()
var _d_river := PackedByteArray()
var _d_mesa := PackedByteArray()
var _zmin := PackedInt32Array()
var _zmax := PackedInt32Array()
var _mesa_top_area := {}
var _mesa_top_max := 1
var _mesa_info := {}                 # mesa id -> {x0, x1, z0, z1, cx, cz, cells, top}
var boss_mesa := 0                   # mesa id the boss is anchored on (0 = none: east-end anchor)
var _u_last := 0.0
var _win := {}
var _maps := {}                      # type key -> {hard, relief, score, terms, sides}
## `t` = OverworldTerrain.Terrain (island mode), `map` = RunMap (read-only), `ledge_fn` = Callable(ix, iz) -> bool, e.g. OverworldVoxelTerrain.has_ledge.
static func build(t: Object, map: RefCounted, seed: int, ledge_fn: Callable = Callable()) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/run/overworld_sites.gd") as GDScript).new()
	r.seed_used = seed
	r.dbg.stage_begin("sites_fields")
	r._prepare(t, ledge_fn)
	r.dbg.stage_end("sites_fields")
	r.dbg.stage_begin("sites_scores")
	for key in Cfg.TYPE_ORDER:
		r._build_type_map(key)
	r.dbg.stage_end("sites_scores")
	r.dbg.stage_begin("sites_pick")
	r._pick_all(map)
	r.dbg.stage_end("sites_pick")
	r.dbg.stage_begin("sites_cross")
	r._resolve_crossings(map)
	r.dbg.stage_end("sites_cross")
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
# --- public read API ------------------------------------------------------------------------------------------------------
## Per-cell base score of a type (everything except "near"), row-major, NEG where a hard rule fails. For the heatmap.
func heat(type_key: String) -> PackedFloat32Array:
	return _maps[type_key]["score"]
## Vector2(min, max) of the valid scores of a type.
func heat_range(type_key: String) -> Vector2:
	var s: PackedFloat32Array = _maps[type_key]["score"]
	var lo := INF
	var hi := -INF
	for v in s:
		if v > NEG * 0.5:
			lo = minf(lo, v)
			hi = maxf(hi, v)
	return Vector2(lo, hi) if hi > -INF else Vector2.ZERO
func type_key_of(node_type: int) -> String:
	return Cfg.TYPE_KEYS[node_type]
## One site's score breakdown as text: every term, the rung, the rank and the candidates passed over.
func explain_text(id: int) -> String:
	if not sites.has(id):
		return "site %d: none (%s)" % [id, _fail_why(id)]
	var s: Site = sites[id]
	var parts := PackedStringArray()
	for n in TERM_NAMES:
		if s.terms.has(n):
			var e: Dictionary = s.terms[n]
			parts.append("%s %.2f*%.1f=%.2f" % [n, e["value"], e["weight"], e["contrib"]])
	var out := "site %d %s rect(%d,%d %dx%d) score %.3f rank %d/%d%s :: %s" % [id, s.type_key, s.rect.position.x, s.rect.position.y,
			s.rect.size.x, s.rect.size.y, s.score, s.rank, s.in_band, "" if s.relax == "" else " relaxed[" + s.relax + "]", " ".join(parts)]
	for sk in s.skipped:
		out += "\n    passed over (%d,%d) %.3f: %s" % [sk["x"], sk["z"], sk["score"], sk["why"]]
	return out
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array = sites.keys()
	ids.sort()
	for id in ids:
		out.append(explain_text(id))
	for f in failed:
		out.append("site %d %s: FAILED %s" % [f["id"], f["type"], f["why"]])
	for r in repicks:
		out.append("repick %d %s (%d,%d) -> (%d,%d) rank %d: crossings %d -> %d" % [r["id"], r["type"], r["from"].x, r["from"].y, r["to"].x, r["to"].y, r["rank"], r["before"], r["after"]])
	out.append("edges %d, repicks %d, crossings left %d" % [edges.size(), repicks.size(), crossings.size()])
	for p in crossings:
		out.append("    crossing %d-%d x %d-%d" % [p[0].x, p[0].y, p[1].x, p[1].y])
	return out
func content_hash() -> String:
	var ids: Array = sites.keys()
	ids.sort()
	var flat: Array = []
	for id in ids:
		var s: Site = sites[id]
		flat.append([id, s.type_key, s.rect, roundi(s.score * Q), s.rank, s.in_band, s.relax])
		var c: Array = []
		for e in candidates.get(id, []):
			c.append([e["x"], e["z"], roundi(float(e["score"]) * Q)])
		flat.append(c)
	for f in failed:
		flat.append([f["id"], f["why"]])
	flat.append([edges.size(), crossings.size()])
	for r in repicks:
		flat.append([r["id"], r["from"], r["to"], r["rank"], r["before"], r["after"]])
	return DebugScript.hash_variant(flat)
## Rule violations of the chosen sites, re-checked from the terrain arrays (not from the scoring caches). Empty = all rules hold.
func check_rules(map: RefCounted) -> Array[String]:
	var bad: Array[String] = []
	var ids: Array = sites.keys()
	ids.sort()
	var ring := Cfg.RING_CLEAR
	for id in ids:
		var s: Site = sites[id]
		var ix := s.rect.position.x - x0
		var iz := s.rect.position.y - z0
		var fw := s.rect.size.x
		var fh := s.rect.size.y
		var hmin := 1 << 20
		var hmax := -1
		for z in range(iz - ring, iz + fh + ring):
			for x in range(ix - ring, ix + fw + ring):
				if x < 0 or z < 0 or x >= nx or z >= nz or _land[z * nx + x] == 0:
					bad.append("%d: footprint ring off land at (%d,%d)" % [id, x + x0, z + z0])
					continue
				if _water[z * nx + x] == 1:
					bad.append("%d: water at (%d,%d)" % [id, x + x0, z + z0])
				var inside := x >= ix and x < ix + fw and z >= iz and z < iz + fh
				if inside:
					hmin = mini(hmin, _h[z * nx + x])
					hmax = maxi(hmax, _h[z * nx + x])
		var slack := 1 if s.relax.contains("slack") else 0
		if hmax - hmin > int(Cfg.RELIEF_MAX[s.type_key]) + slack:
			bad.append("%d: relief %d > %d" % [id, hmax - hmin, int(Cfg.RELIEF_MAX[s.type_key]) + slack])
		var cx := ix + (fw >> 1)
		var cz := iz + (fh >> 1)
		if cx < s.band.position.x - x0 or cx >= s.band.end.x - x0 or cz < s.band.position.y - z0 or cz >= s.band.end.y - z0:
			bad.append("%d: centre outside its band" % id)
	for a in ids:
		for b in ids:
			if int(a) < int(b):
				var ra: Rect2i = (sites[a] as Site).rect
				var rb: Rect2i = (sites[b] as Site).rect
				if ra.grow(Cfg.MIN_GAP).intersects(rb):
					bad.append("%d and %d closer than MIN_GAP" % [a, b])
	# West-east layer order on footprint centres.
	var cxs := {}
	for id in ids:
		cxs[id] = (sites[id] as Site).centre.x
	for a in ids:
		for b in ids:
			var la := _layer_of(map, int(a))
			var lb := _layer_of(map, int(b))
			if la < lb and not (cxs[a] < cxs[b]):
				bad.append("layer order: %d (layer %d) not west of %d (layer %d)" % [a, la, b, lb])
	return bad
# --- fields ---------------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _prepare(t: Object, ledge_fn: Callable) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = roundi(1.0 / OverworldVoxel.VOXEL_SIZE)
	var total := nx * nz
	_land = t.land
	_h = PackedInt32Array()
	if t.heights_vox.size() == total:
		_h = t.heights_vox
	else:
		_h.resize(total)
		for i in total:
			_h[i] = t.levels[i] * 2 if _land[i] == 1 else -1
	_water = t.water if t.water.size() == total else PackedByteArray()
	if _water.size() != total:
		_water.resize(total)
	_river = PackedByteArray()
	_river.resize(total)
	for i in total:
		if _water[i] == 1 and (t.water_kind.size() != total or t.water_kind[i] == 1):
			_river[i] = 1
	_mesa_id = t.mesa_ids if t.mesa_ids.size() == total else PackedByteArray()
	if _mesa_id.size() != total:
		_mesa_id.resize(total)
	_mesa = PackedByteArray()
	_mesa.resize(total)
	for i in total:
		_mesa[i] = 1 if _mesa_id[i] > 0 else 0
	_kind = t.region_kinds if t.region_kinds.size() == total else PackedByteArray()
	if _kind.size() != total:
		_kind.resize(total)
		_kind.fill(255)
	_ledge = PackedByteArray()
	_ledge.resize(total)
	if ledge_fn.is_valid():
		for iz in nz:
			for ix in nx:
				if _land[iz * nx + ix] == 1 and ledge_fn.call(ix, iz):
					_ledge[iz * nx + ix] = 1
	# Land extents, local depth per column (smoothed), lowland height (most common land height).
	land_x0 = nx
	land_x1 = -1
	var zmin_c := PackedInt32Array()
	var zmax_c := PackedInt32Array()
	zmin_c.resize(nx)
	zmax_c.resize(nx)
	zmin_c.fill(nz)
	zmax_c.fill(-1)
	var hist := {}
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if _land[i] == 0:
				continue
			land_x0 = mini(land_x0, ix)
			land_x1 = maxi(land_x1, ix)
			zmin_c[ix] = mini(zmin_c[ix], iz)
			zmax_c[ix] = maxi(zmax_c[ix], iz)
			hist[_h[i]] = int(hist.get(_h[i], 0)) + 1
	var hk: Array = hist.keys()
	hk.sort()
	var best := -1
	for k in hk:
		if int(hist[k]) > best:
			best = int(hist[k])
			lowland = int(k)
	_zmin = PackedInt32Array()
	_zmax = PackedInt32Array()
	_zmin.resize(nx)
	_zmax.resize(nx)
	for ix in nx:
		var lo := nz
		var hi := -1
		for k in range(maxi(ix - Cfg.BAND_SMOOTH, 0), mini(ix + Cfg.BAND_SMOOTH, nx - 1) + 1):
			if zmax_c[k] >= 0:
				lo = mini(lo, zmin_c[k])
				hi = maxi(hi, zmax_c[k])
		_zmin[ix] = lo
		_zmax[ix] = hi
	# Flat top area per mesa (cells at the mesa's highest height).
	var mtop := {}
	for i in total:
		if _mesa_id[i] > 0:
			mtop[_mesa_id[i]] = maxi(int(mtop.get(_mesa_id[i], -1)), _h[i])
	_mesa_top_area.clear()
	_mesa_top_max = 1
	for i in total:
		var m := _mesa_id[i]
		if m > 0 and _h[i] == int(mtop[m]):
			_mesa_top_area[m] = int(_mesa_top_area.get(m, 0)) + 1
			_mesa_top_max = maxi(_mesa_top_max, int(_mesa_top_area[m]))
	_mesa_info.clear()
	for iz in nz:
		for ix in nx:
			var m := _mesa_id[iz * nx + ix]
			if m == 0:
				continue
			if not _mesa_info.has(m):
				_mesa_info[m] = {"x0": ix, "x1": ix, "z0": iz, "z1": iz, "sx": 0, "sz": 0, "cells": 0, "top": int(_mesa_top_area.get(m, 0))}
			var e: Dictionary = _mesa_info[m]
			e["x0"] = mini(e["x0"], ix)
			e["x1"] = maxi(e["x1"], ix)
			e["z0"] = mini(e["z0"], iz)
			e["z1"] = maxi(e["z1"], iz)
			e["sx"] = int(e["sx"]) + ix
			e["sz"] = int(e["sz"]) + iz
			e["cells"] = int(e["cells"]) + 1
	for m in _mesa_info.keys():
		var e: Dictionary = _mesa_info[m]
		e["cx"] = float(e["sx"]) / float(e["cells"])
		e["cz"] = float(e["sz"]) / float(e["cells"])
	_sat_land = _sat_bytes(_land)
	_sat_water = _sat_bytes(_water)
	_sat_mesa = _sat_bytes(_mesa)
	_sat_ledge = _sat_bytes(_ledge)
	var hland := PackedInt32Array()
	hland.resize(total)
	for i in total:
		hland[i] = _h[i] if _land[i] == 1 else 0
	_sat_hsum = _sat_ints(hland)
	_sat_kind.clear()
	for k in KINDS:
		var m := PackedByteArray()
		m.resize(total)
		for i in total:
			m[i] = 1 if _kind[i] == k else 0
		_sat_kind.append(_sat_bytes(m))
	_d_water = _bfs(_water)
	_d_river = _bfs(_river)
	_d_mesa = _bfs(_mesa)
	for key in Cfg.TYPE_ORDER:
		footprints[key] = _footprint(key)
func _footprint(key: String) -> Vector2i:
	var sz: Vector2i = Cfg.SITE_SIZE[key]
	var f := Vector2i(ceili(float(sz.x) / cell_vox), ceili(float(sz.y) / cell_vox))
	var m: Vector2i = RunTuning.START_SIZE if key == Cfg.TYPE_START else RunTuning.ROOM_SIZES[Cfg.TYPE_KEYS.find(key)]
	return Vector2i(maxi(f.x, m.x), maxi(f.y, m.y))
func _sat_bytes(a: PackedByteArray) -> PackedInt32Array:
	var v := PackedInt32Array()
	v.resize(a.size())
	for i in a.size():
		v[i] = a[i]
	return _sat_ints(v)
## Summed-area table, (nx + 1) x (nz + 1): s[(z) * (nx + 1) + x] = sum over cells with ix < x and iz < z.
func _sat_ints(a: PackedInt32Array) -> PackedInt32Array:
	var w := nx + 1
	var s := PackedInt32Array()
	s.resize(w * (nz + 1))
	for iz in nz:
		var row := 0
		for ix in nx:
			row += a[iz * nx + ix]
			s[(iz + 1) * w + ix + 1] = s[iz * w + ix + 1] + row
	return s
## Sum over the rect (x, z, w, h), clamped to the grid.
func _rect(s: PackedInt32Array, x: int, z: int, w: int, h: int) -> int:
	var xa := clampi(x, 0, nx)
	var za := clampi(z, 0, nz)
	var xb := clampi(x + w, 0, nx)
	var zb := clampi(z + h, 0, nz)
	var ww := nx + 1
	return s[zb * ww + xb] - s[za * ww + xb] - s[zb * ww + xa] + s[za * ww + xa]
@warning_ignore("integer_division")
func _bfs(src: PackedByteArray) -> PackedByteArray:
	var total := nx * nz
	var d := PackedByteArray()
	d.resize(total)
	d.fill(255)
	var q := PackedInt32Array()
	for i in total:
		if src[i] == 1:
			d[i] = 0
			q.append(i)
	var head := 0
	while head < q.size():
		var i := q[head]
		head += 1
		var nd := int(d[i]) + 1
		if nd >= 255:
			continue
		var ix := i % nx
		var iz := i / nx
		if ix > 0 and d[i - 1] > nd:
			d[i - 1] = nd
			q.append(i - 1)
		if ix < nx - 1 and d[i + 1] > nd:
			d[i + 1] = nd
			q.append(i + 1)
		if iz > 0 and d[i - nx] > nd:
			d[i - nx] = nd
			q.append(i - nx)
		if iz < nz - 1 and d[i + nx] > nd:
			d[i + nx] = nd
			q.append(i + nx)
	return d
## Min / max of the height over every w x h window, indexed by the window's top-left cell. Off-land cells read -1.
func _window(w: int, h: int) -> Dictionary:
	var key := Vector2i(w, h)
	if _win.has(key):
		return _win[key]
	var total := nx * nz
	var rmn := PackedInt32Array()
	var rmx := PackedInt32Array()
	rmn.resize(total)
	rmx.resize(total)
	for iz in nz:
		for ix in nx:
			var lo := 1 << 20
			var hi := -2
			for k in range(ix, mini(ix + w, nx)):
				var v := _h[iz * nx + k]
				lo = mini(lo, v)
				hi = maxi(hi, v)
			rmn[iz * nx + ix] = lo
			rmx[iz * nx + ix] = hi
	var mn := PackedInt32Array()
	var mx := PackedInt32Array()
	mn.resize(total)
	mx.resize(total)
	for iz in nz:
		for ix in nx:
			var lo := 1 << 20
			var hi := -2
			for k in range(iz, mini(iz + h, nz)):
				lo = mini(lo, rmn[k * nx + ix])
				hi = maxi(hi, rmx[k * nx + ix])
			mn[iz * nx + ix] = lo
			mx[iz * nx + ix] = hi
	var out := {"min": mn, "max": mx}
	_win[key] = out
	return out
# --- per-type score maps --------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _build_type_map(key: String) -> void:
	var total := nx * nz
	var fp: Vector2i = footprints[key]
	var fw := fp.x
	var fh := fp.y
	var ring: int = Cfg.RING_CLEAR
	var ew := fw + 2 * ring
	var eh := fh + 2 * ring
	var win_r := _window(fw, fh)
	var win_e := _window(ew, eh)
	var wts: Dictionary = Cfg.WEIGHTS[key]
	var pref: Dictionary = Cfg.REGION_PREF.get(key, {})
	var hard := PackedByteArray()
	var relief := PackedByteArray()
	var sides := PackedByteArray()
	var score := PackedFloat32Array()
	hard.resize(total)
	relief.resize(total)
	relief.fill(255)
	sides.resize(total)
	score.resize(total)
	score.fill(NEG)
	var tn: Array[String] = []
	for n in TERM_NAMES:
		if n != "near" and wts.has(n):
			tn.append(n)
	var nt := tn.size()
	var tdata := PackedFloat32Array()   # [i * nt + k] = value of term tn[k] for the footprint at top-left cell i
	tdata.resize(total * nt)
	var max_relief := int(Cfg.RELIEF_MAX[key]) + int(Cfg.RELIEF_SLACK_MAX)
	var area := fw * fh
	var earea := ew * eh
	var w_x := float(maxi(land_x1 - land_x0, 1))
	for iz in range(ring, nz - fh - ring + 1):
		for ix in range(ring, nx - fw - ring + 1):
			var i := iz * nx + ix
			var ex := ix - ring
			var ez := iz - ring
			if _rect(_sat_land, ex, ez, ew, eh) != earea:
				continue
			if _rect(_sat_water, ex, ez, ew, eh) != 0:
				continue
			var hmax_r: int = win_r["max"][i]
			var rel: int = hmax_r - int(win_r["min"][i])
			if rel > max_relief:
				continue
			hard[i] = 1
			relief[i] = rel
			var cx := ix + (fw >> 1)
			var cz := iz + (fh >> 1)
			var ci := cz * nx + cx
			var total_score := 0.0
			for k in nt:
				var n := tn[k]
				var v := 0.0
				match n:
					"flat":
						var rel_e: int = int(win_e["max"][ez * nx + ex]) - int(win_e["min"][ez * nx + ex])
						v = 1.0 - clampf(float(rel_e) / Cfg.FLAT_REF, 0.0, 1.0)
					"region":
						for kk in pref.keys():
							v += float(pref[kk]) * float(_rect(_sat_kind[int(kk)], ex, ez, ew, eh)) / float(earea)
					"mesa":
						v = float(_rect(_sat_mesa, ix, iz, fw, fh)) / float(area)
					"low":
						v = 1.0 - clampf(float(hmax_r - lowland) / Cfg.LOW_RANGE, 0.0, 1.0)
					"high":
						var r: int = Cfg.HIGH_RADIUS
						var lc := _rect(_sat_land, cx - r, cz - r, 2 * r + 1, 2 * r + 1)
						if lc > 0:
							var mean := float(_rect(_sat_hsum, cx - r, cz - r, 2 * r + 1, 2 * r + 1)) / float(lc)
							v = clampf((float(hmax_r) - mean) / Cfg.HIGH_REF, 0.0, 1.0)
					"water":
						var d := _edge_dist(_d_water[ci], fw, fh)
						if d >= 0:
							v = 1.0 - clampf(float(d - int(Cfg.WATER_NEAR_MIN)) / float(Cfg.WATER_NEAR_MAX - Cfg.WATER_NEAR_MIN), 0.0, 1.0)
					"crossing":
						var d := _edge_dist(_d_river[ci], fw, fh)
						if d >= 0 and d <= Cfg.CROSS_MAX:
							v = 1.0 - clampf(float(d - 1) / float(Cfg.CROSS_MAX - 1), 0.0, 1.0)
					"saddle":
						v = _saddle(cx, cz, hmax_r)
					"foot":
						if _rect(_sat_mesa, ix, iz, fw, fh) == 0:
							var d := _edge_dist(_d_mesa[ci], fw, fh)
							if d >= 0 and d <= Cfg.FOOT_MAX:
								v = 1.0 - clampf(float(d - 1) / float(Cfg.FOOT_MAX - 1), 0.0, 1.0)
					"cliff_sides":
						v = float(sides[i]) * 0.25
					"mesa_size":
						var m := _mesa_id[ci]
						if m > 0:
							v = float(int(_mesa_top_area.get(m, 0))) / float(_mesa_top_max)
					"west":
						v = 1.0 - clampf(float(cx - land_x0) / (Cfg.WEST_REACH * w_x), 0.0, 1.0)
					"ledge":
						v = float(_rect(_sat_ledge, ix, iz, fw, fh)) / float(area)
				tdata[i * nt + k] = v
				total_score += float(wts[n]) * v
			score[i] = total_score
	_maps[key] = {"hard": hard, "relief": relief, "score": score, "tdata": tdata, "tn": tn, "nt": nt, "sides": sides}
	if tn.has("cliff_sides") or key == "BOSS":
		_fill_sides(key)
## Cliff sides need the footprint's own height, so they are a second pass over the valid cells; the "cliff_sides" term and the
## score are updated in place (the first pass left the term at 0).
func _fill_sides(key: String) -> void:
	var m: Dictionary = _maps[key]
	var hard: PackedByteArray = m["hard"]
	var sides: PackedByteArray = m["sides"]
	var score: PackedFloat32Array = m["score"]
	var tdata: PackedFloat32Array = m["tdata"]
	var tn: Array = m["tn"]
	var nt: int = m["nt"]
	var k := tn.find("cliff_sides")
	var fp: Vector2i = footprints[key]
	var win_r := _window(fp.x, fp.y)
	var w := float(Cfg.WEIGHTS[key].get("cliff_sides", 0.0))
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if hard[i] == 0:
				continue
			var hr: int = win_r["max"][i]
			var n := 0
			n += 1 if _side_cliff(ix - 1, iz, 0, 1, fp.y, hr) else 0
			n += 1 if _side_cliff(ix + fp.x, iz, 0, 1, fp.y, hr) else 0
			n += 1 if _side_cliff(ix, iz - 1, 1, 0, fp.x, hr) else 0
			n += 1 if _side_cliff(ix, iz + fp.y, 1, 0, fp.x, hr) else 0
			sides[i] = n
			if k >= 0:
				var v := float(n) * 0.25
				tdata[i * nt + k] = v
				score[i] = score[i] + w * v
	m["sides"] = sides
	m["score"] = score
	m["tdata"] = tdata
## `len` cells starting at (sx, sz) stepping (dx, dz): true when enough of them are sea or at least CLIFF_DROP below `hr`.
func _side_cliff(sx: int, sz: int, dx: int, dz: int, len: int, hr: int) -> bool:
	var drops := 0
	for k in len:
		var x := sx + dx * k
		var z := sz + dz * k
		if x < 0 or z < 0 or x >= nx or z >= nz or _land[z * nx + x] == 0 or _h[z * nx + x] <= hr - int(Cfg.CLIFF_DROP):
			drops += 1
	return float(drops) / float(len) >= Cfg.SIDE_FRAC
## Distance from the footprint's edge to the nearest source cell (BFS distance at the centre minus the half footprint), -1 = none.
func _edge_dist(d_centre: int, fw: int, fh: int) -> int:
	if d_centre >= 255:
		return -1
	return maxi(d_centre - (maxi(fw, fh) >> 1), 0)
## 1 when the centre sits between higher ground on both sides of one axis and open (not higher) on the other axis.
func _saddle(cx: int, cz: int, hc: int) -> float:
	var s: int = Cfg.SADDLE_REACH
	var rise: int = Cfg.SADDLE_RISE
	var xl := _h_at(cx - s, cz)
	var xr := _h_at(cx + s, cz)
	var zl := _h_at(cx, cz - s)
	var zr := _h_at(cx, cz + s)
	if xl < 0 or xr < 0 or zl < 0 or zr < 0:
		return 0.0
	var x_high := xl >= hc + rise and xr >= hc + rise
	var z_high := zl >= hc + rise and zr >= hc + rise
	var x_open := xl <= hc + 1 and xr <= hc + 1
	var z_open := zl <= hc + 1 and zr <= hc + 1
	return 1.0 if (x_high and z_open) or (z_high and x_open) else 0.0
func _h_at(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= nx or z >= nz:
		return -1
	return _h[z * nx + x]
# --- anchors, bands, picking ----------------------------------------------------------------------------------------------
func _layer_of(map: RefCounted, id: int) -> int:
	return -1 if id == START_ID else map.nodes[id].layer
func _fail_why(id: int) -> String:
	for f in failed:
		if int(f["id"]) == id:
			return str(f["why"])
	return "not placed"
@warning_ignore("integer_division")
func _pick_all(map: RefCounted) -> void:
	var layers_n: int = RunTuning.LAYERS
	var width := float(land_x1 - land_x0 + 1)
	# Boss mesa: the largest flat top among the mesas in the east part. The regular layers are compressed to end west of it
	# (nodes are discovered on the terrain; the boss still lies east of every layer).
	boss_mesa = 0
	var best_top := -1
	var mids: Array = _mesa_info.keys()
	mids.sort()
	for m in mids:
		var e: Dictionary = _mesa_info[m]
		if (float(e["cx"]) - float(land_x0)) / width >= Cfg.BOSS_MESA_MIN_U and int(e["top"]) > best_top:
			best_top = int(e["top"])
			boss_mesa = int(m)
	_u_last = Cfg.ANCHOR_U_LAST
	var sp_x := (_u_last - Cfg.ANCHOR_U_FIRST) * width / float(maxi(layers_n - 1, 1))
	var rx := clampi(floori(sp_x * Cfg.ORDER_FRAC_X), Cfg.RADIUS_MIN, Cfg.RADIUS_X_MAX)
	if boss_mesa > 0:
		var me: Dictionary = _mesa_info[boss_mesa]
		var u_cap := (float(me["x0"]) - float(rx) - float(Cfg.BOSS_LAYER_GAP) - float(land_x0)) / width
		_u_last = clampf(minf(_u_last, u_cap), Cfg.ANCHOR_U_FIRST + Cfg.LAYER_SPAN_MIN, Cfg.ANCHOR_U_LAST)
		sp_x = (_u_last - Cfg.ANCHOR_U_FIRST) * width / float(maxi(layers_n - 1, 1))
		rx = clampi(floori(sp_x * Cfg.ORDER_FRAC_X), Cfg.RADIUS_MIN, Cfg.RADIUS_X_MAX)
	# Specs for every node, then bands.
	var specs: Array[Dictionary] = []
	specs.append({"id": START_ID, "key": Cfg.TYPE_START, "layer": -1, "col": 0, "jit": Vector2.ZERO})
	for n in map.nodes:
		specs.append({"id": n.id, "key": Cfg.TYPE_KEYS[n.type], "layer": n.layer, "col": n.col, "jit": n.pos_jitter})
	for sp in specs:
		_plan_band(sp, layers_n, width, sp_x, rx)
	_fix_layer_order(specs, layers_n)
	# Pick order: type priority, then node id.
	var by_key := {}
	for sp in specs:
		if not by_key.has(sp["key"]):
			by_key[sp["key"]] = []
		by_key[sp["key"]].append(sp)
	var placed: Array[Dictionary] = []   # {id, rect}
	order.clear()
	for key in Cfg.TYPE_ORDER:
		var list: Array = by_key.get(key, [])
		list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["id"]) < int(b["id"]))
		for sp in list:
			order.append(int(sp["id"]))
			_pick_one(sp, placed)
@warning_ignore("integer_division")
func _plan_band(sp: Dictionary, layers_n: int, width: float, sp_x: float, rx: int) -> void:
	var key: String = sp["key"]
	var layer: int = sp["layer"]
	var jit: Vector2 = sp["jit"]
	var u := 0.0
	if key == Cfg.TYPE_START:
		u = Cfg.ANCHOR_U_START
	elif key == "BOSS":
		u = Cfg.ANCHOR_U_BOSS
	else:
		u = lerpf(Cfg.ANCHOR_U_FIRST, _u_last, float(layer) / float(maxi(layers_n - 1, 1)))
	var jx := 0.0 if key == Cfg.TYPE_START or key == "BOSS" else jit.x * Cfg.ANCHOR_JITTER_X * sp_x
	var ax := float(land_x0) + u * width + jx
	var axi := clampi(roundi(ax), land_x0, land_x1)
	var zs := _zmin[axi]
	var ze := _zmax[axi]
	var depth := float(maxi(ze - zs, 1))
	var v := Cfg.ANCHOR_V_CENTRE
	if key != Cfg.TYPE_START and key != "BOSS":
		v = lerpf(Cfg.ANCHOR_V_MIN, Cfg.ANCHOR_V_MAX, float(sp["col"]) / float(maxi(RunTuning.COLUMNS - 1, 1)))
	var sp_z := (Cfg.ANCHOR_V_MAX - Cfg.ANCHOR_V_MIN) * depth / float(maxi(RunTuning.COLUMNS - 1, 1))
	var jz := 0.0 if key == Cfg.TYPE_START or key == "BOSS" else jit.y * Cfg.ANCHOR_JITTER_Z * sp_z
	var az := float(zs) + v * depth + jz
	var rz := clampi(floori(sp_z * Cfg.ORDER_FRAC_Z), Cfg.RADIUS_MIN, Cfg.RADIUS_Z_MAX)
	sp["ax"] = ax
	sp["az"] = az
	if key == Cfg.TYPE_START:
		var hi := mini(floori(float(land_x0) + Cfg.START_BAND_FRAC * width), land_x1)
		sp["bx0"] = land_x0
		sp["bx1"] = hi
		sp["bz0"] = maxi(roundi(az) - int(Cfg.START_RADIUS_Z), 0)
		sp["bz1"] = mini(roundi(az) + int(Cfg.START_RADIUS_Z), nz - 1)
		sp["nrx"] = float(maxi(hi - land_x0 + 1, 1))
		sp["nrz"] = float(Cfg.START_RADIUS_Z)
	elif key == "BOSS":
		if boss_mesa > 0:
			# On the boss mesa: east half of it is the anchor, the whole mesa box is the band (x raised past the last layer in _fix_layer_order).
			var me: Dictionary = _mesa_info[boss_mesa]
			var half_w := maxf(float(int(me["x1"]) - int(me["x0"])) * 0.5, 1.0)
			sp["ax"] = float(me["cx"]) + Cfg.BOSS_EAST_BIAS * half_w
			sp["az"] = float(me["cz"])
			sp["bx0"] = int(me["x0"])
			sp["bx1"] = int(me["x1"])
			sp["bz0"] = int(me["z0"])
			sp["bz1"] = int(me["z1"])
			sp["nrx"] = half_w
			sp["nrz"] = maxf(float(int(me["z1"]) - int(me["z0"])) * 0.5, 1.0)
		else:
			sp["bx0"] = land_x0
			sp["bx1"] = land_x1
			sp["bz0"] = 0
			sp["bz1"] = nz - 1
			sp["nrx"] = float(Cfg.BOSS_NEAR_RX)
			sp["nrz"] = maxf(depth * 0.5, 1.0)
	else:
		sp["bx0"] = roundi(ax) - rx
		sp["bx1"] = roundi(ax) + rx
		sp["bz0"] = maxi(roundi(az) - rz, 0)
		sp["bz1"] = mini(roundi(az) + rz, nz - 1)
		sp["nrx"] = float(rx + 1)
		sp["nrz"] = float(rz + 1)
## Consecutive layers never share a centre column: overlapping bands are cut at the midpoint. START stays west of layer 0, BOSS east
## of the last regular layer.
func _fix_layer_order(specs: Array[Dictionary], layers_n: int) -> void:
	for l in layers_n - 1:
		var hi := -(1 << 20)
		var lo := 1 << 20
		for sp in specs:
			if sp["layer"] == l:
				hi = maxi(hi, int(sp["bx1"]))
			elif sp["layer"] == l + 1:
				lo = mini(lo, int(sp["bx0"]))
		if hi >= lo and hi > -(1 << 20) and lo < (1 << 20):
			var cut := (hi + lo) >> 1
			for sp in specs:
				if sp["layer"] == l:
					sp["bx1"] = mini(int(sp["bx1"]), cut)
				elif sp["layer"] == l + 1:
					sp["bx0"] = maxi(int(sp["bx0"]), cut + 1)
	var last_hi := -(1 << 20)
	var first_lo := 1 << 20
	for sp in specs:
		if sp["layer"] == layers_n - 1:
			last_hi = maxi(last_hi, int(sp["bx1"]))
		if sp["layer"] == 0:
			first_lo = mini(first_lo, int(sp["bx0"]))
	for sp in specs:
		if sp["key"] == "BOSS":
			sp["bx0"] = maxi(int(sp["bx0"]), last_hi + 1)
		elif sp["key"] == Cfg.TYPE_START:
			sp["bx1"] = mini(int(sp["bx1"]), first_lo - 1)
func _ladder(key: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if key == "BOSS":
		for s in Cfg.BOSS_MIN_SIDES:
			out.append({"sides": s, "slack": 0, "mesa": true, "name": "sides>=%d" % s})
		out.append({"sides": 0, "slack": int(Cfg.RELIEF_SLACK_MAX), "mesa": true, "name": "relief slack"})
		out.append({"sides": 0, "slack": int(Cfg.RELIEF_SLACK_MAX), "mesa": false, "name": "relief slack, off mesa"})
	else:
		out.append({"sides": 0, "slack": 0, "mesa": false, "name": ""})
		out.append({"sides": 0, "slack": int(Cfg.RELIEF_SLACK_MAX), "mesa": false, "name": "relief slack"})
	return out
@warning_ignore("integer_division")
func _pick_one(sp: Dictionary, placed: Array[Dictionary]) -> void:
	var key: String = sp["key"]
	var id: int = sp["id"]
	var fp: Vector2i = footprints[key]
	var m: Dictionary = _maps[key]
	var hard: PackedByteArray = m["hard"]
	var relief: PackedByteArray = m["relief"]
	var sides: PackedByteArray = m["sides"]
	var base: PackedFloat32Array = m["score"]
	var wts: Dictionary = Cfg.WEIGHTS[key]
	var w_near := float(wts.get("near", 0.0))
	var ax: float = sp["ax"]
	var az: float = sp["az"]
	var nrx: float = sp["nrx"]
	var nrz: float = sp["nrz"]
	var band := Rect2i(Vector2i(sp["bx0"], sp["bz0"]), Vector2i(maxi(int(sp["bx1"]) - int(sp["bx0"]) + 1, 0), maxi(int(sp["bz1"]) - int(sp["bz0"]) + 1, 0)))
	var rungs := _ladder(key)
	for ri in rungs.size():
		var rung: Dictionary = rungs[ri]
		var cands: Array = []   # [q, dq, iz, ix, score]
		for cz in range(int(sp["bz0"]), int(sp["bz1"]) + 1):
			for cx in range(int(sp["bx0"]), int(sp["bx1"]) + 1):
				var ix := cx - (fp.x >> 1)
				var iz := cz - (fp.y >> 1)
				if ix < 0 or iz < 0 or ix + fp.x > nx or iz + fp.y > nz:
					continue
				var i := iz * nx + ix
				if hard[i] == 0 or int(relief[i]) > int(Cfg.RELIEF_MAX[key]) + int(rung["slack"]):
					continue
				if rung["mesa"] and _rect(_sat_mesa, ix, iz, fp.x, fp.y) != fp.x * fp.y:
					continue
				if int(sides[i]) < int(rung["sides"]):
					continue
				var dx := (float(cx) - ax) / nrx
				var dz := (float(cz) - az) / nrz
				var dist := sqrt(dx * dx + dz * dz)
				var near := 1.0 - clampf(dist, 0.0, 1.0)
				var sc := float(base[i]) + w_near * near
				cands.append([roundi(sc * Q), roundi(dist * Q), iz, ix, sc])
		if cands.is_empty():
			continue
		cands.sort_custom(func(a: Array, b: Array) -> bool:
			if a[0] != b[0]:
				return a[0] > b[0]
			if a[1] != b[1]:
				return a[1] < b[1]
			if a[2] != b[2]:
				return a[2] < b[2]
			return a[3] < b[3])
		var skipped: Array[Dictionary] = []
		var chosen := -1
		for k in cands.size():
			var c: Array = cands[k]
			var rect := Rect2i(Vector2i(c[3], c[2]), fp)
			var blocker := -999
			for p in placed:
				if (p["rect"] as Rect2i).grow(Cfg.MIN_GAP).intersects(rect):
					blocker = int(p["id"])
					break
			if blocker == -999:
				chosen = k
				break
			if skipped.size() < Cfg.SKIPPED_KEPT:
				skipped.append({"x": c[3] + x0, "z": c[2] + z0, "score": c[4], "why": "within MIN_GAP of site %d" % blocker})
		if chosen < 0:
			continue
		var c: Array = cands[chosen]
		_commit(sp, rung, ri, cands, chosen, skipped, band)
		placed.append({"id": id, "rect": Rect2i(Vector2i(int(c[3]), int(c[2])), fp)})
		var kept: Array = []
		for k in mini(cands.size(), Cfg.CANDIDATES_KEPT):
			var ck: Array = cands[k]
			kept.append({"x": int(ck[3]) + x0, "z": int(ck[2]) + z0, "score": float(ck[4])})
		candidates[id] = kept
		_pool[id] = {"sp": sp, "rung": rung, "ri": ri, "band": band, "cands": cands.slice(0, Cfg.REPICK_POOL)}
		return
	failed.append({"id": id, "type": key, "why": "no candidate in band x[%d..%d] z[%d..%d] under any rung" % [sp["bx0"], sp["bx1"], sp["bz0"], sp["bz1"]]})
## Builds the Site for candidate `chosen` of `cands` (rows [q, dq, iz, ix, score], local cells) and stores it in `sites`.
func _commit(sp: Dictionary, rung: Dictionary, ri: int, cands: Array, chosen: int, skipped: Array[Dictionary], band: Rect2i) -> void:
	var key: String = sp["key"]
	var id: int = sp["id"]
	var fp: Vector2i = footprints[key]
	var m: Dictionary = _maps[key]
	var tdata: PackedFloat32Array = m["tdata"]
	var tn: Array = m["tn"]
	var nt: int = m["nt"]
	var wts: Dictionary = Cfg.WEIGHTS[key]
	var ax: float = sp["ax"]
	var az: float = sp["az"]
	var nrx: float = sp["nrx"]
	var nrz: float = sp["nrz"]
	var c: Array = cands[chosen]
	var s := Site.new()
	s.id = id
	s.type_key = key
	s.layer = sp["layer"]
	s.col = sp["col"]
	s.anchor = Vector2(ax + x0, az + z0)
	s.band = Rect2i(band.position + Vector2i(x0, z0), band.size)
	s.rect = Rect2i(Vector2i(int(c[3]) + x0, int(c[2]) + z0), fp)
	s.centre = Vector2(s.rect.position) + Vector2(fp - Vector2i.ONE) * 0.5
	s.rank = chosen + 1
	s.in_band = cands.size()
	s.relax = "" if ri == 0 else String(rung["name"])
	s.skipped = skipped
	var i_c := int(c[2]) * nx + int(c[3])
	var cxx := int(c[3]) + (fp.x >> 1)
	var czz := int(c[2]) + (fp.y >> 1)
	var dxx := (float(cxx) - ax) / nrx
	var dzz := (float(czz) - az) / nrz
	var near_v := 1.0 - clampf(sqrt(dxx * dxx + dzz * dzz), 0.0, 1.0)
	var total := 0.0
	for n in TERM_NAMES:
		var wt := float(wts.get(n, 0.0))
		if wt == 0.0:
			continue
		var val := near_v if n == "near" else float(tdata[i_c * nt + tn.find(n)])
		s.terms[n] = {"value": val, "weight": wt, "contrib": wt * val}
		total += wt * val
	s.score = total
	sites[id] = s
	_pos2[id] = _centre2(s.rect.position, fp)
# --- step 4b: edge crossings ----------------------------------------------------------------------------------------------
## Footprint centre * 2 (integer), from the footprint's top-left cell (world cells) and size.
static func _centre2(top_left: Vector2i, fp: Vector2i) -> Vector2i:
	return top_left * 2 + fp - Vector2i.ONE
func _edge_list(map: RefCounted) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for n in map.nodes:
		var nxt: Array = n.next_ids.duplicate()
		nxt.sort()
		for t in nxt:
			out.append(Vector2i(n.id, int(t)))
	var l0: Array = map.layers[0].duplicate()
	l0.sort()
	for t in l0:
		out.append(Vector2i(START_ID, int(t)))
	return out
func _resolve_crossings(map: RefCounted) -> void:
	edges = _edge_list(map)
	repicks.clear()
	var guard: int = Cfg.REPICK_MAX_STEPS
	while guard > 0:
		guard -= 1
		var pairs := _find_crossings()
		if pairs.is_empty():
			break
		var count := {}
		for p in pairs:
			var seen := {}
			for e: Vector2i in p:
				seen[e.x] = true
				seen[e.y] = true
			for k in seen.keys():
				count[k] = int(count.get(k, 0)) + 1
		var ids: Array = count.keys()
		ids.sort_custom(func(a: int, b: int) -> bool:
			if count[a] != count[b]:
				return count[a] > count[b]
			var pa := _priority(a)
			var pb := _priority(b)
			if pa != pb:
				return pa > pb
			return a < b)
		var moved := false
		for id in ids:
			if _try_repick(int(id)):
				moved = true
				break
		if not moved:
			break
	crossings = _find_crossings()
## Index in the pick order: higher = less important = moved first.
func _priority(id: int) -> int:
	return Cfg.TYPE_ORDER.find((sites[id] as Site).type_key) if sites.has(id) else 0
func _find_crossings() -> Array:
	var out: Array = []
	for i in edges.size():
		for j in range(i + 1, edges.size()):
			if _edges_cross(edges[i], edges[j]):
				out.append([edges[i], edges[j]])
	return out
## Crossing pairs that involve an edge of node `id` when its centre is `c2` (centre * 2). Restores the real position.
func _crossings_of(id: int, c2: Vector2i) -> int:
	var old: Vector2i = _pos2[id]
	_pos2[id] = c2
	var n := 0
	for i in edges.size():
		var e := edges[i]
		if e.x != id and e.y != id:
			continue
		for j in edges.size():
			if j == i:
				continue
			var f := edges[j]
			if (f.x == id or f.y == id) and j < i:
				continue
			if _edges_cross(e, f):
				n += 1
	_pos2[id] = old
	return n
## Id of the first other site whose footprint is within MIN_GAP of `rect` (world cells), -999 = none.
func _gap_blocker(id: int, rect: Rect2i) -> int:
	for other in order:
		if other != id and sites.has(other) and (sites[other] as Site).rect.grow(Cfg.MIN_GAP).intersects(rect):
			return other
	return -999
## Moves node `id` to the best-ranked candidate that keeps MIN_GAP and has no crossing at this node; none -> the first one with the fewest
## (only when fewer than now). Returns true when it moved.
func _try_repick(id: int) -> bool:
	if not _pool.has(id) or not sites.has(id):
		return false
	var pool: Dictionary = _pool[id]
	var cur: Site = sites[id]
	var fp: Vector2i = footprints[cur.type_key]
	var cur_n := _crossings_of(id, _pos2[id])
	var cands: Array = pool["cands"]
	var best := -1
	var best_n := cur_n
	var why: Array[String] = []
	why.resize(cands.size())
	for k in cands.size():
		var c: Array = cands[k]
		var rect := Rect2i(Vector2i(int(c[3]) + x0, int(c[2]) + z0), fp)
		if rect == cur.rect:
			why[k] = "crosses %d edge(s) of node %d" % [cur_n, id]
			continue
		var blocker := _gap_blocker(id, rect)
		if blocker != -999:
			why[k] = "within MIN_GAP of site %d" % blocker
			continue
		var n := _crossings_of(id, _centre2(rect.position, fp))
		why[k] = "crosses %d edge(s) of node %d" % [n, id]
		if n < best_n:
			best = k
			best_n = n
			if n == 0:
				break
	if best < 0:
		return false
	var skipped: Array[Dictionary] = []
	for k in best:
		if skipped.size() >= Cfg.SKIPPED_KEPT:
			break
		var ck: Array = cands[k]
		skipped.append({"x": int(ck[3]) + x0, "z": int(ck[2]) + z0, "score": float(ck[4]), "why": why[k]})
	var old_pos := cur.rect.position
	_commit(pool["sp"], pool["rung"], pool["ri"], cands, best, skipped, pool["band"])
	repicks.append({"id": id, "type": cur.type_key, "from": old_pos, "to": (sites[id] as Site).rect.position, "rank": best + 1, "before": cur_n, "after": best_n})
	return true
## Do segments e and f (node id pairs) cross? Touching at a shared node does not count; a collinear overlap from a shared node does; any
## other touch or crossing does. Exact integer geometry on centre * 2.
func _edges_cross(e: Vector2i, f: Vector2i) -> bool:
	if not (_pos2.has(e.x) and _pos2.has(e.y) and _pos2.has(f.x) and _pos2.has(f.y)):
		return false
	var a: Vector2i = _pos2[e.x]
	var b: Vector2i = _pos2[e.y]
	var c: Vector2i = _pos2[f.x]
	var d: Vector2i = _pos2[f.y]
	var shared := -999
	if e.x == f.x or e.x == f.y:
		shared = e.x
	elif e.y == f.x or e.y == f.y:
		shared = e.y
	if shared != -999:
		var p: Vector2i = _pos2[shared]
		var u: Vector2i = (b if e.x == shared else a) - p
		var v: Vector2i = (d if f.x == shared else c) - p
		return u.x * v.y - u.y * v.x == 0 and u.x * v.x + u.y * v.y > 0
	var o1 := _orient(a, b, c)
	var o2 := _orient(a, b, d)
	var o3 := _orient(c, d, a)
	var o4 := _orient(c, d, b)
	if o1 != o2 and o3 != o4:
		return true
	return (o1 == 0 and _on_seg(a, b, c)) or (o2 == 0 and _on_seg(a, b, d)) or (o3 == 0 and _on_seg(c, d, a)) or (o4 == 0 and _on_seg(c, d, b))
static func _orient(a: Vector2i, b: Vector2i, c: Vector2i) -> int:
	return signi((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x))
## c is on the line through a, b: inside the segment?
static func _on_seg(a: Vector2i, b: Vector2i, c: Vector2i) -> bool:
	return c.x >= mini(a.x, b.x) and c.x <= maxi(a.x, b.x) and c.y >= mini(a.y, b.y) and c.y <= maxi(a.y, b.y)
```

=== scripts/run/overworld_stamp.gd ===
```gdscript
extends RefCounted
## Step 6c2: prefabs stamped on the placed sites. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## Input: the flattened island terrain (heights_vox, land, water), the sites (OverworldSites result: footprint rect + type per node, START = -1
## included), the routed paths (doors, road classes) and the voxel path plan (columns the roads already hold). Prefabs: data/run/prefabs via
## OverworldPrefab.load_dir(), names by kind in data/run/overworld_prefab.gd KINDS; type -> kind in data/run/overworld_stamp.gd KIND_OF_TYPE.
## Per node (kind picked by site type):
##   variant  the kind's prefab names are dealt out to the nodes of that kind in node id order, starting at a seeded offset, so same-kind nodes differ
##            (villages) while there are fewer nodes than names. The mirror flag is a seeded hash of the node id.
##   rotation the door of the node (paths.doors; story roads first, then the door whose entrance lines up best) decides the side: the prefab is turned
##            until its entrance faces that side. A prefab that does not fit the footprint at that turn tries the next door; none fits = `failed`.
##   place    centred in the footprint, floor on the platform height (every footprint cell has the same height after OverworldFlatten). Prefab layers
##            below 0 replace ground voxels, layers from 0 up sit on the platform.
##   skirt    footprint edge columns whose outside neighbour is lower by SKIRT_MIN_DROP or more get STONE over the exposed face (a filled side).
##   paint    a ROAD / TRAIL band from the prefab door out of the footprint and along its outside edge to the door cell of the path; every other door
##            gets a short stub. Paint replaces the top voxel only, on dry columns as high as the platform that nothing else holds.
## Plan format: vox = PackedInt32Array, STRIDE ints per voxel, sorted by column key then y: vx, vz, y (voxels above the sea plane, lower face), material.
## A voxel replaces whatever the column holds at that y. paint = PAINT_STRIDE ints per column, sorted: vx, vz, material (the top voxel takes it).
## OverworldVoxelTerrain applies both after the paths and bridges (meta "stamp_plan") and colours the stamped voxels (StampCfg.TONES).
## Step 6c3: after the story prefabs, OverworldScatter (scripts/run/overworld_scatter.gd) picks 6-12 scenery ruins (KINDS["scenery"]) on mesa tops and
## RUINED_HILL ground, away from footprints, path columns and stamped columns. They are written into the same plan (`vox`), listed in `ruins`.
const Cfg = preload("res://data/run/overworld_stamp.gd")
const PrefabScript = preload("res://scripts/run/overworld_prefab.gd")
const PrefabCfg = preload("res://data/run/overworld_prefab.gd")
const PathsScript = preload("res://scripts/run/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
const ScatterScript = preload("res://scripts/run/overworld_scatter.gd")
const DebugScript = preload("res://scripts/run/overworld/overworld_debug.gd")
const PATH := "res://scripts/run/overworld_stamp.gd"
const STRIDE := 4
const PAINT_STRIDE := 3
const START_ID := -1
## OverworldPaths side (DIRS index: +x, -x, +z, -z) -> prefab side (N = 0, E = 1, S = 2, W = 3).
const PATH_TO_PREFAB: Array[int] = [1, 3, 2, 0]
## Prefabs and their variants never change: loaded and turned once per run of the program.
static var _prefab_cache: Dictionary = {}
static var _variant_cache: Dictionary = {}
class Entry extends RefCounted:
	var id := 0
	var type_key := ""
	var prefab := ""
	var variant := ""          # variant_tag of the placed prefab ("r90m", ...)
	var floor_y := 0           # platform height, voxels above the sea plane
	var rect_vox := Rect2i()   # footprint of the site, voxel columns
	var box := Rect2i()        # footprint of the prefab, voxel columns
	var entrance := -1         # prefab side the door faces (N, E, S, W) or -1
	var door := Vector2i(-1, -1)   # door voxel column (on the box edge)
	var door_side := -1        # OverworldPaths side of the door the prefab was turned to, -1 = none
	var stand_vox := Vector2i.ZERO # token stand column, outside the entrance
	var stand := Vector3.ZERO  # world position of the stand
	var top := 0               # voxels the tallest prefab voxel stands above the platform
	var voxels := 0            # prefab voxels written
	var clipped := 0           # prefab voxels outside the grid / on water (never expected)
	var skirt := 0             # stone skirt voxels
	var painted := 0           # connector columns painted
var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var cell_vox := 4
var seed_used := 0
var build_ms := 0.0
var entries := {}                       # node id -> Entry
var failed: Array[String] = []          # one line per node that got no prefab
var ruins: Array[Entry] = []            # step 6c3: scenery ruins (Entry: id = running number, type_key "RUIN", rect_vox = box)
var scatter_want := 0                   # step 6c3: seeded target count
var scatter_level := 0                  # step 6c3: relax rung the scatter ended on (0 = rules as written)
var scatter_cells := 0                  # step 6c3: cells that could start a ruin
var scatter_ms := 0.0
var vox := PackedInt32Array()
var paint := PackedInt32Array()
var _h := PackedInt32Array()
var _land := PackedByteArray()
var _water := PackedByteArray()
var _fp := PackedInt32Array()           # node id + 2 of the footprint the cell is in, 0 = none
var _path_cols := {}                    # column key (vx * size_z + vz) -> true: a road / trail column
var _door_class := {}                   # Vector3i(door cell x, z, side) -> best OverworldPaths class at that door
var _cols := {}                         # column key -> Dictionary(y -> material)
var _paint := {}                        # column key -> material
var _connectors: Array = []             # [Rect2i, material, floor_y, node id], painted once every prefab is in
## `t` = OverworldTerrain.Terrain after OverworldFlatten, `sites` = OverworldSites result, `paths` = OverworldPaths result, `path_plan` = OverworldPathVox
## (null = no path columns known). `prefabs` = name -> OverworldPrefab (empty = load the folder once).
static func build(t: Object, sites: RefCounted, paths: RefCounted, path_plan: RefCounted, p_seed: int, prefabs: Dictionary = {}) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load(PATH) as GDScript).new()
	r.seed_used = p_seed
	r._run(t, sites, paths, path_plan, prefabs if not prefabs.is_empty() else _load_prefabs())
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
static func _load_prefabs() -> Dictionary:
	if _prefab_cache.is_empty():
		_prefab_cache = PrefabScript.load_dir()
	return _prefab_cache
# --- public read API ------------------------------------------------------------------------------------------------------
func has_entry(id: int) -> bool:
	return entries.has(id)
func entry(id: int) -> Entry:
	return entries.get(id)
## World point the token stands on at node `id`: outside the prefab entrance, on the ground. Vector3.ZERO without an entry.
func stand_point(id: int) -> Vector3:
	return (entries[id] as Entry).stand if entries.has(id) else Vector3.ZERO
## World height of the tallest prefab voxel above the platform; 0 without an entry.
func height_world(id: int) -> float:
	return float((entries[id] as Entry).top) * OverworldVoxel.VOXEL_SIZE if entries.has(id) else 0.0
## World rect (x, z) of the prefab footprint; empty without an entry.
func pick_rect(id: int) -> Rect2:
	if not entries.has(id):
		return Rect2()
	var e: Entry = entries[id]
	var vs := OverworldVoxel.VOXEL_SIZE
	return Rect2(Vector2(float(x0) - 0.5 + float(e.box.position.x) * vs, float(z0) - 0.5 + float(e.box.position.y) * vs), Vector2(e.box.size) * vs)
func voxel_count() -> int:
	@warning_ignore("integer_division")
	return vox.size() / STRIDE
func paint_count() -> int:
	@warning_ignore("integer_division")
	return paint.size() / PAINT_STRIDE
func explain_text(id: int) -> String:
	if not entries.has(id):
		return "stamp %d: none" % id
	var e: Entry = entries[id]
	return "stamp %d %s %s %s floor %d box(%d,%d %dx%d) entrance %s door side %d, %d voxels, height %d, skirt %d, painted %d" % [
			id, e.type_key, e.prefab, e.variant, e.floor_y, e.box.position.x, e.box.position.y, e.box.size.x, e.box.size.y,
			PrefabScript.SIDE_NAMES[e.entrance] if e.entrance >= 0 else "none", e.door_side, e.voxels, e.top, e.skirt, e.painted]
func ruin_count() -> int:
	return ruins.size()
## Step 6c3: ruin `k` as one line.
func ruin_text(k: int) -> String:
	var e: Entry = ruins[k]
	return "ruin %d %s %s floor %d box(%d,%d %dx%d) %d voxels, height %d" % [
			k, e.prefab, e.variant, e.floor_y, e.box.position.x, e.box.position.y, e.box.size.x, e.box.size.y, e.voxels, e.top]
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array = entries.keys()
	ids.sort()
	for id in ids:
		out.append(explain_text(id))
	for f in failed:
		out.append("stamp failed: " + f)
	for k in ruins.size():
		out.append(ruin_text(k))
	out.append("stamp: %d prefabs, %d ruins (want %d, %d cells, relax %d, %.1f ms), %d voxels, %d painted columns" % [
			entries.size(), ruins.size(), scatter_want, scatter_cells, scatter_level, scatter_ms, voxel_count(), paint_count()])
	return out
func content_hash() -> String:
	var ids: Array = entries.keys()
	ids.sort()
	var flat: Array = []
	for id in ids:
		var e: Entry = entries[id]
		flat.append([id, e.type_key, e.prefab, e.variant, e.floor_y, e.rect_vox, e.box, e.entrance, e.door, e.door_side, e.stand_vox, e.top,
				e.voxels, e.clipped, e.skirt, e.painted])
	for e in ruins:
		flat.append([e.id, e.prefab, e.variant, e.floor_y, e.box, e.voxels, e.clipped, e.top])
	flat.append([vox, paint, failed])
	return DebugScript.hash_variant(flat)
## Rule violations re-checked from the plan and the terrain arrays. Empty = all rules hold.
@warning_ignore("integer_division")
func check(t: Object) -> Array[String]:
	var out: Array[String] = []
	var cv := cell_vox
	var sz := nz * cv
	var ids: Array = entries.keys()
	ids.sort()
	for id in ids:
		var e: Entry = entries[id]
		if not e.rect_vox.encloses(e.box):
			out.append("%d: prefab box %s outside the footprint %s" % [id, e.box, e.rect_vox])
		if e.entrance >= 0 and (not e.box.has_point(e.door)):
			out.append("%d: door voxel %s outside the prefab box" % [id, e.door])
		if e.clipped > 0:
			out.append("%d: %d prefab voxels clipped" % [id, e.clipped])
		for vz in range(e.rect_vox.position.y, e.rect_vox.end.y, cv):
			for vx in range(e.rect_vox.position.x, e.rect_vox.end.x, cv):
				var c := (vz / cv) * nx + (vx / cv)
				if _h[c] != e.floor_y:
					out.append("%d: footprint cell height %d, platform %d" % [id, _h[c], e.floor_y])
					break
	out.append_array(_check_ruins())
	for i in range(0, vox.size(), STRIDE):
		var vx := vox[i]
		var vz := vox[i + 1]
		if vx < 0 or vz < 0 or vx >= nx * cv or vz >= sz:
			out.append("voxel (%d, %d) outside the grid" % [vx, vz])
			continue
		var c := (vz / cv) * nx + (vx / cv)
		if _land[c] == 0 or _water[c] == 1:
			out.append("voxel (%d, %d, %d) on water or sea" % [vx, vox[i + 2], vz])
		if vox[i + 2] < 0 or vox[i + 2] >= OverworldVoxel.MAX_HEIGHT - 8:
			out.append("voxel (%d, %d, %d) outside the world height" % [vx, vox[i + 2], vz])
	for i in range(0, paint.size(), PAINT_STRIDE):
		var key := paint[i] * sz + paint[i + 1]
		if _path_cols.has(key):
			out.append("paint (%d, %d) on a path column" % [paint[i], paint[i + 1]])
		if _cols.has(key):
			out.append("paint (%d, %d) on a stamped column" % [paint[i], paint[i + 1]])
	return out
## Step 6c3 rules for the scenery ruins: box inside the grid, nothing clipped, flat ground the prefab floor sits on (every column reaches it), clear of
## every footprint and path column by SCATTER_CLEAR cells, spaced from the other ruins, no ruin column on a path column or in a footprint.
@warning_ignore("integer_division")
func _check_ruins() -> Array[String]:
	var out: Array[String] = []
	var cv := cell_vox
	var sz := nz * cv
	var gap: int = cv * Cfg.SCATTER_CLEAR
	for k in ruins.size():
		var e: Entry = ruins[k]
		var tag := "ruin %d (%s): " % [k, e.prefab]
		if e.box.position.x < 0 or e.box.position.y < 0 or e.box.end.x > nx * cv or e.box.end.y > sz:
			out.append(tag + "box %s outside the grid" % e.box)
			continue
		if e.clipped > 0:
			out.append(tag + "%d voxels clipped" % e.clipped)
		var bad := false
		for cz in range(e.box.position.y / cv, (e.box.end.y - 1) / cv + 1):
			for cx in range(e.box.position.x / cv, (e.box.end.x - 1) / cv + 1):
				var c := cz * nx + cx
				if _h[c] != e.floor_y:
					bad = true
				if _fp[c] != 0:
					out.append(tag + "cell (%d, %d) inside a site footprint" % [cx, cz])
		if bad:
			out.append(tag + "ground not flat at height %d, a column does not reach the floor" % e.floor_y)
		for id in entries:
			var o: Entry = entries[id]
			if e.box.intersects(o.rect_vox.grow(gap)):
				out.append(tag + "closer than %d voxels to the footprint of node %d" % [gap, id])
		for key: int in _path_cols:
			if e.box.grow(gap).has_point(Vector2i(key / sz, key % sz)):
				out.append(tag + "closer than %d voxels to a path column" % gap)
				break
		for j in range(k):
			var o: Entry = ruins[j]
			var space: int = Cfg.SCATTER_SPACING - (1 if scatter_level > 0 else 0)
			if e.box.intersects(o.box.grow(maxi(space, 0) * cv)):
				out.append(tag + "closer than %d cells to ruin %d" % [space, j])
	return out
# --- build ----------------------------------------------------------------------------------------------------------------
@warning_ignore("integer_division")
func _run(t: Object, sites: RefCounted, paths: RefCounted, path_plan: RefCounted, prefabs: Dictionary) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	cell_vox = roundi(1.0 / OverworldVoxel.VOXEL_SIZE)
	_h = t.heights_vox
	_land = t.land
	_water = t.water
	var total := nx * nz
	if _h.size() != total:
		failed.append("terrain has no exact heights, nothing stamped")
		return
	var sz := nz * cell_vox
	_fp.resize(total)
	_fp.fill(0)
	var ids: Array = sites.sites.keys()
	ids.sort()
	for id in ids:
		var id_i: int = id
		var r: Rect2i = (sites.sites[id_i] as Object).rect
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz:
					_fp[iz * nx + ix] = id_i + 2
	if path_plan != null:
		var pc: PackedInt32Array = path_plan.cols
		for k in range(0, pc.size(), PathVoxScript.STRIDE):
			_path_cols[pc[k] * sz + pc[k + 1]] = true
	if paths != null:
		for road in paths.roads:
			var cells: Array[Vector2i] = road["cells"]
			if cells.size() < 2:
				continue
			var cls: int = road["class"]
			_note_door(cells[0], cells[1] - cells[0], cls)
			_note_door(cells[cells.size() - 1], cells[cells.size() - 2] - cells[cells.size() - 1], cls)
	# Kind of every node, nodes of a kind in id order.
	var by_kind := {}
	for id in ids:
		var key: String = (sites.sites[id] as Object).type_key
		var kind: String = Cfg.KIND_OF_TYPE.get(key, "")
		if kind.is_empty() or not PrefabCfg.KINDS.has(kind):
			continue
		var list: Array = by_kind.get(kind, [])
		list.append(id)
		by_kind[kind] = list
	var kinds: Array = by_kind.keys()
	kinds.sort()
	for ki in kinds.size():
		var kind: String = kinds[ki]
		var avail: Array[String] = []
		for nm: String in PrefabCfg.KINDS[kind]:
			if prefabs.has(nm):
				avail.append(nm)
		var members: Array = by_kind[kind]
		if avail.is_empty():
			for id in members:
				failed.append("%d: no prefab of kind '%s' loaded" % [id, kind])
			continue
		var off := _hash(seed_used & 0x7fffffff, ki, 1, Cfg.SALT) % avail.size()
		for k in members.size():
			var id: int = members[k]
			var nm := avail[(off + k) % avail.size()]
			var mirror := _hash(id + 7, k, 2, Cfg.SALT ^ (seed_used & 0x7fffffff)) % 2 == 1
			var doors: Array = (paths.doors.get(id, []) if paths != null else []).duplicate()
			doors.sort_custom(func(a: Vector3i, b: Vector3i) -> bool:
				if a.x != b.x:
					return a.x < b.x
				if a.y != b.y:
					return a.y < b.y
				return a.z < b.z)
			_stamp_node(id, sites.sites[id], prefabs[nm], mirror, doors)
	_paint_connectors()
	if Cfg.SCATTER_ENABLED:
		_scatter(t, prefabs)
	_write_plan()
## Step 6c3: scenery ruins on mesa tops and RUINED_HILL. The cells already held (footprints, path columns, stamped columns, connector paint) are
## handed to OverworldScatter, which picks the spots; the voxels go into the plan like a story prefab (`_add_voxel`).
@warning_ignore("integer_division")
func _scatter(t: Object, prefabs: Dictionary) -> void:
	var total := nx * nz
	var cv := cell_vox
	var sz := nz * cv
	var bases: Array = []
	for nm: String in PrefabCfg.KINDS.get("scenery", []):
		if prefabs.has(nm):
			bases.append(prefabs[nm])
	if bases.is_empty():
		failed.append("no scenery prefab loaded, no ruins")
		return
	var mesa_ids: PackedByteArray = t.mesa_ids
	var region_kinds: PackedByteArray = t.region_kinds
	if mesa_ids.size() != total or region_kinds.size() != total:
		failed.append("terrain has no mesa / region data, no ruins")
		return
	var block := PackedByteArray()
	block.resize(total)
	block.fill(0)
	for i in total:
		if _fp[i] != 0:
			block[i] = 1
	for key: int in _path_cols:
		block[((key % sz) / cv) * nx + (key / sz) / cv] = 1
	for key: int in _cols:
		block[((key % sz) / cv) * nx + (key / sz) / cv] = 1
	for key: int in _paint:
		block[((key % sz) / cv) * nx + (key / sz) / cv] = 1
	var sc = ScatterScript.new()
	sc.nx = nx
	sc.nz = nz
	sc.cv = cv
	sc.seed_used = seed_used
	sc.h = _h
	sc.land = _land
	sc.water = _water
	sc.mesa = mesa_ids
	sc.kind = region_kinds
	sc.block = block
	sc.run(bases)
	scatter_want = sc.want
	scatter_level = sc.level
	scatter_cells = sc.eligible
	scatter_ms = sc.build_ms
	for k in sc.picked.size():
		var p: Dictionary = sc.picked[k]
		var pv: RefCounted = p["pv"]
		var e := Entry.new()
		e.id = k
		e.type_key = "RUIN"
		e.prefab = p["name"]
		e.variant = p["tag"]
		e.floor_y = p["floor_y"]
		e.box = p["box"]
		e.rect_vox = e.box
		var o: Vector2i = p["origin"]
		var list: PackedInt32Array = pv.voxel_list(o.x, o.y, e.floor_y)
		for j in range(0, list.size(), PrefabScript.STRIDE):
			_add_voxel(e, list[j], list[j + 1], list[j + 2], list[j + 3])
		ruins.append(e)
func _note_door(cell: Vector2i, outward: Vector2i, cls: int) -> void:
	var side := PathsScript.DIRS.find(outward)
	if side < 0:
		return
	var key := Vector3i(cell.x, cell.y, side)
	_door_class[key] = mini(int(_door_class.get(key, 9)), cls)
@warning_ignore("integer_division")
func _stamp_node(id: int, site: Object, base: RefCounted, mirror: bool, doors: Array) -> void:
	var cv := cell_vox
	var rect: Rect2i = site.rect
	var rv := Rect2i((rect.position.x - x0) * cv, (rect.position.y - z0) * cv, rect.size.x * cv, rect.size.y * cv)
	if rv.position.x < 0 or rv.position.y < 0 or rv.end.x > nx * cv or rv.end.y > nz * cv:
		failed.append("%d: footprint outside the grid" % id)
		return
	var e := Entry.new()
	e.id = id
	e.type_key = site.type_key
	e.prefab = base.name
	e.rect_vox = rv
	var cc := rect.position + rect.size / 2
	e.floor_y = _h[(cc.y - z0) * nx + (cc.x - x0)]
	# Orientation: the best door whose turned prefab fits.
	var best_score := 1 << 30
	var pv: RefCounted = null
	var origin := Vector2i.ZERO
	var best_door := Vector3i(-1, -1, -1)
	for d: Vector3i in doors:
		var cand := _variant(base, mirror, _steps(base, mirror, PATH_TO_PREFAB[d.z]))
		if cand.width > rv.size.x or cand.depth > rv.size.y:
			continue
		var o := _origin(cand, rv)
		var dv: Vector2i = cand.door_vox(o.x, o.y)
		var dir: Vector2i = cand.entrance_dir()
		var score := int(_door_class.get(d, 9)) * 100000 + absi(_lat(dv, dir) - _door_lat(d))
		if score < best_score:
			best_score = score
			pv = cand
			origin = o
			best_door = d
	if pv == null:
		var plain := _variant(base, mirror, 0)
		if plain.width > rv.size.x or plain.depth > rv.size.y:
			failed.append("%d: %s (%dx%d) does not fit the %dx%d footprint" % [id, base.name, plain.width, plain.depth, rv.size.x, rv.size.y])
			return
		pv = plain
		origin = _origin(plain, rv)
	e.variant = pv.variant_tag
	e.entrance = pv.entrance
	e.box = pv.footprint_rect(origin.x, origin.y)
	e.door = pv.door_vox(origin.x, origin.y)
	if best_door.z >= 0:
		e.door_side = best_door.z
	var list: PackedInt32Array = pv.voxel_list(origin.x, origin.y, e.floor_y)
	for k in range(0, list.size(), PrefabScript.STRIDE):
		_add_voxel(e, list[k], list[k + 1], list[k + 2], list[k + 3])
	if Cfg.SKIRT_ENABLED:
		_skirt(e, rv)
	# Stand point and connectors.
	var vs := OverworldVoxel.VOXEL_SIZE
	var stand_vox := e.box.position + e.box.size / 2
	if e.entrance >= 0:
		var dir: Vector2i = pv.entrance_dir()
		stand_vox = e.door + dir * Cfg.STAND_OUT
		if best_door.z >= 0:
			_connect(e, dir, rv, doors, best_door)
	e.stand_vox = stand_vox
	var sc := Vector2i(stand_vox.x / cv, stand_vox.y / cv)
	var sy := e.floor_y
	if sc.x >= 0 and sc.y >= 0 and sc.x < nx and sc.y < nz and _land[sc.y * nx + sc.x] == 1 and _water[sc.y * nx + sc.x] == 0:
		sy = _h[sc.y * nx + sc.x]
	e.stand = Vector3(float(x0) - 0.5 + (float(stand_vox.x) + 0.5) * vs, float(sy) * vs, float(z0) - 0.5 + (float(stand_vox.y) + 0.5) * vs)
	entries[id] = e
@warning_ignore("integer_division")
func _add_voxel(e: Entry, vx: int, vz: int, y: int, m: int) -> void:
	var cv := cell_vox
	if vx < 0 or vz < 0 or vx >= nx * cv or vz >= nz * cv or y < 0:
		e.clipped += 1
		return
	var c := (vz / cv) * nx + (vx / cv)
	if _land[c] == 0 or _water[c] == 1:
		e.clipped += 1
		return
	_col(vx * (nz * cv) + vz)[y] = m
	e.voxels += 1
	e.top = maxi(e.top, y - e.floor_y + 1)
func _col(key: int) -> Dictionary:
	var col: Dictionary = _cols.get(key, {})
	if col.is_empty():
		_cols[key] = col
	return col
## STONE over the exposed face of the footprint edge columns that look down onto a lower neighbour.
func _skirt(e: Entry, rv: Rect2i) -> void:
	var x_lo := rv.position.x
	var x_hi := rv.end.x - 1
	var z_lo := rv.position.y
	var z_hi := rv.end.y - 1
	for vz in range(z_lo, z_hi + 1):
		if vz == z_lo or vz == z_hi:
			for vx in range(x_lo, x_hi + 1):
				e.skirt += _skirt_column(e, vx, vz, rv)
		else:
			e.skirt += _skirt_column(e, x_lo, vz, rv)
			e.skirt += _skirt_column(e, x_hi, vz, rv)
@warning_ignore("integer_division")
func _skirt_column(e: Entry, vx: int, vz: int, rv: Rect2i) -> int:
	var cv := cell_vox
	var sz := nz * cv
	var low := e.floor_y
	for d: Vector2i in PrefabScript.SIDE_DIRS:
		var ox := vx + d.x
		var oz := vz + d.y
		if rv.has_point(Vector2i(ox, oz)) or ox < 0 or oz < 0 or ox >= nx * cv or oz >= sz:
			continue
		if _path_cols.has(ox * sz + oz):
			return 0
		var j := (oz / cv) * nx + (ox / cv)
		if _water[j] == 1:
			continue
		low = mini(low, _h[j] if _land[j] == 1 else 0)
	if e.floor_y - low < Cfg.SKIRT_MIN_DROP:
		return 0
	var col := _col(vx * sz + vz)
	var n := 0
	for y in range(maxi(low, e.floor_y - Cfg.SKIRT_DEPTH), e.floor_y):
		if col.has(y):
			continue
		col[y] = OverworldVoxel.STONE
		n += 1
	return n
## Connector from the prefab door out of the footprint (band A), along the outside edge to the path door cell (band B, same side) and a stub for
## every door on another side. Painted later, when every prefab is in.
func _connect(e: Entry, dir: Vector2i, rv: Rect2i, doors: Array, main: Vector3i) -> void:
	var s := dir.x + dir.y
	var edge := _edge_row(rv, dir)
	var main_cls := int(_door_class.get(main, 1))
	var cw := Cfg.CONNECT_WIDTH_ROAD if main_cls == PathsScript.CLASS_ROAD else Cfg.CONNECT_WIDTH_TRAIL
	var mat := OverworldVoxel.ROAD if main_cls == PathsScript.CLASS_ROAD else OverworldVoxel.TRAIL
	var l_dv := _lat(e.door, dir)
	_connectors.append([_run_rect(dir, _along(e.door, dir) + s, edge + s * cw, _band_lo(l_dv, cw), _band_hi(l_dv, cw)), mat, e.floor_y, e.id])
	for d: Vector3i in doors:
		var cls := int(_door_class.get(d, 1))
		var w := Cfg.CONNECT_WIDTH_ROAD if cls == PathsScript.CLASS_ROAD else Cfg.CONNECT_WIDTH_TRAIL
		var m := OverworldVoxel.ROAD if cls == PathsScript.CLASS_ROAD else OverworldVoxel.TRAIL
		var ddir: Vector2i = PathsScript.DIRS[d.z]
		var l_d := _door_lat(d)
		if ddir == dir:
			var lo := mini(_band_lo(l_dv, cw), _band_lo(l_d, w))
			var hi := maxi(_band_hi(l_dv, cw), _band_hi(l_d, w))
			_connectors.append([_run_rect(dir, edge + s, edge + s * w, lo, hi), m, e.floor_y, e.id])
		else:
			var sd := ddir.x + ddir.y
			var ed := _edge_row(rv, ddir)
			_connectors.append([_run_rect(ddir, ed - sd * (Cfg.STUB_DEPTH - 1), ed, _band_lo(l_d, w), _band_hi(l_d, w)), m, e.floor_y, e.id])
@warning_ignore("integer_division")
func _paint_connectors() -> void:
	var cv := cell_vox
	var sz := nz * cv
	for c: Array in _connectors:
		var rr: Rect2i = c[0]
		var mat: int = c[1]
		var fy: int = c[2]
		var id: int = c[3]
		for vz in range(rr.position.y, rr.end.y):
			for vx in range(rr.position.x, rr.end.x):
				if vx < 0 or vz < 0 or vx >= nx * cv or vz >= sz:
					continue
				var cell := (vz / cv) * nx + (vx / cv)
				if _land[cell] == 0 or _water[cell] == 1 or _h[cell] != fy:
					continue
				if _fp[cell] != 0 and _fp[cell] != id + 2:
					continue
				var key := vx * sz + vz
				if _path_cols.has(key) or _cols.has(key) or _paint.has(key):
					continue
				_paint[key] = mat
				(entries[id] as Entry).painted += 1
func _write_plan() -> void:
	var sz := nz * cell_vox
	var keys: Array = _cols.keys()
	keys.sort()
	var n := 0
	for key: int in keys:
		n += (_cols[key] as Dictionary).size()
	vox.resize(n * STRIDE)
	var w := 0
	for key: int in keys:
		var col: Dictionary = _cols[key]
		var ys: Array = col.keys()
		ys.sort()
		for y: int in ys:
			@warning_ignore("integer_division")
			vox[w] = key / sz
			vox[w + 1] = key % sz
			vox[w + 2] = y
			vox[w + 3] = col[y]
			w += STRIDE
	var pk: Array = _paint.keys()
	pk.sort()
	paint.resize(pk.size() * PAINT_STRIDE)
	w = 0
	for key: int in pk:
		@warning_ignore("integer_division")
		paint[w] = key / sz
		paint[w + 1] = key % sz
		paint[w + 2] = _paint[key]
		w += PAINT_STRIDE
# --- orientation helpers --------------------------------------------------------------------------------------------------
## Variant of `base` (mirrored first when `mirror`, then turned `steps` quarter turns clockwise), cached.
static func _variant(base: RefCounted, mirror: bool, steps: int) -> RefCounted:
	var key := "%s|%d|%d" % [base.name, 1 if mirror else 0, steps]
	var v: Variant = _variant_cache.get(key)
	if v == null:
		v = base.variant(steps, mirror)
		_variant_cache[key] = v
	return v
## Quarter turns that make the entrance of the (mirrored) prefab face `side`; 0 for a prefab without a door.
static func _steps(base: RefCounted, mirror: bool, side: int) -> int:
	var m := _variant(base, mirror, 0)
	return 0 if m.entrance == PrefabScript.NONE else posmod(side - m.entrance, 4)
## Pivot cell that centres prefab `p` in voxel rect `rv`.
@warning_ignore("integer_division")
static func _origin(p: RefCounted, rv: Rect2i) -> Vector2i:
	return Vector2i(rv.position.x + (rv.size.x - p.width) / 2 + p.pivot.x, rv.position.y + (rv.size.y - p.depth) / 2 + p.pivot.y)
static func _along(v: Vector2i, dir: Vector2i) -> int:
	return v.x if dir.x != 0 else v.y
static func _lat(v: Vector2i, dir: Vector2i) -> int:
	return v.y if dir.x != 0 else v.x
## Last voxel row of `rv` on the side `dir` looks at, in the along coordinate.
static func _edge_row(rv: Rect2i, dir: Vector2i) -> int:
	if dir.x != 0:
		return rv.end.x - 1 if dir.x > 0 else rv.position.x
	return rv.end.y - 1 if dir.y > 0 else rv.position.y
## Lateral coordinate of the path door cell: the centre line of the cell (voxel cv / 2 - 1; a band of width w starts at _band_lo).
@warning_ignore("integer_division")
func _door_lat(d: Vector3i) -> int:
	var dir: Vector2i = PathsScript.DIRS[d.z]
	return (d.y - z0) * cell_vox + cell_vox / 2 - 1 if dir.x != 0 else (d.x - x0) * cell_vox + cell_vox / 2 - 1
@warning_ignore("integer_division")
static func _band_lo(l: int, width: int) -> int:
	return l - (width - 1) / 2
@warning_ignore("integer_division")
static func _band_hi(l: int, width: int) -> int:
	return l - (width - 1) / 2 + width - 1
## Rect of the voxels with along coordinate a0..a1 and lateral coordinate l0..l1 (each pair in any order, inclusive), `dir` says which axis is along.
static func _run_rect(dir: Vector2i, a0: int, a1: int, l0: int, l1: int) -> Rect2i:
	var lo_a := mini(a0, a1)
	var hi_a := maxi(a0, a1)
	var lo_l := mini(l0, l1)
	var hi_l := maxi(l0, l1)
	if dir.x != 0:
		return Rect2i(lo_a, lo_l, hi_a - lo_a + 1, hi_l - lo_l + 1)
	return Rect2i(lo_l, lo_a, hi_l - lo_l + 1, hi_a - lo_a + 1)
## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff (same as OverworldVoxelTerrain._hash).
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
```

=== scripts/run/overworld_style.gd ===
```gdscript
extends RefCounted
## Look of one overworld biome: terrain numbers. overworld_terrain.gd reads a style dictionary, so a new
## biome is another const with the same keys. Distances are overworld units (1 unit = 1 block).
## Colours are not stored here: they come from gbc_palette.gd (or shades of it) through the static
## functions below.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const TerrainTiles = preload("res://scripts/battle/terrain_tiles.gd")
const BattleView = preload("res://scripts/battle/battle_view.gd")
const Pal = preload("res://data/run/overworld_palette.gd")   # step 8a: world colours (grass, forest, rock, soil, water, bank) read it; the battle palette is untouched
## Noise seed = run seed ^ this. Never the layer index.
const NOISE_SALT := 0xC0FFEE
## Baked slab light, from the top-left of the screen: share of the colour kept by top faces and by wall /
## step faces that face the left or the right of the screen. Seen from the map's first camera yaw, which is
## Stage3D.CAM_START_YAW + this offset (the same -90 as RunMapView.START_YAW_OFFSET).
const LIGHT_TOP := 1.0
const LIGHT_LEFT := 0.85
const LIGHT_RIGHT := 0.70
const VIEW_YAW_OFFSET := -90.0
## Biome ids, as returned by the terrain's biome_at(cell).
const MEADOW := 0
const FOREST := 1
const ROCK := 2
const BIOME_NAMES: Array[String] = ["meadow", "forest", "rock"]
## Stored in the terrain's per-cell biome array for cells outside the land mask (no block there). Not a biome:
## it has no entry in BIOME_NAMES, and terrain.biome_at(cell) returns "" for such cells.
const NONE := 3
## Land mask (overworld_terrain.gd, step 19). A cell is land when its distance d to the nearest room footprint or
## corridor cell is below COAST_R0 + n * COAST_A, n = 2-octave noise (seed ^ NOISE_SALT) in -1..1. Cells nearer than
## COAST_FORCE_D are always land, which keeps every room / corridor cell at least COAST_MIN_CLEAR cells from the coast
## (d is a chamfer distance, up to ~8% above the true distance: 3.6 / 1.0824 = 3.3 >= 3).
const COAST_R0 := 8.0
const COAST_A := 5.0
const COAST_NOISE_FREQ := 0.07
const COAST_OCTAVES := 2
const COAST_NOISE_OFFSET := 3000.0   # noise sample offset, so the coast does not follow the hill noise
const COAST_MIN_CLEAR := 3.0
const COAST_FORCE_D := 3.6
## Extra radius towards the boss (east) end of the layout, ramped in from the layout's centre. 0 = off (the brief's
## numbers as given). Raise it if the main range has too little land east of the boss room to rise.
const COAST_EAST_BONUS := 0.0
## Spire props (overworld_decor.gd): only on rock at or above this level (massif summits and upper slopes), in clumps.
const SPIRE_MIN_LEVEL := 4
const SPIRE_DENSITY := 0.3       # chance per qualifying cell at the centre of a clump
const SPIRE_CLUMP_FREQ := 0.22   # clump noise: roughly 4-5 cell clumps
const SPIRE_CLUMP_FROM := 0.50   # clump noise (0..1) where the density starts / is full
const SPIRE_CLUMP_TO := 0.70
const SPIRE_LONE_RADIUS := 3     # a spire with no other spire within this many cells (8-way, out to this radius) is dropped
const GRASSLAND := {
	# --- heightmap (sampled once per 1x1 block, then quantized to Stage3D.STEP levels) ---
	"vertex_step": 1.0,         # one sample per block; keep at 1.0
	"margin": 12.0,             # terrain extends this far past layout.bounds
	"level_max": 3,             # blocks are 0..3 levels high, like the battle's H0..H3
	"hill_amp": 1.5,            # = level_max * STEP, so the hills use every level
	"hill_freq": 0.07,
	"hill_octaves": 2,
	"hill_floor": 0.30,         # noise (0..1) below this is flat meadow, above it hills rise to hill_peak
	"hill_peak": 0.85,
	# Hills grow with smoothstep(0, mask_radius, distance - flat radius). Cells whose centre lies within
	# the flat radius are level 0 (a cell centre is at most 0.71 from a road point, road_flat is 1.1).
	"mask_radius": 3.0,
	"road_flat": 1.1,
	"node_flat": 2.0,
	# --- diorama slab (overworld_terrain.gd): a block of land with a natural silhouette (land mask, COAST_* above) ---
	# The grid the mask lives on is layout.bounds grown by max(slab_margin, COAST_R0 + COAST_A + COAST_EAST_BONUS + 2); slab_margin and
	# slab_extra_east now only define the "old rectangle" the build log compares the land cell count with.
	"slab_margin": 9.0,         # slab = layout.bounds grown by this; keep >= decor_margin + tree_radius so nothing hangs off the edge
	"slab_level": 1,            # flat height level of every cell (top at level * Stage3D.STEP); heights never depend on colour
	"slab_depth": 3.0,          # side wall height below the level-0 plane (y = 0)
	"slab_lip": 0.3,            # grass lip: the top band of the side wall; soil below it
	# --- rolling height (levels 1..roll_level_max, from noise; hill_freq / hill_octaves set the noise) ---
	"roll_level_max": 2,
	"roll_from": 0.40,          # noise (0..1) below this stays level 1; above roll_to it reaches roll_level_max (before rounding)
	"roll_to": 0.60,
	"flat_blend": 4.0,          # cells over which height blends to level 1 around every room / corridor cell (smoothstep)
	# --- biomes (overworld_terrain.gd). Levels below are absolute (meadow rolls 1..roll_level_max) ---
	"meadow_share_min": 0.62,   # meadow is a random share in this range of all land cells; forests fill what the massifs leave
	"meadow_share_max": 0.68,
	# --- massifs (overworld_terrain.gd): rock masses that rise from a wide base ---
	"slab_extra_east": 7.0,     # extra slab margin on the boss (east) side, so the main range can be 8-12 cells deep clear of the boss room
	"massif_clear": 4.0,        # no massif cell within this distance of a room or corridor cell (= flat_blend: the blend zone stays free)
	"massif_depth_min": 8,      # main range: a band along the boss edge of the slab, this many cells deep (random in range)
	"massif_depth_max": 12,
	"massif_taper": 6.0,        # the main range's two ends taper over this many cells along the edge
	"massif_small_min": 2,      # smaller massifs elsewhere on the slab
	"massif_small_max": 3,
	"massif_small_r_min": 7.5,  # their base radius, in cells (before the outline noise)
	"massif_small_r_max": 10.0,
	"massif_len_min": 0.75,     # the main range keeps at least this share of the edge length when fitting the rock share
	"massif_small_scale_min": 0.8,   # smallest size factor the small massifs shrink to (below it they would not reach the summit levels)
	"massif_foot_level": 2,     # height at the outer ring of every massif
	"massif_peak_min": 5,       # summit height varies between these (ridged noise)
	"massif_peak_max": 6,
	"massif_step_min": 1.5,     # cells inward per level; the slope is fitted to each massif's depth inside this range
	"massif_step_max": 2.0,
	"massif_freq": 0.09,        # ridged noise (seed ^ NOISE_SALT) for outline and summit
	"massif_octaves": 3,
	"massif_edge_amp": 3.5,     # outline wobble, cells
	"massif_level_noise": 0.8,  # summit wobble, +- levels
	"massif_min_cells": 24,     # a rock patch smaller than this (cut off by the blend zone) is dropped
	"rock_share_min": 0.13,     # share of all cells that is rock; the brief asks 12-18%, this leaves room for the notches below
	"rock_share_max": 0.17,
	"border_max_run": 8,        # no biome border runs straight for more than this many cells
	"forest_count_min": 3,
	"forest_count_max": 5,
	"forest_min_cells": 40,
	"forest_clear": 2.0,        # forest cells are at least this far from a room or corridor cell (never within 1 cell)
	"forest_edge_noise": 3.0,   # raggedness of the region edge, in cells
	"forest_noise_freq": 0.15,
	# --- road tiles and decoration (overworld_decor.gd) ---
	"road_lift": 0.01,          # road tiles sit this far above the block tops (battle HIGHLIGHT_LIFT)
	"decor_margin": 8.0,        # scatter area = layout.bounds grown by this
	"max_slope": 0.7,           # no trees/rocks where the ground is steeper (rise over run)
	"tree_count": 380,          # targets; fewer are placed when the grass runs out
	"tree_radius": 0.65,        # spacing: two things never overlap (radius sum)
	"tree_h_min": 0.2,          # only on grass: ground height between these
	"tree_h_max": 2.0,
	"tree_road_clear": 1.5,
	"tree_node_clear": 3.0,
	"tree_noise_freq": 0.09,    # density noise: clumps and forests
	"tree_dens_from": 0.50,     # noise (0..1) where density starts / is full
	"tree_dens_to": 0.72,
	"tree_base_density": 0.04,  # chance floor outside the clumps (lone trees)
	"tree_scale_min": 0.8,      # scatter still draws these (keeps the rng stream), sprites ignore them
	"tree_scale_max": 1.35,
	"rock_count": 60,
	"rock_radius": 0.8,
	"rock_h_min": 0.2,
	"rock_h_max": 2.4,
	"rock_road_clear": 1.5,
	"rock_node_clear": 3.0,
	"rock_noise_freq": 0.13,
	"rock_dens_from": 0.55,
	"rock_dens_to": 0.80,
	"rock_base_density": 0.03,
	"rock_scale_min": 0.6,
	"rock_scale_max": 1.2,
}
## Slab colours, all shades of gbc_palette colours. Top: meadow green. Lip: the same green, darker (side wall,
## upper band). Soil: the palette's orange pulled dark to a brown (side wall, lower band).
static func grass_top_color() -> Color:
	return Pal.GRASS_MID
static func grass_lip_color() -> Color:
	return Pal.GRASS_DARK
## Ground colour of a cell's top. Meadow alternates two grass tiles (alt = checker parity); forest is a dark
## green; rock is the palette's gray, lighter than its side.
static func top_color(biome: int, alt: bool, level: int = 0) -> Color:
	match biome:
		FOREST:
			return Pal.FOLIAGE_LIGHT
		ROCK:
			# Rock tops drawn as meadow grass: the pale grey tops read as white patches on the massif. rock_top_color() kept, unused.
			return Pal.GRASS_LIGHT if alt else Pal.GRASS_MID
		_:
			return Pal.GRASS_LIGHT if alt else Pal.GRASS_MID
## Rock top: the palette's gray, lighter the higher the cell stands (massif summits read as pale caps).
const ROCK_LIGHTEN := 0.4             # at ROCK_LIGHTEN_FROM_LEVEL and below
const ROCK_LIGHTEN_FROM_LEVEL := 2
const ROCK_LIGHTEN_PER_LEVEL := 0.1
const ROCK_LIGHTEN_MAX := 0.8
static func rock_top_color(level: int) -> Color:
	# 8a: STONE_MID at and below ROCK_LIGHTEN_FROM_LEVEL, towards STONE_LIGHT as the level rises (same steps as the old lightening).
	var t := clampf(ROCK_LIGHTEN_PER_LEVEL * float(maxi(level - ROCK_LIGHTEN_FROM_LEVEL, 0)) / (ROCK_LIGHTEN_MAX - ROCK_LIGHTEN), 0.0, 1.0)
	return Pal.STONE_MID.lerp(Pal.STONE_LIGHT, t)
## Colour of the cliff face below a cell of that biome (meadow: grass lip, as the slab wall's top band).
static func face_color(biome: int) -> Color:
	match biome:
		FOREST:
			return Pal.FOLIAGE_MID
		ROCK:
			return Pal.STONE_DARK
		_:
			return grass_lip_color()
static func soil_color() -> Color:
	return Pal.ROCK_DARK
## Map background: the palette's PANEL pulled 30% towards ACCENT. A light blue in the family
## of the battle backdrop (0.70, 0.80, 0.90), built only from palette colours.
static func sea_color() -> Color:
	return Palette.PANEL.lerp(Palette.ACCENT, 0.3)
## --- water (overworld_terrain.gd) ---
## Water top: the palette's ACCENT blue darkened by this share. Darker than the meadow and the sand, and more
## saturated than both, so it survives the PS1 colour-level quantization. Keep the blue channel well ahead of green.
const WATER_DARKEN := 0.4
## Side face of a water block (a step down the river): the water colour darkened by this share.
const WATER_SIDE_DARKEN := 0.35
## Bank lip: the palette's PANEL white pulled this far towards ACCENT. Lighter than every ground colour and than the water.
const BANK_LIP_TINT := 0.15
## Width of the lip strip along the top edge of a bank block that faces water (overworld units, 1 = one block).
const BANK_LIP_WIDTH := 0.18
## The strip sits this far above the block top, under the road tiles (road_lift 0.01), so neither z-fights.
const BANK_LIP_LIFT := 0.005
## Flat top colour of a water cell. The terrain draws it unshaded with no baked light and no checker.
static func water_color() -> Color:
	return Pal.WATER_MID
static func water_side_color() -> Color:
	return Pal.WATER_DARK
## Light shoreline colour of a bank block (the strip on its top edge and its face turned to the water).
static func bank_lip_color() -> Color:
	return Pal.FOAM_DARK
## Road tile colour: the battle's sand block (height_2) top colour.
static func road_color() -> Color:
	return TerrainTiles.TILES[2]["color"]
## A road the player can take: the battle's blue "where you can walk" highlight laid over the sand tile,
## with the highlight's own alpha, the way the battle draws it.
static func road_option_color() -> Color:
	var hl: Color = BattleView.HL_REACH
	return road_color().lerp(Color(hl.r, hl.g, hl.b), hl.a)
## A road already walked: the palette's dark "spent" gray (the battle's movement-preview colour) over the sand.
static func road_walked_color() -> Color:
	return road_color().lerp(Palette.SPENT_PREVIEW, 0.6)
# --- Island mask + base height (step 2a, scripts/run/overworld_island.gd). The generator sees only a grid size and a seed. ---
## true = OverworldTerrain.build makes the land from OverworldIsland (needs OverworldVoxel.PARITY_VOXEL_TERRAIN); false = old coast + hills.
const ISLAND_ENABLED := true
const ISLAND_SALT := 0x15A4D
## Long axis (X, the layer axis) : short axis (Z) of the island ellipse.
const ISLAND_ASPECT := 2.0
## Share of the half grid size the plain ellipse reaches. The rest is room for warp, lobes and ragged coast (no land on the grid border).
const ISLAND_FILL := 0.74
## Caller sizing only (OverworldTerrain): ellipse half-width = FIT * half of the extent it must cover.
const ISLAND_FIT := 1.55
## Domain warp of the sample position, as a share of the ellipse radius; noise frequency in cells.
const ISLAND_WARP_AMP := 0.10
const ISLAND_WARP_FREQ := 0.030
## Lobes: radius limit = 1 + AMP * noise on the unit circle (RADIUS = how far round the noise field the angle walks, more = more lobes).
const ISLAND_LOBE_AMP := 0.12
const ISLAND_LOBE_RADIUS := 1.1
## Ragged rim: fine noise added to the distance, in ellipse radii; frequency in cells.
const ISLAND_RAG_AMP := 0.05
const ISLAND_RAG_FREQ := 0.10
## Cleanup rounds (thin cells peeled, one piece kept, holes filled) before giving up.
const ISLAND_CLEAN_ROUNDS := 10
## Heights are voxels above the level-0 plane. BASE_H = lowland, CONT_RISE = extra inland on the broad continental swell.
const ISLAND_BASE_H := 4
const ISLAND_CONT_RISE := 2.0
const ISLAND_CONT_FALLOFF := 14.0     # cells from the coast over which the swell builds up
## Rolling hills: fbm noise (0..1) between FROM and TO becomes 0..AMP voxels on top of the base, no hills in the outer COAST_CALM cells.
const ISLAND_HILL_FREQ := 0.045
const ISLAND_HILL_OCTAVES := 3
const ISLAND_HILL_FROM := 0.40
const ISLAND_HILL_TO := 0.78
const ISLAND_HILL_AMP := 22.0
const ISLAND_COAST_CALM := 3.0
## Terrace steps: every step between two neighbouring terraces is STEP_MIN..STEP_MAX voxels (seeded), TERRACES of them, vertical faces only.
const ISLAND_STEP_MIN := 3
const ISLAND_STEP_MAX := 6
const ISLAND_TERRACES := 5
const ISLAND_SMOOTH_PASSES := 2       # 3x3 mode filter on the terrace index
const ISLAND_MIN_TERRACE_CELLS := 14  # a flat patch smaller than this joins its neighbour
## Debug: true = voxel terrain tops (and walls) coloured by height (blue low, red high) instead of biome colours.
const ISLAND_DEBUG_RAMP := false
const ISLAND_RAMP_MAX_H := 30
# --- step 2b: mesas + regions (overworld_mesas.gd) ---
const MESA_SALT := 0x3E5A7
const MESA_COUNT_MIN := 2
const MESA_COUNT_MAX := 4
const MESA_RISE_MIN := 8              # voxels above the lowland (terrace 0)
const MESA_RISE_MAX := 14
const MESA_RX_FRAC := 0.09            # mesa half-width as a share of the island box width
const MESA_RZ_FRAC := 0.15            # mesa half-depth as a share of the island box depth
const MESA_MIN_R := 5.0               # cells
const MESA_WARP_AMP := 0.18
const MESA_WARP_FREQ := 0.05
const MESA_RAG_AMP := 0.06
const MESA_COAST_MARGIN := 3          # cells between a mesa and the sea
const MESA_GAP := 7                   # cells between two mesas (the river valley)
const MESA_TRIES := 60                # centre candidates per mesa and attempt
const MESA_MIN_FILL := 0.6            # share of the nominal ellipse that must survive the clip
const MESA_VALLEY_R := 5              # ground this close to a mesa is lowland
const MESA_VALLEY_TERRACE := 0        # terrace index of the lowland
const MESA_OVER_HILL := 3             # a mesa top is at least this far above the highest hill
const MESA_LEDGE_W := 2               # ledge width in cells
const MESA_LEDGE_DROP_MIN := 3
const MESA_LEDGE_DROP_MAX := 5
const MESA_LEDGE_ARC := 0.75          # radians
const MESA_LEDGE_MAX := 2
const REGION_DEEP_FOREST := 0
const REGION_CLIFF_TERRACES := 1
const REGION_RIVER_VALLEY := 2
const REGION_LAVENDER_GROVE := 3
const REGION_VILLAGE_BASIN := 4
const REGION_RUINED_HILL := 5
const REGION_KEY_NAMES: Array[String] = ["DEEP_FOREST", "CLIFF_TERRACES", "RIVER_VALLEY", "LAVENDER_GROVE", "VILLAGE_BASIN", "RUINED_HILL"]
const REGION_KIND_NAMES: Array = [
	["THE DARK WOOD", "HOLLOW PINES", "THE TANGLE"],
	["THE STEPS", "PEACH TERRACES", "CLAYFALL LEDGES"],
	["THE WINDING DALE", "BLUE REACH", "SILVERRUN"],
	["LAVENDER GROVE", "BLOSSOM VEIL", "THE PINK GLADE"],
	["HEARTHVALE", "THE LOW FIELDS", "MARKET BASIN"],
	["THE BROKEN KEEP", "FALLEN CROWN", "GREY SPIRES"],
]
const REGION_COUNT_MIN := 6
const REGION_COUNT_MAX := 9
const REGION_TRIES := 400             # sampled land cells per centre
const REGION_SPACING_W := 0.6         # score per cell of distance to the nearest centre ...
const REGION_SPACING_CAP := 40.0      # ... up to this many cells
const REGION_JITTER := 4.0
const REGION_WARP_AMP := 4.0          # cells, border wobble
const REGION_WARP_FREQ := 0.05
const REGION_BIAS := 8.0
const REGION_MESA_PENALTY := 40.0     # other kinds on a mesa
const REGION_RUIN_LOW_PENALTY := 25.0 # RUINED_HILL off a mesa
## Debug view: terrain top colour = region colour (mesa cells lightened). ISLAND_DEBUG_RAMP wins when both are on.
const ISLAND_DEBUG_REGIONS := false
const REGION_COLORS: Array[Color] = [
	Color("2f7d4f"), Color("e08a4a"), Color("4aa3e0"), Color("b07ad8"), Color("e0c84a"), Color("8a8a95"),
]
```

=== scripts/run/overworld_terrain.gd ===
```gdscript
extends RefCounted
## Diorama slab under the overworld: one block of land with a natural silhouette (see "Land mask" below), drawn from our own blocks
## (no GridMap, no TerrainTiles ids). Every cell has a height level (heights[]) and a colour (Style.top_color), and
## the two never read each other. Heights roll between level 1 and Style "roll_level_max" (noise seeded with
## seed ^ Style.NOISE_SALT) and blend to level 1 around every room and corridor cell. The four side walls
## show two bands: a grass lip, then soil; a step to a lower neighbour is one grass band. Light is baked into
## the vertex colours (top-left). No sea, no lakes (the river below is the one water), no collider. The slab is
## layout.bounds grown by slab_margin, and by slab_extra_east more on the boss side (step 19: the grid is grown to hold the
## land mask, see Style.COAST_*; the old rectangle is only used for the build log).
## River: one per slab, from the main range's foot to the slab edge (north or south). 1 cell wide at the source, 2 in the lower
## half, meandering about +-2 cells around a guide line and bending around every room (never within RIVER_ROOM_CLEAR
## cells of a footprint). Water cells sit 1 level below the lowest ground next to them, never rise downstream, and the
## banks step down to them. Ask the returned node: terrain.is_water(cell). Meta "bridge_cells" (Dictionary cell -> true)
## lists the corridor cells under water; OverworldDecor spans them with plank bridges at normal road height.
## Regions: the biomes on a 2x2 coarse grid, flood-filled (4-way, same biome); every connected area of at least
## REGION_MIN_CELLS cells gets one of the REGION_NAMES_* below, picked by a seeded rng (names repeat only when a biome
## has more areas than names). Ask the returned node: terrain.region_name_at(cell), "" outside a named area.
## Biomes (meadow / forest / rock) are a second per-cell array; they pick the ground colour and, for rock, add
## height: massifs, i.e. one main range, a band 8-12 cells deep along the boss (east) edge, and 2-3 smaller ones
## elsewhere (_raise_massifs). Each rises from level 2 at the foot to 5-6 at the core, about 1 level per 1.5-2 cells
## inward, with outline and summit from ridged noise; the whole footprint is rock, lighter on high cells. A massif never
## enters the blend zone around rooms and corridors, and its flanks may break the 1-level rule. No biome border runs
## straight for more than 8 cells. Forests are ground colour only. Ask the returned node: terrain.biome_at(cell).
## Land mask (step 19): land = distance d to the nearest room footprint or corridor cell < Style.COAST_R0 + n * Style.COAST_A
## (n = 2-octave noise, seed ^ NOISE_SALT, -1..1). Cells nearer than Style.COAST_FORCE_D are always land. Then: holes filled
## (non-land cells the sea cannot reach from the grid border become land), 1-cell-wide necks and spurs peeled off, and only the
## land piece holding the layout kept. Non-land cells get no block, height level -1 and biome Style.NONE, so the decor sampler
## skips them. The wall (grass lip, then soil) is drawn on every side that faces a non-land cell. Ask the returned node:
## terrain.is_land(cell); terrain.biome_at(cell) is "" outside the mask. Biomes, massifs, forests and the river use land only;
## the river ends on the shoreline cell nearest to its old mouth point. Meta "min" / "max" box the land, not the grid.
## Coordinates: layout x -> X, layout y -> Z, cell centres on whole numbers, height -> Y; identity transform.
## The returned node carries meta "levels" (PackedInt32Array, one per cell), "x0", "z0", "nx", "nz" for
## OverworldDecor.height_fn_from_terrain, and "min" / "max" (Vector3, the slab's outer box including the wall)
## for the camera framing. Same (layout, seed) gives the same slab.
const Layout = preload("res://scripts/run/overworld_layout.gd")
const Style = preload("res://data/run/overworld_style.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const UndersideScript = preload("res://scripts/run/overworld_underside.gd")
## The four sides of a cell as (dx, 0, dz).
const DIRS: Array[Vector3i] = [Vector3i(0, 0, -1), Vector3i(0, 0, 1), Vector3i(-1, 0, 0), Vector3i(1, 0, 0)]
## Region names (these belong in overworld_style.gd by the project rule; that file is not part of this step).
## Only these are ever shown: no name is generated.
const REGION_COARSE := 2
const REGION_MIN_CELLS := 40
const REGION_NAMES_MEADOW: Array[String] = ["THE FARMLANDS", "GREENMERE", "THE OPEN FIELDS"]
const REGION_NAMES_FOREST: Array[String] = ["THE DARK WOOD", "GLOOMWOOD"]
const REGION_NAMES_ROCK: Array[String] = ["THE HIGH PEAKS", "THE IRON SPINE"]
const REGION_SALT := 0x9E61
## River numbers (these belong in overworld_style.gd by the project rule; that file is not part of this step).
const RIVER_WIDTH_SOURCE := 1        # cells wide in the upper half
const RIVER_WIDTH_LOWER := 2         # cells wide in the lower half
const RIVER_MEANDER := 2.0           # +- cells the centre line wanders from the guide line (rooms may force more)
const RIVER_MEANDER_WEIGHT := 1.5    # path cost per cell of distance from the wandering line
const RIVER_ROOM_CLEAR := 2          # centre line stays more than this many cells (Chebyshev) from every footprint
const RIVER_CORRIDOR_COST := 5.0     # extra path cost on a corridor cell: the river crosses roads, it does not follow them
const RIVER_ROCK_COST := 6.0         # extra path cost on rock
const RIVER_REACH := 0.45            # the guide line runs this share of the slab width west of the source
const RIVER_NOISE_OFFSET := 1200.0   # noise sample offset for the meander
const RIVER_MOUTH_TRIES := 12        # shoreline cells tried, nearest to the old mouth point first, when a route is blocked
const SQRT2 := 1.4142
const LAND_MAX_ROUNDS := 8           # smoothing rounds (peel necks, keep the main piece, fill holes) before giving up
## The node build() returns: the slab plus the biome of every cell.
class Terrain extends Node3D:
	var biomes := PackedByteArray()
	var water := PackedByteArray()   # 1 = river cell, same layout as biomes
	var ridge := PackedByteArray()   # 1 = massif cell (any massif), same layout as biomes
	var land := PackedByteArray()    # 1 = land (has a block), same layout as biomes; 0 = plain background
	var levels := PackedInt32Array() # height level per cell, same layout as biomes (also in meta "levels")
	var heights_vox := PackedInt32Array()   # island mode only (step 2a): exact top height in voxels per cell, -1 off land; levels = ceil(this / 2)
	var region_kinds := PackedByteArray()   # island mode (step 2b): Style.REGION_* kind per cell, 255 off land
	var mesa_ids := PackedByteArray()       # island mode (step 2b): 0 = no mesa, 1.. = mesa number
	var surface := PackedByteArray()        # island mode (step 2c): OverworldVoxel material of the top voxel per cell (GRASS / STONE / WATER), 0 off land
	var water_kind := PackedByteArray()     # island mode (step 2c): 0 none, 1 river, 2 pond
	var flat_region := PackedByteArray()    # step 4c (OverworldFlatten): per cell 0 untouched, 1 site footprint, 2 apron; empty before 4c
	var flat_wall := PackedByteArray()      # step 4c: 1 = cell cut by more than 1 voxel (higher neighbours show a stone retaining wall)
	var flat_no_ledge := PackedByteArray()  # step 4c: 1 = no ledge strip may be carved on the cell
	var underside = null                    # island mode (step 3b): overworld_underside.gd profile; its base_vox sets meta min.y and the voxel plane
	var rivers: Array[Dictionary] = []      # island mode (step 2c): OverworldIsland.rivers
	var ponds: Array[Dictionary] = []       # island mode (step 2c): OverworldIsland.ponds
	var region_ids := PackedInt32Array()   # per cell: index into region_names, -1 = no named region
	var region_names: Array[String] = []   # one entry per named region
	var x0 := 0
	var z0 := 0
	var nx := 1
	var nz := 1
	## true when the cell is land (has a block). Cells outside the grid are not land.
	func is_land(cell: Vector2i) -> bool:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if ix < 0 or iz < 0 or ix >= nx or iz >= nz or land.size() != nx * nz:
			return false
		return land[iz * nx + ix] == 1
	## Style.MEADOW, Style.FOREST or Style.ROCK (an int) for a land cell, "" (a String) outside the land mask.
	func biome_at(cell: Vector2i) -> Variant:
		if not is_land(cell):
			return ""
		var ix := clampi(cell.x - x0, 0, nx - 1)
		var iz := clampi(cell.y - z0, 0, nz - 1)
		return biomes[iz * nx + ix]
	## Name of the named region the cell lies in ("THE DARK WOOD"), or "" when its area is under REGION_MIN_CELLS
	## cells or the cell is outside the slab.
	func region_name_at(cell: Vector2i) -> String:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if ix < 0 or iz < 0 or ix >= nx or iz >= nz or region_ids.size() != nx * nz or land[iz * nx + ix] == 0:
			return ""
		var r := region_ids[iz * nx + ix]
		return "" if r < 0 else region_names[r]
	## Height level of the cell's block (cells outside the slab read as the nearest edge cell).
	func level_at(cell: Vector2i) -> int:
		var ix := clampi(cell.x - x0, 0, nx - 1)
		var iz := clampi(cell.y - z0, 0, nz - 1)
		return levels[iz * nx + ix]
	## true when the cell belongs to a massif (false outside the slab). The array is named "ridge" for the sampler.
	func is_ridge_at(cell: Vector2i) -> bool:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
			return false
		return ridge[iz * nx + ix] == 1
	## true when the cell holds river water (cells outside the slab are not water).
	func is_water(cell: Vector2i) -> bool:
		var ix := cell.x - x0
		var iz := cell.y - z0
		if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
			return false
		return water[iz * nx + ix] == 1
## `style` defaults to Style.GRASSLAND. Returns a Node3D "OverworldTerrain" with the MeshInstance3D "Slab".
@warning_ignore("shadowed_global_identifier")
static func build(layout: Layout.OverworldLayout, seed: int, style: Dictionary = {}) -> Terrain:
	var s: Dictionary = style if not style.is_empty() else Style.GRASSLAND
	if Style.ISLAND_ENABLED and OverworldVoxel.PARITY_VOXEL_TERRAIN:
		return _build_island(layout, seed, s)
	var step := Stage3D.STEP
	# Whole cells over bounds + margin. Cell (x, z) covers x +- 0.5, z +- 0.5.
	# The old rectangle (bounds + slab_margin + slab_extra_east), kept only to report the land as a share of it.
	var old_area := layout.bounds.grow(s["slab_margin"])
	old_area.size.x += float(s["slab_extra_east"])
	var old_cells := (int(ceilf(old_area.end.x)) - int(floorf(old_area.position.x)) + 1) * (int(ceilf(old_area.end.y)) - int(floorf(old_area.position.y)) + 1)
	# The grid must reach past the farthest possible coast, so the mask never meets the grid border.
	var area := layout.bounds.grow(maxf(float(s["slab_margin"]), Style.COAST_R0 + Style.COAST_A + Style.COAST_EAST_BONUS + 2.0))
	var x0 := int(floorf(area.position.x))
	var z0 := int(floorf(area.position.y))
	var nx := int(ceilf(area.end.x)) - x0 + 1
	var nz := int(ceilf(area.end.y)) - z0 + 1
	# Flat cells: every room footprint cell and every corridor cell. d_flat = distance to the nearest one.
	var blend: float = s["flat_blend"]
	var reach := ceili(blend)
	var d_flat := PackedFloat32Array()
	d_flat.resize(nx * nz)
	d_flat.fill(INF)
	var is_flat := PackedByteArray()
	is_flat.resize(nx * nz)
	for id in layout.rooms:
		var fp: Rect2i = layout.rooms[id]
		for x in range(fp.position.x, fp.end.x):
			for z in range(fp.position.y, fp.end.y):
				_mark_flat(is_flat, d_flat, nx, nz, x0, z0, Vector2i(x, z), reach)
	for road in layout.roads:
		for c: Vector2i in road["cells"]:
			_mark_flat(is_flat, d_flat, nx, nz, x0, z0, c, reach)
	# Land mask over the grid (silhouette). Everything below works on land cells only.
	var coast := _build_land(layout, nx, nz, x0, z0, is_flat, seed)
	var land: PackedByteArray = coast["land"]
	var land_count: int = coast["count"]
	var land_box: Rect2i = coast["box"]
	var land_idx := PackedInt32Array()
	for i in nx * nz:
		if land[i] == 1:
			land_idx.append(i)
	# Heights: level 1 .. roll_level_max from noise, blended down to level 1 towards flat cells. Colour is not read.
	var lv_min := int(s["slab_level"])
	var lv_max := int(s["roll_level_max"])
	var noise := _noise(seed ^ Style.NOISE_SALT, s["hill_freq"], s["hill_octaves"])
	var heights := PackedInt32Array()
	heights.resize(nx * nz)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0:
				heights[i] = -1   # no block here
				continue
			var n := smoothstep(float(s["roll_from"]), float(s["roll_to"]), noise.get_noise_2d(x0 + ix, z0 + iz) * 0.5 + 0.5)
			var w := smoothstep(0.0, blend, minf(d_flat[i], blend))
			heights[i] = lv_min if is_flat[i] == 1 else roundi(lv_min + w * n * (lv_max - lv_min))
	# Biomes start as meadow. The massifs raise heights and make rock.
	var total := nx * nz
	var biomes := PackedByteArray()
	biomes.resize(total)
	biomes.fill(Style.MEADOW)
	for i in total:
		if land[i] == 0:
			biomes[i] = Style.NONE
	var is_ridge := PackedByteArray()   # 1 = massif cell (every massif; the name is kept for the sampler and the river)
	is_ridge.resize(total)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ Style.NOISE_SALT
	var massif := _raise_massifs(s, nx, nz, x0, z0, d_flat, heights, biomes, is_ridge, rng, seed, land, coast)
	var rock_cells: int = massif["rock_cells"]
	# Neighbours (4-way) differ by at most 1 level: lower the higher cell. Flat cells are never raised; massif cells are
	# exempt (their flanks may break the 1-level rule).
	_relax(heights, is_ridge, land, nx, nz)
	# Forests: ground colour on meadow, grown from random centres to fill what the massifs leave of the
	# non-meadow share. Regions are connected and never within forest_clear of a room or corridor cell.
	var meadow_share := rng.randf_range(s["meadow_share_min"], s["meadow_share_max"])
	var forest_count := rng.randi_range(int(s["forest_count_min"]), int(s["forest_count_max"]))
	var min_cells := int(s["forest_min_cells"])
	var forest_total := maxi(int(round((1.0 - meadow_share) * land_count)) - rock_cells, min_cells * forest_count)
	var forest_sizes: Array[int] = []
	var centres: Array[Vector2] = []
	for k in forest_count:
		var target := maxi(min_cells, int(round(float(forest_total) / forest_count * rng.randf_range(0.8, 1.2))))
		for attempt in 6:
			var best := -1
			var best_d := -1.0
			for cand in 40:
				var i := land_idx[rng.randi_range(0, land_idx.size() - 1)]
				if biomes[i] != Style.MEADOW or d_flat[i] < float(s["forest_clear"]):
					continue
				var p := Vector2(x0 + i % nx, z0 + i / nx)
				var dmin := INF
				for q in centres:
					dmin = minf(dmin, p.distance_to(q))
				if dmin > best_d:
					best_d = dmin
					best = i
			if best < 0:
				continue
			var got := _grow_forest(biomes, d_flat, noise, nx, nz, x0, z0, best, target, s)
			if got.size() >= min_cells:
				forest_sizes.append(got.size())
				centres.append(Vector2(x0 + best % nx, z0 + best / nx))
				break
			for i in got:
				biomes[i] = Style.MEADOW
	# No forest border runs straight for more than border_max_run cells: bite notches into the long ones.
	var max_run := int(s["border_max_run"])
	_bite_straight(biomes, nx, nz, Style.FOREST, Style.MEADOW, max_run, land)
	# River: carved after the forests (it takes no forest cells and does not disturb their rng), then the banks are
	# lowered to it by the same 1-level rule.
	var water := PackedByteArray()
	water.resize(total)
	var river := _carve_river(layout, nx, nz, x0, z0, heights, biomes, is_ridge, water, noise, rng, land, coast)
	_relax(heights, is_ridge, land, nx, nz)
	_bite_straight(biomes, nx, nz, Style.FOREST, Style.MEADOW, max_run, land)   # the river cut new forest edges
	var bridge_cells := {}   # Vector2i -> true: corridor cells under water
	for road in layout.roads:
		for c: Vector2i in road["cells"]:
			var wx := c.x - x0
			var wz := c.y - z0
			if wx >= 0 and wz >= 0 and wx < nx and wz < nz and water[wz * nx + wx] == 1:
				bridge_cells[c] = true
	var crossings := count_groups(bridge_cells)
	var touches := false
	for cell: Vector2i in river["cells"]:
		for id in layout.rooms:
			var fp: Rect2i = layout.rooms[id]
			if fp.grow(1).has_point(cell):
				touches = true
	var max_delta := 0
	var max_flat := 0
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if is_flat[i] == 1 and land[i] == 1:
				max_flat = maxi(max_flat, heights[i])
			if ix + 1 < nx and is_ridge[i] + is_ridge[i + 1] == 0 and land[i] + land[i + 1] == 2:
				max_delta = maxi(max_delta, absi(heights[i] - heights[i + 1]))
			if iz + 1 < nz and is_ridge[i] + is_ridge[i + nx] == 0 and land[i] + land[i + nx] == 2:
				max_delta = maxi(max_delta, absi(heights[i] - heights[i + nx]))
	var depth: float = s["slab_depth"]
	var lip: float = s["slab_lip"]
	var soil_col := Style.soil_color()
	var bottom := -depth
	# Screen-right of the map's first view: faces turned towards it get the dark (right) light.
	var yaw := deg_to_rad(Stage3D.CAM_START_YAW + Style.VIEW_YAW_OFFSET)
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Water tops are their own surface with a flat unshaded material: no vertex light, no checker.
	var st_water := SurfaceTool.new()
	st_water.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iz in nz:
		for ix in nx:
			if land[iz * nx + ix] == 0:
				continue   # outside the mask: no block, plain background
			var bi := biomes[iz * nx + ix]
			var wet := water[iz * nx + ix] == 1
			var face_c := Style.water_side_color() if wet else Style.face_color(bi)
			var y := heights[iz * nx + ix] * step
			var xa := float(x0 + ix) - 0.5
			var za := float(z0 + iz) - 0.5
			var xb := xa + 1.0
			var zb := za + 1.0
			if wet:
				_quad(st_water, Vector3(xa, y, za), Vector3(xb, y, za), Vector3(xa, y, zb), Vector3(xb, y, zb),
						Vector3.UP, Style.water_color())
			else:
				_quad(st, Vector3(xa, y, za), Vector3(xb, y, za), Vector3(xa, y, zb), Vector3(xb, y, zb),
						Vector3.UP, _lit(Style.top_color(bi, posmod(x0 + ix + z0 + iz, 2) == 1, heights[iz * nx + ix]), Style.LIGHT_TOP))
			# Faces on the 4 sides: the slab's edge gets the two-band wall, a lower neighbour a one-band step.
			for dir in DIRS:
				var jx: int = ix + dir.x
				var jz: int = iz + dir.z
				var out := Vector3(dir.x, 0, dir.z)
				var f := Style.LIGHT_LEFT if out.dot(right) < 0.0 else Style.LIGHT_RIGHT
				var a: Vector3
				var b: Vector3
				if dir.z < 0:
					a = Vector3(xb, 0.0, za)
					b = Vector3(xa, 0.0, za)
				elif dir.z > 0:
					a = Vector3(xa, 0.0, zb)
					b = Vector3(xb, 0.0, zb)
				elif dir.x < 0:
					a = Vector3(xa, 0.0, za)
					b = Vector3(xa, 0.0, zb)
				else:
					a = Vector3(xb, 0.0, zb)
					b = Vector3(xb, 0.0, za)
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz or land[jz * nx + jx] == 0:
					_wall(st, a, b, y, maxf(y - lip, bottom), bottom, out, _lit(face_c, f), _lit(soil_col, f))
				else:
					var ny := heights[jz * nx + jx] * step
					if ny < y:
						_quad(st, Vector3(a.x, y, a.z), Vector3(b.x, y, b.z), Vector3(a.x, ny, a.z), Vector3(b.x, ny, b.z),
								out, _lit(face_c, f))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED   # the light is baked into the vertex colours
	st.set_material(mat)
	# Water: flat, unshaded, one colour. No vertex colours, so the baked light never touches it.
	var water_mat := StandardMaterial3D.new()
	water_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water_mat.albedo_color = Style.water_color()
	water_mat.vertex_color_use_as_albedo = false
	st_water.set_material(water_mat)
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = "Slab"
	var slab_mesh := st.commit()
	if water.has(1):
		st_water.commit(slab_mesh)   # appended as the last surface; skipped when the map has no river
	mesh_node.mesh = slab_mesh
	var heights_max := 0
	var n_meadow := 0
	var n_water := 0
	for i in total:
		n_water += water[i]
		heights_max = maxi(heights_max, heights[i])
		if biomes[i] == Style.MEADOW:
			n_meadow += 1
	var root := Terrain.new()
	root.name = "OverworldTerrain"
	root.biomes = biomes
	root.water = water
	root.ridge = is_ridge
	root.land = land
	root.levels = heights
	root.x0 = x0
	root.z0 = z0
	root.nx = nx
	root.nz = nz
	root.set_meta("levels", heights)
	root.set_meta("x0", x0)
	root.set_meta("z0", z0)
	root.set_meta("nx", nx)
	root.set_meta("nz", nz)
	root.set_meta("slab_level", lv_min)
	root.set_meta("bridge_cells", bridge_cells)
	root.set_meta("river_crossings", crossings)
	root.set_meta("land", land)
	# The outer box of the land (walls included), not of the grid: the camera framing and the mist read it.
	root.set_meta("min", Vector3(x0 + land_box.position.x - 0.5, bottom, z0 + land_box.position.y - 0.5))
	root.set_meta("max", Vector3(x0 + land_box.end.x - 0.5, float(heights_max) * step, z0 + land_box.end.y - 0.5))
	root.add_child(mesh_node)
	print("slab: %d x %d cells (grid)" % [nx, nz])
	print("land: %d cells, %.1f%% of the old rectangle (%d cells)" % [land_count, 100.0 * land_count / old_cells, old_cells])
	print("land components: %d (must be 1)" % coast["components"])
	print("min distance room/corridor cell to coast: %.2f cells (must be >= 3)" % coast["min_coast"])
	print("necks removed: %d (%d cells); specks removed: %d pieces (%d cells); holes filled: %d cells; land cells on the grid border: %d" % [
			coast["necks"], coast["neck_cells"], coast["specks"], coast["speck_cells"], coast["holes"], coast["border_land"]])
	print("height: max neighbour delta %d (ridge pairs excluded), max level on room/corridor cells %d" % [max_delta, max_flat])
	print("biomes: meadow %.1f%% of land, %d forests, sizes %s" % [100.0 * n_meadow / land_count, forest_sizes.size(), str(forest_sizes)])
	_print_massifs(massif, heights, nx, nz, x0, z0, land_count, biomes, land)
	_name_regions(root, seed ^ Style.NOISE_SALT ^ REGION_SALT)
	if river["cells"].is_empty():
		print("river: none (no route found)")
	else:
		print("river: %d cells, source level %d, mouth level %d, width %d -> %d, max offset from guide %.1f" % [
				river["cells"].size(), river["level_first"], river["level_last"], RIVER_WIDTH_SOURCE, RIVER_WIDTH_LOWER, river["max_dev"]])
	print("river crossings: %d" % crossings)
	var wc := Style.water_color()
	print("water: %d cells, top rgb (%d, %d, %d) = #%s" % [n_water, roundi(wc.r * 255.0), roundi(wc.g * 255.0), roundi(wc.b * 255.0), wc.to_html(false)])
	print("touches room: %s" % str(touches).to_lower())
	return root
## Step 2a: land and heights from OverworldIsland (island mask + terraces). The island sees only a grid size and the seed;
## `layout.bounds` is used here, and only here, to size and place the grid so the old rooms still lie on land. No Slab mesh
## (needs the voxel terrain), no massifs, forests, river or flattening yet: one biome, no water, heights as generated.
## Same contract as build(): biomes, water, ridge, land, levels, region_ids, meta levels / x0 / z0 / nx / nz / slab_level /
## bridge_cells / river_crossings / land / min / max. Extra: Terrain.heights_vox.
@warning_ignore("shadowed_global_identifier", "integer_division")
static func _build_island(layout: Layout.OverworldLayout, seed: int, s: Dictionary) -> Terrain:
	var half := layout.bounds.size * 0.5
	var a := maxf(Style.ISLAND_FIT * half.x, Style.ISLAND_FIT * half.y * Style.ISLAND_ASPECT)
	var gx := maxi(ceili(2.0 * a / Style.ISLAND_FILL), 16)
	var gz := maxi(ceili(float(gx) / Style.ISLAND_ASPECT), 16)
	var centre := layout.bounds.get_center()
	var gx0 := roundi(centre.x - (gx - 1) * 0.5)
	var gz0 := roundi(centre.y - (gz - 1) * 0.5)
	var isl := OverworldIsland.build(gx, gz, seed)
	var nx := isl.nx
	var nz := isl.nz
	var x0 := gx0 + isl.crop_origin.x
	var z0 := gz0 + isl.crop_origin.y
	var total := nx * nz
	var step := Stage3D.STEP
	var level_vox := roundi(step / OverworldVoxel.VOXEL_SIZE)
	var levels := PackedInt32Array()
	levels.resize(total)
	var biomes := PackedByteArray()
	biomes.resize(total)
	var max_level := 0
	for i in total:
		if isl.land[i] == 1:
			levels[i] = (isl.heights_vox[i] + level_vox - 1) / level_vox   # ceil: tokens never sink into the ground
			biomes[i] = Style.MEADOW
			max_level = maxi(max_level, levels[i])
		else:
			levels[i] = -1
			biomes[i] = Style.NONE
	var root := Terrain.new()
	root.name = "OverworldTerrain"
	root.biomes = biomes
	root.water = isl.water if isl.water.size() == total else PackedByteArray()
	if root.water.size() != total:
		root.water.resize(total)
	root.surface = isl.surface_mat
	root.water_kind = isl.water_kind
	root.rivers = isl.rivers
	root.ponds = isl.ponds
	root.ridge = PackedByteArray()
	root.ridge.resize(total)
	root.land = isl.land
	root.levels = levels
	root.heights_vox = isl.heights_vox
	root.x0 = x0
	root.z0 = z0
	root.nx = nx
	root.nz = nz
	root.set_meta("levels", levels)
	root.set_meta("x0", x0)
	root.set_meta("z0", z0)
	root.set_meta("nx", nx)
	root.set_meta("nz", nz)
	root.set_meta("slab_level", int(s["slab_level"]))
	# Corridor cells under water (old layout, still placed first): the decor spans them with plank bridges.
	var bridge_cells := {}
	for road in layout.roads:
		for c: Vector2i in road["cells"]:
			var wx := c.x - x0
			var wz := c.y - z0
			if wx >= 0 and wz >= 0 and wx < nx and wz < nz and root.water[wz * nx + wx] == 1:
				bridge_cells[c] = true
	root.set_meta("bridge_cells", bridge_cells)
	root.set_meta("river_crossings", count_groups(bridge_cells))
	root.set_meta("land", isl.land)
	# Step 3b: the underside hangs below the old slab bottom; min.y covers its lowest strand so the camera frames it.
	var und = UndersideScript.build(isl.land, nx, nz, roundi(1.0 / OverworldVoxel.VOXEL_SIZE), roundi(float(s["slab_depth"]) / OverworldVoxel.VOXEL_SIZE))
	und.print_summary()
	root.underside = und
	root.set_meta("min", Vector3(x0 + isl.box.position.x - 0.5, -float(und.base_vox) * OverworldVoxel.VOXEL_SIZE, z0 + isl.box.position.y - 0.5))
	root.set_meta("max", Vector3(x0 + isl.box.end.x - 0.5, float(max_level) * step, z0 + isl.box.end.y - 0.5))
	root.mesa_ids = isl.mesa_ids
	root.region_kinds = isl.region_kinds
	root.region_ids = isl.region_ids
	for n in isl.region_names:
		root.region_names.append(n)
	root.set_meta("mesa_ids", isl.mesa_ids)
	root.set_meta("region_kinds", isl.region_kinds)
	isl.print_summary()
	return root
## --- massifs ---------------------------------------------------------------------------------------
## Raises the massifs into `heights` / `biomes` / `is_ridge` and returns {rock_cells, comps (Array of PackedInt32Array
## cell indices, one per massif), peaks (Array[int]), main (index into comps), dmax, max_delta}.
## One main range: a band 8-12 cells deep along the boss (east) edge of the slab, tapering at both ends. Plus 2-3 smaller
## massifs elsewhere. The outline of each is wobbled by ridged noise (seed ^ NOISE_SALT), and no massif cell lies within
## massif_clear of a room or corridor cell (that distance is the blend zone, so rooms and corridors stay flat level 1).
## The footprint is fitted to a rock share of all cells, then a distance transform from the outline gives every cell its
## depth inside the massif; height = foot level + depth / step (1.5-2 cells per level, fitted so the deepest cell reaches
## the summit level), plus ridged noise, capped at 5-6. Every cell of a footprint is rock.
static func _raise_massifs(s: Dictionary, nx: int, nz: int, x0: int, z0: int, d_flat: PackedFloat32Array,
		heights: PackedInt32Array, biomes: PackedByteArray, is_ridge: PackedByteArray, rng: RandomNumberGenerator,
		seed: int, land: PackedByteArray, coast: Dictionary) -> Dictionary:
	var total := nx * nz
	# Land only: the main range runs along the east shoreline of each row, the rock share is a share of the land cells.
	var east_ix: PackedInt32Array = coast["east_ix"]
	var box: Rect2i = coast["box"]
	var land_count: int = coast["count"]
	var foot := int(s["massif_foot_level"])
	var ridged := FastNoiseLite.new()
	ridged.seed = seed ^ Style.NOISE_SALT
	ridged.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ridged.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	ridged.fractal_octaves = int(s["massif_octaves"])
	ridged.frequency = float(s["massif_freq"])
	# Three independent samples of the ridged noise per cell, each in -1..1: outline, summit wobble, summit cap.
	var edge_n := PackedFloat32Array()
	var lvl_n := PackedFloat32Array()
	var cap_n := PackedFloat32Array()
	edge_n.resize(total)
	lvl_n.resize(total)
	cap_n.resize(total)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			var px := float(x0 + ix)
			var pz := float(z0 + iz)
			edge_n[i] = (clampf(ridged.get_noise_2d(px, pz) * 0.5 + 0.5, 0.0, 1.0) - 0.5) * 2.0
			lvl_n[i] = (clampf(ridged.get_noise_2d(px + 400.0, pz) * 0.5 + 0.5, 0.0, 1.0) - 0.5) * 2.0
			cap_n[i] = (clampf(ridged.get_noise_2d(px, pz + 700.0) * 0.5 + 0.5, 0.0, 1.0) - 0.5) * 2.0
	var clear: float = s["massif_clear"]
	var amp: float = s["massif_edge_amp"]
	var depth := float(rng.randi_range(int(s["massif_depth_min"]), int(s["massif_depth_max"])))
	var zc := float(z0 + box.position.y) + float(box.size.y - 1) * 0.5 + rng.randf_range(-3.0, 3.0)
	# Smaller massifs: discs placed west of the main range, away from each other, mostly outside the blend zone.
	var want := rng.randi_range(int(s["massif_small_min"]), int(s["massif_small_max"]))
	var smalls: Array[Vector3] = []   # (x, z, r)
	var x_limit := float(x0 + box.end.x - 1) + 0.5 - depth - amp - 2.0
	var tries := 0
	while smalls.size() < want and tries < 800:
		tries += 1
		var r := rng.randf_range(s["massif_small_r_min"], s["massif_small_r_max"])
		var x_lo := float(x0 + box.position.x) + r * 0.5
		var z_lo := float(z0 + box.position.y) + r * 0.5
		var z_hi := float(z0 + box.end.y - 1) - r * 0.5
		var c := Vector2(rng.randf_range(x_lo, x_limit - r * 1.3), rng.randf_range(z_lo, z_hi))
		if c.x < x_lo or c.x > x_limit - r * 1.3 or c.y < z_lo or c.y > z_hi:
			continue
		var ok := true
		for o in smalls:
			if c.distance_to(Vector2(o.x, o.y)) < r + o.z + 4.0:
				ok = false
		if not ok:
			continue
		var inside := 0
		var free := 0
		for iz in range(maxi(0, floori(c.y - r) - z0), mini(nz - 1, ceili(c.y + r) - z0) + 1):
			for ix in range(maxi(0, floori(c.x - r) - x0), mini(nx - 1, ceili(c.x + r) - x0) + 1):
				if Vector2(x0 + ix, z0 + iz).distance_to(c) <= r:
					inside += 1
					if d_flat[iz * nx + ix] >= clear and land[iz * nx + ix] == 1:
						free += 1
		if inside == 0 or float(free) / inside < 0.6:
			continue
		smalls.append(Vector3(c.x, c.y, r))
	var mp := {"nx": nx, "nz": nz, "x0": x0, "z0": z0, "d_flat": d_flat, "edge_n": edge_n, "amp": amp, "clear": clear,
			"depth": depth, "zc": zc, "taper": float(s["massif_taper"]), "smalls": smalls, "max_run": int(s["border_max_run"]),
			"land": land, "east_ix": east_ix, "half_base": float(box.size.y - 1) * 0.5 - 1.0}
	# Fit the footprint to the rock share. The main range keeps at least massif_len_min of the edge: when that much plus
	# the small massifs is too much, the small ones give way first (the last one is dropped down to the minimum count,
	# then they shrink down to massif_small_scale_min). What is left over is bisected on the main range's length.
	var target := rng.randf_range(s["rock_share_min"], s["rock_share_max"])
	var len_min: float = s["massif_len_min"]
	var small_scale := 1.0
	while _mask_count(_massif_mask(mp, len_min, small_scale)) > target * land_count:
		if smalls.size() > int(s["massif_small_min"]):
			smalls.pop_back()
		elif small_scale > float(s["massif_small_scale_min"]):
			small_scale = maxf(float(s["massif_small_scale_min"]), small_scale * 0.9)
		else:
			break
	var len_scale := 1.0
	if _mask_count(_massif_mask(mp, 1.0, small_scale)) > target * land_count:
		var lo := len_min
		var hi := 1.0
		for it in 8:
			var mid := (lo + hi) * 0.5
			if _mask_count(_massif_mask(mp, mid, small_scale)) > target * land_count:
				hi = mid
			else:
				lo = mid
		len_scale = lo
	var mask := _massif_mask(mp, len_scale, small_scale)
	# Massifs = 4-way connected patches; patches under massif_min_cells are dropped.
	var comp := PackedInt32Array()
	comp.resize(total)
	comp.fill(-1)
	var comps: Array[PackedInt32Array] = []
	for start in total:
		if mask[start] == 0 or comp[start] != -1:
			continue
		var cells := PackedInt32Array([start])
		comp[start] = -2
		var head := 0
		while head < cells.size():
			var cur := cells[head]
			head += 1
			var cx := cur % nx
			var cz := cur / nx
			for dir in DIRS:
				var jx: int = cx + dir.x
				var jz: int = cz + dir.z
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz:
					continue
				var j := jz * nx + jx
				if mask[j] == 1 and comp[j] == -1:
					comp[j] = -2
					cells.append(j)
		if cells.size() < int(s["massif_min_cells"]):
			for i in cells:
				mask[i] = 0
			continue
		for i in cells:
			comp[i] = comps.size()
		comps.append(cells)
	# Depth inside the footprint (cells to the nearest non-massif cell; the slab edge counts as inside): chamfer pass.
	var dist := PackedFloat32Array()
	dist.resize(total)
	for i in total:
		dist[i] = INF if mask[i] == 1 or land[i] == 0 else 0.0   # the coast counts as inside, like the old slab edge
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if mask[i] == 0:
				continue
			var best := dist[i]
			if ix > 0:
				best = minf(best, dist[i - 1] + 1.0)
			if iz > 0:
				best = minf(best, dist[i - nx] + 1.0)
				if ix > 0:
					best = minf(best, dist[i - nx - 1] + 1.4142)
				if ix < nx - 1:
					best = minf(best, dist[i - nx + 1] + 1.4142)
			dist[i] = best
	for iz in range(nz - 1, -1, -1):
		for ix in range(nx - 1, -1, -1):
			var i := iz * nx + ix
			if mask[i] == 0:
				continue
			var best := dist[i]
			if ix < nx - 1:
				best = minf(best, dist[i + 1] + 1.0)
			if iz < nz - 1:
				best = minf(best, dist[i + nx] + 1.0)
				if ix < nx - 1:
					best = minf(best, dist[i + nx + 1] + 1.4142)
				if ix > 0:
					best = minf(best, dist[i + nx - 1] + 1.4142)
			dist[i] = best
	var peak_lo := int(s["massif_peak_min"])
	var peak_hi := int(s["massif_peak_max"])
	var lvl_amp: float = s["massif_level_noise"]
	var peaks: Array[int] = []
	var kept: Array[PackedInt32Array] = []
	var rock_cells := 0
	var dropped := 0
	var main := -1
	for k in comps.size():
		var dmax := 0.0
		var touches_east := false
		for i in comps[k]:
			if dist[i] != INF:
				dmax = maxf(dmax, dist[i])
			if east_ix[i / nx] >= 0 and i % nx >= east_ix[i / nx] - 1:
				touches_east = true
		# Cells per level, fitted so the deepest cell lands half way between peak_lo and peak_lo + 1 above the foot.
		var step := clampf((dmax - 1.0) / (float(peak_lo - foot) + 0.5), float(s["massif_step_min"]), float(s["massif_step_max"]))
		var lvs := PackedInt32Array()
		var peak := 0
		for i in comps[k]:
			var d := minf(dist[i], 99.0)
			var h_f := (d - 1.0) / step + lvl_n[i] * lvl_amp
			var cap := peak_lo + (1 if cap_n[i] > 0.1 and peak_hi > peak_lo else 0)
			var lv := clampi(foot + floori(h_f + 0.5), foot, cap)
			lvs.append(lv)
			peak = maxi(peak, lv)
		# A fragment the blend zone cut too thin to reach the summit levels is not a massif: dropped.
		if peak < peak_lo:
			for i in comps[k]:
				mask[i] = 0
			dropped += 1
			continue
		for n in comps[k].size():
			var i := comps[k][n]
			heights[i] = lvs[n]
			biomes[i] = Style.ROCK
			is_ridge[i] = 1
		peaks.append(peak)
		kept.append(comps[k])
		rock_cells += comps[k].size()
		if touches_east and (main < 0 or comps[k].size() > kept[main].size()):
			main = kept.size() - 1
	comps = kept
	if main < 0 and not comps.is_empty():
		main = 0
		for k in comps.size():
			if comps[k].size() > comps[main].size():
				main = k
	# Largest height step between 4-way neighbours that are both massif cells.
	var max_delta := 0
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			if mask[i] == 0:
				continue
			if ix + 1 < nx and mask[i + 1] == 1:
				max_delta = maxi(max_delta, absi(heights[i] - heights[i + 1]))
			if iz + 1 < nz and mask[i + nx] == 1:
				max_delta = maxi(max_delta, absi(heights[i] - heights[i + nx]))
	return {"rock_cells": rock_cells, "comps": comps, "peaks": peaks, "main": main, "max_delta": max_delta,
			"len_scale": len_scale, "small_scale": small_scale, "depth": depth, "dropped": dropped}
static func _mask_count(mask: PackedByteArray) -> int:
	var n := 0
	for v in mask:
		n += v
	return n
## Footprint of the main range (length scaled by `len_scale`) and the small massifs (radius scaled by `small_scale`),
## minus the blend zone, with the long straight outline stretches bitten out.
static func _massif_mask(mp: Dictionary, len_scale: float, small_scale: float) -> PackedByteArray:
	var nx: int = mp["nx"]
	var nz: int = mp["nz"]
	var x0: int = mp["x0"]
	var z0: int = mp["z0"]
	var d_flat: PackedFloat32Array = mp["d_flat"]
	var edge_n: PackedFloat32Array = mp["edge_n"]
	var amp: float = mp["amp"]
	var clear: float = mp["clear"]
	var depth: float = mp["depth"]
	var taper: float = mp["taper"]
	var smalls: Array = mp["smalls"]
	var land: PackedByteArray = mp["land"]
	var east_ix: PackedInt32Array = mp["east_ix"]
	var half: float = float(mp["half_base"]) * len_scale
	var zs: float = float(mp["zc"]) - half
	var ze: float = float(mp["zc"]) + half
	var mask := PackedByteArray()
	mask.resize(nx * nz)
	for iz in nz:
		var z := float(z0 + iz)
		var tp := smoothstep(0.0, taper, minf(z - zs, ze - z))
		if east_ix[iz] < 0:
			continue   # no land in this row
		var x_edge := float(x0 + east_ix[iz]) + 0.5   # the east shoreline of this row
		for ix in nx:
			var i := iz * nx + ix
			if land[i] == 0 or d_flat[i] < clear:
				continue
			var x := float(x0 + ix)
			var inside := tp > 0.0 and (x_edge - x) < depth * tp + edge_n[i] * amp
			if not inside:
				for o: Vector3 in smalls:
					var r := o.z * small_scale
					if Vector2(x, z).distance_to(Vector2(o.x, o.y)) < r + edge_n[i] * r * 0.3:
						inside = true
						break
			if inside:
				mask[i] = 1
	_bite_straight(mask, nx, nz, 1, 0, int(mp["max_run"]), land)
	return mask
## Straight stretches of a border between two different values of `cls`, as dictionaries {horiz, line, start, len,
## first_is_target}: a stretch is a run of 4-way neighbour pairs along one row (horiz) or column that are all the same
## pair of values, `len` pairs long, `first` being the lower-index cell of each pair. With target >= 0 only pairs that
## hold that value, with min_len 0 every pair counts; only runs longer than min_len are returned.
static func _border_runs(cls: PackedByteArray, nx: int, nz: int, target: int, min_len: int, land := PackedByteArray()) -> Array:
	var out: Array = []
	for horiz in [true, false]:
		var lines := nz - 1 if horiz else nx - 1
		var span := nx if horiz else nz
		for line in lines:
			var run := 0
			var pa := -1
			var pb := -1
			for k in span:
				var ia := line * nx + k if horiz else k * nx + line
				var ib := ia + nx if horiz else ia + 1
				var a := cls[ia]
				var b := cls[ib]
				var hit := a != b and (target < 0 or a == target or b == target)
				if hit and not land.is_empty() and (land[ia] == 0 or land[ib] == 0):
					hit = false   # the coast is not a biome border
				if hit and run > 0 and a == pa and b == pb:
					run += 1
				else:
					if run > min_len:
						out.append({"horiz": horiz, "line": line, "start": k - run, "len": run, "first_is_target": pa == target})
					run = 1 if hit else 0
					pa = a
					pb = b
			if run > min_len:
				out.append({"horiz": horiz, "line": line, "start": span - run, "len": run, "first_is_target": pa == target})
	return out
## Longest straight border between any two values of `cls` (the slab edge is not a border).
static func longest_border(cls: PackedByteArray, nx: int, nz: int, land := PackedByteArray()) -> int:
	var best := 0
	for r: Dictionary in _border_runs(cls, nx, nz, -1, 0, land):
		best = maxi(best, r["len"])
	return best
## Bites notches out of every border stretch of the `target` value longer than `max_run`: at the middle of the stretch the
## 3 border cells and the one behind the centre one change to `fallback`. Repeats until no stretch is too long.
static func _bite_straight(cls: PackedByteArray, nx: int, nz: int, target: int, fallback: int, max_run: int, land := PackedByteArray()) -> void:
	for round_i in 24:
		var runs := _border_runs(cls, nx, nz, target, max_run, land)
		if runs.is_empty():
			return
		for r: Dictionary in runs:
			var line: int = r["line"]
			var m: int = r["start"] + int(r["len"]) / 2
			var first: bool = r["first_is_target"]
			var back := -1 if first else 1   # towards the inside of the target side
			var row := line if first else line + 1
			for k in range(m - 1, m + 2):
				var ci := row * nx + k if r["horiz"] else k * nx + row
				if cls[ci] == target:
					cls[ci] = fallback
			var inner := row + back
			if inner >= 0 and inner < (nz if r["horiz"] else nx):
				var cj := inner * nx + m if r["horiz"] else m * nx + inner
				if cls[cj] == target:
					cls[cj] = fallback
## Prints the massif report: count, cells and peak of each, rock share, the longest straight border, and one row of
## heights through the main range, cell by cell.
static func _print_massifs(info: Dictionary, heights: PackedInt32Array, nx: int, nz: int, x0: int, z0: int, total: int,
		biomes: PackedByteArray, land: PackedByteArray) -> void:
	var comps: Array = info["comps"]
	var peaks: Array = info["peaks"]
	print("massifs: %d (main range = #%d), rock share %.1f%% of land (%d of %d cells)" % [comps.size(), int(info["main"]) + 1,
			100.0 * float(info["rock_cells"]) / total, info["rock_cells"], total])
	for k in comps.size():
		print("  massif %d%s: %d cells, peak level %d" % [k + 1, " (main)" if k == int(info["main"]) else "", comps[k].size(), peaks[k]])
	print("massif neighbour height step inside a massif: max %d levels; fit: main length x%.2f, small x%.2f, depth %d, %d thin fragments dropped" % [
			info["max_delta"], info["len_scale"], info["small_scale"], int(info["depth"]), info["dropped"]])
	print("longest straight biome border: %d cells (limit %d)" % [longest_border(biomes, nx, nz, land), Style.GRASSLAND["border_max_run"]])
	if int(info["main"]) >= 0:
		var cells: PackedInt32Array = comps[int(info["main"])]
		var sum_z := 0
		for i in cells:
			sum_z += i / nx
		var row := int(round(float(sum_z) / cells.size()))
		var parts := PackedStringArray()
		for ix in nx:
			parts.append(str(heights[row * nx + ix]))
		print("main range row z=%d, heights cell by cell from x=%d to x=%d: %s" % [z0 + row, x0, x0 + nx - 1, " ".join(parts)])
static func _noise(noise_seed: int, freq: float, octaves: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_type = FastNoiseLite.FRACTAL_FBM if octaves > 1 else FastNoiseLite.FRACTAL_NONE
	n.fractal_octaves = octaves
	return n
## Marks cell `c` flat and lowers d_flat to the distance to it for every cell within `reach`.
static func _mark_flat(is_flat: PackedByteArray, d_flat: PackedFloat32Array, nx: int, nz: int, x0: int, z0: int,
		c: Vector2i, reach: int) -> void:
	var cx := c.x - x0
	var cz := c.y - z0
	if cx < 0 or cz < 0 or cx >= nx or cz >= nz:
		return
	is_flat[cz * nx + cx] = 1
	for iz in range(maxi(0, cz - reach), mini(nz - 1, cz + reach) + 1):
		for ix in range(maxi(0, cx - reach), mini(nx - 1, cx + reach) + 1):
			var d := Vector2(ix - cx, iz - cz).length()
			var i := iz * nx + ix
			if d < d_flat[i]:
				d_flat[i] = d
## Lowers the higher of two neighbouring cells until every 4-way pair differs by at most 1 level (ridge cells are
## never lowered; flat cells sit at level 1 already and are only ever lowered by the river). Non-land cells are ignored.
static func _relax(heights: PackedInt32Array, is_ridge: PackedByteArray, land: PackedByteArray, nx: int, nz: int) -> void:
	var changed := true
	while changed:
		changed = false
		for iz in nz:
			for ix in nx:
				var i := iz * nx + ix
				if is_ridge[i] == 1 or land[i] == 0:
					continue
				for dir in DIRS:
					var jx: int = ix + dir.x
					var jz: int = iz + dir.z
					if jx < 0 or jz < 0 or jx >= nx or jz >= nz or land[jz * nx + jx] == 0:
						continue
					var nb := heights[jz * nx + jx]
					if heights[i] > nb + 1:
						heights[i] = nb + 1
						changed = true
## Number of 4-way connected groups among the cells (Vector2i keys) of `cells`.
static func count_groups(cells: Dictionary) -> int:
	var seen := {}
	var groups := 0
	for c: Vector2i in cells:
		if seen.has(c):
			continue
		groups += 1
		var stack: Array[Vector2i] = [c]
		seen[c] = true
		while not stack.is_empty():
			var cur: Vector2i = stack.pop_back()
			for dir in DIRS:
				var nb := Vector2i(cur.x + dir.x, cur.y + dir.z)
				if cells.has(nb) and not seen.has(nb):
					seen[nb] = true
					stack.append(nb)
	return groups
## true when (ix, iz) is inside the slab and holds river water.
static func _wet_at(water: PackedByteArray, nx: int, nz: int, ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < nx and iz < nz and water[iz * nx + ix] == 1
## Carves the river into `heights`, `biomes` (water reads as meadow) and `water` (1 = river cell). The centre line is
## an A* path over grid indices from the ridge foot (the west-most ridge cell of a row, one cell further west) to the
## north or south slab edge, costing: 1 per step, extra on corridors and rock, extra for distance from a wandering
## line around the straight guide from source to mouth, and never through a cell within RIVER_ROOM_CLEAR of a room
## footprint or on the ridge. The lower half of the path gets a second cell beside it. Each path step takes the level
## (lowest ground beside it) - 1, never higher than the step before. Returns {cells: Array[Vector2i] (layout cells),
## max_dev, level_first, level_last}; cells is empty when no route exists.
static func _carve_river(layout: Layout.OverworldLayout, nx: int, nz: int, x0: int, z0: int, heights: PackedInt32Array,
		biomes: PackedByteArray, is_ridge: PackedByteArray, water: PackedByteArray, noise: FastNoiseLite,
		rng: RandomNumberGenerator, land: PackedByteArray, coast: Dictionary) -> Dictionary:
	var out := {"cells": [] as Array[Vector2i], "max_dev": 0.0, "level_first": 0, "level_last": 0}
	var total := nx * nz
	var east_ix: PackedInt32Array = coast["east_ix"]
	var box: Rect2i = coast["box"]
	# Blocked: near a room footprint, ridge, or not land. Corridor cells are open but costly.
	var blocked := PackedByteArray()
	blocked.resize(total)
	for id in layout.rooms:
		var fp: Rect2i = layout.rooms[id]
		for iz in range(maxi(0, fp.position.y - RIVER_ROOM_CLEAR - z0), mini(nz - 1, fp.end.y - 1 + RIVER_ROOM_CLEAR - z0) + 1):
			for ix in range(maxi(0, fp.position.x - RIVER_ROOM_CLEAR - x0), mini(nx - 1, fp.end.x - 1 + RIVER_ROOM_CLEAR - x0) + 1):
				blocked[iz * nx + ix] = 1
	var corridor := PackedByteArray()
	corridor.resize(total)
	for road in layout.roads:
		for c: Vector2i in road["cells"]:
			var cx := c.x - x0
			var cz := c.y - z0
			if cx >= 0 and cz >= 0 and cx < nx and cz < nz:
				corridor[cz * nx + cx] = 1
	for i in total:
		if is_ridge[i] == 1 or land[i] == 0:
			blocked[i] = 1
	# Source: rows from the middle of the layout outwards; the cell just west of the main range's foot in that row (the
	# range runs to the east shoreline). Without a main range, 3 cells in from the east shoreline of the row.
	var zc := clampi(roundi(layout.bounds.get_center().y) - z0 + rng.randi_range(-3, 3), 2, nz - 3)
	var sx := -1
	var sz := -1
	for pass_i in 2:
		for k in nz:
			var iz := zc + ((k + 1) / 2 if k % 2 == 1 else -(k / 2))
			if iz < 2 or iz > nz - 3:
				continue
			var ex := east_ix[iz]
			if ex < 0:
				continue
			var cand := -1
			if pass_i == 0:
				# From the east shoreline: if that cell is massif, walk west to the first cell that is not.
				if is_ridge[iz * nx + ex] == 1:
					var ix := ex
					while ix >= 0 and is_ridge[iz * nx + ix] == 1:
						ix -= 1
					cand = ix
			else:
				cand = ex - 3
			if cand >= 2 and blocked[iz * nx + cand] == 0:
				sx = cand
				sz = iz
				break
		if sx >= 0:
			break
	if sx < 0:
		push_warning("OverworldTerrain: no river source found")
		return out
	# Mouth: the shoreline cell nearest to the point where the old river would have left the slab: the north or south
	# edge row of the land, RIVER_REACH of the land's width west of the source. Nearest first; the next one is tried when
	# a route is blocked.
	var north := rng.randf() < 0.5
	var mz := box.position.y if north else box.end.y - 1
	var mx := clampi(sx - int(box.size.x * RIVER_REACH), 2, nx - 3)
	var shore: Array = []   # [squared distance to the mouth point, grid index]
	for i in total:
		if land[i] == 0 or blocked[i] == 1:
			continue
		var ix := i % nx
		var iz := i / nx
		var coastal := false
		for dir in DIRS:
			var jx: int = ix + dir.x
			var jz: int = iz + dir.z
			if jx < 0 or jz < 0 or jx >= nx or jz >= nz or land[jz * nx + jx] == 0:
				coastal = true
				break
		if coastal:
			shore.append([(ix - mx) * (ix - mx) + (iz - mz) * (iz - mz), i])
	shore.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var path: Array[Vector2i] = []
	var gdir := Vector2.ZERO
	for k in mini(shore.size(), RIVER_MOUTH_TRIES):
		var target: int = shore[k][1]
		var to_mouth := Vector2(target % nx - sx, target / nx - sz)
		if to_mouth.length() < 1.0:
			continue
		path = _river_path(nx, nz, sx, sz, target, to_mouth.normalized(), noise, blocked, corridor, biomes)
		if not path.is_empty():
			gdir = to_mouth.normalized()
			break
	if path.is_empty():
		push_warning("OverworldTerrain: no river route found")
		return out
	# Cells per step: the centre line, plus one beside it in the lower half (always the same side if it is free).
	var side := 1 if rng.randf() < 0.5 else -1
	var half := path.size() / 2
	var step_cells: Array = []   # per step: Array[int] of grid indices
	var marked := {}
	for k in path.size():
		var p := path[k]
		var cells_k: Array[int] = [p.y * nx + p.x]
		marked[cells_k[0]] = true
		if RIVER_WIDTH_LOWER > RIVER_WIDTH_SOURCE and k >= half:
			var d := path[mini(k + 1, path.size() - 1)] - path[maxi(k - 1, 0)]
			var across := Vector2i(0, 1) if absi(d.x) >= absi(d.y) else Vector2i(1, 0)
			for sgn in [side, -side]:
				var q: Vector2i = p + across * sgn
				if q.x < 1 or q.x > nx - 2 or q.y < 0 or q.y >= nz:
					continue
				var qi := q.y * nx + q.x
				if blocked[qi] == 1 or marked.has(qi):
					continue
				cells_k.append(qi)
				marked[qi] = true
				break
		step_cells.append(cells_k)
	# Levels from the ground as it was before carving: lowest ground beside the step, minus 1, never above upstream.
	var levels: Array[int] = []
	var prev := 1 << 20
	for cells_k: Array in step_cells:
		var low := 1 << 20
		for i: int in cells_k:
			low = mini(low, heights[i])
			var ix := i % nx
			var iz := i / nx
			for dir in DIRS:
				var jx: int = ix + dir.x
				var jz: int = iz + dir.z
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz:
					continue
				var j := jz * nx + jx
				if not marked.has(j) and land[j] == 1:
					low = mini(low, heights[j])
		prev = mini(prev, maxi(low - 1, 0))
		levels.append(prev)
	var cells_out: Array[Vector2i] = []
	for k in step_cells.size():
		for i: int in step_cells[k]:
			heights[i] = levels[k]
			water[i] = 1
			biomes[i] = Style.MEADOW
			cells_out.append(Vector2i(x0 + i % nx, z0 + i / nx))
	var max_dev := 0.0
	for p in path:
		var rel2 := Vector2(p.x - sx, p.y - sz)
		max_dev = maxf(max_dev, absf(rel2.x * gdir.y - rel2.y * gdir.x))
	out["cells"] = cells_out
	out["max_dev"] = max_dev
	out["level_first"] = levels[0]
	out["level_last"] = levels[levels.size() - 1]
	return out
## A* over grid indices from `start` (sx, sz) to the cell `target`, 4-way, never through a blocked cell or the outermost
## columns. Costs: 1 per step, extra on corridors and rock, extra for distance from a wandering line around the straight
## guide `gdir` from the start. Returns the cells from start to target (grid coordinates), empty when no route exists.
static func _river_path(nx: int, nz: int, sx: int, sz: int, target: int, gdir: Vector2, noise: FastNoiseLite,
		blocked: PackedByteArray, corridor: PackedByteArray, biomes: PackedByteArray) -> Array[Vector2i]:
	var total := nx * nz
	var tgx := target % nx
	var tgz := target / nx
	var g := PackedFloat32Array()
	g.resize(total)
	g.fill(INF)
	var came := PackedInt32Array()
	came.resize(total)
	came.fill(-1)
	var closed := PackedByteArray()
	closed.resize(total)
	var start := sz * nx + sx
	var open := PackedInt32Array([start])
	var fs := PackedFloat32Array([0.0])
	g[start] = 0.0
	var found := -1
	while not open.is_empty():
		var m := 0
		for k in fs.size():
			if fs[k] < fs[m]:
				m = k
		var cur := open[m]
		open[m] = open[open.size() - 1]
		fs[m] = fs[fs.size() - 1]
		open.resize(open.size() - 1)
		fs.resize(fs.size() - 1)
		if closed[cur] == 1:
			continue
		closed[cur] = 1
		if cur == target:
			found = cur
			break
		var ux := cur % nx
		var uz := cur / nx
		for dir in DIRS:
			var jx: int = ux + dir.x
			var jz: int = uz + dir.z
			if jx < 1 or jx > nx - 2 or jz < 0 or jz >= nz:
				continue
			var j := jz * nx + jx
			if (blocked[j] == 1 and j != target) or closed[j] == 1:
				continue
			var rel := Vector2(jx - sx, jz - sz)
			var want := clampf(noise.get_noise_2d(RIVER_NOISE_OFFSET, rel.dot(gdir)) * 3.0, -1.0, 1.0) * RIVER_MEANDER
			var step_cost := 1.0 + RIVER_MEANDER_WEIGHT * absf(rel.x * gdir.y - rel.y * gdir.x - want)
			if corridor[j] == 1:
				step_cost += RIVER_CORRIDOR_COST
			if biomes[j] == Style.ROCK:
				step_cost += RIVER_ROCK_COST
			var ng := g[cur] + step_cost
			if ng < g[j]:
				g[j] = ng
				came[j] = cur
				open.append(j)
				fs.append(ng + absi(jx - tgx) + absi(jz - tgz))
	var path: Array[Vector2i] = []
	if found < 0:
		return path
	var at := found
	while at != -1:
		path.append(Vector2i(at % nx, at / nx))
		at = came[at]
	path.reverse()
	return path
## --- land mask -------------------------------------------------------------------------------------
## Builds the land mask (see the header). `is_flat` marks every room footprint and corridor cell. Returns {land
## (PackedByteArray, 1 = land), count, box (Rect2i of grid indices around the land), east_ix (per row: grid x of the
## east-most land cell, -1 for an empty row), components, min_coast (exact distance from a room / corridor cell centre to the
## nearest non-land cell centre), necks (4-way groups of cells peeled as 1-wide), neck_cells, specks (pieces dropped), speck_cells,
## holes (cells filled), border_land (land cells on the grid border; the grid is sized so this is 0)}.
static func _build_land(layout: Layout.OverworldLayout, nx: int, nz: int, x0: int, z0: int, is_flat: PackedByteArray,
		seed: int) -> Dictionary:
	var total := nx * nz
	# d: distance to the nearest room footprint or corridor cell, a two-pass chamfer transform over the grid (1 per side
	# step, SQRT2 per diagonal step), so the radius reads as a round disc and not a diamond.
	var d := PackedFloat32Array()
	d.resize(total)
	for i in total:
		d[i] = 0.0 if is_flat[i] == 1 else INF
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			var best := d[i]
			if ix > 0:
				best = minf(best, d[i - 1] + 1.0)
			if iz > 0:
				best = minf(best, d[i - nx] + 1.0)
				if ix > 0:
					best = minf(best, d[i - nx - 1] + SQRT2)
				if ix < nx - 1:
					best = minf(best, d[i - nx + 1] + SQRT2)
			d[i] = best
	for iz in range(nz - 1, -1, -1):
		for ix in range(nx - 1, -1, -1):
			var i := iz * nx + ix
			var best := d[i]
			if ix < nx - 1:
				best = minf(best, d[i + 1] + 1.0)
			if iz < nz - 1:
				best = minf(best, d[i + nx] + 1.0)
				if ix < nx - 1:
					best = minf(best, d[i + nx + 1] + SQRT2)
				if ix > 0:
					best = minf(best, d[i + nx - 1] + SQRT2)
			d[i] = best
	# Land if d < R0 + n * A. Cells nearer than COAST_FORCE_D are land whatever the noise says.
	var cn := _noise(seed ^ Style.NOISE_SALT, Style.COAST_NOISE_FREQ, Style.COAST_OCTAVES)
	var mid_x := layout.bounds.get_center().x
	var east_x := layout.bounds.end.x
	var land := PackedByteArray()
	land.resize(total)
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			var wx := float(x0 + ix)
			var n := clampf(cn.get_noise_2d(wx + Style.COAST_NOISE_OFFSET, float(z0 + iz)), -1.0, 1.0)
			var radius := Style.COAST_R0 + n * Style.COAST_A + Style.COAST_EAST_BONUS * smoothstep(mid_x, east_x, wx)
			if d[i] < radius or d[i] < Style.COAST_FORCE_D:
				land[i] = 1
	var anchor := -1
	for i in total:
		if is_flat[i] == 1:
			anchor = i
			break
	var holes := _fill_holes(land, nx, nz)
	var thin := {}          # grid index -> true: cells peeled as part of a 1-wide neck or spur
	var specks := 0
	var speck_cells := 0
	for round_i in LAND_MAX_ROUNDS:
		var changed := false
		var dropped := _keep_piece(land, nx, nz, anchor)
		specks += dropped.x
		speck_cells += dropped.y
		changed = changed or dropped.y > 0
		# Peel cells that are one cell thick (land neither left nor right, or neither above nor below). Cells close to a
		# room or corridor are never peeled. Repeats, so a spur is eaten from its tip to its root.
		while true:
			var kill := PackedInt32Array()
			for iz in nz:
				for ix in nx:
					var i := iz * nx + ix
					if land[i] == 0 or d[i] < Style.COAST_FORCE_D:
						continue
					var west := ix > 0 and land[i - 1] == 1
					var east := ix < nx - 1 and land[i + 1] == 1
					var north := iz > 0 and land[i - nx] == 1
					var south := iz < nz - 1 and land[i + nx] == 1
					if (not west and not east) or (not north and not south):
						kill.append(i)
			if kill.is_empty():
				break
			for i in kill:
				land[i] = 0
				thin[i] = true
			changed = true
		dropped = _keep_piece(land, nx, nz, anchor)
		specks += dropped.x
		speck_cells += dropped.y
		changed = changed or dropped.y > 0
		var filled := _fill_holes(land, nx, nz)
		holes += filled
		changed = changed or filled > 0
		if not changed:
			break
	var neck_cells := {}   # Vector2i (grid x, z) -> true
	for i: int in thin:
		neck_cells[Vector2i(i % nx, i / nx)] = true
	var count := 0
	var border_land := 0
	var east_ix := PackedInt32Array()
	east_ix.resize(nz)
	east_ix.fill(-1)
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	for iz in nz:
		for ix in nx:
			if land[iz * nx + ix] == 0:
				continue
			count += 1
			east_ix[iz] = ix
			lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
			hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
			if ix == 0 or iz == 0 or ix == nx - 1 or iz == nz - 1:
				border_land += 1
	if border_land > 0:
		push_warning("OverworldTerrain: the land mask touches the grid border")
	var box := Rect2i(lo, hi - lo + Vector2i.ONE) if count > 0 else Rect2i(0, 0, 1, 1)
	# Exact distance, room / corridor cell centre to the nearest non-land cell centre (only non-land cells beside land can
	# be the nearest one).
	var shore: Array[Vector2i] = []
	for iz in nz:
		for ix in nx:
			if land[iz * nx + ix] == 1:
				continue
			for dir in DIRS:
				var jx: int = ix + dir.x
				var jz: int = iz + dir.z
				if jx >= 0 and jz >= 0 and jx < nx and jz < nz and land[jz * nx + jx] == 1:
					shore.append(Vector2i(ix, iz))
					break
	var min_sq := INF
	for i in total:
		if is_flat[i] == 0:
			continue
		var p := Vector2i(i % nx, i / nx)
		for q in shore:
			min_sq = minf(min_sq, float((p - q).length_squared()))
	return {"land": land, "count": count, "box": box, "east_ix": east_ix, "components": _land_components(land, nx, nz),
			"min_coast": sqrt(min_sq) if min_sq != INF else INF, "necks": count_groups(neck_cells), "neck_cells": neck_cells.size(),
			"specks": specks, "speck_cells": speck_cells, "holes": holes, "border_land": border_land}
## Turns every non-land cell the sea cannot reach into land: flood fill (4-way) from the non-land cells on the grid border
## through non-land cells; what is left is a hole. Returns the number of cells filled.
static func _fill_holes(land: PackedByteArray, nx: int, nz: int) -> int:
	var sea := PackedByteArray()
	sea.resize(nx * nz)
	var stack := PackedInt32Array()
	for iz in nz:
		for ix in nx:
			if (ix == 0 or iz == 0 or ix == nx - 1 or iz == nz - 1) and land[iz * nx + ix] == 0:
				sea[iz * nx + ix] = 1
				stack.append(iz * nx + ix)
	while not stack.is_empty():
		var cur := stack[stack.size() - 1]
		stack.resize(stack.size() - 1)
		var cx := cur % nx
		var cz := cur / nx
		for dir in DIRS:
			var jx: int = cx + dir.x
			var jz: int = cz + dir.z
			if jx < 0 or jz < 0 or jx >= nx or jz >= nz:
				continue
			var j := jz * nx + jx
			if land[j] == 0 and sea[j] == 0:
				sea[j] = 1
				stack.append(j)
	var filled := 0
	for i in nx * nz:
		if land[i] == 0 and sea[i] == 0:
			land[i] = 1
			filled += 1
	return filled
## Keeps only the 4-way connected land piece that holds cell `anchor`; every other land piece is cleared. Returns
## Vector2i(pieces cleared, cells cleared).
static func _keep_piece(land: PackedByteArray, nx: int, nz: int, anchor: int) -> Vector2i:
	var keep := PackedByteArray()
	keep.resize(nx * nz)
	if anchor >= 0 and land[anchor] == 1:
		keep[anchor] = 1
		var stack := PackedInt32Array([anchor])
		while not stack.is_empty():
			var cur := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			var cx := cur % nx
			var cz := cur / nx
			for dir in DIRS:
				var jx: int = cx + dir.x
				var jz: int = cz + dir.z
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz:
					continue
				var j := jz * nx + jx
				if land[j] == 1 and keep[j] == 0:
					keep[j] = 1
					stack.append(j)
	var pieces := 0
	var cells := 0
	for start in nx * nz:
		if land[start] == 0 or keep[start] == 1:
			continue
		pieces += 1
		land[start] = 0
		cells += 1
		var stack := PackedInt32Array([start])
		while not stack.is_empty():
			var cur := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			var cx := cur % nx
			var cz := cur / nx
			for dir in DIRS:
				var jx: int = cx + dir.x
				var jz: int = cz + dir.z
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz:
					continue
				var j := jz * nx + jx
				if land[j] == 1 and keep[j] == 0:
					land[j] = 0
					cells += 1
					stack.append(j)
	return Vector2i(pieces, cells)
## Number of 4-way connected land pieces.
static func _land_components(land: PackedByteArray, nx: int, nz: int) -> int:
	var seen := PackedByteArray()
	seen.resize(nx * nz)
	var pieces := 0
	for start in nx * nz:
		if land[start] == 0 or seen[start] == 1:
			continue
		pieces += 1
		seen[start] = 1
		var stack := PackedInt32Array([start])
		while not stack.is_empty():
			var cur := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			var cx := cur % nx
			var cz := cur / nx
			for dir in DIRS:
				var jx: int = cx + dir.x
				var jz: int = cz + dir.z
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz:
					continue
				var j := jz * nx + jx
				if land[j] == 1 and seen[j] == 0:
					seen[j] = 1
					stack.append(j)
	return pieces
## Names the regions of `t` (see the header): reads t.biome_at() on a REGION_COARSE x REGION_COARSE grid (the biome
## most of a block's cells have), flood-fills equal biomes, names the areas of at least REGION_MIN_CELLS cells
## (biggest first, so the names a biome has go to its biggest areas), fills t.region_ids / t.region_names and prints
## every region with its size. Changes no terrain.
static func _name_regions(t: Terrain, region_seed: int) -> void:
	var cnx := (t.nx + REGION_COARSE - 1) / REGION_COARSE
	var cnz := (t.nz + REGION_COARSE - 1) / REGION_COARSE
	var coarse := PackedByteArray()
	coarse.resize(cnx * cnz)
	var block_land := PackedInt32Array()   # land cells per coarse block
	block_land.resize(cnx * cnz)
	for cz in cnz:
		for cx in cnx:
			var votes: Array[int] = [0, 0, 0]
			var n_land := 0
			for dz in REGION_COARSE:
				for dx in REGION_COARSE:
					var fx := cx * REGION_COARSE + dx
					var fz := cz * REGION_COARSE + dz
					if fx < t.nx and fz < t.nz and t.land[fz * t.nx + fx] == 1:
						votes[t.biomes[fz * t.nx + fx]] += 1
						n_land += 1
			var best := 0
			for b in 3:
				if votes[b] > votes[best]:
					best = b
			coarse[cz * cnx + cx] = best if n_land > 0 else Style.NONE
			block_land[cz * cnx + cx] = n_land
	# Connected areas of equal biome.
	var area := PackedInt32Array()
	area.resize(cnx * cnz)
	area.fill(-1)
	var areas: Array[Dictionary] = []   # {biome, blocks: PackedInt32Array, cells: int}
	for start in cnx * cnz:
		if area[start] != -1 or coarse[start] == Style.NONE:
			continue   # no land in this block
		var id := areas.size()
		var blocks := PackedInt32Array([start])
		area[start] = id
		var head := 0
		var cells := 0
		while head < blocks.size():
			var i := blocks[head]
			head += 1
			var cx := i % cnx
			var cz := i / cnx
			cells += block_land[i]
			for dir in DIRS:
				var jx: int = cx + dir.x
				var jz: int = cz + dir.z
				if jx < 0 or jz < 0 or jx >= cnx or jz >= cnz:
					continue
				var j := jz * cnx + jx
				if area[j] == -1 and coarse[j] == coarse[start]:
					area[j] = id
					blocks.append(j)
		areas.append({"biome": coarse[start], "blocks": blocks, "cells": cells})
	var order: Array[int] = []
	for id in areas.size():
		if int(areas[id]["cells"]) >= REGION_MIN_CELLS:
			order.append(id)
	order.sort_custom(func(a: int, b: int) -> bool:
		return areas[a]["cells"] > areas[b]["cells"] or (areas[a]["cells"] == areas[b]["cells"] and a < b))
	# Names: each biome's list shuffled once, handed out to its areas biggest first.
	var rng := RandomNumberGenerator.new()
	rng.seed = region_seed
	var pools: Array = []
	for src: Array[String] in [REGION_NAMES_MEADOW, REGION_NAMES_FOREST, REGION_NAMES_ROCK]:
		var list: Array[String] = src.duplicate()
		for k in range(list.size() - 1, 0, -1):
			var j := rng.randi_range(0, k)
			var tmp := list[k]
			list[k] = list[j]
			list[j] = tmp
		pools.append(list)
	var used: Array[int] = [0, 0, 0]
	t.region_ids.resize(t.nx * t.nz)
	t.region_ids.fill(-1)
	t.region_names.clear()
	for id in order:
		var biome: int = areas[id]["biome"]
		var list: Array[String] = pools[biome]
		var region_name := list[used[biome] % list.size()]
		used[biome] += 1
		var r := t.region_names.size()
		t.region_names.append(region_name)
		for blk: int in areas[id]["blocks"]:
			for dz in REGION_COARSE:
				for dx in REGION_COARSE:
					var fx := (blk % cnx) * REGION_COARSE + dx
					var fz := (blk / cnx) * REGION_COARSE + dz
					if fx < t.nx and fz < t.nz and t.land[fz * t.nx + fx] == 1:
						t.region_ids[fz * t.nx + fx] = r
		print("region: %s (%s), %d cells" % [region_name, Style.BIOME_NAMES[biome], areas[id]["cells"]])
	print("regions: %d named, %d areas under %d cells unnamed" % [order.size(), areas.size() - order.size(), REGION_MIN_CELLS])
## `col` with its brightness scaled by `f` (alpha kept).
static func _lit(col: Color, f: float) -> Color:
	return Color(col.r * f, col.g * f, col.b * f, col.a)
## Grows one forest region from cell `start`: always the cheapest frontier cell next, cost = distance from the
## start plus edge noise, over meadow cells at least forest_clear from every room and corridor cell. Marks the
## cells forest and returns their indices (fewer than `target` if the room runs out).
static func _grow_forest(biomes: PackedByteArray, d_flat: PackedFloat32Array, noise: FastNoiseLite, nx: int, nz: int,
		x0: int, z0: int, start: int, target: int, s: Dictionary) -> PackedInt32Array:
	var got := PackedInt32Array()
	var seen := PackedByteArray()
	seen.resize(nx * nz)
	var clear: float = s["forest_clear"]
	var amp: float = s["forest_edge_noise"]
	var freq_scale: float = float(s["forest_noise_freq"]) / float(s["hill_freq"])
	var origin := Vector2(x0 + start % nx, z0 + start / nx)
	var front := PackedInt32Array([start])
	var cost := PackedFloat32Array([0.0])
	seen[start] = 1
	while got.size() < target and not front.is_empty():
		var m := 0
		for k in front.size():
			if cost[k] < cost[m]:
				m = k
		var i := front[m]
		front[m] = front[front.size() - 1]
		cost[m] = cost[cost.size() - 1]
		front.resize(front.size() - 1)
		cost.resize(cost.size() - 1)
		biomes[i] = Style.FOREST
		got.append(i)
		var ix := i % nx
		var iz := i / nx
		for dir in DIRS:
			var jx: int = ix + dir.x
			var jz: int = iz + dir.z
			if jx < 0 or jz < 0 or jx >= nx or jz >= nz:
				continue
			var j := jz * nx + jx
			if seen[j] == 1 or biomes[j] != Style.MEADOW or d_flat[j] < clear:
				continue
			seen[j] = 1
			var p := Vector2(x0 + jx, z0 + jz)
			front.append(j)
			cost.append(p.distance_to(origin) + noise.get_noise_2d(p.x * freq_scale + 700.0, p.y * freq_scale) * amp)
	return got
## One vertical wall cell from `a` to `b` (x/z used, y ignored): lip band from `top` to `mid`, soil from `mid` to `bottom`.
static func _wall(st: SurfaceTool, a: Vector3, b: Vector3, top: float, mid: float, bottom: float,
		outward: Vector3, lip_col: Color, soil_col: Color) -> void:
	_quad(st, Vector3(a.x, top, a.z), Vector3(b.x, top, b.z), Vector3(a.x, mid, a.z), Vector3(b.x, mid, b.z), outward, lip_col)
	if mid > bottom:
		_quad(st, Vector3(a.x, mid, a.z), Vector3(b.x, mid, b.z), Vector3(a.x, bottom, a.z), Vector3(b.x, bottom, b.z), outward, soil_col)
## Quad a, b / c, d (rows) facing `outward`, wound clockwise seen from outside (Godot's front face).
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, outward: Vector3, col: Color) -> void:
	_tri(st, a, b, c, outward, col)
	_tri(st, b, d, c, outward, col)
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3, col: Color) -> void:
	if (b - a).cross(c - a).dot(outward) > 0.0:
		var t := b
		b = c
		c = t
	for p in [a, b, c]:
		st.set_color(col)
		st.set_normal(outward)
		st.add_vertex(p)
```

=== scripts/run/overworld_underside.gd ===
```gdscript
extends RefCounted
## Step 3b: island underside profile. Pure logic (RefCounted), no nodes. Inputs: land mask, grid size, voxels per cell,
## skirt depth. Output per voxel column (x * size_z + z): depth below the level-0 plane (voxels, 0 off land), strand length
## (root / drip, hangs below the body), plus a flat list of loose rock voxels in sea columns. `base_vox` = voxels from the
## lowest strand tip to the plane: the voxel world's plane index and the terrain meta min.y.
## Deterministic: seeded noise (UnderStyle.SALT), integer hashes of column coords, loops in fixed order, no global random.
const UnderStyle = preload("res://data/run/overworld_underside.gd")
const Debug = preload("res://scripts/run/overworld/overworld_debug.gd")
var size_x := 0                      # voxel columns
var size_z := 0
var cell_vox := 4
var skirt_vox := 12
var enabled := true
var depth := PackedInt32Array()      # per column, voxels below the plane, 0 = no land
var strand := PackedByteArray()      # per column, extra voxels hanging below depth (0 = none)
var rocks := PackedInt32Array()      # flat [x, z, k, n]: loose rock at column (x, z), k voxels below the plane, n voxels tall
var rock_cols := {}                  # Vector2i(x, z) -> true for every loose rock column (tests / pick code skip them)
var dist := PackedFloat32Array()     # per column, voxels in from the coast (land columns only)
var base_vox := 12                   # lowest strand tip below the plane
var max_depth := 0
var depth_target := 0                # D before noise
var taper_radius := 0.0
var short_side_vox := 0
var strand_count := 0
var build_ms := 0.0
## land: 1 per cell, row-major (iz * nx + ix). Returns a filled profile; with UNDERSIDE_ENABLED = false a flat skirt.
static func build(land: PackedByteArray, nx: int, nz: int, p_cell_vox: int, p_skirt_vox: int) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var u = (load("res://scripts/run/overworld_underside.gd") as GDScript).new()
	u._setup(land, nx, nz, p_cell_vox, p_skirt_vox)
	u.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return u
func _setup(land: PackedByteArray, nx: int, nz: int, p_cell_vox: int, p_skirt_vox: int) -> void:
	cell_vox = p_cell_vox
	skirt_vox = p_skirt_vox
	enabled = UnderStyle.UNDERSIDE_ENABLED
	size_x = nx * cell_vox
	size_z = nz * cell_vox
	depth.resize(size_x * size_z)
	depth.fill(0)
	strand.resize(size_x * size_z)
	strand.fill(0)
	dist.resize(size_x * size_z)
	dist.fill(0.0)
	var lo := Vector2i(nx, nz)
	var hi := Vector2i(-1, -1)
	for iz in nz:
		for ix in nx:
			if land[iz * nx + ix] == 1:
				lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
				hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
	if hi.x < 0:
		base_vox = skirt_vox
		return
	var box := hi - lo + Vector2i.ONE
	short_side_vox = mini(box.x, box.y) * cell_vox
	var in_d := _cell_dist(land, nx, nz, 0)   # land cell -> cells to the nearest sea cell
	if not enabled:
		for x in size_x:
			for z in size_z:
				if land[(z / cell_vox) * nx + x / cell_vox] == 1:
					depth[x * size_z + z] = skirt_vox
		max_depth = skirt_vox
		base_vox = skirt_vox
		return
	depth_target = clampi(roundi(UnderStyle.DEPTH_FRAC * short_side_vox), UnderStyle.DEPTH_MIN, UnderStyle.DEPTH_MAX)
	depth_target = maxi(depth_target, skirt_vox + 8)
	taper_radius = maxf(UnderStyle.TAPER_RADIUS_FRAC * short_side_vox * 0.5, 4.0)
	var noise := FastNoiseLite.new()
	noise.seed = UnderStyle.SALT
	noise.frequency = UnderStyle.RAG_FREQ
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var clump := FastNoiseLite.new()
	clump.seed = UnderStyle.SALT ^ 0x5A5A5
	clump.frequency = UnderStyle.DRIP_CLUMP_FREQ
	clump.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var drip_chance := roundi(UnderStyle.DRIP_CHANCE * 1000.0)
	var span := float(depth_target - skirt_vox)
	var deepest := 0
	for x in size_x:
		for z in size_z:
			if land[(z / cell_vox) * nx + x / cell_vox] == 0:
				continue
			var i := x * size_z + z
			var d := _column_dist(in_d, nx, nz, x, z)
			dist[i] = d
			var n := noise.get_noise_2d(x, z)
			var t := clampf((d + n * UnderStyle.RAG_EDGE_VOX) / taper_radius, 0.0, 1.0)
			var dep := float(skirt_vox) + span * (1.0 - pow(1.0 - t, UnderStyle.TAPER_POWER)) + n * UnderStyle.RAG_DEPTH_VOX
			var di := clampi(roundi(dep), UnderStyle.SKIRT_MIN, depth_target + roundi(UnderStyle.RAG_DEPTH_VOX))
			depth[i] = di
			var tail := 0
			if UnderStyle.DRIP_ENABLED and d <= float(UnderStyle.DRIP_BAND) and clump.get_noise_2d(x, z) > UnderStyle.DRIP_CLUMP_MIN:
				var fade := 1.0 - d / float(UnderStyle.DRIP_BAND)
				var r := _hash(x, z, 11, UnderStyle.SALT)
				if float(r % 1000) < float(drip_chance) * fade:
					tail = UnderStyle.DRIP_MIN + (r / 1000) % (UnderStyle.DRIP_MAX - UnderStyle.DRIP_MIN + 1)
					strand[i] = tail
					strand_count += 1
			deepest = maxi(deepest, di + tail)
			max_depth = maxi(max_depth, di)
	base_vox = maxi(deepest, skirt_vox)
	if UnderStyle.LOOSE_ENABLED:
		_scatter_rocks(land, nx, nz)
## Loose rock voxels: sea columns LOOSE_MIN_OUT .. LOOSE_MAX_OUT voxels from the coast, never two touching.
func _scatter_rocks(land: PackedByteArray, nx: int, nz: int) -> void:
	var out_d := _cell_dist(land, nx, nz, 1)   # sea cell -> cells to the nearest land cell
	var chance := roundi(UnderStyle.LOOSE_CHANCE * 100000.0)
	var used := PackedByteArray()
	used.resize(size_x * size_z)
	used.fill(0)
	var k_span := base_vox - UnderStyle.LOOSE_MIN_DEPTH + 1
	if k_span < 1:
		return
	for x in size_x:
		for z in size_z:
			if land[(z / cell_vox) * nx + x / cell_vox] == 1:
				continue
			var r := _hash(x, z, 23, UnderStyle.SALT)
			if r % 100000 >= chance:
				continue
			var d := _column_dist(out_d, nx, nz, x, z)
			if d < float(UnderStyle.LOOSE_MIN_OUT) or d > float(UnderStyle.LOOSE_MAX_OUT):
				continue
			if _rock_near(used, x, z):
				continue
			used[x * size_z + z] = 1
			var k := UnderStyle.LOOSE_MIN_DEPTH + (r / 100000) % k_span
			var tall := 2 if _hash(x, z, 29, UnderStyle.SALT) % 100 < UnderStyle.LOOSE_TALL_PCT else 1
			rocks.append_array(PackedInt32Array([x, z, k, tall]))
			rock_cols[Vector2i(x, z)] = true
func _rock_near(used: PackedByteArray, x: int, z: int) -> bool:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var jx := x + dx
			var jz := z + dz
			if jx >= 0 and jz >= 0 and jx < size_x and jz < size_z and used[jx * size_z + jz] == 1:
				return true
	return false
func rock_count() -> int:
	return rocks.size() / 4
## Voxels from the plane down to the column's body bottom (0 off land).
func depth_at(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= size_x or z >= size_z:
		return 0
	return depth[x * size_z + z]
func strand_at(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= size_x or z >= size_z:
		return 0
	return strand[x * size_z + z]
## Lowest solid voxel y of the column in the voxel world (plane index = base_vox). Off land: -1.
func floor_y(x: int, z: int) -> int:
	if depth_at(x, z) == 0:
		return -1
	return base_vox - depth_at(x, z) - strand_at(x, z)
func content_hash() -> String:
	return Debug.hash_variant([size_x, size_z, base_vox, depth, strand, rocks])
func print_summary() -> void:
	print("underside: %s, short side %d voxels, depth target %d (%.0f%%), max depth %d, base %d, taper radius %.0f, %d strands, %d loose rocks, %.1f ms, hash %s" % [
			"on" if enabled else "OFF (flat skirt)", short_side_vox, depth_target,
			100.0 * depth_target / maxf(float(short_side_vox), 1.0), max_depth, base_vox, taper_radius, strand_count, rock_count(), build_ms,
			content_hash().substr(0, 12)])
## Distance in cells from every cell to the nearest cell whose mask value == `target` (0 on the target cells), 8-way chamfer
## (1 / 1.4142). Cells with no target in the grid keep a large value.
static func _cell_dist(mask: PackedByteArray, nx: int, nz: int, target: int) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	d.resize(nx * nz)
	var inf := 1.0e6
	for i in nx * nz:
		d[i] = 0.0 if mask[i] == target else inf
	var diag := 1.4142
	for iz in nz:
		for ix in nx:
			var i := iz * nx + ix
			var v := d[i]
			if ix > 0:
				v = minf(v, d[i - 1] + 1.0)
			if iz > 0:
				v = minf(v, d[i - nx] + 1.0)
				if ix > 0:
					v = minf(v, d[i - nx - 1] + diag)
				if ix < nx - 1:
					v = minf(v, d[i - nx + 1] + diag)
			d[i] = v
	for iz in range(nz - 1, -1, -1):
		for ix in range(nx - 1, -1, -1):
			var i := iz * nx + ix
			var v := d[i]
			if ix < nx - 1:
				v = minf(v, d[i + 1] + 1.0)
			if iz < nz - 1:
				v = minf(v, d[i + nx] + 1.0)
				if ix < nx - 1:
					v = minf(v, d[i + nx + 1] + diag)
				if ix > 0:
					v = minf(v, d[i + nx - 1] + diag)
			d[i] = v
	return d
## Voxels from column (x, z) to the nearest target cell's edge: bilinear between cell centres, minus the half cell to the edge.
func _column_dist(cd: PackedFloat32Array, nx: int, nz: int, x: int, z: int) -> float:
	var fx := (x + 0.5) / cell_vox - 0.5
	var fz := (z + 0.5) / cell_vox - 0.5
	var ix := floori(fx)
	var iz := floori(fz)
	var tx := fx - ix
	var tz := fz - iz
	var x0 := clampi(ix, 0, nx - 1)
	var x1 := clampi(ix + 1, 0, nx - 1)
	var z0 := clampi(iz, 0, nz - 1)
	var z1 := clampi(iz + 1, 0, nz - 1)
	var a := lerpf(cd[z0 * nx + x0], cd[z0 * nx + x1], tx)
	var b := lerpf(cd[z1 * nx + x0], cd[z1 * nx + x1], tx)
	return maxf(lerpf(a, b, tz) - 0.5, 0.0) * cell_vox
## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff.
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
```

=== scripts/run/overworld_voxel_terrain.gd ===
```gdscript
class_name OverworldVoxelTerrain
extends RefCounted
## Step 1c parity adapter: OverworldTerrain.Terrain data -> VoxelWorld + per-face colours that reproduce the old slab mesh.
## Scale: 1 cell = CELL_VOX voxels per side, 1 height level = LEVEL_VOX voxels, so VOXEL_SIZE 0.25 gives cubes
## (cell 1.0 / 0.25 = 4, Stage3D.STEP 0.5 / 0.25 = 2). Voxel y = 0 is the slab bottom (world y = -slab_depth).
## Voxel (0, 0, 0) is the corner of cell (x0, z0): world (x0 - 0.5, -slab_depth, z0 - 0.5). See `origin`.
## Colours: face_color() is the VoxelChunkMesher.face_color_fn. Same rules as the old mesh in overworld_terrain.gd:
## lit top (checker, rock by level), unlit water top, two-band wall (lip, soil) on faces to non-land,
## one-band step to a lower neighbour (shore colour when that neighbour is water), baked left / right light.
## Step 2c: top material per cell comes from the terrain's `surface` (GRASS / STONE / WATER) when it has one; a STONE top
## takes the rock colour. Every column with a lower neighbour (or the sea) gets a CLAY run under its top voxel, as tall as
## the exposed face above the level-0 plane: cliff faces are peach clay (WaterStyle.CLAY_COLOR), the lip voxel keeps the top colour.
## Step 3a: island cliff faces and the rim take banded strata (StrataStyle: 3 close tones, bands 2-4 voxels thick by absolute
## voxel height, wobbled by seeded noise). The top voxel row of a cliff / rim face is a grass lip. Ledges: at most one per cell, a
## LEDGE_DEPTH strip lowered out of the cell's outer columns, grass top, some back-row columns carry a BUSH voxel. Ledge columns
## differ from the cell height, so tests skip cells where has_ledge(ix, iz). StrataStyle.STRATA_ENABLED / LEDGES_ENABLED = false
## restore the 2c look.
## Step 3b: island columns start with an AIR run, so the body hangs from the plane down to a tapered, ragged bottom (UnderStyle,
## scripts/run/overworld_underside.gd): brown ROCK in 3 tones by depth, dark ROOT strands hanging from the rim, a few loose ROCK
## voxels floating in the sea columns beside it. base_vox = depth of the lowest strand; terrain meta min.y follows it.
## UnderStyle.UNDERSIDE_ENABLED = false restores the 3a look (flat soil skirt).
## Step 3c: every river that reaches the rim falls as a thin FALL sheet in the sea columns beside the rim face, with a FOAM pile at its
## foot (scripts/run/overworld_waterfall.gd, tunables data/run/overworld_waterfall.gd). Columns are written like the loose rocks, so the
## mesher fast path stays on. slice_color() = colour of a cut face for the cross-section debug view (scripts/run/overworld/overworld_slice.gd).
## WfStyle.WATERFALLS_ENABLED = false restores the 3b look.
## Debug: WaterStyle.DEBUG_WATER = true shows rivers / ponds / land only.
## Step 4c: the terrain may carry flat_wall / flat_no_ledge (OverworldFlatten). A cell in flat_wall (cut by more than 1 voxel) shows the faces of
## higher neighbours onto it as a stone retaining wall (FlatStyle.WALL_COLORS, two courses); a cell in flat_no_ledge never carries a ledge, so a
## platform and its wall stay clean. ledge_cells(t) predicts has_ledge() for a terrain without building the world (the sites need it first).
## Step 5b: the terrain may carry meta "path_plan" (OverworldPathVox). Its columns are rewritten after the ledges: top voxel ROAD / TRAIL (tan,
## painted, never raised), higher ground cut down to the stair floor (the untouched columns beside it are the trench side walls: banded clay,
## grass lip on top), lower ground built up with ROAD / TRAIL voxels where a stair climbs onto a platform. Cells a path runs through carve no
## ledge. face_color() gives ROAD / TRAIL treads a light tan, risers and sides the face light darkened; PathCfg.* in data/run/overworld_paths.gd.
## Step 5c-2: a plan column flagged tunnel keeps the ground above the floor as a roof: floor voxel (ROAD / TRAIL), PathCfg.TUNNEL_HEAD AIR voxels,
## then the original voxels up to the old top. The column is marked complex (AIR gap), like a bridge deck.
## Step 5c-1: the terrain may carry meta "bridge_plan" (OverworldBridges). Its voxels are written after the paths: a PLANK deck over the water with
## WOOD rails and posts (road), FORD stepping stones just above the water (trail). Columns with a deck hold an AIR gap between the water and the
## deck: they are marked complex (VoxelWorld.mark_complex), so only those columns and their neighbours use the mesher slow path.
## Step 6c2: the terrain may carry meta "stamp_plan" (OverworldStamp). Applied after the bridges: its voxels replace what the column holds at their y
## (prefab foundations replace ground, walls and roofs sit on the platform, stone skirts over filled sides), a column with an AIR gap under a roof is
## marked complex, then its paint columns take ROAD / TRAIL on the top voxel. Stamped voxels (y at or above the column's first stamped y) are coloured
## by _stamp_color (StampCfg.TONES; ROAD / TRAIL keep the path colours). StampCfg.ENABLED = false: no plan is built, the 6b look stays.
## Not identical: the bank strip (0.18 wide in the old mesh) becomes the outer voxel row (0.25), lip band 0.3 -> 1 voxel.
const Style = preload("res://data/run/overworld_style.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const WaterStyle = preload("res://data/run/overworld_water.gd")
const StrataStyle = preload("res://data/run/overworld_strata.gd")
const UnderStyle = preload("res://data/run/overworld_underside.gd")
const UndersideScript = preload("res://scripts/run/overworld_underside.gd")
const WfStyle = preload("res://data/run/overworld_waterfall.gd")
const FlatStyle = preload("res://data/run/overworld_flatten.gd")
const WaterfallScript = preload("res://scripts/run/overworld_waterfall.gd")
const PathCfg = preload("res://data/run/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
const BridgeCfg = preload("res://data/run/overworld_bridges.gd")
const BridgesScript = preload("res://scripts/run/overworld_bridges.gd")
const StampCfg = preload("res://data/run/overworld_stamp.gd")
const StampScript = preload("res://scripts/run/overworld_stamp.gd")
## Cell step per face index (+Y, -Y, +X, -X, +Z, -Z); only 2..5 are read.
const FACE_DIR: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
var world: VoxelWorld
## Position of voxel (0, 0, 0) in terrain space: put the VoxelChunkView here.
var origin := Vector3.ZERO
var cell_vox := 4
var level_vox := 2
var base_vox := 12    # voxels below level 0
var lip_vox := 1
var build_ms := 0.0
var ledge_count := 0
var bush_count := 0
var under = null                 # step 3b: underside profile (overworld_underside.gd), island mode only
var _under_on := false           # underside drawn (island mode + UNDERSIDE_ENABLED)
var waterfalls = null            # step 3c: waterfall plan (overworld_waterfall.gd), island mode only
var path_plan = null             # step 5b: OverworldPathVox from the terrain meta "path_plan", island mode only
var path_voxels := 0             # step 5b: columns rewritten by the plan
var path_fill := 0               # step 5b: ... of which built up (fill)
var path_tunnel := 0             # step 5c-2: ... of which tunnel columns (roof kept)
var bridge_plan = null           # step 5c-1: OverworldBridges from the terrain meta "bridge_plan", island mode only
var bridge_voxels := 0           # step 5c-1: voxels written by the plan
var bridge_clipped := 0          # step 5c-1: planned voxels skipped (column empty or voxel already solid)
var stamp_plan = null            # step 6c2: OverworldStamp from the terrain meta "stamp_plan", island mode only
var stamp_voxels := 0            # step 6c2: voxels written by the plan
var stamp_clipped := 0           # step 6c2: planned voxels skipped (column empty)
var stamp_painted := 0           # step 6c2: connector columns painted
var _parity_shift := 0   # x0 + z0: the old checker is posmod(x0 + ix + z0 + iz, 2)
var _nx := 1
var _nz := 1
var _levels := PackedInt32Array()
var _hvox := PackedInt32Array()   # island mode (step 2a): exact top height in voxels per cell; empty = levels * level_vox
var _face_light: Array[float] = []   # per face index, for the height-ramp debug view
var _region_kinds := PackedByteArray()   # island mode (step 2b), debug colours only
var _mesa_ids := PackedByteArray()
var _biomes := PackedByteArray()
var _water := PackedByteArray()
var _water_kind := PackedByteArray()   # island mode (step 2c), debug colours only
var _surface := PackedByteArray()      # island mode (step 2c): top material per cell, empty = old rule (water / rock biome / grass)
var _land := PackedByteArray()
var _top_cache: Dictionary = {}   # key -> lit top Color
var _ledge := PackedInt32Array()       # step 3a: per voxel column (x * size_z + z) ledge top y (exclusive), 0 = none
var _ledge_cells := PackedByteArray()  # step 3a: per cell, 1 = cell carries a ledge
var _pcol := PackedInt32Array()        # step 5b: per voxel column (x * size_z + z) path floor y (exclusive top, voxels from the slab bottom), 0 = none
var _pcell := PackedByteArray()        # step 5b: per cell, 1 = a path runs through it (no ledge)
var _road_top: Array = []              # step 5b: [material 0 ROAD / 1 TRAIL][0 base / 1 speckle] -> lit top Color
var _road_side: Array = []             # step 5b: [material][face] -> Color
var _plank_top: Array = []             # step 5c-1: [0 base / 1 speckle] -> lit deck top Color
var _plank_side: Array = []            # step 5c-1: [face] -> Color
var _rail_col: Array = []              # step 5c-1: [face] -> Color
var _ford_top: Array = []              # step 5c-1: [tone] -> lit Color
var _ford_side: Array = []             # step 5c-1: [face][tone] -> Color
var _stamp_lo := PackedInt32Array()    # step 6c2: per voxel column (x * size_z + z) lowest stamped y (absolute), 0 = none
var _stamp_tone: Dictionary = {}       # step 6c2: material -> [face][tone] -> Color
var _wall := PackedByteArray()         # step 4c: per cell, 1 = cut by more than 1 voxel (stone retaining wall on faces onto it)
var _no_ledge := PackedByteArray()     # step 4c: per cell, 1 = no ledge may be carved
var _wall_tone: Array = []             # step 4c: [face][course] -> Color
var _band_tone := PackedByteArray()    # step 3a: tone index per absolute voxel y
var _wobble: FastNoiseLite
var _strata: Array = []           # [face][tone] -> Color
var _grass_lip: Array = []        # [face] -> Color
var _bush_col: Array = []         # [face] -> Color
var _rivers: Array = []           # step 3c: OverworldIsland.rivers
var _fall_tone: Array = []        # [face][tone] -> Color, step 3c FALL sheet
var _foam_tone: Array = []        # [face][tone] -> Color, step 3c FOAM
var _under_tone: Array = []       # [face][tone] -> Color, step 3b ROCK below the plane
var _root_tone: Array = []        # [face][tone] -> Color, step 3b ROOT strands
var _water_top := Color.WHITE
var _bank_top := Color.WHITE
var _lip: Array = []              # [face][biome] -> Color
var _soil: Array = []             # [face] -> Color
var _clay: Array = []             # [face] -> Color
var _water_side: Array = []       # [face] -> Color
var _shore: Array = []            # [face] -> Color
## `style` defaults to Style.GRASSLAND, like OverworldTerrain.build.
static func build(t: Object, style: Dictionary = {}) -> OverworldVoxelTerrain:
	var t0 := Time.get_ticks_usec()
	var r := OverworldVoxelTerrain.new()
	r._setup(t, style if not style.is_empty() else Style.GRASSLAND)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r
func _setup(t: Object, s: Dictionary) -> void:
	var vs := OverworldVoxel.VOXEL_SIZE
	cell_vox = roundi(1.0 / vs)
	level_vox = roundi(Stage3D.STEP / vs)
	base_vox = roundi(float(s["slab_depth"]) / vs)
	lip_vox = maxi(roundi(float(s["slab_lip"]) / vs), 1)
	assert(is_equal_approx(cell_vox * vs, 1.0) and is_equal_approx(level_vox * vs, Stage3D.STEP), "VOXEL_SIZE must divide 1.0 and Stage3D.STEP")
	_nx = t.nx
	_nz = t.nz
	_levels = t.levels
	if "heights_vox" in t and t.heights_vox.size() == t.nx * t.nz:
		_hvox = t.heights_vox
	if "region_kinds" in t and t.region_kinds.size() == t.nx * t.nz:
		_region_kinds = t.region_kinds
		_mesa_ids = t.mesa_ids
	_biomes = t.biomes
	_water = t.water
	if "surface" in t and t.surface.size() == t.nx * t.nz:
		_surface = t.surface
	if "water_kind" in t and t.water_kind.size() == t.nx * t.nz:
		_water_kind = t.water_kind
	if "rivers" in t:
		_rivers = t.rivers
	if "flat_wall" in t and t.flat_wall.size() == t.nx * t.nz:
		_wall = t.flat_wall
	if "flat_no_ledge" in t and t.flat_no_ledge.size() == t.nx * t.nz:
		_no_ledge = t.flat_no_ledge
	_land = t.land
	if not _hvox.is_empty() and t.has_meta("path_plan"):
		var plan: Variant = t.get_meta("path_plan")
		if plan != null and (plan as RefCounted).get("nx") == t.nx and (plan as RefCounted).get("nz") == t.nz:
			path_plan = plan
			_pcell = path_plan.cell_mask
	if not _hvox.is_empty() and path_plan != null and t.has_meta("bridge_plan"):
		var bp: Variant = t.get_meta("bridge_plan")
		if bp != null and (bp as RefCounted).get("nx") == t.nx and (bp as RefCounted).get("nz") == t.nz:
			bridge_plan = bp
	if not _hvox.is_empty() and t.has_meta("stamp_plan"):
		var sp: Variant = t.get_meta("stamp_plan")
		if sp != null and (sp as RefCounted).get("nx") == t.nx and (sp as RefCounted).get("nz") == t.nz:
			stamp_plan = sp
	_parity_shift = t.x0 + t.z0
	if not _hvox.is_empty():
		if "underside" in t and t.underside != null:
			under = t.underside
		else:
			under = UndersideScript.build(t.land, t.nx, t.nz, cell_vox, base_vox)
		base_vox = under.base_vox
		_under_on = under.enabled
	origin = Vector3(t.x0 - 0.5, -float(base_vox) * vs, t.z0 - 0.5)
	_init_colors()
	world = VoxelWorld.new(_nx * cell_vox, _nz * cell_vox, OverworldVoxel.MAX_HEIGHT, PackedStringArray(OverworldVoxel.MATERIAL_KEYS))
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _land[i] == 0:
				continue
			var h := _top_y(i)
			var top := OverworldVoxel.WATER if _water[i] == 1 else (OverworldVoxel.STONE if _biomes[i] == Style.ROCK else OverworldVoxel.GRASS)
			if not _surface.is_empty():
				top = _surface[i]
			var clay := 0
			if not _hvox.is_empty() and _water[i] == 0:
				clay = maxi(_exposed(ix, iz) - lip_vox, 0)
			for dx in cell_vox:
				for dz in cell_vox:
					var vx := ix * cell_vox + dx
					var vz := iz * cell_vox + dz
					world.set_column(vx, vz, _column_runs(vx, vz, h - 1 - clay, clay, top))
	if _strata_on() and StrataStyle.LEDGES_ENABLED:
		_carve_ledges()
	if path_plan != null:
		_apply_paths()
	if bridge_plan != null:
		_apply_bridges()
	if stamp_plan != null:
		_apply_stamps()
	if under != null:
		_place_rocks()
	_place_waterfalls()
## Bottom-up runs of land column (vx, vz): [AIR to the underside floor, ROOT strand, ROCK to body_top, CLAY, top voxel].
## Without an underside (legacy mode) the column starts at y = 0 as before.
func _column_runs(vx: int, vz: int, body_top: int, clay: int, top: int) -> PackedInt32Array:
	if under == null:
		return PackedInt32Array([OverworldVoxel.ROCK, body_top, OverworldVoxel.CLAY, clay, top, 1])
	var k: int = vx * under.size_z + vz
	var strand: int = under.strand[k]
	var lead: int = base_vox - under.depth[k]
	return PackedInt32Array([OverworldVoxel.AIR, lead - strand, OverworldVoxel.ROOT, strand,
			OverworldVoxel.ROCK, body_top - lead, OverworldVoxel.CLAY, clay, top, 1])
## Step 3b: loose rock voxels floating in sea columns beside the island.
func _place_rocks() -> void:
	var rocks: PackedInt32Array = under.rocks
	for i in range(0, rocks.size(), 4):
		world.set_column(rocks[i], rocks[i + 1], PackedInt32Array([OverworldVoxel.AIR, base_vox - rocks[i + 2], OverworldVoxel.ROCK, rocks[i + 3]]))
## Step 3c: waterfall sheets + foam in sea columns next to the rim. A column that already holds a voxel (loose rock) is kept.
func _place_waterfalls() -> void:
	if _hvox.is_empty() or _water_kind.is_empty() or _rivers.is_empty():
		return
	waterfalls = WaterfallScript.build(_land, _nx, _nz, cell_vox, base_vox, _hvox, _water, _water_kind, _rivers, under)
	var cols: PackedInt32Array = waterfalls.cols
	for k in range(0, cols.size(), WaterfallScript.STRIDE):
		var vx := cols[k]
		var vz := cols[k + 1]
		if world.ground_height_at(vx, vz) > 0:
			continue
		var runs := PackedInt32Array([OverworldVoxel.AIR, cols[k + 2], OverworldVoxel.FOAM, cols[k + 3]])
		if cols[k + 4] > 0:
			runs.append_array(PackedInt32Array([OverworldVoxel.FALL, cols[k + 4]]))
		world.set_column(vx, vz, runs)
## Voxel rows (z) that hold land: Vector2i(first, last). Vector2i(0, -1) when there is none.
func land_rows() -> Vector2i:
	var lo := _nz
	var hi := -1
	for iz in _nz:
		for ix in _nx:
			if _land[iz * _nx + ix] == 1:
				lo = mini(lo, iz)
				hi = maxi(hi, iz)
				break
	if hi < 0:
		return Vector2i(0, -1)
	return Vector2i(lo * cell_vox, hi * cell_vox + cell_vox - 1)
## Colour of the +Z face of voxel (x, y, z) when the world is cut through row z (cross-section view). Same palette as the outside:
## clay = strata, rock below the plane = underside tones, rock above = soil, rest = the normal +Z face colour.
func slice_color(x: int, y: int, z: int, m: int) -> Color:
	if m == OverworldVoxel.ROOT or (m == OverworldVoxel.ROCK and y < base_vox):
		return _under_color(x, y, z, 4, m) if _under_on else _soil[4]
	if m == OverworldVoxel.ROCK:
		return _soil[4]
	if m == OverworldVoxel.CLAY:
		return _strata_color(x, y, z, 4) if _strata_on() else _clay[4]
	return face_color(x, y, z, 4, m)
## Strata, lip and ledges only exist in island mode (exact voxel heights).
func _strata_on() -> bool:
	return StrataStyle.STRATA_ENABLED and not _hvox.is_empty()
## true when cell (ix, iz) carries a ledge (its column heights differ from heights_vox).
func has_ledge(ix: int, iz: int) -> bool:
	return not _ledge_cells.is_empty() and _ledge_cells[iz * _nx + ix] == 1
## Step 4c: has_ledge() for every cell of terrain `t` (1 = a ledge would be carved), without building the world. Same rules as
## _carve_ledges (same _ledge_plan), the terrain's own flat_no_ledge cells (none before step 4c) excluded.
static func ledge_cells(t: Object) -> PackedByteArray:
	var v := OverworldVoxelTerrain.new()
	v._nx = t.nx
	v._nz = t.nz
	v._land = t.land
	v._water = t.water
	if "heights_vox" in t and t.heights_vox.size() == t.nx * t.nz:
		v._hvox = t.heights_vox
	var out := PackedByteArray()
	out.resize(t.nx * t.nz)
	if not v._strata_on() or not StrataStyle.LEDGES_ENABLED:
		return out
	if "flat_no_ledge" in t and t.flat_no_ledge.size() == t.nx * t.nz:
		v._no_ledge = t.flat_no_ledge
	for iz in t.nz:
		for ix in t.nx:
			if not v._no_ledge.is_empty() and v._no_ledge[iz * t.nx + ix] == 1:
				continue
			if not v._ledge_plan(ix, iz).is_empty():
				out[iz * t.nx + ix] = 1
	return out
## Step 3a. The ledge a cell would carry: [face, foot, lo, hi, r] (see _carve_ledges), empty when none. First face (2..5) that has a drop of
## >= LEDGE_MIN_DROP to a lower land cell or the sea plane (never towards water), passes the seeded chance and leaves room for a strip.
func _ledge_plan(ix: int, iz: int) -> PackedInt32Array:
	var i := iz * _nx + ix
	if _land[i] == 0 or _water[i] == 1:
		return PackedInt32Array()
	var h := _hvox[i]
	var chance := roundi(StrataStyle.LEDGE_CHANCE * 1000.0)
	for f in range(2, 6):
		var jx := ix + FACE_DIR[f].x
		var jz := iz + FACE_DIR[f].y
		var foot := 0
		if jx >= 0 and jz >= 0 and jx < _nx and jz < _nz and _land[jz * _nx + jx] == 1:
			if _water[jz * _nx + jx] == 1:
				continue
			foot = _hvox[jz * _nx + jx]
		if h - foot < StrataStyle.LEDGE_MIN_DROP:
			continue
		var r := _hash(ix, iz, f, StrataStyle.LEDGE_SALT)
		if r % 1000 >= chance:
			continue
		var lo := foot + StrataStyle.LEDGE_MIN_ABOVE_FOOT
		var hi := h - StrataStyle.LEDGE_MIN_BELOW_TOP
		if hi < lo:
			continue
		return PackedInt32Array([f, foot, lo, hi, r])
	return PackedInt32Array()
## Step 3a. At most one ledge per land cell: a LEDGE_DEPTH strip along one outer face whose drop (to a lower land cell, or to
## the sea plane) is >= LEDGE_MIN_DROP, never towards water. The strip's columns are rebuilt lower (grass top), back-row columns
## may take a BUSH voxel on top. Seeded only by cell coords + LEDGE_SALT: no global random.
## Step 4c: cells in _no_ledge (platform, apron, wall) are skipped.
func _carve_ledges() -> void:
	var sz := _nz * cell_vox
	_ledge.resize(_nx * cell_vox * sz)
	_ledge.fill(0)
	_ledge_cells.resize(_nx * _nz)
	_ledge_cells.fill(0)
	var bush_chance := roundi(StrataStyle.BUSH_CHANCE * 1000.0)
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _land[i] == 0 or _water[i] == 1:
				continue
			if not _no_ledge.is_empty() and _no_ledge[i] == 1:
				continue
			if not _pcell.is_empty() and _pcell[i] == 1:
				continue   # step 5b: a path runs through the cell
			var plan := _ledge_plan(ix, iz)
			if plan.is_empty():
				continue
			var f := plan[0]
			var lo := plan[2]
			var hi := plan[3]
			var r := plan[4]
			var top_y := base_vox + lo + (r / 1000) % (hi - lo + 1)
			var clay := maxi(_exposed(ix, iz) - lip_vox, 0)
			var clay_start := _top_y(i) - 1 - clay
			for d in StrataStyle.LEDGE_DEPTH:
				for l in cell_vox:
					var vx := ix * cell_vox + l
					var vz := iz * cell_vox + l
					match f:
						2:
							vx = ix * cell_vox + cell_vox - 1 - d
							vz = iz * cell_vox + l
						3:
							vx = ix * cell_vox + d
							vz = iz * cell_vox + l
						4:
							vx = ix * cell_vox + l
							vz = iz * cell_vox + cell_vox - 1 - d
						_:
							vx = ix * cell_vox + l
							vz = iz * cell_vox + d
					var bush := d == StrataStyle.LEDGE_DEPTH - 1 and _hash(vx, vz, 77, StrataStyle.LEDGE_SALT) % 1000 < bush_chance
					var runs := _column_runs(vx, vz, mini(clay_start, top_y - 1), maxi(top_y - 1 - clay_start, 0), OverworldVoxel.GRASS)
					if bush:
						runs.append_array(PackedInt32Array([OverworldVoxel.BUSH, 1]))
						bush_count += 1
					world.set_column(vx, vz, runs)
					_ledge[vx * sz + vz] = top_y
			_ledge_cells[i] = 1
			ledge_count += 1
## Step 5b: rewrites the columns of the path plan (sorted by column key: deterministic). A column of a cell that carries a ledge strip is
## skipped (its height is not the cell's). Higher ground is cut down to floor - 1 and capped with one ROAD / TRAIL voxel; lower ground is
## built up with ROAD / TRAIL voxels. Columns are rewritten as runs, so the mesher fast path stays on.
func _apply_paths() -> void:
	var sz := _nz * cell_vox
	_pcol.resize(_nx * cell_vox * sz)
	_pcol.fill(0)
	var cols: PackedInt32Array = path_plan.cols
	var stride: int = PathVoxScript.STRIDE
	for k in range(0, cols.size(), stride):
		var vx := cols[k]
		var vz := cols[k + 1]
		if not _ledge.is_empty() and _ledge_at(vx, vz):
			continue
		var top := base_vox + cols[k + 2]
		var mat := cols[k + 3]
		var old_top := world.ground_height_at(vx, vz)
		var runs: PackedInt32Array
		var tunnel := cols[k + 6] == 1 and old_top - top >= PathCfg.TUNNEL_HEAD + PathCfg.TUNNEL_ROOF
		if tunnel:
			var src := world.column_runs(vx, vz)
			runs = _cut_runs(src, top - 1)
			runs.append_array(PackedInt32Array([mat, 1, OverworldVoxel.AIR, PathCfg.TUNNEL_HEAD]))
			runs.append_array(_slice_runs(src, top + PathCfg.TUNNEL_HEAD, old_top))
			path_tunnel += 1
		elif top <= old_top:
			runs = _cut_runs(world.column_runs(vx, vz), top - 1)
			runs.append_array(PackedInt32Array([mat, 1]))
		else:
			runs = world.column_runs(vx, vz).duplicate()
			runs.append_array(PackedInt32Array([mat, top - old_top]))
			path_fill += 1
		world.set_column(vx, vz, runs)
		if tunnel:
			world.mark_complex(vx, vz)
		_pcol[vx * sz + vz] = top
		path_voxels += 1
## Step 5c-1: writes the bridge plan (sorted by column: deterministic). Per column the voxels are appended to the runs: an AIR run up to the
## first voxel when there is a gap (a deck), then the voxels. A voxel below the column top, or a column with no ground, is skipped.
@warning_ignore("integer_division")
func _apply_bridges() -> void:
	var v: PackedInt32Array = bridge_plan.vox
	var stride: int = BridgesScript.STRIDE
	var n := v.size()
	var i := 0
	while i < n:
		var vx := v[i]
		var vz := v[i + 1]
		var j := i
		while j < n and v[j] == vx and v[j + 1] == vz:
			j += stride
		var cur := world.ground_height_at(vx, vz)
		if cur == 0:
			bridge_clipped += (j - i) / stride
			i = j
			continue
		var runs: PackedInt32Array = world.column_runs(vx, vz).duplicate()
		var gap := false
		for q in range(i, j, stride):
			var y := base_vox + v[q + 2]
			if y < cur:
				bridge_clipped += 1
				continue
			if y > cur:
				runs.append_array(PackedInt32Array([OverworldVoxel.AIR, y - cur]))
				gap = true
			runs.append_array(PackedInt32Array([v[q + 3], 1]))
			cur = y + 1
			bridge_voxels += 1
		world.set_column(vx, vz, runs)
		if gap:
			world.mark_complex(vx, vz)
		i = j
## Step 6c2: writes the stamp plan (sorted by column: deterministic). Per column the voxels from the first stamped y up to the last replace the
## old column there (ground below the first stays, ground above the last is re-appended), gaps between stamped voxels keep the old voxel or turn to
## AIR; a column left with AIR over solid is marked complex (roofs over rooms). A column with no ground is skipped. Then the paint columns: the top
## voxel takes the material unless the column is a path column, a ledge column, water, or not a plain ground top.
@warning_ignore("integer_division")
func _apply_stamps() -> void:
	var sz := _nz * cell_vox
	_stamp_lo.resize(_nx * cell_vox * sz)
	_stamp_lo.fill(0)
	var v: PackedInt32Array = stamp_plan.vox
	var stride: int = StampScript.STRIDE
	var n := v.size()
	var i := 0
	while i < n:
		var vx := v[i]
		var vz := v[i + 1]
		var j := i
		while j < n and v[j] == vx and v[j + 1] == vz:
			j += stride
		var cur := world.ground_height_at(vx, vz)
		if cur == 0:
			stamp_clipped += (j - i) / stride
			i = j
			continue
		var src := world.column_runs(vx, vz)
		var lo := base_vox + v[i + 2]
		var hi := base_vox + v[j - stride + 2]
		var start := mini(lo, cur)
		var runs := _cut_runs(src, start)
		var q := i
		for y in range(start, hi + 1):
			var m := OverworldVoxel.AIR
			if q < j and base_vox + v[q + 2] == y:
				m = v[q + 3]
				q += stride
				stamp_voxels += 1
			elif y < cur:
				m = _run_material(src, y)
			if runs.size() >= 2 and runs[runs.size() - 2] == m:
				runs[runs.size() - 1] += 1
			else:
				runs.append(m)
				runs.append(1)
		if hi + 1 < cur:
			runs.append_array(_slice_runs(src, hi + 1, cur))
		var solid := false
		var gap := false
		for r in range(0, runs.size(), 2):
			if runs[r] == OverworldVoxel.AIR:
				if solid:
					gap = true
			else:
				solid = true
		world.set_column(vx, vz, runs)
		if gap:
			world.mark_complex(vx, vz)
		_stamp_lo[vx * sz + vz] = lo
		i = j
	var p: PackedInt32Array = stamp_plan.paint
	for k in range(0, p.size(), StampScript.PAINT_STRIDE):
		var vx := p[k]
		var vz := p[k + 1]
		if not _ledge.is_empty() and _ledge_at(vx, vz):
			continue
		if not _pcol.is_empty() and _pcol[vx * sz + vz] != 0:
			continue
		var top := world.ground_height_at(vx, vz)
		if top < 1:
			continue
		var sm := world.surface_material_at(vx, vz)
		if sm != OverworldVoxel.GRASS and sm != OverworldVoxel.STONE and sm != OverworldVoxel.CLAY \
				and sm != OverworldVoxel.ROAD and sm != OverworldVoxel.TRAIL:
			continue
		var cut := _cut_runs(world.column_runs(vx, vz), top - 1)
		cut.append_array(PackedInt32Array([p[k + 2], 1]))
		world.set_column(vx, vz, cut)
		stamp_painted += 1
## Material of voxel y of the bottom-up runs (AIR above them).
static func _run_material(runs: PackedInt32Array, y: int) -> int:
	var acc := 0
	for i in range(0, runs.size(), 2):
		acc += runs[i + 1]
		if y < acc:
			return runs[i]
	return OverworldVoxel.AIR
## The voxels [from_y, to_y) of the bottom-up runs.
static func _slice_runs(runs: PackedInt32Array, from_y: int, to_y: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var acc := 0
	for i in range(0, runs.size(), 2):
		var lo := maxi(acc, from_y)
		var hi := mini(acc + runs[i + 1], to_y)
		if hi > lo:
			out.append(runs[i])
			out.append(hi - lo)
		acc += runs[i + 1]
		if acc >= to_y:
			break
	return out
## The first `keep` voxels of the bottom-up runs.
static func _cut_runs(runs: PackedInt32Array, keep: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var acc := 0
	for i in range(0, runs.size(), 2):
		if acc >= keep:
			break
		var n := mini(runs[i + 1], keep - acc)
		out.append(runs[i])
		out.append(n)
		acc += n
	return out
## Step 5b: ROAD / TRAIL face. Top: light tan, a few speckle columns. Risers and sides: the same tan darkened, lit per face.
func _path_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	var k := 0 if m == OverworldVoxel.ROAD else 1
	if f == 0:
		return _road_top[k][1 if _hash(x, z, 91, PathCfg.SALT) % 100 < PathCfg.ALT_PCT else 0]
	return _road_side[k][f]
## Step 6c2: colour of a stamped voxel. ROAD / TRAIL keep the path colours, WATER the river colours; a bottom face is the soil colour. The other
## materials take StampCfg.TONES: the top alternates tone by column hash (ALT_PCT), a side face by rows of COURSE_VOX voxels plus a column bit.
func _stamp_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.ROAD or m == OverworldVoxel.TRAIL:
		return _path_color(x, y, z, f, m)
	if m == OverworldVoxel.WATER:
		return _water_top if f == 0 else (_soil[3] if f == 1 else _water_side[f])
	if f == 1:
		return _soil[3]
	if not _stamp_tone.has(m):
		return _lit(OverworldVoxel.COLORS[m], _face_light[f])
	var tones: Array = (_stamp_tone[m] as Array)[f]
	var n := tones.size()
	if f == 0:
		return tones[1 % n if _hash(x, z, 53, StampCfg.SALT) % 100 < StampCfg.ALT_PCT else 0]
	return tones[((y / StampCfg.COURSE_VOX) + (_hash(x, z, 59, StampCfg.SALT) & 1)) % n]
## Step 5c-1: PLANK deck (light speckled top, darker sides and underside), WOOD rail / post, FORD stone (two grey tones).
func _bridge_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.PLANK:
		if f == 0:
			return _plank_top[1 if _hash(x, z, 17, BridgeCfg.SALT) % 100 < BridgeCfg.ALT_PCT else 0]
		return _plank_side[f]
	if m == OverworldVoxel.WOOD:
		return _rail_col[f]
	var tone := _hash(x, z, 29, BridgeCfg.SALT) % BridgeCfg.FORD_COLORS.size()
	if f == 0:
		return _ford_top[tone]
	return _ford_side[f][tone]
## Step 5b: the face of voxel (x, y, z) towards a path column whose top is below it is a trench wall: grass lip on the top voxel, banded
## clay (like a cliff face) below. Returns null when the face is not one. Called for f >= 2 only.
func _path_wall_color(x: int, y: int, z: int, f: int, m: int) -> Variant:
	var sz := _nz * cell_vox
	var jx := x + FACE_DIR[f].x
	var jz := z + FACE_DIR[f].y
	if jx < 0 or jz < 0 or jx >= _nx * cell_vox or jz >= sz:
		return null
	var pf := _pcol[jx * sz + jz]
	if pf == 0 or y < pf:
		return null
	if m == OverworldVoxel.GRASS:
		return _grass_lip[f]
	if m == OverworldVoxel.BUSH:
		return _bush_col[f]
	return _strata_color(x, y, z, f) if _strata_on() else _clay[f]
## Deterministic integer hash of 3 ints + salt, 0 .. 0x7fffffff.
static func _hash(a: int, b: int, c: int, salt: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ salt) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
func _ledge_at(x: int, z: int) -> bool:
	var sz := _nz * cell_vox
	if x < 0 or z < 0 or x >= _nx * cell_vox or z >= sz:
		return false
	return _ledge[x * sz + z] != 0
## Banded cliff colour for face f of voxel (x, y, z): tone by absolute height, edge wobbled per column.
func _strata_color(x: int, y: int, z: int, f: int) -> Color:
	var yy := clampi(y + roundi(_wobble.get_noise_2d(x, z) * StrataStyle.WOBBLE_VOX), 0, _band_tone.size() - 1)
	return _strata[f][_band_tone[yy]]
## Step 3b colour: ROCK below the plane = 3 brown tones by depth (noise-ragged bands), ROOT = 2 dark tones by column hash.
func _under_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.ROOT:
		return _root_tone[f][_hash(x, z, 5, UnderStyle.SALT) & 1]
	var n := UnderStyle.TONES.size()
	var frac := float(base_vox - y) / float(maxi(under.max_depth, 1))
	var u := frac * n + _wobble.get_noise_2d(x, z) * UnderStyle.TONE_JITTER
	return _under_tone[f][clampi(floori(u), 0, n - 1)]
## Faces of / next to a ledge column (voxel level; the cell-level rules below do not know the strip).
func _ledge_side(x: int, y: int, z: int, f: int, m: int, bi: int) -> Color:
	if m == OverworldVoxel.BUSH:
		return _bush_col[f]
	if m == OverworldVoxel.GRASS:
		return _grass_lip[f]
	if m == OverworldVoxel.STONE:
		return _lip[f][Style.ROCK]
	if m == OverworldVoxel.WATER:
		return _water_side[f]
	if y >= base_vox:
		return _strata_color(x, y, z, f)
	return _soil[f]
## Step 3c: sheet = light blue streaks, flush top face = river surface; foam = near white.
func _fall_color(x: int, y: int, z: int, f: int) -> Color:
	if f == 0:
		return _water_top
	var n := WfStyle.FALL_TONES.size()
	var r := _hash(x, z, 41, WfStyle.SALT)
	if r % 100 >= WfStyle.FALL_STREAK_PCT:
		return _fall_tone[f][0]
	var step: int = (y + (r / 100) % WfStyle.FALL_STREAK_PERIOD) / WfStyle.FALL_STREAK_PERIOD
	return _fall_tone[f][1 + step % (n - 1)]
func _foam_color(x: int, y: int, z: int, f: int) -> Color:
	return _foam_tone[f][_hash(x, z + y * 31, 43, WfStyle.SALT) % WfStyle.FOAM_TONES.size()]
## VoxelChunkMesher.face_color_fn.
func face_color(x: int, y: int, z: int, f: int, m: int) -> Color:
	if m == OverworldVoxel.FALL:
		return _fall_color(x, y, z, f)
	if m == OverworldVoxel.FOAM:
		return _foam_color(x, y, z, f)
	if not _stamp_lo.is_empty():
		var sl := _stamp_lo[x * (_nz * cell_vox) + z]
		if sl != 0 and y >= sl:
			return _stamp_color(x, y, z, f, m)
	if m == OverworldVoxel.PLANK or m == OverworldVoxel.WOOD or m == OverworldVoxel.FORD:
		return _bridge_color(x, y, z, f, m)
	var ix := x / cell_vox
	var iz := z / cell_vox
	var i := iz * _nx + ix
	var wet := _water[i] == 1
	if Style.ISLAND_DEBUG_RAMP and not _hvox.is_empty() and _land[i] == 1:
		return _lit(OverworldIsland.ramp_color(_hvox[i]), _face_light[f])
	if Style.ISLAND_DEBUG_REGIONS and not _region_kinds.is_empty() and _land[i] == 1:
		var rc: Color = Style.REGION_COLORS[_region_kinds[i]]
		if _mesa_ids[i] != 0:
			rc = rc.lerp(Color.WHITE, 0.45)
		return _lit(rc, _face_light[f])
	if WaterStyle.DEBUG_WATER and _land[i] == 1:
		return _lit(_debug_water_color(i), _face_light[f])
	if m == OverworldVoxel.ROAD or m == OverworldVoxel.TRAIL:
		return _path_color(x, y, z, f, m)
	if f >= 2 and not _pcol.is_empty():
		var wc: Variant = _path_wall_color(x, y, z, f, m)
		if wc != null:
			return wc
	# A stone top takes the rock colours (top and lip); everything else its cell biome.
	if _under_on and (m == OverworldVoxel.ROOT or (m == OverworldVoxel.ROCK and y < base_vox)):
		return _under_color(x, y, z, f, m)
	var bi: int = Style.ROCK if m == OverworldVoxel.STONE else _biomes[i]
	if m == OverworldVoxel.BUSH:
		return _bush_col[f]
	if f >= 2 and not _ledge.is_empty() and (_ledge_at(x, z) or _ledge_at(x + FACE_DIR[f].x, z + FACE_DIR[f].y)):
		return _ledge_side(x, y, z, f, m, bi)
	if f == 0:
		if wet:
			return _water_top
		var level := _levels[i]
		var alt := posmod(ix + iz + _parity_shift, 2) == 1
		var key := (bi * 2 + (1 if alt else 0)) * 64 + level
		var c: Variant = _top_cache.get(key)
		if c == null:
			c = _lit(Style.top_color(bi, alt, level), Style.LIGHT_TOP)
			_top_cache[key] = c
		return c
	if f == 1:
		return _soil[3]
	var d := FACE_DIR[f]
	var jx := ix + d.x
	var jz := iz + d.y
	if jx < 0 or jz < 0 or jx >= _nx or jz >= _nz or _land[jz * _nx + jx] == 0:
		# Slab edge: lip band on top, soil below.
		if y >= _top_y(i) - lip_vox:
			if wet:
				return _water_side[f]
			return _grass_lip[f] if m == OverworldVoxel.GRASS and _strata_on() else _lip[f][bi]
		if m == OverworldVoxel.CLAY:
			return _strata_color(x, y, z, f) if _strata_on() else _clay[f]
		return _soil[f]
	if wet:
		return _water_side[f]
	if not _hvox.is_empty() and _hvox[i] - _hvox[jz * _nx + jx] > lip_vox:
		if y < _top_y(i) - lip_vox:
			if not _wall.is_empty() and _wall[jz * _nx + jx] == 1:
				return _wall_tone[f][(y / FlatStyle.WALL_COURSE_VOX) % FlatStyle.WALL_COLORS.size()]   # step 4c: stone retaining wall onto a cut platform
			return _strata_color(x, y, z, f) if _strata_on() else _clay[f]   # island cliff: lip band on top, banded peach clay below
		if m == OverworldVoxel.GRASS and _strata_on():
			return _grass_lip[f]
	return _lip[f][bi]
## Top of cell i in voxels from the slab bottom.
func _top_y(i: int) -> int:
	return base_vox + (_hvox[i] if not _hvox.is_empty() else _levels[i] * level_vox)
## Height (voxels above the level-0 plane) of the exposed cliff face of cell (ix, iz): the biggest drop to a land neighbour,
## or the whole height above the plane towards the sea. 0 = no exposed face.
func _exposed(ix: int, iz: int) -> int:
	var h := _hvox[iz * _nx + ix]
	var e := 0
	for f in range(2, 6):
		var jx := ix + FACE_DIR[f].x
		var jz := iz + FACE_DIR[f].y
		if jx < 0 or jz < 0 or jx >= _nx or jz >= _nz or _land[jz * _nx + jx] == 0:
			e = maxi(e, h)
		else:
			e = maxi(e, h - _hvox[jz * _nx + jx])
	return e
func _debug_water_color(i: int) -> Color:
	if not _water_kind.is_empty():
		if _water_kind[i] == 1:
			return WaterStyle.DEBUG_RIVER_COLOR
		if _water_kind[i] == 2:
			return WaterStyle.DEBUG_POND_COLOR
	if not _mesa_ids.is_empty() and _mesa_ids[i] != 0:
		return WaterStyle.DEBUG_MESA_COLOR
	return WaterStyle.DEBUG_LAND_COLOR
func _wet_at(ix: int, iz: int) -> bool:
	if ix < 0 or iz < 0 or ix >= _nx or iz >= _nz:
		return false
	return _water[iz * _nx + ix] == 1
func _init_colors() -> void:
	var yaw := deg_to_rad(Stage3D.CAM_START_YAW + Style.VIEW_YAW_OFFSET)
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	_water_top = Style.water_color()
	_bank_top = _lit(Style.bank_lip_color(), Style.LIGHT_TOP)
	var soil := Style.soil_color()
	var wside := Style.water_side_color()
	var bank := Style.bank_lip_color()
	_face_light.resize(6)
	_lip.resize(6)
	_soil.resize(6)
	_water_side.resize(6)
	_shore.resize(6)
	_clay.resize(6)
	_wall_tone.resize(6)
	_strata.resize(6)
	_grass_lip.resize(6)
	_bush_col.resize(6)
	_under_tone.resize(6)
	_root_tone.resize(6)
	_fall_tone.resize(6)
	_foam_tone.resize(6)
	_init_strata()
	_road_top = []
	_road_side = []
	var road_tones: Array = [[PathCfg.ROAD_TOP_COLOR, PathCfg.ROAD_ALT_COLOR], [PathCfg.TRAIL_TOP_COLOR, PathCfg.TRAIL_ALT_COLOR]]
	for tones: Array in road_tones:
		_road_top.append([_lit(tones[0], Style.LIGHT_TOP), _lit(tones[1], Style.LIGHT_TOP)])
		_road_side.append([])
		(_road_side[_road_side.size() - 1] as Array).resize(6)
	_plank_top = [_lit(BridgeCfg.PLANK_TOP_COLOR, Style.LIGHT_TOP), _lit(BridgeCfg.PLANK_ALT_COLOR, Style.LIGHT_TOP)]
	_plank_side.resize(6)
	_rail_col.resize(6)
	_ford_top = []
	for fc in BridgeCfg.FORD_COLORS:
		_ford_top.append(_lit(fc, Style.LIGHT_TOP))
	_ford_side.resize(6)
	for f in 6:
		var light := Style.LIGHT_RIGHT
		if f >= 2:
			var out := Vector3(FACE_DIR[f].x, 0, FACE_DIR[f].y)
			light = Style.LIGHT_LEFT if out.dot(right) < 0.0 else Style.LIGHT_RIGHT
		_face_light[f] = Style.LIGHT_TOP if f == 0 else (1.0 if f == 1 else light)
		var per_biome: Array = []
		for b in 3:
			per_biome.append(_lit(Style.face_color(b), light))
		_lip[f] = per_biome
		_soil[f] = _lit(soil, light)
		_clay[f] = _lit(WaterStyle.CLAY_COLOR, light)
		var wt: Array = []
		for c in FlatStyle.WALL_COLORS:
			wt.append(_lit(c, light))
		_wall_tone[f] = wt
		var tones: Array = []
		for t in StrataStyle.TONES:
			tones.append(_lit(t, _face_light[f]))
		_strata[f] = tones
		_grass_lip[f] = _lit(Style.grass_top_color().lightened(StrataStyle.LIP_LIGHTEN), _face_light[f])
		_bush_col[f] = _lit(StrataStyle.BUSH_COLOR, _face_light[f])
		var ut: Array = []
		for c in UnderStyle.TONES:
			ut.append(_lit(c, _face_light[f]))
		_under_tone[f] = ut
		var rt: Array = []
		for c in UnderStyle.ROOT_TONES:
			rt.append(_lit(c, _face_light[f]))
		_root_tone[f] = rt
		var ft: Array = []
		for c in WfStyle.FALL_TONES:
			ft.append(_lit(c, _face_light[f]))
		_fall_tone[f] = ft
		var fm: Array = []
		for c in WfStyle.FOAM_TONES:
			fm.append(_lit(c, _face_light[f]))
		_foam_tone[f] = fm
		_plank_side[f] = _lit(BridgeCfg.PLANK_SIDE_COLOR, _face_light[f])
		_rail_col[f] = _lit(BridgeCfg.RAIL_COLOR, _face_light[f])
		var fs: Array = []
		for fc in BridgeCfg.FORD_COLORS:
			fs.append(_lit((fc as Color).darkened(PathCfg.SIDE_DARKEN), _face_light[f]))
		_ford_side[f] = fs
		_water_side[f] = _lit(wside, light)
		_shore[f] = _lit(bank, light)
		for rk in 2:
			(_road_side[rk] as Array)[f] = _lit((road_tones[rk][0] as Color).darkened(PathCfg.SIDE_DARKEN), _face_light[f])
	_stamp_tone = {}
	for sm: int in StampCfg.TONES:
		var per_face: Array = []
		for f in 6:
			var list: Array = []
			for c: Color in StampCfg.TONES[sm]:
				list.append(_lit(c, _face_light[f]))
			per_face.append(list)
		_stamp_tone[sm] = per_face
static func _lit(col: Color, f: float) -> Color:
	return Color(col.r * f, col.g * f, col.b * f, col.a)
## Tone index per absolute voxel y: bands BAND_MIN .. BAND_MAX thick, tone differs from the band below. Local rng, fixed salt.
func _init_strata() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = StrataStyle.STRATA_SALT
	var n := OverworldVoxel.MAX_HEIGHT + 8
	_band_tone.resize(n)
	var y := 0
	var tone := 1
	while y < n:
		var th := rng.randi_range(StrataStyle.BAND_MIN, StrataStyle.BAND_MAX)
		for k in mini(th, n - y):
			_band_tone[y + k] = tone
		y += th
		tone = (tone + 1 + rng.randi_range(0, StrataStyle.TONES.size() - 2)) % StrataStyle.TONES.size()
	_wobble = FastNoiseLite.new()
	_wobble.seed = StrataStyle.STRATA_SALT
	_wobble.frequency = StrataStyle.WOBBLE_FREQ
	_wobble.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
```

=== scripts/run/overworld_water.gd ===
```gdscript
class_name OverworldWater
extends RefCounted
## Step 2c: rivers, ponds and surface materials, run by OverworldIsland.build() after the mesas. Pure logic, no nodes.
## Sees only the island arrays, never rooms, nodes or paths. Noise / rng seed = island seed ^ WaterStyle.WATER_SALT.
## Tunables: data/run/overworld_water.gd.
##
## Rivers (1-2): a river starts at the foot of a mesa (the cell 2-3 cells out, on the highest ground, nearest to the
## middle of the gap between that mesa and its neighbour), runs through the valley between the two mesas and ends on a rim
## cell. The route is a 4-way A* on the island's own heights: a plain step costs 10, smooth noise adds a little so the
## river bends, cells far from any mesa cost more (it hugs the valley), rim cells cost more (it does not skim the coast),
## a rise costs per voxel (a gorge through a hill, only when nothing else reaches the sea), mesa cells and cells next to a
## mesa are blocked. The target is the rim cell nearest to where the valley ray (perpendicular to the line between the two
## mesa centres, through its middle) leaves the island, so the river crosses the island.
## Channel: the water surface is the bank height minus a depth that steps 1 -> 2 -> 3 voxels along the river and never
## rises (it can only stay or drop), the width steps 1 -> 2 -> 3 cells. Carving lowers heights_vox of every water cell to
## its surface, so water always sits below its banks (the lowland is the lowest ground, 4 voxels, the surface is at most
## 3 below it, never under 1).
## Ponds (1-3): small noisy ellipses on flat ground (every cell one height, every neighbour at least as high), clear of
## rivers, mesas and the coast; surface 1-2 voxels below the bank.
## Surface materials (isl.surface_mat, OverworldVoxel ids): WATER on water; STONE (grey) on cliff-foot patches (the lower
## side of a height step >= CLIFF_DROP, clumped by noise, plus a one cell scree ring) and on clumps in RUINED_HILL ground
## away from cliff edges; GRASS (mint) everywhere else. Cliff faces are peach clay: OverworldVoxelTerrain writes a CLAY
## run into every column that has a lower neighbour (the faces are read from isl.heights_vox).
## Outputs on the island: water (1 = water), water_kind (0 none, 1 river, 2 pond), surface_mat, rivers, ponds.
const Style = preload("res://data/run/overworld_style.gd")
const W = preload("res://data/run/overworld_water.gd")
const KEY_BITS := 20
const KEY_MASK := (1 << 20) - 1
const FAR := 999
var _isl: OverworldIsland
var _nx := 0
var _nz := 0
var _total := 0
var _rng := RandomNumberGenerator.new()
var _seed := 0
var _h0 := PackedInt32Array()          # heights before carving
var _coast := PackedInt32Array()       # 4-way distance to the sea, 1 on the rim
var _dmesa := PackedInt32Array()       # 4-way distance to the nearest mesa cell, FAR when there is none
var _nmesa := PackedByteArray()        # number of the nearest mesa (1..), 0 when none
var _wdist := PackedInt32Array()       # 4-way distance to the nearest water cell, FAR when there is none
var _have_water := false
var _water := PackedByteArray()
var _kind := PackedByteArray()
var _owner := PackedByteArray()        # river number (1..) of a river cell
var _surface := PackedByteArray()
var _mcost := PackedInt32Array()       # meander cost per cell
var _rim := PackedInt32Array()         # rim cells a river may end on
var _heap := PackedInt64Array()
var _scratch := PackedByteArray()
var _mouths: Array[int] = []
static func apply(isl: OverworldIsland, base_seed: int) -> void:
	var w := OverworldWater.new()
	w._run(isl, base_seed)
func _run(isl: OverworldIsland, base_seed: int) -> void:
	_isl = isl
	_nx = isl.nx
	_nz = isl.nz
	_total = _nx * _nz
	assert(_total < (1 << KEY_BITS), "OverworldWater: grid too big for the heap key")
	_seed = base_seed ^ W.WATER_SALT
	_rng.seed = _seed
	_h0 = isl.heights_vox.duplicate()
	var t := Time.get_ticks_usec()
	_prepare()
	t = isl._lap("water_prep", t)
	_make_rivers()
	t = isl._lap("rivers", t)
	_make_ponds()
	t = isl._lap("ponds", t)
	_make_surface()
	isl._lap("surface", t)
	isl.water = _water
	isl.water_kind = _kind
	isl.surface_mat = _surface
# --- preparation -----------------------------------------------------------------------------------
func _prepare() -> void:
	var sea := PackedByteArray()
	sea.resize(_total)
	for i in _total:
		sea[i] = 1 if _isl.land[i] == 0 else 0
	_coast = _bfs(sea)["dist"]
	var mres := _bfs(_isl.mesa_ids)
	_dmesa = mres["dist"]
	_nmesa = mres["ids"]
	for i in _total:
		if _dmesa[i] < 0:
			_dmesa[i] = FAR
	_water.resize(_total)
	_water.fill(0)
	_kind.resize(_total)
	_kind.fill(0)
	_owner.resize(_total)
	_owner.fill(0)
	_scratch.resize(_total)
	_scratch.fill(0)
	_wdist.resize(_total)
	_wdist.fill(FAR)
	_have_water = false
	var meander := _noise(_seed + 21, W.MEANDER_FREQ, 2)
	_mcost.resize(_total)
	_rim.clear()
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			_mcost[i] = int((meander.get_noise_2d(ix, iz) * 0.5 + 0.5) * float(W.MEANDER_AMP))
			if _isl.land[i] == 1 and _coast[i] == 1 and _isl.mesa_ids[i] == 0 and _dmesa[i] >= W.MESA_CLEAR:
				_rim.append(i)
	_isl.rivers.clear()
	_isl.ponds.clear()
## {dist: PackedInt32Array, ids: PackedByteArray}. 4-way distance to the nearest cell with src[i] != 0 (0 on those cells,
## -1 when none is reachable) and that cell's src value. Walks the whole grid, sea included.
func _bfs(src: PackedByteArray) -> Dictionary:
	var dist := PackedInt32Array()
	dist.resize(_total)
	dist.fill(-1)
	var ids := PackedByteArray()
	ids.resize(_total)
	var queue := PackedInt32Array()
	for i in _total:
		if src[i] != 0:
			dist[i] = 0
			ids[i] = src[i]
			queue.append(i)
	var head := 0
	while head < queue.size():
		var i := queue[head]
		head += 1
		for j in _nb4(i):
			if dist[j] == -1:
				dist[j] = dist[i] + 1
				ids[j] = ids[i]
				queue.append(j)
	return {"dist": dist, "ids": ids}
@warning_ignore("integer_division")
func _nb4(i: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var ix := i % _nx
	var iz := i / _nx
	if ix > 0:
		out.append(i - 1)
	if ix < _nx - 1:
		out.append(i + 1)
	if iz > 0:
		out.append(i - _nx)
	if iz < _nz - 1:
		out.append(i + _nx)
	return out
@warning_ignore("integer_division")
func _cell(i: int) -> Vector2i:
	return Vector2i(i % _nx, i / _nx)
static func _noise(noise_seed: int, freq: float, octaves: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_type = FastNoiseLite.FRACTAL_FBM if octaves > 1 else FastNoiseLite.FRACTAL_NONE
	n.fractal_octaves = octaves
	return n
func _refresh_wdist() -> void:
	_wdist = _bfs(_water)["dist"]
	for i in _total:
		if _wdist[i] < 0:
			_wdist[i] = FAR
	_have_water = true
# --- rivers ----------------------------------------------------------------------------------------
## [{a, b}] mesa indices (0-based; b = -1: no second mesa, the island centre stands in). First the pair of mesas closest to
## each other, then the next pair; with only one pair the second river starts under the other mesa.
func _river_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	var n := _isl.mesa_info.size()
	if n == 0:
		return specs
	if n == 1:
		specs.append({"a": 0, "b": -1})
		return specs
	var pairs: Array = []
	for a in n:
		for b in range(a + 1, n):
			var ca := Vector2(_isl.mesa_info[a]["centre"])
			var cb := Vector2(_isl.mesa_info[b]["centre"])
			pairs.append([ca.distance_to(cb), a, b])
	pairs.sort_custom(func(p: Array, q: Array) -> bool:
		if p[0] != q[0]:
			return p[0] < q[0]
		if p[1] != q[1]:
			return p[1] < q[1]
		return p[2] < q[2])
	specs.append({"a": pairs[0][1], "b": pairs[0][2]})
	if pairs.size() > 1:
		specs.append({"a": pairs[1][1], "b": pairs[1][2]})
	specs.append({"a": pairs[0][2], "b": pairs[0][1]})
	return specs
func _make_rivers() -> void:
	var want := _rng.randi_range(W.RIVERS_MIN, W.RIVERS_MAX)
	var made := 0
	for spec in _river_specs():
		if made >= want:
			break
		var route := _route_river(int(spec["a"]), int(spec["b"]))
		if route.is_empty():
			continue
		_carve_river(route, made)
		made += 1
## {path, source, mouth} or {}.
@warning_ignore("integer_division")
func _route_river(a: int, b: int) -> Dictionary:
	var ca := Vector2(_isl.mesa_info[a]["centre"])
	var cb := Vector2(_isl.box.get_center())
	if b >= 0:
		cb = Vector2(_isl.mesa_info[b]["centre"])
	var mid := (ca + cb) * 0.5
	var axis := cb - ca
	axis = axis.normalized() if axis.length() > 0.001 else Vector2.RIGHT
	var perp := Vector2(-axis.y, axis.x)
	var src := _pick_source(a + 1, mid)
	if src < 0:
		return {}
	# Valley rays: from the middle of the gap, both ways along the perpendicular, to where they leave the land.
	var rays: Array = []
	for side in [1, -1]:
		var dir := perp * float(side)
		var end := mid
		var ray_len := 0.0
		var t := 0.0
		while t < float(maxi(_nx, _nz)):
			var p := mid + dir * t
			var ix := roundi(p.x)
			var iz := roundi(p.y)
			if ix < 0 or iz < 0 or ix >= _nx or iz >= _nz or _isl.land[iz * _nx + ix] == 0:
				break
			end = p
			ray_len = t
			t += 1.0
		rays.append([ray_len, side, end])
	rays.sort_custom(func(p: Array, q: Array) -> bool:
		if p[0] != q[0]:
			return p[0] > q[0]
		return p[1] > q[1])
	var tries := 0
	for ray in rays:
		var end: Vector2 = ray[2]
		var cand: Array = []
		for r in _rim:
			cand.append([(Vector2(r % _nx, r / _nx) - end).length_squared(), r])
		cand.sort_custom(func(p: Array, q: Array) -> bool:
			if p[0] != q[0]:
				return p[0] < q[0]
			return p[1] < q[1])
		var tried: Array[int] = []
		for c in cand:
			if tries >= W.MOUTH_TRIES:
				break
			var target: int = c[1]
			if _near_any(target, tried, W.MOUTH_SPACING) or _near_any(target, _mouths, W.MOUTH_GAP):
				continue
			tried.append(target)
			tries += 1
			var path := _astar(src, target)
			if path.size() >= W.RIVER_MIN_LEN:
				return {"path": path, "source": src, "mouth": target}
	return {}
func _near_any(cell: int, others: Array[int], dist: int) -> bool:
	var c := _cell(cell)
	for o in others:
		var d := _cell(o)
		if absi(c.x - d.x) + absi(c.y - d.y) < dist:
			return true
	return false
## Source: on the nearest-mesa ground 2-3 cells from mesa `mesa_id` (1-based), highest ground first, then closest to `mid`.
@warning_ignore("integer_division")
func _pick_source(mesa_id: int, mid: Vector2) -> int:
	for pass_i in 2:
		var dmax: int = W.SOURCE_DIST_MAX if pass_i == 0 else W.SOURCE_DIST_RELAX
		var best := -1
		var best_s := -1.0e20
		for i in _total:
			if _isl.land[i] == 0 or _isl.mesa_ids[i] != 0 or _water[i] == 1 or _nmesa[i] != mesa_id:
				continue
			var dm := _dmesa[i]
			if dm < W.SOURCE_DIST_MIN or dm > dmax or _coast[i] < W.SOURCE_COAST_MIN:
				continue
			if _have_water and _wdist[i] <= W.RIVER_GAP + 2:
				continue
			var s := float(_h0[i]) * 2.0 - Vector2(i % _nx, i / _nx).distance_to(mid)
			if s > best_s:
				best = i
				best_s = s
		if best >= 0:
			return best
	return -1
func _passable(j: int) -> bool:
	if _isl.land[j] == 0 or _isl.mesa_ids[j] != 0 or _water[j] == 1:
		return false
	if _dmesa[j] < W.MESA_CLEAR:
		return false
	if _have_water and _wdist[j] <= W.RIVER_GAP:
		return false
	return true
func _step_cost(i: int, j: int) -> int:
	var c: int = W.STEP_COST + _mcost[j]
	var dm := _dmesa[j]
	if dm > W.OFF_VALLEY_FROM:
		c += mini(dm - W.OFF_VALLEY_FROM, W.OFF_VALLEY_CAP) * W.OFF_VALLEY_COST
	var dh := _h0[j] - _h0[i]
	if dh > 0:
		c += dh * W.UPHILL_COST
	if _coast[j] == 1:
		c += W.RIM_COST
	return c
func _heur(i: int, dst: int) -> int:
	var a := _cell(i)
	var b := _cell(dst)
	return (absi(a.x - b.x) + absi(a.y - b.y)) * W.STEP_COST
## Cell indices source -> target, or empty when the target cannot be reached.
func _astar(src: int, dst: int) -> PackedInt32Array:
	var g := PackedInt32Array()
	g.resize(_total)
	g.fill(-1)
	var came := PackedInt32Array()
	came.resize(_total)
	came.fill(-1)
	var closed := PackedByteArray()
	closed.resize(_total)
	_heap.clear()
	g[src] = 0
	_heap_push((_heur(src, dst) << KEY_BITS) | src)
	var found := false
	while not _heap.is_empty():
		var i := _heap_pop() & KEY_MASK
		if closed[i] == 1:
			continue
		closed[i] = 1
		if i == dst:
			found = true
			break
		for j in _nb4(i):
			if closed[j] == 1 or not _passable(j):
				continue
			var c := g[i] + _step_cost(i, j)
			if g[j] == -1 or c < g[j]:
				g[j] = c
				came[j] = i
				_heap_push(((c + _heur(j, dst)) << KEY_BITS) | j)
	var out := PackedInt32Array()
	if not found:
		return out
	var k := dst
	while k != -1:
		out.append(k)
		k = came[k]
	out.reverse()
	return out
func _heap_push(key: int) -> void:
	_heap.append(key)
	var c := _heap.size() - 1
	while c > 0:
		var p := (c - 1) >> 1
		if _heap[p] <= _heap[c]:
			break
		var tmp := _heap[p]
		_heap[p] = _heap[c]
		_heap[c] = tmp
		c = p
func _heap_pop() -> int:
	var top := _heap[0]
	var last := _heap[_heap.size() - 1]
	_heap.resize(_heap.size() - 1)
	var n := _heap.size()
	if n > 0:
		_heap[0] = last
		var p := 0
		while true:
			var l := p * 2 + 1
			if l >= n:
				break
			var c := l
			if l + 1 < n and _heap[l + 1] < _heap[l]:
				c = l + 1
			if _heap[p] <= _heap[c]:
				break
			var tmp := _heap[p]
			_heap[p] = _heap[c]
			_heap[c] = tmp
			p = c
	return top
## Carves the route into isl.heights_vox / _water. Surface never rises along the river; width cells join only when the
## bank beside them is 1..DEPTH_MAX voxels above that surface (so water always sits below its banks).
func _carve_river(route: Dictionary, index: int) -> void:
	var path: PackedInt32Array = route["path"]
	var n := path.size()
	var d2 := _rng.randf_range(W.DEPTH2_FROM_MIN, W.DEPTH2_FROM_MAX)
	var d3 := _rng.randf_range(W.DEPTH3_FROM_MIN, W.DEPTH3_FROM_MAX)
	var w2 := _rng.randf_range(W.WIDTH2_FROM_MIN, W.WIDTH2_FROM_MAX)
	var w3 := _rng.randf_range(W.WIDTH3_FROM_MIN, W.WIDTH3_FROM_MAX)
	var surf := 1 << 20
	var surfaces := PackedInt32Array()
	var max_width := 1
	for k in n:
		var i := path[k]
		var t := float(k) / float(maxi(n - 1, 1))
		var depth := 1
		if t >= d3:
			depth = W.DEPTH_MAX
		elif t >= d2:
			depth = 2
		var width := 1
		if t >= w3:
			width = 3
		elif t >= w2:
			width = 2
		max_width = maxi(max_width, width)
		surf = maxi(mini(surf, _h0[i] - depth), 1)
		surfaces.append(surf)
		var dirs: Array[Vector2i] = []
		if k > 0:
			dirs.append(_cell(i) - _cell(path[k - 1]))
		if k < n - 1:
			var o := _cell(path[k + 1]) - _cell(i)
			if dirs.is_empty() or dirs[0] != o:
				dirs.append(o)
		for d in dirs:
			for j in _footprint(i, d, width):
				_set_river_cell(j, i, surf, index + 1)
	var mouth: int = route["mouth"]
	_mouths.append(mouth)
	var count := 0
	for i in _total:
		if _owner[i] == index + 1:
			count += 1
	_isl.rivers.append({
		"index": index,
		"path": path,
		"surface": surfaces,
		"source": route["source"],
		"mouth": mouth,
		"reaches_rim": _coast[mouth] == 1,
		"cells": count,
		"max_width": max_width,
		"end_surface": surf,
	})
	_refresh_wdist()
func _footprint(i: int, d: Vector2i, width: int) -> Array[int]:
	var c := _cell(i)
	var p := Vector2i(d.y, d.x)
	var offs: Array[Vector2i] = [Vector2i.ZERO]
	if width == 2:
		offs = [Vector2i.ZERO, p]
	elif width >= 3:
		offs = [-p, Vector2i.ZERO, p]
	var out: Array[int] = []
	for o in offs:
		var x := c.x + o.x
		var z := c.y + o.y
		if x >= 0 and z >= 0 and x < _nx and z < _nz:
			out.append(z * _nx + x)
	return out
func _set_river_cell(j: int, centre: int, surf: int, owner_id: int) -> void:
	if j != centre:
		if _isl.land[j] == 0 or _isl.mesa_ids[j] != 0 or _dmesa[j] < W.MESA_CLEAR:
			return
		if _water[j] == 1 and _owner[j] != owner_id:
			return
		var dh := _h0[j] - surf
		if dh < 1 or dh > W.DEPTH_MAX:
			return
	if _water[j] == 1 and _owner[j] == owner_id:
		_isl.heights_vox[j] = mini(_isl.heights_vox[j], surf)
	else:
		_isl.heights_vox[j] = surf
	_water[j] = 1
	_kind[j] = 1
	_owner[j] = owner_id
# --- ponds -----------------------------------------------------------------------------------------
func _make_ponds() -> void:
	var want := _rng.randi_range(W.PONDS_MIN, W.PONDS_MAX)
	var noise := _noise(_seed + 31, W.POND_NOISE_FREQ, 1)
	var cands: Array[Dictionary] = []
	for _t in W.POND_TRIES:
		var c := _rng.randi_range(0, _total - 1)
		var rx := _rng.randf_range(W.POND_R_MIN, W.POND_R_MAX)
		var rz := _rng.randf_range(W.POND_R_MIN, W.POND_R_MAX)
		var depth := _rng.randi_range(W.POND_DEPTH_MIN, W.POND_DEPTH_MAX)
		var jitter := _rng.randf()
		if _isl.land[c] == 0 or _isl.mesa_ids[c] != 0 or _water[c] == 1:
			continue
		var shape := _pond_shape(c, rx, rz, noise)
		if not _pond_ok(shape):
			continue
		var score := jitter * 3.0 + minf(float(_coast[c]), 20.0) * 0.1
		var kind: int = _isl.region_kinds[c]
		if kind == Style.REGION_VILLAGE_BASIN or kind == Style.REGION_RIVER_VALLEY:
			score += W.POND_BASIN_BONUS
		cands.append({"idx": c, "score": score, "shape": shape, "depth": depth})
	cands.sort_custom(func(p: Dictionary, q: Dictionary) -> bool:
		if p["score"] != q["score"]:
			return p["score"] > q["score"]
		return p["idx"] < q["idx"])
	var centres: Array[Vector2] = []
	for cand in cands:
		if centres.size() >= want:
			break
		var cc := Vector2(_cell(cand["idx"]))
		var far_enough := true
		for o in centres:
			if o.distance_to(cc) < W.POND_SPACING:
				far_enough = false
		if not far_enough:
			continue
		centres.append(cc)
		var shape: PackedInt32Array = cand["shape"]
		var surf: int = _h0[cand["idx"]] - int(cand["depth"])
		for s in shape:
			_isl.heights_vox[s] = surf
			_water[s] = 1
			_kind[s] = 2
		_isl.ponds.append({
			"index": _isl.ponds.size(),
			"centre": cand["idx"],
			"cells": shape,
			"surface": surf,
			"depth": cand["depth"],
			"region_kind": _isl.region_kinds[cand["idx"]],
		})
	if not _isl.ponds.is_empty():
		_refresh_wdist()
## Cells of the noisy ellipse around c that are connected to c (c first).
@warning_ignore("integer_division")
func _pond_shape(c: int, rx: float, rz: float, noise: FastNoiseLite) -> PackedInt32Array:
	var cc := _cell(c)
	var rad := int(ceil(maxf(rx, rz))) + 1
	var side := 2 * rad + 1
	var mark := PackedByteArray()
	mark.resize(side * side)
	for dz in range(-rad, rad + 1):
		for dx in range(-rad, rad + 1):
			var x := cc.x + dx
			var z := cc.y + dz
			if x < 0 or z < 0 or x >= _nx or z >= _nz:
				continue
			var q := (float(dx) / rx) * (float(dx) / rx) + (float(dz) / rz) * (float(dz) / rz) + W.POND_WOBBLE * noise.get_noise_2d(x, z)
			if q < 1.0:
				mark[(dz + rad) * side + dx + rad] = 1
	var out := PackedInt32Array()
	var centre_local := rad * side + rad
	if mark[centre_local] == 0:
		return out
	var queue := PackedInt32Array([centre_local])
	mark[centre_local] = 2
	var head := 0
	while head < queue.size():
		var q := queue[head]
		head += 1
		var lx := q % side
		var lz := q / side
		out.append((cc.y + lz - rad) * _nx + cc.x + lx - rad)
		for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nxl: int = lx + off.x
			var nzl: int = lz + off.y
			if nxl < 0 or nzl < 0 or nxl >= side or nzl >= side:
				continue
			var nq := nzl * side + nxl
			if mark[nq] == 1:
				mark[nq] = 2
				queue.append(nq)
	return out
## Flat ground only: one height under the whole pond, every neighbour at least as high, clear of water, mesas and coast.
@warning_ignore("integer_division")
func _pond_ok(shape: PackedInt32Array) -> bool:
	if shape.size() < W.POND_MIN_CELLS:
		return false
	var h := _h0[shape[0]]
	for s in shape:
		_scratch[s] = 1
	var ok := true
	for s in shape:
		if _isl.land[s] == 0 or _isl.mesa_ids[s] != 0 or _h0[s] != h or _water[s] == 1:
			ok = false
		elif _wdist[s] < W.POND_RIVER_CLEAR or _coast[s] < W.POND_COAST_MIN or _dmesa[s] < W.POND_MESA_CLEAR:
			ok = false
		else:
			var c := _cell(s)
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dz == 0:
						continue
					var x := c.x + dx
					var z := c.y + dz
					if x < 0 or z < 0 or x >= _nx or z >= _nz:
						ok = false
						continue
					var n := z * _nx + x
					if _scratch[n] == 1:
						continue
					if _isl.land[n] == 0 or _isl.mesa_ids[n] != 0 or _water[n] == 1 or _h0[n] < h:
						ok = false
		if not ok:
			break
	for s in shape:
		_scratch[s] = 0
	return ok
# --- surface materials -----------------------------------------------------------------------------
func _make_surface() -> void:
	_surface.resize(_total)
	_surface.fill(0)
	var stone_noise := _noise(_seed + 41, W.STONE_FREQ, 2)
	var ruin_noise := _noise(_seed + 42, W.RUIN_FREQ, 2)
	# Cliffs are read from the heights before carving, so river banks do not turn into rock patches.
	var foot := PackedByteArray()
	var cliff := PackedByteArray()
	foot.resize(_total)
	cliff.resize(_total)
	for i in _total:
		if _isl.land[i] == 0:
			continue
		for j in _nb4(i):
			if _isl.land[j] == 0:
				continue
			var d := _h0[j] - _h0[i]
			if d >= W.CLIFF_DROP:
				foot[i] = 1
			if absi(d) >= W.CLIFF_DROP:
				cliff[i] = 1
	var foot_stone := PackedByteArray()
	foot_stone.resize(_total)
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _isl.land[i] == 0:
				continue
			if _water[i] == 1:
				_surface[i] = OverworldVoxel.WATER
				continue
			var s: int = OverworldVoxel.GRASS
			if foot[i] == 1 and stone_noise.get_noise_2d(ix, iz) * 0.5 + 0.5 >= W.STONE_FOOT_FROM:
				s = OverworldVoxel.STONE
				foot_stone[i] = 1
			elif _isl.region_kinds[i] == Style.REGION_RUINED_HILL and cliff[i] == 0 \
					and ruin_noise.get_noise_2d(ix, iz) * 0.5 + 0.5 >= W.RUIN_STONE_FROM:
				s = OverworldVoxel.STONE
			_surface[i] = s
	# Scree: one ring round the stone foot cells, on the same ground level, thinned by the same noise.
	var add := PackedInt32Array()
	for iz in _nz:
		for ix in _nx:
			var i := iz * _nx + ix
			if _surface[i] != OverworldVoxel.GRASS:
				continue
			if stone_noise.get_noise_2d(ix, iz) * 0.5 + 0.5 < W.SCREE_FROM:
				continue
			for j in _nb4(i):
				if foot_stone[j] == 1 and _h0[j] == _h0[i]:
					add.append(i)
					break
	for i in add:
		_surface[i] = OverworldVoxel.STONE
```

=== scripts/run/overworld_waterfall.gd ===
```gdscript
extends RefCounted
## Step 3c: waterfalls. Pure logic (RefCounted), no nodes, no class_name (use preload). Input: the island arrays after water (2c)
## and the underside (3b). Output: per river that reaches the rim, a thin sheet of FALL voxels in the sea columns next to the rim
## face, with a FOAM pile (and a little spray) at its lower end. OverworldVoxelTerrain writes the columns into the VoxelWorld.
## Sheet: starts at the water surface of the river's last cell (flush with it), 1 voxel thick, as wide as the river where it
## leaves the island (trimmed to FALL_MAX_VOX), runs down past the lowest rim floor of its columns by a seeded tail, ragged end.
## Direction: the river's last step if that cell is sea, else the first sea neighbour of the mouth cell (+X, -X, +Z, -Z).
## `cols` is flat, stride 5: [vx, vz, y_lo, foam_h, fall_h], sorted by (vx, vz). Column runs, bottom-up: AIR y_lo, FOAM foam_h,
## FALL fall_h. y_lo is a voxel y in the world (plane = base_vox). Deterministic: integer hashes of voxel coords + WfStyle.SALT,
## a river order fixed by the island, no global random. Tunables: data/run/overworld_waterfall.gd.
const WfStyle = preload("res://data/run/overworld_waterfall.gd")
const STRIDE := 5
## Same order as OverworldVoxelTerrain.FACE_DIR 2..5.
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
var falls: Array[Dictionary] = []   # {river, cell, dir, lat_lo, lat_hi, top_y, bottom_y, row_z, foam, length}
var cols := PackedInt32Array()
var fall_voxels := 0
var foam_voxels := 0
var build_ms := 0.0
var _nx := 0
var _nz := 0
var _cv := 4
var _base := 0
var _land := PackedByteArray()
var _heights := PackedInt32Array()
var _water := PackedByteArray()
var _kind := PackedByteArray()
var _under = null
var _entries := {}   # Vector2i(vx, vz) -> [y_lo, foam_h, fall_h]
## land / water / water_kind: per cell, row-major (iz * nx + ix). heights: heights_vox per cell. rivers: OverworldIsland.rivers.
## under: the underside profile (overworld_underside.gd) or null.
static func build(land: PackedByteArray, nx: int, nz: int, cell_vox: int, base_vox: int, heights: PackedInt32Array,
		water: PackedByteArray, water_kind: PackedByteArray, rivers: Array, under) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var w = (load("res://scripts/run/overworld_waterfall.gd") as GDScript).new()
	w._setup(land, nx, nz, cell_vox, base_vox, heights, water, water_kind, rivers, under)
	w.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return w
func _setup(land: PackedByteArray, nx: int, nz: int, cell_vox: int, base_vox: int, heights: PackedInt32Array,
		water: PackedByteArray, water_kind: PackedByteArray, rivers: Array, under) -> void:
	_nx = nx
	_nz = nz
	_cv = cell_vox
	_base = base_vox
	_land = land
	_heights = heights
	_water = water
	_kind = water_kind
	_under = under
	if not WfStyle.WATERFALLS_ENABLED or heights.is_empty():
		return
	assert(WfStyle.FALL_THICK_VOX >= 1 and WfStyle.FALL_THICK_VOX <= _cv, "FALL_THICK_VOX must fit in one cell")
	for rv in rivers:
		var river: Dictionary = rv
		if bool(river.get("reaches_rim", false)):
			_make_fall(river)
	for f in falls:
		_add_spray(f)
	_flatten()
func _is_sea(ix: int, iz: int) -> bool:
	return ix >= 0 and iz >= 0 and ix < _nx and iz < _nz and _land[iz * _nx + ix] == 0
func _fall_cell_ok(ix: int, iz: int, dir: Vector2i) -> bool:
	if ix < 0 or iz < 0 or ix >= _nx or iz >= _nz:
		return false
	var i := iz * _nx + ix
	return _land[i] == 1 and _water[i] == 1 and _kind[i] == 1 and _is_sea(ix + dir.x, iz + dir.y)
## Rim floor (voxel y of the lowest solid voxel, strands not counted) of land voxel column (vx, vz).
func _rim_floor(vx: int, vz: int) -> int:
	if _under == null or _under.depth.is_empty():
		return 0
	return maxi(_base - int(_under.depth[vx * _under.size_z + vz]), 0)
@warning_ignore("integer_division")
func _make_fall(river: Dictionary) -> void:
	var mouth: int = river["mouth"]
	var path: PackedInt32Array = river["path"]
	var mx := mouth % _nx
	var mz := mouth / _nx
	if _water[mouth] == 0:
		return
	var dir := Vector2i.ZERO
	if path.size() >= 2:
		var prev: int = path[path.size() - 2]
		var step := Vector2i(mx - prev % _nx, mz - prev / _nx)
		if absi(step.x) + absi(step.y) == 1 and _is_sea(mx + step.x, mz + step.y):
			dir = step
	if dir == Vector2i.ZERO:
		for d in DIRS:
			if _is_sea(mx + d.x, mz + d.y):
				dir = d
				break
	if dir == Vector2i.ZERO:
		return
	# Run of river cells along the rim, perpendicular to dir, through the mouth cell.
	var p := Vector2i(absi(dir.y), absi(dir.x))
	var lo_k := 0
	var hi_k := 0
	while -lo_k < WfStyle.FALL_RUN_MAX_CELLS and _fall_cell_ok(mx + p.x * (lo_k - 1), mz + p.y * (lo_k - 1), dir):
		lo_k -= 1
	while hi_k < WfStyle.FALL_RUN_MAX_CELLS and _fall_cell_ok(mx + p.x * (hi_k + 1), mz + p.y * (hi_k + 1), dir):
		hi_k += 1
	var m_lat := mx if p.x != 0 else mz
	var lat_lo := (m_lat + lo_k) * _cv
	var lat_hi := (m_lat + hi_k + 1) * _cv
	if lat_hi - lat_lo > WfStyle.FALL_MAX_VOX:
		lat_lo += (lat_hi - lat_lo - WfStyle.FALL_MAX_VOX) / 2
		lat_hi = lat_lo + WfStyle.FALL_MAX_VOX
	# Per lateral voxel: water top (exclusive y) of the river cell behind it and the rim floor of its land column.
	var tops: Array[int] = []
	var floor_min := 1 << 30
	for l in range(lat_lo, lat_hi):
		var k := l / _cv - m_lat
		var cx := mx + p.x * k
		var cz := mz + p.y * k
		tops.append(_base + _heights[cz * _nx + cx])
		var rx := l
		var rz := l
		if dir.x != 0:
			rx = mx * _cv + (_cv - 1 if dir.x > 0 else 0)
		else:
			rz = mz * _cv + (_cv - 1 if dir.y > 0 else 0)
		floor_min = mini(floor_min, _rim_floor(rx, rz))
	var rng := RandomNumberGenerator.new()
	rng.seed = (mouth * 7919) ^ WfStyle.SALT
	var tail := rng.randi_range(WfStyle.TAIL_MIN, WfStyle.TAIL_MAX)
	var bottom0 := maxi(floor_min - tail, 0)
	var top_max := 0
	for t in tops:
		top_max = maxi(top_max, t)
	if top_max - bottom0 < WfStyle.FALL_MIN_VOX:
		return
	# Sheet columns.
	var bottoms: Array[int] = []
	var row_z := 0
	for li in lat_hi - lat_lo:
		var l := lat_lo + li
		var yb := maxi(bottom0 - int(_hash(l, mouth, 3) % (WfStyle.TAIL_JITTER + 1)), 0)
		yb = mini(yb, tops[li] - 1)
		bottoms.append(yb)
	for li in lat_hi - lat_lo:
		var l := lat_lo + li
		var h := _foam_height(0, 0, l, 0)
		h = maxi(h, 1)
		var fall_h := tops[li] - bottoms[li] - h
		if fall_h < 0:
			h = tops[li] - bottoms[li]
			fall_h = 0
		for t in WfStyle.FALL_THICK_VOX:
			var c := _sea_col(mx, mz, dir, l, t)
			if c.x < 0:
				continue
			if t == 0 and li == (lat_hi - lat_lo) / 2:
				row_z = c.y
			_put(c, bottoms[li], h, fall_h)
	# Foam pile around the foot of the sheet.
	for lp in range(lat_lo - WfStyle.FOAM_SPREAD, lat_hi + WfStyle.FOAM_SPREAD):
		var dlat := maxi(maxi(lat_lo - lp, lp - (lat_hi - 1)), 0)
		var yb: int = bottoms[clampi(lp - lat_lo, 0, bottoms.size() - 1)]
		for o in WfStyle.FOAM_OUT + 1:
			var h := _foam_height(dlat, o, lp, 1)
			if h <= 0:
				continue
			var c := _sea_col(mx, mz, dir, lp, o)
			if c.x < 0 or _entries.has(c):
				continue
			_put(c, yb, h, 0)
	falls.append({
		"river": int(river["index"]), "cell": mouth, "dir": dir, "lat_lo": lat_lo, "lat_hi": lat_hi,
		"top_y": top_max, "bottom_y": bottom0, "row_z": row_z, "length": top_max - bottom0,
		"mx": mx, "mz": mz, "foam": 0,
	})
## Pile height at lateral distance `dlat` beside the sheet and `o` voxels out from it; 0 = none.
func _foam_height(dlat: int, o: int, lat: int, salt: int) -> int:
	var h := WfStyle.FOAM_H_MAX - maxi(dlat, o)
	if _hash(lat, o, 11 + salt) % 100 < WfStyle.FOAM_JITTER_PCT:
		h -= 1
	return h
## Sea voxel column `out` voxels out from the rim face of cell (mx, mz) towards dir, at lateral voxel `lat`.
## Vector2i(-1, -1) when it is outside the grid or not a sea column.
func _sea_col(mx: int, mz: int, dir: Vector2i, lat: int, out: int) -> Vector2i:
	var vx := lat
	var vz := lat
	if dir.x != 0:
		vz = lat
		vx = (mx + dir.x) * _cv + out if dir.x > 0 else (mx + dir.x) * _cv + (_cv - 1 - out)
	else:
		vx = lat
		vz = (mz + dir.y) * _cv + out if dir.y > 0 else (mz + dir.y) * _cv + (_cv - 1 - out)
	if vx < 0 or vz < 0 or vx >= _nx * _cv or vz >= _nz * _cv:
		return Vector2i(-1, -1)
	@warning_ignore("integer_division")
	if not _is_sea(vx / _cv, vz / _cv):
		return Vector2i(-1, -1)
	return Vector2i(vx, vz)
func _put(c: Vector2i, y_lo: int, foam_h: int, fall_h: int) -> void:
	if _entries.has(c):
		return
	_entries[c] = [y_lo, foam_h, fall_h]
## A few loose foam voxels above and around the pile.
func _add_spray(f: Dictionary) -> void:
	var dir: Vector2i = f["dir"]
	var mx: int = f["mx"]
	var mz: int = f["mz"]
	var chance := roundi(WfStyle.SPRAY_CHANCE * 1000.0)
	var made := 0
	for lp in range(int(f["lat_lo"]) - WfStyle.FOAM_SPREAD - 1, int(f["lat_hi"]) + WfStyle.FOAM_SPREAD + 1):
		for o in WfStyle.FOAM_OUT + 2:
			if made >= WfStyle.SPRAY_MAX:
				return
			var r := _hash(lp, o, 29)
			if r % 1000 >= chance:
				continue
			var c := _sea_col(mx, mz, dir, lp, o)
			if c.x < 0 or _entries.has(c):
				continue
			var y: int = int(f["bottom_y"]) + WfStyle.FOAM_H_MAX + 1 + (r / 1000) % (WfStyle.SPRAY_RISE_MAX + 1)
			_entries[c] = [y, 1, 0]
			made += 1
func _flatten() -> void:
	var keys: Array = _entries.keys()
	keys.sort()
	cols.clear()
	for k: Vector2i in keys:
		var e: Array = _entries[k]
		cols.append_array(PackedInt32Array([k.x, k.y, e[0], e[1], e[2]]))
		fall_voxels += int(e[2])
		foam_voxels += int(e[1])
	for f in falls:
		f["foam"] = foam_voxels
## Deterministic integer hash of 2 ints + a salt, 0 .. 0x7fffffff.
static func _hash(a: int, b: int, c: int) -> int:
	var x := ((a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ WfStyle.SALT) & 0xffffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff
	x = x ^ (x >> 16)
	return x & 0x7fffffff
## true when voxel column (vx, vz) is a sheet / foam / spray column of this plan (tests skip them like loose rocks).
func has_column(vx: int, vz: int) -> bool:
	return _entries.has(Vector2i(vx, vz))
func content_hash() -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(cols.to_byte_array())
	var flat := PackedInt32Array()
	for f in falls:
		var d: Vector2i = f["dir"]
		flat.append_array(PackedInt32Array([int(f["river"]), int(f["cell"]), d.x, d.y, int(f["lat_lo"]), int(f["lat_hi"]),
				int(f["top_y"]), int(f["bottom_y"]), int(f["row_z"])]))
	ctx.update(flat.to_byte_array())
	return ctx.finish().hex_encode()
func print_summary() -> void:
	print("waterfalls: %d, %d sheet voxels, %d foam voxels, %d columns, %.1f ms, hash %s" % [
			falls.size(), fall_voxels, foam_voxels, cols.size() / STRIDE, build_ms, content_hash().substr(0, 12)])
```

=== scripts/run/reward_screen.gd ===
```gdscript
extends Control
## After a won fight: gold, the rolled gear (added to RunState.bag), and the existing equipment window
## so gear can be changed before the next node. No rules here beyond calling Loot.
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const RunUi = preload("res://scripts/run/run_ui.gd")
const Unit = preload("res://scripts/battle/unit.gd")
@onready var gold_label: Label = $Center/Panel/Box/GoldLabel
@onready var cards: VBoxContainer = $Center/Panel/Box/Cards
@onready var equip_button: Button = $Center/Panel/Box/Buttons/EquipButton
@onready var continue_button: Button = $Center/Panel/Box/Buttons/ContinueButton
@onready var window = $EquipmentWindow
var _units: Array[Unit] = []
var _is_boss := false
func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	var node := RunMap.MapNode.new()  # layer 0 battle, used only when there is no current node
	if RunState.map != null and RunState.current_node != null:
		node = RunState.map.nodes[int(RunState.current_node)]
	_is_boss = node.type == RunMap.NodeType.BOSS
	var gold := Loot.gold_for(node, RunState.rng)
	RunState.gold += gold
	gold_label.text = "Gold +%d   (total %d)" % [gold, RunState.gold]
	var bonus := Loot.rarity_bonus_for(node)
	for i in Loot.rolls_for(node):
		var item := Loot.roll_item(RunState.rng, node.layer, bonus)
		var added := RunState.bag.add(item) != null
		cards.add_child(_make_card(item, added))
	for member in RunState.party:
		_units.append(_make_unit(member))
	window.set_party(_units)
	window.unit_requested.connect(_open_unit)
	window.equipment_changed.connect(_sync_unit)
	window.closed.connect(_sync_all)
	equip_button.disabled = _units.is_empty()
	equip_button.pressed.connect(func() -> void: _open_unit(_units[0]))
	continue_button.pressed.connect(_on_continue)
func _make_card(item: Item, added: bool) -> PanelContainer:
	var panel := RunUi.card()
	var box := VBoxContainer.new()
	panel.add_child(box)
	RunUi.label(box, item.display_name, RunUi.RARITY_COLORS[int(item.get_meta("rarity", 0))])
	RunUi.label(box, "Slot: %s" % item.kind_label(), Palette.INK_LIGHT)
	if not item.defense_summary().is_empty():
		RunUi.label(box, item.defense_summary(), Palette.INK_LIGHT)
	if item.ability != null and not item.ability.damage_dice.is_empty():
		RunUi.label(box, "Damage: %s%+d" % [item.ability.damage_dice, item.ability.damage_bonus], Palette.INK_LIGHT)
	var reqs := item.requirement_summary()
	RunUi.label(box, "Requires: %s" % (reqs if not reqs.is_empty() else "nothing"), Palette.INK_LIGHT)
	if added:
		RunUi.label(box, "Added to bag", Palette.ACCENT)
	else:
		RunUi.label(box, "Bag full - Discard", Palette.HP_RED)
	return panel
## The window edits Units, so each party member gets one with its HP and worn gear.
func _make_unit(member) -> Unit:
	var u := Unit.new(member.unit_data, Unit.Side.PLAYER, Vector2i.ZERO)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	for slot in Equipment.ALL_SLOTS:
		var worn: Item = member.equipment.get_item(slot)
		if worn != null:
			u.equipment.try_equip(worn, slot)
	u.hp = clampi(member.current_hp, 1, u.max_hp)
	return u
func _open_unit(u: Unit) -> void:
	window.open(u, RunState.bag, true)
## Copies what a Unit wears back into its RunState party member.
func _sync_unit(u: Unit) -> void:
	var i := _units.find(u)
	if i < 0:
		return
	var worn := Equipment.new()
	for slot in Equipment.ALL_SLOTS:
		var item: Item = u.equipment.get_item(slot)
		if item != null:
			worn.try_equip(item, slot)
	RunState.party[i].equipment = worn
func _sync_all() -> void:
	for u in _units:
		_sync_unit(u)
func _on_continue() -> void:
	_sync_all()
	RunFlow.go("victory" if _is_boss else "map")
```

=== scripts/run/run_flow.gd ===
```gdscript
extends Node
## Autoload "RunFlow". Scene switching for the run loop.
const SCENES := {
	"title": "res://scenes/run/title.tscn",
	"map": "res://scenes/run/run_map.tscn",
	"battle": "res://scenes/battle.tscn",
	"reward": "res://scenes/run/reward.tscn",
	"campfire": "res://scenes/run/campfire.tscn",
	"shop": "res://scenes/run/shop.tscn",
	"victory": "res://scenes/run/victory.tscn",
	"defeat": "res://scenes/run/defeat.tscn",
}
func go(state_name: String) -> void:
	if not SCENES.has(state_name):
		push_error("RunFlow.go: unknown state '%s'" % state_name)
		return
	get_tree().change_scene_to_file(SCENES[state_name])
```

=== scripts/run/run_map.gd ===
```gdscript
extends RefCounted
## The run's branching map: plain data, no nodes, no rendering. Built by map_generator.gd.
## Node ids are indexes into `nodes`; ids ascend layer by layer.
enum NodeType { BATTLE, ELITE, CAMPFIRE, SHOP, BOSS }
class MapNode extends RefCounted:
	var id := 0
	var layer := 0
	## Column 0..COLUMNS-1, left to right.
	var col := 0
	## A NodeType value.
	var type := 0
	## Ids of the nodes this one links to in the next layer.
	var next_ids: Array[int] = []
	## Layout offset in column/layer units, rolled once at generation.
	var pos_jitter := Vector2.ZERO
	## Shop nodes only: entries {item, price, sold}, rolled on the first visit and kept so a reopened shop matches.
	var shop_stock: Array = []
## layers[l] = Array[int] of the node ids in layer l, left to right. The last entry is the boss layer.
var layers: Array = []
var nodes: Array[MapNode] = []
var boss_id := -1
## Every node reachable by following links from `node_id`, excluding itself, ascending.
func reachable_from(node_id: int) -> Array[int]:
	var seen := {}
	var stack: Array[int] = [node_id]
	while not stack.is_empty():
		var cur: int = stack.pop_back()
		for n in nodes[cur].next_ids:
			if not seen.has(n):
				seen[n] = true
				stack.append(n)
	var out: Array[int] = []
	for k in seen.keys():
		out.append(k)
	out.sort()
	return out
```

=== scripts/run/run_map_view.gd ===
```gdscript
extends Node3D
## Renders RunState.map as the flat overworld map on the block terrain: roads are painted into the voxel terrain (step 5b: tan roads / trails,
## stairs; overworld_pathvox.gd; the decor strips only remain as a flat tint ribbon on reachable / walked roads), rooms are plain coloured square slabs with a type label above
## them (step 6c2: a stamped room, see overworld_stamp.gd, gets a thin frame instead, its prefab stands on the ground), the party is a small blue cube. No run rules here: reachable nodes come from RunMap links, state
## changes go through RunState / RunFlow.
## World coordinates are the overworld layout's: layout x -> X, layout y -> Z, height -> Y.
const MapGenerator = preload("res://scripts/run/map_generator.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudTheme: Theme = preload("res://ui/theme/tactics_theme.tres")
const MapTopBar = preload("res://scripts/run/map_top_bar.gd")
const OverworldLayoutScript = preload("res://scripts/run/overworld_layout.gd")
const OverworldTerrain = preload("res://scripts/run/overworld_terrain.gd")
const OverworldDecor = preload("res://scripts/run/overworld_decor.gd")
const OverworldStyle = preload("res://data/run/overworld_style.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")   # read-only: the battle's camera and PS1 constants
const Ps1Post = preload("res://scripts/battle/ps1_post.gd")
const MapPlate = preload("res://scripts/run/map_plate.gd")
const MapPixels = preload("res://data/run/map_pixels.gd")
const MapFurniture = preload("res://scripts/run/map_furniture.gd")
const OverworldSliceScript = preload("res://scripts/run/overworld/overworld_slice.gd")
const OverworldDebugConfig = preload("res://data/run/overworld_debug_config.gd")
const OverworldSitesScript = preload("res://scripts/run/overworld_sites.gd")
const OverworldSitesDebugScript = preload("res://scripts/run/overworld/overworld_sites_debug.gd")
const OverworldFlattenScript = preload("res://scripts/run/overworld_flatten.gd")
const OverworldPathsScript = preload("res://scripts/run/overworld_paths.gd")
const OverworldPathGhostScript = preload("res://scripts/run/overworld/overworld_path_ghost.gd")
const OverworldPathDotsScript = preload("res://scripts/run/overworld/overworld_path_dots.gd")
const OverworldHeadroomScript = preload("res://scripts/run/overworld_headroom.gd")
const OverworldBridgesScript = preload("res://scripts/run/overworld_bridges.gd")
const OverworldPathsDebugScript = preload("res://scripts/run/overworld/overworld_paths_debug.gd")
const OverworldDressingDebugScript = preload("res://scripts/run/overworld/overworld_dressing_debug.gd")   # step 7b: DEBUG_KEY of data/run/overworld_dressing.gd
const OverworldAnim = preload("res://scripts/run/overworld_anim.gd")   # step 7c: smoke emitters / builder, tunables in data/run/overworld_anim.gd
const OverworldAnimDebugScript = preload("res://scripts/run/overworld/overworld_anim_debug.gd")   # step 7c: KEY of data/run/overworld_anim.gd
const OverworldPathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
const OverworldStampScript = preload("res://scripts/run/overworld_stamp.gd")
const StampCfg = preload("res://data/run/overworld_stamp.gd")
const CampaignText = preload("res://data/run/campaign_text.gd")
const CARD_SCENE: PackedScene = preload("res://scenes/run/encounter_card.tscn")
## Id of the start pseudo-room.
const START_ID := OverworldLayoutScript.START_ID
# Camera: the battle's (Stage3D.CAM_FOV / CAM_PITCH / CAM_START_YAW, Q/E 90 degree snaps, wheel zoom 0.9).
# The map is laid out along X, so its first view is one snap (-90) away from the battle's start yaw: layers
# run up-right on screen (start bottom-left, boss top-right). Q/E still turn it in the same steps.
const START_YAW_OFFSET := -90.0
const CAMERA_MARGIN := 5.0       # world units kept free around the framed markers
const PAN_MARGIN := 3.0          # the camera centre may leave the marker bounds by this much
const PAN_PITCH_SCALE := 0.643   # sin(40 degrees): a screen pixel up is 1/this ground units
const HOME_TIME := 0.25          # Space glides back to the framed view in this many seconds
const FOCUS_TIME := 0.4          # focus_target() (map open, F) glides to the current + reachable rooms in this many seconds
const FOCUS_MARGIN := 3.0        # world units kept free around the framed rooms (tighter than CAMERA_MARGIN)
const PAN_KEY_SPEED := 0.6       # WASD pan: ground units per second per unit of camera distance (scales with zoom)
const PAN_KEY_FAST := 2.0        # Shift held: WASD speed multiplier
## Sun like the battle's (fixed in the world, no shadows: the map is far bigger than the shadow range).
const SUN_COLOR := Color(1.0, 0.92, 0.78)
const SUN_ENERGY := 1.25
const SUN_ROTATION := Vector3(-50.0, -35.0, 0.0)
## Party token: a small cube whose centre rides this high (its bottom clears the slab and the road strips).
const TOKEN_SIZE := 0.5
const TOKEN_LIFT := 0.5
const TOKEN_COLOR := Color("#3a5fd0")
const TOKEN_SPEED := 12.0   # world units per second
## Room slabs: flat squares of the room's footprint, this high, with a darker side.
const SLAB_HEIGHT := 0.25
const SIDE_DARKEN := 0.35
## Top colours by RunMap.NodeType: BATTLE, ELITE, CAMPFIRE, SHOP, BOSS; and the start platform.
const TYPE_TOPS: Array[Color] = [
	Color("#a05050"), Color("#7b5ea7"), Color("#b87333"), Color("#4a8a5a"), Color("#b09a4a"),
]
const START_TOP := Color("#9aa88a")
const BATTLE_REACH_TOP := Color("#e07a7a")   # the other types blink towards base.lightened(REACH_LIGHTEN)
const REACH_LIGHTEN := 0.25
const VISITED_DARKEN := 0.2
const BLINK_SPEED := 2.2                     # radians per second: a slow blink
## Road strips (built by OverworldDecor.build); only the top colour changes with the state.
const ROAD_REACH_TOP := Color("#f5e6a8")
const ROAD_VISITED_TOP := Color("#a8a493")
## Room labels: the HUD font, no outline, a little above the slab.
const TYPE_NAMES: Array[String] = ["Battle", "Elite", "Campfire", "Shop", "Boss"]
const LABEL_FONT_SIZE := 16
const LABEL_PIXEL_SIZE := 0.03
const LABEL_LIFT := 1.4
## Picking box: invisible, the room footprint this high.
const PICK_HEIGHT := 1.0
## The name plate hangs this many pixels under the top bar.
const PLATE_GAP := 8.0
## The region plate sits this many pixels from the left edge, shows for REGION_HOLD seconds, then fades over REGION_FADE.
const REGION_PLATE_X := 16.0
## Seed plate (top right, same row as the other plates) and compass plate (bottom left): pixels from the screen edge.
const SEED_PLATE_X := 16.0
const COMPASS_MARGIN := Vector2(16.0, 16.0)
const COMPASS_PX := 64.0        # the 16 x 16 sprite drawn at 4x
## True map north as (x, z) on the ground: layers run west to east along +X (the boss end is east), so north is -Z.
const MAP_NORTH := Vector2(0.0, -1.0)
const REGION_HOLD := 2.0
const REGION_FADE := 0.6
## _hover_id when the cursor is over no room (START_ID is -1).
const NO_HOVER := -2
## A road counts as hovered when the cursor ray passes this close to it (world units).
const ROAD_HOVER_RADIUS := 0.5
## Route cost of passing through a room that is not done yet (the walk stops there), so routes keep to rooms already done when they can.
const DETOUR_PENALTY := 1000.0
## Debug, survives scene reloads: node clicks return straight to the map instead of entering the node.
static var _skip_enabled := false
## Ids walked in the current run. Reset when RunState.map is a different map.
static var _visited: Array[int] = []
static var _visited_map: RunMap = null
## Yaw the player left the camera at, survives scene reloads (battle -> map) so the view doesn't spin back to the start yaw.
static var _last_yaw := NAN
@onready var camera: Camera3D = $CameraRig/Camera
@onready var _rig: Node3D = $CameraRig
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var sun: DirectionalLight3D = $Sun
@onready var top_bar: MapTopBar = $UI/TopBar
@onready var skip_button: Button = $UI/TopBar/Row/SkipButton
var map: RunMap
var layout: OverworldLayoutScript.OverworldLayout
var token: MeshInstance3D
var _points: Array[Vector3] = []
var _height_fn := Callable()
var _roads := {}        # Vector2i(from_id, to_id) -> Array[Vector2i] corridor cells, door to door
var _road_tops := {}    # Vector2i -> StandardMaterial3D (the top surface of that road's mesh)
var plate: MapPlate
var region_plate: MapPlate
var seed_plate: MapPlate
var compass_plate: MapPlate
var _terrain: OverworldTerrain.Terrain
var _paths = null           # step 5a: OverworldPaths result of the placed layout, null when no sites were placed
var _bridge_plan = null     # step 5c-1: OverworldBridges (bridge decks, rails, fords), null when no sites were placed
var _stamp = null           # step 6c2: OverworldStamp (prefab per room: stand point, height, frame), null when nothing was stamped
var _path_plan = null       # step 5b: OverworldPathVox (voxel roads / trails / stairs, floor height per path voxel), null when no sites were placed
var _card: Control          # the encounter card, open while the token waits at a room
var _walk_start := Vector3.ZERO   # where the token stood before the current walk (TURN BACK returns here)
var _hover_id := NO_HOVER
var _hover_edge := Vector2i(NO_HOVER, NO_HOVER)   # road (from_id, to_id) under the cursor when no room is
var _preview: MultiMeshInstance3D = null          # dotted preview of the hovered room / road, null when nothing is hovered
var _preview_key := ""
var _walk_route: Array[int] = []                   # full route to the room that was clicked; its preview stays up while the token walks
var _road_lines := {}                              # Vector2i(from_id, to_id) -> Array[Vector3] floor-height polyline, for road hover
var _adjacency := {}                               # room id -> Array[Vector2i(neighbour id, road length in cells)], roads walk both ways
var _walk_pts: Array[Vector3] = []                 # the walk in progress (TURN BACK retraces it)
var _walk_origin_id := START_ID                    # room the walk in progress started from
var _arrive_from := START_ID                       # room before the one the walk stops at
var _token_target := NO_HOVER
var _plate_text := ""
var _token_id := START_ID
# Camera state (see "camera" below).
var yaw_degrees := Stage3D.CAM_START_YAW + START_YAW_OFFSET:
	set(value):
		yaw_degrees = value
		if _rig != null:
			_rig.rotation_degrees.y = value
var yaw_target := Stage3D.CAM_START_YAW + START_YAW_OFFSET
var _yaw_tween: Tween
var _home_tween: Tween
var _distance := 60.0       # current camera distance from the rig
var _fit_distance := 60.0   # distance that frames every marker (Space returns here)
var _rig_home := Vector3.ZERO
var _pan_min := Vector2.ZERO
var _pan_max := Vector2.ZERO
var _panning := false
var _moved := false         # the player panned or zoomed: a resize must not undo it
var _focused := false       # the last camera command was focus_target(): a resize re-frames that, not the whole slab
## id -> {top: StandardMaterial3D, base: Color, lit: Color}; reachable rooms only get blinked in _process.
var _marks := {}
var _reachable := {}    # id -> true
var _cur_from := START_ID
var _moving := false
var _time := 0.0
func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	if RunState.map == null:
		RunState.map = MapGenerator.generate(RunState.rng)
	map = RunState.map
	if map != _visited_map:
		_visited.clear()
		_visited_map = map
		_last_yaw = NAN   # a new run starts at the start yaw
	if not is_nan(_last_yaw):
		yaw_target = _last_yaw
		yaw_degrees = _last_yaw
	# The first layout only sizes and places the terrain grid (terrain first). Step 4c replaces it with the layout of the placed sites.
	layout = OverworldLayoutScript.build(map, RunState.seed)
	_build_look()
	# Terrain and decoration are always shown in full.
	var terrain := OverworldTerrain.build(layout, RunState.seed)
	add_child(terrain)
	_terrain = terrain
	var placed = null
	if OverworldVoxel.PARITY_VOXEL_TERRAIN:
		placed = _place_sites(terrain)
		_mount_voxel_terrain(terrain, placed)
	for road in layout.roads:
		_roads[Vector2i(road["from_id"], road["to_id"])] = road["cells"]
	# The camera frames the land, walls included: the corners of the bounding box of the land cells (not of the grid).
	# Default framing, Space (fit whole slab) and the WASD / pan clamps all read _points, so they follow it.
	var land_rect := _land_bounds(terrain)
	var slab_min := Vector3(land_rect.position.x, float((terrain.get_meta("min") as Vector3).y), land_rect.position.y)
	var slab_max := Vector3(land_rect.end.x, float((terrain.get_meta("max") as Vector3).y), land_rect.end.y)
	print("camera: land bounding box x[%.1f .. %.1f] z[%.1f .. %.1f], %d x %d cells (grid %d x %d)" % [
			slab_min.x, slab_max.x, slab_min.z, slab_max.z, roundi(land_rect.size.x), roundi(land_rect.size.y), terrain.nx, terrain.nz])
	for cx in [slab_min.x, slab_max.x]:
		for cy in [slab_min.y, slab_max.y]:
			for cz in [slab_min.z, slab_max.z]:
				_add_point(Vector3(cx, cy, cz))
	_height_fn = OverworldDecor.height_fn_from_terrain(terrain)
	var decor := OverworldDecor.build(layout, _height_fn, RunState.seed)
	add_child(decor)
	# Step 7b debug: props / props hidden / exclusion map (DEBUG_KEY). Read-only.
	var dress_dbg := OverworldDressingDebugScript.new()
	dress_dbg.name = "DressingDebug"
	decor.add_child(dress_dbg)
	dress_dbg.setup(decor)
	_collect_roads(decor)
	var cur = RunState.current_node
	var from_id: int = START_ID if cur == null else int(cur)
	_cur_from = from_id
	var options: Array = map.layers[0] if cur == null else map.nodes[int(cur)].next_ids
	for id in options:
		# Only a node whose road exists can be chosen.
		if _has_road(from_id, id):
			_reachable[id] = true
	if _path_plan != null:
		_install_ribbons(decor)
		_road_tops.clear()
		_collect_roads(decor)
	# Mist: drifting clouds far from the reachable rooms (see map_furniture.gd). Step 7c: they float above the stamped prefabs.
	var stamp_plan = terrain.get_meta("stamp_plan") if terrain.has_meta("stamp_plan") else null
	var furniture := MapFurniture.new()
	furniture.name = "MapFurniture"
	add_child(furniture)
	# Mist clouds removed (white blobs at the edge / on the plain). map_furniture.gd untouched; call build_mist again to bring them back.
	# Step 7c: smoke from chimneys and campfires / braziers (one draw call). Under MapFurniture, so the props toggle hides it with the mist.
	var smoke := OverworldAnim.build_smoke(OverworldAnim.stamp_emitters(stamp_plan), RunState.seed)
	furniture.add_child(smoke)
	var anim_dbg := OverworldAnimDebugScript.new()
	anim_dbg.name = "AnimDebug"
	add_child(anim_dbg)
	anim_dbg.setup(terrain.get_node_or_null("VoxelSlab"), smoke)
	for n in map.nodes:
		_build_marker(n.id, n.type)
	_build_marker(START_ID, -1)
	_build_token(cur)
	_refresh_states()
	_fit_camera(true)
	get_viewport().size_changed.connect(_fit_camera)
	top_bar.add_theme_stylebox_override("panel", HudStyle.frame())
	top_bar.resized.connect(_fit_camera)   # the bar is tall now and only gets its size after layout
	plate = MapPlate.new()
	top_bar.get_parent().add_child(plate)
	region_plate = MapPlate.new()
	region_plate.pin_left(REGION_PLATE_X)
	top_bar.get_parent().add_child(region_plate)
	seed_plate = MapPlate.new()
	seed_plate.pin_corner(Control.PRESET_TOP_RIGHT, Vector2(SEED_PLATE_X, 0.0))
	top_bar.get_parent().add_child(seed_plate)
	seed_plate.set_text("SEED %d" % RunState.seed)
	compass_plate = MapPlate.new()
	compass_plate.pin_corner(Control.PRESET_BOTTOM_LEFT, COMPASS_MARGIN)
	top_bar.get_parent().add_child(compass_plate)
	compass_plate.make_dial(MapPixels.sprite("compass"), COMPASS_PX)
	top_bar.resized.connect(_place_plate)
	_place_plate()
	top_bar.refresh()
	skip_button.pressed.connect(_on_skip_pressed)
	_update_skip_text()
	focus_target(false)   # map open (the scene reloads after every arrival): start already framed, no glide from the whole slab
func _process(delta: float) -> void:
	_time += delta
	_key_pan(delta)
	# Reachable rooms blink slowly between their normal and their lighter top.
	var k := 0.5 + 0.5 * sin(_time * BLINK_SPEED)
	for id in _reachable:
		var m: Dictionary = _marks[id]
		(m["top"] as StandardMaterial3D).albedo_color = (m["base"] as Color).lerp(m["lit"], k)
	_poll_hover()
	_update_preview()
	_update_plate()
	compass_plate.set_dial_angle(_compass_degrees())
# --- world helpers -----------------------------------------------------------------------
func _ground(p: Vector2) -> float:
	return maxf(float(_height_fn.call(p)), 0.0) if _height_fn.is_valid() else 0.0
## Centre of a room's slab at ground level (the footprint centre is half-way between cells for even sides).
func _room_center(id: int) -> Vector3:
	var p: Vector2 = layout.node_pos[id]
	return Vector3(p.x, _ground(p), p.y)
## Step 6c2: where the token stands at a room: just outside the entrance of its prefab, the room centre when it has none.
func _stand_center(id: int) -> Vector3:
	if _stamp != null and _stamp.has_entry(id):
		return _stamp.stand_point(id)
	return _room_center(id)
## Step 6c2: height of the marker's top above the room's ground: the slab, or the tallest voxel of its prefab (the label hangs above it).
func _marker_top(id: int) -> float:
	if _stamp != null and _stamp.has_entry(id):
		return maxf(StampCfg.FRAME_HEIGHT, _stamp.height_world(id))
	return SLAB_HEIGHT
## Outer edge, in world x / z, of the bounding box of the land cells' blocks (Rect2: position = min corner, size in cells).
## Falls back to the whole grid when the terrain has no land.
static func _land_bounds(t: OverworldTerrain.Terrain) -> Rect2:
	var lo := Vector2i(t.nx, t.nz)
	var hi := Vector2i(-1, -1)
	for iz in t.nz:
		for ix in t.nx:
			if t.land[iz * t.nx + ix] == 1:
				lo = Vector2i(mini(lo.x, ix), mini(lo.y, iz))
				hi = Vector2i(maxi(hi.x, ix), maxi(hi.y, iz))
	if hi.x < 0:
		return Rect2(float(t.x0) - 0.5, float(t.z0) - 0.5, float(t.nx), float(t.nz))
	return Rect2(Vector2(t.x0 + lo.x, t.z0 + lo.y) - Vector2(0.5, 0.5), Vector2(hi - lo + Vector2i.ONE))
## Steps 4a - 5a. Scores and picks the sites on the finished terrain, routes the RunMap edges between the site footprints, then flattens
## footprints + aprons in the terrain arrays (OverworldFlatten) and swaps `layout` for the layout of the sites (rooms = footprints, node_pos,
## roads, doors, door_candidates, traits), so picking and tokens read the placed nodes. Returns the sites, or null when nothing was placed
## (slab terrain without exact heights, a node without a site, an edge without a road): then the old layout and terrain stay as they were.
func _place_sites(terrain: OverworldTerrain.Terrain) -> Variant:
	var total := terrain.nx * terrain.nz
	if terrain.heights_vox.size() != total:
		return null
	var t0 := Time.get_ticks_usec()
	var ledges := OverworldVoxelTerrain.ledge_cells(terrain)
	var nx := terrain.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * nx + ix] == 1
	var sites = OverworldSitesScript.build(terrain, map, RunState.seed, ledge_fn)
	if not sites.failed.is_empty() or sites.sites.size() != map.nodes.size() + 1:
		push_warning("run_map_view: %d node(s) found no site, old room layout kept" % sites.failed.size())
		return null
	if not sites.crossings.is_empty():
		push_warning("run_map_view: %d edge crossing(s) left after the re-picks" % sites.crossings.size())
	var rooms := {}
	for id in sites.sites:
		rooms[id] = (sites.sites[id] as Object).rect
	var placed := OverworldLayoutScript.build_from_rooms(map, rooms)
	if not placed.failed.is_empty():
		push_warning("run_map_view: %d edge(s) found no road between the sites, old room layout kept" % placed.failed.size())
		return null
	var flat = OverworldFlattenScript.apply(terrain, sites, RunState.seed)
	for id in flat.recs:
		placed.traits[id] = flat.traits(id)
	# Step 5a: terrain-aware A* replaces the old corridor roads (same road structure + class / kinds / rises). Edges A* cannot route keep
	# the old corridor. Nothing is drawn differently yet: decor and tokens read the new cells.
	var routed = OverworldPathsScript.route(terrain, map, placed, RunState.seed)
	routed.apply_to(placed)
	_paths = routed
	# Step 5b: roads, trails and stairs as voxel columns (the voxel terrain reads the plan from the terrain meta), floor heights for the tokens.
	var vox = OverworldPathVoxScript.build(terrain, routed, placed)
	terrain.set_meta("path_plan", vox)
	_path_plan = vox
	# Step 5c-1: bridges (road) and fords (trail) over the water cells of the routed paths; writes the deck floor into the path profiles.
	var bplan = OverworldBridgesScript.build(terrain, routed, vox)
	terrain.set_meta("bridge_plan", bplan)
	_bridge_plan = bplan
	# Step 6c2: prefabs on the sites (voxel plan read from the terrain meta by the voxel terrain), stand points / heights for the markers.
	if StampCfg.ENABLED:
		var stamp = OverworldStampScript.build(terrain, sites, routed, vox, RunState.seed)
		terrain.set_meta("stamp_plan", stamp)
		_stamp = stamp
		for line in stamp.explain_all():
			print("[stamp] ", line)
		for line in stamp.check(terrain):
			push_warning("stamp: " + line)
		print("stamp: %.1f ms, hash %s" % [stamp.build_ms, stamp.content_hash().substr(0, 12)])
	# bridge_cells: every road cell over water (bridges, fords and the fallback corridors), as before.
	var bridges := {}
	for road in placed.roads:
		for c: Vector2i in road["cells"]:
			var wx := c.x - terrain.x0
			var wz := c.y - terrain.z0
			if wx >= 0 and wz >= 0 and wx < terrain.nx and wz < terrain.nz and terrain.water[wz * terrain.nx + wx] == 1:
				bridges[c] = true
	terrain.set_meta("bridge_cells", bridges)
	terrain.set_meta("river_crossings", OverworldTerrain.count_groups(bridges))
	layout = placed
	print("sites placed: %d, %d cells flattened, sites %.1f ms, flatten %.1f ms, total %.1f ms, hash %s / %s" % [
			sites.sites.size(), flat.changed, sites.build_ms, flat.build_ms, (Time.get_ticks_usec() - t0) / 1000.0,
			sites.content_hash().substr(0, 12), flat.content_hash().substr(0, 12)])
	for line in flat.explain_all():
		print("[flatten] ", line)
	for line in routed.explain_all():
		print("[paths] ", line)
	print("paths: A* %.1f ms, hash %s" % [routed.build_ms, routed.content_hash().substr(0, 12)])
	for line in vox.explain_all():
		print("[pathvox] ", line)
	print("pathvox: %.1f ms, hash %s" % [vox.build_ms, vox.content_hash().substr(0, 12)])
	for line in bplan.explain_all():
		print("[bridges] ", line)
	for line in bplan.check(routed, vox):
		push_warning("bridges: " + line)
	return sites
## Step 1c: swaps the terrain's Slab mesh for VoxelWorld + chunk mesher (same cells, heights, colours). Terrain data and meta stay.
## `placed` = the sites of _place_sites (null = none): the sites debug view shows them instead of scoring again.
func _mount_voxel_terrain(terrain: OverworldTerrain.Terrain, placed: Variant = null) -> void:
	var t0 := Time.get_ticks_usec()
	var vt := OverworldVoxelTerrain.build(terrain)
	var view := VoxelChunkView.new()
	view.name = "VoxelSlab"
	view.position = vt.origin
	view.mesher.cull_floor = true
	view.mesher.face_color_fn = vt.face_color
	terrain.add_child(view)
	view.setup(vt.world)
	# Step 5c-3: headroom of every path column (2 air voxels above the floor). Reported, never fixed up.
	if vt.path_plan != null:
		var head: Array[String] = OverworldHeadroomScript.check(vt.world, vt.base_vox, vt.path_plan, vt.bridge_plan)
		for line in head:
			push_warning(line)
		print("headroom: %d problems, %d tunnel columns, %d bridge voxels" % [head.size(), vt.path_tunnel, vt.bridge_voxels])
	# Step 5c-4: see-through floor of stairs / tunnels that land hides (F4 toggles).
	if vt.path_plan != null:
		var ghost := OverworldPathGhostScript.new()
		ghost.name = "PathGhost"
		terrain.add_child(ghost)
		ghost.setup(terrain)
	# Step 3c debug: cross-section slice + hide props (keys in data/run/overworld_debug_config.gd).
	var slice := OverworldSliceScript.new()
	slice.name = "SliceDebug"
	slice.position = vt.origin
	terrain.add_child(slice)
	slice.setup(view, vt, self)
	# Step 4a debug: candidate scores of the story / battle sites (F9 heatmap + chosen sites, F10 type). Read-only. Step 4c: shows the sites
	# that were placed; scored here (on the flattened terrain) only when none were placed.
	var sites_dbg := OverworldSitesDebugScript.new()
	sites_dbg.name = "SitesDebug"
	terrain.add_child(sites_dbg)
	sites_dbg.setup(terrain, func(): return placed if placed != null else OverworldSitesScript.build(terrain, map, RunState.seed, vt.has_ledge), placed != null or OverworldDebugConfig.SITES_BUILD_ON_LOAD)
	# Step 5a debug: routed paths coloured by class (PATHS_KEY). Read-only.
	if _paths != null:
		var paths_dbg := OverworldPathsDebugScript.new()
		paths_dbg.name = "PathsDebug"
		terrain.add_child(paths_dbg)
		paths_dbg.setup(terrain, _paths, _bridge_plan)
	var slab := terrain.get_node_or_null("Slab")
	if slab != null:
		terrain.remove_child(slab)
		slab.queue_free()
	print("voxel terrain: %d x %d x %d voxels, fill %.1f ms, total %.1f ms, hash %s" % [
			vt.world.size_x, vt.world.max_y, vt.world.size_z, vt.build_ms, (Time.get_ticks_usec() - t0) / 1000.0, vt.world.hash()])
func _add_point(p: Vector3) -> void:
	_points.append(p)
# --- building ----------------------------------------------------------------------------
## Step 5b: roads are voxel paint now, so the decor strips go: every voxelized road gets an empty mesh, no flat highlight. The path preview is a
## dotted line of small blue cubes (overworld_path_dots.gd) shown while the cursor is over a room or a road, see _update_preview.
## Fallback roads (no voxel profile) keep their old strip.
func _install_ribbons(decor: Node) -> void:
	var holder := decor.get_node_or_null("Roads")
	if holder == null:
		return
	for key: Vector2i in _roads:
		if not _path_plan.has_road(key.x, key.y):
			continue
		var mi := holder.get_node_or_null("road_%d_%d" % [key.x, key.y]) as MeshInstance3D
		if mi != null:
			mi.mesh = ArrayMesh.new()
## Vector2i(from_id, to_id) of every road the party has walked.
func _traveled_keys() -> Dictionary:
	var traveled := {}
	var prev := START_ID
	for id in _visited:
		traveled[Vector2i(prev, id)] = true
		prev = id
	return traveled
## Remembers the top material of every road mesh (surface 0) so _refresh_roads can recolour it.
func _collect_roads(decor: Node) -> void:
	var holder := decor.get_node_or_null("Roads")
	for key in _roads:
		var mi: MeshInstance3D = null
		if holder != null:
			mi = holder.get_node_or_null("road_%d_%d" % [key.x, key.y]) as MeshInstance3D
		if mi == null or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			if _path_plan == null or not _path_plan.has_road(key.x, key.y):
				push_warning("run_map_view: no strip for road %d -> %d" % [key.x, key.y])
			continue
		_road_tops[key] = mi.mesh.surface_get_material(0)
func _flat_material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.disable_receive_shadows = true
	return m
## Resting top colour of a room by state: visited rooms (not reachable ones) are darker.
func _state_top(id: int, base: Color) -> Color:
	if _visited.has(id) and not _reachable.has(id):
		return base.darkened(VISITED_DARKEN)
	return base
## Slab + label (+ invisible pick box) for a room; type -1 is the start platform (no pick box).
func _build_marker(id: int, type: int) -> void:
	var is_start := type < 0
	var rect: Rect2i = layout.rooms[id]
	var size := Vector2(rect.size)
	var base_col: Color = START_TOP if is_start else TYPE_TOPS[type]
	var lit: Color = BATTLE_REACH_TOP if type == RunMap.NodeType.BATTLE else base_col.lightened(REACH_LIGHTEN)
	var top_col := _state_top(id, base_col)
	var root := Node3D.new()
	root.name = "Marker_%d" % id
	root.position = _room_center(id)
	add_child(root)
	var stamped: bool = _stamp != null and _stamp.has_entry(id)
	var b := OverworldDecor.new_boxes()
	if stamped:
		# Step 6c2: the slab would cover the prefab. A thin frame along the footprint edge blinks instead.
		var hx := size.x * 0.5
		var hz := size.y * 0.5
		var fw := StampCfg.FRAME_WIDTH
		var fh := StampCfg.FRAME_HEIGHT
		OverworldDecor.add_box(b, Vector3(-hx, 0.0, -hz), Vector3(hx, fh, -hz + fw))
		OverworldDecor.add_box(b, Vector3(-hx, 0.0, hz - fw), Vector3(hx, fh, hz))
		OverworldDecor.add_box(b, Vector3(-hx, 0.0, -hz + fw), Vector3(-hx + fw, fh, hz - fw))
		OverworldDecor.add_box(b, Vector3(hx - fw, 0.0, -hz + fw), Vector3(hx, fh, hz - fw))
	else:
		OverworldDecor.add_box(b, Vector3(-size.x * 0.5, 0.0, -size.y * 0.5), Vector3(size.x * 0.5, SLAB_HEIGHT, size.y * 0.5))
	var top_mat := _flat_material(top_col)
	var slab := MeshInstance3D.new()
	slab.name = "Slab"
	slab.mesh = OverworldDecor.commit_boxes(b, top_mat, _flat_material(top_col.darkened(SIDE_DARKEN)))
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(slab)
	var label := Label3D.new()
	label.name = "Label"
	label.text = "Start" if is_start else TYPE_NAMES[type]
	label.font = HudTheme.default_font
	label.font_size = LABEL_FONT_SIZE
	label.pixel_size = LABEL_PIXEL_SIZE
	label.outline_size = 0
	label.modulate = Palette.INK
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	label.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	label.shaded = false
	label.double_sided = true
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.position = Vector3(0.0, _marker_top(id) + LABEL_LIFT, 0.0)
	root.add_child(label)
	# START gets a picker too: it can be hovered and walked back to.
	var body := StaticBody3D.new()
	body.set_meta("node_id", id)
	var shape := BoxShape3D.new()
	var pick_h := maxf(PICK_HEIGHT, _marker_top(id))   # step 6c2: as tall as the prefab
	shape.size = Vector3(size.x, pick_h, size.y)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.debug_color = Color(0.0, 0.0, 0.0, 0.0)   # never drawn, not even with "Visible Collision Shapes" on
	body.add_child(cs)
	body.position = Vector3(0.0, pick_h * 0.5, 0.0)
	root.add_child(body)
	if not is_start:
		_marks[id] = {"top": top_mat, "base": top_col, "lit": lit}
	var c := root.position
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		_add_point(c + Vector3(corner.x * size.x * 0.5, 0.0, corner.y * size.y * 0.5))
	_add_point(c + Vector3(0.0, _marker_top(id) + LABEL_LIFT + 1.0, 0.0))   # the camera frame keeps room for the label
func _build_token(cur) -> void:
	token = MeshInstance3D.new()
	token.name = "PartyToken"
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * TOKEN_SIZE
	token.mesh = cube
	token.material_override = _flat_material(TOKEN_COLOR)
	token.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(token)
	_token_id = START_ID if cur == null else int(cur)
	token.position = _stand_center(_token_id) + Vector3(0.0, TOKEN_LIFT, 0.0)
# --- look: PS1 pass, background, sun ------------------------------------------------------
## The battle's render: PS1 post pass (same height, colour levels and dither as the battle's constants), the
## sea colour as the flat background, the battle's sun and ambient. The UI CanvasLayer sits above the pass.
func _build_look() -> void:
	_rig.rotation_degrees = Vector3(Stage3D.CAM_PITCH, yaw_degrees, 0.0)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = Stage3D.CAM_FOV
	camera.near = 0.5
	var post := Ps1Post.new()
	post.virtual_height = Stage3D.PS1_HEIGHT
	post.color_levels = Stage3D.PS1_COLOR_LEVELS
	post.dither_strength = Stage3D.PS1_DITHER
	add_child(post)
	var sea := OverworldStyle.sea_color()
	var env := world_env.environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = sea
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.64, 0.80)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = sea   # fog fades to the sea colour, so the horizon never shows an edge
	env.fog_density = 0.006
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.05
	sun.light_color = SUN_COLOR
	sun.light_energy = SUN_ENERGY
	sun.rotation_degrees = SUN_ROTATION
	sun.shadow_enabled = false
# --- camera: the battle's rig (perspective, pitch, Q/E yaw snaps, wheel zoom) + pan and Space -----------
## Frames every marker (Look 7 auto-framing) below the top bar: the distance at which the farthest marker
## just fits the perspective frustum, and the rig centre that puts the map in the part of the screen the bar
## leaves free. `reset` (or no player camera move yet) also moves the camera there.
func _fit_camera(reset := false) -> void:
	if _points.is_empty() or _rig == null:
		return
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	for p in _points:
		mn = mn.min(p)
		mx = mx.max(p)
	_pan_min = Vector2(mn.x, mn.z) - Vector2(PAN_MARGIN, PAN_MARGIN)
	_pan_max = Vector2(mx.x, mx.z) + Vector2(PAN_MARGIN, PAN_MARGIN)
	var f := _frame(_points, CAMERA_MARGIN)
	var d: float = f["distance"]
	_fit_distance = d
	_rig_home = _frame_rig(f, d)
	camera.far = maxf(200.0, d * 3.0)
	if reset or not _moved:
		if _focused and not reset:
			# A resize (the top bar gets its size after layout) keeps the focused view instead of the whole slab.
			_apply_focus("refit", _home_tween != null and _home_tween.is_running())
			return
		_distance = d
		_rig.position = _rig_home
		camera.position = Vector3(0.0, 0.0, _distance)
## Framing maths shared by the whole-slab fit and focus_target(): the distance at which `pts` (with `margin`
## world units around them) just fit the perspective frustum below the top bar, centred on their bounding box.
## Returns {center, distance (unclamped), up, shift}; _frame_rig() turns it into the rig position.
func _frame(pts: Array[Vector3], margin: float) -> Dictionary:
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	for p in pts:
		mn = mn.min(p)
		mx = mx.max(p)
	var center := (mn + mx) * 0.5
	var vp := get_viewport().get_visible_rect().size
	var aspect := vp.x / maxf(vp.y, 1.0)
	var bar := top_bar.size.y + 16.0
	var free := maxf(vp.y - bar, 1.0) / maxf(vp.y, 1.0)   # share of the height below the bar
	var tan_v := tan(deg_to_rad(Stage3D.CAM_FOV) * 0.5)
	var tan_h := tan_v * aspect
	var cam_basis := Basis.from_euler(Vector3(deg_to_rad(Stage3D.CAM_PITCH), deg_to_rad(yaw_target), 0.0), EULER_ORDER_YXZ)
	var d := 0.0
	for p in pts:
		var rel := p - center
		var depth := rel.dot(cam_basis.z)   # towards the camera
		d = maxf(d, (absf(rel.dot(cam_basis.x)) + margin) / tan_h + depth)
		d = maxf(d, (absf(rel.dot(cam_basis.y)) + margin) / (tan_v * free) + depth)
	return {"center": center, "distance": d, "up": cam_basis.y, "shift": tan_v * (1.0 - free)}
## Rig position for a frame() at camera distance `d`: it looks above the centre so the framed points sit below the bar.
func _frame_rig(f: Dictionary, d: float) -> Vector3:
	return (f["center"] as Vector3) + (f["up"] as Vector3) * (d * float(f["shift"]))
## direction: +1 or -1, one 90 degree step like the battle's Q / E.
func snap_yaw(direction: int) -> void:
	yaw_target += 90.0 * direction
	_last_yaw = yaw_target
	if _yaw_tween != null:
		_yaw_tween.kill()
	_yaw_tween = create_tween()
	_yaw_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_yaw_tween.tween_property(self, "yaw_degrees", yaw_target, Stage3D.CAM_YAW_TIME)
	_moved = true
func zoom(factor: float) -> void:
	_distance = clampf(_distance * factor, Stage3D.CAM_MIN_DIST, maxf(Stage3D.CAM_MAX_DIST, _fit_distance * 1.05))
	camera.position.z = _distance
	_moved = true
## Space: glide back to the framed view (position and distance; the yaw stays where Q/E left it).
func recenter() -> void:
	if _home_tween != null:
		_home_tween.kill()
	_focused = false
	_moved = true   # _fit_camera() only updates the home values here; the glide below does the moving
	_fit_camera()
	_home_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_home_tween.tween_property(_rig, "position", _rig_home, HOME_TIME)
	_home_tween.tween_property(camera, "position:z", _fit_distance, HOME_TIME)
	_distance = _fit_distance
	_moved = false
## Glides to the room the token is on plus every reachable room (F, map open). Keeps the yaw, keeps the map under
## the top bar, respects the wheel's zoom limits. With no reachable rooms (run over) it frames the token's room only.
func focus_target(animate := true) -> void:
	_focused = true
	_moved = false
	_apply_focus("focus_target" if animate else "map open", animate)
## The focus frame: {distance (clamped to the zoom limits), rig, box_min, box_max, ids}.
func _focus_frame() -> Dictionary:
	var ids: Array[int] = [_token_id]
	for id in _reachable:
		if id != _token_id:
			ids.append(id)
	var pts: Array[Vector3] = []
	var box_min := Vector3(INF, INF, INF)
	var box_max := Vector3(-INF, -INF, -INF)
	for id in ids:
		var c := _room_center(id)
		var rect: Rect2i = layout.rooms[id]
		var half := Vector2(rect.size) * 0.5
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var corner := c + Vector3(sx * half.x, 0.0, sz * half.y)
				pts.append(corner)
				box_min = box_min.min(corner)
				box_max = box_max.max(corner)
		pts.append(c + Vector3(0.0, _marker_top(id) + LABEL_LIFT + 1.0, 0.0))   # keep room for the label
	var f := _frame(pts, FOCUS_MARGIN)
	var hi := maxf(Stage3D.CAM_MAX_DIST, _fit_distance * 1.05)   # same limits as zoom()
	var d := clampf(float(f["distance"]), Stage3D.CAM_MIN_DIST, hi)
	return {"distance": d, "rig": _frame_rig(f, d), "box_min": box_min, "box_max": box_max, "ids": ids}
func _apply_focus(tag: String, animate: bool) -> void:
	if _points.is_empty() or _rig == null or layout == null:
		return
	var f := _focus_frame()
	var d: float = f["distance"]
	var rig_pos: Vector3 = f["rig"]
	if _home_tween != null:
		_home_tween.kill()
	_distance = d
	if animate:
		_home_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_home_tween.tween_property(_rig, "position", rig_pos, FOCUS_TIME)
		_home_tween.tween_property(camera, "position:z", d, FOCUS_TIME)
	else:
		_rig.position = rig_pos
		camera.position = Vector3(0.0, 0.0, d)
	var bmin: Vector3 = f["box_min"]
	var bmax: Vector3 = f["box_max"]
	print("%s: rooms %s box x[%.1f .. %.1f] y[%.1f .. %.1f] z[%.1f .. %.1f] zoom %.2f (limits %.1f .. %.1f, whole slab %.2f)" % [
		tag, f["ids"], bmin.x, bmax.x, bmin.y, bmax.y, bmin.z, bmax.z, d,
		Stage3D.CAM_MIN_DIST, maxf(Stage3D.CAM_MAX_DIST, _fit_distance * 1.05), _fit_distance])
## WASD / F are camera keys for the free map only: not while the encounter card, the equipment window or a text field is open.
func _keys_blocked() -> bool:
	if top_bar.is_window_open():
		return true
	if _card != null and _card.is_visible_in_tree():
		return true
	var focus_owner := get_viewport().gui_get_focus_owner()
	return focus_owner is LineEdit or focus_owner is TextEdit
## Held W / A / S / D: pan on the ground plane relative to the camera yaw (W = away from the camera on screen),
## speed scales with the zoom distance, Shift = double. The rig stays inside the slab bounds plus PAN_MARGIN.
func _key_pan(delta: float) -> void:
	if _rig == null or _keys_blocked():
		return
	var dir := Vector2.ZERO   # x: screen right, y: screen up (away from the camera)
	if Input.is_key_pressed(KEY_W):
		dir.y += 1.0
	if Input.is_key_pressed(KEY_S):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_A):
		dir.x -= 1.0
	if dir == Vector2.ZERO:
		return
	if _home_tween != null and _home_tween.is_running():
		_home_tween.kill()               # the player takes over from a glide
		_distance = camera.position.z
	var right := _rig.basis.x
	right.y = 0.0
	var fwd := -_rig.basis.z
	fwd.y = 0.0
	dir = dir.normalized()
	var speed := _distance * PAN_KEY_SPEED * (PAN_KEY_FAST if Input.is_key_pressed(KEY_SHIFT) else 1.0)
	var pos := _rig.position
	pos += (right.normalized() * dir.x + fwd.normalized() * dir.y) * speed * delta
	pos.x = clampf(pos.x, _pan_min.x, _pan_max.x)
	pos.z = clampf(pos.z, _pan_min.y, _pan_max.y)
	_rig.position = pos
	_moved = true
## Middle / right drag: the ground follows the cursor.
func _pan(relative: Vector2) -> void:
	var vp_h := maxf(get_viewport().get_visible_rect().size.y, 1.0)
	var per_px := 2.0 * _distance * tan(deg_to_rad(Stage3D.CAM_FOV) * 0.5) / vp_h
	var right := _rig.basis.x
	right.y = 0.0
	var fwd := -_rig.basis.z
	fwd.y = 0.0
	var pos := _rig.position
	pos -= right.normalized() * relative.x * per_px
	pos += fwd.normalized() * relative.y * per_px / PAN_PITCH_SCALE
	pos.x = clampf(pos.x, _pan_min.x, _pan_max.x)
	pos.z = clampf(pos.z, _pan_min.y, _pan_max.y)
	_rig.position = pos
	_moved = true
## Road and room looks by state; runs when the map is built (the scene reloads after every arrival).
## Reachable rooms blink in _process, visited ones are darker (see _state_top).
func _refresh_states() -> void:
	_refresh_roads()
## Road tops: the road from the current room to a reachable room is light yellow, walked roads are gray, the
## rest keep the stone top. Sides never change. Roads are not clickable.
func _refresh_roads() -> void:
	var traveled := {}
	var prev := START_ID
	for id in _visited:
		traveled[Vector2i(prev, id)] = true
		prev = id
	for key in _road_tops:
		var mat: StandardMaterial3D = _road_tops[key]
		if key.x == _cur_from and _reachable.has(key.y):
			mat.albedo_color = ROAD_REACH_TOP
		elif traveled.has(key):
			mat.albedo_color = ROAD_VISITED_TOP
		else:
			mat.albedo_color = OverworldDecor.ROAD_TOP
## Degrees clockwise from screen-up at which MAP_NORTH appears for the current camera yaw (the dial's rotation).
## Camera yaw y turns the view: screen-right on the ground is (cos y, -sin y), screen-up is (-sin y, -cos y).
## With north = -Z this is yaw itself: 0 = north up, the start view (-45) = north up-left.
func _compass_degrees() -> float:
	var yaw := deg_to_rad(yaw_degrees)
	var right := Vector2(cos(yaw), -sin(yaw))
	var up := Vector2(-sin(yaw), -cos(yaw))
	return rad_to_deg(atan2(MAP_NORTH.dot(right), MAP_NORTH.dot(up)))
# --- name plate --------------------------------------------------------------------------
func _place_plate() -> void:
	if plate != null:
		plate.place(top_bar.position.y + top_bar.size.y + PLATE_GAP)
	if region_plate != null:
		region_plate.place(top_bar.position.y + top_bar.size.y + PLATE_GAP)
	if seed_plate != null:
		seed_plate.place(top_bar.position.y + top_bar.size.y + PLATE_GAP)
## The room under the cursor, or NO_HOVER (over the UI, over nothing, while walking or with the window open). With no room under it, the
## road the cursor ray passes closest to (within ROAD_HOVER_RADIUS) is _hover_edge.
func _poll_hover() -> void:
	_hover_id = NO_HOVER
	_hover_edge = Vector2i(NO_HOVER, NO_HOVER)
	if _moving or top_bar.is_window_open() or _panning:
		return
	var vp := get_viewport()
	if vp.gui_get_hovered_control() != null:
		return
	var pos := vp.get_mouse_position()
	if not vp.get_visible_rect().has_point(pos):
		return
	var from := camera.project_ray_origin(pos)
	var dir := camera.project_ray_normal(pos)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * camera.far))
	if not hit.is_empty():
		var body := hit["collider"] as Node
		if body != null and body.has_meta("node_id"):
			_hover_id = int(body.get_meta("node_id"))
			return
	_hover_edge = _road_under_ray(from, dir)
## The road whose polyline the ray passes closest to, (NO_HOVER, NO_HOVER) when none is within ROAD_HOVER_RADIUS.
func _road_under_ray(origin: Vector3, dir: Vector3) -> Vector2i:
	if _road_lines.is_empty():
		for key: Vector2i in _roads:
			var line: Array[Vector3] = []
			for p in _travel_points(key.x, key.y):
				line.append(Vector3(p.x, p.y - TOKEN_LIFT, p.z))
			_road_lines[key] = line
	var best := ROAD_HOVER_RADIUS
	var found := Vector2i(NO_HOVER, NO_HOVER)
	for key: Vector2i in _road_lines:
		var line: Array[Vector3] = _road_lines[key]
		for i in range(line.size() - 1):
			var d := _ray_segment_distance(origin, dir, line[i], line[i + 1])
			if d < best:
				best = d
				found = key
	return found
## Shortest distance between the ray (origin + s * dir, s >= 0, dir normalised) and the segment a-b.
static func _ray_segment_distance(origin: Vector3, dir: Vector3, a: Vector3, b: Vector3) -> float:
	var v := b - a
	var w := origin - a
	var uv := dir.dot(v)
	var vv := v.dot(v)
	var uw := dir.dot(w)
	var vw := v.dot(w)
	var den := vv - uv * uv
	var t := clampf((vw - uv * uw) / den, 0.0, 1.0) if den > 0.000001 else 0.0
	var s := maxf(t * uv - uw, 0.0)
	return (origin + dir * s).distance_to(a + v * t)
func _room_name(id: int) -> String:
	return "START" if id == START_ID else TYPE_NAMES[map.nodes[id].type].to_upper()
## "ROOM: SHOP" for the hovered room (or the one the token walks to), else "NEXT: BATTLE / SHOP" for the
## reachable rooms, else nothing.
func _plate_message() -> String:
	if top_bar.is_window_open():
		return ""
	var shown := _token_target if _moving else _hover_id
	if shown != NO_HOVER:
		return "ROOM: %s" % _room_name(shown)
	var names := PackedStringArray()
	for id in _reachable:
		var n := _room_name(id)
		if not names.has(n):
			names.append(n)
	if names.is_empty():
		return ""
	return "NEXT: %s" % " / ".join(names)
func _update_plate() -> void:
	var text := _plate_message()
	if text != _plate_text:
		_plate_text = text
		plate.set_text(text)
# --- input and travel --------------------------------------------------------------------
func _unhandled_input(event: InputEvent) -> void:
	if top_bar.is_window_open():
		return
	# Camera: the battle's keys and wheel, plus pan and Space. Works while the token walks.
	if event is InputEventKey:
		var key := event as InputEventKey
		if not key.pressed or key.echo:
			return
		match key.keycode:
			KEY_Q:
				snap_yaw(1)
			KEY_E:
				snap_yaw(-1)
			KEY_SPACE:
				recenter()
			KEY_F:
				if not _keys_blocked():
					focus_target()
		return
	if event is InputEventMouseMotion and _panning:
		_pan(event.relative)
		return
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_MIDDLE or button.button_index == MOUSE_BUTTON_RIGHT:
			_panning = button.pressed
			return
		if button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom(Stage3D.ZOOM_FACTOR)
			return
		if button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom(1.0 / Stage3D.ZOOM_FACTOR)
			return
	if _moving:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var from := camera.project_ray_origin(event.position)
		var to := from + camera.project_ray_normal(event.position) * camera.far
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
		if hit.is_empty():
			return
		var body := hit["collider"] as Node
		if body == null or not body.has_meta("node_id"):
			return
		_travel_to(int(body.get_meta("node_id")))
func _has_road(from_id: int, to_id: int) -> bool:
	return _roads.has(Vector2i(from_id, to_id))
## Where the token walks for the edge from_id -> id, from the from-room's centre: out to the door, along the
## corridor cells (only the corners are kept; the walk is a straight line between them), in to the target's
## centre. Every leg is axis-aligned.
func _travel_points(from_id: int, id: int) -> Array[Vector3]:
	var cells: Array[Vector2i] = _roads[Vector2i(from_id, id)]
	var pts: Array[Vector3] = []
	var c_from := _stand_center(from_id)
	var c_to := _stand_center(id)
	if cells.size() >= 2 and _path_plan != null and _path_plan.has_road(from_id, id):
		# Step 5b: one point per path voxel where the floor height or the direction changes: the token climbs the stairs step by step.
		pts.append(_elbow(c_from, cells[0], cells[1] - cells[0]))
		for p: Vector3 in _path_plan.token_points(from_id, id, Callable(self, "_ground")):
			pts.append(Vector3(p.x, p.y + TOKEN_LIFT, p.z))
		var m := cells.size()
		pts.append(_elbow(c_to, cells[m - 1], cells[m - 1] - cells[m - 2]))
		pts.append(Vector3(c_to.x, c_to.y + TOKEN_LIFT, c_to.z))
		return pts
	if cells.size() >= 2:
		pts.append(_elbow(c_from, cells[0], cells[1] - cells[0]))
		for i in cells.size():
			if i == 0 or i == cells.size() - 1 or cells[i + 1] - cells[i] != cells[i] - cells[i - 1]:
				pts.append(_cell_point(cells[i]))
		var n := cells.size()
		pts.append(_elbow(c_to, cells[n - 1], cells[n - 1] - cells[n - 2]))
	pts.append(Vector3(c_to.x, c_to.y + TOKEN_LIFT, c_to.z))
	return pts
func _cell_point(c: Vector2i) -> Vector3:
	return Vector3(c.x, _ground(Vector2(c)) + TOKEN_LIFT, c.y)
## The point on the room's centre line that lines up with the door cell, so the walk to the door turns once.
## `dir` is the corridor's direction through that door.
func _elbow(center: Vector3, door: Vector2i, dir: Vector2i) -> Vector3:
	if dir.x != 0:
		return Vector3(center.x, center.y + TOKEN_LIFT, door.y)
	return Vector3(door.x, center.y + TOKEN_LIFT, center.z)
## Any room can be clicked: backtracking and detours walk through the rooms already done. The walk stops (and that room's card opens) at the
## first room on the way that is not done yet.
func _travel_to(id: int) -> void:
	if id == _token_id:
		return
	var route := _route(_token_id, id)
	if route.size() < 2:
		return   # no road leads there (the token never jumps)
	var stop := route.size() - 1
	for i in range(1, route.size()):
		if not _is_done(route[i]):
			stop = i
			break
	var path: Array[int] = []
	for i in stop + 1:
		path.append(route[i])
	_walk_route = route
	_moving = true
	_token_target = path[path.size() - 1]
	_arrive_from = path[path.size() - 2]
	_walk_origin_id = _token_id
	_walk_start = token.position
	_walk_pts = _route_points(path)
	var tween := create_tween()
	var last := token.position
	for p in _walk_pts:
		var d := last.distance_to(p)
		if d < 0.001:
			continue
		tween.tween_property(token, "position", p, d / TOKEN_SPEED)
		last = p
	tween.tween_callback(_arrive.bind(_token_target))
## The party has been through room `id` (START always): its card is not shown again, the walk passes it.
func _is_done(id: int) -> bool:
	return id == START_ID or _visited.has(id)
## Walk points of the edge a -> b, both ways (a road is stored from the lower layer up; the way back is the same line reversed).
func _edge_points(a: int, b: int) -> Array[Vector3]:
	if _roads.has(Vector2i(a, b)):
		return _travel_points(a, b)
	var pts := _travel_points(b, a)
	pts.reverse()
	return pts
## Walk points along `route` (room ids), edge after edge.
func _route_points(route: Array[int]) -> Array[Vector3]:
	var pts: Array[Vector3] = []
	for i in range(route.size() - 1):
		for p in _edge_points(route[i], route[i + 1]):
			if pts.is_empty() or pts[pts.size() - 1].distance_to(p) > 0.001:
				pts.append(p)
	return pts
## Shortest chain of roads from `from_id` to `to_id` as room ids (both included), [] when there is none. Rooms not done yet (other than
## the target) cost DETOUR_PENALTY extra, so a route through done rooms wins when there is one.
func _route(from_id: int, to_id: int) -> Array[int]:
	if _adjacency.is_empty():
		for key: Vector2i in _roads:
			var n: int = (_roads[key] as Array).size()
			for pair in [[key.x, key.y], [key.y, key.x]]:
				if not _adjacency.has(pair[0]):
					_adjacency[pair[0]] = []
				(_adjacency[pair[0]] as Array).append(Vector2i(pair[1], n))
	var dist := {from_id: 0.0}
	var prev := {}
	var closed := {}
	var open: Array[int] = [from_id]
	while not open.is_empty():
		var bi := 0
		for i in open.size():
			if float(dist[open[i]]) < float(dist[open[bi]]):
				bi = i
		var u: int = open[bi]
		open.remove_at(bi)
		if closed.has(u):
			continue
		closed[u] = true
		if u == to_id:
			break
		for e: Vector2i in _adjacency.get(u, []):
			if closed.has(e.x):
				continue
			var w := float(e.y)
			if e.x != to_id and not _is_done(e.x):
				w += DETOUR_PENALTY
			var nd := float(dist[u]) + w
			if not dist.has(e.x) or nd < float(dist[e.x]):
				dist[e.x] = nd
				prev[e.x] = u
				open.append(e.x)
	var route: Array[int] = []
	if not prev.has(to_id):
		return route
	var cur := to_id
	route.append(cur)
	while cur != from_id:
		cur = int(prev[cur])
		route.push_front(cur)
	return route
## Dotted preview of the whole route (every room on the way) to the hovered room, or of the hovered road. After a click it stays up while the
## token walks; it goes when the token arrives (card opens, or the walk ends) or when nothing is hovered.
func _update_preview() -> void:
	var route: Array[int] = []
	if _moving:
		route = _walk_route
	elif _hover_id != NO_HOVER and _hover_id != _token_id:
		route = _route(_token_id, _hover_id)
	elif _hover_edge.x != NO_HOVER:
		route = [_hover_edge.x, _hover_edge.y]
	var key := ",".join(PackedStringArray(route.map(func(i: int) -> String: return str(i))))
	if key == _preview_key:
		return
	_preview_key = key
	if _preview != null:
		_preview.queue_free()
		_preview = null
	if route.size() < 2:
		return
	var rects: Array[Rect2i] = []
	for id in route:
		rects.append(layout.rooms.get(id, Rect2i()))
	_preview = OverworldPathDotsScript.build(_route_points(route), TOKEN_LIFT, rects)
	add_child(_preview)
## The token has reached room `id`: the story card opens. Nothing is spent until PRESS ON.
func _arrive(id: int) -> void:
	_walk_route = []
	if _is_done(id):
		# Backtracking: the party is back in a room it is done with, nothing opens.
		_token_id = id
		_moving = false
		_token_target = NO_HOVER
		return
	if _card == null:
		_card = CARD_SCENE.instantiate()
		$UI.add_child(_card)
		_card.press_on.connect(_on_press_on)
		_card.turn_back.connect(_on_turn_back)
	# Region plate: only when the room lies in a differently named region than the room the token came from.
	var region := _region_name(id)
	if region != "" and region != _region_name(_arrive_from):
		region_plate.show_timed(region, REGION_HOLD, REGION_FADE)
	var story := _story(id)
	_card.show_card(story["title"], story["text"], story["outcome"])
## The named region under the centre of room `id` (see OverworldTerrain.region_name_at), "" when it has none.
func _region_name(id: int) -> String:
	if not layout.rooms.has(id):
		return ""
	var fp: Rect2i = layout.rooms[id]
	return _terrain.region_name_at(fp.position + fp.size / 2)
## {title, text, outcome} for room `id`: CampaignText.pick() with the biome under the room's centre cell and an
## rng seeded from the run seed and the room id, so the same seed and room always read the same.
func _story(id: int) -> Dictionary:
	var fp: Rect2i = layout.rooms[id]
	var biome := OverworldStyle.BIOME_NAMES[_terrain.biome_at(fp.position + fp.size / 2)]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([RunState.seed, id])
	return CampaignText.pick(TYPE_NAMES[map.nodes[id].type].to_lower(), biome, rng)
## PRESS ON: enter the room as before.
func _on_press_on() -> void:
	var id := _token_target
	_card.hide()
	RunState.current_node = id
	_visited.append(id)
	RunFlow.go(_state_for(map.nodes[id]))
## TURN BACK: the token walks the same way back; the room stays unspent and reachable.
func _on_turn_back() -> void:
	_card.hide()
	var pts := _walk_pts.duplicate()
	pts.reverse()
	pts.append(_walk_start)
	var tween := create_tween()
	var last := token.position
	for p in pts:
		var d := last.distance_to(p)
		if d < 0.001:
			continue
		tween.tween_property(token, "position", p, d / TOKEN_SPEED)
		last = p
	tween.tween_callback(_back_home)
func _back_home() -> void:
	_walk_route = []
	_token_id = _walk_origin_id
	_moving = false
	_token_target = NO_HOVER
func _state_for(n: RunMap.MapNode) -> String:
	if _skip_enabled:
		return "victory" if n.type == RunMap.NodeType.BOSS else "map"
	match n.type:
		RunMap.NodeType.CAMPFIRE:
			return "campfire"
		RunMap.NodeType.SHOP:
			return "shop"
	return "battle"  # battle, elite, boss
func _on_skip_pressed() -> void:
	_skip_enabled = not _skip_enabled
	_update_skip_text()
func _update_skip_text() -> void:
	skip_button.text = "Skip node: %s" % ("ON" if _skip_enabled else "OFF")
```

=== scripts/run/run_state.gd ===
```gdscript
extends Node
## Autoload "RunState". Everything that lives for one run. No rendering.
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")
class PartyMember extends RefCounted:
	var unit_data: UnitData
	var current_hp: int = 0
	var equipment: Equipment
var seed: int = 0
var rng := RandomNumberGenerator.new()
var gold: int = 0
var party: Array[PartyMember] = []
var bag: Inventory = Inventory.new()
## Filled in a later phase.
var map = null
var current_node = null
var active := false
func new_run(p_seed: int) -> void:
	seed = p_seed
	rng = RandomNumberGenerator.new()
	rng.seed = seed
	gold = RunTuning.START_GOLD
	bag = Inventory.new()
	map = null
	current_node = null
	party = []
	for path in RunTuning.STARTING_PARTY:
		var member := PartyMember.new()
		member.unit_data = load(path)
		member.current_hp = member.unit_data.max_hp
		member.equipment = Equipment.new()
		for item in member.unit_data.starting_equipment:
			member.equipment.try_equip(item)
		party.append(member)
	active = true
func end_run() -> void:
	active = false
```

=== scripts/run/run_tuning.gd ===
```gdscript
extends RefCounted
## Every tunable number of the run loop. Consts only.
# --- Map ---
const LAYERS := 8              # layers 0-7, plus the boss layer after them
const BOSS_LAYER := 8
const COLUMNS := 4
## Chance a layer keeps all COLUMNS nodes; otherwise one random column is dropped.
## Layer 0 and the CAMPFIRE_LAYERS are always full.
const FULL_LAYER_CHANCE := 0.8
## Chance a node with one forward edge gets a second one.
const EXTRA_EDGE_CHANCE := 0.65
## Layers that are mostly campfires (the last layer is all campfire). Nowhere else has campfires.
const CAMPFIRE_LAYERS: Array[int] = [3, 7]
const CAMPFIRE_LAYER_CHANCE := 0.75
# Node weights for the other layers. MIN_LAYER = first layer the type may appear on; max 1 elite and 1 shop per layer.
const WEIGHT_BATTLE := 70
const WEIGHT_ELITE := 15
const WEIGHT_SHOP := 15
const ELITE_MIN_LAYER := 4
const SHOP_MIN_LAYER := 2
# --- Economy ---
const START_GOLD := 50
const BATTLE_GOLD_MIN := 20
const BATTLE_GOLD_MAX := 30
const GOLD_PER_LAYER := 5
const ELITE_GOLD_MULT := 2
const BOSS_GOLD := 100
const REWARD_ITEMS := 2
const SHOP_GEAR_COUNT := 5
const SHOP_CONSUMABLE_COUNT := 2
const SHOP_CONSUMABLES: Array[String] = [
	"res://data/items/health_potion.tres",
	"res://data/items/mana_potion.tres",
]
## Base price by slot, indexed by Item.ItemType (WEAPON, HEAD, TORSO, LEGS, BRACE, RING, AMULET, CONSUMABLE).
const SLOT_BASE_PRICE: Array[int] = [30, 18, 25, 18, 10, 22, 22, 10]
## Price multiplier by Loot.Rarity (COMMON, UNCOMMON, RARE).
const RARITY_PRICE_MULT: Array[float] = [1.0, 1.5, 2.2]
# --- Recovery ---
const CAMPFIRE_HEAL := 0.4    # fraction of max HP
const REVIVE_HP := 1
# --- Starting party (same units battle_view.gd PLAYER_UNITS uses) ---
const STARTING_PARTY: Array[String] = [
	"res://data/units/fighter.tres",
	"res://data/units/mage.tres",
	"res://data/units/ranger.tres",
]
# --- Map layout (grid cells; see map_layout.gd) ---
## Footprint by RunMap.NodeType (BATTLE, ELITE, CAMPFIRE, SHOP, BOSS).
const ROOM_SIZES: Array[Vector2i] = [
	Vector2i(3, 3), Vector2i(4, 4), Vector2i(2, 2), Vector2i(3, 3), Vector2i(6, 6),
]
## Layer -> grid X, column -> grid Z.
const LAYER_STEP := 12
const COL_STEP := 9
## MapNode.pos_jitter, rounded to whole cells, clamped to +-this.
const ROOM_JITTER_CELLS := 2
## Empty cells kept between any two room footprints.
const ROOM_MARGIN := 2
const CORRIDOR_TURN_COST := 0.5
## Roads keep this many empty cells from every room that is not one of their two ends (hard block).
const ROAD_ROOM_CLEARANCE := 1
## Roads keep this many empty cells from every earlier road, except roads that share an end room with
## them (fan-out). Fallback a routes with 0 (touching, never sharing a cell).
const ROAD_CORRIDOR_CLEARANCE := 1
## Fallback b only: extra cost per cell of another road that is crossed (drawn as an ordinary flat road).
const ROAD_CROSS_COST := 20.0
## A* search box = both rooms grown by this many cells.
const CORRIDOR_SEARCH_PAD := 8
## Starting platform (room id -1): footprint, and empty cells between its far edge and the nearest
## layer-0 room on grid X. Centered on the layer-0 rooms' average Z.
const START_SIZE := Vector2i(2, 2)
const START_GAP := 8
# --- Overworld layout (grid cells, see overworld_layout.gd) ---
# Room footprints (ROOM_SIZES), START_SIZE, START_GAP, ROOM_MARGIN, CORRIDOR_TURN_COST, ROAD_ROOM_CLEARANCE and
# CORRIDOR_SEARCH_PAD above are shared with map_layout.gd.
## Layer -> X, column -> Z, in cells. Rounded to whole cells when rooms are placed.
const LAYER_SPACING := 12.0
const COL_SPACING := 10.0
## Room position jitter on each axis, whole cells +-this. Keep it well below COL_SPACING / 2.
const JITTER := 1
## A cell 4-adjacent to another corridor costs this much extra in the corridor A* (corridors never share cells).
const CORRIDOR_NEAR_COST := 3.0
## A cell right outside another room's border (a room that is not one of the road's two ends) costs this much extra, so
## roads keep off the lanes in front of doors.
const CORRIDOR_ROOM_NEAR_COST := 3.0
## Fallback only: when no route exists without sharing a cell, a road may cross another corridor's cell at this extra cost.
const CORRIDOR_CROSS_COST := 20.0
## When an edge cannot be routed the layout is rebuilt with LAYER_SPACING and COL_SPACING raised by
## SPACING_RETRY_STEP, at most SPACING_RETRIES times.
const SPACING_RETRY_STEP := 1.0
const SPACING_RETRIES := 6
## Salt xored into the run seed for the overworld rng.
const OVERWORLD_SEED_SALT := 0xA11CE
# --- Overworld node markers (see run_map_view.gd) ---
## Pad radius by RunMap.NodeType (BATTLE, ELITE, CAMPFIRE, SHOP, BOSS); must stay under the terrain's node flat radius (2.0).
const PAD_RADIUS: Array[float] = [1.2, 1.4, 1.0, 1.2, 1.9]
const START_PAD_RADIUS := 1.1
const PAD_HEIGHT := 0.1
const CAMPFIRE_LIGHT_RANGE := 4.0
const CAMPFIRE_LIGHT_ENERGY := 1.6
```

=== scripts/run/run_ui.gd ===
```gdscript
extends RefCounted
## Pieces shared by the run screens so they look like the battle HUD (ui/hud/hud_style.gd, gbc_palette.gd).
const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudDivider = preload("res://ui/hud/hud_divider.gd")
## Indexed by Loot rarity (common, uncommon, rare). Dark enough to read on the white panels.
const RARITY_COLORS: Array[Color] = [Palette.INK, Palette.HP_GREEN, Palette.ACCENT]
## A flat ink-bordered card, the theme's InnerPanel (same box the equipment window uses).
static func card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"InnerPanel"
	return panel
static func label(parent: Node, text: String, color: Color = Palette.INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l
## The horizontal ornate divider the hotbar uses between sections.
static func divider() -> Control:
	var d := HudDivider.new()
	d.vertical = false
	return d
```

=== scripts/run/shop_logic.gd ===
```gdscript
extends RefCounted
## Shop rules: stock, prices, buying. Pure logic, no nodes. Stock is rolled once per shop node
## and kept on MapNode.shop_stock, so reopening the shop shows the same goods.
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Loot = preload("res://scripts/run/loot.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
static func price_of(item: Item) -> int:
	var rarity := int(item.get_meta("rarity", 0))
	return roundi(RunTuning.SLOT_BASE_PRICE[item.item_type] * RunTuning.RARITY_PRICE_MULT[rarity])
## The node's stock, rolled from `rng` only the first time.
static func stock_for(node: RunMap.MapNode, rng: RandomNumberGenerator) -> Array:
	if not node.shop_stock.is_empty():
		return node.shop_stock
	for i in RunTuning.SHOP_GEAR_COUNT:
		_add(node, Loot.roll_item(rng, node.layer))
	for i in RunTuning.SHOP_CONSUMABLE_COUNT:
		var path: String = RunTuning.SHOP_CONSUMABLES[i % RunTuning.SHOP_CONSUMABLES.size()]
		_add(node, (load(path) as Item).duplicate() as Item)
	return node.shop_stock
static func _add(node: RunMap.MapNode, item: Item) -> void:
	node.shop_stock.append({"item": item, "price": price_of(item), "sold": false})
static func can_buy(entry: Dictionary, gold: int, bag: Inventory) -> bool:
	return not entry.sold and gold >= entry.price and bag.find_space(entry.item) != Inventory.NO_SPACE
## Adds the item to the bag and returns the gold left. Unchanged gold when the buy is refused.
static func buy(entry: Dictionary, gold: int, bag: Inventory) -> int:
	if not can_buy(entry, gold, bag):
		return gold
	bag.add(entry.item)
	entry.sold = true
	return gold - entry.price
```

=== scripts/run/shop_screen.gd ===
```gdscript
extends Control
## Shop: shows the node's stock (rolled once, kept on the MapNode), buy buttons, gold. No selling.
const Item = preload("res://scripts/inventory/item.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const RunUi = preload("res://scripts/run/run_ui.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const BUY_W := 110.0
@onready var gold_label: Label = $Center/Panel/Box/GoldLabel
@onready var rows: VBoxContainer = $Center/Panel/Box/Rows
@onready var leave_button: Button = $Center/Panel/Box/LeaveButton
var _stock: Array = []
var _buttons: Array[Button] = []
func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	var node := RunMap.MapNode.new()  # no map node: a throwaway shop at layer 0
	if RunState.map != null and RunState.current_node != null:
		node = RunState.map.nodes[int(RunState.current_node)]
	_stock = ShopLogic.stock_for(node, RunState.rng)
	for entry in _stock:
		rows.add_child(_make_row(entry))
	leave_button.pressed.connect(func() -> void: RunFlow.go("map"))
	_refresh()
func _make_row(entry: Dictionary) -> PanelContainer:
	var item: Item = entry.item
	var card := RunUi.card()
	var row := HBoxContainer.new()
	card.add_child(row)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	RunUi.label(text, "%s  (%s)" % [item.display_name, item.kind_label()], RunUi.RARITY_COLORS[int(item.get_meta("rarity", 0))])
	RunUi.label(text, _details(item), Palette.INK_LIGHT)
	var button := Button.new()
	button.custom_minimum_size.x = BUY_W
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(_on_buy.bind(entry))
	row.add_child(button)
	_buttons.append(button)
	return card
func _details(item: Item) -> String:
	var parts: Array[String] = []
	if not item.defense_summary().is_empty():
		parts.append(item.defense_summary())
	if item.ability != null and not item.ability.damage_dice.is_empty():
		parts.append("%s%+d" % [item.ability.damage_dice, item.ability.damage_bonus])
	var reqs := item.requirement_summary()
	if not reqs.is_empty():
		parts.append("Req " + reqs)
	return "  |  ".join(parts) if not parts.is_empty() else "-"
func _on_buy(entry: Dictionary) -> void:
	RunState.gold = ShopLogic.buy(entry, RunState.gold, RunState.bag)
	_refresh()
func _refresh() -> void:
	gold_label.text = "Gold: %d" % RunState.gold
	for i in _stock.size():
		var entry: Dictionary = _stock[i]
		_buttons[i].text = "Sold" if entry.sold else "Buy %dg" % entry.price
		_buttons[i].disabled = not ShopLogic.can_buy(entry, RunState.gold, RunState.bag)
```

=== scripts/run/stub_screen.gd ===
```gdscript
extends Control
## Placeholder screen: a Label and one button that moves the run to `next_state`.
@export var title_text := ""
@export var button_text := "Continue"
@export var next_state := ""
## Title only: starts a new run before leaving.
@export var starts_run := false
@onready var _label: Label = $Center/Panel/Box/Label
@onready var _button: Button = $Center/Panel/Box/Button
func _ready() -> void:
	_label.text = title_text
	_button.text = button_text
	_button.pressed.connect(_on_pressed)
func _on_pressed() -> void:
	if starts_run:
		RunState.new_run(randi())
	RunFlow.go(next_state)
```

=== scripts/run/voxel_chunk_mesher.gd ===
```gdscript
class_name VoxelChunkMesher
extends RefCounted
## Chunk mesher, no nodes. 16x16 columns per chunk, full height.
## Hidden-face culling: face emitted only when neighbour voxel (via world, so
## across chunk borders too) is AIR. One ArrayMesh, one surface per chunk.
## Vertex colour = palette colour * face shade, then optional hook (8b AO / 8c shadow).
## Step 7c: faces of WATER / FALL / FOAM voxels carry UV.x = anim_kind() (1 / 2 / 3) so the chunk shader can animate them. A chunk with none of
## them gets no UV array at all (nothing extra in memory); the geometry and the colours are identical either way.
const CHUNK := OverworldVoxel.CHUNK_SIZE
## Face order: +Y, -Y, +X, -X, +Z, -Z. Corners clockwise seen from outside.
const FACE_NORMALS: Array[Vector3i] = [
	Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(1, 0, 0),
	Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1),
]
const FACE_CORNERS: Array = [
	[Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, 0)],
	[Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(0, 0, 1)],
	[Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0)],
]
## Hook: Callable(world, x, y, z, face, corner, color) -> Color. Empty = none.
var vertex_color_hook: Callable = Callable()
## Per-face base colour: Callable(x, y, z, face, material) -> Color. Replaces palette colour * face shade
## (step 1c parity: terrain colours come from per-cell data). Empty = palette. The hook above still runs after it.
var face_color_fn: Callable = Callable()
## Skip the -Y face of every column's lowest solid voxel (y = 0, or the leading AIR run's end, step 3b): nobody sees the
## underside of the island from above.
var cull_floor := false
## Column fast path, used while the world has no edits (and, per column, away from VoxelWorld.mark_complex columns): faces come from column heights, interior voxels are never
## visited. Same mesh as the slow path (the test compares triangle counts).
var use_fast_path := true
var last_triangles: int = 0
var last_ms: float = 0.0
var _use_hook := false
var _s := 1.0
var _uvs := PackedVector2Array()   # step 7c: filled lazily, stays empty while the chunk has no animated face
## Step 7c: animation class of a material, written to UV.x. 0 = none, 1 = WATER, 2 = FALL, 3 = FOAM.
static func anim_kind(m: int) -> float:
	if m == OverworldVoxel.WATER:
		return 1.0
	if m == OverworldVoxel.FALL:
		return 2.0
	if m == OverworldVoxel.FOAM:
		return 3.0
	return 0.0
static func chunk_counts(world: VoxelWorld) -> Vector2i:
	return Vector2i(ceili(float(world.size_x) / CHUNK), ceili(float(world.size_z) / CHUNK))
## Chunks whose mesh changes when voxel (x, z) changes: own + border neighbours.
static func chunks_touching(x: int, z: int) -> Array[Vector2i]:
	var cx := x / CHUNK
	var cz := z / CHUNK
	var out: Array[Vector2i] = [Vector2i(cx, cz)]
	if x % CHUNK == 0 and cx > 0:
		out.append(Vector2i(cx - 1, cz))
	if x % CHUNK == CHUNK - 1:
		out.append(Vector2i(cx + 1, cz))
	if z % CHUNK == 0 and cz > 0:
		out.append(Vector2i(cx, cz - 1))
	if z % CHUNK == CHUNK - 1:
		out.append(Vector2i(cx, cz + 1))
	return out
## Returns mesh (no surface when chunk empty). Sets last_triangles, last_ms.
func build(world: VoxelWorld, cx: int, cz: int) -> ArrayMesh:
	var t0 := Time.get_ticks_usec()
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	_s = OverworldVoxel.VOXEL_SIZE
	_use_hook = vertex_color_hook.is_valid()
	_uvs = PackedVector2Array()
	var fast := use_fast_path and world.edit_count() == 0
	var x0 := cx * CHUNK
	var z0 := cz * CHUNK
	for x in range(x0, mini(x0 + CHUNK, world.size_x)):
		for z in range(z0, mini(z0 + CHUNK, world.size_z)):
			if fast and not world.near_complex(x, z):
				_column_fast(world, x, z, verts, normals, colors, indices)
			else:
				_column_slow(world, x, z, verts, normals, colors, indices)
	var mesh := ArrayMesh.new()
	if not verts.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = indices
		if not _uvs.is_empty():
			_uvs.resize(verts.size())
			arrays[Mesh.ARRAY_TEX_UV] = _uvs
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	last_triangles = indices.size() / 3
	last_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return mesh
func _column_slow(world: VoxelWorld, x: int, z: int, verts: PackedVector3Array, normals: PackedVector3Array,
		colors: PackedColorArray, indices: PackedInt32Array) -> void:
	for y in world.column_top_bound(x, z):
		var m := world.get_voxel(x, y, z)
		if m == VoxelWorld.AIR:
			continue
		for f in 6:
			if cull_floor and f == 1 and y == world.floor_at(x, z):
				continue
			var n := FACE_NORMALS[f]
			if world.get_voxel(x + n.x, y + n.y, z + n.z) != VoxelWorld.AIR:
				continue
			_emit(world, x, y, z, f, m, verts, normals, colors, indices)
func _column_fast(world: VoxelWorld, x: int, z: int, verts: PackedVector3Array, normals: PackedVector3Array,
		colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var h := world.ground_height_at(x, z)
	if h == 0:
		return
	var lo := world.floor_at(x, z)   # step 3b: solid is [lo, h); lo > 0 under a floating underside
	if lo >= h:
		return
	var runs := world.column_runs(x, z)
	_emit(world, x, h - 1, z, 0, runs[runs.size() - 2], verts, normals, colors, indices)
	if not cull_floor:
		_emit(world, x, lo, z, 1, runs[2] if runs[0] == VoxelWorld.AIR else runs[0], verts, normals, colors, indices)
	for f in range(2, 6):
		var n := FACE_NORMALS[f]
		var hn := world.ground_height_at(x + n.x, z + n.z)
		var ln := world.floor_at(x + n.x, z + n.z)
		if hn <= ln:   # neighbour column empty: the whole side is open
			_emit_side(world, x, z, f, runs, lo, h, verts, normals, colors, indices)
			continue
		if ln > lo:   # open below the neighbour's floor
			_emit_side(world, x, z, f, runs, lo, mini(ln, h), verts, normals, colors, indices)
		if hn < h:   # open above the neighbour's top
			_emit_side(world, x, z, f, runs, maxi(hn, lo), h, verts, normals, colors, indices)
## Side faces (face f) of the solid voxels y in [from_y, to_y) of column (x, z), by run material.
func _emit_side(world: VoxelWorld, x: int, z: int, f: int, runs: PackedInt32Array, from_y: int, to_y: int, verts: PackedVector3Array,
		normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var acc := 0
	for i in range(0, runs.size(), 2):
		var top := acc + runs[i + 1]
		if runs[i] != VoxelWorld.AIR:
			for y in range(maxi(acc, from_y), mini(top, to_y)):
				_emit(world, x, y, z, f, runs[i], verts, normals, colors, indices)
		acc = top
		if acc >= to_y:
			break
func _emit(world: VoxelWorld, x: int, y: int, z: int, f: int, m: int, verts: PackedVector3Array,
		normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var col: Color
	if face_color_fn.is_valid():
		col = face_color_fn.call(x, y, z, f, m)
	else:
		var base: Color = OverworldVoxel.COLORS[m]
		var shade := OverworldVoxel.FACE_SHADE[f]
		col = Color(base.r * shade, base.g * shade, base.b * shade, base.a)
	var n := Vector3(FACE_NORMALS[f])
	var vi := verts.size()
	var kind := anim_kind(m)
	if kind > 0.0:
		_uvs.resize(vi)
		for c in 4:
			_uvs.push_back(Vector2(kind, 0.0))
	elif not _uvs.is_empty():
		_uvs.resize(vi + 4)
	var corners: Array = FACE_CORNERS[f]
	var origin := Vector3(x, y, z)
	for c in 4:
		var cc := col
		if _use_hook:
			cc = vertex_color_hook.call(world, x, y, z, f, c, col)
		verts.append((origin + (corners[c] as Vector3)) * _s)
		normals.append(n)
		colors.append(cc)
	indices.append_array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3])
```

=== scripts/run/voxel_chunk_view.gd ===
```gdscript
class_name VoxelChunkView
extends Node3D
## One MeshInstance3D per chunk. Rebuilds only dirty chunks on VoxelWorld edits.
## Debug: F6 toggles chunk wireframe (or set debug_wireframe).
## Step 3c: set_clip_z(z) hides everything beyond local z (cross-section view, scripts/run/overworld/overworld_slice.gd),
## clear_clip() restores the plain look.
## Step 7c: one ShaderMaterial (shaders/overworld_voxel_anim.gdshader) for every chunk: vertex colour, unshaded, the clip plane, and the water
## shimmer / waterfall flow / foam flicker of the faces the mesher tags in UV.x. set_animated(false) freezes it. No extra draw call.
const DEBUG_KEY := KEY_F6
const Cfg = preload("res://data/run/overworld_anim.gd")
const SHADER_PATH := "res://shaders/overworld_voxel_anim.gdshader"
const NO_CLIP := 1.0e9
var world: VoxelWorld
var mesher := VoxelChunkMesher.new()
var debug_wireframe := false:
	set(v):
		debug_wireframe = v
		if _wire_root:
			_wire_root.visible = v
var _chunks: Dictionary = {}  # Vector2i -> MeshInstance3D
var _dirty: Dictionary = {}   # Vector2i -> true
var _material: ShaderMaterial
var animated := true:
	set(v):
		animated = v
		if _material:
			_material.set_shader_parameter("anim_on", 1.0 if v else 0.0)
var _clipped := false
var _wire_root: Node3D
func setup(p_world: VoxelWorld) -> void:
	world = p_world
	_material = _make_material()
	animated = Cfg.ENABLED
	_wire_root = Node3D.new()
	_wire_root.name = "ChunkWire"
	_wire_root.visible = debug_wireframe
	add_child(_wire_root)
	world.voxel_changed.connect(_on_voxel_changed)
	rebuild_all()
## Cross-section: fragments with local z beyond `z` are discarded. Chunk meshes are in this node's local space (voxel * VOXEL_SIZE).
func set_clip_z(z: float) -> void:
	_clipped = true
	_material.set_shader_parameter("clip_z", z)
func clear_clip() -> void:
	_clipped = false
	_material.set_shader_parameter("clip_z", NO_CLIP)
## true while a cross-section clip is set.
func is_clipped() -> bool:
	return _clipped
## Step 7c: water / waterfall / foam animation on (true) or frozen (false).
func set_animated(on: bool) -> void:
	animated = on
## Step 7c: number of chunk meshes whose surface carries animated faces (UV array present), and the animated vertex count.
func anim_stats() -> Dictionary:
	var chunks := 0
	var verts := 0
	for inst: MeshInstance3D in _chunks.values():
		if inst.mesh == null or inst.mesh.get_surface_count() == 0:
			continue
		var arr := inst.mesh.surface_get_arrays(0)
		var uv: Variant = arr[Mesh.ARRAY_TEX_UV]
		if uv == null or (uv as PackedVector2Array).is_empty():
			continue
		chunks += 1
		for v in (uv as PackedVector2Array):
			if v.x > 0.5:
				verts += 1
	return {"chunks": chunks, "verts": verts, "draw_calls": _chunks.size()}
func _make_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADER_PATH) as Shader
	m.set_shader_parameter("clip_z", NO_CLIP)
	m.set_shader_parameter("voxel", OverworldVoxel.VOXEL_SIZE)
	m.set_shader_parameter("wave_speed", Cfg.WAVE_SPEED)
	m.set_shader_parameter("wave_amp", Cfg.WAVE_AMP)
	m.set_shader_parameter("sparkle_rate", Cfg.SPARKLE_RATE)
	m.set_shader_parameter("sparkle_density", Cfg.SPARKLE_DENSITY)
	m.set_shader_parameter("sparkle_mix", Cfg.SPARKLE_MIX)
	m.set_shader_parameter("fall_speed", Cfg.FALL_SPEED)
	m.set_shader_parameter("fall_period", Cfg.FALL_PERIOD)
	m.set_shader_parameter("fall_duty", Cfg.FALL_DUTY)
	m.set_shader_parameter("fall_amp", Cfg.FALL_AMP)
	m.set_shader_parameter("foam_rate", Cfg.FOAM_RATE)
	m.set_shader_parameter("foam_dip", Cfg.FOAM_DIP)
	return m
func rebuild_all() -> void:
	var t0 := Time.get_ticks_usec()
	var counts := VoxelChunkMesher.chunk_counts(world)
	var tris := 0
	for cx in counts.x:
		for cz in counts.y:
			tris += rebuild_chunk(Vector2i(cx, cz), false)["triangles"]
			_ensure_wire(Vector2i(cx, cz))
	print("voxel meshing: %d chunks, %d tris, %.1f ms" % [counts.x * counts.y, tris, (Time.get_ticks_usec() - t0) / 1000.0])
## Rebuilds exactly one chunk. Returns {chunk, triangles, ms}.
func rebuild_chunk(c: Vector2i, log: bool = true) -> Dictionary:
	var mesh := mesher.build(world, c.x, c.y)
	var inst: MeshInstance3D = _chunks.get(c)
	if inst == null:
		inst = MeshInstance3D.new()
		inst.name = "Chunk_%d_%d" % [c.x, c.y]
		inst.material_override = _material
		add_child(inst)
		_chunks[c] = inst
	inst.mesh = mesh
	var stats := {"chunk": c, "triangles": mesher.last_triangles, "ms": mesher.last_ms}
	if log:
		print("chunk (%d,%d): %d tris, %.2f ms" % [c.x, c.y, stats["triangles"], stats["ms"]])
	return stats
func _on_voxel_changed(x: int, _y: int, z: int) -> void:
	var counts := VoxelChunkMesher.chunk_counts(world)
	for c in VoxelChunkMesher.chunks_touching(x, z):
		if c.x >= 0 and c.y >= 0 and c.x < counts.x and c.y < counts.y:
			_dirty[c] = true
func _process(_delta: float) -> void:
	if _dirty.is_empty():
		return
	var keys := _dirty.keys()
	keys.sort()
	_dirty.clear()
	for c: Vector2i in keys:
		rebuild_chunk(c)
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and not k.echo and k.keycode == DEBUG_KEY:
		debug_wireframe = not debug_wireframe
func _ensure_wire(c: Vector2i) -> void:
	var s := OverworldVoxel.VOXEL_SIZE
	var lo := Vector3(c.x * VoxelChunkMesher.CHUNK, 0, c.y * VoxelChunkMesher.CHUNK) * s
	var hi := Vector3(
		mini((c.x + 1) * VoxelChunkMesher.CHUNK, world.size_x), world.max_y,
		mini((c.y + 1) * VoxelChunkMesher.CHUNK, world.size_z)) * s
	var p := PackedVector3Array()
	for i in 8:
		p.append(Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z))
	var edges := [0, 1, 2, 3, 4, 5, 6, 7, 0, 2, 1, 3, 4, 6, 5, 7, 0, 4, 1, 5, 2, 6, 3, 7]
	var idx := PackedInt32Array(edges)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = p
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 0.9, 0.2)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	_wire_root.add_child(mi)
```

=== scripts/run/voxel_world.gd ===
```gdscript
class_name VoxelWorld
extends RefCounted
## Voxel store, no meshing. Column store + sparse edit Dictionary.
## Column: bottom-up material runs from y=0, flat [mat, count, mat, count...]. Step 3b: a column may start with an AIR run
## (the island underside floats above y=0); floor_at() is that run's length, ground_height_at() still counts it.
## Edit: Vector3i -> material id. AIR (0) edit = carve. Edits equal to the
## column value are erased, so state is canonical.
signal voxel_changed(x: int, y: int, z: int)
const AIR := 0
var size_x: int
var size_z: int
var max_y: int
var material_keys: PackedStringArray
var _heights: PackedInt32Array = PackedInt32Array()
var _floors: PackedInt32Array = PackedInt32Array()   # per column: leading AIR voxels (lowest solid y), derived from the runs
var _runs: Array = []
var _edits: Dictionary = {}
var _complex: Dictionary = {}   # Vector2i -> true: column with an AIR gap above solid voxels (bridge decks); the mesher takes its slow path there
var _edit_top: Dictionary = {}  # Vector2i -> highest edited y + 1 (upper bound, never lowered)
func _init(p_size_x: int, p_size_z: int, p_max_y: int, p_material_keys: PackedStringArray = PackedStringArray()) -> void:
	size_x = p_size_x
	size_z = p_size_z
	max_y = p_max_y
	material_keys = p_material_keys
	var n := size_x * size_z
	_heights.resize(n)
	_floors.resize(n)
	_floors.fill(0)
	_runs.resize(n)
	for i in n:
		_runs[i] = PackedInt32Array()
func bounds() -> Vector3i:
	return Vector3i(size_x, max_y, size_z)
func in_bounds(x: int, y: int, z: int) -> bool:
	return x >= 0 and x < size_x and z >= 0 and z < size_z and y >= 0 and y < max_y
func set_column(x: int, z: int, runs: PackedInt32Array) -> void:
	assert(x >= 0 and x < size_x and z >= 0 and z < size_z, "set_column out of bounds")
	assert(runs.size() % 2 == 0, "runs must be [mat, count] pairs")
	var merged := PackedInt32Array()
	var total := 0
	for i in range(0, runs.size(), 2):
		var mat := runs[i]
		var count := runs[i + 1]
		if count <= 0:
			continue
		total += count
		var m := merged.size()
		if m > 0 and merged[m - 2] == mat:
			merged[m - 1] += count
		else:
			merged.append(mat)
			merged.append(count)
	assert(total <= max_y, "column exceeds max_y")
	var idx := x * size_z + z
	_runs[idx] = merged
	_heights[idx] = mini(total, max_y)
	_floors[idx] = mini(merged[1], total) if merged.size() > 0 and merged[0] == AIR else 0
func ground_height_at(x: int, z: int) -> int:
	if x < 0 or x >= size_x or z < 0 or z >= size_z:
		return 0
	return _heights[x * size_z + z]
## Lowest solid y of the column (its leading AIR run), 0 for a column that starts on the ground. Edits are not counted.
func floor_at(x: int, z: int) -> int:
	if x < 0 or x >= size_x or z < 0 or z >= size_z:
		return 0
	return _floors[x * size_z + z]
## Top solid y + 1 including edits. 0 = empty column.
func height_at(x: int, z: int) -> int:
	if x < 0 or x >= size_x or z < 0 or z >= size_z:
		return 0
	var top: int = maxi(_heights[x * size_z + z], _edit_top.get(Vector2i(x, z), 0))
	var y := top - 1
	while y >= 0:
		if get_voxel(x, y, z) != AIR:
			return y + 1
		y -= 1
	return 0
func surface_material_at(x: int, z: int) -> int:
	var h := height_at(x, z)
	if h == 0:
		return AIR
	return get_voxel(x, h - 1, z)
func get_voxel(x: int, y: int, z: int) -> int:
	if not in_bounds(x, y, z):
		return AIR
	var key := Vector3i(x, y, z)
	if _edits.has(key):
		return _edits[key]
	return _column_get(x, y, z)
func set_voxel(x: int, y: int, z: int, material: int) -> bool:
	if not in_bounds(x, y, z):
		return false
	var key := Vector3i(x, y, z)
	var old := get_voxel(x, y, z)
	if material == old:
		return true
	if material == _column_get(x, y, z):
		_edits.erase(key)
	else:
		_edits[key] = material
	if material != AIR:
		var ck := Vector2i(x, z)
		_edit_top[ck] = maxi(_edit_top.get(ck, 0), y + 1)
	voxel_changed.emit(x, y, z)
	return true
## Cheap upper bound of solid y + 1 (ground or highest edit). For meshers.
func column_top_bound(x: int, z: int) -> int:
	if x < 0 or x >= size_x or z < 0 or z >= size_z:
		return 0
	return maxi(_heights[x * size_z + z], _edit_top.get(Vector2i(x, z), 0))
## Bottom-up [mat, count, ...] runs of the column (no edits applied). Read-only: do not modify.
func column_runs(x: int, z: int) -> PackedInt32Array:
	return _runs[x * size_z + z]
## Marks column (x, z) as complex: its runs hold AIR between solid voxels (a deck over water). The chunk mesher uses the slow path for it
## and for the columns around it; every other column keeps the fast path. Call after set_column.
func mark_complex(x: int, z: int) -> void:
	_complex[Vector2i(x, z)] = true
## true when (x, z) or one of its 8 neighbour columns is complex.
func near_complex(x: int, z: int) -> bool:
	if _complex.is_empty():
		return false
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			if _complex.has(Vector2i(x + dx, z + dz)):
				return true
	return false
func complex_count() -> int:
	return _complex.size()
func edit_count() -> int:
	return _edits.size()
## Stable SHA-256 hex over keys, dims, columns, sorted edits.
func hash() -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(PackedInt32Array([size_x, size_z, max_y]).to_byte_array())
	ctx.update("|".join(material_keys).to_utf8_buffer())
	ctx.update(_heights.to_byte_array())
	var flat := PackedInt32Array()
	for runs: PackedInt32Array in _runs:
		flat.append(runs.size())
		flat.append_array(runs)
	ctx.update(flat.to_byte_array())
	var keys: Array = _edits.keys()
	keys.sort_custom(func(a: Vector3i, b: Vector3i) -> bool:
		if a.x != b.x:
			return a.x < b.x
		if a.y != b.y:
			return a.y < b.y
		return a.z < b.z)
	var ef := PackedInt32Array()
	for k: Vector3i in keys:
		ef.append(k.x)
		ef.append(k.y)
		ef.append(k.z)
		ef.append(_edits[k])
	ctx.update(ef.to_byte_array())
	return ctx.finish().hex_encode()
func _column_get(x: int, y: int, z: int) -> int:
	var idx := x * size_z + z
	if y >= _heights[idx]:
		return AIR
	var runs: PackedInt32Array = _runs[idx]
	var acc := 0
	for i in range(0, runs.size(), 2):
		acc += runs[i + 1]
		if y < acc:
			return runs[i]
	return AIR
```

=== scripts/run/voxel_world_fill.gd ===
```gdscript
class_name VoxelWorldFill
extends RefCounted
## Fills a VoxelWorld from a heightfield. Adapter, no terrain dependency.
## Hookup (needs OverworldTerrain, not provided): height_fn / surface_fn read
## the terrain's per-cell height + is_water/is_land, scaled to voxel units.
## height_fn(x, z) -> int voxels. surface_fn(x, z) -> material id.
## Top voxel = surface material, below = body_material.
static func fill(world: VoxelWorld, height_fn: Callable, surface_fn: Callable, body_material: int = OverworldVoxel.ROCK) -> void:
	for x in world.size_x:
		for z in world.size_z:
			var h: int = clampi(height_fn.call(x, z), 0, world.max_y)
			if h == 0:
				world.set_column(x, z, PackedInt32Array())
				continue
			world.set_column(x, z, PackedInt32Array([body_material, h - 1, surface_fn.call(x, z), 1]))
```

=== shaders/overworld_smoke.gdshader ===
```glsl
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back;
// Step 7c: smoke puffs. One MultiMesh of voxel cubes; instance transform = emitter position, INSTANCE_CUSTOM =
// (phase 0..1, speed factor, size factor, kind 0 chimney / 1 fire). A puff climbs, leans along the wind, grows, changes colour and fades
// over `life` seconds, then starts again (alpha is 0 at the jump). Its centre snaps to the voxel grid so it moves in voxel steps.
uniform float life = 3.4;
uniform float rise = 1.5;
uniform vec2 wind = vec2(0.8, 0.6);
uniform float drift = 0.8;
uniform float wobble = 0.10;
uniform float size_from = 0.7;
uniform float size_to = 1.9;
uniform float alpha_max = 0.6;
uniform float voxel = 0.25;
uniform vec4 chimney_from : source_color = vec4(0.96, 0.95, 0.93, 1.0);
uniform vec4 chimney_to : source_color = vec4(0.79, 0.79, 0.82, 1.0);
uniform vec4 fire_ember : source_color = vec4(1.0, 0.63, 0.25, 1.0);
uniform vec4 fire_from : source_color = vec4(0.55, 0.53, 0.51, 1.0);
uniform vec4 fire_to : source_color = vec4(0.77, 0.76, 0.75, 1.0);
varying vec4 v_col;
void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float spd = INSTANCE_CUSTOM.y;
	float sz = INSTANCE_CUSTOM.z;
	float is_fire = INSTANCE_CUSTOM.w;
	float t = fract(TIME / life * spd + phase);
	vec3 origin = MODEL_MATRIX[3].xyz;
	float a = phase * 40.0;
	vec3 off = vec3(
		wind.x * drift * t + sin(t * 8.0 + a) * wobble * t,
		rise * t,
		wind.y * drift * t + cos(t * 7.0 + a) * wobble * t);
	vec3 centre = floor((origin + off) / voxel) * voxel + vec3(0.5 * voxel);
	float s = mix(size_from, size_to, t) * sz;
	VERTEX = VERTEX * s + (centre - origin);
	vec3 c_chimney = mix(chimney_from.rgb, chimney_to.rgb, t);
	vec3 c_fire = mix(fire_ember.rgb, fire_from.rgb, smoothstep(0.0, 0.2, t));
	c_fire = mix(c_fire, fire_to.rgb, smoothstep(0.2, 1.0, t));
	vec3 c = mix(c_chimney, c_fire, step(0.5, is_fire));
	float shade = 0.82 + 0.18 * NORMAL.y;
	float alpha = alpha_max * smoothstep(0.0, 0.1, t) * (1.0 - smoothstep(0.5, 1.0, t));
	v_col = vec4(c * shade, alpha);
}
void fragment() {
	ALBEDO = v_col.rgb;
	ALPHA = v_col.a;
}
```

=== shaders/overworld_voxel_anim.gdshader ===
```glsl
shader_type spatial;
render_mode unshaded;
// Step 7c: overworld chunk shader. Same look as the plain vertex-colour material, plus
//  - the cross-section clip of the slice debug view (clip_z, local z), and
//  - cheap animation of the voxels the mesher tags in UV.x: 1 = WATER, 2 = FALL (waterfall sheet), 3 = FOAM.
// Everything is a function of the voxel cell and TIME: no textures, no per-frame script, no extra draw call. Steps are quantised to voxels.
uniform float clip_z = 1.0e9;
uniform float anim_on : hint_range(0.0, 1.0) = 1.0;
uniform float voxel = 0.25;
uniform float wave_speed = 1.4;
uniform float wave_amp = 0.07;
uniform float sparkle_rate = 3.0;
uniform float sparkle_density = 0.03;
uniform float sparkle_mix = 0.5;
uniform float fall_speed = 9.0;
uniform float fall_period = 5.0;
uniform float fall_duty = 0.38;
uniform float fall_amp = 0.22;
uniform float foam_rate = 4.0;
uniform float foam_dip = 0.10;
varying vec3 local_pos;
varying vec3 local_nrm;
varying float kind;
float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}
void vertex() {
	local_pos = VERTEX;
	local_nrm = NORMAL;
	kind = UV.x;
}
void fragment() {
	if (local_pos.z > clip_z - 0.0005) {
		discard;
	}
	vec3 col = COLOR.rgb;
	if (anim_on > 0.5 && kind > 0.5) {
		// The voxel that owns this face: step half a hair inside along the normal.
		vec3 cell = floor(local_pos / voxel - local_nrm * 0.02);
		int k = int(kind + 0.5);
		if (k == 1 && local_nrm.y > 0.5) {
			float h = hash13(vec3(cell.x, 3.0, cell.z));
			float w = sin(dot(cell.xz, vec2(0.55, 0.35)) + TIME * wave_speed + h * 2.0) * 0.5 + 0.5;
			w = floor(w * 3.0) / 3.0;
			col *= 1.0 + (w - 0.5) * 2.0 * wave_amp;
			float s = hash13(vec3(cell.x, floor(TIME * sparkle_rate), cell.z));
			if (s > 1.0 - sparkle_density) {
				col = mix(col, vec3(1.0), sparkle_mix);
			}
		} else if (k == 2) {
			float hc = hash13(vec3(cell.x, 7.0, cell.z));
			float s = floor(cell.y + TIME * fall_speed * (0.75 + 0.5 * hc));
			float lit = step(fract(s / fall_period + hc), fall_duty);
			col = col * (1.0 - fall_amp * 0.5) + (vec3(1.0) - col) * lit * fall_amp;
		} else if (k == 3) {
			float f = hash13(vec3(cell.x + cell.y * 17.0, floor(TIME * foam_rate), cell.z));
			col *= 1.0 - foam_dip * step(0.65, f);
		}
	}
	ALBEDO = col;
}
```
