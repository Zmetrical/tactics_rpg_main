# Hyrule Castle on a Layered Mountain: Prompt Pack v4 (delta on v3)

Replaces v3 where it conflicts. Same workflow: one step per session, "Done when" must pass, overwrite `docs/STATE.md` after every step. Reference: `castle_ref.png` (repo root; voxel diorama of a castle crowning a layered rock massif on a floating island). Outer wall reference: `wall_ref.png` (repo root; BotW / TotK Hyrule Castle outer wall: long thick gothic curtain on open ground, arcaded outer face, buttress piers, square towers, collapsed sections, dust at the foot).

## Changelog v4 -> v4.1 (outer wall phase)

| v4 | v4.1 |
|---|---|
| C9 = optional perimeter: low (3-5) thin wall, no gates, lone watchtowers | C9 = **Outer Wall phase**: tall ruined curtain on the GROUND around the massif, at a gap from the mountain foot (not on the mountain, not far out). Gates, breaches and towers like BotW. Still a separate module with its own toggle. |
| Bonfires and wall unrelated | **All bonfire (campfire) nodes stay OUTSIDE the wall.** The wall runs between the bonfires and the massif. |
| No rule on how bonfires reach the castle | **One route per Layer 1 elite**: every bonfire -> Layer 1 edge crosses the wall at the opening of its elite. Each Layer 1 elite has its own opening on its own side; no two Layer 1 elites share one. |

## Changelog v3 -> v4

| v3 | v4 |
|---|---|
| Wards sit on flat land around the boss mesa, ~120 degrees apart | The boss mountain is raised and shaped into a **layered massif**: summit + 3 terraces (plateaus) on its flank. Boss = summit. Each ELITE ward = its own terrace layer. |
| Wards flat, same ground level | Wards at **different heights**, stacked down the mountain side. |
| Spokes and ring links are walls and roads across lowland | **Vertical links**: switchback stairways, covered stairs, gallery bridges, tunnels between layers. **Lateral links**: ledge walls and wall-walks along the flank joining neighbouring wards. |
| Inner wall / ward walls / outer wall all part of the castle | Castle = summit + 3 terraces + retaining walls + links only. **The outer wall is NOT part of the castle.** It becomes an optional separate perimeter (C9), built last, free to drop. |
| Terrain never touched outside footprints | Terrain **is** edited inside the massif zone (raise + terrace). Outside the zone it stays untouched. |

## 0. NATURAL RULES (override everything below on shape)

Avoid the slop look: wedding-cake cylinders, flat round discs, one clean stripe pattern, one building per layer, symmetric layout. Target is the real BotW Hyrule Castle: asymmetric rock massif, castle grown out of the hill, many small buildings, thin tall spires, ruins.

What `castle_ref.png` shows (use it as the shape target, the rules below still apply):
- Summit block: one tall rock block with sheer peach faces (horizontal strata bands) carries the keep. No wide flat top: the castle fills the summit and its walls stand on the cliff edge.
- Keep: dense cluster. One dominant square tower off-centre, about 0.5-0.7 x the summit cliff height above the summit, with a tall pointed blue-grey cone. 5-7 slender towers around it, all different heights, each with a cone over a 1-voxel eave lip. A gothic hall with a steep gabled roof. Crenellated curtain on the edge.
- Layers: grassy ledges stack around the base of the summit block at several heights, more on one side (stepped green terraces) than the other (sheer cliff). Each ledge carries ruined halls with arched window rows, roofless walls, gatehouses.
- Links: stone stairs with landings winding up between ledges, an arched viaduct bridging two rock blocks, a scree slope of fallen grey stone below a collapse.
- Life: ivy hanging down the cliff faces and walls, moss on wall tops, dense trees (pines, round crowns, pink blossom) at the foot and on the low ledges, none on the summit.
- Colours: peach cliff, pastel green grass caps with a lighter lip, pale grey-white stone in two tones, blue-grey slate roofs.

Terrain:
- Massif = ridged noise rock mass, not stacked discs. One side steep cliff, other side long slope. Not centred on the boss anchor.
- Terraces = irregular ledges that follow the slope contour. Width varies 6-30 along the ledge. Outline never circle or ellipse. Rock bulges, notches, talus slopes at the foot of faces.
- Faces vary: sheer, stepped 1-2 per row, broken by ledges. Height of each face varies along its length. Strata noise, not uniform stripes. Not every layer ring closes.
- Ward terrace heights seeded, not fixed multiples. Still all different by >= 6.

Buildings:
- Ward = cluster of 4-8 structures: gatehouse, hall, chapel, arcade, tower, courtyard wall. Footprints L, T, irregular. Not one block centred on a terrace.
- Structures sit on the ground as found: foundations cut into the slope, pier-supported overhang at ledge edges, buttresses against faces. Walls follow contour lines.
- Silhouette asymmetric. One dominant spire off-centre. Thin tall spires in clusters, all different heights. Steep pointed roofs, some missing.
- Stairs follow terrain: winding, uneven width 2-4, some cut into rock, some on arches. No mirrored layouts, no straight symmetric flights.
- Ruin irregular: large missing chunks, tapering wall ends, fallen stone on ledges, trees and moss growing through. Some wings intact, some gone.

Hard bans: concentric tiers, circular outlines, equal tower rows, symmetric wards, uniform cliff stripes, flat bare terrace tops, one building per ward.

Validator additions (C10):
- terrace outline compactness (4*pi*area/perimeter^2) <= 0.7 and outline not within 15% of a fitted ellipse
- massif centroid offset from boss anchor >= 8 voxels
- ledge width varies >= 3x along its length
- each ward has >= 4 distinct structures, footprints not all rectangles
- no two towers within a castle share height and size
- left/right mirror test: overlap of layout with its mirror < 60%

## 0b. MULTI-DIRECTIONAL + 6 ELITE LAYOUT (overrides ward count, layer names and ward rules below)

Reference: the second render (asymmetric rock mass, castle crowning it, winding stairs and ledges on several sides). Use for layering and flow only, shapes still follow section 0.

Layers (renamed, lowest first):
- Layer 1 (lowest ledge): 3 elites. Entry layer, after the 4 bonfires.
- Layer 2: 2 elites.
- Layer 3 (highest ward layer): 1 elite, the last fight before the boss.
- Summit: BOSS keep.
Total 6 elites. Old L0..L3 names in this file map to: L0 = Summit, old L1 = Layer 3, old L2 = Layer 2, old L3 = Layer 1.

Elite to layer rule (no RunMap change): sort the ELITE nodes by graph distance to BOSS. Farthest 3 = Layer 1, next 2 = Layer 2, nearest 1 = Layer 3. Fewer than 6 elites: fill Layer 3 first, then Layer 2, then Layer 1. Fewer than 6 usable spots: same fill order, rest stay ordinary ELITE nodes.

Multi-directional:
- Facing (owner): the castle has a front towards the player's spawn (START). Long slope, grand stair, main Layer 1 ward and main road face START; the cliff and the Layer 3 Bastion are behind. Multi-directional = the other approaches come from the flanks.
- No single approach. The massif has at least 3 approach sides. The main road reaches one Layer 1 elite; the other approaches come by secondary paths from other sides.
- Layer 1: 3 elites ~120 degrees apart (+-25, seeded), each on its own side, each with its own gate facing its own approach.
- Layer 2: 2 elites on opposite flanks (~180 +-30), angles offset ~60 from the Layer 1 elites so stairs climb diagonally across the flank, not straight up.
- Layer 3: 1 elite on the side with the highest cliff, overlooking the others.
- Summit boss: reached from Layer 3 by the grand stair, plus one second route (back stair, tunnel or bridge) from a Layer 2 elite. At least 2 independent routes foot to summit.
- Every elite reachable on its own gate. No elite is only reachable through another.
- Each elite has an up-stair to the next layer. Neighbours on the same layer joined by a ledge walk or bridge (some broken).
- Camera: every yaw shows at least one ward gate and one stair run.

Ward size: Layer 1 elites 14-18 footprint (3 share the layer ledge, which wraps the base irregularly and is not closed). Layer 2 elites 16-20. Layer 3 elite 18-24, Bastion kind, tallest ward (14-20). Elite kinds: pick from Barbican, Ruined Hall, Bastion, Chapel Court, Arcade, Watch Keep. No two on one layer share a kind.

Paths: each Layer 1 and the other elites need a path column reaching their gate or stair base from their side. Needs C0 answer on `overworld_paths.gd` (path edit yes/no) before C2.

As built (decided with the owner: the RunMap changes): `run_tuning.gd` CASTLE_ELITES [3, 2, 1] adds three ELITE-only layers after the bonfires (layers 8-10, boss layer 11); `map_generator.gd` links bonfires -> Layer 1 -> Layer 2 -> Layer 3 -> boss without crossings, plus one Layer 2 elite -> boss (second route). The mid-map elites (layers 4-6) stay ordinary ELITE nodes. `overworld_paths.gd` is not edited: the elites' footprints sit on the ward floors and A* climbs the carved stairs. Sites defer the castle elites; the castle hosts each on a ward (2 x 2 cell footprint), the rest are picked late and levelled.

Validator additions (C10):
- 3 / 2 / 1 elites on layers 1 / 2 / 3 when 6 exist; fill order when fewer
- elite angles on a layer spread as above, gates face different directions
- at least 2 independent foot-to-summit routes (graph check)
- every elite gate reachable without passing through another elite
- heights: Layer 1 < Layer 2 < Layer 3 < Summit, each >= 6 apart

## 1. Target

Mountain side, viewed from the front (south), not to scale. Layer order only; shapes in section 0 override the clean drawing:

```
                    ▲ main spire (summit, BOSS)
                 ╔══╩══╗  small spires
          ╔══════╝ SUMMIT ╚══════╗         layer 0  +H0 (highest)
          ║  keep terrace, inner gate   ║
   ┌──────╨──┐                   ┌──╨──────┐
   │ W2 Hall │ ~~gallery bridge~~ │ W1 Bastion│  layer 1/2  +H1 / +H2
   └──┬──────┘   (ledge wall)     └────┬─────┘  (different heights)
      │ switchback stairs               │
      └──────────┐        ┌────────────┘
              ┌───┴────────┴───┐
              │ W3 Barbican    │                layer 3  +H3 (lowest ward)
              └───────┬────────┘
                      │ main road, checkpoint
                 mountain foot (ground)
```

| Feature | Spec |
|---|---|
| Massif | Boss mesa raised and widened into a mountain: foot radius 40-70, summit plateau 20-28 wide. Cliff faces stay peach, terraces are grass or stone. Max slope between layers: cliff or retaining wall, never smooth ramp. |
| Layers | Summit L0 (BOSS keep). Three ward terraces L1, L2, L3. Heights above foot: L0 = 30-44, L1 = 22-30, L2 = 14-22, L3 = 7-12. Each layer at least 6 voxels apart in height, all different. |
| Ward placement | Wards wrap around the flank, not in a straight line. Angles ~100-140 apart (seeded), each on its own side, so all three read from some camera yaw. Each terrace 18-26 wide, 14-20 deep. |
| Ward kinds | One each: Barbican (lowest L3, gate-heavy, entry layer), Ruined Hall (middle), Bastion (highest ward, tall tower cluster). Order by height is fixed: Barbican lowest, Bastion highest, Hall between. |
| Retaining walls | Every terrace edge has a retaining wall (3-8 tall, stepped with ground, crenellated). Follows terrace outline, not a circle. |
| Vertical links | Core-ward spokes become: switchback stairs (axis-aligned, 3-4 wide, landing every 4 steps), covered stair tunnels through the cliff, gallery bridges between layers (span <= 10). |
| Lateral links | Ward-ward ring links = ledge wall-walks along the flank at constant height steps, broken here and there. Link every ward to its neighbour; at least 2 of 3 stay visually connected after ruin. |
| Everything connected | One castle: summit joins W1/W2/W3 by stairs, each neighbour pair joined by a ledge or bridge. Whole thing reads as one structure climbing the mountain. |
| Towers | Corners of terraces, gate flanks, stair heads. 5x5 to 7x7, heights 8-16. Varied, some blue-capped, some snapped. |
| Entries | Main road to W3 gate (lowest). W3 stairs lead up to W2 and W1. Summit reached only through ward stairs or the main stairway. Breaches in retaining walls and hidden side stairs as shortcuts. |
| Ruin | Collapsed retaining walls with rubble slopes, broken stairs (some passable), snapped towers, moss on ledges, exposed floors. Never clean. |
| Look | Pale grey stone (two tones), pastel blue-grey roofs, peach cliff showing between layers, value-separated in grayscale. |

As built: ward count, kinds and placement follow section 0b; stairs get a landing after every 4 voxels of drop and a stone lintel where cut deep into the rock (covered runs, no bored tunnels); neighbouring wards of a layer are joined by broken ledge walks; each ward's first tower stands at its stair head; collapsed retaining runs drop rubble, some as breach ramps. The summit stays ~40 voxels wide (castle_ref.png summit block), not 20-28.

## 2. CORE addendum (REPLACE the v3 castle block in `docs/CORE.md`)

Applied: `docs/CORE.md` now exists (the CORE of overworld_prompts.md had never been saved there, so there was no v3 block to replace) and carries an as-built version of this block (6 elites, RunMap castle layers, facing, pipeline order). The text below is the original v4 wording.

```
CASTLE ON LAYERED MOUNTAIN (BOSS summit + 3 ELITE ward terraces): generated, terrain-shaped, not a prefab.
- Files: scripts/world/overworld_castle.gd (RefCounted, no nodes, no class_name) = massif plan, terraces, link routes. scripts/world/overworld_castle_wards.gd = summit and ward builds (split when a file passes ~800 lines). Tunables ONLY in data/world/overworld_castle_cfg.gd. Salt SALT_CASTLE, integer hash / local RNG, sorted keys.
- Structure: summit L0 (BOSS) + terraces L1..L3 (ELITE wards) stacked on the mountain flank + vertical links (stairs, galleries, tunnels) + lateral links (ledge walls). Fewer wards if land is short (3 -> 2 -> 1 -> old prefab).
- Massif zone: terrain INSIDE the zone is raised and terraced by this system (new heightfield pass, runs after OverworldFlatten for the boss). Terrain OUTSIDE the zone stays untouched. Zone rect is reserved for all other steps.
- Ward anchors chosen in the sites step (before paths) so paths reach the mountain foot. Castle BUILD runs AFTER paths and bridges.
- Input: terrain arrays after OverworldFlatten, mesa ids, water mask, cliff info, site footprints, path columns + bridge cells, BOSS door, ELITE anchors, seed.
- Output: heightfield patch for the massif + plan in OverworldStamp format (vx, vz, y, material, STRIDE ints, sorted) + meta per site (summit and each ward): gate cells, stand point, pick rect, tallest voxel, tower list, stair list, zone rect.
- Spacing: every distance = base x SPACING_SCALE x multiplier, all from cfg. No literal distances in code.
- Every castle column reaches ground or fill. No floating voxels (bridges and galleries excepted, supported by piers or towers at both ends).
- Stairs: axis-aligned, rise <= 1 per step, within MAX_STAIR_RISE, landings. No diagonals.
- Layers must differ in height by >= 6. No two wards on one level.
- The OUTER WALL is not part of the castle. No outer ring in C3-C8. It is built only in C9 by its own module (scripts/world/overworld_castle_wall.gd), on ground outside the massif zone, with all bonfires outside it, toggle CASTLE_OUTER_WALL.
- RunMap changed only by section 0b (castle elite layers). Castle links are scenery; real routes are the path edges. The path that reaches a ward ends at its elite footprint on the ward floor.
- Other sites keep MIN_GAP from the massif zone. Decor trees and scatter keep off the zone +2; the castle plants its own groves at the foot and on the low ledges (castle_ref.png).
- Fallback: any failure -> old fortress prefab for BOSS, old ELITE look. Map never broken.
- DO NOT: diagonals, a clean closed ring, identical towers or wards, voxels over water, edits to map_generator.gd / run_map.gd / run_tuning.gd.
- STOP AND ASK before: editing any file outside the step's list, changing the seed-1 hash with castle toggle off, deleting files, editing overworld_paths.gd.
```

## 3. Steps (changed or new only; unchanged steps keep v3 text)

### C0 additions (audit)

Add to the v3 C0 list:
- How OverworldFlatten and OverworldMesas build the boss mesa. Can the mesa be raised to 30-44 and widened to a foot radius 40-70 without breaking cliff detection, path stairs, scatter, mist, camera?
- Can terrain heights be edited inside a zone after Flatten without changing hash when castle is off?
- Paths: how do they reach the boss today (slopes, stairs)? What must change so a path ends at the foot of the massif and does not climb? (Needs OK to edit `overworld_paths.gd`, or the stair base is treated as a path end.)
- Max camera height and framing for a 44-tall summit.
- Voxel budget for terraces + links.

### C1. Config + materials (v3 + these cfg keys)

Add: `MASSIF_FOOT_RADIUS`, `SUMMIT_SIZE`, `LAYER_HEIGHTS` (L0..L3 ranges), `LAYER_MIN_GAP_H` (6), `TERRACE_SIZE`, `WARD_ANGLE_SPREAD`, `RETAIN_HEIGHT`, `STAIR_WIDTH`, `LANDING_EVERY`, `GALLERY_SPAN_MAX` (10), `LEDGE_BREAK_PCT`, `STAIR_BREAK_PCT`. Remove outer ring keys from this pack.
Done when: same as v3 C1.

### C2. Massif plan + ward anchors **[replaces v3 C2]**

```
STEP C2: overworld_sites.gd and overworld_castle.gd (plan only) plus cfg.
1. Massif zone: around the BOSS anchor, irregular blob, foot radius MASSIF_FOOT_RADIUS x SPACING_SCALE, noise-shaped, clamped to land and map extent, dry land only.
2. Choose layer heights: L0 summit, L1, L2, L3 from LAYER_HEIGHTS, all >= 6 apart, seeded. Order fixed: Barbican lowest, Hall middle, Bastion highest ward.
3. Ward angles around the boss anchor: spread WARD_ANGLE_SPREAD (~120 +-20), seeded. Each terrace rect inside the zone on its flank at the radius where its layer height fits the planned slope.
4. Ward = ELITE node (rule from C0). Fewer than 3 usable: fewer wards, remaining ELITE nodes stay normal.
5. Export: zone, summit rect, terrace rects with layer heights, ward kind, approach side.
6. No terrain edits yet.
Debug: draw zone, summit, terraces coloured by height.
Done when: 20 seeds report ward counts, castle off = hash unchanged, paths still connect every node, no overlaps with other sites.
```

### C3. Mountain shaping (heightfield) **[new, replaces v3 C3 routing]**

```
STEP C3: overworld_castle.gd part 1.
1. Raise the heightfield inside the zone: summit plateau at L0, three terrace plateaus at L1-L3, between them steep faces (cliff drop >= CLIFF_DROP, peach material). Foot blends back to original ground within a 6-10 voxel apron.
2. Terrain only changes inside the zone. Outside: identical.
3. Terraces are flat (+-0), faces are 1-2 voxel jagged, not smooth cones.
4. Output the patched height and material arrays plus a list of face segments (retaining wall candidates).
Debug: height ramp, face segments highlighted.
Done when: 4 yaws read as a mountain with 3 visible layers and a summit, no spikes, hash stable, castle off = hash unchanged, camera framing still works at L0.
```

### C4. Links: stairs, ledges, bridges **[replaces v3 C4]**

```
STEP C4: overworld_castle.gd part 2.
1. Vertical links (core-ward "spokes"): from each terrace to the next layer up, a switchback stairway on the face. Axis-aligned, 3-4 wide, landing every 4 steps, zigzag. Where the face is too steep or tall, use a covered stair tunnel (arch, 3 tall) or a gallery bridge (span <= 10).
2. Lateral links ("ring links"): ledge wall-walk along the flank from one ward to its neighbour, height steps <= 1-2 per step, ends at towers. Where the gap between wards is blocked by a cliff, use a bridge.
3. Retaining walls on every terrace edge: 3-8 tall, stepped with ground, crenellated outer face, filled to ground.
4. Main stairway from L3 up to summit as a grand route, plus stairs L3->L2->L1->L0 as ward-to-ward chain.
5. Every route cell: dry land, no water, no existing path, no bridge overwrite.
Debug: toggles per link type.
Done when: all four yaws show walls and stairs climbing the mountain, no floating voxels, every ward reachable from every other by stairs or ledge, hash stable.
```

### C5. Towers + gates + multi-entry **[adapts v3 C5]**

Same as v3 C5, with these changes:
- Wall line = terrace retaining wall and ledge links, not a ring.
- Path crossing a retaining wall or terrace edge: GATE, BREACH (rubble ramp) or POSTERN. No opening serves more than 40% of the paths when 4+ arrive.
- Main checkpoint = L3 Barbican gate on the boss road.
- Each ward has its own gate on its own approach.
- No water-gate rules at the summit; keep them for the foot apron only.

### C6. Summit keep **[adapts v3 C6]**

Same as v3 C6, with these changes:
- Summit plateau is at L0 (30-44 above foot). Core built on it. Raised tiers are optional (smaller +0, +3, +6).
- Main spire 5-7 base, 18-26 tall plus cone (castle_ref.png proportion; 32-44 read as a skyscraper). Shaft top above every other tower / spire shaft top by >= 6.
- Inner gatehouse faces the main stairway from the lower layers.
- Stand point at the foot of the mountain (outside main road gate on ground), pick rect = summit, height_world = tallest voxel.

### C7. Ward builds on terraces **[adapts v3 C7]**

Same three kinds and ward-heights as v3 C7, with these changes:
- Each ward is built on its own terrace at its own layer, filling the terrace, set back 1-2 from the edge so the retaining wall shows.
- Ward gatehouse faces the stair head or approach path.
- Barbican (L3): gate-heavy entry layer. Hall (middle): roofless columns, exposed floor, blue roof section. Bastion (L1 highest ward): tall tower cluster, centre 14-20 tall.
- Links attach at a tower on the terrace edge.
- Meta per ward: stand_point at the ward gate on its terrace (reachable by stairs), pick_rect = terrace zone, height_world = tallest voxel.
Done when: 3 seeds show 3 different wards at 3 different heights, same stone and roof language, all joined to summit and each other.

### C8. Ruin pass **[adapts v3 C8]**

Same as v3 C8, with these changes:
- Dissolve retaining walls, towers, stair runs and bridges top-down only. Core gate side and main stairway stay mostly intact.
- Ledge links 30-60% broken, vertical stairs 20-40% broken (at least one intact route up to the summit; some broken stairs passable via rubble ramp).
- Archetypes: A "Hyrule" (tall central spire, tiered terraces), B "Shell" (round-ish massif, low keep, fat towers), C "Broken Crown" (many thin towers, ruined hall dominates).
- Rubble at the foot of every collapse. Moss on ledges, vines on faces.

### C9. Outer Wall phase (ground curtain, NOT part of the castle) **[replaces v4 C9]**

Target (`wall_ref.png`, BotW / TotK Hyrule Castle outer wall): a long, thick, tall curtain on open ground that rings the castle hill at a distance. Outer face = arcade of tall pointed arches between buttress piers, gothic panels, a crenellated wall-walk on top. Square towers stand proud of the line. Whole sections have fallen to rubble mounds, the top edge is eroded and uneven, ivy and moss on the face, trees and grass grow in the bailey behind it. It is a ruin, never a clean ring.

Placement (where the wall runs):
- On the GROUND, outside the massif zone + apron. Never on a terrace, ledge or face of the mountain.
- Gap from the massif foot: WALL_GAP 14-26 x SPACING_SCALE (not hugging the foot, not far out on the map). The strip between wall and massif foot = the bailey.
- Every bonfire (campfire) node footprint stays OUTSIDE the wall, at least BONFIRE_CLEAR 6 x SPACING_SCALE from the outer face. If a bonfire sits closer than the gap allows, the wall bends inward around it (never below WALL_GAP_MIN 8); if it still does not fit, that wall run is dropped there (gap, not a wall through the camp).
- Other sites: START, mid-map nodes and everything outside the castle keep MIN_GAP from wall cells. No site inside the bailey except the castle's own path ends.
- Outline: follows the massif outline offset by the gap plus noise, so it is irregular like the mountain (section 0 bans apply: no circle, no ellipse, compactness <= 0.7). Built as axis-aligned runs with 1-2 voxel jogs on diagonal stretches (no diagonals, CORE). Follows terrain height: wall base sits on ground, steps with the ground, top stays level per run.
- Not closed: wall covers WALL_COVER 65-85% of the outline. Gaps come from openings, collapses, and ends at cliffs, rivers and water (wall ends in a tower or a tapered stub, never in mid air, never over water).

Routes (bonfires -> Layer 1 elites):
- Every RunMap edge bonfire -> Layer 1 elite is one route. Each route crosses the wall exactly once, at the opening that belongs to its target elite.
- Each Layer 1 elite owns one opening, on its own side (its approach angle from 0b, +-20). No two Layer 1 elites share an opening. Openings are >= OPENING_MIN_SPACING 24 x SPACING_SCALE apart along the wall.
- A bonfire linked to two Layer 1 elites gets two routes that split OUTSIDE the wall and go through two different openings. Routes to different elites never merge inside the wall.
- Inside the wall each route crosses the bailey to its elite's ward gate (the path A* already climbs the carved stairs, 0b as built). No route goes through another elite's opening or ward.
- Opening kinds (seeded, one of each where 3 elites exist):
  - GRAND GATE: the elite facing START (main road). Gatehouse, two flanking towers 7x7, arch 4-5 wide, 6-8 tall, intact or lightly ruined. Clear passage.
  - SIDE GATE: smaller gatehouse, one tower, arch 3-4 wide, half ruined (missing roof, eroded top).
  - BREACH: collapsed wall section 5-9 wide, rubble ramp both sides (rise <= 1 per step), tapered broken wall ends, scattered stone on the ground. Eroded, reads as "the wall fell here".
  - Fewer than 3 elites: keep GRAND GATE first, then BREACH, then SIDE GATE.
- Extra openings: 1-3 non-route breaches or posterns (seeded) for looks only; they do not lead to an elite path. No opening serves more than 40% of crossing paths (ENTRY_SPREAD rule) when 4+ paths cross.

Path handling (needs owner answer, see section 5 Q5):
- Preferred: paths step routes each bonfire -> Layer 1 edge through its planned opening cell (opening = waypoint). Needs OK to edit `overworld_paths.gd`. STOP AND ASK before editing it.
- Fallback (no path edit): plan the wall after paths; place each elite's opening where that elite's path crosses the outline. If two elites' paths cross at the same spot, shift the outline (in or out within WALL_GAP) until the crossings are >= OPENING_MIN_SPACING apart; if impossible, log it, keep one shared opening and fail the validator line (do not hack paths).
- Wall cells never sit on a path column or bridge cell. Every path crossing the outline gets an opening; no path is blocked.

Build (look):
- Wall: height WALL_H 7-11, thickness WALL_THICK 3 (base 4 at buttresses). Outer face: arch bays every 4-6 (pointed arch 2-3 wide, recessed 1), buttress piers between bays, a string course 1 below the top, crenellations on the walk. Inner face plainer. Two-tone pale grey stone, same as the castle; slightly darker base course.
- Towers: square 5x5 to 7x7, every WALL_TOWER_EVERY 18-30 along the wall, at corners and wall ends, heights 11-16, all different. Some with blue-grey cone or flat roof, some snapped. Tower shafts stay below every castle ward's tallest voxel (the castle stays dominant).
- Ruin: WALL_BREAK_PCT 25-45 of wall length lowered or gone, top-down dissolve, eroded uneven top edge everywhere (+-1-3), rubble mounds at the foot of every collapse (both sides), moss on the walk, ivy on the face. At least one long stretch (>= 30) mostly intact per side so it reads as a wall.
- Bailey: grass, a few lone ruins (wall stubs, a chapel shell), trees in groups; decor keeps off wall cells +1 and route cells.
- Outlying ruins (old C9 item, kept): 4-10 lone watchtowers / wall stubs far out (OUTLYING_DISTANCE x SPACING_SCALE), near roads, 50-70% broken, never within BONFIRE_CLEAR of a bonfire.

```
STEP C9: overworld_castle_wall.gd (new) plus cfg. Only after C8 passes. Toggle CASTLE_OUTER_WALL; off = castle output unchanged.
1. Outline: offset massif zone by WALL_GAP + noise, push around bonfires (BONFIRE_CLEAR), clip at water / cliffs / map edge. Axis-aligned runs, jogs on diagonals.
2. Openings: one per Layer 1 elite at its approach side (GRAND GATE / SIDE GATE / BREACH), spacing >= OPENING_MIN_SPACING; plus 1-3 decor breaches. Path rule per section 5 Q5 answer.
3. Build wall runs (arch bays, buttresses, walk, crenels), towers, gatehouses, breach rubble ramps. Base on ground, filled to ground.
4. Ruin pass: break 25-45%, erode top, rubble, moss, ivy. Grand gate kept mostly intact.
5. Outlying ruins.
6. Reservations: trees, scatter, dressing off wall cells +1 and opening approaches.
7. Output in OverworldStamp format + meta: outline, openings (kind, elite id, cells), towers.
Debug: draw outline, bailey, openings coloured by elite, route lines bonfire -> opening -> ward gate.
Done when: 20 seeds: every bonfire outside the wall; each Layer 1 elite has its own opening and its own route; no wall on mountain/terrace/water/path; 4 yaws read as a ruined BotW curtain ringing the castle hill; castle reads fine with the wall toggle off; castle off = hash unchanged.
```

As built (owner answers: Q5 waypoint in paths, Q6 wall bends around bonfires; built from the text, wall_ref.png not in the repo yet): scripts/world/overworld_castle_wall.gd. `plan()` after the castle hosted its elites and the late sites were picked, before the paths: region = zone + cells within WALL_GAP (noise by angle) of it, minus each bonfire's footprint + BONFIRE_CLEAR and the wedge behind it (and SITE_CLEAR for other sites), never under WALL_GAP_MIN (dropped there); ring = the region's outer cells; ring cells on water, at a cliff (WALL_CLIFF), the grid edge or a dropped run are gaps. Openings per hosted Layer 1 elite on its own side (+-OPENING_ANGLE_TOL, widened x3 when needed), spaced OPENING_MIN_SPACING: GRAND for the elite facing START, then BREACH, then SIDE; DECOR_BREACHES more. Terrain meta "wall_cells" (0 outside, 1 inside, -1 wall, id + 2 opening): overworld_paths.gd lets a path step between outside and inside only through an opening of one of its ends' elite (any opening when neither end owns one), bridges included; wall cells never. `build()` from the wards build: 3 thick runs (WALL_H, top eroded), outer face pointed arch bays recessed 1 every WALL_BAY_EVERY with buttress piers, crenels, ivy, moss; towers every WALL_TOWER_EVERY and at run ends (heights distinct, under every ward top, cone / crenels / snapped); gates (GRAND: 2 x 7x7 towers, SIDE: 1 tower; no lintel over the path: the stamp never writes path columns); breach and collapse rubble; WALL_BREAK_PCT collapsed by noise rank; a final support pass drops anything floating. Outlying watchtowers (overworld_castle_perimeter.gd) keep BONFIRE_CLEAR_TOWERS from bonfires. Debug: F11 fourth mode "wall" (bailey, outline, openings and routes per elite). Toggle CASTLE_OUTER_WALL (the test: WALL=0). Not built: bailey lone ruins, gate arches over the path, string course / darker base course.

### C10. Validator + Image gate **[adapts v3 C10]**

Rules to add or change:
- terraces: different heights, each >= 6 apart, flat, inside the zone
- every castle column reaches ground or fill; bridges supported both ends
- stairs axis-aligned, rise <= 1 per step, landings, within MAX_STAIR_RISE
- every ward reachable from every other and from the summit via stairs or ledges (graph check)
- castle off = hash unchanged; terrain outside zone identical
- remove outer-ring rules from this check; the outer wall has its own check (below)

Outer wall check (only when CASTLE_OUTER_WALL on):
- no wall cell inside massif zone + apron; every wall column based on ground, none over water, none on a path or bridge cell
- wall-to-massif-foot gap within WALL_GAP_MIN..WALL_GAP max at every outline sample
- every bonfire footprint outside the outline (point-in-polygon on the closed outline) and >= BONFIRE_CLEAR from wall cells
- each Layer 1 elite has exactly one own opening; openings >= OPENING_MIN_SPACING apart; each bonfire -> Layer 1 edge's path crosses the wall once, at its elite's opening
- no route reaches its elite through another elite's opening or ward
- wall coverage 65-85% of outline, break 25-45%, outline compactness <= 0.7
- no wall tower taller than the lowest ward's tallest voxel; tower heights all different
Run on 20 seeds at SPACING_SCALE 0.7, 1.0, 1.6. Image gate: attach castle_ref.png + screenshot, list 5 gaps.

## 4. Numbers (update cfg)

| Parameter | Value |
|---|---|
| Massif foot radius | 40-70 x SPACING_SCALE |
| Summit plateau | 20-28 wide |
| Layer heights above foot | L0 30-44, L1 22-30, L2 14-22, L3 7-12, each >= 6 apart |
| Terrace size | 18-26 wide, 14-20 deep |
| Ward angle spread | ~120 +-20 |
| Retaining wall height | 3-8, stepped |
| Stairs | 3-4 wide, rise <= 1 per step, landing every 4 |
| Gallery bridge span | <= 10 |
| Ledge links broken | 30-60% |
| Stair links broken | 20-40%, one intact route to summit |
| Tower size / height | 5-7 square / 8-16 |
| Main spire | 5-7 base, 18-26 tall + cone |
| Ward height | 10-20 (Bastion centre 14-20) |
| Entry spread | no opening > 40% of crossing paths (when 4+ cross) |
| Outer wall gap from massif foot | 14-26 x SPACING_SCALE (min 8 when bending around a bonfire) |
| Bonfire clearance | outside wall, >= 6 x SPACING_SCALE from wall |
| Outer wall | 7-11 tall, 3 thick (4 at buttresses), arch bay every 4-6, covers 65-85% of outline |
| Outer wall towers | 5-7 square, 11-16 tall, every 18-30 |
| Openings | 1 per Layer 1 elite (grand gate / side gate / breach), >= 24 x SPACING_SCALE apart, + 1-3 decor breaches |
| Gate arch | grand 4-5 wide 6-8 tall; side 3-4 wide |
| Breach | 5-9 wide, rubble ramp rise <= 1 |
| Outer wall broken | 25-45%, one intact stretch >= 30 per side |

Cfg (data/world/overworld_castle_cfg.gd) as set: MASSIF_FOOT_RADIUS 40-70; summit = boss footprint 28 + SUMMIT_GROW 1-2 cells, ~36-44 wide (kept for the castle_ref.png summit block; under 2 grow cells the summit stairs have no start cell); LAYER_HEIGHTS / LAYER_MIN_GAP_H as the table; terrace / ward size per 0b: WARD_SIZE_OF_LAYER 18-24 / 16-20 / 14-18 + WARD_SIZE_SLACK 4 (box cap, a ward that cannot host its elite in the box keeps its full pad); LOW_SPREAD 120 +- LOW_JITTER 25 (0b), MID 180 +- 30; RETAIN_HEIGHT 3-8; STAIR_WIDTH 3-4, LANDING_EVERY 4; GALLERY_SPAN_MAX 10; LEDGE_BREAK_PCT 40; STAIR_BREAK_PCT 30 (grand stair intact); TOWER_SIZE 5-7 (SHELL archetype +2), TOWER_H 8-16; MAIN_SPIRE 5-7 / 18-26 + cone, MAIN_SPIRE_OVER 8; WARD_HEIGHT 10-20 (shafts capped under it, anything higher cut), BASTION_CENTRE_H 14-20; ENTRY_SPREAD_MAX_PCT 40 / MIN_PATHS 4; perimeter toggle CASTLE_PERIMETER (v4.1: replaced by CASTLE_OUTER_WALL). To add for C9: WALL_GAP 14-26, WALL_GAP_MIN 8, BONFIRE_CLEAR 6, WALL_COVER 65-85, WALL_H 7-11, WALL_THICK 3, WALL_BAY_EVERY 4-6, WALL_TOWER_EVERY 18-30, WALL_TOWER_SIZE 5-7, WALL_TOWER_H 11-16, OPENING_MIN_SPACING 24, GRAND_GATE_W 4-5, SIDE_GATE_W 3-4, BREACH_W 5-9, DECOR_BREACHES 1-3, WALL_BREAK_PCT 25-45, OUTLYING_DISTANCE, OUTLYING_COUNT 4-10. Ward size / height misses are validator lines.

## 5. Open questions for C0

1. Can the mesa be raised to 30-44 without camera, mist or mesh-size breakage?
2. Paths end at the foot of the mountain. OK to touch `overworld_paths.gd` or treat the stair base as a path end?
3. ELITE rule: which 3 ELITE nodes become wards? What if fewer than 3?
4. Keep the stair gate-to-gate chain strictly L3 -> L2 -> L1 -> L0, or allow shortcut stairs summit -> L2 or L3?
5. (C9) Outer wall routes: OK to edit `overworld_paths.gd` so each bonfire -> Layer 1 path goes through its elite's planned opening (preferred), or build the wall after paths and place openings at the crossings (fallback)? Answer: preferred (edit paths).
6. (C9) Bonfire sites today: how close to the massif can they land? If some sit inside WALL_GAP, may the sites step push bonfires out (changes hash with castle on only), or must the wall bend around them? Answer: the wall bends around them.
