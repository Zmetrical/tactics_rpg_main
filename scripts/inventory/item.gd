extends Resource
## One equippable thing. ItemType decides which paper-doll slot it fits;
## Handedness only matters for weapons.

const Ability = preload("res://scripts/battle/ability.gd")

enum ItemType { WEAPON, HEAD, TORSO, LEGS, BRACE, RING, AMULET, CONSUMABLE, KEY }
enum Handedness { ONE_HANDED, TWO_HANDED, OFF_HAND_ONLY }

const TYPE_NAMES: Array[String] = ["Weapon", "Head", "Torso", "Legs", "Brace", "Ring", "Amulet", "Consumable", "Key"]
const HAND_NAMES: Array[String] = ["One-handed", "Two-handed", "Off-hand only"]

@export var display_name: String = ""
@export var item_type: ItemType = ItemType.WEAPON
## Weapons only. OFF_HAND_ONLY is for shields and tomes.
@export var handedness: Handedness = Handedness.ONE_HANDED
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
## Armor pieces only: its weight (Weapons.Armor). A class can wear up to its own armor type.
@export var armor_type: int = 0
## Dice board effect of a CONSUMABLE used on the overworld before a roll (scripts/run/board/dice.gd): &"double_die", &"short_die",
## &"fixed_die", &"lucky_die"; empty = not a dice item. KEY items: the key id a lock asks for (&"iron_key_r1", &"sigil_ridge").
@export var board_effect: StringName = &""
## Cells the item covers in the bag (width, height). Leave at 0, 0 to use the default for its type (see bag_size()).
@export var grid_size: Vector2i = Vector2i.ZERO
## Health pools granted while worn: Physical Armor = physical health, Magic Barrier = magic health.
## Armor gives Physical Armor, magical gear gives Magic Barrier. They add up across all worn gear.
@export_group("Defense")
@export var physical_armor: int = 0
@export var magic_barrier: int = 0

## Numbers this item moves while worn. Every effect fits on a stat line: rule-changing gear is out (docs/decisions/2026-11-02-rewards-and-builds.md).
@export_group("Stats")
@export var move_bonus: int = 0
@export var jump_bonus: int = 0
@export var spd_bonus: int = 0
@export var memory_bonus: int = 0
@export var ac_bonus: int = 0
@export var hp_bonus: int = 0
## Flat bonus damage on everything the wearer does.
@export var damage_flat: int = 0
@export var ap_regen_bonus: float = 0.0
## Charged abilities land this fraction sooner (0.25 = 25% fewer ticks' wait).
@export var charge_bonus: float = 0.0
@export var physical_resist: float = 0.0
@export var magic_resist: float = 0.0
## A labelled trade-off: a big upside and a real cost, always removable, nothing hidden.
@export var cursed: bool = false

## Minimum stat MODS (STR, DEX, CON, INT, WIS) the wearer needs to equip this. 0 = no requirement.
@export_group("Requirements")
@export var req_str: int = 0
@export var req_dex: int = 0
@export var req_con: int = 0
@export var req_int: int = 0
@export var req_wis: int = 0

const STAT_LABELS: Array[String] = ["STR", "DEX", "CON", "INT", "WIS"]

## Required mod per stat, in Ability.Stat order (STR, DEX, CON, INT, WIS).
func requirements() -> Array[int]:
	return [req_str, req_dex, req_con, req_int, req_wis]

## "STR 2, INT 1" for tooltips; empty when the item asks for nothing.
func requirement_summary() -> String:
	var parts: Array[String] = []
	var reqs := requirements()
	for i in reqs.size():
		if reqs[i] > 0:
			parts.append("%s %d" % [STAT_LABELS[i], reqs[i]])
	return ", ".join(parts)

## Bag footprint in cells: grid_size when set, else a default by type (swords tall and thin, armor chunky, rings and consumables one cell).
func bag_size() -> Vector2i:
	if grid_size.x > 0 and grid_size.y > 0:
		return grid_size
	match item_type:
		ItemType.WEAPON:
			match handedness:
				Handedness.TWO_HANDED:
					return Vector2i(2, 4)
				Handedness.OFF_HAND_ONLY:
					return Vector2i(2, 3)
			return Vector2i(1, 3)
		ItemType.HEAD, ItemType.LEGS:
			return Vector2i(2, 2)
		ItemType.TORSO:
			return Vector2i(2, 3)
		ItemType.BRACE:
			return Vector2i(2, 1)
	return Vector2i(1, 1)

func is_weapon() -> bool:
	return item_type == ItemType.WEAPON

func is_two_handed() -> bool:
	return is_weapon() and handedness == Handedness.TWO_HANDED

## "Two-handed weapon", "Ring", ... for tooltips.
func kind_label() -> String:
	if is_weapon():
		return "%s weapon" % HAND_NAMES[handedness]
	return TYPE_NAMES[item_type]

## "Cursed: +4 damage, -2 AC" for tooltips; empty when the item moves none of these.
func stat_summary() -> String:
	var parts: Array[String] = []
	for row: Array in [[move_bonus, "Move"], [jump_bonus, "Jump"], [spd_bonus, "SPD"], [ac_bonus, "AC"], [hp_bonus, "HP"], [memory_bonus, "memory"], [damage_flat, "damage"]]:
		if row[0] != 0:
			parts.append("%+d %s" % [row[0], row[1]])
	if ap_regen_bonus != 0.0:
		parts.append("%+.2f AP regen" % ap_regen_bonus)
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
