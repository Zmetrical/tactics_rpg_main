# Backlog: new statuses

The statuses the Vanguard and Sentinel reworks need (`docs/backlog/vanguard_skills.md`, `docs/backlog/sentinel_skills.md`), and the Rogue ideas below. **Built 2026-11-11:** Slow I to III, Vulnerable I to III, Challenged I to III, Guarded and Mending; from the Rogue ideas, Dragging I to III, Stiff Neck I and II, Flat-Footed I and II, Concealed, Lurking, Winded I and II, and Elusive; from the Ranger ideas, Sighted, Suppressed and Rattled I to III, Planted, Spotter, Spooked I to III, Long Eye, Trail and Closing In; from the Tempest ideas, Conductive I and II, Linked I and II, Insulated, Arcing, Pool, Pulse, Held Charge, Hollow Area, Arc, Charge, Thunder Orb, Ball Lightning, Thermal, Wind Wall, Wind Heading and Thick smoke (the last four removed with the Windwalker rework of 2026-11-14, which added Storm, Tailwind, Headwind and Airborne; Arcing and Charge removed with the Thunderer rework of 2026-11-15, which added Reverb I and II); from the Torrent ideas, Held I and II, Hardwater, Tidal Focus, Spring, Moat, Bound, Chilled I and II, Frozen III, Brittle I and II, Encased, Consume Wet, Frostbite mark, Ice block, Transfixed I to III, Washed Out I and II, Blinded, Halo, Lighthouse, Shaded Eyes, Burning I and II, Engulfed III, Spreading I and II, Scorched I and II, Fireproof, Firebreak and Consume Burning; from the Verdant ideas, Wilted I and II, Healing, Lifebond, Ward Seed, Empowered, Pollen and Grove; Snared I to III, Disarmed I and II, Tangled I and II, Briar Ward and Bramble patch; from the Tremor ideas, Petrified I to III, Sunk I and II, Ironhide, Earth Mantle, Stoneform, Stone (walls) and Raised ground; and, from the Tremor rework of 2026-11-12, Rooted, Burrowed, Hourglass Armor, Worked Ground, the tremor, tunnels and Bedrock Knock's ring; from the Frostbinder rework of 2026-11-12, Frost Shell and stuck shards. Ice block was removed with Ice Block. Unsteady, Shaken, Cracked, Fissure, Quake zone, Overhang and Stone Skin were built and then removed: no skill uses them any more. The other ideas are not built. The names and tiers are the owner's, from 2026-11-08; the numbers are Claude's proposal. The rules they follow are in `docs/combat/status_design.md`. This is the full list of new statuses.

The rules that matter most here:

- **A negative status carries its tier in its name** (rule 1): Slow II, Stunned III. Positive statuses have no tier and no numeral (rule 5).
- **Only stack payoffs put a negative status on** (rule 2). Ground and items still can.
- **A status never stacks with itself** (rule 2): the same or a lower tier does nothing, a higher tier replaces it.
- **A tier 3 status lasts one turn and needs 5 stacks** (rule 1), and has a boss version.

## Negative

| Status | Tier | Effect | Boss version | Comes from |
|---|---|---|---|---|
| Slow I | 1 | Each AP walks 1 tile less (at least 1), next turn | Same | Haymaker, Hamstring at 1-2 stacks; Killing Ground |
| Slow II | 2 | Each AP walks half as far, and Mobility skills cost 1 more AP, next turn. Replaces today's Slowed | Same | 3 Shred, as today; Break Open, Haymaker, Shockwave Slam, Hamstring at 3-4 |
| Slow III | 3 | Can't walk or use Mobility skills next turn. It can still attack, and others can still move it | Slow II | Haymaker, Hamstring at 5 |
| Vulnerable I | 1 | Takes 10% more damage from every hit, next turn | Same | Break Open, Skullsplitter at 1-2 stacks |
| Vulnerable II | 2 | Takes 20% more damage | Same | Skullsplitter at 3-4 |
| Vulnerable III | 3 | Takes 30% more damage | Vulnerable II | Skullsplitter at 5 |
| Challenged I | 1 | Deals 25% less to anyone but its challenger, until the end of its next turn. Today's Challenged | Same | Taunting Blow at 1-2 stacks; the Challenge weapon variant and items, as today |
| Challenged II | 2 | Deals 40% less to anyone but its challenger | Same | Taunting Blow at 3-4; Challenge |
| Challenged III | 3 | Can attack only its challenger on its next turn. If it can't reach it, it attacks no one | Challenged II | Taunting Blow at 5 |

- **Slow III is not Restrained I.** Restrained I gives attackers Advantage. Slow III only takes the walking away.
- **Vulnerable counts toward the +50% damage-percent ceiling** together with the attacker's item effects (`docs/direction/power_budget.md` rule 2), so it can't push one hit past it.
- **Challenged II's 40% is the damage-cut ceiling** (`DAMAGE_CUT_MAX`), which Challenged already counts toward. A higher number would break it.
- **Challenged by two units:** a unit has one challenger. A new Challenged replaces the old one, challenger and all, only at a higher tier.
- **Every tier of Challenged** makes the AI favour the challenger as a target, as today. On the player's units that part does nothing.
- **Vulnerable I overlaps Weakened** (-10% resist of the hit's type, from a consuming skill below 3 stacks). The Vanguard's payoffs use Vulnerable I in its place. Whether Weakened goes is open.

## Positive

| Status | Effect | Lasts | Comes from |
|---|---|---|---|
| Guarded | +4 Armor and +4 Barrier (was +10% resistance before 2026-11-13) | Through its next turn | Guardian Leap |
| Mending | Cut 2026-11-13: Shore Up gives +5 Armor Up for 3 turns instead (`docs/decisions/combat/2026-11-13-armor-barrier-as-resistance.md`) | | Shore Up |

- **Guarded counts toward the 90% resistance cap** (`RESISTANCE_MAX`). It is the owner's new status of 2026-11-08; the name is Claude's.
- **Mending** is from the owner's positive status ideas of 2026-11-07 (`docs/combat/status_design.md`, "Positive status ideas"). It works like the `armor_regen` item effect.
- Neither stacks with itself: the strongest counts, as rule 5 says.

## Rogue ideas

From the Assassin and Skirmisher brainstorms of 2026-11-08 (`docs/backlog/assassin_skills.md`, `docs/backlog/skirmisher_skills.md`). Ideas: the numbers are first guesses.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Dragging I / II / III | Bad status | I, II, III | Its next turn comes 10 / 20 / 40 ticks later. A boss gets Dragging II instead of III | Clipped Tendon |
| Stiff Neck I / II | Bad status | I, II | I: it turns at most once on its next turn. II: it can't turn at all on its next turn | Spoil the Guard |
| Flat-Footed I / II | Bad status | I, II | I: makes no opportunity attacks on its next turn. II: makes no reactions at all, opportunity attacks or instants | Slip the Reflex |
| Winded I / II | Bad status | I, II | Starts its next turn with 1 / 2 less AP | Knock the Wind Out |
| Hemorrhage I / II / III | Bad status | I, II, III | Loses 1 / 2 / 3 HP for each tile it walks, on its next turn | No skill yet |
| Concealed | Good status | None | Its walking draws no opportunity attacks, until it attacks or its turn ends. A unit that starts its turn in Smoke gets it, on both sides | Smokescreen, Vanish, Lurk |
| Elusive | Good status | None | Attacks against it have Disadvantage, through its next turn | Moving Target |
| Poised | Good status | None | Its next damaging skill this turn costs 1 AP less | No skill yet |
| Unseen | Good status | None | Enemies more than 2 tiles away can't target it, through its next turn | No skill yet |
| Stride | Mechanic | None | The tiles a unit has walked this turn. A skill that reads it names the count it needs | Running Shot, Build Speed, Moving Target |
| Spread | Mechanic | None | The different enemies a unit has hit this turn. A skill that reads it names the count it needs | Change of Prey, Keep the Beat |
| Leap | Mechanic | None | Moves straight to a tile without walking the tiles between, so it ignores their ground and draws no opportunity attacks | Shadowstep, Vanish |
| Anchor | Mechanic | None | A tile a skill marks; the unit returns to it for free later that turn | Pendulum |

- **Merged:** Unwary into Flat-Footed (both take reactions away), Bleeding into Hemorrhage, Faltering into Dragging, Fleet into Concealed, Momentum into Stride, Fresh Target into Spread, and Adrenaline into the Skirmisher's Keep the Beat.
- **Cut:** Numb (its "skills cost 1 more AP" is the game's Strained II), Patient (its skill was cut), Pinned (it is Slow III), Lead-Footed (Slow II already makes moving cost more) and Raking (no skill used it).
- **Winded** is the "-1 AP" half of the Shocked idea (`docs/combat/status_design.md`, "Negative status ideas"). If both get built, Shocked keeps only its -2 AC.
- **Elusive** gives what Obscured I gives, as a good status from a skill instead of from Smoke.
- **Concealed is ground, not a skill's status,** so the rule that only stack payoffs put statuses on still holds. It catches enemies standing in Smoke too.

## Ranger ideas

From the Deadeye and Pathfinder brainstorms of 2026-11-08 (`docs/backlog/deadeye_skills.md`, `docs/backlog/pathfinder_skills.md`). Ideas: the numbers are first guesses.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Suppressed I / II / III | Bad status | I, II, III | I: its attacks get -15% to hit on its next turn. II: its attacks have Disadvantage. III: it can't attack on its next turn; a boss gets Suppressed II instead | Suppressing Fire |
| Sighted I / II / III | Bad status | I, II, III | Attacks against it get +10% / +20% / +30% to hit, through its next turn | Sighted Shot |
| Rattled I / II / III | Bad status | I, II, III | I: its Instants deal one damage step less. II: it can use only 1 Instant a round. III: it can't use Instants until its next turn; a boss gets Rattled II instead | Foul the Reflex |
| Pierced I / II / III | Bad status | I, II, III | Its max Physical Armor is 2 / 4 / 6 lower until its next turn ends | No skill yet (Puncture was cut) |
| Spooked I / II / III | Bad status | I, II, III | It starts its next turn by stepping 1 / 2 tiles away from the Pathfinder, for free. III: it spends its whole move going away, but can still act; a boss gets Spooked II instead | Spooking Shot (Pathfinder) |
| Planted | Good status | None | +2 range on its shots, until it walks | Plant Your Feet |
| Spotter | Good status | None | The Deadeye's shots at enemies within 2 tiles of this ally get +10% to hit, through its next turn | Spotter's Call |
| Long Eye | Good status | None | Its Bow or Crossbow uses the maximum-range condition in place of its own | Lend an Eye (Pathfinder) |
| Hasted | Good status | None | +1 Move through its next turn. From the owner's positive ideas of 2026-11-07, at the owner's +1 | No skill yet (Lend Legs was cut) |
| Watched Back | Good status | None | Attacks against it from behind lose the "from behind" bonus: no +10% to hit, no Dagger Advantage | No skill yet (Pathfinder) |
| Settled | Mechanic | None | A unit is Settled while it has spent no AP on walking this turn | Unbroken Aim, Sidestep |
| Quarry | Mechanic | None | The enemy the Deadeye damaged last. It changes when the Deadeye damages another | Unbroken Aim |
| Sightline | Mechanic | None | The straight line of tiles from a unit to the first wall. Every unit on it is in the line | Removed 2026-11-15 with Bullseye Line |
| Seed | Mechanic (object) | None | A Thornweaver's 1-tile object, 30 ticks, walkable, at most 3; Sprout, Mass Sprout, Burrow Step and Harvest use it | Sow Seed, Seed Spit |
| Sap | Mechanic (object) | None | Sap on a tile that bursts at +6 ticks, or at once when its Thornweaver steps on it | Sap Blob |
| Swallowed / Cocooned | Mechanic | None | Off the board, held by a Thornweaver or Mender: it loses its turns and is digested or healed until put back | Pitcher Bloom, Cocoon |
| Walk cut | Mechanic | None | Its next walk stops after one tile, until its turn ends | Sap Blob, Reaching Vine, Spore Burst |
| Kindred link | Mechanic | None | A linked ally heals at its turn start while within 4 of the Mender, who has +2 Armor; the Mender's other heals heal it for half | Kindred Link |
| Feed | Mechanic | None | The Pyromancer's Bound: while it channels, a skill eats a tile of its fire within 2 and works from it; the last tile ends the channel | Flame Burst, Ember Pursuit, Pyre Lance |
| Burn stacks | Mechanic | None | Each fire hit on a Burning unit adds 1, at most 5 | The Pyromancer's fire |
| Combustible | Bad status | None | At 5 Burn stacks. The next fire hit on it explodes round it, radius 1, then 2 and 3 with its turns, allies too | Burn stacks |
| Kindled | Bad status | None | Counts as standing on fire for the Firebrand's Advantage | Kindle |
| Barrage | Good status | None | Until it walks, its shots hit up to 4-6 enemies in the 3-wide lane in front of it, nearest first, each for half | Barrage Stance |
| Barbed | Mechanic | None | For 12 ticks, the Pathfinder's hits on the unit build 1 more Armor Shred each, up to the skill's count | Barbed Tether |
| Prey | Mechanic (channel) | None | Prey Circuit's mark: stray arrows near it, then the dash and the finishing shot | Prey Circuit |
| Rebound tile | Mechanic | None | Boomerang Shot's tile: walk onto it before the turn ends to get the AP and Energy back and reset the cooldown | Boomerang Shot |
| Momentum | Mechanic | None | Hits this turn become +1 Move each on the next turn, up to the skill's count | Momentum |
| Drawn Time | Mechanic | None | A charged skill whose user picks how many ticks it charges, within a limit. Each extra tick adds damage, and the tile stays visible | Slow Draw |
| Trail | Mechanic | None | The tiles the Pathfinder walked this turn, until its next turn. Skills that read it say what it does | Escape Route, Trail Runner |
| Closing In | Mechanic | None | An enemy that ended a move within 2 tiles of an ally, nearer to it than it started | Overtake, Interdict Shot |
| Tether | Mechanic | None | A link between the Pathfinder and an ally, up to 4 tiles long | Tether |
| Overwatch | Mechanic | None | A unit ends its turn watching a lane the enemy can see. The first enemy to walk into it before the unit's next turn takes a reaction shot | No skill yet (the Overwatch skill was cut) |

- **Merged:** Stillness into Settled.
- **Cut:** Shortsighted and Unsettled (their skills were merged), Tracer, Dug In, Bank, Arc, Range Marker and Lit (no skill uses them).
- **Renamed away:** the brainstorm's Drained (loses Energy pips) clashes with the game's Drained state, a unit that has yielded 3 pips. No skill used it, so it is cut; a later Energy-draining status needs another name.
- **Sighted** raises hit chance, as Vulnerable raises damage: the party's two ways to focus one enemy.

## Tempest ideas

From the Windwalker and Thunderer brainstorms of 2026-11-08 and 2026-11-09 (`docs/backlog/windwalker_skills.md`, `docs/backlog/thunderer_skills.md`). Ideas: the numbers are first guesses. Channeled surfaces follow `docs/combat/skill_design.md`, rule 8.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Windswept I / II | Bad status | I, II | Every push or pull moves it 1 / 2 tiles farther, through its next turn | No skill yet (Unmoor was cut) |
| Anchored | Good status | None | It can't be pushed or pulled, through its next turn | No skill yet (Anchor was cut) |
| Thermal | Surface | None | Units standing on it count as one height higher. Both sides | Removed 2026-11-14 with Thermal (Windwalker rework) |
| Wind Wall | Surface | None | Enemies of its caster can't walk through it; allies can. Ranged attacks through it have Disadvantage, both ways | Removed 2026-11-14: Wind Wall is now a Bound skill on a storm |
| Tied smoke | Surface | None | Smoke that covers one unit's tile and the tiles around it, and moves with that unit | No skill yet (Cloak of Mist was cut) |
| Pulse | Mechanic | None | Every 10 ticks while a moving effect lasts, it acts once | Gust Front, Rolling Thunder |
| Conductive I / II | Bad status | I, II | Lightning that hits it also hits each enemy within 1 / 2 tiles of it, even on dry ground | Lightning Rod |
| Magnetized I / II | Bad status | I, II | At the end of its turn it is dragged 1 / 2 tiles toward the nearest other Magnetized enemy | No skill yet (Polarize is on the bench) |
| Insulated | Good status | None | Lightning passes it by, even in water, through its next turn | Faraday Veil |
| Arcing | Good status | None | Its next weapon strike also runs through the target's connected water, hitting every other unit in it, allies too | Removed 2026-11-15 with Borrowed Lightning (Thunderer rework) |
| Reverb I / II | Bad status | I, II | The next lightning hit on it rings again 10 ticks later, for 50% (I) or 100% (II) of that hit. The ring builds no stacks and rings no further. It ends after one ring or at the end of its next turn | Tuning Fork |
| Pool | Mechanic | None | A group of joined water tiles. Skills that name it hit or move all of it at once | Thunderhead, Ground Fault (both cut 2026-11-15; the water engine still uses joined tiles) |
| Held Charge | Mechanic | None | A charged spell that waits after its charge ends. The caster releases it as an Instant, or it lands by itself after a few more ticks. The marked tiles show the whole time | Removed 2026-11-15 with Thunderhead |
| Hollow Area | Mechanic | None | An area that skips its center tile | Eyewall |
| Arc | Mechanic | None | Lightning that jumps from a struck unit to the nearest other unit within 2 tiles, then on again, up to a set number of jumps. Needs no water | Arc Jump |
| Linked I / II | Bad status | I, II | Damage to it also deals 25% / 50% to the enemy it is tied to, through its next turn | Linked Current |
| Charge | Mechanic | None | Stored by ending a turn without casting lightning, up to 3. Spent all at once | Removed 2026-11-15 with Discharge (Thunderer rework) |
| Thunder Orb | Mechanic (object) | None | An orb that blocks its tile while its caster channels, then returns in a straight line to the caster | Thunder Orb |
| Ball Lightning | Mechanic (object) | None | An orb that hits every unit within 1 tile at the start of each enemy turn, for a set number of ticks | Removed 2026-11-15 with Ball Lightning |
| Spill | Mechanic | None | Damage past what kills a unit carries on as a fresh hit to the next enemy in the same water, nearest first | No skill yet (Cascade is on the bench) |
| Wind Heading | Mechanic | None | One wind direction for the whole board, shown on it. Effects that drift follow it | Removed 2026-11-14: Drift Bank follows its storm |
| Thick smoke | Surface | None | Smoke that nothing can target through. Units in it are Obscured I, like any smoke. Both sides | Removed 2026-11-14 with Fogbank |
| Storm | Mechanic (object) | None | A Windwalker wind object that grows or moves on its own clock and hits units on its tiles. Bound skills change it | Hurricane, Tornado, Convergence, Rolling Gust, Fan Gale, Orbit Guard, Gust Front |
| Tailwind | Good status | None | More Move, through its next turn | Tailwind |
| Headwind | Bad status | None | Its attacks that reach more than 1 tile reach 2 less (never below 1), through its next turn | Headwind |
| Airborne | Good status | None | Through its next turn: it walks over units and ground up to its glide tiles, melee can't target it, and it draws no opportunity attacks | Glide |

## Torrent ideas

From the Tidecaller brainstorm of 2026-11-09 (`docs/backlog/tidecaller_skills.md`). Ideas: the numbers are first guesses.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Held I / II | Bad status | I, II | I: stepping out of water costs it 2 AP a tile. II: it can't leave the water on its next turn | Undertow Hold |
| Hardwater | Good status | None | Physical hits on it are cut by its Barrier when that is higher than its Armor, through its next turn | Hardwater |
| Tidal Focus | Good status | None | Its next spell has Advantage against a Wet I target | Tidal Focus |
| Spring | Surface | None | Water on the caster's tile and the tiles around it, moving with the caster | Spring |
| Moat | Surface | None | A ring of water that skips its center tile. Both sides | Moat |
| Chilled I / II | Bad status | I, II | Its AC is 2 / 4 lower, through its next turn. A Frostbinder shard attack on it spends it and resets its cooldown | Freeze Solid; Chilled I from shatters, Winter Heart, Ice Stream and Spread the Frost, on a Wet I enemy only (it takes the Wet I) |
| Frozen III | Bad status | III | Loses its next turn; attacks against it have Advantage. A boss gets Chilled II instead | Freeze Solid |
| Brittle I / II | Bad status | I, II | The next physical hit on it deals 25% / 50% more | Brittle |
| Encased | Good status | None | Takes no damage from the next hit before its next turn, and skips that turn | Encase |
| Frost Shell | Good status | None | A shell with its own HP takes hits first; it can't be targeted from range, heals 1d4 at the start of every unit's turn, and skips its next turn | Frost Shell |
| Shards | Counter | None | Shards stuck in an enemy, up to 5; Shard Burst detonates them | Shard attacks |
| Consume Wet | Mechanic | None | Some skills end a target's Wet I for a bigger effect | Flash Freeze |
| Frostbite mark | Mechanic | None | A marked target; the next hit on it this round, from anyone, is one step up | Frostbite Mark |
| Ice block | Mechanic (object) | None | Blocks its tile until the channel ends | Ice Block |
| Bound | Tag | None | Usable only while channeling, from a tile of the caster's own channeled surface, without breaking the channel (`docs/combat/skill_design.md`, rule 8) | Most of the Tidecaller's skills |

## Cinder ideas

From the fire brainstorm of 2026-11-09, now the Pyromancer's pool (`docs/backlog/pyromancer_skills.md`). Ideas: the numbers are first guesses.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Burning I / II | Bad status | I, II | Takes 1 / 2 fire damage at its turn start, through 2 turns. The owner's Burning idea of 2026-11-07 | Ignite |
| Engulfed III | Bad status | III | Loses its next turn and takes 1d6. A boss gets Burning II instead | Ignite |
| Scorched I / II | Bad status | I, II | Takes 25% / 50% more fire damage, through its next turn | Scorch |
| Fireproof | Good status | None | Takes no fire damage, through its next turn | Fireproof |
| Kiln Skin | Good status | None | Takes 1 less damage per hit while standing on fire | No skill yet (Kiln Skin was replaced) |
| Ring of fire | Surface | None | Fire on the 8 tiles around the caster, moving with it. Both sides, except the caster | No skill yet (Ring of Fire was replaced) |
| Firebreak | Mechanic | None | The caster's fire can't be walked through by enemies | Firebreak |
| Spreading I / II | Bad status | I, II | At its turn start, its Burning spreads to 1 / all units next to it | Spreading Burn |
| Consume Burning | Mechanic | None | Some skills end a target's Burning for a bigger effect, like Consume Wet | Combust |

## Radiance ideas

From the Firebrand brainstorm of 2026-11-09 (`docs/backlog/firebrand_skills.md`). Ideas: the numbers are first guesses.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Transfixed I / II / III | Bad status | I, II, III | I: it turns to face the Firebrand at its turn start. II: and can't turn away until its turn ends. III: it loses its next turn, staring; a boss gets Transfixed II instead | Transfix |
| Sunburnt I / II | Bad status | I, II | Takes 1d4 / 2d4 at its turn start if it is facing the Firebrand | No skill yet (Sunburn is on the bench) |
| Washed Out I / II | Bad status | I, II | I: it can't get Advantage from its position (weapon conditions, behind, height). II: it can't get Advantage at all, through its next turn | Overexposure |
| Blinded | Mechanic | None | An ally facing the Firebrand when its light lands attacks with Disadvantage until it turns away. Proposed | All the Firebrand's light |
| Halo | Surface | None | Light on the tiles within 1 of the caster, moving with it. Nobody inside can be Obscured. Both sides | Halo |
| Lighthouse | Surface | None | A 5-tile beam of light from the caster that it turns 90 degrees once a turn. Nobody in it can be Obscured. Both sides | Lighthouse |
| Afterimage | Mechanic | None | Enemies facing a unit's old tile keep facing it after the unit moves | Afterimage |
| Beacon | Good status | None | The Firebrand's Bound skills may start from this ally's tile, through the Firebrand's next turn | No skill yet (Beacon is on the bench) |
| Shaded Eyes | Good status | None | Can't be blinded by the Firebrand's light, through its next turn | Shaded Eyes |

## Verdant ideas

From the Mender brainstorm of 2026-11-09 (`docs/backlog/mender_skills.md`). Ideas: the numbers are first guesses.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Wilted I / II | Bad status | I, II | Healing it receives is halved / does nothing, through its next turn. The owner's Decaying idea, softer | Wilt |
| Healing | Good status | None | Restores 1d4 HP at the start of each of its next 2 turns. From the owner's positive ideas of 2026-11-07 | Regrowth |
| Lifebond | Good status | None | Its hits restore 1 HP to it, through its next turn | Lifebond |
| Ward Seed | Good status | None | Can't gain a tier I bad status, through its next turn | Ward Seed |
| Snared I / II / III | Bad status | I, II, III | I: Restrained I. II: Restrained I, and it can't walk. III: bound fast, it loses its next turn; a boss gets Snared II instead | Snare (Thornweaver) |
| Disarmed I / II | Bad status | I, II | Its weapon attacks and weapon skills deal one die step less / can't be used, through its next turn. The owner's Atrophy idea | Disarm (Thornweaver) |
| Tangled I / II | Bad status | I, II | Tied to another enemy: when one walks, the other is dragged 1 / 2 tiles after it | Vine Link (Thornweaver) |
| Briar Ward | Good status | None | Walks through brambles freely and isn't Restrained by them, through its next turn | Briar Ward (Thornweaver) |
| Bramble patch | Surface | None | Channeled brambles: units standing in them are Restrained I. Both sides. Fire burns through them | Bramble Patch (Thornweaver) |
| Grove | Surface | None | Blooming growth: any unit ending its turn on it restores 1d4 HP. Both sides | Grove |

## Tremor ideas

From the Earthshaper brainstorm of 2026-11-09 (`docs/backlog/earthshaper_skills.md`). Ideas: the numbers are first guesses.

| Name | Kind | Tier | Effect | Used by |
|---|---|---|---|---|
| Petrified I / II / III | Bad status | I, II, III | I: each AP walks 1 tile less. II: it can't walk. III: turned to stone, it loses its next turn but takes half damage until then; a boss gets Petrified II instead | Petrify |
| Sunk I / II | Bad status | I, II | It counts as standing 1 / 2 height levels lower, through its next turn | Sink |
| Ironhide | Good status | None | +2 AC, through its next turn | Ironhide |
| Earth Mantle | Cut 2026-11-13: the skill gives Armor Up of half the ally's own Armor instead | | Earth Mantle |
| Stoneform | Good status | None | Takes half damage until its next turn, and can't walk on that turn | Stoneform |
| Stone pillar, Earthen wall | Surface | None | Nothing walks or sees through them. A unit on a pillar counts as one height higher. Both sides | Stone Pillar, Earthen Wall |
| Raised ground | Surface | None | Tiles one height level higher while the channel lasts. Both sides | Raise Ground |

## Building them

| Need | Where |
|---|---|
| Each status in `INFO` with its tiered name, a 4-letter short name and one sentence | `ui/inventory/status_text.gd` |
| The tiered names | `Tuning.STATUS_NAMES` in `scripts/battle/combat_tuning.gd` (the names in the game today already have numerals) |
| Slowed renamed to Slow II; Slow I and III added | `Unit.tiles_per_ap`, and Mobility skills' AP cost |
| Vulnerable added to the damage percent | `WeaponVariants.damage`, so the ceiling holds |
| Challenged tiers: 25%, 40%, and attack-only-the-challenger | `WeaponVariants.incoming` and the Battle's action list; the AI in `ai_brain.gd` |
| "Never stacks with itself, a higher tier replaces it" | `Unit.add_status`, which today keeps the longer of the two durations |
| Guarded and Mending kept out of `Tuning.BAD_STATUSES` | `scripts/battle/combat_tuning.gd` |
| The AI knowing what each is worth (`TIER_VALUE`) | `scripts/battle/ai_brain.gd` |
| Boss versions of Slow III, Vulnerable III and Challenged III | Where each status is put on |
