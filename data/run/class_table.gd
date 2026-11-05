extends RefCounted
## The 12 classes (docs/decisions/combat/2026-11-02-weapons-and-classes.md). Consts only. Promoted classes list every weapon, base ones included.
## off_hand: which Item.off_hand_kind the class can hold.
const Weapons = preload("res://scripts/battle/weapons.gd")
const SWORD := Weapons.Type.SWORD
const SPEAR := Weapons.Type.SPEAR
const AXE := Weapons.Type.AXE
const MACE := Weapons.Type.MACE
const BOW := Weapons.Type.BOW
const CROSSBOW := Weapons.Type.CROSSBOW
const DAGGER := Weapons.Type.DAGGER
const STAFF := Weapons.Type.STAFF
const NONE := Weapons.Armor.UNARMORED
const MAIL := Weapons.Armor.MAIL
const PLATE := Weapons.Armor.PLATE

## Armor and barrier a class starts with before any item, by armor type: [armor, barrier]. Class units only; enemies keep their UnitData pools.
const POOL_BASELINE := {NONE: [2, 4], MAIL: [8, 3], PLATE: [14, 2]}

const CLASSES := {
	&"fighter": {"name": "Fighter", "armor": MAIL, "weapons": [SWORD, SPEAR], "disciplines": [&"warrior"], "move": 4,
		"promotes_to": [&"knight", &"champion"], "off_hand": [&"shield"]},
	&"knight": {"name": "Knight", "armor": PLATE, "weapons": [SWORD, SPEAR, MACE], "disciplines": [&"warrior"], "move": 3,
		"promotes_to": [], "off_hand": [&"shield"]},
	&"champion": {"name": "Champion", "armor": MAIL, "weapons": [SWORD, SPEAR, AXE], "disciplines": [&"warrior"], "move": 5,
		"promotes_to": [], "off_hand": [&"shield"]},
	&"scout": {"name": "Scout", "armor": NONE, "weapons": [DAGGER, BOW], "disciplines": [&"rogue", &"ranger"], "move": 5,
		"promotes_to": [&"assassin", &"marksman"], "off_hand": []},
	&"assassin": {"name": "Assassin", "armor": NONE, "weapons": [DAGGER, BOW, SWORD], "disciplines": [&"rogue", &"ranger"], "move": 6,
		"promotes_to": [], "off_hand": []},
	&"marksman": {"name": "Marksman", "armor": MAIL, "weapons": [DAGGER, BOW, CROSSBOW], "disciplines": [&"rogue", &"ranger"], "move": 4,
		"promotes_to": [], "off_hand": []},
	&"mage": {"name": "Mage", "armor": NONE, "weapons": [STAFF], "disciplines": [&"cinder", &"torrent"], "move": 4,
		"promotes_to": [&"battlemage", &"stormcaller"], "off_hand": [&"tome"]},
	&"battlemage": {"name": "Battlemage", "armor": MAIL, "weapons": [STAFF, SWORD], "disciplines": [&"cinder", &"torrent"], "move": 4,
		"promotes_to": [], "off_hand": [&"tome"]},
	&"stormcaller": {"name": "Stormcaller", "armor": NONE, "weapons": [STAFF, DAGGER], "disciplines": [&"torrent", &"tempest"], "move": 4,
		"promotes_to": [], "off_hand": [&"tome"]},
	&"acolyte": {"name": "Acolyte", "armor": NONE, "weapons": [MACE, STAFF], "disciplines": [&"verdant", &"tremor"], "move": 4,
		"promotes_to": [&"druid", &"war_priest"], "off_hand": [&"tome"]},
	&"druid": {"name": "Druid", "armor": NONE, "weapons": [MACE, STAFF, SPEAR], "disciplines": [&"verdant", &"tremor"], "move": 5,
		"promotes_to": [], "off_hand": [&"tome"]},
	&"war_priest": {"name": "War Priest", "armor": PLATE, "weapons": [MACE, STAFF, SWORD], "disciplines": [&"verdant", &"tremor"], "move": 3,
		"promotes_to": [], "off_hand": [&"tome", &"shield"]},
}
