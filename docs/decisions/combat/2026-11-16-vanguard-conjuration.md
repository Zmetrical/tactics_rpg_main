# Vanguard conjuration: decisions

Owner's answers of 2026-11-16 on giving the Fighter line's Vanguard variety: its skills conjure a weapon. The owner's calls are marked; the rest are Claude's proposal, open to the owner's check.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Scope (owner) | Visuals and reworks together | | |
| Which skills (owner) | The Vanguard only (11 skills). The Sentinel keeps its look for now | | The Vanguard is done |
| Weapon form (owner) | A giant echo: a big voxel copy of the weapon forms above or beside the unit, swings with its lunge, then shatters into cubes | Reads clearly; fits the voxel effects | |
| Colour (owner) | Crimson-orange, solid outlined cubes, no flames or embers | Close to the fire colours, so it is set apart by being solid and deeper | It reads as fire on screen |
| Rework idea (owner) | The weapon shapes the skill | "Skills that change with the weapon" | |
| How many (owner) | All 11 | | |
| Which weapon (owner) | The unit's own weapon when the skill says it changes with the weapon; otherwise each skill conjures its own | | |
| Power (owner) | Same numbers as now: damage, cost, range and cooldown unchanged; the rework changes what a skill does, not how hard it hits | `docs/direction/power_budget.md`: the player is weak by default | |
| The weapon riders (proposal) | One rider per melee family, the same in every skill that changes with the weapon: Sword one more Armor Shred; Spear the unit behind the target takes half; Axe one enemy beside the target takes half; Mace the target is Exposed I for 1 turn | One rule per weapon is easy to learn and reads the same everywhere | A rider proves too strong on a cheap skill |

## Motion (owner, 2026-11-16: "the sword clips to the unit")
Echoes never pivot on the unit. Each is held off it (beside it on the side the camera sees clear, or over its head), sized so its tip just reaches the target, winds up, strikes fast with a smear of cubes behind its tip, and freezes a beat on the hit before it shatters.

## Look (owner, 2026-11-16: the plain models looked "so cartoony"; "maybe heavy medieval but make sure it does look right")
Every echo is heavy medieval: forged in its palette, fitted with dark iron (guards, bands, rims, rivets) and leather-wrapped grips, its edges nicked, a banner's hem ragged. Still the house's outlined cubes at the same size.

## Every skill moves its own way (owner, 2026-11-16: "it can reuse model but the animation/motion should not")

| Vanguard (crimson-orange) | Motion |
|---|---|
| Lunge | own weapon, level beside you: drawn back, driven in |
| Haymaker | own weapon held up beside you, wound back, an arc down onto the target |
| Break Open | own weapon from high overhead, a short steep chop |
| Shockwave Slam | a maul heaved back and slammed on the ground; two rings roll out |
| Pounce | a spear plants between you and tips over toward the enemy |
| Run Down | a lance couched low behind you charges along the ground, kicking dust, and runs through |
| Skullsplitter | a great axe rises a touch over the target, then drops |
| Chain Drag | a hook lobbed high on its chain bites and is dragged back low along the ground |
| Explosive Breach | a round shield flat at your feet bursts outward |
| Wide Cut | a glaive over your head swept round through the target |
| Hook Cut | a hooked axe swings in level from your far side, bites, and is yanked back |

## The Sentinel (owner, 2026-11-16: "sentinel is gray", the armour's steel; the Vanguard stays crimson-orange)
Visuals only: no rules or numbers changed, and no weapon riders (**assumed**: riders would add power the owner did not ask for).

Every Sentinel strike that conjures a weapon (all but Shield Bash) starts with Bastion Blow's guard (owner, 2026-11-16): a tower shield heaves up beside you, on the side the weapon is not. Every strike echo is at least the same size (`ECHO_MIN_SIZE`), so a glaive or spear is never thinner than a sword.

| Sentinel (steel) | Motion |
|---|---|
| Reprisal | own weapon formed over you and hurled end over end into the enemy |
| Counter Cut | own weapon from low before you, a rising cut up through the enemy |
| Bastion Blow | a tower shield heaves up beside you, then a backhand blow with your own weapon from the other side |
| Taunting Blow | own weapon twirled once level over your head, then chopped down |
| Pin Down | own weapon point down over the target, driven into the ground through it |
| Hamstring | a glaive swept low at the legs, the opposite way to Wide Cut |
| Shield Bash | a tower shield beside you rammed into the target |
| Shield Wall | the middle tower shield heaves up behind you; two more slide in from the sides and lock to it |
| Hold Fast | tower shields slam down from above round you; a kite shield over each braced ally |
| Shore Up | a tower shield builds up plank by plank beside the ally |
| Brace | a kite shield flips up into place beside the ally, quick |
| Guardian Leap | a tower shield thrown ahead, tumbling, lands planted beside the ally |
| Shared Burden | an iron chain binds you to the ally; a kite shield hangs over each of you |
| Vigil | a line of watch to the ally; a kite shield circles it once and keeps station over it |
| Challenge | a war banner planted beside you, a wave out, a kite shield drops over each challenged enemy |
| Watchful Guard | a spear held level over your head sweeps one slow circle: its reach |

Every conjured object stands beside, behind (from the camera) or over a unit, never over its sprite. Placed shields face the camera.

## Open / deferred
- Sentinel weapon riders: **assumed** none; revisit if the owner wants the Vanguard's riders on the Sentinel's weapon strikes.
