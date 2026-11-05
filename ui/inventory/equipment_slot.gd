extends PanelContainer
## One paper-doll cell: icon, name (or the slot's own name when empty), lock overlay.
## Emits intent only; paper_doll.gd decides what a click or a drop means.

signal clicked(slot: int, button: int)
signal item_dropped(slot: int, item: Item)

const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")

var slot: int = Equipment.Slot.NONE
## (item, slot) -> bool. Set by the paper doll; without it nothing can be dropped here.
var can_accept: Callable = Callable()
## () -> bool. Set by the paper doll: false in a read-only preview, so the worn item cannot be dragged out.
var can_drag: Callable = Callable()
## One cell wide: shows two letters instead of a name (the tooltip has the full text).
var compact := false

@onready var _icon: TextureRect = %Icon
@onready var _label: Label = %Label
@onready var _lock: Label = %Lock

var _item: Item = null
var _locked: bool = false
var _selected: bool = false
## While a bag item is dragged over this cell: 0 = none, 1 = it can be equipped here (green), -1 = it cannot (red).
const UnitView = preload("res://ui/hud/unit_view.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const LABEL_FONT := 12

var _drop_hint: int = 0

func _ready() -> void:
	_label.add_theme_font_size_override("font_size", LABEL_FONT)
	_refresh()

func set_slot(p_slot: int) -> void:
	slot = p_slot
	if is_node_ready():
		_refresh()

func show_contents(item: Item, locked: bool) -> void:
	_item = item
	_locked = locked
	if is_node_ready():
		_refresh()

## Highlights the cell (used for the ring slot that the next ring will replace).
func set_selected(value: bool) -> void:
	_selected = value
	if is_node_ready():
		_refresh()

func _refresh() -> void:
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF if compact else TextServer.AUTOWRAP_WORD_SMART
	_icon.texture = _item.icon if _item != null else null
	_label.text = _label_text()
	_label.modulate.a = 1.0 if _item != null else 0.5
	queue_redraw()
	_lock.visible = _locked
	modulate.a = 0.55 if _locked else 1.0
	tooltip_text = _tooltip()
	if _selected:
		add_theme_stylebox_override("panel", _selected_style())
	else:
		remove_theme_stylebox_override("panel")

## A worn item shows its name (nothing when it has an icon), as stacked short words in a one-cell slot; the tooltip has the full
## name. An empty slot shows its own name, or a short word in a one-cell slot ("Ring 1" -> "RING").
func _label_text() -> String:
	# A locked slot shows only the lock overlay, not its own name.
	if _locked:
		return ""
	if _item != null:
		if _item.icon != null:
			return ""
		return UnitView._short(_item.display_name) if compact else UnitView.slot_name(_item.display_name)
	return String(UnitView.SLOT_SHORT.get(slot, "")) if compact else Equipment.slot_label(slot)

## Gap between the slot edge and a worn item's box.
const EQUIPPED_INSET := 4.0

## The worn item as a box that fills its slot, inset by EQUIPPED_INSET on every side. One rule for every slot,
## whatever the item's bag footprint: the box is as tall and wide as the slot allows (Head and Torso set the look).
func _draw() -> void:
	if _item != null:
		var rect := Rect2(Vector2(EQUIPPED_INSET, EQUIPPED_INSET), size - Vector2(EQUIPPED_INSET, EQUIPPED_INSET) * 2.0)
		draw_rect(rect, Palette.INK)
		draw_rect(rect.grow(-2.0), Palette.PANEL)
	if _drop_hint != 0:
		var tint := Palette.HP_GREEN if _drop_hint > 0 else Palette.HP_RED
		tint.a = 0.45
		draw_rect(Rect2(Vector2.ZERO, size), tint)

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

func _selected_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Palette.PANEL
	sb.border_color = Palette.INK
	sb.set_border_width_all(4)
	sb.set_content_margin_all(6)
	return sb

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		Sound.play(&"ui_click")
		clicked.emit(slot, event.button_index)
		accept_event()

# Drag source: the worn item, to put it back in the bag. Data is {"item": Item, "slot": int}.
func _get_drag_data(_at_position: Vector2) -> Variant:
	if _item == null or _locked or not can_drag.is_valid() or not can_drag.call():
		return null
	var preview := Label.new()
	preview.text = _item.display_name
	set_drag_preview(preview)
	return {"item": _item, "slot": slot}

# Drop target. Drag data is {"item": Item} from the bag; an item still worn (it has a "slot") is not equipped again.
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not (data is Dictionary) or not data.has("item") or not (data["item"] is Item) or data.has("slot"):
		return false
	var ok: bool = can_accept.is_valid() and can_accept.call(data["item"], slot)
	_set_drop_hint(1 if ok else -1)
	return ok

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	_set_drop_hint(0)
	item_dropped.emit(slot, data["item"])
