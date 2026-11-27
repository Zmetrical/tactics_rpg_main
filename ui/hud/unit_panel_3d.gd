extends Control
## Fire Emblem-style unit panel: a framed box holding the name, the HP number and the vitals bars (HP, Armor, Barrier) with the Shred / Fracture pips,
## and a big diamond portrait breaking out of the frame on the side next to the unit. The HP bar's end runs under the portrait. On the unit's other side it's all mirrored. An ability's card unfolds below the profile, like an accordion. The SAME panel is used for the
## current unit, the hovered unit and the attack target, player or enemy. Faked in 2D, no 3D nodes:
##   1. the flat panel lives in a SubViewport (Viewport/Flat) and is drawn normally by Controls;
##   2. Screen shows that viewport through shaders/pseudo3d_panel.gdshader, which tapers and
##      lifts one edge (pixel for pixel, no filtering);
##   3. every frame the panel is placed beside the tracked unit's sprite on screen, using the
##      stage camera. Right of the sprite for the current unit (left for hover / target); near a screen edge it stays on its side, against the edge, and moves above the sprite if it would cover it.
## Display only: it ignores the mouse. Data comes in as UnitView dictionaries.

const PanelRig = preload("res://ui/spatial/panel_rig.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const DiamondPortrait = preload("res://ui/hud/diamond_portrait.gd")
const StatBar = preload("res://ui/hud/stat_bar.gd")
const AbilityCard = preload("res://ui/hud/ability_card.gd")
const Icons = preload("res://ui/shared/icons.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")   # its screen_slide: where the pixel-snapped picture is drawn

enum PanelSide { LEFT, RIGHT }
enum SideMode { FIXED, MAP_CENTER, OPPOSITE }

const FLAT_W := 320
const H_BASE := 136   # 128 + 8: the Armor and Barrier bars are 18 px with their points inside
const REACH_H := 24   # an enemy's profile is this much taller: its Range and Move row
## The frame's width, and how far the portrait reaches back over it. The Armor and Barrier meters stop short of the portrait.
const FRAME_W := 252
const PORTRAIT_OVERLAP := 44
## How far the HP bar runs past the frame's padding, and how much of it is under the portrait, on average.
const HP_TUCK_REACH := 24.0
const HP_TUCK_HIDDEN := 40.0
## Pixels the far edge rises (also the quad's headroom). Must match the shader's `lift`.
const LIFT := 16
## Gap between the sprite's edge and the panel, and the keep-clear margin at the screen edge.
const GAP := 10
const MARGIN := 8
const SIDE_HYSTERESIS := 24.0   # pixels; stops the panel flipping back and forth while the camera turns
## The panel's reactions to an attack (feel_recoil, feel_jolt). Pixels and real seconds. They move Screen, not
## the panel: _place() owns the panel's position.
const FEEL_RECOIL := 8.0
const FEEL_RECOIL_TIME := 0.05
const FEEL_SETTLE_TIME := 0.22
const FEEL_JOLT := 7.0
const FEEL_JOLT_STEP := 0.04
const FEEL_ARRIVE_SCALE := 0.3
const FEEL_ARRIVE_TIME := 0.16
## The card below the profile: how far its top tucks under the profile's frame, how long it takes to open and close, and the hotbar's room below it.
const CARD_TUCK := 2
const FEEL_UNFOLD_TIME := 0.2
const FEEL_FOLD_TIME := 0.15
const CARD_CLEAR_BELOW := 190
const FEEL_COST_INSET := Vector2(40.0, 24.0)
const FEEL_DODGE := 16.0
const FEEL_DODGE_OUT := 0.1
const FEEL_DODGE_BACK := 0.22
const FEEL_SAG := 8.0
const FEEL_SAG_TIME := 0.25
const FEEL_SAG_GREY := 0.75

@export var preferred_side: PanelSide = PanelSide.LEFT
## FIXED: always preferred_side.
## MAP_CENTER: side follows where the map centre is on screen, so it changes as the camera rotates.
## OPPOSITE: always the side the `opposite_of` panel is NOT on.
@export var side_mode: SideMode = SideMode.FIXED
## MAP_CENTER only. true = the panel sits on the side facing the map centre.
## false = on the outer side, over the empty space around the map, so it covers fewer tiles.
@export var toward_center := false
## true = never hop to the other side of the sprite when the preferred side is off screen (that
## is what dropped the panel into the middle of the map). The panel stays against the screen edge
## and, if that would cover the sprite, moves above it (or below when there is no room above).
@export var stay_on_side := true
## true = the parent places the panel (a container or a fixed position), it never tracks a unit.
## show_panel() just makes it visible, and the card is drawn flat (no tilt, no headroom). The battle leaves this false.
@export var docked := false
@export_range(0.0, 0.5) var taper := 0.16
## Pixels kept clear under the panel, on top of any footer (which is already part of the panel's size).
@export var extra_below := 0

@onready var _screen: TextureRect = %Screen
@onready var _viewport: SubViewport = %Viewport
@onready var _flat: PanelContainer = %Flat
@onready var _portrait: DiamondPortrait = %Portrait
@onready var _name: Label = %NameLabel
@onready var _team: Label = %TeamTag
@onready var _hp_number: Label = %HpNumber
@onready var _hp: StatBar = %HpBar
@onready var _barrier: StatBar = %BarrierBar
@onready var _armor: StatBar = %ArmorBar

var _camera: Camera3D = null
var _anchor := Callable()
var _half_world := 1.0
var _active := false
var _height := H_BASE   # the profile plus however much of the card is open
var _extra := 0          # the Range / Move row, when there is one
var _reach_row: HBoxContainer = null
var _footer_h := 0   # transparent strip under the card, inside the same flat viewport (see set_footer)
var _far_is_right := true
var _side: PanelSide = PanelSide.LEFT
var _material: ShaderMaterial = null
var _side_applied := false
var _card: AbilityCard = null
var _feel: Tween = null
var _fold: Tween = null   # apart from _feel: a blow's kick must not stop the card opening
var _fold_open := 1.0     # how much of the card shows, 0 to 1
var _retiring := false   # the card is on its way out: nothing may interrupt that but feel_stop()
var map_center := Callable()   # () -> Vector3, world position of the map centre
var opposite_of: Control = null   # a UnitPanel3D
## () -> Vector3, the other unit of the pair (Vector3.INF = none): the profile goes on the side away from it, so the two
## profiles open outwards and never sit between the units (owner, 2026-11-27).
var away_from := Callable()
## The layout rule's slot (docs/ui/spatial_ui.md 0, ui/spatial/panel_rig.gd): with a rig, this profile puts its diamond on
## that slot around the member, so it lines up with the run screen's centre panel and preview and never moves when they do.
var _rig := Callable()
var _rig_slot := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = (_screen.material as ShaderMaterial).duplicate() as ShaderMaterial
	_screen.material = _material
	_screen.texture = _viewport.get_texture()
	_hp.number_label = _hp_number
	_armor.fill_color = Palette.PHYSICAL_ARMOR
	_barrier.fill_color = Palette.MAGIC_BARRIER
	_hp.tuck_reach = HP_TUCK_REACH
	_hp.tuck_hidden = HP_TUCK_HIDDEN
	_armor.end_trim = float(PORTRAIT_OVERLAP)
	_barrier.end_trim = float(PORTRAIT_OVERLAP)
	_armor.pip_color = Palette.ARMOR_SHRED
	_barrier.pip_color = Palette.FRACTURE
	_apply_height()
	_apply_side()
	visible = false

## Follow a point in the world (the unit's chest). `half_width_world` is half the sprite's width in
## world units; the panel keeps that far (plus GAP pixels) from the sprite.
func track(camera: Camera3D, anchor: Callable, half_width_world: float) -> void:
	_camera = camera
	_anchor = anchor
	_half_world = half_width_world

func show_panel() -> void:
	var arriving := not _active
	_active = true
	if docked:
		visible = true
		return
	_place()
	if arriving and visible:
		_slide_out_of_unit()

## The panel comes out from behind its unit, like a tab: small at the edge beside the sprite, then full size.
func _slide_out_of_unit() -> void:
	_screen.position = Vector2((float(FLAT_W) * 0.5) * (1.0 if _far_is_right else -1.0) * (1.0 - FEEL_ARRIVE_SCALE), 0.0)
	_screen.scale = Vector2.ONE * FEEL_ARRIVE_SCALE
	var t := _feel_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_screen, "position", Vector2.ZERO, FEEL_ARRIVE_TIME)
	t.tween_property(_screen, "scale", Vector2.ONE, FEEL_ARRIVE_TIME)

func hide_panel() -> void:
	feel_stop()
	_active = false
	visible = false

func is_active() -> bool:
	return _active

func current_side() -> PanelSide:
	return _side

## `same_unit` = the same unit as the last view (bars slide instead of snapping).
func set_view(view: Dictionary, same_unit: bool = false) -> void:
	_portrait.set_view(view)
	_name.text = view["name"]
	_team.text = view["team"]
	_set_reach(view)
	_name.add_theme_color_override("font_color", view["accent"])   # the name says whose side it is
	_hp.fill_color = Palette.hp_color(float(view["hp"]) / maxf(float(view["max_hp"]), 1.0))
	var snap := not same_unit
	_hp.set_values(view["hp"], view["max_hp"], snap)
	# Armor and Barrier are resistance, not pools: always full, their points inside.
	_barrier.numbers_text = String(view.get("barrier_text", ""))
	_armor.numbers_text = String(view.get("armor_text", ""))
	_barrier.set_values(view["barrier"], view["max_barrier"], true)
	_armor.set_values(view["armor"], view["max_armor"], true)
	_armor.set_stacks(view["shred"], view["max_stacks"], same_unit)
	_barrier.set_stacks(view["fracture"], view["max_stacks"], same_unit)

## An enemy's profile ends in "[range] 5   [move] 4". The player's have no such row.
func _set_reach(view: Dictionary) -> void:
	var has := view.has("reach")
	if has and _reach_row == null:
		_reach_row = HBoxContainer.new()
		_reach_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_reach_row.add_theme_constant_override("separation", 6)
		_reach_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for icon: String in ["range", "move"]:
			var pic := TextureRect.new()
			pic.texture = Icons.keyword_icon(icon)
			pic.self_modulate = Palette.INK
			pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			pic.custom_minimum_size = Vector2(16, 16)
			pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_reach_row.add_child(pic)
			var value := Label.new()
			value.name = icon.capitalize()
			value.custom_minimum_size = Vector2(40, 0)
			_reach_row.add_child(value)
		_armor.get_parent().add_child(_reach_row)
	if _reach_row != null:
		_reach_row.visible = has
	if has:
		(_reach_row.get_node(^"Range") as Label).text = str(view["reach"])
		(_reach_row.get_node(^"Move") as Label).text = str(view["walk"])
	var extra := REACH_H if has else 0
	if extra != _extra:
		_extra = extra
		if _card != null:
			_card.position.y = float(H_BASE + _extra - CARD_TUCK)
		_apply_height()

## Marks what an attack would take off HP (UnitView.forecast(): to_hp). {} clears.
func set_preview(forecast: Dictionary) -> void:
	if forecast.has("to_hp_min"):   # a range: the sure part dark, the maybe part a lighter shade (the face-off, owner 2026-11-18; no stripes, 2026-11-19)
		_hp.set_preview_range(int(forecast["to_hp_min"]), int(forecast["to_hp_max"]))
	else:
		_hp.set_preview(int(forecast.get("to_hp", 0)))

## Hangs `node` under the card INSIDE the flat viewport, so the tilt shader bends it together with the card
## (the target panel's CONFIRM / CANCEL). `height` is the strip it needs under the card; the card keeps its own
## height. Controls in there cannot take the mouse: use to_flat() to find out what a screen point is over.
## The caller positions the node (viewport coordinates: y = H_BASE is the top of the strip).
func set_footer(node: Control, height: int) -> void:
	_footer_h = height
	node.reparent(_viewport, false)
	node.theme = _flat.theme   # the viewport breaks theme inheritance
	_apply_height()

## Shows an ability's card below the unit's profile, in the same tilted picture (the attack preview and the attack itself).
## It starts open: unfold_card() plays the opening. tip = AbilityText.tooltip().
func show_card(tip: Dictionary) -> void:
	feel_stop()
	_free_card()
	var shown := tip.duplicate()
	shown["display_only"] = true
	shown["hints"] = []   # nothing here takes keys
	shown["compact"] = true   # the top only, so the board stays in view
	_card = AbilityCard.new(shown)
	_card.resized.connect(_fit_card)
	_viewport.add_child(_card)
	_card.position = Vector2(0.0, float(H_BASE + _extra - CARD_TUCK))
	_fold_open = 1.0
	_apply_height()
	_replace()

## The face-off: the card's cost pulses while the player decides.
func set_card_cost_pending(on: bool) -> void:
	if _card != null and _card.has_method(&"set_cost_pending"):
		_card.set_cost_pending(on)

## A wordy card with long gear lines can outgrow the portrait height. The viewport follows, so nothing is cut off.
func _fit_card() -> void:
	_apply_height()
	_replace()

## The card opens downward from under the profile. No overshoot: past fully open there is nothing more to show.
func unfold_card() -> void:
	if _card == null:
		return
	_set_fold(0.0)
	_fold_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).tween_method(_set_fold, 0.0, 1.0, FEEL_UNFOLD_TIME)

## The card closes back up under the profile, and then it's gone.
func fold_card() -> void:
	if _card == null or _retiring:
		return
	_retiring = true
	var t := _fold_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_method(_set_fold, _fold_open, 0.0, FEEL_FOLD_TIME)
	t.tween_callback(clear_card)

func _set_fold(amount: float) -> void:
	_fold_open = amount
	_apply_height()
	_replace()

func _fold_tween() -> Tween:
	if _fold != null:
		_fold.kill()
	_fold = create_tween()
	_fold.set_ignore_time_scale(true)
	return _fold

## The screen point of the cost pips on a card, through the tilt: the shader's forward map, for the right end of its name bar.
func card_cost_point() -> Vector2:
	var total := float(_height + _footer_h)
	var flat := Vector2(float(FLAT_W) - FEEL_COST_INSET.x, float(H_BASE - CARD_TUCK) + FEEL_COST_INSET.y)
	var t := flat.x / float(FLAT_W)
	if not _far_is_right:
		t = 1.0 - t
	var drawn_y := _lift_px() + total * 0.5 - _lift_px() * t + (flat.y - total * 0.5) * (1.0 - _taper_now() * t)
	return position + Vector2(flat.x, drawn_y)

## The attack was committed: the card's cost pips empty.
func spend_card_cost() -> void:
	if _card != null:
		_card.spend_cost()

## The hit landed: the attacker's card kicks back against `dir` and settles. strength 1 hit, 2 crit, 3 kill.
func feel_recoil(dir: float, strength: int) -> void:
	if _retiring:
		return
	var t := _feel_tween()
	t.tween_property(_screen, "position", Vector2(-dir * FEEL_RECOIL * strength, 0.0), FEEL_RECOIL_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(_screen, "position", Vector2.ZERO, FEEL_SETTLE_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## This panel's unit took the hit: it shakes side to side. strength 1 hit, 2 crit, 3 kill.
func feel_jolt(strength: int) -> void:
	if _retiring:
		return
	var t := _feel_tween()
	var reach := FEEL_JOLT * strength
	for swing: float in [1.0, -0.8, 0.5, -0.3, 0.0]:
		t.tween_property(_screen, "position", Vector2(roundf(reach * swing), 0.0), FEEL_JOLT_STEP)

## The blow missed this panel's unit: it sidesteps `dir` a	nd comes back.
func feel_dodge(dir: float) -> void:
	if _retiring:
		return
	var t := _feel_tween()
	t.tween_property(_screen, "position", Vector2(dir * FEEL_DODGE, 0.0), FEEL_DODGE_OUT).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(_screen, "position", Vector2.ZERO, FEEL_DODGE_BACK).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## The attack missed: the card sags and loses its colour until it leaves.
func feel_sag() -> void:
	if _retiring:
		return
	var t := _feel_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(_screen, "position", Vector2(0.0, FEEL_SAG), FEEL_SAG_TIME)
	t.tween_method(_set_grey, 0.0, FEEL_SAG_GREY, FEEL_SAG_TIME)

func _set_grey(amount: float) -> void:
	_material.set_shader_parameter("desaturate", amount)

## Back to rest at once, with nothing still moving. A card on its way out finishes leaving, and one on its way in finishes opening.
func feel_stop() -> void:
	if _feel != null:
		_feel.kill()
		_feel = null
	if _fold != null:
		_fold.kill()
		_fold = null
		if not _retiring and _card != null:
			_set_fold(1.0)
	_screen.position = Vector2.ZERO
	_screen.scale = Vector2.ONE
	_set_grey(0.0)
	if _retiring:
		_retiring = false
		clear_card()

## One motion at a time. Ignores Engine.time_scale, or it would freeze during the hit-stop it has to land on.
func _feel_tween() -> Tween:
	if _feel != null:
		_feel.kill()
	_screen.pivot_offset = size * 0.5
	_feel = create_tween()
	_feel.set_ignore_time_scale(true)
	return _feel

## Turns the card to `tier` (1 = Base).
func set_card_tier(tier: int) -> void:
	if _card != null:
		_card.select(tier - 1)

## Back to the profile alone.
func clear_card() -> void:
	if _card == null:
		return
	_retiring = false
	feel_stop()
	_free_card()
	_apply_height()
	_replace()

func has_card() -> bool:
	return _card != null

func _free_card() -> void:
	if _card != null:
		_card.free()
		_card = null

## The size changed, so place the panel again even if the camera has not moved.
func _replace() -> void:
	_placed_world = Vector3.INF
	if _active and not docked:
		_place()

## The shader's own math, run backwards: the point of the flat viewport that is drawn at `quad_pos` (relative to
## this panel's top-left). Vector2(-1, -1) when nothing of the card is drawn there.
func to_flat(quad_pos: Vector2) -> Vector2:
	var total := float(_height + _footer_h)
	var o := Vector2(floorf(quad_pos.x), floorf(quad_pos.y)) + Vector2(0.5, 0.5)
	if o.x < 0.0 or o.x >= float(FLAT_W):
		return Vector2(-1.0, -1.0)
	var t := o.x / float(FLAT_W)
	if not _far_is_right:
		t = 1.0 - t
	var k := 1.0 - _taper_now() * t
	var center_y := _lift_px() + total * 0.5 - _lift_px() * t
	var sy := total * 0.5 + (o.y - center_y) / k
	if sy < 0.0 or sy >= total:
		return Vector2(-1.0, -1.0)
	return Vector2(floorf(o.x), floorf(sy))

## Screen rectangle of the panel quad (panel plus the headroom above it).
func screen_rect() -> Rect2:
	return Rect2(position, size)

var _placed_world := Vector3.INF
var _placed_cam := Transform3D()
var _placed_vp := Vector2.ZERO
var _placed_avoid := Rect2()

func _process(_delta: float) -> void:
	if not _active or docked:
		return
	# Re-place only when the anchor, the camera or the window changed: a still camera costs nothing.
	if _camera != null and _anchor.is_valid():
		var world: Vector3 = _anchor.call()
		var cam := _camera.global_transform
		var vp := get_viewport_rect().size
		var avoid := _avoid_rect()   # the other panel grew or moved (a shop's item card opened): keep off it
		if world == _placed_world and cam == _placed_cam and vp == _placed_vp and avoid == _placed_avoid and not _rig.is_valid():
			return
		_placed_world = world
		_placed_cam = cam
		_placed_vp = vp
		_placed_avoid = avoid
	_place()

## How many pixels of the card show below the profile.
func _card_shown() -> int:
	return roundi(_card.size.y * _fold_open) - CARD_TUCK if _card != null and _fold_open > 0.0 else 0

func _apply_height() -> void:
	var shown := maxi(_card_shown(), 0)
	_height = H_BASE + _extra + shown
	var total := _height + _footer_h
	_viewport.size = Vector2i(FLAT_W, total)
	_flat.offset_bottom = -float(shown + _footer_h)   # the profile stays its own height; what's below it is the card or the footer strip
	size = Vector2(FLAT_W, total + _lift_px())
	_screen.size = size
	_material.set_shader_parameter("panel_size", Vector2(FLAT_W, total))
	_material.set_shader_parameter("lift", _lift_px())
	_material.set_shader_parameter("taper", _taper_now())

## Docked panels are flat: no rising edge, no taper.
func _lift_px() -> float:
	return 0.0 if docked else float(LIFT)

## Eased by the height, so the profile's top edge keeps its slope and stays still while the card opens under it.
func _taper_now() -> float:
	return 0.0 if docked else taper * float(H_BASE) / float(_height + _footer_h)

func _place() -> void:
	if _camera != null and _rig.is_valid():
		_place_on_rig()
		return
	if _camera == null or not _anchor.is_valid():
		return
	var world: Vector3 = _anchor.call()
	if _camera.is_position_behind(world):
		visible = false
		return
	visible = true
	var p := _camera.unproject_position(world) - Stage3D.screen_slide   # where it is drawn (the pixel snap slides the picture)
	var half := absf((_camera.unproject_position(world + _camera.global_transform.basis.x * _half_world) - p).x)
	var vp := get_viewport_rect().size
	var left_x := p.x - half - GAP - FLAT_W
	var right_x := p.x + half + GAP
	var side := _choose_side(p)
	if not stay_on_side:
		if side == PanelSide.LEFT and left_x < MARGIN:
			side = PanelSide.RIGHT
		elif side == PanelSide.RIGHT and right_x + FLAT_W > vp.x - MARGIN:
			side = PanelSide.LEFT
	var y := p.y - (LIFT + H_BASE * 0.5)   # by the profile: an opening card grows downward and leaves it where it is
	side = avoid_side(side, left_x, right_x, y, size.y, vp, _avoid_rect())
	var x := left_x if side == PanelSide.LEFT else right_x
	x = clampf(x, MARGIN, maxf(vp.x - FLAT_W - MARGIN, MARGIN))
	# Pushed against the screen edge it may now sit on the sprite: lift it clear (the sprite is square,
	# so its half height is about its half width).
	if x < p.x + half and x + FLAT_W > p.x - half:
		var above := p.y - half - GAP - size.y	
		y = above if above >= MARGIN else p.y + half + GAP
	y = clear_of(Rect2(x, y, FLAT_W, size.y), _avoid_rect())   # both sides blocked: above the other panel
	var below := CARD_CLEAR_BELOW if _card != null else 0
	y = clampf(y, MARGIN, maxf(vp.y - size.y - maxi(extra_below, below) - MARGIN, MARGIN))
	position = Vector2(roundf(x), roundf(y))
	if side != _side or not _side_applied:
		_side = side
		_side_applied = true
		# The edge next to the sprite is the one that recedes.
		_far_is_right = side == PanelSide.LEFT
		_material.set_shader_parameter("far_is_right", _far_is_right)
		_apply_side()

## Left of the unit: the frame on the left, the portrait on the right next to the unit, with the name then the HP number on the top row. Right of the unit: all of it mirrored.
func _apply_side() -> void:
	var portrait_right := _side == PanelSide.LEFT
	var spare := float(FLAT_W - FRAME_W)
	_flat.offset_left = 0.0 if portrait_right else spare
	_flat.offset_right = -spare if portrait_right else 0.0
	_portrait.position = Vector2(FRAME_W - PORTRAIT_OVERLAP if portrait_right else 0, (H_BASE - DiamondPortrait.SIZE) / 2)
	_hp_number.get_parent().move_child(_hp_number, -1 if portrait_right else 0)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if portrait_right else HORIZONTAL_ALIGNMENT_RIGHT
	for bar: StatBar in [_hp, _armor, _barrier]:
		bar.set_mirrored(not portrait_right)

## Where `opposite_of` sits, to stay off it; Rect2() when there is none. It can be another UnitPanel3D or a SpatialPanel
## (a run screen, which has no is_active): a visible one is in the way.
func _avoid_rect() -> Rect2:
	if opposite_of == null or not opposite_of.visible:
		return Rect2()
	if opposite_of.has_method(&"is_active") and not opposite_of.call(&"is_active"):
		return Rect2()
	return Rect2(opposite_of.position, opposite_of.size)

## `side`, unless that panel (at `y`, `h` tall, clamped to the screen) would cover `avoid` (the other panel and its open card) and
## the other side would not. Rect2() = nothing to avoid.
static func avoid_side(side: int, left_x: float, right_x: float, y: float, h: float, vp: Vector2, avoid: Rect2) -> int:
	if avoid.size == Vector2.ZERO:
		return side
	var at := func(s: int) -> Rect2:
		var x := clampf(left_x if s == PanelSide.LEFT else right_x, MARGIN, maxf(vp.x - FLAT_W - MARGIN, MARGIN))
		return Rect2(x, y, FLAT_W, h)
	if not at.call(side).intersects(avoid):
		return side
	var other := PanelSide.RIGHT if side == PanelSide.LEFT else PanelSide.LEFT
	return other if not at.call(other).intersects(avoid) else side

## The y for a panel at `r` that keeps it off `avoid`: its own y when clear, else above `avoid`'s top edge. A run screen in
## the middle (owner, 2026-11-18) blocks both sides of the member standing over it, so the profile rises above it.
static func clear_of(r: Rect2, avoid: Rect2) -> float:
	if avoid.size == Vector2.ZERO or not r.intersects(avoid):
		return r.position.y
	return avoid.position.y - GAP - r.size.y

## On the rig: this profile's diamond on `slot` (E: the member's right) around the member `rig` returns.
func set_rig(rig: Callable, slot: int) -> void:
	_rig = rig
	_rig_slot = slot

## The diamond icon's centre on screen: what the rig lines up.
func diamond_point() -> Vector2:
	return position + _portrait.position + Vector2.ONE * DiamondPortrait.SIZE * 0.5

func _place_on_rig() -> void:
	var world: Vector3 = _rig.call()
	if _camera.is_position_behind(world):
		visible = false
		return
	visible = true
	var side := PanelSide.RIGHT if _rig_slot == PanelRig.Slot.E else PanelSide.LEFT
	if side != _side or not _side_applied:
		_side = side
		_side_applied = true
		_far_is_right = side == PanelSide.LEFT
		_material.set_shader_parameter("far_is_right", _far_is_right)
		_apply_side()
	var d := PanelRig.point(PanelRig.member_point(_camera, world, Stage3D.screen_slide), _rig_slot)
	var pos := d - (_portrait.position + Vector2.ONE * DiamondPortrait.SIZE * 0.5)
	var vp := get_viewport_rect().size
	pos.x = clampf(pos.x, MARGIN, maxf(vp.x - FLAT_W - MARGIN, MARGIN))
	position = Vector2(roundf(pos.x), roundf(pos.y))

func _choose_side(p: Vector2) -> PanelSide:
	if away_from.is_valid():
		var other: Vector3 = away_from.call()
		if other != Vector3.INF:
			var dx: float = _camera.unproject_position(other).x - Stage3D.screen_slide.x - p.x
			if absf(dx) > SIDE_HYSTERESIS:
				return PanelSide.LEFT if dx > 0.0 else PanelSide.RIGHT
	match side_mode:
		SideMode.MAP_CENTER:
			if map_center.is_valid():
				var dx: float = _camera.unproject_position(map_center.call()).x - p.x
				if absf(dx) > SIDE_HYSTERESIS or not _side_applied:
					var centre_is_right := dx > 0.0
					if toward_center:
						return PanelSide.RIGHT if centre_is_right else PanelSide.LEFT
					return PanelSide.LEFT if centre_is_right else PanelSide.RIGHT
				return _side   # near the centre line: keep the current side
		SideMode.OPPOSITE:
			if opposite_of != null:
				return PanelSide.LEFT if opposite_of.current_side() == PanelSide.RIGHT else PanelSide.RIGHT
	return preferred_side

static func _num(v: Variant) -> String:
	return String.num(float(v), 1).trim_suffix(".0")
