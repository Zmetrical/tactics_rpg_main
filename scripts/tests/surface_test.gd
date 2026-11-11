extends SceneTree
## godot --headless --path . -s res://scripts/tests/surface_test.gd  (roadmap Phase 5). Expect FAILS 0.
## Surfaces, reactions, magic reading the ground, burning props, the AI on the ground, scene opportunities, healing. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const AiRoles = preload("res://scripts/battle/ai_roles.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Battlefield = preload("res://scripts/battle/battlefield.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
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
	_test_ai_ground()
	_test_opportunities()
	_test_healing()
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
	u.ap = u.max_ap
	if weapon != "":
		u.equipment.unequip(Equipment.Slot.PRIMARY)
		u.equipment.try_equip(_item(weapon), Equipment.Slot.PRIMARY)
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
	var drench := SkillCatalog.by_id(&"saturate")   # a Torrent spell (Drench was cut on 2026-11-11)
	var arc := _fire_arc()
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
	sworded.equipment.unequip(Equipment.Slot.PRIMARY)
	_check("no_weapon_still_has_the_condition", Rules.weapon_condition(sworded, t, drench, [sworded, t]) != "")
	var knight := _unit("fighter", Unit.Side.PLAYER, Vector2i(1, 0))
	var beside := _unit("goblin", Unit.Side.ENEMY, Vector2i(-1, 0))   # so the sword's own condition is off
	t.standing_on = &"oil"
	_check("physical_ignores_the_ground", Rules.weapon_condition(knight, t, knight.equipment.get_item(Equipment.Slot.PRIMARY).ability, [knight, t, beside]) == "")
	var c := _unit("mage", Unit.Side.PLAYER, Vector2i(1, 0), "ember_staff")
	c.mods.assign([0, 0, 0, 4, 0])
	_check("staff_scales_its_own_school_at_B", Rules.scaling_bonus(c, arc) == 4)
	var ice := SkillCatalog.by_id(&"flash_freeze")
	_check("staff_scales_other_schools_at_its_own_grade", Rules.scaling_bonus(c, ice) == 3)
	var d := _unit("mage", Unit.Side.PLAYER, Vector2i(1, 0), "shortsword")
	d.mods.assign([0, 0, 0, 4, 0])
	_check("non_staff_keeps_its_grade", Rules.scaling_bonus(d, arc) == 2 or Rules.scaling_bonus(d, arc) == 3)

func _test_battle_ground() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	var a := _unit("mage", P, Vector2i(1, 5))
	a.set_discipline_rank(&"torrent", 2)
	var soak := SkillDef.new()   # leaves water on its target's tile (Drench was cut on 2026-11-11)
	soak.ground = &"water"
	soak.damage_dice = "1d4"
	soak.range_tiles = 6
	soak.damage_type = Ability.DamageType.MAGICAL
	soak.roll = Ability.Roll.AUTO
	var t := _unit("orc", E, Vector2i(3, 5))
	var b := _battle([a, t])
	b.current = a
	b.use_ability(a, soak, t.cell)
	_check("drench_leaves_water", b.field.surface_at(t.cell) == &"water")
	_check("units_know_their_ground", t.standing_on == &"water")
	b.field.apply(&"fire", [Vector2i(2, 5)])
	b._ground_changed()
	var hp := a.hp
	b.current = a
	a.ap = a.max_ap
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
	var field_skill := SkillDef.new()   # lightning ground on a tile (Static Field was cut on 2026-11-11)
	field_skill.ground = &"lightning"
	field_skill.area_radius = 1
	field_skill.damage_type = Ability.DamageType.MAGICAL
	var hit: Array = b.victims_at(s, field_skill, Vector2i(3, 8))
	_check("lightning_hits_all_connected_water", hit.has(w1) and hit.has(w2) and not hit.has(dry))
	# Fire on an empty tile still lands, and a charged skill too.
	var f := _unit("mage", P, Vector2i(1, 2))
	f.set_discipline_rank(&"cinder", 2)
	var pyre := _pyre()
	f.learn(pyre)
	f.ap = f.max_ap
	f.add_energy()
	f.add_energy()
	f.add_energy()
	b = _battle([f, _unit("orc", E, Vector2i(9, 9))])
	b.current = f
	b.use_ability(f, pyre, Vector2i(3, 2))
	b._resolve_cast(b.pending_casts[0])
	_check("charged_skill_on_an_empty_tile_leaves_its_ground", b.field.surface_at(Vector2i(3, 2)) == &"fire")
	# Oil skill
	_check("oil_flask_skill_cut_the_item_stays", SkillCatalog.by_id(&"oil_flask") == null and load("res://data/items/oil_flask.tres") != null)
	# Riders
	for pair: Array in [[&"thorn_touch", &"brambles"], [&"rending_quake", &"rubble"]]:
		_check("skill_rider: %s" % pair[0], SkillCatalog.by_id(pair[0]).ground == pair[1])

func await_move(b: Battle, u: Unit, cell: Vector2i) -> void:
	b.state = Battle.State.WAIT_INPUT
	b.move_unit(u, cell)

func _test_ai_ground() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	var a := _unit("orc", E, Vector2i(5, 5))
	var t := _unit("fighter", P, Vector2i(5, 7))
	var b := _battle([a, t])
	b.field.apply(&"fire", [Vector2i(5, 6)])
	b._ground_changed()
	var plan := AiBrain.plan_turn(b, a)
	_check("ai_avoids_standing_in_fire", plan["cell"] != Vector2i(5, 6) and b.field.surface_at(plan["cell"]) != &"fire")
	var g2 := _grid()
	var walker := _unit("orc", E, Vector2i(5, 2))
	var goal := _unit("fighter", P, Vector2i(5, 9))
	b = _battle([walker, goal], g2)
	b.field.apply(&"fire", [Vector2i(5, 3)])
	b._ground_changed()
	plan = AiBrain.plan_turn(b, walker)
	var route: Dictionary = g2.reach(walker.cell, walker.walk_budget(), walker.jump, b.occupied(walker), b.field.move_costs())
	var crossed := false
	for step: Vector2i in g2.path_to(route["prev"], walker.cell, plan["cell"]):
		crossed = crossed or b.field.surface_at(step) == &"fire"
	_check("ai_doesnt_walk_through_fire", not crossed)
	var c := _unit("hedge_mage", E, Vector2i(1, 5))
	var x := _unit("fighter", P, Vector2i(3, 5))
	var y := _unit("fighter", P, Vector2i(5, 5))
	b = _battle([c, x, y])
	var w := AiRoles.of(c)
	var arc := _fire_arc()
	var bare := AiBrain.action_value(b, c, c.cell, arc, x.cell, w)
	b.field.apply(&"oil", _line(Vector2i(3, 5), 3))
	b._ground_changed()
	_check("ai_values_lighting_oil_under_a_group", AiBrain.action_value(b, c, c.cell, arc, x.cell, w) > bare)
	var s := _unit("hedge_mage", E, Vector2i(1, 5))
	var o := _unit("fighter", P, Vector2i(3, 5))
	var friend := _unit("goblin", E, Vector2i(5, 5))
	b = _battle([s, o, friend])
	b.field.apply(&"oil", _line(Vector2i(3, 5), 3))
	b._ground_changed()
	var with_friend := AiBrain.action_value(b, s, s.cell, arc, o.cell, AiRoles.of(s))
	b.units.erase(friend)
	_check("ai_spares_allies_on_the_oil", with_friend < AiBrain.action_value(b, s, s.cell, arc, o.cell, AiRoles.of(s)))

func _op_records(scene: String, cell: Vector2i) -> Array:
	return [{"id": 1, "cells": [cell], "targetable": true, "scene_path": "res://%s.tscn" % scene}]

func _op_battle(scene: String, units: Array, cell: Vector2i) -> Battle:
	var g := _grid()
	g.add_prop(1, [cell], true, true, true)
	var b := _battle(units, g)
	b.setup_scene(_op_records(scene, cell), false)
	return b

func _test_opportunities() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	_check("scene_opportunity_from_name", Opportunities.op_for("syn_ballista.tscn") == &"fire_engine" and Opportunities.op_for("syn_barrel_stack_01.tscn") == &"spill_barrels" and Opportunities.op_for("syn_fence_01.tscn") == &"")
	_check("at_most_one_per_scene", Opportunities.find(_op_records("syn_ballista", Vector2i.ZERO) + _op_records("syn_hay_bale_01", Vector2i.ONE))["op"] == &"fire_engine")
	var a := _unit("fighter", P, Vector2i(4, 5))
	var far := _unit("orc", E, Vector2i(9, 2))
	var b := _op_battle("syn_ballista", [a, far], Vector2i(5, 5))
	var action: Ability = b.opportunity["ability"]
	b.current = a
	b._refresh_scene_action(a)
	_check("beside_the_object_offers_it", a.abilities.has(action))
	var away := _unit("fighter", P, Vector2i(0, 0))
	b._refresh_scene_action(away)
	_check("away_from_the_object_doesnt", not away.abilities.has(action))
	var ap := a.ap
	var hp := far.hp
	_check("engine_fires", b.use_ability(a, action, far.cell))
	_check("engine_costs_2_ap", is_equal_approx(a.ap, ap - 2.0))
	_check("engine_leaves_fire_and_hurts", b.field.surface_at(far.cell) == &"fire" and far.hp + far.physical_armor + far.magic_barrier <= hp + far.max_physical_armor + far.max_magic_barrier)
	_check("single_use", b.opportunity["used"] and not a.abilities.has(action))
	var u := _unit("fighter", P, Vector2i(4, 5))
	var near := _unit("orc", E, Vector2i(6, 5))
	b = _op_battle("syn_broken_wall_01", [u, near], Vector2i(5, 5))
	b.current = u
	b._refresh_scene_action(u)
	var gone := []
	b.prop_destroyed.connect(func(cells: Array) -> void: gone.append(cells))
	b.use_ability(u, b.opportunity["ability"], Vector2i(5, 5))
	_check("topple_removes_cover", b.grid.is_open(Vector2i(5, 5)) and gone.size() == 1)
	_check("topple_leaves_rubble_in_a_line", b.field.surface_at(Vector2i(6, 5)) == &"rubble" and b.field.surface_at(Vector2i(8, 5)) == &"rubble")
	u = _unit("fighter", P, Vector2i(4, 5))
	b = _op_battle("syn_barrel_stack_01", [u, _unit("orc", E, Vector2i(9, 9))], Vector2i(5, 5))
	b.current = u
	b._refresh_scene_action(u)
	b.use_ability(u, b.opportunity["ability"], Vector2i(5, 5))
	_check("spill_leaves_oil", b.field.surface_at(Vector2i(6, 5)) == &"oil" and b.field.surface_at(Vector2i(5, 3)) == &"oil")
	var g2 := _grid()
	g2.add_prop(1, [Vector2i(5, 5)], true, true, true)
	var b2 := _battle([_unit("fighter", P, Vector2i(4, 5)), _unit("orc", E, Vector2i(9, 9))], g2)
	b2.setup_scene(_op_records("syn_broken_wall_01", Vector2i(5, 5)), true)
	_check("used_state_keeps_a_toppled_wall_down", b2.grid.is_open(Vector2i(5, 5)) and b2.opportunity["used"])
	var e := _unit("orc", E, Vector2i(4, 5))
	var hero := _unit("fighter", P, Vector2i(10, 8))
	b = _op_battle("syn_ballista", [e, hero], Vector2i(5, 5))
	b.current = e
	b._refresh_scene_action(e)
	var plan := AiBrain.plan_turn(b, e)
	_check("enemies_use_it_too", plan["ability"] == b.opportunity["ability"] and plan["aim"] == hero.cell)

func _test_healing() -> void:
	var E := Unit.Side.ENEMY
	var P := Unit.Side.PLAYER
	var mend := SkillCatalog.by_id(&"triage")   # Mend and Cleanse were cut on 2026-11-12: Triage and Purge
	var cleanse := SkillCatalog.by_id(&"purge").at_tier(2)
	_check("triage_is_rank_1_verdant", mend != null and mend.requirements.get(&"verdant") == 1 and mend.heals)
	_check("purge_is_rank_2_verdant", cleanse != null and cleanse.requirements.get(&"verdant") == 2 and cleanse.purges == 2)
	var h := _unit("acolyte", P, Vector2i(2, 2))
	h.learn(mend)
	h.learn(cleanse)
	h.ap = h.max_ap
	for i in 4:
		h.add_energy()
	var w := _unit("fighter", P, Vector2i(3, 2))
	w.hp = 5
	var foe := _unit("orc", E, Vector2i(9, 9))
	var b := _battle([h, w, foe])
	_check("triage_heals_the_lowest_ally", b.victims_at(h, mend, w.cell) == [w] and b.victims_at(h, mend, foe.cell) == [w])
	b.current = h
	b.use_ability(h, mend, w.cell)
	_check("mend_restores_hp", w.hp > 5 and w.hp <= w.max_hp)
	w.hp = w.max_hp - 1
	h.ap = h.max_ap
	h.cooldowns.clear()
	b.use_ability(h, mend, w.cell)
	_check("healing_stops_at_max", w.hp <= w.max_hp)
	w.statuses[&"restrained"] = 2
	w.statuses[&"wet"] = 2
	h.ap = h.max_ap
	h.cooldowns.clear()
	for i in 4:
		h.add_energy()
	b.use_ability(h, cleanse, w.cell)
	_check("cleanse_removes_bad_statuses", not w.has_status(&"restrained") and not w.has_status(&"wet"))
	var p := _unit("war_priest", E, Vector2i(2, 2))
	var hurt := _unit("orc", E, Vector2i(3, 2))
	hurt.hp = 2
	p.add_energy()
	var plan := AiBrain.plan_turn(_battle([p, hurt, _unit("fighter", P, Vector2i(11, 9))]), p)
	_check("priest_heals_a_hurt_ally", plan["ability"] != null and Unit.root_of(plan["ability"]) == mend and plan["aim"] == hurt.cell)


## Flame Arc as it was, a fire area that reads Cinder's ground and catches allies (cut from the catalog on 2026-11-11).
func _fire_arc() -> SkillDef:
	var s := SkillDef.new()
	s.skill_id = &"test_flame_arc"
	s.display_name = "Test Flame Arc"
	s.discipline = &"cinder"
	s.roll = Ability.Roll.SAVE
	s.stat = Ability.Stat.INT
	s.save_stat = Ability.Stat.DEX
	s.damage_type = Ability.DamageType.MAGICAL
	s.damage_dice = "2d6"
	s.range_tiles = 2
	s.area_radius = 1
	s.cooldown_turns = 1
	s.ap_cost = 2.0
	s.ground = &"fire"
	return s


## Pyre Burst as it was: a charged fire area of Cinder's (cut from the catalog on 2026-11-12).
func _pyre() -> SkillDef:
	var s := SkillDef.new()
	s.skill_id = &"test_pyre_burst"
	s.display_name = "Test Pyre Burst"
	s.discipline = &"cinder"
	s.roll = Ability.Roll.SAVE
	s.stat = Ability.Stat.INT
	s.save_stat = Ability.Stat.DEX
	s.damage_type = Ability.DamageType.MAGICAL
	s.damage_dice = "3d6"
	s.range_tiles = 3
	s.area_radius = 2
	s.charge_speed = 18
	s.cooldown_turns = 4
	s.energy_cost = 3
	s.ap_cost = 2.0
	s.ground = &"fire"
	return s
