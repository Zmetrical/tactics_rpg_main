extends VBoxContainer
## Campfire page of the spatial campfire panel (docs/ui/spatial_ui.md 4.1): a row per member (name, HP bar, what Rest would
## heal), then Rest and Leave. Rules stay in campfire_logic.gd: this page only shows them and says what was chosen.
## Display and choice only: ScreenHost (scripts/explore/screen_host.gd) does the resting and moves the member profile.

const CampfireLogic = preload("res://scripts/run/campfire_logic.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const StatBar = preload("res://ui/hud/stat_bar.gd")

signal chosen(action: StringName, data: Variant)   # &"rest", &"leave"
signal member_picked(party_index: int)

var _rest: Button
var _rows: VBoxContainer
var _bars: Array = []      # StatBar per party member
var _gains: Array = []     # Label per party member: "+16"

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 6)
	add_child(_rows)
	var preview := CampfireLogic.preview(RunState.party)
	for i in preview.size():
		_rows.add_child(_row(i, preview[i]))
	add_child(HSeparator.new())
	var buttons := HBoxContainer.new()
	add_child(buttons)
	_rest = _button(buttons, "Rest", func() -> void: chosen.emit(&"rest", null))
	_button(buttons, "Leave", func() -> void: chosen.emit(&"leave", null))

## One member: name and "HP now/max  +heal" on a line, the HP bar full width under it. The whole row is a flat button:
## clicking it moves the explore profile panel (and the camera) to that member.
func _row(i: int, row: Dictionary) -> Control:
	var line := Button.new()
	line.flat = true
	line.focus_mode = Control.FOCUS_NONE
	line.pressed.connect(func() -> void: member_picked.emit(i))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(col)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	var name_label := Label.new()
	name_label.text = String(row.name)
	name_label.clip_text = true
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(name_label)
	var number := Label.new()
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(number)
	var gain := Label.new()
	var heal: int = int(row.after) - int(row.before)
	gain.text = " +%d" % heal if heal > 0 else ""
	gain.modulate = Palette.hp_color(1.0)
	gain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(gain)
	_gains.append(gain)
	var bar: StatBar = StatBar.new()
	bar.caption = ""               # the name above says whose it is
	bar.number_label = number      # the numbers sit on the name line, not squeezed beside the bar
	bar.fill_color = Palette.hp_color(float(row.before) / maxf(float(row.max), 1.0))
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bar)
	bar.set_values(row.before, row.max, true)
	_bars.append(bar)
	line.custom_minimum_size.y = 44   # name line (about 22 px) + the bar, and a little air
	return line

func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = text.length() > 2   # a long label must not widen the page past the frame (an arrow keeps its glyph)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

## After resting: the bars fill one member after another (one impression at a time), Rest greys out.
func show_rested(rows: Array) -> void:
	_rest.disabled = true
	for i in mini(rows.size(), _bars.size()):
		var row: Dictionary = rows[i]
		(_gains[i] as Label).text = ""
		var bar: StatBar = _bars[i]
		bar.fill_color = Palette.hp_color(float(row.after) / maxf(float(row.max), 1.0))
		bar.set_values(row.after, row.max, false)
		await get_tree().create_timer(0.12).timeout
