extends RefCounted
## The run's branching map: plain data, no nodes, no rendering. Built by map_generator.gd.
## Node ids are indexes into `nodes`; ids ascend layer by layer.

## MINIBOSS / RIVAL_CAMP / CASTLE_GATE are the dice board's (scripts/run/board/board_generator.gd); the order is an index into every
## per-type array (RunTuning.ROOM_SIZES, PAD_RADIUS, overworld_sites TYPE_KEYS, run_map_view TYPE_TOPS / TYPE_NAMES), so new types go last.
enum NodeType { BATTLE, ELITE, CAMPFIRE, SHOP, BOSS, MINIBOSS, RIVAL_CAMP, CASTLE_GATE }

class MapNode extends RefCounted:
	var id := 0
	var layer := 0
	## Column 0..COLUMNS-1, left to right.
	var col := 0
	## A NodeType value.
	var type := 0
	## Ids of the nodes this one links to in the next layer.
	var next_ids: Array[int] = []
	## Layout offset in column/layer units, rolled once at generation.
	var pos_jitter := Vector2.ZERO
	## Shop nodes only: entries {item, price, sold}, rolled on the first visit and kept so a reopened shop matches.
	var shop_stock: Array = []
	## Dice board only (board_generator.gd), defaults = the old layered map.
	## Difficulty band: encounters and loot read depth(), not layer (on the board, layer is only the west-east placement band).
	var board_depth := -1
	## Placement anchor, 0..1 (x = trunk west to east, y = land north to south); x < 0 = place by layer / col.
	var uv := Vector2(-1.0, -1.0)
	var biome := &""          # &"plains" / &"forest" / &"ridge"; empty = by depth
	var area := -1            # area id (archetype instance), -1 = HUB / castle / spur
	var area_kind := &""      # &"ring" / &"plaza" / &"gauntlet" / &"uneven_fork" / &"center" / &"approach"
	var zone := -1            # 0..2, -1 = HUB / castle / spur
	var branch := -1          # -1 = trunk / castle, 0..2 = Sigil spur A..C, 3+ = elite spur
	var site_key := ""        # overworld_sites type key override (MINIBOSS set pieces), "" = by type
	var recruit_offers: Array = []  # HUB / SHOP: rolled on the first visit by anyone (scripts/run/progression/recruit_logic.gd)
	var enemy_roster: Array = []   # a fight against a rival party: its UnitData, in place of the biome's roster (encounter_builder)
	var abyss := 0.0          # the boss's Abyss scale when this fight started (board spec 11.3)

	func depth() -> int:
		return board_depth if board_depth >= 0 else layer

## layers[l] = Array[int] of the node ids in layer l, left to right. The last entry is the boss layer.
var layers: Array = []
var nodes: Array[MapNode] = []
var boss_id := -1

## Every node reachable by following links from `node_id`, excluding itself, ascending.
func reachable_from(node_id: int) -> Array[int]:
	var seen := {}
	var stack: Array[int] = [node_id]
	while not stack.is_empty():
		var cur: int = stack.pop_back()
		for n in nodes[cur].next_ids:
			if not seen.has(n):
				seen[n] = true
				stack.append(n)
	var out: Array[int] = []
	for k in seen.keys():
		out.append(k)
	out.sort()
	return out
