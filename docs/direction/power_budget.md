# Power budget: keeping builds in check

The supervision rules for every number a player can stack: items, skills, stat growth, level-ups, buffs and class. Read it before adding or tuning any of them, and check the result against it before it goes in.

**Owner's direction, 2026-11-07:** the player is underpowered on purpose. A unit with plain gear should struggle. Power comes from finding a combination (items, skills, class and weapon that work together), and finding one should feel earned. A build must never get so strong that it stops caring about the game's mechanics: Armor and Barrier, Armor Shred and Fracture, AC, position and the ground.

The rules marked **existing** are in the code. The ceilings in rule 2 were proposed by Claude and enforced in code on the owner's yes (2026-11-07); their numbers are starting values in `scripts/battle/combat_tuning.gd`, "Power budget ceilings". The targets in rule 7 are still proposals.

The numbers each rule refers to are in `docs/combat/stats_design.md`. The design guides that must follow this file: `docs/combat/class_design.md`, `docs/inventory/item_design.md`, `docs/combat/skill_design.md`, `docs/combat/weapon_design.md`, `docs/combat/status_design.md`.

## 1. The stance: weak alone, strong together

| Rule | What it means | Test |
|---|---|---|
| **One piece never wins a fight** | No single item, skill, stat or level makes a fight easy on its own | `gear_sim`: one item alone moves win% by at most about 10 points |
| **A combination is the reward** | Two or three pieces that fit (an item with a skill, a skill with a weapon's condition) can turn a hard fight | A named pairing in the item's or skill's notes; tried in `combat_preview` |
| **Every combination costs something** | Slots, AP, Energy, a position, a weakness | The combo's pieces each pass "It has a cost" (item rule 6) |
| **Every combination has an answer** | The enemy, the ground or a fight type beats it | Each piece's "Loses when" line |
| **Plain play stays hard** | A party with no plan loses about as often as the criteria want | Criteria D7: a new player usually loses the first attempt |

## 2. Ceilings: how much one build may stack

Every source of the same number adds up, so each number has one ceiling over all sources together: items, skills, stats, buffs, levels and class.

| Number | Ceiling | Status |
|---|---|---|
| A stat mod from items | +3 per stat | **Existing** (`Equipment.MAX_ITEM_STAT`) |
| AC from items | +2 | **Existing** |
| Hit chance | 5% to 95% | **Existing** |
| Pierce, Magic Pen, Resolve, Fracture bonus | 50% each | **Existing** (`PEN_MAX`, `RESOLVE_MAX`) |
| Resistance | 90% | **Existing** (`RESISTANCE_MAX`) |
| Stacks | 5 Armor Shred, 5 Fracture | **Existing** (`MAX_STACKS`) |
| Cooldown | 4 turns | **Existing** (`COOLDOWN_MAX`) |
| Energy earned | 1 pip per unit turn | **Existing** |
| Flat damage items add to one hit | +8 with worn flat damage counted, and never more than the hit itself, so it at most doubles | **Existing** (`BONUS_FLAT_MAX`, `WeaponVariants.damage`) |
| Damage percent item effects add to one hit | +50% | **Existing** (`BONUS_PERCENT_MAX`, `WeaponVariants.damage`) |
| Damage taken cut by item effects and their statuses (Braced, Challenged, Lodestone) | 40% on one hit | **Existing** (`DAMAGE_CUT_MAX`, `WeaponVariants.incoming`). Resistance and the first-hit shield are separate |
| AP item effects give back or save in one of the unit's turns: Rally, refunds, cheaper attacks, free walking | 1 | **Existing** (`ITEM_AP_PER_TURN`; `Unit.start_turn` for Rally, `Unit.spend` and `WeaponVariants.ap_room` for the rest). Sentinel Pike's free opportunity attack is not counted |
| Extra hits from one action (repeat, cleave, arc, spill) | One kind per action; none of them starts another | **Existing** for repeats and cleaves |
| A stat mod, from every source | 10 | **Existing** (`MOD_MAX`, `Unit.mod`) |

**Why these numbers:** a T1 hit is about 1d8+1 and plain enemies have 10 to 32 HP. +8 on a hit more than doubles it; +50% on top of that ends most enemies in one hit, and that is the line where position stops mattering. A 40% damage cut is already a different game for the enemy; past it, a tank stops being something enemies must work around and becomes something they can't hurt. One AP is half an attack; two is a whole extra attack every turn.

**How they are enforced:** each sum is clamped in one place, so a new source counts toward the ceiling without its own code. A new item effect that adds damage must go through `WeaponVariants.damage`, a damage cut through `WeaponVariants.incoming`, and an AP gift through `ap_room` and `note_ap`. The test is `scripts/tests/weapon_variant_test.gd`, "caps".

## 3. The mechanics nothing may ignore

These are what make a fight a fight. A build that makes one of them stop mattering is broken, however it got there.

| Mechanic | Must stay true | What would break it |
|---|---|---|
| Physical Armor, Magic Barrier | Pools always soak first. At most half of a hit skips the pool | Pierce or pen above 50%; an effect that deals damage "to HP directly" |
| Armor Shred, Fracture | Stacks build from impact and reset if not fed. Only Still stops them, and Still is an active with a cooldown | A passive that blocks stacks always; an effect that builds stacks with no hit |
| Status tiers | Tier 3 (Stunned, Silenced, Frozen) lasts one turn, costs 5 stacks or a two-part combination, and bosses resist it | A tier 3 every turn on the same enemy; a cheap way to Stun a boss |
| AC and hit chance | A miss stays possible (5%) and AC still matters | Sure hits on big damage; stacking hit chance past what AC can answer |
| Position | Each turn has a positioning decision (criteria T1) | An effect strong from anywhere, with no condition |
| The ground | Surfaces affect both sides | An item that makes the ground one-sided for the whole party |
| Energy | It stays the class resource, earned by hitting | A loop that makes pips without hitting |
| Down and Rupture | Falling is dangerous for everyone near | Immunity to Rupture for a whole party |

## 4. Loops: every repeat needs a hard stop

A loop is any effect that feeds itself: a kill that gives AP, a hit that gives a hit, a pip that gives damage.

- **Every loop has a limit per turn or per battle,** and the limit is on the card: "once per turn", "up to 2", "never repeats again".
- **A loop never gives back the full cost of what started it.** A drop refunding 1 AP of a 2 AP attack is fine; refunding 2 is an infinite turn.
- **Cleaves, echoes, arcs and spills build nothing and start nothing.** Existing for repeats and cleaves; the same for every new extra hit.

Current loops and their stops: Reaper's Meter (1 AP, first drop each turn), Stormcoil (2 charges), Spillway Cup (never spills again), Twinstrike Bracer (first attack only), Overflow Phial (+9 cap), Courier's Satchel (one pass a turn, Energy-limited).

## 5. The checklist

Run it for every new or changed item, skill, stat source, level-up rule or class.

1. **What number does it add,** and which other sources add the same number? List them (`docs/combat/stats_design.md` section 3).
2. **The worst case.** Put the best-fitting pieces together (the item, the two items that pair with it, the skill it hooks, the class with the best stat for it, level 8). Does any ceiling in rule 2 break?
3. **Does it make a mechanic in rule 3 stop mattering?**
4. **Is it a loop?** Then where is its stop (rule 4)?
5. **Is it weak alone?** One piece should move a fight a little; the combination should move it a lot.
6. **What does it cost, and what beats it?** Written in its notes.
7. **Check in the sim,** not only on paper: `gear_sim` for one item alone, `balance_sim` at levels 4 and 7, and one fight by hand in `combat_preview` with the worst case from step 2.
8. **Record it** in the item's or skill's decision file, with the worst case it reached.

## 6. Watch list: combinations to check now

Read from the items built on 2026-11-06 and 2026-11-07, which together added 46 tier 3 items. The ceilings now clamp each of these; the "Ceiling at risk" column says which one stops it. None of them has been simulated, so whether the clamped result is still too strong is for the next balance pass.

| Combination | What it reaches | Ceiling at risk |
|---|---|---|
| Heavy melee with Focus Engine, Grudgekeeper, Anvil Plate and a lit Ember Edge | About +26 flat on one hit (+8, +8, +4, +6) | Flat damage +8 |
| A staff with Spellsurge Crown, Longshot Prism and a wound Overwound Spring | +75% on one charged spell (+25, +20, +30), more with the condition twists | Damage percent +50% |
| The same staff adding Spectrum Prism and Overflow Phial | +13 flat on top (+4, +9) | Flat damage +8 |
| A tank with Standfast Greaves, Lodestone Aegis and an enemy it has Challenged | 25% Braced + 30% Lodestone on the first skill; allies also get 30% from Challenged | Damage taken cut 40% |
| Reaper's Meter, Courier's Satchel and a Rally item on one unit | +3 AP at a turn start, plus Ember Edge or Spite Pennant making an attack 1 cheaper | AP 1 a turn |
| DEX growth plus +3 items plus Battle Hymn | A DEX mod around 10 by level 8: +20% to hit and pierce at its 50% cap | Stat mod 10 |
| Sandglass Rivet on several units hitting one enemy | Its SPD keeps the bigger cut, not the sum | Fine as built |
| Opener's Gauntlet with Hunting Horn and Sundering Chain on one target | Advantage, +3 damage and -4 AC for the party | Hit chance saturates at 95%; check the damage |

**One brake already exists:** tier 3 items cost 350 to 450, and the run's gold target is about 2,000, so a party usually affords one or two. The item spec once said "one per run, on the carry", but nothing in the code enforces it, and 46 tier 3 items now exist. Treat two tier 3 items on one unit as possible when checking a worst case.

## 7. What "underpowered" means in numbers

Targets for the sims, from the criteria and the existing sim tables. Proposed; the owner's playtest sets the real ones.

| Party | Target |
|---|---|
| Level 4, starting gear, no plan | Wins most early fights, loses about half from depth 5, rarely beats the boss |
| Level 7, plain upgrades bought down the rival lists | Wins most fights, the boss about half the time |
| Level 7 with one found combination | Beats the boss most of the time, but still loses units in the hardest fights |
| Any party | Never wins a fight with no unit losing HP, past the first depths |

If a single new piece pushes the level 4 or level 7 row past its target in `balance_sim`, it is overtuned, whatever it looked like on paper.
