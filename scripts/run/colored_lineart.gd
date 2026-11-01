extends MeshInstance3D
## Coloured lineart pass for a 3D view: a full-screen quad, child of the camera, drawing shaders/colored_lineart.gdshader (depth edges
## inked in the surface's own colour, darker and more saturated). See the shader for what each knob does.
## Add it as a child of the Camera3D. It draws inside the 3D pass, so a CanvasLayer post pass (PS1) still runs after it.

const SHADER := preload("res://shaders/colored_lineart.gdshader")

## Line width in screen pixels, or in chunky pixels when virtual_height > 0.
@export_range(0.5, 4.0, 0.5) var line_px := 1.0:
	set(value):
		line_px = value
		_push("line_px", value)
## The PS1 pass height (0 = no PS1 pass): lines are widened to whole chunky pixels so the pixelation does not drop them.
@export var virtual_height := 0.0:
	set(value):
		virtual_height = value
		_push("virtual_height", value)
@export_range(0.0, 1.0, 0.01) var line_darken := 0.55:
	set(value):
		line_darken = value
		_push("line_darken", value)
@export_range(0.0, 1.0, 0.01) var crease_strength := 0.7:
	set(value):
		crease_strength = value
		_push("crease_strength", value)
## Lines where the scene colour jumps (grass meeting rock). 0 = depth lines only.
@export_range(0.0, 1.0, 0.01) var color_strength := 0.0:
	set(value):
		color_strength = value
		_push("color_strength", value)
## Turns the pass off for an A/B look.
@export var enabled := true:
	set(value):
		enabled = value
		visible = value

var _material: ShaderMaterial

func _init() -> void:
	name = "ColoredLineart"

func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	mesh = quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16384.0   # the vertex shader puts it on the screen: never frustum-culled
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = Material.RENDER_PRIORITY_MIN   # before the other transparent passes (fog of war cloud)
	material_override = _material
	_push("line_px", line_px)
	_push("virtual_height", virtual_height)
	_push("line_darken", line_darken)
	_push("crease_strength", crease_strength)
	_push("color_strength", color_strength)
	visible = enabled

func _push(param: String, value: float) -> void:
	if _material != null:
		_material.set_shader_parameter(param, value)
