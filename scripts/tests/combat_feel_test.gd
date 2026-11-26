extends SceneTree
## godot --headless -s res://scripts/tests/combat_feel_test.gd  The HUD's reactions to an attack: the HP chip, and the panel motions landing through a hit-stop.
## Prints PASS / FAIL lines.

const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const DiamondPortrait = preload("res://ui/hud/diamond_portrait.gd")
const EffectChip = preload("res://ui/hud/effect_chip.gd")
const HudDivider = preload("res://ui/hud/hud_divider.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const TurnChip = preload("res://ui/hud/turn_chip.gd")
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
	for _i in 5:   # warm up: the first headless frames can take a second, and real-time chips would swallow it
		await process_frame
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
	# Warm up: the first frames after loading the panel can take a second headless, and a tween that ignores the time
	# scale would swallow that whole delta and finish the recoil before it is measured.
	for _i in 5:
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
	# Owner, 2026-11-17: while aiming the card shows only its top (name, cost, stats) so the board stays in view; Alt opens the rules.
	var compact_h: float = panel._card.size.y
	_check("the card beside the unit is compact (%d px)" % compact_h, compact_h < 250.0)
	_check("a compact card hides its rules", not panel._card.is_full())
	panel.set_card_full(true)
	await process_frame
	_check("Alt opens the full card", panel._card.is_full() and panel._card.size.y >= AbilityCard.CARD_H)
	panel.set_card_full(false)
	await process_frame
	_check("letting go of Alt folds it back (%d px)" % panel._card.size.y, is_equal_approx(panel._card.size.y, compact_h))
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
	# The target's panel never covers the acting unit's panel and its open card (screenshot 2026-11-17: Kit's card under
	# the Crossbowman's panel). Kit's panel + card at x 830..1150; the Crossbowman stands right of it, its left side would cover them.
	var vp := Vector2(1517, 959)
	var kit := Rect2(830, 200, 320, 690)
	var crossbow: int = panel.avoid_side(panel.PanelSide.LEFT, 760.0, 1300.0, 330.0, 136.0, vp, kit)
	_check("a hover panel moves off the acting unit's card", crossbow == panel.PanelSide.RIGHT)
	_check("a free side is kept", panel.avoid_side(panel.PanelSide.LEFT, 200.0, 600.0, 330.0, 136.0, vp, kit) == panel.PanelSide.LEFT)
	var screen_panel := Control.new()   # a run screen's SpatialPanel has no is_active() (crash 2026-11-17)
	screen_panel.position = Vector2(100, 50)
	screen_panel.size = Vector2(300, 400)
	panel.opposite_of = screen_panel
	_check("a run screen as the other panel is avoided, not called", panel._avoid_rect() == Rect2(100, 50, 300, 400))
	panel.opposite_of = null
	screen_panel.free()
	_check("nothing to avoid keeps the side", panel.avoid_side(panel.PanelSide.LEFT, 760.0, 1300.0, 330.0, 136.0, vp, Rect2()) == panel.PanelSide.LEFT)
	panel._side = panel.PanelSide.LEFT
	panel._apply_side()
	_check("the name and HP number share the frame's top row", panel._name.get_parent() == panel._hp_number.get_parent())
	_check("only the armor and barrier bars stop short of the portrait", panel._hp.end_trim == 0.0 and panel._armor.end_trim > 0.0 and panel._barrier.end_trim == panel._armor.end_trim)
	# Owner, 2026-11-17: the Armor and Barrier bars hold their points inside, so they are tall enough for the font, and the
	# frame grew to fit them (H_BASE 136) rather than matching the HP plate.
	_check("the armor and barrier plates match, with room for their numbers inside", is_equal_approx(panel._armor.bar_height, panel._barrier.bar_height) and panel._armor.bar_height >= float(StatBar.FONT) and panel._armor.numbers_inside and panel._barrier.numbers_inside)
	panel.unfold_card()
	_check("the card starts folded away", is_equal_approx(panel.size.y, float(profile_h)))
	_check("the profile stays up with it", panel._flat.visible)
	var kick_at: float = panel._fold_open
	panel.feel_recoil(1.0, 1)
	await _real(0.3)
	_check("a blow doesn't stop it opening", panel._fold_open == 1.0 and kick_at < 1.0)
	_check("it opens below the profile, and the picture is at rest", panel.size.y > float(profile_h) + 100.0 and screen.position.is_equal_approx(Vector2.ZERO) and screen.scale.is_equal_approx(Vector2.ONE))
	_check("the card sits under the profile", panel._card.position.y > 100.0 and panel._flat.offset_bottom < -100.0)   # compact card: about 185 px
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
	await _skill_offer(mage)
	await _event_panel_shrinks(mage)
	await _side_card()
	await _member_pages_match()
	await _below_layout()
	await _member_pages(mage)
	await _gear_in_fight(mage)

	var typed := load("res://ui/hud/unit_panel_3d.tscn").instantiate() as Control
	root.add_child(typed)
	await process_frame
	typed.show_card(AbilityText.tooltip(mage, arc))
	await process_frame
	await process_frame
	var words: RichTextLabel = typed._card._pages[0]
	_check("the tilted card's text types in", words.visible_ratio < 1.0)
	await _real(0.5)
	_check("and finishes quickly", words.visible_ratio == 1.0)
	typed._card.select(1)
	_check("a new tier types in too", typed._card._pages[1].visible_ratio < 1.0)
	await _real(0.5)
	var quiet := AbilityText.tooltip(mage, arc)
	quiet["type_in"] = false
	typed.show_card(quiet)
	await process_frame
	await process_frame
	_check("a refreshed card doesn't type again", typed._card._pages[0].visible_ratio == 1.0)
	typed.free()
	var hover: AbilityCard = AbilityCard.new(AbilityText.tooltip(mage, arc))
	root.add_child(hover)
	await process_frame
	await process_frame
	_check("a hover tooltip doesn't type", hover._pages[0].visible_ratio == 1.0)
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

## Names in a small slot: readable, and inside their box for every item in the game.
func _labels() -> void:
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
		var chars := int((44 - 8) / 6)   # a 44 px slot, inset, and the 8 px font's glyph (HotbarSlot.NAME_FONT)
		var rows := int((44 - 8) / 8)
		var lines: PackedStringArray = UnitView._short(item.display_name).split("\n")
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
	# Owner, 2026-11-17: the log names the action, so no toast repeats it at the top; an Opportunity Attack still gets one.
	_check("an action's name is not toasted over the log", CombatDirector.toast_text("", ElectricSpells.chain_arc()) == "")
	_check("an Opportunity Attack is still toasted", CombatDirector.toast_text("reaction", ElectricSpells.chain_arc()) == "Opportunity Attack")
	# Owner, 2026-11-17: the turn order never cuts a name with dots.
	_check("a short name fits whole", TurnChip.chip_name("Goblin", "") == "Goblin" and TurnChip.chip_name("Deserter", "") == "Deserter")
	_check("a name too long at 16 px uses its short name or last word", TurnChip.chip_name("Goblin Archer", "") == "Archer" and TurnChip.chip_name("Crossbowman", "Xbowman") == "Xbowman")
	_check("a name too long keeps its last word", TurnChip.chip_name("Ancient Goblin Archer", "") == "Archer")
	_check("a set short name wins when the name is too long", TurnChip.chip_name("Ancient Goblin Archer", "Old Archer") == "Old Archer")
	_check("every enemy's chip name fits its chip", _enemy_names_fit())
	# Owner, 2026-11-17: overworld hints and messages use the same tab line as the battle log.
	var tab_line: Control = load("res://ui/hud/battle_log.tscn").instantiate()
	root.add_child(tab_line)
	var xhud: Control = load("res://ui/explore/explore_hud.gd").new()
	root.add_child(xhud)
	xhud.tab_log = tab_line
	xhud.hint("Well: fills one flask charge. Once.")
	_check("a hover hint shows at once in the tab", tab_line.visible_text() == "Well: fills one flask charge. Once." and not xhud._line_panel.visible)
	xhud.say("You flee.")
	_check("a message plays in the tab", tab_line.is_busy())
	xhud.free()
	tab_line.free()
	var log_box: Control = load("res://ui/hud/battle_log.tscn").instantiate()
	_check("the log shows one line, as a rule", log_box.VISIBLE_LINES == 1)
	_check("long text plays out in pieces that fit", str(log_box.fit_chunks("A dead man, one small wound, in the back. A dagger did that.", 252.0, 12.0)) == str(["A dead man, one small", "wound, in the back. A", "dagger did that."]))
	_check("a line break starts a new piece", str(log_box.fit_chunks("The Fallen Tower\nA dead man.", 600.0, 12.0)) == str(["The Fallen Tower", "A dead man."]))
	# One line per entry, never wrapped: a long entry shows its main part, the breakdown on hover.
	_check("a damage line splits into main and detail", log_box.split_line("Hit! Goblin takes 20 damage: 8 (1d8), +8 DEX, +4 Strong") == ["Hit! Goblin takes 20 damage", "8 (1d8), +8 DEX, +4 Strong"])
	_check("a short line stays whole", log_box.split_line("Goblin falls") == ["Goblin falls", ""])
	_check("a name: action line stays whole", log_box.split_line("Goblin: Scimitar on Assassin") == ["Goblin: Scimitar on Assassin", ""])
	log_box.free()
	director.free()
	await process_frame
	_check("an ended director takes its dice with it", not is_instance_valid(card) and not is_instance_valid(toast))
	scene.free()

## Owner, 2026-11-17: stats and skills each have their own spatial panel, like the gear one.
func _member_pages(mage: Unit) -> void:
	var sp: VBoxContainer = load("res://ui/spatial/pages/skills_page.gd").new()
	sp.unit = mage
	root.add_child(sp)
	await process_frame
	var used := 0
	for a in mage.memorized_skills():
		used += int(a.memory_cost)
	_check("skills: memory reads used/slots", sp._memory_head.text == "Memory  %d/%d" % [used, mage.skill_slots])
	_check("skills: memory cells, a hotbar cell each, empty ones for free memory", sp._memory_row.get_child_count() == mage.memorized_skills().size() + maxi(mage.skill_slots - used, 0))
	_check("skills: every learned skill shows", sp._learned_row.get_child_count() == mage.learned_skills().size())
	var cards := []
	sp.entry_selected.connect(func(tip: Dictionary) -> void: cards.append(tip))
	if not mage.learned_skills().is_empty():
		var a = mage.learned_skills()[0]
		sp._pick(a)
		_check("skills: picking one unfolds its card", cards.size() == 1 and String(cards[0].get("title", "")) == a.display_name)
		var was: bool = mage.is_memorized(a)
		sp._toggle()
		_check("skills: Memorize / Forget flips it", mage.is_memorized(a) != was or not was)
		sp.editable = false   # another unit, or not its turn in a fight
		sp.refresh()
		_check("skills: only to look at when not editable", sp._act.disabled)
	# Owner, 2026-11-19 ("how can I see the level of Ranger, Cinder ..."): the skills panel lists the unit's disciplines, with
	# the stat they use and their rank, as the old window's Skills page did.
	var ranked: Array = mage.discipline_ranks.keys().filter(func(id) -> bool: return mage.discipline_rank(id) > 0)
	var rows_text: Array = sp.discipline_rows().map(func(l: Label) -> String: return l.text)
	_check("skills: the disciplines and their ranks show (%s)" % str(rows_text), rows_text.size() == ranked.size() and (ranked.is_empty() or String(rows_text[0]).contains("RANK")))
	sp.free()
	var st: VBoxContainer = load("res://ui/spatial/pages/stats_page.gd").new()
	st.unit = mage
	root.add_child(st)
	await process_frame
	_check("stats: HP, Armor, Barrier, five mods, six numbers", st._vitals.get_child_count() == 6 and st._mods.get_child_count() == 10 and st._stats.get_child_count() == 12)
	# Owner, 2026-11-19 ("yes, add statuses"): what is on the unit now, as the old window showed: Shred / Fracture stacks, then
	# statuses and item states, one cell each with its count; a picked cell's explanation opens as the preview.
	_check("stats: nothing on the unit, the section says so", st.status_cells().is_empty() and st._status_none.visible)
	mage.armor_shred_stacks = 2
	mage.statuses[&"burning"] = 2
	st.refresh()
	await process_frame
	const StatusTextRef = preload("res://ui/inventory/status_text.gd")
	_check("stats: one cell per stack and status (%d, want %d)" % [st.status_cells().size(), StatusTextRef.entries(mage).size()], st.status_cells().size() == StatusTextRef.entries(mage).size() and st.status_cells().size() >= 2)
	var tips := []
	st.entry_selected.connect(func(tip: Dictionary) -> void: tips.append(tip))
	st.status_cells()[0].picked.emit(0)
	_check("stats: picking a cell opens its explanation (%s)" % str(tips.map(func(t) -> String: return String(t.get("title", ""))))  , tips.size() == 1 and String(tips[0].get("title", "")) == "Armor Shred")
	mage.armor_shred_stacks = 0
	mage.statuses.erase(&"burning")
	st.free()

class StubFight extends RefCounted:
	var calls: Array = []
	func move_item(_u, from_slot: int, to_slot: int) -> bool:
		calls.append(["move", from_slot, to_slot])
		return true
	func swap_weapons(_u) -> bool:
		calls.append(["swap"])
		return true

## Owner, 2026-11-17: the gear panel is the fight's bag too, with the fight's rules: 1 AP a move through the battle, weapon onto
## weapon swaps, no bag (items can't change hands), and another unit's gear only to look at.
func _gear_in_fight(mage: Unit) -> void:
	const Equipment = preload("res://scripts/inventory/equipment.gd")
	var fight := StubFight.new()
	var gp: VBoxContainer = load("res://ui/spatial/pages/gear_page.gd").new()
	gp.unit = mage
	gp.fight = fight
	gp.editable = true
	root.add_child(gp)
	await process_frame
	_check("gear in a fight: no bag", not gp._bag_list.visible and not gp._bag_head.get_parent().visible)
	_check("gear in a fight: the cost is said", gp._fight_note.visible and gp._fight_note.text.contains("AP"))
	gp._slot_pressed(Equipment.Slot.PRIMARY)
	gp._slot_pressed(Equipment.MAIN_SLOTS[0])
	_check("gear in a fight: a move goes through the battle (%s)" % str(fight.calls), fight.calls == [["move", Equipment.Slot.PRIMARY, Equipment.MAIN_SLOTS[0]]])
	fight.calls.clear()
	gp._slot_pressed(Equipment.Slot.PRIMARY)
	gp._slot_pressed(Equipment.Slot.SECONDARY)
	_check("gear in a fight: weapon onto weapon swaps", fight.calls == [["swap"]])
	fight.calls.clear()
	gp.editable = false
	gp.refresh()
	gp._slot_pressed(Equipment.Slot.PRIMARY)
	gp._slot_pressed(Equipment.MAIN_SLOTS[0])
	_check("gear in a fight: not its turn, only to look at (no Remove; the footer and Close stay)", fight.calls.is_empty() and not gp._to_bag.visible and gp.get_node("Footer").visible)
	gp.free()

## Owner, 2026-11-17: a panel too wide for either side of its unit goes below it, the unit's diamond centred on top.
func _below_layout() -> void:
	const SpatialPanel = preload("res://ui/spatial/spatial_panel.gd")
	_check("a panel that fits beside its unit stays beside", SpatialPanel.choose_side(SpatialPanel.PanelSide.RIGHT, 300.0, 700.0, 400.0, 1500.0) == SpatialPanel.PanelSide.RIGHT)
	_check("too wide for either side, it goes below", SpatialPanel.choose_side(SpatialPanel.PanelSide.RIGHT, -900.0, 1100.0, 1000.0, 1500.0) == SpatialPanel.PanelSide.BELOW)
	var sp: Control = SpatialPanel.new()
	root.add_child(sp)
	await process_frame
	var page := Control.new()
	page.custom_minimum_size = Vector2(900, 200)
	sp.set_page(page)
	sp._side = SpatialPanel.PanelSide.BELOW
	sp._side_applied = true
	await sp.relayout()
	sp._apply_side()
	var mid: float = sp._portrait.position.x + DiamondPortrait.SIZE * 0.5
	_check("below: the diamond is centred on the panel", absf(mid - sp._total_w * 0.5) <= 1.0)
	_check("below: the frame sits under the diamond", sp._frame.position.y >= DiamondPortrait.SIZE * 0.5 - 1.0 and absf(sp._frame.position.x + sp._frame_w * 0.5 - sp._total_w * 0.5) <= 1.0)
	_check("below: it faces the camera, untilted", is_zero_approx(float(sp._material.get_shader_parameter("taper"))))
	sp.free()

## Owner, 2026-11-18 ("consistency of skills, inventory and stats ... follow the stats"): the three member pages are built
## alike: the member row, 8 apart, the page's own action (if any) on a full-width row, then a rule and a footer of the other
## two pages and Close, in one order, in full words. And one panel width.
func _member_pages_match() -> void:
	var want := {"stats": ["Gear", "Skills", "Close"], "gear": ["Skills", "Stats", "Close"], "skills": ["Gear", "Stats", "Close"]}
	for kind: String in want:
		var page: VBoxContainer = load("res://ui/spatial/pages/%s_page.gd" % kind).new()
		root.add_child(page)
		await process_frame
		var footer: Node = page.get_node_or_null("Footer")
		var texts: Array = footer.get_children().map(func(b: Button) -> String: return b.text) if footer != null else []
		_check("%s page: footer is the other two pages and Close (%s)" % [kind, str(texts)], texts == want[kind])
		_check("%s page: footer words in full, nothing clipped" % kind, footer != null and footer.get_children().all(func(b: Button) -> bool: return not b.clip_text))
		_check("%s page: rows 8 apart, like stats" % kind, page.get_theme_constant("separation") == 8)
		page.queue_free()
	var host_src := FileAccess.get_file_as_string("res://scripts/explore/screen_host.gd")
	var body := host_src.substr(host_src.find("func _open_member"), 900)
	_check("member panels share one width", body.contains("set_frame_width(MEMBER_FRAME_W)"))
	# Owner, 2026-11-18: a picked skill previews like an item: its own panel on the member's left (W) with its diamond, not a
	# card hung under the skills panel. The preview panel is its frame, so the card drops its own.
	var skills_body := host_src.substr(host_src.find("&\"skills\":"), 700)
	_check("a picked skill opens as a preview with its diamond", skills_body.contains("show_card(") and skills_body.contains("\"letter\"") and skills_body.contains("\"bare\""))
	# Owner, 2026-11-18: in the skills panel the preview is the full card (rules, tier pages), not the compact one.
	_check("the skills panel's preview is the full card", skills_body.contains("shown[\"compact\"] = false"))
	var member_body2 := host_src.substr(host_src.find("func _open_member"), host_src.find("func _on_member_page") - host_src.find("func _open_member"))
	_check("a member panel frames the camera so a full card fits above the member", member_body2.contains("_frame_rig(") and member_body2.contains("MEMBER_LIFT_PX"))
	var arc := ElectricSpells.chain_arc()
	var mage := Unit.new(load("res://data/units/mage.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	var tip := AbilityText.tooltip(mage, arc)
	tip["bare"] = true
	var bare: Control = AbilityCard.new(tip)
	_check("a bare skill card has no frame of its own", bare._frame.get_theme_stylebox("panel") is StyleBoxEmpty)
	bare.free()
	# Owner, 2026-11-18 ("when rotating the camera ... it does not center at unit"; then "it does not look seamless"): the
	# camera's aim point sits a fixed offset from the member; while the camera turns, the aim point turns around the member
	# with it, every frame, so the member stays put on screen through the whole turn. No catch-up after.
	const PanelRig = preload("res://ui/spatial/panel_rig.gd")
	var member := Vector3(4.0, 1.0, 6.0)
	var off := Vector3(0.0, 0.0, 2.0)
	_check("aim point: as framed when the camera has not turned", PanelRig.home_at(member, off, 45.0, 45.0).is_equal_approx(member + off))
	var quarter := PanelRig.home_at(member, off, 45.0, 135.0)
	_check("aim point: a quarter turn turns it a quarter round the member (%s)" % quarter, quarter.is_equal_approx(member + off.rotated(Vector3.UP, deg_to_rad(90.0))))
	var mid := PanelRig.home_at(member, off, 45.0, 80.0)
	_check("aim point: mid-turn it stays the same distance from the member", is_equal_approx(Vector2(mid.x - member.x, mid.z - member.z).length(), 2.0))

## Owner, 2026-11-18 (layout rule, docs/ui/spatial_ui.md 0): three slots in a diamond around the member, one distance R from
## them. W: the preview's diamond; E: the profile's (or the member's own panel's); S: the centre panel's, straight below.
## Each panel is placed by its diamond, so opening, closing or growing one never moves another.
const MEMBER := Vector3(0.0, 1.2, -9.0)

func _side_card() -> void:
	const SpatialPanel = preload("res://ui/spatial/spatial_panel.gd")
	const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
	const PanelRig = preload("res://ui/spatial/panel_rig.gd")
	var cam := Camera3D.new()
	root.add_child(cam)
	var rig := func() -> Vector3: return MEMBER
	var centre: Control = SpatialPanel.new()
	root.add_child(centre)
	centre.set_middle()
	var page := VBoxContainer.new()
	for i in 6:
		var row := Label.new()
		row.text = "Item row %d" % i
		page.add_child(row)
	centre.set_page(page)
	centre.track(cam, func() -> Vector3: return Vector3(1.5, 0.5, -9.0), 0.5)   # the trader, off to the side
	centre.set_rig(rig, PanelRig.Slot.S)
	centre.open()
	var prof: Control = load("res://ui/hud/unit_panel_3d.tscn").instantiate()
	root.add_child(prof)
	prof.track(cam, rig, 0.45)
	prof.set_rig(rig, PanelRig.Slot.E)
	prof.show_panel()
	for _i in 4:
		await process_frame
	await centre.relayout()
	await process_frame
	var m: Vector2 = cam.unproject_position(MEMBER) + Vector2(0.0, PanelRig.shift_y)
	var want_s := PanelRig.point(m, PanelRig.Slot.S)
	var want_e := PanelRig.point(m, PanelRig.Slot.E)
	# Owner, 2026-11-18 ("update every centre spatial to be like this at the bottom"): a centre panel docks at the screen's
	# bottom centre, 8 clear, like the attack preview; the side panels stay on the member.
	var cvp: Vector2 = centre.get_viewport_rect().size
	var cframe := Rect2(centre.position + centre._frame.position, centre._frame.size)
	_check("rig: the centre panel docks at the bottom, 8 clear (bottom %.0f of %.0f)" % [centre.position.y + centre.size.y, cvp.y], absf(centre.position.y + centre.size.y - (cvp.y - 8.0)) <= 2.0)
	_check("rig: and centred across the screen (frame centre %.0f of %.0f)" % [cframe.get_center().x, cvp.x], absf(cframe.get_center().x - cvp.x * 0.5) <= 2.0)
	_check("rig: the profile's diamond sits on the member's right (%s, want %s)" % [prof.diamond_point(), want_e], prof.diamond_point().distance_to(want_e) <= 2.0)
	var before := [centre.position, prof.position]
	centre.show_card(TooltipCard.build_flat({"title": "Oil Flask", "subtitle": "Consumable", "footer": ["Lamp oil, mostly. The smell says otherwise."], "keywords": ["Physical"]}), {"letter": "O", "accent": Palette.ACCENT})
	for _i in 4:
		await process_frame
	await centre.relayout()
	await process_frame
	var pv: Control = centre._companion
	_check("rig: the preview is its own panel", pv != null and pv.is_open())
	if pv != null:
		var want_w := PanelRig.point(m, PanelRig.Slot.W)
		_check("rig: the preview's diamond sits on the member's left (%s, want %s)" % [pv.diamond_point(), want_w], pv.diamond_point().distance_to(want_w) <= 2.0)
		_check("rig: the preview's diamond is the item's", pv._portrait._view.get("letter", "") == "O")
		_check("rig: the preview's frame fits the side slot's height (%.0f <= %.0f)" % [pv._frame.size.y, PanelRig.SIDE_MAX_H], pv._frame.size.y <= PanelRig.SIDE_MAX_H)
		_check("rig: the side diamonds sit close beside the member (%.0f px)" % absf(pv.diamond_point().x - m.x), absf(pv.diamond_point().x - m.x) <= 120.0)
		# Owner, 2026-11-18 ("the center is too far still"): one distance all round, so the side panels share a bottom line just
		# under the member and grow upward, leaving room for the centre panel close below.
		_check("rig: the preview and the profile share a bottom line (preview %.0f, profile %.0f)" % [pv.position.y + pv._frame.size.y, prof.position.y + prof.H_BASE],
				absf(pv.position.y + pv._frame.size.y - (prof.position.y + prof.H_BASE)) <= 2.0)
		_check("rig: a true diamond, the centre as close as the sides (%.0f, %.0f)" % [want_s.y - m.y, want_w.x - m.x], is_equal_approx(want_s.y - m.y, absf(want_w.x - m.x)))
		# What shows: each frame, and each diamond (a diamond, not its box: two diamonds meet only if their centres are closer
		# than two radii along the diagonal).
		var frames := {
			"centre": Rect2(centre.position + centre._frame.position, centre._frame.size),
			"preview": Rect2(pv.position + pv._frame.position, pv._frame.size),
			"profile": Rect2(prof.position + Vector2(prof.FLAT_W - prof.FRAME_W, 0.0), Vector2(prof.FRAME_W, prof.H_BASE)),
		}
		var hits := []
		for k: String in ["preview", "profile"]:
			if frames[k].intersects(frames["centre"]):
				hits.append(k + " frame")
		var dc: Vector2 = centre.diamond_point()
		for k in [["preview", pv.diamond_point()], ["profile", prof.diamond_point()]]:
			var d: Vector2 = (k[1] as Vector2) - dc
			if absf(d.x) + absf(d.y) < 112.0:
				hits.append(k[0] + " diamond")
		_check("rig: no frame or diamond covers another %s" % str(hits), hits.is_empty())
	_check("rig: opening the preview moves nothing (%s, then %s)" % [str(before), str([centre.position, prof.position])], before == [centre.position, prof.position])
	_check("rig: nothing hangs below the centre panel", centre._card == null)
	centre.show_card(null)
	for _i in 3:
		await process_frame
	_check("rig: no item, no preview", pv == null or not pv.is_open())
	_check("rig: closing the preview moves nothing", before == [centre.position, prof.position])
	centre.queue_free()
	prof.queue_free()
	cam.queue_free()
	var flat: Control = TooltipCard.build_flat({"title": "Hide Patch", "subtitle": "Item", "keywords": ["Physical"]})
	var boxes := flat.find_children("*", "PanelContainer", true, false)
	var texts := flat.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	_check("the side card's content has no frames of its own, its keyword written under it (%s)" % str(texts),
			not flat is PanelContainer and boxes.is_empty() and texts.has("PHYSICAL"))
	flat.free()

## Bug, owner 2026-11-18 (the hub menu came up wide, its rows crammed on the left): the run opens on a skill offer, whose
## card row widens the event panel; the next card (the hub's menu) must bring it back to its own width.
func _event_panel_shrinks(mage: Unit) -> void:
	const SpatialPanel = preload("res://ui/spatial/spatial_panel.gd")
	const W := 380   # a panel's given width
	var sp: Control = SpatialPanel.new()
	root.add_child(sp)
	sp.set_frame_width(W)
	var ec: Control = load("res://scenes/run/encounter_card.tscn").instantiate()
	sp.set_page(ec)
	ec.make_compact(sp.page_width())
	var opts: Array = []
	for k in 3:
		opts.append({"id": StringName("s%d" % k), "label": "Skill", "card": AbilityText.tooltip(mage, mage.abilities[k % mage.abilities.size()])})
	opts.append({"id": &"later", "label": "Later"})
	ec.show_choice("New Skill", "", "Take one.", opts)
	for _i in 4:
		await process_frame
	await sp.relayout()
	var wide: int = sp._frame_w
	ec.show_choice("Hub", "The camp where it began.", "Safe zone", [{"id": &"rest", "label": "Rest"}, {"id": &"leave", "label": "Move on"}])
	for _i in 4:
		await process_frame
	await sp.relayout()
	_check("the event panel goes back to its own width after a wide skill offer (%d, then %d)" % [wide, sp._frame_w], wide > W and sp._frame_w == W)
	sp.queue_free()
	await process_frame
	# Owner, 2026-11-18: the hub's menu, the shop and the campfire open in the middle, under what they belong to, their
	# content centred in the frame.
	var cam := Camera3D.new()
	root.add_child(cam)
	var mid: Control = SpatialPanel.new()
	mid.middle = true
	root.add_child(mid)
	mid.set_frame_width(W)
	var page := Control.new()
	mid.set_page(page)
	page.custom_minimum_size = Vector2(120, 60)   # narrower than the frame gives
	mid.track(cam, func() -> Vector3: return Vector3(0.0, 0.0, -6.0), 0.5)
	mid.open()
	for _i in 4:
		await process_frame
	await mid.relayout()
	_check("a middle panel goes under its anchor even where it fits beside", mid.current_side() == SpatialPanel.PanelSide.BELOW)
	var fr: Rect2 = mid._frame.get_rect()
	var pr := Rect2(page.get_global_rect().position - mid._flat.get_global_rect().position, page.size)
	_check("a middle panel centres its content in the frame (frame %s, page %s)" % [fr, pr], absf(pr.get_center().x - fr.get_center().x) <= 1.0)
	mid.queue_free()
	cam.queue_free()
	# Owner, 2026-11-18: the middle panels (event card, shop, campfire) share one wider width.
	# (screen_host.gd needs RunState, so it is read as text here, not loaded.)
	var shared: Control = SpatialPanel.new()
	root.add_child(shared)
	shared.set_middle()
	_check("set_middle: in the middle at the shared width, wider than a side screen (%d)" % shared._base_w,
			shared.middle and shared._base_w == SpatialPanel.MIDDLE_W and SpatialPanel.MIDDLE_W > 316)
	shared.queue_free()
	var host_src := FileAccess.get_file_as_string("res://scripts/explore/screen_host.gd")
	var uses := []
	# Owner, 2026-11-18: the spoils in the middle like the shop. A member's panels stay beside the member.
	var member_body := host_src.substr(host_src.find("func _open_member"), 700)
	_check("a member's panels stay beside the member, not in the middle", not member_body.contains("set_middle()"))
	for fn in ["func open_campfire", "func attach_card", "func open_shop", "func open_reward"]:
		var body := host_src.substr(host_src.find(fn), 600)
		uses.append(body.contains("set_middle()"))
	_check("the event card, campfire and shop all use the shared middle width: %s" % str(uses), uses.all(func(u: bool) -> bool: return u))
	# The member's profile beside a middle panel: blocked on both sides, it rises above the panel instead of covering it.
	const UnitPanel3D = preload("res://ui/hud/unit_panel_3d.gd")
	var shop := Rect2(800, 420, 300, 400)
	var y: float = UnitPanel3D.clear_of(Rect2(1000, 380, 320, 120), shop)
	_check("a profile blocked on both sides rises above the middle panel (y %.0f)" % y, y + 120.0 <= shop.position.y)
	_check("a profile already clear stays where it is", is_equal_approx(UnitPanel3D.clear_of(Rect2(100, 380, 320, 120), shop), 380.0))

## Owner, 2026-11-17: a level-up skill offer is three compact skill cards, the same card as the hotbar's, each with a Take
## button, and Later. No wall of text.
func _skill_offer(mage: Unit) -> void:
	var ec: Control = load("res://scenes/run/encounter_card.tscn").instantiate()
	root.add_child(ec)
	await process_frame
	var opts: Array = []
	var ids: Array[StringName] = [&"a", &"b", &"c"]
	for k in 3:
		var tip := AbilityText.tooltip(mage, mage.abilities[k % mage.abilities.size()])
		var rows: Array = (tip["stat_rows"] as Array).duplicate()
		for _i in k:   # cards with different numbers of rows, as real offers have
			rows.append(["Memory", "1"])
		tip["stat_rows"] = rows
		opts.append({"id": ids[k], "label": "Skill %d" % k, "card": tip})
	opts.append({"id": &"later", "label": "Later"})
	var picked := []
	ec.chosen.connect(func(id: StringName) -> void: picked.append(id))
	ec.show_choice("New Skill: Ysolde", "", "Take one. The others may come again.", opts)
	await process_frame
	var cards := ec.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is AbilityCard)
	_check("a skill offer shows three skill cards", cards.size() == 3 and cards.all(func(c) -> bool: return not c.is_full()))
	_check("each card has its Take button, then Later", ec._options.size() == 4 and ec._options[0].text == "[1] TAKE" and ec._options[3].text == "[4] LATER")
	_check("no wall of text", ec._text.text == "")
	await process_frame
	var heights: Array = cards.map(func(c) -> float: return snappedf(c._frame.size.y, 1.0))
	var takes: Array = ec._options.slice(0, 3).map(func(b) -> float: return snappedf(b.global_position.y, 1.0))
	_check("the offered cards are one height (%s)" % str(heights), heights.all(func(h) -> bool: return h == heights[0]))
	_check("their Take buttons line up (%s)" % str(takes), takes.all(func(y) -> bool: return y == takes[0]))
	ec._options[1].pressed.emit()
	_check("Take picks that skill", picked == [&"b"])
	ec.free()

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
	# Owner, 2026-11-18: the turn order sits centred at the top; the "X's turn" tab drops in just under it.
	var turn_bar: Control = scene.get_node("%TurnOrderBar")
	await process_frame
	var vp_mid: float = turn_bar.get_viewport_rect().size.x * 0.5
	_check("the turn order is centred at the top (%.0f vs %.0f)" % [turn_bar.get_global_rect().get_center().x, vp_mid], absf(turn_bar.get_global_rect().get_center().x - vp_mid) <= 2.0 and turn_bar.global_position.y < 40.0)
	_check("the turn tab drops in under the turn order", hud.turn_tab_top() >= turn_bar.get_global_rect().end.y)
	# Owner, 2026-11-17 (docs/ui/hud_style_rules.md 4): fixed homes. The log strip and hotbar keep their places in a fight.
	var bar: Control = hud._bar
	var log_strip: Control = hud._log
	# Owner, 2026-11-17: the log and the attack preview live in one tab on top of the center hotbar frame, its width,
	# open at the bottom like the AP and Energy tabs. Showing or hiding it moves nothing.
	# Owner, 2026-11-18: the separators join into one grid. The block divider under the AP / Energy wall is the wall's line
	# carried on down; lines end on what they meet, no diamond caps.
	var blocks: Array = bar.center_box().find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is HudDivider and n.vertical)
	var ap_tab: Control = bar._ap_bar.get_parent().get_parent()
	var wall_x: float = ap_tab.global_position.x + ap_tab.size.x - HudStyle.FRAME_PX * 0.5
	var skill_div: Control = blocks[blocks.size() - 1]
	var div_x: float = skill_div.global_position.x + skill_div.line_rect().get_center().x
	_check("the block divider lines up with the wall above (%.1f vs %.1f)" % [div_x, wall_x], absf(div_x - wall_x) <= 1.0)
	_check("separators have no diamond caps", blocks.all(func(d) -> bool: return not d.caps))
	var forecast: Control = hud.get_node("%ForecastBox")
	_check("the log sits in the hotbar's tab", bar.tab_body().is_ancestor_of(log_strip))
	_check("the attack preview sits in the same tab", bar.tab_body().is_ancestor_of(forecast))
	var center_y: float = bar.center_box().global_position.y
	hud.log_line_pushed.emit("Goblin uses Scimitar")
	await process_frame
	await process_frame
	_check("the tab is as wide as the center frame", is_equal_approx(bar.top_tab().size.x, bar.center_box().size.x) and bar.top_tab().visible)
	_check("the tab opening moves nothing", is_equal_approx(bar.center_box().global_position.y, center_y))
	for _i in 120:   # play the line out, as a player's presses would, so the HUD is back at its root menu
		if not log_strip.is_busy():
			break
		log_strip.advance_input()
		await process_frame
	await process_frame
	_check("the log is played out", hud.state == hud.State.ROOT_MENU)
	# Owner, 2026-11-17: the tab never changes height and never hides in a fight: empty, a log line, or the attack preview.
	var tab_h: float = bar.top_tab().size.y
	_check("the log keeps its line once played", log_strip.visible_text().contains("Goblin uses Scimitar"))
	forecast.show_forecast({"ability": "Goblin: Scimitar on Assassin", "dmg_min": 4, "dmg_max": 13, "chance_text": "ROLL +6 VS AC 12 (94%)",
			"foot": "Advantage: alone with the target (Sword)
Strong: Sword vs unarmored +25%
On hit: +1 Combat Energy
Warning: a fourth line", "extra_targets": 0})
	await process_frame
	await process_frame
	_check("the preview takes the log's place", forecast.visible and not log_strip.visible)
	# Owner, 2026-11-17: the base is in the text tab, one line per row; every effect is its own chip tab with its value.
	var rows: Array = forecast.row_labels()
	_check("the preview is one line", rows.size() == 1 and rows[0].autowrap_mode == TextServer.AUTOWRAP_OFF)
	_check("the line: action, chance, damage", rows[0].text == "GOBLIN: SCIMITAR ON ASSASSIN   94%   DMG 4-13")
	_check("the roll is on hover", forecast.tooltip_text.contains("ROLL +6 VS AC 12 (94%)"))
	var chips: Array = bar.chip_strip().get_children()
	var chip_texts: Array = chips.map(func(c) -> String: return c.chip_text())
	# Owner, 2026-11-17: chips only for what changes this attack's odds, damage or result; the rest waits on the line's hover.
	_check("only the effects that matter are chips (%s)" % str(chip_texts), chip_texts == ["▲ ADV", "STRONG +25%"])
	_check("the rest is on the line's hover", forecast.tooltip_text.contains("On hit: +1 Combat Energy") and forecast.tooltip_text.contains("Warning: a fourth line"))
	_check("chip-worthy: odds, damage, position, a status on hit", ["Advantage: x", "Disadvantage: uphill", "Strong: Bow vs unarmored +25%", "Behind: +2", "High ground: +1", "On hit: Weakened I", "They cancel out"].all(func(l: String) -> bool: return EffectChip.important(l)))
	_check("not chip-worthy: energy, accuracy, item passives", not ["On hit: +1 Combat Energy", "Spends 1 Energy", "Accuracy: +5", "Every third hit slows", "First hit this turn: +2"].any(func(l: String) -> bool: return EffectChip.important(l)))
	_check("a chip's full text is on hover", chips[1].tooltip_text == "Strong: Sword vs unarmored +25%")
	_check("the chips sit above the text tab", bar.chip_strip().visible and bar.chip_strip().get_index() < bar.top_tab().get_index())
	_check("the tab keeps its height with the preview (%d, %d)" % [tab_h, bar.top_tab().size.y], is_equal_approx(bar.top_tab().size.y, tab_h) and bar.top_tab().visible)
	forecast.hide_forecast()
	await process_frame
	_check("the chips go with the preview", bar.chip_strip().get_child_count() == 0)
	_check("the log comes back when the preview goes", log_strip.visible and is_equal_approx(bar.top_tab().size.y, tab_h))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	_check("an empty log strip lets clicks through to the board", not hud.handle_input(click))
	var bar_y: float = bar.global_position.y
	var enemy := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i(3, 3))
	hud.set_context(enemy, false, false)
	await process_frame
	await process_frame
	_check("on the enemy's turn the hotbar stays, locked", bar.visible and bar.mode == bar.Mode.LOCKED)
	_check("and nothing at the bottom moves", is_equal_approx(bar.global_position.y, bar_y))
	hud.set_context(mage, true, true)
	await process_frame
	# Owner, 2026-11-17: memory is one click away. The side panel's Skills button opens the gear window on its Skills tab.
	var asked := []
	hud.skills_requested.connect(func() -> void: asked.append("skills"))
	hud.inventory_requested.connect(func() -> void: asked.append("bag"))
	bar._skills_btn.pressed.emit()
	_check("the Skills button asks for the Skills tab, then opens the window", asked == ["skills", "bag"])
	hud._on_inventory_closed()   # the window closes: back to the root menu
	await process_frame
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
	# Owner, 2026-11-19 ("remove the: when attack, still select the attack ... that's what's causing the bug"): after an attack
	# the skill is not aimed again; the HUD goes back to the plain menu (END TURN and every action open).
	while hud.state_name() == "LOG_PLAYING":
		hud._log.advance_input()
		await process_frame
	_check("after the attack, back to the menu, nothing still aimed (%s)" % hud.state_name(), hud.state_name() == "ROOT_MENU" and hud._aim_id == -1)
	# Bug, owner 2026-11-19 ("I cannot select or target a unit ... no end turn"), found by the soak run: a log line arriving
	# while aiming puts the HUD in LOG_PLAYING (the hotbar locks, a click advances the log), but the aim hint kept the tab, so
	# the line waiting for the click was hidden and every click seemed to do nothing. A waiting line shows; the hint comes back after.
	hud._on_action_picked(first)
	await process_frame
	_check("aim: the hint is in the tab", hud._forecast_box.visible and hud.state_name() == "TARGET_SELECT")
	# Owner, 2026-11-19 (screenshot: "OUT OF RANGE" in the log, nothing works): a click out of reach while aiming writes a
	# line, and that line put the HUD in LOG_PLAYING, locked the hotbar and ate the next click, so each click either read a
	# line or made a new one. A feedback line while aiming (or at the menu) only shows: the aim, the keys and END TURN stay.
	hud.log_line_pushed.emit("Out of range")
	await process_frame
	_check("aim: an Out of range keeps the aim (%s)" % hud.state_name(), hud.state_name() == "TARGET_SELECT")
	_check("aim: nothing waits for a press, nothing is locked", not hud._log.is_busy() and bar.mode == bar.Mode.AIMING)
	_check("aim: the line is still said, in the log", hud._bar.log_history().line_count() >= 1)
	_check("aim: it shows in the tab a moment, over the hint", hud._log.visible and not hud._forecast_box.visible)
	await _real(1.7)
	_check("aim: then the hint is back, still aiming", hud._forecast_box.visible and hud.state_name() == "TARGET_SELECT")
	hud.aim_cancelled()
	await process_frame
	# Bug, owner 2026-11-19 (explore fight: "after one attack, then this stuck", the log tab empty): in exploration the
	# explore HUD's hover hints (a tile's name as the mouse moves) go to the battle log with show_now, which dropped the
	# attack's held last line without ever saying it was finished, so the HUD stayed in LOG_PLAYING for good.
	var lg = hud._log
	lg.hold_last = true
	lg.push_line("Hit! Orc Brute takes 5 damage")
	lg.advance_input()   # typed out: now it waits for the press
	_check("hold: the last line waits", lg.is_holding())
	lg.show_now("Sand")   # a hover hint arrives
	_check("hold: a hover hint does not drop the waiting line", lg.is_holding() and lg.visible_text().contains("Orc Brute"))
	var done := [false]
	lg.finished.connect(func() -> void: done[0] = true, CONNECT_ONE_SHOT)
	lg.advance_input()
	_check("hold: the press still ends it", done[0] and not lg.is_busy())
	lg.hold_last = false

	# Owner, 2026-11-18 (the face-off, step 1): a picked target opens the decision panel, the centre of the diamond: the
	# roll in the die's words, the damage, the important chips, and CONFIRM / CANCEL. The hotbar steps back meanwhile.
	const DecisionPanel = preload("res://ui/hud/decision_panel.gd")
	var fc := {"ability": "Quarterstaff", "tier": 1, "tiered": false, "chance_label": "HIT", "chance_text": "Roll +4 vs AC 14 (65%)",
			"need": 10, "hit": 65, "crit": 5, "dmg_min": 4, "dmg_max": 11, "hp_now": 20, "hp_after": 12, "to_hp": 8,
			"extra_targets": 0, "foot": "Advantage: High ground
Pierce 2", "no_damage": false, "lockable": false}
	_check("decision: the roll in the die's words (%s)" % DecisionPanel.roll_text(fc), DecisionPanel.roll_text(fc) == "65%")
	_check("decision: the damage, no crit words (%s)" % DecisionPanel.dmg_text(fc), DecisionPanel.dmg_text(fc) == "4-11")
	var save_fc := fc.duplicate()
	save_fc["need"] = -1
	save_fc["chance_text"] = "Target rolls +2 vs DC 13 (55% full damage)"
	_check("decision: a save says it as the die does", DecisionPanel.roll_text(save_fc) == "TARGET ROLLS +2 VS DC 13 (55% FULL DAMAGE)")
	const AttackForecastRow = preload("res://ui/hud/attack_forecast.gd")
	const RulesRef = preload("res://scripts/battle/rules.gd")
	var dummy := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.ENEMY, Vector2i(1, 0))
	const AbilityRef = preload("res://scripts/battle/ability.gd")
	var swing = mage.abilities[first]
	var row := AttackForecastRow.build(mage, dummy, swing, RulesRef.Mode.NORMAL)
	if swing.roll == AbilityRef.Roll.ATTACK:
		_check("decision: an attack's forecast says the number it needs (%s)" % str(row.get("need")), int(row.get("need", -1)) == RulesRef.need_for(mage, dummy, swing))
	var shown_fc := UnitView.forecast(row, swing, 1, 0, "")
	_check("decision: the forecast carries it through", shown_fc.has("need"))
	# Face-off step 2 (owner, 2026-11-18): the target's HP bar shows the hit as a range, a sure part (the least it deals) and a
	# maybe part (up to the most); a hit that can bring it down says so; the attacker's cost pulses on its card meanwhile.
	const StatBarRef = preload("res://ui/hud/stat_bar.gd")
	var parts: Array = StatBarRef.ghost_split(20.0, 20, 4, 9)
	_check("ghost: kept, sure and maybe shares of the bar (%s)" % str(parts), parts.size() == 3 and is_equal_approx(parts[0], 11.0 / 20.0) and is_equal_approx(parts[1], 4.0 / 20.0) and is_equal_approx(parts[2], 5.0 / 20.0))
	var over: Array = StatBarRef.ghost_split(6.0, 20, 4, 9)
	_check("ghost: a range past what is left stops at empty (%s)" % str(over), is_equal_approx(over[0], 0.0) and is_equal_approx(over[1] + over[2], 6.0 / 20.0))
	_check("ghost: the forecast carries the range", shown_fc.has("to_hp_min") and shown_fc.has("to_hp_max") and int(shown_fc["to_hp_min"]) <= int(shown_fc["to_hp_max"]))
	dummy.hp = 1
	var low_fc := UnitView.forecast(AttackForecastRow.build(mage, dummy, swing, RulesRef.Mode.NORMAL), swing, 1, 0, "")
	_check("ghost: a target the least hit drops is a sure kill (kills %s)" % str(low_fc.get("kills")), int(low_fc.get("kills", 0)) == 2 or int(low_fc.get("to_hp_min", 0)) == 0)
	var kill_fc := fc.duplicate()
	kill_fc["kills"] = 2
	_check("decision: a sure kill says so", DecisionPanel.dmg_text(kill_fc).ends_with("KILLS"))
	kill_fc["kills"] = 1
	_check("decision: a maybe-kill says so", DecisionPanel.dmg_text(kill_fc).ends_with("CAN KILL"))
	const CostPipsRef = preload("res://ui/hud/cost_pips.gd")
	var pips := CostPipsRef.new([0, 0])
	root.add_child(pips)
	pips.set_pending(true)
	_check("cost: pips can pulse while the player decides", pips.is_pending())
	pips.set_pending(false)
	_check("cost: and stop", not pips.is_pending())
	pips.queue_free()
	# Face-off step 3 (owner, 2026-11-18): a chip points at its source when hovered; consequences get one warnings line.
	const ChipSources = preload("res://scripts/battle/chip_sources.gd")
	var hero := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.PLAYER, Vector2i(2, 2))
	var foe2 := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i(2, 4))
	var near := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i(3, 2))
	var far := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i(6, 6))
	var everyone := [hero, foe2, near, far]
	_check("source: high ground lights both tiles", ChipSources.cells_for("High ground: +2", hero, foe2, everyone) == [hero.cell, foe2.cell])
	_check("source: behind lights both tiles", ChipSources.cells_for("Behind: +2", hero, foe2, everyone) == [hero.cell, foe2.cell])
	_check("source: an adjacent enemy lights that enemy", ChipSources.cells_for("Disadvantage: enemy adjacent", hero, foe2, everyone) == [near.cell])
	_check("source: a status on the target lights the target", ChipSources.cells_for("Advantage: target is Prone", hero, foe2, everyone) == [foe2.cell])
	_check("source: a line with no place lights nothing", ChipSources.cells_for("They cancel out", hero, foe2, everyone).is_empty())
	var warn_fc := fc.duplicate()
	warn_fc["foot"] = "Advantage: High ground
FRIENDLY FIRE
Battery full: Energy lost"
	_check("warnings: consequences on one line (%s)" % DecisionPanel.warnings_text(warn_fc), DecisionPanel.warnings_text(warn_fc) == "! FRIENDLY FIRE   ! BATTERY FULL: ENERGY LOST")
	_check("warnings: none, no line", DecisionPanel.warnings_text(fc) == "")
	# Face-off step 4 (owner, 2026-11-18): the panel hangs under the exchange; when the two stand far apart on screen it hangs
	# under the target instead. Extra targets of an area get a ghost label: what the hit takes, and KO when it can drop them.
	_check("ghost label: the range", UnitView.ghost_text({"to_hp_min": 8, "to_hp_max": 15, "kills": 0}) == "-8~15")
	_check("ghost label: a maybe-kill", UnitView.ghost_text({"to_hp_min": 8, "to_hp_max": 15, "kills": 1}) == "-8~15 KO?")
	_check("ghost label: a sure kill", UnitView.ghost_text({"to_hp_min": 9, "to_hp_max": 9, "kills": 2}) == "-9 KO")
	while hud.state_name() == "LOG_PLAYING":
		hud._log.advance_input()
		await process_frame
	hud._on_action_picked(first)
	await process_frame
	# Owner, 2026-11-19: while aiming, the hovered target's preview shows at once, no buttons, and the hotbar steps back for it
	# as for a picked target; leaving the target brings the bar back after a short linger; a click turns it into the question.
	hud.show_aim_preview(fc)
	await _real(0.3)
	var aim_dp = hud.decision_panel()
	_check("aim preview: hovering a target opens it", aim_dp != null and aim_dp.is_open())
	_check("aim preview: no buttons while hovering", not aim_dp._confirm.get_parent().visible)
	_check("aim preview: the hotbar steps back (alpha %.2f)" % bar.modulate.a, bar.modulate.a < 0.05)
	hud.show_aim_preview({})
	hud.show_aim_preview(fc)   # straight onto the next target: no close in between
	await _real(hud.AIM_PREVIEW_LINGER + 0.1)
	_check("aim preview: crossing to another target keeps it up", aim_dp.is_open() and hud._aim_previewing)
	hud.show_aim_preview({})
	await _real(hud.AIM_PREVIEW_LINGER + 0.4)
	_check("aim preview: leaving the targets takes it away", not hud._aim_previewing and not aim_dp.is_open())
	_check("aim preview: the hotbar comes back (alpha %.2f)" % bar.modulate.a, bar.modulate.a > 0.95)
	hud.show_aim_preview(fc)
	await process_frame
	var victim_f := Unit.new(load("res://data/units/fighter.tres"), Unit.Side.ENEMY, Vector2i(2, 2))
	hud.begin_confirm(victim_f, victim_f.cell, fc)
	await _real(0.3)
	var dp = hud.decision_panel()
	_check("decision: picking a target opens it", dp != null and dp.is_open())
	_check("decision: the target panel's own buttons give way to it", not hud._target_panel._buttons.visible)
	_check("decision: the hotbar steps back while you decide (alpha %.2f)" % bar.modulate.a, bar.modulate.a < 0.05)
	_check("decision: the hotbar tab's preview line and chips are not doubled", not hud._forecast_box.visible)
	_check("cost: the attacker's card pulses its cost while deciding", panel.has_card() and panel._card._cost_row.is_pending())
	# Owner, 2026-11-18 ("if it's too close it overlaps ... push down the attack preview at the bottom, the same bottom as the
	# HUD with a slight margin"): the decision panel sits at the screen's bottom centre, where the faded hotbar was.
	await _real(0.3)
	var vp_size: Vector2 = dp.get_viewport_rect().size
	var box: Rect2 = Rect2(dp._panel.position, dp._panel.size)
	_check("decision: docked at the bottom, 8 clear (bottom %.0f of %.0f)" % [box.end.y, vp_size.y], absf(box.end.y - (vp_size.y - DecisionPanel.BOTTOM_MARGIN)) <= 2.0)
	_check("decision: centred across the screen (centre %.0f of %.0f)" % [box.get_center().x, vp_size.x], absf(box.get_center().x - vp_size.x * 0.5) <= 2.0)
	var told := []
	hud.chip_source.connect(func(line: String) -> void: told.append(line))
	var chips_now: Array = dp._chips.get_children()
	if not chips_now.is_empty():
		chips_now[0].mouse_entered.emit()
		chips_now[0].mouse_exited.emit()
	_check("source: hovering a chip asks the board to light its source, leaving clears it (%s)" % str(told), chips_now.is_empty() or (told.size() == 2 and told[0] != "" and told[1] == ""))
	# Owner, 2026-11-18 ("for reaction also use attack preview ui"): an opportunity attack's question is the same panel: the
	# reactor's attack, TAKE IT / PASS, its own Enter / Esc, the hotbar stepping back.
	dp.chosen.emit(1)   # CANCEL on the panel (the attack's own question first)
	await _real(0.3)
	var answers := []
	hud.show_reaction(fc, "YSOLDE MAY STRIKE THE KNIGHT", func(take: bool) -> void: answers.append(take))
	await _real(0.3)
	_check("reaction: the decision panel asks it", dp.is_open() and dp._confirm.text.contains("TAKE IT") and dp._cancel.text.contains("PASS"))
	_check("reaction: it says who may strike whom", dp._heading.visible and dp._heading.text == "YSOLDE MAY STRIKE THE KNIGHT")
	_check("reaction: the hotbar steps back meanwhile", bar.modulate.a < 0.05)
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	dp._unhandled_input(enter)
	await _real(0.3)
	_check("reaction: Enter takes it and the panel goes (%s)" % str(answers), answers == [true] and not dp.is_open())
	_check("reaction: the hotbar comes back", bar.modulate.a > 0.95)
	# Owner, 2026-11-19 ("enemy and AI do not have it ... showcase the target and preview, then attack"): an enemy's attack
	# shows on the same panel, who attacks whom, no buttons; it goes when the attack is done.
	hud.show_attack_preview(fc, "GOBLIN ATTACKS YSOLDE")
	await _real(0.3)
	_check("enemy: its attack shows on the decision panel", dp.is_open() and dp._heading.text == "GOBLIN ATTACKS YSOLDE")
	_check("enemy: no buttons, nothing to answer", not dp._confirm.get_parent().visible)
	_check("enemy: not doubled in the hotbar's tab", not hud._forecast_box.visible)
	_check("enemy: the hotbar steps back meanwhile", bar.modulate.a < 0.05)
	hud.hide_attack_preview()
	await _real(0.3)
	_check("enemy: as the attack starts the panel waits for its result (option D)", dp.is_open() and dp._roll.text == "...")
	# Owner, 2026-11-19: the battle log opens from its tab into a panel above it, a fixed height off the middle of the screen,
	# scrollable, the lines grouped by unit turn, the wheel snapping from one turn to the next; a click on the tab toggles it.
	const LogHistory = preload("res://ui/hud/log_history.gd")
	var hist: Control = LogHistory.new()
	root.add_child(hist)
	hist.size = Vector2(560, LogHistory.HEIGHT)   # as in the hotbar: the centre frame's width
	hist.visible = true   # opened: a closed log does not lay out
	hist.begin_turn("Goblin")
	hist.add_line("Goblin uses Scimitar on Ysolde")
	hist.add_line("ROLLED 14: HIT, 8 damage")
	hist.begin_turn("Ysolde")
	hist.add_line("Ysolde uses Fire Bolt on Goblin")
	for i in 12:
		hist.add_line("Filler line %d" % i)
	for _i in 4:
		await process_frame
	_check("log: one section per unit turn (%d)" % hist.section_count(), hist.section_count() == 2)
	_check("log: each turn has its header (%s)" % hist.header_text(0), hist.header_text(0) == "TURN 1 · GOBLIN" and hist.header_text(1) == "TURN 2 · YSOLDE")
	hist.scroll_to_section(0)
	await process_frame
	hist.snap(1)
	await process_frame
	_check("log: the wheel snaps to the next turn's header (%d, want %d)" % [hist.scroll_y(), hist.section_offset(1)], hist.section_offset(1) > 0 and hist.scroll_y() == hist.section_offset(1))
	hist.snap(-1)
	await process_frame
	_check("log: and back to the one before", hist.scroll_y() == 0)
	_check("log: a fixed height, so it never reaches the middle of the screen", hist.size.y <= LogHistory.HEIGHT + 1.0)
	hist.queue_free()
	# Owner, 2026-11-19: an icon that says the log opens and closes: a chevron in a small frame at the tab's right end, up
	# while closed (it opens upward), down while open; it flips with the log.
	var icon: Control = bar.log_icon()
	_check("log icon: on the tab, at its right end", icon != null and icon.is_visible_in_tree() and absf(icon.get_global_rect().end.x - bar.top_tab().get_global_rect().end.x) <= 24.0)
	_check("log icon: points up while the log is closed", icon != null and not icon.open)
	var bar_y0: float = bar.center_box().global_position.y
	bar.toggle_log()
	await process_frame
	await process_frame
	_check("log: a click on the tab opens it above the tab", bar.log_history().visible and bar.log_history().get_global_rect().end.y <= bar.top_tab().get_global_rect().position.y + 7.0)   # the column's shared wall: 6 px
	_check("log: opening it moves nothing below", is_equal_approx(bar.center_box().global_position.y, bar_y0))
	_check("log: as wide as the centre frame", absf(bar.log_history().size.x - bar.center_box().size.x) <= 2.0)
	_check("log icon: points down while it is open", icon != null and icon.open)
	hud.log_line_pushed.emit("A line for the history")
	await process_frame
	_check("log: the HUD's lines go into it", bar.log_history().line_count() >= 1)
	bar.toggle_log()
	await process_frame
	_check("log: another click closes it", not bar.log_history().visible)
	var view_src := FileAccess.get_file_as_string("res://scripts/battle/battle_view.gd")
	_check("tiles: no Tremor tick numbers floating over the tiles (in the tile tip instead)", not view_src.contains("stage.set_cast_labels("))
	# Owner, 2026-11-19 (option D): no popups over the sprites; the bottom panel stays up through the attack and its lines turn
	# into the result, then it fades.
	_check("result: a hit", DecisionPanel.result_lines("hit", 8, 14) == ["ROLLED 14: HIT", "8 DAMAGE"])
	_check("result: a miss", DecisionPanel.result_lines("miss", 0, 5) == ["ROLLED 5: MISS", ""])
	_check("result: a crit", DecisionPanel.result_lines("crit", 16, 20) == ["ROLLED 20: CRIT", "16 DAMAGE"])
	_check("result: a heal", DecisionPanel.result_lines("heal", 6, 0) == ["", "HEALED 6"])
	_check("result: a resisted save", DecisionPanel.result_lines("resist", 0, 0) == ["RESISTED", "NO DAMAGE"])
	_check("result: a failed save", DecisionPanel.result_lines("save_fail", 9, 0) == ["SAVE FAILED", "9 DAMAGE"])
	var director_src := FileAccess.get_file_as_string("res://scripts/battle/combat_director.gd")
	_check("result: nothing floats over a sprite any more", not director_src.contains("_float_text("))
	hud.show_attack_preview(fc, "GOBLIN ATTACKS YSOLDE")
	await _real(0.3)
	hud.hide_attack_preview()   # the attack starts: the panel waits for what happens
	await _real(0.2)
	_check("result: the panel stays up while the attack plays", dp.is_open() and not dp._confirm.get_parent().visible)
	hud.show_result(victim_f, "hit", 8, 14, "BURNING")
	await process_frame
	_check("result: the roll line turns into the result (%s)" % dp._roll.text, dp._roll.text == "ROLLED 14: HIT")
	_check("result: the damage line says what it did (%s)" % dp._dmg.text, dp._dmg.text == "8 DAMAGE   +BURNING")
	_check("result: the hotbar stays back while it reads", bar.modulate.a < 0.05)
	await _real(1.8)
	_check("result: then it fades and the hotbar comes back", not dp.is_open() and bar.modulate.a > 0.95)
	hud._on_action_picked(first)
	await process_frame
	hud.begin_confirm(victim_f, victim_f.cell, fc)
	await _real(0.3)
	dp.chosen.emit(1)   # CANCEL on the panel
	await _real(0.3)
	_check("decision: CANCEL backs out to aiming", hud.state_name() == "TARGET_SELECT" and not dp.is_open())
	_check("decision: the hotbar comes back (alpha %.2f)" % bar.modulate.a, bar.modulate.a > 0.95)
	_check("cost: and stops pulsing after", not panel.has_card() or not panel._card._cost_row.is_pending())
	hud.aim_cancelled()
	await process_frame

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


## Every unit file's turn chip name fits TurnChip.NAME_CHARS letters.
func _enemy_names_fit() -> bool:
	var bad: Array[String] = []
	for file in DirAccess.get_files_at("res://data/units"):
		if not file.ends_with(".tres"):
			continue
		var d: Resource = load("res://data/units/" + file)
		var shown: String = TurnChip.chip_name(String(d.get("display_name")), String(d.get("short_name")) if d.get("short_name") != null else "")
		if shown.length() > TurnChip.NAME_CHARS:
			bad.append(shown)
	if not bad.is_empty():
		print("  too long for a chip: %s" % str(bad))
	return bad.is_empty()
