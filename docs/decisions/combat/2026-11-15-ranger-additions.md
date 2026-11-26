# Ranger additions: decisions

The owner added five Pathfinder skills (Boomerang Shot, Prey Circuit, Barbed Tether, Running Fire, Momentum) and two Deadeye skills (Returning Bolt, Barrage Stance) on 2026-11-15, with their numbers, and asked to rework anything similar. Built the same day. The owner's calls are marked; the rest are Claude's readings of the owner's text and calls made while building, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Numbers (owner) | As given, but for three cooldowns (below) | | Playtests |
| Bullseye Line (owner) | Cut: Returning Bolt replaces it | Both fire down a line, the first unit full, the rest a share, allies too | |
| Momentum (owner) | Each hit gives +1 Move on your next turn, up to 2 / 3 / 4 hits, in place of a sooner turn | Turn tempo is the Skirmisher's (Keep the Beat, Call the Cue) | |
| Barbed (owner) | Barbed Tether's link is called Barbed | Tether is a Pathfinder skill already | |
| Other overlaps checked | Running Fire and the Skirmisher's Running Shot share a word, not a rule. Barrage Stance and Plant Your Feet are both "until you walk" stances; they stack. Boomerang Shot and Ricochet Shot don't overlap: one comes back to be caught, the other jumps to a second enemy. Left as they are | | |
| Engine | `SkillDef.ranger_kind`, run by `Battle._use_ranger`. Prey Circuit and Barbed are board objects; Boomerang's Rebound tile too | | |
| Boomerang's Rebound tile | The free tile nearest the middle of the line between you and the target. A Catch needs a walk onto it; an uncaught one goes when your turn ends | "A Rebound tile" names no place | |
| Prey Circuit | A channel: using another skill lets it go; walking keeps it. Using Prey Circuit again picks the dash tile, free, even on its cooldown. With no dash tile picked it shoots from where you stand. The Prey leaving your weapon's range ends it with no shot | | |
| Prey Circuit's dash | In a straight line, through no wall or stone, to a free tile. Each enemy passed is pushed 1 tile to one side if it is free; allies are passed. The first enemy passed becomes the Prey | | |
| Barbed Tether | The line is the aim's straight line from you; the shot passes allies to the first enemy. You dart to the free tile 2 from it nearest you. The tether's own shot doesn't count toward the extra Shred | | |
| Running Fire | First click: where you run, a straight line up to its tiles, every tile free. Second click: the way to shoot. The run costs no AP and draws no opportunity attacks | "Walk up to 2 tiles free" | The owner wants it to draw attacks |
| Momentum's count | One hit a use, however many enemies it hits; any skill or weapon attack that damages an enemy | "Each skill that hits" | |
| Returning Bolt | Its line runs to your weapon's range or the first wall. The first unit takes two hits: full on the way out, the share on the way back | | |
| Barrage Stance | The lane is 3 wide, straight ahead the way you faced when you took the stance, out to the shot's range. It works on Bow and Crossbow weapon attacks and one-target weapon-dice skills, not on the new skills above | "A fan 3 wide" | |
| Cooldowns (owner) | Barbed Tether, Boomerang Shot and Returning Bolt at 2, not 3, so the catalog's average stays under the 2.3 `energy_economy_test` allows | It was 2.308 with all three at 3 | Later archetypes push the average up again |
| AI | No planning for these: they work for the player; enemies don't know them yet | | Enemies get Ranger skills |
