extends SceneTree
## godot --headless --path . -s res://scripts/tests/catalog_test.gd  Expect FAILS 0.
## The generated item catalog (tools/make_items.py) against docs/inventory/itemization.md "Catalog". Pure data, never touches the save.

const Catalog = preload("res://scripts/inventory/catalog.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemEffects = preload("res://scripts/battle/item_effects.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const C = Item.Category
const D := "res://data/items/"

## Every upgraded row of the spec: [file, total price].
const PRICES := [
	["warband_bracer", 60], ["skirmisher_band", 60], ["scholars_band", 60], ["ox_hide_cord", 60], ["vigil_band", 60],
	["tally_rod", 70], ["marching_boots", 90], ["ironshod_greaves", 90],
	["menders_censer", 100], ["ward_banner", 130], ["war_standard", 130], ["rally_horn", 140], ["silver_bell", 110], ["veil_cloak", 130],
	["gale_rod", 120], ["hush_censer", 150], ["stillheart_sigil", 180], ["memory_codex", 180], ["sages_lens", 140],
	["cinder_wand", 120], ["frostglass_wand", 120], ["thornroot_wand", 120],
	["bastion_coat", 120], ["spined_mail", 130], ["wardens_shield", 130], ["warded_mantle", 130], ["dodgers_leathers", 120],
	["giants_heart", 160], ["warded_tome", 140],
	["reavers_brand", 140], ["rust_talisman", 150], ["breaker_charm", 150], ["keen_edge", 170], ["hunters_eye", 140],
	["leech_knot", 130], ["ripper_hook", 130],
	["gravewarden_plate", 400], ["last_light", 400], ["the_hollow_thought", 450], ["deserters_boots", 350], ["bloodwake", 400],
	["winters_crown", 400],
]

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_catalog()
	_test_kits()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _test_catalog() -> void:
	var want := {C.CONSUMABLE: 9, C.ATTRIBUTE: 6, C.EQUIPMENT: 11, C.MISC: 11, C.ACCESSORY: 8, C.SUPPORT: 6, C.MAGICAL: 8,
			C.ARMOR: 7, C.WEAPONS: 7, C.ARTIFACT: 6, C.CURSED: 6}
	for c in want:
		var n := Catalog.by_category(c).size()
		_check("category %d holds %d (has %d)" % [c, want[c], n], n == want[c])
	for row: Array in PRICES:
		var path: String = D + row[0] + ".tres"
		var it := load(path) as Item if ResourceLoader.exists(path) else null
		_check("%s totals %d" % [row[0], row[1]], it != null and it.total_price() == row[1])
	_check("12 weapon lines with a T3", _t3().size() == 12)
	_check("T1 30, T2 90, T3 240", _weapon_prices_ok())
	_check("a T3 is built from a T2 and War Pick Head", _t3().all(func(i: Item) -> bool: return i.recipe.size() == 2 and i.recipe.any(func(p: Item) -> bool: return p.display_name == "War Pick Head") and i.recipe.any(func(p: Item) -> bool: return p.is_weapon() and p.tier == 2)))
	_check("a T3 strikes harder than its T2", _t3().all(func(i: Item) -> bool: return _t3_harder(i)))
	_check("there are actives to check", not _actives().is_empty())
	_check("no active costs Energy", _actives().all(func(a) -> bool: return a.energy_cost == 0 and not a.earns_energy))
	_check("cooldowns 2 to 4", _actives().all(func(a) -> bool: return a.uses_per_battle > 0 or a.cooldown_turns in [2, 3, 4]))
	_check("no recipe cycles", _no_cycles())
	_check("no duplicate names", _names_unique())
	_check("no two-slot types remain", Catalog.all().all(func(i) -> bool: return i.item_type in [0, 1, 7, 8]))
	_check("all effect ids are known", _ids_known())
	_check("all cards render", Catalog.all().all(func(i) -> bool: return not ItemText.tooltip(i).is_empty()))
	_check("every sold item has a card line beyond its name", _sold().all(func(i: Item) -> bool: return _says_something(i)))
	_check("cursed items stay out of recipes", Catalog.all().all(func(i: Item) -> bool: return i.recipe.all(func(p: Item) -> bool: return not p.cursed)))
	_check("every recipe part is itself sold", Catalog.all().all(func(i: Item) -> bool: return i.recipe.all(func(p: Item) -> bool: return p.category != C.NONE and p.category != C.CURSED)))
	_check("consumables stack and cost 1 AP", Catalog.by_category(C.CONSUMABLE).all(func(i: Item) -> bool: return i.item_type == Item.ItemType.CONSUMABLE and i.ability != null and is_equal_approx(i.ability.ap_cost, 1.0)))
	_check("throws reach 4 tiles", Catalog.by_category(C.CONSUMABLE).all(func(i: Item) -> bool: return i.ability.item_effect != &"place_surface" or i.ability.range_tiles == 4))
	_check("the Healing Draught heals 10", (load(D + "healing_draught.tres") as Item).ability.effect_amount == 10)
	_check("a shield and a tome keep their kind", (load(D + "round_shield.tres") as Item).off_hand_kind == &"shield" and (load(D + "field_primer.tres") as Item).off_hand_kind == &"tome")
	_check("Goblin Blade stays enemy-only", (load(D + "goblin_blade.tres") as Item).category == C.NONE)

func _sold() -> Array[Item]:
	return Catalog.all().filter(func(i: Item) -> bool: return i.category != C.NONE)

func _says_something(i: Item) -> bool:
	var card := ItemText.tooltip(i)
	return not (card.sections as Array).is_empty() or i.is_weapon()

func _t3() -> Array[Item]:
	return Catalog.by_category(C.WEAPON_LINE).filter(func(i: Item) -> bool: return i.tier == 3)

func _weapon_prices_ok() -> bool:
	for i in Catalog.by_category(C.WEAPON_LINE):
		var want: int = {1: 30, 2: 90, 3: 240}.get(i.tier, -1)
		if i.total_price() != want:
			print("note  %s tier %d totals %d" % [i.display_name, i.tier, i.total_price()])
			return false
	return true

## One die step and +1 damage over the T2 it is built from.
func _t3_harder(i: Item) -> bool:
	var t2: Item = i.recipe.filter(func(p: Item) -> bool: return p.is_weapon())[0]
	var a := i.ability
	var b := t2.ability
	if a == null or b == null:
		return false
	var sa := a.damage_dice.split("d")
	var sb := b.damage_dice.split("d")
	return sa[0] == sb[0] and sa[1].to_int() == sb[1].to_int() + 2 and a.damage_bonus == b.damage_bonus + 1

func _actives() -> Array:
	var out: Array = []
	for i in Catalog.all():
		if i.item_type != Item.ItemType.CONSUMABLE and not i.is_weapon() and i.ability != null and i.ability.item_effect != &"":
			out.append(i.ability)
	return out

func _no_cycles() -> bool:
	for i in Catalog.all():
		if _reaches(i, i, 0):
			return false
	return true

func _reaches(start: Item, at: Item, depth: int) -> bool:
	if depth > 8:
		return true
	for p in at.recipe:
		if p == start or _reaches(start, p, depth + 1):
			return true
	return false

func _names_unique() -> bool:
	var seen := {}
	for i in Catalog.all():
		if seen.has(i.display_name):
			print("note  duplicate name %s" % i.display_name)
			return false
		seen[i.display_name] = true
	return true

func _ids_known() -> bool:
	for i in Catalog.all():
		for p in i.passives:
			if ItemEffects.passive_text(p) == "":
				print("note  unknown passive %s on %s" % [p.id, i.display_name])
				return false
		if i.ability != null and i.ability.item_effect != &"" and ItemEffects.active_text(i.ability).strip_edges() == "":
			print("note  unknown active %s on %s" % [i.ability.item_effect, i.display_name])
			return false
	return true

## The spec's starting kits: [unit file, Primary, basic, consumable, how many].
const KITS := [
	["fighter", "Longsword", "Iron Plates", "Healing Draught", 2],
	["ranger", "Shortbow", "Stout Boots", "Oil Flask", 2],
	["mage", "Quarterstaff", "Field Primer", "Spark Vial", 1],
	["acolyte", "Mace", "Warding Thread", "Healing Draught", 2],
]
const PLAIN := ["goblin", "goblin_archer", "bandit", "deserter", "crossbowman", "hedge_mage", "orc"]
const ELITE := ["knight", "war_priest", "orc_warlord"]
const Equipment = preload("res://scripts/inventory/equipment.gd")

func _worn(unit_file: String) -> Equipment:
	var eq := Equipment.new()
	for it in (load("res://data/units/%s.tres" % unit_file)).starting_equipment:
		eq.try_equip(it)
	return eq

func _test_kits() -> void:
	for row: Array in KITS:
		var eq := _worn(row[0])
		var primary := eq.get_item(Equipment.Slot.PRIMARY)
		_check("%s wields a %s" % [row[0], row[1]], primary != null and primary.display_name == row[1])
		_check("%s's Secondary is empty" % row[0], eq.get_item(Equipment.Slot.SECONDARY) == null)
		var basic := false
		var stack := 0
		var others := 0
		for s in Equipment.MAIN_SLOTS + Equipment.BACK_SLOTS:
			var it := eq.get_item(s)
			if it == null:
				continue
			if it.display_name == row[2]:
				basic = true
			elif it.display_name == row[3]:
				stack += it.count
			else:
				others += 1
		_check("%s carries %s and %s x%d, nothing else" % [row[0], row[2], row[3], row[4]], basic and stack == row[4] and others == 0)
	for f: String in PLAIN:
		var items: Array = (load("res://data/units/%s.tres" % f)).starting_equipment.filter(func(i: Item) -> bool: return not i.is_weapon())
		_check("%s: at most 2 stat items, no active" % f, items.size() <= 2 and items.all(func(i: Item) -> bool: return i.ability == null))
	for f: String in ELITE:
		var actives: Array = (load("res://data/units/%s.tres" % f)).starting_equipment.filter(func(i: Item) -> bool: return not i.is_weapon() and i.ability != null and i.ability.item_effect != &"")
		_check("%s: 1 or 2 actives" % f, actives.size() in [1, 2])
	_check("every unit kit names only sold or line items", _all_units().all(func(u) -> bool: return u.starting_equipment.all(func(i: Item) -> bool: return i.category != C.NONE or i.display_name == "Goblin Blade")))
	_check("every catalog item has an icon", _sold().all(func(i: Item) -> bool: return i.icon != null))

func _all_units() -> Array:
	var out: Array = []
	for f in DirAccess.get_files_at("res://data/units"):
		if f.ends_with(".tres"):
			out.append(load("res://data/units/" + f))
	return out
