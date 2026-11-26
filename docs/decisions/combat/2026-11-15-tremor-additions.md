# Tremor additions: decisions

The owner added three Earthshaper skills (Stone Storm, Slab Ride, Upthrust) and three Quakebreaker skills (Fault Field, Thump, Drag Fault) on 2026-11-15, with their numbers. Built the same day. The numbers are the owner's; the rest are Claude's readings of the owner's text and calls made while building, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | As given: ranks, AP, Energy, cooldowns, dice and tiers | | Playtests |
| Engine | Stone Storm, Upthrust, Thump and Drag Fault are Tremor tick sequences (`Battle._tremor_stages`). Slab Ride is a board object of kind `ride`. Fault Field is a channeled ground, `fault` | The pieces Tremor already has | |
| "Within 1 of you" | The 4 tiles beside you, as every range in the game counts | | |
| Stone Storm | A channel: using another skill lets it go, walking keeps it, and each whirl hits round where you stand when it lands. Still lasts as long as the channel | "Channel 10 ticks" | |
| Slab Ride's path | 3 tiles out the way of the aim, then back to where you started; it turns back early at the map's edge | | |
| Slab Ride's rider | Moves with the slab onto free tiles; over a wall, stone or a unit it stays on its last free tile until the slab reaches a free one. Stepping off needs the slab's tile to be free | Two units can't share a tile | The view shows the rider on the slab |
| Slab Ride, can't act | Only Slab Ride (to step off) and Upthrust can be used while riding; walking is refused | The owner's Upthrust text uses it while riding | |
| Upthrust riding | Lands on the plus around the slab's tile when cast, at +2. The rider isn't hit by it | | |
| Upthrust's throw | Each unit beside the centre slides 1 tile straight out, stopping at anything in the way | | |
| Fault Field's area | Every tile within 3 of you (25 tiles), fixed where cast. It leaves stone standing | | |
| Fault Field's Armor | Restores up to 1d6 of the Armor you have lost (Weakened and the like), never above your own | "Restore" | The owner meant a buff |
| Anchored | No push or pull moves you (`Battle._slide`, Whirl) while the channel lasts | | |
| Walk stop | An enemy's walk ends on the step that crosses the field's edge, in or out | "The first time" in one walk | |
| Unbreakable | Stunned and Silenced don't end Fault Field; death does. Using a skill that isn't Bound still lets it go, like every channel | The owner names Stunned III and Silenced III | |
| Thump, Drag Fault | Bound: aimed at a tile of your Fault Field, they keep it. They don't count as waves for the wave Instants | | They should |
| Drag Fault's crack | The aimed tile and the next 2 the way of the second click | | |
