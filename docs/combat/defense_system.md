# Dual-Pool Ablative Defense, Threshold Accumulator, Cascading Status

Code: `Unit.take_damage(amount, type)` and `Unit.apply_cascading_status(category)` in
`scripts/battle/unit.gd`. All numbers live in `scripts/battle/combat_tuning.gd`.

## Phase 1: `take_damage(amount, type)` (type = `Ability.DamageType.PHYSICAL | MAGICAL`)
Exact spec order. `APPLY_RESISTANCE_IN_TAKE_DAMAGE` in `combat_tuning.gd` is on, so damage is first scaled by
`1 - resistance`. Weakened lowers resistance, so it raises the damage a unit takes.
1. Ablative: Physical Armor (physical) / Magic Barrier (magical) absorbs first; the remainder hits Core Health.
2. Accumulate: `dealt` (defense + core) is added to `physical_impact_pool` / `magic_impact_pool`.
   If the defender still had Physical Armor (physical hit) or Magic Barrier (magic hit) when the hit
   landed, only 70% is added (`IMPACT_RESIST_WHILE_DEFENDED` = 0.30). Damage taken is unchanged.
3. Stacks: one Armor Shred / Fracture per full 12% of `max_hp` in the pool, at least 3 and at most 8 impact, cap 5
   (`MAX_STACKS`). Full thresholds are consumed even when the cap swallows the stack. The sub-threshold remainder
   stays in the pool across hits, but `Unit.start_turn()` wipes both pools.
4. Stack reset: at a unit's own turn start, a stack type it gained none of since its last turn is lost entirely.
   A type that was fed is kept whole.

Returns `{incoming, after_resistance, to_defense, to_core, stacks_gained}`.
Zero/negative damage and damage to dead units are ignored.

## Phase 2: `apply_cascading_status(category)` (call on the TARGET)
First match wins:

| Tier | Check (physical / magical) | Result |
|---|---|---|
| 3 Broken | `armor_shred_stacks` / `fracture_stacks` >= 5 | spend 5 stacks. Shred: Stun, the next turn is lost (a stun-resistant boss loses 2 AP instead, `STUN_RESIST_AP_LOSS`). Fracture: Silence, no magic on the next turn. Both give attackers Advantage. |
| 2 Crippled | `armor_shred_stacks` / `fracture_stacks` >= 3 | spend 3 stacks. Shred: Slowed, half the tiles per AP. Fracture: Strained, abilities cost +1 AP. |
| 1 Weakened | always | no stacks. `magic_resistance` / `physical_resistance` -= 0.10 (floor -0.5) |

Returns `{tier, effect, stacks_consumed, resistance_delta}`. Broken/Crippled effects are stored in
`Unit.statuses` (effect id -> turns left).

Most skills only build stacks. The ones in `SkillCatalog.CONSUMERS` also spend them, through `Battle._consume_stacks`, when they land
on a victim that survives: a miss or a passed save spends nothing. A landed Crippled adds 1 to that skill's cooldown and a landed
Broken adds 2 (`TIER_COOLDOWN_EXTRA`). An area skill pays for the highest tier it landed. Owner's decisions, 2026-11-03.

A hit that leaves a unit at 3 or more stacks also opens a reaction window: `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`.

## Integration
- `hp` / `max_hp` remain the Core Health fields; `current_core_health` / `max_core_health` alias them.
- `Ability.damage_type` (default PHYSICAL). Fire Bolt and Burning Burst are MAGICAL.
- `Battle._apply_damage` passes the ability's type and adds `report` to each result.
- `UnitData` gained `physical_armor`, `magic_barrier`, `physical_resistance`, `magic_resistance` (all default 0, so
  existing units behave exactly as before until you give them values).

## Gear: Physical Armor = physical health, Magic Barrier = magic health
A class gives a baseline for both pools, by its armor type (`POOL_BASELINE` in `data/run/class_table.gd`). Enemies keep their own values in `UnitData`.

| Class armor | Physical Armor | Magic Barrier |
|---|---|---|
| Unarmored | 2 | 4 |
| Mail | 8 | 3 |
| Plate | 14 | 2 |

Items add on top: `Item.physical_armor` / `Item.magic_barrier`, summed over Primary and the Main slots by `Equipment.total_defense(property)`.
Secondary and the Backpack add nothing. Baseline and items set the pool ceiling (`max_physical_armor` / `max_magic_barrier`). A unit spawns full.
Moving an item into a Main slot mid-battle only raises the ceiling; moving it out lowers the ceiling and clamps the current value.
Moving it back never refills, so moving gear can't heal.

| Item | Physical Armor | Magic Barrier |
|---|---|---|
| Heavy Plate | 20 | |
| Steel Plate | 12 | |
| Iron Cuirass | 8 | |
| Leaden Ring | 8 | |
| Tower Shield | 6 | |
| Iron Greaves | 4 | |
| Iron Helm | 3 | |
| Leather Brace | 2 | |
| Sun Amulet | | 6 |
| Spellbook | | 4 |
| Jade Ring | | 3 |
| Silver Ring | | 3 |
| Copper Ring | | 2 |

Item cards show the bonus (`Item.defense_summary()`).
