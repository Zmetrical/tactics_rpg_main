extends Node
## Autoload "RunFlow". Scene switching for the run loop.
## Scene switches (docs/decisions/2026-11-14-scene-build-in.md): a fade through black while the next scene loads in the
## background and builds; nothing sinks or rises (owner, 2026-11-14). Off in headless runs and with BUILD_IN=0.

const ExploreTuning = preload("res://data/run/explore_tuning.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")
const BuildTune = preload("res://data/run/build_in_tuning.gd")
const BuildPlan = preload("res://scripts/run/build_plan.gd")
const SceneBuild = preload("res://scripts/run/scene_build.gd")

const SCENES := {
	"title": "res://scenes/run/title.tscn",
	"map": "res://scenes/run/run_map.tscn",
	"explore": "res://scenes/run/explore.tscn",
	# Exploration overview (read-only board map); run_map_view checks RunState meta "overview".
	"overview": "res://scenes/run/run_map.tscn",
	"battle": "res://scenes/battle.tscn",
	"reward": "res://scenes/run/reward.tscn",
	"campfire": "res://scenes/run/campfire.tscn",
	"shop": "res://scenes/run/shop.tscn",
	"victory": "res://scenes/run/victory.tscn",
	"defeat": "res://scenes/run/defeat.tscn",
}

const COVER_LAYER := 128   # above every scene's UI
const PLAN_TIMEOUT_MS := 90000   # longer than a seed's first island build (about 25 s)

## Eats every input event while a transition runs. Kept as the root's last child, so its _input runs first.
class InputBlock extends Node:
	var active := false
	func _input(_event: InputEvent) -> void:
		if active:
			get_viewport().set_input_as_handled()

var _enabled := BuildTune.enabled()
var _busy := false
var _pending := ""          # a go() asked for during a transition; the latest wins
var _build: SceneBuild = null
var _cover: ColorRect = null
var _note: Label = null
var _block: InputBlock = null

func _ready() -> void:
	if not _enabled:
		return
	_build = SceneBuild.new()
	_build.name = "SceneBuild"
	add_child(_build)
	var layer := CanvasLayer.new()
	layer.name = "Cover"
	layer.layer = COVER_LAYER
	add_child(layer)
	_cover = ColorRect.new()
	_cover.color = Color.BLACK
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_cover)
	_note = Label.new()
	_note.set_anchors_preset(Control.PRESET_FULL_RECT)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_note)
	_block = InputBlock.new()
	_block.name = "InputBlock"
	get_tree().root.add_child.call_deferred(_block)
	# Boot: the main scene (the title) rises; nothing sinks first.
	_busy = true
	_boot.call_deferred()

func go(state_name: String) -> void:
	# Exploration mode replaces the dice board (docs/exploration/exploration_mode.md): every way back to "the map" lands in the exploration scene.
	if state_name == "map" and ExploreTuning.EXPLORE_MODE:
		state_name = "explore"
	if not SCENES.has(state_name):
		push_error("RunFlow.go: unknown state '%s'" % state_name)
		return
	# The live scene may handle it without a scene change (exploration: docs/decisions/2026-11-14-seamless-world.md).
	var live := get_tree().current_scene
	if live != null and live.has_method(&"route") and not _busy and bool(live.call(&"route", state_name)):
		return
	if _enabled and _busy:
		# Runs once the current transition ends. The end of a run is never overwritten: it deletes the run save.
		if _pending != "victory" and _pending != "defeat":
			_pending = state_name
		return
	if state_name == "victory" or state_name == "defeat":
		RunSave.delete()   # the run is over: no Continue
	if state_name == "victory" or state_name == "defeat":
		Sound.set_music(&"")
		Sound.set_ambience(&"")
	elif state_name != "battle":   # a battle starts its own music
		Sound.set_music(&"explore")
	if not _enabled:
		get_tree().change_scene_to_file(SCENES[state_name])
		return
	_transition(SCENES[state_name])

## A scene change by path, for the preview tools: through the same transition as go(), which is what lifts exploration's fade.
func to_scene(path: String) -> void:
	if not _enabled:
		get_tree().change_scene_to_file(path)
	elif not _busy:
		_transition(path)

## A line on the black cover (e.g. the island being built on a seed's first visit). "" hides it.
func cover_note(text: String) -> void:
	if _note != null:
		_note.text = text

# --- Transition --------------------------------------------------------------

func _transition(path: String) -> void:
	_busy = true
	_set_blocked(true)
	ResourceLoader.load_threaded_request(path)
	# A scene switch is a plain fade through black (owner, 2026-11-14): nothing sinks or rises, world or UI. Room changes inside
	# exploration keep their own motion (explore_view crossings and jumps use SceneBuild directly).
	await _fade_cover(1.0)
	var status := ResourceLoader.load_threaded_get_status(path)
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		status = ResourceLoader.load_threaded_get_status(path)
	var err := ERR_CANT_OPEN
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		var packed := ResourceLoader.load_threaded_get(path) as PackedScene
		if packed != null:
			err = get_tree().change_scene_to_packed(packed)
	if err != OK:
		push_error("RunFlow: background load of %s failed (%d); loading it directly" % [path, status])
		err = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("RunFlow: could not change to %s (%s)" % [path, error_string(err)])
		_end_transition()   # never leave the player on a black screen with input off
		return
	await get_tree().scene_changed
	await _rise_current()

func _boot() -> void:
	_set_blocked(true)
	_cover.color.a = 1.0
	await get_tree().process_frame
	await _rise_current()

## The new scene is in: wait until it is built (a scene may still be building behind the cover), then fade in.
func _rise_current() -> void:
	_set_blocked(true)
	var scene := get_tree().current_scene
	if scene != null:
		await _plan_of(scene)   # its plan is ready when it is built: only the waiting is used now
	cover_note("")
	await _fade_cover(0.0)
	_end_transition()

func _end_transition() -> void:
	_fade_cover(0.0)
	cover_note("")
	_set_blocked(false)
	_busy = false
	if _pending != "":
		var next := _pending
		_pending = ""
		go(next)

## A scene's plan. A scene that never answers (an error broke its build) gets an empty plan after PLAN_TIMEOUT, so the
## transition still ends and input comes back.
func _plan_of(scene: Node) -> BuildPlan:
	if not scene.has_method(&"build_in_plan"):
		return SceneBuild.default_plan(scene)
	var box := {"done": false, "plan": null}
	var ask := func() -> void:
		box["plan"] = await scene.call(&"build_in_plan")
		box["done"] = true
	ask.call()
	var start := Time.get_ticks_msec()
	while not box["done"] and is_instance_valid(scene) and Time.get_ticks_msec() - start < PLAN_TIMEOUT_MS:
		await get_tree().process_frame
	if not box["done"]:
		push_error("RunFlow: %s gave no build-in plan in %d s; showing it as it stands" % [scene.name, PLAN_TIMEOUT_MS / 1000])
	return box["plan"] if box["plan"] is BuildPlan else BuildPlan.new()

func _fade_cover(to: float) -> void:
	var t := create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_property(_cover, "color:a", to, BuildTune.COVER_TIME)
	await t.finished

func _set_blocked(on: bool) -> void:
	if _block == null or not is_instance_valid(_block):
		return
	_block.active = on
	if _block.is_inside_tree():
		_block.get_parent().move_child(_block, -1)   # after the new scene, so its _input runs first
