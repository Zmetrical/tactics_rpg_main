# Combat stats, cooldowns and gear requirements

All numbers live in `scripts/battle/combat_tuning.gd` and `scripts/battle/weapons.gd`. Change them there only.

## Hit rolls

- A strike is d20 + modifier against the target's AC (`Rules.attack_bonus`, `Rules.armor_class`). The percent behind it is `Rules.hit_chance`, and one point is 5%.
- Hit chance = `Ability.accuracy` + DEX mod x 2, minus 3 per point of target AC above 10, plus 10 from behind and 5 from high ground. It stays within 5 to 95%.
- A natural 20 always hits and crits. A natural 1 always misses. A crit doubles the dice, not the flat bonus.
- A miss deals 0 damage and adds no Armor Shred or Fracture. Physical Armor never changes hit chance; AC does.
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
| DEX | attacker | Pierce: share of physical damage that skips Physical Armor | 5% (max 50%) |
| INT | attacker | Magic Pen: share of magical damage that skips Magic Barrier | 5% (max 50%) |
| WIS | defender | Resolve: less impact taken, so stacks build slower | -5% (max 50%) |
| CON | defender | Fracture bonus: magical impact needed per Fracture stack | +8% (max 50%) |

Pierced damage goes straight to Core Health but still feeds the impact pools. DEX also sets hit chance.

## Gear requirements

Planned to go: `docs/inventory/itemization.md` removes stat requirements and armor limits on items. Class weapon limits stay.

- `Item.req_str`, `req_dex`, `req_con`, `req_int`, `req_wis` are minimum stat mods. 0 = none.
- `Equipment.mods` is set by `Unit`. `try_equip` and `preview` fail with "<item> needs STR 2 (has 1)." when a mod is too low.
- A class also limits weapon families, armor and off-hand items (`data/run/class_table.gd`).
- Examples: Greataxe STR 2, Tower Shield STR 2, Iron Cuirass STR 1, Longsword STR 1, Shortbow DEX 1, Spellbook INT 2.

## UI

- Hotbar slots show the turns of cooldown left in the corner and grey out. Hover cards add the cooldown and scaling.
- The forecast lists every reason for its numbers (`Rules.explain`).
