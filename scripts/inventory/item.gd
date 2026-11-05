extends Resource
## One equippable thing. ItemType decides where it fits: weapons go in Primary, Secondary or the backpack;
## main items (armor, shields, trinkets) and consumables go in Main or the backpack.

const Ability = preload("res://scripts/battle/ability.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemPassive = preload("res://scripts/inventory/item_passive.gd")

enum ItemType { WEAPON = 0, MAIN = 1, CONSUMABLE = 7, KEY = 8 }
## Shop and recipe grouping (docs/inventory/itemization.md).
enum Category { NONE, CONSUMABLE, ATTRIBUTE, EQUIPMENT, MISC, ACCESSORY, SUPPORT, MAGICAL, ARMOR, WEAPONS, ARTIFACT, CURSED, WEAPON_LINE }

## Consumables stack up to this many in one slot.
const CONSUMABLE_STACK := 3

const TYPE_NAMES: Dictionary = {0: "Weapon", 1: "Item", 7: "Consumable", 8: "Key"}

@export var display_name: String = ""
@export var item_type: ItemType = ItemType.WEAPON
@export var icon: Texture2D
## The attack a weapon grants its wearer (same Ability type the battle code already uses).
@export var ability: Ability
@export_multiline var description: String = ""
## Weapons only: the family (Weapons.Type), which sets its matchup and Advantage condition.
@export var weapon_type: int = 0
## Staffs only: the school (&"torrent", ...), which sets the status that gives it Advantage (Weapons.SCHOOL_STATUS).
@export var school: StringName = &""
## Off-hand items only: what kind it is (&"shield", &"tome"), which decides the classes that can hold it.
@export var off_hand_kind: StringName = &""
## Dice board effect of a CONSUMABLE used on the overworld before a roll (scripts/board/dice.gd): &"double_die", &"short_die",
## &"fixed_die", &"lucky_die"; empty = not a dice item. KEY items: the key id a lock asks for (&"iron_key_r1", &"sigil_ridge").
@export var board_effect: StringName = &""
@export var category: int = Category.NONE
@export var tier: int = 0
## Gold cost on its own. total_price() adds the recipe parts and combine_gold.
@export var price: int = 0
## Parts this item is built from.
@export var recipe: Array[Item] = []
@export var combine_gold: int = 0
## Stack size of this held item (consumables only; see stack_limit()).
@export var count: int = 1
## Health pools granted while worn: Physical Armor = physical health, Magic Barrier = magic health.
## Armor gives Physical Armor, magical gear gives Magic Barrier. They add up across all worn gear.
@export_group("Defense")
@export var physical_armor: int = 0
@export var magic_barrier: int = 0

## Numbers this item moves while worn. Every effect fits on a stat line: rule-changing gear is out (docs/decisions/party/2026-11-02-rewards-and-builds.md).
@export_group("Stats")
@export var move_bonus: int = 0
@export var jump_bonus: int = 0
@export var spd_bonus: int = 0
@export var memory_bonus: int = 0
@export var ac_bonus: int = 0
@export var hp_bonus: int = 0
## Flat bonus damage on everything the wearer does.
@export var damage_flat: int = 0
@export var ap_max_bonus: float = 0.0
## Charged abilities land this fraction sooner (0.25 = 25% fewer ticks' wait).
@export var charge_bonus: float = 0.0
@export var physical_resist: float = 0.0
@export var magic_resist: float = 0.0
## A labelled trade-off: a big upside and a real cost, always removable, nothing hidden.
@export var cursed: bool = false
@export var str_bonus: int = 0
@export var dex_bonus: int = 0
@export var con_bonus: int = 0
@export var int_bonus: int = 0
@export var wis_bonus: int = 0
@export var accuracy_bonus: int = 0
@export var crit_range: int = 0
@export var hp_regen: int = 0
@export var armor_regen: int = 0
@export var barrier_regen: int = 0
## Effects that aren't a number on a stat line. On while the item is in Primary or Main.
@export var passives: Array[ItemPassive] = []

const STAT_LABELS: Array[String] = ["STR", "DEX", "CON", "INT", "WIS"]

## Stat bonuses in Ability.Stat order (STR, DEX, CON, INT, WIS).
func stat_bonuses() -> Array[int]:
	return [str_bonus, dex_bonus, con_bonus, int_bonus, wis_bonus]

## How many of this item fit in one slot.
func stack_limit() -> int:
	return CONSUMABLE_STACK if item_type == ItemType.CONSUMABLE else 1

## Own price plus every recipe part's total price plus the combine fee.
func total_price() -> int:
	var total := price + combine_gold
	for part in recipe:
		if part != null:
			total += part.total_price()
	return total

func is_weapon() -> bool:
	return item_type == ItemType.WEAPON

## A copy to hand a player, so a stack's count never changes the file. It remembers its file, which is how recipes know it.
func instance() -> Item:
	var copy: Item = duplicate()
	copy.set_meta(&"base_path", base_path())
	return copy

## The data/items file this came from; "" when it has none (made in code, or a copy saved before instance() existed).
func base_path() -> String:
	var path: String = get_meta(&"base_path", "")
	if path == "" and resource_path.begins_with("res://"):
		path = resource_path
	return path

## Are these the same item? By file when both know theirs, else by name.
static func same_base(a: Item, b: Item) -> bool:
	if a.base_path() != "" and b.base_path() != "":
		return a.base_path() == b.base_path()
	return a.display_name == b.display_name

## Can a save store just this item's res:// path? Not when it holds a stack: the file's count is 1, so the path would lose it.
func saves_by_path() -> bool:
	return resource_path.begins_with("res://") and not resource_path.contains("::") and count == 1

## "Weapon", "Item", ... for tooltips.
func kind_label() -> String:
	return TYPE_NAMES.get(int(item_type), "Item")

## "Cursed: +4 damage, -2 AC" for tooltips; empty when the item moves none of these.
func stat_summary() -> String:
	var parts: Array[String] = []
	for row: Array in [[move_bonus, "Move"], [jump_bonus, "Jump"], [spd_bonus, "SPD"], [ac_bonus, "AC"], [hp_bonus, "HP"], [memory_bonus, "memory"], [damage_flat, "damage"]]:
		if row[0] != 0:
			parts.append("%+d %s" % [row[0], row[1]])
	var stats := stat_bonuses()
	for i in stats.size():
		if stats[i] != 0:
			parts.append("%+d %s" % [stats[i], STAT_LABELS[i]])
	for row: Array in [[accuracy_bonus, "accuracy"], [crit_range, "crit range"], [hp_regen, "HP regen"], [armor_regen, "armor regen"], [barrier_regen, "barrier regen"]]:
		if row[0] != 0:
			parts.append("%+d %s" % [row[0], row[1]])
	if ap_max_bonus != 0.0:
		parts.append("%+d max AP" % roundi(ap_max_bonus))
	if charge_bonus != 0.0:
		parts.append("%+d%% charge speed" % roundi(charge_bonus * 100.0))
	if physical_resist != 0.0:
		parts.append("%+d%% physical resist" % roundi(physical_resist * 100.0))
	if magic_resist != 0.0:
		parts.append("%+d%% magic resist" % roundi(magic_resist * 100.0))
	var text := ", ".join(parts)
	return "Cursed: " + text if cursed else text

## "+8 Physical Armor" for tooltips; empty when the item grants no defense.
func defense_summary() -> String:
	var parts: Array[String] = []
	if physical_armor != 0:
		parts.append("%+d Physical Armor" % physical_armor)
	if magic_barrier != 0:
		parts.append("%+d Magic Barrier" % magic_barrier)
	return ", ".join(parts)
