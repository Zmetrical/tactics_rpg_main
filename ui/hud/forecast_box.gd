extends PanelContainer
## Attack preview. It uses the same frame, size (702x136) and slot as the battle log box, so the bottom-center
## text box looks the same whether it is showing the preview or the log. Shows: ability name, HIT / CRIT, damage range and
## the target's projected HP. Display only. The target's own panel (bars, rings) sits beside its
## sprite; this box only carries the numbers for the attack about to be confirmed.
## Data comes from UnitView.forecast() (target picked) or UnitView.aim_forecast() (ability selected, no target yet);
## an empty dictionary hides the box.
## Charged casts also get a TILE / UNIT button row at the bottom: TILE (the cast hits whatever stands there when it lands) or
## UNIT (the cast follows the unit). The box only displays the choice and reports presses; battle_view owns the
## state and pushes it back with set_lock().

const Palette = preload("res://ui/theme/gbc_palette.gd")

## The player pressed TILE (false) or UNIT (true).
signal lock_mode_changed(lock_on_unit: bool)
## The player pressed WIND: Overwound Spring's wind-up on (true) or off.
signal wind_changed(on: bool)

const EffectChip = preload("res://ui/hud/effect_chip.gd")
## Where the effect chips go: the hotbar's strip on top of the tab (BattleUI sets it). Null: no chips.
var chip_strip: HBoxContainer = null
@onready var _title: Label = %FcTitle
@onready var _hit: Label = %FcHit
@onready var _dmg: Label = %FcDmg
@onready var _crit: Label = %FcCrit
@onready var _title_sep: HSeparator = %TitleSep
@onready var _hp: Label = %FcHp
@onready var _foot: Label = %FcFoot
@onready var _sep: HSeparator = %FcSep
@onready var _lock_row: HBoxContainer = %LockRow
@onready var _lock_tile: Button = %LockTile
@onready var _lock_unit: Button = %LockUnit

var _lock_on_unit := false
var _wind: Button   # Overwound Spring's wind-up, in the lock row; shown only for a wearer
var _wind_available := false
var _unit_available := true   # false: no unit on the picked tile, so UNIT can't be chosen
var _last: Dictionary = {}
var _advantage: Label
var _disadvantage: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS   # hover shows the full roll (tooltip_text)
	visible = false
	_build_rows()
	_advantage = _edge_label(Palette.ACCENT)
	_disadvantage = _edge_label(Palette.HP_RED)
	var group := ButtonGroup.new()   # exactly one of TILE / UNIT is always down
	_lock_tile.button_group = group
	_lock_unit.button_group = group
	_lock_tile.pressed.connect(func() -> void: lock_mode_changed.emit(false))
	_lock_unit.pressed.connect(func() -> void: lock_mode_changed.emit(true))
	_wind = Button.new()
	_wind.toggle_mode = true
	_wind.text = "WIND"
	_wind.tooltip_text = "Overwound Spring: more ticks for more damage. A hit while it charges loses the bonus. Key: K"
	_wind.focus_mode = Control.FOCUS_NONE
	_wind.visible = false
	_lock_row.add_child(_wind)
	_wind.toggled.connect(func(on: bool) -> void: wind_changed.emit(on))
	_refresh_lock()

## Whether the WIND button shows (the caster wears Overwound Spring), and whether it is down.
func set_wind(available: bool, on: bool) -> void:
	_wind_available = available
	_wind.visible = available
	_wind.set_pressed_no_signal(on)

## What the lock buttons show. unit_available = false greys UNIT out (a unit lock needs a unit on the tile).
func set_lock(on_unit: bool, unit_available := true) -> void:
	_lock_on_unit = on_unit
	_unit_available = unit_available
	_refresh_lock()
	if visible and not _last.is_empty():
		show_forecast(_last)   # the footer line follows the choice

func show_forecast(fc: Dictionary) -> void:
	if fc.is_empty():
		hide_forecast()
		return
	_last = fc
	# A tiered spell wears its tier in the title ("CHAIN ARC T2"); weapons and untiered abilities show just the name.
	var title := String(fc["ability"]).to_upper()
	if bool(fc.get("tiered", false)):
		title += " T%d" % int(fc.get("tier", 1))
	_title.text = title
	# Ability selected, no target yet ("aim"): the small box with the damage range, the prompt and (charged casts) the
	# TILE / UNIT choice. Target picked: the log-sized box with one number per row (chance, crit, damage), nothing else.
	var aim := bool(fc.get("aim", false))
	_hit.visible = not aim
	_dmg.visible = not aim and not bool(fc.get("no_damage", false))   # the hover box is just the name and the prompt; an item's active says what it does in the foot
	_title_sep.visible = false   # two columns: no rule between the name and its numbers
	_crit.visible = not aim
	_hp.visible = false   # the target panel already shows the target's HP
	_hit.text = String(fc.get("chance_text", ""))
	_crit.visible = false   # a crit is always a 20: the hit roll's card says so
	_dmg.text = "DMG %d" % int(fc["dmg_min"]) if int(fc["dmg_min"]) == int(fc["dmg_max"]) else "DMG %d-%d" % [int(fc["dmg_min"]), int(fc["dmg_max"])]
	var lockable := bool(fc.get("lockable", false))
	_lock_row.visible = lockable and aim
	# Three one-line rows (owner, 2026-11-17): the action, the roll, the damage. Aiming, no target yet: the action and the
	# prompt. Everything that moved the numbers is an effect chip on top of the tab, its full text on hover.
	var lines: Array[String] = []
	for line in String(fc["foot"]).split("\n", false):
		lines.append(line)
	# One line, as a rule (owner, 2026-11-17): the action, the chance, the damage. The full roll is on hover.
	var chance := ""
	var pct := RegEx.create_from_string("\\d+%").search(_hit.text)
	if pct != null:
		chance = pct.get_string()
	var one := [title]
	if aim:
		if lines.size() > 0:
			one.append(String(lines[0]).to_upper())   # the prompt
		lines = []
	else:
		if chance != "":
			one.append(chance)
		if _dmg.visible:
			one.append(_dmg.text)
	_title.text = "   ".join(one)
	tooltip_text = "\n".join([title, _hit.text, _dmg.text]) if not aim else title
	_hit.visible = false
	_dmg.visible = false
	var has_up := lines.any(func(l: String) -> bool: return l.begins_with("Advantage: "))
	var has_down := lines.any(func(l: String) -> bool: return l.begins_with("Disadvantage: "))
	if has_up and has_down:
		lines.push_front("They cancel out")
	lines.sort_custom(func(a: String, b: String) -> bool: return _chip_rank(a) < _chip_rank(b))
	if int(fc["extra_targets"]) > 0:
		lines.append("+%d more targets" % int(fc["extra_targets"]))
	# Chips only for what matters to this attack; the rest goes on the line's hover, under the roll.
	var chips: Array[String] = []
	var rest: Array[String] = []
	for line in lines:
		(chips if EffectChip.important(line) else rest).append(line)
	_set_chips(chips)
	if not rest.is_empty():
		tooltip_text += "\n" + "\n".join(rest)
	_advantage.visible = false
	_disadvantage.visible = false
	_foot.visible = false
	_sep.visible = false
	visible = true

func _edge_label(color: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", color)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.visible = false
	_foot.get_parent().add_child(l)
	_foot.get_parent().move_child(l, _foot.get_index())
	return l

## Three one-line rows in the tab: the action, the roll, the damage. No wrapping, so nothing clips vertically; a row too
## long ends in dots. The separators and the reason lines give way to the effect chips.
func _build_rows() -> void:
	var rows: VBoxContainer = _title.get_parent()
	rows.add_theme_constant_override("separation", 1)   # 17 px labels + 1: the tab's 18 px pitch (Hotbar.TAB_LINE_H)
	var numbers: VBoxContainer = _hit.get_parent()
	numbers.add_theme_constant_override("separation", 1)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT   # like the log line: the tab reads the same either way
	for l: Label in [_title, _hit, _dmg]:
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_sep.visible = false
	_sep.visible = false

## The line (tests): one label, the tab's one line.
func row_labels() -> Array:
	return [_title]

## Advantage first, then Disadvantage, then the rest in their order.
func _chip_rank(line: String) -> int:
	if line.begins_with("Advantage: "):
		return 0
	if line.begins_with("Disadvantage: "):
		return 1
	return 2

func _set_chips(lines: Array[String]) -> void:
	if chip_strip == null:
		return
	for c in chip_strip.get_children():
		chip_strip.remove_child(c)
		c.queue_free()
	for line in lines:
		chip_strip.add_child(EffectChip.make(line))

func hide_forecast() -> void:
	visible = false
	_last = {}
	_set_chips([])

func _refresh_lock() -> void:
	_lock_tile.set_pressed_no_signal(not _lock_on_unit)
	_lock_unit.set_pressed_no_signal(_lock_on_unit)
	_lock_unit.disabled = not _unit_available

static func _pct(v: int) -> String:
	return "--" if v < 0 else "%d%%" % v
