extends RefCounted
## The AI phase of a round (board spec 8-10, rival spec v2): rivals, then wandering monster groups. Static, pure (graph + state + rng; no
## nodes, no RunState), so the headless sim runs it too. Returns what moved for the view to animate; summary lines go to st.summary.
## A rival turn: what it sees goes into its own BeliefMap (belief_feed.gd), its brain picks a goal and plans (scripts/rival/), the
## controller makes every board choice (flask, dice item, forks, doors, shortcuts, stops, checks, events) under the player's rules
## (board_rules.gd). Fights without the player are auto-resolved (power.gd) and pay EXP (progression.gd). Meets: negotiation.gd.
const Crystals = preload("res://scripts/progression/crystals.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const Rules = preload("res://scripts/board/board_rules.gd")
const Feed = preload("res://scripts/board/belief_feed.gd")
const Dice = preload("res://scripts/board/dice.gd")

## Exploration mode (docs/exploration/exploration_mode.md 13, D7, D28): run_round() runs once per tick and every actor moves ONE location (a rival
## rarely two: Personality.extra_move_chance) and lands on every location it enters. Rivals fight only what stands on the board
## (camps, ambush lairs, bands, other rivals); random encounters are the player's alone (D28). Round-based timers read
## BoardState.clock(). Off (false) = the dice board.
static var tick_mode := false
const Checks = preload("res://scripts/board/checks.gd")
const Power = preload("res://scripts/rival/power.gd")
const Brain = preload("res://scripts/rival/rival_brain.gd")
const Ctl = preload("res://scripts/rival/rival_controller.gd")
const Nego = preload("res://scripts/rival/negotiation.gd")
const BeliefMap = preload("res://scripts/rival/belief_map.gd")
const Personality = preload("res://scripts/rival/personality.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Recruit = preload("res://scripts/progression/recruit_logic.gd")
const Loot = preload("res://scripts/run/loot.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const ItemScript = preload("res://scripts/inventory/item.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Events = preload("res://data/run/board_events.gd")
const T = preload("res://data/run/board_tuning.gd")
const R = preload("res://data/run/rival_tuning.gd")

const FAR := 1 << 20

## Milliseconds per AI step kind, summed (the sim prints it; planning time per rival turn is the spec's 5 ms budget).
static var prof := {}

static func _t(key: String, since: int) -> void:
	prof[key] = float(prof.get(key, 0.0)) + (Time.get_ticks_usec() - since) / 1000.0
const PERSONALITIES: Array[String] = ["res://data/rivals/hunter.tres", "res://data/rivals/hoarder.tres", "res://data/rivals/pathfinder.tres"]

# --- setup ------------------------------------------------------------------------------------------------------------------

## The three rivals on their camps (room 3 of their spur; rival spec 1.7), Hunter / Hoarder / Pathfinder, each with its own rng (run seed
## + actor id), its own fog (pinned start reveals, its spur known as a dead end) and a brain.
static func spawn_rivals(g: BoardGraph, st: RefCounted, seed: int) -> void:
	for i in mini(PERSONALITIES.size(), g.rival_camps.size()):
		var pers: Personality = load(PERSONALITIES[i])
		var a := _new_actor(st, pers.display_name, pers.color, pers.party, g.room_space[g.rival_camps[i]], seed)
		a.personality = pers
		if pers.display_name == "Sable" and not a.party.is_empty():
			a.party[0].rank_bonus[&"ranger"] = 1   # "Ranger (1 Rogue)": the project's nimble-hands discipline
		_wake(g, st, a, g.rival_spur[i] if i < g.rival_spur.size() else -1)

## One more planning actor (the sim's stand-in for the player): balanced weights, the player's starting party, from `space`.
static func spawn_bot(g: BoardGraph, st: RefCounted, name: String, color: Color, party: Array, space: int, seed: int) -> RefCounted:
	var a := _new_actor(st, name, color, party, space, seed)
	var pers := Personality.new()
	pers.display_name = name
	pers.stat_prefs = [&"con", &"str"]
	a.personality = pers
	_wake(g, st, a, -1)
	return a

static func _new_actor(st: RefCounted, name: String, color: Color, party: Array, space: int, seed: int) -> RefCounted:
	var a := BoardActor.new()
	a.id = st.next_actor_id
	st.next_actor_id += 1
	a.kind = BoardActor.RIVAL
	a.name = name
	a.color = color
	a.gold = R.RIVAL_START_GOLD
	a.space = space
	a.rng.seed = hash([seed, a.id])
	for path in party:
		var m := BoardActor.Member.new()
		m.unit_data = load(String(path))
		m.current_hp = int(m.unit_data.max_hp)
		m.equipment = Equipment.new()
		Classes.apply_limits(m.equipment, Classes.id_of(m))
		for it in m.unit_data.starting_equipment:
			m.equipment.try_equip(it)
		a.party.append(m)
		a.flask.append(T.FLASK_CHARGES_PER_UNIT)
	st.actors.append(a)
	return a

static func _wake(g: BoardGraph, st: RefCounted, a: RefCounted, spur: int) -> void:
	a.belief = BeliefMap.new()
	a.brain = Brain.new()
	Feed.setup(g, st, a, spur)

# --- the round ---------------------------------------------------------------------------------------------------------------

## Rivals, then monster groups, then respawns. Returns [{id, path: Array[int] spaces walked (start first)}] in move order.
static func run_round(g: BoardGraph, st: RefCounted, seed: int) -> Array:
	st.summary.clear()
	var moves: Array = []
	for a in st.live_actors(BoardActor.RIVAL):
		if st.race_over != "" or a.out:
			continue
		a.rng.seed = hash([seed, a.id, st.round])
		moves.append({"id": a.id, "path": _rival_turn(g, st, a)})
	if st.race_over == "":
		for m in st.live_actors(BoardActor.MONSTER):
			m.rng.seed = hash([seed, m.id, st.round])
			moves.append({"id": m.id, "path": _monster_turn(g, st, m)})
		_respawn_monsters(g, st, seed)
	return moves

static func _say(st: RefCounted, text: String, space: int, fog := "") -> void:
	st.summary.append({"text": text, "space": space, "fog": fog})

# --- rivals ------------------------------------------------------------------------------------------------------------------

static func _rival_turn(g: BoardGraph, st: RefCounted, a: RefCounted) -> Array:
	var path: Array = [a.space]
	if a.meet_player:
		return path   # it walked onto the party: the meet plays on the player's turn
	var b = a.belief
	var t0 := Time.get_ticks_usec()
	Feed.observe(g, st, a)
	_t("observe", t0)
	t0 = Time.get_ticks_usec()
	a.brain.think(a, b, a.rng)
	_t("think", t0)
	a.target = a.brain.target
	a.goal = a.brain.intent
	t0 = Time.get_ticks_usec()
	var field: Dictionary = Ctl.target_field(a, b, a.brain)
	_t("field", t0)
	# Pre-roll (5.2): flask, dice item.
	var pr: Dictionary = Ctl.pre_roll(a, b, a.brain, field)
	if int(pr["flask"]) >= 0:
		var m = a.party[int(pr["flask"])]
		m.current_hp = mini(m.max_hp(), m.current_hp + ceili(float(m.max_hp()) * T.FLASK_HEAL))
		a.flask[int(pr["flask"])] = int(a.flask[int(pr["flask"])]) - 1
		b.mark("flask")
	var effect: StringName = pr["dice"] if not tick_mode else &""
	var fixed := 0
	if effect != &"":
		a.take_item(effect)
		fixed = clampi(int(field.get(a.space, 6.0)), 1, 6)
	var steps: int = Dice.roll(effect, a.party, a.rng, fixed)["value"] if not tick_mode else \
			(2 if a.rng.randf() < float(a.personality.get(&"extra_move_chance")) else 1)
	a.came_from = -1
	while steps > 0 and not a.out:
		if g.is_room_space(a.space):
			_maybe_open_passages(g, st, a)
		var opts := Rules.legal_next(g, st, a.space, a.came_from, &"rival", a.sigils())
		for dv: Vector2i in Rules.doors(g, st, a.space, a.came_from):
			var req: Dictionary = Ctl.open_lock(a, g.lock(dv.y).get("reqs", []))
			if not req.is_empty():
				if req.get("kind", &"") == &"item":
					a.take_item(req["item"])
				st.opened_locks[dv.y] = a.id
				_say(st, "%s opened the %s." % [a.name, BoardGraph.LOCK_NAMES[int(g.lock(dv.y)["kind"])].to_lower()], a.space, "")
				opts.append(dv.x)
				b.mark("lock opened")
		if opts.is_empty():
			opts = Rules.legal_next(g, st, a.space, -1, &"rival", a.sigils())
		if opts.is_empty():
			a.brain.plan_fail = true
			break
		var next: int = Ctl.next_hop(a, b, a.brain, field, opts, a.rng)
		a.came_from = a.space
		a.space = next
		for found in Crystals.rival_takes(st, next):
			_gain_item(a, found)
		steps -= 1
		path.append(next)
		var t1 := Time.get_ticks_usec()
		Feed.observe(g, st, a)
		_t("observe", t1)
		if a.spur_exit_round < 0 and not b.spawn_spur.has(next):
			a.spur_exit_round = st.clock()
		# Meets (board 4.2): the player, another rival, a wandering band on the space it steps onto.
		if st.space == next and st.race_over == "" and not _truce(st, a.id, 0):
			a.meet_player = true
			_say(st, "%s walks up to you." % a.name, next, "")
			break
		var stopped := false
		for other in st.actors_at(next):
			if other == a:
				continue
			if other.kind == BoardActor.RIVAL:
				if _truce(st, a.id, other.id):
					continue
				if _rival_meet(g, st, a, other):
					stopped = true
					break
				continue
			_battle_actors(g, st, a, other)
			stopped = true
			break
		if stopped:
			break
		if steps > 0 and _pass_over(g, st, a, next):
			break
	if not a.out and not a.meet_player:
		_land(g, st, a, a.space)
	if not a.out:
		_say(st, "%s: %s" % [a.name, a.goal], a.space, "%s: somewhere in the fog." % a.name)
	return path

## Passing a room with steps left (board 4.2): uncleared fight rooms stop it; a HUB / CAMPFIRE / SHOP stops it when the controller wants;
## the castle gate stops it without 2 Sigils. Returns true when the move ends here.
static func _pass_over(g: BoardGraph, st: RefCounted, a: RefCounted, sid: int) -> bool:
	if not g.is_room_space(sid):
		return false
	var id := g.space_node(sid)
	var kind := _fight_kind(g.type_of(id)) if id != BoardGraph.HUB_ID else &""
	if kind != &"" and not st.is_cleared(id):
		_fight_room(g, st, a, id)
		return true
	if id != BoardGraph.HUB_ID and g.type_of(id) == RunMap.NodeType.CASTLE_GATE:
		return a.sigils() < 2
	if Rules.is_safe_room(g, id) and (Ctl.want_stop(a, a.belief, a.brain, sid) or _only_bad_ways(g, st, a, sid)):
		_visit_safe(g, st, a, id)
		return true
	return false

## No stepping back during a roll: when every way on from `sid` is an uncleared fight it would not start, it stops here instead.
static func _only_bad_ways(g: BoardGraph, st: RefCounted, a: RefCounted, sid: int) -> bool:
	var opts := Rules.legal_next(g, st, sid, a.came_from, &"rival", a.sigils())
	if opts.is_empty():
		return false
	var pw := Power.party_power(a.party)
	for o in opts:
		if not g.is_room_space(o):
			return false
		var id := g.space_node(o)
		var kind := _fight_kind(g.type_of(id)) if id != BoardGraph.HUB_ID else &""
		if kind == &"" or st.is_cleared(id) or Power.p_win(pw, Power.enemy_power(g.depth_of(id), kind, st.abyss())) >= a.personality.fight_threshold:
			return false
	return true

static func _land(g: BoardGraph, st: RefCounted, a: RefCounted, sid: int) -> void:
	if g.is_room_space(sid):
		var id := g.space_node(sid)
		var kind := _fight_kind(g.type_of(id)) if id != BoardGraph.HUB_ID else &""
		if kind != &"" and not st.is_cleared(id):
			_fight_room(g, st, a, id)
		elif Rules.is_safe_room(g, id):
			_visit_safe(g, st, a, id)
		return
	if st.caches.has(sid):
		var c: Dictionary = st.caches[sid]
		a.gold += int(c["gold"])
		for it in c["items"]:
			_gain_item(a, it)
		st.caches.erase(sid)
		_say(st, "%s claimed %s." % [a.name, c["name"]], sid)
		a.belief.caches.erase(sid)
	if st.is_consumed(sid):
		return
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	var chance := func(m, stat: StringName, dc: int) -> float: return Checks.chance(m, stat, dc)
	match s.type:
		BoardGraph.SpaceType.GOLD:
			a.gold += roundi(float(a.rng.randi_range(T.GOLD_SPACE_MIN, T.GOLD_SPACE_MAX)) * (1.0 + T.GOLD_DEPTH_SCALE * float(s.depth)))
			st.consumed_spaces[sid] = true
		BoardGraph.SpaceType.TREASURE:
			var m = Ctl.check_unit(a, &"dex", Checks.dc_for(s.depth), chance)
			var better: bool = m != null and Checks.roll_pick(m, &"dex", Checks.dc_for(s.depth), a.rng)["pass"]
			a.gold += roundi(float(a.rng.randi_range(T.GOLD_SPACE_MIN, T.GOLD_SPACE_MAX)) * (1.5 if better else 1.0))
			_gain_item(a, Loot.roll_item(a.rng, s.depth, 1 if better else 0))
			st.consumed_spaces[sid] = true
		BoardGraph.SpaceType.EVENT:
			_event(g, st, a, sid)
		BoardGraph.SpaceType.SHRINE:
			for m in a.party:
				Checks.heal(m, T.SHRINE_HEAL)
			st.consumed_spaces[sid] = true
		BoardGraph.SpaceType.TRAP:
			var dc := Checks.dc_for(s.depth)
			var m = Ctl.check_unit(a, &"dex", dc, chance)
			if m != null and Checks.roll_pick(m, &"dex", dc, a.rng)["pass"]:
				st.consumed_spaces[sid] = true
			else:
				for r in Checks.roll_all(a.party, &"dex", dc, a.rng):
					if not r["pass"]:
						Checks.hurt(r["member"], T.TRAP_DAMAGE)
		BoardGraph.SpaceType.AMBUSH:
			var res := Power.resolve(a.party, Power.enemy_power(s.depth, &"ambush"), a.rng, a.flask)
			if res["win"]:
				st.consumed_spaces[sid] = true
				_win_exp(a, &"ambush", s.depth)
			else:
				_knock_out(g, st, a, "fell in an ambush", sid)

## An EVENT space: the option with the best expected value, rolled by its best unit (5.2), outcome applied like the player's.
static func _event(g: BoardGraph, st: RefCounted, a: RefCounted, sid: int) -> void:
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	var ev: Dictionary = Events.EVENTS[absi(hash([st.round, sid])) % Events.EVENTS.size()]
	var dc := Checks.dc_for(s.depth)
	var best_p := func(stat: StringName, d: int) -> float:
		var top := 0.0
		for m in a.living():
			top = maxf(top, Checks.chance(m, stat, d))
		return top
	var options: Array = Classes.without_class_options(ev["options"])
	var k: int = Ctl.event_option(a, options, dc, best_p)
	var o: Dictionary = options[k]
	var out: Dictionary
	if o.has("stat"):
		var odc := dc + int(o.get("dc_bonus", 0))
		var m = Ctl.check_unit(a, o["stat"], odc, func(mm, st2: StringName, d: int) -> float: return Checks.chance(mm, st2, d))
		out = o["pass"] if (m != null and Checks.roll_pick(m, o["stat"], odc, a.rng)["pass"]) else o["fail"]
	else:
		out = o["plain"]
	a.gold = maxi(0, a.gold + roundi(float(out.get("gold", 0)) * (1.0 + T.GOLD_DEPTH_SCALE * float(s.depth))))
	if out.has("heal"):
		for m in a.party:
			Checks.heal(m, float(out["heal"]))
	if out.has("hurt"):
		for m in a.living():
			Checks.hurt(m, float(out["hurt"]))
	if out.has("item"):
		_gain_item(a, Loot.roll_item(a.rng, s.depth, int(out["item"])))
	st.consumed_spaces[sid] = true

## A HUB / CAMPFIRE / SHOP it stops at: rest when hurt or the plan says so; shop (gear by gain per gold, its dice item, a recruit) where it
## can (rival spec 10, 9). Resting ends the move (the caller already stops).
static func _visit_safe(g: BoardGraph, st: RefCounted, a: RefCounted, id: int) -> void:
	var t := g.type_of(id)
	if id == BoardGraph.HUB_ID or t == RunMap.NodeType.CAMPFIRE:
		if Brain.hp_ratio(a) < 0.95 or a.brain.goal == &"recover":
			for i in a.party.size():
				var m = a.party[i]
				if m.current_hp > 0:
					m.current_hp = mini(m.max_hp(), m.current_hp + ceili(float(m.max_hp()) * 0.4))
				a.flask[i] = T.FLASK_CHARGES_PER_UNIT
			a.belief.mark("rested")
	if id == BoardGraph.HUB_ID or t == RunMap.NodeType.SHOP:
		var node = g.hub_shop_node() if id == BoardGraph.HUB_ID else g.nodes[id]
		_shop(a, node, g.depth_of(id))
		if a.brain.goal == &"recruit" or (a.party.size() < 3 and a.gold >= 90):
			for offer in Recruit.offers_for(node, g.depth_of(id), a.rng):
				if Recruit.can_recruit(offer, a.gold, a.party.size()):
					var m := BoardActor.Member.new()
					m.equipment = Equipment.new()
					a.gold -= int(offer["price"])
					Recruit.fill(m, offer, a.party.map(func(p) -> String: return p.member_name))
					for it in m.unit_data.starting_equipment:
						m.equipment.try_equip(it)
					a.party.append(m)
					a.flask.append(T.FLASK_CHARGES_PER_UNIT)
					_say(st, "%s hired a %s." % [a.name, m.unit_data.display_name], a.space)
					break

## Shopping (10): each member's build list, one affordable step at a time, while gold stays over the reserve.
static func _shop(a: RefCounted, _node, depth: int) -> void:
	var reserve := 55 if a.brain.goal == &"recruit" else 0
	while buy_next(a, depth, reserve):
		pass

## Buys the next step of one member's build list (data/rivals/build_lists.gd) that the actor can afford above `reserve`
## and that this depth's shop sells, through Recipes.buy_and_combine for an upgrade. Members are tried in party order;
## only the first may buy an artifact. Parts come from the members' slots and the actor's carried items. False when
## nothing was bought.
static func buy_next(a: RefCounted, depth := 99, reserve := 0) -> bool:
	const BuildLists = preload("res://data/rivals/build_lists.gd")
	const Inventory = preload("res://scripts/inventory/inventory.gd")
	const Recipes = preload("res://scripts/inventory/recipes.gd")
	const ShopLogic = preload("res://scripts/run/shop_logic.gd")
	var sold := ShopLogic.stock(depth)
	# The actor's carried gear is its stash for the purchase; keys and anything past the stash size stay aside.
	var stash := Inventory.new()
	var aside: Array = []
	for it in a.items:
		if it.item_type == ItemScript.ItemType.KEY or stash.add(it) == null:
			aside.append(it)
	var bought := false
	for i in a.party.size():
		var m = a.party[i]
		if m.current_hp <= 0 or m.equipment == null:
			continue
		var step := _next_step(m, BuildLists.FOR_CLASS.get(Classes.id_of(m), []), i == 0, stash.items())
		if step == null or not sold.has(step):
			continue
		var cost := ShopLogic.cost(step, m, stash)
		if a.gold - cost < reserve or not ShopLogic.can_buy(step, m, stash, a.gold):
			continue
		a.gold = ShopLogic.buy(step, m, stash, a.gold)
		if step.is_weapon():
			_wield(m, step)
		bought = true
		break
	a.items = aside + stash.items()
	return bought

## The first step on `list` the member doesn't have, counting a step as had when it, or anything it builds into, is worn
## or carried. A weapon step is skipped unless it hits harder than the Primary (Power.ability_value): one that doesn't
## would only be carried, and Power reads Primary alone.
static func _next_step(m, list: Array, may_buy_artifact: bool, carried: Array = []) -> ItemScript:
	for path: String in list:
		var step: ItemScript = load(path)
		if step == null or (step.category == ItemScript.Category.ARTIFACT and not may_buy_artifact):
			continue
		if step.is_weapon() and not _beats_primary(m, step):
			continue
		if not _holds_or_built(m, step, carried, 0):
			return step
	return null

static func _beats_primary(m, weapon: ItemScript) -> bool:
	if weapon.ability == null:
		return false
	var primary = m.equipment.get_item(Equipment.Slot.PRIMARY)
	if primary == null or primary.ability == null:
		return true
	return Power.ability_value(m, weapon.ability) > Power.ability_value(m, primary.ability)

## Puts a just-bought weapon in Primary, the old one going where the new one was.
static func _wield(m, weapon: ItemScript) -> void:
	for slot in Equipment.ALL_SLOTS:
		var held = m.equipment.get_item(slot)
		if slot == Equipment.Slot.PRIMARY or held == null or not ItemScript.same_base(held, weapon):
			continue
		if slot == Equipment.Slot.SECONDARY:
			m.equipment.swap_weapons()
		elif m.equipment.move_error(slot, Equipment.Slot.PRIMARY) == "":
			m.equipment.move(slot, Equipment.Slot.PRIMARY)
		return

static func _holds_or_built(m, item: ItemScript, carried: Array, depth: int) -> bool:
	const Catalog = preload("res://scripts/inventory/catalog.gd")
	for slot in Equipment.ALL_SLOTS:
		var held = m.equipment.get_item(slot)
		if held != null and ItemScript.same_base(held, item):
			return true
	for held in carried:
		if ItemScript.same_base(held, item):
			return true
	if depth > 4:
		return false
	for up in Catalog.builds_into(item):
		if _holds_or_built(m, up, carried, depth + 1):
			return true
	return false

## A new item: gear goes on the member it helps most (10, auto-equip), the rest (keys, Sigils, dice) to its items.
static func _gain_item(a: RefCounted, it) -> void:
	if it == null:
		return
	if it.item_type in [ItemScript.ItemType.KEY, ItemScript.ItemType.CONSUMABLE]:
		a.items.append(it)
		return
	var off = Power.auto_equip(a.party, it)
	if off == null:
		a.items.append(it)   # nobody can use it or gains from it: carried

static func _win_exp(a: RefCounted, source: StringName, depth: int, rival_level := 1.0) -> void:
	for up in Progression.grant(a.party, Progression.exp_for(source, depth, rival_level)):
		Progression.auto_spend(up["member"], a.personality.stat_prefs)

static func _fight_kind(type: int) -> StringName:
	match type:
		RunMap.NodeType.BATTLE:
			return &"battle"
		RunMap.NodeType.ELITE:
			return &"elite"
		RunMap.NodeType.MINIBOSS:
			return &"miniboss"
		RunMap.NodeType.BOSS:
			return &"boss"
	return &""

static func _fight_room(g: BoardGraph, st: RefCounted, a: RefCounted, id: int) -> void:
	var n = g.nodes[id]
	var kind := _fight_kind(n.type)
	var hp_before := Brain.hp_ratio(a)
	var res := Power.resolve(a.party, Power.enemy_power(n.depth(), kind, st.abyss()), a.rng, a.flask)
	if OS.get_environment("RIVAL_LOG") == "1" or preload("res://data/world/overworld_debug_config.gd").RIVAL_LOG:
		print("[RIVAL] r%d %s fights %s d%d: hp %.2f p %.2f -> %s (goal %s)" % [st.round, a.name, kind, n.depth(), hp_before, float(res["p"]), "win" if res["win"] else "LOST", a.brain.goal])
	if not res["win"]:
		_knock_out(g, st, a, "fell to the %s" % _place_name(g, id), g.room_space[id])
		return
	st.cleared_nodes[id] = true
	a.gold += T.FIGHT_GOLD + T.GOLD_PER_DEPTH * n.depth()
	_win_exp(a, kind, n.depth())
	a.belief.mark("cleared")
	if g.key_drops.has(id):
		a.items.append(make_key(g.key_drops[id]))
	if n.type == RunMap.NodeType.MINIBOSS:
		a.items.append(make_sigil(n.biome))
		_say(st, "%s took the %s!" % [a.name, T.SIGIL_NAMES.get(n.biome, "Sigil")], g.room_space[id], "A lord fell somewhere in the fog.")
	elif n.type == RunMap.NodeType.BOSS:
		st.race_over = "Rival %s claimed the throne." % a.name
		_say(st, st.race_over, g.room_space[id], st.race_over)

## The board-side view of a party for negotiation.gd (7.3): what the other can see of it.
static func party_view(g: BoardGraph, st: RefCounted, a: RefCounted) -> Dictionary:
	var keys: Array = []
	for it in a.items:
		if it.item_type == ItemScript.ItemType.KEY:
			keys.append(it.board_effect)
	var near := false
	for sid in a.belief.safe_rooms() if a.belief != null else []:
		if a.belief.pos(sid).distance_to(a.belief.pos(a.space)) < 10.0 * 4.5:
			near = true
	var fl := 0
	for c in a.flask:
		fl += int(c)
	var lv := 0.0
	for m in a.party:
		lv += float(m.level)
	return {"power": Power.party_power(a.party), "gold": a.gold, "sigils": a.sigils(), "keys": keys, "hp_ratio": Brain.hp_ratio(a),
			"flask": fl, "campfire_near": near, "pers": a.personality, "level": lv / float(maxi(a.party.size(), 1))}

## Rival meets rival (7.1): the mover proposes (fight or a deal), the other accepts or refuses (refused = fight). Returns true when the
## mover's move ends here (a fight); a deal lets both carry on.
static func _rival_meet(g: BoardGraph, st: RefCounted, a: RefCounted, b: RefCounted) -> bool:
	var me := party_view(g, st, a)
	var other := party_view(g, st, b)
	var band := BoardGraph.band_of(g.spaces[a.space].depth)
	var prop: Dictionary = Nego.propose(me, other, band)
	if prop["action"] == &"deal":
		var deal: Dictionary = prop["deal"]
		var theirs := deal.duplicate()
		theirs["proposer"] = false
		if Nego.accepts(other, me, theirs):
			apply_deal(g, st, a, b, deal)
			_say(st, "%s and %s struck a deal (%s)." % [a.name, b.name, String(deal["kind"])], a.space, "")
			return false
		a.brain.plan_fail = true
	_battle_actors(g, st, a, b)
	return true

## Applies an accepted deal between two actors (either may be the player's stand-in in the sim). Toll: the proposer pays. Trade: the
## proposer buys the other's key / Sigil. Truce: TRUCE_ROUNDS of passing through each other, the proposer's tip (one lock / shortcut /
## drop edge it knows) to the other.
static func apply_deal(g: BoardGraph, st: RefCounted, a: RefCounted, b: RefCounted, deal: Dictionary) -> void:
	match deal["kind"]:
		Nego.TOLL:
			var x := mini(int(deal["gold"]), a.gold)
			a.gold -= x
			b.gold += x
		Nego.TRADE:
			if b.take_item(deal["item"]):
				var x := mini(int(deal["item_price"]), a.gold)
				a.gold -= x
				b.gold += x
				a.items.append(make_sigil(StringName(String(deal["item"]).trim_prefix("sigil_"))) if String(deal["item"]).begins_with("sigil_") else make_key(deal["item"]))
		Nego.TRUCE:
			st.truces[_pair(a.id, b.id)] = st.clock() + R.TRUCE_ROUNDS
			if a.belief != null and b.belief != null:
				for eid in a.belief.edges:
					var e: Dictionary = a.belief.edges[eid]
					if e["kind"] != &"road" and not b.belief.edges.has(eid):
						Feed.tip(a.belief, b.belief, eid)
						break

static func _pair(x: int, y: int) -> String:
	return "%d:%d" % [mini(x, y), maxi(x, y)]

static func _truce(st: RefCounted, x: int, y: int) -> bool:
	return int(st.truces.get(_pair(x, y), -1)) >= st.clock()

## Two actors on one space (a rival onto a rival after a refused deal, or onto a monster group): auto-resolved (6.3). The loser is out; a
## winning rival takes a beaten rival's gold, keys and Sigils and up to LOOT_GEAR_PICKS gear (5.3); a group that wins leaves the rival's
## things as a cache.
static func _battle_actors(g: BoardGraph, st: RefCounted, a: RefCounted, b: RefCounted) -> void:
	var depth: int = g.spaces[a.space].depth
	var pb := Power.party_power(b.party) if b.kind == BoardActor.RIVAL else Power.enemy_power(b.depth + st.clock() / T.WANDER_SCALE_ROUNDS, &"wander")
	var res := Power.resolve(a.party, pb, a.rng, a.flask)
	if res["win"]:
		if b.kind == BoardActor.RIVAL:
			_win_exp(a, &"rival", depth, party_view(g, st, b)["level"])
			_take_all(st, a, b)
			_say(st, "%s beat %s and took everything." % [a.name, b.name], a.space, "A rival's banner went dark.")
		else:
			_win_exp(a, &"wander", depth)
			_monster_out(st, b)
			_say(st, "%s broke a wandering band." % a.name, a.space, "You hear battle in the distance.")
	else:
		if b.kind == BoardActor.RIVAL:
			# The defender won: everyone at 0 on the mover's side; b took no damage in this simple roll.
			_win_exp(b, &"rival", depth, party_view(g, st, a)["level"])
			_take_all(st, b, a)
			_say(st, "%s beat %s and took everything." % [b.name, a.name], a.space, "A rival's banner went dark.")
		else:
			_knock_out(g, st, a, "fell to a wandering band", a.space)

## Winner `w` takes loser `l`'s gold, keys, Sigils and its best LOOT_GEAR_PICKS gear; `l` is out of the race.
static func _take_all(st: RefCounted, w: RefCounted, l: RefCounted) -> void:
	l.out = true
	l.out_reason = "beaten by %s" % w.name
	l.meet_player = false
	w.gold += l.gold
	for it in l.items:
		w.items.append(it)
	var gear: Array = []
	for m in l.party:
		if m.equipment == null:
			continue
		for slot in Equipment.ALL_SLOTS:
			var it = m.equipment.get_item(slot)
			if it != null and it.item_type != ItemScript.ItemType.CONSUMABLE:
				gear.append(it)
	gear.sort_custom(func(x, y) -> bool: return Power.gear_gain(w.party, x) > Power.gear_gain(w.party, y))
	for it in gear.slice(0, R.LOOT_GEAR_PICKS):
		_gain_item(w, it)
	l.items.clear()
	l.gold = 0
	_public_out(st, l)

static func _public_out(st: RefCounted, l: RefCounted) -> void:
	for o in st.actors:
		if o.belief != null and not o.belief.public_outs.has(l.name):
			o.belief.public_outs.append(l.name)
			o.belief.mark("rival out")

## A rival beaten by monsters / a room: out of the race; its gold, keys and Sigils stay on the space as a cache anyone can claim (5.3).
static func _knock_out(g: BoardGraph, st: RefCounted, a: RefCounted, why: String, sid: int) -> void:
	a.out = true
	a.out_reason = why
	a.meet_player = false
	var cache_sid := sid
	if g.is_room_space(sid):
		for v: Vector2i in g.links(sid):
			if not g.is_room_space(v.x):
				cache_sid = v.x
				break
	if a.gold > 0 or not a.items.is_empty():
		st.caches[cache_sid] = {"name": "%s's cache" % a.name, "gold": a.gold, "items": a.items.duplicate()}
	a.items.clear()
	a.gold = 0
	_public_out(st, a)
	_say(st, "%s %s." % [a.name, why], sid, "A rival's banner went dark.")

# --- shortcuts the AI opens (7.4) ---------------------------------------------------------------------------------------------

## At the deep end of a closed shortcut / the lift: open when own_time_saved x time_value - rivalry x others_gain > 0. Own gain: the walk
## back it saves (it is about to leave a dead end); others' gain: one round per actor it has seen within 12 spaces of either mouth lately.
static func _maybe_open_passages(g: BoardGraph, st: RefCounted, a: RefCounted) -> void:
	for e in Rules.openable_passages(g, st, g.space_node(a.space)):
		var own := 3.0 if a.brain.goal != &"recover" else 1.5
		var others := 0.0
		for id in a.belief.sightings:
			var sg: Dictionary = a.belief.sightings[id]
			if sg["kind"] == &"monster" or st.clock() - int(sg["round"]) > 3:
				continue
			var p: Vector2 = a.belief.pos(int(sg["space"]))
			for end in [g.room_space[e.a], g.room_space[e.b]]:
				if p != Vector2.INF and a.belief.pos(end) != Vector2.INF and p.distance_to(a.belief.pos(end)) < 12.0 * 4.5:
					others += 1.0
					break
		if Ctl.open_shortcut(a, own, others):
			st.opened_locks[Rules.passage_key(e)] = a.id
			_say(st, "%s opened a shortcut!" % a.name, a.space, "")
			a.belief.mark("shortcut")

# --- monster groups ----------------------------------------------------------------------------------------------------------

## 1d4 spaces: at forks towards the nearest actor within WANDER_HUNT_RADIUS, else at random. Never into safe rooms, through closed locks
## or passages (board_rules, kind &"monster"). Walking onto a rival fights it; onto the player waits for the player's turn.
static func _monster_turn(g: BoardGraph, st: RefCounted, m: RefCounted) -> Array:
	var path: Array = [m.space]
	if m.meet_player:
		return path
	var steps: int = m.rng.randi_range(1, 4) if not tick_mode else 1
	var hunt := _nearest_actor_space(g, st, m)
	var dist: Dictionary = Rules.distances_to(g, st, hunt, &"monster", 0) if hunt >= 0 else {}
	while steps > 0:
		var opts := Rules.legal_next(g, st, m.space, m.came_from, &"monster", 0)
		if opts.is_empty():
			opts = Rules.legal_next(g, st, m.space, -1, &"monster", 0)
		if opts.is_empty():
			break
		var next: int = opts[m.rng.randi() % opts.size()]
		if not dist.is_empty():
			var best := FAR
			for o in opts:
				if int(dist.get(o, FAR)) < best:
					best = int(dist.get(o, FAR))
					next = o
		m.came_from = m.space
		m.space = next
		steps -= 1
		path.append(next)
		if st.space == next and st.race_over == "":
			m.meet_player = true
			_say(st, "A wandering band falls on you!", next, "")
			break
		var hit := false
		for other in st.actors_at(next):
			if other != m and other.kind == BoardActor.RIVAL:
				_battle_actors(g, st, other, m)
				hit = true
				break
		if hit:
			break
	return path

static func _nearest_actor_space(g: BoardGraph, st: RefCounted, m: RefCounted) -> int:
	var near := {m.space: 0}
	var queue: Array[int] = [m.space]
	var head := 0
	while head < queue.size():
		var cur := queue[head]
		head += 1
		if cur != m.space and (cur == st.space or not st.actors_at(cur).filter(func(x) -> bool: return x.kind == BoardActor.RIVAL).is_empty()):
			return cur
		if int(near[cur]) >= T.WANDER_HUNT_RADIUS:
			continue
		for v: Vector2i in g.links(cur):
			if not near.has(v.x) and Rules.can_step(g, st, cur, v.x, v.y, &"monster", 0):
				near[v.x] = int(near[cur]) + 1
				queue.append(v.x)
	return -1

static func _monster_out(st: RefCounted, m: RefCounted) -> void:
	m.out = true
	m.meet_player = false
	st.wander_respawns.append(st.clock() + T.WANDER_RESPAWN_ROUNDS)

## Keeps WANDER_GROUPS groups on the board (board spec 8): a new one on a road space at depth >= WANDER_MIN_DEPTH, never on a space the player
## has revealed, never within WANDER_SPAWN_GAP spaces of any actor. Beaten groups come back after WANDER_RESPAWN_ROUNDS.
static func _respawn_monsters(g: BoardGraph, st: RefCounted, seed: int) -> void:
	var live: int = st.live_actors(BoardActor.MONSTER).size()
	var due := 0
	var keep: Array[int] = []
	for r in st.wander_respawns:
		if r <= st.clock():
			due += 1
		else:
			keep.append(r)
	st.wander_respawns = keep
	var want: int = mini(T.WANDER_GROUPS - live, due) if st.round > 1 else T.WANDER_GROUPS - live   # round 1 = the very first call
	if want <= 0:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed, st.round, 0x5A11])
	var occupied: Array[int] = [st.space]
	for a in st.live_actors():
		occupied.append(a.space)
	var cands: Array[int] = []
	for s in g.spaces:
		if g.is_room_space(s.id) or s.dropped or s.depth < T.WANDER_MIN_DEPTH or s.edge < 0 or not g.edges[s.edge].is_road():
			continue
		if st.revealed_spaces.has(s.id):
			continue
		var ea: int = g.edges[s.edge].a
		if ea >= 0 and g.nodes[ea].area_kind == &"castle":
			continue
		cands.append(s.id)
	var far := _far_from(g, cands, occupied)
	for k in want:
		if far.is_empty():
			return
		var sid: int = far[rng.randi() % far.size()]
		far.erase(sid)
		var m := BoardActor.new()
		m.id = st.next_actor_id
		st.next_actor_id += 1
		m.kind = BoardActor.MONSTER
		m.name = "Wandering band"
		m.color = Color("#5a3a6a")
		m.space = sid
		m.depth = g.spaces[sid].depth
		st.actors.append(m)

static func _far_from(g: BoardGraph, cands: Array[int], occupied: Array[int]) -> Array[int]:
	var near := {}
	for o in occupied:
		if o < 0:
			continue
		var frontier: Array[int] = [o]
		near[o] = true
		for k in T.WANDER_SPAWN_GAP:
			var nxt: Array[int] = []
			for c in frontier:
				for n in g.neighbours(c):
					if not near.has(n):
						near[n] = true
						nxt.append(n)
			frontier = nxt
	return cands.filter(func(c: int) -> bool: return not near.has(c))

# --- items ---------------------------------------------------------------------------------------------------------------------

static func make_key(key: StringName) -> ItemScript:
	var it := ItemScript.new()
	it.item_type = ItemScript.ItemType.KEY
	it.display_name = "Iron Key"
	it.description = "Opens one locked gate on the board."
	it.board_effect = key
	return it

static func make_sigil(biome: StringName) -> ItemScript:
	var it := ItemScript.new()
	it.item_type = ItemScript.ItemType.KEY
	it.display_name = T.SIGIL_NAMES.get(biome, "Sigil")
	it.description = "A lord's seal. Two of three open the castle gate."
	it.board_effect = StringName("sigil_%s" % biome)
	return it

static func _place_name(g: BoardGraph, node_id: int) -> String:
	if node_id == BoardGraph.HUB_ID:
		return "hub"
	match g.type_of(node_id):
		RunMap.NodeType.BATTLE: return "battle camp"
		RunMap.NodeType.ELITE: return "elite"
		RunMap.NodeType.CAMPFIRE: return "campfire"
		RunMap.NodeType.SHOP: return "village"
		RunMap.NodeType.BOSS: return "throne"
		RunMap.NodeType.MINIBOSS: return "lord's hall"
		RunMap.NodeType.RIVAL_CAMP: return "rival camp"
		RunMap.NodeType.CASTLE_GATE: return "castle gate"
	return ""
