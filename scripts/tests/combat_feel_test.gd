extends SceneTree
## godot --headless -s res://scripts/tests/combat_feel_test.gd  The HUD's reactions to an attack: the HP chip, and the panel motions landing through a hit-stop.
## Prints PASS / FAIL lines.

const AbilityCard = preload("res://ui/hud/ability_card.gd")
const AbilityText = preload("res://ui/shared/ability_text.gd")
const ApBar = preload("res://ui/hud/ap_bar.gd")
const BatteryBar = preload("res://ui/hud/battery_bar.gd")
const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const StatusText = preload("res://ui/inventory/status_text.gd")
const ElectricSpells = preload("res://scripts/spells/aeromancy/electric_spells.gd")
const SoundCatalog = preload("res://scripts/audio/sound_catalog.gd")
const StatBar = preload("res://ui/hud/stat_bar.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var failed := 0

func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var bar: StatBar = StatBar.new()
	root.add_child(bar)
	bar.set_values(30, 30, true)
	bar.set_values(20, 30, false)
	_check("a loss lands at once", bar.shown_value() == 20.0)
	_check("what was lost stays as a chip", bar.chip_value() == 30.0)
	await _real(0.1)
	_check("the chip holds", bar.chip_value() == 30.0)
	await _real(0.75)
	_check("then it drains away", bar.chip_value() == 20.0)
	bar.set_values(25, 30, false)
	_check("a heal slides up, no chip", bar.shown_value() < 25.0 and bar.chip_value() <= bar.shown_value())
	await _real(0.4)
	_check("the heal arrives (%s)" % bar.shown_value(), bar.shown_value() == 25.0)
	bar.set_values(30, 30, true)
	bar.set_values(10, 30, false)
	await _real(0.1)
	_check("the number rolls down, partway", bar.rolled_value() < 30.0 and bar.rolled_value() > 10.0)
	await _real(0.4)
	_check("and lands on the real value", bar.rolled_value() == 10.0)
	bar.set_values(10, 30, true)
	_check("a new unit snaps, no chip", bar.shown_value() == 10.0 and bar.chip_value() == 10.0)
	Engine.time_scale = 0.04
	bar.set_values(30, 30, true)
	bar.set_values(5, 30, false)
	await _real(0.85)
	_check("the chip keeps real time through a hit-stop", bar.chip_value() == 5.0)
	Engine.time_scale = 1.0
	bar.free()

	var panel: Control = load("res://ui/hud/unit_panel_3d.tscn").instantiate()
	root.add_child(panel)
	await process_frame
	var screen: Control = panel.get_node("%Screen")
	Engine.time_scale = 0.04
	panel.feel_recoil(1.0, 2)
	await _real(0.06)
	_check("the recoil kicks back during a hit-stop", screen.position.x < 0.0)
	await _real(0.3)
	Engine.time_scale = 1.0
	await _real(0.03)
	_check("then it settles", screen.position == Vector2.ZERO)
	panel.feel_jolt(1)
	await _real(0.06)
	_check("the jolt moves the panel's picture", screen.position.x != 0.0)
	await _real(0.25)
	_check("the jolt ends at rest", screen.position == Vector2.ZERO)
	panel.feel_jolt(2)
	await _real(0.05)
	panel.hide_panel()
	_check("hiding stops the motion", screen.position == Vector2.ZERO and screen.scale == Vector2.ONE)

	var arc := ElectricSpells.chain_arc()
	var mage := Unit.new(load("res://data/units/mage.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	panel.show_card(AbilityText.tooltip(mage, arc))
	await process_frame
	var profile_h: int = panel.H_BASE + panel.LIFT
	await process_frame
	_check("the profile's rows fit its frame", panel._flat.get_combined_minimum_size().y <= panel.H_BASE)
	panel._side = panel.PanelSide.LEFT
	panel._apply_side()
	_check("left of the unit, the portrait is on the right, next to the unit", panel._portrait.position.x + panel._portrait.SIZE == panel.FLAT_W and not panel._hp.mirrored)
	_check("with the HP number beside it", panel._hp_number.get_index() == panel._name.get_index() + 1)
	panel._side = panel.PanelSide.RIGHT
	panel._apply_side()
	_check("right of the unit, the portrait is on the left, next to the unit", panel._portrait.position.x == 0.0 and panel._flat.offset_left == float(panel.FLAT_W - panel.FRAME_W))
	_check("and the bars grow toward it", panel._hp.mirrored and panel._armor.mirrored and panel._barrier.mirrored and panel._hp._flip(Rect2(0, 0, 10, 4)).end.x == panel._hp.size.x)
	var track := Rect2(40, 0, 100, 4)
	_check("its fills start at its plate, on the right", panel._armor.fill_rect(track, 0.0, 10.0).end.x == panel._armor.size.x - track.position.x)
	panel._hp.set_mirrored(false)
	_check("the other side's fills start at the plate on the left", panel._hp.fill_rect(track, 0.0, 10.0).position.x == track.position.x)
	panel._hp.set_mirrored(true)
	_check("with the HP number beside it too", panel._hp_number.get_index() == panel._name.get_index() - 1 and panel._name.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT)
	panel._side = panel.PanelSide.LEFT
	panel._apply_side()
	_check("the name and HP number share the frame's top row", panel._name.get_parent() == panel._hp_number.get_parent())
	_check("only the armor and barrier bars stop short of the portrait", panel._hp.end_trim == 0.0 and panel._armor.end_trim > 0.0 and panel._barrier.end_trim == panel._armor.end_trim)
	_check("the armor and barrier plates are as tall as the HP plate", is_equal_approx(panel._armor.bar_height + panel._armor.pip_gap + StatBar.PIP_H, panel._hp.bar_height) and is_equal_approx(panel._barrier.bar_height + panel._barrier.pip_gap + StatBar.PIP_H, panel._hp.bar_height))
	panel.unfold_card()
	_check("the card starts folded away", is_equal_approx(panel.size.y, float(profile_h)))
	_check("the profile stays up with it", panel._flat.visible)
	var kick_at: float = panel._fold_open
	panel.feel_recoil(1.0, 1)
	await _real(0.3)
	_check("a blow doesn't stop it opening", panel._fold_open == 1.0 and kick_at < 1.0)
	_check("it opens below the profile, and the picture is at rest", panel.size.y > float(profile_h) + 300.0 and screen.position.is_equal_approx(Vector2.ZERO) and screen.scale.is_equal_approx(Vector2.ONE))
	_check("the card sits under the profile", panel._card.position.y > 100.0 and panel._flat.offset_bottom < -300.0)
	panel.feel_sag()
	await _real(0.32)
	var material: ShaderMaterial = screen.material
	_check("a miss sags the card and greys it", screen.position.y > 0.0 and float(material.get_shader_parameter("desaturate")) > 0.5)
	panel.fold_card()
	panel.feel_jolt(2)
	_check("the card is still up while it leaves", panel.has_card())
	await _real(0.25)
	_check("then the profile is alone, in colour, at rest", not panel.has_card() and float(material.get_shader_parameter("desaturate")) == 0.0 and screen.position == Vector2.ZERO and is_equal_approx(panel.size.y, float(profile_h)))
	panel.show_card(AbilityText.tooltip(mage, arc))
	await process_frame
	panel.fold_card()
	panel.hide_panel()
	_check("hiding finishes a card on its way out", not panel.has_card())
	panel.feel_dodge(1.0)
	await _real(0.05)
	_check("a dodge sidesteps", screen.position.x > 0.0)
	await _real(0.32)
	_check("and comes back", screen.position == Vector2.ZERO)
	panel.free()

	var card: AbilityCard = AbilityCard.new(AbilityText.tooltip(mage, arc))
	root.add_child(card)
	await process_frame
	await process_frame
	card.select(1)
	await process_frame
	_check("turning the page pops it", card._pages[1].scale.x > 1.0)
	_check("and flashes its tab's pips", card._tab_pips[1]._flash > 0.0)
	await _real(0.3)
	_check("both settle", card._pages[1].scale.is_equal_approx(Vector2.ONE) and card._tab_pips[1]._flash == 0.0)
	card.free()

	var battery: Control = BatteryBar.new()
	root.add_child(battery)
	battery.size = Vector2(200, 26)
	battery.set_values([0], -1)
	battery.flash_spent(2)
	await process_frame
	_check("the Battery marks what was spent", battery._flash > 0.0)
	await _real(0.5)
	_check("and fades", battery._flash == 0.0)
	battery.free()

	await _hud_flow(mage)

	var typed := load("res://ui/hud/unit_panel_3d.tscn").instantiate() as Control
	root.add_child(typed)
	await process_frame
	typed.show_card(AbilityText.tooltip(mage, arc))
	await process_frame
	await process_frame
	var words: Label = typed._card._pages[0]
	_check("the tilted card's text types in", words.visible_ratio < 1.0)
	await _real(0.5)
	_check("and finishes quickly", words.visible_ratio == 1.0)
	typed._card.select(1)
	_check("a new tier types in too", (typed._card._pages[1] as Label).visible_ratio < 1.0)
	await _real(0.5)
	var quiet := AbilityText.tooltip(mage, arc)
	quiet["type_in"] = false
	typed.show_card(quiet)
	await process_frame
	await process_frame
	_check("a refreshed card doesn't type again", (typed._card._pages[0] as Label).visible_ratio == 1.0)
	typed.free()
	var hover: AbilityCard = AbilityCard.new(AbilityText.tooltip(mage, arc))
	root.add_child(hover)
	await process_frame
	await process_frame
	_check("a hover tooltip doesn't type", (hover._pages[0] as Label).visible_ratio == 1.0)
	hover.free()

	var ap_bar := ApBar.new()
	root.add_child(ap_bar)
	ap_bar.size = Vector2(200, 26)
	ap_bar.set_values(5.0, 5.0)
	var ticks: Array[int] = []
	ap_bar.refill_tick.connect(func(step: int) -> void: ticks.append(step))
	ap_bar.play_refill(1.0)
	_check("a refill drops back to what was held", ap_bar._ladder == 1.0)
	await _real(0.75)
	_check("it fills one block at a time, counting up (%s)" % str(ticks), ticks == [0, 1, 2, 3])
	_check("then shows everything", ap_bar._ladder == INF)
	ticks.clear()
	ap_bar.play_refill(5.0)
	_check("nothing to refill is no refill", ap_bar._ladder == INF)
	await _real(0.2)
	_check("and no ticks", ticks.is_empty())
	ap_bar.free()

	var pool: StatBar = StatBar.new()
	root.add_child(pool)
	await process_frame
	pool.set_stacks(3, 5)
	_check("a different unit's stacks don't flash", pool._pip_flash == 0.0 and pool.stacks_shown() == 3)
	pool.set_stacks(4, 5, true)
	await process_frame
	_check("a new stack lights its own pip", pool._pip_flash > 0.0 and pool._flash_from == 3 and pool._flash_to == 4)
	await _real(0.3)
	_check("it settles", pool._pip_flash == 0.0)
	pool.set_stacks(0, 5, true)
	await process_frame
	_check("spent stacks flash the whole strip", pool._pip_flash > 0.0 and pool._flash_from == 0 and pool._flash_to == 5)
	pool.free()

	var slot := HotbarSlot.new()
	root.add_child(slot)
	slot.setup(HotbarSlot.Kind.ACTION, Vector2(52, 52))
	slot.set_data({"id": 3, "short": "A", "cooldown": 1})
	slot.set_data({"id": 3, "short": "A", "cooldown": 0})
	await _real(0.3)
	_check("a slot off cooldown pops up", slot.offset_transform_position.y < 0.0)
	await _real(0.25)
	_check("and settles", slot.offset_transform_position == Vector2.ZERO)
	var other := HotbarSlot.new()
	root.add_child(other)
	other.setup(HotbarSlot.Kind.ACTION, Vector2(52, 52))
	other.set_data({"id": 1, "short": "A", "cooldown": 1})
	other.set_data({"id": 2, "short": "B", "cooldown": 0})
	await _real(0.3)
	_check("a different ability in that slot doesn't", other.offset_transform_position == Vector2.ZERO)
	slot.free()
	other.free()

	var log_box: Control = load("res://ui/hud/battle_log.tscn").instantiate()
	root.add_child(log_box)
	await process_frame
	var blips: Array[int] = []
	log_box.blip.connect(func(letter: int) -> void: blips.append(letter))
	log_box.push_line("Mage used Thunder and it hit hard")
	await _real(0.7)
	_check("typing ticks about every third letter (%d)" % blips.size(), blips.size() >= 6 and blips.size() <= 12)
	_check("never on a space", not blips.has(32))
	log_box.free()

	var strip: Control = load("res://ui/hud/turn_order_bar.tscn").instantiate()
	root.add_child(strip)
	await process_frame
	var a := Unit.new(load("res://data/units/mage.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	var c := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.ENEMY, Vector2i.ONE)
	var row: Array[Dictionary] = [{"kind": "turn", "unit": a, "spell": ""}, {"kind": "turn", "unit": c, "spell": ""}, {"kind": "turn", "unit": a, "spell": ""}]
	strip.update_order(row)
	await process_frame
	await process_frame
	var chips: Node = strip.get_node("%Chips")
	_check("the first order doesn't slide", (chips.get_child(0) as Control).offset_transform_position == Vector2.ZERO)
	var next: Array[Dictionary] = [row[1], row[2], {"kind": "turn", "unit": c, "spell": ""}]
	strip.update_order(next)
	_check("when the turn passes the chips start one place along", (chips.get_child(0) as Control).offset_transform_position.x > 0.0)
	_check("the old first lifts away", strip.get_child_count() >= 2)
	await _real(0.5)
	_check("they land", (chips.get_child(0) as Control).offset_transform_position == Vector2.ZERO)
	a.hp -= 1
	strip.update_order(next)
	_check("an HP change doesn't slide", (chips.get_child(0) as Control).offset_transform_position == Vector2.ZERO)
	strip.free()

	await _pool_colours(mage)
	await _layers()
	_labels()

	var files_ok := true
	for cue: StringName in [&"card_deal", &"card_return", &"card_spend"]:
		for path: String in SoundCatalog.SFX.get(cue, ["missing"]):
			files_ok = files_ok and ResourceLoader.exists(path)
	_check("every card cue has its sound files", files_ok)

	print("failed: %d" % failed)
	quit(1 if failed > 0 else 0)

## Armor, Barrier, Shred and Fracture take their colours from the palette on the profile, for either side, as the inventory does.
func _pool_colours(mage: Unit) -> void:
	var enemy := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.ENEMY, Vector2i.ONE)
	var panel: Control = load("res://ui/hud/unit_panel_3d.tscn").instantiate()
	root.add_child(panel)
	await process_frame
	for who: Unit in [mage, enemy]:
		panel.set_view(UnitView.build(who))
		_check("%s's profile uses the pool colours" % who.unit_name, panel._armor.fill_color == Palette.PHYSICAL_ARMOR and panel._barrier.fill_color == Palette.MAGIC_BARRIER and panel._armor.pip_color == Palette.ARMOR_SHRED and panel._barrier.pip_color == Palette.FRACTURE)
	_check("the profile has no armor tag, AP or Energy text", not panel._team.visible)
	_check("the name carries the side's colour", panel._name.get_theme_color("font_color") == view_accent(enemy))
	_check("the character is on the panel", panel._portrait.visible)
	await process_frame
	_check("the HP number sits by the name", panel.get_node("%HpNumber").text == "%d/%d" % [enemy.hp, enemy.max_hp])
	_check("each bar shows its own stacks", panel._armor.stacks_shown() == enemy.armor_shred_stacks and panel._barrier.stacks_shown() == enemy.fracture_stacks)
	_check("thin bars sit in the column under HP", panel._armor.get_parent() == panel._hp.get_parent() and panel._barrier.get_parent() == panel._hp.get_parent())
	panel.free()
	_check("stacks share their pool's colour", Palette.ARMOR_SHRED == Palette.PHYSICAL_ARMOR and Palette.FRACTURE == Palette.MAGIC_BARRIER)
	var longest := ""
	var unit_dir := DirAccess.open("res://data/units")
	for file in unit_dir.get_files():
		if file.ends_with(".tres"):
			for word in String(load("res://data/units/" + file).display_name).split(" "):
				if word.length() > longest.length():
					longest = word
	var small_w: float = load("res://ui/theme/tactics_theme.tres").default_font.get_string_size(longest.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	_check("the longest word in a unit's name fits under the portrait (%s, %d px)" % [longest, small_w], small_w <= 100.0)
	_check("the two pools differ", Palette.PHYSICAL_ARMOR != Palette.MAGIC_BARRIER)

func view_accent(who: Unit) -> Color:
	return UnitView.build(who)["accent"]

## Names in the bag: readable, and inside their box for every item in the game.
func _labels() -> void:
	_check("a long box takes whole words", str(ItemText.bag_label("Tower Shield", 8, 4)) == str(["TOWER", "SHIELD"]))
	_check("words share a line when they fit", str(ItemText.bag_label("Iron Helm", 9, 2)) == str(["IRON HELM"]))
	_check("a compound splits where it joins", str(ItemText.bag_label("Spellbook", 8, 4)) == str(["SPELL", "BOOK"]))
	_check("and is cut to fit", str(ItemText.bag_label("Longsword", 4, 3)) == str(["LONG", "SWOR"]))
	_check("another word is cut, not carried over", str(ItemText.bag_label("Copper Ring", 4, 3)) == str(["COPP", "RING"]))
	_check("a small box keeps the main words", str(ItemText.bag_label("Boots of Haste", 4, 2)) == str(["BOOT", "HAST"]))
	var bad: Array[String] = []
	var dir := DirAccess.open("res://data/items")
	var count := 0
	for file in dir.get_files():
		if not file.ends_with(".tres"):
			continue
		var item: Resource = load("res://data/items/" + file)
		if item == null or String(item.get("display_name")) == "":
			continue
		count += 1
		var cells: Vector2i = item.bag_size()
		var chars := int((cells.x * 44 - 8) / 9)   # the bag's cell, inset, and the 12 px font's glyph
		var rows := int((cells.y * 44 - 8) / 14)
		var lines := ItemText.bag_label(item.display_name, chars, rows)
		var joined := "".join(lines)
		if lines.size() > rows or joined.length() < mini(3, item.display_name.length()):
			bad.append(item.display_name)
		for line in lines:
			if line.length() > chars or line.length() < 2:   # one letter alone on a line is unreadable
				bad.append(item.display_name)
	_check("all %d items fit their boxes: %s" % [count, str(bad)], count > 20 and bad.is_empty())
	var seen: Array[String] = []
	for id: StringName in StatusText.INFO:
		seen.append(String(StatusText.INFO[id]["short"]))
	_check("status labels are real short words, no two alike: %s" % str(seen), seen.all(func(s: String) -> bool: return s.length() >= 3 and s.length() <= 4 and seen.count(s) == 1))

## The dice and the toast draw above the HUD and panels, below every window. z_index can't cross CanvasLayers, so they must share the UI's.
func _layers() -> void:
	var scene: Node = load("res://scenes/battle.tscn").instantiate()
	scene.set_script(null)
	root.add_child(scene)
	var ui: CanvasLayer = scene.get_node("UI")
	var holder := Control.new()
	ui.add_child(holder)
	ui.move_child(holder, ui.get_node("HUD").get_index() + 1)
	var director: Node = load("res://scripts/battle/combat_director.gd").new()
	_check("the dice fit on the outer left when there's room", director.roll_fits_beside(Rect2(500, 100, 320, 128), 100.0, true, 1920.0))
	_check("the dice fit on the outer right when there's room", director.roll_fits_beside(Rect2(500, 100, 320, 128), 100.0, false, 1920.0))
	_check("no room on the left: they go on top", not director.roll_fits_beside(Rect2(50, 100, 320, 128), 100.0, true, 1920.0))
	_check("no room on the right: they go on top", not director.roll_fits_beside(Rect2(1550, 100, 320, 128), 100.0, false, 1920.0))
	scene.add_child(director)
	director._build_toast()
	var card: Control = director._roll_card(0)
	_check("before moving, the dice sit on a layer above the UI", card.get_canvas_layer_node().layer > ui.layer)
	director.use_overlay(holder)
	var late: Control = director._roll_card(1)
	_check("after moving, they share the UI's layer", card.get_canvas_layer_node() == ui and late.get_canvas_layer_node() == ui)
	for window_name in ["EquipmentWindow", "ReactionPrompt", "BattleBanner"]:
		_check("%s draws over the dice" % window_name, ui.get_node(window_name).get_index() > holder.get_index())
	_check("the dice draw over the HUD and panels", holder.get_index() > ui.get_node("HUD").get_index() and holder.get_index() > ui.get_node("WorldPanels").get_index())
	var toast: Control = director._toast_panel
	director.free()
	await process_frame
	_check("an ended director takes its dice with it", not is_instance_valid(card) and not is_instance_valid(toast))
	scene.free()

## The real HUD, driven the way a player drives it: the card comes up on selecting, not on picking a target.
func _hud_flow(mage: Unit) -> void:
	var scene: Node = load("res://scenes/battle.tscn").instantiate()
	scene.set_script(null)   # the scene's nodes without battle_view.gd: no battle starts, no world, no save
	root.add_child(scene)
	var hud: Node = scene.get_node("BattleUI")
	await process_frame
	mage.ap = mage.max_ap
	hud.set_context(mage, true, true)
	await process_frame
	var panel = hud._active_panel
	_check("no card before anything is selected", not panel.has_card())
	var first := -1
	for i in mage.abilities.size():
		if mage.can_use(mage.abilities[i]):
			first = i
			break
	_check("the mage has an ability to select", first >= 0)
	if first < 0:
		scene.free()
		return
	var aim_camera := Camera3D.new()
	scene.add_child(aim_camera)
	aim_camera.position = Vector3(0.0, 0.0, 10.0)
	hud.setup(aim_camera, func(_subject: Variant) -> Vector3: return Vector3.ZERO, 0.5)
	hud._on_action_picked(first)
	await process_frame
	_check("selecting shows the card at once", panel.has_card())
	var keep = panel._card
	hud.set_aim_tier(1)
	_check("the same card stays while aiming", panel._card == keep)
	hud.aim_cancelled()
	await _real(0.25)
	_check("backing out sends it away", not panel.has_card())
	hud._on_action_picked(first)
	await process_frame
	hud.begin_confirm(null, Vector2i.ZERO, {})
	await process_frame
	_check("picking a target keeps the same card", panel.has_card() and hud.state_name() == "CONFIRM")
	hud._on_target_confirm_pressed()
	await process_frame
	_check("committing keeps the card up", panel.has_card())
	_check("and empties its cost", panel._card._cost_row._pips.has(-3))
	hud._on_attack_resolved()
	await _real(0.4)
	_check("after the attack it follows the rules for selection again", hud.state_name() in ["TARGET_SELECT", "ROOT_MENU", "LOG_PLAYING"])

	hud._bar.visible = false
	hud._gained_energy = 0
	var layer: Node = panel.get_parent()
	var before := layer.get_child_count()
	var victim := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.ENEMY, Vector2i.ONE)
	hud.fly_energy(mage, victim, 2)
	_check("an earned pip sets off", layer.get_child_count() == before + 1)
	_check("the Battery waits while the hotbar is hidden", hud._gained_energy == 1)
	var pip: Control = layer.get_child(layer.get_child_count() - 1)
	var flying := false
	var start: Vector2 = pip.position
	for i in 30:
		await _real(0.03)
		if not is_instance_valid(pip):
			break
		flying = flying or (pip.visible and pip.position != start)
	_check("it arcs away from the victim", flying)
	await _real(0.3)
	_check("then it is gone", not is_instance_valid(pip))
	_check("still held for the Battery", hud._gained_energy == 1)
	hud._bar.visible = true
	hud._flush_energy()
	_check("the Battery lights it when the hotbar returns", hud._gained_energy == 0)

	hud._turn_tab.announce("Mage's turn", Color.WHITE)
	_check("a turn tab starts above the screen", hud._turn_tab.visible and hud._turn_tab.position.y < 0.0)
	await _real(0.25)
	_check("it drops in", hud._turn_tab.position.y >= 0.0)
	await _real(1.0)
	_check("and goes away by itself", not hud._turn_tab.visible)
	scene.free()

## Waits real seconds, whatever Engine.time_scale is.
func _real(seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await process_frame
