# Backlog: Assassin skills

Ideas gathered with the owner on 2026-11-08, from AI brainstorms run with `docs/prompts/skill_ideas_assassin.txt`. **Not built, and not tiered yet:** each idea still needs its rank, costs and tiers, as in `docs/backlog/vanguard_skills.md`. The game's Assassin skills today are in `docs/combat/skill_list.md`. New statuses and mechanics are in `docs/backlog/statuses.md`.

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
