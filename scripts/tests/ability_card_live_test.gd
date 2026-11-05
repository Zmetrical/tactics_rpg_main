extends SceneTree
## godot -s res://scripts/tests/ability_card_live_test.gd  Needs a window, not --headless. Opens a real tooltip on a hotbar slot
## and checks it survives the number keys, and that Alt grows it on the screen. Don't touch the mouse while it runs.

const AbilityCard = preload("res://ui/hud/ability_card.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const ElectricSpells = preload("res://scripts/spells/aeromancy/electric_spells.gd")
const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const TooltipSlide = preload("res://ui/hud/tooltip_motion.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var failed := 0

func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var mage := Unit.new(load("res://data/units/mage.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	var slot := HotbarSlot.new()
	slot.setup(HotbarSlot.Kind.ACTION, Vector2(52, 52))
	slot.set_data({"id": 0, "short": "CA", "tip": AbilityText.tooltip(mage, ElectricSpells.chain_arc())})
	root.add_child(slot)
	var screen := root.get_visible_rect().size
	slot.position = Vector2(screen.x - 60.0, screen.y - 60.0)   # the corner: a card here must stay on the screen
	await _frames(2)

	var center := slot.get_global_rect().get_center()
	_move(center)
	await _seconds(0.1)
	_move(center + Vector2(1, 0))
	var card: AbilityCard = null
	for i in 40:
		await _seconds(0.05)
		card = _find_card(root)
		if card != null:
			break
	_check("the tooltip opens with the card", card != null)
	if card == null:
		_end()
		return
	await _frames(2)

	var slid := card.get_window()
	_check("the tooltip slides in", slid.has_meta(&"slide"))
	await _seconds(0.2)
	_check("and lands where Godot placed it", slid.position == slid.get_meta(&"slide_home"))

	_key(KEY_3, true)
	await _frames(4)
	_check("3 does not close the tooltip", is_instance_valid(card))
	if is_instance_valid(card):
		_check("3 turned the page", card.tier == 2)
	_key(KEY_3, false)

	if is_instance_valid(card):
		var popup := card.get_window()
		var before := popup.size
		var home := popup.position
		_key(KEY_ALT, true)
		await _frames(4)
		_check("Alt does not close the tooltip", is_instance_valid(card))
		if is_instance_valid(card):
			var area := AbilityCard.bounds_of(popup)
			_check("Alt widens the popup (%s to %s)" % [before, popup.size], popup.size.x > before.x)
			_check("the popup stays on the screen (at %s, size %s, screen %s)" % [popup.position, popup.size, area], area.encloses(Rect2i(popup.position, popup.size)))
			_key(KEY_ALT, false)
			await _frames(4)
			_check("releasing Alt puts it back", is_instance_valid(card) and popup.size == before and popup.position == home)

	# A plain text tooltip, with no card behind it.
	_move(center + Vector2(-400, -300))
	await _seconds(0.1)
	var plain := Button.new()
	plain.text = "Plain"
	plain.tooltip_text = "Plain text tooltip"
	root.add_child(plain)
	plain.position = Vector2(300, 300)
	plain.size = Vector2(120, 40)
	await _frames(2)
	var spot := plain.get_global_rect().get_center()
	_move(spot)
	await _seconds(0.05)
	_move(spot + Vector2(1, 0))
	var panel: Window = null
	for i in 40:
		await _seconds(0.05)
		panel = _find_tooltip(root)
		if panel != null:
			break
	_check("a plain text tooltip opens", panel != null)
	if panel != null:
		_check("and slides in too", panel.has_meta(&"slide"))
	_end()

func _end() -> void:
	print("failed: %d" % failed)
	quit(1 if failed > 0 else 0)

func _move(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	Input.parse_input_event(motion)

func _key(code: int, down: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = down
	Input.parse_input_event(key)

func _find_card(node: Node) -> AbilityCard:
	if node is AbilityCard:
		return node
	for child in node.get_children(true):
		var found := _find_card(child)
		if found != null:
			return found
	return null

func _find_tooltip(node: Node) -> Window:
	if TooltipSlide.is_tooltip(node):
		return node as Window
	for child in node.get_children(true):
		var found := _find_tooltip(child)
		if found != null:
			return found
	return null

func _frames(count: int) -> void:
	for i in count:
		await process_frame

func _seconds(time: float) -> void:
	await create_timer(time).timeout
