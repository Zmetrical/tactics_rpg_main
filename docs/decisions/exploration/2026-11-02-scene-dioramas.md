# Scenes as dioramas: decisions

The owner's answers, 2026-11-02. The rules live in `docs/exploration/set_dressing_rules.md`.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Goal | Each scene feels handcrafted, with good landscaping | Scenes read as random assets on a flat board, with no story | |
| World story | Fading after a war | Fits ruins, camps and rivals, and allows moods from peaceful to grim | the game's story is written |
| Scene edge | Natural frame: land closes the scene, cut earth side visible | Reads as a model on a table | |
| Elite, miniboss | Own the scene: outpost about a third, ruined keep about half | A small lone tower looked unimportant | |
| Fight ground | Shaped, 2 to 3 levels, with one clear arena | Land and tactics both benefit | fights feel cramped |
| How scenes are made | Keep 279, generated from stronger rules | Owner's choice | generated scenes still look samey |
| Ground | Keep the per-tile patches, tuned calmer | Owner's choice | |
| Size | Road squares and land fight rooms 1.4 times wider (twice the area); frame and stories unchanged | Owner found fights cramped by trees; twice the area gives the room, where 75 to 100% wider would mean 3 to 4 times the tiles and smaller details | fights feel long or details read too small |
| Open ground | Fight rooms 65%, road squares 55%, safe rooms 45% | Replaces 50% / 35%, which left too little room to fight | |
| Roads | Winding, follow the land, no rings | Straight lanes and rings look laid out by a machine | |
| Landforms | Hills and ridges, cliffs and ledges, rivers and ponds, mounds and hollows | One main landform per scene | |
| Light | By scene story | Mood per scene | jumps between squares bother players |
| Opening shot | **Removed 2026-11-02**: the camera stays the same on entering (`docs/decisions/exploration/2026-11-02-seamless-explore-readable-props.md`). Was: important places, first visit, 2 to 3 s, skippable | Road squares must stay quick | |
| Foreground framing | Yes; fades near units and the cursor | Film look without hiding play | |
| Living details (smoke, banners, birds) | Not selected | Owner did not pick it | |
| Telling | Scenery plus a short title | No text interrupts play | |
| Rollout | All 279 at once | Owner's choice | |

## Open / deferred
- Water needs a simple surface: none exists for exploration scenes yet.
- The new rules are not checked by the validator yet (walkable share, frame closed, one landform).
