# Spatial UI — design

Rule first: **a screen that belongs to something in the world is drawn beside that thing**, in the unit profile panel's
language. Screens that belong to nobody stay flat on screen. Decisions: `docs/decisions/2026-11-14-spatial-ui.md`.
Motion follows `docs/ui/motion_rules.md` (motion never owns layout; arrivals `TRANS_BACK` + `EASE_OUT`).

## 0. Layout rule: the diamond (owner, 2026-11-18)

Every run screen is laid out on one grammar. **Centre: the thing you are dealing with. Left: what you are looking at.
Right: who it is for.** The member the screen is about is the hinge: each panel puts **its own diamond icon** on one of
three slots around that member, all one short distance `R` (110 px, where a profile sits) from them
(`ui/spatial/panel_rig.gd`). A true diamond, close to the member (owner: "too wide or too far from the unit", "the
center is too far still"):

```
                 [preview]   [profile]
                     ◆ W ─ member ─ E ◆      (side panels share a bottom line just under the member, and grow up)
                           R
                         S ◆
                   [ centre panel ]          (grows down)
```

| Slot | Holds | Form | Examples |
|---|---|---|---|
| **S** (below) | The screen itself: the place, person or pile you deal with | A middle panel (`set_middle()`, shared width `MIDDLE_W`) **docked at the screen's bottom centre, 8 px clear** (`dock_bottom`; owner, 2026-11-18: "every centre spatial ... at the bottom"), facing the camera, its diamond on the top edge, content centred | Shop, spoils, campfire, event cards and the hub menu |
| **W** (left) | The preview of what is picked: an item, a skill, an offer | Its own tilted spatial panel (`show_card(card, head)`), the item's letter in its diamond, on the edge next to the member | The item card in the shop, the spoils and the bag; the skill card in the skills panel (a bare `AbilityCard`, its coloured face kept) |
| **E** (right) | The member it is for or about | Their profile (`unit_panel_3d.gd`), or the member's own panel (gear, skills, stats) in its place | The buyer in the shop, the member at the spoils and the campfire; the bag |

Rules that keep it seamless:

1. **Placed by the diamond.** A panel's diamond centre lands on its slot (`set_rig(rig, slot)`). The side panels' diamonds
   sit `SIDE_DIAMOND_UP` (68 px, a profile's) above their frame's bottom, so W and E share one bottom line just under the
   member and grow upward; S grows downward. A side frame is at least a profile tall (`SIDE_MIN_H`).
2. **Nothing moves anything else.** Opening, closing or growing a panel (a preview, an item card) never shifts another;
   there is no rise-to-avoid. Side panels grow up and the centre panel down, so no panel can cover another.
3. **Empty slots stay empty.** No preview: W is empty and nothing closes the gap. No member profile: E is empty.
4. **The camera frames the diamond.** A screen opening glides the camera so the member sits `RIG_LIFT_PX` above the screen's
   centre (`screen_host._frame_rig`). If the centre panel would still run off the bottom, the whole diamond rises
   together (`PanelRig.shift_y`), never one panel alone.
5. **Nothing hangs below a panel.** A preview is a panel of its own. The one exception left is a skill card under a combat
   profile.

**Enemy and AI attacks** (owner, 2026-11-19): the same decision panel shows the attack about to land, "GOBLIN ATTACKS
YSOLDE" over the ability, the roll and the damage, with no buttons; it goes when the attack is done, and the hotbar steps
back meanwhile (`BattleUI.show_attack_preview(forecast, heading)` / `hide_attack_preview`).

**Results, not popups** (owner, 2026-11-19, option D): nothing floats over a sprite (no damage, miss, heal or status
words, no "+1"). From Confirm, or an enemy's attack starting, the bottom panel stays up, its buttons gone, waiting ("..."),
then its two lines become the result: "ROLLED 14: HIT" / "8 DAMAGE   +BURNING", MISS, CRIT, RESISTED, SAVE FAILED,
HEALED 6; several targets get a line each. It holds 1.2 s, then fades and the hotbar comes back. A result with no attack
panel up (a status hurting at turn start, a fizzle, an opportunity attack) opens the panel for itself
(`CombatDirector.result_shown` -> `BattleUI.show_result`, `DecisionPanel.result_lines`).

**Tile effects** (owner, 2026-11-19): no words float on the tiles either (no "Oil, 4 rounds", no Tremor tick numbers).
Hovering a tile shows a small HUD tip beside the mouse: the surface and its rounds left, a Tremor about to land, a walk's
fire warning (`ui/hud/tile_tip.gd`).

**Reactions** (owner, 2026-11-18): an opportunity attack's question is the decision panel too: "YSOLDE MAY STRIKE THE
KNIGHT" over the reactor's attack preview, TAKE IT / PASS with Enter / Esc, the hotbar stepping back. The reaction
prompt stays open under it (it keeps the map unclickable and owns the answer) with its box hidden. Picking which unit
reacts to a stack still uses the prompt's own box (one button per unit).

**In a fight, the face-off** (owner, 2026-11-18): once a target is picked, the attack preview is the S panel
(`ui/hud/decision_panel.gd`), docked at the screen's bottom centre, 8 px clear, where the faded hotbar was (owner: hinged
under the exchange it overlapped units standing close): the ability, the roll
in the die's words ("NEED 6+ ON D20   75%"), the damage and crit, the important chips, then CONFIRM / CANCEL with their
keys. The target panel keeps the choice and its keys; its own buttons give way. The hotbar fades out while you decide and
comes back on Confirm or Cancel. The two profiles stay beside their units. Step 2: the target's HP bar shows the hit as a
range, the sure part (the least it deals) solid and the maybe part (up to the most) a lighter plain shade (no stripes, 2026-11-19), and the decision panel adds
KILLS or CAN KILL; the attacker's card pulses the cost it is about to pay. (Armor and Barrier cut a hit by a share, they
are not pools a hit empties first, so their bars show no ghost.) Step 3: hovering a chip rings the cells its reason
comes from on the board, near-ink rings (`scripts/battle/chip_sources.gd`, `Stage3D.set_source_cells`): high ground,
behind and uphill ring both tiles, an adjacent enemy rings that enemy, a target's state rings the target. Consequences
(friendly fire, Energy lost or drained) get one red warnings line. Step 4: while a target is picked the camera frames the
pair `FACE_OFF_LIFT_PX` (120) above the screen's centre, room for the panel below (`Stage3D.camera_focus(..., lift_px)`);
an area's other targets get a deep-red ghost label over their sprites, "-8~15 KO?"
(`Stage3D.set_ghost_labels`), cleared on Confirm or Cancel.

The member pages (gear, skills, stats) follow the stats page (owner, 2026-11-18): one width (`MEMBER_FRAME_W` 360), the
member row on top, rows 8 apart, the page's own action (Remove, Memorize) on a full-width row, then a rule and one footer:
the other two pages and Close, in the order Gear, Skills, Stats, in full words (`ui/spatial/pages/member_footer.gd`). The skills page lists the unit's trained disciplines with their stat and rank ("CINDER   INT +3   RANK 2", owner
2026-11-19). The stats page ends with STATUS: what is on the unit now, Shred / Fracture stacks, statuses and item states,
one cell each with its count (`StatusText.entries`, as the old window); a picked cell's explanation opens as the preview on
the member's left. Every fight uses these panels, inside exploration or not: a standalone fight (the combat preview) builds its own
ScreenHost over `scripts/battle/fight_screen_view.gd`; the old equipment window no longer opens in a fight.

Adding a screen: decide which slot it is (S, W or E) before laying it out. A screen that fits none of them is a design
question for the owner, not a new place.

The profile panel (`ui/hud/unit_panel_3d.gd`) already proves the whole technique:

1. the panel is laid out flat by Controls inside a `SubViewport`;
2. `shaders/pseudo3d_panel.gdshader` shows that viewport tapered, one edge lifted;
3. `track(camera, anchor: Callable, half_width_world)` places it beside its anchor every frame, flipping side at the
   screen edge;
4. `to_flat()` maps the mouse back through the tilt, so buttons inside work (`target_panel.gd`);
5. `show_card` / `unfold_card` hang a card under the profile like an accordion; `set_footer` adds a tilted button strip.

## 1. Approach

| Option | Verdict |
|---|---|
| **A. Split the profile panel into a reusable `SpatialPanel` shell + content pages** | **Chosen.** One shell owns viewport, tilt, anchor tracking, side flip, mouse mapping, feel motion and the card accordion. The unit profile becomes one page; each screen is another page. One look, one input path, one bug surface. |
| B. Copy `unit_panel_3d.gd` per screen | Rejected: five copies of the tilt, tracking and input maths drift apart. |
| C. Put today's screen scenes inside the tilted viewport unchanged | Rejected: they are full-screen layouts (`Center/Panel/Box`); shrunk into 320 px they are unreadable, and nothing ties them to their anchor. |

## 2. Shared pieces

```
SpatialPanel (Control)                 ui/spatial/spatial_panel.gd + .tscn   (extracted from unit_panel_3d.gd)
├── Viewport (SubViewport)             flat drawing, FLAT_W = 320
│   └── Flat (Control)
│       ├── Frame (frame_box)          1-bit frame, theme font
│       ├── Portrait (diamond_portrait) breaks out of the frame on the anchor side
│       ├── Page (Control)             one content page (below), swapped by set_page()
│       ├── Card (accordion slot)      item / skill / ability card unfolds here
│       └── Footer (Control)           tilted button strip (set_footer)
└── Screen (TextureRect)               the viewport through pseudo3d_panel.gdshader; feel motion moves this, never the panel

UnitPanel3D  = SpatialPanel + ProfilePage            (unchanged look and API for combat)
```

| Piece | Owns | Does |
|---|---|---|
| `SpatialPanel` | viewport, tilt, anchor callable, side, feel tweens, card slot | `track(camera, anchor, half_width)`, `set_page(page)`, `set_portrait(tex, name)`, `show_card(tip)`, `set_footer(node, h)`, `to_flat(pos)`, `open()` / `close()` (motion below); routes mouse through `to_flat` to the page's controls |
| `SpatialPage` (base `Control`) | the screen's content in flat pixels, 320 wide | builds rows; `wants_card(entry) -> Dictionary`; emits `chosen(action, data)`; paging (`PAGE_ROWS = 6`, `<  1/3  >` row) |
| `ScreenHost` (`Node`, child of Explore) | which screen is open, its anchor, the member opposite | walk-up, gather, camera glide, world hold, HUD tuck, opens two `SpatialPanel`s, closes them, hands back to explore |
| `Anchor` (`Dictionary`) | `{node: Node3D, portrait: Texture2D, name: String, half_width: float}` | the world thing a panel hangs beside; a unit holder, a prop, a loot bundle |

Pages live in `ui/spatial/pages/`: `campfire_page.gd`, `shop_page.gd`, `reward_page.gd`, `event_page.gd`,
`gear_page.gd`, `stash_page.gd`, `levelup_page.gd`. The game rules stay where they are (`campfire_screen.gd`'s rest,
shop buying, `Progression`, `Equipment`, the event director): pages call them, they do not re-implement them.

## 3. Opening a screen (ScreenHost)

```
explore.route("shop" | "campfire" | "reward" | event)    (RunFlow.go reaches it, seamless-world router)
  └─ ScreenHost.open(kind, anchor, member)
       1. mode = TRANSITION; input waits
       2. leader walks to the free cell beside the anchor (path; skipped if already within 1); followers gather (trail.regroup)
       3. world holds: explore _process step paused, world tick deferred; idle anims keep playing (they are life, not time)
       4. explore HUD tucks: hotbar / turn bar slide out (offset_transform), hint line clears
       5. camera glides (stage.set_camera_home) to the midpoint of anchor and leader, 0.35 s, TRANS_CUBIC EASE_OUT
       6. anchor panel opens beside the anchor; member profile opens on the opposite side (combat attacker/target rule)
  └─ ScreenHost.close()  → panels close, HUD slides back, camera eases home over the leader, mode = EXPLORE
```

Panel motion (motion_rules: one impression at a time, arrivals back-out):
- **open**: `Screen` grows from a 0-height line at the anchor's side (scale y 0 to 1, 0.18 s, `TRANS_BACK` + `EASE_OUT`),
  portrait pops 1 frame later. Never slides across the screen: its home is beside the anchor.
- **close**: reverse, `TRANS_CUBIC` + `EASE_IN`, 0.12 s.
- **switching member** (inventory, buyer): the opposite profile panel closes and reopens on the new member; the camera
  re-frames. The anchor panel stays.
- A purchase / rest / equip plays the profile's existing feel (`feel_jolt` small up, HP bar fill) on the member panel:
  the number changes where the player is looking.

## 4. The screens

Flat wireframes at 320 px; `[ ]` = button; `▸` = row that unfolds a card. Portrait sits on the anchor side.

### 4.1 Campfire (first build)

Anchor: the camp's fire prop. Opposite: the selected member's profile (all members' HP shown as the row list).

```
 ◆ CAMPFIRE                          Rest heals every member once.
 ─────────────────────────────────
 ▸ Aldric      32/32  ███████████
 ▸ Mira        14/30  █████░░░░░░  +16
 ▸ Kael         9/28  ███░░░░░░░░  +19
 ─────────────────────────────────
 [ Rest ]                [ Leave ]
```
- `Rest` previews the heal on each row (`+16`) and on the opposite profile; pressing plays the fill on every member's
  profile in turn (one impression at a time), then greys `Rest`.
- Clicking a row moves the opposite profile to that member (camera re-frames).
- The camp counter (depth / time line from `CampCounter`) is the panel's subtitle line.
- `Leave` = `RunFlow.go("map")` (explore closes the screen).

### 4.2 Shop

Anchor: the trader's cart prop, trader portrait. Opposite: the buyer (selected member).

```
 ◆ TRADER                     Gold 140
 [ Buy ] [ Sell ]
 ─────────────────────────────────
 ▸ Iron Sword        T1    40g
 ▸ Ward Pebble       T1    25g
 ▸ Chain Coat        T2    90g   ✕ gold
 ‹  1/2  ›
 ─────────────────────────────────
 [ Leave ]
```
- Hover or select a row: its item card unfolds below (the combat card accordion), with stats.
- The buyer's profile shows the change it would make (`set_preview`, as the attack forecast does) and where it would
  go (main slot / backpack).
- `Buy` in the card's footer: gold ticks down on the panel, the item flies (1 icon, 0.25 s) from the trader panel to
  the buyer panel; the buyer's profile updates.
- `Sell` tab lists the buyer's items with their sell price; same card.
- Recipes (itemization): a T2/T3 row shows its parts in the card and marks the parts the buyer already holds.

### 4.3 Reward (spoils after a fight)

Anchor: a loot bundle that rises (SceneBuild rise, one prop) on the cell where the camp's leader stood; bundle
portrait. Opposite: none at first; every member gets their own profile over their head showing EXP.

```
 ◆ SPOILS                       +35 gold
 ─────────────────────────────────
 ▸ Rust Talisman    T1    → Mira
 ▸ Salt Charm       T1    → bag
 ─────────────────────────────────
 [ Take all ]             [ Leave ]
```
- On open: each member's profile shows `+EXP` filling, one after another; a level-up marks the profile (`LV UP`) and
  queues the level-up page (4.6) after the spoils.
- Each item row says where it would go; clicking `→ Mira` cycles the receiver (the opposite profile follows).
- `Take all` moves items in order; anything with nowhere to go stays in the list and says why (as `equipment_window`
  refuses moves today).

### 4.4 Events (encounter card)

Anchor: the event's speaker: an NPC figure, a prop (well, shrine, quest board), a rival or band figure. Speaker
portrait. Opposite: the member the event targets (a check's attempter), if any.

```
 ◆ THE WELL
 ─────────────────────────────────
 The rope is new. Someone draws water
 here every morning._
 ─────────────────────────────────
 [1] Fill a flask
 [2] Leave it
```
- Text types out as today (`encounter_card.gd` timing; any key shows it all). Choices are footer buttons; number keys
  1-9 still pick.
- A check (`show_choice` with an attempter) puts that member's profile opposite with the stat used highlighted; the
  outcome line plays the profile's feel (success: small up jolt; failure: `feel_sag`).
- Rival / band meets use the same page anchored to the rival's figure.

### 4.5 Inventory (equipment)

Anchor: the selected member (unit holder); the panel **is** that member's gear. Opposite: the party stash, anchored to
the leader (the party carries it), or the shop / reward panel when one is open.

```
 ◆ MIRA                 [Gear] [Skills]
 ─────────────────────────────────
  W1 [Sword ]  W2 [Bow   ]
  M  [ ][ ][ ]
     [ ][ ][ ]
  B  [ ][ ][ ]   (backpack, dim)
 ─────────────────────────────────
 ▸ Iron Sword  (selected: card below)
```
- The member's vitals are not repeated here: the profile panel stays visible over the member's head, tucked one row
  higher, so the gear panel and the profile read as one body.
- `Skills` tab: memory slots + learned skills as a paged list; the skill card unfolds (today's skill card).
- Drag / click-move rules are `equipment_window.gd`'s (`Battle.move_item` in a fight); the page is a new view over the
  same calls. Nothing is ever lost: refused moves say why.
- Switching member (1-5, click a unit, Tab) slides the anchor to that member; camera re-frames.
- In combat the same page opens beside the acting unit, stash hidden (today's battle rule).

### 4.6 Level-up

Anchor: the member who levelled. Opposite: none.

```
 ◆ MIRA  LV 4                 2 points
 ─────────────────────────────────
 ▸ Frost Lance   (new)
 ▸ Tidecaller +1
 ▸ STR +1
 ─────────────────────────────────
 [ Done ]
```
- Picks unfold their skill card below; the member's profile above shows the stat change.
- Several members levelling: one at a time, member by member, the camera moving to each.

### 4.7 Interact prompts

Anchor: the prop in reach of the selected member. No panel frame: a single tilted tag (the profile's name bar
style) above the prop: `F  Trader's cart`. Replaces the bottom hint line for props; the hint line keeps rules text.

### 4.8 Title

Anchor: a landmark of the run's first room (the hub well or gate, set per hub scene). Portrait: the game mark.
`[Continue] [New Run] [Settings] [Quit]` as a page. New Run closes the panel and play begins where the party stands.

## 5. Stays flat on screen

Pause and settings, the island overview (M), turn bar, hotbar, battle log, busy / hint lines, victory and defeat
(they end the run; nothing in the world owns them). These keep today's layout.

## 6. Signal map

| Signal | From | To | Payload |
|---|---|---|---|
| `chosen(action, data)` | a `SpatialPage` | `ScreenHost` | `&"rest"`, `&"buy", item`, `&"take", item`, `&"choice", id`, `&"leave"` |
| `entry_hovered(entry)` | `SpatialPage` | its `SpatialPanel` | row data; panel unfolds the card |
| `member_picked(index)` | page row / explore keys | `ScreenHost` | party index; moves the opposite profile |
| `opened` / `closed` | `ScreenHost` | explore | explore pauses / resumes stepping, HUD tuck |
| `preview(member, change)` | `ScreenHost` | member's profile panel | stat / HP deltas, as `set_preview` |

Calls go down (host to panels and pages), signals go up (pages to host to explore). No new autoload.

## 7. Data flow: buying an item

1. Leader steps next to the trader cart, presses F (or clicks the cart).
2. `explore_content` asks `RunFlow.go("shop")`; `explore.route` calls `ScreenHost.open(&"shop", trader_anchor, selected)`.
3. Host walks / gathers, tucks the HUD, glides the camera, opens the trader panel (ShopPage with today's stock and
   gold) and the buyer's profile opposite.
4. Hovering `Chain Coat` unfolds its card; host sends `preview(buyer, change)` to the buyer's profile.
5. `Buy` → `chosen(&"buy", item)` → host calls the shop rule (gold, equipment); success plays the coin tick, the icon
   flight and the buyer's feel; failure shakes the row (`feel_jolt` sideways) with the reason in the card.
6. `Leave` → `RunFlow.go("map")` → `explore.route("explore")` → `ScreenHost.close()`; HP and gear synced as today.

## 8. Build order

1. Extract `SpatialPanel` from `unit_panel_3d.gd`; `UnitPanel3D` becomes shell + profile page. Combat must look and
   behave the same (combat_preview check).
2. `ScreenHost` + campfire page (sets anchor, walk-up, camera, two sides).
3. Reward page + loot bundle prop.
4. Event page (encounter card text / choices moved in), rival meets.
5. Shop page (list, cards, buy / sell, icon flight).
6. Gear page + stash page (inventory), then the combat variant.
7. Level-up page, interact tags, title page.

## 9. Risks

- **Mouse through the tilt** for scrolling lists and drag-and-drop in the gear page: `to_flat` covers clicks today;
  drags need the same mapping on motion events. Prove it in step 6 before moving `equipment_window` rules over.
- **Small panel, long text**: event text wraps in 320 px; long events page with `›`. Check readability against
  `docs/ui/ui_game_readability.md` in step 4.
- **Anchor off screen** (a tall prop near the edge): the shell's existing edge rule keeps the panel on screen and moves
  it above the anchor, as the profile does.
