extends Node
## Ortho lab: the orthographic camera tried on its own, away from the game. The explore scene browser (explore_scene_preview.tscn)
## draws any explore scene; this forces the lens for this scene only (Stage3D.lens_override) and shows which tile the mouse picks.
##
##   L        switch lens: orthographic / the normal 30-degree perspective
##   Q / E    turn the camera (the stage's own keys);  wheel: zoom;  WASD: pan;  left / right: other scenes
##
## Debug: ORTHO_LAB_CHECK=<folder> picks every tile from where it is drawn, at all 4 turns, in both lenses, prints the misses, saves
## frames of a turn in each lens there, and quits.

const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const PREVIEW := preload("res://scenes/run/explore_scene_preview.tscn")

var _preview: Node
var _marker: MeshInstance3D
var _label: Label
var _picked := Vector2i(-9999, -9999)


func _enter_tree() -> void:
	Stage3D.lens_override = "ortho"


func _exit_tree() -> void:
	Stage3D.lens_override = ""


func _ready() -> void:
	_preview = PREVIEW.instantiate()
	add_child(_preview)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.9, 0.2, 0.2)
	mat.no_depth_test = true
	var quad := PlaneMesh.new()
	quad.size = Vector2(0.9, 0.9)
	_marker = MeshInstance3D.new()
	_marker.mesh = quad
	_marker.material_override = mat
	_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_marker)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(16, 60)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	layer.add_child(_label)
	if OS.get_environment("ORTHO_LAB_CHECK") != "":
		_check.call_deferred(OS.get_environment("ORTHO_LAB_CHECK"))


func _stage() -> Stage3D:
	return _preview.get("stage") as Stage3D


func _grid():
	return _preview.get("grid")


## Where the game's explore view picks for a screen point (explore_view.gd _mouse_cell).
func _pick(pos: Vector2) -> Vector2i:
	var stage := _stage()
	pos += Stage3D.screen_slide
	return Stage3D.pick_cell(stage.camera.project_ray_origin(pos), stage.camera.project_ray_normal(pos), _grid())


func _process(_delta: float) -> void:
	if _preview == null:
		return
	var stage := _stage()
	if stage == null or stage.camera == null or _grid() == null:
		return
	_picked = _pick(get_viewport().get_mouse_position())
	_marker.visible = _picked != Stage3D.NO_CELL
	if _marker.visible:
		_marker.global_position = stage.cell_top(_picked) + Vector3(0.0, 0.06, 0.0)
	_label.text = "Lens: %s (L)   picked: %s   yaw %.0f" % [Stage3D._lens(), str(_picked), stage.yaw_degrees]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_L:
		_set_lens("30" if Stage3D._lens() == "ortho" else "ortho")


func _set_lens(lens: String) -> void:
	Stage3D.lens_override = lens
	if _stage() != null:
		_stage().apply_lens()


## Every tile, picked from the middle of where it is drawn: does the pick find that tile? A tile seen past a higher one may
## rightly pick the higher one, so only misses onto a tile that is not higher count as wrong.
func _check(folder: String) -> void:
	for i in 60:
		await get_tree().process_frame
	var stage := _stage()
	var grid = _grid()
	for lens: String in ["ortho", "30"]:
		_set_lens(lens)
		for turn in 4:
			for i in 40:   # the turn's tween, and the snap after it
				await get_tree().process_frame
			var tried := 0
			var wrong := 0
			var none := 0
			var example := ""
			var vp := get_viewport().get_visible_rect().size
			for cell: Vector2i in grid.heights.keys():
				var drawn := stage.camera.unproject_position(stage.cell_top(cell)) - Stage3D.screen_slide
				if drawn.x < 0.0 or drawn.y < 0.0 or drawn.x > vp.x or drawn.y > vp.y:
					continue
				tried += 1
				var got := _pick(drawn)
				if got == Stage3D.NO_CELL:
					none += 1
				elif got != cell and Stage3D.surface_level(grid, got) <= Stage3D.surface_level(grid, cell):
					wrong += 1
					if example == "":
						example = "%s -> %s at %s" % [str(cell), str(got), str(drawn)]
			print("ortho lab: lens %s yaw %.0f: %d tiles on screen, %d wrong, %d nothing  %s" % [lens, stage.yaw_degrees, tried, wrong, none, example])
			# The other way round: screen points in a grid; the tile picked must be drawn near the point.
			var far := 0
			var hits := 0
			var far_example := ""
			for gy in range(100, int(vp.y) - 100, 60):
				for gx in range(300, int(vp.x) - 100, 60):
					var at := Vector2(gx, gy)
					var got := _pick(at)
					if got == Stage3D.NO_CELL:
						continue
					hits += 1
					var drawn := stage.camera.unproject_position(stage.cell_top(got)) - Stage3D.screen_slide
					if drawn.distance_to(at) > 120.0:
						far += 1
						if far_example == "":
							far_example = "%s picks %s drawn at %s" % [str(at), str(got), str(drawn)]
			print("ortho lab:   screen grid: %d picks, %d far from the point  %s  mouse %s -> %s" % [hits, far, far_example, str(get_viewport().get_mouse_position()), str(_pick(get_viewport().get_mouse_position()))])
			stage.snap_yaw(1)
		# A turn, frame by frame.
		for i in 40:
			await get_tree().process_frame
		stage.snap_yaw(1)
		for f in 12:
			await get_tree().process_frame
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(folder.path_join("turn_%s_%02d.png" % [lens, f]))
	get_tree().quit()
