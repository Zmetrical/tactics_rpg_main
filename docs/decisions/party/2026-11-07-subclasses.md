# Subclasses replace archetypes: decisions

Owner's answers of 2026-11-07. **Not built yet.** Until it is, `docs/combat/class_design.md` describes the game as it is.

The problem: a unit had three layers (class, discipline, archetype), and the archetype was a tag on skills that nobody picked. The owner found it confusing.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Layers | Two: a **class** you start as, and a **subclass** you promote into at level 4. The archetype stops being its own layer: each subclass is an archetype | One name per choice; the level-4 choice carries the play style | Playtests show the early levels feel empty |
| Subclass names | Named after the archetype where that is a person, else a person form of the school | The skill card and the class say the same thing | |
| Fighter's subclasses | **Sentinel** (was Knight), **Vanguard** (was Champion) | Warrior's two archetypes | |
| Scout's subclasses | **Assassin** (unchanged), **Deadeye** (was Marksman) | Rogue's Assassin and Ranger's Deadeye | |
| Mage's subclasses | **Pyromancer** (was Battlemage, Cinder), **Stormcaller** (unchanged, Tempest) | The person forms of the schools | |
| Acolyte's subclasses | **Druid** (unchanged, Verdant), **Geomancer** (was War Priest, Tremor) | The person forms of the schools | |
| Bodies | **Assumed:** each renamed subclass keeps its old class's armor, Move, weapons and off-hand | Only the names and skills change | |

## Open, with Claude's recommendation

1. **Which skills a base class learns.** Recommended: rank 1 skills of the line are shared, and a base class learns them; rank 2 skills belong to one subclass, by archetype or school, and unlock at promotion. One rule for all four lines.
2. **The Scout line's other two archetypes.** Recommended: Skirmisher's skills join the Assassin, Pathfinder's join the Deadeye.
3. **Shared schools.** Recommended: Torrent stays shared in the Mage line, and both Verdant and Tremor stay learnable at rank 1 in the Acolyte line. Each subclass reaches rank 2 only in its own school.
4. **Fighter to Soldier.** The owner asked for this earlier and it was not settled. Recommended: do it in the same change, since the ids change anyway.
5. **Saves.** Recommended: old class ids (knight, champion, marksman, battlemage, war_priest, fighter) load as the new ones, so `run_save.dat` keeps working.
