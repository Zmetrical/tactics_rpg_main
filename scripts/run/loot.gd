extends RefCounted
## Gear picks and gold for a won encounter. Static, pure logic, every pick comes from the rng you pass in.
## Items are fixed: no rarity, no affixes. The base items in data/items/*.tres are never touched: a pick is a duplicate().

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

const ITEMS_DIR := "res://data/items"

static var _bases: Array[Item] = []
static var _cursed: Array[Item] = []

## Every non-consumable, non-cursed base item, sorted by path so the same rng gives the same pick.
static func base_items() -> Array[Item]:
	if not _bases.is_empty():
		return _bases
	var files: Array[String] = []
	for f in DirAccess.get_files_at(ITEMS_DIR):
		var file := f.trim_suffix(".remap")  # exported builds list resources as <n>.tres.remap
		if file.ends_with(".tres"):
			files.append(file)
	files.sort()
	for file in files:
		var item := load("%s/%s" % [ITEMS_DIR, file]) as Item
		if item != null and item.item_type != Item.ItemType.CONSUMABLE:
			if item.cursed:
				_cursed.append(item)
			else:
				_bases.append(item)
	return _bases

## Three different items, at least USABLE_MIN of them usable by a living member. About CURSED_CHANCE of cards are cursed.
static func offer(rng: RandomNumberGenerator, node: RunMap.MapNode, party: Array, count := OFFER_SIZE) -> Array[Item]:
	var pool := base_items()
	var out: Array[Item] = []
	var used := {}
	while out.size() < count:
		var is_cursed := rng.randf() < CURSED_CHANCE
		var base: Item = _cursed[rng.randi() % _cursed.size()] if is_cursed else pool[rng.randi() % pool.size()]
		if used.has(base):
			continue
		used[base] = true
		out.append(base.duplicate() as Item)
	if not _living(party).is_empty():
		var usable := out.filter(func(it: Item) -> bool: return usable_by(it, party)).size()
		for i in out.size():
			if usable >= USABLE_MIN:
				break
			if usable_by(out[i], party):
				continue
			var swap := _usable_base(rng, party, used)
			used[swap] = true
			out[i] = swap.duplicate() as Item
			usable += 1
	return out

static func _usable_base(rng: RandomNumberGenerator, party: Array, used: Dictionary) -> Item:
	var pool := base_items().filter(func(it: Item) -> bool: return not used.has(it) and usable_by(it, party))
	return pool[rng.randi() % pool.size()]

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

## False when the bag has no room: the card stays open, so the item isn't lost.
static func take(item: Item, bag: Object) -> bool:
	return bag.add(item) != null

## One base item at random, as a plain copy. `layer` and `bonus` are kept so callers need no change.
static func roll_item(rng: RandomNumberGenerator, _layer: int, _bonus: int = 0) -> Item:
	var bases := base_items()
	return bases[rng.randi() % bases.size()].duplicate() as Item

## Gold for winning at `node`: battle 15-25 + 5 per layer, elite x2, boss flat.
static func gold_for(node: RunMap.MapNode, rng: RandomNumberGenerator) -> int:
	if node.type == RunMap.NodeType.BOSS:
		return RunTuning.BOSS_GOLD
	var gold := rng.randi_range(RunTuning.BATTLE_GOLD_MIN, RunTuning.BATTLE_GOLD_MAX) + RunTuning.GOLD_PER_LAYER * node.depth()
	if node.type == RunMap.NodeType.ELITE or node.type == RunMap.NodeType.MINIBOSS:
		gold *= RunTuning.ELITE_GOLD_MULT
	return gold

static func rolls_for(node: RunMap.MapNode) -> int:
	return BOSS_ROLLS if node.type == RunMap.NodeType.BOSS else RunTuning.REWARD_ITEMS
