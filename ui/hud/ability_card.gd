extends HBoxContainer
## The hover card for an ability: a portrait card, drawn from AbilityText.tooltip().
## Top to bottom: name and cost, art beside the stats, type line, text box, bottom strip.
##
## The text box has one page per tier, behind tabs labelled with that tier's Energy pips. The first page is the
## description, the others say what that tier adds. Holding Alt shows the keyword cards to the right.
##
## A Godot tooltip takes no clicks and its node gets no input, so the card listens on the root window:
## 1 / 2 / 3 turn the page, Alt shows the keywords. The mouse wheel can't: any mouse button press, the wheel
## included, closes a Godot tooltip. The tabs are real buttons as well, for where the card sits on a screen
## (scenes/run/combat_preview.tscn).

const Palette = preload("res://ui/theme/gbc_palette.gd")
const UiTheme = preload("res://ui/theme/tactics_theme.tres")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const CostPips = preload("res://ui/hud/cost_pips.gd")
const TooltipSlide = preload("res://ui/hud/tooltip_motion.gd")
const Keywords = preload("res://scripts/spells/keywords.gd")

const CARD_W := 320.0
const CARD_H := 450.0   # fits the wordiest ability (scripts/tests/ability_card_test.gd checks them all)
const FRAME_MARGIN := 6.0
const FACE_MARGIN := 5.0
const BANNER_LINE := 2
const BOX_MARGIN := 5.0
const ART_W := 68.0
const GAP := 4
const TAB_H := 24.0
const PAGE_MARGIN := 4
const PAGE_FONT := 14
const STRIP_FONT := 12
const PAGE_POP := 1.08
const PAGE_POP_TIME := 0.14
## Typing is quicker than the battle log (60 a second), and never longer than TYPE_MAX: this is read while choosing.
const TYPE_CPS := 110.0
const TYPE_MAX := 0.45
const KEYWORD_W := 260.0
## Width left for text inside a box that fills the face: frame, face, box border and box margin on both sides.
const BOX_TEXT_W := CARD_W - 2.0 * (FRAME_MARGIN + FACE_MARGIN + BOX_MARGIN)

var tier := 0

var _pages: Array[Control] = []
var _tabs: Array[Button] = []
var _tab_pips: Array[CostPips] = []
var _cost_row: CostPips
var _keywords: Control
var _home := Vector2i.ZERO
var _display_only := false
var _type_in := true
var _type_tween: Tween = null

## tip: see AbilityText.tooltip(). "display_only": true = keys do nothing, the owner calls select() (the tilted card, UnitPanel3D.show_card).
func _init(tip: Dictionary) -> void:
	_display_only = tip.get("display_only", false)
	_type_in = tip.get("type_in", true)
	theme = UiTheme
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", GAP)
	add_child(_build_card(tip))
	_keywords = _build_keywords(tip.get("keywords", []))
	add_child(_keywords)
	select(int(tip.get("start_tier", 1)) - 1)

func _enter_tree() -> void:
	if not _display_only:
		get_tree().root.window_input.connect(_on_window_input)

func _exit_tree() -> void:
	if not _display_only:
		get_tree().root.window_input.disconnect(_on_window_input)

func _ready() -> void:
	if not _display_only and Input.is_key_pressed(KEY_ALT):
		_show_keywords(true)
	if _display_only and _type_in:
		_type_page(_pages[tier])

## The page's words type in, like the battle log. Only on the tilted card: a hover tooltip is read at a glance. The label wraps as if
## all its text were there, so no word jumps to the next line as it appears.
func _type_page(page: Label) -> void:
	if _type_tween != null:
		_type_tween.kill()
	page.visible_ratio = 0.0
	_type_tween = page.create_tween()
	_type_tween.set_ignore_time_scale(true)
	_type_tween.tween_property(page, "visible_ratio", 1.0, minf(float(page.text.length()) / TYPE_CPS, TYPE_MAX))

## Shows the page at `index` (0 = the description). Every page stays in the layout, only invisible, so the card
## keeps its size when the page turns.
func select(index: int) -> void:
	if _pages.is_empty():
		return
	var turned := clampi(index, 0, _pages.size() - 1) != tier
	tier = clampi(index, 0, _pages.size() - 1)
	for i in _pages.size():
		_pages[i].modulate.a = 1.0 if i == tier else 0.0
	for i in _tabs.size():
		_style_tab(_tabs[i], i == tier)
	if turned and is_inside_tree():
		_pop_page()

## What the attack costs is paid: the name bar's pips and the open tab's pips turn to empty sockets, with a flash.
func spend_cost() -> void:
	_cost_row.spend()
	if tier < _tab_pips.size():
		_tab_pips[tier].spend()

## The new page pops into place and its tab's pips flash.
func _pop_page() -> void:
	var page := _pages[tier]
	for other in _pages:
		(other as Label).visible_ratio = 1.0
	if _display_only:
		_type_page(page as Label)
	page.pivot_offset = page.size * 0.5
	page.scale = Vector2.ONE * PAGE_POP
	var t := page.create_tween()
	t.set_ignore_time_scale(true)
	t.tween_property(page, "scale", Vector2.ONE, PAGE_POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if tier < _tab_pips.size():
		_tab_pips[tier].flash()

func _on_window_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null:
		if key.keycode == KEY_ALT:
			_show_keywords(key.pressed)
		elif key.pressed and not key.echo and key.keycode >= KEY_1 and key.keycode <= KEY_3:
			select(key.keycode - KEY_1)

func _show_keywords(on: bool) -> void:
	if _keywords.visible == (on and _keywords.get_child_count() > 0):
		return
	_keywords.visible = on and _keywords.get_child_count() > 0
	_fit_popup.call_deferred()

## Inside a tooltip popup: fit the popup to the card again and keep it on the screen. Letting go of Alt puts it back where it was.
func _fit_popup() -> void:
	var popup := get_window() as Popup
	if popup == null:
		return
	TooltipSlide.settle(popup)
	if _keywords.visible:
		_home = popup.position
	popup.reset_size()
	if not _keywords.visible:
		popup.position = _home
		return
	var area := bounds_of(popup)
	var far := area.end - popup.size
	popup.position = Vector2i(maxi(area.position.x, mini(popup.position.x, far.x)), maxi(area.position.y, mini(popup.position.y, far.y)))

## The rect a popup has to stay inside, in the same coordinates as its position.
static func bounds_of(popup: Window) -> Rect2i:
	if popup.is_embedded():
		return Rect2i(Vector2i.ZERO, Vector2i(popup.get_tree().root.get_visible_rect().size))
	return DisplayServer.screen_get_usable_rect(popup.current_screen)

func _build_card(tip: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", HudStyle.frame(FRAME_MARGIN, FRAME_MARGIN))
	card.custom_minimum_size = Vector2(CARD_W, CARD_H)
	card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face_look := HudStyle.box(Palette.PANEL, tip.get("banner", Palette.INK_LIGHT), BANNER_LINE, FACE_MARGIN)
	var face := PanelContainer.new()
	face.add_theme_stylebox_override("panel", face_look)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(face)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", GAP)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(column)
	column.add_child(_build_name(tip))
	column.add_child(_build_top(tip))
	column.add_child(_build_type(tip))
	column.add_child(_build_text(tip))
	var strip := _build_strip(tip)
	if strip != null:
		column.add_child(strip)
	return card

func _build_name(tip: Dictionary) -> Control:
	var bar := _box(Palette.PANEL, 2, 3.0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(row)
	var title := _label(String(tip.get("title", "")), Palette.INK)
	title.theme_type_variation = &"TitleLabel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.clip_text = true
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(title)
	_cost_row = CostPips.new(tip.get("cost", []))
	_cost_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_cost_row)
	return bar

func _build_top(tip: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_build_art(tip))
	var box := _box(Palette.PANEL, 2, BOX_MARGIN)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(lines)
	for stat: Array in tip.get("stat_rows", []):
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var caption := _label(String(stat[0]), Palette.INK_LIGHT)
		caption.add_theme_font_size_override("font_size", PAGE_FONT)
		line.add_child(caption)
		var value := _label(String(stat[1]), Palette.INK)
		value.add_theme_font_size_override("font_size", PAGE_FONT)
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(value)
		lines.add_child(line)
	row.add_child(box)
	return row

## The weapon's own icon, or the ability's initials until abilities have art.
func _build_art(tip: Dictionary) -> Control:
	var art := _box(Palette.BG, 2, 2.0)
	art.custom_minimum_size = Vector2(ART_W, ART_W)
	var icon: Texture2D = tip.get("icon")
	if icon != null:
		var picture := TextureRect.new()
		picture.texture = icon
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.add_child(picture)
	else:
		var initials := _label(String(tip.get("initials", "")), Palette.INK)
		initials.theme_type_variation = &"TitleLabel"
		initials.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		initials.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		art.add_child(initials)
	return art

func _build_type(tip: Dictionary) -> Control:
	var box := _box(Palette.PANEL, 2, 3.0)
	box.add_child(_wrapped(String(tip.get("subtitle", "")), Palette.INK, BOX_TEXT_W))
	return box

func _build_text(tip: Dictionary) -> Control:
	var box := _box(Palette.PANEL, 2, 0.0)
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(column)
	var pages: Array = tip.get("pages", [])
	var pips: Array = tip.get("page_pips", [])
	if pages.size() > 1:
		var tabs := HBoxContainer.new()
		tabs.add_theme_constant_override("separation", 0)
		column.add_child(tabs)
		for i in pages.size():
			var tab := _build_tab(pips[i] if i < pips.size() else [], i)
			tabs.add_child(tab)
			_tabs.append(tab)
	var margin := MarginContainer.new()
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, PAGE_MARGIN)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(margin)
	# Pages share the MarginContainer's one cell, so it is as tall as the tallest of them.
	for text in pages:
		var page := _wrapped(String(text), Palette.INK, BOX_TEXT_W)
		page.add_theme_font_size_override("font_size", PAGE_FONT)
		page.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
		page.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		margin.add_child(page)
		_pages.append(page)
	return box

func _build_tab(pips: Array, index: int) -> Button:
	var tab := Button.new()
	tab.focus_mode = Control.FOCUS_NONE
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.custom_minimum_size = Vector2(0.0, TAB_H)
	tab.pressed.connect(select.bind(index))
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var row := CostPips.new(pips)
	_tab_pips.append(row)
	center.add_child(row)
	tab.add_child(center)
	return tab

## The open tab joins the page below it: no bottom edge, and the page's own colour.
func _style_tab(tab: Button, open: bool) -> void:
	var look := HudStyle.box(Palette.PANEL if open else Palette.BG, Palette.INK, 1)
	look.border_width_top = 0
	look.border_width_bottom = 0 if open else 2
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		tab.add_theme_stylebox_override(state, look)
	tab.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _build_strip(tip: Dictionary) -> Control:
	var lines: Array[String] = []
	for line in tip.get("strip", []):
		lines.append(String(line))
	for line in tip.get("footer", []):
		lines.append(String(line))
	for line in tip.get("hints", []):
		lines.append(String(line))
	if lines.is_empty():
		return null
	var box := _box(Palette.PANEL, 2, 3.0)
	var label := _wrapped("\n".join(lines), Palette.SPENT_PREVIEW, BOX_TEXT_W)
	label.add_theme_font_size_override("font_size", STRIP_FONT)
	box.add_child(label)
	return box

## Hidden until Alt is held. More than two cards go side by side, so the popup stays on a small screen.
func _build_keywords(words: Array) -> Control:
	var column := GridContainer.new()
	column.columns = 2 if words.size() > 2 else 1
	column.add_theme_constant_override("h_separation", GAP)
	column.add_theme_constant_override("v_separation", GAP)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	column.visible = false
	for word in words:
		var definition := Keywords.definition(String(word))
		if definition == "":
			continue
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", HudStyle.frame(10.0, 8.0))
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box := VBoxContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(_wrapped(String(word).to_upper(), Palette.ACCENT, KEYWORD_W - 20.0))
		var text := _wrapped(definition, Palette.INK, KEYWORD_W - 20.0)
		text.add_theme_font_size_override("font_size", PAGE_FONT)
		box.add_child(text)
		panel.add_child(box)
		column.add_child(panel)
	return column

static func _box(face: Color, edge_w: int, margin: float) -> PanelContainer:
	var box := PanelContainer.new()
	var look := HudStyle.box(face, Palette.INK, edge_w)
	look.set_content_margin_all(margin)
	box.add_theme_stylebox_override("panel", look)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return box

static func _label(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", color)
	return label

## A wrapping label needs a minimum width: without one it starts near zero wide and makes the popup as tall as the screen.
static func _wrapped(text: String, color: Color, width: float) -> Label:
	var label := _label(text, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(width, 0.0)
	return label
