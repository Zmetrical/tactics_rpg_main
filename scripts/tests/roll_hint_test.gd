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
	# The face-off, step 3 (owner, 2026-11-18): a hovered reason lights its cells on the board; leaving clears them.
	view.hud.chip_source.emit("High ground: +2")
	_check("a hovered reason lights its cells", view.stage.source_cells_shown() == 2)
	view.hud.chip_source.emit("")
	_check("leaving clears them", view.stage.source_cells_shown() == 0)
	view.hud._cancel_confirm()
	await get_tree().process_frame
	_check("back to aiming", view.hud.state_name() == "TARGET_SELECT")
	_check("the dice stay up after cancelling", not view.director._rolls.is_empty())
	# Face-off step 4: the confirm frames attacker and target, extra targets of an area get ghost labels; cancel undoes both.
	var other = null
	for u in view.battle.units:
		if u.is_alive() and u.side != cur.side and u != foe:
			other = u
			break
	var plain_mid: Vector3 = view.stage.holder_of(cur).global_position.lerp(view.stage.holder_of(foe).global_position, 0.5)
	var rows: Array[Dictionary] = [preload("res://ui/hud/attack_forecast.gd").build(cur, foe, ability, 0, view.battle.units)]
	if other != null:
		rows.append(preload("res://ui/hud/attack_forecast.gd").build(cur, other, ability, 0, view.battle.units))
	view._open_confirm(cur, ability, foe.cell, rows, 1)
	await get_tree().process_frame
	var lifted: Vector3 = view.stage.focus_point
	_check("the confirm frames the pair with room below for the decision panel (focus %s, plain %s)" % [lifted, plain_mid],
			Vector2(lifted.x - plain_mid.x, lifted.z - plain_mid.z).length() > 0.1)
	if other != null:
		_check("an extra target gets a ghost label", view.stage.ghost_labels_shown() == 1)
	view.hud._cancel_confirm()
	await get_tree().process_frame
	_check("cancel clears the ghost labels", view.stage.ghost_labels_shown() == 0)
	var back: Vector3 = view.stage.focus_point
	_check("cancel frames the pair as aiming does, no lift", Vector2(back.x - plain_mid.x, back.z - plain_mid.z).length() < 0.05)
	# Owner, 2026-11-19 ("the oil label for 4 ticks ... remove that, make it a tooltip on hover, for every tile effect"): no
	# floating words on the tiles; hovering a tile with an effect shows a HUD tip saying what is there.
	var spot: Vector2i = cur.cell + Vector2i(0, 1) if view.grid.has_tile(cur.cell + Vector2i(0, 1)) else cur.cell
	view.battle.field._put(spot, &"oil")
	view.hover_cell = spot
	view._update_ground_label()
	await get_tree().process_frame
	_check("no floating word on the tile", view.stage._ground_label == null or not view.stage._ground_label.visible)
	_check("a tip says what is there (%s)" % view.hud.tile_tip_text(), view.hud.tile_tip_text().to_upper().contains("OIL") and view.hud.tile_tip_visible())
	view.hover_cell = Vector2i(-99, -99)
	view._update_ground_label()
	await get_tree().process_frame
	_check("off it, the tip goes", not view.hud.tile_tip_visible())
	# Bug, owner 2026-11-19 ("sometimes skills get stuck, I cannot pick any target ... I cannot do anything"): the battle left
	# targeting on its own (a state change clears targeting_ability) while the HUD still aimed, so every click was ignored.
	# The HUD and the battle must never disagree: the aim comes back, or the HUD lets go of it.
	view.hud._on_action_picked(cur.abilities.find(ability))
	await get_tree().process_frame
	_check("aiming: the battle is targeting", view.battle.state == Battle.State.TARGETING and view.hud.state_name() == "TARGET_SELECT")
	view.battle._set_state(Battle.State.WAIT_INPUT)   # the battle drops targeting by itself, as a late state change does
	await get_tree().process_frame
	await get_tree().process_frame
	var synced: bool = (view.hud.state_name() == "TARGET_SELECT" and view.battle.state == Battle.State.TARGETING and view.battle.targeting_ability != null) 			or view.hud.state_name() != "TARGET_SELECT"
	_check("not stuck: the HUD and the battle agree (HUD %s, battle state %d)" % [view.hud.state_name(), view.battle.state], synced)
	view.battle.cancel_targeting()   # a deliberate back-out, as the board does it: the battle first, then the HUD
	view.hud.aim_cancelled()
	await get_tree().process_frame
	await get_tree().process_frame
	_check("a deliberate back-out stays backed out (HUD %s, battle state %d)" % [view.hud.state_name(), view.battle.state], view.hud.state_name() == "ROOT_MENU" and view.battle.state == Battle.State.WAIT_INPUT)
	# Owner, 2026-11-19 ("why does this still exist if we already have a spatial UI"): a fight outside exploration (this
	# standalone battle, the combat preview) opens the spatial member panels too, never the old equipment window.
	view._open_equipment(cur)
	await get_tree().create_timer(0.4).timeout
	_check("a standalone fight opens the spatial member panel", view.member_panels.is_valid() and not view.equipment_window.visible)
	print("FAILS %d" % failed)
	get_tree().quit(1 if failed > 0 else 0)
