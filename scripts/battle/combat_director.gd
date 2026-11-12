extends Node
## Seamless on-map combat ("grid-based attack execution").
##
## No battle scene swap. The camera stays in its isometric view, pushes in a little on the
## action, and every attack plays out directly on the tile layout:
##   toast -> camera focus -> windup -> strike / projectile / spell -> impact -> recovery -> release
##
## Rules never wait on this node's visuals. Battle resolves an action instantly and emits
## `action_executed`; the director queues it and plays it back while `battle.presenting` is true
## (input, enemy AI and turn changes wait on that flag). Everything drawn here is a placeholder
## built in code (tinted quads, spheres, rings, particles, labels): swap the bodies of the
## small `_make_*` / `_burst` / `_slash` helpers for real sprites or particles later without
## touching the sequencing.
##
## Feel knobs live at the top: the @export switches, then the timing constants.

const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

## How an ability is staged on the map.
enum Kind {
	MELEE,   ## range 1: wind back, lunge into the target
	ARROW,   ## weapon at range: draw, arrow flies
	BOLT,    ## single-target magic at range: magic circle, orb flies
	BURST,   ## area magic: tiles light up, orb lobs in, shockwave across the area
}

## (Unit) -> {rect, left}: the profile on screen for that unit, {} for none (BattleUI.profile_of). Unset: every roll stands over its unit's head.
var profile_of := Callable()
## (user, victim): both units are about to show a roll, so put their profiles up (BattleUI.show_attack_pair).
var profile_pair := Callable()

## Emitted once the queue is empty and the camera is released.
signal finished
## The action being played reached its impact: a hit lands, or a cast's ring strikes its aim. Moves the rules made during the
## action (a Shove's push, a pull) are held back by the view until now.
signal impact
## A victim's HP has just visibly changed (hit landed or miss resolved): the HUD refreshes its panel.
signal unit_hit(unit: Unit)
## A blow reached `victim`, on the frame its hit-stop starts: the HUD reacts in step. strength 0 miss, 1 hit, 2 crit, 3 kill.
signal impact_felt(user: Unit, victim: Unit, strength: int)
## This blow earned `user` a pip of Energy (Energy.Type), taken from `victim`: the HUD shows it travelling.
signal energy_earned(user: Unit, victim: Unit, type: int)
## A sound to play now, in step with what is on screen (scripts/audio/sound_catalog.gd lists the cues).
signal sound_cue(cue: StringName)
signal _impacts_done

# --- Feel switches (editable on the node, or set from code) -------------------
@export_group("Switches")
## Off = no animation at all: HP labels and deaths update instantly, like before this system.
@export var enabled := true
@export var camera_focus_enabled := true
@export var hit_stop_enabled := true
@export var shake_enabled := true
@export var show_toast := true
## The dice over each target, tumbling through the windup and landing with the blow.
@export var show_rolls := true
@export_group("Pace")
## 1.0 = normal. 2.0 = everything twice as fast.
@export var speed := 1.0
## Holding SPACE multiplies speed by this, so a long enemy phase can be skimmed.
@export var fast_forward_mult := 2.5
## Camera distance multiplier while an action plays (< 1 = push in).
@export var focus_zoom := 0.78

# --- Timing (seconds at speed 1.0) ---------------------------------------------
const CAMERA_IN_TIME := 0.28
const CAMERA_OUT_TIME := 0.35
const CAMERA_HOLD_AFTER := 0.3     # how long the framing stays after the last impact, before the camera lets go
const CAMERA_SETTLE_WAIT := 0.18   # how long to wait on the pan before the windup starts
const MELEE_WINDUP := 0.16
const MELEE_STRIKE := 0.07
const MELEE_BACKSWING := 0.16      # how far the attacker leans back, in tiles
const MELEE_LUNGE_MAX := 0.65      # how far toward the target the lunge travels, in tiles
const ARROW_WINDUP := 0.18
const SPELL_WINDUP := 0.42
const RECOVER_TIME := 0.2
const AFTER_IMPACT_LINGER := 0.12
const IMPACT_STAGGER := 0.07       # per tile of distance from an area's centre
const TILE_FX_LIFT := 0.025
const TOAST_FADE := 0.15
const ROLL_LEAD := 0.25            # extra tumble before the windup starts, so the target number can be read
const ROLL_HOLD := 0.3             # the landed roll stays this long after the action, on top of the recovery
const ROLL_STEP := 0.05            # seconds per face
const ROLL_LIFT := 0.75            # the card's foot, above the target's chest
const ROLL_NUMBER_FONT := 32       # twice the pixel font's size, so it stays crisp
const ROLL_DIE_SIZE := 54.0
const ROLL_BONUS_DROP := 8.0       # the modifier's tab lines up with the top die, inside the frame's margin
const ROLL_TAB_H := 34.0           # a tab's height, so the die's frame lines up with the profile's
const ROLL_GAP := 6.0              # between a card and the profile it stands beside
const ROLL_PANEL_TOP := 16.0       # a profile's headroom (UnitPanel3D.LIFT): the dice line up with the frame, not the air above it

# --- Hit feel ----------------------------------------------------------------
const WORD_TYPE_TIME := 0.2
## The kept die landing: real seconds.
const DIE_SLAM_FROM := 1.7
const DIE_SLAM_TURN := -6.0
const DIE_SLAM_SQUASH := 0.92
const DIE_SLAM_TIME := 0.09
const DIE_SETTLE_TIME := 0.1
const DIE_NAT_20 := Color(1.0, 0.82, 0.25)
const DIE_NAT_1 := Color(1.0, 0.55, 0.5)
## Damage numbers: real seconds. describe_result()'s kinds that are stamped; a miss, a resist and a heal float up as before.
const STAMP_KINDS: Array[String] = ["hit", "crit", "save_fail"]
const STAMP_FROM := 2.4
const STAMP_CRIT_FROM := 3.2
const STAMP_SQUASH := 0.88
const STAMP_TIME := 0.09
const STAMP_SETTLE := 0.1
const STAMP_HOLD := 0.3
const STOP_NORMAL := 0.06         # real seconds the game freezes on a hit
const STOP_CRIT := 0.12
const STOP_KILL := 0.10
const SLOWMO_KILL_TIME := 0.35     # real seconds of slow motion after a killing blow
const SLOWMO_KILL_SCALE := 0.25
const STOP_SCALE := 0.04           # Engine.time_scale during a freeze
const SHAKE_HIT := 0.10
const SHAKE_CRIT := 0.28
const SHAKE_KILL := 0.34
const SHAKE_BURST := 0.18
const KNOCKBACK_DIST := 0.28
const PUSH_SLIDE := 0.16

# --- Weapon sounds (cues in scripts/audio/sound_catalog.gd) ------------------------
const SWING_CUES := {
	Weapons.Type.SWORD: &"swing_blade", Weapons.Type.DAGGER: &"swing_blade",
	Weapons.Type.AXE: &"swing_heavy", Weapons.Type.MACE: &"swing_heavy", Weapons.Type.STAFF: &"swing_heavy",
	Weapons.Type.SPEAR: &"swing_spear",
}
const IMPACT_CUES := {
	Weapons.Type.SWORD: &"impact_blade", Weapons.Type.DAGGER: &"impact_blade",
	Weapons.Type.AXE: &"impact_axe",
	Weapons.Type.MACE: &"impact_blunt", Weapons.Type.STAFF: &"impact_blunt",
	Weapons.Type.SPEAR: &"impact_spear",
}

# --- Placeholder colours ---------------------------------------------------------
const COLOR_WEAPON := Color(1.0, 0.92, 0.6)
const COLOR_TARGET_TILE := Color(1.0, 0.3, 0.2)
const COLOR_MISS := Color(0.75, 0.75, 0.8)
const COLOR_HEAL := Color(0.5, 1.0, 0.55)
const COLOR_DUST := Color(0.62, 0.56, 0.48)
## Sprite shapes (x, y) for body motion: a sprite has no attack frames, so its whole body moves.
const SQUASH_CROUCH := Vector2(1.14, 0.86)
const SQUASH_STRETCH := Vector2(0.84, 1.18)
const SQUASH_HIT := Vector2(1.18, 0.82)
const SQUASH_HIT_CRIT := Vector2(1.32, 0.68)
const SQUASH_FALLEN := Vector2(1.3, 0.16)
const SPELL_COLORS: Array[Color] = [
	Color(1.0, 0.55, 0.15), Color(0.35, 0.75, 1.0), Color(0.75, 0.45, 1.0),
	Color(0.4, 1.0, 0.55), Color(1.0, 0.4, 0.55), Color(1.0, 0.9, 0.3),
]

var stage: Stage3D
var battle: Battle
## True from the moment an action is queued until the camera is released.
var busy := false

var _queue: Array[Dictionary] = []
var _running := false
var _fx_root: Node3D
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _stop_count := 0
var _squashes := {}   # Unit -> its running squash tween
var _impacts_left := 0
var _tile_mesh: PlaneMesh
var _slash_tex: ImageTexture
var _circle_tex: ImageTexture

func setup(p_stage: Stage3D, p_battle: Battle) -> void:
	stage = p_stage
	battle = p_battle
	_fx_root = Node3D.new()
	_fx_root.name = "CombatFx"
	stage.add_child(_fx_root)
	_tile_mesh = PlaneMesh.new()
	_tile_mesh.size = Vector2(Stage3D.HIGHLIGHT_SIZE, Stage3D.HIGHLIGHT_SIZE)
	_build_toast()
	battle.action_executed.connect(_on_action_executed)
	battle.cast_cancelled.connect(_on_cast_cancelled)
	_prewarm()

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	_free_moved_overlay()

# =============================================================================
# Pure helpers (static, no scene needed: these are what the tests cover)
# =============================================================================

static func classify(a: Ability) -> int:
	if a.area_radius > 0:
		return Kind.BURST
	if a.range_tiles <= 1 or a.reach:
		return Kind.MELEE
	return Kind.BOLT if is_magic(a) else Kind.ARROW

## Spell slots, saves, auto-damage and INT / WIS attacks read as magic; the rest as weapons.
static func is_magic(a: Ability) -> bool:
	return a.slot_level > 0 or a.roll != Ability.Roll.ATTACK or a.stat >= Ability.Stat.INT

static func ability_color(a: Ability) -> Color:
	if not is_magic(a):
		return COLOR_WEAPON
	return SPELL_COLORS[absi(a.display_name.hash()) % SPELL_COLORS.size()]

## True when the victim actually took damage (decides hit-stop, shake, knockback vs. dodge).
static func landed(result: Dictionary) -> bool:
	return int(result["amount"]) > 0

## What floats over a victim: {"kind", "text", "color", "size"}. Kinds: miss, crit, hit, resist, save_fail.
static func describe_result(result: Dictionary) -> Dictionary:
	var info: Dictionary = result["info"]
	var amount := int(result["amount"])
	if info.has("hit"):
		if not info["hit"]:
			return {"kind": "miss", "text": "MISS", "color": COLOR_MISS, "size": 1.0}
		if info["crit"]:
			return {"kind": "crit", "text": "%d!" % amount, "color": Color(1.0, 0.85, 0.2), "size": 1.6}
		return {"kind": "hit", "text": str(amount), "color": Color.WHITE, "size": 1.0}
	if info.has("success"):
		if info["success"]:
			var text := "RESIST" if amount <= 0 else str(amount)
			return {"kind": "resist", "text": text, "color": Color(0.55, 0.9, 1.0), "size": 0.9}
		return {"kind": "save_fail", "text": str(amount), "color": Color(1.0, 0.72, 0.4), "size": 1.1}
	return {"kind": "hit", "text": str(amount), "color": Color.WHITE, "size": 1.0}

## What an impact sounds like: the weapon on top of a body thud. A kill is the crit thud plus its own hit.
static func sound_cues(result: Dictionary, ability: Ability, weapon_type: int = Weapons.Type.NONE) -> Array[StringName]:
	if result.get("healed", false):
		return [&"spell_impact"]
	if not landed(result):
		return [&"miss"]
	var cues: Array[StringName] = []
	var weapon_cue := impact_cue(ability, weapon_type)
	if weapon_cue != &"":
		cues.append(weapon_cue)
	if result["died"]:
		cues.append(&"crit")
		cues.append(&"kill")
	elif describe_result(result)["kind"] == "crit":
		cues.append(&"crit")
	else:
		cues.append(&"hit")
	if is_magic(ability):
		cues.append(&"spell_impact")
	return cues

## The weapon's half of an impact, or &"" when only the body thud plays (spells, bare hands).
static func impact_cue(ability: Ability, weapon_type: int = Weapons.Type.NONE) -> StringName:
	if is_magic(ability):
		return &""
	match classify(ability):
		Kind.MELEE:
			return IMPACT_CUES.get(weapon_type, &"")
		Kind.ARROW:
			return &"impact_arrow"
	return &""

## What the start of an attack sounds like.
static func windup_cue(ability: Ability, weapon_type: int = Weapons.Type.NONE) -> StringName:
	match classify(ability):
		Kind.MELEE:
			return SWING_CUES.get(weapon_type, &"swing")
		Kind.ARROW:
			return &"crossbow_release" if weapon_type == Weapons.Type.CROSSBOW else &"arrow_release"
	return &"spell_cast"

## The weapon type an attack sounds like. Spells are NONE even from a staff.
static func sound_weapon(user: Unit, ability: Ability) -> int:
	if is_magic(ability):
		return Weapons.Type.NONE
	var weapon: Item = user.weapon_for(ability)
	return weapon.weapon_type if weapon != null else Weapons.Type.NONE

# =============================================================================
# Queue
# =============================================================================

func _on_action_executed(user: Unit, ability: Ability, cell: Vector2i, results: Array, tag: String) -> void:
	if not _can_animate():
		_apply_instant(results)
		return
	for r: Dictionary in results:
		if r.has("pushed_from") and stage.has_unit(r["unit"]):
			stage.hold_rest(r["unit"], r["pushed_from"], int(r["pushed_height"]))
	_enqueue({"type": "action", "user": user, "ability": ability, "cell": cell, "results": results, "tag": tag})

func _on_cast_cancelled(cast: Battle.PendingCast, reason: String) -> void:
	# Only a spell that resolves onto nothing is worth a beat. Losing caster / target is silent.
	if reason != "fizzle" or not _can_animate():
		return
	_enqueue({"type": "fizzle", "ability": cast.ability, "cell": cast.cell, "caster": cast.caster})

func _can_animate() -> bool:
	return enabled and stage != null and battle != null and is_inside_tree()

## Disabled / headless path: land the numbers and the deaths with no animation.
## HP and deaths with no animation: the ground hurting someone (Battle.ground_hurt).
func apply_results(results: Array) -> void:
	_apply_instant(results)
	if stage == null:
		return
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if stage.has_unit(u) and int(r["amount"]) > 0:
			_float_text(stage.unit_chest(u), {"text": str(r["amount"]), "color": Color(1.0, 0.6, 0.2), "size": 1.0})

func _apply_instant(results: Array) -> void:
	if stage == null:
		return
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if not stage.has_unit(u):
			continue
		stage.update_hp(u, int(r["hp_after"]))
		if r["died"]:
			stage.hide_unit(u)

func _enqueue(ev: Dictionary) -> void:
	_queue.append(ev)
	# Set synchronously: Battle's very next lines (AI end_turn, next turn) must already see it.
	busy = true
	battle.presenting = true
	if not _running:
		_run_queue()

func _run_queue() -> void:
	_running = true
	while not _queue.is_empty():
		var ev: Dictionary = _queue.pop_front()
		match ev["type"]:
			"action":
				await _play_action(ev)
			"fizzle":
				await _play_fizzle(ev)
	_hide_toast()
	if camera_focus_enabled:
		await _wait(CAMERA_HOLD_AFTER)   # hold the framing while the HUD still shows the victim
		stage.camera_release(CAMERA_OUT_TIME / _spd())
	# Order matters: flags drop first so whatever Battle does on presentation_finished
	# (begin the next turn, run the AI) sees an idle director.
	_running = false
	busy = false
	battle.presenting = false
	impact.emit()   # nothing held back outlives the action
	finished.emit()

# =============================================================================
# One action
# =============================================================================

func _play_action(ev: Dictionary) -> void:
	var user: Unit = ev["user"]
	var ability: Ability = ev["ability"]
	var cell: Vector2i = ev["cell"]
	var results: Array = ev["results"]
	var tag: String = ev["tag"]
	if not stage.has_unit(user):
		_apply_instant(results)
		return

	var kind := classify(ability)
	var color := TREMOR_COLOR if ability.get("fracture_physical") == true else ability_color(ability)   # Tremor casts in earth colour
	for u in _participants(user, results):
		stage.settle_unit(u)

	var origin := stage.unit_rest(user)
	var center := stage.cell_top(cell)
	var primary := _primary_chest(results, center)
	var ctx := {
		"kind": kind, "color": color, "user": user, "ability": ability,
		"origin": origin, "center": center, "center_cell": cell,
	}

	_show_toast("Opportunity Attack" if tag == "reaction" else ability.display_name)
	_focus_camera(origin, center, kind)
	var rolling := _start_rolls(user, results, ability)
	await _wait(CAMERA_SETTLE_WAIT + (ROLL_LEAD if rolling else 0.0))
	stage.face_toward(user, center)

	var dir := _flat_dir(origin, center)
	sound_cue.emit(windup_cue(ability, sound_weapon(user, ability)))
	if results.is_empty():   # a cast that hits nobody now: ground, a wall, a tick sequence, a boulder, a tunnel
		await _stage_cast(user, origin, cell, ability, color)
		kind = -1
	match kind:
		Kind.MELEE:
			await _stage_melee(user, origin, center, dir, cell)
		Kind.ARROW:
			await _stage_arrow(user, origin, primary, dir, results, cell, color)
		Kind.BOLT:
			await _stage_bolt(user, origin, primary, results, cell, color)
		Kind.BURST:
			await _stage_burst(user, origin, center, cell, ability, color)

	_land_rolls()
	impact.emit()
	await _run_impacts(results, ctx)
	await _recover(user, origin)
	await _wait(AFTER_IMPACT_LINGER + (ROLL_HOLD if rolling else 0.0))
	clear_rolls()
	for u in _participants(user, results):
		if stage.has_unit(u) and u.is_alive():
			stage.settle_unit(u)

func _participants(user: Unit, results: Array) -> Array[Unit]:
	var out: Array[Unit] = []
	if stage.has_unit(user):
		out.append(user)
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if stage.has_unit(u) and not out.has(u):
			out.append(u)
	return out

## Where projectiles aim: the first victim's chest, or the tile for an empty area.
func _primary_chest(results: Array, fallback: Vector3) -> Vector3:
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if stage.has_unit(u):
			return stage.unit_chest(u)
	return fallback + Vector3(0.0, 0.5, 0.0)

func _focus_camera(origin: Vector3, center: Vector3, kind: int) -> void:
	if not camera_focus_enabled:
		return
	var gap := _flat_dist(origin, center)
	var mid := origin.lerp(center, 0.65 if kind == Kind.BURST else 0.5)
	# Long shots stay wider so both ends of the action are in frame.
	var zoom := lerpf(focus_zoom, 1.0, clampf((gap - 2.0) / 5.0, 0.0, 1.0))
	stage.camera_focus(mid, zoom, CAMERA_IN_TIME / _spd())

# --- Staging per kind ---------------------------------------------------------

func _stage_melee(user: Unit, origin: Vector3, center: Vector3, dir: Vector3, cell: Vector2i) -> void:
	var lunge := clampf(_flat_dist(origin, center) - 0.5, 0.0, MELEE_LUNGE_MAX)
	_flash_tile(cell, COLOR_TARGET_TILE, MELEE_WINDUP + MELEE_STRIKE + 0.2, 0.45)
	_squash(user, SQUASH_CROUCH, MELEE_WINDUP, 0.0)
	await _move_holder(user, origin - dir * MELEE_BACKSWING, MELEE_WINDUP, Tween.TRANS_SINE, Tween.EASE_OUT)
	_squash(user, SQUASH_STRETCH, MELEE_STRIKE, RECOVER_TIME)
	await _move_holder(user, origin + dir * lunge, MELEE_STRIKE, Tween.TRANS_CUBIC, Tween.EASE_IN)

func _stage_arrow(user: Unit, origin: Vector3, aim: Vector3, dir: Vector3, results: Array, cell: Vector2i, color: Color) -> void:
	_flash_tile(cell, COLOR_TARGET_TILE, ARROW_WINDUP + 0.3, 0.45)
	await _move_holder(user, origin - dir * 0.1, ARROW_WINDUP, Tween.TRANS_SINE, Tween.EASE_OUT)
	# A miss grazes past the target instead of hitting it.
	var end := aim
	if not results.is_empty() and not landed(results[0]):
		var side := dir.cross(Vector3.UP)
		end = aim + side * 0.5 + dir * 0.2
	var from := stage.unit_chest(user)
	_recoil(user, origin, dir)
	_squash(user, SQUASH_STRETCH, 0.05, RECOVER_TIME)
	await _fly(from, end, clampf(from.distance_to(end) * 0.045, 0.16, 0.45), 0.25, color, true)

func _stage_bolt(user: Unit, origin: Vector3, aim: Vector3, results: Array, cell: Vector2i, color: Color) -> void:
	_flash_tile(cell, COLOR_TARGET_TILE, SPELL_WINDUP + 0.3, 0.4)
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.2)
	_cast_pose(user, color)
	await _wait(SPELL_WINDUP)
	var from := stage.unit_chest(user)
	var end := aim
	if not results.is_empty() and not landed(results[0]):
		end = aim + _side_of(origin, aim) * 0.5
	_fade_out_free(circle, 0.15, &"circle")
	await _fly(from, end, clampf(from.distance_to(end) * 0.05, 0.18, 0.5), 0.2, color, false)

func _stage_burst(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, color: Color) -> void:
	var telegraph := _telegraph(_area_cells(cell, ability.area_radius), color, SPELL_WINDUP)
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.3)
	_cast_pose(user, color)
	await _wait(SPELL_WINDUP)
	_fade_out_free(circle, 0.15, &"circle")
	var from := stage.unit_chest(user)
	var to := center + Vector3(0.0, 0.1, 0.0)
	var gap := from.distance_to(to)
	await _fly(from, to, clampf(0.25 + gap * 0.04, 0.3, 0.6), 1.2 + gap * 0.1, color, false)
	_ring(center, color, 0.3, ability.area_radius + 0.8, 0.5)
	_burst(center + Vector3(0.0, 0.2, 0.0), color, true)
	if shake_enabled:
		stage.camera_shake(SHAKE_BURST, 0.3)
	for q in telegraph:
		_fade_out_free(q, 0.25, &"quad")

## A cast with no hit of its own (yet): the rune circle under the caster, its pose, and the tiles it will cover lighting up,
## then a small ring on the aim. Whatever it does later (a sequence landing, a wall rising) shows when it happens.
func _stage_cast(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, color: Color) -> void:
	var cells: Array[Vector2i] = battle.aim_cells(user, ability, cell) if battle != null else []
	if cells.is_empty():
		cells = _area_cells(cell, ability.area_radius)
	var telegraph := _telegraph(cells, color, SPELL_WINDUP)
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.3)
	_cast_pose(user, color)
	await _wait(SPELL_WINDUP)
	_fade_out_free(circle, 0.15, &"circle")
	if battle != null and battle.grid.has_tile(cell):
		_ring(stage.cell_top(cell), color, 0.2, 1.0, 0.4)
	impact.emit()   # the ring strikes: what the cast moved moves now
	for q in telegraph:
		_fade_out_free(q, 0.3, &"quad")
	await _wait(0.2)

func _play_fizzle(ev: Dictionary) -> void:
	var ability: Ability = ev["ability"]
	var cell: Vector2i = ev["cell"]
	var center := stage.cell_top(cell)
	_show_toast("%s fizzles" % ability.display_name)
	if camera_focus_enabled:
		stage.camera_focus(center, lerpf(focus_zoom, 1.0, 0.4), CAMERA_IN_TIME / _spd())
	await _wait(CAMERA_SETTLE_WAIT)
	sound_cue.emit(&"spell_fizzle")
	for c in _area_cells(cell, ability.area_radius):
		_flash_tile(c, COLOR_MISS, 0.5, 0.4)
	_float_text(center + Vector3(0.0, 0.4, 0.0), {"text": "FIZZLE", "color": COLOR_MISS, "size": 1.0})
	await _wait(0.5)

# =============================================================================
# Impact
# =============================================================================

func _run_impacts(results: Array, ctx: Dictionary) -> void:
	var live: Array[Dictionary] = []
	for r: Dictionary in results:
		if stage.has_unit(r["unit"]):
			live.append(r)
	if live.is_empty():
		return
	_impacts_left = live.size()
	for r in live:
		var delay := 0.0
		if ctx["kind"] == Kind.BURST:
			var u: Unit = r["unit"]
			delay = IMPACT_STAGGER * Grid.distance(u.cell, ctx["center_cell"])
		_impact(r, ctx, delay)
	if _impacts_left > 0:
		await _impacts_done

func _impact(r: Dictionary, ctx: Dictionary, delay: float) -> void:
	if delay > 0.0:
		await _wait(delay)
	await _impact_visuals(r, ctx)
	_impacts_left -= 1
	if _impacts_left <= 0:
		_impacts_done.emit()

func _impact_visuals(r: Dictionary, ctx: Dictionary) -> void:
	var u: Unit = r["unit"]
	var desc := describe_result(r)
	var chest := stage.unit_chest(u)
	var push := _knock_dir(ctx, u)
	var color: Color = ctx["color"]
	var kind: int = ctx["kind"]
	for cue in sound_cues(r, ctx["ability"], sound_weapon(ctx["user"], ctx["ability"])):
		sound_cue.emit(cue)
	if r.get("effect", false):   # an item's active with no blow in it: a word over the unit, and a shove if there is one
		stage.update_hp(u, int(r["hp_after"]))
		unit_hit.emit(u)
		if r.has("tier_word"):
			_float_text(chest, {"text": r["tier_word"], "color": COLOR_WEAPON, "size": 0.9, "typed": true})
		if r.has("pushed_from"):
			stage.release_rest(u)
			await _move_holder(u, stage.unit_rest(u), PUSH_SLIDE, Tween.TRANS_CUBIC, Tween.EASE_OUT)
		return
	if r.get("healed", false):
		stage.update_hp(u, int(r["hp_after"]))
		unit_hit.emit(u)
		_float_text(chest, {"text": "+%d" % int(r["gain"]), "color": COLOR_HEAL, "size": 1.1})
		_ring(stage.unit_rest(u), COLOR_HEAL, 0.2, 0.8, 0.35)
		_burst(chest, COLOR_HEAL, false)
		_squash(u, SQUASH_STRETCH, 0.1, 0.25)
		return

	if not landed(r):
		stage.update_hp(u, int(r["hp_after"]))
		unit_hit.emit(u)
		impact_felt.emit(ctx["user"], u, 0)
		_float_text(chest, desc)
		_flash_tile(u.cell, COLOR_MISS, 0.3, 0.35)
		await _dodge(u, push)
		return

	var crit: bool = desc["kind"] == "crit"
	var died: bool = r["died"]
	_flash_tile(u.cell, color, 0.4, 0.7)
	_burst(chest, color, crit or died)
	if kind == Kind.MELEE:
		_slash(chest, crit)
	elif kind == Kind.BOLT:
		_ring(stage.unit_rest(u), color, 0.2, 0.9, 0.3)
		_ring(stage.unit_rest(u), color.lightened(0.4), 0.1, 0.5, 0.22)
	_flash_unit(u, crit or died)
	if not died:
		_squash(u, SQUASH_HIT_CRIT if crit else SQUASH_HIT, 0.04, 0.24)
	stage.update_hp(u, int(r["hp_after"]))
	unit_hit.emit(u)
	impact_felt.emit(ctx["user"], u, 3 if died else (2 if crit else 1))
	if r.has("energy_earned"):
		energy_earned.emit(ctx["user"], u, int(r["energy_earned"]))
	_float_text(chest, desc)
	if r.has("tier_word"):
		_float_text(chest + Vector3.UP * 0.5, {"text": r["tier_word"], "color": COLOR_WEAPON, "size": 0.9, "typed": true})

	# The freeze lands on the flash frame; shake and knockback burst out of it.
	if died:
		await _hit_stop(STOP_KILL, STOP_SCALE)
		_hit_stop(SLOWMO_KILL_TIME, SLOWMO_KILL_SCALE)
	elif crit:
		await _hit_stop(STOP_CRIT, STOP_SCALE)
	else:
		await _hit_stop(STOP_NORMAL, STOP_SCALE)
	if shake_enabled and kind != Kind.BURST:
		stage.camera_shake(SHAKE_KILL if died else (SHAKE_CRIT if crit else SHAKE_HIT), 0.3 if (crit or died) else 0.2)

	if died:
		if r.has("pushed_from"):
			stage.release_rest(u)
		await _death(u, push)
	elif r.has("pushed_from"):   # the shove: across to where the rules already put it
		stage.release_rest(u)
		await _move_holder(u, stage.unit_rest(u), PUSH_SLIDE, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	else:
		await _knockback(u, push, KNOCKBACK_DIST * (1.6 if crit else 1.0))

## Direction a victim is shoved: away from the attacker, or away from the blast centre.
## Standing on the centre (or hitting yourself) pops the unit upward instead.
func _knock_dir(ctx: Dictionary, u: Unit) -> Vector3:
	var from: Vector3 = ctx["center"] if ctx["kind"] == Kind.BURST else ctx["origin"]
	var d := stage.unit_rest(u) - from
	d.y = 0.0
	if d.length() < 0.01:
		return Vector3.UP * 0.8
	return d.normalized()

func _knockback(u: Unit, dir: Vector3, dist: float) -> void:
	var holder := stage.holder_of(u)
	var rest := stage.unit_rest(u)
	var t := _tween()
	t.tween_property(holder, "position", rest + dir * dist, 0.06).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(holder, "position", rest, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished

func _dodge(u: Unit, dir: Vector3) -> void:
	var holder := stage.holder_of(u)
	var rest := stage.unit_rest(u)
	var side := dir.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized() * (1.0 if randf() < 0.5 else -1.0)
	var t := _tween()
	t.tween_property(holder, "position", rest + side * 0.38, 0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(holder, "position", rest, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished

func _death(u: Unit, dir: Vector3) -> void:
	var holder := stage.holder_of(u)
	var sprite := stage.sprite_of(u)
	var rest := stage.unit_rest(u)
	var t := _tween().set_parallel(true)
	t.tween_property(holder, "position", rest + dir * 0.4, 0.5) \
		.set_delay(0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(sprite, "modulate", Color(0.5, 0.5, 0.5, 0.0), 0.5).set_delay(0.25)
	_squash(u, SQUASH_FALLEN, 0.28, 0.0)   # it goes down flat on its feet, then fades
	_burst(rest + Vector3(0.0, 0.1, 0.0), COLOR_DUST, false)
	_ring(rest, COLOR_DUST, 0.2, 0.9, 0.4)
	await t.finished
	stage.hide_unit(u)

func _flash_unit(u: Unit, strong: bool) -> void:
	var sprite := stage.sprite_of(u)
	sprite.shaded = false
	sprite.modulate = Color(3.0, 3.0, 3.0)
	var fade_to := Color(1.0, 0.55, 0.3) if strong else Color(1.0, 0.45, 0.45)
	var t := _tween()
	t.tween_property(sprite, "modulate", fade_to, 0.05)
	t.tween_property(sprite, "modulate", Color.WHITE, 0.25)
	t.tween_callback(func() -> void:
		if is_instance_valid(sprite):
			sprite.shaded = true)

# =============================================================================
# Attacker poses
# =============================================================================

## Body motion for a sprite with one pose: squashed or stretched from its feet to `shape` (x, y), then, when `back` > 0, springing home.
func _squash(u: Unit, shape: Vector2, time: float, back: float) -> void:
	if not stage.has_unit(u):
		return
	var sprite := stage.sprite_of(u)
	var rest := stage.sprite_rest_y(u)
	if _squashes.has(u) and (_squashes[u] as Tween).is_valid():
		(_squashes[u] as Tween).kill()
	var apply := func(v: Vector2) -> void:
		if is_instance_valid(sprite):
			sprite.scale = Vector3(v.x, v.y, 1.0)
			sprite.position.y = rest * v.y
	var t := _tween()
	_squashes[u] = t
	t.tween_method(apply, Vector2(sprite.scale.x, sprite.scale.y), shape, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if back > 0.0:
		t.tween_method(apply, shape, Vector2.ONE, back).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _move_holder(u: Unit, to: Vector3, time: float, trans_type: int, ease_type: int) -> void:
	var t := _tween()
	t.tween_property(stage.holder_of(u), "position", to, time).set_trans(trans_type).set_ease(ease_type)
	await t.finished

## Quick kick back on release, not awaited.
func _recoil(u: Unit, origin: Vector3, dir: Vector3) -> void:
	var t := _tween()
	t.tween_property(stage.holder_of(u), "position", origin - dir * 0.2, 0.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(stage.holder_of(u), "position", origin, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## Caster rises a little and takes on the spell colour. Reset by _recover / settle_unit.
func _cast_pose(u: Unit, color: Color) -> void:
	var sprite := stage.sprite_of(u)
	var t := _tween().set_parallel(true)
	t.tween_property(sprite, "position:y", stage.sprite_rest_y(u) + 0.14, SPELL_WINDUP * 0.7) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "modulate", Color.WHITE.lerp(color, 0.55), SPELL_WINDUP * 0.7)

func _recover(u: Unit, origin: Vector3) -> void:
	if not stage.has_unit(u) or not u.is_alive():
		return
	var sprite := stage.sprite_of(u)
	var t := _tween().set_parallel(true)
	if not stage.is_moving(u):   # a unit the action moved (Heavy Tread, a push) is hopping to its new tile: leave it be
		var home := stage.unit_rest(u) if stage.unit_rest(u).distance_to(origin) > 0.01 else origin
		t.tween_property(stage.holder_of(u), "position", home, RECOVER_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(sprite, "position:y", stage.sprite_rest_y(u), RECOVER_TIME)
	t.tween_property(sprite, "modulate", Color.WHITE, RECOVER_TIME)
	await t.finished

# =============================================================================
# Placeholder visuals (swap these bodies for real art later)
# =============================================================================

# --- Effect pooling -----------------------------------------------------------
# Every effect below is taken from a pool and handed back when it ends, so a fight allocates nodes, meshes and
# materials a handful of times (the first use of each effect) instead of on every hit. Meshes, glow materials and
# colour ramps are shared. Only materials that are faded per instance (rings, tile quads, rune circle) are owned.

const POOL_MAX := 48
var _rolls: Array = []              # the cards showing now: {card, dice, face, unit, shows, at}
var _roll_cards: Array[HBoxContainer] = []
var _overlay_moved := false
var _rolling := false
var _pool: Dictionary = {}          # kind -> Array of idle nodes (hidden, still in the tree)
var _shared_meshes: Dictionary = {} # key -> Mesh
var _glow_mats: Dictionary = {}     # "rgba|vertex" -> StandardMaterial3D (never modified after creation)
var _ramps: Dictionary = {}         # Color -> Gradient

func _take(kind: StringName, factory: Callable) -> Node3D:
	var idle: Array = _pool.get(kind, [])
	var n: Node3D = null
	while n == null and not idle.is_empty():
		var c: Node3D = idle.pop_back()
		if is_instance_valid(c):
			n = c
	if n == null:
		n = factory.call()
		_fx_root.add_child(n)
	n.visible = true
	return n

func _give(kind: StringName, n: Node3D) -> void:
	if not is_instance_valid(n):
		return
	n.visible = false
	if not _pool.has(kind):
		_pool[kind] = []
	var idle: Array = _pool[kind]
	if idle.has(n):
		return
	if idle.size() >= POOL_MAX:
		n.queue_free()
	else:
		idle.append(n)

## Pays every first-use cost up front (textures, shared materials / ramps, node creation, shader / pipeline
## compile) so the first attack of each kind does not hitch. Effects are drawn once, buried under the board.
func _prewarm() -> void:
	_get_slash_texture()
	_get_circle_texture()
	var colors: Array[Color] = [COLOR_WEAPON, COLOR_MISS, COLOR_TARGET_TILE, Color.WHITE]
	colors.append_array(SPELL_COLORS)
	for c in colors:
		_glow_material(c, false)
		_glow_material(c, true)
		_fade_ramp(c)
	var cells: Array = battle.grid.heights.keys()
	var spot := stage.cell_top(cells[0] if not cells.is_empty() else Vector2i.ZERO) - Vector3(0.0, 3.0, 0.0)
	var tiny := Vector3.ONE * 0.001
	var held: Array = []   # [kind, node]
	for spec: Array in [
		[&"arrow", _make_projectile.bind(true)], [&"orb", _make_projectile.bind(false)],
		[&"slash", _make_slash], [&"ring", _make_ring], [&"circle", _make_circle],
		[&"quad", _make_tile_quad], [&"text", _make_float_text],
		[&"burst_small", _make_burst.bind(false, &"burst_small")],
		[&"burst_big", _make_burst.bind(true, &"burst_big")],
	]:
		var kind: StringName = spec[0]
		var n := _take(kind, spec[1])
		n.position = spot
		n.scale = tiny
		if n is CPUParticles3D:
			(n as CPUParticles3D).emitting = true
		elif n.get_child_count() > 1 and n.get_child(1) is CPUParticles3D:
			(n.get_child(1) as CPUParticles3D).emitting = true
		held.append([kind, n])
	for _i in 3:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	for h: Array in held:
		var n: Node3D = h[1]
		if n is CPUParticles3D:
			(n as CPUParticles3D).emitting = false
		elif n.get_child_count() > 1 and n.get_child(1) is CPUParticles3D:
			(n.get_child(1) as CPUParticles3D).emitting = false
		n.scale = Vector3.ONE
		_give(h[0], n)

func _mesh(key: String, build: Callable) -> Mesh:
	if not _shared_meshes.has(key):
		_shared_meshes[key] = build.call()
	return _shared_meshes[key]

## Projectile along a (lobbed) arc. Arrows are slim and point along their path; orbs trail sparks.
func _fly(from: Vector3, to: Vector3, time: float, arc: float, color: Color, arrow: bool) -> void:
	var kind: StringName = &"arrow" if arrow else &"orb"
	var p := _take(kind, _make_projectile.bind(arrow))
	var body: MeshInstance3D = p.get_child(0)
	body.scale = Vector3.ONE   # a boulder may have used this orb, bigger
	body.material_override = _glow_material(color, false)
	if not arrow:
		var trail: CPUParticles3D = p.get_child(1)
		trail.color_ramp = _fade_ramp(color)
		trail.restart()
		trail.emitting = true
	p.transform = Transform3D(Basis.IDENTITY, from)
	var t := _tween()
	t.tween_method(func(v: float) -> void:
		var here := from.lerp(to, v) + Vector3.UP * sin(PI * v) * arc
		p.position = here
		if arrow:
			var ahead := from.lerp(to, minf(v + 0.03, 1.0)) + Vector3.UP * sin(PI * minf(v + 0.03, 1.0)) * arc
			if here.distance_squared_to(ahead) > 0.000001 and absf((ahead - here).normalized().dot(Vector3.UP)) < 0.99:
				p.look_at_from_position(here, ahead, Vector3.UP), 0.0, 1.0, time)
	await t.finished
	if not arrow:
		(p.get_child(1) as CPUParticles3D).emitting = false
	_give(kind, p)

func _make_projectile(arrow: bool) -> Node3D:
	var p := Node3D.new()
	var body := MeshInstance3D.new()
	if arrow:
		body.mesh = _mesh("arrow", func() -> Mesh:
			var box := BoxMesh.new()
			box.size = Vector3(0.05, 0.05, 0.5)
			return box)
	else:
		body.mesh = _mesh("orb", func() -> Mesh:
			var orb := SphereMesh.new()
			orb.radius = 0.2
			orb.height = 0.4
			return orb)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(body)
	if not arrow:
		p.add_child(_trail())
	return p

func _trail() -> CPUParticles3D:
	var tr := CPUParticles3D.new()
	tr.amount = 18
	tr.lifetime = 0.3
	tr.local_coords = false
	tr.direction = Vector3.UP
	tr.spread = 180.0
	tr.initial_velocity_min = 0.1
	tr.initial_velocity_max = 0.5
	tr.gravity = Vector3.ZERO
	tr.scale_amount_min = 0.4
	tr.scale_amount_max = 0.9
	tr.mesh = _mesh("trail_dot", func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = 0.08
		m.height = 0.16
		return m)
	tr.material_override = _glow_material(Color.WHITE, true)
	tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return tr

## One-shot spray of cubes. `big` for crits, kills and area blasts.
func _burst(pos: Vector3, color: Color, big: bool) -> void:
	var kind: StringName = &"burst_big" if big else &"burst_small"
	var p := _take(kind, _make_burst.bind(big, kind)) as CPUParticles3D
	p.color_ramp = _fade_ramp(color)
	p.position = pos
	p.restart()
	p.emitting = true

func _make_burst(big: bool, kind: StringName) -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 24 if big else 12
	p.lifetime = 0.45
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 4.5 if big else 3.2
	p.gravity = Vector3(0.0, -9.0, 0.0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	p.mesh = _mesh("burst_cube", func() -> Mesh:
		var m := BoxMesh.new()
		m.size = Vector3(0.07, 0.07, 0.07)
		return m)
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.finished.connect(_give.bind(kind, p))
	return p

## Diagonal slash streak that grows and fades. Billboarded, so it faces the camera.
func _slash(pos: Vector3, crit: bool) -> void:
	var s := _take(&"slash", _make_slash) as Sprite3D
	s.pixel_size = 0.03 * (1.4 if crit else 1.0)
	s.modulate = Color(1.0, 0.95, 0.7, 1.0)
	s.position = pos
	s.scale = Vector3.ONE * 0.4
	var t := _tween().set_parallel(true)
	t.tween_property(s, "scale", Vector3.ONE * 1.1, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(s, "modulate:a", 0.0, 0.14).set_delay(0.06)
	t.finished.connect(_give.bind(&"slash", s))

func _make_slash() -> Node3D:
	var s := Sprite3D.new()
	s.texture = _get_slash_texture()
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.double_sided = true
	s.no_depth_test = true
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return s

## Expanding flat ring on the ground (shockwave / spell hit).
func _ring(pos: Vector3, color: Color, from_radius: float, to_radius: float, time: float) -> void:
	var mi := _take(&"ring", _make_ring) as MeshInstance3D
	var mat := mi.material_override as StandardMaterial3D
	mat.albedo_color = color
	mi.position = pos + Vector3(0.0, 0.06, 0.0)
	mi.scale = Vector3(from_radius * 2.0, 1.0, from_radius * 2.0)
	var t := _tween().set_parallel(true)
	t.tween_property(mi, "scale", Vector3(to_radius * 2.0, 1.0, to_radius * 2.0), time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(mat, "albedo_color:a", 0.0, time)
	t.finished.connect(_give.bind(&"ring", mi))

func _make_ring() -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh("ring", func() -> Mesh:
		var torus := TorusMesh.new()
		torus.inner_radius = 0.42
		torus.outer_radius = 0.5
		return torus)
	var mat := StandardMaterial3D.new()   # owned: its alpha is faded per ring
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## Rune circle under the caster: grows in and spins until faded by _fade_out_free.
func _magic_circle(origin: Vector3, color: Color, time: float) -> MeshInstance3D:
	var mi := _take(&"circle", _make_circle) as MeshInstance3D
	var mat := mi.material_override as StandardMaterial3D
	mat.albedo_color = Color(color.r, color.g, color.b, 0.0)
	mi.rotation = Vector3.ZERO
	mi.position = origin + Vector3(0.0, 0.04, 0.0)
	mi.scale = Vector3.ONE * 0.3
	var t := _tween().set_parallel(true)
	t.tween_property(mi, "scale", Vector3.ONE, time * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(mi, "rotation:y", PI, time)
	t.tween_property(mat, "albedo_color:a", 0.9, time * 0.3)
	return mi

func _make_circle() -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh("circle", func() -> Mesh:
		var plane := PlaneMesh.new()
		plane.size = Vector2(1.7, 1.7)
		return plane)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = _get_circle_texture()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## Tiles of an area light up while the spell charges. Returns the quads so the caller can clear them.
func _telegraph(cells: Array[Vector2i], color: Color, time: float) -> Array[MeshInstance3D]:
	var quads: Array[MeshInstance3D] = []
	for c in cells:
		var q := _tile_quad(c, Color(color.r, color.g, color.b, 0.0))
		var mat := q.material_override as StandardMaterial3D
		var t := _tween()
		t.tween_property(mat, "albedo_color:a", 0.6, time).set_trans(Tween.TRANS_SINE)
		quads.append(q)
	return quads

func _flash_tile(cell: Vector2i, color: Color, time: float, peak: float = 0.55) -> void:
	if battle == null or not battle.grid.has_tile(cell):
		return
	var q := _tile_quad(cell, Color(color.r, color.g, color.b, 0.0))
	var mat := q.material_override as StandardMaterial3D
	var t := _tween()
	t.tween_property(mat, "albedo_color:a", peak, time * 0.25)
	t.tween_property(mat, "albedo_color:a", 0.0, time * 0.75)
	t.finished.connect(_give.bind(&"quad", q))

func _tile_quad(cell: Vector2i, color: Color) -> MeshInstance3D:
	var q := _take(&"quad", _make_tile_quad) as MeshInstance3D
	(q.material_override as StandardMaterial3D).albedo_color = color
	q.position = stage.cell_top(cell) + Vector3(0.0, TILE_FX_LIFT, 0.0)
	return q

func _make_tile_quad() -> Node3D:
	var mat := StandardMaterial3D.new()   # owned: its alpha is faded per quad
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var q := MeshInstance3D.new()
	q.mesh = _tile_mesh
	q.material_override = mat
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return q

## What a resolved roll shows: {kept, dropped, bonus, edge, tab, target_rolls}. {} when nothing was rolled.
static func roll_face(info: Dictionary) -> Dictionary:
	if info.has("hit"):
		var mode := int(info.get("mode", Rules.Mode.NORMAL))
		return {"kept": int(info["roll"]), "dropped": int(info.get("dropped", -1)), "bonus": int(info["bonus"]), "tab": "AC %d" % int(info["ac"]), "target_rolls": false,
				"edge": 1 if mode == Rules.Mode.ADV else (-1 if mode == Rules.Mode.DIS else 0)}
	if info.has("success"):
		return {"kept": int(info["d20"]), "dropped": -1, "bonus": int(info["total"]) - int(info["d20"]), "tab": "DC %d" % int(info["dc"]), "target_rolls": true,
				"edge": -1 if int(info.get("mode", Rules.Mode.NORMAL)) == Rules.Mode.DIS else 0}
	return {}

## The same before anything is rolled: the modifier and the number to meet. {} when this attack doesn't roll.
func _preview_face(user: Unit, target: Unit, ability: Ability) -> Dictionary:
	if target == user or target.side == user.side or ability.damage_dice == "":
		return {}
	match ability.roll:
		Ability.Roll.ATTACK:
			var mode := Rules.get_roll_mode(user, target, ability, battle.units)
			return {"kept": -1, "dropped": 0 if mode != Rules.Mode.NORMAL else -1, "bonus": Rules.attack_bonus(user, target, ability), "tab": "AC %d" % Rules.armor_class(target),
					"target_rolls": false, "edge": 1 if mode == Rules.Mode.ADV else (-1 if mode == Rules.Mode.DIS else 0)}
		Ability.Roll.SAVE:
			var dis := Rules.save_mode(user, target, ability, battle.units) == Rules.Mode.DIS
			return {"kept": -1, "dropped": 0 if dis else -1, "bonus": target.mod(ability.save_stat) + target.prof, "tab": "DC %d" % Rules.spell_dc(user, ability), "target_rolls": true, "edge": -1 if dis else 0}
	return {}

## The attack preview on the same dice, unrolled: what the player is about to commit to. clear_rolls() or the attack itself takes it away.
## pair = false: leave the profiles to whoever put them up (hovering a target shows only that target's, unlocked). target = null: no one in mind, just the dice.
func show_attack_preview(user: Unit, target: Unit, ability: Ability, pair := true) -> void:
	clear_rolls()
	if not show_rolls:
		return
	if target == null:
		if ability.roll == Ability.Roll.ATTACK and ability.damage_dice != "":
			_add_roll(user, {"kept": -1, "dropped": -1, "bonus": Rules.base_attack_bonus(user, ability), "tab": "AC 0", "target_rolls": false, "edge": 0}, {"dice": true})
			set_process(true)
		return
	var face := _preview_face(user, target, ability)
	if not face.is_empty():
		_lay_out(user, target, face, true, pair)
		set_process(true)

## One rule everywhere: the die and modifier on whoever rolls, the number to meet under an AC or DC tab on the other unit, both the same card. On the outer side of
## their profiles; with no profile up, over their heads. A second target of an area shows the pair over its own head.
func _lay_out(user: Unit, victim: Unit, face: Dictionary, first: bool, pair := true) -> void:
	var roller := victim if face["target_rolls"] else user
	var other := user if face["target_rolls"] else victim
	if first and victim != user:
		if pair and profile_pair.is_valid():
			profile_pair.call(user, victim)
		var heads := _profile(roller).is_empty() or _profile(other).is_empty()
		_add_roll(roller, face, {"dice": true, "over_head": heads})
		_add_roll(other, face, {"meets": true, "over_head": heads})
	else:
		_add_roll(victim, face, {"dice": true, "over_head": true, "beside": -1})
		_add_roll(victim, face, {"meets": true, "over_head": true, "beside": 1})

func _start_rolls(user: Unit, results: Array, _ability: Ability) -> bool:
	clear_rolls()
	if not show_rolls:
		return false
	var first := true
	for r: Dictionary in results:
		var face := roll_face(r["info"])
		if face.is_empty() or not stage.has_unit(r["unit"]):
			continue
		_lay_out(user, r["unit"], face, first)
		first = false
	if _rolls.is_empty():
		return false
	_rolling = true
	_tumble_rolls()
	set_process(true)
	return true

func _add_roll(unit: Unit, face: Dictionary, shows: Dictionary) -> void:
	var card := _roll_card(_rolls.size())
	var dice_up: bool = shows.get("dice", false)
	var meets: bool = shows.get("meets", false)
	var target_words := String(face["tab"]).split(" ")   # "AC 12"
	var tab := card.get_node("Stack/Tab") as PanelContainer
	var tab_label := tab.get_child(0) as Label
	if meets:
		tab.visible = true
		tab_label.text = target_words[0]
		tab_label.add_theme_color_override("font_color", Palette.INK)
	else:
		tab.visible = int(face["edge"]) != 0
		tab_label.text = "ADV" if int(face["edge"]) > 0 else "DIS"   # short, so the tab never widens the dice
		tab_label.add_theme_color_override("font_color", Palette.ACCENT if int(face["edge"]) > 0 else Palette.HP_RED)
	var dice: Array = [card.get_node("Stack/Body/Rows/Die0"), card.get_node("Stack/Body/Rows/Die1")]
	dice[1].visible = int(face["dropped"]) >= 0 and not meets
	dice[0].modulate = Color.WHITE   # a card from the pool may still be tinted by the last natural 20 or 1
	dice[1].modulate = Color.WHITE
	(dice[0].get_child(0) as Label).text = target_words[1] if meets else "?"
	(dice[1].get_child(0) as Label).text = "?"
	card.get_node("Side").visible = not meets
	(card.get_node("Side/Bonus/Text") as Label).text = "%+d" % int(face["bonus"])
	(card.get_node("Side/Spacer") as Control).custom_minimum_size.y = (ROLL_TAB_H if tab.visible else 0.0) + ROLL_BONUS_DROP
	card.visible = true
	card.modulate.a = 0.0   # first placed by _process, next frame
	_rolls.append({"card": card, "dice": dice if dice_up else [], "face": face, "unit": unit, "shows": shows, "at": stage.unit_chest(unit) + Vector3.UP * ROLL_LIFT})

func _profile(unit: Unit) -> Dictionary:
	return profile_of.call(unit) if profile_of.is_valid() else {}

func _tumble_rolls() -> void:
	while _rolling:
		for e: Dictionary in _rolls:
			for die: Control in e["dice"]:
				(die.get_child(0) as Label).text = str(randi_range(1, 20))   # the global generator: the fight's own rng has already decided
		await _wait(ROLL_STEP)

## The kept die stands on top, the other greys out. The modifier beside it never moved.
func _land_rolls() -> void:
	_rolling = false
	for e: Dictionary in _rolls:
		if (e["dice"] as Array).is_empty():
			continue
		var face: Dictionary = e["face"]
		(e["dice"][0].get_child(0) as Label).text = str(int(face["kept"]))
		(e["dice"][1].get_child(0) as Label).text = str(int(face["dropped"]))
		e["dice"][1].modulate.a = 0.35
		_slam_die(e["dice"][0] as Control, int(face["kept"]))
		sound_cue.emit(&"dice_land")

## The kept die lands hard. A natural 20 turns gold and a natural 1 red: the ink stays dark and only the white takes the tint.
func _slam_die(die: Control, kept: int) -> void:
	die.modulate = DIE_NAT_20 if kept == 20 else (DIE_NAT_1 if kept == 1 else Color.WHITE)
	die.offset_transform_enabled = true
	die.offset_transform_scale = Vector2.ONE * DIE_SLAM_FROM
	die.offset_transform_rotation = deg_to_rad(DIE_SLAM_TURN)
	var t := die.create_tween()
	t.set_ignore_time_scale(true)
	t.tween_property(die, "offset_transform_scale", Vector2.ONE * DIE_SLAM_SQUASH, DIE_SLAM_TIME).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(die, "offset_transform_rotation", 0.0, DIE_SLAM_TIME)
	t.tween_property(die, "offset_transform_scale", Vector2.ONE, DIE_SETTLE_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func clear_rolls() -> void:
	_rolling = false
	for card in _roll_cards:
		card.visible = false
	_rolls = []
	set_process(false)

## A card stands on its profile's outer side when the screen has room for it there. Otherwise it stands on top.
static func roll_fits_beside(rect: Rect2, card_w: float, outer_is_left: bool, view_w: float) -> bool:
	if outer_is_left:
		return rect.position.x - card_w - ROLL_GAP >= ROLL_GAP
	return rect.end.x + card_w + ROLL_GAP * 2.0 <= view_w

## Each card stands on the outer side of its unit's profile, on top of it, or over the unit's head, while the camera and the panels move.
func _process(_delta: float) -> void:
	var view := get_viewport().get_visible_rect().size
	var scale_to_ui := view / stage.camera.get_viewport().get_visible_rect().size
	for e: Dictionary in _rolls:
		var card := e["card"] as Control
		card.reset_size()
		var at := stage.camera.unproject_position(e["at"]) * scale_to_ui - Vector2(card.size.x * 0.5, card.size.y)
		var profile := _profile(e["unit"]) if not e["shows"].get("over_head", false) else {}
		if not profile.is_empty():
			var rect: Rect2 = profile["rect"]
			var on_left: bool = profile["left"]
			_set_bonus_side(card, on_left)
			if roll_fits_beside(rect, card.size.x, on_left, view.x):
				at = Vector2(rect.position.x - card.size.x - ROLL_GAP if on_left else rect.end.x + ROLL_GAP, rect.position.y + ROLL_PANEL_TOP - (ROLL_TAB_H if card.get_node("Stack/Tab").visible else 0.0))
			else:
				at = Vector2(rect.position.x if on_left else rect.end.x - card.size.x, rect.position.y - card.size.y - ROLL_GAP)
		else:
			var beside := int(e["shows"].get("beside", 0))
			_set_bonus_side(card, beside < 0)
			at.x += beside * (card.size.x * 0.5 + ROLL_GAP)
		if not profile.is_empty():   # never over the words of the attack preview
			var avoid: Rect2 = profile.get("avoid", Rect2())
			if avoid.has_area() and Rect2(at, card.size).intersects(avoid):
				at.y = avoid.position.y - card.size.y - ROLL_GAP
		card.position = at.clamp(Vector2(ROLL_GAP, ROLL_GAP), view - card.size - Vector2(ROLL_GAP, ROLL_GAP)).round()
		card.modulate.a = 1.0

## Cards are kept and reused: the framed dice, a tab on top for Advantage or the AC / DC word, and a tab on the outer side for the modifier, so the frame is one size for both units.
func _roll_card(index: int) -> HBoxContainer:
	while _roll_cards.size() <= index:
		var card := HBoxContainer.new()
		card.theme = load("res://ui/theme/tactics_theme.tres")
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_theme_constant_override("separation", -HudStyle.FRAME_PX)
		card.visible = false
		_toast_panel.get_parent().add_child(card)
		var side := VBoxContainer.new()
		side.name = "Side"
		side.add_theme_constant_override("separation", 0)
		card.add_child(side)
		var spacer := Control.new()
		spacer.name = "Spacer"
		side.add_child(spacer)
		var bonus := PanelContainer.new()
		bonus.name = "Bonus"
		bonus.custom_minimum_size.y = ROLL_DIE_SIZE
		var bonus_label := Label.new()
		bonus_label.name = "Text"
		bonus_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bonus_label.add_theme_font_size_override("font_size", ROLL_NUMBER_FONT)
		bonus.add_child(bonus_label)
		side.add_child(bonus)
		var stack := VBoxContainer.new()
		stack.name = "Stack"
		stack.add_theme_constant_override("separation", -HudStyle.FRAME_PX)
		card.add_child(stack)
		var tab := PanelContainer.new()
		tab.name = "Tab"
		tab.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tab.add_theme_stylebox_override("panel", HudStyle.tab(10.0, 6.0, 8.0))
		tab.add_child(_roll_line("Text"))
		stack.add_child(tab)
		var body := PanelContainer.new()
		body.name = "Body"
		body.add_theme_stylebox_override("panel", HudStyle.frame(10.0, 8.0))
		stack.add_child(body)
		var rows := VBoxContainer.new()
		rows.name = "Rows"
		rows.add_theme_constant_override("separation", 6)
		body.add_child(rows)
		for i in 2:
			rows.add_child(_roll_die("Die%d" % i))
		_roll_cards.append(card)
	return _roll_cards[index]

func _roll_line(line_name: String) -> Label:
	var l := Label.new()
	l.name = line_name
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

## A square with a number on it: a die, not a figure in a sentence.
func _roll_die(die_name: String) -> PanelContainer:
	var die := PanelContainer.new()
	die.name = die_name
	die.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.PANEL
	box.border_color = Palette.INK
	box.set_border_width_all(2)
	die.add_theme_stylebox_override("panel", box)
	die.custom_minimum_size = Vector2(ROLL_DIE_SIZE, ROLL_DIE_SIZE)
	var number := Label.new()
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", ROLL_NUMBER_FONT)
	die.add_child(number)
	return die

## The modifier's tab goes on the side away from the profile, so the frames touch the profiles the same way.
func _set_bonus_side(card: HBoxContainer, on_left: bool) -> void:
	var side := card.get_node("Side")
	if side.get_index() != (0 if on_left else 1):
		card.move_child(side, 0 if on_left else 1)
	card.get_node("Side/Bonus").add_theme_stylebox_override("panel", HudStyle.side_tab(on_left, 10.0, 4.0))

## Floating number / word that pops, rises and fades. `desc`: {"text", "color", "size"}.
func _float_text(pos: Vector3, desc: Dictionary) -> void:
	var l := _take(&"text", _make_float_text) as Label3D
	l.text = str(desc["text"])
	l.pixel_size = 0.0085 * float(desc["size"])
	l.modulate = desc["color"]
	l.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	l.position = pos + Vector3(randf_range(-0.12, 0.12), 0.35, 0.0)
	var t := _tween().set_parallel(true)
	t.set_ignore_time_scale(true)   # the stamp lands during the hit-stop, not after it
	if STAMP_KINDS.has(desc.get("kind", "")):
		# Damage is stamped on: it slams down from large, holds a moment to be read, then rises.
		l.scale = Vector3.ONE * (STAMP_CRIT_FROM if desc["kind"] == "crit" else STAMP_FROM)
		t.tween_property(l, "scale", Vector3.ONE * STAMP_SQUASH, STAMP_TIME).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
		t.tween_property(l, "scale", Vector3.ONE, STAMP_SETTLE).set_delay(STAMP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(l, "position:y", l.position.y + 0.6, 0.5).set_delay(STAMP_HOLD).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(l, "modulate:a", 0.0, 0.25).set_delay(STAMP_HOLD + 0.3)
		t.tween_property(l, "outline_modulate:a", 0.0, 0.25).set_delay(STAMP_HOLD + 0.3)
	else:
		l.scale = Vector3.ONE * 0.4
		if desc.get("typed", false):   # a status word: it spells itself out, as the text box does
			var word := str(desc["text"])
			l.text = ""
			t.tween_method(func(n: int) -> void: l.text = word.left(n), 0, word.length(), WORD_TYPE_TIME)
		t.tween_property(l, "position:y", l.position.y + 0.9, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(l, "scale", Vector3.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(l, "modulate:a", 0.0, 0.25).set_delay(0.55)
		t.tween_property(l, "outline_modulate:a", 0.0, 0.25).set_delay(0.55)
	t.finished.connect(_give.bind(&"text", l))

func _make_float_text() -> Node3D:
	var l := Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 64
	l.outline_size = 16
	l.render_priority = 10
	l.outline_render_priority = 9
	return l

## Tremor, in the same look as every other spell (Battle.tremor_props, Battle.tremor_landed): a pending object (a boulder, a
## cairn, a rolling disc or slab, a rock about to fall, a diver's exit) is a rune circle on its tile in earth colour, as a
## charging spell's caster gets one; a hit lands as the tiles flashing, debris and a shockwave ring, like a spell's impact.
const TREMOR_COLOR := Color(0.85, 0.55, 0.25)
var _tremor_circles: Array[MeshInstance3D] = []
var _tremor_shown: Array = []

var _boulders := {}   # boulder id -> its orb

func show_tremor(props: Array) -> void:
	if stage == null or props == _tremor_shown:
		return
	_tremor_shown = props.duplicate(true)
	for mi: MeshInstance3D in _tremor_circles:
		_fade_out_free(mi, 0.15, &"circle")
	_tremor_circles.clear()
	var rolling := {}
	for p: Dictionary in props:
		if p["kind"] == &"boulder":   # a boulder is an orb, like a spell's, rolling from tile to tile
			rolling[p["id"]] = true
			_roll_boulder(p["id"], p["cell"])
			continue
		_tremor_circles.append(_magic_circle(stage.cell_top(p["cell"]), TREMOR_COLOR, 0.5))
	for id: int in _boulders.keys():
		if not rolling.has(id):   # it burst (tremor_hit shows the blast)
			_give(&"orb", _boulders[id])
			_boulders.erase(id)

func _roll_boulder(id: int, cell: Vector2i) -> void:
	var to := stage.cell_top(cell) + Vector3(0.0, 0.25, 0.0)
	if not _boulders.has(id):
		var p := _take(&"orb", _make_projectile.bind(false))
		var body: MeshInstance3D = p.get_child(0)
		body.material_override = _glow_material(TREMOR_COLOR, false)
		body.scale = Vector3.ONE * 1.6   # a boulder, bigger than a spell's orb
		var trail: CPUParticles3D = p.get_child(1)
		trail.color_ramp = _fade_ramp(TREMOR_COLOR)
		trail.restart()
		trail.emitting = true
		p.position = to
		_boulders[id] = p
		return
	var orb: Node3D = _boulders[id]
	_tween().tween_property(orb, "position", to, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

## Pull / Push Wall: the broken stone flies like a spell's orb and bursts where it stops.
func tremor_shot(from: Vector2i, to: Vector2i) -> void:
	if stage == null:
		return
	await _fly(stage.cell_top(from) + Vector3(0.0, 0.4, 0.0), stage.cell_top(to) + Vector3(0.0, 0.4, 0.0), 0.3, 0.15, TREMOR_COLOR, false)
	_burst(stage.cell_top(to) + Vector3(0.0, 0.3, 0.0), TREMOR_COLOR, true)

func tremor_hit(cells: Array) -> void:
	if stage == null or battle == null or cells.is_empty():
		return
	var sum := Vector2.ZERO
	var far := 0.0
	for c: Vector2i in cells:
		sum += Vector2(c)
		_flash_tile(c, TREMOR_COLOR, 0.5, 0.7)
	var mid := sum / cells.size()
	for c: Vector2i in cells:
		far = maxf(far, Vector2(c).distance_to(mid))
	var center := Vector2i(roundi(mid.x), roundi(mid.y))
	if battle.grid.has_tile(center):
		_ring(stage.cell_top(center), TREMOR_COLOR, 0.3, maxf(far + 0.5, 0.8), 0.4)
	for i in mini(cells.size(), 8):   # debris from a few of the tiles
		var c: Vector2i = cells[i * cells.size() / mini(cells.size(), 8)]
		if battle.grid.has_tile(c):
			_burst(stage.cell_top(c) + Vector3(0.0, 0.15, 0.0), TREMOR_COLOR, cells.size() <= 2)

## Fades `node` out, then returns it to the pool under `kind` (&"circle" or &"quad").
func _fade_out_free(node: MeshInstance3D, time: float, kind: StringName) -> void:
	if not is_instance_valid(node):
		return
	var mat := node.material_override as StandardMaterial3D
	var t := _tween()
	t.tween_property(mat, "albedo_color:a", 0.0, time)
	t.finished.connect(_give.bind(kind, node))

## Shared, never modified after creation (effects that fade their own colour own a material instead).
func _glow_material(color: Color, vertex_color: bool) -> StandardMaterial3D:
	var key := "%s|%s" % [color.to_html(true), vertex_color]
	if _glow_mats.has(key):
		return _glow_mats[key]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.vertex_color_use_as_albedo = vertex_color
	if vertex_color:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glow_mats[key] = mat
	return mat

func _fade_ramp(color: Color) -> Gradient:
	if _ramps.has(color):
		return _ramps[color]
	var g := Gradient.new()
	g.set_color(0, color)
	g.set_color(1, Color(color.r, color.g, color.b, 0.0))
	_ramps[color] = g
	return g

func _get_slash_texture() -> ImageTexture:
	if _slash_tex != null:
		return _slash_tex
	var n := 48
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in n:
		for y in n:
			# Streak along x + y = n, tapered at both ends.
			var along := (float(x) - 6.0) / 36.0
			if along < 0.0 or along > 1.0:
				continue
			var d := absf(float(x + y) - float(n)) * 0.7071
			var half_width := 2.6 * sin(PI * along)
			var a := clampf(1.0 - d / maxf(half_width, 0.01), 0.0, 1.0)
			if a > 0.0:
				img.set_pixel(x, y, Color(1, 1, 1, a))
	_slash_tex = ImageTexture.create_from_image(img)
	return _slash_tex

func _get_circle_texture() -> ImageTexture:
	if _circle_tex != null:
		return _circle_tex
	var n := 64
	var c := (n - 1) * 0.5
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in n:
		for y in n:
			var v := Vector2(x - c, y - c)
			var r := v.length() / c
			var on := (r > 0.9 and r < 0.97) or (r > 0.58 and r < 0.64)
			# Eight rune ticks between the rings.
			var ang := fposmod(v.angle(), TAU / 8.0)
			if r > 0.64 and r < 0.9 and (ang < 0.06 or ang > TAU / 8.0 - 0.06):
				on = true
			if on:
				img.set_pixel(x, y, Color.WHITE)
	_circle_tex = ImageTexture.create_from_image(img)
	return _circle_tex

# =============================================================================
# Toast (ability name at the top of the screen)
# =============================================================================

## Moves the toast and the dice off their own layer and into `holder`, so the game's windows can draw over them. A z_index can't
## cross CanvasLayers, so on the director's own layer 2 they would sit on top of every window in the UI's layer 1.
func use_overlay(holder: Control) -> void:
	var own_layer := _toast_panel.get_parent()
	_toast_panel.reparent(holder, false)
	for card in _roll_cards:
		card.reparent(holder, false)
	own_layer.queue_free()
	_overlay_moved = true

## Whatever use_overlay() moved away isn't a child any more, so it has to be freed by hand.
func _free_moved_overlay() -> void:
	if not _overlay_moved:
		return
	if is_instance_valid(_toast_panel):
		_toast_panel.queue_free()
	for card in _roll_cards:
		if is_instance_valid(card):
			card.queue_free()

func _build_toast() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CombatToastLayer"
	layer.layer = 2
	add_child(layer)
	_toast_panel = PanelContainer.new()
	_toast_panel.theme = load("res://ui/theme/tactics_theme.tres")
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.modulate.a = 0.0
	_toast_panel.add_theme_stylebox_override("panel", HudStyle.frame(16.0, 6.0))
	layer.add_child(_toast_panel)
	_toast_label = Label.new()
	_toast_label.add_theme_font_size_override("font_size", ROLL_NUMBER_FONT)
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_child(_toast_label)
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast_panel.offset_top = 150.0

func _show_toast(text: String) -> void:
	if not show_toast:
		return
	_toast_label.text = text
	_toast_panel.reset_size()
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_top = 150.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = _tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, TOAST_FADE)

func _hide_toast() -> void:
	if _toast_panel == null or _toast_panel.modulate.a <= 0.0:
		return
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = _tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, TOAST_FADE)

# =============================================================================
# Time: speed, waits, hit-stop
# =============================================================================

func _spd() -> float:
	var s := maxf(speed, 0.05)
	if Input.is_key_pressed(KEY_SPACE):
		s *= fast_forward_mult
	return s

func _tween() -> Tween:
	var t := create_tween()
	t.set_speed_scale(_spd())
	return t

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds / _spd()).timeout

## Freezes (or crawls) the whole game for `real_seconds` of wall-clock time. Stackable.
func _hit_stop(real_seconds: float, time_scale: float) -> void:
	if not hit_stop_enabled or real_seconds <= 0.0:
		return
	_stop_count += 1
	Engine.time_scale = minf(Engine.time_scale, time_scale)
	await get_tree().create_timer(real_seconds / _spd(), true, false, true).timeout
	_stop_count -= 1
	if _stop_count <= 0:
		_stop_count = 0
		Engine.time_scale = 1.0

# =============================================================================
# Small geometry helpers
# =============================================================================

func _flat_dir(a: Vector3, b: Vector3) -> Vector3:
	var d := b - a
	d.y = 0.0
	return d.normalized() if d.length() > 0.001 else Vector3.ZERO

func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(b.x - a.x, b.z - a.z).length()

func _side_of(a: Vector3, b: Vector3) -> Vector3:
	var side := _flat_dir(a, b).cross(Vector3.UP)
	return side if side.length() > 0.01 else Vector3.RIGHT

func _area_cells(center: Vector2i, radius: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in battle.grid.heights.keys():
		if Grid.distance(c, center) <= radius:
			out.append(c)
	return out
