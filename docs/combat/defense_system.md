# Armor and Barrier Resistance, Threshold Accumulator, Cascading Status

Code: `Unit.take_damage(amount, type)`, `Unit.resistance(physical)` and `Unit.apply_cascading_status(category)` in
`scripts/battle/unit.gd`. All numbers live in `scripts/battle/combat_tuning.gd`.
Decision record: `docs/decisions/combat/2026-11-13-armor-barrier-as-resistance.md`. Armor and Barrier were ablative pools,
a second health bar, until 2026-11-13.

## Armor and Barrier are resistance, in points
Armor cuts physical hits, Barrier cuts magic ones. Points become a cut by one curve (`RESIST_K` = 15):

| Points | Cut |
|---|---|
| A >= 0 | A / (A + 15) |
| A < 0 | A / (15 - A): the unit takes more |

The cut stays between `RESISTANCE_MIN` (-50%) and `RESISTANCE_MAX` (90%). Examples: 2 = 12%, 4 = 21%, 8 = 35%, 14 = 48%, 15 = 50%, 34 = 69%.

A unit's points right now (`Unit.resist_points`) add up:
- its own: UnitData, the class baseline and worn gear (`physical_armor` / `magic_barrier`);
- Weakened, which takes `WEAKENED_POINTS` (4) off for the rest of the fight;
- one Armor Up and one Barrier Up buff (below);
- the strongest item aura around it, Guarded (+4 both), Rusted (Armor down) and Dented I (-4 Armor).

Nothing drains Armor or Barrier. A hit never lowers them.

## Phase 1: `take_damage(amount, type)` (type = `Ability.DamageType.PHYSICAL | MAGICAL`)
1. Cut: the hit is scaled by `1 - cut`. Sandblast is cut by Armor and Hardwater by Barrier (the `cut_by` argument).
   DEX Pierce and INT Magic Pen then add bonus damage (the hit x their fraction) that nothing cuts. The rest goes to HP.
2. Accumulate: the damage dealt is added to `physical_impact_pool` / `magic_impact_pool`.
3. Stacks: one Armor Shred / Fracture per full 12% of `max_hp` in the pool, at least 3 and at most 8 impact, cap 5
   (`MAX_STACKS`). Full thresholds are consumed even when the cap swallows the stack. The sub-threshold remainder
   stays in the pool across hits, but `Unit.start_turn()` wipes both pools.
4. Stack reset: at a unit's own turn start, a stack type it gained none of since its last turn is lost entirely.
   A type that was fed is kept whole.

Returns `{incoming, after_resistance, cut, to_core, stacks_gained, pierced, ...}`.
Zero/negative damage and damage to dead units are ignored.

## Armor Up and Barrier Up
Skills, plates and items that used to restore Armor or Barrier give a buff instead: `Unit.add_defense_buff(physical, points, turns)`.
A unit has one Armor Up and one Barrier Up. A higher one replaces the one it has, an equal one refreshes its turns, a lower one
does nothing. They last `DEFENSE_BUFF_TURNS` (2) unless the skill says else (Shore Up: 3).

## Phase 2: `apply_cascading_status(category)` (call on the TARGET)
First match wins:

| Tier | Check (physical / magical) | Result |
|---|---|---|
| 3 Broken | `armor_shred_stacks` / `fracture_stacks` >= 5 | spend 5 stacks. Shred: Stun, the next turn is lost (a stun-resistant boss loses 2 AP instead, `STUN_RESIST_AP_LOSS`). Fracture: Silence, no magic on the next turn. Both give attackers Advantage. |
| 2 Crippled | `armor_shred_stacks` / `fracture_stacks` >= 3 | spend 3 stacks. Shred: Slowed, half the tiles per AP. Fracture: Strained, abilities cost +1 AP. |
| 1 Weakened | always | no stacks. The other type loses 4 points: Shred takes Barrier, Fracture takes Armor. |

Returns `{tier, effect, stacks_consumed, resistance_delta}`. Broken/Crippled effects are stored in
`Unit.statuses` (effect id -> turns left).

Most skills only build stacks. The ones in `SkillCatalog.CONSUMERS` also spend them, through `Battle._consume_stacks`, when they land
on a victim that survives: a miss or a passed save spends nothing. A landed Crippled adds 1 to that skill's cooldown and a landed
Broken adds 2 (`TIER_COOLDOWN_EXTRA`). An area skill pays for the highest tier it landed. Owner's decisions, 2026-11-03.

A hit that leaves a unit at 3 or more stacks also opens a reaction window: `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`.

## Gear: Armor and Barrier points
A class gives a baseline for both, by its armor type (`POOL_BASELINE` in `data/run/class_table.gd`). Enemies keep their own values in `UnitData`.

| Class armor | Armor | Barrier |
|---|---|---|
| Unarmored | 2 | 4 |
| Mail | 8 | 3 |
| Plate | 14 | 2 |

Items add on top: `Item.physical_armor` / `Item.magic_barrier`, summed over Primary and the Main slots by `Equipment.total_defense(property)`.
Secondary and the Backpack add nothing. Moving gear in or out of a Main slot moves the points at once. The old percent
resists (`physical_resist` / `magic_resist`) and regen (`armor_regen` / `barrier_regen`) became points: 5% = 2, 10% = 4, 15% = 6, 1 regen = 2.

Item cards show the bonus (`Item.defense_summary()`): "+8 Armor".

## HUD
Armor and Barrier keep their bars on the unit panel and the vitals bar, but a bar is always full: it is resistance, not a pool.
The points sit inside it. No percent is shown. A forecast only marks HP.
