extends VBoxContainer
## Stats page of its own spatial panel (owner, 2026-11-17: "each has its own", like the gear panel), beside the member it
## belongs to: the member switch, HP / Armor / Barrier, the five ability mods, then AC, proficiency, speed, move, jump and
## charge time. Read only; every number has its meaning on hover. The footer goes to the other two panels.

const Rules = preload("res://scripts/battle/rules.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const StatusText = preload("res://ui/inventory/status_text.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const CELL := Vector2(44, 44)   # a hotbar cell, as every skill and status cell
const MemberFooter = preload("res://ui/spatial/pages/member_footer.gd")

const MODS: Array[String] = ["STR", "DEX", "CON", "INT", "WIS"]
const STATS: Array[String] = ["AC", "PROF", "SPD", "MOVE", "JUMP", "CT"]
const TIPS := {
	"STR": "Strength", "DEX": "Dexterity", "CON": "Constitution", "INT": "Intelligence", "WIS": "Wisdom",
	"AC": "Armor Class: how hard this unit is to hit.", "PROF": "Proficiency bonus.", "SPD": "Speed: how fast the turn meter fills.",
	"MOVE": "Movement: tiles per turn.", "JUMP": "Jump: tiles of height it can climb.", "CT": "Charge Time: this unit's place in the turn order.",
}

signal chosen(action: StringName, data: Variant)   # &"close", &"gear", &"skills"
signal member_cycle(by: int)
signal entry_selected(tip)   # a status cell's explanation, for the preview on the member's left; {} folds it

var unit = null
var _name: Label
var _vitals: GridContainer
var _mods: GridContainer
var _stats: GridContainer
## What is on the unit now (owner, 2026-11-19): Shred / Fracture stacks, statuses, item states (StatusText.entries).
var _status_row: HFlowContainer
var _status_none: Label
var _picked := -1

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
	_vitals = _grid(2)
	add_child(HSeparator.new())
	_mods = _grid(MODS.size())
	_stats = _grid(STATS.size())
	add_child(HSeparator.new())
	var head := Label.new()
	head.text = "Status"
	add_child(head)
	_status_none = Label.new()
	_status_none.text = "None"
	_status_none.modulate = Color(1, 1, 1, 0.6)
	add_child(_status_none)
	_status_row = HFlowContainer.new()
	_status_row.add_theme_constant_override("h_separation", 4)
	_status_row.add_theme_constant_override("v_separation", 4)
	add_child(_status_row)
	MemberFooter.build(self, &"stats", chosen.emit)
	refresh()

func set_unit(u) -> void:
	unit = u
	refresh()

func refresh() -> void:
	if unit == null:
		return
	_name.text = unit.unit_name
	var view: Dictionary = UnitView.build(unit)
	_fill(_vitals, [["HP", "%d/%d" % [int(view["hp"]), int(view["max_hp"])], "Hit points."],
			["ARMOR", String(view.get("armor_text", str(view["armor"]))), "Cuts physical hits."],
			["BARRIER", String(view.get("barrier_text", str(view["barrier"]))), "Cuts magical hits."]], true)
	var mods: Array = []
	for k in MODS.size():
		mods.append([MODS[k], "%+d" % int(unit.mods[k]), TIPS[MODS[k]]])
	_fill(_mods, mods, false)
	var values := [str(Rules.armor_class(unit)), "+%d" % unit.prof, str(unit.spd), str(unit.move_range), str(unit.jump), str(unit.ct)]
	var stats: Array = []
	for k in STATS.size():
		stats.append([STATS[k], values[k], TIPS[STATS[k]]])
	_fill(_stats, stats, false)
	_refresh_status()

## One cell per stack, status and item state on the unit, its count in the corner; a click opens its explanation.
func _refresh_status() -> void:
	for c in _status_row.get_children():
		_status_row.remove_child(c)
		c.queue_free()
	var rows := StatusText.entries(unit)
	_status_none.visible = rows.is_empty()
	_status_row.visible = not rows.is_empty()
	for d: Dictionary in rows:
		var slot := HotbarSlot.new()
		slot.setup(HotbarSlot.Kind.ACTION, CELL)
		slot.accent = d.get("accent", Palette.INK)
		slot.set_data(d)
		var tip: Dictionary = d.get("tip", {})
		var index := int(d.get("id", 0))
		slot.picked.connect(func(_k: int) -> void:
			_picked = -1 if _picked == index else index
			entry_selected.emit(tip if _picked == index else {}))
		_status_row.add_child(slot)

## The status cells (tests).
func status_cells() -> Array:
	return _status_row.get_children() if _status_row.visible else []

## Rows of [caption, value, tip]. side_by_side: caption then value on one row; else captions over values in columns.
func _fill(grid: GridContainer, rows: Array, side_by_side: bool) -> void:
	for c in grid.get_children():
		c.queue_free()
	if side_by_side:
		for r: Array in rows:
			grid.add_child(_label(r[0], r[2], HORIZONTAL_ALIGNMENT_LEFT))
			grid.add_child(_label(r[1], r[2], HORIZONTAL_ALIGNMENT_RIGHT))
		return
	for r: Array in rows:
		grid.add_child(_label(r[0], r[2], HORIZONTAL_ALIGNMENT_CENTER))
	for r: Array in rows:
		grid.add_child(_label(r[1], r[2], HORIZONTAL_ALIGNMENT_CENTER))

func _label(text: String, tip: String, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = text
	l.tooltip_text = tip
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	l.horizontal_alignment = align
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _grid(columns: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = columns
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 4)
	add_child(g)
	return g

func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = text.length() > 2
	b.pressed.connect(action)
	parent.add_child(b)
	return b
