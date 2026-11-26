extends RefCounted
## Where an attack's reason comes from on the board (the face-off, step 3, owner 2026-11-18): hovering an effect chip on the
## decision panel lights these cells, so "High ground" shows the two tiles and their step, "enemy adjacent" shows who is
## adjacent. Reads the same words as Rules.explain writes. Pure: cells only, the stage draws them.

const Grid = preload("res://scripts/battle/grid.gd")

## The cells behind reason `line` for `attacker` hitting `target`. Empty when the reason has no place (a rule of the weapon,
## "They cancel out").
static func cells_for(line: String, attacker, target, all_units: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if attacker == null or target == null:
		return out
	if line.begins_with("High ground: ") or line.begins_with("Behind: ") or line == "Disadvantage: uphill":
		out.append(attacker.cell)
		out.append(target.cell)
	elif line == "Disadvantage: enemy adjacent":
		for u in all_units:
			if u.is_alive() and u.side != attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
				out.append(u.cell)
	elif line.begins_with("Advantage: target is ") or line.begins_with("Disadvantage: target ") or line.begins_with("Strong: ") \
			or line.begins_with("On hit: ") or line.begins_with("Advantage: "):
		out.append(target.cell)
	return out
