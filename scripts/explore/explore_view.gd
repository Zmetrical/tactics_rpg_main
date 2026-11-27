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
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const RoomLink = preload("res://scripts/explore/room_link.gd")
const PathView = preload("res://scripts/explore/path_view.gd")
const RoomView = preload("res://scripts/explore/room_view.gd")
const ScreenHost = preload("res://scripts/explore/screen_host.gd")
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
const RoadFold = preload("res://scripts/explore/road_fold.gd")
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
const BuildTune = preload("res://data/run/build_in_tuning.gd")
const BuildPlan = preload("res://scripts/run/build_plan.gd")
const UseMarker = preload("res://scripts/explore/use_marker.gd")

enum Mode { EXPLORE, CARD, DEPLOY, COMBAT, TRANSITION }

const HL_EXIT := Color(0.35, 0.9, 0.45, 0.35)
const HL_LOCKED := Color(1.0, 0.3, 0.2, 0.4)
const HL_PATH := Color(0.2, 0.5, 1.0, 0.65)   # walks, Dash and Jump: the light see-through blue (owner, 2026-11-27)
const HL_HOVER := Color(1.0, 1.0, 1.0, 0.35)
const HL_SELECTED := Color(1.0, 1.0, 0.3, 0.5)
const HL_AGGRO := Color(1.0, 0.25, 0.2, 0.18)
const HL_DEPLOY := Color(0.2, 0.5, 1.0, 0.85)
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

@onready var stage: Stage3D = $Battle/Stage
@onready var battle_view: BattleView = $Battle
@onready var hud: HudScript = $UI/ExploreHUD

signal built   # the location is up (or failed): RunFlow may rise it
## Preview (scenes/run/explore_preview.tscn): no 3D island first (M overview is off), and the run save is never written.
@export var preview := false
@export var preview_seed := 1
## Trailer capture (scripts/tools/capture_clip.gd): camps stand but never spot, no band, rival or road encounter starts on arrival,
## and no "[F] ..." prompt tag shows.
var capture_mode := false
var _built := false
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
var _skills_next := false   # SKL was pressed: the bag request that follows opens the skills panel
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
	hud.tab_log = battle_view.hud.log_box()   # overworld messages and hints in the hotbar's tab, the battle log's line
	battle_view.hud.skills_requested.connect(func() -> void: _skills_next = mode == Mode.EXPLORE)
	battle_view.member_panels = func(u, kind: StringName, battle, who) -> void: _screens.open_in_fight(u, kind, battle, who)
	battle_view.hud.pause_requested.connect(_open_pause)
	battle_view.hud.inventory_requested.connect(func() -> void:
		if mode == Mode.EXPLORE:
			_open_bag())
	battle_view.hud.explore_item_used.connect(_use_item)
	battle_view.hud.explore_move.connect(_aim_move)
	battle_view.hud.deploy_confirmed.connect(func() -> void:
		if mode == Mode.DEPLOY:
			_begin_fight(_deploy_surprise))
	battle_view.equipment_window.closed.connect(_on_bag_closed)
	battle_view.equipment_window.equipment_changed.connect(func(_u: Unit) -> void:
		if _bag_open:
			_sync_worn())
	_screens = ScreenHost.new()
	_screens.name = "ScreenHost"
	add_child(_screens)
	_screens.setup(self)
	_start_run()


## The scene preview's explore test is for looking round the map: no camp, rival, band or road encounter anywhere in it.
func _no_enemies() -> bool:
	return preview and RunState.has_meta(&"test_scene")


## The scene preview's explore test: go to a room of the world whose type the scene's file name starts with ("battle_1" ->
## a battle room), else a battle room, so its camp stands there.
func _enter_test_room() -> void:
	var kind := String(RunState.get_meta(&"test_scene")).get_file().get_slice("_", 0)
	var found = null
	for id in world.locations:
		var l = world.locations[id]
		if l.kind == &"room" and not l.exits.is_empty() and (String(l.room_type) == kind or (found == null and l.room_type == &"battle")):
			found = l
			if String(l.room_type) == kind:
				break
	if found == null:
		return
	RunState.set_meta(&"test_room", found.id)
	RunState.explore.enter(found.id, found.exits[0].to)
	RunState.board.space = found.id


## Puts the test scene on the room just entered: its exits take the scene's, the south one first (the way the party came).
func _use_test_scene() -> void:
	var path := String(RunState.get_meta(&"test_scene"))
	var root: Node = (load(path) as PackedScene).instantiate()
	var names: Array = root.get_node("Exits").get_children().map(func(n: Node) -> String: return String(n.name))
	loc.scene_path = path
	loc.region = StringName(String(root.get_meta("region", loc.region)).to_upper())
	# A village room swaps this same location's scene: keep the world's exits to give back, and a room indoors has none.
	if not RunState.has_meta(&"test_exits"):
		RunState.set_meta(&"test_exits", loc.exits.duplicate())
	loc.exits.assign(RunState.get_meta(&"test_exits"))
	root.free()
	names.sort_custom(func(a: String, b: String) -> bool: return a.begins_with("S") and not b.begins_with("S"))
	loc.mirror = false
	loc.rot = 0
	loc.exits.resize(0 if path.get_file().begins_with("interior_") else mini(loc.exits.size(), names.size()))
	for i in loc.exits.size():
		loc.exits[i].scene_exit = names[i]


## Run start (docs/decisions/2026-11-14-seamless-world.md): run state, the island (the one wait), then the first location.
## Later locations come in through _jump_to() without reloading this scene.
func _start_run() -> void:
	if preview:
		RunSave.disabled = true
		# An explore test (scene preview) plays with the saved run's party when there is one.
		if not RunState.active and not (RunState.has_meta(&"test_scene") and RunSave.load_run()):
			RunState.new_run(preview_seed)
	if not RunState.active:
		# Debug: EXPLORE_CONTINUE=1 loads the save (as the title's Continue does).
		if not (OS.get_environment("EXPLORE_CONTINUE") != "" and RunSave.load_run()):
			RunState.new_run(int(OS.get_environment("SEED")) if OS.get_environment("SEED").is_valid_int() else randi())
	if _needs_prebuild():
		_mark_built()
		return
	var ok: bool = await Session.ensure(get_tree(), func() -> void:
		_busy_line("Building the island for seed %d (first visit of this seed, about 25 s)..." % RunState.seed))
	if not ok:
		_busy_line("The world could not be built (see the log).")
		_mark_built()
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
	if preview and RunState.has_meta(&"test_scene"):
		_enter_test_room()
	var start := OS.get_environment("EXPLORE_START")
	if start.is_valid_int() and not RunState.has_meta(&"explore_start_done"):
		# Debug: EXPLORE_START=<location id> begins the run there (no tick).
		RunState.set_meta(&"explore_start_done", true)
		RunState.explore.enter(int(start), -1)
		RunState.board.space = int(start)
	if not _load_location():
		_mark_built()
		return
	if BuildTune.enabled():
		_mark_built()   # RunFlow rises the location from here (docs/decisions/2026-11-14-scene-build-in.md)
	else:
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
	_after_enter()


var _prepared := false
var _fresh := false   # this entry came through an exit with no stored positions (an encounter may be rolled)

## The location RunState.explore.location: built into the active room and entered (party, camp, content, actors, HUD).
## `prebuilt`: a room already built ahead while walking to it (its scene, grid, props and paint are reused).
## False (with a busy line) when it cannot be loaded.
func _load_location(prebuilt: RoomView = null, keep_party := false) -> bool:
	loc = world.location(RunState.explore.location)
	if loc == null:
		_busy_line("Unknown location %d." % RunState.explore.location)
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([RunState.seed, loc.id])
	var t0 := Time.get_ticks_msec()
	if OS.get_environment("EXPLORE_SCENE_FILE") != "":
		# Debug (screenshots): look at another scene of the same shape on this location.
		loc.scene_path = OS.get_environment("EXPLORE_SCENE_FILE")
		loc.region = StringName(OS.get_environment("EXPLORE_REGION"))
	if preview and loc.id == int(RunState.get_meta(&"test_room", -1)):
		_use_test_scene()
	content = Content.new()
	content.name = "Content"
	add_child(content)
	content.setup(self)
	# First, so a room won before the last reload counts as cleared before its camp is asked for.
	var away_notes: Array[String] = content.finish_away()
	camp = {} if _no_enemies() else Combat.camp_of(loc, RunState.map, RunState.board, rng)
	scene = prebuilt.scene if prebuilt != null else Loader.load_location(loc, RunState.party.size(), rng, camp.get("biome"))
	if loc.scene_path.get_file().begins_with("interior_"):
		scene.closed.clear()   # a room indoors has a doorway, not a wild lane to wall off
	if not scene.valid:
		_busy_line("Location %d failed to load: %s" % [loc.id, scene.why])
		push_error("explore: " + scene.why)
		return false
	Sound.set_music(&"explore")
	Sound.set_ambience(loc.biome)
	found_line = FoundText.line_for(RunState.seed, loc.id)
	if int(RunState.explore.visits.get(loc.id, 0)) == 1:
		var lesson := FoundText.lesson_for(RunState.explore.visited.size())
		if lesson != "":
			found_line = lesson
	_fresh = RunState.explore.member_cells.size() != RunState.party.size() and RunState.explore.came_from >= 0
	if prebuilt != null:
		_adopt_room(prebuilt)
	else:
		_build_location()
	stage.use_kept_view()
	if not _prepared:
		battle_view.prepare_external()   # wires the battle HUD once per scene, not per location
		_prepared = true
	var paint: GroundPaint = prebuilt.paint if prebuilt != null else null
	if paint == null:
		paint = GroundPaint.new()
		paint.name = "GroundPaint"
		stage.active_room.dressing_root.add_child(paint)
		var used_road := Dress.used_road(scene, loc.kind == &"room")
		paint.paint(stage, grid, loc.region, used_road, hash([RunState.seed, loc.id]), scene.mood, Vector2i(scene.map.width, scene.map.height))
		Dress.grow_over_lanes(stage, grid, scene, loc.region, used_road, exit_to, hash([RunState.seed, loc.id]))
	if not keep_party:
		_place_party()   # a party that walked in keeps its units, steps and facing (seamless world)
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
	stage.active_room.dressing_root.add_child(fade)
	if not loc.scene_path.get_file().begins_with("interior_"):   # a cut-away room hides nobody, and its floor must not fade
		fade.setup(stage, grid)
	if prebuilt == null:
		paint.dither_props(stage, grid, Vector2i(scene.map.width, scene.map.height))   # a room built ahead did this on the way
	_preload_neighbours()
	refresh_highlights()
	PlaytestLog.event("location %d, %s, tick %d" % [loc.id, scene.title if scene.title != "" else _place_name(loc), RunState.board.round])
	print("explore: location %d (%s) %s in %d ms, tick %d" % [loc.id, loc.scene_path.get_file(), _fit_text(), Time.get_ticks_msec() - t0, RunState.board.round])
	return true


## After entering a location (run start or a jump): save, level-ups, then whatever the arrival starts (race end, an actor,
## an encounter roll, debug autoplay).
func _after_enter() -> void:
	RunSave.save()   # D22: the location as it stands (a fight starting below is not saved mid-way)
	if OS.get_environment("EXPLORE_M0_TEST") != "":
		await _m0_test()
	var gx := OS.get_environment("EXPLORE_GRANT_EXP")
	if gx.is_valid_int() and not RunState.has_meta(&"grant_done"):
		# Debug: EXPLORE_GRANT_EXP=n gives every member n EXP (level-up cards) and wounds the first member, then hurts the first.
		RunState.set_meta(&"grant_done", true)
		var lv := 0
		for m in RunState.party:
			lv += int(m.level)
		RunState.set_meta(&"levels_seen", lv)
		print("explore: debug ups %s" % str(Progression.grant(RunState.party, int(gx)).size()))
		RunState.party[0].current_hp = 1
		sync_hp()
	await _level_up(false)
	if OS.get_environment("EXPLORE_OVERVIEW_TEST") != "" and RunState.board.round >= int(OS.get_environment("EXPLORE_OVERVIEW_TEST")):
		open_overview()
		return
	var ov := OS.get_environment("EXPLORE_OVERLAY_TEST")
	if ov != "":
		# Debug: EXPLORE_OVERLAY_TEST=shop|campfire|reward|victory|defeat opens that screen over the room, then leaves it and quits.
		while bool(RunFlow.get(&"_busy")):
			await get_tree().process_frame   # RunFlow's own rise of this scene first
		if ov == "jitter":   # debug: two frames, the camera rig a fraction of a low-res pixel apart
			stage.set_physics_process(false)
			await get_tree().create_timer(1.0).timeout
			var rig: Node3D = stage._rig
			var home: Vector3 = stage._rig_home
			stage.set_process(true)
			for i in 30:
				rig.position = home
				stage._rig_home = home
				await get_tree().process_frame
			_save_shot(OS.get_environment("JITTER_A"))
			var right: Vector3 = rig.global_transform.basis.x.normalized()
			var rows := float(get_viewport().get_texture().get_size().y)
			var cell := maxf(roundf(rows / Stage3D.PS1_HEIGHT), 1.0)
			var view_h: float = stage.camera.size if stage.camera.projection == Camera3D.PROJECTION_ORTHOGONAL \
					else 2.0 * stage.camera.position.z * tan(deg_to_rad(stage.camera.fov) * 0.5)
			var texel: float = view_h * cell / rows   # one low-res pixel at the focus
			var frac := float(OS.get_environment("JITTER_FRAC")) if OS.get_environment("JITTER_FRAC") != "" else 0.37
			for i in 10:
				rig.position = home + right * texel * frac
				stage._rig_home = rig.position
				await get_tree().process_frame
			_save_shot(OS.get_environment("JITTER_B"))
			get_tree().quit()
			return
		if ov == "tag":   # the interact tag, on the room's first usable prop
			for rec: Dictionary in content.props:
				if rec.has("node") and is_instance_valid(rec["node"]) and rec["action"] != &"climb":
					_screens.show_tag(rec["node"], "[F] " + content.line_for(rec).split(":")[0].split(".")[0].strip_edges())
					break
		elif ov == "bag":
			_open_bag()
		elif ov == "skills":   # the first member with skills to show
			var k := selected
			for i in units.size():
				if not units[i].learned_skills().is_empty():
					k = i
					break
			_screens.open_skills(k)
		elif ov == "stats":
			_screens.open_stats(selected)
		elif ov == "event":   # the encounter card as a speech panel (docs/ui/spatial_ui.md 4.4)
			content.card.show_choice("The well", "The rope is new. Someone draws water here every morning, and leaves the bucket full.", "",
					[{"id": &"fill", "label": "Draw water"}, {"id": &"leave", "label": "Leave it"}])
		elif ov in ["shop", "campfire", "reward"]:   # straight to the screen: works in the explore preview too
			if not route(ov):
				RunFlow.go(ov)
		else:
			RunFlow.go(ov)
		await get_tree().create_timer(2.0).timeout
		if ov == "shop" and _screens._page != null:   # an item picked: its card unfolds under the panel
			var entries: Array = _screens._page._entries()
			if not entries.is_empty():
				_screens._page._pick(entries[2 % entries.size()])
			await get_tree().create_timer(0.5).timeout
		elif ov == "bag" and _screens._page != null:   # a refusal note comes and goes: the frame must shrink back
			_screens._page._say("No free slot for this item, and the bag is full: free a slot first, then try again.")
			await get_tree().create_timer(0.4).timeout
			_screens._page._say("")
			await get_tree().create_timer(0.4).timeout
			_screens._show_item(load("res://data/items/hide_patch.tres"))   # an item picked: its card beside the panel
			await get_tree().create_timer(0.5).timeout
		elif ov == "skills" and _screens._page != null and not _screens._page.unit.learned_skills().is_empty():
			_screens._page._pick(_screens._page.unit.learned_skills()[0])   # a skill picked: its preview on the member's left
			await get_tree().create_timer(0.5).timeout
		elif ov == "reward" and _screens._page != null and not _screens._page.offer.is_empty():
			_screens._show_item(_screens._page.offer[0])
			await get_tree().create_timer(0.5).timeout
		if OS.get_environment("EXPLORE_OVERLAY_TURN") != "":   # debug: turn the camera with the screen open, as Q / E do
			stage.snap_yaw(int(OS.get_environment("EXPLORE_OVERLAY_TURN")))
			var strip := OS.get_environment("EXPLORE_TURN_FRAMES")   # debug: frames through the turn, to judge it
			if strip != "":
				for f in 6:
					await get_tree().create_timer(0.07).timeout
					_save_shot("%s_%d.png" % [strip, f])
			await get_tree().create_timer(1.5).timeout
		if OS.get_environment("EXPLORE_SHOT_OVERLAY") != "":
			_save_shot(OS.get_environment("EXPLORE_SHOT_OVERLAY"))   # debug: the screen as it stands open
		print("explore overlay test: %s open %s, mode %d" % [ov, str(_overlay != null or _screens.is_open() or content.card.visible), mode])
		if ov == "tag":
			pass
		elif ov in ["bag", "skills", "stats"]:
			_screens.close()
		elif ov == "event":
			content.card.hide()
		elif ov != "victory" and ov != "defeat":
			RunFlow.go("map")
			await get_tree().create_timer(1.5).timeout
			print("explore overlay test: closed %s, mode %d, units %d" % [str(_overlay == null and not _screens.is_open()), mode, units.size()])
		get_tree().quit()
		return
	if OS.get_environment("EXPLORE_AUTOUSE") != "":
		_autouse()
		return
	if RunState.board.race_over != "":
		print("explore: race over: " + RunState.board.race_over)
		RunState.end_reason = RunState.board.race_over
		RunFlow.go("defeat")
		return
	if not capture_mode and not _no_enemies() and _actor_arrival():
		return
	if _fresh and not capture_mode and not _no_enemies() and _roll_encounter():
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
	if not walk_to_exit():
		print("explore autowalk: no open exit reachable from location %d" % loc.id)
		get_tree().quit(1)


## Sends the leader to an open exit (a different neighbour than the one it came from when it can). False when none is reachable.
func walk_to_exit() -> bool:
	if mode != Mode.EXPLORE or units.is_empty():
		return false
	var best := Stage3D.NO_CELL
	for x in loc.exits:
		var strip: Array = scene.exits.get(x.to, [])
		if strip.is_empty() or strip.any(func(c: Vector2i) -> bool: return locked.has(c)):
			continue
		if best == Stage3D.NO_CELL or x.to != RunState.explore.came_from:
			best = strip[strip.size() / 2]
	if best == Stage3D.NO_CELL or _path(trail.leader, best).is_empty():
		return false
	_order(trail.leader, best)
	return true


## Preview: straight to a location by a jump (no walk, no tick).
func preview_jump(loc_id: int) -> void:
	if world == null or world.location(loc_id) == null or mode != Mode.EXPLORE:
		return
	RunState.explore.enter(loc_id, -1)
	RunState.board.space = loc_id
	_jump_to()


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


## The scene files of every neighbour start loading on a thread, so building the next room ahead does not read them from disk.
func _preload_neighbours() -> void:
	for x in loc.exits:
		var n = world.location(x.to)
		if n != null and n.scene_path != "" and not ResourceLoader.has_cached(n.scene_path):
			ResourceLoader.load_threaded_request(n.scene_path)


## A room built ahead becomes the location's: its grid is the one the stage and the rules read.
func _adopt_room(room: RoomView) -> void:
	grid = room.grid
	stage.adopt_grid(grid, Vector2i(scene.map.width, scene.map.height))
	_restore_used_opportunity()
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
	# A saved cell off this map (an old save with a member left behind) goes back beside the others.
	var on_map := cells.filter(func(c: Vector2i) -> bool: return grid.has_tile(c))
	var home: Vector2i = on_map[0] if not on_map.is_empty() else scene.map.player_cells[0]
	for i in cells.size():
		if not grid.has_tile(cells[i]):
			cells[i] = home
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
		&"explore_levelup": [KEY_L], &"explore_bag": [KEY_B], &"explore_dash": [KEY_3], &"explore_jump": [KEY_4],
		&"explore_select_1": [KEY_1], &"explore_select_2": [KEY_2], &"explore_select_5": [KEY_5],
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
	var right: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT
	if right and mode == Mode.EXPLORE and _move_aim < 0 and _dest != Stage3D.NO_CELL and not _auto_walking():
		_cancel_walk()
		return
	if _move_aim >= 0 and mode == Mode.EXPLORE and (right or event.is_action_pressed("ui_cancel")):
		_end_move_aim()
		return
	if event.is_action_pressed("ui_cancel") and mode in [Mode.EXPLORE, Mode.DEPLOY, Mode.COMBAT]:
		_open_pause()   # the battle view had first refusal: an aim to back out of, a walk to take back
		return
	if mode == Mode.DEPLOY:
		if event is InputEventMouseMotion:
			_hover_moved()
		_deploy_input(event)
		return
	if mode != Mode.EXPLORE or _auto_walking():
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
			if _move_aim >= 0:
				_use_move(c)
				return
			var e := _enemy_at(c)
			var rec: Dictionary = content.prop_at(c)
			if e != null:
				_attack_click(e)
			elif not rec.is_empty():
				_walk_to_use(rec)
			else:
				_order(selected, c)
		return
	for i: int in [0, 1, 4]:   # 3 and 4 are Dash and Jump
		if event.is_action_pressed(StringName("explore_select_%d" % (i + 1))):
			_select(i)
			return
	if event.is_action_pressed(&"explore_next"):
		_select((selected + 1) % units.size())
	elif event.is_action_pressed(&"explore_regroup"):
		_regroup()
	elif event.is_action_pressed(&"explore_dash"):
		_aim_op(&"dash")
	elif event.is_action_pressed(&"explore_jump"):
		_aim_op(&"jump")
	elif event.is_action_pressed(&"explore_bag"):
		_open_bag()
	elif event.is_action_pressed(&"explore_overview"):
		open_overview()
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
	if _dest != Stage3D.NO_CELL:
		return   # walking: the ring and the arrow stay on where it is going
	refresh_highlights()
	hud.hint(_hover_line(c))
	_update_tag()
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
	if mode == Mode.EXPLORE and _move_aim < 0 and hover != Stage3D.NO_CELL and selected >= 0 and selected < units.size() and orders.is_empty() and not locked.has(hover):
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


## The interact tag (docs/ui/spatial_ui.md 4.7): over the prop under the mouse, else the one in reach of the selected member;
## the bottom hint then leaves the prop's name to the tag.
func _update_tag() -> void:
	if OS.get_environment("EXPLORE_OVERLAY_TEST") == "tag":
		return   # debug: the test's tag stays where it was put
	if content == null or mode != Mode.EXPLORE or units.is_empty() or capture_mode:
		_screens.hide_tag()
		return
	var rec: Dictionary = content.prop_at(hover) if hover != Stage3D.NO_CELL else {}
	if rec.is_empty():
		rec = content.prop_near(units[clampi(selected, 0, units.size() - 1)].cell)
	if rec.is_empty() or not rec.has("node") or not is_instance_valid(rec["node"]):
		_screens.hide_tag()
		return
	var line := content.line_for(rec)
	var name := line.split(":")[0].split(".")[0].strip_edges()
	_screens.show_tag(rec["node"], "[F] " + name)


var floor_skip := {}   # cells of the floor not shown in a two-floor room (village_rooms.gd): the mouse looks through them

func _mouse_cell() -> Vector2i:
	var pos := get_viewport().get_mouse_position()
	pos += Stage3D.screen_slide   # the picture is slid by the pixel snap: the ray goes where the mouse sees
	return Stage3D.pick_cell(stage.camera.project_ray_origin(pos), stage.camera.project_ray_normal(pos), grid, floor_skip)


func _select(i: int) -> void:
	if i < 0 or i >= units.size():
		return
	_end_move_aim()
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
	_sprint.erase(i)
	units[i].remove_meta(&"sprint")
	_lock_dest(i)
	_refresh_hud()


func _path(i: int, cell: Vector2i) -> Array[Vector2i]:
	var u := units[i]
	var r: Dictionary = grid.reach(u.cell, 1 << 16, u.jump, _blocking_for(i))
	if not r["dist"].has(cell) or cell == u.cell:
		return []
	return grid.path_to(r["prev"], u.cell, cell)


# --- Dash and Jump outside a fight: the combat rules (battle.gd), free --------------------------------------------------------

var _move_aim := -1    # ability index of the Dash or Jump waiting for its tile
var _sprint := {}      # unit index -> true while its order is a dash


func _aim_move(action_id: int) -> void:
	if mode != Mode.EXPLORE or _auto_walking() or selected < 0 or selected >= units.size():
		return
	if action_id == _move_aim:
		_end_move_aim()
		return
	_move_aim = action_id
	battle_view.hud.set_explore_aim(action_id)
	var dashing: bool = units[selected].abilities[action_id].get("op") == &"dash"
	hud.say("Dash: pick a tile in a straight line." if dashing else "Jump: pick a tile up to %d away." % Tuning.JUMP_TILES)
	stage.set_move_arrow([])
	refresh_highlights()


## Keys 3 and 4.
func _aim_op(op: StringName) -> void:
	var list := units[selected].abilities
	for i in list.size():
		if list[i].get("op") == op:
			_aim_move(i)
			return


func _stop_sprints() -> void:
	_sprint.clear()
	for u in units:
		u.remove_meta(&"sprint")


func _end_move_aim() -> void:
	if _move_aim < 0:
		return
	_move_aim = -1
	battle_view.hud.set_explore_aim(-1)
	refresh_highlights()


## Tiles the aimed move can reach -> the cells walked to get there. Exit strips are left by walking only.
func _move_cells() -> Dictionary:
	var out := {}
	var u := units[selected]
	var dashing: bool = u.abilities[_move_aim].get("op") == &"dash"
	var taken := {}
	for other: Unit in units + enemies:
		if other != u and other.is_alive():
			taken[other.cell] = true
	for id: int in actor_figs:
		for f: Unit in actor_figs[id]:
			taken[f.cell] = true
	var reach: int = u.move_range if dashing else Tuning.JUMP_TILES
	for dx in range(-reach, reach + 1):
		for dz in range(-reach, reach + 1):
			var c := u.cell + Vector2i(dx, dz)
			var path: Array[Vector2i] = []
			if dashing:
				path = Battle.dash_path_on(grid, taken, u, u.cell, c)
			elif Battle.can_jump_on(grid, taken, u, u.cell, c):
				path = [c]
			if not path.is_empty() and not path.any(func(p: Vector2i) -> bool: return exit_to.has(p)):
				out[c] = path
	return out


func _use_move(cell: Vector2i) -> void:
	var cells := _move_cells()
	if not cells.has(cell):
		_end_move_aim()
		return
	var i := selected
	if i != trail.leader:
		trail.split[i] = true
	orders[i] = cells[cell]
	units[i].remove_meta(&"sprint")
	if units[i].abilities[_move_aim].get("op") == &"dash":
		_sprint[i] = true
		units[i].set_meta(&"sprint", (cells[cell] as Array).size())   # its next moves run (Stage3D.move_unit)
	else:
		_sprint.erase(i)
		units[i].set_meta(&"jump", true)   # its next move is the jump (Stage3D.move_unit)
	_pending_use = {}
	_end_move_aim()
	_lock_dest(i)
	_refresh_hud()


# --- Where the walk is going: the ring and arrow stay there until it arrives; right click calls it off -----------------------

var _dest := Stage3D.NO_CELL   # NO_CELL: nobody the player sent is walking, the ring follows the mouse
var _dest_unit := -1


func _lock_dest(i: int) -> void:
	_dest = (orders[i] as Array).back()
	_dest_unit = i
	stage.set_hover_cell(_dest)
	_show_dest_arrow()
	refresh_highlights()


func _show_dest_arrow() -> void:
	var path: Array = []
	if _dest != Stage3D.NO_CELL and orders.has(_dest_unit):
		path.append(units[_dest_unit].cell)
		path.append_array(orders[_dest_unit])
	stage.set_move_arrow(path)


## Arrived, called off or taken over: the ring goes back to the mouse.
func _unlock_dest() -> void:
	if _dest == Stage3D.NO_CELL:
		return
	_dest = Stage3D.NO_CELL
	_dest_unit = -1
	stage.set_move_arrow([])
	hover = Stage3D.NO_CELL
	stage.set_hover_cell(Stage3D.NO_CELL)
	_hover_moved()


func _cancel_walk() -> void:
	var i := _dest_unit
	orders.erase(i)
	_sprint.erase(i)
	units[i].remove_meta(&"sprint")
	_pending_use = {}
	pending_exit = -1
	_unlock_dest()
	refresh_highlights()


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
	var sprinting := orders.keys().any(func(i: int) -> bool: return _sprint.has(i))
	if _step_t < Tune.EXPLORE_STEP_TIME * (0.5 if sprinting else 1.0):
		return
	_step_t = 0.0
	_advance()


func _advance() -> void:
	if _dest != Stage3D.NO_CELL and not orders.has(_dest_unit):
		_unlock_dest()   # a step after the last one: it has arrived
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
			if not exit_to.has(next):
				_exit_armed = true
			elif _exit_armed:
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
		if next == u.cell and Battle.can_jump_on(grid, others, u, u.cell, target):
			next = target   # the leader jumped a gap: the follower jumps it too
			u.set_meta(&"jump", true)
		if next != u.cell:
			if _sprint.has(lead_i) and not u.has_meta(&"jump"):
				u.set_meta(&"sprint", 2)   # behind a running leader they run too
			_move(u, next)
			u.remove_meta(&"sprint")
			moved = true
	for i in _sprint.keys():
		if not orders.has(i):
			_sprint.erase(i)
			units[i].remove_meta(&"sprint")
	if moved and (not _cross.is_empty() or not _left_path.is_empty()) and _cross_step():
		return   # arrived: the location changed
	if not _cross.is_empty():
		return   # on the path: nothing to spot or step on until the next room
	if _arriving and not orders.has(trail.leader):
		_arriving = false   # the walk in is done: the player has the party again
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
	if moved and mode == Mode.EXPLORE and not capture_mode:
		_check_rival_contact()
		if mode != Mode.EXPLORE:
			return
	if moved and not capture_mode and Combat.spotted(grid, enemies, units) != null:
		hud.say("Spotted!")
		_start_combat(&"spotted")
		return
	if moved:
		if _dest != Stage3D.NO_CELL:
			_show_dest_arrow()
		refresh_highlights()
		_update_tag()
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
	if not _cross.is_empty():
		return   # already crossing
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
	_end_move_aim()
	_stop_sprints()
	trail.regroup()   # nobody stays behind: a split member in gather range was never called back
	for i in orders.keys():
		if i != trail.leader:
			orders.erase(i)
	for a in RunState.board.actors_at(loc.id):
		a.meet_player = false   # you walked away: whoever stood here moves on
	if not BuildTune.enabled():   # with the build-in, RunFlow sinks the location instead
		await hud.fade(1.0, Tune.EXPLORE_FADE)
	var walk := _pass_folded(to)
	_begin_crossing(int(walk["stop"]), int(walk["via"]), to)


## On to another room without the walk (fleeing, or a crossing that could not be built): moves the run and jumps there.
## `via` = the square walked just before `to` (a folded road square), -1 = this location.
func _go_to_room(to: int, via := -1) -> void:
	if via < 0:
		var walk := _pass_folded(to)
		to = int(walk["stop"])
		via = int(walk["via"])
	Session.travel(via, to)
	_jump_to()


## Road encounters (docs/decisions/exploration/2026-11-17-road-encounters.md): leaving toward a folded road square, the run moves
## through each folded square a tick at a time (rivals and bands move as usual) without loading its scene. Stops early where a
## rival or band now stands. Returns RoadFold.walk's {"stop", "via"}; nothing folded: {"stop": to, "via": loc.id}.
func _pass_folded(to: int) -> Dictionary:
	var walk := RoadFold.walk(world, loc.id, to, func(prev: int, s: int) -> bool:
		Session.travel(prev, s)
		return not RunState.board.actors_at(s).is_empty())
	if int(walk["stop"]) != to:
		print("explore: road passed to %d (via %d), tick %d" % [int(walk["stop"]), int(walk["via"]), RunState.board.round])
	return walk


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

## As in battle (battle_view._threat_tint): holding V, every enemy's attack tiles.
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


func refresh_highlights() -> void:
	var colors := {}
	if mode == Mode.EXPLORE and _move_aim >= 0 and selected < units.size():
		for c: Vector2i in _move_cells():
			colors[c] = HL_PATH
		colors[units[selected].cell] = HL_SELECTED
		stage.set_highlights(colors)
		return
	_threat_tint(colors)
	if mode == Mode.DEPLOY or mode == Mode.COMBAT:
		_show_exit_marks(false)
	if mode == Mode.DEPLOY:
		for c: Vector2i in deploy:
			colors[c] = HL_DEPLOY
		if units.size() > 0:
			colors[units[selected].cell] = HL_SELECTED
		stage.set_highlights(colors)
		return
	_aggro_tint(colors)
	for c: Vector2i in exit_to:
		if locked.has(c):
			colors[c] = HL_LOCKED
	_show_exit_marks(true)
	if units.size() > 0:
		colors[units[selected].cell] = HL_SELECTED
	stage.set_highlights(colors)


var _exit_marks := {}   # neighbour location id -> the arrow over its way out


## A bobbing arrow over each open way out, pointing where it leads (owner, 2026-11-27; in place of the green tiles).
func _show_exit_marks(on: bool) -> void:
	var room := stage.active_room.dressing_root
	for to: int in _exit_marks.keys():
		var old: Variant = _exit_marks[to]
		if not is_instance_valid(old) or old.get_parent() != room:
			_exit_marks.erase(to)
		else:
			old.visible = false
	if not on or scene == null:
		return
	for to: int in exit_to.values():
		var strip: Array = scene.exits.get(to, [])
		if strip.is_empty() or strip.any(func(c: Vector2i) -> bool: return locked.has(c)):
			continue
		if not _exit_marks.has(to):
			var dir := RoomLink.exit_direction(strip, Vector2i(scene.map.width, scene.map.height))
			var mark := UseMarker.new()
			mark.setup(Vector3(dir.x, 0.0, dir.y))
			var cell := RoomLink.middle(strip)
			mark.position = Stage3D.cell_to_world(cell, grid.height_at(cell)) + Vector3.UP * 0.7
			room.add_child(mark)
			_exit_marks[to] = mark
		_exit_marks[to].visible = true


func _refresh_hud() -> void:
	var board = RunState.board
	var bench: int = RunState.bench_party().size()
	var here: String = scene.title if scene != null and scene.title != "" else _place_name(loc)   # the room type behind _place_name is ours, not the player's
	hud.refresh("%s\nGOLD %d   STEP %d%s" % [here.to_upper(), RunState.gold, board.round, "\nBENCH: %d BY THE FIRE" % bench if bench > 0 else ""])
	if battle_view.battle == null:
		battle_view.turn_bar.show_party(units, selected)
	_show_bar()


# --- The bar while exploring ------------------------------------------------------------------------------------------------

## The battle HUD's bar with exploration actions on it. Locked in every mode but EXPLORE; a fight swaps it for abilities.
func _show_bar() -> void:
	if not is_node_ready() or units.is_empty() or mode == Mode.COMBAT or battle_view.battle != null:
		return
	var shown := units[clampi(selected, 0, units.size() - 1)]
	if not shown.abilities.any(Opportunities.is_move_action):   # a fight adds them at its start; the bar needs them before one
		shown.set_scene_actions(Opportunities.move_actions().duplicate())
	battle_view.hud.show_exploring(shown, _bar_state(), mode == Mode.EXPLORE)
	if mode == Mode.DEPLOY:
		battle_view.hud.show_deploy(shown)
	else:
		battle_view.hud.hide_deploy()


## What the big button and the small ones can do right now, for Hotbar.set_exploring. Everything keeps its place; what can't be done goes grey and says why.
func _bar_state() -> Dictionary:
	var near: Dictionary = content.prop_near(units[clampi(selected, 0, units.size() - 1)].cell) if content != null and not units.is_empty() else {}
	_use_near = not near.is_empty()
	var points := _points()
	return {
		"use": {"enabled": _use_near, "tip": "Use (F): %s" % content.line_for(near) if _use_near else "Stand next to something with a marker, or click it to walk there."},
		"map": {"enabled": true, "tip": "The island: roads walked, places seen (M)."},
		"level": {"enabled": points > 0, "text": "LVL%d" % points if points > 0 else "LVL", "tip": "Level up (L): %d to spend." % points if points > 0 else "Nothing to spend."},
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
	if _auto_walking():
		return   # the party is crossing to the next room on its own
	if mode != Mode.EXPLORE:
		return
	match key:
		"use": _use_near_member()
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
	hud.hint("")
	hud.say("", 0.01)
	if _skills_next:   # SKL: the skills panel, its own (owner, 2026-11-17)
		_skills_next = false
		_screens.open_skills(selected)
		return
	_screens.open_inventory(selected)   # ScreenHost holds the party and hands it back on close   # the gear panel beside the member (docs/ui/spatial_ui.md 4.5)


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
	_end_move_aim()
	_stop_sprints()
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
	_clear_path_for_combat()
	var party_cells: Array = []
	for u in units:
		party_cells.append(u.cell)
	var enemy_cells: Array = []
	for e in enemies:
		enemy_cells.append(e.cell)
	deploy = Combat.deploy_zone(grid, party_cells, enemy_cells, [], exit_to,
			Tune.AMBUSH_DEPLOY_RADIUS if trigger == &"ambush" else Tune.DEPLOY_RADIUS)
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
	battle_view.hud.hide_deploy()
	stage.set_move_arrow([])
	deploy.clear()
	hud.say("", 0.01)
	hud.hint("")
	hud.show_explore(false)
	content.set_markers(false)
	_unlock_dest()
	_show_exit_marks(false)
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
	_clear_fight()   # ends the Battle: left alive, its input handler ran roll hints on the old room's units in the next one
	hud.show_explore(true)
	hud.say("You flee.")
	if not BuildTune.enabled():   # with the build-in, RunFlow sinks the location instead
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
	await _show_spoils(source == &"ambush")   # a road fight pays ROAD_GOLD_MULT (road encounters)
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
	_clear_fight()   # ends the Battle before the bench's location is built in place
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
	if not BuildTune.enabled():   # with the build-in, RunFlow sinks the location instead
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
## `road` = a road fight: its gold is multiplied (Loot.gold_for).
func _show_spoils(road := false) -> void:
	var live: Array[Unit] = []
	for i in RunState.party.size():
		var k := member_index.find(i)
		if k >= 0:
			live.append(units[k])
	# The spoils come out of a chest beside the party (docs/ui/spatial_ui.md 4.3); ScreenHost copies the gains back on close.
	_screens.open_reward(live, road)
	if OS.get_environment("EXPLORE_AUTOFIGHT") != "":
		await get_tree().create_timer(1.0).timeout
		if OS.get_environment("EXPLORE_SHOT_SPOILS") != "":
			_save_shot(OS.get_environment("EXPLORE_SHOT_SPOILS"))
		_screens._on_reward(&"skip", null)   # debug: nobody is there to choose
		_screens.close()
	await _screens.closed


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
	_used_node = rec.get("node") as Node3D   # a screen this opens hangs beside it (docs/ui/spatial_ui.md)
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
	if not _cross.is_empty():
		return   # mid-crossing: the run already names the next room
	mode = Mode.TRANSITION
	store_positions()
	if not BuildTune.enabled():   # with the build-in, RunFlow sinks the location instead
		await hud.fade(1.0, Tune.EXPLORE_FADE)
	RunState.set_meta(&"overview", true)
	RunFlow.go("overview")


# --- E7: rivals and bands in the location ---------------------------------------------------------------------------------

## A rival's party standing on the location's rival spots (not hostile: they only fight through a meet).
func _place_actors() -> void:
	if _no_enemies():
		return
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


# --- Level-ups ------------------------------------------------------------------------------------------------------------

## Level-up cards (rival spec 8.2, the board's): shown by itself after a fight raised a level (once per new level); L opens them
## any time for banked points.
func _level_up(asked: bool) -> void:
	var levels := 0
	for m in RunState.party:
		levels += int(m.level)
	var points := _points()
	var seen := int(RunState.get_meta(&"levels_seen", levels if not asked else 0))
	if not asked and not RunState.has_meta(&"levels_seen"):   # a run's start asks nothing (owner, 2026-11-27): LVL holds the picks
		RunState.set_meta(&"levels_seen", levels)
		return
	if points == 0:
		if asked:
			hud.say("No points to spend.")
		return
	if not asked and levels <= seen:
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
	if preview:
		return false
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


## Scene build-in (RunFlow): waits until the location is built, then hands over what rises, spreading out from the leader.
func build_in_plan() -> BuildPlan:
	if not _built:
		await built
	hud.clear_fade()
	if stage == null or units.is_empty():
		return BuildPlan.new()
	var lead: Unit = units[trail.leader]
	return stage.collect_plan(stage.cell_to_world(lead.cell, lead.height))

func _mark_built() -> void:
	if _built:
		return
	_built = true
	built.emit()

## A busy or failure line: on the HUD, and on RunFlow's black cover, which sits above it during a transition.
func _busy_line(text: String) -> void:
	hud.busy(text)
	RunFlow.cover_note(text)


# --- Room changes (docs/decisions/2026-11-14-seamless-world.md) ---------------------------------------------------------

var _jumping := false

## A jump: the location changes without a walk (a wipe to the bench camp, a return from a screen). The room sinks in place,
## the new one is built into a fresh room and rises around the party. No scene reload. RunState.explore already names the
## location to enter (callers set it as they did before RunFlow.go("explore")).
func _jump_to() -> void:
	if _jumping:
		return
	_jumping = true
	mode = Mode.TRANSITION
	var build := _scene_build()
	build.sink(stage.active_room.plan(_room_origin(), _unit_holders()))
	await build.finished
	_leave_location()
	var old: Node = stage.active_room
	stage.set_active_room(stage.new_room())
	old.get_parent().remove_child(old)   # out of the tree now: paint and fade search the stage while the next room builds
	old.queue_free()
	if not _load_location():
		_jumping = false
		return
	hud.show_explore(true)
	hud.clear_fade()
	var plan: BuildPlan = stage.active_room.plan(_room_origin(), _unit_holders())
	build.hide_below(plan)
	build.rise(plan)
	await build.finished
	_jumping = false
	mode = Mode.EXPLORE
	_after_enter()

## Tears down the active location's logic so another can be entered in this scene: units off the stage, content and its card
## freed, every per-location table cleared.
func _leave_location(keep_party := false) -> void:
	if not keep_party:
		for u in units:
			stage.remove_unit(u)
	for e in enemies:
		stage.remove_unit(e)
	for figs in actor_figs.values():
		for f in figs:
			stage.remove_unit(f)
	if not keep_party:
		units.clear()
		member_index.clear()
	enemies.clear()
	actor_figs.clear()
	if content != null:
		for p in content.people:
			stage.remove_unit(p)
		content.people.clear()
	if content != null:
		if is_instance_valid(content.card):
			content.card.queue_free()
		content.queue_free()
		content = null
	if not keep_party:
		trail = Trail.new()
		selected = 0
	orders.clear()
	exit_to.clear()
	locked.clear()
	deploy.clear()
	camp = {}
	fight = {}
	_pending_use = {}
	_talked.clear()
	_attack_pick = null
	pending_exit = -1
	flee_warned = false
	danger_held = false
	hover = Stage3D.NO_CELL
	stage.set_highlights({})
	stage.set_surfaces({})

func _unit_holders() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for holder: Node3D in stage._holders.values():
		out.append(holder)
	return out

## The wave spreads out from the leader (or the room's middle before the party stands).
func _room_origin() -> Vector3:
	if not units.is_empty() and trail.leader < units.size():
		var lead: Unit = units[trail.leader]
		return Stage3D.cell_to_world(lead.cell, lead.height)
	if scene != null:
		return Vector3(scene.map.width * 0.5, 0.0, scene.map.height * 0.5)
	return Vector3.ZERO

## RunFlow's SceneBuild when the build-in runs, else a local one (headless and screenshot runs).
func _scene_build() -> Node:
	var flow := get_node_or_null(^"/root/RunFlow")
	if flow != null and flow.get(&"_build") != null:
		return flow.get(&"_build")
	var local := get_node_or_null(^"LocalSceneBuild")
	if local == null:
		local = preload("res://scripts/run/scene_build.gd").new()
		local.name = "LocalSceneBuild"
		add_child(local)
	return local

## RunFlow.go() asks the live scene first (scripts/run/run_flow.gd). True when handled here, with no scene change.
## Screens open over the live room; leaving one ("map" arrives here as "explore") closes it where the party stands.
func route(state: String) -> bool:
	if loc == null:
		return false
	match state:
		"explore":
			if _screens.is_open():
				_screens.close()
			elif _overlay != null:
				close_overlay()
			else:
				_jump_to()
			return true
		"campfire":
			_screens.open_campfire(_used_node if is_instance_valid(_used_node) else null)
			return true
		"shop":
			_screens.open_shop(_used_node if is_instance_valid(_used_node) else null)
			return true
		"reward":
			var live: Array[Unit] = []
			for i in RunState.party.size():
				var k := member_index.find(i)
				if k >= 0:
					live.append(units[k])
			_screens.open_reward(live)
			return true
		"victory", "defeat":
			_end_run(state)
			return true
	return false


# --- Screens over the world (docs/decisions/2026-11-14-seamless-world.md) -----------------------------------------------

const OVERLAY_TINT := Color(0.0, 0.0, 0.0, 0.35)   # the screens' own backdrop, dimmed so the room shows through

var _overlay: Control = null
var _screens: Node = null          # ScreenHost: spatial screens beside their world anchor
var _used_node: Node3D = null      # the prop last used (its screen opens beside it)
var _overlay_layer: CanvasLayer = null

## A run screen (shop, campfire, reward, results) is plain UI over the live room: it shows at once, no world motion.
## Its own backdrop becomes a dim tint so the room stays in view.
func show_overlay(path: String) -> void:
	_drop_overlay()
	if _overlay_layer == null:
		_overlay_layer = CanvasLayer.new()
		_overlay_layer.name = "Overlays"
		_overlay_layer.layer = 3
		add_child(_overlay_layer)
	mode = Mode.TRANSITION
	var packed := load(path) as PackedScene
	var o: Control = packed.instantiate() as Control if packed != null else null
	if o == null:
		push_error("explore: screen %s could not be opened" % path)
		mode = Mode.EXPLORE
		return
	_overlay_layer.add_child(o)
	var bg := o.get_node_or_null(^"Bg") as ColorRect
	if bg != null:
		bg.color = OVERLAY_TINT
	_overlay = o

## The screen closes and play goes on where the party stands (HP and gear may have changed there).
func close_overlay() -> void:
	if _overlay == null:
		return
	_drop_overlay()
	sync_hp()
	_sync_worn()
	hud.show_explore(true)
	_refresh_hud()
	mode = Mode.EXPLORE

func _drop_overlay() -> void:
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null

## The run ends: the result screen shows over the room (plain UI, the world does not move).
func _end_run(state: String) -> void:
	RunSave.delete()   # the run is over: no Continue (as RunFlow.go does for a scene change)
	Sound.set_music(&"")
	Sound.set_ambience(&"")
	hud.show_explore(false)
	show_overlay(RunFlow.SCENES[state])

# --- Walking between rooms (docs/decisions/2026-11-14-seamless-world.md) -------------------------------------------------

var _cross := {}        # the crossing under way: {to, from, dir, lanes, cells, height, path, room, ready, fallen, entrance, offset, dy}
var _left_path := {}    # after arrival: {path, cells} until every member has walked off the path
var _exit_armed := true   # false while the leader still stands on the exit strip it arrived by

## The leader stepped onto an exit strip with the party gathered: a path forms beyond it while the next room builds ahead.
## `via` = the square walked just before `to` (a folded road square; -1 = this location); `strip_to` = the exit of this scene the
## party left by (-1 = `to`).
func _begin_crossing(to: int, via := -1, strip_to := -1) -> void:
	if via < 0:
		via = loc.id
	var strip: Array = scene.exits.get(strip_to if strip_to >= 0 else to, [])
	if strip.is_empty() or not _cross.is_empty():
		_go_to_room(to, via)
		return
	var dir := RoomLink.exit_direction(strip, Vector2i(scene.map.width, scene.map.height))
	var cells := RoomLink.corridor_cells(strip, dir, RoomLink.PATH_LENGTH)
	var h := grid.height_at(RoomLink.middle(strip))
	var path := PathView.new()
	path.name = "Path"
	stage.rooms_root.add_child(path)
	path.setup(cells, clampi(h, 0, 3), stage.terrain.mesh_library)
	_paint_path(path, cells, RoomLink.middle(strip), h)
	path.reveal_wave(PATH_STEP_GAP, cells.size() / RoomLink.PATH_LENGTH)   # all of it rises now, front to back: no tile lags behind
	var from_id: int = via   # the next room's entrance faces this square: this location, or the last folded road square
	var folded: bool = via != loc.id
	Session.travel(via, to)
	var room := stage.new_room()
	room.visible = false
	_cross = {"to": to, "from": from_id, "dir": dir, "lanes": cells.size() / RoomLink.PATH_LENGTH, "cells": cells, "height": h,
			"path": path, "room": room, "ready": false, "fallen": false, "entrance": [], "offset": Vector2i.ZERO, "dy": 0, "folded": folded}
	stage.free_camera()
	mode = Mode.EXPLORE
	_reveal_path()
	_watch_frames(_cross)
	_prepare_next(world.location(to))

## Log: the slowest frame of a crossing (a frame over ~50 ms is a hitch the player sees while walking).
func _watch_frames(cross: Dictionary) -> void:
	var worst := 0
	var t := Time.get_ticks_msec()
	while not _cross.is_empty() and _cross == cross:
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		worst = maxi(worst, now - t)
		t = now
	print("explore: crossing to %d, slowest frame %d ms" % [int(cross["to"]), worst])

## Builds the next room over several frames (hidden), places it so its entrance meets the path's end, then raises it.
func _prepare_next(nloc) -> void:
	var room: RoomView = _cross["room"]
	var ok := nloc != null and await _prebuild(room, nloc)
	if _cross.is_empty() or _cross["room"] != room:
		return
	if not ok:
		push_error("explore: the next room did not build; jumping there instead")
		_abort_crossing()
		return
	# The next room's own exit strip back to this room (its green border cells) meets the path's end: that strip is the
	# platform the party walks onto. Its entry cells (inside) are only the fallback.
	var entrance: Array = room.scene.exits.get(_cross["from"], [])
	if entrance.is_empty():
		entrance = room.scene.entries.get(_cross["from"], [])
	if entrance.is_empty():
		entrance = room.scene.map.player_cells
	# A folded road can turn: when the next room's entrance doesn't face back along this path, the walk can't join it. Jump.
	if _cross.get("folded", false) and RoomLink.exit_direction(entrance, Vector2i(room.scene.map.width, room.scene.map.height)) != -Vector2i(_cross["dir"]):
		print("explore: folded road turns, jumping to %d" % int(_cross["to"]))
		_abort_crossing()
		return
	var cells: Array[Vector2i] = _cross["cells"]
	var lanes: int = _cross["lanes"]
	var path_end: Vector2i = cells[cells.size() - lanes]
	var offset := RoomLink.room_offset(path_end, _cross["dir"], entrance)
	var hn: int = room.grid.height_at(RoomLink.middle(entrance))
	var dy: int = int(_cross["height"]) - hn
	room.position = Vector3(offset.x, dy * Stage3D.STEP, offset.y)
	_cross["entrance_local"] = entrance
	_cross["entrance_height"] = hn
	_cross["offset"] = offset
	_cross["dy"] = dy
	_cross["built"] = true
	_maybe_rise_next()

## The next room stays out of sight until the leader is near the path's end; then it forms outward from its entrance, slowly
## enough that it is still building around the party as they walk in. The entrance is walkable once its own cells are up.
func _maybe_rise_next() -> void:
	if _cross.is_empty() or not _cross.get("built", false) or _cross.get("rising", false):
		return
	var cells: Array[Vector2i] = _cross["cells"]
	var at := cells.find(units[trail.leader].cell)
	if at < 0 or at / int(_cross["lanes"]) < RoomLink.PATH_LENGTH - 1 - RoomLink.WAIT_SHORT - 1:
		return
	_cross["rising"] = true
	var room: RoomView = _cross["room"]
	var entrance: Array = _cross["entrance_local"]
	var offset: Vector2i = _cross["offset"]
	var dy: int = _cross["dy"]
	var build := _new_scene_build()
	var plan: BuildPlan = room.plan(Stage3D.cell_to_world(RoomLink.middle(entrance), int(_cross["entrance_height"])), [])
	plan.spread = BuildTune.WALK_IN_SPREAD
	room.visible = true
	build.hide_below(plan)
	build.rise(plan)
	build.finished.connect(build.queue_free)
	await get_tree().create_timer(BuildTune.PIECE_TIME + 0.05).timeout   # the entrance cells are up
	if _cross.is_empty() or _cross["room"] != room:
		return
	var ent: Array[Vector2i] = []
	for c: Vector2i in entrance:
		ent.append(c + offset)
		grid.set_tile(c + offset, room.grid.height_at(c) + dy)
	_cross["entrance"] = ent
	_cross["ready"] = true
	_reveal_path()

## Path tiles wear the road's paint: the old room's paint quad and the colour of its exit's road cell.
func _paint_path(path: Node, cells: Array[Vector2i], road_cell: Vector2i, h: int) -> void:
	var paint := stage.active_room.dressing_root.get_node_or_null(^"GroundPaint")
	var ground := paint.get_node_or_null(^"Ground") as MultiMeshInstance3D if paint != null else null
	if ground == null or ground.multimesh == null:
		return
	var src := ground.multimesh
	var from := -1
	for i in src.instance_count:
		var o := src.get_instance_transform(i).origin
		if roundi(o.x) == road_cell.x and roundi(o.z) == road_cell.y:
			from = i
			break
	if from < 0:
		return
	var lift := src.get_instance_transform(from).origin.y - Stage3D.cell_to_world(road_cell, h).y
	var tops: Array[Vector3] = []
	for c in cells:
		tops.append(Stage3D.cell_to_world(c, h) + Vector3(0.0, lift, 0.0))
	path.paint_like(src, from, tops)

## The next room, built into `room` one step per frame while the current room stays active (the stage builds into the active
## room, so each step makes `room` active and gives it back before the frame ends). Same rng sequence as _load_location, so
## the room is the one _load_location would build.
func _prebuild(room: RoomView, nloc) -> bool:
	var keep := stage.active_room
	var ms: Array[int] = []
	await get_tree().process_frame   # not in the frame that moved the run (Session.travel)
	if not is_instance_valid(room):
		return false
	var t := Time.get_ticks_msec()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([RunState.seed, nloc.id])
	var next_camp: Dictionary = {} if _no_enemies() else Combat.camp_of(nloc, RunState.map, RunState.board, rng)
	room.loc = nloc
	room.scene = Loader.load_location(nloc, RunState.party.size(), rng, next_camp.get("biome"))
	ms.append(Time.get_ticks_msec() - t)
	if not room.scene.valid:
		return false
	var size := Vector2i(room.scene.map.width, room.scene.map.height)
	var seed_value := hash([RunState.seed, nloc.id])
	var used_road := Dress.used_road(room.scene, nloc.kind == &"room")
	var open := {}
	for x in nloc.exits:
		for c: Vector2i in room.scene.exits.get(x.to, []):
			open[c] = x.to
	for step in 5:
		await get_tree().process_frame
		if not is_instance_valid(room):
			return false
		t = Time.get_ticks_msec()
		stage.set_active_room(room)
		match step:
			0:
				room.grid = BattleView.grid_from_map(room.scene.map)["grid"]
				stage.fill_terrain(room.grid)
			1:
				stage.set_active_room(keep)
				await _spread_props(room, room.scene.map.props)
				stage.set_active_room(room)
				stage.build_prop_shadows(room.scene.map.grid_props, room.grid)
			2:
				if not nloc.mirror and nloc.rot == 0:
					stage.build_tile_layers(nloc.scene_path)
				Dress.close_exits(stage, room.grid, room.scene, nloc.region, room.scene.map.grid_props.size() + 1)
			3:
				var paint := GroundPaint.new()
				paint.name = "GroundPaint"
				room.dressing_root.add_child(paint)
				paint.paint(stage, room.grid, nloc.region, used_road, seed_value, room.scene.mood, size)
				room.paint = paint
			4:
				Dress.grow_over_lanes(stage, room.grid, room.scene, nloc.region, used_road, open, seed_value)
		stage.set_active_room(keep)
		ms.append(Time.get_ticks_msec() - t)
	t = Time.get_ticks_msec()
	if is_instance_valid(room) and room.paint != null:
		await room.paint.dither_props_spread(room, room.grid, size, 6)
	ms.append(Time.get_ticks_msec() - t)
	print("explore: built location %d ahead, ms per step %s" % [nloc.id, str(ms)])
	return true

## How far the path shows: two steps ahead of the leader, one step short of the end until the next room is up. Revealed cells
## become walkable; the leader keeps walking along the path unless the player sends them elsewhere.
func _reveal_path() -> void:
	if _cross.is_empty():
		return
	var cells: Array[Vector2i] = _cross["cells"]
	var lanes: int = _cross["lanes"]
	var lead := units[trail.leader]
	var at := cells.find(lead.cell)
	var step := at / lanes if at >= 0 else -1
	var cap := RoomLink.PATH_LENGTH - 1 if _cross["ready"] else RoomLink.PATH_LENGTH - 1 - RoomLink.WAIT_SHORT
	var upto := cap if _cross["ready"] else mini(step + 2, cap)   # walkable this far; the last step waits for the next room
	var lane := (at % lanes) if at >= 0 else 0
	for i in (upto + 1) * lanes:
		if not grid.has_tile(cells[i]):
			grid.set_tile(cells[i], _cross["height"])
	var goal := cells[upto * lanes + lane]
	if _cross["ready"]:
		goal = goal + (_cross["dir"] as Vector2i)
	var current: Vector2i = (orders[trail.leader] as Array).back() if orders.has(trail.leader) and not (orders[trail.leader] as Array).is_empty() else lead.cell
	if goal != lead.cell and goal != current and grid.has_tile(goal):
		var p := _path(trail.leader, goal)
		if not p.is_empty():
			orders[trail.leader] = p

## After every step while crossing: reveal, let the room behind fall once everyone is on the path, arrive on the entrance.
## True when the party arrived (the location changed under the caller).
func _cross_step() -> bool:
	if not _left_path.is_empty():
		_check_left_path()
	if _cross.is_empty():
		return false
	_reveal_path()
	_maybe_rise_next()
	var cells: Array[Vector2i] = _cross["cells"]
	var lead := units[trail.leader]
	if not _cross["fallen"] and cells.find(lead.cell) / int(_cross["lanes"]) >= RoomLink.FALL_AFTER \
			and units.all(func(u: Unit) -> bool: return cells.has(u.cell)):
		_fall_behind()
	if _cross["ready"] and (_cross["entrance"] as Array).has(lead.cell):
		_arrive()
		return true
	return false

## The room behind falls away: its enemies and visitors leave the stage, its ground and props sink, and the grid keeps only the path.
func _fall_behind() -> void:
	_cross["fallen"] = true
	var old := stage.active_room
	for e in enemies:
		stage.remove_unit(e)
	enemies.clear()
	for figs in actor_figs.values():
		for f in figs:
			stage.remove_unit(f)
	actor_figs.clear()
	exit_to.clear()
	locked.clear()
	stage.set_highlights({})
	stage.set_surfaces({})
	var build := _new_scene_build()
	build.sink(old.plan(_room_origin(), []))
	var g := Grid.new()
	for c: Vector2i in _cross["cells"]:
		if grid.has_tile(c):
			g.set_tile(c, grid.height_at(c))
	grid = g
	stage.adopt_grid(g, Vector2i.ZERO)
	await build.finished
	build.queue_free()
	if is_instance_valid(old):
		old.visible = false
		_free_gradually(old)

## A fallen room's props, shadows and painted layers go a few per frame while the party walks on (freeing a whole room in the
## arrival frame stalls it). Its dressing (content markers among it) goes with the room on arrival.
func _free_gradually(room: RoomView) -> void:
	room.terrain.clear()
	var n := 0
	for root: Node3D in [room.props_root, room.shadows_root, room.layers_root]:
		for child in root.get_children():
			if not is_instance_valid(room):
				return
			root.remove_child(child)
			child.queue_free()
			n += 1
			if n % 20 == 0:
				await get_tree().process_frame

## Anyone not on the path yet (a follower that could not keep up) joins it behind the leader: left on the old room's cells
## they would stand off the new map, and no later exit could gather them.
func _pull_stragglers() -> void:
	var on: Array = (_cross["cells"] as Array) + (_cross["entrance"] as Array)
	var lead := units[trail.leader]
	var taken := {}
	for u in units:
		taken[u.cell] = true
	for i in units.size():
		var u := units[i]
		if on.has(u.cell):
			continue
		var best := lead.cell
		var near := 1 << 16
		for c: Vector2i in on:
			if grid.is_walkable(c) and not taken.has(c) and Grid.distance(c, lead.cell) < near:
				best = c
				near = Grid.distance(c, lead.cell)
		orders.erase(i)
		taken[best] = true
		u.cell = best
		u.height = grid.height_at(best)
		stage.move_unit(u)


## The leader stepped onto the next room's entrance: in one frame the world shifts so the new room sits at the origin, the party
## keeps where it stands (in the new room's cells), and the location is entered as after a jump.
func _arrive() -> void:
	_pull_stragglers()
	var off: Vector2i = _cross["offset"]
	var dy: int = _cross["dy"]
	var room: RoomView = _cross["room"]
	var path: Node = _cross["path"]
	var path_h: int = int(_cross["height"]) - dy   # the path's height in the new room's levels
	var on_path: Array[Vector2i] = []
	for c: Vector2i in _cross["cells"]:
		if grid.has_tile(c):
			on_path.append(c - off)
	var lead_order: Array = orders.get(trail.leader, [])
	var st_from: int = _cross["from"]
	var st_dir: Vector2i = _cross["dir"]
	_cross = {}
	_leave_location(true)   # the party stays: same units, mid-step hops carry on
	stage.shift_world(Vector3(-off.x, -dy * Stage3D.STEP, -off.y))
	for u in units:
		u.cell -= off
		u.height -= dy
	for i in trail.history.size():
		trail.history[i] -= off
	if not lead_order.is_empty():
		var moved: Array[Vector2i] = []
		for c: Vector2i in lead_order:
			moved.append(c - off)
		orders[trail.leader] = moved
	var old := stage.active_room
	stage.set_active_room(room)
	old.get_parent().remove_child(old)
	old.queue_free()
	var added: Array[Vector2i] = []
	for c in on_path:
		if not room.grid.has_tile(c):
			room.grid.set_tile(c, path_h)   # walkable until everyone is off the path
			added.append(c)
	_left_path = {"path": path, "cells": on_path, "added": added}
	var dressed := room.dressing_root.get_children()
	if not _load_location(room, true):
		_abort_crossing()
		return
	_rise_arrivals(room, dressed)
	_exit_armed = not exit_to.has(units[trail.leader].cell)   # arrived on the strip back: it must not send the party back
	_walk_in(int(st_from), st_dir)
	_fresh = true   # came in through an exit: an encounter may be rolled
	mode = Mode.EXPLORE
	await get_tree().process_frame   # save and arrival checks in the next frame: arriving stays one short frame
	_after_enter()

## What the location placed on arrival (camp enemies, visitors, content props) rises from below like the room did, instead of
## popping in. `dressed`: the room's dressing before the location was entered.
func _rise_arrivals(room: RoomView, dressed: Array) -> void:
	var plan := BuildPlan.new()
	var lead := units[trail.leader]
	plan.origin = Stage3D.cell_to_world(lead.cell, lead.height)
	var placed: Array = enemies.duplicate()
	for figs in actor_figs.values():
		placed.append_array(figs)
	for u in placed:
		if stage._holders.has(u):
			plan.units.append(stage._holders[u])
	for c in room.dressing_root.get_children():
		if c is Node3D and not dressed.has(c):
			plan.props.append(c)
	if plan.is_empty():
		return
	var b := _new_scene_build()
	b.hide_below(plan)
	b.rise(plan)
	await b.finished
	b.queue_free()

## A fight starts while members still stand on the path behind them: they step onto the nearest free cell of the room (never an
## exit strip), and the path goes, so no path cell is deployable or part of the battle grid.
func _clear_path_for_combat() -> void:
	if _left_path.is_empty():
		return
	var added: Array = _left_path["added"]
	var taken := {}
	for c: Vector2i in added:
		taken[c] = true
	for u in units:
		if not added.has(u.cell):
			taken[u.cell] = true
	for u in units:
		if added.has(u.cell):
			var to := _free_near(u.cell, taken)
			if to != u.cell:
				taken[to] = true
				u.cell = to
				u.height = grid.height_at(to)
				stage.move_unit(u)
	_check_left_path()


## Crossings are automatic (owner, 2026-11-14): from the exit strip to a few cells inside the next room the party walks on its
## own and input waits. Control comes back once everyone is off the path.
var _arriving := false
const PATH_STEP_GAP := 0.08   # the path rising front to back, seconds between steps

func _auto_walking() -> bool:
	return not _cross.is_empty() or _arriving

## After arrival: the leader walks on past the entry cells of the strip it came in by, far enough (one cell per member) that the
## followers trailing behind are off the path too. Control comes back when that walk ends.
func _walk_in(from_id: int, dir: Vector2i) -> void:
	var entry: Array = scene.entries.get(from_id, [])
	orders.erase(trail.leader)
	if not entry.is_empty():
		var mid := RoomLink.middle(entry)
		for k in range(units.size(), -1, -1):
			var goal := mid + dir * k
			if not grid.is_walkable(goal) or exit_to.has(goal):
				continue
			var p := _path(trail.leader, goal)
			if not p.is_empty():
				orders[trail.leader] = p
				break
	_arriving = orders.has(trail.leader)


## Once every member has walked off the path, it sinks and its cells leave the grid.
func _check_left_path() -> void:
	var cells: Array = _left_path["cells"]
	for u in units:
		if cells.has(u.cell):
			return
	var path: Node = _left_path["path"]
	var _left_path_added: Array = _left_path["added"]
	_left_path = {}
	_arriving = false   # everyone is in: the player has the party again
	for c: Vector2i in _left_path_added:
		grid.heights.erase(c)
	if is_instance_valid(path):
		path.sink()
		path.sunk.connect(path.queue_free)

## The next room could not be built or entered: go there by a jump instead (RunState already names it).
func _abort_crossing() -> void:
	if not _cross.is_empty():
		if is_instance_valid(_cross["path"]):
			_cross["path"].queue_free()
		if is_instance_valid(_cross["room"]) and _cross["room"] != stage.active_room:
			_cross["room"].queue_free()
	_cross = {}
	_jump_to()

## Props of a room built ahead, a few per frame (stage.build_props does them all at once). Same nodes, same transforms.
func _spread_props(room: RoomView, props: Array) -> void:
	var made := 0
	for p: Dictionary in props:
		var node := (p["scene"] as PackedScene).instantiate() as Node3D
		if node == null:
			continue
		node.transform = p["xform"]
		room.props_root.add_child(node)
		made += 1
		if made % 8 == 0:
			await get_tree().process_frame
			if not is_instance_valid(room):
				return

## A SceneBuild of its own (a room falling and the next rising can overlap); the caller frees it when finished.
func _new_scene_build() -> Node:
	var b: Node = preload("res://scripts/run/scene_build.gd").new()
	b.name = "CrossBuild"
	add_child(b)
	return b
