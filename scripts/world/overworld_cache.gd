extends RefCounted
## Static cache of built overworld results keyed by seed. The map scene reloads after every arrival, so a
## slow build must not rerun per node. Values are opaque to the cache (a built bundle). Not a node.
## A dropped value that is a Dictionary has its Node values freed when they are out of the tree (a detached terrain).
const Config = preload("res://data/world/overworld_debug_config.gd")

static var _items := {}          # seed -> value
static var _order: Array[int] = []   # insertion order, oldest first

static func has_seed(seed: int) -> bool:
	return _items.has(seed)

static func get_seed(seed: int) -> Variant:
	return _items.get(seed)

static func put(seed: int, value: Variant) -> void:
	if not _items.has(seed):
		_order.append(seed)
	elif _items[seed] != value:
		_release(_items[seed])
	_items[seed] = value
	while _order.size() > Config.CACHE_MAX:
		_release(_items[_order[0]])
		_items.erase(_order.pop_front())

static func clear() -> void:
	for v in _items.values():
		_release(v)
	_items.clear()
	_order.clear()

static func _release(value: Variant) -> void:
	if not value is Dictionary:
		return
	for v in (value as Dictionary).values():
		if is_instance_valid(v) and v is Node and not (v as Node).is_inside_tree():
			(v as Node).queue_free()
