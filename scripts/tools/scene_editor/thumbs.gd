extends Node
## Little pictures of prop scenes for the editor's palette: one at a time into a small viewport of its own, kept for the session.
signal made(path: String, texture: Texture2D)

const SIZE := 160
const PITCH := -30.0
const YAW := 20.0

var cache := {}                # prop scene path -> Texture2D
var _queue: Array[String] = []
var _busy := false
var _view: SubViewport
var _camera: Camera3D


func _ready() -> void:
	_view = SubViewport.new()
	_view.size = Vector2i(SIZE, SIZE)
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.cull_mask = 1       # the props' outline-mask copies live on layer 2
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 1.3
	_camera.environment = env
	_view.add_child(_camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, -30.0, 0.0)
	sun.light_energy = 1.4
	_view.add_child(sun)


## The pictures wanted now, most wanted first (replaces what was still waiting).
func want(paths: Array[String]) -> void:
	_queue = paths.filter(func(p: String) -> bool: return not cache.has(p))
	if not _busy and DisplayServer.get_name() != "headless":   # headless draws nothing
		_work()


## One more, ahead of the rest.
func need(path: String) -> void:
	if path.is_empty() or cache.has(path) or DisplayServer.get_name() == "headless":
		return
	_queue.erase(path)
	_queue.push_front(path)
	if not _busy:
		_work()


func _work() -> void:
	_busy = true
	while not _queue.is_empty():
		var path: String = _queue.pop_front()
		var packed := load(path) as PackedScene
		if packed == null:
			continue
		var prop := packed.instantiate() as Node3D
		_view.add_child(prop)
		_frame(prop)
		_view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var texture := ImageTexture.create_from_image(_view.get_texture().get_image())
		prop.free()
		cache[path] = texture
		made.emit(path, texture)
	_busy = false


## Fits the camera round the model.
func _frame(prop: Node3D) -> void:
	var box := AABB()
	var first := true
	for n in prop.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.visible or mi.layers != 1:
			continue
		var b: AABB = mi.global_transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	var turn := Basis(Vector3.UP, deg_to_rad(YAW)) * Basis(Vector3.RIGHT, deg_to_rad(PITCH))
	var extent := Vector2.ZERO
	var centre := box.get_center()
	for i in 8:
		var local := turn.inverse() * (box.get_endpoint(i) - centre)
		extent = extent.max(Vector2(absf(local.x), absf(local.y)))
	_camera.size = maxf(maxf(extent.x, extent.y) * 2.1, 0.5)
	_camera.transform = Transform3D(turn, centre + turn.z * 50.0)
