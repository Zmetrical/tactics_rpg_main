# Living battlefield: game design

**Status: built, with changes.** Where this differs from later decisions or `docs/features.md`, those win.

Owner's direction, 2026-11-02: mechanics must grow out of the game's own systems, feel deep, and never feel shoved in. Parent: `docs/direction/roadmap.md`.

**Approved by the owner, 2026-11-02.** All numbers here are starting values for playtesting. Ideas borrowed from other games come from memory, not from checking them.

## Decisions

| Topic | Decision |
|---|---|
| **In** | Elements meet materials, scene opportunities, crystals on the island, class-only events |
| **Out** | Plan the fight before it starts, posture break, punish the wind-up, rule-changing gear |
| Where elements come from | **Skills first.** Scene props react, and scenes rarely start with surfaces |
| What a crystal gives | **Gear only.** The person is gone, with no revival and no inherited skills |
| Foundation | **One shared battlefield state** that every mechanic reads and changes |

## The idea

**The place is part of the fight.** Your skills change the ground, the ground changes the scene, and the island remembers who fell there. Weapons decide who you attack. The battlefield decides where.

### How to tell it isn't shoved in

Every feature here must pass all four:
1. **It's built from what exists:** it uses AP, the charge timeline, Advantage, props, `loc_state`, flasks or rivals, rather than a new parallel resource.
2. **It combines:** it creates a result with at least one other mechanic that nobody scripted.
3. **Enemies obey it:** the same rules apply to them, and they use them.
4. **It costs something:** if a choice is free, it isn't a choice.

## 1. Foundation: battlefield state

One new data layer that lives for the length of a fight.

- **`scripts/battle/battlefield.gd`** (`RefCounted`, no nodes, pure logic like `Grid`): holds the surface on each tile, the material of each prop, and every reaction rule.
- `Battle` owns one instance. It changes state when skills resolve, ticks it on the turn clock, and applies it when units move or start a turn.
- A view node draws it, as `ground_paint.gd` does. Logic never touches drawing, so all of it can be tested headless, like `Battle` in the review's simulation.

**Connection points in today's code:**

| Moment | Where | What happens |
|---|---|---|
| Skill lands | `Battle._resolve`, `_resolve_cast` | Places a surface, and triggers reactions |
| Clock advances | `Battle.pick_next`, beside `_tick_casts` | Surfaces age, fire spreads, props burn |
| Unit steps on a tile | `Battle.move_unit` | Entry effect |
| Turn starts | `Battle._begin_turn` | Standing effect |
| Prop destroyed | `Grid.remove_prop` (exists) | Blocked and solid tiles clear, so paths and lines of fire open |
| Hit chance | `Rules.get_roll_mode` | Reads statuses as it does now, so no new rule path |

## 2. Surfaces

Seven surfaces, enough to combine and few enough to read at the game's camera distance.

| Surface | Comes from | Effect on a unit | Lasts |
|---|---|---|---|
| **Water** | Torrent | Applies `wet` (exists) | 3 rounds |
| **Oil** | Ranger (a new rank 1 skill that throws oil) | +1 move cost | 4 rounds |
| **Fire** | Cinder | 1d6 magic damage on entry and at turn start | 2 rounds |
| **Ice** | Torrent on water | +1 move cost; a unit that stops here is Exposed | 2 rounds |
| **Smoke** | Fire meeting water | Applies `obscured` (exists in the rules, so attacks get Disadvantage) | 2 rounds |
| **Brambles** | Verdant | Restrained on entry for 1 turn | 3 rounds |
| **Rubble** | Tremor | +1 move cost | Until the fight ends |

**The clock:** combat has no rounds, so surfaces and burning props age on the charge timeline, beside `_tick_casts`, whoever is acting. A "round" in this design means a fixed number of ticks, set in tuning.

### Reactions

| When | Meets | Result |
|---|---|---|
| Fire | Oil | Burns, and spreads across all connected oil over one tick |
| Fire | Water | Both vanish, and leave smoke |
| Fire | Brambles | Burns, and spreads across connected brambles |
| Fire | Ice | Becomes water |
| Lightning (Tempest) | Water | Hits every unit in connected water, ignoring range |
| Cold (Torrent spike) | Water | Becomes ice |
| Wind (Tempest) | Smoke or fire | Clears smoke; pushes fire one tile downwind |

**Fire does not spread on bare ground.** It only travels through oil, brambles and flammable props. That keeps chaos readable, and spreading is something you set up.

### How skills use it

Existing skills gain a rider in the `skill_catalog.gd` extras, so no new skill system is needed:
- Drench leaves water. Flame Arc and Pyre Burst leave fire.
- Glacial Spike freezes water, and Static Field shocks it.
- Vine Snare leaves brambles. Rending Quake leaves rubble.

One new catalog row is needed: a rank 1 Ranger skill that throws oil, so the Scout and the Mage's fire can combine from the first fight.

**Who has what:** the starting Mage has fire, water, ice and smoke. Lightning on water needs Static Field, a rank 2 Tempest skill, so it's the Stormcaller's signature and arrives at level 4 at the earliest.

**Magic's Advantage (changed by the owner, see `docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`):** a spell gains Advantage when the target stands on its school's ground, whatever the caster holds. A staff casts its own school at grade B or better.

| Staff school | Matching surfaces |
|---|---|
| Cinder | Oil, fire |
| Torrent | Water, ice |
| Tempest | Water, smoke |
| Verdant | Brambles |
| Tremor | Rubble |

**Your charged spells gain depth for free.** A spell locks onto a tile and lands later, so the ground may have changed by then. You can soak a tile now and have the lightning arrive later, and enemies can walk off it or set it alight first.

**Costs:** AP, cooldown, charge time, and friendly fire, since surfaces don't care whose side you're on.

## 3. Materials

Every story prop gets one material tag, in the manifest and passed on through `make_scenes.py`. Nothing needs to be placed by hand.

| Material | Examples you already have | Fire does |
|---|---|---|
| **Wood** | Palisades, carts, fences, huts | Burns for 2 rounds, then the prop is destroyed |
| **Cloth and straw** | Tents, hay, sacks | Burns in 1 round, and lights neighbouring tiles |
| **Stone** | Walls, keeps, rocks | Nothing; blocks fire |
| **Living** | Trees, bushes | Burns for 3 rounds, then the prop is destroyed; slowest |

**This is where it stops being a list of features.** Nobody scripts it:
- An archer behind a palisade is safe, until a mage burns the palisade. Her cover and the blocked path are gone.
- Your party shelters in a tent line, and an enemy hedge mage sets it alight.
- A fight in a forest differs from one in a castle, because the rim and cover burn or don't.

Rim props stay out of this, since destroying the frame would break the diorama and open the edge of the map.

## 4. Scene opportunities

Single-use actions built from your stories. They use surfaces and materials rather than special scripting, which is why they fit.

**Rules:**
- A unit next to the prop spends 2 AP. Single use per fight.
- **Enemies can use them too.** If you ignore the trebuchet, they might not.
- Highlighted when in reach, with a forecast of what will happen.
- At most one per scene, and only where the story already has the object. Most road squares have none.
- Used state goes in `loc_state`, so a wall you toppled stays toppled when you return.

| Opportunity | Story that has it | What it does |
|---|---|---|
| **Fire the engine** | Siege line, stores | A burning shot at a tile in long range: fire and damage |
| **Topple the wall** | Fallen keep, rubble, bastion | Damages a line of tiles, leaves rubble, and removes the wall's cover |
| **Spill the barrels** | Stores, market, bandit camp | Oil across nearby tiles |
| **Open the sluice** | Mill, river scenes | Water floods the connected low tiles |
| **Cut the bridge** | Toll ford, repairs | Removes the crossing, and splits the map |
| **Fire the stacks** | Burnt farm, barracks | Lights straw and everything touching it |

**Why it's deep:** getting to the object costs a unit's position. It can also be set up with skills, for example spilled oil plus a shot from the engine.

## 5. Crystals: permanent death

Inspired by Final Fantasy Tactics' countdown, as decided.

**In a fight:**
1. A unit at 0 HP is **Down**, with a counter of 3 of its own turns.
2. **Rescue:** a unit next to it spends 2 AP and **one charge of its own flask**. The Down unit stands at 25% HP. Flasks already heal in exploration and refill at campfires, so saving someone costs tomorrow's healing.
3. Enemies can hit a Down unit to remove one from the counter. A smart enemy may go for this, which is the risk you take by ignoring them.
4. At 0, the unit becomes a **crystal** on that tile, and is gone for good.
5. **Win while someone is still Down:** they survive at 1 HP. This replaces today's `REVIVE_HP`, where every fallen unit comes back after a win.

So every Down unit asks a question: spend a flask, rush the win, or abandon them.

**On the island:**
- The crystal holds the unit's worn gear. It stays at that location, in `loc_state`, and it is saved.
- Win the fight, and you walk over and collect it.
- **Flee, and it's left behind.** It stays until someone comes.
- **Rivals collect it when they reach that location.** `BoardActor.Member` already has equipment, so they wear what their class allows and carry the rest. The hoarder personality goes out of its way for crystals.
- Beat that rival and all of the gear comes back to you.

**Limit worth knowing:** rivals only get a crystal when you flee, so a stolen crystal will be rare. I think that's right, because it will feel big when it happens. If it's too rare in playtesting, make the hoarder seek them from further away.

**A fallen unit's replacement** comes from recruiting, which already exists. Wiping out the whole party still ends the run.

## 6. Class-only events

Extra options when your party has the right class, needing no dice roll. This makes classes matter outside fights.

- `board_events.gd` options gain a key such as `"class": &"fighter"`. `checks.gd` already has hard requirements as a concept.
- **Most options tag a base class line:** `fighter` matches a Fighter, Knight or Champion, so class choice matters before promotion at level 4. A few options are promoted-only, as a reward.
- The option appears only if a living member qualifies, and it's labelled: "[Fighter] Order the deserters to stand down."
- **It costs something by being tied to who's alive:** lose your only Knight, and those options disappear.
- **It should also connect to scenes:** the mill's Knight option may differ from the keep's.
- Target: most of the planned 40 events have one or two class options.

**Depends on classes**, decided in `docs/decisions/combat/2026-11-02-weapons-and-classes.md`. All this needs from them is a `class_id` on `PartyMember` and `BoardActor.Member`. It can't live on `UnitData`, a shared resource, because promotion changes one unit.

## 7. What each mechanic does with the others

| | Surfaces | Materials | Opportunities | Crystals |
|---|---|---|---|---|
| **Weapons** | Staff gets Advantage on a matching surface | Bows lose cover to shoot past when props burn | Melee must reach the object | A fallen unit's weapon goes with them |
| **Surfaces** | | Fire spreads through props | Spilled oil, opened sluice | Rescuing means crossing fire |
| **Materials** | | | Toppling and burning use the same removal | |
| **Rivals** | | | Used state persists for later visits | Rivals wear what they collect |

## 8. Enemies

Every rule above must work for them, or they're just targets. This ties to roadmap Phase 4.

Enemy AI scoring needs these, on top of targets and position:
- Avoid standing on damaging surfaces, unless it's worth it.
- Value hitting a group standing in connected water or oil.
- Use a scene opportunity when the score is high.
- Finish off Down units, weighed against the living threat.

Hedge mages and war priests are the first enemies with surface skills. **As you asked, the player never sees their intentions.** You read their range and class instead, and you learn to predict them.

## 9. Keeping it readable

This is the biggest risk. Fire Emblem-style clarity and DOS2-style chaos pull against each other, and at your pixel level this could turn to mush.

Rules:
- **Every surface has one distinct colour and shape,** drawn as a tile overlay above the ground paint, and it stays clear at the current `PS1_HEIGHT` of 340.
- **Before you commit, the move preview warns you:** "Path crosses fire: 3 damage".
- **The forecast shows what the ground will do:** "Lightning: also hits 2 in water".
- **Hovering any tile shows** its surface and how long it lasts.
- Keep a cap on how many tiles can burn at once, if playtests show too much.

**The first test is one scene, not all of them.** If it's unreadable there, fix that before anything else.

## 10. Build order

Each step gets its own implementation plan, and each ends with a playtest.

| Step | Builds | Test |
|---|---|---|
| **1** | Battlefield state, water, fire, oil, one scene, headless tests | Oil + fire works, and you can read it |
| **2** | Other surfaces, reactions and skill riders | A player sets up a combo on purpose |
| **3** | Materials and burning props | Burning cover changes a fight |
| **4** | AI uses all of it | An enemy hurts you with the ground |
| **5** | Scene opportunities | A player walks to an object, on purpose |
| **6** | Down, rescue, crystals, rivals | A player spends a flask and feels it |
| **7** | Class events, after the class system | A player notices losing an option |

Steps 1 to 4 belong together. Crystals (6) don't depend on surfaces, so they can move earlier.

## 11. Risks

| Risk | What I'd do |
|---|---|
| **Unreadable at this art style** | Prototype on one scene; simplify before expanding |
| **Fights get longer** | Fights already took 20 to 55 unit turns in the sim, so measure before and after |
| **AI gets slow** | Scoring surfaces adds work per tile; check the frame time in big fights |
| **Friendly fire feels unfair** | Forecast must warn; playtest early |
| **Flask rescue makes flasks too valuable** | Tune flask charges, or the rescue cost |
| **Balance moves again** | The review's simulation should learn to use skills before tuning numbers |

## 12. Not in this design

Shove and knocking off ledges (in the roadmap, but you didn't confirm it here), weather, scars that stay beyond used opportunities, and any new resource. Weapons, armor types and classes have their own design in roadmap Phase 3.
