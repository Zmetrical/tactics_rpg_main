# Windwalker rework: decisions

The owner replaced the Windwalker kit on 2026-11-14 with a new list: storms that move on their own and Bound skills that change them (`docs/backlog/windwalker_skills.md`, "Rework"). Built 2026-11-14 to Claude's tiered proposal there, which the owner approved. The owner's calls are marked. The rest are Claude's readings of the owner's text and calls made while building, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Process (owner) | Tiered proposal first, then the build | | |
| Numbers (owner) | Claude's tiered proposal, as written in the backlog | | Playtests |
| Hedge Mage (owner) | Uses Rolling Gust in place of Sandblast | Sandblast is cut | |
| Bound targets (owner) | A Bound skill picks any storm of its caster's side (any Windwalker's), never an enemy's | | |
| Hurricane (owner) | No pull. It grows and hits; its circles show the turn | | |
| Cut | Slipstream, Gust Swap, Vortex Draw, Cinder Drive, Squall, Sandblast, Fogbank, Thermal, Counter-Gust, Redirect. With them went thick smoke, the Thermal ground, the old Wind Wall ground, the Wind Heading and SkillDef's `cut_by_armor` | Nothing uses them any more, as in the Tremor rework's cleanup | |
| One engine | Every storm is a board object of kind `storm` (`Battle._use_storm`, `_storm_tick`, `storm_cells`). Bound skills set fields on it (`Battle._use_storm_mod`) | Gust Front moved onto it too | |
| Hit rules | A storm passes by its own caster, its riders and Burrowed units; it hits allies too. A gust (Rolling Gust, Fan Gale) meets each unit once; a Hurricane or Tornado hits on every step | "Allies too" | |
| Damage | Storm dice roll flat, magic, with no save, like the Thunderer's board objects | | |
| Aim | Rolling Gust, Fan Gale and Gust Front go the way of the aim from the caster, along its longer axis. Tornado and Veer take the second direction click | The AI and the player can aim at a unit, not only a straight line | |
| Hurricane | Its area is a diamond: radius 1 at +4 ticks, 2 at +8 and +12. It ends at +12 | | |
| Convergence | Each line bends at ±30° off the line to the target (`Battle._converge_path`). After Counterspin the burst pulls every unit within its push range toward the tile | A pull within 1 would move nobody | |
| Cage | The caught unit isn't nudged on. The storm ends when its Pulses run out | "It stops moving and circles that unit" | |
| Anchor | Rooted lasts in turns, not Pulses: through the unit's next turn, then its next 2 or 3 | Rooted is a turn status | |
| Surf | The ally jumps onto the storm's lead tile if it is free, then rides each step. When the storm ends it attacks the nearest enemy its weapon reaches; on a hit the bonus lands as a second hit | | |
| Orbit | The nearest Hurricane of the side within reach. Veer takes the Tornado off its ring | | |
| Drift Bank | Smoke lands only on bare tiles or smoke, never over fire, water or stone | | |
| Wind Wall | A held storm screens nothing: "while it moves" | | |
| Return Gust | It fires on its own when it fits (1 AP reaction plus its cost, its one reaction a round). It is not asked | A hit lands inside the attack's resolve, which can't wait for a prompt | The player wants to decline it |
| Statuses | Tailwind (+Move), Headwind (-2 range on attacks that reach more than 1, never below 1) and Airborne last through the unit's next turn (`Tuning.WIND_STATUS_TURNS`) | | |
| Airborne | Its walk ignores units, height and slow ground, up to its glide tiles, and can't end on a unit. Melee can't target it (`Rules.melee_block`) and it draws no opportunity attacks | "Over anything" | |
| Glide's id | `wind_glide`: `glide` is the cut Frostbinder skill's id | Old saves drop the old one | |
| On the board | Storm tiles show as circles (`Battle.tremor_props`) and, where they hit or push, as about to be hit (`Battle.sequence_cells`). No turning animation yet | | The owner wants the Hurricane's rotation drawn |
| AI | No storm planning. The Hedge Mage aims Rolling Gust at an enemy like any skill | | Enemies get more storms |
