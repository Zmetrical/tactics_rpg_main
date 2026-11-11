# Backlog: Assassin skills

Ideas gathered with the owner on 2026-11-08, from AI brainstorms run with `docs/prompts/skill_ideas_assassin.txt`. **Built 2026-11-11, all 17,** to the tiered proposal below, which the owner approved (`docs/decisions/combat/2026-11-11-assassin-skills.md`). The game's Assassin skills today are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

The Assassin: in and out. It kills one fragile target from the right spot, then gets away. Unlike the Skirmisher, it waits for the one hit that counts.

17 ideas, the full list after merging the duplicates.

| Skill | Category | Effect |
|---|---|---|
| Smokescreen | Ground | Channel Smoke over a target area. It lasts while you channel, so you can walk but not strike until you let it go |
| Vanish | Mobility | Move to any Smoke tile within range without drawing opportunity attacks |
| Lurk | Buff | While standing in Smoke, you meet your wielded weapon's Advantage condition |
| Shadowstep | Mobility | Step to the free tile behind an enemy within 3 tiles, with no opportunity attacks. Sets up the Dagger's behind condition |
| Slip the Net | Mobility, Instant | When an enemy steps next to you, walk 2 tiles away with no opportunity attacks |
| Evade | Guard, Instant | When a melee attack targets you, spend 1 Energy: it rolls with Disadvantage |
| Exploit | Weapon strike | If it hits an Exposed I or Restrained I target, refund 1 AP. Once per turn |
| Isolate | Displacement | Pull an enemy 1 tile away from its allies. Sets up the Sword's "no one else next to the target" |
| Seam Strike | Weapon strike | Deals more the more of the target's Physical Armor is gone. Cashes in your own or a teammate's earlier armor-breaking |
| Ambush | Weapon strike, Instant | When an enemy steps into a tile you are facing, make a melee attack against it |
| Bide | Tempo | Delay your turn so you act right after a chosen enemy |
| Pass the Baton | Tempo | Swap turn-order slots with an ally, so its setup and your strike come back to back |
| Clipped Tendon | Stack payoff | Spends Armor Shred for Dragging: 1-2 stacks Dragging I, 3-4 Dragging II, 5 Dragging III |
| Spoil the Guard | Stack payoff | Spends Armor Shred for Stiff Neck: 1-2 stacks Stiff Neck I, 3 or more Stiff Neck II. A flank you took stays a flank |
| Slip the Reflex | Stack payoff | Spends Armor Shred for Flat-Footed: 1-2 stacks Flat-Footed I, 3 or more Flat-Footed II. You can walk away from it freely |
| Pendulum | Hybrid (Weapon strike, Mobility) | Mark your tile as an anchor, walk to the target and strike it, then return to the anchor for free |
| Pivot Throw | Displacement | Swap tiles with an adjacent enemy; it ends on your old tile, facing away from you |

## Tiered proposal (Claude, 2026-11-11, for the owner's check)

Ranks, costs, cooldowns and tiers for the 17 ideas, to the rules in `docs/combat/skill_design.md` rule 7: only stack payoffs put a status on, a skill does what its idea says, and a tier raises one number (+1 Energy a tier; a weapon strike's Base costs 0 and earns a pip). "Weapon" dice are the wielded weapon's (`Rules.dice_of`). Every physical skill needs a Dagger or Sword.

| Skill | Category | Rank | AP | Energy | Cooldown | Memory | Range | Roll | Base | Tier 2 | Tier 3 | Tiers raise |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Smokescreen | Ground | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 4 | None | Channel Smoke on a tile and the 4 around it for 20 ticks. You can walk but not strike while it holds | 30 ticks | 40 ticks | Duration (the channeled-ground rule) |
| Vanish | Mobility | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 4 / 5 / 6 | None | Move to a Smoke tile within 4, with no opportunity attacks | Within 5 | Within 6 | Range |
| Lurk | Buff | 1 | 1 | 1 / 2 / 3 | 3 | 1 | Self | None | Through your next turn, while you stand in Smoke you meet your weapon's Advantage condition | Through 2 turns | Through 3 turns | Turns |
| Shadowstep | Mobility | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 3 / 4 / 5 | None | Step to the free tile behind an enemy within 3, with no opportunity attacks | Within 4 | Within 5 | Range |
| Slip the Net | Mobility, Instant | 2 | 1 (2 as a reaction) | 1 / 2 / 3 | 2 | 2 | Self | None | When an enemy steps next to you, walk 2 tiles away with no opportunity attacks | 3 tiles | 4 tiles | Tiles walked |
| Evade | Guard, Instant | 1 | 1 (2 as a reaction) | 1 / 2 / 3 | 2 | 1 | Self | None | When a melee attack targets you, it rolls with Disadvantage | The next 2 melee attacks before your next turn | The next 3 | Attacks |
| Exploit | Weapon strike | 1 | 2 | 0 / 1 / 2 | 2 | 1 | Weapon | Attack | Weapon dice. On a hit against an Exposed I or Restrained I target, 1 AP back, once a turn | One step up | Two steps up | Damage |
| Isolate | Displacement | 1 | 1 | 1 / 2 / 3 | 2 | 1 | 1 | Attack | Pull an adjacent enemy 1 tile away from its allies | 2 tiles | 3 tiles | Tiles moved |
| Seam Strike | Weapon strike | 2 | 2 | 0 / 1 / 2 | 2 | 2 | Weapon | Attack | Weapon dice, +1% for each 2% of the target's Physical Armor gone, up to +30% | Up to +40% | Up to +50% | The most it adds |
| Ambush | Weapon strike, Instant | 2 | 2 (3 as a reaction) | 0 / 1 / 2 | 3 | 2 | 1 | Attack | When an enemy steps onto the tile you face, strike it with weapon dice | One step up | Two steps up | Damage |
| Bide | Tempo | 1 | 1 | 1 / 2 / 3 | 3 | 1 | 4 / 6 / 8 | None | End your turn; your next one comes right after the chosen enemy's | Enemy within 6 | Within 8 | Range |
| Pass the Baton | Tempo | 2 | 1 | 1 / 2 / 3 | 3 | 2 | 3 / 5 / 7 | None | Swap turn-order places with an ally | Ally within 5 | Within 7 | Range |
| Clipped Tendon | Stack payoff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Weapon | Attack | Weapon dice one step down. Spends every Armor Shred: Dragging I / II / III at 1-2 / 3-4 / 5 | Weapon dice | One step up | Damage |
| Spoil the Guard | Stack payoff | 2 | 2 | 1 / 2 / 3 | 2 | 2 | Weapon | Attack | Weapon dice one step down. Spends every Armor Shred: Stiff Neck I at 1-2, II at 3 or more | Weapon dice | One step up | Damage |
| Slip the Reflex | Stack payoff | 1 | 1 | 1 / 2 / 3 | 2 | 1 | Weapon | Attack | Weapon dice one step down. Spends every Armor Shred: Flat-Footed I at 1-2, II at 3 or more | Weapon dice | One step up | Damage |
| Pendulum | Weapon strike, Mobility | 2 | 2 | 1 / 2 / 3 | 3 | 2 | 2 / 3 / 4, then weapon | Attack | Walk up to 2 tiles to strike with weapon dice, then return to where you started, free | 3 tiles | 4 tiles | Walk |
| Pivot Throw | Displacement | 2 | 1 | 1 / 2 / 3 | 2 | 2 | 1 / 2 / 3, straight line | Attack | Swap tiles with an enemy next to you; it ends facing away from you | Within 2, in a line | Within 3 | Range |

- **Dragging, Stiff Neck and Flat-Footed** are from `docs/backlog/statuses.md`: Dragging I-III (next turn 10 / 20 / 40 ticks later, a boss gets II), Stiff Neck I-II (turns once / not at all), Flat-Footed I-II (no opportunity attacks / no reactions at all).
- **Concealed** (`docs/backlog/statuses.md`): a unit that starts its turn in Smoke walks without drawing opportunity attacks until it attacks or the turn ends. Ground, both sides.
- **Cooldowns** average 2.35 over the 17. With the rest of the catalog the average stays near 2.3, the limit `energy_economy_test` checks.

## Balanced before adding (2026-11-08)

| Idea | Was | Now | Why |
|---|---|---|---|
| Evade | Step to a free tile, and the attack misses | The attack rolls with Disadvantage | A sure dodge skips AC and hit chance; the game keeps a miss possible but never certain. Moving away is Slip the Net's job |
| Exploit | Refunds its whole AP cost on Exposed or Restrained | Refunds 1 AP, once per turn | A whole refund makes the hit free and repeatable. 1 AP is half an attack, the most one source gives back (`docs/direction/power_budget.md` rule 2) |
| Concealed (status) | No opportunity attacks, and walk through enemies | No opportunity attacks while walking, until you attack or your turn ends. It comes from starting your turn in Smoke, for both sides | Walking through enemies makes position stop mattering. As ground, enemies in Smoke get it too |

## Merged or moved

| Idea | Went to | Why |
|---|---|---|
| Smoke Cloak | Smokescreen | Both make Smoke |
| Vault | Shadowstep | Both get you to the far side of an enemy |
| Swift Reflexes | Bide | Both make you act right after someone |
| Hollow Out | Seam Strike | Both reward missing Armor; Seam Strike scales |
| Hidden Blade, Lone Wolf Lunge, Premeditate, Patience | Cut | Too many cheaper attacks and "waiting pays" skills; Exploit keeps the idea |
| Patient (status) | Cut | With Patience |
| Hit and Run, Tumble, Running Cut | `docs/backlog/skirmisher_skills.md` | Keep moving and hit every turn: the Skirmisher's identity |

## Open

- **Smokescreen is channeled** (`docs/combat/skill_design.md`, rule 8): while it holds the Smoke, the Assassin can walk but not attack. Vanish and Lurk are the skills that make that worthwhile: walk into the Smoke, let it go, then strike.

- **Lurk** is strong: Smoke counts as any weapon's position. Smoke also hides the enemy, so check the pair Smokescreen and Lurk in `combat_preview`.
- **Ambush and facing:** the game turns units to face their last move or attack. Ambush and Pivot Throw need facing to stay readable on the board.
