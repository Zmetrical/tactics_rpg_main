# Backlog: Mender skills

Ideas gathered with the owner on 2026-11-09: Claude's 60 proposals from `docs/prompts/skill_ideas_mender.txt`, cut to the best 20. **Built 2026-11-12** to the tiered proposal below (`docs/decisions/combat/2026-11-12-mender-skills.md`). Mend and Cleanse are cut; Battle Hymn and Soft Mend stay. The game's Mender skills are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Mender: the enchanter. It heals, cleanses and buffs allies with growing, living things. Unlike the Tidecaller, it mends after the hit.

## Rework (owner, 2026-11-15): the enchanter, links and cocoons

**Built 2026-11-15** to the proposal below, which the owner approved (`docs/decisions/combat/2026-11-15-verdant-rework.md`). The owner replaced the kit on 2026-11-15. The owner gave the numbers; the readings are Claude's proposal, for the owner's check.

**Identity (owner):** the enchanter. Mid range (4), one target plus a small Grove, allies first (the Grove also heals enemies), heals over time and held heals, cooldowns about 2, WIS magic that heals HP.

**Owner's answers of 2026-11-15:** Heal Link is Kindred Link's rule; the second Cocoon line is the Cocoon row. Soft Mend (Lume's) and Battle Hymn (the Divine role's Instant) are replaced. The War Priest uses Kindred Link in place of Triage.

**Kept, unchanged:** Grove, Bloom Burst, Pollen Lift, Graft, Ward Seed, Wilt, Thorn Prick, Extend. **Cut:** Root Mend, Triage, Mend Chain, Bud, Regrowth, Purge, Absorb Affliction, Rescue Bloom, Last Leaf, Quickening, Empower, Lifebond, Soft Mend, Battle Hymn.

### New skills, the full list

| Skill | Category | Rank | AP | Energy | Cooldown | Range | Base | Tiers raise |
|---|---|---|---|---|---|---|---|---|
| Cocoon | Guard | 2 | 2 | 2 / 3 / 4 | 4 | 1 | An adjacent ally goes into a cocoon: off the board, it can't be hurt or targeted, restores 1d4 at each of its turn starts and can't act. Use again (1 AP) to place it on a free tile within 3 | Placement range 3 / 4 / 5 |
| Kindred Link | Heal | 1 | 1 | 1 / 2 / 3 | 2 | 4 | An ally restores 1d6 now and is linked to you until your next turn: while within 4 of you it restores 1d4 at the start of each of its turns, and you have +2 AC. Beyond 4 the link breaks. While linked, your other healing also heals it for half (Heal Link) | Heal 1d6 / 1d8 / 1d10 |
| Moonglow | Heal | 2 | 2 | 2 / 3 / 4 | 4 | Self, radius 3 | Every ally within 3, you included, gains Healing: it restores 1d4 at the start of each of its next 2 turns | Healing 1d4 / 1d6 / 1d8 |
| Leaf Leap | Mobility, Heal | 2 | 1 | 1 / 2 / 3 | 2 | 3 | Leap up to 3 tiles, no opportunity attacks. You restore 1d6, allies within 1 of where you land 1d4, and the first ally within 3 is pulled 2 tiles toward you. While channeling your Grove you don't leap and the pulse comes from your tile | Leap 3 / 4 / 5 |
| Grove Drift | Bound | 2 | 1 | 1 / 2 / 3 | 2 | 3 | Move your Grove up to 3 tiles; it keeps its remaining duration | Range 3 / 4 / 5 |
| Swift Bloom | Instant | 1 | 1 (2 as a reaction) | 1 | 2 | 4 | [Instant] An ally within 4 restores 1d6. The Divine role's Instant, in place of Battle Hymn | Not tiered |

**Lume's personal skill: Dewdrop** (replaces Soft Mend): an ally within 4 restores 1d4 now and 1d4 more at its next turn start.

### Claude's readings, for the check

- **+2 AC** is +2 Armor, the game's word for it, while the link holds.
- **Cocoon and Pitcher Bloom** share one engine: a unit held off the board.
- **The War Priest** uses Kindred Link, Grasping Roots, Bramble Patch and Rattle.

## Before the rework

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

## Tiered proposal (Claude, 2026-11-12, for the owner's check)

Ranks, costs, cooldowns and tiers for the 20 ideas, to `docs/combat/skill_design.md` rules 7 and 8: only stack payoffs put a bad status on, a tier raises one number (+1 Energy a tier), Ground skills channel (the tier raises the duration). Bound skills work from the Mender's own Grove, at normal AP. Magic: WIS. Cooldowns sit at 2 where they can, so the catalog's 2.3 average holds.

| Skill | Tags | Rank | AP | Energy | Cooldown | Memory | Range | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Grove | Ground | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 | Channel a 2x2 Grove for 20 ticks: any unit ending its turn in it restores 1d4 HP, enemies too | 30 ticks | 40 ticks | Duration |
| Bloom Burst | Restore, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Your Grove | Every ally in your Grove restores 1d6 HP | 1d8 | 1d10 | Healing |
| Root Mend | Restore, Bound, Instant | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Your Grove | Until your next turn, the next ally in your Grove to drop below half HP restores 1d6 at once | 1d8 | 1d10 | Healing |
| Pollen Lift | Buff, Bound | 2 | 1 | 1 / 2 / 3 | 2 | 2 | Your Grove | Allies in your Grove: their next hit, before their next turn ends, is one die step up | Two steps | Three steps | Steps |
| Triage | Restore | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | The ally with the lowest HP within 4 restores 2d4 | 2d6 | 2d8 | Healing |
| Mend Chain | Restore | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | An ally restores 1d8; then it jumps to the nearest other ally within 2 for half, once | Twice | 3 times | Jumps |
| Bud | Restore, Charged | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 4 | Lands 4 ticks later on a tile: the ally on it restores 2d6. If it moved off, it misses | 2d8 | 2d10 | Healing |
| Regrowth | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally gains Healing: it restores 1d4 HP at the start of each of its next 2 turns | 1d6 | 1d8 | Healing |
| Graft | Restore | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 3 | Move up to 6 of your own HP to an ally | Up to 8 | Up to 10 | HP |
| Purge | Restore | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | Remove an ally's highest-tier bad status | Its 2 highest | Its 3 highest | Statuses |
| Absorb Affliction | Restore | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 | Take an ally's highest-tier bad status onto yourself, one tier lower (a tier I one is gone) | Its 2 highest | Its 3 highest | Statuses |
| Ward Seed | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally can't gain a tier I bad status, through its next turn | Through 2 turns | Through 3 turns | Turns |
| Rescue Bloom | Restore | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 3 / 4 / 5 | Stand a Down ally up at 25% HP from a distance, with no flask | Within 4 | Within 5 | Range |
| Last Leaf | Guard, Instant | 2 | 1 | 1 / 2 / 3 | 3 | 2 | Allies within 3 / 4 / 5 | Until your next turn, the next ally in range that would go Down stays at 1 HP. Once a battle | Within 4 | Within 5 | Range |
| Quickening | Tempo, Bound | 2 | 1 | 1 / 2 / 3 | 3 | 2 | An ally in your Grove | Its next turn comes 5 ticks sooner (within the 10-tick limit) | 7 ticks | 10 ticks | Ticks |
| Empower | Buff | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 3 / 4 / 5 | An ally's next tiered skill counts one tier higher, at the cost of its own | Within 4 | Within 5 | Range |
| Extend | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally's good statuses each last 1 more turn | 2 more | 3 more | Turns |
| Lifebond | Buff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 4 | An ally's hits restore 1 HP to it, through its next turn | 2 HP | 3 HP | HP |
| Wilt | Stack payoff | 1 | 2 | 1 / 2 / 3 | 2 | 1 | 5 | 1d6. Spends every Fracture: Wilted I at 1-2, Wilted II at 3 or more | 1d8 | 1d10 | Damage |
| Thorn Prick | Spell | 1 | 2 | 0 / 1 / 2 | 1 | 1 | 4 | 1d4; its Base earns a pip of Energy like a weapon strike | 1d6 | 1d8 | Damage |

- **The open points:** Last Leaf uses the game's once-a-battle count (`Ability.uses_per_battle`). Empower pays the ally's own tier and has cooldown 3, so it can't make Tier 3 cheap every turn. Quickening is Bound to the Grove, which sets it apart from the Skirmisher's Call the Cue, and shares the 10-tick limit. Purge deletes the worst; Absorb Affliction carries it, one tier lower.
- **Statuses** (`docs/backlog/statuses.md`): Wilted I / II (healing it receives is halved / does nothing, through its next turn), Healing, Lifebond, Ward Seed, Empowered, Pollen.
- **Healing's cost** (the power budget): every heal here is Bound, delayed, conditional, paid in HP, or small.

## Bench

Germinate (a seed heals whoever stands on its tile 6 ticks later, enemy or ally), Overflowing Life (healing past max hurts enemies next to the ally), Twinroot (healing one linked ally heals the other for half), Barkskin (+2 AC), Spore Mark (a payoff: hits on it heal the attacker's allies next to it), Second Sprout, Verdant Path, Seed Step, Scour, Shared Strength, Vine Pull, Shelter, Vital Surge, Thrive, Fertile Ground.

## Open

- **Last Leaf** is "once a fight". The game tracks nothing per fight for skills yet.
- **Empower** makes a tier free. Check it against tier costs: it shouldn't be a cheaper way to reach tier 3 every turn.
- **Quickening** moves an ally's turn sooner, like the Skirmisher's Call the Cue. Keep one in the game, or give each a different condition.
- **Absorb Affliction and Purge** both remove a bad status; one moves it to the Mender, one deletes the worst.
- **Healing** must not undo a whole enemy turn for free (`docs/direction/power_budget.md`): each heal here has a cost, a delay, a condition or a limit.
