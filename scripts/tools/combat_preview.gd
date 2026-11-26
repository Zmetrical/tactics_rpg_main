extends Node3D
## The combat test bench: no world, no run, no save. Run scenes/run/combat_preview.tscn (F6). Build new combat here first: running the game generates a world.
## One skill: pick a weapon or skill, set up the target, press Use, and watch it play on the real Battle, Rules and CombatDirector. Spells with an aim plan
## (scripts/spells/) are not listed, and a charged skill lands at once.
## The left column has a Weapons, a Skills and an Items tab. Both columns fold into accordions: the weapons by family, the skills by school (an archetype label above each archetype's skills) and the items by shop category, the target setup by topic. A header shows how many entries match, or how many
## setup choices differ from the plain ones, so a closed section never hides a changed setting. A search opens every section that has a match.
## Items: the picked item is worn in Main 1 (by the attacker, or by the target: see "Item worn by"). Use runs its active if it has one, else attacks with the last weapon picked, so its passives and auras show.
## A weapon or item shows its recipe under the card: the item and the parts it is built from, one step down, with what each costs. Click a part to pick it.
## Sandbox: the picked skill's whole archetype on the real battle view, aimed anywhere, at dummies that stand still: one caster, one ally, three
## enemies. Free mode (on) refills AP, Energy, cooldowns and the dummies' HP at each of the caster's turns (docs/decisions/combat/2026-11-12-combat-preview-sandbox.md).
## Full fight: pick a party and enemies, and play the real BattleView with its whole HUD, turn order and enemy AI. The AI can play your party, to watch.
## Tempest (the Thunderer): each skill's board is laid for it, so picking one shows its shape: the fork's fan with units in it, the chain's jumps numbered,
## Bridge's line, Carom's bounce, the drawn path of Trident and Winding Bolt, Rebound's exit, Eyewall's ring, Picket Line's allies (docs/decisions/combat/2026-11-15-thunderer-rework.md).
## The attacker is the class that suits the ability's stat. A skill keeps the weapon picked last if it can use it, else takes the first it can.
## Debug: COMBAT_PREVIEW_PICK=<part of a name> opens that entry, COMBAT_PREVIEW_SHOT=<path> uses it once and saves a picture
## (COMBAT_PREVIEW_FRAMES=<n> also saves n frames 0.1 s apart while it plays), COMBAT_PREVIEW_TEST=1 uses every entry and prints the count, COMBAT_PREVIEW_USE=1 uses the picked one and prints its log,
## COMBAT_PREVIEW_FIGHT=<path> runs a full fight with the AI on both sides and saves pictures of the attack preview and the roll,
## COMBAT_PREVIEW_SANDBOX=1 opens the Sandbox on the picked skill, uses it once on the tile it would aim at, and prints what happened; a value ending in .png also saves a picture of the board once it has played.
## COMBAT_PREVIEW_HINTS=<path> stands a Fighter beside an enemy and saves what hovering a tile and aiming at it look like. COMBAT_PREVIEW_WEAPON=<item file> arms it first.
const AttackForecast = preload("res://ui/hud/attack_forecast.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const UnitPanelScene = preload("res://ui/hud/unit_panel_3d.tscn")
const UnitPanel3D = preload("res://ui/hud/unit_panel_3d.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const GroundPaint = preload("res://scripts/explore/ground_paint.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const SpellGeo = preload("res://scripts/spells/spell_geometry.gd")
const PreviewScenes = preload("res://scripts/tools/preview_scenes.gd")
const Icons = preload("res://ui/shared/icons.gd")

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
	["terrain", "Scene", ["Flat", "Hills", "Oil and water"]],   # then every scene (PreviewScenes), in a drop-down
	["pilot", "Your party is played by", ["You", "The AI"]],
	["die_fight", "Force the die", ["Random", "20 crit", "1 miss"]],
]
const FIGHT_SHOTS := 8
const MAP := Vector2i(11, 7)
const TARGET_CELL := Vector2i(6, 3)
const MAX_GAP := 5          # how far back a long reach stands, so both ends stay in frame
const TOUGH_HP := 500       # Target HP "Tough": lives through any hit, so its statuses can be read
const GUARD_POINTS := 10    # Target guard: the Armor or Barrier points the choice gives
const LOG_LINES := 12
const ATTACKER_BY_STAT := {Ability.Stat.INT: "mage", Ability.Stat.WIS: "acolyte", Ability.Stat.DEX: "ranger"}

## key, label, choices. The first choice starts picked. Changing any of them sets the arena up again.
const SETUP := [
	["armor", "Target armor", ["Unarmored", "Mail", "Plate"]],
	["hp", "Target HP", ["Full", "Under half", "Tough"]],
	["guard", "Target guard", ["None", "Armor", "Barrier"]],
	["stacks", "Shred + Fracture", ["0", "1", "3", "5"]],
	["status", "Target status", ["None", "Exposed", "Wet", "Chilled"]],
	["ground", "Under target", ["None", "Oil", "Fire", "Water", "Ice", "Smoke", "Brambles", "Rubble"]],
	["side", "Attack from", ["Front", "Behind"]],
	["height", "Attacker stands", ["Level", "Higher", "Lower"]],	
	["ally", "Ally beside attacker", ["No", "Yes"]],
	["foe", "Enemy beside attacker", ["No", "Yes"]],
	["other", "Other enemy", ["None", "Behind target", "Beside target"]],
	["moved", "Attacker moved", ["No", "Yes"]],
	["wearer", "Item worn by", ["Attacker", "Target"]],
	["die", "Force the die", ["Random", "20 crit", "1 miss"]],
	# The bench's own setup (owner, 2026-11-19): where, who casts, at what level, and at whom. Kept last: rows above are read by
	# their place (SETUP[0] is the armor row).
	["scene", "Scene", [PreviewScenes.FLAT]],   # then every scene (PreviewScenes), in a drop-down
	["caster", "Caster", ["Auto", "Fighter", "Ranger", "Mage", "Acolyte", "Knight", "War priest"]],
	["caster_level", "Caster level", ["1", "4", "7"]],
	["target_unit", "Target", ["Orc", "Goblin", "Goblin archer", "Bandit", "Deserter", "Crossbowman", "Hedge mage", "Knight", "War priest", "Orc warlord"]],
	["extra", "Extra targets", ["0", "1", "2"]],
]

## How the setup rows fold into accordions: title, the SETUP keys it holds. A row no group names lands in the last one, so a new row is never lost.
const SETUP_GROUPS := [
	["Setup", ["scene", "caster", "caster_level", "target_unit", "extra"]],
	["Target", ["armor", "hp", "guard", "stacks", "status", "ground"]],
	["Positions", ["side", "height", "ally", "foe", "other"]],
	["Attack", ["moved", "wearer", "die"]],
]
const BOTTOM_HEIGHT := 290.0   # the bottom panel stands about as tall as the setup panel with Target open, however long the log gets
## The item tab sorts by tier, then by who the item is for. Weapons live in the Weapons tab.
## Tier 1 is bought whole, tier 2 is made from tier 1 parts, tier 3 is made with at least one tier 2 part. Tier 0 is old gear outside the recipe tree.
const TIER_NAMES := {0: "Untiered", 1: "Tier 1", 2: "Tier 2", 3: "Tier 3"}
const ROLE_ORDER: Array[String] = ["Damage", "Magic", "Tank", "Support", "Mobility", "Consumables", "Cursed", "Other"]
## A category that already says who the item is for. Cursed items keep their own group: the trade-off is the point.
const CATEGORY_ROLE := {
	Item.Category.CONSUMABLE: "Consumables", Item.Category.CURSED: "Cursed", Item.Category.SUPPORT: "Support",
	Item.Category.MAGICAL: "Magic", Item.Category.ARMOR: "Tank", Item.Category.WEAPONS: "Damage",
}
## Every other item by file name (data/items/<name>.tres), read off its stats. Wins over CATEGORY_ROLE.
const ITEM_ROLE := {
	# tier 1
	"bull_gauntlet": "Damage", "fox_slippers": "Damage", "steady_grip": "Damage", "war_pick_head": "Damage", "whetstone": "Damage",
	"scribes_quill": "Magic", "mind_knot": "Magic", "focus_lens": "Magic", "field_primer": "Magic", "tally_stick": "Magic",
	"ox_belt": "Tank", "pilgrims_token": "Tank", "chain_shirt": "Tank", "iron_plates": "Tank", "round_shield": "Tank", "hearty_belt": "Tank",
	"silk_mantle": "Tank", "warding_thread": "Tank", "hide_patch": "Tank", "salt_charm": "Tank", "scrap_kit": "Tank", "ward_pebble": "Tank",
	"owl_feather": "Support", "mending_moss": "Support", "breath_charm": "Support",
	"stout_boots": "Mobility", "climbing_hooks": "Mobility", "quick_ring": "Mobility",
	# tier 2
	"warband_bracer": "Damage", "skirmisher_band": "Damage",
	"scholars_band": "Magic", "tally_rod": "Magic",
	"ox_hide_cord": "Tank", "stillheart_sigil": "Tank",
	"vigil_band": "Support", "hush_censer": "Support",
	"marching_boots": "Mobility", "ironshod_greaves": "Mobility",
	# tier 3
	"bloodwake": "Damage", "the_hollow_thought": "Magic", "winters_crown": "Magic", "gravewarden_plate": "Tank",
	"last_light": "Support", "deserters_boots": "Mobility",
	"openers_gauntlet": "Support", "sandglass_rivet": "Support", "wide_chalice": "Support", "drovers_crook": "Support", "watchmans_lantern": "Support",
	"hunting_horn": "Support", "spite_pennant": "Support", "oathbond_cord": "Support", "couriers_satchel": "Support",
	"overwound_spring": "Magic", "spillway_cup": "Magic", "smolderglass": "Magic", "longshot_prism": "Magic", "groundreaders_lens": "Magic", "reprisal_veil": "Magic",
	"quickwhisper_locket": "Magic", "spectrum_prism": "Magic", "concord_thurible": "Magic", "shatterbell": "Magic", "overflow_phial": "Magic", "windstep_boots": "Magic",
	"anvil_plate": "Tank", "challengers_mark": "Tank", "rampart_ledger": "Tank", "spite_plate": "Tank", "standfast_greaves": "Tank",
	"guardians_pledge": "Tank", "grudgekeeper": "Tank", "gatekeepers_chain": "Tank", "lodestone_aegis": "Tank", "shieldwall_standard": "Tank",
	"fury_engine": "Damage", "reapers_meter": "Damage", "stormcoil": "Damage", "ember_edge": "Damage", "twinstrike_bracer": "Damage",
	"cleaver_teeth": "Damage", "radiant_brazier": "Tank", "sundering_chain": "Support", "spellsurge_crown": "Magic",
	# untiered
	"mind_ring": "Magic", "spellbook": "Magic", "stamina_charm": "Support", "boots_of_haste": "Mobility", "quickening_ring": "Mobility",
	"chain_coat": "Tank", "copper_ring": "Tank", "iron_cuirass": "Tank", "iron_greaves": "Tank", "iron_helm": "Tank", "jade_ring": "Tank",
	"leather_brace": "Tank", "silver_ring": "Tank", "steel_plate": "Tank", "sun_amulet": "Tank", "tower_shield": "Tank", "warded_cloak": "Tank",
}
const INDENT := 12   # how far an open section's rows sit in from its header

## The row of parts under an item in the recipe tree. It draws the bar that joins them to it, from the first part's middle to the last's.
class PartRow extends HBoxContainer:
	var ink := Color.BLACK

	func _init() -> void:
		add_theme_constant_override("separation", 8)
		sort_children.connect(queue_redraw)

	func _draw() -> void:
		var kids: Array[Control] = []
		for c in get_children():
			if c is Control and (c as Control).visible:
				kids.append(c as Control)
		if kids.is_empty():
			return
		var first := kids[0].position.x + kids[0].size.x * 0.5
		var last := kids[-1].position.x + kids[-1].size.x * 0.5
		draw_line(Vector2(first - 1.0, 1.0), Vector2(last + 1.0, 1.0), ink, 2.0)
		for k in kids:
			var x := k.position.x + k.size.x * 0.5
			draw_line(Vector2(x, 0.0), Vector2(x, 9.0), ink, 2.0)


var entries: Array[Dictionary] = []   # {label, words, item or skill, button}
var shown: Array[int] = []
var current := -1
var weapon: Item = null
var gear: Item = null                 # the item picked on the Items tab, worn in Main 1
var skill: Ability = null
var choice := {}                      # SETUP key -> the picked choice's text
var bench_scene := {}                 # the One skill bench's scene (PreviewScenes.load_scene), {} for the flat field
var bench_offset := Vector2i.ZERO     # where the bench's 11x7 window sits in that scene
var scene_picks := {}                 # "scene" / "terrain" -> [OptionButton, its labels]
var groups: Array[Dictionary] = []    # the list's accordion sections, in the order they were first needed
var group_at := {}                    # section title -> its place in groups
var tier_heads: Array[Dictionary] = []   # tier labels inside the item accordions and archetype labels inside the skill ones: {label, entries}, shown while an entry under them is
var setup_sections: Array[Dictionary] = []
var tab_kind := "weapon"              # which tab of the list shows: "weapon" or "skill"
var kind_buttons := {}                # tab kind -> its button
var searching := false                # a search is typed: sections with a match stand open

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
var log_label: Label
var log_scroll: ScrollContainer
var use_button: Button
var bench_root: Control
var attacker_panel: UnitPanel3D
var target_panel: UnitPanel3D
var fight_setup: Control
var fight_note: Label
var end_button: Button
var tabs: HBoxContainer
var view: Node = null                 # the running full fight
var free_button: Button               # the Sandbox's free mode: a toggle, styled like the other bar buttons
## The Sandbox's kit is bigger than the hotbar's 12 spell slots (6 columns x 2 rows): Prev / Next page through it.
const SANDBOX_PAGE := 12
var page_row: HBoxContainer
var page_label: Label
var sandbox_kit: Array = []
var sandbox_page := 0
var sandbox_caster: Unit = null
var held_steps: Array = []   # bench: steps made during an action, played at its impact
var tool_panel: PanelContainer        # the Sandbox's tools: units, HP, Armor, stacks, statuses
var tool_target: Label
var status_pick: OptionButton
var sandbox_free_tick := false
const SANDBOX_HP := 999
## Sandbox: the caster, the ally dummy and the enemy dummies, on the fight map.
const SANDBOX_CASTER := Vector2i(3, 5)
const SANDBOX_ALLY := Vector2i(3, 6)
const SANDBOX_ENEMIES: Array[Vector2i] = [Vector2i(5, 5), Vector2i(10, 4), Vector2i(8, 7), Vector2i(9, 7)]
## A leap needs room to be seen (owner, 2026-11-20: "the preview unit is always close to each other"): a leaping strike's dummy
## stands this far off, and a leap to an ally (Guardian Leap) gets an ally dummy here.
const SANDBOX_LEAP_ENEMY := Vector2i(7, 5)
const SANDBOX_LEAP_ALLY := Vector2i(6, 6)
## A Sandbox in a scene (the Scene choice): the whole scene is the board and the cells above sit this far into it, in the
## scene's best window for them (PreviewScenes.window). Zero on the flat field.
var sandbox_at := Vector2i.ZERO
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
	var scene_env := OS.get_environment("COMBAT_PREVIEW_SCENE")   # "River Valley: Battle 1": both modes use that scene
	if scene_env != "":
		choice["scene"] = scene_env
		choice["terrain"] = scene_env
		_show_scene_choice("scene", scene_env)
		_show_scene_choice("terrain", scene_env)
	var pick := OS.get_environment("COMBAT_PREVIEW_PICK").to_lower()
	var at := entries.find_custom(func(e: Dictionary) -> bool: return pick != "" and String(e.get("short", "")).to_lower() == pick)   # an exact name first: "Tether" is not Barbed Tether
	if at < 0:
		at = entries.find_custom(func(e: Dictionary) -> bool: return pick != "" and String(e["words"]).contains(pick))
	show_entry(maxi(at, 0))
	if OS.get_environment("COMBAT_PREVIEW_SANDBOX") != "":
		_sandbox_check()
	elif OS.get_environment("COMBAT_PREVIEW_HINTS") != "":
		_hint_shots(OS.get_environment("COMBAT_PREVIEW_HINTS"))
	elif OS.get_environment("COMBAT_PREVIEW_SOAK") != "":
		_soak()
	elif OS.get_environment("COMBAT_PREVIEW_CONFIRM") != "":
		_confirm_shot(OS.get_environment("COMBAT_PREVIEW_CONFIRM"))
	elif OS.get_environment("COMBAT_PREVIEW_FIGHT") != "":
		_fight_shots(OS.get_environment("COMBAT_PREVIEW_FIGHT"))
	elif OS.get_environment("COMBAT_PREVIEW_TEST") != "":
		_test_all()
	elif OS.get_environment("COMBAT_PREVIEW_USE") != "":
		_use_once()
	elif OS.get_environment("COMBAT_PREVIEW_SHOT") != "":
		_shot(OS.get_environment("COMBAT_PREVIEW_SHOT"))
	elif OS.get_environment("COMBAT_PREVIEW_TABS") != "":
		_tabs_check()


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
	var gear_items: Array[Item] = []
	for f in DirAccess.get_files_at(ITEMS):
		var it := load(ITEMS.path_join(f.trim_suffix(".remap"))) as Item if f.trim_suffix(".remap").ends_with(".tres") else null
		if it == null:
			continue
		if it.is_weapon() and it.weapon_type != Weapons.Type.NONE and it.ability != null:
			weapons.append(it)
		elif it.item_type == Item.ItemType.MAIN or it.item_type == Item.ItemType.CONSUMABLE:
			gear_items.append(it)
	weapons.sort_custom(func(a: Item, b: Item) -> bool:
		return a.display_name < b.display_name if a.weapon_type == b.weapon_type else a.weapon_type < b.weapon_type)
	for it in weapons:
		var family := Weapons.type_name(it.weapon_type)
		_add_entry({"label": "%s: %s" % [family, it.display_name], "short": it.display_name, "group": family, "item": it, "words": ("weapon %s %s %s" % [family, it.display_name, it.school]).to_lower()})
	var skills: Array = []   # by discipline, then archetype, as Discipline lists them; catalog order inside each
	for d: StringName in Discipline.ids():
		for a: StringName in Discipline.archetype_ids(d):
			skills.append_array(SkillCatalog.all().filter(func(s: Ability) -> bool: return s.discipline == d and s.archetype == a))
	skills.append_array(SkillCatalog.all().filter(func(s: Ability) -> bool: return not skills.has(s)))   # any the table doesn't place
	var last_arch := ""
	for s: Ability in skills:
		var school := String(s.discipline).capitalize()
		var arch_name := Discipline.archetype_name(s.discipline, s.archetype)
		if "%s %s" % [s.discipline, s.archetype] != last_arch:   # an archetype label inside the school's accordion, above its skills
			last_arch = "%s %s" % [s.discipline, s.archetype]
			var head := HBoxContainer.new()   # the archetype's name, and its Sandbox button on the right
			var label := Label.new()
			label.text = arch_name
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.add_theme_color_override("font_color", Color(0.85, 0.75, 0.45))
			head.add_child(label)
			var first := s
			_button(head, "Sandbox", func() -> void: start_sandbox(first))
			(groups[_group_index("%s skills" % school)]["body"] as Control).add_child(head)
			tier_heads.append({"label": head, "entries": []})
		var tag := " (consumes)" if s.consumes_stacks else ""
		_add_entry({"label": "%s, %s: %s%s" % [school, arch_name, s.display_name, tag], "short": "%s%s" % [s.display_name, tag], "group": "%s skills" % school, "skill": s,
				"words": ("skill %s %s %s %s" % [school, arch_name, s.display_name, tag]).to_lower()})
		(tier_heads[-1]["entries"] as Array).append(entries.size() - 1)
	gear_items.sort_custom(func(a: Item, b: Item) -> bool:
		var ra := ROLE_ORDER.find(_role_of(a))
		var rb := ROLE_ORDER.find(_role_of(b))
		if ra != rb:
			return ra < rb
		var ta := _tier_of(a)
		var tb := _tier_of(b)
		if ta != tb:
			return ta > 0 and (tb == 0 or ta < tb)   # tiers 1-3 first, old gear last
		return a.display_name < b.display_name)
	var last_head := ""
	for it in gear_items:
		var role := _role_of(it)
		var tier := _tier_of(it)
		var tier_name := String(TIER_NAMES.get(tier, "Tier %d" % tier))
		if "%s %d" % [role, tier] != last_head:   # a tier label inside the role's accordion, above its items
			last_head = "%s %d" % [role, tier]
			var label := Label.new()
			label.text = tier_name
			label.add_theme_color_override("font_color", Color(0.85, 0.75, 0.45))
			(groups[_group_index(role)]["body"] as Control).add_child(label)
			tier_heads.append({"label": label, "entries": []})
		var tier_word := "tier %d" % tier if tier > 0 else "untiered"
		_add_entry({"label": "%s, %s: %s" % [role, tier_name, it.display_name], "short": it.display_name, "group": role, "gear": it,
				"words": ("item %s %s %s %s" % [tier_word, role, it.display_name, it.kind_label()]).to_lower()})
		(tier_heads[-1]["entries"] as Array).append(entries.size() - 1)


## Recipe tier 1-3; 0 for old gear outside the recipe tree.
func _tier_of(it: Item) -> int:
	return maxi(it.tier, 0)


## Who an item is for: Damage, Magic, Tank, Support, Mobility, or Consumables / Cursed.
func _role_of(it: Item) -> String:
	if it.item_type == Item.ItemType.CONSUMABLE:
		return "Consumables"
	if it.category == Item.Category.CURSED:
		return "Cursed"
	var key := it.resource_path.get_file().get_basename()
	return String(ITEM_ROLE.get(key, CATEGORY_ROLE.get(it.category, "Other")))


func _add_entry(e: Dictionary) -> void:
	var i := entries.size()
	var b := Button.new()
	b.text = String(e.get("short", e["label"]))
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.pressed.connect(show_entry.bind(i))
	if e.has("skill"):   # the skill's glyph beside its name, as on its card (ui/shared/icons.gd), at half size
		var glyph := Icons.skill_icon(e["skill"])
		if glyph != null:
			b.icon = glyph
			b.add_theme_constant_override("icon_max_width", 20)
			var tint := Icons.skill_color(e["skill"])
			for state in ["icon_normal_color", "icon_hover_color", "icon_focus_color", "icon_pressed_color", "icon_hover_pressed_color"]:
				b.add_theme_color_override(state, tint)
	e["kind"] = "gear" if e.has("gear") else ("weapon" if e.has("item") else "skill")
	var g := _group_index(String(e["group"]))
	(groups[g]["body"] as Control).add_child(b)
	e["group"] = g
	e["button"] = b
	entries.append(e)


## All the words must appear ("sword", "skill cinder", "consumes").
func _filter(text: String) -> void:
	var words := text.to_lower().split(" ", false)
	searching = not words.is_empty()
	shown.clear()
	var matches := {}   # section -> how many of its entries match
	for i in entries.size():
		var ok: bool = entries[i]["kind"] == tab_kind
		for w in words:
			if not String(entries[i]["words"]).contains(w):
				ok = false
				break
		(entries[i]["button"] as Button).visible = ok
		if ok:
			shown.append(i)
			matches[entries[i]["group"]] = int(matches.get(entries[i]["group"], 0)) + 1
	for g in groups.size():
		groups[g]["count"] = int(matches.get(g, 0))
		groups[g]["note"] = "(%d)" % int(groups[g]["count"])
		_draw_section(groups[g])
	for head in tier_heads:
		var any := false
		for i in head["entries"]:
			any = any or (entries[i]["button"] as Button).visible
		(head["label"] as Control).visible = any
	count_label.text = "%d found" % shown.size()


func _step(by: int) -> void:
	if shown.is_empty():
		return
	var at := shown.find(current)
	show_entry(shown[0] if at < 0 else shown[posmod(at + by, shown.size())])


func show_entry(i: int) -> void:
	if entries[i]["kind"] != tab_kind:
		_set_tab(entries[i]["kind"])   # a pick by environment variable or a test can be on the other tab
	if current >= 0:
		(entries[current]["button"] as Button).set_pressed_no_signal(false)
	current = i
	var e := entries[i]
	var b := e["button"] as Button
	b.set_pressed_no_signal(true)
	_set_open(groups[int(e["group"])], true)   # a step by key can land in a closed section
	_reveal(b)
	if e.has("item"):
		weapon = e["item"]
		skill = null
		gear = null
	elif e.has("gear"):
		gear = e["gear"]
		skill = null
		if weapon == null:
			weapon = entries[0].get("item")   # the weapons come first: an item is tried with the first of them
	else:
		skill = e["skill"]
		gear = null
		_fit_weapon()
	log_lines.clear()
	_setup_arena()


## Shows the weapons or the skills. The picked entry stays picked until another is clicked.
func _set_tab(kind: String) -> void:
	tab_kind = kind
	(kind_buttons[kind] as Button).set_pressed_no_signal(true)
	_filter(search.text)


## Scrolls the list to a row once the section holding it has laid out.
func _reveal(row: Control) -> void:
	await get_tree().process_frame
	if is_instance_valid(row) and row.is_visible_in_tree():
		scroll.ensure_control_visible(row)


## The list's section for a title, made the first time it is asked for. Sections start closed.
func _group_index(title: String) -> int:
	if not group_at.has(title):
		var sec := _section(list, title, false, INDENT)
		sec["searchable"] = true
		group_at[title] = groups.size()
		groups.append(sec)
	return int(group_at[title])


## One accordion section: a header that shows or hides its rows. A plain button, so it never looks like a picked entry.
## {title, open, count, note, head, wrap, body}: count is -1 when the section has no entries to count, note follows the title.
func _section(parent: Control, title: String, open: bool, indent := 0) -> Dictionary:
	var sec := {"title": title, "open": open, "count": -1, "note": ""}
	var head := Button.new()
	head.focus_mode = Control.FOCUS_NONE
	head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.pressed.connect(func() -> void: _set_open(sec, not sec["open"]))
	parent.add_child(head)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wrap: Control = body
	if indent > 0:
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", indent)
		margin.add_child(body)
		wrap = margin
	parent.add_child(wrap)
	sec["head"] = head
	sec["wrap"] = wrap
	sec["body"] = body
	_draw_section(sec)
	return sec


func _set_open(sec: Dictionary, on: bool) -> void:
	sec["open"] = on
	_draw_section(sec)


## A section with no matches is hidden. While a search is typed, a section with a match stands open whatever its header says.
func _draw_section(sec: Dictionary) -> void:
	var live := int(sec["count"]) != 0
	var is_open := live and (bool(sec["open"]) or (searching and bool(sec.get("searchable", false))))
	var note := String(sec["note"])
	var head := sec["head"] as Button
	head.text = "%s %s%s" % ["[-]" if is_open else "[+]", sec["title"], "  " + note if note != "" else ""]
	head.visible = live
	(sec["wrap"] as Control).visible = is_open


## Each setup header says how many of its choices differ from the plain ones, so a closed section can't hide a changed setting.
func _refresh_setup_notes() -> void:
	for sec in setup_sections:
		var changed := 0
		for key in sec["keys"]:
			for row: Array in SETUP:
				if row[0] == key and choice.get(key) != (row[2] as Array)[0]:
					changed += 1
		sec["note"] = "(%d changed)" % changed if changed > 0 else ""
		_draw_section(sec)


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
	if skill != null:
		return skill
	return gear.ability if gear != null and gear.ability != null else weapon.ability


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
	var gap := clampi(ab.range_tiles, 1, MAX_GAP)
	if ab.get("tremor_kind") in [&"thump", &"drag_fault"]:
		gap = 4   # the Fault Field reaches 3 from the caster: its edge stands beside the target, so the hit reaches it
	if ab.get("leaps") == true and ab.get("heals") != true:
		gap = 4   # a leaping strike (Pounce): it leaps over the gap to the target, so it starts well back (owner, 2026-11-20)
	if ab.get("tremor_kind") in [&"boulder", &"slab"]:
		gap = 4   # they start beside the caster and roll on to the target   # a weapon's shape and minimum range are read by the rules from here on
	var at := TARGET_CELL - Vector2i(gap, 0)
	if DUEL_STAND.has(ab.get("duel")):   # a Firebrand shape reaches only so far ahead: stand where the target is on its Sweet Spot
		at = TARGET_CELL - DUEL_STAND[ab.get("duel")]
	if THUNDER_STAND.has(ab.get("skill_id")):   # a Thunderer shape that needs another spot to show: a bounce, a drawn path, a chain
		at = THUNDER_STAND[ab.get("skill_id")]
	if WIND_STAND.has(ab.get("skill_id")):   # Return Gust: far enough that the target's bolt is a ranged attack
		at = WIND_STAND[ab.get("skill_id")]
	var grid := Grid.new()
	for x in MAP.x:
		for y in MAP.y:
			grid.set_tile(Vector2i(x, y), 0)
	if choice["height"] == "Higher":
		grid.set_tile(at, 1)
	elif choice["height"] == "Lower":
		grid.set_tile(TARGET_CELL, 1)
	# A scene: the bench's field is the scene's best window around the tiles it stands on (PreviewScenes.window).
	var scene_pick := PreviewScenes.find(String(choice.get("scene", PreviewScenes.FLAT)))
	bench_scene = {}
	bench_offset = Vector2i.ZERO
	if scene_pick["path"] != "":
		var sc := PreviewScenes.load_scene(scene_pick, 2)
		var must: Array[Vector2i] = [TARGET_CELL, at, TARGET_CELL + Vector2i(0, 1), TARGET_CELL + Vector2i(0, -1)]
		var o := PreviewScenes.window(sc["grid"], sc["size"], MAP, must) if sc["valid"] else Vector2i(-1, -1)
		if o.x < 0:
			_log("Scene: %s has no open 11x7 stretch for the bench, so the flat field." % scene_pick["label"] if sc["valid"] else "Scene: %s" % sc["why"])
		else:
			bench_scene = sc
			bench_offset = o
			grid = PreviewScenes.cut(sc["grid"], o, MAP)
			if choice["height"] == "Higher":
				grid.set_tile(at, grid.height_at(TARGET_CELL) + 1)
			elif choice["height"] == "Lower":
				grid.set_tile(TARGET_CELL, grid.height_at(at) + 1)
	var caster_file: String = ATTACKER_BY_STAT.get(ab.stat, "fighter") if choice.get("caster", "Auto") == "Auto" \
			else String(choice["caster"]).to_lower().replace(" ", "_")
	attacker = _caster(caster_file, at, grid)
	attacker.equipment.limit_label = ""   # any weapon can be tried in any hands
	attacker.equipment.unequip(Equipment.Slot.PRIMARY)
	attacker.equipment.unequip(Equipment.Slot.SECONDARY)
	attacker.equipment.try_equip(weapon, Equipment.Slot.PRIMARY)
	attacker.facing = Vector2i(1, 0)
	if THUNDER_STAND.has(ab.get("skill_id")):
		var toward := TARGET_CELL - at
		attacker.facing = Vector2i(signi(toward.x), 0) if absi(toward.x) >= absi(toward.y) else Vector2i(0, signi(toward.y))
	attacker.ap = attacker.max_ap
	attacker.moved = choice["moved"] == "Yes"
	target = _unit(_target_file(), Unit.Side.ENEMY, TARGET_CELL, grid)
	_apply_target_setup()
	_wear_gear()
	units = [attacker, target]
	for k in int(choice.get("extra", "0")):   # more targets: beside the first, then on its other side
		var cell: Vector2i = TARGET_CELL + ([Vector2i(0, 1), Vector2i(0, -1)][k] as Vector2i)
		if grid.is_walkable(cell):
			units.append(_unit(_target_file(), Unit.Side.ENEMY, cell, grid))
	if choice["other"] != "None":
		var other_cell := TARGET_CELL + (Vector2i(1, 0) if choice["other"] == "Behind target" else Vector2i(0, 1))
		if not units.any(func(u: Unit) -> bool: return u.cell == other_cell):   # an extra target may stand there already
			units.append(_unit("goblin", Unit.Side.ENEMY, other_cell, grid))
	if choice["ally"] == "Yes" or _is_support(ab) or ab.item_effect == &"rescue":
		var ally_cell := at + (Vector2i(2, 2) if ab.get("leaps") == true else Vector2i(0, 1))   # Guardian Leap: an ally to leap to
		if not grid.is_walkable(ally_cell):
			ally_cell = at + Vector2i(0, 1)
		var ally := _unit("fighter", Unit.Side.PLAYER, ally_cell, grid)
		ally.hp = maxi(ally.max_hp / 2, 1)   # something for a heal, a cleanse or a buff to show
		ally.physical_armor = 0
		ally.statuses[&"restrained"] = 2
		ally.statuses[&"guarded"] = 2
		if ab.item_effect == &"rescue":   # Last Light lifts a Down ally
			ally.hp = 0
			ally.go_down(2)
		units.append(ally)
	if choice["foe"] == "Yes":
		units.append(_unit("goblin", Unit.Side.ENEMY, at + Vector2i(0, -1), grid))
	if not (ab.get("shard") in [null, &""]):   # a shard skill: enemies where its shards go, so the shatter shows
		for off: Vector2i in SHARD_FOES:
			if not units.any(func(u: Unit) -> bool: return u.cell == TARGET_CELL + off):
				units.append(_unit("goblin", Unit.Side.ENEMY, TARGET_CELL + off, grid))
	stage = Stage3D.new()
	stage.name = "Stage"
	add_child(stage)
	stage.build_map(grid, MAP)
	if bench_scene.is_empty():
		var paint := GroundPaint.new()
		paint.name = "GroundPaint"
		stage.add_child(paint)
		paint.paint(stage, grid, &"RIVER_VALLEY", [], 1, "noon", MAP)
	else:
		PreviewScenes.dress(stage, bench_scene, grid, bench_offset, MAP)
	for u in units:
		stage.add_unit(u)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	battle = Battle.new(grid, units, rng)
	battle.log_message.connect(_log)
	battle.ground_changed.connect(_draw_ground)
	battle.unit_stepped.connect(func(u: Unit, c: Vector2i) -> void:   # pushes, pulls and slides move on the bench too, at the cast's impact
		if director != null and (director.busy or director.casting):
			stage.hold_where_drawn(u)
			held_steps.append([u, c, u.height])
		else:
			stage.move_unit(u))
	battle.tremor_landed.connect(func(cells: Array, ab: Ability) -> void: director.tremor_hit(cells, ab))
	battle.tremor_shot.connect(func(a: Vector2i, b: Vector2i, ab: Ability) -> void: director.tremor_shot(a, b, ab))
	_put_ground()
	director = CombatDirector.new()
	held_steps.clear()
	director.name = "CombatDirector"
	add_child(director)
	director.setup(stage, battle)
	director.sound_cue.connect(Sound.play)
	director.unit_hit.connect(func(_u: Unit) -> void: _show_profiles(true))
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
	attacker_panel.away_from = func() -> Vector3: return stage.unit_chest(target) if stage != null and stage.has_unit(target) else Vector3.INF
	target_panel.away_from = func() -> Vector3: return stage.unit_chest(attacker) if stage != null and stage.has_unit(attacker) else Vector3.INF
	attacker_panel.track(stage.camera, func() -> Vector3: return stage.unit_chest(attacker), half)
	target_panel.track(stage.camera, func() -> Vector3: return stage.unit_chest(target), half)
	_show_profiles(false)
	attacker_panel.show_panel()
	target_panel.show_panel()
	director.finished.connect(_on_finished)
	director.impact.connect(func() -> void:
		for row: Array in held_steps:
			stage.release_rest(row[0])
			stage.move_unit(row[0], row[1], row[2])
		held_steps.clear())
	if ab.item_effect == &"":   # lay what the skill needs now (its wall, ground, rubble, orbs), so picking it shows it, not only Use
		_prep_tremor(ab)
		_prep_ground(ab)
		_prep_orbs(ab)
		_prep_pyro(ab)
		_prep_torrent(ab)
		_prep_tempest(ab)
		_prep_wind(ab)
		_prep_stacks(ab)
		_prep_smoke(ab)
		_prep_path(ab)
		_prep_thorn(ab)
		_draw_ground()
	_show_card()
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


## The bench's target: the Target row's unit file.
func _target_file() -> String:
	return String(choice.get("target_unit", "Orc")).to_lower().replace(" ", "_")


## The caster at the Caster level row's level: level 1 is the class as it starts; higher, a party member as the run makes one
## (rolled growth, a skill a level), so its stats are a real level's.
func _caster(file: String, cell: Vector2i, grid: Grid) -> Unit:
	var level := int(choice.get("caster_level", "1"))
	if level <= 1:
		return _unit(file, Unit.Side.PLAYER, cell, grid)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([file, level])   # the same caster each Reset
	var u: Unit = PartyUnit.build(_party_member(file, level, rng), cell)
	u.height = grid.height_at(cell)
	return u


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
	target.physical_armor = GUARD_POINTS if choice["guard"] == "Armor" else 0
	target.magic_barrier = GUARD_POINTS if choice["guard"] == "Barrier" else 0
	target.armor_shred_stacks = int(choice["stacks"])
	target.fracture_stacks = int(choice["stacks"])
	if choice["status"] == "Chilled":   # the Frostbinder's shard skills spend it: the hit resets their cooldown
		target.statuses[&"chilled_1"] = 2
	elif choice["status"] != "None":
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


var _ground_waiting := false   # a ground change arrived mid-animation: drawn once the animation is over

## As in a fight (BattleView._on_ground_changed): what a cast or a landing lays appears once its animation is done.
func _draw_ground() -> void:
	if _ground_waiting:
		return
	if director != null and (director.busy or director.effects_running > 0):
		_ground_waiting = true
		var start := Time.get_ticks_msec()
		while (director.busy or director.effects_running > 0) and Time.get_ticks_msec() - start < 4000 and is_inside_tree():
			await get_tree().process_frame
		_ground_waiting = false
	var drawn := {}
	for c: Vector2i in battle.field.tiles:
		drawn[c] = battle.field.tiles[c]["id"]
	for c: Vector2i in battle.field.burning_cells():
		drawn[c] = &"fire"
	stage.set_surfaces(drawn)
	stage.sync_heights()   # raised or sunken ground moves who stands on it
	_draw_aim()


## The bench shows what aiming shows in a fight (BattleView's colours): the skill's range in red, the tiles it will hit at
## its aim in deep red, and the attacker's tile in yellow. Redrawn whenever the ground changes, so a Bound skill's range
## follows the ground laid for it.
const HL_RANGE := Color(0.9, 0.12, 0.12, 0.55)
const HL_AREA := Color(0.75, 0.0, 0.05, 0.85)
const HL_SWEET := Color(0.9, 0.0, 0.0, 1.0)   # a Firebrand spell's Sweet Spots
const HL_ORIGIN := Color(1.0, 0.8, 0.0, 0.9)   # where the skill starts when not from the caster
const HL_ECHO := Color(0.3, 0.9, 1.0, 0.45)   # BattleView's: the tiles a shard crosses
const HL_CURRENT := Color(1.0, 1.0, 0.3, 0.5)
const HL_PENDING := Color(0.75, 0.0, 0.05, 0.85)   # a Tremor sequence's tiles still to land, with their ticks left
## The bench plays a tick sequence at this many seconds a tick.
const BENCH_TICK_TIME := 0.25

func _draw_aim() -> void:
	if battle == null or stage == null or attacker == null:
		return
	var ab := _action()
	var grid = battle.grid
	var colors := {}
	for c: Vector2i in grid.heights.keys():
		if grid.is_aim_tile(c) and Rules.legal_aim(attacker, ab, attacker.cell, c):
			colors[c] = HL_RANGE
	var aim := _aim_cell(ab)
	if ab.get("duel") == &"throw":
		battle._aim_dir = ORB_THROW_LANDING - aim   # Orb Throw's second click, as Use will make it
	var thunder: Dictionary = _thunder_shape(ab, aim)   # the Thunderer's fan, bounce, path, ring: tiles no unit stands on too
	for c: Vector2i in thunder.get("cells", []):
		if grid.is_aim_tile(c):
			colors[c] = HL_ECHO
	var shaped: Array[Vector2i] = battle.aim_cells(attacker, ab, aim)
	if shaped.is_empty():
		for c: Vector2i in grid.heights.keys():
			if Grid.distance(aim, c) <= maxi(ab.area_radius, ab.effect_radius):
				shaped.append(c)
		shaped.append_array(Rules.hit_cells(attacker, ab, attacker.cell, aim))   # a weapon's shape
	if _flag(ab, "hollow"):
		shaped.erase(aim)   # Eyewall spares its center
	for c: Vector2i in shaped:
		if grid.is_aim_tile(c):
			colors[c] = HL_AREA
	if ab.get("aims_tile") != true and ab.item_effect == &"":
		for u: Unit in battle.victims_at(attacker, ab, aim):   # whoever a unit-picking shape takes
			colors[u.cell] = HL_AREA
	for c: Vector2i in battle.aim_sweet(attacker, ab, aim):
		if grid.is_aim_tile(c):
			colors[c] = HL_SWEET
	for c: Vector2i in battle.aim_origins(attacker, ab, aim):
		colors[c] = HL_ORIGIN
	var shards := battle.shard_preview(attacker, ab, aim)   # where its shards fly, whom they reach
	for c: Vector2i in shards.get("paths", []):
		if grid.is_aim_tile(c) and colors.get(c) != HL_AREA:
			colors[c] = HL_ECHO
	for c: Vector2i in shards.get("hits", []):
		colors[c] = HL_AREA
	var pending: Array = battle.sequence_cells()
	if not pending.is_empty():   # while a sequence plays, show only what is still to land
		colors.clear()
		for c: Vector2i in pending:
			if grid.is_aim_tile(c):
				colors[c] = HL_PENDING
	colors[attacker.cell] = HL_CURRENT
	stage.set_highlights(colors)
	# the aimed shot's flight, cut where something blocks it, as in a fight (battle_view.gd _update_shot_path)
	if Battle.flies(ab) and aim != attacker.cell and grid.has_tile(aim) and pending.is_empty() and (director == null or not director.busy):
		var stop := battle.blocked_shot(attacker, ab, aim)
		var straight: bool = Rules.form_of(attacker, ab).get("shape", &"") in [&"line", &"first"]
		var at_unit := battle.unit_at(aim)
		stage.set_shot_path(stage.unit_head(attacker), stage.unit_head(at_unit) if at_unit != null else stage.cell_top(aim) + Vector3(0.0, 0.4, 0.0),
				not straight, Vector3.INF if stop == Battle.NO_STOP else stage.cell_top(stop))
	else:
		stage.set_shot_path(Vector3.ZERO, Vector3.ZERO, false)
	if director != null:
		director.show_tremor(battle.tremor_props())
	var labels: Array = battle.tremor_marks() + (battle.aim_marks(attacker, ab, aim) if pending.is_empty() else [])
	if pending.is_empty() and battle.shard_preview(attacker, ab, aim).get("reset", false):
		labels.append({"cell": aim, "text": "READY"})   # Chilled: the hit spends it and the skill is ready again
	if pending.is_empty():
		labels.append_array(thunder.get("marks", []))
	stage.set_cast_labels(labels)


func _is_support(ab: Ability) -> bool:
	return ab.get("heals") == true or ab.get("cleanses") == true or ItemEffects.ON_ALLIES.has(ab.item_effect) 			or ab.get("verdant") in [&"cocoon", &"mirror"]   # Cocoon, Mirror Thorn: the ally beside you


func _aim_cell(ab: Ability) -> Vector2i:
	if ItemEffects.ON_SELF.has(ab.item_effect):
		return attacker.cell
	if ab.item_effect == &"rescue":
		return attacker.cell + Vector2i(0, 1)   # the Down ally (_setup_arena)
	if ab.get("tremor_kind") in [&"thump", &"drag_fault"]:   # a tile of the caster's Fault Field, the one nearest the target
		var field: Array = battle.own_fault(attacker)
		if not field.is_empty():
			field.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return Grid.distance(x, TARGET_CELL) < Grid.distance(y, TARGET_CELL))
			return field[0]
	var thunder_aim := _thunder_aim(ab)
	if thunder_aim != NO_CELL:
		return thunder_aim
	var wind_aim := _wind_aim(ab)
	if wind_aim != NO_CELL:
		return wind_aim
	if ab.range_tiles == 0 and ab.get("weapon_dice") != true:
		return attacker.cell   # a guard, a buff on yourself, or a skill around you
	if _is_support(ab):
		if ab.get("leaps") == true:   # Guardian Leap: the ally stands off where it can be leapt to (_setup_arena)
			for u: Unit in units:
				if u.side == attacker.side and u != attacker:
					return u.cell
		return attacker.cell + Vector2i(0, 1)
	if ab.get("verdant") == &"leap":
		return _free_near(TARGET_CELL)   # Leaf Leap: a free tile in its reach
	match ab.get("verdant"):   # the Thornweaver's (_prep_thorn laid what they need)
		&"seed":
			return _free_near(TARGET_CELL)   # Sow Seed: a free tile
		&"rescue":
			for d: Vector2i in [Vector2i(0, 3), Vector2i(0, -3), Vector2i(-3, 0), Vector2i(3, 0)]:   # Rescue Vine: the ally 3 away
				var c := attacker.cell + d
				var u := battle.unit_at(c)
				if u != null and u.side == attacker.side:
					return c
			return _thorn_ally_far()
		&"burrow":
			var seeds: Array = battle.seeds_of(attacker)
			return seeds[0]["cell"] if not seeds.is_empty() else TARGET_CELL
	if ab.get("board_object") in [&"ball", &"block"]:
		return _free_near(TARGET_CELL)   # Ball Lightning, Ice Block: on a free tile
	if int(ab.get("tentacle") if ab.get("tentacle") != null else 0) > 0:   # Water Tentacle: from your water beside the target
		var best := Vector2i(-999, -999)
		for g: Vector2i in battle.own_ground(attacker):
			if g != TARGET_CELL and (best.x == -999 or Grid.distance(g, TARGET_CELL) < Grid.distance(best, TARGET_CELL)):
				best = g
		if best.x != -999:
			return best
	if ab.get("tremor_kind") == &"whirlpool":
		return TARGET_CELL - Vector2i(1, 0)   # the whirl runs round the aim; its centre is safe. Below the target was 5 away: out of range
	match ab.get("pyro"):
		&"hellring":
			return TARGET_CELL - Vector2i(2, 0)   # the ring 2 out takes the target; its centre is safe
		&"cook", &"shield":
			return attacker.cell
		&"slide":
			return attacker.cell + Vector2i(0, 3)   # the far end of the line _prep_pyro laid
	match ab.get("duel"):   # the Firebrand: the orb its skill works on (_prep_orbs laid it), or a free tile
		&"aura_orb", &"nova_orb", &"hop":
			return _free_near(TARGET_CELL)
		&"throw", &"recall", &"step", &"decoy", &"closing", &"flicker", &"wheel_nova":
			var orbs: Array = battle.orbs_of(attacker, &"nova_orb" if ab.get("duel") == &"wheel_nova" else &"")
			return orbs[0]["cell"] if not orbs.is_empty() else TARGET_CELL
		&"twin":
			var nova: Array = battle.orbs_of(attacker, &"nova_orb")
			return _free_near(nova[0]["cell"]) if not nova.is_empty() else TARGET_CELL
		&"rush":
			return TARGET_CELL + Vector2i(1, 0)   # through the target, to the tile behind it
	match ab.get("tremor_kind"):   # Tremor skills with a shape of their own
		&"boulder", &"slab":
			return attacker.cell + Vector2i(1, 0)   # from beside the caster, toward the target
		&"push_pull_wall":
			return attacker.cell + Vector2i(2, 0)   # the stone _prep_tremor raised before the target
		&"dive", &"excavation":
			return _free_near(TARGET_CELL)
		&"shaft":
			return attacker.cell + Vector2i(0, 1)   # the tile _prep_tremor raised a level
	if _flag(ab, "aim_own_fire") or _flag(ab, "aim_own_brambles") or _flag(ab, "aim_own_stone"):
		return _own_ground_near(TARGET_CELL)   # Flame Burst, Thorn Burst, Shrapnel: a tile of the caster's ground
	var moves: Variant = ab.get("moves_user")
	if moves == &"behind":
		return TARGET_CELL   # Shadowstep: aimed at the enemy, it steps to the tile behind it
	if moves == &"sidestep":
		return _free_near(attacker.cell)   # Sidestep: a free tile beside you, in its reach
	if moves == &"overtake":
		return TARGET_CELL   # Overtake: aimed at the enemy Closing In (_prep_path)
	if moves == &"trail":
		var trail: Array = attacker.item_state.get(&"trail", [])
		return trail[trail.size() - 1] if not trail.is_empty() else attacker.cell   # Escape Route: the far end of its Trail
	if ab.get("around_ally") == true:
		return PATH_ALLY_AT   # Disengage Volley: the ally beside the target
	if ab.get("ranger_kind") == &"running":
		return _run_lane(2)   # Running Fire: two free tiles in a straight line
	if moves != null and moves != &"":
		var own := _own_ground_near(TARGET_CELL)
		return own if moves in [&"to_own_fire", &"to_own_stone"] and own.x != -999 else _free_near(TARGET_CELL)
	if ab.get("guard") != null and ab.get("guard") != &"" or (ab.range_tiles == 0 and ab.get("weapon_dice") != true):
		return attacker.cell   # a guard, or a skill around the caster
	if ab.get("aims_tile") == true and ab.get("ground") == &"stone":
		return _free_near(TARGET_CELL)   # a pillar or wall doesn't rise under a unit
	return TARGET_CELL

func _flag(ab: Ability, key: String) -> bool:
	return ab.get(key) == true

## A free tile beside `c`, the attacker's side first.
func _free_near(c: Vector2i) -> Vector2i:
	for d: Vector2i in [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0)]:
		if battle._free_tile(c + d):
			return c + d
	return c

## The tile of the attacker's channeled ground nearest `c`, or (-999, -999).
func _own_ground_near(c: Vector2i) -> Vector2i:
	var best := Vector2i(-999, -999)
	for g: Vector2i in battle.own_ground(attacker):
		if best.x == -999 or Grid.distance(g, c) < Grid.distance(best, c):
			best = g
	return best

## Skills the plain resolve can't show: tiles, the caster's own tile, channels, moves, guards and Bound skills go through the real use.
func _needs_real_use(ab: Ability, victims: Array) -> bool:
	if ab is SkillDef:
		return true   # a skill's riders (cleanses, pulls, lifts, ground) run only on the real path
	if victims.is_empty() or ab.get("aims_tile") == true or ab.get("bound") == true or int(ab.get("channel_ticks") if ab.get("channel_ticks") != null else 0) > 0:
		return true
	var moves: Variant = ab.get("moves_user")
	var guard: Variant = ab.get("guard")
	return (moves != null and moves != &"") or (guard != null and guard != &"") or ab.range_tiles == 0 or ab.charge_speed > 0

## What other skills need before they do anything: the ground they read under the target, a status on it, a walk or a
## spread built up this turn, a quake to echo.
func _prep_needs(ab: Ability) -> void:
	var under: StringName = &""
	if ab.get("detonates") == true:
		under = &"oil"
	elif ab.get("flashover") == true:
		under = &"fire"
	elif ab.get("board_object") == &"head":
		under = &"water"
	elif ab.get("wind") != null and ab.get("wind") != &"" and String(ab.display_name).contains("Cinder Drive"):
		under = &"smoke"
	if under != &"":
		battle.field.tiles[TARGET_CELL] = {"id": under, "ticks": 20}
		battle.field.revision += 1
		battle._ground_changed()
		_log("(First: %s under the target.)" % String(under).capitalize())
	if ab.get("needs_restrained") == true:
		target.add_status(&"restrained", 2)
	if ab.get("needs_wet") == true:
		target.add_status(&"wet", 2)
	if ab.get("frost_kind") == &"burst" and int(target.item_state.get(&"shards", 0)) <= 0:
		target.item_state[&"shards"] = 3   # Shard Burst: as if three shards were stuck in it
		_log("(First: 3 shards in the target.)")
	if ab.get("frost_kind") == &"spread" and target.status_in(&"chilled") == &"":
		target.add_status(&"chilled_1", 2)   # Spread the Frost: a Chilled target
		_log("(First: the target is Chilled.)")
	if int(ab.get("stride_needed") if ab.get("stride_needed") != null else 0) > 0:
		attacker.item_state[&"stride"] = int(ab.get("stride_needed"))
	if int(ab.get("spread_needed") if ab.get("spread_needed") != null else 0) > 0:
		var spread: Array = []
		for _i in int(ab.get("spread_needed")):
			spread.append(target)   # as if it had hit that many enemies this turn
		attacker.item_state[&"spread"] = spread
	if ab.get("tremor_kind") == &"echo" and not attacker.item_state.has(&"last_quake"):
		var cells: Array = []
		for x in range(-1, 2):
			for y in range(-1, 2):
				cells.append(TARGET_CELL + Vector2i(x, y))
		attacker.item_state[&"last_quake"] = {"cells": cells, "dice": "2d6"}   # as if a Rock Fall had just landed

## What a Tremor skill needs on the board: rubble under the target (Fault Spike), stone at the right distance (Push-Pull Wall),
## a tile of another height (Shaft).
func _prep_tremor(ab: Ability) -> void:
	_prep_needs(ab)
	if ab.get("needs_on_rubble") == true:
		battle.field.apply(&"rubble", [TARGET_CELL])
		battle._ground_changed()
	match ab.get("tremor_kind"):
		&"push_pull_wall":
			var at := attacker.cell + Vector2i(2, 0)
			if not battle.own_stone(attacker).has(at):
				battle._start_channel(attacker, SkillCatalog.by_id(&"stone_wall"), at)
				_log("(First: Stone Wall, so %s has its stone.)" % ab.display_name)
		&"shaft":
			battle.grid.set_tile(attacker.cell + Vector2i(0, 1), battle.grid.height_at(attacker.cell) + 1)

## Where the caster stands for a Firebrand shape, back from the target, so the target is on the shape's Sweet Spot aimed at it.
## Pyre Rush: 2 back, so the dash crosses the target to the free tile behind. Crossfire: 4 back, so your line meets the orb's on it.
const DUEL_STAND := {
	&"pincer": Vector2i(3, 3), &"sweep": Vector2i(2, 0), &"corner": Vector2i(2, 0), &"ring": Vector2i(2, 0), &"crescent": Vector2i(2, 0),
	&"wheel": Vector2i(3, 0), &"boomerang": Vector2i(3, 0), &"spiral": Vector2i(3, 0), &"roast": Vector2i(3, 0), &"fanning": Vector2i(4, 0),
	&"crossfire": Vector2i(4, 0), &"rush": Vector2i(2, 0),
}

## Torrent's needs, read off the skills' text: Flash Freeze, and the channels that chill (Winter Heart, Ice Stream, Numbing
## Tether), want the target Wet I so their extra shows; Spread the Frost wants it Chilled with a Wet enemy beside it.
## Laid fresh before each use.
func _prep_torrent(ab: Ability) -> void:
	var wet: bool = int(ab.get("consumes_wet_steps") if ab.get("consumes_wet_steps") != null else 0) > 0 or _flag(ab, "needs_wet") \
			or ab.get("frost_kind") in [&"heart", &"stream", &"tether", &"spread"]
	if wet and not target.has_status(Tuning.STATUS_WET):
		target.add_status(Tuning.STATUS_WET, 2)
		_log("(First: the target is Wet, so %s shows its extra.)" % ab.display_name)
	if ab.get("frost_kind") == &"spread":
		target.statuses.erase(Tuning.STATUS_WET)
		if target.status_in(&"chilled") == &"":
			target.add_status(&"chilled_1", 2)
		var beside := TARGET_CELL + Vector2i(0, 1)
		var other: Unit = battle.unit_at(beside)
		if other == null:
			other = _unit("goblin", Unit.Side.ENEMY, beside, battle.grid)
			battle.units.append(other)
			units.append(other)
			stage.add_unit(other)
		other.add_status(Tuning.STATUS_WET, 2)

## --- Tempest: the Thunderer ---------------------------------------------------------------------------------------------
## Where a Thunderer's caster stands when the default (its range back from the target) doesn't fit its shape. Carom aims up and left
## through the target, meets the top edge and bounces back down; the paths start at the top left; the chain and the wire need the
## chain close (a wire snaps past 6 tiles); Picket Line stands near both its allies.
const THUNDER_STAND := {
	&"carom": Vector2i(8, 5), &"trident": Vector2i(2, 1), &"winding_bolt": Vector2i(2, 1), &"picket_line": Vector2i(4, 3),
	&"arc_jump": Vector2i(4, 3), &"crescendo": Vector2i(4, 3), &"live_wire": Vector2i(4, 3),
}
const NO_CELL := Vector2i(-999, -999)
## The ends of the 3 legs Trident and Winding Bolt draw on the bench: east 3, south 2, east 3, through the target.
const THUNDER_PATH: Array[Vector2i] = [Vector2i(5, 1), Vector2i(5, 3), Vector2i(8, 3)]
## Rebound's exit on the bench: left of the line, so the bolt bends off the target's row. A unit straight on is spared.
const REBOUND_EXIT := Vector2i(0, -1)
## Picket Line's two allies (the second within 5 of the first), with the target on the line between them.
const PICKET_ENDS: Array[Vector2i] = [Vector2i(6, 1), Vector2i(6, 5)]
## The chain Arc Jump, Crescendo and Live Wire run along: an enemy, an ally, an enemy, each within 2 of the last and no nearer one to skip.
const THUNDER_CHAIN := [["goblin", Unit.Side.ENEMY, Vector2i(7, 3)], ["fighter", Unit.Side.PLAYER, Vector2i(8, 4)], ["goblin", Unit.Side.ENEMY, Vector2i(8, 5)]]
## The units each Thunderer skill reaches besides the target: file, side, cell. Allies stand where the skill hits them too.
const THUNDER_CAST := {
	&"forked_lightning": [["goblin", Unit.Side.ENEMY, Vector2i(7, 2)], ["goblin", Unit.Side.ENEMY, Vector2i(8, 4)], ["fighter", Unit.Side.PLAYER, Vector2i(8, 2)]],
	&"bridge": [["goblin", Unit.Side.ENEMY, Vector2i(9, 3)], ["fighter", Unit.Side.PLAYER, Vector2i(7, 3)]],
	&"eyewall": [["goblin", Unit.Side.ENEMY, Vector2i(5, 3)], ["goblin", Unit.Side.ENEMY, Vector2i(5, 4)]],
	&"carom": [["goblin", Unit.Side.ENEMY, Vector2i(1, 2)]],
	&"trident": [["goblin", Unit.Side.ENEMY, Vector2i(8, 3)]],
	&"winding_bolt": [["goblin", Unit.Side.ENEMY, Vector2i(8, 3)], ["fighter", Unit.Side.PLAYER, Vector2i(5, 2)]],
	&"rebound": [["goblin", Unit.Side.ENEMY, Vector2i(6, 1)], ["goblin", Unit.Side.ENEMY, Vector2i(7, 3)]],
	&"thunderclap": [["goblin", Unit.Side.ENEMY, Vector2i(7, 4)], ["fighter", Unit.Side.PLAYER, Vector2i(6, 5)]],
	&"picket_line": [["fighter", Unit.Side.PLAYER, Vector2i(6, 1)], ["fighter", Unit.Side.PLAYER, Vector2i(6, 5)]],
	&"rolling_thunder": [["fighter", Unit.Side.PLAYER, Vector2i(7, 3)], ["goblin", Unit.Side.ENEMY, Vector2i(8, 3)]],
	&"linked_current": [["goblin", Unit.Side.ENEMY, Vector2i(6, 4)]],
	&"arc_jump": THUNDER_CHAIN, &"crescendo": THUNDER_CHAIN, &"live_wire": THUNDER_CHAIN,
}

func _thunderer(ab: Ability) -> SkillDef:
	if ab is SkillDef and (ab as SkillDef).archetype == &"thunderer":
		return ab as SkillDef
	return null


## A Thunderer skill's needs, laid fresh before each use: the units its shape reaches (THUNDER_CAST), its drawn path, a Conductive
## target for Thunderclap's burst, Fracture for the three payoffs. The extras are tough, so a skill can be used again and again.
func _prep_tempest(ab: Ability) -> void:
	var s := _thunderer(ab)
	if s == null:
		return
	for row: Array in THUNDER_CAST.get(s.skill_id, []):
		var at: Vector2i = row[2]
		if battle.unit_at(at) != null:
			continue
		var u := _unit(String(row[0]), int(row[1]), at, battle.grid)
		u.max_hp = TOUGH_HP
		u.hp = TOUGH_HP
		battle.units.append(u)
		units.append(u)
		stage.add_unit(u)
	if s.path_leg > 0:
		battle.aim_path = THUNDER_PATH.duplicate()
	else:
		battle.aim_path = []
	battle._aim_dir = _thunder_dir(ab)   # the second click, so the aim and the forecast read it as Use will (Rebound's exit)
	if s.locks_on and s.clap_burst != "" and target.status_in(&"conductive") == &"":
		target.add_status(&"conductive_1", 2)
		_log("(First: the target is Conductive, so %s's burst shows.)" % ab.display_name)
	var payoff: Variant = ab.get("stacks")
	if payoff is Array and not (payoff as Array).is_empty() and target.fracture_stacks == 0:
		target.fracture_stacks = 3
		_log("(First: 3 Fracture on the target, so %s has something to spend.)" % ab.display_name)


## --- Tempest: the Windwalker ----------------------------------------------------------------------------------------
## Gale Haul, Tailwind and Wind Glide work on an ally: one stands here, off to the side (Gale Haul pulls it in beside you).
const WIND_ALLY_OFFSET := Vector2i(2, 2)
## The Bound skills on a storm need one: a Tornado planted 3 ahead of the caster (Orbit also a Hurricane 2 below it, its
## eye), going down; Surf's ally stands beside the Tornado's foot.
const WIND_STORM_OFFSET := Vector2i(3, 0)
const WIND_EYE_OFFSET := Vector2i(0, 2)
const WIND_SURF_OFFSET := Vector2i(0, 2)
## Return Gust: the caster stands 4 back, so the target's bolt at it is a ranged attack the gust can blow back.
const WIND_STAND := {&"return_gust": Vector2i(2, 3)}

func _windwalker(ab: Ability) -> SkillDef:
	return ab as SkillDef if ab is SkillDef and (ab as SkillDef).archetype == &"windwalker" else null

## A Windwalker skill's needs, laid fresh before each use: the ally for an ally skill, a storm for a Bound skill on one.
func _prep_wind(ab: Ability) -> void:
	var s := _windwalker(ab)
	if s == null:
		return
	if s.wind in [&"haul", &"tailwind", &"glide"]:
		_bench_ally(attacker.cell + WIND_ALLY_OFFSET)
	if s.storm_mod == &"":
		return
	var tornado_at := attacker.cell + WIND_STORM_OFFSET
	if s.storm_mod == &"surf":
		_bench_ally(tornado_at + WIND_SURF_OFFSET)
	var has := func(sk: StringName) -> bool: return battle.board_objects.any(func(o: Dictionary) -> bool: return o["kind"] == &"storm" and o["sk"] == sk and o["owner"] == attacker)
	var was: bool = director.enabled
	director.enabled = false   # laid quietly: the storm stands there, its cast doesn't play
	if s.storm_mod == &"orbit" and not has.call(&"hurricane"):
		_bench_storm(&"hurricane", tornado_at + WIND_EYE_OFFSET, Vector2i(0, 1))
	if not has.call(&"tornado"):
		_bench_storm(&"tornado", tornado_at, Vector2i(1, 0))   # toward the target: Anchor's Rooted, Counterspin's pull reach it
	director.enabled = was
	_log("(First: a Tornado, so %s has a storm to work on.)" % ab.display_name)

## A skill that can only be aimed at a target with stacks on it (Chain Drag, Challenge: 3 Armor Shred): the target gets at
## least that many, laid fresh before each use (the use spends them), so the skill can always be watched.
func _prep_stacks(ab: Ability) -> void:
	var need := int(ab.get("needs_stacks")) if ab.get("needs_stacks") != null else 0
	if need <= 0 or target == null or Battle.has_needed_stacks(ab, target):
		return
	if Battle.uses_shred(ab):
		target.armor_shred_stacks = maxi(target.armor_shred_stacks, need)
	else:
		target.fracture_stacks = maxi(target.fracture_stacks, need)
	_log("(First: %d stacks on the target, so %s can be used.)" % [need, ab.display_name])

## Vanish needs a free Smoke tile: one is laid where the bench aims it, beside the target.
func _prep_smoke(ab: Ability) -> void:
	if ab.get("moves_user") != &"to_smoke":
		return
	var c := _free_near(TARGET_CELL)
	if battle.field.tiles.has(c) and battle.field.tiles[c].get("id") == &"smoke":
		return
	battle.field.tiles[c] = {"id": &"smoke", "ticks": 20}
	battle.field.revision += 1
	battle._ground_changed()
	_log("(First: Smoke beside the target, so %s has somewhere to go.)" % ab.display_name)

## The Pathfinder's needs, laid fresh before each use: a Trail for Escape Route, an enemy Closing In on an ally for Overtake,
## an ally beside the target for Disengage Volley.
const PATH_ALLY_AT := TARGET_CELL + Vector2i(0, 1)

func _prep_path(ab: Ability) -> void:
	var moves: Variant = ab.get("moves_user")
	if moves == &"trail":
		var lane := _run_lane(2)
		if lane != attacker.cell:
			var d := (lane - attacker.cell) / 2
			attacker.item_state[&"trail"] = [attacker.cell + d, lane]
			_log("(First: a Trail walked behind you, so Escape Route has somewhere to go.)")
	if moves == &"overtake" or ab.get("around_ally") == true:
		_bench_ally(PATH_ALLY_AT)
		var ally := battle.unit_at(PATH_ALLY_AT)
		if moves == &"overtake" and ally != null:
			target.item_state[&"closing_in"] = ally
			_log("(First: an ally, and the target Closing In on it.)")

## The Thornweaver's needs, laid fresh before each use: a Seed for Burrow Step, Seeds round the target for Mass
## Sprout, an ally 3 away for Rescue Vine, the target Restrained for Pitcher Bloom.
func _thorn_ally_far() -> Vector2i:
	for d: Vector2i in [Vector2i(0, 3), Vector2i(0, -3), Vector2i(-3, 0), Vector2i(3, 0)]:
		if battle._free_tile(attacker.cell + d):
			return attacker.cell + d
	return attacker.cell + Vector2i(0, 1)

func _prep_thorn(ab: Ability) -> void:
	match ab.get("verdant"):
		&"burrow":
			if battle.seeds_of(attacker).is_empty():
				battle._add_seed(attacker, _free_near(TARGET_CELL), 30)
				_log("(First: a Seed, so %s has one.)" % ab.display_name)
		&"mass_sprout":
			if battle.seeds_of(attacker).is_empty():
				for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1)]:
					if battle._free_tile(TARGET_CELL + d):
						battle._add_seed(attacker, TARGET_CELL + d, 30)
				_log("(First: Seeds round the target, so Mass Sprout has some.)")
		&"rescue":
			_bench_ally(_thorn_ally_far())
		&"pitcher":
			if target != null and target.is_alive() and not target.has_status(&"restrained") and target.item_state.get(&"held_by") == null:
				target.add_status(&"restrained", 2)
				_log("(First: the target is Restrained, so Pitcher Bloom can swallow it.)")

## A tile `n` free tiles away from the attacker in a straight line (the first direction that is clear), or its own tile.
func _run_lane(n: int) -> Vector2i:
	for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var ok := true
		for k in range(1, n + 1):
			if not battle._free_tile(attacker.cell + d * k):
				ok = false
				break
		if ok:
			return attacker.cell + d * n
	return attacker.cell

## A tough ally of the caster's on `at`, unless one stands there.
func _bench_ally(at: Vector2i) -> void:
	if battle.unit_at(at) != null:
		return
	var u := _unit("fighter", Unit.Side.PLAYER, at, battle.grid)
	u.max_hp = TOUGH_HP
	u.hp = TOUGH_HP
	battle.units.append(u)
	units.append(u)
	stage.add_unit(u)

## Plants the caster's storm `sk` (the catalog's skill of that storm) on `at`, going `dir`, with Energy and AP paid for it.
func _bench_storm(sk: StringName, at: Vector2i, dir: Vector2i) -> void:
	var skill: SkillDef = null
	for x: SkillDef in SkillCatalog.all():
		if x.archetype == &"windwalker" and x.get("storm") == sk:
			skill = x
			break
	if skill == null:
		return
	attacker.ap = attacker.max_ap
	attacker.battery.clear()
	for i in Tuning.BATTERY_SLOTS:
		attacker.add_energy()
	battle.current = attacker
	battle.state = Battle.State.WAIT_INPUT
	battle._aim_dir = dir
	battle._use_storm(attacker, skill, at, dir, 1)

## Where a Windwalker skill is aimed on the bench: the ally, the storm, or Surf's ally beside it.
func _wind_aim(ab: Ability) -> Vector2i:
	var s := _windwalker(ab)
	if s == null:
		return NO_CELL
	if s.wind in [&"haul", &"tailwind", &"glide"]:
		return attacker.cell + WIND_ALLY_OFFSET
	if s.wind == &"whirl":
		return TARGET_CELL - Vector2i(1, 0)   # beside the target, so it steps round the tile
	if s.storm_mod == &"surf":
		return attacker.cell + WIND_STORM_OFFSET + WIND_SURF_OFFSET
	if s.storm_mod != &"":
		return attacker.cell + WIND_STORM_OFFSET
	return NO_CELL

## Sprout fires on its own: Seeds beside the target, then a weapon hit on it makes them bloom and beam at it.
func _sprout_bench(ab: Ability) -> void:
	if not attacker._innate_abilities.has(ab):   # it fires from the caster's own kit: known and memorized
		attacker._innate_abilities.append(ab)
	if not attacker._memorized.has(ab):
		attacker._memorized.append(ab)
	attacker._rebuild_abilities()
	attacker.ap = attacker.max_ap
	attacker.reacted = false
	attacker.battery.clear()
	for i in Tuning.BATTERY_SLOTS:
		attacker.add_energy()
	for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1)]:
		if battle._seed_at(attacker, TARGET_CELL + d).is_empty() and battle.grid.is_walkable(TARGET_CELL + d):
			battle._add_seed(attacker, TARGET_CELL + d, 30)
	_log("--- %s ---" % ab.display_name)
	_log("(Seeds beside the target, then a weapon hit on it.)")
	use_button.disabled = true
	director.clear_rolls()
	battle.current = attacker
	battle.state = Battle.State.WAIT_INPUT
	var die := Rules.forced_d20
	if die == 0:
		Rules.forced_d20 = 15   # the setup hit lands, so the Seeds bloom; Force the die still wins when set
	battle._resolve(attacker, weapon.ability, [target], TARGET_CELL)
	Rules.forced_d20 = die
	_draw_ground()
	if not director.busy:
		_on_finished()


## What an item's active needs before it does anything: Tally charges to spend.
func _prep_item(ab: Ability) -> void:
	if ab.item_effect == &"spend_charges" and ItemEffects.charges(attacker) <= 0:
		attacker.item_state[&"charges"] = 3   # three enemy skills' worth (charge_on_enemy_skill)
		_log("(First: 3 charges on the Tally, so %s has some to spend.)" % ab.display_name)


## Return Gust is a reaction: the target throws a bolt at the caster, and the gust blows it back on its own.
func _return_gust_bench(ab: Ability) -> void:
	if not attacker._innate_abilities.has(ab):   # it fires from the caster's own kit: known and memorized
		attacker._innate_abilities.append(ab)
	if not attacker._memorized.has(ab):
		attacker._memorized.append(ab)
	attacker._rebuild_abilities()
	attacker.ap = attacker.max_ap
	attacker.reacted = false
	attacker.battery.clear()
	for i in Tuning.BATTERY_SLOTS:
		attacker.add_energy()
	var bolt := SkillCatalog.by_id(&"far_bolt")
	if bolt == null:
		_log("No bolt to throw at the caster.")
		return
	_log("--- %s ---" % ab.display_name)
	_log("(The target throws a bolt at the caster.)")
	use_button.disabled = true
	director.clear_rolls()
	target.ap = target.max_ap
	for i in Tuning.BATTERY_SLOTS:
		target.add_energy()
	battle.current = target
	battle.state = Battle.State.WAIT_INPUT
	battle._resolve(target, bolt, [attacker], attacker.cell)
	battle.current = attacker
	if not director.busy:
		_on_finished()


## Where a Thunderer skill is aimed on the bench: the end of a drawn path, Picket Line's first ally, Eyewall's ring round the unit beside the target.
func _thunder_aim(ab: Ability) -> Vector2i:
	var s := _thunderer(ab)
	if s == null:
		return NO_CELL
	if s.path_leg > 0:
		return THUNDER_PATH[THUNDER_PATH.size() - 1]
	match s.skill_id:
		&"picket_line":
			return PICKET_ENDS[0]
		&"eyewall":
			return TARGET_CELL - Vector2i(1, 0)
	return NO_CELL


## The second click: Rebound's exit, Picket Line's second ally (as a step from the first). ZERO when the skill has none.
func _thunder_dir(ab: Ability) -> Vector2i:
	var s := _thunderer(ab)
	if s == null:
		return Vector2i.ZERO
	if s.rebound_share > 0.0:
		return REBOUND_EXIT
	if s.skill_id == &"picket_line":
		return PICKET_ENDS[1] - PICKET_ENDS[0]
	return Vector2i.ZERO


## What a Thunderer skill draws, besides the units it hits: {"cells": tiles it covers, "marks": [{cell, text}]}. The fork's fan (3 wide,
## then 5, away from the caster), Carom's bounced line, the drawn path with its legs numbered, Rebound's flight, the chain's jumps in order,
## Bridge's line, Eyewall's ring (its center marked spared), Thunderclap's reach, Picket Line's line, Storm Cell's reach, a roll's tiles.
func _thunder_shape(ab: Ability, aim: Vector2i) -> Dictionary:
	var s := _thunderer(ab)
	if s == null:
		return {}
	var cells: Array = []
	var marks: Array = []
	var hit: Array = battle.victims_at(attacker, s, aim)
	var d := Battle.dir8(aim - attacker.cell)
	if s.fork_depth > 0:
		var across := Vector2i(-d.y, d.x)
		for k in range(1, s.fork_depth + 1):
			for j in range(-mini(k, 2), mini(k, 2) + 1):
				cells.append(aim + d * k + across * j)
	elif s.carom_tiles > 0:
		cells = battle.carom_path(attacker.cell, d, s.carom_tiles, s.carom_bounces)
	elif s.path_leg > 0:
		cells = battle.bolt_path(attacker, s, aim)
		for i in battle.aim_path.size():
			marks.append({"cell": battle.aim_path[i], "text": "leg %d" % (i + 1)})
	elif s.rebound_share > 0.0:
		var way: Vector2i = battle.rebound_exit(attacker, aim)
		var c := aim
		for _k in Tuning.REBOUND_TILES:
			c += way
			if battle._bolt_blocked(c):
				break
			cells.append(c)
	elif s.arc_jumps > 0:
		for i in hit.size():
			marks.append({"cell": (hit[i] as Unit).cell, "text": str(i + 1)})
	elif s.bridges:
		if hit.size() >= 2:
			cells = SpellGeo.line((hit[0] as Unit).cell, (hit[hit.size() - 1] as Unit).cell)
	elif s.hollow:
		for c: Vector2i in battle.grid.heights.keys():
			var dist := Grid.distance(c, aim)
			if dist >= 1 and dist <= s.area_radius:
				cells.append(c)
		marks.append({"cell": aim, "text": "spared"})
	elif s.clap_reach > 0:
		for c: Vector2i in battle.grid.heights.keys():
			if Grid.distance(c, aim) <= s.clap_reach:
				cells.append(c)
	elif s.skill_id == &"picket_line":
		cells = SpellGeo.line(PICKET_ENDS[0], PICKET_ENDS[1]).filter(func(c: Vector2i) -> bool: return c != PICKET_ENDS[1])
	elif s.board_object == &"cell":
		for c: Vector2i in battle.grid.heights.keys():
			if Grid.distance(c, aim) <= 2:   # a bolt falls on the unit nearest the mark within 2 of it
				cells.append(c)
	elif s.board_object == &"roll":
		for k in s.object_ticks:
			cells.append(aim + d * k)
	if cells.is_empty() and marks.is_empty():
		return {}
	return {"cells": cells, "marks": marks}


## The Pyromancer's needs: Cook Off and Necrofire want the target Burning; Fire Slide a straight line of your fire from you to
## slide along. Laid fresh before each use.
func _prep_pyro(ab: Ability) -> void:
	match ab.get("pyro"):
		&"cook", &"necro":
			if target.status_in(&"burning") == &"":
				target.add_status(&"burning_1", 2)
				_log("(First: the target is Burning, so %s has one.)" % ab.display_name)
		&"slide":
			var line: Array = []
			for k in range(1, 4):
				line.append(attacker.cell + Vector2i(0, 1) * k)
			for c: Vector2i in line:
				battle.field._set_fire(c)
			if not battle.channels.has(attacker):
				battle.channels[attacker] = []
			for c: Vector2i in line:
				if not (battle.channels[attacker] as Array).has(c):
					(battle.channels[attacker] as Array).append(c)
			battle.field.revision += 1

## Shard skills' extra enemies, from the target: one straight down 2 (Cross Shatter, Ice Shard), one diagonal 2 (Saltire
## Shatter, Ice Shard), one diagonal 1 (Splitting Shard, the splash shards).
const SHARD_FOES: Array[Vector2i] = [Vector2i(0, 2), Vector2i(2, -2), Vector2i(1, 1)]

## The Frostbinder's held skills: on the bench they grow HELD_BENCH_TICKS ticks, then are let go. Its channels play
## FROST_CHANNEL_TICKS ticks, so their hits show.
const HELD_FROST: Array[StringName] = [&"spear", &"hail", &"sleeper", &"pendulum"]
const HELD_BENCH_TICKS := 6
const FROST_CHANNEL_TICKS := 12

## Where Orb Throw lands on the bench: beside the target, so the blast takes it.
const ORB_THROW_LANDING := TARGET_CELL + Vector2i(0, 1)

## A Firebrand skill that works on an orb needs that orb down: laid fresh before each use, where the skill reaches the target.
## Orb Throw's orb waits beside you, Recall's behind the target on your line, Closing Nova's and Flicker Lines' beside it,
## Wheel Nova's 2 off it, Crossfire's across your line from it.
func _prep_orbs(ab: Ability) -> void:
	if not ab is SkillDef or (ab as SkillDef).duel == &"":
		return
	var aura := SkillCatalog.by_id(&"conjure_aura_orb") as SkillDef
	var nova := SkillCatalog.by_id(&"conjure_nova_orb") as SkillDef
	var put := func(s: SkillDef, at: Vector2i) -> void:
		if battle.orbs_of(attacker, s.duel).any(func(o: Dictionary) -> bool: return o["cell"] == at):
			return
		battle.place_orb(attacker, s, at)
	match (ab as SkillDef).duel:
		&"throw":
			put.call(aura, attacker.cell + Vector2i(1, 1))
		&"recall":
			put.call(aura, TARGET_CELL + Vector2i(1, 0))
		&"step", &"decoy":
			put.call(aura, TARGET_CELL - Vector2i(1, 0))
		&"closing", &"flicker":
			put.call(aura, TARGET_CELL + Vector2i(1, 0))
		&"wheel_nova":
			put.call(nova, TARGET_CELL + Vector2i(0, 2))   # the first Pulse's half-ring takes the target
		&"twin":
			put.call(nova, TARGET_CELL + Vector2i(0, 2))
		&"crossfire":
			put.call(nova, TARGET_CELL + Vector2i(0, -2))   # its line runs down through the target
		_:
			return
	battle.board_objects = battle.board_objects.filter(func(o: Dictionary) -> bool: return not o.get("twin", false))

## A Bound skill (or one aimed at the caster's ground) needs that ground down: channel the archetype's first Ground skill first,
## around the ally for a support skill, else beside the target.
func _prep_ground(ab: Ability) -> void:
	var needs := _flag(ab, "bound") or _flag(ab, "aim_own_fire") or _flag(ab, "aim_own_brambles") or _flag(ab, "aim_own_stone") 			or _flag(ab, "needs_in_grove") or _flag(ab, "grove_allies") or int(ab.get("rockslide") if ab.get("rockslide") != null else 0) > 0 			or int(ab.get("edge_pull") if ab.get("edge_pull") != null else 0) > 0 or _flag(ab, "quake_enemies") or _flag(ab, "harvest")
	var moves: Variant = ab.get("moves_user")
	if moves in [&"to_own_fire", &"to_own_stone"]:
		needs = true
	if not needs or not battle.own_ground(attacker).is_empty() or not ab is SkillDef:
		return
	var ground: SkillDef = null
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == (ab as SkillDef).archetype and s.personal_to == "" and s.channel_ticks > 0 and s.ground != &"":
			if _flag(ab, "bound") and (ab as SkillDef).archetype == &"quakebreaker" and s.ground != &"fault":
				continue   # a Quakebreaker's Bound skills work from the Fault Field ("a tile of your field"), not Tremor Pulse
			if ab.get("rockslide") != null and int(ab.get("rockslide")) > 0 and s.ground != &"raised":
				continue   # Rockslide wants raised ground
			if (_flag(ab, "quake_enemies") and s.ground != &"quake") or (int(ab.get("edge_pull") if ab.get("edge_pull") != null else 0) > 0 and s.ground != &"fissure"):
				continue
			ground = s
			break
	if ground == null:
		return
	var center := attacker.cell + Vector2i(0, 1) if _is_support(ab) else TARGET_CELL
	if ab.get("wind") in [&"grasp", &"crest"]:
		center = TARGET_CELL - Vector2i(2, 0)   # Grasping Tide, Wave Crest work on an enemy next to your water, not in it
	if _flag(ab, "feeds"):
		center = attacker.cell + Vector2i(1, 0)   # Feed eats a tile of your fire within 2 of you
	if (ab as SkillDef).skill_id in [&"grasping_roots", &"creeping_vines"]:   # they reach a unit near the brambles, not in them
		for d: Vector2i in [Vector2i(0, 2), Vector2i(0, -3), Vector2i(2, 0), Vector2i(-3, 0)]:
			if battle.grid.has_tile(TARGET_CELL + d) and battle.grid.has_tile(TARGET_CELL + d + Vector2i(1, 1)):
				center = TARGET_CELL + d
				break
	if ground.ground == &"stone":
		center = _free_near(TARGET_CELL)
	elif ground.ground == &"raised" or ground.ground == &"quake":
		center = TARGET_CELL   # the target stands on it
	battle._start_channel(attacker, ground, center)
	_log("(First: %s, so %s has its ground.)" % [ground.display_name, ab.display_name])


## The picked item goes in Main 1 as a full stack, so a consumable can be used again. An item with an active is the attacker's;
## one without may be the target's, to see armor or a ward from the other side.
func _wear_gear() -> void:
	if gear == null:
		return
	var wearer := target if choice["wearer"] == "Target" and gear.ability == null else attacker
	var held := gear.instance()
	held.count = held.stack_limit()
	wearer.equipment.try_equip(held, Equipment.Slot.MAIN_1)


## Uses the ability on the real rules, with full AP. Its cooldown stands until Next turn ticks it away.
func use() -> void:
	if director == null or director.busy:
		return
	var ab := _action()
	attacker.cooldowns.clear()   # the bench is for watching a skill: no cooldown between uses
	var is_item := ab.item_effect != &""   # an item's active finds its own targets, and spends its AP and its stack itself
	if not is_item:
		_prep_tremor(ab)
		_prep_ground(ab)
		_prep_orbs(ab)
		_prep_pyro(ab)
		_prep_torrent(ab)
		_prep_tempest(ab)
		_prep_wind(ab)
		_prep_stacks(ab)
		_prep_smoke(ab)
		_prep_path(ab)
		_prep_thorn(ab)
	if ab.get("retaliates") == &"return_gust":
		_return_gust_bench(ab)
		return
	if ab.get("retaliates") == &"sprout":
		_sprout_bench(ab)
		return
	if is_item:
		_prep_item(ab)
	var cell := _aim_cell(ab)
	var victims: Array = [] if is_item else battle.victims_at(attacker, ab, cell)
	if not is_item and _needs_real_use(ab, victims):
		_real_use(ab, cell)
		return
	attacker.ap = attacker.max_ap
	if not is_item:
		attacker.spend(ab)
	_log("--- %s ---" % ab.display_name)
	use_button.disabled = true
	director.clear_rolls()
	if is_item:
		if not battle.use_ability(attacker, ab, cell):
			use_button.disabled = false   # the reason is in the log
			_show_log()
			return
	elif ab.get("cleanses") == true or ab.get("op") != null:
		battle.use_ability(attacker, ab, cell)
	else:
		battle._resolve(attacker, ab, victims, cell)
	if not director.busy:
		_on_finished()


## A tile, self, channel, move, guard, Bound or charged skill: the real Battle.use_ability, with full AP and Energy. A charge lands at once.
func _real_use(ab: Ability, cell: Vector2i) -> void:
	attacker.ap = attacker.max_ap
	attacker.battery.clear()
	for i in Tuning.BATTERY_SLOTS:
		attacker.add_energy()
	battle.current = attacker
	battle.state = Battle.State.WAIT_INPUT
	_log("--- %s ---" % ab.display_name)
	use_button.disabled = true
	director.clear_rolls()
	var d := cell - attacker.cell
	var dir := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
	if ab.get("duel") == &"throw":
		dir = ORB_THROW_LANDING - cell   # Orb Throw's second click: where the orb lands, beside the target
	elif int(ab.get("tentacle") if ab.get("tentacle") != null else 0) > 0 and cell != TARGET_CELL:
		var t := TARGET_CELL - cell   # Water Tentacle's direction: from its water tile toward the target
		dir = Vector2i(signi(t.x), 0) if absi(t.x) >= absi(t.y) else Vector2i(0, signi(t.y))
	var thunder_dir := _thunder_dir(ab)   # Rebound's exit, Picket Line's second ally: the second click
	if thunder_dir != Vector2i.ZERO:
		dir = thunder_dir
	if not battle.use_ability(attacker, ab, cell, false, null, dir if dir != Vector2i.ZERO else Vector2i(1, 0)):
		_log("Nothing happened: the reason is above.")
		use_button.disabled = false
		_show_log()
		return
	if battle.is_charging(attacker):
		battle._resolve_cast(battle.pending_cast_of(attacker))   # a charge lands at once here
	_draw_ground()
	var pulse_left := 0   # Flicker Lines, Wheel Nova: play on to the orb's next Pulse, which is what they change
	if ab.get("duel") in [&"flicker", &"wheel_nova"]:
		for o: Dictionary in battle.orbs_of(attacker):
			pulse_left = maxi(pulse_left, int(o["pulse"]))
	var held: bool = ab.get("frost_kind") in HELD_FROST
	if held or ab.get("frost_kind") in [&"heart", &"stream", &"tether"]:
		pulse_left = HELD_BENCH_TICKS if held else FROST_CHANNEL_TICKS   # a held skill grows a while, a channel hits on its ticks
	for _t in 60:   # a tick sequence, boulder, slab or slide plays out tick by tick, slowly enough to watch
		if pulse_left <= 0 and not battle.board_objects.any(func(o: Dictionary) -> bool: return o["kind"] in [&"seq", &"boulder", &"wallmove", &"seesaw", &"dive", &"slide", &"sand", &"cell", &"wire", &"orb", &"roll", &"burst", &"ring", &"picket", &"storm"]):   # storms play out too: Orbit's circling, Surf's ride
			break
		pulse_left -= 1
		if is_inside_tree() and OS.get_environment("COMBAT_PREVIEW_TEST") == "":
			await get_tree().create_timer(BENCH_TICK_TIME).timeout
		battle._tick_objects()
		if ab.get("board_object") == &"picket" and _t % 5 == 4 and battle.board_objects.any(func(o: Dictionary) -> bool: return o["kind"] == &"picket"):
			_log("(An enemy turn begins.)")   # its line strikes at the start of an enemy's turn: the bench gives one every 5 ticks,
			battle._objects_on_turn(target)   # after the cast has played, so each strike can be seen
		_draw_ground()
	if held:   # the bench lets it go, as 1 AP would in a fight
		for o: Dictionary in battle.board_objects.duplicate():
			if o["kind"] == &"held" and o["owner"] == attacker:
				battle._release_held(o)
		_draw_ground()
	if not director.busy:
		_on_finished()

func _on_finished() -> void:
	use_button.disabled = false
	attacker.cooldowns.clear()
	if gear != null and attacker.equipment.get_item(Equipment.Slot.MAIN_1) == null and target.equipment.get_item(Equipment.Slot.MAIN_1) == null:
		_wear_gear()   # a used-up consumable comes back
	if not target.is_alive():
		_log("%s falls. Press Reset, or set Target HP to Tough." % target.unit_name)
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
	_show_log()


# --- Readouts -------------------------------------------------------------------------------------------------------------

func _show_card() -> void:
	for c in card_holder.get_children():
		c.free()
	var tip: Dictionary = AbilityText.tooltip(attacker, skill) if skill != null else (ItemText.tooltip(gear, weapon.weapon_type if weapon != null else -1) if gear != null else ItemText.tooltip(weapon))
	card_holder.add_child(TooltipCard.build(tip))
	if skill == null:
		card_holder.add_child(_recipe_view(gear if gear != null else weapon))
	if attacker_panel != null:
		attacker_panel.show_card(AbilityText.tooltip(attacker, _action()))   # as in a fight, during the attack preview and the attack
		attacker_panel.unfold_card()


## The recipe under the card: the item and the parts it is built from, one step down. Each box shows what that item costs to build, and a part is a button for picking it.
func _recipe_view(item: Item) -> Control:
	var frame := PanelContainer.new()   # its own framed box, so it reads apart from the card above
	var box := VBoxContainer.new()
	frame.add_child(box)
	var head := _plain("Recipe")
	head.theme_type_variation = &"TitleLabel"
	box.add_child(head)
	if item.recipe.is_empty():
		box.add_child(_plain("No recipe: a base item, %dg." % item.price))
		return frame
	var ink := card_holder.get_theme_color(&"font_color", &"Label")
	var centered := CenterContainer.new()
	centered.add_child(_recipe_node(item, ink))
	box.add_child(centered)
	var total := _plain("Total %dg, with %dg to combine" % [item.total_price(), item.combine_gold])
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(total)
	return frame


## The list entry that holds this item, or -1 when the bench doesn't list it.
func _entry_of(it: Item) -> int:
	for i in entries.size():
		var held: Item = entries[i].get("item", entries[i].get("gear"))
		if held != null and Item.same_base(held, it):
			return i
	return -1


## One box of the recipe. depth 0 is the picked item, which also draws its parts; a part (depth 1) draws none, and picks itself when clicked.
func _recipe_node(item: Item, ink: Color, depth := 0) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	var node := PanelContainer.new()
	node.theme_type_variation = &"InnerPanel"   # a step in from the recipe's frame
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(node)
	if depth > 0:
		var at := _entry_of(item)
		if at >= 0:
			node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			node.tooltip_text = "Pick %s" % item.display_name
			node.gui_input.connect(func(ev: InputEvent) -> void:
				if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
					show_entry.call_deferred(at))   # later: the click's own box is rebuilt by the pick
	var text := VBoxContainer.new()
	node.add_child(text)
	if Icons.item_icon(item) != null:
		var pic := TextureRect.new()
		pic.texture = Icons.double(Icons.item_icon(item))
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.self_modulate = Color("2f2620") if Icons.is_glyph(pic.texture) else Color.WHITE
		pic.custom_minimum_size = Vector2(32.0, 32.0)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		text.add_child(pic)
	var name_label := _plain(item.display_name)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.add_child(name_label)
	var cost := _plain("%dg" % item.total_price())
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.add_child(cost)
	if depth > 0 or item.recipe.is_empty():
		return col
	var stem := ColorRect.new()   # from the item down to the bar over its parts
	stem.color = ink
	stem.custom_minimum_size = Vector2(2.0, 8.0)
	stem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(stem)
	var row := PartRow.new()
	row.ink = ink
	for part in item.recipe:
		if part == null:
			continue
		var cell := MarginContainer.new()
		cell.add_theme_constant_override("margin_top", 9)
		cell.add_child(_recipe_node(part, ink, 1))
		row.add_child(cell)
	col.add_child(row)
	return col


func _log(text: String) -> void:
	log_lines.append(text)
	while log_lines.size() > LOG_LINES:
		log_lines.pop_front()
	_show_log()


func _show_log() -> void:
	log_label.text = "\n".join(log_lines)
	_log_to_end()


## The newest line stays in view once the label has laid out.
func _log_to_end() -> void:
	await get_tree().process_frame
	if is_instance_valid(log_scroll):
		log_scroll.scroll_vertical = int(log_scroll.get_v_scroll_bar().max_value)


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
	left_box.add_child(_title("Weapons, skills, items"))
	var kinds := HBoxContainer.new()
	left_box.add_child(kinds)
	var kind_group := ButtonGroup.new()
	for pair: Array in [["weapon", "Weapons"], ["skill", "Skills"], ["gear", "Items"]]:
		var tb := Button.new()
		tb.text = String(pair[1])
		tb.toggle_mode = true
		tb.button_group = kind_group
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.button_pressed = pair[0] == tab_kind
		tb.pressed.connect(_set_tab.bind(String(pair[0])))
		kinds.add_child(tb)
		kind_buttons[pair[0]] = tb
	search = LineEdit.new()
	search.placeholder_text = "Search: sword, cinder, plate"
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
	var gap := Control.new()   # keeps the setup at the foot of the column, where it was
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(gap)
	var setup_panel := PanelContainer.new()
	right.add_child(setup_panel)
	var setup_box := VBoxContainer.new()
	setup_box.add_theme_constant_override("separation", 2)
	setup_panel.add_child(setup_box)
	var by_key := {}
	for g: Array in SETUP_GROUPS:
		var sec := _section(setup_box, String(g[0]), setup_sections.is_empty())   # the first one starts open
		sec["keys"] = []
		(sec["body"] as VBoxContainer).add_theme_constant_override("separation", 2)
		setup_sections.append(sec)
		for key in g[1]:
			by_key[key] = sec
	for row: Array in SETUP:
		var sec: Dictionary = by_key.get(row[0], setup_sections.back())
		(sec["keys"] as Array).append(row[0])
		_add_setup_row(sec["body"], row)
	_refresh_setup_notes()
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
	var card_scroll := ScrollContainer.new()   # the weapon or skill card, with its keyword card beside it
	card_scroll.custom_minimum_size = Vector2(580.0, BOTTOM_HEIGHT)
	card_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO   # a deep recipe can be wider than the card
	card_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	columns.add_child(card_scroll)
	card_holder = VBoxContainer.new()
	card_holder.add_theme_constant_override("separation", 8)
	card_scroll.add_child(card_holder)
	log_scroll = ScrollContainer.new()   # a long log scrolls instead of stretching the panel
	log_scroll.custom_minimum_size = Vector2(340.0, BOTTOM_HEIGHT)
	log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	log_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	columns.add_child(log_scroll)
	log_label = _plain("")
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_scroll.add_child(log_label)


func _add_setup_row(parent: Control, row: Array, resets_arena := true) -> void:
	var line := HBoxContainer.new()
	parent.add_child(line)
	var label := _plain(String(row[1]))
	label.custom_minimum_size.x = 190.0
	line.add_child(label)
	if row[0] in ["scene", "terrain"]:   # the row's own choices, then every scene: too many for buttons, a drop-down
		_add_scene_choice(line, row, resets_arena)
		return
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
				_refresh_setup_notes()
				_setup_arena())
		flow.add_child(b)


## A drop-down: the row's choices, then every scene (PreviewScenes.options), by region.
func _add_scene_choice(line: HBoxContainer, row: Array, resets_arena: bool) -> void:
	var labels: Array[String] = []
	labels.assign(row[2])
	for o: Dictionary in PreviewScenes.options():
		if not labels.has(o["label"]):
			labels.append(o["label"])
	choice[row[0]] = labels[0]
	var pick := OptionButton.new()
	pick.focus_mode = Control.FOCUS_NONE
	pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pick.fit_to_longest_item = false
	for text in labels:
		pick.add_item(text)
	pick.item_selected.connect(func(i: int) -> void:
		choice[row[0]] = labels[i]
		if resets_arena:
			_refresh_setup_notes()
			_setup_arena())
	line.add_child(pick)
	scene_picks[row[0]] = [pick, labels]


## Shows `label` as picked in the `key` drop-down (a debug switch set the scene before the panel was drawn).
func _show_scene_choice(key: String, label: String) -> void:
	if not scene_picks.has(key):
		return
	var at: int = (scene_picks[key][1] as Array).find(label)
	if at >= 0:
		(scene_picks[key][0] as OptionButton).select(at)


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
	# Top centre: the tabs show only outside a fight (bench, setup), where no turn order is up and the catalog panel owns
	# the top left. In a fight they hide, and the fight tools take the top left.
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
	free_button = Button.new()   # a plain Button: the game theme styles it, not a CheckButton
	free_button.toggle_mode = true
	free_button.button_pressed = true
	free_button.text = "Free mode: On"
	free_button.toggled.connect(func(on: bool) -> void: free_button.text = "Free mode: %s" % ("On" if on else "Off"))
	free_button.focus_mode = Control.FOCUS_NONE
	free_button.visible = false
	free_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	free_button.grow_horizontal = Control.GROW_DIRECTION_END
	free_button.offset_left = 8.0
	free_button.offset_top = 44.0
	bar_root.add_child(free_button)
	page_row = HBoxContainer.new()   # Sandbox only: page the kit through the hotbar
	page_row.visible = false
	page_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	page_row.grow_horizontal = Control.GROW_DIRECTION_END
	page_row.offset_left = 8.0
	page_row.offset_top = 80.0
	bar_root.add_child(page_row)
	_button(page_row, "< Prev", func() -> void: _sandbox_turn_page(-1))
	page_label = Label.new()
	page_row.add_child(page_label)
	_button(page_row, "Next >", func() -> void: _sandbox_turn_page(1))
	_build_sandbox_tools(bar_root)
	end_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)   # top left: the turn order owns the top centre now, the charging spells the top right
	end_button.grow_horizontal = Control.GROW_DIRECTION_END
	end_button.offset_left = 8.0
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
	var scene_pick := PreviewScenes.find(String(choice["terrain"]))
	var sc := PreviewScenes.load_scene(scene_pick, party_files.size()) if scene_pick["path"] != "" else {}
	if not sc.is_empty() and not sc["valid"]:
		fight_note.text = "That scene doesn't load: %s" % sc["why"]
		sc = {}
	var grid: Grid = sc["grid"] if not sc.is_empty() else _fight_grid()
	var map_size: Vector2i = sc["size"] if not sc.is_empty() else FIGHT_MAP
	if RunState.bag == null:
		RunState.bag = Inventory.new()
	view = BattleScene.instantiate()
	view.external = true
	view.grant_class_skills = false
	add_child(view)
	view.prepare_external()
	var fight_stage: Stage3D = view.stage
	fight_stage.build_map(grid, map_size)
	if sc.is_empty():
		var paint := GroundPaint.new()
		paint.name = "GroundPaint"
		fight_stage.add_child(paint)
		paint.paint(fight_stage, grid, &"RIVER_VALLEY", [], 1, "noon", FIGHT_MAP)
	else:
		PreviewScenes.dress(fight_stage, sc, grid, Vector2i.ZERO, map_size)
		view.prop_records = sc["map"].grid_props   # what blocks, burns and can be hit, as in a real fight
	var spots := _fight_spots(grid, map_size, sc, party_files.size(), enemy_files.size())
	var fighters: Array[Unit] = []
	var level := int(choice["level"])
	for i in party_files.size():
		var member := PartyUnit.build(_party_member(party_files[i], level, rng), spots["party"][i])
		member.skill_slots += 1   # the test party always has an instant to react with, beside its rolled skills
		member.grant_role_instant()
		fighters.append(member)
	for i in enemy_files.size():
		var e := Unit.new(load("res://data/units/%s.tres" % enemy_files[i]), Unit.Side.ENEMY, spots["enemies"][i])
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


## Where each side starts: a scene's own start tiles first (party, enemies), then the nearest free tiles to them; the flat
## field's two columns as before.
func _fight_spots(grid: Grid, size: Vector2i, sc: Dictionary, party: int, enemies: int) -> Dictionary:
	if sc.is_empty():
		var p: Array[Vector2i] = []
		var e: Array[Vector2i] = []
		for i in party:
			p.append(Vector2i(2, 2 + i))
		for i in enemies:
			e.append(Vector2i(12 - i / FIGHT_MAP.y, 1 + i % (FIGHT_MAP.y - 2)))
		return {"party": p, "enemies": e}
	var taken := {}
	var pick := func(wanted: Array, count: int, fallback: Vector2i) -> Array[Vector2i]:
		var out: Array[Vector2i] = []
		var pool: Array[Vector2i] = []
		for c: Vector2i in wanted:
			if grid.is_walkable(c) and not taken.has(c) and not pool.has(c):
				pool.append(c)
		var near: Vector2i = pool[0] if not pool.is_empty() else fallback
		var rest: Array[Vector2i] = []
		for y in size.y:
			for x in size.x:
				var c := Vector2i(x, y)
				if grid.is_walkable(c) and not pool.has(c):
					rest.append(c)
		rest.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Grid.distance(a, near) < Grid.distance(b, near))
		pool.append_array(rest)
		for c: Vector2i in pool:
			if out.size() >= count:
				break
			if not taken.has(c):
				taken[c] = true
				out.append(c)
		return out
	return {"party": pick.call(sc["players"], party, Vector2i(1, size.y / 2)),
		"enemies": pick.call(sc["enemies"], enemies, Vector2i(size.x - 2, size.y / 2))}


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


## Item effects to try here: a draught stack, an active, an aura and an on-hit from the catalog, in the first free slots.
func _sample_items() -> Array[Item]:
	var samples: Array[Item] = []
	for f: String in ["healing_draught", "healing_draught", "spined_mail", "menders_censer", "breaker_charm"]:
		samples.append((load("res://data/items/%s.tres" % f) as Item).instance())
	return samples


func _on_fight_ended(won: bool) -> void:
	fight_note.text = "Last fight: %s." % ("won" if won else "lost")
	end_fight()


## The Sandbox: the whole archetype of `picked` on one caster, with the last weapon, against one dummy that never acts.
## The tools add more units and set HP, Armor, stacks and statuses on any of them, yours too.
func start_sandbox(picked: Ability = null) -> void:
	if picked == null:
		picked = skill
	if view != null or (director != null and director.busy) or picked == null:
		return
	_clear_arena()
	bench_root.visible = false
	fight_setup.visible = false
	tabs.visible = false
	end_button.visible = true
	free_button.visible = true
	tool_panel.visible = true
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var grid := _fight_grid()
	var map_size := FIGHT_MAP
	sandbox_at = Vector2i.ZERO
	var scene_pick := PreviewScenes.find(String(choice.get("scene", PreviewScenes.FLAT)))
	var sc := PreviewScenes.load_scene(scene_pick, 2) if scene_pick["path"] != "" else {}
	if not sc.is_empty():
		var must: Array[Vector2i] = [SANDBOX_CASTER, SANDBOX_ALLY, SANDBOX_LEAP_ENEMY, SANDBOX_LEAP_ALLY]
		must.append_array(SANDBOX_ENEMIES)
		var o := PreviewScenes.window(sc["grid"], sc["size"], FIGHT_MAP, must) if sc["valid"] else Vector2i(-1, -1)
		if o.x < 0:
			_log("Scene: %s has no open stretch for the Sandbox, so the flat field." % scene_pick["label"] if sc["valid"] else "Scene: %s" % sc["why"])
			sc = {}
		else:
			grid = sc["grid"]
			map_size = sc["size"]
			sandbox_at = o
	if RunState.bag == null:
		RunState.bag = Inventory.new()
	view = BattleScene.instantiate()
	view.external = true
	view.grant_class_skills = false
	add_child(view)
	view.prepare_external()
	var fight_stage: Stage3D = view.stage
	fight_stage.build_map(grid, map_size)
	if sc.is_empty():
		var paint := GroundPaint.new()
		paint.name = "GroundPaint"
		fight_stage.add_child(paint)
		paint.paint(fight_stage, grid, &"RIVER_VALLEY", [], 1, "noon", FIGHT_MAP)
	else:
		PreviewScenes.dress(fight_stage, sc, grid, Vector2i.ZERO, map_size)
		view.prop_records = sc["map"].grid_props   # what blocks, burns and can be hit, as in a real fight
	var caster := _unit(ATTACKER_BY_STAT.get(picked.stat, "fighter"), Unit.Side.PLAYER, SANDBOX_CASTER + sandbox_at, grid)
	caster.equipment.limit_label = ""
	caster.equipment.unequip(Equipment.Slot.PRIMARY)
	caster.equipment.unequip(Equipment.Slot.SECONDARY)
	caster.equipment.try_equip(weapon, Equipment.Slot.PRIMARY)
	caster.facing = Vector2i(1, 0)
	_sandbox_learn(caster, picked)
	var dummy := _sandbox_dummy(Unit.Side.ENEMY, _sandbox_enemy_cell(picked) + sandbox_at, grid)
	var need := int(picked.get("needs_stacks")) if picked.get("needs_stacks") != null else 0
	if need > 0:   # Chain Drag, Challenge: the stacks they spend are on the dummy already
		if Battle.uses_shred(picked):
			dummy.armor_shred_stacks = maxi(dummy.armor_shred_stacks, need)
		else:
			dummy.fracture_stacks = maxi(dummy.fracture_stacks, need)
	var fighters: Array[Unit] = [caster, dummy]
	if picked.get("leaps") == true and picked.get("heals") == true:   # Guardian Leap: an ally far enough to leap to
		fighters.append(_sandbox_dummy(Unit.Side.PLAYER, SANDBOX_LEAP_ALLY + sandbox_at, grid))
	for u in fighters:
		fight_stage.add_unit(u)
	view.external_ended.connect(_on_fight_ended, CONNECT_ONE_SHOT)
	view.begin_external(grid, fighters, rng)
	var b = view.battle
	b.idle_units = fighters.filter(func(u: Unit) -> bool: return u != caster)
	b.turn_started.connect(func(u: Unit) -> void:
		if u == caster and free_button.button_pressed:
			_sandbox_refill(caster, b.idle_units))
	b.ability_used.connect(func(u: Unit, _a: Ability, _c: Vector2i) -> void:   # free mode: ready again after every skill
		if u == caster and free_button.button_pressed:
			_sandbox_refill.call_deferred(caster, []))
	if b.current == caster and free_button.button_pressed:
		_sandbox_refill(caster, b.idle_units)

## Where the Sandbox's first enemy dummy stands for `picked` (before sandbox_at): far off for a leaping strike, so the leap
## shows; beside you for a skill that works round you (Challenge); else two tiles off.
func _sandbox_enemy_cell(picked: Ability) -> Vector2i:
	if picked.get("leaps") == true and picked.get("heals") != true:
		return SANDBOX_LEAP_ENEMY
	if picked.get("around_self") == true:
		return SANDBOX_CASTER + Vector2i(1, 0)
	return SANDBOX_ENEMIES[0]

## A training dummy: high HP, never walks or acts (Battle.idle_units), turns pass at once.
func _sandbox_dummy(side: int, cell: Vector2i, grid: Grid) -> Unit:
	var d := _unit("orc" if side == Unit.Side.ENEMY else "fighter", side, cell, grid)
	d.unit_name = "Dummy" if side == Unit.Side.ENEMY else "Ally dummy"
	d.facing = Vector2i(-1, 0) if side == Unit.Side.ENEMY else Vector2i(1, 0)
	d._uncapped_hp = SANDBOX_HP
	d.max_hp = SANDBOX_HP
	d.hp = SANDBOX_HP
	return d

## The caster knows every skill of the picked skill's archetype (its Ground skills, Bound skills and payoffs together),
## whatever its class and ranks. A personal skill brings only itself.
func _sandbox_learn(caster: Unit, picked: Ability) -> void:
	var kit: Array = [picked]
	if picked is SkillDef:   # the whole archetype's kit, after the picked skill (a recruit's own, like Pebble Toss, brings it too)
		for s: SkillDef in SkillCatalog.all():
			if s.archetype == (picked as SkillDef).archetype and s.personal_to == "" and not kit.has(s):
				kit.append(s)
	caster._innate_abilities.clear()   # only the picked skill's archetype (and the weapon's attack)
	for a: Ability in kit:
		if not caster._innate_abilities.has(a):
			caster._innate_abilities.append(a)
	sandbox_kit = kit
	sandbox_caster = caster
	sandbox_page = 0
	_sandbox_show_page()

## The page of the kit the hotbar shows: those skills are the memorized ones, the rest wait their page.
func _sandbox_show_page() -> void:
	if sandbox_caster == null:
		return
	var pages := maxi(ceili(sandbox_kit.size() / float(SANDBOX_PAGE)), 1)
	sandbox_page = posmod(sandbox_page, pages)
	var from := sandbox_page * SANDBOX_PAGE
	var shown := sandbox_kit.slice(from, from + SANDBOX_PAGE)
	sandbox_caster._memorized.clear()
	for a: Ability in shown:
		sandbox_caster._memorized.append(a)
	sandbox_caster._rebuild_abilities()
	page_label.text = "  Skills %d-%d of %d  " % [from + 1, from + shown.size(), sandbox_kit.size()]
	page_row.visible = pages > 1
	if view != null and view.battle != null:
		view.battle.resources_changed.emit()   # the hotbar redraws with this page

func _sandbox_turn_page(by: int) -> void:
	if view == null or view.battle == null or view.battle.current != sandbox_caster or view.battle.state != Battle.State.WAIT_INPUT:
		return   # only on the caster's turn, with nothing being aimed
	sandbox_page += by
	_sandbox_show_page()

## Free mode, at the caster's turn: full AP and Energy, no cooldowns, and every dummy back to full HP.
func _sandbox_refill(caster: Unit, dummies: Array) -> void:
	caster.ap = caster.max_ap
	caster.battery.clear()
	for i in Tuning.BATTERY_SLOTS:
		caster.add_energy()
	caster.cooldowns.clear()
	for d: Unit in dummies:
		if d.is_alive():
			d.hp = d.max_hp if d.side == Unit.Side.ENEMY else maxi(d.hp, 1)
	if view != null:
		view.battle.resources_changed.emit()

## The Sandbox's tool panel, on the left: it works on the unit under the last map tile the mouse was on.
func _build_sandbox_tools(root: Control) -> void:
	tool_panel = PanelContainer.new()
	tool_panel.visible = false
	tool_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	tool_panel.offset_left = 8.0
	root.add_child(tool_panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 250.0
	tool_panel.add_child(box)
	box.add_child(_title("Sandbox tools"))
	box.add_child(_plain("Hover a tile, then click here."))
	tool_target = _plain("")
	box.add_child(tool_target)
	var units := HFlowContainer.new()
	box.add_child(units)
	_button(units, "Add enemy", func() -> void: _sandbox_add(Unit.Side.ENEMY))
	_button(units, "Add ally", func() -> void: _sandbox_add(Unit.Side.PLAYER))
	_button(units, "Remove", _sandbox_remove)
	var time := HBoxContainer.new()   # ticks pass only between turns; these let time pass now, to watch a sequence land
	box.add_child(time)
	_button(time, "Pass 1 tick", func() -> void: _sandbox_ticks(1))
	_button(time, "Pass 5 ticks", func() -> void: _sandbox_ticks(5))
	for row: Array in [["HP", [["-10", "hp", -10], ["+10", "hp", 10], ["1", "hp_set", 1], ["Full", "hp_full", 0]]],
			["Armor", [["-5", "armor", -5], ["+5", "armor", 5], ["0", "armor_set", 0], ["10", "armor_set", GUARD_POINTS]]],
			["Barrier", [["-5", "barrier", -5], ["+5", "barrier", 5], ["0", "barrier_set", 0], ["10", "barrier_set", GUARD_POINTS]]],
			["Shred", [["-1", "shred", -1], ["+1", "shred", 1], ["0", "shred_set", 0], ["5", "shred_set", 5]]],
			["Fracture", [["-1", "fracture", -1], ["+1", "fracture", 1], ["0", "fracture_set", 0], ["5", "fracture_set", 5]]]]:
		var line := HBoxContainer.new()
		box.add_child(line)
		var name := _plain(String(row[0]))
		name.custom_minimum_size.x = 70.0
		line.add_child(name)
		for b: Array in row[1]:
			var what := String(b[1])
			var n := int(b[2])
			_button(line, String(b[0]), func() -> void: _sandbox_edit(what, n))
	box.add_child(_plain("Status"))
	status_pick = OptionButton.new()
	status_pick.focus_mode = Control.FOCUS_NONE
	var ids: Array = Tuning.STATUS_NAMES.keys()
	ids.sort_custom(func(x: StringName, y: StringName) -> bool: return String(Tuning.STATUS_NAMES[x]) < String(Tuning.STATUS_NAMES[y]))
	for id: StringName in ids:
		status_pick.add_item(String(Tuning.STATUS_NAMES[id]))
		status_pick.set_item_metadata(status_pick.item_count - 1, id)
	box.add_child(status_pick)
	var st := HBoxContainer.new()
	box.add_child(st)
	_button(st, "Add (2 turns)", func() -> void: _sandbox_edit("status", 2))
	_button(st, "Clear all", func() -> void: _sandbox_edit("clear", 0))

func _process(_delta: float) -> void:
	if view == null or tool_panel == null or not tool_panel.visible:
		return
	var u := _sandbox_target()
	var c: Vector2i = view.hover_cell
	if u == null:
		tool_target.text = "Tile %d,%d: empty" % [c.x, c.y] if view.battle != null and view.battle.grid.has_tile(c) else "Hover a map tile"
		return
	var marks: Array = u.statuses.keys().map(func(id: StringName) -> String: return Tuning.status_name(id))
	tool_target.text = "%s\nHP %d/%d  Armor %d  Barrier %d\nShred %d  Fracture %d\n%s" % [u.unit_name, u.hp, u.max_hp,
			u.resist_points(true), u.resist_points(false), u.armor_shred_stacks, u.fracture_stacks,
			", ".join(marks) if not marks.is_empty() else "No statuses"]

## The unit on the last map tile hovered, or null.
func _sandbox_target() -> Unit:
	if view == null or view.battle == null:
		return null
	return view.battle.unit_at(view.hover_cell)

func _sandbox_add(side: int) -> void:
	if view == null or view.battle == null:
		return
	var b = view.battle
	var c: Vector2i = view.hover_cell
	if not b._free_tile(c):
		_log("Hover a free tile first.")
		return
	var d := _sandbox_dummy(side, c, b.grid)
	d.height = b.grid.height_at(c)
	b.units.append(d)
	b.idle_units.append(d)
	d.ct = 0
	view.stage.add_unit(d)
	d.set_fight(b)
	b.resources_changed.emit()

func _sandbox_ticks(n: int) -> void:
	if view == null or view.battle == null or view.battle.presenting:
		return
	for _i in n:
		view.battle.pass_ticks(1)
		view._update_highlights()
		if n > 1:
			await get_tree().create_timer(BENCH_TICK_TIME).timeout

func _sandbox_remove() -> void:
	var u := _sandbox_target()
	if u == null or u == sandbox_caster:
		return
	var b = view.battle
	b.units.erase(u)
	b.idle_units.erase(u)
	view.stage.remove_unit(u)
	b.resources_changed.emit()

## A tool button: HP, Armor, Barrier, stacks, statuses on the hovered unit (any side, yours too).
func _sandbox_edit(what: String, n: int) -> void:
	var u := _sandbox_target()
	if u == null:
		return
	match what:
		"hp":
			u.hp = clampi(u.hp + n, 1, u.max_hp)
		"hp_set":
			u.hp = clampi(n, 1, u.max_hp)
		"hp_full":
			u.hp = u.max_hp
		"armor":   # points; below 0 it takes more
			u.physical_armor += n
		"armor_set":
			u.physical_armor = n
		"barrier":
			u.magic_barrier += n
		"barrier_set":
			u.magic_barrier = n
		"shred":
			u.armor_shred_stacks = clampi(u.armor_shred_stacks + n, 0, Tuning.MAX_STACKS)
		"shred_set":
			u.armor_shred_stacks = n
		"fracture":
			u.fracture_stacks = clampi(u.fracture_stacks + n, 0, Tuning.MAX_STACKS)
		"fracture_set":
			u.fracture_stacks = n
		"status":
			var id: StringName = status_pick.get_item_metadata(status_pick.selected)
			u.statuses[id] = n   # set directly: a tool, not a skill, so no tier or immunity rule stops it
		"clear":
			u.statuses.clear()
	view.stage.update_hp(u)
	view.battle.resources_changed.emit()

func end_fight() -> void:
	if view == null:
		return
	tool_panel.visible = false
	free_button.visible = false
	page_row.visible = false
	sandbox_caster = null
	if view.external_ended.is_connected(_on_fight_ended):
		view.external_ended.disconnect(_on_fight_ended)
	view.free.call_deferred()
	view = null
	Engine.time_scale = 1.0
	end_button.visible = false
	tabs.visible = true
	fight_setup.visible = true


# --- Debug ----------------------------------------------------------------------------------------------------------------

## COMBAT_PREVIEW_SCENE=<scene label> (as the Scene drop-down names it) sets both modes' scene before any of the above runs.
## COMBAT_PREVIEW_TABS=1: clicks the tabs as a player does (Full fight, then One skill, through the viewport) and prints
## what shows; COMBAT_PREVIEW_TABS_FIGHT=1 plays a short fight and ends it first. A value ending in .png saves the bench.
func _tabs_check() -> void:
	for _i in 10:   # the window and the GUI settle before the first click
		await get_tree().process_frame
	var buttons: Array = tabs.get_children()
	_click_at((buttons[1] as Control).get_global_rect().get_center())
	for _i in 3:
		await get_tree().process_frame
	print("tabs: Full fight shows the setup: %s" % [fight_setup.visible and not bench_root.visible])
	if OS.get_environment("COMBAT_PREVIEW_TABS_FIGHT") != "":
		start_fight()
		for _i in 60:
			await get_tree().process_frame
		end_fight()
		for _i in 5:
			await get_tree().process_frame
	_click_at((buttons[0] as Control).get_global_rect().get_center())
	for _i in 3:
		await get_tree().process_frame
	print("tabs: One skill shows the bench: %s" % [bench_root.visible and not fight_setup.visible and stage != null])
	var shot := OS.get_environment("COMBAT_PREVIEW_TABS")
	if shot.ends_with(".png"):
		for _i in 10:
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(shot)
	get_tree().quit()

func _sandbox_check() -> void:
	await get_tree().process_frame
	start_sandbox()
	var b = view.battle
	b.log_message.connect(func(m: String) -> void: print("sandbox log: ", m))
	var waited := 0
	while waited < 600 and (b.current == null or b.current.unit_name.begins_with("Dummy") or b.current.unit_name == "Ally dummy"):
		await get_tree().process_frame
		waited += 1
	var caster: Unit = b.current
	var turns: Array = []
	b.turn_started.connect(func(u: Unit) -> void: turns.append(u.unit_name))
	print("sandbox: turn of %s, skills %s, AP %s, energy %d" % [caster.unit_name, caster.abilities.map(func(a: Ability) -> String: return a.display_name), caster.ap, caster.energy_held()])
	if page_row.visible:   # the kit pages through the hotbar
		_sandbox_turn_page(1)
		print("sandbox: %s, page 2: %s" % [page_label.text.strip_edges(), caster.abilities.map(func(a: Ability) -> String: return a.display_name)])
		_sandbox_turn_page(-1)
	var ab: Ability = caster.abilities.filter(func(a: Ability) -> bool: return a == skill)[0] if caster.abilities.has(skill) else null
	var ground := caster.abilities.filter(func(a: Ability) -> bool: return a != skill and a.get("channel_ticks") != null and int(a.get("channel_ticks")) > 0)
	if not ground.is_empty():
		print("sandbox: lays ground first: ", b.use_ability(caster, ground[0], SANDBOX_ENEMIES[0] + sandbox_at - Vector2i(1, 0)))
		print("sandbox: right after the cast: presenting %s, field tiles %d, stage surfaces shown %d" % [b.presenting, b.field.tiles.size(),
				view.stage._surface_pool.filter(func(q: MeshInstance3D) -> bool: return q.visible).size()])
		caster.ap = caster.max_ap
		caster.cooldowns.clear()
		while caster.battery.size() < Tuning.BATTERY_SLOTS:
			caster.add_energy()
	var aim: Vector2i = _sandbox_enemy_cell(skill) + sandbox_at
	if ab != null and ab.get("heals") == true:
		aim = (SANDBOX_LEAP_ALLY if ab.get("leaps") == true else SANDBOX_ALLY) + sandbox_at
	elif ab != null and ab.get("around_self") == true:
		aim = caster.cell   # Challenge works round you
	elif ab != null and ab.get("aims_tile") == true and not Rules.legal_aim(caster, ab, caster.cell, aim):
		for c: Vector2i in b.grid.heights.keys():   # a tile skill that can't take the dummy's tile: the nearest tile it can
			if Rules.legal_aim(caster, ab, caster.cell, c) and (not Rules.legal_aim(caster, ab, caster.cell, aim) or Grid.distance(c, caster.cell) < Grid.distance(aim, caster.cell)):
				aim = c
	print("sandbox: use %s on %s -> %s" % [skill.display_name, aim, b.use_ability(caster, ab, aim) if ab != null else "not known"])
	for i in 900:
		if not b.presenting and not b.input_locked() and b.state == b.State.WAIT_INPUT:
			break
		await get_tree().process_frame
	print("sandbox: orbs shown %s, held %d/%d, board %s" % [view.director._duel_orbs.keys(), view.director._spawn_hold, view.director._orb_hold, b.tremor_props().map(func(p: Dictionary) -> String: return "%s@%s" % [p["kind"], p["cell"]])])
	for n: Node in view.director._fx_root.get_children():   # what the effects left standing once the skill has played
		if n is Node3D and (n as Node3D).visible and (n as Node3D).global_position.y > -1.0:
			var body: Node = n.get_child(0) if n.get_child_count() > 0 else n
			var mat: Variant = body.get("material_override")
			print("sandbox: effect left: %s at %s, colour %s" % [n.get_class(), (n as Node3D).global_position, mat.albedo_color if mat != null else "none"])
	var picture := OS.get_environment("COMBAT_PREVIEW_SANDBOX")
	if picture.ends_with(".png"):   # COMBAT_PREVIEW_SANDBOX=<path>.png: a picture of the board once the skill has played
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(picture)
		print("sandbox: picture %s" % picture)
	for round in 4:   # end the caster's turn a few times: the dummies' turns pass between
		b.end_turn()
		for i in 300:
			await get_tree().process_frame
			if b.current == caster and not b.presenting and b.state == b.State.WAIT_INPUT:
				break
	print("sandbox: turns since: %s; now %s, caster AP %s" % [turns, b.current.unit_name if b.current != null else "nobody", caster.ap])
	get_tree().quit()

func _shot(path: String) -> void:
	await get_tree().create_timer(0.5).timeout
	choice["hp"] = "Tough"
	choice["stacks"] = "5"
	_setup_arena()
	use()
	var frames := int(OS.get_environment("COMBAT_PREVIEW_FRAMES"))   # COMBAT_PREVIEW_FRAMES=<n>: a strip of n frames, 0.1 s apart, to judge timing
	for f in frames:
		await get_tree().create_timer(0.1).timeout
		var img := get_viewport().get_texture().get_image()
		if img != null:
			img.save_png("%s_f%02d.png" % [path.get_basename(), f])
	await get_tree().create_timer(0.45).timeout
	var rolling := get_viewport().get_texture().get_image()
	if rolling != null:   # headless: no picture, only the log below
		rolling.save_png(path.get_basename() + "_rolling.png")
	while director.busy or use_button.disabled:   # a tick sequence plays on after the cast
		await get_tree().process_frame
	for line: String in log_lines:
		print("combat preview: log: %s" % line)
	await get_tree().create_timer(0.7).timeout   # what stays on the board (a storm, an orb) has a moment to show
	var done := get_viewport().get_texture().get_image()
	if done != null:
		done.save_png(path)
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
	if OS.get_environment("COMBAT_PREVIEW_LOG") != "":   # debug: the battle log opened, to see it fill turn by turn
		await get_tree().create_timer(0.5).timeout
		if view != null:
			view.hud._bar.toggle_log()
	var n := 0
	var with_profile := 0
	var without := 0
	var last := {}   # one picture an action
	var log_shot := false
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
		if view != null and OS.get_environment("COMBAT_PREVIEW_LOG") != "" and not log_shot and left < 90.0 and not view.hud.decision_panel().is_open() and view.hud._bar.modulate.a > 0.95:
			log_shot = true   # debug: one picture of the opened log between attacks
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_log.png" % path)
		if view != null and n < FIGHT_SHOTS and not view.director._rolls.is_empty() and not view.director._rolling and view.director._rolls[0]["face"] != last:
			last = view.director._rolls[0]["face"]
			n += 1
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_%d.png" % [path, n])
	print("combat preview: fight ran %.0f s, %d turns, %d pictures, %s, rolls with a profile %d, MISSING %d" % [120.0 - left, fight_turns, n, fight_note.text if view == null else "still going", with_profile, without])
	get_tree().quit()


## COMBAT_PREVIEW_SOAK=1: plays the player's side through REAL input events (keys and mouse clicks on the board, as a
## player would) against the AI, and prints the whole state whenever a turn stops moving for STUCK_S seconds. A bug hunt:
## owner 2026-11-19, "skills get stuck, I cannot select or target a unit".
const STUCK_S := 6.0

func _soak() -> void:
	print("soak: start")
	await get_tree().create_timer(0.5).timeout
	show_fight_setup()
	choice["pilot"] = "You"
	choice["level"] = "4"
	start_fight()
	var left := 240.0
	var last_sig := ""
	var still := 0.0
	var stucks := 0
	var actions := 0
	while left > 0.0 and view != null and view.battle != null and view.battle.state != Battle.State.ENDED:
		await get_tree().create_timer(0.25).timeout
		left -= 0.25
		var b = view.battle
		var h = view.hud
		if int(left * 4.0) % 10 == 0:
			_soak_dump("t=%.1f actions %d" % [240.0 - left, actions])
		var sig := "%s|%d|%s|%.1f|%s" % [h.state_name(), b.state, b.current.unit_name if b.current != null else "-", b.current.ap if b.current != null else 0.0, b.current.cell if b.current != null else Vector2i.ZERO]
		if sig == last_sig:
			still += 0.25
		else:
			still = 0.0
			last_sig = sig
		var mine: bool = b.current != null and b.current.side == 0
		if mine and still >= STUCK_S:
			stucks += 1
			_soak_dump("STUCK %d" % stucks)
			still = -30.0   # one dump per stall
			if stucks >= 3:
				break
		if h._reaction_answer.is_valid() and still >= 1.0:   # a reaction question, on any turn: answer it as a player would (Enter)
			var dp = h.decision_panel()
			print("soak reaction: panel open %s, own keys %s, buttons %s, confirm '%s', heading '%s'" % [dp.is_open(), dp._own_keys, dp._confirm.get_parent().visible, dp._confirm.text, dp._heading.text])
			_key(KEY_ENTER)
			continue
		if not mine:
			if h._log.is_holding() and still >= 3.0:   # an enemy attack's last line waits for a press, as a player gives it
				_soak_dump("enemy hold")
				_key(KEY_ENTER)
			continue
		# The player's moves, in input events only.
		if h.decision_panel().is_open() and h.decision_panel()._own_keys:
			_key(KEY_ENTER)
		elif h._log.is_busy():
			_click_at(Vector2(960, 300))
		elif h.state_name() == "ROOT_MENU" and view._player_turn() and b.state == Battle.State.WAIT_INPUT:
			var foe = _soak_foe(b)
			var weapon = b.current.weapon_for(null).ability
			if foe != null and b.current.can_use(weapon) and Rules.legal_aim(b.current, weapon, b.current.cell, foe.cell) and actions % 4 != 3:
				_key(KEY_1)
			else:
				h._bar._end_btn.pressed.emit()   # END TURN, then Enter on its question
				await get_tree().create_timer(0.2).timeout
				_key(KEY_ENTER)
			actions += 1
		elif h.state_name() == "TARGET_SELECT" and view._player_turn():
			var foe = _soak_foe(b)
			if foe == null or b.targeting_ability == null or not Rules.legal_aim(b.current, b.targeting_ability, b.current.cell, foe.cell):
				_key(KEY_ESCAPE)   # nothing in reach: back out (then the menu ends the turn)
			else:
				var at: Vector2 = view.stage.camera.unproject_position(view.stage.cell_top(foe.cell))
				_click_at(at)
		elif h.state_name() == "CONFIRM":
			_key(KEY_ENTER)
	_soak_dump("END (stucks %d, actions %d, %.0f s)" % [stucks, actions, 240.0 - left])
	get_tree().quit()

func _soak_foe(b):
	var best = null
	for u in b.units:
		if u.is_alive() and u.side != b.current.side:
			if best == null or u.cell.distance_to(b.current.cell) < best.cell.distance_to(b.current.cell):
				best = u
	return best

func _key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		get_viewport().push_input(e)

## A click as the window would deliver it (into the viewport: GUI first, then the board's _unhandled_input), the mouse
## moved there first so the board's own cell lookup sees it. No warp of the real pointer.
func _click_at(pos: Vector2) -> void:
	get_viewport().warp_mouse(pos)   # push_input does not move the viewport's mouse position, which the board's cell lookup reads
	var m := InputEventMouseMotion.new()
	m.position = pos
	m.global_position = pos
	get_viewport().push_input(m)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = pos
		e.global_position = pos
		get_viewport().push_input(e)

func _soak_dump(tag: String) -> void:
	var b = view.battle if view != null else null
	var h = view.hud if view != null else null
	if b == null or h == null:
		print("soak %s: no fight" % tag)
		return
	print("soak %s: hud %s face %s | battle state %d targeting %s presenting %s locked %s windows %s reacting %s | busy %s player_turn %s | log busy %s attack_active %s | decision open %s result %s reaction %s prompt %s | bar mode %d alpha %.2f | target panel %s | current %s ap %.1f" % [
		tag, h.state_name(), h._face_state(), b.state, b.targeting_ability.display_name if b.targeting_ability != null else "-", b.presenting,
		b.input_locked(), b.windows_active, b.reacting.unit_name if b.reacting != null else "-", view._busy(), view._player_turn(),
		h._log.is_busy(), h._attack_active, h.decision_panel().is_open(), h._result_mode, h._reaction_answer.is_valid(),
		view.reaction_prompt.visible, h._bar.mode, h._bar.modulate.a, h._target_panel.is_open(),
		b.current.unit_name if b.current != null else "-", b.current.ap if b.current != null else 0.0])


## COMBAT_PREVIEW_CONFIRM=<path>: a fight you play; on your first turn, picks the nearest foe with your weapon as the board
## does (BattleView._open_confirm), so the decision panel is up; saves the picture, then quits.
func _confirm_shot(path: String) -> void:
	await get_tree().create_timer(0.5).timeout
	show_fight_setup()
	choice["pilot"] = "You"
	choice["level"] = "4"
	start_fight()
	var left := 60.0
	while left > 0.0 and (view == null or view.battle == null or view.battle.current == null or view.battle.current.side != 0
			or view.battle.state != Battle.State.WAIT_INPUT or view.director.busy or view.hud.state_name() != "ROOT_MENU"):
		await get_tree().process_frame
		left -= get_process_delta_time()
	if left <= 0.0:
		print("combat preview: no player turn came up")
		get_tree().quit(1)
		return
	if OS.get_environment("CONFIRM_OPEN_STATS") != "":   # debug: the stats panel with something on the unit, a status picked
		var me = view.battle.current
		me.armor_shred_stacks = 2
		me.statuses[&"burning"] = 2
		view._open_equipment(me)
		await get_tree().create_timer(0.6).timeout
		view.member_panels.call(me, &"stats", view.battle, me)
		await get_tree().create_timer(0.8).timeout
		var host_page = view.get_children().filter(func(n) -> bool: return n.has_method("open_in_fight"))[0]._page
		if host_page != null and host_page.has_method("status_cells") and not host_page.status_cells().is_empty():
			host_page.status_cells()[1].picked.emit(0)
		await get_tree().create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path)
		get_tree().quit()
		return
	if OS.get_environment("CONFIRM_OPEN_BAG") != "":   # debug: the unit's own panel in a standalone fight (spatial, not the old window)
		view._open_equipment(view.battle.current)
		await get_tree().create_timer(0.9).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path)
		print("combat preview: bag shot, old window %s" % view.equipment_window.visible)
		get_tree().quit()
		return
	if OS.get_environment("CONFIRM_QUIT_EARLY") != "":   # debug: quit on the turn, before any target is picked
		print("combat preview: quitting at the player's turn")
		get_tree().quit()
		return
	var cur = view.battle.current
	var a = cur.weapon_for(null).ability
	var foe = null
	for u in view.battle.units:
		if u.is_alive() and u.side != cur.side and (foe == null or u.cell.distance_to(cur.cell) < foe.cell.distance_to(cur.cell)):
			foe = u
	view.hud._on_action_picked(cur.abilities.find(a))
	await get_tree().process_frame
	var rows: Array[Dictionary] = [AttackForecast.build(cur, foe, a, Rules.Mode.NORMAL, view.battle.units)]
	view._open_confirm(cur, a, foe.cell, rows, 1)
	await get_tree().create_timer(0.8).timeout
	var chips: Array = view.hud.decision_panel()._chips.get_children()
	print("combat preview: decision chips %s, foot %s" % [chips.size(), str(rows[0].get("explain", []))])
	if not chips.is_empty():
		chips[0].mouse_entered.emit()   # the face-off: a hovered chip lights its source
	else:
		view.hud.chip_source.emit("High ground: +2")   # no chip this time: the board's rings, as a high-ground chip would light
	await get_tree().create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("combat preview: confirm shot, state %s, decision open %s" % [view.hud.state_name(), view.hud.decision_panel().is_open()])
	if OS.get_environment("CONFIRM_BACK_OUT") != "":
		view.hud._target_panel.choose(1)
		await get_tree().create_timer(0.4).timeout
		print("combat preview: backed out, state %s" % view.hud.state_name())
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
## COMBAT_PREVIEW_USE=1: uses the picked entry once on the bench, plays it out, prints the log and the target's HP, and quits.
func _use_once() -> void:
	await get_tree().process_frame
	use()
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < 30000:   # by the clock: headless frames run far faster than the bench's tick timers
		var waiting := battle.board_objects.any(func(o: Dictionary) -> bool: return o["kind"] in [&"seq", &"held", &"frost_channel", &"boulder", &"picket", &"cell", &"wire", &"orb", &"roll", &"storm"])
		if not director.busy and not use_button.disabled and not waiting:   # a held skill's release comes after the button is back
			break
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(2.0).timeout   # what is still playing (a fall, a landing) plays out
	for l: String in log_lines:
		print("combat preview log: ", l)
	print("combat preview: target HP %d/%d" % [target.hp, target.max_hp])
	get_tree().quit()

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
			var hit_something := log_lines.size() > 1 and not log_lines.any(func(l: String) -> bool: return l.begins_with("Nothing happened") or l.begins_with("No valid target"))
			if hit_something:
				used += 1
			else:
				bad += 1
				print("combat preview: nothing happened: %s %s" % [entries[i]["label"], log_lines])
			next_turn()
	print("combat preview: %d entries, %d uses, NOTHING %d" % [entries.size(), used, bad])
	get_tree().quit()
