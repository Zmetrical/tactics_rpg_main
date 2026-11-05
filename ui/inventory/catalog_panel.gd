extends VBoxContainer
## The shop and campfire catalog: category tabs, a list, and the selected item's recipe tree (what it builds from,
## what it builds into) with Buy, Combine and "Buy missing and combine". can_buy false (a campfire) hides buying and
## selling, and Combine needs every part in hand. The panel runs the rules (ShopLogic, Recipes) on the unit and stash
## it was opened with and keeps the gold; listen to its signals and read `gold` after each.

signal bought(item: Item)
signal combined(item: Item)
signal sold(item: Item)

const Item = preload("res://scripts/inventory/item.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Catalog = preload("res://scripts/inventory/catalog.gd")
const Recipes = preload("res://scripts/inventory/recipes.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const C = Item.Category

## One tab per category, in the spec's catalog order. Weapon lines share the Weapons tab.
const TABS: Array[Array] = [
	["Consumables", [C.CONSUMABLE]], ["Attributes", [C.ATTRIBUTE]], ["Equipment", [C.EQUIPMENT]], ["Misc", [C.MISC]],
	["Accessories", [C.ACCESSORY]], ["Support", [C.SUPPORT]], ["Magical", [C.MAGICAL]], ["Armor", [C.ARMOR]],
	["Weapons", [C.WEAPONS, C.WEAPON_LINE]], ["Artifacts", [C.ARTIFACT]],
]
const LIST_W := 230.0
const DETAIL_W := 300.0
const LIST_H := 260.0

var gold := 0

var _stock: Array[Item] = []
var _unit = null
var _stash: Inventory = null
var _can_buy := false
var _tab := 0
var _selected: Item = null

var _tab_row: HBoxContainer
var _tab_buttons: Array[Button] = []
var _list: VBoxContainer
var _title: Label
var _stats: Label
var _tree: Label
var _buy: Button
var _combine: Button
var _buy_combine: Button
var _note: Label
var _sell_box: VBoxContainer
var _sell_list: VBoxContainer

func _init() -> void:
	add_theme_constant_override("separation", 6)
	_tab_row = HBoxContainer.new()
	_tab_row.add_theme_constant_override("separation", 2)
	add_child(_tab_row)
	var group := ButtonGroup.new()
	for i in TABS.size():
		var b := Button.new()
		b.text = TABS[i][0]
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(_on_tab.bind(i))
		_tab_row.add_child(b)
		_tab_buttons.append(b)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	add_child(body)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(LIST_W, LIST_H)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var detail := VBoxContainer.new()
	detail.custom_minimum_size.x = DETAIL_W
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(detail)
	_title = _label(detail, Palette.INK)
	_stats = _label(detail, Palette.ACCENT)
	_tree = _label(detail, Palette.INK_LIGHT)
	var buttons := HBoxContainer.new()
	detail.add_child(buttons)
	_buy = _button(buttons, _on_buy)
	_combine = _button(buttons, _on_combine)
	_buy_combine = _button(buttons, _on_buy_combine)
	_note = _label(detail, Palette.HP_RED)
	_sell_box = VBoxContainer.new()
	add_child(_sell_box)
	var sell_title := _label(_sell_box, Palette.INK)
	sell_title.text = "Sell (half price)"
	_sell_list = VBoxContainer.new()
	_sell_box.add_child(_sell_list)

## Shows `stock` for `unit` (its slots and the stash supply parts). can_buy false: combine only, from parts in hand.
func open(stock: Array[Item], unit, stash: Inventory, p_gold: int, can_buy: bool) -> void:
	_stock = stock
	_unit = unit
	_stash = stash
	gold = p_gold
	_can_buy = can_buy
	_sell_box.visible = can_buy
	visible = true
	_on_tab(_tab)

## Works on another unit's gear, keeping the stock and gold.
func set_unit(unit) -> void:
	_unit = unit
	_refresh()

func tab_count() -> int:
	return _tab_buttons.size()

## Shows `item`'s card and tree, switching to its tab.
func select(item: Item) -> void:
	for i in TABS.size():
		if (TABS[i][1] as Array).has(item.category):
			_tab = i
			_tab_buttons[i].button_pressed = true
			_fill_list()
	_selected = item
	_refresh()

func tree_text() -> String:
	return _tree.text

func buy_visible() -> bool:
	return _buy.visible or _buy_combine.visible

func sell_visible() -> bool:
	return _sell_box.visible

## Could the selected item be bought now (a basic outright, an upgrade as buy missing and combine)?
func can_buy_selected() -> bool:
	return _can_buy and _selected != null and ShopLogic.can_buy(_selected, _unit, _stash, gold)

func can_combine_selected() -> bool:
	return _selected != null and Recipes.can_combine(_selected, _unit, _stash, gold)

func press_buy() -> void:
	if _selected != null and _selected.recipe.is_empty():
		_on_buy()
	else:
		_on_buy_combine()

func press_combine() -> void:
	_on_combine()

func press_sell(item: Item) -> void:
	_on_sell(item)

# --- building ----------------------------------------------------------------

func _label(parent: Node, color: Color) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

func _button(parent: Node, on_press: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(on_press)
	parent.add_child(b)
	return b

func _on_tab(i: int) -> void:
	_tab = i
	_tab_buttons[i].button_pressed = true
	_fill_list()
	var shown := _in_tab(i)
	_selected = shown[0] if not shown.is_empty() else null
	_refresh()

func _in_tab(i: int) -> Array[Item]:
	var out: Array[Item] = []
	for item in _stock:
		if (TABS[i][1] as Array).has(item.category):
			out.append(item)
	return out

func _fill_list() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var shown := _in_tab(_tab)
	if shown.is_empty():
		_label(_list, Palette.INK_LIGHT).text = "Nothing here yet."
	for item in shown:
		var b := Button.new()
		b.text = "%s  %dg" % [item.display_name, item.total_price()]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(func() -> void:
			_selected = item
			_refresh())
		_list.add_child(b)

## "Builds from: Sun Amulet (have) + Warded Cloak + 353g" and "Builds into: ...", from the recipe data.
func _tree_lines(item: Item) -> String:
	var lines: Array[String] = []
	if not item.recipe.is_empty():
		var have := {}
		var missing := Recipes.missing(item, _unit, _stash) if _unit != null else item.recipe
		for part in item.recipe:
			have[part] = int(have.get(part, 0)) + 1
		for part in missing:
			have[part] = int(have.get(part, 0)) - 1
		var parts: Array[String] = []
		var shown := {}
		for part in item.recipe:
			var owned := int(have.get(part, 0)) - int(shown.get(part, 0)) > 0
			shown[part] = int(shown.get(part, 0)) + 1
			parts.append("%s %dg%s" % [part.display_name, part.total_price(), " (have)" if owned else ""])
		parts.append("%dg" % Recipes.fee(item))
		lines.append("Builds from: " + " + ".join(parts))
		for part in item.recipe:
			for sub in part.recipe:
				lines.append("  %s needs %s" % [part.display_name, sub.display_name])
	var into: Array[String] = []
	for up in Catalog.builds_into(item):
		into.append(up.display_name)
	if not into.is_empty():
		lines.append("Builds into: " + ", ".join(into))
	return "\n".join(lines)

func _refresh() -> void:
	_note.text = ""
	_fill_sell()
	var item := _selected
	_buy.visible = false
	_combine.visible = false
	_buy_combine.visible = false
	if item == null:
		_title.text = ""
		_stats.text = ""
		_tree.text = ""
		return
	_title.text = "%s  (%dg)" % [item.display_name, item.total_price()]
	var card := ItemText.tooltip(item)
	var lines: Array[String] = []
	for section: Dictionary in card.sections:
		for line in section.get("lines", []):
			if String(line) != "":
				lines.append(String(line))
	_stats.text = "\n".join(lines)
	_tree.text = _tree_lines(item)
	if item.recipe.is_empty():
		_buy.visible = _can_buy
		_buy.text = "Buy %dg" % ShopLogic.price_of(item)
		_buy.disabled = not can_buy_selected()
		return
	_combine.visible = true
	_combine.text = "Combine %dg" % Recipes.fee(item)
	_combine.disabled = not can_combine_selected()
	_buy_combine.visible = _can_buy
	_buy_combine.text = "Buy missing and combine %dg" % ShopLogic.cost(item, _unit, _stash)
	_buy_combine.disabled = not can_buy_selected()
	if not _can_buy and not Recipes.missing(item, _unit, _stash).is_empty():
		_note.text = "Parts can't be bought here."

func _fill_sell() -> void:
	for c in _sell_list.get_children():
		_sell_list.remove_child(c)
		c.queue_free()
	if not _can_buy or _unit == null:
		return
	var owned: Array[Item] = []
	for slot in Equipment.ALL_SLOTS:
		if _unit.equipment.get_item(slot) != null:
			owned.append(_unit.equipment.get_item(slot))
	owned.append_array(_stash.items())
	for item in owned:
		var b := Button.new()
		b.text = "%s  +%dg" % [item.display_name if item.count <= 1 else "%s x%d" % [item.display_name, item.count], ShopLogic.sell_price(item)]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(_on_sell.bind(item))
		_sell_list.add_child(b)

func _on_buy() -> void:
	if _selected == null or not _can_buy or not _selected.recipe.is_empty():
		return
	var after := ShopLogic.buy(_selected, _unit, _stash, gold)
	_finish(after, bought, "No gold or room for that.")

func _on_buy_combine() -> void:
	if _selected == null or not _can_buy:
		return
	var after := ShopLogic.buy(_selected, _unit, _stash, gold)
	_finish(after, bought, "No gold or room for that.")

func _on_combine() -> void:
	if _selected == null or _selected.recipe.is_empty():
		return
	var after := Recipes.combine(_selected, _unit, _stash, gold)
	_finish(after, combined, "Missing parts or gold.")

func _on_sell(item: Item) -> void:
	if not _can_buy:
		return
	var after := ShopLogic.sell(item, _unit, _stash, gold)
	if after != gold:
		gold = after
		_refresh()
		sold.emit(item)

## A refused action (gold unchanged) leaves everything as it was and says why.
func _finish(after: int, done: Signal, why: String) -> void:
	var item := _selected
	if after == gold:
		_refresh()
		_note.text = why
		return
	gold = after
	_refresh()
	done.emit(item)
