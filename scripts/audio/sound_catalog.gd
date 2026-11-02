extends RefCounted
## Every sound file in the game. To swap a sound, change its path here; no other code names a file.
## A cue with several files picks one at random each time it plays.
## Sources and licences: audio/CREDITS.md.

const SFX := {
	&"swing": [],
	&"arrow_release": [],
	&"spell_charge": ["res://audio/sfx/spell_charge.ogg"],
	&"spell_cast": ["res://audio/sfx/spell_cast_1.ogg", "res://audio/sfx/spell_cast_2.ogg", "res://audio/sfx/spell_cast_3.ogg"],
	&"spell_impact": ["res://audio/sfx/spell_impact_1.ogg", "res://audio/sfx/spell_impact_2.ogg"],
	&"spell_fizzle": ["res://audio/sfx/spell_fizzle.ogg"],
	&"hit": [],
	&"crit": [],
	&"miss": [],
	&"kill": [],
	&"hurt_ally": [],
	&"footstep": [],
	&"ui_click": [],
	&"ui_hover": [],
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
