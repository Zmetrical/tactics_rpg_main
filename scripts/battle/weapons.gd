extends RefCounted
## Weapon families, armor types, matchups and staff schools (docs/decisions/combat/2026-11-02-weapons-and-classes.md). Consts only, plus names.

enum Type { NONE, SWORD, SPEAR, AXE, MACE, BOW, CROSSBOW, DAGGER, STAFF }
enum Armor { UNARMORED, MAIL, PLATE }

const TYPE_NAMES: Array[String] = ["None", "Sword", "Spear", "Axe", "Mace", "Bow", "Crossbow", "Dagger", "Staff"]
const ARMOR_NAMES: Array[String] = ["Unarmored", "Mail", "Plate"]

## Weapon -> the armor it is strong against. Spear and Staff have no matchup.
const STRONG := {Type.SWORD: Armor.UNARMORED, Type.AXE: Armor.PLATE, Type.MACE: Armor.MAIL,
		Type.BOW: Armor.UNARMORED, Type.CROSSBOW: Armor.PLATE, Type.DAGGER: Armor.MAIL}
const MATCHUP_MULT := 1.25

## Magic's condition: a school earns Advantage when the target stands on its ground (docs/decisions/combat/2026-11-02-magic-reads-the-ground.md).
const SCHOOL_GROUND := {&"cinder": [&"oil", &"fire"], &"torrent": [&"water", &"ice"], &"tempest": [&"water", &"smoke"],
		&"verdant": [&"brambles"], &"tremor": [&"rubble"]}
const OWN_SCHOOL_GRADE := 4   # Ability.Grade.B: a staff casts its own school at least this well

## How a family's own attack works (docs/decisions/combat/2026-11-03-weapon-identity.md). Read through Rules.form_of; a skill keeps its own aim.
##   shape: &"line" every tile of a straight line, &"arc" the tile and its two neighbours across, &"first" the first unit along a straight line. Allies count.
##   min_range: nearer than this can't be aimed at. still: can't be used after moving. push: tiles the target is shoved. slip: walking off after attacking draws no attack.
const FORMS := {Type.SPEAR: {"shape": &"line"}, Type.AXE: {"shape": &"arc"}, Type.MACE: {"push": 1}, Type.DAGGER: {"slip": true},
		Type.BOW: {"min_range": 2}, Type.CROSSBOW: {"shape": &"first", "min_range": 2, "still": true}}

## A family's form in a sentence, for the item and skill cards.
const STRIKES := {Type.SWORD: "One tile, no tricks: the all-rounder", Type.SPEAR: "Hits every tile of a straight line, allies too",
		Type.AXE: "Hits 3 tiles in an arc in front, allies too", Type.MACE: "Pushes the target back 1 tile. If it can't move, it takes 3 more",
		Type.DAGGER: "After attacking, walking away draws no opportunity attack", Type.BOW: "Arcs over units. Can't hit next to you",
		Type.CROSSBOW: "Straight line: the first unit in it is hit. Can't fire after moving, or next to you", Type.STAFF: "A free basic spell of its school, range 4. Costs no Energy, and makes it"}

## The words for Rules.weapon_condition, for tooltips. A new condition changes both.
const ADVANTAGE_WHEN := {Type.SWORD: "no one else is next to the target", Type.SPEAR: "you stand beside an ally", Type.AXE: "2 or more enemies are next to you",
		Type.MACE: "the target's back is against a wall or a unit", Type.BOW: "the target is at your maximum range", Type.CROSSBOW: "you shoot from higher ground",
		Type.DAGGER: "you stand behind the target"}

## "the target stands on oil or fire", or "" for a school with no ground.
static func ground_text(school: StringName) -> String:
	var names := PackedStringArray()
	for ground: StringName in SCHOOL_GROUND.get(school, []):
		names.append(String(ground))
	return "the target stands on %s" % " or ".join(names) if not names.is_empty() else ""

## "the target is undamaged" for this weapon, "" when it has no condition.
static func advantage_text(weapon_type: int, school: StringName) -> String:
	if weapon_type == Type.STAFF:
		return ground_text(school)
	return String(ADVANTAGE_WHEN.get(weapon_type, ""))

## "Unarmored", or "" for a weapon with no matchup.
static func strong_against(weapon_type: int) -> String:
	return armor_name(STRONG[weapon_type]) if STRONG.has(weapon_type) else ""

static func type_name(t: int) -> String:
	return TYPE_NAMES[clampi(t, 0, TYPE_NAMES.size() - 1)]

static func armor_name(a: int) -> String:
	return ARMOR_NAMES[clampi(a, 0, ARMOR_NAMES.size() - 1)]
