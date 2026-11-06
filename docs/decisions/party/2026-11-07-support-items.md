# Support items: decisions

Owner's list of 2026-11-07, pasted after the mage items and built the same day. The design is `docs/inventory/item_design.md`, "Support items". Rows marked **assumed** were chosen by Claude while building and are open to change. All numbers are starting values.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| The items | Opener's Gauntlet, Sandglass Rivet, Wide Chalice, Drover's Crook, Watchman's Lantern, Hunting Horn, Spite Pennant, Oathbond Cord, Courier's Satchel. Tier 3, 400 each, category ARTIFACT | Owner's list; every part exists and every recipe adds up | `gear_sim` disagrees |
| Missing items | Quartermaster's Tag, Martyr's Coil and Shieldwall Brooch are named in "Pairs with" but don't exist. Their pairings are left out | Not given | The owner writes them |
| Opener's Gauntlet | **Assumed:** any ally attack on a Set target spends one use, hit or miss. The wearer's own attacks don't use it | "The first ally attack" | |
| Sandglass Rivet heavy line | **Assumed:** the target loses 2 and every other enemy hit loses 1. SPD never drops below 1 | | |
| Drover's Crook | **Assumed:** it steps along the longer axis toward the attacker, a free tile at a time, and a Braced unit can't be pulled | | |
| Watchman's Lantern | "Once per round per unit" resets at that unit's own turn start | Same as the first-hit rule | |
| Hunting Horn | **Assumed:** every landed hit from the wearer's side counts, the wearer's own included (light melee: as 2). Only allies get the bonus. A new first hit moves the Hunt to the new enemy | "Hits already landed on it" | |
| Spite Pennant | **Assumed:** "next weapon attack this turn" can't happen on the enemy's turn, so it lasts until the unit's next weapon attack or the end of its next turn. Tier 2 and 3 statuses from spent stacks count. The group line is the wearer's weapon | | |
| Oathbond Cord | **Assumed:** Guardian's Pledge comes first when both cover the same ally; one share per hit | Two redirects on one hit would stack oddly | |
| Courier's Satchel | It adds to the existing Rally (+AP at the next turn start) | "It already exists as item state" | |
| Not built | Opener's Mace twist (Set the unit it bumps) and Sandglass's Mace twist: a bump has no unit to read. Wide Chalice's Mace bump and its staff line (ground fire and lightning sparing allies): the ground doesn't know who made it. Drover's Dagger and Crossbow twists, and the heavy line's push-or-pull choice. Courier's staff line (pass a borrowed pip once) | Each needs a new system | The owner wants one of them |

## Open / deferred
- The AI doesn't plan around these items, and rivals don't buy them.
- `gear_sim` has not been run, and none of this has been tried in `scenes/run/combat_preview.tscn`.
