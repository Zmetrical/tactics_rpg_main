extends RefCounted
## A GOAP action bound to its target (rival spec v2 4.4). Plain data plus two callables the action set fills in:
## valid(state) -> bool (preconditions) and apply(state) -> Dictionary (a new state with the effects). Cost is in expected rounds plus risk,
## and may depend on the state (cost_fn(state) -> float; else `cost`).

var name: StringName = &""
var target := -1          # space id (travel / fight / rest / buy ...), -1 = none
var label := ""           # for the debug overlay / intent line, e.g. "travel_to elite (14)"
var cost := 1.0
var valid: Callable
var apply: Callable
var cost_fn: Callable

func cost_in(state: Dictionary) -> float:
	return float(cost_fn.call(state)) if cost_fn.is_valid() else cost
