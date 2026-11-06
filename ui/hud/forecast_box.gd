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
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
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
	custom_minimum_size = Vector2(460, 0) if aim else Vector2(702, 136)
	_hit.visible = not aim
	_dmg.visible = not aim and not bool(fc.get("no_damage", false))   # the hover box is just the name and the prompt; an item's active says what it does in the foot
	_title_sep.visible = not aim   # line between the action name and its numbers
	_crit.visible = not aim
	_hp.visible = false   # the target panel already shows the target's HP
	_hit.text = String(fc.get("chance_text", ""))
	_crit.visible = false   # a crit is always a 20: the hit roll's card says so
	_dmg.text = "DMG %d" % int(fc["dmg_min"]) if int(fc["dmg_min"]) == int(fc["dmg_max"]) else "DMG %d-%d" % [int(fc["dmg_min"]), int(fc["dmg_max"])]
	var lockable := bool(fc.get("lockable", false))
	_lock_row.visible = lockable and aim
	# Aiming: the prompt. Target picked: why the numbers are what they are (Rules.explain) and any warning.
	# Advantage and Disadvantage get their own colour, a line per source, above everything else that moved the numbers.
	var foot: Array[String] = []
	var up: Array[String] = []
	var down: Array[String] = []
	for line in String(fc["foot"]).split("\n", false):
		if line.begins_with("Advantage: "):
			up.append("\u25b2 " + line)
		elif line.begins_with("Disadvantage: "):
			down.append("\u25bc " + line)
		else:
			foot.append(line)
	if not up.is_empty() and not down.is_empty():
		foot.push_front("They cancel out")
	_advantage.text = "\n".join(up)
	_advantage.visible = not up.is_empty()
	_disadvantage.text = "\n".join(down)
	_disadvantage.visible = not down.is_empty()
	if int(fc["extra_targets"]) > 0:
		foot.append("+%d MORE" % int(fc["extra_targets"]))
	_foot.text = "\n".join(foot)
	_foot.visible = _foot.text != ""
	_sep.visible = _foot.visible or _advantage.visible or _disadvantage.visible   # line between the numbers and what moved them
	visible = true

func _edge_label(color: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", color)
	l.visible = false
	_sep.get_parent().add_child(l)
	_sep.get_parent().move_child(l, _foot.get_index())
	return l

func hide_forecast() -> void:
	visible = false
	_last = {}

func _refresh_lock() -> void:
	_lock_tile.set_pressed_no_signal(not _lock_on_unit)
	_lock_unit.set_pressed_no_signal(_lock_on_unit)
	_lock_unit.disabled = not _unit_available

static func _pct(v: int) -> String:
	return "--" if v < 0 else "%d%%" % v
