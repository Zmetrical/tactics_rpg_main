# Weapon identity: decisions

Asked of the owner on 2026-11-03. Each weapon family has one identity, and it changes where you stand. Where this differs from `docs/decisions/combat/2026-11-02-weapons-and-classes.md`, this file wins. Numbers are starting values. The owner cited Wargroove and Triangle Strategy as the idea, not as a list to copy.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Weapon identity | Each family has an attack form, a weakness and a position condition | Owner: identity for each weapon type, not just stats | Playtests show a family is never picked |
| A met condition gives | Advantage: 2 dice, keep the better, plus a damage step. A crit stays a natural 20 | Keeps the d20 system | Conditions feel too weak |
| Spear and Axe shapes | Hit everyone in them, allies too | Where allies stand becomes a decision, and enemies follow the same rule | Accidents feel unfair |
| Mace push | Built: the target moves 1 tile, and takes 3 damage instead if something blocks it | Connects to the ground system: push into fire or oil | Push is too strong or too swingy |
| Build order | All weapons with AI use, together | Nothing is one-sided at any point | |
| Armor matchup | Unchanged, +25% when strong | Not part of this question | |
| Scope of shapes | A weapon's own attack only. Skills keep their aim, but read the wielded weapon's condition and matchup | A skill's shape is the skill's identity | Skills feel disconnected from the weapon |

## The weapons

| Weapon | How it attacks | Weakness | Advantage when |
|---|---|---|---|
| Sword | 1 tile | None, the all-rounder | No one else is next to the target |
| Spear | Every tile of a straight line, as long as its range | Can't turn corners | An ally is beside you |
| Axe | Arc of 3 tiles in front | Costs 3 AP, not 2 (`docs/decisions/combat/2026-11-03-ap-energy-economy.md`) | 2 or more enemies are next to you |
| Mace | 1 tile, pushes the target back 1 | 5% less accurate | The target's back is against a wall, a rise or a unit |
| Dagger | 1 tile; after attacking, walking away draws no opportunity attack | Low damage | You stand behind the target |
| Bow | Arcs over units, range 2 up | Can't hit next to you | The target is at maximum range |
| Crossbow | A straight line; the first unit in it takes the bolt, range 2 up | Can't fire after moving, or next to you | You shoot from higher ground |
| Staff | A free basic spell of its school, range 4, 2 AP, no Energy (`docs/decisions/combat/2026-11-03-ap-energy-economy.md`) | No opportunity attacks, Disadvantage next to an enemy | The target stands on the school's ground |

## Open / deferred
- **Assumed:** the push bump is 3 damage, and a mace can't push a unit up a rise.
- **Assumed:** a Mace in an opportunity attack doesn't push, so a walk is never interrupted by a moved unit.
- **Assumed:** the Bow's old "didn't move" condition is gone; the Crossbow's "can't fire after moving" takes that role.
- The AI uses shapes, push and stack consumers. It still doesn't throw oil or water to set up later attacks, and it doesn't plan to build stacks first.
- Balance has not been rerun since these changes.
