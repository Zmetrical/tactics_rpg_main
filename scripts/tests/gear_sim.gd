extends SceneTree
## godot --headless --path . -s res://scripts/tests/gear_sim.gd  (roadmap Phase 6). Prints item | category | win% | difference from no item,
## then each category's mean difference per 100 gold. Puts one catalog item on every party member, on the real Battle code, and compares.
## A rough shape only: FIGHTS fights per item, and the AI party can't plan around Move, memory or most actives. Never touches the run save.
const BalanceSim = preload("res://scripts/tests/balance_sim.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Catalog = preload("res://scripts/inventory/catalog.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Member = preload("res://scripts/board/board_actor.gd").Member
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const FIGHTS := 20
const DEPTH := 3
const LEVEL := 4
const TURN_LIMIT := 150
## Every main-slot catalog item: no consumables (a stack is used up) and no line weapons (they replace the Primary).
const SKIP := [Item.Category.NONE, Item.Category.CONSUMABLE, Item.Category.WEAPON_LINE]
const PARTY: Array[String] = ["res://data/units/fighter.tres", "res://data/units/ranger.tres", "res://data/units/mage.tres"]

func _init() -> void:
	print("item | category | win% | difference")
	var base := _win_pct(null)
	print("(none) | - | %d | +0" % base)
	var by_cat := {}
	for item in Catalog.all():
		if SKIP.has(item.category):
			continue
		var pct := _win_pct(item)
		print("%s | %s | %d | %+d" % [item.display_name, Item.Category.keys()[item.category], pct, pct - base])
		var per_100 := float(pct - base) * 100.0 / float(maxi(item.total_price(), 1))
		(by_cat.get_or_add(item.category, []) as Array).append(per_100)
	print("category | items | mean difference per 100 gold")
	for c in by_cat:
		var vals: Array = by_cat[c]
		var sum := 0.0
		for v in vals:
			sum += v
		print("%s | %d | %+.1f" % [Item.Category.keys()[c], vals.size(), sum / vals.size()])
	quit()

func _win_pct(item: Item) -> int:
	var wins := 0
	for i in FIGHTS:
		wins += 1 if _fight(item, i * 7919 + 31) else 0
	return roundi(100.0 * wins / FIGHTS)

func _grid() -> Grid:
	var g := Grid.new()
	for x in 12:
		for y in 10:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _fight(item: Item, seed_value: int) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var units: Array[Unit] = []
	for k in PARTY.size():
		var m := Member.new()
		m.unit_data = load(PARTY[k])
		m.equipment = Equipment.new()
		for it in m.unit_data.starting_equipment:
			m.equipment.try_equip(it)
		Progression.set_level(m, LEVEL)
		if item != null:
			m.equipment.try_equip(item.instance())   # no class limits on a bare Equipment: the question is the item's numbers
		m.current_hp = Progression.max_hp(m)
		units.append(PartyUnit.build(m, Vector2i(1, 3 + k)))
	var node := RunMap.MapNode.new()
	node.type = RunMap.NodeType.BATTLE
	node.board_depth = DEPTH
	var enc := EncounterBuilder.build(node, rng)
	var biome = EncounterBuilder.scaled_biome(load(enc["biome_path"]), enc["enemy_scale"])
	var n := mini(rng.randi_range(biome.enemy_count_min, maxi(biome.enemy_count_min, biome.enemy_count_max)), biome.enemy_roster.size())
	for k in n:
		var e := Unit.new(biome.enemy_roster[k], Unit.Side.ENEMY, Vector2i(10 - k / 10, k % 10))
		EncounterBuilder.scale_enemy(e, enc["enemy_scale"])
		units.append(e)
	var battle := Battle.new(_grid(), units, rng)
	battle.oa_decider = func(_r: Unit, _m: Unit) -> bool: return true
	var state := {"turns": 0, "won": false}
	battle.battle_ended.connect(func(won: bool) -> void: state["won"] = won)
	battle.turn_started.connect(func(u: Unit) -> void:
		state["turns"] += 1
		if int(state["turns"]) >= TURN_LIMIT:
			battle._finish(false)
		elif u.side == Unit.Side.PLAYER:
			battle._run_ai(u))
	battle.start()
	return state["won"]
