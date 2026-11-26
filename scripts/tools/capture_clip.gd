extends Node
## Trailer capture (scenes/run/capture_clip.tscn, docs/decisions/exploration/2026-11-20-capture-clip.md): one exploration
## room of seed 1, the party standing still, the camera on a slow wide orbit of the diorama and then easing in on the party.
## The scene is explore.tscn with `preview` on (no island build, the run save never written) and the full exploration HUD.
## It records itself (avi_writer.gd, Motion-JPEG, no audio) from the shot's first frame to its last, at 1920x1080, then quits.
## Run it with a fixed step so every frame is 1/30 s however slow the machine:
##   godot --path . --fixed-fps 30 scenes/run/capture_clip.tscn
## Godot's Movie Maker is not used: it records the room loading from frame 0 and at the window override's 1280x720.
## CAPTURE_OUT=<path> writes somewhere else than captures/explore_clip.avi.
## CAPTURE_ROOM=<location id> films a walk instead (biome clips): the party starts on a road square next to that room, walks
## in through the seamless crossing, and the clip ends once the room has risen round them. No HUD; camps stand but never
## spot (explore_view.capture_mode). Seed 1's rooms: river valley 8, lavender grove 31, deep forest 76, cliff terraces 68, castle 42.
## CAPTURE_SCENERY="<room>:<move>:<yaw>,..." films scenery shots instead, one .avi per shot (CAPTURE_PREFIX + "_<n>.avi",
## default captures/scenery_<n>.avi): the party hidden, no HUD, the camera on one of SHOTS' moves. Each room is jumped to
## (not recorded) and left to finish rising before its shot starts.

const AviWriter = preload("res://scripts/tools/avi_writer.gd")
const RoadFold = preload("res://scripts/explore/road_fold.gd")

const OUT := "res://captures/explore_clip.avi"
const SIZE := Vector2i(1920, 1080)
const FPS := 30
const SETTLE_TIME := 0.6       # the fade-in finishes and the HUD settles before the camera moves
const ORBIT_TIME := 9.0
const ORBIT_DEGREES := 120.0   # how far the camera turns round the diorama during the orbit
const ORBIT_DIST := 46.0       # wider than exploration's 38 so the whole diorama is in frame
const PUSH_TIME := 6.0
const PUSH_DEGREES := 25.0     # the turn keeps going while the camera eases in, so the shot never stops dead
const PUSH_FACTOR := 0.4       # of exploration's distance: close on the party
const HUD_SLIDE_TIME := 0.25   # each HUD piece slides out from its own screen edge (docs/ui/motion_rules.md: tabs, no fade-ins)
const HUD_SLIDE_GAP := 12.0    # px past the screen edge a piece starts from
const HOLD_TIME := 2.0         # the still shot with the HUD out, before the scene quits
const WALK_DIST := 30.0        # walk clips: a little closer than exploration's 38
const WALK_TURN := 20.0        # walk clips: degrees the camera drifts round over the whole walk
const WALK_TURN_TIME := 18.0
const WALK_TIMEOUT := 60.0     # a walk that never arrives ends the clip anyway
const SHOT_TIME := 6.0
const RISE_WAIT := 1.6         # scenery: after a jump, the room and its camp finish rising before the shot
## Scenery moves: a start and an end key, eased between. pos = fraction of the map (x, z); yaw is added to the shot's own yaw;
## pitch in degrees (the game's is -40); dist = camera distance; fov in degrees (the game's is 30).
const SHOTS := {
	"glide_low": [{"pos": Vector2(0.22, 0.5), "yaw": 0.0, "pitch": -16.0, "dist": 24.0, "fov": 32.0},
			{"pos": Vector2(0.78, 0.5), "yaw": 12.0, "pitch": -20.0, "dist": 24.0, "fov": 32.0}],
	"orbit_high": [{"pos": Vector2(0.5, 0.5), "yaw": 0.0, "pitch": -62.0, "dist": 46.0, "fov": 30.0},
			{"pos": Vector2(0.5, 0.5), "yaw": 50.0, "pitch": -56.0, "dist": 42.0, "fov": 30.0}],
	"crane_up": [{"pos": Vector2(0.5, 0.62), "yaw": 0.0, "pitch": -20.0, "dist": 26.0, "fov": 34.0},
			{"pos": Vector2(0.5, 0.5), "yaw": -20.0, "pitch": -44.0, "dist": 40.0, "fov": 30.0}],
	"push_in": [{"pos": Vector2(0.5, 0.5), "yaw": 0.0, "pitch": -52.0, "dist": 50.0, "fov": 30.0},
			{"pos": Vector2(0.42, 0.42), "yaw": 15.0, "pitch": -28.0, "dist": 22.0, "fov": 30.0}],
	"telephoto": [{"pos": Vector2(0.3, 0.35), "yaw": 0.0, "pitch": -30.0, "dist": 90.0, "fov": 14.0},
			{"pos": Vector2(0.7, 0.65), "yaw": 6.0, "pitch": -30.0, "dist": 90.0, "fov": 14.0}],
}
const ARRIVED_HOLD := 2.5      # after the party stops in the new room: the room and its camp finish rising, then a beat

@onready var view = owner

var _avi: AviWriter
var _recording := false


func _ready() -> void:
	# A mouse resting over the window must not draw path previews or hover lines into the clip.
	view.set_process_unhandled_input(false)
	var win := get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = SIZE
	while view.mode != view.Mode.EXPLORE or view.units.is_empty():
		await get_tree().process_frame
	# (After the wait: this node is ready before the explore view's @onready nodes are.)
	view.battle_view.set_process_unhandled_input(false)
	# The tile under a still cursor changes as the camera turns: its ground line ("House: blocks walking...") stays off.
	view.battle_view.ground_line = func(_text: String) -> void: pass
	_set_hud(false)   # the camera moves over the bare diorama; the HUD comes out once it stops
	var scenery := OS.get_environment("CAPTURE_SCENERY")
	if scenery != "":
		await _scenery_clips(scenery)
		return
	var screen := OS.get_environment("CAPTURE_SCREEN")
	if screen != "":
		await _screen_clip(screen)
		return
	var room := OS.get_environment("CAPTURE_ROOM")
	if room.is_valid_int():
		await _walk_clip(int(room))
		return
	await get_tree().create_timer(SETTLE_TIME).timeout
	if not _start_recording():
		get_tree().quit(1)
		return
	var stage = view.stage

	# Orbit: the camera centred on the diorama, pulled back, turning round it.
	stage.pin_camera_home(stage.map_center())
	var yaw0: float = stage.yaw_degrees
	var orbit := create_tween().set_parallel(true)
	orbit.tween_property(stage, "yaw_degrees", yaw0 + ORBIT_DEGREES, ORBIT_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	orbit.tween_property(stage.camera, "position:z", ORBIT_DIST, ORBIT_TIME * 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await orbit.finished

	# Push-in: the rig glides to the party leader and the camera closes in while the turn eases out.
	var lead = view.units[0]
	stage.camera_focus(stage.cell_top(lead.cell), PUSH_FACTOR, PUSH_TIME)
	var turn := create_tween()
	turn.tween_property(stage, "yaw_degrees", yaw0 + ORBIT_DEGREES + PUSH_DEGREES, PUSH_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await turn.finished
	_set_hud(true)
	await _slide_hud_in()
	await get_tree().create_timer(HOLD_TIME).timeout
	_recording = false
	var frames := _avi.close()
	print("capture: %d frames (%.1f s) at %dx%d" % [frames, frames / float(FPS), SIZE.x, SIZE.y])
	get_tree().quit()


## The trailer's run screens: one screen opened over the room as in play, the HUD on, recorded for CAPTURE_SECONDS (4).
##   CAPTURE_SCREEN=card|bag|skills|reward|shop|campfire
func _screen_clip(screen: String) -> void:
	_set_hud(true)
	await get_tree().create_timer(SETTLE_TIME).timeout
	if not _start_recording():
		get_tree().quit(1)
		return
	await get_tree().create_timer(0.6).timeout
	match screen:
		"card":
			view._level_up(true)
		"bag":
			view._open_bag()
		"skills":
			view._skills_next = true
			view._open_bag()
		_:
			view.route(screen)
	var secs := float(OS.get_environment("CAPTURE_SECONDS")) if OS.get_environment("CAPTURE_SECONDS").is_valid_float() else 4.0
	await get_tree().create_timer(secs).timeout
	_recording = false
	var frames := _avi.close()
	print("capture: %s, %d frames (%.1f s)" % [screen, frames, frames / float(FPS)])
	get_tree().quit()


## The biome clip: from a road square beside `room_id`, the party walks into the room; the camera follows as in play.
func _walk_clip(room_id: int) -> void:
	view.capture_mode = true
	if OS.get_environment("CAPTURE_HUD") != "":   # the trailer's explore shot: the HUD on, as the player sees it
		_set_hud(true)
	var world = view.world
	if world == null or world.location(room_id) == null:
		print("capture: no location %d" % room_id)
		get_tree().quit(1)
		return
	# A kept (not folded) square beside the room whose way in is open: each is tried by jumping there.
	var start := -1
	var strip: Array = []
	for x in world.location(room_id).exits:
		if RoadFold.is_folded(world, x.to):
			continue
		view.preview_jump(x.to)
		while view.loc == null or view.loc.id != x.to or view.mode != view.Mode.EXPLORE or view._jumping:
			await get_tree().process_frame
		strip = view.scene.exits.get(room_id, [])
		if not strip.is_empty() and not strip.any(func(c: Vector2i) -> bool: return view.locked.has(c)):
			start = x.to
			break
	if start < 0:
		print("capture: no open way into %d from a kept square beside it" % room_id)
		get_tree().quit(1)
		return
	var stage = view.stage
	stage._distance = WALK_DIST
	stage.camera.position.z = WALK_DIST
	await get_tree().create_timer(SETTLE_TIME).timeout
	if not _start_recording():
		get_tree().quit(1)
		return
	print("capture: %s, walking from %d into %d (%s)" % [world.location(room_id).region, start, room_id, world.location(room_id).scene_path.get_file()])
	view._order(view.trail.leader, strip[strip.size() / 2])
	var turn := create_tween()
	turn.tween_property(stage, "yaw_degrees", stage.yaw_degrees + WALK_TURN, WALK_TURN_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var waited := 0.0
	while waited < WALK_TIMEOUT and not (view.loc.id == room_id and view.mode == view.Mode.EXPLORE and not view._arriving):
		await get_tree().process_frame
		waited += get_process_delta_time()
	if view.loc.id != room_id:
		print("capture: the party never reached %d (at %d)" % [room_id, view.loc.id])
	await get_tree().create_timer(ARRIVED_HOLD).timeout
	_recording = false
	var frames := _avi.close()
	print("capture: %d frames (%.1f s) at %dx%d" % [frames, frames / float(FPS), SIZE.x, SIZE.y])
	get_tree().quit()


## Scenery shots, one file each: jump to the room, hide the party, put the camera on the move's first key, record the move.
func _scenery_clips(spec: String) -> void:
	view.capture_mode = true
	var stage = view.stage
	var prefix := OS.get_environment("CAPTURE_PREFIX")
	if prefix == "":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
		prefix = ProjectSettings.globalize_path(OUT.get_base_dir().path_join("scenery"))
	var n := 0
	for item in spec.split(",", false):
		n += 1
		var parts := item.split(":")
		var room_id := int(parts[0])
		var move: String = parts[1] if parts.size() > 1 else "orbit_high"
		var yaw := float(parts[2]) if parts.size() > 2 else 45.0
		if view.world.location(room_id) == null or not SHOTS.has(move):
			print("capture: skipping %s (no such room or move)" % item)
			continue
		if view.loc.id != room_id:
			view.preview_jump(room_id)
			while view.loc == null or view.loc.id != room_id or view.mode != view.Mode.EXPLORE or view._jumping:
				await get_tree().process_frame
			await get_tree().create_timer(RISE_WAIT).timeout
		for u in view.units:
			if stage._holders.has(u):
				(stage._holders[u] as Node3D).visible = false
		stage.set_highlights({})   # no camp watch tint on the ground
		# Scenery has nothing to see through to: the foreground fade (it ghosts props in front of units and the cursor) is off.
		var fade: Node = stage.active_room.dressing_root.get_node_or_null(^"ForegroundFade")
		if fade != null:
			fade.set_process(false)
			for p: Dictionary in fade._props:
				if is_instance_valid(p["node"]):
					p["node"].set_ghost(false)
		if stage._cam_tween != null:
			stage._cam_tween.kill()
		var keys: Array = SHOTS[move]
		_apply_key(stage, keys[0], yaw)
		await get_tree().process_frame
		var out := "%s_%02d.avi" % [prefix, n]
		_avi = AviWriter.new()
		if not _avi.open(out, SIZE, FPS):
			get_tree().quit(1)
			return
		_recording = true
		_record_loop()
		print("capture: shot %d, %s room %d (%s), %s at yaw %d -> %s" % [n, view.loc.region, room_id, view.loc.scene_path.get_file(), move, int(yaw), out])
		var t := create_tween()
		t.tween_method(func(k: float) -> void: _apply_key(stage, _lerp_key(keys[0], keys[1], k), yaw), 0.0, 1.0, SHOT_TIME) 				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
		await RenderingServer.frame_post_draw   # the last key's frame is in
		_recording = false
		print("capture: %d frames" % _avi.close())
	get_tree().quit()


func _lerp_key(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var out := {}
	for key in a:
		out[key] = lerp(a[key], b[key], k)
	return out


## The camera on one key: the rig over the map point (at the ground's height there), turned and tilted, the camera pulled back.
func _apply_key(stage, key: Dictionary, base_yaw: float) -> void:
	var size: Vector2i = stage._map_size
	var p: Vector2 = key["pos"]
	var cell := Vector2i(roundi(p.x * (size.x - 1)), roundi(p.y * (size.y - 1)))
	var ground: Vector3 = stage.cell_top(cell)
	stage._rig.position = Vector3(p.x * (size.x - 1), ground.y + stage.PIVOT_HEIGHT, p.y * (size.y - 1))
	stage.yaw_degrees = base_yaw + float(key["yaw"])
	stage._rig.rotation_degrees.x = float(key["pitch"])
	stage._distance = float(key["dist"])
	stage.camera.position.z = stage._distance
	stage.camera.fov = float(key["fov"])
	stage._fit_shadows()


func _start_recording() -> bool:
	var shot := get_viewport().get_texture().get_image().get_size()
	if shot != SIZE:
		print("capture: the window is %dx%d, not %dx%d (smaller screen?): frames are scaled" % [shot.x, shot.y, SIZE.x, SIZE.y])
	var out := OS.get_environment("CAPTURE_OUT")
	if out == "":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
		out = ProjectSettings.globalize_path(OUT)
	_avi = AviWriter.new()
	if not _avi.open(out, SIZE, FPS):
		return false
	print("capture: recording to %s" % out)
	_recording = true
	_record_loop()
	return true


## Both HUD layers: the explore HUD (place, gold, hints) and the battle view's (party bar, hotbar, the member's panel).
func _set_hud(on: bool) -> void:
	view.get_node("UI").visible = on
	view.battle_view.get_node("UI").visible = on


## Every piece comes out of its home edge at once: the party bar from the top, the hotbar row from the bottom, the place
## panel from the right; the member's panel grows out from beside its unit as it does in play.
func _slide_hud_in() -> void:
	await get_tree().process_frame   # the layers are laid out again before the homes are read
	var screen := get_viewport().get_visible_rect().size
	var ui: Node = view.battle_view.get_node("UI")
	var pieces := {
		ui.get_node("HUD/TopCenter"): Vector2.UP,
		ui.get_node("HUD/Rows/BottomRow"): Vector2.DOWN,
		view.hud._info_panel: Vector2.RIGHT,
	}
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for piece: Control in pieces:
		var home := piece.position
		var rect := piece.get_global_rect()
		var dir: Vector2 = pieces[piece]
		var out := 0.0
		match dir:
			Vector2.UP: out = rect.end.y
			Vector2.DOWN: out = screen.y - rect.position.y
			Vector2.RIGHT: out = screen.x - rect.position.x
		piece.position = home + dir * (out + HUD_SLIDE_GAP)
		t.tween_property(piece, "position", home, HUD_SLIDE_TIME)
	var panel = ui.get_node("WorldPanels/ActiveUnitPanel")
	if panel.is_active():
		panel.hide_panel()
		panel.show_panel()
	await t.finished


## One frame into the clip after each draw, until the shot ends.
func _record_loop() -> void:
	while _recording:
		await RenderingServer.frame_post_draw
		if _recording:
			_avi.add_frame(get_viewport().get_texture().get_image())
