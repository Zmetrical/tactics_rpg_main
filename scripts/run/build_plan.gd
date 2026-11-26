extends RefCounted
## What a scene build-in moves, and where its wave starts. A scene hands one over from build_in_plan();
## scenes without that method get SceneBuild.default_plan() (their top-level controls).

var origin := Vector3.ZERO               # the ground wave spreads out from here (the party)
var grid_maps: Array[GridMap] = []       # hidden during a build; per-cell stand-ins move instead
var props: Array[Node3D] = []            # props, their shadow quads, dressing; each rises with the ground under it
var layers: Array[Node3D] = []           # painted tile layers, ground paint: one slab each, they rise after the ground wave
var units: Array[Node3D] = []            # unit holders
var controls: Array[Control] = []        # moved by offset_transform_position, never by layout
var ui_origin := Vector2.ZERO            # controls nearest this rise first
var spread := -1.0                       # ground wave length; < 0 = BuildTune.GROUND_SPREAD
var space: Node3D = null                 # the room the origin is in (instanced layers measure their cells in it); null = parents at identity

func is_empty() -> bool:
	return grid_maps.is_empty() and props.is_empty() and layers.is_empty() and units.is_empty() and controls.is_empty()
