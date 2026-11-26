# Cinder skill polish: decisions

The second pass after `2026-11-20-fighter-skill-polish.md` (owner, 2026-11-20: "next is cinder"). Same process and the same
recorded calls: the Thunderer and Tidecaller bar; film and audit every skill, a fault list before fixes; every skill gives the
caster body feedback; numbers unchanged; the owner checks the result in game (no re-filming). The looks themselves stay as
`2026-11-15-firebrand-rework.md` and `2026-11-15-pyromancer-rework.md` and the motion rules' Cinder rows set them: soft
fire only, no hard shapes.

## Audit (2026-11-20)

Filmed in the Sandbox on the flat field (`captures/audit_cinder/`), camera at 16, no HUD. A Firebrand skill that works off
an orb has one conjured first; Cook Off and Necrofire find the enemies Burning. 42 of 49 filmed.

Faults by kind (full list, not examples):

| Code | Fault |
|---|---|
| H | Fire washes out to pale cream: billows, bursts and swirls are bright enough that the watercolor pass turns them to paper (`effect colours vs paper cut-off`) |
| I | The caster's sprite goes near-black during the windup: `_cast_pose` multiplies it toward the fire colour, which reads dark, not lit |
| J | Burning ground reads only as thin red specks along tile edges; no flame stands on a burning tile across the ticks |
| B | An orb is a small flat dot, not "a knot of fire"; nothing burns on or round it while it waits |
| K | Nothing visible happens: Flame Veil plays nothing; Flicker Lines, Decoy Orb and Recall show only the orb; the conjure's ticks show nothing |
| E | Pyre Rush's dash leaves no fire behind it ("dashes leave a billow"); Flare Hop's flare is small |

| Skill | Faults |
|---|---|
| Conjure Aura Orb, Conjure Nova Orb | B, K |
| Recall, Decoy Orb, Flicker Lines | B, K |
| Light Step | B |
| Pincer Spray, Flame Sweep, Crescent, Hollow Ring, Corner Flare, Crossfire, Fanning Flames | H, I |
| Catherine Wheel, Boomerang Arc, Spiral Lick, Slow Roast | H |
| Pyre Rush | E |
| Flare Hop | E, H |
| Flame Veil | K, I |
| Cauterize, Kindle, Flash | I |
| Wall of Flame, Gauntlet, Slag Line, Brimstone Arc, Flame Burst, Ember Pursuit, Fire Slide, Ember Shield, Smoulder Escape | J (Brimstone Arc, Flame Burst also H) |
| Fireball, Pillar Strike, Hellring, Dragon's Breath, Spreading Burn, Kindling Dart | H, I |
| Ignite, Scorch, Scorching Rays, Cinder Snap | I |
| Orb Throw, Twin Orbs, Wheel Nova, Pyre Lance, Cook Off, Necrofire, Closing Nova | not filmed: no cast (or nothing played) in the Sandbox's layout |

## Fixes (2026-11-20; not re-filmed: the owner checks them)

| Fault | Fix |
|---|---|
| H | `FIRE_HOT` (0.95, 0.5, 0.08) replaces `Stage3D.FLAME_YELLOW` as the hottest colour of the attacks' fire (flames, Pyromancer particles, fire bolts); the ramps stay solid to 0.78 of their life instead of 0.6. Pyre Rush's billow was washing out with the rest |
| I | `_cast_pose`: a fire caster is lit warm (1.3, 1.08, 0.85) in its windup instead of being multiplied toward its colour; other schools unchanged |
| J | Burning ground's flames a little more and bigger (14 per tile, was 11; scale 0.9-1.5, was 0.7-1.2). Still ambient: the 2026-11-15 call keeps burning ground from pulling the eye |
| B | Orbs 1.9 (Aura) and 1.6 (Nova), were 1.1 and 0.9, with embers rising round them while they wait (`Knot`); duel orbs have their own pool (`duel_orb`) so the embers never ride on a reused boulder or bolt |
| K | `_stage_veil`: Flame Veil swirls fire up round you with two rings and embers; Decoy Orb the same round the orb. Flicker Lines and Recall were not empty: the pulse only shows when an enemy stands on its line, and Recall's orb flies home |
| E | Flare Hop's landing flares up (a swirl, a wider ring, dust) |

## Second round (owner, 2026-11-20: "its so unseamless", "the teleport to orb looks bad, same with the other teleport", "the fire tile spawn out on thin air instead of the skill causes it")

| Decision | Choice | Why |
|---|---|---|
| Teleport (owner, from 4 options) | Ember dissolve: the unit stretches up and breaks into embers, an ember trail drifts to the destination, it reforms out of a fire swirl there, growing back from small (no fade-in: fades are for leaving) | Owner's pick |
| Which teleports | Light Step and Fire Slide (`_ember_dissolve`); the unit is set down on its new tile there, so the step the view held back plays as no move | Light Step's orb already flies back along the same line |
| Fire tiles | A tile catches the moment the skill's fire reaches it (`CombatDirector._catch` from `_flames`, `_brand_tile` and fire `_flash_tile` -> `Stage3D.ignite`), only if the rules made it burn; the ground drawn after the cast keeps it. Before, every new fire tile rose at once after the whole cast | Cause and effect: the fire makes the tile burn |

## Third round (owner, 2026-11-20: unit and orb "on top of each other", "a frame of green" as the unit disappears)

| Cause | Fix |
|---|---|
| The view hopped the caster onto the orb's tile as the rules moved it, before the cast played; the orb flew to the caster's tile on its own | `_on_action_executed`: Light Step and Fire Slide stop the hop (`Stage3D.stop_hops`) and hold the caster on its old tile; Light Step holds the orb too (`_orb_hold`). The dissolve breaks both up in one frame and reforms each in the other's place together |
| The unit's mask copy (`_proxies`, on the mask layer) followed the sprite's scale but not its visibility, so where the unit had gone the full-resolution grass showed through as a green sliver | The proxy is hidden with its sprite (or when the sprite is under half opacity); the dissolve no longer fades, it narrows the sprite to nothing and hides it |

Checked once on Light Step (frames 20-56): unit and orb never share a tile, no green.

## Open / deferred
- Smoulder Escape (an Instant during an enemy's melee attack) still moves with a plain step; not changed this round.
- The seven unfilmed skills: check in a fight.
