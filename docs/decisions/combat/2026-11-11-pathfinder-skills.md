# Pathfinder skills: decisions

Owner's answers of 2026-11-11 on building the Pathfinder ideas (`docs/backlog/pathfinder_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog, as written | | Playtests |
| Drive Back (owner) | Kept: 11 skills | It peels now; Spooking Shot needs stacks and acts on the enemy's turn | |
| Old skills (owner) | Snare Shot, Briar Trap and Oil Flask cut. Thorn Volley, the Ranger + Verdant hybrid, stays for the hybrid rework. Low Stab is Tam's own and stays. The Oil Flask item stays | | |
| Trail | Every tile stepped in a walk this turn, kept until the unit's next turn starts | The status backlog | |
| Closing In | Checked when an enemy's walk ends: within 2 of a unit of the other side, nearer than where the walk began. Kept until its next turn | | |
| Interdict Shot | A window like the hit window, opened when an enemy ends a walk Closing In; the ally's side may answer, aimed only at that enemy, from within weapon reach | Like Slip the Net, it fires when the walk ends, not mid-step | |
| Escape Route, Overtake | Darts, like a leap: no opportunity attacks | "However far" and "with no opportunity attack" | |
| Tether's "may walk" | Always follows, as a dart to the reachable tile nearest the ally, up to the tiles the ally walked and the tier's cap | No prompt on the ally's walk, as for Vigil | Players want to choose |
| Trail Runner | Allies' walks on the Pathfinder's Trail pay for 50 / 75 / 100% fewer of those tiles, rounded down | | |
| Hound | One die step up (`Rules.step_gain` on the weapon dice) against an enemy whose Stride on its last turn met the tier | | |
| Intercept | A guard until the Pathfinder's next turn: the next ranged attack (from more than 1 tile) on an ally within 5 deals the tier's cut less, within the 40% ceiling | A prompt before each enemy shot would stop it | |
| Spooked | At its turn start, before it acts: I / II dart 1 / 2 tiles away from the spooker, free; III spends its walk on it | | |
