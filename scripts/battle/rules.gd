extends RefCounted
## All dice and roll logic. Static, RNG passed in so tests can seed it.

const Ability = preload("res://scripts/battle/ability.gd")
const Energy = preload("res://scripts/battle/energy.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")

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
	return int(roll_damage_parts(rng, ability, double_dice, attacker, mode)["total"])

## The same roll, kept apart so the fight can show where each point came from: {dice ("1d12"), base, crit (what a crit's extra dice added), bonus, total}.
static func roll_damage_parts(rng: RandomNumberGenerator, ability: Ability, double_dice: bool, attacker: Unit = null, mode: int = Mode.NORMAL) -> Dictionary:
	var dice := dice_of(attacker, ability)
	var bonus := bonus_of(attacker, ability) + scaling_bonus(attacker, ability)
	if mode == Mode.ADV:
		bonus += step_bonus(dice) + ItemEffects.advantage_bonus(attacker)
		dice = step_dice(dice)
	var base := roll_dice(rng, dice)
	var crit := roll_dice(rng, dice) if double_dice else 0
	return {"dice": dice, "base": base, "crit": crit, "bonus": bonus, "total": maxi(base + crit + bonus, 0)}

## The dice `ability` rolls for `attacker`: a weapon-dice skill (SkillDef.weapon_dice) rolls the wielded weapon's dice,
## SkillDef.die_steps steps up or down; anything else its own. With no weapon to read, its own.
static func dice_of(attacker: Unit, ability: Ability) -> String:
	var shaken := -1 if attacker != null and ability.instant and attacker.status_in(&"rattled") == &"rattled_1" else 0   # Rattled I
	if ability.get("weapon_dice") != true or attacker == null:
		return steps_dice(ability.damage_dice, shaken)
	var weapon := attacker.weapon_for(ability)
	if weapon == null or weapon.ability == null or weapon.ability.damage_dice == "":
		return steps_dice(ability.damage_dice, shaken)
	return steps_dice(weapon.ability.damage_dice, int(ability.get("die_steps")) + shaken)

## The flat bonus `ability` adds for `attacker`: a weapon-dice skill adds the weapon's own.
static func bonus_of(attacker: Unit, ability: Ability) -> int:
	if ability.get("weapon_dice") == true and attacker != null:
		var weapon := attacker.weapon_for(ability)
		if weapon != null and weapon.ability != null:
			return weapon.ability.damage_bonus
	return ability.damage_bonus

## `dice` moved `steps` sizes: +2 sides a step up, -2 down, from d4 to d12. "1d8", -1 -> "1d6".
static func steps_dice(dice: String, steps: int) -> String:
	if dice == "" or steps == 0:
		return dice
	var parts := dice.to_lower().split("d")
	return "%sd%d" % [parts[0], clampi(parts[1].to_int() + 2 * steps, 4, 12)]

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
static func step_gain(rng: RandomNumberGenerator, ability: Ability, dice_override := "") -> int:
	var dice := ability.damage_dice if dice_override == "" else dice_override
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
	return floori(maxi(attacker.mod(ability.stat), 0) * Tuning.grade_multiplier(scaling_grade(attacker, ability))) + attacker.gear_damage

## The grade `attacker` scales `ability` with right now: the wielded weapon's, or NONE with no weapon. A staff lifts it for its own school.
static func scaling_grade(attacker: Unit, ability: Ability) -> int:
	var weapon := attacker.weapon_for(ability)
	if weapon == null or weapon.ability == null:
		return Ability.Grade.NONE
	var grade := weapon.ability.scaling_grade
	if weapon.weapon_type == Weapons.Type.STAFF and ability.damage_type == Ability.DamageType.MAGICAL and weapon.school == _school_of(ability, weapon):
		grade = maxi(grade, Weapons.OWN_SCHOOL_GRADE)
	return grade

## The map rules read for shapes and pushes. Battle sets it. Null (a test with no battle): nothing blocks.
static var map: Object = null
## (user, ability, from, aim) -> bool, for Dash, Jump, Disengage and Pass, which need the fight's units. Battle sets it.
static var move_aim := Callable()
## (from, to) -> bool: stone stands between them, so nothing targets through. Battle sets it.
static var sight_block := Callable()
## (from, to) -> bool: a storm with Wind Wall stands between them: ranged attacks through it have Disadvantage. Battle sets it.
static var ranged_screen := Callable()
## (user, ability, aim) -> bool: the unit there is Airborne (Glide) and this is melee, so it can't be hit. Battle sets it.
static var melee_block := Callable()
## (user, aim) -> Vector2i: where a Bound skill starts, the tile of the user's channeled water nearest the aim, or (-999, -999)
## for none. Battle sets it.
static var bound_origin := Callable()
## (user, aim) -> Vector2i: the Pyromancer's fed tile, its fire within 2 nearest the aim, or (-999, -999). Battle sets it.
static var feed_origin := Callable()
## (user, ability, aim) -> int: what a Firebrand skill may aim at (Battle.duel_aim): -1 never, 1 always, 0 the usual range
## rules decide. Battle sets it.
static var duel_aim := Callable()

## How this attack works, if it is a weapon's own attack: Weapons.FORMS. {} for a skill or a spell.
static func form_of(user: Unit, ability: Ability) -> Dictionary:
	var weapon := user.weapon_for(ability)
	if weapon == null or weapon.ability != ability:
		return {}
	return Weapons.FORMS.get(weapon.weapon_type, {})

## How far `ability` reaches for this unit: a weapon's own attack can gain range from an item.
static func range_of(user: Unit, ability: Ability) -> int:
	if int(ability.get("leap_reach") if ability.get("leap_reach") != null else 0) > 0:   # Pendulum: walk this far, then strike
		return int(ability.get("leap_reach")) + 1
	if ability.get("leaps") == true:   # Pounce: land within Move - 1, then strike the tile beyond; a tier leaps farther
		return maxi(user.move_range + WeaponVariants.move_bonus(user) + int(ability.get("leap_bonus")), 2)
	var weapon := user.weapon_for(ability)
	var reach := user.reach_of(ability) + WeaponVariants.range_bonus(user, ability) + planted_bonus(user, ability)   # a weapon-dice skill of range 0 reaches as the weapon does
	if weapon != null and weapon.ability == ability:
		reach = ability.range_tiles + ItemEffects.range_bonus(user) + WeaponVariants.range_bonus(user, ability) + planted_bonus(user, ability)
	if reach > 1 and user.has_status(Tuning.STATUS_HEADWIND):
		reach = maxi(reach - Tuning.HEADWIND_RANGE, 1)   # Headwind: a ranged attack reaches less, never under 1
	return reach

## Planted: a shot (a skill that needs a Bow or Crossbow, or the bow's own attack) reaches farther.
static func planted_bonus(user: Unit, ability: Ability) -> int:
	if not user.has_status(Tuning.STATUS_PLANTED):
		return 0
	var weapon := user.weapon_for(ability)
	if weapon == null or not (weapon.weapon_type in [Weapons.Type.BOW, Weapons.Type.CROSSBOW]):
		return 0
	return int(user.item_state.get(&"planted_range", 0))

## Can `user`, standing on `from`, aim `ability` at `aim`? The one check for players, the AI and the tile preview.
static func legal_aim(user: Unit, ability: Ability, from: Vector2i, aim: Vector2i, ignore_moved := false) -> bool:
	if ability.get("feeds") == true and feed_origin.is_valid():
		from = feed_origin.call(user, aim)   # Feed: from the tile of your fire it eats
		if from.x == -999:
			return false
	elif ability.get("bound") == true and ability.range_tiles > 0 and bound_origin.is_valid():
		from = bound_origin.call(user, aim)   # a Bound skill starts from the caster's water
		if from.x == -999:
			return false
	if move_aim.is_valid() and Opportunities.is_move_action(ability):
		return move_aim.call(user, ability, from, aim)
	if duel_aim.is_valid() and ability.get("duel") not in [null, &""]:
		var verdict := int(duel_aim.call(user, ability, aim))
		if verdict != 0:
			return verdict > 0
	var d := Grid.distance(from, aim)
	if d > range_of(user, ability) + WeaponVariants.aim_range_bonus(user, ability, aim):
		return false
	if sight_block.is_valid() and bool(sight_block.call(from, aim)):
		return false   # nothing targets through stone
	if melee_block.is_valid() and bool(melee_block.call(user, ability, aim)):
		return false   # Airborne: melee can't reach it
	var form := form_of(user, ability)
	if form.is_empty():
		return true
	if d < int(form.get("min_range", 1)):
		return false
	if form.get("still", false) and not ignore_moved and (from != user.cell or user.moved) and not WeaponVariants.may_fire_after_moving(user, ability):
		return false
	match form.get("shape", &""):
		&"line", &"first":
			return from.x == aim.x or from.y == aim.y
		&"arc":
			return d == 1
	return true

## The tiles an attack covers from `from`, in the order it reaches them: its shape, or just the aim.
static func hit_cells(user: Unit, ability: Ability, from: Vector2i, aim: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var form := form_of(user, ability)
	var dir := Grid.offset(aim, from).clampi(-1, 1)
	match form.get("shape", &""):
		&"line", &"first":
			for i in range(1, range_of(user, ability) + 1):
				var c := from + dir * i
				if map != null and (not map.has_tile(c) or map.walls.has(c)):
					break
				out.append(c)
		&"arc":
			var across := Vector2i(dir.y, dir.x)
			out.assign([aim, aim + across, aim - across])
		_:
			out.append(aim)
	return out

## Is the tile behind `target`, seen from `attacker`, a wall, a rise, the map's edge or another unit? A mace's push stops there. Only on a straight line.
static func back_blocked(attacker: Unit, target: Unit, all_units: Array) -> bool:
	var gap := Grid.base(target.cell) - Grid.base(attacker.cell)
	if gap.x != 0 and gap.y != 0:
		return false
	var beyond: Vector2i = target.cell + gap.clampi(-1, 1) if map == null else map.landing(target.cell, gap.clampi(-1, 1))
	if map != null and beyond == target.cell and gap != Vector2i.ZERO:
		return true   # nothing there to go to
	for u: Unit in all_units:
		if u != target and (u.is_alive() or u.is_down()) and u.cell == beyond:
			return true
	if map == null:
		return false
	return not map.has_tile(beyond) or map.walls.has(beyond) or map.height_at(beyond) > target.height

## A skill's discipline, else the school of the staff behind it.
static func _school_of(ability: Ability, weapon) -> StringName:
	var own: Variant = ability.get("discipline")
	if own != null and own != &"":
		return own
	return weapon.school if weapon != null else &""

## Percent chance to land one strike: accuracy + DEX + position, minus the target's AC above AC_BASE. Resistances are not part of it.
static func hit_chance(attacker: Unit, target: Unit, ability: Ability) -> int:
	var raw := ability.accuracy + attacker.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX + attacker.gear_accuracy + WeaponVariants.accuracy(attacker, target) + status_accuracy(attacker, target)
	raw -= maxi(target.ac - chilled_ac(target) - Tuning.AC_BASE, 0) * Tuning.HIT_PENALTY_PER_AC
	if is_behind(attacker, target):
		raw += Tuning.HIT_BONUS_BEHIND
	if attacker.height > target.height:
		raw += Tuning.HIT_BONUS_HIGH_GROUND
	return clampi(raw, Tuning.HIT_CHANCE_MIN, Tuning.HIT_CHANCE_MAX)

## To-hit percent from statuses: Sighted on the target, Suppressed I on the attacker, a Spotter near the target.
static func status_accuracy(attacker: Unit, target: Unit) -> int:
	var raw := 0
	if target != null:
		raw += int(Tuning.SIGHTED_HIT.get(target.status_in(&"sighted"), 0))
	if attacker.status_in(&"suppressed") == &"suppressed_1":
		raw -= Tuning.SUPPRESSED_HIT
	if target != null:
		var best := 0
		for row: Array in attacker.item_state.get(&"spotters", []):
			var ally: Unit = row[0]
			if is_instance_valid(ally) and ally.is_alive() and ally.has_status(Tuning.STATUS_SPOTTER) and Grid.distance(ally.cell, target.cell) <= Tuning.SPOTTER_RANGE:
				best = maxi(best, int(row[1]))
		raw += best
	return raw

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
	var v := Grid.offset(attacker.cell, defender.cell)
	return v.x * defender.facing.x + v.y * defender.facing.y < 0

## What makes this attack's weapon earn Advantage, as text for the forecast, or "" when its condition isn't met.
## Physical attacks read the fight through the weapon. Magic reads the ground through the spell's school, whatever is in hand.
static func weapon_condition(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> String:
	var forced := WeaponVariants.forced_condition(attacker, ability)
	if forced != "":
		return forced
	var weapon := attacker.weapon_for(ability)
	if attacker.status_in(&"washed_out") != &"":
		return ""   # Washed Out: no Advantage from position
	if ability.get("radiant") == true:   # the Firebrand: a target standing on fire (not oil), or Kindled
		return "on fire" if target.standing_on == &"fire" or target.has_status(Tuning.STATUS_KINDLED) else ""
	if ability.damage_type == Ability.DamageType.MAGICAL:
		var school := _school_of(ability, weapon)
		var on := _ground_condition(target, school)
		return on if on != "" else WeaponVariants.ground_near(attacker, target, school)
	var read := WeaponVariants.ground_weapon(attacker, target)
	if read != "":
		return read
	if weapon == null:
		return ""
	match weapon.weapon_type:
		Weapons.Type.SWORD:
			for u: Unit in all_units:
				if u != attacker and u != target and u.is_alive() and Grid.distance(u.cell, target.cell) == 1:
					return ""
			return "alone with the target"
		Weapons.Type.SPEAR:
			for u: Unit in all_units:
				if u != attacker and u.is_alive() and u.side == attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
					return "beside an ally"
		Weapons.Type.AXE:
			var close := 0
			for u: Unit in all_units:
				if u.is_alive() and u.side != attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
					close += 1
			if close >= 2:
				return "%d enemies next to you" % close
		Weapons.Type.MACE:
			if back_blocked(attacker, target, all_units):
				return "target's back is blocked"
		Weapons.Type.BOW:
			if Grid.distance(attacker.cell, target.cell) >= range_of(attacker, ability):
				return "at maximum range"
		Weapons.Type.CROSSBOW:
			if attacker.has_status(Tuning.STATUS_LONG_EYE):   # Lend an Eye: the Bow's condition in place of its own
				if Grid.distance(attacker.cell, target.cell) >= range_of(attacker, ability):
					return "at maximum range (Long Eye)"
				return ""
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
	var need := int(ability.get("stride_adv") if ability.get("stride_adv") != null else 0)
	if need > 0:   # Running Shot: moving gives Advantage instead of the weapon's position
		adv = attacker.stride_walked() >= need
	var dis := false
	for id: StringName in Tuning.ADV_VS_STATUSES:
		if target.has_status(id):
			adv = true
	if WeaponVariants.set_advantage(attacker, target):
		adv = true
	if adv and WeaponVariants.blocks_advantage(attacker, target):
		adv = false
	if attacker.height - target.height <= -1:
		dis = true
	if target.has_status(Tuning.STATUS_OBSCURED) and target.standing_on != &"light" and ItemEffects.passive(attacker, &"ignore_obscured") == null:
		dis = true
	if ability.roll == Ability.Roll.ATTACK and int(target.guards.get(&"evade", 0)) > 0 and Grid.distance(attacker.cell, target.cell) == 1:
		dis = true   # Evade: a melee attack on it rolls with Disadvantage
	if attacker.has_status(Tuning.STATUS_TIDAL_FOCUS) and target.has_status(Tuning.STATUS_WET) and ability.damage_type == Ability.DamageType.MAGICAL:
		adv = true   # Tidal Focus
	if ability.roll == Ability.Roll.ATTACK and target.has_status(Tuning.STATUS_ELUSIVE):
		dis = true
	if attacker.status_in(&"suppressed") == &"suppressed_2":
		dis = true
	if attacker.has_status(Tuning.STATUS_BLINDED):
		dis = true   # Blinded by an ally Firebrand's light
	if ability.roll == Ability.Roll.ATTACK and int(target.guards.get(&"ward", 0)) > 0 and attacker.faces(target.cell) and Grid.distance(attacker.cell, target.cell) == 1:
		dis = true   # Radiant Ward
	if attacker.status_in(&"washed_out") == &"washed_out_2":
		adv = false   # Washed Out II: no Advantage at all
	if Grid.distance(attacker.cell, target.cell) > 1 and ranged_screen.is_valid() and bool(ranged_screen.call(attacker.cell, target.cell)):
		dis = true   # Wind Wall: a ranged attack through it, either way
	if ability.range_tiles > 1 and not ability.reach and not WeaponVariants.ignores_adjacent_disadvantage(attacker, ability) and not WeaponVariants.set_clears_adjacent(attacker, target):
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
	if attacker.has_status(Tuning.STATUS_TIDAL_FOCUS) and target.has_status(Tuning.STATUS_WET) and ability.damage_type == Ability.DamageType.MAGICAL:
		return Mode.DIS   # Tidal Focus: a Wet I target saves at Disadvantage
	return Mode.DIS if weapon_condition(attacker, target, ability, all_units) != "" or WeaponVariants.set_save_disadvantage(attacker, target, ability) else Mode.NORMAL

## Every line the forecast shows about why this attack's numbers are what they are.
static func explain(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> Array[String]:
	var lines: Array[String] = []
	if ability.item_effect != &"":
		lines.append(ItemEffects.active_text(ability))
		return lines
	var weapon := attacker.weapon_for(ability)
	var condition := weapon_condition(attacker, target, ability, all_units)
	var is_attack := ability.roll == Ability.Roll.ATTACK
	if condition != "":
		var source := String(_school_of(ability, weapon)).capitalize() if ability.damage_type == Ability.DamageType.MAGICAL else Weapons.type_name(weapon.weapon_type)
		lines.append("Advantage: %s (%s)" % [condition, source])
	if is_attack:
		for id: StringName in Tuning.ADV_VS_STATUSES:
			if target.has_status(id):
				lines.append("Advantage: target is %s" % Tuning.status_name(id))
	if not is_equal_approx(matchup_mult(attacker, target, ability), 1.0):
		lines.append("Strong: %s vs %s +%d%%" % [Weapons.type_name(weapon.weapon_type), Weapons.armor_name(target.armor_type), roundi((Weapons.MATCHUP_MULT - 1.0) * 100.0)])
	var energy := energy_line(attacker, target, ability)
	if energy != "":
		lines.append(energy)
	if ability.get("consumes_stacks") == true:
		var tier := target.status_tier_for(Unit.StatusCategory.PHYSICAL if ability.damage_type == Ability.DamageType.PHYSICAL else Unit.StatusCategory.MAGICAL)
		var category := 0 if ability.damage_type == Ability.DamageType.PHYSICAL else 1
		var word: String = {Unit.StatusTier.BROKEN: Tuning.EFFECT_NAMES[Tuning.EFFECT_TIER3[category]], Unit.StatusTier.CRIPPLED: Tuning.EFFECT_NAMES[Tuning.EFFECT_TIER2[category]]}.get(tier, Tuning.EFFECT_NAMES[&"weakened"])
		lines.append("On hit: %s, cooldown +%d" % [word, Tuning.TIER_COOLDOWN_EXTRA[tier]] if Tuning.TIER_COOLDOWN_EXTRA[tier] > 0 else "On hit: %s" % word)
	if is_attack:
		var behind := roundi(Tuning.HIT_BONUS_BEHIND / 5.0) if is_behind(attacker, target) else 0
		var above := roundi(Tuning.HIT_BONUS_HIGH_GROUND / 5.0) if attacker.height > target.height else 0
		if behind > 0 or above > 0:   # alone, it only repeats the roll's modifier
			lines.append("Accuracy: %+d" % (attack_bonus(attacker, target, ability) - behind - above))
		if behind > 0:
			lines.append("Behind: %+d" % behind)
		if above > 0:
			lines.append("High ground: %+d" % above)
		if attacker.height - target.height <= -1:
			lines.append("Disadvantage: uphill")
		if target.has_status(Tuning.STATUS_OBSCURED) and ItemEffects.passive(attacker, &"ignore_obscured") == null:
			lines.append("Disadvantage: target %s" % Tuning.status_name(&"obscured"))
		if ability.range_tiles > 1 and not ability.reach:
			for u: Unit in all_units:
				if u.is_alive() and u.side != attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
					lines.append("Disadvantage: enemy adjacent")
					break
	lines.append_array(ItemEffects.forecast_lines(attacker, target, ability, all_units))
	return lines

## What this attack would do for the Battery, for the forecast: the pip it earns, or why it earns none.
static func energy_line(attacker: Unit, target: Unit, ability: Ability) -> String:
	if target.side == attacker.side or ability.get("heals") == true:
		return ""
	if ability.energy_cost > 0:
		return "Spends %d Energy" % ability.energy_cost
	if target.is_drained():
		return "Drained: no Energy unless this kills"
	if attacker.battery.size() >= Tuning.BATTERY_SLOTS:
		return "Battery full: Energy lost"
	return "On hit: +1 %s Energy" % Energy.NAMES[attacker.energy_type]

static func attack_roll(rng: RandomNumberGenerator, attacker: Unit, target: Unit, ability: Ability, mode: int) -> Dictionary:
	var roll := rng.randi_range(1, 20)
	var dropped := -1
	if mode != Mode.NORMAL:
		var other := rng.randi_range(1, 20)
		var kept := maxi(roll, other) if mode == Mode.ADV else mini(roll, other)
		dropped = roll + other - kept
		roll = kept
	if forced_d20 > 0:
		roll = forced_d20
	var info := resolve_attack(rng, roll, attacker, target, ability, mode)
	info["dropped"] = dropped   # the other die of a double roll, -1 for a single one: the fight shows both
	return info

## The combat preview's "Force the die": every attack lands this face. 0 = roll for real. Nothing else sets it.
static var forced_d20 := 0

## A d20 at or over the number hits. 20 always hits and crits (double dice), 1 always misses. Gear crit range widens the crit to 20 minus it (19-20 at 1), on a hit.
static func resolve_attack(rng: RandomNumberGenerator, roll: int, attacker: Unit, target: Unit, ability: Ability, mode: int = Mode.NORMAL) -> Dictionary:
	var chance := hit_chance(attacker, target, ability)
	var need := need_for(attacker, target, ability)
	var hit := roll >= need or roll > 1 and WeaponVariants.sure_hit(attacker)   # an echo that can't miss still misses on a 1
	var crit := hit and roll >= 20 - attacker.gear_crit_range
	var damage := 0
	var parts := {}
	if hit:
		parts = roll_damage_parts(rng, ability, crit, attacker, mode)
		damage = roundi(int(parts["total"]) * matchup_mult(attacker, target, ability))
		parts["strong"] = damage - int(parts["total"])
	return {"roll": roll, "need": need, "bonus": attack_bonus(attacker, target, ability), "ac": armor_class(target), "chance": chance, "hit": hit, "crit": crit, "damage": damage, "parts": parts}

## d20 + this meets the target's armor class to hit: accuracy, DEX and position, in points of the die (5% each). An accuracy of 55% is +0.
static func attack_bonus(attacker: Unit, target: Unit, ability: Ability) -> int:
	var raw := ability.accuracy + attacker.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX + attacker.gear_accuracy + WeaponVariants.accuracy(attacker, target) + status_accuracy(attacker, target)
	if is_behind(attacker, target):
		raw += Tuning.HIT_BONUS_BEHIND
	if attacker.height > target.height:
		raw += Tuning.HIT_BONUS_HIGH_GROUND
	return roundi(raw / 5.0) - 11

## The same before any target is in mind: accuracy and DEX only, for the dice that stand beside the current unit.
static func base_attack_bonus(attacker: Unit, ability: Ability) -> int:
	return roundi((ability.accuracy + attacker.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX + attacker.gear_accuracy + WeaponVariants.accuracy(attacker, null)) / 5.0) - 11

## What the attack roll has to meet: the unit's AC as the fight counts it, in points of the die. Everything the player reads as AC comes from here.
static func armor_class(target: Unit) -> int:
	return Tuning.AC_BASE + roundi(maxi(target.ac - chilled_ac(target) - Tuning.AC_BASE, 0) * Tuning.HIT_PENALTY_PER_AC / 5.0)

## Chilled I / II: how much lower its AC counts.
static func chilled_ac(target: Unit) -> int:
	var ironhide := Tuning.IRONHIDE_AC if target.has_status(Tuning.STATUS_IRONHIDE) else 0   # Ironhide counts as a negative chill
	return int(Tuning.CHILLED_AC.get(target.status_in(&"chilled"), 0)) - ironhide

## The face the d20 must show. A 1 never hits and a 20 always does.
static func need_for(attacker: Unit, target: Unit, ability: Ability) -> int:
	return clampi(armor_class(target) - attack_bonus(attacker, target, ability), 2, 20)

## The chance that face gives, in percent.
static func d20_chance(attacker: Unit, target: Unit, ability: Ability) -> int:
	return (21 - need_for(attacker, target, ability)) * 5

static func spell_dc(caster: Unit, ability: Ability) -> int:
	return 8 + caster.prof + caster.mod(ability.stat)

static func save_throw(rng: RandomNumberGenerator, caster: Unit, target: Unit, ability: Ability, mode: int = Mode.NORMAL) -> Dictionary:
	return resolve_save(roll_d20(rng, mode), caster, target, ability)

## d20 + stat mod + PROF >= DC.
static func resolve_save(d20: int, caster: Unit, target: Unit, ability: Ability) -> Dictionary:
	var dc := spell_dc(caster, ability)
	var total := d20 + target.mod(ability.save_stat) + target.prof - WeaponVariants.save_penalty(target)
	return {"d20": d20, "total": total, "dc": dc, "success": total >= dc}

## Passed save halves (rounded down), failed save is full damage.
static func save_damage(base: int, success: bool) -> int:
	return base >> 1 if success else base
