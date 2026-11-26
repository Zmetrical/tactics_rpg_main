extends Node
## What a ScreenHost (scripts/explore/screen_host.gd) needs from its view, for a fight that is not inside exploration (the
## combat preview, a standalone battle): the stage, the battle view, and the player's units (owner, 2026-11-19: "why does this
## still exist if we already have a spatial UI" — the old equipment window was the fallback there). Only the fight path of
## the host is used: open_in_fight, a member's panels beside them, close.

var stage   # Stage3D
var battle_view   # BattleView
var units: Array = []          # the player's living units, in order: the host cycles member panels through them
var member_index: Array = []   # party index -> units index; here they are the same
var selected := 0
var trail := Trail.new()

class Trail:
	var leader := 0

## The player's side as it stands now.
func refresh(battle) -> void:
	units = battle.units.filter(func(u) -> bool: return u.side == 0 and u.is_alive())
	member_index = range(units.size())
