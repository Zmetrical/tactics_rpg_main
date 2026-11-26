# Assassin look: decisions

Owner's calls of 2026-11-16 on the Rogue line's Assassin (17 skills). Visuals only: no rules or numbers changed.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Colour (owner) | Nightshade: deep plum-violet on black (`NIGHTSHADE`), darker and redder than the Thunderer's violet; the casts' charcoal smoke stays its base | It needs a colour identity of its own | it reads as the Thunderer |
| Strikes (owner) | Afterimage strikes: no conjured weapon. The unit itself blurs through its moves, leaving solid plum silhouettes of its own sprite; thin plum cuts flash on the target; a plum mark hangs over a chosen enemy | The first pass (a steel dagger echo) read as "a generic sword skill like the warrior's" | |
| Weapon skills (owner) | A voxel blade like the Warrior's echoes, mixed with the afterimages: a heavy-medieval cube dagger in nightshade (`BLADE_SIZE`), held at the unit's side and carried through its dash, flicking on each cut and breaking into cubes after. A shadow's strike (Seam Strike, Ambush) gets a blade of its own beside the shadow | "weapon skills have a voxel like in warrior mixed with current effect" | |
| Spacing | A dash stops `DASH_STOP` short of the enemy; a dash round it swings `DASH_ROUND` wide; nothing stays on a unit | The dagger echo clipped through units | |
| Move skills | Battle sends `action_executed` for a move or tempo skill (Vanish, Shadowstep, Slip the Net, Bide, Pass the Baton), before the leap; before this nothing played and the unit stayed drawn on its old tile | Bug | |
| Blinks | Vanish and Shadowstep move the hidden unit to its new tile themselves, then fade it in (a leap sends no step, so it stayed drawn on the old tile) | Bug | |
| Motion | Every skill its own | the owner's rule from the Fighter pass | |

| Skill | Motion |
|---|---|
| Smokescreen | a smoke bomb flicked onto the tile bursts; a plum spark in the smoke |
| Vanish | gone in a puff, a plum shadow left behind; out of another puff on the smoke tile |
| Lurk | you sink to a shadow in curling smoke, a plum glint where your eyes are |
| Shadowstep | you vanish, a string of shadows runs round the enemy, you rise behind it |
| Slip the Net | a quick low dart, shadows strung behind |
| Evade | a sway left and right, a shadow left on each side |
| Exploit | a blur in, two crossing cuts, a blur back |
| Isolate | you whip round to its far side, cut down between it and its friends, whip back |
| Seam Strike | a mark finds the seam; one shadow appears at its side and one clean cut falls |
| Ambush | you sink into smoke; your shadow springs out beside the enemy and cuts twice |
| Bide | smoke settles round you; a plum mark hangs over the enemy you wait on |
| Pass the Baton | a string of your shadows runs into the ally |
| Clipped Tendon | a low dart past its side, a level cut across the legs, back |
| Spoil the Guard | a leap in, an X across the neck, a leap back |
| Slip the Reflex | a feint: your shadow lunges at one side, you strike from the other |
| Pendulum | in on one arc, a cut at the low point, out on the other |
| Pivot Throw | a ring of your shadows wheels round the enemy before you trade places |

## Preview bench
Vanish gets a Smoke tile laid beside the target; Shadowstep aims at the enemy (`CombatPreview._prep_smoke`, `_aim_cell`).
