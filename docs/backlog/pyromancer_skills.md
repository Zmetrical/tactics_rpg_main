# Backlog: Pyromancer skills

Ideas gathered with the owner on 2026-11-09: the fire ideas from the old fire Firebrand's brainstorm (moved here when the Firebrand became radiance, `docs/decisions/combat/2026-11-09-firebrand-radiance.md`), plus 30 new ideas from `docs/prompts/skill_ideas_pyromancer.txt`. The skills built for standing in the fight were replaced. **Built 2026-11-12, all 18,** to the tiered proposal below, which the owner approved (`docs/decisions/combat/2026-11-12-pyromancer-skills.md`). The game's Pyromancer skills today are Pyre Burst, Cinder Dart and Steam Burst (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Pyromancer: the burner. Fire that spreads over the ground, damage over time, and combustion that cashes the burning in all at once (owner, 2026-11-09). Unlike the Firebrand, it is fire that keeps burning.

## Rework (owner, 2026-11-15): Feed

**Built 2026-11-15** to the proposal below, which the owner approved (`docs/decisions/combat/2026-11-15-pyromancer-rework.md`, `scripts/tests/pyromancer_skills_test.gd`). The owner also cut Cinder Dart, Ember Lash and Steam Burst: Sera and Ivo have new personal skills, Kindling Dart and Cinder Snap. The built kit is in `docs/combat/skill_list.md`; where it differs from the table below, the list is right.

**Owner's calls of 2026-11-15:**

- **Feed is the Pyromancer's Bound.** A Bound skill is usable only while you channel and needs a tile of your own fire within 2 of you. That tile goes out as you cast; the skill works from it (its range counts from that tile), and the channel goes on. If it was your last tile, the channel ends.
- **Fire used up is the link to the Firebrand,** not Fireproof. The Firebrand has Advantage on fire only; the Pyromancer's tiles give it that, and the Pyromancer wants them for Feed too. The party chooses: keep the fire burning, or eat it.
- **Combustible (new):** Burning builds Burn stacks. A unit at 5 is Combustible: the next fire hit on it explodes round it, radius 1, growing to 2 and 3 the longer it stays Combustible.
- **Full replacement:** only the list below. All 18 old skills are cut, Fireproof, Combust and Burnout too. Ignite, Spreading Burn, Scorch, Wall of Flame and Flame Burst come back in the new list.
- **Necrofite** is named **Necrofire**: a Burning target's Burning goes one step up.

**Outside the kit (owner):** Cinder Dart, Ember Lash and Steam Burst are cut too. Sera gets Kindling Dart, Ivo Cinder Snap.

### Words used below

- **Fire** is the fire ground. **Your fire** is the fire you channel.
- **Feed (Bound):** see above. "The fed tile" is the tile that went out.
- **Burn stacks:** each fire hit on a Burning unit adds 1, at most 5. At 5 it is Combustible; the stacks are spent when it explodes.

### The kit, the full list

Magic, INT, a DEX save unless noted, its own dice. Fire hits allies too. A tier raises one number, +1 Energy a tier.

| Skill | Group | Category | Rank | AP | Energy | Cooldown | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Wall of Flame | Ground | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 4 | Channel a 3-tile wall of fire across the line from you, 20 ticks | 30 ticks | 40 ticks | Channel length |
| Gauntlet | Ground | Ground | 2 | 2 | 2 / 3 / 4 | 3 | 4 | Channel two parallel 3-tile walls of fire, a 1-tile lane between them, pointing away from you, 20 ticks | 30 ticks | 40 ticks | Channel length |
| Slag Line | Ground | Ground | 1 | 1 | 1 / 2 / 3 | 2 | 4 | Channel a diagonal line of 5 fire tiles centred on the tile, 20 ticks | 30 ticks | 40 ticks | Channel length |
| Brimstone Arc | Ground | Ground | 2 | 1 | 1 / 2 / 3 | 2 | 4 | Channel a half-ring of fire 2 behind the tile (away from you), 5 tiles, 20 ticks | 30 ticks | 40 ticks | Channel length |
| Flame Burst | Bound | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | The fed tile | The fed tile erupts: 1d8 to every unit on it and next to it, allies too | 1d10 | 1d12 | Damage |
| Ember Pursuit | Bound | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | 4 from the fed tile | 1d8 to a unit; if it is Burning, the blast jumps once to each other Burning enemy within 3 of it | 1d10 | 1d12 | Damage |
| Pyre Lance | Bound | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | From the fed tile | A straight line of 5 tiles starting 2 from the fed tile, toward the aim: 1d8 to each unit on it, allies too | 1d10 | 1d12 | Damage |
| Fireball | Damage | Spell, Area | 2 | 2 | 2 / 3 / 4 | 3 | 5 | Every unit within 2 of the tile (a diamond of 13), allies too: 1d6 | 1d8 | 1d10 | Damage |
| Pillar Strike | Damage | Spell, Area | 1 | 2 | 1 / 2 / 3 | 2 | 5 | A plus of 5 tiles: 1d8, the centre one die step up | 1d10 | 1d12 | Damage |
| Scorching Rays | Damage | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 5 | 3 rays, each on a tile within 2 of the aim, clicked in turn (the same tile again stacks): 1d6 each | 1d8 | 1d10 | Damage |
| Hellring | Damage | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 5 | Every tile exactly 2 from the tile; the centre is safe: 1d8, allies too | 1d10 | 1d12 | Damage |
| Dragon's Breath | Damage | Spell, Area | 2 | 2 | 2 / 3 / 4 | 3 | Ahead | A cone that starts 3 tiles out: rows 3, 4 and 5, 3, 5 and 7 wide; the first two rows are empty: 1d8, allies too | 1d10 | 1d12 | Damage |
| Cook Off | Ignite | Spell | 2 | 2 | 1 / 2 / 3 | 3 | Within 4 of you | Every Burning enemy within 4 takes 1d6 for each step of its Burning (I 1, II 2, Engulfed III 3). No save | 1d8 | 1d10 | Damage |
| Necrofire | Ignite | Spell | 1 | 1 | 1 / 2 / 3 | 2 | 5 | A Burning unit's Burning goes one step up (I to II, II to Engulfed III), through 1 / 2 / 3 more turns | 2 turns | 3 turns | Turns |
| Fire Slide | Utility | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | Your fire | Slide along a line of your fire to its far end, with no opportunity attacks. Not Feed: it eats nothing | | | Free (tiers raise nothing) |
| Ember Shield | Utility | Guard | 1 | 1 | 1 / 2 / 3 | 2 | Self | Barrier equal to your fire tiles, at most 6 / 8 / 10, until your next turn | At most 8 | At most 10 | Most Barrier |
| Smoulder Escape | Utility | Instant, Reaction | 2 | 1 (2 as a reaction) | 1 / 2 / 3 | 2 | Your fire within 4 / 5 / 6 | When a melee attack targets you, you jump to your nearest fire tile first; it misses | Within 5 | Within 6 | Reach |
| Ignite | Stack payoff | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 5 | Unchanged: 1d6. Spends every Fracture: Burning I at 1-2, Burning II at 3-4, Engulfed III at 5 | 1d8 | 1d10 | Damage |
| Spreading Burn | Stack payoff | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 5 | Unchanged: 1d6. Spends every Fracture: Spreading I at 1-2, Spreading II at 3 or more | 1d8 | 1d10 | Damage |
| Scorch | Stack payoff | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 5 | Unchanged: 1d6. Spends every Fracture: Scorched I at 1-2, Scorched II at 3 or more | 1d8 | 1d10 | Damage |

**Combustible** (bad, from Burn stacks): at 5 Burn stacks. The next fire hit on it explodes: 1d8 to every unit within 1 of it, allies too; 2 after its next turn, 3 after the one after. The stacks are spent.

### Claude's readings, for the check

- **Feed applies to the Bound group:** Flame Burst, Ember Pursuit and Pyre Lance. Fire Slide and Ember Shield read your fire but don't eat it; Smoulder Escape jumps onto it.
- **Burning keeps its old rules** (its damage at its turn start, Engulfed III). Burn stacks are new, on top.
- **Dragon's Breath:** the owner's "starts 2 tiles out, the first two rows are empty" reads as rows 1 and 2 empty, the cone on rows 3 to 5.
- **Scorching Rays** takes 3 aim clicks, like a drawn path.
- **Fire walls** go where the tiles are open; a unit standing there is in fire.

### Open

- **Cook Off and Necrofire need Burning,** which only Ignite gives in this kit. Spreading Burn spreads it.
- **Fireproof is cut,** so the Firebrand can't stand in the fire safely any more.

## Before the rework: 18 ideas, the full list

| Skill | Tags | Effect |
|---|---|---|
| Wildfire | Ground | Channel fire that spreads 1 tile each Pulse into oil and brambles next to it |
| Wall of Flame | Ground | Channel a 3-tile wall of fire |
| Fuel Line | Ground | Channel oil along a 4-tile line. Fire races down it |
| Flare Lash | Spell, Bound | A whip of flame from a tile of your fire hits a unit within 2 of it |
| Flame Burst | Spell, Bound | A tile of your fire erupts: units on it and next to it are hit |
| Backdraft Jet | Spell, Bound, Instant | When an enemy steps next to your fire, a jet hits it |
| Ember Step | Mobility, Bound | Move to any tile of your fire |
| Combust | Spell | Ends a target's Burning (Consume Burning) for a burst: one damage step up for each step of Burning |
| Flashover | Spell | Every tile of fire within 3 flares at once: units on them are hit, and that fire goes out |
| Detonate | Spell | Oil tiles in a 3x3 explode instead of burning: a burst of damage, and the oil is gone |
| Cinder Rain | Spell, Charged | 5 ticks later, small damage on a 3x3 that builds Fracture and lights any oil or brambles in it |
| Burnout | Spell | A huge hit; afterwards your channel ends and you can't cast fire on your next turn |
| Contagion | Spell | If a Burning enemy falls, its Burning passes to the nearest enemy |
| Firebreak | Denial | Until your next turn, enemies can't walk through your fire |
| Fireproof | Buff | An ally takes no fire damage, through its next turn |
| Ignite | Stack payoff | Spends Fracture: 1-2 stacks Burning I, 3-4 Burning II, 5 Engulfed III |
| Spreading Burn | Stack payoff | Spends Fracture: 1-2 stacks Spreading I, 3 or more Spreading II |
| Scorch | Stack payoff | Spends Fracture: 1-2 stacks Scorched I, 3 or more Scorched II |

## Tiered proposal (Claude, 2026-11-12, for the owner's check)

Ranks, costs, cooldowns and tiers for the 18 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). Bound skills work from the Pyromancer's own channeled fire or oil, at normal AP. Magic: INT, a DEX save unless named. **Fire damage:** the Pyromancer's skills, fire on the ground, and Burning. Cooldowns sit at 2 where they can, so the catalog's 2.3 average holds without trimming.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Wildfire | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | Channel fire on a tile and the 4 around it for 20 ticks; each Pulse it spreads 1 tile into oil and brambles beside it | 30 ticks | 40 ticks | Duration |
| Wall of Flame | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel a 3-tile wall of fire for 20 ticks | 30 ticks | 40 ticks | Duration |
| Fuel Line | Ground | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A direction | Channel oil on the 4 tiles in a line from you for 20 ticks | 30 ticks | 40 ticks | Duration |
| Flare Lash | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 2 from your fire | 1d8 to a unit | 1d10 | 1d12 | Damage |
| Flame Burst | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | 2 | A tile of your fire | 1d8 to every unit on it and next to it, allies too | 1d10 | 1d12 | Damage |
| Backdraft Jet | Spell, Bound, Instant | 1 | 1 (2 as a reaction) | 1 / 2 / 3 | 2 | 1 | Your fire | When an enemy steps next to your fire, a jet hits it for 1d6 (asked, like an opportunity attack) | 1d8 | 1d10 | Damage |
| Ember Step | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 / 6 / 8 | Move to a free tile of your fire, with no opportunity attacks | Within 6 | Within 8 | Range |
| Combust | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d8. A Burning target loses its Burning and takes it one die step up per step of Burning (I 1, II 2, Engulfed 3) | 1d10 | 1d12 | Damage |
| Flashover | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Self, radius 3 | Every fire tile within 3 of you flares: 1d8 to each unit on one, then that fire goes out | 1d10 | 1d12 | Damage |
| Detonate | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 4, 3x3 | Oil in a 3x3 explodes: 2d6 to each unit on it, and the oil is gone | 2d8 | 2d10 | Damage |
| Cinder Rain | Spell, Charged | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5, 3x3 | 5 ticks later: 1d4 and 1 Fracture to each unit in a 3x3, and its oil and brambles catch fire | 1d6 | 1d8 | Damage |
| Burnout | Spell | 2 | 2 | 2 / 3 / 4 | 4 | 3 | 5 | 4d8; then your channel ends and you can't cast fire on your next turn | 4d10 | 4d12 | Damage |
| Contagion | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6, and until its next turn, if the target falls while Burning its Burning passes to the nearest other enemy | 1d8 | 1d10 | Damage |
| Firebreak | Denial, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self | Until your next turn, enemies can't walk through your fire | Until 2 turns | Until 3 turns | Turns |
| Fireproof | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | An ally within 3 / 4 / 5 | It takes no fire damage, through its next turn | Within 4 | Within 5 | Range |
| Ignite | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Burning I at 1-2, Burning II at 3-4, Engulfed III at 5 | 1d8 | 1d10 | Damage |
| Spreading Burn | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Spreading I at 1-2, Spreading II at 3 or more | 1d8 | 1d10 | Damage |
| Scorch | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Scorched I at 1-2, Scorched II at 3 or more | 1d8 | 1d10 | Damage |

- **Statuses** (`docs/backlog/statuses.md`): Burning I / II (1 / 2 fire damage at its turn start, through 2 turns), Engulfed III (loses its next turn and takes 1d6; a boss gets Burning II), Spreading I / II (at its turn start its Burning spreads to 1 / every unit next to it), Scorched I / II (fire damage on it +25 / 50%, through its next turn), Fireproof.
- **The loop's ceiling** (an open question): Burning deals at most 2 a turn and Combust at most three die steps, both well under the power budget's +50% damage ceiling on one hit.

## Replaced (2026-11-09)

Built for the fire Firebrand, which stood in the fight. The Pyromancer burns from a distance, so they were swapped for better fits from the 30 new ideas.

| Out | In | Why |
|---|---|---|
| Ring of Fire | Wildfire | Fire around yourself is close range; fire that spreads is the job |
| Point Blank Blaze | Combust | Rewarded standing in a crowd; combustion is the job |
| Kiln Skin | Fuel Line | Survival by standing in fire; the Pyromancer needs oil to spread through |
| Phoenix Step | Detonate | A dive into melee; oil exploding is combustion |
| Ember Heart | Contagion | Healing from enemies next to you; passing Burning on is damage over time |
| Kindling | Cinder Rain | Fracture around you; Cinder Rain loads it from range |
| Flashpoint | Flashover | A blast on your own tile; Flashover cashes in all your fire |
| Flame Pull | Spreading Burn | Pulling enemies close; Burning that spreads is the job |

## Bench

From the 30 new ideas: Oil Slick, Tinderbox, Ember Seed, Chain Ignition, Searing Brand (a hit now and again at the target's next turn start), Long Fuse, Spread (Bound: your fire grows 1 tile in every direction), Stoke (Bound: enemies in your fire take more at their turn start), Combustible (a payoff: the next fire hit on it explodes), Kindling Mark, Burn Off, Rekindle (relight fire that water put out), Heat Mirage, Gathering Fire, Firestorm (the biggest charged area). From the first pool: Fire Trail, Hearth, Pillar of Fire, Smother, Searbrand, Smoulder, Firestarter's Gambit, Melting Point, Afterburn, Shape the Flame, Careful Flames, Torch Toss.

## Open

- **Burning, Combust and Contagion** are the damage-over-time loop: put Burning on (Ignite, Spreading Burn), keep it alive (Contagion), cash it in (Combust). Check that a full loop doesn't outdamage the power budget's ceilings.
- **Three payoffs** (Ignite, Spreading Burn, Scorch). Keep two if the set runs long.
- **Flashover ends your own fire.** That is its cost; the Pyromancer must choose between keeping the fire and cashing it in.
- **Wildfire's spread** goes through allies' tiles too, if they stand on oil or brambles.
