# HUD cohesion: decisions

The owner's answers, 2026-11-17, after a play test: "it just looks not seamless, it's inconsistent". The rules as they stand: `docs/ui/hud_style_rules.md`.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Text sizes | 16 to read, 8 for tags, 32 / 48 / 64 for display. No 12 or 14 | The bitmap font is crisp only at whole multiples; mixed scales looked uneven | a second font is added |
| Lines | Every line, gap and bar a multiple of 2 px | One art pixel; 1 px lines looked foreign | |
| Hotbar keys | Inside each cell: a key band at the top, a 2 px rule, the name under it at 8 px | Owner, from a screenshot | |
| Skill card | Compact beside the unit while aiming (name, cost, stats); Alt shows the rules. Art box 44 px, a hotbar cell's size. Card 620 px tall at 16 px text | The card blocked the board; one box size for skills everywhere | text sizes change |
| Log and hotbar | The hotbar stays on the enemy's turn, greyed and locked. The log and the attack preview share one text tab on top of the center frame: its width, open at the bottom, behind the AP / Energy tabs, always 3 lines, always up in a fight | The log jumped when the hotbar hid; the box grew and shrank with its text | |
| Text in the tab | One line per row, never wrapped. Preview: action, roll, damage. Effects: chips with values on top of the tab, full text on hover. Log: main part per line, breakdown on hover | Multi-line text clipped in a fixed box | |
| Side panel | END TURN, then ESC BAG MAP / LVL SKL GRP; 48 px columns. HEAL removed | Owner: replace HEAL with skills; the panel was too wide | |
| Spacing | 4 px in a group, 8 px between groups and inside frames; the AP and Energy tabs touch | Owner: the spacing looked inconsistent | |
| Wide panels | Too wide for either side of the unit: below it, the diamond centred on top | Owner, from the level-up offer | |
| Level-up offer | Three compact skill cards side by side with Take buttons and Later; 1 / 2 / 3 pick | The same card as everywhere else, instead of a wall of text | |
| Memory | The SKL button on the side panel opens the gear window's Skills tab | Memory existed only behind Bag; nobody found it | |
| Turn chips | Names at 8 px, 13 letters, never cut with dots; a too-long name keeps its last word or a set `short_name` | | |

## Open / deferred
- `ui/hud/frame_box.gd` (encounter card, world map) still draws 1 px corner nicks and ring; outside the combat HUD, left for a later pass.
- The 8 px cell names are small at 1080p: judge in play.
