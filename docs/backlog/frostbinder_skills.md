# Backlog: Frostbinder skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_frostbinder.txt`, cut to the best 18. **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Frostbinder skills today are Glacial Spike and Ice Shard (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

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
