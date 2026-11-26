extends PanelContainer
## Pokemon-style dialog box for the bottom-center slot: 2-3 visible lines, typewriter text, and a
## blinking ▼ while a finished line waits to be advanced.
##
## Lines are queued with push_line(). Each line types out, waits (a press advances at once; with
## wait_for_input off it also advances by itself after auto_advance_seconds), then the next line
## starts. The newest lines stay on the page; the page clears when the queue runs dry and
## `finished` fires exactly once per burst of lines. is_busy() is true from the first push until then.

signal finished
## Typing reached a new letter worth a tick: `letter` is its character code. The HUD makes it a sound.
signal blip(letter: int)

const ARROW := "▼"
const BLIP_EVERY := 3
## Visible lines: VISIBLE_LINES, and the box height in the scene fits that many (one 23 px line plus the frame).
## Lines on the page: one, so the box stays a strip above the hotbar and the board stays in view (owner, 2026-11-17).
const VISIBLE_LINES := 1   # one line, as a rule (owner, 2026-11-17): longer text plays out a piece at a time (fit_chunks)
@export var chars_per_second := 60.0
## true = every line waits for a press (strict Pokemon). false = lines advance on their own.
@export var wait_for_input := false
@export var auto_advance_seconds := 0.7
## true = the LAST line of a burst waits for a press even when the lines before it advance by themselves, so the
## box never closes on its own (a player's attack: the HUD only comes back when the player says so).
@export var hold_last := false
@export var arrow_blink_seconds := 0.35

@onready var _text: RichTextLabel = %Text
@onready var _arrow: Label = %Arrow

var _queue: Array[String] = []
var _page: Array[String] = []
var _type_from := 0
var _progress := 0.0
var _typing := false
var _waiting := false
var _wait_left := 0.0
var _blink := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.text = ARROW
	_arrow.visible = false
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.scroll_following = true
	# One line per entry, never wrapped (owner, 2026-11-17): a long entry shows its main part, its breakdown on hover.
	_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	_text.add_theme_constant_override("line_separation", -1)   # an 18 px line, the tab's pitch (Hotbar.TAB_LINE_H): 3 fit
	_text.clip_contents = true
	_text.mouse_filter = Control.MOUSE_FILTER_PASS
	_text.meta_hover_started.connect(func(meta: Variant) -> void: _text.tooltip_text = String(meta))
	_text.meta_hover_ended.connect(func(_meta: Variant) -> void: _text.tooltip_text = "")
	_text.get_v_scroll_bar().modulate.a = 0.0
	_text.get_v_scroll_bar().mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)

## Queues a line. Text wider than the box plays out in pieces that fit, one after another; a damage line's breakdown
## (split_line) rides on its last piece as a hover. Queue entries are "piece<TAB>detail".
func push_line(text: String) -> void:
	var parts := split_line(text)
	var width := _text.size.x if _text.size.x > 0.0 else 640.0
	var pieces := fit_chunks(parts[0], width, _char_width())
	for k in pieces.size():
		_queue.append(pieces[k] + ("\t" + parts[1] if k == pieces.size() - 1 and parts[1] != "" else ""))
	if not _typing and not _waiting:
		_start_next()

## Shown at once, no typing, replacing what is there: a hover hint. "" clears the box. Never over lines still playing:
## dropping them would end the burst without `finished`, and the HUD waiting on it would wait for good (owner, 2026-11-19:
## in an explore fight a tile's hover name wiped the attack's held line, "after one attack, then this stuck").
func show_now(text: String) -> void:
	if is_busy():
		return
	_queue.clear()
	_typing = false
	_waiting = false
	_arrow.visible = false
	_page.clear()
	if text != "":
		_page.append(text)
	_text.clear()
	_text.add_text(text)
	_text.visible_characters = -1
	set_process(false)

## The pieces `text` plays out in: whole words, each piece at most `width` px at `char_w` px a letter; a line break starts
## a new piece.
static func fit_chunks(text: String, width: float, char_w: float) -> Array[String]:
	var out: Array[String] = []
	var most := maxi(int(width / maxf(char_w, 1.0)), 1)
	for para in text.split("\n", false):
		var piece := ""
		for word in para.split(" ", false):
			var next := word if piece == "" else piece + " " + word
			if next.length() > most and piece != "":
				out.append(piece)
				piece = word
			else:
				piece = next
		if piece != "":
			out.append(piece)
	return out

func _char_width() -> float:
	var font := _text.get_theme_font("normal_font")
	return font.get_string_size("M", HORIZONTAL_ALIGNMENT_LEFT, -1, _text.get_theme_font_size("normal_font_size")).x if font != null else 12.0

## Drops every line: the fight this log belonged to is over.
func clear_text() -> void:
	_queue.clear()
	_typing = false
	_waiting = false
	_text.clear()
	hold_last = false
	set_process(false)

func is_busy() -> bool:
	return _typing or _waiting or not _queue.is_empty()

## A press while the box is showing text. Finishes typing, or advances a waiting line.
## Returns true when the press was used.
func advance_input() -> bool:
	if _typing:
		_finish_typing()
		return true
	if _waiting:
		_advance()
		return true
	return false

## True while the box sits on a finished line waiting for a press (not just blinking its arrow).
func is_holding() -> bool:
	return _waiting and not _auto_advances()

func arrow_visible() -> bool:
	return _arrow.visible

func visible_text() -> String:
	return _text.get_parsed_text()

func _start_next() -> void:
	_page.append(_queue.pop_front())
	while _page.size() > VISIBLE_LINES:
		_page.pop_front()
	_text.clear()
	for i in _page.size():
		if i > 0:
			_text.newline()
		if i == _page.size() - 1:
			_type_from = _text.get_total_character_count()
		var parts := _page[i].split("\t")
		_text.add_text(parts[0])
		if parts.size() > 1 and parts[1] != "":
			_text.push_meta(parts[1])   # hover: the breakdown
			_text.add_text(" [+]")
			_text.pop()
	_arrow.visible = false
	_progress = 0.0
	if chars_per_second <= 0.0:
		_finish_typing()
		return
	_typing = true
	_text.visible_characters = _type_from
	set_process(true)

## [main, detail]: a damage line's breakdown ("...takes 20 damage: 8 (1d8), +8 DEX") is the detail, shown on hover.
## Only when the main part holds a number and the detail starts with one; "Goblin: Scimitar on Assassin" stays whole.
static func split_line(line: String) -> Array[String]:
	var m := RegEx.create_from_string("^(.*\\d.*?): (\\d.*)$").search(line)
	if m == null:
		return [line, ""]
	return [m.get_string(1), m.get_string(2)]

func _finish_typing() -> void:
	_typing = false
	_text.visible_characters = -1
	_waiting = true
	_wait_left = auto_advance_seconds
	_blink = 0.0
	_arrow.visible = true
	set_process(true)
	if _auto_advances() and auto_advance_seconds <= 0.0:
		_advance()

## Does the line that is waiting move on by itself? Not when lines need a press, nor for the held last line.
func _auto_advances() -> bool:
	return not wait_for_input and not (hold_last and _queue.is_empty())

func _advance() -> void:
	_waiting = false
	_arrow.visible = false
	if not _queue.is_empty():
		_start_next()
		return
	set_process(false)   # the page stays: the last lines remain in the tab until newer ones push them out
	finished.emit()

## Every BLIP_EVERY letters typed, none on a space: quick enough to read as a voice, not a buzz.
func _blip_at(shown: int) -> void:
	if shown % BLIP_EVERY != 0:
		return
	var letter := _text.get_parsed_text().substr(shown - 1, 1)
	if letter != "" and letter != " " and letter != "\n":
		blip.emit(letter.unicode_at(0))

func _process(delta: float) -> void:
	if _typing:
		_progress += delta * chars_per_second
		var shown := _type_from + int(_progress)
		if shown >= _text.get_total_character_count():
			_finish_typing()
		else:
			if shown != _text.visible_characters:
				_blip_at(shown)
			_text.visible_characters = shown
	elif _waiting:
		_blink += delta
		if _blink >= arrow_blink_seconds:
			_blink = 0.0
			_arrow.visible = not _arrow.visible
		if _auto_advances():
			_wait_left -= delta
			if _wait_left <= 0.0:
				_advance()
