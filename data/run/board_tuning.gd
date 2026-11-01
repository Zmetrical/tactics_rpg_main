extends RefCounted
## Every tunable number of the dice board (overworld-board-design-v5.md section 16). Consts only.
## Board code: scripts/run/board/. Map numbers that the old layered map shares stay in scripts/run/run_tuning.gd.

# --- Shape (3.2, 3.6) ---
const TRUNK_DEPTH := 9                 # d0..d8, 3 zones of 3 depths; difficulty band only, not the room count
const AREAS_PER_ZONE := 2
## Rooms per area archetype (gates not counted), inclusive range.
const AREA_ROOMS := {
	&"ring": Vector2i(5, 7),
	&"plaza": Vector2i(6, 9),
	&"gauntlet": Vector2i(4, 6),
	&"uneven_fork": Vector2i(6, 6),    # 2 short + 4 long
}
const ARCHETYPES: Array[StringName] = [&"ring", &"plaza", &"gauntlet", &"uneven_fork"]
const PLAZA_MAX := 2
const CENTER_ROADS := 2                 # north + south
const CENTER_ROAD_ROOMS := Vector2i(3, 4)
const CENTER_CROSS_LINKS := 2           # doors between a center road and the main road, per road
const SPUR_LEN := 4                     # rooms between the fork and the MINIBOSS (MINIBOSS is room 5)
const ELITE_SPURS := Vector2i(2, 3)
const LINKS_PER_SPUR := 1
const PASSAGE_SPACES := Vector2i(2, 3)  # shortcut / skip / lift / drop length
const LOCKS_TOTAL := Vector2i(2, 4)     # on LINKs, ring chords, elite spurs (the SKIP gate is extra)
const DROPS := 1
const HIDDEN_LINKS := 1
## Chance a gate room between two areas is a CAMPFIRE (the late junction always is).
const JUNCTION_CAMPFIRE_CHANCE := 0.35
const MAX_ATTEMPTS := 12
## Spread pass (board_generator._relax): rooms push apart below RELAX_SPACING (uv units, u scaled by RELAX_U_SCALE for the land's ~1.7:1
## aspect) and roads pull towards it, RELAX_STEPS times, so the anchors fill the land evenly instead of clumping. 0 steps = as designed.
const RELAX_STEPS := 120
const RELAX_SPACING := 0.12
const RELAX_U_SCALE := 1.7
const RELAX_RATE := 0.08
## Even density west to east (owner: "so much on the end while the beginning" is empty): every room's u moves this share of the way to its
## rank among all rooms (order kept, so the trunk still runs west to east and the shapes keep their sides).
const EVEN_U := 0.5
## Max road length (owner): a road longer than RELAX_SPACING x ROAD_MAX_SPAN (uv, u scaled) pulls its ends together in the spread pass.
const ROAD_MAX_SPAN := 1.4
const ROAD_PULL := 0.5

# --- Pacing (3.7, 16) ---
const TRUNK_SPACES_MIN := 40
const TRUNK_SPACES_MAX := 50
const SPUR_SPACES_MIN := 20
const SPUR_SPACES_MAX := 26
## The land is fixed and holds ~80 rooms, so many roads are short: a road with fewer spaces than this gets extra ones spread over its own
## cells (board_spaces.gd). Sigil spur roads ask for more (a spur is meant to be a long walk out and back).
const ROAD_MIN_SPACES := 2
const SPUR_ROAD_MIN_SPACES := 4
## Max road length in steps: a road keeps at most (its straight distance / SEG_SPACING) + this many spaces, however far its path winds.
const ROAD_MAX_SPACES_PAD := 2

# --- Dice (5.1) ---
const DIE_SIDES := 6
const SHORT_DIE_SIDES := 3
const SPD_BONUS_THRESHOLD := 12
const SPD_BONUS := 1

# --- Checks (6) ---
const DC_EASY := 10                     # depth 0..2
const DC_MEDIUM := 13                   # depth 3..5
const DC_HARD := 16                     # depth 6..8 and the castle
const REQ_STAT_BY_BAND: Array[int] = [2, 3, 4]
const REQ_RANK_BY_BAND: Array[int] = [1, 2, 3]
const TRAP_DAMAGE := 0.15               # fraction of max HP, never below 1 HP
const GOLD_SPACE_MIN := 8
const GOLD_SPACE_MAX := 15
const GOLD_DEPTH_SCALE := 0.15          # gold space x (1 + this * depth)
const SHRINE_HEAL := 0.2                # fraction of max HP, every living member

## Space types (4.1). Index = BoardGraph.SpaceType.
const SPACE_NAMES: Array[String] = ["Road", "Ambush", "Event", "Treasure", "Gold", "Trap", "Shrine"]
## Weights per depth band (0 = d0..d2, 1 = d3..d5, 2 = d6+): BLANK, AMBUSH, EVENT, TREASURE, GOLD, TRAP, SHRINE.
const SPACE_WEIGHTS := [
	[52, 8, 12, 8, 12, 4, 4],
	[46, 12, 12, 8, 10, 8, 4],
	[42, 14, 12, 8, 8, 12, 4],
]

# --- Wandering groups, rivals, flask, Abyss (sections 8-11; built in B7-B9) ---
const WANDER_GROUPS := 3
const WANDER_RESPAWN_ROUNDS := 4
const WANDER_SCALE_ROUNDS := 10
const NEAR_SPACES := 8
const FLASK_CHARGES_PER_UNIT := 1
const FLASK_HEAL := 0.5
const ABYSS_START_ROUND := 40
const ABYSS_SCALE_PER_ROUND := 0.05
const ABYSS_SCALE_MAX := 1.0

# --- Rivals (B9 greedy stub; spec 2 replaces the brain, keeps these parties) ---
## Name, colour, party (data/units), in rival order; rival i starts on the RIVAL_CAMP of spur BoardGraph.rival_spur[i].
const RIVALS := [
	{"name": "Kael", "color": Color("#c04848"), "party": ["res://data/units/fighter.tres", "res://data/units/orc.tres"]},
	{"name": "Mira", "color": Color("#3f9a5a"), "party": ["res://data/units/ranger.tres", "res://data/units/goblin_archer.tres"]},
	{"name": "Sable", "color": Color("#7b5ea7"), "party": ["res://data/units/ranger.tres", "res://data/units/mage.tres"]},
]
const RIVAL_START_GOLD := 50              # = RunTuning.START_GOLD
const RIVAL_FIGHT_MIN := 0.85             # win chance a greedy rival wants before it starts a fight it can choose
const RIVAL_REST_BELOW := 0.6             # HP share under which it heads for a campfire
const RIVAL_FLASK_BELOW := 0.45           # HP share under which it drinks before rolling
const RIVAL_WIN_HP := 4                   # stub growth per won fight: + max HP per member (spec 2: EXP and levels)
const RIVAL_WIN_OFF := 0.8                # stub growth per won fight: + offense per member
const MEET_FIGHT_MIN := 0.7               # a rival that walks onto the player attacks at or above this win chance, else passes by
const FIGHT_GOLD := 20                    # gold a won fight pays an AI (+ GOLD_PER_DEPTH x depth)
const GOLD_PER_DEPTH := 5
const WANDER_HUNT_RADIUS := 6             # spaces: a group leans towards actors this close
const WANDER_SPAWN_GAP := 4               # spaces kept from every actor when a group spawns
const WANDER_MIN_DEPTH := 2
const SIGIL_NAMES := {&"plains": "Plains Sigil", &"forest": "Forest Sigil", &"ridge": "Ridge Sigil"}

# --- View (run_map_view board mode) ---
const STEP_TIME := 0.38                 # seconds per space while the token walks (was 0.16: too fast to follow)
const STEP_PAUSE := 0.12                # beat on each space before the next step, so the count reads like a board game
const STEP_DETOUR_MAX := 2.5            # a step follows the road polyline unless that is this many times longer than the straight hop
const FOG_LOOKAHEAD := 2                # spaces ahead of the token the fog opens (so forks read before you reach them)
const AI_STEP_TIME := 0.12              # seconds per space of an animated rival / group turn (10.2)
const HEAR_SPACES := 15                 # a fogged AI battle this close is "heard" in the summary
