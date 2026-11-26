# Spatial UI for run screens — decisions

Rule first: a screen that belongs to something in the world is drawn beside that thing, in the unit profile panel's language
(`ui/hud/unit_panel_3d.gd`: a flat panel in a SubViewport, tilted by `shaders/pseudo3d_panel.gdshader`, placed beside its
anchor every frame, buttons hit-tested through the tilt with `to_flat`). Screens that belong to nobody stay flat on screen.

This refines `2026-11-14-seamless-world.md`: those screens open with no scene change and no world sink/rise (still true);
they are no longer flat full-screen overlays.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Anchor | The world thing that opened the screen: shop = trader, campfire = the fire, reward = loot drop at the camp, event = its speaker (NPC/prop), inventory = the selected party member | The object explains the UI | a screen has no world source |
| Camera | Glides to frame the anchor and the leader when a screen opens, glides back on close | Feels like walking up to the trader | it fights combat camera focus |
| Form | Profile panel language: flat SubViewport panel, pseudo3d tilt, placed beside its anchor each frame | Consistent with the HUD, pixel crisp, clicks through the tilt already solved | text stops being readable |
| Around it | Leader walks up beside the anchor, followers gather; world time holds; explore HUD tucks away; room stays in view | The scene stays the scene | — |
| Big content (shop, inventory) | Profile-width panel with a short paged list; picking an entry unfolds its item card below, like the combat ability card accordion | Keeps the panel small and beside its anchor | lists need more than ~2 pages |
| Portrait | The anchor's own diamond portrait breaks out of the frame (trader face, fire, chest, event figure) | Every spatial panel reads as "this thing is talking" | an anchor has no portrait art |
| Two sides | The affected party member's own profile panel opens opposite, like attacker and target: trader left, buyer right; stat changes preview on it | Same duality as combat | — |
| Inventory switching | Selecting another member (1-5 / click) slides the panel to that member and the camera glides | The bag belongs to a body | swapping is too slow in play |
| Events | Speech panel beside the speaker: text types out, choices are buttons in it; the targeted member's profile opposite | Speaker in the world, not a card in the void | — |
| Reward | A loot bundle rises where the camp stood; its panel lists the spoils; each member's EXP / level-up shows on their own profile panel | Spoils come from the place of the fight | — |
| First build | Campfire, to set the pattern (anchor, camera, portrait, two sides) before shop, reward, events, inventory | Smallest screen | — |
| Also spatial | Level-up card beside the member who levelled; interact prompts above their prop; rival / band meet panels beside the rival; title menu beside a hub landmark of the first room | Owner pick | — |
| Stays flat on screen | Pause and settings, island overview (M), turn bar, hotbar, battle log, busy / hint lines | Belong to the player, not to a world thing | — |

## Open / deferred
- Title anchor landmark (well, gate) — pick per hub scene when the title is built (seamless phase 5).
- Keyboard / gamepad navigation inside tilted panels — **assumed** same as today's screens; revisit with the first build.
- Victory / defeat stay flat full-screen panels (they end the run; nothing in the world owns them) — **assumed**; revisit if the owner wants them anchored.
