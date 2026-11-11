# Channeled ground: decisions

Owner's design for the Ground skill category, 2026-11-08. **Not built.** The category had been removed earlier that day; this brings it back in a new form. The rules are in `docs/combat/skill_design.md`, rule 8.

The idea: a charged skill waits **before** it lands; a channeled Ground skill lasts **after** it lands. Both show on the tick timeline, so the enemy reads either one the same way.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| What a Ground skill is | A channel: the surface lasts while its caster channels, up to a set number of ticks, then is gone | A surface stops being permanent map clutter and becomes a commitment with a visible end | |
| The caster while channeling | It can't act: no attacks, spells, item actives, reactions or Instants. It can still walk | A big, readable cost. Walking keeps it from being a sitting target | Channels feel too weak to pick |
| Ending early | The caster may stop channeling at the start of its own turn and act normally | Owner confirmed. Without it a short fight wastes the caster | |
| What breaks a channel | The caster dying, or being Stunned III or Silenced III. Being pushed doesn't break it | Owner confirmed. Gives the enemy an answer: reach the caster. Being pushed doesn't break it, since the caster may move anyway | |
| Durations | Ticks for everything: channeled surfaces, and map ground and the surfaces grounds make when they react. Today map ground lasts in turns (`Battlefield.LASTS`) | One timeline the whole board reads on | |
| Surface damage | A small fixed amount, 1d4 at most; what it does depends on the surface | A Ground skill's job is shaping where units go, not damage | |
| Statuses | While a unit stands in a surface, it may have that surface's own tier I status (Wet I in water, Obscured I in smoke) | Ground affects both sides, so it isn't a skill putting a status on; rule 7 still holds for skills | |
| What the tier raises | The duration, in ticks | One number a tier, as every skill | |
| One at a time | A caster holds one channel at a time | Keeps one unit from covering the map | |
| Other skills | Any skill may channel, not only Ground (2026-11-09). A Ground skill always does | The owner's Thunder Orb channels while its orb is out | |
| Bound | A new tag, like Instant (2026-11-09). A Bound skill is used only while channeling, from a tile of the caster's own channeled surface, and doesn't break the channel. "Bound, Instant" works as a reaction while channeling | Water attacks from the water it holds: the owner's Water Tentacle | |

## Open

- **Bound skills' AP:** normal AP, or cheaper since the caster is locked into channeling. And whether to cap them at one a turn.

- **Today's fire deals 1d6** on entry and at turn start. Channeled fire would be 1d4; decide whether map fire drops to 1d4 too.
- **The AI** has to know that hitting a channeler ends its surface, and when to stop its own channel.
