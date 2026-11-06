# Skill-set prompts, one per class line

Ready-to-paste prompts for designing a 15-skill set per class line, written 2026-11-07. Skills belong to disciplines, and a whole line shares its disciplines, so each prompt covers a base class and its two promotions. Do the lines one at a time.

**Second round, for any line:** "Apply the kept, reworked and new skills to `SkillCatalog._rows()`, update the skill list in `docs/combat/skill_design.md`, and add a test for any new effect."

## Warrior line: Fighter, Knight, Champion

```text
Build a 15-skill set for the Warrior line: Fighter, Knight, Champion.
Rework the line's existing skills first, then add new ones to reach 15.

Read first:
- docs/combat/skill_design.md: "The rules", every guideline in "Designing a skill", "Where the catalog falls short today", and the skill list
- docs/direction/power_budget.md: rules 1 to 5
- docs/combat/stats_design.md: sections 2, 4, 5 and 6
- data/run/class_table.gd: the line's rows
- scripts/skills/discipline.gd: the archetype blurbs for the line's disciplines

The line, from data/run/class_table.gd:
- Fighter (levels 1 to 3): Mail, Move 4, Sword and Spear, can carry a shield.
- Knight: Plate, Move 3, adds Mace, can carry a shield.
- Champion: Mail, Move 5, adds Axe, can carry a shield.
- Discipline: Warrior only, with two archetypes: Vanguard and Sentinel. Each class may also reach rank 1 of one outside discipline.

Line notes:
- With one discipline, the promotions split almost entirely by weapon: Mace skills are the Knight's, Axe skills the Champion's, Sword and Spear skills all three's.
- Vanguard and Sentinel must feel like two ways to play the same front line, not a damage archetype and a weaker one.
- Warrior skills are only learned by this line, so a rework here affects only these three classes, plus any unit outside the line at rank 1 Warrior.

Step 1: the feel. Write it yourself from the rows above, for:
- the Fighter (levels 1 to 3): what it does before it promotes
- the Knight and the Champion: what each one's armor, Move and new weapon add
- each archetype in the line's disciplines: its job
- each class's weakness, which the skills must not cover, so it still needs items and allies
Show this before anything else, so I can correct it.

Step 2: the existing skills.
List every catalog skill the line can learn: its disciplines, its weapon groups, and the personal skills of recruits in this line.
For each, one verdict:
- Keep: it already passes guideline 8
- Rework: say which test it fails and what changes
- Cut: it can't be fixed without becoming another skill
Skills in "Where the catalog falls short today" must be reworked or cut, not kept.
A skill another line also learns (an outside discipline at rank 1, a shared weapon group, a hybrid): rework it for every line that uses it, and name the lines affected.

Step 3: fill to 15 with new skills.
The 15 kept, reworked and new skills together must cover:
- Some skills every class in the line uses: no weapon need, or a weapon all three hold
- At least 3 that only the Knight uses well, and at least 3 that only the Champion uses well, through a weapon it alone holds or because they fit its armor and Move
- At least 3 per archetype, so a player can lean into one
- At least 4 setups and 4 payoffs (guideline 3), naming each pair, including pairs with other lines' skills
- 2 or 3 instants, at least one defensive
- At least one rank 1 and one rank 2 per discipline used
- At most 3 that only hit one target with no other effect
- Memory costs that don't all fit in the class's slots, so the player must choose
Two players with this line, picking different promotions and archetypes, should end up with different kits.

Hard limits:
- Only the line's disciplines, or rank 1 of one outside discipline.
- A physical skill needs one of the weapon groups the line's classes hold (MELEE, BLADES, LIGHT, SHOTS).
- Only effects SkillDef already has, unless you mark the skill "needs new code" and say what.
- No random chances. No damage straight to HP. No tier 3 status without 5 stacks or a combination.
- Under every ceiling in power_budget.md rule 2, counted with items that hook skills (Ember Edge, Spellsurge Crown, Overwound Spring).
- No skill is a plain upgrade of another (criteria C5).
- Use the game's own terms: Armor Shred, Fracture, Wet, Exposed, Restrained, the surface names.

Step 4: the table, all 15.
| Status (kept / reworked / new) | Name | Discipline / archetype | Rank | Who uses it (Fighter / Knight / Champion / all) | AP | Energy | Cooldown | Memory | Range | Area | Charge | Roll | Dice, type | Effect (card sentence) | Question it asks | Sets up or pays off | Cost | Loses when |
Under each reworked row, a "was" line with the old numbers.

Step 5: check the set.
- Each skill against guideline 8's tests: name any it fails.
- The worst case: the line's best stat at level 8, one hooking item, the strongest setup and payoff together. Name any ceiling it nears.
- One strong 2-turn sequence for the Knight and one for the Champion, so the combo is visible.

Then stop. I'll pick what goes in the catalog.
```

## Rogue / Ranger line: Scout, Assassin, Marksman

```text
Build a 15-skill set for the Rogue / Ranger line: Scout, Assassin, Marksman.
Rework the line's existing skills first, then add new ones to reach 15.

Read first:
- docs/combat/skill_design.md: "The rules", every guideline in "Designing a skill", "Where the catalog falls short today", and the skill list
- docs/direction/power_budget.md: rules 1 to 5
- docs/combat/stats_design.md: sections 2, 4, 5 and 6
- data/run/class_table.gd: the line's rows
- scripts/skills/discipline.gd: the archetype blurbs for the line's disciplines

The line, from data/run/class_table.gd:
- Scout (levels 1 to 3): Unarmored, Move 5, Dagger and Bow.
- Assassin (the class): Unarmored, Move 6, adds Sword.
- Marksman: Mail, Move 4, adds Crossbow.
- Disciplines: Rogue (archetypes Assassin and Skirmisher) and Ranger (archetypes Deadeye and Pathfinder). Each class may also reach rank 1 of one outside discipline.

Line notes:
- "Assassin" is both a class and a Rogue archetype. Say which you mean every time.
- Four archetypes share 15 skills, so at least 3 each leaves 3 to spare. Use the spare ones for skills that tie Rogue and Ranger together, since every class in the line has both.
- The promotions split by weapon and armor: Sword skills lean Assassin, Crossbow skills lean Marksman, Dagger and Bow skills are all three's. The Marksman's Mail and lower Move should matter to its kit.
- LIGHT (Dagger, Bow, Crossbow) and SHOTS (Bow, Crossbow) skills are shared with no other line's weapons, but BLADES (Dagger, Sword) skills are also usable by Sword-holders in other lines.

Step 1: the feel. Write it yourself from the rows above, for:
- the Scout (levels 1 to 3): what it does before it promotes
- the Assassin and the Marksman: what each one's armor, Move and new weapon add
- each archetype in the line's disciplines: its job
- each class's weakness, which the skills must not cover, so it still needs items and allies
Show this before anything else, so I can correct it.

Step 2: the existing skills.
List every catalog skill the line can learn: its disciplines, its weapon groups, and the personal skills of recruits in this line.
For each, one verdict:
- Keep: it already passes guideline 8
- Rework: say which test it fails and what changes
- Cut: it can't be fixed without becoming another skill
Skills in "Where the catalog falls short today" must be reworked or cut, not kept.
A skill another line also learns (an outside discipline at rank 1, a shared weapon group, a hybrid): rework it for every line that uses it, and name the lines affected.

Step 3: fill to 15 with new skills.
The 15 kept, reworked and new skills together must cover:
- Some skills every class in the line uses: no weapon need, or a weapon all three hold
- At least 3 that only the Assassin uses well, and at least 3 that only the Marksman uses well, through a weapon it alone holds or because they fit its armor and Move
- At least 3 per archetype, so a player can lean into one
- At least 4 setups and 4 payoffs (guideline 3), naming each pair, including pairs with other lines' skills
- 2 or 3 instants, at least one defensive
- At least one rank 1 and one rank 2 per discipline used
- At most 3 that only hit one target with no other effect
- Memory costs that don't all fit in the class's slots, so the player must choose
Two players with this line, picking different promotions and archetypes, should end up with different kits.

Hard limits:
- Only the line's disciplines, or rank 1 of one outside discipline.
- A physical skill needs one of the weapon groups the line's classes hold (MELEE, BLADES, LIGHT, SHOTS).
- Only effects SkillDef already has, unless you mark the skill "needs new code" and say what.
- No random chances. No damage straight to HP. No tier 3 status without 5 stacks or a combination.
- Under every ceiling in power_budget.md rule 2, counted with items that hook skills (Ember Edge, Spellsurge Crown, Overwound Spring).
- No skill is a plain upgrade of another (criteria C5).
- Use the game's own terms: Armor Shred, Fracture, Wet, Exposed, Restrained, the surface names.

Step 4: the table, all 15.
| Status (kept / reworked / new) | Name | Discipline / archetype | Rank | Who uses it (Scout / Assassin / Marksman / all) | AP | Energy | Cooldown | Memory | Range | Area | Charge | Roll | Dice, type | Effect (card sentence) | Question it asks | Sets up or pays off | Cost | Loses when |
Under each reworked row, a "was" line with the old numbers.

Step 5: check the set.
- Each skill against guideline 8's tests: name any it fails.
- The worst case: the line's best stat at level 8, one hooking item, the strongest setup and payoff together. Name any ceiling it nears.
- One strong 2-turn sequence for the Assassin and one for the Marksman, so the combo is visible.

Then stop. I'll pick what goes in the catalog.
```

## Mage line: Mage, Battlemage, Stormcaller

```text
Build a 15-skill set for the Mage line: Mage, Battlemage, Stormcaller.
Rework the line's existing skills first, then add new ones to reach 15.

Read first:
- docs/combat/skill_design.md: "The rules", every guideline in "Designing a skill", "Where the catalog falls short today", and the skill list
- docs/direction/power_budget.md: rules 1 to 5
- docs/combat/stats_design.md: sections 2, 4, 5 and 6
- data/run/class_table.gd: the line's rows
- scripts/skills/discipline.gd: the archetype blurbs for the line's disciplines

The line, from data/run/class_table.gd:
- Mage (levels 1 to 3): Unarmored, Move 4, Staff, can carry a tome. 6 memory slots.
- Battlemage: Mail, Move 4, adds Sword, can carry a tome.
- Stormcaller: Unarmored, Move 4, adds Dagger, can carry a tome.
- Disciplines: the Mage and Battlemage have Cinder and Torrent; the Stormcaller has Torrent and Tempest. Each school has one archetype. Each class may also reach rank 1 of one outside discipline.

Line notes:
- The classes don't share both disciplines: Torrent is shared by all three, Cinder by the Mage and Battlemage, Tempest by the Stormcaller alone. Give Tempest its own skills, and make Torrent the skills that tie the line together.
- Magic reads the ground: each school's Advantage is its target standing on its ground (Cinder oil or fire, Torrent water or ice, Tempest water or smoke). Setups and payoffs should come from that.
- The Battlemage's Sword means MELEE and BLADES skills are open to it; give it at least one reason to stand close.
- The Mage has 6 memory slots, not 4: the memory-cost rule means they must not all fit in 6.
- The hybrids (Steam Burst, Storm Surge, Mudslide, Thorn Volley) cross lines. Rework them for every line that can learn them.

Step 1: the feel. Write it yourself from the rows above, for:
- the Mage (levels 1 to 3): what it does before it promotes
- the Battlemage and the Stormcaller: what each one's armor, Move and new weapon add
- each archetype in the line's disciplines: its job
- each class's weakness, which the skills must not cover, so it still needs items and allies
Show this before anything else, so I can correct it.

Step 2: the existing skills.
List every catalog skill the line can learn: its disciplines, its weapon groups, and the personal skills of recruits in this line.
For each, one verdict:
- Keep: it already passes guideline 8
- Rework: say which test it fails and what changes
- Cut: it can't be fixed without becoming another skill
Skills in "Where the catalog falls short today" must be reworked or cut, not kept.
A skill another line also learns (an outside discipline at rank 1, a shared weapon group, a hybrid): rework it for every line that uses it, and name the lines affected.

Step 3: fill to 15 with new skills.
The 15 kept, reworked and new skills together must cover:
- Some skills every class in the line uses: no weapon need, or a weapon all three hold
- At least 3 that only the Battlemage uses well, and at least 3 that only the Stormcaller uses well, through a weapon it alone holds or because they fit its armor and Move
- At least 3 per archetype, so a player can lean into one
- At least 4 setups and 4 payoffs (guideline 3), naming each pair, including pairs with other lines' skills
- 2 or 3 instants, at least one defensive
- At least one rank 1 and one rank 2 per discipline used
- At most 3 that only hit one target with no other effect
- Memory costs that don't all fit in the class's slots, so the player must choose
Two players with this line, picking different promotions and archetypes, should end up with different kits.

Hard limits:
- Only the line's disciplines, or rank 1 of one outside discipline.
- A physical skill needs one of the weapon groups the line's classes hold (MELEE, BLADES, LIGHT, SHOTS).
- Only effects SkillDef already has, unless you mark the skill "needs new code" and say what.
- No random chances. No damage straight to HP. No tier 3 status without 5 stacks or a combination.
- Under every ceiling in power_budget.md rule 2, counted with items that hook skills (Ember Edge, Spellsurge Crown, Overwound Spring).
- No skill is a plain upgrade of another (criteria C5).
- Use the game's own terms: Armor Shred, Fracture, Wet, Exposed, Restrained, the surface names.

Step 4: the table, all 15.
| Status (kept / reworked / new) | Name | Discipline / archetype | Rank | Who uses it (Mage / Battlemage / Stormcaller / all) | AP | Energy | Cooldown | Memory | Range | Area | Charge | Roll | Dice, type | Effect (card sentence) | Question it asks | Sets up or pays off | Cost | Loses when |
Under each reworked row, a "was" line with the old numbers.

Step 5: check the set.
- Each skill against guideline 8's tests: name any it fails.
- The worst case: the line's best stat at level 8, one hooking item, the strongest setup and payoff together. Name any ceiling it nears.
- One strong 2-turn sequence for the Battlemage and one for the Stormcaller, so the combo is visible.

Then stop. I'll pick what goes in the catalog.
```

## Acolyte line: Acolyte, Druid, War Priest

```text
Build a 15-skill set for the Acolyte line: Acolyte, Druid, War Priest.
Rework the line's existing skills first, then add new ones to reach 15.

Read first:
- docs/combat/skill_design.md: "The rules", every guideline in "Designing a skill", "Where the catalog falls short today", and the skill list
- docs/direction/power_budget.md: rules 1 to 5
- docs/combat/stats_design.md: sections 2, 4, 5 and 6
- data/run/class_table.gd: the line's rows
- scripts/skills/discipline.gd: the archetype blurbs for the line's disciplines

The line, from data/run/class_table.gd:
- Acolyte (levels 1 to 3): Unarmored, Move 4, Mace and Staff, can carry a tome.
- Druid: Unarmored, Move 5, adds Spear, can carry a tome.
- War Priest: Plate, Move 3, adds Sword, can carry a tome or a shield.
- Disciplines: Verdant and Tremor, each with one archetype. Each class may also reach rank 1 of one outside discipline.

Line notes:
- This is the support line: heals, Cleanse, Armor and Barrier refills and buffs live here. Support skills are also setups, so name what each enables for an ally.
- Healing must not make the party immune: no heal that out-paces a hit's damage every turn. Check heals against the scale table in stats_design.md section 6.
- The promotions split by armor and weapon: the War Priest's Plate and Sword make it a front-line support, the Druid's Move and Spear a mobile one.
- Verdant reads brambles and Tremor reads rubble: their setups should make that ground.

Step 1: the feel. Write it yourself from the rows above, for:
- the Acolyte (levels 1 to 3): what it does before it promotes
- the Druid and the War Priest: what each one's armor, Move and new weapon add
- each archetype in the line's disciplines: its job
- each class's weakness, which the skills must not cover, so it still needs items and allies
Show this before anything else, so I can correct it.

Step 2: the existing skills.
List every catalog skill the line can learn: its disciplines, its weapon groups, and the personal skills of recruits in this line.
For each, one verdict:
- Keep: it already passes guideline 8
- Rework: say which test it fails and what changes
- Cut: it can't be fixed without becoming another skill
Skills in "Where the catalog falls short today" must be reworked or cut, not kept.
A skill another line also learns (an outside discipline at rank 1, a shared weapon group, a hybrid): rework it for every line that uses it, and name the lines affected.

Step 3: fill to 15 with new skills.
The 15 kept, reworked and new skills together must cover:
- Some skills every class in the line uses: no weapon need, or a weapon all three hold
- At least 3 that only the Druid uses well, and at least 3 that only the War Priest uses well, through a weapon it alone holds or because they fit its armor and Move
- At least 3 per archetype, so a player can lean into one
- At least 4 setups and 4 payoffs (guideline 3), naming each pair, including pairs with other lines' skills
- 2 or 3 instants, at least one defensive
- At least one rank 1 and one rank 2 per discipline used
- At most 3 that only hit one target with no other effect
- Memory costs that don't all fit in the class's slots, so the player must choose
Two players with this line, picking different promotions and archetypes, should end up with different kits.

Hard limits:
- Only the line's disciplines, or rank 1 of one outside discipline.
- A physical skill needs one of the weapon groups the line's classes hold (MELEE, BLADES, LIGHT, SHOTS).
- Only effects SkillDef already has, unless you mark the skill "needs new code" and say what.
- No random chances. No damage straight to HP. No tier 3 status without 5 stacks or a combination.
- Under every ceiling in power_budget.md rule 2, counted with items that hook skills (Ember Edge, Spellsurge Crown, Overwound Spring).
- No skill is a plain upgrade of another (criteria C5).
- Use the game's own terms: Armor Shred, Fracture, Wet, Exposed, Restrained, the surface names.

Step 4: the table, all 15.
| Status (kept / reworked / new) | Name | Discipline / archetype | Rank | Who uses it (Acolyte / Druid / War Priest / all) | AP | Energy | Cooldown | Memory | Range | Area | Charge | Roll | Dice, type | Effect (card sentence) | Question it asks | Sets up or pays off | Cost | Loses when |
Under each reworked row, a "was" line with the old numbers.

Step 5: check the set.
- Each skill against guideline 8's tests: name any it fails.
- The worst case: the line's best stat at level 8, one hooking item, the strongest setup and payoff together. Name any ceiling it nears.
- One strong 2-turn sequence for the Druid and one for the War Priest, so the combo is visible.

Then stop. I'll pick what goes in the catalog.
```
