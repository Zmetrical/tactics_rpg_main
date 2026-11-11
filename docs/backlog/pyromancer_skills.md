# Backlog: Pyromancer skills

Ideas gathered with the owner on 2026-11-09: the fire ideas from the old fire Firebrand's brainstorm (moved here when the Firebrand became radiance, `docs/decisions/combat/2026-11-09-firebrand-radiance.md`), plus 30 new ideas from `docs/prompts/skill_ideas_pyromancer.txt`. The skills built for standing in the fight were replaced. **Built 2026-11-12, all 18,** to the tiered proposal below, which the owner approved (`docs/decisions/combat/2026-11-12-pyromancer-skills.md`). The game's Pyromancer skills today are Pyre Burst, Cinder Dart and Steam Burst (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Pyromancer: the burner. Fire that spreads over the ground, damage over time, and combustion that cashes the burning in all at once (owner, 2026-11-09). Unlike the Firebrand, it is fire that keeps burning.

18 ideas, the full list.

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
