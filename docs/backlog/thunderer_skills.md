# Backlog: Thunderer skills

Ideas gathered with the owner on 2026-11-08 and 2026-11-09: Claude's proposals, two AI brainstorms run with `docs/prompts/skill_ideas_thunderer.txt`, a second round of 30 compared job by job against the first, and the owner's own Thunder Orb. **Built 2026-11-11, all 17,** to the tiered proposal below, which the owner approved, with four cooldowns lowered to keep the catalog's average under 2.3 (`docs/decisions/combat/2026-11-11-thunderer-skills.md`). The game's Thunderer skills today are Static Field, Spark and Storm Surge (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Thunderer: burst across many. Lightning that chains from enemy to enemy; water and smoke carry it farther, but it is not a water or air school (owner, 2026-11-09). Unlike the Frostbinder, it bursts a group.

17 ideas, the full list.

| Skill | Category | Effect |
|---|---|---|
| Arc Jump | Spell | A bolt that Arcs: from the target it jumps to the nearest other unit within 2 tiles, then again, up to 3 jumps, each for half damage. Allies count as units. Needs no water |
| Crowd Surge | Spell | Strikes an enemy and every unit within 1 tile of it, allies too. One damage step up for each other enemy within 1 of the target, at most 2. Needs no water |
| Bridge | Spell | Lightning between two enemies within 4 tiles of each other hits both, and every unit on the straight line between them, allies too |
| Thunder Orb | Spell, channeled | Throw an orb in a straight line: it hits the first unit it meets for a little damage and stops on the free tile in front of it. While you channel, the orb blocks that tile. After 5 ticks it flies straight back to you, hitting every unit on its path, allies too, for full damage |
| Thunderhead | Spell, Charged | Mark a Pool and hold the charge (Held Charge): release it as an Instant when an enemy acts in that water, or it lands by itself when the hold runs out |
| Ground Fault | Spell | Strike a unit standing in water: the bolt goes the other way and hits everyone else in that Pool, but not the target |
| Smoke Arc | Spell | Lightning runs through connected smoke as it does through connected water, hitting everyone standing in it |
| Rolling Thunder | Spell, Charged | Lands on the first tile of a line, then rolls 1 tile further each Pulse, hitting whoever stands there, allies too. The enemy sees the whole path |
| Eyewall | Spell | Strikes a Hollow Area: everyone in the ring around a tile is hit, and the center is spared. A tank can hold the center |
| Resonance | Spell | An area bolt that hits each enemy harder for every Fracture it carries, without spending it |
| Sheet Lightning | Spell | A wide, thin flash across a band: little damage, but extra Fracture on everyone in it, allies too. Loads the payoffs |
| Discharge | Spell | Spends all your Charge: one damage step up for each Charge spent |
| Ball Lightning | Denial | An orb on a tile within 3. At the start of each enemy turn it hits every unit within 1 tile, allies too, for a set number of ticks (about 2 turns) |
| Borrowed Lightning | Buff | An ally gains Arcing: its next weapon strike also runs through the target's connected water |
| Faraday Veil | Guard | Allies in an area gain Insulated: lightning passes them by, even in water |
| Lightning Rod | Stack payoff | Spends Fracture: 1-2 stacks Conductive I, 3 or more Conductive II |
| Linked Current | Stack payoff | Spends Fracture: 1-2 stacks Linked I, 3 or more Linked II, tied to the nearest other enemy |

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 17 ideas, to `docs/combat/skill_design.md` rule 7: only stack payoffs put a status on, a skill does what its idea says, and a tier raises one number (+1 Energy a tier). Magic: INT, a DEX save unless named, its own dice. **Lightning** is any Thunderer skill and Spark: Insulated, Conductive and Charge read it.

| Skill | Category | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Arc Jump | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d8 to the target, then it jumps to the nearest other unit within 2, up to 3 jumps, each for half. Allies count | 4 jumps | 5 jumps | Jumps |
| Crowd Surge | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 4, radius 1 | 1d6 to the target and every unit within 1 of it, allies too; one die step up per other enemy within 1 of it, at most 2 | At most 3 | At most 4 | Most steps |
| Bridge | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | The target and the nearest other enemy within 4 of it, and every unit on the line between them, allies too: 2d6 | 2d8 | 2d10 | Damage |
| Thunder Orb | Spell, Channeled | 2 | 1 | 1 / 2 / 3 | 3 | 2 | A straight line, 5 | 1d4 to the first unit; the orb stops in front of it and blocks that tile while you channel. After 5 ticks it flies back to you: 2d6 to every unit on the way, allies too | 2d8 back | 2d10 back | Return damage |
| Thunderhead | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 6 | Mark a water tile's Pool and hold for up to 10 ticks. Release it (Instant) when an enemy acts in that water, or it lands when the hold ends: 2d6 to every unit in the Pool | 2d8 | 2d10 | Damage |
| Ground Fault | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | A unit in water: every other unit in its Pool takes 1d8, the target none | 1d10 | 1d12 | Damage |
| Smoke Arc | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | A smoke tile: every unit in the smoke joined to it takes 1d6 | 1d8 | 1d10 | Damage |
| Rolling Thunder | Spell, Charged | 2 | 2 | 1 / 2 / 3 | 3 | 2 | A straight line | Lands on the first tile after 3 ticks, then rolls 1 tile on each Pulse (10 ticks), 3 tiles in all: 1d10 to whoever stands there, allies too | 4 tiles | 5 tiles | Length |
| Eyewall | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 2d6 to every unit within 1 of a tile, but not on it | 2d8 | 2d10 | Damage |
| Resonance | Spell, Area | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5, radius 1 | 1d6 to each enemy within 1, +2 per Fracture it carries, at most +4. Spends none | At most +6 | At most +8 | Most added |
| Sheet Lightning | Spell, Area | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | A band 3 tiles wide across the target, crosswise: 1d4 and 1 Fracture to each unit, allies too | 5 wide | 7 wide | Width |
| Discharge | Spell | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 5 | 1d8, one die step up for each Charge, then spends them all. A Charge comes at the end of each of your turns with no lightning cast, at most 3 | 1d10 | 1d12 | Base dice |
| Ball Lightning | Denial | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 3 | An orb on a free tile for 20 ticks: at the start of each enemy's turn, every unit within 1 of it takes 1d4, allies too | 1d6 | 1d8 | Damage |
| Borrowed Lightning | Buff | 1 | 1 | 1 / 2 / 3 | 3 | 1 | An ally within 4 | Arcing: its next weapon strike also hits every other unit in the target's water for 50%, allies too | 75% | 100% | Share |
| Faraday Veil | Guard | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4, radius 1 | Allies within 1 of a tile are Insulated through their next turn: lightning passes them by | Radius 2 | Radius 3 | Radius |
| Lightning Rod | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Conductive I at 1-2, Conductive II at 3 or more | 1d8 | 1d10 | Damage |
| Linked Current | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Linked I at 1-2, Linked II at 3 or more, tied to the nearest other enemy | 1d8 | 1d10 | Damage |

- **Statuses** (`docs/backlog/statuses.md`): Conductive I / II (lightning that hits it also hits each enemy within 1 / 2 of it), Linked I / II (damage to it also deals 25 / 50% to the enemy it is tied to), Insulated, Arcing. They stop at II, as the fixes say.
- **Charge** is capped at 3, as the open question asks.
- **Bridge** finds its second enemy itself: the nearest other enemy within 4 of the target. Aiming at two units would need a new aim step.

## Thunder Orb (the owner's idea, 2026-11-09)

- **The return line is the decision.** The caster can walk while channeling, so it picks where to stand when the orb comes back, and enemies see the line and can step off it.
- **A small hit out, full damage back.** The tier raises the return damage.
- **If the channel breaks** (the caster dies, or is Stunned III or Silenced III), the orb vanishes without returning.
- **A wall on the return path** stops the orb there; it hits nothing past it.
- It needed channeling to be open to any skill, not only Ground (`docs/combat/skill_design.md`, rule 8).

## Bench

The next best, not picked: Lightning Lure (pull an enemy toward another, so the chain can jump), Gathering Storm, Cascade, Building Current (or as Arc Jump's tier), Return Current (the only reaction), Before the Bell, Static Shock (a staff hit that jumps once), Iron Seeker, Polarize. Also Switchback, Riptide Step and Riptide. Water makers (Cloudburst, Culvert, Mist Break) stay out: the Thunderer uses water and smoke but doesn't make them.

## Merged or cut

| Idea | Went to | Why |
|---|---|---|
| Forking Bolt, Final Link | Arc Jump | The same core chain |
| Downpour | Bench (Cloudburst) | Makes water |
| Smoke Spark, Heavy Air | Smoke Arc | The same idea |
| Grand Arc, Short Fuse | Rolling Thunder, Thunderhead | Charged chains |
| Static Trail, Fracture Web | Sheet Lightning | Loads or spends Fracture over an area |
| Overcharge, Hold the Spark | Discharge | Hold the Spark is how Discharge's Charge is stored |
| Ground Out, Clean Current, Living Current | Faraday Veil | Keep allies safe from your lightning |
| Spark Blade, Afterglow, Relay Arc | Borrowed Lightning | An ally sets the chain off |
| Conduct, Overload | Lightning Rod | Make one enemy carry lightning |
| Storm Breaker, Short Circuit | Bench (Polarize) | One area payoff |
| Through the Wet | Bench (Gathering Storm) | Water reach |
| Lightning Net | Ball Lightning | A zone that stays |
| Volt Swap | Bench (Lightning Lure) | Moves enemies for the chain |
| Thundering Pace | Cut | The Skirmisher's Keep the Beat |
| Blackout | Cut | Silenced III on a whole area; an area never gives tier 3 |
| Spark Reserve | Cut | Energy without hitting |
| Jolt | Cut | The Deadeye's Snap Interrupt |
| Dead Air | Cut | Pushes a whole group's turns back at no cost |

## Open

- **3 of the 17 need water** (Thunderhead, Ground Fault, Borrowed Lightning's chain) and one needs smoke (Smoke Arc). The rest chain on dry ground.
- **Bridge and Thunder Orb** both hit a line between two points. Bridge is instant between two enemies; Thunder Orb is delayed and steered by where the caster walks.
- **Ball Lightning** hits allies within 1 too, every enemy turn. Check it doesn't turn into free damage on a choke point.
- **Charge** builds by not casting lightning. Cap it at 3 so a Thunderer can't sit out a fight and one-shot.

## Fixes before building

- **Conductive and Linked** stop at II.
- **Arcing** hits allies standing in the water too. That is its cost.
