extends RefCounted
## Checks (overworld-board-design-v5.md 6). Static, pure, the individual unit's numbers (never a party average).
## Pick-one (BG3): d20 + stat mod + prof >= DC, natural 20 always passes, natural 1 always fails (the SAVE spell formula).
## Everyone-rolls (hazards): every living member rolls its own save. Hard requirements (DOS2): met or not, no roll.
## `member` = RunState.PartyMember (unit_data, current_hp).
const Progression = preload("res://scripts/run/progression/progression.gd")
const T = preload("res://data/run/board_tuning.gd")

const STATS: Array[StringName] = [&"str", &"dex", &"con", &"int", &"wis"]
const STAT_LABELS := {&"str": "STR", &"dex": "DEX", &"con": "CON", &"int": "INT", &"wis": "WIS"}

static func dc_for(depth: int) -> int:
	return T.DC_EASY if depth <= 2 else (T.DC_MEDIUM if depth <= 5 else T.DC_HARD)

static func mod(member: Object, stat: StringName) -> int:
	var u = member.unit_data
	var bonus := int(member.stat_bonus.get(stat, 0)) if "stat_bonus" in member else 0
	match stat:
		&"str": return u.str_mod + bonus
		&"dex": return u.dex_mod + bonus
		&"con": return u.con_mod + bonus
		&"int": return u.int_mod + bonus
		&"wis": return u.wis_mod + bonus
	return 0

## Max HP with level-up HP (members without growth fields: UnitData's).
static func max_hp(member: Object) -> int:
	return member.max_hp() if member.has_method("max_hp") else Progression.max_hp(member)

## Rank in a discipline with level-up ranks.
static func rank(member: Object, disc: StringName) -> int:
	var base: Dictionary = member.unit_data.discipline_ranks
	var bonus := int(member.rank_bonus.get(disc, 0)) if "rank_bonus" in member else 0
	return int(base.get(disc, base.get(String(disc), 0))) + bonus

## Pass chance 0.05 .. 0.95.
static func chance(member: Object, stat: StringName, dc: int) -> float:
	var need := dc - mod(member, stat) - int(member.unit_data.prof)
	return clampf(float(21 - need) / 20.0, 0.05, 0.95)

## "STR +3, prof 2   75%" for the card.
static func chance_text(member: Object, stat: StringName, dc: int) -> String:
	return "%s %+d, prof %d   %d%%" % [STAT_LABELS[stat], mod(member, stat), int(member.unit_data.prof), roundi(chance(member, stat, dc) * 100.0)]

## -> {d20, total, pass, member}.
static func roll_pick(member: Object, stat: StringName, dc: int, rng: RandomNumberGenerator) -> Dictionary:
	var d := rng.randi_range(1, 20)
	var total := d + mod(member, stat) + int(member.unit_data.prof)
	var ok := d == 20 or (d != 1 and total >= dc)
	return {"d20": d, "total": total, "pass": ok, "member": member}

## Every living member: Array of roll_pick results.
static func roll_all(party: Array, stat: StringName, dc: int, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for m in party:
		if m.current_hp > 0:
			out.append(roll_pick(m, stat, dc, rng))
	return out

## Trap damage: `frac` of max HP (at least 1), never below 1 HP (permadeath: a run must not end on a board space). Returns the HP lost.
static func hurt(member: Object, frac: float) -> int:
	var mx := max_hp(member)
	var dmg := maxi(1, ceili(float(mx) * frac))
	var after := maxi(1, int(member.current_hp) - dmg)
	var lost := int(member.current_hp) - after
	member.current_hp = after
	return lost

## Heals `frac` of max HP (living members only). Returns the HP gained.
static func heal(member: Object, frac: float) -> int:
	if member.current_hp <= 0:
		return 0
	var mx := max_hp(member)
	var after := mini(mx, int(member.current_hp) + ceili(float(mx) * frac))
	var gained := after - int(member.current_hp)
	member.current_hp = after
	return gained

## The first living member meeting `req` (6.3), else null. Item / quest requirements return the first living member when met.
## `bag` = Inventory, `quests` = Dictionary quest id -> true (completed).
static func requirement_met(req: Dictionary, party: Array, bag: Object, quests: Dictionary) -> Object:
	var living: Array = party.filter(func(m) -> bool: return m.current_hp > 0)
	if living.is_empty():
		return null
	match req.get("kind", &""):
		&"stat":
			for m in living:
				if mod(m, req["stat"]) >= int(req["value"]):
					return m
		&"rank":
			for m in living:
				if rank(m, req["discipline"]) >= int(req["value"]):
					return m
		&"item":
			if bag != null:
				for p in bag.placements():
					if p.item.board_effect == req["item"]:
						return living[0]
		&"quest":
			if quests.has(req["quest"]):
				return living[0]
	return null
