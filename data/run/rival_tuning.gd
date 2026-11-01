extends RefCounted
## Rival overworld AI tuning (rival spec v2 section 15). Consts only.

# --- Power / auto-resolve (6) ---
const AUTO_K := 2.5              # spec start 1.5; 2.0 after the B9 sim (1.5 left even fights a coin flip with permadeath on the line)
const LOSS_BASE := 0.35
const LOSS_MIN := 0.1
const LOSS_MAX := 0.8
## The enemy side by depth (power.gd enemy_power): 2 + depth / 4 enemies of this HP / offense, growing per depth.
const ENEMY_HP := 11.0
const ENEMY_HP_PER_DEPTH := 0.08
const ENEMY_OFF := 3.0
const ENEMY_OFF_PER_DEPTH := 0.25

# --- Planning (4) ---
const LOSS_WEIGHT := 30.0        # rounds: risk cost of a possible defeat
const OUT_COST_BASE := 100.0     # negotiation: losing = out of the race
const OUT_COST_PER_SIGIL := 40.0
const COMMIT_BONUS := 0.2
const REPLAN_ROUNDS := 3
const PLAN_MAX_DEPTH := 6
const PLAN_MAX_NODES := 250     # spec 2000; 250 keeps a replan near the 5 ms budget (GDScript) with move pruning and the heap
const PLAN_TARGETS := 6          # parameterized actions expand for this many relevant targets per kind
const EXPLORE_PENALTY := 2.0     # rounds
const EXPECTED_ROLL := 3.5
const GEAR_MIN_GAIN := 0.05      # share of party power
const STOP_MIN_UTILITY := 10.0
const IRREVERSIBLE_PENALTY := 4.0
const SEARCH_HIDDEN_VALUE := 6.0
const SIGHTING_RADIUS := 12      # spaces: a rival this close is "important knowledge" (replan)
const VISION := 3                # spaces an actor sees around itself (the player's fog lookahead + 1)
const POWER_UP_GROWTH := 0.12    # plan estimate: power after a won fight, x (1 + this)

# --- Negotiation (7) ---
const TOLL_BASE := 15
const TRUCE_ROUNDS := 5
const LOOT_GEAR_PICKS := 2
const GOLD_UTILITY := 0.1        # utility per gold x gold_value
const SIGIL_UTILITY := 60.0
const KEY_UTILITY := 10.0
const TIP_UTILITY := 8.0
const TRUCE_UTILITY_PER_ROUND := 4.0
const HP_UTILITY := 0.4
const ELIMINATE_UTILITY := 40.0  # a rival out of the race is worth this (x rivalry) to the winner: one less racer          # utility per expected HP lost x hp_value

# --- Economy (10) ---
const RIVAL_START_GOLD := 50     # = RunTuning.START_GOLD
const GEAR_PRICE_EST := 30       # plan estimate of a gear buy
