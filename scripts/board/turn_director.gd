extends Node
## Not used by new runs while data/run/explore_tuning.gd EXPLORE_MODE is on (exploration mode, docs/exploration/exploration_mode.md); kept for the dice board and its tests.
## B4 / B5 (overworld-board-design-v5.md 5, 4.2, 6, 10.1): the player's turn on the dice board. Lives under run_map_view (board mode).
## Round: the roll card (dice items, flask) -> roll -> step by step along the spaces (fork arrows where the road splits, never back onto
## the space just left) -> pass-over stops (uncleared ELITE / MINIBOSS stop you; HUB / CAMPFIRE / SHOP ask stop or keep going; the
## castle gate stops you) -> the landing space triggers (BATTLE room, AMBUSH, EVENT, TREASURE, GOLD, TRAP, SHRINE) -> the turn ends.
## A fight or a room leaves the map (RunFlow); the scene reloads after it and resume() picks up from BoardState.phase.
## B6: locks are doors the player may open (requirement, key, quest, barricade roll), shortcuts / the lift open from their deep end,
## hidden roads are searched for. B7: lords drop Sigils, the castle gate wants 2, the Abyss grows the boss, the race ends. B8 / B9: after the
## player, the rivals (greedy stub) and wandering groups move (board_ai.gd); meets with the player are fights (negotiation is spec 2).
## Every prompt goes through the encounter card (show_choice / tumble); the view draws tokens, rings, arrows and the top bar strip.
const Crystals = preload("res://scripts/progression/crystals.gd")
const Profile = preload("res://scripts/run/profile.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const BoardState = preload("res://scripts/board/board_state.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const Dice = preload("res://scripts/board/dice.gd")
const Checks = preload("res://scripts/board/checks.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Events = preload("res://data/run/board_events.gd")
const T = preload("res://data/run/board_tuning.gd")
const ItemScript = preload("res://scripts/inventory/item.gd")
const Rules = preload("res://scripts/board/board_rules.gd")
const BoardAI = preload("res://scripts/board/board_ai.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const Power = preload("res://scripts/rival/power.gd")
const Nego = preload("res://scripts/rival/negotiation.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Recruit = preload("res://scripts/progression/recruit_logic.gd")
const ProgCfg = preload("res://data/run/progression_tuning.gd")
const RivalCfg = preload("res://data/run/rival_tuning.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")

const DICE_EFFECTS: Array[StringName] = [&"double_die", &"short_die", &"fixed_die", &"lucky_die"]
const HUB := BoardGraph.HUB_ID

var view: Node            # run_map_view.gd
var g: BoardGraph
var state: BoardState
var card: Control
var rng: RandomNumberGenerator
var busy := false         # a turn step is running (the view keeps its own input off meanwhile)

func setup(p_view: Node, p_graph: BoardGraph, p_state: BoardState, p_card: Control) -> void:
	view = p_view
	g = p_graph
	state = p_state
	card = p_card
	rng = RunState.rng

## Called once the map is up (after every scene load): finishes a fight / room the party left for, then plays turns.
func resume() -> void:
	if state.phase == BoardState.AWAY:
		_return_from_away()
	_turn_loop()

func _return_from_away() -> void:
	var node_id := state.away_node
	var notes: Array[String] = []
	_grant_exp(notes)
	if node_id >= 0 and _is_fight(node_id) and _party_alive():
		state.cleared_nodes[node_id] = true
		state.log("%s cleared" % view.room_title(node_id))
		# B6 / B7: a gate's key, a lord's Sigil.
		if g.key_drops.has(node_id):
			RunState.bag.add(BoardAI.make_key(g.key_drops[node_id]))
			notes.append("Among the spoils: an Iron Key. Somewhere a locked gate fits it.")
		if g.type_of(node_id) == RunMap.NodeType.MINIBOSS:
			var sig := BoardAI.make_sigil(g.nodes[node_id].biome)
			RunState.bag.add(sig)
			notes.append("The lord's %s is yours. Two Sigils open the castle gate (you hold %d)." % [sig.display_name, _sigils()])
		_check_quests(notes)
	if state.away_space >= 0 and _party_alive():
		state.consumed_spaces[state.away_space] = true
		view.refresh_space(state.away_space)
		state.log("Ambush beaten")
	if state.away_actor >= 0 and _party_alive():
		var a = state.actor(state.away_actor)
		if a != null:
			if a.kind == BoardActor.RIVAL:
				a.out = true
				a.out_reason = "beaten by you"
				RunState.gold += a.gold
				var took := PackedStringArray()
				for it in a.items:
					if RunState.bag.add(it) != null:
						took.append(it.display_name)
				# Gear: the best LOOT_GEAR_PICKS of what its party wore (rival spec 5.3; picked by gear score, not on the reward screen yet).
				var gear: Array = []
				for m in a.party:
					if m.equipment != null:
						for slot in Equipment.ALL_SLOTS:
							var it = m.equipment.get_item(slot)
							if it != null and it.item_type != ItemScript.ItemType.CONSUMABLE:
								gear.append(it)
				gear.sort_custom(func(x, y) -> bool: return Power.gear_gain(RunState.party, x) > Power.gear_gain(RunState.party, y))
				for i in gear.size():
					if (i < RivalCfg.LOOT_GEAR_PICKS or gear[i].has_meta(Crystals.FROM_CRYSTAL)) and RunState.bag.add(gear[i]) != null:   # a stolen crystal comes back whole
						took.append(gear[i].display_name)
				notes.append("%s is out of the race. You take %d gold%s." % [a.name, a.gold, (" and " + ", ".join(took)) if not took.is_empty() else ""])
				a.items.clear()
				a.gold = 0
				for o in state.actors:
					if o.belief != null and not o.belief.public_outs.has(a.name):
						o.belief.public_outs.append(a.name)
						o.belief.mark("rival out")
			else:
				a.out = true
				state.wander_respawns.append(state.clock() + T.WANDER_RESPAWN_ROUNDS)
				notes.append("The wandering band scatters.")
			a.meet_player = false
	state.away_node = -1
	state.away_space = -1
	state.away_actor = -1
	RunState.encounter_node = null
	state.phase = BoardState.END
	_pending_notes = notes

var _pending_notes: Array[String] = []

## EXP for the fight the party just won (rival spec 8.1), by what it fought; level-ups wait on the level-up card.
func _grant_exp(notes: Array[String]) -> void:
	if not _party_alive():
		return
	var source := &""
	var depth := 0
	var rival_lv := 1.0
	if state.away_node >= 0 and _is_fight(state.away_node):
		source = {RunMap.NodeType.BATTLE: &"battle", RunMap.NodeType.ELITE: &"elite", RunMap.NodeType.MINIBOSS: &"miniboss",
				RunMap.NodeType.BOSS: &"boss"}.get(g.type_of(state.away_node), &"battle")
		depth = g.depth_of(state.away_node)
	elif state.away_space >= 0:
		source = &"ambush"
		depth = g.spaces[state.away_space].depth
	elif state.away_actor >= 0:
		var a = state.actor(state.away_actor)
		if a == null:
			return
		depth = g.spaces[a.space].depth
		if a.kind == BoardActor.RIVAL:
			source = &"rival"
			for m in a.party:
				rival_lv += float(m.level)
			rival_lv = (rival_lv - 1.0) / float(maxi(a.party.size(), 1))
		else:
			source = &"wander"
	if source == &"":
		return
	var amount := Progression.exp_for(source, depth, rival_lv)
	var ups := Progression.grant(RunState.party, amount, rng)
	var line := "+%d EXP each." % amount
	for up in ups:
		line += " %s reached level %d!" % [Classes.name_of(up["member"]), int(up["to"])]
	notes.append(line)

## Level-up card (8.2): each member with unspent points picks a discipline (and a stat at levels 3 / 5 / 7). Points can be banked.
func _level_up_cards() -> void:
	for m in RunState.party:
		card.set_meta(&"speaker", m)   # in exploration the card hangs beside this member (docs/ui/spatial_ui.md 4.6)
		if m.growth_note != "":
			await _notice("Level Up: %s" % Classes.name_of(m), "Experience tells.", m.growth_note)
			m.growth_note = ""
		if Classes.can_promote(m):
			var opts: Array = []
			for id: StringName in Classes.def_of(m)["promotes_to"]:
				var c: Dictionary = ClassTable.CLASSES[id]
				var added: Array = c["weapons"].filter(func(w: int) -> bool: return not Classes.def_of(m)["weapons"].has(w))
				opts.append({"id": id, "label": "%s: %s armor, adds %s, move %d" % [c["name"], Weapons.armor_name(c["armor"]), Weapons.type_name(added[0]) if not added.is_empty() else "nothing", c["move"]]})
			opts.append({"id": &"later", "label": "Later"})
			var pick: StringName = await _choose("Promote: %s" % Classes.def_of(m)["name"], "Level %d: choose a class. This can't be undone." % m.level, "", opts)
			if pick != &"later":
				Classes.promote(m, pick)
		while m.discipline_points > 0:
			var opts: Array = []
			for d: StringName in Classes.offered_disciplines(m):
				opts.append({"id": d, "label": "%s  (rank %d)" % [String(d).capitalize(), Checks.rank(m, d)]})
			opts.append({"id": &"later", "label": "Later"})
			var pick: StringName = await _choose("Level Up: %s" % Classes.name_of(m), "Level %d. %d discipline point(s) to spend: ranks open locks and unlock skills." % [m.level, m.discipline_points], "+%d max HP gained" % ProgCfg.LEVEL_HP, opts)
			if pick == &"later":
				break
			Progression.spend_discipline(m, pick)
		while m.stat_points > 0:
			var opts: Array = []
			for st2: StringName in Checks.STATS:
				opts.append({"id": st2, "label": "%s %+d" % [Checks.STAT_LABELS[st2], Checks.mod(m, st2)]})
			opts.append({"id": &"later", "label": "Later"})
			var pick: StringName = await _choose("Level Up: %s" % Classes.name_of(m), "A stat point: +1 to one mod.", "", opts)
			if pick == &"later":
				break
			Progression.spend_stat(m, pick)
		while m.skill_picks > 0:
			# Last, so a rank just raised can already open something. Nothing to offer: the pick waits for a rank that does.
			var offer: Array = PartyUnit.skill_offer(m, rng)
			if offer.is_empty():
				break
			# Three compact skill cards, the same card as the hotbar's (docs/ui/hud_style_rules.md 3), with their memory cost.
			var who = PartyUnit.build(m, Vector2i.ZERO)
			var opts: Array = []
			for sk in offer:
				var tip: Dictionary = AbilityText.tooltip(who, sk)
				var rows: Array = (tip.get("stat_rows", []) as Array).duplicate()
				rows.append(["Memory", str(sk.memory_cost)])
				tip["stat_rows"] = rows
				opts.append({"id": sk.skill_id, "label": sk.display_name, "card": tip})
			opts.append({"id": &"later", "label": "Later"})
			var pick: StringName = await _choose("New Skill: %s" % Classes.name_of(m), "", "Take one. The others may come again.", opts)
			if pick == &"later":
				break
			for sk in offer:
				if sk.skill_id == pick:
					PartyUnit.take_skill(m, sk)
	card.remove_meta(&"speaker")
	card.hide()

## Completes accepted quests whose room the player just cleared: their reward opens a lock for everyone (7.4).
func _check_quests(notes: Array[String]) -> void:
	for q: Dictionary in g.quests:
		if state.quests_taken.has(q["id"]) and not state.quests_done.has(q["id"]) and state.cleared_nodes.has(int(q["goal"]["node"])):
			state.quests_done[q["id"]] = true
			state.opened_locks[int(q["reward"]["lock"])] = 0
			notes.append("Quest done: the %s is open now, for everyone." % BoardGraph.LOCK_NAMES[int(g.lock(int(q["reward"]["lock"]))["kind"])].to_lower())

func _turn_loop() -> void:
	busy = true
	for line in _pending_notes:
		await _notice("Spoils", line, "")
	card.hide()
	_pending_notes.clear()
	await _level_up_cards()
	while true:
		if state.phase == BoardState.END:
			# The AI phase (10.1): rivals, then wandering groups, then the round summary.
			var moves: Array = BoardAI.run_round(g, state, RunState.seed)
			await view.play_ai(moves)
			view.show_summary(state.summary)
			if state.race_over != "":
				RunState.end_reason = state.race_over
				view.leave_map("defeat")
				return
			state.round += 1
			state.phase = BoardState.PRE
		view.update_strip()
		var left := await _player_turn()
		if left:
			return   # the party left the map: the scene changes, resume() continues on return
	busy = false

# --- the player's turn ----------------------------------------------------------------------------------------------------

## One turn. Returns true when the party left the map (a fight / room).
func _player_turn() -> bool:
	view.focus_token()
	# Someone walked onto the party during the AI phase: the fight starts now (8, 9).
	for a in state.live_actors():
		if a.meet_player and a.space == state.space:
			if await _meet(a, false):
				return true
		elif a.meet_player:
			a.meet_player = false
	_passed.clear()
	await _level_up_cards()
	var roll := await _pre_roll()
	state.last_roll = roll
	state.steps_left = int(roll["value"])
	state.came_from = -1
	view.update_strip()
	var left := await _walk()
	if left:
		return true
	state.steps_left = 0
	state.phase = BoardState.END
	view.set_reach({})
	view.update_strip()
	return false

## The roll card: Roll, a dice item (one per turn), or the flask first (back to the card after). Returns the dice.gd result.
func _pre_roll() -> Dictionary:
	while true:
		var opts: Array = [{"id": &"roll", "label": "Roll d6"}]
		var dice_items := _dice_items()
		for it: ItemScript in dice_items:
			opts.append({"id": StringName("item:%s" % it.board_effect), "label": it.display_name})
		var hurt := _flask_targets()
		opts.append({"id": &"flask", "label": "Flask %d/%d" % [state.flask_total(), state.flask.size() * T.FLASK_CHARGES_PER_UNIT],
				"disabled": hurt.is_empty()})
		var text := "You stand at %s.\n%s" % [view.space_title(state.space), _party_line()]
		var bonus := ""
		var fast = Dice.fastest(RunState.party)
		if fast != null and fast.unit_data.spd >= T.SPD_BONUS_THRESHOLD:
			bonus = "  SPD bonus +%d (%s)" % [T.SPD_BONUS, fast.unit_data.display_name]
		var pick: StringName = await _choose("Your turn - Round %d" % state.round, text, "1d6%s" % bonus, opts)
		if pick == &"flask":
			await _drink_flask(hurt)
			continue
		var effect := &""
		var fixed := 0
		if String(pick).begins_with("item:"):
			effect = StringName(String(pick).substr(5))
			_use_dice_item(effect)
			if effect == &"fixed_die":
				var faces: Array = []
				for f in range(1, T.DIE_SIDES + 1):
					faces.append({"id": StringName(str(f)), "label": str(f)})
				fixed = int(String(await _choose("Fixed Die", "Choose the number you move.", "", faces)))
		var r := Dice.roll(effect, RunState.party, rng, fixed)
		card.tumble(int(r["sides"]), "Move %d   (%s)" % [int(r["value"]), r["text"]])
		await card.tumble_done
		view.set_reach(_reach_from(state.space, int(r["value"])))
		await get_tree().create_timer(0.7).timeout
		card.hide()
		state.log("Rolled %d" % int(r["value"]))
		return r
	return {}

func _drink_flask(targets: Array) -> void:
	var opts: Array = []
	for i: int in targets:
		var m = RunState.party[i]
		opts.append({"id": StringName(str(i)), "label": "%s  %d/%d HP" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m)]})
	opts.append({"id": &"back", "label": "Back"})
	var pick: StringName = await _choose("Flask", "Each member carries %d charge. A rest at a campfire refills it." % T.FLASK_CHARGES_PER_UNIT,
			"Heals %d%% of max HP" % roundi(T.FLASK_HEAL * 100.0), opts)
	if pick == &"back":
		return
	var i := int(String(pick))
	var m = RunState.party[i]
	var gained := Checks.heal(m, T.FLASK_HEAL)
	state.flask[i] = int(state.flask[i]) - 1
	state.log("%s drank (+%d HP)" % [Classes.name_of(m), gained])
	view.update_strip()

## Walks state.steps_left spaces. Returns true when the party left the map.
func _walk() -> bool:
	while state.steps_left > 0:
		if g.is_room_space(state.space):
			await _offer_passages(g.space_node(state.space))
		var options := legal_next(state.space, state.came_from)
		var door_of := {}   # next space -> lock id: a closed door the party may try (7)
		for dv: Vector2i in Rules.doors(g, state, state.space, state.came_from):
			door_of[dv.x] = dv.y
			options.append(dv.x)
		if options.is_empty():
			options = legal_next(state.space, -1)   # a dead end: the only way is back
		if options.is_empty():
			break
		var next: int = options[0]
		if options.size() > 1:
			next = await view.choose_fork(state.space, options, state.steps_left, door_of)
		if door_of.has(next):
			if not await _door(int(door_of[next])):
				state.steps_left = 0   # stopped in front of the door
				break
		state.came_from = state.space
		state.space = next
		state.steps_left -= 1
		await view.step_token(state.came_from, next)
		view.reveal_around(next)
		view.set_reach(_reach_from(next, state.steps_left, state.came_from))
		view.update_strip()
		# A rival or a wandering band on this space: both stop (4.2).
		var met := state.actors_at(next).filter(func(x) -> bool: return not _truce_with(x) and int(_passed.get(x.id, -1)) != next)
		if not met.is_empty():
			return await _meet(met[0], true)
		if state.steps_left > 0:
			var stop := await _pass_over(next)
			if stop == &"left":
				return true
			if stop == &"stop":
				state.steps_left = 0
				return false
	return await _land(state.space)

## Passing a space with steps left (4.2). Returns &"" (keep going), &"stop" (movement over, turn ends) or &"left" (left the map).
func _pass_over(sid: int) -> StringName:
	if not g.is_room_space(sid):
		return &""
	var id := g.space_node(sid)
	var type := g.type_of(id)
	if (type == RunMap.NodeType.BATTLE or type == RunMap.NodeType.ELITE or type == RunMap.NodeType.MINIBOSS or type == RunMap.NodeType.BOSS) and not state.is_cleared(id):
		await _notice(view.room_title(id), "%s bars the road. There is no slipping past." % _foe_line(id), "Battle - %d step(s) lost" % state.steps_left, "Fight")
		_fight(id)
		return &"left"
	if type == RunMap.NodeType.CASTLE_GATE:
		return &"" if await _castle_gate() else &"stop"
	if id == HUB or type == RunMap.NodeType.CAMPFIRE or type == RunMap.NodeType.SHOP:
		var pick: StringName = await _choose(view.room_title(id), _safe_text(id), "%d step(s) left" % state.steps_left,
				[{"id": &"stop", "label": "Stop here"}, {"id": &"go", "label": "Keep going"}])
		card.hide()
		if pick == &"go":
			return &""
		return &"left" if await _enter_safe(id) else &"stop"
	return &""

## The landing space triggers (4.2). Returns true when the party left the map.
func _land(sid: int) -> bool:
	if g.is_room_space(sid):
		var id := g.space_node(sid)
		var type := g.type_of(id)
		if id == HUB or type == RunMap.NodeType.CAMPFIRE or type == RunMap.NodeType.SHOP:
			return await _enter_safe(id)
		if type == RunMap.NodeType.CASTLE_GATE:
			await _castle_gate()
			return false
		await _search_hidden(id)
		if _is_fight(id) and not state.is_cleared(id):
			await _notice(view.room_title(id), "%s waits here." % _foe_line(id), "Battle", "Fight")
			_fight(id)
			return true
		if type == RunMap.NodeType.RIVAL_CAMP:
			await _notice("Rival Camp", "Embers still warm. A rival party calls this camp home and will be back (spec 2: rivals are not on the board yet).", "", "Continue")
		return false
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	if state.caches.has(sid):
		var c: Dictionary = state.caches[sid]
		state.caches.erase(sid)
		RunState.gold += int(c["gold"])
		var got := PackedStringArray(["%d gold" % int(c["gold"])])
		for it in c["items"]:
			if RunState.bag.add(it) != null:
				got.append(it.display_name)
		await _notice(String(c["name"]).capitalize(), "A fallen rival's pack lies by the road, still full.", ", ".join(got))
		view.refresh_space(sid)
	if state.is_consumed(sid):
		card.hide()
		return false
	match s.type:
		BoardGraph.SpaceType.AMBUSH:
			await _notice("Ambush!", "Shapes rise from the %s on both sides of the road. You are surrounded." % _cover(s.biome), "Battle - small field", "Fight")
			_ambush(sid)
			return true
		BoardGraph.SpaceType.GOLD:
			var gold := roundi(float(rng.randi_range(T.GOLD_SPACE_MIN, T.GOLD_SPACE_MAX)) * (1.0 + T.GOLD_DEPTH_SCALE * float(s.depth)))
			RunState.gold += gold
			_consume(sid)
			await _notice("Scattered Coins", "Coins glint in the dirt where someone fled in a hurry.", "+%d gold" % gold)
		BoardGraph.SpaceType.SHRINE:
			var lines := PackedStringArray()
			for m in RunState.field_party():
				var gained := Checks.heal(m, T.SHRINE_HEAL)
				if gained > 0:
					lines.append("%s +%d" % [Classes.name_of(m), gained])
			_consume(sid)
			await _notice("Wayside Shrine", "A small shrine, candles still lit. You kneel a moment.", "HP: %s" % (", ".join(lines) if not lines.is_empty() else "everyone is whole"))
		BoardGraph.SpaceType.TRAP:
			await _trap(sid)
		BoardGraph.SpaceType.TREASURE:
			await _treasure(sid)
		BoardGraph.SpaceType.EVENT:
			await _event(sid)
	card.hide()
	view.update_strip()
	return false

# --- rooms and fights -----------------------------------------------------------------------------------------------------

## HUB / CAMPFIRE / SHOP: what to do there (resting ends the movement; leaving keeps the turn over). Returns true when the party left.
func _enter_safe(id: int) -> bool:
	var type := g.type_of(id)
	var opts: Array = []
	if id == HUB or type == RunMap.NodeType.CAMPFIRE:
		opts.append({"id": &"rest", "label": "Rest"})
	if id == HUB or type == RunMap.NodeType.SHOP:
		opts.append({"id": &"shop", "label": "Shop"})
		opts.append({"id": &"recruit", "label": "Recruit (%d/%d)" % [RunState.party.size(), ProgCfg.PARTY_CAP], "disabled": RunState.party.size() >= ProgCfg.PARTY_CAP})
	if _bench_is_here() and not RunState.bench_party().is_empty():
		opts.append({"id": &"bench", "label": "Change who goes on"})
	var gk := _quest(&"q_gatekeeper")
	if id == HUB and not gk.is_empty() and not state.quests_taken.has(&"q_gatekeeper"):
		opts.append({"id": &"gatekeeper", "label": "Talk to the gatekeeper"})
	opts.append({"id": &"leave", "label": "Move on"})
	var pick: StringName = await _choose(view.room_title(id), _safe_text(id), "Safe zone", opts)
	if pick == &"recruit":
		await _recruit(id)
		return await _enter_safe(id)
	if pick == &"bench":
		await _swap_bench()
		return await _enter_safe(id)
	if pick == &"gatekeeper":
		state.quests_taken[&"q_gatekeeper"] = true
		await _notice("Gatekeeper", String(gk["text"]), "Quest: clear the %s" % view.room_title(int(gk["goal"]["node"])).to_lower())
		return await _enter_safe(id)
	card.hide()
	match pick:
		&"rest":
			if RunState.explore != null:
				RunState.explore.bench_camp = RunState.explore.location   # the bench moves to the fire you rest at
			_leave_for(id, "campfire")
			return true
		&"shop":
			if id == HUB:
				RunState.encounter_node = g.hub_shop_node()
			_leave_for(id, "shop")
			return true
	return false

## The bench waits at the campfire last rested, or at the hub before any rest.
func _bench_is_here() -> bool:
	if RunState.explore == null:
		return false
	var camp: int = RunState.explore.bench_camp
	return RunState.explore.location == (camp if camp >= 0 else RunState.explore_world.hub)

## Who waits and who walks. Someone from the bench either fills a free place or trades with someone in the field.
func _swap_bench() -> void:
	var in_opts: Array = []
	for m in RunState.bench_party():
		in_opts.append({"id": StringName(str(RunState.party.find(m))), "label": "%s  %d/%d" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m)]})
	in_opts.append({"id": &"back", "label": "Back"})
	var pick_in: StringName = await _choose("By the Fire", "Who comes along?", "%d of %d go on" % [RunState.field_party().size(), ProgCfg.FIELD_SIZE], in_opts)
	if pick_in == &"back":
		return
	var coming = RunState.party[int(String(pick_in))]
	if RunState.field_party().size() >= ProgCfg.FIELD_SIZE:
		var out_opts: Array = []
		for m in RunState.field_party():
			out_opts.append({"id": StringName(str(RunState.party.find(m))), "label": "%s  %d/%d" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m)]})
		out_opts.append({"id": &"back", "label": "Back"})
		var pick_out: StringName = await _choose("By the Fire", "Who stays?", "", out_opts)
		if pick_out == &"back":
			return
		RunState.party[int(String(pick_out))].benched = true
	coming.benched = false
	if view.has_method(&"on_party_changed"):
		view.on_party_changed()

## Returns true when the party may go on into the castle (2 Sigils, 11.2). The gate never stays open: each actor needs its own.
func _castle_gate() -> bool:
	var held := _sigils()
	if held >= 2:
		await _notice("Castle Gate", "The two Sigils fit their sockets and the gate grinds open, for you alone.", "Into the castle", "Go in")
		card.hide()
		return true
	await _notice("Castle Gate", "The gate is sealed by three locks shaped like sigils. Two would be enough to force it.\nThe lords of the three dead-end roads each hold one.",
			"Sigils held: %d / 2" % held, "Turn away")
	card.hide()
	return false

func _fight(id: int) -> void:
	card.hide()
	_leave_for(id, "battle")

func _ambush(sid: int) -> void:
	card.hide()
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	var n := RunMap.MapNode.new()
	n.type = RunMap.NodeType.BATTLE
	n.board_depth = s.depth
	n.biome = s.biome
	n.area_kind = &"ambush"
	RunState.encounter_node = n
	state.phase = BoardState.AWAY
	state.away_node = -1
	state.away_space = sid
	RunState.current_node = null
	view.leave_map("battle")

func _leave_for(id: int, scene: String) -> void:
	state.phase = BoardState.AWAY
	state.away_node = id
	state.away_space = -1
	RunState.current_node = null if id == HUB else id
	view.leave_map(scene)

# --- spaces ---------------------------------------------------------------------------------------------------------------

func _trap(sid: int) -> void:
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	var dc := Checks.dc_for(s.depth)
	var opts: Array = []
	for m in _living():
		opts.append({"id": StringName(str(RunState.party.find(m))), "label": "%s disarm  %s" % [Classes.name_of(m), Checks.chance_text(m, &"dex", dc)]})
	opts.append({"id": &"brace", "label": "Brace (everyone saves)"})
	var pick: StringName = await _choose("Trap", "A tripwire glints across the road, strung to something heavy in the brush.\nOne of you can try to disarm it.",
			"DC %d  DEX" % dc, opts)
	if pick != &"brace":
		var m = RunState.party[int(String(pick))]
		var r := Checks.roll_pick(m, &"dex", dc, rng)
		card.tumble(20, _roll_line(r, &"dex", dc))
		await card.tumble_done
		await get_tree().create_timer(0.6).timeout
		if r["pass"]:
			_consume(sid)
			await _notice("Trap Disarmed", "%s cuts the line and lowers the weight. The road is safe now." % Classes.name_of(m), "Trap removed")
			return
	var lines := PackedStringArray()
	for r in Checks.roll_all(RunState.field_party(), &"dex", dc, rng):
		var who = r["member"]
		if r["pass"]:
			lines.append("%s %d - dodged" % [who.unit_data.display_name, int(r["total"])])
		else:
			lines.append("%s %d - hit, -%d HP" % [who.unit_data.display_name, int(r["total"]), Checks.hurt(who, T.TRAP_DAMAGE)])
	await _notice("Trap Sprung", "\n".join(lines), "The trap resets. It stays until someone disarms it.")

func _treasure(sid: int) -> void:
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	var dc := Checks.dc_for(s.depth)
	# First how (6.1: a pick-one check per approach), then who.
	var how: StringName = await _choose("Treasure", "A chest sits half hidden off the road, its lock rusted shut. A good hand could do better than the lid alone.",
			"Pick: DC %d DEX   Force: DC %d STR" % [dc, dc + 2],
			[{"id": &"pick", "label": "Pick the lock"}, {"id": &"force", "label": "Force the lid"}, {"id": &"open", "label": "Just open it"}])
	var better := false
	var nothing := false
	if how != &"open":
		var stat := &"dex" if how == &"pick" else &"str"
		var who_opts: Array = []
		for c in _living():
			who_opts.append({"id": StringName(str(RunState.party.find(c))), "label": "%s  %s" % [c.unit_data.display_name, Checks.chance_text(c, stat, dc if stat == &"dex" else dc + 2)]})
		var m = RunState.party[int(String(await _choose("Treasure", "Who tries?", "DC %d  %s" % [dc if stat == &"dex" else dc + 2, Checks.STAT_LABELS[stat]], who_opts)))]
		var r := Checks.roll_pick(m, stat, dc if stat == &"dex" else dc + 2, rng)
		card.tumble(20, _roll_line(r, stat, dc if stat == &"dex" else dc + 2))
		await card.tumble_done
		await get_tree().create_timer(0.6).timeout
		better = r["pass"]
		nothing = not r["pass"] and stat == &"str"   # a forced lid can break what is inside
	_consume(sid)
	if nothing:
		await _notice("Treasure", "The lid splits and the contents with it. Splinters and broken glass.", "Nothing")
		return
	var gold := roundi(float(rng.randi_range(T.GOLD_SPACE_MIN, T.GOLD_SPACE_MAX)) * (1.0 + T.GOLD_DEPTH_SCALE * float(s.depth)) * (1.5 if better else 1.0))
	RunState.gold += gold
	var item: ItemScript = Loot.roll_item(rng, s.depth, 1 if better else 0)
	var got := "+%d gold" % gold
	if item != null and RunState.give(null, item):
		got += ", %s" % item.display_name
	await _notice("Treasure", "The chest gives up its contents." if better else "You pry the lid open.", got)

func _event(sid: int) -> void:
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	var ev: Dictionary = Events.EVENTS[absi(hash([RunState.seed, sid])) % Events.EVENTS.size()]
	var dc := Checks.dc_for(s.depth)
	var opts: Array = []
	for k in (ev["options"] as Array).size():
		var o: Dictionary = ev["options"][k]
		if o.has("class") and not Classes.party_has_line(RunState.party, o["class"]):
			continue
		opts.append({"id": StringName(str(k)), "label": String(o["label"]) + ("  (%s DC %d)" % [Checks.STAT_LABELS[o["stat"]], dc + int(o.get("dc_bonus", 0))] if o.has("stat") else "")})
	var k := int(String(await _choose(ev["title"], ev["text"], "", opts)))
	var o: Dictionary = ev["options"][k]
	var outcome: Dictionary
	if o.has("stat"):
		var odc := dc + int(o.get("dc_bonus", 0))
		var who_opts: Array = []
		for m in _living():
			who_opts.append({"id": StringName(str(RunState.party.find(m))), "label": "%s  %s" % [Classes.name_of(m), Checks.chance_text(m, o["stat"], odc)]})
		var who = RunState.party[int(String(await _choose(ev["title"], "Who tries?", "DC %d  %s" % [odc, Checks.STAT_LABELS[o["stat"]]], who_opts)))]
		var r := Checks.roll_pick(who, o["stat"], odc, rng)
		card.tumble(20, _roll_line(r, o["stat"], odc))
		await card.tumble_done
		await get_tree().create_timer(0.6).timeout
		outcome = o["pass"] if r["pass"] else o["fail"]
	else:
		outcome = o["plain"]
	_consume(sid)
	await _notice(ev["title"], outcome.get("text", ""), _apply_outcome(outcome, s.depth, dc))

## Gold / heal / hurt (everyone saves first when `save` is given) / item. Returns the outcome line.
func _apply_outcome(o: Dictionary, depth: int, dc: int) -> String:
	var parts := PackedStringArray()
	if o.has("gold"):
		var gold := roundi(float(o["gold"]) * (1.0 + T.GOLD_DEPTH_SCALE * float(depth)))
		RunState.gold = maxi(0, RunState.gold + gold)
		parts.append("%+d gold" % gold)
	if o.has("heal"):
		var total := 0
		for m in RunState.party:
			total += Checks.heal(m, float(o["heal"]))
		parts.append("+%d HP" % total)
	if o.has("hurt"):
		var hurt := 0
		var rolls: Array = Checks.roll_all(RunState.field_party(), o.get("save", &"con"), dc, rng) if o.has("save") else []
		for m in _living():
			var saved := false
			for r in rolls:
				if r["member"] == m and r["pass"]:
					saved = true
			if not saved:
				hurt += Checks.hurt(m, float(o["hurt"]))
		parts.append("-%d HP" % hurt)
	if o.has("item"):
		var item: ItemScript = Loot.roll_item(rng, depth, int(o["item"]))
		if item != null and RunState.give(null, item):
			parts.append(item.display_name)
	return ", ".join(parts)

func _consume(sid: int) -> void:
	state.consumed_spaces[sid] = true
	view.refresh_space(sid)

# --- movement rules -------------------------------------------------------------------------------------------------------

## Spaces the party may step to from `sid`, never `came_from` (5.3). Closed locks, unfound HIDDEN roads, closed shortcuts / lift / skip,
## a DROP against its fall and the castle without 2 Sigils are not choices.
func legal_next(sid: int, came_from: int) -> Array[int]:
	return Rules.legal_next(g, state, sid, came_from, &"player", _sigils())

func can_step(from: int, to: int, edge_id: int) -> bool:
	return Rules.can_step(g, state, from, to, edge_id, &"player", _sigils())

## Spaces reachable in exactly `steps` steps without stepping back (the landing candidates the rings blink), passing stops ignored.
func _reach_from(sid: int, steps: int, came_from := -1) -> Dictionary:
	var out := {}
	if steps <= 0:
		return out
	var frontier: Array = [[sid, came_from]]
	for k in steps:
		var nxt: Array = []
		var seen := {}
		for f: Array in frontier:
			var opts := legal_next(f[0], f[1])
			for o in opts:
				var key := Vector2i(o, f[0])
				if not seen.has(key):
					seen[key] = true
					nxt.append([o, f[0]])
		frontier = nxt
	for f: Array in frontier:
		out[int(f[0])] = true
	return out

# --- B6: doors, passages, hidden roads, quests -----------------------------------------------------------------------------

## A closed lock in the way (7.1): every alternative with who meets it; met ones open it, a barricade can be rolled for (DC + 2 STR),
## a key is used up. Opening costs no steps. Returns true when it opened (the party walks on), false = stopped in front of it.
func _door(lock_id: int) -> bool:
	var lk := g.lock(lock_id)
	var kind: int = lk["kind"]
	var dc := Checks.dc_for(int(lk["depth"])) + 2
	var lines := PackedStringArray()
	var opts: Array = []
	for k in (lk["reqs"] as Array).size():
		var req: Dictionary = lk["reqs"][k]
		match req["kind"]:
			&"stat":
				var who = Checks.requirement_met(req, RunState.field_party(), RunState.bag, {})
				lines.append("%s %+d  %s" % [Checks.STAT_LABELS[req["stat"]], int(req["value"]), ("(" + who.unit_data.display_name + " can)") if who != null else "(nobody)"])
				if who != null:
					opts.append({"id": StringName("req:%d" % k), "label": "%s forces it" % who.unit_data.display_name})
			&"rank":
				var who = Checks.requirement_met(req, RunState.field_party(), RunState.bag, {})
				lines.append("%s rank %d  %s" % [String(req["discipline"]).capitalize(), int(req["value"]), ("(" + who.unit_data.display_name + " can)") if who != null else "(nobody)"])
				if who != null:
					opts.append({"id": StringName("req:%d" % k), "label": "%s opens it (%s)" % [who.unit_data.display_name, String(req["discipline"]).capitalize()]})
			&"item":
				var has := Checks.requirement_met(req, RunState.field_party(), RunState.bag, {}) != null
				lines.append("Iron Key  %s" % ("(in your bag)" if has else "(not found yet)"))
				if has:
					opts.append({"id": StringName("key:%d" % k), "label": "Use the Iron Key"})
			&"quest":
				var q := _quest(req["quest"])
				var done := state.quests_done.has(req["quest"])
				lines.append("Quest: %s  %s" % ["the seal's trial" if kind == BoardGraph.LockKind.WARD else "the gatekeeper's errand", "(done)" if done else ("(taken)" if state.quests_taken.has(req["quest"]) else "")])
				if not q.is_empty() and not state.quests_taken.has(req["quest"]):
					opts.append({"id": StringName("quest:%d" % k), "label": "Take the quest"})
			&"roll":
				lines.append("Or break it: DC %d STR, one try per turn" % dc)
				for m in _living():
					opts.append({"id": StringName("roll:%d" % RunState.party.find(m)), "label": "%s tries  %s" % [Classes.name_of(m), Checks.chance_text(m, &"str", dc)]})
	opts.append({"id": &"leave", "label": "Leave it"})
	var title: String = BoardGraph.LOCK_NAMES[kind]
	var pick := String(await _choose(title, "Opens for everyone, for good, once opened.\n" + "\n".join(lines), "Opening costs no steps", opts))
	var opened := false
	if pick.begins_with("req:"):
		opened = true
	elif pick.begins_with("key:"):
		_use_key(lk["key"])
		opened = true
	elif pick.begins_with("quest:"):
		var req: Dictionary = lk["reqs"][int(pick.substr(6))]
		state.quests_taken[req["quest"]] = true
		var q := _quest(req["quest"])
		await _notice(title, String(q.get("text", "")), "Quest: clear the %s" % view.room_title(int(q["goal"]["node"])).to_lower())
	elif pick.begins_with("roll:"):
		var m = RunState.party[int(pick.substr(5))]
		var r := Checks.roll_pick(m, &"str", dc, rng)
		card.tumble(20, _roll_line(r, &"str", dc))
		await card.tumble_done
		await get_tree().create_timer(0.6).timeout
		opened = r["pass"]
	card.hide()
	if opened:
		state.opened_locks[lock_id] = 0
		state.log("%s opened" % title)
		view.on_lock_opened(lock_id)
	return opened

func _use_key(key: StringName) -> void:
	for k in RunState.bag.keys():
		if k.board_effect == key:
			RunState.bag.remove(k)
			return

func _quest(id: StringName) -> Dictionary:
	for q: Dictionary in g.quests:
		if q["id"] == id:
			return q
	return {}

## Standing at the deep end of a closed shortcut / the lift (7.2): open it? Free, ends nothing, opens for everyone.
func _offer_passages(node_id: int) -> void:
	for e in Rules.openable_passages(g, state, node_id):
		var lift: bool = e.kind == BoardGraph.EdgeKind.LIFT
		var pick: StringName = await _choose("Lift" if lift else "Shortcut",
				("An old lift cage hangs here, its counterweight jammed. Kick it free and it runs straight back to the hub."
				if lift else "A barred door in the rock, bolted on this side. Behind it a short passage leads back to where this road began."),
				"Opens for everyone, both ways", [{"id": &"open", "label": "Open it"}, {"id": &"leave", "label": "Leave it shut"}])
		card.hide()
		if pick == &"open":
			state.opened_locks[Rules.passage_key(e)] = 0
			state.log("%s opened" % ("Lift" if lift else "Shortcut"))
			view.on_passage_opened(e)

## Landing on a room at an end of an unfound HIDDEN road (3.4): one member may search (WIS, DC by depth). Found for everyone.
func _search_hidden(node_id: int) -> void:
	for e in g.node_edges(node_id):
		if e.kind != BoardGraph.EdgeKind.HIDDEN or state.found_hidden.has(e.id):
			continue
		var dc := Checks.dc_for(g.depth_of(node_id))
		var opts: Array = []
		for m in _living():
			opts.append({"id": StringName(str(RunState.party.find(m))), "label": "%s searches  %s" % [Classes.name_of(m), Checks.chance_text(m, &"wis", dc)]})
		opts.append({"id": &"leave", "label": "Move on"})
		var pick: StringName = await _choose("Something Is Off", "The wall here has a draught where no draught should be. A path, maybe, one nobody drew.", "DC %d  WIS" % dc, opts)
		if pick == &"leave":
			card.hide()
			return
		var m = RunState.party[int(String(pick))]
		var r := Checks.roll_pick(m, &"wis", dc, rng)
		card.tumble(20, _roll_line(r, &"wis", dc))
		await card.tumble_done
		await get_tree().create_timer(0.6).timeout
		card.hide()
		if r["pass"]:
			state.found_hidden[e.id] = true
			view.on_hidden_found(e)
			await _notice("Hidden Road", "Behind the brush, an old road nobody drew on any map.", "Found for everyone")
			card.hide()

# --- B8 / B9: meets ---------------------------------------------------------------------------------------------------------

## The party and a rival or a wandering band on one space: both stop. A band always fights. A rival meet (rival spec 7): the mover picks
## Fight or Negotiate (one deal: Pass, Toll, Trade, Truce); the other accepts or refuses, a refused deal is a fight. `mover` = the party
## walked onto them. Returns true when the party left the map for the battle.
func _meet(a: RefCounted, mover: bool) -> bool:
	state.steps_left = 0
	if a.kind == BoardActor.MONSTER:
		await _notice("Wandering Band", "A band of raiders %s." % ("blocks the road ahead" if mover else "catches up with you"), "Battle", "Fight")
		var n := RunMap.MapNode.new()
		n.type = RunMap.NodeType.BATTLE
		n.board_depth = a.depth + state.clock() / T.WANDER_SCALE_ROUNDS
		n.biome = g.spaces[a.space].biome
		n.area_kind = &"wander"
		_fight_actor(a, n)
		return true
	var mine := _player_view()
	var theirs: Dictionary = BoardAI.party_view(g, state, a)
	var p := Power.p_win(float(mine["power"]), float(theirs["power"]))
	var members := PackedStringArray()
	for m in a.party:
		members.append("%s Lv%d %d/%d" % [Classes.name_of(m), m.level, maxi(m.current_hp, 0), m.max_hp()])
	var seen := PackedStringArray()
	for k in theirs["keys"]:
		seen.append(_item_name(k))
	var text := "%s's party: %s.\nCarrying: %s. The winner takes everything; the loser is out of the race." % [a.name, ", ".join(members),
			", ".join(seen) if not seen.is_empty() else "nothing you can see"]
	var band := BoardGraph.band_of(g.spaces[a.space].depth)
	if not mover:
		# The rival moved onto the party: it proposes (7.1).
		var prop: Dictionary = Nego.propose(theirs, mine, band)
		if prop["action"] == &"fight":
			await _notice("Rival: " + a.name, "%s attacks!\n" % a.name + text, "Estimated odds: %d%%" % roundi(p * 100.0), "Fight")
			return _fight_rival(a)
		var deal: Dictionary = prop["deal"]
		var pick: StringName = await _choose("Rival: " + a.name, "%s offers: %s\n" % [a.name, _deal_text(deal, a.name, true)] + text,
				"Refuse and it is a fight (odds %d%%)" % roundi(p * 100.0), [{"id": &"accept", "label": "Accept"}, {"id": &"refuse", "label": "Refuse"}])
		if pick == &"refuse":
			a.grudge = true
			return _fight_rival(a)
		_apply_player_deal(a, deal, false)
		return false
	var truce := _truce_with(a)
	var pick: StringName = await _choose("Rival: " + a.name, text, "Estimated odds: %d%%" % roundi(p * 100.0),
			[{"id": &"fight", "label": "Fight", "disabled": truce}, {"id": &"talk", "label": "Negotiate"}])
	if pick == &"fight":
		a.grudge = true
		return _fight_rival(a)
	# The deal picker: the party proposes one deal; the rival weighs it against fighting with its current state (7.3).
	var deals: Array = [{"id": &"pass", "label": "Let each other pass", "deal": {"kind": Nego.PASS, "proposer": true}}]
	var toll := Nego.toll_amount(mine, band)
	deals.append({"id": &"toll", "label": "Pay a toll: %d gold" % toll, "deal": {"kind": Nego.TOLL, "gold": toll, "proposer": true},
			"disabled": RunState.gold < toll})
	for k in theirs["keys"]:
		var price := 60 if String(k).begins_with("sigil_") else 20
		deals.append({"id": StringName("trade:" + String(k)), "label": "Buy their %s: %d gold" % [_item_name(k), price],
				"deal": {"kind": Nego.TRADE, "item": k, "item_price": price, "proposer": true}, "disabled": RunState.gold < price})
	deals.append({"id": &"truce", "label": "Truce for %d rounds (share a route)" % RivalCfg.TRUCE_ROUNDS, "deal": {"kind": Nego.TRUCE, "tip": true, "proposer": true}})
	var opts: Array = []
	for d: Dictionary in deals:
		opts.append({"id": d["id"], "label": d["label"], "disabled": d.get("disabled", false)})
	var chosen: StringName = await _choose("Negotiate", "Offer %s one deal. If they refuse, it comes to blows." % a.name, "", opts)
	var deal: Dictionary = {}
	for d: Dictionary in deals:
		if d["id"] == chosen:
			deal = d["deal"]
	var for_them := deal.duplicate()
	for_them["proposer"] = false
	if Nego.accepts(theirs, mine, for_them):
		await _notice("Rival: " + a.name, "%s agrees." % a.name, _deal_text(deal, a.name, false))
		_apply_player_deal(a, deal, true)
		card.hide()
		return false
	await _notice("Rival: " + a.name, "%s refuses. Steel it is." % a.name, "Battle", "Fight")
	return _fight_rival(a)

## The party's side as negotiation.gd sees it (what a rival can see of it: no bag beyond keys / Sigils).
func _player_view() -> Dictionary:
	var keys: Array = []
	for k in RunState.bag.keys():
		keys.append(k.board_effect)
	var lv := 0.0
	for m in RunState.party:
		lv += float(m.level)
	return {"power": Power.party_power(RunState.party), "gold": RunState.gold, "sigils": _sigils(), "keys": keys,
			"hp_ratio": 1.0, "flask": state.flask_total(), "campfire_near": true, "pers": null, "level": lv / float(maxi(RunState.party.size(), 1))}

func _item_name(effect) -> String:
	var e := String(effect)
	if e.begins_with("sigil_"):
		return T.SIGIL_NAMES.get(StringName(e.trim_prefix("sigil_")), "Sigil")
	return "Iron Key"

func _deal_text(deal: Dictionary, who: String, they_propose: bool) -> String:
	match deal["kind"]:
		Nego.PASS:
			return "Both of you go your way."
		Nego.TOLL:
			return ("%s pays you %d gold to pass." if they_propose else "You pay %s %d gold.") % ([who, int(deal["gold"])] if they_propose else [who, int(deal["gold"])])
		Nego.TRADE:
			return ("%s buys your %s for %d gold." if they_propose else "You buy %s's %s for %d gold.") % [who, _item_name(deal["item"]), int(deal["item_price"])]
		Nego.TRUCE:
			return "A truce for %d rounds%s." % [RivalCfg.TRUCE_ROUNDS, ", and a tip about the roads" if deal.get("tip", false) else ""]
	return ""

## A deal between the party and rival `a`. `player_proposed`: the party is the proposer (it pays a toll / buys); else the rival is.
func _apply_player_deal(a: RefCounted, deal: Dictionary, player_proposed: bool) -> void:
	match deal["kind"]:
		Nego.TOLL:
			var x := int(deal["gold"])
			if player_proposed:
				x = mini(x, RunState.gold)
				RunState.gold -= x
				a.gold += x
			else:
				x = mini(x, a.gold)
				a.gold -= x
				RunState.gold += x
		Nego.TRADE:
			if player_proposed:
				if a.take_item(deal["item"]):
					RunState.gold -= int(deal["item_price"])
					a.gold += int(deal["item_price"])
					var e := String(deal["item"])
					RunState.bag.add(BoardAI.make_sigil(StringName(e.trim_prefix("sigil_"))) if e.begins_with("sigil_") else BoardAI.make_key(deal["item"]))
			else:
				for k in RunState.bag.keys():
					if k.board_effect == deal["item"]:
						RunState.bag.remove(k)
						a.items.append(k)
						a.gold -= int(deal["item_price"])
						RunState.gold += int(deal["item_price"])
						break
		Nego.TRUCE:
			state.truces["%d:%d" % [0, a.id]] = state.clock() + RivalCfg.TRUCE_ROUNDS
			if deal.get("tip", false) and a.belief != null:
				# Its tip: one lock / shortcut / drop / hidden edge it knows that the party has not seen, revealed on the map.
				for eid in a.belief.edges:
					var e: Dictionary = a.belief.edges[eid]
					if e["kind"] != &"road" and not state.revealed_spaces.has(int(e["a"])):
						view.reveal_around(int(e["a"]))
						state.log("%s's tip: a %s" % [a.name, String(e["kind"])])
						break
	_passed[a.id] = a.space
	a.meet_player = false
	view.update_strip()

var _passed := {}   # actor id -> space: a deal was made there; no new meet while both stay (7.1)

func _truce_with(a: RefCounted) -> bool:
	return int(state.truces.get("%d:%d" % [0, a.id], -1)) >= state.clock()

func _fight_rival(a: RefCounted) -> bool:
	var n := RunMap.MapNode.new()
	n.type = RunMap.NodeType.ELITE
	n.board_depth = g.spaces[a.space].depth
	n.biome = g.spaces[a.space].biome
	n.area_kind = &"rival"
	for m in a.party:
		if m.current_hp > 0:
			n.enemy_roster.append(m.unit_data)
	_fight_actor(a, n)
	return true

## Recruiting (rival spec 9): the room's offers (rolled on the first visit by anyone), up to PARTY_CAP members.
func _recruit(id: int) -> void:
	var node = g.hub_shop_node() if id == HUB else g.nodes[id]
	var offers: Array = Recruit.offers_for(node, g.depth_of(id), rng)
	var opts: Array = []
	for k in offers.size():
		var o: Dictionary = offers[k]
		var ud = load(String(o["unit"]))
		opts.append({"id": StringName(str(k)), "label": "%s  Lv%d  %d gold%s" % [ud.display_name, int(o["level"]), int(o["price"]), "  (hired)" if o["taken"] else ""],
				"disabled": not Recruit.can_recruit(o, RunState.gold, RunState.party.size())})
	opts.append({"id": &"back", "label": "Back"})
	var pick: StringName = await _choose("Recruit", "Hands for hire. A hire is gone for everyone; the party holds %d." % ProgCfg.PARTY_CAP,
			"Gold %d" % RunState.gold, opts)
	if pick == &"back":
		return
	await _join(offers[int(String(pick))])

## One person asked directly (a seat in a village tavern). True when they joined.
func hire(o: Dictionary) -> bool:
	var ud = load(String(o["unit"]))
	var pick: StringName = await _choose("Recruit", "%s, level %d, will come for %d gold. The party holds %d." % [ud.display_name, int(o["level"]), int(o["price"]), ProgCfg.PARTY_CAP],
			"Gold %d" % RunState.gold, [{"id": &"hire", "label": "Hire", "disabled": not Recruit.can_recruit(o, RunState.gold, RunState.party.size())},
			{"id": &"back", "label": "Back"}])
	if pick != &"hire":
		return false
	await _join(o)
	return true

func _join(o: Dictionary) -> void:
	var m := RunState.PartyMember.new()
	m.equipment = Equipment.new()
	RunState.gold -= int(o["price"])
	Recruit.fill(m, o, RunState.party.map(func(p) -> String: return p.member_name), Profile.has_unlock(&"recruits"))
	m.known_skills = []
	m.skill_picks = m.level
	m.benched = RunState.field_party().size() >= ProgCfg.FIELD_SIZE
	for it in m.unit_data.starting_equipment:
		m.equipment.try_equip(it)
	RunState.party.append(m)
	state.flask.append(T.FLASK_CHARGES_PER_UNIT)
	await _notice("Recruit", "%s goes to wait by the fire." % Classes.name_of(m) if m.benched else "%s joins the party." % Classes.name_of(m), "Level %d" % m.level)

func _fight_actor(a: RefCounted, n) -> void:
	card.hide()
	RunState.encounter_node = n
	state.phase = BoardState.AWAY
	state.away_node = -1
	state.away_space = -1
	state.away_actor = a.id
	RunState.current_node = null
	view.leave_map("battle")

# --- helpers --------------------------------------------------------------------------------------------------------------

func _choose(title: String, text: String, outcome: String, options: Array) -> StringName:
	card.show_choice(title, text, outcome, options)
	return await card.chosen

func _notice(title: String, text: String, outcome: String, label := "Continue") -> void:
	await _choose(title, text, outcome, [{"id": &"ok", "label": label}])

func _roll_line(r: Dictionary, stat: StringName, dc: int) -> String:
	return "%s: d20 %d -> %d vs DC %d  %s" % [r["member"].unit_data.display_name, int(r["d20"]), int(r["total"]), dc, "PASS" if r["pass"] else "FAIL"]

func _is_fight(id: int) -> bool:
	if id == HUB:
		return false
	var t := g.type_of(id)
	return t == RunMap.NodeType.BATTLE or t == RunMap.NodeType.ELITE or t == RunMap.NodeType.MINIBOSS or t == RunMap.NodeType.BOSS

func _foe_line(id: int) -> String:
	match g.type_of(id):
		RunMap.NodeType.MINIBOSS:
			return "The lord of this road"
		RunMap.NodeType.ELITE:
			return "A hardened warband"
		RunMap.NodeType.BOSS:
			return "The warlord"
	return "A band of raiders"

func _safe_text(id: int) -> String:
	if id == HUB:
		return "The camp where it began. A fire, a trader, and a gatekeeper who watches the skip road (closed for now)."
	match g.type_of(id):
		RunMap.NodeType.CAMPFIRE:
			return "A bonfire burns low. Resting here heals the party, but ends your move."
		RunMap.NodeType.SHOP:
			return "A village market. Traders sell gear and the odd lucky die."
	return ""

func _cover(biome: StringName) -> String:
	match biome:
		&"forest":
			return "undergrowth"
		&"ridge":
			return "rocks"
	return "tall grass"

func _living() -> Array:
	return RunState.field_party().filter(func(m) -> bool: return m.current_hp > 0)

func _party_alive() -> bool:
	return not _living().is_empty()

func _party_line() -> String:
	var parts := PackedStringArray()
	for m in RunState.party:
		parts.append("%s %d/%d" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m)])
	return "  ".join(parts)

func _flask_targets() -> Array:
	var out: Array = []
	for i in RunState.party.size():
		var m = RunState.party[i]
		if not m.benched and i < state.flask.size() and int(state.flask[i]) > 0 and m.current_hp > 0 and m.current_hp < Checks.max_hp(m):
			out.append(i)
	return out

func _dice_items() -> Array:
	var out: Array = []
	var seen := {}
	for it in RunState.bag.items():
		if DICE_EFFECTS.has(it.board_effect) and not seen.has(it.board_effect):
			seen[it.board_effect] = true
			out.append(it)
	return out

func _use_dice_item(effect: StringName) -> void:
	for it in RunState.bag.items():
		if it.board_effect == effect:
			if it.count > 1:
				it.count -= 1
				RunState.bag.changed.emit()
			else:
				RunState.bag.remove(it)
			return

func _sigils() -> int:
	var n := 0
	for k in RunState.bag.keys():
		if String(k.board_effect).begins_with("sigil_"):
			n += 1
	return n
