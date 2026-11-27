# Map redesign: decisions

Remake the exploration scenes for the Blockbench look with a tactics-classic structure. Every scene and its story are kept;
the repetitive layouts are rebuilt from the ground up, with new models and structures. Owner answers, 2026-11-27.
Samples: `workflow/{bridge,castle,fort,mountains}/`. Design: `docs/superpowers/specs/2026-11-27-map-redesign-design.md`.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Order of work | Four showcase scenes (one per sample folder), then batches the owner checks | A wrong look or floor rule costs 4 scenes, not hundreds | the showcases are approved |
| Hand design | All 279 scenes get their own layout | Owner: the scenes repeat | |
| Floors | Two walkable floors per tile: units go over and under bridges and decks | Owner | the spike on the bridge test map fails |
| Between floors | Separate: an area hits only the aimed floor, a deck blocks shots and sight, units can fall or be pushed off an open edge | Easiest to read; bridges worth fighting over | |
| Falling | Small damage for each level dropped beyond the first, both sides | High ground and bridges matter | fall damage decides fights on its own |
| Height | Fight ground to about level 6; much taller cliffs and towers around it that fade when they block the view | Spectacle with a readable fight | |
| Slopes | None | Owner: the ground is auto-tiled, so slopes do not make sense | auto-tiling is replaced |
| Water | Shallows can be waded, deep water cannot be entered, waterfalls are scenery | Fords and crossings without new combat rules | water should affect skills (lightning, fire) |
| Columns and temples | No classical columns: the same silhouettes as medieval arcades, cloisters, round arches, broken chapels | Keeps the medieval-only rule | |
| Spectacle | Push beyond the samples where they are plain | Owner: "some image references aren't really spectacle but make it so" | |
| Size | About half the first showcase drafts: the miniboss room is 25 x 25 (the draft was 45). Replaces "bigger than today" from the same day | Owner, on seeing the drafts: too big, and terrain, cohesion and story telling suffer | a room feels cramped in a fight |
| Showcases | River valley fight room (`room/river_valley/battle_1`), castle keep (`castle/keep_1`), ruined hill miniboss (`room/ruined_hill/miniboss_1`), cliff terraces junction (`room/cliff_terraces/junction_1`) | Together they test every new feature once | |
| Rollout | New scenes stay in the scene preview until approved, then replace the old ones batch by batch | Approved scenes play early | |

## Structures are terrain (owner, 2026-11-27, after the first showcases)
The pieces read as props; structures should shape the land and the fight.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Structure against prop | A structure is walkable map shape (floors, stairs, openings, edges); a prop stands on it. **Assumed**: the owner did not answer this one | Owner: structures must be used, as platforms and more | |
| What structures do | Pass through, block sight and shots, break, operate (portcullis, drawbridge), hazards (push off, drop stones) | Owner picked all | one proves too costly or unreadable |
| Entering | Inside houses and towers only at navigation places such as resting and the shop, with the roof hidden; never in a fight | Owner | |
| Getting up | Stairs built into the structure, ladders at a few places at extra movement cost, and a higher jump for some units | Owner | |
| First build | Both: the gatehouse test map first, then the Broken Keep rework | Owner | |
| Higher jump | The Fighter line (Fighter, Knight, Champion) jumps 2, everyone else 1; some enemies too. Replaces "the Scout line" from the same day | Owner: the high jump is the Fighter's; the Scout line already moves furthest (5 against 4) | tall maps trivialise fights for it |
| Breaking | Marked weak pieces with their own health, damaged by any attack | Every party can use it; the mark shows what breaks | |
| Operating | A unit next to the lever spends 1 AP; either side | Makes the lever worth fighting over | |

## Reverses
- `2026-11-02-scene-dioramas.md`: "How scenes are made: keep 279, generated from stronger rules" becomes one layout each; its
  "Size" row (1.4 times) grows again.

## Open / deferred
- Sizes of the other scene kinds: **assumed** to follow the miniboss, about 21 to 25 tiles; to confirm once the owner has seen it.
- Fall damage: **assumed** 1d4 for each level beyond the first; the number is tuned on the showcases.
- Backdrop stays the ink brown (`docs/decisions/2026-11-27-preview-look-in-game.md`), though the samples use cream.

## Gatehouse test map built (2026-11-27)
**Deleted 2026-11-28** (owner), with `shop_test` and the showcase `keep_1`; the notes below are history.
`scenes/explore/showcase/gate_test.tscn` (`python tools/scenes/showcase.py`); play it in `scenes/run/combat_preview.tscn`, Full fight, terrain "Showcase: Gate Test".
One AI-against-AI fight ran to a win with no script errors; a unit climbed to a tower top.

Assumed or deferred while building:
- A structure under a deck is not faded in a real fight, and the mouse cannot pick through a deck (`pick_cell` takes `skip`, nothing passes it yet).
- Forced moves other than a weapon push (waves, slides, throws) stop at a deck edge and deal no fall damage.
- The Knight jumps 2 with the rest of the Fighter line; orcs jump 2.
- Pushes now deal fall damage on plain ground too (a drop of 2 or more).

## Owner review of the first composed keep (2026-11-27)
| Decision | Choice | Why |
|---|---|---|
| Mountains | Not props: rock is landscape, built as tiles like the ground | Owner |
| Ground | Drawn by the existing auto tiles (grass, dry, stone, road, cliff sides), a surface per tile; reusable presets of heights and surfaces (`data/explore/landscape_presets.json`). The block models built first are removed | Owner: use the auto-tile system already set up, with less grass |
| Hanging ivy | Removed, tufts only | **Read as** the "flags" the owner saw too many of |
| Repeated grave crosses | Removed | **Read as** the repeated "shrines"; this room is not a shrine |
| Ground colour | The standard ground paint, as in the existing scenes; the deeper "rich" override tried for the keep is removed. Rock round the map is grass-topped | Owner: "I already have a system", the rock tile should be grass |
| Upper floor | A broken second floor on arches over the flooded cellar | Owner: a partial upper platform for spectacle |
