extends RefCounted
## EXP, levels and recruiting (rival spec v2 sections 8-9), shared by the player and the rivals. Consts only.

## EXP total needed for levels 1..8 (index = level - 1). Level cap = size.
const LEVEL_EXP: Array[int] = [0, 20, 50, 90, 140, 200, 270, 350]
const LEVEL_HP := 3                       # + max HP per level
const STAT_LEVELS: Array[int] = [3, 5, 7] # + 1 stat mod point at these levels
const EXP_DEPTH_SCALE := 0.25             # EXP x (1 + depth band x this)
## EXP per living unit by source (KO'd units get half). Rival: + RIVAL_EXP_PER_LEVEL x its average level.
## ambush = a road fight: 6 x 1.25 for folded road squares (docs/decisions/exploration/2026-11-17-road-encounters.md).
const EXP_BY_SOURCE := {&"ambush": 8, &"battle": 10, &"wander": 8, &"elite": 25, &"miniboss": 50, &"boss": 80, &"rival": 30}
const RIVAL_EXP_PER_LEVEL := 5

const PROMOTION_LEVEL := 4
const OUTSIDE_RANK_CAP := 1                # rank limit in the one discipline outside a class

const PARTY_CAP := 5
const FIELD_SIZE := 4                      # the rest wait on the bench (docs/decisions/direction/2026-11-02-demo-direction.md)
const BENCH_EXP_FACTOR := 0.5              # the bench hears about the fight; it wasn't there

## Random growth, Fire Emblem style: odds per level for each stat +1 by class, about 0.8 stats a level. A level that rolls nothing gives the
## class's best stat, so no level is empty. hp = odds of each of two extra HP on top of LEVEL_HP_BASE. Starting values for testing.
const LEVEL_HP_BASE := 2
const GROWTH := {
	&"fighter": {&"hp": 0.7, &"str": 0.45, &"dex": 0.15, &"con": 0.35, &"int": 0.0, &"wis": 0.05},
	&"knight": {&"hp": 0.9, &"str": 0.35, &"dex": 0.05, &"con": 0.5, &"int": 0.0, &"wis": 0.1},
	&"champion": {&"hp": 0.7, &"str": 0.55, &"dex": 0.25, &"con": 0.2, &"int": 0.0, &"wis": 0.0},
	&"scout": {&"hp": 0.4, &"str": 0.15, &"dex": 0.5, &"con": 0.1, &"int": 0.05, &"wis": 0.2},
	&"assassin": {&"hp": 0.35, &"str": 0.2, &"dex": 0.6, &"con": 0.05, &"int": 0.0, &"wis": 0.1},
	&"marksman": {&"hp": 0.45, &"str": 0.05, &"dex": 0.55, &"con": 0.15, &"int": 0.0, &"wis": 0.2},
	&"mage": {&"hp": 0.25, &"str": 0.0, &"dex": 0.1, &"con": 0.05, &"int": 0.55, &"wis": 0.2},
	&"battlemage": {&"hp": 0.55, &"str": 0.25, &"dex": 0.05, &"con": 0.2, &"int": 0.4, &"wis": 0.0},
	&"stormcaller": {&"hp": 0.25, &"str": 0.0, &"dex": 0.15, &"con": 0.0, &"int": 0.6, &"wis": 0.15},
	&"acolyte": {&"hp": 0.45, &"str": 0.05, &"dex": 0.0, &"con": 0.2, &"int": 0.15, &"wis": 0.5},
	&"druid": {&"hp": 0.4, &"str": 0.0, &"dex": 0.15, &"con": 0.05, &"int": 0.2, &"wis": 0.5},
	&"war_priest": {&"hp": 0.8, &"str": 0.25, &"dex": 0.0, &"con": 0.4, &"int": 0.0, &"wis": 0.35},
}
const RECRUIT_OFFERS := 2
const RECRUIT_BASE_PRICE := 40
const RECRUIT_PRICE_PER_LEVEL := 15
const RECRUIT_POOL: Array[String] = [
	"res://data/units/fighter.tres", "res://data/units/mage.tres", "res://data/units/ranger.tres", "res://data/units/acolyte.tres",
]
## Disciplines a level-up point can go to: all eight in Discipline.DEFS.
const DISCIPLINES: Array[StringName] = [&"warrior", &"rogue", &"ranger", &"tempest", &"torrent", &"cinder", &"verdant", &"tremor"]
