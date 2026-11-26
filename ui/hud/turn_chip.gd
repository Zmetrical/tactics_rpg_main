extends PanelContainer
## One chip in the turn order bar: marker, placeholder portrait, name, a strip of HP.
## Call set_entry() after the node is in the tree.

const Unit = preload("res://scripts/battle/unit.gd")
const UnitPortrait = preload("res://ui/shared/unit_portrait.gd")

const Palette = preload("res://ui/theme/gbc_palette.gd")

const RELEASE_COLOR := Palette.ACCENT
const HP_STRIP_H := 4

@onready var _marker: Label = %Marker
@onready var _portrait: UnitPortrait = %Portrait
@onready var _name_label: Label = %NameLabel

var _hp_fill: ColorRect = null

## Letters a chip's name holds at NAME_FONT (12 px a letter in a 104 px chip, inset). 8, so "Deserter" stays whole.
const NAME_CHARS := 8
const NAME_FONT := 16   # 16 like all HUD text (owner, 2026-11-19, docs/ui/hud_style_rules.md 1)

## The chip's name, never cut with dots (owner, 2026-11-17): the whole name when it fits, else a set short name, else the last
## word of a longer name ("Goblin Archer" -> "Archer"), else the first NAME_CHARS letters.
static func chip_name(full: String, short: String) -> String:
	if full.length() <= NAME_CHARS:
		return full
	if short != "":
		return short
	var words := full.split(" ", false)
	if words.size() > 1 and words[words.size() - 1].length() <= NAME_CHARS:
		return words[words.size() - 1]
	return full.substr(0, NAME_CHARS)

func set_entry(unit: Unit, marker_text: String) -> void:
	# "NOW" gets the Pokemon "next" arrow so the current unit is obvious at a glance.
	_marker.text = "\u25bcNOW" if marker_text == "NOW" else marker_text
	_portrait.set_unit(unit)
	_name_label.add_theme_font_size_override("font_size", NAME_FONT)
	_name_label.text = chip_name(unit.unit_name, String(unit.data.short_name) if unit.data != null else "")
	_show_hp_strip(float(unit.hp) / maxf(float(unit.max_hp), 1.0))

## One strip per chip: the bag's tabs call set_entry() again on every refresh.
func _show_hp_strip(ratio: float) -> void:	
	if _hp_fill == null:
		var back := ColorRect.new()
		back.color = Palette.INK_LIGHT
		back.custom_minimum_size.y = HP_STRIP_H
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$Rows.add_child(back)
		_hp_fill = ColorRect.new()
		_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hp_fill.anchor_bottom = 1.0
		back.add_child(_hp_fill)
	_hp_fill.color = Palette.hp_color(ratio)
	_hp_fill.anchor_right = clampf(ratio, 0.0, 1.0)

## A charged spell going off: the caster's portrait, the spell name, and an accent-coloured RELEASE marker
## so it reads differently from a normal turn.
func set_release(caster: Unit, spell: String) -> void:
	_marker.text = "RELEASE"
	_marker.add_theme_color_override("font_color", RELEASE_COLOR)
	_portrait.set_unit(caster)
	_name_label.add_theme_font_size_override("font_size", NAME_FONT)   # like every chip's name
	_name_label.text = chip_name(spell, "")
