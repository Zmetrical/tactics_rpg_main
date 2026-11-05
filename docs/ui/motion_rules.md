# Motion rules

How things move in this game: game feel and motion graphics for the HUD and combat. Read this before adding an animation. These are rules of taste, so break one when the result is plainly better, then update this file.

Sources are my own summary of the parts I read, so check the book before relying on a detail: Swink, *Game Feel* (ch. 2 response time, ch. 9 polish, ch. 17 harmony) and Sylvester, *Designing Games* (flow gaps). The target quality is the owner's: card-game weight, like Hearthstone.

## The motion theme: "Tabs and Text"

The game's look is a handheld RPG's: framed boxes, flat colour, pixel edges, a dialog box that types. Motion comes from the same world.

- **Things slide out like tabs.** A panel or card has a place it lives. It comes out of that place and goes back to it, as a tab comes out of a folder. Nothing appears from nowhere if it has a home on screen.
- **Text types.** Words that matter arrive letter by letter, like the Pokemon text box (`ui/hud/battle_log.gd`, 60 characters a second). Numbers don't type: they land.
- **Weight comes from the hit.** The box world is light and quick. Force arrives only when a blow lands, so the blow feels big next to everything else.

The theme is a default, not a cage. A big moment, such as a kill or a promotion, may leave it.

## The six rules

1. **Answer inside 100 ms.** Under 100 ms feels instant, and past 240 ms the sense of control starts to break (Swink, ch. 2). Any press, click or key must visibly change something on its next frames, even when the result takes longer. Hover counts too.
2. **Everything has a home.** Motion shows where a thing came from and where it went: a card from under its profile, a cost from the card. If a thing's home is hidden, end the motion where the player can see it. Pips sent toward the hidden hotbar were lost behind the battle log.
3. **One impression at a time.** All effects of one event agree and land together (harmony, Swink ch. 17). The HUD reacts on the hit-stop frame, not before or after it. If two motions compete for the eye, cut one.
4. **Never make the player wait to play.** Animations are flow gaps when they stand between a decision and the next one (Sylvester). Motion runs alongside input, never blocks it, and big moments are rare. A motion seen 200 times in a run must stay short.
5. **Strength follows importance.** A scale of force is used everywhere: miss, hit, crit, kill. A plain hit stays modest so a kill still has room above it.
6. **Numbers stay readable.** Motion must never hide a number the player needs, or leave it in the wrong state. The rules decide first and the screen follows. Removing an effect must change nothing but the feel.

## Timing

Real seconds, not scaled by `Engine.time_scale`.

| Kind of motion | Time | Used by |
|---|---|---|
| Answer to input | up to 0.06 | press states, tab flash starts |
| Small settle or pop | 0.10 to 0.15 | tier page pop 0.14, card folding 0.15 |
| Arrival | 0.18 to 0.25 | card unfolding 0.20, recoil settle 0.22 |
| Spend or drain | 0.25 to 0.45 | pips rising 0.40, HP chip drain 0.40 |
| Big moment | 0.50 to 1.00, rare | a kill's slow motion, 0.35 now |

Leaving is faster than arriving. A thing has the player's attention as it arrives and nobody is watching it go.

## Force scale

| Event | Strength | HUD | World (already in `combat_director.gd`) |
|---|---|---|---|
| Miss | 0 | target panel sidesteps, card sags and greys | dodge, grey tile |
| Hit | 1 | panel shakes 7 px, card kicks 8 px | stop 0.06 s, shake 0.10 |
| Crit | 2 | 14 px and 16 px | stop 0.12 s, shake 0.28 |
| Kill | 3 | 21 px and 24 px | stop 0.10 s, slow motion, shake 0.34 |

Use `CombatDirector.impact_felt(user, victim, strength)` for anything that reacts to a blow.

## Easing

| Motion | Curve |
|---|---|
| Arriving | `TRANS_BACK` + `EASE_OUT`: a small overshoot, a tab landing in place |
| Leaving | `TRANS_CUBIC` + `EASE_IN`: gathers speed and goes |
| Kicks and recoils | `TRANS_CUBIC` + `EASE_OUT`, then `TRANS_BACK` to settle |
| Shakes | stepped positions on whole pixels, no curve |
| Bars and drains | steady, after a short hold |

Avoid linear motion except in shakes and bars. Avoid elastic and bounce: they read as cartoon, not as weight.

## Pixel look

- Move on whole pixels where it can be seen. No blur, no soft glow, no gradients.
- Fades are for leaving only. Light comes as hard flashes: white over a shape for a moment, then gone.
- The unit profile is a handheld battle box: a frame holding the name and HP number on its top row, an HP plate and bar, then thin Armor and Barrier bars, each with its Shred or Fracture pips directly below, its number at the end of the pip row, and an AR or BR plate as tall as the HP plate labelling both. A big diamond portrait breaks out of the frame on the side next to the unit, the HP number sits beside it, and the HP bar's end runs under it, with the fill measured over what can be seen. On the unit's other side it's all mirrored, bars and pips included: they grow from the plate toward the portrait. No ticks on the bars. AP and Energy live on the hotbar. The dice stand on the profile's outer side, or on top when the screen has no room there.
- Colours come from `ui/theme/gbc_palette.gd` and `Energy.COLORS`. Grey means spent or missed, ink means selected. Armor and Shred are grey, and Barrier and Fracture are violet, on every screen and for both sides.
- The tilted panels are one picture through `shaders/pseudo3d_panel.gdshader`. Move that picture as a whole; never bend its contents.

## How to build it in Godot

- **Tweens for one-offs, signals for timing.** The director says what happened and the HUD decides how it looks. `combat_director.gd` never touches a HUD node.
- **Ignore time scale in the HUD.** Every HUD tween calls `set_ignore_time_scale(true)`, or it freezes during the hit-stop it has to land on. Anything timed in `_process` divides `delta` by `Engine.time_scale`.
- **Layers decide what covers what.** `z_index` can't cross CanvasLayers. Anything shown during play goes in the `UI` layer, below its windows, as the dice do in `DiceLayer`. A layer of its own above `UI` draws over every window.
- **One tween per thing.** Kill the old one first. `UnitPanel3D._feel_tween()` does this for a panel.
- **Motion never owns layout.** `_place()` owns a panel's position, and feel moves its `Screen` child. In a container, tween `offset_transform_*` (Godot 4.7): it moves the picture and never the layout.
- **Every motion can be interrupted.** A new event may cut it off and the thing must land in a correct state: `feel_stop()` ends at rest, and a card that is leaving finishes leaving.
- **Sounds go through signals and cues** (`scripts/audio/sound_catalog.gd`). Scripts that `-s` tests load must not name the `Sound` autoload.
- **Test the states, not the look.** Tests check where things end up and that they survive a hit-stop (`scripts/tests/combat_feel_test.gd`). Only a person can judge the feel.

## What is built

| Moment | Motion | Where |
|---|---|---|
| Turn passes | chips move up one place, the old first lifts away, a tab drops and types whose turn it is | `TurnOrderBar`, `ui/hud/turn_tab.gd` |
| Turn starts | AP blocks fill one at a time, each tick a step higher in pitch | `ApBar.play_refill`, `BattleUI._flush_refill` |
| Panel appears | grows out from beside its unit | `UnitPanel3D._slide_out_of_unit` |
| Press an equipment cell | the cell goes white for 0.06 s, on the same frame | `ui/inventory/equipment_slot.gd` |
| Log types | a soft tick every third letter | `BattleLog.blip` |
| Dice land | kept die slams down, a natural 20 turns gold, a natural 1 red | `CombatDirector._slam_die` |
| Stacks change | new pip flashes on a gain, the whole strip flashes when spent, status word spells itself out | `StatBar.set_stacks`, `_float_text` |
| Cooldown ends | slot pops up like a tab, a beat after the hotbar shows | `HotbarSlot._pop_ready` |
| Any tooltip appears | after 0.1 s it slides 14 px out from the cursor over 0.12 s, not typed | `project.godot`, `ui/hud/tooltip_motion.gd` |
| Select an ability | card unfolds below the profile like an accordion, its text types in | `BattleUI._sync_own_card`, `UnitPanel3D.unfold_card`, `AbilityCard._type_page` |
| Change tier | page pops and types in, tab pips flash | `AbilityCard._pop_page` |
| Confirm | cost pips empty on the card and rise off it | `BattleUI._fly_cost` |
| Blow lands | damage number stamps on, card kicks, victim's panel shakes, bar snaps with a white chip while its number rolls | `CombatDirector._float_text`, `BattleUI.feel_impact`, `ui/hud/stat_bar.gd` |
| Blow earns Energy | pip arcs from the victim to the attacker's panel and pops, Battery lights it when it returns | `BattleUI.fly_energy`, `flash_gained` |
| Miss | panel sidesteps, card sags and greys | `feel_dodge`, `feel_sag` |
| Attack ends | card folds back under the profile, Battery marks what was spent | `fold_card`, `flash_spent` |

## Decided against

- **The card flying from its hotbar slot and replacing the profile.** Replaced by the owner's accordion (2026-11-05): the profile always stays up.
- **Card dip and lean on Confirm.** Built, then removed by the owner (2026-11-05). Don't bring it back in another form without asking.
- **A targeting line from the unit to the cursor.** Built, then removed by the owner (2026-11-05). Don't bring it back in another form without asking.
- **The hotbar sliding away and back like a drawer.** Built, then rolled back by the owner (2026-11-05). It shows and hides at once.
- **Sending pips to the hotbar during an attack.** The hotbar is hidden then and the log sits in its place.
- **Card played big, panel shatter on a kill, and usable slots catching the light at turn start.** Proposed with demos, turned down by the owner (2026-11-05).
- **"Court Cards" as a UI style** (gold trim, ribbons, wax seals, a versus seal, the hotbar as a hand of cards). Turned down by the owner (2026-11-05), who wants a clean handheld look, close to Fire Emblem on GBA or Pokemon.
- **Low HP alarm and forecast numbers counting up.** Proposed with demos, turned down by the owner (2026-11-05).
- **Enemy intent shown ahead of time,** by any motion. It's a rejected design (`docs/direction/roadmap.md`). Showing an attack that has already been chosen and is about to land is fine.

## Checklist for a new motion

- [ ] Does it answer input inside 100 ms, if input caused it?
- [ ] Does it come from, or go to, somewhere the player can see?
- [ ] Is it short enough to see 200 times? If it's long, is it rare?
- [ ] Does it block input? It shouldn't.
- [ ] Can it be cut off, and does it land in a correct state?
- [ ] Does it fit the force scale?
- [ ] Does it ignore `Engine.time_scale`, if it's HUD?
- [ ] Does anything else land on the same frame, including a sound?
