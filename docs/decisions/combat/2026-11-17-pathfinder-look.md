# Pathfinder look: decisions

Owner's calls of 2026-11-17 on the Ranger line's Pathfinder (18 skills, with Low Stab and Thorn Volley). Visuals only: no rules or numbers changed.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Colour (owner) | "Close to the deadeye color scheme": the Ranger line's family. Forest green (`PATH`) with an ochre-leather accent (`PATH_OCHRE`); the Deadeye is olive and brass. Hooks are iron grey (`PATH_IRON`) | one family per line, told apart by shade | the two read the same on screen |
| Look (owner, second pass) | "keep the bow, trail and stride and ropes and hooks". The first pass "looks buggy and bad": it clipped, it floated, pieces lingered, and it read as generic. Now: it keeps its bow; big footprints and a dashed trail line on the ground mark where it runs; grappling ropes of cubes with an iron hook pull it, tie it and hold its prey; waymark posts, stakes and a boomerang stay | the owner picked these from 4 options (trail and stride, ropes and hooks, waymark banners, leaves in the wind) | |
| Close shots (owner) | Nearer than 1.6 tiles (`PATH_CLOSE`): the bow is held out to your side on screen, the side away from the enemy, a little back (`_path_hold`), and the arrow flies straight | held out in front it sat on the enemy. Tried and undone: a lobbed arrow, a hop back, an arrow dropping from above, the bow straight behind you (over the head), the bow in hand (centred on you) | |
| Arrow length | The arrow's head, not its tail, runs to the target (`_path_arrow`) | run by its tail, the arrow (longer than a tile) went on through the target and into the ground | |
| Ground pieces | Footprints, trail lines, posts and stakes sit on the top of the tile under them (`_ground`), and none is drawn off the board | they floated over drops and hung off the board's edge | |
| No dust on trails | Footprints raise no dust | a dust cloud at every few steps grew into brown clouds over the units | |
| Nothing covers a unit | Barbed Tether's hook bites the ground at the enemy's feet, not its chest; the Prey lasso cinches round the ankles; ropes between units arch over their heads | at chest height they hid the unit | |
| Footprints | Dark forest green, not ochre: ochre was lost on orange tiles | | |
| Every skill its own motion | the owner's rule from the Fighter pass | | |
| Prey Circuit, Momentum | Battle sends their play event (they sent none, so nothing played) | Bug | |
| Drive Back push (owner: "looks buggy") | A unit struck and shoved by one action gets one motion, the slide (`_run_impacts` marks it; `_impact_visuals`). A hit for 0 that shoves shows no "0" and no dodge. Shots aim wide only on a missed roll (`_shot_hit`), not on a hit for 0 | its hit for 0 counted as a miss: a dodge hop and a "0" played at once with the slide on the same holder, so it jerked, and the arrow went wide; the skid marks were drawn even on a miss | |

| Skill | Motion |
|---|---|
| Boomerang Shot | a boomerang spins out over the heads to the target, swings round high and drops spinning on its rebound tile |
| Prey Circuit | marking: a ring of footprints runs round the Prey, and a lasso of rope drops over its head and cinches round its ankles; at the end, a trail along the dash and the shot |
| Barbed Tether | the arrow trails a rope; its hook bites into the ground at the enemy's feet, holds, and reels back in |
| Running Fire | a trail under your step and a quick hip shot |
| Momentum | a trail runs out ahead of you, a waymark post plants at its end |
| Escape Route | your trail lights up; a hook flies to the tile and its rope yanks you back along the trail; a post where you land |
| Overtake | a hook flies high over the heads to the landing tile, and its rope whips you across |
| Tether | a rope arches from your head to the ally's, a knot at each end |
| Trail Runner | the tiles you walked light up in footprints, a post at the start |
| Lend an Eye | a trail to the ally, a ring of sight and a glint over its head, a post beside it |
| Drive Back | a blunt arrow flies true; the enemy slides once to its new tile, two skid lines drawn along the slide |
| Interdict Shot | two stakes slam in behind the enemy with a rope across, then the shot |
| Disengage Volley | arrows arc high over the ally to every enemy round it, all at once |
| Hound | the enemy's tracks show up leading to it from behind; the arrow runs in low |
| Intercept | a rope coils up round your feet and flings out into a ring of footprints; a post beside you |
| Spooking Shot | the arrow jinks in close past it, dust and leaves scatter |
| Low Stab | Tam's quick low knife: a run in on footprints, a low cut, and back |
| Thorn Volley | a vine-wrapped arrow, green leaves bursting where it hits |

## Preview bench
Escape Route gets a Trail laid behind the unit; Overtake gets an ally and the target Closing In on it; Disengage Volley aims at an ally beside the target; Running Fire aims down a clear lane (`CombatPreview._prep_path`, `_run_lane`, `_aim_cell`). `COMBAT_PREVIEW_PICK` takes an exact name first, so "Tether" opens Tether, not Barbed Tether.

## Open / deferred
- The Prey lasso passes in front of the unit for a moment as it drops to the ankles.
- Footprints are dark green on every ground; on grass they read less well than on orange tiles.
