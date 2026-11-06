# Item design and balance

How to add a main-slot item or consumable, and how to price and check it. Weapons have their own guide: `docs/combat/weapon_design.md`. The other design guides are `docs/combat/combat_design.md` (core rules), `skill_design.md`, `status_design.md` and `enemy_ai_design.md` in the same folder.

This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/decisions/party/2026-11-05-itemization.md`: the owner's decisions and why.
- `docs/inventory/itemization.md`: slots, effect kinds, gold, tiers and the catalog.
- `docs/combat/combat_stats.md`, "Item effects": how passives, auras, charges and on-hit work in a fight.

The price table in "What a point costs" was read from the catalog on 2026-11-06. It is an observation, not an owner rule. Every catalog number is a starting value until `balance_sim` and `gear_sim` have been run on the catalog. That is build stage 4.

## The rules

### 1. Fixed and learnable

- Items have no rarity, affixes or rolled names. Every item is the same every run, so a player can plan a build from the first shop.
- No random procs. On-hit effects count hits ("every third landed hit", "first hit each turn"), and a miss doesn't count.
- No vision items and no teleports.
- Every effect is written as numbers in the item's data. The card and the forecast are written from those numbers (`ItemEffects.active_text`, `passive_text`, `forecast_lines`), so they can't drift.

### 2. Slots

| Slot | What works there |
|---|---|
| Main (6) | Any non-weapon item. Stats, passives, auras and actives all work |
| Primary (1) | The wielded weapon. Its stats and passives count |
| Secondary (1), Backpack (3) | Nothing. Carried only |

- Shields and tomes are main-slot items with class limits (`Item.off_hand_kind`, `off_hand` in `data/run/class_table.gd`).
- Items have no stat requirements and no armor weight.

### 3. Limits

| What | Limit |
|---|---|
| A stat (STR, DEX, CON, INT, WIS) | A basic gives +1, an upgrade up to +2. At most +3 per stat from all items |
| AC | At most +2 from all items |
| Resistances | On items only, capped by `RESISTANCE_MAX` |
| A named effect | A copy doesn't stack; the strongest counts (`ItemEffects.passive`). Plain numbers (armor, HP, damage) do stack |
| An aura | A copy doesn't stack: the strongest in reach counts |
| An active | Costs AP, has a cooldown of 2 to 4 turns, and costs and earns no Energy. Energy stays the class resource |
| Cooldowns and charges | Reset at each battle's start |

### 4. Effect kinds

An item is Resource data with a small set of typed effects, never a script per item. To make an item, combine what already exists:

| Kind | Fields | Ids that exist (`scripts/battle/item_effects.gd`) |
|---|---|---|
| Stats | On `Item`: `physical_armor`, `magic_barrier`, `hp_bonus`, `move_bonus`, `jump_bonus`, `spd_bonus`, `memory_bonus`, `ac_bonus`, `damage_flat`, `ap_max_bonus`, `charge_bonus`, `physical_resist`, `magic_resist`, `str_bonus` to `wis_bonus`, `accuracy_bonus`, `crit_range`, `hp_regen`, `armor_regen`, `barrier_regen` | Not ids: plain numbers |
| Passive | `ItemPassive` (`id`, `amount`, `radius`, `every`, `max_charges`, `surface`) in `Item.passives` | `lifesteal`, `first_hit_less`, `first_hit_no_shred`, `ignore_obscured`, `resist_down_on_hit`, `slow_every_n`, `shred_first_hit`, `tier_discount`, `no_opportunity`, `advantage_damage`, `free_opportunity`, `push_extra`, `bump_damage`, `range_bonus`, `shred_each_bolt`, `spell_leaves_surface` |
| Aura | An `ItemPassive` with `radius` | `aura_hp_regen`, `aura_physical_resist`, `aura_magic_resist`, `aura_enemy_slow` |
| Charges | An `ItemPassive` with `max_charges`, spent by the active `spend_charges` | `charge_on_enemy_skill` |
| Weapon variant | An `ItemPassive` with only an `id`. Its lines and numbers live together in `WeaponVariants.CARDS` and the code under it (rule 5) | `fury_engine`, `reapers_meter`, `stormcoil`, `ember_edge`, `twinstrike`, `cleaver_teeth`, `radiant_brazier`, `sundering_chain`, `spellsurge_crown` |
| Active | `Item.ability`: an `Ability` with `item_effect`, `effect_amount`, `effect_radius`, `surface`, `uses_per_battle`, `ap_cost`, `cooldown_turns`, `range_tiles` | On yourself: `gain_pip`, `still`, `reflect`, `haste_walk`, `spend_charges`, `lifesteal_up`. On allies: `heal`, `restore_armor`, `restore_barrier`, `rally_ap`, `cleanse`, `obscure`. Others: `rescue`, `push`, `silence_save`, `place_surface` |

An effect that the ids above can't express is new code. Add it to `ItemEffects` with its card sentence in `active_text` or `passive_text`, plus its forecast line, AI scoring (`scripts/battle/ai_brain.gd` scores item actives), and a test. Prefer reusing a game system: `place_surface` uses `Battlefield` and all its reactions, and `push` uses the usual bump rule.

### 5. Weapon variants

Owner idea of 2026-11-06, built in `scripts/battle/weapon_variants.gd`. Some items read the wielded weapon, so one item plays differently per build.

Two ways were weighed, and the rule mixes them:

| Way | What it is | Verdict |
|---|---|---|
| Authored variants by group | A base effect plus one "while wielding" line per weapon group | In, as the group line |
| Full morph | The whole effect changes per family | Out as a whole effect: the most variety, but too much to balance. In only as the family twist, a short clause inside the group line |

Each such item has up to three layers, and the card shows only the live ones:

| Layer | What it is | Rule |
|---|---|---|
| Core | One effect that works with any weapon | Always on, so swapping weapons never leaves the item dead |
| Group line | One authored line per weapon group | At most one per group, four groups |
| Family twist | A short clause for one family inside the group | Optional. Either authored, or "when your condition is met", which reads that family's own condition (`Weapons.ADVANTAGE_WHEN`) at no authoring cost |

| Group | Families |
|---|---|
| L, light melee | Sword, Spear, Dagger |
| H, heavy melee | Axe, Mace |
| R, ranged | Bow, Crossbow |
| S, staff | Staff |

- The groups are by how a family plays, not by matchup. The matchup pairs (Sword and Bow, Mace and Dagger, Axe and Crossbow) split melee from ranged, so they make poor groups.
- "Your condition" is the family's Advantage position: Sword alone with the target, Spear beside an ally, Dagger behind the target, Axe with 2 or more enemies next to you, Mace with the target's back to a wall or a unit, Bow at maximum range, Crossbow from higher ground, Staff with the target on its school's ground.
- Only Primary counts. A weapon swap (1 AP) changes the live lines at once.
- The twist is what keeps families apart inside a group: Sword, Spear and Dagger share a group line but differ by their twist. A twist that says "when your condition is met" costs no authoring, because each family reads its own condition.
- No health and no lifesteal on these items.
- The card shows the core, the live group line and the live twist. With no wearer (the shop, the catalog) it shows every group.

### 6. Build variety: an item must not be boring

Owner rule of 2026-11-06. Items and weapons together are where builds differ, so a tier 3 item has to be worth building around. Dota 2, League of Legends and Hades are the models for what makes an item good, not a list to copy. Read each test as a question to answer before the item goes in the spec. The tests are the rule; the Passes and Fails columns are one example each, not the only ways to pass or fail.

| Test | Taken from | What it means here | Passes | Fails |
|---|---|---|---|---|
| **It changes a decision** | Dota 2: Blink Dagger and Black King Bar change where a hero stands and when it fights | The item changes where you stand, who you hit, or when you act. A tier 3 item that only adds numbers fails | Twinstrike Bracer makes you walk 2 tiles before your first attack | "+15% damage" with nothing else |
| **It hooks onto one action** | Hades: each boon changes one action (attack, special, cast or dash) | It changes something the unit already does: the weapon attack, a skill, a walk, a turn start. The player reads it as part of their kit, not a new system | Ember Edge hooks the attack that follows a skill | A new resource to manage with no tie to an action |
| **It plays differently per weapon** | This game's own rule 5 | Two units with different weapons use the same item differently. If they wouldn't, it belongs on a stat line at tier 1 or 2 | Cleaver Teeth: a Spear hits the enemy behind, an Axe hits all around you | The same effect for every weapon |
| **It pairs with other items** | Hades: duo boons, which need two gods' boons | Some items are stronger together, and the pairing is chosen on purpose and named in the item's notes | Ember Edge with Twinstrike Bracer: a skill lights the edge, then the walk-in attack lands twice | Two items that only add to the same number |
| **Its parts keep a choice open** | League of Legends: one component leads to several finished items | A tier 2 part should lead to at least two tier 3 items, so buying a part doesn't lock the build yet | Breaker Charm leads to Twinstrike Bracer and Sundering Chain | A part with only one use |
| **No item is strictly better** | Both MOBAs: every item has a situation it loses in | Every item in a role beats the others somewhere: by weapon, by enemy, by position or by party | Focus Engine wants one tough enemy; Reaper's Meter wants many weak ones | An item that wins every fight its rival wins |
| **It has a cost or a condition** | Dota 2 trade-offs; League of Legends' stacking items | A big effect asks for something: a stack to build, a position, a price such as -2 weapon damage, or a stat it doesn't give | Spellsurge Crown: +15% to skills, but weapon attacks deal 2 less | A big effect that is always on for free |
| **The enemy can see it** | Both MOBAs: items are visible, so the other side plays around them | Its stacks, auras and lit effects show in the forecast or on the board, so the player can play around an enemy's item | Sundering Chain's stacks show as "Sundered: -3 AC" | A hidden counter |

How to use it:
- **Tier 3 must pass all eight.** Tier 2 must pass "it hooks onto one action" or be a plain stat part. Tier 1 is allowed to be one number: it is a part, not a build.
- **Write the answers in the item's row in "Weapon-variant items"** or the catalog: its pairing, the situation it loses in, and its cost.
- **Check in play, not only on paper.** In `scenes/run/combat_preview.tscn`, try the item with two weapons from different groups. If the turn plays the same, it fails "it plays differently per weapon".
- **Revisit when** `gear_sim` shows one item bought in most winning builds, or a playtest finds a run where the item choice didn't matter.

### 7. Categories and tiers

Tiers (owner, 2026-11-06):

| Tier | What it is |
|---|---|
| 1 | Basic. Bought whole, never combined |
| 2 | Combined from tier 1 parts |
| 3 | Combined with at least one tier 2 part. Its other parts can be tier 1 or tier 2 |

| Category (`Item.Category`) | Tier | What it is |
|---|---|---|
| CONSUMABLE | 1 | Takes a main slot, stacks to 3, costs 1 AP, can't be used from the backpack. Throws reach 4 tiles |
| ATTRIBUTE, EQUIPMENT, MISC | 1 | Basics: one stat or one small effect. Bought, never combined |
| ACCESSORY | 2 | Cheap early upgrades: a little of what one role wants |
| SUPPORT, MAGICAL, ARMOR, WEAPONS | 2 | Upgrades. WEAPONS items help whatever is wielded |
| ARTIFACT | 3 | One per run, on the party's carry. Recipes appear from depth 6, never as reward cards |
| CURSED | 1 | A fixed, labelled trade-off: a strong stat with a real cost. Reward cards only, never in shops or recipes, always removable |
| WEAPON_LINE | 1 to 3 | Weapons: see `docs/combat/weapon_design.md` |
| NONE | - | Retired. Kept for units, events and tests that still name it; never sold, never a card |

Upgrades have no recipe items. They are combined from parts plus a gold fee, at a shop or campfire, and they can't be taken apart.

### 8. Triggers: what an item can hook onto

Owner's idea list of 2026-11-07, sorted by what the game already has. A trigger is the moment an item's effect fires. Each one below is read against rules 1 to 7 and the game's own systems. The verdicts are Claude's reading, not owner decisions: "Needs a decision" rows wait for the owner.

The names are the game's, not the source games'. "Energized" stays out as a word, because Energy is the class pips (`docs/combat/action_points.md`). Item stacks are called stacks, like Focus Engine's.

**Action and spell triggers**

| Trigger | What it means here | In the game today | Verdict |
|---|---|---|---|
| On using a skill (Cast) | Fires when the AP is paid, before the skill lands. For a charged skill, that is at commit | Ember Edge, Spellsurge Crown | In |
| Next attack after a skill (Spellblade) | Using a skill empowers your next weapon attack this turn | Ember Edge is this | In |
| Targeted | Fires when an enemy commits a skill or spell at you or your tile. A charged cast shows its lock, so the player sees it coming | `charge_on_enemy_skill` counts enemy skills in reach, not targeting | Fits: a new hook in `Battle.use_ability` |
| Cast cancelled (Countered) | Fires when a charged cast is cancelled: its caster died, or its locked unit died | Charged casts cancel today; nothing hooks it | Needs a decision: close to "punish the wind-up", which the owner rejected (`docs/direction/roadmap.md`) |

**Attack triggers**

| Trigger | What it means here | In the game today | Verdict |
|---|---|---|---|
| Committing an attack (Attack Declaration) | Fires when the attack is chosen, before the roll: an accuracy or damage change the forecast shows | `WeaponVariants.accuracy`, `ItemEffects.forecast_lines` | In |
| Block Declaration | A card-game step. This game has no blockers | None | Out. The nearest thing is the hit unit's reaction window (`docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`) |
| On a landed hit (On-Hit) | Only a hit that landed and dealt damage to an enemy. A miss doesn't count | `ItemEffects.on_landed_hit`, many items | In |
| Hits in a row on one target (Sequential Hits) | Count landed hits on the same target. Switching target resets the count, and the count shows on the target | Stormcoil counts every third hit on anyone | Fits: one counter in `Unit.item_state` |
| Splash (Echo) | A hit sets off a second, smaller hit on units near the target | Stormcoil, Cleaver Teeth, Twinstrike Bracer's staff line | In |

**Damage and health triggers**

| Trigger | What it means here | In the game today | Verdict |
|---|---|---|---|
| Hit and survived (Damage Received) | Fires when you take damage and stay up | `hit_taken` in `Unit.item_state`, Spines | Fits |
| Damage over time (DoT) | A fixed number each turn start, like fire's 1d6 or Radiant Brazier's 3 | Fire, Radiant Brazier, Rusted | Fits, as a fixed number. A share of max HP also fits, since it is not a chance |
| Missing-health scaling | More damage the lower your HP or the target's | None | Needs a decision: weapon conditions dropped HP conditions on 2026-11-03 because they don't change where you stand |
| Low-HP shield (Lifeline) | Falling below a threshold restores Armor or Barrier, once per battle | `restore_armor`, `restore_barrier` actives | Needs a decision: same HP question as above. It must not count as healing on items that ban health |

**Movement and position triggers**

| Trigger | What it means here | In the game today | Verdict |
|---|---|---|---|
| Zone | An effect that depends on who stands within N tiles | Auras, Radiant Brazier | In |
| Next to an enemy (Proximity Charge) | Each own turn that starts next to an enemy adds a stack; the next attack spends them | None | Fits: it changes where you stand, and the stacks show |
| Stacks from walking or hits | Walking or hitting builds stacks; the cap gives a bonus | Focus Engine, Reaper's Meter, Twinstrike Bracer | In |

**Status and ally triggers**

| Trigger | What it means here | In the game today | Verdict |
|---|---|---|---|
| Only on a status (Status-Locked) | The effect works only on a target with a status, or on certain ground | Skills' `vs_status` (Glacial Spike against Wet) | Fits as a damage scale. Statuses scale skill damage and don't give Advantage (`docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`) |
| Mark and Detonate | One unit marks, an ally spends the mark | Armor Shred and Fracture are the marks; `SkillCatalog.CONSUMERS` detonate them | In. New marks should build on stacks, not add a third kind |
| On buffing or healing an ally | Helping an ally also gives both of you something | None | Fits for support items. Not on items that ban health |
| Chance on hit | A percent chance to fire | None | Out: rule 1, no random procs |

**Item ideas from the list**

| Idea | What it means here | Verdict |
|---|---|---|
| Defiant | When an enemy puts stacks or a bad status on you, your next attack deals +2 | Fits. Still blocks the status, so the two items work against each other: name it in the notes |
| Opportunist | Skills with no real damage cost 1 less AP; damaging skills cost 1 more and get +1 cooldown | Partly in: those skills already cost 1 AP (`AP_BONUS_COST`), so 1 less is free. Needs a floor, such as "at least 1 AP" |
| Hazard-proof | No damage from the ground, Ruptures, bumps, Spines or auras | Fits. The game's indirect damage is fire, Rupture, the Mace bump, Spines and Radiant Brazier. It has no bleed, poison, traps or falling |

A new trigger needs a hook in code, one card sentence, one forecast line, AI scoring and a test, as rule 4 says.

## Weapon-variant items

Owner's list of 2026-11-06, using the layers in rule 5. All nine are tier 3, built from two tier 2 parts for a total of 400 (their rows are in `tools/make_items.py` and `docs/inventory/itemization.md` "Artifacts"). Every number is a starting value until `gear_sim` has been run on them. Three support items (Grapple Chain, Veil of Discord, War Drum) are parked. Decisions: `docs/decisions/party/2026-11-06-weapon-variant-items.md`.

"Until the battle ends" stacks reset at each battle's start, like cooldowns and charges.

Remade on 2026-11-07 after the owner's review (`docs/decisions/party/2026-11-07-weapon-variant-remake.md`): Focus Engine (was Fury Engine), Reaper's Meter, Stormcoil, Twinstrike Bracer, Cleaver Teeth and Spellsurge Crown changed. Each item now pays out in something different:

| Item | Pays out in |
|---|---|
| Focus Engine | Damage against one enemy: the boss-killer |
| Reaper's Meter | Tempo: AP back on a drop, and a little damage: the pack-killer |
| Stormcoil | Stored magic arcs, spent when enemies stand close |
| Ember Edge | One big attack after a skill |
| Twinstrike Bracer | A repeat after walking in |
| Cleaver Teeth | Extra enemies hit by every attack |
| Spellsurge Crown | Bigger skills that cost 2 or more Energy |

### Hyper carry

**Focus Engine** (was Fury Engine). Core: each attack that lands on the same enemy as your last one gives a Focus stack: +2 damage against that enemy, up to +8 (4 stacks). Hitting another enemy, or dropping it, starts again. The target shows as Focused. Cost: it does nothing against a crowd, and switching targets throws the stacks away.

| Group | Line | Twist |
|---|---|---|
| L | Your first landed hit each turn gives 2 stacks | 3 when your condition is met |
| H | A hit gives 2 stacks when your condition is met | None |
| R | Hitting another enemy keeps half your stacks | None |
| S | Stacks come from landed spells only | 2 stacks when your condition is met |

**Reaper's Meter.** Core: each enemy you drop gives +1 damage until the battle ends, up to +4. Your first drop each turn gives back 1 AP. Going Down loses every stack. The accuracy penalty is gone.

| Group | Line | Twist |
|---|---|---|
| L | Each drop gives +1 Move until your turn ends | Spear: also +1 reach. Dagger: also Obscured until your next turn. Sword: none |
| H | Each drop adds 1 Armor Shred to the enemy nearest the victim | Axe: 2 Armor Shred when your condition is met. Mace: also pushes that enemy 1 tile |
| R | At 3 stacks, +1 range | Bow: also +10% accuracy. Crossbow: can fire after moving, once per turn |
| S | Each stack also gives +5% charge speed | None |

**Stormcoil.** Core: every third attack that lands stores a charge, up to 2. A landed hit with another enemy within 3 tiles of its target spends one: it arcs to up to 3 of them for 5 magic damage each. The decision is where to fight: line up a cluster to spend the charges. Arcs are magic, so they skip Physical Armor; check them against Plate.

| Group | Line | Twist |
|---|---|---|
| L | The core as written | Spear: arcs reach 4 tiles. Dagger: an attack from behind counts as two |
| H | Every second attack that lands stores a charge | Axe: arcs hit every enemy within 2. Mace: each arc pushes its target 1 tile |
| R | Arcs reach 4 tiles but deal 4 | An attack when your condition is met counts as two |
| S | Counts landed spells, deals 6, and makes the targets Wet | Tempest staff: arcs deal +3 to Wet targets |

### Skirmisher

**Ember Edge.** Core: after you use a skill or spell, your next weapon attack this turn deals +6. Once per turn.

| Group | Line | Twist |
|---|---|---|
| L | That attack costs 1 less AP | Sword: +2 more damage. Spear: +1 reach. Dagger: your condition counts as met |
| H | That attack adds 1 Armor Shred | Axe: 2 Armor Shred when your condition is met. Mace: also pushes 1 tile |
| R | That attack gets +2 range | Bow: ignores Disadvantage from adjacent enemies. Crossbow: can fire after moving |
| S | Your next spell this turn deals +6 and adds 1 Fracture, instead of the weapon attack | +2 more when your condition is met |

**Twinstrike Bracer.** Core: after you move 2 or more tiles, your first attack this turn repeats once, free, at 60% damage.

| Group | Line | Twist |
|---|---|---|
| L | The repeat can't miss | Sword: repeats on the same target. Spear: repeats on a different enemy in reach. Dagger: the repeat counts as from behind |
| H | The repeat deals 50% and hits more than one target | Axe: hits every enemy next to you. Mace: pushes 1 more tile |
| R | The repeat is a second shot, at 40%, since ranged meets its trigger most turns | Bow: also triggers when you fire at maximum range. Crossbow: triggers on standing still instead of moving, since it can't fire after moving |
| S | The repeat is an echo cast at 50% on an adjacent tile | It leaves your school's ground there |

### Brawler

**Cleaver Teeth.** Core: your attacks also hit another enemy near the target for 40%.

| Group | Line | Twist |
|---|---|---|
| L | Cleaves up to 2 other enemies | Sword: an arc across 2 enemies next to the target. Spear: the enemy just past the end of its line, at 50%, since the line already hits every tile up to its range. Dagger: one enemy next to both you and the target |
| H | Hits around you instead of around the target | Axe: every enemy next to you. Mace: 30% to enemies next to you, and pushes them 1 tile |
| R | Hits past the target | Bow: pierces to the enemy directly behind. Crossbow: bursts in radius 1 around the target |
| S | Your basic spell splashes to enemies next to the target | None |

**Radiant Brazier.** Core: Aura 2: enemies within 2 tiles take 3 magic damage at the start of their turn.

| Group | Line | Twist |
|---|---|---|
| L | Radius 2, 3 damage | Spear: radius 3, 2 damage. Dagger: radius 1, 5 damage |
| H | Radius 1, 5 damage | Axe: +1 per extra enemy in the aura, up to +3. Mace: +2 to enemies with their back to a wall |
| R | Radius 3, 2 damage | Bow: +2 to enemies at your maximum range. Crossbow: +2 to enemies below you |
| S | Radius 2, 3 damage, and enemies in it take +1 from your spells | +2 when your condition is met |

**Sundering Chain.** Core: your landed hits give the target -1 AC per stack, up to -4, for 2 turns. Allies hit it more often too.

| Group | Line | Twist |
|---|---|---|
| L | Your first landed hit each turn gives 2 stacks | 3 stacks when your condition is met |
| H | The cap is -5 | Axe: stacks on every adjacent enemy it hits. Mace: 2 stacks when your condition is met |
| R | Stacks last 3 turns | 2 stacks when your condition is met |
| S | Spells use saves, not AC, so each stack lowers the target's save by 1 instead | 2 stacks when your condition is met |

### Spell carry

**Spellsurge Crown.** Core: a skill or spell that costs 2 or more Energy deals +25%. A tier counts toward its cost, and the cost is read before any discount, so The Hollow Thought helps reach it. No weapon tax. It rewards saving Energy for the big skill.

| Group | Line | Twist |
|---|---|---|
| L | After such a skill, your next weapon attack this turn deals +2 | None |
| H | After such a skill, your next weapon attack this turn deals +2 | None |
| R | +1 range on your skills | None |
| S | The core as written | +35% instead when your condition is met |

### How they are built

- **The card** (`ItemText.tooltip(item, wielded)`) shows the core and the wielded group's line. With no wearer (the shop, the catalog) it shows every group.
- **Cleaver Teeth hits enemies only**, an exception to "shapes hit everyone in them, allies too". Its extra hits are not a shape: they pick enemies.
- **A Crossbow may fire after moving** with a lit Ember Edge, or once a turn with Reaper's Meter at 3 stacks.
- **AC down** (Sundering Chain) is counted as +5% to hit per stack for every attacker, since the game's AC only matters above its base.
- **One action counts once.** Counters (Focus, Stormcoil) count only the action's target: the enemy on the aimed tile, else the first enemy it hits. An Axe swing on 3 enemies, a Spear line or a cleave adds one, not three.
- **Repeats and cleaves build no stacks.** They are the same attack resolved again on new targets at a fraction. They build no Focus, Stormcoil, Sundering Chain or Reaper's Meter stacks, earn no second Energy pip, and start no further repeat or cleave. Their flat bonuses shrink with their fraction: a 40% cleave gets 40% of Focus's +8.
- **Shown on the unit.** Focus, Focused, Reaper's Meter, Stormcoil charges, a lit Ember Edge, a lit Spellsurge and Sundered show in the unit's Status row (`ui/inventory/status_text.gd` `ITEM_STATES`) and in the forecast. Cleaver Teeth's extra targets show in the forecast. The game has no status markers on the board itself, for any status.
- **Not done yet:** the AI doesn't plan around these items, and the forecast's damage number doesn't include their bonuses (the forecast lines name them).

## Prices

### Tier price bands (itemization "How items are gained")

| Tier | Total price | By the castle |
|---|---|---|
| Basic | 8 to 60 | Some slots still hold these |
| Upgraded | 60 to 180 | 3 or 4 per unit |
| Artifact | 350 to 450 | 1, on the party's carry |

The gold target for a run is about 2,000. Shops buy anything back at 50% of its total price.

### What a point costs (observed in the basics)

| Stat | Basic | Price | Per point |
|---|---|---|---|
| STR, DEX, CON, INT or WIS | +1 | 30 | 30 |
| Flat damage | +1 / +2 | 25 / 50 | 25 |
| Physical Armor or Magic Barrier | +4 / +8 | 25 / 50 | about 6 |
| HP | +6 | 25 | about 4 |
| HP, Armor or Barrier each own turn | +1 | 25 | 25 |
| Move | +1 | 40 | 40 |
| Jump | +1 | 20 | 20 |
| SPD | +1 | 30 | 30 |
| Memory | +1 | 45 | 45 |
| Max AP | +1 | 60 | 60 |
| Accuracy | +5% | 30 | 6 per 1% |
| Physical or magic resist | +5% | 30 | 6 per 1% |
| Charge speed | +10% | 25 | 2.5 per 1% |
| Pilgrim's Token | +2 HP, +1 Armor, +1 Barrier | 12 | The cheap filler part |

### Upgrades (observed)

- **Total = the parts + a combine fee.** `tools/make_items.py` stops before writing anything if the parts plus fee don't equal the stated total.
- **The fee pays for what the upgrade adds over its parts.** An Accessory adds a little and costs 18 (total 60). An upgrade with an aura or an active costs 45 to 100. Bastion Coat's parts give +12 Physical Armor; it gives +14 and +5% resist for a 45 fee.
- **An upgrade usually keeps its parts' stats and adds one thing:** an aura, an active, a passive, or a stat a part didn't have.
- **A trade-off lowers the price.** A cost such as -1 Move, -5 HP or -1 AC is used on artifacts and cursed items to allow bigger numbers.

## Adding an item

1. **Pick its category and role.** Say which unit wants it and what it competes with in that unit's 6 slots. A tier 3 item must pass the build-variety tests in rule 6.
2. **Write its row in the spec.** Add a line to the category's table in `docs/inventory/itemization.md` "Catalog", with its parts, price and effect sentence.
3. **Add the row to `tools/make_items.py` `ROWS`:** `(file, name, category, price, stats, passives, active, extra fields, flavor)`.
   - A basic's price is a number. An upgrade's is `(["part file", ...], combine fee, stated total)`.
   - Passives are `pas(id, amount, radius=, every=, max_charges=, surface=)`. Actives are `act(effect, amount, ap=, cd=, rng=, radius=, surface=, once=)`.
   - `extra` holds other fields, such as `{"off_hand_kind": "shield"}`.
4. **Run `python tools/make_items.py`.** It writes `data/items/<file>.tres` and the active's `data/abilities/items/<file>.tres`, and it rewrites every file it owns. Don't hand-edit a file the tool owns: the next run overwrites it. Cursed items are hand-made files in `data/items/`.
5. **Starting kits and enemies:** `KITS` in the same tool. Plain enemies carry 0 to 2 stat items; elites and bosses carry 1 or 2 actives.
6. **Rivals:** if a class should build it, add it to that class's list in `data/rivals/build_lists.gd`.
7. **Read the card** in the shop, the equipment window and the hotbar. One sentence per effect, written from its numbers. No item has an icon: the UI shows the name.

## Checking balance

These run on the real Battle code and never touch the run save. Read the shape of the results, not the absolute numbers.

| Check | Command | Use |
|---|---|---|
| Item test | `godot --headless --path . -s res://scripts/tests/itemization_test.gd` | Slots, stacking rules, recipes |
| Item value | `godot --headless --path . -s res://scripts/tests/gear_sim.gd` | Gives one catalog item to every party member and compares win% with no item, then prints each category's mean gain per 100 gold |
| Whole run | `godot --headless --path . -s res://scripts/tests/balance_sim.gd` | Level 7 cases spend a run's gold down the rival build lists |
| By hand | `scenes/run/combat_preview.tscn` (F6) | Try an active, its aim, its card and the forecast |

Limits of `gear_sim`: it skips consumables and line weapons, it runs only 20 fights per item, and the AI party can't plan around Move, memory or most actives. Items that rely on those read low.

What to look for:
- **Win% per 100 gold against the item's category mean.** An item far above its category is underpriced; far below, it's dead weight.
- **Is anything never bought?** The decisions say to revisit a stat that is never bought, consumables that are always or never bought, and cards that feel worthless.
- **Card length.** Rule-changing gear was allowed on the condition that cards stay readable. The revisit trigger is "cards get too long to read".
