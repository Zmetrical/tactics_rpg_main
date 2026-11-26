# Pyromancer rework: decisions

The owner replaced the Pyromancer on 2026-11-15: Feed is its Bound, Burning stacks to Combustible, and a new list of walls, Bound skills, damage shapes and utility (`docs/backlog/pyromancer_skills.md`, "Rework"). Built the same day to Claude's tiered proposal, which the owner approved. The owner's calls are marked; the rest are Claude's readings and calls made while building, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Feed (owner) | The Pyromancer's Bound: usable while you channel, it needs a tile of your fire within 2 of you; that tile goes out, the skill works from it, the channel goes on; the last tile ends it | | |
| The link to the Firebrand (owner) | Fire that is used up: the Firebrand wants the fire burning for Advantage, the Pyromancer eats it | | |
| Scope (owner) | Full replacement: only the new list. All 18 old skills are cut, Fireproof, Combust and Burnout too | | |
| Outside the kit (owner) | Cinder Dart, Ember Lash and Steam Burst cut. Sera gets Kindling Dart (1d4 at 6, a Burn stack, Burning or not); Ivo gets Cinder Snap (1d6 at 3, a die step up on a target on fire) | Every recruit needs a personal skill | |
| Combustible (owner) | From Burning: each fire hit on a Burning unit adds a Burn stack, at most 5. At 5 it is Combustible; the next fire hit on it explodes, 1d8 to every other unit within 1, growing to 2 and 3 with its turns, allies too. The stacks are spent | | |
| Necrofire (owner) | The name for "Necrofite": Burning one step up | | |
| Feed's skills | Flame Burst, Ember Pursuit, Pyre Lance. The fed tile is the tile of your fire within 2 of you nearest the aim; range counts from it (`Rules.feed_origin`) | | |
| Bound but not Feed | Fire Slide, Ember Shield and Smoulder Escape read your fire without eating it. They are Bound so using them keeps your channel | Using any other skill lets a channel go | |
| Burn stacks | Any Pyromancer hit counts as a fire hit, the personal skills too; Burning's own damage at its turn start doesn't | | |
| Cook Off | One roll, times the step of each enemy's Burning, no save | | |
| Scorching Rays | 3 clicks, each within 2 of the first; the same tile again stacks. Without clicks (the AI) all 3 land on the aimed tile | | |
| Smoulder Escape | Fires on its own when a melee attack is aimed at you from beside you and it fits (1 AP reaction plus its cost, once a round), like Return Gust. The attack misses | The hit can't wait for a prompt | The player wants to decline it |
| Dragon's Breath | Rows 3, 4 and 5 ahead, 3, 5 and 7 wide; rows 1 and 2 are empty | | |
| The new walls | Gauntlet: two 3-tile walls along the aim, a lane between. Slag Line: a diagonal of 5 across the tile. Brimstone Arc: the 5 tiles 2 from the tile on its far side | | |
| Engine left in place | Wildfire's spread, Flashover, Detonate, Firebreak, Burnt Out, Contagion, Fireproof and the old fire walk stay in the engine, but no skill uses them now | Removing them touches shared code | They are cleared out |
| Cooldowns | Slag Line, Brimstone Arc, Ember Shield and Smoulder Escape at 2, not 3, for the catalog's 2.3 average | As for the Ranger and Firebrand batches | |
| AI | No planning for Feed; the AI can aim the shapes like any skill | | Enemies get Pyromancer skills |
