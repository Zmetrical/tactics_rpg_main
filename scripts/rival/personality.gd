extends Resource
## A rival's style (rival spec v2 section 3). Same planner, different weights. data/rivals/*.tres.

@export var display_name := ""
@export var color := Color.WHITE
## Unit resources of the starting party.
@export var party: Array[String] = []
## Goal -> weight (recover, power_up, gear_up, recruit, loot, fight_elite, open_route, explore, get_sigil, hunt_rival, win_race).
@export var goal_weights := {}
@export var fight_threshold := 0.65      # min win chance to start a fight
@export var extra_move_chance := 0.0     # exploration ticks: chance to move two locations instead of one
@export var risk_aversion := 1.0         # danger cost on paths
@export var gold_value := 1.0            # utility per gold
@export var time_value := 1.0            # utility per round saved
@export var rivalry := 1.0               # how much helping others costs (7.4)
@export var toll_greed := 1.0            # toll asked, x base
@export var deal_bias := 0.0             # added to deal acceptance
@export var plan_temperature := 0.12     # goal randomness (4.3)
## Level-up stat preference, in order.
@export var stat_prefs: Array[StringName] = []
## Dice item it buys at shops (10): &"double_die" / &"fixed_die" / &"" = none.
@export var dice_pref: StringName = &""

func weight(goal: StringName) -> float:
	return float(goal_weights.get(goal, goal_weights.get(String(goal), 1.0)))
