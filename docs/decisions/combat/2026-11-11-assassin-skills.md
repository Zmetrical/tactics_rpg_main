# Assassin skills: decisions

Owner's answers of 2026-11-11 on building the Assassin ideas (`docs/backlog/assassin_skills.md`), and the calls Claude made while building them. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | Built to Claude's tiered proposal in the backlog, as written | | Playtests |
| Smokescreen (owner) | The channel system is built with it: `Battle.channels`, as `docs/decisions/combat/2026-11-08-channeled-ground.md` describes | The Tidecaller and the Sentinel's zones can reuse it | |
| Backstab, Death Mark (owner) | Cut. The Bandit uses Exploit in place of Backstab | Death Mark put a status on without being a stack payoff | |
| Letting a channel go | Using any skill that isn't a move lets the channel go first, at any point of the caster's turn. Walking, Vanish and Slip the Net keep it | The Assassin's backlog: "walk into the Smoke, let it go, then strike". The channeled-ground record said only at the start of the caster's turn; this replaces that for now | The Tidecaller's channels are built |
| A channeler | Makes no opportunity attacks and no reactions; Death, Stunned III or Silenced III end the channel | The channeled-ground record | |
| Slip the Net | An adjacency window when an enemy ends its walk next to the Assassin, not on the step itself. The Assassin moves to a free tile in range, not walking | A window can't open in the middle of the enemy's step | |
| Ambush | Asked like an opportunity attack, on the step the enemy enters the tile the Assassin faces. Once a round (it uses the reaction) | | |
| Evade | A guard set by the Instant, on your turn or as a defensive reaction: the next 1 / 2 / 3 melee attacks before your next turn roll with Disadvantage | A prompt before every attack roll would stop each enemy attack | |
| Pendulum | It darts, like a leap: no opportunity attacks on the way out or back | A walk can't be part of one skill use today | Pendulum feels too safe |
| Bide | Ends the turn; the Assassin's CT is set to reach 100 one tick after the enemy's | | |
| Pass the Baton | The two swap CT as the Assassin's turn ends | | |
| Concealed | A unit that starts its turn in Smoke gets it; attacking or the turn ending removes it. Both sides | The status backlog | |
| Lurk | A status: while in Smoke, the holder's physical attacks meet the weapon's condition | | |
| Dragging | Pushes CT back at once by its ticks times SPD; a higher tier replacing a lower one pushes only the difference | | |
| Stiff Neck | Every turn of a unit goes through `Unit.turn_to`: I lets it turn once on its turn, II not at all. Pivot Throw's throw is not a turn | | |
