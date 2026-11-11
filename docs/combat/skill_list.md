# Skill list

Every skill the game has, and where the catalog falls short of the design guide. Kept apart from `docs/combat/skill_design.md`, which is only for designing. Skills planned but not built are in `docs/backlog/`.

## Built today, by archetype

The full list of each archetype's skills in the catalog. What each archetype is for is in `docs/combat/skill_design.md`, "Start from the archetype's job".

| Discipline / archetype | Skills |
|---|---|
| Warrior / Vanguard | Lunge, Hamstring, Shockwave Slam, Pounce, Break Open, Haymaker, Run Down, Skullsplitter |
| Warrior / Sentinel | Shove, Anchor Smash, Stagger, Pin Down, Punish, Challenge, Take the Place, Counter Cut, Brace |
| Rogue / Assassin | Backstab, Death Mark |
| Rogue / Skirmisher | Skirmish Cut, Sidearm Shot, Opening Slash |
| Ranger / Deadeye | Aimed Shot, Headshot, Pin Shot |
| Ranger / Pathfinder | Snare Shot, Briar Trap, Oil Flask |
| Tempest / Thunderer | Static Field, Spark, Storm Surge |
| Tempest / Windwalker | Gale Lance |
| Torrent / Tidecaller | Drench, Water Ward, Frost Dart |
| Torrent / Frostbinder | Glacial Spike, Ice Shard |
| Cinder / Firebrand | Flame Arc, Flash, Ember Lash |
| Cinder / Pyromancer | Pyre Burst, Cinder Dart, Steam Burst |
| Verdant / Mender | Mend, Cleanse, Battle Hymn, Soft Mend |
| Verdant / Thornweaver | Thorn Lash, Vine Snare, Thorn Flick, Thorn Touch |
| Tremor / Earthshaper | Stone Skin, Stone Fist, Mudslide |
| Tremor / Quakebreaker | Seismic Jolt, Rending Quake, Ground Snap |

## Where the catalog falls short today

Read against `docs/combat/skill_design.md` on 2026-11-07, to fix when skills are next tuned:
- **Only damage, with no question:** Skirmish Cut, Sidearm Shot, Headshot, Quick Shot, Low Stab, Snap Shot, Cinder Dart, and the damage instants (Pin Shot, Spark, Counter Cut, Ice Shard, Thorn Flick, Ground Snap). Haymaker is a plain big hit on purpose: its question is "do I have Advantage?" They read the weapon's condition, but nothing else asks a question.
- **Traps (owner, 2026-11-08: no traps as a mechanic):** Briar Trap goes when the Pathfinder is redone. Today's Pathfinder skills (Snare Shot, Briar Trap, Oil Flask) also don't do its new job, mobility and peeling.
- **Put a status on without being a stack payoff (rule 7, 2026-11-08):** Hamstring, Shockwave Slam, Pin Down, Shield Bash (Restrained or Exposed); Death Mark (Exposed); Snare Shot, Briar Trap, Thorn Volley (Restrained); Drench, Frost Dart, Steam Burst (Wet); Thorn Lash, Mudslide (Restrained). Each becomes a stack payoff, lays ground that gives the status (Drench making water, as the ground already makes Wet), or loses the status. Anchor Smash and Vine Snare already spend stacks.
- **Fixed in the Warrior rework (2026-11-07):** Leaping Strike became Lunge (a Restrained payoff), Iron Rebuke was cut, Pounce really leaps, and the Sentinel got Challenge and Take the Place as protector skills.

## Skills in the game

Every skill in `SkillCatalog._rows()` (`scripts/skills/skill_catalog.gd`), read from the code on 2026-11-07, after the Fighter line's rework (`docs/decisions/combat/2026-11-07-warrior-skills.md`). When this list and the code disagree, the code wins: fix this list. Numbers are first-pass values.

How to read the columns:
- **Needs:** the discipline ranks to learn it, then a named recruit for a personal skill, then the weapons it needs wielded. MELEE is Sword, Spear, Axe or Mace. BLADES is Dagger or Sword. LIGHT is Dagger, Bow or Crossbow. SHOTS is Bow or Crossbow. Magic needs no weapon.
- **Area:** the radius around the target tile. 0 is the target alone.
- **Lands:** "now", or the ticks a charged skill waits (ceil(100 / charge speed)).
- **Roll:** Attack is d20 against AC with the named stat. Save is the target's save with the named stat; a passed save halves the damage. Sure hit has no roll.
- **Consumes stacks:** the skill spends Armor Shred or Fracture for a status tier (`SkillCatalog.CONSUMERS`). Every other damaging skill only builds stacks.
- **Riders** (Fighter line, `SkillDef`): `push_tiles` pushes straight back (a blocked push bumps for 3), `pull_tiles` pulls toward the user, `spd_down` lowers SPD until the target's next turn starts, `challenges` puts on Challenged, `swaps` trades tiles with an ally in a clear line, `leaps` lands next to the target first. They land only on a hit that wasn't missed or saved.
- **Instant:** also usable as a reaction, at 1 AP more.

### Warrior / Vanguard (STR)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Lunge | 1 Warrior, MELEE | 2 | 0 | 2 | 1 | 3 | 0 | now | Attack (STR) | 1d8 phys | Strikes an enemy up to 3 tiles away for damage. Builds Armor Shred. A Restrained target takes 25% more. |
| Hamstring | 1 Warrior, MELEE | 1 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d4 phys | Cuts at the legs for damage. The target is Restrained for 1 turn, so attacks against it have Advantage. |
| Shockwave Slam | 2 Warrior, MELEE | 2 | 2 | 3 | 2 | 2 | 1 | now | Save (DEX) | 2d6 phys | Deals damage to every unit within 1 tile of the target. Enemies hit are Restrained for 1 turn. |
| Pounce | 2 Warrior, MELEE | 2 | 1 | 3 | 2 | 1 | 0 | now | Attack (STR) | 1d8 phys | Leaps to a free tile next to an enemy up to Move - 1 tiles away, over units and gaps, with no opportunity attacks, then strikes for damage. Builds Armor Shred. |
| Break Open | 2 Warrior, MELEE | 1 | 1 | 3 | 2 | 1 | 0 | now | Attack (STR) | 1d4 phys | Cracks the guard for damage. Spends Shred on a status: consume. |
| Haymaker | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 2d6 phys | Accuracy 60. A huge swing for damage. |
| Run Down | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 3 | 0 | now | Attack (STR) | 1d10 phys | Hunts an enemy up to 3 tiles away for damage. A Slowed target takes 40% more. |
| Skullsplitter | 2 Warrior, MELEE | 2 | 3 | 4 | 3 | 1 | 0 | now | Attack (STR) | 2d8 phys | Accuracy 65. A devastating blow for damage. Spends Shred on a status: consume. |

### Warrior / Sentinel (STR)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Shove | 1 Warrior, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d6 phys | Shoves the target 1 tile straight back for damage. If it can't move, it takes 3 more. |
| Anchor Smash | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 1d10 phys | A crushing blow for damage. The target is Exposed for 1 turn. Spends Shred on a status: consume. |
| Stagger | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 1d6 phys | A jarring blow for damage. The target's SPD is 3 lower until its next turn starts, so it acts later. |
| Pin Down | 2 Warrior, MELEE | 2 | 1 | 3 | 2 | 1 | 0 | now | Attack (CON) | 1d6 phys | Pins the target under your weight for damage. It is Restrained for 2 turns, so attacks against it have Advantage. Damage scales with CON. |
| Punish | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 1d10 phys | Punishes an opening for damage. An Exposed target takes 25% more. |
| Challenge | 2 Warrior, MELEE | 1 | 1 | 3 | 2 | 3 | 0 | now | Sure hit |  | An enemy within 3 tiles is Challenged until the end of its next turn: it deals 25% less to anyone but you, and enemies favour you as a target. One Challenge at a time. |
| Take the Place | 2 Warrior, MELEE | 1 | 1 | 3 | 2 | 3 | 0 | now | Sure hit |  | Swaps places with an ally within 3 tiles in a clear line. Neither draws opportunity attacks. |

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
| Wide Cut | 1 Warrior, Hild only, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d6 phys | Hild drives the target 2 tiles straight back for damage. If it can't move the full way, it takes 3 more. |
| Quick Shot | 1 Ranger, Wren only, SHOTS | 2 | 0 | 1 | 1 | 6 | 0 | now | Attack (DEX) | 1d6 phys | Wren's fast shot for damage. |
| Low Stab | 1 Ranger, Tam only, BLADES | 2 | 0 | 1 | 1 | 1 | 0 | now | Attack (DEX) | 1d8 phys | Tam's low strike for damage. |
| Cinder Dart | 1 Cinder, Sera only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Sera's dart of fire for damage. |
| Frost Dart | 1 Torrent, Odo only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Odo's dart of cold for damage. Wet for 1 turn. |
| Soft Mend | 1 Verdant, Lume only | 1 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Lume restores damage HP to an ally within 3 tiles. |
| Stone Fist | 1 Tremor, Garth only | 2 | 0 | 2 | 1 | 1 | 0 | now | Sure hit | 1d8 magic | Leaves rubble. Garth's blow for damage, leaving rubble. |
| Hook Cut | 1 Warrior, Bracken only, MELEE | 2 | 0 | 2 | 1 | 2 | 0 | now | Attack (STR) | 1d8 phys | Bracken's hooked cut for damage. The enemy is pulled 1 tile toward you, if the tile is free. |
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

The full list of actions a unit has outside the skill catalog.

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
