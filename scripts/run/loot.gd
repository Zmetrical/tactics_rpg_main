extends RefCounted
## Gear picks and gold for a won encounter. Static, pure logic, every pick comes from the rng you pass in.
## Items are fixed (docs/inventory/itemization.md "How items are gained"): a card is a basic or an upgraded item, upgraded
## more often deeper in (upgraded_chance), about 1 in 6 is cursed, and artifacts never appear. A pick is Item.instance().

const Catalog = preload("res://scripts/inventory/catalog.gd")
const Item = preload("res://scripts/inventory/item.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")

const BOSS_ROLLS := 3
## The three cards after a fight (docs/decisions/party/2026-11-02-rewards-and-builds.md).
const OFFER_SIZE := 3
const CURSED_CHANCE := 1.0 / 6.0
const USABLE_MIN := 2
const SKIP_GOLD_BASE := 20
const SKIP_GOLD_PER_LAYER := 5
## Upgraded share of the plain cards at depth 0 and at RunTuning.BOSS_LAYER; straight between.
const UPGRADED_START := 0.15
const UPGRADED_DEEP := 0.40
## An event's `item` bonus adds this to the upgraded chance.
const BONUS_UPGRADED := 0.2

static var _basics: Array[Item] = []
static var _upgraded: Array[Item] = []
static var _cursed: Array[Item] = []

static func _sort() -> void:
	if not _basics.is_empty():
		return
	for item in Catalog.all():
		if item.item_type in [Item.ItemType.CONSUMABLE, Item.ItemType.KEY] or item.category in [Item.Category.NONE, Item.Category.ARTIFACT]:
			continue
		if item.cursed or item.category == Item.Category.CURSED:
			_cursed.append(item)
		elif item.recipe.is_empty():
			_basics.append(item)
		else:
			_upgraded.append(item)

## Every item a card or an event may give that isn't cursed: basics, then upgraded. Sorted by path (Catalog).
static func base_items() -> Array[Item]:
	_sort()
	return _basics + _upgraded

static func upgraded_chance(depth: int) -> float:
	return lerpf(UPGRADED_START, UPGRADED_DEEP, clampf(float(depth) / float(RunTuning.BOSS_LAYER), 0.0, 1.0))

## Three different items, at least USABLE_MIN of them usable by a living member. About CURSED_CHANCE of cards are cursed.
## Each card picks its tier first and then an item of that tier not yet shown, so the shares hold whatever the pools' sizes.
static func offer(rng: RandomNumberGenerator, node: RunMap.MapNode, party: Array, count := OFFER_SIZE) -> Array[Item]:
	_sort()
	var chance := upgraded_chance(node.depth())
	var picks: Array[Item] = []
	var pools: Array = []
	for i in count:
		var pool: Array[Item] = _cursed if rng.randf() < CURSED_CHANCE else (_upgraded if rng.randf() < chance else _basics)
		var base := _draw(rng, pool, picks, [])
		if base == null:
			pool = _basics
			base = _draw(rng, pool, picks, [])
		picks.append(base)
		pools.append(pool)
	if not _living(party).is_empty():
		var usable := picks.filter(func(it: Item) -> bool: return usable_by(it, party)).size()
		for i in picks.size():
			if usable >= USABLE_MIN:
				break
			if usable_by(picks[i], party):
				continue
			var swap := _draw(rng, pools[i], picks, party)
			if swap == null:
				swap = _draw(rng, _basics, picks, party)
			if swap != null:
				picks[i] = swap
				usable += 1
	var out: Array[Item] = []
	for base in picks:
		out.append(base.instance())
	return out

## An item of `pool` not in `taken`, usable by `party` when it is given; null when none is left.
static func _draw(rng: RandomNumberGenerator, pool: Array[Item], taken: Array[Item], party: Array) -> Item:
	var left := pool.filter(func(it: Item) -> bool: return not taken.has(it) and (party.is_empty() or usable_by(it, party)))
	return left[rng.randi() % left.size()] if not left.is_empty() else null

static func _living(party: Array) -> Array:
	return party.filter(func(m) -> bool: return m.current_hp > 0)

## Could a living member wear this right now? Its class decides.
static func usable_by(item: Item, party: Array) -> bool:
	for m in _living(party):
		var check := Equipment.new()
		Classes.apply_limits(check, Classes.id_of(m))
		if check.equip_error(item) == "":
			return true
	return false

## Gold for passing on all three cards: half of a plain battle's reward at this depth.
static func skip_gold(node: RunMap.MapNode) -> int:
	return (SKIP_GOLD_BASE + SKIP_GOLD_PER_LAYER * node.depth()) / 2

## A gain goes to the first living unit with a free slot for it, else the bag. False when neither has room:
## the card stays open, so the item isn't lost. `units` are anything with equipment and current_hp (or hp).
static func take(item: Item, bag: Object, units: Array = []) -> bool:
	for u in units:
		var hp = u.get("current_hp") if "current_hp" in u else u.get("hp")
		if hp != null and int(hp) <= 0:
			continue
		var slot: int = u.equipment.first_free_for(item)
		if slot != Equipment.Slot.NONE and u.equipment.try_equip(item, slot).ok:
			return true
	return bag.add(item) != null

## One item for an event, a chest or a dig: the cards' pool without cursed items. `bonus` > 0 adds BONUS_UPGRADED.
static func roll_item(rng: RandomNumberGenerator, layer: int, bonus: int = 0) -> Item:
	_sort()
	var chance := upgraded_chance(layer) + (BONUS_UPGRADED if bonus > 0 else 0.0)
	var pool: Array[Item] = _upgraded if rng.randf() < chance and not _upgraded.is_empty() else _basics
	return pool[rng.randi() % pool.size()].instance()

## Gold for winning at `node`: a battle pays BATTLE_GOLD_MIN to MAX plus GOLD_PER_LAYER a layer, elite x2, boss flat.
## `road` = a road fight (exploration): x ROAD_GOLD_MULT.
static func gold_for(node: RunMap.MapNode, rng: RandomNumberGenerator, road := false) -> int:
	if node.type == RunMap.NodeType.BOSS:
		return RunTuning.BOSS_GOLD
	var gold := rng.randi_range(RunTuning.BATTLE_GOLD_MIN, RunTuning.BATTLE_GOLD_MAX) + RunTuning.GOLD_PER_LAYER * node.depth()
	if node.type == RunMap.NodeType.ELITE or node.type == RunMap.NodeType.MINIBOSS:
		gold *= RunTuning.ELITE_GOLD_MULT
	if road:
		gold = roundi(gold * RunTuning.ROAD_GOLD_MULT)
	return gold

static func rolls_for(node: RunMap.MapNode) -> int:
	return BOSS_ROLLS if node.type == RunMap.NodeType.BOSS else RunTuning.REWARD_ITEMS
