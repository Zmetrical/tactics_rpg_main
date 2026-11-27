extends MeshInstance3D
## A bobbing arrowhead over something the player can act on (docs/ui/ui_game_readability.md): ink with a white rim, as the
## move arrow and destination ring (owner, 2026-11-27). Faces the camera, always drawn on top. A UI mark, not scenery.

const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const SIZE := Vector2(0.32, 0.26)
const RIM := 0.045
const BOB_HEIGHT := 0.08
const BOB_SPEED := 3.0

var _way := Vector3.ZERO
var _rest_y := 0.0
var _t := 0.0


## `way` (flat, in the world): an exit's arrow, which points that way on screen however the camera is turned or tilted.
## Zero: it points down at the thing under it.
func setup(way := Vector3.ZERO) -> void:
	_way = way
	var h := SIZE * 0.5
	var corners: Array[Vector3] = [Vector3(-h.x, h.y, 0.0), Vector3(0.0, -h.y, 0.0), Vector3(h.x, h.y, 0.0)]   # point down, at the thing
	# The rim is the same triangle grown about its incentre, so it is RIM wide on all three sides.
	var side := Vector2(h.x, SIZE.y).length()
	var inradius := SIZE.x * SIZE.y / (SIZE.x + side * 2.0)
	var centre := Vector3(0.0, h.y - inradius, 0.0)
	var grow := (inradius + RIM) / inradius
	var tris := ArrayMesh.new()
	for layer: Array in [[Color.WHITE, grow, 24], [Stage3D.RING_COLOR, 1.0, 25]]:
		var points := PackedVector3Array()
		for c in corners:
			points.append(centre + (c - centre) * float(layer[1]))
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		tris.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = layer[0]
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.no_depth_test = true
		mat.render_priority = layer[2]
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if way == Vector3.ZERO:   # a directed arrow is turned by _face() instead: a billboard cannot be rotated
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		tris.surface_set_material(tris.get_surface_count() - 1, mat)
	mesh = tris
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ready() -> void:
	_rest_y = position.y
	_t = randf() * TAU


func _process(delta: float) -> void:
	_t += delta * BOB_SPEED
	position.y = _rest_y + sin(_t) * BOB_HEIGHT
	if _way != Vector3.ZERO:
		_face()


## Faces the camera, turned so its point runs along `_way` as the camera sees it now.
func _face() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	# Where a step that way lands on screen from here: with perspective it leans differently left and right of centre.
	var step := camera.unproject_position(global_position + _way) - camera.unproject_position(global_position)
	var turn := atan2(-step.y, step.x) + PI * 0.5   # screen y runs down; the point is drawn downward
	global_basis = camera.global_basis * Basis(Vector3.BACK, turn)
