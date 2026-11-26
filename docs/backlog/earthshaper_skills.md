# Backlog: Earthshaper skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_earthshaper.txt`, cut to the best 20. **Built 2026-11-12** to the tiered proposal below (`docs/decisions/combat/2026-11-12-earthshaper-skills.md`). Stone Skin is cut; Stone Fist (Garth) and Mudslide stay. The game's skills are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Earthshaper: terrain and disengage. It raises stone to block paths and give high ground, and hardens allies. Unlike the Quakebreaker, it builds the ground.

**How it plays:** it channels stone (a pillar, a wall, a raised patch) and acts from it with Bound skills: spikes, slides, steps and slabs. Height is its main tool: it lifts allies onto high ground and drops enemies off it. It hardens allies with Physical Armor and stone forms, not Magic Barrier, which is the Tidecaller's.

20 ideas, the full list.

| Skill | Tags | Effect |
|---|---|---|
| Stone Pillar | Ground | Channel a 1-tile pillar within 4: nothing walks or sees through it. A unit standing on it counts as one height higher |
| Earthen Wall | Ground | Channel a 3-tile wall: nothing walks or sees through it |
| Raise Ground | Ground | Channel a 2x2 one height level higher than it was |
| Overhang | Ground | Channel a stone roof over a 2x2: ranged attacks into it have Disadvantage. Both sides |
| Spike Up | Spell, Bound | A spike juts from your stone, hitting a unit next to it |
| Rockslide | Displacement, Bound | Every unit on your raised ground is pushed 1 tile off it, in the direction you choose |
| Stone Step | Mobility, Bound | Move to any tile of your stone or next to it |
| Shield Slab | Guard, Bound, Instant | When an ally next to your stone is targeted by a ranged attack, a slab rises: the attack has Disadvantage |
| Shrapnel | Spell | Break part of your stone: units next to the broken tiles are hit by shards |
| Boulder | Spell, Charged | A boulder rolls down a line 4 ticks later and hits the first unit it meets, pushing it 1 tile |
| Collapse | Spell | The tile under an enemy drops one height level, taking away its high ground |
| Pebble Shot | Spell | Small damage. It earns Energy for the Earthshaper's other skills |
| Earthen Lift | Displacement | Lift an ally onto an adjacent tile one height higher |
| Rift | Displacement | Every unit within 1 tile of a chosen line is pushed 1 tile away from it. Splits a fight in two |
| Ironhide | Buff | An ally gets +2 AC, through its next turn |
| Granite Guard | Restore | An ally restores 1d6 Physical Armor |
| Earth Mantle | Buff | An ally's Physical Armor can go 50% over its max until its next turn ends |
| Stoneform | Guard | An ally takes half damage until its next turn, but can't walk on that turn |
| Petrify | Stack payoff | Spends Fracture: 1-2 stacks Petrified I, 3-4 Petrified II, 5 Petrified III |
| Sink | Stack payoff | Spends Fracture: 1-2 stacks Sunk I, 3 or more Sunk II |

**The Tremor school (owner, 2026-11-12):** mid range, heavy cooldowns, friendly fire and tick sequences. A magic class (WIS) whose damage is physical: Physical Armor takes it, but its hits build Fracture, not Armor Shred. A tick-sequence hit is telegraphed and lands with no roll: step out of it to dodge. Tremor cooldowns sit at 3 to 4 and are exempt from the catalog's 2.0 average (they keep their own, about 3).

## Additions (owner, 2026-11-15)

**Built 2026-11-15:** Stone Storm, Slab Ride and Upthrust, to the owner's numbers (`docs/decisions/combat/2026-11-15-tremor-additions.md`, `docs/combat/skill_list.md`). Full list of this batch.

## Rework (owner, 2026-11-12): the skills that replace the list above

**The Earthshaper:** mid range, small areas, the first enemy hit. It builds stone and rubble and moves them. The owner's list is the full list; the numbers are Claude's proposal, for the owner's check. A tier raises one number (+1 Energy a tier).

| Skill | Tags | Rank | AP | Energy | Cooldown | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|
| Pebble Shot | Spell | 1 | 2 | 0 / 1 / 2 | 2 | 5 | 1d4 to one unit; its Base earns a pip of Energy | 1d6 | 1d8 | Damage |
| Rock Fall | Spell, Tick | 1 | 2 | 1 / 2 / 3 | 3 | 5 | 5 ticks later, a rock hits every unit within 1 of a tile (3x3), allies too: 2d6 | 2d8 | 2d10 | Damage |
| Stone Stomp | Spell | 1 | 2 | 1 / 2 / 3 | 3 | 4 | 1d8 to a 1x3 row across you, centred on the tile; leaves rubble | 1d10 | 1d12 | Damage |
| Fault Spike | Spell | 1 | 2 | 1 / 2 / 3 | 3 | 5 | 1d10 to a unit standing on rubble | 1d12 | 2d8 | Damage |
| Crag Toss | Spell | 1 | 2 | 1 / 2 / 3 | 3 | 5 | 1d8 to every unit within 1 of a tile; if it hits only one, +1d4 | +1d6 | +1d8 | Bonus |
| Boulder | Spell, Tick | 2 | 2 | 2 / 3 / 4 | 4 | Beside you | A boulder rolls 3 tiles each Pulse in a line, up to 9. It explodes on hitting a unit, a wall or stone, or when you use Boulder again: 1d6 + 1 per tile rolled, radius 0 under 3 tiles, 1 under 6, 2 from 6. Its cooldown starts when it explodes | 2d6 + 1 per tile | 3d6 + 1 per tile | Damage |
| Rock Barrage | Spell, Tick | 2 | 2 | 2 / 3 / 4 | 4 | 5 | 4 rocks, 2 ticks apart, each 1d6 within 1 of a tile. The 2x2 under you becomes Worked Ground for good; you can't cast it standing on Worked Ground | 1d8 | 1d10 | Damage |
| Countdown Cairns | Spell, Tick | 2 | 2 | 2 / 3 / 4 | 4 | 5 | 3 cairns in a line, 2 tiles apart, from the tile in the direction you pick. They fire in that order at +3, +6 and +9 ticks: 1d8 within 1 of each | 1d10 | 1d12 | Damage |
| Millrace | Spell, Tick | 2 | 2 | 2 / 3 / 4 | 4 | 5 | A disc rolls round the 8 tiles 2 from a tile, one tile every 2 ticks for 12 ticks: 1d8 to the unit on its tile. The centre is safe | 1d10 | 1d12 | Damage |
| Rolling Slab | Spell, Tick | 1 | 2 | 1 / 2 / 3 | 3 | Beside you | A slab moves 1 tile every 3 ticks for 5 tiles in a line: 1d8 to each unit in its way | 1d10 | 1d12 | Damage |
| Ripple Spike | Spell, Tick | 1 | 2 | 1 / 2 / 3 | 3 | 5 | +3 ticks: 2d6 on the tile. +6 ticks: 1d8 on the ring around it | 2d8 / 1d10 | 2d10 / 1d12 | Damage |
| Raise Ground | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 4 | Channel a 2x2 one height level higher, 20 ticks | 30 ticks | 40 ticks | Duration |
| Stone Wall | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 4 | Channel a 2-tile wall: nothing walks or sees through it, 20 ticks | 30 ticks | 40 ticks | Duration |
| Shove | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 4 | Channel a 1x2 across you that shoves 2 tiles away from you every unit on it now, entering it, or starting its turn on it, 20 ticks | 30 ticks | 40 ticks | Duration |
| Rockslide | Bound | 1 | 1 | 1 / 2 / 3 | 3 | Your stone | A tile of your stone moves 1 tile toward the side you aim at, pushing a unit there 1 tile | 2 tiles | 3 tiles | Tiles |
| Earthen Wall | Bound, Tick | 2 | 1 | 1 / 2 / 3 | 3 | Your stone | Your wall moves 1 tile every 3 ticks the way you pick, up to 3 times, pushing units it meets 1 tile | 1d4 to each pushed | 1d6 to each | Damage |
| Shrapnel | Bound | 2 | 2 | 1 / 2 / 3 | 3 | Your stone | Break a tile of your stone: 1d8 to every unit next to it, allies too | 1d10 | 1d12 | Damage |
| Push-Pull Wall | Bound | 2 | 2 | 1 / 2 / 3 | 3 | Stone 1-6 from you | Break that stone: from 1-3 away it flies away from you (push), from 4-6 away it flies toward you (pull), and hits the first enemy on the line for 1d10 | 1d12 | 2d8 | Damage |
| Seesaw | Bound, Tick | 2 | 1 | 1 / 2 / 3 | 4 | 5 | A second stone rises on the tile; it and your stone move 1 tile toward each other every 3 ticks until they meet: 1d8 to a unit caught between | 1d10 | 1d12 | Damage |
| Granite Guard | Restore | 1 | 1 | 1 / 2 / 3 | 3 | 4 | An ally restores 1d6 Physical Armor | 1d8 | 1d10 | Armor |
| Earth Mantle | Buff | 2 | 1 | 1 / 2 / 3 | 3 | 4 | Through its next turn, an ally's Physical Armor can go 50% over its max, and it restores 1d4 now | 1d6 | 1d8 | Armor |
| Stoneform | Guard | 2 | 1 | 1 / 2 / 3 | 4 | 4 | An ally takes half damage until its next turn, but can't walk on that turn | Within 5 | Within 6 | Range |
| Ironhide | Buff | 1 | 1 | 1 / 2 / 3 | 3 | 4 | An ally gets +2 AC through its next turn | 2 turns | 3 turns | Turns |
| Petrify | Stack payoff | 1 | 2 | 1 / 2 / 3 | 3 | 5 | 1d6. Spends every Fracture: Petrified I at 1-2, II at 3-4, III at 5 | 1d8 | 1d10 | Damage |
| Sink | Stack payoff | 2 | 2 | 1 / 2 / 3 | 3 | 5 | 1d6. Spends every Fracture: Sunk I at 1-2, Sunk II at 3 or more | 1d8 | 1d10 | Damage |

- **Stone:** Stone Wall's tiles are the Earthshaper's stone (a "pillar" in Rockslide's words). Bound skills start from its stone or raised ground.
- **Cut:** every Earthshaper skill not on this list (Stone Pillar, Overhang, Spike Up, Stone Step, Shield Slab, the old Boulder, Collapse, Earthen Lift, Rift). Stone Fist (Garth's own) and Mudslide (a hybrid) are not Earthshaper kit skills and stay unless the owner says otherwise.

## Tiered proposal (Claude, 2026-11-12): superseded by the rework above

Ranks, costs, cooldowns and tiers for the 20 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a bad status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). Bound skills work from the Earthshaper's own stone (pillar, wall, raised ground, overhang), at normal AP. Magic: WIS. Cooldowns sit at 2 where they can, so the catalog's 2.3 average holds.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Stone Pillar | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel a 1-tile pillar for 20 ticks: nothing walks or sees through it. A unit put on it (Stone Step) counts as one height higher | 30 ticks | 40 ticks | Duration |
| Earthen Wall | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | Channel a 3-tile wall for 20 ticks: nothing walks or sees through it | 30 ticks | 40 ticks | Duration |
| Raise Ground | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel a 2x2 one height level higher, for 20 ticks | 30 ticks | 40 ticks | Duration |
| Overhang | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | Channel a stone roof over a 2x2 for 20 ticks: ranged attacks at units under it have Disadvantage, both sides | 30 ticks | 40 ticks | Duration |
| Spike Up | Spell, Bound | 1 | 2 | 1 / 2 / 3 | 2 | 1 | Next to your stone | A spike hits a unit next to your stone for 1d8 | 1d10 | 1d12 | Damage |
| Rockslide | Displacement, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Your raised ground | Every unit on your raised ground slides 1 tile off it, the way you choose | 2 tiles | 3 tiles | Tiles |
| Stone Step | Mobility, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | Move to a free tile of your stone or next to it, with no opportunity attacks | Within 6 | Within 8 | Range |
| Shield Slab | Guard, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Your stone | Until your next turn, the next ranged attack at an ally next to your stone has Disadvantage | The next 2 | The next 3 | Attacks |
| Shrapnel | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | 2 | A tile of your stone | Break it: 1d8 to every unit next to it, allies too | 1d10 | 1d12 | Damage |
| Boulder | Spell, Charged | 1 | 2 | 1 / 2 / 3 | 2 | 1 | A line of 6 | Lands 4 ticks later: rolls down the line and hits the first unit for 2d6, pushing it 1 tile | 2d8 | 2d10 | Damage |
| Collapse | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6, and the tile under the enemy sinks one level for 20 ticks | 1d8 | 1d10 | Damage |
| Pebble Shot | Spell | 1 | 2 | 0 / 1 / 2 | 1 | 1 | 5 | 1d4; its Base earns a pip of Energy like a weapon strike | 1d6 | 1d8 | Damage |
| Earthen Lift | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 3 | An ally steps onto a free tile next to it, which rises one level for 20 ticks | Within 4 | Within 5 | Range |
| Rift | Displacement | 2 | 2 | 1 / 2 / 3 | 3 | 2 | A line of 4 from you | Every unit within 1 tile of the line is pushed 1 tile away from it | 2 tiles | 3 tiles | Tiles |
| Ironhide | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally gets +2 AC, through its next turn | Through 2 turns | Through 3 turns | Turns |
| Granite Guard | Restore | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally restores 1d6 Physical Armor | 1d8 | 1d10 | Armor |
| Earth Mantle | Buff | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | An ally's Physical Armor can go 50% over its max, and it restores 1d4, through its next turn | 1d6 | 1d8 | Armor |
| Stoneform | Guard | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | An ally takes half damage until its next turn, but can't walk on that turn | Within 5 | Within 6 | Range |
| Petrify | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Petrified I at 1-2, II at 3-4, III at 5 | 1d8 | 1d10 | Damage |
| Sink | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Sunk I at 1-2, Sunk II at 3 or more | 1d8 | 1d10 | Damage |

- **The open points:** Overhang uses the screen the Windwalker's Wind Wall already has (ranged attacks through it have Disadvantage), so it is cover only in that sense. Stone blocks sight through the same hook Fogbank uses. Raised ground and Collapse change height through a surface, as Thermal does, not the map: the map's height comes back when the channel ends. Granite Guard refills Armor; Earth Mantle lets it go over the max. Stoneform keeps the turn (Encase takes it).
- **Statuses** (`docs/backlog/statuses.md`): Petrified I / II / III, Sunk I / II, Ironhide, Earth Mantle, Stoneform, and stone as channeled ground.
- **The old skills:** Stone Skin would be cut (Ironhide and Stoneform cover it). Stone Fist (Garth's) and Mudslide (a hybrid) stay.

## Bench

Trench, Rubble Field (walking costs 1 more AP, both sides; close to the Tidecaller's Undertow), Stone Ring (around an ally), Bunker (around yourself), Pillar Push, Fortify (Armor for allies next to your stone; close to Granite Guard), Bedrock, Mountain Stance, Settle, Crumble (close to Pierced), Weighed Down (close to Heavy), Tremor Step, Landslide Shield, Stone Echo, Sink Ground (lower a 2x2).

## Open

- **Overhang adds cover**, which the game doesn't have today (`docs/combat/status_design.md` notes "the game has no cover"). It needs the owner's yes.
- **Stone Pillar and Earthen Wall block sight.** The game has no line-of-sight blocking for ranged attacks yet; decide whether stone blocks it.
- **Raise Ground and Collapse** change a tile's height while the channel lasts. Height today is the map's; it would need to change mid-fight.
- **Granite Guard and Earth Mantle** both feed Physical Armor; one refills, one goes over the max. Keep both only if both get used.
- **Stoneform** is close to the Frostbinder's Encase (no damage, loses its turn). Stoneform is softer: half damage, and only walking is lost.
