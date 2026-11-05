extends RefCounted
## The run's save file (docs/exploration/exploration_mode.md 15.3, D22): written at every location change and whenever the exploration scene
## settles, never mid-fight. user://run_save.dat (Godot text Variant format, var_to_str: ints, StringNames and vectors keep their
## types) + user://save/items/*.tres for items that only exist in memory (rolled loot, keys, Sigils). The world, the locations and
## the board graph are rebuilt from the seed (explore_session.gd). Rivals keep their party, place, gold and loot; their plans and
## fog are rebuilt on load (BoardAI._wake), so a loaded rival re-plans from what it sees.
const BoardState = preload("res://scripts/board/board_state.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const BoardAI = preload("res://scripts/board/board_ai.gd")
const ExploreState = preload("res://scripts/explore/explore_state.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const EncounterBuilder = preload("res://scripts/run/encounter_builder.gd")
const Recruits = preload("res://data/run/recruits.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const SaveMigration = preload("res://scripts/explore/save_migration.gd")

const PATH := "user://run_save.dat"
const ITEM_DIR := "user://save/items"
const VERSION := 2
const BACKUP_DIR := "user://save_v1_backup"

static var _item_n := 0
static var _item_paths := {}    # Item (in memory) -> user:// path, one file per item per save


static func has_save() -> bool:
	return FileAccess.file_exists(PATH)


static func delete() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


# --- Save ------------------------------------------------------------------------------------------------------------------

static func save() -> Error:
	if not RunState.active or RunState.board == null or RunState.explore == null:
		return ERR_UNAVAILABLE
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ITEM_DIR))
	for f in DirAccess.get_files_at(ITEM_DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ITEM_DIR + "/" + f))
	_item_n = 0
	_item_paths.clear()
	var st = RunState.board
	var party := []
	for m in RunState.party:
		party.append(_member(m))
	var bag := []
	for it in RunState.bag.items():
		bag.append(_item(it))
	var keys := []
	for it in RunState.bag.keys():
		keys.append(_item(it))
	var caches := {}
	for sid in st.caches:
		var c: Dictionary = st.caches[sid]
		var items := []
		for it in c["items"]:
			items.append(_item(it))
		caches[sid] = {"name": c["name"], "gold": c["gold"], "items": items}
	var crystals := {}
	for loc_id in st.crystals:
		var entries := []
		for e: Dictionary in st.crystals[loc_id]:
			var kept := []
			for it in e["items"]:
				kept.append(_item(it))
			entries.append({"name": e["name"], "cell": e["cell"], "items": kept})
		crystals[loc_id] = entries
	var actors := []
	for a in st.actors:
		actors.append(_actor(a))
	var d := {
		"version": VERSION, "seed": RunState.seed, "rng": RunState.rng.state, "gold": RunState.gold, "difficulty": RunState.difficulty, "end_reason": RunState.end_reason,
		"party": party, "bag": bag, "keys": keys,
		"board": st.to_dict(),
		"board_extra": {"quests_taken": st.quests_taken, "quests_done": st.quests_done, "caches": caches, "crystals": crystals, "truces": st.truces,
				"race_over": st.race_over, "wander_respawns": Array(st.wander_respawns), "next_actor_id": st.next_actor_id,
				"away_actor": st.away_actor},
		"actors": actors,
		"explore": RunState.explore.to_dict(),
	}
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(var_to_str(d))
	return OK


static func _item(it) -> String:
	if it == null:
		return ""
	if it.saves_by_path():
		return it.resource_path
	if _item_paths.has(it):
		return _item_paths[it]
	_item_n += 1
	var out := "%s/item_%d.tres" % [ITEM_DIR, _item_n]
	ResourceSaver.save(it, out)
	_item_paths[it] = out
	return out


static func _equipment(eq) -> Dictionary:
	var out := {}
	if eq == null:
		return out
	for slot in Equipment.ALL_SLOTS:
		var it = eq.get_item(slot)
		if it != null:
			out[slot] = _item(it)
	return out


static func _member(m) -> Dictionary:
	return {"unit": m.unit_data.resource_path, "hp": m.current_hp, "level": m.level, "exp": m.exp, "dp": m.discipline_points,
			"sp": m.stat_points, "rank": m.rank_bonus, "stat": m.stat_bonus, "hpb": m.hp_bonus, "equip": _equipment(m.equipment), "class": String(Classes.id_of(m)), "name": m.member_name,
			"known": m.get("known_skills"), "memory": m.get("memory"), "picks": m.get("skill_picks") if "skill_picks" in m else 0,
			"benched": m.get("benched") if "benched" in m else false, "growth": m.get("growth_note") if "growth_note" in m else ""}   # a rival's member has no picks


static func _actor(a) -> Dictionary:
	var items := []
	for it in a.items:
		items.append(_item(it))
	var party := []
	for m in a.party:
		party.append(_member(m))
	return {"id": a.id, "kind": a.kind, "name": a.name, "color": a.color, "space": a.space, "came_from": a.came_from, "gold": a.gold,
			"items": items, "flask": a.flask, "out": a.out, "out_reason": a.out_reason, "depth": a.depth, "meet": a.meet_player,
			"grudge": a.grudge, "spur_exit": a.spur_exit_round, "rng": a.rng.state, "party": party,
			"personality": a.personality.resource_path if a.personality != null else ""}


# --- Load ------------------------------------------------------------------------------------------------------------------

## Puts the saved run into RunState. The rivals' brains wait for the board graph: explore_session.ensure() calls restore_actors().
static func load_run() -> bool:
	if not has_save():
		return false
	var v: Variant = str_to_var(FileAccess.get_file_as_string(PATH))
	var version := int((v as Dictionary).get("version", 0)) if v is Dictionary else 0
	if version != 1 and version != VERSION:
		push_warning("run_save: unreadable or unknown save, ignored")
		return false
	var d: Dictionary = v
	if version == 1:
		var err := _backup_v1()
		if err != OK:   # the next save would overwrite the only copy, so don't start one
			push_error("run_save: could not back up the old save (%s), not loading it" % error_string(err))
			return false
		d = SaveMigration.migrate_v1(d, _load_item)
	RunState.new_run(int(d["seed"]))
	RunState.rng.state = int(d["rng"])
	RunState.gold = int(d["gold"])
	RunState.difficulty = int(d.get("difficulty", 0))
	EncounterBuilder.difficulty = RunState.difficulty
	RunState.end_reason = String(d["end_reason"])
	RunState.party.clear()
	var refused: Array = []
	for md: Dictionary in d["party"]:
		var m := RunState.PartyMember.new()
		for gear_entry: Dictionary in _fill_member(m, md):
			refused.append({"member": m, "entry": gear_entry})
		if m.member_name == "":   # an older save: a name by position, no rng
			m.member_name = Recruits.STARTING.get(String(md["unit"]), Recruits.spare_name(RunState.party.size()))
		RunState.party.append(m)
	RunState.bag = Inventory.new()
	for path: String in d["bag"] + d["keys"]:
		var it = _load_item(path)
		if it != null:
			RunState.bag.add(it)
	for r: Dictionary in refused:
		if RunState.bag.add(r["entry"]["item"]) == null:
			Classes.keep_worn(r["member"], r["entry"])
	var st := BoardState.new()
	st.from_dict(d["board"])
	var ex: Dictionary = d["board_extra"]
	st.quests_taken = ex["quests_taken"]
	st.quests_done = ex["quests_done"]
	st.truces = ex["truces"]
	st.race_over = String(ex["race_over"])
	st.wander_respawns.assign(ex["wander_respawns"])
	st.next_actor_id = int(ex["next_actor_id"])
	st.away_actor = int(ex["away_actor"])
	for sid in ex["caches"]:
		var c: Dictionary = ex["caches"][sid]
		var items := []
		for p in c["items"]:
			var it = _load_item(p)
			if it != null:
				items.append(it)
		st.caches[sid] = {"name": c["name"], "gold": c["gold"], "items": items}
	for loc_id in ex.get("crystals", {}):
		var entries := []
		for e: Dictionary in ex["crystals"][loc_id]:
			var kept := []
			for p in e["items"]:
				var it = _load_item(p)
				if it != null:
					kept.append(it)
			entries.append({"name": e["name"], "cell": e["cell"], "items": kept})
		st.crystals[int(loc_id)] = entries
	RunState.board = st
	var exs := ExploreState.new()
	exs.from_dict(d["explore"])
	RunState.explore = exs
	RunState.explore_world = null
	RunState.map = null
	RunState.set_meta(&"pending_actors", d["actors"])
	print("run_save: loaded seed %d, tick %d, location %d" % [RunState.seed, st.round, exs.location])
	return true


## The first load of a version 1 save copies it and its items aside. An existing backup is never overwritten.
static func _backup_v1() -> Error:
	var err := SaveMigration.backup_once("user://save", BACKUP_DIR)
	var dat := BACKUP_DIR.path_join(PATH.get_file())
	if err == OK and not FileAccess.file_exists(dat):
		err = DirAccess.copy_absolute(PATH, dat)
	return err


static func _load_item(path: String):
	if path.is_empty():
		return null
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE if path.begins_with("user://") else ResourceLoader.CACHE_MODE_REUSE)


## Returns the saved gear this member's class refuses, as Classes.restore_gear does; saves older than classes have no "class" key.
static func _fill_member(m, md: Dictionary) -> Array:
	m.unit_data = load(String(md["unit"]))
	m.class_id = StringName(String(md.get("class", "")))
	m.member_name = String(md.get("name", ""))
	m.current_hp = maxi(int(md["hp"]), 1)   # older saves could hold a fallen member: they stay alive, not a crystal
	m.level = int(md["level"])
	m.exp = int(md["exp"])
	m.discipline_points = int(md["dp"])
	m.stat_points = int(md["sp"])
	m.rank_bonus = md["rank"]
	m.stat_bonus = md["stat"]
	m.hp_bonus = int(md["hpb"])
	if "known_skills" in m:   # a rival's member has no picks
		m.known_skills = (md["known"] as Array).map(func(id) -> StringName: return StringName(String(id))) if md.get("known") != null else null   # older saves: null
		m.memory = md.get("memory")
		m.skill_picks = int(md.get("picks", 0))
		m.benched = bool(md.get("benched", false))
		m.growth_note = String(md.get("growth", ""))
	m.equipment = Equipment.new()
	var eq: Dictionary = md["equip"]
	var gear: Array = []
	for slot in eq:
		var it = _load_item(eq[slot])
		if it != null:
			gear.append({"item": it, "slot": int(slot)})
	return Classes.restore_gear(m, gear)


## After the graph exists: the saved actors back on the board, rivals with a fresh brain and fog (BoardAI._wake).
static func restore_actors(g, st) -> void:
	if not RunState.has_meta(&"pending_actors"):
		return
	var list: Array = RunState.get_meta(&"pending_actors")
	RunState.remove_meta(&"pending_actors")
	st.actors.clear()
	for ad: Dictionary in list:
		var a := BoardActor.new()
		a.id = int(ad["id"])
		a.kind = StringName(ad["kind"])
		a.name = String(ad["name"])
		a.color = ad["color"]
		a.space = int(ad["space"])
		a.came_from = int(ad["came_from"])
		a.gold = int(ad["gold"])
		for p in ad["items"]:
			var it = _load_item(p)
			if it != null:
				a.items.append(it)
		a.flask = ad["flask"]
		a.out = bool(ad["out"])
		a.out_reason = String(ad["out_reason"])
		a.depth = int(ad["depth"])
		a.meet_player = bool(ad["meet"])
		a.grudge = bool(ad["grudge"])
		a.spur_exit_round = int(ad["spur_exit"])
		a.rng.state = int(ad["rng"])
		for md: Dictionary in ad["party"]:
			var m := BoardActor.Member.new()
			for gear_entry: Dictionary in _fill_member(m, md):
				a.items.append(gear_entry["item"])
			a.party.append(m)
		st.actors.append(a)
		if a.kind == BoardActor.RIVAL and String(ad["personality"]) != "":
			a.personality = load(String(ad["personality"]))
			var i: int = BoardAI.PERSONALITIES.find(String(ad["personality"]))
			if not a.out:
				BoardAI._wake(g, st, a, g.rival_spur[i] if i >= 0 and i < g.rival_spur.size() else -1)
	var where := PackedStringArray()
	for a in st.actors:
		where.append("%s@%d%s" % [a.name, a.space, " out" if a.out else ""])
	print("run_save: actors back: %s" % ", ".join(where))
