extends RefCounted
## Rival meets and deals (rival spec v2 section 7). Static, pure. Both sides are "parties": {power, gold, sigils, keys (Array of key ids
## visible), hp_ratio, flask, campfire_near (bool), pers (Personality or null for the player), race (0..1 progress), level}.
## U(fight) = p_win x loot_value(other) - (1 - p_win) x OUT_COST - expected HP loss x hp_value; U(deal) = what the terms are worth to me
## - what I give away; accept when U(deal) + deal_bias >= U(fight). No betrayal: a truce is always kept.
const R = preload("res://data/run/rival_tuning.gd")
const Power = preload("res://scripts/run/rival/power.gd")

const PASS := &"pass"
const TOLL := &"toll"
const TRADE := &"trade"
const TRUCE := &"truce"

static func out_cost(me: Dictionary) -> float:
	return R.OUT_COST_BASE + R.OUT_COST_PER_SIGIL * float(me["sigils"])

static func loot_value(me: Dictionary, other: Dictionary) -> float:
	var gv: float = me["pers"].gold_value if me["pers"] != null else 1.0
	var rv: float = me["pers"].rivalry if me["pers"] != null else 1.0
	return float(other["gold"]) * R.GOLD_UTILITY * gv + R.SIGIL_UTILITY * float(other["sigils"]) + R.KEY_UTILITY * float((other["keys"] as Array).size()) 			+ R.ELIMINATE_UTILITY * rv

static func hp_value(me: Dictionary) -> float:
	var v := R.HP_UTILITY
	if int(me["flask"]) == 0 and not bool(me["campfire_near"]):
		v *= 2.5   # hurt with no way to heal: cautious
	return v

static func u_fight(me: Dictionary, other: Dictionary) -> float:
	var p := Power.p_win(float(me["power"]), float(other["power"]))
	var loss := clampf(R.LOSS_BASE * sqrt(float(other["power"]) / maxf(float(me["power"]), 0.001)), R.LOSS_MIN, R.LOSS_MAX) * 100.0
	return p * loot_value(me, other) - (1.0 - p) * out_cost(me) - loss * hp_value(me)

## What `deal` is worth to `me` (the side receiving `gets`, giving `gives`). deal = {kind, gold: int (paid by the proposer), item: key id,
## item_price: int, tip: bool, proposer: bool (me proposed)}.
static func u_deal(me: Dictionary, deal: Dictionary) -> float:
	var gv: float = me["pers"].gold_value if me["pers"] != null else 1.0
	var tv: float = me["pers"].time_value if me["pers"] != null else 1.0
	var mine: bool = deal.get("proposer", false)
	match deal["kind"]:
		PASS:
			return 0.0
		TOLL:
			var g := float(deal["gold"]) * R.GOLD_UTILITY * gv
			return -g if mine else g
		TRADE:
			# The proposer pays item_price gold for the other's item (a key or a Sigil).
			var iv := R.SIGIL_UTILITY if String(deal["item"]).begins_with("sigil_") else R.KEY_UTILITY
			var g := float(deal["item_price"]) * R.GOLD_UTILITY * gv
			return (iv - g) if mine else (g - iv)
		TRUCE:
			var v := R.TRUCE_UTILITY_PER_ROUND * float(R.TRUCE_ROUNDS) * tv * 0.5
			if bool(deal.get("tip", false)):
				v += R.TIP_UTILITY if not mine else -R.TIP_UTILITY * 0.3
			return v
	return 0.0

## Whether `me` accepts `deal` instead of fighting (7.3).
static func accepts(me: Dictionary, other: Dictionary, deal: Dictionary) -> bool:
	var bias: float = me["pers"].deal_bias * 20.0 if me["pers"] != null else 0.0
	return u_deal(me, deal) + bias >= u_fight(me, other)

## The toll this side would ask / offer: TOLL_BASE x depth band x toll_greed.
static func toll_amount(me: Dictionary, band: int) -> int:
	var greed: float = me["pers"].toll_greed if me["pers"] != null else 1.0
	return roundi(float(R.TOLL_BASE) * float(maxi(band, 1)) * greed)

## AI as the mover (7.3): fight when p_win >= fight_threshold and fighting beats every deal it expects the other to take; else the deal
## with the best value to it that it predicts the other accepts; else fight anyway (a refused deal ends in a fight).
## Returns {action: &"fight" / &"deal", deal}.
static func propose(me: Dictionary, other: Dictionary, band: int) -> Dictionary:
	var p := Power.p_win(float(me["power"]), float(other["power"]))
	var uf := u_fight(me, other)
	var deals: Array = [{"kind": PASS, "proposer": true}, {"kind": TRUCE, "proposer": true, "tip": false},
			{"kind": TOLL, "gold": toll_amount(me, band), "proposer": true}]
	for k in other["keys"]:
		deals.append({"kind": TRADE, "item": k, "item_price": 60 if String(k).begins_with("sigil_") else 20, "proposer": true})
	var best = null
	var best_u := -INF
	for d: Dictionary in deals:
		if d["kind"] == TOLL and int(me["gold"]) < int(d["gold"]):
			continue
		if d["kind"] == TRADE and int(me["gold"]) < int(d["item_price"]):
			continue
		var theirs := d.duplicate()
		theirs["proposer"] = false
		if not accepts(other, me, theirs):
			continue
		var u := u_deal(me, d)
		if u > best_u:
			best_u = u
			best = d
	if p >= float(me["pers"].fight_threshold) and (best == null or uf >= best_u):
		return {"action": &"fight", "deal": {}}
	if best == null:
		return {"action": &"fight", "deal": {}}
	return {"action": &"deal", "deal": best}
