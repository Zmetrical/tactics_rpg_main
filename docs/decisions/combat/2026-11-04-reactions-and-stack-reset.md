# Reactions, instants and the stack reset: decisions

Asked of the owner on 2026-11-04. Where this differs from `docs/decisions/combat/2026-11-03-ap-energy-economy.md`, this file wins on Energy earning. AP is unchanged. Numbers are starting values.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Energy earning | At most 1 pip per unit turn, still only from landing an action on an enemy. Reactions earn none | Owner's call. A hit requirement keeps attacking worth doing | Energy skills go unused |
| Stack reset | At the unit's own turn start, a stack type it gained none of since its last turn is lost entirely. Fed types are kept whole | Owner's idea of reapplying to keep them. A full reset makes bosses unreachable and turn order decide it | Holding stacks is trivial or hopeless |
| Tiers | Tier 1 below 3 stacks, Tier 2 at 3, Tier 3 at 5. Cap 5 | Owner's call | |
| Tier names | Weakened, Crippled, Broken. Tier 2 shows as Slowed (Shred) or Strained (Fracture), Tier 3 as Stunned or Silenced. The old names are gone from code and text | Owner's call | |
| Impact per stack | 12% of max HP, at least 3 and at most 8 | Stops one hit jumping small units past Tier 2, keeps bosses reachable | Thresholds fire too rarely or too often |
| AP | Max 5, +4 a turn, unchanged | Owner's call. Walking, attacking and holding a reaction in one turn is not possible | Reactions are rarely affordable |
| Instant | A skill category. 2 AP plus any Energy, castable on your own turn at that price | Owner's call: not a free attack | |
| Reaction cost | 1 AP to activate, then the instant's own cost, plus walking at the normal rate | Owner's call | |
| What opens a window | An attack, skill, spell or opportunity attack that deals damage and leaves the unit at 3 or more stacks of that damage's type, not only the hit that crosses 3 or 5. Ground and Rupture do not. One action opens one window per target | Owner's call, after playing it: sitting at 4 or 5 should still trigger | Prompts come too often |
| Who may react | Each unit once between its own turns. Attacker's side: an instant dealing damage of the window's stack type. Hit unit's side: a defensive instant only, whatever the type. Not the unit that struck, not the unit whose turn it is, not a stunned, charging or Down unit | Owner's call | |
| How many | One unit per side per window. The player picks it from the map or the prompt, or passes | Owner's call. **Assumed** per side, not per window, so a defender can't take the attacker's reaction away | Too many or too few reactions |
| Order | The hit unit's side first, then the attacker's side | Owner's call | |
| Chains | Yes, but a reaction's own hit opens a window only by reaching a new threshold, 3 or 5. A normal hit opens one at any 3 or more. "Once between turns" ends every chain | Owner's call | Chains run long |
| Moving | A reacting unit may walk, then cast. Backing out before walking or casting refunds the 1 AP | Owner's call. The player sees the unit's reach before paying for the walk | |
| Instant effects | Damage, some applying a status by tier; restoring Armor or Barrier; temporary stat bonuses | Owner's call, after BG3 and DOS2 | |
| Enemies | Same rules. Each gets one instant by role. It reacts only with AP for the reaction, the walk and the cast, and holds AP back rather than taking a second attack or an idle walk | Owner's call | AI holds back too much |

## Energy on screen

Owner's call. This replaces the "Player feedback" row of `docs/decisions/combat/2026-11-03-ap-energy-economy.md` where they differ.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Floating labels | "ENERGY n" over a unit and "+1 TYPE" on a hit are gone. The unit panel and the forecast still show Energy | Owner's call: they crowded the map | Ruptures surprise players, since nothing over a unit warns of one now |
| Battery look | The AP bar's look: same height, border and gap, blocks filling the bar, no letters. Colour shows the type, the tooltip names it. The Borrow slot is set apart and marked + | Owner's call: one look for one kind of thing | Types are hard to tell apart |
| Tiles per AP | Moved to the AP bar's tooltip, to give the blocks the bar's width | It was cut off, and walkable tiles already show the reach | Players ask how far AP walks |

## Instants

| Discipline | Instant | Range | Effect | Energy | Cooldown |
|---|---|---|---|---|---|
| Rogue | Opening Slash | 1 | 1d6 physical, status by Shred tier | 0 | 2 |
| Ranger | Pin Shot | 5 | 1d6 physical | 0 | 2 |
| Tempest | Spark | 4 | 1d8 magical | 1 | 2 |
| Cinder | Flash | 4 | 1d8 magical, status by Fracture tier | 1 | 2 |
| Warrior | Counter Cut | 1 | 1d6 physical | 0 | 2 |
| Torrent | Ice Shard | 4 | 1d6 magical | 0 | 2 |
| Verdant | Thorn Flick | 3 | 1d6 magical | 0 | 2 |
| Tremor | Ground Snap | 3 | 1d6 magical | 0 | 2 |
| Warrior | Brace | 2 | Ally restores 6 Armor, up to its max | 1 | 3 |
| Torrent | Water Ward | 4 | Ally restores 6 Barrier, up to its max | 1 | 3 |
| Verdant | Battle Hymn | 4 | Ally +2 STR, DEX and INT mods through its next turn | 1 | 3 |
| Tremor | Stone Skin | 4 | Ally +2 CON and WIS mods through its next turn | 1 | 3 |

## Balance check
`scripts/tests/balance_sim.gd`, 30 fights a case, AI-driven, against the table in `docs/decisions/combat/2026-11-03-ap-energy-economy.md`. Win % / party HP left % / unit turns. Thirty fights swing about 10 points either way.

| Case | Level 4, before | Level 4, now | Level 7, before | Level 7, now |
|---|---|---|---|---|
| battle d0 | 100 / 76 / 14 | 100 / 75 / 13 | 100 / 91 / 10 | 100 / 92 / 10 |
| battle d3 | 87 / 47 / 24 | 93 / 47 / 26 | 97 / 72 / 18 | 100 / 63 / 22 |
| battle d6 | 63 / 30 / 42 | 73 / 31 / 43 | 100 / 52 / 35 | 93 / 42 / 39 |
| battle d8 | 63 / 27 / 45 | 67 / 22 / 43 | 87 / 47 / 37 | 90 / 39 / 38 |
| elite d5 | 57 / 26 / 35 | 70 / 26 / 38 | 80 / 43 / 35 | 97 / 44 / 34 |
| miniboss | 37 / 12 / 39 | 37 / 15 / 38 | 73 / 39 / 36 | 83 / 38 / 37 |
| boss | 37 / 12 / 53 | 43 / 8 / 56 | 67 / 23 / 47 | 70 / 24 / 51 |

Windows are common, 2.4 to 11 a fight, but reactions barely fire under the AI: at most 0.1 a fight for the party, 0 to 0.4 for enemies in ordinary fights and 0.6 to 0.8 at the boss. An enemy at a window most often has no Energy for its instant, or 0 AP because it spent its 4 walking 2 and attacking 2. Rules that made an enemy attack from where it stood, to bank AP, added little (0.1 to 0.3 a fight in ordinary fights, up to 1.3 at the boss) and took away its positioning, so they were removed. Melee enemies with a blade now take the 0-Energy Opening Slash.

## Open / deferred
- Enemy reactions stay rare at AP max 5 unless some enemies give up attacks to stand ready. Not decided.
- **Assumed:** names of the instants and of Crippled and Broken are placeholders the owner can change.
- **Assumed:** the AI casts support instants only as reactions.
- **Assumed:** the unit that was hit may react, on itself or an ally.
