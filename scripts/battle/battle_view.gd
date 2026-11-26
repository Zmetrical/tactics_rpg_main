extends Node3D
## Input and HUD wiring. Drawing lives in stage_3d.gd; all rules live in battle.gd / rules.gd.
## Every HUD widget is a scene under res://ui/; this script owns the Battle connection and feeds
## the widgets through typed methods. The widgets never see Battle.

const ChipSources = preload("res://scripts/battle/chip_sources.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")
const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const BiomeData = preload("res://scripts/battle/biome_data.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const ElectricSpells = preload("res://scripts/spells/aeromancy/electric_spells.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const SpellGeo = preload("res://scripts/spells/spell_geometry.gd")
const SpellTargeting = preload("res://scripts/spells/spell_targeting.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")

# HUD scripts are preloaded (not referenced by class_name) so the scene runs without the
# editor's global-class cache, like the rest of this project.
const TurnForecast = preload("res://ui/hud/turn_forecast.gd")
const AttackForecast = preload("res://ui/hud/attack_forecast.gd")
const TurnOrderBarScript = preload("res://ui/hud/turn_order_bar.gd")
const BattleUIScript = preload("res://ui/hud/battle_ui.gd")
## Camera framing while aiming: seconds to glide, and how far to push in on a close pair.
const AIM_CAMERA_TIME := 0.3
const AIM_ZOOM := 0.8
## Seconds to glide to the current unit at the start of its turn and after it moves.
const CENTER_CAMERA_TIME := 0.45
const UnitView = preload("res://ui/hud/unit_view.gd")
const ChargeTrackerScript = preload("res://ui/hud/charge_tracker.gd")
const ReactionPromptScript = preload("res://ui/hud/reaction_prompt.gd")
const BattleBannerScript = preload("res://ui/hud/battle_banner.gd")
const EquipmentWindowScript = preload("res://ui/inventory/equipment_window.gd")

var biome_name := ""

## Run mode only (RunState.active): which Unit stands for which RunState party member, and whether this is the boss fight.
var _run_members := {}
var _run_is_boss := false
## Exploration mode: the exploration scene owns the map and the units; this view only runs the fight (begin_external).
@export var external := false
var _external_surprise := -1
## Exploration mode: the fight is over (after the result banner). The exploration view writes HP back and moves on.
signal external_ended(player_won: bool)
## Seconds the VICTORY / DEFEAT banner stays up before the run moves on.
const RESULT_HOLD := 2.0

## The party's shared stash. Gear taken off a unit lands here; the equipment window (key I) draws from it.
const STARTING_BAG: Array[String] = [
	"res://data/items/shortsword.tres",
	"res://data/items/greataxe.tres",
	"res://data/items/tower_shield.tres",
	"res://data/items/spellbook.tres",
	"res://data/items/iron_greaves.tres",
	"res://data/items/leather_brace.tres",
	"res://data/items/copper_ring.tres",
	"res://data/items/silver_ring.tres",
	"res://data/items/jade_ring.tres",
	"res://data/items/sun_amulet.tres",
]

## Map legend (produced by map_loader.gd): '.' = no tile, '0'-'3' = height, '#' = wall,
## 'P' / 'E' = player / enemy start. Start tile heights come from MapResult.start_heights.
const PLAYER_UNITS: Array[String] = [
	"res://data/units/fighter.tres",
	"res://data/units/mage.tres",
	"res://data/units/ranger.tres",
]
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const BuildPlan = preload("res://scripts/run/build_plan.gd")
const DANGER_KEY := KEY_V   # held: every enemy attack tile (owner, 2026-11-27: W tilts the camera now)
const HL_OPPORTUNITY := Color(1.0, 0.85, 0.2, 0.5)   # gold: a scene object this unit can use
const HL_REACH := Color(0.2, 0.5, 1.0, 0.85)    # blue: where the current unit can walk. Near solid, or over grass the paper pass reads it yellow-green (owner, 2026-11-27)
const HL_REACH_ALPHA: Array[float] = [0.95, 0.95, 0.85]   # its strength by the AP the walk costs
const WALK_MAX_AP := 2.0   # the most one click can spend on a walk; further tiles take a second click
const HL_MOVE_RANGE := Color(0.2, 0.5, 1.0, 0.9)   # blue: where Dash or Jump can land
const HL_MOVE_TARGET := Color(0.1, 0.35, 1.0, 1.0)   # deep blue: the Dash or Jump tile under the cursor
const HL_RANGE := Color(0.9, 0.12, 0.12, 0.55)    # red: ability range. Alpha blends with the yellow-green ground, so keep it strong or it reads orange.
const HL_AREA := Color(0.75, 0.0, 0.05, 0.85)    # deep red: the tiles the attack will hit
const HL_PULSE := Color(1.0, 0.45, 0.05, 0.4)   # light orange: a Firebrand orb's next Pulse lands here (the number on the orb counts it down)
const HL_SWEET := Color(0.9, 0.0, 0.0, 1.0)    # full red: a Firebrand spell's Sweet Spots, hit two steps up; redder and more solid than the area
const HL_CURRENT := Color(1.0, 1.0, 0.3, 0.5)  # yellow: the unit whose turn it is
const HL_PENDING := Color(0.75, 0.0, 0.05, 0.85)  # deep red: tiles a charging spell is locked onto, the same as an attack about to hit
const HL_CHARGER := Color(0.95, 0.35, 0.45, 0.7)  # salmon: a unit that is mid-cast, not itself in danger
const HL_SPELL_ECHO := Color(0.3, 0.9, 1.0, 0.45)  # cyan: reduced-damage tiles (bounce, shockwave, side arcs)
const HL_SPELL_PATH := Color(1.0, 0.95, 0.4, 0.5)  # yellow: a drawn path or bolt line
const HL_ORIGIN := Color(1.0, 0.8, 0.0, 0.9)   # strong yellow: where the aimed skill starts when not from the caster (orb, water, fed fire)

## How many upcoming turns the turn order bar asks the forecast for.
const FORECAST_TURNS := 8

## Swap this to play another biome (plains, forest, ridge, or your own .tres).
@export_file("*.tres") var biome_path: String = "res://data/biomes/plains.tres"
## Size folder to pick a map from: res://scenes/maps/<biome>/<size>/.
@export_enum("small", "medium", "large") var map_size: String = "medium"
## 0 = random map every run. Any other value replays the same map.
@export var map_seed: int = 0
## Testing: play exactly this map scene instead of a random one from the biome / size folder.
## Leave empty for the normal random pick.
@export_file("*.tscn") var force_map_path: String = ""
## Sample content: gives every player unit with spellcasting (the Mage) the four Aeromancy / Electric
## spells so the spell system can be tried in the live battle. Turn off to play the original kit.
## Spells cost Action Points; the tier is picked per cast (click the aimed spell again, or keys 1 / 2 / 3 while aiming).
@export var grant_sample_spells := true
## Sample content: every player unit learns the catalog skills (scripts/skills/skill_catalog.gd) it meets the attribute and
## discipline requirements for, until its skill slots are full. Turn off to start with none.
@export var grant_class_skills := true

@onready var stage: Stage3D = $Stage
@onready var ui: CanvasLayer = $UI

@onready var turn_bar: TurnOrderBarScript = %TurnOrderBar
@onready var hud: BattleUIScript = %BattleUI
@onready var charge_tracker: ChargeTrackerScript = %ChargeTracker
@onready var reaction_prompt: ReactionPromptScript = %ReactionPrompt
@onready var banner: BattleBannerScript = %BattleBanner
@onready var equipment_window: EquipmentWindowScript = %EquipmentWindow

var battle: Battle
## Plays every resolved action out on the map (camera push-in, lunge, projectile, hit feel).
## Tune it live: director.speed, .enabled, .shake_enabled, .hit_stop_enabled, .camera_focus_enabled.
var director: CombatDirector
var _dice_layer: Control = null
var grid: Grid
var rng := RandomNumberGenerator.new()
var hover_cell := Vector2i(-99, -99)
## Set before the fight: this scene's grid prop records, and whether its opportunity was used on an earlier visit.
var prop_records: Array = []
var opportunity_spent := false
var _danger_held := false   # V: every enemy's attack tiles
var _highlights_queued := false
var _refresh_queued := false
## What a charged spell locks onto when you click: false = the tile, true = the unit on it.
var lock_on_unit := false
## Aiming session for spells that need more than one click (pivot, path, fork, direction).
var spell_session: SpellTargeting = null
## Tier (1-3) the player has chosen for the spell being aimed. Resets to 1 for every new aim.
var aim_tier := 1
var _aim_spell: Ability = null
## Shared by every player unit. Filled from STARTING_BAG. A grid, Diablo 2 style: equipping takes an item out, unequipping
## puts it back. The equipment window edits it.
var party_bag: Inventory = Inventory.new()
## Exploration's one line above the bar: what's on the hovered tile goes there. Unset: a label on the tile, for the stand-alone battle.
var ground_line := Callable()
var _hud_wired := false   # exploration runs several fights in one scene: HUD, prompt and window stay wired between them

func _ready() -> void:
	if external:
		ui.visible = false   # exploration mode: begin_external() starts the fight on the exploration scene's map
		return
	if RunState.active:
		rng = RunState.rng  # one rng per run, seeded by RunState.seed
	elif map_seed != 0:
		rng.seed = map_seed
	else:
		rng.randomize()

	var run_enc := {}
	var player_count := PLAYER_UNITS.size()
	if RunState.active:
		run_enc = EncounterBuilder.build(RunState.node_for_encounter(), rng)
		biome_path = run_enc["biome_path"]
		map_size = run_enc["map_size"]
		force_map_path = run_enc["force_map_path"]
		_run_is_boss = run_enc["is_boss"]
		player_count = RunState.party.size()

	var biome: BiomeData = load(biome_path)
	if RunState.active:
		biome = EncounterBuilder.scaled_biome(biome, run_enc["enemy_scale"])
	var biome_folder := biome_path.get_file().get_basename()
	biome_name = biome_folder.capitalize()
	Sound.set_ambience(StringName(biome_folder))
	var generated: MapLoader.MapResult
	if force_map_path.is_empty():
		generated = MapLoader.load_map(biome_folder, map_size, biome, rng, player_count)
	else:
		generated = MapLoader.build(force_map_path, biome, rng, player_count)
		generated.size_name = map_size
	if not generated.valid:
		return  # map_loader already reported why via push_error

	banner.set_map_info(biome_name, map_size.capitalize(), generated.scene_path.get_file().get_basename().capitalize(),
		generated.enemy_cells.size(), _population_category(generated))

	var starts := _build_grid(generated)
	stage.build_map(grid, Vector2i(generated.width, generated.height))
	stage.build_props(generated.props)
	stage.build_tile_layers(generated.scene_path)

	var units: Array[Unit] = []
	for i in starts["P"].size():
		units.append(_make_player_unit(i, starts["P"][i]))
	for i in starts["E"].size():
		var ed: UnitData = generated.enemy_units[i]
		var enemy := Unit.new(ed, Unit.Side.ENEMY, starts["E"][i])
		if RunState.active:
			EncounterBuilder.scale_enemy(enemy, run_enc["enemy_scale"])
		units.append(enemy)

	_start_battle(units, true)

## Exploration mode (docs/exploration/exploration_mode.md 10.1): fight on a map and units someone else built and already put on the stage
## (scripts/explore/combat_switch.gd). `p_units` = party + enemies on `p_grid`. `surprise_side` = Battle.surprise_side.
## Ends with external_ended(won) after the result banner instead of moving the run on.
func begin_external(p_grid: Grid, p_units: Array[Unit], p_rng: RandomNumberGenerator, surprise_side := -1) -> void:
	grid = p_grid
	rng = p_rng
	ui.visible = true
	_external_surprise = surprise_side
	hud.end_exploring()
	_start_battle(p_units, false)

## Exploration keeps this HUD on screen outside fights. The fight-only widgets stay out of the way until one starts.
func prepare_external() -> void:
	ui.visible = true
	party_bag = RunState.bag
	_wire_hud()
	banner.hide_map_info()
	charge_tracker.visible = false

## Scene build-in (RunFlow): the standalone battle rises out from the middle of the player units. Inside exploration the
## exploration view hands over the plan, so this one is empty.
func build_in_plan() -> BuildPlan:
	if external or battle == null:
		return BuildPlan.new()
	var sum := Vector3.ZERO
	var n := 0
	for u in battle.units:
		if u.side == Unit.Side.PLAYER:
			sum += stage.cell_to_world(u.cell, u.height)
			n += 1
	return stage.collect_plan(sum / n if n > 0 else Vector3.ZERO)

## Exploration: the fight is over and the scene carries on. The next begin_external() starts a new Battle and director.
func end_external() -> void:
	if director != null:
		director.queue_free()
		director = null
	battle = null
	spell_session = null
	_danger_held = false
	charge_tracker.visible = false
	banner.hide_result()
	reaction_prompt.close()
	stage.set_surfaces({})
	stage.set_highlights({})
	stage.set_move_arrow([])
	if ground_line.is_valid():
		ground_line.call("")

## Battle, director, HUD and every signal for `units`; then the first turn. add_to_stage = false when the units are already drawn.
func _start_battle(units: Array[Unit], add_to_stage: bool) -> void:
	if grant_sample_spells:
		for u in units:
			if u.side == Unit.Side.PLAYER and _is_caster(u):
				for spell in ElectricSpells.all():
					u.learn(spell)

	if grant_class_skills:
		for u in units:
			if u.side == Unit.Side.PLAYER:
				for skill in SkillCatalog.all():
					u.learn(skill)  # silently skipped when requirements or slots say no

	battle = Battle.new(grid, units, rng)
	battle.tree = get_tree()
	for u in units:
		u.height = grid.height_at(u.cell)
		if add_to_stage:
			stage.add_unit(u)
	_face_opponents(units)

	director = CombatDirector.new()
	director.name = "CombatDirector"
	add_child(director)
	director.setup(stage, battle)
	director.profile_of = hud.profile_of
	director.profile_pair = hud.show_attack_pair
	director.use_overlay(_dice_holder())
	director.finished.connect(_update_roll_hints)
	battle.turn_started.connect(func(_u: Unit) -> void: _update_roll_hints.call_deferred())
	battle.battle_ended.connect(func(_won: bool) -> void: _update_roll_hints.call_deferred())
	director.sound_cue.connect(Sound.play)
	battle.ground_changed.connect(_on_ground_changed)
	battle.prop_destroyed.connect(func(cells: Array) -> void: stage.hide_props_at(cells))
	battle.ground_hurt.connect(director.apply_results)
	battle.tremor_landed.connect(director.tremor_hit)
	director.impact.connect(_release_steps)
	battle.tremor_shot.connect(director.tremor_shot)
	battle.unit_downed.connect(func(u: Unit) -> void:
		stage.set_unit_down(u, true)
		hud.unit_stats_changed.emit(u))
	battle.unit_rescued.connect(func(u: Unit) -> void:
		stage.set_unit_down(u, false)
		stage.update_hp(u, u.hp)
		hud.unit_stats_changed.emit(u))
	battle.unit_crystal.connect(func(u: Unit) -> void: stage.hide_unit(u))
	battle.setup_scene(prop_records, opportunity_spent)
	battle.unit_joined.connect(_on_unit_joined)
	battle.unit_stepped.connect(func(_u: Unit, _cell: Vector2i) -> void: Sound.play(&"footstep"))
	battle.cast_started.connect(func(_cast: Battle.PendingCast) -> void: Sound.play(&"spell_charge"))
	Sound.set_music(&"combat")
	director.finished.connect(_queue_refresh)
	director.unit_hit.connect(func(u: Unit) -> void: hud.unit_stats_changed.emit(u))
	director.impact_felt.connect(hud.feel_impact)
	director.energy_earned.connect(hud.fly_energy)
	director.result_shown.connect(hud.show_result)
	hud.sound_cue.connect(Sound.play)
	hud.sound_pitched.connect(Sound.play)
	director.finished.connect(hud.unlock_victim)
	battle.action_executed.connect(_on_action_for_hud)
	battle.attack_lineup.connect(_on_attack_lineup)
	battle.attack_lineup_ended.connect(_on_attack_lineup_ended)
	battle.ability_used.connect(func(_u: Unit, _a: Ability, _c: Vector2i) -> void: hud.hide_attack_preview())
	battle.cast_started.connect(func(_c: Battle.PendingCast) -> void: hud.hide_attack_preview())
	battle.log_gate = hud.is_log_busy

	_wire_hud()
	var party: Array[Unit] = []
	for u in units:
		if u.side == Unit.Side.PLAYER:
			party.append(u)
	equipment_window.set_party(party)

	# Signal -> widget map (every HUD refresh goes through _queue_refresh):
	#   turn_started / turn_ended / state_changed / resources_changed -> active panel, command menu, turn bar
	#   cast_started / cast_resolved / cast_cancelled                  -> charge tracker, turn bar
	#   damage_dealt / unit_died                                       -> active panel HP, turn bar, inspect
	#   log_message -> combat log; reaction_prompt -> reaction modal; battle_ended -> banner
	battle.state_changed.connect(_on_battle_state_changed)
	battle.turn_started.connect(func(u: Unit) -> void:
		if u.side == Unit.Side.PLAYER:
			Sound.play(&"ui_turn")
		_center_on(u)
		_queue_refresh())
	battle.turn_ended.connect(func(_u: Unit) -> void: _queue_refresh())
	battle.resources_changed.connect(_queue_refresh)
	battle.unit_stepped.connect(_on_unit_stepped)
	battle.damage_dealt.connect(_on_damage_dealt)
	battle.unit_died.connect(_on_unit_died)
	battle.log_message.connect(hud.log_line_pushed.emit)
	battle.reaction_prompt.connect(_on_reaction_prompt)
	battle.instant_prompt.connect(_on_instant_prompt)
	battle.reaction_started.connect(func(u: Unit) -> void:
		if u.side == Unit.Side.PLAYER:
			Sound.play(&"ui_turn")
		_center_on(u)
		_queue_refresh())
	battle.reaction_ended.connect(func(_u: Unit) -> void:
		if battle.current != null:
			_center_on(battle.current)
		_queue_refresh())
	# A window that closes with nobody answering emits no reaction_ended: without this the hotbar stays greyed from the
	# refresh taken while input was locked, until something else (opening the bag) refreshes it.
	battle.reactions_done.connect(_queue_refresh)
	battle.battle_ended.connect(_on_battle_ended)
	battle.battle_ended.connect(func(_won: bool) -> void:
		if battle.presenting:   # the rules end a fight before its last blow has played: the profiles stay up for it
			await battle.presentation_finished
		hud.battle_finished.emit())
	battle.cast_started.connect(func(_c: Battle.PendingCast) -> void: _queue_refresh())
	battle.cast_resolved.connect(func(_c: Battle.PendingCast) -> void: _queue_refresh())
	battle.cast_cancelled.connect(func(_c: Battle.PendingCast, _r: String) -> void: _queue_refresh())

	battle.surprise_side = _external_surprise
	battle.start()

## HUD: intent out (hud signals -> Battle). Once per scene; the handlers read whichever Battle is running.
func _wire_hud() -> void:
	if _hud_wired:
		return
	_hud_wired = true
	hud.setup(stage.camera, _hud_anchor, Stage3D.PIXEL_SIZE * float(UnitSprites.FRAME) * 0.5, stage.map_center)
	hud.action_chosen.connect(_on_action_chosen)
	hud.energy_pip_chosen.connect(_on_energy_pip_chosen)
	hud.target_confirmed.connect(_on_target_confirmed)
	hud.chip_source.connect(_on_chip_source)
	hud.end_turn_requested.connect(_on_end_pressed)
	hud.skills_requested.connect(func() -> void: equipment_window.next_page = 1)   # opens on the Skills tab
	hud.inventory_requested.connect(func() -> void: _open_equipment(battle.current if battle != null else null))
	hud.swap_requested.connect(_on_swap_requested)
	hud.aim_back_requested.connect(_aim_back)
	hud.undo_requested.connect(func() -> void:
		if not undo_move():
			hud.pause_requested.emit())
	hud.aim_tier_up_requested.connect(_on_aim_tier_up)
	hud.lock_mode_changed.connect(_set_lock_mode)
	hud.wind_changed.connect(_set_wind)
	hud.confirm_cancelled.connect(_on_confirm_cancelled)
	reaction_prompt.answered.connect(_on_reaction_answered)
	reaction_prompt.picked.connect(_on_reactor_picked)
	reaction_prompt.pointed.connect(func(u: Unit) -> void:
		_center_on(u)
		hud.set_hover_unit(u))
	if RunState.active:
		party_bag = RunState.bag  # the run's shared stash
	else:
		for path in STARTING_BAG:
			if party_bag.add(load(path)) == null:
				push_warning("Starting bag is full, dropped %s" % path)
	equipment_window.equipment_changed.connect(_on_equipment_changed)
	equipment_window.unit_requested.connect(_open_equipment)
	equipment_window.closed.connect(_queue_refresh)
	equipment_window.closed.connect(hud.inventory_closed.emit)
	equipment_window.visibility_changed.connect(func() -> void: turn_bar.modulate.a = 0.0 if equipment_window.visible else 1.0)   # its tabs are the same chips

# --- Run ---------------------------------------------------------------------

## Player unit `i`: the standalone roster, or (in a run) the party member's current HP and worn gear.
func _make_player_unit(i: int, cell: Vector2i) -> Unit:
	if not RunState.active:
		return Unit.new(load(PLAYER_UNITS[i % PLAYER_UNITS.size()]), Unit.Side.PLAYER, cell)
	var member = RunState.party[i]
	var u := run_unit(member, cell)
	_run_members[u] = member
	return u

## A Unit for RunState party member `member` on `cell`: its level-up growth, worn gear and current HP. Shared with the exploration
## view (scripts/explore/explore_view.gd), which keeps the same Units for walking and fighting.
static func run_unit(member, cell: Vector2i) -> Unit:
	return PartyUnit.build(member, cell)

## Writes HP and worn gear back into RunState.party, then moves the run on after the banner.
func _leave_battle(player_won: bool) -> void:
	for u: Unit in _run_members:
		var member = _run_members[u]
		member.current_hp = maxi(u.hp, RunTuning.REVIVE_HP if player_won else 0)
		var worn := Equipment.new()
		for slot in Equipment.ALL_SLOTS:
			var item: Item = u.equipment.get_item(slot)
			if item != null:
				worn.try_equip(item, slot)
		member.equipment = worn
	await get_tree().create_timer(RESULT_HOLD).timeout
	if not player_won:
		RunFlow.go("defeat")
	elif _run_is_boss:
		RunFlow.go("victory")
	else:
		RunFlow.go("reward")

# --- Map ---------------------------------------------------------------------

## Builds `grid` straight from the loaded rows and returns the P / E start cells.
## Every non-'.' character is a tile; '#' is a wall at Stage3D.WALL_LEVEL; P / E tiles take
## their painted height from MapResult.start_heights.
func _build_grid(generated: MapLoader.MapResult) -> Dictionary:
	var built := grid_from_map(generated)
	grid = built["grid"]
	prop_records = generated.grid_props
	return built["starts"]

## The Grid of a loaded map (tiles, walls, grid props) and its P / E start cells: {grid, starts: {"P": [...], "E": [...]}}.
## Static so the exploration view builds its locations the same way.
static func grid_from_map(generated: MapLoader.MapResult) -> Dictionary:
	var map_grid := Grid.new()
	var starts := {"P": [] as Array[Vector2i], "E": [] as Array[Vector2i]}
	for y in generated.rows.size():
		var row: String = generated.rows[y]
		for x in row.length():
			var ch: String = row[x]
			var cell := Vector2i(x, y)
			if ch == ".":
				continue
			elif ch == "#":
				map_grid.set_tile(cell, Stage3D.WALL_LEVEL, true)
			elif ch == "P" or ch == "E":
				map_grid.set_tile(cell, int(generated.start_heights.get(cell, 0)))
				starts[ch].append(cell)
			else:
				map_grid.set_tile(cell, int(ch))
	for rec: Dictionary in generated.grid_props:
		map_grid.add_prop(int(rec["id"]), rec["cells"], bool(rec["blocks_movement"]),
			bool(rec["blocks_projectiles"]), bool(rec["targetable"]))
	return {"grid": map_grid, "starts": starts}

## Screen position -> tile, through the stage's camera. NO_CELL when the ray hits nothing.
func _mouse_cell() -> Vector2i:
	var pos := get_viewport().get_mouse_position()
	pos += Stage3D.screen_slide   # the picture is slid by the pixel snap: the ray goes where the mouse sees
	return Stage3D.pick_cell(stage.camera.project_ray_origin(pos), stage.camera.project_ray_normal(pos), grid)

# --- Units -------------------------------------------------------------------

## At the start of a battle everyone looks at the nearest unit on the other side, so units that face
## away from the camera show their backs. (After walking or fighting they turn to the camera.)
func _face_opponents(units: Array[Unit]) -> void:
	for u in units:
		var nearest: Unit = null
		var best := INF
		for other in units:
			if other.side == u.side:
				continue
			var d := Vector2(other.cell - u.cell).length()
			if d < best:
				best = d
				nearest = other
		if nearest != null:
			stage.face_toward(u, stage.unit_rest(nearest))

## Steps the rules took while an action plays (a Shove's push, a pull) wait for its impact, so the unit moves when the
## hit or the cast's ring lands, not before the cast is shown. A walk's steps play at once.
var _held_steps: Array = []

func _on_unit_stepped(u: Unit, cell: Vector2i) -> void:
	if director != null and (director.busy or director.casting):
		stage.hold_where_drawn(u)   # the cast's animation must not settle it on its new tile first (Heavy Tread, a push)
		_held_steps.append([u, cell, u.height])
		return
	stage.move_unit(u)
	_update_highlights()

func _release_steps() -> void:
	for row: Array in _held_steps:
		if stage.has_unit(row[0]):
			stage.release_rest(row[0])
			stage.move_unit(row[0], row[1], row[2])
	_held_steps.clear()
	_update_highlights()

## HP labels, hit reactions and the death fade are timed by the director (it receives the same
## fight through Battle.action_executed), so nothing is drawn here: only the HUD refresh.
## Every attack shows its victim's panel while it plays. Attacks the player confirmed already lock the
## panel through the target panel; this covers the rest (enemy turns, opportunity attacks, casts landing).
func _on_action_for_hud(user: Unit, _ability: Ability, _cell: Vector2i, results: Array, _tag: String) -> void:
	if hud.state == BattleUIScript.State.EXECUTING or hud.is_hover_locked():
		return
	for r: Dictionary in results:
		var victim: Unit = r["unit"]
		if victim != null and victim != user and stage.has_unit(victim):
			hud.lock_victim(victim)
			return

## An AI unit is in position: frame it with its target and show the target's panel right away, so the
## pair is already in view when the strike starts (the director keeps the same framing from there).
func _on_attack_lineup(user: Unit, target: Unit, ability: Ability) -> void:
	if _busy() or not stage.has_unit(user) or not stage.has_unit(target):
		return
	_frame_pair(user, target)
	hud.lock_victim(target)
	if target.side != user.side and ability.damage_dice != "":
		hud.show_attack_preview(_attack_preview(user, target, ability), "%s ATTACKS %s" % [user.unit_name.to_upper(), target.unit_name.to_upper()])
		hud.show_attack_card(user, ability)
		director.show_attack_preview(user, target, ability)

## The same attack preview the player gets for their own attack, for the attack about to land on them.
func _attack_preview(user: Unit, target: Unit, ability: Ability) -> Dictionary:
	var mode: int = Rules.get_roll_mode(user, target, ability, battle.units) if ability.roll == Ability.Roll.ATTACK else Rules.Mode.NORMAL
	var row := AttackForecast.build(user, target, ability, mode, battle.units)
	var foot := "\n".join(PackedStringArray(row["explain"]))
	var forecast := UnitView.forecast(row, ability, 1, 0, foot)
	return forecast   # the ability's own name: the decision panel's heading says who attacks whom

func _on_attack_lineup_ended() -> void:
	hud.hide_attack_preview()
	director.clear_rolls()
	stage.camera_release(AIM_CAMERA_TIME)
	hud.unlock_victim()

## The camera rests on the current unit, so its panel (beside the unit) always has room on screen.
## During an attack animation only the resting point changes; the director releases to it afterwards.
func _center_on(u: Unit) -> void:
	if u == null or stage == null or not stage.has_unit(u):
		return
	stage.set_camera_home(stage.holder_of(u).global_position, not _busy(), CENTER_CAMERA_TIME)

## Frames the current unit and the picked target together. Not on hover: the moving camera slid the hover to the next tile.
## The face-off: while a target is picked, the pair is framed this many pixels above the centre, room for the decision panel.
const FACE_OFF_LIFT_PX := 120.0

func _frame_aim(target: Unit, lift_px := 0.0) -> void:
	var cur := battle.current
	if cur == null or _busy() or not stage.has_unit(cur):
		return
	if target == null or target == cur or not stage.has_unit(target):
		stage.camera_release(AIM_CAMERA_TIME)
		return
	_frame_pair(cur, target, lift_px)

## Glide the camera to the midpoint of two units (pushes in when they are close).
func _frame_pair(a: Unit, b: Unit, lift_px := 0.0) -> void:
	var mid: Vector3 = stage.holder_of(a).global_position.lerp(stage.holder_of(b).global_position, 0.5)
	var gap := Vector2(a.cell - b.cell).length()
	var zoom := lerpf(AIM_ZOOM, 1.0, clampf((gap - 2.0) / 5.0, 0.0, 1.0))
	stage.camera_focus(mid, zoom, AIM_CAMERA_TIME, lift_px)

func _on_damage_dealt(_a: Unit, _victim: Unit, _amount: int, _info: Dictionary) -> void:
	_queue_refresh()

func _on_unit_died(_u: Unit) -> void:
	_queue_refresh()

# --- HUD ---------------------------------------------------------------------

func _population_category(g: MapLoader.MapResult) -> String:
	var n := g.enemy_cells.size()
	if n <= 3:
		return "Sparse"
	if n == 4:
		return "Moderate"
	return "Crowded"

func _unit_at(cell: Vector2i) -> Unit:
	for u in battle.units:
		if u.is_alive() and u.cell == cell:
			return u
	return null

## Player units offered a reaction right now. Empty = nobody is being asked.
var _react_pick: Array = []

## True while an attack is playing out on the map.
func _busy() -> bool:
	return director != null and director.busy

func _player_turn() -> bool:
	return battle.current != null and battle.current.side == Unit.Side.PLAYER and battle.state != Battle.State.ENDED and not _busy() and not battle.input_locked()

## Battle emits state_changed(TARGETING) BEFORE it assigns targeting_ability, and does not
## emit again when the player switches straight from one ability to another. Reading the
## state inside the signal would mark the wrong command entry, so the HUD refreshes once,
## at the end of the frame, like the highlights do.
func _queue_refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	_refresh_hud.call_deferred()

func _refresh_hud() -> void:
	_refresh_queued = false
	if battle == null:
		return
	if _busy():
		# The HUD keeps showing the pre-action numbers until the hit lands; director.finished
		# queues the real refresh. Only the controls are locked.
		_update_highlights()
		return
	var cur := battle.current
	var moving := battle.state == Battle.State.MOVING
	var can_act := cur != null and _player_turn() and not battle.is_charging(cur) and not moving
	var cast_rows := _cast_rows()

	hud.set_context(cur, can_act, _player_turn() and not moving)
	for u in battle.units:
		hud.unit_stats_changed.emit(u)
	turn_bar.update_order(TurnForecast.predict_timeline(battle.units, cast_rows, cur, FORECAST_TURNS))
	charge_tracker.update_casts(cast_rows)
	_update_highlights()
	_update_move_preview()

## One row per pending cast, oldest first: {"caster": Unit, "spell": String, "ticks": int}.
func _cast_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for cast: Battle.PendingCast in battle.pending_casts:
		var spell: String = cast.ability.display_name
		if cast.target != null:
			spell += " on %s" % cast.target.unit_name
		rows.append({"caster": cast.caster, "spell": spell, "ticks": cast.ticks_left})
	return rows

func _forecast_rows(cur: Unit, a: Ability, cell: Vector2i) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row: Dictionary in battle.preview(cur, a, cell):
		rows.append(AttackForecast.build(cur, row["unit"], a, int(row["mode"]), battle.units))
	var behind := _unit_at(cell)   # blocked: still shown, so the shot can be confirmed knowingly
	if rows.is_empty() and behind != null and behind.side != cur.side and battle.blocked_shot(cur, a, cell) != Battle.NO_STOP:
		var shut := AttackForecast.build(cur, behind, a, Rules.Mode.NORMAL, battle.units)
		shut.merge({"chance_label": "Blocked", "chance_text": "Blocked: the shot hits what is in the way", "need": -1, "hit": 0,
				"dmg": 0, "dmg_min": 0, "dmg_max": 0, "note": "No damage"}, true)
		rows.append(shut)
	return rows

## The aiming session for the spell being targeted, created on demand and dropped when targeting ends.
func _session() -> SpellTargeting:
	var a := battle.targeting_ability if battle != null and battle.state == Battle.State.TARGETING else null
	if a == null or not (a is SpellDef) or battle.current == null:
		spell_session = null
		return null
	if a != _aim_spell:
		_aim_spell = a
		aim_tier = 1
	if spell_session == null or spell_session.ctx.spell != a or spell_session.ctx.caster != battle.current or spell_session.ctx.tier != aim_tier:
		spell_session = SpellTargeting.new(battle.spell_context(battle.current, a, aim_tier))
	return spell_session

## Spellcasters are the units that start with a spell level on any ability (the Mage's Burning Burst).
func _is_caster(u: Unit) -> bool:
	for a in u.abilities:
		if a.slot_level > 0:
			return true
	return false

## The aimed spell's slot was clicked again: one tier up (Base -> Tier 2 -> Tier 3). Nothing happens when the spell has no
## higher tier; when the unit can't pay for the next tier a log line says what it costs.
func _on_aim_tier_up() -> void:
	var skill := _aimed_tiered_skill()
	if skill != null:
		if aim_tier < skill.max_tier:
			_set_aim_tier(aim_tier + 1)
		return
	var sess := _session()
	if sess == null or aim_tier >= sess.ctx.spell.max_tier:
		return
	_set_aim_tier(aim_tier + 1)

## The tiered skill being aimed (SkillDef.max_tier > 1), or null. Battle.targeting_ability holds the copy at aim_tier.
func _aimed_tiered_skill() -> SkillDef:
	var a := battle.targeting_ability if battle != null and battle.state == Battle.State.TARGETING else null
	if a is SkillDef and (a as SkillDef).max_tier > 1:
		return a
	return null

## Aims the tiered skill at `tier`: the copy with that tier's numbers becomes the targeted ability, so range,
## highlights, the forecast and the use all read them. Refused, with a log line, when the unit can't pay for it.
func _set_skill_tier(skill: SkillDef, tier: int, announce: bool) -> void:
	tier = clampi(tier, 1, skill.max_tier)
	if tier == aim_tier:
		return
	var cur := battle.current
	var aimed: Ability = skill.at_tier(tier)
	if not (cur.can_afford(cur.ap_cost_of(aimed, tier)) and cur.can_pay_energy(aimed, tier)):
		if announce:
			battle.log_message.emit("Tier %d needs %d Energy, %s has %d" % [tier, cur.energy_cost_of(aimed, tier), cur.unit_name, cur.energy_held()])
		return
	aim_tier = tier
	battle.targeting_ability = aimed
	hud.set_aim_tier(aim_tier)
	_update_highlights()

## Keys 1 / 2 / 3 while aiming: pick the tier for this cast. Costs more AP, so an unaffordable
## tier is refused. Tiers change the aim steps, so the aim starts over.
func _set_aim_tier(tier: int, announce := true) -> void:
	var skill := _aimed_tiered_skill()
	if skill != null:
		_set_skill_tier(skill, tier, announce)
		return
	var sess := _session()
	if sess == null:
		return
	var spell: SpellDef = sess.ctx.spell
	tier = clampi(tier, 1, spell.max_tier)
	if tier == aim_tier:
		return
	var cost := battle.current.ap_cost_of(spell, tier)
	if not battle.current.can_afford(cost):
		if announce:
			battle.log_message.emit("Tier %d needs %s AP, %s has %s" % [tier, Battle.ap_str(cost), battle.current.unit_name, Battle.ap_str(battle.current.ap)])
		return
	aim_tier = tier
	spell_session = null
	hud.set_aim_tier(aim_tier)
	_update_highlights()

## A number key while a tiered spell is aimed sets its tier (the weapon keys share 1 2 3, owner 2026-11-19). True when used.
func _aim_tier_key(event: InputEvent) -> bool:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or hud.state != BattleUIScript.State.TARGET_SELECT or not _player_turn():
		return false
	var tier := _tier_for_key(key.keycode)
	if tier <= 0 or (_session() == null and _aimed_tiered_skill() == null):
		return false
	_set_aim_tier(tier)
	return true

static func _tier_for_key(keycode: int) -> int:
	match keycode:
		KEY_1, KEY_KP_1:
			return 1
		KEY_2, KEY_KP_2:
			return 2
		KEY_3, KEY_KP_3:
			return 3
	return 0

## Tile / Unit lock for charged casts. The forecast box's TILE / UNIT buttons and the Z key both land here, while
## aiming and while the target panel is open (then the pending cast is switched too, nothing is re-aimed).
func _set_lock_mode(on_unit: bool) -> void:
	if on_unit and _confirming() and _unit_at(_pending_cell) == null:
		battle.log_message.emit("No unit there to lock onto")
		on_unit = false
	lock_on_unit = on_unit
	if _pending_session != null and not _pending_session.steps.is_empty() and _pending_session.steps[0].lockable:
		_pending_session.lock_unit = on_unit
		_pending_session.plan.lock_unit = on_unit
	_push_lock_mode()

func _confirming() -> bool:
	return hud.state == BattleUIScript.State.CONFIRM and hud.confirm_kind == BattleUIScript.Confirm.ATTACK

## Tells the forecast box what the buttons should show.
func _push_lock_mode() -> void:
	hud.set_lock_mode(lock_on_unit, not _confirming() or _unit_at(_pending_cell) != null)
	var cur: Unit = battle.current if battle != null else null
	hud.set_wind_mode(WeaponVariants.can_wind(cur), WeaponVariants.wind_on(cur))

## Overwound Spring's wind-up for the unit whose turn it is: the WIND button and the K key land here.
func _set_wind(on: bool) -> void:
	if battle == null or battle.current == null or not WeaponVariants.can_wind(battle.current):
		return
	WeaponVariants.set_wind(battle.current, on)
	battle.log_message.emit("Overwound Spring: %s" % ("winds up" if on else "no wind-up"))
	_push_lock_mode()

## One left click while aiming a spell. Commits the cast once every aim step is answered.
func _spell_click(sess: SpellTargeting, cell: Vector2i) -> void:
	sess.lock_unit = lock_on_unit
	if not sess.click(cell):
		if sess.last_error != "":
			battle.log_message.emit(sess.last_error)
		return
	if sess.is_complete():
		_begin_spell_confirm(sess)
	else:
		_update_highlights()

func _commit_spell(sess: SpellTargeting) -> void:
	var spell: SpellDef = sess.ctx.spell
	spell_session = null
	_aim_spell = null
	battle.use_ability(battle.current, spell, sess.plan.cell, sess.plan.lock_unit, sess.plan)

## Preview rows for a spell: the usual forecast per victim, with the damage scaled by that victim's share.
func _spell_rows(cur: Unit, a: Ability, sess: SpellTargeting) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for h: Dictionary in sess.preview().hits:
		var u: Unit = h["unit"]
		var row := AttackForecast.build(cur, u, a, Rules.get_roll_mode(cur, u, a, battle.units), battle.units)
		var scale: float = h["scale"]
		if not is_equal_approx(scale, 1.0):
			row["dmg"] = roundi(int(row["dmg"]) * scale)
			row["note"] = "%s  x%d%%" % [row["note"], roundi(scale * 100.0)]
		row["scale"] = scale
		rows.append(row)
	return rows

## --- Attack flow (HUD intent -> Battle) -------------------------------------------
## action menu -> enter targeting -> click a target -> target panel -> CONFIRM -> use_ability.
## Nothing reaches Battle's rules until CONFIRM; CANCEL spends nothing.

var _pending_cell := Vector2i.ZERO
var _aim_first := Vector2i(-999, -999)   # a direction skill's target, waiting for the direction click
var _pending_dir := Vector2i.ZERO
var _path_pts: Array = []   # Trident's and Winding Bolt's leg ends clicked so far (Battle.aim_path)
var _pass_index := -1   # the pip Pass Energy will hand over; -1 = the newest
var _pending_session: SpellTargeting = null
var _prev_battle_state: int = Battle.State.WAIT_INPUT

func _on_action_chosen(action_id: int) -> void:
	var cur := battle.current
	if cur == null or action_id < 0 or action_id >= cur.abilities.size():
		hud.aim_cancelled()
		return
	aim_tier = 1
	spell_session = null
	_aim_spell = null
	_aim_first = Vector2i(-999, -999)
	_pending_dir = Vector2i.ZERO
	_path_pts.clear()
	battle.aim_path = []
	_push_lock_mode()
	if not battle.enter_targeting(cur.abilities[action_id]):
		hud.aim_cancelled()

## The hotbar's Secondary cell: the same swap as the equipment window's. The acting unit only: a reaction can't, as it can't in the window.
func _on_swap_requested() -> void:
	if battle == null or not _player_turn() or battle.reacting != null:
		return
	if not battle.swap_weapons(battle.current):
		battle.log_message.emit("Swapping weapons needs %s AP" % Battle.ap_str(Tuning.AP_SWAP_COST))
	_queue_refresh()

func _on_battle_state_changed(s: int) -> void:
	if _prev_battle_state == Battle.State.MOVING and s == Battle.State.WAIT_INPUT:
		_center_on(battle.current)
	_prev_battle_state = s
	_sync_aim.call_deferred()   # after the change's own handlers: a deliberate cancel (battle, then HUD) has finished
	_queue_refresh()
	_update_roll_hints.call_deferred()
	_update_move_arrow.call_deferred()

## Bug, owner 2026-11-19 ("skills get stuck, I cannot pick any target"): a battle state change clears targeting_ability
## (Battle._set_state) without the HUD knowing, so the HUD kept "PICK A TARGET" and every click was dropped. The two must
## agree: the HUD aiming and the battle not, the aim is entered again (or the HUD lets go when the battle refuses it); the
## battle targeting and the HUD not, the battle lets go.
func _sync_aim() -> void:
	if battle == null or battle.state == Battle.State.ENDED or _session() != null:
		return
	var hud_aims: bool = hud.state == BattleUIScript.State.TARGET_SELECT
	var battle_aims: bool = battle.state == Battle.State.TARGETING and battle.targeting_ability != null
	if hud_aims and not battle_aims and battle.state == Battle.State.WAIT_INPUT and _player_turn():
		var aimed = hud._aimed_ability()
		if aimed == null or not battle.enter_targeting(aimed):
			hud.aim_cancelled()
		_update_highlights()
	elif battle_aims and not hud_aims and hud.state == BattleUIScript.State.ROOT_MENU:
		battle.cancel_targeting()

## Left click on the map while the HUD is in TARGET_SELECT.
func _target_click(cell: Vector2i) -> void:
	var cur := battle.current
	var a := battle.targeting_ability
	if cur == null or a == null:
		_sync_aim()   # out of step with the HUD: put it right rather than drop the click silently
		return
	var sess := _session()
	if sess != null:
		_spell_click(sess, cell)
		return
	if a.get("pyro") == &"rays":   # Scorching Rays: 3 clicks, each within 2 of the first
		if _path_pts.size() >= Tuning.RAY_COUNT:
			_path_pts.clear()
		if _path_pts.is_empty() and not Rules.legal_aim(cur, a, cur.cell, cell):
			battle.log_message.emit("Out of range")
			return
		if not _path_pts.is_empty() and Grid.distance(cell, _path_pts[0]) > Tuning.RAY_SPREAD:
			battle.log_message.emit("Each ray lands within %d of the first" % Tuning.RAY_SPREAD)
			return
		_path_pts.append(cell)
		battle.aim_path = _path_pts.duplicate()
		if _path_pts.size() < Tuning.RAY_COUNT:
			battle.log_message.emit("Ray %d of %d placed: click the next" % [_path_pts.size(), Tuning.RAY_COUNT])
			return
		cell = _path_pts[0]
	var leg := int(a.get("path_leg") if a.get("path_leg") != null else 0)
	if leg > 0:   # Trident, Winding Bolt: click the end of each of the 3 legs
		var at: Vector2i = cur.cell if _path_pts.is_empty() else _path_pts[-1]
		if _path_pts.size() >= Tuning.PATH_LEGS:
			_path_pts.clear()
			at = cur.cell
		if battle.path_leg_cells(at, cell, leg).is_empty():
			battle.log_message.emit("Each leg is a straight line of up to %d tiles in one of 8 directions, through no wall" % leg)
			return
		_path_pts.append(cell)
		battle.aim_path = _path_pts.duplicate()
		if _path_pts.size() < Tuning.PATH_LEGS:
			battle.log_message.emit("Leg %d of %d drawn: click where the next leg ends" % [_path_pts.size(), Tuning.PATH_LEGS])
			return
	if a.get("aim_direction") == true:   # a second click beside the target picks the direction
		if _aim_first.x == -999:
			if not Rules.legal_aim(cur, a, cur.cell, cell):
				battle.log_message.emit("Click your orb within %d" % a.range_tiles if a.get("duel") == &"throw" else "Out of range")
				return
			_aim_first = cell
			_update_highlights()   # Orb Throw, Corner Flare: the second click's choices show at once
			battle.log_message.emit("Now click where it goes" if a.get("aim_two") == true else "Now click a tile beside it for the direction")
			return
		var d := cell - _aim_first
		if a.get("duel") == &"throw" and not battle.throw_landings(_aim_first).has(cell):
			battle.log_message.emit("Click a free tile within %d of your orb" % Tuning.ORB_THROW_REACH)
			return
		if a.get("aim_two") != true and absi(d.x) + absi(d.y) != 1:
			battle.log_message.emit("Click a tile beside the target for the direction")
			return
		_pending_dir = d
		battle._aim_dir = d   # the forecast's victims read it (Water Tentacle)
		cell = _aim_first
		_aim_first = Vector2i(-999, -999)
	if not Rules.legal_aim(cur, a, cur.cell, cell):
		battle.log_message.emit("Can't fire after moving" if Rules.form_of(cur, a).get("still", false) and cur.moved else "Out of range")
		return
	if Opportunities.is_move_action(a):
		_commit_move_action(cur, a, cell)
		return
	if a.is_charged():
		if not grid.can_aim_at(cell):
			battle.log_message.emit("No valid target there")
			return
		if lock_on_unit and _unit_at(cell) == null:
			battle.log_message.emit("No unit there to lock onto")
			return
	var rows := _forecast_rows(cur, a, cell)
	if a.item_effect != &"" and not Battle.ItemEffects.can_aim(battle, cur, a, cell):
		battle.log_message.emit("No valid target there")
		return
	if rows.is_empty() and not a.is_charged() and a.item_effect == &"" and a.get("aims_tile") != true:
		battle.log_message.emit("No valid target there")
		return
	_pending_cell = cell
	_pending_session = null
	_open_confirm(cur, a, cell, rows, Battle.skill_tier(a))

func _begin_spell_confirm(sess: SpellTargeting) -> void:
	var cur := battle.current
	var spell: SpellDef = sess.ctx.spell
	var rows := _spell_rows(cur, spell, sess)
	if rows.is_empty() and not spell.is_charged():
		battle.log_message.emit("No valid target there")
		sess.back()
		_update_highlights()
		return
	_pending_cell = sess.plan.cell
	_pending_session = sess
	_open_confirm(cur, spell, sess.plan.cell, rows, aim_tier)

## Builds the forecast for the primary target (the unit on the clicked tile, else the first victim)
## and opens the target panel through the HUD.
## The face-off, step 3: a hovered chip lights where its reason comes from; "" clears it.
func _on_chip_source(line: String) -> void:
	if line == "" or battle == null:
		stage.set_source_cells([])
		return
	stage.set_source_cells(ChipSources.cells_for(line, battle.current, hud._pending_target, battle.units))

## The forecast for the primary target (the unit on `cell`, else the first victim): {"forecast", "primary"}. Read only:
## the confirm and the aim hover (owner, 2026-11-19: the preview shows while aiming) both build it here.
func _forecast_at(cur: Unit, a: Ability, cell: Vector2i, rows: Array[Dictionary], tier: int) -> Dictionary:
	var primary := _unit_at(cell)
	var row: Dictionary = {}
	for r: Dictionary in rows:
		if r["defender"] == primary:
			row = r
	if row.is_empty() and not rows.is_empty():
		row = rows[0]
		primary = row["defender"]
	elif row.is_empty():
		primary = null
	var foot := ""   # the Tile / Unit lock line is the forecast box's own; only a warning goes here
	for r: Dictionary in rows:
		if (r["defender"] as Unit).side == cur.side and a.get("heals") != true and a.item_effect == &"":
			foot = "FRIENDLY FIRE"
	if rows.is_empty() and a.item_effect != &"":   # a surface aimed at bare ground
		foot = Battle.ItemEffects.active_text(a)
	var shards := battle.shard_preview(cur, a, cell)
	if shards.get("reset", false):   # the Frostbinder's mark-and-consume, said where the player decides
		var again := "Chilled: the hit shatters the chill, %s is ready again" % a.display_name
		foot = again if foot == "" else foot + "\n" + again
	if not (shards.get("hits", []) as Array).is_empty():
		var reach := "Shards hit %d more" % (shards["hits"] as Array).size()
		foot = reach if foot == "" else foot + "\n" + reach
	if a.get("ground") == &"lightning":
		var extra := battle.victims_at(cur, a, cell).size() - battle._base_victims(cur, a, cell).size()
		if extra > 0:
			foot = "Lightning: also hits %d in water" % extra if foot == "" else foot + "\nLightning: also hits %d in water" % extra
	if not row.is_empty() and not row["explain"].is_empty():
		foot = "\n".join(PackedStringArray(row["explain"]) + (PackedStringArray([foot]) if foot != "" else PackedStringArray()))
	var forecast := UnitView.forecast(row, a, tier, rows.size() - 1, foot) if not row.is_empty() else UnitView.forecast_empty(a, tier, foot)
	return {"forecast": forecast, "primary": primary}

func _open_confirm(cur: Unit, a: Ability, cell: Vector2i, rows: Array[Dictionary], tier: int) -> void:
	var built := _forecast_at(cur, a, cell, rows, tier)
	var primary: Unit = built["primary"]
	var forecast: Dictionary = built["forecast"]
	hud.begin_confirm(primary, cell, forecast)
	hover_cell = cell
	stage.set_hover_cell(cell)
	# The face-off, step 4: an area's other targets show what the hit takes off each, over their sprites.
	var ghosts: Array = []
	for r: Dictionary in rows:
		if r["defender"] != primary:
			ghosts.append({"cell": (r["defender"] as Unit).cell, "text": UnitView.ghost_text(UnitView.forecast(r, a, tier, 0, ""))})
	stage.set_ghost_labels(ghosts)
	if primary != null:
		director.show_attack_preview(cur, primary, a)
	_push_lock_mode()   # UNIT is greyed out when the picked tile is empty
	if primary != null:
		_frame_aim(primary, FACE_OFF_LIFT_PX)   # keep the pair framed while the target panel is open, room below for the decision panel

## While aiming, the decision panel previews the attack on the hovered unit, without buttons; a click opens it for real.
## Only a plain one-click aim (no spell steps, no direction click, no move action); anything else shows nothing. Cheap: one
## forecast when the hovered tile changes, not every frame.
func _update_aim_preview() -> void:
	var cur := battle.current if battle != null else null
	var a: Ability = hud._aimed_ability() if hud.state == BattleUIScript.State.TARGET_SELECT else null
	var target := _unit_at(hover_cell)
	if cur == null or a == null or target == null or _session() != null or _aim_first != Vector2i(-999, -999) \
			or Opportunities.is_move_action(a) or a.is_charged() or not Rules.legal_aim(cur, a, cur.cell, hover_cell):
		hud.show_aim_preview({})
		return
	var rows := _forecast_rows(cur, a, hover_cell)
	if rows.is_empty():
		hud.show_aim_preview({})
		return
	hud.show_aim_preview(_forecast_at(cur, a, hover_cell, rows, Battle.skill_tier(a))["forecast"])

func _on_confirm_cancelled() -> void:
	hover_cell = _mouse_cell()   # the hover was held on the pick; the mouse may be elsewhere
	stage.set_hover_cell(hover_cell)
	director.clear_rolls()
	stage.set_ghost_labels([])
	_push_lock_mode()
	# The spell's last aim step is answered; reopen it so the next click re-aims.
	if _pending_session != null:
		_pending_session.back()
		_pending_session = null
	_update_highlights()
	stage.camera_release(AIM_CAMERA_TIME)   # back out of the face-off framing
	_update_roll_hints()   # nothing else redraws them: the battle state and the hovered tile haven't changed
	_update_aim_preview.call_deferred()   # back to aiming over the same unit: its preview, after the confirm panel closed

## aim back (Esc / right-click / B in TARGET_SELECT): undo one aim step, else drop a raised tier back to Base,
## else leave targeting.
func _aim_back() -> void:
	if _aim_first.x != -999:   # undo the direction skill's first click
		_aim_first = Vector2i(-999, -999)
		return
	if not _path_pts.is_empty():   # undo the last leg of a drawn path
		_path_pts.pop_back()
		battle.aim_path = _path_pts.duplicate()
		return
	var sess := _session()
	if sess != null and sess.back():
		_update_highlights()
		return
	var skill := _aimed_tiered_skill()
	if skill != null and aim_tier > 1:
		_set_skill_tier(skill, 1, false)   # Esc drops a raised skill tier back to Base first, as for spells
		return
	if sess != null and aim_tier > 1:
		# Nothing left to undo but a raised tier: Esc drops it back to Base (the aim restarts) and keeps the spell aimed.
		aim_tier = 1
		spell_session = null
		hud.set_aim_tier(aim_tier)
		_update_highlights()
		return
	spell_session = null
	_aim_spell = null
	stage.camera_release(AIM_CAMERA_TIME)
	battle.cancel_targeting()
	hud.aim_cancelled()

func _on_target_confirmed(_target: Unit) -> void:
	stage.set_ghost_labels([])
	_run_confirmed_attack()

func _run_confirmed_attack() -> void:
	var cur := battle.current
	var a := battle.targeting_ability
	if _pending_session != null:
		var sess := _pending_session
		_pending_session = null
		_commit_spell(sess)
	elif cur != null and a != null:
		battle.use_ability(cur, a, _pending_cell, lock_on_unit, null, _pending_dir)
		_pending_dir = Vector2i.ZERO
		_path_pts.clear()
		battle.aim_path = []
	if battle.presenting:
		await battle.presentation_finished
	if battle.state == Battle.State.TARGETING:
		battle.cancel_targeting()   # the attack was refused (the reason is in the log)
	if cur != null and battle.current == cur and not cur.is_alive() and battle.state != Battle.State.ENDED and battle.reacting == null:
		battle.end_turn()   # its own blow came back at it
	spell_session = null
	_aim_spell = null
	_queue_refresh()
	hud.attack_resolved.emit()

## World point the HUD panels follow: the unit's chest (follows hops and knockback), or a tile.
## Where the dice and the toast draw: in the UI's layer, above the HUD and the panels, below every window. A window takes them off screen,
## since they'd otherwise show around its edges. Kept between battles: each new director moves in here.
func _dice_holder() -> Control:
	if _dice_layer != null:
		return _dice_layer
	_dice_layer = Control.new()
	_dice_layer.name = "DiceLayer"
	_dice_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dice_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(_dice_layer)
	ui.move_child(_dice_layer, $UI/HUD.get_index() + 1)
	equipment_window.visibility_changed.connect(func() -> void: _dice_layer.visible = not equipment_window.visible)
	return _dice_layer

func _hud_anchor(subject: Variant) -> Vector3:
	if subject is Vector2i:
		return stage.cell_top(subject) + Vector3(0.0, 0.5, 0.0)
	var u: Unit = subject
	if u == null or not stage.has_unit(u):
		return Vector3.ZERO
	return stage.holder_of(u).global_position + (stage.unit_chest(u) - stage.unit_rest(u))

func _on_end_pressed() -> void:
	if _player_turn():
		battle.end_turn()

func _on_reaction_prompt(reactor: Unit, mover: Unit) -> void:
	reaction_prompt.open(reactor, mover)
	# Asked on the attack preview's own panel (owner, 2026-11-18): the reactor's opportunity attack on the mover, TAKE IT /
	# PASS. The prompt stays open under it (the map stays unclickable, it owns the answer) with its own box hidden.
	var a := battle._opp_ability(reactor)
	if a == null:
		return
	var row := AttackForecast.build(reactor, mover, a, Rules.Mode.NORMAL, battle.units)
	var fc := UnitView.forecast(row, a, 1, 0, "
".join(PackedStringArray(row["explain"])))
	reaction_prompt.set_box_visible(false)
	hud.show_reaction(fc, "%s MAY STRIKE %s" % [reactor.unit_name.to_upper(), mover.unit_name.to_upper()],
			func(take: bool) -> void: reaction_prompt.answer(take))

## Units that may react light up on the map. Click one there or on the prompt. Pointing at a name shows that unit.
func _on_instant_prompt(candidates: Array, victim: Unit, stacks: int, defending: bool, physical: bool) -> void:
	_react_pick = candidates
	_center_on(candidates[0])
	_queue_refresh()
	_update_highlights()
	reaction_prompt.open_pick(candidates, victim, stacks, defending, physical, Battle.Tuning.REACTION_AP)

func _on_reactor_picked(u: Unit) -> void:
	_react_pick = []
	reaction_prompt.close()
	_update_highlights()
	battle.pick_reactor(u)

func _on_reaction_answered(take_it: bool) -> void:
	battle.answer_reaction(take_it)

func _on_battle_ended(player_won: bool) -> void:
	if battle.presenting:
		await battle.presentation_finished
	banner.show_result(player_won)
	reaction_prompt.close()
	_queue_refresh()
	if external:
		await get_tree().create_timer(RESULT_HOLD).timeout
		external_ended.emit(player_won)
		return
	if RunState.active:
		_leave_battle(player_won)

# --- Equipment ---------------------------------------------------------------

## Esc on your turn, before anything else has happened: the walk is taken back.
func undo_move() -> bool:
	if battle == null or not _player_turn() or not battle.undo_move():
		return false
	Sound.play(&"ui_back")
	stage.settle_unit(battle.current)
	_center_on(battle.current)
	_queue_refresh()
	return true

func _is_equipment_key(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B

## Opens the equipment window for `unit` (null = whoever's turn it is). The unit whose turn it is can be edited
## while idle, paying AP; enemies, and your other units, are a read-only preview, since a move spends the mover's AP.
## Set by a host with spatial member panels (explore_view: ScreenHost.open_in_fight): (unit, kind, battle, editable unit).
## Unset (the combat preview): the equipment window.
var member_panels := Callable()

func _open_equipment(unit: Unit) -> void:
	if battle == null:
		if external and unit != null:   # exploring: gear can be changed freely
			equipment_window.open(unit, party_bag, true, false)
		return
	if _busy():
		return
	var target: Unit = unit if unit != null else battle.current
	if target == null:
		return
	var editable := target == battle.current and target.side == Unit.Side.PLAYER and _player_turn() and battle.state != Battle.State.MOVING
	var note := ""
	if target.side == Unit.Side.PLAYER and not editable:
		note = "Preview only. A unit's gear can be changed on its own turn."
	elif target.side == Unit.Side.ENEMY:
		note = "Enemy gear is preview only."
	if editable and battle.state == Battle.State.TARGETING:
		battle.cancel_targeting()
		hud.aim_cancelled()
	if not member_panels.is_valid():
		_own_member_panels()   # a fight outside exploration: the same spatial panels, not the old window (owner, 2026-11-19)
	if member_panels.is_valid():
		# The spatial member panels (owner, 2026-11-17): gear or skills beside the unit, the fight's rules in them.
		var kind: StringName = &"skills" if equipment_window.next_page == 1 else &"bag"
		equipment_window.next_page = -1
		member_panels.call(target, kind, battle, battle.current if editable else null)
		return
	equipment_window.set_battle(battle)
	equipment_window.open(target, party_bag, editable)
	if note != "":
		equipment_window.show_note(note)

## A fight that is not inside exploration (the combat preview, a standalone battle) has no exploration view to open the
## member panels: it gets its own ScreenHost, fed by a small view of this battle (fight_screen_view.gd).
func _own_member_panels() -> void:
	var adapter: Node = load("res://scripts/battle/fight_screen_view.gd").new()
	adapter.stage = stage
	adapter.battle_view = self
	add_child(adapter)
	var host: Node = load("res://scripts/explore/screen_host.gd").new()
	add_child(host)
	host.setup(adapter)
	member_panels = func(u, kind: StringName, b, who) -> void:
		adapter.refresh(b)
		host.open_in_fight(u, kind, b, who)

## A member panel closed in a fight (ScreenHost): as the equipment window's close did, the HUD back to its menu, any
## stale aim dropped, everything redrawn (a gear move or a memory change rebuilt the unit's abilities).
func member_panels_closed() -> void:
	hud.inventory_closed.emit()
	_on_equipment_changed(null)

## Gear changed: the unit's ability list was rebuilt, so any aim in progress is stale.
func _on_equipment_changed(_unit: Unit) -> void:
	if battle == null:
		return
	if battle.state == Battle.State.TARGETING:
		battle.cancel_targeting()
		hud.aim_cancelled()
	_queue_refresh()

# --- Input and highlights ----------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	# The equipment window is modal: it swallows everything except the keys that close it.
	if equipment_window.visible:
		if event.is_action_pressed("ui_cancel") or _is_equipment_key(event):
			equipment_window.close()
			get_viewport().set_input_as_handled()
		return
	if battle == null:
		return
	if hud.state == BattleUIScript.State.INVENTORY and member_panels.is_valid():
		return   # a member panel is open beside a unit: the board waits, as it did behind the equipment window
	if event is InputEventKey and event.keycode == DANGER_KEY and not event.echo:
		_danger_held = event.pressed
		_update_highlights()
		return
	if _aim_tier_key(event):   # 1 2 3 while a tiered spell is aimed: its tier, before they are weapon keys
		get_viewport().set_input_as_handled()
		return
	# The HUD state machine gets first refusal (menu navigation, Back, log advance, confirm panel).
	if hud.handle_input(event):
		get_viewport().set_input_as_handled()
		return
	if _is_equipment_key(event):
		_open_equipment(_unit_at(hover_cell))
		return
	if event.is_action_pressed("ui_cancel") and undo_move():
		get_viewport().set_input_as_handled()
		return
	var aiming: bool = hud.state == BattleUIScript.State.TARGET_SELECT
	if event is InputEventMouseMotion:
		var c := _mouse_cell()
		# While a pick waits for Confirm, the hover stays on it (owner, 2026-11-27): the marker, the cards and the hints do
		# not wander off with the mouse. Clicks still read where the mouse is.
		if c != hover_cell and not _confirming():
			hover_cell = c
			if aiming and _session() != null:
				spell_session.hover(c)
			_update_highlights()
			_update_move_preview()
			_update_ground_label()
			hud.set_hover_unit(_unit_at(c))
			_update_roll_hints()
			stage.set_hover_cell(c)
			_update_move_arrow()
			_update_aim_preview()
	elif event is InputEventMouseButton and event.pressed:
		var clicked := _unit_at(_mouse_cell())
		if not _react_pick.is_empty():
			if event.button_index == MOUSE_BUTTON_LEFT and _react_pick.has(clicked):
				_on_reactor_picked(clicked)
			return
		# Clicking a unit opens its gear, except while aiming (then the click picks a target).
		if event.button_index == MOUSE_BUTTON_LEFT and clicked != null and battle.state != Battle.State.TARGETING:
			_open_equipment(clicked)
		elif _player_turn() and event.button_index == MOUSE_BUTTON_LEFT:
			if aiming:
				_target_click(_mouse_cell())
			elif hud.state == BattleUIScript.State.ROOT_MENU:   # clicking a blue tile walks there, no MOVE button
				if battle.state != Battle.State.WAIT_INPUT or _can_walk_to(battle.current, _mouse_cell()):
					battle.handle_cell_click(_mouse_cell(), lock_on_unit)
				_update_move_preview()
	elif event is InputEventKey and event.pressed and not event.echo and aiming and _player_turn():
		if event.keycode == KEY_Z:
			_set_lock_mode(not lock_on_unit)   # same as the TILE / UNIT buttons on the forecast box
		elif event.keycode == KEY_X and battle.current != null:
			_set_wind(not WeaponVariants.wind_on(battle.current))   # same as the WIND button
	elif event.is_action_pressed("ui_accept") and aiming and _player_turn() and _session() != null:
		# Enter skips an optional aim step (the pivot, a fork).
		if spell_session.skip():
			_begin_spell_confirm(spell_session)

## The current unit's dice are always up beside its profile: what it would roll with what it holds, or with the skill it is aiming. Point at an enemy and they answer for
## that enemy: its AC beside its profile, and any Advantage or Disadvantage on the dice. Point at a tile you can walk to and they answer for the enemy you could reach
## from there, as if you stood on it. The attack's own cards take over while it plays.
func _update_roll_hints() -> void:
	if director == null or battle == null or _busy() or hud.showing_attack_preview():
		return
	if battle.state == Battle.State.ENDED or battle.current == null:
		director.clear_rolls()
		return
	if not [BattleUIScript.State.ROOT_MENU, BattleUIScript.State.TARGET_SELECT, BattleUIScript.State.IDLE].has(hud.state):
		return
	var cur := battle.current
	var weapon = cur.weapon_for(null)
	var a: Ability = battle.targeting_ability if battle.state == Battle.State.TARGETING and battle.targeting_ability != null else (weapon.ability if weapon != null else null)
	if a == null or Opportunities.is_move_action(a):
		director.clear_rolls()
		return
	var hovered := _unit_at(hover_cell)
	if hovered != null and hovered.side != cur.side:
		director.show_attack_preview(cur, hovered, a, false)
		return
	if _player_turn() and hud.state == BattleUIScript.State.ROOT_MENU and battle.state == Battle.State.WAIT_INPUT and hovered == null and _can_walk_to(cur, hover_cell):
		var foe := _enemy_in_reach_from(cur, hover_cell, a)
		if foe != null:
			var was := {"cell": cur.cell, "height": cur.height, "moved": cur.moved}
			cur.cell = hover_cell
			cur.height = grid.height_at(hover_cell)
			cur.moved = true
			hud.set_hover_unit(foe)
			director.show_attack_preview(cur, foe, a, false)
			cur.cell = was["cell"]
			cur.height = was["height"]
			cur.moved = was["moved"]
			return
	director.show_attack_preview(cur, null, a, false)

## On the player's turn, nothing aimed, over a tile it can reach: an arrow along the way it would walk.
func _update_move_arrow() -> void:
	if battle == null:
		return
	var cur := battle.current
	if cur != null and _player_turn() and not _busy() and hud.state == BattleUIScript.State.ROOT_MENU and battle.state == Battle.State.WAIT_INPUT and _can_walk_to(cur, hover_cell):
		var info := grid.reach(cur.cell, cur.walk_budget(), cur.jump, battle.occupied(cur), battle.move_costs_for(cur))
		var path: Array = [cur.cell]
		path.append_array(grid.path_to(info["prev"], cur.cell, hover_cell))
		stage.set_move_arrow(path)
		return
	stage.set_move_arrow([])

## One click walks at most WALK_MAX_AP. Only the player's clicks are held to it: the AI still plans over its whole budget.
func _can_walk_to(cur: Unit, cell: Vector2i) -> bool:
	var reach := battle.reachable_cells(cur)
	return cell != cur.cell and reach.has(cell) and cur.ap_for_tiles(int(reach[cell])) <= WALK_MAX_AP

## The closest enemy `a` could hit from `cell`, or null.
func _enemy_in_reach_from(cur: Unit, cell: Vector2i, a: Ability) -> Unit:
	var best: Unit = null
	for e: Unit in battle.units:
		if e.is_alive() and e.side != cur.side and Rules.legal_aim(cur, a, cell, e.cell) and (best == null or Grid.distance(cell, e.cell) < Grid.distance(cell, best.cell)):
			best = e
	return best

## Hovering a blue tile on the player's turn marks its AP on the AP bar; anywhere else clears it.
func _update_move_preview() -> void:
	var cost := 0.0
	var cur := battle.current
	if cur != null and _player_turn() and hud.state == BattleUIScript.State.ROOT_MENU and battle.state == Battle.State.WAIT_INPUT and _can_walk_to(cur, hover_cell):
		cost = cur.ap_for_tiles(int(battle.reachable_cells(cur)[hover_cell]))
	hud.set_move_preview(cost)

## Highlights are rebuilt once at the end of the frame, not inside the signal that asked.
## Battle emits state_changed(TARGETING) before it assigns targeting_ability, so a
## synchronous rebuild would see TARGETING with no ability.
func _update_highlights() -> void:
	if _highlights_queued:
		return
	_highlights_queued = true
	_rebuild_highlights.call_deferred()

## The flight of the shot being aimed or confirmed, cut where something blocks it (stage_3d.gd set_shot_path).
func _update_shot_path() -> void:
	var cur := battle.current if battle != null else null
	var a: Ability = battle.targeting_ability if battle != null and battle.state == Battle.State.TARGETING else null
	var cell := _pending_cell if cur != null and _confirming() else hover_cell
	if cur == null or a == null or _busy() or not _player_turn() or not Battle.flies(a) or cell == cur.cell \
			or not grid.has_tile(cell) or not Rules.legal_aim(cur, a, cur.cell, cell):
		stage.set_shot_path(Vector3.ZERO, Vector3.ZERO, false)
		return
	var from := stage.unit_head(cur)
	var target := _unit_at(cell)
	var to := stage.unit_head(target) if target != null else stage.cell_top(cell) + Vector3(0.0, 0.4, 0.0)
	var stop := battle.blocked_shot(cur, a, cell)
	var straight: bool = Rules.form_of(cur, a).get("shape", &"") in [&"line", &"first"]
	stage.set_shot_path(from, to, not straight, Vector3.INF if stop == Battle.NO_STOP else stage.cell_top(stop))

## Colours: blue reachable, red range, deep red hit, yellow current.
## Later entries win when two layers cover one cell.
func _rebuild_highlights() -> void:
	_highlights_queued = false
	if stage == null or grid == null:
		return
	_update_shot_path()
	if _busy():   # an animation is playing: only what is about to land stays painted (charges, Tremor sequences)
		var pending := {}
		if battle != null:
			_charge_highlights(pending)
			director.show_tremor(battle.tremor_props())
			_tile_marks = battle.tremor_marks()   # said in the tile tip on hover, not floating over the tiles
		stage.set_highlights(pending)
		return
	var colors := {}
	if battle != null:
		_threat_tint(colors)
		if battle.current != null and _player_turn() and battle.beside_opportunity(battle.current.cell):
			for c: Vector2i in battle.opportunity["cells"]:
				colors[c] = HL_OPPORTUNITY
	var aim_marks: Array = []   # a Firebrand spell that lands later: its ticks over each tile, while aiming
	if battle != null and battle.current != null and battle.state != Battle.State.ENDED:
		var cur := battle.current
		if _player_turn():
			if battle.state == Battle.State.WAIT_INPUT:
				var reach := battle.reachable_cells(cur)
				for c: Vector2i in reach.keys():
					if _can_walk_to(cur, c):
						colors[c] = _reach_color(cur.ap_for_tiles(int(reach[c])))
			elif battle.state == Battle.State.TARGETING and battle.targeting_ability != null:
				var a := battle.targeting_ability
				var sess := _session()
				if sess != null:
					_spell_highlights(sess, colors)
				elif a.get("duel") == &"throw" and _aim_first.x != -999:
					_throw_highlights(colors)
				elif a.get("duel") == &"corner" and _aim_first.x != -999:
					_corner_highlights(cur, a, colors)
				else:
					if a.get("duel") in [&"corner", &"throw"]:
						battle._aim_dir = Vector2i.ZERO   # no side picked yet: the L shows to the right, as it would land
					var moves: bool = a.get("op") == &"dash" or a.get("op") == &"jump" or a.get("duel") in [&"hop", &"step"]   # a place to land, not something to hit
					var range_color := HL_MOVE_RANGE if moves else HL_RANGE
					var aim_color := HL_MOVE_TARGET if moves else HL_AREA
					for c: Vector2i in grid.heights.keys():
						if grid.is_aim_tile(c) and Rules.legal_aim(cur, a, cur.cell, c):
							colors[c] = range_color
					if grid.can_aim_at(hover_cell) and Rules.legal_aim(cur, a, cur.cell, hover_cell):
						var shaped := battle.aim_cells(cur, a, hover_cell)   # the skill's real shape: a line, wall, square, sequence
						if not shaped.is_empty():
							for c: Vector2i in shaped:
								if grid.is_aim_tile(c):
									colors[c] = aim_color
						else:
							for c: Vector2i in grid.heights.keys():
								if grid.is_aim_tile(c) and Grid.distance(hover_cell, c) <= maxi(a.area_radius, a.effect_radius):
									colors[c] = aim_color
							for c: Vector2i in Rules.hit_cells(cur, a, cur.cell, hover_cell):   # a weapon's shape
								if grid.is_aim_tile(c):
									colors[c] = aim_color
						if a.get("aims_tile") != true:
							for u: Unit in battle.victims_at(cur, a, hover_cell):   # whoever a unit-picking shape takes (Triage, Mend Chain, a cone)
								colors[u.cell] = aim_color
						for c: Vector2i in battle.aim_sweet(cur, a, hover_cell):   # a Firebrand spell's Sweet Spots: two steps up
							if grid.is_aim_tile(c):
								colors[c] = HL_SWEET
						aim_marks = battle.aim_marks(cur, a, hover_cell)
						var shards := battle.shard_preview(cur, a, hover_cell)   # where its shards fly, whom they reach, and the Chilled reset
						for c: Vector2i in shards.get("paths", []):
							if grid.is_aim_tile(c) and colors.get(c) != aim_color:
								colors[c] = HL_SPELL_ECHO
						for c: Vector2i in shards.get("hits", []):
							colors[c] = aim_color
						if shards.get("reset", false):
							aim_marks.append({"cell": hover_cell, "text": "READY"})
						for c: Vector2i in battle.aim_origins(cur, a, hover_cell):   # it starts from there, not from the caster
							colors[c] = HL_ORIGIN
		colors[cur.cell] = HL_CURRENT
	if battle != null:
		_charge_highlights(colors)
	for u: Unit in _react_pick:
		colors[u.cell] = HL_OPPORTUNITY
	stage.set_highlights(colors)
	if battle != null:
		director.show_tremor(battle.tremor_props())
		_tile_marks = battle.tremor_marks() + aim_marks   # ticks left on each tile a Tremor sequence will hit: in the tile tip

## Corner Flare's second click: the corner picked, the two sides it can turn, and the L toward the one under the cursor.
func _corner_highlights(cur: Unit, a: Ability, colors: Dictionary) -> void:
	var ahead := battle._axis_dir(battle.duel_origin(cur, a as SkillDef, _aim_first), _aim_first)
	var side := hover_cell - _aim_first
	for e: Vector2i in [Vector2i(-ahead.y, ahead.x), Vector2i(ahead.y, -ahead.x)]:
		if grid.is_aim_tile(_aim_first + e):
			colors[_aim_first + e] = HL_RANGE
	battle._aim_dir = side if absi(side.x) + absi(side.y) == 1 and side != ahead and side != -ahead else Vector2i.ZERO
	for c: Vector2i in battle.aim_cells(cur, a, _aim_first):
		if grid.is_aim_tile(c):
			colors[c] = HL_AREA
	for c: Vector2i in battle.aim_sweet(cur, a, _aim_first):
		if grid.is_aim_tile(c):
			colors[c] = HL_SWEET

## Orb Throw's second click: the orb picked, the free tiles it can fly to, and the blast within 1 of the one under the cursor.
func _throw_highlights(colors: Dictionary) -> void:
	var lands := battle.throw_landings(_aim_first)
	for c: Vector2i in lands:
		if grid.is_aim_tile(c):
			colors[c] = HL_RANGE
	colors[_aim_first] = HL_SPELL_PATH
	if lands.has(hover_cell):
		for c: Vector2i in grid.heights.keys():
			if grid.is_aim_tile(c) and Grid.distance(c, hover_cell) <= 1:
				colors[c] = HL_AREA

## Charging spells paint over walk and range tiles, so a tile about to be hit never reads as safe. Only the aim under the cursor stays on top.
func _charge_highlights(colors: Dictionary) -> void:
	for cast: Battle.PendingCast in battle.pending_casts:
		for c: Vector2i in battle.cast_cells(cast):
			if not colors.get(c) in [HL_AREA, HL_SWEET, HL_MOVE_TARGET, HL_SPELL_ECHO, HL_SPELL_PATH]:
				colors[c] = HL_PENDING
	for cast: Battle.PendingCast in battle.pending_casts:
		colors[cast.caster.cell] = HL_CHARGER
	for c: Vector2i in battle.orb_pulse_tiles():   # a Firebrand orb's Pulse: a lighter warning, it comes every 10 ticks
		var was: Variant = colors.get(c)
		if was == null or was == HL_RANGE or (was is Color and Color(was, 1.0) == Color(HL_REACH, 1.0)):   # over empty, range and walk tiles only
			colors[c] = HL_PULSE
	for c: Vector2i in battle.sequence_cells():   # Tremor's tick sequences, boulders and dives: about to be hit
		if not colors.get(c) in [HL_AREA, HL_SWEET, HL_MOVE_TARGET, HL_SPELL_ECHO, HL_SPELL_PATH]:
			colors[c] = HL_PENDING

## The walk's AP shows on the ground: the further it costs, the fainter the blue.
func _reach_color(ap_cost: float) -> Color:
	return Color(HL_REACH, HL_REACH_ALPHA[clampi(int(ap_cost), 0, HL_REACH_ALPHA.size() - 1)])

## Dash, Jump, Disengage, Pass: no forecast to read, so the click is the commitment.
func _commit_move_action(cur: Unit, a: Ability, cell: Vector2i) -> void:
	stage.camera_release(AIM_CAMERA_TIME)
	if a.get("op") == &"pass":
		battle.pass_energy(cur, _unit_at(cell), _pass_index)
	else:
		battle.use_ability(cur, a, cell)
	_pass_index = -1
	battle.cancel_targeting()
	hud.aim_cancelled()

## A Battery pip was clicked: aim Pass Energy with that pip.
func _on_energy_pip_chosen(index: int) -> void:
	var cur := battle.current
	if cur == null or not _player_turn():
		return
	for i in cur.abilities.size():
		if cur.abilities[i].get("op") == &"pass":
			_pass_index = index
			hud.pick_action(i)
			return

var _ground_waiting := false   # a ground change arrived mid-animation: drawn once the animation is over
const GROUND_WAIT_CAP_MS := 4000   # nothing holds the ground back longer than this

## The ground follows the rules, but not ahead of the picture: what a cast or a landing lays (fire, water, ice, stone) appears
## once its animation is done, the action played out and every water, ice or fire landing finished (CombatDirector.busy,
## effects_running), not the moment the rules lay it. Owner, 2026-11-16: water tiles appeared before the water reached them.
func _on_ground_changed() -> void:
	if _ground_waiting:
		return
	if director != null and (director.busy or director.effects_running > 0):
		_ground_waiting = true
		var start := Time.get_ticks_msec()
		while (director.busy or director.effects_running > 0) and Time.get_ticks_msec() - start < GROUND_WAIT_CAP_MS and is_inside_tree():
			await get_tree().process_frame
		_ground_waiting = false
	var drawn := {}
	for c: Vector2i in battle.field.tiles:
		drawn[c] = battle.field.tiles[c]["id"]
	for c: Vector2i in battle.field.burning_cells():
		drawn[c] = &"fire"
	for c: Vector2i in battle.crystal_cells():
		drawn[c] = &"crystal"
	stage.set_surfaces(drawn)
	stage.sync_heights()   # raised or sunken ground moves who stands on it
	_update_ground_label()
	_update_highlights()

## Hovering a tile says what is on it and how long it lasts, a Tremor about to land there, and a walk's warning: in the tile
## tip beside the mouse, never as words floating on the tiles (owner, 2026-11-19).
var _tile_marks: Array = []   # [{cell, text}]: Tremor ticks per tile (Battle.tremor_marks and the aim's own)

func _update_ground_label() -> void:
	if battle == null:
		return
	var text := ""
	var id := battle.field.surface_at(hover_cell)
	if id != &"":
		var left := battle.field.rounds_left(hover_cell)
		text = String(id).capitalize() if left < 0 else "%s, %d round%s" % [String(id).capitalize(), left, "" if left == 1 else "s"]
	for m: Dictionary in _tile_marks:
		if m.get("cell") == hover_cell:
			var tremor := "Tremor lands in %s" % str(m.get("text", ""))
			text = tremor if text == "" else text + "
" + tremor
	var cur := battle.current
	if cur != null and _player_turn() and battle.state == Battle.State.WAIT_INPUT:
		var info := grid.reach(cur.cell, cur.walk_budget(), cur.jump, battle.occupied(cur), battle.move_costs_for(cur))
		if _can_walk_to(cur, hover_cell):
			var burns := 0
			for c: Vector2i in grid.path_to(info["prev"], cur.cell, hover_cell):
				if battle.field.surface_at(c) == &"fire":
					burns += 1
			if burns > 0:
				text = "Path crosses fire: about %d damage" % roundi(burns * 3.5)
	if ground_line.is_valid():
		ground_line.call(text)
	else:
		hud.show_tile_tip(text)

func _on_unit_joined(u: Unit) -> void:
	stage.add_unit(u)
	var joined: Array[Unit] = [u]
	_face_opponents(joined)
	_queue_refresh()

## What an enemy can reach, never what it will do (no intent display): the hovered enemy's move and attack tiles; holding V, every enemy's attack tiles.
func _threat_tint(colors: Dictionary) -> void:
	if _danger_held:
		for u: Unit in battle.units:
			if u.is_alive() and u.side != Unit.Side.PLAYER:
				for c: Vector2i in AiBrain.threat_cells(grid, u, battle.occupied(u))["attack"]:
					colors[c] = HL_RANGE
	var hovered := _unit_at(hover_cell)
	if hovered != null and hovered.side != Unit.Side.PLAYER and battle.state != Battle.State.TARGETING:   # aiming shows the weapon's shape alone
		var threat := AiBrain.threat_cells(grid, hovered, battle.occupied(hovered))
		for c: Vector2i in threat["attack"]:
			colors[c] = HL_RANGE
		for c: Vector2i in threat["move"]:
			colors[c] = HL_REACH

## Spell aiming colours: the range diamond while picking a unit / tile, then the spell's own preview
## (deep red full strength, cyan reduced, yellow path) and the tiles already drawn.
func _spell_highlights(sess: SpellTargeting, colors: Dictionary) -> void:
	var step := sess.current_step()
	if step != null and (step.kind == step.Kind.UNIT or step.kind == step.Kind.TILE):
		for c: Vector2i in grid.heights.keys():
			if grid.is_aim_tile(c) and Grid.distance(battle.current.cell, c) <= sess.ctx.spell.range_tiles:
				colors[c] = HL_RANGE
	for row: Dictionary in sess.preview().cells:
		match String(row["tag"]):
			"main":
				colors[row["cell"]] = HL_AREA
			"echo":
				colors[row["cell"]] = HL_SPELL_ECHO
			_:
				colors[row["cell"]] = HL_SPELL_PATH
	for c: Vector2i in sess.draft:
		colors[c] = HL_SPELL_PATH
