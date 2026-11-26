extends RefCounted
## The member pages (gear, skills, stats) are built alike (owner, 2026-11-18: "consistency of skills, inventory and stats
## ... follow the stats"): rows 8 apart; the page's own action, if it has one, on a full-width row above the footer; then a
## rule and a footer of the other two pages and Close, always in this order, in full words.

const SEPARATION := 8
const ORDER := [[&"gear", "Gear"], [&"skills", "Skills"], [&"stats", "Stats"]]

## The rule and the footer, at the end of `page`. `emit(action, data)` is the page's `chosen` signal's emit.
static func build(page: VBoxContainer, current: StringName, emit: Callable) -> HBoxContainer:
	page.add_child(HSeparator.new())
	var row := HBoxContainer.new()
	row.name = "Footer"
	row.add_theme_constant_override("separation", 4)
	page.add_child(row)
	for o: Array in ORDER:
		if o[0] != current:
			var to: StringName = o[0]
			_button(row, String(o[1]), func() -> void: emit.call(to, null))
	_button(row, "Close", func() -> void: emit.call(&"close", null))
	return row

## The page's own action (Remove, Memorize): one full-width button on its own row, above the footer.
static func action_row(page: VBoxContainer, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	page.add_child(b)
	return b

static func _button(row: HBoxContainer, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	row.add_child(b)
	return b
