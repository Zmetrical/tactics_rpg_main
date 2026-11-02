extends RefCounted
## Every sound file in the game. To swap a sound, change its path here; no other code names a file.
## A cue with several files picks one at random each time it plays.
## Sources and licences: audio/CREDITS.md.

const SFX := {
	&"swing": ["res://audio/sfx/swing_1.wav", "res://audio/sfx/swing_2.wav"],
	&"arrow_release": ["res://audio/sfx/arrow_release.wav"],
	&"spell_charge": ["res://audio/sfx/spell_charge.ogg"],
	&"spell_cast": ["res://audio/sfx/spell_cast_1.ogg", "res://audio/sfx/spell_cast_2.ogg", "res://audio/sfx/spell_cast_3.ogg"],
	&"spell_impact": ["res://audio/sfx/spell_impact_1.ogg", "res://audio/sfx/spell_impact_2.ogg"],
	&"spell_fizzle": ["res://audio/sfx/spell_fizzle.ogg"],
	&"hit": ["res://audio/sfx/hit_1.wav", "res://audio/sfx/hit_2.wav", "res://audio/sfx/hit_3.wav", "res://audio/sfx/hit_4.wav", "res://audio/sfx/hit_5.wav"],
	&"crit": ["res://audio/sfx/crit_1.wav", "res://audio/sfx/crit_2.wav", "res://audio/sfx/crit_3.wav"],
	&"miss": ["res://audio/sfx/miss_1.wav", "res://audio/sfx/miss_2.wav", "res://audio/sfx/miss_3.wav"],
	&"kill": ["res://audio/sfx/kill_1.wav", "res://audio/sfx/kill_2.wav"],
	&"hurt_ally": ["res://audio/sfx/hurt_ally.wav"],
	&"footstep": ["res://audio/sfx/footstep_1.ogg", "res://audio/sfx/footstep_2.ogg", "res://audio/sfx/footstep_3.ogg", "res://audio/sfx/footstep_4.ogg", "res://audio/sfx/footstep_5.ogg", "res://audio/sfx/footstep_6.ogg"],
	&"ui_click": ["res://audio/sfx/ui_click.wav"],
	&"ui_hover": ["res://audio/sfx/ui_hover.wav"],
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
