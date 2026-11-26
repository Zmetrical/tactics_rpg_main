extends Node
## Debug: plays a real campaign in a visible window, for a playtest report. Not part of the game.
## Run: godot --path . res://scripts/tools/campaign_bot.tscn  (SEED=<n>, CAMPAIGN_MINUTES=<n>, default 20)
## Fights are real: the party is played by the enemy AI brain, as in combat_preview's "The AI" pilot.
## Choices: every prop is used, the first enabled button on any card is pressed (skills, promotions, events),
## the first spoils card is taken, campfires rest, shops are left. Exits prefer unvisited locations.
## Never writes run_save.dat (RunSave.disabled). Prints "BOT:" lines.

const Unit = preload("res://scripts/battle/unit.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")

var _acc := 0.0
var _t0 := 0
var _minutes := 20.0
var _visited := {}
var _used := {}          # "loc:index" -> true
var _last_loc := -1
var _walk_at := 0
var _walk_tries := 0
var _handled_page := 0
var _turn_wait := 0.0
var _fights := 0
var _ended := false


func _ready() -> void:
	RunSave.disabled = true
	_minutes = float(OS.get_environment("CAMPAIGN_MINUTES")) if OS.get_environment("CAMPAIGN_MINUTES").is_valid_float() else 20.0
	_t0 = Time.get_ticks_msec()
	_boot.call_deferred()


func _boot() -> void:
	get_tree().current_scene = null   # survive scene changes as a child of root
	get_tree().change_scene_to_file("res://scenes/run/explore.tscn")
	_say("start, seed %s, %.0f min" % [OS.get_environment("SEED"), _minutes])


func _say(s: String) -> void:
	print("BOT: [%5.1fs] %s" % [(Time.get_ticks_msec() - _t0) / 1000.0, s])


func _process(delta: float) -> void:
	if _ended:
		return
	_acc += delta
	if _acc < 0.3:
		return
	var step := _acc
	_acc = 0.0
	if (Time.get_ticks_msec() - _t0) / 60000.0 > _minutes:
		_finish("time limit")
		return
	var v = get_tree().current_scene
	if v == null:
		return
	var path: String = v.scene_file_path
	if path.contains("victory") or path.contains("defeat"):
		_finish("run ended on " + path.get_file())
		return
	if not ("battle_view" in v and "mode" in v):
		return
	_drive(v, step)


func _drive(v, step: float) -> void:
	if v.content != null and v.content.card != null and v.content.card.visible:
		if v.content.card.has_method(&"is_typing") and v.content.card.is_typing():
			v.content.card.finish_typing()
			return
		var title = v.content.card.get_node_or_null("%Title")
		for b in v.content.card.find_children("*", "Button", true, false):
			if b.is_visible_in_tree() and not b.disabled:
				_say("card '%s' -> %s" % [title.text if title else "?", b.text])
				b.pressed.emit()
				return
		return
	if v._screens != null and v._screens.is_open():
		_screen(v._screens)
		return
	match v.mode:
		0:  # EXPLORE
			_explore(v)
		2:  # DEPLOY
			_say("deploy -> fight")
			v._begin_fight(v._deploy_surprise)
		3:  # COMBAT
			_combat(v, step)


func _screen(h) -> void:
	var page = h._page
	var id: int = page.get_instance_id() if page != null else 0
	if id == _handled_page:
		return
	_handled_page = id
	match h._kind:
		&"reward":
			var offer: Array = page.offer if "offer" in page and page.offer != null else []
			if not offer.is_empty() and offer[0] != null:
				_say("spoils: take %s (offered %s)" % [offer[0].item_name if "item_name" in offer[0] else str(offer[0]), offer.map(func(i): return i.item_name if i != null and "item_name" in i else "-")])
				h._on_reward(&"take", offer[0])
			_say("gold now %d" % RunState.gold)
			h._on_reward(&"leave", null)
		&"campfire":
			_say("campfire: rest")
			h._on_campfire(&"rest", null)
			h._on_campfire(&"leave", null)
		_:
			_say("screen %s: close" % h._kind)
			h.close()


func _combat(v, step: float) -> void:
	var b = v.battle_view.battle
	if b == null:
		return
	if not b.has_meta(&"bot"):
		b.set_meta(&"bot", true)
		_fights += 1
		_say("FIGHT %d at location %d: %d enemies %s" % [_fights, v.loc.id, v.enemies.size(), v.enemies.map(func(e): return e.unit_name)])
		b.log_gate = func() -> bool: return false
		b.reaction_decider = func(_r, _v) -> bool: return true
		b.oa_decider = func(_r, _m) -> bool: return true
		b.turn_started.connect(func(u) -> void:
			if u.side == Unit.Side.PLAYER:
				b._run_ai(u))
		_turn_wait = 0.0
	# Kick a player turn that is waiting for input (the first one, or one the hook missed).
	if b.current != null and b.current.side == Unit.Side.PLAYER and b.state == 0 and not b.presenting:
		_turn_wait += step
		if _turn_wait > 2.0:
			_turn_wait = 0.0
			_say("kick stalled player turn: %s" % b.current.unit_name)
			b._run_ai(b.current)
	else:
		_turn_wait = 0.0


func _explore(v) -> void:
	var here: int = v.loc.id
	if here != _last_loc:
		if _last_loc >= 0 and _fights > 0 and not _visited.has(here):
			pass
		_last_loc = here
		_visited[here] = true
		_walk_tries = 0
		_walk_at = 0
		var hp := PackedStringArray()
		for m in RunState.party:
			hp.append("%s L%d %d/%d" % [Classes.name_of(m), int(m.level), int(m.current_hp), Progression.max_hp(m)])
		_say("LOC %d '%s' tick %d gold %d visited %d | %s" % [here, v.scene.title if "title" in v.scene else "?", RunState.board.round, RunState.gold, _visited.size(), ", ".join(hp)])
	if not v.orders.is_empty():
		return
	# Drink a flask for anyone under 40% (H), once a location.
	if not _used.has("%d:flask" % here):
		_used["%d:flask" % here] = true
		for m in RunState.party:
			if int(m.current_hp) * 10 < Progression.max_hp(m) * 4 and v.has_method(&"_drink_flask"):
				_say("flask (low HP)")
				v._drink_flask()
				return
	# Props first, one a step.
	if v.content != null:
		var props: Array = v.content.props
		for i in props.size():
			var rec: Dictionary = props[i]
			var key := "%d:%s:%s" % [here, rec.get("kind", "?"), str(rec.get("cell", i))]
			if rec.get("hidden", false) or _used.has(key):
				continue
			_used[key] = true
			_say("use %s (%s)" % [rec.get("kind", "?"), rec.get("action", "?")])
			v._use(rec)
			return
	var now := Time.get_ticks_msec()
	if _walk_at != 0 and now - _walk_at < 6000:
		return
	_walk_at = now
	_walk_tries += 1
	if _walk_tries > 6:
		_say("STUCK at location %d: no exit reached after 6 tries" % here)
		_finish("stuck")
		return
	var fresh := Stage3DNoCell.NONE
	var any := Stage3DNoCell.NONE
	var exits: Array = v.loc.exits.duplicate()
	exits.shuffle()
	for x in exits:
		var strip: Array = v.scene.exits.get(x.to, [])
		if strip.is_empty() or strip.any(func(c) -> bool: return v.locked.has(c)):
			continue
		var cell: Vector2i = strip[strip.size() / 2]
		if v._path(v.trail.leader, cell).is_empty():
			continue
		if any == Stage3DNoCell.NONE:
			any = cell
		if not _visited.has(x.to) and fresh == Stage3DNoCell.NONE:
			fresh = cell
	var target := fresh if fresh != Stage3DNoCell.NONE else any
	if target == Stage3DNoCell.NONE:
		_say("no open exit reachable at location %d (try %d)" % [here, _walk_tries])
		return
	v._order(v.trail.leader, target)


func _finish(why: String) -> void:
	_ended = true
	var hp := PackedStringArray()
	for m in RunState.party:
		hp.append("%s L%d %d/%d" % [Classes.name_of(m), int(m.level), int(m.current_hp), Progression.max_hp(m)])
	_say("END (%s): %d fights, %d locations, gold %d, tick %d | %s" % [why, _fights, _visited.size(), RunState.gold, RunState.board.round if RunState.board else -1, ", ".join(hp)])
	await get_tree().create_timer(2.0).timeout
	get_tree().quit()


class Stage3DNoCell:
	const NONE := Vector2i(-9999, -9999)
