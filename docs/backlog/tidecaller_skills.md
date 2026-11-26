# Backlog: Tidecaller skills

Ideas gathered with the owner on 2026-11-09: Claude's 70 proposals from `docs/prompts/skill_ideas_tidecaller.txt`, cut to the best 17 and reworked around the owner's Bound skills. **Built 2026-11-11, all 17,** to the tiered proposal below, which the owner approved, with two cooldowns lowered to keep the catalog's average under 2.3 (`docs/decisions/combat/2026-11-11-tidecaller-skills.md`). The game's Tidecaller skills today are Drench, Water Ward and Frost Dart (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Tidecaller: the protector through water. It shields allies with Magic Barrier before the hit, and soaks enemies Wet I so others can pay it off. Unlike the Mender, it prevents the damage, and sets up.

**How it plays (owner, 2026-11-09):** it channels water first, then attacks and protects **from** that water with Bound skills (`docs/combat/skill_design.md`, rule 8). The water is its battery. With no water down it has a few plain skills: Saturate, Siphon.

17 ideas, the full list.

| Skill | Tags | Effect |
|---|---|---|
| Tide Pool | Ground | Channel water on a 2x2 |
| Spring | Ground | Channel water on your tile and the tiles around you; it moves as you walk, so your Bound skills follow you |
| Moat | Ground | Channel a ring of water around an ally, leaving its own tile dry |
| Water Tentacle | Spell, Bound | A 3-tile line attack from a tile of your water, in any direction. The owner's idea |
| Grasping Tide | Displacement, Bound | A tentacle pulls an enemy within 2 tiles of your water into it, so it is Wet I |
| Wave Crest | Displacement, Bound | Every enemy next to your water is pushed 1 tile away from it. Peels enemies off allies standing in it |
| Whirlpool | Displacement, Bound | Every unit in your water within 1 tile of a chosen tile is pulled 1 tile toward it. Packs enemies for the Thunderer |
| Spout Lift | Displacement, Bound | Move an ally standing in your water to any other tile of your water, with no opportunity attacks |
| Brine Spit | Spell, Bound | Small damage to an enemy within 3 tiles of your water, building Fracture. Loads the payoffs |
| Shell Rise | Guard, Bound, Instant | When an ally standing in your water is targeted, it gains 1d6 Magic Barrier before the hit |
| Wellspout | Restore, Bound | Every ally standing in your water restores 1d4 Barrier |
| Hardwater | Buff, Bound | An ally standing in your water gains Hardwater |
| Rinse | Restore, Bound | Wash up to 2 Fracture or Armor Shred stacks off an ally standing in your water, before an enemy payoff spends them |
| Tidal Focus | Buff, Bound | An ally standing in your water gains Tidal Focus |
| Undertow Hold | Stack payoff, Bound | An enemy standing in your water spends Fracture: 1-2 stacks Held I, 3 or more Held II |
| Saturate | Stack payoff | Spends Fracture: 1-2 stacks Wet I, 3 or more Wet I for 2 turns. Wet I with no water down |
| Siphon | Restore | Damage you deal to a Wet I enemy restores that much Barrier to the nearest ally |

## Rework (owner, 2026-11-12): linear water attacks, and the Whirlpool and Spout Lift cut

**The Tidecaller:** mid range, linear AoE, tile based, heavy cooldowns, enemy only, heavy ticks, Bound skills and spread tiles. Its attacks hit enemies only, for magic damage, and **leave water** that the Tidecaller then holds, so its Bound skills work from it. Water left stays 12 ticks, and goes when an unbound skill lets the channel go, like any channel.

**Cut:** the Bound Whirlpool (pull) and Spout Lift. **Built:** six new skills, to the owner's list. The numbers are Claude's proposal, for the owner's check.

| Skill | Tags | Rank | AP | Energy | Cooldown | Range | Base | Tier 2 | Tier 3 |
|---|---|---|---|---|---|---|---|---|---|
| Stream Beam | Light, Spell | 1 | 2 | 1 / 2 / 3 | 2 | A line of 5 | Pierces: 1d8 to the first enemy, a quarter less to each one behind. Leaves water on the line | 1d10 | 1d12 |
| Splash | Light, Spell | 1 | 2 | 1 / 2 / 3 | 2 | 4 | A concave cup round the tile, open toward you, 5 tiles; the tile in front of it is safe. 1d6. Leaves water | 1d8 | 1d10 |
| Whirlpool | Light, Spell, Tick | 2 | 2 | 1 / 2 / 3 | 2 | 4 | Water twirls round a tile, one tile a tick for 8 ticks: 1d6. The centre is safe. Leaves water on it and the 8 round it | 1d8 | 1d10 |
| Waterspout | Heavy, Spell, Tick, Bound | 2 | 2 | 2 / 3 / 4 | 4 | 5 from your water | 4 random tiles of a 4x4, picked at the cast and shown, struck at +2, +4, +6, +8: 1d8 each. Leaves water | 1d10 | 1d12 |
| Tsunami | Heavy, Spell, Tick, Bound | 2 | 2 | 2 / 3 / 4 | 4 | 5 from your water | A wave 6 wide and 3 deep rolls away from you, a row every 2 ticks: 1d8 once to each enemy, which it scoops along (1 tile a row). Leaves water | 1d10 | 1d12 |
| Wave Collision | Heavy, Spell, Tick, Bound | 2 | 2 | 2 / 3 / 4 | 4 | 5 from your water | Two waves 7 long and 3 deep close on the tile from either side, scooping enemies to the middle: 1d8 on the way, half as much again at +8 where they meet. Leaves water | 1d10 | 1d12 |

- **Phantom Tide** (added 2026-11-12, Buff, Bound, rank 2, 1 / 2 / 3 Energy, cooldown 3, an ally in your water, 1 AP): the **Phantom Health** buff. The ally has Phantom through its next turn (2 / 3 / 4 turns by tier): **half the HP it loses stays on its bar as a grey Phantom segment**, not real HP. **The ultimatum:** if it damages an enemy on its next turn, the Phantom turns into real HP at once. **The bleed:** if its turn ends with no such hit (it ran, hid or failed), the Phantom shatters for good. The Phantom also goes if the unit falls. It was written for the Skirmisher's melee strike; the Tidecaller's version counts any damaging hit, because its attacks are spells.
- **Open:** the Tidecaller now has 22 skills (the Whirlpool name is reused for the twirl). Heavy skills are Bound, so they need your water down first; Stream Beam, Splash and Whirlpool are unbound and make the water themselves.
- **Open:** the old Tidecaller outline below is kept for history; the cut skills are gone from the game.

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 17 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). **Bound:** used only while the Tidecaller channels water, from a tile of that water (its range counts from the nearest one), without breaking the channel. **"In your water":** standing on a tile of the Tidecaller's own channeled water. Magic: INT, a DEX save unless named.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Tide Pool | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel water on a 2x2 for 20 ticks | 30 ticks | 40 ticks | Duration |
| Spring | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Self | Channel water on your tile and the 4 around it for 20 ticks; it moves with you | 30 ticks | 40 ticks | Duration |
| Moat | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | An ally within 4 | Channel water on the 4 tiles around an ally for 20 ticks, its own tile dry | 30 ticks | 40 ticks | Duration |
| Water Tentacle | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | 1 | Your water | From a tile of your water, a 3-tile line in a chosen direction: 1d8 to each unit on it | 1d10 | 1d12 | Damage |
| Grasping Tide | Displacement, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 2 / 3 / 4 from your water | Pull an enemy into the nearest free tile of your water: it gets Wet I from the water | Within 3 | Within 4 | Reach |
| Wave Crest | Displacement, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | Every enemy next to your water is pushed 1 tile away from it | 2 tiles | 3 tiles | Push |
| Whirlpool | Displacement, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | A tile of your water | Every unit in your water within 1 of the tile is pulled 1 tile toward it | Within 2 | Within 3 | Radius |
| Spout Lift | Displacement, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Your water | Move an ally in your water to another free tile of it, with no opportunity attacks (click the ally, then the tile) | Cooldown 1 | Cooldown 0 | Cooldown |
| Brine Spit | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 1 | 1 | 3 from your water | 1d4 and 1 Fracture to an enemy | 1d6 | 1d8 | Damage |
| Shell Rise | Guard, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Self | Until your next turn, the next ally in your water an enemy attacks gains 1d6 Magic Barrier before the hit | 1d8 | 1d10 | Barrier |
| Wellspout | Restore, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | Every ally in your water restores 1d4 Barrier, up to max | 1d6 | 1d8 | Barrier |
| Hardwater | Buff, Bound | 2 | 1 | 1 / 2 / 3 | 3 | 2 | An ally in your water | Hardwater through its next turn: its Magic Barrier also soaks physical hits | Through 2 turns | Through 3 turns | Turns |
| Rinse | Restore, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | An ally in your water | Wash up to 2 Fracture or Armor Shred stacks off it, the larger pile first | Up to 3 | Up to 4 | Stacks |
| Tidal Focus | Buff, Bound | 1 | 1 | 1 / 2 / 3 | 3 | 1 | An ally in your water | Tidal Focus: its next spell has Advantage against a Wet I target (a Wet I target saves at Disadvantage) | Through 2 turns | Through 3 turns | Turns |
| Undertow Hold | Stack payoff, Bound | 2 | 2 | 1 / 2 / 3 | 2 | 2 | An enemy in your water | 1d6. Spends every Fracture: Held I at 1-2, Held II at 3 or more | 1d8 | 1d10 | Damage |
| Saturate | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Wet I at 1-2, Wet I for 2 turns at 3 or more. No water needed | 1d8 | 1d10 | Damage |
| Siphon | Restore | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Self | Through your next turn, your damage to a Wet I enemy restores that much Barrier to your nearest ally | Through 2 turns | Through 3 turns | Turns |

- **Held I / II** (`docs/backlog/statuses.md`): I: each tile it walks out of water costs it double; II: it can't leave the water on its next turn.
- **Hardwater** and **Tidal Focus** are the status backlog's good statuses.

## Reworked from the first picks

| First pick | Became | Why |
|---|---|---|
| Pre-emptive Shell | Shell Rise | Bound: only allies in your water |
| Wellspring, Cold Comfort | Wellspout | One Barrier restore for allies in your water |
| Sink | Grasping Tide | Pulls into the water instead of pushing |
| Rescue Current | Spout Lift | The same job, as a Bound skill |
| Brackish Spray | Brine Spit | The loader, as a Bound skill |
| Tide Lash | Grasping Tide | The owner's tentacle idea grew out of it |
| Bubble Dome | Cut | It channels too, and a caster holds one channel, so it clashed with the water |
| Ebb | Cut (owner) | |

## Bench

Riptide Slam, Undertow Drag, Geyser Burst (strong throw), Riptide Ride (caster teleport), Tether Tide, Splash Guard (a second Bound Instant), Mistline (makes smoke, the Windwalker's job), Seep, Brine, Overfill, Foresight Tide, Shared Waters, Burst Shell, Reclaim, Clean Water, Damp Cloak, Wave Break, Intercept Wave, Wash Away (Dispel), Waterlog, Slick Skin, Wet Edge, Flow Step.

## Open

- **Bound AP:** normal AP, or cheaper since the Tidecaller is locked into channeling; and whether Bound skills are capped at one a turn.
- **Origin:** a Bound skill starts only from the caster's own channeled water, not map water or another caster's.
- **Three batteries** (Tide Pool, Spring, Moat): check each gets used once tiered. Spring is the most flexible.
- **Bound skills when the channel breaks:** they can't be used until the Tidecaller channels again. A Stunned III Tidecaller loses its whole kit for a turn, which is its weakness.
