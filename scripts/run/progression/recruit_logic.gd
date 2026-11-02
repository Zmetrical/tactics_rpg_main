extends RefCounted
## Recruiting (rival spec v2 section 9), shared by the player and the rivals. Static, pure.
## Offers live on the room's MapNode (`recruit_offers`, like shop_stock): rolled on the first visit by anyone, kept, and a recruited offer is
## gone for everyone. Offer = {unit: path, level, price, taken}.
const Classes = preload("res://scripts/run/progression/classes.gd")
const Recruits = preload("res://data/run/recruits.gd")
const P = preload("res://data/run/progression_tuning.gd")
const Progression = preload("res://scripts/run/progression/progression.gd")

static func offers_for(node: Object, depth: int, rng: RandomNumberGenerator) -> Array:
	if not node.recruit_offers.is_empty():
		return node.recruit_offers
	var band := 0 if depth <= 2 else (1 if depth <= 5 else 2)
	for i in P.RECRUIT_OFFERS:
		var level := 1 + band
		node.recruit_offers.append({"unit": P.RECRUIT_POOL[rng.randi() % P.RECRUIT_POOL.size()], "level": level,
				"price": P.RECRUIT_BASE_PRICE + P.RECRUIT_PRICE_PER_LEVEL * level, "taken": false})
	return node.recruit_offers

static func can_recruit(offer: Dictionary, gold: int, party_size: int) -> bool:
	return not bool(offer["taken"]) and gold >= int(offer["price"]) and party_size < P.PARTY_CAP

## Fills `member` (a fresh PartyMember / BoardActor.Member) from the offer: unit, level (points pre-spent), full HP. Marks it taken.
static func fill(member: Object, offer: Dictionary, used_names: Array = [], with_extra := false) -> void:
	member.unit_data = load(String(offer["unit"]))
	var person := Recruits.next_for(String(offer["unit"]), used_names, with_extra)
	member.member_name = person["name"] if not person.is_empty() else Recruits.spare_name(used_names.size())
	if member.equipment != null:
		Classes.apply_limits(member.equipment, Classes.id_of(member))
	Progression.set_level(member, int(offer["level"]))
	member.current_hp = Progression.max_hp(member)
	offer["taken"] = true
