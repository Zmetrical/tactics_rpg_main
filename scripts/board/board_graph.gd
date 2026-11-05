extends "res://scripts/world/run_map.gd"
## The dice board (overworld-board-design-v5.md section 3): a RunMap with typed edges, locks and spaces. Plain data, no nodes.
## It IS a RunMap, so the overworld pipeline (sites, castle, paths, stamp) reads it unchanged through the transition adapter:
## every edge routed as a road is in the lower-id end's `next_ids`, the HUB is the old START (id HUB_ID = -1, its road neighbours are
## `layers[0]`), the CASTLE_GATE is `layers[RunTuning.LAYERS - 1]`, then the castle elite layers and the boss as before.
## Nodes keep MapNode (extra board fields live there: board_depth, uv, biome, area, zone, branch). Built by board_generator.gd.
## Spaces (section 4) are added by board_spaces.gd once the roads are routed: one per road segment point plus one per room.

const HUB_ID := -1

enum EdgeKind { ROAD, LINK, SHORTCUT, SKIP, DROP, HIDDEN, LIFT }
const EDGE_NAMES: Array[String] = ["road", "link", "shortcut", "skip", "drop", "hidden", "lift"]
enum SpaceType { BLANK, AMBUSH, EVENT, TREASURE, GOLD, TRAP, SHRINE }
enum LockKind { BARRICADE, GATE, WARD, SKIP }
const LOCK_NAMES: Array[String] = ["Barricade", "Locked Gate", "Sealed Ward", "Skip Gate"]

class BoardEdge extends RefCounted:
	var id := 0
	var a := 0                 # node ids (HUB_ID = -1 allowed)
	var b := 0
	var kind := 0              # EdgeKind
	var open_side := -1        # SHORTCUT / LIFT: node id it can be opened from (the deep end); DROP: the node you fall from
	var lock_id := -1          # >= 0: a ROAD / LINK / SKIP with a lock (section 7)
	var spaces := PackedInt32Array()   # space ids strictly between the two rooms, a -> b order (board_spaces.gd)

	## Routed as a road (studs from the A* path). Passages (SHORTCUT / SKIP / DROP / LIFT) have fixed spaces instead.
	func is_road() -> bool:
		return kind == EdgeKind.ROAD or kind == EdgeKind.LINK or kind == EdgeKind.HIDDEN

	func other(id: int) -> int:
		return b if id == a else a

class BoardSpace extends RefCounted:
	var id := 0
	var edge := -1             # -1 = the space IS a room
	var node := -9             # room spaces: the node id (HUB_ID for the hub); -9 = a road space
	var type := 0              # SpaceType (rooms: BLANK)
	var point := -1            # overworld_road_segments point id, -1 = room or passage space
	var fixed := false         # a STAIR / BRIDGE / GATE / FORK / TURN point: always BLANK
	var dropped := false       # cut by the road's max length (board_spaces._cap_road): not linked, never drawn
	var depth := 0
	var biome := &"plains"
	var pos := Vector3.ZERO    # world position of the space's surface (set by the view)

var edges: Array[BoardEdge] = []
## Lock records (section 7): {id, kind (LockKind), edge, depth, reqs: Array[Dictionary] alternatives (6.3), key: StringName}.
var locks: Array[Dictionary] = []
## Area records: {id, kind, zone, rooms: Array[int], gates: Array[int]}.
var areas: Array[Dictionary] = []
var hub_uv := Vector2(0.0, 0.5)
var castle_gate_id := -1
var late_junction_id := -1
var first_plaza_id := -1       # the first plaza's centre (SKIP target)
var spur_forks: Array[int] = []        # Sigil spur A..C: the room each one leaves from
var spur_rooms: Array = []             # Sigil spur A..C: Array[int] rooms 1..5 (5 = MINIBOSS)
var spur_biomes: Array[StringName] = []
var rival_camps: Array[int] = []       # RIVAL_CAMP node per rival (rival i -> spur rival_spur[i])
var rival_spur: Array[int] = []
## B6 (7.3, 7.4): node id -> key id a fight there drops (ELITE / BATTLE rooms reachable without that key's lock).
var key_drops := {}
## Quest records: {id: StringName, text, goal: {kind: &"clear", node}, reward: {kind: &"open_lock", lock}}. q_gatekeeper (HUB, skip gate)
## and one q_ward_<lock> per sealed ward (offered at the ward).
var quests: Array[Dictionary] = []
var seed_used := 0
var _hub_shop = null            # the HUB's trader (a MapNode the shop screen keeps its stock on)

var spaces: Array[BoardSpace] = []
var room_space := {}           # node id -> space id
var point_space := {}          # road segment point id -> space id
var _adj := {}                 # space id -> Array[Vector2i(neighbour space id, edge id)]

# --- nodes ----------------------------------------------------------------------------------------------------------------

func is_board() -> bool:
	return true

## Node type, -1 for the HUB.
func type_of(id: int) -> int:
	return -1 if id == HUB_ID else nodes[id].type

func depth_of(id: int) -> int:
	return 0 if id == HUB_ID else nodes[id].depth()

## The HUB's trader as a SHOP MapNode (not in `nodes`): the shop screen rolls and keeps its stock on it.
func hub_shop_node() -> MapNode:
	if _hub_shop == null:
		_hub_shop = MapNode.new()
		_hub_shop.id = HUB_ID
		_hub_shop.type = NodeType.SHOP
		_hub_shop.board_depth = 0
	return _hub_shop

func edge_between(a: int, b: int) -> BoardEdge:
	for e in edges:
		if (e.a == a and e.b == b) or (e.a == b and e.b == a):
			return e
	return null

func node_edges(id: int) -> Array[BoardEdge]:
	var out: Array[BoardEdge] = []
	for e in edges:
		if e.a == id or e.b == id:
			out.append(e)
	return out

func lock(id: int) -> Dictionary:
	return locks[id] if id >= 0 and id < locks.size() else {}

## Road-adapter: the edges routed by the overworld pipeline, as (lower id, higher id) with HUB edges as (HUB_ID, n).
func road_pairs() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for e in edges:
		if e.is_road():
			out.append(Vector2i(mini(e.a, e.b), maxi(e.a, e.b)))
	return out

# --- spaces ---------------------------------------------------------------------------------------------------------------

func space_count() -> int:
	return spaces.size()

func add_space(s: BoardSpace) -> int:
	s.id = spaces.size()
	spaces.append(s)
	return s.id

## Undirected link between two spaces along edge `edge_id` (one-way edges are filtered by the director, see can_step()).
func link_spaces(a: int, b: int, edge_id: int) -> void:
	if a == b:
		return
	for pair in [[a, b], [b, a]]:
		if not _adj.has(pair[0]):
			_adj[pair[0]] = []
		var list: Array = _adj[pair[0]]
		var v := Vector2i(pair[1], edge_id)
		if not list.has(v):
			list.append(v)

## [Vector2i(space, edge id)] next to `space_id`, every edge (locks and one-way rules not applied).
func links(space_id: int) -> Array:
	return _adj.get(space_id, [])

func neighbours(space_id: int) -> Array[int]:
	var out: Array[int] = []
	for v: Vector2i in links(space_id):
		if not out.has(v.x):
			out.append(v.x)
	return out

func clear_spaces() -> void:
	spaces.clear()
	room_space.clear()
	point_space.clear()
	_adj.clear()
	for e in edges:
		e.spaces = PackedInt32Array()

func space_node(space_id: int) -> int:
	return spaces[space_id].node

func is_room_space(space_id: int) -> bool:
	return spaces[space_id].node != -9

## Depth band 0..2 for weights / DCs / requirement values.
static func band_of(depth: int) -> int:
	return 0 if depth <= 2 else (1 if depth <= 5 else 2)
