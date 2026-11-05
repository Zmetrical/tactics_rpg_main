# Weapons and classes — decisions

Owner answers from the design questions of 2026-11-02. Built in roadmap Phase 3, except where marked Phase 1. Where this differs from the weapon table in `docs/direction/roadmap.md`, this file wins. All numbers are starting values for testing.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Classes and disciplines | Class sets weapons, armor, move and home disciplines. Level points can also go to one outside discipline | A class is recognisable by how it plays, and hybrid spells stay reachable | Playtests show classes blur together |
| Outside discipline cap | Rank 1 | Opens first skills and hybrid requirements without giving away a class's best skills | A hybrid needs rank 2 in its second discipline |
| Locked skills | All 13 kept. Phase 1 adds Rogue, Tempest, Verdant and Tremor to `DISCIPLINES`; Phase 3 hands them to classes | Skills become reachable before classes exist | Never expected |
| Advantage sources | Weapon conditions and statuses only (Exposed, Restrained, Stunned, Silenced) | Universal flanking and high ground made Dagger and Crossbow conditions worth nothing | Advantage is too rare in play |
| Behind and high ground | Small flat hit bonuses for everyone | Position still pays without replacing weapon conditions | Forecasts become hard to read |
| Advantage payoff | Reroll the hit and raise damage by one step | A reroll alone barely matters on an accurate weapon | Advantage dominates damage |
| Weapons and skills | Physical skills use the wielded weapon's matchup and condition, and each requires a weapon type. Spells use only the Staff rule | Otherwise skills bypass the combat signature | Weapon requirements feel restrictive |
| Scaling | Bonus damage = the skill's stat mod x the wielded weapon's grade. Skills and spells keep their dice and lose their own grade. No weapon means no bonus, but casting still works | One rule for everything; makes weapon rewards a real choice | Skill choice stops mattering |
| Armor type | Set by class, which also limits the armor a unit can wear | Enemies are read by class, and class choice carries a weakness | Armor rewards feel too narrow |
| Armor types | Unarmored, mail, plate. Mounted is cut for now | No mounted art or rules exist | Phase 9 sprite pass |
| Matchup strength | +25% damage when strong, no penalty otherwise | A unit isn't punished for carrying its only weapon | Playtests show matchups are ignored |
| Promotion | Level 4 of the current cap of 8, no item, choose 1 of 2 classes. Stored as data | 90 EXP should land mid-run | The stopwatch run measures run length |
| Promotion weapons | Promotion only adds a weapon | Promotion should feel like a gain | Never expected |
| Roster | 4 base classes, 8 promoted | Matches the 4 branches and 8 disciplines at the lowest art cost | Production plan allows more |
| Recruits | Goblins and orcs leave `RECRUIT_POOL` and stay enemies until the Phase 4 human roster | Every recruit has a class; matches the human kingdom | Never expected |
| Starting party | Fighter, Scout, Mage. The Acolyte is recruited | Keeps today's party; nothing heals until Phase 5 | Healing arrives in Phase 5 |
| Rivals | Same classes and promotion as the player | They already share `Progression`; strengths can be read by class | Rival AI can't build sensibly |

## Weapons

| Weapon | Strong against | Advantage when |
|---|---|---|
| Sword | Unarmored | The target is undamaged |
| Spear | None; has reach 2 | Beside any ally |
| Axe | Plate | The target is below half HP |
| Mace | Mail | The target has Shred stacks |
| Bow | Unarmored | You didn't move this turn |
| Crossbow | Plate | Firing from higher ground |
| Dagger | Mail | Behind the target |
| Staff | None; each staff has one school | The target has a matching status such as Wet; from Phase 5, stands on a matching surface (mapping in the living battlefield design) |

## Classes

| Class | Disciplines | Armor | Weapons | Move |
|---|---|---|---|---|
| **Fighter** | Warrior | Mail | Sword, Spear | 4 |
| Knight | Warrior (Sentinel) | Plate | + Mace | 3 |
| Champion | Warrior (Vanguard) | Mail | + Axe | 5 |
| **Scout** | Rogue, Ranger | Unarmored | Dagger, Bow | 5 |
| Assassin | Rogue, Ranger | Unarmored | + Sword | 6 |
| Marksman | Rogue, Ranger | Mail | + Crossbow | 4 |
| **Mage** | Cinder, Torrent | Unarmored | Staff | 4 |
| Battlemage | Cinder, Torrent | Mail | + Sword | 4 |
| Stormcaller | Torrent, Tempest | Unarmored | + Dagger | 4 |
| **Acolyte** | Verdant, Tremor | Unarmored | Mace, Staff | 4 |
| Druid | Verdant, Tremor | Unarmored | + Spear | 5 |
| War Priest | Verdant, Tremor | Plate | + Sword | 3 |

Fighter has one home discipline, because Combat has only Warrior. Its promotions split by archetype instead.

## Code today

Spell damage does not read the wielded weapon. `Rules.scaling_bonus` uses the ability's own `stat` and `scaling_grade`, so the Scaling decision is new work. The code was traced, and the game was not run.

**Changed later:** magic's condition moved from the staff to the spell's school, and statuses no longer give it Advantage. See `docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`.

## Second round of answers

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Spell scaling with a non-staff weapon | The spell uses the wielded weapon's grade | One scaling rule for everything; a staff stays the better casting choice through its own higher grade | Battlemages out-damage Mages |
| Flat hit bonuses | +10% from behind, +5% from high ground | Small next to Advantage; high ground is easier to hold for several turns | Forecasts show position is ignored |
| One damage step | Each die goes up one size (d4, d6, d8, d10, d12). A d12 stays and adds +2. 2d6 becomes 2d8 | Works for every dice size and is easy to forecast | Advantage dominates damage |
| Skill weapon requirements | Drafted in the Phase 3 plan from each skill's discipline and description, for the owner to review. Skill dice are retuned with the sim | Saves the owner a table of choices | A requirement feels wrong in play |
| Off-hand items | Tower Shield: Fighter line and War Priest. Spellbook: Mage and Acolyte lines | Fits each class's role | A class needs a new off-hand |
| Enemy armor | Goblins and goblin archers unarmored, orcs mail, Warlord plate | Every enemy has a weapon that counters it | Phase 4's human roster |
| Old saves | Classes are assigned on load: fighter to Fighter, ranger to Scout, mage to Mage, goblin or orc recruits to Fighter. Tested on a copy, never on `run_save.dat` | The owner's run stays playable | Never expected |
| Hybrid rank cap | Settled by reading `skill_catalog.gd`: all four hybrid spells need rank 1 in the second discipline, so the rank 1 cap works | | A hybrid needs rank 2 in its second discipline |

## Open / deferred
- Promotion level depends on the owner's stopwatch run, which hasn't happened yet. It stays at level 4 as a data value until then.
