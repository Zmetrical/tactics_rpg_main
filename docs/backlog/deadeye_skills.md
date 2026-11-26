# Backlog: Deadeye skills

Ideas gathered with the owner on 2026-11-08, from Claude's proposals and an AI brainstorm run with `docs/prompts/skill_ideas_deadeye.txt`. **Built 2026-11-11, all 12,** to the tiered proposal below, which the owner approved (`docs/decisions/combat/2026-11-11-deadeye-skills.md`). The game's Deadeye skills today are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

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

## Additions (owner, 2026-11-15)

**Built 2026-11-15:** Returning Bolt and Barrage Stance, to the owner's numbers (`docs/decisions/combat/2026-11-15-ranger-additions.md`). Returning Bolt replaces Bullseye Line, which overlapped it (owner). Full list of this batch.

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 12 ideas, to `docs/combat/skill_design.md` rule 7: only stack payoffs put a status on, a skill does what its idea says, and a tier raises one number (+1 Energy a tier; a weapon strike's Base costs 0 and earns a pip). "Weapon" dice and range are the wielded weapon's. Every skill needs a Bow or Crossbow unless it names one.

**Settled:** the unit hasn't walked this turn. **Quarry:** the enemy it damaged last. **Sightline:** the straight line of tiles from it to the first wall or map edge.

| Skill | Category | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Bullseye Line | Weapon strike | 2 | 2 | 0 / 1 / 2 | 3 | 2 | Sightline | Attack, each unit | Crossbow. Fires down a Sightline: the first unit takes weapon dice, each behind it 50%. Allies too | 65% | 80% | The share behind |
| Slow Draw | Weapon strike, Charged | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon, a tile | Attack | Draw for 3 ticks, then shoot the tile for weapon dice one step up. The tile shows the whole wait | 6 ticks, two steps up | 9 ticks, three steps up | Draw (the tier is the chosen draw) |
| Unbroken Aim | Weapon strike | 1 | 2 | 0 / 1 / 2 | 1 | 1 | Weapon | Attack | Weapon dice, +2 for each shot in a row at your Quarry while Settled, at most +4. Walking or another target resets it | At most +6 | At most +8 | The most it adds |
| Double Nock | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | 2 | Weapon | Attack, twice | Two shots at one target, each 50% of weapon dice; each builds its own stacks | 60% each | 70% each | Share |
| Sunder Bolt | Weapon strike | 2 | 2 | 0 / 1 / 2 | 3 | 2 | Weapon | Attack | Weapon dice one step up, only to Physical Armor: what is past it is lost | Two steps up | Three steps up | Damage |
| Snap Interrupt | Weapon strike, Tempo | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | Attack | Weapon dice at a unit charging a skill; its charge lands 3 ticks later | 5 ticks | 7 ticks | Delay |
| Sidestep | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 1 / 2 / 3 | None | Step to a free tile next to you; it doesn't count as walking, so you stay Settled. Leaving an enemy's side still draws an opportunity attack | Within 2 | Within 3 | Range |
| Plant Your Feet | Buff | 1 | 1 | 1 / 2 / 3 | 3 | 1 | Self | None | Planted: your shots reach +2 tiles until you walk | +3 | +4 | Range added |
| Spotter's Call | Buff | 2 | 1 | 1 / 2 / 3 | 3 | 2 | An ally within 4 | None | Spotter through its next turn: your shots at enemies within 2 of it get +10% to hit | +15% | +20% | Hit bonus |
| Sighted Shot | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | Weapon | Attack | Weapon dice one step down. Spends every Armor Shred: Sighted I / II / III at 1-2 / 3-4 / 5 | Weapon dice | One step up | Damage |
| Suppressing Fire | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Weapon | Attack | Weapon dice one step down. Spends every Armor Shred: Suppressed I / II / III at 1-2 / 3-4 / 5 | Weapon dice | One step up | Damage |
| Foul the Reflex | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Weapon | Attack | Weapon dice one step down. Spends every Armor Shred: Rattled I / II / III at 1-2 / 3-4 / 5 | Weapon dice | One step up | Damage |

- **Slow Draw's limit** (an open question): the tier is the draw. Each 3 ticks of draw is one die step, at most three steps (9 ticks), so the shot stays a weapon hit, never past the damage ceilings.
- **Sunder Bolt and the AI:** its expected damage counts only what the target's Armor can take, so the AI never expects it to kill.
- **Statuses** are from `docs/backlog/statuses.md`: Sighted I-III (+10 / 20 / 30% to hit it), Suppressed I-III (-15% to hit / Disadvantage / can't attack; a boss gets II), Rattled I-III (its Instants one damage step less / one Instant a round / none; a boss gets II), Planted and Spotter.
- **Rattled II is today's rule:** a unit already reacts at most once a round. Rattled II would need a stronger effect, or Foul the Reflex is the payoff to cut (the open question about three payoffs).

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
