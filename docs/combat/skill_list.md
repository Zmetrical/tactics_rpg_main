# Skill list

Every skill the game has, and where the catalog falls short of the design guide. Kept apart from `docs/combat/skill_design.md`, which is only for designing. Skills planned but not built are in `docs/backlog/`.

## Built today, by archetype

The full list of each archetype's skills in the catalog. What each archetype is for is in `docs/combat/skill_design.md`, "Start from the archetype's job".

| Discipline / archetype | Skills |
|---|---|
| Warrior / Vanguard | Lunge, Shockwave Slam, Pounce, Break Open, Haymaker, Run Down, Skullsplitter, Chain Drag, Explosive Breach |
| Warrior / Sentinel | Challenge, Shared Burden, Shield Wall, Vigil, Guardian Leap, Hold Fast, Shore Up, Watchful Guard, Reprisal, Counter Cut, Bastion Blow, Hamstring, Pin Down, Taunting Blow, Brace |
| Rogue / Assassin | Smokescreen, Vanish, Lurk, Shadowstep, Slip the Net, Evade, Exploit, Isolate, Seam Strike, Ambush, Bide, Pass the Baton, Clipped Tendon, Spoil the Guard, Slip the Reflex, Pendulum, Pivot Throw |
| Rogue / Skirmisher | Flowing Cut, Tumble, Nick, Pinwheel, Needle Rain, Ricochet Shot, Running Shot, Build Speed, Moving Target, Change of Prey, Keep the Beat, Call the Cue, Harry, Knock the Wind Out, Scatter Kick |
| Ranger / Deadeye | Bullseye Line, Slow Draw, Unbroken Aim, Double Nock, Sunder Bolt, Snap Interrupt, Sidestep, Plant Your Feet, Spotter's Call, Sighted Shot, Suppressing Fire, Foul the Reflex |
| Ranger / Pathfinder | Escape Route, Overtake, Tether, Trail Runner, Lend an Eye, Drive Back, Interdict Shot, Disengage Volley, Hound, Intercept, Spooking Shot |
| Tempest / Thunderer | Arc Jump, Crowd Surge, Bridge, Thunder Orb, Thunderhead, Ground Fault, Smoke Arc, Rolling Thunder, Eyewall, Resonance, Sheet Lightning, Discharge, Ball Lightning, Borrowed Lightning, Faraday Veil, Lightning Rod, Linked Current, Spark, Storm Surge |
| Tempest / Windwalker | Nudge, Slipstream, Gale Haul, Gust Swap, Vortex Draw, Whirl, Cinder Drive, Squall, Sandblast, Gust Front, Fogbank, Drift Bank, Thermal, Wind Wall, Counter-Gust, Redirect |
| Torrent / Tidecaller | Tide Pool, Spring, Moat, Water Tentacle, Grasping Tide, Wave Crest, Whirlpool, Spout Lift, Brine Spit, Shell Rise, Wellspout, Hardwater, Rinse, Tidal Focus, Undertow Hold, Saturate, Siphon, Frost Dart |
| Torrent / Frostbinder | Frost Field, Freeze the Pool, Icicle Burst, Deep Freeze, Cold Snap, Ice Block, Glide, Glaze, Flash Freeze, Absolute Zero, Shatterpoint, Cold Read, Needle Volley, Frostbite Mark, Freeze Solid, Brittle, Encase, Iceshatter |
| Cinder / Firebrand | Halo, Lighthouse, Corona Lash, Solar Flare, Glint, Glare, Noon Beam, Eclipse, Dazzle Turn, Moth to Flame, Afterimage, Dispel the Shadows, Shaded Eyes, Radiant Ward, Pincer Light, Warm Glow, Transfix, Overexposure, Flash |
| Cinder / Pyromancer | Wildfire, Wall of Flame, Fuel Line, Flare Lash, Flame Burst, Backdraft Jet, Ember Step, Combust, Flashover, Detonate, Cinder Rain, Burnout, Contagion, Firebreak, Fireproof, Ignite, Spreading Burn, Scorch, Cinder Dart, Ember Lash, Steam Burst |
| Verdant / Mender | Grove, Bloom Burst, Root Mend, Pollen Lift, Triage, Mend Chain, Bud, Regrowth, Graft, Purge, Absorb Affliction, Ward Seed, Rescue Bloom, Last Leaf, Quickening, Empower, Extend, Lifebond, Wilt, Thorn Prick, Battle Hymn, Soft Mend |
| Verdant / Thornweaver | Bramble Patch, Hedge Line, Grasping Roots, Thorn Burst, Creeping Vines, Barbed Hold, Vine Lasso, Pull Together, Grapple, Briar Ward, Hold for the Party, Snag, Barbs, Thorn Harvest, Lash Back, Strangling Growth, Untangle, Snare, Disarm, Vine Link, Thorn Touch |
| Tremor / Earthshaper | Pebble Shot, Rock Fall, Stone Stomp, Fault Spike, Crag Toss, Boulder, Rock Barrage, Countdown Cairns, Millrace, Rolling Slab, Ripple Spike, Raise Ground, Stone Wall, Shove, Rockslide, Earthen Wall, Shrapnel, Pull Wall, Push Wall, Seesaw, Granite Guard, Earth Mantle, Stoneform, Ironhide, Petrify, Sink, Pebble Toss |
| Tremor / Quakebreaker | Rattle, Dive, Heavy Tread, Slide, Bedrock Knock, Counter-Tide, Funnel Wave, Fan Quake, Wavefront, Closing Fault, Resonance Trap, Creeping Fault, Collision Waves, Tremor Pulse, Excavation, Shaft, Skew, Cut Short, Late Bell, Echo Quake, Grab, Pillar, Calcify, Settle Down, Hourglass Armor |

## Where the catalog falls short today

Read against `docs/combat/skill_design.md` on 2026-11-07, to fix when skills are next tuned:
- **Only damage, with no question:** Skirmish Cut, Sidearm Shot, Headshot, Quick Shot, Low Stab, Snap Shot, Cinder Dart, and the damage instants (Pin Shot, Spark, Counter Cut, Ice Shard, Thorn Flick, Ground Snap). Haymaker is a plain big hit on purpose: its question is "do I have Advantage?" They read the weapon's condition, but nothing else asks a question.
- **Traps (owner, 2026-11-08: no traps as a mechanic):** Briar Trap was cut with the Pathfinder's old set on 2026-11-11.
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
| Shockwave Slam | 2 Warrior, MELEE | 2 | 2 / 3 / 4 | 3 | 2 | 2 | 1 | now | Save (DEX) | 2d6 / 2d8 / 2d10 phys | Deals damage to every unit within 1 tile of the target, allies too. Spends every Armor Shred on each enemy that fails: 1-2 for Restrained I, 3 or more for Slow II. |
| Pounce | 2 Warrior, MELEE | 2 | 1 | 3 | 2 | 1 | 0 | now | Attack (STR) | 1d8 phys | Leaps to a free tile next to an enemy up to Move - 1 tiles away, over units and gaps, with no opportunity attacks, then strikes for damage. Builds Armor Shred. |
| Break Open | 2 Warrior, MELEE | 1 | 1 | 3 | 2 | 1 | 0 | now | Attack (STR) | 1d4 phys | Cracks the guard for damage. Spends every Armor Shred on the target: 1-2 for Vulnerable I, 3-4 for Slow II, 5 for Stunned III. |
| Haymaker | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 2d6 phys | Accuracy 60. A huge swing for damage. |
| Run Down | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 3 | 0 | now | Attack (STR) | 1d10 phys | Hunts an enemy up to 3 tiles away for damage. A Slowed target takes 40% more. |
| Skullsplitter | 2 Warrior, MELEE | 2 | 3 | 4 | 3 | 1 | 0 | now | Attack (STR) | 2d8 phys | Accuracy 65. A devastating blow for damage. Spends every Armor Shred on the target: 1-2 for Vulnerable I, 3-4 for Vulnerable II, 5 for Vulnerable III. |
| Chain Drag | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | 3 / 4 / 5 | 0 | now | Attack (STR) | None | Needs 3 Armor Shred on the target and spends 3. Pulls the enemy to the tile next to you. |
| Explosive Breach | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | Self | 1 | now | Save (STR) | None | Every enemy next to you makes a STR save or is pushed 1 / 2 / 3 tiles straight away. Stops early at a wall or unit, with no bump. |

### Warrior / Sentinel (STR)

Built 2026-11-11 from `docs/backlog/sentinel_skills.md`. "Weapon" dice and range are the wielded weapon's. Tiers are Base / Tier 2 / Tier 3.

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Challenge | 2 Warrior, MELEE | 1 | 1 / 2 / 3 | 3 | 2 | Self | 1 / 2 / 3 | now | Sure hit | None | Each enemy near you with 3 or more Armor Shred spends 3 and is Challenged II until your next turn. |
| Shared Burden | 2 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 2 | 2 / 3 / 4 | 0 | now | Sure hit | None | Until your next turn, you take half of any damage dealt to the ally. |
| Shield Wall | 2 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 2 | Self | 0 | now | Sure hit | None | Until your next turn, 1 / 2 / 3 times: a physical attack aimed at an ally next to you, you swap in and take it. |
| Vigil | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | 4 | 0 | now | Sure hit | None | Until your next turn, when the ally is attacked you step next to it, up to 2 / 3 / 4 tiles, free. |
| Guardian Leap | 2 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 2 | Move - 1 / Move / Move + 1 | 0 | now | Sure hit | None | Leaps beside an ally with no opportunity attacks. The ally is Guarded through its next turn. |
| Hold Fast | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | Self | 1 | now | Sure hit | None | You and each ally next to you restore 1d6 / 1d8 / 1d10 Armor. You can't walk this turn. |
| Shore Up | 2 Warrior, MELEE | 1 | 1 / 2 / 3 | 3 | 2 | 4 | 0 | now | Sure hit | None | An ally is Mending for 2 turns; tiers add the 1 / 2 most worn allies in range. You can't walk this turn. |
| Watchful Guard | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | Self | 0 | now | Sure hit | None | Until your next turn, your first 1 / 2 / 3 opportunity attacks cost nothing and trigger up to 2 tiles away. |
| Reprisal | 2 Warrior, MELEE | 2 | 0 / 1 / 2 | 3 | 2 | Weapon | 0 | now | Attack (STR) | Weapon, +0 / 1 / 2 steps | Instant. When an enemy hits an ally within your reach, strike it. |
| Counter Cut | 1 Warrior, MELEE | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | 0 | now | Attack (STR) | Weapon | Instant. Hit an enemy that just hit you in melee; +25 / 35 / 50% if you haven't moved. |
| Bastion Blow | 2 Warrior, MELEE | 2 | 0 / 1 / 2 | 2 | 2 | Weapon | 0 | now | Attack (STR) | Weapon | You restore Armor equal to half the damage dealt, at most 6 / 8 / 10. |
| Hamstring | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d4 / 1d6 / 1d8 phys | Spends every Armor Shred: 1-2 for Slow I, 3-4 for Slow II, 5 for Slow III. |
| Pin Down | 2 Warrior, MELEE | 2 | 1 / 2 / 3 | 2 | 2 | 1 | 0 | now | Attack (CON) | Weapon, -1 / 0 / +1 step | Spends every Armor Shred: Restrained I, for 2 turns at 3-4, Stunned III at 5. |
| Taunting Blow | 2 Warrior, MELEE | 2 | 1 / 2 / 3 | 2 | 2 | Weapon | 0 | now | Attack (STR) | Weapon, -1 / 0 / +1 step | Spends every Armor Shred: Challenged I at 1-2, II at 3-4, III at 5. |
| Brace | 1 Warrior, MELEE | 2 | 1 | 3 | 1 | 2 | 0 | now | Sure hit | None | Instant. An ally within 2 tiles restores 6 Armor, up to its max. |

### Rogue / Assassin (DEX)

Built 2026-11-11. Every one is tiered; ranks, costs, cooldowns and what each tier raises are in `docs/backlog/assassin_skills.md`, "Tiered proposal". Each needs a Dagger or Sword (BLADES). "Weapon" dice and range are the wielded weapon's.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Smokescreen | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channels Smoke on a tile and the 4 around it for 20 / 30 / 40 ticks. Walk freely; acting lets it go |
| Vanish | Mobility | 2 | 1 | 1 / 2 / 3 | 2 | Move to a free Smoke tile within 4 / 5 / 6, with no opportunity attacks |
| Lurk | Buff | 1 | 1 | 1 / 2 / 3 | 3 | In Smoke you meet your weapon's Advantage condition, for 1 / 2 / 3 turns |
| Shadowstep | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | To the free tile behind an enemy within 3 / 4 / 5, with no opportunity attacks |
| Slip the Net | Mobility, Instant | 2 | 1 | 1 / 2 / 3 | 2 | When an enemy steps next to you, move to a free tile within 2 / 3 / 4 |
| Evade | Guard, Instant | 1 | 1 | 1 / 2 / 3 | 2 | The next 1 / 2 / 3 melee attacks on you before your next turn roll with Disadvantage |
| Exploit | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | Weapon dice, +0 / 1 / 2 steps. 1 AP back on a hit against Exposed I or Restrained I, once a turn |
| Isolate | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | Moves an adjacent enemy 1 / 2 / 3 tiles straight away from its nearest ally |
| Seam Strike | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | Weapon dice, +1% for each 2% of the target's Armor gone, up to +30 / 40 / 50% |
| Ambush | Weapon strike, Instant | 2 | 2 | 0 / 1 / 2 | 3 | When an enemy steps onto the tile you face, strike it; +0 / 1 / 2 steps |
| Bide | Tempo | 1 | 1 | 1 / 2 / 3 | 3 | Ends your turn; your next comes right after an enemy within 4 / 6 / 8 |
| Pass the Baton | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | As your turn ends, swap turn-order places with an ally within 3 / 5 / 7 |
| Clipped Tendon | Stack payoff | 1 | 1 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Dragging I / II / III |
| Spoil the Guard | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Stiff Neck I, II at 3+ |
| Slip the Reflex | Stack payoff | 1 | 1 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Flat-Footed I, II at 3+ |
| Pendulum | Weapon strike, Mobility | 2 | 2 | 1 / 2 / 3 | 3 | Darts up to 2 / 3 / 4 tiles to strike, then returns, with no opportunity attacks |
| Pivot Throw | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | Swap tiles with an enemy in a clear line within 1 / 2 / 3; it ends facing away |

### Rogue / Skirmisher (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
Built 2026-11-11. The table here is the outline; ranks, ranges and what each tier raises are in `docs/backlog/skirmisher_skills.md`, "Tiered proposal". Stride is the tiles walked this turn, Spread the different enemies hit this turn.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Flowing Cut | Weapon strike, Mobility | 1 | 2 | 0 / 1 / 2 | 2 | Weapon dice, then 2 / 3 / 4 free tiles, no opportunity attacks this turn |
| Tumble | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | 2 / 3 / 4 free tiles, no opportunity attacks this turn |
| Nick | Weapon strike | 1 | 1 | 0 / 1 / 2 | 1 | 50 / 60 / 70% of weapon dice; a hit adds 1 Armor Shred |
| Pinwheel | Weapon strike, Area | 2 | 2 | 0 / 1 / 2 | 2 | Every enemy next to you, for 60 / 70 / 80% of weapon dice |
| Needle Rain | Weapon strike, Charged, Area | 2 | 2 | 0 / 1 / 2 | 3 | Bow. Lands after 4 ticks, weapon dice -2 / -1 / 0 steps; 1 Shred on each unit hit |
| Ricochet Shot | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | Bow or Crossbow; the nearest other enemy within 3 of the target takes 50 / 65 / 80% |
| Running Shot | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | Advantage with Stride 3 / 2 / 1, in place of the weapon's condition |
| Build Speed | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | +1 per tile of Stride, at most +3 / 4 / 5 |
| Moving Target | Guard | 1 | 1 | 1 / 2 / 3 | 3 | With Stride 3 / 2 / 1, Elusive through your next turn |
| Change of Prey | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | 1 AP back on an enemy you haven't hit this turn, once a turn; +0 / 1 / 2 steps |
| Keep the Beat | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | With Spread 2, your next 1 / 2 / 3 turns each come 10 ticks sooner, at most 10 a round |
| Call the Cue | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | An ally within 4 / 6 / 8: its next turn 10 ticks sooner, at most 10 a round |
| Harry | Stack payoff, Area | 2 | 1 | 1 / 2 / 3 | 3 | Each enemy within 1 / 2 / 3 spends every Shred: Slow I, Slow II at 3+ |
| Knock the Wind Out | Stack payoff | 1 | 1 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Winded I, Winded II at 3+ |
| Scatter Kick | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | Pushes an adjacent enemy 1 / 2 / 3 tiles, then you step into the tile it left |

### Ranger / Deadeye (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/deadeye_skills.md`, "Tiered proposal". Bow or Crossbow; Bullseye Line the Crossbow. Settled: hasn't walked this turn. Quarry: the enemy it damaged last.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Bullseye Line | Weapon strike | 2 | 2 | 0 / 1 / 2 | 3 | Down a line to the first wall: the first unit weapon dice, each behind 50 / 65 / 80%. Allies too |
| Slow Draw | Weapon strike, Charged | 1 | 2 | 0 / 1 / 2 | 2 | Draws 3 / 6 / 9 ticks, then weapon dice 1 / 2 / 3 steps up at the tile |
| Unbroken Aim | Weapon strike | 1 | 2 | 0 / 1 / 2 | 1 | +2 per shot in a row at the Quarry while Settled, at most +4 / 6 / 8 |
| Double Nock | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | Two shots, each 50 / 60 / 70% of weapon dice |
| Sunder Bolt | Weapon strike | 2 | 2 | 0 / 1 / 2 | 3 | Weapon dice 1 / 2 / 3 steps up, only to Physical Armor |
| Snap Interrupt | Weapon strike, Tempo | 1 | 2 | 0 / 1 / 2 | 2 | A charging target's charge lands 3 / 5 / 7 ticks later |
| Sidestep | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | To a free tile within 1 / 2 / 3, not walking, so you stay Settled. Opportunity attacks still come |
| Plant Your Feet | Buff | 1 | 1 | 1 / 2 / 3 | 3 | Planted: your shots reach +2 / 3 / 4 until you walk |
| Spotter's Call | Buff | 2 | 1 | 1 / 2 / 3 | 3 | An ally within 4 spots: your shots at enemies within 2 of it +10 / 15 / 20% to hit |
| Sighted Shot | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Sighted I / II / III |
| Suppressing Fire | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Suppressed I / II / III |
| Foul the Reflex | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Rattled I / II / III |

### Ranger / Pathfinder (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/pathfinder_skills.md`, "Tiered proposal". Bow or Crossbow. Trail: the tiles it walked this turn, kept until its next. Closing In: an enemy that ended a walk within 2 of an ally, nearer than it started.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Escape Route | Mobility | 2 | 1 | 1 / 2 / 3 | 3 | Dart to a tile of your Trail within 4 / 6 / 8, no opportunity attacks |
| Overtake | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | Dart between an enemy within 3 / 4 / 5 that is Closing In and its ally |
| Tether | Mobility | 2 | 1 | 1 / 2 / 3 | 3 | Until your next turn, follow the ally as far as it walks, up to 3 / 4 / 5, free |
| Trail Runner | Buff | 1 | 1 | 1 / 2 / 3 | 3 | Until your next turn, allies on your Trail pay for half / a quarter / none of those tiles |
| Lend an Eye | Buff | 2 | 1 | 1 / 2 / 3 | 3 | Long Eye for 1 / 2 / 3 turns: an ally's Crossbow uses the Bow's maximum-range condition |
| Drive Back | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | Shoot an enemy next to an ally: pushed 1 / 2 / 3 tiles away from it. No damage |
| Interdict Shot | Weapon strike, Instant | 2 | 2 | 0 / 1 / 2 | 3 | When an enemy ends a walk Closing In on an ally, shoot it; +0 / 1 / 2 steps |
| Disengage Volley | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | Every enemy next to an ally, each 50 / 60 / 70% of weapon dice |
| Hound | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | One die step up against an enemy that walked 3 / 2 / 1 tiles on its last turn |
| Intercept | Guard, Instant | 2 | 1 | 1 / 2 / 3 | 2 | The next ranged attack on an ally within 5 of you deals 20 / 30 / 40% less |
| Spooking Shot | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | Weapon dice -1 / 0 / +1 step. Spends every Shred: Spooked I / II / III |

### Tempest (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|

#### Tempest / Windwalker

Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/windwalker_skills.md`, "Tiered proposal". "Direction" is a second click on a tile beside the target. Ground skills channel.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Nudge | Displacement | 1 | 1 | 0 / 1 / 2, +1 on an enemy | 1 | Move a unit 1 / 2 / 3 tiles in a chosen direction |
| Slipstream | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | An ally glides up to 4 / 6 / 8 tiles in a chosen direction, over units |
| Gale Haul | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | An ally within 6 / 8 / 10 to the tile beside you |
| Gust Swap | Displacement | 2 | 1 | 1 / 2 / 3, +1 with an enemy | 2 | The unit within 4 / 5 / 6 and the next one behind it on the line trade places |
| Vortex Draw | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | Everyone within 1 / 2 / 3 of a tile pulled 1 tile toward it |
| Whirl | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | Units next to a tile step 1 / 2 / 3 places clockwise around it |
| Cinder Drive | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | A surface slides 2 / 3 / 4 tiles in a chosen direction, keeping its ticks |
| Squall | Spell, Area | 1 | 2 | 1 / 2 / 3 | 2 | 1d4 / 1d6 / 1d8 and 1 Fracture to every unit in a 3x3 |
| Sandblast | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12 magic that wears Physical Armor, not Barrier |
| Gust Front | Spell | 2 | 2 | 1 / 2 / 3 | 3 | A 5-tile wall of wind sweeps 3 / 4 / 5 Pulses, pushing everyone it passes |
| Fogbank | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel a 3-tile wall of thick smoke, 20 / 30 / 40 ticks: nothing targets through it |
| Drift Bank | Ground | 2 | 1 | 1 / 2 / 3 | 2 | Channel smoke 20 / 30 / 40 ticks; it drifts 1 tile with the wind each Pulse |
| Thermal | Ground | 1 | 1 | 1 / 2 / 3 | 2 | Channel 20 / 30 / 40 ticks: units on it count one height higher |
| Wind Wall | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel a 3-tile wall 20 / 30 / 40 ticks: enemies can't cross; ranged through it at Disadvantage |
| Counter-Gust | Guard, Instant | 1 | 1 | 1 / 2 / 3 | 2 | Cancel the next 1 / 2 / 3 enemy pushes or pulls on allies within 4 |
| Redirect | Tempo, Instant | 2 | 1 | 1 / 2 / 3 | 3 | Move an enemy charge's landing tile 2 / 3 / 4 tiles in a chosen direction |

#### Tempest / Thunderer

Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/thunderer_skills.md`, "Tiered proposal". INT, a DEX save, its own dice. Every one is lightning (and Spark): Insulated, Conductive and Charge read it.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Arc Jump | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d8, then jumps to the nearest unit within 2, 3 / 4 / 5 times, each for half. Allies count |
| Crowd Surge | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 to the target and everyone within 1; a die step per other enemy beside it, at most 2 / 3 / 4 |
| Bridge | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2d6 / 2d8 / 2d10 to the target, its nearest fellow within 4, and everyone on the line between |
| Thunder Orb | Spell, Channeled | 2 | 1 | 1 / 2 / 3 | 3 | 1d4 out to the first unit; blocks the tile before it; after 5 ticks back to you, 2d6 / 2d8 / 2d10 on the way |
| Thunderhead | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | Hangs over water 10 ticks; breaks on everyone in it, 2d6 / 2d8 / 2d10, when an enemy acts there or time runs out |
| Ground Fault | Spell | 1 | 2 | 1 / 2 / 3 | 2 | A unit in water: everyone else in that water takes 1d8 / 1d10 / 1d12 |
| Smoke Arc | Spell | 1 | 2 | 1 / 2 / 3 | 2 | Everyone in the joined smoke takes 1d6 / 1d8 / 1d10 |
| Rolling Thunder | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | Lands beside you after 3 ticks, rolls 1 tile a Pulse, 3 / 4 / 5 tiles, 1d10 to whoever is there |
| Eyewall | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 2d6 / 2d8 / 2d10 to everyone within 1 of a tile, not on it |
| Resonance | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 within 1; enemies +2 per Fracture, at most +4 / 6 / 8, none spent |
| Sheet Lightning | Spell, Area | 1 | 2 | 1 / 2 / 3 | 2 | A band 3 / 5 / 7 wide across the target: 1d4 and 1 Fracture each, allies too |
| Discharge | Spell | 2 | 2 | 1 / 2 / 3 | 3 | 1d8 / 1d10 / 1d12, a die step up per Charge (at most 3), then spent |
| Ball Lightning | Denial | 1 | 1 | 1 / 2 / 3 | 3 | An orb for 20 ticks: at each enemy's turn start, 1d4 / 1d6 / 1d8 to everyone within 1 |
| Borrowed Lightning | Buff | 1 | 1 | 1 / 2 / 3 | 3 | Arcing: an ally's next weapon strike also hits everyone else in the target's water for 50 / 75 / 100% |
| Faraday Veil | Guard | 2 | 1 | 1 / 2 / 3 | 3 | Allies within 1 / 2 / 3 of a tile are Insulated through their next turn |
| Lightning Rod | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Conductive I, II at 3+ |
| Linked Current | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Linked I, II at 3+, tied to the nearest other enemy |

### Torrent (INT)

#### Torrent / Tidecaller

Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/tidecaller_skills.md`, "Tiered proposal". Bound: only while channeling water, from a tile of it, without breaking the channel. "In your water": standing on the Tidecaller's channeled water.

| Skill | Tags | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Tide Pool | Ground | 1 | 1 | 1 / 2 / 3 | 3 | Channel water on a 2x2, 20 / 30 / 40 ticks |
| Spring | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel water on and around you, 20 / 30 / 40 ticks; it moves with you |
| Moat | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel water around a unit, its tile dry, 20 / 30 / 40 ticks |
| Water Tentacle | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | A 3-tile line from your water in a chosen direction: 1d8 / 1d10 / 1d12 |
| Grasping Tide | Displacement, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Pull an enemy within 2 / 3 / 4 of your water into it: Wet I |
| Wave Crest | Displacement, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Enemies beside your water pushed 1 / 2 / 3 tiles away |
| Whirlpool | Displacement, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Units in your water within 1 / 2 / 3 of a tile pulled toward it |
| Spout Lift | Displacement, Bound | 1 | 1 | 1 / 2 / 3 | 2 / 1 / 0 | An ally in your water to another free tile of it |
| Brine Spit | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 1 | 1d4 / 1d6 / 1d8 and 1 Fracture, within 3 of your water |
| Shell Rise | Guard, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | The next ally in your water attacked gains 1d6 / 1d8 / 1d10 Barrier first |
| Wellspout | Restore, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Allies in your water restore 1d4 / 1d6 / 1d8 Barrier |
| Hardwater | Buff, Bound | 2 | 1 | 1 / 2 / 3 | 3 | An ally in your water: its Barrier soaks physical hits, 1 / 2 / 3 turns |
| Rinse | Restore, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Wash 2 / 3 / 4 stacks off an ally in your water |
| Tidal Focus | Buff, Bound | 1 | 1 | 1 / 2 / 3 | 3 | An ally in your water: its next spell has Advantage against Wet I, 1 / 2 / 3 turns |
| Undertow Hold | Stack payoff, Bound | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10 to an enemy in your water. Spends every Fracture: Held I, II at 3+ |
| Saturate | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Wet I, for 2 turns at 3+ |
| Siphon | Restore | 2 | 1 | 1 / 2 / 3 | 3 | Your damage to Wet I enemies restores that much Barrier to your nearest ally, 1 / 2 / 3 turns |

#### Torrent / Frostbinder

Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/frostbinder_skills.md`, "Tiered proposal". Bound: only while channeling ice, from a tile of it. "Your ice": the Frostbinder's channeled ice.

| Skill | Tags | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Frost Field | Ground | 1 | 1 | 1 / 2 / 3 | 3 | Channel ice on a 2x2, 20 / 30 / 40 ticks |
| Freeze the Pool | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel: water in a 3x3 is ice, 20 / 30 / 40 ticks, then water again |
| Icicle Burst | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | From a tile of your ice: 1d8 / 1d10 / 1d12 to every unit on and beside it |
| Deep Freeze | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 3 | 2d8 / 2d10 / 2d12 to an enemy on your ice that is Wet I |
| Cold Snap | Spell, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | An enemy stepping onto your ice takes a spike, 1d6 / 1d8 / 1d10 |
| Ice Block | Denial, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 / 2 / 3 blocks on your ice: nobody walks through until the channel ends |
| Glide | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | From your ice, slide along it up to 4 / 6 / 8 tiles |
| Glaze | Spell, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Your ice spreads under an enemy within 2 / 3 / 4 of it |
| Flash Freeze | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12; a Wet I target loses Wet I for two die steps up |
| Absolute Zero | Spell, Charged | 2 | 2 | 2 / 3 / 4 | 4 | 8 ticks later: 3d10 / 3d12 / 4d12, only if the target is Wet I |
| Shatterpoint | Spell | 2 | 2 | 1 / 2 / 3 | 2 | An ice tile: 1d8 / 1d10 / 1d12 on and beside it, and it turns to water |
| Cold Read | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12, one step up on a target that didn't walk |
| Needle Volley | Spell | 1 | 2 | 1 / 2 / 3 | 2 | Three hits of 1d4 / 1d6 / 1d8, each adding 1 Fracture |
| Frostbite Mark | Spell | 2 | 1 | 1 / 2 / 3 | 2 | The next hit on the target, from anyone, is 1 / 2 / 3 die steps up |
| Freeze Solid | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Chilled I, II at 3-4, Frozen III at 5 |
| Brittle | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Brittle I, II at 3+ |
| Encase | Guard, Instant | 2 | 1 | 1 / 2 / 3 | 3 | An ally within 3 / 4 / 5 takes no damage from the next hit, and skips its turn |
| Iceshatter | Spell, Instant | 2 | 1 | 1 / 2 / 3 | 2 | When an ally hits a Wet I enemy, a shard for 1d4 / 1d6 / 1d8 |

### Cinder (INT)

#### Cinder / Firebrand

Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/firebrand_skills.md`, "Tiered proposal". Glare: its spells meet their condition against a target facing the Firebrand. Its light skips allies and Blinds an ally in it that faces the Firebrand (Disadvantage until it turns). Nobody on light is Obscured or Concealed. Ember Lash, Ivo's own, moved to the Pyromancer.

| Skill | Tags | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Halo | Ground | 1 | 1 | 1 / 2 / 3 | 3 | Channel light on and around you, 20 / 30 / 40 ticks; it moves with you |
| Lighthouse | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel a 5-tile beam, 20 / 30 / 40 ticks; it turns 90 degrees at each of your turn starts |
| Corona Lash | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | A unit within 2 of your light: 1d8 / 1d10 / 1d12 |
| Solar Flare | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | Every enemy in your light facing you: 1d8 / 1d10 / 1d12 |
| Glint | Spell, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | An enemy in your light turning to face you: 1d4 / 1d6 / 1d8 |
| Glare | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d10 / 1d12 / 2d8 to one enemy |
| Noon Beam | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 2 | A 5-tile line, 4 ticks later: 1d10 / 1d12 / 2d8, a step up on those facing you |
| Eclipse | Spell, Charged | 2 | 2 | 2 / 3 / 4 | 4 | 8 ticks later: 3d8 / 3d10 / 3d12 to every enemy within 3 facing you |
| Dazzle Turn | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | Enemies within 2 / 3 / 4 turn to face you |
| Moth to Flame | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | Pull an enemy facing you 2 / 3 / 4 tiles |
| Afterimage | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | Dart to a free tile within 2 / 3 / 4 |
| Dispel the Shadows | Spell | 1 | 1 | 1 / 2 / 3 | 2 | Clears smoke, Obscured I and Concealed in a 3x3 / 5x5 / 7x7 |
| Shaded Eyes | Buff | 1 | 1 | 1 / 2 / 3 | 2 | Allies within 2 / 3 / 4 can't be Blinded by your light |
| Radiant Ward | Guard | 2 | 1 | 1 / 2 / 3 | 2 | The next 1 / 2 / 3 melee attacks from enemies facing you have Disadvantage |
| Pincer Light | Buff | 2 | 1 | 1 / 2 / 3 | 2 | Allies' hits from behind an enemy facing you are 1 / 2 / 3 die steps up |
| Warm Glow | Restore | 1 | 1 | 1 / 2 / 3 | 2 | At your next turn start, 1 / 2 / 3 HP per enemy facing you |
| Transfix | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Transfixed I / II / III |
| Overexposure | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Washed Out I, II at 3+ |

#### Cinder / Pyromancer

Built 2026-11-12. The outline; ranks, ranges and what each tier raises are in `docs/backlog/pyromancer_skills.md`, "Tiered proposal". Bound: only while channeling fire or oil, from a tile of it. Fire damage: its skills, fire on the ground, and Burning. Cinder Dart (Sera), Ember Lash (Ivo) and Steam Burst (a hybrid) stay.

| Skill | Tags | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Wildfire | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel fire on and around a tile, 20 / 30 / 40 ticks; it spreads into oil and brambles each Pulse |
| Wall of Flame | Ground | 1 | 1 | 1 / 2 / 3 | 3 | Channel a 3-tile wall of fire, 20 / 30 / 40 ticks |
| Fuel Line | Ground | 1 | 1 | 1 / 2 / 3 | 2 | Channel oil on a 4-tile line from you, 20 / 30 / 40 ticks |
| Flare Lash | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | A unit within 2 of your fire: 1d8 / 1d10 / 1d12 |
| Flame Burst | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | A tile of your fire erupts: 1d8 / 1d10 / 1d12 on and beside it |
| Backdraft Jet | Spell, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | An enemy stepping next to your fire: 1d6 / 1d8 / 1d10 |
| Ember Step | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Move to a tile of your fire within 4 / 6 / 8 |
| Combust | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12; Burning is spent for a die step per step of it |
| Flashover | Spell | 2 | 2 | 1 / 2 / 3 | 2 | Fire within 3 flares, 1d8 / 1d10 / 1d12 to each unit on it, then goes out |
| Detonate | Spell | 2 | 2 | 1 / 2 / 3 | 2 | Oil in a 3x3 explodes, 2d6 / 2d8 / 2d10 to each unit on it |
| Cinder Rain | Spell, Charged | 1 | 2 | 1 / 2 / 3 | 2 | 5 ticks later on a 3x3: 1d4 / 1d6 / 1d8 and 1 Fracture; oil and brambles catch fire |
| Burnout | Spell | 2 | 2 | 2 / 3 / 4 | 4 | 4d8 / 4d10 / 4d12; your channel ends, no fire next turn |
| Contagion | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10; if it falls Burning before its next turn, its Burning passes on |
| Firebreak | Denial, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Enemies can't walk through your fire, 1 / 2 / 3 turns |
| Fireproof | Buff | 1 | 1 | 1 / 2 / 3 | 2 | An ally within 3 / 4 / 5 takes no fire damage through its next turn |
| Ignite | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Burning I / II / Engulfed III |
| Spreading Burn | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Spreading I, II at 3+ |
| Scorch | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Scorched I, II at 3+ |

#### Verdant / Mender

Built 2026-11-12. The outline; ranks, ranges and what each tier raises are in `docs/backlog/mender_skills.md`, "Tiered proposal". Bound: only while channeling a Grove, from a tile of it. Every heal has a cost, a delay, a condition or a limit. Wilted halves (I) or stops (II) healing. Mend and Cleanse are cut; Battle Hymn and Soft Mend (Lume) stay.

| Skill | Tags | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Grove | Ground | 1 | 1 | 1 / 2 / 3 | 3 | Channel a 2x2 Grove, 20 / 30 / 40 ticks; any unit ending its turn in it restores 1d4 HP, enemies too |
| Bloom Burst | Restore, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Every ally in your Grove restores 1d6 / 1d8 / 1d10 |
| Root Mend | Restore, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | The next ally in your Grove to drop below half HP restores 1d6 / 1d8 / 1d10 at once |
| Pollen Lift | Buff, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Allies in your Grove: their next hit is 1 / 2 / 3 die steps up |
| Triage | Restore | 1 | 2 | 1 / 2 / 3 | 2 | The ally with the lowest HP within 4 restores 2d4 / 2d6 / 2d8 |
| Mend Chain | Restore | 1 | 2 | 1 / 2 / 3 | 2 | An ally restores 1d8; it jumps 1 / 2 / 3 times to the nearest other ally within 2 for half |
| Bud | Restore, Charged | 1 | 2 | 1 / 2 / 3 | 2 | 4 ticks later, the ally on the tile restores 2d6 / 2d8 / 2d10 |
| Regrowth | Buff | 1 | 1 | 1 / 2 / 3 | 2 | Healing: 1d4 / 1d6 / 1d8 HP at the start of each of its next 2 turns |
| Graft | Restore | 1 | 1 | 1 / 2 / 3 | 2 | Move up to 6 / 8 / 10 of your own HP to an ally |
| Purge | Restore | 2 | 1 | 1 / 2 / 3 | 2 | Remove an ally's 1 / 2 / 3 highest-tier bad statuses |
| Absorb Affliction | Restore | 2 | 1 | 1 / 2 / 3 | 2 | Take an ally's 1 / 2 / 3 highest-tier bad statuses, one tier lower |
| Ward Seed | Buff | 1 | 1 | 1 / 2 / 3 | 2 | An ally can't gain a tier I bad status, 1 / 2 / 3 turns |
| Rescue Bloom | Restore | 2 | 2 | 1 / 2 / 3 | 3 | Stand a Down ally within 3 / 4 / 5 up at 25% HP |
| Last Leaf | Guard, Instant | 2 | 1 | 1 / 2 / 3 | 3 | The next ally within 3 / 4 / 5 that would go Down stays at 1 HP. Once a battle |
| Quickening | Tempo, Bound | 2 | 1 | 1 / 2 / 3 | 3 | An ally in your Grove: its next turn 5 / 7 / 10 ticks sooner |
| Empower | Buff | 2 | 1 | 1 / 2 / 3 | 3 | An ally within 3 / 4 / 5: its next tiered skill is a tier higher, at its own cost |
| Extend | Buff | 1 | 1 | 1 / 2 / 3 | 2 | An ally's good statuses last 1 / 2 / 3 more turns |
| Lifebond | Buff | 1 | 1 | 1 / 2 / 3 | 2 | An ally's hits restore 1 / 2 / 3 HP to it, through its next turn |
| Wilt | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Wilted I, II at 3+ |
| Thorn Prick | Spell | 1 | 2 | 0 / 1 / 2 | 1 | 1d4 / 1d6 / 1d8; its Base earns a pip |

#### Verdant / Thornweaver

Built 2026-11-12. The outline; ranks, ranges and what each tier raises are in `docs/backlog/thornweaver_skills.md`, "Tiered proposal". Bound: only while channeling brambles, from a tile of them. Brambles Restrain any unit in them, both sides, unless it has Briar Ward. Thorn Lash, Vine Snare and Thorn Flick are cut; Thorn Touch (Mor) stays.

| Skill | Tags | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Bramble Patch | Ground | 1 | 1 | 1 / 2 / 3 | 3 | Channel brambles on a 2x2, 20 / 30 / 40 ticks |
| Hedge Line | Ground | 2 | 1 | 1 / 2 / 3 | 3 | Channel a 4-tile line of brambles, 20 / 30 / 40 ticks; a walk into it ends there |
| Grasping Roots | Displacement, Bound | 1 | 1 | 1 / 2 / 3 | 2 | A unit within 2 / 3 / 4 of your brambles is pulled 1 tile into them |
| Thorn Burst | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | A tile of your brambles bursts: 1d8 / 1d10 / 1d12 on and beside it |
| Creeping Vines | Ground, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Your brambles grow 1 / 2 / 3 tiles toward a unit |
| Barbed Hold | Spell, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | The next enemy to step out of your brambles takes 1d4 / 1d6 / 1d8 and its move ends |
| Vine Lasso | Displacement | 1 | 2 | 1 / 2 / 3 | 2 | Pull a unit 2 / 3 / 4 tiles toward your nearest brambles |
| Pull Together | Displacement | 2 | 2 | 1 / 2 / 3 | 2 | Two enemies within 3 / 4 / 5 of each other are pulled 1 tile together |
| Grapple | Guard | 2 | 2 | 1 / 2 / 3 | 3 | Hold an enemy next to you: neither walks, it attacks only you; its hits on you 0 / 1 / 2 steps down |
| Briar Ward | Buff | 1 | 1 | 1 / 2 / 3 | 2 | An ally walks through brambles freely, 1 / 2 / 3 turns |
| Hold for the Party | Buff | 2 | 1 | 1 / 2 / 3 | 2 | Allies' hits on a Restrained enemy are 1 / 2 / 3 die steps up |
| Snag | Spell | 1 | 2 | 0 / 1 / 2 | 1 | 1d4 / 1d6 / 1d8, a step up on a Restrained target; its Base earns a pip |
| Barbs | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d4 and 1 / 2 / 3 Armor Shred, not Fracture |
| Thorn Harvest | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | Every unit in your brambles takes 1d8 / 1d10 / 1d12; those brambles are gone |
| Lash Back | Spell, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | An enemy that hits an ally next to your brambles: 1d6 / 1d8 / 1d10 |
| Strangling Growth | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | A Restrained enemy's next turn comes 5 / 7 / 10 ticks later |
| Untangle | Restore | 1 | 1 | 1 / 2 / 3 | 2 | Free an ally within 4 / 5 / 6 from Restrained, Snared and Tangled |
| Snare | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Snared I / II / III |
| Disarm | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Disarmed I, II at 3+ |
| Vine Link | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Tangled I, II at 3+ |

#### Tremor (the school, owner's rework of 2026-11-12)

Mid range, heavy cooldowns (3-4, exempt from the catalog's 2.0 average), friendly fire and tick sequences. WIS skills whose damage is physical but builds and spends Fracture, not Armor Shred. A tick-sequence hit is shown on the board and lands with no roll: step out of it. The full tables (ranks, costs, tiers) are in `docs/backlog/earthshaper_skills.md` and `docs/backlog/quakebreaker_skills.md`, "Rework"; the decisions in `docs/decisions/combat/2026-11-12-tremor-rework.md`.

#### Tremor / Earthshaper

Small areas and the first enemy hit; it builds stone and rubble and moves them. Bound: from its Stone Wall or Raise Ground. Garth's own skill is Pebble Toss.

| Skill | Tags | Cooldown | Effect |
|---|---|---|---|
| Pebble Shot | Spell | 2 | 1d4 / 1d6 / 1d8; its Base earns a pip |
| Rock Fall | Tick | 3 | +5 ticks: 2d6 / 2d8 / 2d10 within 1 of a tile, allies too |
| Stone Stomp | Spell | 3 | 1d8 / 1d10 / 1d12 on a 1x3 line, straight or diagonal; leaves rubble |
| Fault Spike | Spell | 3 | 1d10 / 1d12 / 2d8 to a unit on rubble |
| Crag Toss | Spell | 3 | 1d8 within 1 of a tile; +1d4 / 1d6 / 1d8 if it hits only one |
| Boulder | Tick | 4 | Rolls 3 tiles a Pulse up to 9; explodes on contact or when used again: dice + tiles rolled, wider the further |
| Rock Barrage | Tick | 4 | 4 rocks 2 ticks apart, 1d6 / 1d8 / 1d10 each; Worked Ground under you for good |
| Countdown Cairns | Tick | 4 | 3 cairns fire in order at +3 / +6 / +9: 1d8 / 1d10 / 1d12 within 1 of each |
| Millrace | Tick | 4 | A disc rolls round a tile, 2 out, for 12 ticks; the centre is safe |
| Rolling Slab | Tick | 3 | A slab rolls 5 tiles, 1 every 3 ticks, hitting each unit in its way |
| Ripple Spike | Tick | 3 | +3 the tile, +6 the ring around it |
| Raise Ground | Ground | 3 | Channel a 2x2 one level higher, 20 / 30 / 40 ticks |
| Stone Wall | Ground | 3 | Channel a 2-tile stone wall, 20 / 30 / 40 ticks |
| Shove | Ground | 3 | Channel a 1x2 that shoves units on it 2 tiles, 20 / 30 / 40 ticks |
| Rockslide | Bound | 3 | A stone moves 1 / 2 / 3 tiles toward the aim, pushing a unit |
| Earthen Wall | Bound, Tick | 3 | Your stone moves 1 tile every 3 ticks, 3 times, pushing units |
| Shrapnel | Bound | 3 | Break a stone: 1d8 / 1d10 / 1d12 next to it, allies too |
| Pull Wall | Bound | 3 | Stone 4-6 away flies back at the first enemy: 1d10 / 1d12 / 2d8 |
| Push Wall | Bound | 3 | Stone 1-3 away flies on at the first enemy: 1d10 / 1d12 / 2d8 |
| Seesaw | Bound, Tick | 4 | A second stone; the two close in 1 tile every 3 ticks |
| Granite Guard | Restore | 3 | An ally restores 1d6 / 1d8 / 1d10 Physical Armor |
| Earth Mantle | Buff | 3 | Armor can go 50% over max; restores 1d4 / 1d6 / 1d8 |
| Stoneform | Guard | 4 | Half damage, no walking, through its next turn |
| Ironhide | Buff | 3 | +2 AC, 1 / 2 / 3 turns |
| Petrify | Stack payoff | 3 | Spends Fracture: Petrified I / II / III |
| Sink | Stack payoff | 3 | Spends Fracture: Sunk I, II at 3+ |

#### Tremor / Quakebreaker

Big areas that hit every unit on their tiles; waves and Instants that fire off them. Bound: from its tremor (Tremor Pulse's channel, within 2 of it, moving with it).

| Skill | Tags | Cooldown | Effect |
|---|---|---|---|
| Rattle | Spell | 3 | 1d4 / 1d6 / 1d8 and 1 Fracture in a 3x3, allies too |
| Dive | Mobility, Tick | 3 | Underground 6 ticks, untargetable; burst out and hit those next to you |
| Heavy Tread | Mobility | 3 | Dash 3 in a line, leaving rubble; hit the tile ahead and its sides each step |
| Slide | Displacement, Tick | 3 | A unit slides 2 / 3 / 4 tiles away, a tile a tick |
| Bedrock Knock | Tick | 3 | A ring 3 from you for 6 ticks; the centre is safe |
| Counter-Tide | Wave | 3 | A wave runs 6 tiles; off a wall or stone it runs back for half |
| Funnel Wave | Wave | 4 | A 3-wide wave; behind a wall is hit 2 ticks later, not safe |
| Fan Quake | Wave | 4 | A cone grows 1 / 2 / 3 out at +2 / +4 / +6 |
| Wavefront | Wave | 3 | A ring spreads 1 / 2 / 3 out at +2 / +4 / +6 |
| Closing Fault | Wave | 4 | A ring 4 out closes in; the centre is hit hardest at +6 |
| Resonance Trap | Wave | 3 | Three 1x3 columns at +3 / +6 / +9 |
| Creeping Fault | Wave | 3 | A crack grows 3 / 4 / 5 tiles, bending toward the nearest unit |
| Collision Waves | Wave | 4 | +2 ticks: 3d8 / 3d10 / 3d12 within 1 of a tile |
| Tremor Pulse | Ground | 3 | Channel your tremor; each Pulse 1d4 and 1 Fracture to enemies on it |
| Excavation | Utility | 4 | A tunnel to a tile within 6 / 8 / 10, past walls; your side goes through |
| Shaft | Utility | 3 | A short tunnel to a tile of another height within 2 |
| Skew | Bound | 3 | Charges and waves landing on your tremor shift 1 / 2 / 3 tiles |
| Cut Short | Bound | 4 | Charges and waves landing on your tremor land now, at half / 60% / 75% |
| Late Bell | Bound | 3 | Charges and waves in a 3x3 of your tremor land 3 / 4 / 5 ticks later |
| Echo Quake | Tick | 4 | Your last sequence's tiles again at +6, at half / 75% / full |
| Grab | Instant, Wave | 3 | Your wave hits an enemy: pull it 1 / 2 / 3 toward you |
| Pillar | Instant, Wave | 3 | Your wave hits an enemy: a stone behind it |
| Calcify | Instant, Wave | 3 | Your wave hits an enemy with Fracture: spend 1, Rooted |
| Settle Down | Restore | 3 | An ally loses 2 / 3 / all Fracture |
| Hourglass Armor | Guard | 4 | An ally's next big physical hit lands over 6 ticks |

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
| Pebble Toss | 1 Tremor, Garth only | 2 | 0 | 2 | 1 | 4 | 0 | now | Sure hit | 1d6 phys | Garth tosses rubble for damage, leaving rubble. |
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

The Sentinel's Instants (Reprisal, Counter Cut, Brace) are in its own table above. Reprisal and Counter Cut answer hits, not stack windows.

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Spark | 1 Tempest | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Instant. A snap of lightning up to 4 tiles for damage. |
| Flash | 1 Cinder | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Instant. A burst of flame up to 4 tiles for damage. Spends Fracture on a status: consume. |
| Water Ward | 1 Torrent | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles restores 6 Barrier, up to its max. |
| Battle Hymn | 1 Verdant | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles has +2 STR, DEX and INT mods through its next turn. |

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
