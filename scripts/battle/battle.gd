extends RefCounted
## Battle loop and state machine. No rendering; talks to the UI through signals.

const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SpellContext = preload("res://scripts/spells/spell_context.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const Energy = preload("res://scripts/battle/energy.gd")
const Battlefield = preload("res://scripts/battle/battlefield.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const SpellGeo = preload("res://scripts/spells/spell_geometry.gd")
const SpellPlan = preload("res://scripts/spells/spell_plan.gd")
const SpellResult = preload("res://scripts/spells/spell_result.gd")
const Unit = preload("res://scripts/battle/unit.gd")

enum State { WAIT_INPUT, MOVING, TARGETING, ENDED }

## A charged spell locked onto a tile. Resolves when ticks_left reaches 0.
class PendingCast extends RefCounted:
	var caster: Unit
	var ability: Ability
	var cell: Vector2i
	var ticks_left: int = 0
	var order: int = 0
	## Set when the cast is locked onto a UNIT: `cell` then follows it. null = locked to the tile.
	var target: Unit = null
	## Aim data for SpellDef casts (direction, path, pivot...). null for plain abilities.
	var plan: SpellPlan = null

const STEP_DELAY := 0.12
const AI_DELAY := 0.28
## How long an AI unit waits, lined up on its target, before it strikes.
const AI_LINEUP_PAUSE := 1.0   # the attack preview stays up this long, so the player can read what is coming
## Holding Space speeds the waits between actions too, as it does the actions (combat_director fast_forward_mult).
const FAST_FORWARD := 2.5

signal state_changed(state: int)
signal turn_started(unit: Unit)
signal turn_ended(unit: Unit)
signal resources_changed
signal unit_stepped(unit: Unit, cell: Vector2i)
## Fired on every move step. Reactions hang off this; add new triggers as new handlers.
signal unit_left_tile(mover: Unit, from_cell: Vector2i, to_cell: Vector2i)
signal reaction_prompt(reactor: Unit, mover: Unit)
signal reaction_answered(take_it: bool)
signal opportunity_attack(reactor: Unit, mover: Unit)
## A hit left `victim` at 3 or more stacks and these player units could react: answered through pick_reactor, with null for nobody.
signal instant_prompt(candidates: Array, victim: Unit, stacks: int, defending: bool, physical: bool)
signal reaction_picked(unit: Unit)
## `reactor` now acts out of turn: current is it until reaction_ended. Not a turn, so turn_started stays quiet.
signal reaction_started(reactor: Unit)
signal reaction_ended(reactor: Unit)
signal _reaction_over
## Every reaction window from one action has closed.
signal reactions_done
## One window is being offered.
signal reaction_window(victim: Unit, stacks: int)
signal ability_used(user: Unit, ability: Ability, cell: Vector2i)
## Charged spells: committed to a tile, resolved later, or cancelled / fizzled.
signal cast_started(cast: PendingCast)
signal cast_resolved(cast: PendingCast)
signal cast_cancelled(cast: PendingCast, reason: String)
signal damage_dealt(attacker: Unit, victim: Unit, amount: int, info: Dictionary)
## One fully resolved action (weapon, skill, spell, opportunity attack), emitted AFTER every roll
## and every HP change. `results` rows: {"unit", "amount", "info", "died", "hp_after"}.
## `tag` is "" (normal), "cast" (a charged spell resolving) or "reaction" (opportunity attack).
## This is what the on-map combat presentation plays back; rules never wait on it directly.
signal action_executed(user: Unit, ability: Ability, cell: Vector2i, results: Array, tag: String)
## Fired when `presenting` drops back to false.
signal presentation_finished
## An AI unit is in position and about to attack `target`: the view frames the pair and shows the
## target's panel. attack_lineup_ended follows if no attack actually started (so they can be dropped).
signal attack_lineup(user: Unit, target: Unit, ability: Ability)
signal attack_lineup_ended
## Optional: Callable() -> bool, true while the UI is still showing the attack's battle log. The enemy AI waits for it
## to be dismissed (Enter / click) before ending its turn.
var log_gate := Callable()
signal unit_died(unit: Unit)
## The ground changed: redraw it. prop_destroyed: these cells' prop is gone (burnt or toppled).
signal ground_changed
## Permanent death: a player unit fell, its counter hit 0, or an ally stood it back up.
signal unit_downed(unit: Unit)
signal unit_crystal(unit: Unit)
signal unit_rescued(unit: Unit)
signal opportunity_used(op: StringName)
signal prop_destroyed(cells: Array)
## The ground hurt someone, outside any action: results as in action_executed.
signal ground_hurt(results: Array)
## A reinforcement entered the fight (the Warlord's horn): draw it.
signal unit_joined(unit: Unit)
signal log_message(text: String)
signal battle_ended(player_won: bool)
## A Tremor tick-sequence hit or a boulder's blast landed on these tiles (the view flashes them).
signal tremor_landed(cells: Array)
## A Pull / Push Wall's stone flew from one tile to another (the view throws it like a spell's orb).
signal tremor_shot(from: Vector2i, to: Vector2i)
var _boulder_ids := 0

var grid: Grid
var units: Array[Unit] = []
var rng: RandomNumberGenerator
var state: State = State.WAIT_INPUT
var current: Unit = null
var targeting_ability: Ability = null
var player_won := false
## Optional: set to a SceneTree to pace steps and AI with timers. Null = instant (tests).
var tree: SceneTree = null
## Optional: Callable(reactor, mover) -> bool that answers player reaction prompts synchronously (tests).
var oa_decider: Callable = Callable()
## Optional: Callable(reactor, victim) -> bool that answers instant prompts for player units with no UI (tests, sims). The AI then plays the reaction.
var reaction_decider: Callable = Callable()
## Optional, set before start(): the side that caught the other off guard (Unit.Side; -1 = nobody). Its units act first and the
## other side's units each skip their first turn (exploration mode: attacking a camp first, or being ambushed).
var surprise_side := -1
var _skip_first: Dictionary = {}   # Unit -> true: surprised, loses its first turn

## Charged casts in commit order (oldest first).
var pending_casts: Array[PendingCast] = []
var field: Battlefield
## (unit, spend) -> has a flask charge, spending one when `spend`. Set by whoever owns the flasks; unset = no rescues.
var rescue_flask: Callable = Callable()
var _rescue_action: Opportunities.Action
var opportunity := {}   # Opportunities.find: this scene's one single-use action, or {}
var _horn_blown := {}   # Unit -> true: its horn has sounded this fight

## True while a presenter (combat_director.gd) is still playing an action out. Input, enemy AI and
## turn changes wait for it. Nothing sets it in tests, so rules there stay instant.
var presenting := false:
	set(value):
		if presenting == value:
			return
		presenting = value
		if not value:
			presentation_finished.emit()

## Reaction windows waiting to be offered, newest last, and whether they are being worked through. `reacting`: the unit acting out of turn now.
var windows_active := false
var reacting: Unit = null
var _windows: Array[Dictionary] = []
var _resolve_opened := false
var _reaction_acted := false
var _turn_unit: Unit = null   # whose turn is open; a reaction moves `current` but not this
var _cast_counter := 0
var _rupture_rows: Array = []

func _init(p_grid: Grid, p_units: Array, p_rng: RandomNumberGenerator) -> void:
	field = Battlefield.new(p_grid)
	grid = p_grid
	Rules.map = p_grid
	WeaponVariants.current_battle = self
	Rules.move_aim = _move_aim_legal
	Rules.sight_block = _fog_between
	Rules.ranged_screen = _wind_wall_between
	Rules.bound_origin = _bound_origin
	units.assign(p_units)
	for u in units:
		u.set_fight(self)
	ability_used.connect(_on_ability_used)
	rng = p_rng

# --- Start / turn order ------------------------------------------------------

## Opening facing: toward the closest unit of the other side.
func _face_nearest_enemy(u: Unit) -> void:
	var best: Unit = null
	for o in units:
		if o.side != u.side and (best == null or Grid.distance(u.cell, o.cell) < Grid.distance(u.cell, best.cell)):
			best = o
	if best != null:
		u.face_toward(best.cell)

func start() -> void:
	for u in units:
		u.height = grid.height_at(u.cell)
		_face_nearest_enemy(u)
		ItemEffects.on_battle_start(u)
		if u.side == Unit.Side.ENEMY:
			u.grant_role_instant()
		if surprise_side >= 0:
			if u.side == surprise_side:
				u.ct = maxi(u.ct, 100)
			else:
				_skip_first[u] = true
	_set_state(State.WAIT_INPUT)
	_next_turn()

func _goes_before(a: Unit, b: Unit) -> bool:
	if a.ct != b.ct:
		return a.ct > b.ct
	if a.spd != b.spd:
		return a.spd > b.spd
	return a.side == Unit.Side.PLAYER and b.side != Unit.Side.PLAYER

## Ticks CT (CT += SPD for every living unit) until someone has CT >= 100, then returns
## that unit. Order: higher CT, then higher SPD, then player side. Units with a pending cast
## are skipped (their CT keeps building). After every tick, pending casts count down and
## the ones that reach 0 resolve before the next turn is picked.
func pick_next() -> Unit:
	for _i in 1000:
		var best: Unit = null
		for u in units:
			if (u.is_alive() or u.is_down()) and u.ct >= 100 and not is_charging(u) and (best == null or _goes_before(u, best)):
				best = u
		if best != null:
			return best
		var any_alive := false
		for u in units:
			if u.is_alive() or u.is_down():
				u.ct += u.spd
			if u.is_alive():
				any_alive = true
		if not any_alive:
			return null
		_tick_casts()
		_tick_objects()
		_tick_ground()
		if state == State.ENDED:
			return null
	return null

func _next_turn() -> void:
	var u := pick_next()
	if u == null:
		return
	# Charged spells can resolve inside pick_next(); let their animation finish before the
	# next unit's turn is announced.
	if presenting:
		await presentation_finished
		if state == State.ENDED:
			return
	if windows_active:   # a charged spell's hit reached a threshold
		await reactions_done
		if state == State.ENDED:
			return
		if not u.is_alive() and not u.is_down():
			_next_turn()
			return
	_begin_turn(u)

func _begin_turn(unit: Unit) -> void:
	_undo = {}
	if _skip_first.has(unit):
		# Surprised: this turn is lost (no AP, no action), the clock moves on.
		_skip_first.erase(unit)
		unit.ct -= 100
		log_message.emit("%s is caught off guard." % unit.data.display_name)
		_next_turn.call_deferred()
		return
	if unit.is_down():
		_begin_turn_for_down(unit)
		if state != State.ENDED:
			_next_turn()
		return
	current = unit
	_turn_unit = unit
	_warm_glow(unit)   # before its guards are cleared
	if not unit.has_status(Tuning.STATUS_EARTH_MANTLE) and unit.physical_armor > unit.max_physical_armor:
		unit.physical_armor = unit.max_physical_armor   # Earth Mantle ran out
	if unit.has_status(Tuning.STATUS_HEALING):   # Regrowth, before the tick
		var g := _heal_hp(unit, Rules.roll_dice(rng, String(unit.item_state.get(&"healing_dice", "1d4"))))
		if g > 0:
			log_message.emit("%s regrows %d HP" % [unit.unit_name, g])
	var had_shred := unit.armor_shred_stacks
	var had_fracture := unit.fracture_stacks
	if unit.has_status(Tuning.STATUS_MENDING):   # before the tick, so Mending for 2 turns pays twice
		var mend := mini(Rules.roll_dice(rng, Tuning.MENDING_DICE), unit.max_physical_armor - unit.physical_armor)
		if mend > 0:
			unit.physical_armor += mend
			log_message.emit("%s mends %d Armor" % [unit.unit_name, mend])
	unit.start_turn()
	if unit.armor_shred_stacks < had_shred:
		log_message.emit("%s shakes off its Armor Shred" % unit.unit_name)
	if unit.fracture_stacks < had_fracture:
		log_message.emit("%s shakes off its Fracture" % unit.unit_name)
	var burned := WeaponVariants.on_turn_start(self, unit)
	if not burned.is_empty():
		burned.append_array(_take_ruptures())
		ground_hurt.emit(burned)
	_burn_turn(unit)
	_spooked_step(unit)
	_transfix_turn(unit)
	_turn_beam(unit)
	_objects_on_turn(unit)
	var winded := unit.status_in(&"winded")
	if winded != &"":
		unit.ap = maxf(unit.ap - float(Tuning.WINDED_AP[winded]), 0.0)
		log_message.emit("%s is %s: %s AP less" % [unit.unit_name, Tuning.status_name(winded), ap_str(Tuning.WINDED_AP[winded])])
	_stand_on_ground(unit)
	if unit.is_alive() and unit.standing_on == &"smoke":
		unit.add_status(Tuning.STATUS_CONCEALED, 1)   # until it attacks or its turn ends
	_check_channels()
	_refresh_scene_action(unit)
	if state == State.ENDED:
		return
	if not unit.is_alive():
		_next_turn()
		return
	if unit.has_status(Tuning.EFFECT_TIER3[Unit.StatusCategory.PHYSICAL]) and _stunned(unit):
		_next_turn()
		return
	if _iced_turn(unit):
		_next_turn()
		return
	_set_state(State.WAIT_INPUT)
	turn_started.emit(unit)
	resources_changed.emit()
	if idle_units.has(unit) or unit.has_status(Tuning.STATUS_BURROWED):   # a Sandbox dummy, or underground (Dive): its turn passes
		_pass_idle(unit)
		return
	if unit.side == Unit.Side.ENEMY:
		_run_ai(unit)

## Tier 3 from Armor Shred, at the start of the unit's turn. True when the turn is lost. It is over after this, Advantage on it included.
func _stunned(unit: Unit) -> bool:
	unit.statuses.erase(Tuning.EFFECT_TIER3[Unit.StatusCategory.PHYSICAL])
	if unit.stun_resist:
		unit.ap = maxf(unit.ap - Tuning.STUN_RESIST_AP_LOSS, 0.0)
		log_message.emit("%s shakes off the stun: %s AP lost" % [unit.unit_name, ap_str(Tuning.STUN_RESIST_AP_LOSS)])
		return false
	unit.ct -= 100
	log_message.emit("%s is stunned and loses the turn" % unit.unit_name)
	return true

## Units whose turns pass at once, both sides: the combat preview's Sandbox dummies. They never walk or act.
var idle_units: Array = []

## A dummy's (or a Burrowed unit's) turn passes as soon as the board lets it: never mid-animation, never mid-reaction.
func _pass_idle(unit: Unit) -> void:
	if tree == null:
		end_turn.call_deferred()
		return
	for _i in 900:
		await tree.process_frame
		if state == State.ENDED or current != unit:
			return
		if not presenting and not input_locked() and state == State.WAIT_INPUT:
			end_turn()
			return

func end_turn() -> void:
	if state == State.ENDED or state == State.MOVING or current == null or presenting or input_locked():
		return
	if reacting != null:   # done reacting: this is not its turn to end
		_reaction_over.emit()
		return
	var unit := current
	_turn_unit = null
	unit.ct -= 100
	unit.statuses.erase(Tuning.STATUS_CONCEALED)
	if unit.is_alive() and field.surface_at(unit.cell) == &"grove":   # a Grove heals whoever ends its turn in it
		var gg := _heal_hp(unit, Rules.roll_dice(rng, Tuning.GROVE_DICE))
		if gg > 0:
			log_message.emit("The Grove restores %d HP to %s" % [gg, unit.unit_name])
	_apply_tempo(unit)
	_keep_beat(unit)
	_gain_charge(unit)
	_set_state(State.WAIT_INPUT)
	turn_ended.emit(unit)
	if check_end():
		return
	_next_turn()

## No enemies left = win, no players left = lose.
func check_end() -> bool:
	if state == State.ENDED:
		return true
	var players := 0
	var enemies := 0
	for u in units:
		if u.is_alive():
			if u.side == Unit.Side.PLAYER:
				players += 1
			else:
				enemies += 1
	if enemies == 0:
		_finish(true)
	elif players == 0:
		_finish(false)
	return state == State.ENDED

func _finish(won: bool) -> void:
	player_won = won
	_set_state(State.ENDED)
	battle_ended.emit(won)

func _set_state(s: State) -> void:
	state = s
	match s:
		State.WAIT_INPUT, State.MOVING, State.ENDED:
			targeting_ability = null
		State.TARGETING:
			pass
	state_changed.emit(s)

# --- Input -------------------------------------------------------------------

## True while reaction windows are open and nobody is acting in one: the turn's owner waits.
func input_locked() -> bool:
	return windows_active and reacting == null

func handle_cell_click(cell: Vector2i, lock_on_unit: bool = false) -> void:
	if presenting or input_locked():
		return
	match state:
		State.WAIT_INPUT:
			await move_unit(current, cell)
		State.TARGETING:
			use_ability(current, targeting_ability, cell, lock_on_unit)
		State.MOVING, State.ENDED:
			pass

func enter_targeting(ability: Ability) -> bool:
	if (state != State.WAIT_INPUT and state != State.TARGETING) or current == null or presenting or input_locked():
		return false
	if is_charging(current) or not current.can_use(ability):
		return false
	_set_state(State.TARGETING)
	targeting_ability = ability
	return true

func cancel_targeting() -> void:
	if state == State.TARGETING:
		_set_state(State.WAIT_INPUT)

## Primary and Secondary trade places for AP_SWAP_COST. False, and nothing changes, when the unit can't pay or holds no weapon to swap.
func swap_weapons(unit: Unit) -> bool:
	if unit == null or not unit.is_alive() or not unit.can_afford(Tuning.AP_SWAP_COST) or not unit.equipment.can_swap_weapons():
		return false
	cancel_targeting()
	unit.ap -= Tuning.AP_SWAP_COST
	_undo = {}   # the AP is spent: a walk taken back must not refund it
	unit.equipment.swap_weapons()
	return true

## Moves an item between slots for AP_ITEM_MOVE_COST. An active that arrives in a Main slot starts on full cooldown.
func move_item(unit: Unit, from_slot: int, to_slot: int) -> bool:
	if unit == null or not unit.is_alive() or not unit.can_afford(Tuning.AP_ITEM_MOVE_COST):
		return false
	var moved := unit.equipment.move(from_slot, to_slot)
	if not moved.ok:
		return false
	cancel_targeting()
	unit.ap -= Tuning.AP_ITEM_MOVE_COST
	_undo = {}   # the AP is spent: a walk taken back must not refund it
	for slot: int in [from_slot, to_slot]:
		var item := unit.equipment.get_item(slot)
		var other := to_slot if slot == from_slot else from_slot
		if Equipment.is_main_slot(slot) and not Equipment.is_main_slot(other) and item != null and item.ability != null:
			unit.start_full_cooldown(item.ability)
	return true

func answer_reaction(take_it: bool) -> void:
	reaction_answered.emit(take_it)

# --- Queries -----------------------------------------------------------------

func unit_at(cell: Vector2i) -> Unit:
	for u in units:
		if u.is_alive() and u.cell == cell:
			return u
	return null

func occupied(except: Unit = null) -> Dictionary:
	var out: Dictionary = {}
	for u in units:
		if (u.is_alive() or u.is_down()) and u != except:
			out[u.cell] = true
	for o: Dictionary in board_objects:
		if o["kind"] == &"orb" or o["kind"] == &"block":
			out[o["cell"]] = true   # Thunder Orb and Ice Block block their tile
	for c: Vector2i in field.tiles.keys():
		if field.surface_at(c) == &"stone":
			out[c] = true   # Stone Pillar, Earthen Wall
	if except != null and except.status_in(&"held") == &"held_2" and field.surface_at(except.cell) == &"water":
		for c: Vector2i in field.connected(except.cell, &"water"):   # Held II: it can't leave the water
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if field.surface_at(c + d) != &"water":
					out[c + d] = true
	if except != null:
		for owner: Unit in channels.keys():
			if owner.side != except.side and owner.has_status(Tuning.STATUS_FIREBREAK):
				for c: Vector2i in own_fire(owner):
					if field.surface_at(c) == &"fire":
						out[c] = true   # Firebreak: its caster's enemies can't walk through its fire
			if owner.side != except.side:
				for c: Vector2i in channels[owner]:
					if field.surface_at(c) == &"wind_wall":
						out[c] = true   # Wind Wall: its caster's enemies can't walk through
	return out

var _reach_key := ""
var _reach_unit: Unit = null
var _reach_dist: Dictionary = {}

## Cached: the hover preview asks for this on every mouse-cell change. Recomputed only when the unit, its
## stats or anybody's position changed.
func reachable_cells(unit: Unit) -> Dictionary:
	var key := "%d:%d,%d,%d,%d,%d,%s" % [grid.get_instance_id(), unit.cell.x, unit.cell.y, unit.walk_budget(), unit.jump, field.revision, unit.status_in(&"held")]
	for u in units:
		if u.is_alive() and u != unit:
			key += ";%d,%d" % [u.cell.x, u.cell.y]
	if unit == _reach_unit and key == _reach_key:
		return _reach_dist
	var info := grid.reach(unit.cell, unit.walk_budget(), unit.jump, occupied(unit), move_costs_for(unit))
	_reach_unit = unit
	_reach_key = key
	_reach_dist = info["dist"]
	return _reach_dist

## Single target: the hostile unit on the cell. Area: every living unit within the radius
## of the cell, friendly fire (and the caster) included. Lightning also finds everyone in water joined to the area.
## Shore Up's tiers: up to `count` more allies within the skill's range of `user`, not already in `taken`, the most worn Armor first.
func _most_worn_allies(user: Unit, ability: Ability, taken: Array, count: int) -> Array:
	var pool: Array = units.filter(func(u: Unit) -> bool:
		return u.is_alive() and not u.is_down() and u.side == user.side and not taken.has(u) and Grid.distance(u.cell, user.cell) <= ability.range_tiles)
	pool.sort_custom(func(a: Unit, b: Unit) -> bool:
		return float(a.physical_armor) / maxf(a.max_physical_armor, 1.0) < float(b.physical_armor) / maxf(b.max_physical_armor, 1.0))
	return pool.slice(0, count)

## The tier a skill is used at: a copy from SkillDef.at_tier() carries it. 1 for everything else (a spell's tier is its plan's).
static func skill_tier(ability: Ability) -> int:
	var t: Variant = ability.get("tier")
	return int(t) if t != null else 1

## SkillDef.needs_stacks: true when `target` has enough Armor Shred (physical skill) or Fracture (magical) for it.
static func has_needed_stacks(ability: Ability, target: Unit) -> bool:
	var need := int(ability.get("needs_stacks")) if ability.get("needs_stacks") != null else 0
	if need <= 0:
		return true
	if target == null:
		return false
	var have := target.armor_shred_stacks if uses_shred(ability) else target.fracture_stacks
	return have >= need

func victims_at(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	if ability.item_effect != &"":
		return ItemEffects.targets(self, user, ability, cell)
	if ability.get("aims_tile") == true:
		return []   # a tile skill (Smokescreen) hits nobody
	var out: Array = _base_victims(user, ability, cell).filter(func(u: Unit) -> bool: return not u.has_status(Tuning.STATUS_BURROWED))   # Dive
	if int(ability.get("needs_stacks") if ability.get("needs_stacks") != null else 0) > 0:
		# A skill that needs stacks can't be aimed at a target without them; an area takes only those that have them.
		out = out.filter(func(u: Unit) -> bool: return u.side != user.side and has_needed_stacks(ability, u))
	if ability.get("lightning") == true:
		out = _lightning_reach(user, out)
	if ability.get("radiant") == true and ability.damage_dice != "":
		out = out.filter(func(u: Unit) -> bool: return u.side != user.side)   # light doesn't burn allies
		if ability.get("facing_only") == true:
			out = out.filter(func(u: Unit) -> bool: return u.faces(user.cell))
	var more := int(ability.get("extra_allies")) if ability.get("extra_allies") != null else 0
	if more > 0 and not out.is_empty():
		out.append_array(_most_worn_allies(user, ability, out, more))
	if ability.get("ground") == &"lightning":
		var wet := {}
		for c: Vector2i in _ground_cells(ability, cell):
			for w: Vector2i in field.connected(c, &"water"):
				wet[w] = true
		for u in units:
			if u.is_alive() and wet.has(u.cell) and not out.has(u):
				out.append(u)
	return out

func _base_victims(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	var out: Array = []
	if ability.get("swaps") == true:
		var mate := unit_at(cell)
		if mate != null and mate != user and mate.side == user.side and _clear_line(user.cell, cell):
			out.append(mate)
		return out
	var stony: Variant = _tremor_shape(user, ability, cell)
	if stony != null:
		return stony
	var thorny: Variant = _thorn_shape(user, ability, cell)
	if thorny != null:
		return thorny
	var grown: Variant = _grove_shape(user, ability, cell)
	if grown != null:
		return grown
	var burnt: Variant = _fire_shape(user, ability, cell)
	if burnt != null:
		return burnt
	var lit: Variant = _radiant_shape(user, ability, cell)
	if lit != null:
		return lit
	var shaped: Variant = _thunder_shape(user, ability, cell)
	if shaped != null:
		return shaped
	if ability.get("around_ally") == true:   # Disengage Volley: every enemy next to the ally aimed at
		var ally := unit_at(cell)
		if ally == null or ally.side != user.side or ally == user:
			return out
		for u in units:
			if u.is_alive() and u.side != user.side and Grid.distance(u.cell, ally.cell) == 1:
				out.append(u)
		return out
	if ability.get("sightline") == true:   # Bullseye Line: every unit on the line toward the aim, to the first wall
		var d := cell - user.cell
		if d == Vector2i.ZERO or (d.x != 0 and d.y != 0):
			return out
		var step := d.clampi(-1, 1)
		var c := user.cell + step
		while grid.has_tile(c) and not grid.walls.has(c):
			var u := unit_at(c)
			if u != null:
				out.append(u)
			c += step
		return out
	if ability.get("around_self") == true:
		for u in units:
			if u.is_alive() and Grid.distance(u.cell, user.cell) <= ability.area_radius and (u != user or ability.get("includes_self") == true):
				if ability.get("enemies_only") == true and u.side == user.side:
					continue
				if ability.get("heals") != true or u.side == user.side:   # a restore around you reaches only your side
					out.append(u)
		return out
	if ability.get("heals") == true:
		var ally := unit_at(cell)
		if ally != null and ally.side == user.side:
			out.append(ally)
		return out
	var shape: StringName = Rules.form_of(user, ability).get("shape", &"")
	if shape != &"":
		for c: Vector2i in Rules.hit_cells(user, ability, user.cell, cell):
			var u := unit_at(c)
			if u == null:
				u = down_at(c)
			if u != null and u != user:
				if WeaponVariants.spares(user, ability, u):
					continue   # Wide Chalice: the shape passes through the ally
				out.append(u)
				if shape == &"first":
					break
	elif ability.area_radius <= 0:
		var u := unit_at(cell)
		if u == null:
			u = down_at(cell)
		if u != null and u.side != user.side:
			out.append(u)
	elif grid.has_tile(cell):
		var r: int = ability.area_radius + WeaponVariants.area_bonus(user, ability)
		for u in units:
			var d := maxi(absi(u.cell.x - cell.x), absi(u.cell.y - cell.y)) if ability.get("square") == true else Grid.distance(u.cell, cell)
			if u.is_alive() and d <= r and not WeaponVariants.spares(user, ability, u):
				out.append(u)
	return out

## A Down unit on this tile, if any.
func down_at(cell: Vector2i) -> Unit:
	for u in units:
		if u.is_down() and u.cell == cell:
			return u
	return null

## Rows of {"unit", "mode"} for the targeting preview.
func preview(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	var rows: Array = []
	if not Rules.legal_aim(user, ability, user.cell, cell):
		return rows
	for v: Unit in victims_at(user, ability, cell):
		rows.append({"unit": v, "mode": Rules.get_roll_mode(user, v, ability, units)})
	return rows

func is_charging(u: Unit) -> bool:
	return pending_cast_of(u) != null

func pending_cast_of(u: Unit) -> PendingCast:
	for c in pending_casts:
		if c.caster == u:
			return c
	return null

## Cells a pending cast will hit, as locked at commit time.
func cast_cells(cast: PendingCast) -> Array[Vector2i]:
	if cast.plan != null:
		return spell_result(cast.caster, cast.ability, cast.plan).cell_list()
	var shaped := aim_cells(cast.caster, cast.ability, cast.cell)
	if not shaped.is_empty():
		return shaped
	var out: Array[Vector2i] = []
	for c: Vector2i in grid.heights.keys():
		if Grid.distance(c, cast.cell) <= cast.ability.area_radius:
			out.append(c)
	return out

# --- Movement ----------------------------------------------------------------

## Where the current unit stood before it walked, this turn, while taking that walk back is still fair: {unit, cell, facing, height, ap, stride, moved, dashed, hp}.
var _undo := {}

## Takes back the current unit's walking this turn. Refused once anything happened that a player could learn from or be hurt by: an action, an
## opportunity attack, ground that did something. Costs nothing.
func undo_move() -> bool:
	if _undo.is_empty() or state != State.WAIT_INPUT or presenting or _undo["unit"] != current:
		return false
	var u: Unit = _undo["unit"]
	if u.hp != int(_undo["hp"]) or occupied(u).has(_undo["cell"]):
		_undo = {}
		return false
	u.cell = _undo["cell"]
	u.facing = _undo["facing"]
	u.height = _undo["height"]
	u.ap = _undo["ap"]
	u.stride = _undo["stride"]
	u.moved = _undo["moved"]
	u.dashed = _undo["dashed"]
	_undo = {}
	_sync_follow_casts(u)
	_refresh_scene_action(u)
	resources_changed.emit()
	return true

func can_undo_move() -> bool:
	return not _undo.is_empty() and _undo["unit"] == current and state == State.WAIT_INPUT

func move_unit(unit: Unit, dest: Vector2i) -> bool:
	if state != State.WAIT_INPUT or unit == null or not unit.is_alive() or is_charging(unit) or presenting or input_locked():
		return false
	var info := grid.reach(unit.cell, unit.walk_budget(), unit.jump, occupied(unit), move_costs_for(unit))
	var dist: Dictionary = info["dist"]
	if dest == unit.cell or not dist.has(dest):
		return false
	var path := grid.path_to(info["prev"], unit.cell, dest)
	_keep_undo(unit)
	# The whole walk is paid on the click (the HUD already previewed the cost on hover), not step by step.
	unit.pay_walk(maxi(int(dist[dest]) - WeaponVariants.free_walk_tiles(self, unit, dest) - _trail_free(unit, path), 0))
	await _walk(unit, path)
	return true

## The first move of the turn: several moves undo together.
func _keep_undo(unit: Unit) -> void:
	if _undo.is_empty() or _undo["unit"] != unit:
		_undo = {"unit": unit, "cell": unit.cell, "facing": unit.facing, "height": unit.height, "ap": unit.ap, "stride": unit.stride, "moved": unit.moved, "dashed": unit.dashed, "hp": unit.hp}

## Steps along a paid path, one tile at a time, with whatever reacts to each step.
func _walk(unit: Unit, path: Array[Vector2i]) -> void:
	resources_changed.emit()
	_set_state(State.MOVING)
	var start := unit.cell
	for step: Vector2i in path:
		if _barbed_hold(unit, step):
			break
		unit_left_tile.emit(unit, unit.cell, step)
		await _offer_opportunity_attacks(unit, unit.cell, step)   # called, not signalled: a reacting unit can walk inside another walk's reaction
		if state == State.ENDED or not unit.is_alive():
			break
		unit.item_state[&"prev_facing"] = unit.facing
		unit.turn_to(step - unit.cell)
		unit.cell = step
		unit.item_state[&"stride"] = unit.stride_walked() + 1   # Stride
		(unit.item_state.get_or_add(&"trail", []) as Array).append(step)   # Trail
		unit.height = grid.height_at(step)
		_sync_follow_casts(unit)
		unit_stepped.emit(unit, step)
		_enter_ground(unit)
		if state == State.ENDED or not unit.is_alive():
			break
		await _offer_ambush(unit, step)
		if _in_hedge(unit):
			log_message.emit("%s is caught in the hedge" % unit.unit_name)
			break
		if _through_tunnel(unit):   # Excavation, Shaft: out at the other end, and the walk ends
			break
		if state == State.ENDED or not unit.is_alive():
			break
		await _pace(STEP_DELAY)
	if state != State.ENDED:
		_refresh_scene_action(unit)
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	_note_adjacent(unit)
	_note_closing(unit, start)
	_move_spring(unit)
	_head_watch(unit)
	_follow_tether(unit, path.size())
	_tangle_drag(unit)
	if not _windows.is_empty() and not windows_active and state != State.ENDED:
		_run_windows()
		await reactions_done
	if state != State.ENDED and not unit.is_alive() and unit == current:
		end_turn()

# --- Bonus actions: Dash, Jump, Disengage, Pass ------------------------------

func _move_aim_legal(user: Unit, ability: Ability, from: Vector2i, aim: Vector2i) -> bool:
	match ability.get("op"):
		&"dash":
			return not _dash_path(user, from, aim).is_empty()
		&"jump":
			return _can_jump(user, from, aim)
		&"disengage":
			return aim == from
		&"pass":
			var ally := unit_at(aim)
			return ally != null and ally != user and ally.side == user.side and ally.borrowed < 0
	return false

## The straight run to `aim`, or [] if it isn't one: as far as Move allows, nothing in the way, no step higher than a walk could take. Slow ground doesn't slow it.
func _dash_path(user: Unit, from: Vector2i, aim: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if (from.x != aim.x and from.y != aim.y) or from == aim or Grid.distance(from, aim) > user.move_range:
		return path
	var dir := (aim - from).clampi(-1, 1)
	var taken := occupied(user)
	var at := from
	while at != aim:
		var next := at + dir
		if not grid.is_walkable(next) or taken.has(next) or absi(grid.height_at(next) - grid.height_at(at)) > user.jump:
			return [] as Array[Vector2i]
		path.append(next)
		at = next
	return path

## Over units, gaps and ground, but not through a wall.
func _can_jump(user: Unit, from: Vector2i, aim: Vector2i) -> bool:
	var d := Grid.distance(from, aim)
	if d < 1 or d > Tuning.JUMP_TILES or not grid.is_walkable(aim) or occupied(user).has(aim):
		return false
	if absi(grid.height_at(aim) - grid.height_at(from)) > user.jump + Tuning.JUMP_EXTRA_HEIGHT:
		return false
	if d == 1:
		return true
	var side_a := Vector2i(aim.x, from.y)
	var side_b := Vector2i(from.x, aim.y)
	return not grid.walls.has(side_a) or not grid.walls.has(side_b)

func _use_move_action(user: Unit, action: Ability, cell: Vector2i) -> bool:
	if not user.can_use(action) or not _move_aim_legal(user, action, user.cell, cell):
		log_message.emit("Can't do that now")
		return false
	match action.get("op"):
		&"pass":
			return pass_energy(user, unit_at(cell))
		&"disengage":
			_undo = {}
			user.spend(action)
			user.free_walk = true
			log_message.emit("%s disengages" % user.unit_name)
			_set_state(State.WAIT_INPUT)
			resources_changed.emit()
		&"dash":
			_keep_undo(user)
			var path := _dash_path(user, user.cell, cell)
			user.spend(action)
			user.moved = true
			user.dashed = true
			log_message.emit("%s dashes" % user.unit_name)
			_walk(user, path)
		&"jump":
			_keep_undo(user)
			user.spend(action)
			user.moved = true
			user.face_toward(cell)
			user.cell = cell
			user.height = grid.height_at(cell)
			log_message.emit("%s jumps" % user.unit_name)
			_sync_follow_casts(user)
			unit_stepped.emit(user, cell)
			_enter_ground(user)
			_refresh_scene_action(user)
			_set_state(State.WAIT_INPUT)
			resources_changed.emit()
			check_end()
	return true

## Hands one of `from`'s own pips to `to`, into its Borrow slot, on `from`'s turn. index -1: the newest.
func pass_energy(from: Unit, to: Unit, index := -1) -> bool:
	if from != current or from.reacting or to == null or to == from or to.side != from.side or not to.is_alive() or to.borrowed >= 0 or from.battery.is_empty():
		return false
	var at := index if index >= 0 and index < from.battery.size() else from.battery.size() - 1
	to.borrowed = from.battery[at]
	from.battery.remove_at(at)
	log_message.emit("%s passes %s Energy to %s" % [from.unit_name, Energy.NAMES[to.borrowed], to.unit_name])
	WeaponVariants.on_pass(self, from, to)
	_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

# --- Reactions: Opportunity Attack -------------------------------------------

func _offer_opportunity_attacks(mover: Unit, from_cell: Vector2i, to_cell: Vector2i) -> void:
	for reactor in units:
		if not _can_opportunity_attack(reactor, mover, from_cell, to_cell):
			continue
		var take: bool = await _ask_reaction(reactor, mover)
		if not take:
			continue
		var melee := _opp_ability(reactor)
		var swing_cost := ItemEffects.opportunity_cost(reactor)
		if int(reactor.guards.get(&"watch", 0)) > 0:   # Watchful Guard: this one costs nothing
			swing_cost = 0.0
			reactor.guards[&"watch"] = int(reactor.guards[&"watch"]) - 1
		if state == State.ENDED or not mover.is_alive() or melee == null or not reactor.can_afford(swing_cost):
			break
		_undo = {}   # they got their swing at it: no taking that back
		reactor.ap -= swing_cost
		if swing_cost <= 0.0:
			reactor.item_state[&"free_opp"] = true
		opportunity_attack.emit(reactor, mover)
		log_message.emit("%s makes an opportunity attack on %s (-%s AP)" % [reactor.unit_name, mover.unit_name, ap_str(swing_cost)])
		_resolve(reactor, melee, WeaponVariants.opportunity_victims(self, reactor, mover), mover.cell, "reaction")
		var opened := _resolve_opened
		if presenting:
			await presentation_finished
		if opened and windows_active:
			await reactions_done
		check_end()
		if state == State.ENDED or not mover.is_alive():
			break

# --- Reactions: instants at a stack threshold ---------------------------------
# docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md

## A hit left `victim` at 3 or more stacks of its type: a window opens once the action is over.
## A reaction's own hit opens one only by reaching a new threshold.
func _note_crossing(attacker: Unit, victim: Unit, row: Dictionary, physical: bool) -> void:
	var report: Dictionary = row.get("report", {})
	var mark := int(report.get("new_mark", 0)) if attacker.reacting else int(report.get("crossed", 0))
	if mark > 0 and victim.is_alive():
		_windows.append({"attacker": attacker, "victim": victim, "stacks": mark, "physical": physical})

## An enemy's hit landed on `victim`: a hit window opens once the action is over, if a unit on its side could answer it
## with a retaliation (SkillDef.retaliates: Counter Cut, Reprisal).
func _note_hit(attacker: Unit, victim: Unit, ability: Ability) -> void:
	if victim.has_status(Tuning.STATUS_WET):   # Iceshatter: the attacker's side may add a shard
		var assist := {"kind": &"assist", "attacker": victim, "victim": attacker, "stacks": 0, "physical": false, "melee": false}
		for u: Unit in units:
			if u.side == attacker.side and u != attacker and _can_react(u, assist, true):
				_windows.append(assist)
				break
	var window := {"kind": &"hit", "attacker": attacker, "victim": victim, "stacks": 0,
			"physical": ability.damage_type == Ability.DamageType.PHYSICAL, "melee": Grid.distance(attacker.cell, victim.cell) == 1}
	for u: Unit in units:
		if u.side == victim.side and _can_react(u, window, true):
			_windows.append(window)
			return

## Sets the windows going. It runs alongside whatever called it, which waits on input_locked() or reactions_done.
func _run_windows() -> void:
	windows_active = true
	var owner := _turn_unit
	await _drain_windows()
	_windows.clear()
	windows_active = false
	reactions_done.emit()
	if state != State.ENDED and owner != null and owner == current and not owner.is_alive():
		end_turn()

## Newest first, so a reaction that reaches a new threshold opens its window before the other side answers the last one.
## The hit unit's side answers with a defensive instant, then the attacker's side with one of the window's type.
func _drain_windows() -> void:
	while not _windows.is_empty() and state != State.ENDED:
		var window: Dictionary = _windows.pop_back()
		await _settle()
		var hit: bool = window.get("kind", &"") != &""   # a hit or adjacency window: only that unit's side answers
		if not hit:
			reaction_window.emit(window["victim"], int(window["stacks"]))
		for defending: bool in ([true] if hit else [true, false]):
			if state == State.ENDED:
				return
			await _offer_side(window, defending)
			await _settle()
			await _drain_windows()

## One unit on this side may react. Backing out without walking or casting lets another be picked.
func _offer_side(window: Dictionary, defending: bool) -> void:
	var side: int = window["victim"].side if defending else window["attacker"].side
	while state != State.ENDED:
		var candidates: Array[Unit] = []
		for u: Unit in units:
			if u.side == side and _can_react(u, window, defending):
				candidates.append(u)
		if candidates.is_empty():
			return
		var pick: Dictionary = await _pick_reactor(candidates, window, defending)
		if pick.is_empty() or state == State.ENDED or not _can_react(pick["unit"], window, defending):
			return
		if await _run_reaction(pick["unit"], pick["plan"], window, defending):
			return

## The attack on screen and its log finish before anything else happens.
func _settle() -> void:
	if presenting:
		await presentation_finished
	while log_gate.is_valid() and log_gate.call() and tree != null and state != State.ENDED:
		await tree.process_frame

func _can_react(u: Unit, window: Dictionary, defending: bool) -> bool:
	if u == window["attacker"] or u == _turn_unit or u.reacted or not u.is_alive() or u.is_down() or is_charging(u):
		return false
	if u.has_status(Tuning.EFFECT_TIER3[Unit.StatusCategory.PHYSICAL]) or u.status_in(&"flat_footed") == &"flat_footed_2" or u.status_in(&"rattled") == &"rattled_3":
		return false
	if channels.has(u) and not u.abilities.any(func(a: Ability) -> bool: return a.get("bound") == true and a.instant):   # a channeler reacts only with a Bound Instant
		return false
	if window.get("kind", &"") != &"":
		return u.ready_retaliation(window) != null
	return u.ready_instant(defending, window["physical"]) != null

## -> {unit, plan}, or {} for nobody. A player picks from the map or the prompt, with `plan` left empty. The AI takes the best it can pay for in full.
func _pick_reactor(candidates: Array[Unit], window: Dictionary, defending: bool) -> Dictionary:
	var side: int = candidates[0].side
	if side != Unit.Side.ENEMY and not reaction_decider.is_valid():
		if tree == null:
			return {}
		instant_prompt.emit(candidates, window["victim"], int(window["stacks"]), defending, window["physical"])
		var picked: Unit = await reaction_picked
		return {"unit": picked, "plan": {}} if picked != null else {}
	var best := {}
	for u: Unit in candidates:
		if side != Unit.Side.ENEMY and not bool(reaction_decider.call(u, window["victim"])):
			continue
		var kind: StringName = window.get("kind", &"")
		var plan: Dictionary = _retaliation_plan(u, window) if kind in [&"hit", &"closing", &"assist"] else (_slip_plan(u, window) if kind == &"adjacent" else AiBrain.plan_reaction(self, u, defending, window["physical"]))
		if not plan.is_empty() and (best.is_empty() or float(plan["score"]) > float(best["plan"]["score"])):
			best = {"unit": u, "plan": plan}
	return best

## The AI's answer to a hit window: its retaliation at the attacker, from where it stands. {} when it can't reach.
func _retaliation_plan(u: Unit, window: Dictionary) -> Dictionary:
	var a := u.ready_retaliation(window)
	var attacker: Unit = window["attacker"]
	if a == null or not attacker.is_alive() or not Rules.legal_aim(u, a, u.cell, attacker.cell):
		return {}
	return {"cell": u.cell, "ability": a, "aim": attacker.cell, "score": 1.0}

func pick_reactor(u: Unit) -> void:
	reaction_picked.emit(u)

## Lets the unit act. `current` is the reactor until it is done, and goes back after. -> whether it did anything.
func _run_reaction(reactor: Unit, plan: Dictionary, window: Dictionary, defending: bool) -> bool:
	var by_ai := not plan.is_empty()
	var back_to := current
	var outer_reactor := reacting
	reactor.ap -= Tuning.REACTION_AP
	reactor.reacted = true
	reactor.reacting = true
	reactor.react_defending = defending
	reactor.react_physical = window["physical"]
	reactor.react_kind = window.get("kind", &"")
	reactor.react_attacker = window["attacker"]
	reactor.moved = false
	reactor.stride = 0.0
	reacting = reactor
	current = reactor
	_undo = {}
	_reaction_acted = false
	_set_state(State.WAIT_INPUT)
	log_message.emit("%s reacts (-%s AP)" % [reactor.unit_name, ap_str(Tuning.REACTION_AP)])
	resources_changed.emit()
	reaction_started.emit(reactor)
	if by_ai:
		await _ai_react(reactor, plan)
	else:
		await _reaction_over
	var did := by_ai or _reaction_acted or reactor.moved
	# Backed out without walking or casting: the activation comes back.
	if not did:
		reactor.ap += Tuning.REACTION_AP
		reactor.reacted = false
	reactor.reacting = false
	reactor.react_kind = &""
	reactor.react_attacker = null
	reacting = outer_reactor
	current = back_to
	_undo = {}
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
		resources_changed.emit()
	reaction_ended.emit(reactor)
	return did

## Walks if the plan says to, then casts. Refuses quietly if the walk changed anything.
func _ai_react(unit: Unit, plan: Dictionary) -> void:
	await _pace(AI_DELAY)
	if plan["cell"] != unit.cell:
		await move_unit(unit, plan["cell"])
		if state == State.ENDED or not unit.is_alive():
			return
		await _settle()
	var ability: Ability = plan["ability"]
	var target := unit_at(plan["aim"])
	if not unit.can_use(ability) or (target == null and ability.get("aims_tile") != true):
		return
	if target == null:   # Slip the Net: a tile, no lineup
		use_ability(unit, ability, plan["aim"])
		return
	attack_lineup.emit(unit, target, ability)
	await _pace(AI_LINEUP_PAUSE)
	if state == State.ENDED or not unit.is_alive():
		attack_lineup_ended.emit()
		return
	use_ability(unit, ability, plan["aim"])
	if not presenting:
		attack_lineup_ended.emit()

func _can_opportunity_attack(reactor: Unit, mover: Unit, from_cell: Vector2i, to_cell: Vector2i) -> bool:
	if reactor == mover or not reactor.is_alive() or reactor.side == mover.side:
		return false
	if mover.has_status(Tuning.STATUS_CONCEALED) or reactor.status_in(&"flat_footed") != &"" or channels.has(reactor):
		return false   # Concealed walks free; Flat-Footed makes none; a channeler can't strike
	var melee := _opp_ability(reactor)
	if melee == null or is_charging(reactor) or not (reactor.can_afford(ItemEffects.opportunity_cost(reactor)) or int(reactor.guards.get(&"watch", 0)) > 0):
		return false
	if mover.free_walk or ItemEffects.passive(mover, &"no_opportunity") != null:
		return false
	if Grid.distance(reactor.cell, from_cell) == 1 and Grid.distance(reactor.cell, to_cell) > 1:
		return true
	if int(reactor.guards.get(&"watch", 0)) > 0 and Grid.distance(reactor.cell, from_cell) <= 2 and Grid.distance(reactor.cell, to_cell) > 2:
		return true   # Watchful Guard: up to 2 tiles away
	return WeaponVariants.provokes(reactor, from_cell, to_cell)

## The attack an opportunity uses: the plain melee attack, else what Gatekeeper's Chain lends.
func _opp_ability(u: Unit) -> Ability:
	var m := _melee_ability(u)
	return m if m != null else WeaponVariants.opportunity_ability(u)

func _melee_ability(u: Unit) -> Ability:
	for a in u.abilities:
		if a.range_tiles == 1 and a.slot_level == 0 and a.damage_dice != "":
			return a
	return null

func _ask_reaction(reactor: Unit, mover: Unit) -> bool:
	if reactor.side == Unit.Side.ENEMY:
		return true
	if oa_decider.is_valid():
		return bool(oa_decider.call(reactor, mover))
	reaction_prompt.emit(reactor, mover)
	var answer: bool = await reaction_answered
	return answer

# --- Abilities ---------------------------------------------------------------

## lock_on_unit only matters for charged abilities: lock onto the unit standing on `cell` (the
## cast follows it) instead of the tile.
func use_ability(user: Unit, ability: Ability, cell: Vector2i, lock_on_unit: bool = false, plan: SpellPlan = null, dir := Vector2i.ZERO) -> bool:
	if (state != State.WAIT_INPUT and state != State.TARGETING) or input_locked():
		return false
	if user == null or ability == null or is_charging(user):
		log_message.emit("Can't use that ability right now")
		return false
	if user.reacting and not user.instant_fits(ability, user.react_defending, user.react_physical):
		log_message.emit("That doesn't fit this reaction")
		return false
	if not (ability is Opportunities.Action) and not user.can_use(ability):
		if user.can_afford(user.ap_cost_of(ability)):
			log_message.emit("Not ready: %s needs %d Energy, %s has %d" % [ability.display_name, ability.energy_cost, user.unit_name, user.energy_held()])
		else:
			log_message.emit("Not enough AP: %s needs %s, %s has %s" % [ability.display_name, ap_str(ability.ap_cost), user.unit_name, ap_str(user.ap)])
		return false
	if ability is SpellDef:
		return _use_spell(user, ability, plan)
	if user.reacting and user.react_kind in [&"hit", &"closing", &"assist"] and unit_at(cell) != user.react_attacker:
		log_message.emit("%s can only answer %s" % [user.unit_name, user.react_attacker.unit_name if user.react_attacker != null else "the attacker"])
		return false
	if user.status_in(&"suppressed") == &"suppressed_3" and ability.damage_dice != "" and ability.get("heals") != true:
		log_message.emit("%s is Suppressed III: it can't attack" % user.unit_name)
		return false
	if user.status_in(&"rattled") == &"rattled_3" and ability.instant:
		log_message.emit("%s is Rattled III: no Instants" % user.unit_name)
		return false
	var forced := _challenged_only(user)
	if forced != null and ability.damage_dice != "" and ability.get("heals") != true and not victims_at(user, ability, cell).has(forced):
		log_message.emit("%s is Challenged III: it can attack only %s" % [user.unit_name, forced.unit_name])
		return false
	var skill_t := skill_tier(ability)
	if skill_t > 1 and not (user.can_afford(user.ap_cost_of(ability, skill_t)) and user.can_pay_energy(ability, skill_t)):
		log_message.emit("Not enough Energy for %s at Tier %d: needs %d, %s has %d" % [ability.display_name, skill_t, user.energy_cost_of(ability, skill_t), user.unit_name, user.energy_held()])
		return false
	if user.reacting and user.react_kind == &"adjacent" and ability.get("moves_user") != &"to_tile":
		return false
	if ability.get("bound") == true and own_ground(user).is_empty():
		log_message.emit("%s needs your channeled ground" % ability.display_name)
		return false
	if ability.get("needs_on_ice") == true and not own_ice(user).has(unit_at(cell).cell if unit_at(cell) != null else Vector2i(-999, -999)):
		log_message.emit("The target must stand on your ice")
		return false
	if ability.get("aim_own_ice") == true and not own_ice(user).has(cell):
		log_message.emit("Aim at a tile of your ice")
		return false
	if ability.get("needs_wet") == true and not ability.is_charged() and (unit_at(cell) == null or not unit_at(cell).has_status(Tuning.STATUS_WET)):
		log_message.emit("The target must be Wet I")
		return false
	if ability.get("needs_in_water") == true and not _in_own_water(user, unit_at(cell)):
		log_message.emit("The target must stand in your water")
		return false
	_aim_dir = dir
	_aim_cell = cell
	if ability.get("fire") == true and user.has_status(Tuning.STATUS_BURNT_OUT):
		log_message.emit("%s is burnt out: no fire this turn" % user.unit_name)
		return false
	if ability.get("needs_in_grove") == true and (unit_at(cell) == null or not own_grove(user).has(unit_at(cell).cell)):
		log_message.emit("The target must stand in your Grove")
		return false
	_empower_pay = -1
	if user.has_status(Tuning.STATUS_EMPOWERED) and ability is SkillDef and skill_t < int(ability.get("max_tier")):
		_empower_pay = skill_t   # Empower: one tier higher, at the cost of its own
		ability = (ability as SkillDef).at_tier(skill_t + 1)
		user.statuses.erase(Tuning.STATUS_EMPOWERED)
		log_message.emit("%s's %s is empowered to Tier %d" % [user.unit_name, ability.display_name, skill_t + 1])
	if ability.get("needs_on_rubble") == true and (unit_at(cell) == null or field.surface_at(cell) != &"rubble"):
		log_message.emit("The target must stand on rubble")
		return false
	if ability.get("aim_own_stone") == true and not own_stone(user).has(cell):
		log_message.emit("Aim at a tile of your stone")
		return false
	if ability.get("aim_own_brambles") == true and not own_brambles(user).has(cell):
		log_message.emit("Aim at a tile of your brambles")
		return false
	if ability.get("needs_restrained") == true and (unit_at(cell) == null or not unit_at(cell).is_restrained()):
		log_message.emit("The target must be Restrained")
		return false
	if ability.get("aim_own_fire") == true and not own_fire(user).has(cell):
		log_message.emit("Aim at a tile of your fire")
		return false
	if ability.get("needs_facing") == true and (unit_at(cell) == null or not unit_at(cell).faces(user.cell)):
		log_message.emit("The target must be facing you")
		return false
	if ability.get("shatters") == true and field.surface_at(cell) != &"ice":
		log_message.emit("Aim at an ice tile")
		return false
	if channels.has(user) and not (ability is Opportunities.Action) and ability.get("moves_user") in [null, &""] and ability.get("bound") != true:
		_end_channel(user, "lets the Smoke go")   # acting lets the channel go first; moving, like walking, keeps it
	if int(ability.get("stride_needed") if ability.get("stride_needed") != null else 0) > user.stride_walked():
		log_message.emit("%s needs a Stride of %d (%d so far)" % [ability.display_name, int(ability.get("stride_needed")), user.stride_walked()])
		return false
	if int(ability.get("spread_needed") if ability.get("spread_needed") != null else 0) > user.spread_count():
		log_message.emit("%s needs a Spread of %d (%d so far)" % [ability.display_name, int(ability.get("spread_needed")), user.spread_count()])
		return false
	if ability.get("lightning") == true:
		user.item_state[&"lightning_cast"] = true   # no Charge this turn
	if ability is SkillDef and ability.get("board_object") != &"":
		return _use_board_skill(user, ability, cell, skill_t)
	if ability is SkillDef and not (ability.get("tremor_kind") in [&"", &"stomp", &"crag", &"settle"]):
		return _use_tremor(user, ability, cell, skill_t)
	if ability is SkillDef and ability.get("wind") != &"":
		return _use_wind_skill(user, ability, cell, dir, skill_t)
	if ability is SkillDef and (ability.get("moves_user") != &"" or ability.get("tempo") != &""):
		return _use_move_skill(user, ability, cell, skill_t)
	if ability is Opportunities.Action:
		if Opportunities.MOVE_OPS.has(ability.op):
			return _use_move_action(user, ability, cell)
		return _use_rescue(user, ability, cell) if ability.op == &"rescue" else _use_opportunity(user, ability, cell)
	if ability.item_effect != &"":
		return ItemEffects.run_active(self, user, ability, cell)
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	if ability.is_charged():
		return _commit_cast(user, ability, cell, lock_on_unit)
	var victims := victims_at(user, ability, cell)
	if victims.is_empty() and ability.get("aims_tile") != true:
		log_message.emit("No valid target there")
		return false
	var landing := Vector2i(-999, -999)
	var start := user.cell
	if ability.get("leaps") == true:
		_leap_bonus = int(ability.get("leap_bonus"))
		_leap_reach = int(ability.get("leap_reach"))
		landing = _leap_tile(user, cell)
		_leap_bonus = 0
		_leap_reach = 0
		if landing.x == -999:
			log_message.emit("No free tile to land on")
			return false
	victims = _guard_the_target(user, ability, cell, victims)   # Vigil steps in, Shield Wall swaps in
	var tier := skill_tier(ability)
	user.spend(ability, tier if _empower_pay < 0 else _empower_pay)
	if ability.get("roots_user") == true:
		user.item_state[&"no_walk"] = true
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name] if tier <= 1 else "%s uses %s (Tier %d)" % [user.unit_name, ability.display_name, tier])
	if landing.x != -999 and landing != user.cell:
		_leap(user, landing)
	WeaponVariants.on_committed(self, user, ability, cell)
	var scales := {}
	if int(ability.get("arc_jumps") if ability.get("arc_jumps") != null else 0) > 0:
		for i in range(1, victims.size()):
			scales[victims[i]] = 0.5   # Arc Jump: each jump for half
	ability = _stepped_for_use(user, ability, cell)
	if ability.get("sightline") == true:
		for i in range(1, victims.size()):
			scales[victims[i]] = float(ability.get("line_share"))
	var share := float(ability.get("ricochet") if ability.get("ricochet") != null else 0.0)
	if share > 0.0 and victims.size() == 1:   # Ricochet Shot: the nearest other enemy within 3 of the target
		var bounce := _nearest_enemy_to(user, victims[0], 3)
		if bounce != null:
			victims = victims + [bounce]
			scales[bounce] = share
	_resolve(user, ability, victims, cell, "", scales, tier)
	for _again in range(1, int(ability.get("shots") if ability.get("shots") != null else 1)):   # Double Nock
		if state != State.ENDED and not victims.is_empty() and (victims[0] as Unit).is_alive():
			_resolve(user, ability, [victims[0]], cell, "", {}, tier)
	_set_guard(user, ability, victims)
	_after_deadeye(user, ability, victims)
	_after_thunder(user, ability, victims)
	_after_skirmish(user, ability, victims)
	if ability.get("returns") == true and user.is_alive() and user.cell != start and unit_at(start) == null and down_at(start) == null:
		_leap(user, start)   # Pendulum: back to where it started, free
	if int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) > 0:
		_start_channel(user, ability, cell)
	# A reacting user's window runner still owns current: it restores the state when the reaction closes.
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	check_end()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	return true

## Charged spell: the TILE is locked now, any in-range tile is legal (even empty), and the
## AP is spent now and never refunded. Nothing is rolled until resolution.
func _commit_cast(user: Unit, ability: Ability, cell: Vector2i, lock_on_unit: bool = false, plan: SpellPlan = null) -> bool:
	if not grid.can_aim_at(cell):
		log_message.emit("No valid target there")
		return false
	var locked_unit: Unit = null
	if lock_on_unit:
		locked_unit = unit_at(cell)
		if locked_unit == null:
			log_message.emit("No unit there to lock onto")
			return false
	user.spend(ability, plan.tier if plan != null else (skill_tier(ability) if _empower_pay < 0 else _empower_pay))
	var cast := PendingCast.new()
	cast.caster = user
	cast.ability = ability
	cast.cell = cell
	cast.ticks_left = user.charge_ticks_for(ability) + WeaponVariants.extra_ticks(user, ability)
	_cast_counter += 1
	cast.order = _cast_counter
	cast.target = locked_unit
	cast.plan = plan
	pending_casts.append(cast)
	cast_started.emit(cast)
	WeaponVariants.on_committed(self, user, ability, cell)
	var on_text := "" if locked_unit == null else " on %s" % locked_unit.unit_name
	log_message.emit("%s begins casting %s%s (resolves in %d ticks)" % [user.unit_name, ability.display_name, on_text, cast.ticks_left])
	_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

func _tick_casts() -> void:
	if pending_casts.is_empty():
		return
	for c in pending_casts:
		c.ticks_left -= 1
	for c in pending_casts.duplicate():
		if state == State.ENDED:
			return
		if c.ticks_left <= 0 and pending_casts.has(c):
			_resolve_cast(c)

## Victims are whoever is on the locked tile (or in its radius) NOW; rolls happen NOW.
func _resolve_cast(cast: PendingCast) -> void:
	pending_casts.erase(cast)
	var scales: Dictionary = {}
	var focus := cast.cell
	var victims: Array
	if cast.plan != null:
		var result := spell_result(cast.caster, cast.ability, cast.plan)
		victims = result.units()
		scales = result.scales()
		if not victims.is_empty():
			focus = victims[0].cell
	else:
		victims = victims_at(cast.caster, cast.ability, cast.cell)
	if victims.is_empty():
		log_message.emit("%s fizzles" % cast.ability.display_name)
		cast_cancelled.emit(cast, "fizzle")
		_leave_ground(cast.caster, cast.ability, cast.cell)
		_aim_cell = cast.cell
		_after_fire(cast.caster, cast.ability, victims)   # Cinder Rain still lights its oil and brambles
	else:
		ability_used.emit(cast.caster, cast.ability, cast.cell)
		log_message.emit("%s's %s resolves" % [cast.caster.unit_name, cast.ability.display_name])
		cast_resolved.emit(cast)
		_resolve(cast.caster, cast.ability, victims, focus, "cast", scales, cast.plan.tier if cast.plan != null else skill_tier(cast.ability))
		_aim_cell = cast.cell
		_after_radiance(cast.caster, cast.ability, victims)   # a charged Firebrand spell's light, as it lands
		_after_fire(cast.caster, cast.ability, victims)
		_after_mend(cast.caster, cast.ability, victims)
		_after_thorn(cast.caster, cast.ability, victims)
		_after_tremor(cast.caster, cast.ability, victims)
	resources_changed.emit()
	check_end()

## Casts locked onto a unit follow it: their cell is always where the unit stands.
func _sync_follow_casts(mover: Unit) -> void:
	for c in pending_casts:
		if c.target == mover:
			c.cell = mover.cell
			if c.plan != null:
				c.plan.cell = mover.cell

## A cast locked onto a unit that dies has nothing to hit: cancelled, AP not refunded.
func _cancel_casts_targeting(target: Unit) -> void:
	for c in pending_casts.duplicate():
		if c.target == target:
			pending_casts.erase(c)
			log_message.emit("%s's %s loses its target and is cancelled" % [c.caster.unit_name, c.ability.display_name])
			cast_cancelled.emit(c, "target died")

func _cancel_casts_of(caster: Unit) -> void:
	for c in pending_casts.duplicate():
		if c.caster == caster:
			pending_casts.erase(c)
			log_message.emit("%s's %s is cancelled" % [caster.unit_name, c.ability.display_name])
			cast_cancelled.emit(c, "caster died")

## `scales` (unit -> multiplier) lets one roll deal different fractions to different victims
## (echoes, bounces, shockwaves). Missing unit = 1.0.
## The enemy an action is aimed at: the one on the aimed tile, else the first enemy it hits.
func _primary_target(user: Unit, victims: Array, cell: Vector2i) -> Unit:
	var on_tile := unit_at(cell)
	if on_tile != null and on_tile.side != user.side and victims.has(on_tile):
		return on_tile
	for v: Unit in victims:
		if v.side != user.side:
			return v
	return null

func _resolve(user: Unit, ability: Ability, victims: Array, cell: Vector2i, tag: String = "", scales: Dictionary = {}, tier := 1) -> void:
	_victim_count = victims.size()
	if ability.get("swaps") == true:
		_swap(user, ability, victims, cell, tag)
		return
	user.face_toward(cell)
	var results: Array = []
	var yielder: Unit = null
	var killed := false
	# Non-attack abilities roll damage once for everyone.
	var shared := 0
	var shared_parts := {}
	if ability.roll != Ability.Roll.ATTACK and ability.damage_dice != "":
		shared_parts = Rules.roll_damage_parts(rng, ability, false, user)
		shared = int(shared_parts["total"])
	var shared_stepped := shared + Rules.step_gain(rng, ability) if ability.roll != Ability.Roll.ATTACK else 0   # for victims the weapon's condition applies to
	var best_tier := 0
	var main := tag != "cleave" and tag != "echo"   # the unit's own action: only it builds item stacks
	var outer_tag := WeaponVariants.tag_now
	WeaponVariants.tag_now = tag
	var primary := _primary_target(user, victims, cell)   # one action counts once for item counters
	var focused := user.has_status(Tuning.STATUS_TIDAL_FOCUS) and ability.damage_type == Ability.DamageType.MAGICAL and ability.damage_dice != ""
	if ability.damage_dice != "" and ability.get("heals") != true:
		user.statuses.erase(Tuning.STATUS_CONCEALED)   # attacking ends Concealed
	for v: Unit in victims:
		if v.is_down():
			results.append(_hit_down(user, v, ability))
			continue
		if not v.is_alive():
			continue
		if ability.get("heals") == true:
			results.append(_heal(user, v, ability, roundi(shared * float(scales.get(v, 1.0)))))   # Mend Chain's jumps take a share
			continue
		var info: Dictionary = {}
		var amount := 0
		var scale := float(scales.get(v, 1.0))
		var base := 0
		if ability.roll != Ability.Roll.ATTACK:
			base = shared_stepped if Rules.weapon_condition(user, v, ability, units) != "" else shared
			base = roundi(base * Rules.matchup_mult(user, v, ability))
		match ability.roll:
			Ability.Roll.ATTACK:
				var mode := Rules.get_roll_mode(user, v, ability, units)
				info = Rules.attack_roll(rng, user, v, ability, mode)
				info["mode"] = mode
				if int(v.guards.get(&"ward", 0)) > 0 and user.faces(v.cell) and Grid.distance(user.cell, v.cell) == 1:
					v.guards[&"ward"] = int(v.guards[&"ward"]) - 1   # Radiant Ward: this attack used one
				if int(v.guards.get(&"evade", 0)) > 0 and Grid.distance(user.cell, v.cell) == 1:
					v.guards[&"evade"] = int(v.guards[&"evade"]) - 1   # Evade: this melee attack used one
				if ability.get("exploit") == true and info.get("hit", false) and (v.has_status(&"exposed") or v.has_status(&"restrained")) and not user.item_state.has(&"exploit_used"):
					user.item_state[&"exploit_used"] = true
					user.ap = minf(user.ap + 1.0, user.max_ap)
					log_message.emit("%s exploits the opening: 1 AP back" % user.unit_name)
				amount = roundi(int(info["damage"]) * scale)
			Ability.Roll.SAVE:
				info = Rules.save_throw(rng, user, v, ability, Rules.save_mode(user, v, ability, units))
				info["mode"] = Rules.save_mode(user, v, ability, units)
				info["parts"] = shared_parts
				amount = Rules.save_damage(roundi(base * scale), info["success"])
			Ability.Roll.AUTO:
				amount = roundi(base * scale)
				info["parts"] = shared_parts
		if ability is SkillDef and ability.damage_dice == "":
			amount = 0   # a control skill deals no damage: no stat or grade bonus either
		var aim_max := int(ability.get("quarry_max") if ability.get("quarry_max") != null else 0)
		if aim_max > 0 and amount > 0 and v == user.item_state.get(&"quarry") and not user.moved:   # Unbroken Aim
			amount += mini(int(user.item_state.get(&"quarry_streak", 0)) * 2, aim_max)
		amount = _frost_mods(user, v, ability, amount)
		amount = _radiant_mods(user, v, ability, amount)
		amount = _fire_mods(user, v, ability, amount)
		amount = _thorn_mods(user, v, ability, amount)
		amount = _tremor_mods(user, v, ability, amount)
		var pollen := int(user.item_state.get(&"pollen", 0))
		if pollen > 0 and user.has_status(Tuning.STATUS_POLLEN) and amount > 0 and v.side != user.side:
			user.statuses.erase(Tuning.STATUS_POLLEN)   # Pollen Lift: this hit is steps up
			for _s in pollen:
				amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
		var hound := int(ability.get("hound_tiles") if ability.get("hound_tiles") != null else 0)
		if hound > 0 and amount > 0 and v.stride_walked() >= hound:   # Hound: one die step up
			amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
		var res_max := int(ability.get("fracture_bonus_max") if ability.get("fracture_bonus_max") != null else 0)
		if res_max > 0 and v.side != user.side and amount > 0:   # Resonance: +2 per Fracture, none spent
			amount += mini(v.fracture_stacks * 2, res_max)
		var part := float(ability.get("damage_scale") if ability.get("damage_scale") != null else 1.0)
		if part < 1.0:
			amount = roundi(amount * part)   # Nick, Pinwheel
		var speed_max := int(ability.get("stride_bonus_max") if ability.get("stride_bonus_max") != null else 0)
		if speed_max > 0 and amount > 0:
			amount += mini(user.stride_walked(), speed_max)   # Build Speed
		var seam := float(ability.get("seam_max") if ability.get("seam_max") != null else 0.0)
		if seam > 0.0 and v.max_physical_armor > 0:   # Seam Strike: +1% for each 2% of its Armor gone
			var gone := 1.0 - float(v.physical_armor) / float(v.max_physical_armor)
			amount = roundi(amount * (1.0 + minf(gone * 0.5, seam)))
		if float(ability.get("still_bonus") if ability.get("still_bonus") != null else 0.0) > 0.0 and not user.moved:
			amount = roundi(amount * (1.0 + float(ability.get("still_bonus"))))   # Counter Cut: it hasn't moved
		var rider_vs: Variant = ability.get("vs_status")
		if rider_vs != null and rider_vs != &"" and v.has_status(rider_vs):
			amount = roundi(amount * float(ability.get("vs_status_mult")))
		info["stat_name"] = String(Ability.Stat.keys()[ability.stat])
		amount = WeaponVariants.damage(self, user, v, ability, amount, scale, tier)
		amount = WeaponVariants.incoming(self, user, v, ability, amount)
		var cover: Array = WeaponVariants.guard(self, user, v, ability) if amount > 0 else []
		if not cover.is_empty():
			var share := roundi(amount * float(cover[1]))
			amount -= share
			log_message.emit("%s takes %d of the blow for %s" % [cover[0].unit_name, share, v.unit_name])
			results.append(_apply_damage(user, cover[0], share, {}, ability.damage_type))
			results.append_array(WeaponVariants.guard_push(self, cover[0], user))
		if ability.get("armor_only") == true:
			amount = mini(amount, v.physical_armor)   # Sunder Bolt: never past the Armor
		amount = _intercept(user, v, amount)
		var hp_before := v.hp
		if ability.get("fracture_physical") == true:
			info["fracture_physical"] = true   # Tremor: physical, but it builds Fracture
		results.append(_apply_damage(user, v, amount, info, Ability.DamageType.PHYSICAL if ability.get("hits_armor") == true else ability.damage_type))
		var hit_row: Dictionary = results[-1]
		if v.side != user.side and (hit_row.get("died", false) or hit_row.get("downed", false)):
			results.append_array(WeaponVariants.spill(self, user, v, ability, int(hit_row["report"].get("to_core", 0)) - hp_before))
		var dealt := int(hit_row["amount"])   # an item on the victim may have taken some off
		if v.side != user.side and dealt > 0:   # the Quarry: the enemy it damaged last; Unbroken Aim's streak grows on it
			if user.item_state.get(&"quarry") != v:
				user.item_state[&"quarry"] = v
				user.item_state[&"quarry_streak"] = 0
			if aim_max > 0:
				user.item_state[&"quarry_streak"] = int(user.item_state.get(&"quarry_streak", 0)) + 1
		if v.side != user.side and info.get("hit", true) and not info.get("success", false) and v.is_alive():
			var delay := int(ability.get("delays_charge") if ability.get("delays_charge") != null else 0)
			var cast := pending_cast_of(v)
			if delay > 0 and cast != null:   # Snap Interrupt
				cast.ticks_left += delay
				log_message.emit("%s's charge is thrown off: %d ticks later" % [v.unit_name, delay])
			var more := int(ability.get("adds_shred") if ability.get("adds_shred") != null else 0)
			if more > 0 and (ability.damage_type == Ability.DamageType.MAGICAL or ability.get("fracture_physical") == true) and ability.get("shreds_armor") != true:
				v.fracture_stacks = mini(v.fracture_stacks + more, Tuning.MAX_STACKS)   # Sheet Lightning
			elif more > 0:
				v.add_shred(more)   # Nick, Needle Rain
			var spread: Array = user.item_state.get_or_add(&"spread", [])
			if not spread.has(v):
				if ability.get("spread_refund") == true and not user.item_state.has(&"prey_used"):
					user.item_state[&"prey_used"] = true
					user.ap = minf(user.ap + 1.0, user.max_ap)
					log_message.emit("%s turns on new prey: 1 AP back" % user.unit_name)
				spread.append(v)
		if dealt > 0 and v.side != user.side and user.has_status(Tuning.STATUS_ARCING) and WeaponVariants.is_weapon_attack(user, ability):
			_arc_through_water(user, v, dealt)   # Borrowed Lightning
		if dealt > 0 and v.side != user.side and user.has_status(Tuning.STATUS_SIPHON) and v.has_status(Tuning.STATUS_WET):
			_siphon(user, dealt)
		if dealt > 0 and v.side != user.side and user.has_status(Tuning.STATUS_LIFEBOND):
			_heal_hp(user, int(user.item_state.get(&"lifebond", 1)))   # Lifebond
		if ability.get("contagion") == true and v.is_alive() and v.side != user.side:
			v.item_state[&"contagion"] = user   # Contagion: until its next turn
		_contagion_check(v)
		var regain := int(ability.get("armor_from_damage") if ability.get("armor_from_damage") != null else 0)
		if regain > 0 and dealt > 0 and v.side != user.side:   # Bastion Blow
			var back := mini(mini(dealt / 2, regain), user.max_physical_armor - user.physical_armor)
			if back > 0:
				user.physical_armor += back
				log_message.emit("%s restores %d Armor" % [user.unit_name, back])
		if main and tag != "reaction" and not user.reacting and v.side != user.side and dealt > 0 and v.is_alive() and not info.get("success", false):
			_note_hit(user, v, ability)
		_note_crossing(user, v, hit_row, uses_shred(ability))
		if v.side != user.side and dealt > 0 and not info.get("success", false):
			results.append_array(ItemEffects.on_landed_hit(self, user, v, ability, int(hit_row["report"]["to_core"]), main, v == primary))
		if v.side != user.side and dealt > 0:
			results.append_array(WeaponVariants.on_hurt(self, user, v, ability, hit_row["report"]))
			if yielder == null:
				yielder = v
			killed = killed or not v.is_alive()
		if main:
			results.append_array(WeaponVariants.on_attacked(self, user, v, ability, dealt > 0 and not info.get("success", false) and info.get("hit", true), v == primary))
		_apply_skill_status(ability, v, info, user)
		_skill_riders(user, ability, v, info, hit_row, results)
		var rider: Variant = ability.get("apply_status")
		if rider != null and rider != &"":
			WeaponVariants.on_status(self, user, v, rider)
		var landed_tier := _consume_stacks(ability, v, info, hit_row, user)
		best_tier = maxi(best_tier, landed_tier)
		if landed_tier >= 2:
			for id: StringName in [Tuning.EFFECT_TIER2[0], Tuning.EFFECT_TIER2[1], Tuning.EFFECT_TIER3[0], Tuning.EFFECT_TIER3[1]]:
				WeaponVariants.on_status(self, user, v, id)
		if tag != "reaction" and int(Rules.form_of(user, ability).get("push", 0)) > 0 and info.get("hit", false) and v.is_alive():
			for _tile in int(Rules.form_of(user, ability).get("push", 0)) + ItemEffects.extra_push(user) + WeaponVariants.extra_push(user, ability):
				var bump := _push(user, v, hit_row)
				if not bump.is_empty():
					results.append(bump)
					break
				if not v.is_alive():
					break
		var spines := ItemEffects.reflect_row(self, user, v, ability, dealt)
		if not spines.is_empty():
			results.append(spines)
	WeaponVariants.tag_now = outer_tag
	if focused:
		user.statuses.erase(Tuning.STATUS_TIDAL_FOCUS)   # spent on this spell
	if Rules.form_of(user, ability).get("slip", false):
		user.free_walk = true
	if ability.get("consumes_stacks") == true:
		user.lengthen_cooldown(ability, Tuning.TIER_COOLDOWN_EXTRA[best_tier])
	if tag != "reaction" and _earn_energy(user, ability, yielder, killed, tier):
		for row: Dictionary in results:
			if row.get("unit") == yielder:
				row["energy_earned"] = user.energy_type   # for the director: the pip leaves this unit as this blow lands
				break
	results.append_array(_take_ruptures())
	if not results.is_empty():
		_undo = {}
		action_executed.emit(user, ability, cell, results, tag)
	elif tag == "":
		_undo = {}
		action_executed.emit(user, ability, cell, [], tag)   # a cast that hits nobody now (a channel, a wall): the cast still plays
	_leave_ground(user, ability, cell)
	ItemEffects.leave_spell_surface(self, user, ability, cell)
	if tag == "" or tag == "cast":   # a reaction, a cleave or an echo starts no more of them
		WeaponVariants.after_action(self, user, ability, victims, cell, tier)
	_resolve_opened = false
	if not _windows.is_empty() and not windows_active and state != State.ENDED:
		_resolve_opened = true
		_run_windows()

## At most one pip per turn, none while reacting. A hit from a skill that spent no Energy takes one from the first enemy it landed on, unless that enemy is Drained. A kill gives one anyway.
## True when a pip went into the Battery.
func _earn_energy(user: Unit, ability: Ability, yielder: Unit, killed: bool, tier: int) -> bool:
	if yielder == null or not user.is_alive() or user.reacting or user.earned_energy or not ability.earns_energy:
		return false
	var spent := ability.energy_cost_for_tier(tier) > 0
	if not killed and (spent or yielder.is_drained()):
		return false
	user.earned_energy = true
	if not killed:
		yielder.yielded += 1
		if yielder.is_drained():
			log_message.emit("%s is Drained" % yielder.unit_name)
	if user.add_energy():
		log_message.emit("%s gains %s Energy" % [user.unit_name, Energy.NAMES[user.energy_type]])
		return true
	log_message.emit("%s's Battery is full: Energy lost" % user.unit_name)
	WeaponVariants.on_pip_lost(user)
	return false

## A unit that falls holding enough Energy explodes, on friends and foes alike. The rows join whichever action caused it (_take_ruptures).
func _rupture(victim: Unit) -> void:
	var held := victim.energy_held()
	var type := victim.energy_type
	victim.battery.clear()
	victim.borrowed = -1
	if held < Tuning.RUPTURE_MIN_PIPS:
		return
	var big := held >= Tuning.RUPTURE_BIG_PIPS
	var radius := (Tuning.RUPTURE_BIG_RADIUS if big else Tuning.RUPTURE_RADIUS) + WeaponVariants.rupture_radius_bonus(victim)
	var dmg := Rules.roll_dice(rng, Tuning.RUPTURE_BIG_DICE if big else Tuning.RUPTURE_DICE)
	var damage_type := Ability.DamageType.MAGICAL if type == Energy.Type.ARCANE or type == Energy.Type.DIVINE else Ability.DamageType.PHYSICAL
	log_message.emit("%s's Battery ruptures!" % victim.unit_name)
	for u: Unit in units.duplicate():
		if u != victim and u.is_alive() and Grid.distance(u.cell, victim.cell) <= radius:
			var row := _apply_damage(null, u, dmg, {}, damage_type)
			row["tier_word"] = "RUPTURE"
			_rupture_rows.append(row)

func _on_ability_used(user: Unit, ability: Ability, _cell: Vector2i) -> void:
	ItemEffects.note_skill_used(self, user, ability)

func _take_ruptures() -> Array:
	var rows := _rupture_rows
	_rupture_rows = []
	return rows

## A mace's shove: one tile straight back, onto whatever ground is there. Blocked: PUSH_BUMP_DAMAGE instead, returned as its own result. The director slides the unit
## across after the blow, from result["pushed_from"].
func _push(user: Unit, victim: Unit, result: Dictionary) -> Dictionary:
	if _gust_cancels(user, victim):
		return {}
	if WeaponVariants.unpushable(victim):
		log_message.emit("%s is Braced and holds" % victim.unit_name)
		return {}
	if Rules.back_blocked(user, victim, units):
		log_message.emit("%s slams into what's behind it" % victim.unit_name)
		return _apply_damage(user, victim, ItemEffects.bump_damage(user), {}, Ability.DamageType.PHYSICAL)
	var gap := victim.cell - user.cell
	if gap.x != 0 and gap.y != 0:
		return {}
	if not result.has("pushed_from"):   # a push of several tiles slides from where it began
		result["pushed_from"] = victim.cell
		result["pushed_height"] = victim.height
	victim.cell += gap.clampi(-1, 1)
	victim.height = grid.height_at(victim.cell)
	_sync_follow_casts(victim)
	log_message.emit("%s is pushed back" % victim.unit_name)
	_enter_ground(victim)
	result["hp_after"] = victim.hp
	return {}

## SkillDef.consumes_stacks: a victim that survived and was not missed / did not save pays for the highest tier it has stacks for. -> the tier landed.
func _consume_stacks(ability: Ability, victim: Unit, info: Dictionary, result: Dictionary, user: Unit = null) -> int:
	if not victim.is_alive() or (info.has("hit") and not info["hit"]) or info.get("success", false):
		return 0
	if ability.get("spends_needed_stacks") == true:
		_spend_stacks(ability, victim, int(ability.get("needs_stacks")))
	if ability.get("consumes_stacks") != true or victim.has_status(Tuning.STATUS_STILL):
		return 0
	var table: Array = ability.get("stack_table") if ability.get("stack_table") != null else []
	if not table.is_empty():
		return _pay_stack_table(ability, table, victim, result, user)
	var physical := uses_shred(ability)
	var landed := victim.apply_cascading_status(Unit.StatusCategory.PHYSICAL if physical else Unit.StatusCategory.MAGICAL)
	result["tier_word"] = String(Tuning.EFFECT_NAMES[landed["effect"]]).to_upper()
	log_message.emit("%s: %s" % [victim.unit_name, Tuning.EFFECT_NAMES[landed["effect"]]] if int(landed["stacks_consumed"]) == 0
			else "%s: %s, %d stacks spent" % [victim.unit_name, Tuning.EFFECT_NAMES[landed["effect"]], int(landed["stacks_consumed"])])
	return int(landed["tier"])

## SkillDef.stack_table: spends every stack of the skill's type on `victim` and lands the status of the highest row the count
## reaches. Statuses land on enemies only; an ally keeps its stacks. -> the status tier landed, 0 for none.
func _pay_stack_table(ability: Ability, table: Array, victim: Unit, result: Dictionary, user: Unit) -> int:
	if user != null and victim.side == user.side:
		return 0
	var physical := uses_shred(ability)
	var stacks := victim.armor_shred_stacks if physical else victim.fracture_stacks
	var id: StringName = &""
	var turns := Tuning.PAYOFF_STATUS_TURNS
	for row: Array in table:
		if stacks >= int(row[0]):
			id = row[1]
			turns = int(row[2]) if row.size() > 2 else (Tuning.TIER3_TURNS if Tuning.status_tier_any(id) >= 3 else Tuning.PAYOFF_STATUS_TURNS)
	_spend_stacks(ability, victim, stacks)
	if id == &"":
		return 0
	if not _land_status(user, victim, id, turns):
		log_message.emit("%s: %d stacks spent, %s does nothing" % [victim.unit_name, stacks, Tuning.status_name(id)])
		return 0
	var landed := victim.status_in(Tuning.status_family(id)) if Tuning.status_family(id) != &"" else id   # a boss gets its version
	result["tier_word"] = Tuning.status_name(landed).to_upper()
	log_message.emit("%s: %s, %d stacks spent" % [victim.unit_name, Tuning.status_name(landed), stacks])
	return Tuning.status_tier_any(landed)

## True when `ability`'s stacks are Armor Shred: a physical skill, except Tremor's, which builds and spends Fracture.
static func uses_shred(ability: Ability) -> bool:
	return ability.damage_type == Ability.DamageType.PHYSICAL and ability.get("fracture_physical") != true

## Takes `count` Armor Shred (physical skill) or Fracture (magical, and Tremor) off `victim`, never below 0.
func _spend_stacks(ability: Ability, victim: Unit, count: int) -> void:
	if uses_shred(ability):
		victim.armor_shred_stacks = maxi(victim.armor_shred_stacks - count, 0)
	else:
		victim.fracture_stacks = maxi(victim.fracture_stacks - count, 0)

## SkillDef riders on an enemy that survived and was not missed / did not save: push, pull, SPD cut, Challenge.
func _skill_riders(user: Unit, ability: Ability, v: Unit, info: Dictionary, hit_row: Dictionary, results: Array) -> void:
	if not ability is SkillDef or v.side == user.side or not v.is_alive() or v.is_down():
		return
	if (info.has("hit") and not info["hit"]) or info.get("success", false):
		return
	var s := ability as SkillDef
	var left_from := v.cell
	for _tile in s.push_tiles:
		if WeaponVariants.unpushable(v):
			break
		if not s.push_bumps and Rules.back_blocked(user, v, units):
			break   # stops early, with no bump
		var bump := _push(user, v, hit_row)
		if not bump.is_empty():
			results.append(bump)
			break
		if not v.is_alive():
			break
	if s.pull_tiles > 0 and not _gust_cancels(user, v):
		WeaponVariants._pull(self, user, v, s.pull_tiles, results)
	if s.isolate_tiles > 0:
		_isolate(v, s.isolate_tiles, results)
	if s.drive_tiles > 0:
		_drive_back(v, s.drive_tiles, results)
	if s.scatter and v.cell != left_from and _free_tile(left_from):
		_leap(user, left_from)   # Scatter Kick: into the tile it left
		log_message.emit("%s steps in" % user.unit_name)
	if s.pivots:
		_pivot(user, v)
	if s.spd_down > 0:
		WeaponVariants._slow_spd(v, s.spd_down)
	if s.challenges:
		WeaponVariants._challenge(self, user, [v], false)
		v.item_state[&"challenge_cut"] = 0.25

## Two tiles in one straight row or column, with nothing between them but open ground.
func _clear_line(a: Vector2i, b: Vector2i) -> bool:
	if a == b or (a.x != b.x and a.y != b.y):
		return false
	var step := (b - a).clampi(-1, 1)
	var c := a + step
	while c != b:
		if not grid.has_tile(c) or grid.walls.has(c) or unit_at(c) != null or down_at(c) != null:
			return false
		c += step
	return true

## Take the Place: the user and the ally trade tiles. No opportunity attacks: nobody walks.
func _swap(user: Unit, ability: Ability, victims: Array, cell: Vector2i, tag: String) -> void:
	if victims.is_empty():
		return
	var mate: Unit = victims[0]
	var from := user.cell
	var from_h := user.height
	var mate_h := mate.height
	user.cell = mate.cell
	user.height = grid.height_at(user.cell)
	mate.cell = from
	mate.height = grid.height_at(from)
	user.moved = true
	_sync_follow_casts(user)
	_sync_follow_casts(mate)
	_enter_ground(user)
	_enter_ground(mate)
	log_message.emit("%s takes %s's place" % [user.unit_name, mate.unit_name])
	_undo = {}
	var rows: Array = [
		{"unit": user, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": user.hp, "report": {}, "pushed_from": from, "pushed_height": from_h},
		{"unit": mate, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": mate.hp, "report": {}, "pushed_from": cell, "pushed_height": mate_h},
	]
	action_executed.emit(user, ability, cell, rows, tag)

## Pounce: the free tile next to the enemy on `cell` that is nearest the user, within Move - 1. The user's own tile if it is already next to it.
var _leap_bonus := 0   # the leaping skill's SkillDef.leap_bonus, while use_ability finds its landing
var _leap_reach := 0   # Pendulum's SkillDef.leap_reach, the same way

func _leap_tile(user: Unit, cell: Vector2i) -> Vector2i:
	if Grid.distance(user.cell, cell) == 1:
		return user.cell
	var reach := _leap_reach if _leap_reach > 0 else maxi(user.move_range + WeaponVariants.move_bonus(user) - 1 + _leap_bonus, 1)
	var best := Vector2i(-999, -999)
	for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
		var c := cell + d
		if not grid.has_tile(c) or grid.walls.has(c) or unit_at(c) != null or down_at(c) != null:
			continue
		if Grid.distance(user.cell, c) > reach:
			continue
		if best.x == -999 or Grid.distance(user.cell, c) < Grid.distance(user.cell, best):
			best = c
	return best

## Pounce: lands there at once, over units and gaps, drawing no opportunity attacks.
func _leap(user: Unit, to: Vector2i) -> void:
	user.cell = to
	user.height = grid.height_at(to)
	user.moved = true
	_sync_follow_casts(user)
	_enter_ground(user)
	log_message.emit("%s leaps in" % user.unit_name)

## SkillDef.apply_status: put the status on a victim that survived and was not missed / did not save.
# --- Tremor: Earthshaper and Quakebreaker (docs/decisions/combat/2026-11-12-tremor-rework.md) ---------------

var _victim_count := 0   # how many the skill under way hits (Crag Toss)
## Bedrock Knock: ring tile -> [owner, dice], while the ring stands.
var knock_tiles := {}

## `u`'s height: the map's, its surface's (thermal, raised, stone up), and Sunk.
func _height_of(u: Unit) -> int:
	var h := grid.height_at(u.cell) + int(Tuning.SURFACE_HEIGHT.get(field.surface_at(u.cell), 0))
	return h - int(Tuning.SUNK_LEVELS.get(u.status_in(&"sunk"), 0))

## The straight step from `from` toward `to` along its longer axis.
func _axis_dir(from: Vector2i, to: Vector2i) -> Vector2i:
	var d := to - from
	if d == Vector2i.ZERO:
		return Vector2i.ZERO
	return Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))

## The step from `from` toward `to`, diagonals allowed (Stone Stomp).
func _dir8(from: Vector2i, to: Vector2i) -> Vector2i:
	var d := to - from
	return Vector2i(signi(d.x), signi(d.y))

## The stone tiles `user` holds by channeling: Stone Wall's stone and Raise Ground's raised ground.
func own_stone(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return Tuning.STONE_GROUND.has(field.surface_at(c)))

## The Quakebreaker's tremor (Tremor Pulse's channel), the ground its Bound skills work from.
func own_tremor(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"tremor")

func _square(c: Vector2i, r: int) -> Array:
	var out: Array = []
	for x in range(-r, r + 1):
		for y in range(-r, r + 1):
			out.append(c + Vector2i(x, y))
	return out

## The tiles exactly `r` steps (Manhattan) from `c`.
func _ring(c: Vector2i, r: int) -> Array:
	if r <= 0:
		return [c]
	var out: Array = []
	for x in range(-r, r + 1):
		for y in range(-r, r + 1):
			if absi(x) + absi(y) == r:
				out.append(c + Vector2i(x, y))
	return out

func _open(c: Vector2i) -> bool:
	return grid.has_tile(c) and not grid.walls.has(c) and field.surface_at(c) != &"stone"

## The victims of a Tremor shape, or null.
func _tremor_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	if ability.get("tremor_kind") == &"stomp":   # Stone Stomp: a 1x3 line from the tile, straight or diagonal
		var d := _dir8(user.cell, cell)
		if d == Vector2i.ZERO:
			d = Vector2i(1, 0)
		var line := [cell, cell + d, cell + d * 2]
		return units.filter(func(u: Unit) -> bool: return u.is_alive() and line.has(u.cell) and not u.has_status(Tuning.STATUS_BURROWED))
	return null

## Crag Toss's lone-target bonus.
func _tremor_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if amount <= 0:
		return amount
	var bonus := String(ability.get("tremor_dice2") if ability.get("tremor_dice2") != null else "")
	if bonus != "" and ability.get("tremor_kind") == &"crag" and _victim_count == 1:
		amount += Rules.roll_dice(rng, bonus)   # it hit only one unit
	return amount

## After a plain Tremor skill: Stone Stomp's rubble, Shrapnel's broken stone, Settle Down, Hourglass Armor.
func _after_tremor(user: Unit, ability: Ability, victims: Array) -> void:
	if not ability is SkillDef:
		return
	var s := ability as SkillDef
	if s.tremor_kind == &"stomp":
		var d := _dir8(user.cell, _aim_cell)
		if d == Vector2i.ZERO:
			d = Vector2i(1, 0)
		field.apply(&"rubble", [_aim_cell, _aim_cell + d, _aim_cell + d * 2])
		_ground_changed()
	if s.aim_own_stone and s.tremor_kind == &"" and channels.has(user):   # Shrapnel: that tile breaks
		_break_stone(user, _aim_cell)
	if s.tremor_kind == &"settle":
		for v: Unit in victims:
			v.fracture_stacks = maxi(v.fracture_stacks - s.tremor_n, 0)
			log_message.emit("%s's footing settles" % v.unit_name)
	if s.apply_status == Tuning.STATUS_HOURGLASS:
		for v: Unit in victims:
			v.item_state[&"hourglass"] = s.tremor_n

func _break_stone(user: Unit, c: Vector2i) -> void:
	field.tiles.erase(c)
	if channels.has(user):
		channels[user] = (channels[user] as Array).filter(func(x: Vector2i) -> bool: return x != c)
		if (channels[user] as Array).is_empty():
			channels.erase(user)
	field.revision += 1
	_ground_changed()

## Tremor damage: physical, but it builds Fracture (Battle._apply_damage reads the flag).
func _tremor_hit(owner: Unit, v: Unit, amount: int) -> Dictionary:
	return _apply_damage(owner, v, amount, {"fracture_physical": true}, Ability.DamageType.PHYSICAL)

# Tick sequences: hits that land on their tiles at set ticks, shown on the board, with no roll. Step out to dodge.

func _stage(at: int, cells: Array, dice: String, mult := 1.0) -> Dictionary:
	return {"at": at, "cells": cells, "dice": dice, "mult": mult, "done": false}

## A stage with something to see on the board before it lands: a falling rock, a cairn, a rolling disc or slab. `moving`:
## only the next of these stages shows it (the one object travelling), else every one does.
func _prop(st: Dictionary, kind: StringName, cell: Vector2i, moving := false) -> Dictionary:
	st["prop"] = kind
	st["prop_cell"] = cell
	st["moving"] = moving
	return st

## What the board shows of Tremor's pending objects: [{kind, cell}] (CombatDirector.show_tremor draws a rune circle on each).
func tremor_props() -> Array:
	var out: Array = []
	for o: Dictionary in board_objects:
		match o["kind"]:
			&"seq":
				var shown_moving := false
				for st: Dictionary in o["stages"]:
					if st["done"] or not st.has("prop"):
						continue
					if st["moving"]:
						if shown_moving:
							continue
						shown_moving = true
					out.append({"kind": st["prop"], "cell": st["prop_cell"]})
			&"boulder":
				out.append({"kind": &"boulder", "cell": o["cell"], "id": o["id"]})
			&"dive":
				out.append({"kind": &"mound", "cell": o["cell"]})
	return out

## Countdowns over the tiles a Tremor sequence will hit: [{cell, text}] with the ticks left (Stage3D.set_cast_labels).
## A boulder shows the tiles it has rolled.
func tremor_marks() -> Array:
	var left := {}
	for o: Dictionary in board_objects:
		if o["kind"] == &"seq":
			for st: Dictionary in o["stages"]:
				if st["done"]:
					continue
				var t := int(st["at"]) - int(o["t"])
				for c: Vector2i in st["cells"]:
					if not left.has(c) or t < int(left[c]):
						left[c] = t
	var out: Array = []
	for c: Vector2i in left.keys():
		out.append({"cell": c, "text": str(maxi(int(left[c]), 0))})
	for o: Dictionary in board_objects:
		if o["kind"] == &"boulder":
			out.append({"cell": o["cell"], "text": "+%d" % int(o["rolled"])})
	return out

## Starts a sequence. A wave's hits fire the owner's wave Instants. Its tiles are remembered for Echo Quake.
func _start_sequence(owner: Unit, ability: Ability, stages: Array, wave: bool, remember := true) -> Dictionary:
	var o := {"kind": &"seq", "owner": owner, "ability": ability, "t": 0, "stages": stages, "wave": wave}
	board_objects.append(o)
	if remember:
		var cells: Array = []
		for st: Dictionary in stages:
			for c: Vector2i in st["cells"]:
				if not cells.has(c):
					cells.append(c)
		owner.item_state[&"last_quake"] = {"cells": cells, "dice": ability.damage_dice}
	return o

func _tick_sequence(o: Dictionary) -> void:
	o["t"] = int(o["t"]) + 1
	var left := false
	for st: Dictionary in o["stages"]:
		if st["done"]:
			continue
		if int(st["at"]) <= int(o["t"]):
			st["done"] = true
			_sequence_hit(o, st)
		else:
			left = true
	if not left:
		board_objects.erase(o)

func _sequence_hit(o: Dictionary, st: Dictionary) -> void:
	if st.get("creep", false):   # Creeping Fault: the crack grows toward the nearest unit
		var tip: Vector2i = o.get("tip", st["cells"][0])
		var aim := tip
		var best := 9999
		for u: Unit in units:
			if u.is_alive() and u != o["owner"] and Grid.distance(u.cell, tip) < best:
				best = Grid.distance(u.cell, tip)
				aim = u.cell
		var next := tip if not o.has("tip") else tip + _axis_dir(tip, aim)
		o["tip"] = next
		st["cells"] = [next]
	var owner: Unit = o["owner"]
	tremor_landed.emit(st["cells"])
	var rows: Array = []
	var hit: Array = []
	for u: Unit in units.duplicate():
		if u.is_alive() and not u.has_status(Tuning.STATUS_BURROWED) and (st["cells"] as Array).has(u.cell):
			var amount := roundi(Rules.roll_dice(rng, String(st["dice"])) * float(st["mult"]))
			rows.append(_tremor_hit(owner, u, amount))
			hit.append(u)
	rows.append_array(_take_ruptures())
	if not rows.is_empty():
		ground_hurt.emit(rows)
		log_message.emit("%s's %s lands" % [owner.unit_name, (o["ability"] as Ability).display_name])
	if o["wave"]:
		for u: Unit in hit:
			_wave_hit(owner, u)

## The tiles a sequence or a rolling boulder is about to hit, for the board.
func sequence_cells() -> Array:
	var out: Array = []
	for o: Dictionary in board_objects:
		if o["kind"] == &"seq":
			for st: Dictionary in o["stages"]:
				if not st["done"]:
					out.append_array(st["cells"])
		elif o["kind"] == &"boulder":   # where it is, and the tiles it will roll next
			var c: Vector2i = o["cell"]
			for _k in Tuning.BOULDER_STEP + 1:
				if not _open(c):
					break
				out.append(c)
				c += o["dir"]
		elif o["kind"] == &"dive":
			out.append_array(_square(o["cell"], 1))
	return out

## Time passes with nobody's turn: casts, Tremor sequences and the ground tick `n` times (the combat preview's Sandbox and bench).
func pass_ticks(n: int) -> void:
	for _i in n:
		_tick_casts()
		_tick_objects()
		_tick_ground()
		if state == State.ENDED:
			return
	resources_changed.emit()
	ground_changed.emit()

## The Quakebreaker's wave Instants: Grab, Pillar, Calcify fire as a reaction when its own wave hits an enemy.
func _wave_hit(owner: Unit, v: Unit) -> void:
	if not owner.is_alive() or owner.reacted or not v.is_alive() or v.side == owner.side:
		return
	for a: Ability in owner.abilities:
		var kind: Variant = a.get("retaliates")
		if not a.instant or not kind in [&"wave_grab", &"wave_pillar", &"wave_calcify"]:
			continue
		if kind == &"wave_calcify" and v.fracture_stacks < 1:
			continue
		if not (owner.is_available(a) and not owner.on_cooldown(a) and owner.can_pay_energy(a) and owner.ap >= Tuning.REACTION_AP + owner.ap_cost_of(a)):
			continue
		owner.ap -= Tuning.REACTION_AP
		owner.reacted = true
		owner.spend(a)
		var n := int(a.get("tremor_n"))
		match kind:
			&"wave_grab":
				for _i in maxi(n, 1):
					if Grid.distance(v.cell, owner.cell) <= 1 or not _step_toward(v, owner.cell):
						break
				log_message.emit("%s's Grab drags %s in" % [owner.unit_name, v.unit_name])
			&"wave_pillar":
				var behind := v.cell + _axis_dir(owner.cell, v.cell)
				if _free_tile(behind):
					field.tiles[behind] = {"id": &"stone", "ticks": n}
					field.revision += 1
					_ground_changed()
					log_message.emit("A pillar rises behind %s" % v.unit_name)
			&"wave_calcify":
				v.fracture_stacks -= 1
				v.add_status(Tuning.STATUS_ROOTED, 2)
				if a.damage_dice != "":
					_tremor_hit(owner, v, Rules.roll_dice(rng, a.damage_dice))
				log_message.emit("%s's feet turn to stone: Rooted" % v.unit_name)
		resources_changed.emit()
		return

## A Tremor skill with its own behaviour. Checks, pays and starts it. -> it was used.
func _use_tremor(user: Unit, ability: Ability, cell: Vector2i, tier: int) -> bool:
	var s := ability as SkillDef
	var kind := s.tremor_kind
	var dice := s.damage_dice
	var dir := _axis_dir(user.cell, cell)
	if kind == &"boulder":
		for o: Dictionary in board_objects:
			if o["kind"] == &"boulder" and o["owner"] == user:   # Boulder again: it explodes now, at no cost
				_boulder_blast(o)
				resources_changed.emit()
				return true
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	match kind:
		&"barrage":
			if field.surface_at(user.cell) == &"worked":
				log_message.emit("You can't cast Rock Barrage standing on Worked Ground")
				return false
		&"boulder", &"slab":
			if Grid.distance(user.cell, cell) != 1 or dir == Vector2i.ZERO or not _free_tile(cell):
				log_message.emit("Aim at a free tile beside you")
				return false
		&"rockslide", &"earthen_wall", &"seesaw":
			if own_stone(user).is_empty():
				log_message.emit("%s needs your stone" % ability.display_name)
				return false
		&"pull_wall", &"push_wall":
			var far := Grid.distance(user.cell, cell)
			if not own_stone(user).has(cell) or far < s.stone_min or far > s.stone_max:
				log_message.emit("Aim at a tile of your stone %d-%d tiles from you" % [s.stone_min, s.stone_max])
				return false
		&"dive", &"excavation", &"shaft":
			if not _free_tile(cell):
				log_message.emit("Aim at a free tile")
				return false
			if kind == &"shaft" and grid.height_at(cell) == grid.height_at(user.cell):
				log_message.emit("A shaft needs a tile of another height")
				return false
		&"slide":
			if unit_at(cell) == null or unit_at(cell) == user:
				log_message.emit("Aim at a unit")
				return false
		&"echo":
			if not user.item_state.has(&"last_quake"):
				log_message.emit("No quake of yours to echo yet")
				return false
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	_undo = {}
	action_executed.emit(user, ability, cell, [], "")   # the cast plays: name, camera, rune circle; its hits come as they land
	if TICK_KINDS.has(kind):
		_start_sequence(user, ability, _tremor_stages(user, s, cell), WAVE_KINDS.has(kind), kind != &"echo")
	match kind:
		&"barrage":
			for c: Vector2i in [user.cell, user.cell + Vector2i(1, 0), user.cell + Vector2i(0, 1), user.cell + Vector2i(1, 1)]:
				if grid.has_tile(c) and not grid.walls.has(c):
					field.tiles[c] = {"id": &"worked", "ticks": field.FOREVER}   # the recoil works the ground for good
			field.revision += 1
			_ground_changed()
		&"knock":
			for c: Vector2i in _ring(user.cell, 3):
				if _open(c):
					field.tiles[c] = {"id": &"knock", "ticks": 6}
					knock_tiles[c] = [user, dice]
			field.revision += 1
			_ground_changed()
		&"boulder":
			_boulder_ids += 1
			board_objects.append({"kind": &"boulder", "owner": user, "ability": ability, "cell": cell, "dir": dir, "rolled": 0,
					"next": Tuning.PULSE_TICKS, "dice": dice, "id": _boulder_ids})
			user.cooldowns.erase(Unit.root_of(ability))   # its cooldown starts when it explodes
		&"rockslide":
			var from: Vector2i = own_stone(user)[0]
			for c: Vector2i in own_stone(user):
				if Grid.distance(c, cell) < Grid.distance(from, cell):
					from = c
			_move_stone(user, from, _axis_dir(from, cell), s.tremor_n, "")
		&"earthen_wall":
			board_objects.append({"kind": &"wallmove", "owner": user, "dir": dir if dir != Vector2i.ZERO else Vector2i(1, 0),
					"left": 3, "next": 3, "dice": dice})
		&"pull_wall", &"push_wall":
			var step := _axis_dir(cell, user.cell) if kind == &"pull_wall" else _axis_dir(user.cell, cell)
			_break_stone(user, cell)
			var c := cell
			var flew_to := cell
			for _k in 8:
				c += step
				if not _open(c) or c == user.cell:
					break
				flew_to = c
				var u := unit_at(c)
				if u != null and u.side != user.side:
					var rows: Array = [_tremor_hit(user, u, Rules.roll_dice(rng, dice))]
					rows.append_array(_take_ruptures())
					ground_hurt.emit(rows)
					log_message.emit("The stone strikes %s" % u.unit_name)
					break
			tremor_shot.emit(cell, flew_to)
		&"seesaw":
			if not _free_tile(cell):
				log_message.emit("No room for the second stone")
			else:
				field.tiles[cell] = {"id": &"stone", "ticks": _channel_ticks_left(user)}
				(channels[user] as Array).append(cell)
				field.revision += 1
				_ground_changed()
				board_objects.append({"kind": &"seesaw", "owner": user, "a": cell, "left": 6, "next": 3, "dice": dice})
		&"dive":
			user.add_status(Tuning.STATUS_BURROWED, 3)
			board_objects.append({"kind": &"dive", "owner": user, "cell": cell, "next": 6, "dice": dice})
			log_message.emit("%s goes underground" % user.unit_name)
		&"tread":
			var c := user.cell
			var dt := dir if dir != Vector2i.ZERO else Vector2i(1, 0)
			var side := Vector2i(dt.y, dt.x)
			for _k in mini(Grid.distance(user.cell, cell), 3):
				if not _free_tile(c + dt):
					break
				field.apply(&"rubble", [c])
				c += dt
				user.cell = c
				user.height = grid.height_at(c)
				unit_stepped.emit(user, c)   # Heavy Tread: a step at a time
				var rows: Array = []
				for t: Vector2i in [c + dt, c + dt + side, c + dt - side]:
					var u := unit_at(t)
					if u != null and u.is_alive():
						rows.append(_tremor_hit(user, u, Rules.roll_dice(rng, dice)))
				rows.append_array(_take_ruptures())
				if not rows.is_empty():
					ground_hurt.emit(rows)
			user.facing = dt
			_sync_follow_casts(user)
			_ground_changed()
			_enter_ground(user)
		&"slide":
			board_objects.append({"kind": &"slide", "unit": unit_at(cell), "dir": _axis_dir(user.cell, cell), "left": s.tremor_n, "next": 1})
		&"excavation", &"shaft":
			var ticks := s.channel_ticks if s.channel_ticks > 0 else 20
			for c: Vector2i in [user.cell, cell]:
				field.tiles[c] = {"id": &"tunnel", "ticks": ticks}
			board_objects.append({"kind": &"tunnel", "owner": user, "a": user.cell, "b": cell, "ticks": ticks})
			field.revision += 1
			_ground_changed()
		&"skew", &"cut_short", &"late_bell":
			_modify_charges(user, s, cell)
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	check_end()
	return true

func _channel_ticks_left(user: Unit) -> int:
	var ticks := 0
	for c: Vector2i in channels.get(user, []):
		if field.tiles.has(c):
			ticks = maxi(ticks, int(field.tiles[c]["ticks"]))
	return maxi(ticks, 1)

## Moves one tile of `user`'s stone `tiles` along `dir`; a unit in the way is pushed 1 tile (and hurt by `dice`). -> where it ended.
func _move_stone(user: Unit, from: Vector2i, dir: Vector2i, tiles: int, dice: String) -> Vector2i:
	var at := from
	if dir == Vector2i.ZERO:
		return at
	for _k in tiles:
		var to := at + dir
		if not grid.has_tile(to) or grid.walls.has(to) or field.surface_at(to) == &"stone":
			break
		var u := unit_at(to)
		if u != null:
			if dice != "":
				var rows: Array = [_tremor_hit(user, u, Rules.roll_dice(rng, dice))]
				rows.append_array(_take_ruptures())
				ground_hurt.emit(rows)
			_slide(u, dir, 1, user)
			if unit_at(to) != null:
				break   # it couldn't be pushed
		var tile: Dictionary = field.tiles[at]
		field.tiles.erase(at)
		field.tiles[to] = tile
		var cells: Array = channels.get(user, [])
		cells.erase(at)
		cells.append(to)
		at = to
	field.revision += 1
	_ground_changed()
	return at

## Skew, Cut Short, Late Bell: every charge and wave landing on the caster's tremor (Late Bell: a 3x3 of it) is moved, landed or delayed.
func _modify_charges(user: Unit, s: SkillDef, cell: Vector2i) -> void:
	var area: Array = own_tremor(user)
	if s.tremor_kind == &"late_bell":
		area = _square(cell, 1).filter(func(c: Vector2i) -> bool: return own_tremor(user).has(c))
	var shift := _axis_dir(user.cell, cell) * maxi(s.tremor_n, 1)
	var touched := 0
	for cast: PendingCast in pending_casts.duplicate():
		if not cast_cells(cast).any(func(c: Vector2i) -> bool: return area.has(c)):
			continue
		touched += 1
		match s.tremor_kind:
			&"skew":
				cast.cell += shift
				cast.target = null
			&"late_bell":
				cast.ticks_left += s.tremor_n
			&"cut_short":
				cast.set_meta(&"scale", s.tremor_share)
				_resolve_cast(cast)
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] != &"seq" or not board_objects.has(o):
			continue
		for st: Dictionary in o["stages"]:
			if st["done"] or not (st["cells"] as Array).any(func(c: Vector2i) -> bool: return area.has(c)):
				continue
			touched += 1
			match s.tremor_kind:
				&"skew":
					st["cells"] = (st["cells"] as Array).map(func(c: Vector2i) -> Vector2i: return c + shift)
				&"late_bell":
					st["at"] = int(st["at"]) + s.tremor_n
				&"cut_short":
					st["mult"] = float(st["mult"]) * s.tremor_share
					st["done"] = true
					_sequence_hit(o, st)
	log_message.emit("%s's %s moves %d charge(s)" % [user.unit_name, s.display_name, touched])

## Boulder: it rolls BOULDER_STEP tiles a Pulse; anything in the way, or the end of its path, sets it off.
func _boulder_roll(o: Dictionary) -> void:
	for _k in Tuning.BOULDER_STEP:
		var to: Vector2i = o["cell"] + o["dir"]
		if int(o["rolled"]) >= Tuning.BOULDER_MAX or not _open(to):
			_boulder_blast(o)
			return
		if unit_at(to) != null:
			o["hit"] = to
			_boulder_blast(o)
			return
		o["cell"] = to
		o["rolled"] = int(o["rolled"]) + 1
	if int(o["rolled"]) >= Tuning.BOULDER_MAX:
		_boulder_blast(o)

func _boulder_blast(o: Dictionary) -> void:
	board_objects.erase(o)
	var owner: Unit = o["owner"]
	var rolled := int(o["rolled"])
	var r := 0 if rolled < 3 else (1 if rolled < 6 else 2)
	var center: Vector2i = o.get("hit", o["cell"])
	tremor_landed.emit(_square(center, r).filter(func(c: Vector2i) -> bool: return Grid.distance(c, center) <= r))
	var rows: Array = []
	for u: Unit in units.duplicate():
		if u.is_alive() and not u.has_status(Tuning.STATUS_BURROWED) and Grid.distance(u.cell, center) <= r:
			rows.append(_tremor_hit(owner, u, Rules.roll_dice(rng, String(o["dice"])) + rolled))
	rows.append_array(_take_ruptures())
	if not rows.is_empty():
		ground_hurt.emit(rows)
	log_message.emit("The boulder bursts after %d tiles" % rolled)
	var ab: Ability = o["ability"]
	if ab.cooldown_turns > 0:
		owner.cooldowns[Unit.root_of(ab)] = ab.cooldown_turns + 1   # its cooldown starts now

## Earthen Wall: every 3 ticks the caster's stone moves 1 tile, pushing units it meets.
func _wall_move(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	var stones := own_stone(owner)
	if stones.is_empty() or int(o["left"]) <= 0:
		board_objects.erase(o)
		return
	var dir: Vector2i = o["dir"]
	stones.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a.x * dir.x + a.y * dir.y) > (b.x * dir.x + b.y * dir.y))   # the leading tile first
	for c: Vector2i in stones:
		_move_stone(owner, c, dir, 1, String(o["dice"]))
	o["left"] = int(o["left"]) - 1

## Seesaw: the new stone and the caster's nearest other stone move 1 tile toward each other every 3 ticks until they meet.
func _seesaw(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	var a: Vector2i = o["a"]
	var others := own_stone(owner).filter(func(c: Vector2i) -> bool: return c != a)
	if others.is_empty() or not own_stone(owner).has(a) or int(o["left"]) <= 0:
		board_objects.erase(o)
		return
	var b: Vector2i = others[0]
	for c: Vector2i in others:
		if Grid.distance(c, a) < Grid.distance(b, a):
			b = c
	if Grid.distance(a, b) <= 1:
		board_objects.erase(o)
		return
	o["a"] = _move_stone(owner, a, _axis_dir(a, b), 1, String(o["dice"]))
	if Grid.distance(o["a"], b) > 1:
		_move_stone(owner, b, _axis_dir(b, o["a"]), 1, String(o["dice"]))
	o["left"] = int(o["left"]) - 1

## Dive: the caster bursts out on its tile (or the nearest free one) and hits every unit next to it.
func _dive_out(o: Dictionary) -> void:
	board_objects.erase(o)
	var owner: Unit = o["owner"]
	owner.statuses.erase(Tuning.STATUS_BURROWED)
	var to: Vector2i = o["cell"]
	if not _free_tile(to):
		for c: Vector2i in _square(to, 1):
			if _free_tile(c):
				to = c
				break
	owner.cell = to
	owner.height = grid.height_at(to)
	_sync_follow_casts(owner)
	_ground_changed()
	var rows: Array = []
	for u: Unit in units.duplicate():
		if u != owner and u.is_alive() and maxi(absi(u.cell.x - to.x), absi(u.cell.y - to.y)) == 1:
			rows.append(_tremor_hit(owner, u, Rules.roll_dice(rng, String(o["dice"]))))
	rows.append_array(_take_ruptures())
	if not rows.is_empty():
		ground_hurt.emit(rows)
	log_message.emit("%s bursts out of the ground" % owner.unit_name)

## Tunnels (Excavation, Shaft): a unit of the digger's side stepping on one end comes out at the other. -> it went through.
func _through_tunnel(unit: Unit) -> bool:
	for o: Dictionary in board_objects:
		if o["kind"] != &"tunnel" or (o["owner"] as Unit).side != unit.side:
			continue
		var out := Vector2i(-999, -999)
		if unit.cell == o["a"]:
			out = o["b"]
		elif unit.cell == o["b"]:
			out = o["a"]
		if out.x != -999 and _free_tile(out):
			unit.cell = out
			unit.height = grid.height_at(out)
			_sync_follow_casts(unit)
			log_message.emit("%s comes out of the tunnel" % unit.unit_name)
			return true
	return false

## Hourglass Armor: a big physical hit is split in three and lands over 6 ticks. -> the part that lands now (0).
func _hourglass(attacker: Unit, victim: Unit, amount: int) -> int:
	var at_least := int(victim.item_state.get(&"hourglass", 10))
	if amount < at_least:
		return amount
	victim.statuses.erase(Tuning.STATUS_HOURGLASS)
	var part := ceili(amount / 3.0)
	board_objects.append({"kind": &"sand", "owner": attacker, "unit": victim, "parts": [part, part, amount - 2 * part], "next": 2})
	log_message.emit("%s's Hourglass Armor holds the blow in shifting sand" % victim.unit_name)
	return 0

## Tremor sequence skills: the kinds that are a tick sequence, and those that are waves (they fire the wave Instants).
const TICK_KINDS: Array[StringName] = [&"rock_fall", &"barrage", &"cairns", &"millrace", &"slab", &"ripple", &"knock", &"counter_tide",
		&"fan", &"wavefront", &"closing", &"resonance", &"creep", &"collision", &"echo"]
const WAVE_KINDS: Array[StringName] = [&"knock", &"counter_tide", &"fan", &"wavefront", &"closing", &"resonance", &"creep",
		&"collision", &"echo"]

## The stages of a Tremor tick sequence aimed at `cell`: what it hits, where and when. The aim highlight draws the same tiles.
func _tremor_stages(user: Unit, s: SkillDef, cell: Vector2i) -> Array:
	var dice := s.damage_dice
	var dir := _axis_dir(user.cell, cell)
	var dfw := dir if dir != Vector2i.ZERO else Vector2i(1, 0)
	var side := Vector2i(dfw.y, dfw.x)
	var st: Array = []
	match s.tremor_kind:
		&"rock_fall":
			st.append(_prop(_stage(5, _square(cell, 1), dice), &"rock", cell))
		&"barrage":
			for k in 4:
				st.append(_prop(_stage(2 + 2 * k, _square(cell, 1), dice), &"rock", cell))
		&"cairns":
			for i in 3:
				st.append(_prop(_stage(3 * (i + 1), _square(cell + dfw * 2 * i, 1), dice), &"cairn", cell + dfw * 2 * i))
		&"millrace":
			var path: Array[Vector2i] = [Vector2i(0, -2), Vector2i(1, -1), Vector2i(2, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(-1, 1)]
			for k in path.size():
				st.append(_prop(_stage(2 + 2 * k, [cell + path[k]], dice), &"disc", cell + path[k], true))
		&"slab":
			var c := cell
			for k in 5:
				if not _open(c):
					break
				st.append(_prop(_stage(3 * (k + 1), [c], dice), &"slab", c, true))
				c += dir
		&"ripple":
			st.append(_prop(_stage(3, [cell], dice), &"spike", cell))
			st.append(_stage(6, _square(cell, 1).filter(func(x: Vector2i) -> bool: return x != cell), s.tremor_dice2))
		&"knock":
			st.append(_stage(1, _ring(user.cell, 3), dice))
		&"counter_tide":
			var c := user.cell
			var back: Array = []
			for k in 6:
				var nx := c + dfw
				if not _open(nx):
					for j in back.size():   # it bounces back for half
						st.append(_stage(k + 1 + j, [back[back.size() - 1 - j]], dice, 0.5))
					break
				c = nx
				back.append(c)
				st.append(_stage(k + 1, [c], dice))
		&"fan":
			var df := _axis_dir(user.cell, cell) if cell != user.cell else user.facing
			if df == Vector2i.ZERO:
				df = Vector2i(1, 0)
			var across := Vector2i(df.y, df.x)
			for r in range(1, 4):
				var row: Array = []
				for l in range(-r, r + 1):
					row.append(user.cell + df * r + across * l)
				st.append(_stage(2 * r, row, dice))
		&"wavefront":
			for r in range(1, 4):
				st.append(_stage(2 * r, _ring(cell, r), dice))
		&"closing":
			for r in range(4, 0, -1):
				st.append(_stage(2 + (4 - r), _ring(cell, r), dice))
			st.append(_stage(6, [cell], s.tremor_dice2))
		&"resonance":
			for i in 3:
				var col := cell + dfw * 2 * i
				st.append(_stage(3 * (i + 1), [col - side, col, col + side], dice))
		&"creep":
			for k in s.tremor_n:
				var one := _stage(2 * (k + 1), [cell], dice)
				one["creep"] = true
				st.append(one)
		&"collision":
			st.append(_stage(2, _square(cell, 1), dice))
		&"echo":
			var last: Variant = user.item_state.get(&"last_quake")
			if last != null:
				st.append(_stage(6, last["cells"], String(last["dice"]), s.tremor_share))
	return st

## The tiles a skill aimed at `cell` will cover, by its real shape: a channel's ground, a square, a Tremor sequence or move.
## [] means the plain diamond of area_radius (and the weapon's hit cells), which the caller draws as before.
func aim_cells(user: Unit, ability: Ability, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not ability is SkillDef:
		return out
	var s := ability as SkillDef
	var raw: Array = []
	if s.tremor_kind != &"" and s.tremor_kind != &"settle":
		raw = _tremor_footprint(user, s, cell)
	elif s.channel_ticks > 0 and s.ground != &"":
		if s.channel_shape == &"beam":
			raw = _beam_cells(user, _axis_dir(user.cell, cell))
		else:
			raw = _channel_cells(user, s, cell)
	elif s.get("square") == true and s.area_radius > 0:
		raw = _square(cell, s.area_radius)
	for c: Vector2i in raw:
		if grid.has_tile(c) and not out.has(c):
			out.append(c)
	return out

## Where a Tremor skill reaches: its sequence's tiles, or the path of its stone, boulder, dash, slide or tunnel.
func _tremor_footprint(user: Unit, s: SkillDef, cell: Vector2i) -> Array:
	if TICK_KINDS.has(s.tremor_kind):
		var cells: Array = []
		for st: Dictionary in _tremor_stages(user, s, cell):
			cells.append_array(st["cells"])
		return cells
	var dir := _axis_dir(user.cell, cell)
	var out: Array = []
	match s.tremor_kind:
		&"stomp":
			var d := _dir8(user.cell, cell)
			if d == Vector2i.ZERO:
				d = Vector2i(1, 0)
			out = [cell, cell + d, cell + d * 2]
		&"crag":
			out = _square(cell, 1)
		&"boulder":
			var c := cell
			for _k in Tuning.BOULDER_MAX:
				if not _open(c):
					break
				out.append(c)
				c += dir
		&"rockslide":
			var stones := own_stone(user)
			if not stones.is_empty():
				var from: Vector2i = stones[0]
				for x: Vector2i in stones:
					if Grid.distance(x, cell) < Grid.distance(from, cell):
						from = x
				var d := _axis_dir(from, cell)
				for k in range(0, s.tremor_n + 1):
					out.append(from + d * k)
		&"earthen_wall":
			for x: Vector2i in own_stone(user):
				for k in range(0, 4):
					out.append(x + dir * k)
		&"pull_wall", &"push_wall":
			var step := _axis_dir(cell, user.cell) if s.tremor_kind == &"pull_wall" else _axis_dir(user.cell, cell)
			var c := cell
			out.append(c)
			for _k in 8:
				c += step
				if not _open(c) or c == user.cell:
					break
				out.append(c)
		&"seesaw":
			out = own_stone(user) + [cell]
		&"dive":
			out = _square(cell, 1)
		&"tread":
			var dt := dir if dir != Vector2i.ZERO else Vector2i(1, 0)
			var across := Vector2i(dt.y, dt.x)
			var c := user.cell
			for _k in mini(Grid.distance(user.cell, cell), 3):
				c += dt
				out.append_array([c, c + dt, c + dt + across, c + dt - across])
		&"slide":
			var c := cell
			out.append(c)
			for _k in s.tremor_n:
				c += dir
				out.append(c)
		&"excavation", &"shaft":
			out = [user.cell, cell]
		&"skew", &"cut_short":
			out = own_tremor(user)
		&"late_bell":
			out = _square(cell, 1).filter(func(x: Vector2i) -> bool: return own_tremor(user).has(x))
	return out

## Tremor's board objects, ticked each tick by _tick_objects.
func _tick_tremor_object(o: Dictionary) -> void:
	match o["kind"]:
		&"seq":
			_tick_sequence(o)
		&"boulder":
			o["next"] = int(o["next"]) - 1
			if int(o["next"]) <= 0:
				o["next"] = Tuning.PULSE_TICKS
				_boulder_roll(o)
		&"wallmove", &"seesaw":
			o["next"] = int(o["next"]) - 1
			if int(o["next"]) <= 0:
				o["next"] = 3
				if o["kind"] == &"wallmove":
					_wall_move(o)
				else:
					_seesaw(o)
		&"dive":
			o["next"] = int(o["next"]) - 1
			if int(o["next"]) <= 0:
				_dive_out(o)
		&"slide":
			var u: Unit = o["unit"]
			if u == null or not u.is_alive() or int(o["left"]) <= 0:
				board_objects.erase(o)
				return
			_slide(u, o["dir"], 1, null)
			o["left"] = int(o["left"]) - 1
		&"tunnel":
			o["ticks"] = int(o["ticks"]) - 1
			if int(o["ticks"]) <= 0:
				board_objects.erase(o)
		&"sand":
			o["next"] = int(o["next"]) - 1
			if int(o["next"]) <= 0:
				var u: Unit = o["unit"]
				var parts: Array = o["parts"]
				if u.is_alive() and not parts.is_empty():
					var rows: Array = [_apply_damage(o["owner"], u, int(parts.pop_front()), {"sand": true}, Ability.DamageType.PHYSICAL)]
					rows.append_array(_take_ruptures())
					ground_hurt.emit(rows)
				o["next"] = 2
				if parts.is_empty() or not u.is_alive():
					board_objects.erase(o)

## Tremor Pulse: each Pulse, small damage and 1 Fracture to every enemy on the channeler's tremor.
func _tremor_pulse(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	if not channels.has(owner) or not owner.is_alive():
		board_objects.erase(o)
		return
	var rows: Array = []
	var shaking := own_tremor(owner)
	for u: Unit in units.duplicate():
		if u.is_alive() and u.side != owner.side and shaking.has(u.cell):
			rows.append(_tremor_hit(owner, u, Rules.roll_dice(rng, String(o["dice"]))))
			u.fracture_stacks = mini(u.fracture_stacks + 1, Tuning.MAX_STACKS)
	rows.append_array(_take_ruptures())
	if not rows.is_empty():
		ground_hurt.emit(rows)
		log_message.emit("%s's tremor rattles the ground" % owner.unit_name)

# --- Thornweaver (docs/decisions/combat/2026-11-12-thornweaver-skills.md) -----------------------

## The victims of a Thornweaver shape, or null.
func _thorn_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	var out: Array = []
	if ability.get("harvest") == true:   # every unit on your brambles
		for u: Unit in units:
			if u.is_alive() and own_brambles(user).has(u.cell):
				out.append(u)
		return out
	var reach := int(ability.get("pull_together") if ability.get("pull_together") != null else 0)
	if reach > 0:   # the target and the nearest other of its side within reach
		var a := unit_at(cell)
		if a == null or a.side == user.side:
			return out
		out.append(a)
		var b: Unit = null
		for u: Unit in units:
			if u != a and u.is_alive() and u.side == a.side and Grid.distance(u.cell, a.cell) <= reach and (b == null or Grid.distance(u.cell, a.cell) < Grid.distance(b.cell, a.cell)):
				b = u
		if b != null:
			out.append(b)
		return out
	return null

## Snag (steps up on a Restrained target), Hold for the Party (allies' hits on a Restrained enemy), Grapple (the held enemy's hit
## on its holder is steps down) and Disarmed I (a weapon use a step down).
func _thorn_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if amount <= 0:
		return amount
	var steps := 0
	if v.side != user.side and v.is_restrained():
		steps += int(ability.get("restrained_steps") if ability.get("restrained_steps") != null else 0)
		for g: Unit in units:
			var hold := int(g.guards.get(&"hold", 0))
			if hold > 0 and g.side == user.side and g.is_alive():
				steps += hold
				break
	var down := 0
	var grip: Variant = v.guards.get(&"grapple")
	if grip is Array and grip[0] == user:
		down += int(grip[1])
	if user.status_in(&"disarmed") == &"disarmed_1" and user.uses_weapon(Unit.root_of(ability)):
		down += 1
	var dice := Rules.dice_of(user, ability)
	for _s in steps:
		amount += Rules.step_gain(rng, ability, dice)
	for _s in down:
		amount = maxi(amount - Rules.step_gain(rng, ability, dice), 0)
	return amount

## After a Thornweaver skill: its pulls, growth, harvest, cures and delay.
func _after_thorn(user: Unit, ability: Ability, victims: Array) -> void:
	if not ability is SkillDef:
		return
	var s := ability as SkillDef
	if s.pulls_to_brambles > 0:
		for v: Unit in victims:
			if v.is_alive() and v != user:
				_pull_to_brambles(user, v, s.pulls_to_brambles)
	if s.pull_together > 0 and victims.size() == 2:
		var a: Unit = victims[0]
		var b: Unit = victims[1]
		_step_toward(a, b.cell)
		_step_toward(b, a.cell)
		log_message.emit("%s and %s are pulled together" % [a.unit_name, b.unit_name])
	if s.creeps > 0 and not victims.is_empty():
		_creep(user, (victims[0] as Unit).cell, s.creeps)
	if s.harvest and channels.has(user):
		var cut: Array = own_brambles(user)
		for c: Vector2i in cut:
			field.tiles.erase(c)
		channels[user] = (channels[user] as Array).filter(func(c: Vector2i) -> bool: return not cut.has(c))
		field.revision += 1
		_ground_changed()
		if (channels[user] as Array).is_empty():
			channels.erase(user)
	for v: Unit in victims:
		if s.untangles and v.side == user.side:
			for id: StringName in v.statuses.keys():
				if id == &"restrained" or Tuning.status_family(id) in [&"snared", &"tangled"]:
					v.statuses.erase(id)
			log_message.emit("%s is freed" % v.unit_name)
		if s.delays_turn > 0 and v.side != user.side and v.is_alive():
			var lost := v.delay(s.delays_turn)
			log_message.emit("%s's next turn comes %d ticks later" % [v.unit_name, lost] if lost > 0 else "%s can't be held back any more this round" % v.unit_name)

## One step of `v` toward `to`, if the tile is free. -> it moved.
func _step_toward(v: Unit, to: Vector2i) -> bool:
	if WeaponVariants.unpushable(v):
		return false
	var d := to - v.cell
	var tries: Array = []
	if absi(d.x) >= absi(d.y):
		tries = [Vector2i(signi(d.x), 0), Vector2i(0, signi(d.y))]
	else:
		tries = [Vector2i(0, signi(d.y)), Vector2i(signi(d.x), 0)]
	for st: Vector2i in tries:
		if st != Vector2i.ZERO and _free_tile(v.cell + st):
			v.cell += st
			v.height = grid.height_at(v.cell)
			unit_stepped.emit(v, v.cell)   # pulled a tile: the view moves it there
			_sync_follow_casts(v)
			_enter_ground(v)
			return true
	return false

## Grasping Roots, Vine Lasso: up to `tiles` toward the caster's nearest brambles (or the caster, with none down), stopping in them.
func _pull_to_brambles(user: Unit, v: Unit, tiles: int) -> void:
	var from := v.cell
	for _i in tiles:
		var own := own_brambles(user)
		if own.has(v.cell):
			break
		var target := user.cell
		var best := 9999
		for c: Vector2i in own:
			if Grid.distance(c, v.cell) < best:
				best = Grid.distance(c, v.cell)
				target = c
		if not _step_toward(v, target):
			break
	if v.cell != from:
		log_message.emit("Vines drag %s in" % v.unit_name)

## Creeping Vines: from the caster's bramble tile nearest `toward`, `tiles` more grow toward it, joining the channel.
func _creep(user: Unit, toward: Vector2i, tiles: int) -> void:
	var own := own_brambles(user)
	if own.is_empty():
		return
	var at: Vector2i = own[0]
	for c: Vector2i in own:
		if Grid.distance(c, toward) < Grid.distance(at, toward):
			at = c
	var ticks := 0
	for c: Vector2i in own:
		ticks = maxi(ticks, int(field.tiles[c]["ticks"]))
	for _i in tiles:
		if at == toward:
			break
		var d := toward - at
		at += Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
		if not grid.has_tile(at) or grid.walls.has(at):
			break
		field.tiles[at] = {"id": &"brambles", "ticks": ticks}
		if not (channels[user] as Array).has(at):
			(channels[user] as Array).append(at)
	field.revision += 1
	_ground_changed()
	log_message.emit("%s's brambles creep forward" % user.unit_name)

## Hedge Line: `unit` stands in a hedge's brambles (and no Briar Ward lets it through).
func _in_hedge(unit: Unit) -> bool:
	if unit.has_status(Tuning.STATUS_BRIAR_WARD) or field.surface_at(unit.cell) != &"brambles":
		return false
	for g: Unit in channels.keys():
		if g.item_state.has(&"hedge") and (channels[g] as Array).has(unit.cell):
			return true
	return false

## Barbed Hold: an enemy stepping out of a guarding Thornweaver's brambles takes the barbs, and its walk ends. -> it was held.
func _barbed_hold(unit: Unit, step: Vector2i) -> bool:
	for g: Unit in units:
		var sides := int(g.guards.get(&"barbed", 0))
		if sides <= 0 or g.side == unit.side or not g.is_alive():
			continue
		var own := own_brambles(g)
		if own.has(unit.cell) and not own.has(step):
			g.guards.erase(&"barbed")
			var rows: Array = [_apply_damage(g, unit, Rules.roll_dice(rng, "1d%d" % sides), {}, Ability.DamageType.MAGICAL)]
			rows.append_array(_take_ruptures())
			ground_hurt.emit(rows)
			log_message.emit("Barbs hold %s in the brambles" % unit.unit_name)
			return true
	return false

## Tangled: after `unit` walks, the unit it is tied to is dragged 1 / 2 tiles after it.
func _tangle_drag(unit: Unit) -> void:
	var tier := unit.status_in(&"tangled")
	var knot: Variant = unit.item_state.get(&"tangled_to")
	if tier == &"" or knot == null or not is_instance_valid(knot) or not (knot as Unit).is_alive():
		return
	var moved := false
	for _i in int(Tuning.TANGLE_DRAG.get(tier, 1)):
		if Grid.distance((knot as Unit).cell, unit.cell) <= 1 or not _step_toward(knot, unit.cell):
			break
		moved = true
	if moved:
		log_message.emit("%s is dragged after %s" % [(knot as Unit).unit_name, unit.unit_name])

# --- Mender (docs/decisions/combat/2026-11-12-mender-skills.md) ---------------------------------

var _empower_pay := -1   # Empower: the tier the use under way pays for, -1 = its own

## HP restored to `v`, after Wilted. -> what it gained.
func _heal_hp(v: Unit, amount: int) -> int:
	if not v.is_alive() or amount <= 0:
		return 0
	amount = roundi(amount * float(Tuning.WILTED_MULT.get(v.status_in(&"wilted"), 1.0)))
	var gain := mini(amount, v.max_hp - v.hp)
	v.hp += gain
	return gain

## The victims of a Mender shape, or null.
func _grove_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	var out: Array = []
	if ability.get("grove_allies") == true:   # every ally in your Grove
		for u: Unit in units:
			if u.is_alive() and u.side == user.side and own_grove(user).has(u.cell):
				out.append(u)
		return out
	if ability.get("triage") == true:   # the ally with the lowest HP in range
		var low: Unit = null
		for u: Unit in units:
			if u.is_alive() and not u.is_down() and u.side == user.side and Grid.distance(u.cell, user.cell) <= ability.range_tiles and (low == null or u.hp < low.hp):
				low = u
		return [low] if low != null else out
	var jumps := int(ability.get("heal_jumps") if ability.get("heal_jumps") != null else 0)
	if jumps > 0:   # Mend Chain: the ally, then the nearest other ally within 2, again and again
		var last := unit_at(cell)
		if last == null or last.side != user.side:
			return out
		out.append(last)
		for _j in jumps:
			var next: Unit = null
			for u: Unit in units:
				if u.is_alive() and u.side == user.side and not out.has(u) and Grid.distance(u.cell, last.cell) <= 2 and (next == null or Grid.distance(u.cell, last.cell) < Grid.distance(next.cell, last.cell)):
					next = u
			if next == null:
				break
			out.append(next)
			last = next
		return out
	if ability.get("rescues") == true:   # a Down ally on the tile
		var d := down_at(cell)
		return [d] if d != null and d.side == user.side else out
	return null

## After a Mender skill: the riders a status can't carry.
func _after_mend(user: Unit, ability: Ability, victims: Array) -> void:
	if not ability is SkillDef or victims.is_empty():
		return
	var s := ability as SkillDef
	if s.heal_jumps > 0:
		pass   # the jumps' half came through `scales` in _resolve
	if s.apply_status == Tuning.STATUS_HEALING:
		for v: Unit in victims:
			v.item_state[&"healing_dice"] = s.buff_dice
	if s.apply_status == Tuning.STATUS_LIFEBOND:
		for v: Unit in victims:
			v.item_state[&"lifebond"] = s.buff_amount
	if s.apply_status == Tuning.STATUS_POLLEN:
		for v: Unit in victims:
			v.item_state[&"pollen"] = s.buff_amount
	var v0: Unit = victims[0]
	if s.purges > 0:   # Purge: the highest-tier bad statuses go
		for id: StringName in _worst_statuses(v0, s.purges):
			v0.statuses.erase(id)
			log_message.emit("%s is purged of %s" % [v0.unit_name, Tuning.status_name(id)])
	if s.absorbs > 0 and v0 != user:   # Absorb Affliction: onto the caster, a tier lower
		for id: StringName in _worst_statuses(v0, s.absorbs):
			var turns := int(v0.statuses[id])
			v0.statuses.erase(id)
			var lower := _tier_below(id)
			if lower != &"":
				user.add_status(lower, turns)
			log_message.emit("%s takes on %s's %s" % [user.unit_name, v0.unit_name, Tuning.status_name(id)])
	if s.extends_buffs > 0:   # Extend: good statuses last longer
		for id: StringName in v0.statuses.keys():
			if not Tuning.BAD_STATUSES.has(id) and int(v0.statuses[id]) > 0:
				v0.statuses[id] = int(v0.statuses[id]) + s.extends_buffs
	if s.rescues and v0.is_down():   # Rescue Bloom
		v0.stand_up(maxi(roundi(v0.max_hp * Tuning.RESCUE_HP_RATIO), 1))
		_enter_ground(v0)
		log_message.emit("%s stands back up" % v0.unit_name)

## `v`'s `count` bad statuses of the highest tiers, highest first.
func _worst_statuses(v: Unit, count: int) -> Array:
	var bad: Array = v.statuses.keys().filter(func(id: StringName) -> bool: return Tuning.BAD_STATUSES.has(id) and int(v.statuses[id]) > 0)
	bad.sort_custom(func(a: StringName, b: StringName) -> bool: return Tuning.status_tier_any(a) > Tuning.status_tier_any(b))
	return bad.slice(0, count)

## The same family's status one tier lower, or &"" for a tier I one (or one with no family).
func _tier_below(id: StringName) -> StringName:
	var family := Tuning.status_family(id)
	var tier := Tuning.status_tier(id)
	if family == &"" or tier <= 1:
		return &""
	for other: StringName in Tuning.STATUS_FAMILY.keys():
		if Tuning.status_family(other) == family and Tuning.status_tier(other) == tier - 1:
			return other
	return &""

## Last Leaf: a guarding Mender within its range keeps a falling ally at 1 HP, once.
func _last_leaf(v: Unit) -> bool:
	for g: Unit in units:
		var reach := int(g.guards.get(&"leaf", 0))
		if reach > 0 and g != v and g.side == v.side and g.is_alive() and Grid.distance(g.cell, v.cell) <= reach:
			g.guards.erase(&"leaf")
			log_message.emit("%s's Last Leaf holds %s up" % [g.unit_name, v.unit_name])
			return true
	return false

## Root Mend: an ally in a guarding Mender's Grove that drops below half HP restores HP at once.
func _root_mend(v: Unit) -> void:
	if v.hp * 2 >= v.max_hp:
		return
	for g: Unit in units:
		var sides := int(g.guards.get(&"rootmend", 0))
		if sides > 0 and g.side == v.side and own_grove(g).has(v.cell):
			g.guards.erase(&"rootmend")
			var gain := _heal_hp(v, Rules.roll_dice(rng, "1d%d" % sides))
			log_message.emit("Roots mend %s: +%d HP" % [v.unit_name, gain])
			return

# --- Pyromancer (docs/decisions/combat/2026-11-12-pyromancer-skills.md) -------------------------

## Fire damage on `u`: none while Fireproof, more while Scorched.
func _fire_taken(u: Unit, amount: int) -> int:
	if u.has_status(Tuning.STATUS_FIREPROOF):
		return 0
	return roundi(amount * (1.0 + float(Tuning.SCORCHED_MULT.get(u.status_in(&"scorched"), 0.0))))

## A Pyromancer hit: Fireproof and Scorched, and Combust spends Burning for die steps.
func _fire_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if ability.get("fire") != true or amount <= 0:
		return amount
	if ability.get("combusts") == true:
		var burning := v.status_in(&"burning")
		if burning != &"":
			v.statuses.erase(burning)
			for _s in Tuning.status_tier(burning):
				amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
			log_message.emit("%s combusts" % v.unit_name)
	return _fire_taken(v, amount)

## The victims of a Pyromancer shape, or null.
func _fire_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	var out: Array = []
	if ability.get("flashover") == true:   # every fire tile within the radius of the caster
		for u: Unit in units:
			if u.is_alive() and field.surface_at(u.cell) == &"fire" and Grid.distance(u.cell, user.cell) <= ability.area_radius:
				out.append(u)
		return out
	if ability.get("detonates") == true:   # units on oil in the square
		for u: Unit in units:
			if u.is_alive() and field.surface_at(u.cell) == &"oil" and maxi(absi(u.cell.x - cell.x), absi(u.cell.y - cell.y)) <= ability.area_radius:
				out.append(u)
		return out
	return null

## After a Pyromancer skill: Flashover and Detonate clear their ground, Cinder Rain lights it, Burnout ends the channel.
func _after_fire(user: Unit, ability: Ability, victims: Array) -> void:
	if ability.get("fire") != true:
		return
	if ability.get("flashover") == true:
		for c: Vector2i in field.tiles.keys():
			if field.surface_at(c) == &"fire" and Grid.distance(c, user.cell) <= ability.area_radius:
				field.tiles.erase(c)
		field.revision += 1
		_ground_changed()
	var r: int = ability.area_radius
	if ability.get("detonates") == true or ability.get("lights_area") == true:
		var lit: Array = []
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				var c := _aim_cell + Vector2i(x, y)
				var id := field.surface_at(c)
				if ability.get("detonates") == true and id == &"oil":
					field.tiles.erase(c)
				elif ability.get("lights_area") == true and id in [&"oil", &"brambles"]:
					lit.append(c)
		if not lit.is_empty():
			field.apply(&"fire", lit)
		field.revision += 1
		_ground_changed()
	if ability.get("burns_out") == true:
		_end_channel(user, "burns out")
		user.add_status(Tuning.STATUS_BURNT_OUT, 2)

## Burning, Spreading, at the unit's turn start.
func _burn_turn(unit: Unit) -> void:
	var burning := unit.status_in(&"burning")
	if burning == &"" or burning == &"engulfed_3" or not unit.is_alive():
		return
	var spread := unit.status_in(&"spreading")
	if spread != &"":   # its Burning spreads to 1 / every unit next to it
		var near: Array = units.filter(func(u: Unit) -> bool: return u != unit and u.is_alive() and Grid.distance(u.cell, unit.cell) == 1)
		if spread == &"spreading_1":
			near = near.slice(0, 1)
		for u: Unit in near:
			if u.add_status(burning, 2):
				log_message.emit("The fire spreads to %s" % u.unit_name)
	var dmg := _fire_taken(unit, int(Tuning.BURNING_DAMAGE[burning]))
	if dmg > 0:
		_apply_damage(null, unit, dmg, {}, Ability.DamageType.MAGICAL)
		log_message.emit("%s burns for %d" % [unit.unit_name, dmg])
	_contagion_check(unit)

## Contagion: a marked unit that fell while Burning passes its Burning to the nearest other unit of its side.
func _contagion_check(v: Unit) -> void:
	if v.is_alive() or not v.item_state.has(&"contagion"):
		return
	var burning := v.status_in(&"burning")
	v.item_state.erase(&"contagion")
	if burning == &"":
		return
	var near: Unit = null
	for u: Unit in units:
		if u != v and u.is_alive() and u.side == v.side and (near == null or Grid.distance(u.cell, v.cell) < Grid.distance(near.cell, v.cell)):
			near = u
	if near != null and near.add_status(burning, 2):
		log_message.emit("The fire leaps from %s to %s" % [v.unit_name, near.unit_name])

## Wildfire: its fire spreads 1 tile into the oil and brambles beside it.
func _wildfire(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	if not channels.has(owner):
		board_objects.erase(o)
		return
	var grow: Array = []
	for c: Vector2i in own_fire(owner):
		if field.surface_at(c) != &"fire":
			continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if field.surface_at(c + d) in [&"oil", &"brambles"] and not grow.has(c + d):
				grow.append(c + d)
	var ticks := 0
	for c: Vector2i in channels[owner]:
		if field.tiles.has(c):
			ticks = maxi(ticks, int(field.tiles[c]["ticks"]))
	for c: Vector2i in grow:
		field.tiles[c] = {"id": &"fire", "ticks": ticks}
		(channels[owner] as Array).append(c)
	if not grow.is_empty():
		field.revision += 1
		_ground_changed()
		log_message.emit("The wildfire spreads")

# --- Firebrand (docs/decisions/combat/2026-11-11-firebrand-skills.md) ---------------------------

## The victims of a Firebrand shape at `cell`, or null when `ability` has none.
func _radiant_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	var out: Array = []
	var length := int(ability.get("beam_line") if ability.get("beam_line") != null else 0)
	if length > 0:   # Noon Beam: a line from the caster toward the aim
		var d := cell - user.cell
		if d == Vector2i.ZERO or (d.x != 0 and d.y != 0):
			return out
		var step := d.clampi(-1, 1)
		for k in range(1, length + 1):
			var c := user.cell + step * k
			if not grid.has_tile(c) or grid.walls.has(c):
				break
			var u := unit_at(c)
			if u != null:
				out.append(u)
		return out
	if ability.get("flare") == true:   # Solar Flare: enemies in your light facing you
		var light := own_light(user)
		for u: Unit in units:
			if u.is_alive() and u.side != user.side and light.has(u.cell) and u.faces(user.cell):
				out.append(u)
		return out
	if ability.get("dazzles") == true or ability.get("dispels") == true:
		return out   # they act through _after_radiance
	return null

## Lighthouse's 5 tiles from `user` along `dir`, up to a wall.
func _beam_cells(user: Unit, dir: Vector2i) -> Array:
	var out: Array = []
	for k in range(1, 6):
		var c := user.cell + dir * k
		if not grid.has_tile(c) or grid.walls.has(c):
			break
		out.append(c)
	return out

## Lighthouse turns 90 degrees clockwise at each of its caster's turn starts.
func _turn_beam(unit: Unit) -> void:
	var dir: Variant = unit.item_state.get(&"beam")
	if dir == null or not channels.has(unit) or own_light(unit).is_empty():
		return
	var ticks := 0
	for c: Vector2i in channels[unit]:
		if field.tiles.has(c):
			ticks = maxi(ticks, int(field.tiles[c]["ticks"]))
			field.tiles.erase(c)
	var turned := Vector2i(-(dir as Vector2i).y, (dir as Vector2i).x)
	unit.item_state[&"beam"] = turned
	var cells := _beam_cells(unit, turned)
	for c: Vector2i in cells:
		field.tiles[c] = {"id": &"light", "ticks": ticks}
	channels[unit] = cells
	field.revision += 1
	_ground_changed()
	log_message.emit("%s's beam turns" % unit.unit_name)

## Noon Beam's facing step, and Pincer Light: an ally's hit from behind an enemy facing a Pincer holder is steps up.
func _radiant_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if amount <= 0 or v.side == user.side:
		return amount
	var steps := 0
	if int(ability.get("facing_steps") if ability.get("facing_steps") != null else 0) > 0 and v.faces(user.cell):
		steps += int(ability.get("facing_steps"))
	if Rules.is_behind(user, v):
		for g: Unit in units:
			var pincer := int(g.guards.get(&"pincer", 0))
			if pincer > 0 and g != user and g.side == user.side and v.faces(g.cell):
				steps += pincer
				break
	for _s in steps:
		amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
	return amount

## After a Firebrand skill: Dazzle Turn turns enemies, Dispel the Shadows clears smoke, and light Blinds allies facing the caster.
func _after_radiance(user: Unit, ability: Ability, victims: Array) -> void:
	if ability.get("radiant") != true:
		return
	if ability.get("dazzles") == true:
		for u: Unit in units:
			if u.is_alive() and u.side != user.side and Grid.distance(u.cell, user.cell) <= ability.area_radius:
				var d := user.cell - u.cell
				u.facing = Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))   # dazzled: not its own turn
		log_message.emit("%s dazzles every enemy near it" % user.unit_name)
	if ability.get("dispels") == true:
		var r: int = ability.area_radius
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				var c := _aim_cell + Vector2i(x, y)
				if field.surface_at(c) in [&"smoke", &"thick_smoke"]:
					field.tiles.erase(c)
				var u := unit_at(c)
				if u != null:
					u.statuses.erase(Tuning.STATUS_OBSCURED)
					u.statuses.erase(Tuning.STATUS_CONCEALED)
		field.revision += 1
		_ground_changed()
	if ability.damage_dice != "":   # its light Blinds allies in its shape (or near the aimed tile) that face the caster
		var reach := maxi(ability.area_radius, 1)
		var lit: Variant = _radiant_shape(user, ability, _aim_cell)
		for u: Unit in units:
			var in_light: bool = (lit as Array).has(u) if lit != null else Grid.distance(u.cell, _aim_cell) <= reach
			if u != user and u.is_alive() and u.side == user.side and in_light and u.faces(user.cell) and not u.has_status(Tuning.STATUS_SHADED):
				u.add_status(Tuning.STATUS_BLINDED, Tuning.UNTIL_WALKS)
				log_message.emit("%s is Blinded by the light" % u.unit_name)

## Transfixed I / II, at its turn start: it turns to face the one that transfixed it.
func _transfix_turn(unit: Unit) -> void:
	var id := unit.status_in(&"transfixed")
	var by: Variant = unit.item_state.get(&"spooked_by")
	if id == &"" or id == &"transfixed_3" or not (by is Unit) or not is_instance_valid(by):
		return
	var d: Vector2i = (by as Unit).cell - unit.cell
	unit.facing = Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
	log_message.emit("%s can't look away" % unit.unit_name)

## Warm Glow, at its holder's turn start: HP for each enemy facing it.
func _warm_glow(unit: Unit) -> void:
	var each := int(unit.guards.get(&"glow", 0))
	if each <= 0:
		return
	var facing := units.filter(func(u: Unit) -> bool: return u.is_alive() and u.side != unit.side and u.faces(unit.cell)).size()
	var gain := mini(each * facing, unit.max_hp - unit.hp)
	if gain > 0:
		unit.hp += gain
		log_message.emit("%s glows: +%d HP" % [unit.unit_name, gain])

# --- Frostbinder (docs/decisions/combat/2026-11-11-frostbinder-skills.md) -----------------------

## Freeze the Pool: its ice turns back to water when the channel ends.
func _thaw(user: Unit) -> void:
	var cells: Variant = user.item_state.get(&"thaw")
	if cells == null:
		return
	user.item_state.erase(&"thaw")
	for c: Vector2i in cells:
		field.tiles[c] = {"id": &"water", "ticks": Battlefield.LASTS[&"water"] * Battlefield.ROUND_TICKS}
	field.revision += 1
	_ground_changed()

## The Frostbinder's damage riders on one hit: Absolute Zero fizzles off Wet I, Flash Freeze spends Wet I for steps,
## Cold Read reads a still target, Frostbite Mark and Brittle are spent.
func _frost_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if amount <= 0:
		return amount
	if ability.get("needs_wet") == true and not v.has_status(Tuning.STATUS_WET):
		log_message.emit("%s isn't Wet: nothing happens" % v.unit_name)
		return 0
	var steps := 0
	var wet_steps := int(ability.get("consumes_wet_steps") if ability.get("consumes_wet_steps") != null else 0)
	if wet_steps > 0 and v.has_status(Tuning.STATUS_WET):
		v.statuses.erase(Tuning.STATUS_WET)   # Flash Freeze: Consume Wet
		steps += wet_steps
	if ability.get("reads_still") == true and not v.moved:
		steps += 1   # Cold Read
	var mark := int(v.item_state.get(&"frostbite", 0))
	if mark > 0:
		v.item_state.erase(&"frostbite")   # Frostbite Mark: spent on this hit
		steps += mark
	for _s in steps:
		amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
	var brittle := v.status_in(&"brittle")
	if brittle != &"" and ability.damage_type == Ability.DamageType.PHYSICAL:
		amount = roundi(amount * (1.0 + float(Tuning.BRITTLE_MULT[brittle])))
		v.statuses.erase(brittle)
	return amount

## After a Frostbinder skill: Shatterpoint thaws its area's ice, Glaze lays ice under the target, Frostbite Mark marks it.
func _after_frost(user: Unit, ability: Ability, victims: Array) -> void:
	if ability.get("shatters") == true:   # Shatterpoint: the ice in its area turns to water
		for c: Vector2i in _ground_cells(ability, _aim_cell):
			if field.surface_at(c) == &"ice":
				field.tiles[c] = {"id": &"water", "ticks": Battlefield.LASTS[&"water"] * Battlefield.ROUND_TICKS}
		field.revision += 1
		_ground_changed()
	var mark := int(ability.get("frostbite_steps") if ability.get("frostbite_steps") != null else 0)
	if mark > 0 and not victims.is_empty():
		(victims[0] as Unit).item_state[&"frostbite"] = mark
		log_message.emit("%s is marked by frostbite" % (victims[0] as Unit).unit_name)
	if ability.get("glazes") == true and not victims.is_empty() and channels.has(user):
		var c: Vector2i = (victims[0] as Unit).cell
		var ticks := 0
		for o: Vector2i in own_ice(user):
			ticks = maxi(ticks, int(field.tiles[o]["ticks"]))
		field.tiles[c] = {"id": &"ice", "ticks": maxi(ticks, Battlefield.ROUND_TICKS)}
		(channels[user] as Array).append(c)
		field.revision += 1
		_ground_changed()
		log_message.emit("Ice spreads under %s" % (victims[0] as Unit).unit_name)

## Frozen III and Encased, at the unit's turn start: it loses the turn (a boss's Frozen was made Chilled II). -> whether it did.
func _iced_turn(unit: Unit) -> bool:
	if unit.has_status(&"engulfed_3"):   # Engulfed III: it burns, and loses the turn
		unit.statuses.erase(&"engulfed_3")
		_apply_damage(null, unit, _fire_taken(unit, Rules.roll_dice(rng, Tuning.ENGULFED_DICE)), {}, Ability.DamageType.MAGICAL)
		unit.ct -= 100
		log_message.emit("%s is engulfed and loses the turn" % unit.unit_name)
		return true
	if unit.has_status(&"petrified_3"):   # Petrified III: turned to stone, it loses the turn
		unit.statuses.erase(&"petrified_3")
		unit.ct -= 100
		log_message.emit("%s is stone and loses the turn" % unit.unit_name)
		return true
	if unit.has_status(&"snared_3"):   # Snared III: bound fast, it loses the turn
		unit.statuses.erase(&"snared_3")
		unit.ct -= 100
		log_message.emit("%s is bound fast and loses the turn" % unit.unit_name)
		return true
	if unit.has_status(&"transfixed_3"):   # Transfixed III: it stares, and loses the turn
		unit.statuses.erase(&"transfixed_3")
		unit.ct -= 100
		log_message.emit("%s is transfixed and loses the turn" % unit.unit_name)
		return true
	var frozen := unit.has_status(Tuning.STATUS_FROZEN)
	var encased := unit.has_status(Tuning.STATUS_ENCASED)
	if not frozen and not encased:
		return false
	unit.statuses.erase(Tuning.STATUS_FROZEN)
	unit.statuses.erase(Tuning.STATUS_ENCASED)
	unit.item_state.erase(&"encase_used")
	unit.ct -= 100
	log_message.emit("%s is %s and loses the turn" % [unit.unit_name, "frozen" if frozen else "encased in ice"])
	return true

# --- Tidecaller (docs/decisions/combat/2026-11-11-tidecaller-skills.md) -------------------------

var _aim_dir := Vector2i.ZERO   # the use under way's second-click direction or offset (Water Tentacle reads it)
var _aim_cell := Vector2i.ZERO   # the use under way's aimed tile (Shatterpoint reads it)

## The water tiles `user` holds by channeling.
func own_water(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"water")

## The ice tiles `user` holds by channeling.
func own_ice(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"ice")

## What a Bound skill starts from: the caster's channeled water or ice.
func own_ground(user: Unit) -> Array:
	return own_water(user) + own_ice(user) + own_light(user) + own_fire(user) + own_grove(user) + own_brambles(user) + own_stone(user) + own_tremor(user)

## The bramble tiles `user` holds by channeling (Bramble Patch, Hedge Line).
func own_brambles(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"brambles")

## The Grove tiles `user` holds by channeling.
func own_grove(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"grove")

## The fire and oil tiles `user` holds by channeling (Wildfire, Wall of Flame, Fuel Line).
func own_fire(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) in [&"fire", &"oil"])

## The light tiles `user` holds by channeling (Halo, Lighthouse).
func own_light(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"light")

func _in_own_water(owner: Unit, u: Unit) -> bool:
	return u != null and own_water(owner).has(u.cell)

## Rules.bound_origin: the tile of `user`'s water nearest `aim`, or (-999, -999).
func _bound_origin(user: Unit, aim: Vector2i) -> Vector2i:
	var best := Vector2i(-999, -999)
	for c: Vector2i in own_ground(user):
		if best.x == -999 or Grid.distance(c, aim) < Grid.distance(best, aim):
			best = c
	return best

## Walking costs for `unit`: the ground's, and Held I makes every tile out of water cost one more.
func move_costs_for(unit: Unit) -> Dictionary:
	var out := field.move_costs()
	if unit != null and unit.status_in(&"held") == &"held_1":
		var r := unit.walk_budget() + 1
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				var c := unit.cell + Vector2i(x, y)
				if absi(x) + absi(y) <= r and field.surface_at(c) != &"water":
					out[c] = int(out.get(c, 0)) + 1
	return out

## Spring: the channeled water follows its caster, keeping its ticks.
func _move_spring(unit: Unit) -> void:
	if not unit.item_state.has(&"spring") or not channels.has(unit):
		return
	var ticks := 0
	for c: Vector2i in channels[unit]:
		if field.tiles.has(c):
			ticks = maxi(ticks, int(field.tiles[c]["ticks"]))
			field.tiles.erase(c)
	var cells: Array = []
	var r := int(unit.item_state.get(&"spring_r", 1))
	for d: Vector2i in _square(Vector2i.ZERO, r).filter(func(o: Vector2i) -> bool: return absi(o.x) + absi(o.y) <= r):
		var c := unit.cell + d
		if grid.has_tile(c) and not grid.walls.has(c) and ticks > 0:
			field.tiles[c] = {"id": unit.item_state[&"spring"], "ticks": ticks}
			cells.append(c)
	channels[unit] = cells
	field.revision += 1
	_ground_changed()

## Shell Rise: an ally in a guarding Tidecaller's water gains Barrier before the hit.
func _shell_rise(v: Unit) -> void:
	for g: Unit in units:
		var sides := int(g.guards.get(&"shell", 0))
		if sides <= 0 or g.side != v.side or not _in_own_water(g, v):
			continue
		g.guards.erase(&"shell")
		var gain := mini(Rules.roll_dice(rng, "1d%d" % sides), maxi(v.max_magic_barrier - v.magic_barrier, 0))
		v.magic_barrier += gain
		log_message.emit("A shell of water rises around %s: +%d Barrier" % [v.unit_name, gain])
		return

## Siphon: damage to a Wet I enemy restores that much Barrier to the user's nearest ally.
func _siphon(user: Unit, amount: int) -> void:
	var near: Unit = null
	for u: Unit in units:
		if u != user and u.is_alive() and u.side == user.side and (near == null or Grid.distance(u.cell, user.cell) < Grid.distance(near.cell, user.cell)):
			near = u
	if near != null:
		var gain := mini(amount, maxi(near.max_magic_barrier - near.magic_barrier, 0))
		near.magic_barrier += gain
		if gain > 0:
			log_message.emit("%s siphons %d Barrier to %s" % [user.unit_name, gain, near.unit_name])

# --- Windwalker (docs/decisions/combat/2026-11-11-windwalker-skills.md) -------------------------

## Where the board's wind blows (Drift Bank). It starts east; nothing turns it yet.
var wind_heading := Vector2i(1, 0)

## The tiles a channel holds: a crosswise wall (Fogbank, Wind Wall), else the skill's area.
func _channel_cells(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	match ability.get("channel_shape"):
		&"wall2":   # Stone Wall: 2 tiles across the line from the caster
			var dw := _axis_dir(user.cell, cell)
			return [cell, cell + (Vector2i(dw.y, dw.x) if dw != Vector2i.ZERO else Vector2i(0, 1))]
		&"shove2":   # Shove: the tile and the next one the way it points
			var ds := _axis_dir(user.cell, cell)
			return [cell, cell + (ds if ds != Vector2i.ZERO else Vector2i(1, 0))]
		&"tremor2":   # Tremor Pulse: within 2 of the caster, moving with it
			return _square(user.cell, 2).filter(func(c: Vector2i) -> bool: return Grid.distance(c, user.cell) <= 2)
		&"square2":   # Tide Pool
			return [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]
		&"line4_at":   # Hedge Line: 4 tiles from the aimed tile, on away from the caster
			var dh := cell - user.cell
			var dirh := Vector2i(signi(dh.x), 0) if absi(dh.x) >= absi(dh.y) else Vector2i(0, signi(dh.y))
			if dirh == Vector2i.ZERO:
				dirh = Vector2i(1, 0)
			var outh: Array = []
			for k in 4:
				outh.append(cell + dirh * k)
			return outh
		&"line4":   # Fuel Line: 4 tiles from the caster toward the aim
			var dl := cell - user.cell
			var dirl := Vector2i(signi(dl.x), 0) if absi(dl.x) >= absi(dl.y) else Vector2i(0, signi(dl.y))
			var outl: Array = []
			for k in range(1, 5):
				outl.append(user.cell + dirl * k)
			return outl
		&"beam":   # Lighthouse: 5 tiles from the caster toward the aim
			var d := cell - user.cell
			var dir := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
			user.item_state[&"beam"] = dir
			return _beam_cells(user, dir)
		&"spring":   # around the caster, moving with it
			return [user.cell, user.cell + Vector2i(1, 0), user.cell + Vector2i(-1, 0), user.cell + Vector2i(0, 1), user.cell + Vector2i(0, -1)]
		&"freeze":   # Freeze the Pool: the water in a 3x3
			var out: Array = []
			for x in range(-1, 2):
				for y in range(-1, 2):
					if field.surface_at(cell + Vector2i(x, y)) == &"water":
						out.append(cell + Vector2i(x, y))
			return out
		&"moat":   # around an ally, its tile dry
			return [cell + Vector2i(1, 0), cell + Vector2i(-1, 0), cell + Vector2i(0, 1), cell + Vector2i(0, -1)]
	var width := int(ability.get("wall_width") if ability.get("wall_width") != null else 0)
	if width <= 0:
		return _ground_cells(ability, cell)
	var d := cell - user.cell
	var across := Vector2i(0, 1) if absi(d.x) >= absi(d.y) else Vector2i(1, 0)
	var out: Array = []
	for k in range(-(width / 2), width / 2 + 1):
		out.append(cell + across * k)
	return out

## Fogbank: thick smoke strictly between two tiles.
func _fog_between(from: Vector2i, to: Vector2i) -> bool:
	return _surface_between(from, to, &"thick_smoke") or _surface_between(from, to, &"stone")   # and stone (Pillar, Wall)

## Wind Wall: its wall strictly between two tiles.
func _wind_wall_between(from: Vector2i, to: Vector2i) -> bool:
	return _surface_between(from, to, &"wind_wall")

func _surface_between(from: Vector2i, to: Vector2i, id: StringName) -> bool:
	if field == null or from == to:
		return false
	for c: Vector2i in SpellGeo.line(from, to):
		if c != from and c != to and field.surface_at(c) == id:
			return true
	return false

## Counter-Gust: an ally's guard within 4 cancels the next push or pull an enemy puts on `victim`.
func _gust_cancels(attacker: Unit, victim: Unit) -> bool:
	if attacker == null or attacker.side == victim.side:
		return false
	for g: Unit in units:
		var left := int(g.guards.get(&"counter", 0))
		if left > 0 and g.side == victim.side and g.is_alive() and not g.is_down() and Grid.distance(g.cell, victim.cell) <= 4:
			g.guards[&"counter"] = left - 1
			log_message.emit("%s's Counter-Gust holds %s in place" % [g.unit_name, victim.unit_name])
			return true
	return false

## Drift Bank: its smoke moves one tile along the Wind Heading.
func _drift(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	if not channels.has(owner):
		board_objects.erase(o)
		return
	var moved: Array = []
	var keep := {}
	for c: Vector2i in channels[owner]:
		if field.tiles.has(c):
			keep[c] = field.tiles[c]["ticks"]
			field.tiles.erase(c)
	for c: Vector2i in keep.keys():
		var to: Vector2i = c + wind_heading
		if grid.has_tile(to) and not grid.walls.has(to):
			field.tiles[to] = {"id": &"smoke", "ticks": keep[c]}
			moved.append(to)
	channels[owner] = moved
	field.revision += 1
	_ground_changed()

## Gust Front: its wall pushes everyone on it one tile on, then moves on itself.
func _front_pulse(o: Dictionary) -> void:
	var dir: Vector2i = o["dir"]
	var across := Vector2i(0, 1) if dir.x != 0 else Vector2i(1, 0)
	for k in range(-2, 3):
		var c: Vector2i = o["cell"] + across * k
		var u := unit_at(c)
		if u != null and u != o["owner"] and not WeaponVariants.unpushable(u) and not _gust_cancels(o["owner"], u) and _free_tile(c + dir):
			u.cell = c + dir
			u.height = grid.height_at(u.cell)
			_sync_follow_casts(u)
			_enter_ground(u)
	o["cell"] = o["cell"] + dir
	o["ticks"] -= 1
	if o["ticks"] <= 0:
		board_objects.erase(o)

## The Windwalker's moves. `dir` is the second click's direction where the skill asks for one.
func _use_wind_skill(user: Unit, ability: Ability, cell: Vector2i, dir: Vector2i, tier: int) -> bool:
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	if ability.get("aim_direction") == true and ability.get("aim_two") != true and absi(dir.x) + absi(dir.y) != 1:
		log_message.emit("Pick a direction: a tile beside the target")
		return false
	var n := int(ability.get("wind_tiles"))
	var target := unit_at(cell)
	var enemy_moved := false
	var plan := Callable()
	match ability.get("wind"):
		&"nudge":
			if target == null or WeaponVariants.unpushable(target):
				log_message.emit("No unit to move there")
				return false
			enemy_moved = target.side != user.side
			plan = func() -> void: _slide(target, dir, n, user)
		&"slipstream":
			if target == null or target.side != user.side:
				log_message.emit("Choose an ally")
				return false
			plan = func() -> void:
				var land := target.cell
				for k in range(1, n + 1):
					var c := target.cell + dir * k
					if not grid.has_tile(c) or grid.walls.has(c):
						break
					if _free_tile(c):
						land = c
				if land != target.cell:
					_leap(target, land)
		&"haul":
			if target == null or target.side != user.side or target == user:
				log_message.emit("Choose an ally")
				return false
			plan = func() -> void:
				var best := Vector2i(-999, -999)
				for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
					var t := user.cell + d
					if _free_tile(t) and (best.x == -999 or Grid.distance(t, target.cell) < Grid.distance(best, target.cell)):
						best = t
				if best.x != -999:
					_leap(target, best)
		&"swap":
			var d := cell - user.cell
			if target == null or target == user or (d.x != 0 and d.y != 0):
				log_message.emit("Choose a unit in a straight line")
				return false
			var step := d.clampi(-1, 1)
			var c := cell + step
			var partner: Unit = null
			while grid.has_tile(c) and not grid.walls.has(c):
				partner = unit_at(c)
				if partner != null:
					break
				c += step
			if partner == null:
				log_message.emit("Nobody behind it on the line")
				return false
			enemy_moved = target.side != user.side or partner.side != user.side
			plan = func() -> void:
				var a := target.cell
				target.cell = partner.cell
				partner.cell = a
				for u: Unit in [target, partner]:
					u.height = grid.height_at(u.cell)
					_sync_follow_casts(u)
					_enter_ground(u)
		&"vortex":
			plan = func() -> void:
				var near: Array = units.filter(func(u: Unit) -> bool: return u.is_alive() and u != user and Grid.distance(u.cell, cell) <= ability.area_radius and u.cell != cell)
				near.sort_custom(func(a: Unit, b: Unit) -> bool: return Grid.distance(a.cell, cell) < Grid.distance(b.cell, cell))
				for u: Unit in near:
					var d := cell - u.cell
					var step := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
					if not WeaponVariants.unpushable(u) and not _gust_cancels(user, u) and _free_tile(u.cell + step):
						u.cell += step
						u.height = grid.height_at(u.cell)
						_sync_follow_casts(u)
						_enter_ground(u)
		&"whirl":
			plan = func() -> void: _whirl(user, cell, n)
		&"drive":
			var id := field.surface_at(cell)
			if not (id in [&"fire", &"oil", &"water", &"smoke"]):
				log_message.emit("No fire, oil, water or smoke there")
				return false
			plan = func() -> void: _drive_surface(cell, id, dir, n)
		&"grasp":   # Grasping Tide: into the nearest free tile of your water
			if target == null or target.side == user.side:
				log_message.emit("Choose an enemy")
				return false
			plan = func() -> void:
				var best := Vector2i(-999, -999)
				for c: Vector2i in own_water(user):
					if _free_tile(c) and (best.x == -999 or Grid.distance(c, target.cell) < Grid.distance(best, target.cell)):
						best = c
				if best.x != -999 and not WeaponVariants.unpushable(target) and not _gust_cancels(user, target):
					_leap(target, best)
		&"crest":   # Wave Crest: enemies beside your water pushed away from it
			plan = func() -> void:
				var water := own_water(user)
				for u: Unit in units.duplicate():
					if not u.is_alive() or u.side == user.side or water.has(u.cell):
						continue
					for c: Vector2i in water:
						if Grid.distance(c, u.cell) == 1:
							_slide(u, u.cell - c, n, user)
							break
		&"whirlpool":   # units in your water within the radius pulled toward the tile
			if not own_water(user).has(cell):
				log_message.emit("Aim at a tile of your water")
				return false
			plan = func() -> void:
				var water := own_water(user)
				for u: Unit in units:
					if not u.is_alive() or not water.has(u.cell) or u.cell == cell or Grid.distance(u.cell, cell) > n:
						continue
					var d := cell - u.cell
					var step := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
					if not WeaponVariants.unpushable(u) and _free_tile(u.cell + step):
						u.cell += step
						u.height = grid.height_at(u.cell)
						_sync_follow_casts(u)
						_enter_ground(u)
		&"spout":   # Spout Lift: an ally in your water to another free tile of it
			var to := cell + dir
			if target == null or target.side != user.side or not own_water(user).has(target.cell) or not own_water(user).has(to) or not _free_tile(to):
				log_message.emit("Pick an ally in your water, then a free tile of it")
				return false
			plan = func() -> void: _leap(target, to)
		&"redirect":
			var cast: PendingCast = null
			for pc: PendingCast in pending_casts:
				if pc.caster.side != user.side and (pc.cell == cell or (pc.target != null and pc.target.cell == cell)):
					cast = pc
			if cast == null:
				log_message.emit("No enemy charge lands there")
				return false
			plan = func() -> void:
				cast.target = null
				cast.cell = cell + dir * n
				log_message.emit("%s's charge now lands at %s" % [cast.caster.unit_name, str(cast.cell)])
	var pay_tier := tier + (1 if enemy_moved and ability.get("enemy_energy_extra") == true else 0)
	if not user.can_pay_energy(ability, pay_tier):
		log_message.emit("Moving an enemy needs %d Energy" % user.energy_cost_of(ability, pay_tier))
		return false
	user.spend(ability, pay_tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	plan.call()
	_ground_changed()
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	return true

## Nudge: `u` slides up to `tiles` along `dir`, stopping at anything.
func _slide(u: Unit, dir: Vector2i, tiles: int, by: Unit) -> void:
	if _gust_cancels(by, u):
		return
	for _i in tiles:
		if not _free_tile(u.cell + dir):
			break
		u.cell += dir
		u.height = grid.height_at(u.cell)
		unit_stepped.emit(u, u.cell)   # the view slides it tile by tile, not a jump
	_sync_follow_casts(u)
	_enter_ground(u)

## Whirl: the units next to `center` step `places` around it clockwise, their facings turning with them.
func _whirl(user: Unit, center: Vector2i, places: int) -> void:
	const RING: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	var moving: Array = []
	for i in 4:
		var u := unit_at(center + RING[i])
		if u != null and not WeaponVariants.unpushable(u) and not _gust_cancels(user, u):
			moving.append([u, i])
	var leaving := {}
	for row: Array in moving:
		leaving[(row[0] as Unit).cell] = true
	for row: Array in moving:
		var u: Unit = row[0]
		var to: Vector2i = center + RING[(int(row[1]) + places) % 4]
		var blocked := not grid.has_tile(to) or grid.walls.has(to) or ((unit_at(to) != null or down_at(to) != null) and not leaving.has(to))
		if blocked:
			continue
		u.cell = to
		u.height = grid.height_at(to)
		for _p in places:
			u.facing = Vector2i(-u.facing.y, u.facing.x)   # a quarter turn clockwise: not the unit's own turn
		_sync_follow_casts(u)
	for row: Array in moving:
		_enter_ground(row[0])

## Cinder Drive: the joined surface at `cell` slides `tiles` along `dir`, keeping each tile's ticks.
func _drive_surface(cell: Vector2i, id: StringName, dir: Vector2i, tiles: int) -> void:
	var keep := {}
	for c: Vector2i in field.connected(cell, id):
		keep[c] = field.tiles[c]["ticks"]
		field.tiles.erase(c)
	for c: Vector2i in keep.keys():
		var to: Vector2i = c + dir * tiles
		if grid.has_tile(to) and not grid.walls.has(to):
			field.tiles[to] = {"id": id, "ticks": keep[c]}
	field.revision += 1

# --- Thunderer (docs/decisions/combat/2026-11-11-thunderer-skills.md) ---------------------------

## Orbs, held charges and rolling strikes that live on the timeline: {kind, owner, cell, ticks, dice, ...}.
var board_objects: Array = []

## The victims of a Thunderer shape at `cell`, or null when `ability` has none.
func _thunder_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	var out: Array = []
	var reach := int(ability.get("tentacle") if ability.get("tentacle") != null else 0)
	if reach > 0:   # Water Tentacle: a line from the aimed water tile in the chosen direction
		if _aim_dir == Vector2i.ZERO or not own_water(user).has(cell):
			return out
		for k in range(1, reach + 1):
			var u := unit_at(cell + _aim_dir * k)
			if u != null and u != user:
				out.append(u)
		return out
	if ability.get("water_allies") == true:   # Wellspout: every ally in your water
		for u: Unit in units:
			if u.is_alive() and u.side == user.side and _in_own_water(user, u):
				out.append(u)
		return out
	var jumps := int(ability.get("arc_jumps") if ability.get("arc_jumps") != null else 0)
	if jumps > 0:   # Arc Jump: the target, then the nearest other unit within 2 of the last, again and again
		var last := unit_at(cell)
		if last == null:
			return out
		out.append(last)
		for _j in jumps:
			var next: Unit = null
			for u: Unit in units:
				if u != user and u.is_alive() and not out.has(u) and Grid.distance(u.cell, last.cell) <= 2 and (next == null or Grid.distance(u.cell, last.cell) < Grid.distance(next.cell, last.cell)):
					next = u
			if next == null:
				break
			out.append(next)
			last = next
		return out
	if ability.get("bridges") == true:   # Bridge: the target, its nearest fellow within 4, and every unit on the line between
		var a := unit_at(cell)
		if a == null or a.side == user.side:
			return out
		var b := _nearest_enemy_to(user, a, 4)
		out.append(a)
		if b == null:
			return out
		for c: Vector2i in SpellGeo.line(a.cell, b.cell):
			var u := unit_at(c)
			if u != null and u != user and not out.has(u):
				out.append(u)
		if not out.has(b):
			out.append(b)
		return out
	if ability.get("hollow") == true:   # Eyewall: the ring, not its center
		for u: Unit in units:
			var d := Grid.distance(u.cell, cell)
			if u.is_alive() and u != user and d >= 1 and d <= ability.area_radius:
				out.append(u)
		return out
	var width := int(ability.get("band_width") if ability.get("band_width") != null else 0)
	if width > 0:   # Sheet Lightning: a band across the target, crosswise to the caster
		var d := cell - user.cell
		var across := Vector2i(0, 1) if absi(d.x) >= absi(d.y) else Vector2i(1, 0)
		for k in range(-(width / 2), width / 2 + 1):
			var u := unit_at(cell + across * k)
			if u != null and u != user:
				out.append(u)
		return out
	if ability.get("pool_except_target") == true:   # Ground Fault: everyone else in the target's water
		var t := unit_at(cell)
		if t == null or field.surface_at(t.cell) != &"water":
			return out
		for c: Vector2i in field.connected(t.cell, &"water"):
			var u := unit_at(c)
			if u != null and u != t and u != user:
				out.append(u)
		return out
	if ability.get("smoke_pool") == true:   # Smoke Arc: everyone in the joined smoke
		if field.surface_at(cell) != &"smoke":
			return out
		for c: Vector2i in field.connected(cell, &"smoke"):
			var u := unit_at(c)
			if u != null and u != user:
				out.append(u)
		return out
	if ability.get("insulates") == true:   # Faraday Veil: allies within the area
		for u: Unit in units:
			if u.is_alive() and u.side == user.side and Grid.distance(u.cell, cell) <= ability.area_radius:
				out.append(u)
		return out
	return null

## Lightning's reach: Insulated units are passed by; a Conductive one carries it to each enemy within its reach.
func _lightning_reach(user: Unit, out: Array) -> Array:
	var kept: Array = out.filter(func(u: Unit) -> bool: return not u.has_status(Tuning.STATUS_INSULATED))
	for v: Unit in kept.duplicate():
		var r := int(Tuning.CONDUCTIVE_REACH.get(v.status_in(&"conductive"), 0))
		if r <= 0:
			continue
		for u: Unit in units:
			if u.is_alive() and u.side != user.side and not kept.has(u) and Grid.distance(u.cell, v.cell) <= r and not u.has_status(Tuning.STATUS_INSULATED):
				kept.append(u)
	return kept

## Crowd Surge and Discharge roll more dice this use: a copy with the steps in place.
func _stepped_for_use(user: Unit, ability: Ability, cell: Vector2i) -> Ability:
	if not ability is SkillDef:
		return ability
	var steps := 0
	var most := int(ability.get("crowd_steps_max"))
	if most > 0:
		var t := unit_at(cell)
		if t != null:
			for u: Unit in units:
				if u != t and u.is_alive() and u.side != user.side and Grid.distance(u.cell, t.cell) <= 1:
					steps += 1
		steps = mini(steps, most)
	if ability.get("discharges") == true:
		steps = int(user.item_state.get(&"charge", 0))
		user.item_state[&"charge"] = 0
		if steps > 0:
			log_message.emit("%s discharges %d Charge" % [user.unit_name, steps])
	if steps <= 0:
		return ability
	return (ability as SkillDef).with_dice(Rules.steps_dice(ability.damage_dice, steps))

## After a Thunderer skill: Borrowed Lightning's share on the ally.
func _after_thunder(user: Unit, ability: Ability, victims: Array) -> void:
	var share := float(ability.get("arcing_share") if ability.get("arcing_share") != null else 0.0)
	if share > 0.0 and not victims.is_empty():
		(victims[0] as Unit).item_state[&"arcing_share"] = share
	_after_frost(user, ability, victims)
	_after_radiance(user, ability, victims)
	_after_fire(user, ability, victims)
	_after_mend(user, ability, victims)
	_after_thorn(user, ability, victims)
	_after_tremor(user, ability, victims)
	var wash := int(ability.get("rinse") if ability.get("rinse") != null else 0)
	if wash > 0 and not victims.is_empty():   # Rinse: the larger pile first
		var v: Unit = victims[0]
		for _i in wash:
			if v.fracture_stacks >= v.armor_shred_stacks and v.fracture_stacks > 0:
				v.fracture_stacks -= 1
			elif v.armor_shred_stacks > 0:
				v.armor_shred_stacks -= 1
		log_message.emit("%s is rinsed clean" % v.unit_name)

## Discharge's Charge: a turn with no lightning cast stores one, up to CHARGE_MAX, for a unit that knows Discharge.
func _gain_charge(unit: Unit) -> void:
	if unit.item_state.has(&"lightning_cast") or not unit.abilities.any(func(a: Ability) -> bool: return a.get("discharges") == true):
		return
	unit.item_state[&"charge"] = mini(int(unit.item_state.get(&"charge", 0)) + 1, Tuning.CHARGE_MAX)

## Linked: damage to a Linked unit also deals its share to the unit it is tied to.
func _linked_share(attacker: Unit, victim: Unit, amount: int, info: Dictionary) -> void:
	var id := victim.status_in(&"linked")
	var tie: Variant = victim.item_state.get(&"linked_to")
	if id == &"" or info.get("linked", false) or amount <= 0 or not (tie is Unit) or not (tie as Unit).is_alive():
		return
	var part := roundi(amount * float(Tuning.LINKED_SHARE[id]))
	if part > 0:
		log_message.emit("%s takes %d through the link" % [(tie as Unit).unit_name, part])
		_apply_damage(attacker, tie, part, {"linked": true, "burden": true}, Ability.DamageType.MAGICAL)

## Borrowed Lightning: the strike runs through the target's water, hitting every other unit in it for the share. Once.
func _arc_through_water(user: Unit, v: Unit, dealt: int) -> void:
	var share := float(user.item_state.get(&"arcing_share", 0.5))
	user.statuses.erase(Tuning.STATUS_ARCING)
	user.item_state.erase(&"arcing_share")
	if field.surface_at(v.cell) != &"water":
		return
	for c: Vector2i in field.connected(v.cell, &"water"):
		var u := unit_at(c)
		if u != null and u != v and u != user and u.is_alive() and not u.has_status(Tuning.STATUS_INSULATED):
			_apply_damage(user, u, maxi(roundi(dealt * share), 1), {}, Ability.DamageType.MAGICAL)
	log_message.emit("%s's strike arcs through the water" % user.unit_name)

## Thunder Orb, Thunderhead, Rolling Thunder, Ball Lightning: put their object on the board.
func _use_board_skill(user: Unit, ability: Ability, cell: Vector2i, tier: int) -> bool:
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	var kind: StringName = ability.get("board_object")
	var o := {"kind": kind, "owner": user, "dice": String(ability.get("object_dice")), "ticks": int(ability.get("object_ticks"))}
	var d := cell - user.cell
	var straight := d != Vector2i.ZERO and (d.x == 0 or d.y == 0)
	match kind:
		&"orb", &"roll", &"front":
			if not straight:
				log_message.emit("Aim in a straight line")
				return false
			o["dir"] = d.clampi(-1, 1)
		&"head":
			if field.surface_at(cell) != &"water":
				log_message.emit("Thunderhead needs water")
				return false
			o["pool"] = field.connected(cell, &"water")
		&"ball", &"block":
			if not _free_tile(cell):
				log_message.emit("No free tile there")
				return false
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	match kind:
		&"orb":   # out: the first unit takes the small hit, the orb rests in front of it
			_end_channel(user, "")
			var c: Vector2i = user.cell + o["dir"]
			var rest: Vector2i = user.cell
			for _i in ability.range_tiles:
				if not grid.has_tile(c) or grid.walls.has(c):
					break
				var u := unit_at(c)
				if u != null:
					_apply_damage(user, u, Rules.roll_dice(rng, ability.damage_dice), {}, Ability.DamageType.MAGICAL)
					break
				rest = c
				c += o["dir"]
			if rest == user.cell:
				log_message.emit("No room for the orb")
			else:
				o["cell"] = rest
				board_objects.append(o)
				channels[user] = []
				field.revision += 1
		&"head":
			o["cell"] = cell
			board_objects.append(o)
		&"roll":
			o["cell"] = user.cell + o["dir"]
			o["next"] = 3   # it lands on the first tile after 3 ticks
			board_objects.append(o)
		&"ball":
			o["cell"] = cell
			board_objects.append(o)
		&"block":   # Ice Block: on the aimed tile, and more on the free tiles of your ice beside it
			o["cell"] = cell
			board_objects.append(o)
			var more := int(ability.get("wind_tiles")) - 1
			for side: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
				if more <= 0:
					break
				if own_ice(user).has(cell + side) and _free_tile(cell + side):
					board_objects.append({"kind": &"block", "owner": user, "cell": cell + side, "dice": "", "ticks": 0})
					more -= 1
			field.revision += 1
		&"front":   # the wall starts beside the caster and sweeps on each Pulse
			o["cell"] = user.cell + o["dir"]
			o["next"] = Tuning.PULSE_TICKS
			board_objects.append(o)
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

## One hit from a board object, lightning: Insulated units are passed by.
func _object_hit(o: Dictionary, u: Unit) -> void:
	if u == null or not u.is_alive() or u.has_status(Tuning.STATUS_INSULATED):
		return
	var owner: Unit = o["owner"]
	_apply_damage(owner, u, Rules.roll_dice(rng, o["dice"]), {}, Ability.DamageType.MAGICAL)

## Every tick: orbs count down to their return, held charges to their landing, rolling strikes roll, balls fade.
func _tick_objects() -> void:
	for o: Dictionary in board_objects.duplicate():
		if not board_objects.has(o):
			continue
		match o["kind"]:
			&"orb":
				o["ticks"] -= 1
				if o["ticks"] <= 0:
					_orb_return(o)
			&"head":
				o["ticks"] -= 1
				if o["ticks"] <= 0:
					_head_release(o)
			&"ball":
				o["ticks"] -= 1
				if o["ticks"] <= 0:
					board_objects.erase(o)
			&"seq", &"boulder", &"wallmove", &"seesaw", &"dive", &"slide", &"tunnel", &"sand":
				_tick_tremor_object(o)
			&"drift", &"front", &"wildfire", &"tremor":
				o["next"] -= 1
				if o["next"] <= 0:
					o["next"] = Tuning.PULSE_TICKS
					if o["kind"] == &"tremor":
						_tremor_pulse(o)
					elif o["kind"] == &"drift":
						_drift(o)
					elif o["kind"] == &"wildfire":
						_wildfire(o)
					else:
						_front_pulse(o)
			&"roll":
				o["next"] -= 1
				if o["next"] <= 0:
					var c: Vector2i = o["cell"]
					if not grid.has_tile(c) or grid.walls.has(c) or o["ticks"] <= 0:
						board_objects.erase(o)
						continue
					_object_hit(o, unit_at(c))
					o["cell"] = c + o["dir"]
					o["ticks"] -= 1
					o["next"] = Tuning.PULSE_TICKS

## Thunder Orb comes back: every unit on the line to its caster takes the return hit, until a wall stops it.
func _orb_return(o: Dictionary) -> void:
	board_objects.erase(o)
	field.revision += 1
	var owner: Unit = o["owner"]
	channels.erase(owner)
	if not owner.is_alive():
		return
	for c: Vector2i in SpellGeo.line(o["cell"], owner.cell):
		if c == o["cell"] or c == owner.cell:
			continue
		if not grid.has_tile(c) or grid.walls.has(c):
			break
		_object_hit(o, unit_at(c))
	log_message.emit("%s's orb flies back" % owner.unit_name)

## Thunderhead lands: every unit in its Pool now.
func _head_release(o: Dictionary) -> void:
	board_objects.erase(o)
	var cells: Array = field.connected(o["cell"], &"water") if field.surface_at(o["cell"]) == &"water" else o["pool"]
	for c: Vector2i in cells:
		_object_hit(o, unit_at(c))
	log_message.emit("%s's Thunderhead breaks over the water" % (o["owner"] as Unit).unit_name)

## A unit's turn starts: Ball Lightning strikes around it if it is the owner's enemy; a Thunderhead breaks if it stands in its water.
func _objects_on_turn(unit: Unit) -> void:
	for o: Dictionary in board_objects.duplicate():
		var owner: Unit = o["owner"]
		if owner.side == unit.side:
			continue
		if o["kind"] == &"ball":
			for u: Unit in units:
				if u.is_alive() and Grid.distance(u.cell, o["cell"]) <= 1:
					_object_hit(o, u)
		elif o["kind"] == &"head" and board_objects.has(o):
			_head_watch(unit)

## Thunderhead: an enemy of its caster in its water sets it off (it releases as an Instant would).
func _head_watch(unit: Unit) -> void:
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] != &"head" or (o["owner"] as Unit).side == unit.side or not board_objects.has(o):
			continue
		if field.surface_at(unit.cell) == &"water" and field.connected(o["cell"], &"water").has(unit.cell):
			_head_release(o)

# --- Pathfinder (docs/decisions/combat/2026-11-11-pathfinder-skills.md) -------------------------

## Closing In: `mover` ended its walk within 2 of an enemy of its, nearer than it started. It stays so until its next turn,
## and an Interdict Shot window opens for that unit's side.
func _note_closing(mover: Unit, start: Vector2i) -> void:
	if not mover.is_alive():
		return
	for a: Unit in units:
		if a.side == mover.side or not a.is_alive() or a.is_down():
			continue
		var d := Grid.distance(mover.cell, a.cell)
		if d <= 2 and d < Grid.distance(start, a.cell):
			mover.item_state[&"closing_in"] = a
			for u: Unit in units:
				if u.side != a.side or u == a:
					continue
				var window := {"kind": &"closing", "attacker": mover, "victim": a, "stacks": 0, "physical": true, "melee": false}
				if _can_react(u, window, true):
					_windows.append(window)
					return
			return

## Tether: `mover` walked `tiles`; a Pathfinder tethered to it darts after it, as far as it walked, up to its cap.
func _follow_tether(mover: Unit, tiles: int) -> void:
	for g: Unit in units:
		var tether: Variant = g.guards.get(&"tether")
		if tether == null or tether[0] != mover or not _can_guard(g, mover) or tiles <= 0:
			continue
		var budget := mini(tiles, int(tether[1]))
		var info := grid.reach(g.cell, budget, g.jump, occupied(g), move_costs_for(g))
		var best := g.cell
		for c: Vector2i in info["dist"].keys():
			if _free_tile(c) and Grid.distance(c, mover.cell) < Grid.distance(best, mover.cell):
				best = c
		if best != g.cell:
			_leap(g, best)
			log_message.emit("%s follows %s (Tether)" % [g.unit_name, mover.unit_name])

## Trail Runner: tiles of `path` on the Trail of an ally with Trail Runner, the guard's share of them free.
func _trail_free(walker: Unit, path: Array) -> int:
	var best := 0
	for g: Unit in units:
		var share := int(g.guards.get(&"trail_runner", 0))
		if share <= 0 or g == walker or g.side != walker.side:
			continue
		var trail: Array = g.item_state.get(&"trail", [])
		var on := 0
		for c in path:
			if trail.has(c):
				on += 1
		best = maxi(best, floori(on * share / 100.0))
	return best

## Intercept: a ranged attack on an ally within INTERCEPT_RANGE of a guarding Pathfinder deals its cut less, once.
func _intercept(user: Unit, v: Unit, amount: int) -> int:
	if amount <= 0 or user.side == v.side or Grid.distance(user.cell, v.cell) <= 1:
		return amount
	for g: Unit in units:
		var cut := int(g.guards.get(&"intercept", 0))
		if cut <= 0 or g == v or not _can_guard(g, v) or Grid.distance(g.cell, v.cell) > Tuning.INTERCEPT_RANGE:
			continue
		g.guards.erase(&"intercept")
		log_message.emit("%s shoots the shot down: %d%% less" % [g.unit_name, cut])
		return roundi(amount * (1.0 - minf(cut / 100.0, Tuning.DAMAGE_CUT_MAX)))
	return amount

## Drive Back: `v` slides up to `tiles` straight away from the ally of the shooter's next to it, stopping at anything.
func _drive_back(v: Unit, tiles: int, results: Array) -> void:
	var ally: Unit = null
	for u: Unit in units:
		if u.side != v.side and u.is_alive() and Grid.distance(u.cell, v.cell) == 1:
			ally = u
	if ally == null or WeaponVariants.unpushable(v):
		return
	var step := v.cell - ally.cell
	var from := v.cell
	for _i in tiles:
		if not _free_tile(v.cell + step):
			break
		v.cell += step
		v.height = grid.height_at(v.cell)
	if v.cell != from:
		_sync_follow_casts(v)
		_enter_ground(v)
		log_message.emit("%s is driven back from %s" % [v.unit_name, ally.unit_name])
		results.append({"unit": v, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": v.hp, "report": {}, "pushed_from": from, "pushed_height": grid.height_at(from)})

## Spooked, at its turn start: I / II step 1 / 2 tiles away from the one that spooked it, free; III spends its whole walk going away.
func _spooked_step(unit: Unit) -> void:
	var id := unit.status_in(&"spooked")
	var by: Variant = unit.item_state.get(&"spooked_by")
	if id == &"" or not (by is Unit) or not is_instance_valid(by):
		return
	var tiles: int = Tuning.SPOOKED_TILES.get(id, unit.walk_budget())
	var info := grid.reach(unit.cell, tiles, unit.jump, occupied(unit), move_costs_for(unit))
	var best := unit.cell
	for c: Vector2i in info["dist"].keys():
		if _free_tile(c) and Grid.distance(c, (by as Unit).cell) > Grid.distance(best, (by as Unit).cell):
			best = c
	if best == unit.cell:
		return
	if id == &"spooked_3":
		unit.pay_walk(int(info["dist"][best]))
	_leap(unit, best)
	log_message.emit("%s is %s and backs away" % [unit.unit_name, Tuning.status_name(id)])

# --- Skirmisher (docs/decisions/combat/2026-11-11-skirmisher-skills.md) -------------------------

## After a Skirmisher skill: free walking (Flowing Cut, Tumble) and a sooner turn (Keep the Beat, Call the Cue).
func _after_skirmish(user: Unit, ability: Ability, victims: Array) -> void:
	var walk := int(ability.get("grants_walk") if ability.get("grants_walk") != null else 0)
	if walk > 0 and user.is_alive():
		user.stride += float(walk)
		user.free_walk = true
		log_message.emit("%s can walk %d tiles free, with no opportunity attacks" % [user.unit_name, walk])
	var ticks := int(ability.get("hurries") if ability.get("hurries") != null else 0)
	if ticks > 0:
		var who: Unit = user
		if not victims.is_empty() and victims[0] != user and (victims[0] as Unit).side == user.side:
			who = victims[0]   # Call the Cue: the ally
		var gained := who.hurry(ticks)
		var more := int(ability.get("beat_turns") if ability.get("beat_turns") != null else 1) - 1
		if who == user and more > 0:
			user.item_state[&"beat_left"] = [ticks, more]   # Keep the Beat's tiers: the turns after this one too
		log_message.emit("%s's next turn comes %d ticks sooner" % [who.unit_name, gained] if gained > 0 else "%s can't come any sooner this round" % who.unit_name)

## Keep the Beat's tiers, as `unit`'s turn ends: after each later turn, the one after it comes sooner too, within the limit.
func _keep_beat(unit: Unit) -> void:
	var beat: Variant = unit.item_state.get(&"beat_left")
	if beat == null:
		return
	if unit.item_state.get(&"beat_started") != true:
		unit.item_state[&"beat_started"] = true   # the turn it was used in: that one already counted
		return
	unit.hurry(int(beat[0]))
	beat[1] = int(beat[1]) - 1
	if int(beat[1]) <= 0:
		unit.item_state.erase(&"beat_left")
		unit.item_state.erase(&"beat_started")

## After a Deadeye skill: Planted on the user, a Spotter on the ally.
func _after_deadeye(user: Unit, ability: Ability, victims: Array) -> void:
	var reach := int(ability.get("planted_range") if ability.get("planted_range") != null else 0)
	if reach > 0:
		user.statuses[Tuning.STATUS_PLANTED] = Tuning.UNTIL_WALKS
		user.item_state[&"planted_range"] = reach
		log_message.emit("%s plants its feet: +%d range until it walks" % [user.unit_name, reach])
	var spot := int(ability.get("spotter_bonus") if ability.get("spotter_bonus") != null else 0)
	if spot > 0 and not victims.is_empty() and victims[0] != user:
		var ally: Unit = victims[0]
		ally.add_status(Tuning.STATUS_SPOTTER, 2)
		var list: Array = user.item_state.get_or_add(&"spotters", [])
		list.append([ally, spot])
		log_message.emit("%s spots for %s: +%d%% to hit near it" % [ally.unit_name, user.unit_name, spot])

## The enemy of `user` nearest `from`, other than it, within `reach` tiles of it. Null = none.
func _nearest_enemy_to(user: Unit, from: Unit, reach: int) -> Unit:
	var best: Unit = null
	for u: Unit in units:
		if u == from or not u.is_alive() or u.is_down() or u.side == user.side:
			continue
		var d := Grid.distance(u.cell, from.cell)
		if d <= reach and (best == null or d < Grid.distance(best.cell, from.cell)):
			best = u
	return best

# --- Assassin (docs/decisions/combat/2026-11-11-assassin-skills.md) ----------------------------

## Caster -> the tiles its channeled ground holds. While it channels it can walk, but can't strike, react or make
## opportunity attacks; using any skill lets the ground go first. Death, Stunned III or Silenced III break it.
var channels: Dictionary = {}

func _start_channel(user: Unit, ability: Ability, cell: Vector2i) -> void:
	_end_channel(user, "")
	var element: StringName = ability.get("ground")
	var ticks := int(ability.get("channel_ticks"))
	var cells: Array = []
	for c: Vector2i in _channel_cells(user, ability, cell):
		if element == &"stone" and (unit_at(c) != null or down_at(c) != null):
			continue   # a pillar or wall doesn't rise under a unit
		if grid.has_tile(c) and not grid.walls.has(c):
			field.tiles[c] = {"id": element, "ticks": ticks}   # the channel's own surface, whatever was there
			cells.append(c)
	field.revision += 1
	channels[user] = cells
	if ability.get("tremor") == true:   # Tremor Pulse
		board_objects.append({"kind": &"tremor", "owner": user, "next": Tuning.PULSE_TICKS, "ticks": ticks, "dice": Tuning.TREMOR_DICE})
	if ability.get("channel_shape") == &"shove2":   # Shove: the units on it now go, the way it points
		user.item_state[&"shove_dir"] = _axis_dir(user.cell, cell) if cell != user.cell else Vector2i(1, 0)
		for c: Vector2i in cells:
			if unit_at(c) != null:
				_enter_ground(unit_at(c))
	if ability.get("channel_shape") == &"freeze":
		user.item_state[&"thaw"] = cells.duplicate()   # turns back to water when the channel ends
	else:
		user.item_state.erase(&"thaw")
	if ability.get("channel_shape") in [&"spring", &"tremor2"]:
		user.item_state[&"spring"] = element   # the water, light or tremor follows its walk
		user.item_state[&"spring_r"] = 2 if ability.get("channel_shape") == &"tremor2" else 1
	else:
		user.item_state.erase(&"spring")
	if ability.get("hedge") == true:
		user.item_state[&"hedge"] = true   # Hedge Line: a walk into it ends there
	else:
		user.item_state.erase(&"hedge")
	if ability.get("spreads") == true:   # Wildfire
		board_objects.append({"kind": &"wildfire", "owner": user, "next": Tuning.PULSE_TICKS, "ticks": ticks, "dice": ""})
	if ability.get("drifts") == true:
		board_objects.append({"kind": &"drift", "owner": user, "next": Tuning.PULSE_TICKS, "ticks": ticks, "dice": ""})
	_ground_changed()
	log_message.emit("%s channels %s for %d ticks" % [user.unit_name, String(element).capitalize(), ticks])

## The channel ends: its ground goes. `why` = "" stays quiet.
func _end_channel(user: Unit, why: String) -> void:
	if not channels.has(user):
		return
	board_objects = board_objects.filter(func(o: Dictionary) -> bool: return not ((o["kind"] == &"orb" or o["kind"] == &"block") and o["owner"] == user))   # the orb and the blocks go
	for c: Vector2i in channels[user]:
		if field.tiles.has(c) and not field.tiles[c].is_empty():
			field.tiles.erase(c)
	channels.erase(user)
	_thaw(user)
	field.revision += 1
	_ground_changed()
	if why != "":
		log_message.emit("%s %s" % [user.unit_name, why])

## Ends a channel whose caster fell or was Stunned III or Silenced III, and forgets one whose ground ran out.
func _check_channels() -> void:
	for u: Unit in channels.keys():
		if not u.is_alive() or u.is_down() or u.has_status(&"stun") or u.has_status(&"silence"):
			_end_channel(u, "loses the channel")
			continue
		var left := false
		for c: Vector2i in channels[u]:
			if field.tiles.has(c):
				left = true
		if not left and not board_objects.any(func(o: Dictionary) -> bool: return o["kind"] == &"orb" and o["owner"] == u):
			channels.erase(u)
			_thaw(u)

## Vanish, Shadowstep, Slip the Net, Bide and Pass the Baton: they move the user or the turn order, and hit nobody.
func _use_move_skill(user: Unit, ability: Ability, cell: Vector2i, tier: int) -> bool:
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	var dest := Vector2i(-999, -999)
	var other := unit_at(cell)
	match ability.get("moves_user"):
		&"to_own_fire":   # Ember Step
			if not own_fire(user).has(cell) or not _free_tile(cell):
				log_message.emit("Ember Step needs a free tile of your fire")
				return false
			dest = cell
		&"glide":   # Glide: from your ice, slide along it as far as it goes
			var d := cell - user.cell
			if not own_ice(user).has(user.cell) or d == Vector2i.ZERO or (d.x != 0 and d.y != 0):
				log_message.emit("Glide needs you on your ice, aimed in a straight line")
				return false
			var step := d.clampi(-1, 1)
			var land := user.cell
			for _k in int(ability.get("wind_tiles")):
				var c := land + step
				if not own_ice(user).has(c) or not _free_tile(c):
					break
				land = c
			if land == user.cell:
				log_message.emit("No ice to slide on")
				return false
			dest = land
		&"trail":   # Escape Route: any tile of your Trail
			if not (user.item_state.get(&"trail", []) as Array).has(cell) or not _free_tile(cell):
				log_message.emit("Escape Route needs a free tile of your Trail")
				return false
			dest = cell
		&"overtake":   # between an enemy Closing In and its ally
			var ally: Variant = other.item_state.get(&"closing_in") if other != null and other.side != user.side else null
			if ally == null:
				log_message.emit("That enemy isn't Closing In on an ally")
				return false
			var best := Vector2i(-999, -999)
			for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
				var t := other.cell + d
				if _free_tile(t) and Grid.distance(t, user.cell) <= int(ability.range_tiles) + 1 and (best.x == -999 or Grid.distance(t, (ally as Unit).cell) < Grid.distance(best, (ally as Unit).cell)):
					best = t
			if best.x == -999:
				log_message.emit("No free tile between them")
				return false
			dest = best
		&"sidestep":   # not walking: Settled stays, but leaving an enemy's side still draws its attack
			if not _free_tile(cell):
				log_message.emit("No free tile there")
				return false
			var info := grid.reach(user.cell, int(ability.range_tiles), user.jump, occupied(user), {})
			if not info["dist"].has(cell):
				log_message.emit("Out of reach")
				return false
			user.spend(ability, tier)
			ability_used.emit(user, ability, cell)
			log_message.emit("%s sidesteps" % user.unit_name)
			_walk(user, grid.path_to(info["prev"], user.cell, cell))
			return true
		&"to_smoke":
			if field.surface_at(cell) != &"smoke" or not _free_tile(cell):
				log_message.emit("Vanish needs a free Smoke tile")
				return false
			dest = cell
		&"to_tile":
			if not _free_tile(cell):
				log_message.emit("No free tile there")
				return false
			dest = cell
		&"behind":
			if other == null or other.side == user.side:
				log_message.emit("No enemy there")
				return false
			var back := -other.facing if other.facing != Vector2i.ZERO else (other.cell - user.cell).clampi(-1, 1)
			dest = other.cell + back
			if not _free_tile(dest):
				log_message.emit("The tile behind %s isn't free" % other.unit_name)
				return false
	match ability.get("tempo"):
		&"bide":
			if other == null or other.side == user.side:
				log_message.emit("Choose an enemy")
				return false
		&"baton":
			if other == null or other == user or other.side != user.side:
				log_message.emit("Choose an ally")
				return false
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	if dest.x != -999:
		_leap(user, dest)
		if other != null:
			user.face_toward(other.cell)
	if ability.get("tempo") != &"":
		user.item_state[&"tempo"] = [ability.get("tempo"), other]
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	elif ability.get("tempo") == &"bide":
		end_turn.call_deferred()   # Bide ends the turn
	return true

## Bide and Pass the Baton, as the user's turn ends: CT set so the next turn falls where the skill said.
func _apply_tempo(unit: Unit) -> void:
	var t: Variant = unit.item_state.get(&"tempo")
	if t == null:
		return
	unit.item_state.erase(&"tempo")
	var other: Unit = t[1]
	if other == null or not other.is_alive():
		return
	match t[0]:
		&"bide":   # right after `other`: one tick behind it reaching 100
			var ticks := maxi(ceili(float(100 - other.ct) / float(maxi(other.spd, 1))), 0)
			unit.ct = 100 - unit.spd * (ticks + 1)
		&"baton":
			var ct := unit.ct
			unit.ct = other.ct
			other.ct = ct

func _free_tile(c: Vector2i) -> bool:
	if board_objects.any(func(o: Dictionary) -> bool: return (o["kind"] == &"orb" or o["kind"] == &"block") and o["cell"] == c):
		return false
	return grid.has_tile(c) and not grid.walls.has(c) and unit_at(c) == null and down_at(c) == null and field.surface_at(c) != &"stone"

## Isolate: `v` slides up to `tiles` straight away from its nearest ally, stopping at anything in the way.
func _isolate(v: Unit, tiles: int, results: Array) -> void:
	var near: Unit = null
	for u: Unit in units:
		if u != v and u.is_alive() and u.side == v.side and (near == null or Grid.distance(u.cell, v.cell) < Grid.distance(near.cell, v.cell)):
			near = u
	if near == null or WeaponVariants.unpushable(v):
		return
	var d := v.cell - near.cell
	var step := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
	var from := v.cell
	for _i in tiles:
		if not _free_tile(v.cell + step):
			break
		v.cell += step
		v.height = grid.height_at(v.cell)
	if v.cell != from:
		_sync_follow_casts(v)
		_enter_ground(v)
		log_message.emit("%s is cut off from its allies" % v.unit_name)
		results.append({"unit": v, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": v.hp, "report": {}, "pushed_from": from, "pushed_height": grid.height_at(from)})

## Pivot Throw: the two trade tiles, and `v` ends facing away from `user`.
func _pivot(user: Unit, v: Unit) -> void:
	if WeaponVariants.unpushable(v) or not _clear_line(user.cell, v.cell):
		return   # a straight, clear line only
	var a := user.cell
	user.cell = v.cell
	v.cell = a
	user.height = grid.height_at(user.cell)
	v.height = grid.height_at(v.cell)
	_sync_follow_casts(user)
	_sync_follow_casts(v)
	var away := v.cell - user.cell
	v.facing = Vector2i(signi(away.x), 0) if absi(away.x) >= absi(away.y) else Vector2i(0, signi(away.y))   # thrown: not a turn of its own
	user.face_toward(v.cell)
	log_message.emit("%s throws %s past, its back turned" % [user.unit_name, v.unit_name])

## Ambush: an enemy that steps onto the tile a ready Ambusher faces draws its strike (asked, like an opportunity attack).
func _offer_ambush(mover: Unit, step: Vector2i) -> void:
	for u: Unit in units:
		if u == mover or u.side == mover.side or not u.is_alive() or u.is_down() or u.reacted or u.status_in(&"flat_footed") == &"flat_footed_2":
			continue
		if mover.has_status(Tuning.STATUS_CONCEALED):
			continue
		var ambush: Ability = null
		for a: Ability in u.abilities:
			var kind: Variant = a.get("retaliates")
			var turned_in: bool = mover.faces(u.cell) and Vector2i(mover.item_state.get(&"prev_facing", Vector2i.ZERO)) != mover.facing
			var fits: bool = (kind == &"ambush" and u.cell + u.facing == step and not channels.has(u)) or (kind == &"cold_snap" and own_ice(u).has(step)) \
					or (kind == &"glint" and own_light(u).has(step) and turned_in) \
					or (kind == &"backdraft" and own_fire(u).any(func(c: Vector2i) -> bool: return Grid.distance(c, step) == 1))   # Ambush, Cold Snap, Glint, Backdraft Jet
			if fits and a.instant and u.is_available(a) and u.has_weapon_for(a) and not u.on_cooldown(a) and u.can_pay_energy(a) and u.ap >= Tuning.REACTION_AP + u.ap_cost_of(a):
				ambush = a
		if ambush == null:
			continue
		var take: bool = await _ask_reaction(u, mover)
		if not take or state == State.ENDED or not mover.is_alive():
			continue
		u.ap -= Tuning.REACTION_AP
		u.reacted = true
		u.spend(ambush)
		log_message.emit("%s's %s strikes %s" % [u.unit_name, ambush.display_name, mover.unit_name])
		_resolve(u, ambush, [mover], mover.cell, "reaction")
		if presenting:
			await presentation_finished
		if windows_active:
			await reactions_done

## An enemy ended its walk next to a unit that holds a ready Slip the Net: an adjacency window opens for it.
func _note_adjacent(mover: Unit) -> void:
	if not mover.is_alive():
		return
	for u: Unit in units:
		if u.side == mover.side or Grid.distance(u.cell, mover.cell) != 1:
			continue
		var window := {"kind": &"adjacent", "attacker": mover, "victim": u, "stacks": 0, "physical": true, "melee": true}
		if _can_react(u, window, true):
			_windows.append(window)

## The AI's Slip the Net: the free tile in reach farthest from the enemy that stepped in.
func _slip_plan(u: Unit, window: Dictionary) -> Dictionary:
	var a := u.ready_retaliation(window)
	if a == null:
		return {}
	var mover: Unit = window["attacker"]
	var best := Vector2i(-999, -999)
	var r := Rules.range_of(u, a)
	for x in range(-r, r + 1):
		for y in range(-r, r + 1):
			var c := u.cell + Vector2i(x, y)
			if Grid.distance(c, u.cell) <= r and _free_tile(c) and (best.x == -999 or Grid.distance(c, mover.cell) > Grid.distance(best, mover.cell)):
				best = c
	return {} if best.x == -999 else {"cell": u.cell, "ability": a, "aim": best, "score": 1.0}

# --- Sentinel guards (docs/decisions/combat/2026-11-11-sentinel-skills.md) -----------------------

## SkillDef.guard: kept on the user until its next turn starts (Unit.guards). Vigil and Shared Burden keep the ally aimed at.
func _set_guard(user: Unit, ability: Ability, victims: Array) -> void:
	var kind: Variant = ability.get("guard")
	if kind == null or kind == &"":
		return
	var n := int(ability.get("guard_amount"))
	var ally: Unit = victims[0] if not victims.is_empty() else null
	match kind:
		&"wall", &"watch", &"evade":
			user.guards[kind] = n
		&"vigil", &"burden", &"tether":
			if ally != null and ally != user:
				user.guards[kind] = [ally, n]
		&"trail_runner", &"intercept", &"counter", &"shell", &"ward", &"pincer", &"glow", &"rootmend", &"leaf", &"hold", &"barbed":
			user.guards[kind] = n
		&"grapple":   # Grapple: the enemy next to it, held
			if ally != null and ally != user and ally.side != user.side:
				user.guards[kind] = [ally, n]
				ally.item_state[&"grappled_by"] = user
	if kind == &"leaf":
		user.note_item_use(Unit.root_of(ability))   # Last Leaf: once a battle
	log_message.emit("%s: %s until its next turn" % [user.unit_name, ability.display_name])

## An attack aimed at a guarded ally: a Vigil holder steps next to it, then a Shield Wall next to it swaps in and takes
## the hit. -> the victims the attack now has.
func _guard_the_target(user: Unit, ability: Ability, cell: Vector2i, victims: Array) -> Array:
	if victims.size() != 1 or ability.get("heals") == true or ability.damage_dice == "":
		return victims
	var v: Unit = victims[0]
	if v.side == user.side:
		return victims
	_shell_rise(v)
	for g: Unit in units:
		var vigil: Variant = g.guards.get(&"vigil")
		if vigil == null or vigil[0] != v or not _can_guard(g, v) or Grid.distance(g.cell, v.cell) == 1:
			continue
		var best := Vector2i(-999, -999)
		for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
			var t := v.cell + d
			if not grid.has_tile(t) or grid.walls.has(t) or unit_at(t) != null or down_at(t) != null or Grid.distance(g.cell, t) > int(vigil[1]):
				continue
			if best.x == -999 or Grid.distance(g.cell, t) < Grid.distance(g.cell, best):
				best = t
		if best.x != -999:
			g.cell = best
			g.height = grid.height_at(best)
			_sync_follow_casts(g)
			_enter_ground(g)
			log_message.emit("%s steps in beside %s (Vigil)" % [g.unit_name, v.unit_name])
	if ability.roll != Ability.Roll.ATTACK or ability.damage_type != Ability.DamageType.PHYSICAL or ability.area_radius > 0:
		return victims
	for g: Unit in units:
		if int(g.guards.get(&"wall", 0)) <= 0 or not _can_guard(g, v) or Grid.distance(g.cell, v.cell) != 1:
			continue
		var from := g.cell
		g.cell = v.cell
		v.cell = from
		g.height = grid.height_at(g.cell)
		v.height = grid.height_at(v.cell)
		_sync_follow_casts(g)
		_sync_follow_casts(v)
		g.guards[&"wall"] = int(g.guards[&"wall"]) - 1
		log_message.emit("%s swaps in and takes the blow for %s (Shield Wall)" % [g.unit_name, v.unit_name])
		return [g]
	return victims

## `g` can guard `v`: on its side, up and fighting.
func _can_guard(g: Unit, v: Unit) -> bool:
	return g != v and g.side == v.side and g.is_alive() and not g.is_down() and not is_charging(g)

## Shared Burden: the share of `amount` meant for `victim` that a guard takes instead, and that guard. -> [guard, share] or [].
func _burden_share(attacker: Unit, victim: Unit, amount: int) -> Array:
	if attacker == null or attacker.side == victim.side or amount < 2:
		return []
	for g: Unit in units:
		var burden: Variant = g.guards.get(&"burden")
		if burden != null and burden[0] == victim and _can_guard(g, victim):
			return [g, amount / 2]
	return []

## Challenged III: the only unit `u` may attack, or null.
func _challenged_only(u: Unit) -> Unit:
	if u.status_in(&"challenged") != &"challenged_3":
		return null
	return WeaponVariants.challenger_of(u)

## A skill's status on `victim`, from `user`. A Challenged of any tier makes `user` the challenger. -> whether it landed.
func _land_status(user: Unit, victim: Unit, id: StringName, turns: int) -> bool:
	if Tuning.status_family(id) == &"challenged" and user != null:
		return WeaponVariants.challenge_tier(user, victim, id, turns)
	if not victim.add_status(id, turns):
		return false
	if (Tuning.status_family(id) == &"spooked" or Tuning.status_family(id) == &"transfixed") and user != null:
		victim.item_state[&"spooked_by"] = user   # whom it backs away from, or stares at
	if Tuning.status_family(id) == &"linked":   # tied to the nearest other enemy of the caster
		var tie: Unit = null
		for u: Unit in units:
			if u != victim and u.is_alive() and u.side == victim.side and (tie == null or Grid.distance(u.cell, victim.cell) < Grid.distance(tie.cell, victim.cell)):
				tie = u
		victim.item_state[&"linked_to"] = tie
	if Tuning.status_family(id) == &"sunk":
		victim.height = _height_of(victim)
	if Tuning.status_family(id) == &"tangled":   # tied to the nearest other unit of its side
		var knot: Unit = null
		for u: Unit in units:
			if u != victim and u.is_alive() and u.side == victim.side and (knot == null or Grid.distance(u.cell, victim.cell) < Grid.distance(knot.cell, victim.cell)):
				knot = u
		victim.item_state[&"tangled_to"] = knot
	return true

func _apply_skill_status(ability: Ability, victim: Unit, info: Dictionary, user: Unit = null) -> void:
	var id: Variant = ability.get("apply_status")
	if id == null or id == &"" or not victim.is_alive():
		return
	if info.has("hit") and not info["hit"]:
		return
	if info.get("success", false):
		return
	if _land_status(user, victim, id, int(ability.get("apply_status_turns"))):
		log_message.emit("%s is %s" % [victim.unit_name, Tuning.status_name(id)])

func _apply_damage(attacker: Unit, victim: Unit, amount: int, info: Dictionary, damage_type: int = Ability.DamageType.PHYSICAL) -> Dictionary:
	if victim.has_status(Tuning.STATUS_ENCASED) and not victim.item_state.has(&"encase_used") and amount > 0 and attacker != null:
		victim.item_state[&"encase_used"] = true   # Encase: this hit does nothing
		log_message.emit("The ice around %s takes the blow" % victim.unit_name)
		amount = 0
	if damage_type == Ability.DamageType.PHYSICAL and victim.has_status(Tuning.STATUS_HARDWATER) and victim.magic_barrier > 0:
		damage_type = Ability.DamageType.MAGICAL   # Hardwater: the Barrier soaks it
	_linked_share(attacker, victim, amount, info)
	var burden := _burden_share(attacker, victim, amount) if not info.get("burden", false) else []
	if not burden.is_empty():
		amount -= int(burden[1])
		log_message.emit("%s takes %d of it for %s (Shared Burden)" % [burden[0].unit_name, int(burden[1]), victim.unit_name])
		_apply_damage(attacker, burden[0], int(burden[1]), {"burden": true}, damage_type)
	if amount > 0 and (victim.has_status(Tuning.STATUS_STONEFORM) or victim.has_status(&"petrified_3")):
		amount = ceili(amount / 2.0)   # Stoneform, Petrified III: half damage
	if amount > 0 and damage_type == Ability.DamageType.PHYSICAL and victim.has_status(Tuning.STATUS_HOURGLASS) and not info.get("sand", false):
		amount = _hourglass(attacker, victim, amount)
	var taken := ItemEffects.before_hit(attacker, victim, amount, damage_type)
	amount = taken["amount"]
	var report := victim.take_damage(amount, damage_type, attacker, taken["no_stacks"])
	if info.get("fracture_physical", false) and int(report.get("stacks_gained", 0)) > 0:   # Tremor: the stacks are Fracture
		var gained := int(report["stacks_gained"])
		victim.armor_shred_stacks = maxi(victim.armor_shred_stacks - gained, 0)
		victim.fracture_stacks = mini(victim.fracture_stacks + gained, Tuning.MAX_STACKS)
	damage_dealt.emit(attacker, victim, amount, info)
	# Two short lines instead of one long one: what was rolled, then what it did.
	var who := victim.unit_name
	var dmg_text := "no damage" if amount <= 0 else "%d damage" % amount
	if info.has("hit"):
		log_message.emit("Roll %d %+d = %d vs AC %d%s" % [int(info["roll"]), int(info["bonus"]), int(info["roll"]) + int(info["bonus"]), int(info["ac"]),
				{Rules.Mode.ADV: " (Advantage)", Rules.Mode.DIS: " (Disadvantage)"}.get(int(info.get("mode", Rules.Mode.NORMAL)), "")])
		if not info["hit"]:
			log_message.emit("Miss! %s takes no damage" % who)
		else:
			log_message.emit("%s %s takes %s%s" % ["Critical hit!" if info["crit"] else "Hit!", who, dmg_text, _damage_sources(info, amount)])
	elif info.has("success"):
		log_message.emit("%s rolls %d %+d = %d vs DC %d" % [who, int(info["d20"]), int(info["total"]) - int(info["d20"]), int(info["total"]), int(info["dc"])])
		log_message.emit("%s %s takes %s%s" % ["Resisted!" if info["success"] else "Hit!", who, dmg_text, _damage_sources(info, amount)])
	else:
		log_message.emit("%s takes %s%s" % [who, dmg_text, _damage_sources(info, amount)])
	if not victim.is_alive() and _last_leaf(victim):
		victim.hp = 1
	if victim.is_alive():
		_root_mend(victim)
	if victim.is_alive():
		_check_horn(victim)
	var downed := false
	if not victim.is_alive():
		_cancel_casts_of(victim)
		_cancel_casts_targeting(victim)
		if victim.side == Unit.Side.PLAYER:
			downed = true
			victim.go_down(Tuning.DOWN_TURNS)
			unit_downed.emit(victim)
			log_message.emit("%s is Down: %d turns" % [victim.unit_name, victim.down_turns])
		else:
			unit_died.emit(victim)
			log_message.emit("%s falls" % victim.unit_name)
		_rupture(victim)
	return {"unit": victim, "amount": amount, "info": info, "died": not victim.is_alive() and not downed, "downed": downed, "hp_after": victim.hp, "report": report}

## ": 8 1D10, +3 INT, +8 crit, +2 strong": where a hit's damage came from, for the log. "" when there is nothing to split.
func _damage_sources(info: Dictionary, amount: int) -> String:
	var parts: Dictionary = info.get("parts", {})
	if parts.is_empty() or String(parts.get("dice", "")) == "" or amount <= 0:
		return ""
	var out := PackedStringArray(["%d (%s)" % [int(parts["base"]), String(parts["dice"]).to_upper()]])
	var shown := int(parts["base"])
	for row: Array in [[parts["crit"], "crit"], [parts["bonus"], String(info.get("stat_name", ""))], [parts.get("strong", 0), "strong"]]:
		if int(row[0]) != 0:
			out.append("%+d %s" % [int(row[0]), row[1]])
			shown += int(row[0])
	if amount != shown:   # a resisted half, a Wet target, an echo, an Advantage step
		out.append("%+d %s" % [amount - shown, "resisted" if info.get("success", false) else "skill"])
	return ": " + ", ".join(out)

## The first time a unit with a horn falls to half HP and survives, its reinforcements arrive.
func _check_horn(u: Unit) -> void:
	if u.data.horn_unit == null or _horn_blown.has(u) or u.hp * 2 > u.max_hp:
		return
	_horn_blown[u] = true
	log_message.emit("%s sounds the horn!" % u.unit_name)
	for i in u.data.horn_count:
		add_reinforcement(u.data.horn_unit, u.cell)

## Puts a new unit on the nearest free walkable tile to `near` (same side as the horn's enemies). Null when there is no room.
func add_reinforcement(data: Resource, near: Vector2i) -> Unit:
	var taken := occupied()
	var best := Vector2i.ZERO
	var best_d := 1 << 30
	for c: Vector2i in grid.heights.keys():
		var d := Grid.distance(c, near)
		if d < best_d and grid.is_walkable(c) and not taken.has(c):
			best_d = d
			best = c
	if best_d == 1 << 30:
		return null
	var u := Unit.new(data, Unit.Side.ENEMY, best)
	u.set_fight(self)
	u.grant_role_instant()
	u.height = grid.height_at(best)
	units.append(u)
	unit_joined.emit(u)
	return u

# --- Spells (SpellDef) -------------------------------------------------------

## `tier` is the player's per-cast choice (1 = Base). It is paid for in Energy, not learned.
func spell_context(user: Unit, spell: SpellDef, tier: int = 1) -> SpellContext:
	return SpellContext.new(grid, units, user, spell, tier)

## What a spell would do right now with this plan. Pure: nothing is rolled or changed.
func spell_result(user: Unit, spell: SpellDef, plan: SpellPlan) -> SpellResult:
	return spell.behavior().resolve(spell_context(user, spell, plan.tier if plan != null else 1), plan)

## Spells are aimed with a SpellPlan (see spell_targeting.gd). Instant spells resolve now, charged
## ones commit the plan and resolve it later against whoever is there then.
func _use_spell(user: Unit, spell: SpellDef, plan: SpellPlan) -> bool:
	if plan == null:
		log_message.emit("Aim the spell first")
		return false
	var ctx := spell_context(user, spell, plan.tier)
	plan.tier = ctx.tier  # clamped to the spell's max tier
	var cost := user.ap_cost_of(spell, plan.tier)
	if not user.can_afford(cost):
		log_message.emit("Not enough AP for %s at Tier %d: needs %s, %s has %s" % [spell.display_name, plan.tier, ap_str(cost), user.unit_name, ap_str(user.ap)])
		return false
	if not user.can_pay_energy(spell, plan.tier):
		log_message.emit("Not enough Energy for %s at Tier %d: needs %d, %s has %d" % [spell.display_name, plan.tier, spell.energy_cost_for_tier(plan.tier), user.unit_name, user.energy_held()])
		return false
	var err: String = spell.behavior().validate_plan(ctx, plan)
	if err != "":
		log_message.emit(err)
		return false
	if spell.is_charged():
		return _commit_cast(user, spell, plan.cell, plan.lock_unit, plan)
	var result := spell_result(user, spell, plan)
	if result.hits.is_empty():
		log_message.emit("No valid target there")
		return false
	user.spend(spell, plan.tier)
	var focus: Vector2i = result.hits[0]["unit"].cell
	ability_used.emit(user, spell, focus)
	WeaponVariants.on_committed(self, user, spell, focus)
	log_message.emit("%s uses %s (Tier %d, -%s AP)" % [user.unit_name, spell.display_name, plan.tier, ap_str(cost)])
	_resolve(user, spell, result.units(), focus, "", result.scales(), plan.tier)
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	check_end()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	return true

# --- Down, rescue, crystal -----------------------------------------------------

## A Down unit's turn comes round on the clock: one off the counter, and nothing else.
func _begin_turn_for_down(unit: Unit) -> void:
	unit.ct -= 100
	unit.down_turns -= 1
	if unit.down_turns <= 0:
		_become_crystal(unit)
	else:
		log_message.emit("%s is Down: %d turns" % [unit.unit_name, unit.down_turns])
		unit_downed.emit(unit)

func _become_crystal(unit: Unit) -> void:
	unit.down_turns = 0
	unit.is_crystal = true
	log_message.emit("%s is lost to the crystal" % unit.unit_name)
	unit_crystal.emit(unit)
	ground_changed.emit()

func crystal_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for u in units:
		if u.is_crystal:
			out.append(u.cell)
	return out

## A hostile attack on a Down unit: a landed hit takes one off its counter, and that is all it can do.
func _hit_down(user: Unit, v: Unit, ability: Ability) -> Dictionary:
	var info := {}
	var landed := true
	if ability.roll == Ability.Roll.ATTACK:
		info = Rules.attack_roll(rng, user, v, ability, Rules.Mode.NORMAL)
		landed = info["hit"]
	if landed:
		v.down_turns -= 1
		log_message.emit("%s strikes the fallen %s: %d turns" % [user.unit_name, v.unit_name, v.down_turns])
		if v.down_turns <= 0:
			_become_crystal(v)
		else:
			unit_downed.emit(v)
	return {"unit": v, "amount": 0, "info": info, "died": false, "downed": true, "hp_after": 0, "report": {}}

## The Rescue action, when `unit` can pay for it and stands beside a Down ally. Else null.
func rescue_action_for(unit: Unit) -> Ability:
	if not rescue_flask.is_valid() or not unit.is_alive() or not unit.can_afford(Tuning.RESCUE_AP) or not rescue_flask.call(unit, false):
		return null
	if rescue_target_from(unit, unit.cell) == null:
		return null
	if _rescue_action == null:
		_rescue_action = Opportunities.Action.new()
		_rescue_action.op = &"rescue"
		_rescue_action.display_name = "Rescue"
		_rescue_action.effect_text = "Spends a flask charge to stand a Down ally beside you back up at a quarter of their HP."
		_rescue_action.ap_cost = Tuning.RESCUE_AP
		_rescue_action.roll = Ability.Roll.AUTO
		_rescue_action.range_tiles = 1
	return _rescue_action

func rescue_target_from(unit: Unit, cell: Vector2i) -> Unit:
	for u in units:
		if u.is_down() and u.side == unit.side and Grid.distance(u.cell, cell) == 1:
			return u
	return null

func _use_rescue(user: Unit, action: Ability, cell: Vector2i) -> bool:
	var ally := down_at(cell)
	if ally == null or ally.side != user.side or Grid.distance(user.cell, cell) != 1 or not user.can_afford(action.ap_cost):
		return false
	if not rescue_flask.is_valid() or not rescue_flask.call(user, true):
		return false
	user.spend(action)
	ally.stand_up(ceili(ally.max_hp * Tuning.RESCUE_HP_RATIO))
	ally.standing_on = field.surface_at(ally.cell)
	log_message.emit("%s rescues %s" % [user.unit_name, ally.unit_name])
	unit_rescued.emit(ally)
	_refresh_scene_action(user)
	resources_changed.emit()
	return true

func _heal(user: Unit, v: Unit, ability: Ability, amount: int) -> Dictionary:
	var cap := int(ability.get("graft") if ability.get("graft") != null else 0)
	if cap > 0:   # Graft: from the caster's own HP
		amount = mini(mini(cap, user.hp - 1), v.max_hp - v.hp)
		user.hp -= maxi(amount, 0)
	var gain := _heal_hp(v, amount)
	if ability.get("cleanses") == true:
		for id: StringName in Tuning.BAD_STATUSES:
			v.statuses.erase(id)
	var row := {"unit": v, "amount": 0, "gain": gain, "healed": true, "info": {}, "died": false, "hp_after": v.hp, "report": {}}
	if ability.damage_dice != "":
		log_message.emit("%s heals %s for %d" % [user.unit_name, v.unit_name, gain])
	# An item's heal is a plain Ability, with none of a skill's riders.
	var armor_amount := int(ability.get("restores_armor") if ability.get("restores_armor") != null else 0)
	var armor_dice: Variant = ability.get("restore_armor_dice")
	if armor_dice != null and armor_dice != "":
		armor_amount += Rules.roll_dice(rng, armor_dice)   # Hold Fast
	var mantle: bool = v.has_status(Tuning.STATUS_EARTH_MANTLE) or ability.get("apply_status") == Tuning.STATUS_EARTH_MANTLE
	var cap_pa := floori(v.max_physical_armor * Tuning.EARTH_MANTLE_CAP) if mantle else v.max_physical_armor   # Earth Mantle: 50% over
	var armor := maxi(mini(armor_amount, cap_pa - v.physical_armor), 0)
	var barrier_amount := int(ability.get("restores_barrier") if ability.get("restores_barrier") != null else 0)
	var barrier_dice: Variant = ability.get("restore_barrier_dice")
	if barrier_dice != null and barrier_dice != "":
		barrier_amount += Rules.roll_dice(rng, barrier_dice)   # Wellspout
	var barrier := mini(barrier_amount, v.max_magic_barrier - v.magic_barrier)
	if armor > 0:
		v.physical_armor += armor
		row["tier_word"] = "+%d ARMOR" % armor
		log_message.emit("%s restores %d Armor" % [v.unit_name, armor])
	if barrier > 0:
		v.magic_barrier += barrier
		row["tier_word"] = "+%d BARRIER" % barrier
		log_message.emit("%s restores %d Barrier" % [v.unit_name, barrier])
	var buff: Variant = ability.get("apply_status")
	if buff != null and buff != &"":
		v.add_status(buff, int(ability.get("apply_status_turns")))
		row["tier_word"] = String(ability.display_name).to_upper()
		log_message.emit("%s gains %s" % [v.unit_name, ability.display_name])
	return row

# --- Scene opportunities ---------------------------------------------------------

## From the scene's grid prop records: burnable props and its one opportunity. `spent` = used on an earlier visit (loc_state).
func setup_scene(records: Array, spent: bool) -> void:
	field.register_props(records)
	opportunity = Opportunities.find(records)
	if spent and not opportunity.is_empty():
		opportunity["used"] = true
		if opportunity["op"] == &"topple_wall" or opportunity["op"] == &"cut_bridge":
			_remove_opportunity_prop()

func beside_opportunity(cell: Vector2i) -> bool:
	if opportunity.is_empty() or opportunity["used"]:
		return false
	for c: Vector2i in opportunity["cells"]:
		if Grid.distance(c, cell) == 1:
			return true
	return false

## The action is on a unit's list only while it stands beside the object.
func _refresh_scene_action(unit: Unit) -> void:
	var action: Array[Ability] = []
	if beside_opportunity(unit.cell):
		action.append(opportunity["ability"])
	var rescue := rescue_action_for(unit)
	if rescue != null:
		action.append(rescue)
	action.append_array(Opportunities.move_actions())
	unit.set_scene_actions(action)

func _remove_opportunity_prop() -> void:
	var cells: Array = field.destroy_prop(opportunity["prop_id"])
	grid.remove_prop(opportunity["prop_id"])
	prop_destroyed.emit(cells if not cells.is_empty() else opportunity["cells"])

func _use_opportunity(user: Unit, action: Ability, cell: Vector2i) -> bool:
	if not beside_opportunity(user.cell) or not user.can_afford(action.ap_cost):
		return false
	var prop: Vector2i = opportunity["cells"][0]
	var hurt: Array[Unit] = []
	match opportunity["op"]:
		&"fire_engine":
			if Grid.distance(user.cell, cell) > action.range_tiles or not grid.has_tile(cell):
				return false
			var area := _ground_cells(action, cell)
			field.apply(&"fire", area)
			hurt = _units_on(area)
		&"topple_wall":
			var away := (prop - user.cell).clampi(-1, 1)
			var line: Array[Vector2i] = []
			for i in Opportunities.TOPPLE_LENGTH:
				line.append(prop + away * (i + 1))
			hurt = _units_on(line)
			_remove_opportunity_prop()
			field.apply(&"rubble", line)
		&"spill_barrels":
			var spread := _tiles_around(prop, Opportunities.SPILL_RADIUS)
			field.apply(&"oil", spread)
		&"open_sluice":
			var low: Array[Vector2i] = []
			for c: Vector2i in _tiles_around(prop, Opportunities.SLUICE_RADIUS):
				if grid.has_tile(c) and grid.height_at(c) <= grid.height_at(prop):
					low.append(c)
			field.apply(&"water", low)
		&"cut_bridge":
			for c: Vector2i in opportunity["cells"]:
				grid.walls[c] = true
			_remove_opportunity_prop()
		&"fire_stacks":
			if field.props.has(opportunity["prop_id"]):
				field.ignite_prop(opportunity["prop_id"])
			field.apply(&"fire", _tiles_around(prop, 1))
	user.spend(action)
	ability_used.emit(user, action, cell)
	log_message.emit("%s: %s" % [user.unit_name, action.display_name])
	var results: Array = []
	for u in hurt:
		results.append(_apply_damage(user, u, Rules.roll_dice(rng, action.damage_dice), {}, action.damage_type))
	results.append_array(_take_ruptures())
	if not results.is_empty():
		ground_hurt.emit(results)
	opportunity["used"] = true
	opportunity_used.emit(opportunity["op"])
	_refresh_scene_action(user)
	_ground_changed()
	resources_changed.emit()
	check_end()
	return true

func _tiles_around(center: Vector2i, radius: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in range(-radius, radius + 1):
		var left := radius - absi(dx)
		for dy in range(-left, left + 1):
			out.append(center + Vector2i(dx, dy))
	return out

func _units_on(cells: Array) -> Array[Unit]:
	var out: Array[Unit] = []
	for u in units:
		if u.is_alive() and cells.has(u.cell):
			out.append(u)
	return out

# --- The ground (Battlefield) ------------------------------------------------

func _ground_cells(ability: Ability, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in range(-ability.area_radius, ability.area_radius + 1):
		var left := ability.area_radius - absi(dx)
		for dy in range(-left, left + 1):
			out.append(cell + Vector2i(dx, dy))
	return out

## A skill with a "ground" rider changes the tiles it landed on, hit or miss.
func _leave_ground(user: Unit, ability: Ability, cell: Vector2i) -> void:
	var element: Variant = ability.get("ground")
	if element == null or element == &"" or int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) > 0:
		return   # a channel lays its own ground (_start_channel)
	var wind := (cell - user.cell).clampi(-1, 1)
	field.apply(element, _ground_cells(ability, cell), wind if absi(wind.x) + absi(wind.y) == 1 else Vector2i.ZERO)
	_ground_changed()

## After any change: every unit knows its surface, and the view redraws.
func _ground_changed() -> void:
	for u in units:
		u.standing_on = field.surface_at(u.cell)
		u.height = _height_of(u)   # Thermal, raised ground, a pillar: one higher; sunken ground and Sunk lower
	ground_changed.emit()

func _tick_ground() -> void:
	_check_channels()
	var before := field.revision
	for cells: Array in field.tick():
		prop_destroyed.emit(cells)
		log_message.emit("A burning prop collapses")
	if field.revision != before:
		_ground_changed()

var _shoving := false   # Shove: no shove from inside a shove

## Fire hurts; the rest set a status. `standing` = a turn starting here rather than a step onto it.
func _enter_ground(unit: Unit, standing := false) -> void:
	if field.surface_at(unit.cell) == &"light":   # nobody in light is Obscured or Concealed
		unit.statuses.erase(Tuning.STATUS_OBSCURED)
		unit.statuses.erase(Tuning.STATUS_CONCEALED)
	unit.height = _height_of(unit)
	if not unit.is_alive():
		return
	unit.standing_on = field.surface_at(unit.cell)
	match unit.standing_on:
		&"fire":
			var dmg := _fire_taken(unit, Rules.roll_dice(rng, Tuning.FIRE_DICE))
			var rows: Array = [_apply_damage(null, unit, dmg, {}, Ability.DamageType.MAGICAL)]
			rows.append_array(_take_ruptures())
			ground_hurt.emit(rows)
		&"water":
			unit.add_status(Tuning.STATUS_WET, Tuning.GROUND_STATUS_TURNS)
		&"smoke", &"thick_smoke":
			unit.add_status(Tuning.STATUS_OBSCURED, Tuning.GROUND_STATUS_TURNS)
		&"knock":   # Bedrock Knock's ring
			var k: Variant = knock_tiles.get(unit.cell)
			if k != null and not standing:
				var rows: Array = [_tremor_hit(k[0], unit, Rules.roll_dice(rng, String(k[1])))]
				rows.append_array(_take_ruptures())
				ground_hurt.emit(rows)
		&"shove":   # Shove: 2 tiles the way its channel points
			if not _shoving:
				for g: Unit in channels.keys():
					if (channels[g] as Array).has(unit.cell) and g.item_state.has(&"shove_dir"):
						_shoving = true
						_slide(unit, g.item_state[&"shove_dir"], 2, g)
						_shoving = false
						log_message.emit("%s is shoved" % unit.unit_name)
						break
		&"brambles":
			if not unit.has_status(Tuning.STATUS_BRIAR_WARD):   # standing in them, or stepping in
				unit.add_status(Tuning.STATUS_RESTRAINED, 1)
		&"ice":
			if standing:
				unit.add_status(Tuning.STATUS_EXPOSED, 1)

func _stand_on_ground(unit: Unit) -> void:
	_enter_ground(unit, true)
	check_end()

# --- Enemy AI ----------------------------------------------------------------

## Carries out what AiBrain scores best: move, act, and again if it can pay. Every way out ends the turn.
func _run_ai(unit: Unit) -> void:
	if idle_units.has(unit):
		return   # a Sandbox dummy never acts
	await _pace(AI_DELAY)
	if state == State.ENDED or current != unit:
		return
	_ai_pass(unit)
	for i in Tuning.AI_MAX_ACTIONS:
		if is_charging(unit):
			break
		var plan := AiBrain.plan_turn(self, unit)
		if plan["cell"] != unit.cell:
			_ai_disengage(unit, plan)
			await move_unit(unit, plan["cell"])
		if state == State.ENDED or current != unit or not unit.is_alive():
			return
		if plan["ability"] is StringName:   # &"rescue": the action exists only once the unit stands beside the ally
			var rescue := rescue_action_for(unit)
			if rescue != null:
				use_ability(unit, rescue, plan["aim"])
			continue
		var ability: Ability = plan["ability"]
		if ability == null or not (unit.can_use(ability) or ability is Opportunities.Action) or Grid.distance(unit.cell, plan["aim"]) > Rules.range_of(unit, ability):
			break
		var target := unit_at(plan["aim"])
		attack_lineup.emit(unit, target if target != null else unit, ability)
		await _pace(AI_LINEUP_PAUSE)   # the camera glides over before the strike
		if state == State.ENDED or current != unit:
			attack_lineup_ended.emit()
			return
		use_ability(unit, ability, plan["aim"])
		unit.acted = true
		if not presenting:
			attack_lineup_ended.emit()
		if presenting:
			await presentation_finished
		while log_gate.is_valid() and log_gate.call() and tree != null and state != State.ENDED:
			await tree.process_frame
		if windows_active:
			await reactions_done
		if state != State.ENDED and current == unit and not unit.is_alive():   # its own blow came back at it
			end_turn()
			return
		if state == State.ENDED or current != unit:
			return
	await _pace(AI_DELAY * 0.5)
	if state != State.ENDED and current == unit:
		end_turn()

## A full Battery, or one with no skill of its own to spend it on, gives a pip to an ally who has one and can't pay for it yet.
func _ai_pass(unit: Unit) -> void:
	if unit.battery.is_empty():
		return
	var wants_own := false
	for a: Ability in unit.abilities:
		wants_own = wants_own or a.energy_cost > 0
	if wants_own and unit.battery.size() < Tuning.BATTERY_SLOTS:
		return
	for ally: Unit in units:
		if ally == unit or not ally.is_alive() or ally.side != unit.side or ally.borrowed >= 0:
			continue
		for a: Ability in ally.abilities:
			if a.energy_cost > 0 and not ally.can_pay_energy(a):
				pass_energy(unit, ally)
				return

## Leaving a hostile's side when it has the AP to swing, and this unit has a spare point after the walk and any attack it plans: step away cleanly.
func _ai_disengage(unit: Unit, plan: Dictionary) -> void:
	if unit.free_walk or unit.ap < 1.0:
		return
	var walk := unit.ap_for_tiles(int(reachable_cells(unit).get(plan["cell"], 0)))
	var ability: Variant = plan["ability"]
	var attack := unit.ap_cost_of(ability) if ability is Ability else 0.0
	if unit.ap < walk + attack + Tuning.AP_BONUS_COST:
		return
	for h: Unit in units:
		if h.is_alive() and h.side != unit.side and _can_opportunity_attack(h, unit, unit.cell, plan["cell"]):
			_use_move_action(unit, Opportunities.move_actions()[2], unit.cell)
			return

## 1.5 -> "1.5", 3.0 -> "3". A leftover from when AP came in halves: the text stays right if a cost ever does again.
static func ap_str(v: float) -> String:
	return String.num(v, 1).trim_suffix(".0")

func _pace(seconds: float) -> void:
	if tree != null:
		await tree.create_timer(seconds / FAST_FORWARD if Input.is_key_pressed(KEY_SPACE) else seconds).timeout
