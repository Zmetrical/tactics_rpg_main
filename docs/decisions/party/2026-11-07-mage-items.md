# Mage items: decisions

Owner's list of 2026-11-07: twelve tier 3 mage items, asked to be built. The design is `docs/inventory/item_design.md`, "Mage items". Rows marked **assumed** were chosen by Claude while building and are open to change. All numbers are starting values.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| The items | Overwound Spring, Spillway Cup, Smolderglass, Longshot Prism, Groundreader's Lens, Reprisal Veil, Quickwhisper Locket, Spectrum Prism, Concord Thurible, Shatterbell, Overflow Phial, Windstep Boots. Tier 3, category ARTIFACT, totals 350 to 400 as listed | Owner's list; every part exists, every recipe adds up, and each has a tier 2 part | `gear_sim` disagrees |
| Groups | Staff and light-melee lines only, as listed. Heavy melee and ranged get the core | The owner wrote only S and L | A heavy or ranged caster build wants a line |
| Missing items | Staffbinder Cord, Hexbrand Glove and Stillwater Pendant are named in "Pairs with" but don't exist, and the list skipped numbers 2 and 9. Their pairings are left out of the spec | Not given | The owner writes them |
| Overwound Spring | Owner chose a toggle on 2026-11-07: a WIND button beside TILE and UNIT while aiming a charged cast, and the K key. **Assumed:** it stays as set for the battle, and an enemy wearer winds up only with no hostile within 3 tiles | "You may add 3 ticks" | The toggle is easy to forget |
| Groundreader's Lens | Its listed cost is -1 Move, so the item has -1 Move, which the stats line left out. **Assumed:** "your school" on light melee is any school the unit has ranks in, or its staff's | | |
| Spillway Cup | **Assumed:** the spill is the caster's blow on the new unit, so it can drop that one too, but it never spills again. Its damage type is the skill's | | |
| Smolderglass | **Assumed:** Torment is a new item state on the target (not a status), shown in the Status row. A new Torment refreshes to 2 turns and keeps the bigger number | | |
| Longshot Prism twist | **Assumed:** "+1 skill range when your condition is met" is checked when you aim, against the unit on the aimed tile | Range has no target until you aim | |
| Reprisal Veil | A hit "fully absorbed" puts damage on the pool and none on HP | | |
| Quickwhisper Locket | **Assumed:** "your own turn" is when the battle's current unit is the wearer and it isn't reacting | | |
| Spectrum Prism | **Assumed:** a skill's school is its discipline. On light melee a weapon attack's school is its weapon family | | |
| Concord Thurible | **Assumed:** only skills that heal with dice, restore Armor or Barrier, or cleanse count (not Battle Hymn or Stone Skin). The bonus ends when the wearer's next turn starts, for both | | |
| Shatterbell | **Assumed:** on light melee only a Dagger's weapon attack from behind sets it off, at 2 stacks; other light weapons need a skill or spell | "A Dagger from behind needs only 2 stacks" | |
| Overflow Phial | Stacks to 3 (+9). The Rupture's wider radius counts whenever the wearer falls with this item | | |
| Windstep Boots | **Assumed:** the free tiles come off the walk's price when you click, once a turn. The board's walkable shading still shows the full price, and the free tiles don't let you reach farther than your AP would | The walk preview reads the plain price | Players find the shading wrong |

## Open / deferred
- The AI doesn't plan around these items, and rivals don't buy them.
- `gear_sim` has not been run, and none of this has been tried in `scenes/run/combat_preview.tscn`.
- Windstep Boots in the walk preview.
