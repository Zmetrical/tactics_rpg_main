extends VBoxContainer
## Skills page of its own spatial panel (owner, 2026-11-17: "each has its own", like the gear panel), beside the member it
## belongs to: the member switch, memory (the skills this unit carries into fights) as hotbar cells with empty cells for
## free memory, then every learned skill. Click a cell: its skill card unfolds under the panel; Memorize / Forget acts on it.
## Opened by SKL (docs/ui/hud_style_rules.md 5). The footer goes to the other two panels.

const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const MemberFooter = preload("res://ui/spatial/pages/member_footer.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Icons = preload("res://ui/shared/icons.gd")
const CELL := Vector2(44, 44)   # a hotbar cell: a skill's slot looks the same everywhere

signal chosen(action: StringName, data: Variant)   # &"close", &"gear", &"stats"
signal entry_selected(tip)                          # a skill's tooltip dict to unfold as its card; {} folds it
signal member_cycle(by: int)

var unit = null   # Unit whose skills these are
## false: only to look at (another unit, or in a fight not its turn).
var editable := true
var _picked = null   # Ability picked
var _name: Label
var _memory_head: Label
var _memory_row: HFlowContainer
var _learned_row: HFlowContainer
var _disc_rows: VBoxContainer   # the unit's disciplines, their stat and rank (owner, 2026-11-19)
var _note: Label
var _act: Button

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
	_memory_head = Label.new()
	add_child(_memory_head)
	_memory_row = _flow()
	var disc_head := Label.new()
	disc_head.text = "Disciplines"
	add_child(disc_head)
	_disc_rows = VBoxContainer.new()
	_disc_rows.add_theme_constant_override("separation", 2)
	add_child(_disc_rows)
	var learned := Label.new()
	learned.text = "Learned"
	add_child(learned)
	_learned_row = _flow()
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.visible = false
	add_child(_note)
	_act = MemberFooter.action_row(self, "Memorize", _toggle)
	MemberFooter.build(self, &"skills", chosen.emit)
	refresh()

## Another member: their skills, nothing picked.
func set_unit(u) -> void:
	unit = u
	_picked = null
	entry_selected.emit({})
	refresh()

func refresh() -> void:
	if unit == null:
		return
	_name.text = unit.unit_name
	var memorized: Array = unit.memorized_skills()
	var used := 0
	for a in memorized:
		used += int(a.memory_cost)
	_memory_head.text = "Memory  %d/%d" % [used, unit.skill_slots]
	for c in _memory_row.get_children() + _learned_row.get_children():
		c.queue_free()
	for a in memorized:
		_memory_row.add_child(_cell(a))
	for _i in maxi(int(unit.skill_slots) - used, 0):
		_memory_row.add_child(_cell(null))   # free memory
	for a in unit.learned_skills():
		_learned_row.add_child(_cell(a))
	_refresh_disciplines()
	_act.disabled = _picked == null or not editable
	_act.text = "Forget" if _picked != null and unit.is_memorized(_picked) else "Memorize"

## One row per discipline the unit has trained: "RANGER   DEX +2   RANK 2" (as the old window's Skills page).
func _refresh_disciplines() -> void:
	for c in _disc_rows.get_children():
		_disc_rows.remove_child(c)
		c.queue_free()
	var ids: Array = unit.discipline_ranks.keys().filter(func(id) -> bool: return unit.discipline_rank(id) > 0)
	ids.sort_custom(func(x, y) -> bool: return unit.discipline_rank(x) > unit.discipline_rank(y) or (unit.discipline_rank(x) == unit.discipline_rank(y) and String(x) < String(y)))
	if ids.is_empty():
		var none := Label.new()
		none.text = "None trained yet"
		none.modulate = Color(1, 1, 1, 0.6)
		_disc_rows.add_child(none)
		return
	for id in ids:
		var stat := Discipline.stat_of(id)
		var row := Label.new()
		row.text = "%s   %s %+d   RANK %d" % [Discipline.display_name(id).to_upper(), Discipline.stat_letters(stat), unit.mod(stat), unit.discipline_rank(id)]
		row.clip_text = true
		_disc_rows.add_child(row)

## The discipline rows (tests).
func discipline_rows() -> Array:
	return _disc_rows.get_children().filter(func(c) -> bool: return c is Label and c.text.contains("RANK"))

func _cell(a) -> HotbarSlot:
	var slot := HotbarSlot.new()
	slot.setup(HotbarSlot.Kind.ACTION, CELL)
	if a == null:
		return slot
	# The skill's glyph, as on the hotbar. The tip carries only the glyph: no title, so no hover card (the side card shows it).
	slot.set_data({"id": 0, "short": UnitView._short(a.display_name), "usable": true,
			"tip": {"skill_icon": Icons.skill_icon(a), "skill_color": Icons.skill_color(a)}})
	slot.set_aiming(a == _picked)
	slot.picked.connect(func(_k: int) -> void: _pick(a))
	return slot

func _pick(a) -> void:
	_picked = null if _picked == a else a
	entry_selected.emit(AbilityText.tooltip(unit, _picked) if _picked != null else {})
	_say("")
	refresh()

## Memorize the picked skill, or take it out of memory.
func _toggle() -> void:
	if _picked == null:
		return
	if unit.is_memorized(_picked):
		unit.unmemorize(_picked)
		_say("%s taken out of memory." % _picked.display_name)
	elif unit.memorize(_picked):
		_say("%s memorized." % _picked.display_name)
	else:
		_say("%s needs %d free memory. Forget another skill first." % [_picked.display_name, _picked.memory_cost])
	refresh()

func _flow() -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 4)
	f.add_theme_constant_override("v_separation", 4)
	add_child(f)
	return f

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
