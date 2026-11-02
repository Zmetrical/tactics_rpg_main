extends SceneTree
## godot --headless -s res://scripts/tools/balance_sim.gd  (roadmap Phase 1). Prints case | level | win% | HP left% | avg unit turns.
## Fights on the real Battle, Rules and Unit code, on a flat map, with the starting party in starting gear driven by the enemy AI.
## A human with skills and recruits does far better, so read the shape, not the absolute numbers. Never touches the run save.
const ActorScript = preload("res://scripts/run/board/board_actor.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const PartyUnit = preload("res://scripts/run/progression/party_unit.gd")
const Progression = preload("res://scripts/run/progression/progression.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const FIGHTS := 30
const FLASKS := 2   # rescue charges per unit
const TURN_LIMIT := 150  # counts as a loss; also keeps the synchronous turn chain inside the call stack limit
const LEVELS: Array[int] = [4, 7]
const MAP_W := 12
const MAP_H := 10
const PARTY: Array[String] = ["res://data/units/fighter.tres", "res://data/units/ranger.tres", "res://data/units/mage.tres"]
## label, node type, depth
const CASES := [
	["battle d0", RunMap.NodeType.BATTLE, 0],
	["battle d3", RunMap.NodeType.BATTLE, 3],
	["battle d6", RunMap.NodeType.BATTLE, 6],
	["battle d8", RunMap.NodeType.BATTLE, 8],
	["elite d5", RunMap.NodeType.ELITE, 5],
	["miniboss", RunMap.NodeType.MINIBOSS, 5],
	["boss", RunMap.NodeType.BOSS, 11],
]

func _init() -> void:
	print("case | level | win% | HP left% | avg unit turns")
	for c in CASES:
		for level in LEVELS:
			_run_case(c[0], c[1], c[2], level)
	quit(0)

func _run_case(label: String, type: int, depth: int, level: int) -> void:
	var wins := 0
	var hp_left := 0.0
	var turns := 0
	var lost_in_wins := 0
	for i in FIGHTS:
		var r := _fight(type, depth, level, i * 7919 + depth * 31 + level)
		wins += 1 if r["won"] else 0
		hp_left += float(r["hp"])
		turns += int(r["turns"])
		lost_in_wins += int(r["lost"]) if r["won"] else 0
	print("%s | %d | %d | %d | %d | lost per win %.1f" % [label, level, roundi(100.0 * wins / FIGHTS), roundi(100.0 * hp_left / FIGHTS), turns / FIGHTS, float(lost_in_wins) / maxi(wins, 1)])

func _flat_grid() -> Grid:
	var g := Grid.new()
	for x in MAP_W:
		for y in MAP_H:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _party_member(path: String, level: int) -> Object:
	var m := ActorScript.Member.new()
	m.unit_data = load(path)
	m.equipment = Equipment.new()
	m.equipment.mods.assign([m.unit_data.str_mod, m.unit_data.dex_mod, m.unit_data.con_mod, m.unit_data.int_mod, m.unit_data.wis_mod])
	for it in m.unit_data.starting_equipment:
		m.equipment.try_equip(it)
	m.current_hp = int(m.unit_data.max_hp)
	Progression.set_level(m, level)
	m.current_hp = Progression.max_hp(m)
	return m

## -> {won, hp (party HP left as a fraction of max), turns}
func _fight(type: int, depth: int, level: int, fight_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = fight_seed
	var units: Array[Unit] = []
	var party: Array[Unit] = []
	for k in PARTY.size():
		var u: Unit = PartyUnit.build(_party_member(PARTY[k], level), Vector2i(1, 3 + k))
		party.append(u)
		units.append(u)
	var node := RunMap.MapNode.new()
	node.type = type
	node.board_depth = depth
	var enc := EncounterBuilder.build(node, rng)
	var biome = EncounterBuilder.scaled_biome(load(enc["biome_path"]), enc["enemy_scale"])
	var n := mini(rng.randi_range(biome.enemy_count_min, maxi(biome.enemy_count_min, biome.enemy_count_max)), biome.enemy_roster.size())
	for k in n:
		var e := Unit.new(biome.enemy_roster[k], Unit.Side.ENEMY, Vector2i(MAP_W - 2 - k / MAP_H, k % MAP_H))
		EncounterBuilder.scale_enemy(e, enc["enemy_scale"])
		units.append(e)

	var battle := Battle.new(_flat_grid(), units, rng)
	var charges := {}
	for u in party:
		charges[u] = FLASKS
	battle.rescue_flask = func(u: Unit, spend: bool) -> bool:
		if int(charges.get(u, 0)) <= 0:
			return false
		if spend:
			charges[u] -= 1
		return true
	battle.oa_decider = func(_reactor: Unit, _mover: Unit) -> bool: return true
	var state := {"turns": 0, "won": false}
	battle.battle_ended.connect(func(won: bool) -> void: state["won"] = won)
	battle.turn_started.connect(func(u: Unit) -> void:
		state["turns"] += 1
		if int(state["turns"]) >= TURN_LIMIT:
			battle._finish(false)
		elif u.side == Unit.Side.PLAYER:
			battle._run_ai(u))
	battle.start()

	var hp := 0.0
	var max_hp := 0.0
	for u in party:
		hp += maxi(u.hp, 0)
		max_hp += u.max_hp
	var lost := 0
	for u in party:
		if u.is_crystal:
			lost += 1
	return {"won": state["won"], "hp": hp / max_hp, "turns": state["turns"], "lost": lost}
