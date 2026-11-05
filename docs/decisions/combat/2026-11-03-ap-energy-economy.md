# AP and Energy economy: decisions

Asked of the owner on 2026-11-03. The owner's design document is intent, not a spec: its terms and look are translated into this game. Where this differs from `docs/combat/action_points.md` or `docs/decisions/combat/2026-11-03-weapon-identity.md`, this file wins. Numbers are starting values.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| AP pool | Max 5, +4 at the start of each own turn, 0 at the start of a fight | Owner's call. Only 1 AP can carry over, so saving is a small, real choice | Turns feel cramped |
| Attack cost | 2 AP, skills and spells alike | Owner's call. Stronger abilities cost more Energy, never more AP | |
| Bonus actions | 1 AP, no limit but AP | Owner's call | One action dominates |
| Movement | No movement pool. 1 AP buys Move/2 tiles, so 2 AP is today's full walk. Part-tiles stay until the turn ends | Keeps class Move, Move gear and map distances | Class speed reads badly |
| Dash | 1 AP, once a turn, straight line up to Move tiles. Draws opportunity attacks, ground still applies | Has to beat walking without replacing it | Always or never used |
| Jump | 1 AP, up to 2 tiles over units, gaps and ground, one level higher than walking. No opportunity attacks | | Same |
| Disengage | 1 AP, no opportunity attacks for the rest of the turn | | Same |
| Opportunity attack | Costs the reactor 1 AP it saved. No Energy | Owner's call. Holding the carried AP is the threat | Rare or constant |
| Axe | 3 AP | A half pip doesn't fit whole AP. One swing a turn over 3 tiles | Axe is never picked |
| Crossbow | 2 AP, still can't fire after any move, Dash or Jump | Fits as it is | |
| Staff | Its own attack is a free basic spell of its school: 2 AP, no Energy, ranged, magical. Replaces the weak 1-tile hit | Owner's call: mages need an attack that needs no Energy | Mages over- or underperform |
| Tier 1 | AP only: weapon attacks, staff spells, rank 1 skills. Utility with no real damage costs 1 AP | The document's tiers, on existing ranks | |
| Tier 2 | 2 AP + Energy: rank 2 skills, stack consumers and Mend | Same | |
| Spell tiers | Keys 1/2/3 stay. Each tier up adds Energy, no AP | Owner's call | |
| Markers | Armor Shred and Fracture are the markers. Consumers detonate them into Disrupt, Breach, Overload. "Kindling" is not added | Already in the game | |
| Battery | 4 slots for Energy the unit made, plus 1 Borrow slot for a passed pip, so 5 at most. Empty at the start of each fight | Owner's call | |
| Cooldowns | Kept to stop spam, but shorter: 2 turns on average, 4 at most | Owner's call | Spam or dead turns |
| Energy types | From the unit's class line: Combat (Fighter, Knight, Champion), Technique (Scout, Assassin, Marksman), Arcane (Mage, Battlemage, Stormcaller), Divine (Acolyte, Druid, War Priest) | Owner's call. Names are the game's branches, not the document's | |
| Energy costs | The first pip matches the skill's branch, and the user's own type also pays for it. Other pips can be any type | A cross-class skill is never dead, and passing still matters | Passing is rarely used |
| Generation | 1 pip per action that lands on an enemy, from the first enemy hit. Misses, healing and ground give none | No area farming | Energy is too slow |
| Drained | An enemy yields 3 pips per cycle, then is Drained until its own turn starts. A killing blow gives 1 anyway | The document's rule | |
| Passing | 0 AP, any range, on your own turn. A unit can receive 1 pip a turn, into an empty Borrow slot. A borrowed pip is Locked: it can be spent, not passed again | The document's rules: no charging a carry from zero, no hot potato | |
| Overflow | A pip arriving at a full Battery is lost. The forecast warns before you commit | No pop-up in mid-attack | |
| Both sides | Enemies generate, spend and pass by the same rules, and party units yield to them | Matches the weapon identity rule | AI handles it badly |
| Rupture | Falling with 2 or 3 pips: 1d8, radius 1. With 4 or more: 2d8, radius 2. Friends and foes. Party units rupture on going Down | Holding Energy is a risk | Accidents feel unfair |
| Look | The document's UI section is not followed. AP, Battery and Drained join the existing combat HUD, to `docs/ui/ui_game_readability.md` and `docs/direction/game_design_criteria.md`, which hold what was taken from the owner's books (`Downloads/pdf`) | Owner's call | |
| Player feedback | Walk range fades with AP cost, tile hover marks AP, forecast shows the pip earned and any overflow, ability hover marks its AP and Energy, the unit panel shows Energy and yield. "ENERGY n" floats over a unit only once falling would rupture. No Energy icon row over every enemy | U5: state the result before the click. U11, U12: less first, and one place per kind of thing | Rupture surprises players |
| Actions on the bar | Dash, Jump, Disengage and Pass Energy always take the last 4 slots. A click commits them, with no forecast step | U2 and F1: visible, and they answer at once | |
| Balance target | Match the win rate and fight length of the baseline sim. Adjust enemy HP and armor first | Player damage stays readable | |

## Balance check
`scripts/tests/balance_sim.gd`, 30 fights a case, fighter + ranger + mage driven by the AI, on a flat map. Win % / party HP left % / unit turns. To match the old rules, `HP_PER_LAYER` went from 0.08 to 0.10. `BOSS_HP_BONUS` is unchanged. Thirty fights swing about 10 points either way.

| Case | Level 4, old | Level 4, new | Level 7, old | Level 7, new |
|---|---|---|---|---|
| battle d0 | 100 / 80 / 15 | 100 / 76 / 14 | 100 / 89 / 14 | 100 / 91 / 10 |
| battle d3 | 80 / 45 / 22 | 87 / 47 / 24 | 100 / 68 / 16 | 97 / 72 / 18 |
| battle d6 | 77 / 33 / 37 | 63 / 30 / 42 | 100 / 62 / 26 | 100 / 52 / 35 |
| battle d8 | 47 / 16 / 40 | 63 / 27 / 45 | 97 / 54 / 31 | 87 / 47 / 37 |
| elite d5 | 33 / 18 / 38 | 57 / 26 / 35 | 73 / 37 / 30 | 80 / 43 / 35 |
| miniboss | 37 / 16 / 34 | 37 / 12 / 39 | 67 / 29 / 32 | 73 / 39 / 36 |
| boss | 43 / 11 / 52 | 37 / 12 / 53 | 77 / 29 / 45 | 67 / 23 / 47 |

A fight makes 8 to 28 pips, wastes under 4, and Drains an enemy under 2 times. It has up to 4 Ruptures, mostly enemies with no skill to spend on, so a blast is common. Fights run longer than before at d6 and past it. Further from the old rules than noise explains: elite d5 at level 4 (easier), battle d8 at level 4 (easier).

## Open / deferred
- **Assumed:** gear's AP regen becomes +1 or -1 max AP: "Tireless", "of Breath", Last Light, Kingsbane. Whole AP can't take +0.25.
- **Assumed:** enemies without a class take a type from their role: melee Combat, archers Technique, casters Arcane, priests Divine.
- **Assumed:** a staff spell has range 4 and rolls to hit, and it reads the ground for Advantage like other magic.
- AI changes this needed: a guard's `approach` weight, so AP's long walks don't pull it from its allies; shaped weapons can finish a Down unit; a hurt ranged unit cares more about safety (`HURT_SAFETY_MULT` 3).
- **Assumed:** the AI walks, spends Energy, passes and Disengages. It doesn't Dash or Jump yet, because idle walking already spends its AP and nothing scores a leap.
- **Assumed:** Move gear stays whole tiles, so +1 Move adds half a tile per AP.
- `docs/combat/action_points.md` holds the rules as built.
