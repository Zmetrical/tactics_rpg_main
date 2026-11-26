# HUD style rules

The owner's rules for a coherent interface, 2026-11-17. Every HUD element follows them; `scripts/tests/hud_style_test.gd` checks the ones code can check. Why: `docs/decisions/ui/2026-11-17-hud-cohesion.md`.

## 1. Text

The font is a bitmap drawn at 2x (`ui/theme/fonts/gbc_font.fnt`, glyphs 8 px, the theme draws them at 16). Only whole multiples stay crisp.

| Size | Use | Examples |
|---|---|---|
| **16** | Everything a player reads | names, numbers, buttons, card text and stats, the log |
| **32, 48, 64** | Display | dice, AC, banners |

No other size. **No 8 px text** (owner, 2026-11-19: it doesn't fit the game): every tag that was 8 is 16 now. Where 16 px
doesn't fit, the design changes instead of the size: a skill's hotbar cell shows its sign (`ui/shared/icons.gd`, 20 px, its
discipline's colour) and a move action (Dash, Jump, Disengage, Pass) its ink glyph, under the 16 px key band; gear and weapons
keep their names at 16 (owner, 2026-11-19: glyphs for gear didn't fit the UI); turn chips are 104 px and hold 8 letters (`TurnChip.NAME_CHARS`); an empty one-cell gear
slot shows a 3-letter code (`UnitView.SLOT_SHORT`: PRI SEC MN1 BK1); the skill card's strip is 16 with the cooldown as an
icon line. 12 and 14 render soft next to 16; they are out.

## 2. Lines and spacing

Every border, separator, gap and bar is a multiple of **2 px**, one art pixel. No 1 px lines.

Groups are set apart by the HUD's divider (`ui/hud/hud_divider.gd`): upright between the hotbar's blocks, lying down under the AP bar and under the Energy bar. **Separators join into one grid** (owner, 2026-11-18): plain 2 px ink lines, no diamond caps, each reaching to the frame or the line it meets so every meeting is a clean T. Under the AP / Energy wall the block divider takes over on the rule: the wall's double line above, the single line below. AP and Energy are two tabs, each its own frame, sharing one wall: they touch and their borders overlap into one line, which runs on down into the divider between the weapon and skill blocks. No gap, no channel, no divider between them. The Energy pips and the Borrow slot are set apart by a 2 px ink line.

One spacing scale: **4 px** inside a group (cells, buttons, rows), **8 px** between groups, inside frames (padding) and between frames. Hotbar cells and side buttons are 44 px tall, so their rows line up.

**Blocks sit centred in their lines** (owner, 2026-11-18): in the hotbar's center frame, each block (hands, weapon actions, skills) is 8 px clear of every line around it: the frame's inner line, the block dividers and the rule under the AP / Energy bars. Measure to the line you see, not to the frame's edge. The frame's double line is 6 px deep, so the frame pads 14 at the sides and bottom, and 6 at the top, where the rule sits 2 px above the frame. The block dividers are the bare 2 px line with the 8 px section gap each side, and they run from the rule down to the frame's inner line. The gear panel and the side panel follow the same rule: frames pad 14 all round, and the rule between their blocks is the bare 2 px line, running side to side to the frame's inner line. `hud_style_test` measures all of this.

## 3. One component per kind of thing

The same thing looks the same everywhere.

| Thing | Component | Where it shows |
|---|---|---|
| A skill | The skill card (`ui/hud/ability_card.gd`): compact top (name, cost, stats), Alt for rules | hotbar hover, beside the unit while aiming, the level-up offer |
| A skill's slot | The hotbar cell (`ui/hud/hotbar_slot.gd`): key band, 2 px rule, the skill's sign or the move's glyph (a name for anything else) (its name only when it has no picture) | hotbar; the card's art box is the same 44 px |
| A unit | The profile panel (`ui/hud/unit_panel_3d.gd`) | beside the unit |
| What happened, what an attack would do, what a thing is | The text tab (`Hotbar.top_tab()`): **one line, as a rule**, never wrapped. The log's newest line; longer text plays out a piece at a time. The attack preview as one line (action, chance, damage), the full roll on hover. A damage line's breakdown on hover `[+]`. Overworld messages, arrival text and hover hints use the same line | on top of the center hotbar frame, its width, open at the bottom like the AP and Energy tabs, fights and exploring |
| A member's gear, stats, skills | Its own spatial panel each (`ui/spatial/pages/gear_page.gd`, `stats_page.gd`, `skills_page.gd`), beside the member; each footer links to the other two | BAG, SKL, while exploring and in fights. In a fight: gear moves cost 1 AP through the battle, weapon onto weapon swaps, no bag; another unit, or not its turn, is only to look at; the board waits while one is open. The equipment window is left only for the combat preview |
| What changes an attack | An effect chip (`ui/hud/effect_chip.gd`): a small tab with its value ("STRONG +25%"), full text on hover, 8 px apart. **Only what changes this attack's odds, damage or result** (`EffectChip.important`): Advantage, Disadvantage and their cancelling, Strong, Behind, High ground, a status it inflicts on hit. Energy gained or spent, the base accuracy and item passives get no chip: they wait on the preview line's hover | a strip on top of the text tab |
| A choice of skills | Compact skill cards side by side, one height, Take buttons in a line | the level-up offer |

## 4. Fixed homes

Every HUD element keeps one place. Showing a state never moves anything else: an element that has nothing to do greys out and locks in place, it does not leave the layout.

- The turn order is centred at the top, in its own row (`battle.tscn` TopCenter), whatever sits beside it. The "X's turn" tab drops in just under it, toasts under that. The top left holds the map info strip (standalone battles) and the combat preview's fight tools (END TEST, free mode, pages); the top right the charging spells. Outside a fight the preview's ONE SKILL / FULL FIGHT tabs sit top centre, since no turn order is up and its catalog panel owns the top left.
- The hotbar stays on the enemy's turn, greyed, showing your unit's bar.
- The text tab is always up, always one line tall: it never grows, shrinks or hides. Text never wraps in it.
- A spatial panel (level-up, loot, shop, events) too wide for either side of its unit goes **below** it: centred under the unit, the unit's diamond centred on its top edge, untilted.

## 5. Words

Side buttons are three letters: ESC BAG MAP / LVL SKL GRP. **SKL** opens the gear window on its Skills tab (memory). HEAL gave its place to SKL; the flask is H and its item cell.
