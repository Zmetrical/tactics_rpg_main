# Skirmisher skills: decisions

Owner's answers of 2026-11-11 on building the Skirmisher ideas (`docs/backlog/skirmisher_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog, as written | | Playtests |
| Tick limit (owner) | Keep the Beat and Call the Cue together bring one unit's turn at most 10 ticks sooner before its next turn (`Tuning.TEMPO_TICKS_MAX`) | The backlog's open question | |
| Their tiers (owner: retier) | Both bring a turn 10 ticks sooner at every tier. Keep the Beat's tiers raise how many of your next turns: 1 / 2 / 3, each within the limit. Call the Cue's raise its range: 4 / 6 / 8 | Raising the ticks did nothing under the limit | |
| Skirmish Cut, Sidearm Shot, Opening Slash (owner) | Cut. Enemies that got Opening Slash as their role Instant now get only Counter Cut and Brace (Combat) or Pin Shot (Technique) | | |
| Weapons | Dagger, Sword, Bow and Crossbow; Pinwheel the melee two; Needle Rain the Bow; Ricochet Shot the Bow and Crossbow | The backlog: "any weapon" for Running Shot and Flowing Cut, the Light weapons and the Sword for the rest | |
| Stride | Counted per tile stepped in a walk (`item_state.stride`); free tiles count, darts and leaps don't | | |
| Spread | Every enemy the unit hit this turn, landed and not saved against, damage or not | | |
| Flowing Cut, Tumble | They add free tiles to the walk budget and make walking draw no opportunity attacks for the rest of the turn (`Unit.free_walk`, the Dagger's rule) | Walking stays the player's own move | The free walk feels too long |
| Flowing Cut's walk | Given whether the strike hits or not | "Strike, then walk" | |
| Running Shot | With the Stride met, it has Advantage; its weapon's condition doesn't count | "Moving gives Advantage instead of the weapon's position" | |
| Nick | A hit adds 1 Armor Shred on top of what the hit itself builds | "Builds a stack as a full hit would" | Stacks build too fast (power budget rule 3) |
| Needle Rain | A DEX save; a unit that fails takes the damage and gains 1 Shred | | |
| Harry | Spends on every enemy within the radius that has stacks; one with none is untouched | Like the Sentinel's Challenge | |
