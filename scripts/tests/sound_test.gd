extends SceneTree
## godot --headless --path . -s res://scripts/tests/sound_test.gd  (roadmap Phase 2). Expect FAILS 0.
## Never touches user://settings.cfg or the run save: volumes go to TEST_CFG.
const Ability = preload("res://scripts/battle/ability.gd")
const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const SoundScript = preload("res://scripts/audio/sound.gd")
const SoundCatalog = preload("res://scripts/audio/sound_catalog.gd")
const SoundSettings = preload("res://scripts/audio/sound_settings.gd")

const TEST_CFG := "user://sound_test.cfg"
## Cues allowed to have no file yet.
const AWAITING_FILES: Array[StringName] = []

var fails := 0
var played: Array[StringName] = []

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _initialize() -> void:
	_run()

func _run() -> void:
	await process_frame   # root is not in the tree until the first frame
	_test_settings()
	var s = SoundScript.new()
	s.settings_path = TEST_CFG
	root.add_child(s)
	s.cue_played.connect(func(cue: StringName) -> void: played.append(cue))
	_test_buses(s)
	_test_missing(s)
	_test_cooldown(s)
	_test_pool(s)
	await _test_music(s)
	_test_ambience(s)
	_test_volume(s)
	await _test_late_button(s)
	_test_combat_cues()
	_test_windup_cues()
	_test_panel(s)
	_test_catalog()
	DirAccess.remove_absolute(TEST_CFG)
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

## One second of silence.
func _wav() -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 44100
	var data := PackedByteArray()
	data.resize(88200)
	w.data = data
	return w

func _test_settings() -> void:
	var f := FileAccess.open(TEST_CFG, FileAccess.WRITE)
	f.store_string("%%% not a config [[[")
	f.close()
	_check("corrupt_settings_fall_back: garbage loads defaults", SoundSettings.load_volumes(TEST_CFG) == SoundSettings.DEFAULTS)
	SoundSettings.save_volumes({"master": 5.0, "music": 0.25, "sfx": -1.0}, TEST_CFG)
	var v: Dictionary = SoundSettings.load_volumes(TEST_CFG)
	_check("corrupt_settings_fall_back: high value clamps to 1", is_equal_approx(v["master"], 1.0))
	_check("corrupt_settings_fall_back: low value clamps to 0", is_equal_approx(v["sfx"], 0.0))
	_check("settings round-trip", is_equal_approx(v["music"], 0.25))
	DirAccess.remove_absolute(TEST_CFG)
	_check("no file loads defaults", SoundSettings.load_volumes(TEST_CFG) == SoundSettings.DEFAULTS)

func _test_buses(_s) -> void:
	_check("buses_exist: Music", AudioServer.get_bus_index("Music") >= 0)
	_check("buses_exist: SFX", AudioServer.get_bus_index("SFX") >= 0)
	_check("buses_exist: UI", AudioServer.get_bus_index("UI") >= 0)
	_check("buses_exist: Ambience", AudioServer.get_bus_index("Ambience") >= 0)
	var master := AudioServer.get_bus_index("Master")
	_check("master_has_one_limiter", AudioServer.get_bus_effect_count(master) == 1 and AudioServer.get_bus_effect(master, 0) is AudioEffectHardLimiter)

func _test_missing(s) -> void:
	_check("missing_stream_warns_not_crashes: first", s.play(&"no_such_cue") == false)
	_check("missing_stream_warns_not_crashes: second", s.play(&"no_such_cue") == false)

func _test_cooldown(s) -> void:
	s.streams[&"hit"] = [_wav()]
	s.streams[&"miss"] = [_wav()]
	played.clear()
	for i in 6:
		s.play(&"hit")
	_check("same_cue_within_cooldown_is_dropped: one hit from six", played.count(&"hit") == 1)
	s.play(&"miss")
	_check("same_cue_within_cooldown_is_dropped: other cue still plays", played.count(&"miss") == 1)

func _test_pool(s) -> void:
	played.clear()
	for i in 30:
		var cue := StringName("pool_%d" % i)
		s.streams[cue] = [_wav()]
		s.play(cue)
	_check("pool_full_drops_without_error: at most POOL_SIZE", played.size() <= SoundScript.POOL_SIZE and played.size() > 0)

func _test_music(s) -> void:
	s.music_streams[&"explore"] = _wav()
	s.music_streams[&"combat"] = _wav()
	s.set_music(&"")
	_check("set_music_same_id_is_no_change: new id", s.set_music(&"explore") == true)
	_check("set_music_same_id_is_no_change: same id", s.set_music(&"explore") == false)
	await create_timer(0.1, true, false, true).timeout
	Engine.time_scale = 0.04
	_check("set_music_same_id_is_no_change: other id", s.set_music(&"combat") == true)
	_check("set_music_same_id_is_no_change: current", s.current_music == &"combat")
	await create_timer(1.2, true, false, true).timeout
	Engine.time_scale = 1.0
	_check("crossfade_ignores_time_scale: combat full", absf(s.music_players[&"combat"].volume_linear - 1.0) < 0.01)
	_check("crossfade_ignores_time_scale: explore paused", s.music_players[&"explore"].stream_paused)

func _test_ambience(s) -> void:
	s.ambience_streams[&"forest"] = _wav()
	_check("set_ambience known id", s.set_ambience(&"forest") == true and s.current_ambience == &"forest")
	s.set_ambience(&"swamp")
	_check("unknown_ambience_stops", s.current_ambience == &"")

func _test_volume(s) -> void:
	var bus := AudioServer.get_bus_index("Music")
	s.set_volume("music", 0.0)
	_check("slider_zero_mutes: muted", AudioServer.is_bus_mute(bus))
	s.set_volume("music", 0.5)
	_check("slider_zero_mutes: unmuted", not AudioServer.is_bus_mute(bus))
	_check("slider_zero_mutes: volume", absf(AudioServer.get_bus_volume_db(bus) - linear_to_db(0.5)) < 0.01)
	_check("set_volume saves", is_equal_approx(SoundSettings.load_volumes(TEST_CFG)["music"], 0.5))

func _test_late_button(s) -> void:
	s.streams[&"ui_click"] = [_wav()]
	s.streams[&"ui_back"] = [_wav()]
	s.streams[&"ui_hover"] = [_wav()]
	played.clear()
	var b := Button.new()
	root.add_child(b)
	b.pressed.emit()
	_check("late_button_clicks: click plays", played.has(&"ui_click"))
	var wired := b.pressed.get_connections().size()
	root.remove_child(b)
	root.add_child(b)
	_check("late_button_clicks: re-entering the tree does not wire twice", b.pressed.get_connections().size() == wired)
	played.clear()
	await create_timer(0.3, true, false, true).timeout
	b.pressed.emit()
	_check("late_button_clicks: re-entered button still plays", played.count(&"ui_click") == 1)
	var ui_player: AudioStreamPlayer = s._pool.filter(func(p: AudioStreamPlayer) -> bool: return p.playing and p.stream == s.streams[&"ui_click"][0])[0]
	_check("ui_cues_use_ui_bus", ui_player.bus == &"UI")
	b.text = "Close"
	played.clear()
	b.pressed.emit()
	_check("back_labels_sound_like_back", played == [&"ui_back"])
	played.clear()
	b.disabled = true
	b.mouse_entered.emit()
	_check("disabled_button_hover_is_silent", played.is_empty())
	b.disabled = false
	b.mouse_entered.emit()
	_check("button_hover_plays", played == [&"ui_hover"])
	b.free()
	await process_frame
	_check("late_button_clicks: freed without error", true)

func _test_panel(s) -> void:
	s.set_volume("sfx", 0.35)
	s.toggle_panel()
	var panel = s.get_node_or_null("SoundPanel")
	_check("panel_sliders_set_volumes: opens", panel != null and panel.visible)
	if panel == null:
		return
	var music: HSlider = panel.find_child("Music", true, false)
	var sfx: HSlider = panel.find_child("SFX", true, false)
	_check("panel_sliders_set_volumes: all sliders", panel.find_child("Master", true, false) is HSlider and music != null and sfx != null)
	_check("panel_sliders_set_volumes: opens on saved value", is_equal_approx(sfx.value, 0.35))
	music.value = 0.5
	_check("panel_sliders_set_volumes: sets bus", absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) - linear_to_db(0.5)) < 0.01)
	_check("panel_sliders_set_volumes: saves", is_equal_approx(SoundSettings.load_volumes(TEST_CFG)["music"], 0.5))
	s.toggle_panel()
	_check("panel_sliders_set_volumes: closes", not panel.visible)

func _test_catalog() -> void:
	for cue: StringName in SoundCatalog.SFX:
		var paths: Array = SoundCatalog.SFX[cue]
		if AWAITING_FILES.has(cue):
			print("note  %s still has no file " % cue)
		else:
			_check("catalog_files_exist: %s has a file" % cue, not paths.is_empty())
		for path: String in paths:
			_check("catalog_files_exist: %s" % path, ResourceLoader.exists(path))
	for tracks: Dictionary in [SoundCatalog.MUSIC, SoundCatalog.AMBIENCE]:
		for id: StringName in tracks:
			var path: String = tracks[id]
			_check("catalog_files_exist: %s" % path, ResourceLoader.exists(path))
			var stream: AudioStream = load(path)
			var loops: bool = stream.loop_mode != AudioStreamWAV.LOOP_DISABLED if stream is AudioStreamWAV else stream.loop
			_check("catalog tracks loop: %s" % path, loops)

func _ability(magic: bool, range_tiles := 1, radius := 0) -> Ability:
	var a := Ability.new()
	a.roll = Ability.Roll.ATTACK
	a.stat = Ability.Stat.INT if magic else Ability.Stat.STR
	a.range_tiles = range_tiles
	a.area_radius = radius
	return a

func _result(side: int, amount: int, info: Dictionary, died := false) -> Dictionary:
	var u := Unit.new(load("res://data/units/fighter.tres"), side, Vector2i.ZERO)
	return {"unit": u, "amount": amount, "info": info, "died": died, "hp_after": 1, "report": {}}

func _cues(label: String, r: Dictionary, magic: bool, want: Array, weapon: int = Weapons.Type.NONE, range_tiles := 1) -> void:
	var got: Array = Array(CombatDirector.sound_cues(r, _ability(magic, range_tiles), weapon))
	_check("combat_cues_match_results: %s (%s)" % [label, got], got == want)

func _test_combat_cues() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	var hit := {"hit": true, "crit": false}
	var crit := {"hit": true, "crit": true}
	var miss := {"hit": false, "crit": false}
	_cues("hit", _result(E, 5, hit), false, [&"hit"])
	_cues("crit", _result(E, 9, crit), false, [&"crit"])
	_cues("miss", _result(E, 0, miss), false, [&"miss"])
	_cues("saved, no damage", _result(E, 0, {"success": true}), false, [&"miss"])
	_cues("failed save", _result(E, 4, {"success": false}), false, [&"hit"])
	_cues("no roll", _result(E, 4, {}), false, [&"hit"])
	_cues("kill", _result(E, 5, hit, true), false, [&"crit", &"kill"])
	_cues("crit kill", _result(E, 9, crit, true), false, [&"crit", &"kill"])
	_cues("ally hit", _result(P, 5, hit), false, [&"hit"])
	_cues("ally killed", _result(P, 5, hit, true), false, [&"crit", &"kill"])
	_cues("ally missed", _result(P, 0, miss), false, [&"miss"])
	_cues("spell hit", _result(E, 5, hit), true, [&"hit", &"spell_impact"])
	_cues("spell miss", _result(E, 0, miss), true, [&"miss"])
	_cues("sword hit", _result(E, 5, hit), false, [&"impact_blade", &"hit"], Weapons.Type.SWORD)
	_cues("dagger hit", _result(E, 5, hit), false, [&"impact_blade", &"hit"], Weapons.Type.DAGGER)
	_cues("axe crit", _result(E, 9, crit), false, [&"impact_axe", &"crit"], Weapons.Type.AXE)
	_cues("mace kill", _result(E, 5, hit, true), false, [&"impact_blunt", &"crit", &"kill"], Weapons.Type.MACE)
	_cues("spear hit", _result(E, 5, hit), false, [&"impact_spear", &"hit"], Weapons.Type.SPEAR)
	_cues("sword miss", _result(E, 0, miss), false, [&"miss"], Weapons.Type.SWORD)
	_cues("arrow hit", _result(E, 5, hit), false, [&"impact_arrow", &"hit"], Weapons.Type.BOW, 6)
	_cues("staff spell", _result(E, 5, hit), true, [&"hit", &"spell_impact"], Weapons.Type.STAFF)

func _test_windup_cues() -> void:
	_check("windup_cues_match_kinds: melee", CombatDirector.windup_cue(_ability(false)) == &"swing")
	_check("windup_cues_match_kinds: bow", CombatDirector.windup_cue(_ability(false, 6)) == &"arrow_release")
	_check("windup_cues_match_kinds: bolt", CombatDirector.windup_cue(_ability(true, 6)) == &"spell_cast")
	_check("windup_cues_match_kinds: burst", CombatDirector.windup_cue(_ability(true, 6, 2)) == &"spell_cast")
	_check("windup_cues_match_weapons: sword", CombatDirector.windup_cue(_ability(false), Weapons.Type.SWORD) == &"swing_blade")
	_check("windup_cues_match_weapons: axe", CombatDirector.windup_cue(_ability(false), Weapons.Type.AXE) == &"swing_heavy")
	_check("windup_cues_match_weapons: spear", CombatDirector.windup_cue(_ability(false), Weapons.Type.SPEAR) == &"swing_spear")
	_check("windup_cues_match_weapons: crossbow", CombatDirector.windup_cue(_ability(false, 6), Weapons.Type.CROSSBOW) == &"crossbow_release")
	_check("windup_cues_match_weapons: bow in melee", CombatDirector.windup_cue(_ability(false), Weapons.Type.BOW) == &"swing")
	for cues: Dictionary in [CombatDirector.SWING_CUES, CombatDirector.IMPACT_CUES]:
		for type: int in cues:
			_check("weapon_cues_are_in_catalog: %s" % cues[type], SoundCatalog.SFX.has(cues[type]))
