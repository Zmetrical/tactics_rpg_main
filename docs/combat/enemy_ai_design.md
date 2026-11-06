# Enemy AI design

How enemies choose what to do, the rules they must keep, and how to change them. This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/decisions/combat/2026-11-02-enemies-that-think.md`: the owner's AI decisions.
- `docs/decisions/combat/2026-11-03-weapon-identity.md`: "nothing is one-sided", so the AI uses every form the player can.
- `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`: enemy reactions.
- `docs/direction/roadmap.md`: no intent display, a rejected idea.

The "AI ideas" section is the owner's idea list of 2026-11-07, sorted by Claude. Its verdicts are proposals, not decisions.

## The rules

### 1. Fair by construction

- **It knows only what the player can see,** and uses the forecast's own hit chances (`Rules.hit_chance`, `Rules.get_roll_mode`). It never draws from the battle's dice, so it never knows a roll before it happens.
- **It uses the player's rules.** Every form, surface, scene opportunity, item active and reaction the player has, the AI has too (criteria T5).
- **Its plans stay hidden.** No intent display. The player reads it through its move and attack tiles, shown by hovering any enemy, and a key for every enemy's danger zone at once.

### 2. One brain, different weights

`scripts/battle/ai_brain.gd` scores every place to stand and every action from there, then takes the best. Each enemy type weighs the same terms differently (`scripts/battle/ai_roles.gd`). Both tables are the full list today. A new role is a new row of weights; a new term is new code in the brain.

| Role | Cares most about |
|---|---|
| brawler | Damage and kills |
| hunter | Wounded units and casters |
| coward | Its own safety |
| marksman | Height, and keeping its distance |
| guard | Staying beside allies and holding ground |
| caster | Damage from distance, and its own safety |

| Term | What it scores |
|---|---|
| damage | Expected damage: the average hit times the forecast's chance |
| kill | The average hit would drop the target |
| wounded | How hurt the target already is |
| caster | The target has magic |
| height | Each level stood on |
| safety | Expected damage it would take next turn where it stands |
| stay_near, keep_away | Allies beside it; distance from the nearest hostile |

Fixed values in `ai_brain.gd` score the rest: standing on bad ground (`GROUND_STAND`), catching allies in an area (`ALLY_HIT_COST`), lighting oil or brambles (`LIT_HOSTILE`, `LIT_ALLY`), scene opportunities, pushes, stack tiers, Rupture risk, rescue and healing.

### 3. How hard it plays

- **The same intelligence at every depth.** Difficulty comes from enemy stats and numbers, so a mistake is punished the same way all run.
- **No mercy.** It may focus fire, finish wounded units and go for casters. Hurt ranged enemies back away.
- **A new idea must keep rule 1.** If it needs something the player can't see, it is out.

### 4. Reactions

- Same rules as the player: each enemy gets one instant by role.
- It reacts only if it has the AP for the reaction, the walk and the cast.
- It may hold AP back rather than take a second attack or an idle walk.

## What it doesn't do yet

From `docs/features.md` and the decision files:
- It doesn't set up ground for a later attack, or plan to build stacks.
- Its reactions stay rare: enemies usually spend all their AP.
- It doesn't plan around the weapon-variant items (`docs/inventory/item_design.md`).
- Expected damage reads hit chance, Advantage and matchup, not the target's resist or Armor and Barrier left.

## AI ideas

| Idea | In the game's terms | In the game today | Verdict |
|---|---|---|---|
| Threat | Each enemy remembers who dealt the most damage or healed the most this fight, and scores them higher | None | Fits rule 1: it remembers only what happened in view. It makes a taunt worth having, and Taunt is not built |
| Squishy first | Score a target by its damage dealt divided by its HP left | Partly: hunters weigh wounded units and casters | Fits as a new term |
| Finish the wounded | Everyone turns on a unit about to drop | In: the kill and wounded terms, and "no mercy" | In. Raise the weights per role, not for all |
| Kiting | A ranged enemy stands just past a melee unit's walk plus reach | Partly: `keep_away` and `safety` | Fits: the player's reach is visible (`threat_cells`) |
| Spread out | Enemies avoid ending next to each other when the party has a big area skill ready | None | Fits: the party's skills and cooldowns are visible on the hotbar. Weigh it by the area's size |
| Interrupt a cast | Go for a unit that is charging a spell | Only the caster dying cancels a charge | Needs a decision: cancelling a charge with a Stun or a push is close to "punish the wind-up", which the owner rejected |
| Avoid hazards | Treat fire and other bad ground as costly to walk through | In: `GROUND_STAND`, `_path_burn` | In, as a cost, not "never". Sometimes walking through fire is right, and the player can do it too |
| Read the target | Pick targets by resist and the Armor or Barrier left; skip a Fire-proof target with fire | Partly: hit chance and matchup only | Fits: the numbers are on the unit panel. Add resist and pools to `_expected` |
| Paint the ground | Throw fire or oil on a chokepoint the party must cross | No: it doesn't set up ground | Fits, and it is the AI's biggest gap. It needs scoring for ground that pays off next turn |

## Changing the AI

1. **Check rule 1:** the AI sees only what the player sees.
2. **Prefer a weight or a term over new code.** A role's character lives in `ai_roles.gd`.
3. **A new action the player gets** (a form, item active, skill effect) needs its AI scoring in the same change.
4. **Check it** with `scripts/tests/balance_sim.gd`. Fights should stay within 20 to 55 unit turns, and the boss should stay winnable.
5. **Watch it** in `scenes/run/combat_preview.tscn`: one fight per role you changed.
