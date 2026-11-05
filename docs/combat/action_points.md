# Action Points and Energy

Decisions behind this: `docs/decisions/combat/2026-11-03-ap-energy-economy.md`. All numbers live in `scripts/battle/combat_tuning.gd`.

## AP
| Rule | Value |
|---|---|
| Max AP per unit | 5 (`AP_MAX`), plus or minus gear's `ap_max_bonus` |
| Recovered at the start of each own turn | +4 (`AP_REGEN`), capped at the max, so 1 can carry over |
| Starting AP | 0, so a unit's first turn begins with 4 |
| Weapon attack, skill, spell | 2 (`AP_ATTACK_COST`, per-ability override: `Ability.ap_cost`) |
| Axe | 3 |
| Dash, Jump, Disengage, skills with no real damage | 1 (`AP_BONUS_COST`) |
| Pass Energy | 0 |
| Opportunity attack | 1 saved AP (`AP_OPPORTUNITY_COST`). No Energy |
| Reaction | 1 AP (`REACTION_AP`), plus the Instant's own cost and any walking |
| Walking | 1 AP buys Move/2 tiles (`AP_WALK_PER_MOVE`). What's left of a paid AP stays until the turn ends |
| Slowed | Halves the tiles per AP |
| Swap Primary and Secondary | 1 AP on the unit's own turn (`AP_SWAP_COST`), from the Secondary cell on the hotbar or the equipment window. Free while exploring. An empty Secondary cell opens the window instead |
| Move an item between Main and Backpack | 1 AP per move on the unit's own turn (`AP_ITEM_MOVE_COST`). Stats apply at once, and an active that arrives in Main starts on its full cooldown. Free while exploring |
| Item active | The item's own AP cost (`Ability.ap_cost`), 1 or 2. Aimed from its cell on the hotbar. It earns no Energy, and costs none |
| Consumable | An item active that uses up one of its stack (1 AP). A healing one is free while exploring, by clicking its cell. Not from the Backpack |
| Opportunity attack with Sentinel Pike's effect | The first each round costs no AP. A round for one unit runs from its own turn start to the next |
| Item haste, item aura slow | An active can double tiles per AP this turn. An enemy aura takes tiles off, but not below 1 tile |
| Rally | An item can add AP at the start of the next turn, up to the max |
| Charged spells | AP and Energy are paid at commit and never refunded |

A typical turn is a walk of 2 AP and an attack, or two attacks. Carrying 1 AP over is a choice between 5 AP next turn and a threat now: anyone who left a melee unit's side with its point unspent takes a swing.

## Energy
| Rule | Value |
|---|---|
| Battery | 4 own pips (`BATTERY_SLOTS`), plus 1 Borrow slot for a passed pip |
| Type | The unit's class line: Combat, Technique, Arcane, Divine (`scripts/battle/energy.gd`). Enemies take one from their weapon or spells |
| Making it | At most 1 pip per unit turn, from an action that lands on an enemy with a skill that spent none. Reactions earn none. Only the first enemy hit yields |
| Drained | 3 pips yielded (`YIELD_MAX`), until that unit's own turn starts. A kill gives 1 pip anyway |
| Full Battery | A new pip is lost. The forecast warns first |
| Spending | `Ability.energy_cost`. The first pip must be the skill's type or the user's own; the rest can be any |
| Spell tiers | `SpellDef` spells only: keys 1 / 2 / 3. Each tier up adds 1 Energy (`ENERGY_PER_TIER`), never AP |
| Passing | 0 AP, any range, own turn only, into an empty Borrow slot. A borrowed pip can be spent, not passed on |
| Rupture | Falling with 2 or 3 pips: 1d8, radius 1. With 4 or more: 2d8, radius 2. Hits everyone. Party units rupture on going Down |

## Cooldowns
Kept to stop spam: 2 turns on average, 4 at most (`COOLDOWN_MAX`, which also caps what landing a tier adds). Item actives wait 2 to 4 turns, reset at each battle's start, and `Ability.uses_per_battle` can limit them further.

## What the player sees
- **AP bar:** one block per AP. Hovering an ability or a walkable tile darkens what it would spend.
- **Battery bar:** beside the AP bar and in its look, one block per pip and the Borrow slot, set apart and marked +, coloured by type. Hovering a skill darkens the pips it would spend. Clicking a pip aims Pass Energy with it. Tiles per AP and any tile already paid for are in the AP bar's tooltip.
- **Ground:** walkable tiles fade with the AP a walk there costs.
- **Forecast:** the pip an attack would earn, or why it would earn none.
- **Unit panel:** AP, Energy held, and pips yielded or Drained, for any unit.
- **Bar:** Dash, Jump, Disengage and Pass Energy always take the last 4 slots.

## Code map
- `Unit`: `ap`, `stride`, `moved`, `dashed`, `battery`, `borrowed`, `yielded`; `tiles_per_ap()`, `walk_budget()`, `ap_for_tiles()`, `pay_walk()`, `threat_tiles()`, `add_energy()`, `pips_for()`, `can_pay_energy()`, `spend()`.
- `Ability`: `ap_cost`, `energy_cost`, `energy_cost_for_tier()`.
- `Battle`: `move_unit`, `_use_move_action`, `pass_energy`, `_earn_energy`, `_rupture`, `_ai_pass`, `_ai_disengage`.
- `Opportunities`: `MOVE_OPS`, `move_actions()`.
- `ItemEffects`: `run_active()`, `can_aim()`, `opportunity_cost()`, `use_exploring()`. `Battle`: `swap_weapons`, `move_item`.
- UI: `ui/hud/ap_bar.gd`, `ui/hud/battery_bar.gd`, `UnitView.hotbar`, `AbilityText.cost_name`, `Rules.energy_line`.
- Test: `scripts/tests/energy_economy_test.gd`.

## Removed
`Unit.movement`, `Item.ap_regen_bonus`, `Tuning.tier_surcharge`, `ui/hud/movement_bar.gd`.
