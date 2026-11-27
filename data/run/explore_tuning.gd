extends RefCounted
## Exploration mode tunables (docs/exploration/exploration_mode.md section 16). E1 keys only so far; later phases add theirs here.

## true: new runs and every "map" return (title, shop, campfire, spoils) go to the exploration scene instead of the dice board.
const EXPLORE_MODE := true
## Seconds per tile while walking (leader and followers step together).
const EXPLORE_STEP_TIME := 0.16
## Fade out / in between locations.
const EXPLORE_FADE := 0.25
## Leaving a location waits until every member is within this many tiles of the leader (split members are called back).
const TRAIL_GATHER_DIST := 6
## Prop dropped on room exit strips no board link uses.

## Combat switch (10): camp enemies spot a member within this many tiles with line of sight.
const AGGRO_RADIUS := 4
## Tint the tiles a camp watches when a member comes within AGGRO_RADIUS + this.
const AGGRO_TINT_MARGIN := 2
## Attacking first: a member must be within this many tiles of the clicked enemy.
const SURPRISE_RANGE := 8
## Deployment zone: tiles within this of a party cell, never closer than DEPLOY_ENEMY_GAP to an enemy.
const DEPLOY_RADIUS := 3
const DEPLOY_ENEMY_GAP := 2

## Random encounters (11, D10): base chance per depth band (shallow / mid / deep), x DECAY per earlier visit, never under FLOOR;
## a won fight keeps the square quiet for SAFE_TICKS; the Abyss raises the chance by abyss() x ABYSS_ENC_MULT.
const ENC_BASE: Array[float] = [0.20, 0.28, 0.35]
const ENC_DECAY := 0.6
const ENC_FLOOR := 0.06
const SAFE_TICKS := 6
const ABYSS_ENC_MULT := 0.5
## Road encounters (docs/decisions/exploration/2026-11-17-road-encounters.md): a road between two stops loads at most this many
## scenes; its other squares are folded (passed without loading, still a tick each). scripts/explore/road_fold.gd.
const ROAD_SCENES_MAX := 2
## Ambush (a lair springs, a band hunts you): smaller deployment zone, enemies act first.
const AMBUSH_DEPLOY_RADIUS := 1
## Traps (12.3): a member this close to a hidden plate gives the party one WIS check per visit to notice it.
const TRAP_NOTICE_DIST := 2

## World time (9.1): one old dice-board round = this many ticks (BoardState.ticks_per_round; abyss, respawns, truces, sightings).
const ROUNDS_TO_TICKS := 4

## Seed salts (CORE determinism: seed ^ salt, integer hash).
const SALT_SCENE := 0xE5C3
const SALT_ENC := 0xE7C0

## Interactable placeholder looks (scripts/explore/interactable.gd): kind -> [[size, centre, colour], ...] in tile units, base on y = 0.
## Swap for real art later; only the look changes.
## Interactables shown with one of the owner's models (scenes/explore/props/<name>.tscn) in place of placeholder boxes. People are shown by
## an object they would stand at, never a figure (docs/ui/ui_game_readability.md). Unlisted kinds have no fitting model yet.
const INTERACT_LOOKS := {&"chest": "syn_chest", &"pouch": "syn_sack_01", &"cache": "syn_sack_stack_01", &"signpost": "syn_direction_sign_01", &"shrine": "syn_grave_cross", &"cracked_wall": "syn_broken_wall_01",
		&"traveller": "syn_firepit", &"trader": "syn_hand_cart_01", &"recruiter": "syn_battle_banner_01", &"quest_giver": "syn_quest_board", &"rubble": "syn_stone_stack_01", &"thick_bush": "syn_bush_cluster_01",
		&"gate": "syn_bar_gate", &"ward": "syn_iron_gate", &"sealed_door": "syn_door_boarding", &"lift": "syn_ladder", &"ledge": "syn_stone_stack_02", &"plate": "syn_stone_pile_01"}
## What the props a scene already has give when used (explore_content.gd). Each kind once per location.
const SEARCH_GOLD_MIN := 8
const SEARCH_GOLD_MAX := 20
const SEARCH_ITEM_CHANCE := 0.3
const WARM_HEAL := 0.15
const INTERACT_BOXES := {
	&"crystal": [[Vector3(0.45, 1.0, 0.45), Vector3(0.0, 0.5, 0.0), Color(0.85, 0.9, 0.92)]],   # a pale stone, about a person high
	# village doors and people: the building or the sprite is the look, so these draw nothing
	&"door_tavern": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]], &"door_shop": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]],
	&"door_smithy": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]],
	&"seat_up": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]],
	&"keeper_tavern": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]], &"keeper_shop": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]],
	&"keeper_smithy": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]], &"seat": [[Vector3.ZERO, Vector3.ZERO, Color.BLACK]],
}
## Kinds that start hidden (a trap plate is found by a passive check, 12.3).
const INTERACT_HIDDEN: Array[StringName] = [&"plate"]
