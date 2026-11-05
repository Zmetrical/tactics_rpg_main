extends RefCounted
## Every sound file in the game. To swap a sound, change its path here; no other code names a file.
## A cue with several files picks one at random each time it plays.
## Sources and licences: audio/CREDITS.md.

const SFX := {
	&"swing": ["res://audio/sfx/swing_1.wav", "res://audio/sfx/swing_2.wav"],
	&"swing_blade": ["res://audio/sfx/swing_blade_1.wav", "res://audio/sfx/swing_blade_2.wav", "res://audio/sfx/swing_blade_3.wav"],
	&"swing_heavy": ["res://audio/sfx/swing_heavy_1.wav", "res://audio/sfx/swing_heavy_2.wav", "res://audio/sfx/swing_heavy_3.wav"],
	&"swing_spear": ["res://audio/sfx/swing_spear_1.wav", "res://audio/sfx/swing_spear_2.wav"],
	&"arrow_release": ["res://audio/sfx/arrow_release_1.wav", "res://audio/sfx/arrow_release_2.wav"],
	&"crossbow_release": ["res://audio/sfx/crossbow_release_1.wav", "res://audio/sfx/crossbow_release_2.wav"],
	&"impact_blade": ["res://audio/sfx/impact_blade_1.wav", "res://audio/sfx/impact_blade_2.wav", "res://audio/sfx/impact_blade_3.wav"],
	&"impact_axe": ["res://audio/sfx/impact_axe_1.wav", "res://audio/sfx/impact_axe_2.wav", "res://audio/sfx/impact_axe_3.wav"],
	&"impact_blunt": ["res://audio/sfx/impact_blunt_1.wav", "res://audio/sfx/impact_blunt_2.wav", "res://audio/sfx/impact_blunt_3.wav"],
	&"impact_spear": ["res://audio/sfx/impact_spear_1.wav", "res://audio/sfx/impact_spear_2.wav", "res://audio/sfx/impact_spear_3.wav"],
	&"impact_arrow": ["res://audio/sfx/impact_arrow_1.wav", "res://audio/sfx/impact_arrow_2.wav", "res://audio/sfx/impact_arrow_3.wav"],
	&"spell_charge": ["res://audio/sfx/spell_charge.ogg"],
	&"spell_cast": ["res://audio/sfx/spell_cast_1.ogg", "res://audio/sfx/spell_cast_2.ogg", "res://audio/sfx/spell_cast_3.ogg"],
	&"spell_impact": ["res://audio/sfx/spell_impact_1.ogg", "res://audio/sfx/spell_impact_2.ogg"],
	&"spell_fizzle": ["res://audio/sfx/spell_fizzle.ogg"],
	&"hit": ["res://audio/sfx/hit_1.wav", "res://audio/sfx/hit_2.wav", "res://audio/sfx/hit_3.wav", "res://audio/sfx/hit_4.wav", "res://audio/sfx/hit_5.wav"],
	&"crit": ["res://audio/sfx/crit_1.wav", "res://audio/sfx/crit_2.wav", "res://audio/sfx/crit_3.wav"],
	&"miss": ["res://audio/sfx/miss_1.wav", "res://audio/sfx/miss_2.wav", "res://audio/sfx/miss_3.wav"],
	&"kill": ["res://audio/sfx/kill_1.wav", "res://audio/sfx/kill_2.wav"],
	&"footstep": ["res://audio/sfx/footstep_1.ogg", "res://audio/sfx/footstep_2.ogg", "res://audio/sfx/footstep_3.ogg", "res://audio/sfx/footstep_4.ogg", "res://audio/sfx/footstep_5.ogg", "res://audio/sfx/footstep_6.ogg"],
	&"ui_click": ["res://audio/sfx/ui_click_1.wav", "res://audio/sfx/ui_click_2.wav"],
	&"ui_hover": ["res://audio/sfx/ui_hover.wav"],
	&"ui_back": ["res://audio/sfx/ui_back.wav"],
	&"ui_error": ["res://audio/sfx/ui_error.wav"],
	&"ui_turn": ["res://audio/sfx/ui_turn.wav"],
	&"ui_equip": ["res://audio/sfx/ui_equip_1.wav", "res://audio/sfx/ui_equip_2.wav"],
	&"ui_pickup": ["res://audio/sfx/ui_pickup.wav"],
	&"ui_gold": ["res://audio/sfx/ui_gold_1.wav", "res://audio/sfx/ui_gold_2.wav"],
	# The ability card. Stand-ins borrowed from the UI sounds until it has its own.
	&"card_deal": ["res://audio/sfx/ui_equip_1.wav", "res://audio/sfx/ui_equip_2.wav"],
	&"card_return": ["res://audio/sfx/ui_back.wav"],
	&"card_spend": ["res://audio/sfx/ui_gold_1.wav", "res://audio/sfx/ui_gold_2.wav"],
	&"energy_gain": ["res://audio/sfx/ui_pickup.wav"],
	&"ap_tick": ["res://audio/sfx/ui_click_1.wav"],
	&"text_blip": ["res://audio/sfx/ui_hover.wav"],
	&"dice_land": ["res://audio/sfx/ui_click_2.wav"],
}

## dB added when a cue plays, for files not levelled by scripts/tools/build_sfx.py. Absent means 0.
const GAIN_DB := {
	&"footstep": -10.0,
	&"text_blip": -9.0,
	&"miss": -5.0,
	&"spell_charge": 4.0,
	&"spell_cast": 3.0,
	&"spell_impact": 10.0,
	&"spell_fizzle": 12.0,
}

const MUSIC := {
	&"explore": "res://audio/music/explore.wav",
	&"combat": "res://audio/music/combat.wav",
}

## Keys are the biome names (data/biomes/*.tres).
const AMBIENCE := {
	&"plains": "res://audio/ambience/plains.ogg",
	&"forest": "res://audio/ambience/forest.mp3",
	&"ridge": "res://audio/ambience/ridge.ogg",
}
