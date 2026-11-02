extends SceneTree
## godot --headless --path . -s res://scripts/tools/surface_test.gd  (roadmap Phase 5). Expect FAILS 0.
## Surfaces, reactions, magic reading the ground, burning props, the AI on the ground, scene opportunities, healing. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const AiRoles = preload("res://scripts/battle/ai_roles.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Battlefield = preload("res://scripts/battle/battlefield.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

const W := 12
const H := 10

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_field()
	_test_props()
	_test_magic_condition()
	_test_battle_ground()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _grid() -> Grid:
	var g := Grid.new()
	for x in W:
		for y in H:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _item(file: String) -> Item:
	return load("res://data/items/%s.tres" % file)

func _unit(file: String, side: int, cell: Vector2i, weapon: String = "") -> Unit:
	var data: Resource = load("res://data/units/%s.tres" % file).duplicate()
	var u := Unit.new(data, side, cell)
	u.movement = u.move_range
	u.ap = u.max_ap
	if weapon != "":
		u.equipment.mods.assign([5, 5, 5, 5, 5])
		u.equipment.unequip(Equipment.Slot.MAIN_HAND)
		u.equipment.try_equip(_item(weapon), Equipment.Slot.MAIN_HAND)
	return u

func _battle(units: Array, g: Grid = null) -> Battle:
	var typed: Array[Unit] = []
	typed.assign(units)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var b := Battle.new(g if g != null else _grid(), typed, rng)
	for u: Unit in typed:
		u.height = b.grid.height_at(u.cell)
	return b

func _line(from: Vector2i, n: int) -> Array:
	var out := []
	for i in n:
		out.append(from + Vector2i(i, 0))
	return out

func _ticks(f: Battlefield, n: int) -> void:
	for i in n:
		f.tick()

func _test_field() -> void:
	var f := Battlefield.new(_grid())
	f.apply(&"oil", _line(Vector2i(2, 2), 4))
	f.apply(&"fire", [Vector2i(2, 2)])
	_check("oil_burns_through_everything_connected", f.connected(Vector2i(2, 2), &"fire").size() == 4)
	f = Battlefield.new(_grid())
	f.apply(&"fire", [Vector2i(5, 5)])
	_check("fire_does_not_spread_on_bare_ground", f.tiles.size() == 1)
	_ticks(f, 200)
	_check("fire burns out", f.surface_at(Vector2i(5, 5)) == &"")
	f = Battlefield.new(_grid())
	f.apply(&"water", [Vector2i(1, 1)])
	f.apply(&"fire", [Vector2i(1, 1)])
	_check("fire_on_water_leaves_smoke", f.surface_at(Vector2i(1, 1)) == &"smoke")
	f.apply(&"wind", [Vector2i(1, 1)])
	_check("wind_clears_smoke", f.surface_at(Vector2i(1, 1)) == &"")
	f.apply(&"water", [Vector2i(1, 1)])
	f.apply(&"cold", [Vector2i(1, 1)])
	_check("cold_freezes_water", f.surface_at(Vector2i(1, 1)) == &"ice")
	f.apply(&"fire", [Vector2i(1, 1)])
	_check("fire_melts_ice", f.surface_at(Vector2i(1, 1)) == &"water")
	f.apply(&"cold", [Vector2i(7, 7)])
	_check("cold on bare ground leaves nothing", f.surface_at(Vector2i(7, 7)) == &"")
	f.apply(&"brambles", _line(Vector2i(3, 3), 3))
	f.apply(&"fire", [Vector2i(5, 3)])
	_check("fire_burns_connected_brambles", f.connected(Vector2i(3, 3), &"fire").size() == 3)
	f.apply(&"rubble", [Vector2i(8, 8)])
	_ticks(f, 500)
	_check("rubble_lasts_the_fight", f.surface_at(Vector2i(8, 8)) == &"rubble")
	f.apply(&"fire", [Vector2i(8, 8)])
	_check("fire doesn't burn rubble", f.surface_at(Vector2i(8, 8)) == &"rubble")
	f = Battlefield.new(_grid())
	f.apply(&"fire", [Vector2i(4, 4)])
	f.apply(&"wind", [Vector2i(4, 4)], Vector2i(1, 0))
	_check("wind_pushes_fire", f.surface_at(Vector2i(5, 4)) == &"fire" and f.surface_at(Vector2i(4, 4)) == &"")
	f = Battlefield.new(_grid())
	f.apply(&"rubble", [Vector2i(1, 0)])
	f.apply(&"oil", [Vector2i(2, 0)])
	var d: Dictionary = f.grid.reach(Vector2i.ZERO, 3, 1, {}, f.move_costs())["dist"]
	_check("slow_surfaces_cost_more_move", d[Vector2i(1, 0)] == 2 and d.has(Vector2i(0, 3)) and not d.has(Vector2i(3, 0)))
	_check("reach with no costs is unchanged", f.grid.reach(Vector2i.ZERO, 3, 1, {})["dist"][Vector2i(3, 0)] == 3)
	f.apply(&"water", [Vector2i(9, 9)])
	_check("hover info: rounds left", f.rounds_left(Vector2i(9, 9)) == 3 and f.rounds_left(Vector2i(0, 9)) == 0)

func _test_props() -> void:
	_check("material_from_scene_name", Battlefield.material_of("res://x/syn_fence_01.tscn") == &"wood" and Battlefield.material_of("res://x/syn_hay_bale_01.tscn") == &"cloth" and Battlefield.material_of("res://x/syn_bush_01.tscn") == &"living" and Battlefield.material_of("res://x/syn_castle_wall_01.tscn") == &"")
	var g := _grid()
	g.add_prop(1, [Vector2i(5, 5)], true, true, true)
	g.add_prop(2, [Vector2i(7, 5)], true, true, true)
	g.add_prop(3, [Vector2i(9, 5)], true, true, true)
	var f := Battlefield.new(g)
	f.register_props([
		{"id": 1, "cells": [Vector2i(5, 5)], "targetable": true, "scene_path": "res://syn_fence_01.tscn"},
		{"id": 2, "cells": [Vector2i(7, 5)], "targetable": true, "scene_path": "res://syn_castle_wall_01.tscn"},
		{"id": 3, "cells": [Vector2i(9, 5)], "targetable": false, "scene_path": "res://syn_fence_02.tscn"},
	])
	_check("stone_and_frame_props_are_not_burnable", f.props.has(1) and not f.props.has(2) and not f.props.has(3))
	f.apply(&"fire", [Vector2i(5, 4)])
	_check("fire_lights_a_wooden_prop_beside_it", f.is_burning(1))
	_ticks(f, 2 * Battlefield.ROUND_TICKS - 1)
	_check("still standing while it burns", g.blocked.has(Vector2i(5, 5)))
	f.tick()
	_check("burnt_prop_opens_the_path", not g.blocked.has(Vector2i(5, 5)) and g.is_open(Vector2i(5, 5)))
	g = _grid()
	g.add_prop(1, [Vector2i(5, 5)], true, true, true)
	f = Battlefield.new(g)
	f.register_props([{"id": 1, "cells": [Vector2i(5, 5)], "targetable": true, "scene_path": "res://syn_hay_bale_01.tscn"}])
	f.ignite_prop(1)
	_check("cloth_lights_its_neighbours", f.surface_at(Vector2i(5, 4)) == &"fire" and f.surface_at(Vector2i(6, 5)) == &"fire")

func _test_magic_condition() -> void:
	var a := _unit("mage", Unit.Side.PLAYER, Vector2i(1, 0))
	var t := _unit("goblin", Unit.Side.ENEMY, Vector2i(0, 0))
	var drench := SkillCatalog.by_id(&"drench")
	var arc := SkillCatalog.by_id(&"flame_arc")
	_check("magic_needs_the_ground: bare", Rules.weapon_condition(a, t, arc, [a, t]) == "")
	t.statuses[&"wet"] = 2
	_check("wet_no_longer_gives_advantage", Rules.weapon_condition(a, t, drench, [a, t]) == "")
	t.standing_on = &"oil"
	_check("cinder_reads_oil", Rules.weapon_condition(a, t, arc, [a, t]) != "")
	_check("torrent_ignores_oil", Rules.weapon_condition(a, t, drench, [a, t]) == "")
	t.standing_on = &"water"
	_check("torrent_reads_water", Rules.weapon_condition(a, t, drench, [a, t]) != "")
	var sworded := _unit("mage", Unit.Side.PLAYER, Vector2i(1, 0), "longsword")
	_check("any_weapon_can_cast_with_the_condition", Rules.weapon_condition(sworded, t, drench, [sworded, t]) != "")
	sworded.equipment.unequip(Equipment.Slot.MAIN_HAND)
	_check("no_weapon_still_has_the_condition", Rules.weapon_condition(sworded, t, drench, [sworded, t]) != "")
	var knight := _unit("fighter", Unit.Side.PLAYER, Vector2i(1, 0))
	t.hp -= 1
	t.standing_on = &"oil"
	_check("physical_ignores_the_ground", Rules.weapon_condition(knight, t, knight.equipment.get_item(Equipment.Slot.MAIN_HAND).ability, [knight, t]) == "")
	var c := _unit("mage", Unit.Side.PLAYER, Vector2i(1, 0), "ember_staff")
	c.mods.assign([0, 0, 0, 4, 0])
	_check("staff_scales_its_own_school_at_B", Rules.scaling_bonus(c, arc) == 4)
	var ice := SkillCatalog.by_id(&"glacial_spike")
	_check("staff_scales_other_schools_at_its_own_grade", Rules.scaling_bonus(c, ice) == 3)
	var d := _unit("mage", Unit.Side.PLAYER, Vector2i(1, 0), "shortsword")
	d.mods.assign([0, 0, 0, 4, 0])
	_check("non_staff_keeps_its_grade", Rules.scaling_bonus(d, arc) == 2 or Rules.scaling_bonus(d, arc) == 3)

func _test_battle_ground() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	var a := _unit("mage", P, Vector2i(1, 5))
	a.set_discipline_rank(&"torrent", 2)
	a.learn(SkillCatalog.by_id(&"drench"))
	var t := _unit("orc", E, Vector2i(3, 5))
	var b := _battle([a, t])
	b.current = a
	b.use_ability(a, SkillCatalog.by_id(&"drench"), t.cell)
	_check("drench_leaves_water", b.field.surface_at(t.cell) == &"water")
	_check("units_know_their_ground", t.standing_on == &"water")
	b.field.apply(&"fire", [Vector2i(2, 5)])
	b._ground_changed()
	var hp := a.hp
	b.current = a
	a.movement = 4
	await_move(b, a, Vector2i(2, 5))
	_check("fire_burns_on_entry", a.hp < hp and a.standing_on == &"fire")
	# Turn start
	a = _unit("fighter", P, Vector2i(1, 1))
	t = _unit("orc", E, Vector2i(9, 9))
	b = _battle([a, t])
	b.field.apply(&"fire", [a.cell])
	b._ground_changed()
	hp = a.hp
	b._begin_turn(a)
	_check("fire_burns_at_turn_start", a.hp < hp)
	a = _unit("fighter", P, Vector2i(1, 1))
	t = _unit("orc", E, Vector2i(9, 9))
	b = _battle([a, t])
	b.field.apply(&"ice", [a.cell])
	b.field.tiles[a.cell] = {"id": &"ice", "ticks": 20}
	b._ground_changed()
	b._begin_turn(a)
	_check("ice_exposes_who_stops_on_it", a.has_status(&"exposed"))
	# Brambles and water on entry
	a = _unit("fighter", P, Vector2i(1, 1))
	b = _battle([a, _unit("orc", E, Vector2i(9, 9))])
	b.field.apply(&"brambles", [Vector2i(2, 1)])
	b._ground_changed()
	b.current = a
	await_move(b, a, Vector2i(2, 1))
	_check("brambles_restrain_on_entry", a.has_status(&"restrained"))
	# Lightning through water
	var s := _unit("mage", P, Vector2i(1, 8))
	var w1 := _unit("orc", E, Vector2i(3, 8))
	var w2 := _unit("orc", E, Vector2i(7, 8))
	var dry := _unit("orc", E, Vector2i(7, 1))
	b = _battle([s, w1, w2, dry])
	b.field.apply(&"water", _line(Vector2i(3, 8), 5))
	var field_skill := SkillCatalog.by_id(&"static_field")
	var hit: Array = b.victims_at(s, field_skill, Vector2i(3, 8))
	_check("lightning_hits_all_connected_water", hit.has(w1) and hit.has(w2) and not hit.has(dry))
	# Fire on an empty tile still lands, and a charged skill too.
	var f := _unit("mage", P, Vector2i(1, 2))
	f.set_discipline_rank(&"cinder", 2)
	var pyre := SkillCatalog.by_id(&"pyre_burst")
	f.learn(pyre)
	f.ap = f.max_ap
	b = _battle([f, _unit("orc", E, Vector2i(9, 9))])
	b.current = f
	b.use_ability(f, pyre, Vector2i(3, 2))
	b._resolve_cast(b.pending_casts[0])
	_check("charged_skill_on_an_empty_tile_leaves_its_ground", b.field.surface_at(Vector2i(3, 2)) == &"fire")
	# Oil skill
	var oil := SkillCatalog.by_id(&"oil_flask")
	_check("oil_flask_exists_for_rank_1_ranger", oil != null and oil.requirements.get(&"ranger") == 1 and oil.ground == &"oil")
	# Riders
	for pair: Array in [[&"flame_arc", &"fire"], [&"glacial_spike", &"cold"], [&"static_field", &"lightning"], [&"vine_snare", &"brambles"], [&"rending_quake", &"rubble"], [&"gale_lance", &"wind"]]:
		_check("skill_rider: %s" % pair[0], SkillCatalog.by_id(pair[0]).ground == pair[1])

func await_move(b: Battle, u: Unit, cell: Vector2i) -> void:
	b.state = Battle.State.WAIT_INPUT
	b.move_unit(u, cell)
