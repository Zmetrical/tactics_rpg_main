extends SceneTree
## godot --headless --path . -s res://scripts/tools/gear_sim.gd  (roadmap Phase 6). Prints item | win% | difference from no item.
## Puts one stat or cursed item on the whole party, on the real Battle code, and compares. A rough shape only: 30 fights per case, and the
## AI party can't plan around Move or memory. Never touches the run save.
const BalanceSim = preload("res://scripts/tools/balance_sim.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Member = preload("res://scripts/run/board/board_actor.gd").Member
const PartyUnit = preload("res://scripts/run/progression/party_unit.gd")
const Progression = preload("res://scripts/run/progression/progression.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const FIGHTS := 30
const DEPTH := 3
const LEVEL := 4
const TURN_LIMIT := 150
const ITEMS: Array[String] = ["", "boots_of_haste", "climbing_hooks", "quickening_ring", "mind_ring", "stamina_charm", "warded_cloak", "chain_coat",
		"blood_ring", "heavy_plate", "reckless_boots", "glass_charm", "hollow_crown", "leaden_ring"]
const PARTY: Array[String] = ["res://data/units/fighter.tres", "res://data/units/ranger.tres", "res://data/units/mage.tres"]

func _init() -> void:
	print("item | win% | difference")
	var base := -1
	for file in ITEMS:
		var wins := 0
		for i in FIGHTS:
			wins += 1 if _fight(file, i * 7919 + 31) else 0
		var pct := roundi(100.0 * wins / FIGHTS)
		if base < 0:
			base = pct
		print("%s | %d | %+d" % [file if file != "" else "(none)", pct, pct - base])
	quit()

func _grid() -> Grid:
	var g := Grid.new()
	for x in 12:
		for y in 10:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _fight(file: String, seed_value: int) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var units: Array[Unit] = []
	for k in PARTY.size():
		var m := Member.new()
		m.unit_data = load(PARTY[k])
		m.equipment = Equipment.new()
		m.equipment.mods.assign([5, 5, 5, 5, 5])
		for it in m.unit_data.starting_equipment:
			m.equipment.try_equip(it)
		Progression.set_level(m, LEVEL)
		if file != "":
			var extra: Resource = load("res://data/items/%s.tres" % file)
			extra = extra.duplicate()
			extra.armor_type = 0   # the question is the item's numbers, whoever wears it
			extra.req_str = 0
			m.equipment.try_equip(extra)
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
