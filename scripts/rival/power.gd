extends RefCounted
## Party power, win chance and auto-resolve (rival spec v2 section 6). Static, pure; the rng is the only chance. Used for every AI risk
## estimate and every battle the player is not in.
## offense(member) = the mean over its best 2 usable abilities (innate + the worn weapon's) of avg damage x hit chance, damage = dice average
## + bonus + the ability stat's mod (when positive); hit = accuracy + DEX x ACCURACY_PER_DEX for attack rolls (5..95%), SAVE_HIT for saves.
## defense(member) = current HP / (1 - the mean cut of its Armor and Barrier) (UnitData + class baseline + Primary and Main gear). power = (sum offense) x (sum defense), Lanchester.
## Flask charges add their heal to the lowest member's defense. p_win = 1 / (1 + r^-AUTO_K), r = power(a) / power(b).
const R = preload("res://data/run/rival_tuning.gd")
const CombatTuning = preload("res://scripts/battle/combat_tuning.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const ClassTable = preload("res://data/run/class_table.gd")

const STAT_KEYS: Array[StringName] = [&"str", &"dex", &"con", &"int", &"wis"]
const SAVE_HIT := 0.75
const FALLBACK_OFFENSE := 3.0

static func _mod(m: Object, stat: int) -> int:
	var u = m.unit_data
	var base: int = [u.str_mod, u.dex_mod, u.con_mod, u.int_mod, u.wis_mod][stat]
	return base + (int(m.stat_bonus.get(STAT_KEYS[stat], 0)) if "stat_bonus" in m else 0)

static func dice_avg(d: String) -> float:
	var t := d.strip_edges().to_lower()
	if t == "" or not t.contains("d"):
		return float(t.to_int()) if t.is_valid_int() else 0.0
	var parts := t.split("d")
	var n := maxi(parts[0].to_int(), 1) if parts[0] != "" else 1
	var s := parts[1].split("+")[0].to_int()
	return float(n) * float(s + 1) * 0.5

static func _abilities(m: Object) -> Array:
	var out: Array = []
	out.append_array(m.unit_data.abilities)
	if m.equipment != null:
		var w = m.equipment.get_item(Equipment.Slot.PRIMARY)
		if w != null and w.ability != null:
			out.append(w.ability)
	return out

static func ability_value(m: Object, a: Object) -> float:
	var dmg := dice_avg(String(a.damage_dice)) + float(a.damage_bonus) + float(maxi(_mod(m, int(a.stat)), 0))
	var hit := SAVE_HIT
	if int(a.roll) == 0:   # Ability.Roll.ATTACK
		hit = clampf(float(int(a.accuracy) + _mod(m, 1) * CombatTuning.ACCURACY_PER_DEX), CombatTuning.HIT_CHANCE_MIN, CombatTuning.HIT_CHANCE_MAX) / 100.0
	return dmg * hit

static func offense(m: Object) -> float:
	if m.current_hp <= 0:
		return 0.0
	var vals: Array[float] = []
	for a in _abilities(m):
		if String(a.damage_dice) != "" or int(a.damage_bonus) > 0:
			vals.append(ability_value(m, a))
	if vals.is_empty():
		return FALLBACK_OFFENSE + float(maxi(_mod(m, 0), _mod(m, 1)))
	vals.sort()
	vals.reverse()
	var n := mini(2, vals.size())
	var sum := 0.0
	for i in n:
		sum += vals[i]
	return sum / float(n)

static func defense(m: Object) -> float:
	if m.current_hp <= 0:
		return 0.0
	var pools: Array = ClassTable.POOL_BASELINE[int(Classes.def_of(m)["armor"])]
	var arm := int(m.unit_data.physical_armor) + int(pools[0])
	var bar := int(m.unit_data.magic_barrier) + int(pools[1])
	if m.equipment != null:
		for slot in Equipment.ACTIVE_SLOTS:
			var it = m.equipment.get_item(slot)
			if it != null:
				arm += int(it.physical_armor)
				bar += int(it.magic_barrier)
	# Effective HP: Armor and Barrier cut hits, weighed evenly.
	var cut := 0.5 * (_cut(arm) + _cut(bar))
	return float(m.current_hp) / maxf(1.0 - cut, 0.1)

## Unit.cut_for, kept here so this static helper needs no Unit.
static func _cut(points: int) -> float:
	var x := float(points)
	var cut := x / (x + CombatTuning.RESIST_K) if x >= 0.0 else x / (CombatTuning.RESIST_K - x)
	return clampf(cut, CombatTuning.RESISTANCE_MIN, CombatTuning.RESISTANCE_MAX)

## `flask_heal` = total HP the party's flask charges can still heal (0 = ignore).
static func party_power(members: Array, flask_heal := 0.0) -> float:
	var off := 0.0
	var dfn := 0.0
	for m in members:
		off += offense(m)
		dfn += defense(m)
	return off * (dfn + flask_heal)

## Power of the enemy side a fight at `depth` puts up (calibrated against the starting party in rival_unit_test.gd: a depth-0 battle room is
## ~85% for the player's party). kind: &"battle", &"elite", &"miniboss", &"boss", &"ambush", &"wander". `abyss` = the boss's Abyss scale.
static func enemy_power(depth: int, kind: StringName, abyss := 0.0) -> float:
	var d := depth
	match kind:
		&"elite":
			d += 3
		&"miniboss":
			d += 3
		&"ambush", &"wander":
			d = maxi(d - 1, 0)
	var n := 2 + d / 4
	if kind == &"ambush" or kind == &"wander":
		n = 2 + d / 5
	var hp := R.ENEMY_HP * (1.0 + R.ENEMY_HP_PER_DEPTH * float(d))
	var off := R.ENEMY_OFF + R.ENEMY_OFF_PER_DEPTH * float(d)
	if kind == &"boss":
		return (R.ENEMY_OFF * 3.0 + 2.0 * off) * (90.0 * (1.0 + abyss) + 2.0 * hp)
	return (off * float(n)) * (hp * float(n))

static func p_win(a: float, b: float) -> float:
	if b <= 0.0:
		return 1.0
	if a <= 0.0:
		return 0.0
	return 1.0 / (1.0 + pow(a / b, -R.AUTO_K))

## Rolls a fight of `members` against `enemy` power (6.3). A win costs HP (LOSS_BASE x sqrt(enemy / mine), clamped) spread by defense share;
## KO'd members revive at 1 HP. A loss leaves everyone at 0. `flask` (charges per member) is drunk automatically for members under 30%.
static func resolve(members: Array, enemy: float, rng: RandomNumberGenerator, flask: Array = []) -> Dictionary:
	var mine := party_power(members)
	var p := p_win(mine, enemy)
	var win := rng.randf() < p
	if win:
		var loss := clampf(R.LOSS_BASE * sqrt(enemy / maxf(mine, 0.001)), R.LOSS_MIN, R.LOSS_MAX)
		for i in members.size():
			var m = members[i]
			if m.current_hp > 0:
				m.current_hp = maxi(1, m.current_hp - roundi(float(m.current_hp) * loss))
				var mx: int = m.max_hp() if m.has_method("max_hp") else int(m.unit_data.max_hp)
				if i < flask.size() and int(flask[i]) > 0 and m.current_hp < mx * 0.3:
					flask[i] = int(flask[i]) - 1
					m.current_hp = mini(mx, m.current_hp + ceili(float(mx) * 0.5))
			else:
				m.current_hp = 1
	else:
		for m in members:
			m.current_hp = 0
	return {"win": win, "p": p}

## The slot `item` would be worn in on `m` and the power it adds there: a weapon replaces Primary, anything else takes a free Main slot, or when
## Main is full replaces the Main item whose loss costs least. {"slot": NONE, "gain": 0.0} when it can't be worn or adds nothing.
## Consumables and keys are never worn this way.
static func _best_slot(members: Array, m: Object, item: Object, before: float) -> Dictionary:
	var none := {"slot": Equipment.Slot.NONE, "gain": 0.0}
	if m.equipment == null or m.current_hp <= 0 or item.item_type == Item.ItemType.CONSUMABLE or item.item_type == Item.ItemType.KEY:
		return none
	var saved = m.equipment
	var candidates: Array[int] = []
	if item.is_weapon():
		candidates.append(Equipment.Slot.PRIMARY)
	else:
		for s in Equipment.MAIN_SLOTS:
			if saved.get_item(s) == null:
				candidates = [s]
				break
		if candidates.is_empty():
			candidates.append_array(Equipment.MAIN_SLOTS)
	var best := none
	for slot in candidates:
		var eq := Equipment.new()
		eq.limit_label = saved.limit_label
		eq.allowed_weapons = saved.allowed_weapons
		eq.allowed_off_hand = saved.allowed_off_hand
		for s in Equipment.ALL_SLOTS:
			var it = saved.get_item(s)
			if it != null:
				eq.force_place(it, s)
		if not eq.try_equip(item, slot).ok:
			continue
		m.equipment = eq
		var gain := party_power(members) - before
		m.equipment = saved
		if gain > float(best["gain"]):
			best = {"slot": slot, "gain": gain}
	return best

## How much `item` would add to the party's power worn by the member it suits best (10: gear score). 0 = no gain or not wearable.
static func gear_gain(members: Array, item: Object) -> float:
	var before := party_power(members)
	var best := 0.0
	for m in members:
		best = maxf(best, float(_best_slot(members, m, item, before)["gain"]))
	return best

## Equips `item` on the member it helps most (rival auto-equip, 10). Returns every item taken off (back to the bag), or null when no one
## gains from it.
static func auto_equip(members: Array, item: Object) -> Variant:
	var before := party_power(members)
	var best_m = null
	var best_slot := Equipment.Slot.NONE
	var best := 0.0
	for m in members:
		var r := _best_slot(members, m, item, before)
		if float(r["gain"]) > best:
			best = float(r["gain"])
			best_m = m
			best_slot = int(r["slot"])
	if best_m == null:
		return null
	return best_m.equipment.try_equip(item, best_slot).displaced
