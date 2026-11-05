extends Node3D
## E3 exploration view (docs/exploration/exploration_mode.md 7-9): one scene for every location. Builds the location on the battle Stage3D
## and Grid, puts the party on its entry (or where it stood before a RunFlow screen), and drives EXPLORE mode: click-to-move,
## followers trailing the leader (party_trail.gd), split members (select 1-5 / Tab, click), regroup (G), walking off
## an exit strip -> one tick -> the neighbour location (RunFlow reloads this scene). The battle HUD stays on screen throughout:
## its bar holds exploration actions until a fight takes it over (docs/decisions/exploration/2026-11-02-seamless-explore-readable-props.md).
## E4: a room's camp stands on its markers; it spots a member (aggro radius + line of sight) -> DEPLOY (place the party on the blue
## tiles, Enter) -> COMBAT; clicking a camp enemy twice attacks first (surprise round, no deploy). The fight runs in the battle view
## (scenes/battle.tscn instanced with external = true) on this map; win -> the enemies are gone, spoils popup over the scene, EXP, room
## cleared; loss -> defeat; every living member on one exit (strip + entry cells) at the end of a player turn -> flee (1 tick, not in
## elite / lord / castle fights).
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const FoundText = preload("res://data/run/found_text.gd")
const Crystals = preload("res://scripts/progression/crystals.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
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
const Progression = preload("res://scripts/progression/progression.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Content = preload("res://scripts/explore/explore_content.gd")
const EncounterRoll = preload("res://scripts/explore/encounter_roll.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const Dress = preload("res://scripts/explore/location_dress.gd")
const ForegroundFade = preload("res://scripts/explore/foreground_fade.gd")
const OverworldCacheScript = preload("res://scripts/world/overworld_cache.gd")
const BoardGenScript = preload("res://scripts/board/board_generator.gd")
const WorldScript = preload("res://scripts/explore/explore_world.gd")
const EncounterTitle = preload("res://ui/explore/encounter_title.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const PlaytestLog = preload("res://scripts/run/playtest_log.gd")
const PauseMenu = preload("res://ui/shared/pause_menu.gd")
const REWARD_SCENE: PackedScene = preload("res://scenes/run/reward.tscn")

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

var mode := Mode.TRANSITION:
	set(value):
		mode = value
		_show_bar()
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
var _use_near := false               # the selected member stands next to something usable: the bar's Use slot lights up
var _bag_open := false
var _fight_ms := 0
var _fight_turns := 0


func _ready() -> void:
	_ensure_actions()
	battle_view.turn_bar.member_picked.connect(_select)
	battle_view.ground_line = hud.hint
	battle_view.hud.explore_action.connect(_on_bar_action)
	battle_view.hud.pause_requested.connect(_open_pause)
	battle_view.hud.inventory_requested.connect(func() -> void:
		if mode == Mode.EXPLORE:
			_open_bag())
	battle_view.hud.explore_item_used.connect(_use_item)
	battle_view.equipment_window.closed.connect(_on_bag_closed)
	battle_view.equipment_window.equipment_changed.connect(func(_u: Unit) -> void:
		if _bag_open:
			_sync_worn())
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
	if OS.get_environment("EXPLORE_TEST_BENCH") != "" and not RunState.has_meta(&"bench_test_done"):
		# Debug: one extra member waiting on the bench.
		RunState.set_meta(&"bench_test_done", true)
		var extra = RunState.PartyMember.new()
		extra.unit_data = load("res://data/units/acolyte.tres")
		extra.member_name = "Bench Test"
		extra.current_hp = extra.unit_data.max_hp
		extra.equipment = Equipment.new()
		extra.known_skills = []
		extra.benched = true
		RunState.party.append(extra)
		RunState.board.flask.append(1)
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
	content = Content.new()
	content.name = "Content"
	add_child(content)
	content.setup(self)
	# First, so a room won before the last reload counts as cleared before its camp is asked for.
	var away_notes: Array[String] = content.finish_away()
	camp = Combat.camp_of(loc, RunState.map, RunState.board, rng)
	scene = Loader.load_location(loc, RunState.party.size(), rng, camp.get("biome"))
	if not scene.valid:
		hud.busy("Location %d failed to load: %s" % [loc.id, scene.why])
		push_error("explore: " + scene.why)
		return
	Sound.set_music(&"explore")
	Sound.set_ambience(loc.biome)
	found_line = FoundText.line_for(RunState.seed, loc.id)
	if int(RunState.explore.visits.get(loc.id, 0)) == 1:
		var lesson := FoundText.lesson_for(RunState.explore.visited.size())
		if lesson != "":
			found_line = lesson
	var fresh: bool = RunState.explore.member_cells.size() != RunState.party.size() and RunState.explore.came_from >= 0
	_build_location()
	stage.use_kept_view()
	battle_view.prepare_external()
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
	for note in away_notes:
		print("explore: " + note)
		hud.say(note, 4.0)
	hud.say((scene.title if scene.title != "" else _place_name(loc)) + ("
" + found_line if found_line != "" else ""), 5.0 if found_line != "" else 3.0)
	if RunState.has_meta(&"wipe_note"):
		hud.say(String(RunState.get_meta(&"wipe_note")), 6.0)
		RunState.remove_meta(&"wipe_note")
	_refresh_hud()
	var fade := ForegroundFade.new()
	fade.name = "ForegroundFade"
	stage.add_child(fade)
	fade.setup(stage, grid)
	paint.dither_props(stage, grid, Vector2i(scene.map.width, scene.map.height))
	refresh_highlights()
	PlaytestLog.event("location %d, %s, tick %d" % [loc.id, scene.title if scene.title != "" else _place_name(loc), RunState.board.round])
	print("explore: location %d (%s) %s in %d ms, tick %d" % [loc.id, loc.scene_path.get_file(), _fit_text(), Time.get_ticks_msec() - t0, RunState.board.round])
	await hud.fade(0.0, Tune.EXPLORE_FADE)
	mode = Mode.EXPLORE
	if OS.get_environment("EXPLORE_SHOT") != "":
		_shot(OS.get_environment("EXPLORE_SHOT"))
		return
	if OS.get_environment("EXPLORE_SHOT_BAG") != "":
		# Debug: the equipment window while exploring, saved, then quit.
		_open_bag()
		await get_tree().create_timer(0.3).timeout
		_save_shot(OS.get_environment("EXPLORE_SHOT_BAG"))
		get_tree().quit()
		return
	if OS.get_environment("EXPLORE_SHOT_PAUSE") != "":
		# Debug: the pause menu, saved, then quit.
		_open_pause()
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		_save_shot(OS.get_environment("EXPLORE_SHOT_PAUSE"))
		get_tree().quit()
		return
	if OS.get_environment("EXPLORE_SHOT_CARD") != "":
		# Debug: the skill card a new run opens on, saved, then quit.
		_level_up(true)
		await get_tree().create_timer(0.5).timeout
		content.card.finish_typing()
		await get_tree().create_timer(0.3).timeout
		_save_shot(OS.get_environment("EXPLORE_SHOT_CARD"))
		get_tree().quit()
		return
	RunSave.save()   # D22: the location as it stands (a fight starting below is not saved mid-way)
	if OS.get_environment("EXPLORE_M0_TEST") != "":
		await _m0_test()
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


func _place_party(snap := true) -> void:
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
		if member.current_hp <= 0 or member.benched:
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
	stage.set_camera_home(stage.cell_top(lead.cell), true, 0.01 if snap else Tune.EXPLORE_FADE)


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
		&"explore_regroup": [KEY_G], &"explore_next": [KEY_TAB], &"explore_overview": [KEY_M], &"explore_interact": [KEY_F],
		&"explore_flask": [KEY_H], &"explore_levelup": [KEY_L], &"explore_bag": [KEY_I],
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
	if event.is_action_pressed("ui_cancel") and mode in [Mode.EXPLORE, Mode.DEPLOY, Mode.COMBAT]:
		_open_pause()   # the battle view had first refusal: an aim to back out of, a walk to take back
		return
	if mode == Mode.DEPLOY:
		if event is InputEventMouseMotion:
			_hover_moved()
		_deploy_input(event)
		return
	if mode != Mode.EXPLORE:
		return
	if event is InputEventKey and event.keycode == BattleView.DANGER_KEY and not event.echo:
		danger_held = event.pressed
		refresh_highlights()
		return
	if event is InputEventMouseMotion:
		_hover_moved()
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
	for i in 5:
		if event.is_action_pressed(StringName("explore_select_%d" % (i + 1))):
			_select(i)
			return
	if event.is_action_pressed(&"explore_next"):
		_select((selected + 1) % units.size())
	elif event.is_action_pressed(&"explore_regroup"):
		_regroup()
	elif event.is_action_pressed(&"explore_bag"):
		_open_bag()
	elif event.is_action_pressed(&"explore_overview"):
		open_overview()
	elif event.is_action_pressed(&"explore_flask"):
		_flask()
	elif event.is_action_pressed(&"explore_levelup"):
		_level_up(true)
	elif event.is_action_pressed(&"explore_interact"):
		_use_near_member()


func _use_near_member() -> void:
	var rec: Dictionary = content.prop_near(units[selected].cell)
	if rec.is_empty():
		hud.say("Nothing to use here.")
	else:
		_use(rec)


func _regroup() -> void:
	trail.regroup()
	for i in orders.keys():
		if i != trail.leader:
			orders.erase(i)
	hud.say("Regroup.")
	_refresh_hud()


## The cell under the mouse changed: the path preview, what it is (a hover line), and whose panel to show.
func _hover_moved() -> void:
	var c := _mouse_cell()
	if c == hover:
		return
	hover = c
	refresh_highlights()
	hud.hint(_hover_line(c))
	stage.set_hover_cell(c)
	_show_walk_arrow()
	var who: Unit = _enemy_at(c)
	if who == null:
		for u in units:
			if u.cell == c:
				who = u
	battle_view.hud.set_hover_unit(who)


## Exploring, with no one already walking: an arrow from the selected unit to the tile under the mouse.
func _show_walk_arrow() -> void:
	var path: Array = []
	if mode == Mode.EXPLORE and hover != Stage3D.NO_CELL and selected >= 0 and selected < units.size() and orders.is_empty() and not locked.has(hover):
		var walk := _path(selected, hover)
		if not walk.is_empty():
			path.append(units[selected].cell)
			path.append_array(walk)
	stage.set_move_arrow(path)


## One line on what the cell under the mouse is and does (docs/ui/ui_game_readability.md).
func _hover_line(cell: Vector2i) -> String:
	if cell == Stage3D.NO_CELL or content == null:
		return ""
	if exit_to.has(cell):
		if locked.has(cell):
			return content.reason(locked[cell])
		var to: int = exit_to[cell]
		return "Exit: %s. Walk here to leave." % (_place_name(world.location(to)) if RunState.explore.visited.has(to) else "somewhere new")
	var rec: Dictionary = content.prop_at(cell)
	return content.line_for(rec) if not rec.is_empty() else content.scenery_line(cell)


func _mouse_cell() -> Vector2i:
	var pos := get_viewport().get_mouse_position()
	return Stage3D.pick_cell(stage.camera.project_ray_origin(pos), stage.camera.project_ray_normal(pos), grid)


func _select(i: int) -> void:
	if i < 0 or i >= units.size():
		return
	selected = i
	_refresh_hud()
	refresh_highlights()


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
	stage.set_move_arrow([])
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
		var near: bool = not content.prop_near(units[selected].cell).is_empty()
		if near != _use_near:
			_show_bar()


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
	_go_to_room(to)


## On to the next room: the map shows the walk, moves the run and loads the room (run_map_view._walk_to_next_room). Without a built map, straight there.
func _go_to_room(to: int) -> void:
	if _island_kept():
		RunState.set_meta(&"overview", true)
		RunState.set_meta(&"travel_to", to)
		RunFlow.go("overview")
		return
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
	var bench: int = RunState.bench_party().size()
	var here: String = scene.title if scene != null and scene.title != "" else _place_name(loc)   # the room type behind _place_name is ours, not the player's
	hud.refresh("%s\nGOLD %d   FLASK %d   STEP %d%s" % [here.to_upper(), RunState.gold, flask, board.round, "\nBENCH: %d BY THE FIRE" % bench if bench > 0 else ""])
	if battle_view.battle == null:
		battle_view.turn_bar.show_party(units, selected)
	_show_bar()


# --- The bar while exploring ------------------------------------------------------------------------------------------------

## The battle HUD's bar with exploration actions on it. Locked in every mode but EXPLORE; a fight swaps it for abilities.
func _show_bar() -> void:
	if not is_node_ready() or units.is_empty() or mode == Mode.COMBAT or battle_view.battle != null:
		return
	battle_view.hud.show_exploring(units[clampi(selected, 0, units.size() - 1)], _bar_state(), mode == Mode.EXPLORE)


## What the big button and the small ones can do right now, for Hotbar.set_exploring. Everything keeps its place; what can't be done goes grey and says why.
func _bar_state() -> Dictionary:
	var near: Dictionary = content.prop_near(units[clampi(selected, 0, units.size() - 1)].cell) if content != null and not units.is_empty() else {}
	_use_near = not near.is_empty()
	var points := _points()
	var can_drink: bool = content != null and not content.director._flask_targets().is_empty()
	return {
		"use": {"enabled": _use_near, "tip": "Use (F): %s" % content.line_for(near) if _use_near else "Stand next to something with a marker, or click it to walk there."},
		"map": {"enabled": true, "tip": "The island: roads walked, places seen (M)."},
		"level": {"enabled": points > 0, "text": "LVL%d" % points if points > 0 else "LVL", "tip": "Level up (L): %d to spend." % points if points > 0 else "Nothing to spend."},
		"flask": {"enabled": can_drink, "tip": "Drink a flask (H): heals one member." if can_drink else "Nobody hurt, or no charges left."},
		"group": {"enabled": true, "tip": "Split members walk back to the leader (G)."},
	}


## Everything the level-up cards could spend right now. A skill pick counts only while something can be picked.
func _points() -> int:
	var points := 0
	for m in RunState.party:
		points += int(m.discipline_points) + int(m.stat_points) + (1 if Classes.can_promote(m) else 0)
		if int(m.skill_picks) > 0 and not PartyUnit.skill_offer(m, RandomNumberGenerator.new(), 1).is_empty():
			points += int(m.skill_picks)
	return points


func _on_bar_action(key: String) -> void:
	if mode != Mode.EXPLORE:
		return
	match key:
		"use": _use_near_member()
		"flask": _flask()
		"map": open_overview()
		"group": _regroup()
		"level": _level_up(true)


func _open_pause() -> void:
	if get_tree().paused:
		return
	var menu := PauseMenu.new()
	menu.quit_to_title.connect(func() -> void:
		if mode == Mode.EXPLORE:   # a fight isn't saved mid-way (D22): Continue goes back to the location's entry save
			store_positions()
			RunSave.save()
		RunFlow.go("title"))
	add_child(menu)


## I / Bag: the fight's equipment window on the live Units. Exploration waits meanwhile.
func _open_bag() -> void:
	if mode != Mode.EXPLORE or units.is_empty():
		return
	mode = Mode.CARD
	orders.clear()
	_bag_open = true
	hud.show_explore(false)
	hud.hint("")
	hud.say("", 0.01)
	battle_view.equipment_window.set_party(units)
	battle_view.equipment_window.open(units[selected], RunState.bag, true, false)


func _on_bag_closed() -> void:
	if not _bag_open:
		return
	_bag_open = false
	_sync_worn()
	hud.show_explore(true)
	mode = Mode.EXPLORE
	_refresh_hud()


## A healing consumable clicked on the bar: free while exploring. Its HP and the smaller stack go back to the party at once.
func _use_item(slot: int) -> void:
	if mode != Mode.EXPLORE or units.is_empty():
		return
	var u := units[clampi(selected, 0, units.size() - 1)]
	if not ItemEffects.use_exploring(u, slot):
		hud.say("%s doesn't need that." % u.unit_name)
		return
	var index: int = member_index[units.find(u)]
	if index >= 0:
		RunState.party[index].current_hp = u.hp
	_sync_worn()
	_refresh_hud()


## What the Units wear goes back into RunState.party (saves and the next location read it there).
func _sync_worn() -> void:
	for i in units.size():
		if member_index[i] >= 0:
			var member = RunState.party[member_index[i]]
			member.equipment = Classes.rebuild_worn(member, units[i])
			PartyUnit.remember(member, units[i])


## Fresh Units where the party stands: a fight's turn state and statuses gone, level-ups and revived members in. Nothing visible moves.
func _rebuild_party() -> void:
	var was_selected := selected
	store_positions()
	battle_view.hud.set_hover_unit(null)
	for u in units:
		stage.remove_unit(u)
	units.clear()
	member_index.clear()
	_place_party(false)
	selected = clampi(was_selected, 0, maxi(units.size() - 1, 0))
	_refresh_hud()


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
	mode = Mode.TRANSITION
	hud.hint("")
	await _title_card(trigger)
	if not is_inside_tree() or mode != Mode.TRANSITION:
		return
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


## The card that names the encounter before anything else happens. Skipped by a click, and in the debug runs.
func _title_card(trigger: StringName) -> void:
	var shot := OS.get_environment("EXPLORE_SHOT_TITLE")
	if (OS.get_environment("EXPLORE_AUTOFIGHT") != "" and shot == "") or DisplayServer.get_name() == "headless":
		return
	var source: StringName = fight.get("source", &"battle")
	var tag: String = {&"elite": "ELITE", &"miniboss": "LORD OF THIS PLACE", &"boss": "THE LAST FIGHT", &"actor": "THEY FOUND YOU"}.get(source, "ENCOUNTER")
	if trigger == &"ambush":
		tag = "AMBUSH"
	var title: String = scene.title if scene.title != "" else _place_name(loc)
	if fight.has("actor"):
		var a = RunState.board.actor(int(fight["actor"]))
		title = a.name if a != null and a.kind == &"rival" else "A Wandering Band"
	var counts := {}
	for e in enemies:
		if e.is_alive():
			counts[e.data.display_name] = int(counts.get(e.data.display_name, 0)) + 1
	var who := PackedStringArray()
	for n: String in counts:
		who.append("%d %s" % [counts[n], n])
	var how: String = {&"surprise": "You strike first.", &"ambush": "They strike first."}.get(trigger, "They saw you.")
	Sound.set_music(&"combat")
	var card := EncounterTitle.new()
	$UI.add_child(card)
	if shot != "":
		get_tree().create_timer(0.8).timeout.connect(_save_shot.bind(shot))
	await card.play(tag, title, "%s   %s" % [", ".join(who), how])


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
	stage.set_move_arrow([])
	deploy.clear()
	hud.say("", 0.01)
	hud.hint("")
	hud.show_explore(false)
	content.set_markers(false)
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
	_fight_ms = Time.get_ticks_msec()
	_fight_turns = 1   # the first turn starts inside begin_external, before it can be counted
	PlaytestLog.event("fight starts: %s, %d enemies" % [String(fight.get("source", &"?")), enemies.size()])
	battle_view.begin_external(grid, all, RunState.rng, surprise)
	battle_view.battle.turn_started.connect(func(_u: Unit) -> void: _fight_turns += 1)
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
	content.clear_fight_marker()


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
	_go_to_room(to)


func _on_fight_ended(won: bool) -> void:
	if mode != Mode.COMBAT:
		return
	Sound.set_music(&"explore")
	mode = Mode.TRANSITION
	var wipe: bool = not won and not RunState.bench_party().is_empty()
	_write_back(won, wipe)
	PlaytestLog.event("fight %s: %d s, %d unit turns, party HP %s" % ["won" if won else "LOST", (Time.get_ticks_msec() - _fight_ms) / 1000, _fight_turns, _party_hp_text()])
	if wipe:
		_bench_takes_over()
		return
	if not won:
		print("explore: party lost at location %d" % loc.id)
		RunFlow.go("defeat")
		return
	PlaytestLog.fights_won += 1
	var source: StringName = fight["source"]
	var board = RunState.board
	var away: bool = int(fight["node_id"]) >= 0 or fight.has("actor")
	if away:
		# Finished after the spoils by turn_director._return_from_away (content.finish_away): EXP, cleared, Sigil, key, quests, rival loot.
		board.phase = &"away"
		board.away_node = int(fight["node_id"])
		board.away_space = -1
		if not fight.has("actor"):
			board.away_actor = -1
		if int(fight["node_id"]) >= 0:
			RunState.current_node = int(fight["node_id"])
			RunState.encounter_node = null
		else:
			RunState.current_node = null
	else:
		RunState.explore.safe_until[loc.id] = board.round + Tune.SAFE_TICKS
		if fight["lair"]:
			board.consumed_spaces[loc.id] = true
		RunState.current_node = null
		RunState.encounter_node = fight["enc_node"]
		var amount := Progression.exp_for(source, int(fight["depth"]))
		for up in Progression.grant(RunState.party, amount, RunState.rng):
			print("explore: %s reached level %d" % [Classes.name_of(up["member"]), int(up["to"])])
		print("explore: +%d EXP each" % amount)
	print("explore: won at location %d (%s)" % [loc.id, source])
	if source == &"boss":
		PlaytestLog.event("run won: %d fights, %d lost" % [PlaytestLog.fights_won, PlaytestLog.units_lost])
		store_positions()
		RunFlow.go("victory")
		return
	# The scene carries on: the enemies leave the map, the party stands where it stood, the spoils come up over all of it.
	_clear_fight()
	await _show_spoils()
	var notes: Array[String] = []
	if away:
		notes = content.finish_away()
	RunState.encounter_node = null
	await _level_up(false)
	_rebuild_party()
	store_positions()
	RunSave.save()
	hud.show_explore(true)
	content.set_markers(true)
	for note in notes:
		print("explore: " + note)
		hud.say(note, 4.0)
	mode = Mode.EXPLORE
	refresh_highlights()
	print("explore: fight over in place, %d enemies on the map, mode %s" % [enemies.size(), Mode.keys()[mode]])
	if OS.get_environment("EXPLORE_M0_TEST") != "" and not RunState.has_meta(&"second_fight_done"):
		# Debug: a second fight in this same scene, on the same HUD.
		RunState.set_meta(&"second_fight_done", true)
		RunState.explore.safe_until.erase(loc.id)
		if _roll_encounter():
			return
	_autowalk()


## The whole field fell with someone on the bench: the fallen and their gear are gone, and the bench walks on from its campfire. One tick.
func _bench_takes_over() -> void:
	var board = RunState.board
	if fight.has("actor"):
		board.phase = &"end"
		board.away_actor = -1
		RunState.encounter_node = null
	var names := PackedStringArray()
	for m in RunState.party:
		m.benched = false
		names.append(Classes.name_of(m))
	var camp: int = RunState.explore.bench_camp if RunState.explore.bench_camp >= 0 else world.hub
	RunState.explore.bench_camp = camp
	RunState.set_meta(&"wipe_note", "None came back. %s walk on from the fire." % " and ".join(names))
	PlaytestLog.event("WIPE: the bench takes over at location %d: %s" % [camp, ", ".join(names)])
	print("explore: wipe at location %d, %d left, back to location %d" % [loc.id, RunState.party.size(), camp])
	hud.show_explore(false)
	await hud.fade(1.0, Tune.EXPLORE_FADE)
	board.round += 1
	board.space = camp
	RunState.explore.enter(camp, -1)
	Session.world_tick()
	RunFlow.go("explore")


func _party_hp_text() -> String:
	var parts := PackedStringArray()
	for m in RunState.party:
		parts.append("%s %d" % [m.member_name, m.current_hp])
	return ", ".join(parts)


func _clear_fight() -> void:
	for e in enemies:
		stage.remove_unit(e)
	enemies.clear()
	camp = {}
	fight = {}
	flee_warned = false
	_attack_pick = null
	battle_view.end_external()
	_rebuild_party()


## The spoils window over the scene, on the live Units so gear changed there is simply worn.
func _show_spoils() -> void:
	var live: Array[Unit] = []
	for i in RunState.party.size():
		var k := member_index.find(i)
		if k >= 0:
			live.append(units[k])
	var pop = REWARD_SCENE.instantiate()
	pop.live_units = live
	$UI.add_child(pop)
	if OS.get_environment("EXPLORE_AUTOFIGHT") != "":
		if OS.get_environment("EXPLORE_SHOT_SPOILS") != "":
			await get_tree().create_timer(1.0).timeout
			_save_shot(OS.get_environment("EXPLORE_SHOT_SPOILS"))
		pop.close_popup.call_deferred()   # debug: nobody is there to click Continue
	await pop.closed
	_sync_worn()


## HP and worn gear back into RunState.party (as battle_view._leave_battle). A won fight revives the fallen at REVIVE_HP.
func _write_back(won: bool, wipe := false) -> void:
	var lost: Array[int] = []
	for i in units.size():
		var u := units[i]
		if member_index[i] < 0:
			continue
		var member = RunState.party[member_index[i]]
		member.current_hp = maxi(u.hp, RunTuning.REVIVE_HP if u.is_down() and won else 0)
		member.equipment = Classes.rebuild_worn(member, u)
		PartyUnit.remember(member, u)
		if u.is_crystal or (u.is_down() and not won):   # counted out, or left behind by fleeing
			var gear: Array = []
			for slot in Equipment.ALL_SLOTS:
				var item = member.equipment.get_item(slot)
				if item != null and item.item_type != Item.ItemType.CONSUMABLE:
					gear.append(item)
			if not wipe or u.is_crystal:   # a wipe takes its fallen and their gear; a crystal from earlier in the fight still stands
				Crystals.drop(RunState.board, loc.id, Classes.name_of(member), u.cell, gear)
			print("explore: %s is lost to a crystal at location %d" % [Classes.name_of(member), loc.id])
			PlaytestLog.units_lost += 1
			PlaytestLog.event("%s lost" % Classes.name_of(member))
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
		await _start_combat(&"surprise")
	else:
		await _start_combat(&"spotted")
		await get_tree().create_timer(0.5).timeout
		_begin_fight(-1)
	await get_tree().create_timer(2.0).timeout
	if OS.get_environment("EXPLORE_SHOT_FIGHT") != "":
		_save_shot(OS.get_environment("EXPLORE_SHOT_FIGHT"))
	if OS.get_environment("EXPLORE_M7_TEST") != "":
		# Debug: the party passes for a while so enemies attack, and a kill plays out: every body motion runs.
		var left := 14.0
		var shot := OS.get_environment("EXPLORE_M7_SHOTS")
		var n := 0
		while left > 0.0 and battle_view.battle != null and battle_view.battle.state != Battle.State.ENDED:
			var b = battle_view.battle
			if b.current != null and b.current.side == Unit.Side.PLAYER and b.state == Battle.State.WAIT_INPUT and not b.presenting:
				b.end_turn()
			await get_tree().create_timer(0.2).timeout
			left -= 0.2
			if shot != "" and (b.presenting or battle_view.hud.showing_attack_preview()) and n < 8:
				n += 1
				_save_shot("%s_%d.png" % [shot, n])
		if battle_view.battle != null and not enemies.is_empty():
			await battle_view.director._death(enemies[0], Vector3.RIGHT)
			print("explore: m7 death played, %d enemy sprites scale y %.2f" % [enemies.size(), stage.sprite_of(enemies[0]).scale.y])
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


## Debug: EXPLORE_M0_TEST=1 (docs/direction/polish_roadmap.md M0): empties the first member's memory once and reports it at every location, so a
## build that didn't last shows at once; opens and closes the bag on the live Units.
func _m0_test() -> void:
	await _level_up(false)
	var m = RunState.party[0]
	if not RunState.has_meta(&"m0_set") and OS.get_environment("EXPLORE_CONTINUE") == "":   # a loaded run must show what was saved
		RunState.set_meta(&"m0_set", true)
		var u := units[0]
		for a in u.memorized_skills():
			u.unmemorize(a)
		_sync_worn()
	print("explore: m0 %s known=%s memory=%s usable=%d picks=%d" % [Classes.name_of(m), str(m.known_skills), str(m.memory), units[0].memorized_skills().size(), m.skill_picks])
	_open_bag()
	var opened: bool = battle_view.equipment_window.visible
	battle_view.equipment_window.close()
	print("explore: m0 bag opened=%s, then mode %s" % [str(opened), Mode.keys()[mode]])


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
	# A band that caught the party in a camp fights beside the camp: winning clears the room too, or its camp would stand again.
	fight = {"source": &"actor", "depth": loc.depth, "node_id": loc.room_node if not camp.is_empty() else -1, "enc_node": n, "space": loc.id, "lair": false, "actor": a.id}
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
	for m in RunState.party:
		levels += int(m.level)
	var points := _points()
	var seen := int(RunState.get_meta(&"levels_seen", levels if not asked else 0))
	var first_look := not RunState.has_meta(&"levels_seen")   # a new run opens on its first skill picks
	if first_look:
		RunState.set_meta(&"levels_seen", levels)
		seen = levels
	if points == 0:
		if asked:
			hud.say("No points to spend.")
		return
	if not asked and levels <= seen and not first_look:
		return
	if not asked and DisplayServer.get_name() == "headless" and OS.get_environment("EXPLORE_AUTOCARD") == "":
		return   # debug runs with nobody to click
	RunState.set_meta(&"levels_seen", levels)
	set_card_mode(true)
	await content.director._level_up_cards()
	content.card.hide()
	set_card_mode(false)
	_rebuild_party()   # the Units take on the new levels now, not at the next location



## The map of this run is already built, so opening it costs no 25 s build.
func _island_kept() -> bool:
	var c = OverworldCacheScript.get_seed(RunState.seed)
	return c is Dictionary and is_instance_valid(c["terrain"]) and c["map"] == RunState.map and RunState.map != null


## Build the island once per session (owner): when the overworld cache has no island for this seed, open the map scene in prebuild
## mode (its loading screen, threaded) and come back. The exploration world comes from that same build (or the seed's world cache),
## and M reuses the island. Headless runs (tests) skip it and use explore_pipeline.gd unless EXPLORE_PREBUILD=1.
func _needs_prebuild() -> bool:
	var headless := DisplayServer.get_name() == "headless"
	if headless and OS.get_environment("EXPLORE_PREBUILD") == "":
		return false
	if OS.get_environment("EXPLORE_SHOT") != "":
		return false
	if _island_kept():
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


func _save_shot(path: String) -> void:
	get_viewport().get_texture().get_image().save_png(path)
	print("explore: shot %s" % path)


## Debug: EXPLORE_SHOT=<png> frames the whole location, saves a screenshot and quits (with EXPLORE_START=<location>; needs a window).
func _shot(path: String) -> void:
	if OS.get_environment("EXPLORE_SHOT_HUD") == "":
		hud.show_explore(false)
	stage.set_camera_home(stage.map_center(), true, 0.01)
	for i in 30:
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	get_viewport().get_texture().get_image().save_png(path)
	print("explore: shot %s" % path)
	get_tree().quit()
