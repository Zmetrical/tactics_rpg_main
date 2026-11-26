extends Node
## Foreground framing (docs/exploration/set_dressing_rules.md 12): tall scenery stays in the shot until it stands between the camera and a unit or the
## cursor, then turns see-through. Follows the camera as it turns. A few checks a second; look only.
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const SyntyProp = preload("res://scripts/explore/synty_prop.gd")

const INTERVAL := 0.12
const TALL := 1.6              # tiles; lower scenery cannot hide anything
const KIT_HEIGHT := 4.5        # assemblies carry no height of their own

var _stage: Stage3D
var _grid
var _props: Array = []         # [{node, h, r}]
var _wait := 0.0


func setup(stage: Stage3D, grid) -> void:
	_stage = stage
	_grid = grid
	for n in stage.active_room.find_children("*", "Node3D", true, false):   # this room only: another may stand beside it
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
	var right := cam.global_basis.x
	for p: Dictionary in _props:
		if not is_instance_valid(p["node"]):   # check before the typed read: a fallen room frees its props while this runs
			continue
		var node: Node3D = p["node"]
		if not node.is_inside_tree():
			continue
		var base := node.global_position
		var hides := false
		if not cam.is_position_behind(base):
			# Where the prop is drawn on screen. It only fades when a target really is inside that and further from the camera: a see-through
			# prop breaks up under the dither filter, so fading one that hides nothing just adds noise.
			var r: float = p["r"]
			var box := Rect2(cam.unproject_position(base - right * r), Vector2.ZERO)
			box = box.expand(cam.unproject_position(base + right * r)).expand(cam.unproject_position(base + Vector3.UP * float(p["h"])))
			var own := cam.global_position.distance_to(base)
			for t in targets:
				if box.has_point(cam.unproject_position(t)) and cam.global_position.distance_to(t) > own:
					hides = true
					break
		(node as SyntyProp).set_ghost(hides)
