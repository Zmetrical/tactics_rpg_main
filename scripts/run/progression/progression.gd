extends RefCounted
## EXP and levels (rival spec v2 section 8), the same for the player's party and the rivals'. Static, pure.
## A member is any object with the PartyMember growth fields: unit_data, current_hp, level, exp, discipline_points, stat_points,
## rank_bonus, stat_bonus, hp_bonus (RunState.PartyMember, BoardActor.Member).
const Classes = preload("res://scripts/run/progression/classes.gd")
const P = preload("res://data/run/progression_tuning.gd")

## EXP each living member gets for a won fight of `source` (&"battle", &"elite", ... see EXP_BY_SOURCE) at `depth`.
## `rival_level` = the beaten rival party's average level (rival fights only).
static func exp_for(source: StringName, depth: int, rival_level := 1.0) -> int:
	var base := float(P.EXP_BY_SOURCE.get(source, 10))
	if source == &"rival":
		base += P.RIVAL_EXP_PER_LEVEL * rival_level
	var band := 0 if depth <= 2 else (1 if depth <= 5 else 2)
	return roundi(base * (1.0 + float(band) * P.EXP_DEPTH_SCALE))

## Worn gear counts: a cursed -HP item lowers it while worn. Never below 1.
static func max_hp(m: Object) -> int:
	var gear := int(m.equipment.total_defense(&"hp_bonus")) if m.equipment != null else 0
	return maxi(int(m.unit_data.max_hp) + int(m.hp_bonus) + gear, 1)

## Gives `amount` EXP to every member (KO'd ones half) and levels them up. Returns
## [{member, from, to}] for every member that gained a level (points to spend wait in discipline_points / stat_points).
static func grant(members: Array, amount: int) -> Array:
	var out: Array = []
	for m in members:
		var gain := amount if m.current_hp > 0 else amount / 2
		m.exp += gain
		var from: int = m.level
		while m.level < P.LEVEL_EXP.size() and m.exp >= P.LEVEL_EXP[m.level]:
			m.level += 1
			m.hp_bonus += P.LEVEL_HP
			if m.current_hp > 0:
				m.current_hp += P.LEVEL_HP
			m.discipline_points += 1
			if P.STAT_LEVELS.has(m.level):
				m.stat_points += 1
		if m.level > from:
			out.append({"member": m, "from": from, "to": m.level})
	return out

static func spend_discipline(m: Object, disc: StringName) -> bool:
	if m.discipline_points <= 0 or not Classes.can_spend(m, disc):
		return false
	m.discipline_points -= 1
	m.rank_bonus[disc] = int(m.rank_bonus.get(disc, 0)) + 1
	return true

static func spend_stat(m: Object, stat: StringName) -> bool:
	if m.stat_points <= 0:
		return false
	m.stat_points -= 1
	m.stat_bonus[stat] = int(m.stat_bonus.get(stat, 0)) + 1
	return true

## Total rank in `disc`: UnitData's plus level-up ranks.
static func rank(m: Object, disc: StringName) -> int:
	var base: Dictionary = m.unit_data.discipline_ranks
	return int(base.get(disc, base.get(String(disc), 0))) + int(m.rank_bonus.get(disc, 0))

## The member's main discipline (its highest UnitData rank), &"warrior" when it has none.
static func main_discipline(m: Object) -> StringName:
	var best := &"warrior"
	var top := -1
	for k in m.unit_data.discipline_ranks:
		if int(m.unit_data.discipline_ranks[k]) > top:
			top = int(m.unit_data.discipline_ranks[k])
			best = StringName(k)
	return best

## AI spending (8.2): a discipline the plan needs first, else the member's main one, else its class's first; stats by preference order.
## Then it promotes to the class's first choice as soon as it can.
static func auto_spend(m: Object, stat_prefs: Array, need_disc: StringName = &"") -> void:
	while m.discipline_points > 0:
		var pick := need_disc if need_disc != &"" and Classes.can_spend(m, need_disc) else main_discipline(m)
		if not Classes.can_spend(m, pick):
			pick = Classes.def_of(m)["disciplines"][0]
		spend_discipline(m, pick)
	while m.stat_points > 0:
		spend_stat(m, stat_prefs[0] if not stat_prefs.is_empty() else &"con")
	if Classes.can_promote(m):
		Classes.promote(m, Classes.def_of(m)["promotes_to"][0])

## Sets a fresh member to `level` with its EXP and every point spent on its main discipline and best stat (recruits, 9).
static func set_level(m: Object, level: int, stat_prefs: Array = []) -> void:
	var lv := clampi(level, 1, P.LEVEL_EXP.size())
	m.exp = P.LEVEL_EXP[lv - 1]
	grant([m], 0)
	auto_spend(m, stat_prefs if not stat_prefs.is_empty() else [&"con"])
