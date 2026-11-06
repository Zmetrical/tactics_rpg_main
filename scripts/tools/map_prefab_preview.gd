extends Node3D
## Debug browser for the overview map's voxel prefabs (data/world/prefabs/*.txt, scripts/world/overworld_prefab.gd): next / previous, and a
## search over name, tab, group and role. Same layout as the exploration previews (explore_prop_preview.gd): a tab per use, an accordion per group.
##  - Sites: the story and scattered kinds of data/world/overworld_prefab.gd KINDS (village, shrine, fortress, start, battle, elite, scenery);
##  - Set pieces: the one-prefab node kinds of KINDS (elite_pass, battle_rotunda...);
##  - Castle: data/world/overworld_castle_cfg.gd PREFAB_KINDS (summit keep, wards) and PREFAB_FALLBACK;
##  - Not placed: a file nothing above names.
## A prefab shows all its distinct variants (4 turns x mirror, repeats dropped) side by side, each tagged with its variant and door side.
## Markers (F hides them): pale plate = footprint, red post = pivot cell, green block = the cell in front of the door.
## Run scenes/run/map_prefab_preview.tscn (F6). `MAP_PREFAB=<name>` (file name without .txt) opens that prefab first. Writes nothing.
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Cfg = preload("res://data/world/overworld_prefab.gd")
const CastleCfg = preload("res://data/world/overworld_castle_cfg.gd")
const Voxel = preload("res://data/world/overworld_voxel.gd")
const PrefabScript = preload("res://scripts/world/overworld_prefab.gd")

const MOVE_SPEED := 14.0   # WASD, tiles per second
const INDENT := 12
const TAB_COLUMNS := 2
const COLUMNS := 4         # variants per row
const GAP_VOX := 4         # empty voxels between two variants
const MARGIN := 2          # lawn tiles around the variants
const MIN_LAWN := 9
const TABS: Array[String] = ["Sites", "Set pieces", "Castle", "Not placed"]
## Accordion titles for the Sites kinds, in list order.
const SITE_GROUPS := {"village": "Villages", "shrine": "Shrines", "fortress": "Fortresses", "start": "Start camps", "battle": "Battle camps",
		"elite": "Elite camps", "scenery": "Ruins (scattered)"}
const PLATE_COLOR := Color(1.0, 1.0, 1.0, 0.35)
const PIVOT_COLOR := Color("d03030")
const ENTRANCE_COLOR := Color("30b050")

## Face order = OverworldVoxel.FACE_SHADE: +Y, -Y, +X, -X, +Z, -Z. Corners of the unit cube per face, normal step per face.
const FACE_DIRS: Array[Vector3i] = [Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
const FACE_CORNERS: Array = [
	[Vector3(0, 1, 0), Vector3(0, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, 0)],
	[Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1)],
	[Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(1, 1, 1), Vector3(1, 0, 1)],
	[Vector3(0, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 1), Vector3(0, 1, 0)],
	[Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 1, 1), Vector3(0, 1, 1)],
	[Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(1, 0, 0)],
]

@export var start_prefab := ""

@onready var search: LineEdit = $UI/Root/ListPanel/Box/Search
@onready var count_label: Label = $UI/Root/ListPanel/Box/Count
@onready var scroll: ScrollContainer = $UI/Root/ListPanel/Box/Scroll
@onready var list: VBoxContainer = $UI/Root/ListPanel/Box/Scroll/List
@onready var info: Label = $UI/Root/Bar/Row/Info
@onready var markers_button: Button = $UI/Root/Bar/Row/Markers

var prefabs := {}                     # name -> OverworldPrefab
var entries: Array[Dictionary] = []   # {name, tab, group, role, words, leaf, button}
var shown: Array[int] = []            # entries matching the search in the tab showing, in list order
var current := -1
var tab_cat := ""
var tab_buttons := {}
var leaves: Array[Dictionary] = []
var leaf_at := {}
var searching := false
var stage: Stage3D = null
var markers: Array[Node3D] = []
var markers_on := true


## Mesh of one prefab: hidden faces culled, flat vertex colours (OverworldVoxel.COLORS x FACE_SHADE), local origin = the pivot cell's lower
## corner on the footprint floor (layer 0), +x east, +z south. Empty mesh (no surface) for an empty prefab.
static func build_mesh(p) -> ArrayMesh:
	var verts := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var s: float = Voxel.VOXEL_SIZE
	for yi in p.height:
		var layer: int = p.y_min + yi
		for z in p.depth:
			for x in p.width:
				var m: int = p.at(x, layer, z)
				if m == 0:
					continue
				var base: Color = Voxel.COLORS[m]
				for f in 6:
					var d: Vector3i = FACE_DIRS[f]
					if p.at(x + d.x, layer + d.y, z + d.z) != 0:
						continue
					var shade: float = Voxel.FACE_SHADE[f]
					var c := Color(base.r * shade, base.g * shade, base.b * shade, 1.0)
					var o := verts.size()
					for corner: Vector3 in FACE_CORNERS[f]:
						verts.append(Vector3(x - p.pivot.x + corner.x, layer + corner.y, z - p.pivot.y + corner.z) * s)
						cols.append(c)
					idx.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _ready() -> void:
	_style_search()
	$UI/Root/Bar/Row/Prev.pressed.connect(_step.bind(-1))
	$UI/Root/Bar/Row/Next.pressed.connect(_step.bind(1))
	markers_button.toggled.connect(_set_markers)
	markers_button.set_pressed_no_signal(markers_on)
	search.text_changed.connect(_filter)
	search.text_submitted.connect(_on_search_submitted)
	search.gui_input.connect(_on_search_input)
	prefabs = PrefabScript.load_dir()
	_sort_entries()
	for i in entries.size():
		_add_button(i)
	tab_cat = TABS[0]
	_build_tabs()
	_filter("")
	var first := OS.get_environment("MAP_PREFAB")
	if first.is_empty():
		first = start_prefab
	var at := entries.find_custom(func(e: Dictionary) -> bool: return e["name"] == first)
	if not entries.is_empty():
		if at < 0:
			at = shown[0] if not shown.is_empty() else 0
		show_prefab(at)


func _process(delta: float) -> void:
	if stage == null or search.has_focus():
		return
	var move := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
			float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S)))
	if move == Vector2.ZERO:
		return
	var rig := stage.get_node("CameraRig") as Node3D
	var right := rig.global_basis.x
	var forward := Vector3(rig.global_basis.z.x, 0.0, rig.global_basis.z.z).normalized() * -1.0
	rig.position += (right * move.x + forward * move.y) * MOVE_SPEED * delta


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		search.release_focus()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT:
				_step(-1)
			KEY_RIGHT:
				_step(1)
			KEY_F:
				markers_button.button_pressed = not markers_button.button_pressed
			KEY_SLASH:
				search.grab_focus()
				search.edit()
				get_viewport().set_input_as_handled()


func _on_search_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		search.release_focus()
		search.accept_event()


func _on_search_submitted(_text: String) -> void:
	search.release_focus()
	if not shown.is_empty():
		show_prefab(shown[0])


## One entry per prefab file, placed by what names it: Cfg.KINDS, then CastleCfg.PREFAB_KINDS / PREFAB_FALLBACK, else Not placed.
## Entries come in list order (tab, then the order their group was first named, then name), so next / previous read like the list.
func _sort_entries() -> void:
	var role := {}   # name -> [tab, group, role]
	for kind: String in Cfg.KINDS:
		var names: Array = Cfg.KINDS[kind]
		for n: String in names:
			if role.has(n):
				continue
			if SITE_GROUPS.has(kind):
				role[n] = [TABS[0], SITE_GROUPS[kind], kind]
			else:
				role[n] = [TABS[1], "Elite nodes" if kind.begins_with("elite") else "Battle nodes", kind.to_upper()]
	for ward: String in CastleCfg.PREFAB_KINDS:
		for n: String in CastleCfg.PREFAB_KINDS[ward]:
			if not role.has(n):
				role[n] = [TABS[2], "Summit keep" if ward == "SUMMIT" else "Wards", ward]
	for n: String in CastleCfg.PREFAB_FALLBACK:
		if not role.has(n):
			role[n] = [TABS[2], "Fallback pieces", "ward fallback"]
	var group_order := {}
	for n: String in role:
		var key := "%s/%s" % [role[n][0], role[n][1]]
		if not group_order.has(key):
			group_order[key] = group_order.size()
	for n: String in prefabs:
		var r: Array = role.get(n, [TABS[3], "Not placed", "unused"])
		entries.append({"name": n, "tab": r[0], "group": r[1], "role": r[2],
				"words": ("%s %s %s %s" % [n, r[0], r[1], r[2]]).to_lower()})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ta := TABS.find(a["tab"])
		var tb := TABS.find(b["tab"])
		if ta != tb:
			return ta < tb
		var ga := int(group_order.get("%s/%s" % [a["tab"], a["group"]], 999))
		var gb := int(group_order.get("%s/%s" % [b["tab"], b["group"]], 999))
		return ga < gb if ga != gb else String(a["name"]) < String(b["name"]))


func _add_button(i: int) -> void:
	var e := entries[i]
	var b := Button.new()
	b.text = String(e["name"])
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tooltip_text = "%s/%s.%s\n%s" % [Cfg.DIR, e["name"], Cfg.EXT, e["role"]]
	b.set_meta("entry", i)
	b.pressed.connect(show_prefab.bind(i))
	var l := _leaf_index(String(e["tab"]), String(e["group"]))
	(leaves[l]["body"] as Control).add_child(b)
	e["leaf"] = l
	e["button"] = b


## The theme has no LineEdit look: it borrows the theme's inner panel and ink.
func _style_search() -> void:
	var box := search.get_theme_stylebox(&"panel", &"InnerPanel")
	search.add_theme_stylebox_override(&"normal", box)
	search.add_theme_stylebox_override(&"read_only", box)
	search.add_theme_stylebox_override(&"focus", search.get_theme_stylebox(&"focus", &"Button"))
	var ink := search.get_theme_color(&"font_color", &"Label")
	search.add_theme_color_override(&"font_color", ink)
	search.add_theme_color_override(&"caret_color", ink)
	search.add_theme_color_override(&"font_placeholder_color", Color(ink, 0.5))


## All the words must appear in the name, tab, group or role ("ruin tower", "battle_rotunda", "summit").
func _filter(text: String) -> void:
	var words := text.to_lower().split(" ", false)
	searching = not words.is_empty()
	shown.clear()
	var leaf_hits := {}
	var tab_hits := {}
	for i in entries.size():
		var ok := true
		for w in words:
			if not String(entries[i]["words"]).contains(w):
				ok = false
				break
		var in_tab: bool = entries[i]["tab"] == tab_cat
		(entries[i]["button"] as Button).visible = ok and in_tab
		if ok:
			tab_hits[entries[i]["tab"]] = int(tab_hits.get(entries[i]["tab"], 0)) + 1
			if in_tab:
				shown.append(i)
				var l := int(entries[i]["leaf"])
				leaf_hits[l] = int(leaf_hits.get(l, 0)) + 1
	for l in leaves.size():
		leaves[l]["count"] = int(leaf_hits.get(l, 0))
		leaves[l]["note"] = "(%d)" % int(leaves[l]["count"])
		_draw_section(leaves[l])
	for tab: String in tab_buttons:
		(tab_buttons[tab] as Button).text = "%s (%d)" % [tab, int(tab_hits.get(tab, 0))]
	_update_count()


## Equal-width tab buttons under the search; a tab with no prefab is left out.
func _build_tabs() -> void:
	var grid := GridContainer.new()
	grid.columns = TAB_COLUMNS
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	var box := search.get_parent()
	box.add_child(grid)
	box.move_child(grid, search.get_index() + 1)
	var group := ButtonGroup.new()
	for tab in TABS:
		if entries.find_custom(func(e: Dictionary) -> bool: return e["tab"] == tab) < 0:
			continue
		var tb := Button.new()
		tb.text = tab
		tb.toggle_mode = true
		tb.button_group = group
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tb.button_pressed = tab == tab_cat
		tb.pressed.connect(_set_tab.bind(tab))
		grid.add_child(tb)
		tab_buttons[tab] = tb


func _set_tab(tab: String) -> void:
	tab_cat = tab
	(tab_buttons[tab] as Button).set_pressed_no_signal(true)
	_filter(search.text)


func _leaf_index(tab: String, group: String) -> int:
	var key := tab + "/" + group
	if not leaf_at.has(key):
		var sec := _section(list, group, true, INDENT)
		sec["tab"] = tab
		leaf_at[key] = leaves.size()
		leaves.append(sec)
	return int(leaf_at[key])


## One accordion section: a header that shows or hides its prefabs. {title, open, count, note, head, wrap, body}.
func _section(parent: Control, title: String, open: bool, indent := 0) -> Dictionary:
	var sec := {"title": title, "open": open, "count": -1, "note": ""}
	var head := Button.new()
	head.focus_mode = Control.FOCUS_NONE
	head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.pressed.connect(func() -> void: _set_open(sec, not sec["open"]))
	parent.add_child(head)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wrap: Control = body
	if indent > 0:
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", indent)
		margin.add_child(body)
		wrap = margin
	parent.add_child(wrap)
	sec["head"] = head
	sec["wrap"] = wrap
	sec["body"] = body
	_draw_section(sec)
	return sec


func _set_open(sec: Dictionary, on: bool) -> void:
	sec["open"] = on
	_draw_section(sec)


## A section with no matches is hidden. While a search is typed, a section with a match stands open whatever its header says.
func _draw_section(sec: Dictionary) -> void:
	var live := int(sec["count"]) != 0
	var is_open := live and (bool(sec["open"]) or searching)
	var note := String(sec["note"])
	var head := sec["head"] as Button
	head.text = "%s %s%s" % ["[-]" if is_open else "[+]", sec["title"], "  " + note if note != "" else ""]
	head.visible = live
	(sec["wrap"] as Control).visible = is_open


func _update_count() -> void:
	var at := shown.find(current)
	count_label.text = "%d / %d" % [at + 1, shown.size()] if at >= 0 else "%d found" % shown.size()


func _step(by: int) -> void:
	if shown.is_empty():
		return
	var at := shown.find(current)
	if at < 0:
		show_prefab(shown[0])
	else:
		show_prefab(shown[posmod(at + by, shown.size())])


func _set_markers(on: bool) -> void:
	markers_on = on
	for m in markers:
		m.visible = on


func show_prefab(i: int) -> void:
	if current >= 0:
		(entries[current]["button"] as Button).set_pressed_no_signal(false)
	current = i
	var e := entries[i]
	if e["tab"] != tab_cat:
		_set_tab(e["tab"])   # a prefab named by MAP_PREFAB can be on another tab
	var b := e["button"] as Button
	b.set_pressed_no_signal(true)
	_set_open(leaves[int(e["leaf"])], true)
	scroll.ensure_control_visible.call_deferred(b)
	_update_count()
	_build(e)


@warning_ignore("integer_division")
## A fresh stage per prefab: a flat lawn sized to the variant grid, every distinct variant on it with its markers and tag.
func _build(e: Dictionary) -> void:
	if stage != null:
		stage.free()
	markers.clear()
	var p = prefabs[e["name"]]
	var s: float = Voxel.VOXEL_SIZE
	var variants: Array = p.unique_variants()
	var cell := maxi(p.width, p.depth) + GAP_VOX   # voxels per grid slot: a turned variant swaps width and depth
	var cols := mini(COLUMNS, variants.size())
	var rows := ceili(variants.size() / float(cols))
	var span := Vector2(cols * cell * s, rows * cell * s)
	var size := Vector2i(maxi(ceili(span.x) + MARGIN * 2, MIN_LAWN), maxi(ceili(span.y) + MARGIN * 2, MIN_LAWN))
	var grid := Grid.new()
	for y in size.y:
		for x in size.x:
			grid.set_tile(Vector2i(x, y), 0)
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	stage.build_map(grid, size)
	var centre := Vector3((size.x - 1) * 0.5, 0.0, (size.y - 1) * 0.5)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in variants.size():
		var v = variants[k]
		var holder := Node3D.new()
		# Slot centre, then back by half the footprint so the variant sits in the middle of its slot.
		var slot := Vector3((k % cols - (cols - 1) * 0.5) * cell * s, 0.0, (k / cols - (rows - 1) * 0.5) * cell * s)
		holder.position = centre + slot + Vector3((v.pivot.x - v.width * 0.5) * s, 0.0, (v.pivot.y - v.depth * 0.5) * s)
		stage.add_child(holder)
		var mi := MeshInstance3D.new()
		mi.mesh = build_mesh(v)
		mi.material_override = mat
		holder.add_child(mi)
		_add_markers(holder, v, s)
		var tag := Label3D.new()
		tag.text = v.variant_tag if v.entrance == PrefabScript.NONE else "%s  door %s" % [v.variant_tag, v.entrance_name()]
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.font_size = 48
		tag.pixel_size = 0.01
		tag.position = Vector3((v.width * 0.5 - v.pivot.x) * s, 0.15, (v.depth - v.pivot.y) * s + 0.6)
		holder.add_child(tag)
	info.text = "%s   |   %s   |   %d x %d voxels, %d tall, %d voxels   |   %d variant%s   |   door %s" % [
		e["name"], e["role"], p.width, p.depth, p.height, p.solid_count(), variants.size(), "" if variants.size() == 1 else "s",
		p.entrance_name()]


func _add_markers(holder: Node3D, v, s: float) -> void:
	var m := Node3D.new()
	m.visible = markers_on
	holder.add_child(m)
	markers.append(m)
	# Footprint plate just over the lawn, pivot cell = local origin.
	var plate := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(v.width * s, s * 0.2, v.depth * s)
	plate.mesh = pm
	plate.material_override = _flat(PLATE_COLOR)
	plate.position = Vector3((v.width * 0.5 - v.pivot.x) * s, s * 0.1, (v.depth * 0.5 - v.pivot.y) * s)
	m.add_child(plate)
	var post := MeshInstance3D.new()
	var qm := BoxMesh.new()
	qm.size = Vector3(s * 0.4, s * (v.height + 3), s * 0.4)
	post.mesh = qm
	post.material_override = _flat(PIVOT_COLOR)
	post.position = Vector3(s * 0.5, s * (v.height + 3) * 0.5, s * 0.5)
	m.add_child(post)
	if v.entrance != PrefabScript.NONE:
		var dir: Vector2i = v.entrance_dir()
		var door := MeshInstance3D.new()
		var dm := BoxMesh.new()
		dm.size = Vector3(s, s * 0.5, s)
		door.mesh = dm
		door.material_override = _flat(ENTRANCE_COLOR)
		door.position = Vector3((v.door.x - v.pivot.x + 0.5 + dir.x) * s, s * 0.25, (v.door.y - v.pivot.y + 0.5 + dir.y) * s)
		m.add_child(door)


func _flat(c: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = c
	if c.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat
