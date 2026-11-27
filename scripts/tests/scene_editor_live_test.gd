extends SceneTree
## Scene editor inside the real preview (scenes/run/explore_scene_preview.tscn), headless: opens edit mode, uses each tool through the
## editor's own functions, undoes, redoes, stamps, and saves to a copy under user://scene_editor_test/ (never over a real scene).
## Run: godot --headless --path . -s res://scripts/tests/scene_editor_live_test.gd
const SceneDoc = preload("res://scripts/tools/scene_editor/scene_doc.gd")

const SCENE := "res://scenes/explore/room/deep_forest/battle_1.tscn"
const COPY := "user://scene_editor_test/live_copy.tscn"

var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _fail(msg: String) -> void:
	fails += 1
	print("FAIL ", msg)


func _run() -> void:
	var original := FileAccess.get_md5(SCENE)
	var preview = (load("res://scenes/run/explore_scene_preview.tscn") as PackedScene).instantiate()
	root.add_child(preview)
	await process_frame
	var at: int = preview.entries.find_custom(func(e: Dictionary) -> bool: return e["path"] == SCENE)
	preview.show_scene(at)
	await process_frame
	var ed = preview.editor
	ed.toggle()
	if not ed.active or ed.doc == null:
		_fail("edit mode did not open")
		_end(preview, original)
		return
	var doc = ed.doc
	ed.path = COPY   # saves go to the copy
	# A free open cell, with open ground two cells north and south of it (the other tools work there).
	var taken: Dictionary = ed._taken()
	var free := func(x: Vector2i) -> bool: return doc.tiles.has(x) and int(doc.tiles[x]) != SceneDoc.WALL and not taken.has(x)
	var c := Vector2i(-1, -1)
	for cell: Vector2i in doc.tiles:
		if free.call(cell) and free.call(cell + Vector2i(0, 2)) and free.call(cell + Vector2i(0, -2)) and free.call(cell + Vector2i(1, -2)):
			c = cell
			break
	if c.x < 0:
		_fail("no free cell to test on")
	var props_before: int = doc.props.size()
	var t0 := Time.get_ticks_msec()

	# Props: place one blocker.
	ed._set_tool(ed.Tool.PROPS)
	ed._hover = c
	ed._hover_point = Vector3(c.x, 0, c.y)
	ed._sel_scene = "res://scenes/explore/props/syn_crate_01.tscn"
	ed._sel_family = "crate"
	ed._whole_family.button_pressed = false
	ed._next_scene = ""
	ed._begin_stroke(false)
	ed._end_stroke()
	if doc.props.size() != props_before + 1:
		_fail("place: %d props, wanted %d (%s)" % [doc.props.size(), props_before + 1, ed._status.text])
	var draw_ms := Time.get_ticks_msec() - t0
	# Same cell again: refused (blocker on blocker).
	ed._begin_stroke(false)
	ed._end_stroke()
	if doc.props.size() != props_before + 1:
		_fail("a blocker was stacked on a blocker")
	# Undo, redo.
	ed._undo()
	if doc.props.size() != props_before:
		_fail("undo did not remove the prop")
	ed._redo()
	if doc.props.size() != props_before + 1:
		_fail("redo did not restore the prop")

	# Height: raise a 3x3 brush.
	ed._set_tool(ed.Tool.HEIGHT)
	ed._brush.value = 1
	var lv := int(doc.level(c + Vector2i(0, 2)))
	ed._hover = c + Vector2i(0, 2)
	ed._begin_stroke(false)
	ed._end_stroke()
	if doc.level(c + Vector2i(0, 2)) != mini(lv + 1, SceneDoc.MAX_LEVEL):
		_fail("raise: level %d, wanted %d" % [doc.level(c + Vector2i(0, 2)), mini(lv + 1, SceneDoc.MAX_LEVEL)])
	# a tall tile stays tall under raise and lower, and surface paint comes and goes
	var t := c + Vector2i(0, 2)
	var was: int = doc.tiles[t]
	doc.tiles[t] = SceneDoc.item_of(6)
	ed._stroke_right = false
	ed._height_cell(t)
	if doc.level(t) != 7:
		_fail("raise from 6: level %d, wanted 7" % doc.level(t))
	ed._stroke_right = true
	ed._height_cell(t)
	ed._stroke_right = false
	if doc.level(t) != 6:
		_fail("lower from 7: level %d, wanted 6" % doc.level(t))
	doc.tiles[t] = was
	var painted: String = doc.surface(t)
	doc.paint_surface(t, "stone")
	if doc.surface(t) != "stone":
		_fail("surface paint: got '%s'" % doc.surface(t))
	doc.paint_surface(t, painted)
	if doc.surface(t) != painted:
		_fail("surface clear: got '%s'" % doc.surface(t))

	# Select: a ray through a model finds it, through the tile it stands on or not.
	ed._set_tool(ed.Tool.PROPS)
	ed._mode_groups[ed.Tool.PROPS].get_buttons()[ed.SELECT_MODE].button_pressed = true
	ed._refresh_selection()
	if not ed._select_box.visible or ed._place_box.visible:
		_fail("select mode: the panel did not swap")
	var seen := -1
	for i in doc.props.size():
		if ed._selection.is_seen(doc.props[i]["scene"]):
			seen = i
	if seen >= 0:
		var box: Array = ed._selection.shape(doc.props[seen]["scene"])["boxes"][0]
		var mid: Vector3 = ed._selection.place(doc, doc.props[seen]) * (box[0] as Transform3D) * (box[1] as AABB).get_center()
		var got: int = ed._selection.pick(doc, mid + Vector3.UP * 60.0, Vector3.DOWN)
		if got < 0 or not ed._selection.is_seen(doc.props[got]["scene"]):
			_fail("select: nothing picked over a model (%d)" % got)

	ed._mode_groups[ed.Tool.PROPS].get_buttons()[0].button_pressed = true
	ed._refresh_selection()

	# Road.
	ed._set_tool(ed.Tool.SURFACE)
	ed._mode_groups[ed.Tool.SURFACE].get_buttons()[3].button_pressed = true
	ed._brush.value = 0
	ed._hover = c + Vector2i(0, -2)
	ed._begin_stroke(false)
	ed._end_stroke()
	if not doc.road.has(c + Vector2i(0, -2)):
		_fail("road paint")

	# Markers: a rival spot.
	ed._set_tool(ed.Tool.MARKERS)
	ed._mode_groups[ed.Tool.MARKERS].get_buttons()[2].button_pressed = true
	var rivals: int = doc.rivals.size()
	ed._hover = c + Vector2i(1, -2)
	ed._begin_stroke(false)
	ed._end_stroke()
	if doc.rivals.size() != rivals + 1:
		_fail("rival spot not added")

	# Stamp: the campfire story.
	ed._set_tool(ed.Tool.STAMPS)
	for s: Dictionary in ed.stamps.stamps:
		if s["name"] == "campfire":
			ed._stamp = s
	var n: int = doc.props.size()
	ed._hover = Vector2i(doc.size.x / 2, doc.size.y / 2)
	ed._begin_stroke(false)
	ed._end_stroke()
	if doc.props.size() <= n:
		_fail("stamp placed nothing")

	# Save to the copy, read it back.
	ed.save()
	var back = SceneDoc.load_from(COPY)
	if back == null or back.props.size() != doc.props.size() or not FileAccess.get_file_as_string(COPY).contains("metadata/hand_edited = true"):
		_fail("saved copy does not match")
	if preview.stage == null or preview.grid == null:
		_fail("preview has no stage after the edits")
	print("scene_editor_live_test: first redraw %d ms" % draw_ms)
	_end(preview, original)


func _end(preview: Node, original: String) -> void:
	if FileAccess.get_md5(SCENE) != original:
		_fail("the real scene changed on disk")
	preview.editor.dirty = false
	preview.queue_free()
	print("scene_editor_live_test: %s" % ("PASS" if fails == 0 else "%d FAIL" % fails))
	quit(1 if fails else 0)
