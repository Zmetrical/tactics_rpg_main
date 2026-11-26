# Class design

What a class is, the classes the game has, how to design one, and how to add one. This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/decisions/combat/2026-11-02-weapons-and-classes.md`: the owner's class decisions.
- `data/run/class_table.gd`, `data/run/progression_tuning.gd`, `scripts/progression/classes.gd`: the classes as data. When this file and the code disagree, the code wins: fix this file.
- `docs/direction/game_design_criteria.md`, section 5: classes and builds.

The skills a class line learns are in `docs/combat/skill_design.md`; the stats and growth in `docs/combat/stats_design.md`; the limits on how strong a build may get in `docs/direction/power_budget.md`. Read from the code on 2026-11-07.

## The rules

### 1. What a class sets

| A class sets | Where |
|---|---|
| Weapons it can hold, in Primary and Secondary | `CLASSES[...]["weapons"]` |
| Armor type: Unarmored, Mail or Plate. It sets the Physical Armor and Magic Barrier baseline and the armor matchups against it | `"armor"`, `POOL_BASELINE` |
| Move | `"move"` |
| Home disciplines: the skill disciplines it can rank up freely | `"disciplines"` |
| Off-hand: shield or tome in a Main slot | `"off_hand"` |
| Growth odds per level | `progression_tuning.gd` `GROWTH` |
| Energy type | `scripts/battle/energy.gd` `CLASS_TYPE` |
| What it promotes to | `"promotes_to"` |
| Its archetypes (subclasses) | Not the class: they come with its disciplines (rule 3) |

A class does **not** set stat requirements on gear (there are none), the skills themselves (they belong to disciplines), or HP and stats at level 1 (those are the unit's data).

### 2. Lines and promotion

- **Four lines** of three classes: a base class and two promotions (owner, 2026-11-02, Fire Emblem style).
- **A line is named after a class, never a discipline** (owner, 2026-11-07): the Fighter line (Fighter, Knight, Champion), the Scout line (Scout, Assassin, Marksman), the Mage line (Mage, Battlemage, Stormcaller) and the Acolyte line (Acolyte, Druid, War Priest). Each line is named after its base class. Discipline names (Warrior, Rogue, Ranger...) are only for skill trees.
- **Promotion at level 4**, no item needed, 1 of 2. It is stored on the unit and can't be undone.
- **Promotion only adds**: a weapon, and sometimes a better armor type or Move. It never takes a weapon away, so it always feels like a gain. Promoted classes list every weapon of their base class.
- **The line shares its disciplines** (the Stormcaller is the one exception: it swaps Cinder for Tempest). So the skills split a line by weapon, armor and Move, not by discipline.
- **Outside discipline:** each class may put points in one discipline outside the line, up to rank 1 (`OUTSIDE_RANK_CAP`). It opens a first skill or a hybrid's second requirement, never a line's best skills.

### 3. Archetypes: the subclasses

Inside each discipline, skills belong to an archetype (`scripts/skills/discipline.gd`). An archetype is a way to play the class, not a second class:

- **Nobody picks it on a menu.** A unit leans into an archetype by learning and memorizing its skills, and can mix two.
- **No class is locked to one.** Every class in a line can learn every archetype of its disciplines, as its ranks allow.
- **It shows on the skill card** as the subtitle, such as WARRIOR . VANGUARD.

| Line | Discipline | Archetype | Its job |
|---|---|---|---|
| Fighter | Warrior | Vanguard | Go in first: leap or reach in, hit an area, start the Armor Shred |
| | | Sentinel | Hold a tile: push, Challenge, Restrain, open enemies for allies, swap in front of them |
| Scout | Rogue | Assassin | Burst one target from the right spot, the weapon's condition and Exposed |
| | | Skirmisher | Cheap hits that keep the unit moving |
| | Ranger | Deadeye | Hit hard from far away, from height |
| | | Pathfinder | Control the grid: traps, oil, Restrained |
| Mage | Cinder | Firebrand | The duelist mage: Sweet Spot shapes at an exact distance, and orbs |
| | | Pyromancer | Fire walls it eats with Feed, Burning that turns Combustible |
| | Torrent | Tidecaller | Soak targets Wet, shield allies with Barrier |
| | | Frostbinder | Ice and cold: finish what is Wet |
| | Tempest | Thunderer | Lightning steered along paths, bounced and chained |
| | | Windwalker | Storms that move on their own, and the wind to steer them and the units in them |
| Acolyte | Verdant | Mender | Heals, Cleanse and buffs for allies |
| | | Thornweaver | Brambles and vines: Restrain and hold the ground |
| | Tremor | Earthshaper | Rubble and stone: shape the grid, harden allies |
| | | Quakebreaker | Quakes and Fracture: break the ground and the casters on it |

Every discipline has two archetypes (the magic schools got their second on 2026-11-07). "Assassin" is both a class (the Scout's promotion) and a Rogue archetype: say which is meant. The archetypes' skills are listed in `docs/combat/skill_list.md`.

How the two kinds of choice combine: a Fighter who promotes to Knight and leans Sentinel plays differently from one who promotes to Champion and leans Vanguard. Each pairing should be a real way to play (rule 3 of "Designing a class"). There is no "Bruiser" archetype: the closest are the Vanguard, and the brawler enemy AI role.

### 4. Armor baseline

| Armor | Physical Armor | Magic Barrier | Who |
|---|---|---|---|
| Unarmored | 2 | 4 | Scout, Assassin, Mage, Stormcaller, Acolyte, Druid |
| Mail | 8 | 3 | Fighter, Champion, Marksman, Battlemage |
| Plate | 14 | 2 | Knight, War Priest |

Plate's 2 Barrier is the Knight and War Priest's built-in weakness against casters.

### 5. Energy type by line

| Line | Type |
|---|---|
| Fighter line: Fighter, Knight, Champion | Combat |
| Scout line: Scout, Assassin, Marksman | Technique |
| Mage line: Mage, Battlemage, Stormcaller | Arcane |
| Acolyte line: Acolyte, Druid, War Priest | Divine |

A skill's first pip must be its own type or the user's, so a line spends its own Energy most easily.

## The classes

| Class | Line | Armor | Move | Weapons | Disciplines | Off-hand | Promotes to |
|---|---|---|---|---|---|---|---|
| **Fighter** | Fighter | Mail | 4 | Sword, Spear | Warrior | Shield | Knight, Champion |
| Knight | Fighter | Plate | 3 | + Mace | Warrior | Shield | |
| Champion | Fighter | Mail | 5 | + Axe | Warrior | Shield | |
| **Scout** | Scout | Unarmored | 5 | Dagger, Bow | Rogue, Ranger | | Assassin, Marksman |
| Assassin | Scout | Unarmored | 6 | + Sword | Rogue, Ranger | | |
| Marksman | Scout | Mail | 4 | + Crossbow | Rogue, Ranger | | |
| **Mage** | Mage | Unarmored | 4 | Staff | Cinder, Torrent | Tome | Battlemage, Stormcaller |
| Battlemage | Mage | Mail | 4 | + Sword | Cinder, Torrent | Tome | |
| Stormcaller | Mage | Unarmored | 4 | + Dagger | Torrent, Tempest | Tome | |
| **Acolyte** | Acolyte | Unarmored | 4 | Mace, Staff | Verdant, Tremor | Tome | Druid, War Priest |
| Druid | Acolyte | Unarmored | 5 | + Spear | Verdant, Tremor | Tome | |
| War Priest | Acolyte | Plate | 3 | + Sword | Verdant, Tremor | Tome, shield | |

The starting party is a Fighter, a Scout (the ranger unit) and a Mage. The Acolyte is recruited. Rivals use the same classes and promotions.

Growth odds per class are in `docs/combat/stats_design.md` section 2.

### Skill sets by line

| Line | Set | Status |
|---|---|---|
| Fighter | 15 skills, plus Counter Cut and Brace and the personal skills | Reworked 2026-11-07 (`docs/decisions/combat/2026-11-07-warrior-skills.md`) |
| Scout | The original catalog skills | Not reworked yet |
| Mage | The original catalog skills | Not reworked yet |
| Acolyte | The original catalog skills | Not reworked yet |

## Designing a class

The player is underpowered on purpose (`docs/direction/power_budget.md`). A class is the frame a build is found in, not the build itself.

### 1. It is recognisable by how it plays (criteria C1)

Write one sentence on what the class does on the board that no other class does, in the game's terms: where it stands, what it threatens, what ground it wants. Its armor, Move and weapons must make that sentence true before any skill is added.

| Passes | Fails |
|---|---|
| The Knight holds a tile: Plate, Move 3, a Mace that wants the target's back blocked | "A tougher Fighter" |
| The Assassin reaches the back line: Move 6, a Dagger that wants to be behind | "Deals more damage" |

### 2. It keeps a weakness

Every class has something it can't do well, and its skills must not cover it. The weakness is what makes it need items, allies and the right fight.

| Class | Its weakness, from its data |
|---|---|
| Knight, War Priest | Move 3; Plate's 2 Magic Barrier against casters |
| Champion | Mail at the front; the Axe's 3 AP and allies caught in its arc |
| Assassin, Scout, Mage, Stormcaller, Acolyte, Druid | Unarmored: 2 Physical Armor |
| Marksman | Move 4; the Crossbow can't fire after moving |
| Battlemage | Move 4 in melee, as a caster |

These are examples read from the table, not a closed list: a new class names its own.

### 3. The promotion and archetype choices are real (criteria C2)

- **Promotion and archetype multiply:** two promotions times the line's archetypes is the number of ways a line plays (four in the Fighter line). Each should be worth picking somewhere.
- **An archetype gets at least 3 skills** in its line's set, so a player can lean into it (the skill-set prompt asks for this).

- **The two promotions pull apart:** one should play differently from the other, not better. Today each pair splits by armor and Move (heavier and slower, or lighter and faster) and by the weapon it adds.
- **Each promotion gets skills that only it uses well,** through the weapon it alone holds or its armor and Move (the skill-set prompt asks for at least 3 each).
- **Neither is the right answer every run.** If one promotion is picked in most winning runs, it is overtuned (power budget rule 1).

### 4. It sets up combinations, not wins

- **It reaches some combinations other classes can't,** through its weapons and disciplines, and those are the reward for picking it.
- **Its best combinations need an ally or an item** from outside its line.
- **Its growth odds lean, they don't max:** a class's best stat at about 0.55 a level means about 4 points by level 8, not a capped stat.

### 5. It touches the battlefield

The class decides who a unit can attack (weapons) and where it stands (Move, armor), so it is half the combat signature (`docs/combat/combat_design.md`). A class with no reason to care about position or ground fails criteria T1.

## Adding a class

A new class is a design decision. Settle its line, armor, Move, weapons, disciplines, weakness and promotions with the owner first (`godot-prompter:godot-grill`), and record them in a new `docs/decisions/combat/` file.

Then change, in this order:

| What | Where |
|---|---|
| The class | `data/run/class_table.gd` `CLASSES`: name, armor, weapons (a promotion lists its base's too), disciplines, Move, off-hand, promotes_to |
| Its base class | Add it to the base class's `promotes_to`, or make it a base class with two promotions of its own |
| Growth | `data/run/progression_tuning.gd` `GROWTH`: HP and stat odds, about 0.8 stats a level in all |
| Energy type | `scripts/battle/energy.gd` `CLASS_TYPE` |
| A unit | `data/units/<class>.tres` for a starting or recruitable unit: HP, AC, stat mods, SPD, memory, ranks, starting kit (`tools/make_items.py` `KITS`) |
| Recruiting | `data/run/progression_tuning.gd` `RECRUIT_POOL`, and `data/run/recruits.gd` for a named recruit with a personal skill |
| Rivals | `data/rivals/build_lists.gd`, so rivals and the level-7 sim can build it |
| Skills | If it brings a new discipline, its skills (`docs/combat/skill_design.md`). Otherwise check the line's skill set still gives each promotion its own skills |
| Sprites | `docs/art/unit_sprites.md` |
| Docs | This file's tables, `docs/combat/stats_design.md` (starting stats, growth), `docs/features.md` |
| Tests | `scripts/tests/class_weapon_test.gd`: items load with the right family, class limits hold |

## Checking balance

| Check | Command | Use |
|---|---|---|
| Class and weapon limits | `godot --headless --path . -s res://scripts/tests/class_weapon_test.gd` | The class can hold what it should, and only that |
| A party with the class | `SIM_PARTY=<unit files> godot --headless --path . -s res://scripts/tests/balance_sim.gd` | Compare win% and HP left against the starting party, at levels 4 and 7 |
| By hand | `scenes/run/combat_preview.tscn` (F6) | Its weakness should show in a fight it is wrong for |

What to look for:
- **No class wins alone,** and none is never worth picking.
- **Each promotion wins somewhere the other doesn't.**
- **Its weakness costs it in the sim,** in the fights built to test it (casters against Plate, melee against kiting).
