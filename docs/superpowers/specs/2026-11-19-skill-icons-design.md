# Skill icons and keyword icons

Owner request, 2026-11-19: every skill gets an icon as simple as BG3's spell icons, shown on the skill card and beside the
skill's name in the combat preview's list. Rules text gets small icons in front of stats and keywords, with the keyword in
colour (reference: a pixel tactics game's "Range 1, Hit 95%", "become [icon] Chilled"). It must look like it was always part
of the HUD.

## Look (owner picked, after five rounds of mockups)

- **Geometric tribal glyphs.** Flat 2D vector, thick uniform lines, square ends, sharp mitred corners, maze-like negative
  space, bracket or square frames. No gradients, glow, shading, texture, hand-drawn wobble or round "childish" shapes. Brief:
  "minimalist geometric glyph, stylized tribal runes, Avatar-style elemental sigils".
- **Parchment slot.** The icon sits in the HUD's art box (parchment `#e9dfc4`, 2 px ink border), not on charcoal.
- **One colour per discipline**, muted pastel-neon: Cinder coral `#f0736a`, Torrent cyan `#4cb8c8`, Tempest lavender
  `#8f84e0`, Tremor lime `#a6cc3e`, Verdant mint `#5ccf9a`, Warrior gold `#e6b84a`, Rogue rose `#e07aa8`, Ranger blue
  `#6fa0e8`. Both archetypes of a discipline share it.
- **Keyword icons** are the same style on a 16 px grid with 2 px lines (the HUD's one-art-pixel rule), so they sit in 16 px
  text. Stats keep their HUD meaning colours: Health green, Armor / Shred grey, Barrier / Fracture violet, Damage red.
  Plain stats (Range, Move, Ticks, Turns) are ink. Statuses take their element's colour.
- **Energy and AP costs stay as they are**: the Battery pips (`ui/hud/cost_pips.gd`). The new AP / Energy icons only
  appear inside rules text.
- The font stays `ui/theme/fonts/gbc_font.fnt`.

## Approaches

1. **One white SVG per glyph, tinted from data** (picked). Godot imports SVG crisp at any size; the art box tints with
   `modulate`, rich text with `[img color=#hex]`. One glyph serves any colour.
2. Glyphs drawn in code (`_draw()` from a path table): no files, but inline text needs textures, so it would bake images at
   runtime. More code for the same result.
3. SVGs with colour baked in: simplest at first, but every colour change edits files.

## Build

- `ui/icons/signs/<archetype>.svg`: the 16 archetype signs, 48 px viewBox, white strokes.
- `ui/icons/skills/<skill_id>.svg`: a skill's own glyph. **Optional**: a skill without one shows its archetype's sign, so all
  326 skills have an icon now and their own glyphs can come an archetype at a time.
- `ui/icons/keywords/<name>.svg`: the 16 px keyword icons.
- `ui/shared/icons.gd`: the one lookup. `skill_icon(ability)` -> texture or null, `skill_color(ability)`,
  `keyword(word)` -> [texture, colour] or empty, and `rich(text)` which turns `[Word]` marks into
  `[img color=..]` + coloured word BBCode for a RichTextLabel.
- Skill card (`ui/hud/ability_card.gd`): the art box shows the skill icon tinted (weapons keep their own item icon,
  initials remain the last fallback). On stat rows the icon replaces the caption word, as in the reference (Range, Radius,
  Hit, Charge, Damage); Resist and Scales keep their words, and the card stays 320 wide. Text pages become RichTextLabels
  fed by `Icons.rich()`, so `[Wet]`-style marks render as icon + coloured word instead of being stripped.
- Combat preview list (`scripts/tools/combat_preview.gd`): a skill entry's button shows the icon beside the name.

## Revision, 2026-11-19 (owner saw it in game)

- The first signs were smooth vectors with 4.6 px lines: out of place beside the pixel font. Signs are now drawn on a 20 px
  grid with 2 px lines and baked to hard-edged PNGs (`tools/bake_icons.gd`, alpha cut at half); the art box shows them at
  2x with no smoothing, like the font. The SVG stays the source; rerun the bake after editing one.
- Sign colours use the darker keyword shades, so they sit with the ink instead of glowing.
- Stat rows: icon plus a three-letter label (RNG, RAD, HIT, RES, CHG, DMG, SCL); the icon alone was too vague.
- The Damage row shows what the hit runs into: Barrier icon and violet for magic, Armor icon and grey for physical, and
  the type shortened to MAG / PHY so the card stays 320 wide.

- Ground surfaces and spell objects got keyword icons too, matched in either case: fire tiles, water, ice, oil, brambles,
  rubble, smoke, storm, tornado, orb, shard, seed, grove, sap. "Wall" is left plain: the text uses it for map walls as well
  as spell walls. Plain "fire" is left plain for the same reason ("fire shapes"); only "fire tile(s)" matches.

## Left to the builder

- Per-skill glyphs beyond the signs (next phase, an archetype at a time).
- Item text and status text inline icons follow the same `Icons.rich()` path.
