extends RefCounted
## Energy types and who makes which (docs/decisions/combat/2026-11-03-ap-energy-economy.md). A unit's own pips always have its class line's type.
## Consts and lookups only. Battery rules live on Unit, generation and Rupture in Battle.

const Ability = preload("res://scripts/battle/ability.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

enum Type { COMBAT, TECHNIQUE, ARCANE, DIVINE }
## The cost of a skill with no type of its own: any pip pays for it.
const ANY := -1

const NAMES: Array[String] = ["Combat", "Technique", "Arcane", "Divine"]
const LETTERS: Array[String] = ["C", "T", "A", "D"]
const COLORS: Array[Color] = [Color("e03830"), Color("38b840"), Color("3868d8"), Color("f8c820")]

const CLASS_TYPE := {&"fighter": Type.COMBAT, &"knight": Type.COMBAT, &"champion": Type.COMBAT,
		&"scout": Type.TECHNIQUE, &"assassin": Type.TECHNIQUE, &"marksman": Type.TECHNIQUE,
		&"mage": Type.ARCANE, &"battlemage": Type.ARCANE, &"stormcaller": Type.ARCANE,
		&"acolyte": Type.DIVINE, &"druid": Type.DIVINE, &"war_priest": Type.DIVINE}

## Discipline.Branch -> type. Warrior is Combat, Rogue and Ranger are Technique, as the game's branches already sort them.
const BRANCH_TYPE := {Discipline.Branch.COMBAT: Type.COMBAT, Discipline.Branch.TECHNIQUES: Type.TECHNIQUE,
		Discipline.Branch.ARCANE: Type.ARCANE, Discipline.Branch.DIVINE: Type.DIVINE}

## What a unit makes, from its data: a class if it has one, else what it fights with (enemies have no class).
static func of_data(data: Resource) -> int:
	var class_id: Variant = data.get("class_id")
	if class_id != null and CLASS_TYPE.has(class_id):
		return CLASS_TYPE[class_id]
	var kit: Array = []
	kit.append_array(data.get("starting_equipment") if data.get("starting_equipment") != null else [])
	for item: Resource in kit:
		match item.get("weapon_type"):
			Weapons.Type.BOW, Weapons.Type.CROSSBOW, Weapons.Type.DAGGER:
				return Type.TECHNIQUE
			Weapons.Type.STAFF:
				return Type.DIVINE if item.get("school") in [&"verdant", &"tremor"] else Type.ARCANE
	for a: Resource in data.get("abilities"):
		if a.get("damage_type") == Ability.DamageType.MAGICAL:
			return Type.DIVINE if a.get("stat") == Ability.Stat.WIS else Type.ARCANE
	return Type.COMBAT

## The type a skill's first pip has to be, by its discipline's branch. ANY for what has no discipline.
static func of_ability(a: Ability) -> int:
	var discipline: Variant = a.get("discipline")
	if discipline == null or discipline == &"":
		return ANY
	return BRANCH_TYPE[Discipline.branch_of(discipline)]
