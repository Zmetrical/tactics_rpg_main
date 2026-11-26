extends Node
## Skill showcase capture (scenes/run/capture_skills.tscn, docs/decisions/exploration/2026-11-20-capture-clip.md): one skill
## per run, in the combat preview's Sandbox on a real scene. No HUD, the game's camera angle a little closer, framed between
## the caster and the target. The skill is cast at the dummies; a skill that plays out over ticks (charged, channelled, or
## leaving ground or props behind) then has ticks passed, so the clip shows it going off, not only the cast.
## Records itself like capture_clip.gd (avi_writer.gd, 1920x1080, Motion-JPEG, no audio). Run with a fixed step:
##   COMBAT_PREVIEW_PICK=fireball COMBAT_PREVIEW_SCENE="Deep Forest: Battle 2" CAPTURE_OUT=<path>.avi \
##   godot --path . --fixed-fps 30 scenes/run/capture_skills.tscn

const AviWriter = preload("res://scripts/tools/avi_writer.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Grid = preload("res://scripts/battle/grid.gd")

const SIZE := Vector2i(1920, 1080)
const FPS := 30
const CAM_DIST := 16.0      # the game's battle distance is about 30-38: close on the action
const LEAD_IN := 0.8        # the board before the cast
const AFTER := 1.2          # once the skill has played
const PLAY_CAP := 12.0      # a cast that never settles ends anyway
const MAX_TICKS := 8        # ticks passed for a skill that plays out over time
const TICK_GAP := 0.35      # between passed ticks, once the board is quiet

@onready var bench = owner

var _avi: AviWriter
var _recording := false
var _hud := false


func _ready() -> void:
	var win := get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = SIZE
	await get_tree().process_frame
	await get_tree().process_frame
	var skill = bench.skill
	if skill == null:
		_fail("no skill picked (COMBAT_PREVIEW_PICK)")
		return
	bench.free_button.button_pressed = true
	bench.start_sandbox()
	var view = bench.view
	if view == null:
		_fail("the Sandbox did not open")
		return
	var b = view.battle
	var waited := 0
	while waited < 600 and (b.current == null or b.current.side != Unit.Side.PLAYER or b.state != b.State.WAIT_INPUT or b.presenting):
		await get_tree().process_frame
		waited += 1
	var caster: Unit = b.current
	bench.free_button.button_pressed = false   # no free-mode refill after the cast: its Energy flash showed green on the caster
	view.set_process_unhandled_input(false)   # a mouse resting over the window must not hover or click
	for n in bench.get_children():   # the bench's own panels
		if n is CanvasLayer:
			(n as CanvasLayer).visible = false
	_hud = OS.get_environment("CAPTURE_HUD") != ""   # the trailer's combat shots: the HUD on and the skill played through it
	view.get_node("UI").visible = _hud   # the battle HUD
	# Two more dummies standing together further off (an area or a chain has more to hit), and a hurt ally (a heal has someone).
	for i in [2, 3]:
		view.hover_cell = bench.SANDBOX_ENEMIES[i] + bench.sandbox_at
		bench._sandbox_add(Unit.Side.ENEMY)
	view.hover_cell = bench.SANDBOX_ALLY + bench.sandbox_at
	bench._sandbox_add(Unit.Side.PLAYER)
	for u: Unit in b.units:
		if u == caster or u.data == null:
			continue
		u._uncapped_hp = u.data.max_hp   # the unit's own HP, not the Sandbox's 999
		u.max_hp = u.data.max_hp
		u.hp = u.data.max_hp if u.side == Unit.Side.ENEMY else maxi(u.data.max_hp / 2, 1)
	view.hover_cell = Vector2i(-99, -99)
	view.stage.set_hover_cell(view.hover_cell)
	view.stage.set_highlights({})
	var ab = skill if caster.abilities.has(skill) else null
	if ab == null:
		_fail("%s is not in the caster's kit" % skill.display_name)
		return
	# A melee skill can't reach the near dummy two tiles off: it steps up beside the caster.
	var near: Vector2i = bench.SANDBOX_ENEMIES[0] + bench.sandbox_at
	var beside := caster.cell + Vector2i(1, 0)
	if ab.get("heals") != true and not Rules.legal_aim(caster, ab, caster.cell, near) and Rules.legal_aim(caster, ab, caster.cell, beside) 			and b._free_tile(beside):
		for u: Unit in b.units:
			if u.cell == near:
				u.cell = beside
				u.height = b.grid.height_at(beside)
				view.stage.settle_unit(u)
		print("capture: dummy stepped beside the caster for a melee skill")
	# Set-up before the clip starts: a Firebrand skill that works off an orb gets one conjured near the dummies; a skill that
	# pays off Burning (Cook Off, Necrofire) finds the enemies already burning.
	if ab.get("archetype") == &"firebrand" and not String(ab.display_name).begins_with("Conjure"):
		var conj: Array = caster.abilities.filter(func(x) -> bool: return String(x.display_name).begins_with("Conjure Aura"))
		if not conj.is_empty():
			var spots: Array = b.grid.heights.keys().filter(func(c: Vector2i) -> bool: return b._free_tile(c) and Rules.legal_aim(caster, conj[0], caster.cell, c))
			spots.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return Grid.distance(x, near) < Grid.distance(y, near))
			if not spots.is_empty():
				print("capture: orb first: %s" % b.use_ability(caster, conj[0], spots[0]))
				await _settle(b)
				caster.ap = caster.max_ap
				caster.cooldowns.clear()
				while caster.battery.size() < bench.Tuning.BATTERY_SLOTS:
					caster.add_energy()
	if ab.get("skill_id") in [&"cook_off", &"necrofire"]:
		for u: Unit in b.units:
			if u.side == Unit.Side.ENEMY:
				u.statuses[&"burning"] = 3
	var aim := _aim(b, caster, ab)
	# The game's angle, closer, centred between the caster and where the skill lands.
	var stage = view.stage
	stage._distance = CAM_DIST if not _hud else 21.0   # a little wider with the HUD on: the panels need room
	stage.set_camera_home((stage.cell_top(caster.cell) + stage.cell_top(aim)) * 0.5, true, 0.01)
	await get_tree().create_timer(0.4).timeout
	if not _start_recording():
		return
	print("capture: %s in %s (%s) at %s" % [skill.display_name, OS.get_environment("COMBAT_PREVIEW_SCENE"), caster.unit_name, aim])
	await get_tree().create_timer(LEAD_IN).timeout
	if _hud:   # as a player plays it: the ground skill first through the HUD when the payoff needs it, then the payoff
		var ok := await _hud_cast(view, b, caster, ab, aim)
		if not ok:
			var gr: Array = caster.abilities.filter(func(x) -> bool: return x != ab and x.get("channel_ticks") != null and int(x.get("channel_ticks")) > 0)
			if not gr.is_empty() and await _hud_cast(view, b, caster, gr[0], bench.SANDBOX_ENEMIES[0] + bench.sandbox_at - Vector2i(1, 0)):
				await _settle(b)
				for i in 3:   # the channel lays its water over ticks: the payoff needs some down first
					b.pass_ticks(1)
					await _settle(b)
				await get_tree().create_timer(.5).timeout
				caster.ap = caster.max_ap
				caster.cooldowns.clear()
				while caster.battery.size() < bench.Tuning.BATTERY_SLOTS:
					caster.add_energy()
				b.resources_changed.emit()
				ok = await _hud_cast(view, b, caster, ab, aim)
		print("capture: cast through the HUD: %s" % ok)
		await _settle(b)
		var n := 0   # a wave or charge plays out over ticks, as the turns go by
		while ok and n < 12 and (not b.pending_casts.is_empty() or not b.board_objects.is_empty()):
			if view.hud._log.is_busy():
				view.hud._log.advance_input()
			b.pass_ticks(1)
			n += 1
			await _settle(b)
			await get_tree().create_timer(TICK_GAP).timeout
		print("capture: passed %d ticks" % n)
		await get_tree().create_timer(AFTER + .6).timeout
		_recording = false
		print("capture: %d frames" % _avi.close())
		get_tree().quit()
		return
	var cast: bool = b.use_ability(caster, ab, aim)
	if not cast:   # a payoff that needs ground first (Tsunami on water): lay the kit's ground skill near the dummies, as the
		# Sandbox's own check does, refill, and cast on it
		var ground: Array = caster.abilities.filter(func(x) -> bool: return x != ab and x.get("channel_ticks") != null and int(x.get("channel_ticks")) > 0)
		if not ground.is_empty():
			var at: Vector2i = bench.SANDBOX_ENEMIES[0] + bench.sandbox_at - Vector2i(1, 0)
			print("capture: lays %s first: %s" % [ground[0].display_name, b.use_ability(caster, ground[0], at)])
			await _settle(b)
			caster.ap = caster.max_ap
			caster.cooldowns.clear()
			while caster.battery.size() < bench.Tuning.BATTERY_SLOTS:
				caster.add_energy()
			cast = b.use_ability(caster, ab, aim)
	if not cast:   # the far aim is legal but the skill wants something else there: the near dummy, the ally, any legal tile
		var tries: Array[Vector2i] = [bench.SANDBOX_ENEMIES[0] + bench.sandbox_at, bench.SANDBOX_ALLY + bench.sandbox_at]
		var tiles: Array = b.grid.heights.keys().filter(func(c: Vector2i) -> bool: return Rules.legal_aim(caster, ab, caster.cell, c))
		tiles.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return Grid.distance(x, aim) < Grid.distance(y, aim))
		tries.append_array(tiles)
		for c: Vector2i in tries:
			if c != aim and b.use_ability(caster, ab, c):
				cast = true
				aim = c
				break
	print("capture: cast %s at %s" % [cast, aim])
	if not cast:
		_fail("%s could not be cast" % skill.display_name)
		return
	await _settle(b)
	if _plays_over_ticks(b, ab):
		var n := 0
		while n < MAX_TICKS and _plays_over_ticks(b, ab):
			b.pass_ticks(1)
			n += 1
			await _settle(b)
			await get_tree().create_timer(TICK_GAP).timeout
		print("capture: passed %d ticks" % n)
	await get_tree().create_timer(AFTER).timeout
	_recording = false
	var frames := _avi.close()
	print("capture: %d frames (%.1f s)" % [frames, frames / float(FPS)])
	get_tree().quit()


## While recording, the board shows only what is about to land (charges, Tremor marks), as during an animation: no blue
## move range round the caster, no red range. Set just before each draw, after the view's own deferred rebuild.
func _pre_draw() -> void:
	if not _recording or bench.view == null or _hud:
		return   # with the HUD on, the board's own range and aim tiles are part of the shot
	var view = bench.view
	view.stage.set_highlights({})   # no tile visuals at all: the clip shows the skill, not the board's markings (owner, 2026-11-20)
	if view.director != null:   # nor the rune circles left on a tile while a cast waits to land
		for c in view.director._tremor_circles:
			if is_instance_valid(c):
				c.visible = false


## A skill played as a player plays it: picked on the hotbar (its range shows), the aim hovering the target (the card, the
## forecast), the click (the confirm card), Confirm. False when the HUD would not take it there.
func _hud_cast(view, b, caster: Unit, ab, aim: Vector2i) -> bool:
	var index: int = caster.abilities.find(ab)
	if index < 0:
		return false
	var w := 0.0   # the HUD takes picks only once the log has played out
	while view.hud.state != view.hud.State.ROOT_MENU and w < 6.0:   # a line waiting for a press: clicked through, as a player does
		await get_tree().create_timer(.5).timeout
		w += .5
		if view.hud._log.is_busy():
			view.hud._log.advance_input()
	if not Rules.legal_aim(caster, ab, caster.cell, aim):   # the nearest tile the skill can take
		var tiles: Array = b.grid.heights.keys().filter(func(c: Vector2i) -> bool: return Rules.legal_aim(caster, ab, caster.cell, c))
		if tiles.is_empty():
			return false
		tiles.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return Grid.distance(x, aim) < Grid.distance(y, aim))
		aim = tiles[0]
	if not b.log_message.is_connected(_log):
		b.log_message.connect(_log)
	view.hud.pick_action(index)
	await get_tree().create_timer(.7).timeout
	_hover(view, aim)
	await get_tree().create_timer(.8).timeout
	view._target_click(aim)
	if view.hud.state != view.hud.State.CONFIRM:
		print("capture: %s not taken at %s (hud state %s, channels %d, water %d)" % [ab.display_name, aim, view.hud.state, b.channels.size(), b.own_water(caster).size()])
		view.hud.aim_cancelled()
		return false
	await get_tree().create_timer(.7).timeout
	view.hud._on_target_confirm_pressed()
	return true


func _log(m: String) -> void:
	print("capture log: ", m)


## What moving the mouse onto `c` does in play (battle_view._unhandled_input): highlights, hover panel, aim preview.
func _hover(view, c: Vector2i) -> void:
	view.hover_cell = c
	if view._session() != null:
		view.spell_session.hover(c)
	view._update_highlights()
	view.hud.set_hover_unit(view._unit_at(c))
	view.stage.set_hover_cell(c)
	view._frame_aim(view._unit_at(c))
	view._update_aim_preview()


## Until the board is quiet: the cast or tick has presented and the director has nothing playing.
func _settle(b) -> void:
	await get_tree().create_timer(0.3).timeout
	var t := 0.0
	while t < PLAY_CAP and (b.presenting or bench.director != null and bench.director.busy):
		await get_tree().process_frame
		t += get_process_delta_time()


## Something of the skill is still to happen: a charge waiting to land, a channel, ground that burns or freezes, props that
## move or fall (tremor), orbs or seeds.
func _plays_over_ticks(b, ab) -> bool:
	if not b.pending_casts.is_empty() or not b.channels.is_empty():
		return true
	if b.field != null and not b.field.tiles.is_empty():
		return true
	if not b.tremor_props().is_empty():
		return true
	return false


## The far pair of dummies when the skill reaches them (an area then misses the caster), else the near dummy; the ally for a
## heal; else the nearest tile a tile skill can take.
func _aim(b, caster: Unit, ab) -> Vector2i:
	var aim: Vector2i = bench.SANDBOX_ENEMIES[0] + bench.sandbox_at
	var far: Vector2i = bench.SANDBOX_ENEMIES[2] + bench.sandbox_at
	if ab.get("heals") == true:
		return bench.SANDBOX_ALLY + bench.sandbox_at
	if Rules.legal_aim(caster, ab, caster.cell, far):
		aim = far
	elif ab.get("aims_tile") == true and not Rules.legal_aim(caster, ab, caster.cell, aim):
		for c: Vector2i in b.grid.heights.keys():
			if Rules.legal_aim(caster, ab, caster.cell, c) and (not Rules.legal_aim(caster, ab, caster.cell, aim) or Grid.distance(c, caster.cell) < Grid.distance(aim, caster.cell)):
				aim = c
	return aim


func _start_recording() -> bool:
	var out := OS.get_environment("CAPTURE_OUT")
	if out == "":
		out = ProjectSettings.globalize_path("res://captures/skill.avi")
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	_avi = AviWriter.new()
	if not _avi.open(out, SIZE, FPS):
		_fail("cannot write %s" % out)
		return false
	_recording = true
	if not RenderingServer.frame_pre_draw.is_connected(_pre_draw):
		RenderingServer.frame_pre_draw.connect(_pre_draw)
	_record_loop()
	return true


func _record_loop() -> void:
	while _recording:
		await RenderingServer.frame_post_draw
		if _recording:
			_avi.add_frame(get_viewport().get_texture().get_image())


func _fail(why: String) -> void:
	print("capture: failed: " + why)
	if _avi != null:
		_recording = false
		_avi.close()
	get_tree().quit(1)
