extends Node3D
## Debug browser for the exploration props (scenes/explore/props/), one family at a time: bush_01..06 stand side by side, each tagged
## with its name. Next / previous, and a search over name, group, kind and model.
## Same layout as the scene preview (explore_scene_preview.gd): a tab per kind of prop and, inside a tab, an accordion per group.
##  - Scenery: one Synty model per scene (synty_prop.gd with `model`);
##  - Kits: assemblies of several models (synty_prop.gd with `pieces`: castle walls, gates, keeps);
##  - Interactables: interactable.gd (chest, gate, trader...);
##  - Map kit: the redesigned maps' structures (art/kit/props/map/*.gltf), not yet props of any scene; no footprint tint.
## The props stand on a flat lawn of the game's stage (same light and look), with their footprint cells tinted by kind
## (red = SOLID, amber = SEMI, none = DECOR). F hides the tint. K (or Kit) shows the art migration test kit where a family has one
## (scripts/tools/kit_props.gd); `EXPLORE_PROP_KIT=1` starts with it on.
## Run scenes/run/explore_prop_preview.tscn (F6). `EXPLORE_PROP=res://scenes/explore/props/...` opens that prop's family first. Writes nothing.
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const KitProps = preload("res://scripts/explore/kit_props.gd")

const ROOT := "res://scenes/explore/props"
const MOVE_SPEED := 14.0   # WASD, tiles per second
const INDENT := 12
const TAB_COLUMNS := 3
const MARGIN := 3          # lawn tiles around the props
const MIN_LAWN := 9
const FAMILY_GAP := 2      # tiles between two props of a family
const TABS: Array[String] = ["Scenery", "Kits", "Interactables", "Map kit"]
const SyntyProp = preload("res://scripts/explore/synty_prop.gd")
const MAP_ROOT := "res://art/kit/props/map"
const PRESETS := "res://data/explore/landscape_presets.json"
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const SURFACE_OF := {"g": "grass", "d": "dry", "s": "stone"}
## Map kit groups, one button each: the first group with a word found in the piece's name wins.
const MAP_GROUPS: Array = [
	["keep modules", ["m_"]],
	["walkable structures", ["s_"]],
	["bridges", ["plank_bridge", "bridge"]],
	["trees & rocks", ["pine", "boulder", "cypress"]],
	["water", ["waterfall", "stepping", "reeds", "bank"]],
	["village & timber", ["gatehouse", "house", "stilt", "fence"]],
	["towers", ["tower"]],
	["ruins & castle", [""]],
]
const KIND_NAMES: Array[String] = ["SOLID", "SEMI", "DECOR"]
const KIND_TINT: Array[Color] = [Color(0.9, 0.25, 0.2, 0.45), Color(0.95, 0.7, 0.2, 0.45), Color(0, 0, 0, 0)]
const TINT_LIFT := 0.04
## Scenery and kit groups: the first group with a word found in the prop's family name wins; anything else is "Village props".
const GROUPS: Array = [
	["Debris & ruins", ["burnt", "debris", "broken", "ruin", "siege_fallen", "wall_stump"]],
	["Trees & logs", ["tree", "pine", "log"]],
	["Plants", ["bush", "hedge", "grass", "flower", "reeds", "mushroom", "crop"]],
	["Rocks & cliffs", ["rock", "cliff", "pebbles", "stone_pile", "stone_stack"]],
	["Buildings", ["house", "hut", "windmill", "well", "waterwheel", "blacksmith", "shelter", "chapel", "church", "tavern", "stables", "outhouse", "great_hall"]],
	["Walls & castle", ["castle", "keep", "barbican", "bastion", "arcade", "tower", "wall", "gate", "arch", "fence"]],
	["Camp & war", ["tent", "banner", "ballista", "trebuchet", "catapult", "spike", "target", "weapon_rack", "battle", "cage", "camp", "firepit"]],
]
const OTHER_GROUP := "Village props"
const INTERACT_GROUPS := {
	"chest": "Loot", "pouch": "Loot", "cache": "Loot",
	"gate": "Locks & hidden roads", "rubble": "Locks & hidden roads", "ward": "Locks & hidden roads", "sealed_door": "Locks & hidden roads",
	"lift": "Locks & hidden roads", "cracked_wall": "Locks & hidden roads", "thick_bush": "Locks & hidden roads",
	"ledge": "Traps & ground", "plate": "Traps & ground",
	"trader": "People & signs", "recruiter": "People & signs", "quest_giver": "People & signs", "traveller": "People & signs",
	"shrine": "People & signs", "signpost": "People & signs",
}

@export_file("*.tscn") var start_prop := ""

@onready var search: LineEdit = $UI/Root/ListPanel/Box/Search
@onready var count_label: Label = $UI/Root/ListPanel/Box/Count
@onready var scroll: ScrollContainer = $UI/Root/ListPanel/Box/Scroll
@onready var list: VBoxContainer = $UI/Root/ListPanel/Box/Scroll/List
@onready var info: Label = $UI/Root/Bar/Row/Info
@onready var tint_button: Button = $UI/Root/Bar/Row/Tint

var entries: Array[Dictionary] = []   # one per prop scene: {path, label, family, kind, cells, height, model, tab, group, words}
var families: Array[Dictionary] = []  # one per list button: {name, tab, group, members (entries indices), words, leaf, button}
var shown: Array[int] = []            # families matching the search in the tab showing, in list order
var current := -1                     # the family showing
var tab_cat := ""
var tab_buttons := {}
var leaves: Array[Dictionary] = []
var leaf_at := {}
var searching := false
var stage: Stage3D = null
var tints: Array[Node3D] = []
var tint_on := true
var kit_on := false   # the art migration test kit (scripts/tools/kit_props.gd): K, or the Kit button


func _ready() -> void:
	_style_search()
	$UI/Root/Bar/Row/Prev.pressed.connect(_step.bind(-1))
	$UI/Root/Bar/Row/Next.pressed.connect(_step.bind(1))
	tint_button.toggled.connect(_set_tint)
	tint_button.set_pressed_no_signal(tint_on)
	kit_on = OS.get_environment("EXPLORE_PROP_KIT") == "1"
	var kit := Button.new()
	kit.name = "Kit"
	kit.text = "Kit"
	kit.toggle_mode = true
	kit.focus_mode = Control.FOCUS_NONE
	kit.set_pressed_no_signal(kit_on)
	kit.toggled.connect(_set_kit)
	tint_button.add_sibling(kit)
	search.text_changed.connect(_filter)
	search.text_submitted.connect(_on_search_submitted)
	search.gui_input.connect(_on_search_input)
	_scan()
	_scan_map_kit()
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["label"]) < String(b["label"]))
	_group_families()
	for f in families.size():
		_add_button(f)
	tab_cat = TABS[0]
	_build_tabs()
	_filter("")
	var first := OS.get_environment("EXPLORE_PROP")
	if first.is_empty():
		first = start_prop
	var e := entries.find_custom(func(x: Dictionary) -> bool: return x["path"] == first)
	var at := families.find_custom(func(f: Dictionary) -> bool: return (f["members"] as Array).has(e)) if e >= 0 else -1
	if not families.is_empty():
		if at < 0:
			at = shown[0] if not shown.is_empty() else 0
		show_family(at)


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
				tint_button.button_pressed = not tint_button.button_pressed
			KEY_K:
				($UI/Root/Bar/Row/Kit as Button).button_pressed = not kit_on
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
		show_family(shown[0])


## Every prop scene, read as text: instancing all of them would load every model.
func _scan() -> void:
	for file in DirAccess.get_files_at(ROOT):
		if not file.ends_with(".tscn"):
			continue
		var path := ROOT.path_join(file)
		var text := FileAccess.get_file_as_string(path)
		var label := file.trim_suffix(".tscn")
		var is_synty := text.contains("synty_prop.gd")
		var is_kit := is_synty and text.contains("\npieces = [")
		var tab := TABS[1] if is_kit else TABS[0] if is_synty else TABS[2]
		var family := _family(label.trim_prefix("syn_"))
		var group := String(INTERACT_GROUPS.get(label, "Other")) if tab == TABS[2] else _group_of(family)
		var kind := int(_field(text, "kind", "0"))
		var model := _field(text, "model", "").trim_prefix("\"").trim_suffix("\"")
		var footprint := _field(text, "footprint", "")
		var cells := maxi(footprint.count("Vector2i(") - 1, 1) if footprint != "" else 1   # minus the Array[Vector2i] type itself
		entries.append({"path": path, "label": label, "family": family, "kind": kind, "cells": cells,
				"height": _field(text, "height", "-"), "model": model.get_file(), "tab": tab, "group": group,
				"words": ("%s %s %s %s %s" % [label, group, tab, KIND_NAMES[clampi(kind, 0, 2)], model.get_file()]).to_lower()})


func _scan_map_kit() -> void:
	var presets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PRESETS))
	for preset: String in presets:
		entries.append({"path": PRESETS + "::" + preset, "label": preset, "family": "1 landscape presets", "kind": 2, "cells": 1,
				"height": "-", "model": preset, "tab": TABS[3], "group": "Map kit", "words": ("%s landscape presets map kit" % preset).to_lower(),
				"rows": presets[preset]})
	for file in ResourceLoader.list_directory(MAP_ROOT):
		if not file.ends_with(".gltf"):
			continue
		var label := file.trim_suffix(".gltf")
		var group: String = MAP_GROUPS.filter(func(g: Array) -> bool:
			return (g[1] as Array).any(func(w: String) -> bool: return w.is_empty() or (label.begins_with(w) if w.ends_with("_") else label.contains(w))))[0][0]
		entries.append({"path": MAP_ROOT.path_join(file), "label": label, "family": group, "kind": 2, "cells": 1,
				"height": "-", "model": file, "tab": TABS[3], "group": "Map kit", "words": ("%s %s map kit" % [label, group]).to_lower()})


## The landscape presets side by side, as ground the game draws it: terrain blocks with the picked auto tiles.
func _build_presets(fam: Dictionary) -> void:
	var grid := Grid.new()
	var road: Array[Vector2i] = []
	var tags := {}
	var x0 := 1
	var depth := 0
	for i: int in fam["members"]:
		var rows: Array = entries[i]["rows"]
		var width := 0
		for z in rows.size():
			var codes: PackedStringArray = String(rows[z]).split(" ", false)
			width = maxi(width, codes.size())
			for x in codes.size():
				var code := codes[x]
				if code == ".." or code[0] == "w":
					continue
				var c := Vector2i(x0 + x, 1 + z)
				grid.set_tile(c, int(code.substr(1)))
				if code[0] == "r":
					road.append(c)
				else:
					grid.surface[c] = SURFACE_OF[code[0]]
		tags[entries[i]["label"]] = Vector2(x0 + width * 0.5 - 0.5, rows.size() + 1.8)
		depth = maxi(depth, rows.size())
		x0 += width + FAMILY_GAP
	var size := Vector2i(x0, depth + 2)
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	stage.build_map(grid, size)
	var paint := GroundPaint.new()
	stage.add_child(paint)
	paint.paint(stage, grid, &"VILLAGE_BASIN", road, 1, "noon", size)
	for label: String in tags:
		var tag := Label3D.new()
		tag.text = label
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.font_size = 48
		tag.pixel_size = 0.01
		tag.position = Vector3(tags[label].x, 0.3, tags[label].y)
		stage.add_child(tag)
	info.text = "%s   |   %d presets (data/explore/landscape_presets.json)" % [fam["name"], tags.size()]


## A map kit model drawn as the game draws kit props: merged, crisp texels, and marked for the scenery outline.
func _map_piece(path: String) -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = KitProps.merged([[path, Transform3D.IDENTITY]])
	var drawn := Node3D.new()
	drawn.add_child(mi)
	var marker := SyntyProp.new()   # borrowed for its ink mark only; never enters the tree
	marker._model_root = drawn
	marker._mark_for_ink()
	marker.free()
	return drawn


## One family per (tab, family name), its members in name order; families in GROUPS order, then by name, so the list reads the same every run.
func _group_families() -> void:
	var at := {}
	for i in entries.size():
		var e := entries[i]
		var key := "%s/%s" % [e["tab"], e["family"]]
		if not at.has(key):
			at[key] = families.size()
			families.append({"name": e["family"], "tab": e["tab"], "group": e["group"], "members": [], "words": ""})
		var f := families[int(at[key])]
		(f["members"] as Array).append(i)
		f["words"] = "%s %s" % [f["words"], e["words"]]
	var order := {}
	for g in GROUPS.size():
		order[GROUPS[g][0]] = g
	families.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ga := int(order.get(a["group"], GROUPS.size()))
		var gb := int(order.get(b["group"], GROUPS.size()))
		return ga < gb if ga != gb else String(a["name"]) < String(b["name"]))


## "bush_03" -> "bush", "barrel_stack_02" -> "barrel_stack", "keep_long" -> "keep_long".
static func _family(name: String) -> String:
	var parts := name.split("_")
	if parts.size() > 1 and parts[-1].is_valid_int():
		parts.remove_at(parts.size() - 1)
	return "_".join(parts)


static func _group_of(family: String) -> String:
	for g: Array in GROUPS:
		for word: String in g[1]:
			if family.contains(word):
				return g[0]
	return OTHER_GROUP


## The value of a top-level `key = value` line of the scene's root node, or `fallback`.
static func _field(text: String, key: String, fallback: String) -> String:
	var tag := "\n%s = " % key
	var at := text.find(tag)
	if at < 0:
		return fallback
	at += tag.length()
	var end := text.find("\n", at)
	return text.substr(at, (end if end >= 0 else text.length()) - at)


func _add_button(f: int) -> void:
	var fam := families[f]
	var members: Array = fam["members"]
	var b := Button.new()
	b.text = String(fam["name"]) if members.size() == 1 else "%s  (%d)" % [fam["name"], members.size()]
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.tooltip_text = "\n".join(members.map(func(i: int) -> String: return String(entries[i]["path"])))
	b.set_meta("family", f)
	b.pressed.connect(show_family.bind(f))
	var l := _leaf_index(String(fam["tab"]), String(fam["group"]))
	(leaves[l]["body"] as Control).add_child(b)
	fam["leaf"] = l
	fam["button"] = b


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


## All the words must appear in a member's name, group, tab, kind or model file ("tree dead", "solid wall", "fbx_rock").
func _filter(text: String) -> void:
	var words := text.to_lower().split(" ", false)
	searching = not words.is_empty()
	shown.clear()
	var leaf_hits := {}
	var tab_hits := {}
	for f in families.size():
		var ok := true
		for w in words:
			if not String(families[f]["words"]).contains(w):
				ok = false
				break
		var in_tab: bool = families[f]["tab"] == tab_cat
		(families[f]["button"] as Button).visible = ok and in_tab
		if ok:
			tab_hits[families[f]["tab"]] = int(tab_hits.get(families[f]["tab"], 0)) + 1
			if in_tab:
				var l := int(families[f]["leaf"])
				leaf_hits[l] = int(leaf_hits.get(l, 0)) + 1
	# Next / previous follow the list as drawn: accordion by accordion.
	for l in leaves.size():
		if leaves[l]["tab"] != tab_cat:
			continue
		for b: Node in (leaves[l]["body"] as Control).get_children():
			if (b as Button).visible:
				shown.append(int(b.get_meta("family")))
	for l in leaves.size():
		leaves[l]["count"] = int(leaf_hits.get(l, 0))
		leaves[l]["note"] = "(%d)" % int(leaves[l]["count"])
		_draw_section(leaves[l])
	for tab: String in tab_buttons:
		(tab_buttons[tab] as Button).text = "%s (%d)" % [tab, int(tab_hits.get(tab, 0))]
	_update_count()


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


## One accordion section: a header that shows or hides its families. {title, open, count, note, head, wrap, body}.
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
		show_family(shown[0])
	else:
		show_family(shown[posmod(at + by, shown.size())])


## The test kit on or off: the family is drawn again, with kit models where a family has them.
func _set_kit(on: bool) -> void:
	kit_on = on
	if current >= 0:
		_build(families[current])


func _set_tint(on: bool) -> void:
	tint_on = on
	for t in tints:
		t.visible = on


func show_family(f: int) -> void:
	if current >= 0:
		(families[current]["button"] as Button).set_pressed_no_signal(false)
	current = f
	var fam := families[f]
	if fam["tab"] != tab_cat:
		_set_tab(fam["tab"])   # a prop named by EXPLORE_PROP can be on another tab
	var b := fam["button"] as Button
	b.set_pressed_no_signal(true)
	_set_open(leaves[int(fam["leaf"])], true)
	scroll.ensure_control_visible.call_deferred(b)
	_update_count()
	_build(fam)


@warning_ignore("integer_division")
## A fresh stage per family: a flat lawn sized to the props, in a row, each at its origin cell with its footprint tint and its name.
func _build(fam: Dictionary) -> void:
	if stage != null:
		stage.free()
	tints.clear()
	if entries[fam["members"][0]].has("rows"):
		_build_presets(fam)
		return
	var members: Array[Dictionary] = []
	for i: int in fam["members"]:
		members.append(entries[i])
	var nodes: Array[Node3D] = []
	var boxes: Array[Rect2i] = []   # footprint bounds per prop, in its own cells
	for m in members:
		var is_map: bool = m["tab"] == TABS[3]
		var packed := load(String(m["path"])) as PackedScene
		var n: Node3D = null
		if packed != null:
			n = _map_piece(String(m["path"])) if is_map else packed.instantiate() as Node3D
		if n == null:
			info.text = "%s: cannot load" % m["label"]
			push_error("explore prop preview: cannot load " + String(m["path"]))
			return
		nodes.append(n)
		if is_map:
			var size3 := (n.get_child(0) as MeshInstance3D).mesh.get_aabb().size
			var tiles := Vector2i(maxi(ceili(size3.x - 0.1), 1), maxi(ceili(size3.z - 0.1), 1))
			boxes.append(Rect2i(-(tiles - Vector2i.ONE) / 2, tiles))
			continue
		var lo := Vector2i.ZERO
		var hi := Vector2i.ZERO
		for c: Vector2i in n.get("footprint"):
			lo = lo.min(c)
			hi = hi.max(c)
		boxes.append(Rect2i(lo, hi - lo + Vector2i.ONE))
	var row_w := 0
	var row_d := 1
	for r in boxes:
		row_w += r.size.x
		row_d = maxi(row_d, r.size.y)
	row_w += FAMILY_GAP * (boxes.size() - 1)
	var size := Vector2i(maxi(row_w + MARGIN * 2, MIN_LAWN), maxi(row_d + MARGIN * 2, MIN_LAWN))
	var grid := Grid.new()
	for y in size.y:
		for x in size.x:
			grid.set_tile(Vector2i(x, y), 0)
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	stage.build_map(grid, size)
	var x0 := (size.x - row_w) / 2
	var z0 := (size.y - row_d) / 2
	for k in nodes.size():
		var n := nodes[k]
		var origin := Vector2i(x0 - boxes[k].position.x, z0 - boxes[k].position.y + (row_d - boxes[k].size.y) / 2)
		n.position = Stage3D.cell_to_world(origin, 0)
		if members[k]["tab"] == TABS[3]:   # centred models: half a tile over when the width is even
			n.position += Vector3(0.5 * (1 - boxes[k].size.x % 2), 0, 0.5 * (1 - boxes[k].size.y % 2))
		stage.add_child(n)
		if kit_on:
			KitProps.swap(n)
		_add_tint(n, int(members[k]["kind"]))
		var tag := Label3D.new()
		tag.text = String(members[k]["label"]).trim_prefix("syn_")
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.font_size = 48
		tag.pixel_size = 0.01
		tag.position = Stage3D.cell_to_world(origin + boxes[k].position + boxes[k].size / 2, 0) + Vector3(0, 0.15, row_d * 0.5 + 0.9)
		stage.add_child(tag)
		x0 += boxes[k].size.x + FAMILY_GAP
	info.text = "%s   |   %s" % [fam["name"], _summary(members, boxes)]


## "6 props   |   SEMI   |   1 x 1 .. 2 x 2   |   height 0.9 .. 1.4": each value once, or its range when the members differ.
func _summary(members: Array[Dictionary], boxes: Array[Rect2i]) -> String:
	var kinds: Array[String] = []
	var shapes: Array[String] = []
	var heights: Array[float] = []
	for k in members.size():
		var kind := KIND_NAMES[clampi(int(members[k]["kind"]), 0, 2)]
		if not kinds.has(kind):
			kinds.append(kind)
		var shape := "%d x %d" % [boxes[k].size.x, boxes[k].size.y]
		if not shapes.has(shape):
			shapes.append(shape)
		if String(members[k]["height"]).is_valid_float():
			heights.append(float(members[k]["height"]))
	var parts: Array[String] = ["%d prop%s" % [members.size(), "" if members.size() == 1 else "s"], " / ".join(kinds),
			shapes[0] if shapes.size() == 1 else "%s .. %s" % [shapes[0], shapes[-1]]]
	if not heights.is_empty():
		var lo: float = heights.min()
		var hi: float = heights.max()
		parts.append("height %s" % (str(lo) if is_equal_approx(lo, hi) else "%s .. %s" % [lo, hi]))
	if members.size() == 1 and String(members[0]["model"]) != "":
		parts.append(String(members[0]["model"]))
	return "   |   ".join(parts)


## Flat quads on the footprint cells, coloured by kind. DECOR has none: its footprint is ignored by the game.
func _add_tint(n: Node3D, kind: int) -> void:
	var c: Color = KIND_TINT[clampi(kind, 0, 2)]
	if c.a <= 0.0 or not n.has_method("world_cells"):
		return
	var holder := Node3D.new()
	holder.visible = tint_on
	stage.add_child(holder)
	tints.append(holder)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = c
	var quad := PlaneMesh.new()
	quad.size = Vector2(0.92, 0.92)
	for cell: Vector2i in n.call("world_cells"):
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.position = Stage3D.cell_to_world(cell, 0) + Vector3(0, TINT_LIFT, 0)
		holder.add_child(mi)
