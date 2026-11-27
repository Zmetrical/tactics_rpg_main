extends Node
## The battle HUD's single UI state machine. It owns the bottom-center box (action menu OR battle
## log), the attack preview box above it, and three copies of the same unit panel (current unit,
## hovered unit, attack target), and is the only thing that decides which of them is live.
##
## It never calls combat code. Intent leaves through the "out" signals; facts arrive through the
## "in" signals and set_context(). battle_view.gd connects both sides to Battle.
## Panels read UnitView dictionaries, never Units directly.

# --- out: what the player asked for -------------------------------------------
## Index into Unit.abilities (Ability has no id field of its own).
## The face-off: a decision panel chip is hovered (its reason line) or left (""); the battle view lights its source.
signal chip_source(line: String)
signal action_chosen(action_id: int)
## A Battery pip was clicked: pass it (index into the current unit's Battery).
signal energy_pip_chosen(index: int)
## Exploring: Dash or Jump was picked on the bar (index into the unit's abilities).
signal explore_move(action_id: int)
## Placing units before a fight: the panel's button was pressed.
signal deploy_confirmed
## The target confirmed on the target panel. null = a cast aimed at an empty tile.
signal target_confirmed(unit: Unit)
signal end_turn_requested
signal inventory_requested
## Before inventory_requested: the window should open on its Skills tab (the Skills button).
signal skills_requested
## Hotbar: the held Secondary was clicked in a fight.
signal swap_requested
## Hotbar: a healing consumable was clicked while exploring.
signal explore_item_used(slot: int)
## Esc / right-click / B while picking a target: the game undoes one aim step, or cancels targeting
## and then calls aim_cancelled().
signal aim_back_requested
## The ability that is already being aimed was clicked again: go up one tier (the game checks the spell has one and the
## unit can pay for it).
signal aim_tier_up_requested
## The TILE / UNIT buttons on the forecast box (charged casts only). true = follow the unit. The game decides
## whether it is allowed and pushes the result back through set_lock_mode().
signal lock_mode_changed(lock_on_unit: bool)
## The forecast box's WIND button: Overwound Spring's wind-up on or off.
signal wind_changed(on: bool)
## CANCEL on the target panel: back to target selection, no AP spent, nothing sent to combat.
signal confirm_cancelled
## The Esc button with nothing left to back out of: battle_view takes back the walk, or asks for the pause menu.
signal undo_requested
signal pause_requested
## Exploring: the big button ("use") or a small one ("map", "level", "flask", "group").
signal explore_action(key: String)
## For tests and tools.
signal state_changed(old_state: int, new_state: int)

# --- in: what the game tells the UI -------------------------------------------
signal log_line_pushed(text: String)
## The confirmed attack has fully played out (rules resolved and the on-map presentation done).
signal attack_resolved
signal unit_stats_changed(unit: Unit)
signal inventory_closed
signal battle_finished

enum State { IDLE, ROOT_MENU, INVENTORY, TARGET_SELECT, CONFIRM, EXECUTING, LOG_PLAYING }
enum Confirm { NONE, ATTACK, END_TURN }

## Every legal transition. _go() refuses anything else.
const TRANSITIONS: Dictionary = {
	State.IDLE: [State.ROOT_MENU, State.LOG_PLAYING],
	State.ROOT_MENU: [State.TARGET_SELECT, State.INVENTORY, State.CONFIRM, State.LOG_PLAYING, State.IDLE],
	State.INVENTORY: [State.ROOT_MENU, State.LOG_PLAYING, State.IDLE],
	State.TARGET_SELECT: [State.CONFIRM, State.ROOT_MENU, State.LOG_PLAYING, State.IDLE],
	State.CONFIRM: [State.ROOT_MENU, State.TARGET_SELECT, State.EXECUTING, State.LOG_PLAYING, State.IDLE],
	State.EXECUTING: [State.LOG_PLAYING, State.ROOT_MENU, State.TARGET_SELECT, State.IDLE],
	State.LOG_PLAYING: [State.IDLE, State.ROOT_MENU, State.TARGET_SELECT, State.CONFIRM],
}

## New log lines take over the box from these states (and return to them afterwards).
const LOG_PREEMPTS: Array[State] = [State.IDLE, State.ROOT_MENU, State.TARGET_SELECT, State.CONFIRM]

const Palette = preload("res://ui/theme/gbc_palette.gd")
const SideTint = preload("res://ui/shared/side_tint.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const CostPipsScript = preload("res://ui/hud/cost_pips.gd")
const TurnTabScript = preload("res://ui/hud/turn_tab.gd")
## The log's text blip: a small step in pitch by letter, so a line doesn't drone.
const BLIP_PITCH := 1.0
const BLIP_PITCH_STEP := 0.03
## One tick of the AP refill: each block a step higher than the last.
const TICK_PITCH := 1.0
const TICK_PITCH_STEP := 0.09
## An attack's cost flying off the card, one pip after another.
const FLY_TIME := 0.4
const FLY_STAGGER := 0.05
const FLY_RISE := 56.0
const FLY_SPREAD := 20.0
## A pip of Energy earned, arcing from the victim.
const ARC_DELAY := 0.14
const ARC_TIME := 0.5
const ARC_HEIGHT := 70.0
const ARC_POP := 1.8
const ARC_POP_TIME := 0.16
const UnitView = preload("res://ui/hud/unit_view.gd")
const HotbarScript = preload("res://ui/hud/hotbar.gd")
const BattleLogScript = preload("res://ui/hud/battle_log.gd")
const ForecastBoxScript = preload("res://ui/hud/forecast_box.gd")
const HoverPreviewScript = preload("res://ui/hud/hover_preview.gd")
const TargetPanelScript = preload("res://ui/hud/target_panel.gd")
const DecisionPanelScript = preload("res://ui/hud/decision_panel.gd")
const TileTipScript = preload("res://ui/hud/tile_tip.gd")
const UnitPanelScript = preload("res://ui/hud/unit_panel_3d.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")   # its screen_slide: where the pixel-snapped picture is drawn

var state: State = State.IDLE
var confirm_kind: Confirm = Confirm.NONE

@onready var _bar: HotbarScript = %Hotbar
@onready var _log: BattleLogScript = %BattleLog
@onready var _hover: HoverPreviewScript = %HoverPreview
var _decision: Control = null   # DecisionPanelScript
var _aim_previewing := false   # the decision panel is up as a hover preview while aiming (show_aim_preview)
var _aim_close_token := 0   # a pending close of the hover preview; a newer preview or close bumps it
## How long the hover preview stays after the pointer leaves a target, so crossing a gap between two targets doesn't drop
## the panel and bring the hotbar back for a frame (owner, 2026-11-19: "make it seamless").
const AIM_PREVIEW_LINGER := 0.15
var _tile_tip: Control = null   # TileTipScript
var _pending_subject: Variant = null   # the picked target: a Unit, or a cell for an empty tile
var _bar_away := false
var _feedback_until := 0   # msec: a feedback line ("Out of range") holds the tab over the aim hint until then
const FEEDBACK_MS := 1500
var _reaction_answer := Callable()   # an opportunity attack's question is up on the decision panel
## Option D (owner, 2026-11-19): from Confirm (or an enemy's attack starting) the panel stays up for what happens, then fades.
var _result_mode := false
var _results: Array = []   # [{name, l1, l2}] one per unit the attack touched, in order
var _close_token := 0
const RESULT_HOLD := 1.2    # how long the last result stays to be read
const RESULT_WAIT := 4.0    # an attack that never reports (nothing in reach): the panel goes anyway
var _bar_fade: Tween = null
const BAR_FADE_TIME := 0.15
@onready var _forecast_box: ForecastBoxScript = %ForecastBox
@onready var _target_panel: TargetPanelScript = %TargetPanel
@onready var _active_panel: UnitPanelScript = %ActiveUnitPanel

var _active: Unit = null
var _can_act := false
var _bar_unit: Unit = null   # whose bar the hotbar shows: the acting player unit, kept through enemy turns
var _can_end := false
var _hover_unit: Unit = null
var _pending_target: Unit = null
## A sound to play now (scripts/audio/sound_catalog.gd). battle_view.gd connects it to the Sound autoload.
signal sound_cue(cue: StringName)
## The same at a set pitch, where the pitch is the point.
signal sound_pitched(cue: StringName, pitch: float)

var _own_card := false   # the attack card up is the player's own selected ability (an enemy's is not)
var _own_card_id := -1   # which ability it shows
var _card_landed := false   # a blow of this attack has landed, so a miss on another target doesn't grey the card
var _turn_tab: TurnTabScript = null
var _refill_pending := false   # a player's turn began and the AP bar hasn't refilled on screen yet
var _gained_energy := 0   # pips the current unit earned that the Battery hasn't shown yet
var _spent_energy := 0   # pips the attack in progress spent, for the Battery to mark when it comes back
var _locked: Unit = null   # the unit the hover preview is locked to during an attack
var _last_forecast: Dictionary = {}
var _attack_preview: Dictionary = {}   # an enemy's attack about to land, up until it does
var _paired_attacker: Unit = null      # an attacker who isn't the current unit, shown on the current unit's panel for the length of the attack
var _resume: State = State.IDLE
var _attack_active := false
var _unlock_after_log := false   # an enemy attack finished while its log is still held: unlock when it is dismissed
var _aim_id := -1   # the ability being aimed (index into Unit.abilities), or -1
var _aim_ability: Ability = null   # what that index meant when picked: a used-up stack shifts the list under it
var _aim_tier := 1   # the tier it is being aimed at; battle_view tells us through set_aim_tier()
var _camera: Camera3D = null
var _anchor_provider := Callable()
var _half_world := 1.0
var _explore_aim := -1       # the move being aimed while exploring
var _deploying := false       # the decision panel asks "place your units"
var _exploring := false      # the same HUD outside a fight: exploration actions on the bar (docs/decisions/exploration/2026-11-02-seamless-explore-readable-props.md)
var _explore_states := {}
var _explore_live := false   # false: shown but locked (a card, a title card, Deploy)

func _ready() -> void:
	# The log and the attack preview live in one tab on top of the center hotbar frame (owner, 2026-11-17): the tab is their
	# frame, so they lose their own. In the tab, coming and going moves nothing else.
	for box: Control in [_forecast_box, _log]:
		box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		box.custom_minimum_size = Vector2.ZERO   # the tab sets the size: 3 lines, the center frame's width
		box.size_flags_horizontal = Control.SIZE_FILL
		box.reparent(_bar.tab_body(), false)
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # fills the tab's fixed body
	_forecast_box.chip_strip = _bar.chip_strip()   # its effects as chips on top of the tab
	# One at a time in the tab: the attack preview while it is up, else the log's last lines.
	_forecast_box.visibility_changed.connect(func() -> void: _log.visible = not _forecast_box.visible)
	log_line_pushed.connect(_on_log_line_pushed)
	attack_resolved.connect(_on_attack_resolved)
	unit_stats_changed.connect(_on_unit_stats_changed)
	inventory_closed.connect(_on_inventory_closed)
	battle_finished.connect(_on_battle_finished)
	_log.finished.connect(_on_log_finished)
	_bar.ability_chosen.connect(_on_action_picked)
	_bar.energy_pip_clicked.connect(func(index: int) -> void: energy_pip_chosen.emit(index))
	_bar.gear_chosen.connect(_on_gear_chosen)
	_bar.swap_requested.connect(func() -> void:
		if state == State.ROOT_MENU and not _exploring:
			swap_requested.emit())
	_bar.inventory_pressed.connect(_on_inventory_pressed)
	_bar.skills_pressed.connect(func() -> void:
		skills_requested.emit()
		_on_inventory_pressed())
	_bar.end_turn_pressed.connect(_on_end_turn_pressed)
	_bar.end_turn_answered.connect(_on_end_turn_answered)
	_bar.back_pressed.connect(_on_esc_button)
	_bar.side_pressed.connect(func(key: String) -> void:
		if _exploring and _explore_live:
			explore_action.emit(key))
	_log.blip.connect(func(letter: int) -> void: sound_pitched.emit(&"text_blip", BLIP_PITCH + BLIP_PITCH_STEP * (letter % 5)))
	_bar.ap_refill_tick.connect(func(step: int) -> void: sound_pitched.emit(&"ap_tick", TICK_PITCH + TICK_PITCH_STEP * step))
	_target_panel.confirmed.connect(_on_target_confirm_pressed)
	_target_panel.cancelled.connect(_cancel_confirm)
	# The face-off (owner, 2026-11-18): a picked target's preview is the decision panel, the centre of the diamond, with
	# CONFIRM / CANCEL on it; the target panel keeps the choice and its keys.
	_tile_tip = TileTipScript.new()
	_target_panel.get_parent().add_child(_tile_tip)   # the hovered tile's effects (owner, 2026-11-19), on the HUD's layer
	_decision = DecisionPanelScript.new()
	_target_panel.get_parent().add_child(_decision)   # on the HUD's own layer, above the paper pass, like the target panel
	_target_panel.buttons_on_card = false
	_target_panel.forecast_changed.connect(_on_target_forecast)
	_target_panel.selection_changed.connect(func(i: int) -> void:
		if not _reaction_answer.is_valid():
			_decision.mark(i))
	_decision.chosen.connect(_on_decision_chosen)
	_decision.chip_hovered.connect(chip_source.emit)
	_forecast_box.lock_mode_changed.connect(lock_mode_changed.emit)
	_forecast_box.wind_changed.connect(wind_changed.emit)
	_apply()

## camera: the stage camera. anchor_provider: Callable(subject) -> Vector3, the world point a panel
## follows; subject is a Unit, or a Vector2i tile for a cast with no unit on it.
## half_width_world: half the sprite width in world units.
func setup(camera: Camera3D, anchor_provider: Callable, half_width_world: float, map_center: Callable = Callable()) -> void:
	_camera = camera
	_anchor_provider = anchor_provider
	_half_world = half_width_world
	_active_panel.track(camera, func() -> Vector3:
		var shown := _paired_attacker if _paired_attacker != null else _active
		return _anchor_provider.call(shown) if shown != null else Vector3.ZERO, half_width_world)
	_hover.track(camera, func() -> Vector3: return _anchor_provider.call(_hover_subject()) if _hover_subject() != null else Vector3.ZERO, half_width_world)

	# The current unit's panel follows the map centre (so it reacts to camera rotation);
	# the hover and target panels always sit on the opposite side.
	if _turn_tab == null:
		_turn_tab = TurnTabScript.new()
		_active_panel.get_parent().add_child(_turn_tab)
	_active_panel.side_mode = UnitPanelScript.SideMode.MAP_CENTER
	_active_panel.map_center = map_center
	# With a pair on screen each profile opens away from the other unit: the acting one from the picked or hovered target, the
	# target's and the hover's from the acting one.
	_active_panel.away_from = func() -> Vector3:
		var other: Variant = _pending_subject if state == State.CONFIRM else _hover_subject()
		var shown := _paired_attacker if _paired_attacker != null else _active
		if other == null or (other is Unit and other == shown):
			return Vector3.INF
		return _anchor_provider.call(other)
	for p: UnitPanelScript in [_hover.panel(), _target_panel.panel()]:
		p.side_mode = UnitPanelScript.SideMode.OPPOSITE
		p.opposite_of = _active_panel
		p.away_from = func() -> Vector3:
			var shown := _paired_attacker if _paired_attacker != null else _active
			return _anchor_provider.call(shown) if shown != null else Vector3.INF

## Where the "X's turn" tab drops to: just under the turn order, which sits centred at the top.
func turn_tab_top() -> float:
	var bar := get_node_or_null("%TurnOrderBar") as Control
	return bar.get_global_rect().end.y + 8.0 if bar != null else 6.0

## The tab's log: exploring sends its messages and hover hints here too (ExploreHud.tab_log).
func log_box() -> Control:
	return _log

func state_name() -> String:
	return State.keys()[state]

# --- Context from the game ------------------------------------------------------

## Called whenever the current unit or its ability to act may have changed. A different unit means
## a new turn: the UI goes back to the root menu on a player turn, and hides the menu otherwise.
func set_context(unit: Unit, can_act: bool, can_end_turn: bool) -> void:
	var turn_changed := unit != _active
	_active = unit
	_can_act = can_act
	_can_end = can_end_turn
	if unit == null:
		if _paired_attacker == null:
			_active_panel.hide_panel()
		_go(State.IDLE)
		return
	if _paired_attacker == null:
		_active_panel.set_view(UnitView.build(unit))
		_active_panel.show_panel()
	if turn_changed:
		if _bar != null and _bar.log_history() != null and not _exploring:
			_bar.log_history().begin_turn(unit.unit_name)
		_on_turn_changed()
	else:
		_apply()

## Mouse hover over a reachable tile: the movement bar marks what walking there would spend.
## cost <= 0 clears the preview.
func set_move_preview(cost: float) -> void:
	_bar.set_move_preview(cost)

## Mouse hover over a unit (or null). The hover panel is the current-unit panel for that unit. It
## ignores this while locked to an attack target, stays hidden over the current unit (whose own panel
## is already up) and while the target panel is open.
func set_hover_unit(unit: Unit) -> void:
	var same := unit != null and unit == _hover_unit
	_hover_unit = unit
	if unit == null or unit == _active or _target_panel.is_open():
		_hover.clear()
	else:
		_hover.show_view(UnitView.build(unit), same)

## The unit whose panel the hover panel follows: the locked attack target, else the hovered unit.
func _hover_subject() -> Unit:
	return _locked if _hover.is_locked() else _hover_unit

## The tier of the spell being aimed changed (clicked up, key 1 / 2 / 3, or Esc reset it): the slot badge and the AP preview follow.
func set_aim_tier(tier: int) -> void:
	_aim_tier = tier
	_active_panel.set_card_tier(tier)
	_apply()

## The ability's card unfolds below the attacker's profile, from the attack preview until the attack has played.
func show_attack_card(user: Unit, ability: Ability, tier := 1) -> void:
	var tip := AbilityText.tooltip(user, ability)
	tip["start_tier"] = tier
	_card_landed = false
	_active_panel.show_card(tip)
	_active_panel.unfold_card()
	sound_cue.emit(&"card_deal")

## The card folds back up under the profile.
func _retire_attack_card() -> void:
	if _active_panel.has_card():
		_active_panel.fold_card()
		sound_cue.emit(&"card_return")

## The hotbar is up on a new turn: its AP refills block by block.
func _flush_refill() -> void:
	if _refill_pending and _bar.visible and _active != null:
		_refill_pending = false
		_bar.play_ap_refill(_active.ap_before_turn)

## The card a player's own ability shows, from selecting it until its attack has played. Called by every _apply(), so
## selecting, switching, cancelling and the turn ending all land here.
func _sync_own_card() -> void:
	var aimed := _aimed_ability()
	var face := _face_state()
	var aiming := aimed != null and (face == State.TARGET_SELECT or (face == State.CONFIRM and confirm_kind == Confirm.ATTACK))
	if aiming and (not _own_card or _own_card_id != _aim_id):
		_own_card = true
		_own_card_id = _aim_id
		show_attack_card(_active, aimed, _aim_tier)
	elif _own_card and not aiming and not _attack_active:
		_own_card = false
		_retire_attack_card()

## The player committed: the cost empties out of the card itself and its pips rise off it. The card is on screen through the whole
## attack, while the hotbar is hidden and the log sits where it was. The Battery marks what went when it comes back (_finish_attack).
func _fly_cost(ability: Ability, tier: int) -> void:
	var pips := AbilityText.cost_pips(_active, ability)
	if AbilityText.tier_count(ability) > 1:
		pips.append_array(AbilityText.energy_pips(ability, tier))
	var from := _active_panel.card_cost_point()
	_active_panel.spend_card_cost()
	for i in pips.size():
		var flying := CostPipsScript.new([pips[i]])
		flying.position = from + Vector2(-FLY_SPREAD * i, 0.0)
		_active_panel.get_parent().add_child(flying)   # the HUD's canvas layer, above the panels
		var t := flying.create_tween()
		t.set_ignore_time_scale(true)
		t.tween_interval(FLY_STAGGER * i)
		t.tween_property(flying, "position", flying.position + Vector2(0.0, -FLY_RISE), FLY_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(flying, "modulate:a", 0.0, FLY_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(flying.queue_free)
	_spent_energy = _active.energy_cost_of(ability, tier) if _active != null else ability.energy_cost_for_tier(tier)
	if _spent_energy > 0:
		sound_cue.emit(&"card_spend")

## The Tile / Unit lock choice the forecast box buttons show. unit_available = false greys UNIT out
## (the picked tile has nobody on it).
func set_lock_mode(lock_on_unit: bool, unit_available := true) -> void:
	_forecast_box.set_lock(lock_on_unit, unit_available)

## Overwound Spring's WIND button: shown for a wearer, down when it will wind up.
func set_wind_mode(available: bool, on: bool) -> void:
	_forecast_box.set_wind(available, on)

## The aim finished backing out (targeting cancelled): back to the plain bar.
func aim_cancelled() -> void:
	if state == State.TARGET_SELECT or (state == State.LOG_PLAYING and _resume == State.TARGET_SELECT):
		_aim_id = -1
		_aim_tier = 1
		_enter(State.ROOT_MENU)

## A target was picked on the map. forecast = UnitView.forecast(...); target = null for an empty tile.
func begin_confirm(target: Unit, cell: Vector2i, forecast: Dictionary) -> void:
	if state != State.TARGET_SELECT:
		return
	_pending_subject = target if target != null else cell
	_pending_target = target
	_last_forecast = forecast
	var view := UnitView.build(target) if target != null else UnitView.tile(cell, Palette.INK_LIGHT)
	var subject: Variant = target if target != null else cell
	_hover.suppress()   # the target panel is the target's panel now
	_target_panel.open(view, forecast, _camera, func() -> Vector3: return _anchor_provider.call(subject), _half_world)
	confirm_kind = Confirm.ATTACK
	_enter(State.CONFIRM)

## An attack the player did not confirm on the target panel (enemy turn, opportunity attack, a charged
## cast landing) is about to play on `victim`: show its panel, locked, until unlock_victim().
func lock_victim(victim: Unit) -> void:
	if victim == null or _attack_active:
		return
	_locked = victim
	_unlock_after_log = false
	# Same as the player's own attack: the log of this attack waits for Enter / a click on its last line.
	_log.hold_last = true
	_hover.lock(UnitView.build(victim))

## An enemy's (or the AI's) attack about to land: its preview on the decision panel, `heading` who attacks whom, no buttons
## (owner, 2026-11-19: "showcase the target and preview, then attack"); it goes when the attack is done (hide_attack_preview).
func show_attack_preview(forecast: Dictionary, heading := "") -> void:
	_attack_preview = forecast
	if _result_mode:   # the last result still showing: this attack's preview takes the panel
		_result_mode = false
		_close_token += 1
	_forecast_box.hide_forecast()
	if _decision != null:
		_decision.open(forecast, DecisionPanelScript.CHOICES_ATTACK, heading, false, false)
	_apply()

## An attack is about to show: both units get a profile, whoever's turn it is. A charged spell landing later or an opportunity attack has an attacker who isn't the
## current unit, and between turns there may be no current unit at all. The current unit's panel stands in for that attacker until unlock_victim().
func show_attack_pair(user: Unit, victim: Unit) -> void:
	if _target_panel.is_open():
		return   # the player's own attack preview: both are up already
	var active_up := _active_panel.is_active() and _paired_attacker == null
	if user == _active and active_up:
		_lock_profile(victim)
	elif victim == _active and active_up:
		_lock_profile(user)
	else:
		_paired_attacker = user
		_active_panel.set_view(UnitView.build(user))
		_active_panel.show_panel()
		_lock_profile(victim)

func _lock_profile(unit: Unit) -> void:
	if _hover.is_locked() and _locked == unit:
		_unlock_after_log = false   # hit again before the last hit's log ran out: that unlock would take this profile away mid-attack
		return
	if _attack_active:
		_locked = unit
		_hover.lock(UnitView.build(unit))
	else:
		lock_victim(unit)

func _release_pair() -> void:
	if _paired_attacker == null:
		return
	_paired_attacker = null
	if _active != null:
		_active_panel.set_view(UnitView.build(_active))
		_active_panel.show_panel()
	else:
		_active_panel.hide_panel()

## The profile on screen for `unit`, if it has one: {rect (screen), left (true when it sits on the unit's left)}. The dice stand beside it.
func profile_of(unit: Unit) -> Dictionary:
	var panel := _panel_of(unit)
	if panel == null:
		return {}
	return {"rect": panel.screen_rect(), "left": panel.current_side() == UnitPanelScript.PanelSide.LEFT,
			"avoid": _forecast_box.get_global_rect() if _forecast_box.visible else Rect2()}

## A blow earned Energy: a pip of that type arcs from the victim to the attacker's panel, which is on screen through the attack while
## the hotbar isn't. It pops where it lands. The Battery shows the new pip when it comes back (_flush_energy).
func fly_energy(user: Unit, victim: Unit, type: int) -> void:
	var home := _panel_of(user)
	if user == _active:
		_gained_energy += 1
	if home == null or _camera == null or not _anchor_provider.is_valid() or _camera.is_position_behind(_anchor_provider.call(victim)):
		_flush_energy()
		return
	var from := _camera.unproject_position(_anchor_provider.call(victim)) - Stage3D.screen_slide
	var to := home.card_cost_point() if home.has_card() else home.position + home.size * 0.5
	var pip := CostPipsScript.new([type])
	pip.position = from
	pip.pivot_offset = pip.custom_minimum_size * 0.5
	pip.visible = false
	_active_panel.get_parent().add_child(pip)
	var t := pip.create_tween()
	t.set_ignore_time_scale(true)
	t.tween_interval(ARC_DELAY)   # the blow reads first
	t.tween_callback(pip.show)
	t.tween_method(func(k: float) -> void: pip.position = from.lerp(to, k) + Vector2(0.0, -ARC_HEIGHT * sin(k * PI)), 0.0, 1.0, ARC_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void:
		sound_cue.emit(&"energy_gain")
		_flush_energy())
	t.tween_property(pip, "scale", Vector2.ONE * ARC_POP, ARC_POP_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(pip, "modulate:a", 0.0, ARC_POP_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(pip.queue_free)

## The hotbar is up: its Battery lights the pips earned while it was away.
func _flush_energy() -> void:
	if _gained_energy > 0 and _bar.visible:
		_bar.flash_gained_energy(_gained_energy)
		_gained_energy = 0

## The panel on screen for `unit`, or null.
func _panel_of(unit: Unit) -> UnitPanelScript:
	if unit == (_paired_attacker if _paired_attacker != null else _active) and _active_panel.is_active():
		return _active_panel
	if _target_panel.is_open() and unit == _pending_target:
		return _target_panel.panel()
	if _hover.is_locked() and unit == _locked and _hover.is_showing():
		return _hover.panel()
	if _hover.is_showing() and unit == _hover_subject():
		return _hover.panel()
	return null

## A blow landed (CombatDirector.impact_felt), on the same frame as its hit-stop: the attacker's card kicks back and the victim's panel shakes.
func feel_impact(user: Unit, victim: Unit, strength: int) -> void:
	var attacker := _panel_of(user)
	var struck := _panel_of(victim)
	if strength == 0:
		if attacker != null and attacker != struck and attacker.has_card() and not _card_landed:
			attacker.feel_sag()
		if struck != null and attacker != struck:
			struck.feel_dodge(-_toward(struck, attacker))
		return
	_card_landed = true
	if attacker != null and attacker != struck and attacker.has_card():
		attacker.feel_recoil(_toward(attacker, struck), strength)
	if struck != null:
		struck.feel_jolt(strength)

## Which way `other` lies from `panel` on screen: -1 left, 1 right. No other panel: toward the middle of the screen.
func _toward(panel: UnitPanelScript, other: UnitPanelScript) -> float:
	var there: float = other.position.x if other != null else (panel.get_viewport_rect().size.x - panel.size.x) * 0.5
	return -1.0 if there < panel.position.x else 1.0

func showing_attack_preview() -> bool:
	return not _attack_preview.is_empty()

func hide_attack_preview() -> void:
	if _attack_preview.is_empty():
		return
	_attack_preview = {}
	if _decision != null and _decision.is_open() and not _reaction_answer.is_valid() and not _target_panel.is_open():
		_enter_result_mode()   # the attack plays: the panel waits for what happens (option D)
	_apply()

## That attack has finished playing: back to plain hover.
func unlock_victim() -> void:
	_release_pair()
	if not _attack_active and not _own_card:
		_retire_attack_card()
	if _attack_active or not _hover.is_locked():
		return
	if _log.is_busy():
		_unlock_after_log = true   # keep the victim's panel up until the held log is dismissed
		return
	_log.hold_last = false
	_locked = null
	_hover.unlock()
	set_hover_unit(_hover_unit)

func is_log_busy() -> bool:
	return _log.is_busy()

func is_hover_locked() -> bool:
	return _hover.is_locked()

# --- Exploring ---------------------------------------------------------------------

## The HUD outside a fight: the same panel and bar for `unit`, abilities greyed. `states` = key -> {enabled, tip, text?} for the big button
## ("use") and the small ones (Hotbar.set_exploring). live = false locks the whole bar (a card, a title card, Deploy).
func show_exploring(unit: Unit, states: Dictionary, live: bool) -> void:
	_exploring = true
	_explore_states = states
	_explore_live = live
	_active = unit
	_can_act = false
	_can_end = bool(states.get("use", {}).get("enabled", false))
	_aim_id = -1
	_resume = State.ROOT_MENU
	_log.clear_text()
	var view := UnitView.build(unit)
	view["max_ap"] = 0.0   # no AP or move outside a fight: the panel shows memory slots instead
	_active_panel.set_view(view)
	_active_panel.show_panel()
	state = State.ROOT_MENU
	_apply()

## A fight takes the HUD over: the next set_context() starts from a clean slate.
func set_explore_aim(action_id: int) -> void:
	_explore_aim = action_id
	_apply()

## Placing units before a fight, on the decision panel, with `unit` the one a blue tile would take. The bar steps back, as it
## does for an attack's confirm.
func show_deploy(unit: Unit) -> void:
	_deploying = true
	_decision.open_notice(UnitView.build(unit), "PLACE YOUR UNITS", "Click a unit, then a blue tile.", "START FIGHT  ENTER")
	_apply()

func hide_deploy() -> void:
	if not _deploying:
		return
	_deploying = false
	_decision.close()
	_apply()

func is_deploying() -> bool:
	return _deploying

func end_exploring() -> void:
	hide_deploy()
	_explore_aim = -1
	_exploring = false
	_explore_states = {}
	_active = null
	_hover_unit = null
	_hover.clear()
	_own_card = false
	_active_panel.clear_card()
	_active_panel.hide_panel()
	state = State.IDLE
	_apply()

# --- State machine ---------------------------------------------------------------

## The state the UI rests in between actions.
func _rest_state() -> State:
	return State.ROOT_MENU if _active != null and _active.side == Unit.Side.PLAYER else State.IDLE

## The state whose face is on screen: a playing log hides the menu but not what is behind it. The log of the
## player's own attack is the exception: it is part of the attack, so the HUD stays hidden (as when executing)
## until the player dismisses it.
func _face_state() -> State:
	if state != State.LOG_PLAYING:
		return state
	return State.EXECUTING if _attack_active else _resume

## Go to `next`, unless the log is playing: then the log takes the box and `next` is where we
## return when it finishes. EXECUTING and INVENTORY are never interrupted.
func _enter(next: State) -> void:
	if _log.is_busy() and next != State.INVENTORY and next != State.EXECUTING and next != State.LOG_PLAYING:
		_resume = next
		next = State.LOG_PLAYING
	_go(next)

func _go(next: State) -> void:
	if next == state:
		_apply()
		return
	if not (TRANSITIONS[state] as Array).has(next):
		push_error("BattleUI: illegal transition %s -> %s" % [State.keys()[state], State.keys()[next]])
		return
	var old := state
	state = next
	_apply()
	state_changed.emit(old, next)

func _on_turn_changed() -> void:
	_gained_energy = 0
	_refill_pending = _active != null and _active.side == Unit.Side.PLAYER and not _exploring
	if _active != null and not _exploring and _turn_tab != null:
		_turn_tab.top_y = turn_tab_top()
		_turn_tab.announce("%s's turn" % _active.unit_name, Palette.ACCENT if _active.side == Unit.Side.PLAYER else Palette.HP_RED)
	_aim_id = -1
	_aim_tier = 1
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_pending_target = null
	if state == State.EXECUTING or (state == State.LOG_PLAYING and _attack_active):
		_resume = _rest_state()   # the attack sequence finishes first, then the new turn's menu
		return
	_own_card = false
	_active_panel.clear_card()
	if state == State.LOG_PLAYING:
		_resume = _rest_state()
		_apply()
		return
	_enter(_rest_state())

## An opportunity attack's question on the decision panel (owner, 2026-11-18: "for reaction also use attack preview ui"):
## the reactor's attack, `heading` who may strike whom, TAKE IT / PASS with Enter / Esc. `answer(take)` gets the choice.
func show_reaction(fc: Dictionary, heading: String, answer: Callable) -> void:
	_reaction_answer = answer
	_decision.open(fc, ["TAKE IT  ENTER", "PASS  ESC"] as Array[String], heading, true)
	_apply()

func _on_decision_chosen(i: int) -> void:
	if _deploying:
		deploy_confirmed.emit()
		return
	if _reaction_answer.is_valid():
		var answer := _reaction_answer
		_reaction_answer = Callable()
		_decision.close()
		answer.call(i == 0)
		_apply()
		return
	_target_panel.choose(i)

## The attack started: the decision panel stays, its buttons gone, waiting for what happens.
func _enter_result_mode() -> void:
	if _decision == null:
		return
	_result_mode = true
	_results.clear()
	_decision.set_pending()
	_arm_close(RESULT_WAIT)

## What an attack did to `unit` (CombatDirector.result_shown): it goes into the panel's lines, never over the sprite.
## kind: hit, crit, miss, resist, save_fail, heal, tick, fizzle, or status (`extra` is the status word, added to the last).
func show_result(unit, kind: String, amount: int, roll: int, extra := "") -> void:
	if _decision == null:
		return
	if not _result_mode or not _decision.is_open():
		_result_mode = true
		_results.clear()
		_decision.open_results(unit.unit_name.to_upper() if unit != null else "")
	var name: String = unit.unit_name.to_upper() if unit != null else ""
	if kind == "status":
		if _results.is_empty():
			_results.append({"name": name, "l1": "", "l2": ""})
		var last: Dictionary = _results[_results.size() - 1]
		last["l2"] = ("+" + extra.to_upper()) if String(last["l2"]) == "" else "%s   +%s" % [last["l2"], extra.to_upper()]
	else:
		var lines := DecisionPanelScript.result_lines(kind, amount, roll)
		var entry := {"name": name, "l1": lines[0], "l2": lines[1]}
		if extra != "":
			entry["l2"] = ("+" + extra.to_upper()) if lines[1] == "" else "%s   +%s" % [lines[1], extra.to_upper()]
		_results.append(entry)
	_show_results()
	_arm_close(RESULT_HOLD)
	_apply()

## One unit: its two lines. More: one line each, by name.
func _show_results() -> void:
	if _results.size() == 1:
		_decision.show_results(_results[0]["l1"], _results[0]["l2"])
		return
	var rows := PackedStringArray()
	for e: Dictionary in _results:
		rows.append(("%s: %s %s" % [e["name"], e["l1"], e["l2"]]).strip_edges())
	_decision.show_results(rows[0], "
".join(rows.slice(1)))

func _arm_close(after: float) -> void:
	_close_token += 1
	var token := _close_token
	get_tree().create_timer(after, true, false, true).timeout.connect(func() -> void:
		if token == _close_token:
			_end_results())

func _end_results() -> void:
	if not _result_mode:
		return
	_result_mode = false
	_results.clear()
	if _decision != null and not _reaction_answer.is_valid() and not _target_panel.is_open() and _attack_preview.is_empty():
		_decision.close()
	_apply()

## What is on the hovered tile, beside the mouse; "" hides it.
func show_tile_tip(text: String) -> void:
	if _tile_tip != null:
		_tile_tip.show_text(text)

func tile_tip_text() -> String:
	return _tile_tip.text() if _tile_tip != null else ""

func tile_tip_visible() -> bool:
	return _tile_tip != null and _tile_tip.visible

## The decision panel (null before _ready).
func decision_panel() -> Control:
	return _decision

## While aiming: the hovered target's preview on the decision panel, no buttons; {} takes it away after AIM_PREVIEW_LINGER.
## The hotbar steps back while it shows, exactly as for a picked target (_apply: deciding). Never over a picked target (its
## own panel) or an enemy's attack; a result still showing gives way to it, as to a picked target.
func show_aim_preview(fc: Dictionary) -> void:
	if _decision == null or _target_panel.is_open() or not _attack_preview.is_empty():
		return
	_aim_close_token += 1
	if not fc.is_empty() and _result_mode:   # the last result still showing: a new target's preview takes the panel
		_result_mode = false
		_close_token += 1
	if fc.is_empty():
		if _aim_previewing:
			var token := _aim_close_token
			get_tree().create_timer(AIM_PREVIEW_LINGER, true, false, true).timeout.connect(func() -> void:
				if token == _aim_close_token:
					_end_aim_preview())
		return
	_aim_previewing = true
	_decision.open(fc, DecisionPanelScript.CHOICES_ATTACK, "", false, false)   # opens, or refreshes the open one
	_apply()

## The hover preview goes and the hotbar comes back.
func _end_aim_preview() -> void:
	if not _aim_previewing:
		return
	_aim_previewing = false
	_aim_close_token += 1
	if not _target_panel.is_open():
		_decision.close()
	_apply()

## The target panel opened, changed or closed: the decision panel shows it; the hotbar tab does not double it.
func _on_target_forecast(fc: Dictionary) -> void:
	if fc.is_empty() and _result_mode:
		return   # confirmed: the panel stays for the result
	if fc.is_empty():
		_decision.close()
		_forecast_box.hide_forecast()
		return
	_forecast_box.hide_forecast()
	_aim_previewing = false   # a picked target: the panel is the real question now
	_aim_close_token += 1
	if _result_mode:   # a new target while the last result still shows: the question again, buttons back
		_result_mode = false
		_close_token += 1
	_decision.open(fc)   # opens, or refreshes an open one with its buttons

## The hotbar steps back while the player decides on the decision panel, and comes back after (motion: in sine, out sine).
func _fade_bar(away: bool) -> void:
	if away == _bar_away:
		return
	_bar_away = away
	if _bar_fade != null and _bar_fade.is_valid():
		_bar_fade.kill()
	_bar_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN if away else Tween.EASE_OUT)
	_bar_fade.tween_property(_bar, "modulate:a", 0.0 if away else 1.0, BAR_FADE_TIME)

func _apply() -> void:
	if not is_node_ready():
		return
	var face := _face_state()
	var deciding: bool = _decision != null and _decision.is_open() and (_deploying or _aim_previewing or _reaction_answer.is_valid() or _result_mode or not _attack_preview.is_empty() or (face == State.CONFIRM and confirm_kind == Confirm.ATTACK))
	_fade_bar(deciding)
	if _active_panel != null:
		_active_panel.set_card_cost_pending(deciding)   # what this attack spends, on the attacker's own card
	var log_face := state == State.LOG_PLAYING or (state == State.EXECUTING and _log.is_busy())
	# Fixed homes (docs/ui/hud_style_rules.md 4): in a fight the log strip and the hotbar never leave the layout, so showing
	# or hiding one never moves the other. What has nothing to do locks in place instead.
	_log.visible = not _forecast_box.visible   # in the tab, fights and exploring: the log unless the attack preview is up
	var bar_states: Array[State] = [State.ROOT_MENU, State.TARGET_SELECT, State.CONFIRM, State.INVENTORY]
	var live_bar := _active != null and bar_states.has(face)
	# The attack preview (target panel + forecast box) is the whole interface while a target is picked: the hotbar
	# has nothing to do there (CONFIRM / CANCEL / Esc all live on the target panel), so it locks.
	if face == State.CONFIRM and confirm_kind == Confirm.ATTACK:
		live_bar = false
	_bar.visible = _active != null
	if _active != null:
		var mode := HotbarScript.Mode.LOCKED
		if not live_bar:
			pass   # an enemy's turn, an action playing, the attack preview: shown, greyed and locked
		elif _exploring:
			mode = HotbarScript.Mode.READY if _explore_live else HotbarScript.Mode.LOCKED
		elif not log_face:
			match face:
				State.ROOT_MENU:
					mode = HotbarScript.Mode.READY
				State.TARGET_SELECT:
					mode = HotbarScript.Mode.AIMING
				State.CONFIRM:
					mode = HotbarScript.Mode.CONFIRM
		# An enemy's turn keeps your last unit's bar, greyed: the bottom of the screen stays yours.
		if _active.side == Unit.Side.PLAYER or _exploring:
			_bar_unit = _active
		var data := UnitView.hotbar(_bar_unit if _bar_unit != null else _active, _can_act and _bar_unit == _active, _exploring)
		if _exploring:
			data["ap"] = data["max_ap"]
		_bar.set_exploring(_exploring, _explore_states)
		_bar.show_data(data)
		_bar.set_mode(mode, _can_end)
		var aiming := face == State.TARGET_SELECT or (face == State.CONFIRM and confirm_kind == Confirm.ATTACK)
		_bar.set_aiming(_explore_aim if _exploring else (_aim_id if aiming else -1), _aim_tier)
		_bar.show_end_confirm(face == State.CONFIRM and confirm_kind == Confirm.END_TURN)
	if face != State.CONFIRM or confirm_kind != Confirm.ATTACK:
		if _target_panel.is_open() and state != State.LOG_PLAYING and state != State.EXECUTING:
			_target_panel.close()
			set_hover_unit(_hover_unit)
	# An ability is selected and waiting for a target: the forecast box names it (and its tier). Once a target is
	# picked the target panel feeds the box real numbers; in every other state the box is not ours to show.
	var aimed := _aimed_ability()
	if _aim_previewing and face != State.TARGET_SELECT and face != State.CONFIRM:   # aiming ended: the hover preview goes with it
		_aim_previewing = false
		_aim_close_token += 1
		_decision.close()
		_fade_bar(false)
	if not _attack_preview.is_empty():
		_forecast_box.hide_forecast()   # an enemy's attack is on the decision panel
	elif _log.is_busy() or Time.get_ticks_msec() < _feedback_until:
		# A line waiting for a press has the tab (bug, owner 2026-11-19): the HUD is in LOG_PLAYING, a click reads it, and the
		# aim hint over it hid the very thing the click was for, so the board seemed dead. The hint comes back after.
		_forecast_box.hide_forecast()
	elif face == State.TARGET_SELECT and aimed != null:
		_forecast_box.show_forecast(UnitView.aim_forecast(aimed, _aim_tier))
	elif not _target_panel.is_open() and _attack_preview.is_empty():
		_forecast_box.hide_forecast()
	_sync_own_card()
	_flush_energy()
	_flush_refill()

## The ability being aimed (from the hotbar id), or null.
func _aimed_ability() -> Ability:
	if _active == null or _aim_id < 0 or _aim_id >= _active.abilities.size():
		return null
	return _active.abilities[_aim_id] if _active.abilities[_aim_id] == _aim_ability else null

# --- Bar choices ----------------------------------------------------------------------

## An ability slot was picked. From the plain bar this starts aiming; while already aiming it switches
## to the new ability. Picking the ability that is already being aimed goes up a tier instead (click twice for
## Tier 2, three times for Tier 3).
func _on_action_picked(action_id: int) -> void:
	if _exploring:
		if _explore_live:
			explore_move.emit(action_id)
		return
	if state != State.ROOT_MENU and state != State.TARGET_SELECT:
		return
	if state == State.TARGET_SELECT and action_id == _aim_id:
		aim_tier_up_requested.emit()
		return
	_feedback_until = 0   # a new pick shows its own hint at once, not an older line still held
	_aim_id = action_id
	_aim_ability = _active.abilities[action_id] if _active != null and action_id >= 0 and action_id < _active.abilities.size() else null
	_aim_tier = 1
	if state == State.ROOT_MENU:
		_enter(State.TARGET_SELECT)
	else:
		_apply()
	action_chosen.emit(action_id)

## Same as clicking the ability, for what chooses one from elsewhere (a Battery pip picks Pass Energy).
func pick_action(action_id: int) -> void:
	_on_action_picked(action_id)

func _on_end_turn_pressed() -> void:
	if _exploring:
		if _explore_live:
			explore_action.emit("use")
		return
	if state != State.ROOT_MENU:
		return
	# No confirmation: END TURN ends the turn right away.
	_go(State.IDLE)
	end_turn_requested.emit()

func _on_gear_chosen(slot: int) -> void:
	if _exploring and _explore_live and _active != null and ItemEffects.free_while_exploring(_active, slot):
		explore_item_used.emit(slot)
		return
	_on_inventory_pressed()

func _on_inventory_pressed() -> void:
	if _exploring:
		if _explore_live:
			inventory_requested.emit()
		return
	if state != State.ROOT_MENU:
		return
	_enter(State.INVENTORY)
	inventory_requested.emit()

func _on_end_turn_answered(yes: bool) -> void:
	if state != State.CONFIRM or confirm_kind != Confirm.END_TURN:
		return
	confirm_kind = Confirm.NONE
	if yes:
		_go(State.IDLE)
		end_turn_requested.emit()
	else:
		_enter(State.ROOT_MENU)

func _on_target_confirm_pressed() -> void:
	if state != State.CONFIRM or confirm_kind != Confirm.ATTACK:
		return
	var target := _pending_target
	var aimed := _aimed_ability()
	if aimed != null:
		_fly_cost(aimed, _aim_tier)
	_enter_result_mode()   # the panel stays up for what happens (option D)
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_attack_active = true
	_log.hold_last = true   # the attack's log waits for Enter / a click on its last line before the HUD returns
	_locked = target
	if target != null:
		_hover.lock(UnitView.build(target))
	_go(State.EXECUTING)
	target_confirmed.emit(target)

func _cancel_confirm() -> void:
	if state != State.CONFIRM or confirm_kind != Confirm.ATTACK:
		return
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_pending_target = null
	set_hover_unit(_hover_unit)   # hover panel comes back if the mouse is still over a unit
	_enter(State.TARGET_SELECT)
	confirm_cancelled.emit()

func _on_esc_button() -> void:
	if _exploring or not back():
		undo_requested.emit()

## Back goes up exactly one layer.
func back() -> bool:
	match _face_state():
		State.TARGET_SELECT:
			aim_back_requested.emit()
		State.CONFIRM:
			if confirm_kind == Confirm.END_TURN:
				confirm_kind = Confirm.NONE
				_enter(State.ROOT_MENU)
			else:
				_cancel_confirm()
		_:
			return false
	return true

# --- Facts from the game --------------------------------------------------------------

func _on_log_line_pushed(text: String) -> void:
	if _bar != null and _bar.log_history() != null and not _exploring:
		_bar.log_history().add_line(text)   # the opened log keeps every line, by unit turn
	if (state == State.TARGET_SELECT or state == State.ROOT_MENU) and not _attack_active and not _log.is_busy():
		# Feedback while the player chooses ("Out of range", "Can't use that now"): said in the tab, nothing else. It must not
		# take the HUD into LOG_PLAYING: that locked the hotbar and ate the next click, so a click out of reach wrote a line
		# and the click after only read it, round and round (owner, 2026-11-19: "I cannot select or target a unit").
		_log.show_now(text.get_slice("	", 0))
		_feedback_until = Time.get_ticks_msec() + FEEDBACK_MS   # it holds the tab a moment, over the aim hint
		get_tree().create_timer(FEEDBACK_MS / 1000.0 + 0.05, true, false, true).timeout.connect(_apply)
		_apply()
		return
	_log.push_line(text)
	if LOG_PREEMPTS.has(state):
		_resume = state
		_go(State.LOG_PLAYING)
	else:
		_apply()   # EXECUTING / INVENTORY / LOG_PLAYING: just refresh which face is up

func _on_log_finished() -> void:
	if state == State.LOG_PLAYING:
		if _attack_active:
			_finish_attack()
		else:
			_log.hold_last = false
			if _unlock_after_log:
				_unlock_after_log = false
				_locked = null
				_hover.unlock()
				set_hover_unit(_hover_unit)
			_go(_resume)
	elif state == State.EXECUTING:
		_apply()
		# Rules and presentation may still be running; attack_resolved decides.

func _on_attack_resolved() -> void:
	if not _attack_active or state != State.EXECUTING:
		return
	if _log.is_busy():
		_resume = _rest_state()
		_go(State.LOG_PLAYING)
	else:
		_finish_attack()

## Unlock and go back to the plain menu once BOTH the attack and its log lines are done.
func _finish_attack() -> void:
	if _spent_energy > 0:
		_bar.flash_spent_energy(_spent_energy)
		_spent_energy = 0
	_attack_active = false
	_log.hold_last = false
	_pending_target = null
	_locked = null
	_hover.unlock()
	set_hover_unit(_hover_unit)
	# Back to the plain menu: the skill is not aimed again (owner, 2026-11-19: aiming it again while the battle was still
	# settling left the HUD on "PICK A TARGET" with nothing taking clicks, END TURN included).
	_aim_id = -1
	_aim_tier = 1
	_go(_rest_state())

## _apply() only reads HUD state (never `unit`), and _refresh_hud emits this for every unit on the map, so it runs
## only when this unit is one the HUD actually shows. Was: a full hotbar rebuild per unit per refresh.
func _on_unit_stats_changed(unit: Unit) -> void:
	var shown := false
	if unit == _active:
		_active_panel.set_view(UnitView.build(unit))
		shown = true
	if _hover.is_locked() and unit == _locked:
		_hover.update_locked(UnitView.build(unit))
		shown = true
	elif unit == _hover_unit and unit != _active and not _target_panel.is_open() and not _hover.is_locked():
		_hover.show_view(UnitView.build(unit), true)
		shown = true
	if unit == _pending_target and _target_panel.is_open():
		_target_panel.refresh(UnitView.build(unit), _last_forecast)
		shown = true
	if shown and [State.ROOT_MENU, State.TARGET_SELECT].has(_face_state()):
		_apply()

func _on_inventory_closed() -> void:
	if state == State.INVENTORY:
		_enter(State.ROOT_MENU)

func _on_battle_finished() -> void:
	_own_card = false
	_active_panel.clear_card()
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_attack_active = false
	_log.hold_last = false
	_locked = null
	_hover.unlock()
	_go(State.IDLE)

# --- Input -----------------------------------------------------------------------------

## battle_view calls this first from _unhandled_input. true = the UI used the event.
func handle_input(event: InputEvent) -> bool:
	if state == State.IDLE or state == State.INVENTORY:
		return false
	var clicked := event is InputEventMouseButton and (event as InputEventMouseButton).pressed
	var left_click := clicked and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	var right_click := clicked and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT
	var accept := event.is_action_pressed("ui_accept") or left_click
	var cancel := event.is_action_pressed("ui_cancel") or right_click
	var dir := _direction(event)

	# Text playing: a press types it out, then advances it. (The strip is always shown in a fight; an idle one takes nothing.)
	if _log.is_busy():
		if accept:
			_log.advance_input()
			return true
		return clicked

	# Skill keys (Hotbar.WEAPON_KEYS / SPELL_KEYS): pick a cell, also while aiming another one. Fights only.
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and not _exploring and (state == State.ROOT_MENU or state == State.TARGET_SELECT) 			and not (key.ctrl_pressed or key.alt_pressed or key.meta_pressed) and _bar.press_hotkey(key.keycode):
		return true

	match state:
		State.ROOT_MENU:
			if dir != Vector2i.ZERO:
				return _bar.navigate(dir)
			if event.is_action_pressed("ui_accept"):
				return _bar.accept()
			if cancel:
				return back()
		State.TARGET_SELECT:
			if cancel:
				return back()
		State.CONFIRM:
			if confirm_kind == Confirm.END_TURN:
				if dir != Vector2i.ZERO:
					return _bar.navigate(dir)
				if event.is_action_pressed("ui_accept"):
					return _bar.accept()
			else:
				if dir != Vector2i.ZERO:
					return _target_panel.navigate(dir)
				if event.is_action_pressed("ui_accept"):
					return _target_panel.accept()
			if cancel:
				return back()
			return clicked   # clicks elsewhere must not re-aim while the panel is open
		State.EXECUTING:
			return clicked
	return false

static func _direction(event: InputEvent) -> Vector2i:
	if event.is_action_pressed("ui_left", true):
		return Vector2i.LEFT
	if event.is_action_pressed("ui_right", true):
		return Vector2i.RIGHT
	if event.is_action_pressed("ui_up", true):
		return Vector2i.UP
	if event.is_action_pressed("ui_down", true):
		return Vector2i.DOWN
	return Vector2i.ZERO
