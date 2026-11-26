extends SceneTree
## HUD style rules (docs/ui/hud_style_rules.md, owner 2026-11-17): text only at the pixel font's crisp sizes, 16 for all text
## (no 8 px tags since 2026-11-19), 32 / 48 for dice and banners; lines on the 2 px art grid. Scans the UI code, so a new off-rule size fails here.
## godot --headless --path . -s res://scripts/tests/hud_style_test.gd
const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const Hotbar = preload("res://ui/hud/hotbar.gd")
const HudDivider = preload("res://ui/hud/hud_divider.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")

## 16 for all text; display sizes are 32 and up, in steps of 16 (2x, 3x, 4x the font).
static func allowed(n: int) -> bool:
	return n == 16 or (n >= 32 and n % 16 == 0)
const DIRS := ["res://ui", "res://scripts/battle", "res://scripts/run", "res://scripts/explore"]

var failed := 0


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1


func _init() -> void:
	var off: Array[String] = []
	var font_const := RegEx.create_from_string("const [A-Z_]*FONT[A-Z_]* *:?= *(\\d+)")
	var literal := RegEx.create_from_string("font_size\"?,? *=? *(\\d+)")
	for dir: String in DIRS:
		for path: String in _files(dir):
			var lines := FileAccess.get_file_as_string(path).split("\n")
			for i in lines.size():
				for re: RegEx in [font_const, literal]:
					for m in re.search_all(lines[i]):
						if not allowed(int(m.get_string(1))):
							off.append("%s:%d %s" % [path.get_file(), i + 1, m.get_string(1)])
	_check("text only at 16 or display sizes (32, 48, 64): %s" % str(off), off.is_empty())
	# One spacing scale (owner, 2026-11-17): 4 inside a group, 8 between groups and inside frames. Nothing else in the hotbar.
	var spacing := RegEx.create_from_string("(separation|margin_[a-z]+)\", *(\\d+)")
	var bad: Array[String] = []
	for path: String in ["res://ui/hud/hotbar.gd"]:
		var lines := FileAccess.get_file_as_string(path).split("
")
		for i in lines.size():
			for m in spacing.search_all(lines[i]):
				if not [0, 4, 8].has(int(m.get_string(2))):
					bad.append("%s:%d %s" % [path.get_file(), i + 1, m.get_string(2)])
	_check("hotbar spacing only 4 or 8: %s" % str(bad), bad.is_empty())
	_check("hotbar gaps on the scale", Hotbar.GAP == 4 and Hotbar.SECTION_GAP == 8 and Hotbar.SMALL_GAP == 4 and Hotbar.DIVIDER_W == 2 and int(HudDivider.THICK) == 8)
	_check("side buttons as tall as a cell", Hotbar.SMALL_H == int(Hotbar.CELL))
	# One band (owner, 2026-11-17): the side panel is three cell-rows: END TURN, then ESC BAG MAP / LVL SKILLS GRP. No HEAL.
	var bar: Control = load("res://ui/hud/hotbar.gd").new()
	bar._ready()
	var labels: Array = bar._skills_btn.get_parent().get_children().map(func(b) -> String: return b.text)
	_check("side buttons: ESC BAG MAP / LVL SKL GRP (%s)" % str(labels), labels == ["ESC", "BAG", "MAP", "LVL", "SKL", "GRP"])
	_check("side buttons back to 48 px: the panel is no wider than before", Hotbar.SMALL_W == 48)
	# Owner, 2026-11-17: AP and Energy are two separate tabs, each its own frame; no divider between them, the gap filled in
	# the container's colour; a horizontal rule under each bar; a line between the Energy pips and the Borrow slot.
	var ap_col: Control = bar._ap_bar.get_parent()
	var en_col: Control = bar._battery_bar.get_parent()
	var tabs_row: HBoxContainer = ap_col.get_parent().get_parent()
	var kids: Array = tabs_row.get_children()
	_check("AP and Energy are two separate tabs", ap_col.get_parent() != en_col.get_parent() and kids.size() == 2)
	# Owner, 2026-11-18: a shared wall. The tabs touch and their borders overlap into one, no gap, no channel, no divider.
	_check("the tabs share one wall", tabs_row.get_theme_constant("separation") == -HudStyle.FRAME_PX and not kids.any(func(c) -> bool: return c is HudDivider or c is ColorRect))
	for col: Control in [ap_col, en_col]:
		var parts: Array = col.get_children()
		_check("a horizontal rule under the bar", parts.size() == 2 and parts[1] is HudDivider and not parts[1].vertical)
	var battery: Control = bar._battery_bar
	battery.size = Vector2(300, 24)
	var borrow_line: Rect2 = battery.borrow_rule()
	_check("a 2 px line sets the Borrow slot apart", is_equal_approx(borrow_line.size.x, 2.0) and borrow_line.position.x > battery._slot_rect(3).end.x and borrow_line.end.x < battery._slot_rect(4).position.x)
	_check("the Borrow slot's + is 16 px", battery.PLUS_FONT == 16)
	_check("the Borrow line is in full ink, so it reads", battery.BORROW_RULE_COLOR == Palette.INK)
	# Chips: room inside and between (owner, 2026-11-17: the spacing was bad).
	_check("chips sit 8 apart", bar.chip_strip().get_theme_constant("separation") == 8)
	var chip: PanelContainer = load("res://ui/hud/effect_chip.gd").make("Strong: Bow vs unarmored +25%")
	var sb: StyleBox = chip.get_theme_stylebox("panel")
	_check("a chip pads its text clear of its border", sb.content_margin_left >= HudStyle.FRAME_PX + 4 and sb.content_margin_top >= HudStyle.FRAME_PX + 2)
	chip.free()
	_check("END TURN is a cell tall", is_equal_approx(bar._end_btn.get_parent().custom_minimum_size.y, float(Hotbar.SMALL_H)))
	bar.free()
	_check("frames pad 8", is_equal_approx(HudStyle.MARGIN_X, 8.0) and is_equal_approx(HudStyle.MARGIN_Y, 8.0))
	var slot := HotbarSlot.new()
	slot.setup(HotbarSlot.Kind.ACTION, Vector2(44, 44))
	var rule: ColorRect = slot._key_rule
	_check("the key separator is on the 2 px grid", int(rule.size.y) % 2 == 0 and int(rule.position.y) % 2 == 0 and int(rule.position.x) % 2 == 0)
	slot.free()
	# Owner, 2026-11-19: the HP fill is always the same green, low or not; a hit's maybe-damage is a plain shade, no stripes.
	_check("HP is green at any share", Palette.hp_color(1.0) == Palette.HP_GREEN and Palette.hp_color(0.4) == Palette.HP_GREEN and Palette.hp_color(0.1) == Palette.HP_GREEN)
	var bar_src := FileAccess.get_file_as_string("res://ui/hud/stat_bar.gd")
	_check("the maybe part of a hit is plain, no stripes", not bar_src.contains("_hatch(") and bar_src.contains("Palette.GHOST_MAYBE"))
	await _check_block_gaps()
	print("failed: %d" % failed)
	quit(1 if failed > 0 else 0)


## Owner, 2026-11-18 ("why are they not center"): every block of the center frame sits centred between the lines around it,
## the same clear gap to the frame's inner line, the dividers and the rule above.
func _check_block_gaps() -> void:
	var bar: Control = load("res://ui/hud/hotbar.gd").new()
	root.add_child(bar)
	await process_frame
	await process_frame
	var main: Control = bar.center_box()
	var frame := main.get_global_rect()
	var inner_l := frame.position.x + HudStyle.FRAME_PX
	var inner_r := frame.end.x - HudStyle.FRAME_PX
	var inner_b := frame.end.y - HudStyle.FRAME_PX
	var rule: Control = bar._battery_bar.get_parent().get_child(1)
	var rule_b: float = rule.global_position.y + rule.line_rect().end.y
	var blocks: Array = main.get_child(0).get_children()
	var lines: Array[float] = [inner_l]   # the vertical lines, left to right
	for c: Control in blocks:
		if c is HudDivider:
			var r: Rect2 = c.line_rect()
			lines.append(c.global_position.x + r.position.x)
			lines.append(c.global_position.x + r.end.x)
	lines.append(inner_r)
	var gaps: Array[float] = []
	var i := 0
	for c: Control in blocks:
		if c is HudDivider:
			continue
		var g := c.get_global_rect()
		gaps.append_array([g.position.x - lines[i], lines[i + 1] - g.end.x, g.position.y - rule_b, inner_b - g.end.y])
		i += 2
	_check("every block 8 clear of the lines around it (left, right, top, bottom per block): %s" % str(gaps),
			gaps.all(func(v: float) -> bool: return is_equal_approx(v, 8.0)))
	_check("the rule under the bars is on the 2 px grid", int(rule_b - frame.position.y) % 2 == 0)
	var ends: Array = blocks.filter(func(c: Control) -> bool: return c is HudDivider).map(
			func(c: Control) -> float: return c.global_position.y + c.line_rect().end.y)
	_check("the dividers run down to the frame's inner line (%.0f): %s" % [inner_b, str(ends)],
			ends.all(func(v: float) -> bool: return is_equal_approx(v, inner_b)))
	var tab_b: float = bar._battery_bar.get_parent().get_parent().get_global_rect().end.y
	_check("the AP / Energy tabs' face covers no block (tab bottom %.0f, blocks from %.0f)" % [tab_b, blocks[0].get_global_rect().position.y],
			blocks.all(func(c: Control) -> bool: return c is HudDivider or c.get_global_rect().position.y >= tab_b))
	# Owner, 2026-11-18: the gear and side panels the same, every block 8 clear of the frame's inner line and the rules.
	var side: Control = bar._end_btn.get_parent().get_parent().get_parent()
	var gear: Control = (bar._item_slots[0] as Control).get_parent().get_parent().get_parent()
	for pair: Array in [["side panel", side], ["gear panel", gear]]:
		_check_stack_gaps(pair[0], pair[1])
	bar.queue_free()


## A frame holding a column of blocks with a lying rule between them: each block 8 clear of the frame's inner line at the
## sides, and of the line above and below it (frame or rule). The rules run side to side, to the frame's inner line.
func _check_stack_gaps(what: String, panel: Control) -> void:
	var frame := panel.get_global_rect()
	var col: Control = panel.get_child(0)
	var lines: Array[float] = [frame.position.y + HudStyle.FRAME_PX]   # the lying lines, top to bottom
	var spans: Array = []
	for c: Control in col.get_children():
		if c is HudDivider:
			var r: Rect2 = c.line_rect()
			lines.append(c.global_position.y + r.position.y)
			lines.append(c.global_position.y + r.end.y)
			spans.append([c.global_position.x + r.position.x, c.global_position.x + r.end.x])
	lines.append(frame.end.y - HudStyle.FRAME_PX)
	var gaps: Array[float] = []
	var i := 0
	for c: Control in col.get_children():
		if c is HudDivider:
			continue
		var g := c.get_global_rect()
		gaps.append_array([g.position.x - (frame.position.x + HudStyle.FRAME_PX), frame.end.x - HudStyle.FRAME_PX - g.end.x,
				g.position.y - lines[i], lines[i + 1] - g.end.y])
		i += 2
	_check("%s: every block 8 clear of its lines: %s" % [what, str(gaps)], gaps.all(func(v: float) -> bool: return is_equal_approx(v, 8.0)))
	_check("%s: the rules run to the frame's inner line: %s" % [what, str(spans)], spans.all(func(s: Array) -> bool:
			return is_equal_approx(s[0], frame.position.x + HudStyle.FRAME_PX) and is_equal_approx(s[1], frame.end.x - HudStyle.FRAME_PX)))


func _files(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") or f.ends_with(".tscn") or f.ends_with(".tres"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir.path_join(d)))
	return out
