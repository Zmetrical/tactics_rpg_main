extends SceneTree
## godot --headless --path . -s res://scripts/tests/itemization_test.gd  Expect FAILS 0.
## Item model and equipment slots (docs/inventory/itemization.md). Pure logic, never touches the run save.
const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const ItemPassive = preload("res://scripts/inventory/item_passive.gd")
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
const Catalog = preload("res://scripts/inventory/catalog.gd")
const Crystals = preload("res://scripts/progression/crystals.gd")
const Recipes = preload("res://scripts/inventory/recipes.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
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
	_test_passives()
	_test_ai_items()
	_test_review_fixes()
	_test_recipes()
	_test_shop()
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
	_check("Mail baseline", u.physical_armor == 8 and u.magic_barrier == 3)
	u.ap = 0.0
	_check("no AP, no swap", not battle.swap_weapons(u))
	_check("refused swap changes nothing", u.equipment.get_item(Equipment.Slot.PRIMARY) == sword)
	u.ap = 4.0
	_check("swap costs 1 AP", battle.swap_weapons(u) and is_equal_approx(u.ap, 3.0))
	_check("empty primary after swap is allowed", u.equipment.get_item(Equipment.Slot.PRIMARY) == null)
	u.equipment.try_equip(plates_8, Equipment.Slot.MAIN_1)
	_check("plates add their Armor", u.physical_armor == 16)
	_check("moving out costs 1 AP", battle.move_item(u, Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1) and is_equal_approx(u.ap, 2.0))
	_check("moving out takes it off", u.physical_armor == 8)
	battle.move_item(u, Equipment.Slot.BACK_1, Equipment.Slot.MAIN_1)
	_check("moving back puts it on", u.physical_armor == 16)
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
	u.equipment.try_equip(regen, Equipment.Slot.MAIN_4)
	u.hp = 10
	u.start_turn()
	_check("regen at turn start", u.hp == 13)
	var enemy := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var goblin_data: UnitData = load("res://data/units/goblin.tres")
	for slot in Equipment.ALL_SLOTS:
		enemy.equipment.unequip(slot)
	_check("no class, no baseline", enemy.physical_armor == goblin_data.physical_armor and enemy.magic_barrier == goblin_data.magic_barrier)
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
	u.physical_armor = 0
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
	saver.equipment.try_equip(load("res://data/items/healing_draught.tres").instance(), Equipment.Slot.MAIN_2)
	fallen.hp = 0
	fallen.go_down(3)
	var light := _active(&"rescue", 0, 3)
	light.uses_per_battle = 1
	_give(saver, light)
	_check("rescue can aim at a Down ally", ItemEffects.can_aim(b, saver, light, fallen.cell))
	_check("rescue raises at 25%", b.use_ability(saver, light, fallen.cell) and fallen.hp == 10 and not fallen.is_down())
	_check("an item's rescue leaves the potion alone", saver.equipment.get_item(Equipment.Slot.MAIN_2) != null)

	var doer := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(1, 2))
	b = _arena([doer, mate, _bare(Unit.Side.ENEMY, Vector2i(3, 1))])
	doer.ap = 6.0
	var chalk := _give(doer, _active(&"restore_armor", 8))
	b.use_ability(doer, chalk, doer.cell)
	_check("restore armor gives its amount as Armor Up", doer.defense_buff(true) == 8)
	var ward := _give(doer, _active(&"restore_barrier", 20))
	b.use_ability(doer, ward, doer.cell)
	_check("restore barrier gives Barrier Up", doer.defense_buff(false) == 20)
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
	# Skill keys (owner, 2026-11-19: Q and E turn the camera, so no skill sits on them): weapon block 1 2 over 3 4, skill
	# block A S D F G H over Z X C V B N; the danger view moved from V to W. Each cell shows its key.
	_check("cells show their keys", bar._weapon_slots[0].hotkey == "1" and bar._weapon_slots[3].hotkey == "4" and bar._spell_slots[0].hotkey == "R" and bar._spell_slots[5].hotkey == "O" and bar._spell_slots[6].hotkey == "F" and bar._spell_slots[11].hotkey == "L")
	_check("no skill key turns or tilts the camera (Q, E, W, S) or is another battle key", not (bar.WEAPON_KEYS + bar.SPELL_KEYS).any(func(k: String) -> bool: return k in ["Q", "E", "W", "S", "V", "B", "Z", "X"]))
	var view_src := FileAccess.get_file_as_string("res://scripts/battle/battle_view.gd")   # read, not loaded: it needs RunState
	_check("the danger view is V", view_src.contains("const DANGER_KEY := KEY_V"))
	_check("while aiming a tiered spell, 1 2 3 are its tiers before they are weapon keys", view_src.find("_aim_tier_key(event)") >= 0 and view_src.find("_aim_tier_key(event)") < view_src.find("if hud.handle_input(event):"))
	# Owner, 2026-11-17: the keys sit on a strip above the cells, not inside them, and names keep whole words up to 6 letters.
	# Owner, 2026-11-17 (screenshot): the key sits inside the cell, in a top band with a separator line, the name below it.
	var keyed: HotbarSlot = bar._spell_slots[0]
	_check("a cell's key sits inside its top band", keyed.key_band().position.y == 0.0 and keyed.key_band().size.y <= HotbarSlot.KEY_H + 1 and keyed.hotkey == "R")
	_check("a separator line splits the key from the name", keyed._key_rule != null and keyed._key_rule.visible and keyed._label.offset_top >= HotbarSlot.KEY_H)
	_check("names keep whole words", UnitView._short("Corner Flare") == "CORNER
FLARE" and UnitView._short("Fire Bolt") == "FIRE
BOLT")
	_check("a long word is cut to 6", UnitView._short("Lightning Arc") == "LIGHTN
ARC")
	var fighter := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	fighter.ap = 5.0   # a fresh turn: its actions are affordable
	bar.show_data(UnitView.hotbar(fighter, true))
	var first_usable: HotbarSlot = null
	for s2: HotbarSlot in bar._action_slots:
		if s2.is_usable():
			first_usable = s2
			break
	_check("a unit has a usable action cell to key", first_usable != null)
	if first_usable != null:
		bar.press_hotkey(OS.find_keycode_from_string(first_usable.hotkey))
		_check("its key picks it, like a click", chosen == [first_usable.key])
	chosen.clear()
	var blank: HotbarSlot = null
	for s2: HotbarSlot in bar._action_slots:
		if s2.is_blank():
			blank = s2
			break
	_check("a blank cell's key does nothing", blank == null or (not bar.press_hotkey(OS.find_keycode_from_string(blank.hotkey)) and chosen.is_empty()))
	bar.set_mode(bar.Mode.LOCKED, true)
	_check("a locked bar ignores keys", not bar.press_hotkey(KEY_1) and chosen.is_empty())
	bar.set_mode(bar.Mode.READY, true)
	bar.show_data(UnitView.hotbar(u, true))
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

# --- Passives -------------------------------------------------------------------

func _passive(id: StringName, amount := 0.0, radius := 0, every := 0, max_charges := 0) -> ItemPassive:
	var p := ItemPassive.new()
	p.id = id
	p.amount = amount
	p.radius = radius
	p.every = every
	p.max_charges = max_charges
	return p

func _passive_item(p: ItemPassive) -> Item:
	var it := Item.new()
	it.display_name = "Charm of %s" % p.id
	it.item_type = Item.ItemType.MAIN
	it.passives = [p]
	return it

func _wear(u: Unit, p: ItemPassive) -> Unit:
	u.equipment.try_equip(_passive_item(p))
	return u

func _go_down(u: Unit) -> void:
	u.hp = 0
	u.go_down(3)

## `times` hits of `amount` from attacker on victim; the die forced to land. Fresh AP each time.
func _hit(b: Battle, attacker: Unit, victim: Unit, amount: int, times := 1, face := 15) -> void:
	Rules.forced_d20 = face
	b.current = attacker
	for _i in times:
		attacker.ap = 4.0
		b.use_ability(attacker, _strike(amount), victim.cell)
	Rules.forced_d20 = 0

func _pair(first := Vector2i(1, 1), second := Vector2i(2, 1)) -> Array:
	var a := _bare(Unit.Side.PLAYER, first)
	var v := _bare(Unit.Side.ENEMY, second)
	return [a, v, _arena([a, v, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])]

func _test_passives() -> void:
	var h := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var near := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var far := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var b := _arena([h, near, far, foe])
	_wear(h, _passive(&"aura_hp_regen", 1.0, 2))
	_check("aura reaches 2 tiles", ItemEffects.aura_amount(b, near, &"aura_hp_regen") == 1.0)
	_check("aura stops at 3", ItemEffects.aura_amount(b, far, &"aura_hp_regen") == 0.0)
	_check("a carrier gets its own aura", ItemEffects.aura_amount(b, h, &"aura_hp_regen") == 1.0)
	_check("an ally's aura skips enemies", ItemEffects.aura_amount(b, foe, &"aura_hp_regen") == 0.0)
	var twin := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	b.units.append(twin)
	_wear(twin, _passive(&"aura_hp_regen", 1.0, 2))
	_check("copies don't stack", ItemEffects.aura_amount(b, near, &"aura_hp_regen") == 1.0)
	b.units.erase(twin)
	near.hp = 30
	near.start_turn()
	_check("aura regen lands at turn start", near.hp == 31)
	h.equipment.move(Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1)
	_check("backpacked aura stops", ItemEffects.aura_amount(b, near, &"aura_hp_regen") == 0.0)
	h.equipment.move(Equipment.Slot.BACK_1, Equipment.Slot.MAIN_1)
	_go_down(h)
	_check("a Down carrier's aura stops", ItemEffects.aura_amount(b, near, &"aura_hp_regen") == 0.0)
	h.down_turns = 0
	_check("a dead carrier's aura stops", ItemEffects.aura_amount(b, near, &"aura_hp_regen") == 0.0)
	h.hp = 40

	var worn := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	_wear(worn, _passive(&"lifesteal", 0.2))
	_wear(worn, _passive(&"lifesteal", 0.3))
	_check("two copies: the strongest counts", is_equal_approx(ItemEffects.passive(worn, &"lifesteal").amount, 0.3))
	_check("no such passive", ItemEffects.passive(worn, &"tier_discount") == null)

	var resist := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var ward := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	b = _arena([resist, ward, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	_wear(ward, _passive(&"aura_physical_resist", 15, 2))   # 15 points: half
	_wear(ward, _passive(&"aura_magic_resist", 5, 2))   # 5 points: a quarter
	resist.take_damage(10, Ability.DamageType.PHYSICAL)
	_check("physical aura reduces the hit", resist.hp == 35)
	resist.take_damage(8, Ability.DamageType.MAGICAL)
	_check("magic aura reduces the hit", resist.hp == 29)
	ward.physical_armor = 1000
	_check("resistance stays capped", is_equal_approx(resist.resistance(true), 0.5) and is_equal_approx(ward.resistance(true), Tuning.RESISTANCE_MAX))

	var slowed := _bare(Unit.Side.ENEMY, Vector2i(1, 1))
	var winter := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	var rate := slowed.tiles_per_ap()
	b = _arena([slowed, winter])
	_wear(winter, _passive(&"aura_enemy_slow", 1.0, 2))
	_check("enemies walk 1 fewer tile per AP", is_equal_approx(slowed.tiles_per_ap(), rate - 1.0))
	_check("the carrier's side is not slowed", is_equal_approx(winter.tiles_per_ap(), rate))
	slowed.cell = Vector2i(6, 6)
	_check("the slow ends out of reach", is_equal_approx(slowed.tiles_per_ap(), rate))
	slowed.cell = Vector2i(1, 1)
	slowed.move_range = 1
	_check("the slow never stops a unit dead", slowed.tiles_per_ap() >= 1.0 or is_equal_approx(slowed.tiles_per_ap(), float(1) * Tuning.AP_WALK_PER_MOVE))

	var rows := _pair()
	var attacker: Unit = rows[0]
	var victim: Unit = rows[1]
	b = rows[2]
	_wear(attacker, _passive(&"slow_every_n", 1.0, 0, 3))
	var slow_id: StringName = Tuning.EFFECT_TIER2[Unit.StatusCategory.PHYSICAL]
	_hit(b, attacker, victim, 1, 2)
	_check("two hits don't slow yet", not victim.has_status(slow_id))
	_check("forecast names the third hit", " ".join(Rules.explain(attacker, victim, _strike(1), b.units)).contains("third"))
	_hit(b, attacker, victim, 1, 1, 1)
	_check("a miss doesn't count", not victim.has_status(slow_id))
	_hit(b, attacker, victim, 1)
	_check("every third hit slows", victim.has_status(slow_id))
	victim.statuses.clear()
	_hit(b, attacker, victim, 1, 2)
	_check("the count starts over", not victim.has_status(slow_id))

	rows = _pair()
	attacker = rows[0]
	victim = rows[1]
	b = rows[2]
	_wear(attacker, _passive(&"lifesteal", 0.2))
	attacker.hp = 20
	_hit(b, attacker, victim, 10)
	_check("lifesteal heals 20% of core damage", attacker.hp == 22)
	victim.physical_armor = 1000
	_hit(b, attacker, victim, 10)
	_check("lifesteal: a hit Armor cuts to 1 heals nothing", attacker.hp == 22)
	var magic_strike := _strike(10)
	magic_strike.damage_type = Ability.DamageType.MAGICAL
	Rules.forced_d20 = 15
	attacker.ap = 4.0
	b.use_ability(attacker, magic_strike, victim.cell)
	Rules.forced_d20 = 0
	_check("lifesteal reads physical damage only", attacker.hp == 22)
	var blood := _give(attacker, _active(&"lifesteal_up", 2))
	b.current = attacker
	attacker.ap = 4.0
	b.use_ability(attacker, blood, attacker.cell)
	victim.physical_armor = 0
	attacker.hp = 20
	_hit(b, attacker, victim, 10)
	_check("the active doubles lifesteal", attacker.hp == 24)
	attacker.start_turn()
	attacker.hp = 20
	_hit(b, attacker, victim, 10)
	_check("doubled lifesteal ends on its next turn", attacker.hp == 22)

	var tally := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var caster := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var far_caster := _bare(Unit.Side.ENEMY, Vector2i(7, 7))
	b = _arena([tally, caster, far_caster])
	_wear(tally, _passive(&"charge_on_enemy_skill", 1.0, 3, 0, 6))
	var skill := SkillDef.new()
	skill.skill_id = &"test_skill"
	skill.display_name = "Test Skill"
	for _i in 8:
		b.ability_used.emit(caster, skill, tally.cell)
	_check("charges cap", ItemEffects.charges(tally) == 6)
	tally.item_state.erase(&"charges")
	b.ability_used.emit(far_caster, skill, tally.cell)
	_check("too far: no charge", ItemEffects.charges(tally) == 0)
	b.ability_used.emit(caster, _strike(1), tally.cell)
	_check("a plain attack is no skill", ItemEffects.charges(tally) == 0)
	b.ability_used.emit(tally, skill, tally.cell)
	_check("its own skill gives none", ItemEffects.charges(tally) == 0)
	var tally_active := _give(tally, _active(&"spend_charges", 1, 0, 3))
	_check("no charges, nothing to spend", not ItemEffects.can_aim(b, tally, tally_active, tally.cell))
	b.ability_used.emit(caster, skill, tally.cell)
	b.ability_used.emit(caster, skill, tally.cell)
	b.current = tally
	tally.hp = 30
	b.use_ability(tally, tally_active, tally.cell)
	_check("charges spend per charge", tally.hp == 32 and tally.defense_buff(false) == 2 and ItemEffects.charges(tally) == 0)
	b.ability_used.emit(caster, skill, tally.cell)
	ItemEffects.on_battle_start(tally)
	_check("charges reset each battle", ItemEffects.charges(tally) == 0)
	_check("a tally's cell shows its charges", int(UnitView.hotbar(_tally_two(b, tally, caster, skill), true)["items"][0]["count"]) == 2)

	rows = _pair()
	attacker = rows[0]
	victim = rows[1]
	b = rows[2]
	_wear(victim, _passive(&"first_hit_less", 3.0))
	var first_hits := []
	for _i in 2:
		var hp0 := victim.hp
		_hit(b, attacker, victim, 8)
		first_hits.append(hp0 - victim.hp)
	_check("first hit deals 3 less, then normal", first_hits == [5, 8])
	victim.start_turn()
	var hp1 := victim.hp
	_hit(b, attacker, victim, 8)
	_check("a new round: 3 less again", hp1 - victim.hp == 5)

	rows = _pair()
	attacker = rows[0]
	victim = rows[1]
	b = rows[2]
	_wear(victim, _passive(&"first_hit_no_shred"))
	victim._uncapped_hp = 200
	victim.max_hp = 40
	_hit(b, attacker, victim, 30)
	_check("first hit adds no Shred", victim.armor_shred_stacks == 0 and victim.physical_impact_pool == 0.0)
	victim.hp = 40
	_hit(b, attacker, victim, 30)
	_check("the second hit adds Shred", victim.armor_shred_stacks > 0)

	rows = _pair()
	attacker = rows[0]
	victim = rows[1]
	b = rows[2]
	_wear(attacker, _passive(&"shred_first_hit", 1.0))
	_hit(b, attacker, victim, 1, 2)
	_check("first landed hit each turn adds 1 Shred, once", victim.armor_shred_stacks == 1)
	attacker.start_turn()
	_hit(b, attacker, victim, 1)
	_check("next turn it adds again", victim.armor_shred_stacks == 2)

	rows = _pair()
	attacker = rows[0]
	victim = rows[1]
	b = rows[2]
	_wear(attacker, _passive(&"shred_each_bolt", 1.0))
	_hit(b, attacker, victim, 1, 2)
	_check("each landed bolt adds 1 Shred", victim.armor_shred_stacks == 2)
	var calm := _give(victim, _active(&"still"))
	b.current = victim
	b.use_ability(victim, calm, victim.cell)
	_hit(b, attacker, victim, 1)
	_check("Still stops an item's Shred too", victim.armor_shred_stacks == 2)

	rows = _pair()
	attacker = rows[0]
	victim = rows[1]
	b = rows[2]
	_wear(attacker, _passive(&"resist_down_on_hit", 2, 0, 2, 3))
	var armor0 := victim.resist_points(true)
	_hit(b, attacker, victim, 1)
	_check("a hit lowers Armor by 2", victim.resist_points(true) == armor0 - 2)
	_hit(b, attacker, victim, 1, 5)
	_check("it stops at -6", victim.resist_points(true) == armor0 - 6)
	victim.start_turn()
	victim.start_turn()
	_check("it wears off after 2 turns", victim.resist_points(true) == armor0)

	rows = _pair()
	attacker = rows[0]
	victim = rows[1]
	b = rows[2]
	victim.add_status(Tuning.STATUS_OBSCURED, 2)
	_check("Obscured gives Disadvantage", Rules.get_roll_mode(attacker, victim, _strike(1), b.units) == Rules.Mode.DIS)
	_wear(attacker, _passive(&"ignore_obscured"))
	_check("the passive ignores Obscured", Rules.get_roll_mode(attacker, victim, _strike(1), b.units) == Rules.Mode.NORMAL)
	_check("the forecast drops the Obscured line", not " ".join(Rules.explain(attacker, victim, _strike(1), b.units)).contains("Disadvantage: target Obscured I"))

	var mage := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	_wear(mage, _passive(&"tier_discount", 1.0))
	var tiered := Ability.new()
	tiered.energy_cost = 1
	tiered.ap_cost = 1.0
	mage.battery = [mage.energy_type, mage.energy_type]
	_check("base tier pays in full", mage.energy_cost_of(tiered, 1) == 1)
	_check("first tier-up costs 1 less", mage.energy_cost_of(tiered, 2) == tiered.energy_cost_for_tier(2) - 1)
	mage.spend(tiered, 2)
	_check("the discount is really spent", mage.battery.size() == 2 - (tiered.energy_cost_for_tier(2) - 1))
	_check("only the first each turn", mage.energy_cost_of(tiered, 2) == tiered.energy_cost_for_tier(2))
	mage.start_turn()
	_check("a new turn, a new discount", mage.energy_cost_of(tiered, 2) == tiered.energy_cost_for_tier(2) - 1)

	var walker := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var guard := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	guard.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	b = _arena([walker, guard])
	_check("a walker draws an opportunity attack", b._can_opportunity_attack(guard, walker, Vector2i(1, 1), Vector2i(0, 1)))
	_wear(walker, _passive(&"no_opportunity"))
	_check("the passive draws none", not b._can_opportunity_attack(guard, walker, Vector2i(1, 1), Vector2i(0, 1)))

	var pike := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var runner := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	pike.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	_wear(pike, _passive(&"free_opportunity"))
	b = _arena([runner, pike])
	b.oa_decider = func(_r: Unit, _m: Unit) -> bool: return true
	pike.ap = 0.0
	_check("the first opportunity attack needs no AP", b._can_opportunity_attack(pike, runner, runner.cell, Vector2i(3, 1)))
	b._offer_opportunity_attacks(runner, runner.cell, Vector2i(3, 1))
	_check("it spent none", is_equal_approx(pike.ap, 0.0))
	_check("the second one costs again", not b._can_opportunity_attack(pike, runner, runner.cell, Vector2i(3, 1)))
	pike.start_turn()
	pike.ap = 0.0
	_check("a new round, a free one again", b._can_opportunity_attack(pike, runner, runner.cell, Vector2i(3, 1)))

	var keen := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var keen_foe := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	keen_foe.add_status(&"exposed", 2)
	var keen_strike := _strike(5)
	b = _arena([keen, keen_foe, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	var plain_info := Rules.resolve_attack(b.rng, 15, keen, keen_foe, keen_strike, Rules.Mode.ADV)
	_wear(keen, _passive(&"advantage_damage", 2.0))
	var keen_info := Rules.resolve_attack(b.rng, 15, keen, keen_foe, keen_strike, Rules.Mode.ADV)
	_check("a hit with Advantage deals +2", int(keen_info["damage"]) == int(plain_info["damage"]) + 2)
	_check("no Advantage, no +2", int(Rules.resolve_attack(b.rng, 15, keen, keen_foe, keen_strike, Rules.Mode.NORMAL)["damage"]) == 5)

	var maul := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var shoved := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var mace: Item = load("res://data/items/mace.tres")
	maul.equipment.try_equip(mace, Equipment.Slot.PRIMARY)
	_wear(maul, _passive(&"push_extra", 1.0))
	_wear(maul, _passive(&"bump_damage", 5.0))
	b = _arena([maul, shoved, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	Rules.forced_d20 = 15
	b.use_ability(maul, mace.ability, shoved.cell)
	_check("the maul pushes 2 tiles", shoved.cell == Vector2i(4, 1))
	shoved.cell = Vector2i(7, 1)
	maul.cell = Vector2i(6, 1)
	var bump_before := shoved.hp
	maul.ap = 4.0
	b.use_ability(maul, mace.ability, shoved.cell)
	_check("a bump deals 5", bump_before - shoved.hp >= 5 and shoved.cell == Vector2i(7, 1))
	Rules.forced_d20 = 0

	var bowman := _bare(Unit.Side.PLAYER, Vector2i(0, 0))
	var bow: Item = load("res://data/items/longbow.tres")
	bowman.equipment.try_equip(bow, Equipment.Slot.PRIMARY)
	var reach := bow.ability.range_tiles
	var beyond := Vector2i(reach + 1, 0)
	_check("a bow stops at its range", not Rules.legal_aim(bowman, bow.ability, bowman.cell, beyond))
	_wear(bowman, _passive(&"range_bonus", 1.0))
	_check("+1 maximum range", Rules.legal_aim(bowman, bow.ability, bowman.cell, beyond) and not Rules.legal_aim(bowman, bow.ability, bowman.cell, beyond + Vector2i(1, 0)))
	_check("a skill keeps its own range", not Rules.legal_aim(bowman, _strike(1, reach), bowman.cell, beyond))

	var ash := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var ash_foe := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var staff: Item = load("res://data/items/ember_staff.tres")
	ash.equipment.try_equip(staff, Equipment.Slot.PRIMARY)
	var leaves := _passive(&"spell_leaves_surface")
	leaves.surface = &"fire"
	_wear(ash, leaves)
	b = _arena([ash, ash_foe, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	var distance_ok := Rules.legal_aim(ash, staff.ability, ash.cell, ash_foe.cell)
	if not distance_ok:
		ash_foe.cell = Vector2i(3, 1)
	Rules.forced_d20 = 15
	b.use_ability(ash, staff.ability, ash_foe.cell)
	Rules.forced_d20 = 0
	_check("the basic spell leaves its surface", b.field.surface_at(ash_foe.cell) == &"fire")

	var card_item := _passive_item(_passive(&"aura_hp_regen", 1.0, 2))
	_check("the card states a passive from its numbers", _card_text(card_item).contains("2") and _card_text(card_item).contains("+1 HP"))
	var every_id: Array[StringName] = [&"aura_hp_regen", &"aura_magic_resist", &"aura_physical_resist", &"aura_enemy_slow", &"first_hit_less", &"first_hit_no_shred", &"shred_first_hit", &"shred_each_bolt", &"resist_down_on_hit", &"slow_every_n", &"lifesteal", &"ignore_obscured", &"tier_discount", &"no_opportunity", &"advantage_damage", &"free_opportunity", &"push_extra", &"bump_damage", &"range_bonus", &"spell_leaves_surface", &"charge_on_enemy_skill"]
	var all_said := true
	for id: StringName in every_id:
		all_said = all_said and ItemEffects.passive_text(_passive(id, 1.0, 1, 3, 3)) != ""
	_check("every passive id has a card sentence", all_said)
	var wall := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	_wear(wall, _passive(&"first_hit_less", 3.0))
	var opener := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	_check("the forecast number takes off the first hit", int(load("res://ui/hud/attack_forecast.gd").build(opener, wall, _strike(8), Rules.Mode.NORMAL)["dmg"]) == 5)
	_check("the forecast says so", " ".join(Rules.explain(opener, wall, _strike(8), [opener, wall])).contains("3 less"))

## Two charges on a tally that was just reset.
func _tally_two(b: Battle, tally: Unit, caster: Unit, skill: Ability) -> Unit:
	b.ability_used.emit(caster, skill, tally.cell)
	b.ability_used.emit(caster, skill, tally.cell)
	for slot in Equipment.MAIN_SLOTS:
		if slot != Equipment.Slot.MAIN_1:
			tally.equipment.unequip(slot)
	return tally

# --- The AI and item actives ------------------------------------------------------

func _weak_strike() -> Ability:
	var a := _strike(0)
	a.damage_dice = "1d2"   # the AI looks only at attacks with dice
	return a

func _test_ai_items() -> void:
	var healer := _bare(Unit.Side.ENEMY, Vector2i(1, 1))
	var hurt := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var player := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	var b := _arena([healer, hurt, player])
	healer.abilities.insert(0, _weak_strike())
	var salve := _give(healer, _active(&"heal", 10, 3, 3))
	hurt.hp = 8
	var plan := AiBrain.plan_turn(b, healer)
	_check("the AI heals a low ally over a weak attack", plan["ability"] == salve and plan["aim"] == hurt.cell)
	hurt.hp = hurt.max_hp
	_check("the AI won't heal a full ally", AiBrain.plan_turn(b, healer)["ability"] != salve)

	var calm := _bare(Unit.Side.ENEMY, Vector2i(1, 1))
	var near := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	b = _arena([calm, near])
	calm.abilities.insert(0, _weak_strike())
	var still := _give(calm, _active(&"still", 0, 0, 4))
	_check("no stacks: the AI keeps Still", AiBrain.plan_turn(b, calm)["ability"] != still)
	calm.armor_shred_stacks = 4
	var plan2 := AiBrain.plan_turn(b, calm)
	_check("4 Armor Shred stacks: the AI uses Still", plan2["ability"] == still and plan2["aim"] == plan2["cell"])
	calm.statuses[Tuning.STATUS_STILL] = 1
	_check("already Still: it doesn't use it again", AiBrain.plan_turn(b, calm)["ability"] != still)
	calm.statuses.clear()

	var mender := _bare(Unit.Side.ENEMY, Vector2i(1, 1))
	var wounded := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var other := _bare(Unit.Side.PLAYER, Vector2i(6, 6))
	other.ct = 100
	b = _arena([mender, wounded, other])
	var plate := _give(mender, _active(&"restore_armor", 8, 3))
	wounded.physical_armor = 0
	var plan3 := AiBrain.plan_turn(b, mender)
	_check("the AI restores armor through support scoring", plan3["ability"] == plate)
	_give(mender, _active(&"heal", 10, 3))
	wounded.hp = 8
	wounded.add_defense_buff(true, 8)
	mender.add_defense_buff(true, 8)
	b._run_ai(mender)
	_check("the AI really uses it: the ally is healed", wounded.hp > 8)

# --- Stage 2 review ---------------------------------------------------------------

func _test_review_fixes() -> void:
	# A 1-turn status has to last through the victim's own next turn: start_turn ticks before it acts.
	var rows := _pair()
	var attacker: Unit = rows[0]
	var victim: Unit = rows[1]
	var b: Battle = rows[2]
	_wear(attacker, _passive(&"slow_every_n", 1.0, 0, 1))
	var rate := victim.tiles_per_ap()
	_hit(b, attacker, victim, 1)
	victim.start_turn()
	_check("Slowed 1 turn slows its next turn", is_equal_approx(victim.tiles_per_ap(), rate * 0.5))
	victim.start_turn()
	_check("Slowed 1 turn is over after it", is_equal_approx(victim.tiles_per_ap(), rate))

	var hush := _active(&"silence_save", 1, 4)
	hush.roll = Ability.Roll.SAVE
	var quiet := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var mute := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	mute.prof = -50
	b = _arena([quiet, mute])
	_give(quiet, hush)
	b.use_ability(quiet, hush, mute.cell)
	var spell := Ability.new()
	spell.slot_level = 1
	mute.start_turn()
	_check("Silenced 1 turn silences its next turn", mute.silenced_from(spell))
	mute.start_turn()
	_check("Silenced 1 turn is over after it", not mute.silenced_from(spell))

	# The Advantage line has to read the same units the attack does.
	var sword := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var mark := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var beside := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var longsword: Item = load("res://data/items/longsword.tres")
	sword.equipment.try_equip(longsword, Equipment.Slot.PRIMARY)
	_wear(sword, _passive(&"advantage_damage", 2.0))
	var all := [sword, mark, beside]
	_check("no Advantage: the forecast doesn't promise +2", not " ".join(Rules.explain(sword, mark, longsword.ability, all)).contains("+2 damage"))
	all = [sword, mark]
	_check("real Advantage: the forecast says +2", " ".join(Rules.explain(sword, mark, longsword.ability, all)).contains("+2 damage"))

	# A push that moves and then bumps still slides the unit it moved.
	var pusher := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var shoved := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	b = _arena([pusher, shoved, _bare(Unit.Side.ENEMY, Vector2i(0, 7))])
	pusher.cell = Vector2i(4, 1)
	shoved.cell = Vector2i(6, 1)
	var gale := _give(pusher, _active(&"push", 2, 4))
	var shown := []
	b.action_executed.connect(func(_u: Unit, _a: Ability, _c: Vector2i, results: Array, _t: String) -> void: shown.append_array(results))
	b.use_ability(pusher, gale, shoved.cell)
	_check("moved one tile, then bumped", shoved.cell == Vector2i(7, 1) and shoved.hp == 40 - Tuning.PUSH_BUMP_DAMAGE)
	_check("the row still slides it", shown.size() == 1 and shown[0].get("pushed_from") == Vector2i(6, 1))

	# An index into abilities goes stale when an earlier item's stack empties.
	var drinker := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	drinker.equipment.try_equip(load("res://data/items/health_potion.tres"), Equipment.Slot.MAIN_1)
	var mail := _give(drinker, _active(&"reflect", 30))
	var draught: Ability = drinker.equipment.get_item(Equipment.Slot.MAIN_1).ability
	var ui = load("res://ui/hud/battle_ui.gd").new()
	ui._active = drinker
	ui._aim_id = drinker.abilities.find(draught)
	ui._aim_ability = draught
	_check("the HUD aims what was picked", ui._aimed_ability() == draught)
	drinker.equipment.unequip(Equipment.Slot.MAIN_1)
	_check("the next item is really at that index", drinker.abilities[ui._aim_id] == mail)
	_check("a stack gone: the HUD doesn't aim the next item", ui._aimed_ability() == null)
	ui.free()

	# Only a blow meets the first-hit reduction, not a heal.
	var healer := _bare(Unit.Side.PLAYER, Vector2i(1, 1))
	var shielded := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	_wear(shielded, _passive(&"first_hit_less", 3.0))
	var salve := SkillDef.new()
	salve.heals = true
	salve.roll = Ability.Roll.AUTO
	salve.damage_bonus = 8
	_check("a heal forecast keeps its full number", int(load("res://ui/hud/attack_forecast.gd").build(healer, shielded, salve, Rules.Mode.NORMAL)["dmg"]) == 8)

class Holder extends RefCounted:
	var equipment = preload("res://scripts/inventory/equipment.gd").new()

func _plain(item_name: String, price := 0, type := Item.ItemType.MAIN) -> Item:
	var it := Item.new()
	it.display_name = item_name
	it.item_type = type
	it.price = price
	return it

func _built(item_name: String, parts: Array, combine_gold: int, type := Item.ItemType.MAIN) -> Item:
	var it := _plain(item_name, 0, type)
	for p: Item in parts:
		it.recipe.append(p)
	it.combine_gold = combine_gold
	return it

func _rgive(u, it: Item) -> void:
	_check("gave %s" % it.display_name, u.equipment.try_equip(it).ok)

func _rhas(u, it: Item) -> bool:
	for slot in Equipment.ALL_SLOTS:
		var held: Item = u.equipment.get_item(slot)
		if held != null and Item.same_base(held, it):
			return true
	return false

## Every slot and every stash cell holds something. `parts` go in the first cells a main item can use.
func _fill_all_slots_and_stash(u, s: Inventory, parts: Array) -> void:
	for p: Item in parts:
		u.equipment.try_equip(p)
	for slot in Equipment.ALL_SLOTS:
		if u.equipment.get_item(slot) == null:
			var weapon := Equipment.is_weapon_slot(slot)
			u.equipment.try_equip(_plain("filler %d" % slot, 1, Item.ItemType.WEAPON if weapon else Item.ItemType.MAIN), slot)
	while not s.is_full():
		s.add(_plain("stash filler %d" % s.items().size()))

func _test_recipes() -> void:
	var gauntlet := _plain("Gauntlet", 40)
	var token := _plain("Token", 30)
	var bracer := _built("Bracer", [gauntlet, token], 18)
	var u := Holder.new()
	var s := Inventory.new()
	_check("needs its parts", not Recipes.can_combine(bracer, u, s, 999))
	_check("both parts are missing", Recipes.missing(bracer, u, s).size() == 2)
	_rgive(u, gauntlet)
	s.add(token)
	_check("parts may come from the stash", Recipes.can_combine(bracer, u, s, 18))
	_check("nothing missing now", Recipes.missing(bracer, u, s).is_empty())
	_check("needs the gold", not Recipes.can_combine(bracer, u, s, 17))
	var refused := Recipes.combine(bracer, u, s, 17)
	_check("a refused combine changes nothing", refused == 17 and _rhas(u, gauntlet) and s.items().size() == 1)
	var left := Recipes.combine(bracer, u, s, 50)
	_check("pays only the combine", left == 32 and _rhas(u, bracer))
	_check("parts are gone", not _rhas(u, gauntlet) and s.items().is_empty())
	_check("the result takes the first part's slot", u.equipment.get_item(Equipment.Slot.MAIN_1) != null and u.equipment.get_item(Equipment.Slot.MAIN_1).display_name == "Bracer")

	var u2 := Holder.new()
	var s2 := Inventory.new()
	_fill_all_slots_and_stash(u2, s2, [_plain("Gauntlet", 40), _plain("Token", 30)])
	_check("combining works when everything is full", Recipes.combine(bracer, u2, s2, 18) == 0)
	_check("the full unit now wears it", _rhas(u2, bracer))
	_check("nothing else was lost", s2.items().size() == Inventory.SIZE and u2.equipment.get_item(Equipment.Slot.MAIN_2) == null)

	# All parts in a full stash, every slot full: the stash has room again once they leave.
	var u3 := Holder.new()
	var s3 := Inventory.new()
	s3.add(_plain("Gauntlet", 40))
	s3.add(_plain("Token", 30))
	_fill_all_slots_and_stash(u3, s3, [])
	_check("stash parts free the stash", Recipes.combine(bracer, u3, s3, 18) == 0 and s3.items().any(func(i: Item) -> bool: return i.display_name == "Bracer"))

	# Nothing owned frees nothing: a full unit and a full stash refuse the buy and keep the gold.
	var u4 := Holder.new()
	var s4 := Inventory.new()
	_fill_all_slots_and_stash(u4, s4, [])
	_check("no room and no parts refuses a buy", not Recipes.can_buy_and_combine(bracer, u4, s4, 999) and Recipes.buy_and_combine(bracer, u4, s4, 999) == 999)
	_check("the refused buy left the stash alone", s4.items().size() == Inventory.SIZE)

	# Primary and Secondary stay out of a main item's recipe, but feed a weapon line.
	var blade := _plain("Blade", 30, Item.ItemType.WEAPON)
	var charm := _built("Blade Charm", [blade], 10)
	var great := _built("Great Blade", [blade], 60, Item.ItemType.WEAPON)
	var u5 := Holder.new()
	var s5 := Inventory.new()
	_rgive(u5, _plain("Blade", 30, Item.ItemType.WEAPON))
	_check("a wielded weapon is no part of a main item", not Recipes.can_combine(charm, u5, s5, 99))
	_check("a wielded weapon is a part of its weapon line", Recipes.combine(great, u5, s5, 60) == 0)
	_check("the line's result is wielded", u5.equipment.get_item(Equipment.Slot.PRIMARY) != null and u5.equipment.get_item(Equipment.Slot.PRIMARY).display_name == "Great Blade")
	var u6 := Holder.new()
	u6.equipment.force_place(_plain("Blade", 30, Item.ItemType.WEAPON), Equipment.Slot.BACK_1)
	_check("a backpacked weapon is a part of a main item", Recipes.can_combine(charm, u6, Inventory.new(), 10))

	# A recipe needing two of one thing needs two.
	var pair := _built("Pair", [token, token], 5)
	var u7 := Holder.new()
	var s7 := Inventory.new()
	s7.add(_plain("Token", 30))
	_check("one copy does not fill two parts", Recipes.missing(pair, u7, s7).size() == 1 and not Recipes.can_combine(pair, u7, s7, 99))
	_check("the missing copy costs only itself", Recipes.buy_missing_cost(pair, u7, s7) == 35)

	# Class limits: the result avoids a slot its class bars.
	var u8 := Holder.new()
	u8.equipment.limit_label = "Knight"
	u8.equipment.allowed_off_hand = []
	var shield := _built("Tall Shield", [token], 5)
	shield.off_hand_kind = &"shield"
	u8.equipment.try_equip(_plain("Token", 30))
	var s8 := Inventory.new()
	_check("barred result combines", Recipes.combine(shield, u8, s8, 5) == 0)
	_check("barred result skips Main", not Equipment.MAIN_SLOTS.any(func(slot: int) -> bool: return u8.equipment.get_item(slot) != null))
	_check("barred result lands in the backpack", u8.equipment.get_item(Equipment.Slot.BACK_1) != null)

	# Nested trees use owned parts at every depth.
	var heart := _plain("Heart", 100)
	var plate := _plain("Plate", 60)
	var cloth := _plain("Cloth", 40)
	var coat := _built("Coat", [plate, cloth], 80)
	var gravewarden := _built("Gravewarden", [coat, heart], 120)
	var empty_u := Holder.new()
	var empty_s := Inventory.new()
	_check("nested tree cost", Recipes.buy_missing_cost(gravewarden, empty_u, empty_s) == 400)
	_check("the tree's cost is its total price", gravewarden.total_price() == 400)
	_check("a refused buy spends nothing", Recipes.buy_and_combine(gravewarden, empty_u, empty_s, 399) == 399)
	_check("a refused buy gives nothing", not _rhas(empty_u, gravewarden))
	empty_s.add(_plain("Plate", 60))
	_check("an owned deep part lowers the cost", Recipes.buy_missing_cost(gravewarden, empty_u, empty_s) == 340)
	_check("buy and combine pays the cost", Recipes.buy_and_combine(gravewarden, empty_u, empty_s, 340) == 0)
	_check("the deep part was used", empty_s.items().filter(func(i: Item) -> bool: return i.display_name == "Plate").is_empty())
	_check("the artifact arrived", _rhas(empty_u, gravewarden) or empty_s.items().any(func(i: Item) -> bool: return i.display_name == "Gravewarden"))

	# A stack gives one, and keeps the rest.
	var vial := _plain("Vial", 10, Item.ItemType.CONSUMABLE)
	var brew := _built("Brew", [vial], 5)
	var stack := _plain("Vial", 10, Item.ItemType.CONSUMABLE)
	stack.count = 3
	var u9 := Holder.new()
	u9.equipment.try_equip(stack)
	_check("a stack feeds a recipe", Recipes.combine(brew, u9, Inventory.new(), 5) == 0)
	var left_stack: Item = u9.equipment.get_item(Equipment.Slot.MAIN_1)
	_check("the stack keeps the rest", left_stack != null and left_stack.count == 2 and _rhas(u9, brew))

	# Identity: a duplicate still matches its file; a save keeps that.
	var file_item: Item = load("res://data/items/longsword.tres")
	var copy := file_item.instance()
	_check("an instance is a new object", copy != file_item and copy.resource_path == "")
	_check("an instance matches its base", Item.same_base(copy, file_item) and copy.base_path() == file_item.resource_path)
	_check("an instance of an instance keeps its base", copy.instance().base_path() == file_item.resource_path)
	_check("two files do not match", not Item.same_base(file_item, load("res://data/items/shortsword.tres")))
	DirAccess.make_dir_recursive_absolute("user://itemization_test")
	var saved_path := "user://itemization_test/instance.tres"
	ResourceSaver.save(copy, saved_path)
	var reloaded: Item = ResourceLoader.load(saved_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	_check("a saved instance keeps its base", Item.same_base(reloaded, file_item))
	DirAccess.remove_absolute(saved_path)

	# Catalog
	_check("the catalog lists the files", Catalog.all().has(file_item))
	_check("a file is listed once", Catalog.all().filter(func(i: Item) -> bool: return i == file_item).size() == 1)
	_check("board items are not in the catalog", Catalog.all().all(func(i: Item) -> bool: return not i.resource_path.contains("/board/")))
	_check("builds_into takes a copy", Catalog.builds_into(copy) == Catalog.builds_into(file_item))
	_check("by_category filters", Catalog.by_category(Item.Category.CURSED).all(func(i: Item) -> bool: return i.category == Item.Category.CURSED))
	_check("upgrades have recipes", Catalog.upgrades().all(func(i: Item) -> bool: return not i.recipe.is_empty() and i.category != Item.Category.ARTIFACT))

func _stock_has(stock: Array, file: String) -> bool:
	return stock.any(func(i: Item) -> bool: return i.resource_path.get_file() == file)

func _test_shop() -> void:
	var at5 := ShopLogic.stock(5)
	var at6 := ShopLogic.stock(6)
	_check("depth 5 sells no artifact", not at5.any(func(i: Item) -> bool: return i.category == Item.Category.ARTIFACT))
	_check("depth 6 sells last_light", _stock_has(at6, "last_light.tres"))
	_check("artifacts wait for depth %d" % RunTuning.ARTIFACT_MIN_DEPTH, RunTuning.ARTIFACT_MIN_DEPTH == 6)
	_check("shops sell no cursed item", not at6.any(func(i: Item) -> bool: return i.cursed or i.category == Item.Category.CURSED))
	_check("shops sell no enemy-only item", not _stock_has(at6, "goblin_blade.tres"))
	_check("shops sell basics and consumables", _stock_has(at5, "iron_plates.tres") and _stock_has(at5, "healing_draught.tres"))
	_check("shops sell every upgrade", Catalog.upgrades().all(func(i: Item) -> bool: return at5.has(i)))
	_check("the stock is the same each visit", ShopLogic.stock(5) == at5)

	var u := Holder.new()
	var s := Inventory.new()
	var helm: Item = load("res://data/items/iron_plates.tres")
	var gold := ShopLogic.buy(helm, u, s, 100)
	gold = ShopLogic.buy(helm, u, s, gold)
	_check("basics are unlimited: bought twice", gold == 100 - 2 * helm.price and _rhas(u, helm))
	var helms := 0
	for slot in Equipment.ALL_SLOTS:
		var it: Item = u.equipment.get_item(slot)
		if it != null and Item.same_base(it, helm):
			helms += 1
			_check("a bought item is a copy of its file", it != helm and it.base_path() == helm.resource_path)
	_check("two helms worn", helms == 2)
	_check("the stock keeps it", ShopLogic.stock(5).has(helm))
	_check("too little gold buys nothing", ShopLogic.buy(helm, u, s, helm.price - 1) == helm.price - 1)

	var sixty := _plain("Sixty", 60)
	var fifteen := _plain("Fifteen", 15)
	_check("sell price of 60 is 30", ShopLogic.sell_price(sixty) == 30)
	_check("sell price of 15 is 7", ShopLogic.sell_price(fifteen) == 7)
	s.add(sixty)
	_check("a sale adds gold", ShopLogic.sell(sixty, u, s, 5) == 35)
	_check("a sale removes the item", not s.items().has(sixty))
	var worn: Item = u.equipment.get_item(Equipment.Slot.MAIN_1)
	_check("a worn item sells", ShopLogic.sell(worn, u, s, 0) == ShopLogic.sell_price(helm) and u.equipment.get_item(Equipment.Slot.MAIN_1) == null)
	_check("something not owned does not sell", ShopLogic.sell(_plain("Stranger", 40), u, s, 9) == 9)
	var stack := _plain("Draught", 15, Item.ItemType.CONSUMABLE)
	stack.count = 3
	s.add(stack)
	_check("a stack sells whole", ShopLogic.sell(stack, u, s, 0) == 3 * 7 and not s.items().has(stack))

	var rapier: Item = load("res://data/items/rapier.tres")
	var shortsword: Item = load("res://data/items/shortsword.tres")
	_check("a T2 weapon totals 90", rapier.total_price() == 90 and Recipes.fee(rapier) == 60)
	var fencer := Holder.new()
	fencer.equipment.try_equip(shortsword.instance(), Equipment.Slot.PRIMARY)
	_check("buying an upgrade uses the part held", ShopLogic.buy(rapier, fencer, Inventory.new(), 100) == 40)
	_check("the upgrade is wielded", Item.same_base(fencer.equipment.get_item(Equipment.Slot.PRIMARY), rapier))

	var full := Holder.new()
	var full_s := Inventory.new()
	_fill_all_slots_and_stash(full, full_s, [])
	_check("no room buys nothing", ShopLogic.buy(helm, full, full_s, 100) == 100 and full_s.items().size() == Inventory.SIZE)
