# Seamless exploration and readable props: decisions

Asked of the owner on 2026-11-02. Read before changing the exploration HUD, the fight start and end, planting or usable props. Criteria these serve: `docs/ui/ui_game_readability.md`.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| WASD | Removed, with the arrow-key steps it shared. Movement is click only. | Owner request. Replaces row 4 of `docs/decisions/exploration/2026-11-01-exploration-navigation.md`. | a gamepad is targeted |
| Spoils | A popup over the scene. No scene change, and the party stays where it stood. | Owner: "just be a popup". Closes the deferred "in-scene overlay" note in the navigation record. | |
| Fight start | A title card names the encounter (Slay the Spire style), then preparation (Deploy) as before. A surprise attack shows the card and skips Deploy. | Owner: a card makes the scenario feel responsive. Deploy stays, as row 6 of the navigation record says. | |
| Fight end | Stays on the map. The enemies are gone and the camera does not move. | Item 7, and no reload to feel. | |
| Camera on entering a location | Turn and zoom carry over between scenes. The opening shot is removed. | Owner: the camera should remain the same. Replaces rules section 12's opening shot. | a cinematic is wanted |
| HUD | One HUD, in the same place in exploration and in a fight. **Changed by the owner on 2026-11-03:** no separate exploration actions. Exploring, abilities stay on the bar, greyed. The big button is USE, and the small ones are ESC, BAG, MAP, LVL, HEAL, GRP (the zoom buttons are gone; the mouse wheel still zooms). The party uses the turn order chips. | Owner: reuse my action panel, grey out what can't be used. | |
| Combat rolls | Tabletop terms: d20 + modifier against AC (`Rules.attack_bonus`, `Rules.armor_class`), and the target's d20 + modifier against DC for a resist. 5% a point. 20 always hits and crits, 1 always misses. A card on the outer side of the roller's profile shows the die and the modifier, in the attack preview before committing and tumbling during the attack; two dice stack, the kept one on top; `ADV` or `DIS` is a tab on it, the modifier a tab on its side. The other unit's profile gets the same card: the number to meet in the die's place, under an AC or DC tab. Whether it hit shows on the map. The damage breakdown is in the battle log. Adds about 0.55 s per rolled action; Space speeds it up, and `show_rolls` on the director turns it off. | Owner, 2026-11-03: wants the dice, simple and readable. A hit bar was tried and rejected: the dice feel like tabletop. Screen space, because words on the map were too small to read. | fights feel slow |
| Advantage in the attack preview | The attack preview lists every source of Advantage (blue) and Disadvantage (red) on its own line. Enemies get the same preview, up for 1 second before they strike; Space shortens it. | Owner, 2026-11-03. | fights feel slow |
| Item and skill cards | One card per item everywhere (`ui/inventory/item_text.gd`), written from the numbers: strong against, Advantage when, while worn, requires, grants, then the lore. Skill cards add what the wielder's gear does to them. Hit roll, Save, Advantage, Physical and Magical are short side cards (`scripts/spells/keywords.gd`). The forecast box lists why its numbers are what they are. | Owner, 2026-11-03: show the weapon and spell mechanics simply. | |
| Inventory | I and the bar's Bag open the combat equipment window, on the live units. Gear can be changed freely while exploring. | Owner: the same in exploration and combat. | |
| Foliage models | No leaf-card trees or bushes. Solid crowns from the owner's packs only. | Owner: "don't use separate leaves"; leaf cards cause the dithered masses. | |
| Foliage placement | Crowns, bushes and rocks do not intersect each other. | Owner: clumping. | |
| People | No figures. A person is shown by an object: a cart for a trader, a banner for a recruiter, a sign for quests, a fire for a traveller. | Owner: no placeholder NPCs; an object is fine. | character models exist |
| Prop classes | Three: usable (marker and hover line), blocker (hover line says what it blocks), decor (blocks nothing, stays low). | Owner: props must differ and mean something. | |
| New prop actions | Search carts and crates; drink at a well; warm at a campfire; take from a weapon rack. | Owner picked all four. All reuse existing checks, flask, healing and loot. | balance play |
| How often a prop action can be used | Each kind once per location, on one prop of that kind. A used one stays used for the run. | **Assumed**, matching the one-opportunity-per-scene rule, so a village of crates is not a loot farm. | balance play |

## Open / deferred
- Reward amounts for the new actions are **assumed**, in `data/run/explore_tuning.gd`. Tune after play.
- Campfire rooms, the shop and the island map stay separate screens. The owner asked only about the reward.
- Hover lines work in exploration and Deploy, not during a fight's turns. The battle HUD has its own hover panels.
