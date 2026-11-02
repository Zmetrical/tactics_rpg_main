extends Node
## Foreground framing (docs/set_dressing_rules.md 12): tall scenery stays in the shot until it stands between the camera and a unit or the
## cursor, then turns see-through. Follows the camera as it turns. A few checks a second; look only.
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const SyntyProp = preload("res://scripts/explore/synty_prop.gd")

const INTERVAL := 0.12
const TALL := 1.6              # tiles; lower scenery cannot hide anything
const KIT_HEIGHT := 4.5        # assemblies carry no height of their own
const REACH := 1.25            # the ground a tile of height hides behind it, at the stage's camera pitch

var _stage: Stage3D
var _grid
var _props: Array = []         # [{node, h, r}]
var _wait := 0.0


func setup(stage: Stage3D, grid) -> void:
	_stage = stage
	_grid = grid
	for n in stage.find_children("*", "Node3D", true, false):
		if n is SyntyProp:
			var h: float = KIT_HEIGHT if not (n as SyntyProp).pieces.is_empty() else (n as SyntyProp).height
			if h >= TALL:
				var r := 0.7
				for c: Vector2i in (n as SyntyProp).footprint:
					r = maxf(r, Vector2(c).length() + 0.6)
				_props.append({"node": n, "h": h, "r": r})


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0 or _stage == null:
		return
	_wait = INTERVAL
	var targets: Array[Vector3] = []
	for u in _stage._sprites.keys():
		targets.append(_stage.unit_rest(u))
	var cam := _stage.camera
	var mouse := get_viewport().get_mouse_position()
	var hover: Vector2i = Stage3D.pick_cell(cam.project_ray_origin(mouse), cam.project_ray_normal(mouse), _grid)
	if _grid.has_tile(hover):
		targets.append(_stage.cell_top(hover))
	var back := Vector3(cam.global_basis.z.x, 0.0, cam.global_basis.z.z).normalized()
	for p: Dictionary in _props:
		var node: Node3D = p["node"]
		if not is_instance_valid(node):
			continue
		var hides := false
		for t in targets:
			var v := node.global_position - t
			v.y = 0.0
			var along := v.dot(back)
			if along > 0.0 and along < float(p["h"]) * REACH + float(p["r"]) and (v - back * along).length() < float(p["r"]) + 0.5:
				hides = true
				break
		(node as SyntyProp).set_ghost(hides)
