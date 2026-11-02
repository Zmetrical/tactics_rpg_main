extends RefCounted
## Exploration mode tunables (docs/exploration_mode.md section 16). E1 keys only so far; later phases add theirs here.

## true: new runs and every "map" return (title, shop, campfire, spoils) go to the exploration scene instead of the dice board.
const EXPLORE_MODE := true
## Seconds per tile while walking (leader and followers step together).
const EXPLORE_STEP_TIME := 0.16
## Fade out / in between locations.
const EXPLORE_FADE := 0.25
## Leaving a location waits until every member is within this many tiles of the leader (split members are called back).
const TRAIL_GATHER_DIST := 6
## Prop dropped on room exit strips no board link uses.
## Opening camera shot (docs/set_dressing_rules.md 12): rooms that play it on the first visit of a run, degrees it turns, seconds.
const OPENING_SHOT_ROOMS: Array[String] = ["elite", "miniboss", "hub", "shop", "castle_gate", "keep"]
const OPENING_SHOT_TURN := 75.0
const OPENING_SHOT_TIME := 2.6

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
## Interactables shown with one of the owner's models (scenes/explore/props/<name>.tscn) in place of placeholder boxes. Unlisted kinds have no fitting model yet.
const INTERACT_LOOKS := {&"chest": "syn_crate_01", &"pouch": "syn_sack_01", &"cache": "syn_sack_stack_01", &"signpost": "syn_direction_sign_01", &"shrine": "syn_grave_cross", &"cracked_wall": "syn_broken_wall_01"}
const INTERACT_BOXES := {
	&"crystal": [[Vector3(0.45, 1.0, 0.45), Vector3(0.0, 0.5, 0.0), Color(0.85, 0.9, 0.92)]],   # a pale stone, about a person high
	&"chest": [[Vector3(0.7, 0.45, 0.5), Vector3(0, 0.225, 0), Color("8a5a35")], [Vector3(0.74, 0.08, 0.54), Vector3(0, 0.47, 0), Color("c9a24a")]],
	&"pouch": [[Vector3(0.3, 0.3, 0.3), Vector3(0, 0.15, 0), Color("b08a4a")], [Vector3(0.12, 0.1, 0.12), Vector3(0, 0.35, 0), Color("6d4c2a")]],
	&"shrine": [[Vector3(0.8, 0.2, 0.8), Vector3(0, 0.1, 0), Color("9a9a9f")], [Vector3(0.3, 0.9, 0.3), Vector3(0, 0.65, 0), Color("bfc6d4")], [Vector3(0.2, 0.2, 0.2), Vector3(0, 1.2, 0), Color("9fe0ff")]],
	&"signpost": [[Vector3(0.12, 1.1, 0.12), Vector3(0, 0.55, 0), Color("6d4c2a")], [Vector3(0.6, 0.22, 0.08), Vector3(0.15, 0.95, 0), Color("c49a62")]],
	&"traveller": [[Vector3(0.4, 0.7, 0.3), Vector3(0, 0.35, 0), Color("7d6fa8")], [Vector3(0.28, 0.28, 0.28), Vector3(0, 0.85, 0), Color("e8c4a0")]],
	&"plate": [[Vector3(0.8, 0.06, 0.8), Vector3(0, 0.03, 0), Color("8a8a91")]],
	&"gate": [[Vector3(0.2, 1.6, 0.3), Vector3(-1.1, 0.8, 0), Color("8a8a91")], [Vector3(0.2, 1.6, 0.3), Vector3(1.1, 0.8, 0), Color("8a8a91")], [Vector3(2.0, 1.2, 0.12), Vector3(0, 0.6, 0), Color("6d4c2a")]],
	&"rubble": [[Vector3(2.6, 0.5, 0.9), Vector3(0, 0.25, 0), Color("9a9a9f")], [Vector3(0.8, 0.4, 0.6), Vector3(-0.6, 0.6, 0.1), Color("8a8a91")], [Vector3(0.7, 0.3, 0.5), Vector3(0.7, 0.55, -0.1), Color("a8a39a")]],
	&"ward": [[Vector3(2.6, 1.4, 0.15), Vector3(0, 0.7, 0), Color(0.55, 0.75, 1.0)], [Vector3(0.25, 1.6, 0.25), Vector3(-1.3, 0.8, 0), Color("9a9a9f")], [Vector3(0.25, 1.6, 0.25), Vector3(1.3, 0.8, 0), Color("9a9a9f")]],
	&"cracked_wall": [[Vector3(2.8, 1.4, 0.5), Vector3(0, 0.7, 0), Color("9a9a9f")], [Vector3(0.5, 0.9, 0.52), Vector3(0.2, 0.55, 0), Color("6f6f75")]],
	&"thick_bush": [[Vector3(2.8, 1.1, 0.9), Vector3(0, 0.55, 0), Color("4f7f4a")], [Vector3(1.2, 0.5, 0.8), Vector3(-0.4, 1.2, 0), Color("5f9356")]],
	&"sealed_door": [[Vector3(2.6, 1.6, 0.3), Vector3(0, 0.8, 0), Color("8a8a91")], [Vector3(1.6, 1.3, 0.34), Vector3(0, 0.65, 0), Color("5a4a3a")]],
	&"lift": [[Vector3(1.6, 0.15, 1.6), Vector3(0, 0.075, 0), Color("6d4c2a")], [Vector3(0.12, 2.0, 0.12), Vector3(-0.75, 1.0, -0.75), Color("6d4c2a")], [Vector3(0.12, 2.0, 0.12), Vector3(0.75, 1.0, -0.75), Color("6d4c2a")]],
	&"ledge": [[Vector3(2.6, 0.12, 0.6), Vector3(0, 0.06, 0), Color("c49a62")]],
	&"trader": [[Vector3(1.4, 0.7, 0.6), Vector3(0, 0.35, 0.3), Color("8a5a35")], [Vector3(0.4, 0.75, 0.3), Vector3(0, 0.38, -0.3), Color("b5654a")], [Vector3(0.28, 0.28, 0.28), Vector3(0, 0.9, -0.3), Color("e8c4a0")]],
	&"recruiter": [[Vector3(0.45, 0.8, 0.35), Vector3(0, 0.4, 0), Color("4a6fa8")], [Vector3(0.28, 0.28, 0.28), Vector3(0, 0.95, 0), Color("e8c4a0")], [Vector3(0.08, 1.3, 0.08), Vector3(0.35, 0.65, 0), Color("6d4c2a")]],
	&"quest_giver": [[Vector3(0.45, 0.8, 0.35), Vector3(0, 0.4, 0), Color("a8904a")], [Vector3(0.28, 0.28, 0.28), Vector3(0, 0.95, 0), Color("e8c4a0")], [Vector3(0.3, 0.3, 0.05), Vector3(0.35, 0.7, 0.2), Color("f2e6c8")]],
	&"cache": [[Vector3(0.6, 0.4, 0.6), Vector3(0, 0.2, 0), Color("7d6a4a")], [Vector3(0.7, 0.1, 0.7), Vector3(0, 0.45, 0), Color("5f5040")]],
}
## Kinds that start hidden (a trap plate is found by a passive check, 12.3).
const INTERACT_HIDDEN: Array[StringName] = [&"plate"]
