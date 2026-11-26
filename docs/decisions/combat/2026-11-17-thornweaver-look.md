# Thornweaver look: decisions

Owner's calls of 2026-11-17 on the Verdant line's Thornweaver (27 skills, with Mor's Seed Spit). Visuals only: no rules or numbers changed.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Colour (owner) | Bark and moss: dark olive moss (`TW_MOSS`), deep moss (`TW_DEEP`), bark (`TW_BARK`), pale wood thorns and teeth (`TW_THORN`), amber sap (`TW_SAP`), dusty spores (`TW_SPORE`) | apart from the Mender's spring leaf, blossom and dew | the two read the same on screen |
| Look (owner) | A mix: vines and roots for pulls and binds, bramble clumps for zones and walls, carnivorous plants (snapping pods, a pitcher, spores, sap) for the seed and bloom skills | the owner picked "Mix of all three" from 4 options | |
| Standing brambles (owner) | The brambles left on the board are drawn as the casts draw them: moss mounds on a bark root, pale wood thorns; their tile tint is moss | "why is the tile not look like the attack effect": they were bright green with dark red thorns | |
| Sapling cut (owner, 2026-11-17) | "REMOVE SAPLING SKILL": the skill, its board object, its grip and its motion are gone | | |
| Polish pass (owner: "so unpolished") | Vines, roots, coils, thorn spikes, spires, seeds and pods made thicker and bigger (they read as threads and specks). A vine from your brambles starts at the nearest bramble not under the target (from its own tile it had no length). Bramble Bloom's roses open at the tile's corners (at its middle the unit hid them). A skill with no roll that deals nothing (a pull, a bind) shows no "0" and no dodge hop | | |
| Seamless brambles (owner) | "use the tile and animate it ... seamless": the vines are gone. A cast's brambles are built exactly as the board's standing brambles, with the board's own cubes (`_tw_clump` on Stage3D._voxel): a bramble tile is four clumps; a "vine" is a wave of clumps heaving up along the ground (`_bramble_trail`); a bind is a ring of clumps round the feet (`_bramble_ring`); Lash Back piles the tile's clumps into a heap that crashes onto the enemy (`_bramble_heap`) | the moss vines "break the visual": they did not look like the bramble tiles | |
| Every skill its own motion | the owner's rule from the Fighter pass | | |
| Play events | Battle now sends a play event for Pitcher Bloom (both uses), Leash, Mirror Thorn, Sow Seed, Mass Sprout, Taproot, Rescue Vine, Bramble Bloom, Overgrowth, Parasite Seed, Burrow Step and Harvest | they sent none, so nothing played | Bug |
| Seeds used up | Mass Sprout and Sprout read the Seeds' tiles as the skill is used (`_tw_seeds`) | the rules use them up before the play starts, so the pods had nowhere to open | Bug |

| Skill | Motion |
|---|---|
| Bramble Patch | brambles run out to the patch; its four tiles heave up in clumps |
| Hedge Line | a hedge rears up tile by tile down the line |
| Grasping Roots | brambles run out from your patch to it and close round its feet |
| Thorn Burst | the bramble tile bursts: pale thorns shoot out across the ground every way, bark splinters fly |
| Creeping Vines | a slow wave of clumps creeps from every bramble tile toward it |
| Vine Lasso | brambles race along the ground from your feet to it and close round its feet |
| Lash Back | the bramble tile's clumps pile up into a heap that leans back and crashes down on it |
| Pitcher Bloom | a pitcher heaves up round it and sinks with it inside, spores puffing; spat out: the pitcher rises by you and spits it in a gush of amber sap |
| Leash | a root with amber knots runs along the ground from your feet to its feet and ties on |
| Mirror Thorn | a thorn spire at your side and its twin at the ally's, brambles running between you |
| Sow Seed | a seed flicked to the tile burrows in; a tiny shoot peeks up |
| Sprout | the Seeds crack open into snapping pods that spit thorns at it |
| Mass Sprout | every Seed bursts into a pod that snaps shut, spores puffing |
| Taproot | a ring of roots draws round its tile; a taproot plunges into the ground at its feet |
| Sap Blob | a blob of amber sap lobbed onto it, splashing on its tile |
| Reaching Vine | brambles race out along the line |
| Spore Burst | a puffball flies down the line and bursts in a dusty cloud |
| Rescue Vine | brambles run to the ally and close round its feet |
| Bramble Bloom | small bramble clumps with pale wood roses open at the tile's four corners |
| Overgrowth | every bramble tile sends roots out every way; new clumps heave up where they stop |
| Parasite Seed | a seed lands at its feet and roots in, tendrils round its feet |
| Burrow Step | you sink into the earth, a root ripples to the Seed, you rise there; the Seed pops up where you stood |
| Harvest | down the line, thorns burst out of each bramble and Seed |
| Snare | a trap of roots snaps shut round its feet |
| Disarm | brambles run to its weapon side; a clump heaves up there |
| Vine Link | brambles run to it, close round its feet, and run on to the nearest other enemy |
| Seed Spit | Mor's pod at its side opens and spits a seed |

## Preview bench
Burrow Step gets a Seed; Grasping Roots and Creeping Vines get their patch 2 tiles from the target, not under it; Mass Sprout gets Seeds round the target; Rescue Vine gets an ally 3 away; Pitcher Bloom gets the target Restrained; Mirror Thorn aims at the ally beside you; Sow Seed aims at a free tile (`CombatPreview._prep_thorn`, `_aim_cell`).

## Open / deferred
- Sprout fires on its own and the bench can't use it; its motion has not been seen.
- The Pitcher swallows an adjacent unit, so it covers that unit while it closes (by design).
