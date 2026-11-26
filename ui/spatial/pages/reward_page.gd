extends VBoxContainer
## Reward page of the spatial spoils panel (docs/ui/spatial_ui.md 4.3), beside the loot bundle: the gold found, the items
## (take one of the offer, or skip for a little gold; a boss gives all), each row saying where it went. Selecting a row unfolds
## its item card. Leave stays locked until the offer is settled, so a stray click cannot lose a reward (as reward_screen.gd).
## Rules stay in loot.gd; ScreenHost applies them.

signal chosen(action: StringName, data: Variant)   # &"take" item, &"skip", &"leave"
signal entry_selected(item)

var gold_found := 0          # set before the page enters the tree
var offer: Array = []        # items to choose one from
var given: Array = []        # items already taken (a boss's reward): [item, "where"]
var skip_gold := 0
var _picked = null
var _settled := false
var _list: VBoxContainer
var _take: Button
var _skip: Button
var _leave: Button
var _note: Label
var _where := {}             # item -> where it went

func _ready() -> void:
	add_theme_constant_override("separation", 6)
	var gold := Label.new()
	gold.text = "+%d gold" % gold_found
	add_child(gold)
	add_child(HSeparator.new())
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 2)
	add_child(_list)
	for pair in given:
		_where[pair[0]] = String(pair[1])
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.visible = false
	add_child(_note)
	add_child(HSeparator.new())
	var row := HBoxContainer.new()
	add_child(row)
	_take = _button(row, "Take", func() -> void:
		if _picked != null:
			chosen.emit(&"take", _picked))
	_skip = _button(row, "Skip %dg" % skip_gold, func() -> void: chosen.emit(&"skip", null))
	_leave = _button(self, "Leave", func() -> void: chosen.emit(&"leave", null))
	_settled = offer.is_empty()
	_redraw()

func _redraw() -> void:
	for c in _list.get_children():
		c.queue_free()
	for pair in given:
		_list.add_child(_row(pair[0]))
	for item in offer:
		_list.add_child(_row(item))
	_take.visible = not offer.is_empty()
	_skip.visible = not offer.is_empty()
	_take.disabled = _settled or _picked == null or _where.has(_picked)
	_skip.disabled = _settled
	_leave.disabled = not _settled

func _row(item) -> Control:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 24
	b.pressed.connect(func() -> void:
		_picked = item
		entry_selected.emit(item)
		_redraw())
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var name_label := Label.new()
	name_label.text = ("> " if item == _picked else "") + item.display_name
	name_label.clip_text = true
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(name_label)
	var where := Label.new()
	where.text = _where.get(item, "")
	where.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(where)
	if _settled and not _where.has(item):
		b.modulate = Color(1, 1, 1, 0.45)   # left behind
	return b

## ScreenHost says how a take went: where the item went ("Mira", "bag"), or why it could not ("" + reason).
func took(item, where: String, why := "") -> void:
	if where == "":
		_note.text = why
		_note.visible = true
		return
	_note.visible = false
	_where[item] = where
	_settled = true
	_redraw()

func skipped() -> void:
	_settled = true
	_redraw()

func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = text.length() > 2   # a long label must not widen the page past the frame (an arrow keeps its glyph)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
