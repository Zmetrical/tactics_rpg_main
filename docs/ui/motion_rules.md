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
4. **Never make the player wait to play.** Animations are flow gaps when they stand between a decision and the next one (Sylvester). Motion runs alongside input, never blocks it, and big moments are rare. A motion seen 200 times in a run must stay short. The one exception is the scene transition (`RunFlow.go`): the old scene sinks (about 0.8 s), then the new one rises (about 1.2 s), input waits, and it cannot be skipped. See `docs/decisions/2026-11-14-scene-build-in.md`.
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
- Skills and basic attacks look different. A basic attack is solid voxels in real colours: the wielder's own weapon in steel swings, thrusts or chops, a bow fires a wooden arrow, and steel chips spray off the hit. A skill's voxels stay solid in the skill's colours, but small cubes drift off while it lives and a few float up as it goes. No glass: the owner turned it down. See `docs/decisions/combat/2026-11-17-skill-vs-basic-look.md`.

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
| Tidecaller skill | a short windup (water drawn in round the feet), then the skill's own water: Stream Beam's jet runs the line, Splash lobs a ball that bursts in its cup, Grasping Tide reaches out and drags the enemy in, Wave Crest's crests throw enemies off, Waterspout shoots columns, Wave Collision's waves crash up where they meet; numbers land as the water reaches each tile | `CombatDirector._stage_tide` |
| Frostbinder skill | a short windup (cold drawn in round the feet), then the skill's own ice: Flash Freeze's tile freezes in a burst of spikes, Freeze Solid's ice closes in from four sides, Brittle's target cracks; held skills hang real ice that bobs while it waits (an icicle per spear tile, a swaying blade, a clump of hail, a stuck shard) and falls when released, the spear's icicles dropping down the line and the blade swinging across its row; the tether bites with a sliver of ice; solid ice spikes, ridges and blocks (Long Icicle a glacial spike hurled from over the caster) | `CombatDirector._stage_frost`, `_hang_ice`, `_ice_spike`, `_glacial_spike` |
| Pyromancer skill | soft fire only, no hard shapes: Wall of Flame climbs end to end, Gauntlet's two walls race away together, Slag Line spatters molten slag, Brimstone Arc smokes up; Flame Burst and Pillar Strike go up in a column with fire turning round it; Ember Pursuit is a stream of embers hunting its targets; Pyre Lance a billow of fire down the line; Fireball blasts with a ring of smoke; Hellring turns round its empty middle; Dragon's Breath billows and smoulders; Cook Off bursts out of each Burning enemy; Ignite, Spreading Burn and Scorch each catch their own way | `CombatDirector._pyro_stage`, `_pyro_fx` |
| Firebrand skill | the Pyromancer's soft fire, no hard shapes: Pincer Spray, Fanning Flames, Corner Flare and Crossfire race a billow down each arm; Flame Sweep and Crescent sweep side to side; Hollow Ring goes up at once with fire turning round it and smoke rolling out; Closing Nova's ring turns as it closes; Slow Roast's oven goes up in a pillar; Catherine Wheel runs embers out its spoke; Boomerang Arc a billow out and back; Spiral Lick a small fireball hopping; Sweet Spots go up in a swirling column; dashes leave a billow, hops flare where they leave and land; orbs form in a knot of fire | `CombatDirector._brand_shape`, `_brand_move` |
| Vanguard skill | a heavy medieval weapon echo (forged crimson-orange, dark iron fittings, leather wraps, nicked edges) held off the unit, beside it or over its head, never pivoting on it; it winds up, strikes with a smear of cubes and freezes a beat on the hit before shattering. Every skill has its own motion (docs/decisions/combat/2026-11-16-vanguard-conjuration.md) | `CombatDirector._stage_vanguard`, `_echo_model` |
| Pathfinder skill | the Ranger line's forest green and ochre, iron hooks: its bow (out to its side on screen, away from the enemy, when the target is close), big footprints and a dashed trail line on the ground, grappling ropes with an iron hook that pull, tie and hold, waymark posts and stakes, a boomerang. Ground pieces sit on the tile top; no dust on trails; nothing at a unit's chest (docs/decisions/combat/2026-11-17-pathfinder-look.md) | `CombatDirector._stage_pathfinder`, `_path_trail`, `_rope_line`, `_grapple`, `_lasso`, `_path_arrow` |
| Mender skill | many colours, no single one: leaf, blossom pink, moss, dew blue, a gold heart. Voxel blossoms open over heads or beside units, petals drift and stream, buds sprout at tile corners, leaves whirl, with dew drops, vines, a garland, a seed and a cocoon pod. Every skill moves its own way (docs/decisions/combat/2026-11-17-mender-look.md) | `CombatDirector._stage_mender`, `_flower`, `_petals`, `_sprout` |
| Thornweaver skill | bark and moss: everything bramble is the board's own bramble clumps, moving (no separate vines): waves of clumps for pulls and binds, rings of clumps round the feet, bramble tiles for zones and walls, snapping pods, a pitcher, spores and amber sap for the seed and bloom skills. Every skill moves its own way (docs/decisions/combat/2026-11-17-thornweaver-look.md) | `CombatDirector._stage_thornweaver`, `_tw_clump`, `_bramble`, `_bramble_trail`, `_bramble_ring`, `_bramble_heap`, `_tw_roots`, `_snap_pod`, `_pitcher` |
| Deadeye skill | hunter's olive and brass: a bow of cubes forms at the unit's side (out to its side on screen, away from the enemy, when the target is close), a heavy voxel arrow is drawn and loosed with an olive streak; dotted brass sightlines and a brass crosshair mark the aim. Every skill shoots its own way (docs/decisions/combat/2026-11-17-deadeye-look.md) | `CombatDirector._stage_deadeye`, `_bow`, `_arrow_fly` |
| Skirmisher skill | indigo speed with a wind-teal accent: the unit zips about with a streak of indigo cubes and dust where it pushes off; a small indigo voxel blade with a teal edge whirls on the cut; speed lines turn round it; needles for its shots. Every skill moves its own way (docs/decisions/combat/2026-11-17-skirmisher-look.md) | `CombatDirector._stage_skirmisher`, `_zip`, `_speed_ring` |
| Assassin skill | nightshade on charcoal smoke: no conjured weapon; the unit blurs through its moves leaving solid plum silhouettes of itself, thin plum cuts flash on the target, a plum mark over a chosen enemy. A dash stops short of the enemy, never in it. Every skill moves its own way (docs/decisions/combat/2026-11-16-assassin-look.md) | `CombatDirector._stage_assassin`, `_dash`, `_afterimage_at` |
| Sentinel skill | the same heavy medieval echoes in steel grey: weapon strikes with the wielder's own weapon, guards and buffs with tower shields, kite shields, a chain, a banner, a spear; every skill moves its own way (heave up, slam down, slide in, build up, flip, throw, circle). Beside, behind or over a unit, never over its sprite | `CombatDirector._stage_sentinel`, `_echo_plant` and kin |
| Tremor skill | the Earthshaper is rock, the Quakebreaker ground, so they look nothing alike. Quakebreaker: no rocks or spikes, the ground itself heaves up and drops back, cracks open, soil clods fly, shock rings and dust roll out (waves heave the tiles they pass, Closing Fault and Dive burst up highest, cracks darken, Rattle jumps the 3x3, Sink drops away). Earthshaper: rock may be hard-edged, stone spikes burst up, rocks fall, rubble flies, dust rolls out low. Rock Fall and Rock Barrage drop tumbling rocks; Ripple Spike, Thump, cairns and Resonance Trap burst spikes; Upthrust and Collision Waves burst big, leaning out; waves (Fan Quake, Wavefront, Counter-Tide, Echo) heave low; Closing Fault's centre bursts last; cracks (Creeping Fault, Drag Fault) darken and kick rubble; Dive bursts out in a crown; Stone Storm whirls stones; boulders, discs and slabs smash rubble; Crag Toss and the pebbles are thrown rocks, Stone Stomp spikes its row, Fault Spike, Rattle, Petrify, Sink and the ally buffs each their own | `CombatDirector._earth_hit`, `_stage_earth`, `_ground_hit`, `_stage_ground` |
| Thunderer skill | lightning, violet first, white second, dark blue third (no pure white: the paper cut-off), each skill a different shape: Far Bolt a straight beam with a white core and a bolt coiling round it; Carom its real bounce path, flaring at each bounce; Trident its legs with a small three-pronged fork at each turn; Winding Bolt a corkscrew; Forked Lightning a branching bolt whose forks branch again; Eyewall strikes from the sky all at once round a glowing eye; Arc Jump arcs leaping over unit to unit, thinner each; Crescendo straight beams to all at once, thicker each, a big glow; Bridge a high arch with current skittering beneath; Rebound a flare at its turn; Thunderclap a sky strike, a flash and thunder rings; Lightning Rod a rod of light from the sky; Linked Current a sagging pulsing link; Tuning Fork two parallel prongs and humming rings; Faraday Veil a cage of arcs. On the board: Storm Cell a dark cloud its bolts fall from, Live Wire link to link, Picket Line an arc across, Thunder Orb a bobbing ball and Rolling Thunder a low ball, each gliding as it moves and shown only once its cast reaches it | `CombatDirector._stage_thunder`, `_lightning_pts`, `object_strike`, `_thunder_props` |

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
