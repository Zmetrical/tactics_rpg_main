extends PanelContainer
## One equipment cell: icon and name, or the slot's own name when empty.
## Emits intent only; equipment_window.gd decides what a click or a drop means.

## A left click (press and release with no drag) or a right press on this cell.
signal clicked(slot: int, button: int)
## data is {"item": Item} from the stash, or {"item": Item, "slot": int} from another cell.
signal item_dropped(slot: int, data: Dictionary)

const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")

var slot: int = Equipment.Slot.NONE
## (data, slot) -> bool. Set by the window: green or red while something is dragged over the cell.
var can_accept: Callable = Callable()
## () -> bool. Set by the window: false in a read-only preview, so nothing can be dragged out or dropped in.
var can_drag: Callable = Callable()
## One cell wide: shows stacked short words instead of a name (the tooltip has the full text).
var compact := false
## A cell whose item gives nothing (the backpack), drawn faint.
var dim := false:
	set(value):
		dim = value
		if is_node_ready():
			_refresh()

@onready var _icon: TextureRect = %Icon
@onready var _label: Label = %Label

var _item: Item = null
## While an item is dragged over this cell: 0 = none, 1 = it can go here (green), -1 = it cannot (red).
const UnitView = preload("res://ui/hud/unit_view.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const Icons = preload("res://ui/shared/icons.gd")
const LABEL_FONT := 16   # 16 like all HUD text (owner, 2026-11-19, docs/ui/hud_style_rules.md 1); an empty one-cell slot shows a 3-letter code (UnitView.SLOT_SHORT)
const DIM_ALPHA := 0.55
## How long the cell stays white after a press (docs/ui/motion_rules.md, answer to input).
const FLASH_TIME := 0.06

var _drop_hint: int = 0
var _left_held := false
var _flash_on := false
var _flash_tween: Tween = null

func _ready() -> void:
	_label.add_theme_font_size_override("font_size", LABEL_FONT)
	_refresh()

func set_slot(p_slot: int) -> void:
	slot = p_slot
	if is_node_ready():
		_refresh()

func show_contents(item: Item) -> void:
	_item = item
	if is_node_ready():
		_refresh()

## The item this cell is drawing right now.
func shown_item() -> Item:
	return _item

## The cell goes white for a moment: the answer to a press, or an item landing here.
func flash() -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_flash_on = true
	queue_redraw()
	_flash_tween = create_tween()
	_flash_tween.set_ignore_time_scale(true)
	_flash_tween.tween_interval(FLASH_TIME)
	_flash_tween.tween_callback(func() -> void:
		_flash_on = false
		queue_redraw())

func is_flashing() -> bool:
	return _flash_on

func _refresh() -> void:
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF if compact else TextServer.AUTOWRAP_WORD_SMART
	_icon.texture = Icons.item_icon(_item)
	var glyph := Icons.is_glyph(_icon.texture)   # a 20 px gear glyph: 1x, whole pixels, in ink
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED if glyph else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.self_modulate = Palette.INK if glyph else Color.WHITE
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_label.text = _label_text()
	_label.modulate.a = 1.0 if _item != null else 0.5
	modulate.a = DIM_ALPHA if dim else 1.0
	queue_redraw()
	tooltip_text = _tooltip()

## An item shows its name (nothing when it has an icon), as stacked short words in a one-cell slot; the tooltip has the full
## name. An empty slot shows its own name, or a short word in a one-cell slot.
func _label_text() -> String:
	if _item != null:
		if Icons.item_icon(_item) != null:
			return ""
		return UnitView._short(_item.display_name) if compact else UnitView.slot_name(_item.display_name)
	return String(UnitView.SLOT_SHORT.get(slot, "")) if compact else Equipment.slot_label(slot)

## Gap between the slot edge and an item's box.
const EQUIPPED_INSET := 4.0
const COUNT_INSET := 6.0   # the 16 px "x3" sits on the box's inner line

## The item as a box that fills its slot, inset by EQUIPPED_INSET on every side. One rule for every slot.
func _draw() -> void:
	if _item != null:
		var rect := Rect2(Vector2(EQUIPPED_INSET, EQUIPPED_INSET), size - Vector2(EQUIPPED_INSET, EQUIPPED_INSET) * 2.0)
		draw_rect(rect, Palette.INK)
		draw_rect(rect.grow(-2.0), Palette.PANEL)
		if _item.count > 1:
			var at := Vector2(0.0, size.y - COUNT_INSET)
			draw_string(get_theme_default_font(), at, "x%d" % _item.count, HORIZONTAL_ALIGNMENT_RIGHT, size.x - COUNT_INSET, LABEL_FONT, Palette.INK)
	if _drop_hint != 0:
		var tint := Palette.HP_GREEN if _drop_hint > 0 else Palette.HP_RED
		tint.a = 0.45
		draw_rect(Rect2(Vector2.ZERO, size), tint)
	if _flash_on:
		draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)

func _set_drop_hint(value: int) -> void:
	if _drop_hint == value:
		return
	_drop_hint = value
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END or what == NOTIFICATION_MOUSE_EXIT:
		_set_drop_hint(0)

func _tooltip() -> String:
	return "%s (empty)" % Equipment.slot_label(slot) if _item == null else _item.display_name

func _make_custom_tooltip(_for_text: String) -> Object:
	return TooltipCard.build(ItemText.tooltip(_item)) if _item != null else null

## Left acts on release, so pressing can still start a drag. The press itself answers at once.
func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _left_held and Rect2(Vector2.ZERO, size).has_point(event.position):
			clicked.emit(slot, MOUSE_BUTTON_LEFT)
		_left_held = false
	elif event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		Sound.play(&"ui_click")
		if _item != null and _draggable():
			flash()
		if event.button_index == MOUSE_BUTTON_LEFT:
			_left_held = true
		else:
			clicked.emit(slot, event.button_index)
		accept_event()

func _draggable() -> bool:
	return can_drag.is_valid() and can_drag.call()

# Drag source: the item in this cell. Data is {"item": Item, "slot": int}.
func _get_drag_data(_at_position: Vector2) -> Variant:
	_left_held = false
	if _item == null or not _draggable():
		return null
	Sound.play(&"ui_pickup")
	var preview := Label.new()
	preview.text = _item.display_name
	set_drag_preview(preview)
	return {"item": _item, "slot": slot}

# Drop target. Accepts anything so a bad drop can say why not; the red hint warns first.
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not (data is Dictionary) or not (data.get("item") is Item) or not _draggable() or data.get("slot", Equipment.Slot.NONE) == slot:
		return false
	var ok: bool = can_accept.is_valid() and can_accept.call(data, slot)
	_set_drop_hint(1 if ok else -1)
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	_set_drop_hint(0)
	item_dropped.emit(slot, data)
