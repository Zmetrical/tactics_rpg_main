# Deadeye look: decisions

Owner's calls of 2026-11-17 on the Ranger line's Deadeye (15 skills, with Quick Shot and Snap Shot). Visuals only: no rules or numbers changed.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Colour (owner) | Hunter's olive (`DEAD`) with a brass accent (`DEAD_BRASS`), picked over scope red, ice-white blue and amber | earthy, apart from every archetype colour so far | olive gets lost on grass boards: brass carries the reads (bow grip and tips, arrowheads, sightlines, crosshair) |
| Shots (owner) | Voxel arrows and sightlines: a bow of cubes (dark wood, brass grip and tips) forms at the unit's side; a heavy voxel arrow (fletching, wood shaft, brass head) is drawn and loosed with an olive streak; dotted brass sightlines and a brass crosshair mark the aim | unlike the Skirmisher's needles and the plain arrow | |
| Every skill its own motion | the owner's rule from the Fighter pass | | |
| Barrage Stance | Battle now sends its play event (it sent none, so nothing played) | Bug | |
| Close shots (owner) | Nearer than 1.6 tiles: the bow is held out to the unit's side on screen, the side away from the enemy, a little back (`_bow_hold`, from the Pathfinder's `_path_hold`) | held out in front it sat on the enemy | |
| Arrow length (Ranger polish) | The arrow's head, not its tail, runs to the target, and stops in the target's front (`_path_arrow`) | run by its tail, the arrow (longer than a tile) went on through the target | |
| No dust over units (Ranger polish) | Stakes and Suppressing Fire's near misses kick a small dark burst, not dust | the dust clouded over the units | |
| Barrage Stance sightlines | over the heads | at chest height they ran through whoever stood in front | |
| Plant Your Feet rings | out to 1.6 and 1.2 tiles | at 3 tiles they spread into a pale blur over the board | |
| Sidestep | Battle now sends its play event; a low olive streak, a quick slide, and brass stakes bite in where it lands | it sent none, so nothing played | |

| Skill | Motion |
|---|---|
| Quick Shot | a quick nock and loose, a slight arc |
| Snap Shot | from the hip: no draw, a low flat shot, a smaller bow |
| Returning Bolt | a heavy bolt flies the whole line and past; its echo is the bolt flying back down the line to you |
| Barrage Stance | the bow, brass stakes round your feet, three sightlines fanning down the lane |
| Slow Draw | a long draw: rings pulse at your feet and the arrow swells at each step, a sightline creeps out, then a heavy shot |
| Unbroken Aim | a crosshair closes in tight on the target, then the shot |
| Double Nock | one arrow per shot, from two nocks one over the other |
| Sunder Bolt | a heavy bolt, a recoil, and it breaks on the armour in a spray of brass |
| Snap Interrupt | loosed the moment the crosshair lands; a brass ring snaps shut on the hit |
| Sidestep | its step (no cast) |
| Plant Your Feet | brass stakes driven in round your feet; your reach rings out |
| Spotter's Call | a sightline to the ally, a crosshair over its head |
| Sighted Shot | the sightline runs out, the crosshair settles, the arrow follows the line |
| Suppressing Fire | three quick arrows: two kick up dust beside the target, one goes in |
| Foul the Reflex | a curving shot that swings wide and hooks in from the side |

## Preview bench
Sidestep aims at a free tile beside the unit (`CombatPreview._aim_cell`); it was aimed out of its reach.
