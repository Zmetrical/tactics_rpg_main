# Backlog: Thornweaver skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_thornweaver.txt`, cut to the best 20. **Built 2026-11-12** to the tiered proposal below (`docs/decisions/combat/2026-11-12-thornweaver-skills.md`). Thorn Lash, Vine Snare and Thorn Flick are cut; Thorn Touch (Mor) stays. The game's skills are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Thornweaver: the catcher. It roots one enemy in vines and holds it for the party, with brambles and thorns. Unlike the Earthshaper, it grabs the unit itself.

## Rework (owner, 2026-11-15): the catcher, with Seeds, Sap and swallowing

**Built 2026-11-15** to the proposal below, which the owner approved (`docs/decisions/combat/2026-11-15-verdant-rework.md`). The owner replaced the kit on 2026-11-15. The owner gave the numbers of the full rows; the numbers of the one-line ideas and the readings are Claude's proposal, for the owner's check.

**Identity (owner):** the catcher. Mid range (4-5), small and linear areas (a 2x2 patch, a 4-tile line), tiles plus grabbing the unit, cooldowns 2-3, friendly fire (brambles and bursts catch both sides), delayed ticks (6-10), WIS magic with small damage and strong control. The Earthshaper owns first-enemy hits and the Tidecaller linear areas, so most of its skills work on tiles or grab the unit; Spore Burst is the one exception.

**Owner's answers of 2026-11-15:** the one-line ideas that read as variants become rules of their parent (Vine Reel in Reaching Vine, Double Leash in Leash, Acid Pitcher in Pitcher Bloom); Mass Sprout, Rescue Vine, Bramble Bloom, Overgrowth and Parasite Seed are skills of their own. Thorn Touch, Mor's personal skill, is replaced. The War Priest uses Grasping Roots in place of Snag.

**Kept, unchanged:** Hedge Line, Bramble Patch, Grasping Roots, Creeping Vines, Vine Lasso, Lash Back, Snare, Disarm, Vine Link, and Thorn Burst, which Mirror Thorn names. **Cut:** Barbed Hold, Pull Together, Grapple, Briar Ward, Hold for the Party, Snag, Barbs, Thorn Harvest (Harvest replaces it), Strangling Growth, Untangle and Thorn Touch.

### Words used below

- **A Seed** (Sow Seed): a 1 HP object on a free tile, 30 ticks; anyone can walk over it; at most 3 of yours.
- **Sap** (Sap Blob): a blob left on a unit's tile that bursts later.
- **Swallowed** (Pitcher Bloom): off the board, in the pitcher; it takes damage and loses its turns until spat out.

### New skills, the full list

The owner's numbers where the owner gave them. Magic, WIS, a DEX save unless noted. A tier raises one number, +1 Energy a tier.

| Skill | Category | Rank | AP | Energy | Cooldown | Range | Base | Tiers raise |
|---|---|---|---|---|---|---|---|---|
| Pitcher Bloom | Grab | 2 | 2 | 2 / 3 / 4 | 4 | 1 | Swallow an adjacent Restrained I enemy (spending it): it leaves the board, takes 1d4 at each of its turns and loses them, +1 for each Fracture it carried when swallowed (Acid Pitcher). Use again (1 AP) to spit it onto a free tile within 3. A boss is spat out after 1 turn | Spit range 3 / 4 / 5 |
| Leash | Stack payoff, Denial | 2 | 1 | 1 / 2 / 3 | 2 | 3 | Link to an enemy within 3. At the end of its next turn, if it is still within 3, the tether snaps and spends every Fracture: Snared I at 1-2, II at 3-4, III at 5. If it walks out, nothing. Two Leashes on one enemy (yours or an ally Thornweaver's) snap together for Snared III (Double Leash) | Link range 3 / 4 / 5 |
| Mirror Thorn | Buff | 2 | 1 | 1 / 2 / 3 | 2 | 4 | Link to an ally until your next turn: your next Hedge Line, Thorn Burst or Bramble Patch also lands from that ally's tile, same offset and direction, at half damage, for 1 AP more | Link range 4 / 5 / 6 |
| Sow Seed | Seed | 1 | 1 | 0 / 1 / 2 | 1 | 4 | A Seed on a free tile, 30 ticks, at most 3 | Ticks 30 / 40 / 50 |
| Sprout | Seed, Instant | 2 | 1 | 1 / 2 / 3 | 2 | 3 | When an enemy takes damage from you, or is pushed or pulled, each of your Seeds within 3 of it blooms and beams 1d4 at it 2 ticks later, no roll; the Seeds wither | Damage 1d4 / 1d6 / 1d8 |
| Mass Sprout | Seed | 1 | 1 | 1 / 2 / 3 | 1 | Your Seeds | Every Seed of yours blooms at once: 2 to every enemy within 1 of it, no roll; the Seeds wither | Damage 2 / 3 / 4 |
| Taproot | Tick, Displacement | 2 | 2 | 1 / 2 / 3 | 2 | 4 | Mark an enemy's tile, a circle of radius 2, 8 ticks. When the time ends, or the moment it steps outside, it is yanked back to the mark and takes 1d6 | Damage 1d6 / 1d8 / 1d10 |
| Sap Blob | Spell, Tick | 2 | 2 | 1 / 2 / 3 | 2 | 3 | 1d4 to a unit. Sap stays on its tile and bursts at +6 ticks: 1d8 to every unit within 1, allies too; each enemy hit has its walk end. If you step on the Sap first, it bursts at once, this cooldown resets, and you restore 1d4 HP if it hit an enemy | Burst 1d8 / 1d10 / 1d12 |
| Reaching Vine | Spell, Line | 2 | 2 | 1 / 2 / 3 | 2 | A line of 4 | 1d6 to each enemy on it; their walks end. If it crosses your Sap, you charge to the Sap along it, dragging the enemies on it with you. If not, you are reeled to the tile beside the farthest enemy it hit (Vine Reel) | Damage 1d6 / 1d8 / 1d10 |
| Spore Burst | Spell | 1 | 2 | 1 / 2 / 3 | 2 | A line, 5 | Flies down a line and bursts on the first unit: 1d6 to it and every unit next to it, allies too. Enemies hit have their walks end; it clears smoke and Obscured I from them | Damage 1d6 / 1d8 / 1d10 |
| Rescue Vine | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 5 | An ally is pulled 3 tiles toward you, with no opportunity attacks | Tiles 3 / 4 / 5 |
| Bramble Bloom | Bound | 1 | 1 | 1 / 2 / 3 | 2 | Your brambles | A tile of your brambles flowers for the rest of the channel: a unit that ends its turn on it takes 1d4, both sides | Damage 1d4 / 1d6 / 1d8 |
| Overgrowth | Bound | 2 | 1 | 1 / 2 / 3 | 2 | Your brambles | All your brambles spread 1 tile in every direction, onto open tiles | Spread 1 / 1 / 2, and the new tiles last 10 / 20 / 20 ticks more |
| Parasite Seed | Spell | 2 | 1 | 1 / 2 / 3 | 2 | 4 | Attach a Seed to an enemy until the end of its next turn: the first time it takes damage, the Seed blooms for 1d6 more, no roll | Damage 1d6 / 1d8 / 1d10 |
| Burrow Step | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | 6 | Swap places with one of your Seeds, with no opportunity attacks | Range 6 / 8 / 10 |
| Harvest | Bound | 2 | 2 | 1 / 2 / 3 | 4 | A line of 4 | Every bramble tile and Seed of yours on the line is used up: each deals 1d6 to the units next to it; your Bound cooldowns reset | Damage 1d6 / 1d8 / 1d10 |

**Mor's personal skill: Seed Spit** (replaces Thorn Touch): 1d4 to a unit within 5, and a Seed drops on the nearest free tile beside it (one of your 3).

### Claude's readings, for the check

- **Swallowed units** keep their place in the turn order but lose each turn, and take the pitcher's damage then. Nothing can target them. If the Thornweaver falls, the pitcher spits them out on the nearest free tile.
- **Seeds** are objects, not ground: anything can walk over them, a hit on the tile breaks them.
- **Mirror Thorn's echo** lands from the ally's tile with the same offset from it as from you, before the original's channel starts.
- **Reaching Vine's line** runs straight from you toward the aim.

## Before the rework

**How it plays:** it channels brambles (a surface that gives Restrained I to units standing in it, both sides), pulls enemies into them, and grabs and strikes from them with Bound skills. Its payoffs hold one enemy harder (Snared), take its weapon away (Disarm), or tie two together (Vine Link). Fire burns through brambles: the Pyromancer, on either side, is its weakness.

20 ideas, the full list.

| Skill | Tags | Effect |
|---|---|---|
| Bramble Patch | Ground | Channel brambles on a 2x2. Units standing in them are Restrained I, both sides |
| Hedge Line | Ground | Channel a 4-tile line of brambles. A unit that walks into it ends its move there |
| Grasping Roots | Displacement, Bound | Vines from your brambles grab a unit within 2 of them and pull it 1 tile into them |
| Thorn Burst | Spell, Bound | A tile of your brambles bursts: units on it and next to it are hit |
| Creeping Vines | Ground, Bound | Your brambles grow 1 tile toward an enemy within 3 |
| Barbed Hold | Spell, Bound, Instant | When an enemy standing in your brambles tries to leave, it takes 1d4 and its move ends |
| Vine Lasso | Displacement | Pull an enemy up to 2 tiles toward the nearest of your brambles |
| Pull Together | Displacement | Two enemies within 3 of each other are pulled 1 tile toward each other |
| Grapple | Guard | Hold an enemy next to you: until your next turn neither of you can walk, and it can attack only you |
| Briar Ward | Buff | An ally walks through brambles freely and isn't Restrained by them, through its next turn |
| Hold for the Party | Buff | Until your next turn, allies' hits on a Restrained I enemy are one damage step up |
| Snag | Spell | Small damage, one step up against a Restrained I target |
| Barbs | Spell | Thorns that build Armor Shred instead of Fracture, so the party's physical payoffs can spend them |
| Thorn Harvest | Spell | Every unit standing in your brambles is hit, and those brambles are gone |
| Lash Back | Spell, Instant | When an enemy hits an ally next to your brambles, a vine lashes it |
| Strangling Growth | Tempo | A Restrained I enemy's next turn comes 5 ticks later |
| Untangle | Restore | Free an ally from Restrained I, Snared or Tangled |
| Snare | Stack payoff | Spends Fracture: 1-2 stacks Snared I, 3-4 Snared II, 5 Snared III |
| Disarm | Stack payoff | Spends Fracture: 1-2 stacks Disarmed I, 3 or more Disarmed II |
| Vine Link | Stack payoff | Spends Fracture: 1-2 stacks Tangled I, 3 or more Tangled II, tied to the nearest other enemy |

## Tiered proposal (Claude, 2026-11-12, for the owner's check)

Ranks, costs, cooldowns and tiers for the 20 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a bad status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). Bound skills work from the Thornweaver's own brambles, at normal AP. Magic: WIS. Cooldowns sit at 2 where they can, so the catalog's 2.3 average holds.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Bramble Patch | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel brambles on a 2x2 for 20 ticks. Units standing in them are Restrained I, both sides | 30 ticks | 40 ticks | Duration |
| Hedge Line | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | Channel a 4-tile line of brambles for 20 ticks. A unit that walks into it ends its move there | 30 ticks | 40 ticks | Duration |
| Grasping Roots | Displacement, Bound | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Within 2 of your brambles | Pull a unit 1 tile into your brambles | Within 3 | Within 4 | Range |
| Thorn Burst | Spell, Bound | 2 | 2 | 1 / 2 / 3 | 2 | 2 | A tile of your brambles | 1d8 to units on it and next to it, allies too | 1d10 | 1d12 | Damage |
| Creeping Vines | Ground, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Your brambles | Your brambles grow 1 tile toward an enemy within 3 | 2 tiles | 3 tiles | Tiles |
| Barbed Hold | Spell, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Your brambles | Until your next turn, when an enemy in your brambles tries to leave, it takes 1d4 and its move ends | 1d6 | 1d8 | Damage |
| Vine Lasso | Displacement | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | Pull an enemy up to 2 tiles toward the nearest of your brambles | 3 tiles | 4 tiles | Tiles |
| Pull Together | Displacement | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 4 | Two enemies within 3 of each other are pulled 1 tile toward each other | Within 4 | Within 5 | Range between them |
| Grapple | Guard | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 1 | Hold an enemy next to you: until your next turn neither of you can walk, and it can attack only you | Also its next hit on you is one die step down | Two steps down | Steps |
| Briar Ward | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally walks through brambles freely and isn't Restrained by them, through its next turn | Through 2 turns | Through 3 turns | Turns |
| Hold for the Party | Buff | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Self | Until your next turn, allies' hits on a Restrained I enemy are one die step up | Two steps | Three steps | Steps |
| Snag | Spell | 1 | 2 | 0 / 1 / 2 | 1 | 1 | 4 | 1d4, one die step up against a Restrained I target; its Base earns a pip | 1d6 | 1d8 | Damage |
| Barbs | Spell | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | 1d4 and 1 Armor Shred (not Fracture) | 2 Armor Shred | 3 Armor Shred | Stacks |
| Thorn Harvest | Spell | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Your brambles | 1d8 to every unit standing in your brambles; those brambles are gone | 1d10 | 1d12 | Damage |
| Lash Back | Spell, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Your brambles | When an enemy hits an ally next to your brambles, a vine lashes it for 1d6 | 1d8 | 1d10 | Damage |
| Strangling Growth | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | A Restrained I enemy's next turn comes 5 ticks later (within the 10-tick limit) | 7 ticks | 10 ticks | Ticks |
| Untangle | Restore | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | Free an ally from Restrained, Snared and Tangled | Within 5 | Within 6 | Range |
| Snare | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Snared I at 1-2, II at 3-4, III at 5 | 1d8 | 1d10 | Damage |
| Disarm | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Disarmed I at 1-2, II at 3 or more | 1d8 | 1d10 | Damage |
| Vine Link | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | 5 | 1d6. Spends every Fracture: Tangled I at 1-2, II at 3 or more, tied to the nearest other enemy | 1d8 | 1d10 | Damage |

- **The open points:** Bramble Patch catches allies too; Briar Ward and Untangle are the answer. Grapple holds both units, which sets it apart from Challenged III; its tiers soften the held enemy's hit on the Thornweaver. Barbs builds Armor Shred from a spell, as an exception, so the party's physical payoffs can spend it. Strangling Growth needs a Restrained I target and shares the 10-tick limit (a delay this time).
- **Statuses** (`docs/backlog/statuses.md`): Snared I / II / III, Disarmed I / II, Tangled I / II, Briar Ward, and the bramble surface as channeled ground.
- **The old skills:** Thorn Lash and Vine Snare would be cut (the War Priest casts them: it would take Snag and Bramble Patch). Thorn Flick stays as a hybrid Instant; Thorn Touch is Mor's own.

## Bench

Thorn Armor, Vine Bridge, Vine Swing, Bramble Walk, Root Network (your bramble patches count as one for Bound skills), Takeroot (+2 AC and unmovable in brambles), Prey Mark, Long Reach Vines, Trip (an enemy in brambles turns to face away), Seed Pod, Briar Cage, Overgrowth, Constrict.

## Open

- **Bramble Patch gives Restrained I** to anyone in it, allies too. Briar Ward is the answer; check it is enough.
- **Grapple** forces an enemy to attack only you, close to the Sentinel's Challenged III. Grapple holds both units in place; keep it if that difference shows in play.
- **Three payoffs** (Snare, Disarm, Vine Link). That fits a catcher; cut one if the set runs long.
- **Barbs builds Armor Shred** from a spell. The game has magic build Fracture; this is an exception to decide.
- **Strangling Growth** delays an enemy at no stack cost, but only a Restrained one. Check it against the turn-order ceilings.
