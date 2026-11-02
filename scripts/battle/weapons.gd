extends RefCounted
## Weapon families, armor types, matchups and staff schools (docs/decisions/2026-11-02-weapons-and-classes.md). Consts only, plus names.

enum Type { NONE, SWORD, SPEAR, AXE, MACE, BOW, CROSSBOW, DAGGER, STAFF }
enum Armor { UNARMORED, MAIL, PLATE }

const TYPE_NAMES: Array[String] = ["None", "Sword", "Spear", "Axe", "Mace", "Bow", "Crossbow", "Dagger", "Staff"]
const ARMOR_NAMES: Array[String] = ["Unarmored", "Mail", "Plate"]

## Weapon -> the armor it is strong against. Spear and Staff have no matchup.
const STRONG := {Type.SWORD: Armor.UNARMORED, Type.AXE: Armor.PLATE, Type.MACE: Armor.MAIL,
		Type.BOW: Armor.UNARMORED, Type.CROSSBOW: Armor.PLATE, Type.DAGGER: Armor.MAIL}
const MATCHUP_MULT := 1.25

## Magic's condition: a school earns Advantage when the target stands on its ground (docs/decisions/2026-11-02-magic-reads-the-ground.md).
const SCHOOL_GROUND := {&"cinder": [&"oil", &"fire"], &"torrent": [&"water", &"ice"], &"tempest": [&"water", &"smoke"],
		&"verdant": [&"brambles"], &"tremor": [&"rubble"]}
const OWN_SCHOOL_GRADE := 4   # Ability.Grade.B: a staff casts its own school at least this well

static func type_name(t: int) -> String:
	return TYPE_NAMES[clampi(t, 0, TYPE_NAMES.size() - 1)]

static func armor_name(a: int) -> String:
	return ARMOR_NAMES[clampi(a, 0, ARMOR_NAMES.size() - 1)]
