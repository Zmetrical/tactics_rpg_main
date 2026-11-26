extends Resource

const Ability = preload("res://scripts/battle/ability.gd")
const Item = preload("res://scripts/inventory/item.gd")

@export var display_name: String = ""
## The turn order's name when display_name doesn't fit its chip (TurnChip.chip_name). "" = worked out from display_name.
@export var short_name: String = ""
@export var max_hp: int = 10
@export var ac: int = 10
@export var prof: int = 2
@export var str_mod: int = 0
@export var dex_mod: int = 0
@export var con_mod: int = 0
@export var int_mod: int = 0
@export var wis_mod: int = 0
## Armor (physical) and Barrier (magic) in resistance points: a hit is cut by A / (A + 15); negative = vulnerable.
@export var physical_armor: int = 0
@export var magic_barrier: int = 0
## What enemies read this unit as (Weapons.Armor). A class overrides it (PartyUnit).
@export var armor_type: int = 0
## The class a party member of this unit starts as (data/run/class_table.gd). Empty for enemies.
@export var class_id: StringName = &""
## What this enemy cares about when it scores its options (scripts/battle/ai_roles.gd). Empty = brawler.
@export var ai_role: StringName = &""
## Boss mechanic: the first time this unit falls to half HP and survives, horn_count of horn_unit join the fight.
@export var horn_unit: Resource
@export var horn_count: int = 0
@export var spd: int = 10
@export var move: int = 4
@export var jump: int = 1
@export var abilities: Array[Ability] = []
## Max learned skills / spells at once (weapon attacks and gear use none). -1 = CombatTuning.DEFAULT_SKILL_SLOTS.
@export var skill_slots: int = -1
## Catalog skills this unit knows from the start (scripts/skills/skill_catalog.gd). It needs the discipline ranks below.
@export var skill_ids: Array[StringName] = []
## Ranks in each skill discipline: id (&"rogue", &"cinder", ...) -> rank. Missing = 0. A SkillDef needs a rank
## here ("Requires 2 Rogue"). Attributes are not checked. See scripts/skills/discipline.gd.
@export var discipline_ranks: Dictionary = {}
## Worn at battle start. Weapon attacks come ONLY from worn weapons; the abilities above are for
## spells and class skills that stay no matter what is equipped. Don't list weapon attacks there.
@export var starting_equipment: Array[Item] = []
