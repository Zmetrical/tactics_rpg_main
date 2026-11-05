extends Node
## Autoload "Sound". The buses, a pool of SFX players, the music and ambience players, and saved volumes.
##
## Gameplay never names a file: it plays a cue (SoundCatalog.SFX) or picks a track. A file that is missing
## warns once and the game plays on. Scripts that -s tests load (battle.gd, combat_director.gd) must not name
## this autoload; they emit signals and battle_view.gd connects them here.
## Uses its own rng: it must never touch RunState.rng or a battle's rng, or seeds would stop repeating.

const SoundCatalog = preload("res://scripts/audio/sound_catalog.gd")
const SoundSettings = preload("res://scripts/audio/sound_settings.gd")
const SoundPanel = preload("res://ui/shared/sound_panel.gd")

const POOL_SIZE := 12
const COOLDOWN_MSEC := 50          # a burst hitting six units in a frame plays one hit, not six
const PITCH_SPREAD := 0.05
const UI_CUES: Array[StringName] = [&"ui_click", &"ui_hover", &"ui_back", &"ui_error", &"ui_equip", &"ui_pickup", &"ui_gold", &"ui_turn"]
## On the UI bus like the cues above, but they vary in pitch: they repeat on every attack.
const CARD_CUES: Array[StringName] = [&"card_deal", &"card_return", &"card_spend", &"energy_gain", &"ap_tick", &"text_blip", &"dice_land"]
## A button with one of these labels sounds like going back, not like a click.
const BACK_LABELS: Array[String] = ["back", "close", "cancel", "leave"]
const FADE_TIME := 0.8
const SILENT := 0.0001             # volume_linear at the bottom of a fade (0 would be -inf dB)
const MUTE_BELOW := 0.001
const LIMITER_CEILING_DB := -0.3   # overlapping hits peak near 0 dB on their own
const BUSES := {"master": "Master", "music": "Music", "sfx": "SFX", "ui": "UI", "ambience": "Ambience"}

signal cue_played(cue: StringName)

## Set before this node enters the tree to keep volumes somewhere else (tests).
var settings_path := SoundSettings.PATH
var streams := {}                  # cue -> Array of AudioStream
var music_streams := {}            # id -> AudioStream
var ambience_streams := {}         # id -> AudioStream
var music_players := {}            # id -> AudioStreamPlayer; each keeps its position while paused
var ambience_players := {}         # id -> AudioStreamPlayer
var current_music: StringName = &""
var current_ambience: StringName = &""

var _volumes := {}
var _pool: Array[AudioStreamPlayer] = []
var _last_played := {}             # cue -> Time.get_ticks_msec()
var _warned := {}
var _rng := RandomNumberGenerator.new()
var _music_tween: Tween
var _ambience_tween: Tween
var _panel: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_ensure_buses()
	_load_catalog()
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_volumes = SoundSettings.load_volumes(settings_path)
	for key: String in BUSES:
		_apply_volume(key)
	get_tree().node_added.connect(_on_node_added)
	set_music(&"explore")

func _ensure_buses() -> void:
	for bus_name: String in ["Music", "SFX", "UI", "Ambience"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus_name)
			AudioServer.set_bus_send(i, "Master")
	var master := AudioServer.get_bus_index("Master")
	for i in AudioServer.get_bus_effect_count(master):
		if AudioServer.get_bus_effect(master, i) is AudioEffectHardLimiter:
			return
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = LIMITER_CEILING_DB
	AudioServer.add_bus_effect(master, limiter)

func _load_catalog() -> void:
	for cue: StringName in SoundCatalog.SFX:
		var list: Array = []
		for path: String in SoundCatalog.SFX[cue]:
			if ResourceLoader.exists(path):
				list.append(load(path))
		streams[cue] = list
	for id: StringName in SoundCatalog.MUSIC:
		if ResourceLoader.exists(SoundCatalog.MUSIC[id]):
			music_streams[id] = load(SoundCatalog.MUSIC[id])
	for id: StringName in SoundCatalog.AMBIENCE:
		if ResourceLoader.exists(SoundCatalog.AMBIENCE[id]):
			ambience_streams[id] = load(SoundCatalog.AMBIENCE[id])

## False when the cue has no file, played under COOLDOWN_MSEC ago, or every pool player is busy.
func play(cue: StringName, pitch := 0.0) -> bool:
	var list: Array = streams.get(cue, [])
	if list.is_empty():
		_warn_once(cue)
		return false
	var now := Time.get_ticks_msec()
	if _last_played.has(cue) and now - int(_last_played[cue]) < COOLDOWN_MSEC:
		return false
	for p in _pool:
		if not p.playing:
			var is_ui := UI_CUES.has(cue)
			p.stream = list[_rng.randi() % list.size()]
			p.bus = "UI" if is_ui or CARD_CUES.has(cue) else "SFX"
			p.volume_db = SoundCatalog.GAIN_DB.get(cue, 0.0)
			p.pitch_scale = pitch if pitch > 0.0 else (1.0 if is_ui else _rng.randf_range(1.0 - PITCH_SPREAD, 1.0 + PITCH_SPREAD))
			p.play()
			_last_played[cue] = now
			cue_played.emit(cue)
			return true
	return false

## True if the track changed. &"" fades to silence. A track picks up where it was last paused.
func set_music(id: StringName) -> bool:
	if id == current_music:
		return false
	current_music = id
	if id != &"" and not music_streams.has(id):
		_warn_once(id)
	if _music_tween != null:
		_music_tween.kill()
	_music_tween = _crossfade(music_players, music_streams, id, "Music")
	return true

## True if the ambience changed. &"" or an id with no file stops it.
func set_ambience(id: StringName) -> bool:
	if not ambience_streams.has(id):
		if SoundCatalog.AMBIENCE.has(id):
			_warn_once(id)
		id = &""
	if id == current_ambience:
		return false
	current_ambience = id
	if _ambience_tween != null:
		_ambience_tween.kill()
	_ambience_tween = _crossfade(ambience_players, ambience_streams, id, "Ambience")
	return true

## `bus_key` is a SoundSettings.DEFAULTS key. Applies and saves.
func set_volume(bus_key: String, linear: float) -> void:
	if not BUSES.has(bus_key):
		return
	_volumes[bus_key] = clampf(linear, 0.0, 1.0)
	_apply_volume(bus_key)
	SoundSettings.save_volumes(_volumes, settings_path)

func get_volume(bus_key: String) -> float:
	return float(_volumes.get(bus_key, SoundSettings.DEFAULTS.get(bus_key, 1.0)))

## Shows or hides the sliders (ui/shared/sound_panel.gd). F10 does this on any screen.
func panel_open() -> bool:
	return _panel != null and _panel.visible

func toggle_panel() -> void:
	if _panel == null:
		_panel = SoundPanel.new()
		_panel.name = "SoundPanel"
		add_child(_panel)
		_panel.setup(self)
		return
	_panel.visible = not _panel.visible

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10:
		toggle_panel()
		get_viewport().set_input_as_handled()

func _apply_volume(bus_key: String) -> void:
	var bus := AudioServer.get_bus_index(BUSES[bus_key])
	var v := float(_volumes[bus_key])
	AudioServer.set_bus_mute(bus, v < MUTE_BELOW)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(v, MUTE_BELOW)))

## Fades `id` in and every other player out, in real time: a kill's slow motion must not stall it.
## Every player is targeted, so a fade interrupted by the next one leaves nothing half loud.
func _crossfade(players: Dictionary, stream_map: Dictionary, id: StringName, bus: String) -> Tween:
	if stream_map.has(id) and not players.has(id):
		var p := AudioStreamPlayer.new()
		p.bus = bus
		p.stream = stream_map[id]
		p.volume_linear = SILENT
		add_child(p)
		players[id] = p
	var tween := create_tween().set_ignore_time_scale(true).set_parallel(true)
	tween.tween_interval(FADE_TIME)
	for key: StringName in players:
		var p: AudioStreamPlayer = players[key]
		if key == id:
			if p.playing:
				p.stream_paused = false
			else:
				p.play()
			tween.tween_property(p, "volume_linear", 1.0, FADE_TIME)
		else:
			tween.tween_property(p, "volume_linear", SILENT, FADE_TIME)
	tween.chain().tween_callback(func() -> void:
		for key: StringName in players:
			if key != id:
				players[key].stream_paused = true)
	return tween

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		var b := node as BaseButton
		# A button that re-enters the tree comes through here again.
		var click := _on_button_pressed.bind(b)
		if not b.pressed.is_connected(click):
			b.pressed.connect(click)
			b.mouse_entered.connect(_on_button_hovered.bind(b))

func _on_button_pressed(b: BaseButton) -> void:
	var label := (b as Button).text.strip_edges().to_lower() if b is Button else ""
	play(&"ui_back" if BACK_LABELS.has(label) else &"ui_click")

func _on_button_hovered(b: BaseButton) -> void:
	if not b.disabled:
		play(&"ui_hover")

func _warn_once(id: StringName) -> void:
	if not _warned.has(id):
		_warned[id] = true
		push_warning("Sound: no file for '%s' (scripts/audio/sound_catalog.gd)" % id)
