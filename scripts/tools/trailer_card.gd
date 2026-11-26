extends Control
## Trailer caption card (scenes/run/trailer_card.tscn): one line in the game's own UI, recorded to an AVI for the trailer
## (game-reel/). The game's paper background, the framed panel of tactics_theme sliding out like a tab from the left
## (docs/ui/motion_rules.md: arriving TRANS_BACK, 0.2 s), the line typing in the GBC font at the battle log's speed, a hold,
## then the panel leaving faster than it came.
##   CARD_TEXT="EVERY TURN COUNTS" CARD_OUT=<path>.avi [CARD_SECONDS=1.6] [CARD_SIZE=banner|title] godot --path . --fixed-fps 30 scenes/run/trailer_card.tscn

const AviWriter = preload("res://scripts/tools/avi_writer.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const THEME := "res://ui/theme/tactics_theme.tres"
const SIZE := Vector2i(1920, 1080)
const FPS := 30
const TYPE_CPS := 60.0   # the battle log's speed (ui/hud/battle_log.gd)

var _avi: AviWriter
var _recording := false


func _ready() -> void:
	var win := get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = SIZE
	theme = load(THEME)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Palette.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var text := OS.get_environment("CARD_TEXT")
	var seconds := float(OS.get_environment("CARD_SECONDS")) if OS.get_environment("CARD_SECONDS").is_valid_float() else 1.6
	var big := OS.get_environment("CARD_SIZE") == "title"
	var panel := PanelContainer.new()
	add_child(panel)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 6)
	panel.add_child(pad)
	var label := Label.new()
	label.add_theme_color_override("font_color", Palette.INK)
	label.text = text
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING   # laid out for the whole line: the panel never grows as it types
	pad.add_child(label)
	# The GBC font is a bitmap font: scaled by a whole number so its pixels stay crisp, as the game draws it
	var px := 6.0 if big else 4.0
	panel.scale = Vector2.ONE * px
	for i in 4:
		await get_tree().process_frame
	label.visible_characters = 0
	var home := Vector2((SIZE.x - panel.size.x * px) / 2.0, (SIZE.y - panel.size.y * px) / 2.0)
	panel.position = Vector2(-panel.size.x * px - 40, home.y)
	_avi = AviWriter.new()
	if not _avi.open(OS.get_environment("CARD_OUT"), SIZE, FPS):
		get_tree().quit(1)
		return
	_recording = true
	_record_loop()
	await get_tree().create_timer(0.1).timeout
	var t := create_tween()   # out like a tab
	t.tween_property(panel, "position", home, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished
	var typing := create_tween()   # the line types in
	typing.tween_property(label, "visible_characters", text.length(), text.length() / TYPE_CPS)
	await typing.finished
	await get_tree().create_timer(maxf(0.3, seconds - 0.32 - text.length() / TYPE_CPS - 0.16)).timeout
	t = create_tween()   # leaving is faster than arriving
	t.tween_property(panel, "position", Vector2(SIZE.x + 40, home.y), 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await t.finished
	_recording = false
	print("card: %d frames" % _avi.close())
	get_tree().quit()


func _record_loop() -> void:
	while _recording:
		await RenderingServer.frame_post_draw
		if _recording:
			_avi.add_frame(get_viewport().get_texture().get_image())
