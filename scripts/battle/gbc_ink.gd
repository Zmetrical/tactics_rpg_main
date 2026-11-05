extends MeshInstance3D
## Ink pass of the GBC watercolor look: a full-screen quad, child of the camera, drawing shaders/gbc_ink.gdshader (depth silhouettes and rims).
## It draws inside the 3D pass, so the watercolor CanvasLayer pass runs after it.

const SHADER := preload("res://shaders/gbc_ink.gdshader")

func setup(virtual_height: float) -> void:
	name = "GbcInk"
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	mesh = quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 16384.0   # the vertex shader puts it on the screen: never frustum-culled
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.render_priority = Material.RENDER_PRIORITY_MIN   # before the other transparent passes
	mat.set_shader_parameter("virtual_height", virtual_height)
	material_override = mat
