extends RefCounted
## Gear rolls and gold for a won encounter. Static, pure logic, every roll comes from the rng you pass in.
## The base items in data/items/*.tres are never touched: a roll works on a duplicate().
## Item has no rarity field, so the rolled rarity is kept as metadata on the copy: item.get_meta("rarity").

const Ability = preload("res://scripts/battle/ability.gd")
const Item = preload("res://scripts/inventory/item.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const Classes = preload("res://scripts/run/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")

enum Rarity { COMMON, UNCOMMON, RARE }
const RARITY_NAMES: Array[String] = ["Common", "Uncommon", "Rare"]

## Rarity weights [common, uncommon, rare] at depth 0 and at the boss layer. Linear in between.
const ODDS_SHALLOW: Array[float] = [80.0, 18.0, 2.0]
const ODDS_DEEP: Array[float] = [30.0, 45.0, 25.0]
## Flat bonus per rarity: to every defense pool the base item already has, and to a damaging weapon's damage_bonus.
const DEFENSE_BONUS: Array[int] = [0, 2, 5]
const DAMAGE_BONUS: Array[int] = [0, 1, 3]

## An elite or boss rolls as if it sat this many layers deeper.
const ELITE_RARITY_BONUS := 3
const BOSS_RARITY_BONUS := 6
const BOSS_ROLLS := 3
## The three cards after a fight (docs/decisions/2026-11-02-rewards-and-builds.md).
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
	var bonus := rarity_bonus_for(node)
	var out: Array[Item] = []
	var used := {}
	while out.size() < count:
		var is_cursed := rng.randf() < CURSED_CHANCE
		var base: Item = _cursed[rng.randi() % _cursed.size()] if is_cursed else pool[rng.randi() % pool.size()]
		if used.has(base):
			continue
		used[base] = true
		out.append(base.duplicate() as Item if is_cursed else _roll_from(rng, base, node.depth(), bonus))
	if not _living(party).is_empty():
		var usable := out.filter(func(it: Item) -> bool: return usable_by(it, party)).size()
		for i in out.size():
			if usable >= USABLE_MIN:
				break
			if usable_by(out[i], party):
				continue
			var swap := _usable_base(rng, party, used)
			used[swap] = true
			out[i] = _roll_from(rng, swap, node.depth(), bonus)
			usable += 1
	return out

static func _usable_base(rng: RandomNumberGenerator, party: Array, used: Dictionary) -> Item:
	var pool := base_items().filter(func(it: Item) -> bool: return not used.has(it) and usable_by(it, party))
	return pool[rng.randi() % pool.size()]

static func _living(party: Array) -> Array:
	return party.filter(func(m) -> bool: return m.current_hp > 0)

## Could a living member wear this right now? Its class and stats both count, level-up stats included.
static func usable_by(item: Item, party: Array) -> bool:
	for m in _living(party):
		var check := Equipment.new()
		Classes.apply_limits(check, Classes.id_of(m))
		var ud = m.unit_data
		var stats: Array[StringName] = [&"str", &"dex", &"con", &"int", &"wis"]
		var mods: Array = [ud.str_mod, ud.dex_mod, ud.con_mod, ud.int_mod, ud.wis_mod]
		for k in stats.size():
			mods[k] += int(m.stat_bonus.get(stats[k], 0))
		check.mods.assign(mods)
		if check.requirement_error(item) == "":
			return true
	return false

## Gold for passing on all three cards: half of a plain battle's reward at this depth.
static func skip_gold(node: RunMap.MapNode) -> int:
	return (SKIP_GOLD_BASE + SKIP_GOLD_PER_LAYER * node.depth()) / 2

## False when the bag has no room: the card stays open, so the item isn't lost.
static func take(item: Item, bag: Object) -> bool:
	return bag.add(item) != null

## A Rarity value. `rarity_bonus` counts as extra layers of depth.
static func roll_rarity(rng: RandomNumberGenerator, layer: int, rarity_bonus: int = 0) -> int:
	var t := clampf(float(layer + rarity_bonus) / RunTuning.BOSS_LAYER, 0.0, 1.0)
	var weights: Array[float] = []
	var total := 0.0
	for i in RARITY_NAMES.size():
		weights.append(lerpf(ODDS_SHALLOW[i], ODDS_DEEP[i], t))
		total += weights[i]
	var roll := rng.randf() * total
	for i in weights.size():
		roll -= weights[i]
		if roll < 0.0:
			return i
	return weights.size() - 1

static func roll_item(rng: RandomNumberGenerator, layer: int, rarity_bonus: int = 0) -> Item:
	var bases := base_items()
	var base: Item = bases[rng.randi() % bases.size()]
	return _roll_from(rng, base, layer, rarity_bonus)

static func _roll_from(rng: RandomNumberGenerator, base: Item, layer: int, rarity_bonus: int) -> Item:
	var rarity := roll_rarity(rng, layer, rarity_bonus)
	var item := base.duplicate() as Item
	var defense: int = DEFENSE_BONUS[rarity]
	if item.physical_armor > 0:
		item.physical_armor += defense
	if item.magic_barrier > 0:
		item.magic_barrier += defense
	if item.physical_armor == 0 and item.magic_barrier == 0 and not item.is_weapon():
		item.magic_barrier = defense  # a bare ring or amulet gains a barrier
	var damage: int = DAMAGE_BONUS[rarity]
	if damage > 0 and item.ability != null and not item.ability.damage_dice.is_empty():
		var ability := item.ability.duplicate() as Ability  # the base's Ability stays as it was
		ability.damage_bonus += damage
		item.ability = ability
	item.display_name = "%s %s" % [RARITY_NAMES[rarity], base.display_name]
	item.set_meta("rarity", rarity)
	return item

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

static func rarity_bonus_for(node: RunMap.MapNode) -> int:
	match node.type:
		RunMap.NodeType.ELITE, RunMap.NodeType.MINIBOSS:
			return ELITE_RARITY_BONUS
		RunMap.NodeType.BOSS:
			return BOSS_RARITY_BONUS
	return 0
