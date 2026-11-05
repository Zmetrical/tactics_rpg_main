# UI and game readability

**The rule: make features shown to the player.** A feature the player cannot see does not exist for them. If a thing does something, the screen says so before the player has to find out. If a thing does nothing, it must not look as if it might.

Use this document as a checklist for design work on the UI, on scenes and on new mechanics. Each criterion can be answered yes or no, by looking at a screenshot or by playing for a minute. A design that fails one is not finished. Decisions behind the current build: `docs/decisions/exploration/2026-11-02-seamless-explore-readable-props.md`. It works with `docs/exploration/set_dressing_rules.md`, which says what a scene may hold and where; this document says what the player must be able to read from it.

## 1. How to check anything

Ask these five questions of every feature, prop and screen, from the player's seat:

1. **What is it?** Can I name it from its shape, at the game's default zoom?
2. **Can I do something with it?** Can I tell without clicking it?
3. **What will happen?** Is the result stated before I commit?
4. **What just happened?** Did the game answer at once, in the place I was looking?
5. **Where is it next time?** Is it in the same place, under the same key, in every mode?

A "no" is a readability bug, even when the code works.

## 2. Scene objects

The owner's complaint this section answers: models used as "asset slop decoration". Pretty but meaningless objects make the world noisy, and they hide the objects that matter.

### Every object has one class

| Class | What it is | How the player reads it | Examples |
|---|---|---|---|
| **Usable** | The party can act on it now | A gold marker above it, and a hover line saying what it gives | chest, well, road fire, abandoned load, weapon rack, trader's cart, quest board |
| **Fight object** | Does something in a fight | An orange marker, and a hover line naming the action | barrels, hay, broken wall, ballista |
| **Blocker** | Stops walking or shots | Tall or solid shape, and a hover line saying what it blocks | tree, rock, wall, fence, bush |
| **Decor** | Does nothing | Low and quiet, no hover line | grass, flowers, pebbles |

### Criteria

- **O1. Nothing is unclassed.** Every model in `tools/synty_manifest.txt` falls into one class above.
- **O2. Decor cannot be mistaken.** Nothing that looks like a useful object is decor. A lone crate that does nothing is a lie: it is either usable or part of a blocker cluster that visibly belongs to a story.
- **O3. A usable thing looks like what it does.** A chest is a chest, not a crate. A fire is a fire. The player should guess its use from the model before reading the line.
- **O4. Same look, same meaning.** If one well can be used, every usable well has the same marker, and a used or unused well never looks identical without a marker to tell them apart.
- **O5. Used means visibly used.** The marker leaves when a thing is spent, and stays gone when the party returns.
- **O6. Few enough to count.** A player can count a scene's usable objects at a glance: at most one of each kind.
- **O7. People are objects until character models exist.** No placeholder figures. A trader is a cart, a recruiter a banner, a job a quest board, a traveller a fire. A block with a cube head tells the player the game is unfinished, and nothing else.
- **O8. Size follows importance** (`set_dressing_rules.md` section 9). The eye lands on the hero first, then on usable things, last on decor.

### Foliage

- **O9. Plants are solid shapes.** No trees or bushes with separate leaf cards. At the game's camera they break into dithered specks that hide tiles and read as noise. Use solid crowns.
- **O10. Plants do not pile.** Crowns, bushes and rocks do not intersect. Three things in one lump read as one unknown thing, and nobody can say which tile they block. `tools/make_scenes.py` enforces this (`CROWN`).
- **O11. Every tile can be read.** A person must be able to say whether a tile is free to walk on. If foliage hides that, it fails, however good it looks.

## 3. Interface

### Criteria

- **U1. One HUD.** Exploring and fighting share a layout, and nothing moves when a fight starts. There are no separate exploration controls: what can't be used right now goes grey, in its place, and says why.
- **U2. Every feature is on screen.** Every action the player has is a visible control with its key on it or in its tooltip. A feature reachable only by a key nobody told them about does not count as shown.
- **U3. Same key, same thing, everywhere.** I is the bag in exploration and in a fight. Nothing is available in one mode and missing in the other without the screen saying why.
- **U4. Unavailable looks unavailable, and says why.** A greyed slot has a tooltip with the reason ("Nobody hurt, or no charges left").
- **U5. State before you commit.** A hover or tooltip gives the result of a click before the click: what a prop gives, what a wall blocks, how far a path goes, what an attack would do.
- **U6. Popups keep the scene.** A result that does not change where you are appears over the scene. No scene change for a reward. The player keeps their place.
- **U7. The world does not jump.** The camera keeps its turn and zoom when entering a place. Only the player moves it, or a fight focusing on an action.
- **U8. Named before it happens.** A fight opens with a title card naming what you face, so nobody loses a turn wondering what started. The card can be skipped.
- **U9. Words over symbols, until the symbols are learned.** Text says "blocks walking; shots pass", not an icon that needs a legend.
- **U10. Readable at 1280 x 720.** The window's default size. All text, at that size, on top of the busiest scene.

### Layout: where things live

| Place | Holds | In a fight | Exploring |
|---|---|---|---|
| Top left | Who | Turn order chips | The same chips: the party. Click to select |
| Top right | The run | Off | Place, gold, flask, step, bench |
| Beside the unit | The selected unit | Unit panel, AP and move | The same panel, memory slots |
| Bottom, left and middle | What it can do | Gear and abilities | The same, abilities grey |
| Bottom, big button | The main action | END TURN | USE |
| Bottom, small buttons | Everything else | ESC, BAG live; MAP, LVL, HEAL, GRP grey | All live |
| One line above the bar | What needs saying | What's on the hovered tile | A message, else what's under the mouse |

Rules behind it, from the design books (Sylvester's signal and noise and visual hierarchy, Schell's lenses of transparency and modes):

- **U11. Less first.** When something gets missed, take away what competes with it before making it louder. Anything past what a player can absorb is noise.
- **U12. One place per kind of thing.** A new thing to say goes in the line above the bar or in a tooltip, not in a new floating label.
- **U13. Frames, not floating text.** Text over the scene sits in a panel, so it stays readable over any ground and never covers a unit.
- **U14. Importance sets size.** The big button is the main action. Rare actions are small. Details wait in tooltips.

## 4. Feedback and consequences

- **F1. An answer within a beat.** Every click gets a sound or a movement at once, before any result.
- **F2. Gone means gone.** A beaten enemy stays beaten, a cleared room stays clear. The world never contradicts what the player just did.
- **F3. Cause next to effect.** A result appears where the player was looking, not in a log they must go and read.
- **F4. Shadows and light tell height.** The sun's shadows reach everything on screen at every zoom. They are how the eye reads shape from this camera.

## 5. Mechanics

- **M1. Grow from what is shown.** A new mechanic should attach to something the player can already see (`docs/direction/roadmap.md`). The well is a well and fills a flask: no new system, only a visible door into one.
- **M2. No hidden rule decides a fight.** If a rule can cost a unit its life, the player can read it first. (Showing an enemy's plan stays rejected in the roadmap; this is about rules, not intent.)
- **M3. Teach by placing.** The first time a thing matters, put it where the player will walk past it.

## 6. Reviewing a design

Before calling a design done:

1. Take a screenshot at default zoom with no UI. Point at five objects. Say which class each is. If you cannot, fix the scene (section 2).
2. Take a screenshot with the UI. Count the features the player has. Find each one on screen. If one is missing, fix the UI (section 3).
3. Play one fight and one room start to finish. Note every moment you were surprised by something you could have been told. Each one is a bug.
4. Show it to someone who has not played. Their first question is the first thing to fix.

## 7. State of the game against this list

Written with the first pass, 2026-11-02. Not yet checked on screen by the owner.

| Criterion | State |
|---|---|
| O1 classes | Applied to usable things and blockers; decor is not audited model by model |
| O2 decor cannot be mistaken | **Not met.** Most crates, barrels and sacks are still decor, kept as story clusters |
| O3 | Chest and fire done. Pouch is still a sack; locks use placeholder boxes (gate, ward, sealed door, lift, ledge, plate) |
| O5 | Done for the new prop actions and for fight objects |
| O7 | Done: no placeholder figures remain |
| O9, O10 | Done in the builder; scenes rebuilt |
| U1, U11 to U14 | Applied 2026-11-03; on screen only in screenshots so far |
| U2, U3, U4, U5 | Done in exploration. In a fight, scenery has no hover line |
| U6 | Done for the reward. The shop and the campfire room are still screens of their own |
| U7, U8, F2, F4 | Done |
| U10 | Not checked |
