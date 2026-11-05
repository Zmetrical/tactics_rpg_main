extends RefCounted
## Turns a map node into battle settings. Pure data, no nodes, no rendering.
## Shared .tres files are never touched: the biome is duplicated, and enemy stats are scaled on the
## Unit after it is built (a duplicated UnitData has no resource_path, and stage_3d.gd picks the
## sprite from that path).

const BiomeData = preload("res://scripts/battle/biome_data.gd")
const MapLoader = preload("res://scripts/battle/map_loader.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const Unit = preload("res://scripts/battle/unit.gd")

const BIOMES := {
	"plains": "res://data/biomes/plains.tres",
	"forest": "res://data/biomes/forest.tres",
	"ridge": "res://data/biomes/ridge.tres",
}
const PLAINS_LAST_LAYER := 2
const FOREST_LAST_LAYER := 5
const SIZES: Array[String] = ["large", "medium", "small"]
const SMALL_LAST_LAYER := 2

const BOSS_UNIT := "res://data/units/orc_warlord.tres"
const BOSS_MAP := "res://scenes/maps/ridge/large/spine.tscn"
## Enemies next to the warlord.
const BOSS_ESCORTS := 3
## The warlord's own defence: plate stops weapons, so without a barrier magic alone made the last fight trivial.
const BOSS_HP_BONUS := 25
const BOSS_BARRIER := 55

## Enemy stats grow per layer of depth.
const HP_PER_LAYER := 0.10
## A harder run (Profile unlock): read once when a run starts, and saved with it.
const DIFFICULTY_HP := 0.2
const DIFFICULTY_AC := 1
static var difficulty := 0
const LAYERS_PER_AC := 3
const LAYERS_PER_EXTRA_ENEMY := 2
## Bodies multiply incoming damage faster than levels answer it, so depth stops adding them here.
const MAX_EXTRA_ENEMIES := 2   # the party fields 4, up from 3
## An elite fights as if it sat this many layers deeper.
const ELITE_DEPTH_BONUS := 3

## -> {biome_path, map_size, enemy_scale, force_map_path, is_boss}
## enemy_scale = {hp_mult, ac_bonus, extra_enemies, boss}. force_map_path is "" unless it is the boss.
## `rng` is unused for now: every choice here is a function of the node.
static func build(node: RunMap.MapNode, _rng: RandomNumberGenerator) -> Dictionary:
	var is_boss := node.type == RunMap.NodeType.BOSS
	# Dice board: MINIBOSS fights as an elite one step harder; an AMBUSH space (area_kind &"ambush") is always a small map.
	var is_miniboss := node.type == RunMap.NodeType.MINIBOSS
	var is_elite := node.type == RunMap.NodeType.ELITE or is_miniboss
	var layer := node.depth()
	var biome_name := "plains"
	if node.biome != &"":
		biome_name = String(node.biome)
	elif layer > FOREST_LAST_LAYER:
		biome_name = "ridge"
	elif layer > PLAINS_LAST_LAYER:
		biome_name = "forest"

	var wanted := "small" if layer <= SMALL_LAST_LAYER else "medium"
	if is_elite or is_boss:
		wanted = "large"
	if node.area_kind == &"ambush":
		wanted = "small"
	# Not every biome has every size (only ridge has large, forest has no small); fall back to the next smaller one,
	# then to the next larger one.
	var size := wanted
	var w := SIZES.find(wanted)
	var order: Array[String] = SIZES.slice(w)
	for i in range(w - 1, -1, -1):
		order.append(SIZES[i])
	for s in order:
		if not MapLoader.list_maps(biome_name, s).is_empty():
			size = s
			break

	var depth := layer + (ELITE_DEPTH_BONUS if is_elite else 0) + (1 if is_miniboss else 0)
	return {
		"biome_path": BIOMES[biome_name],
		"map_size": size,
		"enemy_scale": {
			"hp_mult": (1.0 + HP_PER_LAYER * depth) * (1.0 + DIFFICULTY_HP * difficulty),
			"ac_bonus": floori(float(depth) / LAYERS_PER_AC) + DIFFICULTY_AC * difficulty,
			"extra_enemies": mini(floori(float(depth) / LAYERS_PER_EXTRA_ENEMY), MAX_EXTRA_ENEMIES),
			"boss": is_boss,
			"roster": node.enemy_roster,
			"abyss": node.abyss,
		},
		"force_map_path": BOSS_MAP if is_boss else "",
		"is_boss": is_boss,
	}

## A duplicate of `biome` with the enemy count raised (or, for the boss, the warlord first). The roster is
## the list of shared UnitData the biome already uses; it is only re-ordered or repeated, never edited.
static func scaled_biome(biome: BiomeData, enemy_scale: Dictionary) -> BiomeData:
	var b := biome.duplicate() as BiomeData
	var roster: Array[Resource] = []
	roster.assign(biome.enemy_roster)
	if not (enemy_scale.get("roster", []) as Array).is_empty():
		# A rival party: exactly its members.
		roster.assign(enemy_scale["roster"])
		b.enemy_count_min = roster.size()
		b.enemy_count_max = roster.size()
		b.enemy_roster = roster
		return b
	if enemy_scale["boss"]:
		roster.insert(0, load(BOSS_UNIT))
		b.enemy_count_min = 1 + BOSS_ESCORTS
		b.enemy_count_max = b.enemy_count_min
	else:
		var extra: int = enemy_scale["extra_enemies"]
		b.enemy_count_min = biome.enemy_count_min + extra
		b.enemy_count_max = biome.enemy_count_max + extra
	var i := 0
	while roster.size() < b.enemy_count_max:  # the first N roster entries spawn, so lengthen it
		roster.append(biome.enemy_roster[i % biome.enemy_roster.size()])
		i += 1
	b.enemy_roster = roster
	return b

## Scales one freshly built enemy Unit. The warlord is already tuned as the boss.
static func scale_enemy(u: Unit, enemy_scale: Dictionary) -> void:
	if u.data.resource_path == BOSS_UNIT:
		u.stun_resist = true
		u.max_hp += BOSS_HP_BONUS
		u.hp = u.max_hp
		u.max_magic_barrier += BOSS_BARRIER
		u.magic_barrier = u.max_magic_barrier
		# The Abyss (board spec 11.3): after ABYSS_START_ROUND the boss grows each round.
		var ab: float = float(enemy_scale.get("abyss", 0.0))
		if ab > 0.0:
			u.max_hp = roundi(u.max_hp * (1.0 + ab))
			u.hp = u.max_hp
		if difficulty > 0:
			u.max_hp = roundi(u.max_hp * (1.0 + DIFFICULTY_HP * difficulty))
			u.hp = u.max_hp
		return
	u.max_hp = maxi(1, roundi(u.max_hp * float(enemy_scale["hp_mult"])))
	u.hp = u.max_hp
	u.ac += int(enemy_scale["ac_bonus"])
