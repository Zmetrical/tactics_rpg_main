extends RefCounted
## Step 6a: data-driven prefabs. Pure logic (RefCounted), no nodes, no class_name (use preload / load). No random numbers.
## One prefab = one text file in data/world/prefabs/ (Cfg.DIR, extension Cfg.EXT); the file name (no extension) is the prefab name.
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
const Cfg = preload("res://data/world/overworld_prefab.gd")
const Voxel = preload("res://data/world/overworld_voxel.gd")
const DebugScript = preload("res://scripts/world/debug/overworld_debug.gd")

const PATH := "res://scripts/world/overworld_prefab.gd"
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
