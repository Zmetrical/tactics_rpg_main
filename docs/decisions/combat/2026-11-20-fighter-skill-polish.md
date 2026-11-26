# Fighter skill polish: decisions

Owner's answers of 2026-11-20, after watching the skill showcase clips (`captures/skills/`): "not all skills have the polish of the others", "some skills just look unfinished and not properly quality checked". The look itself stays as decided in `2026-11-16-vanguard-conjuration.md` (heavy medieval echoes, Vanguard crimson-orange, Sentinel steel, every skill its own motion); this pass finishes it.

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| Scope (owner) | Both Fighter archetypes in one pass: Vanguard (11) and Sentinel (16), 27 skills | | |
| Polish bar (owner) | Thunderer and Tidecaller: a readable windup, then the effect reaches each tile and numbers land as it arrives | The most finished skills in the clips | |
| Quality check (owner) | Every skill is filmed in the combat preview Sandbox (`scenes/run/capture_skills.tscn`) and audited frame by frame; a fault list per skill (clipping, missing or misplaced parts, an echo too small or gone too soon, a weak or empty hit, no unit feedback) comes before any fix | "Not properly quality checked" | |
| Unit feedback (owner) | Every skill gives the caster body feedback, building on what some Vanguard skills already do: strikes step, lunge or leap with the blow and settle back; guards and buffs brace | "Every skill should have feedback of the unit" | |
| Approval | **assumed** (no preference): bug fixes go straight in; the body feedback follows the existing Vanguard pattern, no option round | The pattern exists in the game already | The owner wants options for a skill |
| Length | **assumed** (no preference): about 1.0 s from cast to settle | `docs/ui/motion_rules.md` rule 4: a motion seen 200 times stays short | A skill reads as slow in play |
| Numbers | Unchanged: damage, cost, range, cooldown | Visual pass only; `docs/direction/power_budget.md` | |

## Audit (2026-11-20)

Filmed in the Sandbox on the flat field (`captures/audit/`), camera at 16, no HUD; a hurt ally stands beside the caster and a
melee target beside it, as in a close fight. 25 of 27 filmed: Chain Drag and Challenge would not cast in the Sandbox setup.

Faults by kind (full list, not examples):

| Code | Fault |
|---|---|
| A | The echo is drawn over a unit's sprite (the caster's, or the adjacent ally's or target's) when the target stands close |
| B | A guard object (kite shield, small tower shield) is too small to read at play distance |
| C | A thin line (chain, watch line) is all but invisible |
| D | The hit is only a small puff of cubes: no flash on the target, nothing on the ground, no felt stop (the Thunderer and Tidecaller bar) |
| E | The caster's body barely reacts: the 0.3-tile lean is lost at play distance; guards share one small crouch; a "leap" skill doesn't leap |
| F | The effect sits under the caster's sprite and can't be seen |
| G | A bright green arc flashes on a unit's head mid-skill (source unknown; check) |

| Skill | Faults | Note |
|---|---|---|
| Lunge | D, E | reads; small |
| Shockwave Slam | E | the best Vanguard skill: rings carry it |
| Pounce | A, D | the spear forms over the caster, then sticks out past the target |
| Break Open | A, D, E | the blade drops through the caster's head |
| Haymaker | A, D | arcs across the caster's sprite |
| Run Down | D, E | the lance is small; dust reads as a brown smear |
| Skullsplitter | A, D, E | an orange smear stacks beside the axe |
| Explosive Breach | E, F | the bursting shield is hidden under the caster |
| Wide Cut | A | sweep crosses the caster; the knockback reads well |
| Hook Cut | A, D, G | the axe forms on the caster's sprite |
| Reprisal | B, D, G | the guard shield reads as a grey box behind the caster |
| Counter Cut | B, D, G | the rising cut is too small to see |
| Bastion Blow | — | big, clear; the bar for Sentinel strikes |
| Taunting Blow | D | reads |
| Pin Down | G | reads; ring good |
| Hamstring | A, D, G | the glaive forms over the caster and ally |
| Shield Bash | A, B, D | small shield rams into the target's sprite |
| Shield Wall | E | reads; gone fast |
| Hold Fast | B, E | the shields are small; stray rubble |
| Shore Up | B, E | the plank-built shield barely shows |
| Brace | B, E | the kite shield barely shows |
| Guardian Leap | A, E | no leap; the shield lands on the ally's sprite |
| Shared Burden | B, C, E | the chain doesn't show; the kites are tiny |
| Vigil | B, C, E | the watch line doesn't show; the kite is tiny |
| Watchful Guard | E | reads well |
| Chain Drag | — | not filmed (no cast) |
| Challenge | — | not filmed (no cast) |

## Fixes (2026-11-20, in `scripts/battle/combat_director.gd`; not re-filmed: the owner checks them)

| Fault | Fix |
|---|---|
| A | `_echo_clear`: an echo held beside the unit goes on the screen side with no other unit near, `ECHO_CLEAR_SCALE` (1.6x) further out; with the target left or right on screen it goes over the head (`ECHO_OVERHEAD`). Pounce's spear plants out to that side. Guard spots (`_far_spots`) sit 1.35x further out |
| B | `GUARD_SCALE`: kite shields 1.6x, tower shields and the banner 1.2x |
| C | Shared Burden's chain and Vigil's watch line about twice as thick, held longer |
| D | Every echo hit (`_echo_shatter`) also rings and kicks dust on the ground under the target; Explosive Breach adds a second ring, dust and a shake |
| E | The strike lean is 0.5 tiles (`ECHO_LUNGE`, was 0.3). Pounce crouches and drives; Explosive Breach crouches and springs up. Guards: Challenge crouches then rises tall; Shield Wall and Hold Fast set their feet, then take the shock as the shields land; Shared Burden, Shore Up and Brace lean toward the ally; Vigil and Watchful Guard stand tall; Guardian Leap leaps toward the ally (`_leap`) |
| F | Explosive Breach's shield bursts in front of the unit (toward the camera), to 3.0, where the sprite doesn't hide it |
| G | Not a skill fault: the Sandbox's free mode refills the caster's Energy (green) after each cast. Nothing changed |

Chain Drag and Challenge still don't cast in the Sandbox's fixed layout ("No valid target there", "Out of range"); check them in a fight.

## Sandbox layout for leaps (owner, 2026-11-20: "i did not see the preview for the dash or blink since the preview unit is always close to each other")

`scripts/tools/combat_preview.gd`, `_sandbox_enemy_cell`: a leaping strike (Pounce) puts its dummy at `SANDBOX_LEAP_ENEMY` (7, 5), four tiles off; a leap to an ally (Guardian Leap) adds an ally dummy at `SANDBOX_LEAP_ALLY` (6, 6); a skill that works round you (Challenge) puts its dummy beside you; a skill that spends stacks (Chain Drag, Challenge) starts with them on the dummy. Pounce, Guardian Leap, Chain Drag, Challenge and Run Down all cast in the Sandbox now.

## Leaps (owner, 2026-11-20: Pounce "just teleports")

A leap sends no step (`Battle._leap`), so the unit was snapped onto its landing tile. Now `Battle.leap_from` keeps the
take-off tile; the director holds the unit there (`hold_rest`) and `_leap_to` carries it over in an arc (crouch, dust on
take-off, a stamp and dust on landing) before Pounce's spear strikes; Guardian Leap arcs to the tile beside the ally as its
shield is thrown. The One skill bench starts a leaping strike 4 tiles from its target and stands Guardian Leap's ally off
to the side, so the leap shows there too.

## Pounce's motion (owner, 2026-11-20: "make sure the weapon appear like charging midair, then on drop down it hits the target unit")

Replaces the Vanguard table's "a spear plants between you and tips over" (owner's two notes together, 2026-11-20: "make
sure the weapon appear then ... on down it hits the unit"; "appear like charging midair, then on drop down it hits"; it
must appear before the jump, and swing, not start aimed at the target): the spear forms in your hands on the ground; you
leap and it winds back behind you as you rise (the charge, cubes gathering at the top); as you drop beside the enemy it
swings over in an arc and down into it (ring, dust, shake), then shatters.

## Open / deferred
- Echo size: not raised by the owner this round; kept as is unless the audit finds one unreadable.
