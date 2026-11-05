extends VBoxContainer
## The gear counter a shop and a campfire share: a tab per party member, the catalog for that member, and a Gear
## button that opens the equipment window with the stash. The catalog works on RunState.party and RunState.bag
## directly; the window edits lightweight Units, whose gear is copied back to the member under its class limits.

const CatalogPanel = preload("res://ui/inventory/catalog_panel.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Unit = preload("res://scripts/battle/unit.gd")

## RunState.gold changed (a buy, a sale, a combine).
signal gold_changed

var panel: CatalogPanel
var _members: Array = []
var _member := 0
var _member_row: HBoxContainer
var _window
var _units: Array[Unit] = []

## can_buy false (a campfire): combine only, from parts in hand. `window` is the screen's equipment window. Call once.
func setup(depth: int, can_buy: bool, window) -> void:
	_members = RunState.party.filter(func(m) -> bool: return m.current_hp > 0) if RunState.party.any(func(m) -> bool: return m.current_hp > 0) else RunState.party
	add_theme_constant_override("separation", 6)
	_member_row = HBoxContainer.new()
	add_child(_member_row)
	var group := ButtonGroup.new()
	for i in _members.size():
		var b := Button.new()
		b.text = Classes.name_of(_members[i])
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = i == 0
		b.pressed.connect(_pick.bind(i))
		_member_row.add_child(b)
	var gear := Button.new()
	gear.text = "Gear and stash"
	gear.pressed.connect(_open_window)
	gear.disabled = _members.is_empty()
	_member_row.add_child(gear)
	panel = CatalogPanel.new()
	add_child(panel)
	for s: Signal in [panel.bought, panel.combined, panel.sold]:
		s.connect(func(_item: Item) -> void: _sync_gold())
	panel.open(ShopLogic.stock(depth), _members[0] if not _members.is_empty() else null, RunState.bag, RunState.gold, can_buy)
	_window = window
	_window.equipment_changed.connect(_write_back)
	_window.unit_requested.connect(func(u: Unit) -> void: _window.open(u, RunState.bag, true, true))
	_window.closed.connect(func() -> void:
		_member_row.visible = true
		panel.visible = true
		if not _members.is_empty():
			panel.set_unit(_members[_member]))

func _pick(i: int) -> void:
	_member = i
	panel.set_unit(_members[i])

func _sync_gold() -> void:
	RunState.gold = panel.gold
	gold_changed.emit()

## Fresh Units each time, so the window never shows gear the catalog has since changed.
func _open_window() -> void:
	if _members.is_empty():
		return
	_units.clear()
	for m in _members:
		var u := Unit.new(m.unit_data, Unit.Side.PLAYER, Vector2i.ZERO)
		for slot in Equipment.ALL_SLOTS:
			u.equipment.unequip(slot)
		Classes.apply_to_unit(u, Classes.id_of(m))
		for slot in Equipment.ALL_SLOTS:
			var worn: Item = m.equipment.get_item(slot)
			if worn != null:
				u.equipment.force_place(worn, slot)
		u.hp = clampi(m.current_hp, 1, u.max_hp)
		_units.append(u)
	# The catalog edits the members and the window edits these copies: only one may take input at a time.
	_member_row.visible = false
	panel.visible = false
	_window.set_party(_units)
	_window.open(_units[_member], RunState.bag, true, true)

func _write_back(u: Unit) -> void:
	var i := _units.find(u)
	if i >= 0:
		_members[i].equipment = Classes.rebuild_worn(_members[i], u)
