extends RefCounted
## A GOAP goal (rival spec v2 4.2): a name, its insistence now (0..100+, from the BeliefView) and the test of its desired state.

var name: StringName = &""
var insistence := 0.0
var satisfied: Callable   # (state: Dictionary) -> bool
var utility := 0.0        # insistence x personality weight x (1 + race pressure), filled by the brain
var possible := true      # false: no known way (no target known and nothing to explore)

func is_met(state: Dictionary) -> bool:
	return bool(satisfied.call(state))
