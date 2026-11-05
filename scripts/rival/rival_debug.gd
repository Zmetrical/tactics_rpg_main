extends Node3D
## Rival AI debug overlay (rival spec v2 13.1). RIVAL_KEY (data/world/overworld_debug_config.gd) cycles: off -> a panel with every live
## rival's goal ranking, plan, target, last planning time and the odds of its next fight -> the same + rival 1 / 2 / 3's known spaces
## tinted on the board (its own fog) -> off. Read-only: it shows the actors' brains and beliefs, it never changes them.
## setup(actors_fn, pos_fn): actors_fn() -> Array of actors (rivals), pos_fn(space) -> Vector3 world position of a space.
const DebugCfg = preload("res://data/world/overworld_debug_config.gd")
const Power = preload("res://scripts/rival/power.gd")
const HudTheme: Theme = preload("res://ui/theme/tactics_theme.tres")

var _actors_fn: Callable
var _pos_fn: Callable
var _mode := 0                 # 0 off, 1 panel, 2..4 panel + beliefs of rival mode - 2
var _panel: PanelContainer
var _label: Label
var _tint: MultiMeshInstance3D

func setup(actors_fn: Callable, pos_fn: Callable, ui_parent: Node) -> void:
	_actors_fn = actors_fn
	_pos_fn = pos_fn
	_panel = PanelContainer.new()
	_panel.theme = HudTheme
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.visible = false
	_label = Label.new()
	_panel.add_child(_label)
	ui_parent.add_child(_panel)

func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or k.keycode != DebugCfg.RIVAL_KEY:
		return
	var rivals: Array = _actors_fn.call()
	_mode = (_mode + 1) % (2 + rivals.size())
	refresh()
	print("rival debug: mode %d" % _mode)

## Redraws the panel and the belief tint (call after every AI phase).
func refresh() -> void:
	if _panel == null:
		return
	_panel.visible = _mode > 0
	if _tint != null:
		_tint.queue_free()
		_tint = null
	if _mode == 0:
		return
	var rivals: Array = _actors_fn.call()
	var lines := PackedStringArray()
	for a in rivals:
		if a.brain == null:
			continue
		var rank := PackedStringArray()
		for r in (a.brain.ranking as Array).slice(0, 4):
			rank.append("%s %.0f" % [String(r[0]), float(r[1])])
		var plan := PackedStringArray()
		for act in a.brain.plan:
			plan.append(act.label)
		var odds := ""
		if a.belief != null and a.brain.target >= 0 and a.belief.spaces.has(a.brain.target):
			var s: Dictionary = a.belief.spaces[a.brain.target]
			var kind: StringName = a.belief._fight_kind(int(s["ntype"]))
			if kind != &"":
				odds = "  next fight %d%%" % roundi(100.0 * Power.p_win(Power.party_power(a.party), Power.enemy_power(int(s["depth"]), kind, a.belief.abyss)))
		lines.append("%s%s  [%s]  goal %s  target %d%s  plan %.1f ms" % [a.name, " (OUT)" if a.out else "", ", ".join(rank), String(a.brain.goal),
				a.brain.target, odds, a.brain.last_ms])
		lines.append("    plan: %s" % (" > ".join(plan) if not plan.is_empty() else "-"))
		lines.append("    lv %s  power %.0f  hp %d%%  gold %d  sigils %d  knows %d spaces" % [_levels(a), Power.party_power(a.party),
				roundi(100.0 * a.hp_ratio()), a.gold, a.sigils(), a.belief.spaces.size() if a.belief != null else 0])
	_label.text = "\n".join(lines)
	_panel.reset_size()
	var vp := get_viewport().get_visible_rect().size
	_panel.position = vp - _panel.size - Vector2(16.0, 16.0)
	if _mode >= 2 and _mode - 2 < rivals.size():
		_tint = _belief_tint(rivals[_mode - 2])
		add_child(_tint)

func _levels(a) -> String:
	var l := PackedStringArray()
	for m in a.party:
		l.append(str(m.level))
	return "/".join(l)

## The rival's known spaces as small cubes in its colour (rooms bigger).
func _belief_tint(a) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var box := BoxMesh.new()
	box.size = Vector3(0.3, 0.3, 0.3)
	mm.mesh = box
	var ids: Array = a.belief.spaces.keys()
	mm.instance_count = ids.size()
	for i in ids.size():
		var sid: int = ids[i]
		var big: float = 2.0 if int(a.belief.spaces[sid]["ntype"]) != -2 else 1.0
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * big), (_pos_fn.call(sid) as Vector3) + Vector3(0.0, 0.9, 0.0)))
		mm.set_instance_color(i, a.color)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = true
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
