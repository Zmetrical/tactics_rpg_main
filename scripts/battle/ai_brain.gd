extends RefCounted
## Scores every move and attack a unit could make and returns the best. Static and pure: Battle._run_ai carries the plan out.
## Fair by construction: it sees what the player sees, uses the forecast's chances, and never draws from a battle's rng.
## Ties go to the first candidate, so the same state gives the same plan. Surfaces join the score in Phase 5.

const Ability = preload("res://scripts/battle/ability.gd")
const AiRoles = preload("res://scripts/battle/ai_roles.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const KEEP_AWAY_CAP := 5
const CHARGED_VALUE := 0.6      # a charged ability lands later, and the target can walk away
const ALLY_HIT_COST := 2.0      # an ally caught in an area counts against it at this much per damage
const HURT_SAFETY_MULT := 2.0   # below half HP, a unit with a ranged ability cares this much more about safety
const APPROACH := 2.0           # per tile from the nearest hostile, when not acting

## -> {cell, ability (null = none), aim, score}
static func plan_turn(battle: Object, unit: Unit) -> Dictionary:
	var w := AiRoles.of(unit)
	var cells: Array[Vector2i] = [unit.cell]
	if not battle.is_charging(unit):
		for c: Vector2i in battle.reachable_cells(unit).keys():
			if c != unit.cell:
				cells.append(c)
	var abilities: Array[Ability] = []
	for a: Ability in unit.abilities:
		if a.damage_dice != "" and not (a is SpellDef) and unit.can_use(a):
			abilities.append(a)
	var hostiles := _hostiles(battle, unit)
	var best := {"cell": unit.cell, "ability": null, "aim": unit.cell, "score": -INF}
	for cell in cells:
		var pos := position_value(battle, unit, cell, w)
		var idle := pos - APPROACH * _nearest_distance(hostiles, cell)
		if idle > best["score"]:
			best = {"cell": cell, "ability": null, "aim": cell, "score": idle}
		for a in abilities:
			for aim in _aims(battle, a, cell, hostiles):
				var value := action_value(battle, unit, cell, a, aim, w)
				if value > 0.0 and value + pos > best["score"]:
					best = {"cell": cell, "ability": a, "aim": aim, "score": value + pos}
	return best

## Every tile `unit` can walk to on a full turn, and every tile it can then hit: what the player may check at any time.
## -> {move: {cell: true}, attack: {cell: true}}. Spells don't count, because the AI doesn't cast them.
static func threat_cells(grid: Object, unit: Unit, occupied: Dictionary) -> Dictionary:
	var move := {unit.cell: true}
	for c: Vector2i in grid.reach(unit.cell, unit.move_range, unit.jump, occupied)["dist"].keys():
		move[c] = true
	var attack := {}
	var ranges := {}
	for a: Ability in unit.abilities:
		if a.damage_dice != "" and not (a is SpellDef):
			ranges[a.range_tiles + a.area_radius] = true
	for r: int in ranges:
		for from: Vector2i in move:
			for dx in range(-r, r + 1):
				var left := r - absi(dx)
				for dy in range(-left, left + 1):
					var c: Vector2i = from + Vector2i(dx, dy)
					if grid.has_tile(c):
						attack[c] = true
	return {"move": move, "attack": attack}

## What using `ability` at `aim` from `cell` is worth to this unit. Evaluated as if it stood on `cell`.
static func action_value(battle: Object, unit: Unit, cell: Vector2i, ability: Ability, aim: Vector2i, w: Dictionary) -> float:
	var saved := _stand(battle, unit, cell)
	var total := 0.0
	for v: Unit in battle.victims_at(unit, ability, aim):
		var dmg := _expected(unit, v, ability, battle.units)
		if v.side == unit.side:
			total -= ALLY_HIT_COST * dmg
			continue
		total += float(w["damage"]) * dmg
		if _average(unit, v, ability, battle.units) >= v.hp:
			total += float(w["kill"])
		total += float(w["wounded"]) * (1.0 - float(v.hp) / float(maxi(v.max_hp, 1)))
		if _is_caster(v):
			total += float(w["caster"])
	_restore(unit, saved)
	return total * (CHARGED_VALUE if ability.is_charged() else 1.0)

## What standing on `cell` is worth, before any attack.
static func position_value(battle: Object, unit: Unit, cell: Vector2i, w: Dictionary) -> float:
	var hostiles := _hostiles(battle, unit)
	var safety := float(w["safety"])
	if unit.hp * 2 < unit.max_hp and _has_ranged(unit):
		safety *= HURT_SAFETY_MULT
	var value: float = float(w["height"]) * battle.grid.height_at(cell)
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
		if Grid.distance(h.cell, cell) <= h.move_range + _best_range(h):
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
	var dice := Rules.step_dice(ability.damage_dice) if stepped else ability.damage_dice
	var parts := dice.to_lower().split("d")
	var bonus := ability.damage_bonus + Rules.scaling_bonus(attacker, ability) + (Rules.step_bonus(ability.damage_dice) if stepped else 0)
	return maxf(parts[0].to_int() * (parts[1].to_int() + 1) / 2.0 + bonus, 0.0) * Rules.matchup_mult(attacker, target, ability)

## `h`'s strongest usable attack on `target`, wherever each stands now. Cheap enough to call per cell.
static func _power(h: Unit, target: Unit) -> float:
	var best := 0.0
	for a: Ability in h.abilities:
		if a.damage_dice == "" or a is SpellDef:
			continue
		var avg := _average(h, target, a, [])
		var chance := Rules.hit_chance(h, target, a) if a.roll == Ability.Roll.ATTACK else 100
		best = maxf(best, avg * chance / 100.0)
	return best

## Tiles worth aiming at from `cell`: each hostile in range; an area also tries the tiles beside it, to spare allies.
static func _aims(battle: Object, ability: Ability, cell: Vector2i, hostiles: Array[Unit]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for h in hostiles:
		if Grid.distance(cell, h.cell) <= ability.range_tiles:
			out.append(h.cell)
		if ability.area_radius > 0:
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
				var c: Vector2i = h.cell + d
				if Grid.distance(cell, c) <= ability.range_tiles and battle.grid.has_tile(c) and not out.has(c):
					out.append(c)
	return out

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
		if a.damage_dice != "" and not (a is SpellDef):
			best = maxi(best, a.range_tiles)
	return best

static func _has_ranged(u: Unit) -> bool:
	return _best_range(u) > 1

static func _is_caster(u: Unit) -> bool:
	for a: Ability in u.abilities:
		if a.damage_type == Ability.DamageType.MAGICAL:
			return true
	return false

## Puts the unit on `cell` for the rules to read. The cost of the walk matters: a Bow's condition is "didn't move".
static func _stand(battle: Object, unit: Unit, cell: Vector2i) -> Dictionary:
	var saved := {"cell": unit.cell, "height": unit.height, "movement": unit.movement}
	if cell != unit.cell:
		unit.movement = mini(unit.movement, unit.move_range - 1)
		unit.cell = cell
		unit.height = battle.grid.height_at(cell)
	return saved

static func _restore(unit: Unit, saved: Dictionary) -> void:
	unit.cell = saved["cell"]
	unit.height = saved["height"]
	unit.movement = saved["movement"]
