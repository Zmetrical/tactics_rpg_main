extends RefCounted
## Named people (docs/decisions/party/2026-11-02-death-that-matters.md). Consts only. No bonds; a personal skill is a plain catalog skill only they can use.

const STARTING := {"res://data/units/fighter.tres": "Aldric", "res://data/units/ranger.tres": "Kit", "res://data/units/mage.tres": "Ysolde"}

## Two per class: name, unit, personal skill.
const TABLE := [
	{"name": "Bram", "unit": "res://data/units/fighter.tres", "skill": &"shield_bash"},
	{"name": "Hild", "unit": "res://data/units/fighter.tres", "skill": &"wide_cut"},
	{"name": "Wren", "unit": "res://data/units/ranger.tres", "skill": &"quick_shot"},
	{"name": "Tam", "unit": "res://data/units/ranger.tres", "skill": &"low_stab"},
	{"name": "Sera", "unit": "res://data/units/mage.tres", "skill": &"cinder_dart"},
	{"name": "Odo", "unit": "res://data/units/mage.tres", "skill": &"frost_dart"},
	{"name": "Lume", "unit": "res://data/units/acolyte.tres", "skill": &"soft_mend"},
	{"name": "Garth", "unit": "res://data/units/acolyte.tres", "skill": &"pebble_toss"},
]
## More people, once the first ending has been seen (Profile).
const EXTRA := [
	{"name": "Bracken", "unit": "res://data/units/fighter.tres", "skill": &"hook_cut"},
	{"name": "Ness", "unit": "res://data/units/ranger.tres", "skill": &"snap_shot"},
	{"name": "Ivo", "unit": "res://data/units/mage.tres", "skill": &"ember_lash"},
	{"name": "Mor", "unit": "res://data/units/acolyte.tres", "skill": &"thorn_touch"},
]
## For members of older saves, and repeats once a table's people are all taken. Picked by party position, never by a game rng.
const SPARE_NAMES: Array[String] = ["Ansel", "Brona", "Cole", "Dara", "Emric", "Fenn", "Greta", "Hale"]

## The next person of this unit nobody has used. {} when both are taken.
static func next_for(unit_path: String, used: Array, with_extra := false) -> Dictionary:
	for row: Dictionary in (TABLE + EXTRA if with_extra else TABLE):
		if row["unit"] == unit_path and not used.has(row["name"]):
			return row
	return {}

static func spare_name(index: int) -> String:
	return SPARE_NAMES[index % SPARE_NAMES.size()]
