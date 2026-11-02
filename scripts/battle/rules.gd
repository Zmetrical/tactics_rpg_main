extends RefCounted
## All dice and roll logic. Static, RNG passed in so tests can seed it.

const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

enum Mode { NORMAL, ADV, DIS }

static func mode_name(mode: int) -> String:
	match mode:
		Mode.ADV:
			return "Advantage"
		Mode.DIS:
			return "Disadvantage"
	return "Normal"

static func roll_d20(rng: RandomNumberGenerator, mode: int = Mode.NORMAL) -> int:
	var a := rng.randi_range(1, 20)
	if mode == Mode.NORMAL:
		return a
	var b := rng.randi_range(1, 20)
	return maxi(a, b) if mode == Mode.ADV else mini(a, b)

## "2d6" -> sum of two d6. Crit doubles the dice, not the bonus.
static func roll_dice(rng: RandomNumberGenerator, dice: String, double_dice: bool = false) -> int:
	if dice == "":
		return 0
	var parts := dice.to_lower().split("d")
	var count := parts[0].to_int()
	var sides := parts[1].to_int()
	if double_dice:
		count *= 2
	var total := 0
	for i in count:
		total += rng.randi_range(1, maxi(sides, 1))
	return total

## `attacker` adds the scaling bonus; null = none. Advantage raises the damage one step.
static func roll_damage(rng: RandomNumberGenerator, ability: Ability, double_dice: bool, attacker: Unit = null, mode: int = Mode.NORMAL) -> int:
	var dice := ability.damage_dice
	var bonus := ability.damage_bonus + scaling_bonus(attacker, ability)
	if mode == Mode.ADV:
		bonus += step_bonus(dice)
		dice = step_dice(dice)
	return maxi(roll_dice(rng, dice, double_dice) + bonus, 0)

## One damage step: each die goes up one size. A d12 stays (step_bonus adds +2 instead). "2d6" -> "2d8".
static func step_dice(dice: String) -> String:
	if dice == "":
		return dice
	var parts := dice.to_lower().split("d")
	return "%sd%d" % [parts[0], mini(parts[1].to_int() + 2, 12)]

static func step_bonus(dice: String) -> int:
	if dice == "":
		return 0
	return Tuning.STEP_BONUS_D12 if dice.to_lower().split("d")[1].to_int() >= 12 else 0

## What one damage step adds to an already rolled shared damage (SAVE and AUTO roll once for everyone).
static func step_gain(rng: RandomNumberGenerator, ability: Ability) -> int:
	var dice := ability.damage_dice
	if dice == "":
		return 0
	var parts := dice.to_lower().split("d")
	var extra_sides := step_dice(dice).split("d")[1].to_int() - parts[1].to_int()
	var gain := step_bonus(dice)
	for i in parts[0].to_int():
		gain += rng.randi_range(0, extra_sides)
	return gain

## Bonus damage: floor(max(stat mod, 0) * the WIELDED weapon's grade), for attacks, skills and spells alike. No weapon, no bonus.
static func scaling_bonus(attacker: Unit, ability: Ability) -> int:
	if attacker == null:
		return 0
	var weapon := attacker.weapon_for(ability)
	if weapon == null or weapon.ability == null:
		return attacker.gear_damage
	var grade := weapon.ability.scaling_grade
	if weapon.weapon_type == Weapons.Type.STAFF and ability.damage_type == Ability.DamageType.MAGICAL and weapon.school == _school_of(ability, weapon):
		grade = maxi(grade, Weapons.OWN_SCHOOL_GRADE)
	return floori(maxi(attacker.mod(ability.stat), 0) * Tuning.grade_multiplier(grade)) + attacker.gear_damage

## A skill's discipline, else the school of the staff behind it.
static func _school_of(ability: Ability, weapon) -> StringName:
	var own: Variant = ability.get("discipline")
	if own != null and own != &"":
		return own
	return weapon.school if weapon != null else &""

## Percent chance to land one strike: accuracy + DEX + position, minus the target's AC above AC_BASE. Resistances are not part of it.
static func hit_chance(attacker: Unit, target: Unit, ability: Ability) -> int:
	var raw := ability.accuracy + attacker.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX
	raw -= maxi(target.ac - Tuning.AC_BASE, 0) * Tuning.HIT_PENALTY_PER_AC
	if is_behind(attacker, target):
		raw += Tuning.HIT_BONUS_BEHIND
	if attacker.height > target.height:
		raw += Tuning.HIT_BONUS_HIGH_GROUND
	return clampi(raw, Tuning.HIT_CHANCE_MIN, Tuning.HIT_CHANCE_MAX)

## Chance after Advantage (two rolls, keep the success: 75 -> 94) or Disadvantage (keep the failure: 75 -> 56).
static func chance_with_mode(chance: int, mode: int) -> int:
	var p := chance / 100.0
	match mode:
		Mode.ADV:
			p = 1.0 - (1.0 - p) * (1.0 - p)
		Mode.DIS:
			p = p * p
	return roundi(p * 100.0)

## True when `attacker` stands strictly behind `defender`.
static func is_behind(attacker: Unit, defender: Unit) -> bool:
	if defender.facing == Vector2i.ZERO:
		return false
	var v := attacker.cell - defender.cell
	return v.x * defender.facing.x + v.y * defender.facing.y < 0

## What makes this attack's weapon earn Advantage, as text for the forecast, or "" when its condition isn't met.
## Physical attacks read the fight through the weapon. Magic reads the ground through the spell's school, whatever is in hand.
static func weapon_condition(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> String:
	var weapon := attacker.weapon_for(ability)
	if ability.damage_type == Ability.DamageType.MAGICAL:
		return _ground_condition(target, _school_of(ability, weapon))
	if weapon == null:
		return ""
	match weapon.weapon_type:
		Weapons.Type.SWORD:
			if target.hp >= target.max_hp and target.physical_armor >= target.max_physical_armor and target.magic_barrier >= target.max_magic_barrier:
				return "target undamaged"
		Weapons.Type.SPEAR:
			for u: Unit in all_units:
				if u != attacker and u.is_alive() and u.side == attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
					return "beside an ally"
		Weapons.Type.AXE:
			if target.hp * 2 < target.max_hp:
				return "target below half HP"
		Weapons.Type.MACE:
			if target.armor_shred_stacks > 0:
				return "target has Shred"
		Weapons.Type.BOW:
			if attacker.movement >= attacker.move_range:
				return "didn't move"
		Weapons.Type.CROSSBOW:
			if attacker.height > target.height:
				return "higher ground"
		Weapons.Type.DAGGER:
			if is_behind(attacker, target):
				return "behind the target"
		Weapons.Type.STAFF:
			return _ground_condition(target, weapon.school)
	return ""

static func _ground_condition(target: Unit, school: StringName) -> String:
	if target.standing_on != &"" and Weapons.SCHOOL_GROUND.get(school, []).has(target.standing_on):
		return "target on %s" % String(target.standing_on).capitalize()
	return ""

## Damage multiplier for the wielded weapon against the target's armor type. Spells have no matchup; no penalty when not strong.
static func matchup_mult(attacker: Unit, target: Unit, ability: Ability) -> float:
	if ability.damage_type == Ability.DamageType.MAGICAL:
		return 1.0
	var weapon := attacker.weapon_for(ability)
	if weapon != null and Weapons.STRONG.get(weapon.weapon_type, -1) == target.armor_type:
		return Weapons.MATCHUP_MULT
	return 1.0

## The single place that decides advantage / disadvantage. Add new sources here only.
## Sources never stack; one of each cancels to NORMAL.
## ADV: target Exposed / Restrained / Stunned / Silenced, or the weapon's condition.
## DIS: ranged while an enemy is adjacent, attacking uphill, target obscured (smoke / fog / foliage).
static func get_roll_mode(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> Mode:
	var adv := weapon_condition(attacker, target, ability, all_units) != ""
	var dis := false
	for id: StringName in Tuning.ADV_VS_STATUSES:
		if target.has_status(id):
			adv = true
	if attacker.height - target.height <= -1:
		dis = true
	if target.has_status(Tuning.STATUS_OBSCURED):
		dis = true
	if ability.range_tiles > 1 and not ability.reach:
		for u: Unit in all_units:
			if u.is_alive() and u.side != attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
				dis = true
				break
	if adv and dis:
		return Mode.NORMAL
	if adv:
		return Mode.ADV
	if dis:
		return Mode.DIS
	return Mode.NORMAL

## SAVE abilities have no hit to reroll: the weapon's condition makes the target save with Disadvantage (and the damage steps up, see Battle._resolve).
static func save_mode(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> Mode:
	return Mode.DIS if weapon_condition(attacker, target, ability, all_units) != "" else Mode.NORMAL

## Every line the forecast shows about why this attack's numbers are what they are.
static func explain(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> Array[String]:
	var lines: Array[String] = []
	var weapon := attacker.weapon_for(ability)
	var condition := weapon_condition(attacker, target, ability, all_units)
	var is_attack := ability.roll == Ability.Roll.ATTACK
	if condition != "":
		var source := String(_school_of(ability, weapon)).capitalize() if ability.damage_type == Ability.DamageType.MAGICAL else Weapons.type_name(weapon.weapon_type)
		lines.append("Advantage: %s (%s)" % [condition, source])
	if is_attack:
		for id: StringName in Tuning.ADV_VS_STATUSES:
			if target.has_status(id):
				lines.append("Advantage: target is %s" % String(id).capitalize())
	if not is_equal_approx(matchup_mult(attacker, target, ability), 1.0):
		lines.append("Strong: %s vs %s +%d%%" % [Weapons.type_name(weapon.weapon_type), Weapons.armor_name(target.armor_type), roundi((Weapons.MATCHUP_MULT - 1.0) * 100.0)])
	if is_attack:
		if is_behind(attacker, target):
			lines.append("Behind +%d%% to hit" % Tuning.HIT_BONUS_BEHIND)
		if attacker.height > target.height:
			lines.append("High ground +%d%% to hit" % Tuning.HIT_BONUS_HIGH_GROUND)
		if target.ac > Tuning.AC_BASE:
			lines.append("Target AC -%d%% to hit" % ((target.ac - Tuning.AC_BASE) * Tuning.HIT_PENALTY_PER_AC))
		if attacker.height - target.height <= -1:
			lines.append("Disadvantage: uphill")
		if target.has_status(Tuning.STATUS_OBSCURED):
			lines.append("Disadvantage: target obscured")
		if ability.range_tiles > 1 and not ability.reach:
			for u: Unit in all_units:
				if u.is_alive() and u.side != attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
					lines.append("Disadvantage: enemy adjacent")
					break
	return lines

static func attack_roll(rng: RandomNumberGenerator, attacker: Unit, target: Unit, ability: Ability, mode: int) -> Dictionary:
	var roll := rng.randi_range(1, 100)
	if mode != Mode.NORMAL:
		var other := rng.randi_range(1, 100)
		# Hit = roll <= chance, so the lower die is the better one.
		roll = mini(roll, other) if mode == Mode.ADV else maxi(roll, other)
	return resolve_attack(rng, roll, attacker, target, ability, mode)

## d100 <= hit chance hits. A miss rolls no damage. Roll <= CRIT_ROLL on a hit doubles the dice.
static func resolve_attack(rng: RandomNumberGenerator, roll: int, attacker: Unit, target: Unit, ability: Ability, mode: int = Mode.NORMAL) -> Dictionary:
	var chance := hit_chance(attacker, target, ability)
	var hit := roll <= chance
	var crit := hit and roll <= Tuning.CRIT_ROLL
	var damage := 0
	if hit:
		damage = roundi(roll_damage(rng, ability, crit, attacker, mode) * matchup_mult(attacker, target, ability))
	return {"roll": roll, "chance": chance, "hit": hit, "crit": crit, "damage": damage}

static func spell_dc(caster: Unit, ability: Ability) -> int:
	return 8 + caster.prof + caster.mod(ability.stat)

static func save_throw(rng: RandomNumberGenerator, caster: Unit, target: Unit, ability: Ability, mode: int = Mode.NORMAL) -> Dictionary:
	return resolve_save(roll_d20(rng, mode), caster, target, ability)

## d20 + stat mod + PROF >= DC.
static func resolve_save(d20: int, caster: Unit, target: Unit, ability: Ability) -> Dictionary:
	var dc := spell_dc(caster, ability)
	var total := d20 + target.mod(ability.save_stat) + target.prof
	return {"d20": d20, "total": total, "dc": dc, "success": total >= dc}

## Passed save halves (rounded down), failed save is full damage.
static func save_damage(base: int, success: bool) -> int:
	return base >> 1 if success else base
