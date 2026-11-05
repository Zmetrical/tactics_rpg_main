@tool
extends "res://scripts/battle/grid_prop.gd"
## Something the party can use in an exploration scene (docs/exploration/exploration_mode.md 12.1): chest, pouch, shrine, signpost, traveller,
## trap plate, lock props (gate, rubble, ward, sealed door, lift), hidden-road props (cracked wall, thick bush), ledge, HUB / SHOP
## people (trader, recruiter, quest giver), rival cache. Plain data + a placeholder look (ExploreTuning.INTERACT_BOXES); what an
## interaction does lives in the exploration view (E5), never here. A GridProp, so it blocks its cells while it stands.
## One .tscn per kind under scenes/explore/props/. Placed under a scene's `Interact` group (MapLoader skips that group), or by the
## view at runtime on a content slot / exit strip.
const Tune = preload("res://data/run/explore_tuning.gd")

@export var interact_kind: StringName = &"chest"
## Consumed after one use (chest, pouch, event); false for people, shrines, doors.
@export var one_shot := true
## Filled by the view at runtime: the board lock / edge this prop stands for (-1 = none).
var lock_id := -1
var edge_id := -1

var _look: Node3D


func _ready() -> void:
	super._ready()
	_build()


func starts_hidden() -> bool:
	return Tune.INTERACT_HIDDEN.has(interact_kind)


## Cells a party member must stand on to use it: the 4 neighbours of every footprint cell, minus the footprint.
func use_cells() -> Array[Vector2i]:
	var own := world_cells()
	var out: Array[Vector2i] = []
	for c in own:
		for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
			var n := c + d
			if not own.has(n) and not out.has(n):
				out.append(n)
	return out


func _build() -> void:
	if _look != null:
		_look.queue_free()
	if Tune.INTERACT_LOOKS.has(interact_kind):
		_look = (load("res://scenes/explore/props/%s.tscn" % Tune.INTERACT_LOOKS[interact_kind]) as PackedScene).instantiate()
		add_child(_look)
		return
	var boxes: Array = Tune.INTERACT_BOXES.get(interact_kind, [])
	if boxes.is_empty():
		push_warning("interactable: no look for '%s'" % interact_kind)
		return
	_look = Node3D.new()
	add_child(_look)
	for b: Array in boxes:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = b[0]
		mi.mesh = bm
		mi.position = b[1]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = b[2]
		mi.material_override = mat
		_look.add_child(mi)
