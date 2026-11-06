# Skill design

How to add a skill, what a skill may cost, and what the game already has. How skills are learned and stored is in `docs/combat/skills.md`. This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/decisions/combat/2026-11-03-ap-energy-economy.md` and `docs/combat/action_points.md`: AP, Energy and cooldowns.
- `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`: instants and reactions.
- `docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`: magic's Advantage comes from its school's ground.
- `docs/decisions/combat/2026-11-03-weapon-identity.md`: skills keep their own aim but read the wielded weapon.
- `docs/direction/game_design_criteria.md`, section 5: classes and builds.

The "Skill ideas" section is the owner's idea list of 2026-11-07, sorted by Claude. Its verdicts are proposals, not decisions.

## The rules

### 1. Cost

| What | Rule |
|---|---|
| AP | 2 for a skill that deals damage, 1 for one that doesn't (`AP_ATTACK_COST`, `AP_BONUS_COST`). `Ability.ap_cost` can change it |
| Energy | `Ability.energy_cost`. The first pip must be the skill's type or the user's own; the rest can be any. Most skills cost 0 or 1 |
| Earning Energy | A skill that spent no Energy and lands on an enemy earns 1 pip, at most 1 per unit turn |
| Cooldown | 2 turns on average, 4 at most (`COOLDOWN_MAX`). Landing a tier 2 status adds 1, a tier 3 adds 2 |
| Memory | `memory_cost` 1 to 3 slots. A unit has 4 (the Mage 6), and gear can add more |
| Charge | Most spells charge: the target is chosen now, AP is paid now and never refunded, and the skill lands some ticks later. The caster dying cancels it |

### 2. Who can learn it

- A skill has one primary discipline and an archetype (`docs/combat/skills.md`, "Skill Attributes").
- It lists the ranks it needs. A hybrid lists two disciplines.
- A class sets its home disciplines. An outside discipline stops at rank 1, so a hybrid that needs rank 2 of an outside discipline is out of that class's reach.

### 3. What it reads

- **A physical skill needs a wielded weapon** from its list (`required_weapons`: `MELEE`, `BLADES`, `LIGHT`, `SHOTS`) and scales with that weapon's grade.
- **It keeps its own aim,** but reads the wielded weapon's condition and matchup.
- **Magic reads the ground:** a spell has Advantage when the target stands on its school's ground, whatever is in hand.
- **Shapes hit everyone in them, allies too,** and the caster never.

### 4. What it may do

Only what `SkillDef` already has, unless a new field is agreed (`docs/combat/skills.md`, "What a skill can do"): dice and damage type, area, charge, `apply_status`, `vs_status`, `ground`, `heals`, `cleanses`, `restores_armor`, `restores_barrier`, `consumes_stacks`, `instant`, `personal_to`, `required_weapons`.

### 5. It must earn its slot

- **No skill is a plain upgrade of another** (criteria C5). A stronger skill costs more AP, Energy, memory or cooldown, or asks for a position.
- **Every reachable skill has a use** somewhere (C5).
- **It touches another system** (T7, the roadmap's fit test): the ground, stacks, position, or the weapon. A skill that only deals damage is a weapon attack.
- **The forecast shows it.** Hit chance, damage, the status it would land and the pip it would earn are readable before committing (T3).
- **The AI can use it.** `scripts/battle/ai_brain.gd` scores every ability; a skill it can't score is one-sided.

### 6. Instants

- An instant is a skill category: 2 AP plus any Energy on your own turn.
- As a reaction it costs 1 AP more, plus any walking, and only in a reaction window.
- Attacker's side: an instant dealing damage of the window's stack type. Hit unit's side: a defensive instant.
- The current list is in the reactions decision.

## Skills in the game

Every skill in `SkillCatalog._rows()` (`scripts/skills/skill_catalog.gd`), read from the code on 2026-11-07. When this list and the code disagree, the code wins: fix this list. Numbers are first-pass values.

How to read the columns:
- **Needs:** the discipline ranks to learn it, then a named recruit for a personal skill, then the weapons it needs wielded. MELEE is Sword, Spear, Axe or Mace. BLADES is Dagger or Sword. LIGHT is Dagger, Bow or Crossbow. SHOTS is Bow or Crossbow. Magic needs no weapon.
- **Area:** the radius around the target tile. 0 is the target alone.
- **Lands:** "now", or the ticks a charged skill waits (ceil(100 / charge speed)).
- **Roll:** Attack is d20 against AC with the named stat. Save is the target's save with the named stat; a passed save halves the damage. Sure hit has no roll.
- **Consumes stacks:** the skill spends Armor Shred or Fracture for a status tier (`SkillCatalog.CONSUMERS`). Every other damaging skill only builds stacks.
- **Instant:** also usable as a reaction, at 1 AP more.

### Warrior / Vanguard (STR)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Leaping Strike | 1 Warrior, MELEE | 2 | 0 | 2 | 1 | 3 | 0 | now | Attack (STR) | 1d8 phys | Strikes an enemy up to 3 tiles away for damage. Builds Armor Shred. |
| Shockwave Slam | 2 Warrior, MELEE | 2 | 2 | 3 | 2 | 2 | 1 | now | Save (DEX) | 2d6 phys | Deals damage to every unit within 1 tile of the target. Enemies hit are Restrained for 1 turn. |

### Warrior / Sentinel (STR, scales CON)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Iron Rebuke | 1 Warrior, MELEE | 2 | 0 | 1 | 1 | 1 | 0 | now | Attack (CON) | 1d6 phys | A retaliating blow for damage. Damage scales with CON. |
| Anchor Smash | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 1d10 phys | A crushing blow for damage. The target is Exposed for 1 turn. |

### Rogue / Assassin (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Backstab | 1 Rogue, BLADES | 2 | 1 | 2 | 1 | 1 | 0 | now | Attack (DEX) | 2d6 phys | A precise strike for damage. Your weapon's Advantage condition applies. |
| Death Mark | 2 Rogue, LIGHT | 1 | 1 | 3 | 2 | 4 | 0 | now | Attack (DEX) | 1d4 phys | Marks an enemy up to 4 tiles away for damage. The target is Exposed for 2 turns, so attacks against it have Advantage. |

### Rogue / Skirmisher (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Skirmish Cut | 1 Rogue, BLADES | 2 | 0 | 1 | 1 | 1 | 0 | now | Attack (DEX) | 1d6 phys | A quick cut for damage. |
| Sidearm Shot | 2 Rogue, LIGHT | 2 | 1 | 2 | 2 | 4 | 0 | now | Attack (DEX) | 1d6 phys | Accuracy 70. A mid-range shot for damage. |

### Ranger / Deadeye (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Aimed Shot | 1 Ranger, SHOTS | 2 | 0 | 2 | 1 | 8 | 0 | now | Attack (DEX) | 1d10 phys | A steady shot up to 8 tiles for damage. Your weapon's Advantage condition applies. |
| Headshot | 2 Ranger, SHOTS | 2 | 3 | 4 | 3 | 7 | 0 | now | Attack (DEX) | 2d8 phys | Accuracy 65. A devastating shot for damage. |

### Ranger / Pathfinder (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Snare Shot | 1 Ranger, SHOTS | 2 | 0 | 2 | 1 | 6 | 0 | now | Attack (DEX) | 1d4 phys | A pinning shot for damage. The target is Restrained for 1 turn. |
| Briar Trap | 2 Ranger, LIGHT | 2 | 1 | 3 | 2 | 5 | 1 | 4 ticks | Save (DEX) | 1d8 phys | Lay a trap on a tile. It springs after a short delay, dealing damage to every unit within 1 tile, who are then Restrained for 1 turn. |
| Oil Flask | 1 Ranger, LIGHT | 1 | 0 | 2 | 1 | 5 | 1 | now | Sure hit | 1d4 phys | Leaves oil. Throws oil over every tile within 1 of the target for damage. Oil slows, and fire races through it. |

### Tempest (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Gale Lance | 1 Tempest | 2 | 1 | 1 | 1 | 9 | 0 | 5 ticks | Save (DEX) | 2d6 magic | Leaves wind. A long-range lance of wind for damage. |
| Static Field | 2 Tempest | 2 | 1 | 2 | 2 | 7 | 1 | 7 ticks | Save (DEX) | 1d8 magic | Leaves lightning. Charges a tile, then deals damage to every unit within 1 tile, and to every unit in water joined to it. |

### Torrent (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Drench | 1 Torrent | 1 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Leaves water. Soaks an enemy for damage and leaves water on its tile. Wet for 2 turns. |
| Glacial Spike | 2 Torrent | 2 | 2 | 3 | 3 | 6 | 0 | 8 ticks | Save (DEX) | 3d8 magic | Leaves cold. Hurls a spike of ice for damage. A Wet target takes 50% more, which shatters Magic Barrier. |

### Cinder (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Flame Arc | 1 Cinder | 2 | 0 | 1 | 1 | 2 | 1 | now | Save (DEX) | 2d6 magic | Leaves fire. A sweep of flame within 2 tiles, dealing damage to every unit within 1 tile of the target, and leaving fire. Allies and the caster are caught too. |
| Pyre Burst | 2 Cinder | 2 | 3 | 4 | 3 | 3 | 2 | 6 ticks | Save (DEX) | 3d6 magic | Leaves fire. Ignites a tile, then deals damage to every unit within 2 tiles. Allies and the caster are caught too. |

### Verdant (WIS)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Thorn Lash | 1 Verdant | 2 | 0 | 2 | 1 | 4 | 0 | now | Sure hit | 1d6 magic | A whip of thorns for damage. The target is Restrained for 1 turn. |
| Vine Snare | 2 Verdant | 2 | 2 | 3 | 2 | 5 | 1 | now | Save (STR) | 1d8 magic | Leaves brambles. Vines burst up under every unit within 1 tile, dealing damage and Restraining enemies for 2 turns. |
| Mend | 1 Verdant | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Restores damage HP to an ally within 4 tiles. |
| Cleanse | 2 Verdant | 2 | 2 | 3 | 2 | 4 | 0 | now | Sure hit | 1d4 magic | Restores damage HP to an ally within 4 tiles and removes Exposed, Restrained, Wet, Obscured, Stunned and Silenced. |

### Tremor (WIS)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Seismic Jolt | 1 Tremor | 2 | 0 | 1 | 1 | 6 | 1 | now | Sure hit | 2d4 magic | A jolt through the ground, dealing damage to every unit within 1 tile. Magical damage builds Fracture. |
| Rending Quake | 2 Tremor | 2 | 3 | 4 | 3 | 5 | 2 | 8 ticks | Save (CON) | 2d6 magic | Leaves rubble. A localized quake that lands after a short delay, dealing damage to every unit within 2 tiles. Heavy Fracture. |

### Personal (one named recruit each, `data/run/recruits.gd`)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Shield Bash | 1 Warrior, Bram only, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d8 phys | Bram's bash for damage. The target is Exposed for 1 turn. |
| Wide Cut | 1 Warrior, Hild only, MELEE | 2 | 0 | 2 | 1 | 1 | 1 | now | Save (DEX) | 1d6 phys | Hild's sweep for damage to every unit within 1 tile of the target. |
| Quick Shot | 1 Ranger, Wren only, SHOTS | 2 | 0 | 1 | 1 | 6 | 0 | now | Attack (DEX) | 1d6 phys | Wren's fast shot for damage. |
| Low Stab | 1 Ranger, Tam only, BLADES | 2 | 0 | 1 | 1 | 1 | 0 | now | Attack (DEX) | 1d8 phys | Tam's low strike for damage. |
| Cinder Dart | 1 Cinder, Sera only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Sera's dart of fire for damage. |
| Frost Dart | 1 Torrent, Odo only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Odo's dart of cold for damage. Wet for 1 turn. |
| Soft Mend | 1 Verdant, Lume only | 1 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Lume restores damage HP to an ally within 3 tiles. |
| Stone Fist | 1 Tremor, Garth only | 2 | 0 | 2 | 1 | 1 | 0 | now | Sure hit | 1d8 magic | Leaves rubble. Garth's blow for damage, leaving rubble. |
| Hook Cut | 1 Warrior, Bracken only, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d10 phys | Bracken's heavy cut for damage. |
| Snap Shot | 1 Ranger, Ness only, SHOTS | 1 | 0 | 1 | 1 | 5 | 0 | now | Attack (DEX) | 1d4 phys | Ness's light shot for damage. |
| Ember Lash | 1 Cinder, Ivo only | 2 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Leaves fire. Ivo's lash for damage, leaving fire. |
| Thorn Touch | 1 Verdant, Mor only | 1 | 0 | 2 | 1 | 2 | 0 | now | Sure hit | 1d4 magic | Leaves brambles. Mor's touch for damage, leaving brambles. |

### Hybrids (ranks in two disciplines; the first sets the stat)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Steam Burst | 2 Cinder, 1 Torrent | 2 | 2 | 3 | 2 | 5 | 1 | 6 ticks | Save (DEX) | 2d8 magic | Leaves smoke. Fire meets water: scalds every unit within 1 tile of a charged tile for damage. Wet for 1 turn. |
| Storm Surge | 2 Tempest, 1 Torrent | 2 | 2 | 3 | 2 | 7 | 0 | 5 ticks | Save (DEX) | 2d6 magic | Lightning through water: strikes one target for damage. A Wet target takes 50% more. |
| Mudslide | 2 Tremor, 1 Torrent | 2 | 2 | 3 | 2 | 5 | 1 | now | Save (STR) | 1d8 magic | Earth and water: a surge of mud dealing damage to every unit within 1 tile. Enemies hit are Restrained for 1 turn. |
| Thorn Volley | 2 Ranger, 1 Verdant, SHOTS | 2 | 1 | 3 | 2 | 6 | 0 | now | Attack (DEX) | 1d8 phys | A shot wrapped in vines for damage. The target is Restrained for 1 turn. |

### Instants (also reactions)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Opening Slash | 1 Rogue, BLADES | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (DEX) | 1d6 phys | Instant. A cut into an opening for damage. Spends Shred on a status: consume. |
| Pin Shot | 1 Ranger, SHOTS | 2 | 0 | 2 | 1 | 5 | 0 | now | Attack (DEX) | 1d6 phys | Instant. A fast shot up to 5 tiles for damage. |
| Spark | 1 Tempest | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Instant. A snap of lightning up to 4 tiles for damage. |
| Flash | 1 Cinder | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Instant. A burst of flame up to 4 tiles for damage. Spends Fracture on a status: consume. |
| Counter Cut | 1 Warrior, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d6 phys | Instant. A quick answering blow for damage. |
| Ice Shard | 1 Torrent | 2 | 0 | 2 | 1 | 4 | 0 | now | Sure hit | 1d6 magic | Instant. A shard of ice up to 4 tiles for damage. |
| Thorn Flick | 1 Verdant | 2 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Instant. A flick of thorns up to 3 tiles for damage. |
| Ground Snap | 1 Tremor | 2 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Instant. The ground snaps under an enemy up to 3 tiles away for damage. |
| Brace | 1 Warrior, MELEE | 2 | 1 | 3 | 1 | 2 | 0 | now | Sure hit |  | Instant. An ally within 2 tiles restores 6 Armor, up to its max. |
| Water Ward | 1 Torrent | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles restores 6 Barrier, up to its max. |
| Battle Hymn | 1 Verdant | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles has +2 STR, DEX and INT mods through its next turn. |
| Stone Skin | 1 Tremor | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles has +2 CON and WIS mods through its next turn. |

### Not in the catalog

| Action | Rule | Where |
|---|---|---|
| Weapon attack | Each family's own attack and form | `docs/combat/weapon_design.md` |
| Staff basic spell | A free basic spell of the staff's school, range 4. Costs no Energy, and earns it | `Weapons.STRIKES` |
| Dash | 1 AP. Run in a straight line, up to Move tiles, once a turn. Draws opportunity attacks | `scripts/battle/opportunities.gd` `MOVE_TEXT` |
| Jump | 1 AP. Leap up to 2 tiles over units, gaps and ground, and one level higher than walking. Draws no opportunity attacks | Same |
| Disengage | 1 AP. No opportunity attacks against you for the rest of the turn | Same |
| Pass Energy | 0 AP. Give a pip to an ally anywhere, into its Borrow slot | Same |
| Scene opportunity | 2 AP, from beside the object, at most one per scene. Enemies use them too | `docs/features.md`, "Ground" |
| Item actives | The item's own AP and cooldown | `docs/inventory/item_design.md` |
| Aeromancy sample spells | Chain Arc, Thunder, Bolt, Surge. Off in real play | `docs/combat/spell_system.md` |

## Skill ideas

| Idea | In the game's terms | Verdict |
|---|---|---|
| Delay | A hit pushes the target's next turn later on the charge timeline, by a number of ticks | Fits: turn order is already the charge timeline. As a status it is Delayed (`docs/combat/status_design.md`) |
| Action Advance | An ally's next turn comes sooner, by a number of ticks | Fits. It needs a limit, such as "not past the caster's own next turn", or two units can loop |
| Swap | Trade places with an ally or an enemy in range | Fits: it puts a unit onto ground, so it meets the surfaces. It is movement, not a teleport, if it needs a clear line |
| Pull (Hook) | Drag a unit 1 or more tiles toward you | Fits: the reverse of the Mace's push, using the same bump rule. Pulling onto fire meets the ground |
| Consume | Spend a surface under the target or yourself for an effect, such as fire for the next skill's damage | Fits: it uses the ground and a skill |
| Anchor | The skill works only while you stand on a given surface | Fits, as the skill's own condition. Magic's Advantage already reads the target's ground, so make this the caster's |
| Hit-and-run (Pivot) | After the attack, a free walk of up to 3 tiles away | Fits as a skill or a T3 weapon effect. The Dagger's form already lets it walk away without an opportunity attack. "Behind full cover" needs cover, which the game doesn't have |

Not built and already listed in `docs/combat/skills.md`: Taunt and intercept, stealth, Overwatch, updrafts, leaps as skills. "Shove and knock off ledges" is undecided in the roadmap, so Pull and Swap off a ledge wait for that answer.

## Adding a skill

1. **Write its row** in `SkillCatalog._rows()` (`scripts/skills/skill_catalog.gd`): discipline, archetype, requirements, dice, AP, Energy, cooldown, memory, effect sentence, and its extras.
2. **Check rule 5:** what it costs that its neighbours don't, and which system it touches.
3. **A new effect** needs a `SkillDef` field, its rule in the Battle, its forecast line, AI scoring and a test.
4. **A spell with aim steps or tiers** is a `SpellDef` with a behaviour: `docs/combat/spell_system.md`, "Adding a spell".
5. **Read the card** on the hotbar and in the Skills tab.
