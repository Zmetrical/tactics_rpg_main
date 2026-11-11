# Skill tiers and tiered statuses: decisions

Owner's answers of 2026-11-11 on the foundations the Vanguard backlog needs (`docs/backlog/vanguard_skills.md`, "What building it needs"), built before any new Vanguard skill. The status rules themselves are in `docs/combat/status_design.md`; the new statuses in `docs/backlog/statuses.md`.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| What this pass builds | Tiers on skills (data, aim, cost, AI), tiered statuses (Slow I to III, Vulnerable I to III, a higher tier replaces a lower one), a stack table per skill, and "needs N stacks" to aim | The core every Vanguard skill sits on. Weapon dice and die steps come with the weapon-strike batch; Challenged I to III with the Sentinel | |
| Today's Vanguard skills | Break Open and Skullsplitter move to their new stack tables now. Their damage tiers wait for weapon dice | A visible in-game check of the stack tables | |
| Other archetypes' stack consumers | Keep today's shared cascade (Weakened I, Slow II, Stunned III) until their own backlog is built | Their backlogs aren't settled; a table written now would be rewritten | Each archetype's skills get built |
| The AI's tier | The lowest tier that still reaches its target or drops it; otherwise Base, keeping the Energy | Spends pips only when the tier changes the outcome | The AI hoards Energy it never uses |
| Picking a skill's tier | While aiming, as spells do today: keys 1 / 2 / 3, or the slot clicked again | One way to tier anything | |
| Same or lower tier | Does nothing: no second copy, no fresh turns. A higher tier replaces the lower one | Already the owner's rule, `docs/combat/status_design.md` (2026-11-08) | |
| How a tiered status is kept | One status id per tier (`slow_1`, `movement_cripple` stays Slow II, `slow_3`, `vulnerable_1` to `_3`), grouped into families in `CombatTuning` | Every reader of `Unit.statuses` keeps working; a family lookup answers "is it Slowed at all" | |
| A stack payoff with no stacks | Puts no status on. It spends every stack the target has and lands the row its count reaches | The backlog's tables start at 1 stack | |
