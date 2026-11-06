# Fighter line skills: decisions

Owner's 15-skill set for the Fighter line (Fighter, Knight, Champion; the Warrior discipline), 2026-11-07, built the same day. The skills are in `scripts/skills/skill_catalog.gd` and listed in `docs/combat/skill_design.md`, "Skills in the game". Rows marked **assumed** were chosen by Claude while building and are open to change.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| The set | Kept: Anchor Smash, Shockwave Slam. Reworked: Lunge. New: Hamstring, Pounce, Break Open, Haymaker, Run Down, Skullsplitter, Shove, Stagger, Pin Down, Punish, Challenge, Take the Place | Owner's table | Playtests |
| Leaping Strike | Becomes Lunge, same numbers plus +25% on a Restrained target. Its old id still finds Lunge (`SkillCatalog.RENAMED`) | Owner's answer | |
| Cut | Iron Rebuke | Not in the owner's set | |
| Kept outside the 15 | Counter Cut and Brace, the Warrior instants. Enemies use them as reactions too | Owner's answer | |
| Personal skills | Shield Bash (Bram) kept. Wide Cut (Hild) reworked into the 2-tile push. Hook Cut (Bracken) reworked into a 1-tile pull, range 2 | Owner's answer | |
| Wide Cut's numbers | **Assumed:** Shove's numbers with a 2-tile push: 1d6, 2 AP, 0 Energy, cooldown 2 | The owner gave only its card | |
| Missing names | Fortify, Rend Plate, Guard Break, Duel and Flint Strike were named in pairings but not given. Left out | Owner's answer | The owner writes them |
| Weapons | Challenge and Take the Place need a MELEE weapon, like every physical Warrior skill | The class-weapon test requires a weapon on every physical skill | |
| Pounce landing | **Assumed:** it lands on the free tile next to the target that is nearest the user (none: the skill can't be used). The landing shows no slide yet | The owner's "where do I land" would need a second aim step | A landing aim step is built |
| Challenge | Reuses Challenger's Mark's Challenged status, at a fixed 25%, one Challenge at a time per user | The owner's card is the item's core | |
| Take the Place | A straight row or column, up to 3 tiles, nothing between. Both units slide | "In a clear line" | |
| Stagger | Reuses Sandglass Rivet's SPD cut, so the bigger cut counts, not the sum | The owner's row says so | |
| Cooldowns | Owner chose to lower some: Hamstring, Haymaker, Stagger and Punish go from 3 to 2. The catalog average is back to about 2.27, under the 2.3 that `energy_economy_test` allows | The AP and Energy decision: "2 turns on average" | More skills raise the average again |
| Who uses it | "Knight" and "Champion" in the owner's table are fit, not gates: every Warrior class can learn every skill its ranks allow | The prompt allowed fit by armor and Move | A skill should be locked to one promotion |

## Open / deferred
- The AI scores damage, so it won't use Challenge or Take the Place, and it doesn't value pushes, pulls or SPD cuts from skills.
- `balance_sim` has not been run on the new set, and none of it has been tried in `scenes/run/combat_preview.tscn`.
