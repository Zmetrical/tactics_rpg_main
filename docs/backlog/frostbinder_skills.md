# Backlog: Frostbinder skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_frostbinder.txt`, cut to the best 18. **Built 2026-11-11, all 18,** to the tiered proposal below, which the owner approved, with three cooldowns lowered to keep the catalog's average under 2.3 (`docs/decisions/combat/2026-11-11-frostbinder-skills.md`). The game's Frostbinder skills today are Glacial Spike and Ice Shard (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Frostbinder: burst on one. It finishes the target that is Wet I, with ice and cold. Unlike the Thunderer, it focuses on one target.

**How it plays:** like the Tidecaller, it channels its element (ice) and strikes from it with Bound skills (`docs/combat/skill_design.md`, rule 8). It is Torrent's offensive half: where the Tidecaller protects, the Frostbinder sets up the team's hits (Brittle, Frostbite Mark, Glaze, Iceshatter) and finishes the target itself.

## Rework (owner, 2026-11-12): shards, Chilled resets and held skills; ice tiles and Bound cut

**Built 2026-11-12** (`scripts/tests/frostbinder_skills_test.gd`).

**The Frostbinder:** mid and long range (5 and 8), single target to area, tile based, quick cooldowns that reset, enemy only, with quick, held and channeled (lingering) skills on the tick timeline. Decisions: `docs/decisions/combat/2026-11-12-frostbinder-rework.md`.

**The loop (the owner's mark-and-consume, as Irelia's Q):**

1. **Wet first.** Chilled goes only on a Wet I enemy; it takes the Wet I away. The Wet comes from water and the Tidecaller.
2. **A shard attack** hits one unit, then **shatters** in a small area (enemies only). The shatter chills every Wet I enemy it hits, except the main target.
3. **Reset:** when a shard attack's main hit lands on a Chilled enemy, it spends the Chilled and that skill's cooldown resets. AP and Energy are still paid.
4. **Stuck shards:** a shard that hits an enemy sticks in it, up to 5. Shard Burst detonates them.
5. **Held skills** are strong Instants cast ahead of time. They grow while held, and you release them as a reaction (1 AP, your one reaction a round) when any hit brings an enemy to 3 or more Fracture. Unreleased, they fire on their own.

**Cut:** Frost Field, Freeze the Pool, Icicle Burst, Deep Freeze, Cold Snap, Ice Block, Glide, Glaze and Shatterpoint (ice tiles and Bound). **Kept:** Flash Freeze, Freeze Solid, Brittle, Encase and Iceshatter; Iceshatter becomes a shard attack. **Cut later the same day (owner):** Absolute Zero, Cold Read, Needle Volley and Frostbite Mark. **Replaced by** (owner's picks from Claude's ideas, built 2026-11-12): Long Icicle, Splitting Shard, Pendulum Shard and Numbing Tether. 20 skills.

**New skills, the full list.** The owner's ideas; the numbers are Claude's proposal, for the owner's check. A tier raises one number (+1 Energy a tier). Magic: INT, a DEX save.

| Skill | Tags | Rank | AP | Energy | Cooldown | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|
| Ice Shard | Spell, Shard | 1 | 2 | 1 / 2 / 3 | 2 | 5 | 1d8 to an enemy; it shatters in all 8 directions, 3 tiles each, 1d4 to the first enemy on each | 1d10 | 1d12 | Damage |
| Cross Shatter | Spell, Shard | 2 | 2 | 1 / 2 / 3 | 2 | 8 | 1d8 to an enemy; shards fly up, down, left and right until a wall or an enemy: 1d6 to it | 1d10 / 1d8 | 1d12 / 1d10 | Damage |
| Saltire Shatter | Spell, Shard | 2 | 2 | 1 / 2 / 3 | 2 | 8 | As Cross Shatter, on the 4 diagonals | 1d10 / 1d8 | 1d12 / 1d10 | Damage |
| Shard Burst | Spell, Shard | 1 | 2 | 1 / 2 / 3 | 2 | 5 | Detonates every shard stuck in an enemy: 1d4 each to it, and the same to every enemy next to it. Needs a shard | 1d6 each | 1d8 each | Damage |
| Hanging Spear | Spell, Held, Instant | 2 | 2, release 1 | 2 / 3 / 4 | 3 | 8, a line | A spear hangs along a line from you, 3 tiles, +1 tile every 2 ticks held (up to 8). Released: 1d10 to every enemy on it | 1d12 | 2d8 | Damage |
| Hanging Hail | Spell, Held, Instant | 1 | 2, release 1 | 1 / 2 / 3 | 3 | 8 | Hail hangs over an enemy. Released: 1d6 to it, +1d4 for every 2 ticks held (up to +4d4) | 1d8 + | 1d10 + | Damage |
| Sleeper Shard | Spell, Shard, Held, Instant | 2 | 2, release 1 | 1 / 2 / 3 | 3 | 8 | A shard sits in an enemy. Released, or at the start of its next turn: 1d6, +1d4 for every 2 ticks held (up to +3d4), and it shatters on the enemies next to it | 1d8 + | 1d10 + | Damage |
| Winter Heart | Spell, Channel | 2 | 2 | 2 / 3 / 4 | 3 | 5 | Channel cold on a tile: 1x1, then 2x2 at +3 ticks, then 3x3 at +6, up to 9 ticks. Every 3 ticks, 1d6 to each enemy in it, and it chills Wet I enemies | 1d8 | 1d10 | Damage |
| Ice Stream | Spell, Channel | 2 | 2 | 2 / 3 / 4 | 3 | A line of 8 | Channel a stream from you, the way you aim, up to 12 ticks. It pierces every enemy on it: 1d6 every 4 ticks, and it chills Wet I enemies | 1d8 | 1d10 | Damage |
| Spread the Frost | Spell | 1 | 1 | 1 / 2 / 3 | 2 | 5 | Spend a Chilled enemy's Chilled: every Wet I enemy next to it is Chilled | Within 2 | Within 3 | Reach |
| Frost Shell | Guard | 2 | 1 | 1 / 2 / 3 | 3 | 4 | Encase an ally in a shell with 8 HP until its next turn: it can't be targeted from range, walk or act, and it heals 1d4 at the start of every unit's turn | 12 HP | 16 HP | Shell HP |

**Kept skills, changed:** Needle Volley (three needles that stick as shards and shatter like the rest; resets on Chilled) and Iceshatter (its shard sticks and shatters). The other seven are unchanged.

- **Chilled from the shatter** is Chilled I, through the enemy's next turn. Freeze Solid still puts on Chilled II and Frozen III by its stacks.
- **Rule 7 exception (owner):** the shatter, Winter Heart, Ice Stream and Spread the Frost put Chilled on without being stack payoffs.

## Before the rework: 18 ideas, the full list

| Skill | Tags | Effect |
|---|---|---|
| Frost Field | Ground | Channel ice on a 2x2 |
| Freeze the Pool | Ground | Channel: water in a 3x3 is ice for as long as you channel. Freezes the Tidecaller's water |
| Icicle Burst | Spell, Bound | A spike erupts from a tile of your ice, hitting the unit on it or next to it |
| Deep Freeze | Spell, Bound | A heavy strike on an enemy standing on your ice that is also Wet I |
| Cold Snap | Spell, Bound, Instant | When an enemy steps onto your ice, a spike hits it |
| Ice Block | Denial, Bound | Raise a block on a tile of your ice; nobody walks through it until your channel ends |
| Glide | Mobility, Bound | Slide along your ice in a straight line, as far as it goes |
| Glaze | Spell, Bound | Your ice spreads under an enemy within 2 of it, putting it on Torrent ground: Torrent spells have Advantage against it |
| Flash Freeze | Spell | Ends a target's Wet I (Consume Wet) for two damage steps up |
| Absolute Zero | Spell, Charged | The biggest hit in the kit, 8 ticks later, and only if the target is Wet I when it lands |
| Shatterpoint | Spell | Shatter an ice tile: units on it and next to it are hit, and the ice becomes water for the Thunderer |
| Cold Read | Spell | One damage step up against a target that hasn't moved since its last turn |
| Needle Volley | Spell | Three small hits on one target, each building Fracture |
| Frostbite Mark | Spell | Mark a target; the next hit on it this round, yours or an ally's, is one step up |
| Freeze Solid | Stack payoff | Spends Fracture: 1-2 stacks Chilled I, 3-4 Chilled II, 5 Frozen III |
| Brittle | Stack payoff | Spends Fracture: 1-2 stacks Brittle I, 3 or more Brittle II. Sets up physical allies |
| Encase | Guard, Instant | An ally takes no damage from the next hit before its next turn, but skips that turn |
| Iceshatter | Spell, Instant | When an ally hits a Wet I enemy, you add a shard for small damage |

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 18 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). **Bound:** used only while the Frostbinder channels ice, from a tile of it, without breaking the channel, at normal AP, as the Tidecaller's. **"Your ice":** the Frostbinder's own channeled ice. Magic: INT, a DEX save unless named.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Frost Field | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel ice on a 2x2 for 20 ticks | 30 ticks | 40 ticks | Duration |
| Freeze the Pool | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 5 | Channel: the water in a 3x3 is ice for 20 ticks, then water again | 30 ticks | 40 ticks | Duration |
| Icicle Burst | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | 1 | A tile of your ice | 1d8 to every unit on the tile and next to it, allies too | 1d10 | 1d12 | Damage |
| Deep Freeze | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 3 | 2 | An enemy on your ice | 2d8 to an enemy on your ice that is Wet I | 2d10 | 2d12 | Damage |
| Cold Snap | Spell, Bound, Instant | 1 | 1 (2 as a reaction) | 1 / 2 / 3 | 2 | 1 | Your ice | When an enemy steps onto your ice, a spike hits it for 1d6 (asked, like an opportunity attack) | 1d8 | 1d10 | Damage |
| Ice Block | Denial, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A tile of your ice | A block on it: nobody walks through until your channel ends | 2 blocks | 3 blocks | Blocks |
| Glide | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | A straight line | Standing on your ice, slide along it as far as it goes, up to 4 tiles, with no opportunity attacks | Up to 6 | Up to 8 | Slide |
| Glaze | Spell, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Within 2 of your ice | Your ice spreads under an enemy: on Torrent ground, Torrent spells meet their condition against it | Within 3 | Within 4 | Reach |
| Flash Freeze | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d8; a Wet I target loses Wet I and takes it two die steps up | 1d10 | 1d12 | Damage |
| Absolute Zero | Spell, Charged | 2 | 2 | 2 / 3 / 4 | 4 | 3 | 6 | Lands 8 ticks later: 3d10, only if the target is Wet I then; else nothing | 3d12 | 4d12 | Damage |
| Shatterpoint | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | Shatter an ice tile: 1d8 to every unit on it and next to it, and the ice turns to water | 1d10 | 1d12 | Damage |
| Cold Read | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d8, one die step up against a target that didn't walk on its last turn | 1d10 | 1d12 | Damage |
| Needle Volley | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | Three hits of 1d4 on one target, each adding 1 Fracture | 1d6 each | 1d8 each | Damage |
| Frostbite Mark | Spell | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 5 | Mark a target: the next hit on it before its next turn, from anyone, is one die step up | Two steps | Three steps | Steps |
| Freeze Solid | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Chilled I at 1-2, Chilled II at 3-4, Frozen III at 5 | 1d8 | 1d10 | Damage |
| Brittle | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Brittle I at 1-2, Brittle II at 3 or more | 1d8 | 1d10 | Damage |
| Encase | Guard, Instant | 2 | 1 | 1 / 2 / 3 | 3 | 2 | An ally within 3 / 4 / 5 | It takes no damage from the next hit before its next turn, and skips that turn | Within 4 | Within 5 | Range |
| Iceshatter | Spell, Instant | 2 | 1 (2 as a reaction) | 1 / 2 / 3 | 2 | 2 | 5 | When an ally hits a Wet I enemy, add a shard: 1d4 | 1d6 | 1d8 | Damage |

- **Statuses** (`docs/backlog/statuses.md`): Chilled I / II (AC 2 / 4 lower), Frozen III (loses its next turn; attacks against it have Advantage; a boss gets Chilled II), Brittle I / II (the next physical hit on it deals 25 / 50% more), Encased.
- **Frostbite Mark** is a mark, not a status: it lasts until the target's next turn.

## Cut

| Idea | Why |
|---|---|
| Still Moment, Slide Push | Cut by the owner (2026-11-09) |
| Frozen Grip, Snowblind, Frost Link, Winter's Count, Shared Frostbite | Copies of the Tidecaller's Held and Brine, the Deadeye's Suppressed and Spotter, and the Thunderer's Resonance |
| Brittle Strike, Hailstone, Glacier Drop | The same jobs as Flash Freeze and Absolute Zero |
| Ice Path, Rime Ring, Glacial Bridge, Brittle Ground | Ice makers; Frost Field does the job |
| Ice Shove, Pull Through Ice, Ice Step, Polar Shift | Movement on ice; Glide does the job |
| Shatter | A stack payoff that deals damage instead of a status, which the rules don't allow without the owner's OK |

## Bench

Rime Coat (Brittle's magic twin), Cold Edge (ally weapons +1d4 against Wet I), Icy Footing (enemies on your ice are hit as if from behind), Shard Rain, Cold Pierce, Splinter, and the rest of the 60.

## Open

- **Three finishers on Wet I** (Deep Freeze, Flash Freeze, Absolute Zero). That is the identity; if the set runs long, Deep Freeze goes first.
- **Encase** costs the ally its turn. Check that it is worth taking in `combat_preview`, not a trap for the player.
- **Frostbite Mark and Iceshatter** both reward allies hitting a target; one marks, one adds damage.
- **The Frostbinder's identity row** in `docs/combat/skill_design.md` says only "burst on one". If setting up the team's offense is part of its job, the row should say so.
