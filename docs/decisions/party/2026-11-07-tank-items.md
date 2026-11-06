# Tank items: decisions

Owner's list of 2026-11-07: ten tier 3 tank items, asked to be written into the spec and built. The design is `docs/inventory/item_design.md`, "Tank items". Rows marked **assumed** were chosen by Claude while building and are open to change. All numbers are starting values.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| The items | Anvil Plate, Challenger's Mark, Rampart Ledger, Spite Plate, Standfast Greaves, Guardian's Pledge, Grudgekeeper, Gatekeeper's Chain, Lodestone Aegis, Shieldwall Standard. Tier 3, total 400, two tier 2 parts each, category ARTIFACT | Owner's list; every part exists and every recipe adds up | `gear_sim` disagrees |
| Where the code lives | `scripts/battle/weapon_variants.gd`, with the weapon-variant items, using the same cards and group lines | Same three layers, same card code | The file gets too long to work in |
| Anvil Plate and opportunity attacks | **Assumed:** the core skips opportunity attacks | Its light-melee line says "and opportunity attacks get it" | |
| Challenger's Mark reach | **Assumed:** the core needs a melee weapon attack | Its ranged line says "works at range" | |
| Challenged | **Assumed:** a negative status lasting 2 of the enemy's turn starts, so it holds until its next turn ends (Sword's twist: one more). Cleanse removes it, Still blocks it | The game's statuses tick at the unit's turn start | |
| Challenged and the AI | **Assumed:** the enemy scores attacks on its Challenger at x1.5, and on anyone else at the Challenge's cut (x0.75 for 25%) | "The AI scores you higher as a target" | Challenged enemies still ignore the tank |
| Challenger's Axe twist | **Assumed:** with the condition met, it also Challenges one other enemy next to you | "Up to 2 enemies" | |
| Rampart twists | **Assumed:** "+1 stack when your condition is met" (Bow, Staff) is read when the stacks are spent, against that attack's target | A turn start has no target to read a condition against | |
| Spite Plate | **Assumed:** "once per enemy per turn" is once per that enemy's turn. The core skips opportunity attacks, from its light-melee line | | |
| Standfast Greaves | **Assumed:** Braced means "hasn't walked since its own turn began", so it holds through enemy turns and on its own turn until it walks | Same as "didn't walk this turn, until your next turn" for everything after the turn | |
| Twists when hit | **Assumed:** "your condition" on a being-hit item (Spite, Standfast, Lodestone) is the wearer's own condition against the attacker, read with its wielded weapon | The item needs a target to read the condition | |
| Guardian's Pledge | **Assumed:** the share is taken after the attacker's items and before the ally's. It is its own blow on the guardian, so the guardian's first-hit shield and pools apply. One guardian per blow | "Your share hits your armor first"; the owner's note that the first-hit rule softens the share | |
| Grudgekeeper | **Assumed:** counts the stacks a hit's damage added (`take_damage`), not stacks an item adds. The bonus works only on the wearer's own turn | "Until your turn ends" | |
| Gatekeeper's ranged line | **Assumed:** "walks within 2 tiles" is a step that arrives exactly 2 tiles away from farther out, using the wielded weapon, once a round | A Bow can't shoot next to it, so the 2-tile ring is the trigger | |
| Gatekeeper's Slowed | The game's Slowed (half the tiles per AP). **Assumed:** it lasts until the target's next turn start; heavy melee: through that turn | The status ticks at turn start | |
| Lodestone Aegis | **Assumed:** it fires when the skill is committed, so a charged cast restores Barrier at once. "Each round" is since the wearer's own turn began. The staff line's +2 lasts until the next spell | The commit is what the player sees | |
| Shieldwall Standard | **Assumed:** skills and spells only, not a staff's free basic spell. The condition twist reads the unit on the aimed tile | | |

## Open / deferred
- The AI plans around Challenged only. It doesn't plan around the other nine.
- Rivals' build lists don't buy them.
- `gear_sim` has not been run on them.
- None of this has been tried in `scenes/run/combat_preview.tscn`.
