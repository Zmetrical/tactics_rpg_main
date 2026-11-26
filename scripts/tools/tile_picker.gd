extends VBoxContainer
## The model preview's "Tile picker" tool: pick which tiles of a sheet draw each surface of the maps, by clicking them.
## It exists so a sheet is only ever looked at by the person picking. Save writes tile_picks.cfg (model_preview.gd reads it).
##   Ground (auto-tiled): drag across a whole block (3x3 tiles or more) to fill all 13, or click them one by one.
##   Cliff side: drag the face's tiles; its top row is the top of the cliff.
##   Right click or Undo takes back the last pick. Clear then Save forgets a surface.

signal saved

const CFG := "res://scripts/tools/tile_picks.cfg"
const SHEETS_DIR := "res://art/tilesets"
## Every surface the exploration maps paint (ground_paint.gd): section name in the file, label, auto-tiled or a side.
const SURFACES: Array[Dictionary] = [
	{"id": "grass", "name": "Grass", "side": false},
	{"id": "dry", "name": "Dry ground", "side": false},
	{"id": "stone", "name": "Stone ground", "side": false},
	{"id": "road", "name": "Road", "side": false},
	{"id": "earth_side", "name": "Cliff side, earth", "side": true},
	{"id": "stone_side", "name": "Cliff side, stone", "side": true},
]
## In ground_tufts.gdshader's order (auto_tiles).
const ASKS: Array[String] = [
	"Middle (no rim)",
	"Top edge", "Bottom edge", "Left edge", "Right edge",
	"Outer corner, top left", "Outer corner, top right", "Outer corner, bottom left", "Outer corner, bottom right",
	"Inner corner, top left", "Inner corner, top right", "Inner corner, bottom left", "Inner corner, bottom right",
]
const MAX_EXTRA := 8

var picks: Array[Vector2i] = []      # a ground surface: the 13, then middle variants (flowers)
var side_rect := Rect2i()            # a side surface, in tiles; empty = not picked
var save_path := CFG
var surface := 0
var sheet_path := ""
var _sheets := PackedStringArray()
var _surface_list: OptionButton
var _sheet_list: OptionButton
var _prompt: Label
var _view: TextureRect
var _zoom := 3
var _pressed_at := Vector2i.ZERO     # the tile the left button went down on


func _ready() -> void:
	var override := OS.get_environment("TILE_PICKS")
	if not override.is_empty():
		save_path = override
	_surface_list = _list("Surface")
	for s: Dictionary in SURFACES:
		_surface_list.add_item(String(s["name"]))
	_surface_list.item_selected.connect(show_surface)
	_sheet_list = _list("Sheet")
	var dir := OS.get_environment("TILE_SHEETS")
	_find_sheets(SHEETS_DIR if dir.is_empty() else dir)
	for p in _sheets:
		_sheet_list.add_item(p.get_file())
	_sheet_list.item_selected.connect(func(i: int) -> void:
		picks.clear()
		side_rect = Rect2i()
		_show_sheet(_sheets[i]))
	var zoom := HSlider.new()
	zoom.min_value = 1
	zoom.max_value = 6
	zoom.value = _zoom
	zoom.focus_mode = Control.FOCUS_NONE
	zoom.value_changed.connect(func(v: float) -> void:
		_zoom = int(v)
		_show_sheet(sheet_path))
	add_child(_label("Sheet zoom"))
	add_child(zoom)
	_prompt = _label("")
	_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt.custom_minimum_size.y = 60.0   # two or three lines: the sheet below must not jump as the text changes
	add_child(_prompt)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(scroll)
	_view = TextureRect.new()
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.stretch_mode = TextureRect.STRETCH_SCALE
	_view.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_view.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_view.gui_input.connect(_on_sheet_input)
	_view.draw.connect(_draw_picks)
	scroll.add_child(_view)
	var row := HBoxContainer.new()
	add_child(row)
	for entry: Array in [["Undo", undo], ["Clear", clear], ["Save", save]]:
		var b := Button.new()
		b.text = String(entry[0])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(entry[1])
		row.add_child(b)
	show_surface(0)


func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _list(title: String) -> OptionButton:
	add_child(_label(title))
	var list := OptionButton.new()
	list.focus_mode = Control.FOCUS_NONE
	list.fit_to_longest_item = false
	add_child(list)
	return list


func _find_sheets(dir: String) -> void:
	for sub in DirAccess.get_directories_at(dir):
		_find_sheets(dir.path_join(sub))
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() == "png":
			_sheets.append(dir.path_join(f))


## A surface and what the file holds for it. One not picked yet keeps the sheet on show.
func show_surface(i: int) -> void:
	surface = i
	_surface_list.select(i)
	picks.clear()
	side_rect = Rect2i()
	var cfg := ConfigFile.new()
	cfg.load(save_path)
	var id := String(SURFACES[i]["id"])
	var path := sheet_path
	if cfg.has_section(id):
		path = String(cfg.get_value(id, "sheet", path))
		if SURFACES[i]["side"]:
			side_rect = cfg.get_value(id, "rect", Rect2i())
		else:
			picks.assign(cfg.get_value(id, "tiles", []))
			picks.append_array(cfg.get_value(id, "extra", []))
	if not _sheets.has(path):
		var demo := _sheets.find(SHEETS_DIR + "/adventure_begins/AdventureBegins_Demo.png")   # the preview's other tiles come from it
		path = "" if _sheets.is_empty() else _sheets[maxi(demo, 0)]
	_show_sheet(path)


func _show_sheet(path: String) -> void:
	sheet_path = path
	if path.is_empty():
		_prompt.text = "No .png sheet in " + SHEETS_DIR
		return
	_sheet_list.select(_sheets.find(path))
	_view.texture = load(path)
	_view.custom_minimum_size = _view.texture.get_size() * _zoom
	_refresh()


func _on_sheet_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null:
		return
	if button.button_index == MOUSE_BUTTON_RIGHT and button.pressed:
		undo()
	if button.button_index != MOUSE_BUTTON_LEFT:
		return
	var tile := Vector2i(button.position / (16.0 * _zoom))
	if button.pressed:
		_pressed_at = tile
		return
	var from := _pressed_at.min(tile)
	var to := _pressed_at.max(tile)
	if SURFACES[surface]["side"]:
		side_rect = Rect2i(from, to - from + Vector2i.ONE)
	elif to.x - from.x >= 2 and to.y - from.y >= 2:
		picks = block_picks(from, to)
	elif picks.size() < ASKS.size() + MAX_EXTRA:
		picks.append(_pressed_at)
	_refresh()


## The 13 picks from a rectangular block: its corners, the edge tiles beside the top left one and its first inside tile.
## A block has no inner corners, so those take the middle tile (undo four times to pick real ones).
static func block_picks(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var mid := from + Vector2i.ONE
	var out: Array[Vector2i] = [mid, Vector2i(mid.x, from.y), Vector2i(mid.x, to.y), Vector2i(from.x, mid.y), Vector2i(to.x, mid.y),
		from, Vector2i(to.x, from.y), Vector2i(from.x, to.y), to, mid, mid, mid, mid]
	return out


func undo() -> void:
	if SURFACES[surface]["side"]:
		side_rect = Rect2i()
	else:
		picks.pop_back()
	_refresh()


func clear() -> void:
	picks.clear()
	side_rect = Rect2i()
	_refresh()


func save() -> void:
	var side: bool = SURFACES[surface]["side"]
	var empty := side_rect.size == Vector2i.ZERO if side else picks.is_empty()
	if not side and not empty and picks.size() < ASKS.size():
		_prompt.text = "Not saved: %d of %d tiles picked." % [picks.size(), ASKS.size()]
		return
	var cfg := ConfigFile.new()
	var err := cfg.load(save_path)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		_prompt.text = "Not saved: cannot read the picks file (%s)." % error_string(err)
		return
	var id := String(SURFACES[surface]["id"])
	if cfg.has_section(id):
		cfg.erase_section(id)
	if not empty:
		cfg.set_value(id, "sheet", sheet_path)
		if side:
			cfg.set_value(id, "rect", side_rect)
		else:
			cfg.set_value(id, "tiles", picks.slice(0, ASKS.size()))
			cfg.set_value(id, "extra", picks.slice(ASKS.size()))
	err = cfg.save(save_path)
	if err != OK:
		_prompt.text = "Could not save: %s" % error_string(err)
		return
	_prompt.text = "Removed." if empty else "Saved. The map is redrawn (turn on Pack tiles to see it)."
	saved.emit()


func _refresh() -> void:
	if SURFACES[surface]["side"]:
		if side_rect.size == Vector2i.ZERO:
			_prompt.text = "Drag the tiles of the cliff face. The top row is the top of the cliff."
		else:
			_prompt.text = "%d x %d tiles picked. Press Save." % [side_rect.size.x, side_rect.size.y]
	elif picks.size() < ASKS.size():
		_prompt.text = "Drag a whole block, or click %d of %d: %s" % [picks.size() + 1, ASKS.size(), ASKS[picks.size()]]
	else:
		_prompt.text = "All %d picked, %d flower tiles. Click more to add flowers, then Save." % [ASKS.size(), picks.size() - ASKS.size()]
	_view.queue_redraw()


func _draw_picks() -> void:
	var cell := 16.0 * _zoom
	if SURFACES[surface]["side"]:
		if side_rect.size != Vector2i.ZERO:
			_view.draw_rect(Rect2(Vector2(side_rect.position) * cell, Vector2(side_rect.size) * cell), Color.MAGENTA, false, 3.0)
		return
	for i in picks.size():
		var at := Vector2(picks[i]) * cell
		_view.draw_rect(Rect2(at, Vector2.ONE * cell), Color.MAGENTA, false, 2.0)
		_view.draw_string(get_theme_default_font(), at + Vector2(3, 14), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.MAGENTA)
