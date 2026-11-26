extends RefCounted
## Campfire rule: heal every living party unit. Pure logic, no nodes.

const RunTuning = preload("res://scripts/run/run_tuning.gd")

## Heals each living member (hp > 0) by CAMPFIRE_HEAL of max HP, capped at max HP.
## Returns [{name, before, after, max}] in party order.
static func rest(party: Array) -> Array:
	var out: Array = []
	for m in party:
		var max_hp: int = m.max_hp() if m.has_method("max_hp") else int(m.unit_data.max_hp)
		var before: int = m.current_hp
		if before > 0:
			m.current_hp = mini(max_hp, before + ceili(max_hp * RunTuning.CAMPFIRE_HEAL))
		out.append({"name": m.unit_data.display_name, "before": before, "after": m.current_hp, "max": max_hp})
	return out

## What rest() would heal, without healing: rows as rest() returns them (spatial campfire panel previews them).
static func preview(party: Array) -> Array:
	var out: Array = []
	for m in party:
		var max_hp: int = m.max_hp() if m.has_method("max_hp") else int(m.unit_data.max_hp)
		var before: int = m.current_hp
		var after := mini(max_hp, before + ceili(max_hp * RunTuning.CAMPFIRE_HEAL)) if before > 0 else before
		out.append({"name": m.unit_data.display_name, "before": before, "after": after, "max": max_hp})
	return out

## Dice board: every party member's flask back to FLASK_CHARGES_PER_UNIT (board = RunState.board, board_state.gd).
static func refill_flasks(board: Object) -> void:
	for i in board.flask.size():
		board.flask[i] = preload("res://data/run/board_tuning.gd").FLASK_CHARGES_PER_UNIT
