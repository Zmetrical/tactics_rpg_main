# Itemization: decisions

Owner answers of 2026-11-05: the owner took every recommended answer across two rounds. The design is `docs/inventory/itemization.md`. Dota 2 and League of Legends are the template for the shape of the system, not a list to copy. Where this differs from `docs/decisions/party/2026-11-02-rewards-and-builds.md`, this file wins. All numbers are starting values.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Slots | 6 main and 3 backpack per unit, fixed. Backpack items do nothing | Owner's request | Never expected |
| Weapons | Primary is active. Secondary is dormant, like the backpack. A two-hander locks nothing | Owner's request | Never expected |
| Branch | Work on `itemization`, cut from a checkpoint commit on `exploration-mode` | The diff shows only this work | |
| Build order | Stages on one branch, playable after each: slots and stats, item effects, recipes and shops, catalog and balance | Keeps the game testable throughout | A stage can't stand alone |
| Rule-changing gear | **Reversed.** In: actives and passives, reusing existing systems. A duplicate item's named effect doesn't stack | Items need it, and it answers the roadmap's open "Loot's hook" | Cards get too long to read |
| Old save | Back it up, then convert on load: weapons that still exist stay, other items refund as gold | The save is the owner's, and it lives outside git | |
| Rolls | Rarity and affixes are removed. Uniques become fixed top items. Cursed items stay as fixed, labelled trade-offs | Items must be learnable to plan a build | Runs feel too alike |
| Fight rewards | Keep choose 1 of 3, or skip for gold. Cards are mostly basics, rarely an upgraded item | The choice still steers the build, and gold fills the gaps | Cards feel worthless |
| Where to combine | Shops and campfires, for gold. Buying is shops only | Visiting camp becomes a build decision | Combining feels like a chore |
| End of run | 3 or 4 upgraded items per unit, one artifact on the party's carry. Gold rises about 2 to 3 times | Sets the whole price scale | The sim or playtest disagrees |
| Equip limits | Class weapon families stay. Stat requirements and armor weight limits on items go | Weapon family is the combat identity, and any item fits any slot | Classes stop feeling distinct |
| Defense | Class gives a baseline for both pools. Items add. AC comes from class and DEX, with small item bonuses. Resistances stay on items | Slots become offense or defense, and nobody sits at zero | A build ignores defense and wins |
| Handedness | Deleted as a rule. Heavy weapons have more damage and less accuracy or AP. Shields and tomes are main-slot items with class limits | No lock means no slot trade-off to preserve | Heavy weapons always win |
| Overflow | Party stash of 12 plain slots, open only at campfires and shops. Keys and Sigils get a pouch that uses no slots. Shops buy at 50% | The bag grid is gone, and keys must not eat slots | Stash is always full or never used |
| Weapon swap | 1 AP in battle, free while exploring | A real choice that isn't punishing in a 4 AP turn | Nobody uses the secondary |
| Backpack moves | 1 AP per move in battle, and the item's active starts on full cooldown. Stats apply at once. Pools never refill from swapping | Stops swapping from dodging cooldowns | Backpack is never touched in battle |
| Item actives | AP plus a 2 to 4 turn cooldown. No Energy cost, none earned | Energy stays the class resource | Actives crowd out skills |
| Consumables | Take a main slot, stack to 3, cost 1 AP, can't be used from the backpack. Shops stock them. The rescue flask stays separate | Potions finally do something, and carrying them has a cost | Always or never bought |
| Attributes | Keep all five stats. Basics +1, upgraded up to +2, at most +3 per stat from items | Mods are small, so +1 matters | A stat is never bought |
| Weapon upgrades | Both: a 3-tier recipe line per family in the weapon slots, and main-slot Weapons items that help whatever is wielded | Keeps family identity and fits the template | Too many similar items |
| New mechanics | Actives, charge-building passives, auras in tiles, deterministic on-hit effects, actives that place surfaces. No random procs, vision items or teleports | The forecast must state its numbers | Deterministic effects feel flat |
| Recipes | No recipe items. Pay gold when combining. Components can come from the unit's slots or the stash. No disassembly, only selling | Recipes shouldn't waste slots | |
| Shop stock | All basics and consumables, unlimited, plus every upgrade recipe. Artifact recipes from depth 6 | Builds stay plannable, and variety comes from cards and scarce gold | Runs feel too alike |
| Starting kit | Class primary weapon, one basic item, one stack of consumables. Secondary empty | Early gold has clear uses | The first fight is too hard |
| Enemies and rivals | Same slot rules. Rivals buy from a build list per class. Plain enemies carry 0 to 2 fixed stat items. Elites and bosses carry 1 to 2 actives the AI uses. Crystals keep every item | Nothing is one-sided | |
| Screens | Hotbar gets a 3 by 2 item grid and a dim backpack row. Primary and Secondary replace hands. The paper doll goes. The shop becomes a catalog with a recipe tree and "buy missing and combine" | Fits the existing HUD | The owner's playtest |
| Catalog | About 75 main items in 10 categories, plus weapon lines. Generated pixel icons as placeholders | Replaces about 54 old items | |
| Balance check | `balance_sim` and `gear_sim` run once at the final stage, rewritten for the new items. The owner's playtest decides the rest | Owner normally doesn't want sweeps, and allowed this one | |

## Open / deferred
- **Assumed:** the AI never swaps to a secondary or moves backpack items in this version.
- **Assumed:** cooldowns and charges reset at each battle's start.
- **Assumed:** gear can move freely between units' own slots while exploring. Only the stash waits for a camp or shop.
- **Assumed:** new gains go to the unit's first free slot, else the stash. With the stash full, a reward card stays open as it does today.
- **Assumed:** every price, pool and effect number in the catalog is a starting value for the sim.
- Art for final icons is deferred.
