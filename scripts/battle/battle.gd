extends RefCounted
## Battle loop and state machine. No rendering; talks to the UI through signals.

const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const FALL_DIE := 4   # a die per level dropped beyond the first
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
## A tick-sequence hit, a boulder's blast or a Frostbinder channel's pulse landed on these tiles (the view flashes them in
## `ability`'s colour: earth for Tremor, water for the Tidecaller, ice for the Frostbinder).
signal tremor_landed(cells: Array, ability: Ability)
## A Firebrand or Pyromancer hit landing later, and how its fire shows (CombatDirector.fire_hit): &"roll", &"ring", &"erupt",
## &"spark", &"blast", &"trail".
signal fire_burst(cells: Array, ability: Ability, style: StringName)
## A Pull / Push Wall's stone, or a shatter's shard, flew from one tile to another (the view throws it like a spell's orb).
signal tremor_shot(from: Vector2i, to: Vector2i, ability: Ability)
## A Thunderer board object strikes `u` (Storm Cell's bolt, a Live Wire link, a Picket Line, Rolling Thunder, Thunder Orb's
## return): visual only, CombatDirector draws its lightning. Sent just before the damage.
signal object_struck(o: Dictionary, u: Unit)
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
	Rules.ranged_screen = _storm_screen_between
	Rules.melee_block = _airborne_block
	Rules.feed_origin = _feed_origin
	Rules.bound_origin = _bound_origin
	Rules.duel_aim = duel_aim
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
	unit.phantom_armed = unit.phantom_hp > 0   # only this turn can shatter it
	if unit.has_status(Tuning.STATUS_HEALING):   # Regrowth, before the tick
		var g := _heal_hp(unit, Rules.roll_dice(rng, String(unit.item_state.get(&"healing_dice", "1d4"))))
		if g > 0:
			log_message.emit("%s regrows %d HP" % [unit.unit_name, g])
	var had_shred := unit.armor_shred_stacks
	var had_fracture := unit.fracture_stacks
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
	_objects_on_turn(unit)
	_momentum_turn(unit)
	_firebrand_turn(unit)
	_frost_on_turn(unit)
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
	if unit.phantom_armed and unit.phantom_hp > 0:   # the bleed: it ran, hid or failed to strike
		log_message.emit("%s's Phantom Health shatters" % unit.unit_name)
		unit.phantom_hp = 0
	unit.phantom_armed = false
	unit.ct -= 100
	unit.statuses.erase(Tuning.STATUS_CONCEALED)
	if unit.is_alive() and field.surface_at(unit.cell) == &"grove":   # a Grove heals whoever ends its turn in it
		var gg := _heal_hp(unit, Rules.roll_dice(rng, Tuning.GROVE_DICE))
		if gg > 0:
			log_message.emit("The Grove restores %d HP to %s" % [gg, unit.unit_name])
	_apply_tempo(unit)
	_keep_beat(unit)
	_ranger_turn_end(unit)
	_verdant_turn_end(unit)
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
		if o["kind"] in [&"orb", &"block", &"aura_orb", &"nova_orb"]:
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
	return out

var _reach_key := ""
var _reach_unit: Unit = null
var _reach_dist: Dictionary = {}

## Cached: the hover preview asks for this on every mouse-cell change. Recomputed only when the unit, its
## stats or anybody's position changed.
func reachable_cells(unit: Unit) -> Dictionary:
	var key := "%d:%d,%d,%d,%d,%d,%s,%s" % [grid.get_instance_id(), unit.cell.x, unit.cell.y, unit.walk_budget(), unit.jump, field.revision, unit.status_in(&"held"), unit.has_status(Tuning.STATUS_AIRBORNE)]
	for u in units:
		if u.is_alive() and u != unit:
			key += ";%d,%d" % [u.cell.x, u.cell.y]
	if unit == _reach_unit and key == _reach_key:
		return _reach_dist
	var info := _reach_info(unit)   # Airborne flies over units and ground
	_reach_unit = unit
	_reach_key = key
	_reach_dist = info["dist"]
	return _reach_dist

## Single target: the hostile unit on the cell. Area: every living unit within the radius
## of the cell, friendly fire (and the caster) included. Lightning also finds everyone in water joined to the area.
## Shore Up's tiers: up to `count` more allies within the skill's range of `user`, not already in `taken`, the least Armor first.
func _most_worn_allies(user: Unit, ability: Ability, taken: Array, count: int) -> Array:
	var pool: Array = units.filter(func(u: Unit) -> bool:
		return u.is_alive() and not u.is_down() and u.side == user.side and not taken.has(u) and Grid.distance(u.cell, user.cell) <= ability.range_tiles)
	pool.sort_custom(func(a: Unit, b: Unit) -> bool:
		return a.resist_points(true) < b.resist_points(true))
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

# --- Blocked shots (owner, 2026-11-27: "like in DOS2", real blocking) --------------------------------------------------

const NO_STOP := Vector2i(-999, -999)
## Their ranged skills fall from above or rise from the ground (Frostbinder's shards do fly).
const NOT_FLYING: Array[StringName] = [&"thunderer", &"quakebreaker", &"earthshaper", &"thornweaver", &"mender", &"frostbinder", &"tidecaller"]


## Does this ability fly from the attacker to one target, so something in between can stop it? Bows, crossbows, staff bolts and
## the spells that leave the caster's hand; not areas, heals, melee reach, or what starts somewhere else (orbs, own water or fire).
static func flies(ability: Ability) -> bool:
	if ability == null or ability.area_radius > 0 or ability.range_tiles <= 1 or ability.reach or ability.damage_dice == "":
		return false
	if ability.get("heals") == true or ability.get("aims_tile") == true or ability.item_effect != &"" or ability is Opportunities.Action:
		return false
	if ability.get("bound") == true or ability.get("feeds") == true or ability.get("skill_id") in [&"orb_throw", &"orb_recall"]:
		return false
	var shard: bool = not (ability.get("shard") in [null, &""])
	var line = ability.get("archetype")   # null on a plain ability (a weapon attack)
	return shard or line == null or not (line as StringName) in NOT_FLYING


## The first tile that stops a shot from `from` to `to`: a wall, a prop that blocks shots (trees, rocks), or ground higher than
## both ends. Units do not. NO_STOP when the way is clear.
func shot_stop(from: Vector2i, to: Vector2i) -> Vector2i:
	if grid == null or not grid.has_tile(from) or not grid.has_tile(to):
		return NO_STOP
	var top := maxi(grid.height_at(from), grid.height_at(to))
	var over := Grid.is_upper(from) and Grid.is_upper(to)   # both on decks: the ground below is out of the way
	var tiles := SpellGeo.line(Grid.base(from), Grid.base(to))
	for c: Vector2i in tiles:
		if c == Grid.base(to):
			break
		if not over and (grid.walls.has(c) or grid.solid.has(c) or (grid.has_tile(c) and grid.height_at(c) > top)):
			return c
	# A deck stops a shot that passes from above it to below it, its own ends only when the other end is right under it.
	for c: Vector2i in [Grid.base(from)] + tiles:
		var deck := Grid.upper(c)
		if not grid.has_tile(deck) or ((deck == from or deck == to) and Grid.base(from) != Grid.base(to)):
			continue
		var level := grid.height_at(deck)
		if (grid.height_at(from) >= level) != (grid.height_at(to) >= level):
			return deck
	return NO_STOP


## Where `user`'s `ability` aimed at `cell` is stopped, or NO_STOP. Never for the next tile over.
func blocked_shot(user: Unit, ability: Ability, cell: Vector2i) -> Vector2i:
	if user == null or not flies(ability) or (Grid.distance(user.cell, cell) <= 1 and Grid.base(user.cell) != Grid.base(cell)):
		return NO_STOP
	return shot_stop(user.cell, cell)


func victims_at(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	if ability.item_effect != &"":
		return ItemEffects.targets(self, user, ability, cell)
	if ability.get("aims_tile") == true:
		return []   # a tile skill (Smokescreen) hits nobody
	var out: Array = _base_victims(user, ability, cell).filter(func(u: Unit) -> bool: return not u.has_status(Tuning.STATUS_BURROWED))   # Dive
	out = out.filter(func(u: Unit) -> bool: return not (u.has_status(Tuning.STATUS_FROST_SHELL) and Grid.distance(user.cell, u.cell) > 1))   # Frost Shell: not from range
	out = out.filter(func(u: Unit) -> bool: return blocked_shot(user, ability, u.cell) == NO_STOP)   # something stands in the way
	if int(ability.get("needs_stacks") if ability.get("needs_stacks") != null else 0) > 0:
		# A skill that needs stacks can't be aimed at a target without them; an area takes only those that have them.
		out = out.filter(func(u: Unit) -> bool: return u.side != user.side and has_needed_stacks(ability, u))
	if ability.get("lightning") == true:
		out = _lightning_reach(user, out)
	if ability.get("radiant") == true and ability.damage_dice != "":
		out = out.filter(func(u: Unit) -> bool: return u.side != user.side)   # the Firebrand's spells skip allies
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
			var d := maxi(absi(Grid.offset(u.cell, cell).x), absi(u.cell.y - cell.y)) if ability.get("square") == true else Grid.distance(u.cell, cell)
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
	if unit.item_state.has(&"riding"):
		return false   # Slab Ride: the slab carries it
	var info := _reach_info(unit)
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
	if unit.has_status(Tuning.STATUS_BARRAGE):
		unit.statuses.erase(Tuning.STATUS_BARRAGE)   # Barrage Stance: until you walk
		log_message.emit("%s breaks the Barrage" % unit.unit_name)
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
		var from_cell := unit.cell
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
		_catch_boomerang(unit)
		_step_on_sap(unit)
		if _taproot_check(unit):
			break   # yanked back to its mark
		if unit.item_state.has(&"walk_cut"):
			unit.item_state.erase(&"walk_cut")
			log_message.emit("%s's walk is cut short" % unit.unit_name)
			break
		if _fault_stops(unit, from_cell, step):
			log_message.emit("%s is caught at the edge of the Fault Field" % unit.unit_name)
			break
		if _through_tunnel(unit):   # Excavation, Shaft: out at the other end, and the walk ends
			break
		if state == State.ENDED or not unit.is_alive():
			break
		await _pace(STEP_DELAY)
	unit.remove_meta(&"sprint")   # a dash cut short
	if state != State.ENDED:
		_refresh_scene_action(unit)
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	_note_adjacent(unit)
	_note_closing(unit, start)
	_move_spring(unit)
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
	return dash_path_on(grid, occupied(user), user, from, aim)

## The same rule for exploration (explore_view.gd), which has no Battle.
static func dash_path_on(grid: Grid, taken: Dictionary, user: Unit, from: Vector2i, aim: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if (from.x != aim.x and from.y != aim.y) or from == aim or Grid.distance(from, aim) > user.move_range:
		return path
	var dir := Grid.offset(aim, from).clampi(-1, 1)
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
	return can_jump_on(grid, occupied(user), user, from, aim)

static func can_jump_on(grid: Grid, taken: Dictionary, user: Unit, from: Vector2i, aim: Vector2i) -> bool:
	var d := Grid.distance(from, aim)
	if d < 1 or d > Tuning.JUMP_TILES or not grid.is_walkable(aim) or taken.has(aim):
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
			user.set_meta(&"sprint", path.size())   # the stage runs these steps (Stage3D.move_unit)
			_walk(user, path)
		&"jump":
			_keep_undo(user)
			user.spend(action)
			user.moved = true
			user.face_toward(cell)
			user.cell = cell
			user.height = grid.height_at(cell)
			user.set_meta(&"jump", true)   # the stage arcs this move (Stage3D.move_unit)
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
	if mover.free_walk or ItemEffects.passive(mover, &"no_opportunity") != null or mover.has_status(Tuning.STATUS_AIRBORNE):
		return false   # Airborne (Glide): melee can't reach it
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
	if ability.get("tremor_kind") == &"slab_ride" and not _ride_of(user).is_empty():
		return _step_off(user)   # Slab Ride again: free, even on its cooldown
	if ability.get("ranger_kind") == &"prey" and not _prey_of(user).is_empty():
		return _prey_pick(user, cell)   # Prey Circuit again: pick the dash tile, free
	if ability.get("verdant") in [&"pitcher", &"cocoon"] and user.item_state.get(&"holding") is Unit:
		return _hold_release(user, ability, cell)   # Pitcher Bloom, Cocoon again: 1 AP, even on cooldown
	_use_serial += 1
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
	if ability.get("needs_wet") == true and not ability.is_charged() and (unit_at(cell) == null or not unit_at(cell).has_status(Tuning.STATUS_WET)):
		log_message.emit("The target must be Wet I")
		return false
	if ability.get("needs_in_water") == true and not _in_own_water(user, unit_at(cell)):
		log_message.emit("The target must stand in your water")
		return false
	if user.item_state.has(&"riding") and not (ability.get("tremor_kind") in [&"slab_ride", &"upthrust"]):
		log_message.emit("%s can't act while riding the slab" % user.unit_name)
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
	if channels.has(user) and not (ability is Opportunities.Action) and ability.get("moves_user") in [null, &""] and ability.get("bound") != true:
		_end_channel(user, "lets the Smoke go")   # acting lets the channel go first; moving, like walking, keeps it
	if int(ability.get("stride_needed") if ability.get("stride_needed") != null else 0) > user.stride_walked():
		log_message.emit("%s needs a Stride of %d (%d so far)" % [ability.display_name, int(ability.get("stride_needed")), user.stride_walked()])
		return false
	if int(ability.get("spread_needed") if ability.get("spread_needed") != null else 0) > user.spread_count():
		log_message.emit("%s needs a Spread of %d (%d so far)" % [ability.display_name, int(ability.get("spread_needed")), user.spread_count()])
		return false
	if ability is SkillDef and not (ability.get("frost_kind") in [&"", &"shell"]):
		return _use_frost(user, ability, cell, skill_t)
	if ability is SkillDef and ability.get("storm") != &"":
		return _use_storm(user, ability, cell, dir, skill_t)
	if ability is SkillDef and ability.get("storm_mod") != &"":
		return _use_storm_mod(user, ability, cell, dir, skill_t)
	if ability is SkillDef and ability.get("board_object") != &"":
		return _use_board_skill(user, ability, cell, skill_t)
	if ability is SkillDef and ability.get("ranger_kind") != &"":
		return _use_ranger(user, ability, cell, dir, skill_t)
	if ability is SkillDef and ability.get("duel") != &"":
		return _use_firebrand(user, ability, cell, dir, skill_t)
	if ability is SkillDef and ability.get("pyro") in [&"rays", &"necro", &"slide", &"shield"]:
		return _use_pyro(user, ability, cell, skill_t)
	if ability is SkillDef and ability.get("verdant") == &"sprout":
		log_message.emit("Sprout fires on its own when an enemy you hit or move is near your Seeds")
		return false
	if ability is SkillDef and not (ability.get("verdant") in [null, &"", &"kindred", &"seed_spit"]):
		return _use_verdant(user, ability, cell, dir, skill_t)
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
		return _commit_cast(user, ability, cell, lock_on_unit or ability.get("locks_on") == true)   # Thunderclap always locks on
	var fed := _feed_origin(user, cell) if ability.get("feeds") == true else Vector2i(-999, -999)
	if ability.get("feeds") == true and fed.x == -999:
		log_message.emit("%s needs a tile of your fire within %d of you" % [ability.display_name, Tuning.FEED_REACH])
		return false
	var victims := victims_at(user, ability, cell)
	if _barrage_on(user, ability) and victims.size() <= 1:
		var lane := barrage_lane(user, ability)
		if not lane.has(cell):
			log_message.emit("Barrage: aim inside the lane in front of you")
			return false
		victims = _barrage_targets(user, lane)
	# A blocked shot may still be fired: it hits what is in the way and the target is unharmed.
	if victims.is_empty() and ability.get("aims_tile") != true and not (blocked_shot(user, ability, cell) != NO_STOP and unit_at(cell) != null):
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
	if int(ability.get("arc_jumps") if ability.get("arc_jumps") != null else 0) > 0 and ability.get("crescendo") != true:
		for i in range(1, victims.size()):
			scales[victims[i]] = 0.5   # Arc Jump: each jump for half
	var bounce_share := float(ability.get("rebound_share") if ability.get("rebound_share") != null else 0.0)
	if ability.get("pyro") == &"cook":
		for v: Unit in victims:
			scales[v] = float(Tuning.status_tier(v.status_in(&"burning")))   # Cook Off: a burst per step of its Burning
	if bounce_share > 0.0 and victims.size() > 1:
		scales[victims[1]] = bounce_share   # Rebound: the exit hit, 150% of the same roll
	if _barrage_on(user, ability):
		for v: Unit in victims:
			scales[v] = Tuning.BARRAGE_SHARE   # Barrage Stance: each for half
	var share := float(ability.get("ricochet") if ability.get("ricochet") != null else 0.0)
	if share > 0.0 and victims.size() == 1:   # Ricochet Shot: the nearest other enemy within 3 of the target
		var bounce := _nearest_enemy_to(user, victims[0], 3)
		if bounce != null:
			victims = victims + [bounce]
			scales[bounce] = share
	var shard_main: Unit = _primary_target(user, victims, cell) if not (ability.get("shard") in [null, &""]) else null
	var was_chilled := shard_main != null and shard_main.status_in(&"chilled") != &""   # a shard attack's reset reads it before the hit
	if ability.get("crescendo") == true:   # Crescendo: each jump its own roll, one die step up per jump
		for i in victims.size():
			var stepped: Ability = ability if i == 0 else (ability as SkillDef).with_dice(Rules.steps_dice(ability.damage_dice, i))
			_resolve(user, stepped, [victims[i]], cell, "" if i == 0 else "echo", {}, tier)
	else:
		_resolve(user, ability, victims, cell, "", scales, tier)
	for _again in range(1, int(ability.get("shots") if ability.get("shots") != null else 1)):   # Double Nock
		if state != State.ENDED and not victims.is_empty() and (victims[0] as Unit).is_alive():
			_resolve(user, ability, [victims[0]], cell, "", {}, tier)
	_set_guard(user, ability, victims)
	_after_deadeye(user, ability, victims)
	_after_thunder(user, ability, victims)
	if fed.x != -999:
		_eat_fire(user, fed)   # Feed: the tile goes out
	_after_shard(user, ability, shard_main, was_chilled)
	_after_skirmish(user, ability, victims)
	if ability.get("returns") == true and user.is_alive() and user.cell != start and unit_at(start) == null and down_at(start) == null:
		_leap(user, start)   # Pendulum: back to where it started, free
	if int(ability.get("channel_ticks") if ability.get("channel_ticks") != null else 0) > 0:
		_start_channel(user, ability, cell)
		_mirror_channel(user, ability, cell)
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
		if int(cast.ability.get("clap_reach") if cast.ability.get("clap_reach") != null else 0) > 0:
			for i in range(1, victims.size()):
				scales[victims[i]] = 0.5   # Thunderclap: half that roll to every other unit near it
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
		_clap_bursts(cast.caster, cast.ability, victims)
		_aim_cell = cast.cell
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
		if v.side != user.side and ability.damage_dice != "" and _decoy_takes(v):
			continue   # Decoy Orb: the orb takes it
		if v.side != user.side and ability.damage_dice != "" and _smoulder(user, v, cell):
			continue   # Smoulder Escape: it jumped away, the attack misses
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
		var far := int(ability.get("far_max") if ability.get("far_max") != null else 0)
		if far > 0 and amount > 0:   # Far Bolt: +1 a tile past 2
			amount += clampi(Grid.distance(user.cell, v.cell) - 2, 0, far)
		var part := float(ability.get("damage_scale") if ability.get("damage_scale") != null else 1.0)
		if part < 1.0:
			amount = roundi(amount * part)   # Nick, Pinwheel
		var speed_max := int(ability.get("stride_bonus_max") if ability.get("stride_bonus_max") != null else 0)
		if speed_max > 0 and amount > 0:
			amount += mini(user.stride_walked(), speed_max)   # Build Speed
		var seam := float(ability.get("seam_max") if ability.get("seam_max") != null else 0.0)
		if seam > 0.0:   # Seam Strike: +5% for each Armor point it is below its own
			amount = roundi(amount * (1.0 + minf(v.resist_lost(true) * Tuning.SEAM_PER_POINT, seam)))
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
		amount = _intercept(user, v, amount)
		amount = _return_gust(user, v, ability, cell, amount, results)
		var hp_before := v.hp
		if ability.get("fracture_physical") == true:
			info["fracture_physical"] = true   # Tremor: physical, but it builds Fracture
		results.append(_apply_damage(user, v, amount, info, ability.damage_type))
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
				v.fracture_stacks = mini(v.fracture_stacks + more, Tuning.MAX_STACKS)   # a magical builder (Sheet Lightning was cut 2026-11-15)
			elif more > 0:
				v.add_shred(more)   # Nick, Needle Rain
			var spread: Array = user.item_state.get_or_add(&"spread", [])
			if not spread.has(v):
				if ability.get("spread_refund") == true and not user.item_state.has(&"prey_used"):
					user.item_state[&"prey_used"] = true
					user.ap = minf(user.ap + 1.0, user.max_ap)
					log_message.emit("%s turns on new prey: 1 AP back" % user.unit_name)
				spread.append(v)
		if dealt > 0 and v.side != user.side and info.get("hit", true) and not info.get("success", false):
			_barbed_shred(user, v)   # Barbed Tether
			_momentum_count(user)   # Momentum
		if dealt > 0 and ability.get("lightning") == true and v.is_alive() and v.status_in(&"reverb") != &"":
			_reverb_ring(user, v, dealt)   # Tuning Fork's Reverb: it rings again later
		if dealt > 0 and v.side != user.side and user.has_status(Tuning.STATUS_SIPHON) and v.has_status(Tuning.STATUS_WET):
			_siphon(user, dealt)
		if dealt > 0 and v.side != user.side and user.has_status(Tuning.STATUS_LIFEBOND):
			_heal_hp(user, int(user.item_state.get(&"lifebond", 1)))   # Lifebond
		if ability.get("contagion") == true and v.is_alive() and v.side != user.side:
			v.item_state[&"contagion"] = user   # Contagion: until its next turn
		_contagion_check(v)
		var regain := int(ability.get("armor_from_damage") if ability.get("armor_from_damage") != null else 0)
		if regain > 0 and dealt > 0 and v.side != user.side:   # Bastion Blow
			var up := user.add_defense_buff(true, mini(dealt / 2, regain))
			if up > 0:
				log_message.emit("%s gains +%d Armor" % [user.unit_name, user.defense_buff(true)])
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
		_weapon_rider(user, ability, v, info, dealt, results)   # after the payoff, so a Sword's Shred stays for the next hit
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
	if WeaponVariants.unpushable(victim):
		log_message.emit("%s is Braced and holds" % victim.unit_name)
		return {}
	if Rules.back_blocked(user, victim, units):
		log_message.emit("%s slams into what's behind it" % victim.unit_name)
		return _apply_damage(user, victim, ItemEffects.bump_damage(user), {}, Ability.DamageType.PHYSICAL)
	var gap := Grid.base(victim.cell) - Grid.base(user.cell)
	if gap.x != 0 and gap.y != 0:
		return {}
	if not result.has("pushed_from"):   # a push of several tiles slides from where it began
		result["pushed_from"] = victim.cell
		result["pushed_height"] = victim.height
	var from_height := victim.height
	victim.cell = grid.landing(victim.cell, gap.clampi(-1, 1))
	victim.height = grid.height_at(victim.cell)
	_sync_follow_casts(victim)
	log_message.emit("%s is pushed back" % victim.unit_name)
	_enter_ground(victim)
	result["hp_after"] = victim.hp
	var dice := from_height - victim.height - 1   # levels dropped beyond the first
	if dice > 0 and victim.is_alive():
		var hurt := 0
		for _i in dice:
			hurt += rng.randi_range(1, FALL_DIE)
		log_message.emit("%s falls" % victim.unit_name)
		return _apply_damage(user, victim, hurt, {}, Ability.DamageType.PHYSICAL)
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
	if s.pull_tiles > 0:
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
## Where the last leap took off from (CombatDirector draws the leap from there; a leap sends no step). (-999, -999) = none.
var leap_from := Vector2i(-999, -999)

func _leap(user: Unit, to: Vector2i) -> void:
	leap_from = user.cell
	user.cell = to
	user.height = grid.height_at(to)
	user.moved = true
	_sync_follow_casts(user)
	_enter_ground(user)
	log_message.emit("%s leaps in" % user.unit_name)

## The Vanguard's weapon riders (docs/decisions/combat/2026-11-16-vanguard-conjuration.md): on a hit that dealt damage, the
## wielder's melee family adds one thing. Sword: 1 more Armor Shred. Spear: the unit straight behind the target takes half.
## Axe: one enemy beside the target (across the line from the wielder) takes half. Mace: the target is Exposed I for 1 turn.
func _weapon_rider(user: Unit, ability: Ability, v: Unit, info: Dictionary, dealt: int, results: Array) -> void:
	if ability.get("weapon_rider") != true or not info.get("hit", false) or dealt <= 0 or v.side == user.side:
		return
	var w = user.weapon_for(ability)
	if w == null:
		return
	var line := _axis_dir(user.cell, v.cell)
	match w.weapon_type:
		Energy.Weapons.Type.SWORD:
			if v.is_alive():
				v.add_shred(1)
				log_message.emit("The sword's edge shreds %s's armor" % v.unit_name)
		Energy.Weapons.Type.SPEAR:
			var behind: Unit = unit_at(v.cell + line) if line != Vector2i.ZERO else null
			if behind != null and behind.is_alive() and behind != user:
				log_message.emit("The spear runs through to %s" % behind.unit_name)
				results.append(_apply_damage(user, behind, maxi(dealt / 2, 1), {}, ability.damage_type))
		Energy.Weapons.Type.AXE:
			var across := Vector2i(-line.y, line.x) if line != Vector2i.ZERO else Vector2i(0, 1)
			for c: Vector2i in [v.cell + across, v.cell - across]:
				var u := unit_at(c)
				if u != null and u.is_alive() and u.side == v.side:
					log_message.emit("The axe cleaves into %s" % u.unit_name)
					results.append(_apply_damage(user, u, maxi(dealt / 2, 1), {}, ability.damage_type))
					break
		Energy.Weapons.Type.MACE:
			if v.is_alive():
				_land_status(user, v, &"exposed", 1)

## SkillDef.apply_status: put the status on a victim that survived and was not missed / did not save.
# --- Tremor: Earthshaper and Quakebreaker (docs/decisions/combat/2026-11-12-tremor-rework.md) ---------------

var _victim_count := 0   # how many the skill under way hits (Crag Toss)
var _use_serial := 0   # counts uses: Momentum counts one hit a use
## Bedrock Knock: ring tile -> [owner, dice], while the ring stands.
var knock_tiles := {}

## `u`'s height: the map's, its surface's (thermal, raised, stone up), and Sunk.
func _height_of(u: Unit) -> int:
	var h := grid.height_at(u.cell) + int(Tuning.SURFACE_HEIGHT.get(field.surface_at(u.cell), 0))
	return h - int(Tuning.SUNK_LEVELS.get(u.status_in(&"sunk"), 0))

## The straight step from `from` toward `to` along its longer axis.
func _axis_dir(from: Vector2i, to: Vector2i) -> Vector2i:
	var d := Grid.offset(to, from)
	if d == Vector2i.ZERO:
		return Vector2i.ZERO
	return Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))

## The step from `from` toward `to`, diagonals allowed (Stone Stomp).
## Stone Stomp: 3 tiles in a row across the line from the caster (horizontal to it, not reaching away), centred on the tile.
func _stomp_line(user: Unit, cell: Vector2i) -> Array:
	var d := _dir8(user.cell, cell)
	if d == Vector2i.ZERO:
		d = Vector2i(1, 0)
	var across := Vector2i(-d.y, d.x)
	return [cell - across, cell, cell + across]

func _dir8(from: Vector2i, to: Vector2i) -> Vector2i:
	var d := Grid.offset(to, from)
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

## The tile and its 4 sides (a plus), or the tile and its 4 corners (an X): shapes with safe tiles left in a 3x3.
func _plus_cells(c: Vector2i) -> Array:
	return [c, c + Vector2i(1, 0), c + Vector2i(-1, 0), c + Vector2i(0, 1), c + Vector2i(0, -1)]

func _x_cells(c: Vector2i) -> Array:
	return [c, c + Vector2i(1, 1), c + Vector2i(-1, 1), c + Vector2i(1, -1), c + Vector2i(-1, -1)]

func _open(c: Vector2i) -> bool:
	return grid.has_tile(c) and not grid.walls.has(c) and field.surface_at(c) != &"stone"

# --- Tidecaller's water attacks: enemies only, magic damage, they leave water ------------------

## How long water left by an attack stays.
const WATER_LEFT_TICKS := 12

## Marks a stage as water: it hits enemies only, for magic damage, and leaves water on its tiles. `carry`: the way it scoops them.
func _water_stage(st: Dictionary, carry := Vector2i.ZERO) -> Dictionary:
	st["water"] = true
	st["carry"] = carry
	return st

func _water_hit(owner: Unit, v: Unit, amount: int) -> Dictionary:
	return _apply_damage(owner, v, amount, {}, Ability.DamageType.MAGICAL)

## Water an attack leaves: the caster holds it as its own, so its Bound skills work from it.
func _leave_water(owner: Unit, cells: Array) -> void:
	var held: Array = channels.get(owner, [])
	for c: Vector2i in cells:
		if not _open(c):
			continue
		field.tiles[c] = {"id": &"water", "ticks": WATER_LEFT_TICKS}
		if not held.has(c):
			held.append(c)
	if not held.is_empty():
		channels[owner] = held
	field.revision += 1
	_ground_changed()

## Stream Beam: up to 5 tiles from the caster toward the aim, ending at a wall or stone.
func _stream_cells(user: Unit, cell: Vector2i) -> Array:
	var d := _axis_dir(user.cell, cell)
	var out: Array = []
	if d == Vector2i.ZERO:
		return out
	var c := user.cell
	for _k in 5:
		c += d
		if not _open(c):
			break
		out.append(c)
	return out

## Splash: a cup round the aim, open toward the caster (the tile in front of it is safe).
func _splash_cells(user: Unit, cell: Vector2i) -> Array:
	var d := _axis_dir(user.cell, cell)
	if d == Vector2i.ZERO:
		return [cell]
	var side := Vector2i(d.y, d.x)
	return [cell, cell + side, cell - side, cell + side - d, cell - side - d]

## Waterspout: the 4x4 round the aim that its 4 strikes fall on.
func _spout_area(cell: Vector2i) -> Array:
	var out: Array = []
	for x in range(-1, 3):
		for y in range(-1, 3):
			out.append(cell + Vector2i(x, y))
	return out

## A water stage lands: units it scoops ride on one tile a stage, enemies on its tiles take it (once, unless it gathers).
func _water_stage_hit(o: Dictionary, st: Dictionary) -> void:
	var owner: Unit = o["owner"]
	var carried: Dictionary = o.get("carried", {})
	o["carried"] = carried
	var dir: Vector2i = st.get("carry", Vector2i.ZERO)
	for u: Unit in carried.keys():
		if u.is_alive() and (carried[u] == dir or st.get("gather", false)):
			_slide(u, carried[u], 1, owner)
	tremor_landed.emit(st["cells"], o["ability"])
	var rows: Array = []
	for u: Unit in units.duplicate():
		if not u.is_alive() or u.side == owner.side or u.has_status(Tuning.STATUS_BURROWED) or not (st["cells"] as Array).has(u.cell):
			continue
		if carried.has(u) and not st.get("gather", false):
			continue
		rows.append(_water_hit(owner, u, roundi(Rules.roll_dice(rng, String(st["dice"])) * float(st["mult"]))))
		if dir != Vector2i.ZERO:
			carried[u] = dir
	rows.append_array(_take_ruptures())
	if not rows.is_empty():
		ground_hurt.emit(rows)
		log_message.emit("%s's %s lands" % [owner.unit_name, (o["ability"] as Ability).display_name])
	_leave_water(owner, st["cells"])

## The victims of a Tremor shape, or null.
func _tremor_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	if ability.get("tremor_kind") == &"stomp":   # Stone Stomp: a 1x3 row across the line from you, centred on the tile
		var line := _stomp_line(user, cell)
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
		field.apply(&"rubble", _stomp_line(user, _aim_cell))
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
					out.append({"kind": st["prop"], "cell": st["prop_cell"], "ability": o["ability"]})
			&"boulder":
				out.append({"kind": &"boulder", "cell": o["cell"], "id": o["id"], "ability": o["ability"]})
			&"dive":
				out.append({"kind": &"mound", "cell": o["cell"], "ability": o.get("ability")})
			&"held", &"frost_channel":   # the Frostbinder's held skills and channels: a rune on each tile they cover now
				for c: Vector2i in _frost_object_cells(o):
					out.append({"kind": o["frost"], "cell": c, "ability": o["ability"]})
			&"storm":   # the Windwalker's storms: a circle on each tile they stand on now; CombatDirector draws one storm per id
				var look := {"id": "storm|%d" % int(o["id"]), "sk": o["sk"], "centre": (o["caged"] as Unit).cell if o["caged"] != null else ((o["owner"] as Unit).cell if o["sk"] == &"orbit_guard" else o["cell"]),
						"r": int(o["r"]), "dir": Vector2i(o["dir"]), "screen": int(o["screen"]) >= 0, "drift": int(o["drift"]) > 0, "clear": int(o["clear"]) >= 0,
						"caged": o["caged"] != null, "cage": int(o["cage"]) > 0, "spin": int(o["spin"]), "anchor": int(o["anchor"]) > 0, "hold": int(o["hold"]) > 0}
				for c: Vector2i in storm_cells(o):
					var row := look.duplicate()
					row.merge({"kind": &"storm", "cell": c, "ability": o["ability"]})
					out.append(row)
			&"cell":   # the Thunderer's: Storm Cell's mark, Live Wire's links, Picket Line's line
				out.append({"kind": &"cell", "cell": o["cell"], "ability": o["ability"]})
			&"wire":
				for u: Unit in o["links"]:
					if u.is_alive():
						out.append({"kind": &"wire", "cell": u.cell, "ability": o.get("ability")})
			&"seed", &"sap":   # the Thornweaver's Seeds and Sap
				out.append({"kind": o["kind"], "cell": o["cell"], "ability": o.get("ability")})
			&"aura_orb", &"nova_orb":   # the Firebrand's orbs: CombatDirector floats one on each, by this id
				for u: Unit in units:   # Decoy Orb: a circle under the one it guards
					var dec: Variant = u.item_state.get(&"decoy")
					if dec is Dictionary and is_same(dec["orb"], o) and int(dec["left"]) > 0 and u.is_alive():
						out.append({"kind": &"decoy", "cell": u.cell, "ability": o["ability"]})
				var id := "%d|%s|%s" % [(o["owner"] as Unit).get_instance_id(), o["kind"], o.get("twin", false)]
				out.append({"kind": o["kind"], "cell": o["cell"], "ability": o["ability"], "id": id})
			&"boomerang":   # Boomerang Shot's Rebound tile
				out.append({"kind": &"boomerang", "cell": o["cell"], "ability": o["ability"]})
			&"ride":   # Slab Ride's slab
				out.append({"kind": &"slab", "cell": o["cell"], "ability": o["ability"]})
			&"picket":
				for c: Vector2i in picket_cells(o):
					out.append({"kind": &"picket", "cell": c, "ability": o["ability"]})
			&"windwall", &"deadair":   # Wind Wall's wall, Hold's dead air
				for c: Vector2i in o["cells"]:
					out.append({"kind": o["kind"], "cell": c, "ability": o["ability"]})
			&"windcage":   # Cage's cage, on its unit
				if (o["unit"] as Unit).is_alive():
					out.append({"kind": &"windcage", "cell": (o["unit"] as Unit).cell, "ability": o["ability"]})
			&"orb":   # Thunder Orb, waiting to fly back
				out.append({"kind": &"thunder_orb", "cell": o["cell"], "ability": o.get("ability"), "id": "orb|%d" % (o["owner"] as Unit).get_instance_id()})
			&"roll":   # Rolling Thunder, rolling
				out.append({"kind": &"thunder_roll", "cell": o["cell"], "ability": o.get("ability"), "id": "roll|%d" % (o["owner"] as Unit).get_instance_id(),
						"landed": o.get("landed", false)})
	return out

## The tiles a Frostbinder held skill or channel covers now: a spear's line, a pendulum's row, the hailed or tethered enemy,
## Winter Heart's square, Ice Stream's line.
func _frost_object_cells(o: Dictionary) -> Array:
	match o["frost"]:
		&"spear":
			return _spear_cells(o)
		&"pendulum":
			return _pendulum_cells(o)
		&"heart":
			return _heart_cells(o["cell"], int(o["t"]))
		&"stream":
			return _stream_line(o["from"], o["dir"])
	var v: Unit = o.get("target")
	return [v.cell] if v != null and v.is_alive() else []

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
		if o["kind"] == &"boulder":   # the ticks until its next roll (or its burst)
			out.append({"cell": o["cell"], "text": str(maxi(int(o["next"]), 0))})
		elif o["kind"] in [&"aura_orb", &"nova_orb"] and not orb_pulse_cells(o).is_empty():   # a Firebrand orb: one number, the ticks to its Pulse
			out.append({"cell": o["cell"], "text": str(maxi(int(o["pulse"]), 0))})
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
		if o.get("channel", false):   # Stone Storm's channel runs out
			_stone_storm_end(o["owner"])

func _sequence_hit(o: Dictionary, st: Dictionary) -> void:
	if st.get("water", false):
		_water_stage_hit(o, st)
		return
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
	if st.get("duel", false):   # the Firebrand's Strikes and sprays: magic, enemies only, two steps up on a Sweet Spot
		_duel_stage_hit(o, st)
		return
	if st.get("around", false):   # Stone Storm: the tiles round the caster now
		st["cells"] = _around(owner.cell)
	tremor_landed.emit(st["cells"], o["ability"])
	var rows: Array = []
	var hit: Array = []
	for u: Unit in units.duplicate():
		if u.is_alive() and not u.has_status(Tuning.STATUS_BURROWED) and (st["cells"] as Array).has(u.cell) and u != st.get("spare"):
			var amount := roundi(Rules.roll_dice(rng, String(st["dice"])) * float(st["mult"]))
			rows.append(_tremor_hit(owner, u, amount))
			hit.append(u)
	rows.append_array(_take_ruptures())
	if not rows.is_empty():
		ground_hurt.emit(rows)
		log_message.emit("%s's %s lands" % [owner.unit_name, (o["ability"] as Ability).display_name])
	if st.has("throw"):   # Upthrust: the units beside the centre are thrown 1 tile out
		var centre: Vector2i = st["throw"]
		for u: Unit in hit:
			if u.is_alive() and u.cell != centre:
				_slide(u, _axis_dir(centre, u.cell), 1, owner)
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
		elif o["kind"] == &"boulder":   # where it is, and its path on
			var c: Vector2i = o["cell"]
			for _k in Tuning.BOULDER_MAX - int(o["rolled"]) + 1:
				if not _open(c):
					break
				out.append(c)
				if unit_at(c) != null and c != o["cell"]:
					break   # it stops at the first unit
				c += o["dir"]
		elif o["kind"] == &"dive":
			out.append_array(_square(o["cell"], 1))
		elif o["kind"] == &"storm" and o.get("anchor", 0) == 0 and (o["dice"] != "" or o["sk"] in [&"front", &"convergence"]):
			out.append_array(storm_cells(o))   # a storm that hits or pushes: its tiles are about to be hit
	out.append_array(_frost_cells())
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
		&"slab_ride":
			if Grid.distance(user.cell, cell) != 1:
				log_message.emit("Aim at a tile beside you")
				return false
		&"thump", &"drag_fault":
			if not own_fault(user).has(cell):
				log_message.emit("Aim at a tile of your Fault Field")
				return false
		&"rockslide", &"earthen_wall", &"seesaw":
			if own_stone(user).is_empty():
				log_message.emit("%s needs your stone" % ability.display_name)
				return false
		&"push_pull_wall":
			var far := Grid.distance(user.cell, cell)
			if not own_stone(user).has(cell) or far < s.stone_min or far > s.stone_max:
				log_message.emit("Aim at a tile of your stone %d-%d tiles from you" % [s.stone_min, s.stone_max])
				return false
		&"stream_beam", &"splash":
			if dir == Vector2i.ZERO:
				log_message.emit("Aim away from you")
				return false
		&"waterspout", &"tsunami", &"wave_collision":
			if own_water(user).is_empty():
				log_message.emit("%s needs your water" % ability.display_name)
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
		var sq := _start_sequence(user, ability, _tremor_stages(user, s, cell), WAVE_KINDS.has(kind), kind != &"echo")
		if kind == &"stone_storm":   # a channel: using another skill lets it go; Still while it lasts
			sq["channel"] = true
			channels[user] = []
			user.statuses[Tuning.STATUS_STILL] = 2
			user.item_state[&"stone_storm"] = true
	match kind:
		&"slab_ride":
			_start_ride(user, ability, dir, dice)
		&"barrage":
			for c: Vector2i in [user.cell, user.cell + Vector2i(1, 0), user.cell + Vector2i(0, 1), user.cell + Vector2i(1, 1)]:
				if grid.has_tile(c) and not grid.walls.has(c):
					field.tiles[c] = {"id": &"worked", "ticks": field.FOREVER}   # the recoil works the ground for good
			field.revision += 1
			_ground_changed()
		&"stream_beam":
			var mult := 1.0
			var beam: Array = _stream_cells(user, cell)
			var rows: Array = []
			for c: Vector2i in beam:
				var u := unit_at(c)
				if u != null and u.is_alive() and u.side != user.side and not u.has_status(Tuning.STATUS_BURROWED):
					rows.append(_water_hit(user, u, roundi(Rules.roll_dice(rng, dice) * mult)))
					mult = maxf(mult - 0.25, 0.25)   # each unit it pierces takes a quarter less
			rows.append_array(_take_ruptures())
			if not rows.is_empty():
				ground_hurt.emit(rows)
			_leave_water(user, beam)
		&"splash":
			var splash: Array = _splash_cells(user, cell)
			var rows: Array = []
			for c: Vector2i in splash:
				var u := unit_at(c)
				if u != null and u.is_alive() and u.side != user.side and not u.has_status(Tuning.STATUS_BURROWED):
					rows.append(_water_hit(user, u, Rules.roll_dice(rng, dice)))
			rows.append_array(_take_ruptures())
			if not rows.is_empty():
				ground_hurt.emit(rows)
			_leave_water(user, splash)
		&"whirlpool":
			_leave_water(user, _square(cell, 1))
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
					"next": boulder_tick(), "dice": dice, "id": _boulder_ids})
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
		&"push_pull_wall":
			var step := _wall_step(user, cell)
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
			tremor_shot.emit(cell, flew_to, ability)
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
## One roll: a tile on. It rolls into a unit and bursts on its next roll (so the board shows it reach the unit first);
## a wall, stone or the end of its path sets it off at once.
func _boulder_roll(o: Dictionary) -> void:
	if o.has("hit"):
		_boulder_blast(o)
		return
	var to: Vector2i = o["cell"] + o["dir"]
	if int(o["rolled"]) >= Tuning.BOULDER_MAX or not _open(to):
		_boulder_blast(o)
		return
	o["cell"] = to
	o["rolled"] = int(o["rolled"]) + 1
	if unit_at(to) != null:
		o["hit"] = to   # it reached a unit: the burst comes next roll
		log_message.emit("The boulder rolls into %s" % unit_at(to).unit_name)

## Ticks between a boulder's rolls.
static func boulder_tick() -> int:
	return maxi(Tuning.PULSE_TICKS / Tuning.BOULDER_STEP, 1)

func _boulder_blast(o: Dictionary) -> void:
	board_objects.erase(o)
	var owner: Unit = o["owner"]
	var rolled := int(o["rolled"])
	var r := 0 if rolled < 3 else (1 if rolled < 6 else 2)
	var center: Vector2i = o.get("hit", o["cell"])
	tremor_landed.emit(_square(center, r).filter(func(c: Vector2i) -> bool: return Grid.distance(c, center) <= r), o["ability"])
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
		if u != owner and u.is_alive() and maxi(absi(Grid.offset(u.cell, to).x), absi(u.cell.y - to.y)) == 1:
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

## Push-Pull Wall: a stone 1-3 from the caster flies away from it (a push), one 4 or more away flies toward it (a pull).
const WALL_PULL_FROM := 4
func _wall_step(user: Unit, cell: Vector2i) -> Vector2i:
	return _axis_dir(cell, user.cell) if Grid.distance(user.cell, cell) >= WALL_PULL_FROM else _axis_dir(user.cell, cell)

## Tremor sequence skills: the kinds that are a tick sequence, and those that are waves (they fire the wave Instants).
const TICK_KINDS: Array[StringName] = [&"rock_fall", &"barrage", &"cairns", &"millrace", &"slab", &"ripple", &"knock", &"counter_tide",
		&"fan", &"wavefront", &"closing", &"resonance", &"creep", &"collision", &"echo",
		&"whirlpool", &"waterspout", &"tsunami", &"wave_collision", &"stone_storm", &"upthrust", &"thump", &"drag_fault"]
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
		&"rock_fall":   # an X: the tile and its 4 corners; the 4 sides are safe
			st.append(_prop(_stage(5, _x_cells(cell), dice), &"rock", cell))
		&"barrage":
			for k in 4:
				st.append(_prop(_stage(2 + 2 * k, _plus_cells(cell) if k % 2 == 0 else _x_cells(cell), dice), &"rock", cell))   # plus, X, plus, X: the safe tiles swap
		&"cairns":
			for i in 3:
				st.append(_prop(_stage(3 * (i + 1), _plus_cells(cell + dfw * 2 * i), dice), &"cairn", cell + dfw * 2 * i))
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
			st.append(_stage(6, _x_cells(cell).filter(func(x: Vector2i) -> bool: return x != cell), s.tremor_dice2))   # the 4 corners; the sides are safe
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
					if l == 0 and r >= 2:   # the safe lane down the middle
						continue
					row.append(user.cell + df * r + across * l)
				st.append(_stage(2 * r, row, dice))
		&"wavefront":
			for r in range(1, 4):
				st.append(_stage(2 * r, _ring(cell, r).filter(func(x: Vector2i) -> bool: return r == 1 or (x.x != cell.x and x.y != cell.y)), dice))
		&"closing":
			for r in range(4, 0, -1):
				if r == 2:   # the safe ring: never hit
					continue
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
			st.append(_stage(2, _plus_cells(cell), dice))
		&"stone_storm":   # 5 whirls round the caster, wherever it stands when each lands
			for k in 5:
				var whirl := _stage(2 + 2 * k, _around(user.cell), dice)
				whirl["around"] = true
				st.append(whirl)
		&"upthrust":   # a plus that throws the units beside its centre out; riding, under the slab, sooner
			var ride := _ride_of(user)
			var centre: Vector2i = ride["cell"] if not ride.is_empty() else cell
			var burst := _stage(2 if not ride.is_empty() else 4, _plus_cells(centre), dice)
			burst["throw"] = centre
			if not ride.is_empty():
				burst["spare"] = user   # the rider over it
			st.append(burst)
		&"thump":
			st.append(_stage(2, _plus_cells(cell), dice))
		&"drag_fault":   # a 3-tile crack from the field's tile, the way clicked
			var dd := _aim_dir if absi(_aim_dir.x) + absi(_aim_dir.y) == 1 else dfw
			for k in 3:
				st.append(_stage(2 + 2 * k, [cell, cell + dd, cell + dd * 2], dice))
		&"whirlpool":   # Tidecaller: the 8 tiles round the aim, clockwise, a tile a tick; the centre is safe
			var round8: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
			for k in round8.size():
				st.append(_water_stage(_stage(1 + k, [cell + round8[k]], dice)))
		&"waterspout":   # Tidecaller: 4 random tiles of a 4x4, chosen now and shown
			var pool: Array = _spout_area(cell).filter(func(c: Vector2i) -> bool: return _open(c))
			for i in range(pool.size() - 1, 0, -1):
				var j := rng.randi_range(0, i)
				var keep: Vector2i = pool[i]
				pool[i] = pool[j]
				pool[j] = keep
			for k in mini(4, pool.size()):
				st.append(_water_stage(_stage(2 + 2 * k, [pool[k]], dice)))
		&"tsunami":   # Tidecaller: 6 wide, 3 deep, rolling away from the caster, scooping what it meets
			for r in 3:
				var row: Array = []
				for l in range(-3, 3):
					row.append(cell + dfw * r + side * l)
				st.append(_water_stage(_stage(2 * (r + 1), row, dice), dfw))
		&"wave_collision":   # Tidecaller: two waves 7 long close on the tile from either side
			for k in 3:
				var left: Array = []
				var right: Array = []
				for l in range(-3, 4):
					left.append(cell + dfw * l - side * (3 - k))
					right.append(cell + dfw * l + side * (3 - k))
				st.append(_water_stage(_stage(2 * (k + 1), left, dice), side))
				st.append(_water_stage(_stage(2 * (k + 1), right, dice), -side))
			var middle: Array = []
			for l in range(-3, 4):
				middle.append(cell + dfw * l)
			var meet := _water_stage(_stage(8, middle, dice, 1.5))
			meet["gather"] = true
			st.append(meet)
		&"echo":
			var last: Variant = user.item_state.get(&"last_quake")
			if last != null:
				st.append(_stage(6, last["cells"], String(last["dice"]), s.tremor_share))
	return st

## Where a skill aimed at `cell` starts when it isn't the caster's own tile, for the aim preview: a Feed skill's fire, a Bound
## skill's water, a Sweet Spot spell's Nova Orb, Crossfire's orb. [] when it starts from the caster.
func aim_origins(user: Unit, ability: Ability, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var from := Vector2i(-999, -999)
	if ability.get("feeds") == true:
		from = _feed_origin(user, cell)
	elif ability.get("bound") == true and ability.range_tiles > 0:
		from = _bound_origin(user, cell)
	elif ability is SkillDef and (ability as SkillDef).duel == &"crossfire":
		var sh := duel_shape(user, ability as SkillDef, cell)
		var mine := orbs_of(user)
		if not sh.is_empty() and not mine.is_empty():
			mine.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Grid.distance(a["cell"], cell) < Grid.distance(b["cell"], cell))
			from = mine[0]["cell"]
	elif ability is SkillDef and (ability as SkillDef).sweet:
		from = duel_origin(user, ability as SkillDef, cell)
	if from.x != -999 and from != user.cell and grid.has_tile(from):
		out.append(from)
	return out

## A Firebrand spell's Sweet Spots aimed at `cell`, its Strikes' too: the tiles that take the hit two steps up.
func aim_sweet(user: Unit, ability: Ability, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not ability is SkillDef or (ability as SkillDef).duel == &"":
		return out
	var sh := duel_shape(user, ability as SkillDef, cell)
	if sh.is_empty():
		return out
	var raw: Array = (sh["sweet"] as Array).duplicate()
	for st: Dictionary in sh["strikes"]:
		raw.append_array(st["sweet"])
	for c: Vector2i in raw:
		if grid.has_tile(c) and not grid.walls.has(c) and not out.has(c):
			out.append(c)
	return out

## The tiles a skill aimed at `cell` will cover, by its real shape: a channel's ground, a square, a Tremor sequence or move.
## [] means the plain diamond of area_radius (and the weapon's hit cells), which the caller draws as before.
func aim_cells(user: Unit, ability: Ability, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not ability is SkillDef:
		return out
	var s := ability as SkillDef
	var raw: Array = []
	if s.duel != &"" and not duel_shape(user, s, cell).is_empty():
		raw = duel_shape(user, s, cell)["cells"]
	elif s.tremor_kind != &"" and s.tremor_kind != &"settle":
		raw = _tremor_footprint(user, s, cell)
	elif s.channel_ticks > 0 and s.ground != &"":
		if s.channel_shape == &"beam":
			raw = _beam_cells(user, _axis_dir(user.cell, cell))
		else:
			raw = _channel_cells(user, s, cell)
	elif s.get("square") == true and s.area_radius > 0:
		raw = _square(cell, s.area_radius)
	elif s.pyro != &"" and not PYRO_NOT_SHAPES.has(s.pyro):
		raw = pyro_cells(user, s, cell)
	for c: Vector2i in raw:
		if grid.has_tile(c) and not out.has(c):
			out.append(c)
	return out

## Where a Tremor skill reaches: its sequence's tiles, or the path of its stone, boulder, dash, slide or tunnel.
func _tremor_footprint(user: Unit, s: SkillDef, cell: Vector2i) -> Array:
	if s.tremor_kind == &"waterspout":   # the random 4 are chosen at the cast; the aim shows the whole 4x4
		return _spout_area(cell)
	if TICK_KINDS.has(s.tremor_kind):
		var cells: Array = []
		for st: Dictionary in _tremor_stages(user, s, cell):
			cells.append_array(st["cells"])
		return cells
	var dir := _axis_dir(user.cell, cell)
	var out: Array = []
	match s.tremor_kind:
		&"stomp":
			out = _stomp_line(user, cell)
		&"crag":
			out = _square(cell, 1)
		&"stream_beam":
			out = _stream_cells(user, cell)
		&"splash":
			out = _splash_cells(user, cell)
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
		&"push_pull_wall":
			var step := _wall_step(user, cell)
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
		&"slab_ride":
			out = _ride_path(user.cell, dir)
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
				o["next"] = boulder_tick()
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
		&"ride":
			o["next"] = int(o["next"]) - 1
			if int(o["next"]) <= 0:
				o["next"] = Tuning.SLAB_RIDE_STEP
				_ride_step(o)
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

# --- Tremor additions (docs/decisions/combat/2026-11-15-tremor-additions.md) --------------------

## The 4 tiles beside `c` (within 1).
func _around(c: Vector2i) -> Array:
	return [c + Vector2i(1, 0), c + Vector2i(-1, 0), c + Vector2i(0, 1), c + Vector2i(0, -1)]

## Stone Storm's channel ends: Still goes with it.
func _stone_storm_end(user: Unit) -> void:
	if user.item_state.has(&"stone_storm"):
		user.item_state.erase(&"stone_storm")
		user.statuses.erase(Tuning.STATUS_STILL)
		channels.erase(user)

## The tiles of Fault Field `user` channels now.
func own_fault(user: Unit) -> Array:
	if not channels.has(user):
		return []
	return (channels[user] as Array).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"fault")

## Fault Field anchors its channeler: nothing pushes or pulls it.
func _anchored(u: Unit) -> bool:
	return (u.item_state.has(&"fault_field") and channels.has(u)) or _in_dead_air(u)   # and Hold's dead air

## Fault Field: an enemy of its channeler stepping onto or off it ends its walk there.
func _fault_stops(unit: Unit, from: Vector2i, to: Vector2i) -> bool:
	for owner: Unit in channels.keys():
		if owner.side == unit.side or not owner.item_state.has(&"fault_field"):
			continue
		var f := own_fault(owner)
		if f.has(from) != f.has(to):
			return true
	return false

## Slab Ride's run from `start`: 3 tiles out the way of `dir` (fewer at the map's edge), then back to `start`.
func _ride_path(start: Vector2i, dir: Vector2i) -> Array:
	var out: Array = []
	if dir == Vector2i.ZERO:
		return out
	var c := start
	for _k in Tuning.SLAB_RIDE_TILES:
		c += dir
		if not grid.has_tile(c):
			break
		out.append(c)
	var back: Array = out.duplicate()
	back.reverse()
	back.pop_front()
	back.append(start)
	return out + back if not out.is_empty() else out

## The slab `user` rides now, or {}.
func _ride_of(user: Unit) -> Dictionary:
	for o: Dictionary in board_objects:
		if o["kind"] == &"ride" and o.get("rider") == user:
			return o
	return {}

func _start_ride(user: Unit, ability: Ability, dir: Vector2i, dice: String) -> void:
	var path := _ride_path(user.cell, dir)
	if path.is_empty():
		return
	board_objects.append({"kind": &"ride", "owner": user, "ability": ability, "path": path, "idx": 0, "next": Tuning.SLAB_RIDE_STEP,
			"hit": [], "dice": dice, "rider": user, "cell": user.cell})
	user.item_state[&"riding"] = true
	user.statuses[Tuning.STATUS_STILL] = 2
	log_message.emit("%s rides a slab" % user.unit_name)

## One tile on: it hits the unit there once, and carries its rider when the tile is free.
func _ride_step(o: Dictionary) -> void:
	var path: Array = o["path"]
	var owner: Unit = o["owner"]
	var c: Vector2i = path[int(o["idx"])]
	o["idx"] = int(o["idx"]) + 1
	o["cell"] = c
	var rider: Variant = o.get("rider")
	var u := unit_at(c)
	if u != null and u != rider and u.is_alive() and not u.has_status(Tuning.STATUS_BURROWED) and not (o["hit"] as Array).has(u):
		(o["hit"] as Array).append(u)
		var rows: Array = [_tremor_hit(owner, u, Rules.roll_dice(rng, String(o["dice"])))]
		rows.append_array(_take_ruptures())
		ground_hurt.emit(rows)
	if rider is Unit and (rider as Unit).is_alive() and _free_tile(c):
		(rider as Unit).cell = c
		(rider as Unit).height = grid.height_at(c)
		unit_stepped.emit(rider, c)
		_sync_follow_casts(rider)
	if int(o["idx"]) >= path.size():
		board_objects.erase(o)
		if rider is Unit:
			_dismount(rider)
	field.revision += 1

## Slab Ride again: the rider steps off on the slab's tile, and the slab runs on alone.
func _step_off(user: Unit) -> bool:
	var o := _ride_of(user)
	var c: Vector2i = o["cell"]
	if c != user.cell and not _free_tile(c):
		log_message.emit("No room to step off there")
		return false
	user.cell = c
	user.height = grid.height_at(c)
	o["rider"] = null
	_dismount(user)
	unit_stepped.emit(user, c)
	_enter_ground(user)
	log_message.emit("%s steps off the slab" % user.unit_name)
	resources_changed.emit()
	return true

func _dismount(user: Unit) -> void:
	user.item_state.erase(&"riding")
	user.statuses.erase(Tuning.STATUS_STILL)

# --- Ranger additions (docs/decisions/combat/2026-11-15-ranger-additions.md) --------------------

## The units on the straight line from `from` going `d`, in order, out to `reach` tiles or the first wall.
func _line_units(from: Vector2i, d: Vector2i, reach: int) -> Array:
	var out: Array = []
	var c := from
	for _k in reach:
		c += d
		if _bolt_blocked(c):
			break
		var u := unit_at(c)
		if u != null and u.is_alive():
			out.append(u)
	return out

## A unit moved by a skill, not a walk: no opportunity attacks.
func _dart(u: Unit, to: Vector2i) -> void:
	u.turn_to(Grid.offset(to, u.cell))
	u.cell = to
	u.height = grid.height_at(to)
	unit_stepped.emit(u, to)
	_sync_follow_casts(u)
	_enter_ground(u)

## The Ranger additions' uses. Each pays and logs itself.
func _use_ranger(user: Unit, ability: Ability, cell: Vector2i, dir: Vector2i, tier: int) -> bool:
	var s := ability as SkillDef
	var d := _axis_dir(user.cell, cell)
	var reach := Rules.range_of(user, ability)
	var target: Unit = null
	var line: Array = []
	match s.ranger_kind:
		&"boomerang", &"prey":
			if not Rules.legal_aim(user, ability, user.cell, cell):
				log_message.emit("Out of range")
				return false
			target = unit_at(cell)
			if target == null or target.side == user.side:
				log_message.emit("Aim at an enemy")
				return false
		&"barbed", &"returning":
			if d == Vector2i.ZERO or (cell.x != user.cell.x and cell.y != user.cell.y):
				log_message.emit("Aim down a straight line")
				return false
			line = _line_units(user.cell, d, reach)
			if s.ranger_kind == &"barbed":
				for u: Unit in line:
					if u.side != user.side:
						target = u   # the first enemy; allies are passed
						break
			elif not line.is_empty():
				target = line[0]
			if target == null:
				log_message.emit("No one on that line")
				return false
		&"running":
			var n := Grid.distance(user.cell, cell)
			if d == Vector2i.ZERO or (cell.x != user.cell.x and cell.y != user.cell.y) or n > s.ranger_n:
				log_message.emit("Run up to %d tiles in a straight line" % s.ranger_n)
				return false
			for k in range(1, n + 1):
				if not _free_tile(user.cell + d * k):
					log_message.emit("The way is blocked")
					return false
	var cost_ap := user.ap_cost_of(ability, tier)
	var cost_energy := user.energy_cost_of(ability, tier)
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name] if tier <= 1 else "%s uses %s (Tier %d)" % [user.unit_name, ability.display_name, tier])
	match s.ranger_kind:
		&"boomerang":
			_resolve(user, ability, [target], target.cell, "", {}, tier)
			var rebound := _rebound_tile(user, target)
			if rebound.x != -999:
				board_objects.append({"kind": &"boomerang", "owner": user, "ability": ability, "cell": rebound, "ap": cost_ap, "energy": cost_energy})
				log_message.emit("The shot rebounds: catch it before your turn ends")
		&"prey":
			action_executed.emit(user, ability, target.cell, [], "")   # the marking plays (CombatDirector); its shot comes at the end
			_end_channel(user, "")
			board_objects.append({"kind": &"prey", "owner": user, "ability": ability, "prey": target, "ticks": Tuning.PREY_TICKS,
					"next": Tuning.PREY_EVERY, "dice": s.ranger_dice, "dash": Vector2i(-999, -999), "tier": tier})
			channels[user] = []
			log_message.emit("%s marks %s as Prey" % [user.unit_name, target.unit_name])
		&"barbed":
			_resolve(user, ability, [target], target.cell, "", {}, tier)
			var spot := Vector2i(-999, -999)
			for c: Vector2i in _square(target.cell, 2):
				if Grid.distance(c, target.cell) == 2 and _free_tile(c) and (spot.x == -999 or Grid.distance(c, user.cell) < Grid.distance(spot, user.cell)):
					spot = c
			if spot.x != -999:
				_dart(user, spot)
			if target.is_alive():
				board_objects = board_objects.filter(func(o: Dictionary) -> bool: return not (o["kind"] == &"barbed" and o["owner"] == user))
				board_objects.append({"kind": &"barbed", "owner": user, "unit": target, "ticks": Tuning.BARBED_TICKS, "left": s.ranger_n})
				log_message.emit("%s is Barbed" % target.unit_name)
		&"running":
			var shoot := dir if absi(dir.x) + absi(dir.y) == 1 else d   # no direction picked: down the run
			for _k in Grid.distance(user.cell, cell):
				_dart(user, user.cell + d)
				for u: Unit in _line_units(user.cell, shoot, reach):
					if u.side != user.side:
						_resolve(user, ability, [u], u.cell, "", {}, tier)
						break
				if state == State.ENDED or not user.is_alive():
					break
		&"momentum":
			action_executed.emit(user, ability, cell, [], "")   # it plays (CombatDirector); it hits nobody
			user.item_state[&"momentum"] = s.ranger_n
			user.item_state[&"momentum_gain"] = 0
			log_message.emit("%s builds Momentum" % user.unit_name)
		&"returning":
			_resolve(user, ability, [target], target.cell, "", {}, tier)
			var back: Array = _line_units(user.cell, d, reach).filter(func(u: Unit) -> bool: return u != user)
			if state != State.ENDED and not back.is_empty():
				var scales := {}
				for u: Unit in back:
					scales[u] = s.ranger_share
				log_message.emit("The bolt comes back")
				_resolve(user, ability, back, back[0].cell, "echo", scales, tier)
		&"barrage":
			action_executed.emit(user, ability, cell, [], "")   # its stance plays (CombatDirector); it hits nobody now
			user.add_status(Tuning.STATUS_BARRAGE, 2)
			user.item_state[&"barrage_n"] = s.ranger_n
			user.item_state[&"barrage_dir"] = user.facing if user.facing != Vector2i.ZERO else Vector2i(1, 0)
			log_message.emit("%s takes a Barrage Stance" % user.unit_name)
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

## Boomerang Shot: the free tile nearest the middle of the line between you and the target.
func _rebound_tile(user: Unit, target: Unit) -> Vector2i:
	var mid := Vector2i(roundi((user.cell.x + target.cell.x) / 2.0), roundi((user.cell.y + target.cell.y) / 2.0))
	var best := Vector2i(-999, -999)
	for c: Vector2i in _square(mid, 2):
		if _free_tile(c) and c != user.cell and (best.x == -999 or Grid.distance(c, mid) < Grid.distance(best, mid)):
			best = c
	return best

## Walking onto your Rebound tile catches the shot: its AP and Energy back, its cooldown reset.
func _catch_boomerang(unit: Unit) -> void:
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] != &"boomerang" or o["owner"] != unit or o["cell"] != unit.cell:
			continue
		board_objects.erase(o)
		unit.ap = minf(unit.ap + float(o["ap"]), unit.max_ap)
		for _i in int(o["energy"]):
			unit.add_energy()
		unit.cooldowns.erase(Unit.root_of(o["ability"]))
		log_message.emit("%s catches the shot" % unit.unit_name)
		resources_changed.emit()

## Prey Circuit: the Prey channel of `user`, or {}.
func _prey_of(user: Unit) -> Dictionary:
	for o: Dictionary in board_objects:
		if o["kind"] == &"prey" and o["owner"] == user:
			return o
	return {}

## Prey Circuit again: the dash tile, within 5 in a straight line, free, through no wall. Free to pick.
func _prey_pick(user: Unit, cell: Vector2i) -> bool:
	if not _prey_dash_ok(user.cell, cell):
		log_message.emit("Pick a free tile up to %d away in a straight line" % Tuning.PREY_DASH)
		return false
	_prey_of(user)["dash"] = cell
	log_message.emit("%s picks a dash tile" % user.unit_name)
	return true

func _prey_dash_ok(from: Vector2i, to: Vector2i) -> bool:
	var d := _axis_dir(from, to)
	if d == Vector2i.ZERO or (to.x != from.x and to.y != from.y) or Grid.distance(from, to) > Tuning.PREY_DASH or not _free_tile(to):
		return false
	var c := from + d
	while c != to:
		if _bolt_blocked(c) or field.surface_at(c) == &"stone":
			return false
		c += d
	return true

## Every tick: Prey Circuit's strays and finish, Barbed's life.
func _tick_ranger_object(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	o["ticks"] = int(o["ticks"]) - 1
	match o["kind"]:
		&"barbed":
			if int(o["ticks"]) <= 0 or not (o["unit"] as Unit).is_alive():
				board_objects.erase(o)
		&"prey":
			var prey: Unit = o["prey"]
			if not owner.is_alive() or not prey.is_alive() or Grid.distance(owner.cell, prey.cell) > Rules.range_of(owner, o["ability"]):
				board_objects.erase(o)
				channels.erase(owner)
				log_message.emit("%s loses the Prey" % owner.unit_name)
				return
			o["next"] = int(o["next"]) - 1
			if int(o["next"]) <= 0:
				o["next"] = Tuning.PREY_EVERY
				var stray: Unit = null
				for u: Unit in units:
					if u != prey and u.is_alive() and u.side == prey.side and Grid.distance(u.cell, prey.cell) <= Tuning.PREY_STRAY_REACH and (stray == null or Grid.distance(u.cell, prey.cell) < Grid.distance(stray.cell, prey.cell)):
						stray = u
				if stray != null:
					log_message.emit("A stray arrow hits %s" % stray.unit_name)
					_apply_damage(owner, stray, Rules.roll_dice(rng, String(o["dice"])), {}, Ability.DamageType.PHYSICAL)
			if int(o["ticks"]) <= 0:
				board_objects.erase(o)
				channels.erase(owner)
				_prey_finish(o)

## Prey Circuit ends: the dash (pushing each enemy passed 1 tile aside; the first becomes the Prey), then the shot.
func _prey_finish(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	var prey: Unit = o["prey"]
	var dash: Vector2i = o["dash"]
	if dash.x != -999 and _prey_dash_ok(owner.cell, dash):
		var d := _axis_dir(owner.cell, dash)
		var across := Vector2i(d.y, d.x)
		var c := owner.cell + d
		var swapped := false
		while c != dash + d:
			var u := unit_at(c)
			if u != null and u != owner and u.side != owner.side:
				for side: Vector2i in [across, -across]:
					if _free_tile(c + side):
						_dart(u, c + side)
						break
				if not swapped:
					prey = u   # the Prey passes to the first one pushed
					swapped = true
			c += d
		_dart(owner, dash)
	if prey.is_alive() and Grid.distance(owner.cell, prey.cell) <= Rules.range_of(owner, o["ability"]):
		log_message.emit("%s shoots the Prey" % owner.unit_name)
		_resolve(owner, o["ability"], [prey], prey.cell, "", {}, int(o["tier"]))

## Barbed Tether: your hit on the unit you Barbed builds 1 more Armor Shred, up to the skill's count.
func _barbed_shred(user: Unit, v: Unit) -> void:
	for o: Dictionary in board_objects:
		if o["kind"] == &"barbed" and o["owner"] == user and o["unit"] == v and int(o["left"]) > 0:
			o["left"] = int(o["left"]) - 1
			v.add_shred(1)
			return

## Momentum: one hit a use counts, up to the skill's count.
func _momentum_count(user: Unit) -> void:
	if int(user.item_state.get(&"momentum", 0)) <= 0 or int(user.item_state.get(&"momentum_serial", -1)) == _use_serial:
		return
	user.item_state[&"momentum_serial"] = _use_serial
	user.item_state[&"momentum"] = int(user.item_state[&"momentum"]) - 1
	user.item_state[&"momentum_gain"] = int(user.item_state.get(&"momentum_gain", 0)) + 1

## Its turn starts: Momentum's Move lands for this turn.
func _momentum_turn(unit: Unit) -> void:
	if unit.item_state.has(&"momentum_next"):
		unit.item_state[&"momentum_move_now"] = unit.item_state[&"momentum_next"]
		unit.item_state.erase(&"momentum_next")
		log_message.emit("%s has +%d Move from Momentum" % [unit.unit_name, int(unit.item_state[&"momentum_move_now"])])

## Its turn ends: Momentum's hits become next turn's Move; an uncaught Boomerang is gone.
func _ranger_turn_end(unit: Unit) -> void:
	if unit.item_state.has(&"momentum"):
		var gain := int(unit.item_state.get(&"momentum_gain", 0))
		if gain > 0:
			unit.item_state[&"momentum_next"] = gain
		for k: StringName in [&"momentum", &"momentum_gain", &"momentum_serial"]:
			unit.item_state.erase(k)
	board_objects = board_objects.filter(func(o: Dictionary) -> bool: return not ((o["kind"] == &"boomerang" or (o["kind"] == &"nova_orb" and o.get("twin", false))) and o["owner"] == unit))   # an uncaught Boomerang, a Twin Orb

## Barrage Stance applies to this shot: a Bow or Crossbow weapon attack, or a one-target weapon-dice shot skill.
func _barrage_on(user: Unit, ability: Ability) -> bool:
	if not user.has_status(Tuning.STATUS_BARRAGE) or ability.get("ranger_kind") not in [null, &""]:
		return false
	var w := user.weapon_for(ability)
	if w == null or not (w.weapon_type in [Energy.Weapons.Type.BOW, Energy.Weapons.Type.CROSSBOW]):
		return false
	return WeaponVariants.is_weapon_attack(user, ability) or (ability.get("weapon_dice") == true and ability.area_radius <= 0)

## Barrage Stance's lane: 3 wide, straight ahead the way you faced when you took it, out to the shot's range.
func barrage_lane(user: Unit, ability: Ability) -> Array:
	var f: Vector2i = user.item_state.get(&"barrage_dir", user.facing)
	var across := Vector2i(f.y, f.x)
	var out: Array = []
	for r in range(1, Rules.range_of(user, ability) + 1):
		for l in [-1, 0, 1]:
			out.append(user.cell + f * r + across * l)
	return out

## The enemies in the lane, nearest first, up to the stance's count.
func _barrage_targets(user: Unit, lane: Array) -> Array:
	var out: Array = []
	for u: Unit in units:
		if u.is_alive() and u.side != user.side and lane.has(u.cell):
			out.append(u)
	out.sort_custom(func(a: Unit, b: Unit) -> bool: return Grid.distance(a.cell, user.cell) < Grid.distance(b.cell, user.cell))
	return out.slice(0, int(user.item_state.get(&"barrage_n", Tuning.BARRAGE_DEFAULT)))

# --- Verdant rework (docs/decisions/combat/2026-11-15-verdant-rework.md) ----------------------

var flowers: Dictionary = {}   # Bramble Bloom: cell -> {owner, dice}

func seeds_of(user: Unit) -> Array:
	return board_objects.filter(func(o: Dictionary) -> bool: return o["kind"] == &"seed" and o["owner"] == user)

func _seed_at(user: Unit, cell: Vector2i) -> Dictionary:
	for o: Dictionary in seeds_of(user):
		if o["cell"] == cell:
			return o
	return {}

## A Seed of `user`'s; at most 3, the oldest goes.
func _add_seed(user: Unit, cell: Vector2i, ticks: int) -> void:
	var mine := seeds_of(user)
	while mine.size() >= Tuning.SEED_MAX:
		board_objects.erase(mine.pop_front())
	board_objects.append({"kind": &"seed", "owner": user, "cell": cell, "ticks": ticks, "ability": null})
	field.revision += 1

## The units on the straight line from `from` toward `to`, `n` tiles, stopping at walls; and those tiles.
func _line_tiles(from: Vector2i, to: Vector2i, n: int) -> Array:
	var d := _axis_dir(from, to)
	var out: Array = []
	if d == Vector2i.ZERO:
		return out
	for k in range(1, n + 1):
		var c := from + d * k
		if _bolt_blocked(c):
			break
		out.append(c)
	return out

func _use_verdant(user: Unit, ability: Ability, cell: Vector2i, dir: Vector2i, tier: int) -> bool:
	var s := ability as SkillDef
	var t := unit_at(cell)
	match s.verdant:
		&"pitcher":
			if t == null or t.side == user.side or Grid.distance(t.cell, user.cell) != 1 or not t.has_status(&"restrained"):
				log_message.emit("Swallow an adjacent Restrained enemy")
				return false
		&"cocoon":
			if t == null or t == user or t.side != user.side or Grid.distance(t.cell, user.cell) != 1:
				log_message.emit("Aim at an adjacent ally")
				return false
		&"leash", &"taproot", &"parasite":
			if t == null or t.side == user.side or not Rules.legal_aim(user, ability, user.cell, cell):
				log_message.emit("Aim at an enemy in range")
				return false
		&"mirror", &"rescue":
			if t == null or t == user or t.side != user.side or not Rules.legal_aim(user, ability, user.cell, cell):
				log_message.emit("Aim at an ally in range")
				return false
		&"seed":
			if not Rules.legal_aim(user, ability, user.cell, cell) or not _free_tile(cell):
				log_message.emit("A free tile in range")
				return false
		&"sap":
			if t == null or t == user or not Rules.legal_aim(user, ability, user.cell, cell):
				log_message.emit("Aim at a unit in range")
				return false
		&"vine", &"spore", &"harvest":
			if _axis_dir(user.cell, cell) == Vector2i.ZERO:
				log_message.emit("Aim along a line")
				return false
		&"bloom":
			if not own_brambles(user).has(cell):
				log_message.emit("Aim at a tile of your brambles")
				return false
		&"burrow":
			if _seed_at(user, cell).is_empty() or Grid.distance(user.cell, cell) > ability.range_tiles:
				log_message.emit("Aim at one of your Seeds in range")
				return false
		&"leap":
			if own_grove(user).is_empty() and (not _free_tile(cell) or Grid.distance(user.cell, cell) > ability.range_tiles):
				log_message.emit("Leap to a free tile in range")
				return false
		&"drift":
			var grove := own_grove(user)
			if grove.is_empty() or Grid.distance(grove[0], cell) > ability.range_tiles:
				log_message.emit("Move your Grove up to %d tiles" % ability.range_tiles)
				return false
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name] if tier <= 1 else "%s uses %s (Tier %d)" % [user.unit_name, ability.display_name, tier])
	if ability.get("archetype") == &"mender" and s.verdant in [&"cocoon", &"leap", &"drift"]:
		action_executed.emit(user, ability, cell, [], "")   # it plays (CombatDirector); a leap's steps and a moved Grove wait for it
	if ability.get("archetype") == &"thornweaver" and s.verdant in [&"pitcher", &"leash", &"mirror", &"seed", &"mass_sprout", &"taproot", &"rescue", &"bloom", &"overgrowth", &"parasite", &"burrow", &"harvest"]:
		action_executed.emit(user, ability, cell, [], "")   # it plays (CombatDirector); they sent none, so nothing played. Steps wait for it
	match s.verdant:
		&"pitcher", &"cocoon":
			if s.verdant == &"pitcher":
				t.statuses.erase(&"restrained")
			_hold(user, t, s)
		&"leash":
			board_objects.append({"kind": &"leash", "owner": user, "unit": t, "reach": ability.range_tiles})
			log_message.emit("%s is leashed" % t.unit_name)
		&"mirror":
			user.item_state[&"mirror"] = t
			log_message.emit("%s mirrors %s" % [user.unit_name, t.unit_name])
		&"seed":
			_add_seed(user, cell, s.verdant_n)
		&"mass_sprout":
			var rows: Array = []
			for o: Dictionary in seeds_of(user):
				for u: Unit in units.duplicate():
					if u.is_alive() and u.side != user.side and Grid.distance(u.cell, o["cell"]) <= 1:
						rows.append(_apply_damage(user, u, s.verdant_n, {"sprout": true}, Ability.DamageType.MAGICAL))
				board_objects.erase(o)
			if not rows.is_empty():
				ground_hurt.emit(rows)
			field.revision += 1
		&"taproot":
			board_objects.append({"kind": &"taproot", "owner": user, "unit": t, "mark": t.cell, "ticks": Tuning.TAPROOT_TICKS, "dice": ability.damage_dice, "ability": ability})
		&"sap":
			_resolve(user, ability, [t], cell, "", {}, tier)
			board_objects.append({"kind": &"sap", "owner": user, "cell": cell, "ticks": Tuning.SAP_TICKS, "dice": s.verdant_dice, "ability": ability})
		&"vine":
			_reaching_vine(user, ability, cell, tier)
		&"spore":
			var first: Unit = null
			for c: Vector2i in _line_tiles(user.cell, cell, ability.range_tiles):
				if unit_at(c) != null:
					first = unit_at(c)
					break
			if first != null:
				var hit: Array = [first] + units.filter(func(u: Unit) -> bool: return u != first and u != user and u.is_alive() and Grid.distance(u.cell, first.cell) == 1)
				_resolve(user, ability, hit, first.cell, "", {}, tier)
				for u: Unit in hit:
					if u.side != user.side and u.is_alive():
						u.item_state[&"walk_cut"] = true
						u.statuses.erase(Tuning.STATUS_OBSCURED)
						if field.surface_at(u.cell) == &"smoke":
							field.tiles.erase(u.cell)
				field.revision += 1
				_ground_changed()
		&"rescue":
			for _i in s.verdant_n:
				if Grid.distance(t.cell, user.cell) <= 1 or not _step_toward(t, user.cell):
					break
		&"bloom":
			flowers[cell] = {"owner": user, "dice": ability.damage_dice}
			log_message.emit("The brambles flower")
		&"overgrowth":
			_overgrow(user, s.verdant_n)
		&"parasite":
			t.item_state[&"parasite"] = {"by": user, "dice": ability.damage_dice, "left": 2}
			log_message.emit("A Seed takes root in %s" % t.unit_name)
		&"burrow":
			var seed := _seed_at(user, cell)
			var from := user.cell
			_dart(user, cell)
			seed["cell"] = from
			field.revision += 1
		&"harvest":
			var used := 0
			var rows: Array = []
			for c: Vector2i in _line_tiles(user.cell, cell, Tuning.HARVEST_TILES):
				var seed := _seed_at(user, c)
				if own_brambles(user).has(c) or not seed.is_empty():
					used += 1
					for u: Unit in units.duplicate():
						if u.is_alive() and Grid.distance(u.cell, c) == 1:
							rows.append(_apply_damage(user, u, Rules.roll_dice(rng, ability.damage_dice), {}, Ability.DamageType.MAGICAL))
					if not seed.is_empty():
						board_objects.erase(seed)
					if own_brambles(user).has(c):
						field.tiles.erase(c)
						channels[user] = (channels[user] as Array).filter(func(x: Vector2i) -> bool: return x != c)
			if not rows.is_empty():
				ground_hurt.emit(rows)
			for a: Ability in user.abilities:
				if a.get("bound") == true and a != Unit.root_of(ability):
					user.cooldowns.erase(Unit.root_of(a))
			field.revision += 1
			_ground_changed()
			log_message.emit("%s harvests %d" % [user.unit_name, used])
		&"leap":
			if own_grove(user).is_empty():
				_dart(user, cell)
			_heal_hp(user, Rules.roll_dice(rng, ability.damage_dice))
			for u: Unit in units:
				if u != user and u.is_alive() and u.side == user.side and Grid.distance(u.cell, user.cell) <= 1:
					_heal_hp(u, Rules.roll_dice(rng, Tuning.LEAF_POOL_DICE))
			var pull: Unit = null
			for u: Unit in units:
				if u != user and u.is_alive() and u.side == user.side and Grid.distance(u.cell, user.cell) <= 3 and Grid.distance(u.cell, user.cell) > 1 and (pull == null or Grid.distance(u.cell, user.cell) < Grid.distance(pull.cell, user.cell)):
					pull = u
			if pull != null:
				for _i in 2:
					if Grid.distance(pull.cell, user.cell) <= 1 or not _step_toward(pull, user.cell):
						break
		&"drift":
			var grove := own_grove(user)
			var off := cell - (grove[0] as Vector2i)
			var moved: Array = []
			var kept := {}
			for c: Vector2i in grove:
				kept[c] = field.tiles[c]
				field.tiles.erase(c)
			for c: Vector2i in grove:
				var to: Vector2i = c + off
				if grid.has_tile(to) and not grid.walls.has(to):
					field.tiles[to] = kept[c]
					moved.append(to)
			channels[user] = (channels[user] as Array).filter(func(x: Vector2i) -> bool: return not grove.has(x)) + moved
			field.revision += 1
			_ground_changed()
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

## Pitcher Bloom, Cocoon: `t` leaves the board, held by `user`.
func _hold(user: Unit, t: Unit, s: SkillDef) -> void:
	t.item_state[&"held_by"] = {"by": user, "kind": s.verdant, "dice": s.damage_dice, "acid": t.fracture_stacks, "cell": t.cell, "turns": 0, "reach": s.verdant_n}
	user.item_state[&"holding"] = t
	t.cell = Vector2i(-100 - units.find(t), -100)   # off the board: nothing can reach it
	field.revision += 1
	log_message.emit("%s %s %s" % [user.unit_name, "swallows" if s.verdant == &"pitcher" else "cocoons", t.unit_name])

## Pitcher Bloom, Cocoon again: the held unit goes onto a free tile within reach, for 1 AP.
func _hold_release(user: Unit, ability: Ability, cell: Vector2i) -> bool:
	var t: Unit = user.item_state[&"holding"]
	var held: Dictionary = t.item_state[&"held_by"]
	if user.ap < Tuning.HOLD_RELEASE_AP:
		log_message.emit("Not enough AP")
		return false
	if not _free_tile(cell) or Grid.distance(user.cell, cell) > int(held["reach"]):
		log_message.emit("A free tile within %d" % int(held["reach"]))
		return false
	user.ap -= Tuning.HOLD_RELEASE_AP
	if held["kind"] in [&"cocoon", &"pitcher"]:
		action_executed.emit(user, ability, cell, [], "")   # the pod opens on its tile (CombatDirector); the ally's step waits for it
	_release(t, cell)
	resources_changed.emit()
	return true

func _release(t: Unit, cell: Vector2i) -> void:
	var held: Dictionary = t.item_state[&"held_by"]
	var by: Unit = held["by"]
	by.item_state.erase(&"holding")
	t.item_state.erase(&"held_by")
	t.cell = cell
	t.height = grid.height_at(cell)
	unit_stepped.emit(t, cell)
	_enter_ground(t)
	field.revision += 1
	log_message.emit("%s is %s" % [t.unit_name, "spat out" if held["kind"] == &"pitcher" else "set down"])

## A held unit's turn: the pitcher digests it, the cocoon heals it; a boss is spat out after 1 turn; a fallen holder lets go.
func _held_turn(t: Unit) -> void:
	var held: Dictionary = t.item_state[&"held_by"]
	var by: Unit = held["by"]
	held["turns"] = int(held["turns"]) + 1
	if held["kind"] == &"pitcher":
		_apply_damage(by, t, Rules.roll_dice(rng, String(held["dice"])) + int(held["acid"]), {}, Ability.DamageType.MAGICAL)   # Acid Pitcher: +1 a Fracture it held
	else:
		var g := _heal_hp(t, Rules.roll_dice(rng, String(held["dice"])))
		if g > 0:
			log_message.emit("%s mends in the cocoon: +%d" % [t.unit_name, g])
	if not t.is_alive():
		by.item_state.erase(&"holding")
		return
	if not by.is_alive() or (held["kind"] == &"pitcher" and t.stun_resist and int(held["turns"]) >= 1):
		var near := by.cell if by.is_alive() else Vector2i(held["cell"])
		var spot := Vector2i(-999, -999)
		for c: Vector2i in _square(near, 3):
			if _free_tile(c) and (spot.x == -999 or Grid.distance(c, near) < Grid.distance(spot, near)):
				spot = c
		if spot.x != -999:
			_release(t, spot)

## Sprout: when `user` hurts or moves an enemy near its Seeds, each Seed within 3 beams at it 2 ticks later. On its own, when it fits.
func _sprout(user: Unit, v: Unit) -> void:
	if not user.is_alive() or user.reacted:
		return
	var near: Array = seeds_of(user).filter(func(o: Dictionary) -> bool: return Grid.distance(o["cell"], v.cell) <= Tuning.SPROUT_REACH)
	if near.is_empty():
		return
	for a: Ability in user.abilities:
		if a.get("retaliates") != &"sprout" or not user.is_available(a) or user.on_cooldown(a):
			continue
		var t := skill_tier(a)
		if not user.can_pay_energy(a, t) or user.ap < user.ap_cost_of(a, t):
			continue
		user.spend(a, t)
		var dice := String((a as SkillDef).at_tier(t).damage_dice) if a is SkillDef else "1d4"
		for o: Dictionary in near:
			board_objects.erase(o)
			board_objects.append({"kind": &"beam", "owner": user, "unit": v, "dice": dice, "ticks": Tuning.SPROUT_TICKS})
		field.revision += 1
		log_message.emit("%s's Seeds sprout at %s" % [user.unit_name, v.unit_name])
		return

## Parasite Seed: the first damage it takes, it blooms for more.
func _parasite_bloom(v: Unit, info: Dictionary) -> void:
	var p: Variant = v.item_state.get(&"parasite")
	if not (p is Dictionary) or info.get("parasite", false):
		return
	v.item_state.erase(&"parasite")
	log_message.emit("The parasite blooms in %s" % v.unit_name)
	_apply_damage(p["by"], v, Rules.roll_dice(rng, String(p["dice"])), {"parasite": true, "sprout": true}, Ability.DamageType.MAGICAL)

## Every tick: Seeds fade, Sprout's beams fly, Taproot's mark waits, Sap bursts.
func _tick_verdant_object(o: Dictionary) -> void:
	if o.has("ticks"):
		o["ticks"] = int(o["ticks"]) - 1
	match o["kind"]:
		&"seed":
			if int(o["ticks"]) <= 0:
				board_objects.erase(o)
				field.revision += 1
		&"beam":
			if int(o["ticks"]) <= 0:
				board_objects.erase(o)
				var v: Unit = o["unit"]
				if v.is_alive():
					_apply_damage(o["owner"], v, Rules.roll_dice(rng, String(o["dice"])), {"sprout": true}, Ability.DamageType.MAGICAL)
		&"taproot":
			var v: Unit = o["unit"]
			if not v.is_alive():
				board_objects.erase(o)
			elif int(o["ticks"]) <= 0:
				_yank(o)
		&"sap":
			if int(o["ticks"]) <= 0:
				_sap_burst(o)

## Taproot: out of its circle (or out of time), back to the mark with a hit.
func _taproot_check(unit: Unit) -> bool:
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] == &"taproot" and o["unit"] == unit and Grid.distance(unit.cell, o["mark"]) > Tuning.TAPROOT_REACH:
			_yank(o)
			return true
	return false

func _yank(o: Dictionary) -> void:
	board_objects.erase(o)
	var v: Unit = o["unit"]
	var mark: Vector2i = o["mark"]
	var spot := mark if (_free_tile(mark) or unit_at(mark) == v) else Vector2i(-999, -999)
	if spot.x == -999:
		for c: Vector2i in _around(mark):
			if _free_tile(c):
				spot = c
				break
	if spot.x != -999 and spot != v.cell:
		_dart(v, spot)
	log_message.emit("%s is yanked back by the taproot" % v.unit_name)
	_apply_damage(o["owner"], v, Rules.roll_dice(rng, String(o["dice"])), {}, Ability.DamageType.MAGICAL)

## Sap bursts: every unit within 1, allies too; enemies hit have their walks cut. -> whether it hit an enemy.
func _sap_burst(o: Dictionary) -> bool:
	board_objects.erase(o)
	field.revision += 1
	var owner: Unit = o["owner"]
	var rows: Array = []
	var enemy := false
	for u: Unit in units.duplicate():
		if u.is_alive() and Grid.distance(u.cell, o["cell"]) <= 1:
			rows.append(_apply_damage(owner, u, Rules.roll_dice(rng, String(o["dice"])), {}, Ability.DamageType.MAGICAL))
			if u.side != owner.side:
				enemy = true
				u.item_state[&"walk_cut"] = true
	if not rows.is_empty():
		ground_hurt.emit(rows)
	log_message.emit("The sap bursts")
	return enemy

## The Thornweaver steps on its own Sap: it bursts now, the cooldown resets, and a hit enemy gives 1d4 HP back.
func _step_on_sap(unit: Unit) -> void:
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] == &"sap" and o["owner"] == unit and o["cell"] == unit.cell:
			var enemy := _sap_burst(o)
			unit.cooldowns.erase(Unit.root_of(o["ability"]))
			if enemy:
				_heal_hp(unit, Rules.roll_dice(rng, Tuning.SAP_HEAL_DICE))
			return

## Reaching Vine: a line of 4; if it crosses your Sap you charge to it dragging the enemies on it, else you reel to the farthest one hit.
func _reaching_vine(user: Unit, ability: Ability, cell: Vector2i, tier: int) -> void:
	var line := _line_tiles(user.cell, cell, Tuning.VINE_TILES)
	var d := _axis_dir(user.cell, cell)
	var hit: Array = []
	var sap := Vector2i(-999, -999)
	for c: Vector2i in line:
		var u := unit_at(c)
		if u != null and u.side != user.side and u.is_alive():
			hit.append(u)
		if sap.x == -999 and board_objects.any(func(o: Dictionary) -> bool: return o["kind"] == &"sap" and o["owner"] == user and o["cell"] == c):
			sap = c
	if not hit.is_empty():
		_resolve(user, ability, hit, cell, "", {}, tier)
	for u: Unit in hit:
		if u.is_alive():
			u.item_state[&"walk_cut"] = true
	if sap.x != -999:   # charge to the Sap, dragging the enemies on the line ahead of you
		var dragged := hit.filter(func(u: Unit) -> bool: return u.is_alive() and Grid.distance(u.cell, user.cell) <= Grid.distance(sap, user.cell))
		dragged.sort_custom(func(a: Unit, b: Unit) -> bool: return Grid.distance(a.cell, user.cell) > Grid.distance(b.cell, user.cell))
		var n := Grid.distance(sap, user.cell)
		for u: Unit in dragged:
			_slide(u, d, n, user)
		var land := sap
		while land != user.cell and not _free_tile(land):
			land -= d
		if land != user.cell:
			_dart(user, land)
		log_message.emit("%s charges along the vine" % user.unit_name)
	elif not hit.is_empty():   # Vine Reel: to the farthest enemy hit
		var far: Unit = hit[-1]
		if far.is_alive() and _free_tile(far.cell - d) and far.cell - d != user.cell:
			_dart(user, far.cell - d)
			log_message.emit("%s is reeled in" % user.unit_name)

## Overgrowth: your brambles spread `n` tiles in every direction, onto open tiles.
func _overgrow(user: Unit, n: int) -> void:
	for _i in n:
		var own := own_brambles(user)
		var ticks := 0
		for c: Vector2i in own:
			ticks = maxi(ticks, int(field.tiles[c]["ticks"]))
		var grow: Array = []
		for c: Vector2i in own:
			for e: Vector2i in _around(c):
				if grid.has_tile(e) and not grid.walls.has(e) and field.surface_at(e) == &"" and not grow.has(e):
					grow.append(e)
		for c: Vector2i in grow:
			field.tiles[c] = {"id": &"brambles", "ticks": ticks}
			(channels[user] as Array).append(c)
	field.revision += 1
	_ground_changed()
	log_message.emit("%s's brambles spread" % user.unit_name)

## Mirror Thorn: Hedge Line or Bramble Patch lands again from the mirrored ally's tile, for 1 AP more.
func _mirror_channel(user: Unit, ability: Ability, cell: Vector2i) -> void:
	var ally: Variant = user.item_state.get(&"mirror")
	if not (ability.get("skill_id") in [&"hedge_line", &"bramble_patch"]) or not (ally is Unit) or not (ally as Unit).is_alive() or user.ap < Tuning.MIRROR_AP:
		return
	user.item_state.erase(&"mirror")
	user.ap -= Tuning.MIRROR_AP
	var echo: Vector2i = (ally as Unit).cell + Grid.offset(cell, user.cell)
	var ticks := _channel_ticks_left(user)
	var from := user.cell
	user.cell = (ally as Unit).cell   # the shape is read from the ally's tile
	var cells := _channel_cells(user, ability, echo)
	user.cell = from
	for c: Vector2i in cells:
		if grid.has_tile(c) and not grid.walls.has(c):
			field.tiles[c] = {"id": ability.get("ground"), "ticks": ticks}
			(channels[user] as Array).append(c)
	field.revision += 1
	_ground_changed()
	log_message.emit("The thorns mirror from %s" % (ally as Unit).unit_name)

## Mirror Thorn on Thorn Burst: the burst again round the mirrored tile, at half.
func _mirror_burst(user: Unit, ability: Ability, cell: Vector2i) -> void:
	var ally: Variant = user.item_state.get(&"mirror")
	if ability.get("skill_id") != &"thorn_burst" or not (ally is Unit) or not (ally as Unit).is_alive() or user.ap < Tuning.MIRROR_AP or state == State.ENDED:
		return
	user.item_state.erase(&"mirror")
	user.ap -= Tuning.MIRROR_AP
	var echo: Vector2i = (ally as Unit).cell + Grid.offset(cell, user.cell)
	var hit: Array = units.filter(func(u: Unit) -> bool: return u.is_alive() and u != user and Grid.distance(u.cell, echo) <= 1)
	if hit.is_empty():
		return
	var scales := {}
	for u: Unit in hit:
		scales[u] = 0.5
	_resolve(user, ability, hit, echo, "echo", scales, skill_tier(ability))

func _unlink(user: Unit) -> void:
	var was: Variant = user.item_state.get(&"kindred_to")
	if was is Unit:
		(was as Unit).item_state.erase(&"kindred_by")
	user.item_state.erase(&"kindred_to")

## Its turn starts: its links, Mirror Thorn and Parasite Seed run out; a linked ally heals, or the link breaks past 4.
func _verdant_turn(unit: Unit) -> void:
	_unlink(unit)   # Kindred Link lasts until the linker's next turn
	unit.item_state.erase(&"mirror")
	var p: Variant = unit.item_state.get(&"parasite")
	if p is Dictionary:
		p["left"] = int(p["left"]) - 1
		if int(p["left"]) <= 0:
			unit.item_state.erase(&"parasite")
	var by: Variant = unit.item_state.get(&"kindred_by")
	if by is Unit:
		if (by as Unit).is_alive() and Grid.distance((by as Unit).cell, unit.cell) <= Tuning.KINDRED_REACH:
			var g := _heal_hp(unit, Rules.roll_dice(rng, Tuning.KINDRED_DICE))
			if g > 0:
				log_message.emit("%s draws %d through the link" % [unit.unit_name, g])
		else:
			_unlink(by)
			log_message.emit("The link to %s breaks" % unit.unit_name)

## Its turn ends: Leashes on it snap, Bramble Bloom stings it, a cut walk heals.
func _verdant_turn_end(unit: Unit) -> void:
	unit.item_state.erase(&"walk_cut")
	var leashes: Array = board_objects.filter(func(o: Dictionary) -> bool: return o["kind"] == &"leash" and o["unit"] == unit)
	if not leashes.is_empty():
		for o: Dictionary in leashes:
			board_objects.erase(o)
		var held := leashes.filter(func(o: Dictionary) -> bool: return (o["owner"] as Unit).is_alive() and Grid.distance((o["owner"] as Unit).cell, unit.cell) <= int(o["reach"]))
		if not held.is_empty() and unit.is_alive():
			var owner: Unit = held[0]["owner"]
			var stacks := unit.fracture_stacks
			var id: StringName = &"snared_3" if held.size() >= 2 else (&"snared_3" if stacks >= 5 else (&"snared_2" if stacks >= 3 else (&"snared_1" if stacks >= 1 else &"")))
			unit.fracture_stacks = 0
			if id != &"" and _land_status(owner, unit, id, Tuning.PAYOFF_STATUS_TURNS):
				log_message.emit("The leash snaps: %s is %s" % [unit.unit_name, Tuning.status_name(unit.status_in(&"snared"))])
	for c: Vector2i in flowers.keys():
		if field.surface_at(c) != &"brambles":
			flowers.erase(c)
	if flowers.has(unit.cell) and unit.is_alive():
		var f: Dictionary = flowers[unit.cell]
		_apply_damage(f["owner"], unit, Rules.roll_dice(rng, String(f["dice"])), {}, Ability.DamageType.MAGICAL)
		log_message.emit("The bramble bloom stings %s" % unit.unit_name)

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
	if s.verdant == &"seed_spit" and not victims.is_empty():   # Mor's Seed Spit: a Seed beside the target
		var t: Unit = victims[0]
		var spot := Vector2i(-999, -999)
		for c: Vector2i in _around(t.cell):
			if _free_tile(c) and (spot.x == -999 or Grid.distance(c, user.cell) < Grid.distance(spot, user.cell)):
				spot = c
		if spot.x != -999:
			_add_seed(user, spot, Tuning.SEED_TICKS)
	if s.verdant == &"kindred" and not victims.is_empty():   # Kindred Link
		var ally: Unit = victims[0]
		_unlink(user)
		user.item_state[&"kindred_to"] = ally
		ally.item_state[&"kindred_by"] = user
		user.add_defense_buff(true, Tuning.KINDRED_ARMOR, 2)
		log_message.emit("%s is linked to %s" % [ally.unit_name, user.unit_name])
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
	var d := Grid.offset(to, v.cell)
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

## A Pyromancer hit: Scorched, Pillar Strike's centre, Cinder Snap on fire, and Burn stacks (5 make it Combustible).
func _fire_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if ability.get("fire") != true or amount <= 0:
		return amount
	var steps := 0
	if ability.get("pyro") == &"pillar" and v.cell == _aim_cell:
		steps += 1   # Pillar Strike: the centre
	if ability.get("pyro") == &"snap" and v.standing_on == &"fire":
		steps += 1   # Ivo's Cinder Snap
	for _s in steps:
		amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
	if v.has_status(Tuning.STATUS_COMBUSTIBLE):
		_combust_queue.append([user, v])   # it explodes once this hit is done
	else:
		var more := int(ability.get("burn_stack") if ability.get("burn_stack") != null else 0)
		if more > 0 or v.status_in(&"burning") != &"":
			var stacks := mini(int(v.item_state.get(&"burn_stacks", 0)) + maxi(more, 1), Tuning.BURN_STACK_MAX)
			v.item_state[&"burn_stacks"] = stacks
			if stacks >= Tuning.BURN_STACK_MAX:
				v.add_status(Tuning.STATUS_COMBUSTIBLE, Tuning.COMBUSTIBLE_TURNS)
				v.item_state[&"combust_age"] = 0
				log_message.emit("%s is Combustible" % v.unit_name)
	return _fire_taken(v, amount)

var _combust_queue: Array = []

## Pyromancer kinds that aren't a shape: they hit as their roll says, the kind only changes how. Cinder Snap's `snap` (a die
## step up on fire) was read as a shape with no tiles, so it found no target, on the bench and in a fight (2026-11-20).
const PYRO_NOT_SHAPES: Array[StringName] = [&"rays", &"necro", &"slide", &"shield", &"snap"]

## The victims of a Pyromancer shape, or null.
func _fire_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	var kind: Variant = ability.get("pyro")
	if kind == null or kind == &"" or PYRO_NOT_SHAPES.has(kind):
		return null
	match kind:
		&"pursuit":
			return _pursuit_units(user, cell)
		&"cook":
			return _cook_units(user)
	var cells := pyro_cells(user, ability, cell)
	var hit: Array = []
	for u: Unit in units:
		if u != user and u.is_alive() and cells.has(u.cell):
			hit.append(u)
	return hit

## Ember Pursuit: the target, then each other Burning enemy within 3 of it if it burns.
func _pursuit_units(user: Unit, cell: Vector2i) -> Array:
	var t := unit_at(cell)
	if t == null or t == user:
		return []
	var out: Array = [t]
	if t.status_in(&"burning") != &"":
		for u: Unit in units:
			if u != t and u.is_alive() and u.side != user.side and u.status_in(&"burning") != &"" and Grid.distance(u.cell, t.cell) <= Tuning.PURSUIT_REACH:
				out.append(u)
	return out

## Cook Off: every Burning enemy within 4 of you.
func _cook_units(user: Unit) -> Array:
	return units.filter(func(u: Unit) -> bool: return u.is_alive() and u.side != user.side and u.status_in(&"burning") != &"" and Grid.distance(u.cell, user.cell) <= Tuning.COOK_REACH)

## The tiles a Pyromancer shape covers aimed at `cell`: the aim preview, the hit and the flames all read it. [] for none.
## Ember Pursuit and Cook Off: the tiles of the units they take.
func pyro_cells(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	var cells: Array = []
	match ability.get("pyro"):
		&"burst":   # Flame Burst: the fed tile and the 4 beside it
			var f := _feed_origin(user, cell)
			if f.x != -999:
				cells = [f] + _around(f)
		&"pursuit":
			cells = _pursuit_units(user, cell).map(func(u: Unit) -> Vector2i: return u.cell)
		&"lance":   # Pyre Lance: 5 tiles in a line, starting 2 from the fed tile
			var f := _feed_origin(user, cell)
			var d := _axis_dir(f, cell)
			if f.x != -999 and d != Vector2i.ZERO:
				for k in range(2, 7):
					cells.append(f + d * k)
		&"pillar":
			cells = _plus_cells(cell)
		&"hellring":
			cells = _ring(cell, 2)
		&"breath":   # rows 3 to 5 ahead, 3, 5 and 7 wide
			var d := _axis_dir(user.cell, cell)
			if d != Vector2i.ZERO:
				var p := Vector2i(d.y, d.x)
				for r in [3, 4, 5]:
					for l in range(-(r - 2), r - 1):
						cells.append(user.cell + d * r + p * l)
		&"cook":
			cells = _cook_units(user).map(func(u: Unit) -> Vector2i: return u.cell)
	return cells.filter(func(c: Vector2i) -> bool: return grid.has_tile(c))

var _fire_ability: Ability = null   # the Pyromancer skill whose hit set off a Combustible: its blast shows in that skill's fire

## After a Pyromancer skill: Combustible units hit by it explode.
func _after_fire(user: Unit, ability: Ability, victims: Array) -> void:
	_fire_ability = ability
	var queue := _combust_queue.duplicate()
	_combust_queue.clear()
	for row: Array in queue:
		_combust(row[0], row[1])

## Combustible explodes: fire on every unit within its radius (1, growing to 3 with its turns), allies too; its Burn stacks are spent.
func _combust(user: Unit, v: Unit) -> void:
	if not v.has_status(Tuning.STATUS_COMBUSTIBLE):
		return
	var r := clampi(1 + int(v.item_state.get(&"combust_age", 0)), 1, 3)
	v.statuses.erase(Tuning.STATUS_COMBUSTIBLE)
	v.item_state.erase(&"burn_stacks")
	v.item_state.erase(&"combust_age")
	log_message.emit("%s explodes" % v.unit_name)
	var blast: Array = grid.heights.keys().filter(func(c: Vector2i) -> bool: return Grid.distance(c, v.cell) <= r)
	fire_burst.emit(blast, _fire_ability, &"blast")
	var rows: Array = []
	for u: Unit in units.duplicate():
		if u != v and u.is_alive() and Grid.distance(u.cell, v.cell) <= r:
			var dmg := _fire_taken(u, Rules.roll_dice(rng, Tuning.COMBUST_DICE))
			if dmg > 0:
				rows.append(_apply_damage(user, u, dmg, {}, Ability.DamageType.MAGICAL))
	if not rows.is_empty():
		ground_hurt.emit(rows)

## Rules.feed_origin: the tile of `user`'s fire within reach of it nearest `aim`, or (-999, -999).
func _feed_origin(user: Unit, aim: Vector2i) -> Vector2i:
	var best := Vector2i(-999, -999)
	if not channels.has(user):
		return best
	for c: Vector2i in channels[user]:
		if field.surface_at(c) == &"fire" and Grid.distance(c, user.cell) <= Tuning.FEED_REACH and (best.x == -999 or Grid.distance(c, aim) < Grid.distance(best, aim)):
			best = c
	return best

## Feed: the fed tile goes out; the last one ends the channel.
func _eat_fire(user: Unit, c: Vector2i) -> void:
	field.tiles.erase(c)
	if channels.has(user):
		channels[user] = (channels[user] as Array).filter(func(x: Vector2i) -> bool: return x != c)
		if not (channels[user] as Array).any(func(x: Vector2i) -> bool: return field.tiles.has(x)):
			_end_channel(user, "eats its last fire")
	field.revision += 1
	_ground_changed()

## Scorching Rays, Necrofire, Fire Slide, Ember Shield.
func _use_pyro(user: Unit, ability: Ability, cell: Vector2i, tier: int) -> bool:
	var s := ability as SkillDef
	var rays: Array = []
	match s.pyro:
		&"rays":
			if not Rules.legal_aim(user, ability, user.cell, cell):
				log_message.emit("Out of range")
				return false
			rays = aim_path.duplicate() if aim_path.size() == Tuning.RAY_COUNT else [cell, cell, cell]
			for c: Vector2i in rays:
				if Grid.distance(c, rays[0]) > Tuning.RAY_SPREAD:
					log_message.emit("Each ray lands within %d of the first" % Tuning.RAY_SPREAD)
					return false
		&"necro":
			var t := unit_at(cell)
			if not Rules.legal_aim(user, ability, user.cell, cell) or t == null or t.status_in(&"burning") == &"":
				log_message.emit("Aim at a Burning unit in range")
				return false
		&"slide":
			var d := _axis_dir(user.cell, cell)
			var n := Grid.distance(user.cell, cell)
			var ok := d != Vector2i.ZERO and (cell.x == user.cell.x or cell.y == user.cell.y) and n <= ability.range_tiles and _free_tile(cell)
			for k in range(1, n + 1):
				ok = ok and own_fire(user).has(user.cell + d * k) and field.surface_at(user.cell + d * k) == &"fire"
			if not ok:
				log_message.emit("Slide along a straight line of your fire to a free tile")
				return false
		&"shield":
			pass
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name] if tier <= 1 else "%s uses %s (Tier %d)" % [user.unit_name, ability.display_name, tier])
	match s.pyro:
		&"rays":
			for i in rays.size():
				var u := unit_at(rays[i])
				if u != null and u.is_alive() and state != State.ENDED:
					_resolve(user, ability, [u], rays[i], "" if i == 0 else "echo", {}, tier)
				_after_fire(user, ability, [])
		&"necro":
			var t := unit_at(cell)
			action_executed.emit(user, ability, cell, [], "")   # the cast plays: its fire flares on the target
			var up: StringName = {&"burning_1": &"burning_2", &"burning_2": &"engulfed_3"}.get(t.status_in(&"burning"), &"")
			if up != &"":
				t.statuses.erase(t.status_in(&"burning"))
				_land_status(user, t, up, s.pyro_n)
				log_message.emit("%s's fire burns hotter" % t.unit_name)
		&"slide":
			var path: Array = [user.cell]
			for k in range(1, Grid.distance(user.cell, cell) + 1):
				path.append(user.cell + _axis_dir(user.cell, cell) * k)
			duel_trail = {"origin": user.cell, "cells": path}   # CombatDirector: fire along the slide
			_dart(user, cell)
			action_executed.emit(user, ability, cell, [], "")
			duel_trail = {}
		&"shield":
			action_executed.emit(user, ability, user.cell, [], "")   # the cast plays: fire wreathes the caster
			var n := mini(own_fire(user).filter(func(c: Vector2i) -> bool: return field.surface_at(c) == &"fire").size(), s.pyro_n)
			if n > 0:
				user.add_defense_buff(false, n, 2)
				log_message.emit("%s gains +%d Barrier" % [user.unit_name, n])
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

## Smoulder Escape: a melee attack aimed at `v` from beside it: `v` jumps to its nearest free fire tile in reach, and it misses.
func _smoulder(attacker: Unit, v: Unit, cell: Vector2i) -> bool:
	if attacker == null or v.reacted or v.is_down() or cell != v.cell or Grid.distance(attacker.cell, v.cell) != 1:
		return false
	for a: Ability in v.abilities:
		if a.get("retaliates") != &"smoulder" or not v.is_available(a) or v.on_cooldown(a):
			continue
		var t := skill_tier(a)
		var reach := int((a as SkillDef).at_tier(t).range_tiles) if a is SkillDef else 4
		if not v.can_pay_energy(a, t) or v.ap < Tuning.REACTION_AP + v.ap_cost_of(a, t):
			continue
		var spot := Vector2i(-999, -999)
		for c: Vector2i in own_fire(v):
			if field.surface_at(c) == &"fire" and _free_tile(c) and Grid.distance(c, v.cell) <= reach and (spot.x == -999 or Grid.distance(c, v.cell) < Grid.distance(spot, v.cell)):
				spot = c
		if spot.x == -999:
			continue
		v.ap -= Tuning.REACTION_AP
		v.reacted = true
		v.spend(a, t)
		var from := v.cell
		_dart(v, spot)
		fire_burst.emit([from, spot], a, &"trail")   # fire where it leaves and where it lands
		log_message.emit("%s smoulders away" % v.unit_name)
		return true
	return false

## Burning, Spreading, at the unit's turn start.
func _burn_turn(unit: Unit) -> void:
	if unit.has_status(Tuning.STATUS_COMBUSTIBLE):
		unit.item_state[&"combust_age"] = int(unit.item_state.get(&"combust_age", 0)) + 1   # its blast grows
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

## The victims of a Firebrand shape at `cell`: the enemies on it. Null when `ability` has none.
func _radiant_shape(user: Unit, ability: Ability, cell: Vector2i) -> Variant:
	if not ability is SkillDef or (ability as SkillDef).duel == &"":
		return null
	var sh := duel_shape(user, ability as SkillDef, cell)
	if sh.is_empty():
		return []
	return _enemies_on(user, sh["cells"])

## Lighthouse's 5 tiles from `user` along `dir`, up to a wall.
func _beam_cells(user: Unit, dir: Vector2i) -> Array:
	var out: Array = []
	for k in range(1, 6):
		var c := user.cell + dir * k
		if not grid.has_tile(c) or grid.walls.has(c):
			break
		out.append(c)
	return out

## A Sweet Spot hit: two die steps up for a unit standing on one of the spell's Sweet Spots.
func _radiant_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if amount <= 0 or ability.get("sweet") != true or not _sweet_now.has(v.cell):
		return amount
	for _s in Tuning.SWEET_STEPS:
		amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
	return amount

# --- Firebrand, the duelist mage (docs/decisions/combat/2026-11-15-firebrand-rework.md) ----------

var _sweet_now: Array = []   # the Sweet Spots of the spell resolving now
var fire_sweet: Array = []   # the Sweet Spots of the Firebrand Strike landing now, for CombatDirector (visual only)
var duel_trail: Dictionary = {}   # Pyre Rush resolving now: {origin, cells} of its dash, for the fire trail

func _enemies_on(user: Unit, cells: Array) -> Array:
	var out: Array = []
	for u: Unit in units:
		if u.is_alive() and u.side != user.side and not u.has_status(Tuning.STATUS_BURROWED) and cells.has(u.cell):
			out.append(u)
	return out

## Puts `user`'s orb of the conjuring skill `s` (Conjure Aura Orb, Conjure Nova Orb) on `cell`, in place of the one it had.
## The combat preview's bench lays orbs with it too.
func place_orb(user: Unit, s: SkillDef, cell: Vector2i) -> Dictionary:
	board_objects = board_objects.filter(func(o: Dictionary) -> bool: return not (o["kind"] == s.duel and o["owner"] == user))   # one of each
	var o := {"kind": s.duel, "owner": user, "ability": s, "cell": cell, "hp": s.duel_n if s.duel == &"nova_orb" else Tuning.ORB_HP,
			"decay": Tuning.PULSE_TICKS, "pulse": Tuning.PULSE_TICKS, "dice": s.duel_dice, "mode": &"", "flick": 0}
	board_objects.append(o)
	field.revision += 1
	return o

## `user`'s orbs of `kind` (&"aura_orb", &"nova_orb"), or both for &"".
func orbs_of(user: Unit, kind: StringName = &"") -> Array:
	return board_objects.filter(func(o: Dictionary) -> bool: return (o["kind"] == kind if kind != &"" else o["kind"] in [&"aura_orb", &"nova_orb"]) and o["owner"] == user)

func _orb_at(user: Unit, cell: Vector2i, kind: StringName = &"") -> Dictionary:
	for o: Dictionary in orbs_of(user, kind):
		if o["cell"] == cell:
			return o
	return {}

## What a Firebrand skill may aim at (Rules.duel_aim): -1 never, 1 always, 0 the usual range and sight decide.
## Orb skills aim only at your orb, conjures and leaps only at a free tile, Twin Orbs near your Nova Orb, not you.
func duel_aim(user: Unit, ability: Ability, aim: Vector2i) -> int:
	var s := ability as SkillDef
	if s == null:
		return 0
	match s.duel:
		&"aura_orb", &"nova_orb", &"hop":
			return 0 if _free_tile(aim) else -1
		&"throw", &"recall", &"step", &"decoy":
			return 0 if not _orb_at(user, aim).is_empty() else -1
		&"closing", &"flicker":
			return 0 if not _orb_at(user, aim, &"aura_orb").is_empty() else -1
		&"wheel_nova":
			var nv := _orb_at(user, aim, &"nova_orb")
			return 0 if not nv.is_empty() and not nv.get("twin", false) else -1
		&"twin":   # within duel_n of your Nova Orb, wherever you stand
			var nova := orbs_of(user, &"nova_orb").filter(func(o: Dictionary) -> bool: return not o.get("twin", false))
			return 1 if not nova.is_empty() and Grid.distance(nova[0]["cell"], aim) <= s.duel_n and _free_tile(aim) else -1
		&"rush":
			if not _free_tile(aim) or duel_shape(user, s, aim).is_empty():
				return -1
			for c: Vector2i in duel_shape(user, s, aim)["cells"]:
				if field.surface_at(c) == &"stone":
					return -1
			return 1
		&"cauterize":
			return 0 if unit_at(aim) != null and unit_at(aim).side != user.side else -1
		&"crossfire":
			return 0 if not orbs_of(user).is_empty() and aim != user.cell else -1
	return -1 if aim == user.cell else 0   # a spell aimed ahead: any tile in range but your own

## A Firebrand spell's ticks until each tile is hit, aimed at `cell`: [{cell, text}] for Stage3D.set_cast_labels. Empty for
## a spell that lands at once, so the ones that land later (Strikes, tick sprays) read apart while aiming.
func aim_marks(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	var out: Array = []
	if ability is SkillDef and TICK_KINDS.has((ability as SkillDef).tremor_kind) and (ability as SkillDef).tremor_kind != &"waterspout":
		# A tick sequence (Tsunami, Wave Collision, Whirlpool, Tremor's): the tick each tile is hit at, so the aim shows its
		# order and the way it moves, not only its tiles. Waterspout's tiles are picked at the cast: no numbers.
		var at := {}
		for st: Dictionary in _tremor_stages(user, ability as SkillDef, cell):
			for c: Vector2i in st["cells"]:
				if grid.has_tile(c) and (not at.has(c) or int(st["at"]) < int(at[c])):
					at[c] = int(st["at"])
		for c: Vector2i in at.keys():
			out.append({"cell": c, "text": str(at[c])})
		return out
	if not ability is SkillDef or (ability as SkillDef).duel == &"":
		return out
	var sh := duel_shape(user, ability as SkillDef, cell)
	if sh.is_empty():
		return out
	var first := {}
	for st: Dictionary in sh["strikes"]:
		for c: Vector2i in st["cells"]:
			if grid.has_tile(c) and (not first.has(c) or int(st["at"]) < int(first[c])):
				first[c] = int(st["at"])
	for c: Vector2i in first.keys():
		out.append({"cell": c, "text": str(first[c])})
	return out

## Orb Throw's second click: the free tiles within reach of the orb on `orb_cell`.
func throw_landings(orb_cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in grid.heights.keys():
		if c != orb_cell and Grid.distance(c, orb_cell) <= Tuning.ORB_THROW_REACH and _free_tile(c):
			out.append(c)
	return out

## Where a Sweet Spot spell starts: your Nova Orb (or its twin) when the aim is nearer it than you, else you.
func duel_origin(user: Unit, s: SkillDef, cell: Vector2i) -> Vector2i:
	var origin := user.cell
	if s.sweet:
		for o: Dictionary in orbs_of(user, &"nova_orb"):
			if Grid.distance(cell, o["cell"]) < Grid.distance(cell, origin):
				origin = o["cell"]
	return origin

## A Firebrand spell's shape aimed at `cell`: {cells, sweet, strikes: [{at, cells, sweet}]}, or {} when it has none or can't be cast.
func duel_shape(user: Unit, s: SkillDef, cell: Vector2i) -> Dictionary:
	var o := duel_origin(user, s, cell)
	var d := _axis_dir(o, cell)
	if d == Vector2i.ZERO:
		d = user.facing if user.facing != Vector2i.ZERO else Vector2i(1, 0)
	var p := Vector2i(-d.y, d.x)   # to the right of ahead
	var cells: Array = []
	var sweet: Array = []
	var strikes: Array = []
	match s.duel:
		&"pincer":
			for k in range(1, 4):
				cells.append_array([o + d * k + p * k, o + d * k - p * k])
			sweet = [o + d * 3 + p * 3, o + d * 3 - p * 3]
		&"sweep":
			for l in range(-1, 2):
				cells.append(o + d + p * l)
			for l in range(-2, 3):
				cells.append(o + d * 2 + p * l)
				sweet.append(o + d * 2 + p * l)
		&"corner":
			var side := _aim_dir if absi(_aim_dir.x) + absi(_aim_dir.y) == 1 and _aim_dir != d and _aim_dir != -d else p
			var c := o + d * 2
			cells = [o + d, c, c + side, c + side * 2]
			sweet = [c]
		&"ring":   # a square outline 2 out, diagonals counted: 16 tiles (the owner, 2026-11-15: not the Crescent's diamond)
			for x in range(-2, 3):
				for y in range(-2, 3):
					if maxi(absi(x), absi(y)) == 2:
						cells.append(o + Vector2i(x, y))
			sweet = cells.duplicate()
		&"crescent":
			sweet = [o + d * 2, o + d + p, o + d - p]
			cells = sweet + [o + p * 2, o - p * 2]
		&"wheel":   # a 3-tile spoke, 45 degrees a Strike, clockwise
			for k in 4:
				var e: Vector2i = [d, d + p, p, p - d][k]
				var spoke: Array = [o + e, o + e * 2, o + e * 3]
				strikes.append({"at": k + 1, "cells": spoke, "sweet": [o + e * 3]})
		&"boomerang":   # a hairpin: straight out 3, then back on the line to the right; the far end is the Sweet Spot
			strikes.append({"at": 1, "cells": [o + d, o + d * 2, o + d * 3], "sweet": [o + d * 3]})
			strikes.append({"at": 2, "cells": [o + d * 3 + p, o + d * 2 + p, o + d + p], "sweet": [o + d * 3 + p]})
		&"spiral":
			var path: Array = [o + d, o + d + p, o + d * 2 + p, o + d * 3]
			for k in 4:
				strikes.append({"at": k + 1, "cells": [path[k]], "sweet": [path[3]] if k == 3 else []})
		&"roast":   # the oven: a 3x3 block centred 3 ahead, its middle the Sweet Spot
			var hit: Array = []
			for r in range(2, 5):
				for l in range(-1, 2):
					hit.append(o + d * r + p * l)
			strikes.append({"at": Tuning.ROAST_TICKS, "cells": hit, "sweet": [o + d * 3]})
		&"fanning":   # the fork: three 3-tile prongs from 2 ahead, straight and both diagonals; the tips are Sweet Spots
			var base := o + d * 2
			var hit: Array = [base]
			for e: Vector2i in [d, d + p, d - p]:
				hit.append_array([base + e, base + e * 2])
			strikes.append({"at": Tuning.SPRAY_TICKS, "cells": hit, "sweet": [base + d * 2, base + (d + p) * 2, base + (d - p) * 2]})
		&"crossfire":   # a line ahead of you, and one from your orb across it: either orb, the one nearer the aim
			var mine_orbs := orbs_of(user)
			if mine_orbs.is_empty():
				return {}
			mine_orbs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Grid.distance(a["cell"], cell) < Grid.distance(b["cell"], cell))
			var dd := _axis_dir(user.cell, cell) if cell != user.cell else d
			var mine: Array = []
			for k in range(1, 5):
				mine.append(user.cell + dd * k)
			var oc: Vector2i = mine_orbs[0]["cell"]
			var q := Vector2i(-dd.y, dd.x)
			var off := Grid.offset(user.cell, oc).x * q.x + Grid.offset(user.cell, oc).y * q.y
			if off < 0:
				q = -q
			var theirs: Array = []
			for k in range(1, 5):
				theirs.append(oc + q * k)
			var cross: Array = mine.filter(func(c: Vector2i) -> bool: return theirs.has(c))
			strikes.append({"at": Tuning.SPRAY_TICKS, "cells": mine + theirs, "sweet": cross})
		&"throw":   # the blast within 1 of where the orb lands: the second click (the aim's direction) picks it
			if _orb_at(user, cell).is_empty() or _aim_dir == Vector2i.ZERO:
				return {}
			var land := cell + _aim_dir
			for c: Vector2i in _square(land, 1):
				if Grid.distance(c, land) <= 1:
					cells.append(c)
		&"recall":   # the orb's line back to you
			if _orb_at(user, cell).is_empty():
				return {}
			cells = SpellGeo.line(cell, user.cell).filter(func(c: Vector2i) -> bool: return c != cell and c != user.cell)
		&"closing":   # the Nova ring closing on your Aura Orb: radius 3, 2, then 1, a Pulse apart
			if _orb_at(user, cell, &"aura_orb").is_empty():
				return {}
			for i in 3:
				strikes.append({"at": 1 + Tuning.PULSE_TICKS * i, "cells": _ring(cell, 3 - i), "sweet": []})
		&"flicker":   # the Aura as lines: 2 each way, across and along
			if _orb_at(user, cell, &"aura_orb").is_empty():
				return {}
			for e: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				cells.append_array([cell + e, cell + e * 2])
		&"wheel_nova":   # the half-ring 2 round your Nova Orb, as its first Pulse
			if _orb_at(user, cell, &"nova_orb").is_empty():
				return {}
			for k in 5:
				cells.append(cell + WHEEL_RING[k])
		&"rush":
			var n := Grid.distance(user.cell, cell)
			if d == Vector2i.ZERO or (cell.x != user.cell.x and cell.y != user.cell.y) or n > s.duel_n:
				return {}
			for k in range(1, n):
				cells.append(user.cell + d * k)
		_:
			return {}
	for st: Dictionary in strikes:
		cells.append_array(st["cells"])
	cells = cells.filter(func(c: Vector2i) -> bool: return grid.has_tile(c) and not grid.walls.has(c))
	return {"origin": o, "cells": cells, "sweet": sweet, "strikes": strikes}

## The Firebrand's uses (SkillDef.duel). Each checks, pays and logs itself.
func _use_firebrand(user: Unit, ability: Ability, cell: Vector2i, dir: Vector2i, tier: int) -> bool:
	var s := ability as SkillDef
	var orb := _orb_at(user, cell)
	match s.duel:
		&"aura_orb", &"nova_orb":
			if not Rules.legal_aim(user, ability, user.cell, cell) or not _free_tile(cell):
				log_message.emit("Aim at a free tile within %d" % ability.range_tiles)
				return false
		&"throw":
			var landing := cell + dir
			if orb.is_empty() or Grid.distance(cell, landing) > Tuning.ORB_THROW_REACH or landing == cell or not _free_tile(landing):
				log_message.emit("Click your orb, then a free tile within %d of it" % Tuning.ORB_THROW_REACH)
				return false
		&"recall", &"step", &"decoy":
			if orb.is_empty():
				log_message.emit("Aim at your orb")
				return false
			if s.duel == &"step" and Grid.distance(user.cell, cell) > ability.range_tiles:
				log_message.emit("Your orb is out of reach")
				return false
		&"twin":
			var nova := orbs_of(user, &"nova_orb").filter(func(o: Dictionary) -> bool: return not o.get("twin", false))
			if nova.is_empty() or Grid.distance(nova[0]["cell"], cell) > s.duel_n or not _free_tile(cell):
				log_message.emit("A free tile within %d of your Nova Orb" % s.duel_n)
				return false
		&"closing", &"flicker":
			if _orb_at(user, cell, &"aura_orb").is_empty():
				log_message.emit("Aim at your Aura Orb")
				return false
		&"wheel_nova":
			var nv := _orb_at(user, cell, &"nova_orb")
			if nv.is_empty() or nv.get("twin", false):
				log_message.emit("Aim at your Nova Orb")
				return false
		&"hop":
			if not Rules.legal_aim(user, ability, user.cell, cell) or not _free_tile(cell):
				log_message.emit("Leap to a free tile within %d" % ability.range_tiles)
				return false
		&"cauterize":
			if not Rules.legal_aim(user, ability, user.cell, cell) or unit_at(cell) == null or unit_at(cell).side == user.side:
				log_message.emit("Aim at an enemy in range")
				return false
		&"rush":
			if duel_shape(user, s, cell).is_empty() or not _free_tile(cell):
				log_message.emit("Dash up to %d tiles in a straight line to a free tile" % s.duel_n)
				return false
			for c: Vector2i in duel_shape(user, s, cell)["cells"]:
				if field.surface_at(c) == &"stone":
					log_message.emit("Stone is in the way")
					return false
		_:
			if duel_shape(user, s, cell).is_empty():
				log_message.emit("%s needs one of your orbs" % ability.display_name if s.duel == &"crossfire" else "Aim ahead")
				return false
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name] if tier <= 1 else "%s uses %s (Tier %d)" % [user.unit_name, ability.display_name, tier])
	match s.duel:
		&"aura_orb", &"nova_orb":
			place_orb(user, s, cell)
		&"throw":
			orb["cell"] = cell + dir
			field.revision += 1
			var hit := _enemies_on(user, _square(orb["cell"], 1).filter(func(c: Vector2i) -> bool: return Grid.distance(c, orb["cell"]) <= 1))
			if not hit.is_empty():
				_resolve(user, ability, hit, orb["cell"], "", {}, tier)
		&"recall":
			var hit := _enemies_on(user, SpellGeo.line(orb["cell"], user.cell).filter(func(c: Vector2i) -> bool: return c != orb["cell"] and c != user.cell))
			if not hit.is_empty():
				_resolve(user, ability, hit, user.cell, "", {}, tier)
			var spot := Vector2i(-999, -999)
			for c: Vector2i in _around(user.cell):
				if _free_tile(c) and (spot.x == -999 or Grid.distance(c, orb["cell"]) < Grid.distance(spot, orb["cell"])):
					spot = c
			if spot.x == -999:
				board_objects.erase(orb)
				log_message.emit("No room: the orb is gone")
			else:
				orb["cell"] = spot
			field.revision += 1
		&"twin":
			var nova: Dictionary = orbs_of(user, &"nova_orb").filter(func(o: Dictionary) -> bool: return not o.get("twin", false))[0]
			var twin := nova.duplicate()
			twin["cell"] = cell
			twin["twin"] = true
			twin.erase("wheel")
			board_objects.append(twin)
			field.revision += 1
		&"step":
			var from := user.cell
			var to: Vector2i = orb["cell"]
			orb["cell"] = Vector2i(-999, -999)   # off its tile while you step onto it
			_dart(user, to)
			orb["cell"] = from
			field.revision += 1
			_duel_move_shown(user, ability, from, to)
		&"decoy":
			user.item_state[&"decoy"] = {"orb": orb, "left": s.duel_n}
			log_message.emit("%s's orb stands guard" % user.unit_name)
		&"closing":
			var ao := _orb_at(user, cell, &"aura_orb")
			board_objects.erase(ao)
			field.revision += 1
			var stages: Array = []
			for i in 3:
				var st := _stage(1 + Tuning.PULSE_TICKS * i, _ring(cell, 3 - i), s.damage_dice)
				st["duel"] = true
				st["sweet"] = []
				st["no_orbs"] = true
				stages.append(st)
			_start_sequence(user, ability, stages, false, false)
			log_message.emit("The Aura Orb bursts into a Nova")
		&"flicker":
			var fo := _orb_at(user, cell, &"aura_orb")
			fo["mode"] = &"flicker"
			fo["dice"] = s.duel_dice
		&"wheel_nova":
			_orb_at(user, cell, &"nova_orb")["wheel"] = {"dice": s.damage_dice, "idx": 0}
		&"hop":
			var from := user.cell
			_dart(user, cell)
			_duel_move_shown(user, ability, from, cell)
		&"cauterize":
			var t := unit_at(cell)
			var stacks := t.fracture_stacks
			var before := t.hp
			_resolve(user, ability, [t], cell, "", {}, tier)
			if t.hp < before or not t.is_alive():
				t.fracture_stacks = 0
				var mended := _cauterize(user, stacks)
				if mended != null:
					fire_burst.emit([mended.cell], ability, &"erupt")   # the ally's wounds flare as they close
		&"rush":
			var path: Array = duel_shape(user, s, cell)["cells"]
			var crossed := _enemies_on(user, path)
			duel_trail = {"origin": user.cell, "cells": path + [cell]}   # CombatDirector: fire along the dash
			_dart(user, cell)
			if not crossed.is_empty():
				_resolve(user, ability, crossed, cell, "", {}, tier)
			else:
				action_executed.emit(user, ability, cell, [], "")
			duel_trail = {}
		_:
			var sh := duel_shape(user, s, cell)
			if (sh["strikes"] as Array).is_empty():   # a Sweet Spot spell lands now
				var hit := _enemies_on(user, sh["cells"])
				_sweet_now = sh["sweet"]
				if not hit.is_empty():
					_resolve(user, ability, hit, cell, "", {}, tier)
				else:
					action_executed.emit(user, ability, cell, [], "")   # nobody in it: the spray still plays
				_sweet_now = []
				_orb_pass(user, sh["cells"])
			else:   # Strikes and sprays: on the tick timeline
				var stages: Array = []
				for k: Dictionary in sh["strikes"]:
					var st := _stage(int(k["at"]), (k["cells"] as Array).filter(func(c: Vector2i) -> bool: return grid.has_tile(c)), ability.damage_dice)
					st["duel"] = true
					st["sweet"] = k["sweet"]
					stages.append(st)
				_start_sequence(user, ability, stages, false, false)
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

## Light Step, Flare Hop: the move plays as fire where you leave and where you land (CombatDirector reads duel_trail).
func _duel_move_shown(user: Unit, ability: Ability, from: Vector2i, to: Vector2i) -> void:
	duel_trail = {"origin": from, "cells": [from, to]}
	action_executed.emit(user, ability, to, [], "")
	duel_trail = {}

## A Firebrand stage lands: magic, flat, enemies only, two steps up on its Sweet Spot; then it passes through any orb on it.
func _duel_stage_hit(o: Dictionary, st: Dictionary) -> void:
	var owner: Unit = o["owner"]
	var kind: Variant = (o["ability"] as Ability).get("duel")
	fire_sweet = st.get("sweet", [])   # CombatDirector reads it as the Strike lands: its Sweet Spots flare
	fire_burst.emit(st["cells"], o["ability"], &"ring" if kind == &"closing" else (&"erupt" if kind == &"roast" else &"roll"))   # Closing Nova's rings catch at once, the oven erupts, a Strike rolls
	fire_sweet = []
	var rows: Array = []
	for u: Unit in _enemies_on(owner, st["cells"]):
		var dice := String(st["dice"])
		if (st["sweet"] as Array).has(u.cell):
			dice = Rules.steps_dice(dice, Tuning.SWEET_STEPS)
		rows.append(_apply_damage(owner, u, Rules.roll_dice(rng, dice), {}, Ability.DamageType.MAGICAL))
	if not rows.is_empty():
		ground_hurt.emit(rows)
		log_message.emit("%s's %s lands" % [owner.unit_name, (o["ability"] as Ability).display_name])
	if not st.get("no_orbs", false):
		_orb_pass(owner, st["cells"])

## A Firebrand spell's shape passed through `user`'s orbs: an Aura Orb detonates (the Nova), a Nova Orb loses 1 HP.
func _orb_pass(user: Unit, cells: Array) -> void:
	for o: Dictionary in orbs_of(user):
		if not cells.has(o["cell"]) or not board_objects.has(o):
			continue
		if o["kind"] == &"aura_orb":
			_nova_burst(o)
		else:
			_orb_damage(o)

## The Aura Orb detonates: the Nova hits every enemy within 1 of it, and the orb is gone.
func _nova_burst(o: Dictionary) -> void:
	board_objects.erase(o)
	field.revision += 1
	var owner: Unit = o["owner"]
	log_message.emit("%s's Aura Orb detonates" % owner.unit_name)
	var blast := _square(o["cell"], 1).filter(func(c: Vector2i) -> bool: return Grid.distance(c, o["cell"]) <= 1 and grid.has_tile(c))
	fire_burst.emit(blast, o["ability"], &"blast")
	var rows: Array = []
	for u: Unit in _enemies_on(owner, blast):
		rows.append(_apply_damage(owner, u, Rules.roll_dice(rng, Tuning.NOVA_DICE), {}, Ability.DamageType.MAGICAL))
	if not rows.is_empty():
		ground_hurt.emit(rows)

func _orb_damage(o: Dictionary) -> void:
	o["hp"] = int(o["hp"]) - 1
	if int(o["hp"]) <= 0:
		board_objects.erase(o)
		field.revision += 1
		log_message.emit("%s's orb fades" % (o["owner"] as Unit).unit_name)

## Every tick: an orb's Pulse (the Aura, Flicker Lines, Wheel Nova), then its fading HP.
func _tick_orb(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	o["pulse"] = int(o["pulse"]) - 1
	if int(o["pulse"]) <= 0:
		o["pulse"] = Tuning.PULSE_TICKS
		var cells := orb_pulse_cells(o)
		var dice := String(o["wheel"]["dice"]) if o["kind"] == &"nova_orb" and o.has("wheel") else String(o["dice"])
		if o["kind"] == &"aura_orb" and o["mode"] == &"flicker":
			o["flick"] = int(o["flick"]) + 1
		elif o.has("wheel"):
			o["wheel"]["idx"] = int(o["wheel"]["idx"]) + 1
		if dice != "" and not cells.is_empty():
			fire_burst.emit(cells, o["ability"], &"spark")   # the Pulse sparks on its tiles
			var rows: Array = []
			for u: Unit in _enemies_on(owner, cells):
				rows.append(_apply_damage(owner, u, Rules.roll_dice(rng, dice), {}, Ability.DamageType.MAGICAL))
			if not rows.is_empty():
				ground_hurt.emit(rows)
	o["decay"] = int(o["decay"]) - 1
	if int(o["decay"]) <= 0 and board_objects.has(o):
		o["decay"] = Tuning.PULSE_TICKS
		_orb_damage(o)

const WHEEL_RING: Array[Vector2i] = [Vector2i(0, -2), Vector2i(1, -1), Vector2i(2, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(-1, 1), Vector2i(-2, 0), Vector2i(-1, -1)]

## The tiles an orb's next Pulse hits: the Aura's 4 beside it, Flicker Lines' line 2 each way (across, then along), Wheel
## Nova's 5 of the 8 tiles 2 round it, turning 45 degrees a Pulse. [] for an orb whose Pulse hits nothing.
func orb_pulse_cells(o: Dictionary) -> Array:
	var c: Vector2i = o["cell"]
	if o["kind"] == &"aura_orb":
		if String(o["dice"]) == "":
			return []
		if o["mode"] == &"flicker":
			var ax := Vector2i(1, 0) if int(o["flick"]) % 2 == 0 else Vector2i(0, 1)
			return [c - ax * 2, c - ax, c + ax, c + ax * 2]
		return _around(c)
	if o.has("wheel"):
		var out: Array = []
		for k in 5:
			out.append(c + WHEEL_RING[(int(o["wheel"]["idx"]) + k) % 8])
		return out
	return []

## Every tile the Firebrand's orbs' next Pulses hit, for the board's tint.
func orb_pulse_tiles() -> Array:
	var out: Array = []
	for o: Dictionary in board_objects:
		if o["kind"] in [&"aura_orb", &"nova_orb"]:
			for c: Vector2i in orb_pulse_cells(o):
				if grid.has_tile(c) and not out.has(c):
					out.append(c)
	return out

## Decoy Orb: the next hits aimed at its holder land on the orb. -> true when the orb took this one.
func _decoy_takes(v: Unit) -> bool:
	var dec: Variant = v.item_state.get(&"decoy")
	if not (dec is Dictionary) or int(dec["left"]) <= 0 or not board_objects.has(dec["orb"]):
		return false
	dec["left"] = int(dec["left"]) - 1
	log_message.emit("%s's orb takes the hit" % v.unit_name)
	tremor_shot.emit(v.cell, dec["orb"]["cell"], dec["orb"]["ability"])   # the hit swerves off you into the orb
	_orb_damage(dec["orb"])
	return true

## Its turn starts: Decoy Orb's guard ends.
func _firebrand_turn(unit: Unit) -> void:
	unit.item_state.erase(&"decoy")
	_verdant_turn(unit)

## Cauterize: the ally within 3 with the most bad statuses ends its worst (1-2 Fracture spent) or all (3 or more).
func _cauterize(user: Unit, stacks: int) -> Unit:
	if stacks <= 0:
		return null
	var best: Unit = null
	var most := 0
	for u: Unit in units:
		if u == user or not u.is_alive() or u.side != user.side or Grid.distance(u.cell, user.cell) > Tuning.CAUTERIZE_REACH:
			continue
		var bad := u.statuses.keys().filter(func(id: StringName) -> bool: return Tuning.BAD_STATUSES.has(id)).size()
		if bad > most:
			best = u
			most = bad
	if best == null:
		return null
	var bads: Array = best.statuses.keys().filter(func(id: StringName) -> bool: return Tuning.BAD_STATUSES.has(id))
	if stacks < 3:
		bads.sort_custom(func(a: StringName, b: StringName) -> bool: return Tuning.status_tier_any(a) > Tuning.status_tier_any(b))
		bads = [bads[0]]
	for id: StringName in bads:
		best.statuses.erase(id)
	log_message.emit("%s cauterizes %s: %s ended" % [user.unit_name, best.unit_name, ", ".join(bads.map(func(id: StringName) -> String: return Tuning.status_name(id)))])
	return best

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

## The Frostbinder's damage riders on one hit: a needs_wet skill fizzles off Wet I, Flash Freeze spends Wet I for steps,
## Brittle is spent.
func _frost_mods(user: Unit, v: Unit, ability: Ability, amount: int) -> int:
	if amount <= 0:
		return amount
	if ability.get("needs_wet") == true and not v.has_status(Tuning.STATUS_WET):
		log_message.emit("%s isn't Wet: nothing happens" % v.unit_name)
		return 0
	var steps := 0
	var far := int(ability.get("far_tiles") if ability.get("far_tiles") != null else 0)
	if far > 0 and Grid.distance(user.cell, v.cell) >= far:
		steps += 1   # Long Icicle: the far shot
	var wet_steps := int(ability.get("consumes_wet_steps") if ability.get("consumes_wet_steps") != null else 0)
	if wet_steps > 0 and v.has_status(Tuning.STATUS_WET):
		v.statuses.erase(Tuning.STATUS_WET)   # Flash Freeze: Consume Wet
		steps += wet_steps
	for _s in steps:
		amount += Rules.step_gain(rng, ability, Rules.dice_of(user, ability))
	var brittle := v.status_in(&"brittle")
	if brittle != &"" and ability.damage_type == Ability.DamageType.PHYSICAL:
		amount = roundi(amount * (1.0 + float(Tuning.BRITTLE_MULT[brittle])))
		v.statuses.erase(brittle)
	return amount

## After a Frostbinder skill: Frost Shell gives the ally its shell's HP.
func _after_frost(user: Unit, ability: Ability, victims: Array) -> void:
	if ability.get("frost_kind") == &"shell":
		for v: Unit in victims:
			if v.has_status(Tuning.STATUS_FROST_SHELL):
				v.item_state[&"shell_hp"] = int(ability.get("frost_n"))

## Frozen III and Encased, at the unit's turn start: it loses the turn (a boss's Frozen was made Chilled II). -> whether it did.
func _iced_turn(unit: Unit) -> bool:
	if unit.item_state.get(&"held_by") is Dictionary:   # Pitcher Bloom, Cocoon
		_held_turn(unit)
		unit.ct -= 100
		return true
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
	var encased := unit.has_status(Tuning.STATUS_ENCASED) or unit.has_status(Tuning.STATUS_FROST_SHELL)
	if not frozen and not encased:
		return false
	unit.statuses.erase(Tuning.STATUS_FROZEN)
	unit.statuses.erase(Tuning.STATUS_ENCASED)
	unit.statuses.erase(Tuning.STATUS_FROST_SHELL)   # Frost Shell: it skips this turn, and the shell melts
	unit.item_state.erase(&"encase_used")
	unit.item_state.erase(&"shell_hp")
	unit.ct -= 100
	log_message.emit("%s is %s and loses the turn" % [unit.unit_name, "frozen" if frozen else "encased in ice"])
	return true

# --- Frostbinder rework (docs/decisions/combat/2026-11-12-frostbinder-rework.md) ----------------
# Chilled goes only on a Wet I enemy. Shard attacks hit one enemy, then shatter: the shatter chills the Wet I enemies it hits
# (never the main target), and a main hit on a Chilled enemy spends the Chilled and resets the skill's cooldown. Shards that
# hit an enemy stick in it (SHARD_MAX). Held skills hang on the board and grow, and are released as a reaction (1 AP) when a
# hit brings an enemy to 3 Fracture; unreleased, they fall on their own. Winter Heart and Ice Stream are channels.

const SHARD_MAX := 5
const HELD_GROW_TICKS := 2   # held skills grow one step every 2 ticks
const CHILL_TURNS := 2   # Chilled I from the shatter: through the enemy's next turn
const SPEAR_START := 3
const SPEAR_MAX := 8
const HAIL_GROW_MAX := 4
const SLEEPER_GROW_MAX := 3
const STREAM_TILES := 8
const DIRS4: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const DIAG4: Array[Vector2i] = [Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)]
const HELD_KINDS: Array[StringName] = [&"spear", &"hail", &"sleeper", &"pendulum"]
const PENDULUM_START := 3
const PENDULUM_MAX := 7
const PENDULUM_GROW_TICKS := 4   # +2 wide, one tile each side
const PENDULUM_REACH := 2   # the blade's row is this far from the caster
const TETHER_TICKS := 12
const TETHER_EVERY := 3
const TETHER_BREAK := 6

## Chills a Wet I enemy: Chilled I, and its Wet I goes. -> it landed. A unit already Chilled, or dry, is left alone.
func _chill(v: Unit) -> bool:
	if not v.is_alive() or not v.has_status(Tuning.STATUS_WET) or v.status_in(&"chilled") != &"":
		return false
	if not v.add_status(&"chilled_1", CHILL_TURNS):
		return false
	v.statuses.erase(Tuning.STATUS_WET)
	log_message.emit("%s is Chilled" % v.unit_name)
	return true

func _stick_shard(v: Unit, n := 1) -> void:
	if v.is_alive() and n > 0:
		v.item_state[&"shards"] = mini(int(v.item_state.get(&"shards", 0)) + n, SHARD_MAX)

## Shards stuck in `v`.
static func shards_in(v: Unit) -> int:
	return int(v.item_state.get(&"shards", 0))

## One shard from a shatter: magic damage with no save. It sticks, and chills a Wet I enemy.
func _shard_hit(owner: Unit, v: Unit, dice: String) -> Dictionary:
	var row := _apply_damage(owner, v, Rules.roll_dice(rng, dice), {}, Ability.DamageType.MAGICAL)
	_stick_shard(v)
	_chill(v)
	return row

## The enemies a shatter's shards reach from `from`: the first enemy each way, stopped by a wall or stone. Allies are passed.
## `reach` 0 = no limit.
func _shard_paths(owner: Unit, from: Vector2i, dirs: Array, reach: int) -> Array:
	var out: Array = []
	for d: Vector2i in dirs:
		var c := from
		var k := 0
		while true:
			c += d
			k += 1
			if (reach > 0 and k > reach) or not _open(c):
				break
			var u := unit_at(c)
			if u != null and u.is_alive() and u.side != owner.side and not u.has_status(Tuning.STATUS_BURROWED):
				out.append(u)
				break
	return out

## The living enemies of `owner` within `r` tiles of `c` (the square round it), but `except`.
func _enemies_near(owner: Unit, c: Vector2i, r: int, except: Unit) -> Array:
	return units.filter(func(u: Unit) -> bool:
		return u != except and u.is_alive() and u.side != owner.side and not u.has_status(Tuning.STATUS_BURROWED) \
				and maxi(absi(Grid.offset(u.cell, c).x), absi(u.cell.y - c.y)) <= r)

func _show_frost(rows: Array) -> void:
	rows.append_array(_take_ruptures())
	if not rows.is_empty():
		ground_hurt.emit(rows)

## What a shard attack aimed at `cell` will do, for the aim preview: {paths: the tiles its shards cross, hits: the tiles of the
## enemies they reach, reset: the target is Chilled, so the hit spends the Chill and the skill is ready again}. {} when the
## skill has no shards or there is no enemy on `cell`.
func shard_preview(user: Unit, ability: Ability, cell: Vector2i) -> Dictionary:
	var kind: Variant = ability.get("shard")
	var main := unit_at(cell)
	if kind == null or kind == &"" or main == null or main.side == user.side:
		return {}
	var paths: Array = []
	var hits: Array = []
	var walk := func(dirs: Array, reach: int) -> void:
		for d: Vector2i in dirs:
			var c := cell
			var k := 0
			while true:
				c += d
				k += 1
				if (reach > 0 and k > reach) or not _open(c):
					break
				paths.append(c)
				var u := unit_at(c)
				if u != null and u.is_alive() and u.side != user.side and not u.has_status(Tuning.STATUS_BURROWED):
					hits.append(c)
					break
	match kind:
		&"spray":
			walk.call(DIRS4 + DIAG4, int(ability.get("frost_n")))
		&"cross":
			walk.call(DIRS4, 0)
		&"saltire":
			walk.call(DIAG4, 0)
		&"split":
			walk.call(DIAG4, 1)
		&"splash":
			for u: Unit in _enemies_near(user, cell, 1, main):
				hits.append(u.cell)
			for x in range(-1, 2):
				for y in range(-1, 2):
					if Vector2i(x, y) != Vector2i.ZERO and grid.has_tile(cell + Vector2i(x, y)):
						paths.append(cell + Vector2i(x, y))
	return {"paths": paths, "hits": hits, "reset": main.status_in(&"chilled") != &""}

## A shard attack is over (Battle.use_ability): the reset, the shards that stick, and the shatter. `chilled`: the main
## target was Chilled when the attack began.
func _after_shard(user: Unit, ability: Ability, main: Unit, chilled: bool) -> void:
	var kind: Variant = ability.get("shard")
	if kind == null or kind == &"" or main == null:
		return
	if chilled:
		_frost_reset(user, ability, main)
	_stick_shard(main, int(ability.get("shots")))
	var hit: Array = []
	match kind:
		&"spray":
			hit = _shard_paths(user, main.cell, DIRS4 + DIAG4, int(ability.get("frost_n")))
		&"cross":
			hit = _shard_paths(user, main.cell, DIRS4, 0)
		&"saltire":
			hit = _shard_paths(user, main.cell, DIAG4, 0)
		&"split":
			hit = _shard_paths(user, main.cell, DIAG4, 1)   # Splitting Shard: the 4 diagonal tiles only
		&"splash":
			hit = _enemies_near(user, main.cell, 1, main)
	var rows: Array = []
	for u: Unit in hit:
		if u != main and u.is_alive():
			tremor_shot.emit(main.cell, u.cell, ability)   # the shard flies off the main target to it
			rows.append(_shard_hit(user, u, String(ability.get("shatter_dice"))))
	_show_frost(rows)

## The mark-and-consume: the main hit spends the target's Chilled, and the skill is ready again.
func _frost_reset(user: Unit, ability: Ability, main: Unit) -> void:
	main.statuses.erase(main.status_in(&"chilled"))
	user.cooldowns.erase(Unit.root_of(ability))
	log_message.emit("%s's chill shatters: %s is ready again" % [main.unit_name, ability.display_name])

## The held object of `user`'s skill `a`, or {} when it holds none.
func held_of(user: Unit, a: Ability) -> Dictionary:
	var root := Unit.root_of(a)
	for o: Dictionary in board_objects:
		if o["kind"] == &"held" and o["owner"] == user and Unit.root_of(o["ability"]) == root:
			return o
	return {}

## The tiles a hanging spear covers now.
func _spear_cells(o: Dictionary) -> Array:
	var out: Array = []
	var length := mini(SPEAR_START + int(o["t"]) / HELD_GROW_TICKS, SPEAR_MAX)
	var c: Vector2i = o["from"]
	for _k in length:
		c += o["dir"]
		if not _open(c):
			break
		out.append(c)
	return out

## The row a hanging pendulum blade sweeps now: PENDULUM_REACH from where it was cast, across the way it points.
func _pendulum_cells(o: Dictionary) -> Array:
	var width := mini(PENDULUM_START + 2 * (int(o["t"]) / PENDULUM_GROW_TICKS), PENDULUM_MAX)
	var d: Vector2i = o["dir"]
	var mid: Vector2i = o["from"] + d * PENDULUM_REACH
	var side := Vector2i(d.y, d.x)
	var out: Array = []
	for k in range(-(width / 2), width / 2 + 1):
		var c := mid + side * k
		if grid.has_tile(c):
			out.append(c)
	return out

## Ice Stream's line from where it was cast.
func _stream_line(from: Vector2i, dir: Vector2i) -> Array:
	var out: Array = []
	var c := from
	for _k in STREAM_TILES:
		c += dir
		if not _open(c):
			break
		out.append(c)
	return out

## Winter Heart's area at `t` ticks: 1x1, 2x2 from 3, 3x3 from 6.
func _heart_cells(c: Vector2i, t: int) -> Array:
	if t >= 6:
		return _square(c, 1)
	if t >= 3:
		return [c, c + Vector2i(1, 0), c + Vector2i(0, 1), c + Vector2i(1, 1)]
	return [c]

## The Frostbinder's skills with their own behaviour (SkillDef.frost_kind). Checks, pays and starts it. -> it was used.
func _use_frost(user: Unit, ability: Ability, cell: Vector2i, tier: int) -> bool:
	var s := ability as SkillDef
	var kind := s.frost_kind
	if HELD_KINDS.has(kind):
		var held := held_of(user, ability)
		if not held.is_empty():
			if not user.reacting:
				log_message.emit("Release %s as a reaction, when a hit brings an enemy to 3 Fracture" % ability.display_name)
				return false
			log_message.emit("%s releases %s" % [user.unit_name, ability.display_name])
			_release_held(held)
			return _frost_done(user)
		if user.reacting:
			log_message.emit("Hang %s on your turn first" % ability.display_name)
			return false
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	var target := unit_at(cell)
	var dir := _axis_dir(user.cell, cell)
	match kind:
		&"burst":
			if target == null or target.side == user.side or shards_in(target) <= 0:
				log_message.emit("Aim at an enemy with a shard in it")
				return false
		&"hail", &"sleeper", &"tether":
			if target == null or target.side == user.side:
				log_message.emit("Aim at an enemy")
				return false
		&"spear", &"stream", &"pendulum":
			if dir == Vector2i.ZERO:
				log_message.emit("Aim away from you")
				return false
		&"spread":
			if target == null or target.side == user.side or target.status_in(&"chilled") == &"":
				log_message.emit("Aim at a Chilled enemy")
				return false
	user.spend(ability, tier if _empower_pay < 0 else _empower_pay)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name] if tier <= 1 else "%s uses %s (Tier %d)" % [user.unit_name, ability.display_name, tier])
	_undo = {}
	action_executed.emit(user, ability, cell, [], "")   # the cast plays; its hits come as they land
	match kind:
		&"burst":
			_shard_burst(user, ability, target)
		&"spear", &"hail", &"sleeper", &"pendulum":
			board_objects.append({"kind": &"held", "frost": kind, "owner": user, "ability": ability, "t": 0, "cell": cell,
					"target": target, "from": user.cell, "dir": dir})
			user.cooldowns.erase(Unit.root_of(ability))   # its cooldown starts when it falls
			log_message.emit("%s hangs %s" % [user.unit_name, ability.display_name])
		&"heart", &"stream", &"tether":
			channels[user] = []
			board_objects.append({"kind": &"frost_channel", "frost": kind, "owner": user, "ability": ability, "t": 0, "cell": cell,
					"from": user.cell, "dir": dir, "dice": ability.damage_dice, "target": target})
			log_message.emit("%s channels %s" % [user.unit_name, ability.display_name])
		&"spread":
			target.statuses.erase(target.status_in(&"chilled"))
			var spread := 0
			for u: Unit in _enemies_near(user, target.cell, s.frost_n, target):
				if _chill(u):
					spread += 1
			log_message.emit("The frost spreads from %s to %d more" % [target.unit_name, spread])
	return _frost_done(user)

func _frost_done(user: Unit) -> bool:
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	check_end()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	elif not _windows.is_empty() and not windows_active and state != State.ENDED:
		_run_windows()
	return true

## Shard Burst: every shard in the target goes off, one die each, on it and on every enemy next to it. A shard attack:
## a Chilled target resets it.
func _shard_burst(user: Unit, ability: Ability, v: Unit) -> void:
	var n := shards_in(v)
	var chilled := v.status_in(&"chilled") != &""
	v.item_state.erase(&"shards")
	var rows: Array = []
	var victims: Array = [v] + _enemies_near(user, v.cell, 1, v)
	for u: Unit in victims:
		var amount := 0
		for _i in n:
			amount += Rules.roll_dice(rng, ability.damage_dice)
		var row := _apply_damage(user, u, amount, {}, Ability.DamageType.MAGICAL)
		rows.append(row)
		_note_crossing(user, u, row, false)
		if u != v:
			_chill(u)
	tremor_landed.emit(victims.map(func(u: Unit) -> Vector2i: return u.cell), ability)
	log_message.emit("%d shards burst in %s" % [n, v.unit_name])
	if chilled:
		_frost_reset(user, ability, v)
	_show_frost(rows)

## A held skill falls: released, or on its own. Its cooldown starts now.
func _release_held(o: Dictionary) -> void:
	board_objects.erase(o)
	var owner: Unit = o["owner"]
	var ability: Ability = o["ability"]
	if ability.cooldown_turns > 0:
		owner.cooldowns[Unit.root_of(ability)] = ability.cooldown_turns + 1
	var grow := int(o["t"]) / HELD_GROW_TICKS
	var rows: Array = []
	match o["frost"]:
		&"spear":
			tremor_landed.emit(_spear_cells(o), ability)
			for c: Vector2i in _spear_cells(o):
				var u := unit_at(c)
				if u != null and u.is_alive() and u.side != owner.side and not u.has_status(Tuning.STATUS_BURROWED):
					rows.append(_apply_damage(owner, u, Rules.roll_dice(rng, ability.damage_dice), {}, Ability.DamageType.MAGICAL))
			log_message.emit("%s's spear falls" % owner.unit_name)
		&"pendulum":
			tremor_landed.emit(_pendulum_cells(o), ability)
			for c: Vector2i in _pendulum_cells(o):
				var u := unit_at(c)
				if u != null and u.is_alive() and u.side != owner.side and not u.has_status(Tuning.STATUS_BURROWED):
					rows.append(_apply_damage(owner, u, Rules.roll_dice(rng, ability.damage_dice), {}, Ability.DamageType.MAGICAL))
			log_message.emit("%s's pendulum swings" % owner.unit_name)
		&"hail", &"sleeper":
			var v: Unit = o["target"]
			if v != null and v.is_alive():
				tremor_landed.emit([v.cell], ability)
				var extra := mini(grow, HAIL_GROW_MAX if o["frost"] == &"hail" else SLEEPER_GROW_MAX)
				var amount := Rules.roll_dice(rng, ability.damage_dice) + (Rules.roll_dice(rng, "%dd4" % extra) if extra > 0 else 0)
				rows.append(_apply_damage(owner, v, amount, {}, Ability.DamageType.MAGICAL))
				if o["frost"] == &"sleeper":   # a shard: it shatters on the enemies next to it
					for u: Unit in _enemies_near(owner, v.cell, 1, v):
						rows.append(_shard_hit(owner, u, String(ability.get("shatter_dice"))))
				log_message.emit("%s's %s lands on %s" % [owner.unit_name, ability.display_name, v.unit_name])
	_show_frost(rows)

## A Frostbinder channel's tick: Winter Heart hits every 3 ticks as it grows, Ice Stream every 4. It ends at 9 / 12 ticks.
func _frost_channel_tick(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	o["t"] = int(o["t"]) + 1
	var t := int(o["t"])
	if o["frost"] == &"tether":
		_tether_tick(o, t)
		return
	var heart: bool = o["frost"] == &"heart"
	var every := 3 if heart else 4
	if t % every == 0:
		var cells: Array = _heart_cells(o["cell"], t) if heart else _stream_line(o["from"], o["dir"])
		tremor_landed.emit(cells, o["ability"])
		var rows: Array = []
		for u: Unit in units.duplicate():
			if u.is_alive() and u.side != owner.side and not u.has_status(Tuning.STATUS_BURROWED) and cells.has(u.cell):
				rows.append(_apply_damage(owner, u, Rules.roll_dice(rng, String(o["dice"])), {}, Ability.DamageType.MAGICAL))
				_chill(u)
		_show_frost(rows)
	if t >= (9 if heart else 12):
		board_objects.erase(o)
		channels.erase(owner)
		log_message.emit("%s's %s fades" % [owner.unit_name, (o["ability"] as Ability).display_name])

## Numbing Tether: every TETHER_EVERY ticks it hits and chills its enemy; it breaks past TETHER_BREAK tiles, and ends at
## TETHER_TICKS. Its caster can't answer its own hit's window, so a hit that brings the enemy to 3 Fracture releases one of
## its held skills at once, as a reaction it pays for (as the Quakebreaker's waves fire their Instants).
func _tether_tick(o: Dictionary, t: int) -> void:
	var owner: Unit = o["owner"]
	var v: Unit = o["target"]
	if v == null or not v.is_alive() or not owner.is_alive() or Grid.distance(owner.cell, v.cell) > TETHER_BREAK:
		board_objects.erase(o)
		channels.erase(owner)
		log_message.emit("%s's tether breaks" % owner.unit_name)
		return
	if t % TETHER_EVERY == 0:
		tremor_landed.emit([v.cell], o["ability"])
		var row := _apply_damage(owner, v, Rules.roll_dice(rng, String(o["dice"])), {}, Ability.DamageType.MAGICAL)
		_chill(v)
		var rows: Array = [row]
		if int(row["report"].get("crossed", 0)) > 0 and v.is_alive():
			_tether_release(owner)
		_show_frost(rows)
	if t >= TETHER_TICKS:
		board_objects.erase(o)
		channels.erase(owner)
		log_message.emit("%s's tether fades" % owner.unit_name)

func _tether_release(owner: Unit) -> void:
	if owner.reacted or owner.ap < Tuning.REACTION_AP:
		return
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] == &"held" and o["owner"] == owner:
			owner.ap -= Tuning.REACTION_AP
			owner.reacted = true
			log_message.emit("%s's tether sets off %s" % [owner.unit_name, (o["ability"] as Ability).display_name])
			_release_held(o)
			resources_changed.emit()
			return

## A unit's turn starts: its own hanging spear and hail fall, a sleeper shard in it bursts, and every shell heals.
func _frost_on_turn(unit: Unit) -> void:
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] != &"held" or not board_objects.has(o):
			continue
		if (o["frost"] in [&"spear", &"hail", &"pendulum"] and o["owner"] == unit) or (o["frost"] == &"sleeper" and o["target"] == unit):
			_release_held(o)
	for u: Unit in units:
		if u.is_alive() and u.has_status(Tuning.STATUS_FROST_SHELL):
			var g := _heal_hp(u, Rules.roll_dice(rng, Tuning.FROST_SHELL_HEAL))
			if g > 0:
				log_message.emit("%s heals %d in its shell" % [u.unit_name, g])

## Frost Shell: the shell takes the hit first. -> what gets through.
func _frost_shell(victim: Unit, amount: int) -> int:
	var shell := int(victim.item_state.get(&"shell_hp", 0))
	if amount <= 0 or shell <= 0 or not victim.has_status(Tuning.STATUS_FROST_SHELL):
		return amount
	var soaked := mini(shell, amount)
	shell -= soaked
	log_message.emit("The shell round %s takes %d" % [victim.unit_name, soaked])
	if shell <= 0:
		victim.item_state.erase(&"shell_hp")
		victim.statuses.erase(Tuning.STATUS_FROST_SHELL)
		log_message.emit("%s's shell breaks" % victim.unit_name)
	else:
		victim.item_state[&"shell_hp"] = shell
	return amount - soaked

## What the board shows of the Frostbinder's hanging and channeled ice.
func _frost_cells() -> Array:
	var out: Array = []
	for o: Dictionary in board_objects:
		if o["kind"] == &"held":
			if o["frost"] == &"spear":
				out.append_array(_spear_cells(o))
			elif o["frost"] == &"pendulum":
				out.append_array(_pendulum_cells(o))
			elif o["target"] != null and (o["target"] as Unit).is_alive():
				out.append((o["target"] as Unit).cell)
		elif o["kind"] == &"frost_channel":
			if o["frost"] == &"heart":
				out.append_array(_heart_cells(o["cell"], (int(o["t"]) / 3 + 1) * 3))
			elif o["frost"] == &"tether":
				if o["target"] != null and (o["target"] as Unit).is_alive():
					out.append((o["target"] as Unit).cell)
			else:
				out.append_array(_stream_line(o["from"], o["dir"]))
	return out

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
	return own_water(user) + own_ice(user) + own_light(user) + own_fire(user) + own_grove(user) + own_brambles(user) + own_stone(user) + own_tremor(user) + own_fault(user)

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

## Shell Rise: an ally in a guarding Tidecaller's water gains Barrier Up before the hit.
func _shell_rise(v: Unit) -> void:
	for g: Unit in units:
		var sides := int(g.guards.get(&"shell", 0))
		if sides <= 0 or g.side != v.side or not _in_own_water(g, v):
			continue
		g.guards.erase(&"shell")
		v.add_defense_buff(false, sides)
		log_message.emit("A shell of water rises around %s: +%d Barrier" % [v.unit_name, v.defense_buff(false)])
		return

## Siphon: damage to a Wet I enemy gives the user's nearest ally that much Barrier Up, up to SIPHON_MAX.
func _siphon(user: Unit, amount: int) -> void:
	var near: Unit = null
	for u: Unit in units:
		if u != user and u.is_alive() and u.side == user.side and (near == null or Grid.distance(u.cell, user.cell) < Grid.distance(near.cell, user.cell)):
			near = u
	if near != null:
		var gain := near.add_defense_buff(false, mini(amount, Tuning.SIPHON_MAX))
		if gain > 0:
			log_message.emit("%s siphons +%d Barrier to %s" % [user.unit_name, near.defense_buff(false), near.unit_name])

# --- Windwalker (docs/decisions/combat/2026-11-11-windwalker-skills.md, reworked 2026-11-14) ------------

## The tiles a channel holds: a crosswise wall (wall_width), else the skill's area.
func _channel_cells(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	match ability.get("channel_shape"):
		&"wall2":   # Stone Wall: 2 tiles across the line from the caster
			var dw := _axis_dir(user.cell, cell)
			return [cell, cell + (Vector2i(dw.y, dw.x) if dw != Vector2i.ZERO else Vector2i(0, 1))]
		&"shove2":   # Shove: the tile and the next one across the line from the caster (units still go away from it)
			var ds := _axis_dir(user.cell, cell)
			return [cell, cell + (Vector2i(ds.y, ds.x) if ds != Vector2i.ZERO else Vector2i(0, 1))]   # across the line from the caster, not along it
		&"gauntlet", &"slag", &"brimstone":   # the Pyromancer's walls (2026-11-15)
			var dg := _axis_dir(user.cell, cell)
			if dg == Vector2i.ZERO:
				dg = Vector2i(1, 0)
			var pg := Vector2i(dg.y, dg.x)
			var outg: Array = []
			match ability.get("channel_shape"):
				&"gauntlet":   # two 3-tile walls pointing away from you, a 1-tile lane between
					for k in 3:
						outg.append_array([cell + dg * k + pg, cell + dg * k - pg])
				&"slag":   # a diagonal of 5 across the tile
					var diag := dg + pg
					for k in range(-2, 3):
						outg.append(cell + diag * k)
				&"brimstone":   # a half-ring 2 behind the tile, away from you
					outg = [cell + dg * 2, cell + dg + pg, cell + dg - pg, cell + pg * 2, cell - pg * 2]
			return outg
		&"fault3":   # Fault Field: within 3 of the caster, fixed where cast
			return _square(user.cell, 3).filter(func(c: Vector2i) -> bool: return Grid.distance(c, user.cell) <= 3)
		&"tremor2":   # Tremor Pulse: within 2 of the caster, moving with it
			return _square(user.cell, 2).filter(func(c: Vector2i) -> bool: return Grid.distance(c, user.cell) <= 2)
		&"square2":   # Tide Pool
			return [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]
		&"line4_at":   # Hedge Line: 4 tiles from the aimed tile, on away from the caster
			var dh := Grid.offset(cell, user.cell)
			var dirh := Vector2i(signi(dh.x), 0) if absi(dh.x) >= absi(dh.y) else Vector2i(0, signi(dh.y))
			if dirh == Vector2i.ZERO:
				dirh = Vector2i(1, 0)
			var outh: Array = []
			for k in 4:
				outh.append(cell + dirh * k)
			return outh
		&"line4":   # Fuel Line: 4 tiles from the caster toward the aim
			var dl := Grid.offset(cell, user.cell)
			var dirl := Vector2i(signi(dl.x), 0) if absi(dl.x) >= absi(dl.y) else Vector2i(0, signi(dl.y))
			var outl: Array = []
			for k in range(1, 5):
				outl.append(user.cell + dirl * k)
			return outl
		&"beam":   # Lighthouse: 5 tiles from the caster toward the aim
			var d := Grid.offset(cell, user.cell)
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
	var d := Grid.offset(cell, user.cell)
	var across := Vector2i(0, 1) if absi(d.x) >= absi(d.y) else Vector2i(1, 0)
	var out: Array = []
	for k in range(-(width / 2), width / 2 + 1):
		out.append(cell + across * k)
	return out

## Stone (Pillar, Wall) strictly between two tiles: nothing targets through it.
func _fog_between(from: Vector2i, to: Vector2i) -> bool:
	return _surface_between(from, to, &"stone")

func _surface_between(from: Vector2i, to: Vector2i, id: StringName) -> bool:
	if field == null or from == to:
		return false
	for c: Vector2i in SpellGeo.line(from, to):
		if c != from and c != to and field.surface_at(c) == id:
			return true
	return false

## Nudge: `u` slides up to `tiles` along `dir`, stopping at anything.
func _slide(u: Unit, dir: Vector2i, tiles: int, by: Unit) -> void:
	if _anchored(u):
		return   # Fault Field: nothing pushes or pulls it
	var was := u.cell
	_slide_steps(u, dir, tiles)
	if by != null and u.cell != was and u.side != by.side:
		_sprout(by, u)   # Sprout: moved near your Seeds

func _slide_steps(u: Unit, dir: Vector2i, tiles: int) -> void:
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
		if u != null and not WeaponVariants.unpushable(u):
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

## The Windwalker's moves and wind statuses. `dir` is the second click's direction where the skill asks for one.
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
					unit_stepped.emit(target, best)   # the view carries it in when the wind reaches it
		&"whirl":
			plan = func() -> void: _whirl(user, cell, n)
		&"grasp":   # Grasping Tide: into the nearest free tile of your water
			if target == null or target.side == user.side:
				log_message.emit("Choose an enemy")
				return false
			plan = func() -> void:
				var best := Vector2i(-999, -999)
				for c: Vector2i in own_water(user):
					if _free_tile(c) and (best.x == -999 or Grid.distance(c, target.cell) < Grid.distance(best, target.cell)):
						best = c
				if best.x != -999 and not WeaponVariants.unpushable(target):
					_leap(target, best)
					unit_stepped.emit(target, best)   # the view drags it in when the water reaches it, not before the cast shows
		&"crest":   # Wave Crest: enemies beside your water pushed away from it
			plan = func() -> void:
				var water := own_water(user)
				for u: Unit in units.duplicate():
					if not u.is_alive() or u.side == user.side or water.has(u.cell):
						continue
					for c: Vector2i in water:
						if Grid.distance(c, u.cell) == 1:
							_slide(u, Grid.offset(u.cell, c), n, user)
							break
		&"tailwind", &"glide":   # an ally's next turn: more Move, or Airborne
			if target == null or target.side != user.side:
				log_message.emit("Choose an ally")
				return false
			var airborne: bool = ability.get("wind") == &"glide"
			plan = func() -> void:
				target.add_status(Tuning.STATUS_AIRBORNE if airborne else Tuning.STATUS_TAILWIND, Tuning.WIND_STATUS_TURNS)
				target.item_state[&"glide_tiles" if airborne else &"tailwind"] = n
				log_message.emit("%s is %s" % [target.unit_name, "Airborne" if airborne else "carried by a Tailwind: +%d Move" % n])
		&"headwind":
			plan = func() -> void:
				for u: Unit in units:
					if u.is_alive() and u.side != user.side and Grid.distance(u.cell, cell) <= ability.area_radius:
						u.add_status(Tuning.STATUS_HEADWIND, Tuning.WIND_STATUS_TURNS)
						log_message.emit("%s fights a Headwind: -%d range" % [u.unit_name, Tuning.HEADWIND_RANGE])
	var pay_tier := tier + (1 if enemy_moved and ability.get("enemy_energy_extra") == true else 0)
	if not user.can_pay_energy(ability, pay_tier):
		log_message.emit("Moving an enemy needs %d Energy" % user.energy_cost_of(ability, pay_tier))
		return false
	user.spend(ability, pay_tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	# every wind move plays its cast (CombatDirector), and what it moves moves when its wind reaches it: the Tidecaller's water
	# (Grasping Tide, Wave Crest) and the Windwalker's wind (owner, 2026-11-16: these showed nothing at all)
	action_executed.emit(user, ability, cell, [], "")
	plan.call()
	_ground_changed()
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	return true

## Airborne (Glide): an enemy's melee can't reach it. Rules.legal_aim asks this.
func _airborne_block(user: Unit, ability: Ability, aim: Vector2i) -> bool:
	var v := unit_at(aim)
	return v != null and v != user and v.side != user.side and v.has_status(Tuning.STATUS_AIRBORNE) \
			and ability.damage_dice != "" and ability.get("heals") != true and Rules.range_of(user, ability) <= 1

## Where `unit` can walk: Airborne walks over units and ground, up to its glide tiles, and stops only on a free tile.
func _reach_info(unit: Unit) -> Dictionary:
	if not unit.has_status(Tuning.STATUS_AIRBORNE):
		return grid.reach(unit.cell, unit.walk_budget(), unit.jump, occupied(unit), move_costs_for(unit))
	var budget := mini(unit.walk_budget(), int(unit.item_state.get(&"glide_tiles", unit.walk_budget())))
	var info := grid.reach(unit.cell, budget, Tuning.AIRBORNE_JUMP, {}, {})
	var taken := occupied(unit)
	for c: Vector2i in (info["dist"] as Dictionary).keys():
		if taken.has(c):
			(info["dist"] as Dictionary).erase(c)   # it flies over them, but can't land on them
	return info

## Return Gust: an enemy's ranged attack aimed at `v` is blown back. `v` takes none, the attacker a share. It is `v`'s one
## reaction a round and fires on its own when it fits (an attack's hit can't wait for a prompt).
func _return_gust(user: Unit, v: Unit, ability: Ability, cell: Vector2i, amount: int, results: Array) -> int:
	if amount <= 0 or user == null or user.side == v.side or v.reacted or v.is_down() or cell != v.cell or Grid.distance(user.cell, v.cell) <= 1:
		return amount
	for a: Ability in v.abilities:
		if a.get("retaliates") != &"return_gust" or not v.is_available(a) or v.on_cooldown(a):
			continue
		var t := skill_tier(a)
		if not v.can_pay_energy(a, t) or v.ap < Tuning.REACTION_AP + v.ap_cost_of(a, t):
			continue
		v.ap -= Tuning.REACTION_AP
		v.reacted = true
		v.spend(a, t)
		var share := float((a as SkillDef).at_tier(t).get("storm_share")) if a is SkillDef else 0.5
		var back := roundi(amount * share)
		object_struck.emit({"kind": &"return_gust", "owner": v, "cell": v.cell}, user)   # visual only: the gust blowing it back
		log_message.emit("%s's Return Gust blows the attack back at %s" % [v.unit_name, user.unit_name])
		if back > 0 and user.is_alive():
			results.append(_apply_damage(v, user, back, {}, ability.damage_type))
		return 0
	return amount

# --- Storms (docs/decisions/combat/2026-11-14-windwalker-rework.md) ---------------------------------

## Hurricane and Tornado step every 4 ticks; the other moving storms every Pulse.
const STORM_EVERY := 4
const HURRICANE_TICKS := 12
const HURRICANE_MAX_R := 2
const TORNADO_STEPS := 4
const CONVERGE_TICKS := 3
const CONVERGE_ANGLE := 30.0
const CAGE_REACH := 2
## Orbit Guard's ring: the 8 tiles round the caster, clockwise from north.
const RING8: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
var _storm_ids := 0

## A new storm: {kind &"storm", sk, owner, ability, dice, cell, dir, left (steps), every, next, ...} plus what Bound skills set:
## screen / clear (width, -1 off), drift (smoke ticks), cage (Pulses, armed), caged (the unit it circles), anchor (Rooted turns),
## spin (-1 after Counterspin) and extra (its tiles), hold (ticks), riders, eye (Orbit's Hurricane).
func _new_storm(user: Unit, ability: Ability, sk: StringName) -> Dictionary:
	_storm_ids += 1
	return {"kind": &"storm", "sk": sk, "id": _storm_ids, "owner": user, "ability": ability, "dice": String(ability.damage_dice),
		"cell": user.cell, "dir": Vector2i(1, 0), "left": 0, "every": Tuning.PULSE_TICKS, "next": Tuning.PULSE_TICKS, "t": 0, "r": 0,
		"once": false, "nudges": false, "hit": {}, "screen": -1, "clear": -1, "drift": 0, "cage": 0, "caged": null, "cage_left": 0,
		"anchor": 0, "spin": 1, "extra": 0, "hold": 0, "riders": [], "eye": null, "orbit_r": 0, "idx": 0, "paths": [], "push": 0}

## Plants a storm. Rolling Gust, Fan Gale and Gust Front go the way of the aim from the caster (its longer axis).
func _use_storm(user: Unit, ability: Ability, cell: Vector2i, dir: Vector2i, tier: int) -> bool:
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	var sk: StringName = ability.get("storm")
	var n := int(ability.get("storm_n"))
	var axis := _axis_dir(user.cell, cell)
	var made: Array = []
	match sk:
		&"hurricane":
			var o := _new_storm(user, ability, sk)
			o["cell"] = cell
			made.append(o)
		&"tornado":
			if absi(dir.x) + absi(dir.y) != 1:
				log_message.emit("Pick a direction: a tile beside the target")
				return false
			var o := _new_storm(user, ability, sk)
			o["cell"] = cell
			o["dir"] = dir
			o["left"] = TORNADO_STEPS
			o["every"] = STORM_EVERY
			o["next"] = STORM_EVERY
			made.append(o)
		&"convergence":
			if cell == user.cell:
				log_message.emit("Aim at another tile")
				return false
			var o := _new_storm(user, ability, sk)
			o["cell"] = cell
			o["push"] = n
			o["paths"] = [_converge_path(user.cell, cell, CONVERGE_ANGLE), _converge_path(user.cell, cell, -CONVERGE_ANGLE)]
			made.append(o)
		&"gust", &"fan":
			if axis == Vector2i.ZERO:
				log_message.emit("Aim away from yourself")
				return false
			var dirs: Array = [axis]
			if sk == &"fan":
				var across := Vector2i(-axis.y, axis.x)
				dirs = [axis - across, axis, axis + across]   # -45, 0 and +45 degrees
			for d: Vector2i in dirs:
				if not _open(user.cell + d):
					continue
				var o := _new_storm(user, ability, &"gust")
				o["cell"] = user.cell + d
				o["dir"] = d
				o["left"] = n - 1   # its first tile is the one beside the caster
				o["once"] = true
				o["nudges"] = sk == &"gust"
				made.append(o)
			if made.is_empty():
				log_message.emit("No room for the wind")
				return false
		&"orbit_guard":
			var o := _new_storm(user, ability, sk)
			o["left"] = n
			made.append(o)
		&"front":
			if axis == Vector2i.ZERO:
				log_message.emit("Aim away from yourself")
				return false
			var o := _new_storm(user, ability, sk)
			o["cell"] = user.cell + axis
			o["dir"] = axis
			o["left"] = n
			made.append(o)
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name] if tier <= 1 else "%s uses %s (Tier %d)" % [user.unit_name, ability.display_name, tier])
	action_executed.emit(user, ability, cell, [], "")   # the storm's cast plays (CombatDirector); the storm itself is drawn as it stands
	board_objects.append_array(made)
	for o: Dictionary in made:
		if o["sk"] == &"gust":
			_storm_hit(o, unit_at(o["cell"]))   # a gust meets whoever stands beside the caster at once
	field.revision += 1
	_ground_changed()
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	check_end()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	return true

## A Bound skill on a storm of the caster's side (any Windwalker's, never an enemy's), aimed at one of its tiles.
## Surf aims at the ally instead, next to a moving storm.
func _use_storm_mod(user: Unit, ability: Ability, cell: Vector2i, dir: Vector2i, tier: int) -> bool:
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	var mod: StringName = ability.get("storm_mod")
	var n := int(ability.get("storm_n"))
	var rider := unit_at(cell)
	var o: Dictionary = {}
	if mod == &"surf":
		if rider == null or rider.side != user.side:
			log_message.emit("Choose an ally next to a moving storm")
			return false
		o = _storm_beside(user, rider)
	else:
		o = _storm_at(user, cell, not (mod in [&"anchor", &"counterspin"]))
	if o.is_empty():
		log_message.emit("Aim at a storm" if mod in [&"anchor", &"counterspin"] else "Aim at a moving storm")
		return false
	match mod:
		&"orbit":
			if o["sk"] != &"tornado":
				log_message.emit("Aim at a Tornado")
				return false
			var eye: Dictionary = {}
			for h: Dictionary in board_objects:
				if h["kind"] == &"storm" and h["sk"] == &"hurricane" and (h["owner"] as Unit).side == user.side \
						and Grid.distance(h["cell"], o["cell"]) <= n and (eye.is_empty() or Grid.distance(h["cell"], o["cell"]) < Grid.distance(eye["cell"], o["cell"])):
					eye = h
			if eye.is_empty():
				log_message.emit("No Hurricane within %d of the Tornado" % n)
				return false
			o["eye"] = eye
			o["orbit_r"] = maxi(Grid.distance(eye["cell"], o["cell"]), 1)
		&"veer":
			if absi(dir.x) + absi(dir.y) != 1:
				log_message.emit("Pick a direction: a tile beside the target")
				return false
			if not (o["sk"] in [&"tornado", &"gust", &"front"]):
				log_message.emit("That storm has no way to turn")
				return false
		&"surf":
			if _storm_lead(o).x == -999:
				log_message.emit("That storm can't be ridden")
				return false
		&"cage":
			if _storm_cage_target(o, user) == null:
				log_message.emit("No unit on or beside the storm to cage")
				return false
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	action_executed.emit(user, ability, cell, [], "")   # the Bound skill's cast plays on the storm (CombatDirector)
	match mod:   # Wind Wall, Hold, Cage, Drift Bank, Clear the Air and Surf use the storm up: it becomes something else
		&"screen":   # a 3-tile wall across the caster's line to it (owner, 2026-11-16: side to side as the caster sees it), where it stood
			var sight := _axis_dir(user.cell, Vector2i(o["cell"]))
			var across := Vector2i(-sight.y, sight.x) if sight != Vector2i.ZERO else Vector2i(0, 1)
			var wall: Array = []
			for k in range(-1, 2):
				var c: Vector2i = Vector2i(o["cell"]) + across * k
				if grid.has_tile(c) and not grid.walls.has(c):
					wall.append(c)
			_storm_consume(o)
			board_objects.append({"kind": &"windwall", "owner": user, "ability": ability, "cells": wall, "ticks": n})
			log_message.emit("The storm stands up into a wall of wind")
		&"drift":   # it bursts into smoke on its tile and the 8 round it, at once
			for c: Vector2i in _square(Vector2i(o["cell"]), 1):
				if grid.has_tile(c) and not grid.walls.has(c) and field.surface_at(c) in [&"", &"smoke"]:
					field.tiles[c] = {"id": &"smoke", "ticks": n}
			_storm_consume(o)
			log_message.emit("The storm bursts into a bank of smoke")
		&"clear":   # it blows out at once, clearing every tile within `n`
			o["clear"] = n
			_storm_clear(o)
			_storm_consume(o)
			log_message.emit("The storm blows out, clearing the air")
		&"cage":   # it closes into a cage on the unit on or beside it: it can't walk out for `n` Pulses
			var caught := _storm_cage_target(o, user)
			_storm_consume(o)
			caught.item_state[&"wind_caged"] = true
			board_objects.append({"kind": &"windcage", "owner": user, "ability": ability, "unit": caught, "ticks": n * Tuning.PULSE_TICKS})
			log_message.emit("The storm closes into a cage round %s" % caught.unit_name)
		&"counterspin":
			o["spin"] = -int(o["spin"])
			o["extra"] = n
		&"anchor":
			o["anchor"] = n
		&"hold":   # it stills into dead air on its tile and the 8 round it for `n` Pulses
			var still: Array = _square(Vector2i(o["cell"]), 1).filter(func(c: Vector2i) -> bool: return grid.has_tile(c) and not grid.walls.has(c))
			_storm_consume(o)
			board_objects.append({"kind": &"deadair", "owner": user, "ability": ability, "cells": still, "ticks": n * Tuning.PULSE_TICKS})
			log_message.emit("The storm stills into dead air")
		&"veer":
			o["dir"] = dir
			o["eye"] = null   # turned off its ring, it goes straight again
		&"surf":   # it becomes a wave under the ally: carried along its way at once, up to SURF_TILES, then it strikes
			var way: Vector2i = Vector2i(o["dir"]) if Vector2i(o["dir"]) != Vector2i.ZERO else Vector2i(1, 0)
			var ride := {"unit": rider, "bonus": n, "ridden": 0}
			var c: Vector2i = Vector2i(o["cell"])
			_storm_consume(o)
			for _k in SURF_TILES:
				if c != rider.cell and not _free_tile(c):
					break
				if c != rider.cell:
					rider.cell = c
					rider.height = _height_of(rider)
					unit_stepped.emit(rider, c)
					ride["ridden"] = int(ride["ridden"]) + 1
				c += way
			_sync_follow_casts(rider)
			_enter_ground(rider)
			_surf_strike(ride)
	field.revision += 1
	_ground_changed()
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	if user.reacting:
		_reaction_acted = true
		_reaction_over.emit()
	return true

## The storm of `user`'s side standing on `cell`, or {}. `moving_only` passes Hurricanes by.
func _storm_at(user: Unit, cell: Vector2i, moving_only: bool) -> Dictionary:
	for o: Dictionary in board_objects:
		if o["kind"] != &"storm" or (o["owner"] as Unit).side != user.side or (moving_only and o["sk"] == &"hurricane"):
			continue
		if storm_cells(o).has(cell):
			return o
	return {}

## Surf: the moving storm of `user`'s side with a tile on or next to `rider`, the nearest first.
func _storm_beside(user: Unit, rider: Unit) -> Dictionary:
	for o: Dictionary in board_objects:
		if o["kind"] != &"storm" or (o["owner"] as Unit).side != user.side or o["sk"] == &"hurricane":
			continue
		for c: Vector2i in storm_cells(o):
			if Grid.distance(c, rider.cell) <= 1:
				return o
	return {}

## The tiles a storm stands on now.
func storm_cells(o: Dictionary) -> Array:
	var out: Array = []
	var caged: Unit = o["caged"]
	if caged != null:
		out = [caged.cell]
	else:
		match o["sk"]:
			&"hurricane":
				out = _square(o["cell"], int(o["r"])).filter(func(c: Vector2i) -> bool: return Grid.distance(c, o["cell"]) <= int(o["r"]))
			&"tornado":
				out = _plus_cells(o["cell"])
			&"gust":
				out = [o["cell"]]
			&"orbit_guard":
				out = [(o["owner"] as Unit).cell + RING8[int(o["idx"])]]
			&"front":
				var dir: Vector2i = o["dir"]
				var across := Vector2i(-dir.y, dir.x)
				for k in range(-2, 3):
					out.append(o["cell"] + across * k)
			&"convergence":   # each line shows as far as it has blown
				for path: Array in o["paths"]:
					var shown := ceili(path.size() * float(int(o["t"]) + 1) / CONVERGE_TICKS)
					out.append_array(path.slice(0, mini(shown, path.size())))
	return out.filter(func(c: Vector2i) -> bool: return grid.has_tile(c))

## Where a rider stands on a storm: a Tornado's eye, a gust's tile, the middle of a Gust Front, Orbit Guard's tile.
func _storm_lead(o: Dictionary) -> Vector2i:
	match o["sk"]:
		&"tornado", &"gust", &"front":
			return o["cell"]
		&"orbit_guard":
			return storm_cells(o)[0] if not storm_cells(o).is_empty() else Vector2i(-999, -999)
	return Vector2i(-999, -999)

## Convergence: a line from `a` that bends `deg` off the line to `b` and meets it at `b`.
func _converge_path(a: Vector2i, b: Vector2i, deg: float) -> Array:
	var v := Vector2(b - a)
	var bend_f := Vector2(a) + v.rotated(deg_to_rad(deg)) * (0.5 / cos(deg_to_rad(deg)))
	var bend := Vector2i(roundi(bend_f.x), roundi(bend_f.y))
	var out: Array = []
	for c: Vector2i in SpellGeo.line(a, bend) + SpellGeo.line(bend, b):
		if c != a and not out.has(c):
			out.append(c)
	return out

## Every tick: a storm grows, steps, circles or bursts on its own clock. Hold stops the clock.
func _storm_tick(o: Dictionary) -> void:
	if int(o["hold"]) > 0:
		o["hold"] = int(o["hold"]) - 1
		return
	match o["sk"]:
		&"convergence":
			o["t"] = int(o["t"]) + 1
			if int(o["t"]) >= CONVERGE_TICKS:
				_converge_burst(o)
				_storm_end(o)
			return
		&"hurricane":
			o["t"] = int(o["t"]) + 1
			if int(o["t"]) % STORM_EVERY == 0:
				o["r"] = mini(int(o["r"]) + 1, HURRICANE_MAX_R)
				for c: Vector2i in storm_cells(o):
					_storm_hit(o, unit_at(c))
			if int(o["t"]) >= HURRICANE_TICKS:
				_storm_end(o)
			return
	o["next"] = int(o["next"]) - 1
	if int(o["next"]) > 0:
		return
	o["next"] = o["every"]
	if o["caged"] != null:
		_cage_pulse(o)
		return
	_storm_step(o)

## A moving storm's step: on along its way (a Tornado on Orbit round its Hurricane), hitting what it moves over.
func _storm_step(o: Dictionary) -> void:
	var spin := int(o["spin"])
	match o["sk"]:
		&"tornado":
			var eye: Variant = o["eye"]
			if eye != null and board_objects.has(eye):
				o["cell"] = _orbit_next(o)
			else:
				o["eye"] = null
				o["cell"] = o["cell"] + o["dir"]
			o["left"] = int(o["left"]) - 1
			if not grid.has_tile(o["cell"]):
				_storm_end(o)
				return
			for c: Vector2i in storm_cells(o):
				_storm_hit(o, unit_at(c))
		&"gust":
			o["cell"] = o["cell"] + o["dir"]
			o["left"] = int(o["left"]) - 1
			if not _open(o["cell"]):
				_storm_end(o)
				return
			_storm_hit(o, unit_at(o["cell"]))
		&"orbit_guard":
			o["idx"] = posmod(int(o["idx"]) + spin, RING8.size())
			o["left"] = int(o["left"]) - 1
			for c: Vector2i in storm_cells(o):
				_storm_hit(o, unit_at(c))
		&"front":   # it pushes everyone on it, then moves on itself
			var push: Vector2i = o["dir"] * spin
			for c: Vector2i in storm_cells(o):
				var u := unit_at(c)
				if u != null and u != o["owner"] and not _riding(o, u) and not WeaponVariants.unpushable(u):
					if int(o["anchor"]) > 0:
						u.add_status(Tuning.STATUS_ROOTED, int(o["anchor"]))
					else:
						_slide(u, push, 1 + int(o["extra"]), o["owner"])
			o["cell"] = o["cell"] + o["dir"]
			o["left"] = int(o["left"]) - 1
	if not board_objects.has(o):
		return
	_storm_after_step(o)
	if int(o["left"]) <= 0:
		_storm_end(o)

## What a storm's Field and Effect skills do after each of its steps: smoke, a clean sweep, its riders carried on.
func _storm_after_step(o: Dictionary) -> void:
	if int(o["drift"]) > 0 and _storm_lead(o).x != -999:
		for c: Vector2i in _plus_cells(_storm_lead(o)):
			if grid.has_tile(c) and not grid.walls.has(c) and field.surface_at(c) in [&"", &"smoke"]:
				field.tiles[c] = {"id": &"smoke", "ticks": int(o["drift"])}
		field.revision += 1
	if int(o["clear"]) >= 0:
		_storm_clear(o)
	for r: Dictionary in o["riders"]:
		var u: Unit = r["unit"]
		var lead := _storm_lead(o)
		if u.is_alive() and lead.x != -999 and lead != u.cell and _free_tile(lead):
			u.cell = lead
			u.height = _height_of(u)
			unit_stepped.emit(u, u.cell)
			_sync_follow_casts(u)
			_enter_ground(u)
			r["ridden"] = int(r["ridden"]) + 1
	_ground_changed()

## Clear the Air: smoke, Rubble and Worked Ground off the storm's tiles (and `clear` tiles round them); Concealed and Lurking off
## the units there. Stone and walls stay.
func _storm_clear(o: Dictionary) -> void:
	var width := int(o["clear"])
	for c0: Vector2i in storm_cells(o):
		for c: Vector2i in _square(c0, width):
			if Grid.distance(c, c0) > width:
				continue
			if field.surface_at(c) in [&"smoke", &"rubble", &"worked"]:
				field.tiles.erase(c)
			var u := unit_at(c)
			if u != null:
				u.statuses.erase(Tuning.STATUS_CONCEALED)
				u.statuses.erase(Tuning.STATUS_LURKING)
	field.revision += 1

## One unit meets a storm: its damage (or Anchor's Rooted), Cage's catch, a Rolling Gust's nudge on. The caster and riders are
## passed by; a gust meets each unit once.
func _storm_hit(o: Dictionary, u: Unit) -> void:
	if u == null or not u.is_alive() or u == o["owner"] or _riding(o, u) or u.has_status(Tuning.STATUS_BURROWED):
		return
	if bool(o["once"]) and (o["hit"] as Dictionary).has(u):
		return
	(o["hit"] as Dictionary)[u] = true
	object_struck.emit(o, u)   # visual only: CombatDirector blows the storm's wind into it
	if int(o["clear"]) >= 0:   # Clear the Air: blown out of hiding before it is pushed on
		u.statuses.erase(Tuning.STATUS_CONCEALED)
		u.statuses.erase(Tuning.STATUS_LURKING)
	if int(o["cage"]) > 0 and o["caged"] == null and o["sk"] != &"hurricane":
		o["caged"] = u
		o["cage_left"] = o["cage"]
		o["next"] = Tuning.PULSE_TICKS
		log_message.emit("The wind cages %s" % u.unit_name)
	if int(o["anchor"]) > 0:
		u.add_status(Tuning.STATUS_ROOTED, int(o["anchor"]))
		log_message.emit("%s is Rooted by the wind" % u.unit_name)
		return
	if o["dice"] != "":
		var owner: Unit = o["owner"]
		_apply_damage(owner, u, Rules.roll_dice(rng, o["dice"]), {}, Ability.DamageType.MAGICAL)
	if bool(o["nudges"]) and o["caged"] != u and u.is_alive() and not WeaponVariants.unpushable(u):   # a caged unit holds the storm, not pushed on
		_slide(u, Vector2i(o["dir"]) * int(o["spin"]), 1 + int(o["extra"]), o["owner"])

func _riding(o: Dictionary, u: Unit) -> bool:
	return (o["riders"] as Array).any(func(r: Dictionary) -> bool: return r["unit"] == u)

## Cage: the storm circles its unit; each Pulse every unit within CAGE_REACH is pulled a tile toward it (pushed after Counterspin).
func _cage_pulse(o: Dictionary) -> void:
	var v: Unit = o["caged"]
	if v == null or not v.is_alive():
		_storm_end(o)
		return
	var near: Array = units.filter(func(u: Unit) -> bool: return u.is_alive() and u != v and u != o["owner"] and Grid.distance(u.cell, v.cell) <= CAGE_REACH)
	near.sort_custom(func(a: Unit, b: Unit) -> bool: return Grid.distance(a.cell, v.cell) < Grid.distance(b.cell, v.cell))
	for u: Unit in near:
		if not WeaponVariants.unpushable(u):
			_slide(u, _axis_dir(u.cell, v.cell) * int(o["spin"]), 1 + int(o["extra"]), o["owner"])
	o["cage_left"] = int(o["cage_left"]) - 1
	if int(o["cage_left"]) <= 0:
		_storm_end(o)

## Convergence lands: every unit within 1 of the tile is pushed `push` tiles away from it (the one on it along the caster's
## line). After Counterspin it pulls instead: every unit within `push` comes that far toward it.
func _converge_burst(o: Dictionary) -> void:
	var c: Vector2i = o["cell"]
	var n := int(o["push"]) + int(o["extra"])
	var owner: Unit = o["owner"]
	var reach := 1 if int(o["spin"]) > 0 else n
	var near: Array = units.filter(func(u: Unit) -> bool: return u.is_alive() and u != owner and Grid.distance(u.cell, c) <= reach)
	near.sort_custom(func(a: Unit, b: Unit) -> bool: return Grid.distance(a.cell, c) > Grid.distance(b.cell, c) if int(o["spin"]) > 0 else Grid.distance(a.cell, c) < Grid.distance(b.cell, c))
	for u: Unit in near:
		if WeaponVariants.unpushable(u):
			continue
		if int(o["anchor"]) > 0:
			u.add_status(Tuning.STATUS_ROOTED, int(o["anchor"]))
			continue
		var away := _axis_dir(c, u.cell) if u.cell != c else _axis_dir(owner.cell, c)
		if away == Vector2i.ZERO:
			away = Vector2i(1, 0)
		if int(o["spin"]) > 0:
			_slide(u, away, n, owner)
		else:
			_slide(u, -away, mini(n, Grid.distance(u.cell, c) - 1), owner)
	log_message.emit("%s's Convergence bursts" % owner.unit_name)

## Orbit: the Tornado's next tile on the ring `orbit_r` round its Hurricane, clockwise (the other way after Counterspin).
func _orbit_next(o: Dictionary) -> Vector2i:
	var eye: Vector2i = (o["eye"] as Dictionary)["cell"]
	var here := Vector2(Vector2i(o["cell"]) - eye).angle()
	var best: Vector2i = o["cell"]
	var best_d := INF
	for c: Vector2i in _ring(eye, int(o["orbit_r"])):
		var d := fposmod((Vector2(c - eye).angle() - here) * float(int(o["spin"])), TAU)
		if d > 0.001 and d < best_d:
			best_d = d
			best = c
	return best

## Surf: how far the wave carries its rider.
const SURF_TILES := 4

## A Bound skill uses the storm up: it is gone at once, with no riders to let off.
func _storm_consume(o: Dictionary) -> void:
	board_objects.erase(o)
	field.revision += 1

## Cage: the unit on the storm's tiles, else the one beside them nearest its middle (never its caster), or null.
func _storm_cage_target(o: Dictionary, user: Unit) -> Unit:
	var best: Unit = null
	for u: Unit in units:
		if not u.is_alive() or u == user:
			continue
		var near := false
		for c: Vector2i in storm_cells(o):
			if Grid.distance(c, u.cell) <= 1:
				near = true
				break
		if near and (best == null or Grid.distance(u.cell, o["cell"]) < Grid.distance(best.cell, o["cell"])):
			best = u
	return best

## Wind Wall's wall, Hold's dead air, Cage's cage: they count down, and the cage lets its unit go.
func _tick_wind_object(o: Dictionary) -> void:
	o["ticks"] = int(o["ticks"]) - 1
	if int(o["ticks"]) > 0:
		return
	board_objects.erase(o)
	if o["kind"] == &"windcage":
		var u: Unit = o["unit"]
		u.item_state.erase(&"wind_caged")
		log_message.emit("The wind lets %s go" % u.unit_name)
	field.revision += 1

## Hold: a unit in dead air can't be pushed or pulled.
func _in_dead_air(u: Unit) -> bool:
	return board_objects.any(func(o: Dictionary) -> bool: return o["kind"] == &"deadair" and (o["cells"] as Array).has(u.cell))

## A storm ends: its riders get off and strike.
func _storm_end(o: Dictionary) -> void:
	if not board_objects.has(o):
		return
	board_objects.erase(o)
	for r: Dictionary in o["riders"]:
		_surf_strike(r)
	field.revision += 1
	_ground_changed()

## Surf: the rider's free attack on the nearest enemy it can reach, plus its bonus for every tile ridden.
func _surf_strike(r: Dictionary) -> void:
	var u: Unit = r["unit"]
	if not u.is_alive() or u.is_down() or state == State.ENDED:
		return
	var w := u.weapon_for(null)
	var attack: Ability = w.ability if w != null else _melee_ability(u)
	if attack == null:
		return
	var foes: Array = units.filter(func(e: Unit) -> bool: return e.is_alive() and e.side != u.side and Rules.legal_aim(u, attack, u.cell, e.cell, true))
	if foes.is_empty():
		log_message.emit("%s rides the wind but finds nobody to strike" % u.unit_name)
		return
	foes.sort_custom(func(a: Unit, b: Unit) -> bool: return Grid.distance(a.cell, u.cell) < Grid.distance(b.cell, u.cell))
	var e: Unit = foes[0]
	var hp := e.hp
	log_message.emit("%s leaps off the wind at %s" % [u.unit_name, e.unit_name])
	_resolve(u, attack, [e], e.cell, "surf")
	var bonus := int(r["bonus"]) * int(r["ridden"])
	if bonus > 0 and e.is_alive() and e.hp < hp:
		_apply_damage(u, e, bonus, {}, attack.damage_type)   # Surf: + its bonus a tile ridden, on a hit
	check_end()

## Wind Wall: a storm with a screen stands strictly between two tiles (its tiles and `screen` tiles round them), so a ranged
## attack through it has Disadvantage. A held storm doesn't move, so it screens nothing.
func _storm_screen_between(from: Vector2i, to: Vector2i) -> bool:
	if from == to:
		return false
	var line := SpellGeo.line(from, to)
	for o: Dictionary in board_objects:   # Wind Wall's wall between them; Hold's dead air round the attacker
		if o["kind"] == &"deadair" and (o["cells"] as Array).has(from):
			return true
		if o["kind"] == &"windwall" and line.any(func(c: Vector2i) -> bool: return c != from and c != to and (o["cells"] as Array).has(c)):
			return true
	for o: Dictionary in board_objects:
		if o["kind"] != &"storm" or int(o["screen"]) < 0 or int(o["hold"]) > 0:
			continue
		for c0: Vector2i in storm_cells(o):
			for c: Vector2i in line:
				if c != from and c != to and Grid.distance(c, c0) <= int(o["screen"]):
					return true
	return false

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
	var tiles := int(ability.get("carom_tiles") if ability.get("carom_tiles") != null else 0)
	if tiles > 0:   # Carom: a line that bounces, every unit on it once
		for c: Vector2i in carom_path(user.cell, dir8(Grid.offset(cell, user.cell)), tiles, int(ability.get("carom_bounces"))):
			var u := unit_at(c)
			if u != null and u != user and not out.has(u):
				out.append(u)
		return out
	if int(ability.get("path_leg") if ability.get("path_leg") != null else 0) > 0:   # Trident, Winding Bolt: the drawn path
		for c: Vector2i in bolt_path(user, ability, cell):
			var u := unit_at(c)
			if u != null and u != user and not out.has(u):
				out.append(u)
				if ability.get("path_first") == true:
					break
		return out
	var depth := int(ability.get("fork_depth") if ability.get("fork_depth") != null else 0)
	if depth > 0:   # Forked Lightning: the target, then a fan behind it, away from the caster
		var t := unit_at(cell)
		if t == null or t == user:
			return out
		out.append(t)
		var d := dir8(Grid.offset(cell, user.cell))
		var across := Vector2i(-d.y, d.x)
		for k in range(1, depth + 1):
			for j in range(-mini(k, 2), mini(k, 2) + 1):   # 3 wide, then 5, never wider
				var u := unit_at(cell + d * k + across * j)
				if u != null and u != user and not out.has(u):
					out.append(u)
		return out
	if float(ability.get("rebound_share") if ability.get("rebound_share") != null else 0.0) > 0.0:   # Rebound: the target, then the first unit past its exit
		var t := unit_at(cell)
		if t == null or t == user:
			return out
		out.append(t)
		var exit := rebound_exit(user, cell)
		var c := cell
		for _i in Tuning.REBOUND_TILES:
			c += exit
			if _bolt_blocked(c):
				break
			var u := unit_at(c)
			if u != null and u != user:   # never you: it flies past
				out.append(u)
				break
		return out
	var clap := int(ability.get("clap_reach") if ability.get("clap_reach") != null else 0)
	if clap > 0:   # Thunderclap: the locked unit, then every other unit within its reach
		var t := unit_at(cell)
		if t == null:
			return out
		out.append(t)
		for u: Unit in units:
			if u.is_alive() and u != t and u != user and Grid.distance(u.cell, t.cell) <= clap:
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

## After a skill: the other archetypes' after-steps.
func _after_thunder(user: Unit, ability: Ability, victims: Array) -> void:
	_after_frost(user, ability, victims)
	_after_fire(user, ability, victims)
	_after_mend(user, ability, victims)
	_after_thorn(user, ability, victims)
	_mirror_burst(user, ability, _aim_cell)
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

## Thunder Orb, Rolling Thunder, Storm Cell, Live Wire, Picket Line (and Ice Block): put their object on the board.
func _use_board_skill(user: Unit, ability: Ability, cell: Vector2i, tier: int) -> bool:
	if not Rules.legal_aim(user, ability, user.cell, cell):
		log_message.emit("Out of range")
		return false
	var kind: StringName = ability.get("board_object")
	var o := {"kind": kind, "owner": user, "ability": ability, "dice": String(ability.get("object_dice")), "ticks": int(ability.get("object_ticks"))}
	var d := Grid.offset(cell, user.cell)
	var straight := d != Vector2i.ZERO and (d.x == 0 or d.y == 0)
	match kind:
		&"orb", &"roll":
			if not straight:
				log_message.emit("Aim in a straight line")
				return false
			o["dir"] = d.clampi(-1, 1)
		&"cell":
			if unit_at(cell) == null:
				log_message.emit("Aim at a unit's tile")
				return false
		&"wire":
			if unit_at(cell) == null or unit_at(cell).side == user.side:
				log_message.emit("Wire an enemy")
				return false
		&"picket":
			var a := unit_at(cell)
			var b := unit_at(cell + _aim_dir)
			if a == null or a.side != user.side or b == null or b == a or b.side != user.side:
				log_message.emit("Aim at an ally, then a second ally")
				return false
			if Grid.distance(a.cell, b.cell) > Tuning.PICKET_REACH:
				log_message.emit("The second ally must be within %d of the first" % Tuning.PICKET_REACH)
				return false
			o["a"] = a
			o["b"] = b
		&"block":
			if not _free_tile(cell):
				log_message.emit("No free tile there")
				return false
	user.spend(ability, tier)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	action_executed.emit(user, ability, cell, [], "")   # its cast plays (CombatDirector); what it leaves on the board is drawn as it stands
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
					o["out"] = true   # CombatDirector: the orb going out, not its return
					object_struck.emit(o, u)
					o.erase("out")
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
		&"cell", &"wire":   # channeled: using another skill lets it go
			_end_channel(user, "")
			o["cell"] = cell
			o["next"] = Tuning.PULSE_TICKS
			if kind == &"wire":
				o["links"] = [unit_at(cell)]
				o["end"] = String(ability.get("wire_end"))
			board_objects.append(o)
			channels[user] = []
		&"picket":
			o["cell"] = cell
			board_objects.append(o)
		&"roll":
			o["cell"] = user.cell + o["dir"]
			o["next"] = 3   # it lands on the first tile after 3 ticks
			board_objects.append(o)
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true

## One hit from a board object, lightning: Insulated units are passed by. -> the HP it took.
func _object_hit(o: Dictionary, u: Unit, dice := "") -> int:
	if u == null or not u.is_alive() or u.has_status(Tuning.STATUS_INSULATED) or u.has_status(Tuning.STATUS_BURROWED):
		return 0
	var owner: Unit = o["owner"]
	var before := u.hp
	object_struck.emit(o, u)
	_apply_damage(owner, u, Rules.roll_dice(rng, dice if dice != "" else String(o["dice"])), {}, Ability.DamageType.MAGICAL)
	var dealt := maxi(before - u.hp, 0)
	if dealt > 0 and u.is_alive() and u.status_in(&"reverb") != &"":
		_reverb_ring(owner, u, dealt)
	return dealt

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
			&"cell", &"wire", &"picket", &"ring", &"burst":
				_tick_thunder_object(o)
			&"prey", &"barbed":
				_tick_ranger_object(o)
			&"aura_orb", &"nova_orb":
				_tick_orb(o)
			&"seed", &"beam", &"taproot", &"sap":
				_tick_verdant_object(o)
			&"held":
				o["t"] = int(o["t"]) + 1
			&"frost_channel":
				_frost_channel_tick(o)
			&"seq", &"boulder", &"wallmove", &"seesaw", &"dive", &"slide", &"tunnel", &"sand", &"ride":
				_tick_tremor_object(o)
			&"storm":
				_storm_tick(o)
			&"windwall", &"deadair", &"windcage":
				_tick_wind_object(o)
			&"wildfire", &"tremor":
				o["next"] -= 1
				if o["next"] <= 0:
					o["next"] = Tuning.PULSE_TICKS
					if o["kind"] == &"tremor":
						_tremor_pulse(o)
					else:
						_wildfire(o)
			&"roll":
				o["next"] -= 1
				if o["next"] <= 0:
					var c: Vector2i = o["cell"]
					if not grid.has_tile(c) or grid.walls.has(c) or o["ticks"] <= 0:
						board_objects.erase(o)
						continue
					o["landed"] = true   # visual only: CombatDirector draws a cloud until it lands, a ball after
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

## A unit's turn starts: Picket Lines of its enemies strike every unit on their line.
func _objects_on_turn(unit: Unit) -> void:
	for o: Dictionary in board_objects.duplicate():
		if o["kind"] != &"picket" or (o["owner"] as Unit).side == unit.side or not board_objects.has(o):
			continue
		if _picket_snapped(o):
			continue
		for c: Vector2i in picket_cells(o):
			_object_hit(o, unit_at(c))

# --- Thunderer rework (docs/decisions/combat/2026-11-15-thunderer-rework.md) -------------------

## Trident's and Winding Bolt's drawn path: the view sets the ends of its legs before the use; empty = aim straight at the tile.
var aim_path: Array = []

## The nearest of the 8 directions (4 grid lines, 4 diagonals) to `d`; ZERO for ZERO.
static func dir8(d: Vector2i) -> Vector2i:
	if d == Vector2i.ZERO:
		return d
	if absi(d.x) >= 2 * absi(d.y):
		return Vector2i(signi(d.x), 0)
	if absi(d.y) >= 2 * absi(d.x):
		return Vector2i(0, signi(d.y))
	return Vector2i(signi(d.x), signi(d.y))

## A bolt can't pass a wall or leave the map.
func _bolt_blocked(c: Vector2i) -> bool:
	return not grid.has_tile(c) or grid.walls.has(c)

## Carom's tiles from `from` going `d`: it bounces off walls and the map edge, at most `bounces` times, `tiles` in all.
func carom_path(from: Vector2i, d: Vector2i, tiles: int, bounces: int) -> Array:
	var path: Array = []
	if d == Vector2i.ZERO:
		return path
	var c := from
	var left := bounces
	while path.size() < tiles:
		if _bolt_blocked(c + d):
			if left <= 0:
				break
			left -= 1
			if d.x != 0 and d.y != 0:   # a diagonal flips the side it meets; a corner sends it back
				var bx := _bolt_blocked(c + Vector2i(d.x, 0))
				var by := _bolt_blocked(c + Vector2i(0, d.y))
				if not bx and not by:
					d = -d
				else:
					d = Vector2i(-d.x if bx else d.x, -d.y if by else d.y)
			else:
				d = -d
			if _bolt_blocked(c + d):
				break
		c += d
		path.append(c)
	return path

## One leg of a drawn path from `a` to `b`: straight in one of 8 directions, at most `most` tiles, through no wall.
## -> its tiles past `a`, or [] when it isn't a legal leg.
func path_leg_cells(a: Vector2i, b: Vector2i, most: int) -> Array:
	var d := b - a
	if d == Vector2i.ZERO or not (d.x == 0 or d.y == 0 or absi(d.x) == absi(d.y)) or maxi(absi(d.x), absi(d.y)) > most:
		return []
	var step := d.clampi(-1, 1)
	var out: Array = []
	var c := a
	while c != b:
		c += step
		if _bolt_blocked(c):
			return []
		out.append(c)
	return out

## The tiles of Trident's or Winding Bolt's path. With aim_path (the leg ends the player clicked) it is that path, or []
## when a leg breaks the rules. Without it (the AI, a forecast before the clicks) it routes itself toward `cell`, a leg at a time.
func bolt_path(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	var most := int(ability.get("path_leg"))
	var out: Array = []
	var at := user.cell
	if not aim_path.is_empty():
		for p: Vector2i in aim_path:
			var leg := path_leg_cells(at, p, most)
			if leg.is_empty():
				return []
			out.append_array(leg)
			at = p
		return out
	for _leg in Tuning.PATH_LEGS:
		var d := dir8(Grid.offset(cell, at))
		if d == Vector2i.ZERO:
			break
		for _i in most:
			if at == cell or _bolt_blocked(at + d):
				break
			at += d
			out.append(at)
	return out

## Rebound's exit from the target at `cell`: the second click's side (left, right or straight on past it), else straight on.
func rebound_exit(user: Unit, cell: Vector2i) -> Vector2i:
	var ahead := dir8(Grid.offset(cell, user.cell))
	var pick := dir8(_aim_dir)
	if pick != Vector2i.ZERO and pick in [ahead, Vector2i(-ahead.y, ahead.x), Vector2i(ahead.y, -ahead.x)]:
		return pick
	return ahead

## Picket Line's tiles: those on the line between its two allies, not their own.
func picket_cells(o: Dictionary) -> Array:
	var a: Unit = o["a"]
	var b: Unit = o["b"]
	return SpellGeo.line(a.cell, b.cell).filter(func(c: Vector2i) -> bool: return c != a.cell and c != b.cell)

## Picket Line snaps when an end falls or they stand too far apart. -> true when it snapped (it is gone).
func _picket_snapped(o: Dictionary) -> bool:
	var a: Unit = o["a"]
	var b: Unit = o["b"]
	if a.is_alive() and b.is_alive() and Grid.distance(a.cell, b.cell) <= Tuning.PICKET_SNAP:
		return false
	board_objects.erase(o)
	log_message.emit("%s's Picket Line snaps" % (o["owner"] as Unit).unit_name)
	return true

## Every tick: Storm Cell's and Live Wire's Pulses, Picket Line's life, Reverb's ring and Thunderclap's burst counting down.
func _tick_thunder_object(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	o["ticks"] = int(o["ticks"]) - 1
	match o["kind"]:
		&"cell", &"wire":
			o["next"] = int(o["next"]) - 1
			if int(o["next"]) <= 0:
				o["next"] = Tuning.PULSE_TICKS
				if o["kind"] == &"cell":
					_cell_bolt(o)
				else:
					_wire_pulse(o)
			if board_objects.has(o) and int(o["ticks"]) <= 0:
				if o["kind"] == &"wire":
					_wire_end(o)
				board_objects.erase(o)
				channels.erase(owner)
		&"picket":
			if not _picket_snapped(o) and int(o["ticks"]) <= 0:
				board_objects.erase(o)
		&"ring":   # Reverb: the hit rings again, building no stacks and ringing no further
			if int(o["ticks"]) <= 0:
				board_objects.erase(o)
				var v: Unit = o["unit"]
				if v.is_alive():
					log_message.emit("%s's hit rings again on %s" % [owner.unit_name, v.unit_name])
					_apply_damage(owner, v, int(o["amount"]), {"burden": true, "ring": true}, Ability.DamageType.MAGICAL)
		&"burst":   # Thunderclap's Conductive enemy bursts: not lightning, so it rings nothing
			if int(o["ticks"]) <= 0:
				board_objects.erase(o)
				var v: Unit = o["unit"]
				log_message.emit("%s bursts" % v.unit_name)
				for u: Unit in units.duplicate():
					if u != v and u.is_alive() and not u.has_status(Tuning.STATUS_BURROWED) and Grid.distance(u.cell, v.cell) <= 1:
						_apply_damage(owner, u, Rules.roll_dice(rng, String(o["dice"])), {}, Ability.DamageType.MAGICAL)

## Storm Cell: a bolt falls on the unit nearest the mark within 2 of it, allies too, never the caster.
func _cell_bolt(o: Dictionary) -> void:
	var best: Unit = null
	for u: Unit in units:
		if u == o["owner"] or not u.is_alive() or u.has_status(Tuning.STATUS_BURROWED):
			continue
		var d := Grid.distance(u.cell, o["cell"])
		if d <= Tuning.STORM_CELL_REACH and (best == null or d < Grid.distance(best.cell, o["cell"])):
			best = u
	if best != null:
		log_message.emit("A bolt falls from %s's Storm Cell" % (o["owner"] as Unit).unit_name)
		_object_hit(o, best)

## Live Wire's Pulse: it grows a link to the nearest unwired unit within 2 of the last, then every link takes the hit.
## It snaps when a link stands too far from the caster.
func _wire_pulse(o: Dictionary) -> void:
	var owner: Unit = o["owner"]
	var links: Array = (o["links"] as Array).filter(func(u: Unit) -> bool: return u.is_alive())
	if links.is_empty():
		board_objects.erase(o)
		channels.erase(owner)
		return
	var last: Unit = links[-1]
	var next: Unit = null
	for u: Unit in units:
		if u == owner or not u.is_alive() or links.has(u) or u.has_status(Tuning.STATUS_BURROWED):
			continue
		var d := Grid.distance(u.cell, last.cell)
		if d <= Tuning.WIRE_REACH and (next == null or d < Grid.distance(next.cell, last.cell)):
			next = u
	if next != null:
		links.append(next)
	o["links"] = links
	for u: Unit in links:
		if Grid.distance(u.cell, owner.cell) > Tuning.WIRE_SNAP:
			board_objects.erase(o)
			channels.erase(owner)
			log_message.emit("%s's Live Wire snaps" % owner.unit_name)
			return
	for u: Unit in links.duplicate():
		_object_hit(o, u)

## Live Wire ends: the last link takes the big hit; if it lands, the skill's cooldown is 1 turn shorter, once.
func _wire_end(o: Dictionary) -> void:
	if o.get("ended", false):
		return
	o["ended"] = true
	var owner: Unit = o["owner"]
	var links: Array = (o["links"] as Array).filter(func(u: Unit) -> bool: return u.is_alive())
	if links.is_empty() or not owner.is_alive():
		return
	log_message.emit("%s's Live Wire ends on %s" % [owner.unit_name, (links[-1] as Unit).unit_name])
	if _object_hit(o, links[-1], String(o["end"])) > 0:
		var key := Unit.root_of(o["ability"])
		if owner.cooldowns.has(key):
			owner.cooldowns[key] = int(owner.cooldowns[key]) - 1
			if int(owner.cooldowns[key]) <= 0:
				owner.cooldowns.erase(key)

## Reverb: the next lightning hit on it rings again later for a share, and the status goes.
func _reverb_ring(attacker: Unit, v: Unit, dealt: int) -> void:
	var id := v.status_in(&"reverb")
	v.statuses.erase(id)
	var amount := roundi(dealt * float(Tuning.REVERB_SHARE[id]))
	if amount > 0:
		board_objects.append({"kind": &"ring", "owner": attacker, "unit": v, "amount": amount, "ticks": Tuning.REVERB_TICKS})
		log_message.emit("%s's %s will ring in %d ticks" % [v.unit_name, Tuning.status_name(id), Tuning.REVERB_TICKS])

## Thunderclap: each Conductive enemy it struck bursts later.
func _clap_bursts(caster: Unit, ability: Ability, victims: Array) -> void:
	var dice := String(ability.get("clap_burst") if ability.get("clap_burst") != null else "")
	if dice == "":
		return
	for v: Unit in victims:
		if v.is_alive() and v.side != caster.side and v.status_in(&"conductive") != &"":
			board_objects.append({"kind": &"burst", "owner": caster, "unit": v, "dice": dice, "ticks": Tuning.CLAP_BURST_TICKS})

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
	var step := Grid.offset(v.cell, ally.cell)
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
		if element == &"fault" and Tuning.STONE_GROUND.has(field.surface_at(c)):
			continue   # Fault Field leaves stone standing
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
	if ability.get("fault_field") == true:   # Fault Field: anchored, unbreakable but by death, and lost Armor back
		user.item_state[&"fault_field"] = true
		var back := mini(Rules.roll_dice(rng, Tuning.FAULT_ARMOR_DICE), -user.armor_delta)
		if back > 0:
			user.armor_delta += back
			log_message.emit("%s restores %d Armor" % [user.unit_name, back])
	if ability.get("hedge") == true:
		user.item_state[&"hedge"] = true   # Hedge Line: a walk into it ends there
	else:
		user.item_state.erase(&"hedge")
	if ability.get("spreads") == true:   # Wildfire
		board_objects.append({"kind": &"wildfire", "owner": user, "next": Tuning.PULSE_TICKS, "ticks": ticks, "dice": ""})
	_ground_changed()
	log_message.emit("%s channels %s for %d ticks" % [user.unit_name, String(element).capitalize(), ticks])

## The channel ends: its ground goes. `why` = "" stays quiet.
func _end_channel(user: Unit, why: String) -> void:
	if not channels.has(user):
		return
	if why != "loses the channel":
		for o: Dictionary in board_objects.duplicate():
			if o["kind"] == &"wire" and o["owner"] == user:
				_wire_end(o)   # Live Wire: letting it go ends it, and the last link takes the hit
	board_objects = board_objects.filter(func(o: Dictionary) -> bool: return not (((o["kind"] in [&"orb", &"block", &"frost_channel", &"cell", &"wire"]) or o.get("channel", false) or o["kind"] == &"prey") and o["owner"] == user))   # the orb, the blocks, a frost channel, a storm cell, a wire, Stone Storm and Prey Circuit go
	_stone_storm_end(user)
	user.item_state.erase(&"fault_field")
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
		if not u.is_alive() or u.is_down() or ((u.has_status(&"stun") or u.has_status(&"silence")) and not u.item_state.has(&"fault_field")):
			_end_channel(u, "loses the channel")   # Fault Field: only death breaks it
			continue
		var left := false
		for c: Vector2i in channels[u]:
			if field.tiles.has(c):
				left = true
		if not left and not board_objects.any(func(o: Dictionary) -> bool: return (o["kind"] in [&"orb", &"frost_channel", &"cell", &"wire", &"prey"] or o.get("channel", false)) and o["owner"] == u):
			channels.erase(u)
			u.item_state.erase(&"fault_field")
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
			action_executed.emit(user, ability, cell, [], "")   # it plays (CombatDirector); its step waits for it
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
			var back := -other.facing if other.facing != Vector2i.ZERO else Grid.offset(other.cell, user.cell).clampi(-1, 1)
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
	# The move plays (CombatDirector): sent before the leap, so the view still has the unit where it stood. A leap sends no
	# step, so without this the unit stayed drawn on its old tile (owner, 2026-11-16: Vanish "very buggy").
	action_executed.emit(user, ability, cell, [], "")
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
	if board_objects.any(func(o: Dictionary) -> bool: return o["kind"] in [&"orb", &"block", &"aura_orb", &"nova_orb"] and o["cell"] == c):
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
	var d := Grid.offset(v.cell, near.cell)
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
## The last Pivot Throw's swap, for CombatDirector to play (a swap sends no step): {user, foe, user_from, foe_from}. {} = none.
var pivot_swap := {}

func _pivot(user: Unit, v: Unit) -> void:
	if WeaponVariants.unpushable(v) or not _clear_line(user.cell, v.cell):
		return   # a straight, clear line only
	pivot_swap = {"user": user, "foe": v, "user_from": user.cell, "foe_from": v.cell}
	var a := user.cell
	user.cell = v.cell
	v.cell = a
	user.height = grid.height_at(user.cell)
	v.height = grid.height_at(v.cell)
	_sync_follow_casts(user)
	_sync_follow_casts(v)
	var away := Grid.offset(v.cell, user.cell)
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
			var fits: bool = (kind == &"ambush" and u.cell + u.facing == step and not channels.has(u)) \
					or (kind == &"backdraft" and own_fire(u).any(func(c: Vector2i) -> bool: return Grid.distance(c, step) == 1))   # Ambush, Glint, Backdraft Jet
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
	if victim.item_state.has(&"riding") and amount > 0:
		amount = roundi(amount * Tuning.SLAB_RIDE_TAKEN)   # Slab Ride: the rider takes half
	if victim.has_status(Tuning.STATUS_ENCASED) and not victim.item_state.has(&"encase_used") and amount > 0 and attacker != null:
		victim.item_state[&"encase_used"] = true   # Encase: this hit does nothing
		log_message.emit("The ice around %s takes the blow" % victim.unit_name)
		amount = 0
	amount = _frost_shell(victim, amount)
	var cut_by := -1
	if damage_type == Ability.DamageType.PHYSICAL and victim.has_status(Tuning.STATUS_HARDWATER) and victim.resist_points(false) > victim.resist_points(true):
		cut_by = Ability.DamageType.MAGICAL   # Hardwater: its Barrier cuts it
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
	var hp_before := victim.hp
	var report := victim.take_damage(amount, damage_type, attacker, taken["no_stacks"], cut_by)
	if victim.has_status(Tuning.STATUS_PHANTOM) and victim.hp > 0 and victim.hp < hp_before:   # Phantom: half of what it lost stays, greyed
		var kept := int(floor(float(hp_before - victim.hp) * Tuning.PHANTOM_SHARE))
		victim.phantom_hp = mini(victim.phantom_hp + kept, victim.max_hp - victim.hp)
	if info.get("fracture_physical", false) and int(report.get("stacks_gained", 0)) > 0:   # Tremor: the stacks are Fracture
		var gained := int(report["stacks_gained"])
		victim.armor_shred_stacks = maxi(victim.armor_shred_stacks - gained, 0)
		victim.fracture_stacks = mini(victim.fracture_stacks + gained, Tuning.MAX_STACKS)
	damage_dealt.emit(attacker, victim, amount, info)
	if amount > 0 and victim.is_alive():
		_parasite_bloom(victim, info)
		if attacker != null and attacker.side != victim.side and not info.get("sprout", false):
			_sprout(attacker, victim)
	if attacker != null and attacker.phantom_hp > 0 and attacker == current and attacker.is_alive() and attacker.side != victim.side and amount > 0:
		var back := _heal_hp(attacker, attacker.phantom_hp)   # the ultimatum: it struck, so the Phantom turns real
		attacker.phantom_hp = 0
		attacker.phantom_armed = false
		if back > 0:
			log_message.emit("%s's Phantom Health becomes real: %d HP" % [attacker.unit_name, back])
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
		victim.phantom_hp = 0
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
	if not unit.is_alive() or not unit.can_afford(Tuning.RESCUE_AP) or ItemEffects.potion_slot(unit) < 0:
		return null
	if rescue_target_from(unit, unit.cell) == null:
		return null
	if _rescue_action == null:
		_rescue_action = Opportunities.Action.new()
		_rescue_action.op = &"rescue"
		_rescue_action.display_name = "Rescue"
		_rescue_action.effect_text = "Uses up a healing potion to stand a Down ally beside you back up at a quarter of their HP."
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
	if ItemEffects.potion_slot(user) < 0:
		return false
	user.spend(action)
	ItemEffects.use_potion(user)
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
	var link: Variant = user.item_state.get(&"kindred_to")
	if gain > 0 and link is Unit and link != v and (link as Unit).is_alive():
		var half := _heal_hp(link, (gain + 1) / 2)   # Heal Link: half, rounded up
		if half > 0:
			log_message.emit("%s shares %d through the link" % [(link as Unit).unit_name, half])
	if ability.get("cleanses") == true:
		for id: StringName in Tuning.BAD_STATUSES:
			v.statuses.erase(id)
	var row := {"unit": v, "amount": 0, "gain": gain, "healed": true, "info": {}, "died": false, "hp_after": v.hp, "report": {}}
	if ability.damage_dice != "":
		log_message.emit("%s heals %s for %d" % [user.unit_name, v.unit_name, gain])
	# An item's heal is a plain Ability, with none of a skill's riders.
	# Armor Up / Barrier Up: Hold Fast, Granite Guard, Wellspout... Earth Mantle is at least half the ally's own Armor.
	var turns := int(ability.get("buff_turns") if ability.get("buff_turns") != null else 0)
	turns = turns if turns > 0 else Tuning.DEFENSE_BUFF_TURNS
	var armor_pts := int(ability.get("armor_buff") if ability.get("armor_buff") != null else 0)
	var share := float(ability.get("armor_buff_share") if ability.get("armor_buff_share") != null else 0.0)
	if share > 0.0:
		armor_pts = maxi(armor_pts, ceili(v.physical_armor * share))
	var barrier_pts := int(ability.get("barrier_buff") if ability.get("barrier_buff") != null else 0)
	if armor_pts > 0:
		v.add_defense_buff(true, armor_pts, turns)
		row["tier_word"] = "+%d ARMOR" % v.defense_buff(true)
		log_message.emit("%s gains +%d Armor" % [v.unit_name, v.defense_buff(true)])
	if barrier_pts > 0:
		v.add_defense_buff(false, barrier_pts, turns)
		row["tier_word"] = "+%d BARRIER" % v.defense_buff(false)
		log_message.emit("%s gains +%d Barrier" % [v.unit_name, v.defense_buff(false)])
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
	var wind := Grid.offset(cell, user.cell).clampi(-1, 1)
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
		&"smoke":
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
