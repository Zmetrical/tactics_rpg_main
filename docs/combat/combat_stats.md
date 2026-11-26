# Combat stats, cooldowns and gear requirements

All numbers live in `scripts/battle/combat_tuning.gd` and `scripts/battle/weapons.gd`. Change them there only.

## Hit rolls

- A strike is d20 + modifier against the target's AC (`Rules.attack_bonus`, `Rules.armor_class`). The percent behind it is `Rules.hit_chance`, and one point is 5%.
- Hit chance = `Ability.accuracy` + DEX mod x 2, minus 3 per point of target AC above 10, plus 10 from behind and 5 from high ground. It stays within 5 to 95%.
- A natural 20 always hits and crits. A natural 1 always misses. A crit doubles the dice, not the flat bonus.
- A miss deals 0 damage and adds no Armor Shred or Fracture. Armor never changes hit chance; AC does.
- Spells with a save use the target's d20 + stat mod + PROF against the spell DC (`Rules.spell_dc`). They ignore AC.

## Advantage

`Rules.get_roll_mode` is the only place that decides it. Sources never stack, and one of each cancels to normal.

- **Advantage:** the weapon's condition (below), or a target that is Exposed, Restrained, Stunned or Silenced. It rolls twice and keeps the better die (75% becomes 94%), and raises damage one step: each die goes up one size, and a d12 adds +2 instead.
- **Disadvantage:** attacking uphill, an obscured target, or a ranged attack with an enemy adjacent. It keeps the worse die (75% becomes 56%).
- **On a save:** a met condition makes the target save with Disadvantage (`Rules.save_mode`), and damage steps up.

| Weapon | Strong against (+25% damage) | Advantage when |
|---|---|---|
| Sword | Unarmored | No one else is next to the target |
| Spear | None | You stand beside an ally |
| Axe | Plate | 2 or more enemies are next to you |
| Mace | Mail | The target's back is against a wall, a rise or a unit |
| Dagger | Mail | You stand behind the target |
| Bow | Unarmored | The target is at your maximum range |
| Crossbow | Plate | You shoot from higher ground |
| Staff | None | The target stands on the school's ground |

**Magic reads the ground,** whatever is in hand: Cinder on oil or fire, Torrent on water or ice, Tempest on water or smoke, Verdant on brambles, Tremor on rubble. Fire deals 1d6 on entry and at turn start.

How each weapon's own attack works is in `docs/features.md`, under Weapons. Skills keep their own aim, but read the wielded weapon's condition and matchup.

## Cooldowns

- `Ability.cooldown_turns`: 0 = none, 1 = unusable on the user's next turn. `COOLDOWN_MAX` is 4.
- Using an ability calls `Unit.spend`, which starts the cooldown, and `Unit.start_turn` ticks it.
- A skill that spends stacks adds 1 for a landed Crippled and 2 for a landed Broken.
- Weapon attacks have no cooldown.

## Memory slots

- `UnitData.skill_slots` sets a unit's memory slots (-1 uses `DEFAULT_SKILL_SLOTS`, 4). The Mage has 6, and gear can add more.
- Each memorized skill takes its `memory_cost` of 1 to 3 slots. Weapon attacks and gear use none.

## Scaling grades

- Bonus damage = floor(stat mod x grade multiplier) + gear's flat damage, for attacks, skills and spells alike.
- The grade is the **wielded weapon's**: E 0.25, D 0.5, C 0.75, B 1.0, A 1.5, S 2.0. With no weapon there is no grade bonus. A staff casts its own school at grade B or better.
- A negative mod adds nothing. The bonus is added once per hit and is not doubled on a crit.

## Stat effects

Only positive mods count.

| Stat | Side | Effect | Per point |
|------|------|--------|-----------|
| STR | attacker | Shred bonus: physical impact into Armor Shred | +10% |
| DEX | attacker | Pierce: bonus physical damage, a share of the hit that Armor never cuts | 5% (max 50%) |
| INT | attacker | Magic Pen: bonus magic damage, a share of the hit that Barrier never cuts | 5% (max 50%) |
| WIS | defender | Resolve: less impact taken, so stacks build slower | -5% (max 50%) |
| CON | defender | Fracture bonus: magical impact needed per Fracture stack | +8% (max 50%) |

Pierced damage goes straight to Core Health but still feeds the impact pools. DEX also sets hit chance.

## Item effects

Passives and auras work while the item is in Primary or Main, and never from Secondary or the Backpack. Copies of a named effect don't stack: the strongest counts (`ItemEffects.passive`). Every number is on the item (`scripts/inventory/item_passive.gd`), and its card and the forecast are written from that number.

| Effect | Rule |
|---|---|
| Aura | Reaches allies within N tiles, the carrier included, or enemies for a slow. The strongest in reach counts. It stops at once if the carrier goes Down, dies or backpacks it |
| HP aura | Adds HP at the ally's own turn start, up to the maximum |
| Resist aura | Adds to the resistance a hit is scaled by. The total stays within `RESISTANCE_MIN` and `RESISTANCE_MAX` (`Unit.resistance`) |
| First hit each round | The first blow from an attacker since the unit's own turn began deals less, or adds no Armor Shred. The ground and a Rupture don't count as a blow |
| On-hit | Only a hit that landed and dealt damage to an enemy. Never a chance: "every third hit" counts hits, and a miss doesn't count |
| Lifesteal | Heals a share of the physical damage dealt to Core Health |
| Rusted | An on-hit status: lowers physical resist while it lasts, stacking to the item's limit. A bad status, so Cleanse removes it and Still blocks it |
| Charges | Start at 0 each battle, build when an enemy in reach uses a skill or spell, stop at the maximum, and the active spends them all. They live on the unit (`Unit.item_state`) |
| Still (active) | Until the unit's next turn: no stacks, no impact, no bad statuses, and no status landing from a skill's tier. Damage still lands |
| Spines (active) | Until the unit's next turn, a melee attacker takes the stated share of what it dealt, as physical damage. A spell or a shot doesn't count |

Item actives ignore Silence, since they have no school. Effects a player can trigger show in the forecast or on the card, and the target's first-hit reduction lowers the forecast's damage numbers too.

## Gear requirements

Items have no stat requirements and no armor weight limits. Only the class limits what a unit can use (`data/run/class_table.gd`):

- Weapon families, for Primary and Secondary.
- Shields and tomes, for Main slots (`Item.off_hand_kind`).

`Equipment.equip_error` and `try_equip` give the reason, such as "Knight can't use Crossbows." The Backpack carries anything, weapons included, whatever the class. A unit's armor type comes from its class and not from what it wears.

## UI

- Hotbar slots show the turns of cooldown left in the corner and grey out. Hover cards add the cooldown and scaling.
- The forecast lists every reason for its numbers (`Rules.explain`).
