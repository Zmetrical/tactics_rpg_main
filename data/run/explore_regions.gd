extends RefCounted
## Exploration scene sets per overworld region (docs/exploration_mode.md 6.2 / 6.4). Runtime side only: folder, battle roster biome,
## fallback order. The builder's dressing lists (trees, prefabs, heights per region) live in tools/make_scenes.py REGIONS; keep the
## keys of both in step.

## Style.REGION_* order (scripts/run/overworld_style.gd REGION_KEY_NAMES), then the castle set.
const KEYS: Array[StringName] = [&"DEEP_FOREST", &"CLIFF_TERRACES", &"RIVER_VALLEY", &"LAVENDER_GROVE", &"VILLAGE_BASIN", &"RUINED_HILL", &"CASTLE"]

const FOLDER := {
	&"DEEP_FOREST": "deep_forest",
	&"CLIFF_TERRACES": "cliff_terraces",
	&"RIVER_VALLEY": "river_valley",
	&"LAVENDER_GROVE": "lavender_grove",
	&"VILLAGE_BASIN": "village_basin",
	&"RUINED_HILL": "ruined_hill",
	&"CASTLE": "castle",
}

## Enemy roster biome (data/biomes/<name>.tres) until each region has its own (D12).
const BATTLE_BIOME := {
	&"DEEP_FOREST": &"forest",
	&"LAVENDER_GROVE": &"forest",
	&"CLIFF_TERRACES": &"ridge",
	&"RUINED_HILL": &"ridge",
	&"RIVER_VALLEY": &"plains",
	&"VILLAGE_BASIN": &"plains",
	&"CASTLE": &"ridge",
}

## Where to look when a region has no scene for a shape (scene_picker.gd, 6.3), nearest look first.
const FALLBACK := {
	&"DEEP_FOREST": [&"LAVENDER_GROVE", &"RIVER_VALLEY"],
	&"LAVENDER_GROVE": [&"DEEP_FOREST", &"VILLAGE_BASIN"],
	&"CLIFF_TERRACES": [&"RUINED_HILL", &"DEEP_FOREST"],
	&"RUINED_HILL": [&"CLIFF_TERRACES", &"CASTLE"],
	&"RIVER_VALLEY": [&"VILLAGE_BASIN", &"LAVENDER_GROVE"],
	&"VILLAGE_BASIN": [&"RIVER_VALLEY", &"LAVENDER_GROVE"],
	&"CASTLE": [&"RUINED_HILL", &"CLIFF_TERRACES"],
}

## Regions that get bridge path squares (a stream can run there).
const HAS_BRIDGES: Array[StringName] = [&"RIVER_VALLEY", &"DEEP_FOREST", &"LAVENDER_GROVE", &"VILLAGE_BASIN"]
