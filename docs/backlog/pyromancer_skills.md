# Backlog: Pyromancer skills

Ideas gathered with the owner on 2026-11-09: the fire ideas from the old fire Firebrand's brainstorm (moved here when the Firebrand became radiance, `docs/decisions/combat/2026-11-09-firebrand-radiance.md`), plus 30 new ideas from `docs/prompts/skill_ideas_pyromancer.txt`. The skills built for standing in the fight were replaced. **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Pyromancer skills today are Pyre Burst, Cinder Dart and Steam Burst (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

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
