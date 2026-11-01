# tactics_rpg BATTLE + UI + shared data (start here)
Godot 4.7 tactics RPG. Packed source. Blank lines stripped; tscn/tres uid= and unique_id= removed.
Excluded: .git, .godot, addons/TileMapLayer3D (3rd-party), images, *.uid, *.import, *.tmp, tests, bake tools, preview scenes, historical docs.

## Files
- AI_MANIFEST.md (357 tok)
- project.godot (292 tok)
- addons/TileMapLayer3D/plugin.cfg (41 tok)
- data/abilities/burning_burst.tres (99 tok)
- data/abilities/fire_bolt.tres (89 tok)
- data/abilities/goblin_blade.tres (88 tok)
- data/abilities/greataxe.tres (88 tok)
- data/abilities/longsword.tres (62 tok)
- data/abilities/quarterstaff.tres (89 tok)
- data/abilities/shortbow.tres (88 tok)
- data/abilities/shortsword.tres (89 tok)
- data/biomes/forest.tres (142 tok)
- data/biomes/plains.tres (137 tok)
- data/biomes/ridge.tres (137 tok)
- data/items/copper_ring.tres (70 tok)
- data/items/goblin_blade.tres (101 tok)
- data/items/greataxe.tres (103 tok)
- data/items/health_potion.tres (66 tok)
- data/items/iron_cuirass.tres (69 tok)
- data/items/iron_greaves.tres (75 tok)
- data/items/iron_helm.tres (72 tok)
- data/items/jade_ring.tres (71 tok)
- data/items/leather_brace.tres (73 tok)
- data/items/longsword.tres (92 tok)
- data/items/mana_potion.tres (65 tok)
- data/items/quarterstaff.tres (102 tok)
- data/items/shortbow.tres (103 tok)
- data/items/shortsword.tres (100 tok)
- data/items/silver_ring.tres (71 tok)
- data/items/spellbook.tres (72 tok)
- data/items/sun_amulet.tres (70 tok)
- data/items/tower_shield.tres (73 tok)
- data/maps/tile_library.tres (709 tok)
- data/units/fighter.tres (227 tok)
- data/units/goblin.tres (195 tok)
- data/units/goblin_archer.tres (170 tok)
- data/units/mage.tres (237 tok)
- data/units/orc.tres (218 tok)
- data/units/orc_warlord.tres (219 tok)
- data/units/ranger.tres (203 tok)
- docs/action_bar.md (413 tok)
- docs/action_points.md (735 tok)
- docs/combat_stats.md (790 tok)
- docs/defense_system.md (865 tok)
- docs/hotbar.md (2446 tok)
- docs/seamless_combat.md (680 tok)
- docs/skills.md (969 tok)
- docs/spell_system.md (2151 tok)
- docs/terrain_tileset.md (289 tok)
- docs/unit_sprites.md (346 tok)
- scenes/battle.tscn (1179 tok)
- scenes/equipment_demo.tscn (424 tok)
- scenes/map_preview.gd (2143 tok)
- scenes/maps/forest/medium/grove.tscn (780 tok)
- scenes/maps/forest/medium/thicket.tscn (770 tok)
- scenes/maps/plains/medium/meadow.tscn (4790 tok)
- scenes/maps/plains/small/crossing.tscn (681 tok)
- scenes/maps/ridge/large/spine.tscn (890 tok)
- scenes/maps/ridge/medium/switchback.tscn (754 tok)
- scripts/battle/ability.gd (854 tok)
- scripts/battle/battle.gd (6556 tok)
- scripts/battle/battle_view.gd (9498 tok)
- scripts/battle/biome_data.gd (126 tok)
- scripts/battle/combat_director.gd (9928 tok)
- scripts/battle/combat_tuning.gd (1390 tok)
- scripts/battle/grid.gd (759 tok)
- scripts/battle/grid_prop.gd (2205 tok)
- scripts/battle/map_loader.gd (2347 tok)
- scripts/battle/ps1_post.gd (649 tok)
- scripts/battle/rules.gd (1391 tok)
- scripts/battle/stage_3d.gd (10533 tok)
- scripts/battle/terrain_tiles.gd (1328 tok)
- scripts/battle/unit.gd (4217 tok)
- scripts/battle/unit_data.gd (368 tok)
- scripts/battle/unit_sprites.gd (967 tok)
- scripts/inventory/equipment.gd (2743 tok)
- scripts/inventory/inventory.gd (1069 tok)
- scripts/inventory/item.gd (851 tok)
- scripts/skills/discipline.gd (1187 tok)
- scripts/skills/skill_catalog.gd (2465 tok)
- scripts/skills/skill_def.gd (499 tok)
- scripts/spells/aeromancy/bolt.gd (401 tok)
- scripts/spells/aeromancy/chain_arc.gd (920 tok)
- scripts/spells/aeromancy/electric_spells.gd (743 tok)
- scripts/spells/aeromancy/surge.gd (648 tok)
- scripts/spells/aeromancy/thunder.gd (420 tok)
- scripts/spells/aim_step.gd (373 tok)
- scripts/spells/keywords.gd (632 tok)
- scripts/spells/spell_behavior.gd (925 tok)
- scripts/spells/spell_context.gd (235 tok)
- scripts/spells/spell_def.gd (382 tok)
- scripts/spells/spell_geometry.gd (862 tok)
- scripts/spells/spell_plan.gd (384 tok)
- scripts/spells/spell_registry.gd (259 tok)
- scripts/spells/spell_result.gd (323 tok)
- scripts/spells/spell_targeting.gd (2065 tok)
- scripts/spells/spell_tuning.gd (572 tok)
- shaders/ps1_post.gdshader (656 tok)
- shaders/pseudo3d_panel.gdshader (387 tok)
- shaders/terrain_block.gdshader (1580 tok)
- ui/ability_row.gd (416 tok)
- ui/ability_slot.gd (809 tok)
- ui/ability_text.gd (2780 tok)
- ui/action_bar.gd (1505 tok)
- ui/action_bar.tscn (1142 tok)
- ui/active_unit_panel.gd (503 tok)
- ui/active_unit_panel.tscn (479 tok)
- ui/attack_forecast.gd (710 tok)
- ui/bag_grid.gd (1784 tok)
- ui/battle_banner.gd (193 tok)
- ui/battle_banner.tscn (308 tok)
- ui/charge_row.gd (152 tok)
- ui/charge_row.tscn (149 tok)
- ui/charge_tracker.gd (193 tok)
- ui/charge_tracker.tscn (177 tok)
- ui/combat_log.gd (652 tok)
- ui/combat_log.tscn (124 tok)
- ui/command_menu.gd (548 tok)
- ui/command_menu.tscn (268 tok)
- ui/discipline_tooltip.gd (797 tok)
- ui/equipment_demo.gd (715 tok)
- ui/equipment_slot.gd (1310 tok)
- ui/equipment_slot.tscn (230 tok)
- ui/equipment_window.gd (6809 tok)
- ui/equipment_window.tscn (1064 tok)
- ui/forecast_card.gd (466 tok)
- ui/forecast_card.tscn (992 tok)
- ui/hud/ap_bar.gd (748 tok)
- ui/hud/battle_log.gd (1018 tok)
- ui/hud/battle_log.tscn (156 tok)
- ui/hud/battle_ui.gd (5486 tok)
- ui/hud/bevel_box.gd (532 tok)
- ui/hud/circle_meter.gd (740 tok)
- ui/hud/diamond_portrait.gd (652 tok)
- ui/hud/forecast_box.gd (1068 tok)
- ui/hud/forecast_box.tscn (578 tok)
- ui/hud/frame_box.gd (399 tok)
- ui/hud/hotbar.gd (4959 tok)
- ui/hud/hotbar.tscn (74 tok)
- ui/hud/hotbar_slot.gd (1666 tok)
- ui/hud/hover_preview.gd (483 tok)
- ui/hud/hover_preview.tscn (105 tok)
- ui/hud/hud_divider.gd (489 tok)
- ui/hud/hud_style.gd (779 tok)
- ui/hud/movement_bar.gd (580 tok)
- ui/hud/stat_bar.gd (874 tok)
- ui/hud/target_panel.gd (1357 tok)
- ui/hud/target_panel.tscn (290 tok)
- ui/hud/tooltip_card.gd (2119 tok)
- ui/hud/unit_panel_3d.gd (2779 tok)
- ui/hud/unit_panel_3d.tscn (1047 tok)
- ui/hud/unit_view.gd (3128 tok)
- ui/inspect_panel.gd (289 tok)
- ui/inspect_panel.tscn (640 tok)
- ui/inventory_dock.gd (852 tok)
- ui/inventory_dock.tscn (318 tok)
- ui/item_button.gd (348 tok)
- ui/paper_doll.gd (1521 tok)
- ui/paper_doll.tscn (184 tok)
- ui/reaction_prompt.gd (194 tok)
- ui/reaction_prompt.tscn (400 tok)
- ui/side_tint.gd (181 tok)
- ui/stat_header.gd (129 tok)
- ui/stat_tooltip.gd (1426 tok)
- ui/status_text.gd (796 tok)
- ui/target_preview_panel.gd (972 tok)
- ui/target_preview_panel.tscn (430 tok)
- ui/theme/gbc_palette.gd (422 tok)
- ui/theme/tactics_theme.tres (1527 tok)
- ui/turn_chip.gd (276 tok)
- ui/turn_chip.tscn (232 tok)
- ui/turn_forecast.gd (831 tok)
- ui/turn_order_bar.gd (405 tok)
- ui/turn_order_bar.tscn (105 tok)
- ui/unit_portrait.gd (201 tok)
- ui/unit_portrait.tscn (136 tok)
- ui/vitals_bar.gd (2231 tok)

=== AI_MANIFEST.md ===
```md
# AI bundle: Tactics RPG (Godot 4.7, GDScript)
Read-only slim copy. Not runnable. Code and comments untouched.

## Removed
.godot/, addons/TileMapLayer3D (3rd-party; maps use its nodes), docs/screens, *.png *.ico *.svg *.fnt, *.uid, *.import, *.tmp, *.meta, *.asset, tests (scripts/tools/), bake tools (tools/), preview scenes, historical docs (battle_ui_redesign, run_progress, overworld_prompts), CREDITS, LICENSE.
Stripped from .tscn/.tres: `uid="uid://..."`, `unique_id=`, blank lines.
Restore: original zip.

## Entry
`project.godot` -> `scenes/battle.tscn` -> `scripts/battle/battle_view.gd` + `stage_3d.gd`.

## Map
- `scripts/battle/`: battle.gd (loop, state machine, no rendering), battle_view.gd, combat_director.gd, stage_3d.gd, unit.gd, rules.gd, combat_tuning.gd, grid.gd, map_loader.gd, terrain_tiles.gd
- `scripts/spells/`: spell_* (def, plan, targeting, behavior, registry), aeromancy/
- `scripts/inventory/`: item.gd, equipment.gd
- `ui/hud/`: current HUD. battle_ui.gd root, hotbar.gd, unit_view.gd
- `ui/` (top level): older panels, many superseded by `ui/hud/`
- `data/`: .tres units, abilities, items, biomes, tile_library
- `scenes/maps/<biome>/<size>/`: map scenes
- `shaders/`

## Docs: read by topic only
action_bar, action_points, combat_stats (hit chance, cooldowns, slots, scaling, stat effects, gear requirements), defense_system, hotbar, seamless_combat, spell_system, terrain_tileset, unit_sprites.
```

=== project.godot ===
```
; Engine configuration file.
; It's best edited using the editor UI and not directly,
; since the parameters that go here are not all obvious.
;
; Format:
;   [section] ; section goes between []
;   param=value ; assign values to parameters
config_version=5
[animation]
compatibility/default_parent_skeleton_in_mesh_instance_3d=true
[application]
config/name="Tactics RPG"
run/main_scene="res://scenes/run/title.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
[autoload]
RunState="*res://scripts/run/run_state.gd"
RunFlow="*res://scripts/run/run_flow.gd"
[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/mode=4
window/size/window_width_override=1280
window/size/window_height_override=720
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
[editor_plugins]
enabled=PackedStringArray("res://addons/TileMapLayer3D/plugin.cfg")
[rendering]
textures/canvas_textures/default_texture_filter=0
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
lights_and_shadows/directional_shadow/size=2048
lights_and_shadows/directional_shadow/soft_shadow_filter_quality=1
```

=== addons/TileMapLayer3D/plugin.cfg ===
```
[plugin]
name="TileMapLayer3D"
description="2D-to-3D tile-based level editor for 2.5D workflows"
author="DanTorrez"
version="1.0.3"
script="TileMapLayer3D_plugin.gd"
```

=== data/abilities/burning_burst.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Burning Burst"
slot_level = 1
range_tiles = 5
area_radius = 1
charge_speed = 17
roll = 1
stat = 3
save_stat = 1
damage_dice = "3d6"
damage_bonus = 0
damage_type = 1
cooldown_turns = 2
scaling_grade = 2
```

=== data/abilities/fire_bolt.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Fire Bolt"
slot_level = 0
range_tiles = 6
area_radius = 0
roll = 0
stat = 3
save_stat = 1
damage_dice = "1d10"
damage_bonus = 0
damage_type = 1
scaling_grade = 3
```

=== data/abilities/goblin_blade.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Scimitar"
slot_level = 0
range_tiles = 1
area_radius = 0
roll = 0
stat = 1
save_stat = 1
damage_dice = "1d6"
accuracy = 80
damage_bonus = 2
scaling_grade = 1
```

=== data/abilities/greataxe.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Greataxe"
slot_level = 0
range_tiles = 1
area_radius = 0
roll = 0
stat = 0
save_stat = 1
damage_dice = "1d12"
accuracy = 65
damage_bonus = 3
scaling_grade = 4
```

=== data/abilities/longsword.tres ===
```
[gd_resource type="Resource" format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Longsword"
scaling_grade = 3
damage_dice = "1d8"
damage_bonus = 3
```

=== data/abilities/quarterstaff.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Quarterstaff"
slot_level = 0
range_tiles = 1
area_radius = 0
roll = 0
stat = 0
save_stat = 1
damage_dice = "1d6"
accuracy = 80
damage_bonus = 0
scaling_grade = 1
```

=== data/abilities/shortbow.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Shortbow"
slot_level = 0
range_tiles = 6
area_radius = 0
roll = 0
stat = 1
save_stat = 1
damage_dice = "1d6"
accuracy = 75
damage_bonus = 2
scaling_grade = 3
```

=== data/abilities/shortsword.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="1_ability"]
[resource]
script = ExtResource("1_ability")
display_name = "Shortsword"
slot_level = 0
range_tiles = 1
area_radius = 0
roll = 0
stat = 1
save_stat = 1
damage_dice = "1d6"
accuracy = 80
damage_bonus = 2
scaling_grade = 2
```

=== data/biomes/forest.tres ===
```
[gd_resource type="Resource" load_steps=5 format=3]
[ext_resource type="Script" path="res://scripts/battle/biome_data.gd" id="1_biome"]
[ext_resource type="Resource" path="res://data/units/goblin.tres" id="3"]
[ext_resource type="Resource" path="res://data/units/goblin_archer.tres" id="4"]
[ext_resource type="Resource" path="res://data/units/orc.tres" id="5"]
[resource]
script = ExtResource("1_biome")
enemy_roster = Array[Resource]([ExtResource("3"), ExtResource("3"), ExtResource("4"), ExtResource("3"), ExtResource("5")])
enemy_count_min = 3
enemy_count_max = 5
```

=== data/biomes/plains.tres ===
```
[gd_resource type="Resource" load_steps=5 format=3]
[ext_resource type="Script" path="res://scripts/battle/biome_data.gd" id="1_biome"]
[ext_resource type="Resource" path="res://data/units/goblin.tres" id="3"]
[ext_resource type="Resource" path="res://data/units/goblin_archer.tres" id="4"]
[ext_resource type="Resource" path="res://data/units/orc.tres" id="5"]
[resource]
script = ExtResource("1_biome")
enemy_roster = Array[Resource]([ExtResource("3"), ExtResource("3"), ExtResource("4"), ExtResource("5")])
enemy_count_min = 3
enemy_count_max = 4
```

=== data/biomes/ridge.tres ===
```
[gd_resource type="Resource" load_steps=5 format=3]
[ext_resource type="Script" path="res://scripts/battle/biome_data.gd" id="1_biome"]
[ext_resource type="Resource" path="res://data/units/goblin.tres" id="3"]
[ext_resource type="Resource" path="res://data/units/goblin_archer.tres" id="4"]
[ext_resource type="Resource" path="res://data/units/orc.tres" id="5"]
[resource]
script = ExtResource("1_biome")
enemy_roster = Array[Resource]([ExtResource("4"), ExtResource("4"), ExtResource("3"), ExtResource("5")])
enemy_count_min = 3
enemy_count_max = 4
```

=== data/items/copper_ring.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Copper Ring"
item_type = 5
handedness = 0
description = "A plain band."
magic_barrier = 2
```

=== data/items/goblin_blade.tres ===
```
[gd_resource type="Resource" load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[ext_resource type="Resource" path="res://data/abilities/goblin_blade.tres" id="2_ability"]
[resource]
script = ExtResource("1_item")
display_name = "Goblin Blade"
item_type = 0
handedness = 0
ability = ExtResource("2_ability")
description = "Crude, chipped, sharp enough."
```

=== data/items/greataxe.tres ===
```
[gd_resource type="Resource" load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[ext_resource type="Resource" path="res://data/abilities/greataxe.tres" id="2_ability"]
[resource]
script = ExtResource("1_item")
display_name = "Greataxe"
item_type = 0
handedness = 1
ability = ExtResource("2_ability")
description = "Two-handed. Locks the Off Hand."
req_str = 2
```

=== data/items/health_potion.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Health Potion"
item_type = 7
handedness = 0
description = "Red and bitter."
```

=== data/items/iron_cuirass.tres ===
```
[gd_resource type="Resource" format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Iron Cuirass"
item_type = 2
description = "Heavy plate for the chest."
physical_armor = 8
req_str = 1
```

=== data/items/iron_greaves.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Iron Greaves"
item_type = 3
handedness = 0
description = "Shin and knee guards."
physical_armor = 4
req_str = 1
```

=== data/items/iron_helm.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Iron Helm"
item_type = 1
handedness = 0
description = "Plain, dented, reliable."
physical_armor = 3
```

=== data/items/jade_ring.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Jade Ring"
item_type = 5
handedness = 0
description = "Carved with a river."
magic_barrier = 3
```

=== data/items/leather_brace.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Leather Brace"
item_type = 4
handedness = 0
description = "Wrist and forearm wraps."
physical_armor = 2
```

=== data/items/longsword.tres ===
```
[gd_resource type="Resource" format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[ext_resource type="Resource" path="res://data/abilities/longsword.tres" id="2_ability"]
[resource]
script = ExtResource("1_item")
display_name = "Longsword"
ability = ExtResource("2_ability")
description = "One-handed. Dual-wieldable."
req_str = 1
```

=== data/items/mana_potion.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Mana Potion"
item_type = 7
handedness = 0
description = "Faintly blue."
```

=== data/items/quarterstaff.tres ===
```
[gd_resource type="Resource" load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[ext_resource type="Resource" path="res://data/abilities/quarterstaff.tres" id="2_ability"]
[resource]
script = ExtResource("1_item")
display_name = "Quarterstaff"
item_type = 0
handedness = 1
ability = ExtResource("2_ability")
description = "Two-handed. Locks the Off Hand."
```

=== data/items/shortbow.tres ===
```
[gd_resource type="Resource" load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[ext_resource type="Resource" path="res://data/abilities/shortbow.tres" id="2_ability"]
[resource]
script = ExtResource("1_item")
display_name = "Shortbow"
item_type = 0
handedness = 1
ability = ExtResource("2_ability")
description = "Two-handed. Locks the Off Hand."
req_dex = 1
```

=== data/items/shortsword.tres ===
```
[gd_resource type="Resource" load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[ext_resource type="Resource" path="res://data/abilities/shortsword.tres" id="2_ability"]
[resource]
script = ExtResource("1_item")
display_name = "Shortsword"
item_type = 0
handedness = 0
ability = ExtResource("2_ability")
description = "One-handed. Dual-wieldable."
```

=== data/items/silver_ring.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Silver Ring"
item_type = 5
handedness = 0
description = "Cold to the touch."
magic_barrier = 3
```

=== data/items/spellbook.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Spellbook"
item_type = 0
handedness = 2
description = "Off-hand only."
magic_barrier = 4
req_int = 2
```

=== data/items/sun_amulet.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Sun Amulet"
item_type = 6
handedness = 0
description = "Warm, somehow."
magic_barrier = 6
```

=== data/items/tower_shield.tres ===
```
[gd_resource type="Resource" load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="1_item"]
[resource]
script = ExtResource("1_item")
display_name = "Tower Shield"
item_type = 0
handedness = 2
description = "Off-hand only."
physical_armor = 6
req_str = 2
```

=== data/maps/tile_library.tres ===
```
[gd_resource type="MeshLibrary" format=3]
[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_ed2nm"]
albedo_color = Color(0.35, 0.6, 0.35, 1)
metallic_specular = 0.0
[sub_resource type="BoxMesh" id="BoxMesh_wp52p"]
material = SubResource("StandardMaterial3D_ed2nm")
size = Vector3(1, 0.5, 1)
[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_lkmh3"]
albedo_color = Color(0.55, 0.65, 0.35, 1)
metallic_specular = 0.0
[sub_resource type="BoxMesh" id="BoxMesh_o5nwe"]
material = SubResource("StandardMaterial3D_lkmh3")
[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_cw41i"]
albedo_color = Color(0.72, 0.66, 0.4, 1)
metallic_specular = 0.0
[sub_resource type="BoxMesh" id="BoxMesh_g6nbh"]
material = SubResource("StandardMaterial3D_cw41i")
size = Vector3(1, 1.5, 1)
[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_q2f7l"]
albedo_color = Color(0.82, 0.72, 0.52, 1)
metallic_specular = 0.0
[sub_resource type="BoxMesh" id="BoxMesh_symgk"]
material = SubResource("StandardMaterial3D_q2f7l")
size = Vector3(1, 2, 1)
[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_jblmc"]
albedo_color = Color(0.5, 0.5, 0.56, 1)
metallic_specular = 0.0
[sub_resource type="BoxMesh" id="BoxMesh_gt1px"]
material = SubResource("StandardMaterial3D_jblmc")
size = Vector3(1, 1.5, 1)
[resource]
item/0/name = "height_0"
item/0/mesh = SubResource("BoxMesh_wp52p")
item/0/mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.25, 0)
item/0/mesh_cast_shadow = 1
item/0/shapes = []
item/0/navigation_mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)
item/0/navigation_layers = 1
item/1/name = "height_1"
item/1/mesh = SubResource("BoxMesh_o5nwe")
item/1/mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)
item/1/mesh_cast_shadow = 1
item/1/shapes = []
item/1/navigation_mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)
item/1/navigation_layers = 1
item/2/name = "height_2"
item/2/mesh = SubResource("BoxMesh_g6nbh")
item/2/mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.25, 0)
item/2/mesh_cast_shadow = 1
item/2/shapes = []
item/2/navigation_mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)
item/2/navigation_layers = 1
item/3/name = "height_3"
item/3/mesh = SubResource("BoxMesh_symgk")
item/3/mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.5, 0)
item/3/mesh_cast_shadow = 1
item/3/shapes = []
item/3/navigation_mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)
item/3/navigation_layers = 1
item/4/name = "wall"
item/4/mesh = SubResource("BoxMesh_gt1px")
item/4/mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.25, 0)
item/4/mesh_cast_shadow = 1
item/4/shapes = []
item/4/navigation_mesh_transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)
item/4/navigation_layers = 1
```

=== data/units/fighter.tres ===
```
[gd_resource type="Resource" load_steps=7 format=3]
[ext_resource type="Script" path="res://scripts/battle/unit_data.gd" id="1_data"]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="2_ability"]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="3_item"]
[ext_resource type="Resource" path="res://data/items/longsword.tres" id="i0"]
[ext_resource type="Resource" path="res://data/items/iron_cuirass.tres" id="i1"]
[ext_resource type="Resource" path="res://data/items/iron_helm.tres" id="i2"]
[resource]
script = ExtResource("1_data")
display_name = "Fighter"
max_hp = 32
ac = 16
prof = 2
str_mod = 3
dex_mod = 1
con_mod = 2
int_mod = 0
wis_mod = 0
spd = 10
move = 4
jump = 1
discipline_ranks = { &"warrior": 2 }
abilities = Array[ExtResource("2_ability")]([])
starting_equipment = Array[ExtResource("3_item")]([ExtResource("i0"), ExtResource("i1"), ExtResource("i2")])
```

=== data/units/goblin.tres ===
```
[gd_resource type="Resource" load_steps=6 format=3]
[ext_resource type="Script" path="res://scripts/battle/unit_data.gd" id="1_data"]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="2_ability"]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="3_item"]
[ext_resource type="Resource" path="res://data/items/goblin_blade.tres" id="i0"]
[ext_resource type="Resource" path="res://data/items/leather_brace.tres" id="i1"]
[resource]
script = ExtResource("1_data")
display_name = "Goblin"
max_hp = 12
ac = 13
prof = 2
str_mod = 0
dex_mod = 2
con_mod = 0
int_mod = 0
wis_mod = 0
spd = 11
move = 4
jump = 1
abilities = Array[ExtResource("2_ability")]([])
starting_equipment = Array[ExtResource("3_item")]([ExtResource("i0"), ExtResource("i1")])
```

=== data/units/goblin_archer.tres ===
```
[gd_resource type="Resource" load_steps=5 format=3]
[ext_resource type="Script" path="res://scripts/battle/unit_data.gd" id="1_data"]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="2_ability"]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="3_item"]
[ext_resource type="Resource" path="res://data/items/shortbow.tres" id="i0"]
[resource]
script = ExtResource("1_data")
display_name = "Goblin Archer"
max_hp = 10
ac = 13
prof = 2
str_mod = 0
dex_mod = 2
con_mod = 0
int_mod = 0
wis_mod = 0
spd = 12
move = 4
jump = 1
abilities = Array[ExtResource("2_ability")]([])
starting_equipment = Array[ExtResource("3_item")]([ExtResource("i0")])
```

=== data/units/mage.tres ===
```
[gd_resource type="Resource" load_steps=7 format=3]
[ext_resource type="Script" path="res://scripts/battle/unit_data.gd" id="1_data"]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="2_ability"]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="3_item"]
[ext_resource type="Resource" path="res://data/abilities/fire_bolt.tres" id="a0"]
[ext_resource type="Resource" path="res://data/abilities/burning_burst.tres" id="a1"]
[ext_resource type="Resource" path="res://data/items/quarterstaff.tres" id="i0"]
[resource]
script = ExtResource("1_data")
display_name = "Mage"
max_hp = 18
ac = 12
prof = 2
str_mod = -1
dex_mod = 2
con_mod = 1
int_mod = 3
wis_mod = 1
spd = 12
skill_slots = 6
move = 4
jump = 1
discipline_ranks = { &"cinder": 2, &"torrent": 1 }
abilities = Array[ExtResource("2_ability")]([ExtResource("a0"), ExtResource("a1")])
starting_equipment = Array[ExtResource("3_item")]([ExtResource("i0")])
```

=== data/units/orc.tres ===
```
[gd_resource type="Resource" load_steps=7 format=3]
[ext_resource type="Script" path="res://scripts/battle/unit_data.gd" id="1_data"]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="2_ability"]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="3_item"]
[ext_resource type="Resource" path="res://data/items/greataxe.tres" id="i0"]
[ext_resource type="Resource" path="res://data/items/iron_helm.tres" id="i1"]
[ext_resource type="Resource" path="res://data/items/iron_cuirass.tres" id="i2"]
[resource]
script = ExtResource("1_data")
display_name = "Orc Brute"
max_hp = 30
ac = 13
prof = 2
str_mod = 3
dex_mod = 1
con_mod = 3
int_mod = 0
wis_mod = 0
spd = 8
move = 4
jump = 1
abilities = Array[ExtResource("2_ability")]([])
starting_equipment = Array[ExtResource("3_item")]([ExtResource("i0"), ExtResource("i1"), ExtResource("i2")])
```

=== data/units/orc_warlord.tres ===
```
[gd_resource type="Resource" load_steps=7 format=3]
[ext_resource type="Script" path="res://scripts/battle/unit_data.gd" id="1_data"]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="2_ability"]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="3_item"]
[ext_resource type="Resource" path="res://data/items/greataxe.tres" id="i0"]
[ext_resource type="Resource" path="res://data/items/iron_helm.tres" id="i1"]
[ext_resource type="Resource" path="res://data/items/iron_cuirass.tres" id="i2"]
[resource]
script = ExtResource("1_data")
display_name = "Orc Warlord"
max_hp = 90
ac = 16
prof = 3
str_mod = 4
dex_mod = 1
con_mod = 4
int_mod = 0
wis_mod = 0
spd = 8
move = 4
jump = 1
abilities = Array[ExtResource("2_ability")]([])
starting_equipment = Array[ExtResource("3_item")]([ExtResource("i0"), ExtResource("i1"), ExtResource("i2")])
```

=== data/units/ranger.tres ===
```
[gd_resource type="Resource" load_steps=6 format=3]
[ext_resource type="Script" path="res://scripts/battle/unit_data.gd" id="1_data"]
[ext_resource type="Script" path="res://scripts/battle/ability.gd" id="2_ability"]
[ext_resource type="Script" path="res://scripts/inventory/item.gd" id="3_item"]
[ext_resource type="Resource" path="res://data/items/shortbow.tres" id="i0"]
[ext_resource type="Resource" path="res://data/items/leather_brace.tres" id="i1"]
[resource]
script = ExtResource("1_data")
display_name = "Ranger"
max_hp = 24
ac = 14
prof = 2
str_mod = 1
dex_mod = 3
con_mod = 1
int_mod = 0
wis_mod = 2
spd = 11
move = 5
jump = 1
discipline_ranks = { &"ranger": 2 }
abilities = Array[ExtResource("2_ability")]([])
starting_equipment = Array[ExtResource("3_item")]([ExtResource("i0"), ExtResource("i1")])
```

=== docs/action_bar.md ===
```md
# Action bar (bottom center)

`ui/action_bar.tscn` replaces the old command menu (`command_menu.*` is now unused). Same API:
`update_commands(unit, can_act, targeting, can_end_turn)`, `ability_pressed`, `end_turn_pressed`.

- **Weapon actions** (3 x 2 squares, icon text `AA`) and **spell actions** (4 x 2 squares, icon text `SS`).
  A spell is any ability with magical damage or a spell level (`AbilityText.is_spell`). Empty squares keep the size.
- **Description box**: short and simple. Shows the hovered ability, else the one being aimed, else a hint:
  name, one line of numbers (`1 AP | Range 6 | 5 ticks`), one line of effect (`DEX save | 2d6 magical`).
  Wording lives in `AbilityText.brief()`.
- **Aim controls** (inside the description box, only while aiming): a **Tier** row (`1  1 AP`, `2  2.5 AP`,
  `3  4.5 AP`) for tiered spells, and a **Lock** row (`Tile` / `Unit`) for charged spells. Plain attacks show neither.
  Keys 1 / 2 / 3 still pick the tier. Unaffordable tiers are greyed out. The bar emits `tier_selected(tier)` and
  `lock_mode_changed(lock_on_unit)`; battle_view owns the state and pushes it back with `set_aim(tier, lock_on_unit)`.
- **Equipment (I) button** in its own box to the right of the description. It opens the full Equipment window
  (same as pressing I). The action bar emits `equipment_pressed`; battle_view opens the window.
- Swap the `AA` / `SS` text for real icons in `ui/ability_slot.gd` (`setup`).

The attack preview panel (bottom right) no longer has Tier or Lock controls. It only reports the forecast:
title with tier and AP, roll line, target cards, friendly-fire warning and a one-line charge note.
```

=== docs/action_points.md ===
```md
# Action Points (AP)

AP replaced the old Action / Bonus / Reaction pips and spell slots. Every weapon attack and spell spends AP.

## Rules (all numbers in `scripts/battle/combat_tuning.gd`)
| Rule | Value |
|---|---|
| Max AP per unit | 8 (`AP_MAX`) |
| Recovered at the start of each unit's own turn | +2 (`AP_REGEN`), capped at the max |
| Starting AP | 0, so a unit's first turn begins with 2 |
| Weapon attack or spell, Base | 1.5 (`AP_ATTACK_COST`, per-ability override: `Ability.ap_cost`) |
| Spell at Tier 2 | +1.5 = 3 total (`AP_TIER2_SURCHARGE`) |
| Spell at Tier 3 | +3.5 = 5 total (`AP_TIER3_SURCHARGE`) |
| Opportunity attack | costs the reactor's melee attack (1.5 AP); the reactor needs the AP |
| Charged spells | AP is paid at commit and never refunded (fizzle, caster death, target death) |

All values are multiples of 0.5, so float math is exact.

## Pacing (the intent behind the numbers)
- **Base 1.5, +2 per turn**: one Base spell per turn with 0.5 left over; three Base spells every two turns (3 of 4 AP).
- **Tier 2 = Base + 1.5 (3 total)**: ready after 2 turns of saving (4 AP, 1 left over).
- **Tier 3 = Base + 3.5 (5 total)**: ready after 3 turns of saving (6 AP, 1 left over).
- The 8 AP cap fits Tier 3 + Tier 2 (8 exactly).
- The surcharges were not changed when the Base cost went from 1 to 1.5, so the tier totals went up by 0.5 as well.
To retune, change only `AP_MAX`, `AP_REGEN`, `AP_ATTACK_COST` and the two surcharges in `combat_tuning.gd`.

## Choosing the tier
The tier is a per-cast decision, not a learned level. While aiming a spell, press **1 / 2 / 3** to change it
(the aim restarts because each tier has different aim steps). An unaffordable tier is refused with a log line.
The preview panel title shows `Spell - Tier N - X AP`. The tier is stored in `SpellPlan.tier`, committed with
the cast, and the resolution (even when charged) uses it.

## Code map
- `Unit`: `ap`, `max_ap`, `start_turn()` (+regen), `can_afford(cost)`, `can_use(a)` (Base cost),
  `max_affordable_tier(a, max_tier)`, `spend(a, tier)`.
- `Ability.ap_cost_for_tier(tier)`.
- `Battle.use_ability` / `_use_spell` / `_commit_cast` check and spend AP; `Battle.spell_context(user, spell, tier)`.
- UI: `ActiveUnitPanel` (AP readout and cost line), `AbilityText.cost_name` ("1.5 / 3 / 5 AP"),
  `TargetPreviewPanel.show_preview(..., tier)`.

## Removed
`Unit.action / bonus / reaction`, `Unit.slots`, `Unit.spell_tiers`, `UnitData.slots`, `UnitData.spell_tiers`,
`Ability.Cost`, `Ability.cost`, `BattleView.sample_spell_tier`. `Ability.slot_level` stays as a label
(>0 means "this is a spell") and no longer spends anything.

## Not done yet
- Enemy AI still makes one attack per turn (it will bank AP, which only feeds its opportunity attacks).
- No Tier selection for plain `Ability` spells like Burning Burst (they have no tiers).
- Breach / Overload still need `apply_cascading_status()` wired into `Battle._apply_damage`.
```

=== docs/combat_stats.md ===
```md
# Combat stats, cooldowns and gear requirements

All numbers live in `scripts/battle/combat_tuning.gd`. Change them there only.

## Hit chance and advantage

- ATTACK rolls use a d100. Hit chance = `Ability.accuracy` + DEX mod x 2, clamped to 5-95%. Armor never changes it.
- A miss deals 0 damage and adds no Armor Shred or Fracture. A hit on a roll of 5 or under is a critical (dice doubled, flat bonus not).
- Advantage rolls twice and keeps the better die (75% becomes 94%), disadvantage keeps the worse (75% becomes 56%). They cancel each other and never stack. `Rules.get_roll_mode` is the only place that decides them.
- Advantage: target exposed, stunned, silenced or restrained; attacker flanking (behind or beside the target's `Unit.facing`); ranged attack from high ground.
- Disadvantage: ranged attack with an enemy adjacent, attacking uphill, target obscured.
- SAVE spells still use d20 + stat mod + PROF against the spell DC.

## Cooldowns

- `Ability.cooldown_turns`: 0 = none, 1 = unusable on the user's next turn.
- Using the ability calls `Unit.spend`, which starts the cooldown. `Unit.start_turn` ticks it. `can_use` and `max_affordable_tier` refuse while it runs.
- Weapon attacks have no cooldown.

## Skill slots

- `UnitData.skill_slots` caps learned skills and spells (-1 uses `DEFAULT_SKILL_SLOTS`, 4). `Unit.learn()` returns false when full.
- Weapon attacks and gear use no slots. The Mage has 6.

## Scaling grades

- `Ability.scaling_grade` (NONE, E, D, C, B, A, S) scales the ability's `stat`.
- Flat damage = floor(stat mod x multiplier). Multipliers: E 0.25, D 0.5, C 0.75, B 1.0, A 1.5, S 2.0.
- A negative mod adds nothing (no penalty). The bonus is added once per hit and is not doubled on a crit.
- It applies to ATTACK, SAVE and AUTO abilities. The hit forecast includes it.

## Stat effects

Only positive mods count.

| Stat | Side | Effect | Per point |
|------|------|--------|-----------|
| STR | attacker | Shred bonus: physical impact into Armor Shred | +10% |
| DEX | attacker | Pierce: share of physical damage that skips Physical Armor | 5% (max 50%) |
| INT | attacker | Magic Pen: share of magical damage that skips Magic Barrier | 5% (max 50%) |
| WIS | defender | Resolve: less impact taken, so stacks build slower | -5% (max 50%) |
| CON | defender | Fracture bonus: magical impact needed per Fracture stack | +8% (max 50%) |

Pierced damage goes straight to Core Health but still feeds the impact pools. DEX also sets hit chance.

## Gear requirements

- `Item.req_str`, `req_dex`, `req_con`, `req_int`, `req_wis` are minimum stat mods. 0 = none.
- `Equipment.mods` is set by `Unit`. `try_equip` and `preview` fail with "<item> needs STR 2 (has 1)." when a mod is too low. An `Equipment` with empty mods skips the check.
- Tooltips show a REQUIRES section.
- Current gear: Greataxe STR 2, Tower Shield STR 2, Iron Cuirass STR 1, Iron Greaves STR 1, Longsword STR 1, Shortbow DEX 1, Spellbook INT 2.

## UI

- Hotbar slots show the turns of cooldown left in the corner and grey out. Tooltips add the cooldown, the scaling line and an "On cooldown" footer.
- The unit panel shows skill slots as `SK used/max`.
```

=== docs/defense_system.md ===
```md
# Dual-Pool Ablative Defense, Threshold Accumulator, Cascading Status

Code: `Unit.take_damage(amount, type)` and `Unit.apply_cascading_status(category)` in
`scripts/battle/unit.gd`. All numbers live in `scripts/battle/combat_tuning.gd`.
Tests: `godot --headless -s tests/test_defense.gd`

## Phase 1: `take_damage(amount, type)` (type = `Ability.DamageType.PHYSICAL | MAGICAL`)
Exact spec order. (Optional, off by default: `APPLY_RESISTANCE_IN_TAKE_DAMAGE` in `combat_tuning.gd` scales
damage by `1 - resistance` first. Until it is on, Disrupt lowers resistance but nothing reads it.)
1. Ablative: Physical Armor (physical) / Magic Barrier (magical) absorbs first; the remainder hits Core Health.
2. Accumulate: `dealt` (defense + core) is added to `physical_impact_pool` / `magic_impact_pool`.
   If the defender still had Physical Armor (physical hit) or Magic Barrier (magic hit) when the hit
   landed, only 70% is added (`IMPACT_RESIST_WHILE_DEFENDED` = 0.30). Damage taken is unchanged.
3. Stacks: one Armor Shred / Fracture per full 12% of `max_hp` in the pool, cap 7. Full thresholds are
   consumed even when the cap swallows the stack. The sub-threshold remainder stays in the pool across
   hits (small hits add up), but `Unit.start_turn()` wipes both pools, so unfinished progress is lost when
   the unit's turn begins. Earned stacks are kept.

Returns `{incoming, after_resistance, to_defense, to_core, stacks_gained}`.
Zero/negative damage and damage to dead units are ignored.

## Phase 2: `apply_cascading_status(category)` (call on the TARGET)
First match wins:

| Tier | Check (physical / magical) | Result |
|---|---|---|
| 3 Overload | `armor_shred_stacks` / `fracture_stacks` >= 5 | consume 5 stacks, record effect |
| 2 Breach | `armor_shred_stacks` / `fracture_stacks` >= 3 | record effect, no stacks consumed |
| 1 Disrupt | always | `magic_resistance` / `physical_resistance` -= 0.10 (floor -0.5) |

Returns `{tier, effect, stacks_consumed, resistance_delta}`. Overload/Breach effects are stored in
`Unit.statuses` (effect id -> turns left). Nothing consumes them yet.

## Integration
- `hp` / `max_hp` remain the Core Health fields; `current_core_health` / `max_core_health` alias them.
- `Ability.damage_type` (default PHYSICAL). Fire Bolt and Burning Burst are MAGICAL.
- `Battle._apply_damage` passes the ability's type and adds `report` to each result.
- `UnitData` gained `physical_armor`, `magic_barrier`, `physical_resistance`, `magic_resistance` (all default 0, so
  existing units behave exactly as before until you give them values).

## Gear: Physical Armor = physical health, Magic Barrier = magic health
`Item.physical_armor` / `Item.magic_barrier`, summed by `Equipment.total_defense(property)`. Gear sets the pool ceiling
(`max_physical_armor` / `max_magic_barrier`). A unit spawns full. Mid-battle equipping only raises the ceiling;
unequipping lowers it and clamps the current value. Re-equipping never refills, so swapping gear
can't heal. Gear does not touch resistance.

| Item | Physical Armor | Magic Barrier |
|---|---|---|
| Iron Cuirass | 8 | |
| Iron Greaves | 4 | |
| Iron Helm | 3 | |
| Tower Shield | 6 | |
| Leather Brace | 2 | |
| Sun Amulet | | 6 |
| Spellbook | | 4 |
| Jade Ring | | 3 |
| Silver Ring | | 3 |
| Copper Ring | | 2 |

Tooltips on equipment slots show the bonus (`Item.defense_summary()`).
`tests/test_combat_director.gd` zeroes gear defense in `mk_unit` because it asserts raw HP loss.
```

=== docs/hotbar.md ===
````md
# Hotbar (bottom of the battle screen)

Replaces the old layered action menu (`ui/hud/action_menu.*` is deleted). Layout only; it keeps the
existing look (palette, frames, fonts).

```
    [ AP ]  [   MOVE   ]                                      <- two tabs, no bottom edge, open into the box
 [hands MH OH] <> [weapon actions] <> [        spells        ]   [ END TURN ]  [armor] <> [rings]
   2 x 2 cells      2 cols x 2 rows     6 cols x 2 rows           [Esc][ I ]     2 x 2     R1 R2
                                                                   [ + ][ - ]               AM
```
`<>` is a divider (`ui/hud/hud_divider.gd`: ink groove with diamond end caps and a centre stud).

- **Boxes** use the unit panel's frame (`ui/theme/gbc_frame.png`, the double line) through `ui/hud/hud_style.gd`
  (`frame()`), with a tighter content margin. Slots and buttons are flat like the theme's buttons: usable slots
  white with an ink / accent border, unusable ones grey, empty ones flat BG, the aimed ability ink-filled. No bevel.
- **Tabs**: the AP bar and the movement bar each sit in their own container (`HudStyle.tab()`: the frame without
  its bottom edge). The tabs overlap the main box's top border by `FRAME_PX`, so the border is open under them and
  they read as tabs of the box. The tabs line up with the box: the AP tab starts at its left edge and its bar is as wide as hands + weapon actions; the movement tab ends at its right edge and its bar is as wide as the spells; the gap between the tabs sits over the middle divider. The AP tab is taller (bar 26 px), the movement tab shorter (bar 14 px).
- **Hands**: Main Hand and Off Hand, two big slots side by side (each 2 x 2 cells).
- **Weapon actions**: abilities granted by worn weapons. 2 columns x 2 rows.
- **Spells**: every other ability. 6 columns x 2 rows (12 max; raise `SPELL_COLS` if a unit has more).
- **AP bar** (`ui/hud/ap_bar.gd`): in the left tab, over hands + weapon actions. One block per AP, each split in two so half points show; ink-outlined pips, white empty, green filled, all the same size.
- **Movement bar** (`ui/hud/movement_bar.gd`): in the right tab, over the spells. Hover a blue tile on the map and the segments that
  walk would spend turn dark gray. No number label on the bar (hover for the tooltip). Nothing is spent until the click, then the bar drops by the whole
  cost at once (`Battle.move_unit` pays `path.size()` up front; no per-step update).
- **Spent previews** (all dark gray, `Palette.SPENT_PREVIEW`): the movement bar (hovered walk), the AP bar (the ability under the mouse, else the aimed one, else the keyboard cursor; the halves it would empty turn gray) and, on the target panel, the HP / Magic Barrier / Armor bars (the part of the average roll each would lose; armor or shield soaks first, the rest hits HP, same order as `Unit.take_damage`).
- **Gear box**: the leftmost box (before the hands). A row of empty slots on top (2 over the armor, 2 over the rings + amulet; `SPARE_COLS_LEFT` / `SPARE_COLS_RIGHT`),
  a horizontal divider (`GEAR_ROW_GAP` above and below), then the armor and ring rows. The top slots are blank cells (flat BG, grey border) and do nothing yet.
- **End box**: END TURN (ends the turn at once, no confirmation), Esc, I (equipment), + / - (zoom).
- Sizes: `WEAPON_COLS`, `SPELL_COLS`, `ARMOR_COLS`, `JEWELRY_COLS`, `ROWS`, `CELL` in `ui/hud/hotbar.gd`.

## Tooltips replace the description box

Hovering any slot shows a compact card (300 px wide, `WIDTH` in `ui/hud/tooltip_card.gd`): title, subtitle (school, or WEAPON ATTACK / SPELL),
a stats line (`RANGE 6 . 1.5 / 3 / 5 AP`), a divider, one short paragraph, then one row per tier (`T1`, `T2`, `T3`). The card holds only
what is unique to that ability. Worn items show their kind, description, defense and the attack they grant.

**Keywords.** A rule shared by several abilities is a `[Keyword]` in the text (`[Bounce]`, `[Spread]`, `[Pierce]`;
obvious rules like charge, save, fracture and shred are plain words, not keywords). Each keyword used by the ability is drawn as its own small card stacked to the
right of the main card. Definitions live once in `scripts/spells/keywords.gd` (`DEFS`); numbers in them come from the tuning files.
To add one: add an entry to `DEFS`, then write `[Name]` in any ability text.

**Where the words come from.** `AbilityText.body_text()` writes the paragraph from the ability's numbers: bullets in dividers-separated groups, always in this order: timing and aim (`Charge: 5 ticks.` / `Charge: instant.`, `Target: ...`), effect (`Deals 2d6 magic damage to the target.`),
the tiers, then the rules at the very bottom (`DEX save (DC INT).` `Builds Fracture.` or `Attack roll (STR).` `Builds Armor Shred.`). An `effect_text` with `\n` in it is several bullets. The effect sentence is `Ability.effect_text`
(optional; `{dmg}` becomes the dice, `{echo}` / `{last}` / `{f1len}` ... come from `Keywords.tokens()`). With no `effect_text` a default is
written from roll and radius. Tier lines are `SpellDef.tier_text`.
The wording lives in `AbilityText.tooltip()` and `UnitView._gear_tip()`; both return plain dictionaries.
The AP bar, movement bar, END TURN and the small buttons use ordinary text tooltips.

## How it works

- `UnitView.hotbar(unit, can_act)` builds all the data (the bar never sees a Unit).
- `ui/hud/hotbar.gd` builds the nodes once and updates the slots in place, so a tooltip stays up while the
  numbers refresh. Signals: `ability_chosen`, `gear_chosen`, `end_turn_pressed`, `end_turn_answered`,
  `back_pressed`, `inventory_pressed`, `zoom_requested`.
- `Mode` decides what is clickable: READY (everything), AIMING (abilities + Esc), CONFIRM (Esc, YES / NO),
  LOCKED (nothing; text playing or the equipment window is open). Tooltips always work.
- Clicking an ability goes straight to target selection. While aiming, clicking another ability switches to it.
- **Tiers by clicking.** Clicking the spell you are already aiming goes up a tier: first click Base, second click Tier 2,
  third click Tier 3 (`BattleUI.aim_tier_up_requested` -> `BattleView._on_aim_tier_up`). It stops at the spell's `max_tier`
  (weapon attacks and Burning Burst have no tiers, so a second click does nothing), and a tier the unit can't pay for is
  refused with a log line ("Tier 2 needs 3 AP, X has 2"). The aimed slot (ink-filled) (any selected action, spell or weapon) wears a `T1` / `T2` / `T3` badge under its initials, and the attack preview box no longer repeats the tier. The AP bar previews that tier's cost; hovering the aimed
  slot previews the next tier's cost (what one more click buys). Keys 1 / 2 / 3 still pick a tier directly.
- **Esc resets it.** Esc / right click / the Esc button goes up one layer: undo an aim step, else drop a raised tier back to
  Base (the spell stays aimed), else leave targeting.
- Clicking a worn item opens the equipment window.
- Keyboard: the first arrow key shows a cursor over the usable abilities, arrows move it, Enter picks.
- The old ATTACK_MENU state is gone from `BattleUI` (ROOT_MENU goes straight to TARGET_SELECT).
- The battle log now sits above the hotbar instead of replacing the menu; the bar is locked while it plays.
- Not on the bar yet: the B / K / G / M / L buttons from the reference.

## Tile / Unit lock buttons (forecast box)

Charged casts (Burning Burst, Thunder...) show a **[TILE] [UNIT]** row at the bottom of the forecast box,
while aiming and while the target panel is open. Same choice as the `L` key.
- `ForecastBox` only displays it and emits `lock_mode_changed(lock_on_unit)`; `BattleUI` re-emits it.
- `battle_view._set_lock_mode()` owns `lock_on_unit`, switches the pending cast (so no re-aim is needed) and pushes
  the result back with `hud.set_lock_mode(lock_on_unit, unit_available)`.
- UNIT is greyed out when the picked tile has nobody on it. The footer line (`LOCKS TILE 6T` / `FOLLOWS UNIT 6T`) is
  composed by the box from the forecast's `lockable` / `lock_ticks`; battle_view only sends warnings like `FRIENDLY FIRE`.
- Test: `godot --headless -s tests/test_forecast_lock.gd`

## Target panel buttons follow the tilt

CONFIRM / CANCEL are drawn inside the target panel's flat viewport (`UnitPanel3D.set_footer`), in a transparent strip
under the card, so `pseudo3d_panel.gdshader` bends them with it. Controls behind a shader can't take the mouse, so
`TargetPanel._input` maps each mouse event back through the tilt (`UnitPanel3D.to_flat`, the shader's math reversed)
and hit-tests the buttons in flat coordinates. Hover selects, press + release on the same button chooses it; events
that are not on a button pass through to the map. Test: `godot --headless -s tests/test_target_buttons_tilt.gd`

## After a player's attack

- The attack's log is part of the attack: while it plays (`LOG_PLAYING` with `_attack_active`) the HUD face is
  EXECUTING, so the hotbar and forecast box stay hidden, like on an enemy turn. The log sits at the bottom.
- `BattleLog.hold_last` (set on CONFIRM, cleared in `_finish_attack`): lines inside the burst still advance by
  themselves, but the last line waits with its blinking arrow. **Enter or a click** closes it; only then does the
  HUD come back (`_on_log_finished` -> `_finish_attack`). Enemy-turn logs are unchanged and still auto-advance.
- `_finish_attack` returns to **aiming the same ability** (tier back to 1) when the unit can still use it; otherwise to the plain
  menu. A charged cast or an empty AP bar falls back to the menu through battle_view's `aim_cancelled()`.
- The floating "Thunder 8" cast label above a charging tile is gone (the purple tiles remain).
  `Stage3D.set_cast_labels()` is still there, unused.
- Tests: `tests/test_battle_log_hold.gd`, and the REQ1 / REQ6 section of `tests/test_battle_ui.gd`.
````

=== docs/seamless_combat.md ===
```md
# Seamless on-map combat (grid-based attack execution)

No battle scene swap. The camera stays isometric, pushes in a little on the action, and every
attack plays out on the live tiles. All visuals are code-built placeholders (quads, spheres, rings,
particles, labels), so the sequencing and feel can be tuned before any art exists.

## Flow
`Battle` resolves an action instantly (rules never wait on visuals) and emits
`action_executed(user, ability, cell, results, tag)`. `CombatDirector` queues it and plays it while
`battle.presenting` is true. Input, enemy AI and turn changes wait on that flag.

    toast -> camera focus -> windup -> strike / projectile / spell -> impact -> recovery -> release

| Kind  | Picked when                              | Staging                                              |
|-------|------------------------------------------|------------------------------------------------------|
| MELEE | range 1                                  | lean back, lunge into target, slash streak           |
| ARROW | weapon (STR/DEX) at range               | draw, recoil, arrow flies on an arc                  |
| BOLT  | magic (slot / save / auto / INT+) at range | rune circle, caster rises, orb flies                |
| BURST | `area_radius > 0`                        | tiles light up, orb lobs in, shockwave, staggered hits |

Impact: tile flash, particle burst, white-hot flash, hit-stop (freeze), camera shake, knockback,
floating number (MISS / n / n! / RESIST), HP label updates on the beat, death fades after the freeze
plus slow-mo. Misses dodge sideways. A charged spell that finds nothing gets a FIZZLE beat.
Opportunity attacks play inside the move (the walk waits, then continues).

## Tuning (top of `scripts/battle/combat_director.gd`, or at runtime on `view.director`)
- `enabled` off = old instant behaviour. `camera_focus_enabled`, `hit_stop_enabled`, `shake_enabled`, `show_toast`.
- `speed` (1.0 normal). Hold SPACE for `fast_forward_mult` (2.5x).
- `focus_zoom` (0.78 = push in 22%). Long shots automatically stay wider.
- Timing constants (`MELEE_WINDUP`, `SPELL_WINDUP`, ...), hit feel (`STOP_*`, `SHAKE_*`, `KNOCKBACK_DIST`).

## Swapping in real art later
Replace only the bodies of the small helpers: `_fly`, `_burst`, `_slash`, `_ring`, `_magic_circle`,
`_flash_unit`, `_float_text`. Sequencing, gating and tests stay as they are.

## Files
New: `scripts/battle/combat_director.gd`, `tests/test_combat_director.gd`.
Changed: `battle.gd` (signal + `presenting` gate), `stage_3d.gd` (camera focus/shake + accessors),
`battle_view.gd` (creates the director; HUD and highlights hold still while an action plays).

Tests: `godot --headless -s tests/test_combat_director.gd`
```

=== docs/skills.md ===
```md
# Skills: disciplines, archetypes and learning requirements

Code: `scripts/skills/` (`discipline.gd`, `skill_def.gd`, `skill_catalog.gd`). Learning gate: `Unit.learn_block_reason`.
Test: `godot --headless -s tests/test_skills.gd`

## Requirements
A `SkillDef` is an `Ability` with a primary `discipline`, an `archetype` and `requirements` (discipline id -> rank). A unit
can learn it when it meets **every** listed rank. Most skills list one ("Requires 2 Rogue"). Hybrids list several
("Requires 2 Cinder, 1 Torrent"): Steam Burst, Storm Surge, Mudslide and Thorn Volley. The primary discipline sets the
stat and the first part of the school label; hybrids read "CINDER + TORRENT . HYBRID". Attribute scores are not checked.
Set a hybrid with `"req": {&"cinder": 2, &"torrent": 1}` in the catalog row's extras.

Ranks live in `UnitData.discipline_ranks` (`{ &"rogue": 2 }`) and `Unit.discipline_ranks`. There is no class lock:
any unit with the rank can learn any discipline's skills. `Unit.learn()` returns false when blocked;
`Unit.learn_block_reason(a)` gives the message ("Death Mark needs 2 Rogue (has 1)."). The tooltip shows
"Requires 2 Rogue (you: 1)." and the subtitle reads e.g. ROGUE . ASSASSIN.

## Learned vs memory slots
`Unit.learn()` always learns a skill that passes the rank check. It goes into a memory slot if one is free
(`skill_slots`), otherwise into the library. Only memorized skills reach the hotbar. `memorize(a)` / `unmemorize(a)` swap them,
`learned_skills()` / `memorized_skills()` read them. The inventory window's Skills tab shows both and lets you click to swap.

## Skill Attributes (code name: disciplines)
| Branch | Stat | Discipline | Archetypes |
|---|---|---|---|
| Combat | STR | Warrior | Vanguard, Sentinel |
| Techniques | DEX | Rogue | Assassin, Skirmisher |
| Techniques | DEX | Ranger | Deadeye, Pathfinder |
| Arcane | INT | Tempest, Torrent, Cinder | (one school each) |
| Divine | WIS | Verdant, Tremor | (one school each) |

## What a skill can do today
Dice, damage type, scaling grade, area, charge time (used for traps / quakes), cooldown, AP, plus two riders on `SkillDef`:
- `apply_status` / `apply_status_turns`: puts `exposed`, `restrained` or `wet` on each victim that was hit (not missed, did not save).
  Exposed and Restrained already give attackers Advantage (`Rules.get_roll_mode`).
- `vs_status` / `vs_status_mult`: victims with that status take multiplied damage (Glacial Spike vs Wet).

## Not implemented yet (needs new engine features)
Leaps / vaults / repositioning, pushes into hazards, taunt and intercept, stealth, Overwatch reactions, terrain
creation (pillars, mud, difficult ground, burning tiles), healing and cleanse, Resolve buffs, updrafts.
The catalog only uses what exists, and tooltips only describe what the skill really does. The archetype blurbs in
`discipline.gd` keep the design intent.

## Adding a skill
Append a row to `SkillCatalog._rows()`. Everything else (school label, requirement line, learning gate) follows.
`BattleView.grant_class_skills` (default on) gives each player unit every catalog skill it qualifies for until its slots fill.

## Inventory window UI
The stats panel of the equipment window (`ui/equipment_window.gd`) has two tabs.
- **Stats:** vitals, attributes, then a Status section (title, rule, icon row) with the unit's status effects and Armor Shred / Fracture stacks (`ui/status_text.gd`). The corner number is turns left, or the stack count.
- **Skills:** a Memory section (one square per skill slot, empty ones blank) and a Learned section (every learned skill; ones in memory are drawn inverted). On your own units a click memorizes a skill or takes it out of memory; enemy previews are read-only.
The Stats page keeps `PAGE_MIN_HEIGHT`. The Skills page fills the same space, wraps its rows and hint text, and scrolls vertically when there are many skills.
```

=== docs/spell_system.md ===
```md
# Spell system (framework + Aeromancy / Electric sample)

A spell is an `Ability` (so AP cost, range, dice, the action bar and the preview panel all keep working)
plus a **behaviour** that knows how to aim and resolve it. Nothing about plain weapon attacks changed.

## Pieces (`scripts/spells/`)
| File | Job |
|---|---|
| `spell_def.gd` | `SpellDef extends Ability`: school, subschool, `tier_text`, `spell_id`. `format_entry()` prints the design format. The effect sentence is `Ability.effect_text`. |
| `keywords.gd` | Glossary of rules worth explaining (`[Bounce]`, `[Spread]`, `[Pierce]`). Each is defined once and shown as its own tooltip card. |
| `spell_behavior.gd` | Base class. Override `aim_steps()` and `resolve()`. Stateless and pure. |
| `aim_step.gd` | One decision: `UNIT`, `TILE`, `DIRECTION`, `PIVOT`, `PATH`, `FORK`. A spell is an ordered list of these. |
| `spell_plan.gd` | The player's answers, committed with the cast and resolved later. |
| `spell_result.gd` | Hits (`unit`, `scale`, `tag`) and tiles. Feeds BOTH the real resolve and the hover preview. |
| `spell_targeting.gd` | Aiming session the view drives: hover / click / skip (Enter) / back (right click). |
| `spell_geometry.gd` | Pure grid maths: 8-way snap, rays, line of effect, crosses, path validation. |
| `spell_tuning.gd` | Every number: cast-tick conversion, 33% echo, arm counts, shockwave sizes, fork lengths. |
| `spell_registry.gd` | `spell_id -> behaviour`. |

Engine hooks: `Battle.use_ability(user, spell, cell, lock, plan)`, `PendingCast.plan`, `_resolve(..., scales)`
(one damage roll, different fraction per victim), `SpellPlan.tier`, `Unit.learn()`, `Ability.is_charged()`.

## How spells work (plain version)

**Cost.** Every spell costs Action Points (AP). You pick the tier each time you cast: click the spell on the hotbar again
while aiming (2nd click = Tier 2, 3rd click = Tier 3) or press 1 / 2 / 3. Esc drops a raised tier back to Base.

| Tier | Cost | Why it exists |
|---|---|---|
| Base | 1 AP | Two per turn (you get 2 AP each turn). |
| Tier 2 | 2.5 AP | Gives up 1.5 spells to make one spell play better. Takes 2 turns of saving. |
| Tier 3 | 4.5 AP | Gives up 3.5 spells. Takes 3 turns of saving. |

Changing the tier restarts your aim, because higher tiers add aiming steps. Details: `docs/action_points.md`.

**Cast time.** Most spells charge. You choose the target now, the AP is spent now (never refunded), and the spell lands a
few ticks later. "5 ticks" means it resolves after 5 clock ticks. If the caster dies, the cast is cancelled.
- Locking a **tile** hits whoever is standing there when the spell lands.
- Locking a **unit** makes the spell follow that unit. If the unit dies, the cast is cancelled.

**Rules every spell follows**
- One cast never hits the same unit twice.
- The caster is never hit. Allies in the area are hit, so aim carefully.
- Extra hits (bounces, shockwaves, side lines, forks) use a percentage of the same damage roll.
- Each victim makes a saving throw; a passed save halves the damage.

## Spell list: Aeromancy / Electric

Damage is magical, so it hits the target's Magic Barrier first. Dice below are placeholders. Tune them in `electric_spells.gd`
and the shapes and percentages in `spell_tuning.gd`.

| Spell | Cast time | Range | Damage / save | How you aim |
|---|---|---|---|---|
| Chain Arc | 5 ticks | 6 | 2d6, DEX | Pick one enemy |
| Thunder | 9 ticks | 6 | 3d6, DEX | Pick a tile or a unit |
| Bolt | 4 ticks | 8 | 2d8, DEX | Pick a compass direction |
| Surge | 5 ticks | 8 | 2d8, DEX | Draw a path, tile by tile |

### Chain Arc
A shot at one enemy that can bounce off it to hit others.
- You need a clear line to the target. The shot stops at the first wall or unit in its way, so you cannot lock a target with
  something standing in front of it.
- If a unit steps into the line while the spell charges, that unit is hit instead, and the bounce comes off it.
- A bounce is a 2-tile line that sticks out from the target in a direction you choose (8 directions). It can hit up to 2 units for 33%.

| Tier | What changes |
|---|---|
| Base | One hit on the target. No bounce. |
| Tier 2 | You choose the bounce direction. One bounce line. |
| Tier 3 | Two bounce lines on opposite sides of the target. Turning one turns the other. |

### Thunder
A strike on a tile that ignores walls and cover. A tile only has to exist to be hit.
- The centre and the four tiles touching it (a plus shape, 5 tiles) take full damage.
- Every extra tile added by the tiers takes 33%.

| Tier | Shape |
|---|---|
| Base | Plus shape, 5 tiles. |
| Tier 2 | Each arm is 1 tile longer: 9 tiles. |
| Tier 3 | Each arm is 2 tiles longer, and the 4 corner tiles are filled: 17 tiles. |

### Bolt
A shot in a straight line that passes through every unit and stops at a wall or the map edge. Allies on the line are hit too.

| Tier | What changes |
|---|---|
| Base | Full damage to every unit on the line. |
| Tier 2 | The last unit on the line takes 33% extra. Pushing enemies against a wall pays off. |
| Tier 3 | Same, plus two 3-tile lines run alongside the bolt, one on each side of the last unit, for 33% damage. |

### Surge
A bolt you steer. You draw the path one tile at a time, up to 8 tiles, and it hits the first unit on the path, allies included.
- The path starts next to the caster, moves up, down, left or right only, cannot cross a wall, and cannot revisit a tile.
- Extra paths (forks) start from the unit just hit and only hit units that were not already hit.

| Tier | What changes |
|---|---|
| Base | One path, one victim. |
| Tier 2 | Draw a 6-tile fork from the first victim. It hits the first new unit for 50%. |
| Tier 3 | Also draw a 4-tile fork from the fork's victim. It hits the first new unit for 25%. |

## Terms used in code

The plain wording above is what players and designers should read. The code and tests use these names.

| Plain description | Code name | Where |
|---|---|---|
| Pick one unit | `AimStep.Kind.UNIT` | `aim_step.gd` |
| Pick a tile | `AimStep.Kind.TILE` | `aim_step.gd` |
| Pick a compass direction | `AimStep.Kind.DIRECTION` | `aim_step.gd` |
| Draw a path | `AimStep.Kind.PATH` (Vector Pathing) | `aim_step.gd` |
| Choose the bounce direction around the target | `AimStep.Kind.PIVOT` (Pivot Targeting) | `aim_step.gd` |
| Draw a branch from the unit just hit | `AimStep.Kind.FORK` (Manual Fork) | `aim_step.gd` |
| Stops at the first wall or unit | Line of Effect, `Geo.ray` / `Geo.line` | `spell_geometry.gd` |
| Ignores walls, only needs the tile to exist | Spread | `thunder.gd` |
| Number of ticks | `Ability.charge_speed`: ticks = ceil(100 / charge_speed) | `ability.gd` |
| Chosen tier | `SpellPlan.tier` | `spell_plan.gd` |

Engine hooks: `Battle.use_ability(user, spell, cell, lock, plan)`, `PendingCast.plan`, `SpellContext.tier`,
`Ability.is_charged()`.

## Where this differs from the original design brief
- The first spell had no name in the brief. It is called **Chain Arc**.
- **Cast times** use the same system as Burning Burst (charge speed 17 = 6 ticks): Chain Arc 5, Thunder 9, Bolt 4, Surge 5 ticks.
  The brief's numbers (3 / 4 / 2 / 3) are not used. Say if you want those instead.
- **Chain Arc** has no bounce at Base. Tier 2 adds one bounce line and Tier 3 mirrors it. The brief gave Base one bounce,
  made Tier 2 the mirrored version, and made Tier 3 a longer 3-tile bounce.
- **Bolt Tier 3** adds two side lines beside the last unit. The brief described a T-shape of 3 tiles across the end of the line.
- **Surge Tier 3** is a second 4-tile fork for 25%. The brief gave two separate 6-tile forks from the first target for 50% each.
- Tier 2 and Tier 3 are no longer "learned". The player chooses the tier on every cast and pays AP for it.

## Adding a spell
1. `scripts/spells/<school>/<spell>.gd` extending `spell_behavior.gd`: `aim_steps()` + `resolve()`.
2. Register its id in `spell_registry.gd`.
3. A `SpellDef` (see `aeromancy/electric_spells.gd`): `effect_text` (one sentence, `[Keyword]`s and `{dmg}`) and three short `tier_text` lines. Add any new shared rule to `keywords.gd`.
4. Tests in `tests/test_spells.gd` (`godot --headless -s tests/test_spells.gd`).

## Known follow-ups
- `CombatDirector` stages Thunder as a radius-1 burst at every tier and every spell as one orb. Give it `SpellResult.cells`
  (and per-hit tags) to telegraph the real shape and play bounces / forks as separate beats.
- Sample spells are granted to player casters by `BattleView.grant_sample_spells` (default on) so you can try them live.
- Enemy AI ignores SpellDefs (they need a plan).
```

=== docs/terrain_tileset.md ===
```md
# Terrain tileset

Terrain blocks are drawn from `art/tilesets/adventure_begins/AdventureBegins_Demo.png` (16x16 tiles)
by `shaders/terrain_block.gdshader`. Which tiles each block uses is the `TILES` table in
`scripts/battle/terrain_tiles.gd` (rects are in tile units from the sheet's top-left).

- `top`: tiles picked per cell for the top face (use seamless interior tiles).
- `side`: cliff tiles; row 0 is the top edge, the last row repeats downward.
- `tint`: brightness multiplier (the sheet is bright; the default is `DEFAULT_TINT`).

After editing `TILES`, re-bake the editor library so map scenes match:

    godot --headless -s tools/bake_tile_library.gd

## Side faces

The face, the tile column and the hash all come from `flat` varyings, and sampling is done in whole
texels. Do not hash an interpolated value (the normal, a UV): the hash is chaotic, so one-ulp
interpolation error picks a different tile per pixel and the face tears into sub-texel noise.
A face taller than the `side` rows keeps going by ping-ponging over the lower half of the last row
instead of restarting the tile (which would repeat the grass fringe halfway down a cliff).
```

=== docs/unit_sprites.md ===
```md
# Unit sprites

Units are billboarded `Sprite3D`s cut out of a character sheet (`art/units/Adv_Adv_demo.png`).
`scripts/battle/unit_sprites.gd` has the table of which character draws which unit
(key = the unit `.tres` file name) and the facing rules.

- Frames are 32x32, feet on the bottom row. A character is 3 frames across (0 and 2 step, 1 stands)
  by 4 rows: front, left, right, back.
- One sprite pixel is one terrain texel (`Stage3D.PIXEL_SIZE = 1/16`), so characters and ground match.
- Only the front and back rows are used; the sheet's left / right rows are ignored. A unit heading away
  from the camera shows its back, anything else shows its front. The row is picked every frame from the
  unit's heading and the camera yaw, so rotating the camera swaps front and back accordingly.
- Units face the nearest opponent at the start of a battle, face the way they walk, and face their
  target when attacking. They keep that facing when they stop.
- Walking alternates frames 0 and 2 on each hop; the unit stands on frame 1 when the move ends.
- Units with no entry in `CHARACTERS` (or whose sheet is not imported yet) get the placeholder blob.

To change a unit's art, edit its entry in `CHARACTERS`: `sheet` is the PNG, `block` is the top-left
frame (column, row) of its 3x4 block on that sheet. Open the project in the editor once after adding
a PNG so Godot imports it.
```

=== scenes/battle.tscn ===
```
[gd_scene format=3]
[ext_resource type="Script" path="res://scripts/battle/battle_view.gd" id="1_view"]
[ext_resource type="Script" path="res://scripts/battle/stage_3d.gd" id="2_stage"]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="3_theme"]
[ext_resource type="PackedScene" path="res://ui/turn_order_bar.tscn" id="4_turnbar"]
[ext_resource type="PackedScene" path="res://ui/charge_tracker.tscn" id="6_tracker"]
[ext_resource type="PackedScene" path="res://ui/battle_banner.tscn" id="11_banner"]
[ext_resource type="PackedScene" path="res://ui/reaction_prompt.tscn" id="12_reaction"]
[ext_resource type="PackedScene" path="res://ui/equipment_window.tscn" id="13_equipwin"]
[ext_resource type="PackedScene" path="res://ui/hud/unit_panel_3d.tscn" id="20_unitpanel"]
[ext_resource type="PackedScene" path="res://ui/hud/target_panel.tscn" id="21_target"]
[ext_resource type="PackedScene" path="res://ui/hud/hotbar.tscn" id="22_hotbar"]
[ext_resource type="PackedScene" path="res://ui/hud/battle_log.tscn" id="23_log"]
[ext_resource type="PackedScene" path="res://ui/hud/hover_preview.tscn" id="24_hover"]
[ext_resource type="Script" path="res://ui/hud/battle_ui.gd" id="25_ui"]
[ext_resource type="PackedScene" path="res://ui/hud/forecast_box.tscn" id="26_forecast"]
[node name="Battle" type="Node3D"]
script = ExtResource("1_view")
[node name="Stage" type="Node3D" parent="."]
script = ExtResource("2_stage")
[node name="UI" type="CanvasLayer" parent="."]
[node name="WorldPanels" type="Control" parent="UI"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
[node name="ActiveUnitPanel" parent="UI/WorldPanels" instance=ExtResource("20_unitpanel")]
unique_name_in_owner = true
layout_mode = 0
preferred_side = 1
[node name="HoverPreview" parent="UI/WorldPanels" instance=ExtResource("24_hover")]
unique_name_in_owner = true
layout_mode = 0
[node name="TargetPanel" parent="UI/WorldPanels" instance=ExtResource("21_target")]
unique_name_in_owner = true
layout_mode = 1
[node name="HUD" type="MarginContainer" parent="UI"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
theme = ExtResource("3_theme")
[node name="Rows" type="VBoxContainer" parent="UI/HUD"]
layout_mode = 2
mouse_filter = 2
[node name="TopRow" type="HBoxContainer" parent="UI/HUD/Rows"]
layout_mode = 2
mouse_filter = 2
[node name="LeftColumn" type="VBoxContainer" parent="UI/HUD/Rows/TopRow"]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
[node name="TurnOrderBar" parent="UI/HUD/Rows/TopRow/LeftColumn" instance=ExtResource("4_turnbar")]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 0
[node name="MapInfoGap" type="Control" parent="UI/HUD/Rows/TopRow"]
custom_minimum_size = Vector2(560, 0)
layout_mode = 2
mouse_filter = 2
[node name="RightColumn" type="VBoxContainer" parent="UI/HUD/Rows/TopRow"]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
[node name="ChargeTracker" parent="UI/HUD/Rows/TopRow/RightColumn" instance=ExtResource("6_tracker")]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 8
[node name="Spacer" type="Control" parent="UI/HUD/Rows"]
layout_mode = 2
size_flags_vertical = 3
mouse_filter = 2
[node name="BottomRow" type="HBoxContainer" parent="UI/HUD/Rows"]
layout_mode = 2
mouse_filter = 2
[node name="BottomLeft" type="Control" parent="UI/HUD/Rows/BottomRow"]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
[node name="BottomCenter" type="VBoxContainer" parent="UI/HUD/Rows/BottomRow"]
layout_mode = 2
mouse_filter = 2
alignment = 2
[node name="ForecastBox" parent="UI/HUD/Rows/BottomRow/BottomCenter" instance=ExtResource("26_forecast")]
unique_name_in_owner = true
layout_mode = 2
[node name="BattleLog" parent="UI/HUD/Rows/BottomRow/BottomCenter" instance=ExtResource("23_log")]
unique_name_in_owner = true
visible = false
layout_mode = 2
size_flags_horizontal = 4
[node name="Hotbar" parent="UI/HUD/Rows/BottomRow/BottomCenter" instance=ExtResource("22_hotbar")]
unique_name_in_owner = true
layout_mode = 2
[node name="BottomRight" type="VBoxContainer" parent="UI/HUD/Rows/BottomRow"]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
alignment = 2
[node name="BattleBanner" parent="UI" instance=ExtResource("11_banner")]
unique_name_in_owner = true
[node name="ReactionPrompt" parent="UI" instance=ExtResource("12_reaction")]
unique_name_in_owner = true
[node name="EquipmentWindow" parent="UI" instance=ExtResource("13_equipwin")]
unique_name_in_owner = true
[node name="BattleUI" type="Node" parent="."]
unique_name_in_owner = true
script = ExtResource("25_ui")
```

=== scenes/equipment_demo.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/equipment_demo.gd" id="2_script"]
[ext_resource type="PackedScene" path="res://ui/paper_doll.tscn" id="3_doll"]
[node name="EquipmentDemo" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Margin" type="MarginContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
[node name="Row" type="HBoxContainer" parent="Margin"]
layout_mode = 2
theme_override_constants/separation = 16
alignment = 1
[node name="PaperDoll" parent="Margin/Row" instance=ExtResource("3_doll")]
unique_name_in_owner = true
layout_mode = 2
size_flags_vertical = 0
[node name="BagPanel" type="PanelContainer" parent="Margin/Row"]
custom_minimum_size = Vector2(420, 0)
layout_mode = 2
size_flags_vertical = 0
[node name="Rows" type="VBoxContainer" parent="Margin/Row/BagPanel"]
layout_mode = 2
[node name="Title" type="Label" parent="Margin/Row/BagPanel/Rows"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Bag"
[node name="Hint" type="Label" parent="Margin/Row/BagPanel/Rows"]
layout_mode = 2
text = "Click to equip, or drag onto a slot. Right-click a slot to unequip."
autowrap_mode = 3
[node name="Bag" type="VBoxContainer" parent="Margin/Row/BagPanel/Rows"]
unique_name_in_owner = true
layout_mode = 2
[node name="Log" type="Label" parent="Margin/Row/BagPanel/Rows"]
unique_name_in_owner = true
layout_mode = 2
autowrap_mode = 3
```

=== scenes/map_preview.gd ===
```gdscript
@tool
class_name MapPreview
extends Node3D
## Editor-only live overlay for a map scene. Two colors only:
##
##   blue   unoccupied: a walkable tile with nothing on it
##   red    occupied: a player start, an enemy start, a blocking GridProp or a wall
##
## Player / enemy starts are told apart by their label (P1, E1...). A start marker that
## MapLoader would reject (on a hole, a wall, a blocking prop, or sharing a cell) is labeled
## with "!" and listed in the node's configuration warnings.
##
## Usage: add this node as a direct child of the map scene root (next to Tiles, PlayerStarts,
## EnemyStarts). Paint tiles, move markers, move / rotate GridProps: the overlay updates by itself.
## It draws only inside the editor. MapLoader ignores it (no scene file, not a GridProp), and the
## overlay meshes are internal children that are never saved into the map scene.
##
## Mirrors scripts/battle/map_loader.gd; keep the two in step if the map format changes.
const STEP := 0.5        # Stage3D.STEP: world units per height level
const WALL_LEVEL := 2    # Stage3D.WALL_LEVEL
const WALL_ITEM := 4     # map_loader.WALL_ITEM
const LIFT := 0.03       # overlay sits this far above the tile top
const HALF := 0.45       # quad half-size; the gap shows the cell grid
const C_FREE := Color(0.2, 0.55, 1.0, 0.4)
const C_OCCUPIED := Color(1.0, 0.2, 0.2, 0.55)
enum State { FREE, PLAYER, ENEMY, PROP, WALL, HOLE, BAD }
@export var show_free_tiles := true:
	set(v):
		show_free_tiles = v
		_last_hash = 0
@export var show_labels := true:
	set(v):
		show_labels = v
		_last_hash = 0
## Read-only counts, refreshed live. Not saved into the scene.
@export_custom(PROPERTY_HINT_NONE, "", PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY) var summary := ""
var _mesh_node: MeshInstance3D
var _labels: Array[Label3D] = []
var _last_hash := 0
var _accum := 0.0
var _problems := PackedStringArray()
func _ready() -> void:
	set_process(Engine.is_editor_hint())
	_last_hash = 0
func _process(delta: float) -> void:
	_accum += delta
	if _accum < 0.15:
		return
	_accum = 0.0
	_refresh()
func _get_configuration_warnings() -> PackedStringArray:
	var w := PackedStringArray()
	var p := get_parent()
	if p == null or p.get_node_or_null("Tiles") == null:
		w.append("Add MapPreview as a child of the map root (it needs the sibling nodes Tiles, PlayerStarts, EnemyStarts).")
	w.append_array(_problems)
	return w
# --- Gather ------------------------------------------------------------------
func _refresh() -> void:
	var root := get_parent()
	if root == null:
		return
	var tiles := root.get_node_or_null("Tiles") as GridMap
	if tiles == null:
		return
	# Tiles -> level per cell (-1 = wall marker handled separately).
	var levels: Dictionary = {}  # Vector2i -> int level
	var walls: Dictionary = {}   # Vector2i -> true
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := Vector2i(-(1 << 20), -(1 << 20))
	for c: Vector3i in tiles.get_used_cells():
		if c.y != 0:
			continue
		var cell := Vector2i(c.x, c.z)
		var item := tiles.get_cell_item(c)
		if item == WALL_ITEM:
			walls[cell] = true
		elif item >= 0 and item < WALL_ITEM:
			levels[cell] = item
		else:
			continue
		lo = lo.min(cell)
		hi = hi.max(cell)
	# Blocking props -> cell -> prop name.
	var prop_cells: Dictionary = {}
	for child in root.get_children():
		if child.has_method(&"prop_rules") and child.has_method(&"world_cells"):
			var rec: Dictionary = child.call(&"prop_rules")
			if not rec.get("blocks_movement", false):
				continue
			for pc: Vector2i in rec["cells"]:
				prop_cells[pc] = String(rec["name"])
	var players := _marker_cells(root.get_node_or_null("PlayerStarts"))
	var enemies := _marker_cells(root.get_node_or_null("EnemyStarts"))
	# Classify.
	var state: Dictionary = {}   # Vector2i -> State
	var labels: Dictionary = {}  # Vector2i -> String
	var problems := PackedStringArray()
	var counts := {"free": 0, "player": 0, "enemy": 0, "prop": 0, "wall": 0, "hole": 0}
	var have_bounds := lo.x <= hi.x
	if have_bounds:
		for x in range(lo.x, hi.x + 1):
			for z in range(lo.y, hi.y + 1):
				var cell := Vector2i(x, z)
				if walls.has(cell):
					state[cell] = State.WALL
					counts["wall"] += 1
				elif not levels.has(cell):
					state[cell] = State.HOLE
					counts["hole"] += 1
				elif prop_cells.has(cell):
					state[cell] = State.PROP
					counts["prop"] += 1
				else:
					state[cell] = State.FREE
					counts["free"] += 1
	var taken: Dictionary = {}
	for group: Array in [[players, State.PLAYER, "P"], [enemies, State.ENEMY, "E"]]:
		var list: Array = group[0]
		var kind: int = group[1]
		var prefix: String = group[2]
		for i in list.size():
			var m: Dictionary = list[i]
			var cell: Vector2i = m["cell"]
			var tag := "%s%d" % [prefix, i + 1]
			var why := ""
			if not levels.has(cell):
				why = "on a wall" if walls.has(cell) else "on a hole / outside the map"
			elif prop_cells.has(cell):
				why = "inside prop '%s'" % prop_cells[cell]
			elif taken.has(cell):
				why = "same cell as %s" % taken[cell]
			if why != "":
				problems.append("%s (%s) at %s: %s" % [m["name"], tag, str(cell), why])
				state[cell] = State.BAD
				labels[cell] = "%s !" % tag
			else:
				# Replace the FREE count with the start count.
				if state.get(cell, State.FREE) == State.FREE:
					counts["free"] -= 1
				state[cell] = kind
				labels[cell] = tag
				counts["player" if kind == State.PLAYER else "enemy"] += 1
			taken[cell] = tag
	var sig := [state, labels, levels, show_free_tiles, show_labels].hash()
	if sig == _last_hash:
		return
	_last_hash = sig
	summary = "unoccupied %d | occupied %d (players %d, enemies %d, props %d, walls %d)" % [
		counts["free"], counts["player"] + counts["enemy"] + counts["prop"] + counts["wall"],
		counts["player"], counts["enemy"], counts["prop"], counts["wall"]]
	if _problems != problems:
		_problems = problems
		update_configuration_warnings()
	_draw(state, labels, levels)
func _marker_cells(group: Node) -> Array:
	var out: Array = []
	if group == null:
		return out
	for child in group.get_children():
		var m := child as Marker3D
		if m != null:
			out.append({"cell": Vector2i(roundi(m.position.x), roundi(m.position.z)), "name": String(m.name)})
	return out
# --- Draw --------------------------------------------------------------------
func _draw(state: Dictionary, labels: Dictionary, levels: Dictionary) -> void:
	if _mesh_node == null:
		_mesh_node = MeshInstance3D.new()
		_mesh_node.name = "_PreviewMesh"
		_mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mesh_node.material_override = mat
		add_child(_mesh_node, false, Node.INTERNAL_MODE_FRONT)
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	for cell: Vector2i in state.keys():
		var s: int = state[cell]
		if s == State.FREE and not show_free_tiles:
			continue
		if s == State.HOLE:
			continue
		var y := _top_y(s, cell, levels) + LIFT
		var col := _color(s)
		var x := float(cell.x)
		var z := float(cell.y)
		var a := Vector3(x - HALF, y, z - HALF)
		var b := Vector3(x + HALF, y, z - HALF)
		var c := Vector3(x + HALF, y, z + HALF)
		var d := Vector3(x - HALF, y, z + HALF)
		verts.append_array([a, b, c, a, c, d])
		for _i in 6:
			colors.append(col)
	if verts.is_empty():
		_mesh_node.mesh = null
	else:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_COLOR] = colors
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_mesh_node.mesh = mesh
	for l in _labels:
		l.queue_free()
	_labels.clear()
	if not show_labels:
		return
	for cell: Vector2i in labels.keys():
		var s: int = state[cell]
		var l := Label3D.new()
		l.name = "_PreviewLabel"
		l.text = String(labels[cell])
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.fixed_size = true
		l.pixel_size = 0.0009
		l.font_size = 28
		l.outline_size = 12
		l.modulate = Color.WHITE
		l.position = Vector3(cell.x, _top_y(s, cell, levels) + 0.35, cell.y)
		add_child(l, false, Node.INTERNAL_MODE_FRONT)
		_labels.append(l)
func _top_y(s: int, cell: Vector2i, levels: Dictionary) -> float:
	if s == State.WALL:
		return WALL_LEVEL * STEP
	if levels.has(cell):
		return int(levels[cell]) * STEP
	return 0.0  # hole / off-grid marker
func _color(s: int) -> Color:
	return C_FREE if s == State.FREE else C_OCCUPIED
```

=== scenes/maps/forest/medium/grove.tscn ===
```
[gd_scene load_steps=2 format=3]
[ext_resource type="MeshLibrary" path="res://data/maps/tile_library.tres" id="1_lib"]
[node name="Grove" type="Node3D"]
[node name="Tiles" type="GridMap" parent="."]
mesh_library = ExtResource("1_lib")
cell_size = Vector3(1, 1, 1)
cell_center_x = false
cell_center_y = false
cell_center_z = false
data = {
"cells": PackedInt32Array(0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 4, 4, 0, 0, 5, 0, 0, 6, 0, 0, 7, 0, 0, 8, 0, 4, 9, 0, 4, 10, 0, 0, 11, 0, 0, 12, 0, 0, 0, 1, 0, 1, 1, 0, 2, 1, 0, 3, 1, 4, 4, 1, 4, 5, 1, 0, 6, 1, 0, 7, 1, 0, 8, 1, 0, 9, 1, 4, 10, 1, 0, 11, 1, 0, 12, 1, 0, 0, 2, 0, 1, 2, 0, 2, 2, 0, 3, 2, 0, 4, 2, 0, 5, 2, 4, 6, 2, 4, 7, 2, 0, 8, 2, 0, 9, 2, 0, 10, 2, 0, 11, 2, 0, 12, 2, 0, 0, 3, 0, 1, 3, 0, 2, 3, 4, 3, 3, 0, 4, 3, 0, 5, 3, 0, 6, 3, 0, 7, 3, 0, 8, 3, 0, 9, 3, 0, 10, 3, 4, 11, 3, 0, 12, 3, 0, 0, 4, 0, 1, 4, 0, 2, 4, 4, 3, 4, 4, 4, 4, 0, 5, 4, 0, 6, 4, 4, 7, 4, 0, 8, 4, 0, 9, 4, 4, 10, 4, 4, 11, 4, 0, 12, 4, 0, 0, 5, 0, 1, 5, 0, 2, 5, 0, 3, 5, 0, 4, 5, 0, 5, 5, 0, 6, 5, 0, 7, 5, 0, 8, 5, 0, 9, 5, 0, 10, 5, 0, 11, 5, 0, 12, 5, 0, 0, 6, 0, 1, 6, 0, 2, 6, 0, 3, 6, 4, 4, 6, 0, 5, 6, 0, 6, 6, 0, 7, 6, 0, 8, 6, 0, 9, 6, 4, 10, 6, 0, 11, 6, 0, 12, 6, 0, 0, 7, 0, 1, 7, 0, 2, 7, 0, 3, 7, 4, 4, 7, 0, 5, 7, 4, 6, 7, 4, 7, 7, 0, 8, 7, 0, 9, 7, 0, 10, 7, 0, 11, 7, 0, 12, 7, 0, 0, 8, 0, 1, 8, 0, 2, 8, 0, 3, 8, 0, 4, 8, 0, 5, 8, 4, 6, 8, 0, 7, 8, 0, 8, 8, 4, 9, 8, 4, 10, 8, 0, 11, 8, 0, 12, 8, 0, 0, 9, 0, 1, 9, 4, 2, 9, 4, 3, 9, 0, 4, 9, 0, 5, 9, 0, 6, 9, 0, 7, 9, 0, 8, 9, 0, 9, 9, 4, 10, 9, 0, 11, 9, 0, 12, 9, 0, 0, 10, 0, 1, 10, 0, 2, 10, 0, 3, 10, 4, 4, 10, 0, 5, 10, 0, 6, 10, 4, 7, 10, 0, 8, 10, 0, 9, 10, 0, 10, 10, 0, 11, 10, 4, 12, 10, 0, 0, 11, 0, 1, 11, 0, 2, 11, 0, 3, 11, 0, 4, 11, 0, 5, 11, 0, 6, 11, 0, 7, 11, 0, 8, 11, 0, 9, 11, 0, 10, 11, 0, 11, 11, 0, 12, 11, 0, 0, 12, 0, 1, 12, 0, 2, 12, 0, 3, 12, 4, 4, 12, 4, 5, 12, 0, 6, 12, 0, 7, 12, 0, 8, 12, 0, 9, 12, 4, 10, 12, 0, 11, 12, 0, 12, 12, 0)
}
[node name="PlayerStarts" type="Node3D" parent="."]
[node name="P1" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 1)
[node name="P2" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 3)
[node name="P3" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 6)
[node name="EnemyStarts" type="Node3D" parent="."]
[node name="E1" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0.0, 1)
[node name="E2" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 12, 0.0, 2)
[node name="E3" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0.0, 5)
[node name="E4" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 11, 0.0, 7)
[node name="E5" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 11, 0.0, 9)
[node name="E6" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 11, 0.0, 11)
```

=== scenes/maps/forest/medium/thicket.tscn ===
```
[gd_scene format=3]
[ext_resource type="MeshLibrary" path="res://data/maps/tile_library.tres" id="1_lib"]
[node name="Thicket" type="Node3D"]
[node name="Tiles" type="GridMap" parent="."]
mesh_library = ExtResource("1_lib")
cell_size = Vector3(1, 1, 1)
cell_center_x = false
cell_center_y = false
cell_center_z = false
data = {
"cells": PackedInt32Array(0, 0, 0, 1, 0, 0, 2, 0, 4, 3, 0, 0, 4, 0, 0, 5, 0, 0, 6, 0, 0, 7, 0, 0, 8, 0, 0, 9, 0, 4, 10, 0, 0, 11, 0, 0, 12, 0, 0, 13, 0, 0, 0, 1, 0, 1, 1, 0, 2, 1, 0, 3, 1, 4, 4, 1, 0, 5, 1, 0, 6, 1, 1, 7, 1, 1, 8, 1, 0, 9, 1, 0, 10, 1, 0, 11, 1, 0, 12, 1, 0, 13, 1, 0, 0, 2, 0, 1, 2, 0, 2, 2, 0, 3, 2, 0, 4, 2, 0, 5, 2, 4, 6, 2, 1, 7, 2, 1, 8, 2, 4, 9, 2, 0, 10, 2, 0, 11, 2, 0, 12, 2, 0, 13, 2, 0, 0, 3, 0, 1, 3, 0, 2, 3, 4, 3, 3, 4, 4, 3, 0, 5, 3, 0, 6, 3, 0, 7, 3, 0, 8, 3, 0, 9, 3, 0, 10, 3, 0, 11, 3, 4, 12, 3, 0, 13, 3, 0, 0, 4, 0, 1, 4, 0, 2, 4, 0, 3, 4, 0, 4, 4, 0, 5, 4, 0, 6, 4, 4, 7, 4, 0, 8, 4, 0, 9, 4, 4, 10, 4, 0, 11, 4, 0, 12, 4, 0, 13, 4, 0, 0, 5, 0, 1, 5, 0, 2, 5, 4, 3, 5, 0, 4, 5, 0, 5, 5, 0, 6, 5, 0, 7, 5, 0, 8, 5, 0, 9, 5, 0, 10, 5, 0, 11, 5, 1, 12, 5, 1, 13, 5, 0, 0, 6, 0, 1, 6, 0, 2, 6, 0, 3, 6, 0, 4, 6, 0, 5, 6, 4, 6, 6, 4, 7, 6, 0, 8, 6, 0, 9, 6, 0, 10, 6, 0, 11, 6, 4, 12, 6, 0, 13, 6, 0, 0, 7, 0, 1, 7, 4, 2, 7, 0, 3, 7, 0, 4, 7, 0, 5, 7, 0, 6, 7, 0, 7, 7, 4, 8, 7, 0, 9, 7, 0, 10, 7, 0, 11, 7, 0, 12, 7, 0, 13, 7, 0, 0, 8, 0, 1, 8, 0, 2, 8, 0, 3, 8, 0, 4, 8, 0, 5, 8, 4, 6, 8, 1, 7, 8, 1, 8, 8, 0, 9, 8, 0, 10, 8, 4, 11, 8, 0, 12, 8, 0, 13, 8, 0, 0, 9, 0, 1, 9, 0, 2, 9, 0, 3, 9, 4, 4, 9, 0, 5, 9, 0, 6, 9, 0, 7, 9, 0, 8, 9, 0, 9, 9, 0, 10, 9, 4, 11, 9, 0, 12, 9, 0, 13, 9, 0, 0, 10, 0, 1, 10, 0, 2, 10, 0, 3, 10, 0, 4, 10, 4, 5, 10, 4, 6, 10, 0, 7, 10, 0, 8, 10, 0, 9, 10, 0, 10, 10, 0, 11, 10, 0, 12, 10, 0, 13, 10, 0, 0, 11, 0, 1, 11, 0, 2, 11, 0, 3, 11, 0, 4, 11, 0, 5, 11, 0, 6, 11, 0, 7, 11, 0, 8, 11, 4, 9, 11, 0, 10, 11, 0, 11, 11, 0, 12, 11, 0, 13, 11, 0)
}
[node name="PlayerStarts" type="Node3D" parent="."]
[node name="P1" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1)
[node name="P2" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 3)
[node name="P3" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 6)
[node name="EnemyStarts" type="Node3D" parent="."]
[node name="E1" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 12, 0, 1)
[node name="E2" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 12, 0, 3)
[node name="E3" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 13, 0, 5)
[node name="E4" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0, 7)
[node name="E5" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 13, 0, 8)
[node name="E6" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 12, 0, 10)
```

=== scenes/maps/plains/medium/meadow.tscn ===
```
[gd_scene format=3]
[ext_resource type="MeshLibrary" path="res://data/maps/tile_library.tres" id="1_lib"]
[ext_resource type="Script" path="res://addons/TileMapLayer3D/nodes/tilemap_layer_3d.gd" id="2_yyrmf"]
[ext_resource type="Script" path="res://addons/TileMapLayer3D/core/animated_tiles/animated_tile_data.gd" id="3_hufop"]
[ext_resource type="Script" path="res://addons/TileMapLayer3D/core/tile_creation_placement/tilemap_layer_settings.gd" id="4_76ldn"]
[ext_resource type="TileSet" path="res://addons/TileMapLayer3D/data/autotile/adventure_plateau_autotile.tres" id="4_t2ifx"]
[ext_resource type="Texture2D" path="res://art/tilesets/adventure_begins/AdventureBegins_Demo.png" id="6_c4d7i"]
[ext_resource type="Script" path="res://scenes/map_preview.gd" id="8_c4d7i"]
[sub_resource type="Resource" id="Resource_yyrmf"]
script = ExtResource("4_76ldn")
tileset = ExtResource("4_t2ifx")
_settings_format_version = 1
tileset_texture = ExtResource("6_c4d7i")
picker_tile_size = Vector2i(16, 16)
selected_tile_uv = Rect2(160, 48, 16, 16)
active_terrain = 1
autotile_tileset = ExtResource("4_t2ifx")
autotile_active_terrain = 1
sculpt_brush_size = 1.0
smart_select_mode = 1
[node name="Meadow" type="Node3D"]
[node name="TileMapLayer3D2" type="Node3D" parent="." node_paths=PackedStringArray("_quad_chunks")]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.001, 0)
script = ExtResource("2_yyrmf")
settings = SubResource("Resource_yyrmf")
_tile_positions = PackedVector3Array(0, -0.5, -1, 1, -0.5, -1, 2, -0.5, -1, 4, -0.5, -1, 5, -0.5, -1, 6, -0.5, -1, 7, -0.5, -1, 8, -0.5, -1, 9, -0.5, -1, 11, -0.5, -1, 12, -0.5, -1, 13, -0.5, -1, 10, -0.5, -1, 3, -0.5, -1, 13, -0.5, 0, 12, -0.5, 0, 11, -0.5, 0, 10, -0.5, 0, 9, -0.5, 0, 8, -0.5, 0, 7, -0.5, 0, 6, -0.5, 0, 5, -0.5, 0, 4, -0.5, 0, 3, -0.5, 0, 0, -0.5, 0, 14, -0.5, -1, 14, -0.5, 0, 14, -0.5, 1, 14, -0.5, 2, 14, -0.5, 3, 14, -0.5, 4, 14, -0.5, 8, 14, -0.5, 7, 14, -0.5, 6, 14, -0.5, 5, 13, -0.5, 8, 13, -0.5, 7, 13, -0.5, 5, 13, -0.5, 4, 13, -0.5, 2, 13, -0.5, 1, 0, -0.5, 1, 4, -0.5, 1, 5, -0.5, 1, 6, -0.5, 1, 7, -0.5, 1, 8, -0.5, 1, 9, -0.5, 1, 10, -0.5, 1, 11, -0.5, 1, 12, -0.5, 1, 12, -0.5, 2, 11, -0.5, 2, 10, -0.5, 2, 9, -0.5, 2, 8, -0.5, 2, 13, -0.5, 3, 12, -0.5, 3, 11, -0.5, 3, 10, -0.5, 3, 13, -0.5, 9, 6, -0.5, 8, 5, -0.5, 8, 4, -0.5, 3, 8, -0.5, 3, 9, -0.5, 3, 9, -0.5, 4, 8, -0.5, 4, 4, -0.5, 4, 5, -0.5, 3, 12, -0.5, 4, 12, -0.5, 5, 11, -0.5, 5, 7, -0.5, 9, 12, -0.5, 7, 12, -0.5, 6, 10, -0.5, 7, 6, -0.5, 7, 6, -0.5, 6, 5, -0.5, 7, 5, -0.5, 6, 10, -0.5, 8, 11, -0.5, 8, 11, -0.5, 6, 11, -0.5, 7, 12, -0.5, 8, 12, -0.5, 9, 11, -0.5, 9, 10, -0.5, 9, 9, -0.5, 9, 8, -0.5, 9, 6, -0.5, 9, 5, -0.5, 9, 4, -0.5, 9, 3, -0.5, 9, 2, -0.5, 9, 14, -0.5, 9, 14, -0.5, 10, 13, -0.5, 10, 12, -0.5, 10, 11, -0.5, 10, 10, -0.5, 10, 3, -0.5, 10, 4, -0.5, 10, 5, -0.5, 10, 6, -0.5, 10, 7, -0.5, 10, 8, -0.5, 10, 9, -0.5, 10, 2, -0.5, 10, 1, -0.5, 10, 0, -0.5, 10, -1, -0.5, 10, -1, -0.5, 9, -1, -0.5, 8, -1, -0.5, 7, -1, -0.5, 6, -1, -0.5, 5, -1, -0.5, 4, -1, -0.5, 3, -1, -0.5, 2, -1, -0.5, 1, -1, -0.5, 0, -1, -0.5, -1, 2, -0.5, 0, 1, -0.5, 2, 1, -0.5, 0, 3, -0.5, 1, 3, -0.5, 3, 3, -0.5, 8, 3, -0.5, 7, 2, -0.5, 6, 4, -0.5, 8, 4, -0.5, 7, 2, -0.5, 7, 13, -0.5, 6, 2, -0.5, 8, 1, -0.5, 9, 1, -0.5, 7, 1, -0.5, 8, 0, -0.5, 9, 0, -0.5, 8, 0, -0.5, 7, 0, -0.5, 6, 1, -0.5, 6, 1, -0.5, 5, 0, -0.5, 2, 2, -0.5, 1, 1, -0.5, 1, 3, -0.5, 2, 4, -0.5, 2, 5, -0.5, 2, 6, -0.5, 2, 10, -0.5, 4, 7, -0.5, 8, 8, -0.5, 8, 9, -0.5, 8, 6, -0.5, 5, 4, -0.5, 6, 0, -0.5, 4, 0, -0.5, 5, 2, -0.5, 4, 2, -0.5, 5, 3, -0.5, 6, 10, -0.5, 5, 11, -0.5, 4, 0, -0.5, 3, 1, -0.5, 4, 1, -0.5, 3, 2, -0.5, 2, 2, -0.5, 3, 3, -0.5, 4, 3, -0.5, 5, 4, -0.5, 5, 5, -0.5, 5, 5, -0.5, 4, 6, -0.5, 4, 6, -0.5, 3, 7, -0.5, 2, 7, -0.5, 3, 7, -0.5, 4, 7, -0.5, 5, 8, -0.5, 5, 8, -0.5, 7, 9, -0.5, 7, 10, -0.5, 6, 9, -0.5, 6, 9, -0.5, 5, 8, -0.5, 6, 7, -0.5, 7, 7, -0.5, 6)
_tile_uv_rects = PackedFloat32Array(224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 208, 80, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 240, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 240, 64, 16, 16, 240, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 224, 80, 16, 16, 208, 80, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 64, 16, 16, 208, 48, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16, 224, 64, 16, 16)
_tile_atlas_source_ids = PackedInt32Array(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
_tile_atlas_coords = PackedInt32Array(14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 13, 5, 15, 4, 15, 4, 15, 4, 15, 4, 15, 4, 15, 4, 15, 4, 15, 4, 15, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 15, 4, 15, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 14, 5, 13, 5, 13, 4, 13, 4, 13, 4, 13, 4, 13, 4, 13, 4, 13, 4, 13, 4, 13, 4, 13, 4, 13, 3, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4, 14, 4)
_tile_flags = PackedInt32Array(32576, 32576, 32576, 32576, 32576, 32576, 32576, 32576, 32576, 32576, 32576, 32576, 32576, 32576, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32576, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512, 32512)
_flags_format_version = 2
_tile_transform_indices = PackedInt32Array(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191)
_tile_transform_data = PackedFloat32Array(0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1, 0, 0, 0, 0, 0.1)
_tile_anim_indices = PackedInt32Array(-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1)
_tile_anim_data = PackedFloat32Array()
_quad_chunks = [NodePath("SquareChunk_R0_-1_-1_C0"), NodePath("SquareChunk_R0_-1_0_C0"), NodePath("SquareChunk_R-1_-1_0_C0"), NodePath("SquareChunk_R-1_-1_-1_C0")]
metadata/_custom_type_script = "uid://4kv8f8ejgwqn"
[node name="Tiles" type="GridMap" parent="."]
mesh_library = ExtResource("1_lib")
cell_size = Vector3(1, 1, 1)
cell_center_x = false
cell_center_y = false
cell_center_z = false
data = {
"cells": PackedInt32Array(0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0, 6, 0, 0, 7, 0, 1048576, 8, 0, 0, 9, 0, 0, 10, 0, 1048576, 13, 0, 0, 14, 0, 0, 0, 1, 0, 1, 1, 0, 2, 1, 0, 3, 1, 0, 8, 1, 0, 9, 1, 0, 10, 1, 1048576, 11, 1, 0, 12, 1, 1048576, 13, 1, 0, 14, 1, 0, 0, 2, 0, 1, 2, 0, 2, 2, 0, 3, 2, 0, 4, 2, 1048576, 8, 2, 0, 9, 2, 1048576, 10, 2, 0, 11, 2, 0, 12, 2, 0, 13, 2, 0, 14, 2, 0, 0, 3, 0, 1, 3, 0, 2, 3, 0, 3, 3, 0, 4, 3, 1048576, 8, 3, 1048576, 9, 3, 1048576, 10, 3, 1048576, 11, 3, 1048576, 12, 3, 0, 13, 3, 0, 14, 3, 0, 0, 4, 0, 1, 4, 0, 2, 4, 0, 3, 4, 0, 4, 4, 0, 5, 4, 0, 7, 4, 1048576, 8, 4, 1048576, 9, 4, 1048576, 10, 4, 1048576, 11, 4, 1048576, 12, 4, 0, 13, 4, 0, 14, 4, 0, 0, 5, 0, 1, 5, 0, 2, 5, 0, 3, 5, 0, 4, 5, 0, 5, 5, 0, 6, 5, 1048576, 8, 5, 1048576, 10, 5, 1048576, 11, 5, 1048576, 12, 5, 0, 13, 5, 0, 14, 5, 0, 0, 6, 0, 1, 6, 0, 2, 6, 0, 3, 6, 0, 4, 6, 0, 8, 6, 1048576, 10, 6, 1048576, 11, 6, 1048576, 12, 6, 0, 13, 6, 0, 14, 6, 0, 0, 7, 0, 1, 7, 0, 2, 7, 0, 3, 7, 0, 4, 7, 0, 5, 7, 0, 7, 7, 1048576, 9, 7, 1048576, 11, 7, 1048576, 12, 7, 0, 13, 7, 0, 14, 7, 0, 0, 8, 0, 1, 8, 0, 4, 8, 0, 5, 8, 0, 6, 8, 0, 7, 8, 1048576, 11, 8, 0, 12, 8, 0, 13, 8, 0, 14, 8, 0, 0, 9, 0, 1, 9, 0, 4, 9, 0, 5, 9, 0, 6, 9, 0, 7, 9, 1048576, 8, 9, 1048576, 9, 9, 0, 10, 9, 0, 11, 9, 0, 12, 9, 0, 13, 9, 0, 14, 9, 0, 0, 10, 0, 1, 10, 0, 2, 10, 0, 3, 10, 0, 4, 10, 0, 5, 10, 0, 6, 10, 0, 7, 10, 0, 8, 10, 0, 9, 10, 0, 10, 10, 0, 11, 10, 0, 12, 10, 0, 13, 10, 0, 14, 10, 0, 4, 0, 0, 4, 1, 0, 5, 0, 0, 2, 9, 0, 2, 8, 0, 3, 8, 0, 3, 9, 0, 6, 6, 0, 5, 6, 0, 6, 7, 0, 7, 5, 1048576, 7, 6, 1048576, 6, 4, 0, 6, 1, 1441792, 5, 1, 655360, 5, 2, 1048576, 6, 2, 1048576, 7, 2, 1048576, 7, 3, 1048576, 6, 3, 1048576, 5, 3, 1048576, 7, 1, 1048576, 8, 8, 1048576, 9, 8, 1048576, 10, 8, 1048576, 10, 7, 1048576, 12, 0, 1048576, 11, 0, 1048576, 9, 5, 1048576, 9, 6, 1048576, 8, 7, 1048576)
}
[node name="MapPreview" type="Node3D" parent="."]
script = ExtResource("8_c4d7i")
[node name="PlayerStarts" type="Node3D" parent="."]
[node name="P1" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 0, 9)
[node name="P2" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 4)
[node name="P3" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 2, 0, 6)
[node name="EnemyStarts" type="Node3D" parent="."]
[node name="E1" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 5.9641438, 0, 7.856575)
[node name="E2" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 5.8964067, 0, 5.8386474)
[node name="E3" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0, 6)
[node name="E4" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0, 9)
[node name="E5" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 8, 0, 7)
[node name="E6" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 13, 0, 7)
```

=== scenes/maps/plains/small/crossing.tscn ===
```
[gd_scene load_steps=2 format=3]
[ext_resource type="MeshLibrary" path="res://data/maps/tile_library.tres" id="1_lib"]
[node name="Crossing" type="Node3D"]
[node name="Tiles" type="GridMap" parent="."]
mesh_library = ExtResource("1_lib")
cell_size = Vector3(1, 1, 1)
cell_center_x = false
cell_center_y = false
cell_center_z = false
data = {
"cells": PackedInt32Array(0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0, 4, 0, 0, 5, 0, 0, 6, 0, 0, 7, 0, 0, 8, 0, 0, 9, 0, 1, 10, 0, 1, 11, 0, 0, 12, 0, 0, 0, 1, 0, 1, 1, 0, 2, 1, 0, 3, 1, 0, 4, 1, 0, 5, 1, 0, 6, 1, 1, 7, 1, 4, 8, 1, 0, 9, 1, 0, 10, 1, 0, 11, 1, 0, 12, 1, 0, 0, 2, 0, 1, 2, 0, 2, 2, 0, 3, 2, 0, 4, 2, 0, 5, 2, 1, 6, 2, 1, 7, 2, 1, 8, 2, 0, 9, 2, 0, 10, 2, 0, 11, 2, 0, 12, 2, 0, 0, 3, 0, 1, 3, 0, 2, 3, 0, 3, 3, 0, 4, 3, 0, 5, 3, 1, 6, 3, 4, 7, 3, 1, 8, 3, 0, 9, 3, 0, 10, 3, 0, 11, 3, 0, 12, 3, 0, 0, 4, 0, 1, 4, 0, 2, 4, 0, 3, 4, 0, 4, 4, 0, 5, 4, 0, 6, 4, 1, 7, 4, 0, 8, 4, 0, 9, 4, 0, 10, 4, 0, 11, 4, 0, 12, 4, 0, 0, 5, 0, 1, 5, 0, 2, 5, 0, 3, 5, 0, 4, 5, 0, 5, 5, 0, 6, 5, 0, 7, 5, 0, 8, 5, 0, 9, 5, 0, 10, 5, 0, 11, 5, 0, 12, 5, 0, 0, 6, 0, 1, 6, 0, 2, 6, 0, 3, 6, 0, 4, 6, 1, 5, 6, 0, 6, 6, 0, 7, 6, 0, 8, 6, 0, 9, 6, 0, 10, 6, 0, 11, 6, 0, 12, 6, 0, 0, 7, 0, 1, 7, 0, 2, 7, 0, 3, 7, 1, 4, 7, 1, 5, 7, 4, 6, 7, 0, 7, 7, 0, 8, 7, 0, 9, 7, 0, 10, 7, 0, 11, 7, 0, 12, 7, 0, 0, 8, 0, 1, 8, 0, 2, 8, 0, 3, 8, 0, 4, 8, 0, 5, 8, 0, 6, 8, 0, 7, 8, 0, 8, 8, 1, 9, 8, 1, 10, 8, 0, 11, 8, 0, 12, 8, 0, 0, 9, 0, 1, 9, 0, 2, 9, 0, 3, 9, 0, 4, 9, 0, 5, 9, 0, 6, 9, 0, 7, 9, 0, 8, 9, 1, 9, 9, 0, 10, 9, 0, 11, 9, 0, 12, 9, 0)
}
[node name="PlayerStarts" type="Node3D" parent="."]
[node name="P1" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 1)
[node name="P2" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 3)
[node name="P3" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 6)
[node name="EnemyStarts" type="Node3D" parent="."]
[node name="E1" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0.0, 1)
[node name="E2" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0.0, 3)
[node name="E3" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 11, 0.0, 5)
[node name="E4" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 9, 0.0, 6)
[node name="E5" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 0.0, 8)
[node name="E6" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 9, 0.0, 9)
```

=== scenes/maps/ridge/large/spine.tscn ===
```
[gd_scene load_steps=2 format=3]
[ext_resource type="MeshLibrary" path="res://data/maps/tile_library.tres" id="1_lib"]
[node name="Spine" type="Node3D"]
[node name="Tiles" type="GridMap" parent="."]
mesh_library = ExtResource("1_lib")
cell_size = Vector3(1, 1, 1)
cell_center_x = false
cell_center_y = false
cell_center_z = false
data = {
"cells": PackedInt32Array(0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0, 4, 0, 1, 5, 0, 1, 6, 0, 4, 7, 0, 2, 8, 0, 2, 9, 0, 3, 10, 0, 3, 11, 0, 4, 12, 0, 3, 13, 0, 3, 14, 0, 3, 15, 0, 3, 16, 0, 3, 17, 0, 3, 0, 1, 0, 1, 1, 0, 2, 1, 0, 3, 1, 0, 4, 1, 1, 5, 1, 1, 6, 1, 4, 7, 1, 2, 8, 1, 4, 9, 1, 3, 10, 1, 3, 11, 1, 4, 12, 1, 3, 13, 1, 3, 14, 1, 3, 15, 1, 3, 16, 1, 3, 17, 1, 3, 0, 2, 0, 1, 2, 0, 2, 2, 0, 3, 2, 0, 4, 2, 1, 5, 2, 1, 6, 2, 4, 7, 2, 2, 8, 2, 2, 9, 2, 3, 10, 2, 3, 11, 2, 4, 12, 2, 3, 13, 2, 3, 14, 2, 3, 16, 2, 3, 17, 2, 3, 0, 3, 0, 1, 3, 0, 2, 3, 0, 3, 3, 0, 4, 3, 1, 5, 3, 1, 6, 3, 2, 7, 3, 2, 8, 3, 2, 9, 3, 3, 10, 3, 3, 11, 3, 4, 12, 3, 3, 13, 3, 3, 14, 3, 3, 15, 3, 3, 16, 3, 3, 17, 3, 3, 0, 4, 0, 1, 4, 0, 2, 4, 0, 3, 4, 0, 4, 4, 1, 5, 4, 1, 6, 4, 2, 7, 4, 2, 8, 4, 2, 9, 4, 3, 10, 4, 3, 11, 4, 4, 12, 4, 3, 13, 4, 3, 14, 4, 3, 15, 4, 3, 16, 4, 3, 17, 4, 3, 0, 5, 0, 1, 5, 0, 2, 5, 0, 3, 5, 0, 4, 5, 1, 5, 5, 1, 6, 5, 4, 7, 5, 2, 8, 5, 2, 9, 5, 3, 10, 5, 3, 11, 5, 4, 12, 5, 3, 13, 5, 4, 14, 5, 3, 15, 5, 3, 16, 5, 3, 17, 5, 3, 0, 6, 0, 1, 6, 0, 2, 6, 0, 3, 6, 0, 4, 6, 1, 5, 6, 1, 6, 6, 4, 7, 6, 2, 9, 6, 3, 10, 6, 3, 11, 6, 4, 12, 6, 3, 13, 6, 3, 14, 6, 3, 15, 6, 3, 16, 6, 3, 17, 6, 3, 0, 7, 0, 1, 7, 0, 2, 7, 0, 3, 7, 0, 4, 7, 1, 5, 7, 1, 6, 7, 4, 7, 7, 2, 8, 7, 2, 9, 7, 3, 10, 7, 3, 11, 7, 3, 12, 7, 3, 13, 7, 3, 14, 7, 3, 15, 7, 3, 16, 7, 3, 17, 7, 3, 0, 8, 0, 1, 8, 0, 2, 8, 0, 3, 8, 0, 4, 8, 1, 5, 8, 1, 6, 8, 4, 7, 8, 2, 8, 8, 2, 9, 8, 3, 10, 8, 3, 11, 8, 3, 12, 8, 3, 13, 8, 3, 14, 8, 3, 15, 8, 3, 16, 8, 3, 17, 8, 3, 0, 9, 0, 1, 9, 0, 2, 9, 0, 3, 9, 0, 4, 9, 1, 6, 9, 4, 7, 9, 2, 8, 9, 2, 9, 9, 3, 10, 9, 3, 11, 9, 4, 12, 9, 3, 13, 9, 3, 14, 9, 4, 15, 9, 3, 16, 9, 3, 17, 9, 3, 0, 10, 0, 1, 10, 0, 2, 10, 0, 3, 10, 0, 4, 10, 1, 5, 10, 1, 6, 10, 4, 7, 10, 2, 8, 10, 2, 9, 10, 4, 10, 10, 3, 11, 10, 4, 12, 10, 3, 14, 10, 3, 15, 10, 3, 16, 10, 3, 17, 10, 3, 0, 11, 0, 1, 11, 0, 2, 11, 0, 3, 11, 0, 4, 11, 1, 5, 11, 1, 6, 11, 4, 7, 11, 2, 8, 11, 2, 9, 11, 3, 10, 11, 3, 11, 11, 4, 12, 11, 3, 13, 11, 3, 14, 11, 3, 15, 11, 3, 16, 11, 3, 17, 11, 3)
}
[node name="PlayerStarts" type="Node3D" parent="."]
[node name="P1" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 2)
[node name="P2" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 5)
[node name="P3" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 9)
[node name="EnemyStarts" type="Node3D" parent="."]
[node name="E1" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 14, 1.5, 1)
[node name="E2" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 15, 1.5, 4)
[node name="E3" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 16, 1.5, 6)
[node name="E4" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 14, 1.5, 7)
[node name="E5" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 16, 1.5, 9)
[node name="E6" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 15, 1.5, 11)
```

=== scenes/maps/ridge/medium/switchback.tscn ===
```
[gd_scene load_steps=2 format=3]
[ext_resource type="MeshLibrary" path="res://data/maps/tile_library.tres" id="1_lib"]
[node name="Switchback" type="Node3D"]
[node name="Tiles" type="GridMap" parent="."]
mesh_library = ExtResource("1_lib")
cell_size = Vector3(1, 1, 1)
cell_center_x = false
cell_center_y = false
cell_center_z = false
data = {
"cells": PackedInt32Array(0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0, 4, 0, 4, 5, 0, 1, 6, 0, 2, 7, 0, 2, 8, 0, 4, 9, 0, 3, 10, 0, 3, 11, 0, 3, 12, 0, 3, 13, 0, 3, 14, 0, 3, 15, 0, 3, 0, 1, 0, 1, 1, 0, 2, 1, 0, 3, 1, 0, 4, 1, 4, 5, 1, 1, 6, 1, 1, 7, 1, 2, 8, 1, 4, 9, 1, 3, 10, 1, 3, 11, 1, 3, 12, 1, 3, 13, 1, 3, 14, 1, 3, 15, 1, 3, 0, 2, 0, 1, 2, 0, 2, 2, 0, 3, 2, 0, 4, 2, 1, 5, 2, 1, 6, 2, 2, 7, 2, 2, 8, 2, 4, 9, 2, 3, 10, 2, 3, 11, 2, 3, 12, 2, 3, 13, 2, 3, 14, 2, 3, 15, 2, 3, 0, 3, 0, 1, 3, 0, 2, 3, 0, 3, 3, 0, 4, 3, 1, 5, 3, 1, 6, 3, 2, 7, 3, 2, 8, 3, 4, 9, 3, 3, 10, 3, 3, 11, 3, 3, 12, 3, 3, 13, 3, 3, 14, 3, 3, 15, 3, 3, 0, 4, 0, 1, 4, 0, 2, 4, 0, 3, 4, 0, 4, 4, 4, 5, 4, 1, 6, 4, 1, 7, 4, 2, 8, 4, 4, 9, 4, 3, 10, 4, 3, 11, 4, 3, 12, 4, 3, 13, 4, 3, 14, 4, 3, 15, 4, 3, 0, 5, 0, 1, 5, 0, 2, 5, 0, 3, 5, 0, 4, 5, 4, 6, 5, 2, 7, 5, 2, 8, 5, 2, 9, 5, 3, 10, 5, 3, 11, 5, 3, 12, 5, 3, 13, 5, 3, 14, 5, 3, 15, 5, 3, 0, 6, 0, 1, 6, 0, 2, 6, 0, 3, 6, 0, 4, 6, 4, 5, 6, 1, 6, 6, 2, 7, 6, 2, 8, 6, 2, 9, 6, 3, 10, 6, 3, 11, 6, 3, 12, 6, 3, 13, 6, 3, 14, 6, 3, 15, 6, 3, 0, 7, 0, 1, 7, 0, 2, 7, 0, 3, 7, 0, 4, 7, 4, 5, 7, 1, 6, 7, 1, 7, 7, 2, 8, 7, 4, 9, 7, 3, 10, 7, 3, 11, 7, 3, 12, 7, 3, 13, 7, 3, 14, 7, 3, 15, 7, 3, 0, 8, 0, 1, 8, 0, 2, 8, 0, 3, 8, 0, 4, 8, 4, 5, 8, 1, 6, 8, 2, 7, 8, 2, 8, 8, 4, 9, 8, 3, 10, 8, 3, 11, 8, 3, 12, 8, 3, 13, 8, 3, 14, 8, 3, 15, 8, 3, 0, 9, 0, 1, 9, 0, 2, 9, 0, 3, 9, 0, 4, 9, 4, 5, 9, 1, 6, 9, 2, 7, 9, 2, 8, 9, 4, 9, 9, 3, 10, 9, 3, 11, 9, 3, 12, 9, 3, 13, 9, 3, 14, 9, 3, 15, 9, 3)
}
[node name="PlayerStarts" type="Node3D" parent="."]
[node name="P1" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 1)
[node name="P2" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 3)
[node name="P3" type="Marker3D" parent="PlayerStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.0, 6)
[node name="EnemyStarts" type="Node3D" parent="."]
[node name="E1" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 11, 1.5, 1)
[node name="E2" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 13, 1.5, 2)
[node name="E3" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 12, 1.5, 4)
[node name="E4" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 13, 1.5, 5)
[node name="E5" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 13, 1.5, 7)
[node name="E6" type="Marker3D" parent="EnemyStarts"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 14, 1.5, 8)
```

=== scripts/battle/ability.gd ===
```gdscript
extends Resource
## One data type for weapon attacks, class skills and spells.
const CombatTuning = preload("res://scripts/battle/combat_tuning.gd")
enum Roll { ATTACK, SAVE, AUTO }
enum Stat { STR, DEX, CON, INT, WIS }
## Which defense pool soaks the hit (Physical Armor vs Magic Barrier) and which impact pool it feeds.
enum DamageType { PHYSICAL, MAGICAL }
## Scaling grade of `stat` into damage. NONE = no scaling, then E (weakest) up to S (strongest). See CombatTuning.GRADE_MULTIPLIER.
enum Grade { NONE, E, D, C, B, A, S }
@export var display_name: String = ""
## Action Points spent at Base tier. Weapon attacks and spells both use this; spells add a tier
## surcharge on top (see CombatTuning.tier_surcharge).
@export var ap_cost: float = CombatTuning.AP_ATTACK_COST
## 0 = weapon / at-will. 1..3 = the spell's power level. Labels it as a spell; it no longer
## spends a slot (Action Points replaced spell slots).
@export var slot_level: int = 0
## Manhattan tiles. 1 = melee.
@export var range_tiles: int = 1
## 0 = single target. >0 = every unit within this radius of the target tile.
@export var area_radius: int = 0
## FFT-style cast velocity. 0 = instant. Otherwise the spell is committed to a TILE and
## resolves ceil(100 / charge_speed) CT ticks later (higher = faster). Caster SPD is ignored.
@export var charge_speed: int = 0
@export var roll: Roll = Roll.ATTACK
## Caster stat: attack modifier (ATTACK) and spell DC (SAVE).
@export var stat: Stat = Stat.STR
## Stat the target rolls for a SAVE. A passed save halves the damage.
@export var save_stat: Stat = Stat.DEX
## Base hit chance in percent, before the attacker's DEX. Weapon type sets it. Only ATTACK rolls use it.
@export_range(5, 95) var accuracy: int = 75
## Turns the user must wait before using this again. 0 = no cooldown. 1 = unusable for the user's
## next turn. Weapon attacks leave this at 0.
@export var cooldown_turns: int = 0
## How strongly `stat` adds flat damage: floor(stat mod * grade multiplier). Negative mods add nothing. Applies to ATTACK, SAVE and AUTO.
@export var scaling_grade: Grade = Grade.NONE
@export var damage_dice: String = ""
@export var damage_bonus: int = 0
@export var damage_type: DamageType = DamageType.PHYSICAL
## Optional tooltip sentence for what this does, e.g. "Deals {dmg} to every unit in the [Spread]."
## A "\n" starts a new bullet. [Keyword] marks a glossary entry (scripts/spells/keywords.gd). {dmg} is filled from the dice, other
## {tokens} from the tuning files. Empty = AbilityText writes a plain default from the numbers above.
@export var effect_text: String = ""
## Optional tooltip sentence for how it is aimed, e.g. "Target: a direction (1 of 8)." Shown with the charge time,
## above a divider, apart from the effect. Same [Keyword] / {token} rules as effect_text.
@export var aim_text: String = ""
## Memory slots this skill / spell takes while memorized (1..3). Weapon attacks never use memory.
@export_range(1, 3) var memory_cost: int = 1
## AP needed to use this at `tier` (1 = Base). Weapons ignore the tier.
func ap_cost_for_tier(tier: int = 1) -> float:
	return ap_cost + CombatTuning.tier_surcharge(tier)
## True when the ability is committed now and resolves later.
func is_charged() -> bool:
	return charge_speed > 0
## Ticks between commit and resolution. 0 = instant.
func charge_ticks() -> int:
	if charge_speed <= 0:
		return 0
	return ceili(100.0 / charge_speed)
```

=== scripts/battle/battle.gd ===
```gdscript
extends RefCounted
## Battle loop and state machine. No rendering; talks to the UI through signals.
const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SpellContext = preload("res://scripts/spells/spell_context.gd")
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const SpellPlan = preload("res://scripts/spells/spell_plan.gd")
const SpellResult = preload("res://scripts/spells/spell_result.gd")
const Unit = preload("res://scripts/battle/unit.gd")
enum State { WAIT_INPUT, MOVING, TARGETING, ENDED }
## A charged spell locked onto a tile. Resolves when ticks_left reaches 0.
class PendingCast extends RefCounted:
	var caster: Unit
	var ability: Ability
	var cell: Vector2i
	var ticks_left: int = 0
	var order: int = 0
	## Set when the cast is locked onto a UNIT: `cell` then follows it. null = locked to the tile.
	var target: Unit = null
	## Aim data for SpellDef casts (direction, path, pivot...). null for plain abilities.
	var plan: SpellPlan = null
const STEP_DELAY := 0.12
const AI_DELAY := 0.45
## How long an AI unit waits, lined up on its target, before it strikes.
const AI_LINEUP_PAUSE := 0.4
signal state_changed(state: int)
signal turn_started(unit: Unit)
signal turn_ended(unit: Unit)
signal resources_changed
signal unit_stepped(unit: Unit, cell: Vector2i)
## Fired on every move step. Reactions hang off this; add new triggers as new handlers.
signal unit_left_tile(mover: Unit, from_cell: Vector2i, to_cell: Vector2i)
signal reaction_prompt(reactor: Unit, mover: Unit)
signal reaction_answered(take_it: bool)
signal reaction_finished
signal opportunity_attack(reactor: Unit, mover: Unit)
signal ability_used(user: Unit, ability: Ability, cell: Vector2i)
## Charged spells: committed to a tile, resolved later, or cancelled / fizzled.
signal cast_started(cast: PendingCast)
signal cast_resolved(cast: PendingCast)
signal cast_cancelled(cast: PendingCast, reason: String)
signal damage_dealt(attacker: Unit, victim: Unit, amount: int, info: Dictionary)
## One fully resolved action (weapon, skill, spell, opportunity attack), emitted AFTER every roll
## and every HP change. `results` rows: {"unit", "amount", "info", "died", "hp_after"}.
## `tag` is "" (normal), "cast" (a charged spell resolving) or "reaction" (opportunity attack).
## This is what the on-map combat presentation plays back; rules never wait on it directly.
signal action_executed(user: Unit, ability: Ability, cell: Vector2i, results: Array, tag: String)
## Fired when `presenting` drops back to false.
signal presentation_finished
## An AI unit is in position and about to attack `target`: the view frames the pair and shows the
## target's panel. attack_lineup_ended follows if no attack actually started (so they can be dropped).
signal attack_lineup(user: Unit, target: Unit)
signal attack_lineup_ended
## Optional: Callable() -> bool, true while the UI is still showing the attack's battle log. The enemy AI waits for it
## to be dismissed (Enter / click) before ending its turn.
var log_gate := Callable()
signal unit_died(unit: Unit)
signal log_message(text: String)
signal battle_ended(player_won: bool)
var grid: Grid
var units: Array[Unit] = []
var rng: RandomNumberGenerator
var state: State = State.WAIT_INPUT
var current: Unit = null
var targeting_ability: Ability = null
var player_won := false
## Optional: set to a SceneTree to pace steps and AI with timers. Null = instant (tests).
var tree: SceneTree = null
## Optional: Callable(reactor, mover) -> bool that answers player reaction prompts synchronously (tests).
var oa_decider: Callable = Callable()
## Charged casts in commit order (oldest first).
var pending_casts: Array[PendingCast] = []
## True while a presenter (combat_director.gd) is still playing an action out. Input, enemy AI and
## turn changes wait for it. Nothing sets it in tests, so rules there stay instant.
var presenting := false:
	set(value):
		if presenting == value:
			return
		presenting = value
		if not value:
			presentation_finished.emit()
var _reaction_busy := false
var _cast_counter := 0
func _init(p_grid: Grid, p_units: Array, p_rng: RandomNumberGenerator) -> void:
	grid = p_grid
	units.assign(p_units)
	rng = p_rng
	unit_left_tile.connect(_on_unit_left_tile)
# --- Start / turn order ------------------------------------------------------
## Opening facing: toward the closest unit of the other side.
func _face_nearest_enemy(u: Unit) -> void:
	var best: Unit = null
	for o in units:
		if o.side != u.side and (best == null or Grid.distance(u.cell, o.cell) < Grid.distance(u.cell, best.cell)):
			best = o
	if best != null:
		u.face_toward(best.cell)
func start() -> void:
	for u in units:
		u.height = grid.height_at(u.cell)
		_face_nearest_enemy(u)
	_set_state(State.WAIT_INPUT)
	_next_turn()
func _goes_before(a: Unit, b: Unit) -> bool:
	if a.ct != b.ct:
		return a.ct > b.ct
	if a.spd != b.spd:
		return a.spd > b.spd
	return a.side == Unit.Side.PLAYER and b.side != Unit.Side.PLAYER
## Ticks CT (CT += SPD for every living unit) until someone has CT >= 100, then returns
## that unit. Order: higher CT, then higher SPD, then player side. Units with a pending cast
## are skipped (their CT keeps building). After every tick, pending casts count down and
## the ones that reach 0 resolve before the next turn is picked.
func pick_next() -> Unit:
	for _i in 1000:
		var best: Unit = null
		for u in units:
			if u.is_alive() and u.ct >= 100 and not is_charging(u) and (best == null or _goes_before(u, best)):
				best = u
		if best != null:
			return best
		var any_alive := false
		for u in units:
			if u.is_alive():
				u.ct += u.spd
				any_alive = true
		if not any_alive:
			return null
		_tick_casts()
		if state == State.ENDED:
			return null
	return null
func _next_turn() -> void:
	var u := pick_next()
	if u == null:
		return
	# Charged spells can resolve inside pick_next(); let their animation finish before the
	# next unit's turn is announced.
	if presenting:
		await presentation_finished
		if state == State.ENDED:
			return
	_begin_turn(u)
func _begin_turn(unit: Unit) -> void:
	current = unit
	unit.start_turn()
	_set_state(State.WAIT_INPUT)
	turn_started.emit(unit)
	resources_changed.emit()
	if unit.side == Unit.Side.ENEMY:
		_run_ai(unit)
func end_turn() -> void:
	if state == State.ENDED or state == State.MOVING or current == null or presenting:
		return
	var unit := current
	unit.ct -= 100
	_set_state(State.WAIT_INPUT)
	turn_ended.emit(unit)
	if check_end():
		return
	_next_turn()
## No enemies left = win, no players left = lose.
func check_end() -> bool:
	if state == State.ENDED:
		return true
	var players := 0
	var enemies := 0
	for u in units:
		if u.is_alive():
			if u.side == Unit.Side.PLAYER:
				players += 1
			else:
				enemies += 1
	if enemies == 0:
		_finish(true)
	elif players == 0:
		_finish(false)
	return state == State.ENDED
func _finish(won: bool) -> void:
	player_won = won
	_set_state(State.ENDED)
	battle_ended.emit(won)
func _set_state(s: State) -> void:
	state = s
	match s:
		State.WAIT_INPUT, State.MOVING, State.ENDED:
			targeting_ability = null
		State.TARGETING:
			pass
	state_changed.emit(s)
# --- Input -------------------------------------------------------------------
func handle_cell_click(cell: Vector2i, lock_on_unit: bool = false) -> void:
	if presenting:
		return
	match state:
		State.WAIT_INPUT:
			await move_unit(current, cell)
		State.TARGETING:
			use_ability(current, targeting_ability, cell, lock_on_unit)
		State.MOVING, State.ENDED:
			pass
func enter_targeting(ability: Ability) -> bool:
	if (state != State.WAIT_INPUT and state != State.TARGETING) or current == null or presenting:
		return false
	if is_charging(current) or not current.can_use(ability):
		return false
	_set_state(State.TARGETING)
	targeting_ability = ability
	return true
func cancel_targeting() -> void:
	if state == State.TARGETING:
		_set_state(State.WAIT_INPUT)
func answer_reaction(take_it: bool) -> void:
	reaction_answered.emit(take_it)
# --- Queries -----------------------------------------------------------------
func unit_at(cell: Vector2i) -> Unit:
	for u in units:
		if u.is_alive() and u.cell == cell:
			return u
	return null
func occupied(except: Unit = null) -> Dictionary:
	var out: Dictionary = {}
	for u in units:
		if u.is_alive() and u != except:
			out[u.cell] = true
	return out
var _reach_key := ""
var _reach_unit: Unit = null
var _reach_dist: Dictionary = {}
## Cached: the hover preview asks for this on every mouse-cell change. Recomputed only when the unit, its
## stats or anybody's position changed.
func reachable_cells(unit: Unit) -> Dictionary:
	var key := "%d:%d,%d,%d,%d" % [grid.get_instance_id(), unit.cell.x, unit.cell.y, unit.movement, unit.jump]
	for u in units:
		if u.is_alive() and u != unit:
			key += ";%d,%d" % [u.cell.x, u.cell.y]
	if unit == _reach_unit and key == _reach_key:
		return _reach_dist
	var info := grid.reach(unit.cell, unit.movement, unit.jump, occupied(unit))
	_reach_unit = unit
	_reach_key = key
	_reach_dist = info["dist"]
	return _reach_dist
## Single target: the hostile unit on the cell. Area: every living unit within the radius
## of the cell, friendly fire (and the caster) included.
func victims_at(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	var out: Array = []
	if ability.area_radius <= 0:
		var u := unit_at(cell)
		if u != null and u.side != user.side:
			out.append(u)
	elif grid.has_tile(cell):
		for u in units:
			if u.is_alive() and Grid.distance(u.cell, cell) <= ability.area_radius:
				out.append(u)
	return out
## Rows of {"unit", "mode"} for the targeting preview.
func preview(user: Unit, ability: Ability, cell: Vector2i) -> Array:
	var rows: Array = []
	if Grid.distance(user.cell, cell) > ability.range_tiles:
		return rows
	for v: Unit in victims_at(user, ability, cell):
		rows.append({"unit": v, "mode": Rules.get_roll_mode(user, v, ability, units)})
	return rows
func is_charging(u: Unit) -> bool:
	return pending_cast_of(u) != null
func pending_cast_of(u: Unit) -> PendingCast:
	for c in pending_casts:
		if c.caster == u:
			return c
	return null
## Cells a pending cast will hit, as locked at commit time.
func cast_cells(cast: PendingCast) -> Array[Vector2i]:
	if cast.plan != null:
		return spell_result(cast.caster, cast.ability, cast.plan).cell_list()
	var out: Array[Vector2i] = []
	for c: Vector2i in grid.heights.keys():
		if Grid.distance(c, cast.cell) <= cast.ability.area_radius:
			out.append(c)
	return out
# --- Movement ----------------------------------------------------------------
func move_unit(unit: Unit, dest: Vector2i) -> bool:
	if state != State.WAIT_INPUT or unit == null or not unit.is_alive() or is_charging(unit) or presenting:
		return false
	var info := grid.reach(unit.cell, unit.movement, unit.jump, occupied(unit))
	var dist: Dictionary = info["dist"]
	if dest == unit.cell or not dist.has(dest):
		return false
	var path := grid.path_to(info["prev"], unit.cell, dest)
	# The whole walk is paid on the click (the HUD already previewed the cost on hover), not step by step.
	unit.movement -= path.size()
	resources_changed.emit()
	_set_state(State.MOVING)
	for step: Vector2i in path:
		unit_left_tile.emit(unit, unit.cell, step)
		if _reaction_busy:
			await reaction_finished
		if state == State.ENDED or not unit.is_alive():
			break
		unit.facing = step - unit.cell
		unit.cell = step
		unit.height = grid.height_at(step)
		_sync_follow_casts(unit)
		unit_stepped.emit(unit, step)
		await _pace(STEP_DELAY)
	if state != State.ENDED:
		_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	if state != State.ENDED and not unit.is_alive() and unit == current:
		end_turn()
	return true
# --- Reactions: Opportunity Attack -------------------------------------------
func _on_unit_left_tile(mover: Unit, from_cell: Vector2i, to_cell: Vector2i) -> void:
	_reaction_busy = true
	for reactor in units:
		if not _can_opportunity_attack(reactor, mover, from_cell, to_cell):
			continue
		var take: bool = await _ask_reaction(reactor, mover)
		if not take:
			continue
		var melee := _melee_ability(reactor)
		if state == State.ENDED or not mover.is_alive() or melee == null or not reactor.can_use(melee):
			break
		reactor.spend(melee)
		opportunity_attack.emit(reactor, mover)
		log_message.emit("%s makes an opportunity attack on %s (-%s AP)" % [reactor.unit_name, mover.unit_name, ap_str(melee.ap_cost)])
		_resolve(reactor, melee, [mover], mover.cell, "reaction")
		if presenting:
			await presentation_finished
		check_end()
		if state == State.ENDED or not mover.is_alive():
			break
	_reaction_busy = false
	reaction_finished.emit()
func _can_opportunity_attack(reactor: Unit, mover: Unit, from_cell: Vector2i, to_cell: Vector2i) -> bool:
	if reactor == mover or not reactor.is_alive() or reactor.side == mover.side:
		return false
	var melee := _melee_ability(reactor)
	if melee == null or is_charging(reactor) or not reactor.can_use(melee):
		return false
	return Grid.distance(reactor.cell, from_cell) == 1 and Grid.distance(reactor.cell, to_cell) > 1
func _melee_ability(u: Unit) -> Ability:
	for a in u.abilities:
		if a.range_tiles == 1 and a.slot_level == 0 and a.damage_dice != "":
			return a
	return null
func _ask_reaction(reactor: Unit, mover: Unit) -> bool:
	if reactor.side == Unit.Side.ENEMY:
		return true
	if oa_decider.is_valid():
		return bool(oa_decider.call(reactor, mover))
	reaction_prompt.emit(reactor, mover)
	var answer: bool = await reaction_answered
	return answer
# --- Abilities ---------------------------------------------------------------
## lock_on_unit only matters for charged abilities: lock onto the unit standing on `cell` (the
## cast follows it) instead of the tile.
func use_ability(user: Unit, ability: Ability, cell: Vector2i, lock_on_unit: bool = false, plan: SpellPlan = null) -> bool:
	if state != State.WAIT_INPUT and state != State.TARGETING:
		return false
	if user == null or ability == null or is_charging(user):
		log_message.emit("Can't use that ability right now")
		return false
	if not user.can_use(ability):
		log_message.emit("Not enough AP: %s needs %s, %s has %s" % [ability.display_name, ap_str(ability.ap_cost), user.unit_name, ap_str(user.ap)])
		return false
	if ability is SpellDef:
		return _use_spell(user, ability, plan)
	if Grid.distance(user.cell, cell) > ability.range_tiles:
		log_message.emit("Out of range")
		return false
	if ability.is_charged():
		return _commit_cast(user, ability, cell, lock_on_unit)
	var victims := victims_at(user, ability, cell)
	if victims.is_empty():
		log_message.emit("No valid target there")
		return false
	user.spend(ability)
	ability_used.emit(user, ability, cell)
	log_message.emit("%s uses %s" % [user.unit_name, ability.display_name])
	_resolve(user, ability, victims, cell)
	_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	check_end()
	return true
## Charged spell: the TILE is locked now, any in-range tile is legal (even empty), and the
## AP is spent now and never refunded. Nothing is rolled until resolution.
func _commit_cast(user: Unit, ability: Ability, cell: Vector2i, lock_on_unit: bool = false, plan: SpellPlan = null) -> bool:
	if not grid.can_aim_at(cell):
		log_message.emit("No valid target there")
		return false
	var locked_unit: Unit = null
	if lock_on_unit:
		locked_unit = unit_at(cell)
		if locked_unit == null:
			log_message.emit("No unit there to lock onto")
			return false
	user.spend(ability, plan.tier if plan != null else 1)
	var cast := PendingCast.new()
	cast.caster = user
	cast.ability = ability
	cast.cell = cell
	cast.ticks_left = ability.charge_ticks()
	_cast_counter += 1
	cast.order = _cast_counter
	cast.target = locked_unit
	cast.plan = plan
	pending_casts.append(cast)
	cast_started.emit(cast)
	var on_text := "" if locked_unit == null else " on %s" % locked_unit.unit_name
	log_message.emit("%s begins casting %s%s (resolves in %d ticks)" % [user.unit_name, ability.display_name, on_text, cast.ticks_left])
	_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	return true
func _tick_casts() -> void:
	if pending_casts.is_empty():
		return
	for c in pending_casts:
		c.ticks_left -= 1
	for c in pending_casts.duplicate():
		if state == State.ENDED:
			return
		if c.ticks_left <= 0 and pending_casts.has(c):
			_resolve_cast(c)
## Victims are whoever is on the locked tile (or in its radius) NOW; rolls happen NOW.
func _resolve_cast(cast: PendingCast) -> void:
	pending_casts.erase(cast)
	var scales: Dictionary = {}
	var focus := cast.cell
	var victims: Array
	if cast.plan != null:
		var result := spell_result(cast.caster, cast.ability, cast.plan)
		victims = result.units()
		scales = result.scales()
		if not victims.is_empty():
			focus = victims[0].cell
	else:
		victims = victims_at(cast.caster, cast.ability, cast.cell)
	if victims.is_empty():
		log_message.emit("%s fizzles" % cast.ability.display_name)
		cast_cancelled.emit(cast, "fizzle")
	else:
		ability_used.emit(cast.caster, cast.ability, cast.cell)
		log_message.emit("%s's %s resolves" % [cast.caster.unit_name, cast.ability.display_name])
		cast_resolved.emit(cast)
		_resolve(cast.caster, cast.ability, victims, focus, "cast", scales)
	resources_changed.emit()
	check_end()
## Casts locked onto a unit follow it: their cell is always where the unit stands.
func _sync_follow_casts(mover: Unit) -> void:
	for c in pending_casts:
		if c.target == mover:
			c.cell = mover.cell
			if c.plan != null:
				c.plan.cell = mover.cell
## A cast locked onto a unit that dies has nothing to hit: cancelled, AP not refunded.
func _cancel_casts_targeting(target: Unit) -> void:
	for c in pending_casts.duplicate():
		if c.target == target:
			pending_casts.erase(c)
			log_message.emit("%s's %s loses its target and is cancelled" % [c.caster.unit_name, c.ability.display_name])
			cast_cancelled.emit(c, "target died")
func _cancel_casts_of(caster: Unit) -> void:
	for c in pending_casts.duplicate():
		if c.caster == caster:
			pending_casts.erase(c)
			log_message.emit("%s's %s is cancelled" % [caster.unit_name, c.ability.display_name])
			cast_cancelled.emit(c, "caster died")
## `scales` (unit -> multiplier) lets one roll deal different fractions to different victims
## (echoes, bounces, shockwaves). Missing unit = 1.0.
func _resolve(user: Unit, ability: Ability, victims: Array, cell: Vector2i, tag: String = "", scales: Dictionary = {}) -> void:
	user.face_toward(cell)
	var results: Array = []
	# Non-attack abilities roll damage once for everyone.
	var shared := 0
	if ability.roll != Ability.Roll.ATTACK:
		shared = Rules.roll_damage(rng, ability, false, user)
	for v: Unit in victims:
		if not v.is_alive():
			continue
		var info: Dictionary = {}
		var amount := 0
		var scale := float(scales.get(v, 1.0))
		match ability.roll:
			Ability.Roll.ATTACK:
				var mode := Rules.get_roll_mode(user, v, ability, units)
				info = Rules.attack_roll(rng, user, v, ability, mode)
				info["mode"] = mode
				amount = roundi(int(info["damage"]) * scale)
			Ability.Roll.SAVE:
				info = Rules.save_throw(rng, user, v, ability)
				amount = Rules.save_damage(roundi(shared * scale), info["success"])
			Ability.Roll.AUTO:
				amount = roundi(shared * scale)
		var rider_vs: Variant = ability.get("vs_status")
		if rider_vs != null and rider_vs != &"" and v.has_status(rider_vs):
			amount = roundi(amount * float(ability.get("vs_status_mult")))
		results.append(_apply_damage(user, v, amount, info, ability.damage_type))
		_apply_skill_status(ability, v, info)
	if not results.is_empty():
		action_executed.emit(user, ability, cell, results, tag)
## SkillDef.apply_status: put the status on a victim that survived and was not missed / did not save.
func _apply_skill_status(ability: Ability, victim: Unit, info: Dictionary) -> void:
	var id: Variant = ability.get("apply_status")
	if id == null or id == &"" or not victim.is_alive():
		return
	if info.has("hit") and not info["hit"]:
		return
	if info.get("success", false):
		return
	victim.statuses[id] = maxi(int(victim.statuses.get(id, 0)), int(ability.get("apply_status_turns")))
	log_message.emit("%s is %s" % [victim.unit_name, String(id).capitalize()])
func _apply_damage(attacker: Unit, victim: Unit, amount: int, info: Dictionary, damage_type: int = Ability.DamageType.PHYSICAL) -> Dictionary:
	var report := victim.take_damage(amount, damage_type, attacker)
	damage_dealt.emit(attacker, victim, amount, info)
	# Two short lines instead of one long one: what was rolled, then what it did.
	var who := victim.unit_name
	var dmg_text := "no damage" if amount <= 0 else "%d damage" % amount
	if info.has("hit"):
		var roll := "Roll %d vs %d%% to hit" % [info["roll"], info["chance"]]
		if int(info.get("mode", Rules.Mode.NORMAL)) != Rules.Mode.NORMAL:
			roll += " (%s)" % Rules.mode_name(int(info.get("mode", Rules.Mode.NORMAL)))
		log_message.emit(roll)
		if not info["hit"]:
			log_message.emit("Miss! %s takes no damage" % who)
		else:
			log_message.emit("%s %s takes %s" % ["Critical hit!" if info["crit"] else "Hit!", who, dmg_text])
	elif info.has("success"):
		log_message.emit("%s saves: Roll %d %+d = %d vs DC %d" % [who, info["d20"], int(info["total"]) - int(info["d20"]), info["total"], info["dc"]])
		log_message.emit("Save %s - %s takes %s" % ["passed" if info["success"] else "failed", who, dmg_text])
	else:
		log_message.emit("%s takes %s" % [who, dmg_text])
	if not victim.is_alive():
		_cancel_casts_of(victim)
		_cancel_casts_targeting(victim)
		unit_died.emit(victim)
		log_message.emit("%s falls" % victim.unit_name)
	return {"unit": victim, "amount": amount, "info": info, "died": not victim.is_alive(), "hp_after": victim.hp, "report": report}
# --- Spells (SpellDef) -------------------------------------------------------
## `tier` is the player's per-cast choice (1 = Base). It is paid for in AP, not learned.
func spell_context(user: Unit, spell: SpellDef, tier: int = 1) -> SpellContext:
	return SpellContext.new(grid, units, user, spell, tier)
## What a spell would do right now with this plan. Pure: nothing is rolled or changed.
func spell_result(user: Unit, spell: SpellDef, plan: SpellPlan) -> SpellResult:
	return spell.behavior().resolve(spell_context(user, spell, plan.tier if plan != null else 1), plan)
## Spells are aimed with a SpellPlan (see spell_targeting.gd). Instant spells resolve now, charged
## ones commit the plan and resolve it later against whoever is there then.
func _use_spell(user: Unit, spell: SpellDef, plan: SpellPlan) -> bool:
	if plan == null:
		log_message.emit("Aim the spell first")
		return false
	var ctx := spell_context(user, spell, plan.tier)
	plan.tier = ctx.tier  # clamped to the spell's max tier
	var cost := spell.ap_cost_for_tier(plan.tier)
	if not user.can_afford(cost):
		log_message.emit("Not enough AP for %s at Tier %d: needs %s, %s has %s" % [spell.display_name, plan.tier, ap_str(cost), user.unit_name, ap_str(user.ap)])
		return false
	var err: String = spell.behavior().validate_plan(ctx, plan)
	if err != "":
		log_message.emit(err)
		return false
	if spell.is_charged():
		return _commit_cast(user, spell, plan.cell, plan.lock_unit, plan)
	var result := spell_result(user, spell, plan)
	if result.hits.is_empty():
		log_message.emit("No valid target there")
		return false
	user.spend(spell, plan.tier)
	var focus: Vector2i = result.hits[0]["unit"].cell
	ability_used.emit(user, spell, focus)
	log_message.emit("%s uses %s (Tier %d, -%s AP)" % [user.unit_name, spell.display_name, plan.tier, ap_str(cost)])
	_resolve(user, spell, result.units(), focus, "", result.scales())
	_set_state(State.WAIT_INPUT)
	resources_changed.emit()
	check_end()
	return true
# --- Enemy AI ----------------------------------------------------------------
## Move into range of the nearest player, use the first usable damaging Ability, End Turn.
func _run_ai(unit: Unit) -> void:
	await _pace(AI_DELAY)
	if state == State.ENDED or current != unit:
		return
	var target := _nearest_hostile(unit)
	if target == null:
		end_turn()
		return
	var ability := _first_damaging(unit)
	var want_range := 1
	if ability != null:
		want_range = ability.range_tiles
	var dist := reachable_cells(unit)
	var best_cell := unit.cell
	var best_score := _ai_score(unit.cell, target.cell, want_range, 0)
	for c: Vector2i in dist.keys():
		var steps: int = dist[c]
		var score := _ai_score(c, target.cell, want_range, steps)
		if score < best_score:
			best_score = score
			best_cell = c
	if best_cell != unit.cell:
		await move_unit(unit, best_cell)
	if state == State.ENDED or current != unit or not unit.is_alive():
		return
	if ability != null and unit.can_use(ability) and Grid.distance(unit.cell, target.cell) <= ability.range_tiles:
		attack_lineup.emit(unit, target)
		await _pace(AI_LINEUP_PAUSE)   # the camera glides over before the strike
		if state == State.ENDED or current != unit:
			attack_lineup_ended.emit()
			return
		use_ability(unit, ability, target.cell)
		if not presenting:
			attack_lineup_ended.emit()
	if presenting:
		await presentation_finished
	while log_gate.is_valid() and log_gate.call() and tree != null and state != State.ENDED:
		await tree.process_frame
	await _pace(AI_DELAY * 0.5)
	if state != State.ENDED and current == unit:
		end_turn()
## Cells already in range score by travel cost only; others by how far out of range they are.
func _ai_score(cell: Vector2i, target_cell: Vector2i, want_range: int, steps: int) -> int:
	return maxi(0, Grid.distance(cell, target_cell) - want_range) * 100 + steps
func _nearest_hostile(unit: Unit) -> Unit:
	var best: Unit = null
	var best_d := 1 << 30
	for u in units:
		if u.is_alive() and u.side != unit.side:
			var d := Grid.distance(u.cell, unit.cell)
			if d < best_d:
				best_d = d
				best = u
	return best
func _first_damaging(unit: Unit) -> Ability:
	for a in unit.abilities:
		if a.damage_dice != "" and not (a is SpellDef) and unit.can_use(a):
			return a
	return null
## 1.5 -> "1.5", 3.0 -> "3" (AP are always multiples of 0.5).
static func ap_str(v: float) -> String:
	return String.num(v, 1).trim_suffix(".0")
func _pace(seconds: float) -> void:
	if tree != null:
		await tree.create_timer(seconds).timeout
```

=== scripts/battle/battle_view.gd ===
```gdscript
extends Node3D
## Input and HUD wiring. Drawing lives in stage_3d.gd; all rules live in battle.gd / rules.gd.
## Every HUD widget is a scene under res://ui/; this script owns the Battle connection and feeds
## the widgets through typed methods. The widgets never see Battle.
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const CombatDirector = preload("res://scripts/battle/combat_director.gd")
const BiomeData = preload("res://scripts/battle/biome_data.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const ElectricSpells = preload("res://scripts/spells/aeromancy/electric_spells.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const SpellGeo = preload("res://scripts/spells/spell_geometry.gd")
const SpellTargeting = preload("res://scripts/spells/spell_targeting.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")
# HUD scripts are preloaded (not referenced by class_name) so the scene runs without the
# editor's global-class cache, like the rest of this project.
const TurnForecast = preload("res://ui/turn_forecast.gd")
const AttackForecast = preload("res://ui/attack_forecast.gd")
const TurnOrderBarScript = preload("res://ui/turn_order_bar.gd")
const BattleUIScript = preload("res://ui/hud/battle_ui.gd")
## Camera framing while aiming: seconds to glide, and how far to push in on a close pair.
const AIM_CAMERA_TIME := 0.3
const AIM_ZOOM := 0.8
## Seconds to glide to the current unit at the start of its turn and after it moves.
const CENTER_CAMERA_TIME := 0.45
const UnitView = preload("res://ui/hud/unit_view.gd")
const ChargeTrackerScript = preload("res://ui/charge_tracker.gd")
const ReactionPromptScript = preload("res://ui/reaction_prompt.gd")
const BattleBannerScript = preload("res://ui/battle_banner.gd")
const EquipmentWindowScript = preload("res://ui/equipment_window.gd")
var biome_name := ""
## Run mode only (RunState.active): which Unit stands for which RunState party member, and whether this is the boss fight.
var _run_members := {}
var _run_is_boss := false
## Seconds the VICTORY / DEFEAT banner stays up before the run moves on.
const RESULT_HOLD := 2.0
## The party's shared stash. Gear taken off a unit lands here; the equipment window (key I) draws from it.
const STARTING_BAG: Array[String] = [
	"res://data/items/shortsword.tres",
	"res://data/items/greataxe.tres",
	"res://data/items/tower_shield.tres",
	"res://data/items/spellbook.tres",
	"res://data/items/iron_greaves.tres",
	"res://data/items/leather_brace.tres",
	"res://data/items/copper_ring.tres",
	"res://data/items/silver_ring.tres",
	"res://data/items/jade_ring.tres",
	"res://data/items/sun_amulet.tres",
]
## Map legend (produced by map_loader.gd): '.' = no tile, '0'-'3' = height, '#' = wall,
## 'P' / 'E' = player / enemy start. Start tile heights come from MapResult.start_heights.
const PLAYER_UNITS: Array[String] = [
	"res://data/units/fighter.tres",
	"res://data/units/mage.tres",
	"res://data/units/ranger.tres",
]
const HL_REACH := Color(0.2, 0.5, 1.0, 0.35)    # blue: where the current unit can walk
const HL_RANGE := Color(1.0, 0.3, 0.2, 0.25)    # red: ability range
const HL_AREA := Color(1.0, 0.75, 0.1, 0.5)    # orange: area under the cursor
const HL_CURRENT := Color(1.0, 1.0, 0.3, 0.5)  # yellow: the unit whose turn it is
const HL_PENDING := Color(0.7, 0.3, 1.0, 0.4)  # purple: tiles a charging spell is locked onto
const HL_CHARGER := Color(0.9, 0.55, 1.0, 0.55)  # light purple: a unit that is mid-cast
const HL_SPELL_ECHO := Color(0.3, 0.9, 1.0, 0.45)  # cyan: reduced-damage tiles (bounce, shockwave, side arcs)
const HL_SPELL_PATH := Color(1.0, 0.95, 0.4, 0.5)  # yellow: a drawn path or bolt line
## How many upcoming turns the turn order bar asks the forecast for.
const FORECAST_TURNS := 8
## Swap this to play another biome (plains, forest, ridge, or your own .tres).
@export_file("*.tres") var biome_path: String = "res://data/biomes/plains.tres"
## Size folder to pick a map from: res://scenes/maps/<biome>/<size>/.
@export_enum("small", "medium", "large") var map_size: String = "medium"
## 0 = random map every run. Any other value replays the same map.
@export var map_seed: int = 0
## Testing: play exactly this map scene instead of a random one from the biome / size folder.
## Leave empty for the normal random pick.
@export_file("*.tscn") var force_map_path: String = ""
## Sample content: gives every player unit with spellcasting (the Mage) the four Aeromancy / Electric
## spells so the spell system can be tried in the live battle. Turn off to play the original kit.
## Spells cost Action Points; the tier is picked per cast (click the aimed spell again, or keys 1 / 2 / 3 while aiming).
@export var grant_sample_spells := true
## Sample content: every player unit learns the catalog skills (scripts/skills/skill_catalog.gd) it meets the attribute and
## discipline requirements for, until its skill slots are full. Turn off to start with none.
@export var grant_class_skills := true
@onready var stage: Stage3D = $Stage
@onready var ui: CanvasLayer = $UI
@onready var turn_bar: TurnOrderBarScript = %TurnOrderBar
@onready var hud: BattleUIScript = %BattleUI
@onready var charge_tracker: ChargeTrackerScript = %ChargeTracker
@onready var reaction_prompt: ReactionPromptScript = %ReactionPrompt
@onready var banner: BattleBannerScript = %BattleBanner
@onready var equipment_window: EquipmentWindowScript = %EquipmentWindow
var battle: Battle
## Plays every resolved action out on the map (camera push-in, lunge, projectile, hit feel).
## Tune it live: director.speed, .enabled, .shake_enabled, .hit_stop_enabled, .camera_focus_enabled.
var director: CombatDirector
var grid: Grid
var rng := RandomNumberGenerator.new()
var hover_cell := Vector2i(-99, -99)
var _highlights_queued := false
var _refresh_queued := false
## What a charged spell locks onto when you click: false = the tile, true = the unit on it.
var lock_on_unit := false
## Aiming session for spells that need more than one click (pivot, path, fork, direction).
var spell_session: SpellTargeting = null
## Tier (1-3) the player has chosen for the spell being aimed. Resets to 1 for every new aim.
var aim_tier := 1
var _aim_spell: Ability = null
## Shared by every player unit. Filled from STARTING_BAG. A grid, Diablo 2 style: equipping takes an item out, unequipping
## puts it back. The equipment window edits it.
var party_bag: Inventory = Inventory.new()
func _ready() -> void:
	if RunState.active:
		rng = RunState.rng  # one rng per run, seeded by RunState.seed
	elif map_seed != 0:
		rng.seed = map_seed
	else:
		rng.randomize()
	var run_enc := {}
	var player_count := PLAYER_UNITS.size()
	if RunState.active:
		run_enc = EncounterBuilder.build(RunState.map.nodes[RunState.current_node], rng)
		biome_path = run_enc["biome_path"]
		map_size = run_enc["map_size"]
		force_map_path = run_enc["force_map_path"]
		_run_is_boss = run_enc["is_boss"]
		player_count = RunState.party.size()
	var biome: BiomeData = load(biome_path)
	if RunState.active:
		biome = EncounterBuilder.scaled_biome(biome, run_enc["enemy_scale"])
	var biome_folder := biome_path.get_file().get_basename()
	biome_name = biome_folder.capitalize()
	var generated: MapLoader.MapResult
	if force_map_path.is_empty():
		generated = MapLoader.load_map(biome_folder, map_size, biome, rng, player_count)
	else:
		generated = MapLoader.build(force_map_path, biome, rng, player_count)
		generated.size_name = map_size
	if not generated.valid:
		return  # map_loader already reported why via push_error
	banner.set_map_info(biome_name, map_size.capitalize(), generated.scene_path.get_file().get_basename().capitalize(),
		generated.enemy_cells.size(), _population_category(generated))
	var starts := _build_grid(generated)
	stage.build_map(grid, Vector2i(generated.width, generated.height))
	stage.build_props(generated.props)
	stage.build_tile_layers(generated.scene_path)
	var units: Array[Unit] = []
	for i in starts["P"].size():
		units.append(_make_player_unit(i, starts["P"][i]))
	for i in starts["E"].size():
		var ed: UnitData = generated.enemy_units[i]
		var enemy := Unit.new(ed, Unit.Side.ENEMY, starts["E"][i])
		if RunState.active:
			EncounterBuilder.scale_enemy(enemy, run_enc["enemy_scale"])
		units.append(enemy)
	if grant_sample_spells:
		for u in units:
			if u.side == Unit.Side.PLAYER and _is_caster(u):
				for spell in ElectricSpells.all():
					u.learn(spell)
	if grant_class_skills:
		for u in units:
			if u.side == Unit.Side.PLAYER:
				for skill in SkillCatalog.all():
					u.learn(skill)  # silently skipped when requirements or slots say no
	battle = Battle.new(grid, units, rng)
	battle.tree = get_tree()
	for u in units:
		u.height = grid.height_at(u.cell)
		stage.add_unit(u)
	_face_opponents(units)
	director = CombatDirector.new()
	director.name = "CombatDirector"
	add_child(director)
	director.setup(stage, battle)
	director.finished.connect(_queue_refresh)
	director.unit_hit.connect(func(u: Unit) -> void: hud.unit_stats_changed.emit(u))
	director.finished.connect(hud.unlock_victim)
	battle.action_executed.connect(_on_action_for_hud)
	battle.attack_lineup.connect(_on_attack_lineup)
	battle.attack_lineup_ended.connect(_on_attack_lineup_ended)
	battle.log_gate = hud.is_log_busy
	# HUD: intent out (hud signals -> Battle), facts in (Battle signals -> hud signals).
	hud.setup(stage.camera, _hud_anchor, Stage3D.PIXEL_SIZE * float(UnitSprites.FRAME) * 0.5, stage.map_center)
	hud.action_chosen.connect(_on_action_chosen)
	hud.target_confirmed.connect(_on_target_confirmed)
	hud.end_turn_requested.connect(_on_end_pressed)
	hud.zoom_requested.connect(func(zoom_in: bool) -> void: stage.zoom(Stage3D.ZOOM_FACTOR if zoom_in else 1.0 / Stage3D.ZOOM_FACTOR))
	hud.inventory_requested.connect(func() -> void: _open_equipment(battle.current))
	hud.aim_back_requested.connect(_aim_back)
	hud.aim_tier_up_requested.connect(_on_aim_tier_up)
	hud.lock_mode_changed.connect(_set_lock_mode)
	hud.confirm_cancelled.connect(_on_confirm_cancelled)
	reaction_prompt.answered.connect(_on_reaction_answered)
	if RunState.active:
		party_bag = RunState.bag  # the run's shared stash
	else:
		for path in STARTING_BAG:
			if party_bag.add(load(path)) == null:
				push_warning("Starting bag is full, dropped %s" % path)
	equipment_window.equipment_changed.connect(_on_equipment_changed)
	equipment_window.unit_requested.connect(_open_equipment)
	var party: Array[Unit] = []
	for u in units:
		if u.side == Unit.Side.PLAYER:
			party.append(u)
	equipment_window.set_party(party)
	equipment_window.closed.connect(_queue_refresh)
	equipment_window.closed.connect(hud.inventory_closed.emit)
	# Signal -> widget map (every HUD refresh goes through _queue_refresh):
	#   turn_started / turn_ended / state_changed / resources_changed -> active panel, command menu, turn bar
	#   cast_started / cast_resolved / cast_cancelled                  -> charge tracker, turn bar
	#   damage_dealt / unit_died                                       -> active panel HP, turn bar, inspect
	#   log_message -> combat log; reaction_prompt -> reaction modal; battle_ended -> banner
	battle.state_changed.connect(_on_battle_state_changed)
	battle.turn_started.connect(func(u: Unit) -> void:
		_center_on(u)
		_queue_refresh())
	battle.turn_ended.connect(func(_u: Unit) -> void: _queue_refresh())
	battle.resources_changed.connect(_queue_refresh)
	battle.unit_stepped.connect(_on_unit_stepped)
	battle.damage_dealt.connect(_on_damage_dealt)
	battle.unit_died.connect(_on_unit_died)
	battle.log_message.connect(hud.log_line_pushed.emit)
	battle.reaction_prompt.connect(_on_reaction_prompt)
	battle.battle_ended.connect(_on_battle_ended)
	battle.battle_ended.connect(func(_won: bool) -> void: hud.battle_finished.emit())
	battle.cast_started.connect(func(_c: Battle.PendingCast) -> void: _queue_refresh())
	battle.cast_resolved.connect(func(_c: Battle.PendingCast) -> void: _queue_refresh())
	battle.cast_cancelled.connect(func(_c: Battle.PendingCast, _r: String) -> void: _queue_refresh())
	battle.start()
# --- Run ---------------------------------------------------------------------
## Player unit `i`: the standalone roster, or (in a run) the party member's current HP and worn gear.
func _make_player_unit(i: int, cell: Vector2i) -> Unit:
	if not RunState.active:
		return Unit.new(load(PLAYER_UNITS[i % PLAYER_UNITS.size()]), Unit.Side.PLAYER, cell)
	var member = RunState.party[i]
	var u := Unit.new(member.unit_data, Unit.Side.PLAYER, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	for slot in Equipment.ALL_SLOTS:
		var worn: Item = member.equipment.get_item(slot)
		if worn != null:
			u.equipment.try_equip(worn, slot)
	u.hp = clampi(member.current_hp, 1, u.max_hp)
	_run_members[u] = member
	return u
## Writes HP and worn gear back into RunState.party, then moves the run on after the banner.
func _leave_battle(player_won: bool) -> void:
	for u: Unit in _run_members:
		var member = _run_members[u]
		member.current_hp = maxi(u.hp, RunTuning.REVIVE_HP if player_won else 0)
		var worn := Equipment.new()
		for slot in Equipment.ALL_SLOTS:
			var item: Item = u.equipment.get_item(slot)
			if item != null:
				worn.try_equip(item, slot)
		member.equipment = worn
	await get_tree().create_timer(RESULT_HOLD).timeout
	if not player_won:
		RunFlow.go("defeat")
	elif _run_is_boss:
		RunFlow.go("victory")
	else:
		RunFlow.go("reward")
# --- Map ---------------------------------------------------------------------
## Builds `grid` straight from the loaded rows and returns the P / E start cells.
## Every non-'.' character is a tile; '#' is a wall at Stage3D.WALL_LEVEL; P / E tiles take
## their painted height from MapResult.start_heights.
func _build_grid(generated: MapLoader.MapResult) -> Dictionary:
	grid = Grid.new()
	var starts := {"P": [] as Array[Vector2i], "E": [] as Array[Vector2i]}
	for y in generated.rows.size():
		var row: String = generated.rows[y]
		for x in row.length():
			var ch: String = row[x]
			var cell := Vector2i(x, y)
			if ch == ".":
				continue
			elif ch == "#":
				grid.set_tile(cell, Stage3D.WALL_LEVEL, true)
			elif ch == "P" or ch == "E":
				grid.set_tile(cell, int(generated.start_heights.get(cell, 0)))
				starts[ch].append(cell)
			else:
				grid.set_tile(cell, int(ch))
	for rec: Dictionary in generated.grid_props:
		grid.add_prop(int(rec["id"]), rec["cells"], bool(rec["blocks_movement"]),
			bool(rec["blocks_projectiles"]), bool(rec["targetable"]))
	return starts
## Screen position -> tile, through the stage's camera. NO_CELL when the ray hits nothing.
func _mouse_cell() -> Vector2i:
	var pos := get_viewport().get_mouse_position()
	return Stage3D.pick_cell(stage.camera.project_ray_origin(pos), stage.camera.project_ray_normal(pos), grid)
# --- Units -------------------------------------------------------------------
## At the start of a battle everyone looks at the nearest unit on the other side, so units that face
## away from the camera show their backs. (After walking or fighting they turn to the camera.)
func _face_opponents(units: Array[Unit]) -> void:
	for u in units:
		var nearest: Unit = null
		var best := INF
		for other in units:
			if other.side == u.side:
				continue
			var d := Vector2(other.cell - u.cell).length()
			if d < best:
				best = d
				nearest = other
		if nearest != null:
			stage.face_toward(u, stage.unit_rest(nearest))
func _on_unit_stepped(u: Unit, _cell: Vector2i) -> void:
	stage.move_unit(u)
	_update_highlights()
## HP labels, hit reactions and the death fade are timed by the director (it receives the same
## fight through Battle.action_executed), so nothing is drawn here: only the HUD refresh.
## Every attack shows its victim's panel while it plays. Attacks the player confirmed already lock the
## panel through the target panel; this covers the rest (enemy turns, opportunity attacks, casts landing).
func _on_action_for_hud(user: Unit, _ability: Ability, _cell: Vector2i, results: Array, _tag: String) -> void:
	if hud.state == BattleUIScript.State.EXECUTING or hud.is_hover_locked():
		return
	for r: Dictionary in results:
		var victim: Unit = r["unit"]
		if victim != null and victim != user and stage.has_unit(victim):
			hud.lock_victim(victim)
			return
## An AI unit is in position: frame it with its target and show the target's panel right away, so the
## pair is already in view when the strike starts (the director keeps the same framing from there).
func _on_attack_lineup(user: Unit, target: Unit) -> void:
	if _busy() or not stage.has_unit(user) or not stage.has_unit(target):
		return
	_frame_pair(user, target)
	hud.lock_victim(target)
func _on_attack_lineup_ended() -> void:
	stage.camera_release(AIM_CAMERA_TIME)
	hud.unlock_victim()
## The camera rests on the current unit, so its panel (beside the unit) always has room on screen.
## During an attack animation only the resting point changes; the director releases to it afterwards.
func _center_on(u: Unit) -> void:
	if u == null or stage == null or not stage.has_unit(u):
		return
	stage.set_camera_home(stage.holder_of(u).global_position, not _busy(), CENTER_CAMERA_TIME)
## While aiming, frame the current unit and the unit under the cursor (or the picked target) together.
func _frame_aim(target: Unit) -> void:
	var cur := battle.current
	if cur == null or _busy() or not stage.has_unit(cur):
		return
	if target == null or target == cur or not stage.has_unit(target):
		stage.camera_release(AIM_CAMERA_TIME)
		return
	_frame_pair(cur, target)
## Glide the camera to the midpoint of two units (pushes in when they are close).
func _frame_pair(a: Unit, b: Unit) -> void:
	var mid: Vector3 = stage.holder_of(a).global_position.lerp(stage.holder_of(b).global_position, 0.5)
	var gap := Vector2(a.cell - b.cell).length()
	var zoom := lerpf(AIM_ZOOM, 1.0, clampf((gap - 2.0) / 5.0, 0.0, 1.0))
	stage.camera_focus(mid, zoom, AIM_CAMERA_TIME)
func _on_damage_dealt(_a: Unit, _victim: Unit, _amount: int, _info: Dictionary) -> void:
	_queue_refresh()
func _on_unit_died(_u: Unit) -> void:
	_queue_refresh()
# --- HUD ---------------------------------------------------------------------
func _population_category(g: MapLoader.MapResult) -> String:
	var n := g.enemy_cells.size()
	if n <= 3:
		return "Sparse"
	if n == 4:
		return "Moderate"
	return "Crowded"
func _unit_at(cell: Vector2i) -> Unit:
	for u in battle.units:
		if u.is_alive() and u.cell == cell:
			return u
	return null
## True while an attack is playing out on the map.
func _busy() -> bool:
	return director != null and director.busy
func _player_turn() -> bool:
	return battle.current != null and battle.current.side == Unit.Side.PLAYER and battle.state != Battle.State.ENDED and not _busy()
## Battle emits state_changed(TARGETING) BEFORE it assigns targeting_ability, and does not
## emit again when the player switches straight from one ability to another. Reading the
## state inside the signal would mark the wrong command entry, so the HUD refreshes once,
## at the end of the frame, like the highlights do.
func _queue_refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	_refresh_hud.call_deferred()
func _refresh_hud() -> void:
	_refresh_queued = false
	if battle == null:
		return
	if _busy():
		# The HUD keeps showing the pre-action numbers until the hit lands; director.finished
		# queues the real refresh. Only the controls are locked.
		_update_highlights()
		return
	var cur := battle.current
	var moving := battle.state == Battle.State.MOVING
	var can_act := cur != null and _player_turn() and not battle.is_charging(cur) and not moving
	var cast_rows := _cast_rows()
	hud.set_context(cur, can_act, _player_turn() and not moving)
	for u in battle.units:
		hud.unit_stats_changed.emit(u)
	turn_bar.update_order(TurnForecast.predict_timeline(battle.units, cast_rows, cur, FORECAST_TURNS))
	charge_tracker.update_casts(cast_rows)
	_update_highlights()
	_update_move_preview()
## One row per pending cast, oldest first: {"caster": Unit, "spell": String, "ticks": int}.
func _cast_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for cast: Battle.PendingCast in battle.pending_casts:
		var spell: String = cast.ability.display_name
		if cast.target != null:
			spell += " on %s" % cast.target.unit_name
		rows.append({"caster": cast.caster, "spell": spell, "ticks": cast.ticks_left})
	return rows
func _forecast_rows(cur: Unit, a: Ability, cell: Vector2i) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row: Dictionary in battle.preview(cur, a, cell):
		rows.append(AttackForecast.build(cur, row["unit"], a, int(row["mode"])))
	return rows
## The aiming session for the spell being targeted, created on demand and dropped when targeting ends.
func _session() -> SpellTargeting:
	var a := battle.targeting_ability if battle != null and battle.state == Battle.State.TARGETING else null
	if a == null or not (a is SpellDef) or battle.current == null:
		spell_session = null
		return null
	if a != _aim_spell:
		_aim_spell = a
		aim_tier = 1
	if spell_session == null or spell_session.ctx.spell != a or spell_session.ctx.caster != battle.current or spell_session.ctx.tier != aim_tier:
		spell_session = SpellTargeting.new(battle.spell_context(battle.current, a, aim_tier))
	return spell_session
## Spellcasters are the units that start with a spell level on any ability (the Mage's Burning Burst).
func _is_caster(u: Unit) -> bool:
	for a in u.abilities:
		if a.slot_level > 0:
			return true
	return false
## The aimed spell's slot was clicked again: one tier up (Base -> Tier 2 -> Tier 3). Nothing happens when the spell has no
## higher tier; when the unit can't pay for the next tier a log line says what it costs.
func _on_aim_tier_up() -> void:
	var sess := _session()
	if sess == null or aim_tier >= sess.ctx.spell.max_tier:
		return
	_set_aim_tier(aim_tier + 1)
## Keys 1 / 2 / 3 while aiming: pick the tier for this cast. Costs more AP, so an unaffordable
## tier is refused. Tiers change the aim steps, so the aim starts over.
func _set_aim_tier(tier: int, announce := true) -> void:
	var sess := _session()
	if sess == null:
		return
	var spell: SpellDef = sess.ctx.spell
	tier = clampi(tier, 1, spell.max_tier)
	if tier == aim_tier:
		return
	var cost := spell.ap_cost_for_tier(tier)
	if not battle.current.can_afford(cost):
		if announce:
			battle.log_message.emit("Tier %d needs %s AP, %s has %s" % [tier, Battle.ap_str(cost), battle.current.unit_name, Battle.ap_str(battle.current.ap)])
		return
	aim_tier = tier
	spell_session = null
	hud.set_aim_tier(aim_tier)
	_update_highlights()
static func _tier_for_key(keycode: int) -> int:
	match keycode:
		KEY_1, KEY_KP_1:
			return 1
		KEY_2, KEY_KP_2:
			return 2
		KEY_3, KEY_KP_3:
			return 3
	return 0
## Tile / Unit lock for charged casts. The forecast box's TILE / UNIT buttons and the L key both land here, while
## aiming and while the target panel is open (then the pending cast is switched too, nothing is re-aimed).
func _set_lock_mode(on_unit: bool) -> void:
	if on_unit and _confirming() and _unit_at(_pending_cell) == null:
		battle.log_message.emit("No unit there to lock onto")
		on_unit = false
	lock_on_unit = on_unit
	if _pending_session != null and not _pending_session.steps.is_empty() and _pending_session.steps[0].lockable:
		_pending_session.lock_unit = on_unit
		_pending_session.plan.lock_unit = on_unit
	_push_lock_mode()
func _confirming() -> bool:
	return hud.state == BattleUIScript.State.CONFIRM and hud.confirm_kind == BattleUIScript.Confirm.ATTACK
## Tells the forecast box what the buttons should show.
func _push_lock_mode() -> void:
	hud.set_lock_mode(lock_on_unit, not _confirming() or _unit_at(_pending_cell) != null)
## One left click while aiming a spell. Commits the cast once every aim step is answered.
func _spell_click(sess: SpellTargeting, cell: Vector2i) -> void:
	sess.lock_unit = lock_on_unit
	if not sess.click(cell):
		if sess.last_error != "":
			battle.log_message.emit(sess.last_error)
		return
	if sess.is_complete():
		_begin_spell_confirm(sess)
	else:
		_update_highlights()
func _commit_spell(sess: SpellTargeting) -> void:
	var spell: SpellDef = sess.ctx.spell
	spell_session = null
	_aim_spell = null
	battle.use_ability(battle.current, spell, sess.plan.cell, sess.plan.lock_unit, sess.plan)
## Preview rows for a spell: the usual forecast per victim, with the damage scaled by that victim's share.
func _spell_rows(cur: Unit, a: Ability, sess: SpellTargeting) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for h: Dictionary in sess.preview().hits:
		var u: Unit = h["unit"]
		var row := AttackForecast.build(cur, u, a, Rules.get_roll_mode(cur, u, a, battle.units))
		var scale: float = h["scale"]
		if not is_equal_approx(scale, 1.0):
			row["dmg"] = roundi(int(row["dmg"]) * scale)
			row["note"] = "%s  x%d%%" % [row["note"], roundi(scale * 100.0)]
		row["scale"] = scale
		rows.append(row)
	return rows
## --- Attack flow (HUD intent -> Battle) -------------------------------------------
## action menu -> enter targeting -> click a target -> target panel -> CONFIRM -> use_ability.
## Nothing reaches Battle's rules until CONFIRM; CANCEL spends nothing.
var _pending_cell := Vector2i.ZERO
var _pending_session: SpellTargeting = null
var _prev_battle_state: int = Battle.State.WAIT_INPUT
func _on_action_chosen(action_id: int) -> void:
	var cur := battle.current
	if cur == null or action_id < 0 or action_id >= cur.abilities.size():
		hud.aim_cancelled()
		return
	aim_tier = 1
	spell_session = null
	_aim_spell = null
	_push_lock_mode()
	if not battle.enter_targeting(cur.abilities[action_id]):
		hud.aim_cancelled()
func _on_battle_state_changed(s: int) -> void:
	if _prev_battle_state == Battle.State.MOVING and s == Battle.State.WAIT_INPUT:
		_center_on(battle.current)
	_prev_battle_state = s
	_queue_refresh()
## Left click on the map while the HUD is in TARGET_SELECT.
func _target_click(cell: Vector2i) -> void:
	var cur := battle.current
	var a := battle.targeting_ability
	if cur == null or a == null:
		return
	var sess := _session()
	if sess != null:
		_spell_click(sess, cell)
		return
	if Grid.distance(cur.cell, cell) > a.range_tiles:
		battle.log_message.emit("Out of range")
		return
	if a.is_charged():
		if not grid.can_aim_at(cell):
			battle.log_message.emit("No valid target there")
			return
		if lock_on_unit and _unit_at(cell) == null:
			battle.log_message.emit("No unit there to lock onto")
			return
	var rows := _forecast_rows(cur, a, cell)
	if rows.is_empty() and not a.is_charged():
		battle.log_message.emit("No valid target there")
		return
	_pending_cell = cell
	_pending_session = null
	_open_confirm(cur, a, cell, rows, 1)
func _begin_spell_confirm(sess: SpellTargeting) -> void:
	var cur := battle.current
	var spell: SpellDef = sess.ctx.spell
	var rows := _spell_rows(cur, spell, sess)
	if rows.is_empty() and not spell.is_charged():
		battle.log_message.emit("No valid target there")
		sess.back()
		_update_highlights()
		return
	_pending_cell = sess.plan.cell
	_pending_session = sess
	_open_confirm(cur, spell, sess.plan.cell, rows, aim_tier)
## Builds the forecast for the primary target (the unit on the clicked tile, else the first victim)
## and opens the target panel through the HUD.
func _open_confirm(cur: Unit, a: Ability, cell: Vector2i, rows: Array[Dictionary], tier: int) -> void:
	var primary := _unit_at(cell)
	var row: Dictionary = {}
	for r: Dictionary in rows:
		if r["defender"] == primary:
			row = r
	if row.is_empty() and not rows.is_empty():
		row = rows[0]
		primary = row["defender"]
	elif row.is_empty():
		primary = null
	var foot := ""   # the Tile / Unit lock line is the forecast box's own; only a warning goes here
	for r: Dictionary in rows:
		if (r["defender"] as Unit).side == cur.side:
			foot = "FRIENDLY FIRE"
	var forecast := UnitView.forecast(row, a, tier, rows.size() - 1, foot) if not row.is_empty() else UnitView.forecast_empty(a, tier, foot)
	hud.begin_confirm(primary, cell, forecast)
	_push_lock_mode()   # UNIT is greyed out when the picked tile is empty
	if primary != null:
		_frame_aim(primary)   # keep the pair framed while the target panel is open
func _on_confirm_cancelled() -> void:
	_push_lock_mode()
	# The spell's last aim step is answered; reopen it so the next click re-aims.
	if _pending_session != null:
		_pending_session.back()
		_pending_session = null
	_update_highlights()
	_frame_aim(_unit_at(hover_cell))
## aim back (Esc / right-click / B in TARGET_SELECT): undo one aim step, else drop a raised tier back to Base,
## else leave targeting.
func _aim_back() -> void:
	var sess := _session()
	if sess != null and sess.back():
		_update_highlights()
		return
	if sess != null and aim_tier > 1:
		# Nothing left to undo but a raised tier: Esc drops it back to Base (the aim restarts) and keeps the spell aimed.
		aim_tier = 1
		spell_session = null
		hud.set_aim_tier(aim_tier)
		_update_highlights()
		return
	spell_session = null
	_aim_spell = null
	stage.camera_release(AIM_CAMERA_TIME)
	battle.cancel_targeting()
	hud.aim_cancelled()
func _on_target_confirmed(_target: Unit) -> void:
	_run_confirmed_attack()
func _run_confirmed_attack() -> void:
	var cur := battle.current
	var a := battle.targeting_ability
	if _pending_session != null:
		var sess := _pending_session
		_pending_session = null
		_commit_spell(sess)
	elif cur != null and a != null:
		battle.use_ability(cur, a, _pending_cell, lock_on_unit)
	if battle.presenting:
		await battle.presentation_finished
	if battle.state == Battle.State.TARGETING:
		battle.cancel_targeting()   # the attack was refused (the reason is in the log)
	spell_session = null
	_aim_spell = null
	_queue_refresh()
	hud.attack_resolved.emit()
## World point the HUD panels follow: the unit's chest (follows hops and knockback), or a tile.
func _hud_anchor(subject: Variant) -> Vector3:
	if subject is Vector2i:
		return stage.cell_top(subject) + Vector3(0.0, 0.5, 0.0)
	var u: Unit = subject
	if u == null or not stage.has_unit(u):
		return Vector3.ZERO
	return stage.holder_of(u).global_position + (stage.unit_chest(u) - stage.unit_rest(u))
func _on_end_pressed() -> void:
	if _player_turn():
		battle.end_turn()
func _on_reaction_prompt(reactor: Unit, mover: Unit) -> void:
	reaction_prompt.open(reactor, mover)
func _on_reaction_answered(take_it: bool) -> void:
	battle.answer_reaction(take_it)
func _on_battle_ended(player_won: bool) -> void:
	if battle.presenting:
		await battle.presentation_finished
	banner.show_result(player_won)
	reaction_prompt.close()
	_queue_refresh()
	if RunState.active:
		_leave_battle(player_won)
# --- Equipment ---------------------------------------------------------------
func _is_equipment_key(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I
## Opens the equipment window for `unit` (null = whoever's turn it is). Your units are editable on
## your turn while idle; enemies, and your units at any other time, are a read-only preview.
func _open_equipment(unit: Unit) -> void:
	if battle == null or _busy():
		return
	var target: Unit = unit if unit != null else battle.current
	if target == null:
		return
	var editable := target.side == Unit.Side.PLAYER and _player_turn() and battle.state != Battle.State.MOVING
	var note := ""
	if target.side == Unit.Side.PLAYER and not editable:
		note = "Preview only. Gear can be changed on your turn."
	elif target.side == Unit.Side.ENEMY:
		note = "Enemy gear is preview only."
	if editable and battle.state == Battle.State.TARGETING:
		battle.cancel_targeting()
		hud.aim_cancelled()
	equipment_window.open(target, party_bag, editable, note)
## Gear changed: the unit's ability list was rebuilt, so any aim in progress is stale.
func _on_equipment_changed(_unit: Unit) -> void:
	if battle.state == Battle.State.TARGETING:
		battle.cancel_targeting()
		hud.aim_cancelled()
	_queue_refresh()
# --- Input and highlights ----------------------------------------------------
func _unhandled_input(event: InputEvent) -> void:
	if battle == null:
		return
	# The equipment window is modal: it swallows everything except the keys that close it.
	if equipment_window.visible:
		if event.is_action_pressed("ui_cancel") or _is_equipment_key(event):
			equipment_window.close()
		return
	# The HUD state machine gets first refusal (menu navigation, Back, log advance, confirm panel).
	if hud.handle_input(event):
		get_viewport().set_input_as_handled()
		return
	if _is_equipment_key(event):
		_open_equipment(_unit_at(hover_cell))
		return
	var aiming: bool = hud.state == BattleUIScript.State.TARGET_SELECT
	if event is InputEventMouseMotion:
		var c := _mouse_cell()
		if c != hover_cell:
			hover_cell = c
			if aiming and _session() != null:
				spell_session.hover(c)
			_update_highlights()
			_update_move_preview()
			hud.set_hover_unit(_unit_at(c))
			if aiming:
				_frame_aim(_unit_at(c))
	elif event is InputEventMouseButton and event.pressed:
		var clicked := _unit_at(_mouse_cell())
		# Clicking a unit opens its gear, except while aiming (then the click picks a target).
		if event.button_index == MOUSE_BUTTON_LEFT and clicked != null and battle.state != Battle.State.TARGETING:
			_open_equipment(clicked)
		elif _player_turn() and event.button_index == MOUSE_BUTTON_LEFT:
			if aiming:
				_target_click(_mouse_cell())
			elif hud.state == BattleUIScript.State.ROOT_MENU:   # clicking a blue tile walks there, no MOVE button
				battle.handle_cell_click(_mouse_cell(), lock_on_unit)
				_update_move_preview()
	elif event is InputEventKey and event.pressed and not event.echo and aiming and _player_turn():
		if event.keycode == KEY_L:
			_set_lock_mode(not lock_on_unit)   # same as the TILE / UNIT buttons on the forecast box
		elif _tier_for_key(event.keycode) > 0 and _session() != null:
			_set_aim_tier(_tier_for_key(event.keycode))
	elif event.is_action_pressed("ui_accept") and aiming and _player_turn() and _session() != null:
		# Enter skips an optional aim step (the pivot, a fork).
		if spell_session.skip():
			_begin_spell_confirm(spell_session)
## Hovering a blue tile on the player's turn marks its cost on the movement bar; anywhere else clears it.
func _update_move_preview() -> void:
	var cost := 0
	var cur := battle.current
	if cur != null and _player_turn() and hud.state == BattleUIScript.State.ROOT_MENU and battle.state == Battle.State.WAIT_INPUT and hover_cell != cur.cell:
		var reach := battle.reachable_cells(cur)
		if reach.has(hover_cell):
			cost = int(reach[hover_cell])
	hud.set_move_preview(cost)
## Highlights are rebuilt once at the end of the frame, not inside the signal that asked.
## Battle emits state_changed(TARGETING) before it assigns targeting_ability, so a
## synchronous rebuild would see TARGETING with no ability.
func _update_highlights() -> void:
	if _highlights_queued:
		return
	_highlights_queued = true
	_rebuild_highlights.call_deferred()
## Colours: blue reachable, red range, orange area, yellow current.
## Later entries win when two layers cover one cell.
func _rebuild_highlights() -> void:
	_highlights_queued = false
	if stage == null or grid == null:
		return
	if _busy():
		stage.set_highlights({})
		return
	var colors := {}
	if battle != null:
		for cast: Battle.PendingCast in battle.pending_casts:
			for c: Vector2i in battle.cast_cells(cast):
				colors[c] = HL_PENDING
		for cast: Battle.PendingCast in battle.pending_casts:
			colors[cast.caster.cell] = HL_CHARGER
	if battle != null and battle.current != null and battle.state != Battle.State.ENDED:
		var cur := battle.current
		if _player_turn():
			if battle.state == Battle.State.WAIT_INPUT:
				for c: Vector2i in battle.reachable_cells(cur).keys():
					if c != cur.cell:
						colors[c] = HL_REACH
			elif battle.state == Battle.State.TARGETING and battle.targeting_ability != null:
				var a := battle.targeting_ability
				var sess := _session()
				if sess != null:
					_spell_highlights(sess, colors)
				else:
					for c: Vector2i in grid.heights.keys():
						if grid.is_aim_tile(c) and Grid.distance(cur.cell, c) <= a.range_tiles:
							colors[c] = HL_RANGE
					if grid.can_aim_at(hover_cell) and Grid.distance(cur.cell, hover_cell) <= a.range_tiles:
						for c: Vector2i in grid.heights.keys():
							if grid.is_aim_tile(c) and Grid.distance(hover_cell, c) <= a.area_radius:
								colors[c] = HL_AREA
		colors[cur.cell] = HL_CURRENT
	stage.set_highlights(colors)
## Spell aiming colours: the range diamond while picking a unit / tile, then the spell's own preview
## (orange full strength, cyan reduced, yellow path) and the tiles already drawn.
func _spell_highlights(sess: SpellTargeting, colors: Dictionary) -> void:
	var step := sess.current_step()
	if step != null and (step.kind == step.Kind.UNIT or step.kind == step.Kind.TILE):
		for c: Vector2i in grid.heights.keys():
			if grid.is_aim_tile(c) and Grid.distance(battle.current.cell, c) <= sess.ctx.spell.range_tiles:
				colors[c] = HL_RANGE
	for row: Dictionary in sess.preview().cells:
		match String(row["tag"]):
			"main":
				colors[row["cell"]] = HL_AREA
			"echo":
				colors[row["cell"]] = HL_SPELL_ECHO
			_:
				colors[row["cell"]] = HL_SPELL_PATH
	for c: Vector2i in sess.draft:
		colors[c] = HL_SPELL_PATH
```

=== scripts/battle/biome_data.gd ===
```gdscript
extends Resource
## Settings for one biome. A new biome is a new .tres plus a folder of map scenes under
## res://scenes/maps/<biome>/<size>/. Only the enemy COUNT is random; enemy TYPES come from the roster.
## Spawn order: the first N entries appear (UnitData resources). Repeats are allowed.
@export var enemy_roster: Array[Resource] = []
## N is random in this range, clamped to the roster length and the map's enemy markers.
@export var enemy_count_min: int = 3
@export var enemy_count_max: int = 4
```

=== scripts/battle/combat_director.gd ===
```gdscript
extends Node
## Seamless on-map combat ("grid-based attack execution").
##
## No battle scene swap. The camera stays in its isometric view, pushes in a little on the
## action, and every attack plays out directly on the tile layout:
##   toast -> camera focus -> windup -> strike / projectile / spell -> impact -> recovery -> release
##
## Rules never wait on this node's visuals. Battle resolves an action instantly and emits
## `action_executed`; the director queues it and plays it back while `battle.presenting` is true
## (input, enemy AI and turn changes wait on that flag). Everything drawn here is a placeholder
## built in code (tinted quads, spheres, rings, particles, labels): swap the bodies of the
## small `_make_*` / `_burst` / `_slash` helpers for real sprites or particles later without
## touching the sequencing.
##
## Feel knobs live at the top: the @export switches, then the timing constants.
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Unit = preload("res://scripts/battle/unit.gd")
## How an ability is staged on the map.
enum Kind {
	MELEE,   ## range 1: wind back, lunge into the target
	ARROW,   ## weapon at range: draw, arrow flies
	BOLT,    ## single-target magic at range: magic circle, orb flies
	BURST,   ## area magic: tiles light up, orb lobs in, shockwave across the area
}
## Emitted once the queue is empty and the camera is released.
signal finished
## A victim's HP has just visibly changed (hit landed or miss resolved): the HUD refreshes its panel.
signal unit_hit(unit: Unit)
signal _impacts_done
# --- Feel switches (editable on the node, or set from code) -------------------
@export_group("Switches")
## Off = no animation at all: HP labels and deaths update instantly, like before this system.
@export var enabled := true
@export var camera_focus_enabled := true
@export var hit_stop_enabled := true
@export var shake_enabled := true
@export var show_toast := true
@export_group("Pace")
## 1.0 = normal. 2.0 = everything twice as fast.
@export var speed := 1.0
## Holding SPACE multiplies speed by this, so a long enemy phase can be skimmed.
@export var fast_forward_mult := 2.5
## Camera distance multiplier while an action plays (< 1 = push in).
@export var focus_zoom := 0.78
# --- Timing (seconds at speed 1.0) ---------------------------------------------
const CAMERA_IN_TIME := 0.28
const CAMERA_OUT_TIME := 0.35
const CAMERA_HOLD_AFTER := 0.3     # how long the framing stays after the last impact, before the camera lets go
const CAMERA_SETTLE_WAIT := 0.18   # how long to wait on the pan before the windup starts
const MELEE_WINDUP := 0.16
const MELEE_STRIKE := 0.07
const MELEE_BACKSWING := 0.16      # how far the attacker leans back, in tiles
const MELEE_LUNGE_MAX := 0.65      # how far toward the target the lunge travels, in tiles
const ARROW_WINDUP := 0.18
const SPELL_WINDUP := 0.42
const RECOVER_TIME := 0.2
const AFTER_IMPACT_LINGER := 0.12
const IMPACT_STAGGER := 0.07       # per tile of distance from an area's centre
const TILE_FX_LIFT := 0.025
const TOAST_FADE := 0.15
# --- Hit feel ----------------------------------------------------------------
const STOP_NORMAL := 0.06          # real seconds the game freezes on a hit
const STOP_CRIT := 0.12
const STOP_KILL := 0.10
const SLOWMO_KILL_TIME := 0.35     # real seconds of slow motion after a killing blow
const SLOWMO_KILL_SCALE := 0.25
const STOP_SCALE := 0.04           # Engine.time_scale during a freeze
const SHAKE_HIT := 0.10
const SHAKE_CRIT := 0.28
const SHAKE_KILL := 0.34
const SHAKE_BURST := 0.18
const KNOCKBACK_DIST := 0.28
# --- Placeholder colours ---------------------------------------------------------
const COLOR_WEAPON := Color(1.0, 0.92, 0.6)
const COLOR_TARGET_TILE := Color(1.0, 0.3, 0.2)
const COLOR_MISS := Color(0.75, 0.75, 0.8)
const SPELL_COLORS: Array[Color] = [
	Color(1.0, 0.55, 0.15), Color(0.35, 0.75, 1.0), Color(0.75, 0.45, 1.0),
	Color(0.4, 1.0, 0.55), Color(1.0, 0.4, 0.55), Color(1.0, 0.9, 0.3),
]
var stage: Stage3D
var battle: Battle
## True from the moment an action is queued until the camera is released.
var busy := false
var _queue: Array[Dictionary] = []
var _running := false
var _fx_root: Node3D
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _stop_count := 0
var _impacts_left := 0
var _tile_mesh: PlaneMesh
var _slash_tex: ImageTexture
var _circle_tex: ImageTexture
func setup(p_stage: Stage3D, p_battle: Battle) -> void:
	stage = p_stage
	battle = p_battle
	_fx_root = Node3D.new()
	_fx_root.name = "CombatFx"
	stage.add_child(_fx_root)
	_tile_mesh = PlaneMesh.new()
	_tile_mesh.size = Vector2(Stage3D.HIGHLIGHT_SIZE, Stage3D.HIGHLIGHT_SIZE)
	_build_toast()
	battle.action_executed.connect(_on_action_executed)
	battle.cast_cancelled.connect(_on_cast_cancelled)
	_prewarm()
func _exit_tree() -> void:
	Engine.time_scale = 1.0
# =============================================================================
# Pure helpers (static, no scene needed: these are what the tests cover)
# =============================================================================
static func classify(a: Ability) -> int:
	if a.area_radius > 0:
		return Kind.BURST
	if a.range_tiles <= 1:
		return Kind.MELEE
	return Kind.BOLT if is_magic(a) else Kind.ARROW
## Spell slots, saves, auto-damage and INT / WIS attacks read as magic; the rest as weapons.
static func is_magic(a: Ability) -> bool:
	return a.slot_level > 0 or a.roll != Ability.Roll.ATTACK or a.stat >= Ability.Stat.INT
static func ability_color(a: Ability) -> Color:
	if not is_magic(a):
		return COLOR_WEAPON
	return SPELL_COLORS[absi(a.display_name.hash()) % SPELL_COLORS.size()]
## True when the victim actually took damage (decides hit-stop, shake, knockback vs. dodge).
static func landed(result: Dictionary) -> bool:
	return int(result["amount"]) > 0
## What floats over a victim: {"kind", "text", "color", "size"}. Kinds: miss, crit, hit, resist, save_fail.
static func describe_result(result: Dictionary) -> Dictionary:
	var info: Dictionary = result["info"]
	var amount := int(result["amount"])
	if info.has("hit"):
		if not info["hit"]:
			return {"kind": "miss", "text": "MISS", "color": COLOR_MISS, "size": 1.0}
		if info["crit"]:
			return {"kind": "crit", "text": "%d!" % amount, "color": Color(1.0, 0.85, 0.2), "size": 1.6}
		return {"kind": "hit", "text": str(amount), "color": Color.WHITE, "size": 1.0}
	if info.has("success"):
		if info["success"]:
			var text := "RESIST" if amount <= 0 else str(amount)
			return {"kind": "resist", "text": text, "color": Color(0.55, 0.9, 1.0), "size": 0.9}
		return {"kind": "save_fail", "text": str(amount), "color": Color(1.0, 0.72, 0.4), "size": 1.1}
	return {"kind": "hit", "text": str(amount), "color": Color.WHITE, "size": 1.0}
# =============================================================================
# Queue
# =============================================================================
func _on_action_executed(user: Unit, ability: Ability, cell: Vector2i, results: Array, tag: String) -> void:
	if not _can_animate():
		_apply_instant(results)
		return
	_enqueue({"type": "action", "user": user, "ability": ability, "cell": cell, "results": results, "tag": tag})
func _on_cast_cancelled(cast: Battle.PendingCast, reason: String) -> void:
	# Only a spell that resolves onto nothing is worth a beat. Losing caster / target is silent.
	if reason != "fizzle" or not _can_animate():
		return
	_enqueue({"type": "fizzle", "ability": cast.ability, "cell": cast.cell, "caster": cast.caster})
func _can_animate() -> bool:
	return enabled and stage != null and battle != null and is_inside_tree()
## Disabled / headless path: land the numbers and the deaths with no animation.
func _apply_instant(results: Array) -> void:
	if stage == null:
		return
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if not stage.has_unit(u):
			continue
		stage.update_hp(u, int(r["hp_after"]))
		if r["died"]:
			stage.hide_unit(u)
func _enqueue(ev: Dictionary) -> void:
	_queue.append(ev)
	# Set synchronously: Battle's very next lines (AI end_turn, next turn) must already see it.
	busy = true
	battle.presenting = true
	if not _running:
		_run_queue()
func _run_queue() -> void:
	_running = true
	while not _queue.is_empty():
		var ev: Dictionary = _queue.pop_front()
		match ev["type"]:
			"action":
				await _play_action(ev)
			"fizzle":
				await _play_fizzle(ev)
	_hide_toast()
	if camera_focus_enabled:
		await _wait(CAMERA_HOLD_AFTER)   # hold the framing while the HUD still shows the victim
		stage.camera_release(CAMERA_OUT_TIME / _spd())
	# Order matters: flags drop first so whatever Battle does on presentation_finished
	# (begin the next turn, run the AI) sees an idle director.
	_running = false
	busy = false
	battle.presenting = false
	finished.emit()
# =============================================================================
# One action
# =============================================================================
func _play_action(ev: Dictionary) -> void:
	var user: Unit = ev["user"]
	var ability: Ability = ev["ability"]
	var cell: Vector2i = ev["cell"]
	var results: Array = ev["results"]
	var tag: String = ev["tag"]
	if not stage.has_unit(user):
		_apply_instant(results)
		return
	var kind := classify(ability)
	var color := ability_color(ability)
	for u in _participants(user, results):
		stage.settle_unit(u)
	var origin := stage.unit_rest(user)
	var center := stage.cell_top(cell)
	var primary := _primary_chest(results, center)
	var ctx := {
		"kind": kind, "color": color, "user": user, "ability": ability,
		"origin": origin, "center": center, "center_cell": cell,
	}
	_show_toast("Opportunity Attack" if tag == "reaction" else ability.display_name)
	_focus_camera(origin, center, kind)
	await _wait(CAMERA_SETTLE_WAIT)
	stage.face_toward(user, center)
	var dir := _flat_dir(origin, center)
	match kind:
		Kind.MELEE:
			await _stage_melee(user, origin, center, dir, cell)
		Kind.ARROW:
			await _stage_arrow(user, origin, primary, dir, results, cell, color)
		Kind.BOLT:
			await _stage_bolt(user, origin, primary, results, cell, color)
		Kind.BURST:
			await _stage_burst(user, origin, center, cell, ability, color)
	await _run_impacts(results, ctx)
	await _recover(user, origin)
	await _wait(AFTER_IMPACT_LINGER)
	for u in _participants(user, results):
		if stage.has_unit(u) and u.is_alive():
			stage.settle_unit(u)
func _participants(user: Unit, results: Array) -> Array[Unit]:
	var out: Array[Unit] = []
	if stage.has_unit(user):
		out.append(user)
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if stage.has_unit(u) and not out.has(u):
			out.append(u)
	return out
## Where projectiles aim: the first victim's chest, or the tile for an empty area.
func _primary_chest(results: Array, fallback: Vector3) -> Vector3:
	for r: Dictionary in results:
		var u: Unit = r["unit"]
		if stage.has_unit(u):
			return stage.unit_chest(u)
	return fallback + Vector3(0.0, 0.5, 0.0)
func _focus_camera(origin: Vector3, center: Vector3, kind: int) -> void:
	if not camera_focus_enabled:
		return
	var gap := _flat_dist(origin, center)
	var mid := origin.lerp(center, 0.65 if kind == Kind.BURST else 0.5)
	# Long shots stay wider so both ends of the action are in frame.
	var zoom := lerpf(focus_zoom, 1.0, clampf((gap - 2.0) / 5.0, 0.0, 1.0))
	stage.camera_focus(mid, zoom, CAMERA_IN_TIME / _spd())
# --- Staging per kind ---------------------------------------------------------
func _stage_melee(user: Unit, origin: Vector3, center: Vector3, dir: Vector3, cell: Vector2i) -> void:
	var lunge := clampf(_flat_dist(origin, center) - 0.5, 0.0, MELEE_LUNGE_MAX)
	_flash_tile(cell, COLOR_TARGET_TILE, MELEE_WINDUP + MELEE_STRIKE + 0.2, 0.45)
	await _move_holder(user, origin - dir * MELEE_BACKSWING, MELEE_WINDUP, Tween.TRANS_SINE, Tween.EASE_OUT)
	await _move_holder(user, origin + dir * lunge, MELEE_STRIKE, Tween.TRANS_CUBIC, Tween.EASE_IN)
func _stage_arrow(user: Unit, origin: Vector3, aim: Vector3, dir: Vector3, results: Array, cell: Vector2i, color: Color) -> void:
	_flash_tile(cell, COLOR_TARGET_TILE, ARROW_WINDUP + 0.3, 0.45)
	await _move_holder(user, origin - dir * 0.1, ARROW_WINDUP, Tween.TRANS_SINE, Tween.EASE_OUT)
	# A miss grazes past the target instead of hitting it.
	var end := aim
	if not results.is_empty() and not landed(results[0]):
		var side := dir.cross(Vector3.UP)
		end = aim + side * 0.5 + dir * 0.2
	var from := stage.unit_chest(user)
	_recoil(user, origin, dir)
	await _fly(from, end, clampf(from.distance_to(end) * 0.045, 0.16, 0.45), 0.25, color, true)
func _stage_bolt(user: Unit, origin: Vector3, aim: Vector3, results: Array, cell: Vector2i, color: Color) -> void:
	_flash_tile(cell, COLOR_TARGET_TILE, SPELL_WINDUP + 0.3, 0.4)
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.2)
	_cast_pose(user, color)
	await _wait(SPELL_WINDUP)
	var from := stage.unit_chest(user)
	var end := aim
	if not results.is_empty() and not landed(results[0]):
		end = aim + _side_of(origin, aim) * 0.5
	_fade_out_free(circle, 0.15, &"circle")
	await _fly(from, end, clampf(from.distance_to(end) * 0.05, 0.18, 0.5), 0.2, color, false)
func _stage_burst(user: Unit, origin: Vector3, center: Vector3, cell: Vector2i, ability: Ability, color: Color) -> void:
	var telegraph := _telegraph(_area_cells(cell, ability.area_radius), color, SPELL_WINDUP)
	var circle := _magic_circle(origin, color, SPELL_WINDUP + 0.3)
	_cast_pose(user, color)
	await _wait(SPELL_WINDUP)
	_fade_out_free(circle, 0.15, &"circle")
	var from := stage.unit_chest(user)
	var to := center + Vector3(0.0, 0.1, 0.0)
	var gap := from.distance_to(to)
	await _fly(from, to, clampf(0.25 + gap * 0.04, 0.3, 0.6), 1.2 + gap * 0.1, color, false)
	_ring(center, color, 0.3, ability.area_radius + 0.8, 0.5)
	_burst(center + Vector3(0.0, 0.2, 0.0), color, true)
	if shake_enabled:
		stage.camera_shake(SHAKE_BURST, 0.3)
	for q in telegraph:
		_fade_out_free(q, 0.25, &"quad")
func _play_fizzle(ev: Dictionary) -> void:
	var ability: Ability = ev["ability"]
	var cell: Vector2i = ev["cell"]
	var center := stage.cell_top(cell)
	_show_toast("%s fizzles" % ability.display_name)
	if camera_focus_enabled:
		stage.camera_focus(center, lerpf(focus_zoom, 1.0, 0.4), CAMERA_IN_TIME / _spd())
	await _wait(CAMERA_SETTLE_WAIT)
	for c in _area_cells(cell, ability.area_radius):
		_flash_tile(c, COLOR_MISS, 0.5, 0.4)
	_float_text(center + Vector3(0.0, 0.4, 0.0), {"text": "FIZZLE", "color": COLOR_MISS, "size": 1.0})
	await _wait(0.5)
# =============================================================================
# Impact
# =============================================================================
func _run_impacts(results: Array, ctx: Dictionary) -> void:
	var live: Array[Dictionary] = []
	for r: Dictionary in results:
		if stage.has_unit(r["unit"]):
			live.append(r)
	if live.is_empty():
		return
	_impacts_left = live.size()
	for r in live:
		var delay := 0.0
		if ctx["kind"] == Kind.BURST:
			var u: Unit = r["unit"]
			delay = IMPACT_STAGGER * Grid.distance(u.cell, ctx["center_cell"])
		_impact(r, ctx, delay)
	if _impacts_left > 0:
		await _impacts_done
func _impact(r: Dictionary, ctx: Dictionary, delay: float) -> void:
	if delay > 0.0:
		await _wait(delay)
	await _impact_visuals(r, ctx)
	_impacts_left -= 1
	if _impacts_left <= 0:
		_impacts_done.emit()
func _impact_visuals(r: Dictionary, ctx: Dictionary) -> void:
	var u: Unit = r["unit"]
	var desc := describe_result(r)
	var chest := stage.unit_chest(u)
	var push := _knock_dir(ctx, u)
	var color: Color = ctx["color"]
	var kind: int = ctx["kind"]
	if not landed(r):
		stage.update_hp(u, int(r["hp_after"]))
		unit_hit.emit(u)
		_float_text(chest, desc)
		_flash_tile(u.cell, COLOR_MISS, 0.3, 0.35)
		await _dodge(u, push)
		return
	var crit: bool = desc["kind"] == "crit"
	var died: bool = r["died"]
	_flash_tile(u.cell, color, 0.4, 0.7)
	_burst(chest, color, crit or died)
	if kind == Kind.MELEE:
		_slash(chest, crit)
	elif kind == Kind.BOLT:
		_ring(stage.unit_rest(u), color, 0.2, 0.9, 0.3)
	_flash_unit(u, crit or died)
	stage.update_hp(u, int(r["hp_after"]))
	unit_hit.emit(u)
	_float_text(chest, desc)
	# The freeze lands on the flash frame; shake and knockback burst out of it.
	if died:
		await _hit_stop(STOP_KILL, STOP_SCALE)
		_hit_stop(SLOWMO_KILL_TIME, SLOWMO_KILL_SCALE)
	elif crit:
		await _hit_stop(STOP_CRIT, STOP_SCALE)
	else:
		await _hit_stop(STOP_NORMAL, STOP_SCALE)
	if shake_enabled and kind != Kind.BURST:
		stage.camera_shake(SHAKE_KILL if died else (SHAKE_CRIT if crit else SHAKE_HIT), 0.3 if (crit or died) else 0.2)
	if died:
		await _death(u, push)
	else:
		await _knockback(u, push, KNOCKBACK_DIST * (1.6 if crit else 1.0))
## Direction a victim is shoved: away from the attacker, or away from the blast centre.
## Standing on the centre (or hitting yourself) pops the unit upward instead.
func _knock_dir(ctx: Dictionary, u: Unit) -> Vector3:
	var from: Vector3 = ctx["center"] if ctx["kind"] == Kind.BURST else ctx["origin"]
	var d := stage.unit_rest(u) - from
	d.y = 0.0
	if d.length() < 0.01:
		return Vector3.UP * 0.8
	return d.normalized()
func _knockback(u: Unit, dir: Vector3, dist: float) -> void:
	var holder := stage.holder_of(u)
	var rest := stage.unit_rest(u)
	var t := _tween()
	t.tween_property(holder, "position", rest + dir * dist, 0.06).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(holder, "position", rest, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished
func _dodge(u: Unit, dir: Vector3) -> void:
	var holder := stage.holder_of(u)
	var rest := stage.unit_rest(u)
	var side := dir.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized() * (1.0 if randf() < 0.5 else -1.0)
	var t := _tween()
	t.tween_property(holder, "position", rest + side * 0.38, 0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(holder, "position", rest, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
func _death(u: Unit, dir: Vector3) -> void:
	var holder := stage.holder_of(u)
	var sprite := stage.sprite_of(u)
	var rest := stage.unit_rest(u)
	var t := _tween().set_parallel(true)
	t.tween_property(holder, "position", rest + dir * 0.4 + Vector3(0.0, -0.25, 0.0), 0.5) \
		.set_delay(0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(sprite, "modulate", Color(0.5, 0.5, 0.5, 0.0), 0.5).set_delay(0.1)
	await t.finished
	stage.hide_unit(u)
func _flash_unit(u: Unit, strong: bool) -> void:
	var sprite := stage.sprite_of(u)
	sprite.shaded = false
	sprite.modulate = Color(3.0, 3.0, 3.0)
	var fade_to := Color(1.0, 0.55, 0.3) if strong else Color(1.0, 0.45, 0.45)
	var t := _tween()
	t.tween_property(sprite, "modulate", fade_to, 0.05)
	t.tween_property(sprite, "modulate", Color.WHITE, 0.25)
	t.tween_callback(func() -> void:
		if is_instance_valid(sprite):
			sprite.shaded = true)
# =============================================================================
# Attacker poses
# =============================================================================
func _move_holder(u: Unit, to: Vector3, time: float, trans_type: int, ease_type: int) -> void:
	var t := _tween()
	t.tween_property(stage.holder_of(u), "position", to, time).set_trans(trans_type).set_ease(ease_type)
	await t.finished
## Quick kick back on release, not awaited.
func _recoil(u: Unit, origin: Vector3, dir: Vector3) -> void:
	var t := _tween()
	t.tween_property(stage.holder_of(u), "position", origin - dir * 0.2, 0.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(stage.holder_of(u), "position", origin, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
## Caster rises a little and takes on the spell colour. Reset by _recover / settle_unit.
func _cast_pose(u: Unit, color: Color) -> void:
	var sprite := stage.sprite_of(u)
	var t := _tween().set_parallel(true)
	t.tween_property(sprite, "position:y", stage.sprite_rest_y(u) + 0.14, SPELL_WINDUP * 0.7) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "modulate", Color.WHITE.lerp(color, 0.55), SPELL_WINDUP * 0.7)
func _recover(u: Unit, origin: Vector3) -> void:
	if not stage.has_unit(u) or not u.is_alive():
		return
	var sprite := stage.sprite_of(u)
	var t := _tween().set_parallel(true)
	t.tween_property(stage.holder_of(u), "position", origin, RECOVER_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(sprite, "position:y", stage.sprite_rest_y(u), RECOVER_TIME)
	t.tween_property(sprite, "modulate", Color.WHITE, RECOVER_TIME)
	await t.finished
# =============================================================================
# Placeholder visuals (swap these bodies for real art later)
# =============================================================================
# --- Effect pooling -----------------------------------------------------------
# Every effect below is taken from a pool and handed back when it ends, so a fight allocates nodes, meshes and
# materials a handful of times (the first use of each effect) instead of on every hit. Meshes, glow materials and
# colour ramps are shared. Only materials that are faded per instance (rings, tile quads, rune circle) are owned.
const POOL_MAX := 48
var _pool: Dictionary = {}          # kind -> Array of idle nodes (hidden, still in the tree)
var _shared_meshes: Dictionary = {} # key -> Mesh
var _glow_mats: Dictionary = {}     # "rgba|vertex" -> StandardMaterial3D (never modified after creation)
var _ramps: Dictionary = {}         # Color -> Gradient
func _take(kind: StringName, factory: Callable) -> Node3D:
	var idle: Array = _pool.get(kind, [])
	var n: Node3D = null
	while n == null and not idle.is_empty():
		var c: Node3D = idle.pop_back()
		if is_instance_valid(c):
			n = c
	if n == null:
		n = factory.call()
		_fx_root.add_child(n)
	n.visible = true
	return n
func _give(kind: StringName, n: Node3D) -> void:
	if not is_instance_valid(n):
		return
	n.visible = false
	if not _pool.has(kind):
		_pool[kind] = []
	var idle: Array = _pool[kind]
	if idle.has(n):
		return
	if idle.size() >= POOL_MAX:
		n.queue_free()
	else:
		idle.append(n)
## Pays every first-use cost up front (textures, shared materials / ramps, node creation, shader / pipeline
## compile) so the first attack of each kind does not hitch. Effects are drawn once, buried under the board.
func _prewarm() -> void:
	_get_slash_texture()
	_get_circle_texture()
	var colors: Array[Color] = [COLOR_WEAPON, COLOR_MISS, COLOR_TARGET_TILE, Color.WHITE]
	colors.append_array(SPELL_COLORS)
	for c in colors:
		_glow_material(c, false)
		_glow_material(c, true)
		_fade_ramp(c)
	var cells: Array = battle.grid.heights.keys()
	var spot := stage.cell_top(cells[0] if not cells.is_empty() else Vector2i.ZERO) - Vector3(0.0, 3.0, 0.0)
	var tiny := Vector3.ONE * 0.001
	var held: Array = []   # [kind, node]
	for spec: Array in [
		[&"arrow", _make_projectile.bind(true)], [&"orb", _make_projectile.bind(false)],
		[&"slash", _make_slash], [&"ring", _make_ring], [&"circle", _make_circle],
		[&"quad", _make_tile_quad], [&"text", _make_float_text],
		[&"burst_small", _make_burst.bind(false, &"burst_small")],
		[&"burst_big", _make_burst.bind(true, &"burst_big")],
	]:
		var kind: StringName = spec[0]
		var n := _take(kind, spec[1])
		n.position = spot
		n.scale = tiny
		if n is CPUParticles3D:
			(n as CPUParticles3D).emitting = true
		elif n.get_child_count() > 1 and n.get_child(1) is CPUParticles3D:
			(n.get_child(1) as CPUParticles3D).emitting = true
		held.append([kind, n])
	for _i in 3:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	for h: Array in held:
		var n: Node3D = h[1]
		if n is CPUParticles3D:
			(n as CPUParticles3D).emitting = false
		elif n.get_child_count() > 1 and n.get_child(1) is CPUParticles3D:
			(n.get_child(1) as CPUParticles3D).emitting = false
		n.scale = Vector3.ONE
		_give(h[0], n)
func _mesh(key: String, build: Callable) -> Mesh:
	if not _shared_meshes.has(key):
		_shared_meshes[key] = build.call()
	return _shared_meshes[key]
## Projectile along a (lobbed) arc. Arrows are slim and point along their path; orbs trail sparks.
func _fly(from: Vector3, to: Vector3, time: float, arc: float, color: Color, arrow: bool) -> void:
	var kind: StringName = &"arrow" if arrow else &"orb"
	var p := _take(kind, _make_projectile.bind(arrow))
	var body: MeshInstance3D = p.get_child(0)
	body.material_override = _glow_material(color, false)
	if not arrow:
		var trail: CPUParticles3D = p.get_child(1)
		trail.color_ramp = _fade_ramp(color)
		trail.restart()
		trail.emitting = true
	p.transform = Transform3D(Basis.IDENTITY, from)
	var t := _tween()
	t.tween_method(func(v: float) -> void:
		var here := from.lerp(to, v) + Vector3.UP * sin(PI * v) * arc
		p.position = here
		if arrow:
			var ahead := from.lerp(to, minf(v + 0.03, 1.0)) + Vector3.UP * sin(PI * minf(v + 0.03, 1.0)) * arc
			if here.distance_squared_to(ahead) > 0.000001 and absf((ahead - here).normalized().dot(Vector3.UP)) < 0.99:
				p.look_at_from_position(here, ahead, Vector3.UP), 0.0, 1.0, time)
	await t.finished
	if not arrow:
		(p.get_child(1) as CPUParticles3D).emitting = false
	_give(kind, p)
func _make_projectile(arrow: bool) -> Node3D:
	var p := Node3D.new()
	var body := MeshInstance3D.new()
	if arrow:
		body.mesh = _mesh("arrow", func() -> Mesh:
			var box := BoxMesh.new()
			box.size = Vector3(0.05, 0.05, 0.5)
			return box)
	else:
		body.mesh = _mesh("orb", func() -> Mesh:
			var orb := SphereMesh.new()
			orb.radius = 0.2
			orb.height = 0.4
			return orb)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(body)
	if not arrow:
		p.add_child(_trail())
	return p
func _trail() -> CPUParticles3D:
	var tr := CPUParticles3D.new()
	tr.amount = 18
	tr.lifetime = 0.3
	tr.local_coords = false
	tr.direction = Vector3.UP
	tr.spread = 180.0
	tr.initial_velocity_min = 0.1
	tr.initial_velocity_max = 0.5
	tr.gravity = Vector3.ZERO
	tr.scale_amount_min = 0.4
	tr.scale_amount_max = 0.9
	tr.mesh = _mesh("trail_dot", func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = 0.08
		m.height = 0.16
		return m)
	tr.material_override = _glow_material(Color.WHITE, true)
	tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return tr
## One-shot spray of cubes. `big` for crits, kills and area blasts.
func _burst(pos: Vector3, color: Color, big: bool) -> void:
	var kind: StringName = &"burst_big" if big else &"burst_small"
	var p := _take(kind, _make_burst.bind(big, kind)) as CPUParticles3D
	p.color_ramp = _fade_ramp(color)
	p.position = pos
	p.restart()
	p.emitting = true
func _make_burst(big: bool, kind: StringName) -> Node3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 24 if big else 12
	p.lifetime = 0.45
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 4.5 if big else 3.2
	p.gravity = Vector3(0.0, -9.0, 0.0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	p.mesh = _mesh("burst_cube", func() -> Mesh:
		var m := BoxMesh.new()
		m.size = Vector3(0.07, 0.07, 0.07)
		return m)
	p.material_override = _glow_material(Color.WHITE, true)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.finished.connect(_give.bind(kind, p))
	return p
## Diagonal slash streak that grows and fades. Billboarded, so it faces the camera.
func _slash(pos: Vector3, crit: bool) -> void:
	var s := _take(&"slash", _make_slash) as Sprite3D
	s.pixel_size = 0.03 * (1.4 if crit else 1.0)
	s.modulate = Color(1.0, 0.95, 0.7, 1.0)
	s.position = pos
	s.scale = Vector3.ONE * 0.4
	var t := _tween().set_parallel(true)
	t.tween_property(s, "scale", Vector3.ONE * 1.1, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(s, "modulate:a", 0.0, 0.14).set_delay(0.06)
	t.finished.connect(_give.bind(&"slash", s))
func _make_slash() -> Node3D:
	var s := Sprite3D.new()
	s.texture = _get_slash_texture()
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.double_sided = true
	s.no_depth_test = true
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return s
## Expanding flat ring on the ground (shockwave / spell hit).
func _ring(pos: Vector3, color: Color, from_radius: float, to_radius: float, time: float) -> void:
	var mi := _take(&"ring", _make_ring) as MeshInstance3D
	var mat := mi.material_override as StandardMaterial3D
	mat.albedo_color = color
	mi.position = pos + Vector3(0.0, 0.06, 0.0)
	mi.scale = Vector3(from_radius * 2.0, 1.0, from_radius * 2.0)
	var t := _tween().set_parallel(true)
	t.tween_property(mi, "scale", Vector3(to_radius * 2.0, 1.0, to_radius * 2.0), time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(mat, "albedo_color:a", 0.0, time)
	t.finished.connect(_give.bind(&"ring", mi))
func _make_ring() -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh("ring", func() -> Mesh:
		var torus := TorusMesh.new()
		torus.inner_radius = 0.42
		torus.outer_radius = 0.5
		return torus)
	var mat := StandardMaterial3D.new()   # owned: its alpha is faded per ring
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
## Rune circle under the caster: grows in and spins until faded by _fade_out_free.
func _magic_circle(origin: Vector3, color: Color, time: float) -> MeshInstance3D:
	var mi := _take(&"circle", _make_circle) as MeshInstance3D
	var mat := mi.material_override as StandardMaterial3D
	mat.albedo_color = Color(color.r, color.g, color.b, 0.0)
	mi.rotation = Vector3.ZERO
	mi.position = origin + Vector3(0.0, 0.04, 0.0)
	mi.scale = Vector3.ONE * 0.3
	var t := _tween().set_parallel(true)
	t.tween_property(mi, "scale", Vector3.ONE, time * 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(mi, "rotation:y", PI, time)
	t.tween_property(mat, "albedo_color:a", 0.9, time * 0.3)
	return mi
func _make_circle() -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh("circle", func() -> Mesh:
		var plane := PlaneMesh.new()
		plane.size = Vector2(1.7, 1.7)
		return plane)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = _get_circle_texture()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
## Tiles of an area light up while the spell charges. Returns the quads so the caller can clear them.
func _telegraph(cells: Array[Vector2i], color: Color, time: float) -> Array[MeshInstance3D]:
	var quads: Array[MeshInstance3D] = []
	for c in cells:
		var q := _tile_quad(c, Color(color.r, color.g, color.b, 0.0))
		var mat := q.material_override as StandardMaterial3D
		var t := _tween()
		t.tween_property(mat, "albedo_color:a", 0.6, time).set_trans(Tween.TRANS_SINE)
		quads.append(q)
	return quads
func _flash_tile(cell: Vector2i, color: Color, time: float, peak: float = 0.55) -> void:
	if battle == null or not battle.grid.has_tile(cell):
		return
	var q := _tile_quad(cell, Color(color.r, color.g, color.b, 0.0))
	var mat := q.material_override as StandardMaterial3D
	var t := _tween()
	t.tween_property(mat, "albedo_color:a", peak, time * 0.25)
	t.tween_property(mat, "albedo_color:a", 0.0, time * 0.75)
	t.finished.connect(_give.bind(&"quad", q))
func _tile_quad(cell: Vector2i, color: Color) -> MeshInstance3D:
	var q := _take(&"quad", _make_tile_quad) as MeshInstance3D
	(q.material_override as StandardMaterial3D).albedo_color = color
	q.position = stage.cell_top(cell) + Vector3(0.0, TILE_FX_LIFT, 0.0)
	return q
func _make_tile_quad() -> Node3D:
	var mat := StandardMaterial3D.new()   # owned: its alpha is faded per quad
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var q := MeshInstance3D.new()
	q.mesh = _tile_mesh
	q.material_override = mat
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return q
## Floating number / word that pops, rises and fades. `desc`: {"text", "color", "size"}.
func _float_text(pos: Vector3, desc: Dictionary) -> void:
	var l := _take(&"text", _make_float_text) as Label3D
	l.text = str(desc["text"])
	l.pixel_size = 0.0085 * float(desc["size"])
	l.modulate = desc["color"]
	l.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	l.position = pos + Vector3(randf_range(-0.12, 0.12), 0.35, 0.0)
	l.scale = Vector3.ONE * 0.4
	var t := _tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y + 0.9, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "scale", Vector3.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.25).set_delay(0.55)
	t.tween_property(l, "outline_modulate:a", 0.0, 0.25).set_delay(0.55)
	t.finished.connect(_give.bind(&"text", l))
func _make_float_text() -> Node3D:
	var l := Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 64
	l.outline_size = 16
	l.render_priority = 10
	l.outline_render_priority = 9
	return l
## Fades `node` out, then returns it to the pool under `kind` (&"circle" or &"quad").
func _fade_out_free(node: MeshInstance3D, time: float, kind: StringName) -> void:
	if not is_instance_valid(node):
		return
	var mat := node.material_override as StandardMaterial3D
	var t := _tween()
	t.tween_property(mat, "albedo_color:a", 0.0, time)
	t.finished.connect(_give.bind(kind, node))
## Shared, never modified after creation (effects that fade their own colour own a material instead).
func _glow_material(color: Color, vertex_color: bool) -> StandardMaterial3D:
	var key := "%s|%s" % [color.to_html(true), vertex_color]
	if _glow_mats.has(key):
		return _glow_mats[key]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.vertex_color_use_as_albedo = vertex_color
	if vertex_color:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glow_mats[key] = mat
	return mat
func _fade_ramp(color: Color) -> Gradient:
	if _ramps.has(color):
		return _ramps[color]
	var g := Gradient.new()
	g.set_color(0, color)
	g.set_color(1, Color(color.r, color.g, color.b, 0.0))
	_ramps[color] = g
	return g
func _get_slash_texture() -> ImageTexture:
	if _slash_tex != null:
		return _slash_tex
	var n := 48
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in n:
		for y in n:
			# Streak along x + y = n, tapered at both ends.
			var along := (float(x) - 6.0) / 36.0
			if along < 0.0 or along > 1.0:
				continue
			var d := absf(float(x + y) - float(n)) * 0.7071
			var half_width := 2.6 * sin(PI * along)
			var a := clampf(1.0 - d / maxf(half_width, 0.01), 0.0, 1.0)
			if a > 0.0:
				img.set_pixel(x, y, Color(1, 1, 1, a))
	_slash_tex = ImageTexture.create_from_image(img)
	return _slash_tex
func _get_circle_texture() -> ImageTexture:
	if _circle_tex != null:
		return _circle_tex
	var n := 64
	var c := (n - 1) * 0.5
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in n:
		for y in n:
			var v := Vector2(x - c, y - c)
			var r := v.length() / c
			var on := (r > 0.9 and r < 0.97) or (r > 0.58 and r < 0.64)
			# Eight rune ticks between the rings.
			var ang := fposmod(v.angle(), TAU / 8.0)
			if r > 0.64 and r < 0.9 and (ang < 0.06 or ang > TAU / 8.0 - 0.06):
				on = true
			if on:
				img.set_pixel(x, y, Color.WHITE)
	_circle_tex = ImageTexture.create_from_image(img)
	return _circle_tex
# =============================================================================
# Toast (ability name at the top of the screen)
# =============================================================================
func _build_toast() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CombatToastLayer"
	layer.layer = 2
	add_child(layer)
	_toast_panel = PanelContainer.new()
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.modulate.a = 0.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.06, 0.1, 0.78)
	style.set_corner_radius_all(6)
	style.content_margin_left = 22.0
	style.content_margin_right = 22.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	_toast_panel.add_theme_stylebox_override("panel", style)
	layer.add_child(_toast_panel)
	_toast_label = Label.new()
	_toast_label.add_theme_font_size_override("font_size", 30)
	_toast_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_toast_label.add_theme_constant_override("outline_size", 6)
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_child(_toast_label)
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast_panel.offset_top = 150.0
func _show_toast(text: String) -> void:
	if not show_toast:
		return
	_toast_label.text = text
	_toast_panel.reset_size()
	_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_top = 150.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = _tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 1.0, TOAST_FADE)
func _hide_toast() -> void:
	if _toast_panel == null or _toast_panel.modulate.a <= 0.0:
		return
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = _tween()
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, TOAST_FADE)
# =============================================================================
# Time: speed, waits, hit-stop
# =============================================================================
func _spd() -> float:
	var s := maxf(speed, 0.05)
	if Input.is_key_pressed(KEY_SPACE):
		s *= fast_forward_mult
	return s
func _tween() -> Tween:
	var t := create_tween()
	t.set_speed_scale(_spd())
	return t
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds / _spd()).timeout
## Freezes (or crawls) the whole game for `real_seconds` of wall-clock time. Stackable.
func _hit_stop(real_seconds: float, time_scale: float) -> void:
	if not hit_stop_enabled or real_seconds <= 0.0:
		return
	_stop_count += 1
	Engine.time_scale = minf(Engine.time_scale, time_scale)
	await get_tree().create_timer(real_seconds / _spd(), true, false, true).timeout
	_stop_count -= 1
	if _stop_count <= 0:
		_stop_count = 0
		Engine.time_scale = 1.0
# =============================================================================
# Small geometry helpers
# =============================================================================
func _flat_dir(a: Vector3, b: Vector3) -> Vector3:
	var d := b - a
	d.y = 0.0
	return d.normalized() if d.length() > 0.001 else Vector3.ZERO
func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(b.x - a.x, b.z - a.z).length()
func _side_of(a: Vector3, b: Vector3) -> Vector3:
	var side := _flat_dir(a, b).cross(Vector3.UP)
	return side if side.length() > 0.01 else Vector3.RIGHT
func _area_cells(center: Vector2i, radius: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in battle.grid.heights.keys():
		if Grid.distance(c, center) <= radius:
			out.append(c)
	return out
```

=== scripts/battle/combat_tuning.gd ===
```gdscript
extends RefCounted
## Every balance number for the Dual-Pool Ablative Defense / Threshold / Cascading Status system.
## Change numbers here only; unit.gd contains no magic values.
## Hits feed an impact pool (after the armor/barrier resist). One stack is earned per full
## THRESHOLD_FRACTION of max Core Health in the pool. Leftover progress below one threshold stays
## across hits, but is wiped when that unit starts its turn.
const THRESHOLD_FRACTION := 0.12
## Float safety margin so 3.0 / 3.0000000000000004 still counts as one full threshold.
const THRESHOLD_EPSILON := 0.000001
const MAX_STACKS := 7
## While the defender still has Physical Armor (physical hits) or Magic Barrier (magic hits) when the
## hit lands, this fraction of the damage is NOT counted toward Armor Shred / Fracture.
## 0.30 = 30% resist. Damage to the pools and Core Health is unaffected.
const IMPACT_RESIST_WHILE_DEFENDED := 0.30
# --- Hit chance / Advantage ---------------------------------------------------
## Hit chance is accuracy, not armor penetration: Ability.accuracy + DEX mod * ACCURACY_PER_DEX, in percent.
## A miss deals 0 damage and adds 0 Armor Shred / Fracture. Armor never changes hit chance.
const ACCURACY_PER_DEX := 2
const HIT_CHANCE_MIN := 5
const HIT_CHANCE_MAX := 95
## A hit whose d100 is at or under this is a critical hit (doubles the dice).
const CRIT_ROLL := 5
## Statuses read by Rules.get_roll_mode. Set them with Unit.statuses[id] = turns.
const STATUS_EXPOSED := &"exposed"
const STATUS_RESTRAINED := &"restrained"
const STATUS_OBSCURED := &"obscured"
## Attacking a target with any of these = Advantage. stun / silence come from Overload.
const ADV_VS_STATUSES: Array[StringName] = [&"exposed", &"stun", &"silence"]
# --- Skill slots ------------------------------------------------------------
## Learned skills and spells a unit can hold at once. UnitData.skill_slots overrides it per unit.
const DEFAULT_SKILL_SLOTS := 4
# --- Skills -----------------------------------------------------------------
## Statuses used by skills. exposed / restrained are read by Rules.get_roll_mode; wet is read by SkillDef.vs_status.
const STATUS_WET := &"wet"
# --- Scaling grades ---------------------------------------------------------
## Flat damage per point of stat mod, by Ability.Grade (index 0 = NONE). Damage bonus = floor(mod * this).
const GRADE_MULTIPLIER: Array[float] = [0.0, 0.25, 0.5, 0.75, 1.0, 1.5, 2.0]
const GRADE_LETTERS: Array[String] = ["-", "E", "D", "C", "B", "A", "S"]
static func grade_multiplier(grade: int) -> float:
	return GRADE_MULTIPLIER[clampi(grade, 0, GRADE_MULTIPLIER.size() - 1)]
static func grade_letter(grade: int) -> String:
	return GRADE_LETTERS[clampi(grade, 0, GRADE_LETTERS.size() - 1)]
# --- Stat effects (only positive mods count; a negative mod is the same as 0) ---
## STR (attacker): Shred bonus. Physical impact the hit feeds Armor Shred is x(1 + mod * this).
const SHRED_PER_STR := 0.10
## DEX (attacker): Pierce. This fraction of physical damage skips Physical Armor and hits Core Health.
const PIERCE_PER_DEX := 0.05
## INT (attacker): Magic Pen. This fraction of magical damage skips Magic Barrier and hits Core Health.
const MAGIC_PEN_PER_INT := 0.05
## Pierce and Magic Pen never exceed this fraction.
const PEN_MAX := 0.5
## WIS (defender): Resolve. Impact taken (both pools) is x(1 - mod * this), so stacks build slower.
const RESOLVE_PER_WIS := 0.05
const RESOLVE_MAX := 0.5
## CON (defender): Fracture bonus. The magical impact needed per Fracture stack is x(1 + mod * this).
const FRACTURE_THRESHOLD_PER_CON := 0.08
const FRACTURE_THRESHOLD_BONUS_MAX := 0.5
# --- Action Points ----------------------------------------------------------
## Every weapon attack and spell costs AP. Spells can be cast at Tier 1 (Base), 2 or 3 by paying a
## surcharge, so the tier is a per-cast choice, not something a unit "learns".
## All values are multiples of 0.5, which floats store exactly, so sums never drift.
const AP_MAX := 8.0
## AP recovered at the start of each unit's own turn (capped at AP_MAX).
const AP_REGEN := 2.0
## Default cost of any weapon attack or spell at Base tier. An Ability can override it with ap_cost.
const AP_ATTACK_COST := 1.5
const AP_TIER2_SURCHARGE := 1.5
const AP_TIER3_SURCHARGE := 3.5
## Extra AP a spell costs when cast at `tier` (1 = Base = no surcharge).
static func tier_surcharge(tier: int) -> float:
	match tier:
		2:
			return AP_TIER2_SURCHARGE
		3:
			return AP_TIER3_SURCHARGE
	return 0.0
## Stacks needed (and consumed) for Tier 3 Overload.
const OVERLOAD_STACK_COST := 5
## Armor Shred / Fracture stacks needed for Tier 2 Breach (stacks are not consumed).
const BREACH_STACK_REQUIREMENT := 3
## OFF = TakeDamage follows the spec exactly (ablative -> accumulate -> stacks) and resistance only
## exists as the thing Disrupt lowers. ON = damage is first scaled by (1 - resistance).
const APPLY_RESISTANCE_IN_TAKE_DAMAGE := false
## Resistance is a fraction: damage taken = amount * (1 - resistance).
const RESISTANCE_MAX := 0.9
const RESISTANCE_MIN := -0.5
## Tier 1 Disrupt: how much the OTHER resistance drops (physical status -> magic_resistance).
const DISRUPT_RESISTANCE_REDUCTION := 0.10
## Placeholder effect ids and durations (in turns). Nothing reads these yet except
## Unit.statuses; hook your stun / movement-cripple behavior to those ids.
const EFFECT_OVERLOAD := {0: &"stun", 1: &"silence"}          # keyed by StatusCategory
const EFFECT_BREACH := {0: &"movement_cripple", 1: &"cast_cripple"}
const OVERLOAD_TURNS := 1
const BREACH_TURNS := 2
```

=== scripts/battle/grid.gd ===
```gdscript
extends RefCounted
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
var heights: Dictionary = {}  # Vector2i -> int
var walls: Dictionary = {}    # Vector2i -> true
## Prop layers (see grid_prop.gd). Each maps cell -> prop id, so one prop can be removed later.
var blocked: Dictionary = {}       # nobody can stand on or walk through it
var solid: Dictionary = {}         # stops projectiles (line of effect)
var untargetable: Dictionary = {}  # cannot be aimed at
func set_tile(cell: Vector2i, height: int, wall: bool = false) -> void:
	heights[cell] = height
	if wall:
		walls[cell] = true
func has_tile(cell: Vector2i) -> bool:
	return heights.has(cell)
func height_at(cell: Vector2i) -> int:
	return int(heights.get(cell, 0))
func is_walkable(cell: Vector2i) -> bool:
	return heights.has(cell) and not walls.has(cell) and not blocked.has(cell)
## Open for projectiles: bolts, arcs and drawn paths travel through these (spell_geometry.is_open).
func is_open(cell: Vector2i) -> bool:
	return heights.has(cell) and not walls.has(cell) and not solid.has(cell)
## A tile the range / area highlights should paint. Props that block walking still count.
func is_aim_tile(cell: Vector2i) -> bool:
	return heights.has(cell) and not walls.has(cell) and not untargetable.has(cell)
## May a tile / charged / area spell be centred here? (Walls stay aimable, as before.)
func can_aim_at(cell: Vector2i) -> bool:
	return heights.has(cell) and not untargetable.has(cell)
func add_prop(id: int, cells: Array, blocks_move: bool, blocks_shots: bool, targetable: bool) -> void:
	for c: Vector2i in cells:
		if blocks_move:
			blocked[c] = id
		if blocks_shots:
			solid[c] = id
		if not targetable:
			untargetable[c] = id
func remove_prop(id: int) -> void:
	for layer: Dictionary in [blocked, solid, untargetable]:
		for c: Vector2i in layer.keys():
			if layer[c] == id:
				layer.erase(c)
static func distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)
## BFS. Every tile costs 1. A step needs |height diff| <= jump.
## `blocked` holds cells occupied by units. Returns {"dist": cell->cost, "prev": cell->cell}.
func reach(start: Vector2i, move_pool: int, jump: int, blocked: Dictionary) -> Dictionary:
	var dist: Dictionary = {start: 0}
	var prev: Dictionary = {}
	var queue: Array[Vector2i] = [start]
	var head := 0
	while head < queue.size():
		var cur: Vector2i = queue[head]
		head += 1
		var d: int = dist[cur]
		if d >= move_pool:
			continue
		for dir: Vector2i in DIRS:
			var nxt: Vector2i = cur + dir
			if dist.has(nxt) or not is_walkable(nxt) or blocked.has(nxt):
				continue
			if absi(height_at(nxt) - height_at(cur)) > jump:
				continue
			dist[nxt] = d + 1
			prev[nxt] = cur
			queue.append(nxt)
	return {"dist": dist, "prev": prev}
func path_to(prev: Dictionary, start: Vector2i, goal: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var cur: Vector2i = goal
	while cur != start:
		path.push_front(cur)
		cur = prev[cur]
	return path
```

=== scripts/battle/grid_prop.gd ===
```gdscript
@tool
class_name GridProp
extends Node3D
## Authoring node: says which grid cells an imported model (FBX, etc.) occupies, and how.
##
## Usage (map scene, directly under the scene root, like any other prop):
##   1. Add a GridProp node. Its position is the prop's ORIGIN CELL: keep x / z on whole numbers.
##   2. Drop the FBX in as a child of the GridProp and move / scale it until it looks right.
##      (Or attach this script to the FBX instance itself; both work.)
##   3. Press "Auto-fit footprint", then add / remove cells by hand in `footprint`.
##      Coloured quads in the editor show the occupied cells.
##   4. Rotate the GridProp in 90 degree steps on Y; the footprint rotates with it.
##
## Offsets are in the prop's own space: x = columns, y = rows (grid y is world z). (0, 0) is the
## origin cell. A 2x1 table with its origin on the left cell is [(0, 0), (1, 0)].
##
## MapLoader reads this node through duck typing (world_cells() / prop_rules()), not through the
## class name, so the battle scene never depends on the editor's global class cache.
## What the prop does to the battle once it is placed.
enum Kind {
	SOLID,  ## Building, tree, wall: blocks walking AND projectiles (bolts, arcs, drawn paths).
	SEMI,   ## Table, crate, fence: blocks walking, projectiles fly over it.
	DECOR,  ## Grass, path stones, flags: purely visual. The footprint is ignored.
}
@export var kind: Kind = Kind.SOLID:
	set(v):
		kind = v
		_refresh_gizmo()
## Occupied cells, as offsets from the origin cell, before rotation.
@export var footprint: Array[Vector2i] = [Vector2i.ZERO]:
	set(v):
		footprint = v
		_refresh_gizmo()
## When false, spells and attacks cannot be aimed at these cells (a cliff face, a big building you
## do not want to be a fireball target). Spread spells that only need "a tile exists" still hit them
## if the blast reaches them from a neighbouring cell.
@export var targetable := true
@export_group("Auto-fit")
## A cell joins the footprint when the model covers at least this fraction of it.
@export_range(0.05, 1.0, 0.05) var fit_threshold := 0.3
@export_tool_button("Auto-fit footprint") var fit_action = auto_fit
const FIT_STEP := 0.1  # auto-fit sample spacing, in world units
func _ready() -> void:
	set_notify_transform(Engine.is_editor_hint())
	_refresh_gizmo()
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		update_configuration_warnings()
# --- What the battle reads ---------------------------------------------------
func blocks_movement() -> bool:
	return kind != Kind.DECOR
func blocks_projectiles() -> bool:
	return kind == Kind.SOLID
## Every grid cell the prop covers: origin cell + footprint rotated by the node's yaw.
## Works while the node is outside the scene tree (MapLoader instantiates map scenes headless).
func world_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var origin := Vector2i(roundi(position.x), roundi(position.z))
	var basis := transform.basis.orthonormalized()
	for off: Vector2i in footprint:
		var v := basis * Vector3(off.x, 0.0, off.y)
		var c := origin + Vector2i(roundi(v.x), roundi(v.z))
		if not out.has(c):
			out.append(c)
	return out
## One plain-data record for MapLoader / Grid. Nothing in it points back at the node.
func prop_rules() -> Dictionary:
	return {
		"name": String(name),
		"cells": world_cells() if kind != Kind.DECOR else ([] as Array[Vector2i]),
		"blocks_movement": blocks_movement(),
		"blocks_projectiles": blocks_projectiles(),
		"targetable": targetable,
	}
# --- Auto-fit ------------------------------------------------------------------
## Fills `footprint` from the model's actual triangles, not its bounding box, so stray helper
## geometry and thin guy-ropes do not inflate it. The triangles are flattened onto the ground plane
## and sampled every FIT_STEP units; a cell joins the footprint when the model covers at least
## `fit_threshold` of it. Vertical walls count too (their edges are sampled).
func auto_fit() -> void:
	var meshes := _mesh_instances(self)
	if meshes.is_empty():
		push_warning("GridProp '%s': no MeshInstance3D found to fit" % name)
		return
	var samples: Dictionary = {}  # Vector2i sample index -> true (deduped: overlapping faces count once)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for mi: MeshInstance3D in meshes:
		var t := _relative_transform(mi)
		var faces := mi.mesh.get_faces()
		var i := 0
		while i + 2 < faces.size():
			var a3 := t * faces[i]
			var b3 := t * faces[i + 1]
			var c3 := t * faces[i + 2]
			i += 3
			var a := Vector2(a3.x, a3.z)
			var b := Vector2(b3.x, b3.z)
			var c := Vector2(c3.x, c3.z)
			for v: Vector2 in [a, b, c]:
				lo = lo.min(v)
				hi = hi.max(v)
			_sample_edge(samples, a, b)
			_sample_edge(samples, b, c)
			_sample_edge(samples, c, a)
			_sample_triangle(samples, a, b, c)
	if samples.is_empty():
		push_warning("GridProp '%s': the meshes have no faces to fit" % name)
		return
	var per_cell := roundi(1.0 / FIT_STEP)
	var counts: Dictionary = {}  # Vector2i cell -> sample count
	for k: Vector2i in samples.keys():
		var cell := Vector2i(roundi((k.x + 0.5) * FIT_STEP), roundi((k.y + 0.5) * FIT_STEP))
		counts[cell] = int(counts.get(cell, 0)) + 1
	var out: Array[Vector2i] = []
	for cell: Vector2i in counts.keys():
		if float(counts[cell]) / float(per_cell * per_cell) >= fit_threshold:
			out.append(cell)
	out.sort_custom(func(l: Vector2i, r: Vector2i) -> bool: return l.y < r.y or (l.y == r.y and l.x < r.x))
	if out.is_empty():
		out.append(Vector2i.ZERO)
	footprint = out
	print("GridProp '%s': fitted %d cell(s); model spans %.2f x %.2f units" % [name, out.size(), hi.x - lo.x, hi.y - lo.y])
	if hi.x - lo.x > 12.0 or hi.y - lo.y > 12.0:
		push_warning("GridProp '%s': the model is over 12 cells wide. Check the FBX import scale." % name)
	if Engine.is_editor_hint():
		var ei: Object = Engine.get_singleton(&"EditorInterface")
		if ei != null:
			ei.call(&"mark_scene_as_unsaved")
func _mark_sample(samples: Dictionary, p: Vector2) -> void:
	samples[Vector2i(floori(p.x / FIT_STEP), floori(p.y / FIT_STEP))] = true
func _sample_edge(samples: Dictionary, a: Vector2, b: Vector2) -> void:
	var steps := maxi(1, ceili(a.distance_to(b) / (FIT_STEP * 0.5)))
	for s in steps + 1:
		_mark_sample(samples, a.lerp(b, float(s) / float(steps)))
func _sample_triangle(samples: Dictionary, a: Vector2, b: Vector2, c: Vector2) -> void:
	var area := (b - a).cross(c - a)
	if absf(area) < 0.0001:
		return  # edge-on (a vertical wall): its edges were already sampled
	var lo := a.min(b).min(c)
	var hi := a.max(b).max(c)
	var x0 := floori(lo.x / FIT_STEP)
	var x1 := floori(hi.x / FIT_STEP)
	var y0 := floori(lo.y / FIT_STEP)
	var y1 := floori(hi.y / FIT_STEP)
	for sx in range(x0, x1 + 1):
		for sy in range(y0, y1 + 1):
			var p := Vector2((sx + 0.5) * FIT_STEP, (sy + 0.5) * FIT_STEP)
			var w0 := (b - a).cross(p - a)
			var w1 := (c - b).cross(p - b)
			var w2 := (a - c).cross(p - c)
			if (w0 >= 0.0 and w1 >= 0.0 and w2 >= 0.0) or (w0 <= 0.0 and w1 <= 0.0 and w2 <= 0.0):
				samples[Vector2i(sx, sy)] = true
func _mesh_instances(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and not String(n.name).begins_with("_Footprint"):
		out.append(n)
	for child in n.get_children():
		out.append_array(_mesh_instances(child))
	return out
## Transform of `n` expressed in this node's local space.
func _relative_transform(n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != self:
		if cur is Node3D:
			t = (cur as Node3D).transform * t
		cur = cur.get_parent()
	return t
# --- Editor feedback -----------------------------------------------------------
func _get_configuration_warnings() -> PackedStringArray:
	var w := PackedStringArray()
	if absf(position.x - roundf(position.x)) > 0.01 or absf(position.z - roundf(position.z)) > 0.01:
		w.append("Position x / z should be whole numbers: it is the origin cell. Move the model child instead.")
	var yaw := fposmod(rotation_degrees.y, 90.0)
	if yaw > 0.5 and yaw < 89.5:
		w.append("Rotate in 90 degree steps on Y, or the footprint will not line up with the grid.")
	if absf(rotation_degrees.x) > 0.5 or absf(rotation_degrees.z) > 0.5:
		w.append("Only a Y rotation is used for the footprint.")
	if kind != Kind.DECOR and footprint.is_empty():
		w.append("Footprint is empty: this prop blocks nothing.")
	if scene_file_path.is_empty() and _mesh_instances(self).is_empty():
		w.append("Add the model (FBX) as a child so there is something to see and to fit.")
	return w
## The footprint is drawn by the MapPreview node now; this only keeps the warnings current.
func _refresh_gizmo() -> void:
	if Engine.is_editor_hint() and is_inside_tree():
		update_configuration_warnings()
```

=== scripts/battle/map_loader.gd ===
```gdscript
extends RefCounted
## Loads a predefined map scene and converts it to a MapResult. No rendering; runs headless.
##
## Map scenes live at res://scenes/maps/<biome>/<size>/<name>.tscn and contain:
##   Tiles         GridMap  cell (x, 0, z) -> Vector2i(x, z). Item 0-3 = tile of that height, 4 = wall.
##                          An absent cell is a hole. Cell centering is off, so tiles sit on integers.
##   PlayerStarts  Node3D   Marker3D children; x / z give the cell.
##   EnemyStarts   Node3D   Marker3D children; x / z give the cell.
##
## Randomness (all from the passed RNG): which scene in the folder, how many enemies, and which
## enemy markers are used. Enemy TYPES are never random: the biome's ordered roster decides.
const BiomeData = preload("res://scripts/battle/biome_data.gd")
const MAPS_ROOT := "res://scenes/maps"
const WALL_ITEM := 4
class MapResult:
	var valid := false
	var width := 0
	var height := 0
	## Legend: '0'-'3' height, '#' wall, '.' hole, 'P' / 'E' start tiles.
	var rows: Array[String] = []
	var player_cells: Array[Vector2i] = []
	## Row-major (y, then x): the same order battle_view scans 'E' tiles.
	var enemy_cells: Array[Vector2i] = []
	## Parallel to enemy_cells. UnitData resources.
	var enemy_units: Array[Resource] = []
	## P/E cell -> tile height to paint.
	var start_heights: Dictionary = {}
	## Decoration placed in the map scene (FBX instances, etc.): [{scene: PackedScene, xform: Transform3D}].
	## Anything under the scene root that isn't Tiles / PlayerStarts / EnemyStarts counts as a prop.
	var props: Array[Dictionary] = []
	## Grid rules from GridProp nodes: [{id, name, cells, blocks_movement, blocks_projectiles, targetable}].
	## battle_view feeds these to Grid.add_prop. Plain data only: the map scene is freed after loading.
	var grid_props: Array[Dictionary] = []
	var scene_path := ""
	var size_name := ""
## Sorted scene paths for one biome + size folder. Empty when the folder is missing or empty.
static func list_maps(biome_name: String, size_name: String) -> Array[String]:
	var dir := "%s/%s/%s" % [MAPS_ROOT, biome_name, size_name]
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		# Exported builds list scenes as <name>.tscn.remap.
		var file := f.trim_suffix(".remap")
		if file.ends_with(".tscn"):
			out.append("%s/%s" % [dir, file])
	out.sort()
	return out
## Picks one scene in the biome + size folder and converts it.
static func load_map(biome_name: String, size_name: String, biome: BiomeData, rng: RandomNumberGenerator, player_count: int) -> MapResult:
	var paths := list_maps(biome_name, size_name)
	if paths.is_empty():
		push_error("map_loader: no map scenes in %s/%s/%s" % [MAPS_ROOT, biome_name, size_name])
		var empty := MapResult.new()
		empty.size_name = size_name
		return empty
	var path: String = paths[rng.randi_range(0, paths.size() - 1)]
	var r := build(path, biome, rng, player_count)
	r.size_name = size_name
	return r
## Converts one map scene. Returns valid = false (after push_error) on any authoring problem.
static func build(path: String, biome: BiomeData, rng: RandomNumberGenerator, player_count: int) -> MapResult:
	var r := MapResult.new()
	r.scene_path = path
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("map_loader: cannot load %s" % path)
		return r
	var root := packed.instantiate()
	var tiles := root.get_node_or_null("Tiles") as GridMap
	var p_group := root.get_node_or_null("PlayerStarts")
	var e_group := root.get_node_or_null("EnemyStarts")
	if tiles == null or p_group == null or e_group == null:
		push_error("map_loader: %s needs Tiles (GridMap), PlayerStarts and EnemyStarts" % path)
		root.free()
		return r
	# Tiles -> heights / walls.
	var heights: Dictionary = {}  # Vector2i -> int 0-3
	var walls: Dictionary = {}    # Vector2i -> true
	var width := 0
	var height := 0
	for c: Vector3i in tiles.get_used_cells():
		var cell := Vector2i(c.x, c.z)
		var item := tiles.get_cell_item(c)
		if c.y != 0 or c.x < 0 or c.z < 0 or item < 0 or item > WALL_ITEM:
			push_error("map_loader: %s has a bad tile at %s (item %d)" % [path, str(c), item])
			root.free()
			return r
		if item == WALL_ITEM:
			walls[cell] = true
		else:
			heights[cell] = item
		width = maxi(width, c.x + 1)
		height = maxi(height, c.z + 1)
	var p_cells := _marker_cells(p_group)
	var e_cells := _marker_cells(e_group)
	var props := _collect_props(root)
	var grid_props := _collect_grid_props(root)
	root.free()
	# Markers must stand on open tiles and not overlap.
	var seen: Dictionary = {}
	for cell in p_cells + e_cells:
		if not heights.has(cell) or seen.has(cell):
			push_error("map_loader: %s has a start marker at %s that is on a wall, a hole or another marker" % [path, str(cell)])
			return r
		seen[cell] = true
	# Props that block walking: nobody may start inside one, and two of them should not share a cell.
	var prop_blocked: Dictionary = {}  # Vector2i -> prop name
	for rec: Dictionary in grid_props:
		if not rec["blocks_movement"]:
			continue
		for c: Vector2i in rec["cells"]:
			if seen.has(c):
				push_error("map_loader: %s has a start marker at %s inside prop '%s'" % [path, str(c), rec["name"]])
				return r
			if prop_blocked.has(c):
				push_warning("map_loader: %s: props '%s' and '%s' overlap at %s" % [path, prop_blocked[c], rec["name"], str(c)])
			prop_blocked[c] = rec["name"]
	if p_cells.size() < player_count or player_count < 1:
		push_error("map_loader: %s has %d player markers, needs %d" % [path, p_cells.size(), player_count])
		return r
	# Enemies: N random in the biome's range, clamped; types are the roster prefix.
	var n := rng.randi_range(biome.enemy_count_min, maxi(biome.enemy_count_min, biome.enemy_count_max))
	n = mini(n, mini(biome.enemy_roster.size(), e_cells.size()))
	if n < 1:
		push_error("map_loader: %s gives no enemies (roster %d, markers %d)" % [path, biome.enemy_roster.size(), e_cells.size()])
		return r
	var pool: Array[Vector2i] = []
	pool.assign(e_cells)
	var placed: Array[Dictionary] = []
	for i in n:
		var j := rng.randi_range(0, pool.size() - 1)
		placed.append({"cell": pool[j], "unit": biome.enemy_roster[i]})
		pool.remove_at(j)
	placed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ca: Vector2i = a["cell"]
		var cb: Vector2i = b["cell"]
		return ca.y < cb.y or (ca.y == cb.y and ca.x < cb.x))
	for i in player_count:
		r.player_cells.append(p_cells[i])
	for p in placed:
		r.enemy_cells.append(p["cell"])
		r.enemy_units.append(p["unit"])
	for c in r.player_cells + r.enemy_cells:
		r.start_heights[c] = heights[c]
	r.props = props
	r.grid_props = grid_props
	r.width = width
	r.height = height
	r.rows = _rows(width, height, heights, walls, r)
	r.valid = true
	return r
## Instanced scenes (e.g. an imported .fbx) directly under the map root -> prop records, so the stage
## can re-create them. The map scene itself is freed after loading and never shown.
## A GridProp wrapper (scripts/battle/grid_prop.gd) contributes the scenes instanced inside it, each
## with the wrapper's transform folded in; if the wrapper is itself an instanced scene, that counts too.
static func _collect_props(root: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for child in root.get_children():
		if child.name in [&"Tiles", &"PlayerStarts", &"EnemyStarts"]:
			continue
		var n3 := child as Node3D
		if n3 == null:
			continue
		if _is_grid_prop(n3):
			_add_prop_record(out, n3, n3.transform)
			for kid in n3.get_children():
				var s3 := kid as Node3D
				if s3 != null:
					_add_prop_record(out, s3, n3.transform * s3.transform)
		else:
			_add_prop_record(out, n3, n3.transform)
	return out
static func _add_prop_record(out: Array[Dictionary], node: Node3D, xform: Transform3D) -> void:
	if node.scene_file_path.is_empty():
		return
	var packed := load(node.scene_file_path) as PackedScene
	if packed != null:
		out.append({"scene": packed, "xform": xform})
## Duck-typed on purpose: the battle never depends on the editor's global class cache.
static func _is_grid_prop(n: Node) -> bool:
	return n.has_method(&"prop_rules") and n.has_method(&"world_cells")
## GridProp nodes under the map root -> plain-data grid rules, numbered in scene order.
static func _collect_grid_props(root: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for child in root.get_children():
		if not _is_grid_prop(child):
			continue
		var rec: Dictionary = child.call(&"prop_rules")
		rec["id"] = out.size()
		out.append(rec)
	return out
## Marker3D children -> cells. Markers sit on integer x / z because tiles do.
static func _marker_cells(group: Node) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for child in group.get_children():
		var m := child as Marker3D
		if m != null:
			out.append(Vector2i(roundi(m.position.x), roundi(m.position.z)))
	return out
static func _rows(width: int, height: int, heights: Dictionary, walls: Dictionary, r: MapResult) -> Array[String]:
	var p: Dictionary = {}
	for c in r.player_cells:
		p[c] = true
	var e: Dictionary = {}
	for c in r.enemy_cells:
		e[c] = true
	var rows: Array[String] = []
	for y in height:
		var line := ""
		for x in width:
			var cell := Vector2i(x, y)
			if walls.has(cell):
				line += "#"
			elif not heights.has(cell):
				line += "."
			elif p.has(cell):
				line += "P"
			elif e.has(cell):
				line += "E"
			else:
				line += str(int(heights[cell]))
		rows.append(line)
	return rows
```

=== scripts/battle/ps1_post.gd ===
```gdscript
extends CanvasLayer
## PS1 render look for the 3D view: low internal resolution, hard pixel edges (no anti-aliasing),
## 15-bit colour with ordered dithering. See shaders/ps1_post.gdshader for what each knob does.
##
## World pass: layer 0, above the 3D world and the tilt-shift (layer -1), below the HUD (layer 1+).
## HUD pass: a second instance on a high layer, so it covers the HUD and toast too.
## Order matters: the blur has to happen BEFORE the pixelation, otherwise it would smear the chunky
## pixels back together.
const SHADER := preload("res://shaders/ps1_post.gdshader")
## Vertical resolution of the look. 270 = 1080p / 4, which is about one screen pixel block per
## terrain texel at the default zoom. Lower = chunkier (240 is the PS1's own).
@export_range(120.0, 540.0, 1.0) var virtual_height := 270.0:
	set(value):
		virtual_height = value
		_push("virtual_height", value)
## Steps per colour channel. 32 = PS1 15-bit colour. 16 or 8 for a harsher look.
@export_range(2.0, 64.0, 1.0) var color_levels := 32.0:
	set(value):
		color_levels = value
		_push("color_levels", value)
## 0 = plain posterize, 1 = PS1 amount of dither, 2 = rough.
@export_range(0.0, 2.0, 0.05) var dither_strength := 0.55:
	set(value):
		dither_strength = value
		_push("dither_strength", value)
## Colour grade (applied before the dither). Raise brightness if it looks dark.
@export_range(0.5, 2.0, 0.01) var brightness := 1.15:
	set(value):
		brightness = value
		_push("brightness", value)
@export_range(0.5, 2.0, 0.01) var contrast := 1.05:
	set(value):
		contrast = value
		_push("contrast", value)
@export_range(0.0, 2.0, 0.01) var saturation := 1.2:
	set(value):
		saturation = value
		_push("saturation", value)
## Turns the whole pass off (the F2 key in the battle does this) for an A/B look.
@export var enabled := true:
	set(value):
		enabled = value
		visible = value
var _material: ShaderMaterial
func _init() -> void:
	name = "PS1Post"
	layer = 0
func _ready() -> void:
	var rect := ColorRect.new()
	rect.name = "Pass"
	add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	rect.material = _material
	_push("virtual_height", virtual_height)
	_push("color_levels", color_levels)
	_push("dither_strength", dither_strength)
	_push("brightness", brightness)
	_push("contrast", contrast)
	_push("saturation", saturation)
	visible = enabled
func _push(param: String, value: float) -> void:
	if _material != null:
		_material.set_shader_parameter(param, value)
```

=== scripts/battle/rules.gd ===
```gdscript
extends RefCounted
## All dice and roll logic. Static, RNG passed in so tests can seed it.
const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
enum Mode { NORMAL, ADV, DIS }
static func mode_name(mode: int) -> String:
	match mode:
		Mode.ADV:
			return "Advantage"
		Mode.DIS:
			return "Disadvantage"
	return "Normal"
static func roll_d20(rng: RandomNumberGenerator, mode: int = Mode.NORMAL) -> int:
	var a := rng.randi_range(1, 20)
	if mode == Mode.NORMAL:
		return a
	var b := rng.randi_range(1, 20)
	return maxi(a, b) if mode == Mode.ADV else mini(a, b)
## "2d6" -> sum of two d6. Crit doubles the dice, not the bonus.
static func roll_dice(rng: RandomNumberGenerator, dice: String, double_dice: bool = false) -> int:
	if dice == "":
		return 0
	var parts := dice.to_lower().split("d")
	var count := parts[0].to_int()
	var sides := parts[1].to_int()
	if double_dice:
		count *= 2
	var total := 0
	for i in count:
		total += rng.randi_range(1, maxi(sides, 1))
	return total
## `attacker` adds the scaling bonus; null = none.
static func roll_damage(rng: RandomNumberGenerator, ability: Ability, double_dice: bool, attacker: Unit = null) -> int:
	return maxi(roll_dice(rng, ability.damage_dice, double_dice) + ability.damage_bonus + scaling_bonus(attacker, ability), 0)
## Flat damage from the ability's scaling grade: floor(max(stat mod, 0) * grade multiplier).
static func scaling_bonus(attacker: Unit, ability: Ability) -> int:
	if attacker == null or ability.scaling_grade == Ability.Grade.NONE:
		return 0
	return floori(maxi(attacker.mod(ability.stat), 0) * Tuning.grade_multiplier(ability.scaling_grade))
## Percent chance to land one strike: accuracy + DEX. Armor and resistances are not part of it.
static func hit_chance(attacker: Unit, ability: Ability) -> int:
	var raw := ability.accuracy + attacker.mod(Ability.Stat.DEX) * Tuning.ACCURACY_PER_DEX
	return clampi(raw, Tuning.HIT_CHANCE_MIN, Tuning.HIT_CHANCE_MAX)
## Chance after Advantage (two rolls, keep the success: 75 -> 94) or Disadvantage (keep the failure: 75 -> 56).
static func chance_with_mode(chance: int, mode: int) -> int:
	var p := chance / 100.0
	match mode:
		Mode.ADV:
			p = 1.0 - (1.0 - p) * (1.0 - p)
		Mode.DIS:
			p = p * p
	return roundi(p * 100.0)
## True when `attacker` stands behind or beside `defender` (not in the front half of its facing).
static func is_flanking(attacker: Unit, defender: Unit) -> bool:
	if defender.facing == Vector2i.ZERO:
		return false
	var v := attacker.cell - defender.cell
	return v.x * defender.facing.x + v.y * defender.facing.y <= 0
## The single place that decides advantage / disadvantage. Add new sources here only.
## Sources never stack; one of each cancels to NORMAL.
## ADV: target Exposed / Stunned / Silenced, flanking, restrained target, ranged from high ground.
## DIS: ranged while an enemy is adjacent, attacking uphill, target obscured (smoke / fog / foliage).
static func get_roll_mode(attacker: Unit, target: Unit, ability: Ability, all_units: Array) -> Mode:
	var adv := false
	var dis := false
	for id: StringName in Tuning.ADV_VS_STATUSES:
		if target.has_status(id):
			adv = true
	if target.has_status(Tuning.STATUS_RESTRAINED) or is_flanking(attacker, target):
		adv = true
	var diff := attacker.height - target.height
	if diff >= 1 and ability.range_tiles > 1:
		adv = true
	elif diff <= -1:
		dis = true
	if target.has_status(Tuning.STATUS_OBSCURED):
		dis = true
	if ability.range_tiles > 1:
		for u: Unit in all_units:
			if u.is_alive() and u.side != attacker.side and Grid.distance(u.cell, attacker.cell) == 1:
				dis = true
				break
	if adv and dis:
		return Mode.NORMAL
	if adv:
		return Mode.ADV
	if dis:
		return Mode.DIS
	return Mode.NORMAL
static func attack_roll(rng: RandomNumberGenerator, attacker: Unit, target: Unit, ability: Ability, mode: int) -> Dictionary:
	var roll := rng.randi_range(1, 100)
	if mode != Mode.NORMAL:
		var other := rng.randi_range(1, 100)
		# Hit = roll <= chance, so the lower die is the better one.
		roll = mini(roll, other) if mode == Mode.ADV else maxi(roll, other)
	return resolve_attack(rng, roll, attacker, target, ability)
## d100 <= hit chance hits. A miss rolls no damage. Roll <= CRIT_ROLL on a hit doubles the dice.
static func resolve_attack(rng: RandomNumberGenerator, roll: int, attacker: Unit, _target: Unit, ability: Ability) -> Dictionary:
	var chance := hit_chance(attacker, ability)
	var hit := roll <= chance
	var crit := hit and roll <= Tuning.CRIT_ROLL
	var damage := 0
	if hit:
		damage = roll_damage(rng, ability, crit, attacker)
	return {"roll": roll, "chance": chance, "hit": hit, "crit": crit, "damage": damage}
static func spell_dc(caster: Unit, ability: Ability) -> int:
	return 8 + caster.prof + caster.mod(ability.stat)
static func save_throw(rng: RandomNumberGenerator, caster: Unit, target: Unit, ability: Ability) -> Dictionary:
	return resolve_save(roll_d20(rng, Mode.NORMAL), caster, target, ability)
## d20 + stat mod + PROF >= DC.
static func resolve_save(d20: int, caster: Unit, target: Unit, ability: Ability) -> Dictionary:
	var dc := spell_dc(caster, ability)
	var total := d20 + target.mod(ability.save_stat) + target.prof
	return {"d20": d20, "total": total, "dc": dc, "success": total >= dc}
## Passed save halves (rounded down), failed save is full damage.
static func save_damage(base: int, success: bool) -> int:
	return base >> 1 if success else base
```

=== scripts/battle/stage_3d.gd ===
```gdscript
extends Node3D
## The 3D world only: terrain, unit sprites, highlights, camera rig, light, tilt-shift.
## No rules and no UI. battle_view.gd feeds it a Grid and Units and tells it what to show.
const Grid = preload("res://scripts/battle/grid.gd")
const TerrainTiles = preload("res://scripts/battle/terrain_tiles.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
# --- Coordinates -------------------------------------------------------------
const STEP := 0.5            # world units per height level (the one place this lives)
const WALL_LEVEL := 2        # walls are stored and drawn two levels high
const NO_CELL := Vector2i(-99, -99)
const BASE_DEPTH := STEP     # blocks reach this far below y = 0 so height-0 tiles have volume
# --- Terrain -----------------------------------------------------------------
## Block ids match GridMap items 0-4 in the map scenes. Which tile draws each one is decided in
## terrain_tiles.gd.
enum Block { H0, H1, H2, H3, WALL }
# --- Units -------------------------------------------------------------------
## One sprite pixel = one terrain texel (a 16 px tile is 1 world unit), so characters and ground share
## the same pixel density. Which character draws which unit is in unit_sprites.gd.
const PIXEL_SIZE := 1.0 / 16.0
const HOP_TIME := 0.09       # whole step, must stay <= 0.1 s
const HOP_HEIGHT := 0.12
## A hop never advances by more than this per rendered frame, so it always spans at least three frames. A long frame
## (clearing the blue tiles on the first step of a walk) used to swallow a whole hop and the unit skipped a tile.
const HOP_MAX_DT := HOP_TIME / 3.0
const ARRIVE_GRACE := 0.12   # after the last hop, how long before the unit goes back to its standing frame
const BLOB_SIZE := 0.8
const BLOB_LIFT := 0.015
const HIGHLIGHT_SIZE := 0.94
const HIGHLIGHT_LIFT := 0.01
# --- Camera ------------------------------------------------------------------
const CAM_FOV := 30.0
const CAM_PITCH := -40.0
const CAM_START_YAW := 45.0
const CAM_MIN_DIST := 12.0
const CAM_MAX_DIST := 60.0
const CAM_YAW_TIME := 0.18
const ZOOM_FACTOR := 0.9
const PIVOT_HEIGHT := 0.5
const CAM_FOCUS_MIN_DIST := 8.0   # combat push-in never gets closer than this
const SHAKE_REFERENCE_DIST := 30.0  # shake strengths are tuned at this distance and scale with it
const CAM_EDGE_MARGIN := 3.0   # tiles the camera centre may stay inside the map edge (0 = can reach the edge)
# --- PS1 look (3D world only; the UI sits on a higher layer and stays sharp) --
## The 3D picture is point-sampled down to this many rows, so every edge is a hard stair-step like a
## PS1 frame buffer. Lower = chunkier (180 very rough, 240 classic, 360 mild). 0 turns the look off.
const PS1_HEIGHT := 280.0
## Colour steps per channel (32 = the PS1's 15-bit colour). 256 = no banding.
const PS1_COLOR_LEVELS := 32.0
## 0..1 strength of the ordered dither that hides the banding (the PS1 dither pattern).
const PS1_DITHER := 0.6
## Unit sprites skip the PS1 filter and stay at full resolution. Needs a hidden second render of the
## scene (a flat white/black mask of the units); set false to filter everything again.
const PS1_UNITS_SHARP := true
## Shows the mask instead of the game, to check it lines up with the units (white = unit).
const PS1_DEBUG_MASK := false
## The mask is drawn on visual layer 2 by its own camera; the main camera only sees layer 1.
const MAIN_LAYER_BIT := 1
const MASK_LAYER_BIT := 2
## The mask is rendered at this fraction of the window size. 0.5 = a quarter of the pixels; edges of the
## full-resolution unit cut-out move by at most 1 px at 1080p. Set 1.0 for the old pixel-exact mask.
const MASK_SCALE := 0.5
## Unit sprites sit on their own visual layer (4). The sun ignores that layer, so terrain shadows and the
## sun's direction can no longer darken a unit when the camera turns. Instead a light that rides on the
## camera lights units, so they look the same from all four angles.
const SPRITE_LAYER_BIT := 4
const SPRITE_LIGHT_ENERGY := 0.7
const TILT_SHIFT_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float focus_center = 0.52;      // screen-space y of the sharp band (0 top, 1 bottom)
uniform float focus_half_height = 0.16; // half the band's height
uniform float falloff = 0.30;           // distance past the band until full blur
uniform float max_blur_px = 2.5;
uniform float ps1_height = 360.0;        // rows of the fake low-res frame buffer; 0 = off
uniform float color_levels = 32.0;       // colour steps per channel
uniform float dither_strength = 1.0;
uniform sampler2D unit_mask : filter_nearest, repeat_disable;   // white where a unit is visible
uniform bool use_unit_mask = false;
uniform bool debug_mask = false;
// 4x4 ordered (Bayer) dither, the pattern the PS1 GPU used.
const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0);
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 low_cell = vec2(0.0);
	bool pixelate = ps1_height > 0.0;
	if (pixelate && use_unit_mask && textureLod(unit_mask, SCREEN_UV, 0.0).r > 0.5) {
		pixelate = false;   // this pixel belongs to a unit: leave it at full resolution
	}
	if (pixelate) {
		// Snap to the centre of a low-res pixel: hard, aliased stair-steps, no smoothing.
		float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
		vec2 res = vec2(ps1_height * aspect, ps1_height);
		low_cell = floor(uv * res);
		uv = (low_cell + 0.5) / res;
		// The snapped sample point landed on a unit: use this pixel's own colour instead, so
		// unit colours do not leak into a fringe of chunky blocks around the unit.
		if (use_unit_mask && textureLod(unit_mask, uv, 0.0).r > 0.5) {
			pixelate = false;
			uv = SCREEN_UV;
		}
	}
	float away = max(abs(uv.y - focus_center) - focus_half_height, 0.0);
	float amount = smoothstep(0.0, falloff, away);
	vec3 col;
	if (amount < 0.02) {
		// In the sharp band: one tap instead of 25 (most of the screen on a typical view).
		col = textureLod(screen_tex, uv, 0.0).rgb;
	} else {
		// 3x3 Gaussian-ish kernel at a wider step. The picture is posterised to ps1_height rows right
		// after, so the missing taps are not visible.
		vec2 step_uv = SCREEN_PIXEL_SIZE * max_blur_px * amount * 1.75;
		vec3 sum = textureLod(screen_tex, uv, 0.0).rgb * 4.0;
		sum += textureLod(screen_tex, uv + vec2(step_uv.x, 0.0), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv - vec2(step_uv.x, 0.0), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv + vec2(0.0, step_uv.y), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv - vec2(0.0, step_uv.y), 0.0).rgb * 2.0;
		sum += textureLod(screen_tex, uv + step_uv, 0.0).rgb;
		sum += textureLod(screen_tex, uv - step_uv, 0.0).rgb;
		sum += textureLod(screen_tex, uv + vec2(step_uv.x, -step_uv.y), 0.0).rgb;
		sum += textureLod(screen_tex, uv + vec2(-step_uv.x, step_uv.y), 0.0).rgb;
		col = sum / 16.0;
	}
	if (pixelate) {
		ivec2 c = ivec2(low_cell) % 4;
		float d = (BAYER[c.y * 4 + c.x] + 0.5) / 16.0 - 0.5;   // -0.5 .. 0.5
		float steps = max(color_levels - 1.0, 1.0);
		col = floor(col * steps + 0.5 + d * dither_strength) / steps;
	}
	if (debug_mask) {
		col = vec3(textureLod(unit_mask, SCREEN_UV, 0.0).r);
	}
	COLOR = vec4(col, 1.0);
}
"""
var camera: Camera3D
var terrain: GridMap
## Unbounded on purpose (45, 135, 225 ...) so the tween never takes the long way round.
var yaw_degrees := CAM_START_YAW:
	set(value):
		yaw_degrees = value
		if _rig != null:
			_rig.rotation_degrees.y = value
var yaw_target := CAM_START_YAW
var _rig: Node3D
var _map_size := Vector2i.ZERO
var _rig_home := Vector3.ZERO     # where the rig rests when no combat focus is active
var _cam_tween: Tween
var _shake_tween: Tween
var _distance := 30.0
var _grid: Grid
var _yaw_tween: Tween
var _holders: Dictionary = {}   # Unit -> Node3D at the tile top
var _sprites: Dictionary = {}   # Unit -> Sprite3D
var _labels: Dictionary = {}    # Unit -> Label3D
var _hop: Dictionary = {}       # Unit -> {"from": Vector3, "to": Vector3, "t": float} the hop being played
var _hop_queue: Dictionary = {} # Unit -> Array[Vector3] hops still waiting (one per step the game has taken)
var _stand_in: Dictionary = {}  # Unit -> seconds until the unit goes back to its standing frame
var _file_names: Dictionary = {}   # Unit -> unit .tres file name (key into UnitSprites.CHARACTERS)
var _frame_h: Dictionary = {}   # Unit -> height of the sprite frame in world units
var _body_h: Dictionary = {}    # Unit -> height of the drawn character in world units
var _facing: Dictionary = {}    # Unit -> Vector2 world x/z direction it looks in (none = shows the front)
var _step_frame: Dictionary = {}   # Unit -> frame currently shown (0..2)
var _step_parity: Dictionary = {}  # Unit -> which walking step comes next
var _shown_rect: Dictionary = {}   # Unit -> Rect2 currently on the sprite (skip redundant updates)
var _placeholders: Dictionary = {}  # Unit.Side -> ImageTexture
var _blob_mesh: PlaneMesh
var _mask_vp: SubViewport          # hidden render of the units (white) over the terrain (black)
var _mask_cam: Camera3D
var _mask_terrain: Node3D          # black, unlit copy of the terrain on the mask layer
var _mask_black: StandardMaterial3D
var _mask_meshes: Dictionary = {}  # block id -> BoxMesh
var _proxies: Dictionary = {}      # Unit -> white silhouette Sprite3D on the mask layer
var _silhouettes: Dictionary = {}  # Texture2D -> ImageTexture (all opaque pixels white)
var _ps1_mat: ShaderMaterial
var _last_cam_z := Vector3.INF
var _highlight_mesh: PlaneMesh
var _highlight_root: Node3D
var _highlight_pool: Array[MeshInstance3D] = []
var _props_root: Node3D = null
var _prop_shadows_root: Node3D = null
var _tile_layers_root: Node3D = null
var _cast_label_pool: Array[Label3D] = []
func _ready() -> void:
	_build_light_and_environment()
	_build_terrain_node()
	_build_camera_rig()
	_build_shared_meshes()
	_highlight_root = Node3D.new()
	_highlight_root.name = "Highlights"
	add_child(_highlight_root)
	if PS1_UNITS_SHARP and PS1_HEIGHT > 0.0:
		_build_unit_mask()
	_build_tilt_shift()
func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_sync_unit_mask):
		RenderingServer.frame_pre_draw.disconnect(_sync_unit_mask)
func _process(delta: float) -> void:
	_advance_hops(minf(delta, HOP_MAX_DT), delta)
	# The camera can be rotated at any time, so which side of a unit we see changes without the unit doing anything.
	# Only re-check when the camera has actually turned.
	if camera != null:
		var cam_z := camera.global_transform.basis.z
		if not cam_z.is_equal_approx(_last_cam_z):
			_last_cam_z = cam_z
			for u: Unit in _sprites.keys():
				_apply_frame(u)
# --- Coordinates and picking (static, no scene needed) -----------------------
static func cell_to_world(cell: Vector2i, level: int) -> Vector3:
	return Vector3(cell.x, level * STEP, cell.y)
## Height level of the surface you stand on / click: walls use their top at WALL_LEVEL.
static func surface_level(grid: Grid, cell: Vector2i) -> int:
	if grid.walls.has(cell):
		return WALL_LEVEL
	return grid.height_at(cell)
## Ray vs. the top plane of every cell. Nearest hit wins. Tile bounds are half-open so a ray
## on a shared edge belongs to exactly one tile. Holes are absent from grid.heights.
static func pick_cell(ray_origin: Vector3, ray_dir: Vector3, grid: Grid) -> Vector2i:
	var best := NO_CELL
	var best_t := INF
	if absf(ray_dir.y) < 0.000001:
		return best
	for cell: Vector2i in grid.heights.keys():
		var top_y := surface_level(grid, cell) * STEP
		var t := (top_y - ray_origin.y) / ray_dir.y
		if t < 0.0 or t >= best_t:
			continue
		var hit := ray_origin + ray_dir * t
		if hit.x >= cell.x - 0.5 and hit.x < cell.x + 0.5 and hit.z >= cell.y - 0.5 and hit.z < cell.y + 0.5:
			best_t = t
			best = cell
	return best
static func block_level(block: int) -> int:
	match block:
		Block.WALL:
			return WALL_LEVEL
		_:
			return block
# --- Map ---------------------------------------------------------------------
func build_map(grid: Grid, size: Vector2i) -> void:
	_grid = grid
	_map_size = size
	terrain.clear()
	for cell: Vector2i in grid.heights.keys():
		var block: int = Block.WALL
		if not grid.walls.has(cell):
			block = clampi(grid.height_at(cell), Block.H0, Block.H3)
		terrain.set_cell_item(Vector3i(cell.x, 0, cell.y), block)
	_build_mask_terrain(grid)
	_rig.position = Vector3((size.x - 1) * 0.5, PIVOT_HEIGHT, (size.y - 1) * 0.5)
	_rig_home = _rig.position
	_distance = clampf(maxf(size.x, size.y) * 1.8 + 4.0, CAM_MIN_DIST, CAM_MAX_DIST)
	camera.position = Vector3(0.0, 0.0, _distance)
## Re-creates the decoration from the map scene (see MapLoader.MapResult.props) with its authored transform.
func build_props(props: Array) -> void:
	if _props_root != null:
		_props_root.queue_free()
	_props_root = Node3D.new()
	_props_root.name = "Props"
	add_child(_props_root)
	for p: Dictionary in props:
		var node := (p["scene"] as PackedScene).instantiate() as Node3D
		if node == null:
			continue
		node.transform = p["xform"]
		_props_root.add_child(node)
## Soft ground shadow under each GridProp (record key "drop_shadow"), shaped like its footprint. Same two
## tones as the units' blob (0.4 core, 0.2 edge) so props and units read as one style. One small texture
## and one flat quad per prop; the texture is rasterised from the footprint cells with a gaussian falloff
## so neighbouring cells merge into one shape instead of a row of discs.
const PROP_SHADOW_PX := 8          # texels per cell: chunky on purpose, like the unit blob
const PROP_SHADOW_SIGMA := 0.38    # falloff width around each footprint cell centre, in cells
const PROP_SHADOW_CORE := 0.45
const PROP_SHADOW_EDGE := 0.10
func build_prop_shadows(grid_props: Array, grid: Grid) -> void:
	if _prop_shadows_root != null:
		_prop_shadows_root.queue_free()
	_prop_shadows_root = Node3D.new()
	_prop_shadows_root.name = "PropShadows"
	add_child(_prop_shadows_root)
	for rec: Dictionary in grid_props:
		if not bool(rec.get("drop_shadow", false)):
			continue
		var cells: Array = rec["cells"]
		if cells.is_empty():
			continue
		var lo: Vector2i = cells[0]
		var hi: Vector2i = cells[0]
		var top := -INF
		for c: Vector2i in cells:
			lo = lo.min(c)
			hi = hi.max(c)
			top = maxf(top, cell_to_world(c, surface_level(grid, c)).y)
		# One empty cell of margin all round, so the soft edge has room.
		var span := hi - lo + Vector2i(3, 3)
		var quad := MeshInstance3D.new()
		quad.name = "Shadow_%s" % String(rec["name"])
		quad.mesh = _prop_shadow_mesh(span, _prop_shadow_texture(cells, lo, span))
		quad.position = Vector3(lo.x + span.x * 0.5 - 1.5, top + BLOB_LIFT, lo.y + span.y * 0.5 - 1.5)
		quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_prop_shadows_root.add_child(quad)
func _prop_shadow_texture(cells: Array, lo: Vector2i, span: Vector2i) -> ImageTexture:
	var px := PROP_SHADOW_PX
	var img := Image.create(span.x * px, span.y * px, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var two_sigma_sq := 2.0 * PROP_SHADOW_SIGMA * PROP_SHADOW_SIGMA
	for ix in img.get_width():
		for iy in img.get_height():
			# Pixel centre in grid-cell units (a cell's centre is its integer coordinate).
			var p := Vector2((ix + 0.5) / px - 1.5 + lo.x, (iy + 0.5) / px - 1.5 + lo.y)
			var density := 0.0
			for c: Vector2i in cells:
				var d2 := p.distance_squared_to(Vector2(c))
				if d2 < 4.0:
					density += exp(-d2 / two_sigma_sq)
			if density >= PROP_SHADOW_CORE:
				img.set_pixel(ix, iy, Color(0, 0, 0, 0.4))
			elif density >= PROP_SHADOW_EDGE:
				img.set_pixel(ix, iy, Color(0, 0, 0, 0.2))
	return ImageTexture.create_from_image(img)
## A flat quad centred on its node, with explicit UVs so the image maps x -> columns, z -> rows.
func _prop_shadow_mesh(span: Vector2i, tex: Texture2D) -> ArrayMesh:
	var hx := span.x * 0.5
	var hz := span.y * 0.5
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(-hx, 0, -hz), Vector3(hx, 0, -hz), Vector3(hx, 0, hz), Vector3(-hx, 0, hz)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mesh.surface_set_material(0, mat)
	return mesh
## TileMapLayer3D nodes painted in the map scene. The map scene is freed after loading (see MapLoader), so
## this instances it again and keeps only the TileMapLayer3D nodes. They rebuild their own meshes in _ready.
## Their shaders are unshaded, so sun, ambient light and shadows do not change their colour.
func build_tile_layers(scene_path: String) -> void:
	if _tile_layers_root != null:
		_tile_layers_root.queue_free()
	_tile_layers_root = Node3D.new()
	_tile_layers_root.name = "TileLayers"
	add_child(_tile_layers_root)
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return
	var root := packed.instantiate()
	for child in root.get_children():
		var script := child.get_script() as Script
		if script == null or not script.resource_path.ends_with("tilemap_layer_3d.gd"):
			continue
		root.remove_child(child)
		_tile_layers_root.add_child(child)
	root.free()
func _build_terrain_node() -> void:
	terrain = GridMap.new()
	terrain.name = "Terrain"
	terrain.cell_size = Vector3(1.0, STEP, 1.0)
	terrain.cell_center_x = false
	terrain.cell_center_y = false
	terrain.cell_center_z = false
	terrain.mesh_library = _build_mesh_library()
	add_child(terrain)
## Tileset-textured blocks, from -BASE_DEPTH up to their top. Built by terrain_tiles.gd, which is
## also what data/maps/tile_library.tres is baked from, so the editor and the battle match.
func _build_mesh_library() -> MeshLibrary:
	return TerrainTiles.build_library(STEP, BASE_DEPTH, WALL_LEVEL)
# --- Units -------------------------------------------------------------------
func add_unit(u: Unit) -> void:
	var file_name := u.data.resource_path.get_file().get_basename()
	var tex := _unit_texture(u, file_name)
	var animated := UnitSprites.sheet_for(file_name) != null
	var frame_px := UnitSprites.FRAME if animated else tex.get_height()
	var sprite_h := frame_px * PIXEL_SIZE
	_file_names[u] = file_name if animated else ""
	_frame_h[u] = sprite_h
	_body_h[u] = (UnitSprites.body_height_px(file_name) if animated else frame_px) * PIXEL_SIZE
	_step_frame[u] = UnitSprites.IDLE_FRAME
	_step_parity[u] = 0
	var holder := Node3D.new()
	holder.position = cell_to_world(u.cell, u.height)
	add_child(holder)
	var blob := MeshInstance3D.new()
	blob.mesh = _blob_mesh
	blob.position = Vector3(0.0, BLOB_LIFT, 0.0)
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(blob)
	var sprite := Sprite3D.new()
	sprite.texture = tex
	sprite.pixel_size = PIXEL_SIZE
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.shaded = true
	sprite.layers = SPRITE_LAYER_BIT
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	sprite.double_sided = true
	sprite.region_enabled = animated   # the sheet holds many frames; show one 32x32 region of it
	# A billboarded sprite casts an odd, camera-dependent shadow; the blob does that job.
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.position = Vector3(0.0, sprite_h * 0.5, 0.0)  # bottom edge on the tile top
	holder.add_child(sprite)
	_add_mask_proxy(u, holder, sprite, tex)
	# HP is shown in the HUD panels, not above the unit. The node stays (hidden) because the
	# combat director feeds it the animation-timed HP and tests read it back.
	var label := Label3D.new()
	label.visible = false
	sprite.add_child(label)
	_holders[u] = holder
	_sprites[u] = sprite
	_labels[u] = label
	_apply_frame(u)
	update_hp(u)
## `hp_override` >= 0 shows that value instead of u.hp, so a queued animation can show the HP as
## it was at that moment of the fight rather than the already-final number.
func update_hp(u: Unit, hp_override: int = -1) -> void:
	var label: Label3D = _labels[u]
	label.text = "%d/%d" % [u.hp if hp_override < 0 else hp_override, u.max_hp]
## Hop to u.cell / u.height in HOP_TIME. Steps queue up and play one after the other.
func move_unit(u: Unit) -> void:
	# One hop per step the game takes, queued. They play strictly one after the other, so every tile of a walk is
	# visited even when the game takes steps faster than frames are drawn.
	var queue: Array = _hop_queue.get(u, [])
	queue.append(cell_to_world(u.cell, u.height))
	_hop_queue[u] = queue
	_stand_in.erase(u)
	if not _hop.has(u):
		_start_next_hop(u)
## Starts the next queued hop of `u` from wherever it stands now.
func _start_next_hop(u: Unit) -> void:
	var queue: Array = _hop_queue.get(u, [])
	if queue.is_empty():
		return
	var holder: Node3D = _holders[u]
	var target: Vector3 = queue.pop_front()
	var heading := Vector2(target.x - holder.position.x, target.z - holder.position.z)
	if heading.length() > 0.01:
		_facing[u] = heading.normalized()
	# Alternate the two walking frames on each step; the unit stands again when the last hop ends.
	_step_frame[u] = UnitSprites.STEP_FRAMES[int(_step_parity[u]) % UnitSprites.STEP_FRAMES.size()]
	_step_parity[u] = int(_step_parity[u]) + 1
	_apply_frame(u)
	_hop[u] = {"from": holder.position, "to": target, "t": 0.0}
## `dt` moves the hops (capped, see HOP_MAX_DT); `real_dt` runs the stand-up timer.
func _advance_hops(dt: float, real_dt: float) -> void:
	for u: Unit in _hop.keys():
		if not _holders.has(u):
			continue
		var holder: Node3D = _holders[u]
		var sprite: Sprite3D = _sprites[u]
		var rest_y: float = _frame_h[u] * 0.5
		var hop: Dictionary = _hop[u]
		hop["t"] = float(hop["t"]) + dt
		var p := clampf(float(hop["t"]) / HOP_TIME, 0.0, 1.0)
		holder.position = (hop["from"] as Vector3).lerp(hop["to"] as Vector3, p)
		sprite.position.y = rest_y + HOP_HEIGHT * sin(p * PI)
		if p >= 1.0:
			holder.position = hop["to"]
			sprite.position.y = rest_y
			_hop.erase(u)
			if (_hop_queue.get(u, []) as Array).is_empty():
				_stand_in[u] = ARRIVE_GRACE   # keeps the walk frame from flashing to the standing one between steps
			else:
				_start_next_hop(u)
	for u: Unit in _stand_in.keys():
		_stand_in[u] = float(_stand_in[u]) - real_dt
		if float(_stand_in[u]) <= 0.0:
			_stand_in.erase(u)
			_stand(u)
## Standing frame, still facing the way it last looked. Safe to call late: does nothing for a unit that was removed.
func _stand(u: Unit) -> void:
	if not _sprites.has(u):
		return
	_step_frame[u] = UnitSprites.IDLE_FRAME
	_apply_frame(u)
func hide_unit(u: Unit) -> void:
	_kill_tween(u)
	var holder: Node3D = _holders[u]
	holder.visible = false
func _kill_tween(u: Unit) -> void:
	_hop.erase(u)
	_hop_queue.erase(u)
	_stand_in.erase(u)
## The character sheet for this unit (see unit_sprites.gd), else the generated placeholder.
func _unit_texture(u: Unit, file_name: String) -> Texture2D:
	var sheet := UnitSprites.sheet_for(file_name)
	if sheet != null:
		return sheet
	if not _placeholders.has(u.side):
		var color := Color(0.25, 0.5, 0.95) if u.side == Unit.Side.PLAYER else Color(0.9, 0.3, 0.25)
		_placeholders[u.side] = _make_placeholder_texture(color)
	return _placeholders[u.side]
func _make_placeholder_texture(color: Color) -> ImageTexture:
	var w := 12
	var h := 16
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in w:
		for y in h:
			var e := pow((x + 0.5 - w * 0.5) / (w * 0.5), 2.0) + pow((y + 0.5 - h * 0.5) / (h * 0.5), 2.0)
			if e <= 1.0:
				img.set_pixel(x, y, color.darkened(0.4) if e > 0.78 else color)
	return ImageTexture.create_from_image(img)
func _build_shared_meshes() -> void:
	var blob_img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	blob_img.fill(Color(0, 0, 0, 0))
	for x in 16:
		for y in 16:
			var d := Vector2(x + 0.5 - 8.0, y + 0.5 - 8.0).length() / 8.0
			if d <= 0.6:
				blob_img.set_pixel(x, y, Color(0, 0, 0, 0.4))
			elif d <= 1.0:
				blob_img.set_pixel(x, y, Color(0, 0, 0, 0.2))
	var blob_mat := StandardMaterial3D.new()
	blob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob_mat.albedo_texture = ImageTexture.create_from_image(blob_img)
	blob_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_blob_mesh = PlaneMesh.new()
	_blob_mesh.size = Vector2(BLOB_SIZE, BLOB_SIZE)
	_blob_mesh.material = blob_mat
	_highlight_mesh = PlaneMesh.new()
	_highlight_mesh.size = Vector2(HIGHLIGHT_SIZE, HIGHLIGHT_SIZE)
# --- Combat presentation hooks (used by combat_director.gd) -------------------
# The stage only exposes handles and camera moves; what plays on them lives in the director.
func has_unit(u: Unit) -> bool:
	return _holders.has(u)
func holder_of(u: Unit) -> Node3D:
	return _holders[u]
func sprite_of(u: Unit) -> Sprite3D:
	return _sprites[u]
## World position of the unit's feet when it is standing still on its tile.
func unit_rest(u: Unit) -> Vector3:
	return cell_to_world(u.cell, u.height)
## Local y of the sprite node while the unit is standing still.
func sprite_rest_y(u: Unit) -> float:
	return _frame_h[u] * 0.5
## Roughly torso height: where hits, numbers and projectiles aim.
func unit_chest(u: Unit) -> Vector3:
	return unit_rest(u) + Vector3(0.0, _body_h[u] * 0.55, 0.0)
## Top surface of a tile in world space (walls use their top).
func cell_top(cell: Vector2i) -> Vector3:
	var level := surface_level(_grid, cell) if _grid != null else 0
	return cell_to_world(cell, level)
## Drops any hop still playing or queued and snaps the unit back to a clean standing pose on its tile.
func settle_unit(u: Unit) -> void:
	_kill_tween(u)
	_holders[u].position = unit_rest(u)
	var sprite: Sprite3D = _sprites[u]
	sprite.position.y = sprite_rest_y(u)
	sprite.modulate = Color.WHITE
	sprite.shaded = true
	_stand(u)
## Turn the unit to look toward `world`. Which of the sheet's four facings that shows depends on the
## camera, so it is worked out from the camera every frame (see _apply_frame).
func face_toward(u: Unit, world: Vector3) -> void:
	var from: Vector3 = _holders[u].global_position
	var heading := Vector2(world.x - from.x, world.z - from.z)
	if heading.length() > 0.01:
		_facing[u] = heading.normalized()
		_apply_frame(u)
## Shows the right frame of the sheet for the unit's facing, current step and the camera's yaw.
func _apply_frame(u: Unit) -> void:
	var file_name: String = _file_names.get(u, "")
	if file_name == "" or camera == null:
		return
	var cam_basis := camera.global_transform.basis
	var cam_forward := Vector2(-cam_basis.z.x, -cam_basis.z.z).normalized()
	var row := UnitSprites.Row.FRONT
	if _facing.has(u):
		row = UnitSprites.row_for(_facing[u], cam_forward)
	var rect := UnitSprites.frame_rect(file_name, row, _step_frame[u])
	if _shown_rect.get(u) != rect:
		_shown_rect[u] = rect
		(_sprites[u] as Sprite3D).region_rect = rect
## Pan the camera rig to `world` and push in by `zoom_factor` (< 1 = closer). Nothing in the
## game reads the camera, so this is purely visual.
func camera_focus(world: Vector3, zoom_factor: float, time: float) -> void:
	if _cam_tween != null:
		_cam_tween.kill()
	var c := _clamp_to_map(world)
	var target := Vector3(c.x, PIVOT_HEIGHT + world.y, c.z)
	_cam_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_property(_rig, "position", target, time)
	_cam_tween.tween_property(camera, "position:z", maxf(_distance * zoom_factor, CAM_FOCUS_MIN_DIST), time)
## Make `world` the place the camera rests (what camera_release returns to). With glide = true the
## camera also moves there now. The battle view points this at the current unit.
func set_camera_home(world: Vector3, glide: bool, time: float) -> void:
	var c := _clamp_to_map(world)
	_rig_home = Vector3(c.x, PIVOT_HEIGHT + world.y, c.z)
	if glide:
		camera_release(time)
## Keeps the camera centre near the map so the view never shows mostly empty space.
## Maps smaller than 2 * margin just stay centred.
func _clamp_to_map(world: Vector3) -> Vector3:
	if _map_size == Vector2i.ZERO:
		return world
	var out := world
	out.x = _clamp_axis(world.x, float(_map_size.x - 1))
	out.z = _clamp_axis(world.z, float(_map_size.y - 1))
	return out
func _clamp_axis(value: float, max_value: float) -> float:
	var lo := CAM_EDGE_MARGIN
	var hi := max_value - CAM_EDGE_MARGIN
	if lo > hi:
		return max_value * 0.5
	return clampf(value, lo, hi)
## World position of the map centre (the HUD uses it to pick which side its panels sit on).
func map_center() -> Vector3:
	return Vector3((_map_size.x - 1) * 0.5, PIVOT_HEIGHT, (_map_size.y - 1) * 0.5)
func camera_release(time: float) -> void:
	if _cam_tween != null:
		_cam_tween.kill()
	_cam_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_property(_rig, "position", _rig_home, time)
	_cam_tween.tween_property(camera, "position:z", _distance, time)
## Decaying screen shake through the camera's own frustum offset (does not move the rig).
func camera_shake(strength: float, time: float) -> void:
	if _shake_tween != null:
		_shake_tween.kill()
	var scale_with_distance := camera.position.z / SHAKE_REFERENCE_DIST
	_shake_tween = create_tween()
	_shake_tween.tween_method(func(t: float) -> void:
		var k := (1.0 - t) * (1.0 - t) * strength * scale_with_distance
		camera.h_offset = randf_range(-k, k)
		camera.v_offset = randf_range(-k, k), 0.0, 1.0, time)
	_shake_tween.tween_callback(func() -> void:
		camera.h_offset = 0.0
		camera.v_offset = 0.0)
# --- Highlights --------------------------------------------------------------
## colors: cell -> Color. Cells that are not tiles are skipped. Quads are pooled.
func set_highlights(colors: Dictionary) -> void:
	var used := 0
	if _grid != null:
		for cell: Vector2i in colors.keys():
			if not _grid.has_tile(cell):
				continue
			var quad := _highlight_quad(used)
			used += 1
			var mat: StandardMaterial3D = quad.material_override
			mat.albedo_color = colors[cell]
			quad.position = cell_to_world(cell, surface_level(_grid, cell)) + Vector3(0.0, HIGHLIGHT_LIFT, 0.0)
			quad.visible = true
	for i in range(used, _highlight_pool.size()):
		_highlight_pool[i].visible = false
## entries: [{"cell": Vector2i, "text": String}]. Floating countdown over each locked tile.
func set_cast_labels(entries: Array) -> void:
	if _grid == null:
		return
	var used := 0
	for e: Dictionary in entries:
		var cell: Vector2i = e["cell"]
		if not _grid.has_tile(cell):
			continue
		var label := _cast_label(used)
		used += 1
		label.text = str(e["text"])
		label.position = cell_to_world(cell, surface_level(_grid, cell)) + Vector3(0.0, 1.2, 0.0)
		label.visible = true
	for i in range(used, _cast_label_pool.size()):
		_cast_label_pool[i].visible = false
func _cast_label(index: int) -> Label3D:
	if index < _cast_label_pool.size():
		return _cast_label_pool[index]
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 48
	label.pixel_size = 0.005
	label.outline_size = 12
	label.modulate = Color(0.85, 0.6, 1.0)
	_highlight_root.add_child(label)
	_cast_label_pool.append(label)
	return label
func _highlight_quad(index: int) -> MeshInstance3D:
	if index < _highlight_pool.size():
		return _highlight_pool[index]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := MeshInstance3D.new()
	quad.mesh = _highlight_mesh
	quad.material_override = mat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_highlight_root.add_child(quad)
	_highlight_pool.append(quad)
	return quad
# --- Camera ------------------------------------------------------------------
func _build_camera_rig() -> void:
	_rig = Node3D.new()
	_rig.name = "CameraRig"
	_rig.rotation_degrees = Vector3(CAM_PITCH, yaw_degrees, 0.0)
	add_child(_rig)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = CAM_FOV
	camera.near = 0.5
	camera.far = 200.0
	camera.cull_mask = MAIN_LAYER_BIT | SPRITE_LAYER_BIT   # the mask copies live on layer 2 and are not drawn here
	camera.position = Vector3(0.0, 0.0, _distance)
	_rig.add_child(camera)
	camera.current = true
	# Lights units only (layer 4), always from the camera's side, so no camera angle leaves a unit in the dark.
	var unit_light := DirectionalLight3D.new()
	unit_light.name = "UnitLight"
	unit_light.light_color = Color(1.0, 0.95, 0.88)
	unit_light.light_energy = SPRITE_LIGHT_ENERGY
	unit_light.light_cull_mask = SPRITE_LAYER_BIT
	unit_light.shadow_enabled = false
	camera.add_child(unit_light)
## direction: +1 or -1. Only the camera moves; nothing in the game reads it.
func snap_yaw(direction: int) -> void:
	yaw_target += 90.0 * direction
	if _yaw_tween != null:
		_yaw_tween.kill()
	_yaw_tween = create_tween()
	_yaw_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_yaw_tween.tween_property(self, "yaw_degrees", yaw_target, CAM_YAW_TIME)
func zoom(factor: float) -> void:
	_distance = clampf(_distance * factor, CAM_MIN_DIST, CAM_MAX_DIST)
	camera.position.z = _distance
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo:
			match key.keycode:
				KEY_Q:
					snap_yaw(1)
				KEY_E:
					snap_yaw(-1)
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed:
			match button.button_index:
				MOUSE_BUTTON_WHEEL_UP:
					zoom(ZOOM_FACTOR)
				MOUSE_BUTTON_WHEEL_DOWN:
					zoom(1.0 / ZOOM_FACTOR)
# --- Look: light, environment, tilt-shift ------------------------------------
func _build_light_and_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.92, 0.78)
	sun.light_energy = 1.25
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_cull_mask = MAIN_LAYER_BIT
	sun.shadow_enabled = true
	sun.shadow_blur = 1.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	var sky := Color(0.70, 0.80, 0.90)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.64, 0.80)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = false   # threshold 1.0 on an LDR Compatibility frame never triggers, but the passes cost full-screen blurs
	env.glow_intensity = 0.5
	env.glow_strength = 0.9
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.0
	env.fog_enabled = true
	env.fog_light_color = sky
	env.fog_density = 0.006
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.05
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)
## Compatibility has no DoF blur, so blur by screen-space distance from a horizontal band.
## Layer 0 sits below the UI CanvasLayer (layer 1), so the UI stays sharp.
func _build_tilt_shift() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TiltShift"
	layer.layer = 0
	add_child(layer)
	var rect := ColorRect.new()
	layer.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = TILT_SHIFT_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("ps1_height", PS1_HEIGHT)
	mat.set_shader_parameter("color_levels", PS1_COLOR_LEVELS)
	mat.set_shader_parameter("dither_strength", PS1_DITHER)
	if _mask_vp != null:
		mat.set_shader_parameter("unit_mask", _mask_vp.get_texture())
		mat.set_shader_parameter("use_unit_mask", true)
		mat.set_shader_parameter("debug_mask", PS1_DEBUG_MASK)
	_ps1_mat = mat
	rect.material = mat
# --- Unit mask (keeps units out of the PS1 filter) ---------------------------
# A second camera in a hidden SubViewport re-draws the scene as flat shapes: terrain in black,
# unit silhouettes in white. Because the terrain copy is drawn too, a unit behind a wall is hidden
# in the mask exactly as it is in the real picture. The tilt-shift/PS1 shader reads this mask and
# leaves white pixels alone.
func _window_pixels() -> Vector2i:
	var win := get_window()
	var px := Vector2i(win.size) if win != null else Vector2i(1280, 720)
	return Vector2i(maxi(int(px.x * MASK_SCALE), 2), maxi(int(px.y * MASK_SCALE), 2))
func _build_unit_mask() -> void:
	_mask_vp = SubViewport.new()
	_mask_vp.name = "UnitMask"
	_mask_vp.own_world_3d = false          # draws the same world as the main view
	_mask_vp.transparent_bg = false
	_mask_vp.msaa_3d = Viewport.MSAA_DISABLED
	_mask_vp.gui_disable_input = true
	_mask_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_mask_vp.size = _window_pixels()
	add_child(_mask_vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.BLACK
	_mask_cam = Camera3D.new()
	_mask_cam.environment = env
	_mask_cam.cull_mask = MASK_LAYER_BIT   # only the flat copies
	_mask_vp.add_child(_mask_cam)
	_mask_cam.current = true
	_mask_black = StandardMaterial3D.new()
	_mask_black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mask_black.albedo_color = Color.BLACK
	_mask_terrain = Node3D.new()
	_mask_terrain.name = "MaskTerrain"
	add_child(_mask_terrain)
	var win := get_window()
	if win != null:
		win.size_changed.connect(func() -> void: _mask_vp.size = _window_pixels())
	RenderingServer.frame_pre_draw.connect(_sync_unit_mask)
## Black, unlit boxes the same size and place as the terrain blocks (see terrain_tiles.gd).
## One MultiMesh per block type (5 draw calls) instead of one node and draw call per tile.
func _build_mask_terrain(grid: Grid) -> void:
	if _mask_terrain == null:
		return
	for child in _mask_terrain.get_children():
		child.queue_free()
	var by_block: Dictionary = {}   # block id -> Array[Transform3D]
	for cell: Vector2i in grid.heights.keys():
		var block: int = Block.WALL
		if not grid.walls.has(cell):
			block = clampi(grid.height_at(cell), Block.H0, Block.H3)
		var top := block_level(block) * STEP
		if not by_block.has(block):
			by_block[block] = []
		(by_block[block] as Array).append(Transform3D(Basis.IDENTITY, Vector3(cell.x, (top - BASE_DEPTH) * 0.5, cell.y)))
	for block: int in by_block.keys():
		var xforms: Array = by_block[block]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _mask_mesh(block)
		mm.instance_count = xforms.size()
		for i in xforms.size():
			mm.set_instance_transform(i, xforms[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.layers = MASK_LAYER_BIT
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mask_terrain.add_child(mmi)
func _mask_mesh(block: int) -> BoxMesh:
	if not _mask_meshes.has(block):
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.0, block_level(block) * STEP + BASE_DEPTH, 1.0)
		mesh.material = _mask_black
		_mask_meshes[block] = mesh
	return _mask_meshes[block]
## A white copy of the unit's sprite on the mask layer, riding on the same holder.
func _add_mask_proxy(u: Unit, holder: Node3D, sprite: Sprite3D, tex: Texture2D) -> void:
	if _mask_vp == null:
		return
	var white := _silhouette(tex)
	if white == null:
		return
	var proxy := Sprite3D.new()
	proxy.texture = white
	proxy.pixel_size = sprite.pixel_size
	proxy.billboard = sprite.billboard
	proxy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	proxy.shaded = false
	proxy.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	proxy.double_sided = true
	proxy.region_enabled = sprite.region_enabled
	proxy.region_rect = sprite.region_rect
	proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	proxy.layers = MASK_LAYER_BIT
	proxy.position = sprite.position
	holder.add_child(proxy)
	_proxies[u] = proxy
## Same pixels as `tex`, every visible one turned white.
func _silhouette(tex: Texture2D) -> Texture2D:
	if _silhouettes.has(tex):
		return _silhouettes[tex]
	var img := tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var data := img.get_data()
	for i in range(0, data.size(), 4):
		data[i] = 255
		data[i + 1] = 255
		data[i + 2] = 255
	var white := ImageTexture.create_from_image(Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, data))
	_silhouettes[tex] = white
	return white
## Runs right before each frame is drawn, so the mask uses this frame's camera and sprite poses
## (not last frame's) and cannot trail behind during hops, zooms and shakes.
func _sync_unit_mask() -> void:
	if _mask_cam == null or camera == null:
		return
	_mask_cam.global_transform = camera.global_transform
	_mask_cam.projection = camera.projection
	_mask_cam.fov = camera.fov
	_mask_cam.near = camera.near
	_mask_cam.far = camera.far
	_mask_cam.h_offset = camera.h_offset
	_mask_cam.v_offset = camera.v_offset
	for u: Unit in _proxies.keys():
		var proxy: Sprite3D = _proxies[u]
		var sprite: Sprite3D = _sprites[u]
		proxy.position = sprite.position
		proxy.rotation = sprite.rotation
		proxy.scale = sprite.scale
		proxy.flip_h = sprite.flip_h
		proxy.flip_v = sprite.flip_v
		if proxy.region_rect != sprite.region_rect:
			proxy.region_rect = sprite.region_rect
```

=== scripts/battle/terrain_tiles.gd ===
```gdscript
extends RefCounted
## Which tiles of the terrain sheet draw which block, and the MeshLibrary built from that.
##
## Both the live battle (stage_3d.gd) and the library the map scenes are authored with
## (data/maps/tile_library.tres) come from build_library(), so editor and game always match.
## After changing TILES, regenerate the .tres:
##     godot --headless -s tools/bake_tile_library.gd
##
## Sheet: "Adventure Begins" demo tileset by Zaebucca, 16x16 tiles (see art/tilesets/.../LICENSE.txt).
## All rects are in TILES (x, y, width, height), counted from the sheet's top-left corner.
##
##   top   Rect2i  tiles a block's top may use. One is picked per cell (stable, hashed from the
##                 cell). Choose seamless interior tiles: the sheet's edge pieces would draw a
##                 frame around every cell.
##   side  Rect2i  tiles for the four side faces. Columns are picked per face; row 0 is the top
##                 edge of the cliff, later rows continue down (the last row repeats).
##   flip  bool    flip / rotate top tiles at random for more variety (turn off for tiles with a
##                 lit side or text).
##   tint  Color   optional (default DEFAULT_TINT): multiplies the tile colours, to brighten / darken a block.
##   color Color   flat colour, only used if the sheet cannot be loaded.
const SHEET_PATH := "res://art/tilesets/adventure_begins/AdventureBegins_Demo.png"
const SHADER_PATH := "res://shaders/terrain_block.gdshader"
## false = plain flat colour per block (each tile's "color" below), no texture sheet or shader.
## true = the tileset textures. After changing this, re-bake the editor library:
##     godot --headless -s tools/bake_tile_library.gd
const USE_TEXTURES := false
## Index = block id = GridMap item id in every map scene: 0-3 are height levels, 4 is a wall.
const TILES: Array[Dictionary] = [
	{"name": "height_0", "top": Rect2i(2, 5, 1, 1), "side": Rect2i(1, 11, 3, 1), "flip": true,
		"color": Color(0.35, 0.60, 0.35)},   # plain meadow grass (seamless interior tile) on a mossy earth face
	{"name": "height_1", "top": Rect2i(9, 4, 1, 2), "side": Rect2i(1, 11, 3, 1), "flip": true,
		"color": Color(0.55, 0.65, 0.35)},   # leafy grass (interior tiles only), same earth face
	{"name": "height_2", "top": Rect2i(9, 12, 3, 1), "side": Rect2i(1, 17, 3, 1), "flip": true,
		"color": Color(0.72, 0.66, 0.40)},   # sand ripples (no edge pieces) on a golden boulder face
	{"name": "height_3", "top": Rect2i(2, 15, 1, 1), "side": Rect2i(1, 19, 3, 1), "flip": true,
		"tint": Color(0.40, 0.40, 0.40),
		"color": Color(0.82, 0.72, 0.52)},   # pale cobble cap on boulders
	{"name": "wall", "top": Rect2i(5, 7, 4, 1), "side": Rect2i(13, 14, 3, 1), "flip": false,
		"color": Color(0.50, 0.50, 0.56)},   # cobbled stone cap on a mossy stone wall
]
## The sheet is much brighter than the flat colours the terrain used to have, and the battle's sun
## plus ambient light would blow it out. Multiplied into every tile unless a block sets its own tint.
const DEFAULT_TINT := Color(0.52, 0.52, 0.52)
## Block id of the wall (the last entry); every earlier id is its own height level.
const WALL_BLOCK := 4
## One box per block, from -base_depth up to the block's top. The mesh origin sits at the cell's
## x/z centre, so cell (x, z) lands at world (x, z).
##   step        world units per height level (Stage3D.STEP)
##   base_depth  how far blocks reach below y = 0 (Stage3D.BASE_DEPTH)
##   wall_level  height level a wall is drawn at (Stage3D.WALL_LEVEL)
static func build_library(step: float, base_depth: float, wall_level: int) -> MeshLibrary:
	var sheet := _load_sheet() if USE_TEXTURES else null
	var shader: Shader = load(SHADER_PATH) if USE_TEXTURES else null
	var lib := MeshLibrary.new()
	for id in TILES.size():
		var def: Dictionary = TILES[id]
		var level := wall_level if id == WALL_BLOCK else id
		var top := level * step
		var height := top + base_depth
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.0, height, 1.0)
		mesh.material = _material(def, sheet, shader, height)
		lib.create_item(id)
		lib.set_item_name(id, str(def["name"]))
		lib.set_item_mesh(id, mesh)
		lib.set_item_mesh_transform(id, Transform3D(Basis.IDENTITY, Vector3(0.0, (top - base_depth) * 0.5, 0.0)))
	return lib
static func _material(def: Dictionary, sheet: Texture2D, shader: Shader, height: float) -> Material:
	if sheet == null or shader == null:
		var flat := StandardMaterial3D.new()
		flat.albedo_color = def["color"]
		flat.roughness = 1.0
		flat.metallic_specular = 0.0
		return flat
	var top: Rect2i = def["top"]
	var side: Rect2i = def["side"]
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("atlas", sheet)
	mat.set_shader_parameter("top_rect", Vector4i(top.position.x, top.position.y, top.size.x, top.size.y))
	mat.set_shader_parameter("side_rect", Vector4i(side.position.x, side.position.y, side.size.x, side.size.y))
	mat.set_shader_parameter("top_flip", def["flip"])
	mat.set_shader_parameter("block_height", height)
	mat.set_shader_parameter("tint", def.get("tint", DEFAULT_TINT))
	return mat
static func _load_sheet() -> Texture2D:
	if not ResourceLoader.exists(SHEET_PATH):
		push_warning("terrain_tiles: %s is missing, drawing flat colours instead" % SHEET_PATH)
		return null
	return load(SHEET_PATH) as Texture2D
```

=== scripts/battle/unit.gd ===
```gdscript
extends RefCounted
const Ability = preload("res://scripts/battle/ability.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
enum Side { PLAYER, ENEMY }
## Which kind of status an attacker is applying. Values match Ability.DamageType.
enum StatusCategory { PHYSICAL, MAGICAL }
enum StatusTier { NONE, DISRUPT, BREACH, OVERLOAD }
var data: UnitData
var unit_name: String
var side: int
var cell: Vector2i
var height: int = 0
## Tile direction (a unit step) this unit faces. ZERO = not set yet. Flanking reads it.
var facing: Vector2i = Vector2i.ZERO
var max_hp: int
var hp: int
## Spec names for Core Health. Aliases of max_hp / hp so the HUD and existing code keep working.
var max_core_health: int:
	get: return max_hp
	set(value): max_hp = value
var current_core_health: int:
	get: return hp
	set(value): hp = value
## Ablative defenses: soak damage before Core Health. Not regenerated by this system.
var physical_armor: int = 0  # physical defense, current
var magic_barrier: int = 0  # magical defense, current
## Ceilings = UnitData base + worn gear. Gear changes move the current value by the same amount.
var max_physical_armor: int = 0
var max_magic_barrier: int = 0
var _gear_physical_armor: int = 0
var _gear_magic_barrier: int = 0
## Fractions, see CombatTuning.RESISTANCE_MIN/MAX. Only Disrupt changes them (and, if
## APPLY_RESISTANCE_IN_TAKE_DAMAGE is on, they scale incoming damage). Gear does not touch them.
var physical_resistance: float = 0.0
var magic_resistance: float = 0.0
## Impact trackers: progress toward the next stack. Cleared when this unit starts its turn.
var physical_impact_pool: float = 0.0
var magic_impact_pool: float = 0.0
var armor_shred_stacks: int = 0
var fracture_stacks: int = 0
## Tier 2/3 effects currently on this unit: effect id (StringName) -> turns remaining.
var statuses: Dictionary = {}
var ac: int
var prof: int
var spd: int
var move_range: int
var jump: int
var mods: Array[int] = []
var abilities: Array[Ability] = []
## Paper-doll gear. Worn weapons put their attack at the front of `abilities`; changing gear
## rebuilds the list on its own.
var equipment := Equipment.new()
var _innate_abilities: Array[Ability] = []   # every skill / spell this unit has learned
var _memorized: Array[Ability] = []          # the learned subset in memory slots; only these are usable
## Ability -> own turns left before it is ready again. Missing key = ready.
var cooldowns: Dictionary = {}
## Memory slots. Each memorized skill / spell takes its `memory_cost` (1-3) of them. Weapon attacks do not count.
var skill_slots: int = Tuning.DEFAULT_SKILL_SLOTS
## Discipline id -> rank. Gates learning SkillDefs (see can_learn). Starts from UnitData.discipline_ranks.
var discipline_ranks: Dictionary = {}
var ct: int = 0
## Action Points: every attack / spell spends them, +AP_REGEN at the start of this unit's turn.
## Starts at 0, so a unit's first turn begins with AP_REGEN.
var ap: float = 0.0
var max_ap: float = Tuning.AP_MAX
var movement: int = 0
func _init(p_data: UnitData, p_side: int, p_cell: Vector2i) -> void:
	data = p_data
	unit_name = p_data.display_name
	side = p_side
	cell = p_cell
	max_hp = p_data.max_hp
	hp = p_data.max_hp
	ac = p_data.ac
	physical_armor = p_data.physical_armor
	magic_barrier = p_data.magic_barrier
	max_physical_armor = p_data.physical_armor
	max_magic_barrier = p_data.magic_barrier
	physical_resistance = p_data.physical_resistance
	magic_resistance = p_data.magic_resistance
	prof = p_data.prof
	spd = p_data.spd
	move_range = p_data.move
	jump = p_data.jump
	if p_data.skill_slots >= 0:
		skill_slots = p_data.skill_slots
	mods = [p_data.str_mod, p_data.dex_mod, p_data.con_mod, p_data.int_mod, p_data.wis_mod]
	_innate_abilities.assign(p_data.abilities)
	# Starting skills begin memorized, in order, for as long as their memory cost still fits.
	for a in _innate_abilities:
		if a.memory_cost <= skill_slots_free():
			_memorized.append(a)
	discipline_ranks = p_data.discipline_ranks.duplicate()
	equipment.mods = mods
	for item in p_data.starting_equipment:
		equipment.try_equip(item)
	equipment.slot_changed.connect(_on_equipment_changed)
	_sync_gear_defense(true)
	_rebuild_abilities()
## Adds a spell or skill that stays no matter what is equipped. Returns false (and learns nothing)
## when its requirements aren't met. Already known = true. Learning is not capped by memory slots:
## the new skill is memorized right away if enough slots are free, otherwise it is only learned (and can't be used).
func learn(a: Ability) -> bool:
	if _innate_abilities.has(a):
		return true
	if learn_block_reason(a) != "":
		return false
	_innate_abilities.append(a)
	if a.memory_cost <= skill_slots_free():
		_memorized.append(a)
	_rebuild_abilities()
	return true
# --- Disciplines ---------------------------------------------------------------
func discipline_rank(id: StringName) -> int:
	return int(discipline_ranks.get(id, 0))
## Sets the rank outright (training, level-up, tests). Negative clamps to 0.
func set_discipline_rank(id: StringName, rank: int) -> void:
	if rank <= 0:
		discipline_ranks.erase(id)
	else:
		discipline_ranks[id] = rank
## Why `a` can't be learned right now, or "" when it can. Plain abilities and spells have no requirement.
## A SkillDef needs its discipline rank. Slots don't matter here, only memorizing is slot-limited.
func learn_block_reason(a: Ability) -> String:
	if _innate_abilities.has(a):
		return ""
	if a.get("discipline") != null and a.get("req_rank") != null:
		var d: StringName = a.get("discipline")
		var need_rank: int = a.get("req_rank")
		if discipline_rank(d) < need_rank:
			return "%s needs %d %s (has %d)." % [a.display_name, need_rank, Discipline.display_name(d), discipline_rank(d)]
	return ""
func can_learn(a: Ability) -> bool:
	return learn_block_reason(a) == ""
func knows(a: Ability) -> bool:
	return _innate_abilities.has(a)
## Everything learned, memorized or not, in the order it was learned.
func learned_skills() -> Array[Ability]:
	return _innate_abilities.duplicate()
## The learned skills currently in memory slots (the ones the hotbar and AI can use).
func memorized_skills() -> Array[Ability]:
	return _memorized.duplicate()
func is_memorized(a: Ability) -> bool:
	return _memorized.has(a)
## Puts a learned skill into memory. False when it isn't learned or too few slots are free for its memory cost.
## Already memorized = true.
func memorize(a: Ability) -> bool:
	if _memorized.has(a):
		return true
	if not _innate_abilities.has(a) or a.memory_cost > skill_slots_free():
		return false
	_memorized.append(a)
	_rebuild_abilities()
	return true
## Takes a skill out of memory (it stays learned). False when it wasn't memorized.
func unmemorize(a: Ability) -> bool:
	if not _memorized.has(a):
		return false
	_memorized.erase(a)
	_rebuild_abilities()
	return true
## Memory slots taken: the sum of the memorized skills' memory costs.
func skill_slots_used() -> int:
	var total := 0
	for a in _memorized:
		total += a.memory_cost
	return total
func skill_slots_free() -> int:
	return maxi(skill_slots - skill_slots_used(), 0)
func cooldown_left(a: Ability) -> int:
	return int(cooldowns.get(a, 0))
func on_cooldown(a: Ability) -> bool:
	return cooldown_left(a) > 0
## Worn weapon attacks first (so the AI and the command menu lead with them), then innate extras.
func _rebuild_abilities() -> void:
	abilities.clear()
	for a in equipment.granted_abilities():
		if not abilities.has(a):
			abilities.append(a)
	for a in _memorized:
		if not abilities.has(a):
			abilities.append(a)
func _on_equipment_changed(_slot: int) -> void:
	_rebuild_abilities()
	_sync_gear_defense()
## Gear moves the Physical Armor/Magic Barrier CEILING; the current value is only clamped to it, never raised
## (except `refill`, used once at spawn), so unequip/re-equip can't be used to heal the pools.
func _sync_gear_defense(refill: bool = false) -> void:
	var new_physical_armor := roundi(equipment.total_defense(&"physical_armor"))
	var new_magic_barrier := roundi(equipment.total_defense(&"magic_barrier"))
	max_physical_armor = maxi(max_physical_armor + new_physical_armor - _gear_physical_armor, 0)
	max_magic_barrier = maxi(max_magic_barrier + new_magic_barrier - _gear_magic_barrier, 0)
	physical_armor = max_physical_armor if refill else mini(physical_armor, max_physical_armor)
	magic_barrier = max_magic_barrier if refill else mini(magic_barrier, max_magic_barrier)
	_gear_physical_armor = new_physical_armor
	_gear_magic_barrier = new_magic_barrier
## Turns toward `target` along the longer axis.
func face_toward(target: Vector2i) -> void:
	var d := target - cell
	if d == Vector2i.ZERO:
		return
	facing = Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
func has_status(id: StringName) -> bool:
	return int(statuses.get(id, 0)) > 0
func is_alive() -> bool:
	return hp > 0
func mod(stat: int) -> int:
	return mods[stat]
## Phase 1. Order: (1) ablative mitigation, (2) threshold accumulation, (3) stack generation. Returns a report for the log/HUD.
## `attacker` (optional) brings its STR Shred bonus, DEX Pierce and INT Magic Pen into it.
func take_damage(amount: int, type: int = Ability.DamageType.PHYSICAL, attacker = null) -> Dictionary:  # attacker is a Unit (untyped: a script can't name itself as a type)
	var report := {"incoming": amount, "after_resistance": 0, "to_defense": 0, "to_core": 0, "stacks_gained": 0, "pierced": 0}
	if amount <= 0 or not is_alive():
		return report
	var physical := type == Ability.DamageType.PHYSICAL
	# Optional pre-step, OFF by default so the order is exactly: ablative, accumulate, stacks.
	var dealt := amount
	if Tuning.APPLY_RESISTANCE_IN_TAKE_DAMAGE:
		var resistance := physical_resistance if physical else magic_resistance
		dealt = maxi(roundi(amount * (1.0 - resistance)), 0)
	report["after_resistance"] = dealt
	# 1. Ablative mitigation: defense absorbs first, the remainder hits Core Health.
	var defense := physical_armor if physical else magic_barrier
	var pierced := pierced_amount(attacker, dealt, type)
	var to_defense := mini(dealt - pierced, defense)
	var to_core := dealt - to_defense
	if physical:
		physical_armor -= to_defense
	else:
		magic_barrier -= to_defense
	hp = maxi(hp - to_core, 0)
	report["to_defense"] = to_defense
	report["to_core"] = to_core
	report["pierced"] = pierced
	# 2. Accumulate. A unit that still had its armor / barrier up when the hit landed resists 30%.
	var impact := float(dealt)
	if defense > 0:
		impact *= 1.0 - Tuning.IMPACT_RESIST_WHILE_DEFENDED
	if attacker != null and physical:
		impact *= 1.0 + attacker.shred_bonus()
	impact *= 1.0 - resolve()
	if physical:
		physical_impact_pool += impact
	else:
		magic_impact_pool += impact
	# 3. Stacks: 1 per full threshold (12% of max HP) in the pool; the remainder stays until the
	# unit's next turn starts. Thresholds are consumed even when the cap swallows the stack.
	var threshold := max_hp * Tuning.THRESHOLD_FRACTION
	if not physical:
		threshold *= 1.0 + fracture_threshold_bonus()
	if threshold > 0.0:
		var pool := physical_impact_pool if physical else magic_impact_pool
		var full := floori(pool / threshold + Tuning.THRESHOLD_EPSILON)
		if full > 0:
			pool = maxf(pool - full * threshold, 0.0)
			var before := armor_shred_stacks if physical else fracture_stacks
			var after := mini(before + full, Tuning.MAX_STACKS)
			if physical:
				armor_shred_stacks = after
				physical_impact_pool = pool
			else:
				fracture_stacks = after
				magic_impact_pool = pool
			report["stacks_gained"] = after - before
	return report
# --- Stat effects (values in combat_tuning.gd) -----------------------------
## STR: extra physical impact fed to Armor Shred by this unit's hits (0.2 = +20%).
func shred_bonus() -> float:
	return maxi(mod(Ability.Stat.STR), 0) * Tuning.SHRED_PER_STR
## DEX / INT: fraction of this unit's physical / magical damage that skips the defense pool.
func pierce_fraction(type: int) -> float:
	var physical := type == Ability.DamageType.PHYSICAL
	var raw := maxi(mod(Ability.Stat.DEX), 0) * Tuning.PIERCE_PER_DEX if physical else maxi(mod(Ability.Stat.INT), 0) * Tuning.MAGIC_PEN_PER_INT
	return minf(raw, Tuning.PEN_MAX)
## Part of `amount` that `attacker` sends straight to Core Health. 0 for a null attacker.
func pierced_amount(attacker, amount: int, type: int) -> int:  # attacker: Unit or null
	if attacker == null:
		return 0
	return mini(floori(amount * attacker.pierce_fraction(type)), amount)
## WIS: fraction of incoming impact this unit shrugs off.
func resolve() -> float:
	return minf(maxi(mod(Ability.Stat.WIS), 0) * Tuning.RESOLVE_PER_WIS, Tuning.RESOLVE_MAX)
## CON: extra magical impact needed per Fracture stack (0.16 = +16%).
func fracture_threshold_bonus() -> float:
	return minf(maxi(mod(Ability.Stat.CON), 0) * Tuning.FRACTURE_THRESHOLD_PER_CON, Tuning.FRACTURE_THRESHOLD_BONUS_MAX)
## Phase 2. Called on the TARGET. Evaluates Overload -> Breach -> Disrupt and stops at the first
## tier that applies. Returns {tier, effect, stacks_consumed, resistance_delta}.
func apply_cascading_status(category: int) -> Dictionary:
	var physical := category == StatusCategory.PHYSICAL
	var stacks := armor_shred_stacks if physical else fracture_stacks
	var defense := physical_armor if physical else magic_barrier
	var result := {"tier": StatusTier.NONE, "effect": &"", "stacks_consumed": 0, "resistance_delta": 0.0}
	# Tier 3 Overload: the stack check. Ignores the defense pool entirely.
	if stacks >= Tuning.OVERLOAD_STACK_COST:
		if physical:
			armor_shred_stacks -= Tuning.OVERLOAD_STACK_COST
		else:
			fracture_stacks -= Tuning.OVERLOAD_STACK_COST
		var effect: StringName = Tuning.EFFECT_OVERLOAD[category]
		statuses[effect] = Tuning.OVERLOAD_TURNS
		result["tier"] = StatusTier.OVERLOAD
		result["effect"] = effect
		result["stacks_consumed"] = Tuning.OVERLOAD_STACK_COST
		return result
	# Tier 2 Breach: enough stacks (but not enough for Overload).
	if stacks >= Tuning.BREACH_STACK_REQUIREMENT:
		var effect: StringName = Tuning.EFFECT_BREACH[category]
		statuses[effect] = Tuning.BREACH_TURNS
		result["tier"] = StatusTier.BREACH
		result["effect"] = effect
		return result
	# Tier 1 Disrupt: guaranteed fallback. Strips the OPPOSITE resistance to reward hybrid parties.
	var old_value := magic_resistance if physical else physical_resistance
	var new_value := maxf(old_value - Tuning.DISRUPT_RESISTANCE_REDUCTION, Tuning.RESISTANCE_MIN)
	if physical:
		magic_resistance = new_value
	else:
		physical_resistance = new_value
	result["tier"] = StatusTier.DISRUPT
	result["effect"] = &"disrupt"
	result["resistance_delta"] = new_value - old_value
	return result
## Turn start: action = bonus = reaction = 1, movement = MOVE.
func start_turn() -> void:
	# Unfinished Armor Shred / Fracture progress (less than one full threshold) does not survive
	# into the unit's own turn. Earned stacks are kept.
	physical_impact_pool = 0.0
	magic_impact_pool = 0.0
	ap = minf(ap + Tuning.AP_REGEN, max_ap)
	movement = move_range
	_tick_cooldowns()
	_tick_statuses()
## Statuses last N of this unit's own turns, then drop.
func _tick_statuses() -> void:
	for id: StringName in statuses.keys():
		var left: int = int(statuses[id]) - 1
		if left <= 0:
			statuses.erase(id)
		else:
			statuses[id] = left
func _tick_cooldowns() -> void:
	for a: Ability in cooldowns.keys():
		var left: int = cooldowns[a] - 1
		if left <= 0:
			cooldowns.erase(a)
		else:
			cooldowns[a] = left
## True when this unit has `cost` AP to spend.
func can_afford(cost: float) -> bool:
	return ap >= cost
## Base-tier check: enough AP to start using `a` at all.
func can_use(a: Ability) -> bool:
	return is_available(a) and not on_cooldown(a) and can_afford(a.ap_cost_for_tier(1))
## A learned skill / spell that is not in a memory slot can't be used (Divinity: Original Sin 2 style).
## Weapon attacks come from gear, not from learning, so they are always available.
func is_available(a: Ability) -> bool:
	return not _innate_abilities.has(a) or _memorized.has(a)
## Highest tier (1..max_tier) of `a` this unit can pay for right now, or 0 if it can't use it at all.
func max_affordable_tier(a: Ability, max_tier: int = 3) -> int:
	var best := 0
	if not is_available(a) or on_cooldown(a):
		return best
	for tier in range(1, max_tier + 1):
		if can_afford(a.ap_cost_for_tier(tier)):
			best = tier
	return best
## Pays for one use of `a` at `tier`. Callers check can_afford() first.
func spend(a: Ability, tier: int = 1) -> void:
	ap = maxf(ap - a.ap_cost_for_tier(tier), 0.0)
	# +1: the tick at the start of this unit's next turn eats one, so cooldown 1 skips one turn.
	var cd := a.cooldown_turns
	if cd > 0:
		cooldowns[a] = cd + 1
```

=== scripts/battle/unit_data.gd ===
```gdscript
extends Resource
const Ability = preload("res://scripts/battle/ability.gd")
const Item = preload("res://scripts/inventory/item.gd")
@export var display_name: String = ""
@export var max_hp: int = 10
@export var ac: int = 10
@export var prof: int = 2
@export var str_mod: int = 0
@export var dex_mod: int = 0
@export var con_mod: int = 0
@export var int_mod: int = 0
@export var wis_mod: int = 0
## Ablative defense pools (soak damage before Core Health) and damage resistance as a fraction:
## 0.25 = 25% less damage of that type, negative = vulnerable.
@export var physical_armor: int = 0
@export var magic_barrier: int = 0
@export var physical_resistance: float = 0.0
@export var magic_resistance: float = 0.0
@export var spd: int = 10
@export var move: int = 4
@export var jump: int = 1
@export var abilities: Array[Ability] = []
## Max learned skills / spells at once (weapon attacks and gear use none). -1 = CombatTuning.DEFAULT_SKILL_SLOTS.
@export var skill_slots: int = -1
## Ranks in each skill discipline: id (&"rogue", &"cinder", ...) -> rank. Missing = 0. A SkillDef needs a rank
## here ("Requires 2 Rogue"). Attributes are not checked. See scripts/skills/discipline.gd.
@export var discipline_ranks: Dictionary = {}
## Worn at battle start. Weapon attacks come ONLY from worn weapons; the abilities above are for
## spells and class skills that stay no matter what is equipped. Don't list weapon attacks there.
@export var starting_equipment: Array[Item] = []
```

=== scripts/battle/unit_sprites.gd ===
```gdscript
extends RefCounted
## Which character of the sprite sheet draws which unit, and which frame to show.
##
## Sheet layout (RPG-Maker style, "Adventure Begins" characters): every frame is 32x32 with the
## character's feet on the bottom row. A character is a block of 3 frames across (0 and 2 are the
## two walking steps, 1 is standing) by 4 rows down: front (faces the camera), left, right, back.
## `block` is the block's top-left corner in FRAMES (column, row) on its sheet.
##
## To give a unit other art, change its entry in CHARACTERS (key = the unit .tres file name).
## Units without an entry get the generated placeholder blob from stage_3d.gd.
const FRAME := 32
const FRAMES_ACROSS := 3
const IDLE_FRAME := 1
const STEP_FRAMES: Array[int] = [0, 2]
enum Row { FRONT, LEFT, RIGHT, BACK }
const SHEET := "res://art/units/Adv_Adv_demo.png"
## Same sheet block for the goblin, hue-shifted green (tools/make_goblin_green.py).
const SHEET_GOBLIN_GREEN := "res://art/units/Adv_Adv_demo_goblin_green.png"
## Not used by any unit yet: the pink-hat mushroom monster at block (3, 4) and the hooded figure at (9, 0).
const CHARACTERS := {
	"fighter": {"sheet": SHEET, "block": Vector2i(0, 4)},        # armored knight (helm, red cape)
	"mage": {"sheet": SHEET, "block": Vector2i(0, 0)},           # blue-haired mage in robes
	"ranger": {"sheet": SHEET, "block": Vector2i(3, 0)},         # the girl with the red hair
	"orc": {"sheet": SHEET, "block": Vector2i(6, 0)},            # stocky brown brute
	"goblin": {"sheet": SHEET, "block": Vector2i(6, 4)},         # gold goblin
	"goblin_archer": {"sheet": SHEET_GOBLIN_GREEN, "block": Vector2i(0, 0)},
}
## sheet path -> Texture2D, and (sheet path + block) -> visible height in pixels.
static var _textures: Dictionary = {}
static var _body_px: Dictionary = {}
static func has_character(file_name: String) -> bool:
	return CHARACTERS.has(file_name)
## The sheet texture for a unit, or null when it has no entry / the file is missing or not imported yet.
static func sheet_for(file_name: String) -> Texture2D:
	if not CHARACTERS.has(file_name):
		return null
	var path: String = CHARACTERS[file_name]["sheet"]
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _textures[path]
## Region of the sheet to show: `row` is a Row, `frame` 0..2.
static func frame_rect(file_name: String, row: int, frame: int) -> Rect2:
	var block: Vector2i = CHARACTERS[file_name]["block"]
	return Rect2((block.x + frame) * FRAME, (block.y + row) * FRAME, FRAME, FRAME)
## Height of the drawn character in pixels (top opaque row of the standing front frame down to the
## feet), used to aim hits and numbers at the chest instead of at the middle of the 32 px frame.
static func body_height_px(file_name: String) -> int:
	var tex := sheet_for(file_name)
	if tex == null:
		return FRAME
	var path: String = CHARACTERS[file_name]["sheet"]
	var key := "%s:%s" % [path, CHARACTERS[file_name]["block"]]
	if _body_px.has(key):
		return _body_px[key]
	var height := FRAME
	var img := tex.get_image()
	if img != null and not img.is_empty():
		var r := frame_rect(file_name, Row.FRONT, IDLE_FRAME)
		for y in FRAME:
			var seen := false
			for x in FRAME:
				if img.get_pixel(int(r.position.x) + x, int(r.position.y) + y).a > 0.0:
					seen = true
					break
			if seen:
				height = FRAME - y
				break
	_body_px[key] = height
	return height
## Which Row shows a unit heading `facing` (world x/z direction) to a camera looking along `cam_forward`
## (world x/z, normalised). Only the front and back rows are used: a unit heading away from the camera
## shows its back, anything else shows its front. The sheet's left / right rows are ignored on purpose.
static func row_for(facing: Vector2, cam_forward: Vector2) -> int:
	return Row.BACK if facing.dot(cam_forward) > 0.05 else Row.FRONT
```

=== scripts/inventory/equipment.gd ===
```gdscript
extends RefCounted
## What one unit wears: 13 fixed paper-doll slots (9 gear + 4 consumable) and the rules that keep them consistent.
## Pure logic, no nodes. The UI listens to slot_changed and calls try_equip / unequip.
##
## This class never keeps an item it displaces. Every call hands displaced items back
## (Result.displaced, or unequip's return value) so the caller can put them in the bag.
## preview() runs an equip on a copy first, to see what would come off.
const Ability = preload("res://scripts/battle/ability.gd")
const Item = preload("res://scripts/inventory/item.gd")
## Fired whenever a slot's item or lock state changes.
signal slot_changed(slot: int)
enum Slot { NONE = -1, HEAD, TORSO, LEGS, BRACE, MAIN_HAND, OFF_HAND, RING_1, RING_2, AMULET, CONSUMABLE_1, CONSUMABLE_2, CONSUMABLE_3, CONSUMABLE_4 }
enum SlotState { UNLOCKED, LOCKED }
## Paper-doll left column.
const ARMOR_SLOTS: Array[int] = [Slot.HEAD, Slot.TORSO, Slot.LEGS, Slot.BRACE]
## Paper-doll right column.
const GEAR_SLOTS: Array[int] = [Slot.MAIN_HAND, Slot.OFF_HAND, Slot.RING_1, Slot.RING_2, Slot.AMULET]
## Paper-doll consumable row (under the torso).
const CONSUMABLE_SLOTS: Array[int] = [Slot.CONSUMABLE_1, Slot.CONSUMABLE_2, Slot.CONSUMABLE_3, Slot.CONSUMABLE_4]
const ALL_SLOTS: Array[int] = [
	Slot.HEAD, Slot.TORSO, Slot.LEGS, Slot.BRACE,
	Slot.MAIN_HAND, Slot.OFF_HAND, Slot.RING_1, Slot.RING_2, Slot.AMULET,
	Slot.CONSUMABLE_1, Slot.CONSUMABLE_2, Slot.CONSUMABLE_3, Slot.CONSUMABLE_4,
]
## Outcome of an equip attempt.
class Result extends RefCounted:
	var ok: bool = false
	## Slot the item ended up in (-1 when it failed).
	var slot: int = -1
	## Items that were taken off to make room, in the order they came off. Caller owns them now.
	var displaced: Array = []
	## Why it failed; empty on success.
	var reason: String = ""
## The wearer's stat mods (STR, DEX, CON, INT, WIS), set by Unit. Empty = no stat check (demo / tests).
var mods: Array[int] = []
var _items: Dictionary = {}   # Slot -> Item or null
var _states: Dictionary = {}  # Slot -> SlotState
func _init() -> void:
	for s in ALL_SLOTS:
		_items[s] = null
		_states[s] = SlotState.UNLOCKED
# --- static lookups -----------------------------------------------------------
static func slot_label(slot: int) -> String:
	match slot:
		Slot.HEAD: return "Head"
		Slot.TORSO: return "Torso"
		Slot.LEGS: return "Legs"
		Slot.BRACE: return "Brace"
		Slot.MAIN_HAND: return "Main Hand"
		Slot.OFF_HAND: return "Off Hand"
		Slot.RING_1: return "Ring 1"
		Slot.RING_2: return "Ring 2"
		Slot.AMULET: return "Amulet"
		Slot.CONSUMABLE_1: return "Consumable 1"
		Slot.CONSUMABLE_2: return "Consumable 2"
		Slot.CONSUMABLE_3: return "Consumable 3"
		Slot.CONSUMABLE_4: return "Consumable 4"
	return "?"
static func is_ring_slot(slot: int) -> bool:
	return slot == Slot.RING_1 or slot == Slot.RING_2
static func is_consumable_slot(slot: int) -> bool:
	return CONSUMABLE_SLOTS.has(slot)
## The one slot an armor piece or amulet fits. NONE for weapons, rings and consumables (they have a choice).
static func fixed_slot_for(item_type: int) -> int:
	match item_type:
		Item.ItemType.HEAD: return Slot.HEAD
		Item.ItemType.TORSO: return Slot.TORSO
		Item.ItemType.LEGS: return Slot.LEGS
		Item.ItemType.BRACE: return Slot.BRACE
		Item.ItemType.AMULET: return Slot.AMULET
	return Slot.NONE
# --- queries ------------------------------------------------------------------
## "" when the wearer's stats meet the item's requirements, else why not ("Needs STR 2 (has 1).").
func requirement_error(item: Item) -> String:
	if item == null or mods.is_empty():
		return ""
	var reqs := item.requirements()
	for i in reqs.size():
		if i < mods.size() and mods[i] < reqs[i]:
			return "%s needs %s %d (has %d)." % [item.display_name, Item.STAT_LABELS[i], reqs[i], mods[i]]
	return ""
func meets_requirements(item: Item) -> bool:
	return requirement_error(item) == ""
func get_item(slot: int) -> Item:
	return _items.get(slot)
func get_state(slot: int) -> int:
	return _states.get(slot, SlotState.UNLOCKED)
func is_locked(slot: int) -> bool:
	return get_state(slot) == SlotState.LOCKED
## Could this item go in this slot (ignoring what is already there)?
## A locked Off Hand still accepts: equipping into it bumps the two-hander (Rule 3).
## A two-hander accepts MainHand or OffHand because Rule 1 redirects it to MainHand.
func can_equip(item: Item, slot: int) -> bool:
	if item == null or not ALL_SLOTS.has(slot):
		return false
	if item.is_weapon():
		match item.handedness:
			Item.Handedness.TWO_HANDED:
				return slot == Slot.MAIN_HAND or slot == Slot.OFF_HAND
			Item.Handedness.OFF_HAND_ONLY:
				return slot == Slot.OFF_HAND
		return slot == Slot.MAIN_HAND or slot == Slot.OFF_HAND
	if item.item_type == Item.ItemType.RING:
		return is_ring_slot(slot)
	if item.item_type == Item.ItemType.CONSUMABLE:
		return is_consumable_slot(slot)
	return fixed_slot_for(item.item_type) == slot
## Where the next ring goes: Ring 1 if empty, else Ring 2 if empty,
## else (both full) the ring slot the player has selected.
func pick_ring_slot(selected_ring: int = Slot.RING_1) -> int:
	if _items[Slot.RING_1] == null:
		return Slot.RING_1
	if _items[Slot.RING_2] == null:
		return Slot.RING_2
	return selected_ring if is_ring_slot(selected_ring) else Slot.RING_1
## Where the next consumable goes: the first empty consumable slot, else `target_slot` if it is one
## (replacing what is there), else Consumable 1.
func pick_consumable_slot(target_slot: int = Slot.NONE) -> int:
	if is_consumable_slot(target_slot) and _items[target_slot] == null:
		return target_slot
	for s in CONSUMABLE_SLOTS:
		if _items[s] == null:
			return s
	return target_slot if is_consumable_slot(target_slot) else Slot.CONSUMABLE_1
## Every attack the worn weapons grant.
func granted_abilities() -> Array[Ability]:
	var out: Array[Ability] = []
	for s in ALL_SLOTS:
		var item: Item = _items[s]
		if item != null and item.ability != null:
			out.append(item.ability)
	return out
## Sum of one defense property ("physical_armor" or "magic_barrier")
## over everything worn.
func total_defense(property: StringName) -> float:
	var total := 0.0
	for s in ALL_SLOTS:
		var item: Item = _items[s]
		if item != null:
			total += float(item.get(property))
	return total
## What equipping `item` would do, without doing it: the same rules run on a throwaway copy, so the answer
## (ok, reason, displaced) can never drift from try_equip. Lets the UI check there is bag room for what comes off.
func preview(item: Item, target_slot: int = Slot.NONE, selected_ring: int = Slot.RING_1) -> Result:
	var copy = get_script().new()
	copy.mods = mods
	copy._items = _items.duplicate()
	copy._states = _states.duplicate()
	return copy.try_equip(item, target_slot, selected_ring)
# --- equip / unequip ----------------------------------------------------------
## Generic entry point. Weapons go through try_equip_weapon, rings through the dynamic ring rule,
## consumables to the first free consumable slot (or the one dropped on),
## everything else to its fixed slot.
## target_slot: where the player dropped it, or NONE for "just equip it" (double-click).
## A ring dropped on a specific ring slot goes there; otherwise the dynamic rule picks the slot.
## selected_ring: which ring slot is highlighted, used only when both rings are full.
func try_equip(item: Item, target_slot: int = Slot.NONE, selected_ring: int = Slot.RING_1) -> Result:
	if item == null:
		return _fail("No item.")
	var req_error := requirement_error(item)
	if req_error != "":
		return _fail(req_error)
	if item.is_weapon():
		return try_equip_weapon(item, target_slot)
	if item.item_type == Item.ItemType.RING:
		var ring_slot: int = target_slot if is_ring_slot(target_slot) else pick_ring_slot(selected_ring)
		return _place(item, ring_slot)
	if item.item_type == Item.ItemType.CONSUMABLE:
		return _place(item, pick_consumable_slot(target_slot))
	var fixed: int = fixed_slot_for(item.item_type)
	if target_slot != Slot.NONE and target_slot != fixed:
		return _fail("%s does not fit the %s slot." % [item.display_name, slot_label(target_slot)])
	return _place(item, fixed)
## Weapon conflict rules. target_slot NONE means "default": MainHand for one-handers,
## OffHand for off-hand-only items. A two-hander ignores target_slot entirely.
func try_equip_weapon(weapon: Item, target_slot: int) -> Result:
	if weapon == null or not weapon.is_weapon():
		return _fail("Not a weapon.")
	var result := Result.new()
	# Rule 1: two-handed. Forced to MainHand, clears both hands, locks OffHand.
	if weapon.handedness == Item.Handedness.TWO_HANDED:
		result.slot = Slot.MAIN_HAND
		_take_into(result, Slot.MAIN_HAND)
		_take_into(result, Slot.OFF_HAND)
		_set_item(Slot.MAIN_HAND, weapon)
		_set_state(Slot.OFF_HAND, SlotState.LOCKED)
		result.ok = true
		return result
	var dest: int = target_slot
	if weapon.handedness == Item.Handedness.OFF_HAND_ONLY:
		if dest == Slot.NONE:
			dest = Slot.OFF_HAND
		if dest != Slot.OFF_HAND:
			return _fail("%s can only go in the Off Hand." % weapon.display_name)
	else:
		if dest == Slot.NONE:
			dest = Slot.MAIN_HAND
		if dest != Slot.MAIN_HAND and dest != Slot.OFF_HAND:
			return _fail("%s needs a hand slot." % weapon.display_name)
	# Rules 2 and 3: if MainHand holds a two-hander, it comes off and OffHand unlocks first.
	var main: Item = _items[Slot.MAIN_HAND]
	if main != null and main.is_two_handed():
		_take_into(result, Slot.MAIN_HAND)
		_set_state(Slot.OFF_HAND, SlotState.UNLOCKED)
	# Then equip, replacing whatever is in the destination.
	_take_into(result, dest)
	_set_item(dest, weapon)
	result.slot = dest
	result.ok = true
	return result
## Take the item out of a slot and hand it back (null if the slot was empty).
## Removing a two-hander unlocks the Off Hand.
func unequip(slot: int) -> Item:
	var item: Item = _items.get(slot)
	if item == null:
		return null
	_set_item(slot, null)
	if slot == Slot.MAIN_HAND and item.is_two_handed():
		_set_state(Slot.OFF_HAND, SlotState.UNLOCKED)
	return item
# --- internals ----------------------------------------------------------------
func _place(item: Item, slot: int) -> Result:
	if not can_equip(item, slot):
		return _fail("%s does not fit the %s slot." % [item.display_name, slot_label(slot)])
	var result := Result.new()
	_take_into(result, slot)
	_set_item(slot, item)
	result.slot = slot
	result.ok = true
	return result
func _fail(reason: String) -> Result:
	var result := Result.new()
	result.reason = reason
	return result
## Move whatever is in `slot` onto result.displaced.
func _take_into(result: Result, slot: int) -> void:
	var old: Item = _items[slot]
	if old == null:
		return
	_set_item(slot, null)
	result.displaced.append(old)
func _set_item(slot: int, item: Item) -> void:
	if _items[slot] == item:
		return
	_items[slot] = item
	slot_changed.emit(slot)
func _set_state(slot: int, state: int) -> void:
	if _states[slot] == state:
		return
	_states[slot] = state
	slot_changed.emit(slot)
```

=== scripts/inventory/inventory.gd ===
```gdscript
extends RefCounted
## The party's bag, Diablo 2 style: a grid of COLS x ROWS cells and items that each cover a rectangle of cells
## (Item.bag_size()). Pure logic, no nodes.
##
## An item is in the bag OR worn, never both: equipping takes it out of the grid, unequipping puts it back. Whatever
## an equip pushes off a slot has to fit in the grid, so callers ask can_fit_all() / find_space() first.
## Each Placement is one stack position. Two copies of the same Item resource are two placements.
const Item = preload("res://scripts/inventory/item.gd")
## Fired whenever a placement is added, moved or removed.
signal changed
const COLS := 8
const ROWS := 8
const NO_SPACE := Vector2i(-1, -1)
## One item and the top-left cell it sits on.
class Placement extends RefCounted:
	var item: Item
	var pos: Vector2i
	func _init(p_item: Item, p_pos: Vector2i) -> void:
		item = p_item
		pos = p_pos
	func size() -> Vector2i:
		return item.bag_size()
	func rect() -> Rect2i:
		return Rect2i(pos, item.bag_size())
var _placements: Array[Placement] = []
# --- queries ------------------------------------------------------------------
func placements() -> Array[Placement]:
	return _placements
## The placement covering `cell`, or null.
func placement_at(cell: Vector2i) -> Placement:
	for p in _placements:
		if p.rect().has_point(cell):
			return p
	return null
## Some placement of `item` (copies are interchangeable), or null.
func placement_of(item: Item) -> Placement:
	for p in _placements:
		if p.item == item:
			return p
	return null
## Does `item` fit with its top-left on `pos`? `ignoring` is a placement treated as already lifted out
## (the one being moved, or the one being equipped).
func can_place(item: Item, pos: Vector2i, ignoring: Placement = null) -> bool:
	return _fits(_occupancy(ignoring), item.bag_size(), pos)
## First free top-left (row by row) where `item` fits, or NO_SPACE.
func find_space(item: Item, ignoring: Placement = null) -> Vector2i:
	return _first_fit(_occupancy(ignoring), item.bag_size())
## Would every item in `items` fit together, placed one after another with the same first-fit rule add() uses?
func can_fit_all(items: Array, ignoring: Placement = null) -> bool:
	var occ := _occupancy(ignoring)
	for item: Item in items:
		var spot := _first_fit(occ, item.bag_size())
		if spot == NO_SPACE:
			return false
		_mark(occ, item.bag_size(), spot)
	return true
# --- changes ------------------------------------------------------------------
## Puts `item` with its top-left on `pos`. Null when it does not fit.
func place(item: Item, pos: Vector2i) -> Placement:
	if not can_place(item, pos):
		return null
	var p := Placement.new(item, pos)
	_placements.append(p)
	changed.emit()
	return p
## Puts `item` in the first free spot. Null when the bag has no room.
func add(item: Item) -> Placement:
	var spot := find_space(item)
	if spot == NO_SPACE:
		return null
	return place(item, spot)
func remove(p: Placement) -> void:
	if _placements.has(p):
		_placements.erase(p)
		changed.emit()
## Moves a placement to a new top-left. False (and nothing changes) when it does not fit there.
func move(p: Placement, pos: Vector2i) -> bool:
	if not can_place(p.item, pos, p):
		return false
	p.pos = pos
	changed.emit()
	return true
# --- grid helpers -------------------------------------------------------------
## One flag per cell, true = taken. `ignoring`'s cells count as free.
func _occupancy(ignoring: Placement = null) -> PackedByteArray:
	var occ := PackedByteArray()
	occ.resize(COLS * ROWS)
	for p in _placements:
		if p != ignoring:
			_mark(occ, p.size(), p.pos)
	return occ
static func _mark(occ: PackedByteArray, size: Vector2i, pos: Vector2i) -> void:
	for y in size.y:
		for x in size.x:
			occ[(pos.y + y) * COLS + pos.x + x] = 1
static func _fits(occ: PackedByteArray, size: Vector2i, pos: Vector2i) -> bool:
	if pos.x < 0 or pos.y < 0 or pos.x + size.x > COLS or pos.y + size.y > ROWS:
		return false
	for y in size.y:
		for x in size.x:
			if occ[(pos.y + y) * COLS + pos.x + x] != 0:
				return false
	return true
static func _first_fit(occ: PackedByteArray, size: Vector2i) -> Vector2i:
	for y in ROWS - size.y + 1:
		for x in COLS - size.x + 1:
			if _fits(occ, size, Vector2i(x, y)):
				return Vector2i(x, y)
	return NO_SPACE
```

=== scripts/inventory/item.gd ===
```gdscript
extends Resource
## One equippable thing. ItemType decides which paper-doll slot it fits;
## Handedness only matters for weapons.
const Ability = preload("res://scripts/battle/ability.gd")
enum ItemType { WEAPON, HEAD, TORSO, LEGS, BRACE, RING, AMULET, CONSUMABLE }
enum Handedness { ONE_HANDED, TWO_HANDED, OFF_HAND_ONLY }
const TYPE_NAMES: Array[String] = ["Weapon", "Head", "Torso", "Legs", "Brace", "Ring", "Amulet", "Consumable"]
const HAND_NAMES: Array[String] = ["One-handed", "Two-handed", "Off-hand only"]
@export var display_name: String = ""
@export var item_type: ItemType = ItemType.WEAPON
## Weapons only. OFF_HAND_ONLY is for shields and tomes.
@export var handedness: Handedness = Handedness.ONE_HANDED
@export var icon: Texture2D
## The attack a weapon grants its wearer (same Ability type the battle code already uses).
@export var ability: Ability
@export_multiline var description: String = ""
## Cells the item covers in the bag (width, height). Leave at 0, 0 to use the default for its type (see bag_size()).
@export var grid_size: Vector2i = Vector2i.ZERO
## Health pools granted while worn: Physical Armor = physical health, Magic Barrier = magic health.
## Armor gives Physical Armor, magical gear gives Magic Barrier. They add up across all worn gear.
@export_group("Defense")
@export var physical_armor: int = 0
@export var magic_barrier: int = 0
## Minimum stat MODS (STR, DEX, CON, INT, WIS) the wearer needs to equip this. 0 = no requirement.
@export_group("Requirements")
@export var req_str: int = 0
@export var req_dex: int = 0
@export var req_con: int = 0
@export var req_int: int = 0
@export var req_wis: int = 0
const STAT_LABELS: Array[String] = ["STR", "DEX", "CON", "INT", "WIS"]
## Required mod per stat, in Ability.Stat order (STR, DEX, CON, INT, WIS).
func requirements() -> Array[int]:
	return [req_str, req_dex, req_con, req_int, req_wis]
## "STR 2, INT 1" for tooltips; empty when the item asks for nothing.
func requirement_summary() -> String:
	var parts: Array[String] = []
	var reqs := requirements()
	for i in reqs.size():
		if reqs[i] > 0:
			parts.append("%s %d" % [STAT_LABELS[i], reqs[i]])
	return ", ".join(parts)
## Bag footprint in cells: grid_size when set, else a default by type (swords tall and thin, armor chunky, rings and consumables one cell).
func bag_size() -> Vector2i:
	if grid_size.x > 0 and grid_size.y > 0:
		return grid_size
	match item_type:
		ItemType.WEAPON:
			match handedness:
				Handedness.TWO_HANDED:
					return Vector2i(2, 4)
				Handedness.OFF_HAND_ONLY:
					return Vector2i(2, 3)
			return Vector2i(1, 3)
		ItemType.HEAD, ItemType.LEGS:
			return Vector2i(2, 2)
		ItemType.TORSO:
			return Vector2i(2, 3)
		ItemType.BRACE:
			return Vector2i(2, 1)
	return Vector2i(1, 1)
func is_weapon() -> bool:
	return item_type == ItemType.WEAPON
func is_two_handed() -> bool:
	return is_weapon() and handedness == Handedness.TWO_HANDED
## "Two-handed weapon", "Ring", ... for tooltips.
func kind_label() -> String:
	if is_weapon():
		return "%s weapon" % HAND_NAMES[handedness]
	return TYPE_NAMES[item_type]
## "+8 Physical Armor" for tooltips; empty when the item grants no defense.
func defense_summary() -> String:
	var parts: Array[String] = []
	if physical_armor != 0:
		parts.append("%+d Physical Armor" % physical_armor)
	if magic_barrier != 0:
		parts.append("%+d Magic Barrier" % magic_barrier)
	return ", ".join(parts)
```

=== scripts/skills/discipline.gd ===
```gdscript
extends RefCounted
## The eight skill disciplines, the attribute each one runs on, and the archetypes (skill schools) inside them.
## Pure data. A unit's rank in a discipline lives on UnitData.discipline_ranks.
##
## Learning a SkillDef needs only the discipline rank ("Requires 2 Rogue"), so a unit can freely cross-class:
## a Fighter with 2 Rogue ranks can learn Rogue skills. The stat is what the discipline's skills scale with.
const Ability = preload("res://scripts/battle/ability.gd")
enum Branch { COMBAT, TECHNIQUES, ARCANE, DIVINE }
## discipline id -> definition. `archetypes` is ordered; each has a short design blurb for tooltips / UI.
const DEFS := {
	&"warrior": {
		"name": "Warrior", "branch": Branch.COMBAT, "stat": Ability.Stat.STR,
		"blurb": "Frontline survivability, physical dominance and stacking Armor Shred.",
		"archetypes": {
			&"vanguard": {"name": "Vanguard", "blurb": "Mobile initiators: leap into the fray, AoE crowd control, baseline Shred."},
			&"sentinel": {"name": "Sentinel", "blurb": "Immovable protectors: taunts, intercepts and chokepoint anchors. Scales with CON and STR."},
		},
	},
	&"rogue": {
		"name": "Rogue", "branch": Branch.TECHNIQUES, "stat": Ability.Stat.DEX,
		"blurb": "Mobility, positioning and exploiting Advantage to pierce physical defenses.",
		"archetypes": {
			&"assassin": {"name": "Assassin", "blurb": "Precision burst from stealth, backstabs and Flanking."},
			&"skirmisher": {"name": "Skirmisher", "blurb": "Hit-and-run momentum fighters: sidearms, vaults and shoves into hazards."},
		},
	},
	&"ranger": {
		"name": "Ranger", "branch": Branch.TECHNIQUES, "stat": Ability.Stat.DEX,
		"blurb": "Mobility, positioning and exploiting Advantage to pierce physical defenses.",
		"archetypes": {
			&"deadeye": {"name": "Deadeye", "blurb": "Pure ranged hyper-carry. High Ground Advantage and frontline protection."},
			&"pathfinder": {"name": "Pathfinder", "blurb": "Grid control: traps, difficult terrain and Overwatch reaction shots."},
		},
	},
	&"tempest": {
		"name": "Tempest", "branch": Branch.ARCANE, "stat": Ability.Stat.INT,
		"blurb": "Wind and lightning. Artillery: extreme-range bombardment, chain lightning, updrafts.",
		"archetypes": {&"tempest": {"name": "Tempest", "blurb": "The artillery school."}},
	},
	&"torrent": {
		"name": "Torrent", "branch": Branch.ARCANE, "stat": Ability.Stat.INT,
		"blurb": "Water and ice. Soak a target, then shatter its Magic Barrier with one glacial spike.",
		"archetypes": {&"torrent": {"name": "Torrent", "blurb": "The execution school."}},
	},
	&"cinder": {
		"name": "Cinder", "branch": Branch.ARCANE, "stat": Ability.Stat.INT,
		"blurb": "Fire. Close-quarters battlemage: auras, sweeping arcs of flame, burning tiles.",
		"archetypes": {&"cinder": {"name": "Cinder", "blurb": "The close-quarters battlemage school."}},
	},
	&"verdant": {
		"name": "Verdant", "branch": Branch.DIVINE, "stat": Ability.Stat.WIS,
		"blurb": "Grass and nature. Healing flora, cleansing, and vines that raise Resolve.",
		"archetypes": {&"verdant": {"name": "Verdant", "blurb": "The enchanter and protection school."}},
	},
	&"tremor": {
		"name": "Tremor", "branch": Branch.DIVINE, "stat": Ability.Stat.WIS,
		"blurb": "Rock and earth. Pillars, mud hazards and quakes that stack Fracture on casters.",
		"archetypes": {&"tremor": {"name": "Tremor", "blurb": "The disruptor and grid control school."}},
	},
}
const BRANCH_NAMES := {
	Branch.COMBAT: "Combat", Branch.TECHNIQUES: "Techniques",
	Branch.ARCANE: "Arcane Skill Attributes", Branch.DIVINE: "Divine Skill Attributes",
}
static func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in DEFS.keys():
		out.append(id)
	return out
static func exists(id: StringName) -> bool:
	return DEFS.has(id)
static func display_name(id: StringName) -> String:
	return String(DEFS[id]["name"]) if DEFS.has(id) else String(id).capitalize()
## The Ability.Stat this discipline is built on (Warrior = STR, Rogue / Ranger = DEX, ...).
static func stat_of(id: StringName) -> int:
	return int(DEFS[id]["stat"]) if DEFS.has(id) else Ability.Stat.STR
static func branch_of(id: StringName) -> int:
	return int(DEFS[id]["branch"]) if DEFS.has(id) else Branch.COMBAT
static func archetype_ids(id: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	if DEFS.has(id):
		for a: StringName in DEFS[id]["archetypes"].keys():
			out.append(a)
	return out
static func archetype_name(id: StringName, archetype: StringName) -> String:
	if DEFS.has(id) and DEFS[id]["archetypes"].has(archetype):
		return String(DEFS[id]["archetypes"][archetype]["name"])
	return String(archetype).capitalize()
static func stat_letters(stat: int) -> String:
	return String(Ability.Stat.keys()[stat])
```

=== scripts/skills/skill_catalog.gd ===
```gdscript
extends RefCounted
## Every learnable skill, as data. Two per archetype to start (a rank 1 skill and a rank 2 skill).
## Add one by appending a row to ROWS. Numbers are first-pass: tune them here.
##
## Only mechanics the engine already has are used: damage dice / type, scaling, area, charge time,
## cooldown, and the status riders on SkillDef (exposed / restrained / wet). Effects the engine can't do yet
## (leaps, taunts, stealth, terrain, pushes) are listed in docs/skills.md, not promised in the tooltips.
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const P := Ability.DamageType.PHYSICAL
const M := Ability.DamageType.MAGICAL
const ATK := Ability.Roll.ATTACK
const SAVE := Ability.Roll.SAVE
const AUTO := Ability.Roll.AUTO
const STR := Ability.Stat.STR
const DEX := Ability.Stat.DEX
const CON := Ability.Stat.CON
const INT := Ability.Stat.INT
const WIS := Ability.Stat.WIS
## id, name, discipline (primary), archetype, req_rank (rank in the primary discipline), roll, stat, save_stat, damage_type, dice, grade (Ability.Grade),
## range, area, charge_speed, cooldown, ap, extras{}  (extras "mem" = memory slots taken, 1..3; default 1)
static func _rows() -> Array:
	return [
		# --- Warrior / Vanguard (STR) ---
		[&"leaping_strike", "Leaping Strike", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d8", 4, 3, 0, 0, 1, 1.5,
			{"effect": "Strikes an enemy up to 3 tiles away for {dmg}. Builds Armor Shred."}],
		[&"shockwave_slam", "Shockwave Slam", &"warrior", &"vanguard", 2, SAVE, STR, DEX, P, "2d6", 3, 2, 1, 0, 2, 2.5,
			{"mem": 2, "effect": "Deals {dmg} to every unit within 1 tile of the target. Enemies hit are Restrained for 1 turn.",
			 "status": &"restrained", "turns": 1}],
		# --- Warrior / Sentinel (STR, scales CON) ---
		[&"iron_rebuke", "Iron Rebuke", &"warrior", &"sentinel", 1, ATK, CON, DEX, P, "1d6", 5, 1, 0, 0, 0, 1.5,
			{"effect": "A retaliating blow for {dmg}. Damage scales with CON."}],
		[&"anchor_smash", "Anchor Smash", &"warrior", &"sentinel", 2, ATK, STR, DEX, P, "1d10", 4, 1, 0, 0, 2, 2.0,
			{"mem": 2, "effect": "A crushing blow for {dmg}. The target is Exposed for 1 turn.", "status": &"exposed", "turns": 1}],
		# --- Rogue / Assassin (DEX) ---
		[&"backstab", "Backstab", &"rogue", &"assassin", 1, ATK, DEX, DEX, P, "2d6", 4, 1, 0, 0, 1, 1.5,
			{"effect": "A precise strike for {dmg}. Flanking gives it Advantage."}],
		[&"death_mark", "Death Mark", &"rogue", &"assassin", 2, ATK, DEX, DEX, P, "1d4", 2, 4, 0, 0, 2, 1.0,
			{"mem": 2, "effect": "Marks an enemy up to 4 tiles away for {dmg}. The target is Exposed for 2 turns, so attacks against it have Advantage.",
			 "status": &"exposed", "turns": 2}],
		# --- Rogue / Skirmisher (DEX) ---
		[&"skirmish_cut", "Skirmish Cut", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 3, 1, 0, 0, 0, 1.0,
			{"effect": "A quick cut for {dmg}. Cheap enough to use twice a turn."}],
		[&"sidearm_shot", "Sidearm Shot", &"rogue", &"skirmisher", 2, ATK, DEX, DEX, P, "1d6", 4, 4, 0, 0, 0, 1.0,
			{"mem": 2, "effect": "A mid-range shot for {dmg}.", "accuracy": 70}],
		# --- Ranger / Deadeye (DEX) ---
		[&"aimed_shot", "Aimed Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d10", 5, 8, 0, 0, 1, 2.0,
			{"effect": "A steady shot up to 8 tiles for {dmg}. High ground gives it Advantage."}],
		[&"headshot", "Headshot", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "2d8", 5, 7, 0, 0, 2, 3.0,
			{"mem": 3, "effect": "A devastating shot for {dmg}.", "accuracy": 65}],
		# --- Ranger / Pathfinder (DEX) ---
		[&"snare_shot", "Snare Shot", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d4", 2, 6, 0, 0, 1, 1.5,
			{"effect": "A pinning shot for {dmg}. The target is Restrained for 1 turn.", "status": &"restrained", "turns": 1}],
		[&"briar_trap", "Briar Trap", &"ranger", &"pathfinder", 2, SAVE, DEX, DEX, P, "1d8", 3, 5, 1, 25, 2, 2.0,
			{"mem": 2, "effect": "Lay a trap on a tile. It springs after a short delay, dealing {dmg} to every unit within 1 tile, who are then Restrained for 1 turn.",
			 "status": &"restrained", "turns": 1}],
		# --- Tempest (INT) ---
		[&"gale_lance", "Gale Lance", &"tempest", &"tempest", 1, SAVE, INT, DEX, M, "2d6", 4, 9, 0, 20, 0, 1.5,
			{"effect": "A long-range lance of wind for {dmg}."}],
		[&"static_field", "Static Field", &"tempest", &"tempest", 2, SAVE, INT, DEX, M, "1d8", 3, 7, 1, 16, 1, 2.5,
			{"mem": 2, "effect": "Charges a tile, then deals {dmg} to every unit within 1 tile."}],
		# --- Torrent (INT) ---
		[&"drench", "Drench", &"torrent", &"torrent", 1, AUTO, INT, DEX, M, "1d4", 2, 6, 0, 0, 0, 1.0,
			{"effect": "Soaks an enemy for {dmg}. Wet for 2 turns.", "status": &"wet", "turns": 2}],
		[&"glacial_spike", "Glacial Spike", &"torrent", &"torrent", 2, SAVE, INT, DEX, M, "3d8", 5, 6, 0, 14, 2, 3.0,
			{"mem": 3, "effect": "Hurls a spike of ice for {dmg}. A Wet target takes 50% more, which shatters Magic Barrier.",
			 "vs": &"wet", "vs_mult": 1.5}],
		# --- Cinder (INT) ---
		[&"flame_arc", "Flame Arc", &"cinder", &"cinder", 1, SAVE, INT, DEX, M, "2d6", 3, 2, 1, 0, 0, 1.5,
			{"effect": "A sweep of flame within 2 tiles, dealing {dmg} to every unit within 1 tile of the target. Allies and the caster are caught too."}],
		[&"pyre_burst", "Pyre Burst", &"cinder", &"cinder", 2, SAVE, INT, DEX, M, "3d6", 4, 3, 2, 18, 2, 3.0,
			{"mem": 3, "effect": "Ignites a tile, then deals {dmg} to every unit within 2 tiles. Allies and the caster are caught too."}],
		# --- Verdant (WIS) ---
		[&"thorn_lash", "Thorn Lash", &"verdant", &"verdant", 1, AUTO, WIS, DEX, M, "1d6", 3, 4, 0, 0, 0, 1.0,
			{"effect": "A whip of thorns for {dmg}. The target is Restrained for 1 turn.", "status": &"restrained", "turns": 1}],
		[&"vine_snare", "Vine Snare", &"verdant", &"verdant", 2, SAVE, WIS, STR, M, "1d8", 3, 5, 1, 0, 2, 2.5,
			{"mem": 2, "effect": "Vines burst up under every unit within 1 tile, dealing {dmg} and Restraining enemies for 2 turns.",
			 "status": &"restrained", "turns": 2}],
		# --- Tremor (WIS) ---
		[&"seismic_jolt", "Seismic Jolt", &"tremor", &"tremor", 1, AUTO, WIS, CON, M, "2d4", 3, 6, 1, 0, 0, 1.5,
			{"effect": "A jolt through the ground, dealing {dmg} to every unit within 1 tile. Magical damage builds Fracture."}],
		[&"rending_quake", "Rending Quake", &"tremor", &"tremor", 2, SAVE, WIS, CON, M, "2d6", 4, 5, 2, 14, 2, 3.0,
			{"mem": 3, "effect": "A localized quake that lands after a short delay, dealing {dmg} to every unit within 2 tiles. Heavy Fracture."}],
		# --- Hybrids: need ranks in several disciplines (cross-school). Primary discipline sets the stat. ---
		[&"steam_burst", "Steam Burst", &"cinder", &"cinder", 1, SAVE, INT, DEX, M, "2d8", 4, 5, 1, 18, 1, 2.5,
			{"mem": 2, "effect": "Fire meets water: scalds every unit within 1 tile of a charged tile for {dmg}. Wet for 1 turn.",
			 "req": {&"cinder": 2, &"torrent": 1}, "status": &"wet", "turns": 1}],
		[&"storm_surge", "Storm Surge", &"tempest", &"tempest", 1, SAVE, INT, DEX, M, "2d6", 4, 7, 0, 20, 1, 2.5,
			{"mem": 2, "effect": "Lightning through water: strikes one target for {dmg}. A Wet target takes 50% more.",
			 "req": {&"tempest": 2, &"torrent": 1}, "vs": &"wet", "vs_mult": 1.5}],
		[&"mudslide", "Mudslide", &"tremor", &"tremor", 1, SAVE, WIS, STR, M, "1d8", 3, 5, 1, 0, 1, 2.5,
			{"mem": 2, "effect": "Earth and water: a surge of mud dealing {dmg} to every unit within 1 tile. Enemies hit are Restrained for 1 turn.",
			 "req": {&"tremor": 2, &"torrent": 1}, "status": &"restrained", "turns": 1}],
		[&"thorn_volley", "Thorn Volley", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d8", 4, 6, 0, 0, 1, 2.0,
			{"mem": 2, "effect": "A shot wrapped in vines for {dmg}. The target is Restrained for 1 turn.",
			 "req": {&"ranger": 2, &"verdant": 1}, "status": &"restrained", "turns": 1}],
	]
static var _cache: Array[SkillDef] = []
static func all() -> Array[SkillDef]:
	if _cache.is_empty():
		for r: Array in _rows():
			_cache.append(_build(r))
	return _cache
static func by_id(id: StringName) -> SkillDef:
	for s in all():
		if s.skill_id == id:
			return s
	return null
static func in_discipline(discipline: StringName) -> Array[SkillDef]:
	var out: Array[SkillDef] = []
	for s in all():
		if s.discipline == discipline:
			out.append(s)
	return out
static func in_archetype(discipline: StringName, archetype: StringName) -> Array[SkillDef]:
	var out: Array[SkillDef] = []
	for s in in_discipline(discipline):
		if s.archetype == archetype:
			out.append(s)
	return out
static func _build(r: Array) -> SkillDef:
	var extras: Dictionary = r[16]
	var s := SkillDef.new()
	s.skill_id = r[0]
	s.display_name = r[1]
	s.discipline = r[2]
	s.archetype = r[3]
	s.school = Discipline.display_name(s.discipline)
	s.subschool = Discipline.archetype_name(s.discipline, s.archetype)
	# "req" in extras overrides the single requirement: {discipline: rank, ...}. The unit needs all of them.
	s.requirements = extras.get("req", {s.discipline: int(r[4])})
	if s.requirements.size() > 1:
		var names: Array[String] = []
		for d: StringName in s.requirements.keys():
			names.append(Discipline.display_name(d))
		s.school = " + ".join(names)
		s.subschool = "Hybrid"
	s.roll = r[5]
	s.stat = r[6]
	s.save_stat = r[7]
	s.damage_type = r[8]
	s.damage_dice = r[9]
	s.scaling_grade = r[10]
	s.range_tiles = r[11]
	s.area_radius = r[12]
	s.charge_speed = r[13]
	s.cooldown_turns = r[14]
	s.ap_cost = r[15]
	s.slot_level = 0
	s.memory_cost = clampi(int(extras.get("mem", 1)), 1, 3)
	s.accuracy = int(extras.get("accuracy", 75))
	s.effect_text = String(extras.get("effect", ""))
	s.apply_status = extras.get("status", &"")
	s.apply_status_turns = int(extras.get("turns", 1))
	s.vs_status = extras.get("vs", &"")
	s.vs_status_mult = float(extras.get("vs_mult", 1.0))
	return s
```

=== scripts/skills/skill_def.gd ===
```gdscript
extends "res://scripts/battle/ability.gd"
## A learnable class skill. It is an Ability (cost, range, dice, hotbar, tooltips all keep working) plus the
## learning requirement: a rank in one or more disciplines ("Requires 2 Rogue", or "Requires 2 Cinder, 1 Torrent").
##
## `school` / `subschool` (read by the tooltip) are filled from discipline / archetype, so the card subtitle
## shows e.g. "ROGUE . ASSASSIN" with no UI change.
const Discipline = preload("res://scripts/skills/discipline.gd")
## Key into Discipline.DEFS.
@export var discipline: StringName = &""
## Key into that discipline's archetypes.
@export var archetype: StringName = &""
## Stable id, used by the catalog and saves.
@export var skill_id: StringName = &""
## Discipline id -> minimum rank. The unit needs ALL of them. `discipline` (above) is the primary one: it sets the
## stat and the school label. Empty = 1 rank in `discipline`.
@export var requirements: Dictionary = {}
@export var school: String = ""
@export var subschool: String = ""
## Optional status this skill puts on every victim it damages (Unit.statuses id -> turns). "" = none.
## Ids Rules already reads: exposed, restrained, obscured. `wet` is read by `vs_status` below.
@export var apply_status: StringName = &""
@export var apply_status_turns: int = 1
## Optional rider: victims that have this status take their damage multiplied by `vs_status_mult`.
@export var vs_status: StringName = &""
@export var vs_status_mult: float = 1.0
## The requirements that apply, never empty.
func all_requirements() -> Dictionary:
	return requirements if not requirements.is_empty() else {discipline: 1}
func is_hybrid() -> bool:
	return all_requirements().size() > 1
## "Requires 2 Rogue" or "Requires 2 Cinder, 1 Torrent".
func requirement_text() -> String:
	var parts: Array[String] = []
	var reqs := all_requirements()
	for id: StringName in reqs.keys():
		parts.append("%d %s" % [int(reqs[id]), Discipline.display_name(id)])
	return "Requires " + ", ".join(parts)
```

=== scripts/spells/aeromancy/bolt.gd ===
```gdscript
extends "res://scripts/spells/spell_behavior.gd"
## Aeromancy / Electric. Directional Lock: fires along a compass line, pierces every unit,
## stops at the first wall or the edge of the map.
##   Base: full damage to everything on the line.
##   Tier 2: the LAST unit pierced takes 33% more.
##   Tier 3: as Tier 2, plus two 3-tile side arcs running parallel to the bolt, centred on the last unit.
func aim_steps(ctx: SpellContext) -> Array:
	return [AimStep.make(AimStep.Kind.DIRECTION, "Pick a direction", ctx.spell.range_tiles)]
func resolve(ctx: SpellContext, plan: SpellPlan) -> SpellResult:
	var res := SpellResult.new()
	var dir := plan.dir_input(0)
	if dir == Vector2i.ZERO:
		return res
	var tier := clampi(ctx.tier, 1, 3)
	var last: Unit = null
	for c in Geo.ray(ctx.grid, ctx.caster.cell, dir, ctx.spell.range_tiles):
		res.add_cell(c, "main")
		var u := ctx.unit_at(c)
		if u != null and u != ctx.caster:
			res.add_hit(u, 1.0, "pierce")
			last = u
	if last == null:
		return res
	if tier >= 2:
		for h in res.hits:
			if h["unit"] == last:
				h["scale"] = 1.0 + Tuning.BOLT_LAST_UNIT_BONUS
				h["tag"] = "pierce_last"
	if tier >= 3:
		var side := Geo.rotate_dir(dir, 2)
		var half := Tuning.BOLT_PARALLEL_LENGTH / 2
		for sign in [1, -1]:
			for j in range(-half, half + 1):
				var c: Vector2i = last.cell + side * sign * Tuning.BOLT_PARALLEL_OFFSET + dir * j
				if not Geo.is_open(ctx.grid, c):
					continue
				res.add_cell(c, "echo")
				var u := ctx.unit_at(c)
				if u != null and u != ctx.caster and not res.has_hit(u):
					res.add_hit(u, Tuning.ECHO_FRACTION, "arc")
	return res
```

=== scripts/spells/aeromancy/chain_arc.gd ===
```gdscript
extends "res://scripts/spells/spell_behavior.gd"
## Aeromancy / Electric. Single-target, Line of Effect.
##   Base: one locked projectile. No bounce.
##   Tier 2: Pivot Targeting. After the lock, the player rotates a 2-tile bounce arm around the target
##           (8 directions). It can strike up to two units for 33%.
##   Tier 3: Manual Fork. The bounce splits into two arms, mirrored 180 degrees apart; rotating one swings the other.
## A unit is never struck twice by one cast, so overlapping arms and the primary never stack.
## Line of Effect, not line of sight: the arc is a projectile. It travels the grid line from the caster
## and stops at the first physical collision, a wall OR another unit. You can only lock a target that
## nothing stands in front of. If something steps into the line before a charged cast resolves, that
## unit is what the projectile hits (and what the bounce pivots around); a wall means it fizzles.
## Bounce arms aim in 8 directions (Tuning.ARC_PIVOT_DIAGONAL).
func aim_steps(ctx: SpellContext) -> Array:
	var steps: Array = [AimStep.make(AimStep.Kind.UNIT, "Lock onto an enemy (needs a clear path)")]
	var tier := clampi(ctx.tier, 1, 3)
	if tier >= 2:
		var label := "Pivot the bounce, click to confirm" if tier == 2 else "Fork the bounce (the two arms mirror), click to confirm"
		steps.append(AimStep.make(AimStep.Kind.PIVOT, label, Tuning.ARC_BOUNCE_REACH, true, false, not Tuning.ARC_PIVOT_DIAGONAL))
	return steps
func step_origin(ctx: SpellContext, plan: SpellPlan, i: int) -> Vector2i:
	if i == 1:
		return plan.cell
	return ctx.caster.cell
func validate_step(ctx: SpellContext, plan: SpellPlan, i: int, input: Variant) -> String:
	var err := super.validate_step(ctx, plan, i, input)
	if err != "" or i != 0:
		return err
	var blocker := _first_collision(ctx, input)
	if blocker.get("wall", false):
		return "No clear path: a wall is in the way"
	var hit: Unit = blocker.get("unit")
	if hit != ctx.unit_at(input):
		return "No clear path: %s is in the way" % hit.unit_name
	return ""
## What the projectile hits first on its way to `target_cell`: {"unit": Unit} or {"wall": true}.
## Empty = the line is open but ends on an empty tile.
func _first_collision(ctx: SpellContext, target_cell: Vector2i) -> Dictionary:
	for c in Geo.line(ctx.caster.cell, target_cell):
		if not Geo.is_open(ctx.grid, c):
			return {"wall": true}
		var u := ctx.unit_at(c)
		if u != null and u != ctx.caster:
			return {"unit": u}
	return {}
func resolve(ctx: SpellContext, plan: SpellPlan) -> SpellResult:
	var res := SpellResult.new()
	# The projectile flies at the locked cell and stops at the first collision. Usually that is the
	# target; if a unit stepped into the line it takes the hit instead, and a wall fizzles the cast.
	var hit_info := _first_collision(ctx, plan.cell)
	var primary: Unit = hit_info.get("unit")
	if primary == null:
		return res
	for c in Geo.line(ctx.caster.cell, primary.cell):
		res.add_cell(c, "path")
	res.add_hit(primary, 1.0, "primary")
	res.add_cell(primary.cell, "main")
	var pivot := plan.dir_input(1)
	if pivot == Vector2i.ZERO:
		return res
	var struck: Array = [primary]
	var arms: int = Tuning.ARC_ARMS_BY_TIER[clampi(ctx.tier, 1, 3) - 1]
	if arms <= 0:
		return res
	var spread := 8 / arms
	for k in arms:
		var dir := Geo.rotate_dir(pivot, k * spread)
		var arm_hits := 0
		for c in Geo.ray(ctx.grid, primary.cell, dir, Tuning.ARC_BOUNCE_REACH):
			res.add_cell(c, "echo")
			var u := ctx.unit_at(c)
			if u == null or u == ctx.caster or struck.has(u) or arm_hits >= Tuning.ARC_BOUNCE_MAX_UNITS:
				continue
			struck.append(u)
			arm_hits += 1
			res.add_hit(u, Tuning.ECHO_FRACTION, "bounce")
	return res
```

=== scripts/spells/aeromancy/electric_spells.gd ===
```gdscript
extends RefCounted
## Aeromancy / Electric: the four sample spells. Pure data; the rules live in the behaviours.
## Cast speed uses Ability.charge_speed, same as Burning Burst: ticks = ceil(100 / charge_speed).
## Chain Arc 20 = 5 ticks, Thunder 12 = 9, Bolt 25 = 4, Surge 20 = 5.
## Damage numbers are first-pass placeholders: tune dice here, shape and tier rules in spell_tuning.gd.
const SpellDef = preload("res://scripts/spells/spell_def.gd")
const Ability = preload("res://scripts/battle/ability.gd")
static func all() -> Array[SpellDef]:
	return [chain_arc(), thunder(), bolt(), surge()]
static func by_id(id: StringName) -> SpellDef:
	for s in all():
		if s.spell_id == id:
			return s
	return null
static func _base(id: StringName, p_name: String, p_charge_speed: int, slot: int, range_tiles: int, dice: String) -> SpellDef:
	var s := SpellDef.new()
	s.spell_id = id
	s.display_name = p_name
	s.school = "Aeromancy"
	s.subschool = "Electric"
	s.charge_speed = p_charge_speed
	s.slot_level = slot
	s.range_tiles = range_tiles
	s.damage_dice = dice
	s.roll = Ability.Roll.SAVE
	s.stat = Ability.Stat.INT
	s.save_stat = Ability.Stat.DEX
	s.damage_type = Ability.DamageType.MAGICAL
	return s
static func chain_arc() -> SpellDef:
	var s := _base(&"chain_arc", "Chain Arc", 20, 1, 6, "2d6")
	s.aim_text = "Target: one enemy with a clear line."
	s.effect_text = "Deals {dmg} to the target."
	s.tier_text = [
		"No [Bounce].",
		"Adds one [Bounce], in a direction you choose.",
		"Adds a second [Bounce] opposite the first. They rotate together.",
	]
	return s
static func thunder() -> SpellDef:
	var s := _base(&"thunder", "Thunder", 12, 3, 6, "3d6")
	s.area_radius = 1  # the base cross; also what the combat director reads to stage a burst
	s.aim_text = "Target: a tile, or a unit to follow."
	s.effect_text = "Deals {dmg} to every unit in the [Spread].\nTiles added by tiers take {echo} of the roll."
	s.tier_text = [
		"Plus shape: 5 tiles.",
		"Each arm 1 tile longer: 9 tiles.",
		"Each arm 2 tiles longer, corners filled: 17 tiles.",
	]
	return s
static func bolt() -> SpellDef:
	var s := _base(&"bolt", "Bolt", 25, 2, 8, "2d8")
	s.aim_text = "Target: a direction (1 of 8)."
	s.effect_text = "Deals {dmg} to every unit it [Pierce]s."
	s.tier_text = [
		"Every unit takes full damage.",
		"The last unit hit takes {last} more damage.",
		"Adds two {side}-tile lines beside the last unit, one on each side, dealing {echo} of the roll.",
	]
	return s
static func surge() -> SpellDef:
	var s := _base(&"surge", "Surge", 20, 2, 8, "2d8")
	s.aim_text = "Target: a path of up to {path} tiles, drawn one tile at a time."
	s.effect_text = "Deals {dmg} to the first unit on the path, allies included."
	s.tier_text = [
		"One path, one victim.",
		"Adds a {f1len}-tile fork from the unit hit, dealing {f1pct} of the roll to the first new unit on it.",
		"Adds a {f2len}-tile fork from the fork's victim, dealing {f2pct} of the roll to the first new unit on it.",
	]
	return s
```

=== scripts/spells/aeromancy/surge.gd ===
```gdscript
extends "res://scripts/spells/spell_behavior.gd"
## Aeromancy / Electric. Vector Pathing: the player draws the exact route, tile by tile (8 max).
## The surge hits the first unit on the route, allies included, so the route is the aim.
##   Base: one path, one victim.
##   Tier 2: Manual Fork. From that first victim the player draws a second path (6 tiles) that
##           hits the first NEW unit on it for 50% of the damage.
##   Tier 3: a second fork (4 tiles) leaves the fork's victim for 25%.
## Fork paths are stored relative to their anchor, so they still make sense if the anchor unit has
## moved by the time a charged cast resolves.
func aim_steps(ctx: SpellContext) -> Array:
	var steps: Array = [AimStep.make(AimStep.Kind.PATH, "Draw the path (click the last tile to confirm)", Tuning.SURGE_PATH_LENGTH)]
	var forks: int = Tuning.SURGE_FORKS_BY_TIER[clampi(ctx.tier, 1, 3) - 1]
	for f in forks:
		steps.append(AimStep.make(AimStep.Kind.FORK, "Draw fork %d from the struck unit" % (f + 1), Tuning.SURGE_FORK_LENGTHS[f], true))
	return steps
## A fork leaves the unit the previous segment struck. NONE if that segment struck nothing.
func step_origin(ctx: SpellContext, plan: SpellPlan, i: int) -> Vector2i:
	if i == 0:
		return ctx.caster.cell
	var res := resolve_until(ctx, plan, i)
	if res.hits.size() < i:
		return Geo.NONE
	return res.hits[i - 1]["unit"].cell
func path_ends_at(ctx: SpellContext, plan: SpellPlan, i: int, cell: Vector2i) -> bool:
	var u := ctx.unit_at(cell)
	if u == null or u == ctx.caster:
		return false
	return not resolve_until(ctx, plan, i).has_hit(u)
func resolve(ctx: SpellContext, plan: SpellPlan) -> SpellResult:
	return resolve_until(ctx, plan, plan.inputs.size())
## Plays segments 0 .. count-1 only (used to find a fork's anchor and the units to skip).
func resolve_until(ctx: SpellContext, plan: SpellPlan, count: int) -> SpellResult:
	var res := SpellResult.new()
	var origin := ctx.caster.cell
	for i in mini(count, plan.inputs.size()):
		var segment := plan.path_input(i)
		if segment.is_empty():
			break
		var cells: Array[Vector2i] = []
		for c in segment:
			cells.append(c if i == 0 else origin + c)
		if not Geo.is_valid_path(ctx.grid, origin, cells):
			break
		var victim: Unit = null
		for c in cells:
			res.add_cell(c, "path")
			var u := ctx.unit_at(c)
			if u != null and u != ctx.caster and not res.has_hit(u):
				victim = u
				break
		if victim == null:
			break
		var scale := 1.0 if i == 0 else Tuning.SURGE_FORK_SCALES[i - 1]
		res.add_hit(victim, scale, "primary" if i == 0 else "fork")
		origin = victim.cell
	return res
```

=== scripts/spells/aeromancy/thunder.gd ===
```gdscript
extends "res://scripts/spells/spell_behavior.gd"
## Aeromancy / Electric. Unit- or tile-target, Spread (ignores cover, wraps around walls).
##   Base: a 5-tile plus sign, full damage.
##   Tier 2: a shockwave stretches the cross by 4 tiles. Shockwave tiles deal 33%.
##   Tier 3: the shockwave grows again: +4 tiles of length and the 4 corners (+8 over Tier 2).
func aim_steps(_ctx: SpellContext) -> Array:
	return [AimStep.make(AimStep.Kind.TILE, "Pick the centre of the strike", 0, false, true)]
func resolve(ctx: SpellContext, plan: SpellPlan) -> SpellResult:
	var res := SpellResult.new()
	var centre := plan.cell
	if not ctx.grid.can_aim_at(centre):
		return res
	var tier := clampi(ctx.tier, 1, 3)
	var core: Array[Vector2i] = [Vector2i.ZERO]
	core.append_array(Geo.cross_offsets(Tuning.THUNDER_CORE_ARM))
	var wave: Array[Vector2i] = []
	var wave_arm: int = Tuning.THUNDER_WAVE_ARM_BY_TIER[tier - 1]
	if wave_arm > 0:
		wave.append_array(Geo.cross_offsets(wave_arm, Tuning.THUNDER_CORE_ARM + 1))
	if Tuning.THUNDER_WAVE_CORNERS_BY_TIER[tier - 1]:
		wave.append_array(Geo.corner_offsets())
	_strike(ctx, res, centre, core, 1.0, "main")
	_strike(ctx, res, centre, wave, Tuning.ECHO_FRACTION, "echo")
	return res
## Spread ignores cover: a tile only has to exist. Allies are hit too; the caster is not.
func _strike(ctx: SpellContext, res: SpellResult, centre: Vector2i, offsets: Array[Vector2i], scale: float, tag: String) -> void:
	for off in offsets:
		var c := centre + off
		if not ctx.grid.has_tile(c):
			continue
		res.add_cell(c, tag)
		var u := ctx.unit_at(c)
		if u != null and u != ctx.caster:
			res.add_hit(u, scale, "primary" if tag == "main" else "shockwave")
```

=== scripts/spells/aim_step.gd ===
```gdscript
extends RefCounted
## One thing the player must decide before a spell can be committed.
## A spell is an ordered list of these: Chain Arc = [UNIT, PIVOT], Surge = [PATH, FORK, FORK].
enum Kind {
	UNIT,       ## click a hostile unit (locks on and follows it while charging)
	TILE,       ## click any tile; may lock onto the unit standing there
	DIRECTION,  ## pick a compass direction from the caster
	PIVOT,      ## rotate a fixed-range hitbox around the previous step's anchor
	PATH,       ## draw a tile-by-tile path out of the caster
	FORK,       ## draw a path out of the previous step's first victim (stored relative to it)
}
var kind: Kind = Kind.UNIT
var label: String = ""
## UNIT / TILE: unused (the spell's range applies). DIRECTION: ray length. PIVOT: arm reach.
## PATH / FORK: the tile cap.
var reach: int = 0
## Optional steps can be skipped (Enter). Everything after a skipped step is skipped too.
var optional := false
## TILE only: the player may choose to lock onto the unit on the tile.
var lockable := false
## DIRECTION / PIVOT: snap to the 4 cardinal directions only (no diagonals).
var cardinal := false
static func make(p_kind: Kind, p_label: String, p_reach: int = 0, p_optional: bool = false, p_lockable: bool = false, p_cardinal: bool = false) -> RefCounted:
	var s: RefCounted = load("res://scripts/spells/aim_step.gd").new()
	s.kind = p_kind
	s.label = p_label
	s.reach = p_reach
	s.optional = p_optional
	s.lockable = p_lockable
	s.cardinal = p_cardinal
	return s
```

=== scripts/spells/keywords.gd ===
```gdscript
extends RefCounted
## Keyword glossary for ability tooltips. A rule that several abilities share is written ONCE here.
## An ability's text marks a keyword as [Name] (e.g. "[Bounce]"). The hotbar tooltip lists every keyword the
## text uses as its own small card beside the ability card (ui/hud/tooltip_card.gd).
##
## Numbers come from spell_tuning.gd / combat_tuning.gd through {tokens}, so a tuning change updates the
## text. To add a keyword: add one entry to DEFS, then write [Name] in any ability text. Nothing else.
const Tuning = preload("res://scripts/spells/spell_tuning.gd")
## name -> definition. Keep each one to about 3 short lines.
const DEFS := {
	"Bounce": "A {reach}-tile line from the target, in one of 8 directions. Deals {echo} of the roll to up to {units} units on it. A cast never hits a unit twice.",
	"Spread": "Ignores walls and cover. A tile only has to exist to be hit.",
	"Pierce": "Passes through every unit, allies included. Stops at a wall or the map edge.",
}
## "33%" for 0.33.
static func _pct(fraction: float) -> String:
	return "%d%%" % roundi(fraction * 100.0)
## Every {token} that ability text and keyword definitions may use.
static func tokens() -> Dictionary:
	return {
		"echo": _pct(Tuning.ECHO_FRACTION),
		"reach": Tuning.ARC_BOUNCE_REACH,
		"units": Tuning.ARC_BOUNCE_MAX_UNITS,
		"last": _pct(Tuning.BOLT_LAST_UNIT_BONUS),
		"side": Tuning.BOLT_PARALLEL_LENGTH,
		"path": Tuning.SURGE_PATH_LENGTH,
		"f1len": Tuning.SURGE_FORK_LENGTHS[0],
		"f1pct": _pct(Tuning.SURGE_FORK_SCALES[0]),
		"f2len": Tuning.SURGE_FORK_LENGTHS[1],
		"f2pct": _pct(Tuning.SURGE_FORK_SCALES[1]),
	}
## Replaces every {token} in `text`. Pass `extra` for per-ability tokens such as {dmg}.
static func fill(text: String, extra: Dictionary = {}) -> String:
	var all := tokens()
	all.merge(extra, true)
	return text.format(all)
## The definition of one keyword, tokens filled in. "" for an unknown name.
static func definition(word: String) -> String:
	if not DEFS.has(word):
		return ""
	return fill(String(DEFS[word]))
## Keywords written as [Name] in `text`, in the order they first appear. Unknown names are ignored.
static func in_text(text: String) -> Array[String]:
	var found: Array[String] = []
	var from := 0
	while true:
		var left := text.find("[", from)
		if left == -1:
			break
		var right := text.find("]", left)
		if right == -1:
			break
		var word := text.substr(left + 1, right - left - 1)
		if DEFS.has(word) and not found.has(word):
			found.append(word)
		from = right + 1
	return found
```

=== scripts/spells/spell_behavior.gd ===
```gdscript
extends RefCounted
## Base class for one spell's rules. Subclasses override aim_steps() and resolve(); everything
## else has a sensible default. A behaviour holds NO state: it reads the context and the plan.
##
## To add a spell: write a behaviour, register it in spell_registry.gd, describe it in a
## SpellDef (see aeromancy/electric_spells.gd). Nothing else changes.
const AimStep = preload("res://scripts/spells/aim_step.gd")
const Geo = preload("res://scripts/spells/spell_geometry.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const SpellContext = preload("res://scripts/spells/spell_context.gd")
const SpellPlan = preload("res://scripts/spells/spell_plan.gd")
const SpellResult = preload("res://scripts/spells/spell_result.gd")
const Tuning = preload("res://scripts/spells/spell_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
## What the player must decide, in order. May depend on the tier (ctx.tier).
func aim_steps(_ctx: SpellContext) -> Array:
	return []
## Where step `i` starts from: the caster, unless a spell anchors it elsewhere (a pivot or fork
## hangs off an earlier victim). Returns Geo.NONE when there is no valid anchor yet.
func step_origin(ctx: SpellContext, _plan: SpellPlan, _i: int) -> Vector2i:
	return ctx.caster.cell
## "" when `input` is legal for step `i`, otherwise a short reason for the log / prompt.
## `input` is a cell (UNIT / TILE), a direction (DIRECTION / PIVOT) or a path (PATH / FORK).
func validate_step(ctx: SpellContext, plan: SpellPlan, i: int, input: Variant) -> String:
	var step: AimStep = aim_steps(ctx)[i]
	match step.kind:
		AimStep.Kind.UNIT:
			var u := ctx.unit_at(input)
			if u == null or not ctx.is_hostile(u):
				return "Needs an enemy unit"
			if Grid.distance(ctx.caster.cell, input) > ctx.spell.range_tiles:
				return "Out of range"
		AimStep.Kind.TILE:
			if not ctx.grid.can_aim_at(input):
				return "No tile there"
			if Grid.distance(ctx.caster.cell, input) > ctx.spell.range_tiles:
				return "Out of range"
		AimStep.Kind.DIRECTION, AimStep.Kind.PIVOT:
			if input == Vector2i.ZERO:
				return "Pick a direction"
		AimStep.Kind.PATH:
			if not Geo.is_valid_path(ctx.grid, step_origin(ctx, plan, i), input) or input.size() > step.reach:
				return "Not a valid path"
		AimStep.Kind.FORK:
			var origin := step_origin(ctx, plan, i)
			var absolute: Array[Vector2i] = []
			for off: Vector2i in input:
				absolute.append(origin + off)
			if origin == Geo.NONE or not Geo.is_valid_path(ctx.grid, origin, absolute) or input.size() > step.reach:
				return "Not a valid path"
	return ""
## Re-checks a finished plan (the battle calls this before committing).
func validate_plan(ctx: SpellContext, plan: SpellPlan) -> String:
	var steps := aim_steps(ctx)
	for i in steps.size():
		if not plan.has_input(i):
			if not steps[i].optional:
				return "%s is not chosen" % steps[i].label
			continue
		var err := validate_step(ctx, plan, i, plan.cell if _uses_plan_cell(steps[i]) else plan.inputs[i])
		if err != "":
			return err
	return ""
## True when a PATH / FORK should stop growing at `cell` (the spell has found what it hits).
func path_ends_at(ctx: SpellContext, _plan: SpellPlan, _i: int, cell: Vector2i) -> bool:
	var u := ctx.unit_at(cell)
	return u != null and u != ctx.caster
## What the spell does with the plan as it stands. MUST tolerate a partial plan (fewer inputs than
## steps) and skipped steps, because the hover preview calls it mid-aim. Pure: never mutates anything.
func resolve(_ctx: SpellContext, _plan: SpellPlan) -> SpellResult:
	return SpellResult.new()
static func _uses_plan_cell(step: AimStep) -> bool:
	return step.kind == AimStep.Kind.UNIT or step.kind == AimStep.Kind.TILE
```

=== scripts/spells/spell_context.gd ===
```gdscript
extends RefCounted
## The read-only world a spell behaviour looks at. No Battle reference, so behaviours stay pure
## and the preview can run them without touching any game state.
const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Unit = preload("res://scripts/battle/unit.gd")
var grid: Grid
var units: Array = []
var caster: Unit
var spell: Ability
var tier: int = 1
func _init(p_grid: Grid, p_units: Array, p_caster: Unit, p_spell: Ability, p_tier: int = 1) -> void:
	grid = p_grid
	units = p_units
	caster = p_caster
	spell = p_spell
	tier = clampi(p_tier, 1, int(spell.get("max_tier")) if spell.get("max_tier") != null else 3)
## The living unit on a cell, or null.
func unit_at(cell: Vector2i) -> Unit:
	for u: Unit in units:
		if u.is_alive() and u.cell == cell:
			return u
	return null
func is_hostile(u: Unit) -> bool:
	return u != null and u.side != caster.side
```

=== scripts/spells/spell_def.gd ===
```gdscript
extends "res://scripts/battle/ability.gd"
## A spell is an Ability (so cost, slots, range, dice and the HUD all keep working) plus a school,
## tiers and a behaviour that knows how to aim and resolve it. Tooltip wording is `effect_text` (on Ability)
## plus `tier_text`; shared rules live in keywords.gd.
const SpellBehavior = preload("res://scripts/spells/spell_behavior.gd")
const SpellRegistry = preload("res://scripts/spells/spell_registry.gd")
const Keywords = preload("res://scripts/spells/keywords.gd")
## Key into SpellRegistry.
@export var spell_id: StringName = &""
@export var school: String = ""
@export var subschool: String = ""
@export var max_tier: int = 3
## Index 0 = Base, 1 = Tier 2, 2 = Tier 3. One short line each. [Keyword] and {token} work here too.
## What the spell does at every tier is `effect_text` (declared on Ability).
@export var tier_text: Array[String] = []
func behavior() -> SpellBehavior:
	return SpellRegistry.behavior_for(spell_id)
## The spell in the project's design format.
func format_entry() -> String:
	var lines: Array[String] = ["Category: %s  Subcat: %s" % [school, subschool], "%s (cast time %d ticks)" % [display_name, charge_ticks()]]
	if aim_text != "":
		lines.append("- %s" % Keywords.fill(aim_text))
	lines.append("- %s" % Keywords.fill(effect_text, {"dmg": "%s magic damage" % damage_dice}).replace("\n", " "))
	var names := ["Base", "Tier 2", "Tier 3"]
	for i in tier_text.size():
		lines.append("%s: %s" % [names[i], Keywords.fill(tier_text[i])])
	return "\n".join(lines)
```

=== scripts/spells/spell_geometry.gd ===
```gdscript
extends RefCounted
## Pure grid maths for spells. Static, no scene, no Battle: everything here is unit-testable.
const Grid = preload("res://scripts/battle/grid.gd")
const Tuning = preload("res://scripts/spells/spell_tuning.gd")
## Clockwise on screen (y grows downward): E, SE, S, SW, W, NW, N, NE.
const DIRS8: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
]
## Sentinel for "no cell / no input yet".
const NONE := Vector2i(-9999, -9999)
## Nearest compass direction for an offset. ZERO when the offset is ZERO.
static func snap_dir(delta: Vector2i, diagonal: bool = Tuning.ALLOW_DIAGONAL_AIM) -> Vector2i:
	if delta == Vector2i.ZERO:
		return Vector2i.ZERO
	var step := PI / 4.0
	if not diagonal:
		step = PI / 2.0
	var angle := roundi(atan2(float(delta.y), float(delta.x)) / step)
	var idx := posmod(angle * int(round(step / (PI / 4.0))), 8)
	return DIRS8[idx]
## Rotate by `steps` eighths of a turn, clockwise. 2 = 90 degrees, 4 = 180.
static func rotate_dir(dir: Vector2i, steps: int) -> Vector2i:
	var i := DIRS8.find(dir)
	if i < 0:
		return Vector2i.ZERO
	return DIRS8[posmod(i + steps, 8)]
static func is_open(grid: Grid, cell: Vector2i) -> bool:
	return grid.is_open(cell)
## Cells walked from `origin` along `dir`, stopping BEFORE the first missing or wall tile.
## The origin itself is not included. Units never stop it: callers decide what to do with them.
static func ray(grid: Grid, origin: Vector2i, dir: Vector2i, length: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if dir == Vector2i.ZERO:
		return out
	var cur := origin
	for _i in length:
		cur += dir
		if not is_open(grid, cur):
			break
		out.append(cur)
	return out
## Grid line from a to b: excludes a, includes b.
static func line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var dx := absi(b.x - a.x)
	var dy := absi(b.y - a.y)
	var sx := 1 if a.x < b.x else -1
	var sy := 1 if a.y < b.y else -1
	var err := dx - dy
	var cur := a
	while cur != b:
		var e2 := err * 2
		if e2 > -dy:
			err -= dy
			cur.x += sx
		if e2 < dx:
			err += dx
			cur.y += sy
		out.append(cur)
	return out
## Line of Effect: every tile strictly between a and b must be open. The end tiles are not tested.
static func clear_path(grid: Grid, a: Vector2i, b: Vector2i) -> bool:
	var cells := line(a, b)
	for i in range(cells.size() - 1):
		if not is_open(grid, cells[i]):
			return false
	return true
## True when `path` is a legal hand-drawn path: starts next to `origin`, every step is a
## 4-neighbour move, no tile repeats, every tile is open.
static func is_valid_path(grid: Grid, origin: Vector2i, path: Array) -> bool:
	var seen: Dictionary = {origin: true}
	var prev := origin
	for c: Vector2i in path:
		if seen.has(c) or not is_open(grid, c) or absi(c.x - prev.x) + absi(c.y - prev.y) != 1:
			return false
		seen[c] = true
		prev = c
	return true
## Offsets of a plus sign: for arm 1 the 4 neighbours. `from_arm` skips the inner part, so
## cross_offsets(2, 2) is just the 4 tiles at distance 2.
static func cross_offsets(arm: int, from_arm: int = 1) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in range(from_arm, arm + 1):
		for dir: Vector2i in Grid.DIRS:
			out.append(dir * d)
	return out
static func corner_offsets() -> Array[Vector2i]:
	return [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]
```

=== scripts/spells/spell_plan.gd ===
```gdscript
extends RefCounted
## Everything the player decided while aiming. Committed with the cast and resolved later, so a
## charged spell fires at what was aimed at, not at wherever the mouse is when the timer runs out.
const Geo = preload("res://scripts/spells/spell_geometry.gd")
## The aimed cell of a UNIT / TILE first step. Follows the unit while a locked cast charges.
var cell: Vector2i = Geo.NONE
## Lock onto the unit standing on `cell` (the cast follows it) instead of the tile.
var lock_unit := false
## Tier (1 = Base .. 3) the player chose for THIS cast. Tiers cost extra AP; nothing is learned.
var tier := 1
## One entry per aim step, in order: Vector2i (direction / pivot), Array[Vector2i] (path / fork),
## Vector2i (UNIT / TILE cell) or null (skipped).
var inputs: Array = []
func push(value: Variant) -> void:
	inputs.append(value)
func pop() -> Variant:
	return inputs.pop_back() if not inputs.is_empty() else null
func is_complete(step_count: int) -> bool:
	return inputs.size() >= step_count
func has_input(i: int) -> bool:
	return i < inputs.size() and inputs[i] != null
func dir_input(i: int) -> Vector2i:
	if has_input(i) and inputs[i] is Vector2i:
		return inputs[i]
	return Vector2i.ZERO
func path_input(i: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if has_input(i) and inputs[i] is Array:
		out.assign(inputs[i])
	return out
func duplicate_plan() -> RefCounted:
	var p: RefCounted = get_script().new()
	p.cell = cell
	p.lock_unit = lock_unit
	p.tier = tier
	p.inputs = inputs.duplicate(true)
	return p
```

=== scripts/spells/spell_registry.gd ===
```gdscript
extends RefCounted
## spell id -> behaviour. One shared instance per spell (behaviours hold no state).
const SpellBehavior = preload("res://scripts/spells/spell_behavior.gd")
const ChainArc = preload("res://scripts/spells/aeromancy/chain_arc.gd")
const Thunder = preload("res://scripts/spells/aeromancy/thunder.gd")
const Bolt = preload("res://scripts/spells/aeromancy/bolt.gd")
const Surge = preload("res://scripts/spells/aeromancy/surge.gd")
static var _cache: Dictionary = {}
static func _scripts() -> Dictionary:
	return {
		&"chain_arc": ChainArc,
		&"thunder": Thunder,
		&"bolt": Bolt,
		&"surge": Surge,
	}
static func behavior_for(spell_id: StringName) -> SpellBehavior:
	if _cache.has(spell_id):
		return _cache[spell_id]
	var scripts := _scripts()
	if not scripts.has(spell_id):
		push_error("No spell behaviour registered for '%s'" % spell_id)
		return null
	var b: SpellBehavior = scripts[spell_id].new()
	_cache[spell_id] = b
	return b
static func has_behavior(spell_id: StringName) -> bool:
	return _scripts().has(spell_id)
```

=== scripts/spells/spell_result.gd ===
```gdscript
extends RefCounted
## What a spell would do right now. The SAME object feeds the real resolution and the hover preview,
## so the two can never disagree.
## Rows of {"unit": Unit, "scale": float, "tag": String}, in the order they are struck.
var hits: Array[Dictionary] = []
## Rows of {"cell": Vector2i, "tag": String} for telegraphs and highlights.
## Tags: "main" (full strength), "echo" (reduced), "path" (the drawn route).
var cells: Array[Dictionary] = []
func add_hit(unit: Object, scale: float, tag: String = "") -> void:
	hits.append({"unit": unit, "scale": scale, "tag": tag})
func add_cell(cell: Vector2i, tag: String) -> void:
	cells.append({"cell": cell, "tag": tag})
func has_hit(unit: Object) -> bool:
	for h in hits:
		if h["unit"] == unit:
			return true
	return false
func units() -> Array:
	var out: Array = []
	for h in hits:
		out.append(h["unit"])
	return out
## unit -> damage multiplier, for Battle._resolve.
func scales() -> Dictionary:
	var out: Dictionary = {}
	for h in hits:
		out[h["unit"]] = h["scale"]
	return out
func cell_list() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for row in cells:
		out.append(row["cell"])
	return out
func tag_of_cell(cell: Vector2i) -> String:
	for row in cells:
		if row["cell"] == cell:
			return row["tag"]
	return ""
```

=== scripts/spells/spell_targeting.gd ===
```gdscript
extends RefCounted
## The aiming session for one spell cast. battle_view drives it with hover / click / skip / back;
## it never touches Battle state. When is_complete() is true, hand plan to Battle.use_ability.
##
## The preview is the spell's own resolve() run on the plan-so-far plus whatever the cursor is
## showing, so what you see is exactly what will happen.
const AimStep = preload("res://scripts/spells/aim_step.gd")
const Geo = preload("res://scripts/spells/spell_geometry.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const SpellBehavior = preload("res://scripts/spells/spell_behavior.gd")
const SpellContext = preload("res://scripts/spells/spell_context.gd")
const SpellPlan = preload("res://scripts/spells/spell_plan.gd")
const SpellResult = preload("res://scripts/spells/spell_result.gd")
var ctx: SpellContext
var behavior: SpellBehavior
var steps: Array = []
var plan: SpellPlan = SpellPlan.new()
## The path being drawn for the current PATH / FORK step: absolute cells.
var draft: Array[Vector2i] = []
var hover_cell: Vector2i = Geo.NONE
## Why the last click was refused ("" if it was accepted).
var last_error := ""
## Applied to the first step when it is a lockable TILE (the view's lock-on toggle).
var lock_unit := false
func _init(p_ctx: SpellContext) -> void:
	ctx = p_ctx
	behavior = ctx.spell.behavior()
	steps = behavior.aim_steps(ctx)
	plan.tier = ctx.tier
	# Spells that start with a direction or a path have no aimed cell: anchor them on the caster.
	if not steps.is_empty() and steps[0].kind != AimStep.Kind.UNIT and steps[0].kind != AimStep.Kind.TILE:
		plan.cell = ctx.caster.cell
func step_index() -> int:
	return plan.inputs.size()
func is_complete() -> bool:
	return plan.is_complete(steps.size())
func current_step() -> AimStep:
	return steps[step_index()] if not is_complete() else null
## One line for the HUD.
func prompt() -> String:
	var s := current_step()
	if s == null:
		return "Ready"
	var text := "Step %d/%d: %s" % [step_index() + 1, steps.size(), s.label]
	if s.optional:
		text += "  (Enter skips)"
	return text
func hover(cell: Vector2i) -> void:
	hover_cell = cell
## Returns true when the click was accepted. `last_error` explains a refusal.
func click(cell: Vector2i) -> bool:
	last_error = ""
	var s := current_step()
	if s == null:
		return false
	var i := step_index()
	match s.kind:
		AimStep.Kind.UNIT, AimStep.Kind.TILE:
			var err := behavior.validate_step(ctx, plan, i, cell)
			if err != "":
				last_error = err
				return false
			plan.cell = cell
			plan.lock_unit = s.kind == AimStep.Kind.UNIT or (s.lockable and lock_unit)
			if plan.lock_unit and ctx.unit_at(cell) == null:
				plan.lock_unit = false
				last_error = "No unit there to lock onto"
				return false
			plan.push(cell)
		AimStep.Kind.DIRECTION, AimStep.Kind.PIVOT:
			var dir := Geo.snap_dir(cell - _origin(i), not s.cardinal)
			var err2 := behavior.validate_step(ctx, plan, i, dir)
			if err2 != "":
				last_error = err2
				return false
			plan.push(dir)
		AimStep.Kind.PATH, AimStep.Kind.FORK:
			return _click_path(s, i, cell)
	return true
func _click_path(s: AimStep, i: int, cell: Vector2i) -> bool:
	var origin := _origin(i)
	if origin == Geo.NONE:
		last_error = "Nothing to fork from"
		return false
	if not draft.is_empty() and cell == draft.back():
		return _commit_path(s, i, origin)  # clicking the last tile confirms
	var route := route_to(cell)
	if route.is_empty():
		last_error = "No route to that tile" if draft.size() < s.reach else "Path is at its %d-tile limit" % s.reach
		return false
	draft.append_array(route)
	if draft.size() >= s.reach or behavior.path_ends_at(ctx, plan, i, draft.back()):
		return _commit_path(s, i, origin)
	return true
## The tiles a click on `cell` would add to the path being drawn: the cheapest 4-connected route from
## the end of the path (or the caster / fork anchor) to the cursor. It prefers straight lines, goes
## around units when it can, and stops at the tile limit or at the first unit the spell would hit.
## The hover preview draws exactly this, so the line follows the mouse.
func route_to(cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var s := current_step()
	if s == null or (s.kind != AimStep.Kind.PATH and s.kind != AimStep.Kind.FORK):
		return out
	var i := step_index()
	var origin := _origin(i)
	if origin == Geo.NONE:
		return out
	var start: Vector2i = draft.back() if not draft.is_empty() else origin
	var remaining := s.reach - draft.size()
	if remaining <= 0 or cell == start:
		return out
	var taken: Dictionary = {origin: true}
	for c in draft:
		taken[c] = true
	for c in _cheapest_route(start, cell, taken):
		out.append(c)
		if out.size() >= remaining or behavior.path_ends_at(ctx, plan, i, c):
			break
	return out
const _TURN_COST := 0.1   # tie-break: straight lines beat staircases
const _UNIT_COST := 4.0   # walking through a unit costs more than a short detour
## Dijkstra over (tile, heading). Returns the tiles after `start` up to and including `goal`, or [].
func _cheapest_route(start: Vector2i, goal: Vector2i, taken: Dictionary) -> Array[Vector2i]:
	var empty: Array[Vector2i] = []
	if not Geo.is_open(ctx.grid, goal) or taken.has(goal):
		return empty
	var begin := Vector3i(start.x, start.y, -1)
	var best: Dictionary = {begin: 0.0}
	var came: Dictionary = {}
	var open: Array = [[0.0, begin]]
	while not open.is_empty():
		var at := 0
		for k in open.size():
			if open[k][0] < open[at][0]:
				at = k
		var row: Array = open.pop_at(at)
		var cost: float = row[0]
		var state: Vector3i = row[1]
		if cost > float(best.get(state, INF)):
			continue
		var here := Vector2i(state.x, state.y)
		if here == goal:
			var path: Array[Vector2i] = []
			var cur := state
			while cur != begin:
				path.push_front(Vector2i(cur.x, cur.y))
				cur = came[cur]
			return path
		for d in Grid.DIRS.size():
			var next: Vector2i = here + Grid.DIRS[d]
			if taken.has(next) or not Geo.is_open(ctx.grid, next):
				continue
			var step := 1.0
			if state.z != -1 and state.z != d:
				step += _TURN_COST
			var occupant := ctx.unit_at(next)
			if next != goal and occupant != null and occupant != ctx.caster:
				step += _UNIT_COST
			var nstate := Vector3i(next.x, next.y, d)
			var ncost := cost + step
			if ncost < float(best.get(nstate, INF)):
				best[nstate] = ncost
				came[nstate] = state
				open.append([ncost, nstate])
	return empty
func _commit_path(s: AimStep, i: int, origin: Vector2i) -> bool:
	var stored: Array[Vector2i] = []
	for c in draft:
		stored.append(c if s.kind == AimStep.Kind.PATH else c - origin)
	var err := behavior.validate_step(ctx, plan, i, stored)
	if err != "":
		last_error = err
		return false
	if i == 0:
		plan.cell = ctx.caster.cell
	plan.push(stored)
	draft = []
	return true
## Skips the current optional step and every step after it.
func skip() -> bool:
	var s := current_step()
	if s == null or not s.optional:
		return false
	draft = []
	while not is_complete():
		plan.push(null)
	return true
## Undo one thing: the last drawn tile, else the last finished step. False = nothing left, the caller cancels targeting.
func back() -> bool:
	if not draft.is_empty():
		draft.pop_back()
		return true
	if plan.inputs.is_empty():
		return false
	plan.pop()
	return true
## What the spell would do with the plan so far plus the cursor.
func preview() -> SpellResult:
	var p: SpellPlan = plan.duplicate_plan()
	var s := current_step()
	if s != null and hover_cell != Geo.NONE:
		var i := step_index()
		match s.kind:
			AimStep.Kind.UNIT, AimStep.Kind.TILE:
				p.cell = hover_cell
				p.lock_unit = false
				p.push(hover_cell)
			AimStep.Kind.DIRECTION, AimStep.Kind.PIVOT:
				p.push(Geo.snap_dir(hover_cell - _origin(i), not s.cardinal))
			AimStep.Kind.PATH, AimStep.Kind.FORK:
				# Draws from the unit (or the end of the drawn path) to the mouse.
				var origin := _origin(i)
				var shown := draft.duplicate()
				shown.append_array(route_to(hover_cell))
				var stored: Array[Vector2i] = []
				for c in shown:
					stored.append(c if s.kind == AimStep.Kind.PATH else c - origin)
				p.push(stored)
	if p.cell == Geo.NONE:
		return SpellResult.new()
	return behavior.resolve(ctx, p)
func _origin(i: int) -> Vector2i:
	return behavior.step_origin(ctx, plan, i)
```

=== scripts/spells/spell_tuning.gd ===
```gdscript
extends RefCounted
## Every spell-system balance number lives here. Spell scripts contain no magic values.
## Cast speed is NOT tuned here: spells use Ability.charge_speed like Burning Burst
## (ticks = ceil(100 / charge_speed), higher = faster). See electric_spells.gd.
## Secondary hits ("echoes": bounces, shockwaves, parallel arcs) deal this fraction of the damage roll.
const ECHO_FRACTION := 0.33
## Directional aiming and pivots snap to 8 compass directions. Set false for cardinal-only.
const ALLOW_DIAGONAL_AIM := true
# --- Chain Arc ---------------------------------------------------------------
## Chain Arc's pivot and fork aim in 8 directions. Set false for cardinal only.
const ARC_PIVOT_DIAGONAL := true
const ARC_BOUNCE_REACH := 2          # tiles each bounce arm travels from the anchor
const ARC_BOUNCE_MAX_UNITS := 2      # units one arm can hit
## Bounce arms per tier. Base has no bounce. Tier 2 = Pivot Targeting (one arm, rotated by the player).
## Tier 3 = Manual Fork (two arms mirrored 180 degrees apart; rotating one swings the other).
const ARC_ARMS_BY_TIER: Array[int] = [0, 1, 2]
# --- Thunder -----------------------------------------------------------------
## Cross arm length (in tiles) that deals full damage. 1 = the 5-tile plus sign.
const THUNDER_CORE_ARM := 1
## Shockwave arm length per tier. Tier 1 has none. Tier 2 stretches the cross (+4 tiles),
## Tier 3 stretches it once more and fills the 4 corners (+8 tiles over Tier 2).
const THUNDER_WAVE_ARM_BY_TIER: Array[int] = [0, 2, 3]
const THUNDER_WAVE_CORNERS_BY_TIER: Array[bool] = [false, false, true]
# --- Bolt --------------------------------------------------------------------
## Extra damage multiplier on the LAST unit the bolt pierces (Tier 2 and 3).
const BOLT_LAST_UNIT_BONUS := 0.33
const BOLT_PARALLEL_LENGTH := 3      # Tier 3: tiles in each side arc, centred on the last unit
const BOLT_PARALLEL_OFFSET := 1      # lanes beside the bolt line
# --- Surge -------------------------------------------------------------------
const SURGE_PATH_LENGTH := 8
## Fork segments per tier (tile cap and damage fraction of the ORIGINAL roll).
const SURGE_FORK_LENGTHS: Array[int] = [6, 4]
const SURGE_FORK_SCALES: Array[float] = [0.5, 0.25]
const SURGE_FORKS_BY_TIER: Array[int] = [0, 1, 2]
```

=== shaders/ps1_post.gdshader ===
```glsl
shader_type canvas_item;
// PS1-style finish for the whole 3D view. Runs as a full-screen pass over the finished 3D image
// (below the HUD), so the HUD, mouse picking and the camera are untouched.
//
//   1. LOW RES        every `virtual_height`-th of the screen becomes one chunky pixel. The screen is
//                     point-sampled at the pixel centre: no filtering, no smoothing, no anti-aliasing.
//                     Cells are a whole number of screen pixels so they are all the same size.
//   2. DITHER + DEPTH  colour is cut down to `color_levels` steps per channel (32 = the PS1's 15-bit
//                     colour) after adding a 4x4 Bayer pattern, exactly like the PS1's GPU dither.
//                     Smooth gradients (light falloff, fog, the sky) turn into the classic crosshatch
//                     instead of clean banding or smooth blends.
//
// The 4x4 pattern is laid on the LOW-RES pixel grid, so each dither dot is one chunky pixel.
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float virtual_height = 270.0;   // vertical resolution of the look (1080 / 4 = 270)
uniform float color_levels = 32.0;      // steps per channel. 32 = PS1 15-bit, 16 = chunkier
uniform float dither_strength = 1.0;    // 0 = plain posterize, 1 = PS1 amount, >1 = rougher
uniform float pixelate_mix : hint_range(0.0, 1.0) = 1.0;  // 0 = native resolution
// Colour grade, applied BEFORE the colour cut so the dither works on the final colours.
uniform float brightness = 1.15;
uniform float contrast = 1.05;
uniform float saturation = 1.2;
const float BAYER4[16] = float[16](
	 0.0,  8.0,  2.0, 10.0,
	12.0,  4.0, 14.0,  6.0,
	 3.0, 11.0,  1.0,  9.0,
	15.0,  7.0, 13.0,  5.0
);
void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;                       // real screen size in pixels
	float cell = max(floor(res.y / virtual_height + 0.5), 1.0);     // screen pixels per chunky pixel
	cell = mix(1.0, cell, pixelate_mix);
	vec2 cell_id = floor(FRAGCOORD.xy / cell);
	vec2 uv = (cell_id + 0.5) * cell / res;                   // centre of the chunky pixel
	vec3 c = texture(screen_tex, uv).rgb;
	ivec2 p = ivec2(int(mod(cell_id.x, 4.0)), int(mod(cell_id.y, 4.0)));
	float b = BAYER4[p.y * 4 + p.x];
	float threshold = (b + 0.5) / 16.0 - 0.5;                 // -0.47 .. +0.47 of one colour step
	c = (c - 0.5) * contrast + 0.5;
	c *= brightness;
	c = mix(vec3(dot(c, vec3(0.299, 0.587, 0.114))), c, saturation);
	float steps = max(color_levels - 1.0, 1.0);
	c = floor(c * steps + 0.5 + threshold * dither_strength) / steps;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
```

=== shaders/pseudo3d_panel.gdshader ===
```glsl
shader_type canvas_item;
// Fakes a flat panel turned away from the camera, in 2D, with no filtering.
//
// The panel is first drawn flat into a SubViewport. This shader draws that texture onto a quad
// that is panel_size wide and (panel_size.y + lift) tall. Moving along x, the panel loses `taper`
// of its height and rises by `lift` pixels at the far edge, so it reads as a card in perspective.
// Every output pixel is mapped back to ONE source pixel (floor, no blending) and pixels outside the
// panel are discarded, so edges are hard staircases: no anti-aliasing, no smoothing.
// Set the node's texture_filter to Nearest as well.
//
// Forward map for a source pixel (sx, sy), with t = x / W (mirrored when the far edge is the left):
//   k  = 1 - taper * t                      height scale at this column
//   oy = (lift + H/2 - lift * t) + (sy - H/2) * k
// Inverted below so each OUTPUT pixel picks its source pixel.
uniform vec2 panel_size = vec2(320.0, 112.0);
uniform float lift = 16.0;
uniform float taper : hint_range(0.0, 0.5) = 0.16;
uniform bool far_is_right = true;
void fragment() {
	vec2 quad = vec2(panel_size.x, panel_size.y + lift);
	vec2 o = floor(UV * quad) + 0.5;
	float t = o.x / panel_size.x;
	if (!far_is_right) {
		t = 1.0 - t;
	}
	float k = 1.0 - taper * t;
	float center_y = lift + panel_size.y * 0.5 - lift * t;
	float sy = panel_size.y * 0.5 + (o.y - center_y) / k;
	if (sy < 0.0 || sy >= panel_size.y) {
		discard;
	}
	vec2 src = vec2(floor(o.x), floor(sy)) + 0.5;
	COLOR = texture(TEXTURE, src / panel_size);
}
```

=== shaders/terrain_block.gdshader ===
```glsl
shader_type spatial;
render_mode specular_disabled;
// Draws one terrain block (a box whose origin is its x/z centre) from a 16x16 tile sheet.
//
//   top face   one tile per cell, chosen at random from `top_rect`, optionally flipped / rotated
//   side faces one tile column per face, chosen from `side_rect`; the tile is anchored to the
//              block's TOP edge, so a cliff always starts with its grass fringe and a block that
//              is only partly exposed shows the top part of the tile.
//
// Rects are in TILES on the sheet: (x, y, width, height). Which tiles go with which block is
// decided in scripts/battle/terrain_tiles.gd, not here.
//
// The choice is hashed from the cell position, so it is stable (no flicker, same every run) and
// works for GridMap's MultiMesh instances without any extra data.
//
// Everything that feeds the hash is a FLAT varying (identical for every pixel of a face). Never hash
// an interpolated value such as the normal: the hash is chaotic, so a one-ulp interpolation error
// picks a different tile per pixel and the side face tears into sub-texel noise.
//
// Sampling is done in whole texels (integer x/y inside the tile, then texel-centre fetches), so
// there are no fract() wrap-arounds that could flicker a row between two tiles.
//
// Anti-aliased pixels: each pixel blends the 4 nearest texels, but only across a band one SCREEN
// pixel(s) wide (`edge_px`) at the seam between texels ("sharp bilinear"). Up close the texels stay crisp, yet
// zooming in no longer shows hard stair-stepped blocks. Neighbour texels are looked up through the
// same tile logic and clamped to the tile, so nothing bleeds in from the next tile of the sheet.
// Set `smoothing` to 0 for the old pure-nearest look.
const int TILE_PX = 16;
const float TILE_PXF = 16.0;
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform ivec4 top_rect = ivec4(0, 0, 1, 1);
uniform ivec4 side_rect = ivec4(0, 0, 1, 1);
uniform bool top_flip = false;
uniform float block_height = 1.0;   // world units from the bottom face to the top face
uniform vec3 tint : source_color = vec3(1.0);
uniform float smoothing : hint_range(0.0, 1.0) = 0.0;   // 0 = hard PS1 texels, 1 = anti-aliased seams
uniform float edge_px : hint_range(0.5, 12.0) = 4.0;     // width of the soft seam between texels, in SCREEN pixels
varying vec3 v_pos;
varying flat vec2 v_cell;
// 0 = top, 1 = +x, 2 = -x, 3 = +z, 4 = -z, 5 = bottom. Taken from the vertex normal, so it is
// exactly the same number for every pixel of the face.
varying flat float v_face;
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
void vertex() {
	v_pos = VERTEX;
	// Per-instance origin (the cell), rounded to kill float noise.
	v_cell = floor(MODEL_MATRIX[3].xz + 0.5);
	vec3 a = abs(NORMAL);
	float face = 0.0;
	if (a.y >= a.x && a.y >= a.z) {
		face = NORMAL.y > 0.0 ? 0.0 : 5.0;
	} else if (a.x >= a.z) {
		face = NORMAL.x > 0.0 ? 1.0 : 2.0;
	} else {
		face = NORMAL.z > 0.0 ? 3.0 : 4.0;
	}
	v_face = face;
}
// One texel of the block's face. `p` is the texel inside `tile` for the top face, or (column inside
// the tile, texel rows counted down from the block's top edge) for a side face. Out-of-range
// neighbours are clamped, so a blend never reaches into another tile of the sheet.
vec3 fetch_texel(int face, ivec4 rect, ivec2 tile, ivec2 p) {
	ivec2 t = tile;
	ivec2 q;
	q.x = clamp(p.x, 0, TILE_PX - 1);
	if (face == 0) {
		q.y = clamp(p.y, 0, TILE_PX - 1);
	} else {
		int iy = max(p.y, 0);
		int rows_px = rect.w * TILE_PX;
		if (iy >= rows_px) {
			// Taller than the tile rows we were given. Do NOT restart the tile (that would repeat its
			// top fringe halfway down the cliff). Instead ping-pong over the lower half of the last
			// row: it runs on from the last texel row and the joins are seamless.
			int m = (iy - rows_px) % TILE_PX;
			iy = rows_px - TILE_PX + (m < 8 ? 15 - m : m);
		}
		t.y = iy / TILE_PX;
		q.y = iy - t.y * TILE_PX;
	}
	t = clamp(t, ivec2(0), rect.zw - ivec2(1));
	ivec2 texel = (rect.xy + t) * TILE_PX + q;
	// Texel centre: no bleeding from neighbouring tiles.
	return textureLod(atlas, (vec2(texel) + 0.5) / vec2(textureSize(atlas, 0)), 0.0).rgb;
}
void fragment() {
	int face = int(v_face + 0.5);
	ivec4 rect;
	ivec2 tile;   // which tile of the rect (column, row) this pixel reads
	vec2 pf;      // continuous position in texels (top: inside the tile; side: x inside tile, y = rows down from the top edge)
	if (face == 0) {
		rect = top_rect;
		tile = ivec2(int(hash21(v_cell + 1.7) * float(rect.z)), int(hash21(v_cell + 9.1) * float(rect.w)));
		vec2 uv = v_pos.xz + 0.5;
		if (top_flip) {
			int o = int(hash21(v_cell + 4.3) * 8.0);
			if ((o & 1) != 0) { uv.x = 1.0 - uv.x; }
			if ((o & 2) != 0) { uv.y = 1.0 - uv.y; }
			if ((o & 4) != 0) { uv = uv.yx; }
		}
		pf = uv * TILE_PXF;
	} else {
		rect = side_rect;
		// Horizontal: 0..1 left to right as seen from OUTSIDE the face, so no face is mirrored.
		float along;
		if (face == 1) { along = -v_pos.z; }
		else if (face == 2) { along = v_pos.z; }
		else if (face == 3) { along = v_pos.x; }
		else { along = -v_pos.x; }
		tile.x = int(hash21(v_cell + vec2(float(face) * 7.31, float(face) * 3.17)) * float(rect.z));
		tile.y = 0;
		// Vertical: texel rows counted down from the block's top edge.
		float depth_px = max(block_height * 0.5 - v_pos.y, 0.0) * TILE_PXF;
		pf = vec2((along + 0.5) * TILE_PXF, depth_px);
	}
	vec3 c;
	if (smoothing <= 0.0) {
		// Pure nearest (the default): one texel fetch instead of four. Uniform branch, so it is free.
		c = fetch_texel(face, rect, tile, ivec2(floor(pf)));
	} else {
		// Sharp bilinear: blend width = one screen pixel measured in texels. Capped at 1 texel.
		vec2 box = clamp(fwidth(pf) * edge_px * smoothing, vec2(0.0001), vec2(1.0));
		vec2 tx = pf - 0.5 * box;
		ivec2 base = ivec2(floor(tx));
		vec2 w = smoothstep(vec2(1.0) - box, vec2(1.0), fract(tx));
		vec3 c00 = fetch_texel(face, rect, tile, base);
		vec3 c10 = fetch_texel(face, rect, tile, base + ivec2(1, 0));
		vec3 c01 = fetch_texel(face, rect, tile, base + ivec2(0, 1));
		vec3 c11 = fetch_texel(face, rect, tile, base + ivec2(1, 1));
		c = mix(mix(c00, c10, w.x), mix(c01, c11, w.x), w.y);
	}
	ALBEDO = c * tint;
	ROUGHNESS = 1.0;
}
```

=== ui/ability_row.gd ===
```gdscript
extends HBoxContainer
## One line in the equipment window's ability list: name on the left, AP cost on the right.
## Everything else (range, radius, charge, save, damage, tiers) is in the hover tooltip card,
## the same card the hotbar shows. Spells use the accent colour, weapon attacks the ink colour.
## Greyed when the unit can't pay for the ability right now.
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/ability_text.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const Unit = preload("res://scripts/battle/unit.gd")
var _tip := {}
func setup(u: Unit, a: Ability) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_constant_override("separation", 8)
	_tip = AbilityText.tooltip(u, a)
	tooltip_text = a.display_name   # any non-empty text turns the tooltip on; _make_custom_tooltip draws the card
	var ready := u.can_use(a)
	var color: Color = Palette.INK_LIGHT
	if ready:
		color = Palette.ACCENT if AbilityText.is_spell(a) else Palette.INK
	var name_label := _label(a.display_name, color)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.clip_text = true
	add_child(name_label)
	var cost := _label(AbilityText.cost_name(a), Palette.INK_LIGHT)
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(cost)
func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color", color)
	return l
func _make_custom_tooltip(_for_text: String) -> Object:
	return TooltipCard.build(_tip)
```

=== ui/ability_slot.gd ===
```gdscript
class_name AbilitySlot
extends Button
## One square on the action bar. Placeholder icon text: "AA" = weapon action, "SS" = spell action.
## A slot with no ability is an empty, disabled square so the grid keeps its shape.
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/ability_text.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const SLOT_SIZE := Vector2(48, 48)
## Thin outline normally; thick outline plus a ▶ cursor when hovered or being aimed.
const THIN := 2
const THICK := 4
var ability: Ability = null
var _border: Color = Palette.INK_LIGHT
var _aiming: bool = false
var _cursor: Label = null
func setup(a: Ability) -> void:
	ability = a
	custom_minimum_size = SLOT_SIZE
	focus_mode = Control.FOCUS_NONE
	_ensure_cursor()
	if a == null:
		text = ""
		disabled = true
		_border = Palette.INK_LIGHT
	else:
		var spell := AbilityText.is_spell(a)
		text = "SS" if spell else "AA"
		_border = Palette.ACCENT if spell else Palette.INK
	_apply_styles(false)
## usable: the unit can pay for it right now. aiming: this is the ability being targeted.
func set_state(usable: bool, aiming: bool) -> void:
	if ability == null:
		return
	disabled = not usable
	_apply_styles(aiming)
func _apply_styles(aiming: bool) -> void:
	_aiming = aiming
	add_theme_stylebox_override("normal", _box(Palette.PANEL, _border, THICK if aiming else THIN))
	add_theme_stylebox_override("hover", _box(Palette.PANEL, _border, THICK))
	add_theme_stylebox_override("pressed", _box(Palette.INK, Palette.INK, THICK))
	add_theme_stylebox_override("hover_pressed", _box(Palette.INK, Palette.INK, THICK))
	add_theme_stylebox_override("disabled", _box(Palette.PANEL, Palette.INK_LIGHT, THIN))
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_theme_color_override("font_color", _border if _border != Palette.INK_LIGHT else Palette.INK_LIGHT)
	add_theme_color_override("font_hover_color", Palette.INK)
	add_theme_color_override("font_pressed_color", Palette.PANEL)
	add_theme_color_override("font_hover_pressed_color", Palette.PANEL)
	add_theme_color_override("font_disabled_color", Palette.INK_LIGHT)
	_update_cursor()
func _box(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = border
	b.set_border_width_all(width)
	# Hard pixel corners: no radius. Same content margins in every state so text never shifts; the
	# extra top margin drops the label below the ▶ cursor that sits in the top-left corner.
	b.content_margin_left = 6
	b.content_margin_right = 6
	b.content_margin_top = 10
	b.content_margin_bottom = 2
	return b
# --- ▶ cursor -----------------------------------------------------------------
func _ensure_cursor() -> void:
	if _cursor != null:
		return
	_cursor = Label.new()
	_cursor.text = "\u25b6"
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.position = Vector2(6, 4)
	_cursor.add_theme_color_override("font_color", Palette.INK)
	_cursor.visible = false
	add_child(_cursor)
	mouse_entered.connect(_update_cursor)
	mouse_exited.connect(_update_cursor)
func _update_cursor() -> void:
	if _cursor == null:
		return
	_cursor.visible = ability != null and not disabled and (_aiming or is_hovered())
```

=== ui/ability_text.gd ===
```gdscript
extends RefCounted
## Shared wording for abilities, used by the command menu and the inspect panel.
const Ability = preload("res://scripts/battle/ability.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Keywords = preload("res://scripts/spells/keywords.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
## Middle dot between the school and the subschool, and between range and cost.
const DOT := "\u00b7"
## 1.5 -> "1.5", 3.0 -> "3".
static func ap_str(v: float) -> String:
	return String.num(v, 1).trim_suffix(".0")
## 1 -> "1 turn", 2 -> "2 turns".
static func turns_str(n: int) -> String:
	return "%d turn%s" % [n, "" if n == 1 else "s"]
## "Scales with STR (B)." plus the bonus it gives this unit right now when `u` is known.
static func scaling_line(u: Unit, a: Ability) -> String:
	if a.scaling_grade == Ability.Grade.NONE:
		return ""
	var line := "Scales with %s (%s)" % [String(Ability.Stat.keys()[a.stat]), Tuning.grade_letter(a.scaling_grade)]
	if u != null:
		line += ": %+d damage" % Rules.scaling_bonus(u, a)
	return line + "."
## "Requires 2 Rogue." or "Requires 2 Cinder, 1 Torrent." for a learnable skill, with the unit's own ranks when `u` is
## known: "(you: 2, 0)". "" for anything else.
static func requirement_line(u: Unit, a: Ability) -> String:
	if not a.has_method("all_requirements"):
		return ""
	var reqs: Dictionary = a.call("all_requirements")
	var need: Array[String] = []
	var have: Array[String] = []
	for d: StringName in reqs.keys():
		need.append("%d %s" % [int(reqs[d]), Discipline.display_name(d)])
		if u != null:
			have.append(str(u.discipline_rank(d)))
	var line := "Requires " + ", ".join(need)
	if u != null:
		line += " (you: %s)" % ", ".join(have)
	return line + "."
## "Cooldown: 2 turns." Empty for abilities without one.
static func cooldown_line(_u: Unit, a: Ability) -> String:
	if a.cooldown_turns <= 0:
		return ""
	return "Cooldown: %s." % turns_str(a.cooldown_turns)
## "1.5 AP", or "1.5 / 3 / 5 AP" for a spell with tiers.
static func cost_name(a: Ability) -> String:
	var max_tier: Variant = a.get("max_tier")
	if max_tier != null and int(max_tier) > 1:
		var parts: Array[String] = []
		for t in range(1, int(max_tier) + 1):
			parts.append(ap_str(a.ap_cost_for_tier(t)))
		return " / ".join(parts) + " AP"
	return "%s AP" % ap_str(a.ap_cost)
## "Spell L2" or "Weapon". Spells no longer spend slots; this only labels them.
static func resource_text(u: Unit, a: Ability) -> String:
	var affordable := "ready"
	if not u.is_available(a):
		affordable = "not memorized"
	elif u.on_cooldown(a):
		affordable = "cooldown %s" % turns_str(u.cooldown_left(a))
	elif not u.can_use(a):
		affordable = "needs %s AP (has %s)" % [ap_str(a.ap_cost), ap_str(u.ap)]
	return ("Spell L%d, " % a.slot_level if a.slot_level > 0 else "") + affordable
## "Range 6" or "Range 6 | Radius 2".
static func shape_text(a: Ability) -> String:
	var s := "Range %d" % a.range_tiles
	if a.area_radius > 0:
		s += " | Radius %d" % a.area_radius
	return s
## "" for instant abilities, otherwise "Charge: 4 ticks".
static func charge_text(a: Ability) -> String:
	if not a.is_charged():
		return ""
	return "Charge: %d ticks" % a.charge_ticks()
## One line, for the inspect panel.
static func summary(u: Unit, a: Ability) -> String:
	var parts: Array[String] = [a.display_name, "[%s]" % cost_name(a), resource_text(u, a), shape_text(a)]
	var charge := charge_text(a)
	if charge != "":
		parts.append(charge)
	return "  ".join(parts)
## Multi-line text for the action bar's description box.
static func detail(u: Unit, a: Ability) -> String:
	var lines: Array[String] = [
		"%s   [%s]" % [a.display_name, cost_name(a)],
		"%s | %s" % [resource_text(u, a), shape_text(a)],
	]
	var charge := charge_text(a)
	if charge != "":
		lines.append(charge)
	var stat_name := String(Ability.Stat.keys()[a.stat])
	match a.roll:
		Ability.Roll.ATTACK:
			lines.append("Attack roll (%s)" % stat_name)
		Ability.Roll.SAVE:
			lines.append("Target saves with %s (DC from %s)" % [String(Ability.Stat.keys()[a.save_stat]), stat_name])
		Ability.Roll.AUTO:
			lines.append("Auto-hit")
	if a.damage_dice != "":
		var dmg := "Damage: %s" % a.damage_dice
		if a.damage_bonus != 0:
			dmg += " %+d" % a.damage_bonus
		var magical := a.damage_type == Ability.DamageType.MAGICAL
		dmg += " %s" % ("magical" if magical else "physical")
		lines.append(dmg)
		lines.append("Hits Magic Barrier, builds Fracture" if magical else "Hits Physical Armor, builds Armor Shred")
	return "\n".join(lines)
## Highest tier this ability offers (1 for weapons and untiered abilities).
static func tier_count(a: Ability) -> int:
	var max_tier: Variant = a.get("max_tier")
	return int(max_tier) if max_tier != null and int(max_tier) > 1 else 1
## Short text for the action bar: the name, then one line of numbers, then one line of effect.
## "Chain Arc" / "1 AP | Range 6 | 5 ticks" / "DEX save | 2d6 magical".
static func brief(a: Ability) -> String:
	var facts: Array[String] = [cost_name(a), "Range %d" % a.range_tiles]
	if a.area_radius > 0:
		facts.append("Radius %d" % a.area_radius)
	if a.is_charged():
		facts.append("%d ticks" % a.charge_ticks())
	var effect: Array[String] = []
	match a.roll:
		Ability.Roll.ATTACK:
			effect.append("Attack roll")
		Ability.Roll.SAVE:
			effect.append("%s save" % String(Ability.Stat.keys()[a.save_stat]))
		Ability.Roll.AUTO:
			effect.append("Auto-hit")
	if a.damage_dice != "":
		var dmg := a.damage_dice
		if a.damage_bonus != 0:
			dmg += " %+d" % a.damage_bonus
		effect.append("%s %s" % [dmg, "magical" if a.damage_type == Ability.DamageType.MAGICAL else "physical"])
	return "%s\n%s\n%s" % [a.display_name, " | ".join(facts), " | ".join(effect)]
## Weapon actions vs spell actions on the action bar. Magical damage or a spell slot = spell.
static func is_spell(a: Ability) -> bool:
	return a.damage_type == Ability.DamageType.MAGICAL or a.slot_level > 0
## "2d6 magic damage", "1d8+3 physical damage".
static func damage_text(a: Ability) -> String:
	if a.damage_dice == "":
		return "damage"
	var dmg := a.damage_dice
	if a.damage_bonus != 0:
		dmg += "%+d" % a.damage_bonus
	return "%s %s damage" % [dmg, "magic" if a.damage_type == Ability.DamageType.MAGICAL else "physical"]
## How an ability is aimed when it has no `aim_text` of its own.
static func _default_aim(a: Ability) -> String:
	return "Target: a tile." if a.area_radius > 0 else "Target: one unit."
## What an ability does when it has no `effect_text` of its own. {dmg} is filled in by body_groups().
static func _default_effect(a: Ability) -> String:
	if a.area_radius > 0:
		return "Deals {dmg} to every unit within radius %d of the target tile." % a.area_radius
	return "Deals {dmg} to the target."
## The bullets that sit ABOVE the tiers, as groups (the card draws a divider before each group):
##   1. timing and aim   "Charge: 5 ticks."  "Target: one enemy with a clear line."   ("Charge: instant." for an uncharged spell)
##   2. effect           "Deals 2d6 magic damage to the target."   (an `effect_text` with "\n" in it is several bullets)
## Everything is written from the ability's numbers so it cannot drift from them. [Keyword]s are glossary
## entries (keywords.gd); the tooltip shows each one as its own card.
static func body_groups(a: Ability) -> Array[Array]:
	var extra := {"dmg": damage_text(a)}
	var timing: Array[String] = []
	if a.is_charged():
		timing.append("Charge: %d ticks." % a.charge_ticks())
	elif is_spell(a):
		timing.append("Charge: instant.")
	timing.append(Keywords.fill(a.aim_text if a.aim_text != "" else _default_aim(a), extra))
	var effect: Array[String] = []
	for line in (a.effect_text if a.effect_text != "" else _default_effect(a)).split("\n", false):
		effect.append(Keywords.fill(line, extra))
	var groups: Array[Array] = [timing, effect]
	return groups
## The bullets that always sit at the BOTTOM, below the tiers:
##   "DEX save (DC INT)."  "Builds Fracture."   (or "Attack roll (STR)."  "Builds Armor Shred.")
static func rule_lines(a: Ability) -> Array[String]:
	var rules: Array[String] = []
	var stat_name := String(Ability.Stat.keys()[a.stat])
	match a.roll:
		Ability.Roll.ATTACK:
			rules.append("Attack roll (%s)." % stat_name)
		Ability.Roll.SAVE:
			rules.append("%s save (DC %s)." % [String(Ability.Stat.keys()[a.save_stat]), stat_name])
		Ability.Roll.AUTO:
			rules.append("Auto-hit.")
	if a.damage_dice != "":
		rules.append("Builds Fracture." if a.damage_type == Ability.DamageType.MAGICAL else "Builds Armor Shred.")
	return rules
## Every bullet except the tiers, as one paragraph (used for keyword lookup and tests).
static func body_text(a: Ability) -> String:
	var parts: Array[String] = []
	for group in body_groups(a):
		for line in group:
			parts.append(String(line))
	parts.append_array(rule_lines(a))
	return " ".join(parts)
## One short line per tier (Base first), tokens filled in. Empty for weapons and untiered abilities.
static func tier_lines(a: Ability) -> Array[String]:
	var out: Array[String] = []
	var tier_text: Variant = a.get("tier_text")
	if tier_text != null:
		for t in (tier_text as Array):
			out.append(Keywords.fill(String(t)) if String(t) != "" else "")
	return out
## Everything the hotbar tooltip shows for one ability, as plain data (ui/hud/tooltip_card.gd draws it).
## Only what is unique to this ability goes on the card. Rules shared with other abilities are [Keyword]s,
## listed in "keywords" and drawn as their own cards beside it.
##   title    name              subtitle  school, or WEAPON ATTACK / SPELL
##   stats    RANGE 6 . 1.5 / 3 / 5 AP     blocks  groups of bullets above the tiers   rules  bullets below the tiers
##   tiers    one line per tier            keywords  glossary names used above
static func tooltip(u: Unit, a: Ability, _can_act: bool = true) -> Dictionary:
	var school: Variant = a.get("school")
	var sub_school: Variant = a.get("subschool")
	var subtitle := "SPELL" if is_spell(a) else "WEAPON ATTACK"
	if school != null and String(school) != "":
		subtitle = String(school).to_upper()
		if sub_school != null and String(sub_school) != "":
			subtitle += " %s %s" % [DOT, String(sub_school).to_upper()]
	var body := body_text(a)
	var tiers := tier_lines(a)
	var footer: Array[String] = []
	if u != null and u.on_cooldown(a):
		footer.append("On cooldown: ready in %s" % turns_str(u.cooldown_left(a)))
	elif u != null and not u.can_use(a):
		footer.append("Not enough AP (have %s)" % ap_str(u.ap))
	var rules := rule_lines(a)
	for extra in [requirement_line(u, a), scaling_line(u, a), cooldown_line(u, a)]:
		if extra != "":
			rules.append(extra)
	return {
		"title": a.display_name,
		"subtitle": subtitle,
		"stats": "RANGE %d %s %s" % [a.range_tiles, DOT, cost_name(a).to_upper()],
		"rank": "",
		"body": body,
		"blocks": body_groups(a),
		"tiers": tiers,
		"rules": rules,
		"keywords": Keywords.in_text(body + " " + " ".join(tiers)),
		"sections": [],
		"footer": footer,
	}
```

=== ui/action_bar.gd ===
```gdscript
class_name ActionBar
extends HBoxContainer
## Bottom-center action bar, Baldur's Gate style: weapon actions, spell actions, a short
## description box that also holds the Tier / Lock controls while aiming, and the Equipment (I) button.
## Emits intent only; battle_view decides what a press means. Same API as the old command menu.
signal ability_pressed(ability: Ability)
signal end_turn_pressed
signal equipment_pressed
## Tier button pressed while aiming a tiered spell (same as keys 1 / 2 / 3).
signal tier_selected(tier: int)
## Lock Tile / Unit button pressed while aiming a charged spell: false = the tile, true = the unit.
signal lock_mode_changed(lock_on_unit: bool)
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/ability_text.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const AbilitySlotScript = preload("res://ui/ability_slot.gd")
## Squares always shown per group, so the bar keeps its size. More abilities add rows.
const MIN_WEAPON_SLOTS := 6
const MIN_SPELL_SLOTS := 8
const HINT := "Click a tile to move, or pick an ability."
@onready var _weapon_grid: GridContainer = %WeaponGrid
@onready var _spell_grid: GridContainer = %SpellGrid
@onready var _end_turn: Button = %EndTurn
@onready var _description: Label = %Description
@onready var _aim_box: VBoxContainer = %AimBox
@onready var _tier_row: HBoxContainer = %TierRow
@onready var _tier1: Button = %Tier1
@onready var _tier2: Button = %Tier2
@onready var _tier3: Button = %Tier3
@onready var _lock_row: HBoxContainer = %LockRow
@onready var _lock_tile: Button = %LockTile
@onready var _lock_unit: Button = %LockUnit
@onready var _equipment: Button = %EquipmentButton
var _unit: Unit = null
var _shown: Array[Ability] = []
var _slots: Array[AbilitySlotScript] = []
var _hovered: Ability = null
var _targeting: Ability = null
var _can_act: bool = false
var _tier_buttons: Array[Button] = []
var _aim_tier: int = 1
var _aim_lock_unit: bool = false
func _ready() -> void:
	_tier_buttons = [_tier1, _tier2, _tier3]
	_end_turn.pressed.connect(func() -> void: end_turn_pressed.emit())
	_equipment.pressed.connect(func() -> void: equipment_pressed.emit())
	for i in _tier_buttons.size():
		var tier := i + 1
		_tier_buttons[i].pressed.connect(func() -> void: tier_selected.emit(tier))
	_lock_tile.pressed.connect(func() -> void: lock_mode_changed.emit(false))
	_lock_unit.pressed.connect(func() -> void: lock_mode_changed.emit(true))
	_refresh_description()
	_refresh_aim()
## can_act: it is the player's turn, the unit is not mid-cast and not walking.
## targeting: the ability currently being aimed, or null.
func update_commands(unit: Unit, can_act: bool, targeting: Ability, can_end_turn: bool) -> void:
	if unit != _unit or (unit != null and unit.abilities != _shown):
		_rebuild(unit)
	_unit = unit
	_can_act = can_act
	_targeting = targeting
	_end_turn.disabled = not can_end_turn
	if unit != null:
		for slot in _slots:
			slot.set_state(can_act and unit.can_use(slot.ability), slot.ability == targeting)
	_refresh_description()
	_refresh_aim()
## Current Tier / Lock choice for the ability being aimed. battle_view calls this whenever the
## preview refreshes, so the buttons always show what a click would do.
func set_aim(tier: int, lock_on_unit: bool) -> void:
	_aim_tier = tier
	_aim_lock_unit = lock_on_unit
	_refresh_aim()
## Tier row: only for spells with tiers. Lock row: only for charged spells. The whole box is
## hidden for plain attacks, so the bar stays quiet unless there is a choice to make.
func _refresh_aim() -> void:
	var a := _targeting
	if _unit == null or a == null:
		_aim_box.visible = false
		return
	var tiers := AbilityText.tier_count(a)
	_tier_row.visible = tiers > 1
	_lock_row.visible = a.is_charged()
	_aim_box.visible = _tier_row.visible or _lock_row.visible
	for i in _tier_buttons.size():
		var tier := i + 1
		var btn := _tier_buttons[i]
		btn.visible = tier <= tiers
		if tier > tiers:
			continue
		var cost := a.ap_cost_for_tier(tier)
		btn.text = "%d  %s AP" % [tier, AbilityText.ap_str(cost)]
		btn.set_pressed_no_signal(tier == _aim_tier)
		btn.disabled = tier != _aim_tier and not _unit.can_afford(cost)
	_lock_tile.set_pressed_no_signal(not _aim_lock_unit)
	_lock_unit.set_pressed_no_signal(_aim_lock_unit)
func _rebuild(unit: Unit) -> void:
	for grid: GridContainer in [_weapon_grid, _spell_grid]:
		for child in grid.get_children():
			grid.remove_child(child)
			child.queue_free()
	_slots.clear()
	_shown.clear()
	_hovered = null
	if unit == null:
		_pad(_weapon_grid, 0, MIN_WEAPON_SLOTS)
		_pad(_spell_grid, 0, MIN_SPELL_SLOTS)
		return
	_shown = unit.abilities.duplicate()
	var weapons := 0
	var spells := 0
	for a: Ability in unit.abilities:
		if AbilityText.is_spell(a):
			_add_slot(_spell_grid, a)
			spells += 1
		else:
			_add_slot(_weapon_grid, a)
			weapons += 1
	_pad(_weapon_grid, weapons, MIN_WEAPON_SLOTS)
	_pad(_spell_grid, spells, MIN_SPELL_SLOTS)
func _add_slot(grid: GridContainer, a: Ability) -> void:
	var slot := AbilitySlotScript.new()
	grid.add_child(slot)
	slot.setup(a)
	slot.pressed.connect(func() -> void: ability_pressed.emit(a))
	slot.mouse_entered.connect(func() -> void:
		_hovered = a
		_refresh_description())
	slot.mouse_exited.connect(func() -> void:
		if _hovered == a:
			_hovered = null
			_refresh_description())
	_slots.append(slot)
## Fill the group out to its minimum, then to a whole last row.
func _pad(grid: GridContainer, used: int, minimum: int) -> void:
	var total := maxi(used, minimum)
	total = int(ceil(float(total) / float(grid.columns))) * grid.columns
	for _i in total - used:
		var empty := AbilitySlotScript.new()
		grid.add_child(empty)
		empty.setup(null)
func _refresh_description() -> void:
	var shown: Ability = _hovered if _hovered != null else _targeting
	if _unit == null:
		_description.text = ""
	elif shown != null:
		_description.text = AbilityText.brief(shown)
	elif _can_act:
		_description.text = HINT
	else:
		_description.text = "Hover an ability to read about it."
```

=== ui/action_bar.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/action_bar.gd" id="2_script"]
[node name="ActionBar" type="HBoxContainer"]
mouse_filter = 2
theme = ExtResource("1_theme")
theme_override_constants/separation = 6
script = ExtResource("2_script")
[node name="ActionsPanel" type="PanelContainer" parent="."]
custom_minimum_size = Vector2(0, 200)
layout_mode = 2
mouse_filter = 0
[node name="Rows" type="VBoxContainer" parent="ActionsPanel"]
layout_mode = 2
mouse_filter = 2
[node name="Groups" type="HBoxContainer" parent="ActionsPanel/Rows"]
layout_mode = 2
mouse_filter = 2
theme_override_constants/separation = 24
[node name="WeaponGroup" type="VBoxContainer" parent="ActionsPanel/Rows/Groups"]
layout_mode = 2
mouse_filter = 2
[node name="WeaponTitle" type="Label" parent="ActionsPanel/Rows/Groups/WeaponGroup"]
layout_mode = 2
mouse_filter = 2
text = "WEAPON ACTIONS"
[node name="WeaponGrid" type="GridContainer" parent="ActionsPanel/Rows/Groups/WeaponGroup"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_override_constants/h_separation = 4
theme_override_constants/v_separation = 4
columns = 3
[node name="SpellGroup" type="VBoxContainer" parent="ActionsPanel/Rows/Groups"]
layout_mode = 2
mouse_filter = 2
[node name="SpellTitle" type="Label" parent="ActionsPanel/Rows/Groups/SpellGroup"]
layout_mode = 2
mouse_filter = 2
text = "SPELL ACTIONS"
[node name="SpellGrid" type="GridContainer" parent="ActionsPanel/Rows/Groups/SpellGroup"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_override_constants/h_separation = 4
theme_override_constants/v_separation = 4
columns = 4
[node name="EndTurn" type="Button" parent="ActionsPanel/Rows"]
unique_name_in_owner = true
layout_mode = 2
focus_mode = 0
text = "End Turn"
[node name="DescriptionPanel" type="PanelContainer" parent="."]
custom_minimum_size = Vector2(300, 200)
layout_mode = 2
mouse_filter = 0
[node name="DescBox" type="VBoxContainer" parent="DescriptionPanel"]
layout_mode = 2
mouse_filter = 2
theme_override_constants/separation = 6
[node name="Description" type="Label" parent="DescriptionPanel/DescBox"]
unique_name_in_owner = true
custom_minimum_size = Vector2(0, 60)
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 3
mouse_filter = 2
autowrap_mode = 3
clip_text = true
[node name="AimBox" type="VBoxContainer" parent="DescriptionPanel/DescBox"]
unique_name_in_owner = true
visible = false
layout_mode = 2
mouse_filter = 2
theme_override_constants/separation = 4
[node name="TierRow" type="HBoxContainer" parent="DescriptionPanel/DescBox/AimBox"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_override_constants/separation = 4
[node name="TierLabel" type="Label" parent="DescriptionPanel/DescBox/AimBox/TierRow"]
custom_minimum_size = Vector2(44, 0)
layout_mode = 2
mouse_filter = 2
text = "Tier"
[node name="Tier1" type="Button" parent="DescriptionPanel/DescBox/AimBox/TierRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
toggle_mode = true
[node name="Tier2" type="Button" parent="DescriptionPanel/DescBox/AimBox/TierRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
toggle_mode = true
[node name="Tier3" type="Button" parent="DescriptionPanel/DescBox/AimBox/TierRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
toggle_mode = true
[node name="LockRow" type="HBoxContainer" parent="DescriptionPanel/DescBox/AimBox"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_override_constants/separation = 4
[node name="LockLabel" type="Label" parent="DescriptionPanel/DescBox/AimBox/LockRow"]
custom_minimum_size = Vector2(44, 0)
layout_mode = 2
mouse_filter = 2
text = "Lock"
[node name="LockTile" type="Button" parent="DescriptionPanel/DescBox/AimBox/LockRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
toggle_mode = true
button_pressed = true
text = "Tile"
[node name="LockUnit" type="Button" parent="DescriptionPanel/DescBox/AimBox/LockRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
toggle_mode = true
text = "Unit"
[node name="EquipmentPanel" type="PanelContainer" parent="."]
custom_minimum_size = Vector2(170, 200)
layout_mode = 2
mouse_filter = 0
[node name="EquipmentButton" type="Button" parent="EquipmentPanel"]
unique_name_in_owner = true
layout_mode = 2
focus_mode = 0
text = "Equipment (I)"
```

=== ui/active_unit_panel.gd ===
```gdscript
class_name ActiveUnitPanel
extends PanelContainer
## Bottom-left panel for the unit whose turn it is. Read-only view of a Unit.
const SideTint = preload("res://ui/side_tint.gd")
const AbilityText = preload("res://ui/ability_text.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitPortrait = preload("res://ui/unit_portrait.gd")
const VitalsBar = preload("res://ui/vitals_bar.gd")
@export var hp_tween_seconds: float = 0.25
## Alpha of the AP readout when the unit cannot afford even a Base attack.
@export_range(0.0, 1.0) var spent_alpha: float = 0.5
@onready var _portrait: UnitPortrait = %Portrait
@onready var _name_label: Label = %NameLabel
@onready var _side_tag: Label = %SideTag
@onready var _vitals: VitalsBar = %Vitals
@onready var _ap: Label = %Ap
@onready var _move: Label = %Move
@onready var _costs: Label = %Costs
var _unit: Unit = null
func _ready() -> void:
	_vitals.anim_seconds = hp_tween_seconds
func update_unit(unit: Unit) -> void:
	visible = unit != null
	if unit == null:
		_unit = null
		return
	_unit = unit
	_portrait.set_unit(unit)
	_name_label.text = unit.unit_name
	_side_tag.text = SideTint.side_name(unit.side).to_upper()
	_side_tag.add_theme_color_override("font_color", SideTint.color_for(unit.side))
	_vitals.set_unit(unit)
	_ap.text = "AP %s/%s" % [AbilityText.ap_str(unit.ap), AbilityText.ap_str(unit.max_ap)]
	_ap.modulate.a = 1.0 if unit.can_afford(Tuning.AP_ATTACK_COST) else spent_alpha
	_move.text = "MOVE %d/%d" % [unit.movement, unit.move_range]
	_costs.text = _costs_text()
## What one attack or spell costs, so the player can plan the turn: Base / Tier 2 / Tier 3, plus regen per turn.
func _costs_text() -> String:
	return "COST %s/%s/%s AP +%s/TURN" % [
		AbilityText.ap_str(Tuning.AP_ATTACK_COST),
		AbilityText.ap_str(Tuning.AP_ATTACK_COST + Tuning.AP_TIER2_SURCHARGE),
		AbilityText.ap_str(Tuning.AP_ATTACK_COST + Tuning.AP_TIER3_SURCHARGE),
		AbilityText.ap_str(Tuning.AP_REGEN)]
```

=== ui/active_unit_panel.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/active_unit_panel.gd" id="2_script"]
[ext_resource type="PackedScene" path="res://ui/unit_portrait.tscn" id="3_portrait"]
[ext_resource type="Script" path="res://ui/vitals_bar.gd" id="9_vitals"]
[node name="ActiveUnitPanel" type="PanelContainer"]
custom_minimum_size = Vector2(380, 0)
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Rows" type="VBoxContainer" parent="."]
layout_mode = 2
mouse_filter = 2
[node name="Header" type="HBoxContainer" parent="Rows"]
layout_mode = 2
mouse_filter = 2
[node name="Portrait" parent="Rows/Header" instance=ExtResource("3_portrait")]
unique_name_in_owner = true
custom_minimum_size = Vector2(64, 64)
layout_mode = 2
[node name="Info" type="VBoxContainer" parent="Rows/Header"]
layout_mode = 2
size_flags_vertical = 4
mouse_filter = 2
[node name="NameLabel" type="Label" parent="Rows/Header/Info"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Name"
[node name="SideTag" type="Label" parent="Rows/Header/Info"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "PLAYER"
[node name="Vitals" type="Control" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
script = ExtResource("9_vitals")
[node name="Pips" type="HBoxContainer" parent="Rows"]
layout_mode = 2
mouse_filter = 2
[node name="Ap" type="Label" parent="Rows/Pips"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "AP 0 / 7"
[node name="Move" type="Label" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "Move 0 / 0"
[node name="Costs" type="Label" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "Cost 1 / 2.5 / 4.5 AP  |  +2 per turn"
```

=== ui/attack_forecast.gd ===
```gdscript
extends RefCounted
## Fire Emblem-style forecast numbers for one attacker -> defender pair. Pure maths, no state.
## Mirrors Rules.resolve_attack / resolve_save (d20 + mod + PROF vs AC / DC; nat 20 always hits
## and crits, nat 1 always misses; advantage = best of two d20s, disadvantage = worst of two).
## Rules has no probability API and may not be edited, so the formulas are repeated here.
const Ability = preload("res://scripts/battle/ability.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
## Phase 2: ATTACK rolls no longer use d20 vs AC. Hit % = Rules.hit_chance (accuracy + DEX), then
## Rules.chance_with_mode for Advantage / Disadvantage. SAVE rolls are unchanged.
const NOT_APPLICABLE := -1
## Row for TargetPreviewPanel. hit / crit are percentages, or NOT_APPLICABLE.
static func build(attacker: Unit, defender: Unit, ability: Ability, mode: int) -> Dictionary:
	var dice := _parse_dice(ability.damage_dice)
	var bonus := ability.damage_bonus + Rules.scaling_bonus(attacker, ability)
	var dmg_min := maxi(dice.x + bonus, 0)
	var dmg_max := maxi(dice.x * dice.y + bonus, 0)
	var dmg_avg := maxi(roundi(dice.x * (dice.y + 1) / 2.0) + bonus, 0)
	var hit := 100
	var crit := NOT_APPLICABLE
	var chance_label := "Hit"
	var note := "Damage %d-%d" % [dmg_min, dmg_max]
	match ability.roll:
		Ability.Roll.ATTACK:
			var chance := Rules.hit_chance(attacker, ability)
			hit = Rules.chance_with_mode(chance, mode)
			crit = Rules.chance_with_mode(mini(chance, Tuning.CRIT_ROLL), mode)
		Ability.Roll.SAVE:
			var save_bonus := defender.mod(ability.save_stat) + defender.prof
			var dc := Rules.spell_dc(attacker, ability)
			hit = _percent(Rules.Mode.NORMAL, func(d20: int) -> bool: return d20 + save_bonus < dc)
			chance_label = "Fail"
			note += "  (half on a passed save)"
	return {
		"attacker": attacker,
		"defender": defender,
		"weapon": ability.display_name,
		"mode_name": Rules.mode_name(mode) if mode != Rules.Mode.NORMAL else "",
		"chance_label": chance_label,
		"hit": hit,
		"crit": crit,
		"dmg": dmg_avg,
		"note": note,
	}
## Chance (0-100) that `succeeds(d20)` holds for the kept die under the given roll mode.
static func _percent(mode: int, succeeds: Callable) -> int:
	var good := 0
	var total := 0
	for face in range(1, 21):
		var weight := 1
		if mode == Rules.Mode.ADV:
			weight = 2 * face - 1
		elif mode == Rules.Mode.DIS:
			weight = 41 - 2 * face
		total += weight
		if succeeds.call(face):
			good += weight
	return roundi(100.0 * good / total)
## "2d6" -> Vector2i(2, 6). "" -> (0, 0).
static func _parse_dice(dice: String) -> Vector2i:
	if dice == "":
		return Vector2i.ZERO
	var parts := dice.to_lower().split("d")
	return Vector2i(parts[0].to_int(), parts[1].to_int())
```

=== ui/bag_grid.gd ===
```gdscript
extends Control
## The bag as a Diablo 2 style grid: every item is a box covering its footprint of cells.
##
##   drag an item        move it in the grid, or drop it on a paper-doll slot to equip it
##   drag a worn item    drop it here to put it back (the paper-doll slot starts that drag)
##   right-click item    quick equip (right_clicked; the window decides)
##   hover               tooltip card
##
## While a drag is over the grid the footprint is tinted green (fits) or red (does not).
## Draws straight from the Inventory and redraws on its `changed`. Owns no rules: a drop is reported
## through item_dropped and the window decides what it means.
## A drop to apply. payload = {"item", "placement"} from this grid or {"item", "slot"} from the paper doll.
signal item_dropped(payload: Dictionary, pos: Vector2i)
signal right_clicked(placement: Inventory.Placement)
## A drag started from an item in this grid, and the moment it ended (dropped anywhere or cancelled).
signal drag_started(placement: Inventory.Placement)
signal drag_ended
const AbilityText = preload("res://ui/ability_text.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const CELL := 44
const FONT := 16
var _bag: Inventory = null
var _tip_item: Item = null
var _dragging: Inventory.Placement = null
var _hover_pos := Inventory.NO_SPACE
var _hover_size := Vector2i.ONE
var _hover_ok := false
func _ready() -> void:
	custom_minimum_size = Vector2(Inventory.COLS * CELL, Inventory.ROWS * CELL)
	mouse_filter = Control.MOUSE_FILTER_STOP
func bind(bag: Inventory) -> void:
	if _bag != null and _bag.changed.is_connected(queue_redraw):
		_bag.changed.disconnect(queue_redraw)
	_bag = bag
	if _bag != null:
		_bag.changed.connect(queue_redraw)
	queue_redraw()
# --- drawing --------------------------------------------------------------------
func _draw() -> void:
	var grid := Rect2(Vector2.ZERO, Vector2(Inventory.COLS * CELL, Inventory.ROWS * CELL))
	draw_rect(grid, Palette.BG)
	# Lines are 2 px filled rects, not 1 px draw_line: the UI is scaled from 1920x1080, and a 1 px line lands on
	# uneven pixels at fractional scale, so the cells looked unequal.
	for x in range(Inventory.COLS + 1):
		draw_rect(Rect2(x * CELL - 1, 0, 2, grid.size.y), Palette.INK_LIGHT)
	for y in range(Inventory.ROWS + 1):
		draw_rect(Rect2(0, y * CELL - 1, grid.size.x, 2), Palette.INK_LIGHT)
	if _bag == null:
		return
	for p in _bag.placements():
		_draw_item(p)
	if _hover_pos != Inventory.NO_SPACE:
		var tint := Palette.HP_GREEN if _hover_ok else Palette.HP_RED
		tint.a = 0.45
		var box := Rect2(Vector2(_hover_pos * CELL), Vector2(_hover_size * CELL)).intersection(grid)
		draw_rect(box, tint)
func _draw_item(p: Inventory.Placement) -> void:
	var box := Rect2(Vector2(p.pos * CELL), Vector2(p.size() * CELL)).grow(-1.0)
	var lifted := p == _dragging
	draw_rect(box, Palette.INK_LIGHT if lifted else Palette.INK)
	draw_rect(box.grow(-2.0), Palette.BG if lifted else Palette.PANEL)
	if p.item.icon != null:
		draw_texture_rect(p.item.icon, box.grow(-4.0), false, Color(1, 1, 1, 0.4 if lifted else 1.0))
		return
	# No icon art yet: the item's first two letters.
	var font := get_theme_default_font()
	var text := p.item.display_name.substr(0, 2).to_upper()
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT)
	var at := box.get_center() + Vector2(-text_size.x * 0.5, font.get_ascent(FONT) - text_size.y * 0.5)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT, Palette.INK_LIGHT if lifted else Palette.INK)
# --- input ----------------------------------------------------------------------
func _cell_at(at: Vector2) -> Vector2i:
	return Vector2i(int(floorf(at.x / CELL)), int(floorf(at.y / CELL)))
func _gui_input(event: InputEvent) -> void:
	if _bag == null:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		var p := _bag.placement_at(_cell_at(event.position))
		if p != null:
			right_clicked.emit(p)
			accept_event()
func _get_drag_data(at_position: Vector2) -> Variant:
	if _bag == null:
		return null
	var p := _bag.placement_at(_cell_at(at_position))
	if p == null:
		return null
	_dragging = p
	drag_started.emit(p)
	set_drag_preview(_make_preview(p.item))
	queue_redraw()
	return {"item": p.item, "placement": p}
## The dragged item's footprint under the mouse, centred on it.
func _make_preview(item: Item) -> Control:
	var size := Vector2(item.bag_size() * CELL)
	var holder := Control.new()
	var box := Panel.new()
	box.size = size
	box.position = -size * 0.5
	box.modulate.a = 0.8
	var label := Label.new()
	label.text = item.display_name
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(label)
	holder.add_child(box)
	return holder
func _drop_pos(at: Vector2, size: Vector2i) -> Vector2i:
	return _cell_at(at) - size / 2
func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if _bag == null or not (data is Dictionary) or not (data.get("item") is Item):
		return false
	var item: Item = data["item"]
	_hover_size = item.bag_size()
	_hover_pos = _drop_pos(at_position, _hover_size)
	_hover_ok = _bag.can_place(item, _hover_pos, data.get("placement"))
	queue_redraw()
	return _hover_ok
func _drop_data(at_position: Vector2, data: Variant) -> void:
	var item: Item = data["item"]
	item_dropped.emit(data, _drop_pos(at_position, item.bag_size()))
func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END or what == NOTIFICATION_MOUSE_EXIT:
		_hover_pos = Inventory.NO_SPACE
		queue_redraw()
	if what == NOTIFICATION_DRAG_END and _dragging != null:
		_dragging = null
		drag_ended.emit()
# --- tooltip --------------------------------------------------------------------
func _get_tooltip(at_position: Vector2) -> String:
	_tip_item = null
	if _bag == null:
		return ""
	var p := _bag.placement_at(_cell_at(at_position))
	if p == null:
		return ""
	_tip_item = p.item
	return p.item.display_name
func _make_custom_tooltip(_for_text: String) -> Object:
	if _tip_item == null:
		return null
	return TooltipCard.build(tip_for(_tip_item))
static func tip_for(item: Item) -> Dictionary:
	var sections: Array[Dictionary] = []
	if item.defense_summary() != "":
		sections.append({"heading": "PROPERTIES", "marker": Palette.INK_LIGHT, "lines": [item.defense_summary()]})
	if item.requirement_summary() != "":
		sections.append({"heading": "REQUIRES", "marker": Palette.INK_LIGHT, "lines": [item.requirement_summary()]})
	if item.ability != null:
		sections.append({"heading": "GRANTS", "marker": Palette.ACCENT,
			"lines": ["%s (%s AP)" % [item.ability.display_name, AbilityText.ap_str(item.ability.ap_cost)]]})
	return {
		"title": item.display_name,
		"subtitle": item.kind_label().to_upper(),
		"body": item.description,
		"sections": sections,
	}
```

=== ui/battle_banner.gd ===
```gdscript
class_name BattleBanner
extends Control
## Full-screen, mouse-transparent overlay: the slim map-info strip at top-center and the
## VICTORY / DEFEAT banner at screen center.
@onready var _map_info: Label = %MapInfo
@onready var _result_panel: PanelContainer = %ResultPanel
@onready var _result: Label = %Result
func set_map_info(biome: String, map_size: String, map_name: String, enemy_count: int, population: String) -> void:
	# Two short lines, like a Pokemon header box, instead of one long strip that wraps mid-phrase.
	_map_info.text = "Biome: %s | Size: %s\nMap: %s | %d enemies (%s)" % [biome, map_size, map_name, enemy_count, population]
func show_result(player_won: bool) -> void:
	_result.text = "VICTORY" if player_won else "DEFEAT"
	_result_panel.visible = true
```

=== ui/battle_banner.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/battle_banner.gd" id="2_script"]
[node name="BattleBanner" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="MapInfoStrip" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 5
anchor_left = 0.5
anchor_right = 0.5
offset_left = -280.0
offset_top = 8.0
offset_right = 280.0
grow_horizontal = 2
mouse_filter = 2
[node name="MapInfo" type="Label" parent="MapInfoStrip"]
unique_name_in_owner = true
layout_mode = 2
horizontal_alignment = 1
autowrap_mode = 3
[node name="ResultPanel" type="PanelContainer" parent="."]
unique_name_in_owner = true
visible = false
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
[node name="Result" type="Label" parent="ResultPanel"]
unique_name_in_owner = true
layout_mode = 2
theme_type_variation = &"BannerLabel"
text = "VICTORY"
horizontal_alignment = 1
```

=== ui/charge_row.gd ===
```gdscript
extends HBoxContainer
## One pending cast: caster, spell, ticks left. Call set_entry() after the node is in the tree.
const SideTint = preload("res://ui/side_tint.gd")
const Unit = preload("res://scripts/battle/unit.gd")
@onready var _caster: Label = %Caster
@onready var _spell: Label = %Spell
@onready var _ticks: Label = %Ticks
func set_entry(caster: Unit, spell: String, ticks_left: int) -> void:
	_caster.text = caster.unit_name
	_caster.add_theme_color_override("font_color", SideTint.color_for(caster.side))
	_spell.text = spell
	_ticks.text = "%d tick%s" % [ticks_left, "" if ticks_left == 1 else "s"]
```

=== ui/charge_row.tscn ===
```
[gd_scene format=3]
[ext_resource type="Script" path="res://ui/charge_row.gd" id="1_row"]
[node name="ChargeRow" type="HBoxContainer"]
mouse_filter = 2
script = ExtResource("1_row")
[node name="Caster" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
text = "Caster"
[node name="Spell" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
text = "Spell"
[node name="Ticks" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "0 ticks"
```

=== ui/charge_tracker.gd ===
```gdscript
class_name ChargeTracker
extends PanelContainer
## Right-side list of charging spells. Hidden when nothing is charging.
const Unit = preload("res://scripts/battle/unit.gd")
const ChargeRow = preload("res://ui/charge_row.gd")
const ROW_SCENE: PackedScene = preload("res://ui/charge_row.tscn")
@onready var _entries: VBoxContainer = %Entries
## rows: {"caster": Unit, "spell": String, "ticks": int}, oldest cast first.
func update_casts(rows: Array[Dictionary]) -> void:
	for child in _entries.get_children():
		_entries.remove_child(child)
		child.queue_free()
	visible = not rows.is_empty()
	for row: Dictionary in rows:
		var entry := ROW_SCENE.instantiate() as ChargeRow
		_entries.add_child(entry)
		entry.set_entry(row["caster"], String(row["spell"]), int(row["ticks"]))
```

=== ui/charge_tracker.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/charge_tracker.gd" id="2_script"]
[node name="ChargeTracker" type="PanelContainer"]
visible = false
custom_minimum_size = Vector2(380, 0)
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Rows" type="VBoxContainer" parent="."]
layout_mode = 2
mouse_filter = 2
[node name="Title" type="Label" parent="Rows"]
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Charging spells"
[node name="Entries" type="VBoxContainer" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
```

=== ui/combat_log.gd ===
```gdscript
class_name CombatLog
extends PanelContainer
## Scrolling log above the current-unit panel (bottom left), styled as a Game Boy Color dialog box:
## the newest line types out one character at a time and a blinking ▼ waits at the bottom right
## once it is finished. Newest line at the bottom; the view is sized for ~8 lines and older lines
## stay reachable by scrolling.
## Lines kept in memory.
@export var history_lines: int = 100
## Typewriter speed for the newest line. 0 shows every line instantly.
@export var chars_per_second: float = 60.0
## Seconds per blink step of the ▼ arrow.
@export var arrow_blink_seconds: float = 0.5
@onready var _log: RichTextLabel = %Log
var _lines: Array[String] = []
var _type_from: int = 0
var _progress: float = 0.0
var _typing: bool = false
var _arrow: Label = null
var _blink: Timer = null
func _ready() -> void:
	set_process(false)
	_arrow = Label.new()
	_arrow.text = "\u25bc"
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# PanelContainer lays every child over its content area; these flags park the arrow at the bottom right.
	_arrow.size_flags_horizontal = Control.SIZE_SHRINK_END
	_arrow.size_flags_vertical = Control.SIZE_SHRINK_END
	_arrow.visible = false
	add_child(_arrow)
	_blink = Timer.new()
	_blink.wait_time = arrow_blink_seconds
	_blink.autostart = true
	_blink.timeout.connect(_on_blink)
	add_child(_blink)
func add_line(text: String) -> void:
	_lines.append(text)
	while _lines.size() > history_lines:
		_lines.pop_front()
	_log.clear()
	var last := _lines.size() - 1
	for i in _lines.size():
		if i > 0:
			_log.newline()
		if i == last:
			_type_from = _log.get_total_character_count()
		_log.add_text(_lines[i])
	_start_typing()
## Skips the typewriter so the whole newest line is visible.
func finish_typing() -> void:
	_typing = false
	_log.visible_characters = -1
	set_process(false)
	_update_arrow(true)
func _start_typing() -> void:
	if chars_per_second <= 0.0 or not is_inside_tree():
		finish_typing()
		return
	_typing = true
	_progress = 0.0
	_log.visible_characters = _type_from
	_update_arrow(false)
	set_process(true)
func _process(delta: float) -> void:
	_progress += delta * chars_per_second
	var shown := _type_from + int(_progress)
	if shown >= _log.get_total_character_count():
		finish_typing()
	else:
		_log.visible_characters = shown
func _on_blink() -> void:
	if _arrow != null and not _typing and not _lines.is_empty():
		_arrow.visible = not _arrow.visible
func _update_arrow(visible_now: bool) -> void:
	if _arrow != null:
		_arrow.visible = visible_now and not _lines.is_empty()
		if _blink != null:
			_blink.start()
```

=== ui/combat_log.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/combat_log.gd" id="2_script"]
[node name="CombatLog" type="PanelContainer"]
custom_minimum_size = Vector2(380, 0)
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Log" type="RichTextLabel" parent="."]
unique_name_in_owner = true
custom_minimum_size = Vector2(0, 152)
layout_mode = 2
scroll_following = true
```

=== ui/command_menu.gd ===
```gdscript
class_name CommandMenu
extends PanelContainer
## Bottom-center vertical menu: one entry per ability, then End Turn.
## Emits intent only; battle_view decides what it means.
signal ability_pressed(ability: Ability)
signal end_turn_pressed
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/ability_text.gd")
const Unit = preload("res://scripts/battle/unit.gd")
## Prefix on the entry that is currently targeting.
@export var active_marker: String = "> "
@onready var _hint: Label = %Hint
@onready var _entries: VBoxContainer = %Entries
@onready var _end_turn: Button = %EndTurn
var _unit: Unit = null
var _buttons: Array[Button] = []
func _ready() -> void:
	_end_turn.pressed.connect(func() -> void: end_turn_pressed.emit())
## can_act: it is the player's turn, the unit is not mid-cast and not walking.
## targeting: the ability currently being aimed, or null.
func update_commands(unit: Unit, can_act: bool, targeting: Ability, can_end_turn: bool) -> void:
	if unit != _unit or (unit != null and _buttons.size() != unit.abilities.size()):
		_rebuild(unit)
	_unit = unit
	_hint.visible = can_act and targeting == null
	_end_turn.disabled = not can_end_turn
	if unit == null:
		return
	for i in _buttons.size():
		var a: Ability = unit.abilities[i]
		_buttons[i].text = _entry_text(unit, a, a == targeting)
		_buttons[i].disabled = not can_act or not unit.can_use(a)
func _rebuild(unit: Unit) -> void:
	for b in _buttons:
		_entries.remove_child(b)
		b.queue_free()
	_buttons.clear()
	if unit == null:
		return
	for a: Ability in unit.abilities:
		var b := Button.new()
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: ability_pressed.emit(a))
		_entries.add_child(b)
		_buttons.append(b)
func _entry_text(unit: Unit, a: Ability, is_targeting: bool) -> String:
	var lines: Array[String] = [
		"%s%s   [%s]" % [active_marker if is_targeting else "", a.display_name, AbilityText.cost_name(a)],
		"%s | %s" % [AbilityText.resource_text(unit, a), AbilityText.shape_text(a)],
	]
	var charge := AbilityText.charge_text(a)
	if charge != "":
		lines.append(charge)
	return "\n".join(lines)
```

=== ui/command_menu.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/command_menu.gd" id="2_script"]
[node name="CommandMenu" type="PanelContainer"]
custom_minimum_size = Vector2(380, 0)
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Rows" type="VBoxContainer" parent="."]
layout_mode = 2
mouse_filter = 2
[node name="Title" type="Label" parent="Rows"]
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Commands"
[node name="Hint" type="Label" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "Click a tile to move, or pick an ability."
autowrap_mode = 3
[node name="Entries" type="VBoxContainer" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
[node name="Separator" type="HSeparator" parent="Rows"]
layout_mode = 2
mouse_filter = 2
[node name="EndTurn" type="Button" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
focus_mode = 0
text = "End Turn"
```

=== ui/discipline_tooltip.gd ===
```gdscript
extends RefCounted
## Builds the hover tooltip for a discipline row on the Skills tab as plain data. TooltipCard.build() (ui/hud/tooltip_card.gd)
## draws it. Pass no unit to get the discipline's rules alone, with no live rank or progress.
##
## Card: name, "Branch  STAT", the unit's rank, then what the discipline is, its archetypes, how far the unit has
## got through its skills, and what the next rank unlocks.
const Ability = preload("res://scripts/battle/ability.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Unit = preload("res://scripts/battle/unit.gd")
## How many skill names to list for "next rank unlocks" before saying "and N more".
const MAX_LISTED := 4
static func tip(id: StringName, unit: Unit = null) -> Dictionary:
	if not Discipline.exists(id):
		return {}
	var live := unit != null
	var stat := Discipline.stat_of(id)
	var stat_name := Discipline.stat_letters(stat)
	var branch := String(Discipline.BRANCH_NAMES.get(Discipline.branch_of(id), ""))
	var out := {"title": Discipline.display_name(id), "subtitle": "%s  %s" % [branch, stat_name]}
	if live:
		out["stats"] = "Rank %d" % unit.discipline_rank(id)
	var about: Array = []
	var blurb := String(Discipline.DEFS[id].get("blurb", ""))
	if blurb != "":
		about.append(blurb)
	var stat_line := "Runs on %s: its skills scale with that stat." % stat_name
	if live:
		stat_line = "Runs on %s (mod %+d): its skills scale with that stat." % [stat_name, unit.mod(stat)]
	about.append(stat_line)
	var blocks: Array = [about]
	var archetypes := Discipline.archetype_ids(id)
	if archetypes.size() > 1:
		var lines: Array = []
		for a in archetypes:
			var blurb_a := String(Discipline.DEFS[id]["archetypes"][a].get("blurb", ""))
			lines.append("%s: %s" % [Discipline.archetype_name(id, a), blurb_a])
		blocks.append(lines)
	var skills := _skills_of(id)
	if not skills.is_empty():
		var progress: Array = []
		if live:
			var known := 0
			for s in skills:
				if unit.knows(s):
					known += 1
			progress.append("Skills: %d learned of %d." % [known, skills.size()])
			var next_rank := unit.discipline_rank(id) + 1
			var next_names: Array[String] = []
			for s in skills:
				if int(s.all_requirements()[id]) == next_rank and not s.is_hybrid():
					next_names.append(s.display_name)
			if not next_names.is_empty():
				progress.append("Rank %d unlocks: %s." % [next_rank, _list(next_names)])
		else:
			progress.append("%d skills need this skill attribute." % skills.size())
		blocks.append(progress)
	out["blocks"] = blocks
	out["rules"] = ["A skill needs the listed rank in every skill attribute it names. Any unit can learn any skill it has the ranks for."]
	return out
## Every catalog skill that lists `id` among its requirements (hybrids included).
static func _skills_of(id: StringName) -> Array:
	var out: Array = []
	for s in SkillCatalog.all():
		if s.all_requirements().has(id):
			out.append(s)
	return out
static func _list(names: Array[String]) -> String:
	if names.size() <= MAX_LISTED:
		return ", ".join(names)
	return "%s and %d more" % [", ".join(names.slice(0, MAX_LISTED)), names.size() - MAX_LISTED]
```

=== ui/equipment_demo.gd ===
```gdscript
extends Control
## Playable sandbox for the paper doll. Run scenes/equipment_demo.tscn (F6).
## Click a bag item to equip it, or drag it onto a slot. Right-click a slot to unequip.
## Left-click a ring slot to choose which ring the next one replaces when both are full.
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const PaperDollScript = preload("res://ui/paper_doll.gd")
const ITEM_PATHS: Array[String] = [
	"res://data/items/iron_helm.tres",
	"res://data/items/iron_cuirass.tres",
	"res://data/items/iron_greaves.tres",
	"res://data/items/leather_brace.tres",
	"res://data/items/longsword.tres",
	"res://data/items/shortsword.tres",
	"res://data/items/greataxe.tres",
	"res://data/items/quarterstaff.tres",
	"res://data/items/shortbow.tres",
	"res://data/items/tower_shield.tres",
	"res://data/items/spellbook.tres",
	"res://data/items/copper_ring.tres",
	"res://data/items/silver_ring.tres",
	"res://data/items/jade_ring.tres",
	"res://data/items/sun_amulet.tres",
	"res://data/items/health_potion.tres",
	"res://data/items/mana_potion.tres",
]
@onready var _doll: PaperDollScript = %PaperDoll
@onready var _bag_list: VBoxContainer = %Bag
@onready var _log: Label = %Log
var _equipment := Equipment.new()
var _bag: Array[Item] = []
func _ready() -> void:
	for path in ITEM_PATHS:
		_bag.append(load(path))
	_doll.bind(_equipment)
	_doll.equip_attempted.connect(_on_equip_attempted)
	_doll.unequipped.connect(_on_unequipped)
	_rebuild_bag()
	_log.text = "Ready."
func _rebuild_bag() -> void:
	for child in _bag_list.get_children():
		child.queue_free()
	for item in _bag:
		var button := Button.new()
		button.text = "%s  (%s)" % [item.display_name, item.kind_label()]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.tooltip_text = item.description
		button.pressed.connect(_doll.equip.bind(item))
		button.set_drag_forwarding(_drag_item.bind(item, button), Callable(), Callable())
		_bag_list.add_child(button)
func _drag_item(_at_position: Vector2, item: Item, source: Control) -> Variant:
	var preview := Label.new()
	preview.text = item.display_name
	source.set_drag_preview(preview)
	return {"item": item}
func _on_equip_attempted(item: Item, result) -> void:
	if not result.ok:
		_log.text = "Can't equip %s: %s" % [item.display_name, result.reason]
		return
	_bag.erase(item)
	var names: Array[String] = []
	for d: Item in result.displaced:
		_bag.append(d)
		names.append(d.display_name)
	var text := "Equipped %s -> %s." % [item.display_name, Equipment.slot_label(result.slot)]
	if not names.is_empty():
		text += " Returned to bag: %s." % ", ".join(names)
	_log.text = text
	_rebuild_bag()
func _on_unequipped(item: Item, slot: int) -> void:
	_bag.append(item)
	_log.text = "Unequipped %s from %s." % [item.display_name, Equipment.slot_label(slot)]
	_rebuild_bag()
```

=== ui/equipment_slot.gd ===
```gdscript
extends PanelContainer
## One paper-doll cell: icon, name (or the slot's own name when empty), lock overlay.
## Emits intent only; paper_doll.gd decides what a click or a drop means.
signal clicked(slot: int, button: int)
signal item_dropped(slot: int, item: Item)
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
var slot: int = Equipment.Slot.NONE
## (item, slot) -> bool. Set by the paper doll; without it nothing can be dropped here.
var can_accept: Callable = Callable()
## () -> bool. Set by the paper doll: false in a read-only preview, so the worn item cannot be dragged out.
var can_drag: Callable = Callable()
## One cell wide: shows two letters instead of a name (the tooltip has the full text).
var compact := false
@onready var _icon: TextureRect = %Icon
@onready var _label: Label = %Label
@onready var _lock: Label = %Lock
var _item: Item = null
var _locked: bool = false
var _selected: bool = false
## While a bag item is dragged over this cell: 0 = none, 1 = it can be equipped here (green), -1 = it cannot (red).
var _drop_hint: int = 0
func _ready() -> void:
	_refresh()
func set_slot(p_slot: int) -> void:
	slot = p_slot
	if is_node_ready():
		_refresh()
func show_contents(item: Item, locked: bool) -> void:
	_item = item
	_locked = locked
	if is_node_ready():
		_refresh()
## Highlights the cell (used for the ring slot that the next ring will replace).
func set_selected(value: bool) -> void:
	_selected = value
	if is_node_ready():
		_refresh()
func _refresh() -> void:
	_icon.texture = _item.icon if _item != null else null
	_label.text = _label_text()
	_label.modulate.a = 1.0 if _item != null else 0.5
	queue_redraw()
	_lock.visible = _locked
	modulate.a = 0.55 if _locked else 1.0
	tooltip_text = _tooltip()
	if _selected:
		add_theme_stylebox_override("panel", _selected_style())
	else:
		remove_theme_stylebox_override("panel")
## A worn item shows its first two letters (nothing when it has an icon), like in the bag grid; the tooltip has the
## name. An empty slot shows its own name, or two letters in a one-cell slot ("Ring 1" -> "R1").
func _label_text() -> String:
	# A locked slot shows only the lock overlay, not its own name.
	if _locked:
		return ""
	if _item != null:
		return "" if _item.icon != null else _item.display_name.substr(0, 2).to_upper()
	var full := Equipment.slot_label(slot)
	if not compact:
		return full
	var words := full.split(" ", false)
	return (words[0].substr(0, 1) + (words[1] if words.size() > 1 else words[0].substr(1, 1))).to_upper()
## Gap between the slot edge and a worn item's box.
const EQUIPPED_INSET := 4.0
## The worn item as a box that fills its slot, inset by EQUIPPED_INSET on every side. One rule for every slot,
## whatever the item's bag footprint: the box is as tall and wide as the slot allows (Head and Torso set the look).
func _draw() -> void:
	if _item != null:
		var rect := Rect2(Vector2(EQUIPPED_INSET, EQUIPPED_INSET), size - Vector2(EQUIPPED_INSET, EQUIPPED_INSET) * 2.0)
		draw_rect(rect, Palette.INK)
		draw_rect(rect.grow(-2.0), Palette.PANEL)
	if _drop_hint != 0:
		var tint := Palette.HP_GREEN if _drop_hint > 0 else Palette.HP_RED
		tint.a = 0.45
		draw_rect(Rect2(Vector2.ZERO, size), tint)
func _set_drop_hint(value: int) -> void:
	if _drop_hint == value:
		return
	_drop_hint = value
	queue_redraw()
func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END or what == NOTIFICATION_MOUSE_EXIT:
		_set_drop_hint(0)
func _tooltip() -> String:
	if _item == null:
		return "%s (empty)" % Equipment.slot_label(slot)
	var text := "%s\n%s" % [_item.display_name, _item.kind_label()]
	if _item.defense_summary() != "":
		text += "\n" + _item.defense_summary()
	if _item.requirement_summary() != "":
		text += "\nRequires " + _item.requirement_summary()
	if _item.description != "":
		text += "\n" + _item.description
	return text
func _selected_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Palette.PANEL
	sb.border_color = Palette.INK
	sb.set_border_width_all(4)
	sb.set_content_margin_all(6)
	return sb
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		clicked.emit(slot, event.button_index)
		accept_event()
# Drag source: the worn item, to put it back in the bag. Data is {"item": Item, "slot": int}.
func _get_drag_data(_at_position: Vector2) -> Variant:
	if _item == null or _locked or not can_drag.is_valid() or not can_drag.call():
		return null
	var preview := Label.new()
	preview.text = _item.display_name
	set_drag_preview(preview)
	return {"item": _item, "slot": slot}
# Drop target. Drag data is {"item": Item} from the bag; an item still worn (it has a "slot") is not equipped again.
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not (data is Dictionary) or not data.has("item") or not (data["item"] is Item) or data.has("slot"):
		return false
	var ok: bool = can_accept.is_valid() and can_accept.call(data["item"], slot)
	_set_drop_hint(1 if ok else -1)
	return ok
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	_set_drop_hint(0)
	item_dropped.emit(slot, data["item"])
```

=== ui/equipment_slot.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/equipment_slot.gd" id="2_script"]
[node name="EquipmentSlot" type="PanelContainer"]
custom_minimum_size = Vector2(160, 88)
mouse_filter = 0
theme = ExtResource("1_theme")
theme_type_variation = &"InnerPanel"
script = ExtResource("2_script")
[node name="Icon" type="TextureRect" parent="."]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
expand_mode = 1
stretch_mode = 5
[node name="Label" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
size_flags_vertical = 3
text = "Slot"
horizontal_alignment = 1
vertical_alignment = 1
autowrap_mode = 3
[node name="Lock" type="Label" parent="."]
unique_name_in_owner = true
visible = false
layout_mode = 2
mouse_filter = 2
text = "LOCKED"
horizontal_alignment = 1
vertical_alignment = 1
```

=== ui/equipment_window.gd ===
```gdscript
extends Control
## Modal equipment window for one unit. One Stats / Skills tab row switches BOTH panels:
## Stats tab:  left = vitals, attributes, status effects.   right = paper doll.
## Skills tab: left = the unit's skill attributes (hover one for its card).   right = memory slots + every learned skill.
## The party bag (editable units only) stays on the far right of both tabs.
## Player units are editable; enemy units are a read-only preview.
## Owns no battle rules. It edits the unit's Equipment and the shared bag grid (inventory.gd) it is handed,
## then tells battle_view what changed. Diablo 2 rules: wearing an item takes it out of the bag, taking it off
## puts it back, and an equip or unequip that would not leave room in the bag is refused.
signal closed
signal equipment_changed(unit: Unit)
## A party tab (or Tab / a number key) asked to look at another unit. battle_view decides whether it is editable
## and calls open() again.
signal unit_requested(unit: Unit)
const Equipment = preload("res://scripts/inventory/equipment.gd")
const AbilityText = preload("res://ui/ability_text.gd")
const StatusText = preload("res://ui/status_text.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const HudDivider = preload("res://ui/hud/hud_divider.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const BagGrid = preload("res://ui/bag_grid.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Item = preload("res://scripts/inventory/item.gd")
const PaperDollScript = preload("res://ui/paper_doll.gd")
const SideTint = preload("res://ui/side_tint.gd")
const StatHeader = preload("res://ui/stat_header.gd")
const StatTooltip = preload("res://ui/stat_tooltip.gd")
const VitalsBar = preload("res://ui/vitals_bar.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const DisciplineTooltip = preload("res://ui/discipline_tooltip.gd")
const TurnChip = preload("res://ui/turn_chip.gd")
const TURN_CHIP_SCENE: PackedScene = preload("res://ui/turn_chip.tscn")
@onready var _dim: ColorRect = %Dim
@onready var _unit_name: Label = %UnitName
@onready var _side_tag: Label = %SideTag
@onready var _close: Button = %Close
@onready var _doll: PaperDollScript = %PaperDoll
@onready var _bag_panel: Control = %BagPanel
@onready var _bag_grid: BagGrid = %BagGrid
@onready var _vitals: VitalsBar = %Vitals
@onready var _ability_grid: GridContainer = %AbilityGrid
@onready var _stat_grid: GridContainer = %StatGrid
## The node named Abilities in the scene now holds the unit's status effects (the abilities moved to the Skills tab).
@onready var _effects: VBoxContainer = %Abilities
@onready var _status: Label = %Status
@onready var _tabs: HBoxContainer = %UnitTabs
const ABILITY_HEADERS: Array[String] = ["STR", "DEX", "CON", "INT", "WIS"]
## Both tab pages get this much height so the window does not jump when you switch tabs.
const PAGE_MIN_HEIGHT := 300.0
const STAT_HEADERS: Array[String] = ["AC", "PROF", "SPD", "MOVE", "JUMP", "CT"]
## Plain-text fallback for the stat headers. The real hover card is StatTooltip (ui/stat_tooltip.gd), set in _refresh_tips().
const STAT_TIPS := {
	"STR": "Strength", "DEX": "Dexterity", "CON": "Constitution", "INT": "Intelligence", "WIS": "Wisdom",
	"AC": "Armor Class: how hard this unit is to hit.", "PROF": "Proficiency bonus.", "SPD": "Speed: how fast the turn meter fills.",
	"MOVE": "Movement: tiles per turn.", "JUMP": "Jump: tiles of height it can climb.", "CT": "Charge Time: this unit's place in the turn order.",
}
var _unit: Unit = null
## The party's shared bag. Shared by reference with battle_view: this window adds and removes items.
var _bag: Inventory = null
## The bag placement being dragged or quick-equipped right now. Its cells count as free when checking room.
var _held: Inventory.Placement = null
## The party tabs: one turn-order chip per player unit, in party order. Built by set_party(). They sit in a strip
## OUTSIDE the window panel, above it (see _move_tabs_outside()).
var _party: Array[Unit] = []
var _tab_chips: Array[TurnChip] = []
## The window-level Stats / Skills tabs. Built by _build_stats_tabs().
## Left panel pages: _stats_page / _discipline_page. Right side: _doll (+ bag) / _skills_panel.
var _left_title: Label
var _stats_page: VBoxContainer
var _discipline_page: VBoxContainer
var _skills_panel: PanelContainer
var _skills_box: VBoxContainer
var _page_tabs: Array[Button] = []
var _page := 0
## Skill attribute picked on the Skills tab's left panel: the Learned list shows only that type. &"" = all.
var _attr_filter: StringName = &""
var _editable := false
func _ready() -> void:
	visible = false
	_dim.color = SideTint.DIM
	_build_grid(_ability_grid, ABILITY_HEADERS)
	_build_grid(_stat_grid, STAT_HEADERS)
	# A rule under each panel title, and one above the help line.
	_rule_after(_build_stats_tabs())
	_rule_after(get_node("Center/Window/Rows/Body/BagPanel/BagRows/BagTitle"))
	_rule_after(_doll.get_node("Rows/Title"))
	_rule_before(_status)
	_close.pressed.connect(close)
	_doll.equip_gate = _equip_gate
	_doll.unequip_gate = _unequip_gate
	_doll.equip_attempted.connect(_on_equip_attempted)
	_doll.unequip_blocked.connect(func(reason: String) -> void: _status.text = reason)
	_bag_grid.item_dropped.connect(_on_grid_drop)
	_bag_grid.right_clicked.connect(_on_grid_right_click)
	_bag_grid.drag_started.connect(func(p: Inventory.Placement) -> void: _held = p)
	_bag_grid.drag_ended.connect(func() -> void: _held = null)
	_doll.unequipped.connect(_on_unequipped)
	_move_tabs_outside()
## Lifts the party strip out of the window panel and stacks it above the panel, like the action bar and movement bar
## that sit outside their frames. The two are centered together as one block.
func _move_tabs_outside() -> void:
	var center: Control = get_node("Center")
	var window: Control = get_node("Center/Window")
	var stack := VBoxContainer.new()
	stack.name = "Stack"
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 6)
	center.add_child(stack)
	_tabs.reparent(stack, false)
	window.reparent(stack, false)
## editable false = preview only. note: shown instead of the usual hint when set.
func open(unit: Unit, bag: Inventory, editable: bool, note: String = "") -> void:
	_unit = unit
	_bag = bag
	_editable = editable
	_unit_name.text = unit.unit_name
	_side_tag.text = SideTint.side_name(unit.side).to_upper()
	_side_tag.add_theme_color_override("font_color", SideTint.color_for(unit.side))
	_doll.bind(unit.equipment)
	_doll.set_read_only(not editable)
	_bag_panel.visible = editable
	if note != "":
		_status.text = note
	elif editable:
		_status.text = "Drag to move or equip. Right-click to equip or unequip."
	else:
		_status.text = "Preview only."
	_bag_grid.bind(bag)
	_refresh_info()
	_sync_tabs()
	visible = true
func close() -> void:
	if not visible:
		return
	visible = false
	_doll.bind(null)
	_unit = null
	closed.emit()
# --- party tabs ------------------------------------------------------------------
## Gives the window its party: one tab per unit, each a shortcut to that unit's gear and stats. Call once after the
## units exist. Tab / Shift+Tab step through the party, and keys 1-9 jump straight to a unit.
func set_party(units: Array[Unit]) -> void:
	for child in _tabs.get_children():
		_tabs.remove_child(child)
		child.queue_free()
	_party = units.duplicate()
	_tab_chips.clear()
	for i in _party.size():
		var unit := _party[i]
		# The same chip the turn order bar uses (marker, portrait, name). Its marker is the unit's number key.
		var chip := TURN_CHIP_SCENE.instantiate() as TurnChip
		chip.mouse_filter = Control.MOUSE_FILTER_STOP
		chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		chip.tooltip_text = "Show %s (key %d, or Tab to cycle)" % [unit.unit_name, i + 1]
		chip.gui_input.connect(_on_chip_input.bind(unit))
		_tabs.add_child(chip)
		chip.set_entry(unit, str(i + 1))
		_tab_chips.append(chip)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tabs.add_child(spacer)
	var hint := Label.new()
	hint.text = "Tab: next unit"
	hint.size_flags_vertical = Control.SIZE_SHRINK_END
	hint.add_theme_color_override("font_color", Palette.INK_LIGHT)
	_tabs.add_child(hint)
	if visible:
		_sync_tabs()
## Shows the strip only while one of your own units is open (they are party shortcuts, so an enemy preview has none).
## The open unit's chip is full strength and wears the turn bar's arrow; the others are dimmed, the fallen more so.
func _sync_tabs() -> void:
	_tabs.visible = _party.size() > 1 and _unit != null and _unit.side == Unit.Side.PLAYER
	for i in _tab_chips.size():
		var unit := _party[i]
		var open := unit == _unit
		_tab_chips[i].set_entry(unit, ("\u25bc%d" if open else "%d") % (i + 1))
		_tab_chips[i].modulate = Color(1, 1, 1, 1.0 if open else (0.55 if unit.is_alive() else 0.25))
func _on_chip_input(event: InputEvent, unit: Unit) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if unit.is_alive():
		_on_tab_pressed(unit)
func _on_tab_pressed(unit: Unit) -> void:
	# Re-clicking the open unit would untoggle its tab, and a request the battle refused would leave the wrong
	# tab lit, so the tabs are always put back in step afterwards.
	if unit != _unit:
		unit_requested.emit(unit)
	_sync_tabs()
## Steps to the next (+1) or previous (-1) living party member.
func _cycle_unit(step: int) -> void:
	var count := _party.size()
	if count == 0:
		return
	var i := _party.find(_unit)
	if i == -1:
		i = -1 if step > 0 else count
	for _n in count:
		i = posmod(i + step, count)
		if _party[i] != _unit and _party[i].is_alive():
			_request_unit(_party[i])
			return
func _request_unit(unit: Unit) -> void:
	unit_requested.emit(unit)
	_sync_tabs()
## Tab / Shift+Tab and 1-9, only while the window is open. Handled here, ahead of the GUI, so Tab never walks
## keyboard focus around the window.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	# Tab is always swallowed so it never walks keyboard focus, but it only switches units while the tabs are showing.
	if key.keycode == KEY_TAB:
		if _tabs.visible:
			_cycle_unit(-1 if key.shift_pressed else 1)
		get_viewport().set_input_as_handled()
		return
	if not _tabs.visible or key.ctrl_pressed or key.alt_pressed or key.meta_pressed:
		return
	var n: int = key.keycode - KEY_1
	if n >= 0 and n < mini(_party.size(), 9):
		if _party[n] != _unit and _party[n].is_alive():
			_request_unit(_party[n])
		get_viewport().set_input_as_handled()
## Same numbers the hover panel shows, so the window is the one place to read a unit.
func _refresh_info() -> void:
	_vitals.set_unit(_unit)
	var mods: Array[String] = []
	for m in _unit.mods:
		mods.append("%+d" % m)
	_fill_row(_ability_grid, mods)
	_fill_row(_stat_grid, [str(_unit.ac), "+%d" % _unit.prof, str(_unit.spd), str(_unit.move_range), str(_unit.jump), str(_unit.ct)])
	_refresh_tips(_ability_grid, ABILITY_HEADERS)
	_refresh_tips(_stat_grid, STAT_HEADERS)
	_refresh_effects()
	_refresh_disciplines()
	_refresh_skills()
## A grid is one header row then one value row (5 ability columns, 6 stat columns).
func _build_grid(grid: GridContainer, headers: Array[String]) -> void:
	for h in headers:
		var head := _cell(h, StatHeader.new())
		head.mouse_filter = Control.MOUSE_FILTER_STOP
		head.tooltip_text = STAT_TIPS.get(h, h)
		grid.add_child(head)
	for _h in headers:
		grid.add_child(_cell("0"))
func _cell(text: String, label: Label = null) -> Label:
	if label == null:
		label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label
## Gives every header in the grid's first row the hover card for the unit being shown, with its live numbers.
func _refresh_tips(grid: GridContainer, headers: Array[String]) -> void:
	for i in headers.size():
		(grid.get_child(i) as StatHeader).tip = StatTooltip.tip(headers[i], _unit)
func _fill_row(grid: GridContainer, values: Array[String]) -> void:
	for i in values.size():
		(grid.get_child(grid.columns + i) as Label).text = values[i]
# --- Stats / Skills tabs ------------------------------------------------------------
## One tab row for the whole window (between the party tabs and the two panels). Each tab changes both panels:
## Stats = stat page + paper doll, Skills = skill-attribute page + memory / learned skills. Returns the left panel's
## title so the caller can put a rule under it.
func _build_stats_tabs() -> Control:
	var window_rows: VBoxContainer = get_node("Center/Window/Rows")
	var body: HBoxContainer = window_rows.get_node("Body")
	var rows: VBoxContainer = body.get_node("StatsPanel/StatsRows")
	_left_title = rows.get_node("StatsTitle")
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 6)
	for i in 2:
		var tab := Button.new()
		tab.text = "Stats" if i == 0 else "Skills"
		tab.toggle_mode = true
		tab.focus_mode = Control.FOCUS_NONE
		tab.pressed.connect(_show_page.bind(i))
		tab_row.add_child(tab)
		_page_tabs.append(tab)
	window_rows.add_child(tab_row)
	window_rows.move_child(tab_row, body.get_index())
	# Left, Stats page: the widgets that were always there.
	_stats_page = _new_page()
	rows.add_child(_stats_page)
	for node: Control in [_vitals, _ability_grid, _stat_grid, _effects]:
		node.reparent(_stats_page)
	# Left, Skills page: the disciplines list, rebuilt by _refresh_disciplines().
	_discipline_page = _new_page()
	rows.add_child(_discipline_page)
	# Right, Skills panel: sits next to the paper doll and takes its place on the Skills tab. It scrolls vertically
	# when the skills don't fit, never horizontally, so rows wrap instead of widening the window.
	_skills_panel = PanelContainer.new()
	var panel_rows := VBoxContainer.new()
	panel_rows.add_theme_constant_override("separation", 14)
	_skills_panel.add_child(panel_rows)
	var title := Label.new()
	title.text = "Skills"
	title.theme_type_variation = &"TitleLabel"
	panel_rows.add_child(title)
	panel_rows.add_child(_rule())
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_rows.add_child(scroll)
	_skills_box = VBoxContainer.new()
	_skills_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skills_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_skills_box)
	body.add_child(_skills_panel)
	body.move_child(_skills_panel, _doll.get_index() + 1)
	_show_page(0)
	return _left_title
func _new_page() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	page.custom_minimum_size = Vector2(0, PAGE_MIN_HEIGHT)
	return page
## Switches the left panel and the doll / skills panel. The bag is not touched: it stays on both tabs.
## The Skills panel is held to the paper doll's size so the window does not jump.
func _show_page(index: int) -> void:
	_page = index
	var skills := index == 1
	_left_title.text = "Skill Attributes" if skills else "Stats"
	_stats_page.visible = not skills
	_discipline_page.visible = skills
	_skills_panel.custom_minimum_size = _doll.get_combined_minimum_size()
	_doll.visible = not skills
	_skills_panel.visible = skills
	for i in _page_tabs.size():
		_page_tabs[i].set_pressed_no_signal(i == index)
## Title, rule, icon container: the layout both tabs use for every section.
func _section(parent: Control, title: String) -> void:
	var label := Label.new()
	label.text = title
	parent.add_child(label)
	parent.add_child(_rule())
func _clear(box: Control) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
func _none(parent: Control, text: String) -> void:
	var none := Label.new()
	none.text = text
	none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	none.custom_minimum_size = Vector2(1, 0)
	none.add_theme_color_override("font_color", Palette.INK_LIGHT)
	parent.add_child(none)
## Stats tab, bottom section: the unit's status effects and Armor Shred / Fracture stacks as icons. Hover for details.
func _refresh_effects() -> void:
	_clear(_effects)
	_section(_effects, "Status")
	var rows := StatusText.entries(_unit)
	if rows.is_empty():
		_none(_effects, "None.")
		return
	var row := _icon_row()
	for d: Dictionary in rows:
		row.add_child(_slot(d, d.get("accent", Palette.INK)))
	_effects.add_child(row)
## Highest rank first, then A to Z.
func _discipline_before(x: StringName, y: StringName) -> bool:
	var rx := _unit.discipline_rank(x)
	var ry := _unit.discipline_rank(y)
	if rx != ry:
		return rx > ry
	return Discipline.display_name(x) < Discipline.display_name(y)
## Skills tab, left panel: one row per trained discipline. Hover a row for the discipline's card.
func _refresh_disciplines() -> void:
	_clear(_discipline_page)
	var ids: Array[StringName] = []
	for id: StringName in _unit.discipline_ranks.keys():
		if _unit.discipline_rank(id) > 0:
			ids.append(id)
	if ids.is_empty():
		_none(_discipline_page, "No skill attribute training.")
		return
	ids.sort_custom(_discipline_before)
	if not ids.has(_attr_filter):
		_attr_filter = &""
	for id in ids:
		var tip := DisciplineTooltip.tip(id, _unit)
		var stat := Discipline.stat_of(id)
		var row := HBoxContainer.new()
		var picked := id == _attr_filter
		var name_label := _discipline_label(("> " if picked else "") + Discipline.display_name(id), tip)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.gui_input.connect(_on_attribute_input.bind(id))
		row.add_child(name_label)
		var info := _discipline_label(
				"%s %+d   Rank %d" % [Discipline.stat_letters(stat), _unit.mod(stat), _unit.discipline_rank(id)], tip)
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		info.size_flags_horizontal = Control.SIZE_SHRINK_END
		info.add_theme_color_override("font_color", Palette.ACCENT if picked else Palette.INK_LIGHT)
		info.gui_input.connect(_on_attribute_input.bind(id))
		row.add_child(info)
		_discipline_page.add_child(row)
## Click a skill attribute to show only its skills in the Learned list. Click it again to show everything.
func _on_attribute_input(event: InputEvent, id: StringName) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	_attr_filter = &"" if _attr_filter == id else id
	_refresh_disciplines()
	_refresh_skills()
## A label that shows the discipline's TooltipCard on hover (same widget the stat headers use).
func _discipline_label(text: String, tip: Dictionary) -> StatHeader:
	var label := StatHeader.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	label.tooltip_text = text   # plain fallback; Godot only asks for the card when this is not empty
	label.tip = tip
	return label
## Skills tab, right panel: the memory slots (what the hotbar can use), then every learned skill. A learned skill that is in memory
## is drawn inverted. For your own units, clicking a skill memorizes it or takes it out of memory.
func _refresh_skills() -> void:
	_clear(_skills_box)
	var memorized := _unit.memorized_skills()
	memorized.sort_custom(_skill_before)
	_section(_skills_box, "Memory  %d/%d" % [memorized.size(), _unit.skill_slots])
	var slots := _icon_row()
	for a in memorized:
		# A skill is as wide as the memory squares it fills (a 2-slot skill is a 2-square rectangle).
		slots.add_child(_skill_slot(a, false))
	for _i in _unit.skill_slots_free():
		slots.add_child(_slot({}, Palette.INK))
	_skills_box.add_child(slots)
	var learned: Array[Ability] = []
	for a in _unit.learned_skills():
		if _attr_filter == &"" or _requires_attribute(a, _attr_filter):
			learned.append(a)
	learned.sort_custom(_skill_before)
	if _attr_filter == &"":
		_section(_skills_box, "Learned")
	else:
		_section(_skills_box, "Learned: %s" % Discipline.display_name(_attr_filter))
	if learned.is_empty():
		_none(_skills_box, "Nothing learned yet." if _attr_filter == &"" else "No learned skills of this type.")
	else:
		var row := _icon_row()
		for a in learned:
			row.add_child(_skill_slot(a, _unit.is_memorized(a)))
		_skills_box.add_child(row)
## Skills sorted by weight: memory cost first (light to heavy), then by type (branch, then skill attribute), then A to Z.
## Plain spells / abilities with no skill attribute come last within their weight.
func _skill_before(x: Ability, y: Ability) -> bool:
	if x.memory_cost != y.memory_cost:
		return x.memory_cost < y.memory_cost
	var dx: StringName = x.get("discipline") if x.get("discipline") != null else &""
	var dy: StringName = y.get("discipline") if y.get("discipline") != null else &""
	var has_x := Discipline.exists(dx)
	var has_y := Discipline.exists(dy)
	if has_x != has_y:
		return has_x
	if has_x:
		var bx := Discipline.branch_of(dx)
		var by := Discipline.branch_of(dy)
		if bx != by:
			return bx < by
		if dx != dy:
			return Discipline.display_name(dx) < Discipline.display_name(dy)
	return x.display_name < y.display_name
## True when `a` is a skill that lists `id` among its skill attribute requirements (hybrids count under each).
func _requires_attribute(a: Ability, id: StringName) -> bool:
	if a.has_method("all_requirements"):
		return a.all_requirements().has(id)
	return false
func _skill_slot(a: Ability, marked: bool) -> HotbarSlot:
	var tip := AbilityText.tooltip(_unit, a, true)
	var footer: Array = tip.get("footer", [])
	footer.append("Memory: %d slot%s%s" % [a.memory_cost, "" if a.memory_cost == 1 else "s",
			"" if _unit.is_memorized(a) else "  (not memorized, can't be used)"])
	if _editable:
		footer.append("Click: %s" % ("take out of memory" if _unit.is_memorized(a) else "memorize"))
	tip["footer"] = footer
	# Multi-slot skills are drawn as a wide rectangle, in the Learned list too, so you can see before
	# memorizing how much room they will take.
	var slot := _slot({
		"id": 0, "short": _initials(a.display_name), "usable": true, "cooldown": _unit.cooldown_left(a), "tip": tip,
	}, Palette.ACCENT if AbilityText.is_spell(a) else Palette.INK, a.memory_cost)
	if marked:
		slot.set_aiming(true)
	if _editable:
		slot.picked.connect(_on_skill_clicked.bind(a))
	return slot
func _on_skill_clicked(_key: int, a: Ability) -> void:
	if _unit == null:
		return
	if _unit.is_memorized(a):
		_unit.unmemorize(a)
		_status.text = "%s taken out of memory." % a.display_name
	elif _unit.memorize(a):
		_status.text = "%s memorized." % a.display_name
	else:
		_status.text = "%s needs %d free memory slot%s (%d free). Take another skill out of memory first." % [
				a.display_name, a.memory_cost, "" if a.memory_cost == 1 else "s", _unit.skill_slots_free()]
		return
	_after_change()
func _initials(text: String) -> String:
	var out := ""
	for word in text.split(" ", false):
		out += word.substr(0, 1).to_upper()
	return out.substr(0, 2)
func _icon_row() -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	return row
## One 48 px icon slot, the same widget the hotbar uses. {} = an empty square. `span` squares wide: the width of that
## many squares plus the gaps between them (the icon rows use an 8 px gap).
func _slot(data: Dictionary, accent: Color, span: int = 1) -> HotbarSlot:
	var slot := HotbarSlot.new()
	slot.setup(HotbarSlot.Kind.ACTION, Vector2(48 * span + 8 * (span - 1), 48))
	slot.accent = accent
	slot.set_data(data)
	return slot
# --- dividers -------------------------------------------------------------------
func _rule() -> Control:
	var d := HudDivider.new()
	d.vertical = false
	return d
func _rule_after(node: Control) -> void:
	var parent := node.get_parent()
	parent.add_child(_rule())
	parent.move_child(parent.get_child(parent.get_child_count() - 1), node.get_index() + 1)
func _rule_before(node: Control) -> void:
	var parent := node.get_parent()
	parent.add_child(_rule())
	parent.move_child(parent.get_child(parent.get_child_count() - 1), node.get_index())
# --- bag <-> equipment ------------------------------------------------------------
## The placement that `item` is coming out of: the one being dragged, else any copy.
func _source_for(item: Item) -> Inventory.Placement:
	if _held != null and _held.item == item:
		return _held
	return _bag.placement_of(item)
## Called by the paper doll before every equip. "" = go ahead. The equip rules run on a copy to see what would
## come off, and all of it has to fit in the bag once the item being equipped has left it.
func _equip_gate(item: Item, target_slot: int, selected_ring: int) -> String:
	var preview := _unit.equipment.preview(item, target_slot, selected_ring)
	if not preview.ok:
		return ""   # the real equip reports the same reason
	if not _bag.can_fit_all(preview.displaced, _source_for(item)):
		return "No room in the bag for what would come off."
	return ""
func _unequip_gate(item: Item) -> String:
	if _bag.find_space(item) == Inventory.NO_SPACE:
		return "No room in the bag for %s." % item.display_name
	return ""
## Right-click an item in the bag: equip it where it fits.
func _on_grid_right_click(placement: Inventory.Placement) -> void:
	_held = placement
	_doll.equip(placement.item)
	_held = null
## Something was dropped on the bag grid: a bag item moving, or a worn item coming off.
func _on_grid_drop(payload: Dictionary, pos: Vector2i) -> void:
	var item: Item = payload["item"]
	if payload.has("placement"):
		_bag.move(payload["placement"], pos)
	elif payload.has("slot"):
		var slot: int = payload["slot"]
		if _unit.equipment.get_item(slot) != item:
			return
		_unit.equipment.unequip(slot)
		_bag.place(item, pos)
		_status.text = "%s removed from %s." % [item.display_name, Equipment.slot_label(slot)]
		_after_change()
func _on_equip_attempted(item: Item, result) -> void:
	if not result.ok:
		_status.text = "Can't equip %s: %s" % [item.display_name, result.reason]
		return
	# The item leaves the bag, then whatever it pushed off a slot takes its place (the gate checked it fits).
	var source := _source_for(item)
	if source != null:
		_bag.remove(source)
	var names: Array[String] = []
	for d: Item in result.displaced:
		names.append(d.display_name)
		if _bag.add(d) == null:
			push_warning("Bag full: %s was lost" % d.display_name)
	var text := "%s -> %s." % [item.display_name, Equipment.slot_label(result.slot)]
	if not names.is_empty():
		text += " Replaced: %s." % ", ".join(names)
	_status.text = text
	_after_change()
func _on_unequipped(item: Item, slot: int) -> void:
	if _bag.add(item) == null:
		push_warning("Bag full: %s was lost" % item.display_name)
	_status.text = "%s removed from %s." % [item.display_name, Equipment.slot_label(slot)]
	_after_change()
func _after_change() -> void:
	_refresh_info()
	equipment_changed.emit(_unit)
```

=== ui/equipment_window.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/equipment_window.gd" id="2_script"]
[ext_resource type="PackedScene" path="res://ui/paper_doll.tscn" id="3_doll"]
[ext_resource type="Script" path="res://ui/vitals_bar.gd" id="9_vitals"]
[ext_resource type="Script" path="res://ui/bag_grid.gd" id="10_grid"]
[node name="EquipmentWindow" type="Control"]
visible = false
z_index = 10
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Dim" type="ColorRect" parent="."]
unique_name_in_owner = true
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
[node name="Window" type="PanelContainer" parent="Center"]
layout_mode = 2
[node name="Rows" type="VBoxContainer" parent="Center/Window"]
layout_mode = 2
theme_override_constants/separation = 16
[node name="Header" type="HBoxContainer" parent="Center/Window/Rows"]
layout_mode = 2
[node name="UnitName" type="Label" parent="Center/Window/Rows/Header"]
unique_name_in_owner = true
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Unit"
[node name="SideTag" type="Label" parent="Center/Window/Rows/Header"]
unique_name_in_owner = true
layout_mode = 2
text = "PLAYER"
[node name="Spacer" type="Control" parent="Center/Window/Rows/Header"]
layout_mode = 2
size_flags_horizontal = 3
[node name="Close" type="Button" parent="Center/Window/Rows/Header"]
unique_name_in_owner = true
layout_mode = 2
text = "Close (I)"
[node name="UnitTabs" type="HBoxContainer" parent="Center/Window/Rows"]
unique_name_in_owner = true
layout_mode = 2
theme_override_constants/separation = 6
[node name="Body" type="HBoxContainer" parent="Center/Window/Rows"]
layout_mode = 2
theme_override_constants/separation = 20
[node name="StatsPanel" type="PanelContainer" parent="Center/Window/Rows/Body"]
custom_minimum_size = Vector2(380, 0)
layout_mode = 2
[node name="StatsRows" type="VBoxContainer" parent="Center/Window/Rows/Body/StatsPanel"]
layout_mode = 2
theme_override_constants/separation = 14
[node name="StatsTitle" type="Label" parent="Center/Window/Rows/Body/StatsPanel/StatsRows"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Stats"
[node name="Vitals" type="Control" parent="Center/Window/Rows/Body/StatsPanel/StatsRows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
script = ExtResource("9_vitals")
[node name="AbilityGrid" type="GridContainer" parent="Center/Window/Rows/Body/StatsPanel/StatsRows"]
unique_name_in_owner = true
layout_mode = 2
theme_override_constants/v_separation = 6
columns = 5
[node name="StatGrid" type="GridContainer" parent="Center/Window/Rows/Body/StatsPanel/StatsRows"]
unique_name_in_owner = true
layout_mode = 2
theme_override_constants/v_separation = 6
columns = 6
[node name="Abilities" type="VBoxContainer" parent="Center/Window/Rows/Body/StatsPanel/StatsRows"]
unique_name_in_owner = true
custom_minimum_size = Vector2(320, 0)
layout_mode = 2
[node name="PaperDoll" parent="Center/Window/Rows/Body" instance=ExtResource("3_doll")]
unique_name_in_owner = true
layout_mode = 2
[node name="BagPanel" type="PanelContainer" parent="Center/Window/Rows/Body"]
unique_name_in_owner = true
custom_minimum_size = Vector2(352, 0)
layout_mode = 2
[node name="BagRows" type="VBoxContainer" parent="Center/Window/Rows/Body/BagPanel"]
layout_mode = 2
theme_override_constants/separation = 14
[node name="BagTitle" type="Label" parent="Center/Window/Rows/Body/BagPanel/BagRows"]
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Bag"
[node name="BagGrid" type="Control" parent="Center/Window/Rows/Body/BagPanel/BagRows"]
unique_name_in_owner = true
layout_mode = 2
script = ExtResource("10_grid")
[node name="Status" type="Label" parent="Center/Window/Rows"]
unique_name_in_owner = true
custom_minimum_size = Vector2(900, 0)
layout_mode = 2
autowrap_mode = 3
```

=== ui/forecast_card.gd ===
```gdscript
extends VBoxContainer
## One Fire Emblem-style forecast: attacker | stat labels | defender.
## Call show_forecast() after the node is in the tree.
const SideTint = preload("res://ui/side_tint.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const COLUMNS := 3
const LEFT := 0
const MIDDLE := 1
const RIGHT := 2
const ROW_NAME := 0
const ROW_HP := 1
const ROW_DMG := 2
const ROW_HIT := 3
const ROW_CRIT := 4
const ROW_WEAPON := 5
const NONE_TEXT := "--"
@onready var _grid: GridContainer = %Grid
@onready var _note: Label = %Note
func show_forecast(f: Dictionary) -> void:
	var attacker: Unit = f["attacker"]
	var defender: Unit = f["defender"]
	_name(ROW_NAME, LEFT, attacker)
	_name(ROW_NAME, RIGHT, defender)
	_cell(ROW_HP, LEFT).text = str(attacker.hp)
	_cell(ROW_HP, MIDDLE).text = "HP"
	_cell(ROW_HP, RIGHT).text = str(defender.hp)
	_cell(ROW_DMG, LEFT).text = str(int(f["dmg"]))
	_cell(ROW_DMG, MIDDLE).text = "Dmg"
	_cell(ROW_HIT, LEFT).text = _percent(int(f["hit"]))
	_cell(ROW_HIT, MIDDLE).text = String(f["chance_label"])
	_cell(ROW_CRIT, LEFT).text = _percent(int(f["crit"]))
	_cell(ROW_CRIT, MIDDLE).text = "Crit"
	_cell(ROW_WEAPON, LEFT).text = String(f["weapon"])
	_cell(ROW_WEAPON, MIDDLE).text = String(f["mode_name"])
	# Nothing counterattacks in this game, so the defender's side stays empty, as in Fire Emblem
	# when a unit cannot retaliate.
	for row in [ROW_DMG, ROW_HIT, ROW_CRIT, ROW_WEAPON]:
		_cell(row, RIGHT).text = NONE_TEXT
	_note.text = String(f["note"])
func _cell(row: int, col: int) -> Label:
	return _grid.get_child(row * COLUMNS + col) as Label
func _name(row: int, col: int, unit: Unit) -> void:
	var label := _cell(row, col)
	label.text = unit.unit_name
	label.add_theme_color_override("font_color", SideTint.color_for(unit.side))
func _percent(value: int) -> String:
	return NONE_TEXT if value < 0 else "%d%%" % value
```

=== ui/forecast_card.tscn ===
```
[gd_scene format=3]
[ext_resource type="Script" path="res://ui/forecast_card.gd" id="1_card"]
[node name="ForecastCard" type="VBoxContainer"]
mouse_filter = 2
script = ExtResource("1_card")
[node name="Grid" type="GridContainer" parent="."]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
columns = 3
[node name="C00" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C01" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(70, 0)
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C02" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C10" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C11" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(70, 0)
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C12" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C20" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C21" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(70, 0)
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C22" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C30" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C31" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(70, 0)
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C32" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C40" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C41" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(70, 0)
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C42" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C50" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C51" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(70, 0)
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="C52" type="Label" parent="Grid"]
layout_mode = 2
size_flags_horizontal = 3
custom_minimum_size = Vector2(110, 0)
text_overrun_behavior = 3
mouse_filter = 2
text = "-"
horizontal_alignment = 1
[node name="Note" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
horizontal_alignment = 1
autowrap_mode = 3
```

=== ui/hud/ap_bar.gd ===
```gdscript
extends Control
## The action point bar, top left of the hotbar. One block per whole AP, each split in two halves so
## a half point (the 1.5 AP base cost and the tier costs) is visible. Filled halves = AP the unit has.
## Flat GBC look: ink-outlined pips, white when empty, green when filled. All pips are the same size.
## Display only. Hover shows a tooltip.
const Palette = preload("res://ui/theme/gbc_palette.gd")
## About 30% taller than the movement bar.
const HEIGHT := 26.0
## Pixels between two whole AP blocks (the first few gaps may get 1 px extra so the row fills the bar).
const BLOCK_GAP := 4
## Border thickness of a pip. The two halves of one AP share their middle border.
const BORDER := 2
var value := 0.0
var max_value := 0.0
## AP the hovered / aimed ability would spend, or 0 for no preview. Drawn dark gray on the halves it would empty.
var preview := 0.0
## False greys the whole bar out (hotbar locked). No preview is drawn while disabled.
var enabled := true
func _ready() -> void:
	custom_minimum_size.y = HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_tooltip()
func set_values(p_value: float, p_max: float) -> void:
	if is_equal_approx(p_value, value) and is_equal_approx(p_max, max_value):
		return
	value = p_value
	max_value = p_max
	_refresh_tooltip()
	queue_redraw()
func set_enabled(on: bool) -> void:
	if on == enabled:
		return
	enabled = on
	queue_redraw()
## cost <= 0 clears the preview.
func set_preview(cost: float) -> void:
	var c := clampf(cost, 0.0, value)
	if is_equal_approx(c, preview):
		return
	preview = c
	queue_redraw()
func _refresh_tooltip() -> void:
	tooltip_text = "Action points: %s of %s.\nWeapon attacks and spells spend AP." % [_fmt(value), _fmt(max_value)]
func _fmt(v: float) -> String:
	return str(int(v)) if is_equal_approx(v, floorf(v)) else "%.1f" % v
func _draw() -> void:
	var blocks := int(ceilf(max_value))
	if blocks <= 0:
		return
	var width := int(size.x)
	var height := int(size.y)
	# Whole-pixel sizes so every pip is identical: a block is two halves sharing one border.
	var block_w := (width - BLOCK_GAP * (blocks - 1)) / blocks
	var half_w := (block_w + BORDER) / 2
	block_w = half_w * 2 - BORDER
	var spare := width - block_w * blocks - BLOCK_GAP * (blocks - 1)
	var extra_each := spare / maxi(blocks - 1, 1)
	var extra_rest := spare - extra_each * maxi(blocks - 1, 1)
	var x := 0
	for b in blocks:
		for h in 2:
			var rect := Rect2(float(x + h * (half_w - BORDER)), 0.0, float(half_w), float(height))
			var threshold := float(b) + float(h) * 0.5 + 0.5 - 0.001
			var lit := value >= threshold
			var kept := not enabled or value - preview >= threshold
			var face: Color = Palette.PANEL
			if lit:
				face = Palette.HP_GREEN if kept else Palette.SPENT_PREVIEW
				if not enabled:
					face = Palette.DISABLED_FILL
			draw_rect(rect, Palette.INK if enabled else Palette.INK_LIGHT)
			draw_rect(rect.grow(-float(BORDER)), face)
		x += block_w + BLOCK_GAP + extra_each + (1 if b < extra_rest else 0)
```

=== ui/hud/battle_log.gd ===
```gdscript
extends PanelContainer
## Pokemon-style dialog box for the bottom-center slot: 2-3 visible lines, typewriter text, and a
## blinking ▼ while a finished line waits to be advanced.
##
## Lines are queued with push_line(). Each line types out, waits (a press advances at once; with
## wait_for_input off it also advances by itself after auto_advance_seconds), then the next line
## starts. The newest lines stay on the page; the page clears when the queue runs dry and
## `finished` fires exactly once per burst of lines. is_busy() is true from the first push until then.
signal finished
const ARROW := "\u25bc"
## Visible lines are set by the box height in the scene (3 lines of the 16 px font plus the frame).
@export var chars_per_second := 60.0
## true = every line waits for a press (strict Pokemon). false = lines advance on their own.
@export var wait_for_input := false
@export var auto_advance_seconds := 0.7
## true = the LAST line of a burst waits for a press even when the lines before it advance by themselves, so the
## box never closes on its own (a player's attack: the HUD only comes back when the player says so).
@export var hold_last := false
@export var arrow_blink_seconds := 0.35
@onready var _text: RichTextLabel = %Text
@onready var _arrow: Label = %Arrow
var _queue: Array[String] = []
var _page: Array[String] = []
var _type_from := 0
var _progress := 0.0
var _typing := false
var _waiting := false
var _wait_left := 0.0
var _blink := 0.0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.text = ARROW
	_arrow.visible = false
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.scroll_following = true
	_text.get_v_scroll_bar().modulate.a = 0.0
	_text.get_v_scroll_bar().mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
func push_line(text: String) -> void:
	_queue.append(text)
	if not _typing and not _waiting:
		_start_next()
func is_busy() -> bool:
	return _typing or _waiting or not _queue.is_empty()
## A press while the box is showing text. Finishes typing, or advances a waiting line.
## Returns true when the press was used.
func advance_input() -> bool:
	if _typing:
		_finish_typing()
		return true
	if _waiting:
		_advance()
		return true
	return false
## True while the box sits on a finished line waiting for a press (not just blinking its arrow).
func is_holding() -> bool:
	return _waiting and not _auto_advances()
func arrow_visible() -> bool:
	return _arrow.visible
func visible_text() -> String:
	return _text.get_parsed_text()
func _start_next() -> void:
	_page.append(_queue.pop_front())
	while _page.size() > 3:
		_page.pop_front()
	_text.clear()
	for i in _page.size():
		if i > 0:
			_text.newline()
		if i == _page.size() - 1:
			_type_from = _text.get_total_character_count()
		_text.add_text(_page[i])
	_arrow.visible = false
	_progress = 0.0
	if chars_per_second <= 0.0:
		_finish_typing()
		return
	_typing = true
	_text.visible_characters = _type_from
	set_process(true)
func _finish_typing() -> void:
	_typing = false
	_text.visible_characters = -1
	_waiting = true
	_wait_left = auto_advance_seconds
	_blink = 0.0
	_arrow.visible = true
	set_process(true)
	if _auto_advances() and auto_advance_seconds <= 0.0:
		_advance()
## Does the line that is waiting move on by itself? Not when lines need a press, nor for the held last line.
func _auto_advances() -> bool:
	return not wait_for_input and not (hold_last and _queue.is_empty())
func _advance() -> void:
	_waiting = false
	_arrow.visible = false
	if not _queue.is_empty():
		_start_next()
		return
	_page.clear()
	_text.clear()
	set_process(false)
	finished.emit()
func _process(delta: float) -> void:
	if _typing:
		_progress += delta * chars_per_second
		var shown := _type_from + int(_progress)
		if shown >= _text.get_total_character_count():
			_finish_typing()
		else:
			_text.visible_characters = shown
	elif _waiting:
		_blink += delta
		if _blink >= arrow_blink_seconds:
			_blink = 0.0
			_arrow.visible = not _arrow.visible
		if _auto_advances():
			_wait_left -= delta
			if _wait_left <= 0.0:
				_advance()
```

=== ui/hud/battle_log.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/hud/battle_log.gd" id="2_script"]
[node name="BattleLog" type="PanelContainer"]
custom_minimum_size = Vector2(702, 136)
mouse_filter = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Text" type="RichTextLabel" parent="."]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
[node name="Arrow" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 8
size_flags_vertical = 8
mouse_filter = 2
text = "▼"
```

=== ui/hud/battle_ui.gd ===
```gdscript
extends Node
## The battle HUD's single UI state machine. It owns the bottom-center box (action menu OR battle
## log), the attack preview box above it, and three copies of the same unit panel (current unit,
## hovered unit, attack target), and is the only thing that decides which of them is live.
##
## It never calls combat code. Intent leaves through the "out" signals; facts arrive through the
## "in" signals and set_context(). battle_view.gd connects both sides to Battle (see the wiring notes
## in docs/battle_ui_redesign.md). Panels read UnitView dictionaries, never Units directly.
# --- out: what the player asked for -------------------------------------------
## Index into Unit.abilities (Ability has no id field of its own).
signal action_chosen(action_id: int)
## The target confirmed on the target panel. null = a cast aimed at an empty tile.
signal target_confirmed(unit: Unit)
signal end_turn_requested
signal inventory_requested
## The + / - buttons on the hotbar. true = zoom in.
signal zoom_requested(zoom_in: bool)
## Esc / right-click / B while picking a target: the game undoes one aim step, or cancels targeting
## and then calls aim_cancelled().
signal aim_back_requested
## The ability that is already being aimed was clicked again: go up one tier (the game checks the spell has one and the
## unit can pay for it).
signal aim_tier_up_requested
## The TILE / UNIT buttons on the forecast box (charged casts only). true = follow the unit. The game decides
## whether it is allowed and pushes the result back through set_lock_mode().
signal lock_mode_changed(lock_on_unit: bool)
## CANCEL on the target panel: back to target selection, no AP spent, nothing sent to combat.
signal confirm_cancelled
## For tests and tools.
signal state_changed(old_state: int, new_state: int)
# --- in: what the game tells the UI -------------------------------------------
signal log_line_pushed(text: String)
## The confirmed attack has fully played out (rules resolved and the on-map presentation done).
signal attack_resolved
signal unit_stats_changed(unit: Unit)
signal inventory_closed
signal battle_finished
enum State { IDLE, ROOT_MENU, INVENTORY, TARGET_SELECT, CONFIRM, EXECUTING, LOG_PLAYING }
enum Confirm { NONE, ATTACK, END_TURN }
## Every legal transition. _go() refuses anything else.
const TRANSITIONS: Dictionary = {
	State.IDLE: [State.ROOT_MENU, State.LOG_PLAYING],
	State.ROOT_MENU: [State.TARGET_SELECT, State.INVENTORY, State.CONFIRM, State.LOG_PLAYING, State.IDLE],
	State.INVENTORY: [State.ROOT_MENU, State.LOG_PLAYING, State.IDLE],
	State.TARGET_SELECT: [State.CONFIRM, State.ROOT_MENU, State.LOG_PLAYING, State.IDLE],
	State.CONFIRM: [State.ROOT_MENU, State.TARGET_SELECT, State.EXECUTING, State.LOG_PLAYING, State.IDLE],
	State.EXECUTING: [State.LOG_PLAYING, State.ROOT_MENU, State.TARGET_SELECT, State.IDLE],
	State.LOG_PLAYING: [State.IDLE, State.ROOT_MENU, State.TARGET_SELECT, State.CONFIRM],
}
## New log lines take over the box from these states (and return to them afterwards).
const LOG_PREEMPTS: Array[State] = [State.IDLE, State.ROOT_MENU, State.TARGET_SELECT, State.CONFIRM]
const Palette = preload("res://ui/theme/gbc_palette.gd")
const SideTint = preload("res://ui/side_tint.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const HotbarScript = preload("res://ui/hud/hotbar.gd")
const BattleLogScript = preload("res://ui/hud/battle_log.gd")
const ForecastBoxScript = preload("res://ui/hud/forecast_box.gd")
const HoverPreviewScript = preload("res://ui/hud/hover_preview.gd")
const TargetPanelScript = preload("res://ui/hud/target_panel.gd")
const UnitPanelScript = preload("res://ui/hud/unit_panel_3d.gd")
var state: State = State.IDLE
var confirm_kind: Confirm = Confirm.NONE
@onready var _bar: HotbarScript = %Hotbar
@onready var _log: BattleLogScript = %BattleLog
@onready var _hover: HoverPreviewScript = %HoverPreview
@onready var _forecast_box: ForecastBoxScript = %ForecastBox
@onready var _target_panel: TargetPanelScript = %TargetPanel
@onready var _active_panel: UnitPanelScript = %ActiveUnitPanel
var _active: Unit = null
var _can_act := false
var _can_end := false
var _hover_unit: Unit = null
var _pending_target: Unit = null
var _locked: Unit = null   # the unit the hover preview is locked to during an attack
var _last_forecast: Dictionary = {}
var _resume: State = State.IDLE
var _attack_active := false
var _unlock_after_log := false   # an enemy attack finished while its log is still held: unlock when it is dismissed
var _aim_id := -1   # the ability being aimed (index into Unit.abilities), or -1
var _aim_tier := 1   # the tier it is being aimed at; battle_view tells us through set_aim_tier()
var _camera: Camera3D = null
var _anchor_provider := Callable()
var _half_world := 1.0
func _ready() -> void:
	log_line_pushed.connect(_on_log_line_pushed)
	attack_resolved.connect(_on_attack_resolved)
	unit_stats_changed.connect(_on_unit_stats_changed)
	inventory_closed.connect(_on_inventory_closed)
	battle_finished.connect(_on_battle_finished)
	_log.finished.connect(_on_log_finished)
	_bar.ability_chosen.connect(_on_action_picked)
	_bar.gear_chosen.connect(func(_slot: int) -> void: _on_inventory_pressed())
	_bar.inventory_pressed.connect(_on_inventory_pressed)
	_bar.end_turn_pressed.connect(_on_end_turn_pressed)
	_bar.end_turn_answered.connect(_on_end_turn_answered)
	_bar.back_pressed.connect(func() -> void: back())
	_bar.zoom_requested.connect(zoom_requested.emit)
	_target_panel.confirmed.connect(_on_target_confirm_pressed)
	_target_panel.cancelled.connect(_cancel_confirm)
	_target_panel.forecast_changed.connect(_forecast_box.show_forecast)
	_forecast_box.lock_mode_changed.connect(lock_mode_changed.emit)
	_apply()
## camera: the stage camera. anchor_provider: Callable(subject) -> Vector3, the world point a panel
## follows; subject is a Unit, or a Vector2i tile for a cast with no unit on it.
## half_width_world: half the sprite width in world units.
func setup(camera: Camera3D, anchor_provider: Callable, half_width_world: float, map_center: Callable = Callable()) -> void:
	_camera = camera
	_anchor_provider = anchor_provider
	_half_world = half_width_world
	_active_panel.track(camera, func() -> Vector3: return _anchor_provider.call(_active) if _active != null else Vector3.ZERO, half_width_world)
	_hover.track(camera, func() -> Vector3: return _anchor_provider.call(_hover_subject()) if _hover_subject() != null else Vector3.ZERO, half_width_world)
	# The current unit's panel follows the map centre (so it reacts to camera rotation);
	# the hover and target panels always sit on the opposite side.
	_active_panel.side_mode = UnitPanelScript.SideMode.MAP_CENTER
	_active_panel.map_center = map_center
	for p: UnitPanelScript in [_hover.panel(), _target_panel.panel()]:
		p.side_mode = UnitPanelScript.SideMode.OPPOSITE
		p.opposite_of = _active_panel
func state_name() -> String:
	return State.keys()[state]
# --- Context from the game ------------------------------------------------------
## Called whenever the current unit or its ability to act may have changed. A different unit means
## a new turn: the UI goes back to the root menu on a player turn, and hides the menu otherwise.
func set_context(unit: Unit, can_act: bool, can_end_turn: bool) -> void:
	var turn_changed := unit != _active
	_active = unit
	_can_act = can_act
	_can_end = can_end_turn
	if unit == null:
		_active_panel.hide_panel()
		_go(State.IDLE)
		return
	_active_panel.set_view(UnitView.build(unit))
	_active_panel.show_panel()
	if turn_changed:
		_on_turn_changed()
	else:
		_apply()
## Mouse hover over a reachable tile: the movement bar marks what walking there would spend.
## cost <= 0 clears the preview.
func set_move_preview(cost: int) -> void:
	_bar.set_move_preview(cost)
## Mouse hover over a unit (or null). The hover panel is the current-unit panel for that unit. It
## ignores this while locked to an attack target, stays hidden over the current unit (whose own panel
## is already up) and while the target panel is open.
func set_hover_unit(unit: Unit) -> void:
	var same := unit != null and unit == _hover_unit
	_hover_unit = unit
	if unit == null or unit == _active or _target_panel.is_open():
		_hover.clear()
	else:
		_hover.show_view(UnitView.build(unit), same)
## The unit whose panel the hover panel follows: the locked attack target, else the hovered unit.
func _hover_subject() -> Unit:
	return _locked if _hover.is_locked() else _hover_unit
## The tier of the spell being aimed changed (clicked up, key 1 / 2 / 3, or Esc reset it): the slot badge and the AP preview follow.
func set_aim_tier(tier: int) -> void:
	_aim_tier = tier
	_apply()
## The Tile / Unit lock choice the forecast box buttons show. unit_available = false greys UNIT out
## (the picked tile has nobody on it).
func set_lock_mode(lock_on_unit: bool, unit_available := true) -> void:
	_forecast_box.set_lock(lock_on_unit, unit_available)
## The aim finished backing out (targeting cancelled): back to the plain bar.
func aim_cancelled() -> void:
	if state == State.TARGET_SELECT or (state == State.LOG_PLAYING and _resume == State.TARGET_SELECT):
		_aim_id = -1
		_aim_tier = 1
		_enter(State.ROOT_MENU)
## A target was picked on the map. forecast = UnitView.forecast(...); target = null for an empty tile.
func begin_confirm(target: Unit, cell: Vector2i, forecast: Dictionary) -> void:
	if state != State.TARGET_SELECT:
		return
	_pending_target = target
	_last_forecast = forecast
	var view := UnitView.build(target) if target != null else UnitView.tile(cell, Palette.INK_LIGHT)
	var subject: Variant = target if target != null else cell
	_hover.suppress()   # the target panel is the target's panel now
	_target_panel.open(view, forecast, _camera, func() -> Vector3: return _anchor_provider.call(subject), _half_world)
	confirm_kind = Confirm.ATTACK
	_enter(State.CONFIRM)
## An attack the player did not confirm on the target panel (enemy turn, opportunity attack, a charged
## cast landing) is about to play on `victim`: show its panel, locked, until unlock_victim().
func lock_victim(victim: Unit) -> void:
	if victim == null or _attack_active:
		return
	_locked = victim
	_unlock_after_log = false
	# Same as the player's own attack: the log of this attack waits for Enter / a click on its last line.
	_log.hold_last = true
	_hover.lock(UnitView.build(victim))
## That attack has finished playing: back to plain hover.
func unlock_victim() -> void:
	if _attack_active or not _hover.is_locked():
		return
	if _log.is_busy():
		_unlock_after_log = true   # keep the victim's panel up until the held log is dismissed
		return
	_log.hold_last = false
	_locked = null
	_hover.unlock()
	set_hover_unit(_hover_unit)
func is_log_busy() -> bool:
	return _log.is_busy()
func is_hover_locked() -> bool:
	return _hover.is_locked()
# --- State machine ---------------------------------------------------------------
## The state the UI rests in between actions.
func _rest_state() -> State:
	return State.ROOT_MENU if _active != null and _active.side == Unit.Side.PLAYER else State.IDLE
## The state whose face is on screen: a playing log hides the menu but not what is behind it. The log of the
## player's own attack is the exception: it is part of the attack, so the HUD stays hidden (as when executing)
## until the player dismisses it.
func _face_state() -> State:
	if state != State.LOG_PLAYING:
		return state
	return State.EXECUTING if _attack_active else _resume
## Go to `next`, unless the log is playing: then the log takes the box and `next` is where we
## return when it finishes. EXECUTING and INVENTORY are never interrupted.
func _enter(next: State) -> void:
	if _log.is_busy() and next != State.INVENTORY and next != State.EXECUTING and next != State.LOG_PLAYING:
		_resume = next
		next = State.LOG_PLAYING
	_go(next)
func _go(next: State) -> void:
	if next == state:
		_apply()
		return
	if not (TRANSITIONS[state] as Array).has(next):
		push_error("BattleUI: illegal transition %s -> %s" % [State.keys()[state], State.keys()[next]])
		return
	var old := state
	state = next
	_apply()
	state_changed.emit(old, next)
func _on_turn_changed() -> void:
	_aim_id = -1
	_aim_tier = 1
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_pending_target = null
	if state == State.EXECUTING or (state == State.LOG_PLAYING and _attack_active):
		_resume = _rest_state()   # the attack sequence finishes first, then the new turn's menu
		return
	if state == State.LOG_PLAYING:
		_resume = _rest_state()
		_apply()
		return
	_enter(_rest_state())
func _apply() -> void:
	if not is_node_ready():
		return
	var face := _face_state()
	var log_face := state == State.LOG_PLAYING or (state == State.EXECUTING and _log.is_busy())
	_log.visible = log_face
	# The hotbar stays up under the log (the log sits above it); the log just locks it.
	var bar_states: Array[State] = [State.ROOT_MENU, State.TARGET_SELECT, State.CONFIRM, State.INVENTORY]
	var show_bar := _active != null and bar_states.has(face)
	# The attack preview (target panel + forecast box) is the whole interface while a target is picked: the hotbar
	# has nothing to do there (CONFIRM / CANCEL / Esc all live on the target panel), so it steps aside.
	if face == State.CONFIRM and confirm_kind == Confirm.ATTACK:
		show_bar = false
	_bar.visible = show_bar
	if show_bar:
		var mode := HotbarScript.Mode.LOCKED
		if not log_face:
			match face:
				State.ROOT_MENU:
					mode = HotbarScript.Mode.READY
				State.TARGET_SELECT:
					mode = HotbarScript.Mode.AIMING
				State.CONFIRM:
					mode = HotbarScript.Mode.CONFIRM
		_bar.show_data(UnitView.hotbar(_active, _can_act))
		_bar.set_mode(mode, _can_end)
		var aiming := face == State.TARGET_SELECT or (face == State.CONFIRM and confirm_kind == Confirm.ATTACK)
		_bar.set_aiming(_aim_id if aiming else -1, _aim_tier)
		_bar.show_end_confirm(face == State.CONFIRM and confirm_kind == Confirm.END_TURN)
	if face != State.CONFIRM or confirm_kind != Confirm.ATTACK:
		if _target_panel.is_open() and state != State.LOG_PLAYING and state != State.EXECUTING:
			_target_panel.close()
			set_hover_unit(_hover_unit)
	# An ability is selected and waiting for a target: the forecast box names it (and its tier). Once a target is
	# picked the target panel feeds the box real numbers; in every other state the box is not ours to show.
	var aimed := _aimed_ability()
	if face == State.TARGET_SELECT and aimed != null:
		_forecast_box.show_forecast(UnitView.aim_forecast(aimed, _aim_tier))
	elif not _target_panel.is_open():
		_forecast_box.hide_forecast()
## The ability being aimed (from the hotbar id), or null.
func _aimed_ability() -> Ability:
	if _active == null or _aim_id < 0 or _aim_id >= _active.abilities.size():
		return null
	return _active.abilities[_aim_id]
# --- Bar choices ----------------------------------------------------------------------
## An ability slot was picked. From the plain bar this starts aiming; while already aiming it switches
## to the new ability. Picking the ability that is already being aimed goes up a tier instead (click twice for
## Tier 2, three times for Tier 3).
func _on_action_picked(action_id: int) -> void:
	if state != State.ROOT_MENU and state != State.TARGET_SELECT:
		return
	if state == State.TARGET_SELECT and action_id == _aim_id:
		aim_tier_up_requested.emit()
		return
	_aim_id = action_id
	_aim_tier = 1
	if state == State.ROOT_MENU:
		_enter(State.TARGET_SELECT)
	else:
		_apply()
	action_chosen.emit(action_id)
func _on_end_turn_pressed() -> void:
	if state != State.ROOT_MENU:
		return
	# No confirmation: END TURN ends the turn right away.
	_go(State.IDLE)
	end_turn_requested.emit()
func _on_inventory_pressed() -> void:
	if state != State.ROOT_MENU:
		return
	_enter(State.INVENTORY)
	inventory_requested.emit()
func _on_end_turn_answered(yes: bool) -> void:
	if state != State.CONFIRM or confirm_kind != Confirm.END_TURN:
		return
	confirm_kind = Confirm.NONE
	if yes:
		_go(State.IDLE)
		end_turn_requested.emit()
	else:
		_enter(State.ROOT_MENU)
func _on_target_confirm_pressed() -> void:
	if state != State.CONFIRM or confirm_kind != Confirm.ATTACK:
		return
	var target := _pending_target
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_attack_active = true
	_log.hold_last = true   # the attack's log waits for Enter / a click on its last line before the HUD returns
	_locked = target
	if target != null:
		_hover.lock(UnitView.build(target))
	_go(State.EXECUTING)
	target_confirmed.emit(target)
func _cancel_confirm() -> void:
	if state != State.CONFIRM or confirm_kind != Confirm.ATTACK:
		return
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_pending_target = null
	set_hover_unit(_hover_unit)   # hover panel comes back if the mouse is still over a unit
	_enter(State.TARGET_SELECT)
	confirm_cancelled.emit()
## Back goes up exactly one layer.
func back() -> bool:
	match _face_state():
		State.TARGET_SELECT:
			aim_back_requested.emit()
		State.CONFIRM:
			if confirm_kind == Confirm.END_TURN:
				confirm_kind = Confirm.NONE
				_enter(State.ROOT_MENU)
			else:
				_cancel_confirm()
		_:
			return false
	return true
# --- Facts from the game --------------------------------------------------------------
func _on_log_line_pushed(text: String) -> void:
	_log.push_line(text)
	if LOG_PREEMPTS.has(state):
		_resume = state
		_go(State.LOG_PLAYING)
	else:
		_apply()   # EXECUTING / INVENTORY / LOG_PLAYING: just refresh which face is up
func _on_log_finished() -> void:
	if state == State.LOG_PLAYING:
		if _attack_active:
			_finish_attack()
		else:
			_log.hold_last = false
			if _unlock_after_log:
				_unlock_after_log = false
				_locked = null
				_hover.unlock()
				set_hover_unit(_hover_unit)
			_go(_resume)
	elif state == State.EXECUTING:
		_apply()
		# Rules and presentation may still be running; attack_resolved decides.
func _on_attack_resolved() -> void:
	if not _attack_active or state != State.EXECUTING:
		return
	if _log.is_busy():
		_resume = _rest_state()
		_go(State.LOG_PLAYING)
	else:
		_finish_attack()
## Unlock and go back to the menu once BOTH the attack and its log lines are done. The ability that was just used
## stays selected (back to aiming it) when the unit can still use it; otherwise the plain menu.
func _finish_attack() -> void:
	_attack_active = false
	_log.hold_last = false
	_pending_target = null
	_locked = null
	_hover.unlock()
	set_hover_unit(_hover_unit)
	var again := _aimed_ability()
	if again != null and _rest_state() == State.ROOT_MENU and _can_act and _active.can_use(again):
		_aim_tier = 1
		_go(State.TARGET_SELECT)
		action_chosen.emit(_aim_id)   # battle_view re-enters targeting (and calls aim_cancelled() if the game refuses)
		return
	_aim_id = -1
	_go(_rest_state())
## _apply() only reads HUD state (never `unit`), and _refresh_hud emits this for every unit on the map, so it runs
## only when this unit is one the HUD actually shows. Was: a full hotbar rebuild per unit per refresh.
func _on_unit_stats_changed(unit: Unit) -> void:
	var shown := false
	if unit == _active:
		_active_panel.set_view(UnitView.build(unit))
		shown = true
	if _hover.is_locked() and unit == _locked:
		_hover.update_locked(UnitView.build(unit))
		shown = true
	elif unit == _hover_unit and unit != _active and not _target_panel.is_open() and not _hover.is_locked():
		_hover.show_view(UnitView.build(unit), true)
		shown = true
	if unit == _pending_target and _target_panel.is_open():
		_target_panel.refresh(UnitView.build(unit), _last_forecast)
		shown = true
	if shown and [State.ROOT_MENU, State.TARGET_SELECT].has(_face_state()):
		_apply()
func _on_inventory_closed() -> void:
	if state == State.INVENTORY:
		_enter(State.ROOT_MENU)
func _on_battle_finished() -> void:
	_target_panel.close()
	confirm_kind = Confirm.NONE
	_attack_active = false
	_log.hold_last = false
	_locked = null
	_hover.unlock()
	_go(State.IDLE)
# --- Input -----------------------------------------------------------------------------
## battle_view calls this first from _unhandled_input. true = the UI used the event.
func handle_input(event: InputEvent) -> bool:
	if state == State.IDLE or state == State.INVENTORY:
		return false
	var clicked := event is InputEventMouseButton and (event as InputEventMouseButton).pressed
	var left_click := clicked and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	var right_click := clicked and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT
	var accept := event.is_action_pressed("ui_accept") or left_click
	var cancel := event.is_action_pressed("ui_cancel") or right_click
	var dir := _direction(event)
	# Text on screen: a press types it out, then advances it.
	if _log.visible:
		if accept:
			_log.advance_input()
			return true
		return clicked
	match state:
		State.ROOT_MENU:
			if dir != Vector2i.ZERO:
				return _bar.navigate(dir)
			if event.is_action_pressed("ui_accept"):
				return _bar.accept()
			if cancel:
				return back()
		State.TARGET_SELECT:
			if cancel:
				return back()
		State.CONFIRM:
			if confirm_kind == Confirm.END_TURN:
				if dir != Vector2i.ZERO:
					return _bar.navigate(dir)
				if event.is_action_pressed("ui_accept"):
					return _bar.accept()
			else:
				if dir != Vector2i.ZERO:
					return _target_panel.navigate(dir)
				if event.is_action_pressed("ui_accept"):
					return _target_panel.accept()
			if cancel:
				return back()
			return clicked   # clicks elsewhere must not re-aim while the panel is open
		State.EXECUTING:
			return clicked
	return false
static func _direction(event: InputEvent) -> Vector2i:
	if event.is_action_pressed("ui_left", true):
		return Vector2i.LEFT
	if event.is_action_pressed("ui_right", true):
		return Vector2i.RIGHT
	if event.is_action_pressed("ui_up", true):
		return Vector2i.UP
	if event.is_action_pressed("ui_down", true):
		return Vector2i.DOWN
	return Vector2i.ZERO
```

=== ui/hud/bevel_box.gd ===
```gdscript
extends StyleBox
## A chunky pixel bevel, drawn straight to the canvas so it works as any theme / override stylebox.
## Layers, outside in: optional drop shadow, ink edge (corners nicked for a pixel-rounded look), face,
## then a light line on the top + left and a shade line on the bottom + right. `inset` flips the
## light / shade so the surface looks pressed in (empty slots, bar troughs, pressed buttons).
## Build it through hud_style.gd rather than by hand.
var face := Color("e8ece4")
var edge := Color("181820")
var hi := Color("ffffff")
var lo := Color("a0a8a0")
var edge_w := 2
var bevel := 2
var inset := false
var chamfer := true
## Drop shadow thickness (down and right). It is drawn outside the control's rectangle.
var shadow := 0
func _get_draw_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position, rect.size + Vector2(shadow, shadow))
func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if shadow > 0:
		_fill(to_canvas_item, Rect2(rect.position + Vector2(shadow, shadow), rect.size), Color(0.0, 0.0, 0.0, 0.3))
	if edge_w > 0:
		if chamfer and rect.size.x > 4.0 and rect.size.y > 4.0:
			_fill(to_canvas_item, Rect2(rect.position + Vector2(1.0, 0.0), rect.size - Vector2(2.0, 0.0)), edge)
			_fill(to_canvas_item, Rect2(rect.position + Vector2(0.0, 1.0), rect.size - Vector2(0.0, 2.0)), edge)
		else:
			_fill(to_canvas_item, rect, edge)
	var r := rect.grow(-float(edge_w))
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return
	_fill(to_canvas_item, r, face)
	var b := float(bevel)
	if b <= 0.0 or r.size.x <= b * 2.0 or r.size.y <= b * 2.0:
		return
	var top_left := lo if inset else hi
	var bottom_right := hi if inset else lo
	_fill(to_canvas_item, Rect2(r.position, Vector2(r.size.x, b)), top_left)
	_fill(to_canvas_item, Rect2(r.position, Vector2(b, r.size.y)), top_left)
	_fill(to_canvas_item, Rect2(Vector2(r.position.x, r.end.y - b), Vector2(r.size.x, b)), bottom_right)
	_fill(to_canvas_item, Rect2(Vector2(r.end.x - b, r.position.y), Vector2(b, r.size.y)), bottom_right)
func _fill(canvas_item: RID, rect: Rect2, color: Color) -> void:
	RenderingServer.canvas_item_add_rect(canvas_item, rect, color)
```

=== ui/hud/circle_meter.gd ===
```gdscript
extends Control
## Ring meter with a number in the middle (Fracture / Shred, 0-7).
##
## The ring is painted pixel by pixel into a small Image and shown with nearest-neighbour
## filtering at an integer scale, so the edge is a hard pixel staircase: no anti-aliasing, no
## draw_arc. The fill runs clockwise from 12 o'clock. Image is rebuilt only when a value changes.
const Palette = preload("res://ui/theme/gbc_palette.gd")
## Image size in meter pixels, and the integer scale it is drawn at (one meter pixel = 2 screen px,
## the same as the pixel font's 2x).
const IMG := 20
const SCALE := 2
## Distance bands from the centre, in meter pixels: [0,HOLE) panel, [HOLE,TRACK) border,
## [TRACK,EDGE) fill band (2 px), [EDGE,RADIUS) border.
const HOLE := 6.0
const TRACK := 7.0
const EDGE := 9.0
const RADIUS := 10.0
const FONT := 16
@export var fill_color: Color = Palette.INK:
	set(value):
		fill_color = value
		_rebuild()
var value := 0
var max_value := 7
var _tex: ImageTexture = null
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(IMG * SCALE, IMG * SCALE)
	_rebuild()
func set_value(new_value: int, new_max: int) -> void:
	if new_value == value and new_max == max_value and _tex != null:
		return
	value = new_value
	max_value = maxi(new_max, 1)
	_rebuild()
## Pixels lit in the fill band for the current value (used by the tests).
func filled_pixels() -> int:
	var img := _image()
	var n := 0
	for y in IMG:
		for x in IMG:
			if img.get_pixel(x, y) == fill_color and _band(x, y) == 2:
				n += 1
	return n
func _band(x: int, y: int) -> int:
	var d := Vector2(x + 0.5 - IMG * 0.5, y + 0.5 - IMG * 0.5).length()
	if d >= RADIUS:
		return 0
	if d >= EDGE:
		return 1
	if d >= TRACK:
		return 2
	if d >= HOLE:
		return 1
	return 3
func _image() -> Image:
	var img := Image.create(IMG, IMG, false, Image.FORMAT_RGBA8)
	var ratio := clampf(float(value) / float(max_value), 0.0, 1.0)
	for y in IMG:
		for x in IMG:
			var c := Color(0, 0, 0, 0)
			match _band(x, y):
				1:
					c = Palette.INK
				2:
					# Clockwise from 12 o'clock.
					var dx := x + 0.5 - IMG * 0.5
					var dy := y + 0.5 - IMG * 0.5
					var turn := fposmod(atan2(dx, -dy), TAU) / TAU
					c = fill_color if turn < ratio else Palette.BG
				3:
					c = Palette.PANEL
			img.set_pixel(x, y, c)
	return img
func _rebuild() -> void:
	_tex = ImageTexture.create_from_image(_image())
	queue_redraw()
func _draw() -> void:
	if _tex == null:
		return
	draw_texture_rect(_tex, Rect2(Vector2.ZERO, Vector2(IMG * SCALE, IMG * SCALE)), false)
	var font := get_theme_default_font()
	var text := str(value)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT).x
	var base := floorf((IMG * SCALE + font.get_ascent(FONT) - font.get_descent(FONT)) * 0.5)
	draw_string(font, Vector2(floorf((IMG * SCALE - w) * 0.5), base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT, Palette.INK)
```

=== ui/hud/diamond_portrait.gd ===
```gdscript
extends Control
## Diamond-framed portrait. Every shape is built from 1 px rows (no polygons, no arcs), so the
## edges are hard pixel staircases. The unit's front sprite frame is drawn at an integer 2x scale,
## clipped row by row to the inner diamond. Units without a sprite show their first letter.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const SIZE := 72
const SPRITE_SCALE := 2
const FRAME_PX := 32
const LETTER_FONT := 32
## Diamond insets (px from the outer tip): INK outline, accent band, INK line, then the fill.
const INSET_ACCENT := 3
const INSET_LINE := 6
const INSET_FILL := 7
var _view: Dictionary = {}
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(SIZE, SIZE)
func set_view(view: Dictionary) -> void:
	_view = view
	queue_redraw()
## Half width (px) of a diamond inset by `inset`, at the row whose centre is `dy` px from the middle.
static func half_width(inset: int, dy: float) -> float:
	return floorf(float(SIZE) * 0.5 - float(inset) - absf(dy))
func _diamond(inset: int, color: Color) -> void:
	for y in SIZE:
		var hw := half_width(inset, y + 0.5 - SIZE * 0.5)
		if hw > 0.0:
			draw_rect(Rect2(SIZE * 0.5 - hw, y, hw * 2.0, 1.0), color)
func _draw() -> void:
	if _view.is_empty():
		return
	var accent: Color = _view["accent"]
	_diamond(0, Palette.INK)
	_diamond(INSET_ACCENT, accent)
	_diamond(INSET_LINE, Palette.INK)
	_diamond(INSET_FILL, Palette.BG)
	var tex: Texture2D = _view["sprite_tex"]
	if tex == null:
		var font := get_theme_default_font()
		var text: String = _view["letter"]
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTER_FONT).x
		var base := floorf((SIZE + font.get_ascent(LETTER_FONT) - font.get_descent(LETTER_FONT)) * 0.5)
		draw_string(font, Vector2(floorf((SIZE - w) * 0.5), base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTER_FONT, Palette.INK)
		return
	var src: Rect2 = _view["sprite_rect"]
	var origin := (SIZE - FRAME_PX * SPRITE_SCALE) / 2
	for row in FRAME_PX:
		var dest_y := origin + row * SPRITE_SCALE
		# Clip each source row to the inner diamond, symmetric around the sprite centre.
		var hw := half_width(INSET_FILL, dest_y + SPRITE_SCALE * 0.5 - SIZE * 0.5)
		var src_half := int(floorf(hw / SPRITE_SCALE))
		if src_half <= 0:
			continue
		var half_frame := FRAME_PX / 2
		draw_texture_rect_region(tex,
			Rect2(origin + (half_frame - src_half) * SPRITE_SCALE, dest_y, src_half * 2 * SPRITE_SCALE, SPRITE_SCALE),
			Rect2(src.position.x + half_frame - src_half, src.position.y + row, src_half * 2, 1))
```

=== ui/hud/forecast_box.gd ===
```gdscript
extends PanelContainer
## Attack preview. It uses the same frame, size (702x136) and slot as the battle log box, so the bottom-center
## text box looks the same whether it is showing the preview or the log. Shows: ability name, HIT / CRIT, damage range and
## the target's projected HP. Display only. The target's own panel (bars, rings) sits beside its
## sprite; this box only carries the numbers for the attack about to be confirmed.
## Data comes from UnitView.forecast() (target picked) or UnitView.aim_forecast() (ability selected, no target yet);
## an empty dictionary hides the box.
## Charged casts also get a TILE / UNIT button row at the bottom: TILE (the cast hits whatever stands there when it lands) or
## UNIT (the cast follows the unit). The box only displays the choice and reports presses; battle_view owns the
## state and pushes it back with set_lock().
## The player pressed TILE (false) or UNIT (true).
signal lock_mode_changed(lock_on_unit: bool)
@onready var _title: Label = %FcTitle
@onready var _hit: Label = %FcHit
@onready var _dmg: Label = %FcDmg
@onready var _crit: Label = %FcCrit
@onready var _title_sep: HSeparator = %TitleSep
@onready var _hp: Label = %FcHp
@onready var _foot: Label = %FcFoot
@onready var _sep: HSeparator = %FcSep
@onready var _lock_row: HBoxContainer = %LockRow
@onready var _lock_tile: Button = %LockTile
@onready var _lock_unit: Button = %LockUnit
var _lock_on_unit := false
var _unit_available := true   # false: no unit on the picked tile, so UNIT can't be chosen
var _last: Dictionary = {}
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var group := ButtonGroup.new()   # exactly one of TILE / UNIT is always down
	_lock_tile.button_group = group
	_lock_unit.button_group = group
	_lock_tile.pressed.connect(func() -> void: lock_mode_changed.emit(false))
	_lock_unit.pressed.connect(func() -> void: lock_mode_changed.emit(true))
	_refresh_lock()
## What the lock buttons show. unit_available = false greys UNIT out (a unit lock needs a unit on the tile).
func set_lock(on_unit: bool, unit_available := true) -> void:
	_lock_on_unit = on_unit
	_unit_available = unit_available
	_refresh_lock()
	if visible and not _last.is_empty():
		show_forecast(_last)   # the footer line follows the choice
func show_forecast(fc: Dictionary) -> void:
	if fc.is_empty():
		hide_forecast()
		return
	_last = fc
	# A tiered spell wears its tier in the title ("CHAIN ARC T2"); weapons and untiered abilities show just the name.
	var title := String(fc["ability"]).to_upper()
	if bool(fc.get("tiered", false)):
		title += " T%d" % int(fc.get("tier", 1))
	_title.text = title
	# Ability selected, no target yet ("aim"): the small box with the damage range, the prompt and (charged casts) the
	# TILE / UNIT choice. Target picked: the log-sized box with one number per row (chance, crit, damage), nothing else.
	var aim := bool(fc.get("aim", false))
	custom_minimum_size = Vector2(460, 0) if aim else Vector2(702, 136)
	_hit.visible = not aim
	_dmg.visible = not aim   # the hover box is just the name and the prompt
	_title_sep.visible = not aim   # line between the action name and its numbers
	_crit.visible = not aim
	_hp.visible = false   # the target panel already shows the target's HP
	_hit.text = "%s %s" % [fc["chance_label"], _pct(int(fc["hit"]))]
	_crit.text = "CRIT %s" % _pct(int(fc["crit"]))
	_dmg.text = "DMG %d" % int(fc["dmg_min"]) if int(fc["dmg_min"]) == int(fc["dmg_max"]) else "DMG %d-%d" % [int(fc["dmg_min"]), int(fc["dmg_max"])]
	var lockable := bool(fc.get("lockable", false))
	_lock_row.visible = lockable and aim
	var foot: Array[String] = []
	if aim:
		if String(fc["foot"]) != "":
			foot.append(String(fc["foot"]))
		if int(fc["extra_targets"]) > 0:
			foot.append("+%d MORE" % int(fc["extra_targets"]))
	_foot.text = " ".join(foot)
	_foot.visible = _foot.text != ""
	_sep.visible = _foot.visible   # line between the numbers and the prompt
	visible = true
func hide_forecast() -> void:
	visible = false
	_last = {}
func _refresh_lock() -> void:
	_lock_tile.set_pressed_no_signal(not _lock_on_unit)
	_lock_unit.set_pressed_no_signal(_lock_on_unit)
	_lock_unit.disabled = not _unit_available
static func _pct(v: int) -> String:
	return "--" if v < 0 else "%d%%" % v
```

=== ui/hud/forecast_box.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/hud/forecast_box.gd" id="2_script"]
[node name="ForecastBox" type="PanelContainer"]
custom_minimum_size = Vector2(460, 0)
size_flags_horizontal = 4
mouse_filter = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Rows" type="VBoxContainer" parent="."]
layout_mode = 2
mouse_filter = 2
alignment = 1
[node name="FcTitle" type="Label" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "ABILITY"
horizontal_alignment = 1
clip_text = true
[node name="TitleSep" type="HSeparator" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
[node name="Numbers" type="VBoxContainer" parent="Rows"]
layout_mode = 2
mouse_filter = 2
alignment = 1
[node name="FcHit" type="Label" parent="Rows/Numbers"]
unique_name_in_owner = true
layout_mode = 2
text = "HIT 0%"
horizontal_alignment = 1
[node name="FcCrit" type="Label" parent="Rows/Numbers"]
unique_name_in_owner = true
layout_mode = 2
text = "CRIT 0%"
horizontal_alignment = 1
[node name="FcDmg" type="Label" parent="Rows/Numbers"]
unique_name_in_owner = true
layout_mode = 2
text = "DMG 0-0"
horizontal_alignment = 1
[node name="FcHp" type="Label" parent="Rows/Numbers"]
unique_name_in_owner = true
layout_mode = 2
text = "HP 0 > 0 (-0)"
horizontal_alignment = 1
[node name="FcSep" type="HSeparator" parent="Rows"]
unique_name_in_owner = true
visible = false
layout_mode = 2
mouse_filter = 2
[node name="FcFoot" type="Label" parent="Rows"]
unique_name_in_owner = true
visible = false
layout_mode = 2
horizontal_alignment = 1
clip_text = true
[node name="LockRow" type="HBoxContainer" parent="Rows"]
unique_name_in_owner = true
visible = false
layout_mode = 2
mouse_filter = 2
theme_override_constants/separation = 8
alignment = 1
[node name="LockTile" type="Button" parent="Rows/LockRow"]
unique_name_in_owner = true
custom_minimum_size = Vector2(84, 0)
layout_mode = 2
focus_mode = 0
toggle_mode = true
button_pressed = true
text = "TILE"
[node name="LockUnit" type="Button" parent="Rows/LockRow"]
unique_name_in_owner = true
custom_minimum_size = Vector2(84, 0)
layout_mode = 2
focus_mode = 0
toggle_mode = true
text = "UNIT"
```

=== ui/hud/frame_box.gd ===
```gdscript
extends StyleBox
## The flat Game Boy Color frame: an ink border with its corners nicked (pixel-rounded), a flat face,
## and optionally a thin inner ring one pixel inside the border (the double line of the Pokemon text box).
## No bevel, no shadow, no gradient. Build it through hud_style.gd rather than by hand.
var face := Color("f8f8f8")
var edge := Color("181820")
var edge_w := 2
## Draw the inner ring.
var ring := false
var ring_color := Color("787880")
func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if edge_w > 0:
		if rect.size.x > 4.0 and rect.size.y > 4.0:
			_fill(to_canvas_item, Rect2(rect.position + Vector2(1.0, 0.0), rect.size - Vector2(2.0, 0.0)), edge)
			_fill(to_canvas_item, Rect2(rect.position + Vector2(0.0, 1.0), rect.size - Vector2(0.0, 2.0)), edge)
		else:
			_fill(to_canvas_item, rect, edge)
	var r := rect.grow(-float(edge_w))
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return
	_fill(to_canvas_item, r, face)
	if ring:
		var q := r.grow(-1.0)
		if q.size.x > 4.0 and q.size.y > 4.0:
			_fill(to_canvas_item, Rect2(q.position + Vector2(1.0, 0.0), Vector2(q.size.x - 2.0, 1.0)), ring_color)
			_fill(to_canvas_item, Rect2(Vector2(q.position.x + 1.0, q.end.y - 1.0), Vector2(q.size.x - 2.0, 1.0)), ring_color)
			_fill(to_canvas_item, Rect2(q.position + Vector2(0.0, 1.0), Vector2(1.0, q.size.y - 2.0)), ring_color)
			_fill(to_canvas_item, Rect2(Vector2(q.end.x - 1.0, q.position.y + 1.0), Vector2(1.0, q.size.y - 2.0)), ring_color)
func _fill(canvas_item: RID, rect: Rect2, color: Color) -> void:
	RenderingServer.canvas_item_add_rect(canvas_item, rect, color)
```

=== ui/hud/hotbar.gd ===
```gdscript
extends VBoxContainer
## The bottom hotbar, 2 rows tall, in three boxes drawn with the unit panel's frame. Left to right: gear box, main box, end box.
##   (listed below in the order they are built)
##   main box     hands (Main Hand / Off Hand side by side) | weapon actions (2 cols) | spells (6 cols),
##                with two tabs on top, each its own container with no bottom edge: the taller AP bar over
##                hands + weapon actions, the shorter movement bar over the spells
##   end box      END TURN plus small buttons (Esc, equipment, zoom + / -)
##   gear box     a row of empty slots on top, a horizontal divider, then
##                armor (2 x 2: Head / Torso / Legs / Brace) | rings + amulet (Ring 1 / Ring 2 / Amulet)
## Sections are split by ornate dividers (hud_divider.gd); boxes, slots and buttons are flat (hud_style.gd).
##
## There is no description box: hovering any slot shows a tooltip card (tooltip_card.gd).
## Clicking an ability picks it; clicking a worn item opens the equipment window.
## Keyboard / controller: navigate() moves a cursor over the usable abilities, accept() picks.
##
## Display and intent only. BattleUI feeds it UnitView.hotbar() data and decides what a choice means.
signal ability_chosen(action_id: int)
signal gear_chosen(slot: int)
signal end_turn_pressed
signal end_turn_answered(yes: bool)
signal back_pressed
signal inventory_pressed
signal zoom_requested(zoom_in: bool)
## What the bar lets the player do right now.
##   READY   everything
##   AIMING  abilities (switch what you aim), Esc; not End Turn or equipment
##   CONFIRM only Esc (and YES / NO while the end-turn question is up)
##   LOCKED  nothing (text playing, equipment window open); tooltips still work
enum Mode { READY, AIMING, CONFIRM, LOCKED }
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const HotbarSlot = preload("res://ui/hud/hotbar_slot.gd")
const MovementBar = preload("res://ui/hud/movement_bar.gd")
const ApBar = preload("res://ui/hud/ap_bar.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const HudDivider = preload("res://ui/hud/hud_divider.gd")
const ROWS := 2
const CELL := 44.0
const GAP := 3
const WEAPON_COLS := 2
const SPELL_COLS := 6
const ARMOR_COLS := 2
const JEWELRY_COLS := 2
## The extra row on top of the gear box: empty slots, one group over the armor and one over the rings + amulet.
const SPARE_COLS_LEFT := ARMOR_COLS
const SPARE_COLS_RIGHT := JEWELRY_COLS
## Space above and below the horizontal divider inside the gear box.
const GEAR_ROW_GAP := 4
## A hand slot covers 2 x 2 cells, so it is as tall as the 2 rows beside it.
const HAND_SIZE := Vector2(CELL * 2.0 + GAP, CELL * 2.0 + GAP)
## Gap between sections. The two tabs split over the middle divider, so this must leave room for both tabs' side margins:
## 2 * SECTION_GAP + DIVIDER_W > 2 * HudStyle.MARGIN_X.
const SECTION_GAP := 10
const DIVIDER_W := 7
## Width of hands + weapon actions, so the AP bar ends exactly where the spells begin.
const LEFT_W := HAND_SIZE.x * 2.0 + GAP + float(SECTION_GAP * 2 + DIVIDER_W) + CELL * WEAPON_COLS + GAP * (WEAPON_COLS - 1)
const HAND_SLOTS: Array[int] = [Equipment.Slot.MAIN_HAND, Equipment.Slot.OFF_HAND]
const ARMOR_SLOTS: Array[int] = [Equipment.Slot.HEAD, Equipment.Slot.TORSO, Equipment.Slot.LEGS, Equipment.Slot.BRACE]
const JEWELRY_SLOTS: Array[int] = [Equipment.Slot.RING_1, Equipment.Slot.RING_2, Equipment.Slot.AMULET]
var mode: Mode = Mode.LOCKED
var _move_bar: Control
var _ap_bar: Control
var _hand_slots: Array = []
var _weapon_slots: Array = []
var _spell_slots: Array = []
var _armor_slots: Array = []
var _jewelry_slots: Array = []
var _spare_slots: Array = []   # the empty row on top of the gear box; never filled, never clickable
var _action_slots: Array = []
var _end_btn: Button
var _confirm_box: VBoxContainer
var _yes_btn: Button
var _no_btn: Button
var _esc_btn: Button
var _bag_btn: Button
var _order: Array[int] = []   # usable ability ids in cursor order: weapon actions, then spells
var _cursor_id := -1
var _hover_slot: HotbarSlot = null   # the usable ability slot under the mouse
var _cursor_shown := false
var _aim_id := -1
var _aim_tier := 1
var _confirming := false
var _end_cursor := 1   # NO is the safe default
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	# Left column: the AP and movement tabs sitting on the main box. The tabs overlap the box's top border
	# by the frame thickness (negative separation, drawn on top) so the border is open under them.
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.size_flags_vertical = Control.SIZE_SHRINK_END
	column.add_theme_constant_override("separation", -HudStyle.FRAME_PX)
	row.add_child(column)
	var tabs_inset := MarginContainer.new()
	tabs_inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tabs_inset.z_index = 1
	tabs_inset.add_theme_constant_override("margin_left", 0)
	tabs_inset.add_theme_constant_override("margin_right", 0)
	tabs_inset.add_theme_constant_override("margin_top", 0)
	tabs_inset.add_theme_constant_override("margin_bottom", 0)
	column.add_child(tabs_inset)
	var tabs := HBoxContainer.new()
	tabs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The tab gap sits exactly over the divider below; each tab's bar spans exactly its sections.
	tabs.add_theme_constant_override("separation", int(2.0 * SECTION_GAP + DIVIDER_W - 2.0 * HudStyle.MARGIN_X))
	tabs_inset.add_child(tabs)
	# AP tab: taller bar, exactly as wide as hands + weapon actions.
	var ap_tab := PanelContainer.new()
	ap_tab.add_theme_stylebox_override("panel", HudStyle.tab())
	ap_tab.size_flags_vertical = Control.SIZE_SHRINK_END
	tabs.add_child(ap_tab)
	_ap_bar = ApBar.new()
	_ap_bar.custom_minimum_size = Vector2(LEFT_W, 0.0)
	ap_tab.add_child(_ap_bar)
	# Movement tab: shorter bar, exactly as wide as the spells.
	var move_tab := PanelContainer.new()
	move_tab.add_theme_stylebox_override("panel", HudStyle.tab())
	move_tab.size_flags_vertical = Control.SIZE_SHRINK_END
	move_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.add_child(move_tab)
	_move_bar = MovementBar.new()
	_move_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	move_tab.add_child(_move_bar)
	var main := PanelContainer.new()
	main.add_theme_stylebox_override("panel", HudStyle.frame())
	column.add_child(main)
	var inner := HBoxContainer.new()
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("separation", SECTION_GAP)
	main.add_child(inner)
	var hands := HBoxContainer.new()
	hands.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hands.add_theme_constant_override("separation", GAP)
	inner.add_child(hands)
	for i in HAND_SLOTS.size():
		hands.add_child(_make_slot(HotbarSlot.Kind.GEAR, HAND_SIZE, _hand_slots))
	inner.add_child(HudDivider.new())
	inner.add_child(_grid(WEAPON_COLS, WEAPON_COLS * ROWS, _weapon_slots, Palette.INK))
	inner.add_child(HudDivider.new())
	inner.add_child(_grid(SPELL_COLS, SPELL_COLS * ROWS, _spell_slots, Palette.ACCENT))
	_action_slots = _weapon_slots + _spell_slots
	for s: HotbarSlot in _action_slots:
		s.picked.connect(_on_action_picked)
		s.mouse_entered.connect(_on_action_hover.bind(s))
		s.mouse_exited.connect(_on_action_unhover.bind(s))
	row.add_child(_build_side_panel())
	var gear := PanelContainer.new()
	gear.add_theme_stylebox_override("panel", HudStyle.frame())
	gear.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(gear)
	row.move_child(gear, 0)   # the gear box is the leftmost box
	var gear_col := VBoxContainer.new()
	gear_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_col.add_theme_constant_override("separation", GEAR_ROW_GAP)
	gear.add_child(gear_col)
	# Top row: empty slots (blank cells, the flat BG / grey-border look), laid out like the row below so the
	# two groups sit over armor and rings + amulet.
	var spare_row := HBoxContainer.new()
	spare_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spare_row.add_theme_constant_override("separation", SECTION_GAP)
	gear_col.add_child(spare_row)
	spare_row.add_child(_spare_grid(SPARE_COLS_LEFT))
	var spare_gap := Control.new()
	spare_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spare_gap.custom_minimum_size = Vector2(DIVIDER_W, 0.0)
	spare_row.add_child(spare_gap)
	spare_row.add_child(_spare_grid(SPARE_COLS_RIGHT))
	# Horizontal separator between the empty row and the equipment row.
	gear_col.add_child(_end_rule())
	var gear_row := HBoxContainer.new()
	gear_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gear_row.add_theme_constant_override("separation", SECTION_GAP)
	gear_col.add_child(gear_row)
	gear_row.add_child(_gear_grid(ARMOR_COLS, ARMOR_SLOTS.size(), _armor_slots))
	gear_row.add_child(HudDivider.new())
	gear_row.add_child(_gear_grid(JEWELRY_COLS, JEWELRY_SLOTS.size(), _jewelry_slots))
	# Gear slots exist now: wire them.
	for s: HotbarSlot in _hand_slots + _armor_slots + _jewelry_slots:
		if not s.picked.is_connected(_on_gear_picked):
			s.picked.connect(_on_gear_picked)
	show_end_confirm(false)
	set_mode(Mode.LOCKED, false)
# --- Called by BattleUI ------------------------------------------------------------
## data = UnitView.hotbar(unit, can_act). Updates the slots in place (so an open tooltip survives).
func show_data(data: Dictionary) -> void:
	if _move_bar == null:
		return
	_fill(_hand_slots, data.get("hands", []))
	_fill(_weapon_slots, data.get("weapon_actions", []))
	_fill(_spell_slots, data.get("spells", []))
	_fill(_armor_slots, data.get("armor", []))
	_fill(_jewelry_slots, data.get("jewelry", []))
	_move_bar.set_values(int(data.get("move", 0)), int(data.get("max_move", 0)))
	_ap_bar.set_values(float(data.get("ap", 0.0)), float(data.get("max_ap", 0.0)))
	_order.clear()
	for s: HotbarSlot in _action_slots:
		if s.is_usable():
			_order.append(s.key)
	if not _order.has(_cursor_id):
		_cursor_id = _order[0] if not _order.is_empty() else -1
	_refresh_marks()
## Hovering a reachable tile: the movement bar marks what walking there would spend. cost <= 0 clears.
func set_move_preview(cost: int) -> void:
	if _move_bar != null:
		_move_bar.set_preview(cost)
func set_mode(p_mode: Mode, can_end_turn: bool) -> void:
	mode = p_mode
	if _end_btn == null:
		return
	_end_btn.disabled = not (mode == Mode.READY and can_end_turn)
	_esc_btn.disabled = mode == Mode.LOCKED
	_bag_btn.disabled = mode != Mode.READY
	_apply_lock()
	_refresh_marks()
## Greys out what the player can't use right now. Abilities and both bars go grey while LOCKED or answering END TURN?;
## worn gear goes grey whenever it isn't clickable (anything but READY). While AIMING the bars and abilities stay live:
## the AP bar previews the cost and the player can still switch abilities.
func _apply_lock() -> void:
	var idle := mode == Mode.LOCKED or mode == Mode.CONFIRM
	for s: HotbarSlot in _action_slots:
		s.set_locked(idle)
	for s: HotbarSlot in _hand_slots + _armor_slots + _jewelry_slots:
		s.set_locked(mode != Mode.READY)
	_ap_bar.set_enabled(not idle)
	_move_bar.set_enabled(not idle)
## The ability being aimed (drawn inverted), or -1, and the tier it is being aimed at. The AP bar previews that tier's cost.
func set_aiming(action_id: int, tier := 1) -> void:
	_aim_id = action_id
	_aim_tier = tier if action_id >= 0 else 1
	_refresh_marks()
## Swaps END TURN for the "END TURN? YES / NO" question.
func show_end_confirm(on: bool) -> void:
	if _end_btn == null:
		return
	_confirming = on
	_end_btn.visible = not on
	_confirm_box.visible = on
	if on:
		_end_cursor = 1
		_style_confirm()
func is_confirming() -> bool:
	return _confirming
## dir: (-1,0) left, (1,0) right, (0,-1) up, (0,1) down. Returns true when handled.
func navigate(dir: Vector2i) -> bool:
	if _confirming:
		_end_cursor = clampi(_end_cursor + dir.x, 0, 1)
		_style_confirm()
		return true
	if (mode != Mode.READY and mode != Mode.AIMING) or _order.is_empty():
		return false
	if not _cursor_shown:
		_cursor_shown = true
	else:
		var i := _order.find(_cursor_id)
		i = clampi((i if i >= 0 else 0) + dir.x + dir.y, 0, _order.size() - 1)
		_cursor_id = _order[i]
	_refresh_marks()
	return true
## Accept on the keyboard cursor. The first press only reveals the cursor.
func accept() -> bool:
	if _confirming:
		if mode == Mode.CONFIRM:
			end_turn_answered.emit(_end_cursor == 0)
			return true
		return false
	if (mode != Mode.READY and mode != Mode.AIMING) or not _order.has(_cursor_id):
		return false
	if not _cursor_shown:
		_cursor_shown = true
		_refresh_marks()
		return true
	ability_chosen.emit(_cursor_id)
	return true
# --- Building -----------------------------------------------------------------------
func _make_slot(kind: int, slot_size: Vector2, bucket: Array) -> HotbarSlot:
	var s := HotbarSlot.new()
	s.setup(kind, slot_size)
	bucket.append(s)
	return s
func _grid(columns: int, count: int, bucket: Array, accent: Color) -> GridContainer:
	var g := GridContainer.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.columns = columns
	g.add_theme_constant_override("h_separation", GAP)
	g.add_theme_constant_override("v_separation", GAP)
	for i in count:
		var s := _make_slot(HotbarSlot.Kind.ACTION, Vector2(CELL, CELL), bucket)
		s.accent = accent
		g.add_child(s)
	return g
func _gear_grid(columns: int, count: int, bucket: Array) -> GridContainer:
	var g := GridContainer.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.columns = columns
	g.add_theme_constant_override("h_separation", GAP)
	g.add_theme_constant_override("v_separation", GAP)
	for i in count:
		g.add_child(_make_slot(HotbarSlot.Kind.GEAR, Vector2(CELL, CELL), bucket))
	return g
## One row of empty slots. They stay blank (set_data({}) in setup), so they draw as the empty-slot sprite and ignore clicks.
func _spare_grid(columns: int) -> GridContainer:
	var g := GridContainer.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.columns = columns
	g.add_theme_constant_override("h_separation", GAP)
	g.add_theme_constant_override("v_separation", GAP)
	for i in columns:
		g.add_child(_make_slot(HotbarSlot.Kind.GEAR, Vector2(CELL, CELL), _spare_slots))
	return g
func _build_side_panel() -> PanelContainer:
	var side := PanelContainer.new()
	side.add_theme_stylebox_override("panel", HudStyle.frame())
	side.size_flags_vertical = Control.SIZE_SHRINK_END
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 6)
	side.add_child(col)
	var end_slot := VBoxContainer.new()
	end_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	end_slot.custom_minimum_size = Vector2(156, 64)
	col.add_child(end_slot)
	_end_btn = Button.new()
	_end_btn.text = "END TURN"
	_end_btn.focus_mode = Control.FOCUS_NONE
	_end_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_end_btn.tooltip_text = "End this unit's turn."
	_end_btn.pressed.connect(_on_end_pressed)
	end_slot.add_child(_end_btn)
	_confirm_box = VBoxContainer.new()
	_confirm_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var question := Label.new()
	question.text = "END TURN?"
	question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_box.add_child(question)
	var answers := HBoxContainer.new()
	answers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_box.add_child(answers)
	_yes_btn = _answer_button("YES", 0)
	_no_btn = _answer_button("NO", 1)
	answers.add_child(_yes_btn)
	answers.add_child(_no_btn)
	end_slot.add_child(_confirm_box)
	col.add_child(_end_rule())
	var small := GridContainer.new()
	small.mouse_filter = Control.MOUSE_FILTER_IGNORE
	small.columns = 2
	small.add_theme_constant_override("h_separation", 6)
	small.add_theme_constant_override("v_separation", 6)
	col.add_child(small)
	_esc_btn = _small_button("Esc", "Back / cancel (Esc or right click)")
	_esc_btn.pressed.connect(func() -> void: back_pressed.emit())
	_bag_btn = _small_button("I", "Equipment (I)")
	_bag_btn.pressed.connect(func() -> void: inventory_pressed.emit())
	var zoom_in := _small_button("+", "Zoom in (mouse wheel)")
	zoom_in.pressed.connect(func() -> void: zoom_requested.emit(true))
	var zoom_out := _small_button("-", "Zoom out (mouse wheel)")
	zoom_out.pressed.connect(func() -> void: zoom_requested.emit(false))
	for b: Button in [_esc_btn, _bag_btn, zoom_in, zoom_out]:
		HudStyle.style_button(b, 2)
		small.add_child(b)
	HudStyle.style_button(_end_btn, 2)
	return side
func _end_rule() -> Control:
	var d := HudDivider.new()
	d.vertical = false
	return d
func _small_button(text: String, tip: String) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(72, 40)
	return b
func _answer_button(text: String, index: int) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	HudStyle.style_button(b, 2)
	b.mouse_entered.connect(func() -> void:
		if _confirming and mode == Mode.CONFIRM:
			_end_cursor = index
			_style_confirm())
	b.pressed.connect(func() -> void:
		if _confirming and mode == Mode.CONFIRM:
			end_turn_answered.emit(index == 0))
	return b
# --- Internals ----------------------------------------------------------------------
func _fill(slots: Array, cells: Array) -> void:
	for i in slots.size():
		(slots[i] as HotbarSlot).set_data(cells[i] if i < cells.size() else {})
func _refresh_marks() -> void:
	for s: HotbarSlot in _action_slots:
		s.set_aiming(not s.is_blank() and s.key == _aim_id, _aim_tier)
		s.set_cursor(_cursor_shown and not s.is_blank() and s.key == _cursor_id and (mode == Mode.READY or mode == Mode.AIMING))
	_refresh_ap_preview()
## The AP bar previews what the ability under the mouse would spend (over the aimed spell: the next tier, which is what
## another click buys); failing that, the aimed one at its chosen tier (also while the attack waits for CONFIRM); failing
## that, the one under the keyboard cursor. Nothing while the bar is locked.
func _refresh_ap_preview() -> void:
	if _ap_bar == null:
		return
	var cost := 0.0
	if mode != Mode.LOCKED:
		if _hover_slot != null and (mode == Mode.READY or mode == Mode.AIMING):
			cost = _hover_slot.cost_for_tier(_aim_tier + 1) if _hover_slot.key == _aim_id else _hover_slot.ap_cost
		elif _aim_id >= 0:
			cost = _slot_cost(_aim_id, _aim_tier)
		elif _cursor_shown and mode == Mode.READY:
			cost = _slot_cost(_cursor_id)
	_ap_bar.set_preview(cost)
func _slot_cost(action_id: int, tier := 1) -> float:
	for s: HotbarSlot in _action_slots:
		if not s.is_blank() and s.key == action_id:
			return s.cost_for_tier(tier)
	return 0.0
func _style_confirm() -> void:
	_yes_btn.text = "%sYES" % ["\u25b6 " if _end_cursor == 0 else ""]
	_no_btn.text = "%sNO" % ["\u25b6 " if _end_cursor == 1 else ""]
func _on_action_picked(id: int) -> void:
	if mode == Mode.READY or mode == Mode.AIMING:
		_cursor_id = id
		ability_chosen.emit(id)
func _on_action_unhover(slot: HotbarSlot) -> void:
	if _hover_slot == slot:
		_hover_slot = null
		_refresh_ap_preview()
func _on_action_hover(slot: HotbarSlot) -> void:
	_hover_slot = slot if slot.is_usable() else null
	if slot.is_usable() and (mode == Mode.READY or mode == Mode.AIMING):
		_cursor_id = slot.key
		_cursor_shown = false   # the mouse is in charge; the hover outline shows where it is
		_refresh_marks()
	_refresh_ap_preview()
func _on_gear_picked(slot: int) -> void:
	if mode == Mode.READY:
		gear_chosen.emit(slot)
func _on_end_pressed() -> void:
	if mode == Mode.READY:
		end_turn_pressed.emit()
```

=== ui/hud/hotbar.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/hud/hotbar.gd" id="2_script"]
[node name="Hotbar" type="VBoxContainer"]
mouse_filter = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
```

=== ui/hud/hotbar_slot.gd ===
```gdscript
extends Button
## One square of the bottom hotbar. Two kinds:
##   ACTION  an ability (weapon action or spell). Click picks it. Greyed when the unit can't pay for it.
##   GEAR    a worn item (hands, armor, rings, amulet). Click opens the equipment window.
## An ACTION slot given an empty dictionary is a blank cell, so the grid keeps its shape.
## Hovering shows a tooltip card (tooltip_card.gd) built from the data's "tip".
## Display only: the Hotbar decides what a click means.
signal picked(key: int)
enum Kind { ACTION, GEAR }
const Palette = preload("res://ui/theme/gbc_palette.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const THIN := 2
const THICK := 4
var kind: int = Kind.ACTION
## Ability id (index into unit.abilities) for ACTION, Equipment.Slot for GEAR. -1 for a blank cell.
var key := -1
## Border colour of a usable slot (weapon actions use the ink colour, spells the accent colour).
var accent: Color = Palette.INK
## AP this ability spends (0 for blank / gear cells). The hotbar previews it on the AP bar.
var ap_cost := 0.0
## AP cost per tier, index 0 = Base. One entry for anything without tiers.
var tier_costs: Array[float] = []
var _tip := {}
var _cooldown := 0
var _blank := true
var _usable := true
var _has_item := true
var _aiming := false
var _aim_tier := 1
var _cursor := false
var _locked := false
var _icon: TextureRect
var _label: Label
var _cost: Label
func setup(p_kind: int, p_size: Vector2) -> void:
	kind = p_kind
	custom_minimum_size = p_size
	focus_mode = Control.FOCUS_NONE
	_icon = TextureRect.new()
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
	add_child(_icon)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.clip_text = true
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_label)
	_cost = Label.new()
	_cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_cost.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_cost.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_cost.offset_right = -3
	_cost.offset_bottom = -1
	add_child(_cost)
	pressed.connect(_on_pressed)
	set_data({})
## Fills the slot. {} = a blank cell.
func set_data(d: Dictionary) -> void:
	_blank = d.is_empty()
	if _blank:
		key = -1
		ap_cost = 0.0
		tier_costs = []
		_tip = {}
		_icon.texture = null
		_label.text = ""
		_cost.text = ""
		_cooldown = 0
		_usable = false
		_has_item = false
		tooltip_text = ""
	else:
		key = int(d["id"]) if kind == Kind.ACTION else int(d["slot"])
		_tip = d.get("tip", {})
		ap_cost = float(d.get("ap_cost", 0.0))
		tier_costs.assign(d.get("tier_costs", [ap_cost]))
		var tex: Texture2D = d.get("icon")
		_icon.texture = tex
		_label.text = "" if tex != null else String(d.get("short", ""))
		_cooldown = int(d.get("cooldown", 0))
		_cost.text = _cooldown_text()   # the AP cost is not drawn on the slot (tooltip and AP bar preview show it); turns of cooldown left are
		_usable = bool(d.get("usable", true))
		_has_item = bool(d.get("has_item", true))
		# Any non-empty text turns the tooltip on; _make_custom_tooltip draws the real card.
		tooltip_text = String(_tip.get("title", "")) if not _tip.is_empty() else ""
	_apply_style()
## Turns of cooldown left, drawn in the corner; empty when ready.
func _cooldown_text() -> String:
	return str(_cooldown) if _cooldown > 0 else ""
func is_blank() -> bool:
	return _blank
func is_usable() -> bool:
	return not _blank and _usable
## Highest tier this ability can be cast at (1 = no tiers).
func max_tier() -> int:
	return maxi(tier_costs.size(), 1)
## AP cost at `tier` (1 = Base), clamped to the tiers the ability has.
func cost_for_tier(tier: int) -> float:
	if tier_costs.is_empty():
		return ap_cost
	return tier_costs[clampi(tier, 1, tier_costs.size()) - 1]
## This is the ability being aimed right now, at `tier`. The slot is drawn inverted; the tier is NOT written on it
## (the forecast box above the HUD names the spell and its tier while it is selected).
func set_aiming(value: bool, tier := 1) -> void:
	var changed := _aiming != value
	_aiming = value
	_aim_tier = tier if value else 1
	_cost.text = _cooldown_text()
	if changed:
		_apply_style()
## The bar is not accepting this slot right now (text playing, window open, aiming, confirming). Drawn greyed out like an
## unaffordable ability, with no hover outline. Tooltips still work.
func set_locked(value: bool) -> void:
	if _locked != value:
		_locked = value
		_apply_style()
## The keyboard cursor is on this slot.
func set_cursor(value: bool) -> void:
	if _cursor != value:
		_cursor = value
		_apply_style()
func _make_custom_tooltip(_for_text: String) -> Object:
	if _tip.is_empty():
		return null
	return TooltipCard.build(_tip)
func _on_pressed() -> void:
	if _blank:
		return
	if kind == Kind.ACTION and not _usable:
		return
	picked.emit(key)
func _apply_style() -> void:
	if _icon == null:
		return
	var live := not _blank
	var dim := live and (_locked or (kind == Kind.ACTION and not _usable) or (kind == Kind.GEAR and not _has_item))
	var border: Color = accent if live and not dim else Palette.INK_LIGHT
	var text_color: Color = Palette.INK_LIGHT if dim else Palette.INK
	var bg: Color = Palette.PANEL if live else Palette.BG
	var width := THIN
	if live and _cursor:
		border = Palette.INK
		width = THICK
	if live and _aiming:
		border = Palette.INK
		bg = Palette.INK
		text_color = Palette.PANEL
		width = THICK
	var normal := HudStyle.box(bg, border, 1 if not live else width)
	var hover := HudStyle.box(bg, Palette.INK, THICK) if live and not _locked else normal
	var pressed := HudStyle.box(Palette.INK, Palette.INK, THICK) if live and not _locked else normal
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("disabled", normal)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("hover_pressed", pressed if _locked else HudStyle.box(Palette.INK, Palette.INK, THICK))
	add_theme_stylebox_override("pressed", pressed)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_label.add_theme_color_override("font_color", text_color)
	_cost.add_theme_color_override("font_color", text_color)
	_icon.modulate = Color(1, 1, 1, 0.45) if dim else Color.WHITE
```

=== ui/hud/hover_preview.gd ===
```gdscript
extends Control
## Hover view: the same unit panel as the current unit (portrait, name, team, AP / MV, HP / Magic /
## Armor bars with Fracture and Shred rings), shown beside whichever unit the mouse is over.
## It can be LOCKED to one unit (during an attack); while locked, hover cannot change it.
const UnitPanel3D = preload("res://ui/hud/unit_panel_3d.gd")
@onready var _panel: UnitPanel3D = %Panel
var _locked := false
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.preferred_side = UnitPanel3D.PanelSide.LEFT   # the current unit's panel is on the right
	visible = true   # this node is only a holder; the panel inside decides what is on screen
## The panel follows `anchor` (Callable -> world Vector3 of the shown unit's chest).
func track(camera: Camera3D, anchor: Callable, half_width_world: float) -> void:
	_panel.track(camera, anchor, half_width_world)
func panel() -> UnitPanel3D:
	return _panel
## True while a unit's panel is on screen.
func is_showing() -> bool:
	return _panel.is_active()
## Hover shows `view`. Ignored while locked. `same_unit` = the same unit as before (bars slide
## instead of snapping).
func show_view(view: Dictionary, same_unit: bool = false) -> void:
	if _locked:
		return
	_show(view, same_unit)
## The mouse left every unit. Ignored while locked.
func clear() -> void:
	if _locked:
		return
	_panel.hide_panel()
func lock(view: Dictionary) -> void:
	_locked = true
	_show(view, false)
## Fresh numbers for the locked unit (bars slide to them).
func update_locked(view: Dictionary) -> void:
	if _locked:
		_show(view, true)
func unlock() -> void:
	_locked = false
	_panel.hide_panel()
func is_locked() -> bool:
	return _locked
## Hides the panel without touching the lock (the target panel is taking over).
func suppress() -> void:
	_panel.hide_panel()
func _show(view: Dictionary, same_unit: bool) -> void:
	_panel.set_view(view, same_unit)
	_panel.show_panel()
```

=== ui/hud/hover_preview.tscn ===
```
[gd_scene format=3]
[ext_resource type="Script" path="res://ui/hud/hover_preview.gd" id="1_script"]
[ext_resource type="PackedScene" path="res://ui/hud/unit_panel_3d.tscn" id="2_panel"]
[node name="HoverPreview" type="Control"]
layout_mode = 3
anchors_preset = 0
mouse_filter = 2
script = ExtResource("1_script")
[node name="Panel" parent="." instance=ExtResource("2_panel")]
unique_name_in_owner = true
layout_mode = 0
```

=== ui/hud/hud_divider.gd ===
```gdscript
extends Control
## The separator between hotbar sections, flat ink only: a 2 px groove capped at both ends with an ink
## diamond (white centre), plus an accent stud in the middle when it is long enough.
## Vertical by default; set `vertical = false` for a horizontal one. Display only.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const THICK := 7.0
@export var vertical := true
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(THICK, 0.0) if vertical else Vector2(0.0, THICK)
	if vertical:
		size_flags_vertical = Control.SIZE_FILL
	else:
		size_flags_horizontal = Control.SIZE_FILL
func _draw() -> void:
	# Everything is drawn as if vertical (x across, y along); a horizontal divider is that, transposed.
	var along := size.y if vertical else size.x
	var across := size.x if vertical else size.y
	if not vertical:
		draw_set_transform_matrix(Transform2D(Vector2(0.0, 1.0), Vector2(1.0, 0.0), Vector2.ZERO))
	var cx := floorf(across * 0.5)
	var r := 3.0 if along < 60.0 else 4.0
	var cap := r * 2.0 + 1.0
	if along > cap * 2.0:
		draw_rect(Rect2(cx - 1.0, cap, 2.0, along - cap * 2.0), Palette.INK)
		if along >= 60.0:
			_diamond(Vector2(cx, along * 0.5), 3.0, Palette.ACCENT, Palette.PANEL)
	_diamond(Vector2(cx, r + 0.5), r, Palette.INK, Palette.PANEL)
	_diamond(Vector2(cx, along - r - 0.5), r, Palette.INK, Palette.PANEL)
func _diamond(center: Vector2, radius: float, outer: Color, core: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -radius), center + Vector2(radius, 0.0),
		center + Vector2(0.0, radius), center + Vector2(-radius, 0.0)]), outer)
	var inner := radius - 2.0
	if inner > 0.0:
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0.0, -inner), center + Vector2(inner, 0.0),
			center + Vector2(0.0, inner), center + Vector2(-inner, 0.0)]), core)
	else:
		draw_rect(Rect2(center - Vector2(0.5, 0.5), Vector2(1.0, 1.0)), core)
```

=== ui/hud/hud_style.gd ===
```gdscript
extends RefCounted
## Builds the styleboxes the hotbar uses, so every box matches the unit panel (ui/theme/gbc_frame.png: the
## double-line frame) and the flat theme buttons. Colours come from gbc_palette.gd.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const FRAME_TEXTURE: Texture2D = preload("res://ui/theme/gbc_frame.png")
## Thickness of the frame's line stack (outer line, gap, inner line). A tab sits this far over the box's
## top border so the border is open underneath it.
const FRAME_PX := 6
const FRAME_SIZE := 26
const FRAME_CORNER := 12
## Side content margin of every box and tab. Shared so tab edges line up with the box below.
const MARGIN_X := 10.0
## The unit panel's frame, with a tighter content margin than the theme's 16 / 12.
static func frame(margin_x: float = MARGIN_X, margin_y: float = 10.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = FRAME_TEXTURE
	sb.texture_margin_left = FRAME_CORNER
	sb.texture_margin_right = FRAME_CORNER
	sb.texture_margin_top = FRAME_CORNER
	sb.texture_margin_bottom = FRAME_CORNER
	sb.content_margin_left = margin_x
	sb.content_margin_right = margin_x
	sb.content_margin_top = margin_y
	sb.content_margin_bottom = margin_y
	return sb
## The same frame with no bottom edge: the top half of the frame texture plus two straight rows, so the
## side lines run off the bottom. Sits on top of a box and reads as one of its tabs. The bottom content
## margin includes the FRAME_PX the tab overlaps the box by.
static func tab(margin_x: float = MARGIN_X, margin_top: float = 8.0, margin_bottom: float = 8.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = FRAME_TEXTURE
	sb.region_rect = Rect2(0.0, 0.0, float(FRAME_SIZE), float(FRAME_CORNER + 2))
	sb.texture_margin_left = FRAME_CORNER
	sb.texture_margin_right = FRAME_CORNER
	sb.texture_margin_top = FRAME_CORNER
	sb.texture_margin_bottom = 0.0
	sb.content_margin_left = margin_x
	sb.content_margin_right = margin_x
	sb.content_margin_top = margin_top
	sb.content_margin_bottom = margin_bottom
	return sb
## A flat box like the theme's buttons: square corners, solid border, no bevel. `margin` = content margin.
static func box(face: Color = Palette.PANEL, edge: Color = Palette.INK, edge_w: int = 2, margin: float = 0.0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = face
	b.border_color = edge
	b.set_border_width_all(edge_w)
	if margin > 0.0:
		b.set_content_margin_all(margin)
	return b
## Button states, same as the theme: normal, hover (thick border), pressed (ink fill), disabled (grey).
static func style_button(b: Button, edge_w: int = 2) -> void:
	b.add_theme_stylebox_override("normal", box(Palette.PANEL, Palette.INK, edge_w, 4.0))
	b.add_theme_stylebox_override("hover", box(Palette.PANEL, Palette.INK, 4, 4.0))
	b.add_theme_stylebox_override("hover_pressed", box(Palette.INK, Palette.INK, 4, 4.0))
	b.add_theme_stylebox_override("pressed", box(Palette.INK, Palette.INK, edge_w, 4.0))
	b.add_theme_stylebox_override("disabled", box(Palette.PANEL, Palette.INK_LIGHT, 2, 4.0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
```

=== ui/hud/movement_bar.gd ===
```gdscript
extends Control
## The movement bar, top of the hotbar next to the AP bar: one segment per tile of movement, filled
## for the tiles the current unit still has. Display only. Hover shows a tooltip. No number label: the segments and the tooltip say it.
##
## Hover a reachable tile on the map and set_preview(cost) marks the segments that walking there would
## spend. Nothing is spent until the player clicks; the bar then drops by the whole cost at once.
const Palette = preload("res://ui/theme/gbc_palette.gd")
## About 30% shorter than the AP bar.
const HEIGHT := 14.0
var value := 0
var max_value := 0
## Tiles the hovered destination would cost, or 0 for no preview.
var preview := 0
## False greys the whole bar out (hotbar locked). No preview is drawn while disabled.
var enabled := true
func _ready() -> void:
	custom_minimum_size.y = HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_tooltip()
func set_values(p_value: int, p_max: int) -> void:
	if p_value == value and p_max == max_value:
		return
	value = p_value
	max_value = p_max
	_refresh_tooltip()
	queue_redraw()
func set_enabled(on: bool) -> void:
	if on == enabled:
		return
	enabled = on
	queue_redraw()
## cost <= 0 clears the preview.
func set_preview(cost: int) -> void:
	var c := clampi(cost, 0, value) if enabled else 0
	if c == preview:
		return
	preview = c
	queue_redraw()
func _refresh_tooltip() -> void:
	tooltip_text = "Movement: %d of %d tiles left.\nClick a blue tile on the map to walk there." % [value, max_value]
func _draw() -> void:
	var outer := Rect2(Vector2.ZERO, size)
	var edge: Color = Palette.INK if enabled else Palette.INK_LIGHT
	draw_rect(outer, edge)
	var inner := outer.grow(-2.0)
	draw_rect(inner, Palette.PANEL)
	if max_value > 0 and inner.size.x > 0.0:
		var seg := inner.size.x / float(max_value)
		var kept := value - preview
		draw_rect(Rect2(inner.position, Vector2(seg * float(kept), inner.size.y)), Palette.ACCENT if enabled else Palette.DISABLED_FILL)
		if preview > 0:
			# The tiles this walk would spend.
			draw_rect(Rect2(inner.position + Vector2(seg * float(kept), 0.0), Vector2(seg * float(preview), inner.size.y)), Palette.MOVE_PREVIEW)
		for i in range(1, max_value):
			var x := inner.position.x + seg * float(i)
			draw_line(Vector2(x, inner.position.y), Vector2(x, inner.end.y), edge, 2.0)
```

=== ui/hud/stat_bar.gd ===
```gdscript
extends Control
## One flat HUD bar: caption | bar | "n/max". Hard pixel track, flat fill, no gradient, no outline.
## Solid when `segments` is 0, otherwise that many equal blocks. A same-unit change slides to the
## new value over `anim_seconds`; set_values(..., snap = true) jumps (used when the unit changes).
const Palette = preload("res://ui/theme/gbc_palette.gd")
const FONT := 16
const BAR_H := 16.0
## Fixed-width pixel font: 12 px per glyph at size 16.
const CAPTION_W := 5.0 * 12.0 + 8.0
const NUMS_W := 7.0 * 12.0 + 4.0
const SEG_GAP := 2.0
@export var caption := "HP"
@export var fill_color: Color = Palette.INK
@export var segments := 0
@export var anim_seconds := 0.25
var _target := 0
var _max := 0
var _shown := 0.0
## Points an attack would take off this bar, drawn dark gray at the end of the fill. 0 = no preview.
var _preview := 0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0.0, BAR_H + 4.0)
	set_process(false)
func set_values(value: int, max_value: int, snap: bool) -> void:
	_target = value
	_max = max_value
	if snap or anim_seconds <= 0.0:
		_shown = float(value)
		set_process(false)
	else:
		set_process(true)
	queue_redraw()
func _process(delta: float) -> void:
	_shown = move_toward(_shown, float(_target), maxf(float(_max) * delta / maxf(anim_seconds, 0.01), 0.001))
	if is_equal_approx(_shown, float(_target)):
		set_process(false)
	queue_redraw()
## amount <= 0 clears the preview.
func set_preview(amount: int) -> void:
	amount = maxi(amount, 0)
	if amount == _preview:
		return
	_preview = amount
	queue_redraw()
func shown_value() -> float:
	return _shown
func _draw() -> void:
	var font := get_theme_default_font()
	var live := _max > 0
	var ink := Palette.INK if live else Palette.INK_LIGHT
	var y := floorf((size.y - BAR_H) * 0.5)
	var baseline := y + floorf((BAR_H + font.get_ascent(FONT) - font.get_descent(FONT)) * 0.5)
	draw_string(font, Vector2(0.0, baseline), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT, ink)
	draw_string(font, Vector2(size.x - NUMS_W, baseline), "%d/%d" % [_target, _max], HORIZONTAL_ALIGNMENT_RIGHT, NUMS_W - 4.0, FONT, ink)
	var rect := Rect2(CAPTION_W, y, maxf(size.x - CAPTION_W - NUMS_W, 8.0), BAR_H)
	draw_rect(rect, ink)
	var inner := rect.grow(-2.0)
	draw_rect(inner, Palette.BG)
	if not live:
		return
	var ratio := clampf(_shown / float(_max), 0.0, 1.0)
	var kept_ratio := clampf((_shown - float(_preview)) / float(_max), 0.0, 1.0)
	if segments <= 0:
		if ratio > 0.0:
			var w := maxf(2.0, floorf(inner.size.x * ratio / 2.0) * 2.0)
			var kept_w := 0.0 if kept_ratio <= 0.0 else minf(w, maxf(2.0, floorf(inner.size.x * kept_ratio / 2.0) * 2.0))
			if _preview <= 0:
				kept_w = w
			if kept_w > 0.0:
				draw_rect(Rect2(inner.position, Vector2(kept_w, inner.size.y)), fill_color)
			if w > kept_w:
				draw_rect(Rect2(inner.position + Vector2(kept_w, 0.0), Vector2(w - kept_w, inner.size.y)), Palette.SPENT_PREVIEW)
		return
	var seg_w := floorf((inner.size.x - SEG_GAP * float(segments - 1)) / float(segments))
	var total := seg_w * float(segments) + SEG_GAP * float(segments - 1)
	var x0 := inner.position.x + floorf((inner.size.x - total) * 0.5)
	var lit := ceili(ratio * float(segments) - 0.001)
	var kept := lit if _preview <= 0 else ceili(kept_ratio * float(segments) - 0.001)
	for i in lit:
		var face: Color = fill_color if i < kept else Palette.SPENT_PREVIEW
		draw_rect(Rect2(x0 + float(i) * (seg_w + SEG_GAP), inner.position.y, seg_w, inner.size.y), face)
```

=== ui/hud/target_panel.gd ===
```gdscript
extends Control
## Target panel: the unit panel again, from the ENEMY's side. It is the same pseudo-3D panel
## (ui/hud/unit_panel_3d.tscn, bars and rings included), anchored to the target's sprite on the
## opposite side from the current unit's panel, plus CONFIRM and CANCEL. The attack preview (hit %,
## crit %, damage range, projected HP) is NOT here: it lives in ForecastBox, centered above the HUD.
## `forecast_changed` tells whoever owns that box what to show.
## The buttons hang under the card INSIDE its flat viewport (UnitPanel3D.set_footer), so the same tilt shader
## bends them with the card. Controls drawn through a shader cannot take the mouse, so this node does it:
## every mouse event is mapped back through the tilt (UnitPanel3D.to_flat) to see which button, if any, is
## under the pointer. Keyboard / controller: navigate() + accept().
signal confirmed
signal cancelled
## Emitted with the forecast to show (open / refresh) or {} (close).
signal forecast_changed(forecast: Dictionary)
const UnitPanel3D = preload("res://ui/hud/unit_panel_3d.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const BUTTON_ROW_H := 48
const BUTTON_GAP := 4
const BUTTON_ROW_W := 280   # two 136 wide buttons and the gap between them
@onready var _panel: UnitPanel3D = %Panel
@onready var _buttons: HBoxContainer = %Buttons
@onready var _confirm: Button = %Confirm
@onready var _cancel: Button = %Cancel
var selected := 0   # 0 = CONFIRM, 1 = CANCEL
var _open := false
var _down := -1   # the button the mouse is holding down, or -1
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.preferred_side = UnitPanel3D.PanelSide.LEFT
	_confirm.pressed.connect(func() -> void: _choose(0))
	_cancel.pressed.connect(func() -> void: _choose(1))
	# Under the card, centred, inside the tilted viewport. Reparenting can drop the scene owner, and
	# %Confirm / %Cancel are looked up through it, so put it back.
	_panel.set_footer(_buttons, BUTTON_ROW_H)
	for n: Node in [_buttons, _confirm, _cancel]:
		n.owner = self
	_buttons.position = Vector2(roundf((UnitPanel3D.FLAT_W - BUTTON_ROW_W) * 0.5), UnitPanel3D.H_BASE + BUTTON_GAP)
	_buttons.visible = false
## view = UnitView.build(target) (or UnitView.tile), forecast = UnitView.forecast().
func open(view: Dictionary, forecast: Dictionary, camera: Camera3D, anchor: Callable, half_width_world: float) -> void:
	_panel.set_view(view)
	_panel.set_preview(forecast)
	_panel.track(camera, anchor, half_width_world)
	_panel.show_panel()
	_open = true
	_buttons.visible = true
	_down = -1
	_select(0)
	forecast_changed.emit(forecast)
## Keeps the panel where it is and refreshes the numbers (the target's stats changed).
func refresh(view: Dictionary, forecast: Dictionary) -> void:
	if _open:
		_panel.set_view(view, true)
		_panel.set_preview(forecast)
		forecast_changed.emit(forecast)
func close() -> void:
	_open = false
	_panel.set_preview({})
	_panel.hide_panel()
	_buttons.visible = false
	_down = -1
	forecast_changed.emit({})
func is_open() -> bool:
	return _open
func panel() -> UnitPanel3D:
	return _panel
func navigate(dir: Vector2i) -> bool:
	if not _open:
		return false
	_select(clampi(selected + dir.x + dir.y, 0, 1))
	return true
func accept() -> bool:
	if not _open:
		return false
	_choose(selected)
	return true
func _select(i: int) -> void:
	selected = i
	_confirm.text = ("\u25b6 " if i == 0 else "  ") + "CONFIRM"
	_cancel.text = ("\u25b6 " if i == 1 else "  ") + "CANCEL"
	_mark(_confirm, i == 0, _down == 0)
	_mark(_cancel, i == 1, _down == 1)
## The selected button wears the theme's thick "hover" frame; one being held down wears the pressed look.
func _mark(b: Button, on: bool, down: bool) -> void:
	b.remove_theme_color_override("font_color")
	if down:
		b.add_theme_stylebox_override("normal", b.get_theme_stylebox("pressed"))
		b.add_theme_color_override("font_color", Palette.PANEL)
	elif on:
		b.add_theme_stylebox_override("normal", b.get_theme_stylebox("hover"))
	else:
		b.remove_theme_stylebox_override("normal")
## 0 = CONFIRM, 1 = CANCEL, -1 = neither, for a point of the panel quad (the tilted picture).
func _button_at(quad_pos: Vector2) -> int:
	var flat := _panel.to_flat(quad_pos)
	if flat.x < 0.0:
		return -1
	var p := flat - _buttons.position
	if Rect2(_confirm.position, _confirm.size).has_point(p):
		return 0
	if Rect2(_cancel.position, _cancel.size).has_point(p):
		return 1
	return -1
## The mouse over the tilted buttons: hover selects, press and release on the same button chooses it.
## Only events that are on a button are swallowed; everything else carries on to the map.
func _input(event: InputEvent) -> void:
	if not _open or not _panel.visible:
		return
	if not (event is InputEventMouseMotion or event is InputEventMouseButton):
		return
	var hit := _button_at((_panel.make_input_local(event) as InputEventMouse).position)
	if event is InputEventMouseMotion:
		if hit >= 0:
			_select(hit)
			get_viewport().set_input_as_handled()
		return
	var mb := event as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if mb.pressed:
		if hit >= 0:
			_down = hit
			_select(hit)
			get_viewport().set_input_as_handled()
	elif _down >= 0:
		var held := _down
		_down = -1
		_select(selected)
		get_viewport().set_input_as_handled()
		if hit == held:
			_choose(held)
func _choose(i: int) -> void:
	if not _open:
		return
	if i == 0:
		confirmed.emit()
	else:
		cancelled.emit()
```

=== ui/hud/target_panel.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/hud/target_panel.gd" id="2_script"]
[ext_resource type="PackedScene" path="res://ui/hud/unit_panel_3d.tscn" id="3_panel"]
[node name="TargetPanel" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Panel" parent="." instance=ExtResource("3_panel")]
unique_name_in_owner = true
layout_mode = 0
[node name="Buttons" type="HBoxContainer" parent="."]
unique_name_in_owner = true
visible = false
layout_mode = 0
offset_right = 280.0
offset_bottom = 44.0
mouse_filter = 2
theme_override_constants/separation = 8
[node name="Confirm" type="Button" parent="Buttons"]
unique_name_in_owner = true
custom_minimum_size = Vector2(136, 44)
layout_mode = 2
focus_mode = 0
text = "▶ CONFIRM"
[node name="Cancel" type="Button" parent="Buttons"]
unique_name_in_owner = true
custom_minimum_size = Vector2(136, 44)
layout_mode = 2
focus_mode = 0
text = "  CANCEL"
```

=== ui/hud/tooltip_card.gd ===
```gdscript
extends RefCounted
## Builds the hover tooltip for a hotbar slot from plain data (see AbilityText.tooltip and
## UnitView.hotbar). Layout, top to bottom: title, subtitle, stats, rank, then (for an ability, i.e. when there
## are stats) each text block and the tier rows, with a divider before every group, then any number of sections (a coloured marker, a heading and
## bullet lines), then footer lines.
##
## An ability that uses [Keyword]s also gets one small card per keyword, stacked to the right of the main
## card, so a rule shared by many abilities is written once (scripts/spells/keywords.gd).
##
## tip = {
##   "title": String, "subtitle": String, "stats": String, "rank": String, "body": String,
##   "blocks": Array of Array[String]  groups of bullets above the tiers, a divider before each group.
##   "rules": Array[String]            bullets below the tiers (save, what it builds).
##   "tiers": Array[String]            one line per tier, Base first. "" skips a tier.
##   "keywords": Array[String]         glossary names, drawn as their own cards.
##   "sections": [{"heading": String, "marker": Color, "lines": Array[String]}],
##   "footer": Array[String],
## }
## Every key is optional; empty text and empty sections are skipped.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const UiTheme = preload("res://ui/theme/tactics_theme.tres")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const Keywords = preload("res://scripts/spells/keywords.gd")
const WIDTH := 300.0
## Width the text can use: the card minus the frame's left / right content margin (10 each, see _card()).
## Every wrapping label gets this as its minimum width. Without it the labels start out near zero wide, count one
## word per line, and make the tooltip popup as tall as the screen.
const TEXT_W := WIDTH - 20.0
## A section heading sits next to a 12 px marker with an 8 px gap.
const HEADING_W := TEXT_W - 20.0
## Fixed tag columns: "T1" on a tier row, "-" on a bullet row. A 4 px gap, then the wrapping text.
const TIER_TAG_W := 36.0
const BULLET_TAG_W := 16.0
## Keyword cards beside the main card.
const KEYWORD_WIDTH := 260.0
const KEYWORD_TEXT_W := KEYWORD_WIDTH - 20.0
const CARD_GAP := 4
static func build(tip: Dictionary) -> Control:
	var box := VBoxContainer.new()
	var card := _card(WIDTH, box)
	_add_text(box, String(tip.get("title", "")), Palette.INK, true, true)
	_add_text(box, String(tip.get("subtitle", "")), Palette.ACCENT, true, false)
	var stats := String(tip.get("stats", ""))
	_add_text(box, stats, Palette.INK_LIGHT, true, false)
	_add_text(box, String(tip.get("rank", "")), Palette.INK_LIGHT, true, false)
	var body := String(tip.get("body", ""))
	# An ability card (it has a stats line) is ruled into groups of bullets, each group behind a divider:
	# timing and aim, effect, the tiers, then the rules (save, what it builds) always last.
	var ruled := stats != ""
	if ruled:
		for group: Array in tip.get("blocks", []):
			_add_group(box, group)
	elif body != "":
		box.add_child(_gap(2))
		_add_text(box, body, Palette.INK, false, false)
	var tiers: Array = tip.get("tiers", [])
	var has_tier := false
	for t in tiers:
		has_tier = has_tier or String(t) != ""
	if has_tier:
		box.add_child(_separator())
		for i in tiers.size():
			if String(tiers[i]) != "":
				_add_row(box, "T%d" % (i + 1), Palette.ACCENT, String(tiers[i]), TIER_TAG_W)
	_add_group(box, tip.get("rules", []))
	for section: Dictionary in tip.get("sections", []):
		var lines: Array = section.get("lines", [])
		if lines.is_empty():
			continue
		box.add_child(_gap(2))
		var heading := String(section.get("heading", ""))
		if heading != "":
			var head := HBoxContainer.new()
			head.add_theme_constant_override("separation", 8)
			head.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var marker := ColorRect.new()
			marker.color = section.get("marker", Palette.INK_LIGHT)
			marker.custom_minimum_size = Vector2(12, 12)
			marker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
			head.add_child(marker)
			_add_text(head, heading, Palette.INK, false, false, HEADING_W)
			box.add_child(head)
		for line in lines:
			_add_text(box, "- %s" % String(line), Palette.INK, false, false)
	var footer: Array = tip.get("footer", [])
	if not footer.is_empty():
		box.add_child(_gap(2))
		for line in footer:
			_add_text(box, String(line), Palette.INK_LIGHT, false, false)
	var words: Array = tip.get("keywords", [])
	if words.is_empty():
		return card
	return _with_keywords(card, words)
## The main card with one small card per keyword stacked on its right. Both stay top-aligned.
static func _with_keywords(card: Control, words: Array) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", CARD_GAP)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", CARD_GAP)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	for word in words:
		var definition := Keywords.definition(String(word))
		if definition != "":
			column.add_child(_keyword_card(String(word), definition))
	row.add_child(column)
	return row
static func _keyword_card(word: String, definition: String) -> Control:
	var box := VBoxContainer.new()
	var card := _card(KEYWORD_WIDTH, box)
	card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_add_text(box, word.to_upper(), Palette.ACCENT, false, false, KEYWORD_TEXT_W)
	_add_text(box, definition, Palette.INK, false, false, KEYWORD_TEXT_W)
	return card
## A framed panel `width` wide with `box` inside it.
static func _card(width: float, box: VBoxContainer) -> PanelContainer:
	var card := PanelContainer.new()
	card.theme = UiTheme
	card.add_theme_stylebox_override("panel", HudStyle.frame(10.0, 8.0))
	card.custom_minimum_size = Vector2(width, 0.0)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	return card
## A divider, then one bullet row per non-empty line.
static func _add_group(parent: Control, lines: Array) -> void:
	var any := false
	for line in lines:
		any = any or String(line) != ""
	if not any:
		return
	parent.add_child(_separator())
	for line in lines:
		if String(line) != "":
			_add_row(parent, "-", Palette.INK, String(line), BULLET_TAG_W)
## A tag ("-" or "T2") in a fixed column with the text wrapping beside it, so a long line indents under itself.
static func _add_row(parent: Control, tag_text: String, tag_color: Color, text: String, tag_w: float) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := _add_text(row, tag_text, tag_color, false, false, tag_w)
	tag.size_flags_horizontal = Control.SIZE_FILL
	tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_add_text(row, text, Palette.INK, false, false, TEXT_W - tag_w - 4.0)
	parent.add_child(row)
static func _add_text(parent: Control, text: String, color: Color, centered: bool, title: bool, width: float = TEXT_W) -> Label:
	if text == "":
		return null
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(width, 0.0)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if title:
		label.theme_type_variation = &"TitleLabel"
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label
static func _divider() -> Control:
	var line := ColorRect.new()
	line.color = Palette.INK_LIGHT
	line.custom_minimum_size = Vector2(0, 2)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line
## A divider with a little air above and below it. Splits one kind of information from the next.
static func _separator() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_gap(3))
	box.add_child(_divider())
	box.add_child(_gap(3))
	return box
static func _gap(height: int) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, height)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap
```

=== ui/hud/unit_panel_3d.gd ===
```gdscript
extends Control
## Fire Emblem-style unit panel: diamond portrait, name, team tag, AP / MV, and the three vitals
## bars (HP, Magic Barrier, Armor) with the Fracture / Shred rings. The SAME panel is used for the
## current unit, the hovered unit and the attack target, player or enemy. Faked in 2D, no 3D nodes:
##   1. the flat panel lives in a SubViewport (Viewport/Flat) and is drawn normally by Controls;
##   2. Screen shows that viewport through shaders/pseudo3d_panel.gdshader, which tapers and
##      lifts one edge (pixel for pixel, no filtering);
##   3. every frame the panel is placed beside the tracked unit's sprite on screen, using the
##      stage camera. Right of the sprite for the current unit (left for hover / target); near a screen edge it stays on its side, against the edge, and moves above the sprite if it would cover it.
## Display only: it ignores the mouse. Data comes in as UnitView dictionaries.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const DiamondPortrait = preload("res://ui/hud/diamond_portrait.gd")
const StatBar = preload("res://ui/hud/stat_bar.gd")
const CircleMeter = preload("res://ui/hud/circle_meter.gd")
enum PanelSide { LEFT, RIGHT }
enum SideMode { FIXED, MAP_CENTER, OPPOSITE }
const FLAT_W := 320
## Header (72) + three bar rows + padding.
const H_BASE := 208
## Pixels the far edge rises (also the quad's headroom). Must match the shader's `lift`.
const LIFT := 16
## Gap between the sprite's edge and the panel, and the keep-clear margin at the screen edge.
const GAP := 10
const MARGIN := 8
const SIDE_HYSTERESIS := 24.0   # pixels; stops the panel flipping back and forth while the camera turns
@export var preferred_side: PanelSide = PanelSide.LEFT
## FIXED: always preferred_side.
## MAP_CENTER: side follows where the map centre is on screen, so it changes as the camera rotates.
## OPPOSITE: always the side the `opposite_of` panel is NOT on.
@export var side_mode: SideMode = SideMode.FIXED
## MAP_CENTER only. true = the panel sits on the side facing the map centre.
## false = on the outer side, over the empty space around the map, so it covers fewer tiles.
@export var toward_center := false
## true = never hop to the other side of the sprite when the preferred side is off screen (that
## is what dropped the panel into the middle of the map). The panel stays against the screen edge
## and, if that would cover the sprite, moves above it (or below when there is no room above).
@export var stay_on_side := true
## true = the parent places the panel (a container or a fixed position), it never tracks a unit.
## show_panel() just makes it visible, and the card is drawn flat (no tilt, no headroom). The battle leaves this false.
@export var docked := false
@export_range(0.0, 0.5) var taper := 0.16
## Pixels kept clear under the panel, on top of any footer (which is already part of the panel's size).
@export var extra_below := 0
@onready var _screen: TextureRect = %Screen
@onready var _viewport: SubViewport = %Viewport
@onready var _flat: PanelContainer = %Flat
@onready var _portrait: DiamondPortrait = %Portrait
@onready var _name: Label = %NameLabel
@onready var _team: Label = %TeamTag
@onready var _stats: Label = %Stats
@onready var _hp: StatBar = %HpBar
@onready var _barrier: StatBar = %BarrierBar
@onready var _armor: StatBar = %ArmorBar
@onready var _fracture: CircleMeter = %FractureMeter
@onready var _shred: CircleMeter = %ShredMeter
var _camera: Camera3D = null
var _anchor := Callable()
var _half_world := 1.0
var _active := false
var _height := H_BASE   # the card's own height
var _footer_h := 0   # transparent strip under the card, inside the same flat viewport (see set_footer)
var _far_is_right := true
var _side: PanelSide = PanelSide.LEFT
var _material: ShaderMaterial = null
var _side_applied := false
var map_center := Callable()   # () -> Vector3, world position of the map centre
var opposite_of: Control = null   # a UnitPanel3D
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = (_screen.material as ShaderMaterial).duplicate() as ShaderMaterial
	_screen.material = _material
	_screen.texture = _viewport.get_texture()
	_armor.fill_color = Palette.INK_LIGHT
	_shred.fill_color = Palette.INK_LIGHT
	_apply_height(H_BASE)
	visible = false
## Follow a point in the world (the unit's chest). `half_width_world` is half the sprite's width in
## world units; the panel keeps that far (plus GAP pixels) from the sprite.
func track(camera: Camera3D, anchor: Callable, half_width_world: float) -> void:
	_camera = camera
	_anchor = anchor
	_half_world = half_width_world
func show_panel() -> void:
	_active = true
	if docked:
		visible = true
		return
	_place()
func hide_panel() -> void:
	_active = false
	visible = false
func is_active() -> bool:
	return _active
func current_side() -> PanelSide:
	return _side
## `same_unit` = the same unit as the last view (bars slide instead of snapping).
func set_view(view: Dictionary, same_unit: bool = false) -> void:
	_portrait.set_view(view)
	_name.text = view["name"]
	_team.text = view["team"]
	_team.add_theme_color_override("font_color", view["accent"])
	if float(view["max_ap"]) > 0.0:
		_stats.text = "AP %s/%s  MV %d/%d" % [_num(view["ap"]), _num(view["max_ap"]), view["move"], view["max_move"]]
		if int(view.get("skills_max", 0)) > 0:
			_stats.text += "  SK %d/%d" % [view["skills_used"], view["skills_max"]]
	else:
		_stats.text = ""
	var accent: Color = view["accent"]
	_barrier.fill_color = accent
	_fracture.fill_color = accent
	var snap := not same_unit
	_hp.set_values(view["hp"], view["max_hp"], snap)
	_barrier.set_values(view["barrier"], view["max_barrier"], snap)
	_armor.set_values(view["armor"], view["max_armor"], snap)
	_fracture.set_value(view["fracture"], view["max_stacks"])
	_shred.set_value(view["shred"], view["max_stacks"])
## Marks what an attack would take off the bars (UnitView.forecast(): to_hp / to_barrier / to_armor). {} clears.
func set_preview(forecast: Dictionary) -> void:
	_hp.set_preview(int(forecast.get("to_hp", 0)))
	_barrier.set_preview(int(forecast.get("to_barrier", 0)))
	_armor.set_preview(int(forecast.get("to_armor", 0)))
## Hangs `node` under the card INSIDE the flat viewport, so the tilt shader bends it together with the card
## (the target panel's CONFIRM / CANCEL). `height` is the strip it needs under the card; the card keeps its own
## height. Controls in there cannot take the mouse: use to_flat() to find out what a screen point is over.
## The caller positions the node (viewport coordinates: y = H_BASE is the top of the strip).
func set_footer(node: Control, height: int) -> void:
	_footer_h = height
	node.reparent(_viewport, false)
	node.theme = _flat.theme   # the viewport breaks theme inheritance
	_apply_height(H_BASE)
## The shader's own math, run backwards: the point of the flat viewport that is drawn at `quad_pos` (relative to
## this panel's top-left). Vector2(-1, -1) when nothing of the card is drawn there.
func to_flat(quad_pos: Vector2) -> Vector2:
	var total := float(_height + _footer_h)
	var o := Vector2(floorf(quad_pos.x), floorf(quad_pos.y)) + Vector2(0.5, 0.5)
	if o.x < 0.0 or o.x >= float(FLAT_W):
		return Vector2(-1.0, -1.0)
	var t := o.x / float(FLAT_W)
	if not _far_is_right:
		t = 1.0 - t
	var k := 1.0 - _taper_now() * t
	var center_y := _lift_px() + total * 0.5 - _lift_px() * t
	var sy := total * 0.5 + (o.y - center_y) / k
	if sy < 0.0 or sy >= total:
		return Vector2(-1.0, -1.0)
	return Vector2(floorf(o.x), floorf(sy))
## Screen rectangle of the panel quad (panel plus the headroom above it).
func screen_rect() -> Rect2:
	return Rect2(position, size)
var _placed_world := Vector3.INF
var _placed_cam := Transform3D()
var _placed_vp := Vector2.ZERO
func _process(_delta: float) -> void:
	if not _active or docked:
		return
	# Re-place only when the anchor, the camera or the window changed: a still camera costs nothing.
	if _camera != null and _anchor.is_valid():
		var world: Vector3 = _anchor.call()
		var cam := _camera.global_transform
		var vp := get_viewport_rect().size
		if world == _placed_world and cam == _placed_cam and vp == _placed_vp:
			return
		_placed_world = world
		_placed_cam = cam
		_placed_vp = vp
	_place()
func _apply_height(h: int) -> void:
	_height = h
	var total := h + _footer_h
	_viewport.size = Vector2i(FLAT_W, total)
	_flat.offset_bottom = -float(_footer_h)   # the card stays h tall; the footer strip below it stays transparent
	size = Vector2(FLAT_W, total + _lift_px())
	_screen.size = size
	_material.set_shader_parameter("panel_size", Vector2(FLAT_W, total))
	_material.set_shader_parameter("lift", _lift_px())
	_material.set_shader_parameter("taper", _taper_now())
## Docked panels are flat: no rising edge, no taper.
func _lift_px() -> float:
	return 0.0 if docked else float(LIFT)
func _taper_now() -> float:
	return 0.0 if docked else taper
func _place() -> void:
	if _camera == null or not _anchor.is_valid():
		return
	var world: Vector3 = _anchor.call()
	if _camera.is_position_behind(world):
		visible = false
		return
	visible = true
	var p := _camera.unproject_position(world)
	var half := absf((_camera.unproject_position(world + _camera.global_transform.basis.x * _half_world) - p).x)
	var vp := get_viewport_rect().size
	var left_x := p.x - half - GAP - FLAT_W
	var right_x := p.x + half + GAP
	var side := _choose_side(p)
	if not stay_on_side:
		if side == PanelSide.LEFT and left_x < MARGIN:
			side = PanelSide.RIGHT
		elif side == PanelSide.RIGHT and right_x + FLAT_W > vp.x - MARGIN:
			side = PanelSide.LEFT
	var x := left_x if side == PanelSide.LEFT else right_x
	var y := p.y - (LIFT + _height * 0.5)
	x = clampf(x, MARGIN, maxf(vp.x - FLAT_W - MARGIN, MARGIN))
	# Pushed against the screen edge it may now sit on the sprite: lift it clear (the sprite is square,
	# so its half height is about its half width).
	if x < p.x + half and x + FLAT_W > p.x - half:
		var above := p.y - half - GAP - size.y
		y = above if above >= MARGIN else p.y + half + GAP
	y = clampf(y, MARGIN, maxf(vp.y - size.y - extra_below - MARGIN, MARGIN))
	position = Vector2(roundf(x), roundf(y))
	if side != _side or not _side_applied:
		_side = side
		_side_applied = true
		# The edge next to the sprite is the one that recedes.
		_far_is_right = side == PanelSide.LEFT
		_material.set_shader_parameter("far_is_right", _far_is_right)
func _choose_side(p: Vector2) -> PanelSide:
	match side_mode:
		SideMode.MAP_CENTER:
			if map_center.is_valid():
				var dx: float = _camera.unproject_position(map_center.call()).x - p.x
				if absf(dx) > SIDE_HYSTERESIS or not _side_applied:
					var centre_is_right := dx > 0.0
					if toward_center:
						return PanelSide.RIGHT if centre_is_right else PanelSide.LEFT
					return PanelSide.LEFT if centre_is_right else PanelSide.RIGHT
				return _side   # near the centre line: keep the current side
		SideMode.OPPOSITE:
			if opposite_of != null:
				return PanelSide.LEFT if opposite_of.current_side() == PanelSide.RIGHT else PanelSide.RIGHT
	return preferred_side
static func _num(v: Variant) -> String:
	return String.num(float(v), 1).trim_suffix(".0")
```

=== ui/hud/unit_panel_3d.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/hud/unit_panel_3d.gd" id="2_script"]
[ext_resource type="Shader" path="res://shaders/pseudo3d_panel.gdshader" id="3_shader"]
[ext_resource type="Script" path="res://ui/hud/diamond_portrait.gd" id="4_portrait"]
[ext_resource type="Script" path="res://ui/hud/stat_bar.gd" id="5_bar"]
[ext_resource type="Script" path="res://ui/hud/circle_meter.gd" id="6_ring"]
[sub_resource type="ShaderMaterial" id="ShaderMaterial_skew"]
shader = ExtResource("3_shader")
shader_parameter/panel_size = Vector2(320, 208)
shader_parameter/lift = 16.0
shader_parameter/taper = 0.16
shader_parameter/far_is_right = true
[node name="UnitPanel3D" type="Control"]
layout_mode = 3
anchors_preset = 0
mouse_filter = 2
script = ExtResource("2_script")
[node name="Screen" type="TextureRect" parent="."]
unique_name_in_owner = true
texture_filter = 1
material = SubResource("ShaderMaterial_skew")
layout_mode = 0
mouse_filter = 2
expand_mode = 1
[node name="Viewport" type="SubViewport" parent="."]
unique_name_in_owner = true
transparent_bg = true
gui_disable_input = true
canvas_item_default_texture_filter = 0
size = Vector2i(320, 208)
render_target_update_mode = 3
[node name="Flat" type="PanelContainer" parent="Viewport"]
unique_name_in_owner = true
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
theme = ExtResource("1_theme")
[node name="Rows" type="VBoxContainer" parent="Viewport/Flat"]
layout_mode = 2
mouse_filter = 2
[node name="Header" type="HBoxContainer" parent="Viewport/Flat/Rows"]
layout_mode = 2
mouse_filter = 2
[node name="Portrait" type="Control" parent="Viewport/Flat/Rows/Header"]
unique_name_in_owner = true
custom_minimum_size = Vector2(72, 72)
layout_mode = 2
mouse_filter = 2
script = ExtResource("4_portrait")
[node name="Info" type="VBoxContainer" parent="Viewport/Flat/Rows/Header"]
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 4
mouse_filter = 2
[node name="NameLabel" type="Label" parent="Viewport/Flat/Rows/Header/Info"]
unique_name_in_owner = true
layout_mode = 2
theme_type_variation = &"TitleLabel"
text = "Name"
clip_text = true
[node name="TeamTag" type="Label" parent="Viewport/Flat/Rows/Header/Info"]
unique_name_in_owner = true
layout_mode = 2
text = "PLAYER"
[node name="Stats" type="Label" parent="Viewport/Flat/Rows/Header/Info"]
unique_name_in_owner = true
layout_mode = 2
text = "AP 0/8  MV 0/0"
clip_text = true
[node name="Bars" type="VBoxContainer" parent="Viewport/Flat/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
[node name="HpRow" type="HBoxContainer" parent="Viewport/Flat/Rows/Bars"]
layout_mode = 2
mouse_filter = 2
[node name="RingGap" type="Control" parent="Viewport/Flat/Rows/Bars/HpRow"]
custom_minimum_size = Vector2(40, 0)
layout_mode = 2
mouse_filter = 2
[node name="HpBar" type="Control" parent="Viewport/Flat/Rows/Bars/HpRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
script = ExtResource("5_bar")
caption = "HP"
[node name="BarrierRow" type="HBoxContainer" parent="Viewport/Flat/Rows/Bars"]
layout_mode = 2
mouse_filter = 2
[node name="FractureMeter" type="Control" parent="Viewport/Flat/Rows/Bars/BarrierRow"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
script = ExtResource("6_ring")
[node name="BarrierBar" type="Control" parent="Viewport/Flat/Rows/Bars/BarrierRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
script = ExtResource("5_bar")
caption = "BARRIER"
segments = 10
[node name="ArmorRow" type="HBoxContainer" parent="Viewport/Flat/Rows/Bars"]
layout_mode = 2
mouse_filter = 2
[node name="ShredMeter" type="Control" parent="Viewport/Flat/Rows/Bars/ArmorRow"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
script = ExtResource("6_ring")
[node name="ArmorBar" type="Control" parent="Viewport/Flat/Rows/Bars/ArmorRow"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
script = ExtResource("5_bar")
caption = "ARMOR"
segments = 10
```

=== ui/hud/unit_view.gd ===
```gdscript
extends RefCounted
## THE connection point between your unit data and the new HUD.
##
## Every HUD widget (unit panel, hover preview, target panel, action menu) renders plain
## Dictionaries and never sees a Unit. To feed the HUD from different data, change only this file.
## Field mapping, all read from scripts/battle/unit.gd:
##   hp / max_hp                      -> unit.hp / unit.max_hp
##   barrier / max_barrier (Magic Barrier) -> unit.magic_barrier / unit.max_magic_barrier
##   armor / max_armor                -> unit.physical_armor / unit.max_physical_armor
##   fracture (0-7, counters Magic Barrier) -> unit.fracture_stacks
##   shred (0-7, counters Armor)        -> unit.armor_shred_stacks
##   ap / move                        -> unit.ap, unit.movement (and max_ap, move_range)
const Ability = preload("res://scripts/battle/ability.gd")
const AbilityText = preload("res://ui/ability_text.gd")
const AttackForecast = preload("res://ui/attack_forecast.gd")
const SideTint = preload("res://ui/side_tint.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const UnitSprites = preload("res://scripts/battle/unit_sprites.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
## Everything the unit panel, hover preview and target panel draw.
static func build(u: Unit) -> Dictionary:
	var view := {
		"name": u.unit_name,
		"team": SideTint.side_name(u.side).to_upper(),
		"accent": SideTint.color_for(u.side),
		"letter": u.unit_name.substr(0, 1).to_upper(),
		"hp": u.hp, "max_hp": u.max_hp,
		"barrier": u.magic_barrier, "max_barrier": u.max_magic_barrier,
		"armor": u.physical_armor, "max_armor": u.max_physical_armor,
		"fracture": u.fracture_stacks,
		"shred": u.armor_shred_stacks,
		"max_stacks": Tuning.MAX_STACKS,
		"ap": u.ap, "max_ap": u.max_ap,
		"move": u.movement, "max_move": u.move_range,
		"skills_used": u.skill_slots_used(), "skills_max": u.skill_slots,
		"sprite_tex": null,
		"sprite_rect": Rect2(),
	}
	# Same lookup stage_3d.gd uses to pick the unit's sprite block.
	var file_name := u.data.resource_path.get_file().get_basename()
	var tex := UnitSprites.sheet_for(file_name)
	if tex != null:
		view["sprite_tex"] = tex
		view["sprite_rect"] = UnitSprites.frame_rect(file_name, UnitSprites.Row.FRONT, UnitSprites.IDLE_FRAME)
	return view
## Stand-in for an area / tile-locked cast aimed at a tile with no unit on it.
static func tile(cell: Vector2i, accent: Color) -> Dictionary:
	return {
		"name": "TILE %d,%d" % [cell.x, cell.y], "team": "AREA", "accent": accent, "letter": "+",
		"hp": 0, "max_hp": 0, "barrier": 0, "max_barrier": 0, "armor": 0, "max_armor": 0,
		"fracture": 0, "shred": 0, "max_stacks": Tuning.MAX_STACKS,
		"ap": 0.0, "max_ap": 0.0, "move": 0, "max_move": 0, "skills_used": 0, "skills_max": 0, "sprite_tex": null, "sprite_rect": Rect2(),
	}
## Action-menu rows, in the unit's own ability order. `id` is the index into unit.abilities
## (Ability has no id field, so the index is the action_id; see BattleUI.action_chosen).
static func actions(u: Unit, can_act: bool) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for i in u.abilities.size():
		var a: Ability = u.abilities[i]
		rows.append({
			"id": i,
			"name": a.display_name,
			"cost": "%s AP" % AbilityText.ap_str(a.ap_cost_for_tier(1)),
			"usable": can_act and u.can_use(a),
			"cooldown": u.cooldown_left(a),
			"spell": AbilityText.is_spell(a),
			"detail": AbilityText.brief(a),
		})
	return rows
## Short text for a slot that has no icon: "MH" for an empty Main Hand.
const SLOT_SHORT := {
	Equipment.Slot.HEAD: "HD", Equipment.Slot.TORSO: "TR", Equipment.Slot.LEGS: "LG", Equipment.Slot.BRACE: "BR",
	Equipment.Slot.MAIN_HAND: "MH", Equipment.Slot.OFF_HAND: "OH",
	Equipment.Slot.RING_1: "R1", Equipment.Slot.RING_2: "R2", Equipment.Slot.AMULET: "AM",
}
## Everything the bottom hotbar draws for the current unit. Plain data, no Unit inside:
##   hands           main hand + off hand cells (big slots)
##   weapon_actions  abilities granted by worn weapons, in the unit's own order
##   spells          every other ability
##   armor           head / torso / legs / brace cells
##   jewelry         ring 1 / ring 2 / amulet cells
##   move, max_move  the movement bar
## An ability row: id (index into unit.abilities), name, short, cost, usable, icon, tip (tooltip data).
## A gear cell: slot, has_item, locked, short, icon, tip.
static func hotbar(u: Unit, can_act: bool) -> Dictionary:
	var granted := u.equipment.granted_abilities()
	var weapon_rows: Array[Dictionary] = []
	var spell_rows: Array[Dictionary] = []
	for i in u.abilities.size():
		var a: Ability = u.abilities[i]
		var row := _ability_row(u, a, i, can_act)
		if granted.has(a):
			weapon_rows.append(row)
		else:
			spell_rows.append(row)
	var hands: Array[Dictionary] = []
	for slot in [Equipment.Slot.MAIN_HAND, Equipment.Slot.OFF_HAND]:
		hands.append(_gear_cell(u, slot))
	var armor: Array[Dictionary] = []
	for slot in [Equipment.Slot.HEAD, Equipment.Slot.TORSO, Equipment.Slot.LEGS, Equipment.Slot.BRACE]:
		armor.append(_gear_cell(u, slot))
	var jewelry: Array[Dictionary] = []
	for slot in [Equipment.Slot.RING_1, Equipment.Slot.RING_2, Equipment.Slot.AMULET]:
		jewelry.append(_gear_cell(u, slot))
	return {
		"hands": hands, "weapon_actions": weapon_rows, "spells": spell_rows,
		"armor": armor, "jewelry": jewelry,
		"move": u.movement, "max_move": u.move_range,
		"ap": u.ap, "max_ap": u.max_ap,
		"skills_used": u.skill_slots_used(), "skills_max": u.skill_slots,
	}
static func _ability_row(u: Unit, a: Ability, index: int, can_act: bool) -> Dictionary:
	var icon: Texture2D = null
	for slot in Equipment.ALL_SLOTS:
		var worn: Item = u.equipment.get_item(slot)
		if worn != null and worn.ability == a:
			icon = worn.icon
			break
	# AP cost of each tier the ability has (index 0 = Base). A plain attack has just one entry.
	var tier_costs: Array[float] = []
	for t in range(1, AbilityText.tier_count(a) + 1):
		tier_costs.append(a.ap_cost_for_tier(t))
	return {
		"id": index,
		"name": a.display_name,
		"short": _initials(a.display_name),
		"cost": AbilityText.ap_str(a.ap_cost_for_tier(1)),
		"ap_cost": a.ap_cost_for_tier(1),
		"tier_costs": tier_costs,
		"usable": can_act and u.can_use(a),
		"cooldown": u.cooldown_left(a),
		"icon": icon,
		"tip": AbilityText.tooltip(u, a, can_act),
	}
static func _gear_cell(u: Unit, slot: int) -> Dictionary:
	var item: Item = u.equipment.get_item(slot)
	var locked := u.equipment.is_locked(slot)
	return {
		"slot": slot,
		"has_item": item != null,
		"locked": locked,
		"short": item.display_name.substr(0, 2).to_upper() if item != null else SLOT_SHORT[slot],
		"icon": item.icon if item != null else null,
		"tip": _gear_tip(slot, item, locked),
	}
static func _gear_tip(slot: int, item: Item, locked: bool) -> Dictionary:
	var label := Equipment.slot_label(slot)
	if item == null:
		return {
			"title": label,
			"subtitle": "LOCKED" if locked else "EMPTY",
			"body": "A two-handed weapon is using both hands." if locked else "Nothing is worn here. Click to open the equipment window.",
		}
	var sections: Array[Dictionary] = []
	if item.defense_summary() != "":
		sections.append({"heading": "PROPERTIES", "marker": Palette.INK_LIGHT, "lines": [item.defense_summary()]})
	if item.requirement_summary() != "":
		sections.append({"heading": "REQUIRES", "marker": Palette.INK_LIGHT, "lines": [item.requirement_summary()]})
	if item.ability != null:
		sections.append({"heading": "GRANTS", "marker": Palette.ACCENT,
			"lines": ["%s (%s AP)" % [item.ability.display_name, AbilityText.ap_str(item.ability.ap_cost)]]})
	return {
		"title": item.display_name,
		"subtitle": item.kind_label().to_upper(),
		"rank": label.to_upper(),
		"body": item.description,
		"sections": sections,
	}
## "Fire Bolt" -> "FB", "Longsword" -> "LO".
static func _initials(text: String) -> String:
	var words := text.strip_edges().split(" ", false)
	if words.size() >= 2:
		return (words[0].substr(0, 1) + words[1].substr(0, 1)).to_upper()
	return text.substr(0, 2).to_upper()
## Attack preview for the target panel. `row` is an AttackForecast.build() dictionary (plus an
## optional "scale" for spell echoes). Display only: the soak order mirrors Unit.take_damage
## (resistance if enabled, then the matching ablative pool, the rest hits HP) on the AVERAGE roll.
static func forecast(row: Dictionary, ability: Ability, tier: int, extra_targets: int, foot: String) -> Dictionary:
	var defender: Unit = row["defender"]
	var dice := _dice(ability.damage_dice)
	var scale: float = float(row.get("scale", 1.0))
	var attacker: Unit = row.get("attacker")
	var bonus := ability.damage_bonus + Rules.scaling_bonus(attacker, ability)
	var lo := roundi(maxi(dice.x + bonus, 0) * scale)
	var hi := roundi(maxi(dice.x * dice.y + bonus, 0) * scale)
	var avg: int = int(row["dmg"])
	var core := _core_damage(defender, ability, avg, attacker)
	var split := _soak(defender, ability, avg, attacker)
	return {
		"ability": ability.display_name,
		"tier": tier,
		"tiered": AbilityText.tier_count(ability) > 1,
		"chance_label": String(row["chance_label"]).to_upper(),
		"hit": int(row["hit"]),
		"crit": int(row["crit"]),
		"dmg_min": lo, "dmg_max": hi,
		"hp_now": defender.hp,
		"hp_after": maxi(defender.hp - core, 0),
		# What the average roll takes off each bar (armor / barrier first, the rest hits HP).
		"to_armor": split["armor"], "to_barrier": split["barrier"], "to_hp": mini(split["hp"], defender.hp),
		"extra_targets": extra_targets,
		"foot": foot,
		# Charged casts commit to a tile or to the unit standing on it; the box shows the Tile / Unit buttons and the lock line.
		"lockable": ability.is_charged(), "lock_ticks": ability.charge_ticks(),
	}
## Forecast for a cast aimed at a tile with nobody on it (charged / area spells).
static func forecast_empty(ability: Ability, tier: int, foot: String) -> Dictionary:
	var dice := _dice(ability.damage_dice)
	return {
		"ability": ability.display_name, "tier": tier, "tiered": AbilityText.tier_count(ability) > 1, "chance_label": "HIT", "hit": -1, "crit": -1,
		"dmg_min": maxi(dice.x + ability.damage_bonus, 0), "dmg_max": maxi(dice.x * dice.y + ability.damage_bonus, 0),
		"hp_now": 0, "hp_after": 0, "to_armor": 0, "to_barrier": 0, "to_hp": 0, "extra_targets": 0, "foot": foot,
		"lockable": ability.is_charged(), "lock_ticks": ability.charge_ticks(),
	}
## What the forecast box shows the moment an ability is SELECTED, before any target is picked: its name, its tier
## (tiered spells only) and the damage range. `aim` tells the box to hide the hit / HP numbers and ask for a target.
static func aim_forecast(ability: Ability, tier: int) -> Dictionary:
	var fc := forecast_empty(ability, tier, "PICK A TARGET")
	fc["aim"] = true
	return fc
static func _dice(text: String) -> Vector2i:
	if text == "":
		return Vector2i.ZERO
	var parts := text.to_lower().split("d")
	return Vector2i(parts[0].to_int(), parts[1].to_int())
## How `amount` splits across the defender's bars (mirrors Unit.take_damage): {armor, barrier, hp}.
static func _soak(defender: Unit, ability: Ability, amount: int, attacker: Unit = null) -> Dictionary:
	var physical := ability.damage_type == Ability.DamageType.PHYSICAL
	var dealt := amount
	if Tuning.APPLY_RESISTANCE_IN_TAKE_DAMAGE:
		var resistance := defender.physical_resistance if physical else defender.magic_resistance
		dealt = maxi(roundi(amount * (1.0 - resistance)), 0)
	var defense := defender.physical_armor if physical else defender.magic_barrier
	var absorbed := mini(dealt - defender.pierced_amount(attacker, dealt, ability.damage_type), defense)
	return {
		"armor": absorbed if physical else 0,
		"barrier": 0 if physical else absorbed,
		"hp": dealt - absorbed,
	}
static func _core_damage(defender: Unit, ability: Ability, amount: int, attacker: Unit = null) -> int:
	var physical := ability.damage_type == Ability.DamageType.PHYSICAL
	var dealt := amount
	if Tuning.APPLY_RESISTANCE_IN_TAKE_DAMAGE:
		var resistance := defender.physical_resistance if physical else defender.magic_resistance
		dealt = maxi(roundi(amount * (1.0 - resistance)), 0)
	var defense := defender.physical_armor if physical else defender.magic_barrier
	return dealt - mini(dealt - defender.pierced_amount(attacker, dealt, ability.damage_type), defense)
```

=== ui/inspect_panel.gd ===
```gdscript
class_name InspectPanel
extends ActiveUnitPanel
## Bottom-right hover info, a fixed-size box that is always on screen:
##   unit under the cursor -> laid out exactly like the current-unit panel
##   empty tile            -> the tile's description
##   nothing hovered       -> a short placeholder
## Display only: the whole subtree ignores the mouse so map hover keeps working underneath.
@onready var _unit_view: Control = $Rows
@onready var _tile_view: Control = %TileView
@onready var _tile_title: Label = %TileTitle
@onready var _tile_info: Label = %TileInfo
func _ready() -> void:
	super._ready()
	clear()
func show_hover(unit: Unit) -> void:
	_unit_view.visible = true
	_tile_view.visible = false
	update_unit(unit)
## tile_lines are written by battle_view (they need the grid).
func show_tile(title: String, tile_lines: Array[String]) -> void:
	_show_text(title, "\n".join(tile_lines))
func clear() -> void:
	_show_text("Hover", "Hover a unit or a tile to see its details.")
func _show_text(title: String, body: String) -> void:
	visible = true
	_unit_view.visible = false
	_tile_view.visible = true
	_tile_title.text = title
	_tile_info.text = body
```

=== ui/inspect_panel.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/inspect_panel.gd" id="2_script"]
[ext_resource type="PackedScene" path="res://ui/unit_portrait.tscn" id="3_portrait"]
[ext_resource type="Script" path="res://ui/vitals_bar.gd" id="9_vitals"]
[node name="InspectPanel" type="PanelContainer"]
custom_minimum_size = Vector2(380, 272)
mouse_filter = 2
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Rows" type="VBoxContainer" parent="."]
layout_mode = 2
mouse_filter = 2
[node name="Header" type="HBoxContainer" parent="Rows"]
layout_mode = 2
mouse_filter = 2
[node name="Portrait" parent="Rows/Header" instance=ExtResource("3_portrait")]
unique_name_in_owner = true
custom_minimum_size = Vector2(64, 64)
layout_mode = 2
[node name="Info" type="VBoxContainer" parent="Rows/Header"]
layout_mode = 2
size_flags_vertical = 4
mouse_filter = 2
[node name="NameLabel" type="Label" parent="Rows/Header/Info"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Name"
[node name="SideTag" type="Label" parent="Rows/Header/Info"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "PLAYER"
[node name="Vitals" type="Control" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
script = ExtResource("9_vitals")
[node name="Pips" type="HBoxContainer" parent="Rows"]
layout_mode = 2
mouse_filter = 2
[node name="Ap" type="Label" parent="Rows/Pips"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "AP 0 / 7"
[node name="Move" type="Label" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "Move 0 / 0"
[node name="Costs" type="Label" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "Cost 1 / 2.5 / 4.5 AP  |  +2 per turn"
[node name="TileView" type="VBoxContainer" parent="."]
unique_name_in_owner = true
visible = false
layout_mode = 2
mouse_filter = 2
[node name="TileTitle" type="Label" parent="TileView"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Hover"
[node name="Scroll" type="ScrollContainer" parent="TileView"]
layout_mode = 2
size_flags_vertical = 3
mouse_filter = 2
horizontal_scroll_mode = 0
[node name="TileInfo" type="Label" parent="TileView/Scroll"]
unique_name_in_owner = true
custom_minimum_size = Vector2(340, 0)
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
autowrap_mode = 3
```

=== ui/inventory_dock.gd ===
```gdscript
class_name InventoryDock
extends PanelContainer
## Docked inventory: the current unit's paper doll plus the party bag, in a fixed-size box that
## scrolls. Same rules as the equipment window (it edits Equipment and the shared bag array),
## shown right on the HUD. Read-only when the unit is not yours or it is not your turn.
signal equipment_changed(unit: Unit)
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const PaperDollScript = preload("res://ui/paper_doll.gd")
const Unit = preload("res://scripts/battle/unit.gd")
@onready var _status: Label = %Status
@onready var _doll: PaperDollScript = %PaperDoll
@onready var _bag_title: Label = %BagTitle
@onready var _bag_list: VBoxContainer = %BagList
var _unit: Unit = null
var _bag: Array = []
var _editable: bool = false
func _ready() -> void:
	# The dock is narrow: the doll's big portrait is dropped, only the slot columns stay.
	(_doll.get_node("%Portrait") as Control).visible = false
	_doll.equip_attempted.connect(_on_equip_attempted)
	_doll.unequipped.connect(_on_unequipped)
## Call whenever the unit, the bag or the editable state may have changed.
func show_unit(unit: Unit, bag: Array, editable: bool) -> void:
	_unit = unit
	_bag = bag
	_editable = editable and unit != null
	visible = unit != null
	if unit == null:
		_doll.bind(null)
		return
	_doll.bind(unit.equipment)
	_doll.set_unit(unit)
	_doll.set_read_only(not _editable)
	_bag_title.visible = _editable
	_bag_list.visible = _editable
	if not _editable:
		_status.text = "Gear can be changed on your turn."
	elif _status.text == "" or _status.text.begins_with("Gear can"):
		_status.text = "Click a bag item to equip it, or drag it onto a slot. Right-click a slot to unequip."
	_rebuild_bag()
func _rebuild_bag() -> void:
	for child in _bag_list.get_children():
		_bag_list.remove_child(child)
		child.queue_free()
	if not _editable:
		return
	if _bag.is_empty():
		var empty := Label.new()
		empty.text = "The bag is empty."
		_bag_list.add_child(empty)
		return
	for item: Item in _bag:
		var button := Button.new()
		button.text = "%s  (%s)" % [item.display_name, item.kind_label()]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.tooltip_text = item.description
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_doll.equip.bind(item))
		button.set_drag_forwarding(_drag_item.bind(item, button), Callable(), Callable())
		_bag_list.add_child(button)
func _drag_item(_at_position: Vector2, item: Item, source: Control) -> Variant:
	var preview := Label.new()
	preview.text = item.display_name
	source.set_drag_preview(preview)
	return {"item": item}
func _on_equip_attempted(item: Item, result) -> void:
	if not result.ok:
		_status.text = "Can't equip %s: %s" % [item.display_name, result.reason]
		return
	_bag.erase(item)
	var names: Array[String] = []
	for d: Item in result.displaced:
		_bag.append(d)
		names.append(d.display_name)
	var text := "%s -> %s." % [item.display_name, Equipment.slot_label(result.slot)]
	if not names.is_empty():
		text += " Back to bag: %s." % ", ".join(names)
	_status.text = text
	_after_change()
func _on_unequipped(item: Item, slot: int) -> void:
	_bag.append(item)
	_status.text = "%s removed from %s." % [item.display_name, Equipment.slot_label(slot)]
	_after_change()
func _after_change() -> void:
	_rebuild_bag()
	equipment_changed.emit(_unit)
```

=== ui/inventory_dock.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/inventory_dock.gd" id="2_script"]
[ext_resource type="PackedScene" path="res://ui/paper_doll.tscn" id="3_doll"]
[node name="InventoryDock" type="PanelContainer"]
custom_minimum_size = Vector2(340, 200)
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Scroll" type="ScrollContainer" parent="."]
custom_minimum_size = Vector2(320, 184)
layout_mode = 2
size_flags_vertical = 3
[node name="Rows" type="VBoxContainer" parent="Scroll"]
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
[node name="Status" type="Label" parent="Scroll/Rows"]
unique_name_in_owner = true
custom_minimum_size = Vector2(300, 0)
layout_mode = 2
mouse_filter = 2
autowrap_mode = 3
[node name="PaperDoll" parent="Scroll/Rows" instance=ExtResource("3_doll")]
unique_name_in_owner = true
layout_mode = 2
[node name="BagTitle" type="Label" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Bag"
[node name="BagList" type="VBoxContainer" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
```

=== ui/item_button.gd ===
```gdscript
extends Button
## A bag row: just the item name. Kind (one-handed, ring, ...), properties and the ability it grants
## are in the hover tooltip card, the same card style the hotbar's gear slots use.
const AbilityText = preload("res://ui/ability_text.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
var _tip := {}
func setup(item: Item) -> void:
	text = item.display_name
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	_tip = tip_for(item)
	tooltip_text = item.display_name
static func tip_for(item: Item) -> Dictionary:
	var sections: Array[Dictionary] = []
	if item.defense_summary() != "":
		sections.append({"heading": "PROPERTIES", "marker": Palette.INK_LIGHT, "lines": [item.defense_summary()]})
	if item.requirement_summary() != "":
		sections.append({"heading": "REQUIRES", "marker": Palette.INK_LIGHT, "lines": [item.requirement_summary()]})
	if item.ability != null:
		sections.append({"heading": "GRANTS", "marker": Palette.ACCENT,
			"lines": ["%s (%s AP)" % [item.ability.display_name, AbilityText.ap_str(item.ability.ap_cost)]]})
	return {
		"title": item.display_name,
		"subtitle": item.kind_label().to_upper(),
		"body": item.description,
		"sections": sections,
	}
func _make_custom_tooltip(_for_text: String) -> Object:
	return TooltipCard.build(_tip)
```

=== ui/paper_doll.gd ===
```gdscript
extends PanelContainer
## Paper-doll equipment panel, laid out like Diablo 2's: a tall Main Hand slot on the left and a tall Off Hand slot
## on the right, Head over Torso in the middle with the Amulet beside the head and a vertical Ring pair right of the
## torso, and a bottom row of Brace (the gloves spot), four Consumable slots under the torso, and Legs (the boots
## spot). LAYOUT holds every slot's rectangle in pixels.
## Slots are 44 px cells with 16 px gutters; a worn item fills its slot (see equipment_slot.gd), same rule everywhere.
##
## Owns no rules. Clicks and drops become Equipment.try_equip / unequip calls, and the cells
## redraw from Equipment.slot_changed. Displaced items are reported, never kept: the owner of
## the bag listens to equip_attempted / unequipped and files them.
##
## Left-click a ring slot to select it: when both rings are full, the next ring replaces it.
## Right-click any slot to unequip. Drop {"item": Item} on a slot to equip.
signal equip_attempted(item: Item, result)
signal unequipped(item: Item, slot: int)
## A right-click unequip was refused (unequip_gate gave a reason).
signal unequip_blocked(reason: String)
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const SlotScene = preload("res://ui/equipment_slot.tscn")
const SlotView = preload("res://ui/equipment_slot.gd")
const Unit = preload("res://scripts/battle/unit.gd")
## Slot -> Rect2(x, y, w, h) inside the 396 x 332 doll area. Built from the bag's 44 px cell: 2 cells wide for
## the big slots, 16 px between groups, 4 px inside one. Columns, left to right: Main Hand (0), Rings (104),
## Head + Torso (152), Amulet (248), Off Hand (308). The consumable row spans Rings..Amulet under the Torso.
const LAYOUT := {
	Equipment.Slot.MAIN_HAND: Rect2(0, 0, 88, 228),
	Equipment.Slot.RING_1: Rect2(244, 96, 44, 44),
	Equipment.Slot.RING_2: Rect2(244, 144, 44, 44),
	Equipment.Slot.HEAD: Rect2(152, 0, 88, 88),
	Equipment.Slot.TORSO: Rect2(152, 96, 88, 132),
	Equipment.Slot.AMULET: Rect2(244, 44, 44, 44),
	Equipment.Slot.OFF_HAND: Rect2(308, 0, 88, 228),
	Equipment.Slot.BRACE: Rect2(0, 244, 88, 88),
	Equipment.Slot.CONSUMABLE_1: Rect2(104, 266, 44, 44),
	Equipment.Slot.CONSUMABLE_2: Rect2(152, 266, 44, 44),
	Equipment.Slot.CONSUMABLE_3: Rect2(200, 266, 44, 44),
	Equipment.Slot.CONSUMABLE_4: Rect2(248, 266, 44, 44),
	Equipment.Slot.LEGS: Rect2(308, 244, 88, 88),
}
@onready var _doll: Control = %Doll
var _equipment: Equipment = null
var _views: Dictionary = {}  # Slot -> SlotView
var _selected_ring: int = Equipment.Slot.RING_1
var _read_only: bool = false
## (item, target_slot, selected_ring) -> String. Set by the owner of the bag: "" = go ahead, otherwise why not
## (for example no bag room for what would come off). A refusal is reported through equip_attempted.
var equip_gate: Callable = Callable()
## (item) -> String. Same idea for taking an item off with a right-click.
var unequip_gate: Callable = Callable()
func _ready() -> void:
	for s in Equipment.ALL_SLOTS:
		_add_slot(s)
	_refresh_all()
## Show this unit's equipment. Safe to call before the panel is in the tree.
func bind(equipment: Equipment) -> void:
	if _equipment != null:
		_equipment.slot_changed.disconnect(_refresh_slot)
	_equipment = equipment
	if _equipment != null:
		_equipment.slot_changed.connect(_refresh_slot)
	_refresh_all()
## Preview mode: slots show gear but ignore clicks and drops (used for enemy units).
func set_read_only(value: bool) -> void:
	_read_only = value
	_refresh_all()
## Equip as if the player dropped `item` on target_slot (NONE = double-click: let the rules pick).
func equip(item: Item, target_slot: int = Equipment.Slot.NONE) -> void:
	if _equipment == null or _read_only:
		return
	if equip_gate.is_valid():
		var why: String = equip_gate.call(item, target_slot, _selected_ring)
		if why != "":
			var refused := Equipment.Result.new()
			refused.reason = why
			equip_attempted.emit(item, refused)
			return
	var result: Equipment.Result = _equipment.try_equip(item, target_slot, _selected_ring)
	# The next ring replaces the one just filled only if the player re-selects; follow the new ring.
	if result.ok and Equipment.is_ring_slot(result.slot):
		_set_selected_ring(result.slot)
	equip_attempted.emit(item, result)
func _add_slot(slot: int) -> void:
	var view: SlotView = SlotScene.instantiate()
	_doll.add_child(view)
	var rect: Rect2 = LAYOUT[slot]
	view.custom_minimum_size = Vector2.ZERO
	view.position = rect.position
	view.size = rect.size
	view.compact = rect.size.x < 60.0
	view.set_slot(slot)
	view.can_accept = _can_accept
	view.can_drag = func() -> bool: return not _read_only
	view.clicked.connect(_on_slot_clicked)
	view.item_dropped.connect(_on_item_dropped)
	_views[slot] = view
func _can_accept(item: Item, slot: int) -> bool:
	return not _read_only and _equipment != null and _equipment.can_equip(item, slot)
func _on_slot_clicked(slot: int, button: int) -> void:
	if _read_only:
		return
	if button == MOUSE_BUTTON_LEFT:
		if Equipment.is_ring_slot(slot):
			_set_selected_ring(slot)
	elif button == MOUSE_BUTTON_RIGHT and _equipment != null:
		var worn: Item = _equipment.get_item(slot)
		if worn == null:
			return
		if unequip_gate.is_valid():
			var why: String = unequip_gate.call(worn)
			if why != "":
				unequip_blocked.emit(why)
				return
		var item: Item = _equipment.unequip(slot)
		if item != null:
			unequipped.emit(item, slot)
func _on_item_dropped(slot: int, item: Item) -> void:
	equip(item, slot)
func _set_selected_ring(slot: int) -> void:
	var old := _selected_ring
	_selected_ring = slot
	_refresh_slot(old)
	_refresh_slot(slot)
func _refresh_all() -> void:
	for s in _views:
		_refresh_slot(s)
func _refresh_slot(slot: int) -> void:
	var view: SlotView = _views.get(slot)
	if view == null:
		return
	var item: Item = null
	var locked := false
	if _equipment != null:
		item = _equipment.get_item(slot)
		locked = _equipment.is_locked(slot)
	view.show_contents(item, locked)
	view.set_selected(slot == _selected_ring and not _read_only)
```

=== ui/paper_doll.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/paper_doll.gd" id="2_script"]
[node name="PaperDoll" type="PanelContainer"]
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Rows" type="VBoxContainer" parent="."]
theme_override_constants/separation = 14
layout_mode = 2
mouse_filter = 2
[node name="Title" type="Label" parent="Rows"]
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Equipment"
[node name="Doll" type="Control" parent="Rows"]
unique_name_in_owner = true
custom_minimum_size = Vector2(396, 332)
layout_mode = 2
size_flags_horizontal = 4
mouse_filter = 2
```

=== ui/reaction_prompt.gd ===
```gdscript
class_name ReactionPrompt
extends Control
## Centered modal asking whether to take an opportunity attack. The full-screen root stops the
## mouse, so the map cannot be clicked while a decision is pending.
signal answered(take_it: bool)
const Unit = preload("res://scripts/battle/unit.gd")
@onready var _message: Label = %Message
@onready var _yes: Button = %Yes
@onready var _no: Button = %No
func _ready() -> void:
	_yes.pressed.connect(_answer.bind(true))
	_no.pressed.connect(_answer.bind(false))
func open(reactor: Unit, mover: Unit) -> void:
	_message.text = "%s may make an opportunity attack on %s." % [reactor.unit_name, mover.unit_name]
	visible = true
func close() -> void:
	visible = false
func _answer(take_it: bool) -> void:
	visible = false
	answered.emit(take_it)
```

=== ui/reaction_prompt.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/reaction_prompt.gd" id="2_script"]
[node name="ReactionPrompt" type="Control"]
visible = false
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Center" type="CenterContainer" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
[node name="Panel" type="PanelContainer" parent="Center"]
custom_minimum_size = Vector2(440, 0)
layout_mode = 2
mouse_filter = 0
[node name="Rows" type="VBoxContainer" parent="Center/Panel"]
layout_mode = 2
mouse_filter = 2
[node name="Title" type="Label" parent="Center/Panel/Rows"]
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Reaction"
[node name="Message" type="Label" parent="Center/Panel/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "Opportunity attack?"
autowrap_mode = 3
[node name="Buttons" type="HBoxContainer" parent="Center/Panel/Rows"]
layout_mode = 2
mouse_filter = 2
[node name="Yes" type="Button" parent="Center/Panel/Rows/Buttons"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
text = "Yes, attack"
[node name="No" type="Button" parent="Center/Panel/Rows/Buttons"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
focus_mode = 0
text = "No"
```

=== ui/side_tint.gd ===
```gdscript
extends RefCounted
## Which side a unit is on, in HUD terms. Colours come from the GBC palette; sides are also told
## apart by a two-tone swap (dark tile / light tile) wherever a portrait is drawn.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const PLAYER := Palette.ACCENT
const ENEMY := Palette.HP_RED
## Portrait backdrop when no unit is shown.
const NEUTRAL := Palette.BG
## Full-screen backdrop behind modal windows.
const DIM := Color(Palette.INK, 0.5)
static func color_for(side: int) -> Color:
	return PLAYER if side == Unit.Side.PLAYER else ENEMY
static func side_name(side: int) -> String:
	return "Player" if side == Unit.Side.PLAYER else "Enemy"
```

=== ui/stat_header.gd ===
```gdscript
extends Label
## A stat header cell (STR, AC, ...) that shows a TooltipCard when hovered.
## Set `tip` to the data StatTooltip.tip() returns. Godot only asks for a custom tooltip when tooltip_text is
## not empty, so the owner gives it the stat's name as a fallback (shown as plain text while `tip` is empty).
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
var tip: Dictionary = {}
func _make_custom_tooltip(_for_text: String) -> Object:
	if tip.is_empty():
		return null
	return TooltipCard.build(tip)
```

=== ui/stat_tooltip.gd ===
```gdscript
extends RefCounted
## Builds the hover tooltip for a stat header as plain data. TooltipCard.build() (ui/hud/tooltip_card.gd) draws it.
## Keys: the five ability mods (STR DEX CON INT WIS) and the sheet stats (AC PROF SPD MOVE JUMP CT).
##
## The numbers come from the unit, so each line says what the stat does for THIS unit right now. Pass no unit
## to get the rules alone, with no live values. Rates and caps come from combat_tuning.gd, so retuning the
## game updates the text on its own.
const Ability = preload("res://scripts/battle/ability.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const STATS := {
	"STR": Ability.Stat.STR, "DEX": Ability.Stat.DEX, "CON": Ability.Stat.CON,
	"INT": Ability.Stat.INT, "WIS": Ability.Stat.WIS,
}
const NAMES := {
	"STR": "Strength", "DEX": "Dexterity", "CON": "Constitution", "INT": "Intelligence", "WIS": "Wisdom",
	"AC": "Armor Class", "PROF": "Proficiency", "SPD": "Speed", "MOVE": "Movement", "JUMP": "Jump",
	"CT": "Charge Time",
}
## `key` is a header from ABILITY_HEADERS / STAT_HEADERS in equipment_window.gd. Returns {} for an unknown key.
static func tip(key: String, unit: Unit = null) -> Dictionary:
	if not NAMES.has(key):
		return {}
	var out := {"title": String(NAMES[key]), "subtitle": key}
	if STATS.has(key):
		_ability(out, key, unit)
	else:
		_sheet(out, key, unit)
	return out
# --- The five ability mods --------------------------------------------------
static func _ability(out: Dictionary, key: String, unit: Unit) -> void:
	var stat: int = STATS[key]
	var live := unit != null
	var m := unit.mod(stat) if live else 0
	if live:
		out["stats"] = "Mod %+d" % m
	var effect: Array = []
	var rules: Array = ["Only a positive mod counts for these bonuses. A negative mod counts as 0."]
	match stat:
		Ability.Stat.STR:
			effect.append("Shred: your physical hits feed Armor Shred %s more impact." % _rate(
					unit.shred_bonus() if live else 0.0, Tuning.SHRED_PER_STR, 0.0, live))
		Ability.Stat.DEX:
			var accuracy := m * Tuning.ACCURACY_PER_DEX
			effect.append("Accuracy: %s to hit." % (
					"%+d%% (%d%% per point)" % [accuracy, Tuning.ACCURACY_PER_DEX] if live
					else "+%d%% per point" % Tuning.ACCURACY_PER_DEX))
			effect.append("Pierce: %s of your physical damage skips Physical Armor." % _rate(
					unit.pierce_fraction(Ability.DamageType.PHYSICAL) if live else 0.0,
					Tuning.PIERCE_PER_DEX, Tuning.PEN_MAX, live))
			rules = ["Pierce ignores a negative mod. Accuracy does not, so a negative DEX lowers your hit chance."]
		Ability.Stat.CON:
			effect.append("Fracture: each Fracture stack needs %s more magical impact." % _rate(
					unit.fracture_threshold_bonus() if live else 0.0,
					Tuning.FRACTURE_THRESHOLD_PER_CON, Tuning.FRACTURE_THRESHOLD_BONUS_MAX, live))
		Ability.Stat.INT:
			effect.append("Magic Pen: %s of your magical damage skips Magic Barrier." % _rate(
					unit.pierce_fraction(Ability.DamageType.MAGICAL) if live else 0.0,
					Tuning.MAGIC_PEN_PER_INT, Tuning.PEN_MAX, live))
		Ability.Stat.WIS:
			effect.append("Resolve: you take %s less impact, so Armor Shred and Fracture stacks build slower." % _rate(
					unit.resolve() if live else 0.0, Tuning.RESOLVE_PER_WIS, Tuning.RESOLVE_MAX, live))
	var shared: Array = [
		"Abilities scaled by %s add flat damage: mod x grade multiplier, rounded down." % [out["subtitle"]],
		"Saves against %s effects: d20 + mod + PROF." % [out["subtitle"]],
	]
	if live:
		shared.append("Casting with %s: save DC %d." % [out["subtitle"], 8 + unit.prof + m])
	out["blocks"] = [effect, shared]
	out["rules"] = rules
# --- AC / PROF / SPD / MOVE / JUMP / CT -------------------------------------
static func _sheet(out: Dictionary, key: String, unit: Unit) -> void:
	var live := unit != null
	var lines: Array = []
	match key:
		"AC":
			if live:
				out["stats"] = str(unit.ac)
			lines = [
				"The unit's armor rating.",
				"A strike's hit chance is the ability's accuracy plus DEX. AC is not part of it.",
			]
		"PROF":
			if live:
				out["stats"] = "+%d" % unit.prof
			lines = [
				"Added to every saving throw: d20 + mod + PROF.",
				"Raises the save DC of this unit's spells: 8 + PROF + the casting stat's mod.",
			]
		"SPD":
			if live:
				out["stats"] = str(unit.spd)
			lines = [
				"Added to Charge Time on every tick, so a faster unit acts more often.",
				"When two units are ready together, the higher CT goes first, then the higher SPD.",
			]
		"MOVE":
			if live:
				out["stats"] = "%d tiles" % unit.move_range
			lines = [
				"Tiles this unit can walk each turn.",
				"Every tile costs 1, whatever the terrain.",
			]
		"JUMP":
			if live:
				out["stats"] = "%d level%s" % [unit.jump, "" if unit.jump == 1 else "s"]
			lines = [
				"The tallest climb or drop a single step can make.",
				"A step between tiles whose heights differ by more than this is blocked.",
			]
		"CT":
			if live:
				out["stats"] = "%d / 100" % unit.ct
			lines = [
				"Charge Time. It rises by SPD every tick.",
				"At 100 or more the unit can act. Taking a turn spends 100.",
			]
	out["blocks"] = [lines]
# --- Helpers ----------------------------------------------------------------
## "+20% (10% per point)" for a live unit, "+10% per point" for the bare rule. " MAX" marks a capped bonus.
static func _rate(value: float, per_point: float, cap: float, live: bool) -> String:
	if not live:
		return "+%s per point" % _pct(per_point)
	var capped := cap > 0.0 and value >= cap - Tuning.THRESHOLD_EPSILON
	return "+%s (%s per point)%s" % [_pct(value), _pct(per_point), " MAX" if capped else ""]
static func _pct(fraction: float) -> String:
	return "%d%%" % roundi(fraction * 100.0)
```

=== ui/status_text.gd ===
```gdscript
extends RefCounted
## Wording and slot data for the Status section of the equipment window: one icon per status effect on a unit
## (Unit.statuses) plus its Armor Shred and Fracture stacks. Plain data, same shape the hotbar slots take.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Unit = preload("res://scripts/battle/unit.gd")
## id -> {name, short, text}. Unknown ids still show, with a capitalised name.
const INFO := {
	&"exposed": {"name": "Exposed", "short": "EX", "text": "Attacks against this unit have Advantage."},
	&"restrained": {"name": "Restrained", "short": "RS", "text": "Attacks against this unit have Advantage."},
	&"obscured": {"name": "Obscured", "short": "OB", "text": "Attacks against this unit have Disadvantage."},
	&"wet": {"name": "Wet", "short": "WT", "text": "Soaked. Some water and ice skills hit it harder."},
	&"stun": {"name": "Stunned", "short": "ST", "text": "Overload from Armor Shred. Attacks against this unit have Advantage."},
	&"silence": {"name": "Silenced", "short": "SL", "text": "Overload from Fracture. Attacks against this unit have Advantage."},
	&"movement_cripple": {"name": "Movement Breach", "short": "MB", "text": "Breach from Armor Shred stacks."},
	&"cast_cripple": {"name": "Cast Breach", "short": "CB", "text": "Breach from Fracture stacks."},
}
static func _turns(n: int) -> String:
	return "%d turn%s left" % [n, "" if n == 1 else "s"]
static func _color_for(id: StringName) -> Color:
	match id:
		&"wet":
			return Palette.ACCENT
		&"obscured":
			return Palette.INK_LIGHT
	return Palette.HP_RED
## One slot row per thing worth showing, in a stable order: stacks first, then status effects by id.
## Row keys match HotbarSlot.set_data: id, short, usable, cooldown (the number drawn in the corner), tip. `accent` is extra.
static func entries(u: Unit) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if u.armor_shred_stacks > 0:
		out.append(_stack_row(out.size(), "Armor Shred", "AS", u.armor_shred_stacks, Palette.ARMOR_SHRED,
			"Physical hits have worn this unit down. At 3 stacks it is Breached, at 5 it is Overloaded."))
	if u.fracture_stacks > 0:
		out.append(_stack_row(out.size(), "Fracture", "FR", u.fracture_stacks, Palette.FRACTURE,
			"Magical hits have cracked this unit. At 3 stacks it is Breached, at 5 it is Overloaded."))
	var ids: Array = u.statuses.keys()
	ids.sort()
	for id: StringName in ids:
		var turns := int(u.statuses[id])
		if turns <= 0:
			continue
		var info: Dictionary = INFO.get(id, {"name": String(id).capitalize(), "short": String(id).substr(0, 2).to_upper(), "text": ""})
		out.append({
			"id": out.size(), "short": info["short"], "usable": true, "cooldown": turns, "accent": _color_for(id),
			"tip": {"title": info["name"], "subtitle": "STATUS", "body": info["text"], "footer": [_turns(turns)]},
		})
	return out
static func _stack_row(index: int, title: String, short: String, stacks: int, color: Color, text: String) -> Dictionary:
	return {
		"id": index, "short": short, "usable": true, "cooldown": stacks, "accent": color,
		"tip": {"title": title, "subtitle": "STACKS", "body": text, "footer": ["%d stack%s" % [stacks, "" if stacks == 1 else "s"]]},
	}
```

=== ui/target_preview_panel.gd ===
```gdscript
class_name TargetPreviewPanel
extends PanelContainer
## Shown above the hover panel (bottom right) only while targeting. Fire Emblem-style battle forecast:
## one card per target (attacker | labels | defender), or a plain message when there is no target.
## Tier and Lock onto live on the action bar, so this panel only reports what the aim would do.
enum Status { OUT_OF_RANGE, NO_TILE, NO_TARGET, NO_UNIT, CHARGE_LOCK, TARGETS }
const Ability = preload("res://scripts/battle/ability.gd")
const ForecastCard = preload("res://ui/forecast_card.gd")
const CARD_SCENE: PackedScene = preload("res://ui/forecast_card.tscn")
## Cards shown at once; extra targets are summarised as "+N more".
@export var max_cards: int = 4
## The panel never grows taller than this; longer content scrolls.
@export var max_height: float = 400.0
@onready var _scroll: ScrollContainer = %Scroll
@onready var _rows: VBoxContainer = %Rows
@onready var _title: Label = %Title
@onready var _roll_type: Label = %RollType
@onready var _status: Label = %Status
@onready var _cards: VBoxContainer = %Cards
@onready var _warning: Label = %Warning
@onready var _charge_note: Label = %ChargeNote
func _ready() -> void:
	_rows.minimum_size_changed.connect(_fit_height)
## rows are AttackForecast.build() dictionaries (TARGETS, or CHARGE_LOCK as a "whoever is there
## now" estimate). dc: the caster's spell DC, shown for SAVE abilities.
## lock_on_unit: the Tile / Unit choice (picked on the action bar), only used for charged abilities.
func show_preview(ability: Ability, status: Status, rows: Array[Dictionary], dc: int, lock_on_unit: bool, tier: int = 1) -> void:
	visible = true
	var cost := ability.ap_cost_for_tier(tier)
	var max_tier: Variant = ability.get("max_tier")
	var is_tiered: bool = max_tier != null and int(max_tier) > 1
	_title.text = ("%s - Tier %d - %s AP" % [ability.display_name, tier, _ap(cost)]) if is_tiered else ("%s - %s AP" % [ability.display_name, _ap(cost)])
	_roll_type.text = _roll_text(ability, dc)
	_status.text = _status_text(ability, status)
	for child in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	var friendly: Array[String] = []
	for i in rows.size():
		var row: Dictionary = rows[i]
		if i < max_cards:
			var card := CARD_SCENE.instantiate() as ForecastCard
			_cards.add_child(card)
			card.show_forecast(row)
		if row["attacker"].side == row["defender"].side:
			friendly.append(row["defender"].unit_name)
	if rows.size() > max_cards:
		_status.text = "+%d more targets" % (rows.size() - max_cards)
	_status.visible = _status.text != ""
	_warning.text = ("Friendly fire: %s" % ", ".join(friendly)) if not friendly.is_empty() else ""
	_warning.visible = not friendly.is_empty()
	_charge_note.text = ""
	if status == Status.CHARGE_LOCK:
		var lock := "Follows this unit" if lock_on_unit else "Locks this tile"
		_charge_note.text = "%s, resolves in %d ticks" % [lock, ability.charge_ticks()]
	_charge_note.visible = _charge_note.text != ""
## 1.5 -> "1.5", 3.0 -> "3".
static func _ap(v: float) -> String:
	return String.num(v, 1).trim_suffix(".0")
func hide_preview() -> void:
	visible = false
func _roll_text(ability: Ability, dc: int) -> String:
	match ability.roll:
		Ability.Roll.ATTACK:
			return "Attack roll"
		Ability.Roll.SAVE:
			return "%s save, DC %d" % [Ability.Stat.keys()[ability.save_stat], dc]
	return "No roll (automatic)"
func _status_text(ability: Ability, status: Status) -> String:
	match status:
		Status.OUT_OF_RANGE:
			return "Hover a target within range %d." % ability.range_tiles
		Status.NO_TILE:
			return "No tile here."
		Status.NO_TARGET:
			return "No valid target here."
		Status.NO_UNIT:
			return "No unit on this tile to lock onto."
	return ""
## Grow with the content up to max_height, then scroll.
func _fit_height() -> void:
	_scroll.custom_minimum_size.y = minf(_rows.get_combined_minimum_size().y, max_height)
```

=== ui/target_preview_panel.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/target_preview_panel.gd" id="2_script"]
[node name="TargetPreviewPanel" type="PanelContainer"]
visible = false
custom_minimum_size = Vector2(380, 0)
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Scroll" type="ScrollContainer" parent="."]
unique_name_in_owner = true
layout_mode = 2
horizontal_scroll_mode = 0
[node name="Rows" type="VBoxContainer" parent="Scroll"]
unique_name_in_owner = true
layout_mode = 2
size_flags_horizontal = 3
mouse_filter = 2
[node name="Title" type="Label" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
text = "Ability"
[node name="RollType" type="Label" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "Attack roll"
[node name="Status" type="Label" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
autowrap_mode = 3
[node name="Cards" type="VBoxContainer" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
[node name="Warning" type="Label" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
autowrap_mode = 3
[node name="ChargeNote" type="Label" parent="Scroll/Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
autowrap_mode = 3
[node name="Separator" type="HSeparator" parent="Scroll/Rows"]
layout_mode = 2
mouse_filter = 2
[node name="CancelHint" type="Label" parent="Scroll/Rows"]
layout_mode = 2
mouse_filter = 2
text = "Right-click / Esc: cancel"
autowrap_mode = 3
```

=== ui/theme/gbc_palette.gd ===
```gdscript
extends RefCounted
## Game Boy Color-style palette: the only place HUD colours are defined.
## The theme (tactics_theme.tres) mirrors INK / PANEL / INK_LIGHT; keep them in sync if you change them.
##
## Eight core tokens, plus three meter colours so Magic Barrier / Armor Shred / Fracture
## stay tellable apart from the health bar.
# --- core ---
## Screen background / empty track behind a bar.
const BG := Color("c8d0c0")
## Panel and text-box fill.
const PANEL := Color("f8f8f8")
## Text, borders, and the "selected" fill.
const INK := Color("181820")
## Secondary text, disabled borders, physical armor fill.
const INK_LIGHT := Color("787880")
const HP_GREEN := Color("38b840")
const HP_YELLOW := Color("f8c820")
const HP_RED := Color("e03830")
## Player side, aiming outline, magic barrier.
const ACCENT := Color("3868d8")
# --- meters ---
const MAGIC_BARRIER := ACCENT
const PHYSICAL_ARMOR := INK_LIGHT
const ARMOR_SHRED := Color("e88028")
const FRACTURE := Color("8858d8")
## Dark gray for every "this would be spent / lost" preview: movement tiles, AP, and the damage an attack would deal.
const SPENT_PREVIEW := Color("505058")
## Filled part of a bar that is switched off (bar locked: text playing, window open, not the player's input).
const DISABLED_FILL := Color("a8acb0")
const MOVE_PREVIEW := SPENT_PREVIEW
## HP bar turns yellow at or below this share of max, red at or below the next.
const HP_YELLOW_AT := 0.5
const HP_RED_AT := 0.2
## Pokemon-style health colour: green above half, yellow down to a fifth, red below that.
static func hp_color(ratio: float) -> Color:
	if ratio <= HP_RED_AT:
		return HP_RED
	if ratio <= HP_YELLOW_AT:
		return HP_YELLOW
	return HP_GREEN
```

=== ui/theme/tactics_theme.tres ===
```
[gd_resource type="Theme" format=3]
[ext_resource type="FontFile" path="res://ui/theme/fonts/gbc_font.fnt" id="1_font"]
[ext_resource type="Texture2D" path="res://ui/theme/gbc_frame.png" id="2_frame"]
[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn_disabled"]
content_margin_left = 10.0
content_margin_top = 4.0
content_margin_right = 10.0
content_margin_bottom = 4.0
bg_color = Color(0.972549, 0.972549, 0.972549, 1)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0.470588, 0.470588, 0.501961, 1)
[sub_resource type="StyleBoxEmpty" id="StyleBoxEmpty_focus"]
[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn_hover"]
content_margin_left = 10.0
content_margin_top = 4.0
content_margin_right = 10.0
content_margin_bottom = 4.0
bg_color = Color(0.972549, 0.972549, 0.972549, 1)
border_width_left = 4
border_width_top = 4
border_width_right = 4
border_width_bottom = 4
border_color = Color(0.0941176, 0.0941176, 0.12549, 1)
[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn_pressed"]
content_margin_left = 10.0
content_margin_top = 4.0
content_margin_right = 10.0
content_margin_bottom = 4.0
bg_color = Color(0.0941176, 0.0941176, 0.12549, 1)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0.0941176, 0.0941176, 0.12549, 1)
[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_btn"]
content_margin_left = 10.0
content_margin_top = 4.0
content_margin_right = 10.0
content_margin_bottom = 4.0
bg_color = Color(0.972549, 0.972549, 0.972549, 1)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0.0941176, 0.0941176, 0.12549, 1)
[sub_resource type="StyleBoxLine" id="StyleBoxLine_sep"]
color = Color(0.0941176, 0.0941176, 0.12549, 1)
thickness = 2
[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_inner"]
content_margin_left = 6.0
content_margin_top = 4.0
content_margin_right = 6.0
content_margin_bottom = 4.0
bg_color = Color(0.972549, 0.972549, 0.972549, 1)
border_width_left = 2
border_width_top = 2
border_width_right = 2
border_width_bottom = 2
border_color = Color(0.0941176, 0.0941176, 0.12549, 1)
[sub_resource type="StyleBoxTexture" id="StyleBoxTexture_frame"]
content_margin_left = 16.0
content_margin_top = 12.0
content_margin_right = 16.0
content_margin_bottom = 12.0
texture = ExtResource("2_frame")
texture_margin_left = 12.0
texture_margin_top = 12.0
texture_margin_right = 12.0
texture_margin_bottom = 12.0
[sub_resource type="StyleBoxTexture" id="StyleBoxTexture_tooltip_label"]
content_margin_left = 12.0
content_margin_top = 8.0
content_margin_right = 12.0
content_margin_bottom = 8.0
texture = ExtResource("2_frame")
texture_margin_left = 12.0
texture_margin_top = 12.0
texture_margin_right = 12.0
texture_margin_bottom = 12.0
[sub_resource type="StyleBoxEmpty" id="StyleBoxEmpty_tooltip_panel"]
[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_grabber"]
content_margin_left = 4.0
content_margin_right = 4.0
bg_color = Color(0.0941176, 0.0941176, 0.12549, 1)
[sub_resource type="StyleBoxFlat" id="StyleBoxFlat_scroll"]
content_margin_left = 4.0
content_margin_right = 4.0
bg_color = Color(0.783, 0.816, 0.753, 1)
[resource]
default_font = ExtResource("1_font")
default_font_size = 16
BannerLabel/base_type = &"Label"
BannerLabel/font_sizes/font_size = 48
Button/colors/font_color = Color(0.0941176, 0.0941176, 0.12549, 1)
Button/colors/font_disabled_color = Color(0.470588, 0.470588, 0.501961, 1)
Button/colors/font_focus_color = Color(0.0941176, 0.0941176, 0.12549, 1)
Button/colors/font_hover_color = Color(0.0941176, 0.0941176, 0.12549, 1)
Button/colors/font_hover_pressed_color = Color(0.972549, 0.972549, 0.972549, 1)
Button/colors/font_pressed_color = Color(0.972549, 0.972549, 0.972549, 1)
Button/font_sizes/font_size = 16
Button/styles/disabled = SubResource("StyleBoxFlat_btn_disabled")
Button/styles/focus = SubResource("StyleBoxEmpty_focus")
Button/styles/hover = SubResource("StyleBoxFlat_btn_hover")
Button/styles/hover_pressed = SubResource("StyleBoxFlat_btn_pressed")
Button/styles/normal = SubResource("StyleBoxFlat_btn")
Button/styles/pressed = SubResource("StyleBoxFlat_btn_pressed")
GridContainer/constants/h_separation = 8
GridContainer/constants/v_separation = 4
HBoxContainer/constants/separation = 8
HSeparator/constants/separation = 6
HSeparator/styles/separator = SubResource("StyleBoxLine_sep")
InnerPanel/base_type = &"PanelContainer"
InnerPanel/styles/panel = SubResource("StyleBoxFlat_inner")
Label/colors/font_color = Color(0.0941176, 0.0941176, 0.12549, 1)
Label/font_sizes/font_size = 16
MarginContainer/constants/margin_bottom = 8
MarginContainer/constants/margin_left = 8
MarginContainer/constants/margin_right = 8
MarginContainer/constants/margin_top = 8
Panel/styles/panel = SubResource("StyleBoxTexture_frame")
PanelContainer/styles/panel = SubResource("StyleBoxTexture_frame")
RichTextLabel/colors/default_color = Color(0.0941176, 0.0941176, 0.12549, 1)
RichTextLabel/constants/line_separation = 2
RichTextLabel/font_sizes/bold_font_size = 16
RichTextLabel/font_sizes/normal_font_size = 16
TitleLabel/base_type = &"Label"
TitleLabel/font_sizes/font_size = 16
TooltipLabel/base_type = &"Label"
TooltipLabel/colors/font_color = Color(0.0941176, 0.0941176, 0.12549, 1)
TooltipLabel/colors/font_outline_color = Color(0, 0, 0, 0)
TooltipLabel/colors/font_shadow_color = Color(0, 0, 0, 0)
TooltipLabel/constants/outline_size = 0
TooltipLabel/constants/shadow_offset_x = 0
TooltipLabel/constants/shadow_offset_y = 0
TooltipLabel/constants/shadow_outline_size = 0
TooltipLabel/styles/normal = SubResource("StyleBoxTexture_tooltip_label")
TooltipPanel/base_type = &"PopupPanel"
TooltipPanel/styles/panel = SubResource("StyleBoxEmpty_tooltip_panel")
VBoxContainer/constants/separation = 4
VScrollBar/styles/grabber = SubResource("StyleBoxFlat_grabber")
VScrollBar/styles/grabber_highlight = SubResource("StyleBoxFlat_grabber")
VScrollBar/styles/grabber_pressed = SubResource("StyleBoxFlat_grabber")
VScrollBar/styles/scroll = SubResource("StyleBoxFlat_scroll")
```

=== ui/turn_chip.gd ===
```gdscript
extends PanelContainer
## One chip in the turn order bar: marker, placeholder portrait, name.
## Call set_entry() after the node is in the tree.
const Unit = preload("res://scripts/battle/unit.gd")
const UnitPortrait = preload("res://ui/unit_portrait.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const RELEASE_COLOR := Palette.ACCENT
@onready var _marker: Label = %Marker
@onready var _portrait: UnitPortrait = %Portrait
@onready var _name_label: Label = %NameLabel
func set_entry(unit: Unit, marker_text: String) -> void:
	# "NOW" gets the Pokemon "next" arrow so the current unit is obvious at a glance.
	_marker.text = "\u25bcNOW" if marker_text == "NOW" else marker_text
	_portrait.set_unit(unit)
	_name_label.text = unit.unit_name
## A charged spell going off: the caster's portrait, the spell name, and an accent-coloured RELEASE marker
## so it reads differently from a normal turn.
func set_release(caster: Unit, spell: String) -> void:
	_marker.text = "RELEASE"
	_marker.add_theme_color_override("font_color", RELEASE_COLOR)
	_portrait.set_unit(caster)
	_name_label.text = spell
```

=== ui/turn_chip.tscn ===
```
[gd_scene format=3]
[ext_resource type="Script" path="res://ui/turn_chip.gd" id="1_chip"]
[ext_resource type="PackedScene" path="res://ui/unit_portrait.tscn" id="2_portrait"]
[node name="TurnChip" type="PanelContainer"]
mouse_filter = 2
theme_type_variation = &"InnerPanel"
script = ExtResource("1_chip")
[node name="Rows" type="VBoxContainer" parent="."]
layout_mode = 2
mouse_filter = 2
[node name="Marker" type="Label" parent="Rows"]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
text = "NOW"
horizontal_alignment = 1
[node name="Portrait" parent="Rows" instance=ExtResource("2_portrait")]
unique_name_in_owner = true
custom_minimum_size = Vector2(40, 40)
layout_mode = 2
size_flags_horizontal = 4
[node name="NameLabel" type="Label" parent="Rows"]
unique_name_in_owner = true
custom_minimum_size = Vector2(72, 0)
layout_mode = 2
mouse_filter = 2
text = "Name"
horizontal_alignment = 1
text_overrun_behavior = 3
```

=== ui/turn_forecast.gd ===
```gdscript
extends RefCounted
## Predicts upcoming turns without touching Battle. It replays Battle.pick_next() on COPIES of
## CT and cast timers: tick CT += SPD for living units, pick CT >= 100 (higher CT, then higher
## SPD, then player side, then list order), skip units that are mid-cast, count casts down
## after each tick. The current unit is entry 0 and its CT is reduced by 100 the way
## end_turn() does it. Exact unless a cast kills someone, a new cast starts, or the player
## changes the outcome; the bar is recomputed on every change, so it self-corrects.
const Unit = preload("res://scripts/battle/unit.gd")
const CT_THRESHOLD := 100
const MAX_STEPS := 2000
const KIND_TURN := &"turn"
const KIND_RELEASE := &"release"
## casts: rows of {"caster": Unit, "ticks": int, "spell": String}, oldest first.
## Returns up to `count` upcoming units. A fast unit can appear more than once.
static func predict(units: Array, casts: Array, current: Unit, count: int) -> Array[Unit]:
	var out: Array[Unit] = []
	for e: Dictionary in predict_timeline(units, casts, current, count * 2 + casts.size()):
		if e["kind"] == KIND_TURN and out.size() < count:
			out.append(e["unit"])
	return out
## Same simulation, but charged-spell releases are part of the timeline. Returns up to `count`
## entries of {"kind": KIND_TURN | KIND_RELEASE, "unit": Unit, "spell": String}. A release lands
## right after the tick that brings its timer to 0 and before the next turn is picked, exactly
## where Battle._tick_casts() resolves it.
static func predict_timeline(units: Array, casts: Array, current: Unit, count: int) -> Array[Dictionary]:
	var ct: Dictionary = {}        # Unit -> int
	for u: Unit in units:
		if u.is_alive():
			ct[u] = u.ct
	var charging: Array[Dictionary] = []  # {"caster", "ticks", "spell"}, commit order
	for row: Dictionary in casts:
		charging.append({"caster": row["caster"], "ticks": int(row["ticks"]), "spell": String(row.get("spell", ""))})
	var order: Array[Dictionary] = []
	if current != null and ct.has(current):
		order.append({"kind": KIND_TURN, "unit": current, "spell": ""})
		ct[current] = int(ct[current]) - CT_THRESHOLD
	var guard := 0
	while order.size() < count and guard < MAX_STEPS:
		guard += 1
		var best: Unit = null
		for u: Unit in ct.keys():
			if int(ct[u]) >= CT_THRESHOLD and not _is_charging(charging, u) and (best == null or _goes_before(u, best, ct)):
				best = u
		if best != null:
			order.append({"kind": KIND_TURN, "unit": best, "spell": ""})
			ct[best] = int(ct[best]) - CT_THRESHOLD
			continue
		if ct.is_empty():
			break
		for u: Unit in ct.keys():
			ct[u] = int(ct[u]) + u.spd
		for c in charging:
			c["ticks"] = int(c["ticks"]) - 1
		for c in charging.duplicate():
			if int(c["ticks"]) <= 0:
				charging.erase(c)
				order.append({"kind": KIND_RELEASE, "unit": c["caster"], "spell": c["spell"]})
	return order
static func _is_charging(charging: Array[Dictionary], u: Unit) -> bool:
	for c in charging:
		if c["caster"] == u:
			return true
	return false
## Same ranking as Battle._goes_before, reading the copied CT.
static func _goes_before(a: Unit, b: Unit, ct: Dictionary) -> bool:
	var ca: int = int(ct[a])
	var cb: int = int(ct[b])
	if ca != cb:
		return ca > cb
	if a.spd != b.spd:
		return a.spd > b.spd
	return a.side == Unit.Side.PLAYER and b.side != Unit.Side.PLAYER
```

=== ui/turn_order_bar.gd ===
```gdscript
class_name TurnOrderBar
extends PanelContainer
## Top-left strip of upcoming units. Fed by battle_view with the forecast; no game logic here.
const Unit = preload("res://scripts/battle/unit.gd")
const TurnChip = preload("res://ui/turn_chip.gd")
const TurnForecast = preload("res://ui/turn_forecast.gd")
const CHIP_SCENE: PackedScene = preload("res://ui/turn_chip.tscn")
@export var max_chips: int = 7
@onready var _chips: HBoxContainer = %Chips
var _last_sig: Array = []
## entries come from TurnForecast.predict_timeline(): turns and charged-spell releases in the
## order they will happen. The first turn entry is the current unit (NOW); later turns are numbered
## 2, 3, ...; a release shows the spell name on its caster's chip, marked RELEASE.
func update_order(entries: Array[Dictionary]) -> void:
	# battle_view refreshes on nearly every event; the forecast is usually identical, so keep the chips.
	var sig: Array = []
	for i in mini(entries.size(), max_chips):
		var e := entries[i]
		sig.append([e["kind"], e["unit"], String(e["spell"])])
	if sig == _last_sig and not _chips.get_child_count() == 0:
		return
	_last_sig = sig
	for child in _chips.get_children():
		_chips.remove_child(child)
		child.queue_free()
	visible = not entries.is_empty()
	var turn_no := 0
	for i in mini(entries.size(), max_chips):
		var e := entries[i]
		var chip := CHIP_SCENE.instantiate() as TurnChip
		_chips.add_child(chip)
		if e["kind"] == TurnForecast.KIND_RELEASE:
			chip.set_release(e["unit"] as Unit, String(e["spell"]))
		else:
			turn_no += 1
			chip.set_entry(e["unit"] as Unit, "NOW" if turn_no == 1 else str(turn_no))
```

=== ui/turn_order_bar.tscn ===
```
[gd_scene format=3]
[ext_resource type="Theme" path="res://ui/theme/tactics_theme.tres" id="1_theme"]
[ext_resource type="Script" path="res://ui/turn_order_bar.gd" id="2_script"]
[node name="TurnOrderBar" type="PanelContainer"]
mouse_filter = 0
theme = ExtResource("1_theme")
script = ExtResource("2_script")
[node name="Chips" type="HBoxContainer" parent="."]
unique_name_in_owner = true
layout_mode = 2
mouse_filter = 2
```

=== ui/unit_portrait.gd ===
```gdscript
extends ColorRect
## Placeholder portrait: a two-tone square with the unit's first letter.
## Player = dark tile, light letter. Enemy = light tile, dark letter (a tone swap, not a hue).
## Call set_unit() after the node is in the tree.
const Palette = preload("res://ui/theme/gbc_palette.gd")
const Unit = preload("res://scripts/battle/unit.gd")
## False keeps the tile in the light tone for both sides (the big backdrop behind the paper doll).
@export var tone_swap: bool = true
@onready var _letter: Label = $Letter
func set_unit(unit: Unit) -> void:
	var player := tone_swap and unit.side == Unit.Side.PLAYER
	color = Palette.INK if player else Palette.BG
	_letter.add_theme_color_override("font_color", Palette.PANEL if player else Palette.INK)
	_letter.text = unit.unit_name.substr(0, 1).to_upper()
```

=== ui/unit_portrait.tscn ===
```
[gd_scene format=3]
[ext_resource type="Script" path="res://ui/unit_portrait.gd" id="1_portrait"]
[node name="UnitPortrait" type="ColorRect"]
custom_minimum_size = Vector2(48, 48)
mouse_filter = 2
script = ExtResource("1_portrait")
[node name="Letter" type="Label" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
theme_type_variation = &"TitleLabel"
theme_override_font_sizes/font_size = 32
text = "?"
horizontal_alignment = 1
vertical_alignment = 1
```

=== ui/vitals_bar.gd ===
```gdscript
extends Control
## Game Boy Color-style vitals for one unit, drawn in a single Control (no child nodes):
##
##   BARRIER [segmented bar] n/ max      magic barrier, 10 segments
##   ARMOR [segmented bar]  n/ max      physical armor, 10 segments
##   HP:   [solid bar]      n/ max      health: green > 50%, yellow > 20%, red below
##   SHRED [pips]           n/7         armor shred stack meter
##   FRACT [pips]           n/7         fracture stack meter
##
## Flat, hard-edged pixel drawing: a black 2px track, flat fills, no gradients, no text outline.
## One pip per stack earned. The NEXT pip fills partway to show progress toward the next 12%
## threshold; that partial progress is wiped when the unit's turn starts.
## Display only. Call set_unit() whenever the unit may have changed.
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const GAP := 4.0
## The pixel font is drawn at exactly one size (its native 2x), so text stays crisp.
const FONT := 16
## Segments in the Magic Barrier / Physical Armor bars.
const SEGMENTS := 10
## Compact drops the numbers and thins every row (for small spaces).
@export var compact: bool = false:
	set(value):
		compact = value
		update_minimum_size()
		queue_redraw()
## Seconds a bar takes to slide to a new value when the SAME unit is shown again.
@export var anim_seconds: float = 0.25
var _unit: Unit = null
var _d_hp: float = 0.0
var _d_physical_armor: float = 0.0
var _d_magic_barrier: float = 0.0
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
func set_unit(unit: Unit) -> void:
	var same := unit != null and unit == _unit
	_unit = unit
	if unit == null:
		set_process(false)
	elif same and anim_seconds > 0.0:
		set_process(true)
	else:
		# A different unit snaps; only the same unit slides.
		_d_hp = float(unit.hp)
		_d_physical_armor = float(unit.physical_armor)
		_d_magic_barrier = float(unit.magic_barrier)
		set_process(false)
	queue_redraw()
func _process(delta: float) -> void:
	if _unit == null:
		set_process(false)
		return
	var step := delta / maxf(anim_seconds, 0.01)
	_d_hp = move_toward(_d_hp, float(_unit.hp), maxf(float(_unit.max_hp) * step, 0.001))
	_d_physical_armor = move_toward(_d_physical_armor, float(_unit.physical_armor), maxf(float(_unit.max_physical_armor) * step, 0.001))
	_d_magic_barrier = move_toward(_d_magic_barrier, float(_unit.magic_barrier), maxf(float(_unit.max_magic_barrier) * step, 0.001))
	if is_equal_approx(_d_hp, float(_unit.hp)) and is_equal_approx(_d_physical_armor, float(_unit.physical_armor)) and is_equal_approx(_d_magic_barrier, float(_unit.magic_barrier)):
		set_process(false)
	queue_redraw()
# --- layout -------------------------------------------------------------------
func _row_h() -> float:
	return 6.0 if compact else 16.0
func _health_h() -> float:
	return 8.0 if compact else 16.0
func _get_minimum_size() -> Vector2:
	return Vector2(0.0, _row_h() * 4.0 + _health_h() + GAP * 4.0)
# --- drawing ------------------------------------------------------------------
func _draw() -> void:
	if _unit == null:
		return
	var cols := _columns()
	var y := 0.0
	_draw_segmented(y, cols, "BARRIER", _d_magic_barrier, float(_unit.max_magic_barrier), Palette.MAGIC_BARRIER,
			"%d/ %d" % [_unit.magic_barrier, _unit.max_magic_barrier])
	y += _row_h() + GAP
	_draw_segmented(y, cols, "ARMOR", _d_physical_armor, float(_unit.max_physical_armor), Palette.PHYSICAL_ARMOR,
			"%d/ %d" % [_unit.physical_armor, _unit.max_physical_armor])
	y += _row_h() + GAP
	var hp_ratio := _d_hp / float(_unit.max_hp) if _unit.max_hp > 0 else 0.0
	_draw_solid(y, cols, "HP:", hp_ratio, Palette.hp_color(hp_ratio), _unit.max_hp > 0,
			"%d/ %d" % [_unit.hp, _unit.max_hp])
	y += _health_h() + GAP
	_draw_stack_row(y, cols)
## Shared column widths so every row lines up: label | bar | numbers.
func _columns() -> Dictionary:
	if compact:
		return {"label": 0.0, "nums": 0.0}
	var font := get_theme_default_font()
	var label_w := 0.0
	for t in ["BARRIER", "ARMOR", "HP:", "SHRED", "FRACT"]:
		label_w = maxf(label_w, font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT).x)
	var nums_w := 0.0
	for pair in [[_unit.max_magic_barrier, _unit.max_magic_barrier], [_unit.max_physical_armor, _unit.max_physical_armor], [_unit.max_hp, _unit.max_hp]]:
		nums_w = maxf(nums_w, font.get_string_size("%d/ %d" % pair, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT).x)
	nums_w = maxf(nums_w, font.get_string_size("%d/%d" % [Tuning.MAX_STACKS, Tuning.MAX_STACKS], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT).x)
	return {"label": ceilf(label_w) + 8.0, "nums": ceilf(nums_w) + 8.0}
func _bar_rect(y: float, h: float, cols: Dictionary) -> Rect2:
	var x0: float = cols["label"]
	return Rect2(x0, y, maxf(size.x - x0 - float(cols["nums"]), 8.0), h)
## Black 2px track with the empty colour inside. Returns the inner (fillable) rect.
func _draw_track(rect: Rect2, live: bool) -> Rect2:
	draw_rect(rect, Palette.INK if live else Palette.INK_LIGHT)
	var inner := rect.grow(-2.0)
	draw_rect(inner, Palette.BG)
	return inner
## HP-style bar: one flat fill, whole-pixel width, at least 2px while anything is left.
func _draw_solid(y: float, cols: Dictionary, title: String, ratio: float, color: Color, live: bool, text: String) -> void:
	var rect := _bar_rect(y, _health_h(), cols)
	var inner := _draw_track(rect, live)
	if live and ratio > 0.0:
		var w := maxf(2.0, floorf(inner.size.x * clampf(ratio, 0.0, 1.0) / 2.0) * 2.0)
		draw_rect(Rect2(inner.position, Vector2(w, inner.size.y)), color)
	_draw_row_text(y, _health_h(), cols, title, text, live)
## Armor / barrier bar: SEGMENTS equal blocks, a block lights up once any of its share is left.
func _draw_segmented(y: float, cols: Dictionary, title: String, value: float, max_value: float, color: Color, text: String) -> void:
	var live := max_value > 0.0
	var h := _row_h()
	var rect := _bar_rect(y, h, cols)
	# Compact rows are only 6px tall, so the track is the full row; otherwise inset the 12px bar.
	if not compact:
		rect = Rect2(rect.position.x, y + 2.0, rect.size.x, h - 4.0)
	var inner := _draw_track(rect, live)
	if live:
		var gap := 2.0
		var seg_w := floorf((inner.size.x - gap * float(SEGMENTS - 1)) / float(SEGMENTS))
		var total := seg_w * float(SEGMENTS) + gap * float(SEGMENTS - 1)
		var x0 := inner.position.x + floorf((inner.size.x - total) * 0.5)
		var lit := ceili(clampf(value / max_value, 0.0, 1.0) * float(SEGMENTS) - 0.001)
		for i in lit:
			draw_rect(Rect2(x0 + float(i) * (seg_w + gap), inner.position.y, seg_w, inner.size.y), color)
	_draw_row_text(y, h, cols, title, text, live)
func _draw_stack_row(y: float, cols: Dictionary) -> void:
	var threshold := float(_unit.max_hp) * Tuning.THRESHOLD_FRACTION
	var armor_shred_progress := _unit.physical_impact_pool / threshold if threshold > 0.0 else 0.0
	var fracture_progress := _unit.magic_impact_pool / threshold if threshold > 0.0 else 0.0
	_draw_stacks(y, cols, "SHRED", Palette.ARMOR_SHRED, _unit.armor_shred_stacks, armor_shred_progress)
	_draw_stacks(y + _row_h() + GAP, cols, "FRACT", Palette.FRACTURE, _unit.fracture_stacks, fracture_progress)
## One full-width row: title | MAX_STACKS equal pips | "n/max".
func _draw_stacks(y: float, cols: Dictionary, title: String, color: Color, stacks: int, progress: float) -> void:
	var h := _row_h()
	var pips := Tuning.MAX_STACKS
	_draw_row_text(y, h, cols, title, "%d/%d" % [stacks, pips], stacks > 0)
	var pip_gap := 2.0
	var rect := _bar_rect(y, h, cols)
	var pip_y := y if compact else y + 2.0
	var pip_h := h if compact else h - 4.0
	var pip_w := floorf((rect.size.x - pip_gap * float(pips - 1)) / float(pips))
	var total := pip_w * float(pips) + pip_gap * float(pips - 1)
	var start := rect.position.x + floorf((rect.size.x - total) * 0.5)
	for i in pips:
		var pip := Rect2(start + float(i) * (pip_w + pip_gap), pip_y, pip_w, pip_h)
		var inner := _draw_track(pip, true)
		if i < stacks:
			draw_rect(inner, color)
		elif i == stacks and progress > 0.0:
			# The pip being earned: partial fill = impact pool / threshold. Cleared at the unit's turn start.
			draw_rect(Rect2(inner.position, Vector2(floorf(inner.size.x * clampf(progress, 0.0, 1.0)), inner.size.y)), color)
## Title on the left, numbers on the right, both on the row's baseline. Compact rows have no text.
func _draw_row_text(y: float, h: float, cols: Dictionary, title: String, text: String, live: bool) -> void:
	if compact:
		return
	var font := get_theme_default_font()
	var baseline := y + floorf((h + font.get_ascent(FONT) - font.get_descent(FONT)) * 0.5)
	var color := Palette.INK if live else Palette.INK_LIGHT
	draw_string(font, Vector2(0.0, baseline), title, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT, color)
	var nums_w: float = cols["nums"]
	draw_string(font, Vector2(size.x - nums_w, baseline), text, HORIZONTAL_ALIGNMENT_RIGHT, nums_w - 4.0, FONT, color)
```
