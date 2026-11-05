extends MeshInstance3D
## A bobbing diamond over something the player can act on (docs/ui/ui_game_readability.md). Always drawn on top, so scenery cannot hide it.
## A UI mark, not scenery. Look only.

const USABLE := Color(1.0, 0.82, 0.25)   # use it now
const FIGHT := Color(1.0, 0.45, 0.2)     # the scene's one object that does something in a fight
const SIZE := Vector3(0.32, 0.26, 0.32)
const BOB_HEIGHT := 0.08
const BOB_SPEED := 3.0

var _rest_y := 0.0
var _t := 0.0


func setup(color: Color) -> void:
	var prism := PrismMesh.new()
	prism.size = SIZE
	mesh = prism
	rotation_degrees.x = 180.0   # the point faces down, at the thing
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.no_depth_test = true
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ready() -> void:
	_rest_y = position.y
	_t = randf() * TAU


func _process(delta: float) -> void:
	_t += delta * BOB_SPEED
	position.y = _rest_y + sin(_t) * BOB_HEIGHT
