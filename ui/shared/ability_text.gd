extends RefCounted
## Shared wording for abilities, used by the command menu and the inspect panel.

const Ability = preload("res://scripts/battle/ability.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Keywords = preload("res://scripts/spells/keywords.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

const Energy = preload("res://scripts/battle/energy.gd")
const CostPips = preload("res://ui/hud/cost_pips.gd")
const Icons = preload("res://ui/shared/icons.gd")

## Middle dot between the school and the subschool, and between range and cost.
const DOT := "\u00b7"
## An effect line the stat rows already say. The card leaves it out.
const PLAIN_EFFECT := "Deals damage to the target."
## Movement actions have no range or roll to show.
const MOVE_OPS := [&"dash", &"jump", &"disengage", &"pass"]

## 1.5 -> "1.5", 3.0 -> "3".
static func ap_str(v: float) -> String:
	return String.num(v, 1).trim_suffix(".0")

## 1 -> "1 turn", 2 -> "2 turns".
static func turns_str(n: int) -> String:
	return "%d turn%s" % [n, "" if n == 1 else "s"]

## "Scales with STR (B)." plus the bonus it gives this unit right now when `u` is known.
static func scaling_line(u: Unit, a: Ability) -> String:
	if a.scaling_grade == Ability.Grade.NONE:
		return ""
	var line := "Scales with %s (%s)" % [String(Ability.Stat.keys()[a.stat]), Tuning.grade_letter(a.scaling_grade)]
	if u != null:
		line += ": %+d damage" % Rules.scaling_bonus(u, a)
	return line + "."

## "Requires 2 Rogue." or "Requires 2 Cinder, 1 Torrent." for a learnable skill. The unit's own ranks, "(you: 2, 0)", only
## when `u` is known and falls short: a unit that meets it doesn't need telling (owner, 2026-11-19). "" for anything else.
static func requirement_line(u: Unit, a: Ability) -> String:
	if not a.has_method("all_requirements"):
		return ""
	var reqs: Dictionary = a.call("all_requirements")
	var need: Array[String] = []
	var have: Array[String] = []
	var short := false
	for d: StringName in reqs.keys():
		need.append("%d %s" % [int(reqs[d]), Discipline.display_name(d)])
		if u != null:
			have.append(str(u.discipline_rank(d)))
			short = short or u.discipline_rank(d) < int(reqs[d])
	var line := "Requires " + ", ".join(need)
	if short:
		line += " (you: %s)" % ", ".join(have)
	return line + "."

## "Cooldown: 2 turns." Empty for abilities without one.
static func cooldown_line(_u: Unit, a: Ability) -> String:
	if a.cooldown_turns <= 0:
		return ""
	return "Cooldown: %s." % turns_str(a.cooldown_turns)

## "2 AP", "2 AP + 1 Energy", or "2 AP + 0 / 1 / 2 Energy" for a spell with tiers.
static func cost_name(a: Ability) -> String:
	var max_tier: Variant = a.get("max_tier")
	if max_tier != null and int(max_tier) > 1:
		var parts: Array[String] = []
		for t in range(1, int(max_tier) + 1):
			parts.append(str(a.energy_cost_for_tier(t)))
		return "%s AP + %s Energy" % [ap_str(a.ap_cost), " / ".join(parts)]
	return "%s AP + %d Energy" % [ap_str(a.ap_cost), a.energy_cost] if a.energy_cost > 0 else "%s AP" % ap_str(a.ap_cost)

## "Spell L2" or "Weapon". Spells no longer spend slots; this only labels them.
static func resource_text(u: Unit, a: Ability) -> String:
	var affordable := "ready"
	if not u.is_available(a):
		affordable = "not memorized"
	elif u.on_cooldown(a):
		affordable = "cooldown %s" % turns_str(u.cooldown_left(a))
	elif not u.can_use(a):
		affordable = "needs %s AP (has %s)" % [ap_str(a.ap_cost), ap_str(u.ap)] if not u.can_afford(u.ap_cost_of(a)) else "needs %d Energy (has %d)" % [a.energy_cost, u.energy_held()]
	return ("Spell L%d, " % a.slot_level if a.slot_level > 0 else "") + affordable

## "Range 6" or "Range 6 | Radius 2".
static func shape_text(a: Ability) -> String:
	var s := "Range %d" % a.range_tiles
	if a.area_radius > 0:
		s += " | Radius %d" % a.area_radius
	return s

## "" for instant abilities, otherwise "Charge: 4 ticks".
static func charge_text(a: Ability) -> String:
	if not a.is_charged():
		return ""
	return "Charge: %d ticks" % a.charge_ticks()

## One line, for the inspect panel.
static func summary(u: Unit, a: Ability) -> String:
	var parts: Array[String] = [a.display_name, "[%s]" % cost_name(a), resource_text(u, a), shape_text(a)]
	var charge := charge_text(a)
	if charge != "":
		parts.append(charge)
	return "  ".join(parts)

## Multi-line text for the action bar's description box.
static func detail(u: Unit, a: Ability) -> String:
	var lines: Array[String] = [
		"%s   [%s]" % [a.display_name, cost_name(a)],
		"%s | %s" % [resource_text(u, a), shape_text(a)],
	]
	var charge := charge_text(a)
	if charge != "":
		lines.append(charge)
	var stat_name := String(Ability.Stat.keys()[a.stat])
	match a.roll:
		Ability.Roll.ATTACK:
			lines.append("Attack roll (%s)" % stat_name)
		Ability.Roll.SAVE:
			lines.append("Target saves with %s (DC from %s)" % [String(Ability.Stat.keys()[a.save_stat]), stat_name])
		Ability.Roll.AUTO:
			lines.append("Auto-hit")
	if a.damage_dice != "":
		var dmg := "Damage: %s" % a.damage_dice
		if a.damage_bonus != 0:
			dmg += " %+d" % a.damage_bonus
		var magical := a.damage_type == Ability.DamageType.MAGICAL
		dmg += " %s" % ("magical" if magical else "physical")
		lines.append(dmg)
		lines.append("Barrier cuts it, builds Fracture" if magical else "Armor cuts it, builds Armor Shred")
	return "\n".join(lines)

## Highest tier this ability offers (1 for weapons and untiered abilities).
static func tier_count(a: Ability) -> int:
	var max_tier: Variant = a.get("max_tier")
	return int(max_tier) if max_tier != null and int(max_tier) > 1 else 1

## Short text for the action bar: the name, then one line of numbers, then one line of effect.
## "Chain Arc" / "1 AP | Range 6 | 5 ticks" / "DEX save | 2d6 magical".
static func brief(a: Ability) -> String:
	var facts: Array[String] = [cost_name(a), "Range %d" % a.range_tiles]
	if a.area_radius > 0:
		facts.append("Radius %d" % a.area_radius)
	if a.is_charged():
		facts.append("%d ticks" % a.charge_ticks())
	var effect: Array[String] = []
	match a.roll:
		Ability.Roll.ATTACK:
			effect.append("Attack roll")
		Ability.Roll.SAVE:
			effect.append("%s save" % String(Ability.Stat.keys()[a.save_stat]))
		Ability.Roll.AUTO:
			effect.append("Auto-hit")
	if a.damage_dice != "":
		var dmg := a.damage_dice
		if a.damage_bonus != 0:
			dmg += " %+d" % a.damage_bonus
		effect.append("%s %s" % [dmg, "magical" if a.damage_type == Ability.DamageType.MAGICAL else "physical"])
	return "%s\n%s\n%s" % [a.display_name, " | ".join(facts), " | ".join(effect)]

## Weapon actions vs spell actions on the action bar. Magical damage or a spell slot = spell.
static func is_spell(a: Ability) -> bool:
	return a.damage_type == Ability.DamageType.MAGICAL or a.slot_level > 0

## "2d6 magic damage", "1d8+3 physical damage".
static func damage_text(a: Ability) -> String:
	if a.damage_dice == "":
		return "damage"
	var dmg := a.damage_dice
	if a.damage_bonus != 0:
		dmg += "%+d" % a.damage_bonus
	return "%s %s damage" % [dmg, "magic" if a.damage_type == Ability.DamageType.MAGICAL else "physical"]

## How an ability is aimed when it has no `aim_text` of its own.
static func _default_aim(a: Ability) -> String:
	if a.item_effect != &"" and a.range_tiles <= 0:
		return "Target: yourself."
	return "Target: a tile." if a.area_radius > 0 else "Target: one unit."

## What an ability does when it has no `effect_text` of its own. {dmg} is filled in by description_lines().
static func _default_effect(a: Ability) -> String:
	if a.item_effect != &"":
		return ItemEffects.active_text(a)
	if a.area_radius > 0:
		return "Deals {dmg} to every unit within radius %d of the target tile." % a.area_radius
	return "Deals {dmg} to the target."

## The sentences on the card's first page: what it targets, then what it does beyond what the stat rows already say.
## The damage numbers and type are on the stat rows, so {dmg} reads as the plain word and a bare "deals damage" is dropped.
## [Keyword]s stay marked here so keywords can be found; _plain() strips the marks for the card.
static func description_lines(a: Ability) -> Array[String]:
	var extra := {"dmg": "damage"}
	var lines: Array[String] = []
	var aim := Keywords.fill(a.aim_text if a.aim_text != "" else _default_aim(a), extra).trim_prefix("Target: ")
	lines.append(aim.left(1).to_upper() + aim.substr(1))
	for line in (a.effect_text if a.effect_text != "" else _default_effect(a)).split("\n", false):
		var filled := Keywords.fill(line, extra)
		if filled != PLAIN_EFFECT:
			lines.append(filled)
	var own_table: Variant = a.get("stack_table")
	if a.get("consumes_stacks") == true and (own_table == null or (own_table as Array).is_empty()):   # a skill with its own stack table says what it buys
		lines.append("[Consume]s %s." % ("Fracture" if a.damage_type == Ability.DamageType.MAGICAL else "Shred"))
	return lines

## "2d6" with a bonus of 3 -> "5-15". The number the player meets in the forecast, not dice notation.
static func damage_range(u: Unit, a: Ability) -> String:
	var parts := Rules.dice_of(u, a).to_lower().split("d")   # a weapon-dice skill reads the wielded weapon
	var bonus := Rules.bonus_of(u, a) + Rules.scaling_bonus(u, a)
	var count := parts[0].to_int()
	return "%d-%d" % [count + bonus, count * parts[1].to_int() + bonus]

## Chance to land before the target's armor and position: the card has no target. The forecast shows the real one.
static func base_hit_chance(u: Unit, a: Ability) -> int:
	var raw := a.accuracy + (u.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX if u != null else 0)
	return clampi(raw, Tuning.HIT_CHANCE_MIN, Tuning.HIT_CHANCE_MAX)

## "INT B", or "" when nothing scales. The grade is the one this unit really has right now (the wielded weapon's).
static func scales_text(u: Unit, a: Ability) -> String:
	var grade: int = Rules.scaling_grade(u, a) if u != null else a.scaling_grade
	if grade == Ability.Grade.NONE or a.damage_dice == "":
		return ""
	return "%s %s" % [String(Ability.Stat.keys()[a.stat]), Tuning.grade_letter(grade)]

## The card's stat rows, as [label, value] pairs. A row that would say nothing is left out.
static func stat_rows(u: Unit, a: Ability) -> Array:
	var rows: Array = []
	if not a.get("op") in MOVE_OPS:
		rows.append(["Range", str(a.range_tiles)])
		if a.area_radius > 0:
			rows.append(["Radius", str(a.area_radius)])
		match a.roll:
			Ability.Roll.ATTACK:
				rows.append(["Hit", "%d%%" % base_hit_chance(u, a)])
			Ability.Roll.SAVE:
				rows.append(["Resist", "target's %s" % String(Ability.Stat.keys()[a.save_stat])])
			Ability.Roll.AUTO:
				rows.append(["Hit", "Always"])
	rows.append(["Charge", str(a.charge_ticks()) if a.is_charged() else "None"])
	if a.damage_dice != "":
		rows.append(["Damage", "%s %s" % [damage_range(u, a), "magic" if a.damage_type == Ability.DamageType.MAGICAL else "physical"]])
		var scales := scales_text(u, a)
		if scales != "":
			rows.append(["Scales", scales])
	return rows

## "Spell · Aeromancy · Electric", "Weapon · Sword", "Skill · Warrior · Vanguard · Instant".
static func type_line(u: Unit, a: Ability) -> String:
	var parts: Array[String] = []
	var school: Variant = a.get("school")
	var weapon = u.weapon_for(a) if u != null else null
	if a.get("spell_id") != null:
		parts.append("Spell")
	elif a.get("skill_id") != null:
		parts.append("Skill")
	elif weapon != null and weapon.ability == a:
		parts.append("Weapon")
		parts.append(Weapons.type_name(weapon.weapon_type))
	else:
		parts.append("Action")
	if school != null and String(school) != "":
		parts.append(String(school))
		var sub_school: Variant = a.get("subschool")
		if sub_school != null and String(sub_school) != "":
			parts.append(String(sub_school))
	if a.instant:
		parts.append("Instant")
	return (" %s " % DOT).join(parts)

## The pips the banner shows: one AP box per point this unit pays right now, then the Energy of a skill with no tiers.
static func cost_pips(u: Unit, a: Ability) -> Array:
	var pips: Array = []
	var ap := u.ap_cost_of(a) if u != null else a.ap_cost
	for i in ceili(ap):
		pips.append(CostPips.AP)
	if tier_count(a) == 1:
		pips.append_array(energy_pips(a, 1))
	return pips

## What `tier` spends: the skill's type first (Energy.of_ability), then any pip, as Unit.pips_for() takes them.
static func energy_pips(a: Ability, tier: int) -> Array:
	var pips: Array = []
	for i in a.energy_cost_for_tier(tier):
		pips.append(Energy.of_ability(a) if i == 0 else CostPips.ANY)
	return pips

## Strips the [Keyword] marks. The Alt cards explain the words.
static func _plain(text: String) -> String:
	return text.replace("[", "").replace("]", "")

## The rule cards this ability's rows need beside it.
static func rule_keywords(u: Unit, a: Ability) -> Array[String]:
	var words: Array[String] = []
	match a.roll:
		Ability.Roll.ATTACK:
			words.append("Hit roll")
		Ability.Roll.SAVE:
			words.append("Save")
	if a.damage_dice != "":
		words.append("Magical" if a.damage_type == Ability.DamageType.MAGICAL else "Physical")
	if scales_text(u, a) != "":
		words.append("Scales")
	if a.instant:
		words.append("Instant")
	return words

## What the wielder's own weapon does to this ability right now. The damage it adds is already in the Damage row.
static func weapon_lines(u: Unit, a: Ability) -> Array[String]:
	if u == null or a.damage_dice == "":
		return []
	var lines: Array[String] = []
	var weapon = u.weapon_for(a)
	if weapon != null and weapon.ability == a and Weapons.STRIKES.has(weapon.weapon_type):
		lines.append(String(Weapons.STRIKES[weapon.weapon_type]))
	var when := ""
	if a.damage_type == Ability.DamageType.MAGICAL:
		var own: Variant = a.get("discipline")
		when = Weapons.ground_text(own if own != null and own != &"" else (weapon.school if weapon != null else &""))
	elif weapon != null:
		var strong := Weapons.strong_against(weapon.weapon_type)
		if strong != "":
			lines.append("%s: +%d%% vs %s" % [Weapons.type_name(weapon.weapon_type), roundi((Weapons.MATCHUP_MULT - 1.0) * 100.0), strong])
		when = Weapons.advantage_text(weapon.weapon_type, weapon.school)
	if when != "":
		lines.append("Advantage when %s" % when)
	return lines

## One short line per tier (Base first), tokens filled in. Empty for weapons and untiered abilities.
static func tier_lines(a: Ability) -> Array[String]:
	var out: Array[String] = []
	var tier_text: Variant = a.get("tier_text")
	if tier_text != null:
		for t in (tier_text as Array):
			out.append(Keywords.fill(String(t)) if String(t) != "" else "")
	return out

## Everything an ability's hover card shows, as plain data (ui/hud/ability_card.gd draws it).
## Rules shared with other abilities are [Keyword]s, listed in "keywords" and drawn as their own cards while Alt is held.
##   title, subtitle   name and type line          banner  the card's colour: what the attack hits (Barrier blue, Armor grey)
##   cost              pips beside the name        icon, skill_icon, skill_color, initials  the art square
##   stat_rows         [label, value] pairs        pages, page_pips  one text page per tier, and the Energy pips on its tab
##   strip, cooldown   requirement, cooldown turns footer  warnings, callers may add lines     hints  how to work the card
static func tooltip(u: Unit, a: Ability, _can_act: bool = true) -> Dictionary:
	var description := description_lines(a)
	var with_weapon := weapon_lines(u, a)
	var tiers := tier_lines(a)

	var keywords := Keywords.in_text(" ".join(description) + " " + " ".join(tiers))
	if not with_weapon.is_empty() and with_weapon[-1].begins_with("Advantage"):
		keywords.append("Advantage")
	for word in rule_keywords(u, a):
		if not keywords.has(word):
			keywords.append(word)

	var first := description.duplicate()
	first.append_array(with_weapon)
	var pages: Array[String] = [_plain("\n".join(first))]
	var page_pips: Array = []
	for t in range(1, tier_count(a) + 1):
		var pips := energy_pips(a, t)
		page_pips.append(pips if not pips.is_empty() else [CostPips.NONE])
		if t > 1:
			pages.append(_plain(tiers[t - 1]) if t - 1 < tiers.size() else "")

	var strip: Array[String] = []
	var requirement := requirement_line(u, a)
	if requirement != "":
		strip.append(requirement)
	var footer: Array[String] = []
	if u != null and u.on_cooldown(a):
		footer.append("On cooldown: ready in %s" % turns_str(u.cooldown_left(a)))
	elif u != null and not u.can_use(a):
		footer.append("Not enough AP (have %s)" % ap_str(u.ap) if not u.can_afford(u.ap_cost_of(a)) else "Not enough Energy (have %d)" % u.energy_held())
	var hints: Array[String] = []   # the tier tabs say 1 2 3 themselves (owner, 2026-11-19: the hint was redundant)
	if not keywords.is_empty():
		hints.append("Alt: rules")

	var weapon = u.weapon_for(a) if u != null else null
	return {
		"card": true,
		"title": a.display_name,
		"subtitle": type_line(u, a),
		"banner": Palette.MAGIC_BARRIER if a.damage_type == Ability.DamageType.MAGICAL else Palette.PHYSICAL_ARMOR,
		"cost": cost_pips(u, a),
		"icon": weapon.icon if weapon != null and weapon.ability == a else null,
		"skill_icon": Icons.skill_icon(a, weapon),
		"skill_color": Icons.skill_color(a),
		"initials": _initials(a.display_name),
		"stat_rows": stat_rows(u, a),
		"pages": pages,
		"page_pips": page_pips,
		"strip": strip,
		"cooldown": a.cooldown_turns,
		"footer": footer,
		"hints": [("  ").join(hints)] if not hints.is_empty() else [],
		"keywords": keywords,
	}

## "Chain Arc" -> "CA", "Thunder" -> "T".
static func _initials(text: String) -> String:
	var out := ""
	for word in text.split(" ", false):
		out += word.left(1).to_upper()
	return out.left(3)
