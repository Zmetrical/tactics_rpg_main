# Deadeye skills: decisions

Owner's answers of 2026-11-11 on building the Deadeye ideas (`docs/backlog/deadeye_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog, as written | | Playtests |
| Three payoffs (owner) | All three built: Sighted Shot, Suppressing Fire, Foul the Reflex | | Rattled II does nothing new: every unit already reacts at most once a round. Redesign it, or cut Foul the Reflex |
| Aimed Shot, Headshot, Pin Shot (owner) | Cut. Technique enemies have no role Instant now; the Crossbowman uses Sighted Shot | | A Technique role Instant is chosen |
| Personal shots | Quick Shot (Wren) and Snap Shot (Ness) stay: they are recruits' own, not the Deadeye's set | | |
| Slow Draw's draw | The tier is the draw: 3 / 6 / 9 ticks for one / two / three die steps up. Choosing the draw is choosing the tier | The backlog's open limit, with no new aim step | |
| Bullseye Line | Every unit on the straight line toward the aim, to the first wall or edge; the first takes the full hit, the rest the tier's share | | |
| Quarry, Unbroken Aim | The Quarry is the enemy the Deadeye damaged last, by any skill. Each Unbroken Aim on it adds to the streak; walking or damaging another enemy resets it. Shot n adds 2 x (n - 1), up to the tier's most | | |
| Settled | The unit hasn't paid for a walk this turn (`Unit.moved`). Sidestep doesn't pay, so it keeps it | | |
| Sidestep's opportunity attacks | Its step walks the path like a walk, so leaving an enemy's side draws the attack | The backlog | |
| Sunder Bolt | Damage capped at the target's Physical Armor before it lands; the AI counts no more than that | The backlog's open AI question | |
| Snap Interrupt | Adds its ticks to the target's pending charge | | |
| Planted | Lasts until its holder pays for a walk, for Bow and Crossbow attacks and shot skills | | |
| Spotter | The Deadeye keeps a list of its Spotters; the bonus counts while the Spotter status holds and the target is within 2 of it | | |
