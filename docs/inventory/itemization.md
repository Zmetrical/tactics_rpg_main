# Itemization

**Status: Stages 1 to 3 (slots and stats, item effects, recipes and shops) are built. Stage 4 (the catalog, kits, icons and balance) is not: the current items stand in, with the T2 weapon recipes and a stand-in Last Light.** This replaces the paper doll, bag grid, rarity and affixes. `docs/features.md` describes the running game. Decisions and why: `docs/decisions/party/2026-11-05-itemization.md`.

Dota 2 and League of Legends are the template for the shape only. Every item here is written for this game's grid, AP, Energy, surfaces and stacks. All numbers are starting values.

## The idea

Each unit builds toward a role by buying cheap parts and combining them. A slot is always a choice: damage or defense, a new item or a saved potion. Everything is fixed and learnable, so a player can plan a build from the first shop.

## Slots

| Slot | Count | Rule |
|---|---|---|
| Primary | 1 | The wielded weapon. Sets attack, family condition, matchup and scaling grade. Only this weapon's stats count |
| Secondary | 1 | A dormant weapon, carried for a swap. Gives nothing until swapped |
| Main | 6 | Any non-weapon item. Stats, passives and actives all work |
| Backpack | 3 | Any item, weapons included. Gives nothing and can't be used |
| Party stash | 12, shared | Plain list. Open only at campfires and shops |
| Key pouch | No limit | Keys and Sigils. Uses no slots |

Weapons go only in Primary, Secondary or the backpack. Class weapon families still decide what a unit may wield or carry in Primary and Secondary. Shields and tomes are main-slot items that keep their class limits (`off_hand` in `data/run/class_table.gd`). Handedness no longer exists, so a two-hander and a shield can be used together.

| Action | In battle | While exploring |
|---|---|---|
| Swap Primary and Secondary | 1 AP | Free |
| Move between main and backpack | 1 AP per move. The item's active starts on full cooldown. Stats apply at once | Free |
| Move between units | Not allowed | Free |
| Reach the stash | Not allowed | Campfire or shop only |
| Combine | Not allowed | Campfire or shop only |
| Buy, sell | Not allowed | Shop only |

Pools never refill from a swap: the rule in `docs/combat/defense_system.md` stays. New gains go to the unit's first free slot, else the stash. With the stash full, a reward card stays open as it does today.

## What goes away

- The 13 paper-doll slots: Head, Torso, Legs, Brace, Ring 1 and 2, Amulet, 4 consumable slots, and Main and Off Hand with the Off Hand lock.
- `ui/inventory/paper_doll.gd`, `ui/inventory/bag_grid.gd`, `Item.bag_size()` and `Item.grid_size`.
- Rarity, affixes and rolled names: `Loot.Rarity`, `AFFIXES`, `DEFENSE_BONUS`, `DAMAGE_BONUS`, `UNIQUE_CHANCE`.
- Stat requirements (`Item.req_*`) and armor weight limits (`Item.armor_type`, `Equipment.armor_limit`).
- `Item.handedness`, and `Equipment.Slot` and its lock states as written today.

**What stays:** class armor type on the unit, so weapon matchups work unchanged. Unit AC. The rescue flask. Choose 1 of 3 rewards. Crystals holding gear.

## Stats and defense

| Stat | Change |
|---|---|
| Physical Armor, Magic Barrier | The class gives a baseline, and items add on top. Baselines below |
| AC | From the unit's data, as now. Items add at most +2 in total |
| Resistances | On items only. Total stays capped by `RESISTANCE_MAX` |
| STR, DEX, CON, INT, WIS | Items can add. Basics +1, upgraded up to +2, at most +3 per stat from all items |
| HP, Move, Jump, SPD, memory, max AP, charge speed, flat damage | Unchanged item fields |

| Class armor | Physical Armor | Magic Barrier |
|---|---|---|
| Unarmored | 2 | 4 |
| Mail | 8 | 3 |
| Plate | 14 | 2 |

Enemies keep their own pool values in `UnitData`.

**New Item numbers:** `str_bonus`, `dex_bonus`, `con_bonus`, `int_bonus`, `wis_bonus`, `accuracy_bonus`, `crit_range` (1 means crits on 19 and 20), `hp_regen`, `armor_regen` and `barrier_regen` (per own turn start, up to the maximum).

## Item effects

| Kind | Rule | Reads |
|---|---|---|
| Active | Costs AP, has a cooldown of 2 to 4 turns, aims like an ability. No Energy cost, and it earns none | `Item.ability`, existing `Ability` |
| Passive | Always on while in a main slot. Named effects don't stack with a copy of themselves; numbers do | New `ItemPassive` data |
| Aura | Allies or enemies within N tiles. A copy doesn't stack: the strongest counts | `ItemPassive`, kind aura |
| Charges | Builds on a stated event up to a maximum, spent by the active. Starts at 0 each battle | `ItemPassive`, kind charge |
| On-hit | Deterministic: "every third landed hit", "first hit each turn". Never a percent chance. The forecast states it | `ItemPassive`, kind on_hit |
| Surface active | Places a surface using `Battlefield`, with all its existing reactions | `Ability` |

Cooldowns reset at each battle's start.

## How items are gained

**Fight rewards.** Choose 1 of 3, or skip for a little gold, as now. Cards are drawn by depth: about 85% basics at the start, and about 60% basics with 40% upgraded at the deepest. At least 2 cards stay usable. About 1 in 6 is cursed. Artifacts never appear as cards. The boss still gives its larger reward.

**Shops.** Every basic and consumable, unlimited, plus every upgrade recipe. Artifact recipes appear from depth 6. Shops buy anything at 50% of its total price.

**Combining.** At a shop or campfire, choose a recipe. Components come from that unit's slots or the stash, and the gold is paid then. No recipe items exist, and there is no disassembly. A shop's catalog shows the whole tree and offers one button, "buy missing and combine". At a campfire, the missing parts can't be bought.

**Gold target for a run:** about 2,000, against about 600 from battles today. Starting values: `START_GOLD` 80, `BATTLE_GOLD_MIN` 50, `BATTLE_GOLD_MAX` 75, `GOLD_PER_LAYER` 12. The sim sets the final values.

| Tier | Total price | By the castle |
|---|---|---|
| Basic | 8 to 60 | Some slots still hold these |
| Upgraded | 60 to 180 | 3 or 4 per unit |
| Artifact | 350 to 450 | 1, on the party's carry |
| Weapon T1 / T2 / T3 | 30 / 90 / 240 | T2 common, T3 on the carry |

## Starting kit

Each class starts with its Primary, one basic item and one stack of consumables. Secondary is empty.

| Unit | Primary | Basic | Consumable |
|---|---|---|---|
| Fighter | Longsword | Iron Plates | Healing Draught x2 |
| Scout | Shortbow | Stout Boots | Oil Flask x2 |
| Mage | Quarterstaff | Field Primer | Spark Vial x1 |
| Acolyte | Mace | Warding Thread | Healing Draught x2 |

## Enemies and rivals

| Who | Items |
|---|---|
| Plain enemies | 0 to 2 fixed stat items in `UnitData` |
| Elites, bosses | Also 1 to 2 actives. The AI scores them as abilities |
| Rivals | Same slots and prices. Each class has a build list, and rivals buy its next affordable step at shops. `scripts/rival/power.gd` reads Primary and main slots only |
| Crystals | Keep all of a fallen unit's items |

## Screens

- **Hotbar.** The gear box becomes a 3 by 2 item grid with a dim row of 3 backpack slots. Hands become Primary and Secondary. Clicking an active aims it like an ability. Follow `docs/ui/motion_rules.md`.
- **Equipment window.** Weapons, item grid, backpack and stash. No paper doll. Stat panel as now.
- **Shop.** A catalog by category with a recipe tree: what it builds from, what it builds into. One button buys what's missing and combines.
- **Cards.** Every item uses its stat line plus one sentence per effect, written from its numbers.

## Old saves

`RunSave.VERSION` goes from 1 to 2. On first load of a version 1 save:

1. Copy `user://save` to `user://save_v1_backup`, once. Never delete `run_save.dat`.
2. Weapons whose `.tres` still exists stay, Primary first, the rest to Secondary and backpack.
3. Other worn, bag and crystal items refund as gold, at `SLOT_BASE_PRICE` x `RARITY_PRICE_MULT`.
4. Keys and Sigils go to the pouch.

## Code

The pattern is Resource data with a small set of typed effect kinds. The rejected alternative was a script per item, because 75 scripts would be hard to balance and hard for the card text to describe.

| File | Change |
|---|---|
| `scripts/inventory/item.gd` | Categories, tier, price, recipe, new numbers, passives. Removes the fields above |
| `scripts/inventory/item_passive.gd` | New: effect kind and its numbers |
| `scripts/inventory/equipment.gd` | New slot set and stat totals by active slots |
| `scripts/inventory/inventory.gd` | Stash and key pouch in place of the grid |
| `scripts/inventory/recipes.gd`, `catalog.gd` | Combining (missing parts, combine, buy missing and combine) and the list of item files |
| `scripts/battle/battle.gd`, `unit.gd`, `rules.gd` | Hooks for swaps, passives, auras, on-hit and the forecast |
| `scripts/battle/ai_brain.gd` | Scores item actives |
| `scripts/run/loot.gd`, `shop_logic.gd`, `reward_screen.gd`, `shop_screen.gd`, `campfire_screen.gd`, `camp_counter.gd`, `run_tuning.gd`, `ui/inventory/catalog_panel.gd` | Rewards by tier, fixed stock, prices, the catalog screen, combining |
| `scripts/explore/run_save.gd` | Version 2 and migration |
| `scripts/progression/classes.gd`, `party_unit.gd`, `crystals.gd` | New slots, class baselines |
| `scripts/rival/power.gd`, `scripts/board/board_ai.gd`, `data/rivals/build_lists.gd` | Slots and build lists |
| `ui/hud/hotbar.gd`, `ui/hud/unit_view.gd`, `ui/inventory/*`, `scripts/world/map_top_bar.gd` | New screens |
| `data/items/*`, `data/units/*`, `data/run/class_table.gd` | Catalog, kits, baselines |
| `scripts/tests/` | New `itemization_test`. Update `class_weapon_test`, `m3_test`, `reward_test`, `build_choice_test`, `gear_sim` |

## Build stages

The game stays playable after each.

1. **Slots and stats.** New slots, stash, pouch, class baselines, save migration, new equipment window and hotbar. The current items are mapped across.
2. **Item effects.** Actives, passives, auras, charges, on-hit, consumables, forecast text, AI use.
3. **Recipes and shops.** Combining, the catalog screen, reward cards, gold, enemies and rivals.
4. **Catalog and balance.** All items below, icons, then `balance_sim` and `gear_sim` once.

Each stage updates `docs/features.md` and the system docs it changes.

---

# Catalog

Prices are totals. "A + B + 20" means both parts plus 20 gold to combine.

## Consumables

Take a main slot, stack to 3, cost 1 AP. Healing Draught also works free while exploring. Throws reach 4 tiles.

| Item | Price | Effect |
|---|---|---|
| Healing Draught | 15 | Heal 10 HP |
| Patch Kit | 15 | Restore 8 Physical Armor |
| Warding Chalk | 15 | Restore 8 Magic Barrier |
| Spark Vial | 25 | Gain 1 Energy pip of your type |
| Smelling Salts | 20 | Remove one bad status from yourself |
| Oil Flask | 15 | Throw oil, radius 1 |
| Water Skin | 10 | Throw water, radius 1 |
| Smoke Pot | 20 | Throw smoke, radius 1 |
| Fire Pot | 25 | Ignite one tile |

## Attributes

| Item | Price | Effect |
|---|---|---|
| Pilgrim's Token | 12 | +2 HP, +1 Physical Armor, +1 Magic Barrier |
| Bull Gauntlet | 30 | +1 STR |
| Fox Slippers | 30 | +1 DEX |
| Ox Belt | 30 | +1 CON |
| Scribe's Quill | 30 | +1 INT |
| Owl Feather | 30 | +1 WIS |

## Equipment

| Item | Price | Effect |
|---|---|---|
| Whetstone | 25 | +1 damage |
| War Pick Head | 50 | +2 damage |
| Iron Plates | 25 | +4 Physical Armor |
| Chain Shirt | 50 | +8 Physical Armor |
| Warding Thread | 25 | +4 Magic Barrier |
| Silk Mantle | 50 | +8 Magic Barrier |
| Hearty Belt | 25 | +6 HP |
| Stout Boots | 40 | +1 Move |
| Climbing Hooks | 20 | +1 Jump |
| Round Shield | 45 | Shield. +6 Physical Armor, +1 AC |
| Field Primer | 45 | Tome. +1 memory, +2 Magic Barrier |

## Miscellaneous

| Item | Price | Effect |
|---|---|---|
| Quick Ring | 30 | +1 SPD |
| Breath Charm | 60 | +1 max AP |
| Mind Knot | 45 | +1 memory |
| Mending Moss | 25 | +1 HP each own turn |
| Scrap Kit | 25 | +1 Physical Armor each own turn |
| Ward Pebble | 25 | +1 Magic Barrier each own turn |
| Focus Lens | 25 | +10% charge speed |
| Steady Grip | 30 | +5% accuracy |
| Hide Patch | 30 | +5% physical resist |
| Salt Charm | 30 | +5% magic resist |
| Tally Stick | 30 | Gains 1 charge when an enemy within 3 tiles uses a skill, up to 6. Active, 1 AP, 3 turns: heal 1 HP and restore 1 Magic Barrier per charge |

## Accessories

Early and cheap, each giving a little of what a role wants.

| Item | Built from | Price | Effect |
|---|---|---|---|
| Warband Bracer | Bull Gauntlet + Pilgrim's Token + 18 | 60 | +1 STR, +4 HP, +1 damage |
| Skirmisher Band | Fox Slippers + Pilgrim's Token + 18 | 60 | +1 DEX, +4 HP, +5% accuracy |
| Scholar's Band | Scribe's Quill + Pilgrim's Token + 18 | 60 | +1 INT, +4 Magic Barrier, +5% charge speed |
| Ox-Hide Cord | Ox Belt + Pilgrim's Token + 18 | 60 | +1 CON, +8 HP |
| Vigil Band | Owl Feather + Pilgrim's Token + 18 | 60 | +1 WIS, +4 Magic Barrier, +1 Magic Barrier each own turn |
| Tally Rod | Tally Stick + 2 Pilgrim's Token + 16 | 70 | As Tally Stick, up to 10 charges, +4 HP |
| Marching Boots | Stout Boots + Hearty Belt + 25 | 90 | +1 Move, +6 HP. Active, 1 AP, 3 turns: double tiles per AP this turn |
| Ironshod Greaves | Stout Boots + Iron Plates + 25 | 90 | +1 Move, +6 Physical Armor |

## Support

| Item | Built from | Price | Effect |
|---|---|---|---|
| Mender's Censer | Mending Moss + Hearty Belt + 50 | 100 | +4 HP. Aura 2: allies +1 HP each turn. Active, 2 AP, 4 turns: allies within 2 heal 6 |
| Ward Banner | Ward Pebble + Silk Mantle + 55 | 130 | +4 Magic Barrier. Aura 2: allies +5% magic resist. Active, 1 AP, 4 turns: allies within 2 restore 6 Magic Barrier |
| War Standard | Scrap Kit + Chain Shirt + 55 | 130 | +4 Physical Armor. Aura 2: allies +5% physical resist. Active, 1 AP, 4 turns: allies within 2 restore 6 Physical Armor |
| Rally Horn | Breath Charm + Quick Ring + 50 | 140 | +1 SPD. Active, 1 AP, 4 turns: allies within 2 start their next turn with +1 AP, up to their maximum |
| Silver Bell | Owl Feather + Ward Pebble + 55 | 110 | +1 WIS. Active, 1 AP, 3 turns, range 3: an ally loses all bad statuses |
| Veil Cloak | Silk Mantle + Fox Slippers + 50 | 130 | +1 DEX, +4 Magic Barrier. Active, 1 AP, 4 turns, range 4: an ally is Obscured until their next turn |

## Magical

| Item | Built from | Price | Effect |
|---|---|---|---|
| Gale Rod | Focus Lens + Scribe's Quill + 65 | 120 | +1 INT. Active, 1 AP, 3 turns, range 4: push a unit 2 tiles, using the usual bump rule |
| Hush Censer | Owl Feather + Warding Thread + 95 | 150 | +1 WIS, +4 Magic Barrier. Active, 2 AP, 4 turns, range 4: target saves or is Silenced 1 turn |
| Stillheart Sigil | Ox Belt + Chain Shirt + 100 | 180 | +1 CON, +4 Physical Armor. Active, 1 AP, 4 turns: until your next turn you gain no stacks and no bad statuses |
| Memory Codex | Mind Knot + Scribe's Quill + Pilgrim's Token + 93 | 180 | +1 memory, +1 INT. Your first tier-up each turn costs 1 less Energy |
| Sage's Lens | 2 Scribe's Quill + Focus Lens + 55 | 140 | +2 INT, +15% charge speed |
| Cinder Wand | Focus Lens + Whetstone + 70 | 120 | +1 damage. Active, 1 AP, 3 turns, range 4: ignite one tile |
| Frostglass Wand | Focus Lens + Warding Thread + 70 | 120 | +2 Magic Barrier. Active, 1 AP, 3 turns, range 4: cold, radius 1: water freezes |
| Thornroot Wand | Focus Lens + Hearty Belt + 70 | 120 | +3 HP. Active, 1 AP, 3 turns, range 4: brambles, radius 1 |

## Armor

| Item | Built from | Price | Effect |
|---|---|---|---|
| Bastion Coat | Chain Shirt + Iron Plates + 45 | 120 | +14 Physical Armor, +5% physical resist |
| Spined Mail | Chain Shirt + Whetstone + 55 | 130 | +8 Physical Armor. Active, 1 AP, 3 turns: until your next turn, melee attackers take 30% of the damage they deal |
| Warden's Shield | Round Shield + Scrap Kit + 60 | 130 | Shield. +10 Physical Armor, +1 AC. The first hit each round deals 3 less |
| Warded Mantle | Silk Mantle + Salt Charm + 50 | 130 | +10 Magic Barrier, +10% magic resist |
| Dodger's Leathers | Fox Slippers + Hide Patch + 60 | 120 | +1 DEX, +2 AC |
| Giant's Heart | 2 Hearty Belt + Ox Belt + 80 | 160 | +16 HP, +1 CON, +2 HP each own turn |
| Warded Tome | Field Primer + Silk Mantle + 45 | 140 | Tome. +1 memory, +10 Magic Barrier |

## Weapons (main slot)

These help whatever is wielded.

| Item | Built from | Price | Effect |
|---|---|---|---|
| Reaver's Brand | War Pick Head + Bull Gauntlet + 60 | 140 | +1 STR, +3 damage |
| Rust Talisman | War Pick Head + Hide Patch + 70 | 150 | +2 damage. A landed hit lowers the target's physical resist 5% for 2 turns, up to 15% |
| Breaker Charm | War Pick Head + Steady Grip + 70 | 150 | +2 damage. Every third landed hit leaves the target Slowed 1 turn |
| Keen Edge | War Pick Head + Steady Grip + 90 | 170 | +2 damage. Crits on 19 and 20 |
| Hunter's Eye | Steady Grip + Fox Slippers + 80 | 140 | +1 DEX, +10% accuracy. Ignores Obscured |
| Leech Knot | Whetstone + Mending Moss + 80 | 130 | +1 damage. Heals 20% of the physical damage you deal to Core Health |
| Ripper Hook | Whetstone + Steady Grip + 75 | 130 | +1 damage. Your first landed physical hit each turn adds 1 Armor Shred |

## Artifacts

Recipes appear from depth 6. Never on reward cards.

| Item | Built from | Price | Effect |
|---|---|---|---|
| Gravewarden Plate | Bastion Coat + Giant's Heart + 120 | 400 | +24 Physical Armor, +12 HP, +15% physical resist, -1 Move. The first hit each round adds no Armor Shred |
| Last Light | Ward Banner + Mender's Censer + 170 | 400 | +1 max AP, +8 Magic Barrier. Aura 2: allies +1 HP each turn. Active, 2 AP, once per battle, range 3: stand a Down ally up at 25% HP, with no flask charge |
| The Hollow Thought | Memory Codex + Sage's Lens + 130 | 450 | +2 memory, +2 INT, -5 HP. Your first tier-up each turn costs 1 less Energy |
| Deserter's Boots | Marching Boots + Dodger's Leathers + 140 | 350 | +2 Move, +1 DEX, -1 AC. Walking away draws no opportunity attack |
| Bloodwake | Leech Knot + Reaver's Brand + 130 | 400 | +1 STR, +4 damage. Heals 30% of the physical damage you deal to Core Health. Active, 1 AP, 4 turns: doubled until your next turn |
| Winter's Crown | Frostglass Wand + Warded Mantle + 150 | 400 | +12 Magic Barrier, +1 INT, +10% magic resist. Aura 2: enemies walk 1 fewer tile per AP. Active, 2 AP, 4 turns: cold, radius 2, and those in it become Wet |
| Focus Engine | Reaver's Brand + Keen Edge + 90 | 400 | +1 STR, +3 damage, +1 crit range. Weapon variant: hits in a row on one enemy stack damage against it (item_design.md) |
| Reaper's Meter | Hunter's Eye + Ripper Hook + 130 | 400 | +1 DEX, +5% accuracy, +1 damage. Weapon variant: each drop gives +1 damage, up to +4, and the first drop each turn gives back 1 AP |
| Stormcoil | Rust Talisman + Cinder Wand + 130 | 400 | +1 DEX, +2 damage. Weapon variant: every third landed attack stores a charge, spent as magic arcs when enemies stand close |
| Ember Edge | Skirmisher Band + Memory Codex + 160 | 400 | +1 DEX, +1 INT, +1 memory, +5% accuracy. Weapon variant: a skill makes the next weapon attack deal +6 |
| Twinstrike Bracer | Marching Boots + Breaker Charm + 160 | 400 | +1 Move, +2 damage. Weapon variant: after walking 2 tiles, the first attack repeats at 60% |
| Cleaver Teeth | Spined Mail + Rust Talisman + 120 | 400 | +8 Physical Armor, +2 damage. Weapon variant: weapon attacks also hit an enemy near the target for 40% |
| Radiant Brazier | Bastion Coat + Cinder Wand + 160 | 400 | +14 Physical Armor, +1 damage. Weapon variant: Aura 2, enemies take 3 magic damage at the start of their turn |
| Sundering Chain | Stillheart Sigil + Breaker Charm + 70 | 400 | +1 CON, +4 Physical Armor, +2 damage. Weapon variant: landed hits give -1 AC, up to -4 |
| Spellsurge Crown | Sage's Lens + Gale Rod + 140 | 400 | +2 INT, +15% charge speed. Weapon variant: skills and spells that cost 2 or more Energy deal +25% |
| Anvil Plate | Bastion Coat + Rust Talisman + 130 | 400 | +14 Physical Armor, +1 damage. Tank: weapon attacks gain damage from the Armor left (item_design.md "Tank items") |
| Challenger's Mark | Warden's Shield + Hunter's Eye + 130 | 400 | Shield, +10 Physical Armor, +1 AC, +1 DEX, +10% accuracy. Tank: a hit Challenges the enemy, which deals less to others |
| Rampart Ledger | Ironshod Greaves + War Standard + 180 | 400 | +1 Move, +10 Physical Armor. Tank: turns started next to an enemy store Armor for the next hit |
| Spite Plate | Spined Mail + Ripper Hook + 140 | 400 | +8 Physical Armor, +1 damage, -1 Move. Tank: melee attackers gain Armor Shred |
| Standfast Greaves | Ironshod Greaves + Stillheart Sigil + 130 | 400 | +1 CON, +10 Physical Armor, -1 Move. Tank: Braced until you walk: less damage, no push |
| Guardian's Pledge | Warden's Shield + Spined Mail + 140 | 400 | Shield, +12 Physical Armor, +1 AC. Tank: takes a share of melee hits on adjacent allies |
| Grudgekeeper | Dodger's Leathers + Breaker Charm + 130 | 400 | +1 DEX, +2 AC, +2 damage. Tank: stacks taken become damage next turn |
| Gatekeeper's Chain | Ironshod Greaves + Breaker Charm + 160 | 400 | +1 Move, +6 Physical Armor, +2 damage. Tank: opportunity attacks deal more and Slow |
| Lodestone Aegis | Warded Mantle + Ward Banner + 140 | 400 | +14 Magic Barrier, +10% magic resist. Tank: skills aimed at you restore Barrier, the first hit each round deals less |
| Shieldwall Standard | War Standard + Rally Horn + 130 | 400 | +4 Physical Armor, +1 SPD. Tank: your skills restore allies' Armor |
| Overwound Spring | Gale Rod + Warded Tome + 120 | 380 | +1 INT, +1 memory, +10 Magic Barrier. Mage: pays in damage for time (item_design.md "Mage items") |
| Spillway Cup | Cinder Wand + Thornroot Wand + 130 | 370 | +1 damage, +3 HP. Mage: pays in overkill (item_design.md "Mage items") |
| Smolderglass | Cinder Wand + Sage's Lens + 100 | 360 | +2 INT, +15% charge speed, +1 damage. Mage: pays in damage over time (item_design.md "Mage items") |
| Longshot Prism | Gale Rod + Scholar's Band + Mind Knot + 135 | 360 | +2 INT, +1 memory, +4 Magic Barrier, +5% charge speed. Mage: pays in distance (item_design.md "Mage items") |
| Groundreader's Lens | Thornroot Wand + Warded Mantle + 120 | 370 | +10 Magic Barrier, +10% magic resist, +3 HP, -1 Move. Mage: pays in advantage (item_design.md "Mage items") |
| Reprisal Veil | Ward Banner + Vigil Band + 160 | 350 | +8 Magic Barrier, +1 WIS, +1 Barrier each turn. Mage: pays in turning defense into damage (item_design.md "Mage items") |
| Quickwhisper Locket | Silver Bell + Veil Cloak + 130 | 370 | +1 DEX, +1 WIS, +8 Magic Barrier. Mage: pays in reactions (item_design.md "Mage items") |
| Spectrum Prism | Gale Rod + Frostglass Wand + Scholar's Band + 100 | 400 | +2 INT, +6 Magic Barrier, +5% charge speed. Mage: pays in alternating schools (item_design.md "Mage items") |
| Concord Thurible | Mender's Censer + Silver Bell + 150 | 360 | +1 WIS, +4 HP. Mage: pays in ally support (item_design.md "Mage items") |
| Shatterbell | Hush Censer + Cinder Wand + 100 | 370 | +1 WIS, +4 Magic Barrier, +1 damage. Mage: pays in spreading fracture (item_design.md "Mage items") |
| Overflow Phial | Warded Tome + Tally Rod + Mind Knot + 125 | 380 | +2 memory, +10 Magic Barrier, +4 HP. Mage: pays in a full battery (item_design.md "Mage items") |
| Windstep Boots | Gale Rod + Veil Cloak + 120 | 370 | +1 INT, +1 DEX, +4 Magic Barrier. Mage: pays in free walking (item_design.md "Mage items") |
| Opener's Gauntlet | Veil Cloak + Hunter's Eye + 130 | 400 | +1 DEX, +5% accuracy. Support: hooks onto your landed weapon attack (item_design.md "Support items") |
| Sandglass Rivet | Rally Horn + Breaker Charm + 110 | 400 | +1 DEX, -1 SPD. Support: hooks onto your landed weapon attack (item_design.md "Support items") |
| Wide Chalice | Ward Banner + Sage's Lens + 130 | 400 | +1 INT, +1 WIS. Support: hooks onto your area skills and spells (item_design.md "Support items") |
| Drover's Crook | Gale Rod + Hunter's Eye + 140 | 400 | +1 INT, +5% accuracy, -1 Move. Support: hooks onto your landed weapon attack, moving a unit (item_design.md "Support items") |
| Watchman's Lantern | War Standard + Ward Banner + 140 | 400 | +1 WIS, -1 SPD. Support: hooks onto targeted (rule 8) (item_design.md "Support items") |
| Hunting Horn | Rally Horn + Ripper Hook + 130 | 400 | +1 DEX, +1 damage. Support: hooks onto your landed weapon attack (item_design.md "Support items") |
| Spite Pennant | Silver Bell + Spined Mail + 160 | 400 | +1 WIS, +4 Physical Armor, -2 Magic Barrier. Support: hooks onto defiant (rule 8) (item_design.md "Support items") |
| Oathbond Cord | Giant's Heart + Warded Mantle + 110 | 400 | +1 CON, +4 Magic Barrier, -2 Physical Armor. Support: hooks onto damage received, by an ally (item_design.md "Support items") |
| Courier's Satchel | Rally Horn + Memory Codex + 80 | 400 | +1 memory, +1 WIS, -1 SPD. Support: hooks onto pass energy (item_design.md "Support items") |

## Cursed

Fixed and labelled, always removable, on reward cards only, never in shops or recipes. These are the six items already in `data/items/`, moved to main slots.

| Item | Effect |
|---|---|
| Blood Ring | +4 damage, -2 AC |
| Glass Charm | +1 max AP, -6 HP |
| Hollow Crown | +2 memory, -4 HP |
| Leaden Ring | +8 Physical Armor, -2 SPD |
| Reckless Boots | +2 Move, -3 AC |
| Heavy Plate | +20 Physical Armor, -3 SPD |

## Weapon lines

T1 and T2 keep their current dice, accuracy and grade from `data/abilities/`. Each combine costs gold plus the stated part. T1 is 30. T1 to T2 costs 60, for a total of 90. T2 to T3 adds War Pick Head and 100, for a total of 240. A T3 takes one die step and +1 damage over its T2, plus the effect below. The tiers keep their family's form and weakness.

| Family | T1 | T2 | T3 | T3 effect |
|---|---|---|---|---|
| Sword | Shortsword, Longsword | Rapier (from Shortsword), Bastard Sword (from Longsword) | Oathblade (from Bastard Sword) | A hit with Advantage deals +2 |
| Spear | Javelin Spear, Spear | Halberd (from Spear) | Sentinel Pike | The first opportunity attack each round costs no AP |
| Axe | Hatchet | Greataxe | Kingsbane | +5 damage, -1 max AP |
| Mace | Cudgel, Mace | War Hammer (from Mace) | Gravel Maul | Pushes 2 tiles. A bump deals 5 |
| Dagger | Dagger | Stiletto | The Widow's Edge | +4 damage, -6 HP |
| Bow | Shortbow, Hunting Bow | Longbow (from Hunting Bow) | Stormwatch Bow | +1 maximum range |
| Crossbow | Hand Crossbow, Crossbow | Arbalest (from Crossbow) | Siegebreaker | Each landed bolt adds 1 Armor Shred |
| Staff, Cinder | Ember Staff | Cinder Rod | Ashheart | The basic spell ignites the target's tile |
| Staff, Torrent | Quarterstaff | Tidal Rod | Deepwater | The basic spell wets the target's tile |
| Staff, Tempest | Storm Staff | Swift Staff | Stormglass | +30% charge speed, -5 HP |
| Staff, Verdant | Thorn Staff | Briar Rod | Elderroot | The basic spell grows brambles on the target's tile |
| Staff, Tremor | Stone Staff | Quake Rod | Mountain's Word | The basic spell leaves rubble on the target's tile |

Goblin Blade stays enemy-only. The weapon's family and class limits are unchanged.
