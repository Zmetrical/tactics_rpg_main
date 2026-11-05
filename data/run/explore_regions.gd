extends RefCounted
## Exploration scene sets per overworld region (docs/exploration/exploration_mode.md 6.2 / 6.4). Runtime side only: folder, battle roster biome,
## fallback order. The builder's dressing lists (trees, prefabs, heights per region) live in tools/make_scenes.py REGIONS; keep the
## keys of both in step.

## Style.REGION_* order (scripts/world/overworld_style.gd REGION_KEY_NAMES), then the castle set.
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

## Props that close an exit strip no link uses (scripts/explore/location_dress.gd): the region's frame, or a wall section in the castle.
const CLOSED := {
	&"DEEP_FOREST": ["pine_01", "pine_02", "tree_round_01"],
	&"LAVENDER_GROVE": ["tree_round_01", "tree_thin_01", "hedge_01"],
	&"RIVER_VALLEY": ["tree_thin_02", "tree_round_01", "hedge_01"],
	&"VILLAGE_BASIN": ["tree_round_01", "hedge_01", "tree_thin_01"],
	&"CLIFF_TERRACES": ["rock_01", "pine_01", "rock_round_01"],
	&"RUINED_HILL": ["rock_01", "tree_dead_01", "stone_stack_01"],
	&"CASTLE": ["castle_wall_01"],
}

## The scene's mood (metadata/mood, docs/exploration/set_dressing_rules.md 12), laid over the region's light: sun colour and strength, low or high sun,
## and how far sky and ambient turn to the mood's own colour.
const MOODS := {
	"dawn": {"sun": Color("ffd9c0"), "energy": 0.85, "angle": Vector3(-24.0, -70.0, 0.0), "sky": Color("c9c6d8"), "ambient": Color("a0a8c4"), "mix": 0.55},
	"noon": {"sun": Color("fff4dc"), "energy": 1.1, "angle": Vector3(-52.0, -35.0, 0.0), "sky": Color("b8d2ea"), "ambient": Color("b0b8c0"), "mix": 0.2},
	"dusk": {"sun": Color("ffc497"), "energy": 1.05, "angle": Vector3(-24.0, 115.0, 0.0), "sky": Color("d8bca8"), "ambient": Color("9a94ae"), "mix": 0.5},
	"overcast": {"sun": Color("dfe2e6"), "energy": 0.6, "angle": Vector3(-60.0, -10.0, 0.0), "sky": Color("a9afb4"), "ambient": Color("b0b4b8"), "mix": 0.6},
}

## Region look (scripts/explore/ground_paint.gd, docs/exploration/set_dressing_rules.md 7): lane_cover = props over unused room lanes; ground tones (soft patches between them), road, block sides,
## sky, ambient, sun.
const LOOK := {
	&"DEEP_FOREST": {"lane_cover": ["grass_tuft_01", "grass_tuft_02", "mushroom_group_01", "grass_short_01"], "ground": [Color("3f5a2e"), Color("4a6632"), Color("56703a")], "road": Color("6b5a3e"), "side": Color("4a3d2c"),
		"sky": Color("9fb2a8"), "ambient": Color("8a9a8c"), "sun": Color("fff0d0"), "sun_energy": 0.95},
	&"LAVENDER_GROVE": {"lane_cover": ["flowers_01", "flowers_02", "wildflowers_01", "grass_short_01"], "ground": [Color("5f7a45"), Color("6b8450"), Color("778d5a")], "road": Color("a58f6a"), "side": Color("6b5a44"),
		"sky": Color("c4cde6"), "ambient": Color("a8a8c8"), "sun": Color("fff2dc"), "sun_energy": 1.05},
	&"RIVER_VALLEY": {"lane_cover": ["grass_med_01", "grass_short_01", "wildflowers_01", "grass_tall_01"], "ground": [Color("5a7f3f"), Color("678a48"), Color("749552")], "road": Color("a68c5e"), "side": Color("6a5338"),
		"sky": Color("b4d0e6"), "ambient": Color("a0b4c4"), "sun": Color("fff4d8"), "sun_energy": 1.1},
	&"VILLAGE_BASIN": {"lane_cover": ["grass_tuft_01", "grass_tuft_02", "flowers_01", "grass_short_01"], "ground": [Color("68804a"), Color("738650"), Color("7f8d5c")], "road": Color("9a8a70"), "side": Color("6a5a48"),
		"sky": Color("bcd2e4"), "ambient": Color("a8b0bc"), "sun": Color("fff0d0"), "sun_energy": 1.1},
	&"CLIFF_TERRACES": {"lane_cover": ["grass_short_01", "rock_pile_01", "stone_pile_01", "grass_short_02"], "ground": [Color("8a8f5c"), Color("9a9264"), Color("a89a70")], "road": Color("b09a78"), "side": Color("8a7058"),
		"sky": Color("c2d2dc"), "ambient": Color("a8acb0"), "sun": Color("ffeed0"), "sun_energy": 1.1},
	&"RUINED_HILL": {"lane_cover": ["stone_pile_01", "grass_short_01", "rock_pile_01", "grass_short_02"], "ground": [Color("7a7c58"), Color("86845e"), Color("8e8a6a")], "road": Color("8c8474"), "side": Color("66605a"),
		"sky": Color("b0b4b8"), "ambient": Color("9c9ca0"), "sun": Color("f4e8d0"), "sun_energy": 0.95},
	&"CASTLE": {"lane_cover": ["grass_tuft_01", "stone_pile_01", "grass_tuft_02", "pebbles_01"], "ground": [Color("74756e"), Color("7e7f77"), Color("6c6e66")], "road": Color("8e8c80"), "side": Color("6c6c6c"),
		"sky": Color("b8c2cc"), "ambient": Color("a0a4ac"), "ambient_energy": 0.95, "mood_strength": 0.35, "sun": Color("fff0d8"), "sun_energy": 0.85},
}
