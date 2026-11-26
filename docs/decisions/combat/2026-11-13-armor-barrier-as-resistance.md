# Armor and Barrier as resistance — decisions

Physical Armor and Magic Barrier stop being ablative pools that soak damage before HP.
They become the unit's physical and magic resistance, in points. Owner's answers, 2026-11-13.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Number form | Points. Damage cut = A / (A + K) | Stacked gear never reaches a cap; item values stay small integers | playtests show plate too strong or too weak |
| Curve constant | K = 15 (owner, 2026-11-13; first K = 30 left Armor too weak): Plate 14 = 48%, Plate + Heavy Plate 34 = 69%, Mail 8 = 35%, Unarmored 2 = 12%. Class bases unchanged | Armor felt too low at 30; lowering K raises everyone without new numbers | stacked plate feels unkillable |
| Negative points | Cut = A / (30 - A): -10 points = 25% more damage. Floor stays `RESISTANCE_MIN` (-50%) | Same curve on both sides | |
| One currency | Everything is points: Weakened, Guarded, Rusted, auras, item resists. Old fraction x 40 = points (5% = 2, 10% = 4, 15% = 6) | One number per type on every card | |
| Restorers | Become a temporary Armor or Barrier buff. Flat restore N = +N; dice restore = +average rounded up (1d4 +3, 1d6 +4, 1d8 +5, 1d10 +6). 2 turns unless the table says else | Keeps the tank and support roles | |
| Buff stacking | One Armor buff and one Barrier buff per unit. The higher value wins; an equal one refreshes the turns | Safest for balance | combos feel thin |
| Pool readers | Reread against resistance (table below) | | |
| 30% build-up cut while defended | Dropped (`IMPACT_RESIST_WHILE_DEFENDED`) | Build-up already uses damage after resistance | |
| DEX Pierce / INT Magic Pen | Bonus damage: + (hit x the old pierce fraction), added after resistance, so it ignores it | Owner's pick | |
| Gear regen (`armor_regen`, `barrier_regen`) | Becomes flat points: 1 regen = +2 Armor / Barrier | Nothing left to regenerate | |
| HUD | Armor and Barrier bars stay, always full, with the points inside. No percent anywhere (owner, 2026-11-13) | It is resistance, not a pool | |

## Skills

| Skill | Was | Becomes |
|---|---|---|
| Hold Fast (Sentinel) | You and adjacent allies restore 1d6/1d8/1d10 Armor | You and adjacent allies +4/+5/+6 Armor for 2 turns |
| Shore Up (Sentinel) | Mending: 1d6 Armor at each turn start, 2 turns | Mending: +5 Armor for 3 turns |
| Brace (Sentinel) | Instant: ally within 2 restores 6 Armor | Instant: ally within 2 +6 Armor for 2 turns |
| Bastion Blow (Sentinel) | Restore Armor = half the damage, at most 6/8/10 | You gain Armor = half the damage dealt, at most +3/+4/+5, for 2 turns |
| Seam Strike (Assassin) | +1% for each 2% of the target's Armor gone, up to +30 / 40 / 50% | +5% for each Armor point the target is below its own (Weakened, Dented, Rusted), same caps |
| Sunder Bolt (Deadeye) | Damage only to Physical Armor; can't hurt HP | A full shot, keeping its 1 / 2 / 3 die steps. A hit makes the target Dented I: -4 Armor for 2 turns |
| Sandblast (Windwalker) | Magic damage that wears Physical Armor | Magic damage cut by the target's Armor instead of its Barrier |
| Shell Rise (Tidecaller) | Next ally hit in your water: +1d6/1d8/1d10 Barrier first | Before that hit, the ally gets +4/+5/+6 Barrier for 2 turns |
| Wellspout (Tidecaller) | Allies in your water restore 1d4/1d6/1d8 Barrier | Allies in your water +3/+4/+5 Barrier for 2 turns |
| Hardwater (Tidecaller) | Barrier soaks physical hits too | Physical hits on it are cut by its Barrier when that is higher than its Armor |
| Siphon (Tidecaller) | Damage to a Wet I enemy restores that much Barrier to your nearest ally | Your nearest ally gets Barrier = that damage, at most +6, for 2 turns |
| Granite Guard (Earthshaper) | Ally restores 1d6/1d8/1d10 Armor | Ally +4/+5/+6 Armor for 2 turns |
| Earth Mantle (Earthshaper) | Armor may go 50% over max; restore 1d4/1d6/1d8 | Ally's Armor rises by half its own Armor, at least +3/+4/+5, through its next turn |

## Plates (weapon variants)

| Plate | Was | Becomes |
|---|---|---|
| Anvil | +1 damage per 6 Armor left | +1 per 6 Armor you have (buffs count). Never drains, so it is always on; watch it |
| Rampart | Spend stacks for 3 Armor each (Staff: 2 Barrier) | Spend stacks for +2 Armor each for 2 turns (Staff: +2 Barrier); Sword/Axe condition +3 |
| Guardian | Your share hits your own Armor first | Your share is cut by your own Armor |
| Lodestone | Restore 4 Barrier (Light +3 Armor, Ranged 6) when targeted | Before the skill lands, +4 Barrier for 2 turns (Light also +3 Armor, Ranged +6) |
| Shieldwall | Allies within 2 restore 4 Armor, you 2 | Allies within 2 +4 Armor, you +2, for 2 turns (Staff: Barrier) |
| Reprisal | Stack per hit Barrier fully absorbs | Stack per magic hit your Barrier cuts by 30% or more (Light: physical by Armor too). Staff: each stack spent gives +1 Barrier |
| Lantern | Restore 4 Armor or Barrier before an enemy skill | +4 Armor or Barrier for 2 turns before it lands (Staff: 6 Barrier, 2 Armor) |
| Courier (Heavy) | Restores 4 Armor at once | +4 Armor for 2 turns |

## Items

| Item | Was | Becomes |
|---|---|---|
| Patch Kit, War Standard (active) | Restore 8 / 6 Armor | +8 / +6 Armor for 2 turns |
| Warding Chalk, Ward Banner (active) | Restore 8 / 6 Barrier | +8 / +6 Barrier for 2 turns |
| Charge-spend heal (mend + ward) | +N Barrier per charge | +N Barrier per charge for 2 turns |
| Scrap Kit, Reprisal Veil, Vigil Band, Ward Pebble | +1 armor or barrier regen | +2 Armor or Barrier |
| Items with `physical_resist` / `magic_resist` | +5% / 10% / 15% | +2 / +4 / +6 Armor or Barrier |
| War Standard, Ward Banner aura | +5% resist | +2 Armor / Barrier aura |
| Gear and class `physical_armor` / `magic_barrier` | pool size | same number, now resistance points |

## Statuses

| Status | Was | Becomes |
|---|---|---|
| Weakened (tier 1) | -10% other resistance | -4 other type's points |
| Guarded | +10% both | +4 both |
| Rusted | -5% physical per hit, to -15% | -2 Armor per hit, to -6 |
| Dented I (new) | | -4 Armor, 2 turns. Named Sundered in the first draft; renamed because Sundered is an item stack (-1 AC) |

## Open / deferred
- Enemy units have no Armor or Barrier in their data, so enemies take full damage. The boss's `BOSS_BARRIER` went from a 55 pool to 6 points (29%). Retune after a playtest.
- Rival auto-resolve now reads defense as HP / (1 - the mean cut), not HP + pools.
- Anvil is now always on; check it against `docs/direction/power_budget.md` in the next balance pass.
