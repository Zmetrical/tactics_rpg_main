extends RefCounted
## Scene opportunities: single-use actions on objects a scene's story already has. At most one per scene, 2 AP, standing next to the object,
## and enemies use them too. The effects are ordinary surfaces and prop removal, in Battle._use_opportunity.

## One Ability a unit beside the object gets for that turn.
class Action extends "res://scripts/battle/ability.gd":
	var op: StringName = &""

const AP_COST := 2.0
const ENGINE_RANGE := 10
const SPILL_RADIUS := 2
const SLUICE_RADIUS := 5
const TOPPLE_LENGTH := 4
const DAMAGE_DICE := "2d6"

## Scene name words -> opportunity, first match in scene order wins.
const WORDS := [
	[&"fire_engine", ["ballista", "catapult", "trebuchet"]],
	[&"topple_wall", ["broken_wall", "cracked_wall"]],
	[&"spill_barrels", ["barrel_stack"]],
	[&"open_sluice", ["windmill", "sluice"]],
	[&"cut_bridge", ["bridge_wood"]],
	[&"fire_stacks", ["hay_pile", "hay_bale", "hay_cart"]],
]
const TEXT := {
	&"fire_engine": ["Fire the Engine", "A burning shot at any tile in long range: {dmg} and fire within 1 tile."],
	&"topple_wall": ["Topple the Wall", "Brings the wall down in a line away from you: {dmg}, rubble, and its cover is gone."],
	&"spill_barrels": ["Spill the Barrels", "Oil across the tiles nearby."],
	&"open_sluice": ["Open the Sluice", "Water floods the low tiles nearby."],
	&"cut_bridge": ["Cut the Bridge", "Removes the crossing and splits the map."],
	&"fire_stacks": ["Fire the Stacks", "Lights the straw and everything touching it."],
}

static func op_for(scene_path: String) -> StringName:
	var stem := scene_path.get_file().to_lower()
	for row: Array in WORDS:
		for word: String in row[1]:
			if stem.contains(word):
				return row[0]
	return &""

## The scene's one opportunity, from its grid prop records: {op, prop_id, cells, ability, used}, or {} when it has none.
static func find(records: Array) -> Dictionary:
	for rec: Dictionary in records:
		var op := op_for(String(rec.get("scene_path", "")))
		if op != &"" and not (rec["cells"] as Array).is_empty():
			return {"op": op, "prop_id": int(rec["id"]), "cells": rec["cells"], "ability": _action(op), "used": false}
	return {}

static func _action(op: StringName) -> Action:
	var a := Action.new()
	a.op = op
	a.display_name = TEXT[op][0]
	a.effect_text = TEXT[op][1]
	a.ap_cost = AP_COST
	a.roll = 2   # Ability.Roll.AUTO
	a.damage_type = 1   # Ability.DamageType.MAGICAL
	a.range_tiles = ENGINE_RANGE if op == &"fire_engine" else 1
	a.area_radius = 1 if op == &"fire_engine" else 0
	a.damage_dice = DAMAGE_DICE if op == &"fire_engine" or op == &"topple_wall" else ""
	return a
