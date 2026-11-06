# Weapon-variant items remade: decisions

Owner's review of 2026-11-07, asked to be built. It changes `docs/decisions/party/2026-11-06-weapon-variant-items.md` where they differ. The design is in `docs/inventory/item_design.md`, "Weapon-variant items". Rows marked **assumed** were chosen by Claude while building and are open to change. All numbers are starting values.

For scale, from the review: a base hit is about 1d8+1, an attack costs 2 of 4 AP, and enemies have 10 to 32 HP (bosses 85). So +6 is nearly +80% on a hit.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Counting | One action counts once, for its target only: the enemy on the aimed tile, else the first enemy hit | An Axe swing on 3 enemies gave Fury Engine 6 stacks and fired Stormcoil almost every swing | |
| Cleaves and echoes | Build no stacks (Focus, Stormcoil, Sundering Chain, Reaper's Meter). Flat bonuses shrink with their fraction | A 40% cleave with +10 stacks was nearly a full hit | |
| Currencies | Each item pays out in something different | Fury, Reaper's Meter and Ember Edge all added flat damage; Stormcoil, Cleaver Teeth and Twinstrike all meant "hit more enemies". That failed rule 6's "pairs" and "no item strictly better" | |
| Fury Engine | Remade as **Focus Engine**: landed hits in a row on one enemy give +2 each against it, up to +8. Another enemy or a drop starts again. The target shows Focused. No walking cost | The boss-killer. Fury capped in one or two Heavy swings and its walking cost rarely mattered | |
| Focus group lines | Light: first hit each turn gives 2 (3 with the condition). Heavy: 2 with the condition. Ranged: a new target keeps half. Staff: spells only (2 with the condition) | The review's lines. **Assumed:** Heavy's "counts once per swing" is now the core rule for all, so Heavy got the condition line instead | Heavy reads weak |
| Focus details | **Assumed:** a miss on the focused enemy keeps the stacks; only a landed hit on another enemy resets. Two units focusing one enemy: it shows the latest count | "Consecutive" read as consecutive targets, not consecutive rolls, so a miss isn't punished twice | Players read it the other way |
| Reaper's Meter | +1 damage a drop, up to +4. The first drop each turn gives back 1 AP. Going Down loses every stack. No accuracy penalty. Group lines kept | The pack-killer: pays in tempo. The -5% was too small to matter | |
| Stormcoil | Every third landed attack stores a charge, up to 2. A landed hit with another enemy within reach of its target spends one and arcs | Makes the player line up a cluster; a lone boss no longer wastes it | Arcs are too strong against Plate (they skip Physical Armor) |
| Stormcoil Dagger | **Assumed:** "every second hit from behind" became "an attack from behind counts as two" | Same speed, fits the stored-charge count | |
| Ember Edge | Kept. Its lit state now shows on the unit | The review's best-designed item | |
| Twinstrike Bracer | Ranged repeat 40%, not 60% | Bow and Crossbow meet their trigger most turns | |
| Twinstrike melee threshold | **Assumed:** stays 2 tiles until checked in `combat_preview.tscn` | The review said to check first, then lower to 1 tile if melee can't trigger after engaging | The check shows melee can't trigger it |
| Cleaver Teeth Spear | The enemy just past the end of the line, at 50% | The Spear's line already hits every tile up to its range, so "the enemy behind the target" was usually already hit and got nothing | |
| Cleaver forecast | The forecast names the enemies it would also hit | The review's ask | |
| Spellsurge Crown | Owner confirmed on 2026-11-07: a skill or spell that costs 2 or more Energy deals +25% (+35% on a staff with its condition). A tier counts toward the cost, read before discounts. No weapon tax. Light and Heavy: after such a skill, the next weapon attack this turn deals +2. Ranged: +1 skill range | The review asked for "spells cast at Tier 2 or 3". Only the sample Aeromancy spells have tiers, and they are off in real play, so that would do nothing in a run. Energy cost is the real-play version of saving up for a big spell | Tiered spells come back into real play |
| Showing it | Focus, Focused, Reaper's Meter, Stormcoil charges, a lit Ember Edge or Spellsurge, and Sundered show in the unit's Status row and the forecast | The review asked for the board. The game has no status markers on the board for any status, so that is a separate UI task | A board status display is built |

## Open / deferred
- The Hollow Thought's "first tier-up each turn costs 1 less Energy" also only works on tiered spells, so it does nothing in real play today.
- Twinstrike's melee threshold needs the preview check above.
- Stormcoil against Plate, and every number here, need `gear_sim`.
- The AI still doesn't plan around these items, and rivals don't buy them.
