extends RefCounted
## Scene opportunities: single-use actions on objects a scene's story already has. At most one per scene, 2 AP, standing next to the object,
## and enemies use them too. The effects are ordinary surfaces and prop removal, in Battle._use_opportunity.

const Ability = preload("res://scripts/battle/ability.gd")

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
	[&"spill_barrels", ["barrel"]],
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

## Actions every unit has, always in the same place on the bar (docs/decisions/combat/2026-11-03-ap-energy-economy.md). The rules are in Battle._use_move_action.
const MOVE_OPS: Array[StringName] = [&"dash", &"jump", &"disengage", &"pass"]
const MOVE_TEXT := {
	&"dash": ["Dash", "Run in a straight line, up to your Move in tiles. Once a turn. Draws opportunity attacks, and ground still applies."],
	&"jump": ["Jump", "Leap up to 2 tiles, over units, gaps and ground, and up one level higher than you can walk. Draws no opportunity attacks."],
	&"disengage": ["Disengage", "No opportunity attacks against you for the rest of this turn. Click yourself."],
	&"pass": ["Pass Energy", "Give one of your pips to an ally anywhere. They hold it in their Borrow slot, can spend it, and can't pass it on."],
}
static var _move_actions: Array[Ability] = []

static func is_move_action(a: Ability) -> bool:
	return a is Action and MOVE_OPS.has(a.op)

static func move_actions() -> Array[Ability]:
	if _move_actions.is_empty():
		for op: StringName in MOVE_OPS:
			var a := Action.new()
			a.op = op
			a.display_name = MOVE_TEXT[op][0]
			a.effect_text = MOVE_TEXT[op][1]
			a.ap_cost = 0.0 if op == &"pass" else 1.0
			a.roll = 2   # Ability.Roll.AUTO
			_move_actions.append(a)
	return _move_actions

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
