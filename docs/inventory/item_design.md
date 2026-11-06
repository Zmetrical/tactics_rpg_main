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
| Weapon variant | An `ItemPassive` with only an `id`. Its lines and numbers live together in `WeaponVariants.CARDS` and the code under it (rule 5) | `fury_engine`, `reapers_meter`, `stormcoil`, `ember_edge`, `twinstrike`, `cleaver_teeth`, `radiant_brazier`, `sundering_chain`, `spellsurge_crown`. Tank items: `anvil_plate`, `challengers_mark`, `rampart_ledger`, `spite_plate`, `standfast_greaves`, `guardians_pledge`, `grudgekeeper`, `gatekeepers_chain`, `lodestone_aegis`, `shieldwall_standard`. Mage items: `overwound_spring`, `spillway_cup`, `smolderglass`, `longshot_prism`, `groundreaders_lens`, `reprisal_veil`, `quickwhisper_locket`, `spectrum_prism`, `concord_thurible`, `shatterbell`, `overflow_phial`, `windstep_boots`. Support items: `openers_gauntlet`, `sandglass_rivet`, `wide_chalice`, `drovers_crook`, `watchmans_lantern`, `hunting_horn`, `spite_pennant`, `oathbond_cord`, `couriers_satchel` |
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

## Tank items

Owner's list of 2026-11-07, built the same day. Ten tier 3 items with the three layers of rule 5, total 400, each from two tier 2 parts (rows in `tools/make_items.py`). Their code is in `scripts/battle/weapon_variants.gd`, "Tank items". Decisions and what was assumed: `docs/decisions/party/2026-11-07-tank-items.md`. Every number is a starting value until `gear_sim` has been run on them.

| Item | Parts | Stats | Hooks onto |
|---|---|---|---|
| Anvil Plate | Bastion Coat + Rust Talisman + 130 | +14 Physical Armor, +1 damage | The weapon attack |
| Challenger's Mark | Warden's Shield + Hunter's Eye + 130 | Shield, +10 Physical Armor, +1 AC, +1 DEX, +10% accuracy | The weapon attack |
| Rampart Ledger | Ironshod Greaves + War Standard + 180 | +1 Move, +10 Physical Armor | Turn start, then the first attack |
| Spite Plate | Spined Mail + Ripper Hook + 140 | +8 Physical Armor, +1 damage, -1 Move | Being hit |
| Standfast Greaves | Ironshod Greaves + Stillheart Sigil + 130 | +1 CON, +10 Physical Armor, -1 Move | Not walking |
| Guardian's Pledge | Warden's Shield + Spined Mail + 140 | Shield, +12 Physical Armor, +1 AC | An ally being hit |
| Grudgekeeper | Dodger's Leathers + Breaker Charm + 130 | +1 DEX, +2 AC, +2 damage | Stacks taken, then turn start |
| Gatekeeper's Chain | Ironshod Greaves + Breaker Charm + 160 | +1 Move, +6 Physical Armor, +2 damage | The opportunity attack |
| Lodestone Aegis | Warded Mantle + Ward Banner + 140 | +14 Magic Barrier, +10% magic resist | Being targeted by a skill or spell |
| Shieldwall Standard | War Standard + Rally Horn + 130 | +4 Physical Armor, +1 SPD | Using a skill or spell |

**Anvil Plate.** Core: your weapon attacks deal +1 per 6 Physical Armor you have left, up to +3. It reads the pool now, not the maximum. Opportunity attacks don't count.

| Group | Line | Twist |
|---|---|---|
| L | Up to +4, and opportunity attacks count | Sword: +1 more when your condition is met |
| H | +1 per 5 armor, up to +4 | Axe: +1 more when your condition is met. Mace: at +3 or more, the attack pushes 1 tile |
| R | Only your first attack each turn, but +1 per 4 armor, up to +4 | Bow: +1 more when your condition is met |
| S | Your spells read Magic Barrier instead: +1 per 6, up to +3 | +1 more when your condition is met |

Pairs with Warden's Shield and War Standard, which keep the pool up. Loses in Shred-heavy fights, where the pool is gone by round 2. Cost: the bonus shrinks as you take hits. Seen: the forecast shows "Anvil Plate: +3 (18 armor)".

**Challenger's Mark.** Core: an enemy your melee weapon attack hits is Challenged until the end of its next turn. It deals 25% less to anyone but you, and enemies favour you as a target. One Challenge at a time: a new one replaces the old.

| Group | Line | Twist |
|---|---|---|
| L | 30% less instead | Sword: it lasts a turn longer when your condition is met |
| H | A Challenged enemy can't have Advantage against you | Axe: also Challenges an enemy next to you when your condition is met. Mace: the attack pushes the target 1 tile |
| R | Works at range, for 20% less | Bow: 30% less when your condition is met |
| S | Your spells Challenge too | 30% less when your condition is met |

Pairs with Anvil Plate and Guardian's Pledge: the enemy hits you, and you are built to take it. Loses against a lone boss, where nobody else needs protecting. Cost: one Challenge at a time. Seen: Challenged in the Status row and the forecast.

**Rampart Ledger.** Core: at your turn start, gain a Rampart stack if an enemy is next to you, up to 4. A turn that starts with nobody that close loses them all. Your first landed weapon attack each turn spends them for 3 Physical Armor each, up to your max.

| Group | Line | Twist |
|---|---|---|
| L | Enemies within 2 tiles count | Sword: 4 armor a stack when your condition is met. Spear: within 3 tiles |
| H | 2 stacks when 2 or more enemies are next to you, up to 5 | Axe: 4 armor a stack when your condition is met. Mace: at 3 or more stacks, the attack pushes 1 tile |
| R | Enemies within 3 tiles count, up to 3 stacks | Bow: one more stack's worth when your condition is met |
| S | Your spells spend them instead, for 2 Magic Barrier each | One more stack's worth when your condition is met |

Pairs with Standfast Greaves (both want you planted) and Anvil Plate (armor back means damage back). Loses to kiting enemies and fights where you must walk away. Cost: the stacks go the moment you leave the fight. Seen: "Rampart n" in the Status row.

**Spite Plate.** Core: an enemy that hits you with a melee attack gains 1 Armor Shred, once per enemy per turn. Opportunity attacks don't count. Your party's stack-spending skills then cash them in.

| Group | Line | Twist |
|---|---|---|
| L | Opportunity attacks count | Sword: 2 Armor Shred when your condition is met. Spear: enemies hitting from 2 tiles count |
| H | 2 Armor Shred instead | Axe: every other enemy next to you gains 1 too. Mace: the attacker is pushed 1 tile |
| R | Ranged hits on you count too | Bow: 1 more when your condition is met |
| S | Enemy spells that hit you give the caster 1 Fracture | 2 Fracture when your condition is met |

Pairs with any skill in `SkillCatalog.CONSUMERS`, and Siegebreaker. Loses to enemies that wait at range, and bosses that resist Stun. Cost: -1 Move. Seen: the Shred stacks show on the attacker.

**Standfast Greaves.** Core: until you walk on your turn, you are Braced: you take 15% less damage and can't be pushed. It comes back at your next turn start.

| Group | Line | Twist |
|---|---|---|
| L | 20% less instead | Sword: 25% when your condition is met. Spear: your opportunity attacks deal +2 while Braced |
| H | 20% less instead | Axe: 25% when your condition is met. Mace: the first enemy that hits you in melee each round is pushed 1 tile |
| R | +1 range while Braced | Bow: 20% less when your condition is met |
| S | Spells you cast while Braced deal +2 | +2 more when your condition is met |

Pairs with Rampart Ledger and Gatekeeper's Chain. Loses in fights where you must reposition. Cost: -1 Move, and nothing on a turn you walk. Seen: Braced in the Status row and the forecast.

**Guardian's Pledge.** Core: when an enemy's melee attack hits an ally next to you, you take 40% of the damage and the ally 60%. Your share hits your own Armor first, and your first-hit shield softens it.

| Group | Line | Twist |
|---|---|---|
| L | Allies within 2 tiles | Spear: allies within 3 tiles |
| H | You take half | Mace: the attacker is pushed 1 tile |
| R | Ranged hits on the ally count too: you take 30% of them | None |
| S | Enemy spells on the ally count too: you take 30% of them | None |

Pairs with Warden's Shield (its part) and Challenger's Mark. Loses to a lone carry that stays out of reach, and to magic fights. Cost: you drain your own pool for allies. Seen: the forecast shows "Guardian's Pledge: Bram takes 40%".

**Grudgekeeper.** Core: at your turn start, gain +2 damage for each Armor Shred or Fracture stack enemies put on you since your last turn, up to +6, until your turn ends.

| Group | Line | Twist |
|---|---|---|
| L | Up to +4 | Dagger: +1 more from behind |
| H | Only your first landed hit each turn, but up to +8 | Axe: +2 more when your condition is met. Mace: at +4 or more, that hit pushes 1 tile |
| R | Only your first shot each turn | Bow: +2 more when your condition is met |
| S | Only your first spell each turn, up to +4 | +2 more when your condition is met |

Pairs with Spite Plate. It clashes on purpose with Stillheart Sigil and Gravewarden Plate, which block the stacks. Loses when the stacks reach tier 2 or 3 before you can use them. Cost: you must carry stacks, and their tier penalties are real. Seen: "Grudge n" in the Status row and the forecast.

**Gatekeeper's Chain.** Core: an opportunity attack you land deals +2 and leaves the target Slowed until its next turn starts.

| Group | Line | Twist |
|---|---|---|
| L | An enemy that steps next to you also draws it | Spear: it reaches 2 tiles |
| H | Slowed lasts through its next turn | Axe: it hits every enemy next to you. Mace: it pushes the target 1 tile |
| R | An enemy that walks to 2 tiles from you draws a shot, once a round | None |
| S | Your spells deal +2 to Slowed enemies | +2 more when your condition is met |

Pairs with Standfast Greaves. Loses to enemies that ignore opportunity attacks, and to all-ranged enemy teams. Cost: it needs enemies to walk past you. Seen: Slowed in the Status row.

**Lodestone Aegis.** Core: when an enemy uses a skill or spell on you or your tile, restore 4 Magic Barrier. A charged cast does this when it is committed, so the lock shows it coming. The first enemy skill or spell to hit you each round deals 20% less.

| Group | Line | Twist |
|---|---|---|
| L | Also restore 3 Physical Armor | Sword: 2 more of each when your condition is met |
| H | 30% less instead | Axe: skills and spells on allies next to you also restore it |
| R | Restore 6 Magic Barrier | Bow: 2 more when your condition is met |
| S | Restore 6, and your next spell deals +2 | +2 more when your condition is met |

Pairs with Plate tanks, whose class gives only 2 Magic Barrier. Loses in all-melee fights. Cost: nothing against physical damage. Seen: the forecast names the cut.

**Shieldwall Standard.** Core: when you use a skill or spell, allies within 2 tiles restore 4 Physical Armor and you restore 2, up to max.

| Group | Line | Twist |
|---|---|---|
| L | Radius 3 | Sword: 2 more when your condition is met. Spear: radius 4 |
| H | 6 Physical Armor | Axe: allies next to you restore 3 more |
| R | Radius 4 | Bow: 2 more when your condition is met |
| S | Restores Magic Barrier instead, to the 2 nearest allies | 2 more when your condition is met |

Pairs with War Standard's active (its part) and any skill-heavy tank. Loses on a wearer with no skills to use. Cost: it needs AP and Energy for skills. Seen: the log names who was steadied.

### How the tank items are built

- **Damage taken** goes through `WeaponVariants.incoming` (Challenged, Braced, Lodestone) and `WeaponVariants.guard` (Guardian's Pledge) in `Battle._resolve`, after the attacker's own items. Guardian's share is its own blow, so its first-hit shield and its pools apply.
- **Being hit** calls `WeaponVariants.on_hurt` (Spite Plate, Grudgekeeper's count, the Mace pushes).
- **Opportunity attacks** can come from Gatekeeper's Chain's extra triggers (`WeaponVariants.provokes`) and use the wielded weapon when the unit has no plain melee attack (`opportunity_ability`).
- **Braced** units can't be pushed (`Battle._push`). **Challenged** is a negative status: Cleanse removes it and Still blocks it.
- **The AI** scores its attacks on the unit that Challenged it at x1.5, and on anyone else at the Challenge's cut. It doesn't plan around the other tank items yet.

## Mage items

Owner's list of 2026-11-07, built the same day. Twelve tier 3 items, 350 to 400, each with at least one tier 2 part (rows in `tools/make_items.py`). Each pays out in something different. They have a staff line (S) and a light-melee line (L) only: on heavy melee or a ranged weapon they work as the core. Code: `scripts/battle/weapon_variants.gd`, "Mage items". Decisions and what was assumed: `docs/decisions/party/2026-11-07-mage-items.md`. Every number is a starting value until `gear_sim` has been run on them.

| Item | Parts | Total | Stats | Pays out in |
|---|---|---|---|---|
| Overwound Spring | Gale Rod + Warded Tome + 120 | 380 | +1 INT, +1 memory, +10 Magic Barrier | Damage for time |
| Spillway Cup | Cinder Wand + Thornroot Wand + 130 | 370 | +1 damage, +3 HP | Overkill |
| Smolderglass | Cinder Wand + Sage's Lens + 100 | 360 | +2 INT, +15% charge speed, +1 damage | Damage over time |
| Longshot Prism | Gale Rod + Scholar's Band + Mind Knot + 135 | 360 | +2 INT, +1 memory, +4 Magic Barrier, +5% charge speed | Distance |
| Groundreader's Lens | Thornroot Wand + Warded Mantle + 120 | 370 | +10 Magic Barrier, +10% magic resist, +3 HP, -1 Move | Advantage |
| Reprisal Veil | Ward Banner + Vigil Band + 160 | 350 | +8 Magic Barrier, +1 WIS, +1 Barrier each turn | Turning defense into damage |
| Quickwhisper Locket | Silver Bell + Veil Cloak + 130 | 370 | +1 DEX, +1 WIS, +8 Magic Barrier | Reactions |
| Spectrum Prism | Gale Rod + Frostglass Wand + Scholar's Band + 100 | 400 | +2 INT, +6 Magic Barrier, +5% charge speed | Alternating schools |
| Concord Thurible | Mender's Censer + Silver Bell + 150 | 360 | +1 WIS, +4 HP | Ally support |
| Shatterbell | Hush Censer + Cinder Wand + 100 | 370 | +1 WIS, +4 Magic Barrier, +1 damage | Spreading Fracture |
| Overflow Phial | Warded Tome + Tally Rod + Mind Knot + 125 | 380 | +2 memory, +10 Magic Barrier, +4 HP | A full Battery |
| Windstep Boots | Gale Rod + Veil Cloak + 120 | 370 | +1 INT, +1 DEX, +4 Magic Barrier | Free walking |

**Overwound Spring.** Core: when you start a charged skill or spell, you may wind it up (the WIND button, or K): 3 more ticks for +30%. Any damage you take while it charges removes the bonus, but the ticks stay.

| Group | Line |
|---|---|
| L | 2 more ticks for +25% instead. Dagger: you are Obscured while it charges |
| S | As the core. Twist: +40% instead when your condition is met |

Pairs with Longshot Prism, Windstep Boots, and Winter's Crown (its slow aura keeps enemies off you). Loses when fast enemies reach you, or the locked target walks away. Cost: +3 ticks, and the bonus is lost when hit. Seen: the longer lock shows on the board.

**Spillway Cup.** Core: When your skill or spell drops an enemy, the damage past its HP, up to 10, hits the nearest other unit within 3 tiles. That can be an ally. A tie goes to the unit that comes first in the battle's order, never a roll.

| Group | Line |
|---|---|
| L | A weapon attack's drop spills too, up to 6, on enemies only |
| S | The spill leaves your school's ground on that tile. Twist: up to 14 when your condition is met |

Pairs with Smolderglass and Cinder Wand's fire. Loses when the enemy is a boss, or a lone enemy has nobody near it. Cost: an ally can be hit. Seen: the log names who the spill hits.

**Smolderglass.** Core: A skill or spell that damages an enemy Torments it: 4% of its max HP (at least 2) as magic damage at the start of its next 2 turns. Being Wet ends it, even your own water. A Torment kill is not your skill's drop, so it doesn't spill.

| Group | Line |
|---|---|
| L | Your first landed weapon attack each turn Torments too, for 3% (at least 1) |
| S | As the core. Twist: 6% when your condition is met |

Pairs with Spillway Cup. Loses when the enemies are low-HP, or the target is Wet. Cost: Wet ends the burn. Seen: Tormented in the Status row.

**Longshot Prism.** Core: Skills and spells deal +20% to targets 4 or more tiles away, and 20% less within 2.

| Group | Line |
|---|---|
| L | Within 2 tiles, skills deal only 10% less, and weapon attacks deal +10% |
| S | As the core. Twist: +1 skill range when your condition is met |

Pairs with Overwound Spring and Windstep Boots. Loses when enemies close in and you fight in melee. Cost: -20% within 2 tiles. Seen: the forecast's damage reasons.

**Groundreader's Lens.** Core: Your magic's condition is met when your school's ground is on the target's tile or any tile next to it.

| Group | Line |
|---|---|
| L | Your weapon's condition is also met when the target stands on one of your schools' ground, so a Dagger needn't be behind |
| S | Your own tile's ground counts too |

Pairs with the ground actives on Cinder Wand, Frostglass Wand and Thornroot Wand. Loses when you have no way to make ground. Cost: -1 Move. Seen: the forecast names it as the Advantage reason.

**Reprisal Veil.** Core: Each hit your Magic Barrier fully absorbs gives a Ward stack, up to 3. Your next skill or spell spends them all for +2 damage each. A hit that reaches your HP clears them.

| Group | Line |
|---|---|
| L | Physical hits your Physical Armor fully absorbs count too, which suits the Battlemage's mail |
| S | Each stack spent also restores 1 Magic Barrier |

Pairs with Warded Mantle, Silk Mantle and Ward Banner's restore. Loses when enemies deal physical or pierced damage. Cost: the stacks vanish when your HP is hit. Seen: Ward in the Status row.

**Quickwhisper Locket.** Core: Your Instants cost 1 less AP as reactions, and 1 more on your own turn.

| Group | Line |
|---|---|
| L | Your opportunity attacks deal +3 |
| S | A reaction that lands leaves your school's ground on the target's tile. Twist: also on the tiles next to it when your condition is met |

Pairs with Flash, Spark, Ice Shard and Water Ward. Loses when you have no Instants memorized, or you're short of AP. Cost: Instants cost 3 AP on your own turn. Seen: the reaction prompt shows the price.

**Spectrum Prism.** Core: A skill or spell of a school you haven't used this turn deals +4. One of a school you already used this turn deals 20% less.

| Group | Line |
|---|---|
| L | A weapon attack counts as its own school, so spell, swing, spell all pay |
| S | Your basic spell counts as your staff's school. Twist: +6 instead when your condition is met |

Pairs with the Mage's starting Cinder and Torrent. Loses when you play a single school. Cost: -20% on a repeated school. Seen: the forecast's damage reasons.

**Concord Thurible.** Core: When your skill or item active heals, restores Armor or Barrier, or cleanses an ally within 3 tiles, you and that ally each deal +2 on your next skill or spell, until your next turn.

| Group | Line |
|---|---|
| L | The bonus applies to weapon attacks too |
| S | As the core. Twist: +3 when your condition is met |

Pairs with Water Ward, Silver Bell and Ward Banner. Loses when you fight alone or have no support skill. Cost: the ally must be within 3 tiles, and it gives you no healing. Seen: Concord in the Status row.

**Shatterbell.** Core: A skill or spell that lands on an enemy with 3 or more Fracture spends 3 of them: every other enemy within 1 tile of it takes 6 magic damage and gains 1 Fracture. Enemies only.

| Group | Line |
|---|---|
| L | As the core. Dagger: an attack from behind sets it off at 2 stacks |
| S | On a Tempest staff it reaches 2 tiles |

Pairs with Silenced (Broken at 5 Fracture). Loses when the enemy is a lone boss, or has high CON, which raises the impact needed per Fracture. Cost: the spent stacks give no Strained tier. Seen: Fracture stacks show on the unit.

**Overflow Phial.** Core: When a pip would be lost to a full Battery, your next skill or spell deals +3 instead, stacking to +9, spent on use.

| Group | Line |
|---|---|
| L | A pip lost this way also gives +1 Move this turn |
| S | As the core. Twist: +4 a stack when your condition is met |

Pairs with Spark Vial. Loses when you spend pips: it works against Spellsurge Crown. Cost: going Down with it makes your Rupture 1 tile wider. Seen: Overflow in the Status row.

**Windstep Boots.** Core: After you use a skill or spell, your next 2 tiles of walking this turn cost no AP, if the walk ends farther from the nearest enemy than it began. Once a turn.

| Group | Line |
|---|---|
| L | The walk must end next to an enemy instead, so a Battlemage charges in |
| S | As the core |

Pairs with Longshot Prism and Overwound Spring. Loses when you're cornered, or the map is open and enemies are fast. Cost: the walk's direction is fixed. Seen: Windstep in the Status row.

### How the mage items are built

- **Overwound Spring's wind-up is a choice.** While aiming a charged skill or spell, a WIND button sits beside TILE and UNIT on the forecast box, and K toggles it. It stays as set for the battle. An enemy wearer winds up only when no hostile is within 3 tiles.
- **Groundreader's Lens** reads the ground beside the target through `WeaponVariants.current_battle`, the battle now running, since `Rules` has no battlefield of its own.
- **Windstep Boots** takes its free tiles off the walk's price when you click. The walkable tiles on the board still shade at the full price.
- **Concord Thurible** gives its bonus to an ally who carries no item, so `WeaponVariants.damage` runs for any unit holding a Concord bonus.
- **Not done yet:** the AI doesn't plan around these items, and the forecast's damage number doesn't include their bonuses.

## Support items

Owner's list of 2026-11-07, built the same day. Nine tier 3 items, each 400 from two tier 2 parts (rows in `tools/make_items.py`). Most of their effects land on allies, so their hooks run for every unit, not only the wearer. Code: `scripts/battle/weapon_variants.gd`, "Support items". Decisions and what was assumed: `docs/decisions/party/2026-11-07-support-items.md`. Every number is a starting value until `gear_sim` has been run on them.

| Item | Parts | Stats | Hooks onto |
|---|---|---|---|
| Opener's Gauntlet | Veil Cloak + Hunter's Eye + 130 | +1 DEX, +5% accuracy | Your landed weapon attack |
| Sandglass Rivet | Rally Horn + Breaker Charm + 110 | +1 DEX, -1 SPD | Your landed weapon attack |
| Wide Chalice | Ward Banner + Sage's Lens + 130 | +1 INT, +1 WIS | Your area skills and spells |
| Drover's Crook | Gale Rod + Hunter's Eye + 140 | +1 INT, +5% accuracy, -1 Move | Your landed weapon attack, moving a unit |
| Watchman's Lantern | War Standard + Ward Banner + 140 | +1 WIS, -1 SPD | Targeted (rule 8) |
| Hunting Horn | Rally Horn + Ripper Hook + 130 | +1 DEX, +1 damage | Your landed weapon attack |
| Spite Pennant | Silver Bell + Spined Mail + 160 | +1 WIS, +4 Physical Armor, -2 Magic Barrier | Defiant (rule 8) |
| Oathbond Cord | Giant's Heart + Warded Mantle + 110 | +1 CON, +4 Magic Barrier, -2 Physical Armor | Damage received, by an ally |
| Courier's Satchel | Rally Horn + Memory Codex + 80 | +1 memory, +1 WIS, -1 SPD | Pass Energy |

**Opener's Gauntlet.** Core: Your landed weapon attack Sets the target until your next turn: the first ally attack on it has Advantage, the first two when your condition was met. Your weapon attacks deal 3 less.

| Group | Line |
|---|---|
| L | Always the first two, condition or not |
| H | Sets every enemy the attack hit |
| R | That ally attack also ignores Disadvantage from an adjacent enemy |
| S | Your spells Set instead, and the first ally spell makes the target save with Disadvantage |

Pairs with Sundering Chain and Hunting Horn. Loses when allies act before you, or already meet their own condition, since Advantage doesn't stack. Cost: -3 on your weapon attacks. Seen: Set in the Status row, and a forecast line on the ally's attack.

**Sandglass Rivet.** Core: Your landed weapon attack lowers the target's SPD by 2 until its next turn starts, so it acts later.

| Group | Line |
|---|---|
| L | Your first landed hit each turn lowers it by 3; 4 when your condition is met |
| H | Every other enemy the attack hit loses 1 too |
| R | A target at your maximum range loses 3 |
| S | Your spells do it instead, only when they land; 3 when your condition is met |

Pairs with Opener's Gauntlet and Twinstrike Bracer. Loses when one enemy is alone, or the target already acts last. Cost: -1 SPD: you act later too. Seen: SPD down in the Status row; the turn order shows the new place.

**Wide Chalice.** Core: Your area skills and spells get +1 radius, and allies inside take no damage from them. They deal 3 less. This breaks "shapes hit everyone in them, allies too", like Cleaver Teeth.

| Group | Line |
|---|---|
| L | Your Spear line passes through allies without hurting them |
| H | Your Axe swing spares allies |
| R | Your Crossbow bolt passes through allies. A Bow's skills get +1 range |
| S | As the core |

Pairs with Spellsurge Crown and Radiant Brazier. Loses when you use single-target skills, or enemies stand apart. Cost: -3 on area skills. Seen: the forecast says allies are spared.

**Drover's Crook.** Core: Your landed weapon attack pulls the target 1 tile toward you after the damage, if the tile is free. It sets up other weapons' conditions: an Axe wants 2 enemies next to you, a Mace a blocked back, a Staff its ground.

| Group | Line |
|---|---|
| L | As the core |
| H | Axe: pulls every enemy the swing hit |
| R | Pulls 2 tiles |
| S | Your basic spell pulls the target onto your school's ground next to it, if there is some |

Pairs with Stormcoil, Radiant Brazier and Cleaver Teeth. Loses when enemies are already next to you, or the tile isn't free. Cost: -1 Move. Seen: forecast line "Drover's Crook: pulls 1".

**Watchman's Lantern.** Core: Aura 2: when an enemy uses a skill or spell on you or an ally in the aura, that unit restores 4 Armor (physical) or 4 Barrier (magic) first. Once a round per unit. A charged cast restores at commit, since its lock already shows.

| Group | Line |
|---|---|
| L | Radius 2, 4 |
| H | Radius 1, 8 |
| R | Radius 3, 3 |
| S | Radius 2: 6 Barrier and 2 Armor |

Pairs with Ward Banner's active and Warden's Shield. Loses when enemies only use weapon attacks, or the pools are full. Cost: -1 SPD. Seen: forecast line "Lantern: +4 Armor first" on the enemy's skill.

**Hunting Horn.** Core: The first enemy you hit each turn is Hunted until your next turn. Allies' hits on it deal +1 for each hit already landed on it, up to +3. An action that hits several counts once.

| Group | Line |
|---|---|
| L | Your own hit counts as 2 |
| H | Up to +4 |
| R | Allies get +1 range against the Hunted |
| S | Allies' spells on it deal +1 more |

Pairs with Opener's Gauntlet and Focus Engine. Loses when allies split targets, or only one ally attacks. Cost: -2 on your weapon attacks. Seen: Hunted in the Status row, with the count.

**Spite Pennant.** Core: Aura 2: when an enemy skill puts a bad status on you or an ally in the aura, that unit's next weapon attack deals +2, until the end of its next turn. Still blocks the status, so it never fires: they work against each other.

| Group | Line |
|---|---|
| L | That attack also costs 1 less AP |
| H | That attack also adds 1 Armor Shred |
| R | That attack also gets +2 range |
| S | Instead, the unit's next spell charges 10% faster |

Pairs with Silver Bell and Smelling Salts, which clean up after. Loses when enemies use no statuses, or the party blocks them. Cost: -2 Magic Barrier. Seen: Spite in the Status row.

**Oathbond Cord.** Core: When an enemy's landed hit damages an ally next to you, you take 25% of it, of the same type (your pools soak first), and the ally takes the rest. Guardian's Pledge comes first when both cover the ally.

| Group | Line |
|---|---|
| L | Allies next to you |
| H | Allies within 2 |
| R | Allies within 3 |
| S | Magic damage only, but 40% |

Pairs with Bastion Coat and Warded Mantle. Loses when you are low, enemies burst you, or allies stay out of reach. Cost: -2 Physical Armor. Seen: forecast line "Oathbond: Bram takes 25%".

**Courier's Satchel.** Core: When you Pass Energy to an ally, it starts its next turn with +1 AP, up to its max.

| Group | Line |
|---|---|
| L | It also gets +1 Move that turn |
| H | It also restores 4 Armor at once |
| R | Its next weapon attack also gets +1 range |
| S | As the core |

Pairs with Rally Horn's active. Loses when you have no pip to spare, or the ally is at max AP. Cost: -1 SPD. Seen: the ally's turn starts with the AP.

### How the support items are built

- **Effects on allies run for everyone.** `WeaponVariants.damage` no longer skips a unit with no items, and `WeaponVariants.on_attacked` runs for every victim of a unit's own action, hit or miss, so Set is spent and Hunted counts.
- **Set and Hunted end when the wearer's next turn starts.** SPD comes back at the target's own turn start.
- **Wide Chalice** changes who the area or shape picks (`Battle._base_victims`), so the forecast and the AI see the same victims.
- **Drover's Crook** steps the target toward the attacker along the longer axis, one free tile at a time. A Braced unit can't be pulled.
- **Not built from the owner's list:** see the decision record's "Not built" rows.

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

1. **Pick its category and role.** Say which unit wants it and what it competes with in that unit's 6 slots. A tier 3 item must pass the build-variety tests in rule 6, and the checklist in `docs/direction/power_budget.md` rule 5: weak alone, strong in its combination, under every ceiling there.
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

The ceilings every item counts toward, and the combinations to check now, are in `docs/direction/power_budget.md`.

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
