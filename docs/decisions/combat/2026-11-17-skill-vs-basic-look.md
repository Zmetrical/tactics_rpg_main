# Skill vs basic attack look — decisions

The owner wanted basic attacks updated to the voxel style, and skills set apart from them. Skills should look like skills, "the color scheme plus slight opacity, kinda like other magic effects".

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Basic melee | The wielder's own weapon as a solid steel echo. A spear or dagger thrusts, an axe or mace chops, and a sword or staff swings. Bare hands keep the old lunge. | The owner picked "Swing + chips". | Monsters get their own weapons. |
| Basic hit | Steel and iron chips spray off the hit. The flat slash sprite is gone. | It was the last non-voxel melee piece. | — |
| Basic shot | A solid wooden arrow with an iron tip, no glow orb. | The voxel arrow is already built and liked. | — |
| Basic bow and crossbow | A bow is drawn and looses the arrow. A crossbow is held level, kicks on release and fires a shorter bolt. Both are wood and steel, and are held at the side when the target is close. | The owner asked where they were. | — |
| Basic staff attack | The staff, wood and iron, stands at the unit's side and leans toward the target. The bolt leaves from its head. | Staff attacks are magic, so they had no weapon showing. | The bolt itself goes voxel. |
| Skill look | Solid cubes in the skill's colours. Motes drift off while it lives, and a few float up as each cube goes. | The owner first picked glass, glow, motes and dissolve together, then turned the glass down after seeing it. | Skills and basic attacks still read too alike. |
| What sheds motes | Box cubes under the effects root, on a shared material, while an archetype skill plays. | Board objects and units never shed motes. | A skill's piece sheds motes when it should not. |

## Rejected
- Ghost glass: see-through faces at 0.6 alpha with an edge on every cube. The owner said "i dont like the glass look". A glass shader is needed if it ever comes back, because `GeometryInstance3D.transparency` does nothing in the Compatibility renderer.

## Open / deferred
- A basic magic bolt still flies as the glow orb.
