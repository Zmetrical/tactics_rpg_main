extends PanelContainer
## One effect on an attack preview as a small tab of its own, with its value: "▲ ADV", "STRONG +25%", "ON HIT +1". Its full
## text is the tooltip (owner, 2026-11-17: the base in the text tab, effects like item tooltips). Chips sit in a strip on top
## of the hotbar's text tab (Hotbar.chip_strip()), open at the bottom like the AP and Energy tabs.

const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")

## A chip's value: the line after its name when it is this short, else the first signed number in it.
const VALUE_MAX := 10
## A line with no name ("Spends 1 Energy") shows whole up to this many letters.
const PLAIN_MAX := 14

var _label: Label


static func make(line: String) -> PanelContainer:
	var chip: PanelContainer = load("res://ui/hud/effect_chip.gd").new()
	chip._set_line(line)
	return chip


## Does this reason line get a chip? Only what changes this attack's odds, damage or result (owner, 2026-11-17): Advantage,
## Disadvantage and their cancelling, Strong, Behind, High ground, a status it inflicts on hit. Energy, the base accuracy and
## item passives don't; they wait on the preview line's hover.
static func important(line: String) -> bool:
	for head: String in ["Advantage: ", "Disadvantage: ", "Strong: ", "Behind: ", "High ground: "]:
		if line.begins_with(head):
			return true
	if line == "They cancel out":
		return true
	return line.begins_with("On hit: ") and not line.contains("Energy")

## The chip's words for a reason line (Rules.explain / the forecast's foot).
static func text_for(line: String) -> String:
	if line.begins_with("Advantage: "):
		return "▲ ADV"
	if line.begins_with("Disadvantage: "):
		return "▼ DIS"
	var colon := line.find(": ")
	if colon < 0:
		return line.substr(0, PLAIN_MAX).to_upper()
	var name := line.substr(0, colon).to_upper()
	var rest := line.substr(colon + 2)
	if rest.length() <= VALUE_MAX:
		return "%s %s" % [name, rest.to_upper()]
	var m := RegEx.create_from_string("[+-]\\d+%?").search(rest)
	return "%s %s" % [name, m.get_string()] if m != null else name


func _set_line(line: String) -> void:
	add_theme_stylebox_override("panel", HudStyle.tab(10.0, 8.0, 8.0))   # text clear of the frame's 6 px border, with room around it
	mouse_filter = Control.MOUSE_FILTER_PASS   # hover shows the full line
	tooltip_text = line
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.text = text_for(line)
	var color := Palette.INK
	if line.begins_with("Advantage: "):
		color = Palette.ACCENT
	elif line.begins_with("Disadvantage: "):
		color = Palette.HP_RED
	_label.add_theme_color_override("font_color", color)
	add_child(_label)


func chip_text() -> String:
	return _label.text
