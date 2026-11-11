# Sentinel skills: decisions

Owner's answers of 2026-11-11 on building the Sentinel backlog (`docs/backlog/sentinel_skills.md`), and the calls Claude made while building it. The owner's calls are marked; the rest are Claude's, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| What gets built (owner) | Everything buildable: 14 of the 16, with a new reaction trigger for Counter Cut and Reprisal | | |
| Weapon dice (owner) | Built now: `SkillDef.weapon_dice` and `die_steps`, read by `Rules.dice_of` and `bonus_of`. Pin Down, Taunting Blow, Bastion Blow, Reprisal and Counter Cut use it | The Vanguard's weapon skills need it next | |
| Killing Ground, Checkpoint (owner) | Not built. The backlog's open question (channeled Ground or plain zones) stays open | | After the Tidecaller's channeled ground |
| Old Sentinel skills (owner) | Shove, Anchor Smash, Stagger, Punish and Take the Place are cut. Brace stays, the defensive Instant. Hamstring moved from the Vanguard | | |
| Guards: Shield Wall, Vigil, Shared Burden | Set on the Sentinel's turn and kept until its next turn starts (`Unit.guards`). They fire on their own, with no prompt | A prompt on every enemy attack would stop the enemy's turn again and again | Players want to choose |
| Vigil's "may step" | Always steps, to the free tile next to the ally nearest the Sentinel, when it isn't next to it already | Follows from no prompt | Players want to choose |
| Shared Burden's target | One ally, aimed within 2 / 3 / 4 tiles | The backlog's Range column names an ally | |
| Order when both guard an ally | Vigil steps in first, then a Shield Wall next to the ally swaps in | Lets one Sentinel pair the two | |
| Counter Cut and Reprisal | A hit window: after an enemy's hit lands, the hit unit's side may answer with a retaliation, aimed only at the attacker. It opens only when someone can answer. Counter Cut: you were hit in melee. Reprisal: an ally was, by an attacker within your weapon's reach | The backlog's "Reaction triggers" check. The stack windows stay as they were | |
| Counter Cut's "hasn't moved" | It hasn't walked during the reaction | A reaction starts with its walk reset | |
| Enemies' Counter Cut | Enemies that get Counter Cut as their role Instant now retaliate on melee hits, once a round, for 3 AP | The skill works the same on both sides | It makes melee too costly for the player |
| Shore Up's tiers | Tier 2 and 3 also Mend the 1 / 2 most worn allies in range, picked by the game | A skill aims at one ally today; picking several needs a new aim step | |
| Weapon reach | A weapon-dice skill of range 0 reaches as the wielded weapon does | "Weapon's" in the backlog's Range column | |
| Challenged I to III | One family (`Tuning.STATUS_FAMILY`): 25% (or the item's own cut), 40%, and attacking only the challenger. A boss gets II for III. A Challenged of the same or a lower tier no longer moves the challenge to another unit | The status rule: same or lower does nothing | |
| Cooldowns | Pin Down 2, down from 3, as the backlog lists | | |
