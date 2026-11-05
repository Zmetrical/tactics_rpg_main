extends Node
## Autoload "RunState". Everything that lives for one run. No rendering.

const Inventory = preload("res://scripts/inventory/inventory.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")

const Classes = preload("res://scripts/progression/classes.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Recruits = preload("res://data/run/recruits.gd")

class PartyMember extends RefCounted:
	var unit_data: UnitData
	var member_name := ""
	var class_id: StringName = &""   # scripts/progression/classes.gd; empty = the unit's starting class
	var current_hp: int = 0
	var equipment: Equipment
	# Growth (rival spec v2 section 8): UnitData is shared, so levels live on the member.
	var level := 1
	var exp := 0
	var discipline_points := 0
	var stat_points := 0
	var rank_bonus := {}       # discipline id -> extra ranks
	var stat_bonus := {}       # &"str" .. &"wis" -> + mod
	var hp_bonus := 0
	# Builds (docs/decisions/direction/2026-11-02-demo-direction.md). null = a member from an older save: it knows what its ranks allow, as it did.
	var known_skills = null    # Array of skill ids the player picked
	var memory = null          # Array of ability names in memory slots; null = the default fill
	var skill_picks := 0       # picks owed: 1 to start, 1 per level
	var growth_note := ""      # what the last levels rolled, shown on the next level-up card
	var benched := false       # waits at the campfire last rested (ExploreState.bench_camp), out of the field

	func max_hp() -> int:
		return int(unit_data.max_hp) + hp_bonus

## Who is out on the road: everyone not on the bench.
func field_party() -> Array:
	return party.filter(func(m) -> bool: return not m.benched)

func bench_party() -> Array:
	return party.filter(func(m) -> bool: return m.benched)

var seed: int = 0
var rng := RandomNumberGenerator.new()
var gold: int = 0
var party: Array[PartyMember] = []
var bag: Inventory = Inventory.new()
## Filled in a later phase.
var map = null
var current_node = null
## Dice board (scripts/board/board_state.gd), null on the old layered map. Created by run_map_view with the board.
var board = null
## Exploration mode (docs/exploration/exploration_mode.md): the ExploreWorld (scripts/explore/explore_world.gd) and the ExploreState
## (scripts/explore/explore_state.gd). null until the exploration scene first opens; scripts/explore/explore_session.gd fills them.
var explore_world = null
var explore = null
## A fight that is not a map room (an AMBUSH space): a transient RunMap.MapNode the battle / reward screens read instead of
## map.nodes[current_node]. null = the room at current_node.
var encounter_node = null
## Why the run ended in a defeat other than a wipe (board: "Rival Kael claimed the throne."), "" = none.
var end_reason := ""
var active := false
var difficulty := 0            # fixed for the run; saved with it
var next_difficulty := 0       # the title screen's choice for the next run
var next_start_item := ""      # the title screen's starting gear for the next run

func new_run(p_seed: int) -> void:
	difficulty = next_difficulty
	EncounterBuilder.difficulty = difficulty
	seed = p_seed
	rng = RandomNumberGenerator.new()
	rng.seed = seed
	gold = RunTuning.START_GOLD
	bag = Inventory.new()
	map = null
	current_node = null
	board = null
	explore_world = null
	explore = null
	encounter_node = null
	end_reason = ""
	party = []
	for path in RunTuning.STARTING_PARTY:
		var member := PartyMember.new()
		member.unit_data = load(path)
		member.member_name = Recruits.STARTING.get(path, "")
		member.current_hp = member.unit_data.max_hp
		member.known_skills = []
		member.skill_picks = 1
		member.equipment = Equipment.new()
		Classes.apply_limits(member.equipment, Classes.id_of(member))
		for item in member.unit_data.starting_equipment:
			member.equipment.try_equip(item)
		party.append(member)
	if next_start_item != "":
		bag.add((load(next_start_item) as Resource).duplicate())
	active = true

## Hands `item` to `unit` (anything with .equipment) in its first free slot, else the stash; null unit = the stash.
## False when both are full.
func give(unit, item: Resource) -> bool:
	if unit != null:
		var slot: int = unit.equipment.first_free_for(item)
		if slot != Equipment.Slot.NONE and unit.equipment.try_equip(item, slot).ok:
			return true
	return bag.add(item) != null

## The node the current fight / shop is about: encounter_node when set (board AMBUSH), else the room at current_node, else null.
func node_for_encounter():
	if encounter_node != null:
		return encounter_node
	if map != null and current_node != null:
		return map.nodes[int(current_node)]
	return null

func end_run() -> void:
	active = false
