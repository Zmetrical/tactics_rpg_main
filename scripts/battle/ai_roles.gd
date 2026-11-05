extends RefCounted
## What each kind of enemy cares about (docs/decisions/combat/2026-11-02-enemies-that-think.md). One brain, different weights. Tune them here.

const DEFAULT := &"brawler"

## damage: per point of expected damage. kill: if the average hit finishes the target. wounded: x how hurt the target is.
## caster: the target has magic. height: per level stood on. safety: per point of expected damage next turn.
## approach (optional): per tile from the nearest hostile, when not acting; AiBrain.APPROACH if absent. AP buys a long walk, so a guard needs this to stay.
## stay_near: per adjacent ally. keep_away: per tile from the nearest hostile, up to AiBrain.KEEP_AWAY_CAP.
const ROLES := {
	&"brawler": {"damage": 1.0, "kill": 15.0, "wounded": 3.0, "caster": 0.0, "height": 1.0, "safety": 0.2, "stay_near": 0.0, "keep_away": 0.0},
	&"hunter": {"damage": 1.0, "kill": 20.0, "wounded": 10.0, "caster": 10.0, "height": 1.0, "safety": 0.3, "stay_near": 0.0, "keep_away": 0.0},
	&"coward": {"damage": 1.0, "kill": 15.0, "wounded": 5.0, "caster": 0.0, "height": 1.0, "safety": 1.0, "stay_near": 0.0, "keep_away": 0.0},
	&"marksman": {"damage": 1.0, "kill": 15.0, "wounded": 3.0, "caster": 3.0, "height": 6.0, "safety": 0.6, "stay_near": 0.0, "keep_away": 2.0},
	&"guard": {"damage": 0.8, "approach": 0.5, "kill": 10.0, "wounded": 2.0, "caster": 0.0, "height": 1.0, "safety": 0.1, "stay_near": 10.0, "keep_away": 0.0},
	&"caster": {"damage": 1.2, "kill": 15.0, "wounded": 3.0, "caster": 3.0, "height": 2.0, "safety": 0.8, "stay_near": 0.0, "keep_away": 3.0},
}

static func of(unit: Object) -> Dictionary:
	var role: StringName = unit.data.ai_role
	return ROLES[role] if ROLES.has(role) else ROLES[DEFAULT]
