extends SceneTree
## godot --headless --path . -s res://scripts/tests/itemization_test.gd  Expect FAILS 0.
## Item model and equipment slots (docs/inventory/itemization.md). Pure logic, never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const BoardState = preload("res://scripts/board/board_state.gd")
const Crystals = preload("res://scripts/progression/crystals.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_item_model()
	_test_slots()
	_test_battle_slots()
	_test_stash()
	_test_no_rolls()
	_test_actives()
	_test_hotbar_clicks()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _all_items() -> Array:
	var out: Array = []
	for f in DirAccess.get_files_at("res://data/items"):
		if f.ends_with(".tres"):
			out.append(load("res://data/items/" + f))
	return out

func _potion(n: int) -> Item:
	var p: Item = load("res://data/items/health_potion.tres").duplicate()
	p.count = n
	return p

func _stat_item(stat: int, amount: int) -> Item:
	var it := Item.new()
	it.item_type = Item.ItemType.MAIN
	it.display_name = "Stat item"
	match stat:
		Ability.Stat.STR: it.str_bonus = amount
		Ability.Stat.DEX: it.dex_bonus = amount
		Ability.Stat.CON: it.con_bonus = amount
		Ability.Stat.INT: it.int_bonus = amount
		Ability.Stat.WIS: it.wis_bonus = amount
	return it

func _test_item_model() -> void:
	var shield: Item = load("res://data/items/tower_shield.tres")
	_check("shield is a main item", shield.item_type == Item.ItemType.MAIN)
	_check("shield keeps its kind", shield.off_hand_kind == &"shield")
	_check("armor is a main item", (load("res://data/items/iron_helm.tres") as Item).item_type == Item.ItemType.MAIN)
	_check("a greataxe is still a weapon", (load("res://data/items/greataxe.tres") as Item).is_weapon())
	_check("consumables stack to 3", (load("res://data/items/health_potion.tres") as Item).stack_limit() == 3)
	_check("gear doesn't stack", shield.stack_limit() == 1)
	var built := Item.new(); built.combine_gold = 18
	var part := Item.new(); part.price = 30
	built.recipe = [part, part]
	_check("recipe price adds up", built.total_price() == 78)
	_check("every item has a price", _all_items().all(func(i: Item) -> bool: return i.total_price() > 0 or i.item_type == Item.ItemType.KEY))

func _test_slots() -> void:
	var eq := Equipment.new()
	var axe: Item = load("res://data/items/greataxe.tres")
	var shield: Item = load("res://data/items/tower_shield.tres")
	_check("two-hander goes to primary", eq.try_equip(axe).slot == Equipment.Slot.PRIMARY)
	_check("shield goes to main with a two-hander", eq.try_equip(shield).slot == Equipment.Slot.MAIN_1)
	_check("a weapon can't take a main slot", not eq.can_equip(axe, Equipment.Slot.MAIN_2))
	_check("shield counts in main", eq.total_defense(&"physical_armor") == shield.physical_armor)
	eq.move(Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1)
	_check("backpack counts for nothing", eq.total_defense(&"physical_armor") == 0.0)
	var sword: Item = load("res://data/items/longsword.tres")
	eq.try_equip(sword, Equipment.Slot.SECONDARY)
	_check("secondary grants no attack", eq.granted_abilities() == [axe.ability])
	eq.swap_weapons()
	_check("swap makes it active", eq.get_item(Equipment.Slot.PRIMARY) == sword)
	var a := _potion(2); var b := _potion(2)
	eq.try_equip(a, Equipment.Slot.MAIN_2)
	var r := eq.try_equip(b, Equipment.Slot.MAIN_2)
	_check("stacks merge to 3", a.count == 3 and r.displaced.size() == 1 and r.displaced[0].count == 1)
	var cap := Equipment.new()
	for i in 4:
		cap.try_equip(_stat_item(Ability.Stat.STR, 1))
	_check("item stats cap at 3", cap.total_stat_bonus(Ability.Stat.STR) == 3)

## A class unit with no run and no save: wearing only the longsword in Primary.
func _test_unit(class_id: StringName) -> Unit:
	var u := Unit.new(load("res://data/units/%s.tres" % class_id), Unit.Side.PLAYER, Vector2i.ZERO)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	Classes.apply_to_unit(u, class_id)
	u.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	u.refill_defense()
	return u

func _mod_with(u: Unit, item: Item, stat: int) -> int:
	u.equipment.try_equip(item, Equipment.Slot.MAIN_2)
	return u.mods[stat]

func _test_battle_slots() -> void:
	var u := _test_unit(&"fighter")
	var sword: Item = u.equipment.get_item(Equipment.Slot.PRIMARY)
	var g := Grid.new()
	for x in 4:
		for y in 4:
			g.set_tile(Vector2i(x, y), 0)
	var battle := Battle.new(g, [u], RandomNumberGenerator.new())
	battle.current = u
	battle.state = Battle.State.WAIT_INPUT
	var active := Ability.new()
	active.cooldown_turns = 2
	var plates_8 := Item.new()
	plates_8.item_type = Item.ItemType.MAIN
	plates_8.display_name = "Plates"
	plates_8.physical_armor = 8
	plates_8.ability = active
	var str_item := _stat_item(Ability.Stat.STR, 1)
	var base_str := u.mods[Ability.Stat.STR]
	_check("Mail baseline", u.max_physical_armor == 8 and u.max_magic_barrier == 3)
	u.ap = 0.0
	_check("no AP, no swap", not battle.swap_weapons(u))
	_check("refused swap changes nothing", u.equipment.get_item(Equipment.Slot.PRIMARY) == sword)
	u.ap = 4.0
	_check("swap costs 1 AP", battle.swap_weapons(u) and is_equal_approx(u.ap, 3.0))
	_check("empty primary after swap is allowed", u.equipment.get_item(Equipment.Slot.PRIMARY) == null)
	u.equipment.try_equip(plates_8, Equipment.Slot.MAIN_1)
	u.physical_armor = u.max_physical_armor
	_check("plates raise the ceiling", u.max_physical_armor == 16)
	_check("moving out costs 1 AP", battle.move_item(u, Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1) and is_equal_approx(u.ap, 2.0))
	_check("ceiling drops and clamps", u.physical_armor == 8)
	battle.move_item(u, Equipment.Slot.BACK_1, Equipment.Slot.MAIN_1)
	_check("moving back never refills", u.physical_armor == 8 and u.max_physical_armor == 16)
	_check("stat item feeds mods", _mod_with(u, str_item, Ability.Stat.STR) == base_str + 1)
	var twin := _test_unit(&"fighter")
	twin.spend(active)
	var ticks_spent := 0
	while twin.on_cooldown(active):
		twin.start_turn()
		ticks_spent += 1
	var ticks_moved := 0
	while u.on_cooldown(active):
		u.start_turn()
		ticks_moved += 1
	_check("moved active waits as long as a spent one", ticks_moved == ticks_spent and ticks_spent == active.cooldown_turns + 1)
	u.equipment.try_equip(plates_8, Equipment.Slot.MAIN_1)
	u.ap = 0.5
	_check("no AP, no item move", not battle.move_item(u, Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1) and u.equipment.get_item(Equipment.Slot.MAIN_1) == plates_8)
	var ac0 := u.ac
	var ac_item := Item.new()
	ac_item.item_type = Item.ItemType.MAIN
	ac_item.ac_bonus = 1
	u.equipment.try_equip(ac_item, Equipment.Slot.MAIN_3)
	_check("AC item adds AC", u.ac == ac0 + 1)
	var regen := Item.new()
	regen.item_type = Item.ItemType.MAIN
	regen.hp_regen = 3
	regen.armor_regen = 2
	regen.barrier_regen = 1
	u.equipment.try_equip(regen, Equipment.Slot.MAIN_4)
	u.hp = 10
	u.physical_armor = 5
	u.magic_barrier = 0
	u.start_turn()
	_check("regen at turn start", u.hp == 13 and u.physical_armor == 7 and u.magic_barrier == 1)
	u.physical_armor = u.max_physical_armor - 1
	u.start_turn()
	_check("regen stops at the maximum", u.physical_armor == u.max_physical_armor)
	var enemy := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var goblin_data: UnitData = load("res://data/units/goblin.tres")
	for slot in Equipment.ALL_SLOTS:
		enemy.equipment.unequip(slot)
	_check("no class, no baseline", enemy.max_physical_armor == goblin_data.physical_armor and enemy.max_magic_barrier == goblin_data.magic_barrier)
	var foe := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i(1, 0))
	var probe := Ability.new()
	probe.accuracy = 50
	var before := Rules.hit_chance(u, foe, probe)
	var sights := Item.new()
	sights.item_type = Item.ItemType.MAIN
	sights.accuracy_bonus = 10
	sights.crit_range = 1
	u.equipment.try_equip(sights, Equipment.Slot.MAIN_5)
	_check("accuracy feeds hit chance", Rules.hit_chance(u, foe, probe) == before + 10)
	var rng := RandomNumberGenerator.new()
	var cheap := Ability.new()
	cheap.accuracy = 100
	var plain_unit := _test_unit(&"fighter")
	_check("crit range 0: a 19 hits without a crit", Rules.resolve_attack(rng, 19, plain_unit, foe, cheap)["hit"] and not Rules.resolve_attack(rng, 19, plain_unit, foe, cheap)["crit"])
	_check("crit range 1: a 19 crits", Rules.resolve_attack(rng, 19, u, foe, cheap)["crit"])
	var mage_m := BoardActor.Member.new()
	mage_m.unit_data = load("res://data/units/mage.tres")
	mage_m.class_id = &"mage"
	mage_m.current_hp = 10
	_check("Mage can't use a greataxe", not Loot.usable_by(load("res://data/items/greataxe.tres"), [mage_m]))
	_check("Mage can use a staff", Loot.usable_by(load("res://data/items/quarterstaff.tres"), [mage_m]))
	_check("tuning costs", Tuning.AP_SWAP_COST == 1.0 and Tuning.AP_ITEM_MOVE_COST == 1.0)
	_check("pool baseline table", ClassTable.POOL_BASELINE[ClassTable.PLATE] == [14, 2] and ClassTable.POOL_BASELINE[ClassTable.NONE] == [2, 4])


func _gear() -> Item:
	var it := Item.new()
	it.item_type = Item.ItemType.MAIN
	it.display_name = "Gear"
	return it

func _key(id: StringName) -> Item:
	var it := Item.new()
	it.item_type = Item.ItemType.KEY
	it.display_name = "Key"
	it.board_effect = id
	return it

func _check_add(s: Inventory, it: Item) -> void:
	if s.add(it) == null:
		_check("add refused with room left", false)

func _test_stash() -> void:
	var board := BoardState.new()
	var s := Inventory.new()
	for i in 12:
		_check_add(s, _gear())
	_check("13th refused", s.add(_gear()) == null and s.items().size() == 12)
	_check("stash is full", s.is_full())
	_check("keys ignore a full stash", s.add(_key(&"iron_key_r1")) != null and s.has_key(&"iron_key_r1"))
	_check("keys take no stash slot", s.items().size() == 12 and s.keys().size() == 1)
	var entry := {"name": "Aldric", "cell": Vector2i.ZERO, "items": [_gear()]}
	board.crystals[0] = [entry]
	_check("a full stash leaves the crystal holding it", not Crystals.collect(board, 0, entry, s) and entry["items"].size() == 1)
	var first: Item = s.items()[0]
	s.remove(first)
	_check("remove frees a slot", s.items().size() == 11 and not s.is_full())
	_check("then the crystal empties", Crystals.collect(board, 0, entry, s) and not board.crystals.has(0))
	s.remove(s.keys()[0])
	_check("a removed key is gone", not s.has_key(&"iron_key_r1"))
	var t := Inventory.new()
	var a := _potion(2)
	_check("a potion goes in", t.add(a) == a)
	_check("a second potion merges", t.add(_potion(1)) != null and t.items().size() == 1 and a.count == 3)
	_check("overflow takes a new slot", t.add(_potion(2)) != null and t.items().size() == 2 and a.count == 3)
	var u := Inventory.new()
	for i in 11:
		u.add(_gear())
	var p1 := _potion(2)
	u.add(p1)
	_check("a merge-only add works on a full stash", u.is_full() and u.add(_potion(1)) != null and p1.count == 3)
	var v := Inventory.new()
	for i in 10:
		v.add(_gear())
	var p2 := _potion(2)
	v.add(p2)
	v.add(_potion(2))   # 1 merges, 1 takes the last slot
	_check("a split into the last slot works", v.is_full() and p2.count == 3 and v.items().back().count == 1)
	var w := Inventory.new()
	for i in 11:
		w.add(_gear())
	var p3 := _potion(2)
	w.add(p3)
	_check("a split that cannot fit changes nothing", w.is_full() and w.add(_potion(2)) == null and p3.count == 2 and w.items().size() == 12)

func _test_no_rolls() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var fixed := true
	var plain := true
	for i in 200:
		var a := Loot.roll_item(rng, 11, 6)
		var base: Item = load(a.resource_path) if a.resource_path != "" else null
		plain = plain and not a.has_meta("rarity")
		for b in Loot.base_items():
			if b.display_name == a.display_name:
				base = b
		fixed = fixed and base != null and a.hp_bonus == base.hp_bonus and a.ac_bonus == base.ac_bonus and a.physical_armor == base.physical_armor and a.magic_barrier == base.magic_barrier and a.damage_flat == base.damage_flat
		if a.ability != null and base != null and base.ability != null:
			fixed = fixed and a.ability.damage_bonus == base.ability.damage_bonus
	_check("roll_item returns the base item's name and numbers", fixed)
	_check("rolled items carry no rarity", plain)
	var helm: Item = load("res://data/items/iron_helm.tres")
	_check("shop price is the item's price", ShopLogic.price_of(helm) == helm.price and helm.price > 0)

# --- Item actives ---------------------------------------------------------------

## A goblin stripped of gear, with a round number of HP and no armor, on `side`.
func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, 0, 0, 0, 0]
	u._uncapped_hp = 40
	u.max_hp = 40
	u.hp = 40
	u.max_physical_armor = 10
	u.physical_armor = 0
	u.max_magic_barrier = 10
	u.magic_barrier = 0
	u.ap = 4.0
	return u

func _arena(units: Array) -> Battle:
	var g := Grid.new()
	for x in 8:
		for y in 8:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

func _active(effect: StringName, amount := 0, range_tiles := 0, cooldown := 0) -> Ability:
	var a := Ability.new()
	a.display_name = String(effect).capitalize()
	a.item_effect = effect
	a.effect_amount = amount
	a.ap_cost = 1.0
	a.range_tiles = range_tiles
	a.cooldown_turns = cooldown
	a.roll = Ability.Roll.AUTO
	a.earns_energy = false
	return a

func _active_item(a: Ability, consumable := false) -> Item:
	var it := Item.new()
	it.display_name = a.display_name
	it.item_type = Item.ItemType.CONSUMABLE if consumable else Item.ItemType.MAIN
	it.ability = a
	return it

func _give(u: Unit, a: Ability) -> Ability:
	u.equipment.try_equip(_active_item(a))
	return a

## A plain strike with no weapon behind it: `amount` damage, landing on a forced 15.
func _strike(amount: int, range_tiles := 1) -> Ability:
	var a := Ability.new()
	a.display_name = "Strike"
	a.ap_cost = 1.0
	a.range_tiles = range_tiles
	a.damage_bonus = amount
	a.accuracy = 95
	a.roll = Ability.Roll.ATTACK
	return a

func _card_text(item: Item) -> String:
	var out := ""
	for section: Dictionary in ItemText.tooltip(item)["sections"]:
		for line in section["lines"]:
			out += String(line) + " "
	return out

func _test_actives() -> void:
	var raw: Item = load("res://data/items/health_potion.tres")
	_check("the potion carries an active", raw.ability != null and raw.ability.item_effect == &"heal")
	_check("item actives earn no Energy", not raw.ability.earns_energy)
	var u := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, foe])
	u.equipment.try_equip(raw, Equipment.Slot.MAIN_1)
	var held := u.equipment.get_item(Equipment.Slot.MAIN_1)
	_check("a loaded consumable goes in as a copy", held != raw and held.ability == raw.ability)
	held.count = 2
	_check("the file's count stays 1", raw.count == 1)
	_check("an active joins the abilities", u.abilities.has(raw.ability))
	u.hp = 20
	_check("draught is used", b.use_ability(u, held.ability, u.cell))
	_check("draught heals 10", u.hp == 30)
	_check("draught takes 1 AP", is_equal_approx(u.ap, 3.0))
	_check("count drops from 2 to 1", held.count == 1 and raw.count == 1)
	b.use_ability(u, held.ability, u.cell)
	_check("the slot empties at 0", u.equipment.get_item(Equipment.Slot.MAIN_1) == null)
	_check("an emptied stack leaves the abilities", not u.abilities.has(raw.ability))
	u.equipment.try_equip(raw, Equipment.Slot.BACK_1)
	var ap0 := u.ap
	_check("a backpack draught isn't offered", not u.abilities.has(raw.ability))
	_check("a backpack draught can't be used", not b.use_ability(u, raw.ability, u.cell) and is_equal_approx(u.ap, ap0))
	u.equipment.unequip(Equipment.Slot.BACK_1)

	var cd := _give(u, _active(&"heal", 1, 0, 2))
	u.ap = 4.0
	b.use_ability(u, cd, u.cell)
	_check("an active goes on its cooldown", u.cooldown_left(cd) == 3)
	_check("an active earns no pip", u.battery.is_empty() and not u.earned_energy)
	_check("a cooling active refuses", not b.use_ability(u, cd, u.cell))

	var oil := _active(&"place_surface", 0, 4)
	oil.surface = &"oil"
	oil.effect_radius = 1
	_give(u, oil)
	_check("an active aims at an empty tile", ItemEffects.can_aim(b, u, oil, Vector2i(3, 3)))
	_check("out of range refuses", not ItemEffects.can_aim(b, u, oil, Vector2i(7, 7)))
	b.use_ability(u, oil, Vector2i(3, 3))
	_check("surface active lands radius 1", b.field.surface_at(Vector2i(3, 3)) == &"oil" and b.field.surface_at(Vector2i(4, 3)) == &"oil" and b.field.surface_at(Vector2i(5, 3)) == &"")

	var once := _give(u, _active(&"heal", 1))
	once.uses_per_battle = 1
	u.ap = 4.0
	_check("a once-a-battle active works once", b.use_ability(u, once, u.cell))
	_check("a once-a-battle active refuses again", not b.use_ability(u, once, u.cell) and not u.can_use(once))
	ItemEffects.on_battle_start(u)
	_check("a new battle gives the use back and ends cooldowns", u.can_use(once) and not u.on_cooldown(cd))

	var fresh := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	b = _arena([fresh, _bare(Unit.Side.ENEMY, Vector2i(2, 1))])
	var still := _give(fresh, _active(&"still"))
	b.use_ability(fresh, still, fresh.cell)
	var report := fresh.take_damage(30, Ability.DamageType.PHYSICAL)
	_check("still blocks stacks", int(report["stacks_gained"]) == 0 and fresh.armor_shred_stacks == 0 and fresh.physical_impact_pool == 0.0)
	_check("still blocks a bad status", not fresh.add_status(&"exposed", 2) and not fresh.has_status(&"exposed"))
	_check("still lets a good status through", fresh.add_status(&"blessed", 1))
	var stacked := SkillDef.new()
	stacked.consumes_stacks = true
	fresh.armor_shred_stacks = 5
	_check("still blocks a tier landing", b._consume_stacks(stacked, fresh, {}, {}) == 0 and fresh.armor_shred_stacks == 5 and not fresh.has_status(&"stun"))
	fresh.armor_shred_stacks = 0
	fresh.start_turn()
	_check("still ends on its next own turn", not fresh.has_status(Tuning.STATUS_STILL))
	report = fresh.take_damage(30, Ability.DamageType.PHYSICAL)
	_check("stacks come back after still", int(report["stacks_gained"]) > 0)

	var wall := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var melee := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var archer := _bare(Unit.Side.ENEMY, Vector2i(3, 6))
	b = _arena([wall, melee, archer])
	var spikes := _give(wall, _active(&"reflect", 30))
	b.use_ability(wall, spikes, wall.cell)
	Rules.forced_d20 = 15
	b.current = melee
	b.use_ability(melee, _strike(10), wall.cell)
	_check("reflect returns 30% of a melee hit", melee.hp == 37)
	b.current = archer
	b.use_ability(archer, _strike(10, 3), wall.cell)
	_check("reflect ignores a ranged hit", archer.hp == 40)
	wall.start_turn()
	b.current = melee
	var before_melee := melee.hp
	b.use_ability(melee, _strike(10), wall.cell)
	_check("reflect ends on its next own turn", melee.hp == before_melee)
	Rules.forced_d20 = 0

	var runner := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	b = _arena([runner, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	var boots := _give(runner, _active(&"haste_walk", 2))
	var rate := runner.tiles_per_ap()
	b.use_ability(runner, boots, runner.cell)
	_check("haste doubles tiles per AP", is_equal_approx(runner.tiles_per_ap(), rate * 2.0))
	runner.start_turn()
	_check("haste lasts this turn only", is_equal_approx(runner.tiles_per_ap(), rate))

	var horn_user := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var near := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var far := _bare(Unit.Side.PLAYER, Vector2i(5, 5))
	b = _arena([horn_user, near, far, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	var horn := _active(&"rally_ap", 1)
	horn.effect_radius = 2
	_give(horn_user, horn)
	b.use_ability(horn_user, horn, horn_user.cell)
	near.max_ap = 20.0
	near.ap = 1.0
	far.ap = 1.0
	near.start_turn()
	far.start_turn()
	_check("rally gives +1 AP at the next turn start", is_equal_approx(near.ap, 1.0 + Tuning.AP_REGEN + 1.0))
	_check("rally stops at its radius", is_equal_approx(far.ap, 1.0 + Tuning.AP_REGEN))
	near.ap = 1.0
	near.start_turn()
	_check("rally does not repeat", is_equal_approx(near.ap, 1.0 + Tuning.AP_REGEN))
	near.item_state[&"rally_ap"] = 1
	near.ap = near.max_ap
	near.start_turn()
	_check("rally stops at the maximum", is_equal_approx(near.ap, near.max_ap))

	var saver := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var fallen := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	b = _arena([saver, fallen, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	var flask_calls := [0]
	b.rescue_flask = func(_u: Unit, _spend: bool) -> bool:
		flask_calls[0] += 1
		return true
	fallen.hp = 0
	fallen.go_down(3)
	var light := _active(&"rescue", 0, 3)
	light.uses_per_battle = 1
	_give(saver, light)
	_check("rescue can aim at a Down ally", ItemEffects.can_aim(b, saver, light, fallen.cell))
	_check("rescue raises at 25%", b.use_ability(saver, light, fallen.cell) and fallen.hp == 10 and not fallen.is_down())
	_check("rescue leaves the flask alone", flask_calls[0] == 0)

	var doer := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(1, 2))
	b = _arena([doer, mate, _bare(Unit.Side.ENEMY, Vector2i(3, 1))])
	doer.ap = 6.0
	var chalk := _give(doer, _active(&"restore_armor", 8))
	b.use_ability(doer, chalk, doer.cell)
	_check("restore armor adds its amount", doer.physical_armor == 8)
	var ward := _give(doer, _active(&"restore_barrier", 20))
	b.use_ability(doer, ward, doer.cell)
	_check("restore barrier stops at the maximum", doer.magic_barrier == 10)
	var vial := _give(doer, _active(&"gain_pip", 1))
	b.use_ability(doer, vial, doer.cell)
	_check("gain pip adds own Energy", doer.battery == [doer.energy_type] and not doer.earned_energy)
	mate.statuses = {&"exposed": 2, &"wet": 2, &"blessed": 2}
	var salts := _give(doer, _active(&"cleanse", 1, 3))
	b.use_ability(doer, salts, mate.cell)
	_check("cleanse of 1 takes one bad status", mate.statuses.size() == 2 and mate.has_status(&"blessed"))
	var bell := _give(doer, _active(&"cleanse", 0, 3))
	b.use_ability(doer, bell, mate.cell)
	_check("cleanse of 0 takes them all, and only bad ones", mate.statuses.keys() == [&"blessed"])
	var veil := _give(doer, _active(&"obscure", 1, 4))
	b.use_ability(doer, veil, mate.cell)
	_check("obscure lands on an ally", mate.has_status(Tuning.STATUS_OBSCURED))

	var pusher := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var shoved := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var off_line := _bare(Unit.Side.ENEMY, Vector2i(2, 2))
	b = _arena([pusher, shoved, off_line])
	var gale := _give(pusher, _active(&"push", 2, 4))
	_check("push needs a straight line", not ItemEffects.can_aim(b, pusher, gale, off_line.cell))
	b.use_ability(pusher, gale, shoved.cell)
	_check("push moves 2 tiles", shoved.cell == Vector2i(5, 1))
	var edge := _bare(Unit.Side.ENEMY, Vector2i(7, 1))
	b.units.append(edge)
	pusher.cell = Vector2i(4, 1)
	b.use_ability(pusher, gale, edge.cell)
	_check("push into the edge bumps", edge.cell == Vector2i(7, 1) and edge.hp == 40 - Tuning.PUSH_BUMP_DAMAGE)

	var hush := _active(&"silence_save", 1, 4)
	hush.roll = Ability.Roll.SAVE
	var quiet := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var mute := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	mute.prof = -50
	b = _arena([quiet, mute])
	_give(quiet, hush)
	b.use_ability(quiet, hush, mute.cell)
	_check("a failed save means Silenced", mute.has_status(&"silence"))

	var dies := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var thorny := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var other := _bare(Unit.Side.PLAYER, Vector2i(0, 0))
	other.ct = 100
	b = _arena([dies, thorny, other, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	var dies_spikes := _give(thorny, _active(&"reflect", 100))
	b.current = thorny
	b.use_ability(thorny, dies_spikes, thorny.cell)
	b.current = dies
	dies.hp = 1
	var dies_strike := _strike(10)
	dies_strike.damage_dice = "1d1"   # the AI looks only at attacks with dice
	dies.abilities.insert(0, dies_strike)
	Rules.forced_d20 = 15
	b._run_ai(dies)
	Rules.forced_d20 = 0
	_check("an attacker killed by reflect passes its turn", not dies.is_alive() and b.current != dies)

	var carrier := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	carrier.equipment.try_equip(raw, Equipment.Slot.MAIN_2)
	carrier.equipment.get_item(Equipment.Slot.MAIN_2).count = 2
	var bar := UnitView.hotbar(carrier, true)
	var cell: Dictionary = bar["items"][1]
	_check("an item cell knows its active", int(cell["action_id"]) == carrier.abilities.find(raw.ability))
	_check("an item cell shows its stack", int(cell["count"]) == 2)
	_check("the active is not a spell row", not bar["spells"].any(func(r: Dictionary) -> bool: return not r.is_empty() and r["name"] == raw.ability.display_name))
	carrier.spend(_give(carrier, _active(&"heal", 1, 0, 3)))
	var cooling: Dictionary = UnitView.hotbar(carrier, true)["items"][0]
	_check("an item cell shows its cooldown", int(cooling["cooldown"]) == 4 and not bool(cooling["usable"]))
	var potion_card := _card_text(raw)
	_check("the item card states the active", potion_card.contains("Heal") and potion_card.contains("10") and potion_card.contains("1 AP"))
	var spiked_card := _card_text(_active_item(_active(&"reflect", 30, 0, 3)))
	_check("the card says the cooldown and the numbers", spiked_card.contains("3 turns") and spiked_card.contains("30%"))
	var explain := Rules.explain(carrier, carrier, raw.ability, [carrier])
	_check("the forecast states what it does", " ".join(explain).contains("10"))
	_check("the forecast promises no Energy", not " ".join(explain).contains("Energy"))

	var hurt := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	hurt.equipment.try_equip(raw, Equipment.Slot.MAIN_1)
	hurt.equipment.try_equip(raw, Equipment.Slot.BACK_1)
	hurt.equipment.try_equip(_active_item(_active(&"reflect", 30)), Equipment.Slot.MAIN_2)
	hurt.hp = 35
	_check("a draught is free while exploring", ItemEffects.use_exploring(hurt, Equipment.Slot.MAIN_1) and hurt.hp == 40 and is_equal_approx(hurt.ap, 4.0))
	_check("it empties the stack at 0", hurt.equipment.get_item(Equipment.Slot.MAIN_1) == null)
	hurt.hp = 30
	_check("a backpack draught doesn't work while exploring", not ItemEffects.use_exploring(hurt, Equipment.Slot.BACK_1) and hurt.hp == 30)
	_check("other actives don't work while exploring", not ItemEffects.use_exploring(hurt, Equipment.Slot.MAIN_2))
	hurt.hp = 40
	hurt.equipment.try_equip(raw, Equipment.Slot.MAIN_3)
	_check("a draught at full HP is not wasted", not ItemEffects.use_exploring(hurt, Equipment.Slot.MAIN_3) and hurt.equipment.get_item(Equipment.Slot.MAIN_3) != null)

func _test_hotbar_clicks() -> void:
	var u := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	u.equipment.try_equip(load("res://data/items/health_potion.tres"), Equipment.Slot.MAIN_1)
	u.equipment.try_equip(_active_item(_active(&"reflect", 30, 0, 3)), Equipment.Slot.MAIN_2)
	u.equipment.try_equip(load("res://data/items/iron_helm.tres"), Equipment.Slot.MAIN_3)
	var bar: VBoxContainer = load("res://ui/hud/hotbar.gd").new()
	bar._ready()   # no tree is needed to build it and click it
	var chosen := []
	var gear := []
	var swaps := []
	bar.ability_chosen.connect(func(id: int) -> void: chosen.append(id))
	bar.gear_chosen.connect(func(slot: int) -> void: gear.append(slot))
	bar.swap_requested.connect(func() -> void: swaps.append(true))
	bar.show_data(UnitView.hotbar(u, true))
	bar.set_mode(bar.Mode.READY, true)
	var draught_id: int = u.abilities.find(u.equipment.get_item(Equipment.Slot.MAIN_1).ability)
	bar._on_gear_picked(Equipment.Slot.MAIN_1)
	_check("clicking an active's cell aims it", chosen == [draught_id] and gear.is_empty())
	bar._on_gear_picked(Equipment.Slot.MAIN_3)
	_check("clicking a plain item opens the window", gear == [Equipment.Slot.MAIN_3])
	gear.clear()
	bar._on_gear_picked(Equipment.Slot.SECONDARY)
	_check("an empty Secondary opens the window, it doesn't swap", gear == [Equipment.Slot.SECONDARY] and swaps.is_empty())
	gear.clear()
	u.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.SECONDARY)
	bar.show_data(UnitView.hotbar(u, true))
	bar._on_gear_picked(Equipment.Slot.SECONDARY)
	_check("clicking a held Secondary asks to swap", swaps.size() == 1 and gear.is_empty())
	chosen.clear()
	bar.set_mode(bar.Mode.AIMING, true)
	bar._on_gear_picked(Equipment.Slot.MAIN_1)
	bar._on_gear_picked(Equipment.Slot.MAIN_3)
	bar._on_gear_picked(Equipment.Slot.SECONDARY)
	_check("while aiming, only an active's cell answers", chosen == [draught_id] and gear.is_empty() and swaps.size() == 1)
	_check("the cell of the aimed active is marked", _aim_marks(bar, draught_id))
	bar.set_mode(bar.Mode.LOCKED, false)
	chosen.clear()
	bar._on_gear_picked(Equipment.Slot.MAIN_1)
	_check("a locked bar ignores it", chosen.is_empty())
	var spiked: Ability = u.equipment.get_item(Equipment.Slot.MAIN_2).ability
	u.spend(spiked)
	bar.show_data(UnitView.hotbar(u, true))
	bar.set_mode(bar.Mode.READY, true)
	bar._on_gear_picked(Equipment.Slot.MAIN_2)
	_check("a cooling active doesn't aim", chosen.is_empty())
	_check("a stack shows its count", bar._item_slots[0]._cost.text == "" and _stack_label(u, bar) == "x2")
	bar.free()

func _aim_marks(bar: VBoxContainer, id: int) -> bool:
	bar.set_aiming(id)
	return bar._item_slots[0]._aiming

func _stack_label(u: Unit, bar: VBoxContainer) -> String:
	u.equipment.get_item(Equipment.Slot.MAIN_1).count = 2
	bar.show_data(UnitView.hotbar(u, true))
	return bar._item_slots[0]._cost.text
