extends Control
## After a won fight: gold, the rolled gear (to a member's first free slot, else RunState.bag), and the existing equipment window
## so gear can be changed before the next node. No rules here beyond calling Loot.
## Exploration adds it over the running scene as a popup (live_units set first); it then emits closed and frees itself.

signal closed

const Classes = preload("res://scripts/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const RunUi = preload("res://scripts/run/run_ui.gd")
const Unit = preload("res://scripts/battle/unit.gd")

@onready var gold_label: Label = $Center/Panel/Box/GoldLabel
@onready var cards: VBoxContainer = $Center/Panel/Box/Cards
@onready var equip_button: Button = $Center/Panel/Box/Buttons/EquipButton
@onready var continue_button: Button = $Center/Panel/Box/Buttons/ContinueButton
@onready var window = $EquipmentWindow

## Set before adding it to the tree: makes this a popup over the scene, working on these Units (party order) instead of copies.
var live_units: Array[Unit] = []
var _units: Array[Unit] = []
var _is_boss := false

func _ready() -> void:
	if not RunState.active:
		RunState.new_run(randi())  # scene launched on its own
	var node := RunMap.MapNode.new()  # layer 0 battle, used only when there is no current node
	if RunState.node_for_encounter() != null:
		node = RunState.node_for_encounter()
	_is_boss = node.type == RunMap.NodeType.BOSS
	# The Units come first: a gain goes into their free slots, and the window and the party are kept in step from them.
	if not live_units.is_empty():
		var bg: ColorRect = $Bg
		bg.color = Color(0.0, 0.0, 0.0, 0.45)   # the scene stays in view behind it
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		_units = live_units
	else:
		for member in RunState.party:
			_units.append(_make_unit(member))

	var gold := Loot.gold_for(node, RunState.rng)
	RunState.gold += gold
	gold_label.text = "Gold +%d   (total %d)" % [gold, RunState.gold]

	if _is_boss:   # the boss keeps its bigger reward: everything, no choice
		for i in Loot.rolls_for(node):
			var item := Loot.roll_item(RunState.rng, node.depth())
			cards.add_child(_make_card(item, _take(item)))
	elif Loot.rolls_for(node) > 0:
		_offer(node)

	window.set_party(_units)
	window.unit_requested.connect(_open_unit)
	window.equipment_changed.connect(_sync_unit)
	window.closed.connect(_sync_all)
	equip_button.disabled = _units.is_empty()
	equip_button.pressed.connect(func() -> void: _open_unit(_units[0]))
	continue_button.pressed.connect(_on_continue)

## Take 1 of 3, or skip for a little gold. Continue stays locked until then, so a stray click can't lose a reward.
func _offer(node: RunMap.MapNode) -> void:
	continue_button.disabled = true
	var take_buttons: Array[Button] = []
	var skip := Button.new()
	skip.text = "Skip (+%d gold)" % Loot.skip_gold(node)
	var finish := func() -> void:
		for b in take_buttons:
			b.disabled = true
		skip.disabled = true
		continue_button.disabled = false
	for item: Item in Loot.offer(RunState.rng, node, RunState.party):
		var card := _make_card(item, true, false)
		var box := card.get_child(0)
		var button := Button.new()
		button.text = "Take"
		var note := Label.new()
		button.pressed.connect(func() -> void:
			if _take(item):
				note.text = "Taken"
				finish.call()
			else:
				note.text = "No free slot and the stash is full: free a slot in Equip, then take")
		box.add_child(button)
		box.add_child(note)
		take_buttons.append(button)
		cards.add_child(card)
	skip.pressed.connect(func() -> void:
		RunState.gold += Loot.skip_gold(node)
		gold_label.text = "Gold total %d" % RunState.gold
		finish.call())
	cards.add_child(skip)

func _make_card(item: Item, added: bool, show_bag := true) -> PanelContainer:
	var panel := RunUi.card()
	var box := VBoxContainer.new()
	panel.add_child(box)
	RunUi.label(box, item.display_name, Palette.HP_RED if item.cursed else Palette.INK)
	if not item.stat_summary().is_empty():
		RunUi.label(box, item.stat_summary(), Palette.HP_RED if item.cursed else Palette.ACCENT)
	RunUi.label(box, "Slot: %s" % item.kind_label(), Palette.INK_LIGHT)
	if not item.defense_summary().is_empty():
		RunUi.label(box, item.defense_summary(), Palette.INK_LIGHT)
	if item.ability != null and not item.ability.damage_dice.is_empty():
		RunUi.label(box, "Damage: %s%+d" % [item.ability.damage_dice, item.ability.damage_bonus], Palette.INK_LIGHT)
	if show_bag and added:
		RunUi.label(box, "Taken", Palette.ACCENT)
	elif show_bag:
		RunUi.label(box, "No room: left behind", Palette.HP_RED)
	return panel

## A gain goes to the first member with a free slot, else the stash (Loot.take). The member is synced at once.
func _take(item: Item) -> bool:
	var ok := Loot.take(item, RunState.bag, _units)
	if ok:
		_sync_all()
	return ok

## The window edits Units, so each party member gets one with its HP and worn gear.
func _make_unit(member) -> Unit:
	var u := Unit.new(member.unit_data, Unit.Side.PLAYER, Vector2i.ZERO)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	for slot in Equipment.ALL_SLOTS:
		var worn: Item = member.equipment.get_item(slot)
		if worn != null:
			u.equipment.try_equip(worn, slot)
	u.hp = clampi(member.current_hp, 1, u.max_hp)
	return u

func _open_unit(u: Unit) -> void:
	window.open(u, RunState.bag, true)

## Copies what a Unit wears back into its RunState party member.
func _sync_unit(u: Unit) -> void:
	var i := _units.find(u)
	if i < 0 or not live_units.is_empty():   # a popup's Units are the party's own: the scene syncs them when it closes
		return
	RunState.party[i].equipment = Classes.rebuild_worn(RunState.party[i], u)

func _sync_all() -> void:
	for u in _units:
		_sync_unit(u)

func _on_continue() -> void:
	if not live_units.is_empty():
		close_popup()
		return
	_sync_all()
	RunFlow.go("victory" if _is_boss else "map")

func close_popup() -> void:
	closed.emit()
	queue_free()
