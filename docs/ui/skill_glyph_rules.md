# Skill glyph rules

The owner's rules for a skill's own glyph, 2026-11-19. A glyph tells what a skill does before the player reads it: the
frame says its category, the motif inside says how. Look: `docs/superpowers/specs/2026-11-19-skill-icons-design.md`.

## The rule

**Glyph = frame + motif.** One frame for the skill's category, one solid-stencil motif inside, in the discipline's colour.
Every other skill in the archetype must differ from it in frame or motif.

## Frames (full list)

The frame is a 2 px line on the 20 px grid's edge.

| Frame | Category | Means |
|---|---|---|
| Full box | Strike | damage to one target |
| Corner brackets | Area | hits several tiles or units |
| Box open on the right | Mobility | you move; the motif leaves through the gap |
| Box split in two halves (gaps top and bottom centre) | Control | moves or locks enemies: push, pull, Restrain, Stun, spends stacks for a status |
| Diamond | Support | heals, buffs or shields allies |
| Broken (dashed) box | Terrain | leaves something on the board: walls, seeds, storms, fire |

## Motifs (full list)

Solid stencils: filled shapes with cut-outs (option B, owner 2026-11-19). A new motif is added here before it is used.

| Motif | Means |
|---|---|
| Blade | a weapon hit |
| Arrow | something moves: pointing right (away from you) = you go or the enemy is pushed; pointing left (at you) = pulled in |
| Dashes | reach, in tiles |
| Crack | breaks or spends Armor Shred / Fracture |
| Ring | around you |
| Burst | an explosion or a big hit |
| Block | a unit, the target |
| Chain | a tether or a drag |
| Shield | guards, armor (added for Sentinel, 2026-11-19) |
| Eye | watches, marks or taunts (added for Sentinel, 2026-11-19) |
| Smoke | smoke, stealth (added for Assassin, 2026-11-19) |
| Hourglass | turn order (added for Assassin, 2026-11-19) |
| Swap | trades places, in space or in the turn order (added for Assassin, 2026-11-19) |
| Target | a shot, a ranged hit (Ranger) |
| Bolt | lightning (Tempest) |
| Wind | wind, storms (Tempest) |
| Wave | water (Torrent) |
| Frost | ice, cold (Torrent) |
| Flame | fire (Cinder) |
| Cross | healing (Verdant) |
| Thorn | vines, brambles (Verdant) |
| Wall | stone, walls (Tremor) |
| Quake | quakes, faults (Tremor) |
| Orb | an orb |
| Seed | a seed |

An archetype's element motif (its discipline's: Bolt, Wave, Flame...) is the default for its plain damage skills; the
mechanic motifs (Crack, Arrow, Chain...) win when the skill's text names that mechanic.

Inside the Support diamond the motif is drawn at half size (`transform="translate(5 5) scale(0.5)"` in the SVG), so it
clears the diamond's lines.

Source paths for both lists: `ui/icons/skills/*.svg` (each glyph's SVG has the frame path first, the motif path second).

## Files

- `ui/icons/skills/<skill_id>.svg`: white, 20 px. `tools/bake_icons.gd` bakes the PNG; `ui/shared/icons.gd` tints it in the
  discipline's colour. A skill with no file shows its archetype's sign (`ui/icons/signs/`).
- `tools/make_skill_glyphs.py` holds every frame, motif and skill pick in one table and writes the SVGs: add a skill there,
  run `python tools/make_skill_glyphs.py`, then rebake: `godot --headless --path . --script res://tools/bake_icons.gd`.

## Every skill's glyph (full list)

All 326 skills have one. The list is `GLYPHS` in `tools/make_skill_glyphs.py`, one line per skill: `skill_id: (frame,
motif)`. Vanguard, Sentinel, Assassin and Skirmisher were picked with the owner one by one; the other twelve archetypes are
a first pass (2026-11-19) picked from each skill's effect text and data. Change a line there, rerun the script and the bake.

## Gear glyphs

Gear has its own glyphs, always **ink**, so it never reads as a skill (owner, 2026-11-19, after five styles):

- **Weapons**: a line glyph per weapon family (sword, spear, axe, mace, bow, crossbow, dagger, staff): 2 px strokes, a dot
  accent, frameless, like the move glyphs. A weapon's attack shows its weapon's glyph.
- **Main items**: a sign built like the archetype signs (a boxed frame with gaps, stepped lines, spirals, a dot), one per
  object the item's name names: ring, boots, armor, shield, cloak, charm, crown, gauntlet, lens, banner, horn, censer,
  belt, kit, book; cursed items show the cursed sign.
- **Consumables**: the same sign build in a frame with a notched neck: potion, bomb pot, vial, jar.
- An item gets the glyph its name names, else its weapon family, else its category's. The words and the per-item result
  live in `tools/make_item_glyphs.py` (`KEYWORDS`, `CATEGORY`, `OVERRIDES`), which writes `ui/icons/gear/*.svg` and
  `ui/shared/item_glyphs.gd`. Rerun it and the bake after a change.
