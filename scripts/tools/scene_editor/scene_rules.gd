extends RefCounted
## The scene editor's warnings: the rules scripts/tests/explore_test.gd and tools/make_scenes.py check, quick enough to run after every
## stroke. Warnings only: saving is never blocked (docs/decisions/exploration/2026-11-12-scene-editor.md). The validator stays the gate.
const PropInfo = preload("res://scripts/tools/scene_editor/prop_info.gd")

const WALL := 4
const PARTY := 5          # explore_test.gd PARTY
const MIN_SPAWNS := 6     # explore_test.gd MIN_SPAWNS
const MIN_ENTRY := 4      # explore_test.gd MIN_ENTRY
## make_scenes.py FIGHT_ROOMS and WALKABLE: target share of walkable ground.
const FIGHT_ROOMS: Array[String] = ["battle", "elite", "miniboss", "barbican", "hall", "bastion", "chapel", "arcade", "watch", "keep"]
const WALKABLE := {"fight": 0.65, "road": 0.55, "safe": 0.45}
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]


## Cells under blocking props.
static func blocked(doc) -> Dictionary:
	var out := {}
	for p: Dictionary in doc.props:
		if PropInfo.blocks(p["scene"]):
			for c in PropInfo.cells_of(p["scene"], doc.prop_cell(p), float(p["yaw"])):
				out[c] = true
	for p: Dictionary in doc.interact:
		if PropInfo.blocks(p["scene"]):
			for c in PropInfo.cells_of(p["scene"], doc.prop_cell(p), float(p["yaw"])):
				out[c] = true
	return out


static func walkable(doc, c: Vector2i, block: Dictionary) -> bool:
	return doc.tiles.has(c) and int(doc.tiles[c]) != WALL and not block.has(c)


## Cells reachable from `start` for a unit with jump 1 (make_scenes.py Scene.reach).
static func reach(doc, start: Vector2i, block: Dictionary) -> Dictionary:
	var seen := {}
	if not walkable(doc, start, block):
		return seen
	seen[start] = true
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d in DIRS:
			var n := c + d
			if seen.has(n) or not walkable(doc, n, block) or absi(int(doc.tiles[n]) - int(doc.tiles[c])) > 1:
				continue
			seen[n] = true
			queue.append(n)
	return seen


static func share_target(doc) -> float:
	if FIGHT_ROOMS.has(String(doc.meta.get("theme", ""))):
		return WALKABLE["fight"]
	if String(doc.meta.get("location_kind", "")) == "path":
		return WALKABLE["road"]
	return WALKABLE["safe"]


## Returns {lines: Array[String] (warnings), share: float}.
static func check(doc) -> Dictionary:
	var lines: Array[String] = []
	var block := blocked(doc)
	var open := 0
	for c: Vector2i in doc.tiles:
		if walkable(doc, c, block):
			open += 1
	var share := float(open) / maxf(1.0, float(doc.size.x * doc.size.y))
	var target := share_target(doc)
	if share < target - 0.08:
		lines.append("Walkable ground %d%%, target about %d%%." % [roundi(share * 100.0), roundi(target * 100.0)])
	var reached := {}
	var exit_names: Array = doc.exits.keys()
	exit_names.sort()
	for n: String in exit_names:
		for c: Vector2i in doc.exits[n]:
			if not walkable(doc, c, block):
				lines.append("Exit %s: cell %s is not walkable." % [n, c])
				break
	for n: String in exit_names:
		var cells: Array = doc.exits[n]
		if cells.is_empty():
			continue
		if reached.is_empty():
			reached = reach(doc, cells[0], block)
		elif not reached.has(cells[0]):
			lines.append("Exit %s is cut off from the other exits (jump 1)." % n)
	for n: String in doc.entries:
		var ok := 0
		for c: Vector2i in doc.entries[n]:
			if walkable(doc, c, block) and (reached.is_empty() or reached.has(c)):
				ok += 1
		if ok < mini(MIN_ENTRY, (doc.entries[n] as Array).size()):
			lines.append("Entry %s: only %d reachable cells." % [n, ok])
	if doc.player.size() < PARTY:
		lines.append("%d player starts, the party needs %d." % [doc.player.size(), PARTY])
	if doc.enemy.size() < MIN_SPAWNS and FIGHT_ROOMS.has(String(doc.meta.get("theme", ""))):
		lines.append("%d enemy starts, a fight room needs %d." % [doc.enemy.size(), MIN_SPAWNS])
	var marks := {"Player start": doc.player, "Enemy start": doc.enemy.map(func(e: Dictionary) -> Vector2i: return e["cell"]),
			"Rival spot": doc.rivals, "Slot": doc.slots}
	for kind: String in marks:
		var bad := 0
		var first := Vector2i.ZERO
		for c: Vector2i in marks[kind]:
			if not walkable(doc, c, block) or (not reached.is_empty() and not reached.has(c)):
				if bad == 0:
					first = c
				bad += 1
		if bad > 0:
			lines.append("%d %s marker(s) blocked or unreachable, first at %s." % [bad, kind.to_lower(), first])
	return {"lines": lines, "share": share}
