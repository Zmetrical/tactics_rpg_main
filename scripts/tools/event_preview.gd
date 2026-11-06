extends Node
## The interaction test bench: no world, no run, no save. Run scenes/run/event_preview.tscn (F6). Build or tune what the party can use on the road here first.
## Pick an interaction, set the party and the road, read the forecast, press Play to run it on the real EncounterCard (options, who tries, the d20, the outcome).
## The left list holds every interaction, a tab per category with its sub-sections as accordions: Road events (the 40 of data/run/board_events.gd), Road finds (coins, shrine,
## chest, trap), Camp and rest (campfire, hub camp, village market, campfire screen, flask, bench), Shops and people (shop counter, recruit, quests),
## Locks and passages (barricade, gate, ward, skip gate, shortcut, lift, hidden road, castle gate), Fights (the card before a battle; the battle itself runs in combat_preview).
## The middle panel is the forecast: the options, each class gate, stat and DC, every living member's chance, and what a pass or a fail does.
## The shop and the campfire's gear counter are the real CatalogPanel on a bench party, stash and purse. Recruiting uses the real recruit_logic, resting the real campfire_logic.
## The party is built here (no RunState): classes, level, HP, bench, gold, stash. Gold, HP, flasks and found items carry from one Play to the next until Reset (R).
## The rules mirror scripts/board/turn_director.gd (`_land`, `_enter_safe`, `_event`, `_trap`, `_treasure`, `_door`, `_search_hidden`, `_recruit`, ...). Change them there, then here.
## Not here: rival meets and deals, dice items, the equipment window, and the battles themselves.
## Debug: EVENT_PREVIEW_PICK=<part of a name> opens that entry, EVENT_PREVIEW_SHOT=<path> plays it, always taking the first option, and saves a picture of each card,
## EVENT_PREVIEW_TEST=1 resolves every event option, pass and fail, and every other interaction once, prints the count and quits (exit code 1 on a failure).
const Checks = preload("res://scripts/board/checks.gd")
const CampfireLogic = preload("res://scripts/run/campfire_logic.gd")
const CatalogPanel = preload("res://ui/inventory/catalog_panel.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Events = preload("res://data/run/board_events.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const ProgCfg = preload("res://data/run/progression_tuning.gd")
const Recruit = preload("res://scripts/progression/recruit_logic.gd")
const RunStateScript = preload("res://scripts/run/run_state.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const T = preload("res://data/run/board_tuning.gd")
const CardScene = preload("res://scenes/run/encounter_card.tscn")

const THEME := "res://ui/theme/tactics_theme.tres"
const LOG_LINES := 40
const INDENT := 12
const ABORT := &"__abort"   # what a choice returns when its Play was stopped meanwhile

## The classes a party can hold, in the order they are listed and built.
const PARTY_ORDER: Array[StringName] = [&"fighter", &"knight", &"champion", &"scout", &"assassin", &"marksman", &"mage", &"battlemage", &"stormcaller",
		&"acolyte", &"druid", &"war_priest"]
## Which unit a class is built on (data/units). A promoted class keeps its line's stats.
const UNIT_FILE := {&"fighter": "fighter", &"knight": "knight", &"champion": "fighter", &"scout": "ranger", &"assassin": "ranger", &"marksman": "ranger",
		&"mage": "mage", &"battlemage": "mage", &"stormcaller": "mage", &"acolyte": "acolyte", &"druid": "acolyte", &"war_priest": "war_priest"}

## key, label, choices. The first choice starts picked.
const SETUP := [
	["level", "Party level", ["1", "4", "7"]],
	["hp", "Party HP", ["Full", "Half"]],
	["bench", "Benched at the fire", ["Nobody", "The last member"]],
	["depth", "Road depth", ["Early", "Middle", "Late"]],
	["biome", "Biome", ["Plains", "Forest", "Ridge"]],
	["die", "Force the die", ["Random", "20 crit", "1 miss", "10", "15"]],
	["gold", "Gold", ["50", "200", "1000"]],
	["stash", "Stash", ["Empty", "Sample parts"]],
	["key", "Iron key in the bag", ["No", "Yes"]],
	["quest", "Quest", ["Not taken", "Taken", "Done"]],
	["sigils", "Sigils held", ["0", "1", "2", "3"]],
]
const DEPTH_OF := {"Early": 1, "Middle": 4, "Late": 7}
## How the setup folds into accordions: title, the SETUP keys it holds. The party's class buttons sit at the top of the first one.
const SETUP_GROUPS := [
	["Party", ["level", "hp", "bench"]],
	["Road", ["depth", "biome", "die"]],
	["Bag", ["gold", "stash", "key", "quest", "sigils"]],
]

## The list: category, sub-section, label, kind, text (the card's words). Road events are added from data/run/board_events.gd.
## A kind without a text is built from its data. Fights stop at the card: the battle itself is the combat bench's.
var CATALOG := [
	["Road finds", "Free", "Scattered Coins", &"coins", "Coins glint in the dirt where someone fled in a hurry."],
	["Road finds", "Free", "Wayside Shrine", &"shrine", "A small shrine, candles still lit. You kneel a moment."],
	["Road finds", "Checks", "Treasure Chest", &"chest", "A chest sits half hidden off the road, its lock rusted shut. A good hand could do better than the lid alone."],
	["Road finds", "Checks", "Trap", &"trap", "A tripwire glints across the road, strung to something heavy in the brush.\nOne of you can try to disarm it."],
	["Camp and rest", "Rooms", "Campfire (room card)", &"campfire", "A bonfire burns low. Resting here heals the party and refills every flask, but ends your move."],
	["Camp and rest", "Rooms", "Hub camp (room card)", &"hub", "The camp where it began. A fire, a trader, and a gatekeeper who watches the skip road (closed for now)."],
	["Camp and rest", "Rooms", "Village market (room card)", &"market", "A village market. Traders sell gear and the odd lucky die."],
	["Camp and rest", "Actions", "Campfire screen (rest, gear)", &"camp_screen", "Rest heals every living member and refills the flasks. Gear can be combined from parts in hand."],
	["Camp and rest", "Actions", "Drink a flask", &"flask", "Each member carries %d charge. A rest at a campfire refills it." % T.FLASK_CHARGES_PER_UNIT],
	["Camp and rest", "Actions", "Change who goes on (bench)", &"bench", "Someone from the bench either fills a free place or trades with someone in the field."],
	["Shops and people", "Shop", "Shop counter (buy, sell, combine)", &"shop", "Every shop sells the same fixed list; artifacts from depth %d." % RunTuning.ARTIFACT_MIN_DEPTH],
	["Shops and people", "People", "Recruit", &"recruit", "Hands for hire. A hire is gone for everyone; the party holds %d." % ProgCfg.PARTY_CAP],
	["Shops and people", "People", "Gatekeeper quest", &"gatekeeper", "The gatekeeper will open the old road to the plaza once the warband east of here is broken."],
	["Shops and people", "People", "Ward quest", &"ward_quest", "The seal answers to strength. Defeat the warband guarding the road nearby and it will yield."],
	["Locks and passages", "Locks", "Barricade", &"door_0", ""],
	["Locks and passages", "Locks", "Locked Gate", &"door_1", ""],
	["Locks and passages", "Locks", "Sealed Ward", &"door_2", ""],
	["Locks and passages", "Locks", "Skip Gate", &"door_3", ""],
	["Locks and passages", "Roads", "Shortcut", &"shortcut", "A barred door in the rock, bolted on this side. Behind it a short passage leads back to where this road began."],
	["Locks and passages", "Roads", "Lift", &"lift", "An old lift cage hangs here, its counterweight jammed. Kick it free and it runs straight back to the hub."],
	["Locks and passages", "Roads", "Hidden road", &"hidden", "The wall here has a draught where no draught should be. A path, maybe, one nobody drew."],
	["Locks and passages", "Roads", "Castle gate", &"castle", "The gate is sealed by three locks shaped like sigils. Two would be enough to force it.\nThe lords of the three dead-end roads each hold one."],
	["Fights", "Cards", "Ambush", &"ambush", ""],
	["Fights", "Cards", "Battle room", &"battle", "A band of raiders waits here."],
	["Fights", "Cards", "Elite room", &"elite", "A hardened warband waits here."],
	["Fights", "Cards", "Miniboss room", &"miniboss", "The lord of this road waits here."],
	["Fights", "Cards", "Boss room", &"boss", "The warlord waits here."],
]

## A recruit offers holder: the game keeps them on a map node.
class OfferHolder extends RefCounted:
	var recruit_offers: Array = []

var entries: Array[Dictionary] = []   # {label, words, cat, kind, index, button, leaf}
var shown: Array[int] = []
var current := -1                     # entry picked
var choice := {}                      # SETUP key -> the picked choice's text
var tab_names: Array[String] = []     # the categories, one tab each, in the order they were first needed
var tab_cat := ""                     # the tab showing
var tab_buttons := {}                 # category -> its button
var leaves: Array[Dictionary] = []    # sub-section accordions of a tab, each with its "cat" title
var leaf_at := {}
var searching := false
var party_on := {&"fighter": true, &"scout": true, &"mage": true, &"acolyte": true}
var class_buttons := {}

var members: Array = []               # RunStateScript.PartyMember
var flasks := {}                      # member -> charges left
var bag: Inventory = Inventory.new()
var offers: OfferHolder = OfferHolder.new()
var gold := 50
var found: Array[String] = []
var quest := ""                       # "Not taken", "Taken", "Done"
var key_held := false
var log_lines: Array[String] = []
var trace := PackedStringArray()      # what the Play in flight did, logged when it ends
var rng := RandomNumberGenerator.new()
var playing := false
var token := 0                        # a Reset or a step makes a Play in flight stale: it stops at its next choice
var last_ids: Array[StringName] = []  # the option ids on the card now
var rested := false                   # the campfire screen rests once a visit

var card: Control
var search: LineEdit
var tab_row: GridContainer
var count_label: Label
var list: VBoxContainer
var scroll: ScrollContainer
var forecast_box: VBoxContainer
var state_label: Label
var log_label: Label
var log_scroll: ScrollContainer
var play_button: Button
var counter_panel: PanelContainer     # the shop / gear counter overlay
var counter_box: VBoxContainer
var catalog: CatalogPanel
var counter_done := false


func _ready() -> void:
	rng.randomize()
	_build_ui()
	_scan()
	_build_tabs()
	_filter("")
	_reset_party()
	if entries.is_empty():
		return
	if OS.get_environment("EVENT_PREVIEW_TEST") != "":
		await _test_all()
		return
	var pick := OS.get_environment("EVENT_PREVIEW_PICK").to_lower()
	var at := entries.find_custom(func(e: Dictionary) -> bool: return pick != "" and String(e["words"]).contains(pick))
	show_entry(maxi(at, 0))
	if OS.get_environment("EVENT_PREVIEW_SHOT") != "":
		_shot(OS.get_environment("EVENT_PREVIEW_SHOT"))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		search.release_focus()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT:
				_step(-1)
			KEY_RIGHT:
				_step(1)
			KEY_ENTER, KEY_F:
				play()
			KEY_R:
				reset()
			KEY_SLASH:
				search.grab_focus()
				search.edit()
				get_viewport().set_input_as_handled()


# --- The list -------------------------------------------------------------------------------------------------------------

func _scan() -> void:
	for i in Events.EVENTS.size():
		var ev: Dictionary = Events.EVENTS[i]
		var has_class := false
		var has_stat := false
		var words := "road event %s %s" % [ev["title"], ev["text"]]
		for o: Dictionary in ev["options"]:
			words += " " + String(o["label"])
			if o.has("class"):
				has_class = true
				words += " " + String(o["class"])
			if o.has("stat"):
				has_stat = true
				words += " " + String(o["stat"])
		var sub := "Class choices" if has_class else ("Rolled checks" if has_stat else "Plain choices")
		_add_entry({"label": String(ev["title"]), "cat": "Road events", "sub": sub, "kind": &"event", "index": i, "words": words.to_lower()})
	for row: Array in CATALOG:
		_add_entry({"label": String(row[2]), "cat": String(row[0]), "sub": String(row[1]), "kind": row[3], "index": -1, "text": String(row[4]),
				"words": ("%s %s %s %s" % [row[0], row[1], row[2], row[4]]).to_lower()})
	# Road events come first in the list, as the biggest category; the catalog follows in its own order.


func _add_entry(e: Dictionary) -> void:
	var i := entries.size()
	var b := Button.new()
	b.text = String(e["label"])
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.pressed.connect(show_entry.bind(i))
	var l := _leaf_index(String(e["cat"]), String(e["sub"]))
	(leaves[l]["body"] as Control).add_child(b)
	e["leaf"] = l
	e["button"] = b
	entries.append(e)


## All the words must appear ("fighter", "str", "pilgrim", "shop").
func _filter(text: String) -> void:
	var words := text.to_lower().split(" ", false)
	searching = not words.is_empty()
	shown.clear()
	var leaf_hits := {}   # leaf -> how many of its entries match, in the tab showing
	var tab_hits := {}    # category -> how many of its entries match, so a search shows which tabs hold something
	for i in entries.size():
		var ok := true
		for w in words:
			if not String(entries[i]["words"]).contains(w):
				ok = false
				break
		var in_tab: bool = entries[i]["cat"] == tab_cat
		(entries[i]["button"] as Button).visible = ok and in_tab
		if ok:
			tab_hits[entries[i]["cat"]] = int(tab_hits.get(entries[i]["cat"], 0)) + 1
			if in_tab:
				shown.append(i)
				var l := int(entries[i]["leaf"])
				leaf_hits[l] = int(leaf_hits.get(l, 0)) + 1
	for l in leaves.size():
		leaves[l]["count"] = int(leaf_hits.get(l, 0))
		leaves[l]["note"] = "(%d)" % int(leaves[l]["count"])
		_draw_section(leaves[l])
	for cat: String in tab_buttons:
		(tab_buttons[cat] as Button).text = "%s (%d)" % [cat, int(tab_hits.get(cat, 0))] if searching else cat
	count_label.text = "%d found" % shown.size()


## One tab per category, wrapped over rows. The picked entry stays picked across tabs.
func _build_tabs() -> void:
	var group := ButtonGroup.new()
	for cat in tab_names:
		var tb := Button.new()
		tb.text = cat
		tb.toggle_mode = true
		tb.button_group = group
		tb.focus_mode = Control.FOCUS_NONE
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tb.button_pressed = cat == tab_cat
		tb.pressed.connect(_set_tab.bind(cat))
		tab_row.add_child(tb)
		tab_buttons[cat] = tb


func _set_tab(cat: String) -> void:
	tab_cat = cat
	(tab_buttons[cat] as Button).set_pressed_no_signal(true)
	_filter(search.text)


func _step(by: int) -> void:
	if shown.is_empty():
		return
	var at := shown.find(current)
	show_entry(shown[0] if at < 0 else shown[posmod(at + by, shown.size())])


func show_entry(i: int) -> void:
	_abort()
	if current >= 0:
		(entries[current]["button"] as Button).set_pressed_no_signal(false)
	current = i
	if entries[i]["cat"] != tab_cat:
		_set_tab(entries[i]["cat"])   # a pick by environment variable can be on another tab
	var b := entries[i]["button"] as Button
	b.set_pressed_no_signal(true)
	_set_open(leaves[int(entries[i]["leaf"])], true)   # a step by key can land in a closed section
	_reveal(b)
	_draw_forecast()


## Scrolls the list to a row once the section holding it has laid out.
func _reveal(row: Control) -> void:
	await get_tree().process_frame
	if is_instance_valid(row) and row.is_visible_in_tree():
		scroll.ensure_control_visible(row)


## The accordion for a sub-section of a tab, made the first time it is asked for. The first category becomes the first tab.
func _leaf_index(cat: String, sub: String) -> int:
	if not tab_names.has(cat):
		tab_names.append(cat)
		if tab_cat == "":
			tab_cat = cat
	var key := cat + "/" + sub
	if not leaf_at.has(key):
		var sec := _section(list, sub, true, INDENT)
		sec["searchable"] = true
		sec["cat"] = cat
		leaf_at[key] = leaves.size()
		leaves.append(sec)
	return int(leaf_at[key])


## One accordion section: a header that shows or hides its rows. {title, open, count, note, head, wrap, body}; count is -1 when it has no entries to count.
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


# --- The party ------------------------------------------------------------------------------------------------------------

func _depth() -> int:
	return int(DEPTH_OF[choice["depth"]])


## Forced die face, 0 = random.
func _forced() -> int:
	return int(String(choice["die"]).split(" ")[0]) if choice["die"] != "Random" else 0


func _reset_party() -> void:
	members.clear()
	flasks.clear()
	for id in PARTY_ORDER:
		if party_on.get(id, false):
			var m: Object = _member(id)
			members.append(m)
			flasks[m] = T.FLASK_CHARGES_PER_UNIT
	if choice["bench"] != "Nobody" and members.size() > 1:
		members[-1].benched = true
	gold = int(String(choice["gold"]))
	key_held = choice["key"] == "Yes"
	quest = String(choice["quest"])
	found.clear()
	offers = OfferHolder.new()
	rested = false
	bag = Inventory.new()
	if choice["stash"] != "Empty":
		var parts := 0
		for it in ShopLogic.stock(_depth()):
			if parts < 6 and it.recipe.is_empty():
				bag.add(it.instance())
				parts += 1
	_refresh_state()
	if current >= 0:
		_draw_forecast()


## A level-`level` member of a class, built on its line's unit, at full or half HP.
func _member(id: StringName) -> Object:
	var m = RunStateScript.PartyMember.new()
	m.known_skills = []
	m.unit_data = load("res://data/units/%s.tres" % String(UNIT_FILE[id]))
	m.equipment = Equipment.new()
	for it in m.unit_data.starting_equipment:
		m.equipment.try_equip(it)
	m.class_id = id
	m.member_name = String(ClassTable.CLASSES[id]["name"])
	m.hp_bonus = 0
	m.stat_bonus = {}
	m.stat_points = 0
	Progression.set_level(m, int(String(choice["level"])))
	var full: int = Checks.max_hp(m)
	m.current_hp = full if choice["hp"] == "Full" else maxi(1, full / 2)
	return m


## Who is out on the road and standing (RunState.field_party, living): the ones that roll, save and heal.
func _living() -> Array:
	return members.filter(func(m) -> bool: return m.current_hp > 0 and not m.benched)


func _field() -> Array:
	return members.filter(func(m) -> bool: return not m.benched)


func _bench() -> Array:
	return members.filter(func(m) -> bool: return m.benched)


func _toggle_class(id: StringName, on: bool) -> void:
	party_on[id] = on
	if not party_on.values().has(true):   # a party of nobody can't play: the last one stays
		party_on[id] = true
		(class_buttons[id] as Button).set_pressed_no_signal(true)
	_abort()
	_reset_party()


## Anything about the party, the bag or the road changed: the party and bag are built again (the forecast follows). The die and the biome only redraw.
func _on_choice(key: String) -> void:
	_abort()
	if key == "die" or key == "biome":
		_draw_forecast()
	else:
		_reset_party()


func reset() -> void:
	_abort()
	log_lines.clear()
	_show_log()
	_reset_party()


func _refresh_state() -> void:
	var parts := PackedStringArray()
	for m in members:
		parts.append("%s %d/%d%s F%d" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m), " (bench)" if m.benched else "", int(flasks.get(m, 0))])
	var items := ("\nFound: " + ", ".join(found)) if not found.is_empty() else ""
	state_label.text = "Gold %d   Depth %d, DC %d   Stash %d   Key %s   Quest %s\n%s%s" % [gold, _depth(), Checks.dc_for(_depth()), bag.items().size(),
			"yes" if key_held else "no", quest.to_lower(), "  ".join(parts), items]


# --- The forecast ---------------------------------------------------------------------------------------------------------

func _kind() -> StringName:
	return entries[current]["kind"]


## The event's options as the card shows them: a class option only while a living member of that line is in the party. Same ids as the game: the option's index.
func _visible_options(ev: Dictionary, dc: int) -> Array:
	var opts: Array = []
	for k in (ev["options"] as Array).size():
		var o: Dictionary = ev["options"][k]
		if o.has("class") and not Classes.party_has_line(members, o["class"]):
			continue
		var suffix := ""
		if o.has("stat"):
			suffix = "  (%s DC %d)" % [Checks.STAT_LABELS[o["stat"]], dc + int(o.get("dc_bonus", 0))]
		opts.append({"id": StringName(str(k)), "label": String(o["label"]) + suffix})
	return opts


## What an outcome does, in a line: gold scaled by depth, heal and hurt as a share of max HP, an item.
func _summary(o: Dictionary, depth: int) -> String:
	var parts := PackedStringArray()
	if o.has("gold"):
		parts.append("%+d gold" % roundi(float(o["gold"]) * (1.0 + T.GOLD_DEPTH_SCALE * float(depth))))
	if o.has("heal"):
		parts.append("heal %d%%" % roundi(float(o["heal"]) * 100.0))
	if o.has("hurt"):
		var save := ("save %s" % Checks.STAT_LABELS[o["save"]]) if o.has("save") else "no save"
		parts.append("hurt %d%% (%s)" % [roundi(float(o["hurt"]) * 100.0), save])
	if o.has("item"):
		parts.append("item" + (" (+%d)" % int(o["item"]) if int(o["item"]) > 0 else ""))
	return ", ".join(parts) if not parts.is_empty() else "nothing"


## "Fighter 75%   Mage 45%" for a stat and DC, over the party that rolls.
func _chances(stat: StringName, dc: int) -> String:
	var out := PackedStringArray()
	for m in _living():
		out.append("%s %d%%" % [Classes.name_of(m), roundi(Checks.chance(m, stat, dc) * 100.0)])
	return "   ".join(out) if not out.is_empty() else "nobody stands"


func _gold_range(depth: int, times := 1.0) -> String:
	var scale := (1.0 + T.GOLD_DEPTH_SCALE * float(depth)) * times
	return "%d to %d gold" % [roundi(float(T.GOLD_SPACE_MIN) * scale), roundi(float(T.GOLD_SPACE_MAX) * scale)]


func _draw_forecast() -> void:
	for c in forecast_box.get_children():
		forecast_box.remove_child(c)
		c.queue_free()
	if current < 0:
		return
	var e := entries[current]
	forecast_box.add_child(_title(String(e["label"])))
	var blocks: Array = _blocks(e)
	var first := true
	for b in blocks:
		var l := _plain(String(b))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 560.0
		if first:
			first = false
		elif String(b).contains("(hidden"):
			l.modulate.a = 0.5
		forecast_box.add_child(l)
	_refresh_state()


## The forecast as text blocks: the card's words first, then one block per option or line of the rules.
func _blocks(e: Dictionary) -> Array:
	var depth := _depth()
	var dc := Checks.dc_for(depth)
	var out: Array = []
	match e["kind"]:
		&"event":
			var ev: Dictionary = Events.EVENTS[int(e["index"])]
			out.append(String(ev["text"]))
			for k in (ev["options"] as Array).size():
				var o: Dictionary = ev["options"][k]
				var lines := PackedStringArray()
				var head := "%d  %s" % [k + 1, o["label"]]
				if o.has("class"):
					var hidden := not Classes.party_has_line(members, o["class"])
					head += ("   (hidden: no living %s)" % String(ClassTable.CLASSES[o["class"]]["name"])) if hidden else "   (in your party)"
				lines.append(head)
				if o.has("stat"):
					var odc := dc + int(o.get("dc_bonus", 0))
					lines.append("   %s DC %d" % [Checks.STAT_LABELS[o["stat"]], odc])
					lines.append("   Chance: " + _chances(o["stat"], odc))
					lines.append("   Pass: " + _summary(o["pass"], depth))
					lines.append("   Fail: " + _summary(o["fail"], depth))
				else:
					lines.append("   " + _summary(o["plain"], depth))
				out.append("\n".join(lines))
		&"coins":
			out.append(String(e["text"]))
			out.append("Pays %s at depth %d. Used up after one visit." % [_gold_range(depth), depth])
		&"shrine":
			out.append(String(e["text"]))
			var lines := PackedStringArray()
			for m in _living():
				var mx := Checks.max_hp(m)
				lines.append("%s +%d (of %d missing)" % [Classes.name_of(m), mini(mx - int(m.current_hp), ceili(float(mx) * T.SHRINE_HEAL)), mx - int(m.current_hp)])
			out.append("Heals %d%% of max HP for every living member on the road.\n%s" % [roundi(T.SHRINE_HEAL * 100.0), "\n".join(lines)])
		&"chest":
			out.append(String(e["text"]))
			out.append("Pick the lock: DEX DC %d\n   Chance: %s\n   Pass: %s and an item with the upgrade bonus. Fail: the plain %s and an item." % [dc, _chances(&"dex", dc), _gold_range(depth, 1.5), _gold_range(depth)])
			out.append("Force the lid: STR DC %d\n   Chance: %s\n   Pass: %s and an item with the upgrade bonus. Fail: nothing (the lid splits and the contents with it)." % [dc + 2, _chances(&"str", dc + 2), _gold_range(depth, 1.5)])
			out.append("Just open it: no roll. %s and an item." % _gold_range(depth))
		&"trap":
			out.append(String(e["text"]))
			out.append("Disarm: DEX DC %d, one member tries\n   Chance: %s\n   Pass: the trap is gone. Fail: it springs on everyone." % [dc, _chances(&"dex", dc)])
			out.append("Brace: everyone saves DEX DC %d (same chances). A miss costs %d%% of max HP, never below 1 HP. The trap stays until disarmed." % [dc, roundi(T.TRAP_DAMAGE * 100.0)])
		&"campfire", &"hub", &"market":
			out.append(String(e["text"]))
			out.append(_safe_options_text(e["kind"]))
		&"camp_screen":
			out.append(String(e["text"]))
			var lines := PackedStringArray()
			for m in members:
				var mx := Checks.max_hp(m)
				lines.append("%s %d -> %d of %d" % [Classes.name_of(m), m.current_hp, mini(mx, m.current_hp + ceili(float(mx) * RunTuning.CAMPFIRE_HEAL)) if m.current_hp > 0 else 0, mx])
			out.append("Rest heals %d%% of max HP for every living member, benched too, once a visit. A KO'd member stays down.\n%s" % [roundi(RunTuning.CAMPFIRE_HEAL * 100.0), "\n".join(lines)])
			out.append("Gear counter: the shop's catalog, combine only, from parts in hand (stash: %d). No buying or selling." % bag.items().size())
		&"flask":
			out.append(String(e["text"]))
			out.append("Heals %d%% of max HP, one charge. Only a living member on the road drinks." % roundi(T.FLASK_HEAL * 100.0))
		&"bench":
			out.append(String(e["text"]))
			out.append("Field holds %d, the bench the rest. On the bench now: %d. In the field: %d." % [ProgCfg.FIELD_SIZE, _bench().size(), _field().size()])
		&"shop":
			out.append(String(e["text"]))
			var stock := ShopLogic.stock(depth)
			var by_cat := {}
			var cheapest := 1 << 30
			var dearest := 0
			for it in stock:
				var cat_name := String(Item.Category.find_key(it.category)).capitalize()
				by_cat[cat_name] = int(by_cat.get(cat_name, 0)) + 1
				cheapest = mini(cheapest, ShopLogic.price_of(it))
				dearest = maxi(dearest, ShopLogic.price_of(it))
			var lines := PackedStringArray()
			for cat_name: String in by_cat:
				lines.append("   %s: %d" % [cat_name, int(by_cat[cat_name])])
			out.append("Stock at depth %d: %d items, %d to %d gold%s\n%s" % [depth, stock.size(), cheapest if not stock.is_empty() else 0, dearest,
					"" if depth >= RunTuning.ARTIFACT_MIN_DEPTH else " (no artifacts before depth %d)" % RunTuning.ARTIFACT_MIN_DEPTH, "\n".join(lines)])
			out.append("Sells for %d%% of the total price. Gold now: %d." % [RunTuning.SELL_PERCENT, gold])
		&"recruit":
			out.append(String(e["text"]))
			var list_offers: Array = Recruit.offers_for(offers, depth, rng)
			var lines := PackedStringArray()
			for o: Dictionary in list_offers:
				var ud = load(String(o["unit"]))
				lines.append("   %s  Lv%d  %d gold%s%s" % [ud.display_name, int(o["level"]), int(o["price"]), "  (hired)" if o["taken"] else "",
						"" if Recruit.can_recruit(o, gold, members.size()) else "  (can't: gold %d, party %d/%d)" % [gold, members.size(), ProgCfg.PARTY_CAP]])
			out.append("Offers (rolled once, kept):\n" + "\n".join(lines))
			out.append("A hire joins the field, or waits on the bench when the field already holds %d." % ProgCfg.FIELD_SIZE)
		&"gatekeeper", &"ward_quest":
			out.append(String(e["text"]))
			out.append("Taking it opens nothing yet. Clear the room it names and the lock opens for everyone. Quest now: %s." % quest.to_lower())
		&"castle":
			out.append(String(e["text"]))
			out.append("Sigils held: %s. Two open the gate, for the holder alone." % choice["sigils"])
		&"shortcut", &"lift", &"hidden":
			out.append(String(e["text"]))
			if e["kind"] == &"hidden":
				out.append("One member searches: WIS DC %d\n   Chance: %s\n   Pass: the road shows for everyone." % [dc, _chances(&"wis", dc)])
			else:
				out.append("Free, ends nothing. Opens for everyone, both ways.")
		&"ambush":
			out.append("Shapes rise from the %s on both sides of the road. You are surrounded." % _cover())
			out.append("Battle, small field. Fight only: the card has one button. Run it in combat_preview.")
		&"battle", &"elite", &"miniboss", &"boss":
			out.append(String(e["text"]))
			out.append("Fight only: the card has one button. Run it in combat_preview.")
		_:
			if String(e["kind"]).begins_with("door_"):
				var lk := _lock(int(String(e["kind"]).substr(5)))
				out.append("Opens for everyone, for good, once opened.")
				for req: Dictionary in lk["reqs"]:
					out.append(_req_forecast(req, int(lk["depth"])))
	return out


## Lock records as board_generator.gd `_add_lock` builds them, for this depth's band.
func _lock(kind: int) -> Dictionary:
	var depth := _depth()
	var band := 0 if depth <= 2 else (1 if depth <= 5 else 2)
	var reqs: Array[Dictionary] = []
	var key := &""
	match kind:
		0:
			reqs.append({"kind": &"stat", "stat": &"str", "value": T.REQ_STAT_BY_BAND[band]})
			reqs.append({"kind": &"rank", "discipline": &"warrior", "value": T.REQ_RANK_BY_BAND[band] + 1})
			reqs.append({"kind": &"roll", "stat": &"str", "dc_bonus": 2})
		1:
			key = &"iron_key_r0"
			reqs.append({"kind": &"item", "item": key})
			reqs.append({"kind": &"rank", "discipline": &"ranger", "value": T.REQ_RANK_BY_BAND[band] + 1})
		2:
			reqs.append({"kind": &"rank", "discipline": &"cinder", "value": T.REQ_RANK_BY_BAND[band]})
			reqs.append({"kind": &"rank", "discipline": &"torrent", "value": T.REQ_RANK_BY_BAND[band]})
			reqs.append({"kind": &"quest", "quest": &"q_ward_0"})
		3:
			reqs.append({"kind": &"quest", "quest": &"q_gatekeeper"})
			reqs.append({"kind": &"stat", "stat": &"str", "value": T.REQ_STAT_BY_BAND[2] + 1})
	return {"id": 0, "kind": kind, "depth": depth, "reqs": reqs, "key": key}


const LOCK_NAMES: Array[String] = ["Barricade", "Locked Gate", "Sealed Ward", "Skip Gate"]


## The first living member on the road who meets a requirement, else null. Items and quests read the bench's settings, not a real bag.
func _req_who(req: Dictionary) -> Object:
	var living := _living()
	if living.is_empty():
		return null
	match req["kind"]:
		&"item":
			return living[0] if key_held else null
		&"quest":
			return living[0] if quest == "Done" else null
		_:
			return Checks.requirement_met(req, _field(), null, {})


func _req_forecast(req: Dictionary, depth: int) -> String:
	var dc := Checks.dc_for(depth) + 2
	var who: Object = _req_who(req)
	var line := ""
	match req["kind"]:
		&"stat":
			line = "%s %+d  %s" % [Checks.STAT_LABELS[req["stat"]], int(req["value"]), ("(" + Classes.name_of(who) + " can)") if who != null else "(nobody)"]
		&"rank":
			line = "%s rank %d  %s" % [String(req["discipline"]).capitalize(), int(req["value"]), ("(" + Classes.name_of(who) + " can)") if who != null else "(nobody)"]
		&"item":
			line = "Iron Key  %s" % ("(in your bag)" if key_held else "(not found yet)")
		&"quest":
			line = "Quest: the seal's trial / the gatekeeper's errand  (%s)" % quest.to_lower()
		&"roll":
			line = "Or break it: STR DC %d, one try per turn\n   Chance: %s" % [dc, _chances(&"str", dc)]
	return line


func _safe_options_text(kind: StringName) -> String:
	var lines := PackedStringArray()
	if kind == &"hub" or kind == &"campfire":
		lines.append("Rest (refill flasks): opens the campfire screen")
	if kind == &"hub" or kind == &"market":
		lines.append("Shop: opens the shop counter")
		lines.append("Recruit (%d/%d)%s" % [members.size(), ProgCfg.PARTY_CAP, "  (disabled: party full)" if members.size() >= ProgCfg.PARTY_CAP else ""])
	if not _bench().is_empty():
		lines.append("Change who goes on (the bench is here)")
	if kind == &"hub" and quest == "Not taken":
		lines.append("Talk to the gatekeeper")
	lines.append("Move on")
	return "Options:\n   " + "\n   ".join(lines)


func _cover() -> String:
	match String(choice["biome"]):
		"Forest":
			return "undergrowth"
		"Ridge":
			return "rocks"
	return "tall grass"


# --- Play -----------------------------------------------------------------------------------------------------------------

## A Play in flight stops at its next choice, the card and the counter close.
func _abort() -> void:
	token += 1
	playing = false
	trace.clear()
	if card != null:
		card.hide()
	if counter_panel != null and counter_panel.visible:
		_close_counter()


func _choose(title: String, text: String, outcome: String, options: Array) -> StringName:
	var t := token
	last_ids.clear()
	for o: Dictionary in options:
		last_ids.append(o["id"])
	card.show_choice(title, text, outcome, options)
	var id: StringName = await card.chosen
	return id if t == token else ABORT


func _notice(title: String, text: String, outcome: String, label := "Continue") -> StringName:
	return await _choose(title, text, outcome, [{"id": &"ok", "label": label}])


## The d20 flickers on the card, the result shows, a beat later it goes on. False when the Play was stopped meanwhile.
func _tumble(text: String) -> bool:
	var t := token
	card.tumble(20, text)
	await card.tumble_done
	if t != token:
		return false
	await get_tree().create_timer(0.6).timeout
	return t == token


func _note(text: String) -> void:
	trace.append(text)


func _who_options(label_suffix: String, stat: StringName, dc: int) -> Array:
	var opts: Array = []
	for m in _living():
		opts.append({"id": StringName(str(members.find(m))), "label": "%s%s  %s" % [Classes.name_of(m), label_suffix, Checks.chance_text(m, stat, dc)]})
	return opts


## One member rolls a stat against a DC on the card, after the pick. Returns the roll, or an empty Dictionary when the Play was stopped.
func _attempt(who_id: StringName, stat: StringName, dc: int) -> Dictionary:
	var r := _roll(members[int(String(who_id))], stat, dc)
	var text := _roll_line(r, dc)
	if not await _tumble(text):
		return {}
	_note(text)
	return r


func play() -> void:
	if current < 0 or playing:
		return
	if _living().is_empty() and not [&"bench", &"shop", &"recruit", &"gatekeeper", &"ward_quest", &"coins"].has(_kind()):
		_log("Nobody stands on the road. Reset (R).")
		return
	playing = true
	token += 1
	var t := token
	trace.clear()
	_note(String(entries[current]["label"]))
	await _run(entries[current])
	if t != token:
		return
	card.hide()
	playing = false
	_log("\n   ".join(trace))
	_refresh_state()
	_draw_forecast()


func _run(e: Dictionary) -> void:
	var depth := _depth()
	match e["kind"]:
		&"event":
			await _event(Events.EVENTS[int(e["index"])], depth)
		&"coins":
			var gain := roundi(float(rng.randi_range(T.GOLD_SPACE_MIN, T.GOLD_SPACE_MAX)) * (1.0 + T.GOLD_DEPTH_SCALE * float(depth)))
			gold += gain
			_note("+%d gold" % gain)
			await _notice("Scattered Coins", String(e["text"]), "+%d gold" % gain)
		&"shrine":
			var lines := PackedStringArray()
			for m in _living():
				var gained := Checks.heal(m, T.SHRINE_HEAL)
				if gained > 0:
					lines.append("%s +%d" % [Classes.name_of(m), gained])
			var line := "HP: %s" % (", ".join(lines) if not lines.is_empty() else "everyone is whole")
			_note(line)
			await _notice("Wayside Shrine", String(e["text"]), line)
		&"chest":
			await _chest(depth)
		&"trap":
			await _trap(depth)
		&"campfire", &"hub", &"market":
			await _safe_room(e["kind"])
		&"camp_screen":
			await _camp_screen()
		&"flask":
			await _drink_flask()
		&"bench":
			await _swap_bench()
		&"shop":
			await _shop_screen()
		&"recruit":
			await _recruit()
		&"gatekeeper", &"ward_quest":
			await _quest_card(e)
		&"shortcut", &"lift":
			var lift: bool = e["kind"] == &"lift"
			var pick: StringName = await _choose("Lift" if lift else "Shortcut", String(e["text"]), "Opens for everyone, both ways",
					[{"id": &"open", "label": "Open it"}, {"id": &"leave", "label": "Leave it shut"}])
			if pick != ABORT:
				_note("opened" if pick == &"open" else "left shut")
		&"hidden":
			await _search_hidden(depth)
		&"castle":
			var held := int(String(choice["sigils"]))
			if held >= 2:
				await _notice("Castle Gate", "The two Sigils fit their sockets and the gate grinds open, for you alone.", "Into the castle", "Go in")
				_note("in")
			else:
				await _notice("Castle Gate", String(e["text"]), "Sigils held: %d / 2" % held, "Turn away")
				_note("turned away")
		&"ambush":
			await _fight_card("Ambush!", "Shapes rise from the %s on both sides of the road. You are surrounded." % _cover(), "Battle - small field")
		&"battle", &"elite", &"miniboss", &"boss":
			await _fight_card(String(e["label"]).replace(" room", " Room"), String(e["text"]), "Battle")
		_:
			if String(e["kind"]).begins_with("door_"):
				await _door(int(String(e["kind"]).substr(5)))


## The card before a battle. The battle itself is the combat bench's (scenes/run/combat_preview.tscn).
func _fight_card(title: String, text: String, outcome: String) -> void:
	var pick: StringName = await _notice(title, text, outcome, "Fight")
	if pick != ABORT:
		_note("-> battle (not run here)")


## An EVENT space (turn_director `_event`): the options, who tries, the d20, the outcome.
func _event(ev: Dictionary, depth: int) -> void:
	var dc := Checks.dc_for(depth)
	var title := String(ev["title"])
	var picked: StringName = await _choose(title, String(ev["text"]), "", _visible_options(ev, dc))
	if picked == ABORT:
		return
	var o: Dictionary = ev["options"][int(String(picked))]
	_note("> " + String(o["label"]))
	var outcome: Dictionary
	if o.has("stat"):
		var odc := dc + int(o.get("dc_bonus", 0))
		var who_id: StringName = await _choose(title, "Who tries?", "DC %d  %s" % [odc, Checks.STAT_LABELS[o["stat"]]], _who_options("", o["stat"], odc))
		if who_id == ABORT:
			return
		var r := await _attempt(who_id, o["stat"], odc)
		if r.is_empty():
			return
		outcome = o["pass"] if r["pass"] else o["fail"]
	else:
		outcome = o["plain"]
	var result := _apply(outcome, depth, dc)
	_note(result if result != "" else "nothing")
	await _notice(title, String(outcome.get("text", "")), result)


## A TREASURE space (`_treasure`): how (pick, force, open), then who; a forced lid can break what is inside.
func _chest(depth: int) -> void:
	var dc := Checks.dc_for(depth)
	var how: StringName = await _choose("Treasure", String(entries[current]["text"]), "Pick: DC %d DEX   Force: DC %d STR" % [dc, dc + 2],
			[{"id": &"pick", "label": "Pick the lock"}, {"id": &"force", "label": "Force the lid"}, {"id": &"open", "label": "Just open it"}])
	if how == ABORT:
		return
	var better := false
	var nothing := false
	if how != &"open":
		var stat := &"dex" if how == &"pick" else &"str"
		var odc := dc if stat == &"dex" else dc + 2
		var who_id: StringName = await _choose("Treasure", "Who tries?", "DC %d  %s" % [odc, Checks.STAT_LABELS[stat]], _who_options("", stat, odc))
		if who_id == ABORT:
			return
		var r := await _attempt(who_id, stat, odc)
		if r.is_empty():
			return
		better = r["pass"]
		nothing = not r["pass"] and stat == &"str"
	if nothing:
		_note("Nothing")
		await _notice("Treasure", "The lid splits and the contents with it. Splinters and broken glass.", "Nothing")
		return
	var gain := roundi(float(rng.randi_range(T.GOLD_SPACE_MIN, T.GOLD_SPACE_MAX)) * (1.0 + T.GOLD_DEPTH_SCALE * float(depth)) * (1.5 if better else 1.0))
	gold += gain
	var item: Item = Loot.roll_item(rng, depth, 1 if better else 0)
	var got := "+%d gold" % gain
	if item != null:
		found.append(item.display_name)
		got += ", %s" % item.display_name
	_note(got)
	await _notice("Treasure", "The chest gives up its contents." if better else "You pry the lid open.", got)


## A TRAP space (`_trap`): disarm (DEX) or brace; a failure springs it, everyone saves.
func _trap(depth: int) -> void:
	var dc := Checks.dc_for(depth)
	var opts := _who_options(" disarm", &"dex", dc)
	opts.append({"id": &"brace", "label": "Brace (everyone saves)"})
	var pick: StringName = await _choose("Trap", String(entries[current]["text"]), "DC %d  DEX" % dc, opts)
	if pick == ABORT:
		return
	if pick != &"brace":
		var r := await _attempt(pick, &"dex", dc)
		if r.is_empty():
			return
		if r["pass"]:
			_note("Trap removed")
			await _notice("Trap Disarmed", "%s cuts the line and lowers the weight. The road is safe now." % Classes.name_of(r["member"]), "Trap removed")
			return
	var lines := PackedStringArray()
	for m in _living():
		var r := _roll(m, &"dex", dc)
		if r["pass"]:
			lines.append("%s %d - dodged" % [m.unit_data.display_name, int(r["total"])])
		else:
			lines.append("%s %d - hit, -%d HP" % [m.unit_data.display_name, int(r["total"]), Checks.hurt(m, T.TRAP_DAMAGE)])
	_note("\n   ".join(lines))
	await _notice("Trap Sprung", "\n".join(lines), "The trap resets. It stays until someone disarms it.")


## HUB / CAMPFIRE / SHOP room (`_enter_safe`): what to do there. Rest and Shop go to their screens and come back to the card here.
func _safe_room(kind: StringName) -> void:
	var text := String(entries[current]["text"])
	var title := String(entries[current]["label"]).replace(" (room card)", "")
	var t := token
	while true:
		var opts: Array = []
		if kind == &"hub" or kind == &"campfire":
			opts.append({"id": &"rest", "label": "Rest (refill flasks)"})
		if kind == &"hub" or kind == &"market":
			opts.append({"id": &"shop", "label": "Shop"})
			opts.append({"id": &"recruit", "label": "Recruit (%d/%d)" % [members.size(), ProgCfg.PARTY_CAP], "disabled": members.size() >= ProgCfg.PARTY_CAP})
		if not _bench().is_empty():
			opts.append({"id": &"bench", "label": "Change who goes on"})
		if kind == &"hub" and quest == "Not taken":
			opts.append({"id": &"gatekeeper", "label": "Talk to the gatekeeper"})
		opts.append({"id": &"leave", "label": "Move on"})
		var pick: StringName = await _choose(title, text, "Safe zone", opts)
		if pick == ABORT:
			return
		match pick:
			&"rest":
				await _camp_screen()
			&"shop":
				await _shop_screen()
			&"recruit":
				await _recruit()
			&"bench":
				await _swap_bench()
			&"gatekeeper":
				await _quest_card({"kind": &"gatekeeper", "text": "The gatekeeper will open the old road to the plaza once the warband east of here is broken."})
			_:
				_note("moved on")
				return
		if t != token:
			return


## The campfire screen (campfire_screen.gd): Rest once a visit, the gear counter (combine only), Continue.
func _camp_screen() -> void:
	var t := token
	rested = false   # every visit to the fire rests once
	while true:
		var opts: Array = [
			{"id": &"rest", "label": "Rest", "disabled": rested},
			{"id": &"gear", "label": "Gear and stash (combine)"},
			{"id": &"continue", "label": "Continue"},
		]
		var pick: StringName = await _choose("Campfire", "Rest heals every living member and refills the flasks.", "Rested" if rested else "", opts)
		if pick == ABORT:
			return
		match pick:
			&"rest":
				rested = true
				var lines := PackedStringArray()
				for row in CampfireLogic.rest(members):
					lines.append("%s %d -> %d of %d" % [row["name"], int(row["before"]), int(row["after"]), int(row["max"])])
				for m in members:
					flasks[m] = T.FLASK_CHARGES_PER_UNIT
				_note("Rest: " + "; ".join(lines))
				_refresh_state()
				var done: StringName = await _notice("Campfire", "The fire does its work.\n" + "\n".join(lines), "Flasks refilled")
				if done == ABORT:
					return
			&"gear":
				await _open_counter(false)
				if t != token:
					return
			_:
				return


## The shop screen (shop_screen.gd): the counter with buying and selling, then Leave.
func _shop_screen() -> void:
	await _open_counter(true)
	_note("left the shop with %d gold" % gold)


## The shop / gear counter overlay: a tab per living member and the real CatalogPanel on the bench stash and purse. Returns when it is closed.
func _open_counter(can_buy: bool) -> void:
	var t := token
	var who: Array = members.filter(func(m) -> bool: return m.current_hp > 0)
	if who.is_empty():
		who = members
	for c in counter_box.get_children():
		counter_box.remove_child(c)
		c.queue_free()
	var row := HBoxContainer.new()
	counter_box.add_child(row)
	var group := ButtonGroup.new()
	catalog = CatalogPanel.new()
	for i in who.size():
		var b := Button.new()
		b.text = Classes.name_of(who[i])
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = i == 0
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: catalog.set_unit(who[i]))
		row.add_child(b)
	var gold_label := _plain("")
	row.add_child(gold_label)
	var done := _button(row, "Leave", func() -> void: counter_done = true)
	done.size_flags_horizontal = Control.SIZE_SHRINK_END
	counter_box.add_child(catalog)
	for s: Signal in [catalog.bought, catalog.combined, catalog.sold]:
		s.connect(func(_item: Item) -> void:
			gold = catalog.gold
			gold_label.text = "Gold: %d" % gold
			_refresh_state())
	catalog.open(ShopLogic.stock(_depth()), who[0], bag, gold, can_buy)
	gold_label.text = "Gold: %d" % gold
	counter_done = false
	counter_panel.visible = true
	while not counter_done and t == token:
		await get_tree().process_frame
	_close_counter()
	_refresh_state()


func _close_counter() -> void:
	counter_done = true
	counter_panel.visible = false


## The flask (`_drink_flask`): one charge heals a share of max HP.
func _drink_flask() -> void:
	var targets: Array = _living().filter(func(m) -> bool: return int(flasks.get(m, 0)) > 0)
	var opts: Array = []
	for m in targets:
		opts.append({"id": StringName(str(members.find(m))), "label": "%s  %d/%d HP" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m)]})
	opts.append({"id": &"back", "label": "Back"})
	var pick: StringName = await _choose("Flask", String(entries[current]["text"]), "Heals %d%% of max HP" % roundi(T.FLASK_HEAL * 100.0) if not targets.is_empty() else "No charges left", opts)
	if pick == ABORT or pick == &"back":
		return
	var m = members[int(String(pick))]
	var gained := Checks.heal(m, T.FLASK_HEAL)
	flasks[m] = int(flasks[m]) - 1
	_note("%s drank (+%d HP)" % [Classes.name_of(m), gained])


## Who waits and who walks (`_swap_bench`).
func _swap_bench() -> void:
	var in_opts: Array = []
	for m in _bench():
		in_opts.append({"id": StringName(str(members.find(m))), "label": "%s  %d/%d" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m)]})
	in_opts.append({"id": &"back", "label": "Back"})
	var pick_in: StringName = await _choose("By the Fire", "Who comes along?", "%d of %d go on" % [_field().size(), ProgCfg.FIELD_SIZE], in_opts)
	if pick_in == ABORT or pick_in == &"back":
		return
	var coming = members[int(String(pick_in))]
	if _field().size() >= ProgCfg.FIELD_SIZE:
		var out_opts: Array = []
		for m in _field():
			out_opts.append({"id": StringName(str(members.find(m))), "label": "%s  %d/%d" % [Classes.name_of(m), m.current_hp, Checks.max_hp(m)]})
		out_opts.append({"id": &"back", "label": "Back"})
		var pick_out: StringName = await _choose("By the Fire", "Who stays?", "", out_opts)
		if pick_out == ABORT or pick_out == &"back":
			return
		members[int(String(pick_out))].benched = true
		_note("%s stays" % Classes.name_of(members[int(String(pick_out))]))
	coming.benched = false
	_note("%s goes on" % Classes.name_of(coming))
	_refresh_state()


## Hands for hire (`_recruit`), on the real recruit_logic: offers rolled once and kept, a hire goes to the field or the bench.
func _recruit() -> void:
	var list_offers: Array = Recruit.offers_for(offers, _depth(), rng)
	var opts: Array = []
	for k in list_offers.size():
		var o: Dictionary = list_offers[k]
		var ud = load(String(o["unit"]))
		opts.append({"id": StringName(str(k)), "label": "%s  Lv%d  %d gold%s" % [ud.display_name, int(o["level"]), int(o["price"]), "  (hired)" if o["taken"] else ""],
				"disabled": not Recruit.can_recruit(o, gold, members.size())})
	opts.append({"id": &"back", "label": "Back"})
	var pick: StringName = await _choose("Recruit", "Hands for hire. A hire is gone for everyone; the party holds %d." % ProgCfg.PARTY_CAP, "Gold %d" % gold, opts)
	if pick == ABORT or pick == &"back":
		return
	var o: Dictionary = list_offers[int(String(pick))]
	var m = RunStateScript.PartyMember.new()
	m.equipment = Equipment.new()
	gold -= int(o["price"])
	Recruit.fill(m, o, members.map(func(p) -> String: return p.member_name), false)
	m.known_skills = []
	m.skill_picks = m.level
	m.benched = _field().size() >= ProgCfg.FIELD_SIZE
	for it in m.unit_data.starting_equipment:
		m.equipment.try_equip(it)
	members.append(m)
	flasks[m] = T.FLASK_CHARGES_PER_UNIT
	_note("hired %s, Lv%d, %d gold" % [Classes.name_of(m), m.level, int(o["price"])])
	_refresh_state()
	await _notice("Recruit", ("%s goes to wait by the fire." if m.benched else "%s joins the party.") % Classes.name_of(m), "Level %d" % m.level)


## A quest card: the giver's words, then the quest is taken. Nothing opens until its room is cleared.
func _quest_card(e: Dictionary) -> void:
	var pick: StringName = await _notice("Gatekeeper" if e["kind"] == &"gatekeeper" else "Sealed Ward", String(e["text"]), "Quest: clear the warband")
	if pick != ABORT:
		quest = "Taken"
		_note("quest taken")


## A closed lock in the way (`_door`): every alternative with who meets it; met ones open it, a barricade can be rolled for, a key is used up.
func _door(kind: int) -> void:
	var lk := _lock(kind)
	var dc := Checks.dc_for(int(lk["depth"])) + 2
	var lines := PackedStringArray()
	var opts: Array = []
	for k in (lk["reqs"] as Array).size():
		var req: Dictionary = lk["reqs"][k]
		var who: Object = _req_who(req)
		lines.append(_req_forecast(req, int(lk["depth"])))
		match req["kind"]:
			&"stat":
				if who != null:
					opts.append({"id": StringName("req:%d" % k), "label": "%s forces it" % Classes.name_of(who)})
			&"rank":
				if who != null:
					opts.append({"id": StringName("req:%d" % k), "label": "%s opens it (%s)" % [Classes.name_of(who), String(req["discipline"]).capitalize()]})
			&"item":
				if who != null:
					opts.append({"id": StringName("key:%d" % k), "label": "Use the Iron Key"})
			&"quest":
				if quest == "Not taken":
					opts.append({"id": StringName("quest:%d" % k), "label": "Take the quest"})
			&"roll":
				for m in _living():
					opts.append({"id": StringName("roll:%d" % members.find(m)), "label": "%s tries  %s" % [Classes.name_of(m), Checks.chance_text(m, &"str", dc)]})
	opts.append({"id": &"leave", "label": "Leave it"})
	var title := LOCK_NAMES[kind]
	var pick: StringName = await _choose(title, "Opens for everyone, for good, once opened.\n" + "\n".join(lines), "Opening costs no steps", opts)
	if pick == ABORT:
		return
	var opened := false
	var s := String(pick)
	if s.begins_with("req:"):
		opened = true
	elif s.begins_with("key:"):
		key_held = false
		opened = true
	elif s.begins_with("quest:"):
		quest = "Taken"
		_note("quest taken")
		await _notice(title, "The seal answers to strength. Defeat the warband guarding the road nearby and it will yield.", "Quest: clear the warband")
		return
	elif s.begins_with("roll:"):
		var r := await _attempt(StringName(s.substr(5)), &"str", dc)
		if r.is_empty():
			return
		opened = r["pass"]
	_note("%s %s" % [title, "opened" if opened else ("left shut" if s == "leave" else "held")])


## Landing on a room at an unfound HIDDEN road (`_search_hidden`): one member may search (WIS). Found for everyone.
func _search_hidden(depth: int) -> void:
	var dc := Checks.dc_for(depth)
	var opts := _who_options(" searches", &"wis", dc)
	opts.append({"id": &"leave", "label": "Move on"})
	var pick: StringName = await _choose("Something Is Off", String(entries[current]["text"]), "DC %d  WIS" % dc, opts)
	if pick == ABORT or pick == &"leave":
		return
	var r := await _attempt(pick, &"wis", dc)
	if r.is_empty():
		return
	if r["pass"]:
		_note("Hidden Road found")
		await _notice("Hidden Road", "Behind the brush, an old road nobody drew on any map.", "Found for everyone")


## d20 + stat mod + prof against the DC; a natural 20 passes, a natural 1 fails. Checks.roll_pick's formula, with the die forced on request.
func _roll(member: Object, stat: StringName, dc: int) -> Dictionary:
	var d := _forced() if _forced() > 0 else rng.randi_range(1, 20)
	var total := d + Checks.mod(member, stat) + int(member.unit_data.prof)
	return {"d20": d, "total": total, "pass": d == 20 or (d != 1 and total >= dc), "member": member}


func _roll_line(r: Dictionary, dc: int) -> String:
	return "%s: d20 %d -> %d vs DC %d  %s" % [Classes.name_of(r["member"]), int(r["d20"]), int(r["total"]), dc, "PASS" if r["pass"] else "FAIL"]


## Gold / heal / hurt (everyone saves first when `save` is given) / item, on the bench party. Returns the outcome line, as the game shows it.
func _apply(o: Dictionary, depth: int, dc: int) -> String:
	var parts := PackedStringArray()
	if o.has("gold"):
		var delta := roundi(float(o["gold"]) * (1.0 + T.GOLD_DEPTH_SCALE * float(depth)))
		gold = maxi(0, gold + delta)
		parts.append("%+d gold" % delta)
	if o.has("heal"):
		var total := 0
		for m in members:
			total += Checks.heal(m, float(o["heal"]))
		parts.append("+%d HP" % total)
	if o.has("hurt"):
		var lost := 0
		var saves: Array = []
		if o.has("save"):
			for m in _living():
				saves.append(_roll(m, o["save"], dc))
		for m in _living():
			var saved := false
			for r: Dictionary in saves:
				if r["member"] == m and r["pass"]:
					saved = true
			if not saved:
				lost += Checks.hurt(m, float(o["hurt"]))
		parts.append("-%d HP" % lost)
	if o.has("item"):
		var item: Item = Loot.roll_item(rng, depth, int(o["item"]))
		if item != null:
			found.append(item.display_name)
			parts.append(item.display_name)
	return ", ".join(parts)


func _log(text: String) -> void:
	log_lines.append(text)
	while log_lines.size() > LOG_LINES:
		log_lines.pop_front()
	_show_log()


func _show_log() -> void:
	log_label.text = "\n".join(log_lines)
	await get_tree().process_frame
	log_scroll.scroll_vertical = int(log_scroll.get_v_scroll_bar().max_value)


# --- The UI ---------------------------------------------------------------------------------------------------------------

func _build_ui() -> void:
	var back := CanvasLayer.new()
	back.layer = 0
	add_child(back)
	var fill := ColorRect.new()
	fill.color = Palette.BG
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(fill)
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

	var left := _panel(root, Rect2(8, 8, 340, 0), true)
	var left_box := VBoxContainer.new()
	left.add_child(left_box)
	left_box.add_child(_title("Interactions"))
	search = LineEdit.new()
	search.placeholder_text = "Search: shrine, str, fighter, shop"
	search.text_changed.connect(_filter)
	search.text_submitted.connect(func(_t: String) -> void:
		search.release_focus()
		if not shown.is_empty():
			show_entry(shown[0]))
	left_box.add_child(search)
	_style_search()
	tab_row = GridContainer.new()   # equal-width tabs, two to a row, under the search
	tab_row.columns = 2
	tab_row.add_theme_constant_override("h_separation", 4)
	tab_row.add_theme_constant_override("v_separation", 4)
	left_box.add_child(tab_row)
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
	var keys := _plain("Left / Right: entry   /: search\nF: play   R: reset party\nOn the card: 1..9 pick")
	keys.custom_minimum_size.x = 300.0
	keys.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_box.add_child(keys)

	# The forecast: what the interaction offers and what each option risks, for this party and depth.
	var mid := PanelContainer.new()
	mid.set_anchors_preset(Control.PRESET_TOP_WIDE)
	mid.offset_left = 356.0
	mid.offset_right = -608.0
	mid.offset_top = 8.0
	mid.offset_bottom = 640.0
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(mid)
	var mid_scroll := ScrollContainer.new()
	mid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mid.add_child(mid_scroll)
	forecast_box = VBoxContainer.new()
	forecast_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	forecast_box.add_theme_constant_override("separation", 6)
	mid_scroll.add_child(forecast_box)

	var right := VBoxContainer.new()
	right.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	right.offset_left = -600.0
	right.offset_right = -8.0
	right.offset_top = 8.0
	right.offset_bottom = -8.0
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(right)
	var log_panel := PanelContainer.new()
	log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(log_panel)
	var log_box := VBoxContainer.new()
	log_panel.add_child(log_box)
	state_label = _plain("")
	state_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_box.add_child(state_label)
	log_scroll = ScrollContainer.new()
	log_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	log_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	log_box.add_child(log_scroll)
	log_label = _plain("")
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_scroll.add_child(log_label)

	var setup_panel := PanelContainer.new()
	right.add_child(setup_panel)
	var setup_box := VBoxContainer.new()
	setup_box.add_theme_constant_override("separation", 2)
	setup_panel.add_child(setup_box)
	var by_key := {}
	var sections: Array[Dictionary] = []
	for g: Array in SETUP_GROUPS:
		var sec := _section(setup_box, String(g[0]), sections.is_empty())   # the first one starts open
		(sec["body"] as VBoxContainer).add_theme_constant_override("separation", 2)
		sections.append(sec)
		for key in g[1]:
			by_key[key] = sec
	_add_class_row(sections[0]["body"])
	for row: Array in SETUP:
		var sec: Dictionary = by_key.get(row[0], sections.back())
		_add_setup_row(sec["body"], row)
	var buttons := HBoxContainer.new()
	setup_box.add_child(buttons)
	play_button = _button(buttons, "Play (F)", play)
	play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(buttons, "Reset (R)", reset).size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# The counter: the shop and the campfire's gear, over the middle of the screen while it is open.
	counter_panel = PanelContainer.new()
	counter_panel.set_anchors_preset(Control.PRESET_CENTER)
	counter_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	counter_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	counter_panel.visible = false
	root.add_child(counter_panel)
	counter_box = VBoxContainer.new()
	counter_panel.add_child(counter_box)

	# The real card, anchored at the foot of the screen as in the game.
	card = CardScene.instantiate()
	shell.add_child(card)


## The class toggles: who is in the party. Event options with a class gate show only for a living member of that line.
func _add_class_row(parent: Control) -> void:
	var line := HBoxContainer.new()
	parent.add_child(line)
	var label := _plain("Party")
	label.custom_minimum_size.x = 190.0
	line.add_child(label)
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(flow)
	for id in PARTY_ORDER:
		var b := Button.new()
		b.text = String(ClassTable.CLASSES[id]["name"])
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.button_pressed = bool(party_on.get(id, false))
		b.toggled.connect(func(on: bool) -> void: _toggle_class(id, on))
		flow.add_child(b)
		class_buttons[id] = b


func _add_setup_row(parent: Control, row: Array) -> void:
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
			_on_choice(String(row[0])))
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


## The theme has no LineEdit look: it borrows the theme's inner panel and ink, as the combat bench does.
func _style_search() -> void:
	var box := search.get_theme_stylebox(&"panel", &"InnerPanel")
	search.add_theme_stylebox_override(&"normal", box)
	search.add_theme_stylebox_override(&"read_only", box)
	search.add_theme_stylebox_override(&"focus", search.get_theme_stylebox(&"focus", &"Button"))
	var ink := search.get_theme_color(&"font_color", &"Label")
	search.add_theme_color_override(&"font_color", ink)
	search.add_theme_color_override(&"caret_color", ink)
	search.add_theme_color_override(&"font_placeholder_color", Color(ink, 0.5))


# --- Debug ----------------------------------------------------------------------------------------------------------------

## Plays the picked entry, always taking the first option, and saves a picture of every card it shows, then quits.
func _shot(path: String) -> void:
	await get_tree().create_timer(0.5).timeout
	play()
	var n := 0
	while playing and n < 8:
		await get_tree().create_timer(0.8).timeout
		card.finish_typing()
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s_%d.png" % [path.get_basename(), n])
		n += 1
		if counter_panel.visible:
			counter_done = true
		elif not last_ids.is_empty():
			card.chosen.emit(last_ids[0])
	get_viewport().get_texture().get_image().save_png(path)
	print("event preview: shot %s" % path)
	get_tree().quit()


## Resolves every event option, pass and fail, on a fresh party each time, then every other interaction's forecast and rules once.
## A member never drops below 1 HP; a forecast block is never empty.
func _test_all() -> void:
	var fails := 0
	var options := 0
	var outcomes := 0
	for ev: Dictionary in Events.EVENTS:
		var dc := Checks.dc_for(_depth())
		for o: Dictionary in ev["options"]:
			options += 1
			var sides: Array = [o["pass"], o["fail"]] if o.has("stat") else [o["plain"]]
			for out: Dictionary in sides:
				_reset_party()
				var before := gold
				var line := _apply(out, _depth(), dc)
				outcomes += 1
				var ok := true
				for m in members:
					if m.current_hp < 1:
						ok = false
				if out.has("gold") and int(out["gold"]) > 0 and gold <= before:
					ok = false
				if (out.has("gold") or out.has("heal") or out.has("hurt") or out.has("item")) and line == "":
					ok = false
				if String(out.get("text", "")) == "":
					ok = false
				if not ok:
					fails += 1
					print("FAIL %s > %s (%s)" % [ev["title"], o["label"], line])
	var others := 0
	for depth_name: String in DEPTH_OF:
		choice["depth"] = depth_name
		_reset_party()
		for i in entries.size():
			var e := entries[i]
			current = i
			others += 1
			var blocks: Array = _blocks(e)
			var ok := not blocks.is_empty()
			for b in blocks:
				if String(b).strip_edges() == "":
					ok = false
			if not ok:
				fails += 1
				print("FAIL forecast %s at %s" % [e["label"], depth_name])
	# The rules that mutate the party: rest, shrine heal, the flask, a trap hit, never below 1 HP and never past max.
	choice["depth"] = "Middle"
	choice["hp"] = "Half"
	_reset_party()
	CampfireLogic.rest(members)
	for m in members:
		if m.current_hp < 1 or m.current_hp > Checks.max_hp(m):
			fails += 1
			print("FAIL rest bounds %s" % Classes.name_of(m))
	for m in members:
		Checks.hurt(m, 5.0)
		if m.current_hp != 1:
			fails += 1
			print("FAIL hurt floor %s" % Classes.name_of(m))
	choice["hp"] = "Full"
	choice["depth"] = "Early"
	current = -1
	_reset_party()
	print("event preview: %d events, %d options, %d outcomes, %d entries checked, FAILS %d" % [Events.EVENTS.size(), options, outcomes, others, fails])
	get_tree().quit(1 if fails > 0 else 0)
