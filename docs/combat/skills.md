# Skills: disciplines, archetypes and learning requirements

Code: `scripts/skills/` (`discipline.gd`, `skill_def.gd`, `skill_catalog.gd`). Learning gate: `Unit.learn_block_reason`.

## Requirements
A `SkillDef` is an `Ability` with a primary `discipline`, an `archetype` and `requirements` (discipline id -> rank). A unit
can learn it when it meets **every** listed rank. Most skills list one ("Requires 2 Rogue"). Hybrids list several
("Requires 2 Cinder, 1 Torrent"): Steam Burst, Storm Surge, Mudslide and Thorn Volley. The primary discipline sets the
stat and the first part of the school label; hybrids read "CINDER + TORRENT . HYBRID". Attribute scores are not checked.
Set a hybrid with `"req": {&"cinder": 2, &"torrent": 1}` in the catalog row's extras.

Ranks live in `UnitData.discipline_ranks` (`{ &"rogue": 2 }`) and `Unit.discipline_ranks`. A class sets its home disciplines,
and an outside discipline stops at rank 1 (`OUTSIDE_RANK_CAP`, `Classes.can_spend`). `Unit.learn()` returns false when blocked;
`Unit.learn_block_reason(a)` gives the message ("Death Mark needs 2 Rogue (has 1)."). The tooltip shows
"Requires 2 Rogue (you: 1)." and the subtitle reads e.g. ROGUE . ASSASSIN.

## Choosing skills
A party member picks 1 of up to 3 skills at each level, and one to start (`PartyUnit.skill_offer`). Offers are only skills its ranks and
class weapons allow. Choices are kept on the member and in the save.

## Learned vs memory slots
`Unit.learn()` always learns a skill that passes the rank check. It goes into memory if there is room for its `memory_cost` of 1 to 3
slots (`skill_slots`), otherwise into the library. Only memorized skills reach the hotbar. `memorize(a)` / `unmemorize(a)` swap them,
`learned_skills()` / `memorized_skills()` read them. The inventory window's Skills tab shows both and lets you click to swap.

## Skill Attributes (code name: disciplines)
| Branch | Stat | Discipline | Archetypes |
|---|---|---|---|
| Combat | STR | Warrior | Vanguard, Sentinel |
| Techniques | DEX | Rogue | Assassin, Skirmisher |
| Techniques | DEX | Ranger | Deadeye, Pathfinder |
| Arcane | INT | Tempest, Torrent, Cinder | (one school each) |
| Divine | WIS | Verdant, Tremor | (one school each) |

## What a skill can do
Dice, damage type, area, charge time, cooldown, AP, Energy and memory cost, plus these fields on `SkillDef`:
- `apply_status` / `apply_status_turns`: puts `exposed`, `restrained`, `wet` or a timed buff on each victim that was hit.
- `vs_status` / `vs_status_mult`: victims with that status take multiplied damage (Glacial Spike vs Wet).
- `ground`: leaves or changes a surface (oil, water, cold, fire, brambles, rubble, smoke, wind, lightning).
- `heals`, `cleanses`, `restores_armor`, `restores_barrier`: support skills.
- `consumes_stacks`: spends Armor Shred or Fracture for a status tier (`SkillCatalog.CONSUMERS`).
- `instant`: also usable as a reaction, at 1 AP more. List: `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`.
- `personal_to`: only that named recruit can use it.
- `required_weapons`: a physical skill needs one of these wielded.

## Not built
Taunt and intercept, stealth, Overwatch, updrafts, and leaps as skills (Jump is a move action). The archetype blurbs in `discipline.gd` keep the design intent.

## Adding a skill
Append a row to `SkillCatalog._rows()`. Everything else (school label, requirement line, learning gate) follows.
`PartyUnit.build` (`scripts/progression/party_unit.gd`) gives each party unit every catalog skill its ranks allow, so this covers exploration fights too. `BattleView.grant_class_skills` (default on) does the same for standalone battles. Skills past the memory slots stay learned, not memorized.

## Inventory window UI
The stats panel of the equipment window (`ui/inventory/equipment_window.gd`) has two tabs.
- **Stats:** vitals, attributes, then a Status section (title, rule, icon row) with the unit's status effects and Armor Shred / Fracture stacks (`ui/inventory/status_text.gd`). The corner number is turns left, or the stack count.
- **Skills:** a Memory section (one square per skill slot, empty ones blank) and a Learned section (every learned skill; ones in memory are drawn inverted). On your own units a click memorizes a skill or takes it out of memory; enemy previews are read-only.
The Stats page keeps `PAGE_MIN_HEIGHT`. The Skills page fills the same space, wraps its rows and hint text, and scrolls vertically when there are many skills.

## Weapon requirements (roadmap Phase 3)

Physical skills need a wielded weapon type, listed in `scripts/skills/skill_catalog.gd`, and scale with that weapon, so the grade column there is ignored. Without the weapon a skill stays memorized but leaves the action list.
