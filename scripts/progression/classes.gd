extends RefCounted
## What a member's class allows. Static, pure, no RunState, so headless tools and rivals use it too.
## A member is any object with the PartyMember growth fields plus class_id (RunState.PartyMember, BoardActor.Member).
const ClassTable = preload("res://data/run/class_table.gd")
const P = preload("res://data/run/progression_tuning.gd")

const FALLBACK := &"fighter"   # recruits from older saves whose unit has no class, such as goblins

## The member's own class, else its unit's starting class, else FALLBACK.
static func id_of(m: Object) -> StringName:
	if m.class_id != &"":
		return m.class_id
	var from_unit: StringName = m.unit_data.class_id if "class_id" in m.unit_data else &""
	return from_unit if from_unit != &"" else FALLBACK

static func def_of(m: Object) -> Dictionary:
	return ClassTable.CLASSES[id_of(m)]

## Puts saved gear on a loaded member under its class's limits. `gear` = [{item, slot}]. Returns the entries it refused,
## which the caller moves to the bag so an older save never loses an item.
static func restore_gear(m: Object, gear: Array) -> Array:
	apply_limits(m.equipment, id_of(m))
	var refused: Array = []
	for g: Dictionary in gear:
		if not m.equipment.try_equip(g["item"], int(g["slot"])).ok:
			refused.append(g)
	return refused

## Last resort for a refused item with no bag room: it stays on the member past the limits rather than vanish. Battle units still refuse it.
static func keep_worn(m: Object, entry: Dictionary) -> void:
	m.equipment.force_place(entry["item"], int(entry["slot"]))

## The member's gear after a fight: what its unit wears, under the member's limits and stats. Items refused stay out of the slots but aren't lost:
## they are returned through the second array of the caller's choosing (see explore_view._write_back).
static func rebuild_worn(m: Object, u: Object) -> Object:
	var worn = load("res://scripts/inventory/equipment.gd").new()
	apply_limits(worn, id_of(m))
	for slot: int in worn.ALL_SLOTS:
		var item = u.equipment.get_item(slot)
		if item != null and not worn.try_equip(item, slot).ok:
			worn.force_place(item, slot)
	return worn

## A class's base line: a promoted class names what it came from.
static func line_of(id: StringName) -> StringName:
	for base: StringName in ClassTable.CLASSES:
		if ClassTable.CLASSES[base]["promotes_to"].has(id):
			return base
	return id

## Does a living member match this key? A base key matches its whole line; a promoted key only itself.
static func party_has_line(party: Array, key: StringName) -> bool:
	for m in party:
		if m.current_hp > 0 and (id_of(m) == key or line_of(id_of(m)) == key):
			return true
	return false

## An event's options anyone can take: what rivals choose from.
static func without_class_options(options: Array) -> Array:
	return options.filter(func(o: Dictionary) -> bool: return not o.has("class"))

## A member's name for cards and notes: their own, else their unit's.
static func name_of(m: Object) -> String:
	return String(m.member_name) if String(m.member_name) != "" else String(m.unit_data.display_name)

## Makes `equipment` refuse what this class can't use.
static func apply_limits(equipment: Object, id: StringName) -> void:
	var c: Dictionary = ClassTable.CLASSES[id]
	equipment.limit_label = String(c["name"])
	equipment.allowed_weapons = c["weapons"]
	equipment.allowed_off_hand = c["off_hand"]

## Move, armor type and limits on a battle Unit built for this member.
static func apply_to_unit(u: Object, id: StringName) -> void:
	var c: Dictionary = ClassTable.CLASSES[id]
	u.unit_name = String(c["name"])
	u.title = String(c["name"])
	u.set_base_move(int(c["move"]))
	u.armor_type = int(c["armor"])
	var pools: Array = ClassTable.POOL_BASELINE[int(c["armor"])]
	u.set_class_pools(int(pools[0]), int(pools[1]))
	apply_limits(u.equipment, id)

static func _rank(m: Object, disc: StringName) -> int:
	var base: Dictionary = m.unit_data.discipline_ranks
	return int(base.get(disc, base.get(String(disc), 0))) + int(m.rank_bonus.get(disc, 0))

## A home discipline always. An outside one only if it is the member's single outside discipline, up to OUTSIDE_RANK_CAP.
static func can_spend(m: Object, disc: StringName) -> bool:
	var home: Array = def_of(m)["disciplines"]
	if home.has(disc):
		return true
	if _rank(m, disc) >= P.OUTSIDE_RANK_CAP:
		return false
	for d in m.rank_bonus:
		if int(m.rank_bonus[d]) > 0 and not home.has(StringName(d)) and StringName(d) != disc:
			return false
	return true

static func offered_disciplines(m: Object) -> Array[StringName]:
	var out: Array[StringName] = []
	for d: StringName in P.DISCIPLINES:
		if can_spend(m, d):
			out.append(d)
	return out

static func can_promote(m: Object) -> bool:
	return m.level >= P.PROMOTION_LEVEL and not def_of(m)["promotes_to"].is_empty()

static func promote(m: Object, id: StringName) -> bool:
	if not can_promote(m) or not def_of(m)["promotes_to"].has(id):
		return false
	m.class_id = id
	if m.equipment != null:
		apply_limits(m.equipment, id)
	return true
