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
const SpellGeo = preload("res://scripts/spells/spell_geometry.gd")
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
## What an attack (or a status, a fizzle) did to `unit`, for the HUD's bottom panel (option D, owner 2026-11-19): nothing
## floats over the sprites any more. kind: hit, crit, miss, resist, save_fail, heal, tick, fizzle, status (extra = the word).
signal result_shown(unit, kind: String, amount: int, roll: int, extra: String)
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
## The kept die landing: real seconds.
const DIE_SLAM_FROM := 1.7
const DIE_SLAM_TURN := -6.0
const DIE_SLAM_SQUASH := 0.92
const DIE_SLAM_TIME := 0.09
const DIE_SETTLE_TIME := 0.1
const DIE_NAT_20 := Color(1.0, 0.82, 0.25)
const DIE_NAT_1 := Color(1.0, 0.55, 0.5)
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
## True from a skill's use (Battle.ability_used) to the end of that frame: the rules move units (a step, a dart, a swap)
## before action_executed makes the director busy, and the view must hold those steps for the skill's own animation too
## (owner, 2026-11-20: Sidestep, Pivot Throw, Barbed Tether snapped before they played). Cleared next frame, so a cast that
## never presents can't leave steps held.
var casting := false
var _tw_before: Array = []   # Overgrowth: your brambles as they stood before the rules spread them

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
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null and not tree.node_added.is_connected(_on_node_added):
		tree.node_added.connect(_on_node_added)
	battle.fire_burst.connect(fire_hit)
	battle.object_struck.connect(object_strike)
	_tile_mesh = PlaneMesh.new()
	_tile_mesh.size = Vector2(Stage3D.HIGHLIGHT_SIZE, Stage3D.HIGHLIGHT_SIZE)
	_build_toast()
	battle.action_executed.connect(_on_action_executed)
	battle.cast_cancelled.connect(_on_cast_cancelled)
	battle.ability_used.connect(func(u: Unit, a: Ability, _c: Vector2i) -> void:
		casting = true
		if a.get("verdant") == &"overgrowth":   # the brambles before they spread: the new tiles are the ones the roots reach
			_tw_before = battle.own_brambles(u).duplicate()
		(func() -> void: casting = false).call_deferred())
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

## The colour a skill casts and lands in: its school's for the schools that have one (Tremor's earth, the Tidecaller's water,
## the Frostbinder's ice), else ability_color.
static func school_color(a: Ability) -> Color:
	if a == null:
		return TREMOR_COLOR
	if a.get("fracture_physical") == true:
		return TREMOR_COLOR
	match a.get("archetype"):
		&"tidecaller":
			return WATER_COLOR
		&"frostbinder":
			return FROST_COLOR
		&"firebrand", &"pyromancer":
			return FIRE_COLOR
	return ability_color(a)

## The colour a pending object or a ground hit shows in: the school's, earth when the skill has no school colour of its own.
static func ground_color(a: Ability) -> Color:
	if a != null and a.get("archetype") in [&"thornweaver", &"mender"]:
		return TW_MOSS   # a seed's or bloom's mark in moss: the plain pale ring sat on the board for turns (V2)
	var c := school_color(a)
	return c if a != null and (c == WATER_COLOR or c == FROST_COLOR or c == FIRE_COLOR) else TREMOR_COLOR

static func ability_color(a: Ability) -> Color:
	if not is_magic(a):
		return COLOR_WEAPON
	return SPELL_COLORS[absi(a.display_name.hash()) % SPELL_COLORS.size()]

## True when the victim actually took damage (decides hit-stop, shake, knockback vs. dodge).
static func landed(result: Dictionary) -> bool:
	return int(result["amount"]) > 0

## The roll hit (even for 0 damage, as Drive Back's): a shot at it flies true, not wide.
static func _shot_hit(result: Dictionary) -> bool:
	var info: Dictionary = result.get("info", {})
	return bool(info["hit"]) if info.has("hit") else landed(result)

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
	if ability.get("scatter") == true and not results.is_empty() and stage.has_unit(user):
		# Scatter Kick: the rules already stepped you into the tile the enemy left; you stay drawn where you stood until the
		# kick lands (_stage_skirmisher), or the cast's settle would pop you onto the enemy before anything plays
		var kicked: Unit = results[0]["unit"]
		var d := Grid.offset(kicked.cell, user.cell)
		if absi(d.x) + absi(d.y) == 1:
			var was := user.cell - d
			stage.hold_rest(user, was, battle.grid.height_at(was))
	if ability.get("skill_id") in [&"light_step", &"fire_slide"] and not battle.duel_trail.is_empty() and stage.has_unit(user):
		# A Cinder teleport: the rules already moved you, and the view started your hop before the cast began. Back on your
		# old tile, held there, until the ember dissolve sets you down (owner, 2026-11-20: unit and orb stood on one tile)
		var was: Vector2i = battle.duel_trail.get("origin", user.cell)
		var h := battle.grid.height_at(was)
		stage.stop_hops(user)
		stage.hold_rest(user, was, h)
		stage.holder_of(user).position = Stage3D.cell_to_world(was, h)
	if ability.get("skill_id") in [&"pounce", &"guardian_leap"] and battle.leap_from.x != -999 and battle.leap_from != user.cell and stage.has_unit(user):
		# Pounce, Guardian Leap: drawn on the take-off tile until the leap carries you over (owner, 2026-11-20: "it just teleports")
		var from_cell: Vector2i = battle.leap_from
		var fh := battle.grid.height_at(from_cell)
		stage.stop_hops(user)
		stage.hold_rest(user, from_cell, fh)
		stage.holder_of(user).position = Stage3D.cell_to_world(from_cell, fh)
	battle.leap_from = Vector2i(-999, -999)
	if not battle.pivot_swap.is_empty():
		# Pivot Throw: both drawn on their old tiles until the shadows have wheeled round; then the swap plays (_pivot_play)
		for pair: Array in [[battle.pivot_swap["user"], battle.pivot_swap["user_from"]], [battle.pivot_swap["foe"], battle.pivot_swap["foe_from"]]]:
			var u: Unit = pair[0]
			var c: Vector2i = pair[1]
			if stage.has_unit(u):
				stage.stop_hops(u)
				stage.hold_rest(u, c, battle.grid.height_at(c))
				stage.holder_of(u).position = Stage3D.cell_to_world(c, battle.grid.height_at(c))
		_pivot_pending = battle.pivot_swap.duplicate()
		battle.pivot_swap = {}
	if ability.get("verdant") == &"drift":
		_mend_drift = battle.own_grove(user).duplicate()   # Grove Drift: where the Grove stood; the rules move it right after this
	if ability.get("verdant") in [&"mass_sprout", &"sprout"]:
		_tw_seeds = []   # where the Seeds were: the rules use them up right after this
		for o: Dictionary in battle.seeds_of(user):
			_tw_seeds.append(o["cell"])
	if _orb_strike(ability) or ability.get("skill_id") == &"light_step":
		_orb_hold += 1   # the orb stays where it was until its own hit plays (_stage_orb), or Light Step swaps it (_ember_dissolve)
	var ev := {"type": "action", "user": user, "ability": ability, "cell": cell, "results": results, "tag": tag}
	var stopped := battle.blocked_shot(user, ability, cell)
	if results.is_empty() and stopped != Battle.NO_STOP:
		ev["blocked"] = stopped
		battle.log_message.emit("%s's %s hits what is in the way" % [user.unit_name, ability.display_name])
	if ability.get("storm_mod") not in [null, &""]:
		_storm_hold += 1   # the storm keeps its old form until this cast reaches it (_stage_wind), then is remade
	if ability.get("skill_id") in [&"thunder_orb", &"rolling_thunder"]:
		_thunder_hold += 1   # its ball appears when the cast reaches it, not the moment the rules place it
	if ability.get("archetype") == &"windwalker" and ability.get("wind") in [&"nudge", &"haul"]:
		ev["moved"] = battle.unit_at(cell)   # read now: the rules move it right after this signal
	if ability.get("archetype") == &"tidecaller":
		_note_tide_cast(ev)
	elif ability.get("archetype") == &"frostbinder":
		_frost_casts[ability.get_instance_id()] = {"user": user, "aim": cell}
		if not results.is_empty():
			_shard_misses(user, ability, cell)
		if ability.get("frost_kind") in ICE_PROP_KINDS:
			_ice_hold += 1   # its hanging ice forms when the cast shows it (_stage_frost), not the moment the rules hang it
	if ability.get("duel") in [&"aura_orb", &"nova_orb", &"twin"]:
		_spawn_hold += 1   # the new orb waits for its conjuring (_stage_conjure)
		ev["conjure"] = AURA_ORB_COLOR if ability.get("duel") == &"aura_orb" else NOVA_ORB_COLOR
	if ability.get("duel") != null and ability.get("duel") in DUEL_SPRAYS:   # its shape now, while the orbs still stand where it was cast from
		var sh: Dictionary = battle.duel_shape(user, ability, cell)
		if not sh.is_empty():
			ev["flames"] = {"origin": sh["origin"], "cells": sh["cells"], "sweet": battle.aim_sweet(user, ability, cell),
					"style": &"ring" if ability.get("duel") == &"ring" else &"spray", "duel": ability.get("duel")}
	elif not battle.duel_trail.is_empty():   # Pyre Rush, Light Step, Flare Hop, Fire Slide: fire where you go, no cast
		ev["flames"] = battle.duel_trail.duplicate()
		ev["flames"]["style"] = &"trail"
		ev["flames"]["trail"] = true
		ev["flames"]["skill_id"] = ability.get("skill_id")
		if ability.get("archetype") == &"firebrand":
			ev["flames"]["duel"] = ability.get("duel")
	elif ability.get("archetype") == &"pyromancer":   # every Pyromancer skill plays as fire over its real shape
		ev["flames"] = _pyro_flames(user, ability, cell)
		ev["flames"]["ability"] = ability   # each in its own look (_pyro_stage)
	elif ability.get("archetype") == &"firebrand" and not results.is_empty() and not _orb_strike(ability) and cell != user.cell:
		ev["flames"] = {"origin": user.cell, "cells": SpellGeo.line(user.cell, cell).filter(func(c: Vector2i) -> bool: return c != user.cell), "style": &"jet", "bolt": ability}   # Cauterize, Kindle: a bolt of fire to the target
	_enqueue(ev)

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
	if stage == null:
		_apply_instant(results)
		return
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if _coming.has(u.cell):   # its water, ice or fire is still on the way: the number lands when it does
			_land_when_reached(r)
		else:
			_land_row(r)

## Effects on their way to a tile (a shard in flight, a wave sweeping a row, a Strike rolling): the hit's number and HP wait
## for it, so they land together (owner, 2026-11-16: "the attacks just don't look in sync"). Battle applies the damage at once.
var _coming := {}   # cell -> true while an effect is still on its way to it
## Landings still playing (water swelling over a row, fire rolling, a shard in flight): the ground they leave (water, fire, ice)
## is drawn only once they are done (BattleView._on_ground_changed), not the moment the rules lay it.
var effects_running := 0
const COMING_CAP_MS := 2500   # nothing waits longer than this, whatever goes wrong

func _mark_coming(cells: Array) -> void:
	for c: Vector2i in cells:
		_coming[c] = true

func _reach(c: Vector2i) -> void:
	_coming.erase(c)

func _reach_all(cells: Array) -> void:
	for c: Vector2i in cells:
		_coming.erase(c)

func _land_when_reached(r: Dictionary) -> void:
	var u: Unit = r["unit"]
	var start := Time.get_ticks_msec()
	while _coming.has(u.cell) and Time.get_ticks_msec() - start < COMING_CAP_MS and is_inside_tree():
		await get_tree().process_frame
	_land_row(r)

func _land_row(r: Dictionary) -> void:
	_apply_instant([r])
	var u: Unit = r["unit"]
	if stage != null and stage.has_unit(u) and int(r["amount"]) > 0:
		result_shown.emit(u, "tick", int(r["amount"]), 0, "")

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
	var color := school_color(ability)   # Tremor casts in earth colour, the Tidecaller in water, the Frostbinder in ice
	var earthy: bool = ability.get("archetype") != null and ability.get("archetype") in EARTH_ARCHETYPES
	if earthy:
		color = TREMOR_COLOR   # the Earthshaper and Quakebreaker always in earth, their hits too
	var thunder: bool = ability.get("archetype") == &"thunderer"
	if thunder:
		color = BOLT_VIOLET   # the Thunderer always in lightning, its hits too
	var windy: bool = ability.get("archetype") == &"windwalker"
	if windy:
		color = WIND   # the Windwalker always in wind
	var vanguard: bool = ability.get("archetype") == &"vanguard"
	if vanguard:
		color = ECHO_COLOR   # the Vanguard's conjured weapons, their hits too
	var thornweaver: bool = ability.get("archetype") == &"thornweaver"
	if thornweaver:
		color = TW_MOSS   # the Thornweaver: bark and moss (owner, 2026-11-17)
	var mender: bool = ability.get("archetype") == &"mender"
	if mender:
		color = MEND_LEAF   # the Mender: leaf, blossom, moss and dew (owner, 2026-11-17)
	var pathfinder: bool = ability.get("archetype") == &"pathfinder"
	if pathfinder:
		color = PATH   # the Pathfinder: forest green and ochre, the Ranger line's colours (owner, 2026-11-17)
	var deadeye: bool = ability.get("archetype") == &"deadeye"
	if deadeye:
		color = DEAD   # the Deadeye: hunter's olive and brass (owner, 2026-11-17)
	var skirmisher: bool = ability.get("archetype") == &"skirmisher"
	if skirmisher:
		color = SKIRM   # the Skirmisher: wind-teal speed (owner, 2026-11-17)
	var assassin: bool = ability.get("archetype") == &"assassin"
	if assassin:
		color = NIGHTSHADE   # the Assassin: nightshade on charcoal smoke (owner, 2026-11-16)
	var sentinel: bool = ability.get("archetype") == &"sentinel"
	if sentinel:
		color = STEEL   # the Sentinel conjures in steel, the armour's grey (owner, 2026-11-16)
	# A skill's cubes shed motes and dissolve, a basic attack's do not (owner, 2026-11-17: skills should look like skills)
	_ghosting = ability.get("archetype") not in [null, &""]
	for u in _participants(user, results):
		stage.settle_unit(u)

	var origin := stage.unit_rest(user)
	var center := stage.cell_top(cell)
	var primary := _primary_chest(results, center)
	var ctx := {
		"kind": kind, "color": color, "user": user, "ability": ability,
		"origin": origin, "center": center, "center_cell": cell,
	}

	var toast := toast_text(tag, ability)
	if toast != "":
		_show_toast(toast)
	_focus_camera(origin, center, kind)
	var rolling := _start_rolls(user, results, ability)
	await _wait(CAMERA_SETTLE_WAIT + (ROLL_LEAD if rolling else 0.0))
	stage.face_toward(user, center)

	var dir := _flat_dir(origin, center)
	sound_cue.emit(windup_cue(ability, sound_weapon(user, ability)))
	# A cast that hits nobody now (ground, a wall, a tick sequence, a boulder, a tunnel), or one that rises from the caster's
	# water rather than leaving its hand (Water Tentacle): the rune circle, its tiles lighting up, a ring on the aim.
	var from_water: bool = ability.get("tentacle") != null and int(ability.get("tentacle")) > 0
	if ev.has("blocked"):   # something stands in the way: the shot flies into it
		await _stage_blocked(user, ev["blocked"], ability, color)
	elif ability.get("skill_id") in [&"flame_veil", &"decoy_orb"]:   # a veil of fire round you, or round the orb that takes the hit (fault K)
		await _stage_veil(user, origin, cell, ability)
		kind = -1
	elif ev.has("conjure"):   # an orb is conjured: fire gathers on its tile, then it rises
		await _stage_conjure(user, origin, cell, ev["conjure"])
		kind = -1
	elif ev.has("flames"):   # a Firebrand spray: fire rolls out over its shape, no projectile
		await _stage_flames(user, origin, ev["flames"], color)
		kind = -1
	elif _orb_strike(ability):   # Orb Throw, Orb Recall: the orb is the hit, nothing leaves the caster's hand
		await _stage_orb(cell)
		kind = -1
	elif results.is_empty() and color == FIRE_COLOR:   # a Firebrand cast whose hits land later: fire, not Tremor's telegraph
		await _stage_fire_cast(user, origin, color)
		kind = -1
	elif vanguard:
		_echo_palette(false)
		await _stage_vanguard(user, origin, center, cell, ability, results)   # a conjured echo of a weapon strikes with it
		kind = -1
	elif thornweaver:
		await _stage_thornweaver(user, origin, center, cell, ability, results)   # vines, roots, brambles, pods, spores and sap
		origin = stage.unit_rest(user)   # Burrow Step moved it
		kind = -1
	elif mender:
		await _stage_mender(user, origin, center, cell, ability, results)   # blossoms, petals, leaves and dew
		origin = stage.unit_rest(user)   # Leaf Leap moved it
		kind = -1
	elif pathfinder:
		await _stage_pathfinder(user, origin, center, cell, ability, results, tag)   # footprints, posts, ropes, a boomerang
		origin = stage.unit_rest(user)   # Escape Route and Overtake ran it to a new tile
		kind = -1
	elif deadeye:
		await _stage_deadeye(user, origin, center, cell, ability, results, tag)   # a bow of cubes, voxel arrows, sightlines
		origin = stage.unit_rest(user)   # Sidestep moved it
		kind = -1
	elif skirmisher:
		await _stage_skirmisher(user, origin, center, cell, ability, results)   # teal streaks, a whirling blade, dust
		origin = stage.unit_rest(user)   # Scatter Kick hopped it into the tile it kicked from
		kind = -1
	elif assassin:
		await _stage_assassin(user, origin, center, cell, ability, results)   # smoke to vanish in, a dagger and slashes of steel
		origin = stage.unit_rest(user)   # a blink moved it (a leap sends no step): recover where it stands now, not where it was
		kind = -1
	elif sentinel:
		_echo_palette(true)
		await _stage_sentinel(user, origin, center, cell, ability, results)   # conjured shields, a banner, a chain; strikes as the Vanguard's
		kind = -1
	elif windy:
		await _stage_wind(user, origin, cell, ability, ev)   # its own wind
		kind = -1
	elif thunder:
		await _stage_thunder(user, origin, cell, ability, results)   # its own lightning
		kind = -1
	elif earthy and ability.get("tremor_kind") in [null, &"", &"stomp", &"crag", &"settle"] and not (results.is_empty() and int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) <= 0):
		await _stage_earth(user, origin, cell, ability, results, primary)   # a direct Tremor hit, buff or channel: its own earth
		kind = -1
	elif color == FROST_COLOR and ability.get("archetype") == &"frostbinder" and ability.get("shard") in [null, &""]:
		await _stage_frost(user, origin, cell, ability, results, primary)   # every Frostbinder skill but the shard bolts has its own ice
		kind = -1
	elif color == WATER_COLOR and ability.get("archetype") == &"tidecaller":   # every Tidecaller skill has its own water (_stage_tide)
		await _stage_tide(user, origin, cell, ability, results, primary, ev)
		kind = -1
	elif (results.is_empty() or from_water or (color == WATER_COLOR and not (ability.get("tremor_kind") in [null, &""]))) and _is_torrent(color):
		# Tidecaller / Frostbinder: water gathers and rises, or ice thrusts, over its tiles; Stream Beam and Splash run over
		# their own shape, they throw nothing
		await _stage_torrent_cast(user, origin, cell, ability, color)
		kind = -1
	elif earthy and ability.get("archetype") == &"quakebreaker" and results.is_empty():
		await _stage_ground_cast(user, origin, cell, ability)   # a Quakebreaker cast: ground, not the plain rune cast
		kind = -1
	elif results.is_empty() or from_water:
		await _stage_cast(user, origin, cell, ability, color)
		kind = -1
	match kind:
		Kind.MELEE:
			var swing := _basic_swing(user, ability)
			if swing.is_empty():
				await _stage_melee(user, origin, center, dir, cell)
			else:   # a basic weapon attack: the wielder's own weapon in solid steel swings, thrusts or chops
				_echo_palette(true)
				await _stage_vanguard(user, origin, center, cell, ability, results, swing)
		Kind.ARROW:
			await _stage_arrow(user, origin, primary, dir, results, cell, color, ability)
		Kind.BOLT:
			await _stage_bolt(user, origin, primary, results, cell, color, ability)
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
	_ghosting = false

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

func _stage_arrow(user: Unit, origin: Vector3, aim: Vector3, dir: Vector3, results: Array, cell: Vector2i, color: Color, ability: Ability = null) -> void:
	_flash_tile(cell, COLOR_TARGET_TILE, ARROW_WINDUP + 0.3, 0.45)
	await _move_holder(user, origin - dir * 0.1, ARROW_WINDUP, Tween.TRANS_SINE, Tween.EASE_OUT)
	# A miss grazes past the target instead of hitting it.
	var end := aim
	if not results.is_empty() and not _shot_hit(results[0]):
		var side := dir.cross(Vector3.UP)
		end = aim + side * 0.5 + dir * 0.2
	var from := stage.unit_chest(user)
	_recoil(user, origin, dir)
	_squash(user, SQUASH_STRETCH, 0.05, RECOVER_TIME)
	if _ghosting:
		await _fly(from, end, clampf(from.distance_to(end) * 0.045, 0.16, 0.45), 0.25, color, true)
		return
	_ar_body = BASIC_WOOD   # a basic shot: a plain bow or crossbow of wood and iron, its arrow too, all solid
	_ar_deep = BASIC_WOOD_DEEP
	_ar_tip = STEEL_LIGHT
	var flat := Vector3(end.x - origin.x, 0.0, end.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else dir
	_bow_hold = _path_hold(fwd) if flat.length() < PATH_CLOSE else Vector3.ZERO   # close: at your side, clear of the enemy
	var w = user.weapon_for(ability) if ability != null else null
	var hit := end - fwd * 0.22
	var time := clampf(from.distance_to(end) * 0.045, 0.16, 0.4)
	if w != null and w.weapon_type == Weapons.Type.CROSSBOW:
		var xbow := _crossbow(user, fwd)
		await _wait(0.12)
		_crossbow_kick(xbow)
		await _path_arrow(xbow.position, hit, time * 0.8, ARROW_SIZE * 0.75, 0.03, false)
		_bow_end(xbow)
	else:
		var bow := _bow(user, fwd, fwd.cross(Vector3.UP))
		await _draw(bow, 0.12)
		await _path_arrow(bow.position, hit, time, ARROW_SIZE, 0.2, false)
		_bow_end(bow)
	_bow_hold = Vector3.ZERO

func _stage_bolt(user: Unit, origin: Vector3, aim: Vector3, results: Array, cell: Vector2i, color: Color, ability: Ability = null) -> void:
	_flash_tile(cell, COLOR_TARGET_TILE, SPELL_WINDUP + 0.3, 0.4)
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.2)
	_cast_pose(user, color)
	var staff := _basic_staff(user, aim, ability)   # a basic staff attack: the staff is raised at your side and casts from its head
	await _wait(SPELL_WINDUP)
	var from := stage.unit_chest(user) if staff == null else _staff_head(staff)
	var end := aim
	if not results.is_empty() and not _shot_hit(results[0]):
		end = aim + _side_of(origin, aim) * 0.5
	_fade_out_free(circle, 0.15, &"circle")
	if color == FROST_COLOR:   # ice flies as a crystal, straight and quick, and spikes break out of the ground where it lands
		var hit := not results.is_empty() and landed(results[0])
		if ability != null and int(ability.get("far_tiles") if ability.get("far_tiles") != null else 0) > 0:
			await _glacial_spike(user, end, cell)   # Long Icicle
			return
		var look := _crystal_look(ability, true)
		await _fly_crystal(from, end, clampf(from.distance_to(end) * 0.035, 0.14, 0.3), look)
		if not hit:
			return
		match ability.get("shard") if ability != null else null:
			&"cross":   # the ground cracks into a cross of spikes round it
				for d: Vector2i in Battle.DIRS4:
					_ice_ridge([cell + d, cell + d * 2], 0.6, 0.05)
				_spike_cluster(cell, 4, 0.8)
			&"saltire":   # an X of spikes
				for d: Vector2i in Battle.DIAG4:
					_ice_ridge([cell + d, cell + d * 2], 0.55, 0.05)
			&"split":   # the thick crystal bursts into four spikes leaning off to the diagonals
				var top := stage.cell_top(cell)
				for d: Vector2i in Battle.DIAG4:
					_ice_spike(top + Vector3(d.x, 0.0, d.y) * 0.18, 0.8, 0.2, Vector2(d.y, -d.x) * 0.7, 0.3)
			&"spray":   # a burst of needles out of the ground
				_spike_cluster(cell, 7, 0.55, 0.22)
			_:
				_torrent_fx(&"spikes", stage.cell_top(cell))
		return
	if color == FIRE_COLOR:   # a fire spell's bolt burns as it flies (_fire_bolt), not the plain orb
		await _fire_bolt(from, end, _fire_bolt_look(ability))
		return
	await _fly(from, end, clampf(from.distance_to(end) * 0.05, 0.18, 0.5), 0.2, color, false)
	_bow_end(staff)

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
	if _is_torrent(color):
		_torrent_land(center + Vector3(0.0, 0.2, 0.0), color, true)
	else:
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
	result_shown.emit(null, "fizzle", 0, 0, "")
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
	# A unit both struck and shoved by one action (Drive Back: a hit for 0, then a push) gets one motion: the slide. Its hit
	# bounce and the slide played at once on the same holder and fought, so it jerked.
	var pushed := {}
	var struck := {}
	for r in live:
		if r.has("pushed_from"):
			pushed[r["unit"]] = true
		if not r.get("effect", false):
			struck[r["unit"]] = true
	ctx["pushed"] = pushed
	ctx["struck"] = struck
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
			result_shown.emit(u, "status", 0, 0, String(r["tier_word"]))
		if r.has("pushed_from"):
			if (ctx.get("struck", {}) as Dictionary).has(u):
				await _wait(STOP_NORMAL + 0.04)   # the blow lands first, then it is shoved
			stage.release_rest(u)
			var from := stage.cell_top(r["pushed_from"]) if battle.grid.has_tile(r["pushed_from"]) else stage.unit_rest(u)
			var to := stage.unit_rest(u)
			if (ctx["ability"] as Ability).get("skill_id") == &"drive_back" and _flat_dist(from, to) > 0.1:
				_skid(from, Vector3(to.x - from.x, 0.0, to.z - from.z).normalized(), _flat_dist(from, to))   # skid marks along the slide
			await _move_holder(u, to, PUSH_SLIDE * 1.5, Tween.TRANS_CUBIC, Tween.EASE_OUT)
		return
	if r.get("healed", false):
		stage.update_hp(u, int(r["hp_after"]))
		unit_hit.emit(u)
		result_shown.emit(u, "heal", int(r["gain"]), 0, "")
		_ring(stage.unit_rest(u), COLOR_HEAL, 0.2, 0.8, 0.35)
		_burst(chest, COLOR_HEAL, false)
		_squash(u, SQUASH_STRETCH, 0.1, 0.25)
		return

	# Struck and shoved by one action (Drive Back: a hit for 0, then a push): the slide is its only motion. Its dodge or
	# bounce played at once with the slide on the same holder and fought, so it jerked.
	var shoved := (ctx.get("pushed", {}) as Dictionary).has(u)
	if not landed(r):
		stage.update_hp(u, int(r["hp_after"]))
		unit_hit.emit(u)
		impact_felt.emit(ctx["user"], u, 0)
		var info: Dictionary = r["info"]
		var unrolled := not info.has("hit") and not info.has("success")
		if (shoved and info.get("hit", false)) or (unrolled and int(r["amount"]) == 0):   # a hit for nothing that shoves, or a skill with no roll that deals nothing (a pull, a bind): no "0", no dodge
			_flash_tile(u.cell, color, 0.4, 0.5)
			_squash(u, SQUASH_HIT, 0.04, 0.24)
			return
		result_shown.emit(u, String(desc["kind"]), int(r["amount"]), _roll_of(r), "")
		_flash_tile(u.cell, COLOR_MISS, 0.3, 0.35)
		if not shoved:
			await _dodge(u, push)
		return

	var crit: bool = desc["kind"] == "crit"
	var died: bool = r["died"]
	_flash_tile(u.cell, color, 0.4, 0.7)
	if _is_torrent(color):   # water splashes, ice shatters and breathes cold
		_torrent_land(chest, color, crit or died)
		if color == FROST_COLOR:
			_torrent_fx(&"mist", stage.unit_rest(u))
	else:
		_burst(chest, color, crit or died)
	if kind == Kind.MELEE:
		_chips(chest, crit)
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
	result_shown.emit(u, String(desc["kind"]), int(r["amount"]), _roll_of(r), String(r.get("tier_word", "")))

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
	elif not shoved:   # shoved by another result of this action: that slide is its only motion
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
	var warm := color.r > 0.8 and color.b < 0.3   # fire: lit warm, not multiplied toward its colour (that read near-black, fault I)
	t.tween_property(sprite, "modulate", Color(1.3, 1.08, 0.85) if warm else Color.WHITE.lerp(color, 0.55), SPELL_WINDUP * 0.7)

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
		[&"quad", _make_tile_quad],
		[&"burst_small", _make_burst.bind(false, &"burst_small")],
		[&"burst_big", _make_burst.bind(true, &"burst_big")],
		[&"flame", _make_flame], [&"crystal", _make_crystal], [&"column", _make_column], [&"gout", _make_gout], [&"smoke", _make_smoke],
		[&"surge", _make_torrent_fx.bind(&"surge")], [&"splash", _make_torrent_fx.bind(&"splash")],
		[&"geyser", _make_torrent_fx.bind(&"geyser")], [&"spikes", _make_torrent_fx.bind(&"spikes")],
		[&"shatter", _make_torrent_fx.bind(&"shatter")], [&"mist", _make_torrent_fx.bind(&"mist")],
		[&"tide", stage.make_water_pool],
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
## A blocked shot: the arrow or bolt flies to the obstacle and its tile flashes.
func _stage_blocked(user: Unit, at: Vector2i, ability: Ability, color: Color) -> void:
	var from := stage.unit_chest(user)
	var to := stage.cell_top(at) + Vector3(0.0, 0.6, 0.0)
	var arrow := classify(ability) == Kind.ARROW
	_squash(user, SQUASH_STRETCH, 0.05, RECOVER_TIME)
	await _fly(from, to, clampf(from.distance_to(to) * 0.045, 0.16, 0.45), 0.25 if arrow else 0.0, color, arrow)
	_flash_tile(at, COLOR_TARGET_TILE, 0.35, 0.45)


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
	if color.r > 0.8 and color.b < 0.3:   # fire reaching a tile: it catches now, not when the cast is over
		_catch(cell)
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
	_ghost_tick(_delta)
	var view := get_viewport().get_visible_rect().size
	var scale_to_ui := view / stage.camera.get_viewport().get_visible_rect().size
	for e: Dictionary in _rolls:
		var card := e["card"] as Control
		card.reset_size()
		var at := (stage.camera.unproject_position(e["at"]) - Stage3D.screen_slide) * scale_to_ui - Vector2(card.size.x * 0.5, card.size.y)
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
## The d20 an attack rolled, for the result line ("ROLLED 14: HIT"); 0 when there was none.
static func _roll_of(r: Dictionary) -> int:
	return int((r.get("info", {}) as Dictionary).get("roll", 0))


## Tremor, in the same look as every other spell (Battle.tremor_props, Battle.tremor_landed): a pending object (a boulder, a
## cairn, a rolling disc or slab, a rock about to fall, a diver's exit) is a rune circle on its tile in earth colour, as a
## charging spell's caster gets one; a hit lands as the tiles flashing, debris and a shockwave ring, like a spell's impact.
const TREMOR_COLOR := Color(0.85, 0.55, 0.25)
## Cinder: the Firebrand's fire, in the same look; its sprays roll out as flames (_stage_flames, _flames).
const FIRE_COLOR := Color(1.0, 0.42, 0.08)
## Cinder polish (docs/decisions/combat/2026-11-20-cinder-skill-polish.md, fault H): the hottest colour of the attacks' fire.
## Stage3D.FLAME_YELLOW (luma ~0.76) in fading, overlapping particles read as pale cream under the watercolor pass.
const FIRE_HOT := Color(0.95, 0.5, 0.08)
## Torrent: the Tidecaller's water and the Frostbinder's ice, in the same look (show_tremor, tremor_hit, tremor_shot).
const WATER_COLOR := Color(0.25, 0.6, 1.0)
## Deep enough to stay ice blue: (0.7, 0.95, 1.0) sat at the watercolor pass's paper brightness and washed to white and grey
## (owner, 2026-11-16: the shards looked like grey slivers).
const FROST_COLOR := Color(0.45, 0.76, 0.98)
var _tremor_circles: Array[MeshInstance3D] = []
var _tremor_shown: Array = []

var _boulders := {}   # boulder id -> its orb
## The Firebrand's orbs: a glowing orb floating over its tile, the Aura Orb amber, the Nova Orb deep red. Kept well under the
## watercolor pass's paper brightness (gbc_watercolor.gdshader, paper_luma 0.88): anything near it turns to pale paper.
const AURA_ORB_COLOR := Color(0.92, 0.6, 0.0)
const NOVA_ORB_COLOR := Color(0.9, 0.2, 0.06)
var _duel_orbs := {}   # Battle.tremor_props id -> its orb

func show_tremor(props: Array) -> void:
	if stage == null or props == _tremor_shown:
		return
	_tremor_shown = props.duplicate(true)
	_storm_wind(props)   # the Windwalker's storms: living wind on their tiles
	_wind_forms(props)   # and what its Bound skills turned them into: a wall, dead air, a cage
	_thunder_props(props)   # the Thunderer's: a storm cloud, wires, a picket line, its orb and rolling thunder
	for mi: MeshInstance3D in _tremor_circles:
		_fade_out_free(mi, 0.15, &"circle")
	_tremor_circles.clear()
	var rolling := {}
	var hanging := {}
	for p: Dictionary in props:
		if p["kind"] == &"boulder":   # a boulder is an orb, like a spell's, rolling from tile to tile
			rolling[p["id"]] = true
			_roll_boulder(p["id"], p["cell"])
			continue
		if p["kind"] in [&"aura_orb", &"nova_orb"]:   # a Firebrand orb floats over its rune circle
			rolling[p["id"]] = true
			_float_duel_orb(p["id"], p["kind"], p["cell"])
		if p["kind"] in ICE_PROP_KINDS:   # a held Frostbinder skill: its ice hangs over the tile
			var key := "%s|%s" % [p["kind"], p["cell"]]
			if _ice_hold > 0 and not _ice_props.has(key):
				continue   # not cast yet: no rune either
			hanging[key] = true
			if not _ice_props.has(key):
				_ice_props[key] = _hang_ice(p["kind"], p["cell"])
		if p["kind"] in [&"picket", &"storm", &"windwall", &"deadair", &"windcage"]:
			continue   # Picket Line is its arc, a storm its wind: no rune circles on their tiles (owner, 2026-11-16)
		_tremor_circles.append(_magic_circle(stage.cell_top(p["cell"]), ground_color(p.get("ability")), 0.5))
	for key: String in _ice_props.keys():
		if not hanging.has(key):   # released: it stays up until its landing drops it (_drop_ice), or a moment if none comes
			var gone: Node3D = _ice_props[key]
			_ice_props.erase(key)
			_ice_falling[key] = gone
			get_tree().create_timer(6.0).timeout.connect(func() -> void:   # long enough for a landing that waits on a cast
				if _ice_falling.get(key) == gone:
					_ice_falling.erase(key)
					gone.queue_free())
	for id: int in _boulders.keys():
		if not rolling.has(id):   # it burst (tremor_hit shows the blast)
			_give(&"orb", _boulders[id])
			_boulders.erase(id)
	for id: String in _duel_orbs.keys():
		if not rolling.has(id):   # it detonated or faded
			var gone: Node3D = _duel_orbs[id]
			(gone.get_child(1) as CPUParticles3D).emitting = false
			var knot := gone.get_node_or_null(^"Knot") as CPUParticles3D
			if knot != null:
				knot.emitting = false
			_burst(gone.position, AURA_ORB_COLOR if id.contains("aura_orb") else NOVA_ORB_COLOR, true)
			_give(&"duel_orb", gone)   # its own pool: the ember knot must not ride on a reused boulder or bolt
			_duel_orbs.erase(id)

## The Firebrand's sprays that land at once: their shape plays as flames (_stage_flames).
const DUEL_SPRAYS: Array[StringName] = [&"pincer", &"sweep", &"corner", &"ring", &"crescent"]
const FLAME_STEP := 0.07   # seconds between one ring of tiles and the next
const SWEET_FLARE := Color(1.0, 0.75, 0.1)   # a Sweet Spot's hot yellow flare: bright, but under the paper cut-off

var _spawn_hold := 0   # conjures queued: their new orbs wait to rise until the cast plays

## Conjure Aura Orb, Conjure Nova Orb, Twin Orbs: the caster's rune circle, a circle and flames on the tile, then the orb
## rises out of them with a pop.
func _stage_conjure(user: Unit, origin: Vector3, cell: Vector2i, color: Color) -> void:
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.3)
	_cast_pose(user, color)
	var spot := _magic_circle(stage.cell_top(cell), color, SPELL_WINDUP + 0.5)
	_flames(stage.cell_top(cell))
	_pyro_fx(&"swirl", stage.cell_top(cell), 0.4)   # fire turns up into a knot where the orb will form
	await _wait(SPELL_WINDUP)
	_fade_out_free(circle, 0.15, &"circle")
	_spawn_hold = maxi(_spawn_hold - 1, 0)
	_tremor_shown = []   # redraw now: the held orb is made, and rises (_float_duel_orb)
	show_tremor(battle.tremor_props())
	await _wait(0.3)
	_fade_out_free(spot, 0.2, &"circle")

## The Pyromancer's fire for a skill aimed at `cell`: {origin, cells, lob}. Its shape is Battle.aim_cells (a channel's wall,
## a lance, a pillar, a ring, a cone); it starts from the fed fire or your water when it does (Battle.aim_origins), from the
## aim for a pillar or a ring, else from you. Fireball lobs a ball of fire to its centre first. A skill with no shape is a jet
## of fire from you to the target (Ignite, Scorch, Spreading Burn, a Scorching Ray).
func _pyro_flames(user: Unit, ability: Ability, cell: Vector2i) -> Dictionary:
	var cells: Array = battle.aim_cells(user, ability, cell)
	var origin := user.cell
	var origins: Array = battle.aim_origins(user, ability, cell)
	if not origins.is_empty():
		origin = origins[0]
	var lob := false
	var style: StringName = &"jet"
	if int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) > 0:
		style = &"wall"   # a channel's fire climbs out of the ground, tile after tile
	match ability.get("pyro"):
		&"pillar", &"hellring":
			origin = cell
			style = &"erupt" if ability.get("pyro") == &"pillar" else &"ring"
		&"burst", &"cook":
			style = &"erupt"
		&"breath":
			style = &"gout"
		&"necro":
			cells = [cell]
			origin = cell
			style = &"erupt"
		&"shield":
			cells = [user.cell]
			style = &"erupt"
		&"pursuit":   # a jet from the fed fire to the target, then each jump flares
			var jet: Array = SpellGeo.line(origin, cell).filter(func(c: Vector2i) -> bool: return c != origin)
			cells = jet + cells.filter(func(c: Vector2i) -> bool: return not jet.has(c))
	if cells.is_empty():
		if ability.area_radius > 0:
			origin = cell
			lob = true
			style = &"blast"
			for c: Vector2i in battle.grid.heights.keys():
				if Grid.distance(c, cell) <= ability.area_radius:
					cells.append(c)
		elif cell != user.cell:
			cells = SpellGeo.line(origin, cell).filter(func(c: Vector2i) -> bool: return c != origin)
		else:
			cells = [user.cell]
	return {"origin": origin, "cells": cells, "lob": lob, "style": style}

## A spray: the caster's rune circle, then fire rolls out from the origin (the caster, or the Nova Orb it starts from),
## one distance at a time, each tile flaring as it is reached.
func _stage_flames(user: Unit, origin: Vector3, fl: Dictionary, color: Color) -> void:
	var from: Vector2i = fl["origin"]
	if not fl.get("trail", false):   # a dash leaves its fire as it goes, with no cast first
		var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.3)
		_cast_pose(user, color)
		await _wait(SPELL_WINDUP * 0.7)
		_fade_out_free(circle, 0.15, &"circle")
	if fl.get("lob", false):   # Fireball: a ball of fire arcs to the centre, and the blast rolls out from there
		await _fire_bolt(origin + Vector3(0.0, 0.5, 0.0), stage.cell_top(from) + Vector3(0.0, 0.3, 0.0),
				{"size": 1.7, "color": Stage3D.FLAME_ORANGE, "trail": &"billow", "speed": 0.8, "arc": 1.6})   # a great ball of fire, high
	var style: StringName = fl.get("style", &"spray")
	var cells: Array = fl["cells"]
	if style == &"trail" and fl.get("skill_id") in [&"light_step", &"fire_slide"]:   # a teleport: an ember dissolve (owner, 2026-11-20)
		await _ember_dissolve(user, origin, stage.cell_top(user.cell), fl.get("skill_id") == &"light_step")
		return
	if fl.has("ability") and await _pyro_stage(user, origin, fl):   # a Pyromancer skill: its own look
		return
	if fl.has("duel"):   # a Firebrand spray or move: its own look
		if style == &"trail":
			await _brand_move(cells, fl["duel"] == &"rush")
			return
		if await _brand_shape(fl["duel"], cells, from, fl.get("sweet", []), false):
			return
	match style:
		&"jet":   # a bolt of fire streaks to the far end, and the tiles it crossed catch behind it
			if not cells.is_empty():
				var far: Vector2i = cells[-1]
				var start := origin + Vector3(0.0, 0.45, 0.0) if from == user.cell else stage.cell_top(from) + Vector3(0.0, 0.3, 0.0)
				await _fire_bolt(start, stage.cell_top(far) + Vector3(0.0, 0.4, 0.0), _fire_bolt_look(fl.get("ability", fl.get("bolt"))))   # a bolt of fire, not the plain arrow
				for c: Vector2i in cells:
					_flash_tile(c, color, 0.4, 0.6 if c != far else 0.85)
				_burst(stage.cell_top(far) + Vector3(0.0, 0.35, 0.0), color, false)
				_flames(stage.cell_top(far))
			await _wait(0.12)
			return
		&"blast":   # Fireball, a detonation: everything at once, a big burst and smoke
			_fire_blast(from, cells, color)
			await _wait(0.25)
			return
		&"ring":   # a ring catches all at once, each tile a short spout
			for c: Vector2i in cells:
				_flash_tile(c, color, 0.5, 0.8)
				_column(stage.cell_top(c), false)
			await _wait(0.25)
			return
		&"gout":   # Dragon's Breath: a gout of fire pours from the caster over the cone
			if not cells.is_empty():
				var mid := Vector3.ZERO
				for c: Vector2i in cells:
					mid += stage.cell_top(c)
				mid /= cells.size()
				_gout(origin + Vector3(0.0, 0.45, 0.0), mid + Vector3(0.0, 0.3, 0.0))
				await _wait(0.12)
	var rings := {}
	for c: Vector2i in fl["cells"]:
		var d := Grid.distance(from, c)
		if not rings.has(d):
			rings[d] = []
		(rings[d] as Array).append(c)
	var steps: Array = rings.keys()
	steps.sort()
	var sweet: Array = fl.get("sweet", [])
	for d: int in steps:
		for c: Vector2i in rings[d]:
			if sweet.has(c):   # a Sweet Spot flares white-hot: the hit there is two steps up
				_flash_tile(c, SWEET_FLARE, 0.6, 0.95)
				_flames(stage.cell_top(c))
				_ring(stage.cell_top(c), SWEET_FLARE, 0.1, 0.6, 0.3)
			else:
				_flash_tile(c, color, 0.5, 0.75)
			match style:
				&"wall", &"erupt":   # fire climbs out of the ground: a spout, the eruption's centre a big one
					_column(stage.cell_top(c), style == &"erupt" and c == from)
				&"trail":
					_flames(stage.cell_top(c))
				_:
					_flames(stage.cell_top(c))
		await _wait(FLAME_STEP * (1.6 if style == &"wall" else 1.0))
	await _wait(0.12)

## Firebrand and Pyromancer landings that come later (Battle.fire_burst): Strikes roll tile by tile, Closing Nova's rings
## catch at once, Slow Roast's oven erupts, an orb's Pulse sparks, a detonation or Combustible blasts, a jump leaves a trail.
func fire_hit(cells: Array, ability: Ability, style: StringName) -> void:
	if stage == null or battle == null or cells.is_empty():
		return
	_mark_coming(cells)   # its numbers wait for the fire (apply_results)
	var sweet: Array = battle.fire_sweet.duplicate()   # read now: Battle clears it as soon as the Strike's signal returns
	effects_running += 1
	if busy:   # one that lands during a cast waits for the cast to reach it
		await impact
	var duel: Variant = ability.get("duel") if ability != null and ability.get("archetype") == &"firebrand" else null
	var played := false
	if duel != null and style in [&"roll", &"ring", &"erupt"]:   # a Firebrand Strike, Closing Nova's ring, the oven: its own look
		var live: Array = cells.filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
		if not live.is_empty():
			var from: Vector2i = live[0] * 2 - live[1] if live.size() > 1 else live[0]   # one step back from its first tile
			played = await _brand_shape(duel, live, from, sweet, true)
	if not played:
		await _fire_hit_play(cells, style)
	_reach_all(cells)
	effects_running -= 1

func _fire_hit_play(cells: Array, style: StringName) -> void:
	var color := FIRE_COLOR
	cells = cells.filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
	match style:
		&"spark":   # an orb's Pulse: quick sparks, the lightest fire there is
			for c: Vector2i in cells:
				_flash_tile(c, color, 0.3, 0.45)
				_burst(stage.cell_top(c) + Vector3(0.0, 0.2, 0.0), color, false)
		&"blast":
			var mid := Vector2.ZERO
			for c: Vector2i in cells:
				mid += Vector2(c)
			mid /= cells.size()
			_fire_blast(Vector2i(roundi(mid.x), roundi(mid.y)), cells, color)
		&"ring":
			for c: Vector2i in cells:
				_flash_tile(c, color, 0.5, 0.8)
				_column(stage.cell_top(c), false)
		&"erupt":
			for c: Vector2i in cells:
				_flash_tile(c, color, 0.5, 0.8)
				_column(stage.cell_top(c), cells.size() == 1)
		&"trail":
			for c: Vector2i in cells:
				_flames(stage.cell_top(c))
		_:
			await _fire_land(cells)

## A blast: the tiles flash, a big burst and a puff of smoke at the centre, flames off every tile at once.
func _fire_blast(center: Vector2i, cells: Array, color: Color) -> void:
	var at := stage.cell_top(center)
	_burst(at + Vector3(0.0, 0.3, 0.0), color, true)
	_smoke(at + Vector3(0.0, 0.3, 0.0))
	_pyro_fx(&"smoke_ring", at, 0.5)   # smoke rolls out low, and embers rain after
	_pyro_fx(&"embers", at)
	_column(at, true)
	for c: Vector2i in cells:
		_flash_tile(c, color, 0.55, 0.85)
		_flames(stage.cell_top(c))

## A spout of fire climbing out of a tile; `big` for an eruption's centre.
func _column(pos: Vector3, big: bool) -> void:
	var p := _take(&"column", _make_column) as CPUParticles3D
	p.position = pos + Vector3(0.0, 0.05, 0.0)
	p.scale_amount_max = 2.0 if big else 1.5
	p.initial_velocity_max = 5.5 if big else 3.6
	p.restart()
	p.emitting = true

func _make_column() -> Node3D:
	var p := _make_flame(&"column") as CPUParticles3D
	p.amount = 26
	p.lifetime = 0.5
	p.explosiveness = 0.55
	p.emission_box_extents = Vector3(0.14, 0.02, 0.14)
	p.spread = 6.0
	p.initial_velocity_min = 2.4
	p.initial_velocity_max = 4.5
	p.gravity = Vector3(0.0, -2.0, 0.0)
	return p

## Dragon's Breath: fire pouring from `from` toward `to`.
func _gout(from: Vector3, to: Vector3) -> void:
	var p := _take(&"gout", _make_gout) as CPUParticles3D
	p.position = from
	var dir := (to - from)
	p.direction = dir.normalized()
	p.initial_velocity_min = dir.length() * 1.6
	p.initial_velocity_max = dir.length() * 2.3
	p.restart()
	p.emitting = true

func _make_gout() -> Node3D:
	var p := _make_flame(&"gout") as CPUParticles3D
	p.amount = 48
	p.lifetime = 0.45
	p.explosiveness = 0.15
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.1
	p.spread = 20.0
	p.gravity = Vector3(0.0, 1.0, 0.0)
	return p

## Smoke after a blast: dark puffs rising slowly. Dark, so the watercolor pass keeps it smoke and not paper.
func _smoke(pos: Vector3) -> void:
	var p := _take(&"smoke", _make_smoke) as CPUParticles3D
	p.position = pos
	p.restart()
	p.emitting = true

func _make_smoke() -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 10
	p.lifetime = 0.9
	p.explosiveness = 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.3
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.2
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 1.5
	p.scale_amount_max = 2.6
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(0.3, 0.27, 0.25, 0.9), Color(0.25, 0.23, 0.22, 0.0)])
	p.color_ramp = ramp
	p.mesh = _mesh("flame_cube", func() -> Mesh:
		var m := BoxMesh.new()
		m.size = Vector3(0.1, 0.1, 0.1)
		return m)
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.finished.connect(_give.bind(&"smoke", p))
	return p

## A Firebrand Strike, Pulse or Nova landing: the same flame roll as a spray, tile after tile in the order the shape runs
## (a spoke outward, a hairpin out and back, a ring round), with no shockwave ring.
func _fire_land(cells: Array) -> void:
	for c: Vector2i in cells:
		if battle == null or not battle.grid.has_tile(c):
			continue
		_reach(c)
		_flash_tile(c, FIRE_COLOR, 0.5, 0.75)
		_flames(stage.cell_top(c))
		await _wait(FLAME_STEP * 0.5)

## A Firebrand cast whose hits come later (Strikes, tick sprays, Closing Nova): the caster's circle and pose, flames at the
## hand, none of Tremor's tile telegraph or ring. The tiles already show red with their ticks.
func _stage_fire_cast(user: Unit, origin: Vector3, color: Color) -> void:
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.3)
	_cast_pose(user, color)
	_flames(origin)
	_pyro_fx(&"swirl", origin, 0.5)   # fire turns up round the caster as it gathers
	await _wait(SPELL_WINDUP)
	_fade_out_free(circle, 0.15, &"circle")
	await _wait(0.1)

## Flames rising off a tile (and the tile under them catches, if the rules made it burn).
func _flames(pos: Vector3) -> void:
	if battle != null:
		_catch(Vector2i(roundi(pos.x), roundi(pos.z)))
	var p := _take(&"flame", _make_flame) as CPUParticles3D
	p.position = pos + Vector3(0.0, 0.05, 0.0)
	p.restart()
	p.emitting = true

func _make_flame(kind: StringName = &"flame") -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 16
	p.lifetime = 0.55
	p.explosiveness = 0.75
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.38, 0.02, 0.38)
	p.direction = Vector3.UP
	p.spread = 15.0
	p.initial_velocity_min = 0.9
	p.initial_velocity_max = 2.0
	p.gravity = Vector3(0.0, 1.2, 0.0)   # heat rises
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.5
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.2))
	p.scale_amount_curve = shrink
	var ramp := Gradient.new()   # yellow, orange, red, gone: no white-hot, which the watercolor pass turns to paper
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.78, 1.0])   # solid longer: a long fade blended it to cream
	ramp.colors = PackedColorArray([FIRE_HOT, Stage3D.FLAME_ORANGE, Stage3D.FLAME_RED, Color(Stage3D.FLAME_EMBER, 0.0)])   # burning ground's too
	p.color_ramp = ramp
	p.mesh = _mesh("flame_cube", func() -> Mesh:
		var m := BoxMesh.new()
		m.size = Vector3(0.1, 0.1, 0.1)
		return m)
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.finished.connect(_give.bind(kind, p))
	return p

# --- The Pyromancer: one look per skill (owner, 2026-11-16: "the pyromancer variety"; no hard shapes on fire, "why would
# you add spike effect on flame"). Everything here is soft particles, like the flames: a swirl of fire turning up round a
# point, a billow rolling along a line, embers drifting up after, molten slag spattering, a ring of smoke, a meteor.

## Fire particles by kind: swirl (fire turning up round a ring), embers (sparks drifting up, slow), slag (heavy molten
## blobs thrown and falling), smoke_ring (dark smoke rolling out low in a ring), billow (a rolling cloud of fire, left
## behind as its node moves), ember_stream (a trail of embers, left behind as its node moves).
func _pyro_fx(kind: StringName, pos: Vector3, radius := 0.5) -> CPUParticles3D:
	var p := _take(kind, _make_pyro_fx.bind(kind)) as CPUParticles3D
	p.position = pos
	if p.emission_shape == CPUParticles3D.EMISSION_SHAPE_RING:
		p.emission_ring_radius = radius
		p.emission_ring_inner_radius = radius * 0.8
	p.restart()
	p.emitting = true
	return p

func _make_pyro_fx(kind: StringName) -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.direction = Vector3.UP
	p.mesh = _box("flame_cube", Vector3(0.1, 0.1, 0.1))
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.78, 1.0])   # solid longer: a long fade blended it to cream
	ramp.colors = PackedColorArray([FIRE_HOT, Stage3D.FLAME_ORANGE, Stage3D.FLAME_RED, Color(Stage3D.FLAME_EMBER, 0.0)])
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.2))
	p.scale_amount_curve = shrink
	match kind:
		&"swirl":   # fire turning up round a ring: tangential pull, rising
			p.amount = 40
			p.lifetime = 0.7
			p.explosiveness = 0.3
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
			p.emission_ring_axis = Vector3.UP
			p.emission_ring_height = 0.05
			p.emission_ring_radius = 0.5
			p.emission_ring_inner_radius = 0.4
			p.spread = 10.0
			p.initial_velocity_min = 0.8
			p.initial_velocity_max = 1.6
			p.gravity = Vector3(0.0, 1.5, 0.0)
			p.tangential_accel_min = 6.0
			p.tangential_accel_max = 9.0
			p.radial_accel_min = -1.5
			p.radial_accel_max = -0.5
			p.scale_amount_min = 0.9
			p.scale_amount_max = 1.6
		&"embers":   # small sparks drifting up and wavering, long after the fire
			p.amount = 14
			p.lifetime = 1.3
			p.explosiveness = 0.5
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			p.emission_box_extents = Vector3(0.35, 0.05, 0.35)
			p.spread = 30.0
			p.initial_velocity_min = 0.4
			p.initial_velocity_max = 1.2
			p.gravity = Vector3(0.0, 0.6, 0.0)
			p.tangential_accel_min = -1.0
			p.tangential_accel_max = 1.0
			p.mesh = _box("ember_cube", Vector3(0.05, 0.05, 0.05))
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.1
			ramp.colors = PackedColorArray([FIRE_HOT, Stage3D.FLAME_ORANGE, Stage3D.FLAME_EMBER, Color(Stage3D.FLAME_EMBER, 0.0)])
		&"slag":   # heavy molten blobs, thrown and falling back, dark red
			p.amount = 16
			p.lifetime = 0.7
			p.explosiveness = 0.9
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			p.emission_sphere_radius = 0.15
			p.spread = 50.0
			p.initial_velocity_min = 1.6
			p.initial_velocity_max = 3.0
			p.gravity = Vector3(0.0, -9.0, 0.0)
			p.scale_amount_min = 1.0
			p.scale_amount_max = 1.8
			ramp.colors = PackedColorArray([Stage3D.FLAME_ORANGE, Stage3D.FLAME_RED, Stage3D.FLAME_EMBER, Color(0.25, 0.05, 0.02, 0.0)])
		&"smoke_ring":   # dark smoke rolling out low, in a ring
			p.amount = 24
			p.lifetime = 0.9
			p.explosiveness = 0.9
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
			p.emission_ring_axis = Vector3.UP
			p.emission_ring_height = 0.05
			p.emission_ring_radius = 0.5
			p.emission_ring_inner_radius = 0.4
			p.spread = 80.0
			p.initial_velocity_min = 0.5
			p.initial_velocity_max = 1.0
			p.radial_accel_min = 2.0
			p.radial_accel_max = 3.0
			p.gravity = Vector3(0.0, 0.3, 0.0)
			p.scale_amount_min = 1.6
			p.scale_amount_max = 2.6
			ramp.offsets = PackedFloat32Array([0.0, 1.0])
			ramp.colors = PackedColorArray([Color(0.3, 0.27, 0.25, 0.85), Color(0.22, 0.2, 0.2, 0.0)])
		&"billow", &"ember_stream":   # left behind as the node moves: a rolling cloud of fire, or a trail of embers
			var stream := kind == &"ember_stream"
			p.one_shot = false
			p.local_coords = false
			p.amount = 30 if stream else 60
			p.lifetime = 0.5 if stream else 0.55
			p.explosiveness = 0.0
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			p.emission_sphere_radius = 0.08 if stream else 0.25
			p.spread = 60.0 if stream else 40.0
			p.initial_velocity_min = 0.3
			p.initial_velocity_max = 0.9 if stream else 1.4
			p.gravity = Vector3(0.0, 0.8 if stream else 2.0, 0.0)
			p.scale_amount_min = 0.5 if stream else 1.3
			p.scale_amount_max = 0.9 if stream else 2.3
			if stream:
				p.mesh = _box("ember_cube", Vector3(0.05, 0.05, 0.05))
	p.color_ramp = ramp
	if p.one_shot:
		p.finished.connect(_give.bind(kind, p))
	return p

## A billow of fire (or a trail of embers) carried along `points`, `step` s from one to the next, at `lift` over the ground.
func _pyro_run(kind: StringName, points: Array, step: float, lift := 0.25) -> void:
	if points.is_empty():
		return
	var p := _take(kind, _make_pyro_fx.bind(kind)) as CPUParticles3D
	p.position = (points[0] as Vector3) + Vector3(0.0, lift, 0.0)
	p.restart()
	p.emitting = true
	for i in range(1, points.size()):
		var t := _tween()
		t.tween_property(p, "position", (points[i] as Vector3) + Vector3(0.0, lift, 0.0), step)
		await t.finished
	p.emitting = false
	get_tree().create_timer(p.lifetime + 0.1).timeout.connect(_give.bind(kind, p))

## A fire tile's flare, by how a Pyromancer skill uses it: `look` = column (fire climbing out), slag (molten), smoke
## (sulphur, smoke-heavy), embers (a light catch that smoulders), or plain flames.
func _pyro_tile(c: Vector2i, look: StringName, big := false) -> void:
	if not battle.grid.has_tile(c):
		return
	var top := stage.cell_top(c)
	_reach(c)
	_flash_tile(c, FIRE_COLOR, 0.5, 0.8 if big else 0.7)
	match look:
		&"column":
			_column(top, big)
			_pyro_fx(&"embers", top)
		&"slag":
			_flames(top)
			_pyro_fx(&"slag", top + Vector3(0.0, 0.15, 0.0))
		&"smoke":
			_column(top, false)
			_smoke(top + Vector3(0.0, 0.5, 0.0))
		&"embers":
			_flames(top)
			_pyro_fx(&"embers", top)
		_:
			_flames(top)

## A bolt of fire, not the plain arrow (owner, 2026-11-16: Kindle, Ignite "still have that basic projectile"): a burning
## core with a trail of fire or embers left behind it. Each skill's own (_fire_bolt_look):
##   Ignite: a fat fireball, a billow behind;  Spreading Burn: a wobbling fireball shedding embers;
##   Scorch, Cauterize: a small searing yellow bolt, fast and flat;  Kindle: an ember drifting on a high arc, slow;
##   Cinder Snap: a quick spit of cinders;  the rest: a fireball.
func _fire_bolt_look(a: Ability) -> Dictionary:
	var look := {"size": 1.0, "color": Stage3D.FLAME_ORANGE, "trail": &"billow", "speed": 1.0, "arc": 0.25, "wobble": 0.0}
	var id: StringName = a.get("skill_id") if a != null and a.get("skill_id") != null else &""
	match id:
		&"ignite":
			look.merge({"size": 1.35, "arc": 0.35}, true)
		&"spreading_burn":
			look.merge({"size": 1.1, "trail": &"ember_stream", "wobble": 0.18}, true)
		&"scorch", &"cauterize":
			look.merge({"size": 0.7, "color": FIRE_HOT, "speed": 1.6, "arc": 0.05}, true)
		&"kindle":
			look.merge({"size": 0.6, "color": FIRE_HOT, "trail": &"ember_stream", "speed": 0.7, "arc": 0.9}, true)
		&"cinder_snap":
			look.merge({"size": 0.55, "trail": &"ember_stream", "speed": 1.8, "arc": 0.12}, true)
	return look

func _fire_bolt(from: Vector3, to: Vector3, look: Dictionary) -> void:
	var p := _take(&"orb", _make_projectile.bind(false))
	p.transform = Transform3D(Basis.IDENTITY, from)
	var body := p.get_child(0) as MeshInstance3D
	var size: float = look.get("size", 1.0)
	body.scale = Vector3.ONE * size
	body.material_override = _glow_material(look.get("color", Stage3D.FLAME_ORANGE), false)
	var sparks: CPUParticles3D = p.get_child(1)
	sparks.color_ramp = _fade_ramp(Stage3D.FLAME_RED)
	sparks.restart()
	sparks.emitting = true
	var kind: StringName = look.get("trail", &"billow")
	var trail := _take(kind, _make_pyro_fx.bind(kind)) as CPUParticles3D
	trail.position = from
	trail.restart()
	trail.emitting = true
	var gap := from.distance_to(to)
	var time := clampf(gap * 0.055, 0.18, 0.5) / float(look.get("speed", 1.0))
	var arc: float = look.get("arc", 0.25) * (0.6 + gap * 0.08)
	var wobble: float = look.get("wobble", 0.0)
	var side := (to - from).cross(Vector3.UP).normalized() if absf((to - from).normalized().dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var t := _tween()
	t.tween_method(func(v: float) -> void:
		var at := from.lerp(to, v) + Vector3.UP * sin(PI * v) * arc + side * sin(v * TAU * 2.0) * wobble
		p.position = at
		trail.position = at
		body.scale = Vector3.ONE * size * (1.0 + 0.12 * sin(v * 40.0)), 0.0, 1.0, time)   # it flickers as it flies
	await t.finished
	sparks.emitting = false
	trail.emitting = false
	body.scale = Vector3.ONE
	_give(&"orb", p)
	get_tree().create_timer(trail.lifetime + 0.1).timeout.connect(_give.bind(kind, trail))
	_burst(to, look.get("color", Stage3D.FLAME_ORANGE), size > 1.0)

## Brimstone Arc: one ball per tile, aimed at the tile itself (not a unit on it), `delay` s after the first; where it lands
## the tile goes up in a column with fire turning round it and embers (owner, 2026-11-16: Ignite's old catch, swapped).
const BRIMSTONE_STAGGER := 0.08

func _brimstone_ball(start: Vector3, c: Vector2i, look: Dictionary, delay: float) -> void:
	if delay > 0.0:
		await _wait(delay)
	var at := stage.cell_top(c)
	await _fire_bolt(start, at + Vector3(0.0, 0.08, 0.0), look)
	_reach(c)
	_flash_tile(c, FIRE_COLOR, 0.5, 0.8)
	_column(at, true)
	_pyro_fx(&"swirl", at, 0.4)
	_pyro_fx(&"embers", at)

# --- The Firebrand: its sprays and Strikes in the Pyromancer's soft fire (owner, 2026-11-16: "update the firebrand", no
# spikes). Each shape runs its own way: arms race out with a billow down each (Pincer Spray, Fanning Flames, Corner Flare,
# Crossfire); a fan or an arc sweeps side to side (Flame Sweep, Crescent); a ring goes up at once with fire turning round
# it (Hollow Ring); a Strike runs in its own order (Catherine Wheel's spoke an ember stream, Boomerang Arc a billow out and
# back, Spiral Lick a fireball hopping). Sweet Spots go up in a column with fire swirling round them.

## A tile of a Firebrand shape catching: flames and a flash; a Sweet Spot goes up in a column, swirling, with a hot ring.
func _brand_tile(c: Vector2i, sweet: bool) -> void:
	if not battle.grid.has_tile(c):
		return
	var top := stage.cell_top(c)
	_reach(c)
	_flames(top)
	_catch(c)
	if sweet:
		_flash_tile(c, SWEET_FLARE, 0.6, 0.95)
		_column(top, true)
		_pyro_fx(&"swirl", top, 0.35)
		_ring(top, SWEET_FLARE, 0.1, 0.65, 0.3)
	else:
		_flash_tile(c, FIRE_COLOR, 0.5, 0.75)

## `cells` by how far from `from`, nearest first.
func _brand_rings(cells: Array, from: Vector2i) -> Array:
	var rings := {}
	for c: Vector2i in cells:
		var d := Grid.distance(from, c)
		if not rings.has(d):
			rings[d] = []
		(rings[d] as Array).append(c)
	var steps: Array = rings.keys()
	steps.sort()
	return steps.map(func(d: int) -> Array: return rings[d])

## Plays a Firebrand shape. `along`: a Strike, its tiles in Battle's order. -> false when the shape has no look of its own.
func _brand_shape(duel: Variant, cells: Array, from: Vector2i, sweet: Array, along: bool) -> bool:
	cells = cells.filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
	if cells.is_empty():
		return false
	var mid := Vector3.ZERO
	for c: Vector2i in cells:
		mid += stage.cell_top(c)
	mid /= cells.size()
	var hub := stage.cell_top(from) if battle.grid.has_tile(from) else stage.cell_top(cells[0])
	match duel:
		&"pincer", &"fanning", &"corner", &"crossfire":   # arms race out together, a billow down each
			var tips: Array = sweet.filter(func(c: Vector2i) -> bool: return cells.has(c))
			if tips.is_empty():
				tips = [cells[-1]]
			for tip: Vector2i in tips.slice(0, 3):
				var path: Array = [hub] + SpellGeo.line(from, tip).filter(func(c: Vector2i) -> bool: return c != from).map(func(c: Vector2i) -> Vector3: return stage.cell_top(c))
				_pyro_run(&"billow", path, FLAME_STEP, 0.2)
			for ring: Array in _brand_rings(cells, from):
				for c: Vector2i in ring:
					_brand_tile(c, sweet.has(c))
				await _wait(FLAME_STEP)
			if duel == &"crossfire":
				for c: Vector2i in sweet:   # where the lines cross, it goes off
					if battle.grid.has_tile(c):
						_burst(stage.cell_top(c) + Vector3(0.0, 0.35, 0.0), SWEET_FLARE, true)
						_pyro_fx(&"smoke_ring", stage.cell_top(c), 0.3)
		&"sweep", &"crescent":   # a billow sweeps across, side to side, row by row
			var fwd := Vector2(mid.x - hub.x, mid.z - hub.z).normalized()
			var across := Vector2(-fwd.y, fwd.x)
			var rows: Array = [cells] if duel == &"crescent" else _brand_rings(cells, from)
			for ri in rows.size():
				var row: Array = (rows[ri] as Array).duplicate()
				var sgn := 1.0 if ri % 2 == 0 else -1.0   # the second row sweeps back
				row.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).dot(across) * sgn < Vector2(b).dot(across) * sgn)
				_pyro_run(&"billow", row.map(func(c: Vector2i) -> Vector3: return stage.cell_top(c)), FLAME_STEP * 0.8, 0.2)
				for c: Vector2i in row:
					_brand_tile(c, sweet.has(c))
					await _wait(FLAME_STEP * 0.8)
		&"ring":   # Hollow Ring: it all goes up at once, fire turning round the empty middle, smoke rolling out
			_pyro_fx(&"swirl", mid, 2.0)
			for c: Vector2i in cells:
				_brand_tile(c, false)
				_column(stage.cell_top(c), false)
			_pyro_fx(&"smoke_ring", mid, 2.0)
			_ring(mid, SWEET_FLARE, 1.6, 2.6, 0.4)
		&"closing":   # Closing Nova: the ring of fire turns as it closes on the orb
			var r := 0.0
			for c: Vector2i in cells:
				r = maxf(r, Vector2(stage.cell_top(c).x - mid.x, stage.cell_top(c).z - mid.z).length())
			_pyro_fx(&"swirl", mid, maxf(r, 0.6))
			for c: Vector2i in cells:
				_brand_tile(c, false)
			_ring(mid, FIRE_COLOR, r + 0.6, maxf(r - 0.6, 0.2), 0.3)
		&"roast":   # Slow Roast: the oven goes up all at once, its middle a great pillar, smoke rolling out
			for c: Vector2i in cells:
				_brand_tile(c, sweet.has(c))
				_column(stage.cell_top(c), false)
			_column(mid, true)
			_pyro_fx(&"swirl", mid, 1.0)
			_pyro_fx(&"smoke_ring", mid, 1.0)
			_smoke(mid + Vector3(0.0, 0.8, 0.0))
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.7, 0.25)
		&"wheel":   # Catherine Wheel: a stream of embers runs out the spoke, the tile it reaches catches
			_pyro_run(&"ember_stream", [hub] + cells.map(func(c: Vector2i) -> Vector3: return stage.cell_top(c)), FLAME_STEP * 0.6, 0.35)
			for c: Vector2i in cells:
				await _wait(FLAME_STEP * 0.6)
				_brand_tile(c, sweet.has(c))
		&"boomerang":   # a billow runs the line, out or back, the way the Strike goes
			_pyro_run(&"billow", [hub] + cells.map(func(c: Vector2i) -> Vector3: return stage.cell_top(c)), FLAME_STEP * 0.7, 0.25)
			for c: Vector2i in cells:
				await _wait(FLAME_STEP * 0.7)
				_brand_tile(c, sweet.has(c))
		&"spiral":   # Spiral Lick: a small fireball hops on to the next tile of the spiral
			var to := stage.cell_top(cells[0])
			var start := hub
			if battle.grid.has_tile(_spiral_last) and Grid.distance(_spiral_last, cells[0]) == 1:
				start = stage.cell_top(_spiral_last)   # on from the last tile it lit
			await _fire_bolt(start + Vector3(0.0, 0.3, 0.0), to + Vector3(0.0, 0.1, 0.0),
					{"size": 0.6, "color": Stage3D.FLAME_ORANGE, "trail": &"ember_stream", "speed": 1.6, "arc": 0.6})
			_brand_tile(cells[0], sweet.has(cells[0]))
			_spiral_last = cells[0]
		_:
			return false
	await _wait(0.12)
	return true

var _spiral_last := Vector2i(-999, -999)   # Spiral Lick's last tile: the next hop starts there

## Pyre Rush, Light Step, Flare Hop: the move as fire. A dash leaves a billow along its line, flames licking up; a hop or a
## swap flares where it leaves (a swirl) and goes up where it lands.
func _brand_move(cells: Array, dash: bool) -> void:
	cells = cells.filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
	if cells.is_empty():
		return
	if dash:
		_pyro_run(&"billow", cells.map(func(c: Vector2i) -> Vector3: return stage.cell_top(c)), FLAME_STEP * 0.6, 0.2)
		for c: Vector2i in cells:
			_brand_tile(c, false)
			await _wait(FLAME_STEP * 0.6)
		_pyro_fx(&"embers", stage.cell_top(cells[-1]))
	else:
		_pyro_fx(&"swirl", stage.cell_top(cells[0]), 0.45)
		_flames(stage.cell_top(cells[0]))
		await _wait(0.12)
		var land := stage.cell_top(cells[-1])
		_column(land, true)
		_pyro_fx(&"swirl", land, 0.55)   # the landing flares up round you (fault E)
		_pyro_fx(&"embers", land)
		_ring(land, FIRE_COLOR, 0.2, 1.3, 0.3)
		_earth_fx(&"dust", land, 0.5)
	await _wait(0.12)

## Flame Veil: fire swirls up round you and a ring rolls out as the Barrier settles. Decoy Orb: the same round the orb that
## will take the hit, a thinner ring. Both lit warm, no hard shapes (the Cinder look).
func _stage_veil(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability) -> void:
	var circle := _magic_circle(origin, FIRE_COLOR, SPELL_WINDUP + 0.2)
	_cast_pose(user, FIRE_COLOR)
	await _wait(SPELL_WINDUP * 0.6)
	_fade_out_free(circle, 0.15, &"circle")
	var at := origin if ability.get("skill_id") == &"flame_veil" else stage.cell_top(cell)
	_pyro_fx(&"swirl", at, 0.6)
	_flames(at)
	_ring(at, FIRE_COLOR, 0.3, 1.2, 0.35)
	_ring(at, FIRE_HOT, 0.2, 0.8, 0.28)
	_squash(user, SQUASH_STRETCH, 0.12, RECOVER_TIME)
	await _wait(0.3)
	_pyro_fx(&"embers", at)
	await _wait(0.2)

## The Pyromancer's shape, skill by skill. -> true when it played (else the plain spray plays).
func _pyro_stage(user: Unit, origin: Vector3, fl: Dictionary) -> bool:
	var a: Ability = fl["ability"]
	var id: StringName = a.get("skill_id") if a.get("skill_id") != null else &""
	var from: Vector2i = fl["origin"]
	var cells: Array = (fl["cells"] as Array).filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
	if cells.is_empty():
		return false
	var mid := Vector3.ZERO
	for c: Vector2i in cells:
		mid += stage.cell_top(c)
	mid /= cells.size()
	var tops: Array = cells.map(func(c: Vector2i) -> Vector3: return stage.cell_top(c))
	match id:
		&"wall_of_flame":   # the wall climbs out of the ground end to end, embers drifting off it
			for c: Vector2i in cells:
				_pyro_tile(c, &"column")
				await _wait(FLAME_STEP * 1.4)
		&"gauntlet":   # two walls race away from you side by side
			var rows := {}
			for c: Vector2i in cells:
				var d := Grid.distance(from, c)
				if not rows.has(d):
					rows[d] = []
				(rows[d] as Array).append(c)
			var keys: Array = rows.keys()
			keys.sort()
			for d: int in keys:
				for c: Vector2i in rows[d]:
					_pyro_tile(c, &"column")
				await _wait(FLAME_STEP * 1.6)
		&"slag_line":   # molten slag runs down the diagonal, spattering
			_pyro_run(&"billow", tops, 0.06, 0.15)
			for c: Vector2i in cells:
				_pyro_tile(c, &"slag")
				await _wait(0.06)
		&"brimstone_arc":   # a ball of brimstone lobbed onto each tile of the arc, one after another, and each goes up where it lands
			var start := origin + Vector3(0.0, 0.5, 0.0)
			var look := {"size": 1.0, "color": Stage3D.FLAME_RED, "trail": &"billow", "speed": 0.9, "arc": 1.1}
			for i in cells.size():
				_brimstone_ball(start, cells[i], look, BRIMSTONE_STAGGER * i)
			await _wait(BRIMSTONE_STAGGER * (cells.size() - 1) + 0.5)
		&"flame_burst":   # the fed fire goes up: a big column, fire turning round it, smoke rolling out
			var at := stage.cell_top(from)
			_column(at, true)
			_pyro_fx(&"swirl", at, 0.6)
			_pyro_fx(&"smoke_ring", at, 0.4)
			for c: Vector2i in cells:
				_pyro_tile(c, &"embers" if c != from else &"column", c == from)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.2)
		&"ember_pursuit":   # a swarm of embers streams from the fed fire to the target, then hunts each Burning enemy
			var path: Array = [stage.cell_top(from)]
			for c: Vector2i in cells:
				path.append(stage.cell_top(c))
			await _pyro_run(&"ember_stream", path, 0.09, 0.45)
			for c: Vector2i in cells:
				_pyro_tile(c, &"embers")
			_burst(stage.cell_top(cells[-1]) + Vector3(0.0, 0.4, 0.0), FIRE_COLOR, true)
		&"pyre_lance":   # a billow of fire drives down the line, each tile flaring as it passes
			var line: Array = [stage.cell_top(from)] + tops
			_pyro_run(&"billow", line, 0.045, 0.3)
			for c: Vector2i in cells:
				await _wait(0.045)
				_pyro_tile(c, &"plain")
			_burst(stage.cell_top(cells[-1]) + Vector3(0.0, 0.35, 0.0), FIRE_COLOR, true)
		&"fireball":   # the blast: a fireball's burst, a ring of smoke rolling out, embers raining
			var at := stage.cell_top(from)
			_fire_blast(from, cells, FIRE_COLOR)
			_pyro_fx(&"smoke_ring", at, 0.6)
			_ring(at, FIRE_COLOR, 0.3, 2.6, 0.45)
			for c: Vector2i in cells:
				if Grid.distance(c, from) <= 1:
					_pyro_fx(&"embers", stage.cell_top(c))
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.3)
		&"pillar_strike":   # the centre goes up in a pillar of fire turning on itself, the arms after
			var at := stage.cell_top(from)
			_column(at, true)
			_pyro_fx(&"swirl", at, 0.35)
			_smoke(at + Vector3(0.0, 1.2, 0.0))
			await _wait(0.08)
			for c: Vector2i in cells:
				if c != from:
					_pyro_tile(c, &"column")
			_reach(from)
			_flash_tile(from, SWEET_FLARE, 0.6, 0.9)
		&"hellring":   # a ring of fire turns round the empty middle, flaring up on its tiles
			var at := stage.cell_top(from)
			_pyro_fx(&"swirl", at, 2.0)
			_pyro_fx(&"swirl", at, 1.6)
			for c: Vector2i in cells:
				_pyro_tile(c, &"column")
			_ring(at, FIRE_COLOR, 2.4, 1.8, 0.4)
		&"dragons_breath":   # the gout pours out, and the cone billows and smoulders
			_gout(origin + Vector3(0.0, 0.45, 0.0), mid + Vector3(0.0, 0.3, 0.0))
			await _wait(0.12)
			for c: Vector2i in cells:
				_pyro_tile(c, &"embers")
			_smoke(mid + Vector3(0.0, 0.5, 0.0))
		&"cook_off":   # every Burning enemy cooks off: fire bursts out of it
			for c: Vector2i in cells:
				_pyro_tile(c, &"column", true)
				_burst(stage.cell_top(c) + Vector3(0.0, 0.45, 0.0), FIRE_COLOR, true)
				_pyro_fx(&"slag", stage.cell_top(c) + Vector3(0.0, 0.4, 0.0))
				await _wait(0.06)
		&"necrofire":   # the fire on it turns over and over, darkening into smoke
			var at := stage.cell_top(cells[0])
			_pyro_fx(&"swirl", at, 0.45)
			_pyro_fx(&"smoke_ring", at, 0.3)
			_smoke(at + Vector3(0.0, 0.6, 0.0))
			_reach(cells[0])
		&"ember_shield":   # fire turns round you and settles into a shield of embers
			var at := stage.cell_top(user.cell)
			_pyro_fx(&"swirl", at, 0.55)
			_pyro_fx(&"embers", at)
			_ring(at, SWEET_FLARE, 0.8, 0.4, 0.35)
			_reach_all(cells)
		&"ignite", &"spreading_burn", &"scorch":   # a bolt of fire to it, then it catches its own way
			var far: Vector2i = cells[-1]
			var start := origin + Vector3(0.0, 0.45, 0.0)
			var at := stage.cell_top(far)
			if id == &"ignite":   # no projectile (owner, 2026-11-16): the target bursts into flame where it stands
				_ring(at, FIRE_COLOR, 0.8, 0.2, 0.18)   # heat gathers on it
				await _wait(0.16)
			else:
				await _fire_bolt(start, at + Vector3(0.0, 0.4, 0.0), _fire_bolt_look(a))
			_reach_all(cells)
			match id:
				&"ignite":   # it smokes up like brimstone (Brimstone Arc's old look; owner, 2026-11-16: swap them)
					_flash_tile(far, FIRE_COLOR, 0.5, 0.7)
					_column(at, false)
					_smoke(at + Vector3(0.0, 0.5, 0.0))
				&"spreading_burn":   # it catches, and flames lick out onto the tiles round it
					_flames(at)
					for d: Vector2i in Battle.DIRS4:
						if battle.grid.has_tile(far + d):
							_flash_tile(far + d, FIRE_COLOR, 0.4, 0.45)
							_flames(stage.cell_top(far + d))
				&"scorch":   # a searing flash and smoke
					_burst(at + Vector3(0.0, 0.35, 0.0), SWEET_FLARE, true)
					_ring(at, FIRE_COLOR, 0.2, 0.9, 0.25)
					_smoke(at + Vector3(0.0, 0.4, 0.0))
		_:
			return false
	await _wait(0.12)
	return true

## A Firebrand skill whose hit is its orb flying: Orb Throw, Orb Recall.
static func _orb_strike(a: Ability) -> bool:
	return a != null and a.get("duel") in [&"throw", &"recall"]

var _orb_hold := 0   # orb hits queued: the floating orbs wait for them before they move

## The orb flies to its new tile and bursts there; the hits land as it arrives.
func _stage_orb(cell: Vector2i) -> void:
	_orb_hold = maxi(_orb_hold - 1, 0)
	_tremor_shown = []   # redraw now, so the held orb moves
	show_tremor(battle.tremor_props())
	await _wait(ORB_FLY_TIME)
	var at := stage.cell_top(cell)
	var color := AURA_ORB_COLOR
	for id: String in _duel_orbs.keys():   # the landing is the orb's tile (Throw), or beside the caster (Recall)
		var o: Node3D = _duel_orbs[id]
		if Vector2(o.position.x, o.position.z).distance_to(Vector2(at.x, at.z)) < 1.6:
			at = o.position
			color = AURA_ORB_COLOR if id.contains("aura_orb") else NOVA_ORB_COLOR
	_burst(at, color, true)
	_ring(at, color, 0.3, 1.5, 0.35)

const ORB_FLY_TIME := 0.3

func _float_duel_orb(id: String, kind: StringName, cell: Vector2i) -> void:
	var to := stage.cell_top(cell) + Vector3(0.0, 0.55, 0.0)
	if _duel_orbs.has(id):
		var orb: Node3D = _duel_orbs[id]
		if _orb_hold > 0:
			return
		if orb.position.distance_squared_to(to) > 0.0001:   # thrown, recalled or swapped: it flies to its new tile
			_tween().tween_property(orb, "position", to, ORB_FLY_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		return
	if _spawn_hold > 0:
		return   # its conjuring hasn't played yet
	var color := AURA_ORB_COLOR if kind == &"aura_orb" else NOVA_ORB_COLOR
	var size := Vector3.ONE * (1.9 if kind == &"aura_orb" else 1.6)   # a knot of fire you can see at play distance (fault B)
	var p := _take(&"duel_orb", _make_projectile.bind(false))
	var knot := p.get_node_or_null(^"Knot") as CPUParticles3D
	if knot == null:   # embers turning up round it while it waits; pooled with the orb
		knot = _make_pyro_fx(&"ember_stream") as CPUParticles3D
		knot.name = "Knot"
		knot.emission_sphere_radius = 0.22
		knot.amount = 24
		p.add_child(knot)
	knot.restart()
	knot.emitting = true
	var body: MeshInstance3D = p.get_child(0)
	body.material_override = _glow_material(color, false)
	body.scale = Vector3.ONE * 0.05
	var trail: CPUParticles3D = p.get_child(1)
	trail.color_ramp = _fade_ramp(color)
	trail.restart()
	trail.emitting = true
	var ground := stage.cell_top(cell)
	p.position = ground
	_duel_orbs[id] = p
	var t := _tween().set_parallel(true)   # it rises from the tile, swells past its size and settles
	t.tween_property(p, "position", to, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(body, "scale", size * 1.35, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.chain().tween_property(body, "scale", size, 0.12)
	_burst(to, color, true)
	_ring(ground, color, 0.2, 0.9, 0.35)
	_flash_tile(cell, color, 0.4, 0.6)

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

## Pull / Push Wall: the broken stone flies like a spell's orb and bursts where it stops. A Frostbinder shatter: each shard
## flies off the main target the same way, once the attack's own hit has landed.
func tremor_shot(from: Vector2i, to: Vector2i, ability: Ability = null) -> void:
	if stage == null:
		return
	var color := ground_color(ability)
	_mark_coming([to])   # the shard's number waits for the shard (apply_results)
	var k := _shard_k   # shards leave one after another, not all at once
	if color == FROST_COLOR:
		_shard_k += 1
	if busy and color != TREMOR_COLOR:   # a shard: it leaves the target when the main hit lands, not before
		await impact
	if color == FROST_COLOR:
		await _wait(SHARD_STAGGER * k)
		_shard_k = 0
		var look := _crystal_look(ability, false)
		await _fly_crystal(stage.cell_top(from) + Vector3(0.0, 0.4, 0.0), stage.cell_top(to) + Vector3(0.0, 0.4, 0.0), float(look["time"]), look)
		_torrent_fx(&"shatter" if look["spin"] else &"spikes", stage.cell_top(to) + (Vector3(0.0, 0.3, 0.0) if look["spin"] else Vector3.ZERO))
	else:
		await _fly(stage.cell_top(from) + Vector3(0.0, 0.4, 0.0), stage.cell_top(to) + Vector3(0.0, 0.4, 0.0), 0.3, 0.15, color, false)
	_reach(to)
	if _is_torrent(color):
		_torrent_land(stage.cell_top(to) + Vector3(0.0, 0.3, 0.0), color, true)
	else:
		_burst(stage.cell_top(to) + Vector3(0.0, 0.3, 0.0), color, true)

func tremor_hit(cells: Array, ability: Ability = null) -> void:
	if stage == null or battle == null or cells.is_empty():
		return
	var color := ground_color(ability)
	if color == FIRE_COLOR:   # the Firebrand's Strikes, Pulses and Nova: fire, not Tremor's shockwave
		_mark_coming(cells)   # its numbers wait for the fire (apply_results)
		effects_running += 1
		if busy:   # a detonation or Strike during a spray waits for the spray to reach it
			await impact
		await _fire_land(cells)
		_reach_all(cells)
		effects_running -= 1
		return
	if _is_torrent(color):   # the Tidecaller's water and the Frostbinder's ice: surges and spikes, not Tremor's shockwave
		_mark_coming(cells)   # its numbers wait for the water or ice (apply_results)
		effects_running += 1
		if busy:   # a sequence's tick or a shatter during a cast waits for the cast to reach it
			await impact
		await _torrent_hit(cells, color, ability)
		_reach_all(cells)
		effects_running -= 1
		return
	if ability != null and ability.get("archetype") in EARTH_ARCHETYPES:   # Tremor: each skill's own earth (_earth_hit)
		_mark_coming(cells)   # its numbers wait for the stone
		effects_running += 1
		if busy:
			await impact
		var played := await _earth_hit(cells, ability)
		_reach_all(cells)
		effects_running -= 1
		if played:
			return
	var sum := Vector2.ZERO
	var far := 0.0
	for c: Vector2i in cells:
		sum += Vector2(c)
		_flash_tile(c, color, 0.5, 0.7)
	var mid := sum / cells.size()
	for c: Vector2i in cells:
		far = maxf(far, Vector2(c).distance_to(mid))
	var center := Vector2i(roundi(mid.x), roundi(mid.y))
	if battle.grid.has_tile(center):
		_ring(stage.cell_top(center), color, 0.3, maxf(far + 0.5, 0.8), 0.4)
	for i in mini(cells.size(), 8):   # debris from a few of the tiles
		var c: Vector2i = cells[i * cells.size() / mini(cells.size(), 8)]
		if battle.grid.has_tile(c):
			_burst(stage.cell_top(c) + Vector3(0.0, 0.15, 0.0), color, cells.size() <= 2)

# --- Tremor: the Earthshaper's and the Quakebreaker's earth, one look per skill (owner, 2026-11-16: "my tremor skills to have
# variety"). Rock may be hard-edged, as fire may not: spikes of stone burst up, rocks fall, rubble flies, dust rolls out.
# Colours stay well under the watercolor pass's paper brightness (gbc_watercolor.gdshader, paper_luma 0.88).
const ROCK_DARK := Color(0.33, 0.26, 0.2)
const ROCK_MID := Color(0.5, 0.41, 0.31)
const ROCK_LIGHT := Color(0.64, 0.54, 0.4)
const DUST := Color(0.56, 0.48, 0.37)
const EARTH_ARCHETYPES: Array[StringName] = [&"earthshaper", &"quakebreaker"]

## Earth particles: rubble (stone chunks thrown and tumbling down), dust (a cloud rolling out low in a ring), whirl (stones
## turning round a ring, Stone Storm).
func _earth_fx(kind: StringName, pos: Vector3, radius := 0.5, big := false) -> void:
	var p := _take(kind, _make_earth_fx.bind(kind)) as CPUParticles3D
	p.position = pos
	if p.emission_shape == CPUParticles3D.EMISSION_SHAPE_RING:
		p.emission_ring_radius = radius
		p.emission_ring_inner_radius = radius * 0.8
	p.initial_velocity_max = float(p.get_meta(&"vmax")) * (1.4 if big else 1.0)
	p.restart()
	p.emitting = true

func _make_earth_fx(kind: StringName) -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.direction = Vector3.UP
	p.mesh = _box("rubble_cube", Vector3(0.09, 0.09, 0.09))
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.8, 1.0])
	ramp.colors = PackedColorArray([ROCK_LIGHT, ROCK_MID, Color(ROCK_DARK, 0.0)])
	match kind:
		&"rubble":
			p.amount = 14
			p.lifetime = 0.7
			p.explosiveness = 0.95
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			p.emission_box_extents = Vector3(0.25, 0.05, 0.25)
			p.spread = 45.0
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 3.6
			p.gravity = Vector3(0.0, -13.0, 0.0)
			p.angular_velocity_min = -360.0
			p.angular_velocity_max = 360.0
			p.angle_max = 360.0
			p.scale_amount_min = 0.7
			p.scale_amount_max = 1.6
		&"dust":
			p.amount = 22
			p.lifetime = 0.85
			p.explosiveness = 0.9
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
			p.emission_ring_axis = Vector3.UP
			p.emission_ring_height = 0.05
			p.emission_ring_radius = 0.5
			p.emission_ring_inner_radius = 0.4
			p.spread = 80.0
			p.initial_velocity_min = 0.4
			p.initial_velocity_max = 0.9
			p.radial_accel_min = 1.5
			p.radial_accel_max = 2.5
			p.gravity = Vector3(0.0, 0.25, 0.0)
			p.mesh = _box("flame_cube", Vector3(0.1, 0.1, 0.1))
			p.scale_amount_min = 1.5
			p.scale_amount_max = 2.6
			ramp.offsets = PackedFloat32Array([0.0, 1.0])
			ramp.colors = PackedColorArray([Color(DUST, 0.85), Color(DUST, 0.0)])
		&"clods":   # clods of soil: darker, softer than rubble, breaking up as they fall
			p.amount = 12
			p.lifetime = 0.6
			p.explosiveness = 0.95
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			p.emission_box_extents = Vector3(0.35, 0.03, 0.35)
			p.spread = 35.0
			p.initial_velocity_min = 1.4
			p.initial_velocity_max = 2.6
			p.gravity = Vector3(0.0, -10.0, 0.0)
			p.mesh = _box("clod_cube", Vector3(0.07, 0.06, 0.07))
			p.scale_amount_min = 0.7
			p.scale_amount_max = 1.4
			var crumble := Curve.new()
			crumble.add_point(Vector2(0.0, 1.0))
			crumble.add_point(Vector2(1.0, 0.4))
			p.scale_amount_curve = crumble
			ramp.colors = PackedColorArray([SOIL_TOP, SOIL, Color(SOIL_DARK, 0.0)])
		&"whirl":
			p.amount = 36
			p.lifetime = 0.8
			p.explosiveness = 0.2
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
			p.emission_ring_axis = Vector3.UP
			p.emission_ring_height = 0.3
			p.emission_ring_radius = 0.9
			p.emission_ring_inner_radius = 0.7
			p.spread = 15.0
			p.initial_velocity_min = 0.4
			p.initial_velocity_max = 0.9
			p.gravity = Vector3(0.0, 0.6, 0.0)
			p.tangential_accel_min = 8.0
			p.tangential_accel_max = 11.0
			p.radial_accel_min = -2.5
			p.radial_accel_max = -1.5
			p.angle_max = 360.0
			p.scale_amount_min = 0.8
			p.scale_amount_max = 1.5
	p.color_ramp = ramp
	p.set_meta(&"vmax", p.initial_velocity_max)
	p.finished.connect(_give.bind(kind, p))
	return p

## A spike of stone bursting up out of the ground (the ice spike's shape, in rock).
func _rock_spike(pos: Vector3, height: float, width: float, lean := Vector2.ZERO, hold := 0.3) -> void:
	var s := _take(&"rock_spike", _make_ice_spike)
	(s.get_child(0) as MeshInstance3D).material_override = _glow_material([ROCK_MID, ROCK_DARK, ROCK_LIGHT][randi() % 3], false)
	s.position = pos
	s.rotation = Vector3(lean.x, 0.0 if lean != Vector2.ZERO else randf() * TAU, lean.y)
	s.scale = Vector3(width, 0.01, width)
	var t := _tween()
	t.tween_property(s, "scale", Vector3(width, height, width), SPIKE_RISE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(s, "scale", Vector3(width * 0.7, 0.01, width * 0.7), SPIKE_SINK).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.finished.connect(_give.bind(&"rock_spike", s))

## The ground bursting on a tile: a spike (and two small ones leaning out), rubble, a puff of dust. `height` 0 = no spike.
func _earth_tile(c: Vector2i, height: float, lean := Vector2.ZERO, dusty := true) -> void:
	if not battle.grid.has_tile(c):
		return
	var top := stage.cell_top(c)
	_reach(c)
	_flash_tile(c, TREMOR_COLOR, 0.45, 0.7)
	if height > 0.0:
		_rock_spike(top, height, 0.3, lean)
		for k in 2:
			var off := Vector3(randf_range(-0.28, 0.28), 0.0, randf_range(-0.28, 0.28))
			_rock_spike(top + off, height * 0.5, 0.17, Vector2(off.z, -off.x) * 1.2 + lean)
	_earth_fx(&"rubble", top + Vector3(0.0, 0.1, 0.0))
	if dusty:
		_earth_fx(&"dust", top, 0.35)

## A crack across a tile: it darkens, a little rubble kicks up.
func _earth_crack(c: Vector2i) -> void:
	if not battle.grid.has_tile(c):
		return
	_reach(c)
	_flash_tile(c, ROCK_DARK, 0.7, 0.75)
	_flash_tile(c, TREMOR_COLOR, 0.3, 0.45)
	_earth_fx(&"rubble", stage.cell_top(c))

## A rock falling out of the sky onto a tile, tumbling, `delay` s late; it shatters into rubble and dust where it lands.
func _rock_drop(c: Vector2i, size: float, delay := 0.0) -> void:
	if not battle.grid.has_tile(c):
		return
	if delay > 0.0:
		await _wait(delay)
	var top := stage.cell_top(c)
	var rock := MeshInstance3D.new()
	rock.mesh = _box("rock_unit", Vector3.ONE)
	rock.material_override = _glow_material(ROCK_MID, false)
	rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rock.scale = Vector3(size, size * 0.8, size * 0.9)
	rock.rotation = Vector3(randf() * TAU, randf() * TAU, 0.0)
	_fx_root.add_child(rock)
	rock.position = top + Vector3(randf_range(-0.3, 0.3), 2.4, randf_range(-0.3, 0.3))
	_flash_tile(c, ROCK_DARK, 0.3, 0.35)   # its shadow, just before it lands
	var t := _tween().set_parallel(true)
	t.tween_property(rock, "position", top + Vector3(0.0, size * 0.4, 0.0), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(rock, "rotation", rock.rotation + Vector3(2.5, 1.5, 0.0), 0.24)
	await t.finished
	rock.queue_free()
	_earth_tile(c, 0.0)
	_earth_fx(&"rubble", top + Vector3(0.0, 0.2, 0.0), 0.5, true)
	if shake_enabled and size >= 0.45:
		stage.camera_shake(SHAKE_BURST * 0.4, 0.15)

## A rock thrown on an arc from `from` to `to`, tumbling (Pebble Toss, Pebble Shot, Crag Toss).
func _rock_throw(from: Vector3, to: Vector3, size: float, arc: float) -> void:
	var rock := MeshInstance3D.new()
	rock.mesh = _box("rock_unit", Vector3.ONE)
	rock.material_override = _glow_material(ROCK_MID, false)
	rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rock.scale = Vector3(size, size * 0.85, size * 0.9)
	_fx_root.add_child(rock)
	var time := clampf(from.distance_to(to) * 0.06, 0.2, 0.45)
	var t := _tween()
	t.tween_method(func(v: float) -> void:
		rock.position = from.lerp(to, v) + Vector3.UP * sin(PI * v) * arc
		rock.rotation = Vector3(v * 7.0, v * 3.0, 0.0), 0.0, 1.0, time)
	await t.finished
	rock.queue_free()

## A Tremor landing (Battle.tremor_landed), by its skill. -> false for a kind with no look of its own.
func _earth_hit(cells: Array, ability: Ability) -> bool:
	var kind: Variant = ability.get("tremor_kind") if ability != null else null
	cells = cells.filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
	if cells.is_empty() or kind == null:
		return false
	var mid := Vector2.ZERO
	for c: Vector2i in cells:
		mid += Vector2(c)
	mid /= cells.size()
	var centre := Vector2i(roundi(mid.x), roundi(mid.y))
	var hub := stage.cell_top(centre) if battle.grid.has_tile(centre) else stage.cell_top(cells[0])
	if ability.get("archetype") == &"quakebreaker":   # ground, not rock
		return await _ground_hit(cells, kind, hub, centre)
	match kind:
		&"rock_fall":   # a rock falls on each tile
			for i in cells.size():
				_rock_drop(cells[i], 0.55, 0.03 * i)
			await _wait(0.03 * cells.size() + 0.25)
		&"barrage":   # a volley of smaller rocks
			for i in cells.size():
				_rock_drop(cells[i], 0.34, 0.04 * i)
			await _wait(0.04 * cells.size() + 0.25)
		&"ripple", &"thump", &"cairns", &"resonance":   # the ground bursts up in spikes on each tile
			for c: Vector2i in cells:
				_earth_tile(c, 0.6 if kind != &"resonance" else 0.75)
			await _wait(0.12)
		&"upthrust", &"collision":   # it bursts up big, leaning out from the middle; Collision's two waves meet in dust first
			if kind == &"collision":
				_earth_fx(&"dust", hub, 1.4)
				await _wait(0.08)
			for c: Vector2i in cells:
				var out := stage.cell_top(c) - hub
				_earth_tile(c, 0.95 if c == centre else 0.7, _earth_lean(out, 0.4))
			_earth_fx(&"dust", hub, 1.0)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.2)
			await _wait(0.12)
		&"fan", &"wavefront", &"counter_tide", &"echo":   # a heave runs over the ground: low stone, dust, rubble
			for c: Vector2i in cells:
				_earth_tile(c, 0.32, _earth_lean(stage.cell_top(c) - hub, 0.5))
			await _wait(0.1)
		&"closing":   # the closing ring heaves; its centre, struck last and hardest, bursts
			for c: Vector2i in cells:
				_earth_tile(c, 0.85 if cells.size() == 1 else 0.35, _earth_lean(hub - stage.cell_top(c), 0.4))
			if cells.size() == 1 and shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.8, 0.25)
			await _wait(0.1)
		&"creep", &"drag_fault":   # a crack runs on
			for c: Vector2i in cells:
				_earth_crack(c)
				_rock_spike(stage.cell_top(c), 0.22, 0.2)
			await _wait(0.08)
		&"knock":   # the ring rises
			for c: Vector2i in cells:
				_earth_tile(c, 0.5, Vector2.ZERO, false)
			await _wait(0.1)
		&"stone_storm":   # stones whirl round the caster and batter the tiles
			_earth_fx(&"whirl", hub, 1.1)
			for c: Vector2i in cells:
				_earth_tile(c, 0.0, Vector2.ZERO, false)
			await _wait(0.12)
		&"dive":   # it bursts out of the ground: a crown of spikes and a ring of dust
			for c: Vector2i in cells:
				_earth_tile(c, 0.5, _earth_lean(stage.cell_top(c) - hub, 0.5))
			_rock_spike(hub, 1.1, 0.38)
			for k in 6:
				var a := TAU * float(k) / 6.0
				var off := Vector3(cos(a), 0.0, sin(a)) * 0.36
				_rock_spike(hub + off, 0.65, 0.2, _earth_lean(off, 0.55))
			_earth_fx(&"dust", hub, 1.2)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.3)
			await _wait(0.12)
		&"boulder", &"millrace", &"slab", &"tread", &"slab_ride":   # a heavy thing smashes through: rubble and dust, no spikes
			for c: Vector2i in cells:
				_earth_tile(c, 0.0)
				_earth_fx(&"rubble", stage.cell_top(c) + Vector3(0.0, 0.25, 0.0), 0.5, kind == &"boulder")
			if kind == &"boulder" and shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.3)
			await _wait(0.1)
		_:
			return false
	return true

# --- The Quakebreaker's ground, unlike the Earthshaper's rock (owner, 2026-11-16: "earthshaper the theme is rock, quakebreaker
# the theme is ground, so very different"): no stone spikes and no rocks. The ground itself heaves up and drops back, cracks
# open, clods of soil fly, shock rings and dust roll out over it.
const SOIL := Color(0.4, 0.3, 0.2)
const SOIL_DARK := Color(0.24, 0.17, 0.11)
const SOIL_TOP := Color(0.47, 0.42, 0.24)   # the turf on top of a heaved slab of ground

## The ground of a tile heaving: a slab of earth bulges up out of it by `amount`, `delay` s late, and drops back with a
## bounce, throwing clods; `amount` below 0 sinks it instead.
func _ground_heave(c: Vector2i, amount: float, delay := 0.0, hold := 0.06) -> void:
	if not battle.grid.has_tile(c):
		return
	if delay > 0.0:
		await _wait(delay)
	var top := stage.cell_top(c)
	var slab := Node3D.new()
	for k in 2:   # the soil, and the turf on it
		var mi := MeshInstance3D.new()
		mi.mesh = _box("ground_slab" if k == 0 else "ground_turf", Vector3(0.94, 0.3, 0.94) if k == 0 else Vector3(0.96, 0.05, 0.96))
		mi.position = Vector3(0.0, -0.15 if k == 0 else 0.0, 0.0)
		mi.material_override = _glow_material(SOIL if k == 0 else SOIL_TOP, false)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slab.add_child(mi)
	_fx_root.add_child(slab)
	slab.position = top + Vector3(0.0, -0.02, 0.0)
	slab.rotation = Vector3(randf_range(-0.08, 0.08), 0.0, randf_range(-0.08, 0.08))   # it tips a little as it heaves
	_reach(c)
	_flash_tile(c, SOIL_DARK, 0.5, 0.6)
	var t := _tween()
	t.tween_property(slab, "position:y", top.y + amount, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(slab, "position:y", top.y - 0.02 - absf(amount) * 0.15, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(slab, "position:y", top.y - 0.02, 0.08)
	await t.finished
	slab.queue_free()
	_earth_fx(&"clods", top + Vector3(0.0, 0.05, 0.0), 0.5, absf(amount) > 0.3)
	_earth_fx(&"dust", top, 0.3)

## A shock rolling out over the ground from `at`: a dust ring and a low ring of force.
func _ground_shock(at: Vector3, radius: float) -> void:
	_ring(at, DUST, 0.3, radius, 0.4)
	_ring(at, SOIL_DARK, 0.2, radius * 0.75, 0.3)
	_earth_fx(&"dust", at, maxf(radius * 0.6, 0.4))

## The ground of a tile shuddering side to side, `time` s (Rattle, Resonance Trap's buzz).
func _ground_jitter(c: Vector2i, time := 0.25, lift := 0.06) -> void:
	if not battle.grid.has_tile(c):
		return
	var top := stage.cell_top(c)
	var slab := _ground_slab(top + Vector3(0.0, lift, 0.0))
	_reach(c)
	var t := _tween()
	var n := 6
	for k in n:
		var off := Vector3(randf_range(-0.07, 0.07), 0.0, randf_range(-0.07, 0.07))
		t.tween_property(slab, "position", top + Vector3(0.0, lift * (1.0 - float(k) / n), 0.0) + off, time / n)
	await t.finished
	slab.queue_free()
	_earth_fx(&"dust", top, 0.3)

## A slab of the tile's ground (soil with turf on it) at `at`, for a heave or a jitter to move.
func _ground_slab(at: Vector3) -> Node3D:
	var slab := Node3D.new()
	for k in 2:
		var mi := MeshInstance3D.new()
		mi.mesh = _box("ground_slab" if k == 0 else "ground_turf", Vector3(0.94, 0.3, 0.94) if k == 0 else Vector3(0.96, 0.05, 0.96))
		mi.position = Vector3(0.0, -0.15 if k == 0 else 0.0, 0.0)
		mi.material_override = _glow_material(SOIL if k == 0 else SOIL_TOP, false)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slab.add_child(mi)
	_fx_root.add_child(slab)
	slab.position = at
	return slab

## A rolling wave of ground over `cells` in order, `step` s apart: each tile heaves and throws its clods forward (`fwd`).
func _ground_roll(cells: Array, step: float, amount: float, fwd: Vector3) -> void:
	for c: Vector2i in cells:
		if battle.grid.has_tile(c):
			_ground_heave(c, amount)
			_earth_fx(&"clods", stage.cell_top(c) + fwd * 0.3 + Vector3(0.0, 0.1, 0.0))
		await _wait(step)

## A crack opening across a tile: it darkens deep, soil kicks up along it, a line of dust.
func _ground_crack(c: Vector2i) -> void:
	if not battle.grid.has_tile(c):
		return
	_reach(c)
	_flash_tile(c, SOIL_DARK, 0.9, 0.9)
	_earth_fx(&"clods", stage.cell_top(c))
	_earth_fx(&"dust", stage.cell_top(c), 0.2)

## A Quakebreaker cast that hits nothing yet (a wave, a charge, a tunnel, Skew, Cut Short, Late Bell): its tiles light faintly
## as the telegraph, the caster stamps, a shock rolls out from its feet, then the skill's own start:
##   a wave or charge: a crack runs from the caster's feet toward the aim;  Dive: it sinks into a pit of churned soil;
##   Excavation, Shaft: a hole opens at each end;  Skew: dust drifts across the tremor the way it is pushed;  Cut Short: a
##   sharp jolt over the tremor;  Late Bell: slow rings toll out over it, one after another.
func _stage_ground_cast(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability) -> void:
	var cells: Array[Vector2i] = battle.aim_cells(user, ability, cell)
	var telegraph: Array[MeshInstance3D] = []
	if not cells.is_empty():
		telegraph = _telegraph(cells, TREMOR_COLOR, SPELL_WINDUP)
	var circle := _magic_circle(origin, TREMOR_COLOR, SPELL_WINDUP * 0.7 + 0.2)
	_cast_pose(user, TREMOR_COLOR)
	await _wait(SPELL_WINDUP * 0.5)
	_squash(user, SQUASH_CROUCH, 0.06, 0.2)   # it stamps
	_ground_shock(origin, 0.9)
	await _wait(SPELL_WINDUP * 0.2)
	_fade_out_free(circle, 0.15, &"circle")
	var kind: Variant = ability.get("tremor_kind")
	var tremor: Array = battle.own_tremor(user) if battle.has_method("own_tremor") else []
	match kind:
		&"dive":
			_ground_heave(user.cell, -0.2, 0.0, 0.2)
			_ring(origin, SOIL_DARK, 0.9, 0.15, 0.3)
			_earth_fx(&"clods", origin + Vector3(0.0, 0.1, 0.0), 0.5, true)
		&"excavation", &"shaft":
			for c: Vector2i in [user.cell, cell]:
				_flash_tile(c, SOIL_DARK, 1.0, 0.95)
				_ring(stage.cell_top(c), SOIL_DARK, 0.7, 0.2, 0.3)
				_earth_fx(&"clods", stage.cell_top(c), 0.5, true)
		&"skew":
			var d := Vector3(Grid.base(cell).x - Grid.base(user.cell).x, 0.0, cell.y - user.cell.y).normalized()
			for c: Vector2i in tremor:
				_earth_fx(&"dust", stage.cell_top(c) + d * 0.3, 0.25)
				_flash_tile(c, DUST, 0.5, 0.45)
		&"cut_short":
			for c: Vector2i in tremor:
				_ground_heave(c, 0.12, 0.0, 0.0)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.5, 0.15)
		&"late_bell":
			for k in 3:   # the bell tolls: slow rings over the tremor
				_ring(stage.cell_top(cell) if battle.grid.has_tile(cell) else origin, DUST, 0.3, 1.6, 0.6)
				await _wait(0.18)
		_:
			if battle.grid.has_tile(cell) and cell != user.cell:   # a crack runs out toward the aim
				for c: Vector2i in SpellGeo.line(user.cell, cell).slice(1, 3):
					_ground_crack(c)
					await _wait(0.05)
	impact.emit()   # the cast lands: what it moved moves now
	for q in telegraph:
		_fade_out_free(q, 0.3, &"quad")
	await _wait(0.2)

## A Quakebreaker landing, skill by skill: each its own way of moving the ground. -> false for a kind with no look of its own.
##   Fan Quake: cracks fan out ahead, the ground lifting low behind them;  Wavefront: a shock ring spreads, the tiles rippling
##   under it;  Counter-Tide: a rolling wave of ground, clods thrown forward off its crest;  Closing Fault: cracks close in,
##   and the centre caves into a pit, then bursts up;  Resonance Trap: the column buzzes, shuddering;  Creeping Fault, Drag
##   Fault: a crack runs on;  Collision Waves: two rolls meet and the plus bursts up;  Thump: one heavy jump of the plus;
##   Bedrock Knock: the ring rises and stands;  Echo Quake: the old quake again, in a double shock, fainter;  Dive: the ground
##   bursts up where it comes out;  Heavy Tread: a crater at each step;  Slide: a furrow ploughed behind it.
func _ground_hit(cells: Array, kind: Variant, hub: Vector3, centre: Vector2i) -> bool:
	match kind:
		&"fan":
			for c: Vector2i in cells:
				_ground_crack(c)
				_ground_heave(c, 0.14, 0.05)
			await _wait(0.12)
		&"wavefront":
			var r := 0.0
			for c: Vector2i in cells:
				r = maxf(r, Vector2(stage.cell_top(c).x - hub.x, stage.cell_top(c).z - hub.z).length())
			_ring(hub, DUST, maxf(r - 0.6, 0.2), r + 0.5, 0.3)
			for c: Vector2i in cells:
				_ground_heave(c, 0.12, 0.0, 0.02)
			await _wait(0.12)
		&"counter_tide":
			for c: Vector2i in cells:   # one tile a tick: the crest rolls on, clods thrown ahead
				var top := stage.cell_top(c)
				_ground_heave(c, 0.32, 0.0, 0.04)
				_earth_fx(&"clods", top + Vector3(0.0, 0.25, 0.0), 0.5, true)
				_ring(top, DUST, 0.2, 0.7, 0.25)
			await _wait(0.12)
		&"closing":
			if cells.size() == 1:   # the centre: it caves in, then bursts up
				var c: Vector2i = cells[0]
				_ground_heave(c, -0.22, 0.0, 0.12)
				_ring(stage.cell_top(c), SOIL_DARK, 0.9, 0.2, 0.2)
				await _wait(0.28)
				_ground_heave(c, 0.6, 0.0, 0.08)
				_ground_shock(stage.cell_top(c), 1.8)
				_earth_fx(&"clods", stage.cell_top(c) + Vector3(0.0, 0.2, 0.0), 0.5, true)
				if shake_enabled:
					stage.camera_shake(SHAKE_BURST, 0.3)
			else:
				for c: Vector2i in cells:
					_ground_crack(c)
				_ring(hub, SOIL_DARK, 2.0, 1.0, 0.3)
			await _wait(0.12)
		&"resonance":
			for c: Vector2i in cells:
				_ground_jitter(c, 0.3, 0.08)
				_ring(stage.cell_top(c), DUST, 0.1, 0.6, 0.2)
				_ring(stage.cell_top(c), DUST, 0.1, 0.6, 0.35)
			await _wait(0.3)
		&"creep", &"drag_fault":
			for c: Vector2i in cells:
				_ground_crack(c)
			await _wait(0.08)
		&"collision":
			var arms: Array = cells.filter(func(c: Vector2i) -> bool: return c != centre)
			for c: Vector2i in arms:   # the two rolls arrive from the sides
				_ground_heave(c, 0.25, 0.0, 0.03)
			await _wait(0.1)
			_ground_heave(centre, 0.6, 0.0, 0.08)
			_ground_shock(hub, 1.5)
			_earth_fx(&"clods", hub + Vector3(0.0, 0.2, 0.0), 0.5, true)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.7, 0.25)
			await _wait(0.12)
		&"thump":
			for c: Vector2i in cells:
				_ground_heave(c, 0.4 if c == centre else 0.28, 0.0, 0.02)
			_ground_shock(hub, 1.1)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.2)
			await _wait(0.12)
		&"knock":
			for c: Vector2i in cells:
				_ground_heave(c, 0.24, 0.0, 0.35)
			await _wait(0.12)
		&"echo":   # the old quake again: a fainter heave and a doubled shock ring, an echo
			for c: Vector2i in cells:
				_ground_heave(c, 0.16)
			_ring(hub, DUST, 0.3, 1.6, 0.35)
			await _wait(0.12)
			_ring(hub, DUST, 0.3, 1.3, 0.35)
		&"dive":
			for c: Vector2i in cells:
				_ground_heave(c, 0.55 if c == centre else 0.35)
			_ground_shock(hub, 1.8)
			_earth_fx(&"clods", hub + Vector3(0.0, 0.1, 0.0), 0.5, true)
			_earth_fx(&"dust", hub, 1.0)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.3)
			await _wait(0.12)
		&"tread":   # each step leaves a crater
			for c: Vector2i in cells:
				_ground_heave(c, -0.12, 0.0, 0.1)
				_earth_fx(&"dust", stage.cell_top(c), 0.4)
				_earth_fx(&"clods", stage.cell_top(c))
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.3, 0.12)
			await _wait(0.1)
		&"slide":   # a furrow ploughed behind the unit
			for c: Vector2i in cells:
				_flash_tile(c, SOIL_DARK, 0.7, 0.7)
				_earth_fx(&"clods", stage.cell_top(c))
				_reach(c)
			await _wait(0.08)
		_:   # Tremor Pulse and the rest: a low ripple
			for c: Vector2i in cells:
				_ground_heave(c, 0.1, randf() * 0.05, 0.0)
			await _wait(0.12)
	return true

## The Quakebreaker's direct skills, in ground: the caster stamps and a shock rolls out from its feet, then
##   Rattle: the whole 3x3 jumps;  Sink: the ground under the target drops away;  a channel (Tremor Pulse, Fault Field): cracks
##   open over its tiles, from the aim out;  a hit with no look of its own: the ground heaves under each target;
##   an ally buff (Settle Down, Hourglass Armor): the ground ripples out from under the ally.
func _stage_ground(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	var circle := _magic_circle(origin, TREMOR_COLOR, SPELL_WINDUP * 0.7 + 0.2)
	_cast_pose(user, TREMOR_COLOR)
	await _wait(SPELL_WINDUP * 0.5)
	_squash(user, SQUASH_CROUCH, 0.06, 0.2)   # it stamps
	_ground_shock(origin, 0.9)
	await _wait(SPELL_WINDUP * 0.2)
	_fade_out_free(circle, 0.15, &"circle")
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var top := stage.cell_top(cell) if battle.grid.has_tile(cell) else origin
	match id:
		&"rattle":
			for x in range(-1, 2):
				for y in range(-1, 2):
					_ground_heave(cell + Vector2i(x, y), 0.3, randf() * 0.05)
			_ground_shock(top, 1.6)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.8, 0.3)
		&"sink":
			_ground_heave(cell, -0.25, 0.0, 0.25)
			_ring(top, SOIL_DARK, 0.8, 0.2, 0.3)   # the ground draws in under it
			var v := battle.unit_at(cell)
			if v != null and stage.has_unit(v):
				_squash(v, SQUASH_CROUCH, 0.1, 0.3)
			await _wait(0.12)
		_:
			if int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) > 0:
				var cells: Array = battle.aim_cells(user, ability, cell)
				if cells.is_empty():
					cells = [cell]
				for ring: Array in _brand_rings(cells, cell):
					for c: Vector2i in ring:
						_flash_tile(c, SOIL_DARK, 0.6, 0.6)   # cracks open over the field
						_earth_fx(&"clods", stage.cell_top(c))
					await _wait(0.05)
				_ground_shock(top, 1.2)
			elif ability.damage_dice != "" and ability.get("heals") != true:
				for r: Dictionary in results:
					var u: Unit = r["unit"]
					if stage.has_unit(u):
						_ground_heave(u.cell, 0.3)
				_ground_shock(top, 1.0)
			else:
				var allies: Array = results.map(func(r: Dictionary) -> Unit: return r["unit"])
				if allies.is_empty() and battle.unit_at(cell) != null:
					allies = [battle.unit_at(cell)]
				for u: Unit in allies:
					if stage.has_unit(u):
						var at := stage.cell_top(u.cell)
						_ground_shock(at, 0.8)
						_ring(at, SOIL_TOP, 0.9, 0.3, 0.35)   # the ground settles in round it
	impact.emit()
	await _wait(0.15)

# --- The Thunderer: lightning, one look per skill (owner, 2026-11-16: "next is tempest skills"). A bolt is a jagged line of
# thin segments that flashes, flickers once and is gone; sparks spit where it lands. Colours stay under the watercolor
# pass's paper brightness (gbc_watercolor.gdshader, paper_luma 0.88). Owner, 2026-11-16: storm light, not the generic
# electric yellow: violet first (the bolts, the hits), white second (the thin bolt beside each, the crackle, the sparks; as
# near white as the paper cut-off allows), dark blue third (the forks, jumps, links, cages and rings).
const BOLT_VIOLET := Color(0.56, 0.36, 0.95)   # primary
const BOLT_CORE := Color(0.82, 0.8, 0.97)   # secondary: white, luma ~0.81
const BOLT_DARK := Color(0.18, 0.24, 0.62)   # tertiary: dark storm blue
const BOLT_WIDTH := 0.09   # every bolt this thick, one width for all (owner, 2026-11-16: thicker, then "consistent")
const THUNDER_SKY := 3.6   # how high a bolt from the sky starts over the tile

## A bolt of lightning from `from` to `to`: `segs` jagged segments, `width` thick, showing `life` s with one flicker.
func _lightning(from: Vector3, to: Vector3, color := BOLT_VIOLET, width := 0.05, segs := 7, life := 0.16, jag := 0.22) -> void:
	_lightning_pts(_jagged(from, to, segs, jag), color, width, life)

## Points from `from` to `to` in `segs` jagged steps, `jag` off the line.
func _jagged(from: Vector3, to: Vector3, segs: int, jag: float) -> Array[Vector3]:
	var pts: Array[Vector3] = [from]
	var along := to - from
	var side := along.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var up := side.cross(along).normalized() if along.length() > 0.01 else Vector3.UP
	for i in range(1, segs):
		var f := float(i) / segs
		pts.append(from + along * f + side * randf_range(-jag, jag) + up * randf_range(-jag, jag) * 0.6)
	pts.append(to)
	return pts

## Draws lightning through `pts`, `width` thick, showing `life` s with one flicker (`flickers` more for a pulsing arc).
## Every bolt is drawn BOLT_WIDTH thick, whatever `width` it asks for (owner, 2026-11-16: "the thickness be consistent");
## `core` draws the thinner white core inside a beam.
func _lightning_pts(pts: Array[Vector3], color: Color, width: float, life: float, flickers := 1, core := false) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg_len := a.distance_to(b)
		if seg_len < 0.001:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = _box("bolt_seg", Vector3(1.0, 1.0, 1.0))
		mi.material_override = _glow_material(color, false)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		var mid := (a + b) * 0.5
		if absf((b - a).normalized().dot(Vector3.UP)) < 0.99:
			mi.look_at_from_position(mid, b, Vector3.UP)
		else:
			mi.position = mid
			mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		var w := BOLT_WIDTH * (0.5 if core else 1.0)
		mi.scale = Vector3(w, w, seg_len)
	var t := _tween()
	for k in flickers:
		t.tween_interval(life * 0.45 / flickers)
		t.tween_callback(func() -> void: root.visible = false)
		t.tween_interval(0.04)
		t.tween_callback(func() -> void: root.visible = true)
	t.tween_interval(life * 0.4)
	t.tween_callback(root.queue_free)

## A bolt with side branches: `branches` short thin offshoots off its body, in dark blue.
func _lightning_branched(from: Vector3, to: Vector3, color: Color, width: float, branches := 4, life := 0.2) -> void:
	var pts := _jagged(from, to, 9, 0.25)
	_lightning_pts(pts, color, width, life)
	for k in branches:
		var i := randi_range(2, pts.size() - 2)
		var a: Vector3 = pts[i]
		var away := (to - from).normalized().rotated(Vector3.UP, randf_range(-1.2, 1.2)) * randf_range(0.4, 0.9) + Vector3(0.0, randf_range(-0.3, 0.2), 0.0)
		_lightning_pts(_jagged(a, a + away, 4, 0.12), BOLT_DARK, width * 0.45, life * 0.8)

## An arc bowing up between two points, `sag` high at its middle; `pulses` flickers (a held current).
func _lightning_arc(from: Vector3, to: Vector3, sag: float, color: Color, width: float, life := 0.22, pulses := 1) -> void:
	var pts: Array[Vector3] = []
	var n := 12
	for i in n + 1:
		var f := float(i) / n
		var p := from.lerp(to, f) + Vector3.UP * sin(PI * f) * sag
		if i > 0 and i < n:
			p += Vector3(randf_range(-0.08, 0.08), randf_range(-0.08, 0.08), randf_range(-0.08, 0.08))
		pts.append(p)
	_lightning_pts(pts, color, width, life, pulses)

## Lightning coiling round the straight line from `from` to `to`, `turns` times, `radius` out (Winding Bolt, Far Bolt's wrap).
func _lightning_spiral(from: Vector3, to: Vector3, turns: float, radius: float, color: Color, width: float, life := 0.2) -> void:
	var along := to - from
	var side := along.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var up := side.cross(along).normalized()
	var pts: Array[Vector3] = []
	var n := int(turns * 10.0) + 2
	for i in n + 1:
		var f := float(i) / n
		var a := f * turns * TAU
		pts.append(from + along * f + (side * cos(a) + up * sin(a)) * radius * sin(PI * minf(f * 1.6, 1.0)))
	_lightning_pts(pts, color, width, life)

## A straight beam, thick, with a white core inside (Far Bolt, Lightning Rod).
func _beam(from: Vector3, to: Vector3, width: float, life := 0.22) -> void:
	_lightning_pts([from, to] as Array[Vector3], BOLT_VIOLET, width, life)
	_lightning_pts([from, to] as Array[Vector3], BOLT_CORE, width, life * 0.9, 1, true)

## A glow of light swelling and fading at `pos` where lightning bites.
func _glow_ball(pos: Vector3, size: float, color := BOLT_VIOLET) -> void:
	var p := _take(&"orb", _make_projectile.bind(false))
	p.transform = Transform3D(Basis.IDENTITY, pos)
	var body := p.get_child(0) as MeshInstance3D
	body.material_override = _glow_material(color, false)
	body.scale = Vector3.ONE * size * 0.4
	var t := _tween()
	t.tween_property(body, "scale", Vector3.ONE * size, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(body, "scale", Vector3.ONE * 0.05, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.finished.connect(func() -> void:
		body.scale = Vector3.ONE
		_give(&"orb", p))

## Sparks spitting off a point where lightning lands.
func _sparks(pos: Vector3, big := false) -> void:
	var p := _take(&"sparks", _make_sparks) as CPUParticles3D
	p.position = pos
	p.initial_velocity_max = 6.0 if big else 4.2
	p.restart()
	p.emitting = true

func _make_sparks() -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 18
	p.lifetime = 0.3
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 4.2
	p.gravity = Vector3(0.0, -6.0, 0.0)
	p.mesh = _box("spark_cube", Vector3(0.03, 0.03, 0.09))
	p.particle_flag_align_y = true
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([BOLT_CORE, Color(BOLT_VIOLET, 0.0)])
	p.color_ramp = ramp
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.finished.connect(_give.bind(&"sparks", p))
	return p

## A storm cloud that gathers, hangs `life` s and thins away wherever a bolt comes out of the sky (owner, 2026-11-16: any
## lightning from a cast has its cloud; never over the caster). `size` 1 = a tile across.
func _storm_puff(pos: Vector3, size := 1.0, life := 0.9) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = int(18 * size) + 6
	p.lifetime = life
	p.explosiveness = 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.45, 0.08, 0.45) * size
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 0.05
	p.initial_velocity_max = 0.25
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 2.0 * size
	p.scale_amount_max = 3.2 * size
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.4))
	grow.add_point(Vector2(0.3, 1.0))
	grow.add_point(Vector2(1.0, 0.8))
	p.scale_amount_curve = grow
	p.mesh = _box("flame_cube", Vector3(0.1, 0.1, 0.1))
	var cr := Gradient.new()
	cr.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	cr.colors = PackedColorArray([Color(BOLT_DARK, 0.0), Color(BOLT_DARK, 0.9), Color(0.14, 0.12, 0.3, 0.0)])
	p.color_ramp = cr
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fx_root.add_child(p)
	p.position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)
	for k in 2:   # it flickers inside
		get_tree().create_timer((0.1 + 0.25 * k) / _spd()).timeout.connect(func() -> void:
			if is_instance_valid(p):
				_lightning(pos + Vector3(randf_range(-0.4, 0.4), 0.0, randf_range(-0.4, 0.4)) * size,
						pos + Vector3(randf_range(-0.4, 0.4), 0.08, randf_range(-0.4, 0.4)) * size, BOLT_DARK, 0.02, 4, 0.08, 0.08))

## Lightning striking a tile from the sky: a thick bolt down, a thin one beside it, sparks and a flash ring.
func _sky_strike(c: Vector2i, big := false) -> void:
	if not battle.grid.has_tile(c):
		return
	var top := stage.cell_top(c)
	var high := top + Vector3(randf_range(-0.4, 0.4), THUNDER_SKY, randf_range(-0.4, 0.4))
	_storm_puff(high + Vector3(0.0, 0.1, 0.0), 1.3 if big else 1.0, 0.8)   # it comes out of a cloud
	_lightning(high, top, BOLT_VIOLET, 0.09 if big else 0.06, 9, 0.2, 0.35)
	_lightning(high + Vector3(0.2, 0.0, -0.1), top + Vector3(0.15, 0.0, 0.1), BOLT_CORE, 0.03, 7, 0.14, 0.3)
	_sparks(top + Vector3(0.0, 0.1, 0.0), big)
	_ring(top, BOLT_DARK, 0.1, 0.9 if big else 0.6, 0.25)
	_flash_tile(c, BOLT_VIOLET, 0.3, 0.8)

## The Thunderer's skills, each a different shape of lightning (owner, 2026-11-16: "it still looks the same"); the hits land
## after, in the impacts:
##   Far Bolt: a straight beam with a white core, a thin bolt coiling round it;  Carom: the bolt runs its real bounce path,
##   flaring at each wall it bounces off;  Trident: its three legs, each turn splitting in a little three-pronged fork;
##   Winding Bolt: a bolt corkscrewing along its legs;  Forked Lightning: a branching bolt, forks branching off it again;
##   Eyewall: a ring of strikes from the sky at once round a calm glowing eye;  Arc Jump: arcs leaping up and over unit to
##   unit, a glow on each, thinner each jump;  Crescendo: straight beams to every one at once, thicker each, a big glow;
##   Bridge: a high arch from the target to its fellow, current skittering along the ground under it;  Rebound: a bolt in, a
##   flare as it turns, a bolt out;  Thunderclap: a strike from the sky, a flash and thunder rings;  Lightning Rod: a bolt,
##   then a straight rod of light from the sky onto it;  Linked Current: a sagging arc between the two, pulsing;  Tuning
##   Fork: two parallel bolts, a fork's prongs, then humming rings;  Faraday Veil: a cage of arcs;  the board skills: their
##   own casts;  the rest: a branching bolt.
func _stage_thunder(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	var circle := _magic_circle(origin, BOLT_VIOLET, SPELL_WINDUP * 0.7 + 0.2)
	_cast_pose(user, BOLT_VIOLET)
	var hand := stage.unit_chest(user) + Vector3(0.0, 0.25, 0.0)
	_sparks(hand)   # it crackles in the hand as it gathers
	await _wait(SPELL_WINDUP * 0.35)
	_lightning(hand + Vector3(-0.15, -0.2, 0.0), hand + Vector3(0.15, 0.15, 0.0), BOLT_CORE, 0.025, 4, 0.1, 0.1)
	await _wait(SPELL_WINDUP * 0.35)
	_fade_out_free(circle, 0.15, &"circle")
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var victims: Array = []
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if stage.has_unit(u):
			victims.append(u)
	var top := stage.cell_top(cell) if battle.grid.has_tile(cell) else hand
	var first: Vector3 = stage.unit_chest(victims[0]) if not victims.is_empty() else top + Vector3(0.0, 0.5, 0.0)
	var lift := Vector3(0.0, 0.5, 0.0)
	match id:
		&"far_bolt":
			_beam(hand, first, 0.07)
			_lightning_spiral(hand, first, 3.0, 0.14, BOLT_DARK, 0.02)
			_glow_ball(first, 0.9)
			_sparks(first, true)
		&"carom":   # its real path, bouncing off walls
			var d := Battle.dir8(Grid.offset(cell, user.cell))
			var path: Array = battle.carom_path(user.cell, d, 8, 2)
			var pts: Array[Vector3] = [hand]
			var last := Vector2i.ZERO
			var prev := user.cell
			for c: Vector2i in path:
				var step := c - prev
				if last != Vector2i.ZERO and step != last:   # it bounced here
					_glow_ball(stage.cell_top(prev) + lift, 0.5, BOLT_CORE)
					_sparks(stage.cell_top(prev) + lift)
				last = step
				prev = c
				pts.append(stage.cell_top(c) + lift + Vector3(randf_range(-0.06, 0.06), randf_range(-0.05, 0.05), randf_range(-0.06, 0.06)))
			if pts.size() > 1:
				_lightning_pts(pts, BOLT_VIOLET, 0.05, 0.26)
			for u: Unit in victims:
				_sparks(stage.unit_chest(u))
		&"trident", &"winding_bolt":   # along its drawn legs
			var ends: Array[Vector3] = [hand]
			for c in battle.aim_path:
				if c is Vector2i and battle.grid.has_tile(c):
					ends.append(stage.cell_top(c) + lift)
			if ends.size() < 2:
				ends.append(first)
			for i in ends.size() - 1:
				if id == &"winding_bolt":
					_lightning_spiral(ends[i], ends[i + 1], 2.0, 0.16, BOLT_VIOLET, 0.04)
					_lightning(ends[i], ends[i + 1], BOLT_CORE, 0.02, 6, 0.16, 0.08)
				else:
					_lightning(ends[i], ends[i + 1], BOLT_VIOLET, 0.05, 6, 0.2, 0.12)
					var fwd := (ends[i + 1] - ends[i]).normalized()
					for a: float in [-0.6, 0.0, 0.6]:   # a little trident at the turn
						_lightning(ends[i + 1], ends[i + 1] + fwd.rotated(Vector3.UP, a) * 0.45, BOLT_DARK, 0.025, 3, 0.18, 0.05)
				await _wait(0.04)
			for u: Unit in victims:
				_sparks(stage.unit_chest(u))
		&"forked_lightning":
			_lightning_branched(hand, first, BOLT_VIOLET, 0.07, 5)
			_glow_ball(first, 0.7)
			await _wait(0.06)
			for u: Unit in victims.slice(1):   # the forks fan out behind it, and branch again
				_lightning_branched(first, stage.unit_chest(u), BOLT_DARK, 0.04, 2, 0.18)
				_sparks(stage.unit_chest(u))
		&"eyewall":
			_glow_ball(top + lift, 0.7, BOLT_DARK)   # the calm eye
			_ring(top, BOLT_DARK, 1.6, 1.2, 0.35)
			for u: Unit in victims:   # the wall: all at once
				_sky_strike(u.cell)
		&"arc_jump":   # arcs leap up and over, unit to unit, thinner each jump
			var prev := hand
			var w := 0.07
			for u: Unit in victims:
				var to := stage.unit_chest(u)
				_lightning_arc(prev, to, 0.35 + prev.distance_to(to) * 0.12, BOLT_VIOLET if prev == hand else BOLT_DARK, w, 0.18)
				_glow_ball(to, 0.5)
				_sparks(to)
				prev = to
				w *= 0.7
				await _wait(0.09)
		&"crescendo":   # every jump at once, straight, thicker each one, ending in a big glow
			var prev := hand
			var w := 0.04
			for u: Unit in victims:
				var to := stage.unit_chest(u)
				_beam(prev, to, w)
				_sparks(to, true)
				prev = to
				w *= 1.35
			_glow_ball(prev, 1.2)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.2)
		&"bridge":   # a high arch across, current skittering on the ground beneath
			if victims.size() >= 2:
				var a := stage.unit_chest(victims[0])
				var b := stage.unit_chest(victims[-1])
				_lightning(hand, a, BOLT_VIOLET, 0.05, 7, 0.18)
				await _wait(0.05)
				_lightning_arc(a, b, 1.2, BOLT_VIOLET, 0.06, 0.26)
				for u: Unit in victims.slice(1, victims.size() - 1):
					var g := stage.cell_top(u.cell) + Vector3(0.0, 0.08, 0.0)
					_lightning(g - Vector3(0.4, 0.0, 0.0), g + Vector3(0.4, 0.0, 0.0), BOLT_DARK, 0.025, 5, 0.2, 0.1)
					_sparks(stage.unit_chest(u))
			else:
				_lightning(hand, first, BOLT_VIOLET, 0.06, 8, 0.18)
		&"rebound":
			_lightning(hand, first, BOLT_VIOLET, 0.07, 8, 0.18)
			_glow_ball(first, 0.6, BOLT_CORE)   # the turn
			await _wait(0.06)
			var out := first + (first - hand).normalized() * 1.6
			if victims.size() > 1:
				out = stage.unit_chest(victims[1])
			_lightning(first, out, BOLT_DARK, 0.05, 7, 0.16)
		&"lightning_rod":
			_lightning(hand, first, BOLT_VIOLET, 0.05, 8, 0.16)
			await _wait(0.1)
			if not victims.is_empty():   # a rod of light straight down from the sky onto it
				var at := stage.cell_top(victims[0].cell)
				_storm_puff(at + Vector3(0.0, THUNDER_SKY + 0.1, 0.0), 1.2, 0.8)   # out of a cloud
				_beam(at + Vector3(0.0, THUNDER_SKY, 0.0), at, 0.09, 0.26)
				_glow_ball(at + Vector3(0.0, 0.3, 0.0), 0.8)
				_ring(at, BOLT_DARK, 0.1, 1.0, 0.3)
		&"linked_current":
			_lightning(hand, first, BOLT_VIOLET, 0.05, 8, 0.16)
			if not victims.is_empty():
				var v: Unit = victims[0]
				var near: Unit = null
				for u: Unit in battle.units:
					if u != v and u.is_alive() and u.side == v.side and stage.has_unit(u) and (near == null or Grid.distance(u.cell, v.cell) < Grid.distance(near.cell, v.cell)):
						near = u
				if near != null:
					await _wait(0.06)
					_lightning_arc(first, stage.unit_chest(near), -0.3, BOLT_DARK, 0.04, 0.5, 3)   # a sagging link, pulsing
		&"tuning_fork":
			var side := (first - hand).cross(Vector3.UP).normalized() * 0.12
			_lightning(hand + side, first + side, BOLT_VIOLET, 0.04, 7, 0.2, 0.08)   # two prongs
			_lightning(hand - side, first - side, BOLT_VIOLET, 0.04, 7, 0.2, 0.08)
			if not victims.is_empty():
				for k in 3:   # it hums
					_ring(stage.cell_top(victims[0].cell), BOLT_DARK, 0.2, 0.9, 0.3)
					await _wait(0.07)
		&"faraday_veil":
			var allies: Array = victims
			if allies.is_empty():
				for u: Unit in battle.units:
					if u.side == user.side and u.is_alive() and stage.has_unit(u) and Grid.distance(u.cell, cell) <= maxi(ability.area_radius, 1):
						allies.append(u)
			for u: Unit in allies:
				var at := stage.unit_rest(u) + Vector3(0.0, 0.6, 0.0)
				for k in 4:   # a cage of arcs round it
					var a := TAU * float(k) / 4.0
					_lightning_arc(at + Vector3(cos(a), -0.55, sin(a)) * 0.42, at + Vector3(cos(a + PI * 0.5), -0.55, sin(a + PI * 0.5)) * 0.42, 1.0, BOLT_DARK, 0.022, 0.32)
				_ring(stage.unit_rest(u), BOLT_DARK, 0.6, 0.35, 0.3)
		&"storm_cell":   # a storm cloud gathers over the mark, flickering inside
			_lightning(hand, top + Vector3(0.0, THUNDER_CLOUD_Y, 0.0), BOLT_CORE, 0.03, 8, 0.16, 0.3)
			for k in 3:
				_lightning(top + Vector3(randf_range(-0.4, 0.4), THUNDER_CLOUD_Y, randf_range(-0.4, 0.4)),
						top + Vector3(randf_range(-0.4, 0.4), THUNDER_CLOUD_Y + 0.1, randf_range(-0.4, 0.4)), BOLT_DARK, 0.025, 4, 0.1, 0.1)
				await _wait(0.06)
			_ring(top, BOLT_DARK, 0.2, 1.0, 0.3)
		&"live_wire":   # the wire leaps from your hand to the enemy and stays
			var v := battle.unit_at(cell)
			var to := stage.unit_chest(v) if v != null and stage.has_unit(v) else top
			_lightning_arc(hand, to, 0.4, BOLT_VIOLET, 0.04, 0.32, 2)
			_sparks(to)
		&"picket_line":   # an arc strung between the two allies
			var ends := _picket_ends(user)
			if ends.size() == 2:
				_lightning_arc(ends[0], ends[1], 0.25, BOLT_VIOLET, 0.045, 0.34, 2)
				_sparks(ends[0])
				_sparks(ends[1])
			_picket_arcs()   # and it stands between them from now on
		&"thunder_orb":   # a ball of lightning flies down the line and rests in front of the first unit
			var rest := _object_of(user, &"orb")
			var to := stage.cell_top(rest["cell"]) + Vector3(0.0, 0.55, 0.0) if rest.has("cell") else top + lift
			await _fly(hand, to, clampf(hand.distance_to(to) * 0.05, 0.15, 0.35), 0.1, BOLT_VIOLET, false)
			_sparks(to)
			_thunder_release()
			var struck: Unit = _orb_out.get(user.get_instance_id())
			_orb_out.erase(user.get_instance_id())
			if struck != null and stage.has_unit(struck):   # it bites the unit it stopped in front of
				_lightning(to, stage.unit_chest(struck), BOLT_VIOLET, 0.06, 6, 0.2, 0.12)
				_glow_ball(stage.unit_chest(struck), 0.6)
				_sparks(stage.unit_chest(struck), true)
		&"rolling_thunder":   # thunder rumbles up where it will land
			var roll := _object_of(user, &"roll")
			if roll.has("cell"):
				var at := stage.cell_top(roll["cell"])
				_lightning(hand, at + Vector3(0.0, ROLL_CLOUD_Y, 0.0), BOLT_CORE, 0.03, 8, 0.16, 0.3)   # it gathers its cloud there
				_ring(at, BOLT_DARK, 0.9, 0.3, 0.35)
			_thunder_release()
		&"thunderclap" when results.is_empty():   # the lock: a ring tightens on the target, crackling
			var v := battle.unit_at(cell)
			var at := stage.cell_top(v.cell) if v != null else top
			_ring(at, BOLT_VIOLET, 1.0, 0.25, 0.3)
			_ring(at + Vector3(0.0, 0.5, 0.0), BOLT_DARK, 0.8, 0.2, 0.3)
			if v != null and stage.has_unit(v):
				_sparks(stage.unit_chest(v))
		&"thunderclap":
			var main: Unit = battle.unit_at(cell) if battle.unit_at(cell) != null else (victims[0] if not victims.is_empty() else null)
			var at := stage.cell_top(main.cell) if main != null else top
			_sky_strike(main.cell if main != null else cell, true)
			_glow_ball(at + lift, 1.4, BOLT_CORE)   # the flash
			_ring(at, BOLT_DARK, 0.3, 2.6, 0.4)   # the clap rolls out
			_ring(at, BOLT_VIOLET, 0.3, 2.0, 0.32)
			for u: Unit in victims:
				if u != main:
					_lightning(at + lift, stage.unit_chest(u), BOLT_DARK, 0.035, 6, 0.14)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.3)
		_:
			if victims.is_empty():
				_sky_strike(cell, true)
			else:
				_lightning_branched(hand, first, BOLT_VIOLET, 0.06, 3)
				for u: Unit in victims.slice(1):
					_lightning(first, stage.unit_chest(u), BOLT_DARK, 0.035, 6, 0.16)
				_glow_ball(first, 0.6)
	await _wait(0.08)

# --- The Windwalker: wind, one look per skill (owner, 2026-11-16). Wind is streaks (thin lines racing past) and swirls of
# pale air; a storm on the board is living wind on its tiles (_storm_wind): a hurricane's wide swirl, a tornado's funnel,
# a gust's low rush. Kept under the watercolor pass's paper brightness: a pale sea-green, no white.
const WIND := Color(0.26, 0.62, 0.82)   # owner, 2026-11-16: a strong cyan like the other effects' colours; the paler ones
const WIND_PALE := Color(0.42, 0.76, 0.9)   # washed out to near white on the board (luma ~0.7 and ~0.58 now)
const WIND_DEEP := Color(0.2, 0.48, 0.66)

## Wind in the house style (owner, 2026-11-16: thin see-through lines "don't fit" beside the other effects): the effects are
## chunky outlined cubes in a strong colour, like the pixel sprites (fire, ice shards, rubble, the water's voxel columns), so
## wind is a ribbon of outlined cubes swooshing along a curve, head first, its tail thinning away: a pixel-art gust curl.
const WIND_CUBE := 0.17   # a ribbon's cube at its fattest (0.085 read as loose specks; owner, 2026-11-16: "soo small")
const RIBBON_TAIL := 0.45   # how much of the ribbon shows at once, as a share of its length

## A ribbon of wind through `pts` (in `parent`'s space), sweeping head first over `time` s, `size` its cubes' scale.
func _ribbon(parent: Node3D, pts: Array, time: float, color := WIND, size := 1.0, tail := RIBBON_TAIL) -> void:
	if pts.size() < 2 or not is_instance_valid(parent):
		return
	var dense: Array = [pts[0]]   # filled in so its cubes overlap: one solid ribbon, not a row of specks
	var step := WIND_CUBE * size * 0.5
	for i in range(1, pts.size()):
		var a: Vector3 = pts[i - 1]
		var b: Vector3 = pts[i]
		var m := maxi(int(ceil(a.distance_to(b) / step)), 1)
		for j in range(1, m + 1):
			dense.append(a.lerp(b, float(j) / m))
	pts = dense
	var root := Node3D.new()
	parent.add_child(root)
	var cubes: Array[MeshInstance3D] = []
	for p: Vector3 in pts:
		var mi := MeshInstance3D.new()
		mi.mesh = _box("wind_cube", Vector3.ONE * WIND_CUBE)
		mi.material_override = _glow_material(color, false)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = p
		mi.scale = Vector3.ZERO
		root.add_child(mi)
		cubes.append(mi)
	var n := cubes.size()
	var t := root.create_tween()   # bound to the ribbon: it stops with it when its storm is freed, never touching freed cubes
	t.set_speed_scale(_spd())
	t.tween_method(func(v: float) -> void:
		for i in n:
			var d := v - float(i) / float(n - 1)   # how far the head is past this cube
			var s := sin(PI * d / tail) if d >= 0.0 and d <= tail else 0.0
			cubes[i].scale = Vector3.ONE * s * size * (0.55 + 0.45 * (1.0 - d / tail) if d >= 0.0 else 0.0), 0.0, 1.0 + tail, time)
	t.finished.connect(root.queue_free)

## Points along an arc round `c` (local), `radius` out, from angle `a0` turning `sweep` radians, rising `dy` as it goes.
static func _arc_pts(c: Vector3, radius: float, a0: float, sweep: float, dy := 0.0, n := 10, grow := 0.0) -> Array:
	var out: Array = []
	for i in n:
		var f := float(i) / float(n - 1)
		var a := a0 + sweep * f
		var r := radius + grow * f
		out.append(c + Vector3(cos(a) * r, dy * f, sin(a) * r))
	return out

## A gust of wind racing from `from` to `to`: a ribbon along the line, curling up a little at its end.
func _wind_streak(from: Vector3, to: Vector3, time := 0.18, color := WIND) -> void:
	if from.distance_squared_to(to) < 0.0001:
		return
	var pts: Array = []
	var n := 9
	var side := (to - from).cross(Vector3.UP).normalized() if absf((to - from).normalized().dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var bend := randf_range(-0.18, 0.18)
	for i in n:
		var f := float(i) / float(n - 1)
		pts.append(from.lerp(to, f) + side * sin(PI * f) * bend + Vector3.UP * (f * f * 0.15))
	_ribbon(_fx_root, pts, time * 1.6, color)

## A rush of wind: a few gust ribbons from round `from` to round `to`, a little apart in place and time, and a little dust.
func _wind_rush(from: Vector3, to: Vector3, n := 5, time := 0.2, spread := 0.3) -> void:
	n = maxi(n / 2 + 1, 2)   # a few clear ribbons read better than many
	_earth_fx(&"dust", Vector3(to.x, minf(from.y, to.y) - 0.4, to.z), 0.3)
	for i in n:
		var off := Vector3(randf_range(-spread, spread), randf_range(-0.1, 0.4), randf_range(-spread, spread))
		_wind_streak(from + off, to + off * 0.6, time * randf_range(0.85, 1.2), WIND_PALE if i % 2 == 0 else WIND)
		await _wait(0.04)

## A burst of wind at `pos`: whirl (ribbons curling round it, rising), updraft (ribbons spiralling up a column).
func _wind_fx(kind: StringName, pos: Vector3, radius := 0.5) -> void:
	var holder := Node3D.new()
	_fx_root.add_child(holder)
	holder.position = pos
	var k := 4 if kind == &"whirl" else 3
	for i in k:
		var a0 := TAU * float(i) / float(k) + randf() * 0.5
		if kind == &"updraft":
			_ribbon(holder, _arc_pts(Vector3(0.0, 0.1 + 0.3 * i, 0.0), 0.25, a0, TAU * 1.2, 1.1, 14, 0.2), 0.5, WIND_PALE if i % 2 == 0 else WIND)
		else:
			_ribbon(holder, _arc_pts(Vector3(0.0, 0.2, 0.0), maxf(radius, 0.45) * randf_range(0.9, 1.15), a0, PI * 1.1, 0.4, 11), 0.42, WIND_PALE if i % 2 == 0 else WIND)
		await _wait(0.05)
	get_tree().create_timer(1.0).timeout.connect(holder.queue_free)

## The storms standing on the board now (Battle.tremor_props, kind storm): one living wind per storm, not one per tile (a
## Tornado drew a funnel on each of its 5 tiles; owner, 2026-11-16: "tornado is soo big"). It glides when the storm moves, and
## is made again only when its form changes: a Bound skill on it changes how it looks (owner, 2026-11-16):
##   Wind Wall: a wall of air rising on its tiles;  Drift Bank: smoke trailing off it;  Clear the Air: its air paler, clean;
##   Cage: a tight swirl locked round the unit it holds;  Counterspin: it turns the other way;  Anchor: heavy, dark and low;
##   Hold: it all but stops turning, waiting.
var _storms := {}   # storm id -> {"node", "form"}
var _storm_hold := 0   # Bound storm casts queued: storms wait to change form until the cast reaches them
const STORM_EAT := 0.28   # the old form collapsing into the cast
const STORM_SWELL := 0.32   # the new form swelling out

func _storm_wind(props: Array) -> void:
	var seen := {}
	for p: Dictionary in props:
		if p["kind"] != &"storm" or not p.has("id"):
			continue
		var id: String = p["id"]
		if not seen.has(id):
			seen[id] = {"p": p, "cells": []}
		(seen[id]["cells"] as Array).append(p["cell"])
	for id: String in seen.keys():
		var p: Dictionary = seen[id]["p"]
		var cells: Array = seen[id]["cells"]
		var centre: Vector2i = p["centre"]
		var offsets: Array = cells.map(func(c: Vector2i) -> Vector2i: return Grid.offset(c, centre))
		offsets.sort()
		var form := "%s|%d|%s|%s|%s|%s|%s|%s|%d|%s|%s|%s" % [p["sk"], p["r"], p["screen"], p["drift"], p["clear"], p["caged"], p["cage"], p["anchor"],
				p["spin"], p["hold"], offsets if p["sk"] != &"orbit_guard" else [], p.get("dir", Vector2i.ZERO)]   # Orbit Guard's tile moves round: its ring is the same
		var at := stage.cell_top(centre) if battle.grid.has_tile(centre) else stage.cell_top(cells[0])
		if _storms.has(id) and _storms[id]["form"] == form:
			var n: Node3D = _storms[id]["node"]
			if n.position.distance_squared_to(at) > 0.0001:   # it moved: it glides there
				_tween().tween_property(n, "position", at, ORB_FLY_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			continue
		if _storms.has(id) and _storm_hold > 0:
			continue   # a Bound cast on it is still coming: it keeps its form till then
		var made := _make_storm(p, offsets)
		_fx_root.add_child(made)
		made.position = at
		if _storms.has(id):   # its form changed: the old storm is consumed, the new form swells out of it
			_consume_storm(_storms[id]["node"], made)
		_storms[id] = {"node": made, "form": form}
	for id: String in _storms.keys():
		if not seen.has(id):   # it blew out
			_end_storm(_storms[id]["node"])
			_storms.erase(id)

## A Bound skill takes a storm: the old form is drawn in and collapses (spinning tighter as it shrinks), a burst of wind
## breaks out of the point it collapsed to, and the new form swells out of it (owner, 2026-11-16: the storm is consumed).
func _consume_storm(old: Node3D, made: Node3D) -> void:
	var at := old.position
	made.scale = Vector3.ONE * 0.1
	made.visible = false
	var t := _tween().set_parallel(true)
	t.tween_property(old, "scale", Vector3(0.1, 1.4, 0.1), STORM_EAT).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(old, "rotation:y", old.rotation.y + TAU, STORM_EAT)
	_ring(at, WIND, 1.2, 0.15, STORM_EAT)   # it is drawn in
	_ring(at + Vector3(0.0, 0.5, 0.0), WIND_PALE, 0.9, 0.1, STORM_EAT)
	await t.finished
	_end_storm(old)
	old.visible = false
	for k in 8:   # it breaks out anew
		var a := TAU * float(k) / 8.0
		_wind_streak(at + Vector3(0.0, 0.4, 0.0), at + Vector3(cos(a) * 1.2, 0.5, sin(a) * 1.2), 0.22)
	_ring(at, WIND_PALE, 0.1, 1.3, 0.35)
	_earth_fx(&"dust", at, 0.6)
	if is_instance_valid(made):
		made.visible = true
		_tween().tween_property(made, "scale", Vector3.ONE, STORM_SWELL).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _end_storm(n: Node3D) -> void:
	for c in n.get_children():
		if c is Timer:
			(c as Timer).stop()
		if c is CPUParticles3D:
			(c as CPUParticles3D).emitting = false
	get_tree().create_timer(0.8).timeout.connect(n.queue_free)   # its last ribbons finish on their own

## A storm on the board: only thick cube ribbons, always streaming in the storm's own pattern (owner, 2026-11-16, option D of
## four: "big ribbons only", no rings, pure motion), in the house style of outlined cubes:
##   Tornado: ribbons spiralling up round its middle, widening as they climb;  Hurricane: wide loops sweeping round it, an
##   inner loop inside, wider as it grows;  a gust, Fan Gale, Gust Front, Convergence: ribbons streaming over its tiles the
##   way it goes;  Orbit Guard: a loop round its caster.
## A Bound skill changes the stream: Anchor presses it low, dark and slow; Hold slows it to a crawl, pale; Counterspin turns
## it the other way, deep; Cage winds it tight round the held unit; Wind Wall sends it straight up off its tiles; Drift Bank
## greys it and trails smoke; Clear the Air makes it pale and quick.
const STORM_RIBBON := 1.15   # the stream's ribbons, thicker than a cast's
const STORM_TAIL := 0.75   # and a longer body showing at once

func _make_storm(p: Dictionary, offsets: Array) -> Node3D:
	var root := Node3D.new()
	var sk: StringName = p["sk"]
	var spin := -1.0 if int(p["spin"]) < 0 else 1.0
	var anchored: bool = p["anchor"]
	var held: bool = p["hold"]
	var caged: bool = p["caged"]
	var pale: bool = p["clear"]
	var smoky: bool = p["drift"]
	var walled: bool = p["screen"]
	var dir: Vector2i = p.get("dir", Vector2i(1, 0))
	var fwd := Vector3(dir.x, 0.0, dir.y).normalized() if dir != Vector2i.ZERO else Vector3.RIGHT
	var c1 := WIND
	var c2 := WIND_PALE
	if anchored or spin < 0.0:
		c1 = WIND_DEEP
		c2 = WIND
	if held or pale:
		c1 = WIND_PALE
	if smoky:
		c1 = Color(0.38, 0.44, 0.52)
		c2 = Color(0.52, 0.58, 0.64)
	var slow := 3.5 if held else (1.7 if anchored else (0.7 if pale else 1.0))
	var tall := 0.35 if anchored else 1.0   # Anchor presses it low
	var body := Node3D.new()
	root.add_child(body)
	if smoky:
		var smoke := _make_smoke() as CPUParticles3D
		smoke.one_shot = false
		smoke.amount = 8
		smoke.explosiveness = 0.0
		smoke.gravity = Vector3(0.0, -0.05, 0.0)
		smoke.initial_velocity_max = 0.4
		smoke.position = Vector3(0.0, 0.15, 0.0)
		root.add_child(smoke)
		smoke.emitting = true
	var tick := Timer.new()
	tick.wait_time = 0.1 * slow   # 3-4 ribbons streaming at once
	root.add_child(tick)
	var k := [0]
	tick.timeout.connect(func() -> void:
		k[0] += 1
		var col: Color = c1 if k[0] % 2 == 0 else c2
		var a0 := randf() * TAU
		var life := 0.95 * slow
		if anchored and k[0] % 7 == 0:   # Anchor: a heavy thud now and then
			_ring(root.global_position, WIND_DEEP, 0.2, 1.1, 0.45)
		if caged:   # wound tight round the held unit
			_ribbon(body, _arc_pts(Vector3(0.0, 0.15, 0.0), 0.42, a0, TAU * 1.1 * spin, 0.8 * tall, 16), life, col, STORM_RIBBON * 0.85, STORM_TAIL)
			return
		if walled:   # straight up off its tiles, a wall of air
			var o: Vector2i = offsets[k[0] % offsets.size()] if not offsets.is_empty() else Vector2i.ZERO
			var base := Vector3(o.x, 0.05, o.y) + fwd.cross(Vector3.UP) * randf_range(-0.35, 0.35)
			_ribbon(body, [base, base + Vector3(0.05, 0.45, 0.0), base + Vector3(-0.05, 0.9, 0.0), base + Vector3(0.0, 1.3, 0.0)], life * 0.8, col, STORM_RIBBON, STORM_TAIL)
			return
		match sk:
			&"tornado":   # spiralling up round its middle, widening as it climbs
				_ribbon(body, _arc_pts(Vector3(0.0, 0.05, 0.0), 0.38, a0, TAU * 1.2 * spin, 1.35 * tall, 20, 0.3), life, col, STORM_RIBBON, STORM_TAIL)
			&"hurricane":   # wide loops round it, an inner loop inside
				var r := 0.6 + 0.85 * float(p["r"])
				var inner: bool = k[0] % 3 == 0
				_ribbon(body, _arc_pts(Vector3(0.0, (0.35 if inner else 0.18) * tall, 0.0), r * (0.55 if inner else 1.0), a0, PI * 1.3 * spin, 0.1 * tall, 16), life, col, STORM_RIBBON, STORM_TAIL)
			&"orbit_guard":   # a loop round its caster
				_ribbon(body, _arc_pts(Vector3(0.0, 0.45 * tall, 0.0), 0.62, a0, PI * 1.2 * spin, 0.1, 14), life, col, STORM_RIBBON * 0.9, STORM_TAIL)
			_:   # streaming over its tiles the way it goes
				if offsets.is_empty():
					return
				var o: Vector2i = offsets[k[0] % offsets.size()]
				var side := fwd.cross(Vector3.UP)
				var from := Vector3(o.x, randf_range(0.15, 0.5) * tall, o.y) - fwd * 0.7 + side * randf_range(-0.3, 0.3)
				var wave := randf_range(-0.15, 0.15)
				_ribbon(body, [from, from + fwd * 0.45 + side * wave, from + fwd * 0.9 - side * wave + Vector3(0.0, 0.08, 0.0), from + fwd * 1.35 + Vector3(0.0, 0.15, 0.0)], life * 0.7, col, STORM_RIBBON, STORM_TAIL)
		pass)   # (a lambda can't close on a match's last line)
	tick.autostart = true
	return root

## What a Windwalker's Bound skill turned a storm into, standing on the board (owner, 2026-11-16), in outlined cubes:
## all in the storms' own thick streaming ribbons, so they match (owner, 2026-11-16: posts and hanging cubes "don't fit"):
##   Wind Wall: ribbons rising straight up off its 3 tiles, a sheet of air;  Hold's dead air: ribbons crawling low and pale;
##   Cage: ribbons spiralling tight round the caged unit.
var _wind_form_nodes := {}   # "kind|cell" -> its node

func _wind_forms(props: Array) -> void:
	var live := {}
	for p: Dictionary in props:
		var kind: StringName = p["kind"]
		if not kind in [&"windwall", &"deadair", &"windcage"]:
			continue
		var key := "%s|%s" % [kind, p["cell"]]
		live[key] = true
		if _wind_form_nodes.has(key):
			continue
		var n := _make_wind_form(kind)
		_fx_root.add_child(n)
		n.position = stage.cell_top(p["cell"])
		n.scale = Vector3.ONE * 0.2
		_tween().tween_property(n, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_wind_form_nodes[key] = n
	for key: String in _wind_form_nodes.keys():
		if not live.has(key):
			var gone: Node3D = _wind_form_nodes[key]
			_wind_form_nodes.erase(key)
			_end_storm(gone)

func _make_wind_form(kind: StringName) -> Node3D:
	var root := Node3D.new()
	var tick := Timer.new()
	root.add_child(tick)
	var k := [0]
	match kind:
		&"windwall":   # ribbons rising straight up off the tile, a sheet of air
			tick.wait_time = 0.12
			tick.timeout.connect(func() -> void:
				k[0] += 1
				var base := Vector3(randf_range(-0.4, 0.4), 0.05, randf_range(-0.15, 0.15))
				var sway := randf_range(-0.08, 0.08)
				_ribbon(root, [base, base + Vector3(sway, 0.45, 0.0), base + Vector3(-sway, 0.9, 0.0), base + Vector3(sway * 0.5, 1.35, 0.0)],
						0.7, WIND if k[0] % 2 == 0 else WIND_PALE, STORM_RIBBON, STORM_TAIL))
		&"deadair":   # ribbons crawling low and pale, barely moving
			tick.wait_time = 0.5
			tick.timeout.connect(func() -> void:
				_ribbon(root, _arc_pts(Vector3(0.0, randf_range(0.1, 0.25), 0.0), randf_range(0.2, 0.4), randf() * TAU, PI * 0.5, 0.0, 8), 1.6, WIND_PALE, STORM_RIBBON * 0.9, STORM_TAIL))
		&"windcage":   # ribbons spiralling tight round the caged unit
			tick.wait_time = 0.12
			tick.timeout.connect(func() -> void:
				k[0] += 1
				_ribbon(root, _arc_pts(Vector3(0.0, 0.08, 0.0), 0.44, randf() * TAU, TAU * 1.1, 0.95, 18), 0.8, WIND if k[0] % 2 == 0 else WIND_PALE, STORM_RIBBON, STORM_TAIL))
	tick.autostart = true
	return root

## Drift Bank: the storm bursts into smoke: grey ribbons flying out low over its 3x3, smoke puffing up on each tile.
func _drift_burst(at: Vector3) -> void:
	for x in range(-1, 2):
		for z in range(-1, 2):
			_smoke(at + Vector3(x, 0.25, z))
	for k in 8:
		var a := TAU * float(k) / 8.0 + randf() * 0.3
		_ribbon(_fx_root, _arc_pts(at + Vector3(0.0, 0.2, 0.0), 0.2, a, 0.6, 0.0, 8, 1.1), 0.5, Color(0.3, 0.27, 0.25) if k % 2 == 0 else Color(0.25, 0.23, 0.22), STORM_RIBBON, STORM_TAIL)

## Surf: the storm's ribbons roll under the ally at `from` and rush along with it to `to`, splashing out where it lands.
func _surf_wave(from: Vector3, to: Vector3) -> void:
	var flat := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var side := flat.cross(Vector3.UP).normalized() if flat.length() > 0.01 else Vector3.RIGHT
	for k in 3:
		var off := side * (float(k) - 1.0) * 0.18
		_ribbon(_fx_root, [from + off + Vector3(0.0, 0.05, 0.0), from.lerp(to, 0.35) + off + Vector3(0.0, 0.35, 0.0), from.lerp(to, 0.7) + off + Vector3(0.0, 0.25, 0.0), to + off + Vector3(0.0, 0.05, 0.0)],
				0.5, WIND_PALE if k == 1 else WIND, STORM_RIBBON, STORM_TAIL)
		await _wait(0.05)
	await _wait(0.25)
	for k in 6:   # splashing out where it lands
		var a := TAU * float(k) / 6.0
		_ribbon(_fx_root, [to + Vector3(0.0, 0.1, 0.0), to + Vector3(cos(a) * 0.45, 0.35, sin(a) * 0.45), to + Vector3(cos(a) * 0.85, 0.1, sin(a) * 0.85)], 0.35, WIND, STORM_RIBBON, STORM_TAIL)

## Each Windwalker cast, its own wind (`ev` holds what the rules were about to move, read before they moved it):
##   Nudge: a gust from you shoves the unit;  Gale Haul: wind sweeps the ally in to you;  Whirl: a whirlwind round the tile;
##   Tailwind: wind gathers at the ally's back;  Wind Glide: an updraft lifts it;  Headwind: wind blows into each enemy's face;
##   Hurricane: the air starts turning round the aim;  Tornado: a funnel rises on it;  Convergence: two lines of wind run out
##   from you at an angle to meet on it;  Rolling Gust, Fan Gale, Gust Front: a rush leaves you the way they go;
##   Orbit Guard: the wind circles you;  a Bound skill on a storm: its own touch on the storm (a wall rising, smoke, a clean
##   blast, a closing cage, the swirl reversing, a heavy weight, a lift, a hold, a turn).
func _stage_wind(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, ev: Dictionary) -> void:
	var circle := _magic_circle(origin, WIND, SPELL_WINDUP * 0.7 + 0.2)
	_cast_pose(user, WIND)
	_wind_fx(&"whirl", origin, 0.5)   # the air turns round the caster as it draws it in
	await _wait(SPELL_WINDUP * 0.7)
	_fade_out_free(circle, 0.15, &"circle")
	var top := stage.cell_top(cell) if battle.grid.has_tile(cell) else origin
	var chest := stage.unit_chest(user)
	var aim_dir := Vector3(Grid.base(cell).x - Grid.base(user.cell).x, 0.0, cell.y - user.cell.y)
	aim_dir = aim_dir.normalized() if aim_dir.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var wind: Variant = ability.get("wind")
	var storm: Variant = ability.get("storm")
	var mod: Variant = ability.get("storm_mod")
	if wind != null and wind != &"":
		match wind:
			&"nudge":
				var v := ev.get("moved") as Unit
				var at := stage.holder_of(v).global_position + Vector3(0.0, 0.5, 0.0) if v != null and stage.has_unit(v) else top + Vector3(0.0, 0.5, 0.0)
				var push := Vector3(battle._aim_dir.x, 0.0, battle._aim_dir.y)
				await _wind_rush(at - push * 1.2, at + push * 0.4, 6, 0.18)
			&"haul":
				var v := ev.get("moved") as Unit
				if v != null and stage.has_unit(v):
					var at := stage.holder_of(v).global_position + Vector3(0.0, 0.5, 0.0)
					_wind_fx(&"whirl", stage.holder_of(v).global_position, 0.4)
					await _wind_rush(at, chest, 6, 0.22)
			&"whirl":
				_wind_fx(&"whirl", top, 1.0)
				_wind_fx(&"whirl", top, 0.7)
				_earth_fx(&"dust", top, 0.8)
				_ring(top, WIND, 1.2, 0.8, 0.4)
				await _wait(0.15)
			&"tailwind", &"glide":
				var v := battle.unit_at(cell)
				var at := stage.cell_top(v.cell) if v != null else top
				if wind == &"glide":   # an updraft lifts it
					_wind_fx(&"updraft", at, 0.15)
					for k in 4:
						_wind_streak(at + Vector3(randf_range(-0.3, 0.3), 0.0, randf_range(-0.3, 0.3)), at + Vector3(0.0, 1.6, 0.0), 0.3)
				else:   # wind gathers at its back
					var back := (at - origin).normalized() if at.distance_to(origin) > 0.1 else aim_dir
					await _wind_rush(at - back * 1.0 + Vector3(0.0, 0.2, 0.0), at + back * 0.6 + Vector3(0.0, 0.2, 0.0), 5, 0.2)
				_ring(at, WIND_PALE, 0.2, 0.8, 0.35)
				await _wait(0.12)
			&"headwind":
				for u: Unit in battle.units:
					if u.is_alive() and u.side != user.side and stage.has_unit(u) and Grid.distance(u.cell, cell) <= maxi(ability.area_radius, 1):
						var face := stage.unit_chest(u)
						_wind_rush(face - aim_dir * -1.2 + Vector3(0.0, 0.1, 0.0), face, 4, 0.18)   # into its face
				_wind_fx(&"whirl", top, 1.2)
				await _wait(0.25)
	elif storm != null and storm != &"":
		match storm:
			&"hurricane":
				_wind_fx(&"whirl", top, 1.4)
				_wind_fx(&"whirl", top, 0.9)
				_earth_fx(&"dust", top, 1.1)
				_ring(top, WIND, 2.0, 1.0, 0.45)
			&"tornado":
				_wind_fx(&"updraft", top, 0.15)
				_earth_fx(&"dust", top, 0.5)
				await _wind_rush(chest, top + Vector3(0.0, 0.4, 0.0), 4, 0.2)
			&"convergence":   # two lines leave you at +30 and -30 degrees and close on the aim
				var side := aim_dir.cross(Vector3.UP).normalized()
				for s: float in [-1.0, 1.0]:
					var mid := (chest + top) * 0.5 + side * s * chest.distance_to(top) * 0.3
					_wind_rush(chest, mid, 3, 0.15)
					get_tree().create_timer(0.15).timeout.connect(func() -> void: _wind_rush(mid, top + Vector3(0.0, 0.4, 0.0), 3, 0.15))
				await _wait(0.35)
				_ring(top, WIND_PALE, 0.2, 0.9, 0.3)
			&"gust", &"fan", &"front":
				var dirs: Array = [aim_dir]
				if storm == &"fan":
					var side := aim_dir.cross(Vector3.UP).normalized()
					dirs = [(aim_dir - side).normalized(), aim_dir, (aim_dir + side).normalized()]
				for d: Vector3 in dirs:
					_wind_rush(chest, chest + d * 2.2, 4 if storm != &"front" else 7, 0.22, 0.25 if storm != &"front" else 0.9)
				await _wait(0.25)
			&"orbit_guard":
				_wind_fx(&"whirl", origin, 1.0)
				_earth_fx(&"dust", origin, 0.8)
				_ring(origin, WIND, 0.6, 1.1, 0.4)
				await _wait(0.2)
	elif mod != null and mod != &"":
		await _wind_rush(chest, top + Vector3(0.0, 0.4, 0.0), 4, 0.2, 0.2)   # your wind pours into the storm
		_storm_hold = maxi(_storm_hold - 1, 0)
		_tremor_shown = []   # now it is consumed and remade (_consume_storm)
		show_tremor(battle.tremor_props())
		match mod:
			&"screen":   # the storm stands up: the wall rises (it stands on, drawn by _wind_forms)
				_ring(top, WIND, 0.3, 1.3, 0.3)
			&"drift":   # it bursts: grey cubes and smoke roll out over the 3x3, and the smoke stays
				_drift_burst(top)
			&"clear":   # it bursts outward: ribbons shooting straight out, a ring sweeping the cleared tiles
				var reach := float(ability.get("storm_n")) if ability.get("storm_n") != null else 2.0
				_ring(top, WIND_PALE, 0.2, reach + 0.5, 0.4)
				_ring(top, WIND, 0.2, reach + 0.2, 0.3)
				for k in 8:
					var a := TAU * float(k) / 8.0
					_ribbon(_fx_root, [top + Vector3(0.0, 0.3, 0.0), top + Vector3(cos(a) * reach * 0.5, 0.35, sin(a) * reach * 0.5), top + Vector3(cos(a) * reach, 0.25, sin(a) * reach)], 0.4, WIND_PALE if k % 2 == 0 else WIND, STORM_RIBBON, STORM_TAIL)
			&"cage":   # it closes in (the cage stands on, drawn by _wind_forms)
				_ring(top, WIND, 1.2, 0.3, 0.35)
				_ring(top + Vector3(0.0, 0.5, 0.0), WIND_PALE, 1.0, 0.25, 0.3)
			&"counterspin":   # the swirl turns the other way: two rings crossing
				_wind_fx(&"whirl", top, 0.7)
				_ring(top, WIND, 0.3, 1.2, 0.35)
				_ring(top, WIND_DEEP, 1.2, 0.3, 0.35)
			&"anchor":   # a heavy weight drops on it
				_ring(top + Vector3(0.0, 1.0, 0.0), WIND_DEEP, 0.9, 0.9, 0.01)
				for k in 5:
					_wind_streak(top + Vector3(randf_range(-0.4, 0.4), 1.4, randf_range(-0.4, 0.4)), top + Vector3(0.0, 0.05, 0.0), 0.18, WIND_DEEP)
				_ring(top, WIND_DEEP, 0.2, 1.0, 0.3)
			&"surf":   # a curl of wind forms under the ally and rushes it along, splashing out where it lands
				var v := battle.unit_at(cell)
				if v != null and stage.has_unit(v):
					_surf_wave(stage.holder_of(v).global_position, stage.cell_top(v.cell))
			&"hold":   # it stills (the dead air stands on, drawn by _wind_forms)
				_ring(top, WIND_PALE, 1.4, 0.9, 0.4)
			_:   # Veer, Orbit and the rest: wind turns the storm the way it goes
				await _wind_rush(top - aim_dir * 0.8 + Vector3(0.0, 0.3, 0.0), top + aim_dir * 0.8 + Vector3(0.0, 0.3, 0.0), 5, 0.2)
		await _wait(0.2)
	else:
		await _wind_rush(chest, top + Vector3(0.0, 0.4, 0.0), 5, 0.2)
	impact.emit()   # the wind reaches: what it moves moves now
	await _wait(0.15)

## The Thunderer's board objects, drawn as they stand and as they strike (owner, 2026-11-16: Live Wire, Storm Cell, Thunder
## Orb, Rolling Thunder and Picket Line showed nothing): Storm Cell a dark cloud over its mark, its bolts falling from it;
## Live Wire a crackle on every wired unit, its links leaping one to the next; Picket Line a crackle along its line, an arc
## across it when it strikes; Thunder Orb a ball of lightning resting, bobbing; Rolling Thunder a ball rolling low.
const THUNDER_CLOUD_Y := 2.2
var _thunder_nodes := {}   # "kind|cell" (the orb and the roll: by their caster) -> its node
var _thunder_hold := 0   # Thunder Orb, Rolling Thunder casts queued: their ball waits for the cast to show it
var _orb_out := {}   # caster id -> the unit Thunder Orb hits going out, struck when the ball arrives
var _orb_hits := {}   # caster id -> the units Thunder Orb hits on its way home, struck as it passes over each
const ORB_HOME_TIME := 0.5

## A Thunder Orb or Rolling Thunder cast has shown its ball: it may be drawn now.
func _thunder_release() -> void:
	_thunder_hold = maxi(_thunder_hold - 1, 0)
	_tremor_shown = []
	show_tremor(battle.tremor_props())

## `user`'s first board object of `kind`, or {}.
func _object_of(user: Unit, kind: StringName) -> Dictionary:
	for o: Dictionary in battle.board_objects:
		if o["kind"] == kind and o["owner"] == user:
			return o
	return {}

## The two ends of `user`'s Picket Line: the two allies' chests, or []. (Not its line's tiles: those leave the allies out,
## and two allies side by side have none.)
func _picket_ends(user: Unit) -> Array:
	var o := _object_of(user, &"picket")
	if o.is_empty():
		return []
	var a: Unit = o.get("a")
	var b: Unit = o.get("b")
	if a == null or b == null or not stage.has_unit(a) or not stage.has_unit(b):
		return []
	return [stage.unit_chest(a), stage.unit_chest(b)]

## Battle.object_struck: a board object's lightning reaching `u`, just before its damage.
func object_strike(o: Dictionary, u: Unit) -> void:
	if not _can_animate() or u == null or not stage.has_unit(u):
		return
	var to := stage.unit_chest(u)
	var owner: Unit = o.get("owner")
	match o["kind"]:
		&"cell":   # a bolt out of the cloud
			var cloud := stage.cell_top(o.get("cell", u.cell)) + Vector3(randf_range(-0.3, 0.3), THUNDER_CLOUD_Y, randf_range(-0.3, 0.3))
			_lightning(cloud, to, BOLT_VIOLET, 0.07, 9, 0.2, 0.3)
			_lightning(cloud, to, BOLT_CORE, 0.025, 9, 0.14, 0.25)
			_sparks(to, true)
			_ring(stage.cell_top(u.cell), BOLT_DARK, 0.1, 0.8, 0.25)
		&"wire":   # the current runs down the wire, link to link
			var links: Array = o.get("links", [])
			var i := links.find(u)
			var from := stage.unit_chest(owner) if owner != null and stage.has_unit(owner) else to + Vector3(0.0, 1.0, 0.0)
			if i > 0 and links[i - 1] is Unit and stage.has_unit(links[i - 1]):
				from = stage.unit_chest(links[i - 1])
			_lightning(from, to, BOLT_DARK if i > 0 else BOLT_VIOLET, 0.045, 8, 0.18, 0.2)
			_sparks(to)
		&"picket":   # an arc across the line, and into whoever is on it
			var ends := _picket_ends(owner) if owner != null else []
			if ends.size() == 2:
				_lightning(ends[0], ends[1], BOLT_VIOLET, 0.06, 12, 0.2, 0.2)
				_lightning((ends[0] + ends[1]) * 0.5, to, BOLT_DARK, 0.04, 5, 0.16, 0.15)
			_sparks(to, true)
		&"roll":   # a bolt out of the rolling cloud over it
			var top := stage.cell_top(u.cell)
			var cloud := top + Vector3(randf_range(-0.2, 0.2), ROLL_CLOUD_Y, randf_range(-0.2, 0.2))
			_lightning(cloud, to, BOLT_VIOLET, 0.07, 8, 0.2, 0.25)
			_lightning(cloud, to, BOLT_CORE, 0.03, 8, 0.14, 0.2)
			_glow_ball(to, 0.6)
			_sparks(to, true)
			_ring(top, BOLT_DARK, 0.1, 0.8, 0.25)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.5, 0.18)
		&"storm":   # a storm hits it: a gust out of the storm into it, dust at its feet, a flinch
			var from := stage.cell_top(o["cell"]) + Vector3(0.0, 0.4, 0.0)
			if from.distance_squared_to(to) < 0.05:
				from = to - Vector3(Vector2i(o.get("dir", Vector2i(1, 0))).x, 0.0, Vector2i(o.get("dir", Vector2i(1, 0))).y) * 0.9
			_wind_rush(from, to, 3, 0.16, 0.2)
			_earth_fx(&"dust", stage.cell_top(u.cell), 0.3)
			_squash(u, SQUASH_HIT, 0.04, 0.2)
		&"return_gust":   # Return Gust: wind whirls up round the Windwalker and blows the attack back into the attacker
			if owner != null and stage.has_unit(owner):
				var at := stage.unit_rest(owner)
				_wind_fx(&"whirl", at, 0.5)
				_ring(at, WIND, 0.2, 1.0, 0.3)
				_wind_rush(stage.unit_chest(owner), to, 4, 0.2, 0.2)
		&"orb":   # Thunder Orb: its hits go with the ball, not before it (owner, 2026-11-16: "not sync")
			var oid := owner.get_instance_id() if owner != null else 0
			if o.get("out", false):
				_orb_out[oid] = u   # struck when the cast's ball arrives (_stage_thunder)
			else:
				if not _orb_hits.has(oid):
					_orb_hits[oid] = []
				(_orb_hits[oid] as Array).append(u)   # struck as the ball flies home over it (_orb_home)
		_:
			_sky_strike(u.cell)

func _thunder_props(props: Array) -> void:
	var live := {}
	for p: Dictionary in props:
		var kind: StringName = p["kind"]
		if not kind in [&"cell", &"wire", &"picket", &"thunder_orb", &"thunder_roll"]:
			continue
		var key: String = p["id"] if p.has("id") else "%s|%s" % [kind, p["cell"]]   # the orb and the roll by their caster: they move
		live[key] = true
		var at := _ball_spot(p["cell"], kind == &"thunder_orb")
		if _thunder_nodes.has(key):
			var n: Node3D = _thunder_nodes[key]
			if n.position.distance_squared_to(at) > 0.0001:   # it moved on: it glides there, the orb hopping over anyone in the way
				var from := n.position
				var hop := 0.5 if kind == &"thunder_orb" else 0.0
				if kind == &"thunder_roll":   # the cloud rumbles on: a flicker down onto the tile it reaches
					_roll_rumble(p["cell"])
				_tween().tween_method(func(v: float) -> void: n.position = from.lerp(at, v) + Vector3.UP * sin(PI * v) * hop,
						0.0, 1.0, ORB_FLY_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			continue
		if _thunder_hold > 0 and p.has("id"):
			live.erase(key)
			continue   # its cast hasn't shown it yet (_stage_thunder)
		var made := _make_thunder_prop(kind)
		_fx_root.add_child(made)
		made.position = at
		_thunder_nodes[key] = made
	for key: String in _thunder_nodes.keys():
		if live.has(key):
			continue
		var gone: Node3D = _thunder_nodes[key]
		_thunder_nodes.erase(key)
		if key.begins_with("orb|"):   # Thunder Orb flies home over everyone, striking each it passes over
			var oid := int(key.get_slice("|", 1))
			var owner := instance_from_id(oid) as Unit
			var hits: Array = _orb_hits.get(oid, [])
			_orb_hits.erase(oid)
			if owner != null and stage.has_unit(owner):
				_orb_home(gone, owner, hits)
				continue
		gone.queue_free()
	_picket_arcs()

## Thunder Orb going home: it arcs over the heads from where it rested to its caster, and each unit on the way is struck
## by a bolt down from the ball the moment the ball is over it.
func _orb_home(ball: Node3D, owner: Unit, hits: Array) -> void:
	var from := ball.position
	var to := stage.unit_rest(owner) + Vector3(0.0, 0.3, 0.0)
	var span := Vector2(to.x - from.x, to.z - from.z).length()
	var due: Array = []   # [fraction of the way, unit]
	for u: Unit in hits:
		if stage.has_unit(u):
			var at := stage.unit_rest(u)
			due.append([clampf(Vector2(at.x - from.x, at.z - from.z).length() / maxf(span, 0.01), 0.0, 1.0), u])
	due.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var t := _tween()
	t.tween_method(func(v: float) -> void:
		ball.position = from.lerp(to, v) + Vector3.UP * sin(PI * v) * 1.1
		while not due.is_empty() and v >= float(due[0][0]):
			var u: Unit = due.pop_front()[1]
			if stage.has_unit(u):
				_lightning(ball.position + Vector3(0.0, 0.55, 0.0), stage.unit_chest(u), BOLT_VIOLET, 0.06, 5, 0.18, 0.1)
				_sparks(stage.unit_chest(u))
				_glow_ball(stage.unit_chest(u), 0.5), 0.0, 1.0, ORB_HOME_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_sparks(to + Vector3(0.0, 0.3, 0.0))   # caught
	ball.queue_free()

## Rolling Thunder reaching a tile: a thin flicker out of its cloud, the tile lit a moment.
const ROLL_CLOUD_Y := 1.7

func _roll_rumble(c: Vector2i) -> void:
	if not battle.grid.has_tile(c):
		return
	var top := stage.cell_top(c)
	get_tree().create_timer(ORB_FLY_TIME / _spd()).timeout.connect(func() -> void:
		_lightning(top + Vector3(randf_range(-0.2, 0.2), ROLL_CLOUD_Y, randf_range(-0.2, 0.2)), top, BOLT_DARK, 0.03, 5, 0.12, 0.15)
		_flash_tile(c, BOLT_VIOLET, 0.3, 0.45))

## Where a ball stands on `c`: on the tile, or (Thunder Orb) floating over the head of a unit there, so it
## never sits inside one (owner, 2026-11-16: "they go through units visually").
func _ball_spot(c: Vector2i, ball: bool) -> Vector3:
	var at := stage.cell_top(c)
	if ball and battle.unit_at(c) != null:
		at += Vector3(0.0, 0.95, 0.0)
	return at

## Picket Line stands as a live arc between the two allies, crackling anew every half second while it holds.
var _picket_timers := {}   # the picket object (by its owner's id) -> its Timer

func _picket_arcs() -> void:
	var live := {}
	for o: Dictionary in battle.board_objects:
		if o["kind"] != &"picket":
			continue
		var key := (o["owner"] as Unit).get_instance_id()
		live[key] = true
		if _picket_timers.has(key):
			continue
		var t := Timer.new()
		t.wait_time = 0.5
		_fx_root.add_child(t)
		var owner: Unit = o["owner"]
		t.timeout.connect(func() -> void:
			if not battle.board_objects.has(o):   # it snapped or ran out: the arc goes with it
				_picket_timers.erase(key)
				t.queue_free()
				return
			var ends := _picket_ends(owner)
			if ends.size() == 2:
				_lightning_arc(ends[0], ends[1], 0.2, BOLT_VIOLET, BOLT_WIDTH, 0.3))
		t.start()
		t.timeout.emit()
		_picket_timers[key] = t
	for key: int in _picket_timers.keys():
		if not live.has(key):
			(_picket_timers[key] as Timer).queue_free()
			_picket_timers.erase(key)

func _make_thunder_prop(kind: StringName) -> Node3D:
	var root := Node3D.new()
	var crackle := CPUParticles3D.new()   # every one crackles a little
	crackle.amount = 6
	crackle.lifetime = 0.3
	crackle.direction = Vector3.UP
	crackle.spread = 180.0
	crackle.initial_velocity_min = 0.6
	crackle.initial_velocity_max = 1.4
	crackle.gravity = Vector3.ZERO
	crackle.mesh = _box("spark_cube", Vector3(0.03, 0.03, 0.09))
	crackle.particle_flag_align_y = true
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([BOLT_CORE, Color(BOLT_VIOLET, 0.0)])
	crackle.color_ramp = ramp
	crackle.material_override = _glow_material(Color.WHITE, true)
	crackle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(crackle)
	match kind:
		&"cell", &"thunder_roll":   # a dark storm cloud: over Storm Cell's mark, or Rolling Thunder rumbling along low
			var cloud := CPUParticles3D.new()
			cloud.amount = 24
			cloud.lifetime = 1.4
			cloud.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			cloud.emission_box_extents = Vector3(0.55, 0.1, 0.55)
			cloud.direction = Vector3.UP
			cloud.spread = 180.0
			cloud.initial_velocity_min = 0.05
			cloud.initial_velocity_max = 0.2
			cloud.gravity = Vector3.ZERO
			cloud.scale_amount_min = 2.2
			cloud.scale_amount_max = 3.4
			cloud.mesh = _box("flame_cube", Vector3(0.1, 0.1, 0.1))
			var cr := Gradient.new()
			cr.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
			cr.colors = PackedColorArray([Color(BOLT_DARK, 0.0), Color(BOLT_DARK, 0.9), Color(0.14, 0.12, 0.3, 0.0)])
			cloud.color_ramp = cr
			cloud.material_override = _glow_material(Color.WHITE, true)
			cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var cy := THUNDER_CLOUD_Y if kind == &"cell" else ROLL_CLOUD_Y
			cloud.position = Vector3(0.0, cy, 0.0)
			root.add_child(cloud)
			crackle.position = Vector3(0.0, cy - 0.1, 0.0)
			crackle.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			crackle.emission_box_extents = Vector3(0.5, 0.05, 0.5)
		&"wire":
			crackle.position = Vector3(0.0, 0.6, 0.0)
		&"picket":
			crackle.position = Vector3(0.0, 0.3, 0.0)
			crackle.amount = 4
		&"thunder_orb":   # a ball of lightning, bobbing
			var orb := MeshInstance3D.new()
			orb.mesh = _mesh("orb", func() -> Mesh:
				var m := SphereMesh.new()
				m.radius = 0.2
				m.height = 0.4
				return m)
			orb.material_override = _glow_material(BOLT_VIOLET, false)
			orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var y := 0.55
			orb.position = Vector3(0.0, y, 0.0)
			root.add_child(orb)
			crackle.position = orb.position
			crackle.amount = 10
			var bob := root.create_tween().set_loops()
			bob.tween_property(orb, "position:y", y + 0.07, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			bob.tween_property(orb, "position:y", y, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	crackle.emitting = true
	return root

# --- The Vanguard: conjured weapons (docs/decisions/combat/2026-11-16-vanguard-conjuration.md). Each skill conjures a giant echo
# of a weapon in crimson-orange outlined cubes (the house style), which swings, thrusts, falls, slams, vaults, hooks, bursts or
# sweeps with the unit's strike and shatters into cubes on the hit. Lunge, Haymaker and Break Open copy the wielder's own
# weapon (its family's rider is theirs too); the rest always conjure their own. Solid and deep, no flames, so it never reads
# as the Firebrand's fire.
const ECHO_COLOR := Color(0.84, 0.3, 0.15)
const ECHO_DEEP := Color(0.58, 0.15, 0.09)
const ECHO_LIGHT := Color(0.94, 0.48, 0.2)
## The Sentinel's steel (owner, 2026-11-16: "sentinel is gray", the armour's colour; the Vanguard stays crimson-orange).
const STEEL := Color(0.56, 0.59, 0.63)
const STEEL_DEEP := Color(0.34, 0.36, 0.4)
const STEEL_LIGHT := Color(0.8, 0.82, 0.85)
## Heavy medieval fittings shared by every echo (owner, 2026-11-16: the plain models looked "so cartoony"): dark iron for
## guards, bands, rims and rivets; leather for the wraps.
const ECHO_IRON := Color(0.24, 0.22, 0.23)
const ECHO_WRAP := Color(0.42, 0.27, 0.17)
const ECHO_CUBE := 0.085   # one cube of an echo at its giant size
const ECHO_FORM := 0.16   # it forms
const ECHO_STRIKE := 0.17   # it strikes
const ECHO_MIN_SIZE := 1.15   # every strike's echo at least this big, so a long glaive is not thinner than a sword
## Fighter polish (docs/decisions/combat/2026-11-20-fighter-skill-polish.md): an echo held beside a unit sits this much further
## out than it was first built, so it clears the unit's sprite; with the target left or right on screen it goes over the head.
const ECHO_CLEAR_SCALE := 1.6
const ECHO_OVERHEAD := 1.0
## Guard objects scaled up to read at play distance (a kite shield was smaller than a unit's head).
const GUARD_SCALE := {&"kite": 1.6, &"tower": 1.2, &"banner": 1.2}
## How far the body moves with a strike (it was 0.3, lost at play distance).
const ECHO_LUNGE := 0.5
## How many cubes long each echo is, grip to tip (so its size can be set to reach the target).
const ECHO_LENGTH := {&"sword": 16.5, &"spear": 20.5, &"lance": 17.5, &"axe": 12.0, &"hookaxe": 12.0, &"mace": 13.0,
	&"hammer": 15.0, &"greataxe": 15.0, &"hook": 6.5, &"glaive": 20.0, &"shield": 4.5, &"tower": 11.0, &"kite": 8.0,
	&"banner": 19.0, &"dagger": 11.0, &"staff": 17.0}

## The palette the echoes being made now use: the Vanguard's crimson-orange or the Sentinel's steel.
var _ec_body := ECHO_COLOR
var _ec_deep := ECHO_DEEP
var _ec_light := ECHO_LIGHT

func _echo_palette(steel: bool) -> void:
	_ec_body = STEEL if steel else ECHO_COLOR
	_ec_deep = STEEL_DEEP if steel else ECHO_DEEP
	_ec_light = STEEL_LIGHT if steel else ECHO_LIGHT

## The Vanguard skill's echo: [shape, how it strikes]. Every skill strikes its own way (owner, 2026-11-16: "every skill
## should not look the same, it can reuse model but the animation/motion should not").
func _echo_plan(user: Unit, ability: Ability) -> Array:
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	match id:
		&"lunge":
			return [_echo_of_weapon(user, ability), &"thrust"]
		&"haymaker":
			return [_echo_of_weapon(user, ability), &"swing"]
		&"break_open":
			return [_echo_of_weapon(user, ability), &"chop"]
		&"shockwave_slam":
			return [&"hammer", &"slam"]
		&"pounce":
			return [&"spear", &"vault"]
		&"run_down":
			return [&"lance", &"charge"]
		&"skullsplitter":
			return [&"greataxe", &"fall"]
		&"chain_drag":
			return [&"hook", &"drag"]
		&"explosive_breach":
			return [&"shield", &"burst"]
		&"wide_cut":
			return [&"glaive", &"sweep"]
		&"hook_cut":
			return [&"hookaxe", &"yank"]
	return [_echo_of_weapon(user, ability), &"swing"]

## The wielder's melee family as an echo shape (a sword when it holds none of the four).
func _echo_of_weapon(user: Unit, ability: Ability) -> StringName:
	var w = user.weapon_for(ability)
	if w == null:
		return &"sword"
	match w.weapon_type:
		Weapons.Type.SPEAR:
			return &"spear"
		Weapons.Type.AXE:
			return &"axe"
		Weapons.Type.MACE:
			return &"mace"
		Weapons.Type.DAGGER:
			return &"dagger"
		Weapons.Type.STAFF:
			return &"staff"
	return &"sword"

## One outlined cube of an echo at grid spot (`x`, `y`, `z`), `w` wide, `h` tall.
func _echo_cube(parent: Node3D, x: float, y: float, z: float, color: Color, w := 1.0, h := 1.0, d := 1.0) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _box("echo_cube", Vector3.ONE * ECHO_CUBE)
	mi.material_override = _glow_material(color, false)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(x, y, z) * ECHO_CUBE
	mi.scale = Vector3(w, h, d)
	parent.add_child(mi)

## A weapon or shield built of cubes along +y from its grip (the node's origin), heavy medieval: forged in the palette,
## fitted with dark iron (guards, bands, rims, rivets) and leather wraps, its edges nicked.
func _echo_model(shape: StringName) -> Node3D:
	var m := Node3D.new()
	var body := _ec_body
	var deep := _ec_deep
	var edge := _ec_light
	var iron := ECHO_IRON
	var wrap := ECHO_WRAP
	match shape:
		&"sword":   # a broad arming sword: wrapped grip, iron guard with bright ends, a fuller, two nicks in its edges
			_echo_cube(m, 0, 0, 0, iron, 1.5, 1.0, 1.5)
			for y in range(1, 4):
				_echo_cube(m, 0, y, 0, wrap if y % 2 == 1 else iron, 0.9, 1.0, 0.9)
			for x in range(-3, 4):
				_echo_cube(m, x, 4, 0, edge if absi(x) == 3 else iron, 1.0, 1.0, 1.2)
			for y in range(5, 15):
				_echo_cube(m, 0, y, 0, deep, 0.7)
				_echo_cube(m, -0.85, y, 0, body)
				_echo_cube(m, 0.85, y, 0, body)
				if y != 8:
					_echo_cube(m, 1.6, y, 0, edge, 0.5, 1.0, 0.6)
				if y != 11:
					_echo_cube(m, -1.6, y, 0, edge, 0.5, 1.0, 0.6)
			_echo_cube(m, 0, 15, 0, body, 1.9)
			_echo_cube(m, 0, 16, 0, edge, 0.8)
		&"spear":   # an ash shaft bound with iron rings, a socketed leaf blade
			for y in 12:
				var ring := y % 4 == 0
				_echo_cube(m, 0, y, 0, iron if ring else wrap, 1.6 if ring else 1.2, 1.0, 1.6 if ring else 1.2)
			_echo_cube(m, 0, 12, 0, iron, 1.7, 1.0, 1.7)
			var leaf := [1, 2, 3, 3, 2, 1, 0]
			for i in leaf.size():
				for x in range(-leaf[i], leaf[i] + 1):
					_echo_cube(m, x, 13 + i, 0, deep if x == 0 else (edge if absi(x) == leaf[i] else body), 1.0, 1.0, 0.9)
			_echo_cube(m, 0, 20, 0, edge, 0.7)
		&"lance":   # a jousting lance: a wrapped grip, an iron vamplate, a long tapering banded shaft
			for y in 3:
				_echo_cube(m, 0, y, 0, wrap, 0.9, 1.0, 0.9)
			for x in range(-2, 3):
				for z in range(-2, 3):
					var r := Vector2(x, z).length()
					if r <= 2.3:
						_echo_cube(m, x, 3, z, edge if r > 1.5 else iron)
			for y in range(4, 17):
				var w := lerpf(1.8, 0.6, float(y - 4) / 12.0)
				_echo_cube(m, 0, y, 0, deep if y % 3 == 0 else body, w, 1.0, w)
			_echo_cube(m, 0, 17, 0, edge, 0.5)
		&"axe", &"hookaxe":   # a bearded axe: wrapped haft, iron socket and rivet, the head's bright bit
			for y in 12:
				_echo_cube(m, 0, y, 0, iron if y == 0 or y == 11 else wrap, 0.9, 1.0, 0.9)
			var reach := [2, 2, 3, 4, 4, 3]   # rows 6 to 11
			for i in reach.size():
				for x in range(1, reach[i] + 1):
					_echo_cube(m, x, 6 + i, 0, edge if x == reach[i] else (iron if x == 1 else body), 1.0, 1.0, 0.8)
			_echo_cube(m, 1, 9, 0.6, edge, 0.5, 0.5, 0.5)
			if shape == &"hookaxe":   # a spur hooked back the other way
				_echo_cube(m, -1, 10, 0, iron)
				_echo_cube(m, -2, 10, 0, body)
				_echo_cube(m, -3, 9, 0, body)
				_echo_cube(m, -3, 8, 0, edge)
		&"mace":   # a flanged mace: wrapped haft, an iron head with four flanges, a spike on top
			for y in 8:
				_echo_cube(m, 0, y, 0, iron if y == 0 or y == 7 else wrap, 0.9, 1.0, 0.9)
			for y in range(8, 12):
				_echo_cube(m, 0, y, 0, iron, 1.4, 1.0, 1.4)
				for d: Vector2 in [Vector2(1.3, 0), Vector2(-1.3, 0), Vector2(0, 1.3), Vector2(0, -1.3)]:
					var c := edge if y == 9 or y == 10 else body
					_echo_cube(m, d.x, y, d.y, c, 0.6 if d.y == 0 else 1.0, 1.0, 1.0 if d.y == 0 else 0.6)
			_echo_cube(m, 0, 12, 0, edge, 0.6, 1.2, 0.6)
		&"hammer":   # a war maul: wrapped haft with iron bands, a heavy banded head with bright faces
			for y in 11:
				var band := y % 4 == 0
				_echo_cube(m, 0, y, 0, iron if band else wrap, 1.1 if band else 0.9, 1.0, 1.1 if band else 0.9)
			for y in range(11, 15):
				for x in range(-3, 4):
					for z in range(-1, 2):
						var c := body
						if absi(x) == 3:
							c = edge
						elif absi(x) == 1 or y == 11 or y == 14:
							c = iron
						_echo_cube(m, x, y, z, c)
		&"greataxe":   # a double-bitted great axe on a long banded haft, a chip out of one edge, a spike on top
			for y in 14:
				_echo_cube(m, 0, y, 0, iron if y % 5 == 0 else wrap)
			for y in range(8, 14):
				var reach := 4 - int(absi(y - 11) / 2.0)
				for x in range(1, reach + 1):
					var c := edge if x == reach else (iron if x == 1 else body)
					if not (x == reach and y == 10):
						_echo_cube(m, x, y, 0, c, 1.0, 1.0, 0.8)
					_echo_cube(m, -x, y, 0, c, 1.0, 1.0, 0.8)
			_echo_cube(m, 0, 14, 0, edge, 0.6, 1.3, 0.6)
		&"hook":   # an iron hook on the end of a chain
			for y in 4:
				_echo_cube(m, 0, y, 0, iron, 0.6 if y % 2 == 0 else 1.0, 1.0, 1.0 if y % 2 == 0 else 0.6)
			for p: Vector2 in [Vector2(0, 4), Vector2(0, 5), Vector2(1, 6), Vector2(2, 6), Vector2(3, 5), Vector2(3, 4)]:
				_echo_cube(m, p.x, p.y, 0, body, 1.1, 1.1)
			_echo_cube(m, 2.6, 3.2, 0, edge, 0.8, 0.8)
		&"glaive":   # a pole with iron bands and a long single-edged blade, a spike on its back
			for y in 11:
				_echo_cube(m, 0, y, 0, iron if y % 5 == 0 else wrap, 1.3, 1.0, 1.3)
			_echo_cube(m, 0, 11, 0, iron, 1.7, 1.0, 1.7)
			for i in 8:
				var x := float(i) / 3.0
				_echo_cube(m, x - 0.9, 12 + i, 0, deep, 1.0, 1.0, 0.9)
				_echo_cube(m, x + 0.5, 12 + i, 0, body, 1.8, 1.0, 0.9)
				_echo_cube(m, x + 1.75, 12 + i, 0, edge if i != 4 else body, 0.7, 1.0, 0.9)
			_echo_cube(m, -1.8, 13, 0, edge, 1.0, 0.8)
		&"shield":   # a round shield: planks in an iron rim, straps across, a bright boss; face toward +z
			for x in range(-4, 5):
				for y in range(-4, 5):
					var r := Vector2(x, y).length()
					if r <= 4.3:
						_echo_cube(m, x, y, 0, iron if r > 3.5 else (deep if x == 0 or y == 0 else body))
			_echo_cube(m, 0, 0, 1, edge, 1.6, 1.6)
		&"tower":   # a tall plank shield on its foot: iron rim and bands, rivets, a boss; face toward +z
			for x in range(-2, 3):
				for y in 11:
					var c := body
					if absi(x) == 2 or y == 0 or y == 10:
						c = iron
					elif y == 3 or y == 7:
						c = deep
					_echo_cube(m, x, y, 0, c)
			for p: Vector2 in [Vector2(-2, 3), Vector2(2, 3), Vector2(-2, 7), Vector2(2, 7)]:
				_echo_cube(m, p.x, p.y, 0.6, edge, 0.5, 0.5, 0.5)
			_echo_cube(m, 0, 5, 0.8, edge, 1.5, 1.5)
		&"kite":   # a heater shield, point down at the origin: iron rim, a bright cross on its face
			var half := [0, 1, 1, 2, 2, 2, 2, 2]
			for y in 8:
				for x in range(-half[y], half[y] + 1):
					var c := iron if (absi(x) == half[y] or y == 7) else body
					if (x == 0 and y >= 2 and y <= 6) or (y == 5 and absi(x) == 1):
						c = edge
					_echo_cube(m, x, y, 0, c)
		&"dagger":   # a rondel dagger: iron pommel, wrapped grip, small iron guard, a narrow blade with a fuller and a bright edge
			_echo_cube(m, 0, 0, 0, iron, 1.3, 1.0, 1.3)
			for y in range(1, 3):
				_echo_cube(m, 0, y, 0, wrap, 0.8, 1.0, 0.8)
			for x in range(-1, 2):
				_echo_cube(m, x, 3, 0, iron if x == 0 else edge, 1.0, 0.8, 1.0)
			for y in range(4, 9):
				_echo_cube(m, 0, y, 0, deep, 0.7)
				_echo_cube(m, -0.75, y, 0, body, 0.9)
				_echo_cube(m, 0.75, y, 0, edge, 0.8)
			_echo_cube(m, 0, 9, 0, body, 1.2)
			_echo_cube(m, 0, 10, 0, edge, 0.6)
		&"staff":   # a quarterstaff: an iron-shod foot, a wooden shaft wrapped at the grip, iron bands round a thick head
			_echo_cube(m, 0, 0, 0, iron, 1.0, 1.0, 1.0)
			for y in range(1, 14):
				var c := wrap if y >= 5 and y <= 7 else (BASIC_WOOD if y % 3 else BASIC_WOOD_DEEP)
				_echo_cube(m, 0, y, 0, c, 0.85, 1.0, 0.85)
			for y in range(14, 17):
				_echo_cube(m, 0, y, 0, iron if y == 14 else BASIC_WOOD, 1.4, 1.0, 1.4)
			_echo_cube(m, 0, 17, 0, BASIC_WOOD_DEEP, 1.0, 0.8, 1.0)
		&"banner":   # a war banner: iron-shod pole, a crossbar, a ragged flag with a cross, a point on top
			for y in 18:
				_echo_cube(m, 0, y, 0, iron if y < 2 else deep, 0.75, 1.0, 0.75)
			for x in range(0, 7):
				_echo_cube(m, x, 16, 0, iron, 1.0, 0.7, 0.7)
			for y in range(9, 16):
				for x in range(1, 7):
					if y == 9 and x % 2 == 0:
						continue   # its ragged hem
					_echo_cube(m, x, y, 0, edge if x == 3 or y == 13 else body, 1.0, 1.0, 0.5)
			_echo_cube(m, 0, 18, 0, edge, 0.8, 1.4, 0.8)
	return m

## A strike with a conjured echo (the Vanguard's, and the Sentinel's weapon strikes). Echoes never pivot on the unit (owner,
## 2026-11-16: "the sword clips to the unit"): each is held off it, beside it on the side the camera sees clear or over its
## head, sized so its tip just reaches the target, winds up, strikes fast with a smear of cubes behind it, and freezes a beat
## on the hit before it shatters. Every skill has its own motion: `given` is a Sentinel strike's [shape, mode].
func _stage_vanguard(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array, given: Array = []) -> void:
	var plan := given if not given.is_empty() else _echo_plan(user, ability)
	var shape: StringName = plan[0]
	var mode: StringName = plan[1]
	var aim := _primary_chest(results, center)
	var flat := Vector3(aim.x - origin.x, 0.0, aim.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var clear := _echo_clear(user, origin, fwd)
	var side: Vector3 = clear["side"]
	var lift: Vector3 = clear["lift"]
	var up := Vector3.UP
	var ground := stage.cell_top(cell) if battle.grid.has_tile(cell) else center
	if mode == &"bastion" or (plan.size() > 2 and plan[2] == true):
		# The Sentinel's guard (owner, 2026-11-16, from Bastion Blow): a tower shield heaves up at your screen-right side
		# first, then the weapon strikes from the other side, clear of it
		# Bastion Blow then backhands from the shield's other side; the rest keep their clear side and the shield takes the
		# other one, so neither ends up over the unit
		var far := _far_spots(origin, 0.7)
		var right: Vector3 = far[0] - origin
		var spot: Vector3 = far[0] if mode == &"bastion" or side.dot(right) <= 0.0 else far[1]
		_echo_plant(&"tower", spot, _toward_camera(), 1.15, 0.8)
		await _wait(0.18)
		if mode == &"bastion" and side.dot(right) > 0.0:
			side = -side
	if mode == &"bastion":   # Bastion Blow: a backhand blow
		mode = &"swing"
	var root := Node3D.new()
	_fx_root.add_child(root)
	var model := _echo_model(shape)
	root.add_child(model)
	model.scale = Vector3.ONE * 0.05
	var cubes: float = ECHO_LENGTH.get(shape, 12.0)
	var t: Tween   # made right where it is used: an empty tween is dropped after a frame, and the echo forms first
	match mode:
		&"swing", &"chop":   # Haymaker: held up beside you, wound back, an arc down onto the target. Break Open: from high overhead
			var grip := origin + lift + side * (0.55 if mode == &"swing" else 0.5) + up * (1.05 if mode == &"swing" else 1.3) + fwd * (-0.1 if mode == &"swing" else 0.1)
			var aimed := _echo_aim(root, grip, aim, cubes, 1.08)
			var hit: float = aimed[0]
			var size: float = aimed[1]
			var start := 0.75 if mode == &"swing" else 0.15
			var back := 1.35 if mode == &"swing" else 0.6
			model.rotation.x = start
			_echo_form(model, size)
			_squash(user, SQUASH_CROUCH, ECHO_FORM + 0.12, 0.0)
			await _wait(ECHO_FORM)
			t = _tween()   # the wind-up: eased out, so it hangs at the top
			t.tween_property(model, "rotation:x", back, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			var end := hit - (0.22 if mode == &"swing" else 0.12)
			_echo_smear(root, back, end, cubes * ECHO_CUBE * size, ECHO_STRIKE * 0.9)
			t = _tween()
			t.tween_property(model, "rotation:x", end, ECHO_STRIKE * 0.75).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.15)
		&"thrust":   # Lunge: level beside you, pointed at the target, drawn back, then driven in
			var grip := origin + lift + side * 0.42 + up * 0.55 - fwd * 0.35
			var aimed := _echo_aim(root, grip, aim, cubes, 0.7)
			var size: float = aimed[1]
			model.rotation.x = aimed[0]
			var dir := (aim - grip).normalized()
			var length := cubes * ECHO_CUBE * size
			_echo_form(model, size)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(root, "position", grip - dir * 0.3, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			_ribbon(_fx_root, [grip - dir * 0.3 + dir * length, aim + dir * 0.15], ECHO_STRIKE * 1.2, _ec_light, 0.55, 0.6)
			t = _tween()
			t.tween_property(root, "position", aim - dir * length * 0.85, ECHO_STRIKE * 0.75).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
		&"charge":   # Run Down: a lance couched low behind you, it charges along the ground, kicking dust, and runs through
			var grip := origin + lift + side * 0.35 + up * 0.4 - fwd * 0.7
			var aimed := _echo_aim(root, grip, aim, cubes, 0.55)
			var size: float = aimed[1]
			model.rotation.x = aimed[0]
			var dir := (aim - grip).normalized()
			var length := cubes * ECHO_CUBE * size
			_echo_form(model, size)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(root, "position", grip - fwd * 0.35, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			for i in 3:
				_earth_fx(&"dust", origin.lerp(ground, float(i) / 2.0), 0.35)
			_ribbon(_fx_root, [grip + dir * length - up * 0.2, aim + dir * 0.35], ECHO_STRIKE * 1.3, _ec_body, 0.6, 0.6)
			t = _tween()
			t.tween_property(root, "position", aim + dir * 0.35 - dir * length, ECHO_STRIKE * 1.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await t.finished
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.15)
		&"fall":   # Skullsplitter: high over the target, edge down: it rises a touch, then drops
			root.position = aim + up * 1.9
			root.rotation.y = atan2(-fwd.x, -fwd.z)
			model.rotation.x = PI
			_echo_form(model, 1.2)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(root, "position:y", root.position.y + 0.3, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			var length := cubes * ECHO_CUBE * 1.2
			_ribbon(_fx_root, [root.position - up * length, aim], ECHO_STRIKE, _ec_light, 0.6, 0.6)
			t = _tween()
			t.tween_property(root, "position:y", aim.y + length - 0.1, ECHO_STRIKE).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.25)
		&"slam":   # Shockwave Slam: a maul beside you, heaved back, slammed onto the ground before you; the shock rolls out
			var grip := origin + lift + side * 0.5 + up * 0.35 - fwd * 0.15
			var aimed := _echo_aim(root, grip, ground, cubes, 1.0)
			var size: float = aimed[1]
			model.rotation.x = 0.5
			_echo_form(model, size)
			_squash(user, SQUASH_CROUCH, ECHO_FORM + 0.16, 0.0)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(model, "rotation:x", 1.2, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			_echo_smear(root, 1.2, aimed[0], cubes * ECHO_CUBE * size, ECHO_STRIKE)
			t = _tween()
			t.tween_property(model, "rotation:x", aimed[0], ECHO_STRIKE * 0.85).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
			_ring(ground, _ec_body, 0.3, 1.6, 0.35)
			_ring(ground, _ec_deep, 0.3, 2.6, 0.6)
			_earth_fx(&"dust", ground, 0.8)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.25)
		&"vault":   # Pounce (owner, 2026-11-20): the spear forms in your hands before you jump; you leap with it, winding it back
			# behind you as you rise (the charge); as you drop onto the enemy it swings down in an arc and hits it
			var holder := stage.holder_of(user)
			var from := holder.position
			var land := stage.cell_top(user.cell)
			var apex := from.lerp(land, 0.55) + up * 1.6
			var off := up * 0.95 + _toward_camera() * 0.3   # held up beside you, on the camera's side
			# the swing's plane and size, read from where it lands
			var d := aim - (land + off)
			var fd := Vector2(d.x, d.z).length()
			var yaw := atan2(-d.x, -d.z) if fd > 0.01 else atan2(-fwd.x, -fwd.z)
			var hit: float = atan2(-fd, d.y) - 0.15
			var size := clampf(d.length() * 1.05 / (cubes * ECHO_CUBE), ECHO_MIN_SIZE, 1.6)
			var length: float = cubes * ECHO_CUBE * size
			var raised := 0.35   # held up, a little back
			var back := 1.55     # wound far back behind you: the charge
			root.rotation.y = yaw
			root.position = from + off
			model.rotation.x = raised
			_echo_form(model, size)   # it appears before the jump
			_squash(user, SQUASH_CROUCH, ECHO_FORM + 0.12, 0.0)
			await _wait(ECHO_FORM + 0.12)
			_squash(user, SQUASH_STRETCH, 0.2, 0.0)
			_earth_fx(&"dust", from, 0.45)
			t = _tween()   # up, the spear winding back over the climb
			t.tween_method(func(f: float) -> void:
				var at := from.lerp(apex, f)
				if is_instance_valid(holder):
					holder.position = at
				if is_instance_valid(root):
					root.position = at + off
				if is_instance_valid(model):
					model.rotation.x = lerpf(raised, back, f), 0.0, 1.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			await t.finished
			for i in 3:   # the charge gathering at the top
				_burst(root.global_position + root.global_transform.basis * (Vector3(0.0, cos(back), sin(back)) * length * (0.4 + i * 0.25)), _ec_light, false)
			await _wait(0.16)
			# the drop and the swing, together: down beside the enemy as the spear comes over and down into it
			_echo_smear(root, back, hit, length, 0.24)
			t = _tween()
			t.tween_method(func(f: float) -> void:
				var at := apex.lerp(land, f)
				if is_instance_valid(holder):
					holder.position = at
				if is_instance_valid(root):
					root.position = at + off
				if is_instance_valid(model):
					model.rotation.x = lerpf(back, hit, f), 0.0, 1.0, 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
			stage.release_rest(user)
			origin = land
			_squash(user, SQUASH_HIT, 0.05, RECOVER_TIME)
			_ring(ground, _ec_body, 0.25, 1.4, 0.3)
			_earth_fx(&"dust", land, 0.6)
			_earth_fx(&"dust", ground, 0.5)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST, 0.22)
		&"drag":   # Chain Drag: the hook is lobbed high on its chain, bites, and is dragged back low along the ground
			var start := origin + lift + side * 0.3 + up * 0.9
			root.position = start
			root.rotation.y = atan2(-fwd.x, -fwd.z)
			model.rotation.x = -PI * 0.5
			_echo_form(model, 1.15)
			await _wait(ECHO_FORM)
			var bite := aim + up * 0.1
			_ribbon(_fx_root, [start, start.lerp(bite, 0.5) + up * 0.9, bite], 0.3, ECHO_IRON, 0.4, 0.9)   # its chain
			t = _tween()
			t.tween_method(func(f: float) -> void:
				root.position = start.lerp(bite, f) + up * sin(PI * f) * 0.9
				model.rotation.x = lerpf(-PI * 0.5, -PI * 0.95, f), 0.0, 1.0, 0.28)
			await t.finished
			_burst(aim, _ec_body, false)
			_echo_lunge(user, origin, -fwd)
			_earth_fx(&"dust", ground, 0.5)
			t = _tween()
			t.tween_property(root, "position", origin + fwd * 0.6 + side * 0.2 + up * 0.15, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await t.finished
		&"yank":   # Hook Cut: the hooked axe swings in level from your far side, bites, and is yanked back toward you
			var grip := origin + lift + side * 0.5 + up * 0.7
			var aimed := _echo_aim(root, grip, aim, cubes, 1.0)
			var yaw := root.rotation.y
			model.rotation.x = aimed[0]
			root.rotation.y = yaw - 1.0
			_echo_form(model, aimed[1])
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(root, "rotation:y", yaw - 1.3, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			t = _tween()
			t.tween_property(root, "rotation:y", yaw + 0.1, ECHO_STRIKE * 0.7).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
			_burst(aim, _ec_body, false)
			t = _tween().set_parallel(true)
			t.tween_property(root, "position", grip - fwd * 0.4, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			t.tween_property(root, "rotation:y", yaw + 0.4, 0.16)
			await t.finished
		&"burst":   # Explosive Breach: a shield forms flat round your feet, face out, and bursts outward
			model.rotation.x = -PI * 0.5
			root.position = origin + up * 0.08 + _toward_camera() * 0.35   # in front of you, where the sprite doesn't hide it
			_echo_form(model, 1.0)
			_squash(user, SQUASH_CROUCH, ECHO_FORM + 0.1, 0.0)
			await _wait(ECHO_FORM + 0.05)
			_squash(user, SQUASH_STRETCH, 0.1, RECOVER_TIME)
			t = _tween()
			t.tween_property(model, "scale", Vector3.ONE * 3.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_ring(origin, _ec_body, 0.4, 2.4, 0.35)
			_ring(origin, _ec_deep, 0.3, 1.5, 0.3)
			_earth_fx(&"dust", origin, 0.8)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.7, 0.18)
			await t.finished
		&"sweep", &"low":   # Wide Cut: a glaive over your head, angled down, swept round. Hamstring: the other way, at the legs
			var grip := origin + up * 1.3
			var aimed := _echo_aim(root, grip, aim if mode == &"sweep" else center + up * 0.15, cubes, 1.1)
			var size: float = aimed[1]
			var yaw := root.rotation.y
			var turn := 1.0 if mode == &"sweep" else -1.0
			model.rotation.x = aimed[0]
			root.rotation.y = yaw + 1.2 * turn
			_echo_form(model, size)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(root, "rotation:y", yaw + 1.55 * turn, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			var arc: Array = []
			for i in 9:
				var y := lerpf(yaw + 1.55 * turn, yaw - 0.7 * turn, float(i) / 8.0)
				arc.append(grip + Basis(Vector3.UP, y) * (Basis(Vector3.RIGHT, aimed[0]) * Vector3.UP) * cubes * ECHO_CUBE * size)
			_ribbon(_fx_root, arc, ECHO_STRIKE * 1.4, _ec_body, 0.8, 0.55)
			t = _tween()
			t.tween_property(root, "rotation:y", yaw - 0.7 * turn, ECHO_STRIKE * 1.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
		&"throw":   # Reprisal: the weapon forms over you and is hurled end over end into the enemy
			var start := origin + up * 1.4 + side * 0.2
			root.position = start
			root.rotation.y = atan2(-fwd.x, -fwd.z)
			_echo_form(model, ECHO_MIN_SIZE)
			await _wait(ECHO_FORM)
			_echo_lunge(user, origin, fwd)
			var length := cubes * ECHO_CUBE * ECHO_MIN_SIZE
			var stop := aim - (fwd * 0.95 - up * 0.31) * length * 0.9
			t = _tween()
			t.tween_method(func(f: float) -> void:
				root.position = start.lerp(stop, f) + up * sin(PI * f) * 0.4
				model.rotation.x = -f * PI * 2.6, 0.0, 1.0, 0.28)
			await t.finished
		&"rise":   # Counter Cut: from low before you, a rising cut up through the enemy
			var grip := origin + lift + side * 0.65 + up * 0.95 + fwd * 0.05
			var aimed := _echo_aim(root, grip, aim, cubes, 1.2)
			var size: float = aimed[1]
			model.rotation.x = -2.3
			_echo_form(model, size)
			_squash(user, SQUASH_CROUCH, ECHO_FORM + 0.1, 0.0)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(model, "rotation:x", -2.5, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			var end: float = aimed[0] + 0.85
			_echo_smear(root, -2.5, end, cubes * ECHO_CUBE * size, ECHO_STRIKE * 0.8)
			t = _tween()
			t.tween_property(model, "rotation:x", end, ECHO_STRIKE * 0.65).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
		&"flourish":   # Taunting Blow: twirled once level over your head, a taunt, then chopped down onto the enemy
			var grip := origin + lift + side * 0.5 + up * 1.3 + fwd * 0.1
			var aimed := _echo_aim(root, grip, aim, cubes, 1.08)
			var size: float = aimed[1]
			var yaw := root.rotation.y
			model.rotation.x = -PI * 0.5
			_echo_form(model, size)
			await _wait(ECHO_FORM)
			t = _tween().set_parallel(true)
			t.tween_property(root, "rotation:y", yaw + TAU, 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t.tween_property(model, "rotation:x", 0.6, 0.38).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			var end: float = aimed[0] - 0.12
			_echo_smear(root, 0.6, end, cubes * ECHO_CUBE * size, ECHO_STRIKE * 0.9)
			t = _tween()
			t.tween_property(model, "rotation:x", end, ECHO_STRIKE * 0.75).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
		&"pin":   # Pin Down: point down high over the target, it drops and drives into the ground through it
			var length := cubes * ECHO_CUBE * ECHO_MIN_SIZE
			root.rotation.y = atan2(-fwd.x, -fwd.z)
			model.rotation.x = PI
			root.position = ground + up * (length + 0.8)
			_echo_form(model, ECHO_MIN_SIZE)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(root, "position:y", root.position.y + 0.25, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			_ribbon(_fx_root, [root.position - up * length, ground], ECHO_STRIKE, _ec_body, 0.6, 0.6)
			t = _tween()
			t.tween_property(root, "position:y", ground.y + length * 0.8, ECHO_STRIKE).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
			_ring(ground, _ec_body, 0.25, 1.4, 0.35)
			_earth_fx(&"dust", ground, 0.6)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.7, 0.2)
		&"bash":   # Shield Bash: a tower shield beside you, face to the target, drawn back and rammed in
			var grip := origin + lift + side * 0.6 + up * 0.3 - fwd * 0.1
			root.position = grip
			var d := Vector3(aim.x - grip.x, 0.0, aim.z - grip.z).normalized()
			root.rotation.y = atan2(d.x, d.z)
			_echo_form(model, 1.05)
			await _wait(ECHO_FORM)
			t = _tween()
			t.tween_property(root, "position", grip - d * 0.25, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			await t.finished
			_echo_lunge(user, origin, fwd)
			t = _tween()
			t.tween_property(root, "position", Vector3(aim.x, grip.y, aim.z) - d * 0.4, ECHO_STRIKE * 0.7).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			await t.finished
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.15)
	_echo_shatter(root, model, aim)

## The Sentinel (owner, 2026-11-16): the Vanguard's conjuring in steel, turned to holding the line. Its weapon strikes
## conjure the wielder's own weapon (their dice come from it), each with its own motion; its guards and buffs conjure the
## bulwark, each moving its own way: tower shields heave up, slam down, slide together, build up plank by plank or are
## thrown; kite shields flip up, circle, or hang over a guarded unit; a chain binds two; a banner is planted; a spear circles.
## Always beside, behind (from the camera) or over a unit, never over its sprite.
func _stage_sentinel(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var strike := _sentinel_strike(user, ability, id)
	if not strike.is_empty():
		await _stage_vanguard(user, origin, center, cell, ability, results, strike)
		return
	var allies: Array[Vector3] = []
	var foes: Array[Vector3] = []
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if u == user or not stage.has_unit(u):
			continue
		if u.side == user.side:
			allies.append(stage.unit_rest(u))
		else:
			foes.append(stage.unit_rest(u))
	var ally := allies[0] if not allies.is_empty() else center
	var up := Vector3.UP
	var face := _toward_camera()
	var to_ally := Vector3(ally.x - origin.x, 0.0, ally.z - origin.z)
	to_ally = to_ally.normalized() if to_ally.length() > 0.05 else Vector3.ZERO
	match id:
		&"challenge":   # a war banner planted beside you, a wave out, each challenged enemy marked with a shield
			_squash(user, SQUASH_CROUCH, 0.12, 0.0)
			_echo_plant(&"banner", _far_spots(origin, 0.5)[0], face, 1.1, 0.6)
			await _wait(0.2)
			_squash(user, SQUASH_STRETCH, 0.1, RECOVER_TIME)   # the rally: up tall as the wave goes out
			_ring(origin, _ec_body, 0.4, float(ability.area_radius) + 0.8, 0.45)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.4, 0.15)
			for f in foes:
				_echo_drop(&"kite", f + up * 1.25, face, 0.6, 0.3, 0.5)
			await _wait(0.35)
		&"shared_burden":   # a chain binds you to the ally; a shield hangs over each of you
			_echo_lunge(user, origin, to_ally)   # you lean in to take the weight
			_ribbon(_fx_root, [stage.unit_chest(user), ally + up * 0.6], 0.6, ECHO_IRON, 1.2, 0.9)
			await _wait(0.12)
			_echo_hover(&"kite", ally + up * 1.25, 0.75, 0.4)
			_echo_hover(&"kite", origin + up * 1.25, 0.6, 0.4)
			await _wait(0.4)
		&"shield_wall":   # three tower shields slide in from the sides and lock into a wall behind you
			var far := _far_spots(origin, 0.75)
			var back: Vector3 = (far[2] - origin).normalized()
			var across: Vector3 = (far[0] - origin).normalized()
			var mid := origin + back * 0.75
			_squash(user, SQUASH_CROUCH, 0.14, 0.0)   # you set your feet as the wall comes up
			_echo_plant(&"tower", mid, back, 1.35, 0.7)
			for s: float in [-1.0, 1.0]:
				_echo_slide(&"tower", mid + across * s * 0.62, mid + across * s * 1.6, back, 1.35, 0.62)
			await _wait(0.22)
			_squash(user, SQUASH_HIT, 0.05, RECOVER_TIME)   # the wall locks: braced
			_earth_fx(&"dust", mid, 0.6)
			await _wait(0.25)
		&"hold_fast":   # shields slam down from above round you and the ground shakes; a shield over each braced ally
			_squash(user, SQUASH_CROUCH, 0.14, 0.0)
			var i := 0
			for spot: Vector3 in _far_spots(origin, 0.7):
				_echo_drop(&"tower", spot, face, 1.1, 0.4, 1.6, i * 0.05)
				i += 1
			await _wait(0.28)
			_squash(user, SQUASH_HIT, 0.05, RECOVER_TIME)   # the shields land: you take the shock
			_ring(origin, _ec_body, 0.3, 1.6, 0.35)
			_earth_fx(&"dust", origin, 0.7)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.5, 0.15)
			for a in allies:
				_echo_hover(&"kite", a + up * 1.25, 0.6, 0.3)
			await _wait(0.3)
		&"vigil":   # a line of watch to the ally, and a shield circles it once before keeping station over it
			_squash(user, SQUASH_STRETCH, 0.12, RECOVER_TIME)   # you stand tall, watching
			var from := stage.unit_chest(user) + up * 0.4
			var to := ally + up * 1.25
			_ribbon(_fx_root, [from, from.lerp(to, 0.5) + up * 0.5, to], 0.6, _ec_body, 1.1, 0.7)
			await _wait(0.15)
			_echo_orbit(&"kite", ally, 0.8, 0.4)
			await _wait(0.6)
		&"shore_up":   # a tower shield builds up plank by plank beside the ally
			_echo_lunge(user, origin, to_ally)   # you reach toward the ally as it builds
			_echo_build(&"tower", _far_spots(ally, 0.65)[0], face, 1.1, 0.45)
			await _wait(0.35)
			_ring(ally, _ec_body, 0.25, 1.3, 0.35)
			await _wait(0.25)
		&"brace":   # quick: a kite shield flips up edge-on into place beside the ally
			_echo_lunge(user, origin, to_ally)   # a quick reach toward the ally
			_echo_flip(&"kite", _far_spots(ally, 0.6)[0] + up * 0.3, face, 0.95, 0.5)
			await _wait(0.12)
			_ring(ally, _ec_body, 0.2, 1.0, 0.25)
			await _wait(0.12)
		&"guardian_leap":   # you leap toward the ally as a tower shield is thrown ahead, tumbling, and lands planted beside it
			_leap_to(user, stage.cell_top(user.cell), 0.9, 0.38)   # from where you stood to the tile the rules put you on, beside the ally
			_echo_lob(&"tower", stage.unit_chest(user), _far_spots(ally, 0.65)[0], face, 1.2, 0.45)
			await _wait(0.38)
			_ring(ally, _ec_body, 0.25, 1.3, 0.35)
			_earth_fx(&"dust", ally, 0.7)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.5, 0.15)
			await _wait(0.3)
		&"watchful_guard":   # a spear held level over your head sweeps one slow circle: the reach it guards
			_squash(user, SQUASH_STRETCH, 0.14, 0.6)   # you stand tall under it for the sweep
			_echo_circle(&"spear", origin + up * 1.25, 1.0, 0.75)
			await _wait(0.2)
			_ring(origin, _ec_body, 0.4, 2.6, 0.55)
			await _wait(0.6)
		_:
			_squash(user, SQUASH_CROUCH, 0.14, RECOVER_TIME)
			_echo_plant(&"tower", _far_spots(origin, 0.65)[0], face, 1.1, 0.4)
			await _wait(0.45)

## A Sentinel strike's echo, [shape, how it strikes], or [] for a guard or buff. A strike with weapon dice conjures the
## wielder's own weapon; each strikes its own way.
func _sentinel_strike(user: Unit, ability: Ability, id: StringName) -> Array:
	match id:
		&"reprisal":   # the third entry: the guard shield heaves up beside you first
			return [_echo_of_weapon(user, ability), &"throw", true]
		&"counter_cut":
			return [_echo_of_weapon(user, ability), &"rise", true]
		&"bastion_blow":
			return [_echo_of_weapon(user, ability), &"bastion"]
		&"taunting_blow":
			return [_echo_of_weapon(user, ability), &"flourish", true]
		&"pin_down":
			return [_echo_of_weapon(user, ability), &"pin", true]
		&"hamstring":
			return [&"glaive", &"low", true]
		&"shield_bash":
			return [&"tower", &"bash"]
	return []

## Three spots round `at`, `r` out, that the camera sees clear of the unit there: [screen right, screen left, behind].
func _far_spots(at: Vector3, r: float) -> Array:
	var right := Vector3(1.0, 0.0, 0.0)
	var back := Vector3(0.0, 0.0, -1.0)
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var b := cam.global_transform.basis
		right = Vector3(b.x.x, 0.0, b.x.z).normalized()
		back = -Vector3(b.z.x, 0.0, b.z.z).normalized()
	r *= 1.35   # clear of the sprite at the guards' new size (audit 2026-11-20, faults A and B)
	return [at + right * r, at - right * r, at + back * r]

## The flat direction toward the camera (a planted shield or banner faces it).
func _toward_camera() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return Vector3(0.0, 0.0, 1.0)
	var z := cam.global_transform.basis.z
	return Vector3(z.x, 0.0, z.z).normalized()

## A placed echo (a guard's shield or banner): its root at `at`, its face turned to `face`, at `size`. Its tweens are bound
## to it, so nothing outlives it.
func _echo_obj(shape: StringName, at: Vector3, face: Vector3, size: float) -> Node3D:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	if Vector2(face.x, face.z).length() > 0.01:
		root.rotation.y = atan2(face.x, face.z)
	var model := _echo_model(shape)
	model.scale = Vector3.ONE * size * float(GUARD_SCALE.get(shape, 1.0))
	root.add_child(model)
	return root

func _echo_tween(root: Node3D) -> Tween:
	var t := root.create_tween()
	t.set_speed_scale(_spd())
	return t

## Ends a placed echo's tween: it stands `hold` s, then breaks apart into cubes.
func _echo_finish(t: Tween, root: Node3D, hold: float) -> void:
	var model := root.get_child(0) as Node3D
	var c := _ec_body
	t.tween_interval(hold)
	t.tween_callback(func() -> void: _burst(root.global_position + Vector3(0.0, 0.4, 0.0), c, false))
	t.tween_property(model, "scale", Vector3.ONE * 0.02, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

func _echo_height(shape: StringName, size: float) -> float:
	return float(ECHO_LENGTH.get(shape, 10.0)) * ECHO_CUBE * size * float(GUARD_SCALE.get(shape, 1.0))

## It heaves up out of the ground at `at`. Not awaited.
func _echo_plant(shape: StringName, at: Vector3, face: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, at - Vector3(0.0, _echo_height(shape, size), 0.0), face, size)
	_burst(at + Vector3(0.0, 0.1, 0.0), _ec_light, false)
	_ring(at, _ec_deep, 0.15, 0.7, 0.3)
	var t := _echo_tween(root)
	t.tween_property(root, "position:y", at.y, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_echo_finish(t, root, hold)

## It slams down onto `at` from `fall` above, after `delay`. Not awaited.
func _echo_drop(shape: StringName, at: Vector3, face: Vector3, size: float, hold: float, fall: float, delay := 0.0) -> void:
	var root := _echo_obj(shape, at + Vector3(0.0, fall, 0.0), face, size)
	root.visible = false
	var c := _ec_deep
	var t := _echo_tween(root)
	t.tween_interval(delay)
	t.tween_callback(root.show)
	t.tween_property(root, "position:y", at.y, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: _ring(at, c, 0.15, 0.8, 0.3))
	_echo_finish(t, root, hold)

## It slides in from `from` to `at` along the ground. Not awaited.
func _echo_slide(shape: StringName, at: Vector3, from: Vector3, face: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, from, face, size)
	var t := _echo_tween(root)
	t.tween_property(root, "position", at, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_echo_finish(t, root, hold)

## It builds up from the ground row by row, in steps (planks stacked). Not awaited.
func _echo_build(shape: StringName, at: Vector3, face: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, at, face, size)
	var model := root.get_child(0) as Node3D
	model.scale = Vector3(size, 0.01, size)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void: model.scale.y = maxf(size * floorf(f * 6.0) / 6.0, 0.01), 0.0, 1.0, 0.32)
	_echo_finish(t, root, hold)

## It flips up into place round its upright axis, with a pop. Not awaited.
func _echo_flip(shape: StringName, at: Vector3, face: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, at, face, size)
	var model := root.get_child(0) as Node3D
	var yaw := root.rotation.y
	root.rotation.y = yaw + PI * 0.5
	model.scale = Vector3.ONE * size * 0.6
	var t := _echo_tween(root)
	t.set_parallel(true)
	t.tween_property(root, "rotation:y", yaw, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(model, "scale", Vector3.ONE * size, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.set_parallel(false)
	_echo_finish(t, root, hold)

## It is thrown from `from`, tumbling over in an arc, and lands planted at `at`. Not awaited.
func _echo_lob(shape: StringName, from: Vector3, at: Vector3, face: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, from, face, size)
	var model := root.get_child(0) as Node3D
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		root.position = from.lerp(at, f) + Vector3(0.0, sin(PI * f) * 1.2, 0.0)
		model.rotation.x = (1.0 - f) * TAU, 0.0, 1.0, 0.36)
	_echo_finish(t, root, hold)

## It circles once round `at` (a unit's feet) at shoulder height, rising, and settles over its head. Not awaited.
func _echo_orbit(shape: StringName, at: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, at + Vector3(0.7, 0.9, 0.0), _toward_camera(), size)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		var a := f * TAU
		var r := 0.7 * (1.0 - smoothstep(0.75, 1.0, f))
		root.position = at + Vector3(cos(a) * r, 0.9 + 0.4 * f, sin(a) * r), 0.0, 1.0, 0.45)
	_echo_finish(t, root, hold)

## It is held level at `at` (over a unit's head) and sweeps one slow circle. Not awaited.
func _echo_circle(shape: StringName, at: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, at, Vector3.ZERO, size)
	var model := root.get_child(0) as Node3D
	model.rotation.x = -PI * 0.5
	var c := _ec_body
	var arc: Array = []
	for i in 13:
		var a := TAU * float(i) / 12.0
		arc.append(at + Basis(Vector3.UP, a) * Vector3(0.0, 0.0, -1.0) * _echo_height(shape, size) * 0.92)
	_ribbon(_fx_root, arc, 0.6, c, 0.6, 0.4)
	var t := _echo_tween(root)
	t.tween_property(root, "rotation:y", TAU, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_echo_finish(t, root, hold * 0.3)

## It forms at `at` (over a unit's head), settles a little, holds `hold` s, then breaks. Not awaited.
func _echo_hover(shape: StringName, at: Vector3, size: float, hold: float) -> void:
	var root := _echo_obj(shape, at + Vector3(0.0, 0.25, 0.0), _toward_camera(), size)
	var model := root.get_child(0) as Node3D
	model.scale = Vector3.ONE * 0.05
	_echo_form(model, size)
	var t := _echo_tween(root)
	t.tween_property(root, "position:y", at.y, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_echo_finish(t, root, hold)

## Which way off the unit the echo is held: across its line of attack, on the side the camera sees clear of the sprite
## (screen right when the line runs toward or away from the camera, else the far side, so it never sits over the unit).
func _echo_side(fwd: Vector3) -> Vector3:
	var s := fwd.cross(Vector3.UP).normalized()
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return s
	var right := cam.global_transform.basis.x
	if absf(s.dot(right)) > 0.35:
		return s if s.dot(right) > 0.0 else -s
	return s if s.dot(cam.global_transform.basis.z) < 0.0 else -s

## Where an echo held beside `user` can go without being drawn over a unit (owner 2026-11-20, audit fault A): with the
## target up or down the screen, beside the unit on screen, on whichever side has no other unit near; with the target left
## or right on screen any side would cross a sprite, so it goes over the head. {side, lift}: the side vector (scaled clear of
## the sprite) and a lift added to every grip.
func _echo_clear(user: Unit, origin: Vector3, fwd: Vector3) -> Dictionary:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return {"side": _echo_side(fwd) * ECHO_CLEAR_SCALE, "lift": Vector3.ZERO}
	var b := cam.global_transform.basis
	var on_screen := Vector2(fwd.dot(b.x), -fwd.dot(b.y))
	if on_screen.length() < 0.01 or absf(on_screen.normalized().x) > 0.75:
		return {"side": Vector3.ZERO, "lift": Vector3.UP * ECHO_OVERHEAD}
	var right := Vector3(b.x.x, 0.0, b.x.z).normalized()
	var best := right
	var best_gap := -1.0
	for sgn: float in [1.0, -1.0]:
		var spot := origin + right * sgn * 0.8
		var gap := INF
		for u: Unit in battle.units:
			if u != user and u.is_alive() and stage.has_unit(u):
				gap = minf(gap, _flat_dist(spot, stage.unit_rest(u)))
		if gap > best_gap:
			best_gap = gap
			best = right * sgn
	return {"side": best * ECHO_CLEAR_SCALE, "lift": Vector3.ZERO}

## Puts `root` at `grip`, turned to face `at`, and returns [the model's tilt that points it at `at`, the size that makes a
## `cubes`-long echo reach `reach` of the way there].
func _echo_aim(root: Node3D, grip: Vector3, at: Vector3, cubes: float, reach: float) -> Array:
	root.position = grip
	var d := at - grip
	var fd := Vector2(d.x, d.z).length()
	if fd > 0.01:
		root.rotation.y = atan2(-d.x, -d.z)
	var size := clampf(d.length() * reach / (cubes * ECHO_CUBE), ECHO_MIN_SIZE, 1.6)   # never shrunk below the others (owner, 2026-11-16)
	return [atan2(-fd, d.y), size]

## A smear of cubes along the arc the echo's tip cuts, from tilt `a0` to `a1`, `length` from the grip.
func _echo_smear(root: Node3D, a0: float, a1: float, length: float, time: float) -> void:
	var pts: Array = []
	for i in 9:
		var a := lerpf(a0, a1, float(i) / 8.0)
		pts.append(root.global_transform * (Vector3(0.0, cos(a), sin(a)) * length * 0.92))
	_ribbon(_fx_root, pts, time, _ec_body, 0.8, 0.55)

## It swells into being (overshooting a little), out of a flash at its grip.
func _echo_form(model: Node3D, size: float) -> void:
	_burst(model.global_position, _ec_light, false)
	var t := _tween()
	t.tween_property(model, "scale", Vector3.ONE * size * 1.12, ECHO_FORM * 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(model, "scale", Vector3.ONE * size, ECHO_FORM * 0.3)

## The unit lunges with its echo (and settles back in _recover).
func _echo_lunge(user: Unit, origin: Vector3, fwd: Vector3) -> void:
	_squash(user, SQUASH_STRETCH, ECHO_STRIKE, RECOVER_TIME)
	_move_holder(user, origin + fwd * ECHO_LUNGE, ECHO_STRIKE, Tween.TRANS_CUBIC, Tween.EASE_IN)

## A leap from where `user` is drawn now to `to` (its new rest): crouch, an arc `height` high over `time`, a stamp and dust
## on landing. A leap sends no step for the view to play, so without this the unit was only snapped there afterwards.
func _leap_to(user: Unit, to: Vector3, height: float, time: float) -> void:
	if not stage.has_unit(user):
		return
	var holder := stage.holder_of(user)
	var from := holder.position
	if _flat_dist(from, to) < 0.3:
		stage.release_rest(user)
		return
	_squash(user, SQUASH_CROUCH, 0.08, 0.0)
	await _wait(0.08)
	_squash(user, SQUASH_STRETCH, time * 0.5, 0.0)
	_earth_fx(&"dust", from, 0.4)
	var t := _tween()
	t.tween_method(func(f: float) -> void:
		if is_instance_valid(holder):
			holder.position = from.lerp(to, f) + Vector3.UP * sin(PI * f) * height, 0.0, 1.0, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	stage.release_rest(user)   # landed: its rest is its real tile again
	_squash(user, SQUASH_HIT, 0.05, RECOVER_TIME)
	_earth_fx(&"dust", to, 0.5)

## A hop toward `dir`: crouch, an arc up `height` and `dist` out, a stamp on landing (it settles back in _recover).
func _leap(user: Unit, origin: Vector3, dir: Vector3, height: float, time: float) -> void:
	_squash(user, SQUASH_CROUCH, 0.08, 0.0)
	await _wait(0.08)
	_squash(user, SQUASH_STRETCH, time * 0.5, 0.0)
	var holder := stage.holder_of(user)
	var to := origin + dir * 0.45
	var t := _tween()
	t.tween_method(func(f: float) -> void:
		if is_instance_valid(holder):
			holder.position = origin.lerp(to, f) + Vector3.UP * sin(PI * f) * height, 0.0, 1.0, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_squash(user, SQUASH_HIT, 0.05, RECOVER_TIME)
	_earth_fx(&"dust", to, 0.4)

## On the hit the echo freezes a beat (the weight of the blow), then breaks apart: a spray of its cubes, and it shrinks away.
func _echo_shatter(root: Node3D, model: Node3D, at: Vector3) -> void:
	_burst(at, _ec_body, true)
	_burst(at + Vector3(0.0, 0.2, 0.0), _ec_deep, false)
	var foot := at - Vector3(0.0, 0.55, 0.0)   # the hit reaches the ground under the target (audit fault D)
	_ring(foot, _ec_light, 0.15, 1.1, 0.28)
	_earth_fx(&"dust", foot, 0.45)
	var t := root.create_tween()
	t.set_speed_scale(_spd())
	t.tween_interval(0.07)
	t.tween_property(model, "scale", model.scale * 1.08, 0.04)
	t.tween_property(model, "scale", Vector3.ONE * 0.02, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

# --- The Assassin: nightshade and smoke (owner, 2026-11-16). Its colour is nightshade, a deep plum-violet on black (darker and
# redder than the Thunderer's violet); the casts' charcoal smoke stays its base. No conjured weapons (owner: the dagger echo
# read as "a generic sword skill like the warrior's"): the assassin itself blurs through its moves, leaving fading plum-black
# afterimages of its own sprite, cuts flash on the target, a mark hangs over a chosen one. A dash stops beside the enemy, never
# in it, and nothing stays on a unit. Every skill moves its own way.
const NIGHTSHADE := Color(0.42, 0.18, 0.36)
const NIGHTSHADE_DEEP := Color(0.23, 0.09, 0.2)
const NIGHTSHADE_LIGHT := Color(0.62, 0.33, 0.55)
const SHADE_SMOKE := Color(0.3, 0.27, 0.25)   # Stage3D.SMOKE_GREY: the casts' charcoal smoke
const DASH_STOP := 0.6   # how far short of the enemy a dash stops, so the two sprites don't overlap
const DASH_ROUND := 0.85   # how wide a dash round the enemy swings

func _stage_assassin(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	_ec_body = NIGHTSHADE   # its voxel blade: the Warrior's heavy-medieval cubes, in nightshade (owner, 2026-11-16)
	_ec_deep = NIGHTSHADE_DEEP
	_ec_light = NIGHTSHADE_LIGHT
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var aim := _primary_chest(results, center)
	var flat := Vector3(aim.x - origin.x, 0.0, aim.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var side := _echo_side(fwd)
	var up := Vector3.UP
	var dest := stage.unit_rest(user)   # where a move ends: the rules already moved it
	var tile := stage.cell_top(cell) if battle.grid.has_tile(cell) else center
	var foe_at := tile
	var ally_at := tile
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if u == user or not stage.has_unit(u):
			continue
		if u.side != user.side and foe_at == tile:
			foe_at = stage.unit_rest(u)
		elif u.side == user.side and ally_at == tile:
			ally_at = stage.unit_rest(u)
	if results.is_empty() and battle.grid.has_tile(cell):   # a move or tempo skill sends no rows: the unit on its aim is the one
		var other := battle.unit_at(cell)
		if other != null and other != user and stage.has_unit(other):
			if other.side != user.side:
				foe_at = stage.unit_rest(other)
			else:
				ally_at = stage.unit_rest(other)
	var near := origin + fwd * maxf(flat.length() - DASH_STOP, 0.25)   # beside the enemy, on your side of it, never in it
	var t: Tween
	match id:
		&"smokescreen":   # a smoke bomb flicked from the hand bursts on the tile; a plum spark in the smoke
			_squash(user, SQUASH_CROUCH, 0.12, RECOVER_TIME)
			await _wait(0.12)
			await _smoke_bomb(stage.unit_chest(user), tile + up * 0.15, 0.32)
			_smoke(tile + up * 0.3)
			_pyro_fx(&"smoke_ring", tile, 1.2)
			_glint(tile + up * 0.5, 0.8)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.3, 0.12)
			await _wait(0.2)
		&"vanish":   # gone in a puff, a plum shadow of you left behind; out of another puff on the smoke tile
			_afterimage(user, 0.8, 0.55)
			_smoke(origin + up * 0.4)
			_pyro_fx(&"smoke_ring", origin, 0.6)
			_fade_unit(user, 0.0, 0.1)
			await _wait(0.25)
			_blink_to(user, dest)
			_smoke(dest + up * 0.4)
			_pyro_fx(&"smoke_ring", dest, 0.6)
			_fade_unit(user, 1.0, 0.2, 0.05)
			await _wait(0.2)
		&"lurk":   # smoke curls round you; you sink to a shadow in it, a plum glint where your eyes are
			_pyro_fx(&"smoke_ring", origin, 0.5)
			_smoke(origin + up * 0.2)
			_fade_unit(user, 0.4, 0.25)
			await _wait(0.3)
			_glint(stage.unit_chest(user) + up * 0.25, 0.8)
			await _wait(0.35)
			_fade_unit(user, 1.0, 0.3, 0.2)
		&"shadowstep":   # you vanish and a string of shadows runs round the enemy; you rise out of the last, behind it
			_fade_unit(user, 0.0, 0.08)
			_smoke(origin + up * 0.3)
			var mid := foe_at + side * DASH_ROUND
			_ghost_trail(user, [origin, origin.lerp(mid, 0.5) + side * 0.2, mid, dest], 0.3, 6)
			await _wait(0.32)
			_blink_to(user, dest)
			_pyro_fx(&"smoke_ring", dest, 0.5)
			_fade_unit(user, 1.0, 0.12, 0.0)
			await _wait(0.15)
		&"slip_the_net":   # a quick low dart to the new tile, shadows strung behind
			_squash(user, SQUASH_STRETCH, 0.1, RECOVER_TIME)
			_pyro_fx(&"smoke_ring", origin, 0.4)
			await _dash(user, [origin, origin.lerp(dest, 0.5) + side * 0.2, dest], 0.16, 4)
		&"evade":   # you sway left and right too fast to follow: a shadow left on each side
			await _dash(user, [origin, origin + side * 0.3], 0.07, 1)
			await _dash(user, [origin + side * 0.3, origin - side * 0.3], 0.1, 2)
			await _dash(user, [origin - side * 0.3, origin], 0.08, 1)
			_glint(stage.unit_chest(user) + side * 0.2, 0.7)
			await _wait(0.12)
		&"exploit":   # the blade drawn, a blur in, two cuts crossing, a blur back
			var b := _blade_on(user, fwd, side)
			await _wait(ECHO_FORM)
			await _dash(user, [origin, near], 0.1, 3)
			_blade_cut(b)
			_cut_mark(aim, 0.6, NIGHTSHADE_LIGHT, 0.09)
			await _wait(0.07)
			_blade_cut(b, true)
			_cut_mark(aim + up * 0.05, -0.6, NIGHTSHADE, 0.09)
			await _wait(0.06)
			_blade_end(b, aim)
			await _dash(user, [near, origin], 0.12, 2)
		&"isolate":   # you whip round to its far side, cut down between it and its friends, and whip back
			var far := foe_at + fwd * DASH_ROUND
			var wide := foe_at + side * DASH_ROUND
			var b := _blade_on(user, fwd, side)
			await _dash(user, [origin, wide, far], 0.18, 5)
			_blade_cut(b)
			_cut_mark(aim, PI * 0.5, NIGHTSHADE_LIGHT, 0.1)
			await _wait(0.08)
			_blade_end(b, aim)
			await _dash(user, [far, wide, origin], 0.18, 4)
		&"seam_strike":   # a mark finds the seam; a single shadow of you appears at its side and one clean cut falls
			_mark(aim + up * 0.6, 1.0, 0.25)
			await _wait(0.22)
			_afterimage_at(user, foe_at + side * DASH_ROUND, 1.0, 0.45)
			var b := _blade_at(foe_at + side * DASH_ROUND * 0.7 + up * 1.1, aim)   # the shadow's blade, from above its shoulder
			await _wait(ECHO_FORM * 0.6)
			_squash(user, SQUASH_STRETCH, 0.1, RECOVER_TIME)
			_blade_drive(b, aim)
			_cut_mark(aim, PI * 0.5, NIGHTSHADE_LIGHT, 0.07)
			await _wait(0.1)
			_blade_end(b, aim)
		&"ambush":   # you sink into smoke where you stand; your shadow springs out beside the enemy and cuts twice
			_smoke(origin + up * 0.3)
			_fade_unit(user, 0.15, 0.1)
			await _wait(0.1)
			_ghost_trail(user, [origin, origin.lerp(near, 0.5) + up * 0.35, near], 0.12, 3)
			await _wait(0.12)
			_afterimage_at(user, near, 0.95, 0.4)
			var b := _blade_at(near + side * 0.3 + up * 0.6, aim)
			_blade_drive(b, aim)
			_cut_mark(aim, 0.9, NIGHTSHADE_LIGHT, 0.08)
			await _wait(0.06)
			_cut_mark(aim, -0.9, NIGHTSHADE, 0.08)
			_blade_end(b, aim)
			_fade_unit(user, 1.0, 0.2, 0.15)
			await _wait(0.1)
		&"bide":   # smoke settles round you; a plum mark hangs over the enemy whose turn you wait on
			_pyro_fx(&"smoke_ring", origin, 0.5)
			_fade_unit(user, 0.6, 0.2)
			_mark(foe_at + up * 1.6, 1.0, 0.55)
			await _wait(0.7)
			_fade_unit(user, 1.0, 0.2)
		&"pass_the_baton":   # a string of your shadows runs to the ally and into it
			_ghost_trail(user, [origin, origin.lerp(ally_at, 0.5) + up * 0.3, ally_at], 0.3, 5)
			await _wait(0.32)
			_glint(ally_at + up * 0.9, 0.9)
			await _wait(0.15)
		&"clipped_tendon":   # a low dart past its side, a level cut across the legs, and back
			var by := foe_at + side * DASH_STOP - fwd * 0.2
			_squash(user, SQUASH_CROUCH, 0.1, RECOVER_TIME)
			var b := _blade_on(user, fwd, side, true)
			await _dash(user, [origin, by], 0.12, 4)
			_blade_cut(b)
			_cut_mark(foe_at + up * 0.2, 0.0, NIGHTSHADE_LIGHT, 0.09)
			await _wait(0.07)
			_blade_end(b, foe_at + up * 0.2)
			await _dash(user, [by, origin], 0.13, 2)
		&"spoil_the_guard":   # a leap in, an X across the neck, a leap back
			var b := _blade_on(user, fwd, side)
			await _dash(user, [origin, origin.lerp(near, 0.5) + up * 0.45, near], 0.14, 3)
			var neck := aim + up * 0.32
			_blade_cut(b)
			_cut_mark(neck, 0.8, NIGHTSHADE_LIGHT, 0.08)
			await _wait(0.07)
			_blade_cut(b, true)
			_cut_mark(neck, -0.8, NIGHTSHADE, 0.08)
			await _wait(0.06)
			_blade_end(b, neck)
			await _dash(user, [near, origin.lerp(near, 0.5) + up * 0.3, origin], 0.14, 2)
		&"slip_the_reflex":   # a feint: your shadow lunges at one side and it turns to it; you strike from the other
			_ghost_trail(user, [origin, foe_at + side * DASH_STOP], 0.1, 3)
			await _wait(0.12)
			var b := _blade_on(user, fwd, -side)
			await _dash(user, [origin, origin.lerp(foe_at, 0.4) - side * 0.5, foe_at - side * DASH_STOP], 0.12, 3)
			_blade_cut(b)
			_cut_mark(aim, -0.5, NIGHTSHADE_LIGHT, 0.08)
			await _wait(0.08)
			_blade_end(b, aim)
			await _dash(user, [foe_at - side * DASH_STOP, origin], 0.13, 2)
		&"pendulum":   # you swing in on one arc, cut at its lowest point, and swing back out on the other
			var b := _blade_on(user, fwd, side)
			await _dash(user, [origin, origin.lerp(near, 0.5) + side * 0.4, near], 0.14, 4)
			_blade_cut(b)
			_cut_mark(aim, 0.2, NIGHTSHADE_LIGHT, 0.09)
			await _wait(0.07)
			_blade_end(b, aim)
			await _dash(user, [near, origin.lerp(near, 0.5) - side * 0.4, origin], 0.14, 4)
		&"pivot_throw":   # a ring of your shadows wheels round the enemy before you trade places
			_pyro_fx(&"smoke_ring", origin, 0.4)
			_pyro_fx(&"smoke_ring", foe_at, 0.4)
			var ring: Array = []
			var start := atan2(origin.z - foe_at.z, origin.x - foe_at.x)
			for i in 9:
				var a := start + TAU * float(i) / 8.0
				ring.append(foe_at + Vector3(cos(a), 0.0, sin(a)) * DASH_ROUND)
			_ghost_trail(user, ring, 0.3, 8)
			await _wait(0.32)
			await _pivot_play()
		_:   # any other: the blade drawn, a blur in, a cut, a blur back
			var b := _blade_on(user, fwd, side)
			await _dash(user, [origin, near], 0.1, 3)
			_blade_cut(b)
			_cut_mark(aim, 0.5, NIGHTSHADE_LIGHT, 0.09)
			await _wait(0.08)
			_blade_end(b, aim)
			await _dash(user, [near, origin], 0.12, 2)

const BLADE_SIZE := 1.25   # the Assassin's voxel blade (the dagger echo): smaller than the Warrior's weapons, still readable

## The Assassin's voxel blade held at `u`'s leading side, pointing ahead along `fwd` and raised: it rides the unit's holder,
## so it goes with every dash. `low`: held low, for a cut at the legs. Returns [root, model].
func _blade_on(u: Unit, fwd: Vector3, side: Vector3, low := false) -> Array:
	var root := Node3D.new()
	if stage.has_unit(u):
		stage.holder_of(u).add_child(root)
	else:
		_fx_root.add_child(root)
	root.position = side * 0.38 + Vector3.UP * (0.3 if low else 0.6)
	root.rotation.y = atan2(-fwd.x, -fwd.z)
	var model := _echo_model(&"dagger")
	root.add_child(model)
	model.scale = Vector3.ONE * 0.05
	model.rotation.x = -PI * 0.5 + (0.15 if low else 0.7)   # forward, tipped up
	_echo_form(model, BLADE_SIZE)
	return [root, model]

## A blade standing free at `pos`, pointed at `at` (a shadow's blade). Returns [root, model].
func _blade_at(pos: Vector3, at: Vector3) -> Array:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var model := _echo_model(&"dagger")
	root.add_child(model)
	model.scale = Vector3.ONE * 0.05
	var aimed := _echo_aim(root, pos, at, 11.0, 1.0)
	model.rotation.x = float(aimed[0]) + 0.5   # drawn back a touch
	_echo_form(model, BLADE_SIZE)
	return [root, model]

## The blade cuts: a fast flick down and through (`back`: the return stroke, flicked up again).
func _blade_cut(b: Array, back := false) -> void:
	var model: Node3D = b[1]
	if not is_instance_valid(model):
		return
	var t := model.create_tween()
	t.set_speed_scale(_spd())
	t.tween_property(model, "rotation:x", -PI * 0.5 + (0.6 if back else -0.45), 0.06).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)

## A free blade drives in at `at`.
func _blade_drive(b: Array, at: Vector3) -> void:
	var root: Node3D = b[0]
	var model: Node3D = b[1]
	if not is_instance_valid(root):
		return
	var t := root.create_tween()
	t.set_speed_scale(_spd())
	t.set_parallel(true)
	t.tween_property(model, "rotation:x", model.rotation.x - 0.5, 0.07).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.tween_property(root, "position", root.position.lerp(at, 0.35), 0.07).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)

## The blade breaks into cubes at `at` after its cut.
func _blade_end(b: Array, at: Vector3) -> void:
	var root: Node3D = b[0]
	var model: Node3D = b[1]
	if is_instance_valid(root) and is_instance_valid(model):
		_echo_shatter(root, model, at)

## A plum-black copy of `u`'s sprite standing at `at` (a holder's position), fading out over `life`: an afterimage.
func _afterimage_at(u: Unit, at: Vector3, alpha: float, life: float) -> void:
	if not stage.has_unit(u):
		return
	var src := stage.sprite_of(u)
	var g := Sprite3D.new()
	var flat_tex: Texture2D = stage._silhouette(src.texture)   # a solid plum shape, not the sprite tinted: its own colours muddied it
	g.texture = flat_tex if flat_tex != null else src.texture
	g.region_enabled = src.region_enabled
	g.region_rect = src.region_rect
	g.pixel_size = src.pixel_size
	g.billboard = src.billboard
	var pose := src.get_parent() as Node3D   # leaned, slid and grown (Stage3D._pose_units)
	g.flip_h = src.flip_h
	g.offset = src.offset
	g.centered = src.centered
	g.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	g.shaded = false
	g.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS   # as the units: blended edges took a green fringe from the paper pass
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.modulate = Color(NIGHTSHADE.r, NIGHTSHADE.g, NIGHTSHADE.b, alpha)
	_fx_root.add_child(g)
	g.basis = pose.basis.scaled_local(src.scale)
	g.position = at + pose.position + pose.basis * Vector3(0.0, src.position.y, 0.0)
	var t := g.create_tween()
	t.set_speed_scale(_spd())
	t.tween_property(g, "modulate:a", 0.0, life).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(g.queue_free)

## An afterimage where `u` is drawn now.
func _afterimage(u: Unit, alpha: float, life: float) -> void:
	if stage.has_unit(u):
		_afterimage_at(u, stage.holder_of(u).position, alpha, life)

## A string of `n` afterimages along `pts`, one after another over `time`. Not awaited.
func _ghost_trail(u: Unit, pts: Array, time: float, n: int) -> void:
	var t := _tween()
	for i in n:
		var f := float(i + 1) / float(n)
		t.tween_callback(_afterimage_at.bind(u, _poly_at(pts, f), 0.75, 0.35))
		t.tween_interval(time / float(n))

## The unit itself blurs along `pts` over `time`, a string of `images` afterimages behind it.
func _dash(u: Unit, pts: Array, time: float, images: int) -> void:
	if not stage.has_unit(u):
		return
	_afterimage(u, 0.6, 0.3)
	_ghost_trail(u, pts, time, images)
	var holder := stage.holder_of(u)
	var t := _tween()
	t.tween_method(func(f: float) -> void: holder.position = _poly_at(pts, f), 0.0, 1.0, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t.finished

## The point `f` (0 to 1) of the way along the path `pts`, by length.
static func _poly_at(pts: Array, f: float) -> Vector3:
	if pts.size() == 1:
		return pts[0]
	var total := 0.0
	for i in range(1, pts.size()):
		total += (pts[i] as Vector3).distance_to(pts[i - 1])
	var d := clampf(f, 0.0, 1.0) * total
	for i in range(1, pts.size()):
		var a: Vector3 = pts[i - 1]
		var b: Vector3 = pts[i]
		var seg := a.distance_to(b)
		if d <= seg or i == pts.size() - 1:
			return a.lerp(b, d / seg if seg > 0.0 else 1.0)
		d -= seg
	return pts[pts.size() - 1]

## A thin slash mark of cubes through `at`, facing the camera, its line turned `tilt` radians.
func _cut_mark(at: Vector3, tilt: float, color: Color, time := 0.12) -> void:
	var r := Vector3.RIGHT
	var u := Vector3.UP
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		r = cam.global_transform.basis.x
		u = cam.global_transform.basis.y
	var normal := r * cos(tilt) + u * sin(tilt)
	at += _toward_camera() * 0.4   # a flash on the hit, drawn just in front of the sprite or the sprite hides it
	var pts: Array = []
	for i in 7:
		var a := tilt + lerpf(-0.75, 0.75, float(i) / 6.0)
		pts.append(at - normal * 0.6 + (r * cos(a) + u * sin(a)) * 0.6)
	_ribbon(_fx_root, pts, time, color, 0.65, 0.7)

## A four-pointed plum glint at `pos` that pops and is gone.
func _glint(pos: Vector3, size: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = pos
	root.rotation.y = atan2(_toward_camera().x, _toward_camera().z)
	var m := Node3D.new()
	root.add_child(m)
	_echo_cube(m, 0, 0, 0, NIGHTSHADE_LIGHT, 1.2, 1.2, 0.6)
	for p: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(0, 2), Vector2(0, -2)]:
		_echo_cube(m, p.x, p.y, 0, NIGHTSHADE_LIGHT if absf(p.y) < 2.0 else NIGHTSHADE, 0.6, 0.6, 0.5)
	m.scale = Vector3.ONE * 0.05
	var t := _echo_tween(root)
	t.tween_property(m, "scale", Vector3.ONE * size, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.08)
	t.tween_property(m, "scale", Vector3.ONE * 0.02, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

## A plum mark (a diamond of cubes round a bright point) hung at `pos`, facing the camera, for `hold` s.
func _mark(pos: Vector3, size: float, hold: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = pos
	root.rotation.y = atan2(_toward_camera().x, _toward_camera().z)
	var m := Node3D.new()
	root.add_child(m)
	for p: Vector2 in [Vector2(0, 2), Vector2(1, 1), Vector2(2, 0), Vector2(1, -1), Vector2(0, -2), Vector2(-1, -1), Vector2(-2, 0), Vector2(-1, 1)]:
		_echo_cube(m, p.x, p.y, 0, NIGHTSHADE, 0.9, 0.9, 0.6)
	_echo_cube(m, 0, 0, 0, NIGHTSHADE_LIGHT, 0.8, 0.8, 0.6)
	m.scale = Vector3.ONE * 0.05
	var t := _echo_tween(root)
	t.tween_property(m, "scale", Vector3.ONE * size, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(root, "position:y", pos.y - 0.12, hold).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(m, "scale", Vector3.ONE * 0.02, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

## A smoke bomb: a charcoal cube thrown from `from` in an arc, tumbling, to `at`.
func _smoke_bomb(from: Vector3, at: Vector3, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = from
	_echo_cube(root, 0, 0, 0, SHADE_SMOKE, 2.0, 2.0, 2.0)
	_echo_cube(root, 0, 1.3, 0, NIGHTSHADE, 0.6, 0.8, 0.6)   # its fuse
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		root.position = from.lerp(at, f) + Vector3(0.0, sin(PI * f) * 0.7, 0.0)
		root.rotation.z = f * TAU, 0.0, 1.0, time)
	t.tween_callback(root.queue_free)
	await t.finished

## Cinder's teleport (owner, 2026-11-20: "the teleport to orb looks bad"; chose the ember dissolve): the unit stretches up and
## breaks into embers, a trail of embers drifts to `to`, and it reforms out of a swirl of fire there, growing back from small
## (fades are for leaving only, docs/ui/motion_rules.md). It is set down on `to` itself, so the step the view held back
## plays as no move at all.
func _ember_dissolve(u: Unit, from: Vector3, to: Vector3, swap_orb := false) -> void:
	if not stage.has_unit(u):
		return
	var sprite := stage.sprite_of(u)
	# Light Step: the orb on `to` breaks up at the same moment and reforms on `from` as the unit reforms on `to`, so the two
	# are never seen on one tile (owner, 2026-11-20).
	var orb: Node3D = null
	if swap_orb:
		for id: String in _duel_orbs.keys():
			var o: Node3D = _duel_orbs[id]
			if Vector2(o.position.x - to.x, o.position.z - to.z).length() < 0.6:
				orb = o
	var orb_body: Node3D = orb.get_child(0) if orb != null else null
	var orb_size := orb_body.scale if orb_body != null else Vector3.ONE
	_pyro_fx(&"swirl", from, 0.45)
	_pyro_fx(&"embers", from)
	if orb != null:
		_pyro_fx(&"embers", to)
	# No fade: a see-through sprite over grass reads green under the watercolor pass. It narrows to a sliver and is gone.
	var t := _tween().set_parallel(true)
	t.tween_property(sprite, "scale", Vector3(0.02, 1.35, 1.0), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if orb_body != null:
		t.tween_property(orb_body, "scale", Vector3.ONE * 0.02, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await t.finished
	sprite.visible = false
	_pyro_run(&"ember_stream", [from, from.lerp(to, 0.5) + Vector3(0.0, 0.7, 0.0), to], 0.11, 0.45)
	if orb != null:
		_pyro_run(&"ember_stream", [to, to.lerp(from, 0.5) + Vector3(0.0, 0.45, 0.0), from], 0.11, 0.45)
	await _wait(0.24)
	stage.release_rest(u)
	_blink_to(u, to)
	_pyro_fx(&"swirl", to, 0.5)
	_flames(to)
	_ring(to, FIRE_COLOR, 0.2, 0.9, 0.28)
	sprite.scale = Vector3(0.2, 0.2, 1.0)
	sprite.visible = true
	_squash(u, SQUASH_STRETCH, 0.1, RECOVER_TIME)   # it grows back out of the swirl, a little tall, and settles
	if orb != null:
		orb.position = from + Vector3(0.0, 0.55, 0.0)
		_pyro_fx(&"swirl", from, 0.4)
		var r := _tween()
		r.tween_property(orb_body, "scale", orb_size * 1.3, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		r.tween_property(orb_body, "scale", orb_size, 0.1)
	if swap_orb:   # the orb is where the rules put it now: let the board's orbs move again (nothing left to fly)
		_orb_hold = maxi(_orb_hold - 1, 0)
		_tremor_shown = []
		show_tremor(battle.tremor_props())

## A tile a Verdant effect just reached (a bramble clump rising, a sprout or blossom opening): if the rules laid brambles or
## grove there, that ground grows in now instead of appearing after the cast (owner, 2026-11-20).
func _grow(at: Vector3) -> void:
	if battle == null or stage == null:
		return
	var c := Vector2i(roundi(at.x), roundi(at.z))
	var id: Variant = (battle.field.tiles.get(c, {}) as Dictionary).get("id")
	if id != null:
		stage.grow_ground(c, id)

## A tile the skill's fire just reached: if the rules made it burn, its fire stands there now (owner, 2026-11-20: the fire
## tiles "spawn out of thin air instead of the skill causing it"); the ground drawn after the cast keeps it.
func _catch(c: Vector2i) -> void:
	if battle == null or stage == null:
		return
	var tile: Dictionary = battle.field.tiles.get(c, {})
	if tile.get("id") == &"fire" or battle.field.burning_cells().has(c):
		stage.ignite(c)

var _pivot_pending := {}   # a Pivot Throw swap waiting for its shadows (Battle.pivot_swap)

## Pivot Throw's trade (owner, 2026-11-20: it snapped before its shadows played): you dart across to the enemy's tile leaving
## plum silhouettes, as it is thrown past you over your head, landing turned away on yours.
func _pivot_play() -> void:
	if _pivot_pending.is_empty():
		return
	var sw := _pivot_pending
	_pivot_pending = {}
	var user: Unit = sw["user"]
	var foe: Unit = sw["foe"]
	var a := stage.cell_top(sw["user_from"])
	var b := stage.cell_top(sw["foe_from"])
	if not stage.has_unit(user) or not stage.has_unit(foe):
		return
	var hu := stage.holder_of(user)
	var hf := stage.holder_of(foe)
	_squash(user, SQUASH_STRETCH, 0.18, 0.0)
	_squash(foe, SQUASH_HIT, 0.06, 0.0)
	for i in 3:
		_afterimage_at(user, a.lerp(b, float(i) / 3.0), 0.7, 0.3)
	var t := _tween()
	t.tween_method(func(f: float) -> void:
		if is_instance_valid(hu):
			hu.position = a.lerp(b, f)
		if is_instance_valid(hf):
			hf.position = b.lerp(a, f) + Vector3.UP * sin(PI * f) * 0.9, 0.0, 1.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	stage.release_rest(user)
	stage.release_rest(foe)
	_squash(user, SQUASH_HIT, 0.05, RECOVER_TIME)
	_squash(foe, SQUASH_HIT_CRIT, 0.05, RECOVER_TIME)
	_earth_fx(&"dust", a, 0.5)
	_pyro_fx(&"smoke_ring", a, 0.35)
	if shake_enabled:
		stage.camera_shake(SHAKE_BURST * 0.5, 0.15)

## A blink: the unit is set down on `at` at once (a leap sends no step for the view to play).
func _blink_to(u: Unit, at: Vector3) -> void:
	if stage.has_unit(u):
		stage.holder_of(u).position = at

## Fades `u`'s sprite to `alpha` over `time`, after `delay` (vanishing into smoke, and back).
func _fade_unit(u: Unit, alpha: float, time: float, delay := 0.0) -> void:
	if not stage.has_unit(u):
		return
	var sprite := stage.sprite_of(u)
	var t := sprite.create_tween()
	t.set_speed_scale(_spd())
	if delay > 0.0:
		t.tween_interval(delay)
	t.tween_property(sprite, "modulate:a", alpha, time)

# --- The Skirmisher: wind-teal speed (owner, 2026-11-17). Its colour is a brisk wind-teal; it moves light and fast: streaks of
# teal cubes trail every move, a small voxel blade (the Warrior's heavy-medieval cubes, in teal) whirls and spins on the cut,
# dust kicks up at each step, and momentum shows as speed lines turning round the unit. Every skill moves its own way.
const SKIRM := Color(0.3, 0.29, 0.66)   # indigo, its primary (owner, 2026-11-17: "change the primary color to indigo")
const SKIRM_DEEP := Color(0.17, 0.16, 0.42)
const SKIRM_LIGHT := Color(0.42, 0.76, 0.68)   # wind-teal, kept as its accent: edges, cut flashes, the clock's beats
const SKIRM_BLADE := 1.1

func _stage_skirmisher(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	_ec_body = SKIRM
	_ec_deep = SKIRM_DEEP
	_ec_light = SKIRM_LIGHT
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var aim := _primary_chest(results, center)
	var flat := Vector3(aim.x - origin.x, 0.0, aim.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var side := _echo_side(fwd)
	var up := Vector3.UP
	var tile := stage.cell_top(cell) if battle.grid.has_tile(cell) else center
	var foes: Array[Vector3] = []
	var ally_at := tile
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if u == user or not stage.has_unit(u):
			continue
		if u.side != user.side:
			foes.append(stage.unit_rest(u))
		elif ally_at == tile:
			ally_at = stage.unit_rest(u)
	if results.is_empty() and battle.grid.has_tile(cell):
		var other := battle.unit_at(cell)
		if other != null and other != user and stage.has_unit(other) and other.side == user.side:
			ally_at = stage.unit_rest(other)
	var foe_at: Vector3 = foes[0] if not foes.is_empty() else tile
	var near := origin + fwd * maxf(flat.length() - DASH_STOP, 0.25)
	var t: Tween
	match id:
		&"flowing_cut":   # a streak in, the blade whirls once through the enemy, a streak back, speed lines at your feet
			var b := _skirm_blade(user, side)
			await _zip(user, [origin, near], 0.1)
			_blade_whirl(b, 1.0, 0.14)
			_cut_mark(aim, 0.3, SKIRM_LIGHT, 0.1)
			await _wait(0.12)
			_blade_end(b, aim)
			await _zip(user, [near, origin], 0.12)
			_speed_ring(origin, 0.55, 0.35)
		&"tumble":   # a light hop, a ring of streaks turning round you, dust where you land
			var holder := stage.holder_of(user)
			_speed_ring(origin, 0.6, 0.4)
			t = _tween()
			t.tween_property(holder, "position:y", origin.y + 0.4, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_property(holder, "position:y", origin.y, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await t.finished
			_earth_fx(&"dust", origin, 0.45)
		&"nick":   # the quickest flick: a small blade darts out, a tiny cut, gone
			var b := _blade_at(origin + side * 0.35 + up * 0.6, aim)
			await _wait(0.08)
			_blade_drive(b, aim)
			_cut_mark(aim, 0.9, SKIRM_LIGHT, 0.06)
			await _wait(0.07)
			_blade_end(b, aim)
		&"pinwheel":   # three blades wheel round you in a full circle, cutting everyone beside you
			_squash(user, SQUASH_CROUCH, 0.1, RECOVER_TIME)
			var root := Node3D.new()
			stage.holder_of(user).add_child(root)
			root.position = up * 0.55
			for i in 3:
				var arm := Node3D.new()
				root.add_child(arm)
				arm.rotation.y = TAU * float(i) / 3.0
				var model := _echo_model(&"dagger")
				arm.add_child(model)
				model.position = Vector3(0.0, 0.0, -0.25)
				model.rotation.x = -PI * 0.5
				model.scale = Vector3.ONE * SKIRM_BLADE
			_speed_ring(origin, 0.85, 0.4)
			t = root.create_tween()
			t.set_speed_scale(_spd())
			t.tween_property(root, "rotation:y", TAU * 1.5, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			await t.finished
			for f in foes:
				_cut_mark(f + up * 0.5, randf_range(-0.6, 0.6), SKIRM_LIGHT, 0.08)
			_burst(origin + up * 0.55, SKIRM, true)
			root.queue_free()
		&"needle_rain":   # needles drop out of the sky on the tile and the four round it, a puff of dust under each
			_squash(user, SQUASH_STRETCH, 0.12, RECOVER_TIME)
			var cells: Array[Vector2i] = [cell, cell + Vector2i(1, 0), cell + Vector2i(-1, 0), cell + Vector2i(0, 1), cell + Vector2i(0, -1)]
			var k := 0
			for c in cells:
				if not battle.grid.has_tile(c):
					continue
				for j in 3:
					var at := stage.cell_top(c) + Vector3(randf_range(-0.25, 0.25), 0.0, randf_range(-0.25, 0.25))
					_needle_drop(at, 0.04 * k)
					k += 1
			await _wait(0.04 * k + 0.2)
		&"ricochet_shot":   # a needle darts to the target, glances off and streaks on to the next
			var from := stage.unit_chest(user)
			await _needle_fly(from, aim, 0.16)
			_cut_mark(aim, 0.0, SKIRM_LIGHT, 0.06)
			if foes.size() > 1:
				await _needle_fly(aim, foes[1] + up * 0.5, 0.14)
				_cut_mark(foes[1] + up * 0.5, 0.0, SKIRM_LIGHT, 0.06)
			else:
				_needle_fly(aim, aim + (aim - from).normalized() * 0.8 + up * 0.8, 0.14)
		&"running_shot":   # a run-up back, then a long streak in, the cut on the way past, and back round
			await _zip(user, [origin, origin - fwd * 0.35], 0.08)
			var b := _skirm_blade(user, side)
			var by := foe_at + side * DASH_ROUND
			await _zip(user, [origin - fwd * 0.35, by], 0.12)
			_blade_whirl(b, 0.5, 0.08)
			_cut_mark(aim, -0.3, SKIRM_LIGHT, 0.08)
			await _wait(0.07)
			_blade_end(b, aim)
			await _zip(user, [by, origin.lerp(by, 0.5) + side * 0.4, origin], 0.16)
		&"build_speed":   # speed lines spin up round you, faster and faster, then a streak in for the cut
			for i in 3:
				_speed_ring(origin, 0.5 + 0.12 * i, 0.3 - 0.07 * i)
				await _wait(0.08)
			var b := _skirm_blade(user, side)
			await _zip(user, [origin, near], 0.08)
			_blade_whirl(b, 1.0, 0.1)
			_cut_mark(aim, 0.6, SKIRM_LIGHT, 0.08)
			await _wait(0.08)
			_blade_end(b, aim)
			await _zip(user, [near, origin], 0.12)
		&"moving_target":   # you flicker side to side inside a whirl of teal streaks
			_speed_ring(origin, 0.6, 0.45)
			await _zip(user, [origin, origin + side * 0.3], 0.06)
			await _zip(user, [origin + side * 0.3, origin - side * 0.3], 0.08)
			await _zip(user, [origin - side * 0.3, origin], 0.06)
			_earth_fx(&"dust", origin, 0.4)
		&"change_of_prey":   # the blade is thrown spinning at the enemy and whirls back to your hand
			var from := stage.unit_chest(user) + side * 0.2
			var root := _echo_obj(&"dagger", from, Vector3.ZERO, SKIRM_BLADE)
			(root.get_child(0) as Node3D).rotation.x = -PI * 0.5
			_echo_form(root.get_child(0) as Node3D, SKIRM_BLADE)
			t = _echo_tween(root)
			t.set_parallel(true)
			t.tween_property(root, "position", aim, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(root, "rotation:y", TAU * 1.5, 0.16)
			await t.finished
			_cut_mark(aim, 0.4, SKIRM_LIGHT, 0.08)
			_ribbon(_fx_root, [aim, aim.lerp(from, 0.5) + up * 0.3 + side * 0.3, from], 0.18, SKIRM, 0.5, 0.6)
			t = _echo_tween(root)
			t.set_parallel(true)
			t.tween_property(root, "position", from, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_property(root, "rotation:y", TAU * 3.0, 0.16)
			await t.finished
			root.queue_free()
		&"keep_the_beat":   # a clock of teal cubes ticks round you, fast, and spins away
			await _tick_clock(origin + up * 0.05, 0.75)
		&"call_the_cue":   # a streak flies from you to the ally like a called cue, and speed lines spin up round it
			_squash(user, SQUASH_STRETCH, 0.1, RECOVER_TIME)
			_ribbon(_fx_root, [stage.unit_chest(user), stage.unit_chest(user).lerp(ally_at + up * 0.6, 0.5) + up * 0.5, ally_at + up * 0.6], 0.22, SKIRM, 0.55, 0.6)
			await _wait(0.2)
			_speed_ring(ally_at, 0.6, 0.4)
			await _tick_clock(ally_at + up * 0.05, 0.45)
		&"harry":   # you spin on the spot and a ring of streaks lashes out at everyone near
			_speed_ring(origin, 0.5, 0.25)
			await _wait(0.12)
			_speed_ring(origin, float(ability.area_radius) + 0.4, 0.3)
			for f in foes:
				_burst(f + up * 0.5, SKIRM, false)
				_earth_fx(&"dust", f, 0.35)
			await _wait(0.2)
		&"knock_the_wind_out":   # a streak in, the blade turned round, the pommel driven in; a puff of air bursts off it
			await _zip(user, [origin, near], 0.1)
			_ring(foe_at + up * 0.5, SKIRM_LIGHT, 0.1, 0.9, 0.25)
			_burst(aim, SKIRM, true)
			_earth_fx(&"dust", foe_at, 0.5)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.4, 0.12)
			await _wait(0.1)
			await _zip(user, [near, origin], 0.12)
		&"scatter_kick":   # a streak in, a kick sweeps a low arc, and you hop into the tile it left
			await _zip(user, [origin, near], 0.1)
			var arc: Array = []
			for i in 6:
				var a := lerpf(-0.9, 0.9, float(i) / 5.0)
				arc.append(near + up * 0.3 + (fwd * cos(a) + side * sin(a)) * 0.5)
			_ribbon(_fx_root, arc, 0.12, SKIRM_LIGHT, 0.6, 0.6)
			_burst(aim, SKIRM, false)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.4, 0.12)
			# The kick lands: the enemy slides back now (its push would only play with the hits, after you had hopped into it)
			var kicked: Unit = results[0]["unit"] if not results.is_empty() else null
			if kicked != null and kicked != user and stage.has_unit(kicked) and kicked.is_alive():
				stage.release_rest(kicked)
				await _move_holder(kicked, stage.unit_rest(kicked), PUSH_SLIDE, Tween.TRANS_CUBIC, Tween.EASE_OUT)
				_earth_fx(&"dust", stage.unit_rest(kicked), 0.4)
			stage.release_rest(user)   # held where you stood (_on_action_executed) until now
			var dest := stage.unit_rest(user)   # the tile it left: the rules already moved you
			if dest.distance_to(origin) > 0.05:
				var holder := stage.holder_of(user)
				var from := holder.position
				t = _tween()
				t.tween_method(func(f: float) -> void: holder.position = from.lerp(dest, f) + up * sin(PI * f) * 0.3, 0.0, 1.0, 0.18)
				await t.finished
				_earth_fx(&"dust", dest, 0.4)
		_:   # any other: a streak in, a cut, a streak back
			var b := _skirm_blade(user, side)
			await _zip(user, [origin, near], 0.1)
			_blade_whirl(b, 0.5, 0.08)
			_cut_mark(aim, 0.4, SKIRM_LIGHT, 0.08)
			await _wait(0.08)
			_blade_end(b, aim)
			await _zip(user, [near, origin], 0.12)

## The unit zips along `pts`: a streak of teal cubes at its waist, dust where it pushes off.
func _zip(u: Unit, pts: Array, time: float) -> void:
	if not stage.has_unit(u) or pts.size() < 2:
		return
	_earth_fx(&"dust", pts[0], 0.3)
	var raised: Array = []
	for p: Vector3 in pts:
		raised.append(p + Vector3(0.0, 0.45, 0.0))
	_ribbon(_fx_root, raised, time * 1.3, SKIRM, 0.5, 0.65)
	var holder := stage.holder_of(u)
	var t := _tween()
	t.tween_method(func(f: float) -> void: holder.position = _poly_at(pts, f), 0.0, 1.0, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t.finished

## The skirmisher's small blade, held level at its side on its holder (it goes with every zip). Returns [root, model].
func _skirm_blade(u: Unit, side: Vector3) -> Array:
	var root := Node3D.new()
	if stage.has_unit(u):
		stage.holder_of(u).add_child(root)
	else:
		_fx_root.add_child(root)
	root.position = side * 0.38 + Vector3.UP * 0.55
	var model := _echo_model(&"dagger")
	root.add_child(model)
	model.scale = Vector3.ONE * 0.05
	model.rotation.x = -PI * 0.5   # level, pointing out
	_echo_form(model, SKIRM_BLADE)
	return [root, model]

## The blade whirls `turns` times round flat, over `time`.
func _blade_whirl(b: Array, turns: float, time: float) -> void:
	var root: Node3D = b[0]
	if not is_instance_valid(root):
		return
	var t := root.create_tween()
	t.set_speed_scale(_spd())
	t.tween_property(root, "rotation:y", root.rotation.y - TAU * turns, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## A ring of teal speed lines turning once round `at`, `radius` out, over `time`.
func _speed_ring(at: Vector3, radius: float, time: float) -> void:
	var pts: Array = []
	for i in 13:
		var a := TAU * float(i) / 12.0
		pts.append(at + Vector3(cos(a) * radius, 0.25 + 0.1 * sin(a * 2.0), sin(a) * radius))
	_ribbon(_fx_root, pts, time, SKIRM, 0.45, 0.45)

## Twelve teal cubes tick on round `at` one after another, like a clock running fast, then spin away.
func _tick_clock(at: Vector3, radius: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var cubes: Array[Node3D] = []
	for i in 12:
		var a := TAU * float(i) / 12.0
		var holder := Node3D.new()
		root.add_child(holder)
		holder.position = Vector3(cos(a) * radius, 0.2, sin(a) * radius)
		holder.visible = false
		_echo_cube(holder, 0, 0, 0, SKIRM_LIGHT if i % 3 == 0 else SKIRM, 1.8, 1.8, 1.8)
		cubes.append(holder)
	var t := _echo_tween(root)
	for c in cubes:
		t.tween_callback(c.show)
		t.tween_interval(0.025)
	t.tween_property(root, "rotation:y", TAU, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(root, "scale", Vector3.ONE * 1.4, 0.25)
	t.tween_callback(root.queue_free)
	await t.finished

## A teal needle (a thin voxel dart) flying from `from` to `to`, a streak behind it.
func _needle_fly(from: Vector3, to: Vector3, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var model := _needle_model()
	root.add_child(model)
	var aimed := _echo_aim(root, from, to, 7.0, 1.0)
	model.rotation.x = aimed[0]
	_ribbon(_fx_root, [from, to], time * 1.2, SKIRM, 0.35, 0.6)
	var t := _echo_tween(root)
	t.tween_property(root, "position", to, time).set_trans(Tween.TRANS_LINEAR)
	t.tween_callback(root.queue_free)
	await t.finished

## A needle dropping point first out of the sky onto `at`, after `delay`, a puff of dust where it lands. Not awaited.
func _needle_drop(at: Vector3, delay: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at + Vector3(0.0, 2.4, 0.0)
	root.visible = false
	var model := _needle_model()
	model.rotation.x = PI
	root.add_child(model)
	var t := _echo_tween(root)
	t.tween_interval(delay)
	t.tween_callback(root.show)
	t.tween_property(root, "position:y", at.y + 0.55, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: _earth_fx(&"dust", at, 0.25))
	t.tween_interval(0.12)
	t.tween_property(model, "scale", Vector3.ONE * 0.02, 0.1)
	t.tween_callback(root.queue_free)

## A thin voxel dart along +y: a bright point, a teal shaft, deep fletching.
func _needle_model() -> Node3D:
	var m := Node3D.new()
	for y in range(1, 6):
		_echo_cube(m, 0, y, 0, SKIRM, 0.5, 1.0, 0.5)
	_echo_cube(m, 0, 6, 0, SKIRM_LIGHT, 0.4, 1.0, 0.4)
	_echo_cube(m, 0, 0, 0, SKIRM_DEEP, 1.2, 0.8, 0.4)
	_echo_cube(m, 0, 0, 0, SKIRM_DEEP, 0.4, 0.8, 1.2)
	m.scale = Vector3.ONE * 1.7   # owner check: at 1 it read as a hair
	return m

# --- The Deadeye: the patient marksman in hunter's olive and brass (owner, 2026-11-17). A bow of cubes forms at the unit's
# side; a heavy voxel arrow (olive shaft, brass head, fletching) is drawn and loosed. Dotted sightlines and a brass crosshair
# mark the aim before the shot. Every skill shoots its own way.
const DEAD := Color(0.43, 0.54, 0.18)   # olive
const DEAD_DEEP := Color(0.24, 0.3, 0.09)
const DEAD_BRASS := Color(0.79, 0.64, 0.23)   # brass, its accent
const ARROW_SIZE := 1.5   # owner check, 2026-11-17: at 1.2 the arrow read as a twig
const BOW_SIZE := 1.6
var _nock_flip := false
## The bow's and the arrows' colours, set by the archetype shooting: the Deadeye's olive and brass, the Pathfinder's green
## and ochre.
var _ar_body := DEAD
var _ar_deep := DEAD_DEEP
var _ar_tip := DEAD_BRASS   # Double Nock's two shots leave from two nocks, one over the other

func _stage_deadeye(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array, tag: String) -> void:
	_ar_body = DEAD
	_ar_deep = DEAD_DEEP
	_ar_tip = DEAD_BRASS
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var aim := _primary_chest(results, center)
	if not results.is_empty() and not _shot_hit(results[0]):
		aim += _side_of(origin, aim) * 0.5   # a miss goes wide
	var flat := Vector3(aim.x - origin.x, 0.0, aim.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var side := _echo_side(fwd)
	var up := Vector3.UP
	var chest := stage.unit_chest(user)
	var nock := chest + fwd * 0.35 + side * 0.12
	_bow_hold = Vector3.ZERO
	if flat.length() < PATH_CLOSE:   # close in, the bow is held out to your side, as the Pathfinder's (owner, 2026-11-17)
		_bow_hold = _path_hold(fwd)
		nock = chest + _bow_hold
	var hit := aim - fwd * 0.22   # its head stops in the target's front, not through it
	var tile := stage.cell_top(cell) if battle.grid.has_tile(cell) else center
	var ally_at := tile
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if u != user and stage.has_unit(u) and u.side == user.side:
			ally_at = stage.unit_rest(u)
			break
	match id:
		&"returning_bolt":   # the bolt flies the whole line and past; the echo is it coming back down the line to you
			if tag == "echo":
				var far := origin + fwd * 4.5 + up * 0.55
				await _path_arrow(far, chest + fwd * 0.3, 0.3, ARROW_SIZE * 1.15, 0.0, true)   # caught just in front of you
			else:
				var bow := _bow(user, fwd, side)
				await _draw(bow, 0.14)
				await _path_arrow(nock, origin + fwd * 4.5 + up * 0.55, 0.3, ARROW_SIZE * 1.15, 0.0, true)
				_bow_end(bow)
		&"barrage_stance":   # the bow planted; three sightlines fan out down the lane ahead
			var bow := _bow(user, fwd, side)
			_stakes(origin, 0.45)
			for k in [-1.0, 0.0, 1.0]:   # over the heads: at chest height they ran through whoever stood in front
				_sightline(chest + up * 0.55, origin + fwd * 3.5 + side * k + up * 0.9, 0.25)
			await _wait(0.35)
			_bow_end(bow)
		&"slow_draw":   # a long draw, the arrowhead glowing brighter at each step, a sightline creeping out, then a heavy shot
			var bow := _bow(user, fwd, side)
			var arrow := _arrow_on_string(bow)
			_sightline(chest, aim, 0.45)
			for i in 3:
				_ring(origin, DEAD_BRASS, 0.2 + 0.1 * i, 0.5 + 0.15 * i, 0.2)
				var t := _echo_tween(arrow)
				t.tween_property(arrow, "scale", Vector3.ONE * (1.0 + 0.15 * (i + 1)), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				await _wait(0.15)
			arrow.queue_free()
			await _path_arrow(nock, hit, 0.16, ARROW_SIZE * 1.45, 0.0, false)
			_bow_end(bow)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.6, 0.15)
		&"unbroken_aim":   # a crosshair closes in tight on the target, then the shot
			var bow := _bow(user, fwd, side)
			_crosshair(aim, 1.3, 0.35)
			await _draw(bow, 0.3)
			await _path_arrow(nock, hit, 0.16, ARROW_SIZE, 0.0, false)
			_bow_end(bow)
		&"double_nock":   # two arrows from two nocks, one over the other, one per shot
			_nock_flip = not _nock_flip
			var bow := _bow(user, fwd, side)
			await _draw(bow, 0.1)
			await _path_arrow(nock + up * (0.12 if _nock_flip else -0.12), hit + up * (0.08 if _nock_flip else -0.08), 0.16, ARROW_SIZE, 0.0, false)
			_bow_end(bow)
		&"sunder_bolt":   # a heavy brass-headed bolt, a hard recoil, and it breaks on the armour in a spray of brass
			var bow := _bow(user, fwd, side, 1.2)
			await _draw(bow, 0.2)
			_echo_lunge(user, origin, -fwd)
			await _path_arrow(nock, hit, 0.2, ARROW_SIZE * 1.4, 0.05, false)
			_burst(aim, DEAD_BRASS, true)
			_bow_end(bow)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.7, 0.18)
		&"snap_interrupt":   # loosed the instant the crosshair lands; a brass ring snaps shut on the hit
			var bow := _bow(user, fwd, side)
			_crosshair(aim, 0.9, 0.18)
			await _path_arrow(nock, hit, 0.13, ARROW_SIZE, 0.0, false)
			_ring(aim - up * 0.4, DEAD_BRASS, 0.8, 0.15, 0.2)
			_bow_end(bow)
		&"sidestep":   # a quick slide to the side, a low olive streak, and brass stakes bite in where you land
			var dest := stage.cell_top(cell) if battle.grid.has_tile(cell) else origin
			_ribbon(_fx_root, [origin + up * 0.25, dest + up * 0.25], 0.2, DEAD, 0.5, 0.5)
			await _run_to(user, [origin, dest], 0.14)
			_stakes(dest, 0.4)
			await _wait(0.2)
		&"plant_your_feet":   # brass stakes driven in round your feet; your reach rings out
			_stakes(origin, 0.45)
			await _wait(0.15)
			_ring(origin, DEAD, 0.4, 1.6, 0.55)   # at 3 tiles it spread into a pale blur over the board
			_ring(origin, DEAD_BRASS, 0.3, 1.2, 0.45)
			await _wait(0.35)
		&"spotters_call":   # a sightline to the ally, and a crosshair turns over its head: your spotter
			_sightline(chest, ally_at + up * 1.0, 0.3)
			await _wait(0.25)
			_crosshair(ally_at + up * 1.35, 0.9, 0.5)
			await _wait(0.4)
		&"sighted_shot":   # the sightline runs out first, the crosshair settles, and the arrow follows the line
			var bow := _bow(user, fwd, side)
			_sightline(chest, aim, 0.25)
			await _wait(0.22)
			_crosshair(aim, 1.0, 0.25)
			await _draw(bow, 0.12)
			await _path_arrow(nock, hit, 0.15, ARROW_SIZE, 0.0, false)
			_bow_end(bow)
		&"suppressing_fire":   # three quick arrows round the target, two kicking up dust beside it, one in
			var bow := _bow(user, fwd, side)
			await _draw(bow, 0.08)
			for k in 3:
				var to := hit if k == 2 else stage.cell_top(cell) + side * (0.45 if k == 0 else -0.45) + up * 0.05
				_path_arrow(nock, to, 0.13, ARROW_SIZE * 0.85, 0.0, false)
				if k < 2:
					_burst(to, DEAD_DEEP, false)   # a dust cloud here covered the target
				await _wait(0.08)
			await _wait(0.08)
			_bow_end(bow)
		&"foul_the_reflex":   # a curving shot that swings wide and hooks in from the side
			var bow := _bow(user, fwd, side)
			await _draw(bow, 0.12)
			var shaft := (hit - (nock.lerp(hit, 0.5) + side * 1.1)).normalized() * _arrow_len(ARROW_SIZE)
			await _arrow_curve(nock - shaft, hit - shaft, side, 0.24)
			_bow_end(bow)
		&"snap_shot":   # from the hip: no draw, a low flat shot
			var bow := _bow(user, fwd, side, 0.85)
			await _path_arrow(nock - up * 0.15, aim, 0.11, ARROW_SIZE * 0.9, 0.0, false)
			_bow_end(bow)
		_:   # Quick Shot and any other: a quick nock and loose
			var bow := _bow(user, fwd, side)
			await _draw(bow, 0.1)
			await _path_arrow(nock, hit, 0.15, ARROW_SIZE, 0.04, false)
			_bow_end(bow)

## A bow of cubes held upright at `u`'s chest, facing along `fwd`: its stave bowed toward the target, a brass grip, a string.
## Returns its root (child of the effects root).
var _bow_hold := Vector3.ZERO   # set by a close Deadeye shot: where the bow is held from the chest (its side, not in front)

func _bow(u: Unit, fwd: Vector3, side: Vector3, size := 1.0) -> Node3D:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = stage.unit_chest(u) + (_bow_hold if _bow_hold != Vector3.ZERO else fwd * 0.3 + side * 0.12)
	root.rotation.y = atan2(-fwd.x, -fwd.z)
	var m := Node3D.new()
	root.add_child(m)
	for y in range(-5, 6):
		var bend := (1.0 - pow(float(y) / 5.0, 2.0)) * 1.6
		var c := _ar_tip if absi(y) <= 1 or absi(y) == 5 else (ECHO_WRAP if absi(y) == 4 else _ar_deep)   # dark wood, brass grip and tips
		_echo_cube(m, 0, y, -bend, c, 1.1, 1.0, 1.1)
	for y in range(-4, 5):
		_echo_cube(m, 0, y, 0.4, _ar_tip, 0.25, 1.0, 0.25)   # the string
	m.scale = Vector3.ONE * 0.05
	var t := _echo_tween(root)
	t.tween_property(m, "scale", Vector3.ONE * size * BOW_SIZE, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return root

## The draw: the bow tips back a touch as if pulled.
func _draw(bow: Node3D, time: float) -> void:
	if not is_instance_valid(bow):
		return
	var t := _echo_tween(bow)
	t.tween_property(bow, "rotation:x", -0.12, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(bow, "rotation:x", 0.0, 0.05)
	await t.finished

## An arrow resting on the bow's string (for a long draw). Returns it.
func _arrow_on_string(bow: Node3D) -> Node3D:
	var a := _arrow_model()
	bow.add_child(a)
	a.position = Vector3(0.0, 0.0, 0.1)
	a.rotation.x = -PI * 0.5   # pointing forward
	a.scale = Vector3.ONE * ARROW_SIZE
	return a

func _bow_end(bow: Node3D) -> void:
	if not is_instance_valid(bow):
		return
	var t := _echo_tween(bow)
	t.tween_interval(0.08)
	t.tween_property(bow, "scale", Vector3.ONE * 0.02, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(bow.queue_free)

## A heavy voxel arrow along +y: fletching at the nock, an olive shaft, a brass head.
func _arrow_model() -> Node3D:
	var m := Node3D.new()
	for y in range(0, 2):
		_echo_cube(m, 0, y, 0, _ar_body, 1.6, 1.0, 0.3)
		_echo_cube(m, 0, y, 0, _ar_body, 0.3, 1.0, 1.6)
	for y in range(2, 9):
		_echo_cube(m, 0, y, 0, _ar_deep if y % 3 == 0 else ECHO_WRAP, 0.5, 1.0, 0.5)
	_echo_cube(m, 0, 9, 0, _ar_tip, 1.3, 1.0, 0.6)
	_echo_cube(m, 0, 10, 0, _ar_tip, 0.7, 1.0, 0.5)
	return m

## An arrow flies from `from` to `to` over `time`, nose first, an olive streak behind; `arc` lifts its middle. `turn`: it
## turns end for end as it goes (a bolt flying out and coming back).
func _arrow_fly(from: Vector3, to: Vector3, time: float, size: float, arc: float, long_trail: bool) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var m := _arrow_model()
	m.scale = Vector3.ONE * size
	root.add_child(m)
	root.position = from
	var aimed := _echo_aim(root, from, to, 10.0, 1.0)
	m.rotation.x = aimed[0]
	_ribbon(_fx_root, [from, from.lerp(to, 0.5) + Vector3(0.0, arc, 0.0), to], time * (1.6 if long_trail else 1.2), _ar_body, 0.4, 0.5 if long_trail else 0.35)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void: root.position = from.lerp(to, f) + Vector3(0.0, sin(PI * f) * arc, 0.0), 0.0, 1.0, time)
	t.tween_callback(func() -> void: _burst(to, _ar_tip, false))
	t.tween_callback(root.queue_free)
	await t.finished

## A shot that swings out wide to `side` and hooks back in to `to`.
func _arrow_curve(from: Vector3, to: Vector3, side: Vector3, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var m := _arrow_model()
	m.scale = Vector3.ONE * ARROW_SIZE
	root.add_child(m)
	var bulge := from.lerp(to, 0.5) + side * 1.1
	var pts: Array = []
	for i in 9:
		var f := float(i) / 8.0
		pts.append(from.lerp(bulge, f).lerp(bulge.lerp(to, f), f))
	_ribbon(_fx_root, pts, time * 1.3, _ar_body, 0.4, 0.4)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		var p := from.lerp(bulge, f).lerp(bulge.lerp(to, f), f)
		var ahead := from.lerp(bulge, minf(f + 0.05, 1.0)).lerp(bulge.lerp(to, minf(f + 0.05, 1.0)), minf(f + 0.05, 1.0))
		root.position = p
		var d := ahead - p
		if d.length() > 0.001:
			root.rotation.y = atan2(-d.x, -d.z)
			m.rotation.x = atan2(-Vector2(d.x, d.z).length(), d.y), 0.0, 1.0, time)
	t.tween_callback(func() -> void: _burst(to, _ar_tip, false))
	t.tween_callback(root.queue_free)
	await t.finished

## A dotted sightline of small brass cubes popping out from `from` to `to` over `time`, then fading. Not awaited.
func _sightline(from: Vector3, to: Vector3, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var n := clampi(int(from.distance_to(to) / 0.22), 3, 24)
	var dots: Array[Node3D] = []
	for i in n:
		var d := Node3D.new()
		root.add_child(d)
		d.position = from.lerp(to, float(i + 1) / float(n + 1))
		d.visible = false
		_echo_cube(d, 0, 0, 0, DEAD_BRASS, 1.3, 1.3, 1.3)
		dots.append(d)
	var t := _echo_tween(root)
	for d in dots:
		t.tween_callback(d.show)
		t.tween_interval(time / float(n))
	t.tween_interval(0.35)
	t.tween_property(root, "scale", Vector3.ONE * 0.02, 0.01)
	t.tween_callback(root.queue_free)

## A brass crosshair facing the camera at `pos`: four ticks round a point, closing in from `wide` over `time`. Not awaited.
func _crosshair(pos: Vector3, wide: float, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = pos + _toward_camera() * 0.35
	root.rotation.y = atan2(_toward_camera().x, _toward_camera().z)
	var ticks: Array[Node3D] = []
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var tk := Node3D.new()
		root.add_child(tk)
		tk.position = Vector3(d.x, d.y, 0.0) * wide * 0.45
		_echo_cube(tk, 0, 0, 0, DEAD_BRASS, 2.6 if d.y == 0 else 1.0, 1.0 if d.y == 0 else 2.6, 0.6)
		ticks.append(tk)
	var dot := Node3D.new()
	root.add_child(dot)
	_echo_cube(dot, 0, 0, 0, DEAD_DEEP, 1.1, 1.1, 0.6)
	var t := _echo_tween(root)
	t.set_parallel(true)
	for i in ticks.size():
		t.tween_property(ticks[i], "position", ticks[i].position * 0.4, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.set_parallel(false)
	t.tween_interval(0.25)
	t.tween_property(root, "scale", Vector3.ONE * 0.02, 0.12)
	t.tween_callback(root.queue_free)

## Brass stakes driven into the ground round `at`, `r` out. Not awaited.
func _stakes(at: Vector3, r: float) -> void:
	for i in 4:
		var a := TAU * float(i) / 4.0 + PI * 0.25
		var spot := at + Vector3(cos(a) * r, 0.0, sin(a) * r)
		var root := Node3D.new()
		_fx_root.add_child(root)
		root.position = spot + Vector3(0.0, 0.5, 0.0)
		for y in 3:
			_echo_cube(root, 0, y, 0, DEAD_BRASS if y == 2 else DEAD_DEEP, 0.7, 1.0, 0.7)
		var t := _echo_tween(root)
		t.tween_interval(0.04 * i)
		t.tween_property(root, "position:y", spot.y - 0.05, 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		t.tween_callback(func() -> void: _burst(spot + Vector3(0.0, 0.05, 0.0), DEAD_DEEP, false))   # dust here clouded over the units
		t.tween_interval(0.5)
		t.tween_property(root, "scale", Vector3.ONE * 0.02, 0.12)
		t.tween_callback(root.queue_free)

# --- The Pathfinder: its bow, its trail and its ropes (owner, 2026-11-17: "keep the bow, trail and stride and ropes and
# hooks"). Forest green with an ochre-leather accent. The ground tells the story: big footprints and a trail line mark where
# it runs, dust kicks up at its steps, and grappling ropes of cubes with an iron hook pull it, tie it and hold its prey.
# Every skill moves its own way. docs/decisions/combat/2026-11-17-pathfinder-look.md
const PATH := Color(0.27, 0.5, 0.3)   # forest green
const PATH_DEEP := Color(0.14, 0.28, 0.16)
const PATH_OCHRE := Color(0.76, 0.56, 0.27)   # ochre leather, its accent
const PATH_IRON := Color(0.36, 0.37, 0.4)   # a grappling hook
const PATH_CLOSE := 1.6   # a target nearer than this is shot with the bow held close in, not out on the enemy

func _stage_pathfinder(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array, tag: String) -> void:
	_bow_hold = Vector3.ZERO   # its close bow is placed by _path_bow
	_ar_body = PATH
	_ar_deep = PATH_DEEP
	_ar_tip = PATH_OCHRE
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var aim := _primary_chest(results, center)
	if not results.is_empty() and not _shot_hit(results[0]):
		aim += _side_of(origin, aim) * 0.5
	var flat := Vector3(aim.x - origin.x, 0.0, aim.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var side := _echo_side(fwd)
	var up := Vector3.UP
	var chest := stage.unit_chest(user)
	var tile := stage.cell_top(cell) if battle.grid.has_tile(cell) else center
	var foes: Array[Vector3] = []
	var foe_unit: Unit = null
	var ally_unit: Unit = null
	var ally_at := tile
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if u == user or not stage.has_unit(u):
			continue
		if u.side != user.side:
			foes.append(stage.unit_rest(u))
			if foe_unit == null:
				foe_unit = u
		elif ally_unit == null:
			ally_unit = u
			ally_at = stage.unit_rest(u)
	if results.is_empty() and battle.grid.has_tile(cell):
		var other := battle.unit_at(cell)
		if other != null and other != user and stage.has_unit(other):
			if other.side == user.side:
				ally_unit = other
				ally_at = stage.unit_rest(other)
			else:
				foe_unit = other
				foes.append(stage.unit_rest(other))
	var foe_at: Vector3 = foes[0] if not foes.is_empty() else tile
	var close := flat.length() < PATH_CLOSE
	var nock := chest + _path_hold(fwd) if close else chest + fwd * 0.35 + side * 0.12
	var hit := aim - fwd * 0.22   # the arrow stops in the target's front, not through it
	var arc := 0.05
	match id:
		&"boomerang_shot":   # a boomerang of cubes spins out over the heads, swings round and drops on its tile
			var drop := _boomerang_tile(user)
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.1)
			var back := _ground(drop if drop.x > -900.0 else origin.lerp(foe_at, 0.5) + side * 0.6)
			await _boomerang_fly(nock, hit + up * (0.35 if close else 0.0), back + up * 0.1, side)
			_bow_end(bow)
		&"prey_circuit":
			if results.is_empty():   # marked: footprints run round the Prey, and a lasso drops over it and cinches
				var ring: Array = []
				for i in 13:
					var a := TAU * float(i) / 12.0
					ring.append(foe_at + Vector3(cos(a), 0.0, sin(a)) * 0.62)
				_path_trail(ring, 0.4, 0.5)
				await _wait(0.2)
				if foe_unit != null:
					await _lasso(foe_unit)
				else:
					await _wait(0.4)
			else:   # the circuit closes: a trail along the dash, and the shot
				_path_trail([origin - fwd * 0.9, origin], 0.2, 0.3)
				var bow := _path_bow(user, fwd, side, close)
				await _draw(bow, 0.1)
				await _path_arrow(nock, hit, 0.15, ARROW_SIZE, arc, false)
				_bow_end(bow)
		&"barbed_tether":   # the arrow trails a rope; its hook bites into the ground at the enemy's feet, holds, and reels in
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.12)
			var bite := _ground(foe_at - fwd * 0.3 + side * 0.3) + up * 0.05   # beside its feet: at its chest the hook hid its face
			_rope_line(nock, bite, 0.16, 0.5, 0.6 + arc, true)
			await _path_arrow(nock, hit, 0.16, ARROW_SIZE, arc + 0.25, false)
			_burst(bite, PATH_IRON, false)
			_bow_end(bow)
			await _wait(0.25)
		&"running_fire":   # a footprint and a dust kick under you each step, a quick hip shot
			_path_trail([origin - fwd * 0.6, origin], 0.12, 0.25)
			await _path_arrow(chest + side * 0.3 - up * 0.1, hit, 0.12, ARROW_SIZE * 0.85, arc, false)
		&"momentum":   # a trail runs out ahead of you, dust at every step, and a waymark post plants at its end
			var ahead: Array = [origin]
			for i in 5:
				ahead.append(origin + fwd * (0.4 + 0.4 * i))
			_path_trail(ahead, 0.35, 0.4)
			await _wait(0.35)
			_post(origin + fwd * 2.0, 0.45)
			await _wait(0.25)
		&"escape_route":   # your trail lights up; a hook flies to the tile and its rope yanks you back along the trail
			var dest := stage.unit_rest(user)
			var path: Array = [origin, origin.lerp(dest, 0.5) + side * 0.3, dest]
			_path_trail(path, 0.25, 0.5)
			await _grapple(user, path, 0.5, 0.24)
			_post(dest + side * 0.45, 0.4)
		&"overtake":   # a hook flies high over the heads to the landing tile, and its rope whips you across
			var dest := stage.unit_rest(user)
			await _grapple(user, [origin, dest], 0.9, 0.16)
			_path_trail([origin.lerp(dest, 0.55), dest], 0.1, 0.3)
			await _wait(0.1)
		&"tether":   # a rope arches from your head to the ally's, a knot at each end, and is pulled snug
			var to := _crown(ally_unit) if ally_unit != null else ally_at + up * 1.1
			var from := _crown(user)
			_rope_line(from, to, 0.22, 0.6, 0.35, false)
			await _wait(0.22)
			_burst(from, PATH_OCHRE, false)
			_burst(to, PATH_OCHRE, false)
			await _wait(0.45)
		&"trail_runner":   # the ground you walked lights up in footprints, dust along it, and a post marks its start
			var trail: Array = []
			for c: Vector2i in (user.item_state.get(&"trail", []) as Array):
				if battle.grid.has_tile(c):
					trail.append(stage.cell_top(c))
			if trail.size() < 2:
				trail = [origin - fwd * 1.4, origin - fwd * 0.7]
			trail.append(origin)
			_path_trail(trail, 0.45, 0.5)
			_post(trail[0] + side * 0.4, 0.6)
			await _wait(0.5)
		&"lend_an_eye":   # a trail runs to the ally, and a ring of sight opens over its head with a glint
			_path_trail([origin, ally_at], 0.3, 0.4)
			await _wait(0.25)
			var eye := _crown(ally_unit) + up * 0.15 if ally_unit != null else ally_at + up * 1.3
			_ring(eye, PATH_OCHRE, 0.1, 0.55, 0.35)
			_glint_color(eye, PATH_OCHRE)
			_post(ally_at + side * 0.5, 0.45)
			await _wait(0.4)
		&"drive_back":   # a blunt arrow drives it back: two skid lines and dust behind it
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.1)
			await _path_arrow(nock, hit, 0.15, ARROW_SIZE * 1.1, arc, false)
			_bow_end(bow)   # its skid marks are drawn with the shove itself (_impact_visuals), and only when it is shoved
		&"interdict_shot":   # two stakes slam in behind it with a rope across, and the shot follows
			var a := foe_at + fwd * 0.4 + side * 0.5
			var b := foe_at + fwd * 0.4 - side * 0.5
			_stake(a, 0.6)
			_stake(b, 0.6)
			_rope_line(_ground(a) + up * 0.28, _ground(b) + up * 0.28, 0.12, 0.45, -0.08, false)
			var bow := _path_bow(user, fwd, side, close)
			await _wait(0.12)
			await _path_arrow(nock, hit, 0.14, ARROW_SIZE, arc, false)
			_bow_end(bow)
		&"disengage_volley":   # arrows arc high over the ally to every enemy round it, all at once
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.12)
			var targets: Array = foes if not foes.is_empty() else [foe_at]
			for i in targets.size():
				var to: Vector3 = targets[i] + up * 0.5
				if i < targets.size() - 1:
					_path_arrow(nock, to, 0.28, ARROW_SIZE * 0.9, 0.9, false)
				else:
					await _path_arrow(nock, to, 0.28, ARROW_SIZE * 0.9, 0.9, false)
			_bow_end(bow)
		&"hound":   # its tracks show up leading to it from behind, and the arrow runs in low along them
			var tracks: Array = [foe_at + fwd * 1.6 + side * 0.4, foe_at + fwd * 0.8 - side * 0.2, foe_at + fwd * 0.3]
			_path_trail(tracks, 0.25, 0.5)
			await _wait(0.2)
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.08)
			await _path_arrow(nock - up * 0.15, hit - up * 0.1, 0.15, ARROW_SIZE, arc, true)
			_bow_end(bow)
		&"intercept":   # a rope coils up round your feet and flings out into a ring of trail on the ground
			_coil(origin)
			await _wait(0.3)
			var ring: Array = []
			for i in 17:
				var a := TAU * float(i) / 16.0
				ring.append(origin + Vector3(cos(a), 0.0, sin(a)) * 1.3)
			_path_trail(ring, 0.3, 0.4)
			_post(origin + side * 0.5, 0.5)
			await _wait(0.4)
		&"spooking_shot":   # the arrow whistles in close past it in a jink, and dust and leaves scatter off it
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.1)
			var bulge := nock.lerp(hit, 0.5) - side * 1.1
			var shaft := (hit - bulge).normalized() * _arrow_len(ARROW_SIZE)
			await _arrow_curve(nock - shaft, hit - shaft, -side, 0.18)
			_earth_fx(&"dust", foe_at, 0.5)
			_burst(hit, PATH, true)
			_bow_end(bow)
		&"low_stab":   # Tam's quick low knife: a short run in on footprints, a low cut, and back
			var near := origin + fwd * maxf(flat.length() - DASH_STOP, 0.25)
			_path_trail([origin, near], 0.1, 0.3)
			await _run_to(user, [origin, near], 0.1)
			_cut_mark(hit - up * 0.2, 0.0, PATH_OCHRE, 0.08)
			await _wait(0.08)
			await _run_to(user, [near, origin], 0.12)
		&"thorn_volley":   # a vine-wrapped arrow: green leaves burst where it hits
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.12)
			await _path_arrow(nock, hit, 0.16, ARROW_SIZE, arc + 0.05, false)
			_burst(hit, PATH, true)
			_burst(hit + up * 0.2, PATH_DEEP, false)
			_bow_end(bow)
		_:
			var bow := _path_bow(user, fwd, side, close)
			await _draw(bow, 0.1)
			await _path_arrow(nock, hit, 0.15, ARROW_SIZE, arc, false)
			_bow_end(bow)

## The bow, held out in front, or out to your side when the target is close (so it doesn't reach the enemy).
## (The Pathfinder's and the Deadeye's.) An arrow whose head (not its tail) runs from `from` to `to`, its shaft drawn back behind it like an arrow on the string:
## the whole arrow is longer than a tile, and run to `to` by its tail it went on through the target and into the ground.
func _path_arrow(from: Vector3, to: Vector3, time: float, size: float, arc: float, long_trail: bool) -> void:
	var back := (to - from).normalized() * _arrow_len(size)
	await _arrow_fly(from - back, to - back, time, size, arc, long_trail)

static func _arrow_len(size: float) -> float:
	return 10.0 * ECHO_CUBE * size

func _path_bow(u: Unit, fwd: Vector3, side: Vector3, close: bool) -> Node3D:
	var bow := _bow(u, fwd, side)
	if close:
		bow.position = stage.unit_chest(u) + _path_hold(fwd)
	return bow

## Where a close shot's bow is held, from the chest (owner, 2026-11-17: "at the side, pushed back"): out to your side on
## screen, the side away from the enemy, and a little back from it. In front it sat on the enemy; pushed straight back it
## sat over your head; in hand it was centred on you.
func _path_hold(fwd: Vector3) -> Vector3:
	var cam := get_viewport().get_camera_3d()
	var right := Vector3(1.0, 0.0, 0.0)
	if cam != null:
		right = Vector3(cam.global_transform.basis.x.x, 0.0, cam.global_transform.basis.x.z).normalized()
	var out := -right if fwd.dot(right) > 0.0 else right
	return out * 0.42 - fwd * 0.15


## `p` set down on the top of the tile under it (off the board, it keeps its height).
func _ground(p: Vector3) -> Vector3:
	var c := Vector2i(roundi(p.x), roundi(p.z))
	if battle.grid.has_tile(c):
		return Vector3(p.x, stage.cell_top(c).y, p.z)
	return p

func _on_board(p: Vector3) -> bool:
	return battle.grid.has_tile(Vector2i(roundi(p.x), roundi(p.z)))

## Where the user's rebounding Boomerang Shot dropped (its board object), or far away.
func _boomerang_tile(user: Unit) -> Vector3:
	for o: Dictionary in battle.board_objects:
		if o["kind"] == &"boomerang" and o["owner"] == user and battle.grid.has_tile(o["cell"]):
			return stage.cell_top(o["cell"])
	return Vector3(-999.0, 0.0, 0.0)

## A boomerang of cubes: two arms of a V, ochre-tipped, lying flat.
func _boomerang_model() -> Node3D:
	var m := Node3D.new()
	for i in 5:
		_echo_cube(m, i * 0.9, 0, -i * 0.35, PATH_OCHRE if i == 4 else PATH, 1.0, 0.6, 1.0)
		_echo_cube(m, -i * 0.9, 0, -i * 0.35, PATH_OCHRE if i == 4 else PATH, 1.0, 0.6, 1.0)
	_echo_cube(m, 0, 0, 0, PATH_DEEP, 1.2, 0.8, 1.2)
	m.scale = Vector3.ONE * 2.0
	return m

## The boomerang spins out to `to`, curves round high past `side`, and drops on `back`, where it spins down.
func _boomerang_fly(from: Vector3, to: Vector3, back: Vector3, side: Vector3) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.add_child(_boomerang_model())
	root.position = from
	var t := _echo_tween(root)
	t.set_parallel(true)
	t.tween_property(root, "position", to, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(root, "rotation:y", TAU * 1.5, 0.18)
	await t.finished
	_burst(to, PATH_OCHRE, false)
	var bulge := to.lerp(back, 0.5) + side * 0.9 + Vector3.UP * 0.7
	var pts: Array = []
	for i in 7:
		var f := float(i) / 6.0
		pts.append(to.lerp(bulge, f).lerp(bulge.lerp(back, f), f))
	_ribbon(_fx_root, pts, 0.3, PATH, 0.4, 0.5)
	t = _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		root.position = to.lerp(bulge, f).lerp(bulge.lerp(back, f), f)
		root.rotation.y = TAU * 1.5 + f * TAU * 2.0, 0.0, 1.0, 0.28)
	t.tween_callback(func() -> void: _earth_fx(&"dust", back, 0.3))
	t.tween_property(root, "rotation:y", TAU * 4.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(root, "scale", Vector3.ONE * 0.02, 0.15)
	t.tween_callback(root.queue_free)
	await _wait(0.3)

## A trail along `pts` on the ground: big footprints, a left and a right, popping one after another over `time`, and a
## dashed trail line between them (no dust: a dust cloud at each step covered the units); they stand `hold` s and sink away. Off the board, none. Not awaited.
func _path_trail(pts: Array, time: float, hold: float) -> void:
	if pts.size() < 2:
		return
	var total := 0.0
	for i in range(1, pts.size()):
		total += (pts[i] as Vector3).distance_to(pts[i - 1])
	var n := clampi(int(total / 0.32), 2, 20)
	var root := Node3D.new()
	_fx_root.add_child(root)
	var steps: Array[Node3D] = []
	var prints: Array[bool] = []
	for i in n:
		var f := float(i) / float(n - 1)
		var p := _poly_at(pts, f)
		var q := _poly_at(pts, minf(f + 0.05, 1.0))
		var d := Vector3(q.x - p.x, 0.0, q.z - p.z)
		if d.length() < 0.001:
			d = Vector3(p.x - _poly_at(pts, maxf(f - 0.05, 0.0)).x, 0.0, p.z - _poly_at(pts, maxf(f - 0.05, 0.0)).z)
		var across := d.normalized().cross(Vector3.UP) if d.length() > 0.001 else Vector3.RIGHT
		var at := p + across * (0.1 if i % 2 == 0 else -0.1)
		if not _on_board(at):
			continue
		var step := Node3D.new()
		root.add_child(step)
		step.position = _ground(at) + Vector3(0.0, 0.03, 0.0)
		step.rotation.y = atan2(-d.x, -d.z) if d.length() > 0.001 else 0.0
		_echo_cube(step, 0, 0, 0.6, PATH_DEEP, 2.0, 0.45, 2.2)   # the sole
		_echo_cube(step, 0, 0, -1.4, PATH_DEEP, 1.6, 0.45, 1.2)   # the heel
		if i < n - 1:   # the trail line on to the next print, dashed
			var line := Node3D.new()
			root.add_child(line)
			line.position = _ground(p) + Vector3(0.0, 0.02, 0.0)
			line.rotation.y = step.rotation.y
			for k in 2:
				_echo_cube(line, 0, 0, -1.2 - k * 1.6, PATH, 0.6, 0.3, 0.9)
			line.visible = false
			steps.append(line)
			prints.append(false)
		step.visible = false
		steps.append(step)
		prints.append(true)
	var t := _echo_tween(root)
	for j in steps.size():
		var st := steps[j]
		t.tween_callback(st.show)
		if prints[j]:
			t.tween_interval(time / float(n))
	t.tween_interval(hold)
	t.tween_property(root, "scale", Vector3(1.0, 0.02, 1.0), 0.2)
	t.tween_callback(root.queue_free)

## Two skid lines dragged back along `dir` from `at`, `length` long, drawn as the unit slides. Not awaited.
func _skid(at: Vector3, dir: Vector3, length := 0.9) -> void:
	var across := dir.cross(Vector3.UP).normalized()
	var root := Node3D.new()
	_fx_root.add_child(root)
	var marks: Array[Node3D] = []
	var n := clampi(int(length / 0.16), 2, 14)
	for i in n:
		var p := at + dir * (0.1 + 0.16 * i)
		if not _on_board(p):
			break
		for s in [-1.0, 1.0]:
			var k := Node3D.new()
			root.add_child(k)
			k.position = _ground(p + across * 0.14 * s) + Vector3(0.0, 0.03, 0.0)
			k.rotation.y = atan2(-dir.x, -dir.z)
			_echo_cube(k, 0, 0, 0, PATH_DEEP, 0.7, 0.4, 2.0)
			k.visible = false
			marks.append(k)
	var t := _echo_tween(root)
	for m in marks:
		t.tween_callback(m.show)
		t.tween_interval(PUSH_SLIDE * 1.5 / float(marks.size()))
	t.tween_interval(0.5)
	t.tween_property(root, "scale", Vector3(1.0, 0.02, 1.0), 0.2)
	t.tween_callback(root.queue_free)

## A waymark post of cubes with an ochre flag rising out of the ground at `at`, standing `hold` s. Not awaited.
func _post(at: Vector3, hold: float) -> void:
	if not _on_board(at):
		return
	at = _ground(at)
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.rotation.y = atan2(_toward_camera().x, _toward_camera().z)
	var m := Node3D.new()
	root.add_child(m)
	for y in 7:
		_echo_cube(m, 0, y, 0, PATH_DEEP if y < 6 else PATH_OCHRE, 0.8, 1.0, 0.8)
	for y in range(4, 7):
		for x in range(1, 4):
			_echo_cube(m, x, y, 0, PATH_OCHRE if x < 3 else PATH, 1.0, 1.0, 0.4)
	m.scale = Vector3.ONE * 1.5
	root.position = at - Vector3(0.0, 7.0 * ECHO_CUBE * 1.5, 0.0)
	_burst(at + Vector3(0.0, 0.1, 0.0), PATH_OCHRE, false)
	var t := _echo_tween(root)
	t.tween_property(root, "position:y", at.y, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(root, "position:y", at.y - 7.0 * ECHO_CUBE * 1.5, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

## A short stake with an ochre band slamming down into the ground at `at`, standing `hold` s. Not awaited.
func _stake(at: Vector3, hold: float) -> void:
	if not _on_board(at):
		return
	at = _ground(at)
	var root := Node3D.new()
	_fx_root.add_child(root)
	var m := Node3D.new()
	root.add_child(m)
	for y in 5:
		_echo_cube(m, 0, y, 0, PATH_OCHRE if y == 3 else PATH_DEEP, 0.9, 1.0, 0.9)
	m.scale = Vector3.ONE * 1.4
	root.position = at + Vector3(0.0, 0.8, 0.0)
	var t := _echo_tween(root)
	t.tween_property(root, "position:y", at.y, 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: _burst(at + Vector3(0.0, 0.05, 0.0), PATH_DEEP, false))
	t.tween_interval(hold)
	t.tween_property(m, "scale", Vector3(1.4, 0.02, 1.4), 0.15)
	t.tween_callback(root.queue_free)

## A grappling hook of cubes: an iron shank and two barbs, pointing along +y.
func _hook_model() -> Node3D:
	var m := Node3D.new()
	for y in 4:
		_echo_cube(m, 0, y, 0, PATH_IRON, 0.7, 1.0, 0.7)
	for s in [-1.0, 1.0]:
		_echo_cube(m, s * 0.9, 0.6, 0, PATH_IRON, 0.7, 0.7, 0.7)
		_echo_cube(m, s * 1.5, 1.3, 0, PATH_IRON, 0.6, 0.9, 0.6)
	_echo_cube(m, 0, -0.8, 0, PATH_OCHRE, 1.0, 0.6, 1.0)   # where the rope is tied
	return m

## A rope of ochre cubes paying out from `a` to `b` over `time`, arching `lift` over the straight line (negative: it sags),
## an iron hook at its end when `hook`; it stands `hold` s and then reels back in to `a`. Not awaited.
func _rope_line(a: Vector3, b: Vector3, time: float, hold: float, lift: float, hook: bool) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var n := clampi(int(a.distance_to(b) / 0.09), 4, 48)
	var knots: Array[Node3D] = []
	for i in n + 1:
		var f := float(i) / float(n)
		var k := Node3D.new()
		root.add_child(k)
		k.position = a.lerp(b, f) + Vector3(0.0, sin(PI * f) * lift, 0.0)
		_echo_cube(k, 0, 0, 0, ECHO_WRAP if i % 4 == 0 else PATH_OCHRE, 0.9, 0.9, 0.9)
		k.visible = false
		knots.append(k)
	if hook:
		var h := Node3D.new()
		root.add_child(h)
		h.position = b
		var m := _hook_model()
		m.scale = Vector3.ONE * 1.6
		h.add_child(m)
		var aimed := _echo_aim(h, b, b + (b - a).normalized(), 4.0, 1.0)
		m.rotation.x = aimed[0]
		h.visible = false
		knots.append(h)
	var t := _echo_tween(root)
	for k in knots:
		t.tween_callback(k.show)
		t.tween_interval(time / float(knots.size()))
	t.tween_interval(hold)
	for i in range(knots.size() - 1, -1, -1):   # reeled in, the far end first
		t.tween_callback(knots[i].hide)
		t.tween_interval(0.12 / float(knots.size()))
	t.tween_callback(root.queue_free)

## A lasso: a loop of rope drops from over `u`'s head down round its ankles and cinches tight, then falls away.
func _lasso(u: Unit) -> void:
	var rest := stage.unit_rest(u)
	var top := _crown(u) + Vector3(0.0, 0.3, 0.0)
	var mid := rest + Vector3(0.0, 0.12, 0.0)   # round its ankles: round its middle the loop covered it
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = Vector3(rest.x, top.y, rest.z)
	var loop := Node3D.new()
	root.add_child(loop)
	for i in 20:
		var a := TAU * float(i) / 20.0
		var k := Node3D.new()
		loop.add_child(k)
		k.position = Vector3(cos(a), 0.0, sin(a)) * 0.48
		_echo_cube(k, 0, 0, 0, ECHO_WRAP if i % 5 == 0 else PATH_OCHRE, 1.0, 1.0, 1.0)
	loop.scale = Vector3(0.3, 1.0, 0.3)
	var t := _echo_tween(root)
	t.tween_property(loop, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(root, "position:y", mid.y, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(loop, "scale", Vector3(0.62, 1.0, 0.62), 0.08).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: _burst(mid, PATH_OCHRE, false))
	t.tween_interval(0.35)
	t.tween_property(loop, "scale", Vector3(1.1, 1.0, 1.1), 0.1)
	t.tween_property(loop, "scale", Vector3(1.1, 0.02, 1.1), 0.15)
	t.tween_callback(root.queue_free)
	await _wait(0.45)

## A coil of rope winding up round the feet at `at` and springing loose. Not awaited.
func _coil(at: Vector3) -> void:
	at = _ground(at)
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var turns: Array[Node3D] = []
	for i in 36:
		var a := TAU * float(i) / 12.0
		var k := Node3D.new()
		root.add_child(k)
		k.position = Vector3(cos(a) * 0.5, 0.05 + float(i) * 0.012, sin(a) * 0.5)
		_echo_cube(k, 0, 0, 0, ECHO_WRAP if i % 4 == 0 else PATH_OCHRE, 0.9, 0.9, 0.9)
		k.visible = false
		turns.append(k)
	var t := _echo_tween(root)
	for k in turns:
		t.tween_callback(k.show)
		t.tween_interval(0.006)
	t.tween_property(root, "scale", Vector3(2.4, 0.1, 2.4), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

## A hook flies from your hand high over `lift` to the end of `pts`, catches with a puff, and its rope pulls you along `pts`
## over `time`; the rope reels in after you.
func _grapple(u: Unit, pts: Array, lift: float, time: float) -> void:
	var from := stage.unit_chest(u) if stage.has_unit(u) else (pts[0] as Vector3) + Vector3(0.0, 0.6, 0.0)
	var dest := (pts[pts.size() - 1] as Vector3) + Vector3(0.0, 0.3, 0.0)
	_rope_line(from, dest, 0.14, time, lift, true)
	await _wait(0.16)
	_burst(dest, PATH_IRON, false)
	await _run_to(u, pts, time)

## The unit runs along `pts` over `time`.
func _run_to(u: Unit, pts: Array, time: float) -> void:
	if not stage.has_unit(u) or pts.size() < 2:
		return
	var holder := stage.holder_of(u)
	var t := _tween()
	t.tween_method(func(f: float) -> void: holder.position = _poly_at(pts, f), 0.0, 1.0, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t.finished

## A four-pointed glint in `color`.
func _glint_color(pos: Vector3, color: Color) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = pos
	root.rotation.y = atan2(_toward_camera().x, _toward_camera().z)
	var m := Node3D.new()
	root.add_child(m)
	_echo_cube(m, 0, 0, 0, color, 1.2, 1.2, 0.6)
	for p: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		_echo_cube(m, p.x, p.y, 0, color, 0.6, 0.6, 0.5)
	m.scale = Vector3.ONE * 0.05
	var t := _echo_tween(root)
	t.tween_property(m, "scale", Vector3.ONE * 1.4, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.2)
	t.tween_property(m, "scale", Vector3.ONE * 0.02, 0.12)
	t.tween_callback(root.queue_free)

# --- The Mender (owner, 2026-11-17): blossoms and petals, in many colours: leaf, blossom, moss and dew ---------------
# docs/decisions/combat/2026-11-17-mender-look.md

const MEND_LEAF := Color(0.4, 0.64, 0.28)   # spring leaf
const MEND_MOSS := Color(0.3, 0.4, 0.19)   # moss: stems, the cocoon
const MEND_PINK := Color(0.86, 0.48, 0.6)   # blossom
const MEND_DEW := Color(0.48, 0.7, 0.86)   # dew
const MEND_HEART := Color(0.92, 0.74, 0.3)   # a flower's heart, pollen
const MEND_WITHER := Color(0.47, 0.34, 0.2)   # Wilt's dead petals
## Verdant polish (docs/decisions/combat/2026-11-20-verdant-skill-polish.md, V1): every Mender growth (blossoms, sprouts, the
## moon, pods) this much bigger, and blossoms and sprouts stand this much longer: they read as nothing at play distance.
const MEND_SCALE := 1.5
const MEND_HOLD := 1.6

var _mend_drift: Array = []   # Grove Drift: the Grove's tiles before it moved, read when its play starts

## The Mender's skills, each its own motion, built of voxel blossoms, petals, leaves and dew.
func _stage_mender(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	_verdant_pose(user)
	var up := Vector3.UP
	var chest := stage.unit_chest(user)
	var tile := stage.cell_top(cell) if battle.grid.has_tile(cell) else center
	var flat := Vector3(tile.x - origin.x, 0.0, tile.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var allies: Array[Unit] = []
	var foes: Array[Unit] = []
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if not stage.has_unit(u) or allies.has(u) or foes.has(u):
			continue
		if u.side == user.side:
			allies.append(u)
		else:
			foes.append(u)
	var other: Unit = battle.unit_at(cell) if battle.grid.has_tile(cell) else null
	if other != null and (other == user or not stage.has_unit(other)):
		other = null
	var ally: Unit = null
	for a: Unit in allies:
		if a != user:
			ally = a
			break
	if ally == null and other != null and other.side == user.side:
		ally = other
	var foe: Unit = foes[0] if not foes.is_empty() else (other if other != null and other.side != user.side else null)
	var ally_at := stage.unit_rest(ally) if ally != null else tile
	var ally_chest := stage.unit_chest(ally) if ally != null else tile + up * 0.5
	var ally_crown := _crown(ally) if ally != null else tile + up * 1.3
	match id:
		&"grove":   # leaves whirl up round you; buds sprout at the corners of every Grove tile and open, each its own colour
			_leaf_whirl(origin, 0.55, 0.5)
			await _wait(0.2)
			var cells: Array = battle.own_grove(user)
			if cells.is_empty():
				cells = [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]
			var tints := [MEND_PINK, MEND_DEW, MEND_HEART, MEND_PINK]
			var k := 0
			for c: Vector2i in cells:
				if not battle.grid.has_tile(c):
					continue
				var at := stage.cell_top(c)
				_ring(at, MEND_MOSS, 0.1, 0.5, 0.4)
				var corners := _corners(at)
				_sprout(corners[k % 4], 4, tints[k % 4], 0.6)
				_sprout(corners[(k + 2) % 4], 3, MEND_DEW if k % 2 == 0 else MEND_PINK, 0.55)
				k += 1
				await _wait(0.08)
			await _wait(0.5)
		&"bloom_burst":   # a great blossom opens high over the Grove, then bursts: its petals arc down to every ally in it
			var top := _grove_mid(user, tile)
			var high := _crown(user).y
			for a: Unit in allies:
				high = maxf(high, _crown(a).y)
			top.y = high + 0.65   # above every head in it, never over a unit
			_flower(top, 1.9, MEND_PINK, MEND_HEART, 0.2, 0.25)
			await _wait(0.4)
			for a: Unit in allies:
				_petal_stream(top, stage.unit_chest(a), 7, [MEND_PINK, MEND_LEAF, MEND_HEART], 0.35, 0.4)
			await _wait(0.5)
			for a: Unit in allies:
				_ring(stage.unit_rest(a), MEND_PINK, 0.15, 0.6, 0.35)
				_burst(stage.unit_chest(a), MEND_PINK, false)
		&"pollen_lift":   # gold pollen spirals up round each ally in the Grove; a small blossom opens over its head
			for a: Unit in allies:
				_pollen_spiral(stage.unit_rest(a), 0.55)
			await _wait(0.45)
			for a: Unit in allies:
				_flower(_crown(a), 0.6, MEND_HEART, MEND_PINK, 0.35, 0.16)
			await _wait(0.45)
		&"graft":   # a root vine grows along the ground from your feet to the ally's and a bead of pink sap runs along it; your
			# leaves fall, a blossom opens beside it
			var toward := Vector3(ally_at.x - origin.x, 0.0, ally_at.z - origin.z).normalized()
			var root_a := origin + toward * 0.3 + up * 0.05
			var root_b := ally_at - toward * 0.3 + up * 0.05
			await _vine(root_a, root_b, 0.25, 0.5)
			await _bead(root_a, root_b, MEND_PINK, 0.3)
			_petals(chest, 5, [MEND_LEAF, MEND_MOSS], 0.3, -0.5, 0.6)
			_flower(_far_spots(ally_chest, 0.55)[0], 0.8, MEND_PINK, MEND_HEART, 0.3)
			await _wait(0.35)
		&"ward_seed":   # a seed is lobbed to the ally's feet; low petals of dew rise round them in a closed ring, then open away
			await _seed_lob(chest, ally_at + up * 0.05, 0.32)
			_petal_fence(ally_at, 6, MEND_DEW, MEND_LEAF, 0.55)
			await _wait(0.75)
		&"extend":   # leaves orbit over the ally's head, stretching longer as they go round, then fly off
			_leaf_orbit(ally_crown, 6, 0.5, 0.85)
			await _wait(0.9)
		&"cocoon":
			var held: Variant = user.item_state.get(&"holding")
			if held is Unit and stage.has_unit(held):   # leaves wrap up round the ally into a pod of moss, which sinks away
				var h := stage.holder_of(held)
				var at: Vector3 = h.position
				_leaf_whirl(at, 0.6, 0.45)
				var pod := _pod(at, 0.45)
				await _wait(0.5)
				h.position = stage.unit_rest(held)   # off the board, in the cocoon
				var t := _echo_tween(pod)
				t.tween_interval(0.2)
				t.tween_property(pod, "scale", Vector3(1.6, 0.05, 1.6), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				t.tween_callback(pod.queue_free)
				_ring(at, MEND_MOSS, 0.2, 0.7, 0.5)
				await _wait(0.5)
			elif other != null:   # set down: the pod drops onto the tile and splits open in petals, the ally standing in it
				var pod := _pod(tile + up * 0.8, 0.0)
				var t := _echo_tween(pod)
				t.tween_property(pod, "position:y", tile.y, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				await _wait(0.2)
				_earth_fx(&"dust", tile, 0.4)
				await _wait(0.2)
				stage.release_rest(other)
				stage.holder_of(other).position = stage.unit_rest(other)
				pod.queue_free()
				_petals(tile + up * 0.5, 12, [MEND_PINK, MEND_LEAF, MEND_DEW, MEND_MOSS], 0.75, 0.3, 0.7)
				_ring(tile, MEND_PINK, 0.2, 0.8, 0.4)
				await _wait(0.4)
		&"kindred_link":   # a garland of blossoms arches over your heads, tying you to the ally; a bead of dew runs along it
			# there and one of blossom back
			var my_crown := _crown(user)
			_garland(my_crown, ally_crown, 0.9)
			await _wait(0.25)
			await _bead(my_crown, ally_crown, MEND_DEW, 0.25)
			await _bead(ally_crown, my_crown, MEND_PINK, 0.25)
			await _wait(0.2)
		&"moonglow":   # a pale moon of dew rises over you; its light spreads in a ring and petals drift down on every ally in it
			_moon(chest, _crown(user) + up * 0.6, 0.35, 0.6)
			await _wait(0.35)
			_ring(origin, MEND_DEW, 0.3, 3.2, 0.7)
			for a: Unit in allies:
				_petals(_crown(a) + up * 0.5, 5, [MEND_DEW, MEND_PINK], 0.25, -0.7, 0.8)
			await _wait(0.6)
		&"leaf_leap":   # leaves whirl up and you leap on a stream of them; petals ring out where you land, a vine tugs the ally in
			var dest := stage.cell_to_world(user.cell, user.height)
			if dest.distance_to(origin) > 0.2:
				_leaf_whirl(origin, 0.55, 0.4)
				await _wait(0.12)
				stage.release_rest(user)
				await _leaf_arc(user, origin, dest, 0.36)
			_ring(dest, MEND_LEAF, 0.2, 1.4, 0.45)
			_petals(dest + up * 0.2, 12, [MEND_LEAF, MEND_PINK, MEND_DEW], 0.9, 0.25, 0.6)
			for u: Unit in battle.units:
				if u != user and u.side == user.side and u.is_alive() and stage.has_unit(u) \
						and stage.holder_of(u).position.distance_to(stage.cell_to_world(u.cell, u.height)) > 0.3:
					_vine(stage.unit_chest(user), stage.holder_of(u).position + (stage.unit_chest(u) - stage.unit_rest(u)), 0.15, 0.3)   # pulled in
			await _wait(0.45)
		&"grove_drift":   # petals lift off the old Grove and blow in a stream to the new one, where buds open again
			var old: Array = _mend_drift
			var from := tile
			if not old.is_empty():
				from = Vector3.ZERO
				for c: Vector2i in old:
					from += stage.cell_top(c)
				from /= float(old.size())
			for c: Vector2i in old:
				_petals(stage.cell_top(c) + up * 0.1, 4, [MEND_LEAF, MEND_PINK], 0.25, 0.45, 0.5)
			await _wait(0.2)
			var to := _grove_mid(user, tile)
			_petal_stream(from + up * 0.3, to + up * 0.3, 12, [MEND_PINK, MEND_LEAF, MEND_DEW, MEND_HEART], 0.55, 0.9)
			await _wait(0.6)
			var k := 0
			for c: Vector2i in battle.own_grove(user):
				_sprout(_corners(stage.cell_top(c))[k % 4], 3, [MEND_PINK, MEND_DEW, MEND_HEART][k % 3], 0.45)
				k += 1
			await _wait(0.4)
		&"wilt":   # withered petals blow to the enemy; a blossom opens over it and wilts, its petals dropping brown
			var foe_chest := stage.unit_chest(foe) if foe != null else tile + up * 0.5
			_petal_stream(chest, foe_chest, 6, [MEND_WITHER, MEND_MOSS], 0.3, 0.3)
			await _wait(0.3)
			_flower(_crown(foe) if foe != null else tile + up * 1.3, 1.0, MEND_WITHER, MEND_MOSS, 0.1, 0.18, true)
			await _wait(0.45)
		&"thorn_prick":   # a thorned stem whips up out of the ground in front of the enemy and pricks it, a rosebud on its tip
			var foe_at := stage.unit_rest(foe) if foe != null else tile
			var foe_chest := stage.unit_chest(foe) if foe != null else tile + up * 0.5
			await _vine(foe_at - fwd * 0.55, foe_chest - fwd * 0.25, 0.12, 0.2, true)
		&"dewdrop", &"swift_bloom":
			if id == &"dewdrop":   # a big drop of dew falls on the ally and splashes: a ring of dew, two small sprouts at its feet
				await _dew_fall(ally_crown + up * 1.4, ally_crown, 0.28)
				_ring(ally_at, MEND_DEW, 0.15, 0.75, 0.4)
				_burst(ally_crown, MEND_DEW, false)
				var corners := _corners(ally_at)
				_sprout(corners[0], 2, MEND_PINK, 0.35)
				_sprout(corners[1], 2, MEND_DEW, 0.35)
				await _wait(0.3)
			else:   # quick: a blossom snaps open over the ally's head and pops
				_ring(origin, MEND_LEAF, 0.1, 0.5, 0.25)
				_flower(ally_crown, 1.0, MEND_PINK, MEND_HEART, 0.12, 0.07)
				await _wait(0.25)
				_burst(ally_crown, MEND_LEAF, false)
		_:   # anything else: a blossom over your head, petals to whoever it reaches
			_flower(_crown(user), 0.8, MEND_LEAF, MEND_HEART, 0.3)
			await _wait(0.3)
			for a: Unit in allies + foes:
				_petal_stream(chest, stage.unit_chest(a), 5, [MEND_PINK, MEND_LEAF], 0.3, 0.3)
			await _wait(0.35)

## A Verdant caster's body as it casts (V4): it draws itself up, lit a little green, leaves turning up round its feet; it
## settles in _recover.
func _verdant_pose(u: Unit) -> void:
	if not stage.has_unit(u):
		return
	var sprite := stage.sprite_of(u)
	_squash(u, SQUASH_STRETCH, 0.14, 0.0)
	var t := _tween().set_parallel(true)
	t.tween_property(sprite, "position:y", stage.sprite_rest_y(u) + 0.14, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "modulate", Color(1.08, 1.24, 1.02), 0.18)
	_petals(stage.unit_rest(u) + Vector3(0.0, 0.15, 0.0), 6, [MEND_LEAF, MEND_MOSS], 0.35, 0.5, 0.5)

## Just over `u`'s head.
func _crown(u: Unit) -> Vector3:
	return stage.unit_rest(u) + Vector3(0.0, float(stage._body_h.get(u, 1.0)) + 0.3, 0.0)

## The four corners of the tile under `at`, off where a unit stands.
static func _corners(at: Vector3) -> Array:
	return [at + Vector3(0.32, 0.0, 0.32), at + Vector3(-0.32, 0.0, -0.32), at + Vector3(-0.32, 0.0, 0.32), at + Vector3(0.32, 0.0, -0.32)]

## The middle of `user`'s Grove, or `fallback`.
func _grove_mid(user: Unit, fallback: Vector3) -> Vector3:
	var cells: Array = battle.own_grove(user)
	if cells.is_empty():
		return fallback
	var sum := Vector3.ZERO
	for c: Vector2i in cells:
		sum += stage.cell_top(c)
	return sum / float(cells.size())

## A Mender piece's root at `at`, turned to the camera.
func _mend_root(at: Vector3) -> Node3D:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	root.scale = Vector3.ONE * MEND_SCALE
	var c := _toward_camera()
	root.rotation.y = atan2(c.x, c.z)
	return root

const MOON_LIT := Color(0.42, 0.6, 0.82)
const MOON_SHADE := Color(0.27, 0.42, 0.66)

## A blossom of cubes facing the camera: a heart, six petals with paler tips.
func _flower_model(petal: Color, heart: Color) -> Node3D:
	var m := Node3D.new()
	_echo_cube(m, 0, 0, 0.3, heart, 1.6, 1.6, 1.0)
	for i in 6:
		var a := TAU * float(i) / 6.0 + PI / 6.0
		var d := Vector2(cos(a), sin(a))
		_echo_cube(m, d.x * 1.5, d.y * 1.5, 0, petal, 1.5, 1.5, 0.6)
		_echo_cube(m, d.x * 2.6, d.y * 2.6, -0.1, petal.lightened(0.18), 1.1, 1.1, 0.5)
	return m

## A blossom opening at `at` over `open` s, standing `hold` s, then shedding its petals. Not awaited.
## `droop`: it wilts instead, bowing and dropping its petals straight down (Wilt).
func _flower(at: Vector3, size: float, petal: Color, heart: Color, hold: float, open := 0.2, droop := false) -> void:
	hold *= MEND_HOLD
	var root := _mend_root(at)
	var m := _flower_model(petal, heart)
	root.add_child(m)
	m.scale = Vector3.ONE * 0.05
	var t := _echo_tween(root)
	t.set_parallel(true)
	t.tween_property(m, "scale", Vector3.ONE * size, open).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "rotation:z", PI / 3.0, open + 0.15).from(0.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.set_parallel(false)
	t.tween_interval(hold)
	if droop:
		t.set_parallel(true)
		t.tween_property(m, "rotation:x", 1.1, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(m, "position:y", -0.2, 0.3)
		t.set_parallel(false)
	var spread := 0.12 if droop else 0.4 * size
	var rise := -0.6 if droop else 0.25
	t.tween_callback(func() -> void: _petals(root.global_position, 7, [petal, heart], spread, rise, 0.6))
	t.tween_property(m, "scale", Vector3.ONE * 0.02, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

## `n` petals of cubes thrown out from `pos`: they fan out `spread` m and lift `rise` m (below 0: they fall), fluttering,
## gone after `time` s. Not awaited.
func _petals(pos: Vector3, n: int, colors: Array, spread: float, rise: float, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = pos
	var bits: Array[Node3D] = []
	var dirs: Array[Vector3] = []
	for i in n:
		var a := TAU * float(i) / float(n) + sin(float(i) * 2.3) * 0.5
		var b := Node3D.new()
		root.add_child(b)
		_echo_cube(b, 0, 0, 0, colors[i % colors.size()], 1.6, 0.45, 1.2)
		bits.append(b)
		dirs.append(Vector3(cos(a), 0.0, sin(a)) * (0.7 + 0.3 * absf(sin(float(i) * 1.7))))
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		var e := 1.0 - pow(1.0 - f, 2.0)
		for i in bits.size():
			bits[i].position = dirs[i] * spread * e + Vector3(0.0, rise * sin(f * PI * 0.5) - 0.2 * f * f, 0.0)
			bits[i].rotation = Vector3(sin(f * 9.0 + i) * 0.9, f * 4.0 + i, cos(f * 7.0 + i) * 0.6)
			bits[i].scale = Vector3.ONE * clampf((1.0 - f) * 3.0, 0.0, 1.0), 0.0, 1.0, time)
	t.tween_callback(root.queue_free)

## `n` petals blowing one after another from `from` to `to`, `arc` m high, over about `time` s. Not awaited.
func _petal_stream(from: Vector3, to: Vector3, n: int, colors: Array, time: float, arc: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var bits: Array[Node3D] = []
	for i in n:
		var b := Node3D.new()
		root.add_child(b)
		_echo_cube(b, 0, 0, 0, colors[i % colors.size()], 1.6, 0.45, 1.2)
		b.position = from
		b.visible = false
		bits.append(b)
	var lag := 0.5
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		for i in bits.size():
			var g := clampf(f * (1.0 + lag) - lag * float(i) / float(maxi(n - 1, 1)), 0.0, 1.0)
			var wob := Vector3(sin(g * 9.0 + i), 0.0, cos(g * 8.0 + i)) * 0.06
			bits[i].position = from.lerp(to, g) + Vector3(0.0, sin(g * PI) * arc, 0.0) + wob
			bits[i].rotation = Vector3(g * 6.0 + i, g * 3.0, sin(g * 8.0 + i))
			bits[i].visible = g > 0.0 and g < 1.0, 0.0, 1.0, time * (1.0 + lag))
	t.tween_callback(root.queue_free)

## A stem of `tall` cubes growing out of the ground at `at` with leaves and a blossom opening on its tip, standing `hold` s.
## Not awaited.
func _sprout(at: Vector3, tall: int, petal: Color, hold: float) -> void:
	hold *= MEND_HOLD
	_grow(at)   # the grove comes up with the sprout
	var root := _mend_root(at)
	var stem := Node3D.new()
	root.add_child(stem)
	for y in tall:
		_echo_cube(stem, 0, y + 0.5, 0, MEND_MOSS if y < tall - 1 else MEND_LEAF, 0.8, 1.0, 0.8)
	_echo_cube(stem, 0.9, tall * 0.4, 0, MEND_LEAF, 1.2, 0.6, 0.6)
	_echo_cube(stem, -0.9, tall * 0.4 + 1.0, 0, MEND_LEAF, 1.2, 0.6, 0.6)
	stem.scale = Vector3(1.4, 0.02, 1.4)
	var top := at + Vector3(0.0, (tall + 0.6) * ECHO_CUBE * 1.4, 0.0)
	var t := _echo_tween(root)
	t.tween_property(stem, "scale", Vector3.ONE * 1.4, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void: _flower(top, 0.45, petal, MEND_HEART, hold, 0.14))
	t.tween_interval(hold + 0.3)
	t.tween_property(stem, "scale", Vector3(1.4, 0.02, 1.4), 0.14)
	t.tween_callback(root.queue_free)

## Leaves whirling up round `at`, `r` m out, over `time` s. Not awaited.
func _leaf_whirl(at: Vector3, r: float, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var bits: Array[Node3D] = []
	for i in 8:
		var b := Node3D.new()
		root.add_child(b)
		_echo_cube(b, 0, 0, 0, MEND_LEAF if i % 2 == 0 else MEND_MOSS, 1.8, 0.4, 1.0)
		bits.append(b)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		for i in bits.size():
			var a := TAU * float(i) / 8.0 + f * TAU * 1.2
			bits[i].position = Vector3(cos(a) * r, 0.1 + f * 1.1 + 0.08 * sin(float(i)), sin(a) * r)
			bits[i].rotation = Vector3(0.4, -a, f * 3.0)
			bits[i].scale = Vector3.ONE * clampf((1.0 - f) * 4.0, 0.0, 1.0), 0.0, 1.0, time)
	t.tween_callback(root.queue_free)

## Leaves orbiting round `at`, `r` m out, one turn over `time` s, stretching longer as they go; then they fly off. Not awaited.
func _leaf_orbit(at: Vector3, n: int, r: float, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var bits: Array[Node3D] = []
	for i in n:
		var b := Node3D.new()
		root.add_child(b)
		_echo_cube(b, 0, 0, 0, MEND_LEAF if i % 2 == 0 else MEND_MOSS, 1.4, 0.45, 0.9)
		_echo_cube(b, 1.0, 0.1, 0, MEND_HEART, 0.5, 0.4, 0.5)
		bits.append(b)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		var out := r * (1.0 + maxf(f - 0.8, 0.0) * 6.0)
		for i in bits.size():
			var a := TAU * float(i) / float(n) + f * TAU
			bits[i].position = Vector3(cos(a) * out, 0.06 * sin(f * TAU * 2.0 + i), sin(a) * out)
			bits[i].rotation = Vector3(0.0, -a - PI / 2.0, 0.0)
			var long := 1.0 + minf(f, 0.8) * 2.0
			bits[i].scale = Vector3(long, 1.0, 1.0) * clampf((1.0 - f) * 5.0, 0.0, 1.0), 0.0, 1.0, time)
	t.tween_callback(root.queue_free)

## Gold pollen spiralling up round `at` over `time` s. Not awaited.
func _pollen_spiral(at: Vector3, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var bits: Array[Node3D] = []
	for i in 12:
		var b := Node3D.new()
		root.add_child(b)
		_echo_cube(b, 0, 0, 0, MEND_HEART if i % 3 != 0 else MEND_LEAF, 0.8, 0.8, 0.8)
		b.visible = false
		bits.append(b)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		for i in bits.size():
			var g := clampf(f * 1.6 - 0.6 * float(i) / 11.0, 0.0, 1.0)
			var a := float(i) * 0.9 + g * TAU * 1.5
			bits[i].position = Vector3(cos(a) * 0.55, 0.1 + g * 1.3, sin(a) * 0.55)
			bits[i].visible = g > 0.0 and g < 1.0, 0.0, 1.0, time * 1.6)
	t.tween_callback(root.queue_free)

## A vine of cubes growing from `a` to `b` over `time` s, standing `hold` s, then drawing back. `thorns`: thorns along it
## and a rosebud on its tip (Thorn Prick). Awaits its growth.
func _vine(a: Vector3, b: Vector3, time: float, hold: float, thorns := false) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var d := (b - a)
	var across := d.cross(Vector3.UP).normalized() if absf(d.normalized().dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var n := clampi(int(d.length() / 0.09), 4, 40)
	var bits: Array[Node3D] = []
	for i in n + 1:
		var f := float(i) / float(n)
		var k := Node3D.new()
		root.add_child(k)
		k.position = a.lerp(b, f) + across * sin(f * TAU * 1.5) * 0.06 + Vector3(0.0, sin(PI * f) * (0.0 if thorns else 0.12), 0.0)
		_echo_cube(k, 0, 0, 0, MEND_MOSS if i % 2 == 0 else MEND_LEAF, 1.0, 1.0, 1.0)
		if i % 4 == 2:
			if thorns:
				_echo_cube(k, 0.0, 0.9, 0.0, MEND_LEAF.lightened(0.3), 0.4, 1.0, 0.4)
			else:
				_echo_cube(k, 1.1, 0.6, 0.0, MEND_LEAF, 1.4, 0.5, 0.8)
		k.visible = false
		bits.append(k)
	if thorns:
		var bud := Node3D.new()
		root.add_child(bud)
		bud.position = b
		_echo_cube(bud, 0, 0, 0, MEND_PINK, 1.8, 1.8, 1.8)
		_echo_cube(bud, 0, 0.9, 0, MEND_PINK.lightened(0.18), 1.0, 1.0, 1.0)
		_echo_cube(bud, 0, -0.9, 0, MEND_MOSS, 1.4, 0.6, 1.4)
		bud.visible = false
		bits.append(bud)
	var t := _echo_tween(root)
	for k in bits:
		t.tween_callback(k.show)
		t.tween_interval(time / float(bits.size()))
	if thorns:
		t.tween_callback(func() -> void: _burst(b, MEND_PINK, false))
	t.tween_interval(hold)
	for i in range(bits.size() - 1, -1, -1):
		t.tween_callback(bits[i].hide)
		t.tween_interval(0.12 / float(bits.size()))
	t.tween_callback(root.queue_free)
	await _wait(time)

## A bead of `color` running from `a` to `b` over `time` s, bursting there. Awaited.
func _bead(a: Vector3, b: Vector3, color: Color, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = a
	_echo_cube(root, 0, 0, 0, color, 2.0, 2.0, 2.0)
	_echo_cube(root, 0, 0, 0, color.lightened(0.25), 1.2, 2.6, 1.2)
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void: root.position = a.lerp(b, f) + Vector3(0.0, sin(PI * f) * 0.12, 0.0), 0.0, 1.0, time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void: _burst(b, color, false))
	t.tween_callback(root.queue_free)
	await _wait(time)

## A garland of small blossoms and leaves from `a` to `b`, arching up, opening one after another, standing `hold` s. Not awaited.
func _garland(a: Vector3, b: Vector3, hold: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var n := clampi(int(a.distance_to(b) / 0.16), 3, 24)
	var c := _toward_camera()
	var bits: Array[Node3D] = []
	for i in n + 1:
		var f := float(i) / float(n)
		var k := Node3D.new()
		root.add_child(k)
		k.position = a.lerp(b, f) + Vector3(0.0, sin(PI * f) * 0.3, 0.0)
		k.rotation.y = atan2(c.x, c.z)
		if i % 2 == 0:
			var fl := _flower_model(MEND_PINK if i % 4 == 0 else MEND_DEW, MEND_HEART)
			fl.scale = Vector3.ONE * 0.5
			k.add_child(fl)
		else:
			_echo_cube(k, 0, 0, 0, MEND_LEAF, 1.6, 0.6, 0.8)
		k.scale = Vector3.ONE * 0.02
		bits.append(k)
	var t := _echo_tween(root)
	for k in bits:
		t.tween_property(k, "scale", Vector3.ONE, 0.04).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.set_parallel(true)
	for k in bits:
		t.tween_property(k, "scale", Vector3.ONE * 0.02, 0.15)
	t.set_parallel(false)
	t.tween_callback(root.queue_free)

## A seed lobbed from `a` to `b` over `time` s, spinning; it lands with a puff of pollen. Awaited.
func _seed_lob(a: Vector3, b: Vector3, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = a
	var m := Node3D.new()
	root.add_child(m)
	_echo_cube(m, 0, 0, 0, MEND_HEART, 1.6, 2.0, 1.6)
	_echo_cube(m, 0, 1.2, 0, MEND_MOSS, 1.2, 0.6, 1.2)
	m.scale = Vector3.ONE * 1.3
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		root.position = a.lerp(b, f) + Vector3(0.0, sin(PI * f) * 0.6, 0.0)
		m.rotation = Vector3(f * 8.0, 0.0, f * 5.0), 0.0, 1.0, time)
	t.tween_callback(func() -> void:
		_burst(b + Vector3(0.0, 0.1, 0.0), MEND_HEART, false)
		_ring(b, MEND_LEAF, 0.1, 0.5, 0.3))
	t.tween_callback(root.queue_free)
	await _wait(time)

## `n` tall petals rising round `at` in a closed ring, leaning in over its feet, standing `hold` s, then opening out and gone.
## Not awaited.
func _petal_fence(at: Vector3, n: int, body: Color, tip: Color, hold: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var pivots: Array[Node3D] = []
	for i in n:
		var a := TAU * float(i) / float(n)
		var dir := Vector3(cos(a), 0.0, sin(a))
		var p := Node3D.new()
		root.add_child(p)
		p.position = dir * 0.5
		p.rotation.y = atan2(dir.x, dir.z)
		var m := Node3D.new()
		p.add_child(m)
		for y in 3:
			_echo_cube(m, 0, y + 0.5, 0, body if y < 2 else body.lightened(0.2), 1.8 - 0.3 * y, 1.0, 0.5)
		_echo_cube(m, 0, 3.4, 0, tip, 0.8, 0.8, 0.5)
		m.scale = Vector3(1.5, 0.02, 1.5)
		p.rotation.x = -0.2
		pivots.append(p)
	var t := _echo_tween(root)
	t.set_parallel(true)
	for p in pivots:
		t.tween_property(p.get_child(0), "scale", Vector3.ONE * 1.5, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.set_parallel(false)
	t.tween_callback(func() -> void: _ring(at, MEND_DEW, 0.4, 0.6, 0.3))
	t.tween_interval(hold)
	t.set_parallel(true)
	for p in pivots:
		t.tween_property(p, "rotation:x", 1.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(p.get_child(0), "scale", Vector3.ONE * 0.02, 0.2).set_delay(0.08)
	t.set_parallel(false)
	t.tween_callback(root.queue_free)

## A pod of moss and leaf cubes, an egg 8 layers tall round `at`, wrapping it bottom up over `time` s (0: whole at once),
## a bud on its top. The caller ends it.
func _pod(at: Vector3, time: float) -> Node3D:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	root.scale = Vector3.ONE * 1.8
	var layers: Array[Node3D] = []
	for y in 8:
		var ring := Node3D.new()
		root.add_child(ring)
		var r := 2.9 * pow(sin(PI * (float(y) + 0.6) / 8.6), 0.6)
		var count := maxi(roundi(TAU * r / 1.1), 3)
		for i in count:
			var a := TAU * float(i) / float(count) + float(y) * 0.3
			_echo_cube(ring, cos(a) * r, y + 0.5, sin(a) * r, MEND_MOSS if (i + y) % 3 != 0 else MEND_LEAF, 1.2, 1.0, 1.2)
		if y == 7:
			_echo_cube(ring, 0, 8.3, 0, MEND_PINK, 1.4, 1.2, 1.4)
		ring.visible = time <= 0.0
		layers.append(ring)
	if time > 0.0:
		var t := _echo_tween(root)
		for ring in layers:
			t.tween_callback(ring.show)
			t.tween_interval(time / 8.0)
	return root

## A pale moon of dew cubes facing the camera, rising from `a` to `b` over `time` s, standing `hold` s, then fading. Not awaited.
func _moon(a: Vector3, b: Vector3, time: float, hold: float) -> void:
	var root := _mend_root(a)
	var m := Node3D.new()
	root.add_child(m)
	for x in range(-3, 4):
		for y in range(-3, 4):
			if x * x + y * y > 10:
				continue
			var lit := (x + 1.5) * (x + 1.5) + (y - 1.0) * (y - 1.0) <= 5.0
			_echo_cube(m, x * 1.2, y * 1.2, 0, MOON_LIT if lit else MOON_SHADE, 1.2, 1.2, 0.6)   # deep enough to stay a moon under the watercolor (V2)
	m.scale = Vector3.ONE * 0.1
	var t := _echo_tween(root)
	t.set_parallel(true)
	t.tween_property(root, "position", b, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "scale", Vector3.ONE * 1.4, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.set_parallel(false)
	t.tween_interval(hold)
	t.tween_callback(func() -> void: _petals(root.global_position, 6, [MEND_DEW, MEND_PINK], 0.4, -0.3, 0.5))
	t.tween_property(m, "scale", Vector3.ONE * 0.02, 0.18)
	t.tween_callback(root.queue_free)

## A big drop of dew falling from `a` onto `b` over `time` s. Awaited.
func _dew_fall(a: Vector3, b: Vector3, time: float) -> void:
	var root := _mend_root(a)
	var widths := [2.6, 2.2, 1.6, 1.0, 0.6]
	for y in widths.size():
		_echo_cube(root, 0, y, 0, MEND_DEW if y > 0 else MEND_DEW.darkened(0.1), widths[y], 1.0, widths[y])
	_echo_cube(root, -0.5, 1.2, 0.8, MEND_DEW.lightened(0.25), 0.6, 0.8, 0.4)
	var t := _echo_tween(root)
	t.tween_property(root, "position", b, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)
	await _wait(time)

## `u` leaps from `a` to `b` over `time` s on a stream of leaves. Awaited.
func _leaf_arc(u: Unit, a: Vector3, b: Vector3, time: float) -> void:
	if not stage.has_unit(u):
		return
	var holder := stage.holder_of(u)
	_petal_stream(a + Vector3(0.0, 0.3, 0.0), b + Vector3(0.0, 0.3, 0.0), 9, [MEND_LEAF, MEND_MOSS, MEND_PINK], time * 0.9, 0.9)
	var t := _tween()
	t.tween_method(func(f: float) -> void: holder.position = a.lerp(b, f) + Vector3(0.0, sin(PI * f) * 0.9, 0.0), 0.0, 1.0, time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished

# --- The Thornweaver (owner, 2026-11-17): bark and moss, a mix of vines and roots, bramble clumps, and carnivorous plants
# (snapping pods, a pitcher, spores and sap). Every skill moves its own way. docs/decisions/combat/2026-11-17-thornweaver-look.md

const TW_MOSS := Color(0.33, 0.42, 0.2)   # dark olive moss
const TW_DEEP := Color(0.19, 0.24, 0.11)   # deep moss, the shadowed side
const TW_BARK := Color(0.42, 0.28, 0.16)   # bark
const TW_THORN := Color(0.76, 0.68, 0.5)   # pale wood: thorns and teeth
const TW_SAP := Color(0.74, 0.53, 0.18)   # amber sap
const TW_SPORE := Color(0.62, 0.6, 0.42)   # dusty spores
var _tw_seeds: Array = []   # Mass Sprout, Sprout: the Seeds' tiles as the skill was used

func _stage_thornweaver(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var up := Vector3.UP
	var chest := stage.unit_chest(user)
	var tile := stage.cell_top(cell) if battle.grid.has_tile(cell) else center
	var flat := Vector3(tile.x - origin.x, 0.0, tile.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	var side := _echo_side(fwd)
	var foes: Array[Unit] = []
	var allies: Array[Unit] = []
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if u == user or not stage.has_unit(u) or foes.has(u) or allies.has(u):
			continue
		if u.side == user.side:
			allies.append(u)
		else:
			foes.append(u)
	var other: Unit = battle.unit_at(cell) if battle.grid.has_tile(cell) else null
	if other != null and (other == user or not stage.has_unit(other)):
		other = null
	var foe: Unit = foes[0] if not foes.is_empty() else (other if other != null and other.side != user.side else null)
	var ally: Unit = allies[0] if not allies.is_empty() else (other if other != null and other.side == user.side else null)
	var foe_at := stage.unit_rest(foe) if foe != null else tile
	var ally_at := stage.unit_rest(ally) if ally != null else tile
	var brambles: Array = battle.own_brambles(user)
	_verdant_pose(user)
	match id:
		&"bramble_patch":   # brambles run out to the patch, and its four tiles heave up in clumps
			_bramble_trail(origin, tile, 0.25, 0.2, 0.75)
			await _wait(0.2)
			var k := 0
			for c: Vector2i in [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]:
				if battle.grid.has_tile(c):
					_bramble(stage.cell_top(c), 1.0, 0.45, 0.05 * k)
					k += 1
			await _wait(0.55)
		&"hedge_line":   # a hedge rears up tile by tile down the line, a wave of brambles
			var d := Vector2i(signi(Grid.offset(cell, user.cell).x), signi(cell.y - user.cell.y))
			if absi(Grid.offset(cell, user.cell).x) >= absi(cell.y - user.cell.y):
				d = Vector2i(signi(Grid.offset(cell, user.cell).x), 0)
			else:
				d = Vector2i(0, signi(cell.y - user.cell.y))
			if d == Vector2i.ZERO:
				d = Vector2i(1, 0)
			for k in 4:
				var c := cell + d * k
				if battle.grid.has_tile(c):
					_bramble(stage.cell_top(c), 1.15, 0.4, 0.09 * k)
			await _wait(0.7)
		&"grasping_roots":   # brambles run out from your patch to it, close round its feet, and haul it in
			var from := _tw_nearest(brambles, foe_at, origin)
			await _bramble_trail(from, foe_at, 0.22, 0.35)
			_bramble_ring(foe_at, 0.4)
			await _wait(0.3)
		&"thorn_burst":   # the bramble tile bursts: pale thorns shoot out across the ground every way, splinters of bark fly
			_bramble(tile, 1.3, 0.05, 0.0)
			await _wait(0.12)
			_spikes_out(tile, 10, 1.25)
			_burst(tile + up * 0.25, TW_BARK, true)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.5, 0.15)
			await _wait(0.4)
		&"creeping_vines":   # your brambles creep toward it: a slow wave of clumps from every bramble tile
			for c: Vector2i in brambles:
				var at := stage.cell_top(c)
				if _flat_dist(at, foe_at) > 0.6:
					_bramble_trail(at, at.lerp(foe_at, 0.7), 0.45, 0.3, 0.85)
			await _wait(0.75)
		&"vine_lasso":   # brambles race along the ground from your feet to it, close round its feet, and drag it in
			await _bramble_trail(origin, foe_at, 0.18, 0.3)
			_bramble_ring(foe_at, 0.35)
			await _wait(0.25)
		&"lash_back":   # the bramble tile's clumps pile up into a heap that leans back and crashes down on it
			var from := _tw_nearest(brambles, foe_at, origin)
			await _bramble_heap(from, foe_at)
			_spikes_out(foe_at, 6, 0.45)
			_burst(stage.unit_chest(foe) if foe != null else foe_at + up * 0.5, TW_THORN, false)
		&"pitcher_bloom":
			var held: Variant = user.item_state.get(&"holding")
			if held is Unit and stage.has_unit(held):   # a pitcher heaves up round it, closes its lid, and sinks with it inside
				var h := stage.holder_of(held)
				var at: Vector3 = _ground(h.position)
				var jar := _pitcher(at, 1.25)
				await _wait(0.35)
				h.position = stage.unit_rest(held)   # off the board, in the pitcher
				_tw_spores(at + up * 0.9, 6)
				await _wait(0.35)
				var t := _echo_tween(jar)
				t.tween_property(jar, "position:y", at.y - 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				t.tween_callback(jar.queue_free)
				await _wait(0.3)
			else:   # spat out: the pitcher rises by you and spits it in a gush of amber sap onto its tile
				var at := _ground(origin + side * 0.5)
				var jar := _pitcher(at, 0.0)
				await _wait(0.3)
				await _tw_blob(at + up * 0.9, tile + up * 0.1, TW_SAP, 0.22)
				if other != null:
					stage.release_rest(other)
				var t := _echo_tween(jar)
				t.tween_interval(0.15)
				t.tween_property(jar, "position:y", at.y - 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				t.tween_callback(jar.queue_free)
				await _wait(0.3)
		&"leash":   # a root runs along the ground from your feet to its feet and ties on, amber knots along it
			_tw_roots(origin, foe_at, 0.3, 0.5, false, true)
			await _wait(0.3)
			_coil_feet(foe_at, 0.4)
			await _wait(0.3)
		&"mirror_thorn":   # a thorn spire rises at your side and its twin at the ally's, brambles running between you
			_spire(_ground(origin + side * 0.45), 0.5)
			_spire(_ground(ally_at + side * 0.45), 0.5)
			await _wait(0.15)
			await _bramble_trail(origin, ally_at, 0.2, 0.3, 0.8)   # brambles run between your feet
		&"sow_seed":   # a seed flicked to the tile burrows in with a puff of earth, and a shoot peeks up
			await _tw_seed(chest + side * 0.25, tile, 0.24)
			_ring(tile, TW_BARK, 0.1, 0.5, 0.3)
			_spire(tile, 0.4, 0.4)
			await _wait(0.2)
		&"sprout":   # the Seeds near it crack open into snapping pods that spit thorns at it
			for c: Vector2i in _tw_seeds:
				var at := stage.cell_top(c)
				_snap_pod(at, 0.9, 0.35)
				await _wait(0.12)
				_tw_thorn_shot(at + up * 0.35, stage.unit_chest(foe) if foe != null else foe_at + up * 0.5)
			await _wait(0.3)
		&"mass_sprout":   # every Seed bursts at once into a pod that snaps shut round it, and spores puff out
			for c: Vector2i in (_tw_seeds if not _tw_seeds.is_empty() else [cell]):   # never nothing (V3)
				var at := stage.cell_top(c)
				_snap_pod(at, 0.85, 0.3)
				_tw_spores(at + up * 0.3, 5)
			await _wait(0.6)
		&"taproot":   # a ring of roots draws round its tile, and a taproot plunges into the ground at its feet
			_root_ring(foe_at, 1.0, 0.35, 0.45)
			await _wait(0.3)
			_spire(_ground(foe_at - fwd * 0.4), 0.45, 0.6, true)
			await _wait(0.4)
		&"sap_blob":   # a blob of amber sap lobbed onto it, splashing and dripping on its tile
			await _tw_blob(chest + side * 0.25, foe_at + up * 0.15, TW_SAP, 0.26)
			_ring(foe_at, TW_SAP, 0.1, 0.55, 0.3)
			await _wait(0.2)
		&"reaching_vine":   # brambles race out along the line, then haul you along it
			await _bramble_trail(origin, origin + fwd * 4.0, 0.22, 0.3)
			await _wait(0.1)
		&"spore_burst":   # a puffball of spores flies down the line and bursts into a dusty cloud
			var to := stage.unit_chest(foe) if foe != null else tile + up * 0.5
			await _tw_blob(chest + side * 0.25, to, TW_SPORE, 0.24)
			_tw_spores(to, 12)
			_ring(_ground(to), TW_SPORE, 0.2, 1.1, 0.4)
			await _wait(0.3)
		&"rescue_vine":   # brambles run to the ally, close round its feet, and draw it in to you
			await _bramble_trail(origin, ally_at, 0.2, 0.35)
			_bramble_ring(ally_at, 0.7)
			_ring(ally_at, TW_MOSS, 0.2, 1.0, 0.35)
			if ally != null:
				_squash(ally, SQUASH_HIT, 0.06, RECOVER_TIME)   # caught and drawn in
			await _wait(0.4)
		&"bramble_bloom":   # bramble roses of pale wood open at the tile's four corners, round whoever stands on it
			var k := 0
			for at: Vector3 in _corners(tile):
				_bramble(at, 0.55, 0.55, 0.04 * k)
				k += 1
			await _wait(0.12)
			for at: Vector3 in _corners(tile):   # at its middle the rose hid behind the unit on it
				_flower(at + up * 0.3, 1.0, TW_THORN, TW_SAP, 0.5, 0.25)
			await _wait(0.6)
		&"overgrowth":   # every bramble tile sends roots out every way, and new clumps heave up where they stop
			# From the brambles as they were (owner, 2026-11-20: the new tiles appeared from nowhere; the rules had spread them
			# already, so every tile looked old and nothing reached the new ones)
			var cells: Array = _tw_before if not _tw_before.is_empty() else (brambles if not brambles.is_empty() else [cell])
			_tw_before = []
			var k := 0
			for c: Vector2i in cells:
				var at := stage.cell_top(c)
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if battle.grid.has_tile(c + d) and not cells.has(c + d):
						_tw_roots(at, stage.cell_top(c + d), 0.25, 0.25)
						_bramble(stage.cell_top(c + d), 0.75, 0.3, 0.22 + 0.02 * k)
						k += 1
			await _wait(0.7)
		&"parasite_seed":   # a seed shot at it lands at its feet and roots in: tendrils curl round its feet, shoots spring up beside it
			await _tw_seed(chest + side * 0.25, foe_at, 0.22)
			_coil_feet(foe_at, 0.5)
			_spire(_ground(foe_at + side * 0.4), 0.3, 0.45)
			_spire(_ground(foe_at - side * 0.4), 0.25, 0.45)
			_tw_spores(foe_at + up * 0.3, 5)
			await _wait(0.35)
		&"burrow_step":   # you sink into the earth, a root ripples under the ground to the Seed, and you rise there
			var dest := tile
			_ring(origin, TW_BARK, 0.1, 0.6, 0.3)   # a ring of earth, not dust: dust clouded over it
			await _run_to(user, [origin, origin - up * 0.9], 0.14)
			_tw_roots(origin, dest, 0.18, 0.2)
			await _run_to(user, [origin - up * 0.9, dest - up * 0.9], 0.16)
			await _run_to(user, [dest - up * 0.9, dest], 0.14)
			_spire(_ground(origin), 0.3, 0.4)   # the Seed pops up where you stood
			_ring(dest, TW_MOSS, 0.1, 0.6, 0.3)
		&"harvest":   # down the line each bramble and Seed is torn up: thorns burst out of it, then it crumbles
			var d := fwd
			for k in 4:
				var at := _ground(origin + d * float(k + 1))
				if _on_board(at):
					_spikes_out(at, 6, 0.55, 0.08 * k)
			await _wait(0.6)
		&"snare":   # a trap of roots snaps shut round its feet
			_snap_pod(foe_at, 1.2, 0.25, true)
			await _wait(0.4)
		&"disarm":   # brambles run to its weapon side and a clump heaves up there, knocking the weapon off
			await _bramble_trail(origin, foe_at + side * 0.4, 0.18, 0.3)
			_bramble(_ground(foe_at + side * 0.45), 0.8, 0.3, 0.0)   # a clump heaves up at its weapon side
			_burst(stage.unit_chest(foe) + side * 0.4 if foe != null else foe_at + up * 0.5, TW_THORN, false)
			await _wait(0.3)
		&"vine_link":   # brambles run to it, close round its feet, and run on to the nearest other enemy, tangling the two
			var near: Unit = null
			for u: Unit in battle.units:
				if u != foe and u.is_alive() and stage.has_unit(u) and foe != null and u.side == foe.side and (near == null or Grid.distance(u.cell, foe.cell) < Grid.distance(near.cell, foe.cell)):
					near = u
			var b := stage.unit_rest(near) if near != null else foe_at + side * 1.0
			await _bramble_trail(origin, foe_at, 0.15, 0.25, 0.85)
			_bramble_ring(foe_at, 0.4)
			await _bramble_trail(foe_at, b, 0.18, 0.3)
			_bramble_ring(b, 0.35)
		&"seed_spit":   # Mor's pod at its side opens and spits a seed; the seed drops beside the target
			var pod_at := _ground(origin + side * 0.5)
			_snap_pod(pod_at, 1.0, 0.35)
			await _wait(0.12)
			await _tw_seed(pod_at + up * 0.4, stage.unit_chest(foe) if foe != null else tile + up * 0.5, 0.18)
			_burst(stage.unit_chest(foe) if foe != null else tile, TW_BARK, false)
		_:   # anything else of the Thornweaver's: brambles run along the ground to the target
			await _bramble_trail(origin, tile, 0.18, 0.25)

## The tile top of the bramble nearest `to` that is not under it (a vine from its own tile had no length and showed
## nothing), or `fallback` if there is none.
func _tw_nearest(cells: Array, to: Vector3, fallback: Vector3) -> Vector3:
	var best := fallback
	var dist := INF
	for c: Vector2i in cells:
		var p := stage.cell_top(c)
		var d := _flat_dist(p, to)
		if d > 0.6 and d < dist:
			dist = d
			best = p
	return best

## One bramble clump, built exactly as the board draws its standing brambles, with the board's own cubes (Stage3D._voxel,
## its `_make_ground_voxels` &"brambles"): a bark root, three stacked moss cubes getting smaller, pale wood thorns. So a
## cast's brambles are the board's brambles, moving.
func _tw_clump(rng: RandomNumberGenerator) -> Node3D:
	var m := Node3D.new()
	stage._voxel(m, Vector3(0.0, 0.03, 0.0), Vector3(0.24, 0.05, 0.24), TW_BARK, rng.randf() * TAU)
	for j in 3:
		stage._voxel(m, Vector3(rng.randf_range(-0.08, 0.08), 0.09 + 0.09 * j, rng.randf_range(-0.08, 0.08)), Vector3.ONE * rng.randf_range(0.16, 0.21) * (1.0 - 0.2 * j),
				TW_MOSS if j % 2 == 0 else TW_DEEP, rng.randf() * TAU)
	for j in 3:
		var thorn := stage._voxel(m, Vector3(rng.randf_range(-0.11, 0.11), rng.randf_range(0.1, 0.26), rng.randf_range(-0.11, 0.11)), Vector3(0.035, 0.09, 0.035), TW_THORN)
		thorn.rotation = Vector3(rng.randf_range(-0.9, 0.9), 0.0, rng.randf_range(-0.9, 0.9))
	return m

## A clump heaving up out of the ground at `at` after `delay`, `size`, standing `hold` s, then sinking back. Not awaited.
func _tw_clump_rise(at: Vector3, size: float, hold: float, delay: float, rng: RandomNumberGenerator) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	root.add_child(_tw_clump(rng))
	root.scale = Vector3(size, 0.05, size)
	var t := _echo_tween(root)
	t.tween_interval(delay)
	t.tween_callback(_grow.bind(at))   # the tile's brambles grow in as this clump heaves up
	t.tween_property(root, "scale", Vector3.ONE * size, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(root, "scale", Vector3(size, 0.02, size), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(root.queue_free)

## A bramble tile heaving up at `at` after `delay`: four clumps, as the board's bramble tiles stand, `size`, standing `hold`
## s, then sinking back. Not awaited.
func _bramble(at: Vector3, size: float, hold: float, delay: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(at) ^ 77
	for i in 4:
		var spot := Vector3(rng.randf_range(-0.28, 0.28), 0.0, rng.randf_range(-0.28, 0.28)) * size
		_tw_clump_rise(at + spot, size * 1.15, hold, delay + 0.03 * i, rng)

## Brambles running along the ground from `a` to `b`: a wave of clumps heaving up one after another over `time` s (awaited),
## standing `hold` s, then sinking back. Off the board, none. The Thornweaver's vines, made of the board's own brambles.
func _bramble_trail(a: Vector3, b: Vector3, time: float, hold: float, size := 1.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(a) ^ hash(b)
	var d := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var across := d.normalized().cross(Vector3.UP) if d.length() > 0.01 else Vector3.RIGHT
	var n := clampi(int(d.length() / 0.24), 2, 24)
	for i in n + 1:
		var f := float(i) / float(n)
		var p := a.lerp(b, f) + across * rng.randf_range(-0.07, 0.07)
		if _on_board(p):
			_tw_clump_rise(_ground(p), size, hold + time * (1.0 - f), time * f, rng)
	await _wait(time)

## Clumps heaving up in a ring round the feet at `at`, standing `hold` s. Not awaited.
func _bramble_ring(at: Vector3, hold: float) -> void:
	at = _ground(at)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(at) ^ 31
	for i in 6:
		var a := TAU * float(i) / 6.0 + 0.3
		_tw_clump_rise(at + Vector3(cos(a), 0.0, sin(a)) * 0.36, 0.9, hold, 0.025 * i, rng)

## Lash Back: the bramble tile's clumps pile up at `at` into a tall heap, which leans back and crashes down toward `to`.
## Awaited.
func _bramble_heap(at: Vector3, to: Vector3) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(at) ^ 5
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var d := Vector3(to.x - at.x, 0.0, to.z - at.z)
	root.rotation.y = atan2(d.x, d.z)
	var tower := Node3D.new()
	root.add_child(tower)
	var parts: Array[Node3D] = []
	for i in 6:   # clumps stacked one on another, smaller toward the top
		var c := _tw_clump(rng)
		tower.add_child(c)
		c.position = Vector3(rng.randf_range(-0.04, 0.04), 0.2 * i, rng.randf_range(-0.04, 0.04))
		c.scale = Vector3.ONE * (1.25 - 0.1 * i)
		c.visible = false
		parts.append(c)
	var t := _echo_tween(root)
	for c in parts:   # it piles up
		t.tween_callback(c.show)
		t.tween_interval(0.035)
	t.tween_property(tower, "rotation:x", -0.35, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)   # leans back
	t.tween_property(tower, "rotation:x", PI * 0.5, 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)   # crashes over
	t.tween_property(tower, "scale", Vector3(1.0, clampf(d.length() / 1.1, 0.6, 2.0), 1.0), 0.06)   # its top on the target
	t.tween_interval(0.25)
	t.tween_property(tower, "scale", Vector3(1.0, 1.0, 0.02), 0.16)
	t.tween_callback(root.queue_free)
	await _wait(0.21 + 0.12 + 0.12 + 0.06)

## Pale thorns shooting out low across the ground from `at`, `n` of them, `reach` far, after `delay`. Not awaited.
func _spikes_out(at: Vector3, n: int, reach: float, delay := 0.0) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	var spikes: Array[Node3D] = []
	for i in n:
		var a := TAU * float(i) / float(n) + randf() * 0.3
		var k := Node3D.new()
		root.add_child(k)
		k.rotation.y = a
		var tip := Node3D.new()
		k.add_child(tip)
		tip.rotation.x = -1.1   # leaning out, low over the ground
		for y in 4:
			_echo_cube(tip, 0, y, 0, TW_THORN if y > 1 else TW_BARK, 0.7 - y * 0.12, 1.0, 0.7 - y * 0.12)
		tip.scale = Vector3.ONE * 0.05
		spikes.append(tip)
	var t := _echo_tween(root)
	t.tween_interval(delay)
	t.tween_method(func(f: float) -> void:   # they grow and run out along the ground together
		for s in spikes:
			s.scale = Vector3.ONE * lerpf(0.05, 2.4, minf(f * 2.0, 1.0))   # at 1.4 the thorns were splinters
			s.position = Vector3(0.0, 0.0, -reach * f), 0.0, 1.0, 0.18)
	t.tween_interval(0.25)
	t.tween_property(root, "scale", Vector3(1.0, 0.02, 1.0), 0.15)
	t.tween_callback(root.queue_free)

## A point along `pts` at `f`, through a smooth curve (a quadratic through three points; a polyline otherwise).
static func _smooth_at(pts: Array, f: float) -> Vector3:
	if pts.size() == 3:
		var a: Vector3 = pts[0]
		var m: Vector3 = pts[1]
		var b: Vector3 = pts[2]
		return a.lerp(m, f).lerp(m.lerp(b, f), f)
	return _poly_at(pts, f)

## Roots of bark cubes crawling along the ground from `a` to `b` over `time` s, standing `hold` s, then sinking. `thorny`:
## thorns bud along them. `knots`: amber knots along them (a tether). Off the board, none. Not awaited.
func _tw_roots(a: Vector3, b: Vector3, time: float, hold: float, thorny := false, knots := false) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var d := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var across := d.normalized().cross(Vector3.UP) if d.length() > 0.01 else Vector3.RIGHT
	var n := clampi(int(d.length() / 0.09), 3, 50)
	var bits: Array[Node3D] = []
	for i in n + 1:
		var f := float(i) / float(n)
		var p := a.lerp(b, f) + across * sin(f * TAU * 2.0) * 0.07
		if not _on_board(p):
			continue
		var k := Node3D.new()
		root.add_child(k)
		k.position = _ground(p) + Vector3(0.0, 0.04, 0.0)
		var c := TW_SAP if knots and i % 5 == 0 else (TW_BARK if i % 2 == 0 else TW_DEEP)
		_echo_cube(k, 0, 0, 0, c, 1.9, 0.9, 1.9)   # at 1.1 roots were a faint scribble on the tiles
		if thorny and i % 5 == 3:
			_echo_cube(k, 0, 1.0, 0, TW_THORN, 0.6, 1.3, 0.6)
		k.visible = false
		bits.append(k)
	var t := _echo_tween(root)
	for k in bits:
		t.tween_callback(k.show)
		t.tween_interval(time / float(maxi(bits.size(), 1)))
	t.tween_interval(hold)
	t.tween_property(root, "scale", Vector3(1.0, 0.02, 1.0), 0.18)
	t.tween_callback(root.queue_free)

## A ring of roots drawing itself round `at` on the ground, `r` out, over `time` s. Not awaited.
func _root_ring(at: Vector3, r: float, time: float, hold: float) -> void:
	var pts: Array = []
	for i in 25:
		var a := TAU * float(i) / 24.0
		pts.append(at + Vector3(cos(a), 0.0, sin(a)) * r)
	var root := Node3D.new()
	_fx_root.add_child(root)
	var bits: Array[Node3D] = []
	for i in pts.size():
		var p: Vector3 = pts[i]
		if not _on_board(p):
			continue
		var k := Node3D.new()
		root.add_child(k)
		k.position = _ground(p) + Vector3(0.0, 0.04, 0.0)
		_echo_cube(k, 0, 0, 0, TW_BARK if i % 3 != 0 else TW_SAP, 1.9, 0.9, 1.9)
		k.visible = false
		bits.append(k)
	var t := _echo_tween(root)
	for k in bits:
		t.tween_callback(k.show)
		t.tween_interval(time / float(maxi(bits.size(), 1)))
	t.tween_interval(hold)
	t.tween_property(root, "scale", Vector3(1.0, 0.02, 1.0), 0.18)
	t.tween_callback(root.queue_free)

## Vines coiling round the feet at `at` and pulling tight, standing `hold` s. Not awaited.
func _coil_feet(at: Vector3, hold: float) -> void:
	at = _ground(at)
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at + Vector3(0.0, 0.06, 0.0)
	var loop := Node3D.new()
	root.add_child(loop)
	for i in 22:
		var a := TAU * float(i) / 11.0
		var k := Node3D.new()
		loop.add_child(k)
		k.position = Vector3(cos(a) * 0.38, float(i) * 0.012, sin(a) * 0.38)
		_echo_cube(k, 0, 0, 0, TW_MOSS if i % 4 != 0 else TW_THORN, 1.6, 1.6, 1.6)
	loop.scale = Vector3(1.4, 1.0, 1.4)
	var t := _echo_tween(root)
	t.tween_property(loop, "scale", Vector3(0.75, 1.0, 0.75), 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(loop, "scale", Vector3(0.75, 0.02, 0.75), 0.15)
	t.tween_callback(root.queue_free)

## A thorn spire of bark rising out of the ground at `at`, `size`, standing `hold` s. `plunge`: it drives down into the
## ground instead (a taproot). Not awaited.
func _spire(at: Vector3, size: float, hold := 0.5, plunge := false) -> void:
	if not _on_board(at):
		return
	at = _ground(at)
	var root := Node3D.new()
	_fx_root.add_child(root)
	var m := Node3D.new()
	root.add_child(m)
	for y in 6:
		_echo_cube(m, 0, y, 0, TW_THORN if y >= 4 else (TW_BARK if y % 2 == 0 else TW_DEEP), 1.2 - y * 0.15, 1.0, 1.2 - y * 0.15)
	_echo_cube(m, 0.8, 2, 0, TW_MOSS, 0.9, 0.6, 0.6)
	_echo_cube(m, -0.7, 3, 0, TW_MOSS, 0.8, 0.6, 0.6)
	m.scale = Vector3.ONE * size * 3.0
	var tall := 6.0 * ECHO_CUBE * size * 3.0
	var t := _echo_tween(root)
	if plunge:
		root.position = at + Vector3(0.0, 1.0, 0.0)
		m.rotation.x = PI   # point down
		root.position.y += tall
		t.tween_property(root, "position:y", at.y + tall * 0.4, 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
		t.tween_callback(func() -> void: _burst(at + Vector3(0.0, 0.05, 0.0), TW_BARK, false))
	else:
		root.position = at - Vector3(0.0, tall, 0.0)
		t.tween_property(root, "position:y", at.y, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(m, "scale", Vector3(size * 3.0, 0.02, size * 3.0), 0.16)
	t.tween_callback(root.queue_free)

## A snapping pod at `at`: two jaws of moss lined with pale teeth open wide and snap shut, standing `hold` s. `ring`: a trap
## of roots round the feet instead (Snare), open flat on the ground. Not awaited.
func _snap_pod(at: Vector3, size: float, hold: float, ring := false) -> void:
	at = _ground(at)
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at
	root.rotation.y = atan2(_toward_camera().x, _toward_camera().z) + PI * 0.5
	var jaws: Array[Node3D] = []
	for s in [-1.0, 1.0]:
		var hinge := Node3D.new()
		root.add_child(hinge)
		hinge.position = Vector3(0.0, 0.0 if ring else 0.1, 0.0)
		var j := Node3D.new()
		hinge.add_child(j)
		for x in range(-2, 3):
			for y in 3:
				if ring and y > 0:
					continue
				_echo_cube(j, x, y if not ring else 0, s * 1.6, TW_MOSS if (x + y) % 2 == 0 else TW_DEEP, 1.0, 1.0, 1.0)
			_echo_cube(j, x, 3 if not ring else 0.8, s * 1.0, TW_THORN, 0.4, 0.9, 0.4)   # teeth
		j.scale = Vector3.ONE * size * 1.5   # at 1x a pod was a speck at the feet; at 2.2 it hid the units beside it
		hinge.rotation.x = -s * (0.45 if not ring else 0.0)   # open: the jaws spread low (opened the other way, they sank into the ground)
		jaws.append(hinge)
	var t := _echo_tween(root)
	t.set_parallel(true)
	for k in jaws.size():
		var s := -1.0 if k == 0 else 1.0
		t.tween_property(jaws[k], "rotation:x", -s * (1.45 if not ring else 1.15), 0.1).set_delay(0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)   # snapped up shut
	t.set_parallel(false)
	t.tween_callback(func() -> void: _burst(at + Vector3(0.0, 0.25, 0.0), TW_MOSS, false))
	t.tween_interval(hold)
	t.tween_property(root, "scale", Vector3(1.0, 0.02, 1.0), 0.16)
	t.tween_callback(root.queue_free)

## A pitcher plant of moss with a bark rim heaving up out of the ground at `at`. Returns its root; `hold` > 0 ends it after
## that many seconds, else the caller ends it.
func _pitcher(at: Vector3, hold: float) -> Node3D:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = at - Vector3(0.0, 1.0, 0.0)
	var m := Node3D.new()
	root.add_child(m)
	for y in 6:
		var r := 4.2 if y in [1, 2, 3] else 3.4
		for i in 12:
			var a := TAU * float(i) / 12.0
			_echo_cube(m, cos(a) * r, y, sin(a) * r, TW_BARK if y == 5 else (TW_MOSS if (i + y) % 2 == 0 else TW_DEEP), 1.3, 1.0, 1.3)
	_echo_cube(m, 0, 6.6, -3.4, TW_MOSS, 5.0, 0.6, 3.0)   # its lid
	m.scale = Vector3.ONE * 1.0   # at 1.3 it covered the caster beside it too
	var t := _echo_tween(root)
	t.tween_property(root, "position:y", at.y, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hold > 0.0:
		t.tween_interval(hold)
		t.tween_property(root, "position:y", at.y - 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(root.queue_free)
	return root

## Dusty spores puffing up from `pos` and drifting away. Not awaited.
func _tw_spores(pos: Vector3, n: int) -> void:
	for i in n:
		var root := Node3D.new()
		_fx_root.add_child(root)
		root.position = pos
		_echo_cube(root, 0, 0, 0, TW_SPORE if i % 3 != 0 else TW_MOSS, 1.3, 1.3, 1.3)
		var a := randf() * TAU
		var to := pos + Vector3(cos(a) * randf_range(0.3, 0.7), randf_range(0.2, 0.6), sin(a) * randf_range(0.3, 0.7))
		var t := _echo_tween(root)
		t.tween_property(root, "position", to, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(root, "scale", Vector3.ONE * 0.05, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(root.queue_free)

## A blob of cubes in `color` lobbed from `a` to `b` over `time` s; it splats. Awaited.
func _tw_blob(a: Vector3, b: Vector3, color: Color, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = a
	var m := Node3D.new()
	root.add_child(m)
	for p: Vector3 in [Vector3.ZERO, Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		_echo_cube(m, p.x * 0.8, p.y * 0.8, p.z * 0.8, color if p != Vector3.ZERO else color.darkened(0.2), 1.2, 1.2, 1.2)
	m.scale = Vector3.ONE * 2.2   # at 1.4 it read as a speck
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		root.position = a.lerp(b, f) + Vector3(0.0, sin(PI * f) * 0.7, 0.0)
		m.rotation = Vector3(f * 5.0, f * 3.0, 0.0), 0.0, 1.0, time)
	t.tween_callback(func() -> void: _burst(b, color, true))
	t.tween_callback(root.queue_free)
	await _wait(time)

## A bark seed flicked from `a` to `b` over `time` s; it burrows in with a puff of earth. Awaited.
func _tw_seed(a: Vector3, b: Vector3, time: float) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = a
	var m := Node3D.new()
	root.add_child(m)
	_echo_cube(m, 0, 0, 0, TW_BARK, 1.4, 1.8, 1.4)
	_echo_cube(m, 0, 1.1, 0, TW_MOSS, 0.8, 0.6, 0.8)
	m.scale = Vector3.ONE * 2.2   # at 1.3 a seed was a speck
	var t := _echo_tween(root)
	t.tween_method(func(f: float) -> void:
		root.position = a.lerp(b, f) + Vector3(0.0, sin(PI * f) * 0.5, 0.0)
		m.rotation = Vector3(f * 9.0, 0.0, f * 4.0), 0.0, 1.0, time)
	t.tween_callback(func() -> void: _burst(b + Vector3(0.0, 0.08, 0.0), TW_BARK, false))
	t.tween_callback(root.queue_free)
	await _wait(time)

## A pale thorn shot from `a` to `b`, nose first. Not awaited.
func _tw_thorn_shot(a: Vector3, b: Vector3) -> void:
	var root := Node3D.new()
	_fx_root.add_child(root)
	var m := Node3D.new()
	root.add_child(m)
	for y in 4:
		_echo_cube(m, 0, y, 0, TW_THORN if y > 0 else TW_BARK, 0.6 - y * 0.1, 1.0, 0.6 - y * 0.1)
	m.scale = Vector3.ONE * 1.5
	var aimed := _echo_aim(root, a, b, 4.0, 1.0)
	m.rotation.x = aimed[0]
	var t := _echo_tween(root)
	t.tween_property(root, "position", b, 0.14)
	t.tween_callback(func() -> void: _burst(b, TW_THORN, false))
	t.tween_callback(root.queue_free)

static func _earth_lean(dir: Vector3, amount: float) -> Vector2:
	if Vector2(dir.x, dir.z).length() < 0.05:
		return Vector2.ZERO
	var d := Vector3(dir.x, 0.0, dir.z).normalized()
	return Vector2(d.z, -d.x) * amount

## Tremor skills that hit at once or buff (no sequence): each its own earth, before the impacts.
##   Pebble Toss, Pebble Shot: a pebble thrown;  Crag Toss: a big rock lobbed, breaking in dust;  Stone Stomp: a stomp, and
##   spikes burst up along the row;  Fault Spike: a spike bursts up under the target;  Rattle: the 3x3 shakes, rubble on every
##   tile;  Petrify: stone crusts up round it;  Sink: the ground gives way under it;  an ally buff: stone rises round the ally.
##   A channel (Raise Ground, Stone Wall, Shove, Tremor Pulse, Fault Field): stone heaves up on its tiles, from the aim out.
func _stage_earth(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, results: Array, aim: Vector3) -> void:
	if ability.get("archetype") == &"quakebreaker":   # ground, not rock
		await _stage_ground(user, origin, cell, ability, results)
		return
	var circle := _magic_circle(origin, TREMOR_COLOR, SPELL_WINDUP * 0.7 + 0.2)
	_cast_pose(user, TREMOR_COLOR)
	_earth_fx(&"dust", origin, 0.4)
	await _wait(SPELL_WINDUP * 0.7)
	_fade_out_free(circle, 0.15, &"circle")
	var id: StringName = ability.get("skill_id") if ability.get("skill_id") != null else &""
	var top := stage.cell_top(cell) if battle.grid.has_tile(cell) else aim
	var chest := stage.unit_chest(user)
	match id:
		&"pebble_toss", &"pebble_shot":
			await _rock_throw(chest, aim, 0.16 if id == &"pebble_shot" else 0.22, 0.35 if id == &"pebble_shot" else 0.7)
			_earth_fx(&"rubble", aim)
		&"crag_toss":
			await _rock_throw(chest, top + Vector3(0.0, 0.3, 0.0), 0.5, 1.4)
			_earth_tile(cell, 0.0)
			_earth_fx(&"dust", top, 1.0)
			for d: Vector2i in Battle.DIRS4 + Battle.DIAG4:
				_earth_fx(&"rubble", stage.cell_top(cell + d) if battle.grid.has_tile(cell + d) else top)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.7, 0.25)
		&"stone_stomp":
			_squash(user, SQUASH_CROUCH, 0.08, 0.2)
			await _wait(0.08)
			_earth_fx(&"dust", stage.cell_top(user.cell), 0.6)
			var row: Array = battle.aim_cells(user, ability, cell)
			if row.is_empty():
				row = [cell]
			for c: Vector2i in row:
				_earth_tile(c, 0.55)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.5, 0.2)
		&"fault_spike":
			_earth_crack(cell)
			await _wait(0.06)
			_rock_spike(top, 1.15, 0.36)
			_earth_fx(&"rubble", top + Vector3(0.0, 0.2, 0.0), 0.5, true)
		&"rattle":
			for x in range(-1, 2):
				for y in range(-1, 2):
					var c := cell + Vector2i(x, y)
					if battle.grid.has_tile(c):
						_flash_tile(c, TREMOR_COLOR, 0.5, 0.6)
						_earth_fx(&"rubble", stage.cell_top(c))
			_earth_fx(&"dust", top, 1.3)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.8, 0.3)
		&"petrify":
			_rock_throw(chest, aim, 0.18, 0.4)
			await _wait(0.2)
			for k in 4:
				var a := TAU * float(k) / 4.0 + 0.4
				var off := Vector3(cos(a), 0.0, sin(a)) * 0.3
				_rock_spike(top + off, 0.7, 0.2, _earth_lean(-off, 0.35), 0.4)   # stone crusts up round it, leaning in
			_earth_fx(&"dust", top, 0.4)
		&"sink":
			_flash_tile(cell, ROCK_DARK, 0.8, 0.85)
			_earth_fx(&"dust", top, 0.6)
			_ring(top, ROCK_DARK, 0.8, 0.2, 0.3)   # the ground draws in under it
			var v := battle.unit_at(cell)
			if v != null and stage.has_unit(v):
				_squash(v, SQUASH_CROUCH, 0.1, 0.3)
			await _wait(0.12)
			_earth_fx(&"rubble", top)
		_:
			if int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) > 0:
				var cells: Array = battle.aim_cells(user, ability, cell)
				if cells.is_empty():
					cells = [cell]
				for ring: Array in _brand_rings(cells, cell):
					for c: Vector2i in ring:
						_earth_tile(c, 0.4)
					await _wait(0.05)
			elif ability.damage_dice != "" and ability.get("heals") != true:   # a hit with no look of its own (Shrapnel): stone bursts on each target
				for r: Dictionary in results:
					var u: Unit = r["unit"]
					if stage.has_unit(u):
						_earth_tile(u.cell, 0.5, _earth_lean(stage.cell_top(u.cell) - top, 0.4))
				_earth_fx(&"dust", top, 0.8)
			else:   # an ally buff: stone rises round each ally it touches, and settles over it
				var allies: Array = results.map(func(r: Dictionary) -> Unit: return r["unit"])
				if allies.is_empty() and battle.unit_at(cell) != null:
					allies = [battle.unit_at(cell)]
				for u: Unit in allies:
					if not stage.has_unit(u):
						continue
					var at := stage.cell_top(u.cell)
					for k in 5:
						var a := TAU * float(k) / 5.0
						var off := Vector3(cos(a), 0.0, sin(a)) * 0.38
						_rock_spike(at + off, 0.5, 0.18, _earth_lean(-off, 0.3), 0.3)
					_earth_fx(&"dust", at, 0.45)
					_ring(at, ROCK_LIGHT, 0.7, 0.3, 0.3)
	impact.emit()
	await _wait(0.15)

## Torrent: the Tidecaller's water and the Frostbinder's ice, drawn the way Cinder's fire is: one pooled one-shot particle node per
## kind, played where it is wanted. Water arrives as a swell of voxel columns (_water_swell) with drops off its crest; ice thrusts up in spikes, shatters and breathes cold.
## Every colour stays under the watercolor pass's paper brightness (gbc_watercolor.gdshader, paper_luma 0.88): no white foam, no pale ice.
const WATER_FOAM := Color(0.55, 0.82, 1.0)
const WATER_DEEP := Color(0.1, 0.34, 0.85)
const WATER_ABYSS := Color(0.05, 0.16, 0.55)
const ICE_PALE := Color(0.62, 0.88, 1.0)
const ICE_MID := Color(0.42, 0.74, 0.95)
const ICE_DEEP := Color(0.24, 0.5, 0.82)
const TIDE_STEP := 0.05   # seconds between one ring of tiles and the next

static func _is_torrent(color: Color) -> bool:
	return color == WATER_COLOR or color == FROST_COLOR

## Kinds: surge (drops thrown off a swell's crest), splash (a hit's drops), geyser (a spout), spikes (ice thrusting up), shatter (an ice hit), mist (cold breath).
func _torrent_fx(kind: StringName, pos: Vector3, big := false) -> void:
	var p := _take(kind, _make_torrent_fx.bind(kind)) as CPUParticles3D
	p.position = pos + Vector3(0.0, 0.05, 0.0)
	p.initial_velocity_max = float(p.get_meta(&"vmax")) * (1.5 if big else 1.0)
	p.scale_amount_max = float(p.get_meta(&"smax")) * (1.3 if big else 1.0)
	p.restart()
	p.emitting = true

func _make_torrent_fx(kind: StringName) -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.direction = Vector3.UP
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.3, 0.02, 0.3)
	var water_ramp := [WATER_FOAM, WATER_COLOR, WATER_DEEP, Color(WATER_ABYSS, 0.0)]
	var ice_ramp := [ICE_PALE, ICE_MID, ICE_DEEP, Color(ICE_DEEP, 0.0)]
	var offsets := PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	var colors: Array = water_ramp
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.3))
	p.scale_amount_curve = shrink
	p.mesh = _box("burst_cube", Vector3(0.07, 0.07, 0.07))
	match kind:
		&"surge":   # drops thrown off a swell's crest, falling back
			p.amount = 22
			p.lifetime = 0.65
			p.explosiveness = 0.7
			p.spread = 24.0
			p.initial_velocity_min = 1.8
			p.initial_velocity_max = 3.6
			p.gravity = Vector3(0.0, -7.0, 0.0)
			p.scale_amount_min = 0.7
			p.scale_amount_max = 1.4
		&"splash":   # a hit: drops thrown wide and low
			p.amount = 20
			p.lifetime = 0.5
			p.explosiveness = 1.0
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			p.emission_sphere_radius = 0.12
			p.spread = 80.0
			p.initial_velocity_min = 1.4
			p.initial_velocity_max = 3.2
			p.gravity = Vector3(0.0, -9.0, 0.0)
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.2
		&"geyser":   # a spout of water
			p.amount = 34
			p.lifetime = 0.7
			p.explosiveness = 0.5
			p.emission_box_extents = Vector3(0.12, 0.02, 0.12)
			p.spread = 5.0
			p.initial_velocity_min = 3.2
			p.initial_velocity_max = 5.6
			p.gravity = Vector3(0.0, -6.0, 0.0)
			p.scale_amount_min = 0.9
			p.scale_amount_max = 1.7
		&"spikes":   # ice thrusting up out of the ground
			colors = ice_ramp
			p.mesh = _box("ice_spike", Vector3(0.06, 0.24, 0.06))
			p.amount = 14
			p.lifetime = 0.5
			p.explosiveness = 0.9
			p.emission_box_extents = Vector3(0.34, 0.02, 0.34)
			p.spread = 10.0
			p.initial_velocity_min = 2.6
			p.initial_velocity_max = 4.4
			p.gravity = Vector3(0.0, -14.0, 0.0)
			p.scale_amount_min = 0.8
			p.scale_amount_max = 1.5
		&"shatter":   # an ice hit: shards in every direction
			colors = ice_ramp
			p.mesh = _box("ice_shard", Vector3(0.05, 0.12, 0.05))
			p.amount = 26
			p.lifetime = 0.5
			p.explosiveness = 1.0
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			p.emission_sphere_radius = 0.1
			p.spread = 180.0
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 5.0
			p.gravity = Vector3(0.0, -11.0, 0.0)
			p.angle_max = 360.0
			p.scale_amount_min = 0.7
			p.scale_amount_max = 1.3
		&"mist":   # cold breath over a tile: pale blue puffs, rising slow and growing
			p.amount = 10
			p.lifetime = 0.9
			p.explosiveness = 0.6
			p.emission_box_extents = Vector3(0.35, 0.02, 0.35)
			p.spread = 30.0
			p.initial_velocity_min = 0.3
			p.initial_velocity_max = 0.9
			p.gravity = Vector3(0.0, 0.2, 0.0)
			p.scale_amount_min = 1.6
			p.scale_amount_max = 2.8
			p.mesh = _box("flame_cube", Vector3(0.1, 0.1, 0.1))
			var grow := Curve.new()
			grow.add_point(Vector2(0.0, 0.6))
			grow.add_point(Vector2(1.0, 1.3))
			p.scale_amount_curve = grow
			offsets = PackedFloat32Array([0.0, 1.0])
			colors = [Color(0.6, 0.82, 0.95, 0.8), Color(0.5, 0.75, 0.92, 0.0)]
	var ramp := Gradient.new()
	ramp.offsets = offsets
	ramp.colors = PackedColorArray(colors)
	p.color_ramp = ramp
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.set_meta(&"vmax", p.initial_velocity_max)
	p.set_meta(&"smax", p.scale_amount_max)
	p.finished.connect(_give.bind(kind, p))
	return p

func _box(key: String, size: Vector3) -> Mesh:
	return _mesh(key, func() -> Mesh:
		var m := BoxMesh.new()
		m.size = size
		return m)

## Torrent's water arriving on a tile: the sheet of voxel columns that water ground is (Stage3D.make_water_pool), swelling up out of the
## tile, settling, then sinking back, so a cast reads as water reaching the tile and the ground it leaves is the sheet it settled into.
## `big` for the aim, a lone tile or a spout: a higher swell, with drops thrown off its crest.
const SWELL_RISE := 0.16
const SWELL_SETTLE := 0.22
const SWELL_HOLD := 0.12
const SWELL_SINK := 0.3
## How high a swell heaves, times the sheet's own height (~0.08 of a tile). The old 2.6 / 1.9 peaked near 0.2 of a tile: a ripple
## under the unit, too low to read as water arriving.
const SWELL_BIG := 5.0
const SWELL_SMALL := 3.2

func _water_swell(cell: Vector2i, big: bool) -> void:
	if battle == null or not battle.grid.has_tile(cell):
		return
	var sheet := _take(&"tide", stage.make_water_pool)
	sheet.position = stage.cell_top(cell) + Vector3(0.0, Stage3D.SURFACE_LIFT, 0.0)
	sheet.scale = Vector3(1.0, 0.05, 1.0)
	var t := _tween()
	t.tween_property(sheet, "scale:y", SWELL_BIG if big else SWELL_SMALL, SWELL_RISE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(sheet, "scale:y", 1.0, SWELL_SETTLE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_interval(SWELL_HOLD)
	t.tween_property(sheet, "scale:y", 0.05, SWELL_SINK).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.finished.connect(_give.bind(&"tide", sheet))
	if big:
		_torrent_fx(&"surge", stage.cell_top(cell), false)

## Waterspout's strike: the water sheet drawn in narrow and shot up into a column well over a unit's head, held a beat, then
## collapsing back wide onto the tile.
func _water_column(cell: Vector2i) -> void:
	var sheet := _take(&"tide", stage.make_water_pool)
	sheet.position = stage.cell_top(cell) + Vector3(0.0, Stage3D.SURFACE_LIFT, 0.0)
	sheet.scale = Vector3(0.45, 0.05, 0.45)
	var t := _tween()
	t.tween_property(sheet, "scale", Vector3(0.5, 17.0, 0.5), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_property(sheet, "scale", Vector3(0.42, 15.0, 0.42), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(sheet, "scale", Vector3(1.0, 2.5, 1.0), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(sheet, "scale", Vector3(1.0, 0.05, 1.0), SWELL_SINK).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.finished.connect(func() -> void:
		sheet.scale = Vector3.ONE   # pooled sheets are reused by _water_swell, which sets only scale:y
		_give(&"tide", sheet))

## A blow reaching a point: water splashes, ice shatters. `big` for a crit, a kill or an area's centre.
## The Frostbinder's ice in flight (a bolt, a shard): a pointed crystal flying straight, with a trail of glinting ice. Owner,
## 2026-11-16: the old spike was a thin pale sliver that read as an arrow.
const SHARD_STAGGER := 0.05
var _shard_k := 0

## Each Frostbinder skill's ice, so they do not all fly the same crystal (owner, 2026-11-16: "the ice needs variety,
## especially the shards"): {size, color, spin, time}. `main`: the skill's own bolt, else a shard thrown off the target.
##   Ice Shard: small needles, many directions;  Cross Shatter: long lances;  Saltire Shatter: flat blades, spinning;
##   Splitting Shard: a thick crystal;  the splash shards (Iceshatter, Long Icicle, Sleeper): tumbling chunks;
##   Long Icicle's bolt: a very long icicle;  every other frost bolt: the plain crystal.
func _crystal_look(a: Ability, main: bool) -> Dictionary:
	var look := {"size": Vector3(0.13, 0.13, 0.46), "color": ICE_DEEP, "spin": false, "time": 0.16}
	if a == null:
		return look
	if main and int(a.get("far_tiles") if a.get("far_tiles") != null else 0) > 0:
		look["size"] = Vector3(0.1, 0.1, 0.85)
		return look
	match a.get("shard"):
		&"spray":
			look = {"size": Vector3(0.06, 0.06, 0.3), "color": ICE_MID, "spin": false, "time": 0.12}
		&"cross":
			look = {"size": Vector3(0.09, 0.09, 0.62), "color": ICE_DEEP, "spin": false, "time": 0.18}
		&"saltire":
			look = {"size": Vector3(0.22, 0.04, 0.34), "color": ICE_MID, "spin": true, "time": 0.2}
		&"split":
			look = {"size": Vector3(0.16, 0.16, 0.34), "color": ICE_DEEP, "spin": false, "time": 0.16}
		&"splash":
			if not main:
				look = {"size": Vector3(0.13, 0.13, 0.15), "color": ICE_MID, "spin": true, "time": 0.2}
	if main and a.get("shard") in [&"spray", &"cross", &"saltire", &"split"]:
		look["size"] = look["size"] * 1.35   # the skill's own bolt: the same ice, bigger than its shards
		look["spin"] = false
	return look

func _fly_crystal(from: Vector3, to: Vector3, time: float, look: Dictionary = {}) -> void:
	var p := _take(&"crystal", _make_crystal)
	var body: MeshInstance3D = p.get_child(0)
	var size: Vector3 = look.get("size", Vector3(0.13, 0.13, 0.46))
	body.scale = size
	body.rotation = Vector3(0.0, 0.0, PI * 0.25)
	body.material_override = _glow_material(look.get("color", ICE_DEEP), false)
	if look.get("spin", false):   # blades and chunks turn over as they fly
		_tween().tween_property(body, "rotation:z", PI * 0.25 + TAU * 2.0, time)
	var trail: CPUParticles3D = p.get_child(1)
	trail.restart()
	trail.emitting = true
	if from.distance_squared_to(to) > 0.0001 and absf((to - from).normalized().dot(Vector3.UP)) < 0.99:
		p.look_at_from_position(from, to, Vector3.UP)
	else:
		p.position = from
	var t := _tween()
	t.tween_property(p, "position", to, time)
	await t.finished
	trail.emitting = false
	_give(&"crystal", p)

func _make_crystal() -> Node3D:
	var p := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = _box("ice_unit", Vector3.ONE)   # scaled per skill (_crystal_look)
	body.scale = Vector3(0.13, 0.13, 0.46)
	body.rotation.z = PI * 0.25   # a diamond in section, not a square: it reads as a crystal
	body.material_override = _glow_material(ICE_DEEP, false)   # ICE_MID washed pale at this size
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(body)
	var trail := _trail()
	trail.color_ramp = _fade_ramp(ICE_PALE)
	p.add_child(trail)
	return p

func _torrent_land(pos: Vector3, color: Color, big: bool) -> void:
	if color == FROST_COLOR:
		_torrent_fx(&"shatter", pos, big)
	else:
		_torrent_fx(&"splash", pos, big)

# --- The Frostbinder: one look per skill, as the Tidecaller has (owner, 2026-11-16: "this quality also in the Frostbinder").
# The shard bolts keep their crystals (_crystal_look); every other skill goes through _stage_frost. Held skills hang real ice
# over their tiles while they wait (_hang_ice) and it falls when they release (_torrent_hit).

## Battle.tremor_props kinds drawn as hanging ice, not only a rune.
const ICE_PROP_KINDS: Array[StringName] = [&"spear", &"pendulum", &"hail", &"sleeper"]
const ICE_HANG_Y := 1.35   # how high the hanging spear's icicles and the hail hang over the tile
var _ice_props := {}   # "kind|cell" -> its node
var _ice_hold := 0   # held casts queued: their ice waits to form until the cast shows it
var _frost_casts := {}   # the skill's instance id -> {user, aim}, for later landings (the tether, the pendulum's row)

## The ice a held skill hangs, bobbing a little: Hanging Spear an icicle pointing down over each tile; Pendulum Shard a flat
## blade swaying low over its row; Hanging Hail a clump of hailstones over the enemy; Sleeper Shard a crystal stuck in it.
func _hang_ice(kind: StringName, cell: Vector2i) -> Node3D:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = stage.cell_top(cell)
	var bits: Array = []   # [size, offset, color]
	var y := ICE_HANG_Y
	match kind:
		&"spear":
			bits = [[Vector3(0.11, 0.55, 0.11), Vector3.ZERO, ICE_DEEP]]
		&"pendulum":
			y = 0.9
			bits = [[Vector3(0.62, 0.06, 0.22), Vector3.ZERO, ICE_MID]]
		&"hail":
			y = ICE_HANG_Y + 0.25
			bits = [[Vector3(0.16, 0.16, 0.16), Vector3.ZERO, ICE_MID], [Vector3(0.12, 0.12, 0.12), Vector3(0.18, 0.08, 0.06), ICE_DEEP],
					[Vector3(0.11, 0.11, 0.11), Vector3(-0.14, -0.04, 0.12), ICE_DEEP], [Vector3(0.1, 0.1, 0.1), Vector3(0.02, 0.1, -0.17), ICE_MID]]
		&"sleeper":
			y = 0.62
			bits = [[Vector3(0.08, 0.3, 0.08), Vector3(0.16, 0.0, 0.0), ICE_DEEP]]
	var hang := Node3D.new()
	hang.position = Vector3(0.0, y, 0.0)
	root.add_child(hang)
	for b: Array in bits:
		var mi := MeshInstance3D.new()
		mi.mesh = _box("ice_unit", Vector3.ONE)
		mi.scale = b[0]
		mi.position = b[1]
		mi.rotation = Vector3(0.0, PI * 0.25, 0.4 if kind == &"sleeper" else 0.0)   # a diamond in section; the sleeper stuck in at a slant
		mi.material_override = _glow_material(b[2], false)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hang.add_child(mi)
	hang.scale = Vector3.ONE * 0.2   # it forms: grows in
	var grow := root.create_tween()
	grow.tween_property(hang, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var bob := root.create_tween().set_loops()   # slow, small: it waits, it does not pull the eye (docs/ui/motion_rules.md)
	if kind == &"pendulum":
		bob.tween_property(hang, "rotation:z", 0.18, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		bob.tween_property(hang, "rotation:z", -0.18, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		bob.tween_property(hang, "position:y", y + 0.06, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		bob.tween_property(hang, "position:y", y, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	root.set_meta(&"tweens", [grow, bob])   # _drop_ice stops them before it takes the ice: still running, they moved it after
	_torrent_fx(&"mist", root.position + Vector3(0.0, y - 0.3, 0.0))
	return root

## Ice Shard, Cross Shatter, Saltire Shatter, Splitting Shard, Long Icicle, Iceshatter: a shard flies every way the skill throws one, enemy or not
## (owner, 2026-11-16). The rules send the ones that hit (Battle.tremor_shot); this sends the rest to the end of their way,
## where they break on the ground. Read now, while the target still stands on `cell`.
func _shard_misses(user: Unit, ability: Ability, cell: Vector2i) -> void:
	var dirs: Array = []
	var reach := 0
	match ability.get("shard"):
		&"spray":
			dirs = Battle.DIRS4 + Battle.DIAG4
			reach = int(ability.get("frost_n"))
		&"cross":
			dirs = Battle.DIRS4
		&"saltire":
			dirs = Battle.DIAG4
		&"split":
			dirs = Battle.DIAG4
			reach = 1
		&"splash":   # Long Icicle, Iceshatter: it shatters onto all 8 tiles round the target, enemy or not
			dirs = Battle.DIRS4 + Battle.DIAG4
			reach = 1
		_:
			return
	var k := 0
	for d: Vector2i in dirs:
		var c := cell
		var last := Vector2i(-999, -999)
		var hit := false
		var steps := 0
		while reach <= 0 or steps < reach:
			c += d
			steps += 1
			if not battle._open(c) or steps > 64:
				break
			last = c
			var u := battle.unit_at(c)
			if u != null and u.is_alive() and u.side != user.side:
				hit = true   # the rules' own shot flies this way
				break
		if not hit and last.x != -999:
			_shard_miss(cell, last, ability, k)
			k += 1

func _shard_miss(from: Vector2i, to: Vector2i, ability: Ability, k: int) -> void:
	await impact   # it leaves the target when the main hit lands, with the others
	await _wait(SHARD_STAGGER * k)
	var look := _crystal_look(ability, false)
	await _fly_crystal(stage.cell_top(from) + Vector3(0.0, 0.4, 0.0), stage.cell_top(to) + Vector3(0.0, 0.25, 0.0),
			float(look["time"]) * maxf(1.0, Grid.distance(from, to) / 2.0), look)
	_torrent_fx(&"shatter" if look["spin"] else &"spikes", stage.cell_top(to) + (Vector3(0.0, 0.2, 0.0) if look["spin"] else Vector3.ZERO))

## A held skill's ice falling (Hanging Spear, Hanging Hail): the ice that hung there (still hanging, or just released) shakes
## loose, then drops, speeding up, and breaks on the tile; the number lands with it. Ice made fresh if none hung.
const ICE_TREMBLE := 0.12
const ICE_FALL := 0.2
const ICE_DROP_STAGGER := 0.07
var _ice_falling := {}   # "kind|cell" -> a released prop waiting for its fall

func _drop_ice(kind: StringName, cell: Vector2i, delay: float) -> void:
	var key := "%s|%s" % [kind, cell]
	var root: Node3D = _ice_falling.get(key, _ice_props.get(key))
	_ice_falling.erase(key)
	_ice_props.erase(key)
	var fresh := root == null or not is_instance_valid(root)
	if fresh:
		root = _hang_ice(kind, cell)
	var hang := root.get_child(0) as Node3D
	if fresh:
		hang.scale = Vector3.ONE   # its grow-in tween dies with root below: start it full size
	var top := stage.cell_top(cell)
	var holder := Node3D.new()   # a fresh node to animate, so the bob tweens bound to the old root stop with it
	_fx_root.add_child(holder)
	holder.global_transform = hang.global_transform
	for tw: Tween in root.get_meta(&"tweens", []):   # the bob and grow-in drove `hang` in its old parent's space: after the move they
		if tw != null and tw.is_valid():            # set it there again, under the holder, and it jumped to twice the height
			tw.kill()
	hang.reparent(holder, true)   # it keeps exactly where and how it hung
	root.queue_free()
	if delay > 0.0:
		await _wait(delay)
	var start := holder.position
	var t := _tween()
	for k in 4:   # it shakes loose, in place
		t.tween_property(holder, "position:x", start.x + (0.035 if k % 2 == 0 else -0.035), ICE_TREMBLE / 4.0)
	t.tween_property(holder, "position:x", start.x, ICE_TREMBLE / 8.0)
	var land := Vector3(start.x, top.y + (0.45 if kind == &"pendulum" else 0.15), start.z)
	t.tween_property(holder, "position", land, ICE_FALL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if kind == &"pendulum":   # the blade tips over as it swings down
		t.parallel().tween_property(hang, "rotation:z", 1.3, ICE_FALL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	holder.queue_free()
	_reach(cell)
	_flash_tile(cell, ICE_MID, 0.45, 0.8)
	_torrent_fx(&"shatter", top + Vector3(0.0, 0.2, 0.0), true)
	if kind == &"pendulum":
		_torrent_fx(&"spikes", top, false)
	else:   # the icicle drives into the ground and spikes burst up round it
		_spike_cluster(cell, 3 if kind == &"spear" else 4, 0.75 if kind == &"spear" else 0.5, 0.25)
	_ring(top, ICE_PALE, 0.2, 0.75, 0.3)

## Solid ice, for variety past the particles (owner, 2026-11-16: "make it like a glacial spike"):
##   _ice_spike: a four-sided spike of ice that bursts up out of the ground, stands a beat and sinks back;
##   _spike_cluster: a clump of them leaning out from a point;  _ice_ridge: spikes bursting up tile after tile along a line;
##   _ice_block: a block of ice closing round a unit;  _glacial_spike: a great icicle formed over the caster and hurled.
const SPIKE_RISE := 0.09
const SPIKE_SINK := 0.28

func _make_ice_spike() -> Node3D:
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh("ice_spike_cone", func() -> Mesh:
		var m := CylinderMesh.new()   # a square pyramid: four faces read as cut ice, not a cone
		m.top_radius = 0.0
		m.bottom_radius = 0.5
		m.height = 1.0
		m.radial_segments = 4
		m.rings = 1
		return m)
	mi.position = Vector3(0.0, 0.5, 0.0)   # its base on the node: it grows up out of the ground
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return root

## A spike at `pos`, `height` tall, `width` across its base, leaning by `lean` (radians about x and z), standing `hold` s.
func _ice_spike(pos: Vector3, height: float, width: float, lean := Vector2.ZERO, hold := 0.3, color := ICE_DEEP) -> void:
	var s := _take(&"ice_spike3d", _make_ice_spike)
	(s.get_child(0) as MeshInstance3D).material_override = _glow_material(color, false)
	s.position = pos
	s.rotation = Vector3(lean.x, 0.0 if lean != Vector2.ZERO else randf() * TAU, lean.y)   # a yaw would turn the lean off its way
	s.scale = Vector3(width, 0.01, width)
	var t := _tween()
	t.tween_property(s, "scale", Vector3(width, height, width), SPIKE_RISE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	t.tween_property(s, "scale", Vector3(width * 0.6, 0.01, width * 0.6), SPIKE_SINK).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.finished.connect(_give.bind(&"ice_spike3d", s))

## A clump of `n` spikes round `cell`, the middle one tallest, the rest leaning out. `big` doubles it.
func _spike_cluster(cell: Vector2i, n: int, height: float, hold := 0.3) -> void:
	if not battle.grid.has_tile(cell):
		return
	var top := stage.cell_top(cell)
	_ice_spike(top, height, 0.26, Vector2.ZERO, hold, ICE_DEEP)
	for i in n - 1:
		var a := TAU * float(i) / float(maxi(n - 1, 1)) + randf() * 0.5
		var off := Vector3(cos(a), 0.0, sin(a)) * randf_range(0.18, 0.32)
		var lean := Vector2(off.z, -off.x) * 1.4   # tipped outward, away from the middle
		_ice_spike(top + off, height * randf_range(0.45, 0.75), randf_range(0.14, 0.2), lean, hold, ICE_MID if i % 2 == 0 else ICE_DEEP)
	_torrent_fx(&"mist", top)

## Spikes bursting up along `cells`, in order, `step` s apart. Each a small clump.
func _ice_ridge(cells: Array, height: float, step := 0.045, hold := 0.25) -> void:
	for c: Vector2i in cells:
		if battle.grid.has_tile(c):
			_spike_cluster(c, 3, height, hold)
			_flash_tile(c, ICE_MID, 0.4, 0.6)
		await _wait(step)

## Ice closes round `u`: a clear blue block grows over it, stands `hold` s, then shatters (`shatter`) or melts away.
func _ice_block(u: Unit, hold: float, shatter: bool) -> void:
	if not stage.has_unit(u):
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _box("ice_block", Vector3(0.78, 1.15, 0.78))
	var mat := StandardMaterial3D.new()   # owned: it fades
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(ICE_MID, 0.5)
	mat.next_pass = _outline_material(false)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fx_root.add_child(mi)
	var at := stage.unit_rest(u) + Vector3(0.0, 0.58, 0.0)
	mi.position = at
	mi.rotation.y = randf_range(-0.2, 0.2)
	mi.scale = Vector3(1.2, 0.1, 1.2)
	var top := stage.cell_top(u.cell)
	for k in 4:   # it grows up from spikes at its corners
		var corner := Vector3(0.36 if k % 2 == 0 else -0.36, 0.0, 0.36 if k < 2 else -0.36)
		_ice_spike(top + corner, 0.55, 0.16, Vector2(corner.z, -corner.x) * 0.8, hold, ICE_DEEP)
	var t := _tween()
	t.tween_property(mi, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(hold)
	if shatter:
		await t.finished
		_torrent_fx(&"shatter", at, true)
		_torrent_fx(&"shatter", at + Vector3(0.0, 0.35, 0.0), false)
		_torrent_fx(&"mist", top)
		mi.queue_free()
		return
	t.tween_property(mat, "albedo_color:a", 0.0, 0.3)
	t.tween_property(mi, "scale", Vector3(1.05, 0.2, 1.05), 0.0)
	t.finished.connect(mi.queue_free)

## Long Icicle: a great icicle forms over the caster's head, pointing at the target, then is hurled; where it strikes, a clump
## of big spikes bursts out of the ground and the camera jolts.
func _glacial_spike(user: Unit, to: Vector3, cell: Vector2i) -> void:
	var over := stage.unit_chest(user) + Vector3(0.0, 0.95, 0.0)
	var p := _take(&"crystal", _make_crystal)
	var body: MeshInstance3D = p.get_child(0)
	body.material_override = _glow_material(ICE_DEEP, false)
	body.rotation = Vector3(0.0, 0.0, PI * 0.25)
	body.scale = Vector3(0.05, 0.05, 0.2)
	if over.distance_squared_to(to) > 0.0001 and absf((to - over).normalized().dot(Vector3.UP)) < 0.99:
		p.look_at_from_position(over, to, Vector3.UP)
	else:
		p.position = over
	_ring(over - Vector3(0.0, 0.1, 0.0), ICE_PALE, 0.7, 0.15, 0.3)
	_torrent_fx(&"mist", over - Vector3(0.0, 0.3, 0.0))
	var grow := _tween()   # it forms: frost gathering into a long spike
	grow.tween_property(body, "scale", Vector3(0.26, 0.26, 1.35), 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await grow.finished
	var trail: CPUParticles3D = p.get_child(1)
	trail.restart()
	trail.emitting = true
	var t := _tween()
	t.tween_property(p, "position", to, clampf(over.distance_to(to) * 0.028, 0.14, 0.26)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	trail.emitting = false
	_give(&"crystal", p)
	_spike_cluster(cell, 6, 1.15, 0.4)
	_ring(stage.cell_top(cell), ICE_MID, 0.3, 1.5, 0.4)
	_torrent_fx(&"shatter", to, true)
	_frost_quake(0.8)

func _frost_quake(strength: float) -> void:
	if shake_enabled:
		stage.camera_shake(SHAKE_BURST * strength, 0.2)

## The windup every Frostbinder cast shares, kept short: the rune circle, the pose, cold drawn in round the caster's feet.
func _frost_windup(user: Unit, origin: Vector3, time: float) -> MeshInstance3D:
	var circle := _magic_circle(origin, ICE_MID, time + 0.2)
	_cast_pose(user, ICE_MID)
	_ring(origin, ICE_PALE, 0.8, 0.2, time)
	_torrent_fx(&"mist", origin)
	return circle

## Every Frostbinder skill but the shard bolts:
##   Flash Freeze: a crystal flies, and the target's tile freezes at once round it, spikes bursting out in a ring;
##   Freeze Solid: no throw: ice closes in from four sides and locks round the target;
##   Brittle: a thin crystal, and the target cracks: little shards spray off it;
##   Hanging Spear, Pendulum Shard, Hanging Hail: cold gathers over the tiles and the ice forms there (_hang_ice);
##   Sleeper Shard: a crystal flies into the enemy and stays stuck in it;
##   Winter Heart: frost blooms out of the tile;  Ice Stream: frost runs out along its line from you;
##   Numbing Tether: a line of cold to the enemy that grips it;  Shard Burst: the cold gathers into its shards first;
##   Spread the Frost: the chill bursts off the enemy onto the Wet ones beside it;
##   Encase, Frost Shell: ice grows up round the ally and closes over it.
func _stage_frost(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, results: Array, aim: Vector3) -> void:
	var circle := _frost_windup(user, origin, SPELL_WINDUP * 0.8)
	var kind: Variant = ability.get("frost_kind")
	var top := stage.cell_top(cell) if battle.grid.has_tile(cell) else aim
	var chest := stage.unit_chest(user)
	if kind in [&"spear", &"pendulum", &"hail"]:   # cold gathers where the ice will hang
		var o: Dictionary = battle.held_of(user, ability)
		for c: Vector2i in (battle._frost_object_cells(o) if not o.is_empty() else [cell]):
			_flash_tile(c, ICE_MID, SPELL_WINDUP + 0.4, 0.35)
			_torrent_fx(&"mist", stage.cell_top(c) + Vector3(0.0, 0.9, 0.0))
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	match kind:
		&"spear", &"pendulum", &"hail", &"sleeper":
			if kind == &"sleeper":
				await _fly_crystal(chest, aim, 0.16, {"size": Vector3(0.08, 0.08, 0.34), "color": ICE_DEEP})
				_torrent_fx(&"shatter", aim, false)
				_ring(top, ICE_MID, 0.2, 0.6, 0.25)
			_ice_hold = maxi(_ice_hold - 1, 0)
			_tremor_shown = []   # the ice forms now
			show_tremor(battle.tremor_props())
			impact.emit()
			await _wait(0.3)
		&"heart":   # a heart of ice bursts up out of the tile
			_spike_cluster(cell, 5, 0.9, 0.4)
			_ring(top, ICE_MID, 0.2, 0.9, 0.4)
			_ring(top, ICE_PALE, 0.1, 0.6, 0.3)
			impact.emit()
			await _wait(0.2)
		&"stream":   # frost runs out from you along the line, tile by tile
			impact.emit()   # a ridge of ice runs out from you, spikes bursting up tile after tile
			await _ice_ridge(battle._stream_line(user.cell, battle._axis_dir(user.cell, cell)), 0.7, 0.04)
			await _wait(0.1)
		&"tether":
			await _fly_crystal(chest, aim, 0.18, {"size": Vector3(0.07, 0.07, 0.42), "color": ICE_DEEP})
			_torrent_fx(&"mist", top)
			_ring(top, ICE_MID, 0.75, 0.2, 0.3)
			_ring(aim, ICE_PALE, 0.55, 0.15, 0.25)
			impact.emit()
			await _wait(0.2)
		&"burst":   # the cold draws in onto the target, then its shards go off (_torrent_hit)
			_ring(top, ICE_MID, 1.4, 0.25, 0.25)
			_ring(aim, ICE_PALE, 1.0, 0.15, 0.22)
			await _wait(0.2)
			impact.emit()
			await _wait(0.1)
		&"spread":   # the chill bursts off the enemy onto its Wet neighbours
			_torrent_fx(&"shatter", aim, true)
			_ring(top, ICE_MID, 0.2, 1.6, 0.4)
			for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				var v := battle.unit_at(cell + d)
				if v != null and v.side != user.side and stage.has_unit(v):
					_fly_crystal(aim, stage.unit_chest(v), 0.14, {"size": Vector3(0.06, 0.06, 0.26), "color": ICE_MID})
					_torrent_fx(&"mist", stage.cell_top(v.cell))
			impact.emit()
			await _wait(0.25)
		_:
			if ability.get("heals") == true:
				await _stage_frost_boon(user, cell, results)
			else:
				await _stage_frost_attack(user, cell, ability, chest, aim)
			impact.emit()

## Encase, Frost Shell: on each ally, ice spikes up round its feet, rings close over it, and it frosts over.
func _stage_frost_boon(user: Unit, cell: Vector2i, results: Array) -> void:
	var allies: Array = []
	for r: Dictionary in results:
		allies.append(r["unit"])
	if allies.is_empty() and battle.unit_at(cell) != null:
		allies.append(battle.unit_at(cell))
	for u: Unit in allies:
		if not stage.has_unit(u):
			continue
		var top := stage.cell_top(u.cell)
		var chest := stage.unit_chest(u)
		_ice_block(u, 0.7, false)   # the ice closes over it and stays a moment, clear, then thaws to the shell it keeps
		_ring(top, ICE_DEEP, 0.75, 0.3, 0.3)
		_ring(chest + Vector3(0.0, 0.35, 0.0), ICE_PALE, 0.45, 0.15, 0.26)
		_torrent_fx(&"mist", top)
		await _wait(0.08)
	await _wait(0.2)

## Flash Freeze, Freeze Solid, Brittle (and any plain frost attack): see _stage_frost. The hit itself lands after (the impacts:
## a shatter at the chest and a breath of cold).
func _stage_frost_attack(user: Unit, cell: Vector2i, ability: Ability, chest: Vector3, aim: Vector3) -> void:
	var top := stage.cell_top(cell) if battle.grid.has_tile(cell) else aim
	var gap := chest.distance_to(aim)
	if int(ability.get("consumes_wet_steps") if ability.get("consumes_wet_steps") != null else 0) > 0:   # Flash Freeze
		await _fly_crystal(chest, aim, clampf(gap * 0.03, 0.12, 0.24), {"size": Vector3(0.14, 0.14, 0.5), "color": ICE_DEEP})
		for i in 8:   # a nova: a ring of spikes bursts up round the tile, leaning out
			var a := TAU * float(i) / 8.0
			var off := Vector3(cos(a), 0.0, sin(a)) * 0.42
			_ice_spike(top + off, 0.62, 0.17, Vector2(off.z, -off.x) * 1.3, 0.25, ICE_MID if i % 2 == 0 else ICE_DEEP)
		_torrent_fx(&"mist", top)
		_ring(top, ICE_MID, 0.25, 1.15, 0.3)
		_ring(top, ICE_PALE, 0.15, 0.8, 0.22)
		_frost_quake(0.4)
		return
	var table: Array = ability.get("stack_table") if ability.get("stack_table") != null else []
	var freezes := table.any(func(row: Array) -> bool: return String(row[1]).begins_with("frozen") or String(row[1]).begins_with("chilled"))
	if freezes:   # Freeze Solid: ice closes in on it from four sides and locks
		for d: Vector3 in [Vector3(0.8, 0.0, 0.0), Vector3(-0.8, 0.0, 0.0), Vector3(0.0, 0.0, 0.8), Vector3(0.0, 0.0, -0.8)]:
			_fly_crystal(aim + d + Vector3(0.0, 0.25, 0.0), aim, 0.16, {"size": Vector3(0.12, 0.12, 0.42), "color": ICE_DEEP})
		_ring(top, ICE_MID, 0.9, 0.25, 0.18)
		await _wait(0.16)
		var v := battle.unit_at(cell)
		if v != null:
			_ice_block(v, 0.55, true)   # frozen solid: a block of ice locks round it, then cracks apart
		_ring(aim, ICE_PALE, 0.55, 0.2, 0.2)
		_frost_quake(0.3)
		return
	# Brittle and the rest: a thin, quick crystal; the target cracks, little shards spraying off it
	await _fly_crystal(chest, aim, clampf(gap * 0.03, 0.12, 0.24), {"size": Vector3(0.07, 0.07, 0.4), "color": ICE_MID})
	_torrent_fx(&"shatter", aim, false)
	for k in 3:
		_ring(aim + Vector3(0.0, -0.15 + 0.15 * k, 0.0), ICE_DEEP, 0.15, 0.45 + 0.1 * k, 0.2)

## A Tidecaller or Frostbinder cast whose hits land later (a channel, a tick sequence, a held skill) or rise from the caster's
## water (Water Tentacle): the rune circle, the tiles it covers lit, water or cold gathering at the hand, then it rises off those
## tiles, the aim first.
# --- The Tidecaller: one look per skill (owner, 2026-11-16: "the timing is bad", Grasping Tide showed nothing, "too samey",
# skills not looking like their description). Every skill goes through _stage_tide. The cast is short: the rune circle, the
# pose and water drawn in round the caster's feet; then the skill's own water, shaped like its description; the numbers land
# when that water reaches their tile (_mark_coming / _reach), not before the cast is shown.

## The cast under way per skill: {user, aim, from}, so later landings (a whirlpool's turn, a wave's rows) know where it was aimed.
var _tide_casts := {}

## Battle.action_executed, before the queue plays it: what the rules are about to move or hurt at once, read while it is still
## where it was (the enemy Grasping Tide pulls, the enemies Wave Crest pushes), and the tiles Stream Beam and Splash hurt now
## (Battle.ground_hurt), whose numbers then wait for the water.
func _note_tide_cast(ev: Dictionary) -> void:
	var user: Unit = ev["user"]
	var a: Ability = ev["ability"]
	var cell: Vector2i = ev["cell"]
	_tide_casts[a.get_instance_id()] = {"user": user, "aim": cell, "from": user.cell}
	match a.get("wind"):
		&"grasp":
			ev["grasped"] = battle.unit_at(cell)
		&"crest":   # the same units, in the same order, as Battle's Wave Crest
			var water: Array = battle.own_water(user)
			var pairs: Array = []
			for u: Unit in battle.units:
				if not u.is_alive() or u.side == user.side or water.has(u.cell):
					continue
				for c: Vector2i in water:
					if Grid.distance(c, u.cell) == 1:
						pairs.append([u, c])
						break
			ev["crested"] = pairs
	if a.get("tremor_kind") in [&"stream_beam", &"splash"]:
		var cells: Array = battle.aim_cells(user, a, cell)
		_mark_coming(cells)
		ev["water_cells"] = cells

func _stage_tide(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, results: Array, aim: Vector3, ev: Dictionary) -> void:
	match ability.get("wind"):
		&"grasp":
			await _stage_grasp(user, origin, cell, ev.get("grasped"))
			return
		&"crest":
			await _stage_crest(user, origin, ev.get("crested", []))
			return
	if int(ability.get("tentacle") if ability.get("tentacle") != null else 0) > 0:
		await _stage_tentacle(user, origin, cell, ability, results)
		return
	match ability.get("tremor_kind"):
		&"stream_beam":
			await _stage_stream_beam(user, origin, ev.get("water_cells", []))
			return
		&"splash":
			await _stage_splash(user, origin, cell, ev.get("water_cells", []))
			return
		&"whirlpool", &"waterspout", &"tsunami", &"wave_collision":
			await _stage_tide_sequence(user, origin, cell, ability)
			return
	if int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) > 0:
		await _stage_tide_channel(user, origin, cell, ability)
		return
	if ability.get("heals") == true:
		await _stage_water_boon(user, origin, results, ability)
		return
	await _stage_water_lash(user, origin, cell, ability, aim)

## The windup every Tidecaller cast shares, kept short: the rune circle, the pose, water drawn in round the caster's feet.
func _tide_windup(user: Unit, origin: Vector3, time: float) -> MeshInstance3D:
	var circle := _magic_circle(origin, WATER_COLOR, time + 0.2)
	_cast_pose(user, WATER_COLOR)
	_ring(origin, WATER_FOAM, 0.75, 0.2, time)
	_ring(origin, WATER_COLOR, 0.95, 0.3, time * 0.8)
	return circle

## A ball of water, deep blue, shedding drops, at `at`. `size` scales it (1.0 = a bolt's orb).
func _water_ball(at: Vector3, size: float) -> Node3D:
	var p := _take(&"orb", _make_projectile.bind(false))
	p.transform = Transform3D(Basis.IDENTITY, at)
	var body := p.get_child(0) as MeshInstance3D
	body.scale = Vector3.ONE * size
	body.material_override = _glow_material(WATER_DEEP, false)
	var drops: CPUParticles3D = p.get_child(1)
	drops.color_ramp = _fade_ramp(WATER_FOAM)
	drops.restart()
	drops.emitting = true
	return p

func _drop_ball(p: Node3D) -> void:
	(p.get_child(1) as CPUParticles3D).emitting = false
	(p.get_child(0) as MeshInstance3D).scale = Vector3.ONE
	_give(&"orb", p)

## A ball of water thrown from `from` to `to` on an arc `arc` high, in `time`.
func _lob_ball(from: Vector3, to: Vector3, size: float, arc: float, time: float) -> void:
	var p := _water_ball(from, size)
	var t := _tween()
	t.tween_method(func(v: float) -> void: p.position = from.lerp(to, v) + Vector3.UP * sin(PI * v) * arc, 0.0, 1.0, time)
	await t.finished
	_drop_ball(p)

## Water reaching an enemy of `user` on `c` that the rules already hurt (Stream Beam, Splash): it splashes on it and it flinches.
func _tide_hit_unit(user: Unit, c: Vector2i, big: bool) -> void:
	var u := battle.unit_at(c)
	if u == null or u.side == user.side or not stage.has_unit(u):
		return
	_torrent_land(stage.unit_chest(u), WATER_COLOR, big)
	_flash_unit(u, big)
	_squash(u, SQUASH_HIT, 0.04, 0.24)

## Stream Beam: a jet of water runs from the caster's hand along the line, low over the ground, each tile heaving as it passes
## and each enemy splashed the moment it is reached.
const BEAM_TILE_TIME := 0.055

func _stage_stream_beam(user: Unit, origin: Vector3, cells: Array) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.8)
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	impact.emit()
	cells = cells.filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
	if cells.is_empty():
		return
	var from := stage.unit_chest(user)
	var jet := _water_ball(from, 1.0)
	var body := jet.get_child(0) as MeshInstance3D
	body.scale = Vector3(0.8, 0.8, 1.9)   # stretched along the way it runs: a jet's head, not a ball
	var first := stage.cell_top(cells[0]) + Vector3(0.0, 0.32, 0.0)
	if absf((first - from).normalized().dot(Vector3.UP)) < 0.99:
		jet.look_at_from_position(from, first, Vector3.UP)
	var fwd := (stage.cell_top(cells[cells.size() - 1]) - stage.cell_top(cells[0]))
	fwd = Vector3(fwd.x, 0.0, fwd.z).normalized() if fwd.length() > 0.01 else Vector3.ZERO
	var t := _tween()
	t.tween_property(jet, "position", first, BEAM_TILE_TIME * 1.5)
	await t.finished
	for c: Vector2i in cells:
		var top := stage.cell_top(c)
		t = _tween()
		t.tween_property(jet, "position", top + Vector3(0.0, 0.32, 0.0), BEAM_TILE_TIME)
		await t.finished
		_reach(c)
		_flash_tile(c, WATER_COLOR, 0.4, 0.7)
		_water_swell(c, false)
		_torrent_fx(&"surge", top + fwd * 0.2 + Vector3(0.0, 0.15, 0.0), false)
		_tide_hit_unit(user, c, false)
	_drop_ball(jet)
	_torrent_fx(&"splash", stage.cell_top(cells[cells.size() - 1]) + fwd * 0.3 + Vector3(0.0, 0.35, 0.0), true)
	await _wait(0.12)

## Splash: a ball of water lobbed onto the tile bursts in a cup round it, open toward the caster: the five tiles heave at once,
## the one in front stays dry.
func _stage_splash(user: Unit, origin: Vector3, cell: Vector2i, cells: Array) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.8)
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	var from := stage.unit_chest(user)
	var to := stage.cell_top(cell) + Vector3(0.0, 0.35, 0.0)
	var gap := from.distance_to(to)
	await _lob_ball(from, to, 1.35, 0.8 + gap * 0.1, clampf(0.2 + gap * 0.04, 0.26, 0.45))
	impact.emit()
	var top := stage.cell_top(cell)
	_ring(top, WATER_COLOR, 0.3, 1.6, 0.45)
	_ring(top, WATER_FOAM, 0.2, 1.1, 0.32)
	for c: Vector2i in cells:
		if not battle.grid.has_tile(c):
			continue
		_reach(c)
		_flash_tile(c, WATER_COLOR, 0.5, 0.8)
		_water_swell(c, true)
		_torrent_fx(&"splash", stage.cell_top(c) + Vector3(0.0, 0.3, 0.0), c == cell)
		_tide_hit_unit(user, c, c == cell)
	if shake_enabled:
		stage.camera_shake(SHAKE_BURST * 0.6, 0.2)
	await _wait(0.2)

## Whirlpool, Waterspout, Tsunami, Wave Collision: their water comes on later ticks (_torrent_hit). The cast draws on the pool a
## Bound skill uses (it heaves), lights its tiles faintly, and Whirlpool's water starts to turn round the aim.
func _stage_tide_sequence(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP)
	var origins: Array = battle.aim_origins(user, ability, cell)
	if not origins.is_empty():
		_water_swell(origins[0], true)
		_torrent_fx(&"geyser", stage.cell_top(origins[0]), false)
	for c: Vector2i in battle.aim_cells(user, ability, cell):
		_flash_tile(c, WATER_COLOR, SPELL_WINDUP + 0.5, 0.28)
	if ability.get("tremor_kind") == &"whirlpool" and battle.grid.has_tile(cell):
		var top := stage.cell_top(cell)
		_ring(top, WATER_COLOR, 1.6, 0.5, SPELL_WINDUP + 0.1)
		_ring(top, WATER_FOAM, 1.3, 0.35, SPELL_WINDUP)
	await _wait(SPELL_WINDUP)
	_fade_out_free(circle, 0.15, &"circle")
	impact.emit()
	await _wait(0.15)

## Tide Pool, Spring, Moat: the water is sent out of the caster's hand onto its tiles (a ball lobbed onto the aim; Spring wells
## up round the caster itself), then it floods out over them, from where it landed.
func _stage_tide_channel(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability) -> void:
	var cells: Array[Vector2i] = battle.aim_cells(user, ability, cell)
	if cells.is_empty():
		cells = [cell]
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.8)
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	var from_tile := user.cell
	if ability.get("channel_shape") != &"spring":
		from_tile = cell
		var from := stage.unit_chest(user)
		var to := stage.cell_top(cell) + Vector3(0.0, 0.25, 0.0)
		var gap := from.distance_to(to)
		await _lob_ball(from, to, 1.1, 0.7 + gap * 0.1, clampf(0.2 + gap * 0.04, 0.24, 0.42))
		_torrent_fx(&"splash", to, true)
	else:
		_torrent_fx(&"geyser", stage.cell_top(user.cell), false)
	impact.emit()
	var rings := {}
	for c: Vector2i in cells:
		if not battle.grid.has_tile(c):
			continue
		var d := Grid.distance(from_tile, c)
		if not rings.has(d):
			rings[d] = []
		(rings[d] as Array).append(c)
	var steps: Array = rings.keys()
	steps.sort()
	for d: int in steps:
		for c: Vector2i in rings[d]:
			_flash_tile(c, WATER_COLOR, 0.45, 0.6)
			_water_swell(c, d == steps[0])
			_torrent_fx(&"surge", stage.cell_top(c) + Vector3(0.0, 0.1, 0.0), false)
		await _wait(0.08)
	await _wait(0.15)

## Water Tentacle: an arm of water rears up out of the pool tile and lashes down the line it was aimed along, tile after tile;
## the hits land as it reaches them (the impacts after this).
func _stage_tentacle(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, results: Array) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.8)
	var dir: Vector2i = battle._aim_dir
	if absi(dir.x) + absi(dir.y) != 1 and not results.is_empty():
		var v: Unit = results[0]["unit"]
		dir = Vector2i(signi(Grid.offset(v.cell, cell).x), 0) if absi(Grid.offset(v.cell, cell).x) >= absi(v.cell.y - cell.y) else Vector2i(0, signi(v.cell.y - cell.y))
	if battle.grid.has_tile(cell):   # the arm gathers: the pool heaves and spouts
		_water_swell(cell, true)
		_torrent_fx(&"geyser", stage.cell_top(cell), true)
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	if dir == Vector2i.ZERO:
		return
	var reach := int(ability.get("tentacle"))
	var head := stage.cell_top(cell) + Vector3(0.0, 1.1, 0.0)   # reared up over the pool
	var arm := _water_ball(head, 1.2)
	for k in range(1, reach + 1):
		var c: Vector2i = cell + dir * k
		if not battle.grid.has_tile(c):
			break
		var top := stage.cell_top(c)
		var t := _tween()
		var from := arm.position
		var to := top + Vector3(0.0, 0.3, 0.0)
		t.tween_method(func(v: float) -> void: arm.position = from.lerp(to, v) + Vector3.UP * sin(PI * v) * 0.35, 0.0, 1.0, 0.07)
		await t.finished
		_flash_tile(c, WATER_COLOR, 0.4, 0.75)
		_water_swell(c, true)
		_torrent_fx(&"splash", top + Vector3(0.0, 0.25, 0.0), false)
	_drop_ball(arm)

## Grasping Tide: water reaches out of the pool toward the enemy, closes round it, and drags it in (the pull plays on impact,
## BattleView._release_steps); it lands in the pool with a splash.
func _stage_grasp(user: Unit, origin: Vector3, aim_cell: Vector2i, target: Variant) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.8)
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	var u := target as Unit
	if u == null or not stage.has_unit(u):
		impact.emit()
		return
	var pool: Vector2i = u.cell   # the rules already moved it into the water
	var path: Array = SpellGeo.line(pool, aim_cell) if pool != aim_cell else []
	if battle.grid.has_tile(pool):
		_water_swell(pool, true)
	for c: Vector2i in path:   # the water runs out from the pool to it
		if c == pool or not battle.grid.has_tile(c):
			continue
		_water_swell(c, false)
		_torrent_fx(&"surge", stage.cell_top(c) + Vector3(0.0, 0.1, 0.0), false)
		await _wait(0.06)
	var at := stage.holder_of(u).global_position
	_torrent_fx(&"geyser", at, false)
	_ring(at, WATER_COLOR, 0.8, 0.22, 0.25)   # it closes round the enemy
	_ring(at + Vector3(0.0, 0.35, 0.0), WATER_FOAM, 0.65, 0.18, 0.22)
	_flash_unit(u, false)
	_squash(u, SQUASH_HIT, 0.05, 0.2)
	await _wait(0.22)
	impact.emit()   # dragged in
	await _wait(PUSH_SLIDE)
	if battle.grid.has_tile(pool):
		_water_swell(pool, true)
		_torrent_fx(&"splash", stage.cell_top(pool) + Vector3(0.0, 0.3, 0.0), true)
		_ring(stage.cell_top(pool), WATER_FOAM, 0.2, 0.8, 0.3)

## Wave Crest: the caster's water heaves, and a crest rears up on each water tile beside an enemy and throws it off (the push
## plays on impact).
func _stage_crest(user: Unit, origin: Vector3, pairs: Array) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.8)
	var water: Array = battle.own_water(user)
	for c: Vector2i in water:
		_ring(stage.cell_top(c), WATER_COLOR, 0.15, 0.55, SPELL_WINDUP)
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	for c: Vector2i in water:
		_water_swell(c, false)
	for pair: Array in pairs:
		var u: Unit = pair[0]
		var w: Vector2i = pair[1]
		if not battle.grid.has_tile(w):
			continue
		var top := stage.cell_top(w)
		var at := stage.holder_of(u).global_position if stage.has_unit(u) else top
		var push := Vector3(at.x - top.x, 0.0, at.z - top.z).normalized()
		_water_swell(w, true)
		_torrent_fx(&"surge", top + push * 0.35 + Vector3(0.0, 0.3, 0.0), true)   # the crest breaks toward the enemy
		_torrent_fx(&"splash", at + Vector3(0.0, 0.45, 0.0), false)
		if stage.has_unit(u):
			_flash_unit(u, false)
	if not pairs.is_empty():
		await _wait(0.12)
	impact.emit()   # thrown back
	await _wait(0.2)

## A Tidecaller attack on one enemy, each in its own water:
##   Brine Spit: a quick spit of brine, small and low, out of the pool it is bound to;
##   Undertow Hold: no throw: the water under the enemy rises and grips it;
##   Saturate: a ball lobbed high over the enemy bursts and drenches it from above;
##   the rest (Frost Dart): a ball of water from the pool or the hand, onto the enemy.
func _stage_water_lash(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, aim: Vector3) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.7)
	var from := stage.unit_chest(user)
	var origins: Array = battle.aim_origins(user, ability, cell) if battle != null else []
	var undertow: bool = ability.get("needs_in_water") == true
	if undertow:   # the enemy's own tile: the water under it stirs
		_ring(stage.cell_top(cell), WATER_COLOR, 0.15, 0.6, SPELL_WINDUP * 0.7)
	elif not origins.is_empty():   # Bound: it comes out of the water, not the hand
		var pool: Vector2i = origins[0]
		_water_swell(pool, true)
		_torrent_fx(&"geyser", stage.cell_top(pool), false)
		from = stage.cell_top(pool) + Vector3(0.0, 0.45, 0.0)
	await _wait(SPELL_WINDUP * 0.7)
	_fade_out_free(circle, 0.15, &"circle")
	var gap := from.distance_to(aim)
	if undertow:   # it rises and closes: two rings tightening round the enemy, a spout under it
		var top := stage.cell_top(cell)
		_water_swell(cell, true)
		_torrent_fx(&"geyser", top, true)
		_ring(top, WATER_COLOR, 0.85, 0.2, 0.22)
		_ring(top + Vector3(0.0, 0.4, 0.0), WATER_DEEP, 0.7, 0.18, 0.2)
		await _wait(0.16)
		return
	if not (ability.get("stack_table") as Array if ability.get("stack_table") != null else []).is_empty() and origins.is_empty():   # Saturate: a cloudburst over the enemy
		var over := aim + Vector3(0.0, 1.1, 0.0)
		await _lob_ball(from, over, 1.4, 0.4 + gap * 0.06, clampf(gap * 0.06, 0.24, 0.42))
		_torrent_fx(&"splash", over, true)
		_torrent_fx(&"surge", over - Vector3(0.0, 0.2, 0.0), true)
		await _wait(0.12)
		_torrent_fx(&"splash", aim, false)
		if battle.grid.has_tile(cell):
			_water_swell(cell, true)
		return
	if int(ability.get("adds_shred") if ability.get("adds_shred") != null else 0) > 0:   # Brine Spit: small, quick, nearly flat
		await _lob_ball(from, aim, 0.75, 0.15 + gap * 0.03, clampf(gap * 0.04, 0.14, 0.26))
		_torrent_fx(&"splash", aim, false)
		return
	await _lob_ball(from, aim, 1.25, 0.5 + gap * 0.08, clampf(gap * 0.06, 0.22, 0.42))
	_torrent_fx(&"splash", aim, true)
	if battle != null and battle.grid.has_tile(cell):
		_water_swell(cell, false)

## A Tidecaller boon on allies in its water: no projectile; the water round each ally does it, each in its own way:
##   Wellspout: a spout under each ally;  Hardwater: the water hardens round it, rings closing in;
##   Phantom Tide: a grey mist rises off it;  Rinse: water poured over it from above;
##   Tidal Focus: a ripple rising up it;  Shell Rise, Siphon and the rest: a swell and a ripple.
func _stage_water_boon(user: Unit, origin: Vector3, results: Array, ability: Ability) -> void:
	var circle := _tide_windup(user, origin, SPELL_WINDUP * 0.8)
	await _wait(SPELL_WINDUP * 0.8)
	_fade_out_free(circle, 0.15, &"circle")
	var id: Variant = ability.get("apply_status")
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if not stage.has_unit(u):
			continue
		var top := stage.cell_top(u.cell)
		var chest := stage.unit_chest(u)
		_water_swell(u.cell, true)
		if ability.get("water_allies") == true:
			_torrent_fx(&"geyser", top, true)
			_ring(top, WATER_FOAM, 0.2, 0.75, 0.35)
		elif id == &"hardwater":
			_ring(top, WATER_DEEP, 0.75, 0.32, 0.3)
			_ring(chest, WATER_COLOR, 0.65, 0.3, 0.26)
		elif id == &"phantom":
			_torrent_fx(&"mist", top)
			_ring(top, Color(0.42, 0.48, 0.62), 0.2, 0.7, 0.4)
		elif int(ability.get("rinse") if ability.get("rinse") != null else 0) > 0:
			_torrent_fx(&"splash", chest + Vector3(0.0, 0.55, 0.0), true)
			_torrent_fx(&"surge", top + Vector3(0.0, 0.2, 0.0), false)
		elif id == &"tidal_focus":
			_ring(top, WATER_COLOR, 0.25, 0.6, 0.3)
			_ring(chest, WATER_FOAM, 0.2, 0.5, 0.3)
			_ring(chest + Vector3(0.0, 0.4, 0.0), WATER_FOAM, 0.15, 0.4, 0.3)
		else:
			_ring(top, WATER_FOAM, 0.15, 0.55, 0.35)
			_torrent_fx(&"surge", top + Vector3(0.0, 0.2, 0.0), false)
		await _wait(0.08)
	await _wait(0.15)

func _stage_torrent_cast(user: Unit, origin: Vector3, cell: Vector2i, ability: Ability, color: Color) -> void:
	var icy := color == FROST_COLOR
	var tint := ICE_MID if icy else color
	var cells: Array[Vector2i] = battle.aim_cells(user, ability, cell) if battle != null else []
	if cells.is_empty():
		cells = _area_cells(cell, ability.area_radius)
	var telegraph: Array[MeshInstance3D] = []   # no Tremor tile telegraph: the tiles already show where it lands
	var circle := _magic_circle(origin, tint, SPELL_WINDUP + 0.3)
	_cast_pose(user, tint)
	_torrent_fx(&"mist" if icy else &"splash", origin + Vector3(0.0, 0.4, 0.0))
	await _wait(SPELL_WINDUP)
	_fade_out_free(circle, 0.15, &"circle")
	impact.emit()   # it rises: what the cast moved moves now
	var rings := {}
	for c: Vector2i in cells:
		if battle == null or not battle.grid.has_tile(c):
			continue
		var d := Grid.distance(cell, c)
		if not rings.has(d):
			rings[d] = []
		(rings[d] as Array).append(c)
	var steps: Array = rings.keys()
	steps.sort()
	for d: int in steps:
		for c: Vector2i in rings[d]:
			_flash_tile(c, tint, 0.45, 0.7)
			if icy:
				_torrent_fx(&"spikes", stage.cell_top(c), c == cell)
			else:
				_water_swell(c, c == cell)
		if steps.size() > 1:
			await _wait(TIDE_STEP)
	if battle != null and battle.grid.has_tile(cell) and icy:   # cold breathes off the aim; water needs no Tremor shockwave ring
		_torrent_fx(&"mist", stage.cell_top(cell))
	for q in telegraph:
		_fade_out_free(q, 0.3, &"quad")
	await _wait(0.2)

## Tidecaller and Frostbinder landings that come later (Battle.tremor_landed): the tiles flash and water swells over them or ice thrusts off
## each, nearest the middle first. A lone tile is a spout (Waterspout) or a spike cluster; many tiles also get a ripple over the
## middle, or a puff of cold.
func _torrent_hit(cells: Array, color: Color, ability: Ability) -> void:
	cells = cells.filter(func(c: Vector2i) -> bool: return battle.grid.has_tile(c))
	if cells.is_empty():
		return
	var icy := color == FROST_COLOR
	var tint := ICE_MID if icy else color
	var sum := Vector2.ZERO
	for c: Vector2i in cells:
		sum += Vector2(c)
	var mid := sum / cells.size()
	var centre := Vector2i(roundi(mid.x), roundi(mid.y))
	var spout: bool = ability != null and ability.get("tremor_kind") == &"waterspout"
	var kind: Variant = ability.get("frost_kind") if icy and ability != null else (ability.get("tremor_kind") if ability != null else null)
	match kind:   # the attacks that are a shape moving, not a hit spreading from the middle (owner, 2026-11-16)
		&"tsunami", &"wave_collision":
			await _wave_crest(cells, color, ability)
			return
		&"spear":   # the hanging icicles themselves shake, then drop one after another down the line and break out of the ground
			for i in cells.size():
				_drop_ice(&"spear", cells[i], ICE_DROP_STAGGER * i)
			await _wait(ICE_DROP_STAGGER * (cells.size() - 1) + ICE_TREMBLE + ICE_FALL)
			_frost_quake(0.5)
			return
		&"pendulum":   # the blade swings across its row, low, and each tile it passes breaks into spikes
			var row: Array = cells.duplicate()
			var cast: Dictionary = _frost_casts.get(ability.get_instance_id(), {})
			if cast.has("user") and row.size() > 1:   # across the caster's line, end to end
				var u: Unit = cast["user"]
				var fwd := Vector2(Vector2i(cast["aim"]) - u.cell)
				var across := Vector2(-fwd.y, fwd.x)
				row.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).dot(across) < Vector2(b).dot(across))
			for i in row.size():   # each hanging blade swings down where it hangs, end to end along the row
				_drop_ice(&"pendulum", row[i], ICE_DROP_STAGGER * i)
			await _wait(ICE_DROP_STAGGER * (row.size() - 1) + ICE_TREMBLE + ICE_FALL)
			return
		&"tether":   # the tether bites: a sliver of ice runs from the caster to the enemy and breaks in it
			var cast: Dictionary = _frost_casts.get(ability.get_instance_id(), {})
			var c0: Vector2i = cells[0]
			var to := stage.cell_top(c0) + Vector3(0.0, 0.5, 0.0)
			if cast.has("user") and stage.has_unit(cast["user"]):
				await _fly_crystal(stage.unit_chest(cast["user"]), to, 0.14, {"size": Vector3(0.07, 0.07, 0.4), "color": ICE_DEEP})
			_reach(c0)
			_flash_tile(c0, tint, 0.5, 0.75)
			_torrent_fx(&"shatter", to, false)
			_torrent_fx(&"mist", stage.cell_top(c0))
			_ring(stage.cell_top(c0), ICE_MID, 0.7, 0.2, 0.25)
			return
		&"stream_beam", &"stream":   # a line: in the order it runs
			for c: Vector2i in cells:
				_reach(c)
				_flash_tile(c, tint, 0.45, 0.75)
				if icy:   # Ice Stream's tick: a ridge of spikes running out along the line
					_spike_cluster(c, 2, 0.55, 0.18)
				else:
					_water_swell(c, false)
					_torrent_fx(&"surge", stage.cell_top(c) + Vector3(0.0, 0.2, 0.0), false)
				await _wait(TIDE_STEP * 0.7)
			return
		&"splash":   # cupped: it all goes up at once
			for c: Vector2i in cells:
				_flash_tile(c, tint, 0.5, 0.8)
				_water_swell(c, true)
				_torrent_fx(&"splash", stage.cell_top(c) + Vector3(0.0, 0.3, 0.0), true)
			await _wait(0.15)
			return
		&"whirlpool":   # the water turning round the aim: each tick its crest is one tile further round, flinging drops along the turn
			var cast: Dictionary = _tide_casts.get(ability.get_instance_id(), {})
			var hub: Vector2i = cast.get("aim", centre)
			var hub_top := stage.cell_top(hub) if battle.grid.has_tile(hub) else stage.cell_top(cells[0])
			_ring(hub_top, color, 1.45, 1.05, 0.3)   # the whirl itself, drawing in
			for c: Vector2i in cells:
				var top := stage.cell_top(c)
				var out := Vector3(top.x - hub_top.x, 0.0, top.z - hub_top.z).normalized()
				var turn := Vector3(-out.z, 0.0, out.x)   # clockwise along the ring, the way Battle's 8 tiles run
				_reach(c)
				_flash_tile(c, tint, 0.4, 0.7)
				_water_swell(c, true)
				_torrent_fx(&"surge", top + turn * 0.3 + Vector3(0.0, 0.2, 0.0), false)
				if cast.has("user"):
					_tide_hit_unit(cast["user"], c, false)
			await _wait(0.1)
			return
		&"waterspout":   # a column of water spouts out of the tile and crashes back
			for c: Vector2i in cells:
				_reach(c)
				_flash_tile(c, tint, 0.5, 0.85)
				_water_column(c)
				_torrent_fx(&"geyser", stage.cell_top(c), true)
				var cast: Dictionary = _tide_casts.get(ability.get_instance_id(), {})
				if cast.has("user"):
					_tide_hit_unit(cast["user"], c, true)
			if shake_enabled:
				stage.camera_shake(SHAKE_BURST * 0.5, 0.18)
			await _wait(0.2)
			for c: Vector2i in cells:
				_torrent_fx(&"splash", stage.cell_top(c) + Vector3(0.0, 0.3, 0.0), true)
				_ring(stage.cell_top(c), WATER_FOAM, 0.3, 1.0, 0.35)
			return
		&"hail":   # the clump of hail over the enemy shakes loose and drops on it
			for c: Vector2i in cells:
				_drop_ice(&"hail", c, 0.0)
			await _wait(ICE_TREMBLE + ICE_FALL)
			return
		&"heart":   # the heart's ice spreads: spikes burst up over every tile it covers now, taller at the middle
			for c: Vector2i in cells:
				_flash_tile(c, tint, 0.5, 0.7)
				_ice_spike(stage.cell_top(c) + Vector3(randf_range(-0.15, 0.15), 0.0, randf_range(-0.15, 0.15)),
						0.85 if c == centre else 0.5, 0.2 if c == centre else 0.15, Vector2(randf_range(-0.25, 0.25), randf_range(-0.25, 0.25)), 0.25)
			_torrent_fx(&"mist", stage.cell_top(centre))
			await _wait(0.1)
			return
		&"burst", &"sleeper":   # stuck shards going off: a hard shatter
			for c: Vector2i in cells:
				_flash_tile(c, tint, 0.5, 0.85)
				_torrent_fx(&"shatter", stage.cell_top(c) + Vector3(0.0, 0.3, 0.0), true)
				_torrent_fx(&"spikes", stage.cell_top(c), true)
			await _wait(0.1)
			return
	var rings := {}
	var far := 0.0
	for c: Vector2i in cells:
		var dist := Vector2(c).distance_to(mid)
		far = maxf(far, dist)
		var d := int(roundf(dist))
		if not rings.has(d):
			rings[d] = []
		(rings[d] as Array).append(c)
	var steps: Array = rings.keys()
	steps.sort()
	for d: int in steps:
		for c: Vector2i in rings[d]:
			_reach(c)
			_flash_tile(c, tint, 0.5, 0.75)
			var top := stage.cell_top(c)
			if icy:
				_torrent_fx(&"spikes", top, cells.size() == 1)
			elif spout:
				_water_swell(c, true)
				_torrent_fx(&"geyser", top, true)
			else:
				_water_swell(c, cells.size() == 1)
		if steps.size() > 1:
			await _wait(TIDE_STEP)
	if cells.size() >= 3 and battle.grid.has_tile(centre):
		if icy:
			_torrent_fx(&"mist", stage.cell_top(centre))
		else:
			_ring(stage.cell_top(centre), color, 0.3, maxf(far + 0.5, 0.8), 0.45)
			_ring(stage.cell_top(centre), WATER_FOAM, 0.2, maxf(far + 0.2, 0.6), 0.3)
	await _wait(0.1)

## A wave's row arriving (Tsunami, Wave Collision): a crest sweeping along the row, each tile swelling high and throwing its
## spray forward, the way the wave moves. The way is read from where the last row of this cast landed.
var _wave_last := {}   # the cast's ability -> the centre of its last row

func _wave_crest(cells: Array, color: Color, ability: Ability) -> void:
	var mid := Vector2.ZERO
	for c: Vector2i in cells:
		mid += Vector2(c)
	mid /= cells.size()
	var key := ability.get_instance_id() if ability != null else 0
	var dir := Vector3.ZERO
	var meet := false
	var cast: Dictionary = _tide_casts.get(key, {})
	if not cast.is_empty():   # from the cast: Tsunami rolls away from the caster, Wave Collision's rows close on the aim
		var aim := Vector2(cast["aim"] as Vector2i)
		var d: Vector2
		if ability.get("tremor_kind") == &"wave_collision":
			d = aim - mid
			var along := Vector2(aim - Vector2(cast["from"] as Vector2i))   # the rows run along the caster's line: only the part across it
			if along.length() > 0.1:
				along = along.normalized()
				d -= along * d.dot(along)
			meet = d.length() < 0.5
		else:
			d = aim - Vector2(cast["from"] as Vector2i)
			d = Vector2(signf(d.x), 0.0) if absf(d.x) >= absf(d.y) else Vector2(0.0, signf(d.y))
		if d.length() > 0.1:
			dir = Vector3(d.x, 0.0, d.y).normalized()
	elif _wave_last.has(key):
		var d: Vector2 = mid - (_wave_last[key] as Vector2)
		if d.length() > 0.1:
			dir = Vector3(d.x, 0.0, d.y).normalized()
	_wave_last[key] = mid
	var across := Vector2(-dir.z, dir.x) if dir != Vector3.ZERO else Vector2(1.0, 0.0)
	var order := cells.duplicate()   # along the row, end to end: the crest sweeps, it does not pop at once
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).dot(across) < Vector2(b).dot(across))
	for c: Vector2i in order:
		var top := stage.cell_top(c)
		_reach(c)
		_flash_tile(c, color, 0.45, 0.8)
		_water_swell(c, true)
		_torrent_fx(&"surge", top + dir * 0.3 + Vector3(0.0, 0.35, 0.0), true)   # spray thrown forward off the crest
		if not cast.is_empty():
			_tide_hit_unit(cast["user"], c, meet)
		await _wait(TIDE_STEP * 0.4)
	if meet:   # Wave Collision's two waves meet: they crash up together along the middle
		for c: Vector2i in order:
			_water_column(c)
			_torrent_fx(&"splash", stage.cell_top(c) + Vector3(0.0, 0.5, 0.0), true)
		if shake_enabled:
			stage.camera_shake(SHAKE_BURST, 0.3)
		return
	_torrent_fx(&"splash", stage.cell_top(order[order.size() / 2]) + dir * 0.4 + Vector3(0.0, 0.4, 0.0), true)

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
	_shared_mats[mat] = true   # never tweened: a skill's cubes on it shed motes
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.vertex_color_use_as_albedo = vertex_color
	if vertex_color:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.next_pass = _outline_material(vertex_color)
	if vertex_color:   # a fading particle writes no depth: drawn after it, its outline showed through it as a dark blob
		mat.render_priority = 1   # so the outline (priority 0) goes first and the cube over it, leaving only the rim
	_glow_mats[key] = mat
	return mat

## Effects (orbs, flames, sparks, debris) wear a dark outline like the pixel sprites: an inverted hull, grown along the
## normals and drawn back faces only. With vertex colour it fades with the particle's own alpha.
const OUTLINE_COLOR := Color(0.1, 0.05, 0.04)
const OUTLINE_GROW := 0.02
var _outline_mats := {}   # vertex_color -> StandardMaterial3D

func _outline_material(vertex_color: bool) -> StandardMaterial3D:
	if _outline_mats.has(vertex_color):
		return _outline_mats[vertex_color]
	var edge := StandardMaterial3D.new()
	edge.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	edge.albedo_color = OUTLINE_COLOR
	edge.cull_mode = BaseMaterial3D.CULL_FRONT
	edge.grow = true
	edge.grow_amount = OUTLINE_GROW
	if vertex_color:   # dark times the particle's colour stays dark; its alpha fades the edge with it
		edge.vertex_color_use_as_albedo = true
		edge.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_outline_mats[vertex_color] = edge
	return edge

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
	_toast_panel.offset_top = 190.0   # under the turn order and the turn tab, both at the top centre

## The toast over an action: only an Opportunity Attack. Any other action is named by the log ("X uses Y"), so a toast
## would say it twice (owner, 2026-11-17). "" = none.
static func toast_text(tag: String, _ability) -> String:
	return "Opportunity Attack" if tag == "reaction" else ""

func _show_toast(text: String) -> void:
	if not show_toast:
		return
	_toast_label.text = text
	_toast_panel.reset_size()
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_top = 190.0   # under the turn order and the turn tab, both at the top centre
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


# --- Skills vs basic attacks (owner, 2026-11-17: skills should look like skills; the ghost glass tried first was turned
# down, "i dont like the glass look"). A basic attack is solid voxels in real colours: its weapon in steel, a wooden arrow,
# chips of steel on the hit. A skill's voxels stay solid in its own colours, but small cubes drift off them while they live
# and a few more float up as they go. Only cubes on shared materials are watched, and only under the effects root, so
# board objects and units never shed motes.

const GHOST_MOTE_EVERY := 0.06   # s between motes while a skill's cubes live
const GHOST_DISSOLVE_PER_FRAME := 12
const BASIC_WOOD := Color(0.5, 0.34, 0.2)
const BASIC_WOOD_DEEP := Color(0.32, 0.21, 0.12)

var _ghosting := false   # a skill is playing: motes drift off its cubes
var _ghosts: Array[MeshInstance3D] = []
var _shared_mats := {}   # StandardMaterial3D -> true, the never-tweened ones
var _mote_clock := 0.0
var _dissolve_left := GHOST_DISSOLVE_PER_FRAME

## The weapon a basic melee attack swings, [shape, mode], or [] for a skill, a spell or bare hands.
func _basic_swing(user: Unit, ability: Ability) -> Array:
	if _ghosting or is_magic(ability) or user.weapon_for(ability) == null:
		return []
	var shape := _echo_of_weapon(user, ability)
	match shape:
		&"spear", &"dagger":
			return [shape, &"thrust"]
		&"axe", &"mace":
			return [shape, &"chop"]
	return [shape, &"swing"]

## A basic melee hit: solid chips of steel and iron spray off it.
func _chips(at: Vector3, big: bool) -> void:
	_burst(at, STEEL_LIGHT, big)
	_burst(at + Vector3.UP * 0.08, ECHO_IRON, false)

func _on_node_added(n: Node) -> void:
	if not _ghosting or not (n is MeshInstance3D) or n.has_meta(&"mote"):
		return
	if _fx_root == null or not _fx_root.is_ancestor_of(n):
		return
	_ghostify.call_deferred(n)   # its material is often set after it joins the tree

func _ghostify(n: MeshInstance3D) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree() or not (n.mesh is BoxMesh):
		return
	var mat := n.material_override as StandardMaterial3D
	if mat == null or mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return
	if not _shared_mats.has(mat) and not stage._voxel_mats.values().has(mat):
		return
	_ghosts.append(n)
	n.tree_exiting.connect(_dissolve.bind(n), CONNECT_ONE_SHOT)

## Motes drift off a living skill's cubes.
func _ghost_tick(delta: float) -> void:
	_dissolve_left = GHOST_DISSOLVE_PER_FRAME
	if _ghosts.is_empty():
		return
	_mote_clock += delta
	if _mote_clock < GHOST_MOTE_EVERY:
		return
	_mote_clock = 0.0
	var live: Array[MeshInstance3D] = []
	for g in _ghosts:   # untyped: a freed cube can't be passed as a MeshInstance3D
		if is_instance_valid(g) and g.is_inside_tree():
			live.append(g)
	_ghosts = live
	for i in 2:
		if _ghosts.is_empty():
			return
		var g: MeshInstance3D = _ghosts[randi() % _ghosts.size()]
		if g.is_visible_in_tree():
			_mote(g.global_position, g.material_override, 0.045, 0.3, 0.5)

## A skill's cube going: a few float up as it dissolves.
func _dissolve(n: MeshInstance3D) -> void:
	if _dissolve_left <= 0 or randf() > 0.4 or not is_instance_valid(_fx_root) or not _fx_root.is_inside_tree():
		return
	if not n.is_visible_in_tree():
		return
	_dissolve_left -= 1
	_mote.call_deferred(n.global_position, n.material_override, 0.065, 0.45, 0.6)

func _mote(at: Vector3, mat: Material, size: float, rise: float, time: float) -> void:
	if not is_instance_valid(_fx_root) or not _fx_root.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	mi.set_meta(&"mote", true)
	mi.mesh = _box("ghost_mote", Vector3.ONE * size)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fx_root.add_child(mi)
	mi.global_position = at + Vector3(randf_range(-0.08, 0.08), 0.0, randf_range(-0.08, 0.08))
	mi.rotation = Vector3(randf() * TAU, randf() * TAU, 0.0)
	var t := mi.create_tween().set_parallel(true)   # bound to the mote, so a battle ending under it frees both
	t.set_speed_scale(_spd())
	t.tween_property(mi, "position:y", rise, time).as_relative().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(mi, "scale", Vector3.ONE * 0.05, time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(mi.queue_free)


## A basic crossbow shot's crossbow, held level at `u`'s chest pointing along `fwd` (at its side when the target is close):
## a wooden stock, an iron trigger, a steel prod across its front with a pale string. Returns its root.
func _crossbow(u: Unit, fwd: Vector3) -> Node3D:
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = stage.unit_chest(u) + (_bow_hold if _bow_hold != Vector3.ZERO else fwd * 0.3)
	root.rotation.y = atan2(-fwd.x, -fwd.z)   # local -z toward the target
	var m := Node3D.new()
	root.add_child(m)
	for z in range(-4, 5):
		_echo_cube(m, 0, 0, z, BASIC_WOOD if z % 2 else BASIC_WOOD_DEEP, 1.0, 1.0, 1.0)   # the stock
	_echo_cube(m, 0, -1, 2, ECHO_IRON, 0.5, 1.2, 0.6)   # the trigger
	_echo_cube(m, 0, -1, 3, BASIC_WOOD_DEEP, 0.9, 1.4, 1.0)   # the grip
	for x in range(-5, 6):
		var back := pow(float(x) / 5.0, 2.0) * 1.4
		_echo_cube(m, x, 0.5, -4 + back, STEEL if absi(x) < 5 else ECHO_IRON, 1.0, 0.7, 0.8)   # the prod
	for x in range(-4, 5):
		_echo_cube(m, x, 0.5, -1.6 - absf(float(x)) * 0.3, STEEL_LIGHT, 1.0, 0.25, 0.25)   # the string
	m.scale = Vector3.ONE * 0.05
	var t := _echo_tween(root)
	t.tween_property(m, "scale", Vector3.ONE * BOW_SIZE, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return root

## The release: the crossbow kicks up and back, then settles.
func _crossbow_kick(xbow: Node3D) -> void:
	if not is_instance_valid(xbow):
		return
	var t := _echo_tween(xbow)
	t.tween_property(xbow, "rotation:x", 0.28, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(xbow, "rotation:x", 0.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


const STAFF_SIZE := 0.75   # a basic staff, held: about the unit's height

## A basic magic attack with a staff: the staff, solid wood and iron, stands at your side (the side away from the enemy on
## screen, clear of both units) and leans toward the target as the cast builds. Null for a skill or any other weapon.
func _basic_staff(user: Unit, aim: Vector3, ability: Ability) -> Node3D:
	if _ghosting or ability == null:
		return null
	var w = user.weapon_for(ability)
	if w == null or w.weapon_type != Weapons.Type.STAFF:
		return null
	var origin := stage.unit_rest(user)
	var flat := Vector3(aim.x - origin.x, 0.0, aim.z - origin.z)
	var fwd := flat.normalized() if flat.length() > 0.01 else Vector3(1.0, 0.0, 0.0)
	_echo_palette(true)
	var root := Node3D.new()
	_fx_root.add_child(root)
	root.position = origin + _path_hold(fwd) + Vector3.UP * 0.05
	root.rotation.y = atan2(-fwd.x, -fwd.z)   # local -z toward the target
	var model := _echo_model(&"staff")
	root.add_child(model)
	model.scale = Vector3.ONE * 0.05
	var t := _echo_tween(root)
	t.tween_property(model, "scale", Vector3.ONE * STAFF_SIZE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(root, "rotation:x", -0.45, SPELL_WINDUP - 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return root

## Where a held staff's head is now.
func _staff_head(staff: Node3D) -> Vector3:
	return staff.to_global(Vector3(0.0, 16.5 * ECHO_CUBE * STAFF_SIZE, 0.0))
