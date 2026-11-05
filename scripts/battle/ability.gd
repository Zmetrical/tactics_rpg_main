extends Resource
## One data type for weapon attacks, class skills and spells.

const CombatTuning = preload("res://scripts/battle/combat_tuning.gd")

enum Roll { ATTACK, SAVE, AUTO }
enum Stat { STR, DEX, CON, INT, WIS }
## Which defense pool soaks the hit (Physical Armor vs Magic Barrier) and which impact pool it feeds.
enum DamageType { PHYSICAL, MAGICAL }
## Scaling grade of `stat` into damage. NONE = no scaling, then E (weakest) up to S (strongest). See CombatTuning.GRADE_MULTIPLIER.
enum Grade { NONE, E, D, C, B, A, S }

@export var display_name: String = ""
## Action Points spent. The same at every tier: a higher tier costs Energy instead.
@export var ap_cost: float = CombatTuning.AP_ATTACK_COST
## Energy pips spent at Base tier. 0 = this ability makes Energy instead of spending it.
@export var energy_cost: int = 0
## 0 = weapon / at-will. 1..3 = the spell's power level. Labels it as a spell; it no longer
## spends a slot (Action Points replaced spell slots).
@export var slot_level: int = 0
## Manhattan tiles. 1 = melee.
@export var range_tiles: int = 1
## A melee weapon that hits past one tile (Spear): not a ranged attack.
@export var reach := false
## 0 = single target. >0 = every unit within this radius of the target tile.
@export var area_radius: int = 0
## FFT-style cast velocity. 0 = instant. Otherwise the spell is committed to a TILE and
## resolves ceil(100 / charge_speed) CT ticks later (higher = faster). Caster SPD is ignored.
@export var charge_speed: int = 0
@export var roll: Roll = Roll.ATTACK
## Caster stat: attack modifier (ATTACK) and spell DC (SAVE).
@export var stat: Stat = Stat.STR
## Stat the target rolls for a SAVE. A passed save halves the damage.
@export var save_stat: Stat = Stat.DEX
## Base hit chance in percent, before the attacker's DEX. Weapon type sets it. Only ATTACK rolls use it.
@export_range(5, 95) var accuracy: int = 75
## Turns the user must wait before using this again. 0 = no cooldown. 1 = unusable for the user's
## next turn. Weapon attacks leave this at 0.
@export var cooldown_turns: int = 0
## How strongly `stat` adds flat damage: floor(stat mod * grade multiplier). Negative mods add nothing. Applies to ATTACK, SAVE and AUTO.
@export var scaling_grade: Grade = Grade.NONE
@export var damage_dice: String = ""
@export var damage_bonus: int = 0
@export var damage_type: DamageType = DamageType.PHYSICAL
## Optional tooltip sentence for what this does, e.g. "Deals {dmg} to every unit in the [Spread]."
## A "\n" starts a new bullet. [Keyword] marks a glossary entry (scripts/spells/keywords.gd). {dmg} is filled from the dice, other
## {tokens} from the tuning files. Empty = AbilityText writes a plain default from the numbers above.
@export var effect_text: String = ""
## Optional tooltip sentence for how it is aimed, e.g. "Target: a direction (1 of 8)." Shown with the charge time,
## above a divider, apart from the effect. Same [Keyword] / {token} rules as effect_text.
@export var aim_text: String = ""

## Can be used as a reaction when a unit reaches a stack threshold (Battle's reaction windows), as well as on the user's own turn.
@export var instant := false

## Memory slots this skill / spell takes while memorized (1..3). Weapon attacks never use memory.
@export_range(1, 3) var memory_cost: int = 1

## An item's active. Empty on everything else. ItemEffects reads these; the card is written from them.
@export_group("Item active")
## What it does: one of ItemEffects' effect ids. Non-empty sends Battle.use_ability to ItemEffects.run_active.
@export var item_effect: StringName = &""
## The effect's one number: HP, percent, tiles or pips.
@export var effect_amount: int = 0
## 0 = the one unit or tile aimed at. >0 = everything this close to the aim.
@export var effect_radius: int = 0
## What a place_surface active leaves on the ground (Battlefield.apply).
@export var surface: StringName = &""
## 0 = no limit. Counted per unit per battle.
@export var uses_per_battle: int = 0
## False on item actives: a hit from one makes no Energy.
@export var earns_energy: bool = true

## AP needed to use this. A tier changes only the Energy.
func ap_cost_for_tier(_tier: int = 1) -> float:
	return ap_cost

## Pips needed to use this at `tier` (1 = Base).
func energy_cost_for_tier(tier: int = 1) -> int:
	return energy_cost + (tier - 1) * CombatTuning.ENERGY_PER_TIER

## True when the ability is committed now and resolves later.
func is_charged() -> bool:
	return charge_speed > 0

## Ticks between commit and resolution. 0 = instant.
func charge_ticks() -> int:
	if charge_speed <= 0:
		return 0
	return ceili(100.0 / charge_speed)
