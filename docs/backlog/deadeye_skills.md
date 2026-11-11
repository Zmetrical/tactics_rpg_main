# Backlog: Deadeye skills

Ideas gathered with the owner on 2026-11-08, from Claude's proposals and an AI brainstorm run with `docs/prompts/skill_ideas_deadeye.txt`. **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Deadeye skills today are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Deadeye: the marksman. It stays put and deals high damage. Unlike the Pathfinder, it wins by not moving.

12 ideas, the full list after merging the duplicates.

| Skill | Category | Effect |
|---|---|---|
| Bullseye Line | Weapon strike | Crossbow. Fires down your Sightline: the first unit takes the hit, each unit behind it takes half. Allies in the line too |
| Slow Draw | Weapon strike, Charged | A charged shot at a tile where you choose how long to draw (Drawn Time). Each extra tick adds damage, and the enemy sees the tile the whole wait |
| Unbroken Aim | Weapon strike | Damage grows each time you shoot your Quarry again while Settled. It resets when you shoot someone else or walk |
| Double Nock | Weapon strike | Two hits on one target, each for half damage. Each builds its own stack |
| Sunder Bolt | Weapon strike | A heavy shot that only wears down Physical Armor and never reaches HP. Damage past the Armor is lost, which sets up allies who hit HP |
| Snap Interrupt | Weapon strike, Tempo | A shot at a unit that is charging a skill. Its charge lands a few ticks later |
| Sidestep | Mobility | One step to an adjacent tile that doesn't count as walking, so you stay Settled. Leaving an enemy's side still draws an opportunity attack |
| Plant Your Feet | Buff | You gain Planted |
| Spotter's Call | Buff | An ally within 4 tiles gains Spotter |
| Sighted Shot | Stack payoff | Spends Armor Shred: 1-2 stacks Sighted I, 3-4 Sighted II, 5 Sighted III. The whole party hits it more often |
| Suppressing Fire | Stack payoff | Spends Armor Shred: 1-2 stacks Suppressed I, 3-4 Suppressed II, 5 Suppressed III |
| Foul the Reflex | Stack payoff | Spends Armor Shred: 1-2 stacks Rattled I, 3-4 Rattled II, 5 Rattled III |

## Merged, cut or moved (2026-11-08)

| Idea | Went to | Why |
|---|---|---|
| Through-and-Through | Bullseye Line | Both pierce a line |
| Settle | Sidestep | Both step without breaking standing still |
| Long Breath, Ranging Shot | Unbroken Aim | Damage for waiting, and a bonus for the same target again |
| Far Shot, Hawk's Reach | Plant Your Feet | All three change range; Planted rewards staying put |
| Jar the Charge | Snap Interrupt | Both delay a charge; Snap Interrupt needs no stacks |
| Spoil the Aim | Suppressing Fire | Both cut the enemy's offense |
| Killing Line, Overwatch | `docs/backlog/pathfinder_skills.md`, later merged into Interdict Shot | Overwatch is the Pathfinder's tool |
| Vantage Shift, Hold Them Off, Intercept | `docs/backlog/pathfinder_skills.md` | Moving and peeling are the Pathfinder's job |
| Lend an Eye, Puncture | `docs/backlog/pathfinder_skills.md`; Puncture was later cut there | The owner moved them to the Pathfinder |

## Open

- **Three payoffs** (Sighted, Suppressed, Rattled) is more than the Deadeye's damage job needs. Keep two if the set runs long.
- **Sunder Bolt** never reaches HP: check that the AI understands a shot that can't kill.
- **Slow Draw's limit:** how many extra ticks, and how much damage each adds, so it stays under the damage ceilings.
