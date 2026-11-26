extends VBoxContainer
## Gear page of the spatial inventory panel (docs/ui/spatial_ui.md 4.5), beside the member it belongs to: the member switch,
## the two weapon slots, the 3 x 2 main grid, the dim backpack row, then the party bag (paged). Click to pick an item (its
## card unfolds under the panel), click a slot to put it there; "To bag" takes it off. Clicks, not drags: drags through the
## tilt are the design's open risk. Every move goes through equipment.gd / inventory.gd; a refused move shows their reason.
## Works on the exploration Units (ScreenHost copies the gear back to the members on close, as the equipment window did).

const MemberFooter = preload("res://ui/spatial/pages/member_footer.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const Icons = preload("res://ui/shared/icons.gd")
const BAG_ROWS := 4
const CELL_H := 40

signal chosen(action: StringName, data: Variant)   # &"close", &"stats", &"skills"
signal entry_selected(item)                         # unfold its card (null: fold)
signal member_cycle(by: int)

var unit = null              # Unit whose gear this is
var bag = null               # Inventory (RunState.bag)
## In a fight (owner, 2026-11-17: the fight's bag is this panel too): the Battle. Moves go through it, 1 AP each; weapon onto
## weapon is the swap; no bag, items can't change hands. Null while exploring.
var fight = null
## false: only to look at (another unit, or not this unit's turn). Picking still unfolds the card.
var editable := true
var _fight_note: Label
var _picked_slot := Equipment.Slot.NONE
var _picked_bag = null       # Item picked in the bag
var _page := 0
var _name: Label
var _grid_holder: VBoxContainer
var _bag_list: VBoxContainer
var _bag_head: Label
var _note: Label
var _to_bag: Button

func _ready() -> void:
	add_theme_constant_override("separation", MemberFooter.SEPARATION)
	var who := HBoxContainer.new()
	add_child(who)
	_button(who, "<", func() -> void: member_cycle.emit(-1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_name = Label.new()
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.clip_text = true
	who.add_child(_name)
	_button(who, ">", func() -> void: member_cycle.emit(1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_grid_holder = VBoxContainer.new()
	_grid_holder.add_theme_constant_override("separation", 4)
	add_child(_grid_holder)
	add_child(HSeparator.new())
	var head := HBoxContainer.new()
	add_child(head)
	_bag_head = Label.new()
	_bag_head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bag_head.clip_text = true   # must not widen the page past the frame
	head.add_child(_bag_head)
	_button(head, "<", func() -> void: _turn(-1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_button(head, ">", func() -> void: _turn(1)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_bag_list = VBoxContainer.new()
	_bag_list.add_theme_constant_override("separation", 2)
	add_child(_bag_list)
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.visible = false
	add_child(_note)
	_fight_note = Label.new()
	_fight_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fight_note.visible = false
	add_child(_fight_note)
	_to_bag = MemberFooter.action_row(self, "Remove", _send_to_bag)   # into the bag
	MemberFooter.build(self, &"gear", chosen.emit)   # each has its own panel (owner, 2026-11-17)
	refresh()

## Another member (the panel moves to them): their gear, nothing picked.
func set_unit(u) -> void:
	unit = u
	_picked_slot = Equipment.Slot.NONE
	_picked_bag = null
	entry_selected.emit(null)
	refresh()

func refresh() -> void:
	if unit == null:
		return
	_name.text = unit.unit_name
	for c in _grid_holder.get_children():
		c.queue_free()
	_grid_holder.add_child(_slot_row(Equipment.WEAPON_SLOTS, 2))
	_grid_holder.add_child(_slot_row(Equipment.MAIN_SLOTS.slice(0, 3), 3))
	_grid_holder.add_child(_slot_row(Equipment.MAIN_SLOTS.slice(3, 6), 3))
	var back := _slot_row(Equipment.BACK_SLOTS, 3)
	back.modulate = Color(1, 1, 1, 0.6)   # the backpack is carried, not worn
	_grid_holder.add_child(back)
	var items: Array = bag.items() if bag != null else []
	var pages := maxi(1, ceili(float(items.size()) / BAG_ROWS))
	_page = clampi(_page, 0, pages - 1)
	_bag_head.text = "Bag %d/%d" % [_page + 1, pages] if pages > 1 else "Bag"
	for c in _bag_list.get_children():
		c.queue_free()
	for i in range(_page * BAG_ROWS, mini(items.size(), (_page + 1) * BAG_ROWS)):
		_bag_list.add_child(_bag_row(items[i]))
	_to_bag.disabled = _picked_slot == Equipment.Slot.NONE
	# A fight: no bag (items can't change hands); the cost of a move said; not editable, no Remove row.
	var in_fight := fight != null
	_bag_head.get_parent().visible = not in_fight
	_bag_list.visible = not in_fight
	_to_bag.visible = not in_fight   # its own row: the footer (other pages, Close) always shows
	_fight_note.visible = in_fight
	if in_fight:
		_fight_note.text = "1 AP a move. Items can't change hands in a fight." if editable else "Only to look at: gear changes on its own turn."

func _slot_row(slots: Array, cols: int) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	for slot: int in slots:
		var item = unit.equipment.get_item(slot)
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.button_pressed = slot == _picked_slot
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, CELL_H)
		b.clip_text = true
		b.expand_icon = true
		if item != null and Icons.item_icon(item) != null:
			b.icon = Icons.item_icon(item)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			if Icons.is_glyph(b.icon):   # a gear glyph: 1x and ink; a picked (ink) cell shows it in parchment
				b.expand_icon = false
				for state in ["icon_normal_color", "icon_hover_color", "icon_focus_color", "icon_disabled_color"]:
					b.add_theme_color_override(state, Color("2f2620"))
				for state in ["icon_pressed_color", "icon_hover_pressed_color"]:
					b.add_theme_color_override(state, Color("f8f2df"))
		else:
			# An empty main or backpack cell stays blank (dimmed below): clipped slot names read as noise. Weapons keep theirs.
			b.text = UnitView._short(item.display_name) if item != null else (Equipment.slot_label(slot) if Equipment.is_weapon_slot(slot) else "")
		if item == null:
			b.modulate = Color(1, 1, 1, 0.5)
		b.pressed.connect(_slot_pressed.bind(slot))
		h.add_child(b)
	return h

func _bag_row(item) -> Control:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = ("> " if item == _picked_bag else "") + item.display_name + (" x%d" % item.count if item.count > 1 else "")
	b.pressed.connect(func() -> void:
		_picked_slot = Equipment.Slot.NONE
		_picked_bag = item
		_say("")
		entry_selected.emit(item)
		refresh())
	return b

## First click picks; a second click on another slot moves the picked item there (from a slot or from the bag).
func _slot_pressed(slot: int) -> void:
	if fight != null:
		_fight_slot_pressed(slot)
		return
	if _picked_bag != null:
		var r = unit.equipment.try_equip(_picked_bag, slot)
		if r.ok:
			bag.remove(_picked_bag)
			for d in r.displaced:   # what was there goes to the bag
				bag.add(d)
			_picked_bag = null
			_say("")
			entry_selected.emit(null)
		else:
			_say(r.reason)
		refresh()
		return
	if _picked_slot != Equipment.Slot.NONE and _picked_slot != slot:
		var r = unit.equipment.move(_picked_slot, slot)
		_say("" if r.ok else r.reason)
		_picked_slot = Equipment.Slot.NONE
		entry_selected.emit(null)
		refresh()
		return
	if _picked_slot == slot:
		_picked_slot = Equipment.Slot.NONE   # second click on the same slot: put it down
		entry_selected.emit(null)
	elif unit.equipment.get_item(slot) != null:
		_picked_slot = slot
		entry_selected.emit(unit.equipment.get_item(slot))
	_say("")
	refresh()

## In a fight: pick, then a second slot moves it through the battle (1 AP); weapon onto weapon swaps. Not editable: look only.
func _fight_slot_pressed(slot: int) -> void:
	if not editable or _picked_slot == Equipment.Slot.NONE or _picked_slot == slot:
		if _picked_slot == slot:
			_picked_slot = Equipment.Slot.NONE
			entry_selected.emit(null)
		elif unit.equipment.get_item(slot) != null:
			_picked_slot = slot
			entry_selected.emit(unit.equipment.get_item(slot))
		refresh()
		return
	var from := _picked_slot
	_picked_slot = Equipment.Slot.NONE
	entry_selected.emit(null)
	var ok: bool
	if Equipment.is_weapon_slot(from) and Equipment.is_weapon_slot(slot):
		ok = fight.swap_weapons(unit)
		_say("" if ok else "Can't swap now: not enough AP, or no weapon to swap.")
	else:
		ok = fight.move_item(unit, from, slot)
		_say("" if ok else "Can't move it now: not enough AP, or it doesn't fit there.")
	refresh()

func _send_to_bag() -> void:
	if _picked_slot == Equipment.Slot.NONE:
		return
	var item = unit.equipment.get_item(_picked_slot)
	if item == null or not bag.can_add(item):
		_say("The bag is full.")
		return
	unit.equipment.unequip(_picked_slot)
	bag.add(item)
	_picked_slot = Equipment.Slot.NONE
	entry_selected.emit(null)
	_say("")
	refresh()

func _turn(by: int) -> void:
	_page += by
	refresh()

func _say(text: String) -> void:
	_note.text = text
	_note.visible = text != ""

func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = text.length() > 2
	b.pressed.connect(action)
	parent.add_child(b)
	return b
