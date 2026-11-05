extends Node
## godot --headless --path . res://scripts/tests/itemization_ui_test.tscn  The equipment window and hotbar on test units, no run and no save.

const Battle = preload("res://scripts/battle/battle.gd")
const CatalogPanel = preload("res://ui/inventory/catalog_panel.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Hotbar = preload("res://ui/hud/hotbar.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const WINDOW_SCENE: PackedScene = preload("res://ui/inventory/equipment_window.tscn")
const S = Equipment.Slot

var failed := 0
var window: Control
var stash: Inventory

func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1

func _ready() -> void:
	window = WINDOW_SCENE.instantiate()
	add_child(window)
	stash = Inventory.new()
	_test_layout()
	_test_hotbar_data()
	await _test_hotbar_nodes()
	_test_battle_moves()
	_test_exploring_moves()
	_test_stash()
	await _test_answers()
	await _test_undo_and_empty_swap()
	_test_wheel()
	await _test_real_battle()
	await _test_preview_fight()
	_test_catalog_panel()
	await _test_shop_screens()
	await _test_counter_blocks_under_window()
	for path: String in ["res://scripts/explore/explore_view.gd", "res://scripts/world/map_top_bar.gd", "res://scripts/run/reward_screen.gd", "res://scripts/run/shop_screen.gd"]:
		_check("the screens that show items compile: %s" % path.get_file(), (load(path) as GDScript).can_instantiate())
	print("FAILS %d" % failed)
	get_tree().quit(1 if failed > 0 else 0)

func _unit() -> Unit:
	var u := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	Classes.apply_to_unit(u, &"fighter")
	u.equipment.try_equip(load("res://data/items/longsword.tres"), S.PRIMARY)
	u.refill_defense()
	return u

func _trinket(item_name := "Plates") -> Item:
	var it := Item.new()
	it.display_name = item_name
	it.item_type = Item.ItemType.MAIN
	it.physical_armor = 4
	return it

func _battle_for(u: Unit) -> Battle:
	var g := Grid.new()
	g.set_tile(Vector2i.ZERO, 0)
	var b := Battle.new(g, [u], RandomNumberGenerator.new())
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	return b

func _worn_drag(item: Item, slot: int) -> Dictionary:
	return {"item": item, "slot": slot}

## Drops what `data` holds on a cell, the way the GUI does.
func _drop(slot: int, data: Dictionary) -> void:
	window.slot_view(slot)._drop_data(Vector2.ZERO, data)

func _test_layout() -> void:
	window.open(_unit(), stash, true)
	var count := func(slots: Array) -> int:
		return slots.filter(func(s: int) -> bool: return window.slot_view(s) != null).size()
	_check("2 weapon slots", count.call(Equipment.WEAPON_SLOTS) == 2 and window.get_node("%WeaponRow").find_children("*", "PanelContainer", false, false).size() == 2)
	_check("6 main slots", count.call(Equipment.MAIN_SLOTS) == 6 and window.get_node("%MainGrid").get_child_count() == 6 and window.get_node("%MainGrid").columns == 3)
	_check("3 backpack slots", count.call(Equipment.BACK_SLOTS) == 3 and window.get_node("%BackRow").get_child_count() == 3)
	_check("no paper doll or bag grid", window.find_child("PaperDoll", true, false) == null and window.find_child("BagGrid", true, false) == null)
	_check("the backpack is dim, the rest is not", window.slot_view(S.BACK_1).dim and not window.slot_view(S.MAIN_1).dim and not window.slot_view(S.PRIMARY).dim)
	_check("stash hidden unless asked for", not window.get_node("%StashPanel").visible)
	window.open(_unit(), stash, true, true)
	_check("stash shown when open", window.get_node("%StashPanel").visible)
	_check("the window with its stash fits the screen", window.get_node("Center").get_combined_minimum_size().x <= 1920.0 and window.get_node("Center").get_combined_minimum_size().y <= 1080.0)
	window.open(_unit(), stash, false, true)
	_check("a preview has no stash", not window.get_node("%StashPanel").visible)
	window.close()

func _test_hotbar_data() -> void:
	var u := _unit()
	u.equipment.try_equip(_trinket(), S.MAIN_2)
	var data := UnitView.hotbar(u, true)
	_check("2 weapon cells", data["weapons"].size() == 2 and int(data["weapons"][0]["slot"]) == S.PRIMARY)
	_check("6 item cells", data["items"].size() == 6 and int(data["items"][1]["slot"]) == S.MAIN_2 and data["items"][1]["has_item"])
	_check("3 backpack cells", data["backpack"].size() == 3 and int(data["backpack"][2]["slot"]) == S.BACK_3 and not data["backpack"][2]["has_item"])
	_check("the old keys are gone", not data.has("hands") and not data.has("armor") and not data.has("jewelry"))
	var keys_ok := true
	for cell: Dictionary in data["weapons"] + data["items"] + data["backpack"]:
		keys_ok = keys_ok and cell.has("slot") and cell.has("has_item") and cell.has("short") and cell.has("icon") and cell.has("tip") and not cell.has("locked")
	_check("cells keep their keys, without locked", keys_ok)

func _test_hotbar_nodes() -> void:
	var bar: Control = Hotbar.new()
	add_child(bar)
	await get_tree().process_frame
	var u := _unit()
	var plates := _trinket()
	u.equipment.try_equip(plates, S.BACK_1)
	bar.show_data(UnitView.hotbar(u, true))
	_check("bar: 2 weapon slots", bar._hand_slots.size() == 2 and bar._hand_slots[0].key == S.PRIMARY)
	_check("bar: 3 by 2 item grid", bar._item_slots.size() == 6 and (bar._item_slots[0].get_parent() as GridContainer).columns == 3)
	_check("bar: 3 dim backpack slots", bar._backpack_slots.size() == 3 and bar._backpack_slots[0].faint and bar._backpack_slots[0].key == S.BACK_1)
	var chosen := [-1]
	bar.gear_chosen.connect(func(slot: int) -> void: chosen[0] = slot)
	bar.set_mode(Hotbar.Mode.READY, true)
	bar._backpack_slots[0].pressed.emit()
	_check("bar: a backpack cell answers its click", chosen[0] == S.BACK_1)
	bar.queue_free()

func _test_battle_moves() -> void:
	var u := _unit()
	var plates := _trinket()
	u.equipment.try_equip(plates, S.MAIN_1)
	var mate := _unit()
	var b := _battle_for(u)
	u.ap = 3.0
	window.set_party([u, mate] as Array[Unit])
	window.set_battle(b)
	window.open(u, stash, true, true)
	_check("stash hidden in battle even if asked", not window.get_node("%StashPanel").visible)
	_drop(S.BACK_1, _worn_drag(plates, S.MAIN_1))
	_check("main to backpack costs 1 AP", is_equal_approx(u.ap, 3.0 - Tuning.AP_ITEM_MOVE_COST) and u.equipment.get_item(S.BACK_1) == plates and u.equipment.get_item(S.MAIN_1) == null)
	window._swap_pressed()
	_check("swap costs 1 AP", is_equal_approx(u.ap, 1.0) and u.equipment.get_item(S.SECONDARY) != null and u.equipment.get_item(S.PRIMARY) == null)
	_drop(S.PRIMARY, _worn_drag(u.equipment.get_item(S.SECONDARY), S.SECONDARY))
	_check("dragging one weapon cell onto the other is the swap", is_equal_approx(u.ap, 0.0) and u.equipment.get_item(S.PRIMARY) != null)
	_drop(S.MAIN_1, _worn_drag(plates, S.BACK_1))
	_check("no AP, no move, and it says why", u.equipment.get_item(S.BACK_1) == plates and window.note().contains("AP"))
	u.ap = 3.0
	var sword: Item = u.equipment.get_item(S.PRIMARY)
	_drop(S.MAIN_1, _worn_drag(sword, S.PRIMARY))
	_check("a bad move costs nothing and says why", is_equal_approx(u.ap, 3.0) and u.equipment.get_item(S.PRIMARY) == sword and window.note().contains("weapon slot"))
	window._chip_drop(Vector2.ZERO, _worn_drag(plates, S.BACK_1), mate)
	_check("moves between units are refused in battle", u.equipment.get_item(S.BACK_1) == plates and mate.equipment.get_item(S.MAIN_1) == null and is_equal_approx(u.ap, 3.0) and window.note().contains("fight"))
	window.close()
	window.open(u, stash, true)
	_drop(S.MAIN_1, _worn_drag(plates, S.BACK_1))
	_check("closing leaves battle mode: the next window is free", is_equal_approx(u.ap, 3.0) and u.equipment.get_item(S.MAIN_1) == plates)
	window.close()
	window.open(u, stash, false)
	_drop(S.BACK_1, _worn_drag(plates, S.MAIN_1))
	window._swap_pressed()
	_check("a preview changes nothing", u.equipment.get_item(S.MAIN_1) == plates and u.equipment.get_item(S.PRIMARY) == sword)
	_check("a preview has no swap button", not window.get_node("%Swap").visible)
	window.close()

func _test_exploring_moves() -> void:
	var u := _unit()
	var mate := _unit()
	u.ap = 2.0
	var plates := _trinket()
	u.equipment.try_equip(plates, S.MAIN_1)
	window.set_party([u, mate] as Array[Unit])
	window.open(u, stash, true, false)
	_check("stash hidden while exploring", not window.get_node("%StashPanel").visible)
	var changed: Array[Unit] = []
	var on_changed := func(who: Unit) -> void: changed.append(who)
	window.equipment_changed.connect(on_changed)
	_drop(S.BACK_2, _worn_drag(plates, S.MAIN_1))
	_check("moves are free", is_equal_approx(u.ap, 2.0) and u.equipment.get_item(S.BACK_2) == plates)
	window._swap_pressed()
	_check("swap is free", is_equal_approx(u.ap, 2.0) and u.equipment.get_item(S.SECONDARY) != null)
	window._swap_pressed()
	changed.clear()
	window._chip_drop(Vector2.ZERO, _worn_drag(plates, S.BACK_2), mate)
	_check("giving to another unit is free", u.equipment.get_item(S.BACK_2) == null and mate.equipment.get_item(S.MAIN_1) == plates)
	_check("both units are reported", changed.has(u) and changed.has(mate))
	for slot in Equipment.MAIN_SLOTS:
		if mate.equipment.get_item(slot) == null:
			mate.equipment.try_equip(_trinket(), slot)
	for slot in Equipment.BACK_SLOTS:
		mate.equipment.try_equip(_trinket(), slot)
	var spare := _trinket("Spare")
	u.equipment.try_equip(spare, S.MAIN_3)
	window._chip_drop(Vector2.ZERO, _worn_drag(spare, S.MAIN_3), mate)
	_check("no free slot on the other unit: refused, not lost", u.equipment.get_item(S.MAIN_3) == spare and window.note().contains("no free slot"))
	for slot in Equipment.BACK_SLOTS:
		u.equipment.try_equip(_trinket(), slot)
	window._quick_move(S.MAIN_3)
	_check("taking off with nowhere to go: refused, not lost", u.equipment.get_item(S.MAIN_3) == spare and window.note().contains("No free"))
	u.equipment.unequip(S.BACK_1)
	window._quick_move(S.MAIN_3)
	_check("taking off goes to the backpack", u.equipment.get_item(S.BACK_1) == spare and u.equipment.get_item(S.MAIN_3) == null)
	window._quick_move(S.BACK_1)
	_check("the backpack's quick move goes to a main slot", u.equipment.get_item(S.BACK_1) == null and Equipment.MAIN_SLOTS.any(func(s: int) -> bool: return u.equipment.get_item(s) == spare))
	window.equipment_changed.disconnect(on_changed)
	window.close()

func _test_stash() -> void:
	var u := _unit()
	var plates := _trinket()
	u.equipment.try_equip(plates, S.MAIN_1)
	var bag := Inventory.new()
	var from_stash := _trinket("Stashed")
	bag.add(from_stash)
	window.open(u, bag, true, true)
	var rows: Array = window.get_node("%StashList").get_children()
	_check("the stash is a plain list of 12", rows.size() == Inventory.SIZE and rows[0].item == from_stash and rows[1].item == null)
	_check("its title counts", window.get_node("%StashTitle").text.contains("1/%d" % Inventory.SIZE))
	window._stash_drop(Vector2.ZERO, _worn_drag(plates, S.MAIN_1))
	_check("drop on the stash takes it off", u.equipment.get_item(S.MAIN_1) == null and bag.items().has(plates) and rows[1].item == plates)
	_drop(S.MAIN_1, {"item": from_stash})
	_check("drop from the stash wears it", u.equipment.get_item(S.MAIN_1) == from_stash and not bag.items().has(from_stash))
	_drop(S.MAIN_1, {"item": plates})
	_check("a full cell swaps with the stash", u.equipment.get_item(S.MAIN_1) == plates and bag.items().has(from_stash) and not bag.items().has(plates))
	for i in Inventory.SIZE - 1:
		bag.add(_trinket("Filler"))
	window._stash_drop(Vector2.ZERO, _worn_drag(plates, S.MAIN_1))
	_check("a full stash refuses and says why", u.equipment.get_item(S.MAIN_1) == plates and window.note().contains("full"))
	var draught := Item.new()
	draught.display_name = "Draught"
	draught.item_type = Item.ItemType.CONSUMABLE
	draught.count = 2
	var more: Item = draught.duplicate()
	u.equipment.try_equip(draught, S.MAIN_3)
	bag.remove(bag.items()[0])
	bag.add(more)
	_drop(S.MAIN_3, {"item": more})
	_check("a stack merges and what is left stays in the stash", draught.count == 3 and bag.items().has(more) and more.count == 1)
	bag.remove(more)
	u.equipment.unequip(S.MAIN_3)
	bag.add(from_stash)
	var barred := _trinket("Barred")
	barred.off_hand_kind = &"tome"
	bag.remove(from_stash)
	bag.add(barred)
	_drop(S.MAIN_2, {"item": barred})
	_check("a class limit refuses and says why", u.equipment.get_item(S.MAIN_2) == null and bag.items().has(barred) and window.note().contains("can't use"))
	var key := Item.new()
	key.display_name = "Iron Key"
	key.item_type = Item.ItemType.KEY
	_check("no keys, no line", not window.get_node("%Keys").visible)
	bag.add(key)
	_check("the key pouch is readable", window.get_node("%Keys").visible and window.get_node("%Keys").text.contains("Iron Key"))
	window.close()
	bag.add(_trinket("Late"))   # the closed window must not be listening

## A walked unit on an open grid, with the walk still able to be taken back.
func _walked(u: Unit) -> Battle:
	var g := Grid.new()
	for x in 4:
		g.set_tile(Vector2i(x, 0), 0)
	var b := Battle.new(g, [u], RandomNumberGenerator.new())
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 3.0
	await b.move_unit(u, Vector2i(1, 0))
	return b

func _test_undo_and_empty_swap() -> void:
	var u := _unit()
	var b: Battle = await _walked(u)
	_check("a plain walk can be taken back", b.can_undo_move())
	var after_walk := u.ap
	_check("swap after a walk is paid", b.swap_weapons(u) and is_equal_approx(u.ap, after_walk - Tuning.AP_SWAP_COST))
	var spent := u.ap
	_check("the walk can't refund a swap", not b.undo_move() and is_equal_approx(u.ap, spent) and u.equipment.get_item(S.SECONDARY) != null and u.cell == Vector2i(1, 0))
	var v := _unit()
	var plates := _trinket()
	v.equipment.try_equip(plates, S.MAIN_1)
	b = await _walked(v)
	after_walk = v.ap
	_check("a move after a walk is paid", b.move_item(v, S.MAIN_1, S.BACK_1) and is_equal_approx(v.ap, after_walk - Tuning.AP_ITEM_MOVE_COST))
	spent = v.ap
	_check("the walk can't refund a move", not b.undo_move() and is_equal_approx(v.ap, spent) and v.equipment.get_item(S.BACK_1) == plates and v.cell == Vector2i(1, 0))
	var w := _unit()
	b = _battle_for(w)
	w.ap = 3.0
	w.equipment.unequip(S.PRIMARY)
	_check("Battle refuses a swap with no weapons", not b.swap_weapons(w) and is_equal_approx(w.ap, 3.0))
	window.set_battle(b)
	window.open(w, stash, true)
	window._swap_pressed()
	_check("the window refuses it and says why", is_equal_approx(w.ap, 3.0) and window.note().contains("No weapon"))
	var sword: Item = load("res://data/items/longsword.tres")
	w.equipment.try_equip(sword, S.SECONDARY)
	window._swap_pressed()
	_check("an empty Primary with a Secondary still swaps", is_equal_approx(w.ap, 2.0) and w.equipment.get_item(S.PRIMARY) == sword and w.equipment.get_item(S.SECONDARY) == null)
	window.close()

## The wheel over a cell is not a click.
func _test_wheel() -> void:
	var u := _unit()
	var plates := _trinket()
	u.equipment.try_equip(plates, S.BACK_1)
	window.open(u, stash, true)
	var cell: Control = window.slot_view(S.BACK_1)
	var heard := [false]
	var on_click := func(_slot: int, _button: int) -> void: heard[0] = true
	cell.clicked.connect(on_click)
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = Vector2(4, 4)
	cell._gui_input(wheel)
	_check("the wheel doesn't click, flash or move a cell", not heard[0] and not cell.is_flashing() and u.equipment.get_item(S.BACK_1) == plates)
	cell.clicked.disconnect(on_click)
	window.close()

## The real scene's wiring: a standalone battle, no run and no save.
func _test_real_battle() -> void:
	var view: Node = load("res://scenes/battle.tscn").instantiate()
	add_child(view)
	var waited := 0.0
	while view.battle == null or view.battle.current == null or view.battle.current.side != Unit.Side.PLAYER or view.battle.state != Battle.State.WAIT_INPUT or view.director.busy or view.hud.state_name() != "ROOT_MENU":
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > 60.0:
			_check("a player turn came up", false)
			return
	var cur: Unit = view.battle.current
	var win: Control = view.equipment_window
	var plates := _trinket()
	for slot in Equipment.MAIN_SLOTS:
		cur.equipment.unequip(slot)
	cur.equipment.try_equip(plates, S.MAIN_1)
	cur.ap = 3.0
	view._open_equipment(cur)
	_check("battle: the current unit can edit, stash hidden", win.visible and win.get_node("%Swap").visible and not win.get_node("%StashPanel").visible)
	win.slot_view(S.BACK_1)._drop_data(Vector2.ZERO, _worn_drag(plates, S.MAIN_1))
	_check("battle: a drag from main to backpack costs 1 AP", is_equal_approx(cur.ap, 2.0) and cur.equipment.get_item(S.BACK_1) == plates)
	var mate: Unit = null
	for u: Unit in view.battle.units:
		if u.side == Unit.Side.PLAYER and u != cur and u.is_alive():
			mate = u
	if mate != null:
		view._open_equipment(mate)
		_check("battle: another of your units is a preview", win.visible and not win.get_node("%Swap").visible and win.note().contains("own turn"))
	win.close()
	view.queue_free()

## The combat test bench still starts a full fight on the new slots.
func _test_preview_fight() -> void:
	var bench: Node = load("res://scenes/run/combat_preview.tscn").instantiate()
	add_child(bench)
	await get_tree().process_frame
	bench.show_fight_setup()
	bench.party_count.clear()
	bench.party_count["fighter"] = 1
	bench.start_fight()
	var waited := 0.0
	while bench.view == null or bench.view.battle == null or bench.view.battle.current == null:
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > 30.0:
			break
	_check("the combat preview starts a fight", bench.view != null and bench.view.battle != null and bench.view.battle.current != null)
	bench.queue_free()

## Motion rule 1: a click changes something on its next frames.
func _test_answers() -> void:
	var u := _unit()
	var plates := _trinket()
	u.equipment.try_equip(plates, S.BACK_1)
	window.open(u, stash, true)
	var cell: Control = window.slot_view(S.BACK_1)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(4, 4)
	cell._gui_input(press)
	_check("a press flashes the cell at once", cell.is_flashing())
	_check("a press alone moves nothing, so a drag can start", u.equipment.get_item(S.BACK_1) == plates)
	var release := press.duplicate()
	release.pressed = false
	cell._gui_input(release)
	_check("the click moves it", u.equipment.get_item(S.BACK_1) == null and u.equipment.get_item(S.MAIN_1) == plates)
	window._swap_pressed()
	_check("the swap button shows on the same frame", window.slot_view(S.SECONDARY).shown_item() != null and window.slot_view(S.PRIMARY).shown_item() == null and window.slot_view(S.PRIMARY).is_flashing())
	await get_tree().create_timer(0.2).timeout
	_check("the flash ends", not cell.is_flashing() and not window.slot_view(S.PRIMARY).is_flashing())
	window.close()

func _test_catalog_panel() -> void:
	var u := _unit()
	var s := Inventory.new()
	var panel: CatalogPanel = CatalogPanel.new()
	add_child(panel)
	var last_light: Item = load("res://data/items/last_light.tres")
	panel.open(ShopLogic.stock(6), u, s, 500, true)
	_check("the catalog panel opens", panel.visible)
	_check("the catalog shows 10 category tabs", panel.tab_count() == 10)
	panel.select(last_light)
	var tree := panel.tree_text()
	_check("an artifact shows what it builds from", tree.contains("Ward Banner") and tree.contains("Mender's Censer") and tree.contains("170"))
	_check("a shop offers buy missing and combine", panel.can_buy_selected())
	var shortsword: Item = load("res://data/items/shortsword.tres")
	panel.select(shortsword)
	_check("a part shows what it builds into", panel.tree_text().contains("Rapier"))
	var bought := [null]
	panel.bought.connect(func(it: Item) -> void: bought[0] = it)
	panel.press_buy()
	_check("buying emits bought and pays", bought[0] != null and panel.gold == 500 - 30)
	panel.select(load("res://data/items/rapier.tres"))
	var combined := [null]
	panel.combined.connect(func(it: Item) -> void: combined[0] = it)
	panel.press_combine()
	_check("combining with the part held emits combined and pays the fee", combined[0] != null and panel.gold == 500 - 30 - 60)
	var sold := [null]
	panel.sold.connect(func(it: Item) -> void: sold[0] = it)
	panel.press_sell(u.equipment.get_item(S.PRIMARY))
	_check("selling emits sold", sold[0] != null and panel.gold > 500 - 90)

	var camp: CatalogPanel = CatalogPanel.new()
	add_child(camp)
	camp.open(ShopLogic.stock(6), _unit(), Inventory.new(), 500, false)
	var any_buy := false
	for it: Item in ShopLogic.stock(6):
		camp.select(it)
		any_buy = any_buy or camp.can_buy_selected() or camp.buy_visible()
	_check("a campfire panel never offers Buy", not any_buy)
	_check("a campfire panel never offers Sell", not camp.sell_visible())
	camp.select(load("res://data/items/rapier.tres"))   # needs a Shortsword, and the test unit holds a Longsword
	_check("a campfire combine refuses missing parts", not camp.can_combine_selected())
	camp.press_combine()
	_check("a refused combine spends nothing", camp.gold == 500)
	panel.queue_free()
	camp.queue_free()

## The real shop and campfire screens build their counter (APPDATA is a throwaway folder; new_run saves nothing).
func _test_shop_screens() -> void:
	for path: String in ["res://scenes/run/shop.tscn", "res://scenes/run/campfire.tscn"]:
		var screen: Control = (load(path) as PackedScene).instantiate()
		add_child(screen)
		await get_tree().process_frame
		var counter = screen.get("counter")
		_check("%s builds its catalog" % path.get_file(), counter != null and counter.panel != null and counter.panel.visible and counter.panel.tab_count() == 10)
		_check("%s offers Buy only at a shop" % path.get_file(), counter != null and counter.panel.sell_visible() == path.contains("shop"))
		screen.queue_free()
		await get_tree().process_frame

## Review fix: the catalog edits party members while the window edits Units copied from them, so the two must never both take input.
func _test_counter_blocks_under_window() -> void:
	var screen: Control = (load("res://scenes/run/shop.tscn") as PackedScene).instantiate()
	add_child(screen)
	await get_tree().process_frame
	var counter = screen.get("counter")
	counter._open_window()
	_check("the catalog can't be used while the gear window is open", not counter.panel.visible or counter.panel.mouse_filter == Control.MOUSE_FILTER_IGNORE and not counter.panel.is_visible_in_tree())
	var window = screen.get_children().filter(func(c: Node) -> bool: return c.has_method("set_battle"))[0]
	window.close()
	_check("the catalog comes back when the window closes", counter.panel.is_visible_in_tree())
	screen.queue_free()
	await get_tree().process_frame
