# Backlog: Mender skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_mender.txt`, cut to the best 20. **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Mender skills today are Mend, Cleanse, Battle Hymn and Soft Mend (`docs/combat/skill_list.md`). New statuses and mechanics are in `docs/backlog/statuses.md`.

The Mender: the enchanter. It heals, cleanses and buffs allies with growing, living things. Unlike the Tidecaller, it mends after the hit.

**How it plays:** it channels a Grove and heals and buffs from it with Bound skills, or works without it: timed heals (Bud, Regrowth), cleanses by tier, and buffs that make an ally's next move count. The player is underpowered on purpose, so its healing has a cost or a delay.

20 ideas, the full list.

| Skill | Tags | Effect |
|---|---|---|
| Grove | Ground | Channel blooming growth on a 2x2. Any unit ending its turn inside restores 1d4 HP, enemies too: keep them out of it |
| Bloom Burst | Restore, Bound | Every ally in your Grove restores 1d6 HP |
| Root Mend | Restore, Bound, Instant | When an ally in your Grove drops below half HP, it restores 1d6 |
| Pollen Lift | Buff, Bound | Allies in your Grove: their next hit is one damage step up |
| Triage | Restore | Heal the ally with the lowest HP within 4 for 2d4 |
| Mend Chain | Restore | Heal an ally, then the heal jumps to the nearest other ally within 2 for half |
| Bud | Restore, Charged | A heal that lands 4 ticks later, bigger (2d6). If the ally moves off the tile, it misses |
| Regrowth | Buff | An ally gains Healing: it restores 1d4 HP at the start of each of its next 2 turns |
| Graft | Restore | Move up to 6 of your own HP to an ally |
| Purge | Restore | Remove an ally's highest-tier bad status |
| Absorb Affliction | Restore | Take an ally's bad status onto yourself, one tier lower |
| Ward Seed | Buff | An ally can't gain a tier I bad status, through its next turn |
| Rescue Bloom | Restore | Rescue a Down ally from up to 3 tiles away |
| Last Leaf | Guard, Instant | When an ally would go Down, it stays at 1 HP instead. Once a fight |
| Quickening | Tempo | An ally's next turn comes 5 ticks sooner |
| Empower | Buff | An ally's next tiered skill counts as one tier higher |
| Extend | Buff | An ally's good statuses each last one more turn |
| Lifebond | Buff | An ally's hits restore 1 HP to it, through its next turn |
| Wilt | Stack payoff | Spends Fracture: 1-2 stacks Wilted I, 3 or more Wilted II |
| Thorn Prick | Spell | Small damage. It earns Energy for the Mender's other skills |

## Bench

Germinate (a seed heals whoever stands on its tile 6 ticks later, enemy or ally), Overflowing Life (healing past max hurts enemies next to the ally), Twinroot (healing one linked ally heals the other for half), Barkskin (+2 AC), Spore Mark (a payoff: hits on it heal the attacker's allies next to it), Second Sprout, Verdant Path, Seed Step, Scour, Shared Strength, Vine Pull, Shelter, Vital Surge, Thrive, Fertile Ground.

## Open

- **Last Leaf** is "once a fight". The game tracks nothing per fight for skills yet.
- **Empower** makes a tier free. Check it against tier costs: it shouldn't be a cheaper way to reach tier 3 every turn.
- **Quickening** moves an ally's turn sooner, like the Skirmisher's Call the Cue. Keep one in the game, or give each a different condition.
- **Absorb Affliction and Purge** both remove a bad status; one moves it to the Mender, one deletes the worst.
- **Healing** must not undo a whole enemy turn for free (`docs/direction/power_budget.md`): each heal here has a cost, a delay, a condition or a limit.
