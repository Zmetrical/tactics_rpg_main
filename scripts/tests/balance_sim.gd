extends SceneTree
## godot --headless -s res://scripts/tests/balance_sim.gd  (roadmap Phase 1). Prints case | level | win% | HP left% | avg unit turns.
## Fights on the real Battle, Rules and Unit code, on a flat map, with the starting party in starting gear driven by the enemy AI.
## A human with skills and recruits does far better, so read the shape, not the absolute numbers. Never touches the run save.
## SIM_PARTY=fighter,mage,... picks the party (unit file names) to hunt for one that wins everything; SIM_FIGHTS and SIM_CASES=boss,miniboss cut a run down.
## SIM_WEAPON=mace (an item file) arms the party's first member with it, ignoring class and stat limits, to compare weapon families on the same seeds.
## SIM_NO_TIERS=1 turns stack consuming off, to compare on the same seeds. The last columns count status tiers landed per fight, and party turns lost to Stun.
## Level 7 cases wear castle gear: the party spends a run's gold (run_gold) down its build lists (data/rivals/build_lists.gd) through
## BoardAI.buy_next, as a rival would. SIM_GEAR=start keeps the starting kit at every level. It judges shape only.
const RunStateScript = preload("res://scripts/run/run_state.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const BoardAI = preload("res://scripts/board/board_ai.gd")
const Item = preload("res://scripts/inventory/item.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var FIGHTS := 30
const FLASKS := 2   # rescue charges per unit
const TURN_LIMIT := 150  # counts as a loss; also keeps the synchronous turn chain inside the call stack limit
const LEVELS: Array[int] = [4, 7]
## From this level a case's party wears castle gear.
const CASTLE_LEVEL := 7
const MAP_W := 12
const MAP_H := 10
var PARTY: Array[String] = ["res://data/units/fighter.tres", "res://data/units/ranger.tres", "res://data/units/mage.tres"]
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
	if OS.get_environment("SIM_PARTY") != "":
		PARTY.clear()
		for n in OS.get_environment("SIM_PARTY").split(","):
			PARTY.append("res://data/units/%s.tres" % n)
	if OS.get_environment("SIM_FIGHTS").is_valid_int():
		FIGHTS = int(OS.get_environment("SIM_FIGHTS"))
	var only := OS.get_environment("SIM_CASES").split(",", false)
	if OS.get_environment("SIM_NO_TIERS") != "":
		for s in SkillCatalog.all():
			s.consumes_stacks = false
	print("party %s" % ", ".join(PARTY.map(func(p: String) -> String: return p.get_file().get_basename())))
	print("gold over a run (one fight a layer, castle layers elite, the boss): %d" % run_gold())
	_print_castle_gear()
	print("case | level | win% | HP left% | avg unit turns")
	for c in CASES:
		if not only.is_empty() and not only.has(String(c[0])):
			continue
		for level in LEVELS:
			_run_case(c[0], c[1], c[2], level)
	quit(0)

func _run_case(label: String, type: int, depth: int, level: int) -> void:
	var wins := 0
	var hp_left := 0.0
	var turns := 0
	var lost_in_wins := 0
	var crippled := 0
	var broken := 0
	var party_stunned := 0
	var energy := {"pips": 0, "drained": 0, "ruptures": 0, "lost_pips": 0}
	for i in FIGHTS:
		var r := _fight(type, depth, level, i * 7919 + depth * 31 + level)
		wins += 1 if r["won"] else 0
		hp_left += float(r["hp"])
		turns += int(r["turns"])
		lost_in_wins += int(r["lost"]) if r["won"] else 0
		crippled += int(r["crippled"])
		broken += int(r["broken"])
		party_stunned += int(r["party_stunned"])
		for key: String in energy:
			energy[key] += int(r[key])
	print("%s | %d | %d | %d | %d | lost per win %.1f | crippled %.1f broken %.1f party stunned %.1f | pips %.1f drained %.1f ruptures %.1f wasted %.1f" % [label, level, roundi(100.0 * wins / FIGHTS), roundi(100.0 * hp_left / FIGHTS), turns / FIGHTS, float(lost_in_wins) / maxi(wins, 1),
			float(crippled) / FIGHTS, float(broken) / FIGHTS, float(party_stunned) / FIGHTS,
			float(energy["pips"]) / FIGHTS, float(energy["drained"]) / FIGHTS, float(energy["ruptures"]) / FIGHTS, float(energy["lost_pips"]) / FIGHTS])
	print("  per fight: %.1f windows, reactions party %.1f, enemies %.1f" % [float(_windows_seen) / FIGHTS, float(_reactions[Unit.Side.PLAYER]) / FIGHTS, float(_reactions[Unit.Side.ENEMY]) / FIGHTS])
	_reactions = {Unit.Side.PLAYER: 0, Unit.Side.ENEMY: 0}
	_windows_seen = 0

var _reactions := {Unit.Side.PLAYER: 0, Unit.Side.ENEMY: 0}
var _windows_seen := 0

func _flat_grid() -> Grid:
	var g := Grid.new()
	for x in MAP_W:
		for y in MAP_H:
			g.set_tile(Vector2i(x, y), 0)
	return g

## Gold a run pays on a path of one fight a layer: battles through the regular layers, elites on the castle layers, then the boss.
static func run_gold() -> int:
	var gold := RunTuning.START_GOLD
	var avg := (RunTuning.BATTLE_GOLD_MIN + RunTuning.BATTLE_GOLD_MAX) / 2
	for depth in RunTuning.BOSS_LAYER:
		var fight := avg + RunTuning.GOLD_PER_LAYER * depth
		gold += fight * (RunTuning.ELITE_GOLD_MULT if depth >= RunTuning.LAYERS else 1)
	return gold + RunTuning.BOSS_GOLD

## The party spends run_gold() down its build lists, one affordable step at a time, as a rival does.
func _castle_gear(members: Array) -> void:
	var buyer := BoardActor.new()
	buyer.party = members
	buyer.gold = run_gold()
	var guard := 0
	while guard < 200 and BoardAI.buy_next(buyer):
		guard += 1

## What a castle party ends up wearing: upgraded items and artifacts per member, and the gold left.
func _print_castle_gear() -> void:
	var rng := RandomNumberGenerator.new()
	var members: Array = []
	for p in PARTY:
		members.append(_party_member(p, CASTLE_LEVEL, rng))
	var buyer := BoardActor.new()
	buyer.party = members
	buyer.gold = run_gold()
	while BoardAI.buy_next(buyer):
		pass
	for m in members:
		var upgraded := 0
		var artifacts := 0
		var names: Array[String] = []
		for slot in Equipment.ALL_SLOTS:
			var it: Item = m.equipment.get_item(slot)
			if it == null:
				continue
			names.append(it.display_name)
			if it.category == Item.Category.ARTIFACT:
				artifacts += 1
			elif not it.recipe.is_empty():
				upgraded += 1
		print("castle gear %s: %d upgraded, %d artifact | %s" % [m.unit_data.display_name, upgraded, artifacts, ", ".join(names)])
	print("castle gear gold left: %d" % buyer.gold)

func _party_member(path: String, level: int, rng: RandomNumberGenerator) -> Object:
	var m = RunStateScript.PartyMember.new()
	m.known_skills = []
	m.unit_data = load(path)
	m.equipment = Equipment.new()
	for it in m.unit_data.starting_equipment:
		m.equipment.try_equip(it)
	m.current_hp = int(m.unit_data.max_hp)
	Progression.set_level(m, level)
	# The player's growth is rolled by class: replace set_level's fixed gains with it.
	m.hp_bonus = 0
	m.stat_bonus = {}
	m.stat_points = 0
	for i in level - 1:
		Progression._roll_growth(m, rng)
	# One skill to start and one a level, picked blind from up to 3, as a player would be offered them.
	m.skill_picks = level
	for i in level:
		var offer: Array = PartyUnit.skill_offer(m, rng)
		if not offer.is_empty():
			PartyUnit.take_skill(m, offer[rng.randi() % offer.size()])
	m.current_hp = Progression.max_hp(m)
	return m

## -> {won, hp (party HP left as a fraction of max), turns}
func _fight(type: int, depth: int, level: int, fight_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = fight_seed
	var units: Array[Unit] = []
	var party: Array[Unit] = []
	var members: Array = []
	for k in PARTY.size():
		members.append(_party_member(PARTY[k], level, rng))
	if level >= CASTLE_LEVEL and OS.get_environment("SIM_GEAR") != "start":
		_castle_gear(members)
	for k in PARTY.size():
		var member = members[k]
		if k == 0 and OS.get_environment("SIM_WEAPON") != "":
			member.equipment.unequip(Equipment.Slot.PRIMARY)
			member.equipment.unequip(Equipment.Slot.SECONDARY)
			member.equipment.force_place(load("res://data/items/%s.tres" % OS.get_environment("SIM_WEAPON")), Equipment.Slot.PRIMARY)
		var u: Unit = PartyUnit.build(member, Vector2i(1, 3 + k))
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
	battle.reaction_decider = func(_reactor: Unit, _victim: Unit) -> bool: return true
	battle.reaction_started.connect(func(u: Unit) -> void: _reactions[u.side] += 1)
	battle.reaction_window.connect(func(_v: Unit, _s: int) -> void: _windows_seen += 1)
	var state := {"turns": 0, "won": false, "crippled": 0, "broken": 0, "party_stunned": 0, "pips": 0, "drained": 0, "ruptures": 0, "lost_pips": 0}
	battle.battle_ended.connect(func(won: bool) -> void: state["won"] = won)
	battle.log_message.connect(func(text: String) -> void:
		if text.contains(" Energy") and text.contains(" gains "):
			state["pips"] += 1
		elif text.ends_with("is Drained"):
			state["drained"] += 1
		elif text.ends_with("ruptures!"):
			state["ruptures"] += 1
		elif text.ends_with("Energy lost"):
			state["lost_pips"] += 1
		elif text.ends_with("3 stacks spent"):
			state["crippled"] += 1
		elif text.ends_with("5 stacks spent"):
			state["broken"] += 1
		elif text.ends_with("loses the turn"):
			for u in party:
				if text.begins_with(u.unit_name):
					state["party_stunned"] += 1)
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
	return {"won": state["won"], "hp": hp / max_hp, "turns": state["turns"], "lost": lost, "crippled": state["crippled"], "broken": state["broken"], "party_stunned": state["party_stunned"],
			"pips": state["pips"], "drained": state["drained"], "ruptures": state["ruptures"], "lost_pips": state["lost_pips"]}
