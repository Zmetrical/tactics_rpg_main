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
| Ranger / Deadeye | Returning Bolt, Barrage Stance, Slow Draw, Unbroken Aim, Double Nock, Sunder Bolt, Snap Interrupt, Sidestep, Plant Your Feet, Spotter's Call, Sighted Shot, Suppressing Fire, Foul the Reflex |
| Ranger / Pathfinder | Boomerang Shot, Prey Circuit, Barbed Tether, Running Fire, Momentum, Escape Route, Overtake, Tether, Trail Runner, Lend an Eye, Drive Back, Interdict Shot, Disengage Volley, Hound, Intercept, Spooking Shot |
| Tempest / Thunderer | Far Bolt, Storm Cell, Carom, Trident, Winding Bolt, Forked Lightning, Eyewall, Arc Jump, Bridge, Crescendo, Live Wire, Rebound, Thunder Orb, Thunderclap, Rolling Thunder, Picket Line, Faraday Veil, Lightning Rod, Linked Current, Tuning Fork |
| Tempest / Windwalker | Nudge, Gale Haul, Whirl, Hurricane, Tornado, Convergence, Rolling Gust, Fan Gale, Orbit Guard, Gust Front, Return Gust, Wind Wall, Drift Bank, Clear the Air, Cage, Counterspin, Anchor, Surf, Orbit, Hold, Veer, Tailwind, Headwind, Glide |
| Torrent / Tidecaller | Tide Pool, Spring, Moat, Water Tentacle, Grasping Tide, Wave Crest, Stream Beam, Splash, Whirlpool, Waterspout, Tsunami, Wave Collision, Brine Spit, Shell Rise, Wellspout, Hardwater, Rinse, Tidal Focus, Undertow Hold, Saturate, Siphon, Frost Dart |
| Torrent / Frostbinder | Ice Shard, Cross Shatter, Saltire Shatter, Shard Burst, Hanging Spear, Hanging Hail, Sleeper Shard, Winter Heart, Ice Stream, Long Icicle, Splitting Shard, Pendulum Shard, Numbing Tether, Spread the Frost, Frost Shell, Flash Freeze, Freeze Solid, Brittle, Encase, Iceshatter |
| Cinder / Firebrand | Conjure Aura Orb, Conjure Nova Orb, Orb Throw, Recall, Twin Orbs, Light Step, Pincer Spray, Flame Sweep, Corner Flare, Hollow Ring, Crescent, Catherine Wheel, Boomerang Arc, Spiral Lick, Slow Roast, Fanning Flames, Crossfire, Closing Nova, Flicker Lines, Wheel Nova, Pyre Rush, Flare Hop, Flame Veil, Decoy Orb, Cauterize, Kindle, Flash |
| Cinder / Pyromancer | Wall of Flame, Gauntlet, Slag Line, Brimstone Arc, Flame Burst, Ember Pursuit, Pyre Lance, Fireball, Pillar Strike, Scorching Rays, Hellring, Dragon's Breath, Cook Off, Necrofire, Fire Slide, Ember Shield, Smoulder Escape, Ignite, Spreading Burn, Scorch, Kindling Dart, Cinder Snap |
| Verdant / Mender | Cocoon, Kindred Link, Moonglow, Leaf Leap, Grove, Bloom Burst, Pollen Lift, Grove Drift, Graft, Ward Seed, Wilt, Thorn Prick, Extend, Swift Bloom, Dewdrop |
| Verdant / Thornweaver | Pitcher Bloom, Leash, Mirror Thorn, Sow Seed, Sprout, Mass Sprout, Taproot, Sap Blob, Reaching Vine, Spore Burst, Rescue Vine, Hedge Line, Bramble Patch, Grasping Roots, Creeping Vines, Vine Lasso, Thorn Burst, Bramble Bloom, Lash Back, Overgrowth, Parasite Seed, Burrow Step, Harvest, Snare, Disarm, Vine Link, Seed Spit |
| Tremor / Earthshaper | Pebble Shot, Rock Fall, Stone Stomp, Fault Spike, Crag Toss, Boulder, Rock Barrage, Countdown Cairns, Millrace, Rolling Slab, Ripple Spike, Stone Storm, Slab Ride, Upthrust, Raise Ground, Stone Wall, Shove, Rockslide, Earthen Wall, Shrapnel, Push-Pull Wall, Seesaw, Granite Guard, Earth Mantle, Stoneform, Ironhide, Petrify, Sink, Pebble Toss |
| Tremor / Quakebreaker | Rattle, Dive, Heavy Tread, Slide, Bedrock Knock, Counter-Tide, Fan Quake, Wavefront, Closing Fault, Resonance Trap, Creeping Fault, Collision Waves, Tremor Pulse, Excavation, Shaft, Skew, Cut Short, Late Bell, Echo Quake, Grab, Pillar, Calcify, Settle Down, Hourglass Armor, Fault Field, Thump, Drag Fault |

## Where the catalog falls short today

Read against `docs/combat/skill_design.md` on 2026-11-07, to fix when skills are next tuned:
- **Only damage, with no question:** Skirmish Cut, Sidearm Shot, Headshot, Quick Shot, Low Stab, Snap Shot, Kindling Dart, and the damage instants (Pin Shot, Counter Cut, Ice Shard, Thorn Flick, Ground Snap). Haymaker is a plain big hit on purpose: its question is "do I have Advantage?" They read the weapon's condition, but nothing else asks a question.
- **Traps (owner, 2026-11-08: no traps as a mechanic):** Briar Trap was cut with the Pathfinder's old set on 2026-11-11.
- **Put a status on without being a stack payoff (rule 7, 2026-11-08):** Hamstring, Shockwave Slam, Pin Down, Shield Bash (Restrained or Exposed); Death Mark (Exposed); Snare Shot, Briar Trap, Thorn Volley (Restrained); Drench, Frost Dart (Wet); Thorn Lash, Mudslide (Restrained). Each becomes a stack payoff, lays ground that gives the status (Drench making water, as the ground already makes Wet), or loses the status. Anchor Smash and Vine Snare already spend stacks.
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
| Hold Fast | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | Self | 1 | now | Sure hit | None | You and each ally next to you gain +4 / +5 / +6 Armor for 2 turns. You can't walk this turn. |
| Shore Up | 2 Warrior, MELEE | 1 | 1 / 2 / 3 | 3 | 2 | 4 | 0 | now | Sure hit | None | An ally gains +5 Armor for 3 turns; tiers add the 1 / 2 allies in range with the least Armor. You can't walk this turn. |
| Watchful Guard | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | Self | 0 | now | Sure hit | None | Until your next turn, your first 1 / 2 / 3 opportunity attacks cost nothing and trigger up to 2 tiles away. |
| Reprisal | 2 Warrior, MELEE | 2 | 0 / 1 / 2 | 3 | 2 | Weapon | 0 | now | Attack (STR) | Weapon, +0 / 1 / 2 steps | Instant. When an enemy hits an ally within your reach, strike it. |
| Counter Cut | 1 Warrior, MELEE | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | 0 | now | Attack (STR) | Weapon | Instant. Hit an enemy that just hit you in melee; +25 / 35 / 50% if you haven't moved. |
| Bastion Blow | 2 Warrior, MELEE | 2 | 0 / 1 / 2 | 2 | 2 | Weapon | 0 | now | Attack (STR) | Weapon | You gain Armor Up equal to half the damage dealt, at most +3 / +4 / +5, for 2 turns. |
| Hamstring | 1 Warrior, MELEE | 1 | 1 / 2 / 3 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d4 / 1d6 / 1d8 phys | Spends every Armor Shred: 1-2 for Slow I, 3-4 for Slow II, 5 for Slow III. |
| Pin Down | 2 Warrior, MELEE | 2 | 1 / 2 / 3 | 2 | 2 | 1 | 0 | now | Attack (CON) | Weapon, -1 / 0 / +1 step | Spends every Armor Shred: Restrained I, for 2 turns at 3-4, Stunned III at 5. |
| Taunting Blow | 2 Warrior, MELEE | 2 | 1 / 2 / 3 | 2 | 2 | Weapon | 0 | now | Attack (STR) | Weapon, -1 / 0 / +1 step | Spends every Armor Shred: Challenged I at 1-2, II at 3-4, III at 5. |
| Brace | 1 Warrior, MELEE | 2 | 1 | 3 | 1 | 2 | 0 | now | Sure hit | None | Instant. An ally within 2 tiles gains +6 Armor for 2 turns. |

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
| Seam Strike | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | Weapon dice, +5% for each Armor point the target is below its own, up to +30 / 40 / 50% |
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
Built 2026-11-11. The outline; ranks, ranges and what each tier raises are in `docs/backlog/deadeye_skills.md`, "Tiered proposal". Bow or Crossbow. Settled: hasn't walked this turn. Quarry: the enemy it damaged last.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Returning Bolt | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | Down a line to your maximum range: the first unit weapon dice; back along it, every unit, the first too, 50 / 60 / 70%. Allies too. Replaced Bullseye Line, 2026-11-15 |
| Barrage Stance | Buff | 2 | 1 | 1 / 2 / 3 | 3 | Until you walk, your shots hit up to 4 / 5 / 6 enemies in the 3-wide lane in front of you, nearest first, each for 50% (added 2026-11-15) |
| Slow Draw | Weapon strike, Charged | 1 | 2 | 0 / 1 / 2 | 2 | Draws 3 / 6 / 9 ticks, then weapon dice 1 / 2 / 3 steps up at the tile |
| Unbroken Aim | Weapon strike | 1 | 2 | 0 / 1 / 2 | 1 | +2 per shot in a row at the Quarry while Settled, at most +4 / 6 / 8 |
| Double Nock | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | Two shots, each 50 / 60 / 70% of weapon dice |
| Sunder Bolt | Weapon strike | 2 | 2 | 0 / 1 / 2 | 3 | Weapon dice 1 / 2 / 3 steps up; a hit leaves it Dented I (-4 Armor) for 2 turns |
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
| Boomerang Shot | Weapon strike, Ricochet | 2 | 2 | 0 / 1 / 2 | 2 | Bow. Weapon dice -1 / 0 / +1 step; it rebounds to a tile between you: walk onto it this turn to Catch it, AP and Energy back, cooldown reset (added 2026-11-15) |
| Prey Circuit | Weapon strike, Channel, Tick | 2 | 2 | 2 / 3 / 4 | 4 | Mark an enemy in range, channel 9 ticks in range of it: every 3 ticks 1d4 / 1d6 / 1d8 to the nearest other enemy within 3 of it. Use again to pick a dash tile within 5 in a line. At the end, dash, pushing enemies passed 1 aside, and shoot the Prey for weapon dice +2 steps (added 2026-11-15) |
| Barbed Tether | Hybrid (Weapon strike, Mobility) | 2 | 2 | 1 / 2 / 3 | 2 | Weapon dice -1 step to the first enemy in a line, dart 2 from it, no opportunity attacks; Barbed 12 ticks: your hits on it build 1 more Shred, up to 3 / 4 / 5 (added 2026-11-15) |
| Running Fire | Hybrid (Weapon strike, Mobility) | 1 | 2 | 1 / 2 / 3 | 2 | Bow. Run 2 / 3 / 4 tiles in a line, no AP, no opportunity attacks; after each a shot down the line you picked, 50% weapon dice, at the first enemy (added 2026-11-15) |
| Momentum | Buff | 1 | 1 | 1 / 2 / 3 | 3 | Until your turn ends, each skill that hits an enemy gives +1 Move next turn, up to 2 / 3 / 4 (added 2026-11-15) |

### Tempest (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|

#### Tempest / Windwalker

Reworked 2026-11-14 (`docs/decisions/combat/2026-11-14-windwalker-rework.md`). The outline; ranks, ranges and what each tier raises are in `docs/backlog/windwalker_skills.md`, "Rework". "Direction" is a second click on a tile beside the target. Storms move on their own on the tick timeline; Bound skills aim at a storm of your side (any Windwalker's).

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Nudge | Displacement | 1 | 1 | 0 / 1 / 2, +1 on an enemy | 1 | Move a unit 1 / 2 / 3 tiles in a chosen direction |
| Gale Haul | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | An ally within 6 / 8 / 10 to the tile beside you |
| Whirl | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | Units next to a tile step 1 / 2 / 3 places clockwise around it |
| Hurricane | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | A storm grows a ring every 4 ticks for 12 (up to radius 2), 1d4 / 1d6 / 1d8 to all inside |
| Tornado | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | A 5-tile tornado steps every 4 ticks, 4 times, a chosen direction, 1d6 / 1d8 / 1d10 to all it moves over |
| Convergence | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | Two lines meet on a tile after 3 ticks: units within 1 pushed 3 / 4 / 5 tiles away |
| Rolling Gust | Spell, Storm | 1 | 2 | 1 / 2 / 3 | 2 | A gust 1 tile a Pulse for 6 tiles: 1d6 / 1d8 / 1d10 once to each, nudged on |
| Fan Gale | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 2 | Three gusts at -45°, 0°, +45°, 4 tiles: 1d4 / 1d6 / 1d8 once to each |
| Orbit Guard | Spell, Storm | 1 | 1 | 1 / 2 / 3 | 2 | A gust circles you, a step a Pulse for 3 Pulses: 1d6 / 1d8 / 1d10 to each it steps onto |
| Gust Front | Spell, Storm | 2 | 2 | 1 / 2 / 3 | 3 | A 5-tile line sweeps 3 / 4 / 5 Pulses, pushing everyone it passes |
| Return Gust | Guard, Reaction | 2 | 1 (2 as a reaction) | 1 / 2 / 3 | 3 | An enemy ranged attack on you misses you; the attacker takes half / three quarters / all of it |
| Wind Wall | Bound | 1 | 1 | 1 / 2 / 3 | 2 | Ranged attacks through a storm's tiles (and 0 / 1 / 2 round them) have Disadvantage |
| Drift Bank | Bound | 1 | 1 | 1 / 2 / 3 | 2 | Each step, a storm leaves smoke on its tile and the 4 around, 20 / 30 / 40 ticks |
| Clear the Air | Bound | 1 | 1 | 1 / 2 / 3 | 2 | A storm strips smoke, Concealed, Lurking, Rubble and Worked Ground from its tiles (and 0 / 1 / 2 round them) |
| Cage | Bound | 2 | 1 | 1 / 2 / 3 | 2 | A storm stops on the next unit it hits for 2 / 3 / 4 Pulses, pulling units within 2 toward it |
| Counterspin | Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | A storm's pulls push and pushes pull, +0 / 1 / 2 tiles; its circles turn the other way |
| Anchor | Bound | 2 | 1 | 1 / 2 / 3 | 2 | A storm deals no damage; units it hits are Rooted through their next 1 / 2 / 3 turns |
| Surf | Bound | 2 | 1 | 1 / 2 / 3 | 2 | An ally rides a storm to its end, then makes a free attack, +1 / 2 / 3 a tile ridden |
| Orbit | Bound | 2 | 1 | 1 / 2 / 3 | 3 | A Tornado circles the nearest Hurricane within 3 / 4 / 5 |
| Hold | Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | A storm stays in place 1 / 2 / 3 Pulses |
| Veer | Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | Turn a storm within 4 / 6 / 8 to a chosen direction |
| Tailwind | Buff | 1 | 1 | 1 / 2 / 3 | 2 | An ally gets +2 / 3 / 4 Move on its next turn |
| Headwind | Spell, Area | 2 | 1 | 1 / 2 / 3 | 2 | Enemies within 1 / 2 / 3 of a tile: -2 range on ranged attacks through their next turn |
| Glide | Mobility, Buff | 2 | 1 | 1 / 2 / 3 | 3 | An ally is Airborne through its next turn: walks 4 / 5 / 6 over units and ground, melee can't hit it |

#### Tempest / Thunderer

Reworked 2026-11-15 (`docs/decisions/combat/2026-11-15-thunderer-rework.md`). The outline; ranks, ranges and what each tier raises are in `docs/backlog/thunderer_skills.md`, "Rework". INT, a DEX save, its own dice. Every one is lightning: Insulated, Conductive and Reverb read it. "Path aim" is 3 clicks, one at the end of each straight leg.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Far Bolt | Spell | 1 | 2 | 1 / 2 / 3 | 2 | Range 8: 1d8, +1 a tile past 2, at most +3 / 4 / 6 |
| Storm Cell | Spell, Channeled | 2 | 2 | 1 / 2 / 3 | 3 | Mark a unit's tile, channel 30 / 40 / 50 ticks: each Pulse 1d6 to the unit nearest the mark within 2, allies too |
| Carom | Spell, Line | 2 | 2 | 1 / 2 / 3 | 2 | A line in 8 directions, bouncing off walls and the edge twice, 8 / 10 / 12 tiles: 1d6 once to everyone on it |
| Trident | Spell | 1 | 2 | 1 / 2 / 3 | 2 | Path aim, legs of 3: 2d6 / 2d8 / 2d10 to the first unit on the path |
| Winding Bolt | Spell | 2 | 2 | 1 / 2 / 3 | 2 | Path aim, legs of 3 / 4 / 5: 1d6 once to everyone on the path, allies too |
| Forked Lightning | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 to the target and a fan behind it, 2 / 3 / 4 rows deep, at most 5 wide, allies too |
| Eyewall | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 2d6 / 2d8 / 2d10 to everyone within 1 of a tile, not on it |
| Arc Jump | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d8, then jumps to the nearest unit within 2, 3 / 4 / 5 times, each for half. Allies count |
| Bridge | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2d6 / 2d8 / 2d10 to the target, its nearest fellow within 4, and everyone on the line between |
| Crescendo | Spell | 2 | 2 | 1 / 2 / 3 | 3 | 1d4, then jumps to the nearest unit within 2, 3 / 4 / 5 times, each one die step up. Allies count |
| Live Wire | Spell, Channeled | 2 | 2 | 1 / 2 / 3 | 3 | Wire an enemy, channel 30 / 40 / 50 ticks: a link a Pulse, 1d4 to every link; snaps past 6 from you; the last link takes 2d6 at the end, and a landed end cuts the cooldown by 1 |
| Rebound | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12 to any unit; a second click picks the exit (left, right, on): the first unit within 3 past it takes 150% |
| Thunder Orb | Spell, Channeled | 2 | 1 | 1 / 2 / 3 | 3 | 1d4 out to the first unit; blocks the tile before it; after 5 ticks back to you, 2d6 / 2d8 / 2d10 on the way |
| Thunderclap | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | Locks on a unit: 5 ticks later 2d8 / 2d10 / 2d12, half to everyone else within 2; a Conductive enemy struck bursts 5 ticks later, 1d6 within 1 |
| Rolling Thunder | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | Lands beside you after 3 ticks, rolls 1 tile a Pulse, 3 / 4 / 5 tiles, 1d10 to whoever is there |
| Picket Line | Spell | 2 | 1 | 1 / 2 / 3 | 3 | Two allies within 5 of each other, 20 / 30 / 40 ticks: at each enemy's turn start, 1d6 to everyone on the line between them; snaps past 6 apart |
| Faraday Veil | Guard | 2 | 1 | 1 / 2 / 3 | 3 | Allies within 1 / 2 / 3 of a tile are Insulated through their next turn |
| Lightning Rod | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Conductive I, II at 3+ |
| Linked Current | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Linked I, II at 3+, tied to the nearest other enemy |
| Tuning Fork | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Reverb I, II at 3+ |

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
| Stream Beam | Light, Spell | 1 | 1 / 2 / 3 | 2 | A line of 5 pierces: 1d8 / 1d10 / 1d12 to the first enemy, a quarter less to each one behind; leaves water |
| Splash | Light, Spell | 1 | 1 / 2 / 3 | 2 | A cup round a tile, open toward you: 1d6 / 1d8 / 1d10; the tile in front is safe; leaves water |
| Whirlpool | Light, Spell, Tick | 2 | 1 / 2 / 3 | 2 | Water twirls round a tile, a tile a tick for 8 ticks: 1d6 / 1d8 / 1d10; the centre is safe; leaves water |
| Waterspout | Heavy, Spell, Tick, Bound | 2 | 2 / 3 / 4 | 4 | 4 random tiles of a 4x4 struck at +2 / +4 / +6 / +8: 1d8 / 1d10 / 1d12; leaves water |
| Tsunami | Heavy, Spell, Tick, Bound | 2 | 2 / 3 / 4 | 4 | A wave 6 wide, 3 deep rolls away from you, scooping enemies along: 1d8 / 1d10 / 1d12 once; leaves water |
| Wave Collision | Heavy, Spell, Tick, Bound | 2 | 2 / 3 / 4 | 4 | Two waves 7 long, 3 deep close from both sides, scooping enemies to the middle, which is hit half again: 1d8 / 1d10 / 1d12; leaves water |
| Brine Spit | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 1 | 1d4 / 1d6 / 1d8 and 1 Fracture, within 3 of your water |
| Shell Rise | Guard, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | The next ally in your water attacked gains +4 / +5 / +6 Barrier for 2 turns first |
| Wellspout | Restore, Bound | 2 | 1 | 1 / 2 / 3 | 2 | Allies in your water gain +3 / +4 / +5 Barrier for 2 turns |
| Hardwater | Buff, Bound | 2 | 1 | 1 / 2 / 3 | 3 | An ally in your water: its Barrier cuts physical hits when higher than its Armor, 1 / 2 / 3 turns |
| Rinse | Restore, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Wash 2 / 3 / 4 stacks off an ally in your water |
| Tidal Focus | Buff, Bound | 1 | 1 | 1 / 2 / 3 | 3 | An ally in your water: its next spell has Advantage against Wet I, 1 / 2 / 3 turns |
| Undertow Hold | Stack payoff, Bound | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10 to an enemy in your water. Spends every Fracture: Held I, II at 3+ |
| Saturate | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Wet I, for 2 turns at 3+ |
| Siphon | Restore | 2 | 1 | 1 / 2 / 3 | 3 | Your damage to Wet I enemies gives your nearest ally that much Barrier Up (at most +6), 1 / 2 / 3 turns |

#### Torrent / Frostbinder

Reworked 2026-11-12 (`docs/backlog/frostbinder_skills.md`, "Rework"; `docs/decisions/combat/2026-11-12-frostbinder-rework.md`). No ice tiles and no Bound skills. **Chilled** goes only on a Wet I enemy, and takes its Wet I away. **Shard attacks** hit one enemy, then shatter: the shatter chills the Wet I enemies it hits (never the main target), and a main hit on a Chilled enemy spends the Chilled and resets the skill's cooldown. Shards that hit an enemy stick in it, up to 5. **Held** skills hang on the board, grow, and are released as a reaction (1 AP) when a hit brings an enemy to 3 Fracture; unreleased, they fall on their own.

| Skill | Tags | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Ice Shard | Spell, Shard | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12 to an enemy; shatters 8 ways, 3 tiles, 1d4 to the first enemy each way |
| Cross Shatter | Spell, Shard | 2 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12, range 8; shards up, down, left, right to a wall or enemy, 1d6 / 1d8 / 1d10 |
| Saltire Shatter | Spell, Shard | 2 | 2 | 1 / 2 / 3 | 2 | As Cross Shatter, on the diagonals |
| Shard Burst | Spell, Shard | 1 | 2 | 1 / 2 / 3 | 2 | Every shard in an enemy goes off: 1d4 / 1d6 / 1d8 each, to it and the enemies next to it |
| Hanging Spear | Spell, Held | 2 | 2, release 1 | 2 / 3 / 4 | 3 | A line from you, 3 tiles, +1 every 2 ticks (up to 8): 1d10 / 1d12 / 2d8 to each enemy on it |
| Hanging Hail | Spell, Held | 1 | 2, release 1 | 1 / 2 / 3 | 3 | Over an enemy: 1d6 / 1d8 / 1d10, +1d4 every 2 ticks (up to +4d4) |
| Sleeper Shard | Spell, Shard, Held | 2 | 2, release 1 | 1 / 2 / 3 | 3 | In an enemy, bursts at its turn: 1d6 / 1d8 / 1d10, +1d4 every 2 ticks (up to +3d4), shattering next to it |
| Winter Heart | Spell, Channel | 2 | 2 | 2 / 3 / 4 | 3 | A tile, 1x1 then 2x2 then 3x3, 9 ticks: 1d6 / 1d8 / 1d10 every 3 ticks, chills Wet I |
| Ice Stream | Spell, Channel | 2 | 2 | 2 / 3 / 4 | 3 | A line of 8 from you, 12 ticks: 1d6 / 1d8 / 1d10 every 4 ticks to every enemy on it, chills Wet I |
| Long Icicle | Spell, Shard | 1 | 2 | 1 / 2 / 3 | 2 | Range 10: 1d8 / 1d10 / 1d12, one die step up from 6 tiles; shatters next to it |
| Splitting Shard | Spell, Shard | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12; splits onto the 4 diagonal tiles, 1d6 / 1d8 / 1d10 to each enemy there |
| Pendulum Shard | Spell, Held | 2 | 2, release 1 | 1 / 2 / 3 | 3 | A row 2 tiles from you, 3 wide, +2 every 4 ticks (up to 7): 1d10 / 1d12 / 2d8 to each enemy in it |
| Numbing Tether | Spell, Channel | 1 | 2 | 1 / 2 / 3 | 3 | An enemy within 6, 12 ticks: 1d4 / 1d6 / 1d8 every 3 ticks, chills Wet I; breaks past 6 tiles; a hit to 3 Fracture releases your held skill |
| Spread the Frost | Spell | 1 | 1 | 1 / 2 / 3 | 2 | Spends a Chilled enemy's Chilled: Wet I enemies within 1 / 2 / 3 of it are Chilled I |
| Frost Shell | Guard | 2 | 1 | 1 / 2 / 3 | 3 | An ally in a 8 / 12 / 16 HP shell: not targetable from range, heals 1d4 every unit turn, skips its turn |
| Flash Freeze | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12; a Wet I target loses Wet I for two die steps up |
| Freeze Solid | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Chilled I, II at 3-4, Frozen III at 5 |
| Brittle | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Brittle I, II at 3+ |
| Encase | Guard, Instant | 2 | 1 | 1 / 2 / 3 | 3 | An ally within 3 / 4 / 5 takes no damage from the next hit, and skips its turn |
| Iceshatter | Spell, Shard, Instant | 2 | 1 | 1 / 2 / 3 | 2 | When an ally hits a Wet I enemy, a shard for 1d4 / 1d6 / 1d8; shatters next to it |

### Cinder (INT)

#### Cinder / Firebrand

Reworked 2026-11-15, the duelist mage (`docs/decisions/combat/2026-11-15-firebrand-rework.md`). Ranks, ranges and tiers are in `docs/backlog/firebrand_skills.md`, "Rework". INT, a DEX save, its own dice. Its spells skip allies and have Advantage on a target standing on fire (not oil) or Kindled. A unit on a Sweet Spot takes the hit two die steps up. Strikes and sprays land on the tick timeline and leave nothing behind.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Conjure Aura Orb | Conjure | 1 | 1 | 1 / 2 / 3 | 3 | An orb within 3: 3 HP, -1 every 10 ticks, blocks its tile. Each Pulse 1d4 / 1d6 / 1d8 to enemies beside it. A Firebrand spell through it detonates it: 1d8 to enemies within 1 |
| Conjure Nova Orb | Conjure | 1 | 1 | 1 / 2 / 3 | 2 | An orb within 3, 3 / 4 / 5 HP. Sweet Spot spells aimed nearer it start from it. A spell through it costs it 1 HP |
| Orb Throw | Spell | 1 | 2 | 1 / 2 / 3 | 2 | Your orb flies to a free tile within 4 of it: 1d6 / 1d8 / 1d10 to enemies within 1 of it |
| Recall | Spell, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Your orb flies back to you: 1d6 / 1d8 / 1d10 to enemies on the line |
| Twin Orbs | Buff, Bound | 2 | 1 | 1 / 2 / 3 | 2 | A second Nova Orb within 2 / 3 / 4 of yours until your turn ends |
| Light Step | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | You and your orb within 4 / 5 / 6 trade places |
| Pincer Spray | Spell, Sweet Spot | 2 | 2 | 1 / 2 / 3 | 2 | A V of two 3-tile arms; the tips are Sweet Spots: 1d6 / 1d8 / 1d10 |
| Flame Sweep | Spell, Sweet Spot | 1 | 2 | 1 / 2 / 3 | 2 | A fan, 3 then 5 wide; row 2 the Sweet Spot: 1d6 / 1d8 / 1d10 |
| Corner Flare | Spell, Sweet Spot | 1 | 2 | 1 / 2 / 3 | 2 | An L of 4; the corner the Sweet Spot: 1d6 / 1d8 / 1d10 |
| Hollow Ring | Spell, Sweet Spot | 2 | 2 | 1 / 2 / 3 | 2 | A square ring 2 out, corners and all, every tile a Sweet Spot: 1d4 / 1d6 / 1d8 |
| Crescent | Spell, Sweet Spot | 2 | 2 | 1 / 2 / 3 | 2 | A 5-tile arc 2 away; the middle 3 Sweet Spots: 1d6 / 1d8 / 1d10 |
| Catherine Wheel | Spell, Sweet Spot | 2 | 2 | 1 / 2 / 3 | 3 | A 3-tile spoke turning 45 degrees over 4 Strikes; its tip the Sweet Spot: 1d4 / 1d6 / 1d8 a Strike |
| Boomerang Arc | Spell, Sweet Spot | 2 | 2 | 1 / 2 / 3 | 3 | A hairpin: Strike 1 out 3 tiles, Strike 2 back beside it; each far end a Sweet Spot: 1d6 / 1d8 / 1d10 |
| Spiral Lick | Spell, Sweet Spot | 2 | 2 | 1 / 2 / 3 | 2 | A spiral of 4 Strikes; the last the Sweet Spot: 1d6 / 1d8 / 1d10 |
| Slow Roast | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | 6 ticks, then a 3x3 block centred 3 ahead; the middle the Sweet Spot: 2d8 / 2d10 / 2d12 |
| Fanning Flames | Spell, Charged | 1 | 2 | 1 / 2 / 3 | 2 | 3 ticks, then a fork of three 3-tile prongs from 2 ahead; the tips the Sweet Spots: 1d6 / 1d8 / 1d10 |
| Crossfire | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | 3 ticks, then a line from you and one from your orb (either); the crossing the Sweet Spot: 1d8 / 1d10 / 1d12 |
| Closing Nova | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 3 | Detonates your Aura Orb: a ring at 3, 2, then 1 round it, a Pulse apart: 1d6 / 1d8 / 1d10 |
| Flicker Lines | Spell, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Your Aura Orb's Aura becomes a line through it, across then along: 1d4 / 1d6 / 1d8 |
| Wheel Nova | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 3 | A half-ring 2 round your Nova Orb turns 45 degrees a Pulse: 1d6 / 1d8 / 1d10 |
| Pyre Rush | Spell, Mobility | 1 | 2 | 1 / 2 / 3 | 2 | Dash 3 / 4 / 5 tiles in a line over units, no opportunity attacks: 1d6 to each enemy crossed |
| Flare Hop | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | Leap to a free tile within 3 / 4 / 5, no opportunity attacks |
| Flame Veil | Guard | 1 | 1 | 1 / 2 / 3 | 2 | +4 / 6 / 8 Barrier until your next turn |
| Decoy Orb | Guard, Bound | 2 | 1 | 1 / 2 / 3 | 2 | The next 1 / 2 / 3 hits aimed at you land on your orb, 1 HP each |
| Cauterize | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10; spends every Fracture: an ally within 3 ends its worst bad status, all of them at 3+ |
| Kindle | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10; spends every Fracture: Kindled for 1 turn, 2 at 3+ |

#### Cinder / Pyromancer

Reworked 2026-11-15 (`docs/decisions/combat/2026-11-15-pyromancer-rework.md`). Ranks, ranges and tiers are in `docs/backlog/pyromancer_skills.md`, "Rework". INT, a DEX save, its own dice; fire hits allies too. **Feed**, its Bound: usable while you channel, it eats a tile of your fire within 2 of you and works from it; the last tile ends the channel. **Burn stacks:** each fire hit on a Burning unit adds 1; at 5 it is Combustible, and the next fire hit on it explodes round it.

| Skill | Category | Rank | AP | Energy | Cooldown | Effect |
|---|---|---|---|---|---|---|
| Wall of Flame | Ground | 1 | 1 | 1 / 2 / 3 | 3 | Channel a 3-tile wall of fire, 20 / 30 / 40 ticks |
| Gauntlet | Ground | 2 | 2 | 2 / 3 / 4 | 3 | Channel two 3-tile walls of fire with a 1-tile lane between, 20 / 30 / 40 ticks |
| Slag Line | Ground | 1 | 1 | 1 / 2 / 3 | 2 | Channel a diagonal of 5 fire tiles, 20 / 30 / 40 ticks |
| Brimstone Arc | Ground | 2 | 1 | 1 / 2 / 3 | 2 | Channel a half-ring of 5 fire tiles behind a tile, 20 / 30 / 40 ticks |
| Flame Burst | Spell, Bound (Feed) | 2 | 2 | 1 / 2 / 3 | 2 | The fed tile erupts: 1d8 / 1d10 / 1d12 on it and next to it, allies too |
| Ember Pursuit | Spell, Bound (Feed) | 1 | 2 | 1 / 2 / 3 | 2 | 1d8 / 1d10 / 1d12 within 4 of the fed tile; a Burning target's blast jumps to each other Burning enemy within 3 |
| Pyre Lance | Spell, Bound (Feed) | 2 | 2 | 1 / 2 / 3 | 2 | 5 tiles in a line from 2 past the fed tile: 1d8 / 1d10 / 1d12, allies too |
| Fireball | Spell, Area | 2 | 2 | 2 / 3 / 4 | 3 | Everyone within 2 of a tile: 1d6 / 1d8 / 1d10 |
| Pillar Strike | Spell, Area | 1 | 2 | 1 / 2 / 3 | 2 | A plus of 5: 1d8 / 1d10 / 1d12, the centre one die step up |
| Scorching Rays | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 3 rays, each within 2 of the first, stacking on one tile: 1d6 / 1d8 / 1d10 each |
| Hellring | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | Every tile 2 from a tile, the centre safe: 1d8 / 1d10 / 1d12 |
| Dragon's Breath | Spell, Area | 2 | 2 | 2 / 3 / 4 | 3 | Rows 3 to 5 ahead, 3, 5 and 7 wide: 1d8 / 1d10 / 1d12 |
| Cook Off | Spell | 2 | 2 | 1 / 2 / 3 | 3 | Every Burning enemy within 4: 1d6 / 1d8 / 1d10 per step of its Burning |
| Necrofire | Spell | 1 | 1 | 1 / 2 / 3 | 2 | A Burning unit's Burning one step up, through its next 1 / 2 / 3 turns |
| Fire Slide | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Slide along a line of your fire, up to 6 / 8 / 10 tiles, no opportunity attacks |
| Ember Shield | Guard, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Barrier equal to your fire tiles, at most 6 / 8 / 10, until your next turn |
| Smoulder Escape | Instant, Bound | 2 | 1 | 1 / 2 / 3 | 2 | When a melee attack targets you, jump to your nearest fire within 4 / 5 / 6; it misses |
| Ignite | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Burning I, II, Engulfed III at 5 |
| Spreading Burn | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Spreading I, II at 3+ |
| Scorch | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1d6 / 1d8 / 1d10. Spends every Fracture: Scorched I, II at 3+ |

#### Verdant / Mender

Built 2026-11-12. The outline; ranks, ranges and what each tier raises are in `docs/backlog/mender_skills.md`, "Tiered proposal". Bound: only while channeling a Grove, from a tile of it. Every heal has a cost, a delay, a condition or a limit. Wilted halves (I) or stops (II) healing. **Reworked 2026-11-15** (`docs/decisions/combat/2026-11-15-verdant-rework.md`, `docs/backlog/mender_skills.md`, "Rework"): new Cocoon, Kindred Link (with Heal Link), Moonglow, Leaf Leap, Grove Drift and Swift Bloom (the Divine role's Instant); Lume's Dewdrop replaces Soft Mend. The rows below for skills cut that day are out of date.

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

Built 2026-11-12. The outline; ranks, ranges and what each tier raises are in `docs/backlog/thornweaver_skills.md`, "Tiered proposal". Bound: only while channeling brambles, from a tile of them. Brambles Restrain any unit in them, both sides. **Reworked 2026-11-15** (`docs/decisions/combat/2026-11-15-verdant-rework.md`, `docs/backlog/thornweaver_skills.md`, "Rework"): Seeds, Sap, the pitcher, Leash and their skills; Mor's Seed Spit replaces Thorn Touch. The rows below for skills cut that day are out of date.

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
| Rock Fall | Tick | 3 | +5 ticks: 2d6 / 2d8 / 2d10 on a tile and its 4 corners (sides safe), allies too |
| Stone Stomp | Spell | 3 | 1d8 / 1d10 / 1d12 on a 1x3 row across you, centred on the tile; leaves rubble |
| Fault Spike | Spell | 3 | 1d10 / 1d12 / 2d8 to a unit on rubble |
| Crag Toss | Spell | 3 | 1d8 within 1 of a tile; +1d4 / 1d6 / 1d8 if it hits only one |
| Boulder | Tick | 4 | Rolls 3 tiles a Pulse up to 9; explodes on contact or when used again: dice + tiles rolled, wider the further |
| Rock Barrage | Tick | 4 | 4 rocks 2 ticks apart (plus, X, plus, X), 1d6 / 1d8 / 1d10 each; Worked Ground under you for good |
| Countdown Cairns | Tick | 4 | 3 cairns fire in order at +3 / +6 / +9: 1d8 / 1d10 / 1d12 on each cairn and the 4 beside it |
| Millrace | Tick | 4 | A disc rolls round a tile, 2 out, for 12 ticks; the centre is safe |
| Rolling Slab | Tick | 3 | A slab rolls 5 tiles, 1 every 3 ticks, hitting each unit in its way |
| Ripple Spike | Tick | 3 | +3 the tile, +6 its 4 corners (sides safe) |
| Stone Storm | Heavy, Spell, Tick | 4 | Channel 10 ticks, Still: +2 / +4 / +6 / +8 / +10, 1d4 / 1d6 / 1d8 to every unit within 1 of you, allies too (added 2026-11-15) |
| Slab Ride | Spell, Tick, Hybrid | 3 | Ride a slab 3 tiles out and back, a tile every 2 ticks, over walls, stone and units: 1d6 / 1d8 / 1d10 once to each it passes. Riding: Still, half damage, can't act but Upthrust; use again, free, to step off (added 2026-11-15) |
| Upthrust | Spell, Tick | 3 | +4: a plus, 1d8 / 1d10 / 1d12; units beside the centre thrown 1 out. Riding: under the slab at +2 (added 2026-11-15) |
| Raise Ground | Ground | 3 | Channel a 2x2 one level higher, 20 / 30 / 40 ticks |
| Stone Wall | Ground | 3 | Channel a 2-tile stone wall, 20 / 30 / 40 ticks |
| Shove | Ground | 3 | Channel a 1x2 across you that shoves units on it 2 tiles away from you, 20 / 30 / 40 ticks |
| Rockslide | Bound | 3 | A stone moves 1 / 2 / 3 tiles toward the aim, pushing a unit |
| Earthen Wall | Bound, Tick | 3 | Your stone moves 1 tile every 3 ticks, 3 times, pushing units |
| Shrapnel | Bound | 3 | Break a stone: 1d8 / 1d10 / 1d12 next to it, allies too |
| Push-Pull Wall | Bound | 3 | Stone 1-3 away flies away from you (a push), stone 4-6 away flies toward you (a pull), at the first enemy: 1d10 / 1d12 / 2d8 |
| Seesaw | Bound, Tick | 4 | A second stone; the two close in 1 tile every 3 ticks |
| Granite Guard | Restore | 3 | An ally gains +4 / +5 / +6 Armor for 2 turns |
| Earth Mantle | Buff | 3 | Through its next turn, an ally's Armor rises by half its own, at least +3 / +4 / +5 |
| Stoneform | Guard | 4 | Half damage, no walking, through its next turn |
| Ironhide | Buff | 3 | +2 AC, 1 / 2 / 3 turns |
| Petrify | Stack payoff | 3 | Spends Fracture: Petrified I / II / III |
| Sink | Stack payoff | 3 | Spends Fracture: Sunk I, II at 3+ |

#### Tremor / Quakebreaker

Big areas that hit every unit on their tiles; waves and Instants that fire off them. Bound: from its tremor (Tremor Pulse's channel, within 2 of it, moving with it) or its Fault Field.

| Skill | Tags | Cooldown | Effect |
|---|---|---|---|
| Rattle | Spell | 3 | 1d4 / 1d6 / 1d8 and 1 Fracture in a 3x3, allies too |
| Dive | Mobility, Tick | 3 | Underground 6 ticks, untargetable; burst out and hit those next to you |
| Heavy Tread | Mobility | 3 | Dash 3 in a line, leaving rubble; hit the tile ahead and its sides each step |
| Slide | Displacement, Tick | 3 | A unit slides 2 / 3 / 4 tiles away, a tile a tick |
| Bedrock Knock | Tick | 3 | A ring 3 from you for 6 ticks; the centre is safe |
| Counter-Tide | Wave | 3 | A wave runs 6 tiles; off a wall or stone it runs back for half |
| Fan Quake | Wave | 4 | A cone grows 1 / 2 / 3 out at +2 / +4 / +6; the middle lane past row 1 is safe |
| Wavefront | Wave | 3 | A ring spreads 1 / 2 / 3 out at +2 / +4 / +6; the 4 straight lanes past ring 1 are safe |
| Closing Fault | Wave | 4 | A ring 4 out closes in; the ring 2 out is safe; the centre is hit hardest at +6 |
| Resonance Trap | Wave | 3 | Three 1x3 columns at +3 / +6 / +9 |
| Creeping Fault | Wave | 3 | A crack grows 3 / 4 / 5 tiles, bending toward the nearest unit |
| Collision Waves | Wave | 4 | +2 ticks: 3d8 / 3d10 / 3d12 on a tile and the 4 beside it; corners are safe |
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
| Fault Field | Ground, Heavy | 4 | Channel a field within 3 of you, fixed, 30 / 40 / 50 ticks: you are Anchored and restore 1d6 lost Armor; an enemy's walk ends where it steps onto or off the field; only your death breaks it (added 2026-11-15) |
| Thump | Spell, Tick, Bound | 3 | On your field. +2: a plus, 2d6 / 2d8 / 2d10, allies too (added 2026-11-15) |
| Drag Fault | Spell, Tick, Bound | 3 | A 3-tile crack from a field tile, the way you click; pulses +2 / +4 / +6, 1d4 / 1d6 / 1d8 each, allies too (added 2026-11-15) |

### Personal (one named recruit each, `data/run/recruits.gd`)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Shield Bash | 1 Warrior, Bram only, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d8 phys | Bram's bash for damage. The target is Exposed for 1 turn. |
| Wide Cut | 1 Warrior, Hild only, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d6 phys | Hild drives the target 2 tiles straight back for damage. If it can't move the full way, it takes 3 more. |
| Quick Shot | 1 Ranger, Wren only, SHOTS | 2 | 0 | 1 | 1 | 6 | 0 | now | Attack (DEX) | 1d6 phys | Wren's fast shot for damage. |
| Low Stab | 1 Ranger, Tam only, BLADES | 2 | 0 | 1 | 1 | 1 | 0 | now | Attack (DEX) | 1d8 phys | Tam's low strike for damage. |
| Kindling Dart | 1 Cinder, Sera only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Sera's dart of fire for damage; the target gains a Burn stack, Burning or not. |
| Frost Dart | 1 Torrent, Odo only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Odo's dart of cold for damage. Wet for 1 turn. |
| Dewdrop | 1 Verdant, Lume only | 1 | 0 | 2 | 1 | 4 | 0 | now | Sure hit | 1d4 heal | Lume's drop of dew: an ally restores HP now and 1d4 more at its next turn start. |
| Pebble Toss | 1 Tremor, Garth only | 2 | 0 | 2 | 1 | 4 | 0 | now | Sure hit | 1d6 phys | Garth tosses rubble for damage, leaving rubble. |
| Hook Cut | 1 Warrior, Bracken only, MELEE | 2 | 0 | 2 | 1 | 2 | 0 | now | Attack (STR) | 1d8 phys | Bracken's hooked cut for damage. The enemy is pulled 1 tile toward you, if the tile is free. |
| Snap Shot | 1 Ranger, Ness only, SHOTS | 1 | 0 | 1 | 1 | 5 | 0 | now | Attack (DEX) | 1d4 phys | Ness's light shot for damage. |
| Cinder Snap | 1 Cinder, Ivo only | 2 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Ivo's lash for damage, one die step up on a target standing on fire. |
| Seed Spit | 1 Verdant, Mor only | 2 | 0 | 2 | 1 | 5 | 0 | now | Sure hit | 1d4 magic | Mor spits a seed for damage; a Seed drops beside the target. |

### Hybrids (ranks in two disciplines; the first sets the stat)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Mudslide | 2 Tremor, 1 Torrent | 2 | 2 | 3 | 2 | 5 | 1 | now | Save (STR) | 1d8 magic | Earth and water: a surge of mud dealing damage to every unit within 1 tile. Enemies hit are Restrained for 1 turn. |
| Thorn Volley | 2 Ranger, 1 Verdant, SHOTS | 2 | 1 | 3 | 2 | 6 | 0 | now | Attack (DEX) | 1d8 phys | A shot wrapped in vines for damage. The target is Restrained for 1 turn. |

### Instants (also reactions)

The Sentinel's Instants (Reprisal, Counter Cut, Brace) are in its own table above. Reprisal and Counter Cut answer hits, not stack windows.

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Flash | 1 Cinder | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Instant. A burst of flame up to 4 tiles for damage. Spends Fracture on a status: consume. |
| Water Ward | 1 Torrent | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles restores 6 Barrier, up to its max. |
| Swift Bloom | 1 Verdant | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d6 heal | Instant. An ally within 4 tiles restores HP. The Divine role's Instant. |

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
