extends Node3D
## E3 exploration view (docs/exploration_mode.md 7-9): one scene for every location. Builds the location on the battle Stage3D
## and Grid, puts the party on its entry (or where it stood before a RunFlow screen), and drives EXPLORE mode: click-to-move and
## WASD steps, followers trailing the leader (party_trail.gd), split members (select 1-5 / Tab, click), regroup (G), walking off
## an exit strip -> one tick -> the neighbour location (RunFlow reloads this scene).
## E4: a room's camp stands on its markers; it spots a member (aggro radius + line of sight) -> DEPLOY (place the party on the blue
## tiles, Enter) -> COMBAT; clicking a camp enemy twice attacks first (surprise round, no deploy). The fight runs in the battle view
## (scenes/battle.tscn instanced with external = true) on this map; win -> EXP, room cleared, spoils; loss -> defeat; every living
## member on one exit (strip + entry cells) at the end of a player turn -> flee (1 tick, not in elite / lord / castle fights).
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Classes = preload("res://scripts/run/progression/classes.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const FoundText = preload("res://data/run/found_text.gd")
const Crystals = preload("res://scripts/run/progression/crystals.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const BattleView = preload("res://scripts/battle/battle_view.gd")
const Loader = preload("res://scripts/explore/location_loader.gd")
const Trail = preload("res://scripts/explore/party_trail.gd")
const Session = preload("res://scripts/explore/explore_session.gd")
const Tune = preload("res://data/run/explore_tuning.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const HudScript = preload("res://ui/explore/explore_hud.gd")
const Combat = preload("res://scripts/explore/combat_switch.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Progression = preload("res://scripts/run/progression/progression.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Content = preload("res://scripts/explore/explore_content.gd")
const EncounterRoll = preload("res://scripts/explore/encounter_roll.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const Dress = preload("res://scripts/explore/location_dress.gd")
const ForegroundFade = preload("res://scripts/explore/foreground_fade.gd")
const OverworldCacheScript = preload("res://scripts/run/overworld/overworld_cache.gd")
const BoardGenScript = preload("res://scripts/run/board/board_generator.gd")
const WorldScript = preload("res://scripts/explore/explore_world.gd")

enum Mode { EXPLORE, CARD, DEPLOY, COMBAT, TRANSITION }

const HL_EXIT := Color(0.35, 0.9, 0.45, 0.35)
const HL_LOCKED := Color(1.0, 0.3, 0.2, 0.4)
const HL_PATH := Color(1.0, 0.95, 0.4, 0.45)
const HL_HOVER := Color(1.0, 1.0, 1.0, 0.35)
const HL_SELECTED := Color(1.0, 1.0, 0.3, 0.5)
const HL_AGGRO := Color(1.0, 0.25, 0.2, 0.18)
const HL_DEPLOY := Color(0.2, 0.5, 1.0, 0.35)
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

@onready var stage: Stage3D = $Battle/Stage
@onready var battle_view: BattleView = $Battle
@onready var hud: HudScript = $UI/ExploreHUD

var mode := Mode.TRANSITION
var world
var loc
var scene
var grid: Grid
var units: Array[Unit] = []          # party order of the living members on the map
var member_index: Array[int] = []    # units[i] -> RunState.party index
var trail := Trail.new()
var flee_warned := false
var found_line := ""                 # what this place shows on arrival, if anything (data/run/found_text.gd)
var danger_held := false             # V: every enemy's attack tiles
var selected := 0                    # index into units
var orders := {}                     # units index -> Array[Vector2i] cells still to walk
var exit_to := {}                    # exit strip cell -> neighbour location id
var locked := {}                     # exit strip cell -> lock id (closed lock: blocks the cell)
var pending_exit := -1
var hover := Stage3D.NO_CELL
var _step_t := 0.0
var camp := {}                       # Combat.camp_of(): {node, enc, biome}; {} = no camp here
var enemies: Array[Unit] = []        # camp enemies on the map
var deploy := {}                     # DEPLOY: cell -> true
var _attack_pick: Unit = null        # first click of "attack first"
var content: Content                 # E5: props, checks, traps
var fight := {}                      # the fight being started: {source, depth, node_id, enc_node, space, lair}
var _deploy_surprise := -1           # DEPLOY -> Battle.surprise_side (ambush: the enemies)
var _pending_use := {}               # a prop the selected member walks up to, used on arrival
var actor_figs := {}                 # E7: rival id -> Array[Unit] standing in the location
var _talked := {}                    # rival id -> true: met this visit


func _ready() -> void:
	_ensure_actions()
	hud.member_picked.connect(_select)
	if not RunState.active:
		# Debug: EXPLORE_CONTINUE=1 loads the save (as the title's Continue does).
		if not (OS.get_environment("EXPLORE_CONTINUE") != "" and RunSave.load_run()):
			RunState.new_run(int(OS.get_environment("SEED")) if OS.get_environment("SEED").is_valid_int() else randi())
	if _needs_prebuild():
		return
	var ok: bool = await Session.ensure(get_tree(), func() -> void:
		hud.busy("Building the island for seed %d (first visit of this seed, about 25 s)..." % RunState.seed))
	if not ok:
		hud.busy("The world could not be built (see the log).")
		return
	world = RunState.explore_world
	var start := OS.get_environment("EXPLORE_START")
	if start.is_valid_int() and not RunState.has_meta(&"explore_start_done"):
		# Debug: EXPLORE_START=<location id> begins the run there (no tick).
		RunState.set_meta(&"explore_start_done", true)
		RunState.explore.enter(int(start), -1)
		RunState.board.space = int(start)
	loc = world.location(RunState.explore.location)
	if loc == null:
		hud.busy("Unknown location %d." % RunState.explore.location)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([RunState.seed, loc.id])
	var t0 := Time.get_ticks_msec()
	if OS.get_environment("EXPLORE_SCENE_FILE") != "":
		# Debug (screenshots): look at another scene of the same shape on this location.
		loc.scene_path = OS.get_environment("EXPLORE_SCENE_FILE")
		loc.region = StringName(OS.get_environment("EXPLORE_REGION"))
	camp = Combat.camp_of(loc, RunState.map, RunState.board, rng)
	scene = Loader.load_location(loc, RunState.party.size(), rng, camp.get("biome"))
	if not scene.valid:
		hud.busy("Location %d failed to load: %s" % [loc.id, scene.why])
		push_error("explore: " + scene.why)
		return
	Sound.set_music(&"explore")
	Sound.set_ambience(loc.biome)
	found_line = FoundText.line_for(RunState.seed, loc.id)
	var fresh: bool = RunState.explore.member_cells.size() != RunState.party.size() and RunState.explore.came_from >= 0
	_build_location()
	var paint := GroundPaint.new()
	paint.name = "GroundPaint"
	stage.add_child(paint)
	var used_road := Dress.used_road(scene, loc.kind == &"room")
	paint.paint(stage, grid, loc.region, used_road, hash([RunState.seed, loc.id]), scene.mood, Vector2i(scene.map.width, scene.map.height))
	Dress.grow_over_lanes(stage, grid, scene, loc.region, used_road, exit_to, hash([RunState.seed, loc.id]))
	_place_party()
	_place_camp()
	if not camp.is_empty():
		fight = {"source": Combat.CAMP_SOURCE[String(loc.room_type)], "depth": RunState.map.depth_of(loc.room_node),
				"node_id": loc.room_node, "enc_node": null, "space": -1, "lair": false}
	content = Content.new()
	content.name = "Content"
	add_child(content)
	content.setup(self)
	content.place()
	var here := OS.get_environment("EXPLORE_ACTOR_HERE")
	if here != "" and not RunState.has_meta(&"actor_here_done"):
		# Debug: EXPLORE_ACTOR_HERE=rival|band moves the first live actor of that kind into this location.
		RunState.set_meta(&"actor_here_done", true)
		for a in RunState.board.live_actors(&"rival" if here == "rival" else &"monster"):
			a.space = loc.id
			a.meet_player = false
			break
	_place_actors()
	for note in content.finish_away():
		print("explore: " + note)
		hud.say(note, 4.0)
	hud.say((scene.title if scene.title != "" else _place_name(loc)) + ("
" + found_line if found_line != "" else ""), 5.0 if found_line != "" else 3.0)
	_refresh_hud()
	var fade := ForegroundFade.new()
	fade.name = "ForegroundFade"
	stage.add_child(fade)
	fade.setup(stage, grid)
	refresh_highlights()
	print("explore: location %d (%s) %s in %d ms, tick %d" % [loc.id, loc.scene_path.get_file(), _fit_text(), Time.get_ticks_msec() - t0, RunState.board.round])
	await hud.fade(0.0, Tune.EXPLORE_FADE)
	await _opening_shot()
	mode = Mode.EXPLORE
	if OS.get_environment("EXPLORE_SHOT") != "":
		_shot(OS.get_environment("EXPLORE_SHOT"))
		return
	RunSave.save()   # D22: the location as it stands (a fight starting below is not saved mid-way)
	var gx := OS.get_environment("EXPLORE_GRANT_EXP")
	if gx.is_valid_int() and not RunState.has_meta(&"grant_done"):
		# Debug: EXPLORE_GRANT_EXP=n gives every member n EXP (level-up cards) and wounds the first member, then tries the flask.
		RunState.set_meta(&"grant_done", true)
		var lv := 0
		for m in RunState.party:
			lv += int(m.level)
		RunState.set_meta(&"levels_seen", lv)
		print("explore: debug ups %s" % str(Progression.grant(RunState.party, int(gx)).size()))
		RunState.party[0].current_hp = 1
		sync_hp()
	await _level_up(false)
	if gx.is_valid_int():
		await _flask()
		print("explore: debug after flask: %s HP %d, flask %s, points %d" % [Classes.name_of(RunState.party[0]), RunState.party[0].current_hp,
				str(RunState.board.flask), RunState.party[0].discipline_points + RunState.party[0].stat_points])
	if OS.get_environment("EXPLORE_OVERVIEW_TEST") != "" and RunState.board.round >= int(OS.get_environment("EXPLORE_OVERVIEW_TEST")):
		open_overview()
		return
	if OS.get_environment("EXPLORE_AUTOUSE") != "":
		_autouse()
		return
	if RunState.board.race_over != "":
		print("explore: race over: " + RunState.board.race_over)
		RunState.end_reason = RunState.board.race_over
		RunFlow.go("defeat")
		return
	if _actor_arrival():
		return
	if fresh and _roll_encounter():
		return
	if OS.get_environment("EXPLORE_AUTOFIGHT") != "" and not enemies.is_empty():
		_autofight()
		return
	_autowalk()


## Debug: EXPLORE_AUTOWALK=n walks the leader to an open exit n times (a different neighbour than the one it came from when it
## can), then quits. Smoke test of loading, walking, the trail and transitions: `EXPLORE_AUTOWALK=5 SEED=1 godot --headless res://scenes/run/explore.tscn`.
func _autowalk() -> void:
	var env := OS.get_environment("EXPLORE_AUTOWALK")
	if not env.is_valid_int():
		return
	var left: int = RunState.get_meta(&"autowalk_left", int(env))
	if left <= 0:
		print("explore autowalk: done, tick %d" % RunState.board.round)
		get_tree().quit()
		return
	RunState.set_meta(&"autowalk_left", left - 1)
	var best := Stage3D.NO_CELL
	for x in loc.exits:
		var strip: Array = scene.exits.get(x.to, [])
		if strip.is_empty() or strip.any(func(c: Vector2i) -> bool: return locked.has(c)):
			continue
		if best == Stage3D.NO_CELL or x.to != RunState.explore.came_from:
			best = strip[strip.size() / 2]
	if best == Stage3D.NO_CELL or _path(trail.leader, best).is_empty():
		print("explore autowalk: no open exit reachable from location %d" % loc.id)
		get_tree().quit(1)
		return
	_order(trail.leader, best)


# --- Building -------------------------------------------------------------------------------------------------------------

func _build_location() -> void:
	var built: Dictionary = BattleView.grid_from_map(scene.map)
	grid = built["grid"]
	stage.build_map(grid, Vector2i(scene.map.width, scene.map.height))
	stage.build_props(scene.map.props)
	stage.build_prop_shadows(scene.map.grid_props, grid)
	_restore_used_opportunity()
	if not loc.mirror and loc.rot == 0:
		stage.build_tile_layers(loc.scene_path)
	var next_id: int = scene.map.grid_props.size() + 1
	Dress.close_exits(stage, grid, scene, loc.region, next_id)
	# Exits: every strip leads on; explore_content.gd puts lock / hidden / passage props on the shut ones (and fills `locked`).
	for x in loc.exits:
		for c: Vector2i in scene.exits.get(x.to, []):
			exit_to[c] = x.to


func _place_party() -> void:
	var st = RunState.explore
	var cells: Array[Vector2i] = []
	if st.member_cells.size() == RunState.party.size():
		cells = st.member_cells.duplicate()
	else:
		var entry: Array = scene.entries.get(st.came_from, [])
		var pool: Array[Vector2i] = []
		for c: Vector2i in entry:
			pool.append(c)
		for c: Vector2i in scene.map.player_cells:
			if not pool.has(c):
				pool.append(c)
		for i in RunState.party.size():
			cells.append(pool[mini(i, pool.size() - 1)])
	var taken := {}
	for i in RunState.party.size():
		var member = RunState.party[i]
		if member.current_hp <= 0:
			continue
		var cell := _free_near(cells[i], taken)
		taken[cell] = true
		var u: Unit = BattleView.run_unit(member, cell)
		u.height = grid.height_at(cell)
		units.append(u)
		member_index.append(i)
		stage.add_unit(u)
	trail.reset(units.size(), clampi(st.leader, 0, maxi(units.size() - 1, 0)), _split_for_units(st.split))
	selected = trail.leader
	var lead := units[trail.leader]
	for u in units:
		if u != lead:
			u.face_toward(lead.cell)
	stage.set_camera_home(stage.cell_top(lead.cell), true, 0.01)


func _split_for_units(split: Array[bool]) -> Array[bool]:
	var out: Array[bool] = []
	for pi in member_index:
		out.append(pi < split.size() and split[pi])
	return out


## `cell` if free and walkable, else the nearest free walkable cell (breadth first).
func _free_near(cell: Vector2i, taken: Dictionary) -> Vector2i:
	var seen := {cell: true}
	var q: Array[Vector2i] = [cell]
	var head := 0
	while head < q.size():
		var c := q[head]
		head += 1
		if grid.is_walkable(c) and not taken.has(c) and not exit_to.has(c):
			return c
		for d in DIRS:
			var n := c + d
			if not seen.has(n) and grid.has_tile(n):
				seen[n] = true
				q.append(n)
	return cell


# --- Input ----------------------------------------------------------------------------------------------------------------

static func _ensure_actions() -> void:
	var keys := {
		&"explore_up": [KEY_W, KEY_UP], &"explore_down": [KEY_S, KEY_DOWN], &"explore_left": [KEY_A, KEY_LEFT], &"explore_right": [KEY_D, KEY_RIGHT],
		&"explore_regroup": [KEY_G], &"explore_next": [KEY_TAB], &"explore_overview": [KEY_M], &"explore_interact": [KEY_F],
		&"explore_flask": [KEY_H], &"explore_levelup": [KEY_L],
		&"explore_select_1": [KEY_1], &"explore_select_2": [KEY_2], &"explore_select_3": [KEY_3], &"explore_select_4": [KEY_4], &"explore_select_5": [KEY_5],
	}
	for action: StringName in keys:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for k: int in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)


func _unhandled_input(event: InputEvent) -> void:
	if mode == Mode.DEPLOY:
		_deploy_input(event)
		return
	if mode != Mode.EXPLORE:
		return
	if event is InputEventKey and event.keycode == BattleView.DANGER_KEY and not event.echo:
		danger_held = event.pressed
		refresh_highlights()
		return
	if event is InputEventMouseMotion:
		var c := _mouse_cell()
		if c != hover:
			hover = c
			refresh_highlights()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var c := _mouse_cell()
			var e := _enemy_at(c)
			var rec: Dictionary = content.prop_at(c)
			if e != null:
				_attack_click(e)
			elif not rec.is_empty():
				_walk_to_use(rec)
			else:
				_order(selected, c)
		return
	for i in 4:
		if event.is_action_pressed([&"explore_up", &"explore_right", &"explore_down", &"explore_left"][i], true):
			_step_key(i)
			return
	for i in 5:
		if event.is_action_pressed(StringName("explore_select_%d" % (i + 1))):
			_select(i)
			return
	if event.is_action_pressed(&"explore_next"):
		_select((selected + 1) % units.size())
	elif event.is_action_pressed(&"explore_regroup"):
		trail.regroup()
		for i in orders.keys():
			if i != trail.leader:
				orders.erase(i)
		hud.say("Regroup.")
		_refresh_hud()
	elif event.is_action_pressed(&"explore_overview"):
		open_overview()
	elif event.is_action_pressed(&"explore_flask"):
		_flask()
	elif event.is_action_pressed(&"explore_levelup"):
		_level_up(true)
	elif event.is_action_pressed(&"explore_interact"):
		var rec: Dictionary = content.prop_near(units[selected].cell)
		if rec.is_empty():
			hud.say("Nothing to use here.")
		else:
			_use(rec)


func _mouse_cell() -> Vector2i:
	var pos := get_viewport().get_mouse_position()
	return Stage3D.pick_cell(stage.camera.project_ray_origin(pos), stage.camera.project_ray_normal(pos), grid)


func _select(i: int) -> void:
	if i < 0 or i >= units.size():
		return
	selected = i
	_refresh_hud()
	refresh_highlights()


## WASD relative to the camera: up = away from the camera, snapped to the nearest grid axis.
func _step_key(screen_dir: int) -> void:
	var fwd := -stage.camera.global_transform.basis.z
	var right := stage.camera.global_transform.basis.x
	var v: Vector3 = [fwd, right, -fwd, -right][screen_dir]
	var d := Vector2i(signi(roundi(v.x)), 0) if absf(v.x) >= absf(v.z) else Vector2i(0, signi(roundi(v.z)))
	if d == Vector2i.ZERO:
		d = Vector2i(signf(v.x), 0) if absf(v.x) >= absf(v.z) else Vector2i(0, signf(v.z))
	_order(selected, units[selected].cell + d)


## Walk unit `i` to `cell` (shortest path for its jump). A non-leader leaves the trail (D6 split).
func _order(i: int, cell: Vector2i) -> void:
	if i < 0 or i >= units.size() or cell == Stage3D.NO_CELL:
		return
	if locked.has(cell):
		hud.say(content.reason(locked[cell]))
		return
	var path := _path(i, cell)
	if path.is_empty():
		return
	if i != trail.leader:
		trail.split[i] = true
	orders[i] = path
	_refresh_hud()


func _path(i: int, cell: Vector2i) -> Array[Vector2i]:
	var u := units[i]
	var r: Dictionary = grid.reach(u.cell, 1 << 16, u.jump, _blocking_for(i))
	if not r["dist"].has(cell) or cell == u.cell:
		return []
	return grid.path_to(r["prev"], u.cell, cell)


## Cells unit `i` may not walk through: split members (and, for a non-leader, the leader). Trail followers step aside.
func _blocking_for(i: int) -> Dictionary:
	var b := {}
	for j in units.size():
		if j == i:
			continue
		if j == trail.leader or trail.split[j]:
			b[units[j].cell] = true
	for e in enemies:
		if e.is_alive():
			b[e.cell] = true
	for id: int in actor_figs:
		for f: Unit in actor_figs[id]:
			b[f.cell] = true
	return b


# --- Walking --------------------------------------------------------------------------------------------------------------

var _autocard_t := 0.0

func _process(delta: float) -> void:
	if OS.get_environment("EXPLORE_AUTOCARD") != "" and content != null and content.card.visible:
		# Debug: click the card's first enabled option every 0.3 s.
		_autocard_t += delta
		if _autocard_t > 0.3:
			_autocard_t = 0.0
			if content.card.is_typing():
				content.card.finish_typing()
			for b in content.card.find_children("*", "Button", true, false):
				if b.visible and not b.disabled:
					print("explore autocard: %s" % b.text)
					b.pressed.emit()
					break
	if mode != Mode.EXPLORE:
		return
	_step_t += delta
	if _step_t < Tune.EXPLORE_STEP_TIME:
		return
	_step_t = 0.0
	_advance()


func _advance() -> void:
	var moved := false
	var lead_i := trail.leader
	var lead := units[lead_i]
	if orders.has(lead_i):
		var next: Vector2i = _next_step(lead_i)
		if next == Stage3D.NO_CELL:
			orders.erase(lead_i)
		else:
			var from := lead.cell
			_move(lead, next)
			trail.leader_stepped(from)
			stage.set_camera_home(stage.cell_top(next), true, Tune.EXPLORE_STEP_TIME * 2.0)
			moved = true
			if exit_to.has(next):
				_try_exit(exit_to[next])
	for i in orders.keys():
		if i == lead_i:
			continue
		var next: Vector2i = _next_step(i)
		if next == Stage3D.NO_CELL or exit_to.has(next) and pending_exit < 0:
			orders.erase(i)
			continue
		_move(units[i], next)
		moved = true
	var others := _blocking_for(-1)
	for i in trail.followers():
		var u := units[i]
		var target := trail.target_of(i, u.cell)
		if target == u.cell:
			continue
		var next := Trail.step_toward(grid, u.cell, target, u.jump, others)
		if next != u.cell:
			_move(u, next)
			moved = true
	if pending_exit >= 0 and _gathered():
		_leave(pending_exit)
		return
	if moved:
		content.after_step()
		if mode != Mode.EXPLORE:
			return
		if not _pending_use.is_empty() and not orders.has(selected):
			var rec := _pending_use
			_pending_use = {}
			if (rec["use"] as Array).has(units[selected].cell):
				_use(rec)
				return
	if moved and mode == Mode.EXPLORE:
		_check_rival_contact()
		if mode != Mode.EXPLORE:
			return
	if moved and Combat.spotted(grid, enemies, units) != null:
		hud.say("Spotted!")
		_start_combat(&"spotted")
		return
	if moved:
		refresh_highlights()


## The next cell of unit `i`'s order (popped). Something new in the way (a noticed trap, a member) -> re-plan to the same goal;
## NO_CELL when there is no way any more. Clears the order on its last step.
func _next_step(i: int) -> Vector2i:
	var path: Array = orders[i]
	var next: Vector2i = path.pop_front()
	if _blocking_for(i).has(next) or not grid.is_walkable(next):
		var goal: Vector2i = path.back() if not path.is_empty() else next
		var again := _path(i, goal)
		if again.is_empty():
			return Stage3D.NO_CELL
		orders[i] = again
		path = again
		next = path.pop_front()
	if path.is_empty():
		orders.erase(i)
	return next


func _move(u: Unit, cell: Vector2i) -> void:
	u.face_toward(cell)
	u.cell = cell
	u.height = grid.height_at(cell)
	stage.move_unit(u)
	if u == units[trail.leader]:
		Sound.play(&"footstep")   # the leader only: a party of four must not play four steps


func _gathered() -> bool:
	var lead := units[trail.leader]
	for i in units.size():
		if Grid.distance(units[i].cell, lead.cell) > Tune.TRAIL_GATHER_DIST:
			return false
	return true


## The leader stepped onto an exit strip. Leave now, or first call the split members back (8.1).
func _try_exit(to: int) -> void:
	if _gathered():
		_leave(to)
		return
	pending_exit = to
	trail.regroup()
	for i in orders.keys():
		if i != trail.leader:
			orders.erase(i)
	hud.say("Gathering the party...")


func _leave(to: int) -> void:
	mode = Mode.TRANSITION
	pending_exit = -1
	for a in RunState.board.actors_at(loc.id):
		a.meet_player = false   # you walked away: whoever stood here moves on
	await hud.fade(1.0, Tune.EXPLORE_FADE)
	Session.travel(loc.id, to)
	RunFlow.go("explore")


## Before a RunFlow screen (shop, campfire, spoils): remember where everyone stands so the location resumes as it was (15.2).
func store_positions() -> void:
	var st = RunState.explore
	st.member_cells.clear()
	st.split.clear()
	for i in RunState.party.size():
		var k := member_index.find(i)
		st.member_cells.append(units[k].cell if k >= 0 else units[trail.leader].cell)
		st.split.append(k >= 0 and trail.split[k])


# --- HUD / highlights -----------------------------------------------------------------------------------------------------

## What an enemy can reach, as in battle (battle_view._threat_tint): the hovered enemy's tiles; holding V, every enemy's attack tiles.
func _threat_tint(colors: Dictionary) -> void:
	var taken := {}
	for u in units:
		if u.is_alive():
			taken[u.cell] = true
	for e in enemies:
		if e.is_alive():
			taken[e.cell] = true
	if danger_held:
		for e in enemies:
			if e.is_alive():
				for c: Vector2i in AiBrain.threat_cells(grid, e, taken)["attack"]:
					colors[c] = BattleView.HL_RANGE
	var hovered = _enemy_at(hover)
	if hovered != null:
		var threat := AiBrain.threat_cells(grid, hovered, taken)
		for c: Vector2i in threat["attack"]:
			colors[c] = BattleView.HL_RANGE
		for c: Vector2i in threat["move"]:
			colors[c] = BattleView.HL_REACH


func refresh_highlights() -> void:
	var colors := {}
	_threat_tint(colors)
	if mode == Mode.DEPLOY:
		for c: Vector2i in deploy:
			colors[c] = HL_DEPLOY
		if units.size() > 0:
			colors[units[selected].cell] = HL_SELECTED
		stage.set_highlights(colors)
		return
	_aggro_tint(colors)
	for c: Vector2i in exit_to:
		colors[c] = HL_LOCKED if locked.has(c) else HL_EXIT
	if hover != Stage3D.NO_CELL and units.size() > 0:
		for c in _path(selected, hover):
			colors[c] = HL_PATH
		colors[hover] = HL_HOVER
	if units.size() > 0:
		colors[units[selected].cell] = HL_SELECTED
	stage.set_highlights(colors)


func _refresh_hud() -> void:
	var board = RunState.board
	var flask := 0
	for f in board.flask:
		flask += int(f)
	var points := 0
	for m in RunState.party:
		points += int(m.discipline_points) + int(m.stat_points) + (1 if Classes.can_promote(m) else 0)
	var top := "TICK %d   GOLD %d   FLASK %d (H)%s   %s" % [board.round, RunState.gold, flask,
			"   LEVEL UP: %d point(s) (L)" % points if points > 0 else "", _place_name(loc)]
	var exits := []
	for x in loc.exits:
		var nb = world.location(x.to)
		var named: bool = RunState.explore.visited.has(x.to)
		exits.append({"dir": x.dir, "slot": x.slot, "name": _place_name(nb) if named else "?",
				"locked": x.lock_id >= 0 and not board.opened_locks.has(x.lock_id)})
	var party := []
	for i in units.size():
		var u := units[i]
		party.append({"name": u.data.resource_path.get_file().get_basename().capitalize(), "hp": u.hp, "max_hp": u.max_hp,
				"selected": i == selected, "split": trail.split[i], "leader": i == trail.leader})
	hud.refresh(top, exits, party)


func _place_name(l) -> String:
	var region := String(l.region).replace("_", " ").capitalize()
	if l.kind == &"room":
		return "%s (%s)" % [String(l.room_type).replace("_", " ").capitalize(), region]
	return "Road, %s" % region


func _fit_text() -> String:
	return "%s %s%s r%d" % [loc.shape, loc.modifier, " mirrored" if loc.mirror else "", loc.rot]


# --- Combat (E4) ----------------------------------------------------------------------------------------------------------

## The room's camp: the enemies MapLoader picked for its markers, scaled for the room's depth, standing watch.
func _place_camp() -> void:
	if camp.is_empty():
		return
	var taken := {}
	for u in units:
		taken[u.cell] = true
	for i in scene.map.enemy_cells.size():
		var cell: Vector2i = scene.map.enemy_cells[i]
		if taken.has(cell):
			continue
		var e := Unit.new(scene.map.enemy_units[i], Unit.Side.ENEMY, cell)
		EncounterBuilder.scale_enemy(e, camp["enc"]["enemy_scale"])
		e.height = grid.height_at(cell)
		if units.size() > 0:
			e.face_toward(units[trail.leader].cell)
		enemies.append(e)
		stage.add_unit(e)


func _enemy_at(cell: Vector2i) -> Unit:
	for e in enemies:
		if e.is_alive() and e.cell == cell:
			return e
	return null


## Faint red on the tiles a camp watches, once a member is close (10.2).
func _aggro_tint(colors: Dictionary) -> void:
	for e in enemies:
		if not e.is_alive():
			continue
		var close := false
		for u in units:
			if Grid.distance(u.cell, e.cell) <= Tune.AGGRO_RADIUS + Tune.AGGRO_TINT_MARGIN:
				close = true
		if not close:
			continue
		for dz in range(-Tune.AGGRO_RADIUS, Tune.AGGRO_RADIUS + 1):
			for dx in range(-Tune.AGGRO_RADIUS, Tune.AGGRO_RADIUS + 1):
				var c := e.cell + Vector2i(dx, dz)
				if absi(dx) + absi(dz) <= Tune.AGGRO_RADIUS and grid.has_tile(c) and Combat.sees(grid, e.cell, c):
					colors[c] = HL_AGGRO


## Attack first (D6): click a camp enemy, then click it again. A member must be within SURPRISE_RANGE.
func _attack_click(e: Unit) -> void:
	var near := false
	for u in units:
		if Grid.distance(u.cell, e.cell) <= Tune.SURPRISE_RANGE:
			near = true
	if not near:
		hud.say("Too far to strike first.")
		return
	if _attack_pick != e:
		_attack_pick = e
		hud.say("Click it again to attack first (surprise round).")
		return
	_start_combat(&"surprise")


## trigger: &"surprise" (you attack first: no deploy, enemies lose their first turn) or &"spotted" (deploy, no surprise).
func _start_combat(trigger: StringName) -> void:
	orders.clear()
	pending_exit = -1
	if trigger == &"surprise":
		_begin_fight(Unit.Side.PLAYER)
		return
	_deploy_surprise = Unit.Side.ENEMY if trigger == &"ambush" else -1
	mode = Mode.DEPLOY
	var party_cells: Array = []
	for u in units:
		party_cells.append(u.cell)
	var enemy_cells: Array = []
	for e in enemies:
		enemy_cells.append(e.cell)
	deploy = Combat.deploy_zone(grid, party_cells, enemy_cells, [], exit_to,
			Tune.AMBUSH_DEPLOY_RADIUS if trigger == &"ambush" else Tune.DEPLOY_RADIUS)
	hud.busy("Deploy: click a member, then a blue tile. Enter starts the fight.")
	_refresh_hud()
	refresh_highlights()


func _deploy_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept"):
		_begin_fight(_deploy_surprise)
		return
	if not (event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	_deploy_click(_mouse_cell())


## Click a member to pick it, then a blue tile to put it there.
func _deploy_click(cell: Vector2i) -> void:
	for i in units.size():
		if units[i].cell == cell:
			selected = i
			_refresh_hud()
			refresh_highlights()
			return
	if not deploy.has(cell) or _enemy_at(cell) != null:
		return
	var u := units[selected]
	u.cell = cell
	u.height = grid.height_at(cell)
	stage.settle_unit(u)
	refresh_highlights()


func _begin_fight(surprise: int) -> void:
	if mode == Mode.COMBAT:
		return
	mode = Mode.COMBAT
	deploy.clear()
	hud.show_explore(false)
	stage.set_highlights({})
	var all: Array[Unit] = []
	for u in units:
		if u.is_alive():
			all.append(u)
	for e in enemies:
		if e.is_alive():
			all.append(e)
	battle_view.external_ended.connect(_on_fight_ended, CONNECT_ONE_SHOT)
	battle_view.prop_records = scene.map.grid_props
	battle_view.opportunity_spent = bool(RunState.explore.loc_state.get(loc.id, {}).get(&"opportunity_used", false))
	battle_view.begin_external(grid, all, RunState.rng, surprise)
	battle_view.battle.opportunity_used.connect(_on_opportunity_used)
	battle_view.battle.rescue_flask = func(u: Unit, spend: bool) -> bool:
		var slot: int = member_index[units.find(u)] if units.has(u) else -1
		if slot < 0 or slot >= RunState.board.flask.size() or int(RunState.board.flask[slot]) <= 0:
			return false
		if spend:
			RunState.board.flask[slot] = int(RunState.board.flask[slot]) - 1
		return true
	battle_view.battle.turn_ended.connect(_on_fight_turn_ended)
	print("explore: fight at location %d (%s), %d enemies, surprise %d" % [loc.id, loc.room_type, enemies.size(), surprise])


## A toppled wall or cut bridge stays gone from the moment the party comes back, not only once a fight starts.
func _restore_used_opportunity() -> void:
	if not bool(RunState.explore.loc_state.get(loc.id, {}).get(&"opportunity_used", false)):
		return
	var used := Opportunities.find(scene.map.grid_props)
	if used.is_empty() or not (used["op"] == &"topple_wall" or used["op"] == &"cut_bridge"):
		return
	if used["op"] == &"cut_bridge":
		for c: Vector2i in used["cells"]:
			grid.walls[c] = true
	grid.remove_prop(used["prop_id"])
	stage.hide_props_at(used["cells"])


## A used scene object stays used when the party comes back (loc_state).
func _on_opportunity_used(_op: StringName) -> void:
	var ls: Dictionary = RunState.explore.loc_state.get(loc.id, {})
	ls[&"opportunity_used"] = true
	RunState.explore.loc_state[loc.id] = ls


## After a player turn: every living member on one exit (strip + its entry cells) -> flee (D17).
func _on_fight_turn_ended(u: Unit) -> void:
	if mode != Mode.COMBAT or u.side != Unit.Side.PLAYER or Combat.NO_FLEE.has(String(loc.room_type)):
		return
	var by_to := {}
	for x in loc.exits:
		if scene.exits.get(x.to, []).any(func(c: Vector2i) -> bool: return locked.has(c)):
			continue
		var cells := {}
		for c: Vector2i in scene.exits.get(x.to, []):
			cells[c] = true
		for c: Vector2i in scene.entries.get(x.to, []):
			cells[c] = true
		by_to[x.to] = cells
	var to := Combat.flee_target(units, by_to)
	if to < 0:
		return
	var left_behind := units.filter(func(m: Unit) -> bool: return m.is_down())
	if not left_behind.is_empty() and not flee_warned:   # the first time, warn: end another turn here to go
		flee_warned = true
		battle_view.battle.log_message.emit("Fleeing now leaves %d Down to crystal. End another turn here to go." % left_behind.size())
		return
	mode = Mode.TRANSITION
	_write_back(false)
	if fight.has("actor"):
		var board = RunState.board
		board.phase = &"end"
		board.away_actor = -1
		RunState.encounter_node = null
	hud.show_explore(true)
	hud.say("You flee.")
	await hud.fade(1.0, Tune.EXPLORE_FADE)
	Session.travel(loc.id, to)
	RunFlow.go("explore")


func _on_fight_ended(won: bool) -> void:
	if mode != Mode.COMBAT:
		return
	Sound.set_music(&"explore")
	mode = Mode.TRANSITION
	_write_back(won)
	if not won:
		print("explore: party lost at location %d" % loc.id)
		RunFlow.go("defeat")
		return
	var source: StringName = fight["source"]
	if int(fight["node_id"]) >= 0 or fight.has("actor"):
		# Finished on return by turn_director._return_from_away (content.finish_away): EXP, cleared, Sigil, key, quests, rival loot.
		var board = RunState.board
		board.phase = &"away"
		board.away_node = int(fight["node_id"])
		board.away_space = -1
		if int(fight["node_id"]) >= 0:
			board.away_actor = -1
			RunState.current_node = int(fight["node_id"])
			RunState.encounter_node = null
		else:
			RunState.current_node = null
		store_positions()
		print("explore: won at location %d (%s)" % [loc.id, source])
		RunFlow.go("victory" if source == &"boss" else "reward")
		return
	else:
		RunState.explore.safe_until[loc.id] = RunState.board.round + Tune.SAFE_TICKS
		if fight["lair"]:
			RunState.board.consumed_spaces[loc.id] = true
		RunState.current_node = null
		RunState.encounter_node = fight["enc_node"]
	var amount := Progression.exp_for(source, int(fight["depth"]))
	for up in Progression.grant(RunState.party, amount):
		print("explore: %s reached level %d" % [Classes.name_of(up["member"]), int(up["to"])])
	print("explore: won at location %d (%s), +%d EXP each" % [loc.id, source, amount])
	store_positions()
	RunFlow.go("victory" if source == &"boss" else "reward")


## HP and worn gear back into RunState.party (as battle_view._leave_battle). A won fight revives the fallen at REVIVE_HP.
func _write_back(won: bool) -> void:
	var lost: Array[int] = []
	for i in units.size():
		var u := units[i]
		if member_index[i] < 0:
			continue
		var member = RunState.party[member_index[i]]
		member.current_hp = maxi(u.hp, RunTuning.REVIVE_HP if u.is_down() and won else 0)
		member.equipment = Classes.rebuild_worn(member, u)
		if u.is_crystal or (u.is_down() and not won):   # counted out, or left behind by fleeing
			var gear: Array = []
			for slot in Equipment.ALL_SLOTS:
				var item = member.equipment.get_item(slot)
				if item != null and item.item_type != Item.ItemType.CONSUMABLE:
					gear.append(item)
			Crystals.drop(RunState.board, loc.id, Classes.name_of(member), u.cell, gear)
			print("explore: %s is lost to a crystal at location %d" % [Classes.name_of(member), loc.id])
			lost.append(member_index[i])
	lost.sort()
	lost.reverse()
	for gone: int in lost:
		Crystals.remove_member(RunState.party, RunState.board.flask, gone)
		for k in member_index.size():
			if member_index[k] == gone:
				member_index[k] = -1
			elif member_index[k] > gone:
				member_index[k] -= 1


## Debug: EXPLORE_AUTOFIGHT=win|lose|flee in a camp room (EXPLORE_START=<room id>): spotted -> deploy -> Enter -> fight, then
## ends it that way after two seconds (win / lose by zeroing HP, flee by putting the party on an exit).
func _autofight() -> void:
	var how := OS.get_environment("EXPLORE_AUTOFIGHT")
	if how == "surprise":
		_start_combat(&"surprise")
	else:
		_start_combat(&"spotted")
		await get_tree().create_timer(0.5).timeout
		_begin_fight(-1)
	await get_tree().create_timer(2.0).timeout
	var cur: Unit = battle_view.battle.current
	print("explore autofight: battle state %d, current %s" % [battle_view.battle.state, cur.data.display_name if cur != null else "-"])
	if how == "flee":
		var x = loc.exits[0]
		for ex in loc.exits:
			if not scene.exits.get(ex.to, []).any(func(c: Vector2i) -> bool: return locked.has(c)):
				x = ex
				break
		var cells: Array = scene.exits[x.to] + scene.entries[x.to]
		for i in units.size():
			units[i].cell = cells[i % cells.size()]
		_on_fight_turn_ended(units[0])
		return
	for u in (units if how == "lose" else enemies):
		u.hp = 0
	battle_view.battle.check_end()


# --- E5: using things, random encounters ----------------------------------------------------------------------------------

## The selected member walks to the nearest cell next to `rec`, then uses it (or uses it now when already there).
func _walk_to_use(rec: Dictionary) -> void:
	var u := units[selected]
	if (rec["use"] as Array).has(u.cell):
		_use(rec)
		return
	var best: Array[Vector2i] = []
	for c: Vector2i in rec["use"]:
		if not grid.is_walkable(c):
			continue
		var p := _path(selected, c)
		if not p.is_empty() and (best.is_empty() or p.size() < best.size()):
			best = p
	if best.is_empty():
		hud.say(content.reason(rec["action"]) if rec.has("strip") else "Can't reach it.")
		return
	if selected != trail.leader:
		trail.split[selected] = true
	orders[selected] = best
	_pending_use = rec


func _use(rec: Dictionary) -> void:
	mode = Mode.CARD
	orders.clear()
	hud.show_explore(false)
	await content.use(rec)
	if mode != Mode.CARD:
		return   # the card left the location (shop, rest, recruit reload, battle)
	sync_hp()
	hud.show_explore(true)
	mode = Mode.EXPLORE
	_refresh_hud()
	refresh_highlights()


## A card that is not a prop use (a sprung trap) holds exploration input meanwhile.
func set_card_mode(on: bool) -> void:
	if on:
		mode = Mode.CARD
		orders.clear()
		hud.show_explore(false)
	else:
		hud.show_explore(true)
		mode = Mode.EXPLORE
		refresh_highlights()


## Members' HP after a card changed RunState.party (shrine, trap, event): the Units follow.
func sync_hp() -> void:
	for i in units.size():
		var m = RunState.party[member_index[i]]
		units[i].hp = clampi(m.current_hp, 0, units[i].max_hp)
	_refresh_hud()


## On entering a road square (11): roll; on a hit the group spawns away from the side you came in by and you deploy.
## Returns true when a fight started. EXPLORE_FORCE_ENC=1 (debug) makes every roll hit.
func _roll_encounter() -> bool:
	var st = RunState.explore
	var board = RunState.board
	var before := int(st.visits.get(loc.id, 1)) - 1
	var p := EncounterRoll.chance(loc, board, st, before, board.actors_at(loc.id).size())
	var r := EncounterRoll.roll(RunState.seed, loc.id, board.round)
	if OS.get_environment("EXPLORE_NO_ENC") != "":
		p = 0.0
	var forced := OS.get_environment("EXPLORE_FORCE_ENC") != "" and p > 0.0
	print("explore: roll loc=%d p=%.2f r=%.2f hit=%s" % [loc.id, p, r, str(r < p or forced)])
	if not (r < p or forced):
		return false
	var lair := EncounterRoll.is_lair(loc, board, before)
	var enc := Combat.random_encounter(loc, RunState.rng)
	var biome = enc["biome"]
	var entry_side := ""
	var back = loc.exit_to(st.came_from)
	if back != null:
		entry_side = "near_" + ["N", "E", "S", "W"][back.dir]
	var cells: Array[Vector2i] = []
	var groups: Array = scene.spawns.keys()
	groups.sort()
	for gname: String in groups:
		if gname != entry_side:
			cells.append_array(scene.spawns[gname])
	if cells.is_empty() and scene.spawns.has(entry_side):
		cells.append_array(scene.spawns[entry_side])
	var taken := {}
	for u in units:
		taken[u.cell] = true
	var free: Array[Vector2i] = []
	for c in cells:
		if not taken.has(c) and grid.is_walkable(c):
			free.append(c)
	var n := mini(RunState.rng.randi_range(biome.enemy_count_min, maxi(biome.enemy_count_min, biome.enemy_count_max)), mini(free.size(), biome.enemy_roster.size()))
	if n < 1:
		return false
	for i in n:
		var e := Unit.new(biome.enemy_roster[i], Unit.Side.ENEMY, free[i])
		EncounterBuilder.scale_enemy(e, enc["enc"]["enemy_scale"])
		e.height = grid.height_at(free[i])
		e.face_toward(units[trail.leader].cell)
		enemies.append(e)
		stage.add_unit(e)
	fight = {"source": &"ambush", "depth": loc.depth, "node_id": -1, "enc_node": enc["node"], "space": loc.id, "lair": lair}
	hud.say("Ambush!" if lair else "Enemies on the road!")
	_start_combat(&"ambush" if lair else &"spotted")
	if OS.get_environment("EXPLORE_AUTOFIGHT") != "":
		_autofight_after_deploy()
	return true


## Debug: with EXPLORE_AUTOFIGHT set, a random encounter deploys, starts and is won after two seconds.
func _autofight_after_deploy() -> void:
	await get_tree().create_timer(0.5).timeout
	_begin_fight(_deploy_surprise)
	await get_tree().create_timer(2.0).timeout
	for e in enemies:
		e.hp = 0
	battle_view.battle.check_end()


## Debug: EXPLORE_AUTOUSE=1 uses every prop of the location in turn, clicking the card's first enabled option each time, then
## walks on like EXPLORE_AUTOWALK. Smoke test of the content handlers on the card.
func _autouse() -> void:
	for rec in content.props.duplicate():
		if rec.get("hidden", false) or not content.props.has(rec):
			continue
		print("explore autouse: %s (%s)" % [rec["kind"], rec["action"]])
		_use(rec)
		for i in 40:
			if not is_inside_tree():
				return
			await get_tree().create_timer(0.15).timeout
			if not is_inside_tree():
				return
			if mode != Mode.CARD:
				break
			if content.card.visible:
				if content.card.is_typing():
					content.card.finish_typing()
				for b in content.card.find_children("*", "Button", true, false):
					if b.visible and not b.disabled:
						print("explore autouse:   card '%s' -> %s" % [content.card.get_node_or_null("%Title").text if content.card.get_node_or_null("%Title") else "", b.text])
						b.pressed.emit()
						break
	print("explore autouse: done at location %d" % loc.id)
	_autowalk()


## M: the island overview (14.2). The location resumes as it was on return (no tick).
func open_overview() -> void:
	mode = Mode.TRANSITION
	store_positions()
	await hud.fade(1.0, Tune.EXPLORE_FADE)
	RunState.set_meta(&"overview", true)
	RunFlow.go("overview")


# --- E7: rivals and bands in the location ---------------------------------------------------------------------------------

## A rival's party standing on the location's rival spots (not hostile: they only fight through a meet).
func _place_actors() -> void:
	var taken := {}
	for u in units:
		taken[u.cell] = true
	for e in enemies:
		taken[e.cell] = true
	var spots: Array[Vector2i] = []
	spots.append_array(scene.rival_spots)
	for gname: String in scene.spawns:
		spots.append_array(scene.spawns[gname])
	for a in RunState.board.actors_at(loc.id):
		if a.kind != &"rival":
			continue
		var figs: Array[Unit] = []
		for m in a.living():
			var cell := Stage3D.NO_CELL
			for s in spots:
				if not taken.has(s) and grid.is_walkable(s):
					cell = s
					break
			if cell == Stage3D.NO_CELL:
				break
			taken[cell] = true
			var f := Unit.new(m.unit_data, Unit.Side.ENEMY, cell)
			f.height = grid.height_at(cell)
			f.face_toward(units[trail.leader].cell)
			stage.add_unit(f)
			figs.append(f)
		actor_figs[a.id] = figs
	if not actor_figs.is_empty():
		print("explore: rivals here: %s" % str(actor_figs.keys()))


## On arrival / resume: a band here always attacks; a rival that walked up to you (or a hunter) opens the talk itself (13.3).
## Returns true when a card or fight took over.
func _actor_arrival() -> bool:
	for a in RunState.board.actors_at(loc.id):
		if a.kind == &"monster":
			_actor_meet(a, false)
			return true
	for a in RunState.board.actors_at(loc.id):
		if a.kind == &"rival" and (a.meet_player or _is_hunter(a)):
			_talked[a.id] = true
			_actor_meet(a, false)
			return true
	return false


static func _is_hunter(a) -> bool:
	return a.personality != null and String(a.personality.resource_path).ends_with("hunter.tres")


## A member next to a rival figure starts the talk (once per visit).
func _check_rival_contact() -> void:
	for id: int in actor_figs:
		if _talked.has(id):
			continue
		for f: Unit in actor_figs[id]:
			for u in units:
				if Grid.distance(u.cell, f.cell) <= 1:
					_talked[id] = true
					_actor_meet(RunState.board.actor(id), true)
					return


## The board meet on the card (turn_director._meet): a band fights; a rival fights or deals. A fight comes back through
## content.leave_map -> start_actor_fight().
func _actor_meet(a, mover: bool) -> void:
	mode = Mode.CARD
	orders.clear()
	hud.show_explore(false)
	await content.director._meet(a, mover)
	content.card.hide()
	a.meet_player = false
	if mode != Mode.CARD:
		return   # the fight started (DEPLOY)
	hud.show_explore(true)
	mode = Mode.EXPLORE
	sync_hp()
	refresh_highlights()


## The meet ended in a fight (RunState.encounter_node / board.away_actor set by turn_director._fight_actor): the actor's party
## (a rival's living members, or a band from the wander roster) spawns on its figures / spots, then deploy and fight here.
func start_actor_fight() -> void:
	var board = RunState.board
	var a = board.actor(board.away_actor)
	var n = RunState.encounter_node
	var enc: Dictionary = EncounterBuilder.build(n, RunState.rng)
	var base = load("res://data/biomes/%s.tres" % loc.biome)
	var biome = EncounterBuilder.scaled_biome(base, enc["enemy_scale"])
	var cells: Array[Vector2i] = []
	for f: Unit in actor_figs.get(a.id, []):
		cells.append(f.cell)
		stage.hide_unit(f)
	actor_figs.erase(a.id)
	cells.append_array(scene.rival_spots)
	var groups: Array = scene.spawns.keys()
	groups.sort()
	for gname: String in groups:
		cells.append_array(scene.spawns[gname])
	var taken := {}
	for u in units:
		taken[u.cell] = true
	for e in enemies:
		if e.is_alive():
			taken[e.cell] = true
	var free: Array[Vector2i] = []
	for c in cells:
		if not taken.has(c) and not free.has(c) and grid.is_walkable(c):
			free.append(c)
	var count: int = biome.enemy_roster.size() if a.kind == &"rival" else RunState.rng.randi_range(biome.enemy_count_min, maxi(biome.enemy_count_min, biome.enemy_count_max))
	count = mini(count, mini(free.size(), biome.enemy_roster.size()))
	for i in count:
		var e := Unit.new(biome.enemy_roster[i], Unit.Side.ENEMY, free[i])
		EncounterBuilder.scale_enemy(e, enc["enemy_scale"])
		e.height = grid.height_at(free[i])
		e.face_toward(units[trail.leader].cell)
		enemies.append(e)
		stage.add_unit(e)
	fight = {"source": &"actor", "depth": loc.depth, "node_id": -1, "enc_node": n, "space": loc.id, "lair": false, "actor": a.id}
	hud.show_explore(true)
	hud.say("%s attacks!" % ("The band" if a.kind == &"monster" else a.name))
	_start_combat(&"spotted")
	if OS.get_environment("EXPLORE_AUTOFIGHT") != "":
		_autofight_after_deploy()


# --- Flask and level-ups --------------------------------------------------------------------------------------------------

## H: drink a flask charge (the board's flask card: who drinks; a rest at a campfire refills every flask).
func _flask() -> void:
	var hurt: Array = content.director._flask_targets()
	if hurt.is_empty():
		hud.say("Nobody needs a flask (or no charges left).")
		return
	set_card_mode(true)
	await content.director._drink_flask(hurt)
	content.card.hide()
	sync_hp()
	set_card_mode(false)


## Level-up cards (rival spec 8.2, the board's): shown by itself after a fight raised a level (once per new level); L opens them
## any time for banked points.
func _level_up(asked: bool) -> void:
	var levels := 0
	var points := 0
	for m in RunState.party:
		levels += int(m.level)
		points += int(m.discipline_points) + int(m.stat_points) + (1 if Classes.can_promote(m) else 0)
	var seen := int(RunState.get_meta(&"levels_seen", levels if not asked else 0))
	if not RunState.has_meta(&"levels_seen"):
		RunState.set_meta(&"levels_seen", levels)
		seen = levels
	if points == 0:
		if asked:
			hud.say("No points to spend.")
		return
	if not asked and levels <= seen:
		return
	RunState.set_meta(&"levels_seen", levels)
	set_card_mode(true)
	await content.director._level_up_cards()
	content.card.hide()
	set_card_mode(false)
	_refresh_hud()



## Build the island once per session (owner): when the overworld cache has no island for this seed, open the map scene in prebuild
## mode (its loading screen, threaded) and come back. The exploration world comes from that same build (or the seed's world cache),
## and M reuses the island. Headless runs (tests) skip it and use explore_pipeline.gd unless EXPLORE_PREBUILD=1.
func _needs_prebuild() -> bool:
	var headless := DisplayServer.get_name() == "headless"
	if headless and OS.get_environment("EXPLORE_PREBUILD") == "":
		return false
	if OS.get_environment("EXPLORE_SHOT") != "":
		return false
	var c = OverworldCacheScript.get_seed(RunState.seed)
	if c is Dictionary and is_instance_valid(c["terrain"]) and c["map"] == RunState.map and RunState.map != null:
		return false
	if RunState.map == null or RunState.explore_world == null:
		var rng := RandomNumberGenerator.new()
		rng.seed = RunState.seed
		RunState.map = BoardGenScript.generate(rng)
		var cached = WorldScript.load_cache(RunState.seed)
		if cached != null and cached.restore_spaces(RunState.map):
			RunState.explore_world = cached
		else:
			RunState.explore_world = null
	RunState.set_meta(&"overview", true)
	RunState.set_meta(&"prebuild", true)
	RunFlow.go("overview")
	return true


## First visit of a run to an important room: the camera sweeps the scene, then settles on the party. Any input skips it (rules 12).
func _opening_shot() -> void:
	if loc.kind != &"room" or not Tune.OPENING_SHOT_ROOMS.has(String(loc.room_type)) or int(RunState.explore.visits.get(loc.id, 0)) != 1:
		return
	# Debug: EXPLORE_SWEEP=1 plays it before an EXPLORE_SHOT.
	if DisplayServer.get_name() == "headless" or (OS.get_environment("EXPLORE_SHOT") != "" and OS.get_environment("EXPLORE_SWEEP") == ""):
		return
	var yaw: float = stage.yaw_degrees
	var home: Vector3 = stage.cell_top(units[trail.leader].cell)
	stage.set_camera_home(stage.map_center(), true, 0.01)
	stage.yaw_degrees = yaw - Tune.OPENING_SHOT_TURN
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(stage, "yaw_degrees", yaw, Tune.OPENING_SHOT_TIME)
	while tween.is_running() and not Input.is_anything_pressed():
		await get_tree().process_frame
	tween.kill()
	stage.yaw_degrees = yaw
	stage.set_camera_home(home, true, 0.35)


## Debug: EXPLORE_SHOT=<png> frames the whole location, saves a screenshot and quits (with EXPLORE_START=<location>; needs a window).
func _shot(path: String) -> void:
	hud.show_explore(false)
	stage.set_camera_home(stage.map_center(), true, 0.01)
	for i in 30:
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png(path)
	print("explore: shot %s" % path)
	get_tree().quit()
