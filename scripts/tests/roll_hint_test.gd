extends Node
## godot --headless --path . res://scripts/tests/roll_hint_test.tscn  A real standalone battle, no run and no save.
## The current unit's dice stay up: backing out of an attack's target panel must not take them away.

const Battle = preload("res://scripts/battle/battle.gd")

const WAIT_SECONDS := 60.0

var failed := 0

func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1

func _ready() -> void:
	var view: Node = load("res://scenes/battle.tscn").instantiate()
	add_child(view)
	var waited := 0.0
	while view.battle == null or view.battle.current == null or view.battle.current.side != 0 or view.battle.state != Battle.State.WAIT_INPUT or view.director.busy or view.hud.state_name() != "ROOT_MENU":
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > WAIT_SECONDS:
			_check("a player turn came up", false)
			get_tree().quit(1)
			return
	var cur = view.battle.current
	var ability = cur.weapon_for(null).ability
	var foe = null
	for u in view.battle.units:
		if u.is_alive() and u.side != cur.side:
			foe = u
			break
	view.hud._on_action_picked(cur.abilities.find(ability))
	await get_tree().process_frame
	view.hover_cell = foe.cell
	view.hud.begin_confirm(foe, foe.cell, {})
	view.director.show_attack_preview(cur, foe, ability)
	await get_tree().process_frame
	_check("the target panel is open", view.hud.state_name() == "CONFIRM")
	_check("the dice are up on the target panel", not view.director._rolls.is_empty())
	view.hud._cancel_confirm()
	await get_tree().process_frame
	_check("back to aiming", view.hud.state_name() == "TARGET_SELECT")
	_check("the dice stay up after cancelling", not view.director._rolls.is_empty())
	print("FAILS %d" % failed)
	get_tree().quit(1 if failed > 0 else 0)
