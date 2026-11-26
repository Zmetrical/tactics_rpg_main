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
const Icons = preload("res://ui/shared/icons.gd")

const CARD_W := 320.0
const CARD_H := 644.0   # fits the wordiest ability at 16 px text (strip included, 2026-11-19), Prey Circuit (scripts/tests/ability_card_test.gd checks them all)
const FRAME_MARGIN := 6.0
const FACE_MARGIN := 5.0
const BANNER_LINE := 2
const BOX_MARGIN := 5.0
const STAT_ICON := 16.0   # keyword icons sit in 16 px text (docs/superpowers/specs/2026-11-19-skill-icons-design.md)
const STAT_ROWS_MAX := 6   # Range, Radius, Hit / Resist, Charge, Damage, Scales (AbilityText.stat_rows)
const ART_W := 44.0   # a hotbar cell's size (Hotbar.CELL): the same box everywhere a skill shows
const GAP := 4
const TAB_H := 24.0
const PAGE_MARGIN := 4
const PAGE_FONT := 16   # reading text (docs/ui/hud_style_rules.md)
const STRIP_FONT := 16   # the bottom strip and the Alt hint: 16 like all text (owner, 2026-11-19, docs/ui/hud_style_rules.md 1)
const PAGE_POP := 1.08
const PAGE_POP_TIME := 0.14
## Typing is quicker than the battle log (60 a second), and never longer than TYPE_MAX: this is read while choosing.
const TYPE_CPS := 110.0
const TYPE_MAX := 0.45
const KEYWORD_W := 260.0
## Width left for text inside a box that fills the face: frame, face, box border and box margin on both sides.
const BOX_TEXT_W := CARD_W - 2.0 * (FRAME_MARGIN + FACE_MARGIN + BOX_MARGIN)

var tier := 0

var _pages: Array[RichTextLabel] = []
var _tabs: Array[Button] = []
var _tab_pips: Array[CostPips] = []
var _cost_row: CostPips
var _keywords: Control
var _home := Vector2i.ZERO
var _display_only := false
var _frame: PanelContainer        # the card itself (the keywords sit beside it)
var _body: Array[Control] = []    # type line, text box, bottom strip: hidden while compact
var _alt_hint: Label              # "Alt: rules", shown while compact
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
	set_compact(bool(tip.get("compact", false)))

## The cost about to be paid pulses while the player decides (the face-off); off stops it.
func set_cost_pending(on: bool) -> void:
	if _cost_row != null:
		_cost_row.set_pending(on)

## Compact: only the name, cost and stat rows, no fixed height, so the board stays in view while aiming (owner, 2026-11-17).
## The full card (rules, tier pages, strip) comes back with set_compact(false): Alt on the unit's panel.
func set_compact(on: bool) -> void:
	for c in _body:
		c.visible = not on
	_alt_hint.visible = on
	_frame.custom_minimum_size = Vector2(CARD_W, 0.0 if on else CARD_H)
	reset_size()

## In a row of cards (a skill offer): the card stretches to the row's height, so cards side by side are one height.
func fill_height() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_frame.size_flags_vertical = Control.SIZE_FILL

func is_full() -> bool:
	return not _alt_hint.visible

func _enter_tree() -> void:
	if not _display_only:
		get_tree().root.window_input.connect(_on_window_input)

func _exit_tree() -> void:
	if not _display_only:
		get_tree().root.window_input.disconnect(_on_window_input)

func _ready() -> void:
	reset_size.call_deferred()   # set_compact measured it before the theme and fonts applied; a container never shrinks by itself
	if not _display_only and Input.is_key_pressed(KEY_ALT):
		_show_keywords(true)
	if _display_only and _type_in:
		_type_page(_pages[tier])

## The page's words type in, like the battle log. Only on the tilted card: a hover tooltip is read at a glance. The label wraps as if
## all its text were there, so no word jumps to the next line as it appears.
func _type_page(page: RichTextLabel) -> void:
	if _type_tween != null:
		_type_tween.kill()
	page.visible_ratio = 0.0
	_type_tween = page.create_tween()
	_type_tween.set_ignore_time_scale(true)
	_type_tween.tween_property(page, "visible_ratio", 1.0, minf(float(page.get_total_character_count()) / TYPE_CPS, TYPE_MAX))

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
		other.visible_ratio = 1.0
	if _display_only:
		_type_page(page)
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
	_frame = card
	# "bare": the card sits in a frame that is not its own (a skill preview's panel, owner 2026-11-18): no outer frame, the
	# coloured face stays.
	card.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if tip.get("bare", false) else HudStyle.frame(FRAME_MARGIN, FRAME_MARGIN))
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
	_body.append(_build_type(tip))
	_body.append(_build_text(tip))
	var strip := _build_strip(tip)
	if strip != null:
		_body.append(strip)
	for c in _body:
		column.add_child(c)
	_alt_hint = _label("Alt: rules", Palette.INK_LIGHT)
	_alt_hint.add_theme_font_size_override("font_size", STRIP_FONT)
	_alt_hint.visible = false
	column.add_child(_alt_hint)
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
	# One height for every skill (owner, 2026-11-19): room for the most rows a card can have, rows from the top.
	lines.custom_minimum_size = Vector2(0.0, STAT_ROWS_MAX * STAT_ICON)
	box.add_child(lines)
	for stat: Array in tip.get("stat_rows", []):
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Icon and three-letter label ("[range] RNG"), owner 2026-11-19; a stat with no icon keeps the column with a blank.
		var named: Array = Icons.STAT_LABELS.get(String(stat[0]), ["", String(stat[0])])
		var stat_icon := Icons.keyword_icon(String(named[0])) if String(named[0]) != "" else null
		var slot := _glyph(stat_icon, Palette.INK_LIGHT, STAT_ICON) if stat_icon != null else Control.new()
		slot.custom_minimum_size = Vector2(STAT_ICON, STAT_ICON)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(slot)
		var caption := _label(String(named[1]), Palette.INK_LIGHT)
		caption.add_theme_font_size_override("font_size", PAGE_FONT)
		caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(caption)
		var value_color := Palette.INK
		var value_text := String(stat[1])
		if String(stat[0]) == "Damage":
			# What the hit runs into: Barrier cuts magic, Armor cuts physical, in the colours the card's banner uses. The type
			# shortens to three letters like the labels ("5-15 PHY"), so the row fits the card's 320.
			var magical := value_text.ends_with("magic")
			value_color = Palette.MAGIC_BARRIER if magical else Palette.PHYSICAL_ARMOR
			value_text = value_text.trim_suffix(" magic").trim_suffix(" physical") + (" MAG" if magical else " PHY")
			line.add_child(_glyph(Icons.keyword_icon("barrier" if magical else "armor"), value_color, STAT_ICON))
		var value := _label(value_text, value_color)
		value.add_theme_font_size_override("font_size", PAGE_FONT)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(value)
		lines.add_child(line)
	row.add_child(box)
	return row

## The weapon's own icon, else the skill's glyph in its discipline's colour (ui/shared/icons.gd), else the initials.
func _build_art(tip: Dictionary) -> Control:
	var art := _box(Palette.BG, 2, 2.0)
	art.custom_minimum_size = Vector2(ART_W, ART_W)
	var icon: Texture2D = tip.get("icon")
	var glyph: Texture2D = tip.get("skill_icon")
	if icon == null and glyph != null:
		var glyph_rect := _glyph(Icons.double(glyph), tip.get("skill_color", Palette.INK), ART_W - 4.0)
		art.add_child(glyph_rect)
	elif icon != null:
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
		var page := rich_text(String(text), BOX_TEXT_W)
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

## The bottom strip at 16 px (owner, 2026-11-19: no 8 px text): requirement and warnings, then one line with the cooldown
## on the left ("[cooldown] 2 TURNS") and the Alt hint on the right.
func _build_strip(tip: Dictionary) -> Control:
	var lines: Array[String] = []
	for line in tip.get("strip", []):
		lines.append(String(line))
	for line in tip.get("footer", []):
		lines.append(String(line))
	var cooldown := int(tip.get("cooldown", 0))
	var hints: Array = tip.get("hints", [])
	if lines.is_empty() and cooldown <= 0 and hints.is_empty():
		return null
	var box := _box(Palette.PANEL, 2, 3.0)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(column)
	if not lines.is_empty():
		var label := _wrapped("\n".join(lines), Palette.SPENT_PREVIEW, BOX_TEXT_W)
		label.add_theme_font_size_override("font_size", STRIP_FONT)
		column.add_child(label)
	if cooldown > 0 or not hints.is_empty():
		var bottom := HBoxContainer.new()
		bottom.add_theme_constant_override("separation", GAP)
		bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if cooldown > 0:
			bottom.add_child(_glyph(Icons.keyword_icon("cooldown"), Palette.SPENT_PREVIEW, STAT_ICON))
			var turns := _label("%d turn%s" % [cooldown, "" if cooldown == 1 else "s"], Palette.SPENT_PREVIEW)
			turns.add_theme_font_size_override("font_size", STRIP_FONT)
			bottom.add_child(turns)
		var hint := _label(" ".join(hints), Palette.INK_LIGHT)
		hint.add_theme_font_size_override("font_size", STRIP_FONT)
		hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bottom.add_child(hint)
		column.add_child(bottom)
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

## A tinted glyph (a skill sign or a keyword icon), at a whole multiple of its size with no smoothing, so it stays pixel art
## like the font: keyword icons at 1x, signs (20 px) at 2x.
static func _glyph(texture: Texture2D, color: Color, box: float, scale_by: float = 1.0) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.self_modulate = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.custom_minimum_size = Vector2(box, box)
	if scale_by != 1.0 and texture != null:
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.custom_minimum_size = texture.get_size() * scale_by
	rect.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return rect

## Rules text with keyword icons and coloured keywords (Icons.rich), wrapping at `width`. Typing in works on it like a Label.
static func rich_text(text: String, width: float) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(width, 0.0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	label.add_theme_color_override("default_color", Palette.INK)
	label.add_theme_font_size_override("normal_font_size", PAGE_FONT)
	label.text = Icons.rich(text)
	return label

## A wrapping label needs a minimum width: without one it starts near zero wide and makes the popup as tall as the screen.
static func _wrapped(text: String, color: Color, width: float) -> Label:
	var label := _label(text, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(width, 0.0)
	return label
