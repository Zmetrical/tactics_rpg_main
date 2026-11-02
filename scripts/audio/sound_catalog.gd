extends RefCounted
## Every sound file in the game. To swap a sound, change its path here; no other code names a file.
## A cue with several files picks one at random each time it plays.
## Sources and licences: audio/CREDITS.md.

const SFX := {
	&"swing": [],
	&"arrow_release": [],
	&"spell_charge": [],
	&"spell_cast": [],
	&"spell_impact": [],
	&"spell_fizzle": [],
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
	&"explore": "res://audio/music/explore.ogg",
	&"combat": "res://audio/music/combat.ogg",
}

## Keys are the biome names (data/biomes/*.tres).
const AMBIENCE := {
	&"plains": "res://audio/ambience/plains.ogg",
	&"forest": "res://audio/ambience/forest.ogg",
	&"ridge": "res://audio/ambience/ridge.ogg",
}
