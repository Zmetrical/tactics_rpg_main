# Ranger and Rogue movement polish: decisions

Owner, 2026-11-20: "what about for ranger and rogue, can you find the mobility or movement skills and polish it", after
Pounce and the Cinder teleports snapped units across the board.

## Which skills move the unit (full list)

| Line | Skill | How the rules move it |
|---|---|---|
| Assassin | Vanish, Shadowstep, Slip the Net | a step to a tile |
| Assassin | Pendulum | `leaps` out to the target and back to its start |
| Assassin | Pivot Throw | swaps with an enemy (`Battle._pivot`, no step) |
| Skirmisher | Scatter Kick | steps into the tile the kicked enemy left |
| Deadeye | Sidestep | a step |
| Pathfinder | Barbed Tether, Escape Route, Overtake | a dart (`Battle._dart`, a step) |
| Pathfinder | Running Fire | steps along its run |

Tumble, Flowing Cut and Tether only grant free walking; walking already animates.

## The fault, and the fix

The rules move the unit inside `use_ability`, after `ability_used` but before `action_executed` makes the director busy, so
the view played the step (or the stage snapped a swap) before the skill's own animation: Sidestep, Running Fire and Barbed
Tether moved first, Pivot Throw swapped before its shadows wheeled round.

| Fix | Where |
|---|---|
| `CombatDirector.casting`: true from `ability_used` to the end of that frame; the view and the combat preview bench hold steps while it or `busy` is set, and play them at the action's impact as before | `combat_director.gd`, `battle_view.gd`, `combat_preview.gd` |
| Pivot Throw: the rules record the swap (`Battle.pivot_swap`); the director holds both units on their old tiles, and after the shadow ring the caster darts across leaving silhouettes while the enemy is thrown past overhead (`_pivot_play`) | `battle.gd`, `combat_director.gd` |
| The leap hold (`Battle.leap_from`) is limited to Pounce and Guardian Leap, the two that play it; Pendulum keeps its own swing | `combat_director.gd` |

Checked by frames: Barbed Tether, Running Fire, Pivot Throw. Escape Route, Overtake and Pendulum couldn't be filmed (they
need a walked path, an enemy Closing In); they use the same held steps.
