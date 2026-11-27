extends Control
## The decision panel (owner, 2026-11-18, the face-off, step 1): when a target is picked, the attack's preview is the centre
## of the layout rule's diamond (docs/ui/spatial_ui.md 0), a middle SpatialPanel under the exchange, not a line in the
## hotbar's tab. Top to bottom: the ability, the roll in the die's own words, the damage, the important effect chips, then
## CONFIRM / CANCEL with their keys. The full roll and every other reason are on the roll line's hover.
## Display and buttons only: the target panel still owns the choice and its keys (TargetPanel.navigate / accept); a press
## here says `chosen(0)` (CONFIRM) or `chosen(1)` (CANCEL), and mark() mirrors the target panel's keyboard selection.

signal chosen(index: int)
## A chip is hovered (its reason line) or left (""): the board lights where that reason comes from (chip_sources.gd).
signal chip_hovered(line: String)

## Reason lines that are consequences, not odds: they get the warnings line (step 3).
const WARNINGS: Array[String] = ["FRIENDLY FIRE", "Battery full", "Drained"]

const SpatialPanel = preload("res://ui/spatial/spatial_panel.gd")
const PanelRig = preload("res://ui/spatial/panel_rig.gd")
const EffectChip = preload("res://ui/hud/effect_chip.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Icons = preload("res://ui/shared/icons.gd")

const ROW_GAP := 8

var _panel: Control = null   # SpatialPanel
var _page: VBoxContainer
var _title: Label
var _roll: Label
var _dmg: Label
var _roll_icon: TextureRect   # the accuracy icon before the roll line, the damage icon before the damage line (owner,
var _dmg_icon: TextureRect    # 2026-11-19: the preview uses the icons); hidden while the lines show a result
var _chips: HFlowContainer
var _warn: Label
var _confirm: Button
var _cancel: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

## The chance to land: "65%" for an attack roll, after the accuracy icon; a save or a sure hit in its own words. The face it
## needs and the die are on the line's hover (owner, 2026-11-19: "NEED ... ON D20" was noise).
static func roll_text(fc: Dictionary) -> String:
	if int(fc.get("need", -1)) > 0:
		return "%d%%" % int(fc.get("hit", 0))
	return String(fc.get("chance_text", "")).to_upper()

## "4-11" after the damage icon, then KILLS (the least hit drops the target) or CAN KILL (the most does); empty for no damage.
## Every attack crits on a 20, so the line doesn't say it (owner, 2026-11-19).
static func dmg_text(fc: Dictionary) -> String:
	if bool(fc.get("no_damage", false)):
		return ""
	var lo := int(fc.get("dmg_min", 0))
	var hi := int(fc.get("dmg_max", 0))
	var out := "%d" % lo if lo == hi else "%d-%d" % [lo, hi]
	match int(fc.get("kills", 0)):
		2: out += "   KILLS"
		1: out += "   CAN KILL"
	return out

## The consequences of this attack on one line: "! FRIENDLY FIRE   ! BATTERY FULL: ENERGY LOST"; empty when none.
static func warnings_text(fc: Dictionary) -> String:
	var out := PackedStringArray()
	for line in String(fc.get("foot", "")).split("
", false):
		for head: String in WARNINGS:
			if line.begins_with(head):
				out.append("! " + line.to_upper())
				break
	return "   ".join(out)

## Docked at the screen's bottom centre (SpatialPanel.dock_bottom, set by set_middle), where the hotbar was: owner,
## 2026-11-18, "if it's too close it overlaps ... at the bottom, the same bottom as the HUD with a slight margin".
const BOTTOM_MARGIN := SpatialPanel.DOCK_MARGIN
const CHOICES_ATTACK: Array[String] = ["CONFIRM  ENTER", "CANCEL  ESC"]

var _choices: Array[String] = CHOICES_ATTACK
var _heading: Label
var _button_rule: HSeparator
var _own_keys := false   # the panel answers Enter / Esc itself (a reaction); an attack's keys stay with the target panel

## Opens the panel for `fc` (UnitView.forecast), docked at the screen's bottom centre. `choices`: the two buttons' words;
## `heading`: a line above the ability (a reaction: who may strike whom); `own_keys`: Enter / Esc answer here.
func open(fc: Dictionary, choices: Array[String] = CHOICES_ATTACK, heading := "", own_keys := false, buttons := true) -> void:
	if _panel == null:
		_build()
	_cancel.visible = true   # open_notice hides it
	_panel.set_head("", "!", Palette.ACCENT)   # and fills the title row
	_confirm.get_parent().visible = buttons   # an enemy's attack: nothing to answer, only the preview (owner, 2026-11-19)
	_button_rule.visible = buttons
	_choices = choices
	_own_keys = own_keys
	_heading.text = heading
	_heading.visible = heading != ""
	mark(0)
	_panel.set_rig_screen(func() -> Vector2: return Vector2.ZERO, PanelRig.Slot.S)
	refresh(fc)
	if not _panel.is_open():
		_panel.open()

## A question that is not about an attack (placing units before a fight): `who`'s portrait and name, one line, one button.
func open_notice(who: Dictionary, heading: String, line: String, choice: String) -> void:
	if _panel == null:
		_build()
	_own_keys = false
	_choices = [choice, ""] as Array[String]
	_heading.visible = false
	_panel.set_head(heading, "", Palette.ACCENT)   # in the frame's own title row, which a portrait alone leaves empty
	_panel.set_portrait(who)
	_title.text = String(who.get("name", "")).to_upper()
	_title.visible = true
	_roll.text = line
	_roll.visible = true
	_roll.tooltip_text = ""
	_roll_icon.visible = false
	_dmg.visible = false
	_dmg_icon.visible = false
	_chips.visible = false
	_warn.visible = false
	_confirm.get_parent().visible = true
	_button_rule.visible = true
	_cancel.visible = false
	mark(0)
	_panel.set_rig_screen(func() -> Vector2: return Vector2.ZERO, PanelRig.Slot.S)
	if not _panel.is_open():
		_panel.open()


func refresh(fc: Dictionary) -> void:
	if _panel == null or fc.is_empty():
		return
	var name := String(fc.get("ability", "")).to_upper()
	if bool(fc.get("tiered", false)):
		name += " T%d" % int(fc.get("tier", 1))
	# The diamond and the title are the target (owner, 2026-11-19): the attack itself is on the skill card beside the unit.
	var target: Dictionary = fc.get("target_view", {})
	if target.is_empty():
		_panel.set_head("", name.left(1), Palette.ACCENT)
	else:
		_panel.set_portrait(target)
		name = String(target.get("name", name)).to_upper()
	_roll_icon.visible = true
	_dmg_icon.visible = true
	_title.text = name
	_title.visible = target.is_empty() or not _heading.visible   # "X ATTACKS Y" already names the target
	_roll.visible = true
	_roll.text = roll_text(fc)
	_dmg.text = dmg_text(fc)
	_dmg.visible = _dmg.text != ""
	var lines: Array[String] = []
	for line in String(fc.get("foot", "")).split("\n", false):
		lines.append(line)
	if lines.any(func(l: String) -> bool: return l.begins_with("Advantage: ")) and lines.any(func(l: String) -> bool: return l.begins_with("Disadvantage: ")):
		lines.push_front("They cancel out")
	if int(fc.get("extra_targets", 0)) > 0:
		lines.append("+%d more targets" % int(fc["extra_targets"]))
	for c in _chips.get_children():
		_chips.remove_child(c)
		c.queue_free()
	var rest: Array[String] = []
	for line in lines:
		if EffectChip.important(line):
			var chip: Control = EffectChip.make(line)
			chip.mouse_filter = Control.MOUSE_FILTER_PASS
			chip.mouse_entered.connect(func() -> void: chip_hovered.emit(line))
			chip.mouse_exited.connect(func() -> void: chip_hovered.emit(""))
			_chips.add_child(chip)
		else:
			rest.append(line)
	_chips.visible = _chips.get_child_count() > 0
	_warn.text = warnings_text(fc)
	_warn.visible = _warn.text != ""
	_roll.tooltip_text = "\n".join([String(fc.get("chance_text", ""))] + rest)

## Option D (owner, 2026-11-19): what an attack did, in the panel's two lines, never as popups over the sprites.
## `kind`: hit, crit, miss, resist, save_fail, heal, tick (a status hurting at turn start), fizzle. roll 0 = no die to name.
static func result_lines(kind: String, amount: int, roll: int) -> Array[String]:
	var rolled := ("ROLLED %d: " % roll) if roll > 0 else ""
	match kind:
		"miss":
			return [rolled + "MISS", ""]
		"crit":
			return [rolled + "CRIT", "%d DAMAGE" % amount]
		"resist":
			return ["RESISTED", "NO DAMAGE" if amount <= 0 else "%d DAMAGE" % amount]
		"save_fail":
			return ["SAVE FAILED", "%d DAMAGE" % amount]
		"heal":
			return ["", "HEALED %d" % amount]
		"tick":
			return ["", "%d DAMAGE" % amount]
		"fizzle":
			return ["FIZZLED", ""]
	return [rolled + "HIT", "%d DAMAGE" % amount]

## The attack is playing: the buttons go and the roll line waits for what happens.
func set_pending() -> void:
	if _panel == null:
		return
	_confirm.get_parent().visible = false
	_button_rule.visible = false
	_roll.text = "..."
	_dmg.visible = false

## The result in the panel's lines (the roll line, then the damage line); the chips and warnings step aside.
func show_results(line1: String, line2: String) -> void:
	if _panel == null:
		return
	_roll.text = line1
	_roll.visible = line1 != ""
	_dmg.text = line2
	_dmg.visible = line2 != ""
	_roll_icon.visible = false
	_dmg_icon.visible = false
	_chips.visible = false
	_warn.visible = false
	_confirm.get_parent().visible = false
	_button_rule.visible = false

## A result with no attack panel up (a status hurting at turn start, a fizzle): the panel opens for it alone.
func open_results(heading: String) -> void:
	if _panel == null:
		_build()
	_heading.text = heading
	_heading.visible = heading != ""
	_title.text = ""
	_title.visible = false
	_panel.set_head("", "!", Palette.ACCENT)
	_panel.set_rig_screen(func() -> Vector2: return Vector2.ZERO, PanelRig.Slot.S)
	if not _panel.is_open():
		_panel.open()

func close() -> void:
	chip_hovered.emit("")   # nothing stays lit
	if _panel != null and _panel.is_open():
		_panel.close()

func is_open() -> bool:
	return _panel != null and _panel.is_open()

## The keyboard's choice on the target panel, shown here: 0 = CONFIRM, 1 = CANCEL.
func mark(selected: int) -> void:
	if _panel == null:
		return
	_confirm.text = ("▶ " if selected == 0 else "  ") + _choices[0]
	_cancel.text = ("▶ " if selected == 1 else "  ") + _choices[1]
	for pair in [[_confirm, selected == 0], [_cancel, selected == 1]]:
		var b: Button = pair[0]
		if pair[1]:
			b.add_theme_stylebox_override("normal", b.get_theme_stylebox("hover"))
		else:
			b.remove_theme_stylebox_override("normal")

func _build() -> void:
	_panel = SpatialPanel.new()
	add_child(_panel)
	_panel.set_middle()
	_page = VBoxContainer.new()
	_page.add_theme_constant_override("separation", ROW_GAP)
	_heading = _label(false)
	_heading.visible = false
	_title = _label(true)
	_roll = _label(false)
	_roll.mouse_filter = Control.MOUSE_FILTER_PASS   # hover: the full roll and every reason
	_dmg = _label(false)
	var odds := _odds_row()
	_roll_icon = _lead_icon(odds, _roll, "accuracy")
	_dmg_icon = _lead_icon(odds, _dmg, "damage")
	_chips = HFlowContainer.new()
	_chips.alignment = FlowContainer.ALIGNMENT_CENTER
	_chips.add_theme_constant_override("h_separation", 8)
	_chips.add_theme_constant_override("v_separation", 4)
	_chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.add_child(_chips)
	_warn = _label(false)
	_warn.add_theme_color_override("font_color", Palette.HP_RED)
	_button_rule = HSeparator.new()
	_page.add_child(_button_rule)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_page.add_child(row)
	_confirm = _button(row, 0)
	_cancel = _button(row, 1)
	_panel.set_page(_page)
	mark(0)

## A reaction's own keys: Enter takes it, Esc passes. An attack's keys stay with the target panel.
func _unhandled_input(event: InputEvent) -> void:
	if not _own_keys or not is_open() or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k := (event as InputEventKey).keycode
	if k == KEY_ENTER or k == KEY_KP_ENTER:
		chosen.emit(0)
	elif k == KEY_ESCAPE:
		chosen.emit(1)
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()

## The chance and the damage on one centred line: "[hit] 65%    [damage] 4-11 KILLS" (owner, 2026-11-19: make it neat).
func _odds_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var at := _roll.get_index()
	_page.add_child(row)
	_page.move_child(row, at)
	return row

## Moves `line` into `row` behind a 16 px keyword icon; the icon and a gap before it follow the line's visibility.
func _lead_icon(row: HBoxContainer, line: Label, icon: String) -> TextureRect:
	_page.remove_child(line)
	if row.get_child_count() > 0:
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(16, 0)
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(gap)
		line.visibility_changed.connect(func() -> void: gap.visible = line.visible)
	var pic := TextureRect.new()
	pic.texture = Icons.keyword_icon(icon)
	pic.self_modulate = Palette.INK_LIGHT
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	pic.custom_minimum_size = Vector2(16, 16)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	row.add_child(line)
	line.visibility_changed.connect(func() -> void: pic.visible = line.visible and pic.visible)
	return pic

func _label(title: bool) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if title:
		l.theme_type_variation = &"TitleLabel"
	_page.add_child(l)
	return l

func _button(row: HBoxContainer, index: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void: chosen.emit(index))
	row.add_child(b)
	return b
