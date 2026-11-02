extends RefCounted
## EXP, levels and recruiting (rival spec v2 sections 8-9), shared by the player and the rivals. Consts only.

## EXP total needed for levels 1..8 (index = level - 1). Level cap = size.
const LEVEL_EXP: Array[int] = [0, 20, 50, 90, 140, 200, 270, 350]
const LEVEL_HP := 3                       # + max HP per level
const STAT_LEVELS: Array[int] = [3, 5, 7] # + 1 stat mod point at these levels
const EXP_DEPTH_SCALE := 0.25             # EXP x (1 + depth band x this)
## EXP per living unit by source (KO'd units get half). Rival: + RIVAL_EXP_PER_LEVEL x its average level.
const EXP_BY_SOURCE := {&"ambush": 6, &"battle": 10, &"wander": 8, &"elite": 25, &"miniboss": 50, &"boss": 80, &"rival": 30}
const RIVAL_EXP_PER_LEVEL := 5

const PROMOTION_LEVEL := 4
const OUTSIDE_RANK_CAP := 1                # rank limit in the one discipline outside a class

const PARTY_CAP := 5
const RECRUIT_OFFERS := 2
const RECRUIT_BASE_PRICE := 40
const RECRUIT_PRICE_PER_LEVEL := 15
const RECRUIT_POOL: Array[String] = [
	"res://data/units/fighter.tres", "res://data/units/mage.tres", "res://data/units/ranger.tres",
	"res://data/units/goblin.tres", "res://data/units/goblin_archer.tres", "res://data/units/orc.tres",
]
## Disciplines a level-up point can go to: all eight in Discipline.DEFS.
const DISCIPLINES: Array[StringName] = [&"warrior", &"rogue", &"ranger", &"tempest", &"torrent", &"cinder", &"verdant", &"tremor"]
