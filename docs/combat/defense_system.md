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
Planned to change: `docs/inventory/itemization.md` gives each class a baseline for both pools, with items adding on top and a new item list. The table below is the running game.

`Item.physical_armor` / `Item.magic_barrier`, summed by `Equipment.total_defense(property)`. Gear sets the pool ceiling
(`max_physical_armor` / `max_magic_barrier`). A unit spawns full. Mid-battle equipping only raises the ceiling;
unequipping lowers it and clamps the current value. Re-equipping never refills, so swapping gear
can't heal. Gear does not touch resistance.

| Item | Physical Armor | Magic Barrier |
|---|---|---|
| Iron Cuirass | 8 | |
| Iron Greaves | 4 | |
| Iron Helm | 3 | |
| Tower Shield | 6 | |
| Leather Brace | 2 | |
| Sun Amulet | | 6 |
| Spellbook | | 4 |
| Jade Ring | | 3 |
| Silver Ring | | 3 |
| Copper Ring | | 2 |

Tooltips on equipment slots show the bonus (`Item.defense_summary()`).
