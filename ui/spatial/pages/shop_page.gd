extends VBoxContainer
## Shop page of the spatial trader panel (docs/ui/spatial_ui.md 4.2): gold, Buy / Sell, the buyer, a short paged list (tier,
## price; greyed when it cannot be bought or sold), the chosen entry's Buy or Sell button, Leave. Selecting a row asks for its
## item card (the panel unfolds it under the frame). Rules stay in shop_logic.gd; ScreenHost applies them.

const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Item = preload("res://scripts/inventory/item.gd")
const CatalogPanel = preload("res://ui/inventory/catalog_panel.gd")   # its TABS: the catalog's categories, in order
const PAGE_ROWS := 6

signal chosen(action: StringName, data: Variant)   # &"buy" item, &"sell" item, &"leave"
signal entry_selected(item)                         # unfold its card (null: fold)
signal member_picked(party_index: int)

var stock: Array = []        # ShopLogic.stock(depth), set before the page enters the tree
var deal = null              # one Item sold a quarter off until bought (a village shop), else null
var _selling := false
var _page := 0
var _picked = null           # Item
var _member := 0             # party index of the buyer / seller
var _gold: Label
var _buyer: Label
var _list: VBoxContainer
var _pager: Label
var _act: Button
var _tabs: Array[Button] = []
var _cat := 0                # index into the categories the stock has (buying)
var _cats: Array = []        # CatalogPanel.TABS rows with something in stock
var _cat_label: Label

func _ready() -> void:
	add_theme_constant_override("separation", 6)
	_gold = Label.new()
	add_child(_gold)
	var tabs := HBoxContainer.new()
	add_child(tabs)
	var group := ButtonGroup.new()
	for pair: Array in [[false, "Buy"], [true, "Sell"]]:
		var b := _button(tabs, String(pair[1]), _set_selling.bind(bool(pair[0])))
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = not bool(pair[0])
		_tabs.append(b)
	for tab: Array in CatalogPanel.TABS:
		if stock.any(func(it) -> bool: return (tab[1] as Array).has(it.category)):
			_cats.append(tab)
	var cats := HBoxContainer.new()
	add_child(cats)
	_button(cats, "<", func() -> void: _cycle_cat(-1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_cat_label = Label.new()
	_cat_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cat_label.clip_text = true   # a long name must not widen the page past the frame
	_cat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT   # clipped, it still reads from its start
	cats.add_child(_cat_label)
	_button(cats, ">", func() -> void: _cycle_cat(1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var who := HBoxContainer.new()
	add_child(who)
	_button(who, "<", func() -> void: _cycle_member(-1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_buyer = Label.new()
	_buyer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_buyer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buyer.clip_text = true
	who.add_child(_buyer)
	_button(who, ">", func() -> void: _cycle_member(1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_child(HSeparator.new())
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 2)
	add_child(_list)
	var paging := HBoxContainer.new()
	add_child(paging)
	_button(paging, "<", func() -> void: _turn(-1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_pager = Label.new()
	_pager.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pager.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paging.add_child(_pager)
	_button(paging, ">", func() -> void: _turn(1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_child(HSeparator.new())
	var row := HBoxContainer.new()
	add_child(row)
	_act = _button(row, "Buy", _act_pressed)
	_button(row, "Leave", func() -> void: chosen.emit(&"leave", null))
	_member = _first_member()
	refresh()

func member() -> int:
	return _member

## Everything from the run state again (after a buy, a sale, another buyer).
func refresh() -> void:
	_gold.text = "Gold %d" % RunState.gold
	var m = RunState.party[_member] if _member < RunState.party.size() else null
	_buyer.text = Classes.name_of(m) if m != null else "-"   # the tab says buying or selling; the profile opposite shows who
	_cat_label.text = String(_cats[_cat][0]) if not _selling and not _cats.is_empty() else "All they carry"
	_cat_label.get_parent().visible = true
	for c in _list.get_children():
		c.queue_free()
	var entries := _entries()
	var pages := maxi(1, ceili(float(entries.size()) / PAGE_ROWS))
	_page = clampi(_page, 0, pages - 1)
	_pager.text = "%d / %d" % [_page + 1, pages]
	for i in range(_page * PAGE_ROWS, mini(entries.size(), (_page + 1) * PAGE_ROWS)):
		_list.add_child(_row(entries[i]))
	if entries.is_empty():
		var none := Label.new()
		none.text = "Nothing to sell." if _selling else "Nothing for sale."
		_list.add_child(none)
	if _picked != null and not entries.has(_picked):
		_pick(null)
	_update_act()

func _entries() -> Array:
	if not _selling:
		if _cats.is_empty():
			return stock
		var want: Array = _cats[_cat][1]
		return stock.filter(func(it) -> bool: return want.has(it.category))
	var out: Array = []
	var m = RunState.party[_member] if _member < RunState.party.size() else null
	if m != null:
		for slot in Equipment.ALL_SLOTS:
			var item = m.equipment.get_item(slot)
			if item != null:
				out.append(item)
	for item in RunState.bag.items():
		out.append(item)
	return out

func _row(item) -> Control:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 24
	b.pressed.connect(_pick.bind(item))
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var name_label := Label.new()
	name_label.text = ("> " if item == _picked else "") + ("DEAL " if off(item) > 0 else "") + item.display_name
	name_label.clip_text = true
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(name_label)
	var price := Label.new()
	price.text = "%dg" % _price(item)   # the tier is on the item card: the name gets the room
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(price)
	if not _can(item):
		b.modulate = Color(1, 1, 1, 0.45)   # too dear, or no room: still selectable, its card says why
	return b

func _price(item) -> int:
	if _selling:
		return ShopLogic.sell_price(item)
	return ShopLogic.cost(item, _unit(), RunState.bag) - off(item)

func _can(item) -> bool:
	if _selling:
		return item.item_type != Item.ItemType.KEY
	return ShopLogic.can_buy(item, _unit(), RunState.bag, RunState.gold + off(item))

## What the deal takes off this item's price right now.
func off(item) -> int:
	if _selling or deal == null or item != deal:
		return 0
	return ShopLogic.cost(item, _unit(), RunState.bag) / 4

func _unit():
	return RunState.party[_member] if _member < RunState.party.size() else null

func _pick(item) -> void:
	_picked = item
	entry_selected.emit(item)
	for c in _list.get_children():
		c.queue_free()
	var entries := _entries()
	for i in range(_page * PAGE_ROWS, mini(entries.size(), (_page + 1) * PAGE_ROWS)):
		_list.add_child(_row(entries[i]))
	_update_act()

func _update_act() -> void:
	_act.text = ("Sell" if _selling else "Buy") + ("  %dg" % _price(_picked) if _picked != null else "")
	_act.disabled = _picked == null or not _can(_picked)

func _act_pressed() -> void:
	if _picked != null:
		chosen.emit(&"sell" if _selling else &"buy", _picked)

func _set_selling(on: bool) -> void:
	_selling = on
	_page = 0
	_pick(null)
	refresh()

func _cycle_cat(by: int) -> void:
	if _selling or _cats.is_empty():
		return
	_cat = posmod(_cat + by, _cats.size())
	_page = 0
	_pick(null)
	refresh()

func _turn(by: int) -> void:
	_page += by
	refresh()

func _cycle_member(by: int) -> void:
	var n := RunState.party.size()
	for step in n:
		var i := posmod(_member + by * (step + 1), n)
		if RunState.party[i].current_hp > 0 and not RunState.party[i].benched:
			_member = i
			break
	refresh()
	member_picked.emit(_member)

func _first_member() -> int:
	for i in RunState.party.size():
		if RunState.party[i].current_hp > 0 and not RunState.party[i].benched:
			return i
	return 0

func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = text.length() > 2   # a long label must not widen the page past the frame (an arrow keeps its glyph)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
