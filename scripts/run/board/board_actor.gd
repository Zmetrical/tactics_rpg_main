extends RefCounted
## A non-player actor on the dice board (overworld-board-design-v5.md 8, 9, 14): a rival party or a wandering monster group.
## The player is not an actor object: its party, gold and bag stay in RunState (existing screens read them) and its space in BoardState.
## Pure data; board_ai.gd moves them, power.gd fights for them. No RunState here (the headless sim runs without autoloads).

const RIVAL := &"rival"
const MONSTER := &"monster"

## One party member, the same fields RunState.PartyMember has that the board reads (unit_data, current_hp), plus the stub growth.
class Member extends RefCounted:
	var unit_data: Resource
	var member_name := ""
	var class_id: StringName = &""   # scripts/run/progression/classes.gd; empty = the unit's starting class
	var current_hp := 0
	var equipment = null       # Equipment (worn gear; rivals shop and auto-equip, rival spec 10)
	# Growth (rival spec v2 section 8): UnitData is shared, so levels live on the member.
	var level := 1
	var exp := 0
	var discipline_points := 0
	var stat_points := 0
	var rank_bonus := {}       # discipline id -> extra ranks
	var stat_bonus := {}       # &"str" .. &"wis" -> + mod
	var hp_bonus := 0

	func max_hp() -> int:
		var gear := int(equipment.total_defense(&"hp_bonus")) if equipment != null else 0
		return maxi(int(unit_data.max_hp) + hp_bonus + gear, 1)

var id := 0
var kind: StringName = RIVAL
var name := ""
var color := Color.WHITE
var space := -1
var came_from := -1
var party: Array = []           # Member
var gold := 0
var items: Array = []           # Item resources: keys (board_effect = key id), Sigils (sigil_<biome>), dice
var flask: Array = []           # charges per member
var out := false                # beaten: off the board for good (rivals) / removed (monsters)
var out_reason := ""
var depth := 0                  # monster groups: their depth band
var meet_player := false        # it moved onto the player's space: the fight starts on the player's next turn
var target := -1                # rival: the space it heads for (debug / summary)
var goal := ""                  # rival: intent line (summary)
var brain = null                # rival: scripts/run/rival/rival_brain.gd
var belief = null               # rival: scripts/run/rival/belief_map.gd (its own fog)
var personality = null          # rival: scripts/run/rival/personality.gd
var grudge := false             # the player chose to fight it (rival spec 12)
var spur_exit_round := -1       # the round it first stood outside its spawn spur (sim report)
var rng := RandomNumberGenerator.new()

func living() -> Array:
	return party.filter(func(m) -> bool: return m.current_hp > 0)

func is_alive() -> bool:
	return not out and (kind == MONSTER or not living().is_empty())

func sigils() -> int:
	var n := 0
	for it in items:
		if String(it.board_effect).begins_with("sigil_"):
			n += 1
	return n

func has_item(effect: StringName) -> bool:
	for it in items:
		if it.board_effect == effect:
			return true
	return false

func take_item(effect: StringName) -> bool:
	for i in items.size():
		if items[i].board_effect == effect:
			items.remove_at(i)
			return true
	return false

func hp_ratio() -> float:
	var cur := 0
	var mx := 0
	for m in party:
		cur += maxi(m.current_hp, 0)
		mx += m.max_hp()
	return float(cur) / float(maxi(mx, 1))
