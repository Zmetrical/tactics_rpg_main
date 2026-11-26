extends Control
## A run screen drawn beside the world thing it belongs to (docs/ui/spatial_ui.md), in the unit profile panel's language
## (ui/hud/unit_panel_3d.gd): the panel is laid out flat by Controls in a SubViewport, shown tilted through
## shaders/pseudo3d_panel.gdshader, and placed beside its anchor every frame (flipping side at the screen edge).
## Unlike the profile panel it is interactive: mouse events are mapped back through the tilt (the shader's maths reversed) and
## pushed into the viewport, so the page's own Buttons, hover and scrolling work as usual.
## Holds one page (a Control) under a title row, with the anchor's diamond portrait breaking out of the frame on the anchor side.
## Motion (docs/ui/motion_rules.md): it opens out from its anchor's side (back-out) and closes the same way (cubic-in); it moves
## `Screen`, never the panel's own position, which _place() owns.

const Palette = preload("res://ui/theme/gbc_palette.gd")
const DiamondPortrait = preload("res://ui/hud/diamond_portrait.gd")
const PANEL_SHADER := preload("res://shaders/pseudo3d_panel.gdshader")
const THEME := preload("res://ui/theme/tactics_theme.tres")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const PanelRig = preload("res://ui/spatial/panel_rig.gd")   # its screen_slide: where the pixel-snapped picture is drawn

## LEFT / RIGHT: same values as UnitPanel3D.PanelSide (a profile panel can be placed opposite this one). BELOW: too wide for
## either side (owner, 2026-11-17): centred under the unit, its diamond centred on top, facing the camera untilted.
enum PanelSide { LEFT, RIGHT, BELOW }

const FLAT_W_DEFAULT := 320
const FRAME_W_DEFAULT := 252    # as the profile panel: the frame, and the portrait reaching back over it
const PORTRAIT_OVERLAP := 44
const LIFT := 16
const INNER_MARGIN := 6       # breathing room between the frame and its content
const TAPER := 0.16
const GAP := 10
const MARGIN := 8
const OPEN_TIME := 0.18
const CLOSE_TIME := 0.12
const OPEN_SCALE := 0.3

signal closed

var preferred_side: PanelSide = PanelSide.RIGHT
var _frame_w := FRAME_W_DEFAULT  # a page with long text (an event) asks for a wider frame: set_frame_width()
## The width the panel was given. Content that needs more widens the frame for as long as it is up, then it comes back here
## (bug 2026-11-18: a skill offer's card row left the hub menu 1062 px wide).
var _base_w := FRAME_W_DEFAULT
var _flat_w := FLAT_W_DEFAULT
var _extra := 0                  # a card wider than the frame widens the panel by this, on the side away from the anchor
var _total_w := FLAT_W_DEFAULT   # _flat_w + _extra: the viewport, the quad, placement and the mouse use this
var _relayout_queued := false
var passive := false        # a tag: display only, every click goes to the room
var above := false          # placed centred above its anchor (an interact tag), not beside it
## In the middle (owner, 2026-11-18): always under its anchor (PanelSide.BELOW), facing the camera, the diamond on top and the
## content centred in the frame. The hub's menu, the shop and the campfire.
var middle := false
## The one width every middle panel shares, wider than a side panel (owner, 2026-11-18).
const MIDDLE_W := 480
## A centre panel docks at the screen's bottom centre, this far clear (owner, 2026-11-18: "update every centre spatial to be
## like this at the bottom", as the fight's attack preview): it never lands on a unit standing close.
var dock_bottom := false
const DOCK_MARGIN := 8.0
var _bare := false          # no portrait: the frame is the whole panel (an interact tag)
var forward_keys := false   # keys go to the page too (an event card: any key shows all the text, 1-9 pick)

var _viewport: SubViewport
var _flat: Control
var _frame: PanelContainer
var _pad: MarginContainer        # keeps the content clear of the portrait reaching back over the frame
var _box: VBoxContainer
var _title: Label
var _subtitle: Label
var _portrait: Control
var _page: Control = null
## The selected entry's card hanging under the frame (a skill card). An item's card is a panel of its own: _companion.
var _card: Control = null
var _companion: Control = null       # an item's card: its own SpatialPanel, left of the centre panel or on the unit's other side
## The layout rule's slot (docs/ui/spatial_ui.md 0, panel_rig.gd): with a rig, this panel puts its diamond on that slot around
## the member `_rig` returns, instead of beside its anchor. S: the centre panel; W: a preview; E: a member's own panel.
var _rig := Callable()
var _slot := 0
## A hinge given straight as a screen point (a fight's face-off: midway between attacker and target), instead of a member.
var _rig_screen := Callable()
var _screen: TextureRect
var _material: ShaderMaterial
var _camera: Camera3D = null
var _anchor := Callable()
var _half_world := 0.5
var _side: PanelSide = PanelSide.RIGHT
var _side_applied := false
var _far_is_right := false
var _height := 64
var _open := false
var _tween: Tween = null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport = SubViewport.new()
	_viewport.transparent_bg = true
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.handle_input_locally = true
	add_child(_viewport)
	_flat = Control.new()
	_flat.theme = THEME
	_flat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport.add_child(_flat)
	_frame = PanelContainer.new()
	_flat.add_child(_frame)
	_pad = MarginContainer.new()
	_frame.add_child(_pad)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	_pad.add_child(_box)
	_title = Label.new()
	_title.theme_type_variation = &"TitleLabel"
	_box.add_child(_title)
	_subtitle = Label.new()
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.modulate = Color(1, 1, 1, 0.75)
	_subtitle.visible = false
	_box.add_child(_subtitle)
	_box.add_child(HSeparator.new())
	_portrait = DiamondPortrait.new()
	_flat.add_child(_portrait)
	_screen = TextureRect.new()
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_material = ShaderMaterial.new()
	_material.shader = PANEL_SHADER
	_material.set_shader_parameter("taper", TAPER)
	_screen.material = _material
	_screen.texture = _viewport.get_texture()
	add_child(_screen)
	visible = false

## Follow a point in the world (`anchor` returns it); the panel keeps `half_width_world` (plus GAP px) clear of it.
func track(camera: Camera3D, anchor: Callable, half_width_world: float) -> void:
	_camera = camera
	_anchor = anchor
	_half_world = half_width_world

## The anchor's name and portrait: `letter` stands in a diamond of `accent` (a prop has no sprite); `subtitle` is one short line.
func set_head(title: String, letter: String, accent: Color, subtitle := "") -> void:
	_title.text = title
	_title.visible = title != ""   # a page with its own title (an event card) leaves the row out
	_box.get_child(2).visible = title != ""   # and the line under it
	_subtitle.text = subtitle
	_subtitle.visible = subtitle != ""
	_portrait.set_view({"accent": accent, "letter": letter, "sprite_tex": null, "sprite_rect": Rect2()})

## Makes this a middle panel at the shared width. Call before set_page().
func set_middle() -> void:
	middle = true
	dock_bottom = true
	set_frame_width(MIDDLE_W)

## A wider frame for long text (the portrait still breaks out of it on the anchor side). Call before set_page().
func set_frame_width(w: int) -> void:
	_base_w = w
	_frame_w = w
	_flat_w = w + (FLAT_W_DEFAULT - FRAME_W_DEFAULT)

## A bare panel (an interact tag): no portrait, `w` px wide, display only. Call before set_page().
func set_bare(w: int) -> void:
	_bare = true
	passive = true
	_base_w = w
	_frame_w = w
	_flat_w = w
	_portrait.visible = false

## A unit's own portrait in the diamond (UnitView.build's view: sprite, accent), for a panel that belongs to a member.
func set_portrait(view: Dictionary) -> void:
	_portrait.set_view(view)

## The panel's content, laid out flat at _frame_w wide. Replaces the last page.
func set_page(page: Control) -> void:
	if _page != null:
		_page.queue_free()
	_page = page
	# The frame's inner width: its box margins and the room the portrait takes are not content.
	var box_x := _frame.get_theme_stylebox(&"panel").get_minimum_size().x if _frame.has_theme_stylebox(&"panel") else 0.0
	_page.minimum_size_changed.connect(_queue_relayout)   # a note shown or hidden, rows added: the frame follows
	_page.custom_minimum_size.x = _frame_w - box_x - INNER_MARGIN - (INNER_MARGIN if _bare else PORTRAIT_OVERLAP + 4)
	_page.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_box.add_child(_page)
	relayout()

## After the page changed its rows: size the viewport to the content again.
func relayout() -> void:
	await get_tree().process_frame   # containers settle first
	if not is_inside_tree():
		return
	var need := _frame.get_combined_minimum_size()
	# The content needs more than the frame was given (a long word, a skill offer's card row): the frame grows, it never
	# clips. When the content is narrow again, the frame goes back to the width it was given.
	_frame_w = maxi(_base_w, int(ceilf(need.x)))
	_flat_w = _frame_w + (0 if _bare else FLAT_W_DEFAULT - FRAME_W_DEFAULT)
	var frame_h := int(ceilf(need.y)) if _bare else maxi(int(ceilf(need.y)), DiamondPortrait.SIZE)
	if _slot == PanelRig.Slot.W or _slot == PanelRig.Slot.E:
		frame_h = maxi(frame_h, int(PanelRig.SIDE_MIN_H))   # a side slot: at least a profile tall
	var top := _top_off()
	_height = top + frame_h
	_extra = 0
	if _card != null and is_instance_valid(_card):
		var card_size := _card.get_combined_minimum_size()
		_card.size = card_size
		_extra = maxi(0, int(ceilf(card_size.x)) - _frame_w)   # it hangs from the frame's near edge and grows outward
		_height = top + frame_h + 4 + int(ceilf(card_size.y))
	_total_w = _flat_w + _extra
	_viewport.size = Vector2i(_total_w, _height)
	_flat.size = Vector2(_total_w, _height)
	_frame.size = Vector2(_frame_w, frame_h)   # shrinks back too, when the page got smaller
	size = Vector2(_total_w, _height + _lift())
	_screen.size = size
	_material.set_shader_parameter("panel_size", Vector2(_total_w, _height))
	_material.set_shader_parameter("lift", float(_lift()))
	_apply_side()
	_place()

func _queue_relayout() -> void:
	if _relayout_queued:
		return
	_relayout_queued = true
	await relayout()
	_relayout_queued = false

## The selected entry's card (a skill card, tooltip_card.gd) hangs under the frame, like the ability card under a combat
## profile; null folds it away.
## `head` = {letter, accent} (an item): the card is a panel of its own with that diamond (layout rule, docs/ui/spatial_ui.md
## 0, owner 2026-11-18): left of a centre panel, or on a unit's other side for a panel beside the unit.
func show_card(card: Control, head: Dictionary = {}) -> void:
	if _card != null:
		_card.queue_free()
	_card = null
	if _companion != null and (card == null or head.is_empty()):
		_companion.close()
	if card != null and not head.is_empty():
		_show_companion(card, head)
		relayout()
		return
	_card = card
	if _card != null:
		_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_flat.add_child(_card)
	relayout()

func _show_companion(card: Control, head: Dictionary) -> void:
	if _companion == null:
		_companion = get_script().new()
		_companion.passive = true
		get_parent().add_child(_companion)
	_companion.set_head("", String(head.get("letter", "?")), head.get("accent", Palette.ACCENT))
	_companion.set_frame_width(FRAME_W_DEFAULT)   # grows to the card
	_companion.set_page(card)
	if _slot != PanelRig.Slot.NONE and _rig.is_valid():   # on the rig: the member's left
		_companion.track(_camera, _rig, _half_world)
		_companion.set_rig(_rig, PanelRig.Slot.W)
	else:   # no rig: on the anchor's other side
		_companion.preferred_side = _other_side()
		_companion.track(_camera, _anchor, _half_world)
	if not _companion.is_open():
		_companion.open()

## Puts this panel on `slot` around the member `rig` returns (panel_rig.gd). A centre panel (S) is a middle panel. An open
## preview follows to the new member.
func set_rig(rig: Callable, slot: int) -> void:
	_rig = rig
	_slot = slot
	if slot == PanelRig.Slot.S:
		middle = true
	if _companion != null and is_instance_valid(_companion) and _companion.is_open() and slot != PanelRig.Slot.W:
		_companion.set_rig(rig, PanelRig.Slot.W)

## A hinge given as a screen point each frame (`hinge` returns a Vector2), on `slot`: a fight's decision panel.
func set_rig_screen(hinge: Callable, slot: int) -> void:
	_rig_screen = hinge
	set_rig(Callable(), slot)

## The diamond icon's centre on screen: what the rig lines up.
func diamond_point() -> Vector2:
	return position + _portrait.position + Vector2.ONE * DiamondPortrait.SIZE * 0.5

func _other_side() -> PanelSide:
	return PanelSide.LEFT if _side == PanelSide.RIGHT else PanelSide.RIGHT

func _exit_tree() -> void:
	if _companion != null and is_instance_valid(_companion):
		_companion.queue_free()

func current_side() -> PanelSide:
	return _side

func is_open() -> bool:
	return _open

## Opens out of the anchor's side: small at the edge next to it, then full size (back-out).
func open() -> void:
	_open = true
	visible = true
	_place()
	_screen.position = Vector2.ZERO
	_screen.pivot_offset = _anchor_edge()
	_screen.scale = Vector2.ONE * OPEN_SCALE
	_kill_tween()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_screen, "scale", Vector2.ONE, OPEN_TIME)

## Folds back into the edge it grew from (cubic-in), then hides and says `closed`.
func close() -> void:
	if not _open:
		return
	_open = false
	if _companion != null and is_instance_valid(_companion):
		_companion.close()   # the item card goes with its panel
	_screen.pivot_offset = _anchor_edge()
	_kill_tween()
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_property(_screen, "scale", Vector2.ONE * OPEN_SCALE, CLOSE_TIME)
	await _tween.finished
	visible = false
	closed.emit()

## The point of the panel that touches its anchor: it grows out of there and folds back into it. A tag above its prop: the
## middle of its bottom edge. A panel beside its anchor: the middle of the near side (the side the portrait is on).
func _anchor_edge() -> Vector2:
	if above:
		return Vector2(size.x * 0.5, size.y)
	return Vector2(size.x if _far_is_right else 0.0, size.y * 0.5)

func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()

# --- Placement (as unit_panel_3d.gd _place) -------------------------------------------------------------------------------

func _process(_delta: float) -> void:
	if _open:
		_place()

func _place() -> void:
	if _slot != PanelRig.Slot.NONE and (_rig_screen.is_valid() or (_camera != null and _rig.is_valid())):
		_place_on_rig()
		return
	if _camera == null or not _anchor.is_valid():
		return
	var world: Vector3 = _anchor.call()
	if _camera.is_position_behind(world):
		return
	var p := _camera.unproject_position(world) - Stage3D.screen_slide   # where it is drawn (the pixel snap slides the picture)
	var half := absf((_camera.unproject_position(world + _camera.global_transform.basis.x * _half_world) - p).x)
	var vp := get_viewport_rect().size
	var left_x := p.x - half - GAP - _total_w
	var right_x := p.x + half + GAP
	var side: int = PanelSide.BELOW if middle else (PanelSide.RIGHT if above else choose_side(preferred_side, left_x, right_x, _total_w, vp.x))
	var x := left_x if side == PanelSide.LEFT else right_x
	var y := p.y - (LIFT + _frame.size.y * 0.5)   # by the frame: an unfolding card grows downward and leaves it where it is
	if side == PanelSide.BELOW:
		x = p.x - (_frame.position.x + _frame_w * 0.5)   # its frame centred under the unit, its diamond on top (a side card to the left)
		y = p.y + GAP
	if above:
		x = p.x - _total_w * 0.5
		y = p.y - size.y - GAP
	x = clampf(x, MARGIN, maxf(vp.x - _total_w - MARGIN, MARGIN))
	y = clampf(y, MARGIN, maxf(vp.y - size.y - MARGIN, MARGIN))
	position = Vector2(roundf(x), roundf(y))
	_set_side(side)

func _set_side(side: int) -> void:
	if side == _side and _side_applied:
		return
	_side = side
	_side_applied = true
	_far_is_right = side == PanelSide.LEFT   # the edge next to the anchor is the one that recedes
	_material.set_shader_parameter("far_is_right", _far_is_right)
	_apply_side()
	if _companion != null and is_instance_valid(_companion) and _slot == PanelRig.Slot.NONE:
		_companion.preferred_side = _other_side()   # the item card keeps to the unit's other side
	_queue_relayout()   # below adds the diamond's half on top: a new height

## On the rig (panel_rig.gd): this panel's diamond on its slot around the member. The centre panel also sets how far the whole
## diamond rises to stay on screen; the side panels follow it.
func _place_on_rig() -> void:
	var hinge := Vector2.ZERO   # the member's screen point, before the shared shift
	if _rig_screen.is_valid():
		hinge = _rig_screen.call()
	else:
		var world: Vector3 = _rig.call()
		if _camera.is_position_behind(world):
			return
		hinge = PanelRig.member_point(_camera, world, Stage3D.screen_slide) - Vector2(0.0, PanelRig.shift_y)
	_set_side(PanelSide.BELOW if _slot == PanelRig.Slot.S else (PanelSide.LEFT if _slot == PanelRig.Slot.W else PanelSide.RIGHT))
	var local := _portrait.position + Vector2.ONE * DiamondPortrait.SIZE * 0.5
	var vp := get_viewport_rect().size
	if _slot == PanelRig.Slot.S and dock_bottom:   # docked: the frame centred across the screen, its bottom DOCK_MARGIN clear
		PanelRig.shift_y = 0.0
		position = Vector2(roundf(vp.x * 0.5 - (_frame.position.x + _frame_w * 0.5)), roundf(vp.y - DOCK_MARGIN - size.y))
		return
	if _slot == PanelRig.Slot.S:
		var top0 := PanelRig.point(hinge, _slot).y - local.y
		PanelRig.shift_y = PanelRig.fit_shift(top0 + size.y, vp.y)
	var pos := PanelRig.point(hinge + Vector2(0.0, PanelRig.shift_y), _slot) - local
	pos.x = clampf(pos.x, MARGIN, maxf(vp.x - _total_w - MARGIN, MARGIN))
	position = Vector2(roundf(pos.x), roundf(pos.y))

## Which side: the preferred one if it fits, else the other, else BELOW (too wide for either).
static func choose_side(preferred: int, left_x: float, right_x: float, total_w: float, vp_w: float) -> int:
	var fits_left := left_x >= MARGIN
	var fits_right := right_x + total_w <= vp_w - MARGIN
	if preferred == PanelSide.LEFT:
		return PanelSide.LEFT if fits_left else (PanelSide.RIGHT if fits_right else PanelSide.BELOW)
	return PanelSide.RIGHT if fits_right else (PanelSide.LEFT if fits_left else PanelSide.BELOW)

## Below: half the diamond sits above the frame's top edge. Beside: none.
func _top_off() -> int:
	return DiamondPortrait.SIZE / 2 if _side == PanelSide.BELOW and not _bare else 0

## Below faces the camera: no lift, no taper.
func _lift() -> int:
	return 0 if _side == PanelSide.BELOW else LIFT

## Left of the anchor: frame on the left, portrait on the right next to the anchor. Right of it: mirrored. Below: the frame
## centred, the diamond centred on its top edge, the card centred under it.
func _apply_side() -> void:
	_material.set_shader_parameter("taper", 0.0 if _side == PanelSide.BELOW else TAPER)   # below: faces the camera
	_material.set_shader_parameter("lift", float(_lift()))
	if _page != null:   # below, the frame is centred on the anchor: so is its content (a wide frame left it on the left)
		_page.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if _side == PanelSide.BELOW else Control.SIZE_SHRINK_BEGIN
	if _side == PanelSide.BELOW:
		var top := float(_top_off())
		_frame.position = Vector2(roundf((_total_w - _frame_w) * 0.5), top)
		_portrait.position = Vector2(roundf((_total_w - DiamondPortrait.SIZE) * 0.5), 0.0)
		if _card != null and is_instance_valid(_card):
			_card.position = Vector2(roundf((_total_w - _card.size.x) * 0.5), top + _frame.size.y + 4)
		_pad.add_theme_constant_override("margin_top", INNER_MARGIN + (0 if _bare else DiamondPortrait.SIZE / 2))
		_pad.add_theme_constant_override("margin_left", INNER_MARGIN)
		_pad.add_theme_constant_override("margin_right", INNER_MARGIN)
		_pad.add_theme_constant_override("margin_bottom", INNER_MARGIN)
		_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	var portrait_right := _side == PanelSide.LEFT
	var base := float(_extra) if portrait_right else 0.0   # the extra width lies on the far side, away from the anchor
	_frame.position = Vector2(base + (0.0 if portrait_right else float(_flat_w - _frame_w)), 0.0)
	_portrait.position = Vector2(base + (_frame_w - PORTRAIT_OVERLAP if portrait_right else _flat_w - _frame_w - (DiamondPortrait.SIZE - PORTRAIT_OVERLAP)), (_frame.size.y - DiamondPortrait.SIZE) / 2)
	if _slot != PanelRig.Slot.NONE:   # on the rig: the diamond near the bottom, one bottom line with the profile; it grows up
		_portrait.position.y = _frame.size.y - PanelRig.SIDE_DIAMOND_UP - DiamondPortrait.SIZE * 0.5
	if _card != null and is_instance_valid(_card):
		# Under the frame, its near edge level with the frame's near edge (the side the anchor is on).
		var near_x := _frame.position.x + _frame_w - _card.size.x if portrait_right else _frame.position.x
		_card.position = Vector2(maxf(near_x, 0.0), _frame.size.y + 4)
	# The portrait covers PORTRAIT_OVERLAP px of the frame on its side: the content stays clear of it.
	_pad.add_theme_constant_override("margin_right" if portrait_right else "margin_left", INNER_MARGIN if _bare else PORTRAIT_OVERLAP + 4)
	_pad.add_theme_constant_override("margin_left" if portrait_right else "margin_right", INNER_MARGIN)
	_pad.add_theme_constant_override("margin_top", INNER_MARGIN)
	_pad.add_theme_constant_override("margin_bottom", INNER_MARGIN)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if portrait_right else HORIZONTAL_ALIGNMENT_RIGHT

# --- Mouse through the tilt -------------------------------------------------------------------------------------------------

## The shader's own maths, run backwards: the flat point drawn at `quad_pos` (relative to this panel). (-1, -1) off the panel.
func to_flat(quad_pos: Vector2) -> Vector2:
	var total := float(_height)
	var o := Vector2(floorf(quad_pos.x), floorf(quad_pos.y)) + Vector2(0.5, 0.5)
	if o.x < 0.0 or o.x >= float(_total_w):
		return Vector2(-1.0, -1.0)
	var t := o.x / float(_total_w)
	if not _far_is_right:
		t = 1.0 - t
	var k := 1.0 - (0.0 if _side == PanelSide.BELOW else TAPER) * t
	var center_y := float(_lift()) + total * 0.5 - float(_lift()) * t
	var sy := total * 0.5 + (o.y - center_y) / k
	if sy < 0.0 or sy >= total:
		return Vector2(-1.0, -1.0)
	return Vector2(floorf(o.x), floorf(sy))

## The page's inner width (what a page laid out by hand should fit in).
func page_width() -> float:
	return _page.custom_minimum_size.x if _page != null else 0.0

func _input(event: InputEvent) -> void:
	if passive:
		return
	if _open and forward_keys and event is InputEventKey:
		_viewport.push_input(event, true)
		return
	# A hidden panel takes no clicks: an open panel whose screen was hidden (the combat preview's bench, when the Full fight
	# tab shows) still sat over the tabs and ate their clicks (owner, 2026-11-19: "clicking One skill does not take me there").
	if not _open or not (event is InputEventMouse) or not is_visible_in_tree():
		return
	var flat := to_flat((event as InputEventMouse).position - global_position - _screen.position)
	var over := flat.x >= 0.0 and _hits_content(flat)
	var ev := event.duplicate() as InputEventMouse
	ev.position = flat if over else Vector2(-1000, -1000)   # off the panel: hover leaves its buttons
	ev.global_position = ev.position
	if over or event is InputEventMouseMotion:
		_viewport.push_input(ev, true)
	if over:
		get_viewport().set_input_as_handled()   # the room under the panel does not see this click

## The frame or the portrait is drawn there (the transparent corners pass clicks to the room).
func _hits_content(flat: Vector2) -> bool:
	return Rect2(_frame.position, _frame.size).has_point(flat) or Rect2(_portrait.position, _portrait.size).has_point(flat)
