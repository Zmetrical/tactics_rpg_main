extends RefCounted
## One exploration scene as plain data, for the scene editor: read from a scene under scenes/explore/, edited, written back as text in the
## layout tools/make_scenes.py writes (write_scene), so diffs stay readable and the builder's hand_edited check finds the flag.
## Heights: levels 0-10 and walls, absent = hole (`tiles` holds the GridMap item, see item_of / level). Props and interactables keep x / z and a turn; their y always follows the ground they stand on.
## Markers are cells. Compass: N = -Z (row 0), E = +X, S = +Z, W = -X.
## Decisions: docs/decisions/exploration/2026-11-12-scene-editor.md.

const STEP := 0.5
const WALL := 4
const MAX_LEVEL := 10
const SURFACES: Array[String] = ["grass", "dry", "stone"]   # ground painted per cell (MapLoader's surface_<id>)
const LIB := "res://data/maps/tile_library.tres"
## Root metadata written first, in this order (make_scenes.py write_scene). Any other key follows, as read.
const META_ORDER: Array[String] = ["location_kind", "shape", "modifier", "region", "theme", "title", "mood"]
## Root children the scene format names; every other instanced child is a scenery prop.
const GROUPS: Array[String] = ["Tiles", "PlayerStarts", "EnemyStarts", "Exits", "Entries", "Deploy", "Interact", "RivalSpots", "Ladders"]

var root_name := "Scene"
var meta := {}               # String -> Variant (not hand_edited, not road)
var meta_order: Array[String] = []   # root metadata keys as the file had them (with hand_edited and road): a save keeps that order
var size := Vector2i.ZERO    # width (x), depth (z)
var tiles := {}              # Vector2i -> GridMap item (0..3, WALL, 5..11 for levels 4..10)
var decks := {}              # Vector2i -> tile item of the upper floor over the cell (GridMap layer 1); kept, not edited
var ladders: Array = []      # {name, from, to}; kept, not edited
var road := {}               # Vector2i -> true
var player: Array = []       # Vector2i
var enemy: Array = []        # {cell: Vector2i, group: String}
var exits := {}              # "N1" -> Array of Vector2i
var entries := {}            # "N1" -> Array of Vector2i, leader first
var slots: Array = []        # Vector2i (Interact/SlotN markers)
var interact: Array = []     # {scene, x, z, yaw, name}
var rivals: Array = []       # Vector2i
var props: Array = []        # {scene, x, z, yaw, scale, name}
var skipped: Array[String] = []   # root children not understood (reported, not written)


# --- Reading -------------------------------------------------------------------------------------------------------------

static func load_from(path: String) -> RefCounted:
	var packed := ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if packed == null:
		return null
	var root := packed.instantiate()
	var doc = new()
	doc._read(root)
	root.free()
	return doc


func _read(root: Node) -> void:
	root_name = String(root.name)
	for k in root.get_meta_list():
		meta_order.append(String(k))
		if k != &"hand_edited" and k != &"road":
			meta[String(k)] = root.get_meta(k)
	for v: Vector2 in root.get_meta("road", PackedVector2Array()):
		road[Vector2i(v)] = true
	var grid := root.get_node_or_null("Tiles") as GridMap
	if grid != null:
		for c: Vector3i in grid.get_used_cells():
			if c.y == 0:
				tiles[Vector2i(c.x, c.z)] = grid.get_cell_item(c)
			elif c.y == 1:
				decks[Vector2i(c.x, c.z)] = grid.get_cell_item(c)
	_fit_size()
	player = _cells(root.get_node_or_null("PlayerStarts"))
	var ls := root.get_node_or_null("Ladders")
	if ls != null:
		for n in ls.get_children():
			ladders.append({"name": String(n.name), "from": n.get_meta("from"), "to": n.get_meta("to")})
	var es := root.get_node_or_null("EnemyStarts")
	if es != null:
		for m in es.get_children():
			enemy.append({"cell": _cell(m), "group": String(m.get_meta("group", ""))})
	exits = _named_cells(root.get_node_or_null("Exits"))
	entries = _named_cells(root.get_node_or_null("Entries"))
	rivals = _cells(root.get_node_or_null("RivalSpots"))
	var inter := root.get_node_or_null("Interact")
	if inter != null:
		for n in inter.get_children():
			if n is Marker3D:
				slots.append(_cell(n))
			elif n is Node3D and not n.scene_file_path.is_empty():
				interact.append(_placed(n))
	for n in root.get_children():
		if GROUPS.has(String(n.name)):
			continue
		if n is Node3D and not n.scene_file_path.is_empty():
			props.append(_placed(n))
		else:
			skipped.append(String(n.name))


func _fit_size() -> void:
	size = Vector2i.ZERO
	for c: Vector2i in tiles:
		size = Vector2i(maxi(size.x, c.x + 1), maxi(size.y, c.y + 1))


static func _cell(n: Node) -> Vector2i:
	var p := (n as Node3D).position
	return Vector2i(roundi(p.x), roundi(p.z))


static func _cells(group: Node) -> Array:
	var out: Array = []
	if group != null:
		for m in group.get_children():
			if m is Marker3D:
				out.append(_cell(m))
	return out


static func _named_cells(group: Node) -> Dictionary:
	var out := {}
	if group != null:
		for g in group.get_children():
			out[String(g.name)] = _cells(g)
	return out


static func _placed(n: Node3D) -> Dictionary:
	var b := n.transform.basis
	return {"scene": n.scene_file_path, "x": n.position.x, "z": n.position.z, "yaw": atan2(-b.x.z, b.x.x), "scale": b.x.length(), "name": String(n.name)}


# --- Queries -------------------------------------------------------------------------------------------------------------

func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < size.x and c.y < size.y


## Standing level of a cell, as make_scenes.py Scene.level: a wall counts as 2, a hole as 0. A tile above the wall's item id
## is one level lower than its id (heights 4 and up); read as the id, everything on it was saved half a tile too high.
func level(c: Vector2i) -> int:
	var v := int(tiles.get(c, 0))
	return 2 if v == WALL else v - 1 if v > WALL else v


static func item_of(lv: int) -> int:
	return lv if lv < WALL else lv + 1


## The surface painted on `c`, or "" for the region's own ground.
func surface(c: Vector2i) -> String:
	for id in SURFACES:
		if (meta.get("surface_" + id, PackedVector2Array()) as PackedVector2Array).has(Vector2(c)):
			return id
	return ""


## Paints `id` on `c`; "" clears it. The arrays are replaced, never changed in place, so undo snapshots keep theirs.
func paint_surface(c: Vector2i, id: String) -> void:
	for other in SURFACES:
		var key := "surface_" + other
		var cells: PackedVector2Array = (meta.get(key, PackedVector2Array()) as PackedVector2Array).duplicate()
		var at := cells.find(Vector2(c))
		if other == id and at < 0:
			cells.append(Vector2(c))
		elif other != id and at >= 0:
			cells.remove_at(at)
		else:
			continue
		if cells.is_empty():
			meta.erase(key)
		else:
			meta[key] = cells


func prop_cell(p: Dictionary) -> Vector2i:
	return Vector2i(roundi(float(p["x"])), roundi(float(p["z"])))


## Indices of the props whose footprint covers `c`, topmost (last placed) first.
func props_at(c: Vector2i) -> Array[int]:
	const PropInfo = preload("res://scripts/tools/scene_editor/prop_info.gd")
	var out: Array[int] = []
	for i in range(props.size() - 1, -1, -1):
		var p: Dictionary = props[i]
		if PropInfo.cells_of(p["scene"], prop_cell(p), float(p["yaw"])).has(c):
			out.append(i)
	return out


# --- Undo ------------------------------------------------------------------------------------------------------------------

func snapshot() -> Dictionary:
	return {"meta": meta.duplicate(true), "size": size, "tiles": tiles.duplicate(), "decks": decks.duplicate(), "road": road.duplicate(), "player": player.duplicate(),
			"enemy": enemy.duplicate(true), "exits": exits.duplicate(true), "entries": entries.duplicate(true), "slots": slots.duplicate(),
			"interact": interact.duplicate(true), "rivals": rivals.duplicate(), "props": props.duplicate(true)}


func restore(s: Dictionary) -> void:
	meta = s["meta"].duplicate(true)
	size = s["size"]
	tiles = s["tiles"].duplicate()
	decks = s["decks"].duplicate()
	road = s["road"].duplicate()
	player = s["player"].duplicate()
	enemy = s["enemy"].duplicate(true)
	exits = s["exits"].duplicate(true)
	entries = s["entries"].duplicate(true)
	slots = s["slots"].duplicate()
	interact = s["interact"].duplicate(true)
	rivals = s["rivals"].duplicate()
	props = s["props"].duplicate(true)


# --- New -------------------------------------------------------------------------------------------------------------------

## A blank scene: level ground at `base`, a frame `rim` tiles wide raised two levels, exits on the middle of each open side.
## Rooms (kind "room") get the three exit slots per side the room format has (1/4, 1/2, 3/4, numbered clockwise), with entries
## two cells in; a road square ("path") one exit per side, named N0 / E0 / S0 / W0.
static func blank(w: int, d: int, region: String, kind: String, theme_name: String, base := 1) -> RefCounted:
	var doc = new()
	doc.root_name = theme_name.capitalize().replace(" ", "")
	doc.meta = {"location_kind": kind, "shape": "room" if kind == "room" else "cross", "modifier": "none", "region": region,
			"theme": theme_name, "title": theme_name.capitalize(), "mood": "noon"}
	doc.size = Vector2i(w, d)
	for z in d:
		for x in w:
			doc.tiles[Vector2i(x, z)] = base
	var sides := {"N": [Vector2i(1, 0), Vector2i(0, 0), Vector2i(0, 1)], "E": [Vector2i(0, 1), Vector2i(w - 1, 0), Vector2i(-1, 0)],
			"S": [Vector2i(-1, 0), Vector2i(w - 1, d - 1), Vector2i(0, -1)], "W": [Vector2i(0, -1), Vector2i(0, d - 1), Vector2i(1, 0)]}
	for side: String in sides:
		var along: Vector2i = sides[side][0]
		var corner: Vector2i = sides[side][1]
		var inward: Vector2i = sides[side][2]
		var span := w if side == "N" or side == "S" else d
		var picks := [[1, span / 4], [2, span / 2], [3, span * 3 / 4]] if kind == "room" else [[0, span / 2]]
		for pick in picks:
			var name := "%s%d" % [side, pick[0]]
			var mid: Vector2i = corner + along * int(pick[1])
			var strip: Array = []
			var into: Array = []
			for k in range(-1, 2):
				strip.append(mid + along * k)
				into.append(mid + along * k + inward * 2)
			doc.exits[name] = strip
			doc.entries[name] = into
	# MapLoader needs a party's worth of player starts: a row south of the middle, for the owner to move.
	# And enemy starts: MapLoader needs some for the roster. A row north of the middle, group "camp".
	for k in range(-2, 3):
		doc.player.append(Vector2i(w / 2 + k, d / 2 + 3))
	for k in range(-3, 3):
		doc.enemy.append({"cell": Vector2i(w / 2 + k, d / 2 - 3), "group": "camp"})
	return doc


# --- Writing ---------------------------------------------------------------------------------------------------------------

## Writes the scene as text. `hand_edited` true marks it as the owner's: tools/make_scenes.py never overwrites it.
func save(path: String, hand_edited := true) -> Error:
	var ext := {LIB: ["MeshLibrary", "1_lib"]}
	var body: PackedStringArray = []
	body.append('[node name="%s" type="Node3D"]' % root_name)
	var road_cells := road.keys()
	road_cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var flat: PackedStringArray = []
	for c: Vector2i in road_cells:
		flat.append("%d, %d" % [c.x, c.y])
	# The file's own order when it was read (a round trip changes no line), else META_ORDER; keys new since then go before road.
	var order: Array[String] = meta_order.duplicate()
	if order.is_empty():
		order.assign(META_ORDER)
		order.append_array(["hand_edited", "road"])
	for k: String in META_ORDER + meta.keys():
		if not order.has(k):
			order.insert(order.find("road") if order.has("road") else order.size(), k)
	if not order.has("hand_edited"):
		order.insert(order.find("road") if order.has("road") else order.size(), "hand_edited")
	if not order.has("road"):
		order.append("road")
	for k: String in order:
		if k == "hand_edited":
			body.append("metadata/hand_edited = %s" % ("true" if hand_edited else "false"))
		elif k == "road":
			body.append("metadata/road = PackedVector2Array(%s)" % ", ".join(flat))
		elif meta.has(k):
			body.append("metadata/%s = %s" % [k, var_to_str(meta[k])])
	body.append("")
	var cells: PackedStringArray = []
	for z in size.y:
		for x in size.x:
			var c := Vector2i(x, z)
			if tiles.has(c):
				cells.append("%d, %d, %d" % [x, z, int(tiles[c])])
	for c: Vector2i in decks:   # layer y = 1: the first int of a GridMap cell is x | y << 16
		cells.append("%d, %d, %d" % [c.x + 65536, c.y, int(decks[c])])
	body.append('[node name="Tiles" type="GridMap" parent="."]')
	body.append('mesh_library = ExtResource("1_lib")')
	body.append("cell_size = Vector3(1, 1, 1)\ncell_center_x = false\ncell_center_y = false\ncell_center_z = false")
	body.append('data = {\n"cells": PackedInt32Array(%s)\n}' % ", ".join(cells))
	body.append("")
	if not ladders.is_empty():
		body.append('[node name="Ladders" type="Node3D" parent="."]')
		for l: Dictionary in ladders:
			body.append('[node name="%s" type="Node3D" parent="Ladders"]' % l["name"])
			body.append("metadata/from = %s\nmetadata/to = %s" % [var_to_str(l["from"]), var_to_str(l["to"])])
	_group(body, "PlayerStarts", ".", _named(player, "P", 1), [])
	var groups: Array = []
	for e: Dictionary in enemy:
		groups.append({"group": e["group"]})
	_group(body, "EnemyStarts", ".", _named(enemy.map(func(e: Dictionary) -> Vector2i: return e["cell"]), "E", 1), groups)
	for set_name in ["Exits", "Entries"]:
		var set_cells: Dictionary = exits if set_name == "Exits" else entries
		body.append('[node name="%s" type="Node3D" parent="."]' % set_name)
		var names := set_cells.keys()
		names.sort()
		for n: String in names:
			_group(body, n, set_name, _named(set_cells[n], "C", 0), [])
	body.append('[node name="Deploy" type="Node3D" parent="."]')
	body.append('[node name="Interact" type="Node3D" parent="."]')
	for i in slots.size():
		body.append('[node name="Slot%d" type="Marker3D" parent="Interact"]' % i)
		body.append("transform = %s" % _marker_xform(slots[i]))
	var used := {}
	for p: Dictionary in interact:
		body.append('[node name="%s" parent="Interact" instance=ExtResource("%s")]' % [_unique(used, p), _ext_id(ext, p["scene"])])
		body.append("transform = %s" % _prop_xform(p))
	_group(body, "RivalSpots", ".", _named(rivals, "R", 1), [])
	used = {}
	for n in GROUPS:
		used[n] = true
	for p: Dictionary in props:
		body.append('[node name="%s" parent="." instance=ExtResource("%s")]' % [_unique(used, p), _ext_id(ext, p["scene"])])
		body.append("transform = %s" % _prop_xform(p))
	var head: PackedStringArray = ["[gd_scene load_steps=%d format=3]" % (ext.size() + 1)]
	for res: String in ext:
		head.append('[ext_resource type="%s" path="%s" id="%s"]' % [ext[res][0], res, ext[res][1]])
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string("\n".join(head) + "\n" + "\n".join(body) + "\n")
	f.close()
	return OK


static func _ext_id(ext: Dictionary, res: String) -> String:
	if not ext.has(res):
		ext[res] = ["PackedScene", "%d_s" % (ext.size() + 1)]
	return ext[res][1]


static func _named(cells: Array, prefix: String, first: int) -> Array:
	var out: Array = []
	for i in cells.size():
		out.append(["%s%d" % [prefix, i + first], cells[i]])
	return out


func _group(body: PackedStringArray, name: String, parent: String, markers: Array, metas: Array) -> void:
	body.append('[node name="%s" type="Node3D" parent="%s"]' % [name, parent])
	var under := name if parent == "." else parent + "/" + name
	for i in markers.size():
		body.append('[node name="%s" type="Marker3D" parent="%s"]' % [markers[i][0], under])
		body.append("transform = %s" % _marker_xform(markers[i][1]))
		if i < metas.size():
			for k: String in metas[i]:
				body.append("metadata/%s = %s" % [k, var_to_str(metas[i][k])])


func _marker_xform(c: Vector2i) -> String:
	return "Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %d, %s, %d)" % [c.x, _py_float(level(c) * STEP), c.y]


func _prop_xform(p: Dictionary) -> String:
	var c := prop_cell(p)
	var b := Basis(Vector3.UP, float(p["yaw"])).scaled(Vector3.ONE * float(p.get("scale", 1.0)))
	# The basis in Godot's own text order, each entry rounded: quarter turns come out as exact 0 / 1 / -1, as make_scenes.py writes them.
	var text := var_to_str(Transform3D(b, Vector3.ZERO))
	var nums: Array[String] = []
	for v in text.substr(text.find("(") + 1).trim_suffix(")").split(",").slice(0, 9):
		nums.append(_num(snappedf(v.strip_edges().to_float(), 0.00001)))
	nums.append(_num(snappedf(float(p["x"]), 0.001)))
	nums.append(_py_float(level(c) * STEP))
	nums.append(_num(snappedf(float(p["z"]), 0.001)))
	return "Transform3D(%s)" % ", ".join(nums)


## 1 not 1.0, 0 not -0: the way make_scenes.py writes cells and basis entries.
static func _num(v: float) -> String:
	if is_equal_approx(v, roundf(v)):
		return "%d" % roundi(v)
	return String.num(v, 5)


## Heights the way Python's repr writes a float (0.0, 0.5, 1.0), as make_scenes.py does.
static func _py_float(v: float) -> String:
	return "%.1f" % v if is_equal_approx(v, roundf(v)) else String.num(v, 5)


## A node name unique among its siblings: the prop's own, or its model's name with a number.
static func _unique(used: Dictionary, p: Dictionary) -> String:
	var name := String(p.get("name", ""))
	if name.is_empty() or used.has(name):
		var base := String(p["scene"]).get_file().get_basename().trim_prefix("syn_").to_pascal_case()
		var k := used.size()
		name = "%s%d" % [base, k]
		while used.has(name):
			k += 1
			name = "%s%d" % [base, k]
		p["name"] = name
	used[name] = true
	return name
