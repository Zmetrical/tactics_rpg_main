# Phase 2 Sound Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task (the owner's chosen method for building from a plan). Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add combat, footstep, UI and spell sounds, region ambience, two music tracks and volume sliders, so a fight is readable with your eyes closed.

**Architecture:** One autoload, `Sound`, owns the buses, an SFX pool, the music and ambience players and the slider panel. The combat director stays free of the autoload: it decides cues in pure static helpers and emits `sound_cue`, and `battle_view.gd` connects that signal to `Sound.play`. Every sound file is listed in one catalog and can be swapped without touching code.

**Tech Stack:** Godot 4.7.2, GDScript, GL Compatibility. Headless `extends SceneTree` tests with `_check` and `FAILS n`.

**Spec:** `docs/decisions/2026-11-02-sound.md`, and Phase 2 in `docs/roadmap.md`.

**Pattern:** A plain autoload with signals up from gameplay. Rejected: an EventBus, because only one listener exists and `battle_view.gd` already wires the director's signals. Rejected: `AudioStreamInteractive` for music, because it needs authored transitions and the tracks are placeholders; two looping players with a crossfade resume each track where it left off.

## Global Constraints

- Sources are CC0 only. Each download is asked first, naming the file, source and size. Every file is listed in `audio/CREDITS.md`.
- Tone: grounded medieval, folk and acoustic music, physical sounds, exaggerated punchy hits. The owner judges by ear.
- Volume lives in `user://settings.cfg`. Never read, write or delete `run_save.dat`. Do not run the explore scene or `EXPLORE_AUTOFIGHT` unless the owner asks; both write the save. If either runs, checksum the save before and after.
- `Sound` uses its own `RandomNumberGenerator`. It never touches `RunState.rng` or a battle's `rng`, so seeds keep producing the same runs.
- Scripts loaded by `-s` tests (`battle.gd`, `combat_director.gd`, `rules.gd`) must not name the `Sound` autoload, because autoloads don't compile under `-s`.
- Commit message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing is pushed.
- Test command: `"D:\Programs\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . -s scripts/tools/sound_test.gd`. Passing prints `FAILS 0`.

## Review Focus

1. A sound file is missing or not yet downloaded: the game plays on, with one warning per cue. Test: `missing_stream_warns_not_crashes`.
2. A burst spell hits six units in one frame: one hit sound, not six stacked. Test: `same_cue_within_cooldown_is_dropped`.
3. A kill's slow motion (`Engine.time_scale` 0.04 to 0.25) lands during a crossfade: the fade still finishes on time. Test: `crossfade_ignores_time_scale`.
4. `settings.cfg` is corrupt or holds out-of-range values: defaults or clamped values load, with no error. Test: `corrupt_settings_fall_back`.
5. Buttons are added after startup or freed: new ones click, freed ones cause no errors. Test: `late_button_clicks`.

---

### Task 1: Settings and the Sound autoload

**Files:**
- Create: `scripts/audio/sound_catalog.gd`, `scripts/audio/sound_settings.gd`, `scripts/audio/sound.gd`, `scripts/tools/sound_test.gd`, `audio/CREDITS.md`
- Modify: `project.godot` (autoload `Sound="*res://scripts/audio/sound.gd"`)

**Interfaces:**
- Produces, `SoundCatalog` (`extends RefCounted`): `const SFX: Dictionary` of cue to `Array` of `res://audio/sfx/...` paths; `const MUSIC` with keys `&"explore"`, `&"combat"`; `const AMBIENCE` with keys `&"plains"`, `&"forest"`, `&"ridge"`.
- Cues: `swing`, `arrow_release`, `spell_charge`, `spell_cast`, `spell_impact`, `spell_fizzle`, `hit`, `crit`, `miss`, `kill`, `hurt_ally`, `footstep`, `ui_click`, `ui_hover`.
- Produces, `SoundSettings`: `const PATH := "user://settings.cfg"`; `const DEFAULTS := {"master": 1.0, "music": 0.7, "sfx": 1.0}`; `static func load_volumes(path := PATH) -> Dictionary`; `static func save_volumes(volumes: Dictionary, path := PATH) -> void`.
- Produces, `Sound`:
  - `signal cue_played(cue: StringName)`
  - `var streams: Dictionary`, `var music_streams: Dictionary`, `var ambience_streams: Dictionary`, loaded from the catalog in `_ready`, skipping missing files
  - `var current_music: StringName`, `var current_ambience: StringName`
  - `func play(cue: StringName) -> bool`
  - `func set_music(id: StringName) -> bool` (true if it changed; `&""` fades to silence)
  - `func set_ambience(id: StringName) -> bool` (unknown id or `&""` stops ambience)
  - `func set_volume(bus_key: String, linear: float) -> void` (`bus_key` is a `DEFAULTS` key; applies and saves)
  - `func toggle_panel() -> void` (Task 4 fills this in; until then it does nothing)

- [ ] **Step 1: Write the failing tests in `scripts/tools/sound_test.gd`**

The test preloads `sound.gd`, adds an instance to `root`, and injects `AudioStreamWAV.new()` into `streams` and `music_streams`. Settings tests use `user://sound_test.cfg` and delete it afterwards. `Sound` needs a way to skip saving to the real path in tests: give it `var settings_path := SoundSettings.PATH`, and set that before `add_child`.

- `missing_stream_warns_not_crashes`: `play(&"no_such_cue")` returns false; a second call also returns false.
- `same_cue_within_cooldown_is_dropped`: six `play(&"hit")` in one frame emit `cue_played` once. A different cue in that frame still plays.
- `pool_full_drops_without_error`: 30 different injected cues in one frame play at most `POOL_SIZE` (12).
- `set_music_same_id_is_no_change`: `set_music(&"explore")` is true, then false for the same id; `set_music(&"combat")` is true and `current_music == &"combat"`.
- `crossfade_ignores_time_scale`: with `Engine.time_scale = 0.04`, `set_music(&"combat")`, then wait 1.2 real seconds with `create_timer(1.2, true, false, true)`. The combat player's `volume_linear` is about 1 and the explore player is paused. Reset `time_scale` to 1.0.
- `unknown_ambience_stops`: `set_ambience(&"swamp")` leaves `current_ambience == &""`.
- `buses_exist`: `AudioServer.get_bus_index("Music")` and `"SFX"` are both >= 0.
- `slider_zero_mutes`: `set_volume("music", 0.0)` mutes the Music bus; `set_volume("music", 0.5)` unmutes it, with volume about `linear_to_db(0.5)`.
- `corrupt_settings_fall_back`: a file of garbage text loads as `DEFAULTS`; `master=5.0` loads as 1.0; `sfx=-1.0` loads as 0.0; a save and load round-trips.
- `late_button_clicks`: add a `Button` to `root`, emit `pressed`, and expect `cue_played(&"ui_click")`. Free it, then wait a frame with no errors.

- [ ] **Step 2: Run the test to verify it fails**

Run the test command. Expected: script error, because `sound.gd` does not exist.

- [ ] **Step 3: Implement `sound_catalog.gd`, `sound_settings.gd`, `sound.gd`**

- Create the `Music` and `SFX` buses in code when missing, both sending to `Master`. Ambience players use the `SFX` bus, so there are three sliders.
- `process_mode = PROCESS_MODE_ALWAYS`.
- Pool of 12 `AudioStreamPlayer` on `SFX`, built in `_ready`. A cue picks a random stream from its list, with pitch 0.95 to 1.05 from Sound's own `RandomNumberGenerator`, except UI cues at pitch 1.0.
- Cooldown: 50 ms per cue, read from `Time.get_ticks_msec()`.
- One looping player per music track, and each keeps its position: the outgoing track pauses at the end of its fade and resumes on return. Fade 0.8 s, on a tween with `set_ignore_time_scale(true)`.
- Connect `get_tree().node_added`: each `BaseButton` connects `pressed` to `ui_click` and `mouse_entered` to `ui_hover`.
- In `_ready`, apply saved volumes, then `set_music(&"explore")`.
- Missing file: `push_warning` once per cue or track, then carry on.

Create `audio/CREDITS.md` with a header and columns: file, source URL, licence, date.

- [ ] **Step 4: Run the test to verify it passes**

Expected: `FAILS 0`.

- [ ] **Step 5: Commit**

```bash
git add scripts/audio audio/CREDITS.md scripts/tools/sound_test.gd project.godot CLAUDE.md docs/roadmap.md docs/decisions/2026-11-02-sound.md docs/superpowers/plans/2026-11-02-phase-2-sound.md
git commit -m "Add the Sound autoload: buses, SFX pool, music, ambience and saved volumes"
```

### Task 2: Combat cues

**Files:**
- Modify: `scripts/battle/combat_director.gd`, `scripts/battle/battle_view.gd`
- Test: `scripts/tools/sound_test.gd`

**Interfaces:**
- Consumes: `Sound.play`, `Sound.set_music`, `Sound.set_ambience`.
- Produces, in `combat_director.gd`:
  - `signal sound_cue(cue: StringName)`
  - `static func sound_cues(result: Dictionary, ability: Ability) -> Array[StringName]`
  - `static func windup_cue(ability: Ability) -> StringName`

- [ ] **Step 1: Write the failing tests**

`combat_cues_match_results`, on an enemy victim unless stated, with a physical ability unless stated:

| Result | Expected cues |
|---|---|
| `hit:true, crit:false`, amount 5 | `[hit]` |
| `hit:true, crit:true`, amount 9 | `[crit]` |
| `hit:false`, amount 0 | `[miss]` |
| `success:true`, amount 0 | `[miss]` |
| `success:false`, amount 4 | `[hit]` |
| no roll info, amount 4 | `[hit]` |
| `died:true`, amount 5 | `[kill]` |
| `died:true`, `crit:true`, amount 9 | `[kill]` |
| player victim, amount 5 | `[hit, hurt_ally]` |
| player victim, `died:true`, amount 5 | `[kill, hurt_ally]` |
| player victim, `hit:false`, amount 0 | `[miss]` |
| magic ability, `hit:true`, amount 5 | `[hit, spell_impact]` |
| magic ability, `hit:false`, amount 0 | `[miss]` |

`windup_cues_match_kinds`: melee gives `swing`; ranged weapon gives `arrow_release`; bolt and burst give `spell_cast`.

- [ ] **Step 2: Run the test to verify it fails**

Expected: failure, because `sound_cues` does not exist.

- [ ] **Step 3: Implement the helpers and emit the signal**

Beside the other pure helpers, build `sound_cues` on `describe_result`, `landed` and `is_magic`. Build `windup_cue` on `classify`. Emit `sound_cue`:
- for each cue of `sound_cues(r, ctx["ability"])` at the top of `_impact_visuals`, so sound lands with the visual, not when the rules resolve;
- `windup_cue(ability)` in `_play_action` just before the `match kind:`;
- `spell_fizzle` in `_play_fizzle`, after the settle wait.

In `battle_view._start_battle`, after `director.setup`:
- connect `director.sound_cue` to `Sound.play`;
- connect `battle.unit_stepped` to play `footstep`;
- connect `battle.cast_started` to play `spell_charge`;
- call `Sound.set_music(&"combat")`.

In the non-external branch of `battle_view._ready`, call `Sound.set_ambience(StringName(biome_folder))`.

- [ ] **Step 4: Run the tests**

Run `sound_test.gd`, `honest_rules_test.gd` and `rival_unit_test.gd`. Expected: `FAILS 0` for each, which also proves `combat_director.gd` still compiles under `-s`.

- [ ] **Step 5: Commit**

```bash
git add scripts/battle/combat_director.gd scripts/battle/battle_view.gd scripts/tools/sound_test.gd
git commit -m "Play combat sounds in step with each impact"
```

### Task 3: Exploring and scene changes

**Files:**
- Modify: `scripts/explore/explore_view.gd`, `scripts/run/run_flow.gd`

**Interfaces:**
- Consumes: `Sound.play`, `Sound.set_music`, `Sound.set_ambience`.

- [ ] **Step 1: Wire the calls**

No headless test is possible: these scripts use autoloads and the explore scene writes the save. The owner verifies them in play.

- `explore_view._ready`, after `scene.valid` passes: `Sound.set_music(&"explore")` and `Sound.set_ambience(loc.biome)`.
- `explore_view._on_fight_ended`: `Sound.set_music(&"explore")`.
- `explore_view._move`: play `footstep` only when `u` is the trail leader, so a party of four doesn't play four steps. Guard against `trail` being null during setup.
- `RunFlow.go`: after the unknown-state check, `victory` and `defeat` call `Sound.set_music(&"")` and `Sound.set_ambience(&"")`; every other state except `battle` calls `Sound.set_music(&"explore")`.

- [ ] **Step 2: Check it loads**

Run `"D:\Programs\Godot\Godot_v4.7.2-stable_win64.exe" --headless --path . --quit-after 5 res://scenes/run/title.tscn`. Expected: no script errors. Missing-file warnings are expected until Task 5.

- [ ] **Step 3: Commit**

```bash
git add scripts/explore/explore_view.gd scripts/run/run_flow.gd
git commit -m "Switch music and ambience with the scene and add exploring footsteps"
```

### Task 4: Volume sliders

**Files:**
- Create: `ui/sound_panel.gd`
- Modify: `scripts/audio/sound.gd`, `scripts/run/stub_screen.gd`
- Test: `scripts/tools/sound_test.gd`

**Interfaces:**
- Consumes: `Sound.set_volume`, `SoundSettings.load_volumes`.
- Produces: `SoundPanel` (`extends CanvasLayer`, layer 100, built in code, theme `res://ui/theme/tactics_theme.tres`) with sliders named `Master`, `Music`, `SFX` and a Close button.

The game has no settings or pause menu, so the panel belongs to the `Sound` autoload and works everywhere. F10 toggles it, and the title screen gets a "Sound (F10)" button.

- [ ] **Step 1: Write the failing test**

`panel_sliders_set_volumes`: `toggle_panel()` shows the panel. Setting the `Music` slider to 0.5 changes the Music bus to about `linear_to_db(0.5)` and saves it to the test path. `toggle_panel()` hides it. The sliders open showing the saved values.

- [ ] **Step 2: Run the test to verify it fails**

Expected: failure, because `toggle_panel` still does nothing.

- [ ] **Step 3: Implement**

- Build `SoundPanel` with `HSlider` range 0 to 1, step 0.05, and `value_changed` calling `Sound.set_volume`.
- In `Sound._input`, F10 calls `toggle_panel()` and marks the input handled.
- In `stub_screen.gd`, inside the `offers_continue` check but outside the `has_save` check, add a "Sound (F10)" button calling `Sound.toggle_panel`. The new button sits below the start button.

- [ ] **Step 4: Run the test to verify it passes**

Expected: `FAILS 0`.

- [ ] **Step 5: Commit**

```bash
git add ui/sound_panel.gd scripts/audio/sound.gd scripts/run/stub_screen.gd scripts/tools/sound_test.gd
git commit -m "Add Master, Music and SFX sliders on F10 and the title screen"
```

### Task 5: The sounds themselves

**Files:**
- Create: `audio/sfx/*`, `audio/music/*`, `audio/ambience/*`, with their `.import` files
- Modify: `scripts/audio/sound_catalog.gd`, `audio/CREDITS.md`, `docs/STATE.md`, `docs/roadmap.md`

**Interfaces:**
- Consumes: the cue, music and ambience ids from Task 1.

This task stops for the owner twice: to approve downloads, and to judge by ear. Neither is a ruling the executor can make alone.

- [ ] **Step 1: Find candidates and ask**

Look at Kenney's CC0 packs (Impact Sounds, RPG Audio, Interface Sounds) for SFX, and CC0-filtered OpenGameArt for music and ambience. Confirm CC0 on each source page. Ask the owner, naming each file, source and size. Stop until they answer.

- [ ] **Step 2: Download and import**

Put each download in its own new, empty directory in the scratchpad, and don't run anything from inside it. Copy only the audio files into `audio/`. SFX are WAV and music and ambience are OGG, with loop on for music and ambience via their `.import` files. Each frequent cue (`hit`, `footstep`, `swing`) gets at least 3 variations. `crit` and `kill` must be clearly heavier than `hit`, and `hurt_ally` must not be mistaken for any of them.

- [ ] **Step 3: Fill the catalog and credits**

Fill `SFX`, `MUSIC` and `AMBIENCE` with the real paths, and add a test `catalog_files_exist`: every catalog path passes `ResourceLoader.exists`. Add every file to `audio/CREDITS.md`.

- [ ] **Step 4: Run the test**

Run `sound_test.gd`. Expected: `FAILS 0`, with no missing-file warnings.

- [ ] **Step 5: Update docs and commit**

Add a short sound section to `docs/STATE.md`. In `docs/roadmap.md` "Where things stand", record Phase 2 as built and awaiting the owner's ear test.

```bash
git add audio scripts/audio/sound_catalog.gd scripts/tools/sound_test.gd docs/STATE.md docs/roadmap.md
git commit -m "Add CC0 sounds, music and ambience with credits"
```

- [ ] **Step 6: Owner's test**

The roadmap's test can't be automated: "a fight is readable with your eyes closed." Ask the owner to play a fight, and to swap any sound they dislike, which only needs a catalog edit. Only the owner can check tone, mix levels, exploring footsteps and scene switching.
