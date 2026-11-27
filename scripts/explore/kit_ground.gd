extends RefCounted
## The art-migration ground (docs/direction/art_migration.md; owner: "keep the colour of the first, and for the texture use
## the sprite"): every surface keeps the colour ground paint gives it and takes only the light and dark of the Adventure
## Begins tiles. Tops: height 0's grass tiles, roads height 2's sand; sides: each block's side tiles (terrain_tiles.gd
## TILES). Over those, the tiles picked in the model preview's "Tile picker": auto-tiled ground and road, and cliff sides.
const Grid = preload("res://scripts/battle/grid.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const TerrainTiles = preload("res://scripts/battle/terrain_tiles.gd")

const PICKS := "res://data/run/tile_picks.cfg"   # not a resource: an export must include *.cfg
const SIDE_LIGHT := 0.6   # the cliff sides, whatever the sun
static var _means := {}   # "sheet|rect" -> mean linear luminance, measured once


## `wash` is the painted ground's material, `earth` / `stone` the side colours ground paint may have given the blocks.
static func apply(stage: Stage3D, grid, wash: ShaderMaterial, road_cells: Array, grass_tone: Color, stone_tone: Color, stone_side: Color, dry_tone := Color("baa666")) -> void:
	var sheet := TerrainTiles._load_sheet()
	if sheet == null:
		return
	var lib: MeshLibrary = stage.terrain.mesh_library
	var kit := TerrainTiles.build_library(Stage3D.STEP, Stage3D.BASE_DEPTH, Stage3D.WALL_LEVEL, true)
	for id in kit.get_item_list():
		if id >= TerrainTiles.TILES.size():
			continue   # the deck slab has no cliff tiles
		var old := (lib.get_item_mesh(id) as Mesh).surface_get_material(0) as BaseMaterial3D
		var mat := (kit.get_item_mesh(id) as Mesh).surface_get_material(0) as ShaderMaterial
		mat.set_shader_parameter("detail_only", true)
		mat.set_shader_parameter("detail_color", old.albedo_color if old != null else Color(0.5, 0.45, 0.4))
		mat.set_shader_parameter("detail_mean", _mean(sheet, TerrainTiles.TILES[id]["side"]))
		mat.set_shader_parameter("tint", Color.WHITE)
		mat.set_shader_parameter("side_light", SIDE_LIGHT)
	stage.terrain.mesh_library = kit
	var grass: Rect2i = TerrainTiles.TILES[0]["top"]
	var road: Rect2i = TerrainTiles.TILES[2]["top"]
	wash.set_shader_parameter("detail_on", true)
	wash.set_shader_parameter("detail_atlas", sheet)
	wash.set_shader_parameter("detail_grass_rect", Vector4i(grass.position.x, grass.position.y, grass.size.x, grass.size.y))
	wash.set_shader_parameter("detail_road_rect", Vector4i(road.position.x, road.position.y, road.size.x, road.size.y))
	wash.set_shader_parameter("detail_grass_mean", _mean(sheet, grass))
	wash.set_shader_parameter("detail_road_mean", _mean(sheet, road))
	var tone: Color = wash.get_shader_parameter("ground_color")
	var ground := "grass" if tone.is_equal_approx(grass_tone) else ("stone" if tone.is_equal_approx(stone_tone) else "dry")
	_apply_picks(kit, grid, wash, road_cells, ground, stone_side, {"grass": grass_tone, "dry": dry_tone, "stone": stone_tone})


## The picked tiles over the defaults; a surface not picked keeps the plain pattern. `TILE_PICKS` reads another file (tests).
static func _apply_picks(lib: MeshLibrary, grid, wash: ShaderMaterial, road_cells: Array, ground: String, stone_side: Color, tones: Dictionary) -> void:
	var path := OS.get_environment("TILE_PICKS")
	var cfg := ConfigFile.new()
	if cfg.load(PICKS if path.is_empty() else path) != OK:
		return
	var tiles: Array = []
	var extras: Array = []
	tiles.resize(52)
	tiles.fill(Vector2i.ZERO)
	extras.resize(32)
	extras.fill(Vector2i.ZERO)
	var counts := Vector4i.ZERO
	var means := Vector4(0.5, 0.5, 0.5, 0.5)
	# set 0 the region's ground, 1 the road, 2 and 3 the other two grounds, for tiles with a surface of their own
	var others: Array = ["grass", "dry", "stone"].filter(func(s: String) -> bool: return s != ground)
	var ids: Array = [ground, "road"] + others
	var names := ["ground", "road", "a", "b"]
	wash.set_shader_parameter("alt_color_a", tones[others[0]])
	wash.set_shader_parameter("alt_color_b", tones[others[1]])
	for set_index in 4:
		var id: String = ids[set_index]
		var picked: Array = cfg.get_value(id, "tiles", [])
		var sheet := _picked_sheet(cfg, id)
		if picked.size() != 13 or sheet == null:
			continue
		var extra: Array = cfg.get_value(id, "extra", [])
		extra = extra.slice(0, 8)
		for i in 13:
			tiles[set_index * 13 + i] = picked[i]
		for i in extra.size():
			extras[set_index * 8 + i] = extra[i]
		counts[set_index] = extra.size()
		means[set_index] = _mean(sheet, Rect2i(picked[0], Vector2i.ONE))
		wash.set_shader_parameter("auto_%s_atlas" % names[set_index], sheet)
		wash.set_shader_parameter("auto_%s_on" % names[set_index], true)
	wash.set_shader_parameter("auto_tiles", tiles)
	wash.set_shader_parameter("auto_extra", extras)
	wash.set_shader_parameter("auto_extra_count", counts)
	wash.set_shader_parameter("auto_mean", means)
	wash.set_shader_parameter("auto_mask", ImageTexture.create_from_image(ground_mask(grid, road_cells, ground)))
	for item in lib.get_item_list():
		var mat := (lib.get_item_mesh(item) as Mesh).surface_get_material(0) as ShaderMaterial
		if mat == null:
			continue
		var stone := (mat.get_shader_parameter("detail_color") as Color).is_equal_approx(stone_side)
		var id := "stone_side" if stone else "earth_side"
		var rect: Rect2i = cfg.get_value(id, "rect", Rect2i())
		var sheet := _picked_sheet(cfg, id)
		if rect.size == Vector2i.ZERO or sheet == null:
			continue
		mat.set_shader_parameter("side_atlas", sheet)
		mat.set_shader_parameter("side_rect", Vector4i(rect.position.x, rect.position.y, rect.size.x, rect.size.y))
		mat.set_shader_parameter("side_mean", _mean(sheet, rect))
		mat.set_shader_parameter("side_own_atlas", true)


static func _picked_sheet(cfg: ConfigFile, id: String) -> Texture2D:
	var path := String(cfg.get_value(id, "sheet", ""))
	if path.is_empty():
		return null
	if not ResourceLoader.exists(path):
		push_error("kit ground: the picked sheet is gone: %s; pick %s again" % [path, id])
		return null
	return load(path) as Texture2D


## One byte per map cell: which of the eight neighbours is the same surface (on the map, not a wall, road beside road or
## ground beside ground, the same height). A cell with no surface of its own is the region's `ground`.
static func ground_mask(map_grid, road_cells: Array, ground := "") -> Image:
	var size := Vector2i.ONE
	for c: Vector2i in map_grid.heights:
		if c.x < Grid.UPPER_X / 2:   # decks are painted by their own block
			size = size.max(c + Vector2i.ONE)
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_R8)
	var around: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0),
		Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)]
	for c: Vector2i in map_grid.heights:
		if c.x < 0 or c.y < 0 or c.x >= size.x or c.y >= size.y:
			continue
		var bits := 0
		for i in around.size():
			var n := c + around[i]
			if map_grid.heights.has(n) and not map_grid.walls.has(n) and road_cells.has(n) == road_cells.has(c) and (road_cells.has(c) or map_grid.surface.get(n, ground) == map_grid.surface.get(c, ground)) and map_grid.height_at(n) == map_grid.height_at(c):
				bits |= 1 << i
		img.set_pixel(c.x, c.y, Color8(bits, 0, 0))
	return img


## Mean linear luminance of a rect of 16 px tiles: the shaders scale each texel by its luminance over this, so the painted
## colour stays the average and the tile adds only its light and dark.
static func _mean(sheet: Texture2D, r: Rect2i) -> float:
	var key := "%s|%s" % [sheet.resource_path, r]
	if _means.has(key):
		return _means[key]
	var img := sheet.get_image()
	var sum := 0.0
	var n := 0
	for y in range(r.position.y * 16, r.end.y * 16):
		for x in range(r.position.x * 16, r.end.x * 16):
			var c := img.get_pixel(x, y).srgb_to_linear()
			sum += c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722
			n += 1
	_means[key] = maxf(sum / maxi(n, 1), 0.001)
	return _means[key]
