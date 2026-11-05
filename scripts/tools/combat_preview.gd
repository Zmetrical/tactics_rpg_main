extends Node3D
## The combat test bench: no world, no run, no save. Run scenes/run/combat_preview.tscn (F6). Build new combat here first: running the game generates a world.
## One skill: pick a weapon or skill, set up the target, press Use, and watch it play on the real Battle, Rules and CombatDirector. Spells with an aim plan
## (scripts/spells/) are not listed, and a charged skill lands at once.
## Full fight: pick a party and enemies, and play the real BattleView with its whole HUD, turn order and enemy AI. The AI can play your party, to watch.
## The attacker is the class that suits the ability's stat. A skill keeps the weapon picked last if it can use it, else takes the first it can.
## Debug: COMBAT_PREVIEW_PICK=<part of a name> opens that entry, COMBAT_PREVIEW_SHOT=<path> uses it once and saves a picture, COMBAT_PREVIEW_TEST=1 uses every entry and prints the count,
## COMBAT_PREVIEW_FIGHT=<path> runs a full fight with the AI on both sides and saves pictures of the attack preview and the roll,
## COMBAT_PREVIEW_HINTS=<path> stands a Fighter beside an enemy and saves what hovering a tile and aiming at it look like. COMBAT_PREVIEW_WEAPON=<item file> arms it first.
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const AttackForecast = preload("res://ui/hud/attack_forecast.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const UnitPanelScene = preload("res://ui/hud/unit_panel_3d.tscn")
const UnitPanel3D = preload("res://ui/hud/unit_panel_3d.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemPassive = preload("res://scripts/inventory/item_passive.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const StatusText = preload("res://ui/inventory/status_text.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

const ITEMS := "res://data/items"
const THEME := "res://ui/theme/tactics_theme.tres"
const BattleScene = preload("res://scenes/battle.tscn")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const RunStateScript = preload("res://scripts/run/run_state.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")

const FIGHT_MAP := Vector2i(15, 11)
const PARTY_FILES: Array[String] = ["fighter", "ranger", "mage", "acolyte", "knight", "war_priest"]
const ENEMY_FILES: Array[String] = ["goblin", "goblin_archer", "bandit", "deserter", "crossbowman", "hedge_mage", "orc", "knight", "war_priest", "orc_warlord"]
const MAX_OF_ONE := 3
## Same shape as SETUP, for the full fight.
const FIGHT_SETUP := [
	["level", "Party level", ["1", "4", "7"]],
	["terrain", "Terrain", ["Flat", "Hills", "Oil and water"]],
	["pilot", "Your party is played by", ["You", "The AI"]],
	["die_fight", "Force the die", ["Random", "20 crit", "1 miss"]],
]
const FIGHT_SHOTS := 8
const MAP := Vector2i(11, 7)
const TARGET_CELL := Vector2i(6, 3)
const MAX_GAP := 5          # how far back a long reach stands, so both ends stay in frame
const TOUGH_HP := 500       # Target HP "Tough": lives through any hit, so its statuses can be read
const GUARD_POINTS := 10    # Target guard: the pool the choice fills
const LOG_LINES := 12
const ATTACKER_BY_STAT := {Ability.Stat.INT: "mage", Ability.Stat.WIS: "acolyte", Ability.Stat.DEX: "ranger"}

## key, label, choices. The first choice starts picked. Changing any of them sets the arena up again.
const SETUP := [
	["armor", "Target armor", ["Unarmored", "Mail", "Plate"]],
	["hp", "Target HP", ["Full", "Under half", "Tough"]],
	["guard", "Target guard", ["None", "Armor", "Barrier"]],
	["stacks", "Shred + Fracture", ["0", "1", "3", "5"]],
	["status", "Target status", ["None", "Exposed", "Wet"]],
	["ground", "Under target", ["None", "Oil", "Fire", "Water", "Ice", "Smoke", "Brambles", "Rubble"]],
	["side", "Attack from", ["Front", "Behind"]],
	["height", "Attacker stands", ["Level", "Higher", "Lower"]],	
	["ally", "Ally beside attacker", ["No", "Yes"]],
	["foe", "Enemy beside attacker", ["No", "Yes"]],
	["other", "Other enemy", ["None", "Behind target", "Beside target"]],
	["moved", "Attacker moved", ["No", "Yes"]],
	["die", "Force the die", ["Random", "20 crit", "1 miss"]],
]

var entries: Array[Dictionary] = []   # {label, words, item or skill, button}
var shown: Array[int] = []
var current := -1
var weapon: Item = null
var skill: Ability = null
var choice := {}                      # SETUP key -> the picked choice's text

var stage: Stage3D = null
var battle: Battle = null
var director: CombatDirector = null
var attacker: Unit = null
var target: Unit = null
var units: Array[Unit] = []
var log_lines: Array[String] = []

var search: LineEdit
var count_label: Label
var list: VBoxContainer
var scroll: ScrollContainer
var card_holder: Control
var forecast_label: Label
var state_label: Label
var log_label: Label
var use_button: Button
var bench_root: Control
var attacker_panel: UnitPanel3D
var target_panel: UnitPanel3D
var fight_setup: Control
var fight_note: Label
var end_button: Button
var tabs: HBoxContainer
var view: Node = null                 # the running full fight
var fight_turns := 0
var party_count := {"fighter": 1, "ranger": 1, "mage": 1, "acolyte": 1}
var enemy_count := {"goblin": 2, "crossbowman": 1, "orc": 1}


func _ready() -> void:
	_build_ui()
	_build_fight_ui()
	_scan()
	_filter("")
	if entries.is_empty():
		return
	var pick := OS.get_environment("COMBAT_PREVIEW_PICK").to_lower()
	var at := entries.find_custom(func(e: Dictionary) -> bool: return pick != "" and String(e["words"]).contains(pick))
	show_entry(maxi(at, 0))
	if OS.get_environment("COMBAT_PREVIEW_HINTS") != "":
		_hint_shots(OS.get_environment("COMBAT_PREVIEW_HINTS"))
	elif OS.get_environment("COMBAT_PREVIEW_FIGHT") != "":
		_fight_shots(OS.get_environment("COMBAT_PREVIEW_FIGHT"))
	elif OS.get_environment("COMBAT_PREVIEW_TEST") != "":
		_test_all()
	elif OS.get_environment("COMBAT_PREVIEW_SHOT") != "":
		_shot(OS.get_environment("COMBAT_PREVIEW_SHOT"))


func _unhandled_input(event: InputEvent) -> void:
	if not bench_root.visible:
		return
	if event is InputEventMouseButton and event.pressed:
		search.release_focus()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT:
				_step(-1)
			KEY_RIGHT:
				_step(1)
			KEY_ENTER, KEY_F:
				use()
			KEY_N:
				next_turn()
			KEY_R:
				_setup_arena()
			KEY_SLASH:
				search.grab_focus()
				search.edit()
				get_viewport().set_input_as_handled()


# --- The list -------------------------------------------------------------------------------------------------------------

func _scan() -> void:
	var weapons: Array[Item] = []
	for f in DirAccess.get_files_at(ITEMS):
		var it := load(ITEMS.path_join(f.trim_suffix(".remap"))) as Item if f.trim_suffix(".remap").ends_with(".tres") else null
		if it != null and it.is_weapon() and it.weapon_type != Weapons.Type.NONE and it.ability != null:
			weapons.append(it)
	weapons.sort_custom(func(a: Item, b: Item) -> bool:
		return a.display_name < b.display_name if a.weapon_type == b.weapon_type else a.weapon_type < b.weapon_type)
	for it in weapons:
		var family := Weapons.type_name(it.weapon_type)
		_add_entry({"label": "%s: %s" % [family, it.display_name], "item": it, "words": ("weapon %s %s %s" % [family, it.display_name, it.school]).to_lower()})
	for s in SkillCatalog.all():
		var school := String(s.discipline).capitalize()
		var tag := " (consumes)" if s.consumes_stacks else ""
		_add_entry({"label": "%s: %s%s" % [school, s.display_name, tag], "skill": s,
				"words": ("skill %s %s %s" % [school, s.display_name, tag]).to_lower()})


func _add_entry(e: Dictionary) -> void:
	var i := entries.size()
	var b := Button.new()
	b.text = String(e["label"])
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.pressed.connect(show_entry.bind(i))
	list.add_child(b)
	e["button"] = b
	entries.append(e)


## All the words must appear ("sword", "skill cinder", "consumes").
func _filter(text: String) -> void:
	var words := text.to_lower().split(" ", false)
	shown.clear()
	for i in entries.size():
		var ok := true
		for w in words:
			if not String(entries[i]["words"]).contains(w):
				ok = false
				break
		(entries[i]["button"] as Button).visible = ok
		if ok:
			shown.append(i)
	count_label.text = "%d found" % shown.size()


func _step(by: int) -> void:
	if shown.is_empty():
		return
	var at := shown.find(current)
	show_entry(shown[0] if at < 0 else shown[posmod(at + by, shown.size())])


func show_entry(i: int) -> void:
	if current >= 0:
		(entries[current]["button"] as Button).set_pressed_no_signal(false)
	current = i
	var e := entries[i]
	var b := e["button"] as Button
	b.set_pressed_no_signal(true)
	scroll.ensure_control_visible.call_deferred(b)
	if e.has("item"):
		weapon = e["item"]
		skill = null
	else:
		skill = e["skill"]
		_fit_weapon()
	log_lines.clear()
	_setup_arena()


## A skill keeps the weapon in hand if it can use it, else takes the first it can. Magic prefers the staff of its own school.
func _fit_weapon() -> void:
	var need: Array = skill.get("required_weapons") if skill.get("required_weapons") != null else []
	var own: Variant = skill.get("discipline")
	for e in entries:
		if not e.has("item"):
			continue
		var it: Item = e["item"]
		if not need.is_empty() and need.has(it.weapon_type) and (weapon == null or not need.has(weapon.weapon_type)):
			weapon = it
		elif need.is_empty() and skill.damage_type == Ability.DamageType.MAGICAL and it.school != &"" and it.school == own:
			weapon = it
	if weapon == null:
		weapon = entries[0].get("item")


func _action() -> Ability:
	return skill if skill != null else weapon.ability


# --- The arena ------------------------------------------------------------------------------------------------------------

## Attacks land this face while a test asks for it, so a crit or a miss can be looked at on demand.
func _force_die(picked: String) -> void:
	Rules.forced_d20 = int(picked.split(" ")[0]) if picked != "Random" else 0


func _clear_arena() -> void:
	attacker_panel.hide_panel()   # they follow this stage's camera
	target_panel.hide_panel()
	if director != null:
		director.free()
		director = null
	if stage != null:
		stage.free()
		stage = null

## A fresh stage, battle and units for the current entry and setup.
func _setup_arena() -> void:
	if director != null and director.busy:
		return
	_clear_arena()
	_force_die(choice["die"])
	var ab := _action()
	var gap := clampi(ab.range_tiles, 1, MAX_GAP)   # a weapon's shape and minimum range are read by the rules from here on
	var at := TARGET_CELL - Vector2i(gap, 0)
	var grid := Grid.new()
	for x in MAP.x:
		for y in MAP.y:
			grid.set_tile(Vector2i(x, y), 0)
	if choice["height"] == "Higher":
		grid.set_tile(at, 1)
	elif choice["height"] == "Lower":
		grid.set_tile(TARGET_CELL, 1)
	attacker = _unit(ATTACKER_BY_STAT.get(ab.stat, "fighter"), Unit.Side.PLAYER, at, grid)
	attacker.equipment.limit_label = ""   # any weapon can be tried in any hands
	attacker.equipment.unequip(Equipment.Slot.PRIMARY)
	attacker.equipment.unequip(Equipment.Slot.SECONDARY)
	attacker.equipment.try_equip(weapon, Equipment.Slot.PRIMARY)
	attacker.facing = Vector2i(1, 0)
	attacker.ap = attacker.max_ap
	attacker.moved = choice["moved"] == "Yes"
	target = _unit("orc", Unit.Side.ENEMY, TARGET_CELL, grid)
	_apply_target_setup()
	units = [attacker, target]
	if choice["other"] != "None":
		units.append(_unit("goblin", Unit.Side.ENEMY, TARGET_CELL + (Vector2i(1, 0) if choice["other"] == "Behind target" else Vector2i(0, 1)), grid))
	if choice["ally"] == "Yes" or _is_support(ab):
		units.append(_unit("fighter", Unit.Side.PLAYER, at + Vector2i(0, 1), grid))
	if choice["foe"] == "Yes":
		units.append(_unit("goblin", Unit.Side.ENEMY, at + Vector2i(0, -1), grid))
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	stage.build_map(grid, MAP)
	var paint := GroundPaint.new()
	paint.name = "GroundPaint"
	stage.add_child(paint)
	paint.paint(stage, grid, &"RIVER_VALLEY", [], 1, "noon", MAP)
	for u in units:
		stage.add_unit(u)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	battle = Battle.new(grid, units, rng)
	battle.log_message.connect(_log)
	battle.ground_changed.connect(_draw_ground)
	_put_ground()
	director = CombatDirector.new()
	director.name = "CombatDirector"
	add_child(director)
	director.setup(stage, battle)
	director.sound_cue.connect(Sound.play)
	director.unit_hit.connect(func(_u: Unit) -> void:
		_show_state()
		_show_profiles(true))
	director.impact_felt.connect(func(user: Unit, victim: Unit, strength: int) -> void:
		var struck := attacker_panel if victim == attacker else target_panel
		if strength == 0:
			attacker_panel.feel_sag()
			struck.feel_dodge(1.0)
			return
		if user != victim and user == attacker:
			attacker_panel.feel_recoil(1.0, strength)
		struck.feel_jolt(strength))
	director.profile_of = func(u: Unit) -> Dictionary:
		var panel := attacker_panel if u == attacker else (target_panel if u == target else null)
		if panel == null or not panel.is_active():
			return {}
		return {"rect": panel.screen_rect(), "left": panel.current_side() == UnitPanel3D.PanelSide.LEFT}
	var half := Stage3D.PIXEL_SIZE * float(UnitSprites.FRAME) * 0.5
	attacker_panel.track(stage.camera, func() -> Vector3: return stage.unit_chest(attacker), half)
	target_panel.track(stage.camera, func() -> Vector3: return stage.unit_chest(target), half)
	_show_profiles(false)
	attacker_panel.show_panel()
	target_panel.show_panel()
	director.finished.connect(_on_finished)
	_show_card()
	_show_forecast()
	_show_state()
	_show_log()
	use_button.disabled = false


func _bench_panel(parent: Control, side: int) -> UnitPanel3D:
	var panel := UnitPanelScene.instantiate() as UnitPanel3D
	parent.add_child(panel)
	panel.preferred_side = side
	return panel


func _show_profiles(same: bool) -> void:
	attacker_panel.set_view(UnitView.build(attacker), same)
	target_panel.set_view(UnitView.build(target), same)


func _unit(file: String, side: int, cell: Vector2i, grid: Grid) -> Unit:
	var u := Unit.new(load("res://data/units/%s.tres" % file), side, cell)
	u.height = grid.height_at(cell)
	return u


func _apply_target_setup() -> void:
	target.armor_type = (SETUP[0][2] as Array).find(choice["armor"])
	target.facing = Vector2i(1, 0) if choice["side"] == "Behind" else Vector2i(-1, 0)
	match choice["hp"]:
		"Tough":
			target.max_hp = TOUGH_HP
			target.hp = TOUGH_HP
		"Under half":
			target.hp = maxi(target.max_hp / 2 - 1, 1)
	target.max_physical_armor = GUARD_POINTS if choice["guard"] == "Armor" else 0
	target.physical_armor = target.max_physical_armor
	target.max_magic_barrier = GUARD_POINTS if choice["guard"] == "Barrier" else 0
	target.magic_barrier = target.max_magic_barrier
	target.armor_shred_stacks = int(choice["stacks"])
	target.fracture_stacks = int(choice["stacks"])
	if choice["status"] != "None":
		target.statuses[StringName(String(choice["status"]).to_lower())] = 2


func _put_ground() -> void:
	if choice["ground"] != "None":
		var id := StringName(String(choice["ground"]).to_lower())
		if id == &"fire":
			battle.field._set_fire(TARGET_CELL)
		else:
			battle.field._put(TARGET_CELL, id)
		target.standing_on = id
	_draw_ground()


func _draw_ground() -> void:
	var drawn := {}
	for c: Vector2i in battle.field.tiles:
		drawn[c] = battle.field.tiles[c]["id"]
	for c: Vector2i in battle.field.burning_cells():
		drawn[c] = &"fire"
	stage.set_surfaces(drawn)


func _is_support(ab: Ability) -> bool:
	return ab.get("heals") == true or ab.get("cleanses") == true


func _aim_cell(ab: Ability) -> Vector2i:
	return attacker.cell + Vector2i(0, 1) if _is_support(ab) else TARGET_CELL


## Uses the ability on the real rules, with full AP. Its cooldown stands until Next turn ticks it away.
func use() -> void:
	if director == null or director.busy:
		return
	var ab := _action()
	if attacker.on_cooldown(ab):
		_log("On cooldown: %d more turn(s). Press Next turn." % attacker.cooldown_left(ab))
		_show_log()
		return
	var cell := _aim_cell(ab)
	var victims := battle.victims_at(attacker, ab, cell)
	if victims.is_empty():
		_log("No valid target for %s here." % ab.display_name)
		_show_log()
		return
	attacker.ap = attacker.max_ap
	attacker.spend(ab)
	_log("--- %s ---" % ab.display_name)
	use_button.disabled = true
	director.clear_rolls()
	if ab.get("cleanses") == true or ab.get("op") != null:
		battle.use_ability(attacker, ab, cell)
	else:
		battle._resolve(attacker, ab, victims, cell)
	if not director.busy:
		_on_finished()


func _on_finished() -> void:
	use_button.disabled = false
	if not target.is_alive():
		_log("%s falls. Press Reset, or set Target HP to Tough." % target.unit_name)
	_show_forecast()
	_show_state()
	_show_log()
	_show_profiles(true)


## One round passes: cooldowns and statuses tick for both, and Stun does what it does at the start of a turn.
func next_turn() -> void:
	if director == null or director.busy:
		return
	attacker.start_turn()
	if target.is_alive():
		target.start_turn()
		if target.has_status(Tuning.EFFECT_TIER3[Unit.StatusCategory.PHYSICAL]):
			battle._stunned(target)
	_log("--- next turn ---")
	_show_profiles(true)
	_show_forecast()
	_show_state()
	_show_log()


# --- Readouts -------------------------------------------------------------------------------------------------------------

func _show_card() -> void:
	for c in card_holder.get_children():
		c.free()
	var tip: Dictionary = ItemText.tooltip(weapon) if skill == null else AbilityText.tooltip(attacker, skill)
	card_holder.add_child(TooltipCard.build(tip))
	if attacker_panel != null:
		attacker_panel.show_card(AbilityText.tooltip(attacker, _action()))   # as in a fight, during the attack preview and the attack
		attacker_panel.unfold_card()


func _show_forecast() -> void:
	var ab := _action()
	var lines: Array[String] = ["%s, with %s, by %s" % [ab.display_name, weapon.display_name, attacker.unit_name]]
	if _is_support(ab):
		forecast_label.text = "\n".join(lines)
		return
	var mode: int = Rules.get_roll_mode(attacker, target, ab, units) if ab.roll == Ability.Roll.ATTACK else Rules.Mode.NORMAL
	var row := AttackForecast.build(attacker, target, ab, mode, units)
	lines.append("%s   DMG %d-%d" % [row["chance_text"], int(row["dmg_min"]), int(row["dmg_max"])])
	for why in row["explain"]:
		lines.append(String(why))
	forecast_label.text = "\n".join(lines)


func _show_state() -> void:
	var ab := _action()
	var states := PackedStringArray()
	for id: StringName in target.statuses:
		var info: Dictionary = StatusText.INFO.get(id, {"name": String(id).capitalize(), "text": ""})
		states.append("%s (%d): %s" % [info["name"], int(target.statuses[id]), info["text"]])
	state_label.text = "TARGET  HP %d/%d   ARMOR %d/%d   BARRIER %d/%d   SHRED %d   FRACTURE %d   %s
MOVE %d   RESIST physical %d%%, magic %d%%
%s
ATTACKER  AP %s/%s   %s WAITS %d TURN(S)" % [
		target.hp, target.max_hp, target.physical_armor, target.max_physical_armor, target.magic_barrier, target.max_magic_barrier,
		target.armor_shred_stacks, target.fracture_stacks, Weapons.armor_name(target.armor_type).to_upper(),
		target.move_range, roundi(target.physical_resistance * 100.0), roundi(target.magic_resistance * 100.0),
		"\n".join(states) if not states.is_empty() else "No status",
		AbilityText.ap_str(attacker.ap), AbilityText.ap_str(attacker.max_ap), ab.display_name.to_upper(), maxi(attacker.cooldown_left(ab) - 1, 0)]   # the tick at the start of its next turn eats one


func _log(text: String) -> void:
	log_lines.append(text)
	while log_lines.size() > LOG_LINES:
		log_lines.pop_front()
	_show_log()


func _show_log() -> void:
	log_label.text = "\n".join(log_lines)


# --- The layout, built here so the arena shows through ---------------------------------------------------------------------

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var shell := Control.new()
	shell.set_anchors_preset(Control.PRESET_FULL_RECT)
	shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.theme = load(THEME)
	layer.add_child(shell)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.add_child(root)
	bench_root = root
	attacker_panel = _bench_panel(root, UnitPanel3D.PanelSide.LEFT)
	target_panel = _bench_panel(root, UnitPanel3D.PanelSide.RIGHT)

	var left := _panel(root, Rect2(8, 8, 340, 0), true)
	var left_box := VBoxContainer.new()
	left.add_child(left_box)
	left_box.add_child(_title("Weapons and skills"))
	search = LineEdit.new()
	search.placeholder_text = "Search: sword, cinder, consumes"
	search.text_changed.connect(_filter)
	search.text_submitted.connect(func(_t: String) -> void:
		search.release_focus()
		if not shown.is_empty():
			show_entry(shown[0]))
	left_box.add_child(search)
	_style_search()
	count_label = _plain("")
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left_box.add_child(count_label)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_box.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var keys := _plain("Left / Right: entry   /: search\nF: use   N: next turn   R: reset\nQ / E: turn   Wheel: zoom\nSpace: faster")
	keys.custom_minimum_size.x = 300.0
	keys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_box.add_child(keys)

	var right := VBoxContainer.new()
	right.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	right.offset_left = -600.0
	right.offset_right = -8.0
	right.offset_top = 8.0
	right.offset_bottom = -8.0
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(right)
	var card_scroll := ScrollContainer.new()
	card_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	right.add_child(card_scroll)
	card_holder = VBoxContainer.new()
	card_scroll.add_child(card_holder)
	var setup_panel := PanelContainer.new()
	right.add_child(setup_panel)
	var setup_box := VBoxContainer.new()
	setup_box.add_theme_constant_override("separation", 2)
	setup_panel.add_child(setup_box)
	for row: Array in SETUP:
		_add_setup_row(setup_box, row)
	var buttons := HBoxContainer.new()
	setup_box.add_child(buttons)
	use_button = _button(buttons, "Use (F)", use)
	use_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(buttons, "Next turn (N)", next_turn).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(buttons, "Reset (R)", _setup_arena).size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var bottom := PanelContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom.offset_left = 356.0
	bottom.offset_right = -608.0
	bottom.offset_bottom = -8.0
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bottom)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	bottom.add_child(columns)
	var numbers := VBoxContainer.new()
	columns.add_child(numbers)
	forecast_label = _plain("")
	state_label = _plain("")
	log_label = _plain("")
	for l: Label in [forecast_label, state_label]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 560.0
		numbers.add_child(l)
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.custom_minimum_size = Vector2(340.0, 230.0)
	columns.add_child(log_label)


func _add_setup_row(parent: Control, row: Array, resets_arena := true) -> void:
	var line := HBoxContainer.new()
	parent.add_child(line)
	var label := _plain(String(row[1]))
	label.custom_minimum_size.x = 190.0
	line.add_child(label)
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(flow)
	var group := ButtonGroup.new()
	var options: Array = row[2]
	choice[row[0]] = options[0]
	for text: String in options:
		var b := Button.new()
		b.text = text
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_NONE
		b.button_pressed = text == options[0]
		b.pressed.connect(func() -> void:
			choice[row[0]] = text
			if resets_arena:
				_setup_arena())
		flow.add_child(b)


func _panel(parent: Control, rect: Rect2, full_height: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_LEFT_WIDE if full_height else Control.PRESET_TOP_LEFT)
	p.offset_left = rect.position.x
	p.offset_top = rect.position.y
	p.offset_right = rect.position.x + rect.size.x
	p.offset_bottom = -8.0 if full_height else rect.position.y + rect.size.y
	parent.add_child(p)
	return p


func _title(text: String) -> Label:
	var l := _plain(text)
	l.theme_type_variation = &"TitleLabel"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _plain(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(action)
	parent.add_child(b)
	return b


## The theme has no LineEdit look: it borrows the theme's inner panel and ink, as the scene preview does.
func _style_search() -> void:
	var box := search.get_theme_stylebox(&"panel", &"InnerPanel")
	search.add_theme_stylebox_override(&"normal", box)
	search.add_theme_stylebox_override(&"read_only", box)
	search.add_theme_stylebox_override(&"focus", search.get_theme_stylebox(&"focus", &"Button"))
	var ink := search.get_theme_color(&"font_color", &"Label")
	search.add_theme_color_override(&"font_color", ink)
	search.add_theme_color_override(&"caret_color", ink)
	search.add_theme_color_override(&"font_placeholder_color", Color(ink, 0.5))


# --- The full fight -------------------------------------------------------------------------------------------------------

func _build_fight_ui() -> void:
	var shell := bench_root.get_parent() as Control
	var top := CanvasLayer.new()   # over the battle HUD
	top.layer = 60
	add_child(top)
	var bar_root := Control.new()
	bar_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_root.theme = shell.theme
	top.add_child(bar_root)
	tabs = HBoxContainer.new()
	tabs.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	tabs.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tabs.offset_top = 8.0
	bar_root.add_child(tabs)
	_button(tabs, "One skill", show_bench)
	_button(tabs, "Full fight", show_fight_setup)
	end_button = Button.new()
	end_button.text = "End test"
	end_button.focus_mode = Control.FOCUS_NONE
	end_button.visible = false
	end_button.pressed.connect(end_fight)
	end_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)   # the top corners belong to the turn order and the charging spells
	end_button.grow_horizontal = Control.GROW_DIRECTION_BOTH
	end_button.offset_top = 8.0
	bar_root.add_child(end_button)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.visible = false
	shell.add_child(center)
	fight_setup = center
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 760.0
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_title("Full fight: the real battle, no world"))
	box.add_child(_plain("Click a name to add one. It wraps back to none."))
	box.add_child(_plain("Party"))
	box.add_child(_count_row(PARTY_FILES, party_count, 1))
	box.add_child(_plain("Enemies"))
	box.add_child(_count_row(ENEMY_FILES, enemy_count, MAX_OF_ONE))
	for row: Array in FIGHT_SETUP:
		_add_setup_row(box, row, false)
	fight_note = _plain("")
	box.add_child(fight_note)
	var start := _button(box, "Start fight", start_fight)
	start.custom_minimum_size.y = 40.0


func _count_row(files: Array[String], counts: Dictionary, most: int) -> HFlowContainer:
	var flow := HFlowContainer.new()
	for file in files:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		var show_count := func() -> void:
			b.text = "%s x%d" % [file.capitalize(), int(counts.get(file, 0))]
		show_count.call()
		b.pressed.connect(func() -> void:
			counts[file] = (int(counts.get(file, 0)) + 1) % (most + 1)
			show_count.call())
		flow.add_child(b)
	return flow


func show_bench() -> void:
	if view != null:
		return
	fight_setup.visible = false
	bench_root.visible = true
	_setup_arena()


func show_fight_setup() -> void:
	if view != null or (director != null and director.busy):
		return
	_clear_arena()
	bench_root.visible = false
	fight_setup.visible = true


func start_fight() -> void:
	var party_files: Array[String] = _picked(PARTY_FILES, party_count)
	var enemy_files: Array[String] = _picked(ENEMY_FILES, enemy_count)
	if party_files.is_empty() or enemy_files.is_empty():
		fight_note.text = "Pick at least one of each."
		return
	fight_note.text = ""
	_force_die(choice["die_fight"])
	fight_setup.visible = false
	tabs.visible = false
	end_button.visible = true
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var grid := _fight_grid()
	if RunState.bag == null:
		RunState.bag = Inventory.new()
	view = BattleScene.instantiate()
	view.external = true
	view.grant_class_skills = false
	add_child(view)
	view.prepare_external()
	var fight_stage: Stage3D = view.stage
	fight_stage.build_map(grid, FIGHT_MAP)
	var paint := GroundPaint.new()
	paint.name = "GroundPaint"
	fight_stage.add_child(paint)
	paint.paint(fight_stage, grid, &"RIVER_VALLEY", [], 1, "noon", FIGHT_MAP)
	var fighters: Array[Unit] = []
	var level := int(choice["level"])
	for i in party_files.size():
		var member := PartyUnit.build(_party_member(party_files[i], level, rng), Vector2i(2, 2 + i))
		member.skill_slots += 1   # the test party always has an instant to react with, beside its rolled skills
		member.grant_role_instant()
		fighters.append(member)
	for i in enemy_files.size():
		var e := Unit.new(load("res://data/units/%s.tres" % enemy_files[i]), Unit.Side.ENEMY, Vector2i(12 - i / FIGHT_MAP.y, 1 + i % (FIGHT_MAP.y - 2)))
		if e.data.resource_path == EncounterBuilder.BOSS_UNIT:
			EncounterBuilder.scale_enemy(e, {})
		fighters.append(e)
	for u in fighters:
		u.height = grid.height_at(u.cell)
		fight_stage.add_unit(u)
	view.external_ended.connect(_on_fight_ended, CONNECT_ONE_SHOT)
	view.begin_external(grid, fighters, rng)
	if choice["terrain"] == "Oil and water":
		for y in range(3, 8):
			view.battle.field._put(Vector2i(6, y), &"oil")
			view.battle.field._put(Vector2i(8, y), &"water")
		view.battle.ground_changed.emit()
	view.battle.turn_started.connect(func(_u: Unit) -> void: fight_turns += 1)
	if choice["pilot"] == "The AI":
		var b = view.battle
		b.log_gate = func() -> bool: return false   # nobody is there to click the log on
		b.reaction_decider = func(_r: Unit, _v: Unit) -> bool: return true
		b.turn_started.connect(func(u: Unit) -> void:
			if u.side == Unit.Side.PLAYER:
				b._run_ai(u))
		if b.current != null and b.current.side == Unit.Side.PLAYER and not b.presenting:
			b._run_ai(b.current)


func _picked(files: Array[String], counts: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for file in files:
		for _i in int(counts.get(file, 0)):
			out.append(file)
	return out


func _fight_grid() -> Grid:
	var grid := Grid.new()
	for x in FIGHT_MAP.x:
		for y in FIGHT_MAP.y:
			var height := 0
			if choice["terrain"] == "Hills" and ((x >= 5 and x <= 6) or (x >= 9 and x <= 10)) and y >= 2 and y <= 8:
				height = 1
			grid.set_tile(Vector2i(x, y), height)
	return grid


## A party member as the run makes one: its class, level, rolled growth, and one skill a level from an offer of 3.
func _party_member(file: String, level: int, rng: RandomNumberGenerator) -> Object:
	var m = RunStateScript.PartyMember.new()
	m.known_skills = []
	m.unit_data = load("res://data/units/%s.tres" % file)
	m.equipment = Equipment.new()
	for it in m.unit_data.starting_equipment:
		m.equipment.try_equip(it)
	for sample: Item in _sample_items():
		m.equipment.try_equip(sample)
	Progression.set_level(m, level)
	m.hp_bonus = 0
	m.stat_bonus = {}
	m.stat_points = 0
	for _i in level - 1:
		Progression._roll_growth(m, rng)
	m.skill_picks = level
	for _i in level:
		var offer: Array = PartyUnit.skill_offer(m, rng)
		if not offer.is_empty():
			PartyUnit.take_skill(m, offer[rng.randi() % offer.size()])
	m.current_hp = Progression.max_hp(m)
	return m


## Item effects to try here, until the catalog arrives: a potion stack, an active, an aura and an on-hit, in the first free slots.
func _sample_items() -> Array[Item]:
	var potions: Item = (load("res://data/items/health_potion.tres") as Item).instance()
	potions.count = 2
	var spines := Ability.new()
	spines.display_name = "Spined Mail"
	spines.ap_cost = 1.0
	spines.range_tiles = 0
	spines.roll = Ability.Roll.AUTO
	spines.cooldown_turns = 3
	spines.earns_energy = false
	spines.item_effect = &"reflect"
	spines.effect_amount = 30
	var aura := ItemPassive.new()
	aura.id = &"aura_hp_regen"
	aura.radius = 2
	aura.amount = 1.0
	var breaker := ItemPassive.new()
	breaker.id = &"slow_every_n"
	breaker.amount = 1.0
	breaker.every = 3
	var samples: Array[Item] = [potions]
	for row: Array in [["Spined Mail", spines, []], ["Mender's Censer", null, [aura]], ["Breaker Charm", null, [breaker]]]:
		var item := Item.new()
		item.display_name = row[0]
		item.item_type = Item.ItemType.MAIN
		item.ability = row[1]
		item.passives.assign(row[2])
		samples.append(item)
	return samples


func _on_fight_ended(won: bool) -> void:
	fight_note.text = "Last fight: %s." % ("won" if won else "lost")
	end_fight()


func end_fight() -> void:
	if view == null:
		return
	if view.external_ended.is_connected(_on_fight_ended):
		view.external_ended.disconnect(_on_fight_ended)
	view.free.call_deferred()
	view = null
	Engine.time_scale = 1.0
	end_button.visible = false
	tabs.visible = true
	fight_setup.visible = true


# --- Debug ----------------------------------------------------------------------------------------------------------------

func _shot(path: String) -> void:
	await get_tree().create_timer(0.5).timeout
	choice["hp"] = "Tough"
	choice["stacks"] = "5"
	_setup_arena()
	use()
	await get_tree().create_timer(0.45).timeout
	get_viewport().get_texture().get_image().save_png(path.get_basename() + "_rolling.png")
	while director.busy:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path)
	print("combat preview: shot %s" % path)
	get_tree().quit()


## Runs a full fight with the AI on both sides, and saves a picture each time the attack preview or a roll is up, then quits.
func _fight_shots(path: String) -> void:
	await get_tree().create_timer(0.5).timeout
	show_fight_setup()
	await get_tree().create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path + "_setup.png")
	choice["pilot"] = "The AI"
	choice["die_fight"] = OS.get_environment("COMBAT_PREVIEW_DIE") if OS.get_environment("COMBAT_PREVIEW_DIE") != "" else "Random"
	choice["level"] = "4"
	start_fight()
	var n := 0
	var with_profile := 0
	var without := 0
	var last := {}   # one picture an action
	var left := 120.0
	while left > 0.0 and view != null:
		await get_tree().create_timer(0.25).timeout
		left -= 0.25
		if view != null:
			for e: Dictionary in view.director._rolls:
				if e["shows"].get("over_head", false) and not e["shows"].has("beside") or view.director._profile(e["unit"]).is_empty() and not e["shows"].has("beside"):
					without += 1
					var h = view.hud
					print("combat preview: no profile for %s, turn of %s, tick %d, shows %s, locked %s on %s, showing %s, active %s, paired %s, state %s, attack_active %s" % [e["unit"].unit_name, view.battle.current.unit_name if view.battle.current != null else "nobody", fight_turns, e["shows"], h._hover.is_locked(), h._locked.unit_name if h._locked != null else "-", h._hover.is_showing(), h._active.unit_name if h._active != null else "-", h._paired_attacker.unit_name if h._paired_attacker != null else "-", h.state_name(), h._attack_active])
				else:
					with_profile += 1
		if view != null and n < FIGHT_SHOTS and not view.director._rolls.is_empty() and not view.director._rolling and view.director._rolls[0]["face"] != last:
			last = view.director._rolls[0]["face"]
			n += 1
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_%d.png" % [path, n])
	print("combat preview: fight ran %.0f s, %d turns, %d pictures, %s, rolls with a profile %d, MISSING %d" % [120.0 - left, fight_turns, n, fight_note.text if view == null else "still going", with_profile, without])
	get_tree().quit()


## A Fighter with an enemy close by: finds a tile the chips show for, then aims at the enemy, as the mouse would.
func _hint_shots(path: String) -> void:
	await get_tree().create_timer(0.5).timeout
	show_fight_setup()
	choice["level"] = "4"
	party_count.clear()
	party_count["fighter"] = 1
	start_fight()
	var left := 40.0
	while left > 0.0 and (view.battle.current == null or view.battle.current.side != Unit.Side.PLAYER or view.battle.presenting or view.hud.state != view.hud.State.ROOT_MENU):
		await get_tree().create_timer(0.25).timeout
		left -= 0.25
	var b = view.battle
	var cur: Unit = b.current
	var foe: Unit = null
	for u: Unit in b.units:
		if u.is_alive() and u.side == Unit.Side.ENEMY and u.hp >= u.max_hp:
			foe = u
			break
	if OS.get_environment("COMBAT_PREVIEW_WEAPON") != "":
		cur.equipment.unequip(Equipment.Slot.PRIMARY)
		cur.equipment.unequip(Equipment.Slot.SECONDARY)
		cur.equipment.force_place(load("res://data/items/%s.tres" % OS.get_environment("COMBAT_PREVIEW_WEAPON")), Equipment.Slot.PRIMARY)   # any class, for the picture
	foe.cell = cur.cell + Vector2i(3, 0)
	foe.height = b.grid.height_at(foe.cell)
	view.stage.settle_unit(foe)
	await get_tree().create_timer(0.2).timeout
	var ability: Ability = cur.weapon_for(null).ability
	var picked := Vector2i(-99, -99)
	for c: Vector2i in b.reachable_cells(cur).keys():
		if c != cur.cell and Grid.distance(c, foe.cell) <= ability.range_tiles:
			picked = c
			break
	view.hover_cell = Vector2i(-99, -99)
	view._update_roll_hints()
	print("combat preview: nothing hovered, roll cards %d" % view.director._rolls.size())
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path + "_idle.png")
	view.hover_cell = picked
	view._update_roll_hints()
	view.stage.set_hover_cell(picked)
	view._update_move_arrow()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path + "_tile.png")
	var tile_tab = view.director._rolls[0]["face"]["edge"] if view.director._rolls.size() > 0 else "-"
	print("combat preview: %s, tile %s, roll cards %d, edge %s, hovered foe profile %s" % [ability.display_name, picked, view.director._rolls.size(), tile_tab, not view.hud.profile_of(foe).is_empty()])
	view.hover_cell = foe.cell
	view.hud.set_hover_unit(foe)
	view._update_roll_hints()
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path + "_foe.png")
	print("combat preview: hovering the enemy, roll cards %d, profile %s" % [view.director._rolls.size(), not view.hud.profile_of(foe).is_empty()])
	view.hover_cell = cur.cell
	view.hud.set_hover_unit(null)
	view._update_roll_hints()
	print("combat preview: back on own tile, roll cards %d" % view.director._rolls.size())
	foe.cell = cur.cell + Vector2i(1, 0)
	foe.height = b.grid.height_at(foe.cell)
	view.stage.settle_unit(foe)
	var id := cur.abilities.find(ability)
	view.hud._aim_id = id
	view.hud._go(view.hud.State.TARGET_SELECT)
	view.hud.action_chosen.emit(id)
	await get_tree().create_timer(0.2).timeout
	view.hover_cell = foe.cell
	view.hud.set_hover_unit(foe)
	view._update_roll_hints()
	view._update_highlights()
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path + "_aim.png")
	print("combat preview: aiming, hud %s, roll cards %d, foe profile %s" % [view.hud.state_name(), view.director._rolls.size(), not view.hud.profile_of(foe).is_empty()])
	view.hover_cell = Vector2i(0, 0)
	view.hud.set_hover_unit(null)
	view._update_roll_hints()
	print("combat preview: aim off the enemy, roll cards %d, foe still locked %s" % [view.director._rolls.size(), view.hud.is_hover_locked()])
	get_tree().quit()


## Every entry, used once with the animation off, in the toughest setup and the plainest: a line of text per failure.
func _test_all() -> void:
	var used := 0
	var bad := 0
	for i in entries.size():
		for stacks: String in ["0", "5"]:
			choice["stacks"] = stacks
			choice["hp"] = "Tough"
			show_entry(i)
			director.enabled = false
			use()
			var hit_something := log_lines.size() > 1
			if hit_something:
				used += 1
			else:
				bad += 1
				print("combat preview: nothing happened: %s %s" % [entries[i]["label"], log_lines])
			next_turn()
	print("combat preview: %d entries, %d uses, NOTHING %d" % [entries.size(), used, bad])
	get_tree().quit()
