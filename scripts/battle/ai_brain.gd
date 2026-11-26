extends RefCounted
## Scores every move and attack a unit could make and returns the best. Static and pure: Battle._run_ai carries the plan out.
## Fair by construction: it sees what the player sees, uses the forecast's chances, and never draws from a battle's rng.
## Ties go to the first candidate, so the same state gives the same plan. Surfaces join the score in Phase 5.

const Ability = preload("res://scripts/battle/ability.gd")
const AiRoles = preload("res://scripts/battle/ai_roles.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")

const KEEP_AWAY_CAP := 5
const CHARGED_VALUE := 0.6      # a charged ability lands later, and the target can walk away
const ALLY_HIT_COST := 2.0      # an ally caught in an area counts against it at this much per damage
const GROUND_STAND := {&"fire": 8.0, &"brambles": 3.0, &"ice": 2.0, &"water": 1.0, &"oil": 1.0}   # what standing on it costs
const LIT_HOSTILE := 3.0        # per hostile a skill's fire would catch through oil or brambles
const LIT_ALLY := 6.0           # per ally it would catch
const SCENE_ACTION_VALUE := 7.0 # per hostile a scene object's action would hit
const PUSH_INTO := {&"fire": 9.0, &"brambles": 3.0, &"ice": 1.0, &"water": 0.5, &"oil": 1.0}   # shoving a hostile onto it, or an ally: the same against
const PUSH_BLOCKED_VALUE := 2.0 # a hostile with nowhere to go takes the bump
const TIER_VALUE := {3: 10.0, 2: 4.0}   # Unit.StatusTier: what landing it is worth to a skill that consumes stacks
const DOWN_HIT_VALUE := 6.0     # a hit on a Down unit: moderate, below a typical attack on someone who can fight back
const RESCUE_VALUE := 25.0      # standing an ally back up
const HEAL_LOW_BONUS := 8.0     # healing someone below half HP is worth this much more
const HURT_SAFETY_MULT := 3.0   # below half HP, a unit with a ranged ability cares this much more about safety
const APPROACH := 2.0           # per tile from the nearest hostile, when not acting
const ENERGY_GAIN_VALUE := 1.5  # an attack that would make a pip
const RUPTURE_AVERAGE := 4.5    # Tuning.RUPTURE_DICE, on average
const RUPTURE_AVERAGE_BIG := 9.0
const CHALLENGER_FOCUS := 1.5   # Challenger's Mark: a Challenged enemy prefers the unit that Challenged it
const STILL_PER_STACK := 6.0    # per Shred or Fracture stack a Still would keep it from being spent

## -> {cell, ability (null = none), aim, score}
static func plan_turn(battle: Object, unit: Unit) -> Dictionary:
	var w := AiRoles.of(unit)
	var cells: Array[Vector2i] = [unit.cell]
	if not battle.is_charging(unit):
		for c: Vector2i in battle.reachable_cells(unit).keys():
			if c != unit.cell:
				cells.append(c)
	var abilities: Array[Ability] = []
	var suppressed := unit.status_in(&"suppressed") == &"suppressed_3"   # it can't attack this turn
	for a: Ability in unit.abilities:
		if suppressed and a.damage_dice != "" and a.get("heals") != true:
			continue
		if (a.damage_dice != "" or a.item_effect != &"") and not (a is SpellDef) and not (a is Opportunities.Action) and unit.can_use(a):
			abilities.append(a)
	var hostiles := _hostiles(battle, unit)
	var best := {"cell": unit.cell, "ability": null, "aim": unit.cell, "score": -INF}
	# Challenged III: it can attack only its challenger.
	var only: Unit = WeaponVariants.challenger_of(unit) if unit.status_in(&"challenged") == &"challenged_3" else null
	if only == null and unit.grappled_by() != null:
		only = unit.grappled_by()   # Grapple: it can attack only its holder
	var route: Dictionary = battle.grid.reach(unit.cell, unit.walk_budget(), unit.jump, battle.occupied(unit), battle.move_costs_for(unit))
	# With a fight in reach and an instant ready, it keeps a reaction's AP: no idle walk or second action spends it. The first attack still comes first.
	var reserve := unit.reaction_reserve() if not hostiles.is_empty() and _nearest_distance(hostiles, unit.cell) <= unit.threat_tiles() + _best_range(unit) else 0.0
	for cell in cells:
		var pos := position_value(battle, unit, cell, w) - _path_burn(battle, route, unit.cell, cell)
		var idle := pos - float(w.get("approach", APPROACH)) * _nearest_distance(hostiles, cell)
		var left: float = unit.ap - unit.ap_for_tiles(int(route["dist"].get(cell, 0)))   # walking there and acting share one purse
		if idle > best["score"] and (cell == unit.cell or left >= reserve):
			best = {"cell": cell, "ability": null, "aim": cell, "score": idle}
		for base in abilities:
			# A tiered skill: the lowest tier that reaches the aim or drops the target there; a higher tier is never picked for
			# an aim a lower one already does as well (docs/decisions/combat/2026-11-11-skill-tiers-and-tiered-statuses.md).
			var done := {}   # aim -> true when a lower tier reaches it; "kill" -> aims it already drops at
			for a: Ability in _tiers_to_try(unit, base):
				if unit.ap_cost_of(a, _tier(a)) > left:
					continue
				for aim in _aims(battle, unit, a, cell, hostiles):
					if only != null and not battle.victims_at(unit, a, aim).has(only):
						continue
					var kills := _would_kill(battle, unit, a, aim)
					if done.has(aim) and (not kills or done[aim] == true):
						continue
					done[aim] = kills
					if unit.acted and left - unit.ap_cost_of(a, _tier(a)) < reserve and not kills:
						continue
					var value := action_value(battle, unit, cell, a, aim, w)
					if value > 0.0 and value + pos > best["score"]:
						best = {"cell": cell, "ability": a, "aim": aim, "score": value + pos}
		if battle.rescue_flask.is_valid() and left >= battle.Tuning.RESCUE_AP and battle.rescue_flask.call(unit, false):
			var fallen: Unit = battle.rescue_target_from(unit, cell)
			if fallen != null and RESCUE_VALUE + pos > best["score"]:
				best = {"cell": cell, "ability": &"rescue", "aim": fallen.cell, "score": RESCUE_VALUE + pos}
		if battle.beside_opportunity(cell) and left >= Opportunities.AP_COST:
			var scene := _scene_action_plan(battle, unit, cell, hostiles)
			if not scene.is_empty() and float(scene["value"]) + pos > best["score"]:
				best = {"cell": cell, "ability": battle.opportunity["ability"], "aim": scene["aim"], "score": float(scene["value"]) + pos}
	return best

## `base` at Base, then each higher tier `unit` can pay for right now, lowest first. Untiered abilities: just `base`.
static func _tiers_to_try(unit: Unit, base: Ability) -> Array[Ability]:
	var out: Array[Ability] = [base]
	var top := int(base.get("max_tier")) if base is SkillDef else 1
	for t in range(2, top + 1):
		if unit.can_pay_energy(base, t):
			out.append((base as SkillDef).at_tier(t))
	return out

## The status tier a stack payoff would land on `v` now: its own stack table, else the shared cascade.
static func _payoff_tier(ability: Ability, v: Unit) -> int:
	var physical: bool = ability.damage_type == Ability.DamageType.PHYSICAL and ability.get("fracture_physical") != true   # Tremor spends Fracture
	var table: Array = ability.get("stack_table") if ability.get("stack_table") != null else []
	if table.is_empty():
		return v.status_tier_for(Unit.StatusCategory.PHYSICAL if physical else Unit.StatusCategory.MAGICAL)
	var stacks := v.armor_shred_stacks if physical else v.fracture_stacks
	var tier := 0
	for row: Array in table:
		if stacks >= int(row[0]):
			tier = Tuning.status_tier_any(row[1])
	return tier

## The tier a SkillDef.at_tier() copy carries, 1 for anything else.
static func _tier(a: Ability) -> int:
	var t: Variant = a.get("tier")
	return int(t) if t != null else 1

## A second attack is worth a reaction's AP when it finishes someone.
static func _would_kill(battle: Object, unit: Unit, ability: Ability, aim: Vector2i) -> bool:
	var v: Unit = battle.unit_at(aim)
	return ability.damage_dice != "" and v != null and v.side != unit.side and _average(unit, v, ability, battle.units) >= v.hp

## The best reaction `unit` can pay for in full: the activation, the walk and the cast. {} = not worth it, or no way to do it.
## -> {cell, ability, aim, score}. Reads as if the reaction had begun: its walk starts fresh.
static func plan_reaction(battle: Object, unit: Unit, defending: bool, physical: bool) -> Dictionary:
	var w := AiRoles.of(unit)
	var hostiles := _hostiles(battle, unit)
	var saved_stride := unit.stride
	var saved_moved := unit.moved
	unit.stride = 0.0
	unit.moved = false
	var purse: float = unit.ap - battle.Tuning.REACTION_AP
	var budget := floori(purse * unit.tiles_per_ap() + battle.Tuning.THRESHOLD_EPSILON)
	var route: Dictionary = battle.grid.reach(unit.cell, budget, unit.jump, battle.occupied(unit), battle.move_costs_for(unit))
	var cells: Array[Vector2i] = [unit.cell]
	for c: Vector2i in route["dist"].keys():
		if c != unit.cell:
			cells.append(c)
	var here := position_value(battle, unit, unit.cell, w)
	var best := {}
	var best_score: float = battle.Tuning.AI_REACTION_MIN_VALUE
	for a: Ability in unit.abilities:
		if not unit.instant_fits(a, defending, physical) or not unit.is_available(a) or unit.silenced_from(a) or unit.on_cooldown(a) or not unit.can_pay_energy(a):
			continue
		for cell in cells:
			if purse - unit.ap_for_tiles(int(route["dist"].get(cell, 0))) < unit.ap_cost_of(a):
				continue
			var pos := position_value(battle, unit, cell, w) - here - _path_burn(battle, route, unit.cell, cell)
			for aim in _aims(battle, unit, a, cell, hostiles):
				var value := _reaction_hit_value(battle, unit, cell, a, aim, w)
				if a.get("heals") == true:
					value = _support_value(battle, unit, a, aim) if a.damage_dice == "" else _reaction_heal_value(battle, unit, cell, a, aim)
				if value > 0.0 and value + pos > best_score:
					best_score = value + pos
					best = {"cell": cell, "ability": a, "aim": aim, "score": best_score}
	unit.stride = saved_stride
	unit.moved = saved_moved
	return best

## A healing instant (Swift Bloom): the HP it would give the hurt ally on `aim`, once the aim is legal.
static func _reaction_heal_value(battle: Object, unit: Unit, cell: Vector2i, a: Ability, aim: Vector2i) -> float:
	var ally: Unit = battle.unit_at(aim)
	if ally == null or ally.side != unit.side or not Rules.legal_aim(unit, a, cell, aim):
		return 0.0
	var faces := a.damage_dice.get_slice("d", 1).to_int()
	var avg := (faces + 1) / 2.0 * maxi(a.damage_dice.get_slice("d", 0).to_int(), 1)
	return minf(float(ally.max_hp - ally.hp), avg)

## Damage instants score like any attack, once the aim is legal from where it would stand.
static func _reaction_hit_value(battle: Object, unit: Unit, cell: Vector2i, a: Ability, aim: Vector2i, w: Dictionary) -> float:
	var saved := _stand(battle, unit, cell)
	var legal: bool = Rules.legal_aim(unit, a, cell, aim)
	_restore(unit, saved)
	return action_value(battle, unit, cell, a, aim, w) if legal else 0.0

## What an Armor Up / Barrier Up, or a stat buff, gives the ally on `aim` right now: the points over the buff it has.
static func _support_value(battle: Object, unit: Unit, a: Ability, aim: Vector2i) -> float:
	var ally: Unit = battle.unit_at(aim)
	if ally == null or ally.side != unit.side:
		return 0.0
	match a.item_effect:
		&"restore_armor":
			return float(maxi(a.effect_amount - ally.defense_buff(true), 0))
		&"restore_barrier":
			return float(maxi(a.effect_amount - ally.defense_buff(false), 0))
		&"obscure":
			return 0.0 if ally.has_status(battle.Tuning.STATUS_OBSCURED) else float(battle.Tuning.AI_BUFF_VALUE)
		&"rally_ap":
			return 0.0 if ally.item_state.has(&"rally_ap") else float(battle.Tuning.AI_BUFF_VALUE)
		&"cleanse":
			var bad := 0
			for id: StringName in battle.Tuning.BAD_STATUSES:
				if ally.has_status(id):
					bad += 1
			return float(bad) * float(battle.Tuning.AI_BUFF_VALUE)
	var value := float(maxi(int(a.get("armor_buff")) - ally.defense_buff(true), 0))
	value += float(maxi(int(a.get("barrier_buff")) - ally.defense_buff(false), 0))
	var buff: Variant = a.get("apply_status")
	if buff != null and buff != &"" and not ally.has_status(buff):
		value += float(battle.Tuning.AI_BUFF_VALUE)
	return value

## What the fire on the way to `cell` costs. The tile it ends on is already in position_value.
static func _path_burn(battle: Object, route: Dictionary, from: Vector2i, cell: Vector2i) -> float:
	if cell == from or not route["prev"].has(cell):
		return 0.0
	var cost := 0.0
	var at: Vector2i = route["prev"][cell]
	while at != from:
		if battle.field.surface_at(at) == &"fire":
			cost += float(GROUND_STAND[&"fire"])
		at = route["prev"][at]
	return cost

## The scene object's best aim from `cell`, if it would hit someone. Oil and water only set up other skills, so the AI leaves them.
static func _scene_action_plan(battle: Object, unit: Unit, cell: Vector2i, hostiles: Array[Unit]) -> Dictionary:
	var op: StringName = battle.opportunity["op"]
	var prop: Vector2i = battle.opportunity["cells"][0]
	if op == &"fire_engine":
		var aim := Vector2i.ZERO
		var best := 0
		for h in hostiles:
			if Grid.distance(cell, h.cell) > Opportunities.ENGINE_RANGE:
				continue
			var near := 0
			for u: Unit in battle.units:
				if u.is_alive() and Grid.distance(u.cell, h.cell) <= 1:
					near += 1 if u.side != unit.side else -1
			if near > best:
				best = near
				aim = h.cell
		return {"aim": aim, "value": best * SCENE_ACTION_VALUE} if best > 0 else {}
	if op == &"topple_wall":
		var away := (prop - cell).clampi(-1, 1)
		var count := 0
		for h in hostiles:
			for i in Opportunities.TOPPLE_LENGTH:
				if h.cell == prop + away * (i + 1):
					count += 1
		return {"aim": prop, "value": count * SCENE_ACTION_VALUE} if count > 0 else {}
	if op == &"fire_stacks":
		for h in hostiles:
			if Grid.distance(h.cell, prop) <= 1:
				return {"aim": prop, "value": SCENE_ACTION_VALUE}
	return {}

## Every tile `unit` can walk to on a full turn, and every tile it can then hit: what the player may check at any time.
## -> {move: {cell: true}, attack: {cell: true}}. Spells don't count, because the AI doesn't cast them.
static func threat_cells(grid: Object, unit: Unit, occupied: Dictionary) -> Dictionary:
	var move := {unit.cell: true}
	for c: Vector2i in grid.reach(unit.cell, unit.threat_tiles(), unit.jump, occupied)["dist"].keys():
		move[c] = true
	var attack := {}
	var ranges := {}
	var formed: Array[Ability] = []
	for a: Ability in unit.abilities:
		if a.damage_dice != "" and not (a is SpellDef) and a.get("heals") != true and not (a is Opportunities.Action):
			if Rules.form_of(unit, a).has("shape") or Rules.form_of(unit, a).has("min_range"):
				formed.append(a)
			else:
				ranges[Rules.range_of(unit, a) + a.area_radius] = true
	for r: int in ranges:
		for from: Vector2i in move:
			for dx in range(-r, r + 1):
				var left := r - absi(dx)
				for dy in range(-left, left + 1):
					var c: Vector2i = from + Vector2i(dx, dy)
					if grid.has_tile(c):
						attack[c] = true
	for a: Ability in formed:
		for from: Vector2i in ([unit.cell] if Rules.form_of(unit, a).get("still", false) else move.keys()):
			for c: Vector2i in _diamond(from, Rules.range_of(unit, a)):
				if grid.has_tile(c) and Rules.legal_aim(unit, a, from, c, true):
					for hit: Vector2i in Rules.hit_cells(unit, a, from, c):
						if grid.has_tile(hit):
							attack[hit] = true
	return {"move": move, "attack": attack}

## Every tile within `r` of `from`, itself left out.
static func _diamond(from: Vector2i, r: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in range(-r, r + 1):
		var left := r - absi(dx)
		for dy in range(-left, left + 1):
			if dx != 0 or dy != 0:
				out.append(from + Vector2i(dx, dy))
	return out

## What using `ability` at `aim` from `cell` is worth to this unit. Evaluated as if it stood on `cell`.
static func action_value(battle: Object, unit: Unit, cell: Vector2i, ability: Ability, aim: Vector2i, w: Dictionary) -> float:
	var saved := _stand(battle, unit, cell)
	if ability.item_effect != &"":
		var worth := _item_value(battle, unit, ability, aim, w)
		_restore(unit, saved)
		return worth
	var total := 0.0
	if ability.get("heals") == true:
		for v: Unit in battle.victims_at(unit, ability, aim):
			var missing := v.max_hp - v.hp
			if missing > 0:
				total += float(w["damage"]) * minf(_average(unit, v, ability, []), missing)
				if v.hp * 2 < v.max_hp:
					total += HEAL_LOW_BONUS
		_restore(unit, saved)
		return total
	for v: Unit in battle.victims_at(unit, ability, aim):
		if v.is_down():
			total += DOWN_HIT_VALUE * Rules.hit_chance(unit, v, ability) / 100.0
			continue
		var dmg := _expected(unit, v, ability, battle.units)
		var challenger := WeaponVariants.challenger_of(unit)
		if challenger != null and v.side != unit.side:
			dmg *= CHALLENGER_FOCUS if v == challenger else 1.0 - float(unit.item_state.get(&"challenge_cut", WeaponVariants._challenge_cut(battle, challenger)))
		if v.side == unit.side:
			total -= ALLY_HIT_COST * dmg
			continue
		total += float(w["damage"]) * dmg
		if _average(unit, v, ability, battle.units) >= v.hp:
			total += float(w["kill"])
			total -= _rupture_cost(battle, unit, v)
		total += float(w["wounded"]) * (1.0 - float(v.hp) / float(maxi(v.max_hp, 1)))
		if _is_caster(v):
			total += float(w["caster"])
		if ability.get("consumes_stacks") == true:
			total += float(TIER_VALUE.get(_payoff_tier(ability, v), 0.0))
		if int(Rules.form_of(unit, ability).get("push", 0)) > 0:
			total += _push_value(battle, unit, v)
	total += _ground_value(battle, unit, ability, aim)
	if ability.energy_cost <= 0 and total > 0.0 and not unit.earned_energy and not unit.reacting and unit.battery.size() < battle.Tuning.BATTERY_SLOTS and unit.hp * 2 >= unit.max_hp:
		total += ENERGY_GAIN_VALUE   # a pip now is a strong skill later, for a unit that will see later
	_restore(unit, saved)
	return total * (CHARGED_VALUE if ability.is_charged() else 1.0)

## What an item's active is worth as things stand. Elites and bosses carry these (Stage 3). 0 means it won't be used.
static func _item_value(battle: Object, unit: Unit, a: Ability, aim: Vector2i, w: Dictionary) -> float:
	var buff := float(battle.Tuning.AI_BUFF_VALUE)
	var total := 0.0
	var victims: Array = battle.victims_at(unit, a, aim)
	match a.item_effect:
		&"heal":
			for v: Unit in victims:
				var missing := v.max_hp - v.hp
				if missing > 0:
					total += float(w["damage"]) * minf(float(a.effect_amount), float(missing))
					if v.hp * 2 < v.max_hp:
						total += HEAL_LOW_BONUS
		&"restore_armor", &"restore_barrier", &"obscure", &"rally_ap", &"cleanse":
			for v: Unit in victims:
				total += _support_value(battle, unit, a, v.cell)
		&"still":
			var stacks := maxi(unit.armor_shred_stacks, unit.fracture_stacks)
			if stacks >= battle.Tuning.TIER2_STACK_COST and not unit.has_status(battle.Tuning.STATUS_STILL):
				total = STILL_PER_STACK * stacks
		&"reflect":
			if not unit.has_status(battle.Tuning.STATUS_REFLECT):
				for h: Unit in _hostiles(battle, unit):
					if Grid.distance(h.cell, unit.cell) == 1:
						total += buff
		&"gain_pip":
			if unit.battery.size() < battle.Tuning.BATTERY_SLOTS:
				total = ENERGY_GAIN_VALUE
		&"spend_charges":
			total = float(mini(ItemEffects.charges(unit) * a.effect_amount, unit.max_hp - unit.hp))
		&"lifesteal_up":
			if unit.hp * 2 < unit.max_hp and not unit.item_state.has(&"lifesteal_mult"):
				total = buff
		&"push":
			for v: Unit in victims:
				if v.side != unit.side:
					total += _push_value(battle, unit, v)
		&"silence_save":
			for v: Unit in victims:
				if _is_caster(v) and not v.has_status(battle.Tuning.EFFECT_TIER3[Unit.StatusCategory.MAGICAL]):
					total += buff
		&"place_surface":
			for u: Unit in battle.units:
				if u.is_alive() and Grid.distance(u.cell, aim) <= a.effect_radius:
					total += float(GROUND_STAND.get(a.surface, 0.0)) * (1.0 if u.side != unit.side else -ALLY_HIT_COST)
		&"rescue":
			total = RESCUE_VALUE if not victims.is_empty() else 0.0
	return total

## What killing `v` costs if it would explode: the blast on its own side counts for, on this unit's side (itself included) against.
static func _rupture_cost(battle: Object, unit: Unit, v: Unit) -> float:
	var held := v.energy_held()
	if held < battle.Tuning.RUPTURE_MIN_PIPS:
		return 0.0
	var big: bool = held >= battle.Tuning.RUPTURE_BIG_PIPS
	var radius: int = battle.Tuning.RUPTURE_BIG_RADIUS if big else battle.Tuning.RUPTURE_RADIUS
	var dmg := RUPTURE_AVERAGE_BIG if big else RUPTURE_AVERAGE
	var cost := 0.0
	for u: Unit in battle.units:
		if u != v and u.is_alive() and Grid.distance(u.cell, v.cell) <= radius:
			cost += ALLY_HIT_COST * dmg if u.side == unit.side else -dmg
	return cost

## What shoving `v` is worth: nowhere to go means the bump, and ground means what standing on it costs.
static func _push_value(battle: Object, unit: Unit, v: Unit) -> float:
	if Rules.back_blocked(unit, v, battle.units):
		return PUSH_BLOCKED_VALUE
	var gap := v.cell - unit.cell
	if gap.x != 0 and gap.y != 0:
		return 0.0
	return float(PUSH_INTO.get(battle.field.surface_at(v.cell + gap.clampi(-1, 1)), 0.0))

## What a skill's fire would do through the oil or brambles under it. Surfaces don't care whose side you are on.
static func _ground_value(battle: Object, unit: Unit, ability: Ability, aim: Vector2i) -> float:
	if ability.get("ground") != &"fire":
		return 0.0
	var lit := {}
	for c: Vector2i in battle._ground_cells(ability, aim):
		for id: StringName in [&"oil", &"brambles"]:
			for t: Vector2i in battle.field.connected(c, id):
				lit[t] = true
	var value := 0.0
	for u: Unit in battle.units:
		if u.is_alive() and lit.has(u.cell):
			value += LIT_HOSTILE if u.side != unit.side else -LIT_ALLY
	return value

## What standing on `cell` is worth, before any attack.
static func position_value(battle: Object, unit: Unit, cell: Vector2i, w: Dictionary) -> float:
	var hostiles := _hostiles(battle, unit)
	var safety := float(w["safety"])
	if unit.hp * 2 < unit.max_hp and _has_ranged(unit):
		safety *= HURT_SAFETY_MULT
	var value: float = float(w["height"]) * battle.grid.height_at(cell)
	value -= float(GROUND_STAND.get(battle.field.surface_at(cell), 0.0))
	value -= safety * threat_at(battle, unit, cell)
	value += float(w["keep_away"]) * mini(_nearest_distance(hostiles, cell), KEEP_AWAY_CAP)
	var near := 0
	for u: Unit in battle.units:
		if u != unit and u.is_alive() and u.side == unit.side and Grid.distance(u.cell, cell) == 1:
			near += 1
	value += float(w["stay_near"]) * near
	# Walking away from a hostile's side invites its opportunity attack.
	if cell != unit.cell:
		for h: Unit in hostiles:
			if Grid.distance(h.cell, unit.cell) == 1 and Grid.distance(h.cell, cell) > 1:
				value -= safety * _power(h, unit)
	return value

## Expected damage to `unit` on `cell` next turn, from hostiles that can get in range of it.
static func threat_at(battle: Object, unit: Unit, cell: Vector2i) -> float:
	var total := 0.0
	for h: Unit in _hostiles(battle, unit):
		if Grid.distance(h.cell, cell) <= h.threat_tiles() + _best_range(h):
			total += _power(h, unit)
	return total

## The hit chance times the average damage of `attacker`'s attack on `target`; saves count their fail chance.
static func _expected(attacker: Unit, target: Unit, ability: Ability, units: Array) -> float:
	var avg := _average(attacker, target, ability, units)
	match ability.roll:
		Ability.Roll.ATTACK:
			var chance := Rules.chance_with_mode(Rules.hit_chance(attacker, target, ability), Rules.get_roll_mode(attacker, target, ability, units))
			return avg * chance / 100.0
		Ability.Roll.SAVE:
			var needed := Rules.spell_dc(attacker, ability) - target.mod(ability.save_stat) - target.prof
			var fail := clampf((needed - 1) / 20.0, 0.0, 1.0)
			return avg * (fail + (1.0 - fail) * 0.5)   # a passed save still takes half
	return avg

static func _average(attacker: Unit, target: Unit, ability: Ability, units: Array) -> float:
	var stepped := false
	if ability.roll == Ability.Roll.ATTACK:
		stepped = Rules.get_roll_mode(attacker, target, ability, units) == Rules.Mode.ADV
	else:
		stepped = Rules.weapon_condition(attacker, target, ability, units) != ""
	var own := Rules.dice_of(attacker, ability)
	var dice := Rules.step_dice(own) if stepped else own
	if dice == "":
		return 0.0
	var parts := dice.to_lower().split("d")
	var bonus := Rules.bonus_of(attacker, ability) + Rules.scaling_bonus(attacker, ability) + (Rules.step_bonus(own) if stepped else 0)
	if stepped and ability.roll == Ability.Roll.ATTACK:
		bonus += Rules.ItemEffects.advantage_bonus(attacker)
	var avg := maxf(parts[0].to_int() * (parts[1].to_int() + 1) / 2.0 + bonus, 0.0) * Rules.matchup_mult(attacker, target, ability)
	# Armor or Barrier cut it.
	var by_armor: bool = ability.damage_type == Ability.DamageType.PHYSICAL
	return avg * (1.0 - target.resistance(by_armor))

## `h`'s strongest usable attack on `target`, wherever each stands now. Cheap enough to call per cell.
static func _power(h: Unit, target: Unit) -> float:
	var best := 0.0
	for a: Ability in h.abilities:
		if a.damage_dice == "" or a is SpellDef or a.get("heals") == true or a is Opportunities.Action:
			continue
		var avg := _average(h, target, a, [])
		var chance := Rules.hit_chance(h, target, a) if a.roll == Ability.Roll.ATTACK else 100
		best = maxf(best, avg * chance / 100.0)
	return best

## Tiles worth aiming at from `cell`: each hostile in range; an area also tries the tiles beside it, to spare allies.
static func _aims(battle: Object, unit: Unit, ability: Ability, cell: Vector2i, hostiles: Array[Unit]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if ability.item_effect != &"":
		return _item_aims(battle, unit, ability, cell, hostiles)
	if ability.get("heals") == true:
		for u: Unit in battle.units:
			if u.is_alive() and u.side == unit.side and Grid.distance(cell, u.cell) <= ability.range_tiles:
				out.append(u.cell)
		return out
	var form := Rules.form_of(unit, ability)
	if form.has("shape") or form.has("min_range") or form.has("still"):
		for c: Vector2i in _diamond(cell, Rules.range_of(unit, ability)):
			if battle.grid.has_tile(c) and Rules.legal_aim(unit, ability, cell, c):
				for hit: Vector2i in Rules.hit_cells(unit, ability, cell, c):
					var fallen: Unit = battle.down_at(hit)
					if _hostile_at(hostiles, hit) or (fallen != null and fallen.side != unit.side):
						out.append(c)
						break
		return out
	if ability.area_radius <= 0:
		for u: Unit in battle.units:
			if u.is_down() and u.side != unit.side and Grid.distance(cell, u.cell) <= Rules.range_of(unit, ability):
				out.append(u.cell)
	for h in hostiles:
		if Grid.distance(cell, h.cell) <= Rules.range_of(unit, ability):
			out.append(h.cell)
		if ability.area_radius > 0:
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
				var c: Vector2i = h.cell + d
				if Grid.distance(cell, c) <= Rules.range_of(unit, ability) and battle.grid.has_tile(c) and not out.has(c):
					out.append(c)
	return out

## An active's aims from `cell`: itself, an ally, a Down ally, or a hostile, as its effect wants. Only what is in reach.
static func _item_aims(battle: Object, unit: Unit, a: Ability, cell: Vector2i, hostiles: Array[Unit]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var reach := a.range_tiles
	if ItemEffects.ON_SELF.has(a.item_effect) or (ItemEffects.ON_ALLIES.has(a.item_effect) and a.effect_radius > 0 and reach <= 0):
		out.append(cell)
	elif ItemEffects.ON_ALLIES.has(a.item_effect):
		for u: Unit in battle.units:
			var at: Vector2i = cell if u == unit else u.cell
			if u.is_alive() and u.side == unit.side and Grid.distance(cell, at) <= reach:
				out.append(at)
	elif a.item_effect == &"rescue":
		for u: Unit in battle.units:
			if u.is_down() and u.side == unit.side and Grid.distance(cell, u.cell) <= reach:
				out.append(u.cell)
	else:
		for h: Unit in hostiles:
			if Grid.distance(cell, h.cell) <= reach:
				out.append(h.cell)
	return out

static func _hostile_at(hostiles: Array[Unit], cell: Vector2i) -> bool:
	for h in hostiles:
		if h.cell == cell:
			return true
	return false

static func _hostiles(battle: Object, unit: Unit) -> Array[Unit]:
	var out: Array[Unit] = []
	for u: Unit in battle.units:
		if u.is_alive() and u.side != unit.side:
			out.append(u)
	return out

static func _nearest_distance(hostiles: Array[Unit], cell: Vector2i) -> int:
	var best := 1 << 30
	for h in hostiles:
		best = mini(best, Grid.distance(h.cell, cell))
	return best if not hostiles.is_empty() else 0

static func _best_range(u: Unit) -> int:
	var best := 1
	for a: Ability in u.abilities:
		if a.damage_dice != "" and not (a is SpellDef) and a.get("heals") != true and not (a is Opportunities.Action):
			best = maxi(best, Rules.range_of(u, a))
	return best

static func _has_ranged(u: Unit) -> bool:
	return _best_range(u) > 1

static func _is_caster(u: Unit) -> bool:
	for a: Ability in u.abilities:
		if a.damage_type == Ability.DamageType.MAGICAL:
			return true
	return false

## Puts the unit on `cell` for the rules to read. The cost of the walk matters: a Crossbow can't fire after moving.
static func _stand(battle: Object, unit: Unit, cell: Vector2i) -> Dictionary:
	var saved := {"cell": unit.cell, "height": unit.height, "moved": unit.moved}
	if cell != unit.cell:
		unit.moved = true
		unit.cell = cell
		unit.height = battle.grid.height_at(cell)
	return saved

static func _restore(unit: Unit, saved: Dictionary) -> void:
	unit.cell = saved["cell"]
	unit.height = saved["height"]
	unit.moved = saved["moved"]
