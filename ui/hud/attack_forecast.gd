extends RefCounted
## Fire Emblem-style forecast numbers for one attacker -> defender pair. Pure maths, no state.
## Mirrors Rules.resolve_attack / resolve_save. Attacks read Rules.hit_chance; saves are worked out here (d20 + mod + PROF vs DC).

const Ability = preload("res://scripts/battle/ability.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")

## ATTACK rolls: hit % = Rules.hit_chance (accuracy + DEX - target AC above AC_BASE), then
## Rules.chance_with_mode for Advantage / Disadvantage. SAVE rolls are unchanged.
const NOT_APPLICABLE := -1

## Row for TargetPreviewPanel. hit / crit are percentages, or NOT_APPLICABLE.
static func build(attacker: Unit, defender: Unit, ability: Ability, mode: int, all_units: Array = []) -> Dictionary:
	# Advantage on an attack, or the weapon's condition on a save or auto ability, raises the damage one step.
	var stepped := mode == Rules.Mode.ADV if ability.roll == Ability.Roll.ATTACK else Rules.weapon_condition(attacker, defender, ability, all_units) != ""
	var own := Rules.dice_of(attacker, ability)
	var dice := _parse_dice(Rules.step_dice(own) if stepped else own)
	var bonus := Rules.bonus_of(attacker, ability) + Rules.scaling_bonus(attacker, ability)
	if stepped:
		bonus += Rules.step_bonus(own)
	if mode == Rules.Mode.ADV and ability.roll == Ability.Roll.ATTACK:
		bonus += ItemEffects.advantage_bonus(attacker)
	var matchup := Rules.matchup_mult(attacker, defender, ability)
	var less := 0 if ability.get("heals") == true else ItemEffects.first_hit_less(defender)   # an item on the target takes this off the first blow
	var dmg_min := maxi(roundi(maxi(dice.x + bonus, 0) * matchup) - less, 0)
	var dmg_max := maxi(roundi(maxi(dice.x * dice.y + bonus, 0) * matchup) - less, 0)
	var dmg_avg := maxi(roundi(maxi(roundi(dice.x * (dice.y + 1) / 2.0) + bonus, 0) * matchup) - less, 0)
	var explain := Rules.explain(attacker, defender, ability, all_units)

	var hit := 100
	var crit := NOT_APPLICABLE
	var chance_label := "Hit"
	var chance_text := "Always hits"   # one line, in the die's own words
	var need := -1   # an attack roll: the d20 face it needs (the decision panel says "NEED 10+ ON D20"); -1 otherwise
	var note := "Damage %d-%d" % [dmg_min, dmg_max]
	match ability.roll:
		Ability.Roll.ATTACK:
			var chance := Rules.hit_chance(attacker, defender, ability)
			hit = Rules.chance_with_mode(Rules.d20_chance(attacker, defender, ability), mode)
			chance_text = "Roll %+d vs AC %d (%d%%)" % [Rules.attack_bonus(attacker, defender, ability), Rules.armor_class(defender), hit]
			need = Rules.need_for(attacker, defender, ability)
			crit = Rules.chance_with_mode(mini(chance, Tuning.CRIT_ROLL), mode)
		Ability.Roll.SAVE:
			var save_bonus := defender.mod(ability.save_stat) + defender.prof
			var dc := Rules.spell_dc(attacker, ability)
			var fails := func(d20: int) -> bool: return d20 + save_bonus < dc
			var save_mode := Rules.save_mode(attacker, defender, ability, all_units)
			hit = _percent(save_mode, fails)
			chance_text = "Target rolls %+d vs DC %d (%d%% full damage)" % [save_bonus, dc, hit]
			note += "  (half if resisted)"
	if not explain.is_empty():
		note += "\n" + "\n".join(explain)
	return {
		"attacker": attacker,
		"defender": defender,
		"weapon": ability.display_name,
		"mode_name": Rules.mode_name(mode) if mode != Rules.Mode.NORMAL else "",
		"chance_label": chance_label,
		"chance_text": chance_text,
		"need": need,
		"hit": hit,
		"crit": crit,
		"dmg": dmg_avg,
		"dmg_min": dmg_min,
		"dmg_max": dmg_max,
		"explain": explain,
		"note": note,
	}

## Chance (0-100) that `succeeds(d20)` holds for the kept die under the given roll mode.
static func _percent(mode: int, succeeds: Callable) -> int:
	var good := 0
	var total := 0
	for face in range(1, 21):
		var weight := 1
		if mode == Rules.Mode.ADV:
			weight = 2 * face - 1
		elif mode == Rules.Mode.DIS:
			weight = 41 - 2 * face
		total += weight
		if succeeds.call(face):
			good += weight
	return roundi(100.0 * good / total)

## "2d6" -> Vector2i(2, 6). "" -> (0, 0).
static func _parse_dice(dice: String) -> Vector2i:
	if dice == "":
		return Vector2i.ZERO
	var parts := dice.to_lower().split("d")
	return Vector2i(parts[0].to_int(), parts[1].to_int())
