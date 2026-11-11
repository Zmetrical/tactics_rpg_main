# Backlog: Frostbinder skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_frostbinder.txt`, cut to the best 18. **Built 2026-11-11, all 18,** to the tiered proposal below, which the owner approved, with three cooldowns lowered to keep the catalog's average under 2.3 (`docs/decisions/combat/2026-11-11-frostbinder-skills.md`). The game's Frostbinder skills today are Glacial Spike and Ice Shard (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Frostbinder: burst on one. It finishes the target that is Wet I, with ice and cold. Unlike the Thunderer, it focuses on one target.

**How it plays:** like the Tidecaller, it channels its element (ice) and strikes from it with Bound skills (`docs/combat/skill_design.md`, rule 8). It is Torrent's offensive half: where the Tidecaller protects, the Frostbinder sets up the team's hits (Brittle, Frostbite Mark, Glaze, Iceshatter) and finishes the target itself.

18 ideas, the full list.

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
