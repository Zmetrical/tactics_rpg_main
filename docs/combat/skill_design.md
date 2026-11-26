# Skill design

How to design a skill and what a skill may cost. This file is for designing only: every skill the game has is in `docs/combat/skill_list.md`, and how skills are learned and stored is in `docs/combat/skills.md`. This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/decisions/combat/2026-11-03-ap-energy-economy.md` and `docs/combat/action_points.md`: AP, Energy and cooldowns.
- `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`: instants and reactions.
- `docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`: magic's Advantage comes from its school's ground.
- `docs/decisions/combat/2026-11-03-weapon-identity.md`: skills keep their own aim but read the wielded weapon.
- `docs/direction/game_design_criteria.md`, section 5: classes and builds.

"The rules" are what the game does today. "Designing a skill" is the guide for making a good one. It is drawn from those rules, the criteria and the catalog's own patterns, written by Claude on 2026-11-07, and open to the owner's changes. The "Skill ideas" section is the owner's idea list of 2026-11-07; its verdicts are proposals, not decisions.

## The rules

### 1. Cost

| What | Rule |
|---|---|
| AP | 2 for a skill that deals damage, 1 for one that doesn't (`AP_ATTACK_COST`, `AP_BONUS_COST`). `Ability.ap_cost` can change it |
| Energy | `Ability.energy_cost`. The first pip must be the skill's type or the user's own; the rest can be any. Most skills cost 0 or 1 |
| Earning Energy | A skill that spent no Energy and lands on an enemy earns 1 pip, at most 1 per unit turn |
| Cooldown | 2 turns on average, 4 at most (`COOLDOWN_MAX`). Landing a tier 2 status adds 1, a tier 3 adds 2 |
| Memory | `memory_cost` 1 to 3 slots. A unit has 4 (the Mage 6), and gear can add more |
| Charge | Most spells charge: the target is chosen now, AP is paid now and never refunded, and the skill lands some ticks later. The caster dying cancels it |

### 2. Who can learn it

- A skill has one primary discipline and an archetype (`docs/combat/skills.md`, "Skill Attributes").
- It lists the ranks it needs. A hybrid lists two disciplines.
- A class sets its home disciplines. An outside discipline stops at rank 1, so a hybrid that needs rank 2 of an outside discipline is out of that class's reach.

### 3. What it reads

- **A physical skill needs a wielded weapon** from its list (`required_weapons`: `MELEE`, `BLADES`, `LIGHT`, `SHOTS`) and scales with that weapon's grade.
- **It keeps its own aim,** but reads the wielded weapon's condition and matchup.
- **Magic reads the ground:** a spell has Advantage when the target stands on its school's ground, whatever is in hand.
- **Shapes hit everyone in them, allies too,** and the caster never.

### 4. What it may do

Only what `SkillDef` already has, unless a new field is agreed (`docs/combat/skills.md`, "What a skill can do"): dice and damage type, area, charge, `apply_status`, `vs_status`, `ground`, `heals`, `cleanses`, `restores_armor`, `restores_barrier`, `consumes_stacks`, `instant`, `personal_to`, `required_weapons`.

### 5. It must earn its slot

- **No skill is a plain upgrade of another** (criteria C5). A stronger skill costs more AP, Energy, memory or cooldown, or asks for a position.
- **Every reachable skill has a use** somewhere (C5).
- **It touches another system** (T7, the roadmap's fit test): the ground, stacks, position, or the weapon. A skill that only deals damage is a weapon attack.
- **The forecast shows it.** Hit chance, damage, the status it would land and the pip it would earn are readable before committing (T3).
- **The AI can use it.** `scripts/battle/ai_brain.gd` scores every ability; a skill it can't score is one-sided.

### 6. Instants

- An instant is a skill category: 2 AP plus any Energy on your own turn.
- As a reaction it costs 1 AP more, plus any walking, and only in a reaction window.
- Attacker's side: an instant dealing damage of the window's stack type. Hit unit's side: a defensive instant.
- The current list is in the reactions decision.

### 7. Statuses and tiers

Owner's rules of 2026-11-08, set with the Vanguard rework. `docs/backlog/vanguard_skills.md` is the worked example: read it before designing a skill set.

- **Only a stack payoff puts a negative status on,** in every archetype. Every other skill may read a status (Lunge's bonus against Restrained I), but never puts one on. Statuses are named with their tier (Restrained I, Slow II, Stunned III; `docs/combat/status_design.md`, rule 1). A payoff's statuses are set by how many stacks it spends, in a stack table on its row. The ground and items still put statuses on as before (water makes Wet, an item's hits make Rusted), and so does a channeled surface (rule 8). Buffs on allies are positive statuses and are not limited.
- **A skill does what its idea says, and no more.** Don't add a rider, a bonus or a second effect to make it worth its cost. A plain skill is fine; the player is underpowered on purpose (`docs/direction/power_budget.md`).
- **A tier upgrades one thing.** Each tiered skill names the one number its tiers raise: its damage, or its tiles, targets, range or reach. Kinetic Blast's tiers raise the share the units behind take, not that and the area too. Tier 3 adds nothing tier 2 lacks except a bigger number of the same thing.
- **A tier never changes the status.** The stacks spent decide it, never the tier, so a tier never buys a Stun.
- **Tier costs:** +1 Energy a tier. A weapon strike's Base costs 0 Energy and earns Energy like a weapon attack; its tiers cost 1 and 2 and earn none.

### 8. Ground is channeled

Owner's design of 2026-11-08 (`docs/decisions/combat/2026-11-08-channeled-ground.md`). A charged skill waits before it lands; a Ground skill lasts after it lands. Both show on the tick timeline.

- **A Ground skill is a channel.** Its surface lasts while the caster channels, up to a set number of ticks, then is gone. The tier raises the number of ticks.
- **Other skills may channel too** (2026-11-09, for the owner's Thunder Orb). Every rule below holds for them; a Ground skill always channels.
- **While channeling, the caster can't act:** no attacks, spells, item actives, reactions or Instants. It can still walk. It may stop channeling at the start of its own turn and act normally.
- **The channel breaks** when the caster dies, or is Stunned III or Silenced III. Reaching the caster is the enemy's answer.
- **One channel at a time** per caster.
- **Bound skills are the exception to "can only walk"** (owner, 2026-11-09). A Bound skill can be used only while you channel, starts from a tile of your own channeled surface (its range counts from there), and doesn't break the channel. A Bound Instant can be used as a reaction while you channel; other reactions and Instants still can't. Bound is water's way of attacking first; other schools may get Bound skills later.
- **Ground affects both sides.** What a surface does depends on the surface. Damage is a small fixed amount, 1d4 at most, because a Ground skill shapes where units go. A unit standing in it may have the surface's own tier I status (Wet I in water, Obscured I in smoke).
- **Every duration is in ticks,** map ground included.
- **No traps.** A surface is there for everyone to see from the moment it lands.

## Skill categories

Owner's criteria of 2026-11-07. Every skill has **one category**, which is its job, and any number of **tags**, which say how it is delivered. An archetype's identity is the mix of categories its skills come from.

### Categories

| Category | Its job | Examples | Pays with |
|---|---|---|---|
| **Weapon strike** | Damage through the wielded weapon: its dice, form and condition, plus a twist | Lunge, Haymaker, Kinetic Blast | AP and cooldown, 0 Energy; earns Energy |
| **Spell** | Magic damage with its own dice, reading the ground | Flame Arc, Glacial Spike | AP and Energy |
| **Displacement** | Moves other units, mostly enemies: push, pull, drag, throw, shove, or an ally into place | Chain Drag, Explosive Breach, Hip Toss, Anchor Toss | Energy, tiers |
| ~~Impairment~~ | **Retired 2026-11-08** (rule 7): putting a bad status on is a stack payoff's job. Its skills become stack payoffs | Was: Hamstring, Stagger, Death Mark | |
| **Stack payoff** | Spends Armor Shred or Fracture for a status, by its stack table (rule 7) | Break Open, Skullsplitter, Haymaker | Cooldown, and the stacks it spends |
| **Ground** | Makes a surface by channeling it (rule 8): it lasts while the caster channels, then is gone. No traps | Wall of Flame (example) | Energy, and the caster's turns while it channels |
| **Mobility** | Moves yourself: leap, dash, step, slip away | Pounce, Overrun | Energy |
| **Restore** | Heals, refills Armor or Barrier, cleanses | Mend, Brace, Cleanse | Energy, cooldown |
| **Buff** | A good status or stat mods on yourself or an ally | Battle Hymn, Stone Skin | Energy |
| **Guard** | Protects an ally: takes hits for it, draws attacks, steps in front | Challenge, Take the Place | Energy |
| **Tempo** | Changes turns and resources: SPD, delay, AP or Energy for allies | Stagger's SPD cut, Rally | Energy |
| **Denial** | Punishes enemies for entering, leaving or staying in an area | None yet | Energy |

The examples show the idea; a skill may fit a category without matching one of them.

- **Damage lives in Weapon strike and Spell.** Every other category deals no damage, or a small fixed amount (1d4).
- **Control lives in Energy.** Displacement, Ground, Mobility, Guard, Tempo and Denial cost Energy, and may be tiered.
- **A weapon strike uses the weapon:** its dice and bonus, its form (the Axe's arc, the Spear's line, the Mace's push) and its condition. A die step up is +2 sides.

### Tags

| Tag | Meaning |
|---|---|
| Area | Hits a radius, a line or an arc, allies too |
| Charged | Lands some ticks later, so the enemy sees it coming |
| Tiered | Tier 2 and 3 for +1 Energy each. Each tier raises the skill's one named number, and never changes its status (rule 7) |
| Instant | Also usable as a reaction |
| Bound | Usable only while you channel, starting from a tile of your channeled surface, and doesn't break the channel (rule 8). "Bound, Instant" is also usable as a reaction while you channel |
| Hybrid | Two categories in one skill. It pays both ways: Energy, and smaller damage than a pure weapon strike |

### Archetype profiles

Each archetype has primary categories (most of its skills), secondary ones (a few) and rare ones (almost none). A new skill for the archetype comes from its primary or secondary categories; one from a rare category needs a reason in its notes.

| Archetype | Primary | Secondary | Rare |
|---|---|---|---|
| Vanguard | Displacement, Stack payoff | Weapon strike (Area), Mobility | Restore, Guard, Buff |
| Sentinel | Guard, Stack payoff (in place of Impairment, 2026-11-08; `docs/backlog/sentinel_skills.md`) | Denial, Weapon strike (answering hits), Restore | Displacement, Mobility |

The other archetypes get their profile when their line's skill set is redone.

**Inside a profile, no two skills do the same job.** For movement, each skill moves something different. The Vanguard's control set (2026-11-07): Chain Drag pulls the enemy toward you, Run Down drags it with you, Overrun takes you through enemies, Explosive Breach pushes enemies away, Part the Sea shoves them sideways, Hip Toss throws one over you, and Anchor Toss moves an ally.

## Designing a skill

**How to read the tables in this guide.** A table headed "in the game" or "today", or that says it is the full list, holds everything the game has now. Every other table of names is examples: it shows the idea, and a new design may use anything that follows the rule above it.

Work through these in order. Each one is a question to answer in the skill's row before it goes in the catalog.

### 1. Start from the archetype's job

A skill does its archetype's job, so two skills from different archetypes play differently. The jobs come from `scripts/skills/discipline.gd`, in the game's terms. The job is the rule. "What it plays with" is what the archetype uses today, not a limit: a new skill may bring a new tool, as long as it does the job.

**Each archetype has an identity: the idea a skill is designed toward** (owner, 2026-11-08). It is a role in a team fight, borrowed from team-fight games, and it is a way to think, not a description to copy onto a card or a rule to check against. Ask "would this archetype do this?" and take the role's verbs (engage, peel, catch, poke, finish), never another game's abilities. The game's own rules still decide what a skill may do: no wide tier 3 statuses, no invulnerability past the 40% damage cut, and "escaping before the enemy reacts" means acting and walking away in the same turn.

Every archetype has its own identity, never shared: two archetypes may share a role (two bursts, two utilities), but each row says what sets it apart from the nearest one. One row per archetype, the full list.

| Discipline / archetype | Identity | Unlike its nearest |
|---|---|---|
| Warrior / Vanguard | The engager and diver: starts the fight and drags enemies where it wants them | The Sentinel waits for the fight; the Vanguard starts it |
| Warrior / Sentinel | The warden: peels for allies, takes their hits, punishes enemies that come close | The Vanguard moves enemies; the Sentinel moves itself in front of them |
| Rogue / Assassin | In and out: kills one fragile target from the right spot, then gets away | The Skirmisher hits every turn; the Assassin waits for the one hit that counts |
| Rogue / Skirmisher | Hit-and-run: cheap hits every turn, never standing still. Open: the duelist reading | The Assassin picks one target; the Skirmisher wears down whoever is near |
| Ranger / Deadeye | The marksman: stays put and deals high damage | The Pathfinder moves to win; the Deadeye wins by not moving |
| Ranger / Pathfinder | Mobility and peeling: never stays in one place, and keeps enemies off its allies | The Windwalker moves others; the Pathfinder moves itself and shoots enemies off its allies |
| Tempest / Thunderer | Burst across many by aiming: long bolts, drawn paths, bounces, growing chains and strikes on the tick timeline. It needs no water or smoke | The Frostbinder bursts one target; the Thunderer bursts a group |
| Tempest / Windwalker | Utility: plants storms that move on their own and steers them, moving units with wind | The Pathfinder moves itself; the Windwalker moves everyone else |
| Torrent / Tidecaller | The protector through water: shields allies with Barrier and soaks enemies Wet for others | The Mender heals HP; the Tidecaller prevents the damage, and sets up |
| Torrent / Frostbinder | Shards from range: hits one target and shatters around it, chilling what is Wet, and resets its cooldowns on the Chilled; held ice it drops when an ally builds Fracture (owner, 2026-11-12) | The Thunderer chains enemy to enemy; the Frostbinder shatters out from one |
| Cinder / Firebrand | The duelist mage: no ground and no channel; it fights at an exact distance so the enemy stands on the Sweet Spot, with orbs that extend and detonate its spells (owner, 2026-11-15) | The Pyromancer is fire on the ground, from afar; the Firebrand is a shape in front of it, up close |
| Cinder / Pyromancer | The burner: fire on the ground that its Bound skills eat (Feed), Burning that stacks to Combustible, and big fire shapes from afar (owner, 2026-11-15) | The Firebrand is a shape up close that wants the fire burning; the Pyromancer eats it |
| Verdant / Mender | The enchanter: heals, cleanses and buffs | The Tidecaller shields before the hit; the Mender mends after it |
| Verdant / Thornweaver | The catcher: roots one enemy in vines and holds it for the party | The Earthshaper blocks the way; the Thornweaver grabs the unit |
| Tremor / Earthshaper | Terrain and disengage: raises stone to block paths and hardens allies | The Quakebreaker breaks the ground; the Earthshaper builds it |
| Tremor / Quakebreaker | The caster-breaker: quakes that tear the ground and Fracture the casters on it | The Thunderer kills groups; the Quakebreaker silences the enemy's magic |

| Discipline / archetype | Its job | What it plays with |
|---|---|---|
| Warrior / Vanguard | Go in first: reach a target, hit an area, start the Armor Shred | Reach, area, Restrained, leaps, Slowed |
| Warrior / Sentinel | Hold a tile: answer attacks, open the enemy for allies, refill an ally's Armor | CON, Exposed, Armor, pushes, Challenged, turn order |
| Rogue / Assassin | Burst one target from the right spot | The weapon's condition, Exposed |
| Rogue / Skirmisher | Cheap hits that keep the unit moving | Low cost, short cooldown, the Dagger's walk-away |
| Ranger / Deadeye | Hit hard from far away | Range, height, the Bow and Crossbow conditions |
| Ranger / Pathfinder | Mobility and peeling: keep moving, and keep enemies off its allies | Its own movement, shots at enemies that close in, Overwatch |
| Tempest / Thunderer | Lightning: paths, bounces and chains | Lightning steered by the caster: paths, bounces, chains and delayed strikes (owner's rework, 2026-11-15) |
| Tempest / Windwalker | Storms that move on their own, and the wind to steer them and the units in them | Wind, storms, smoke |
| Torrent / Tidecaller | Soak targets Wet, shield allies with Barrier | Wet, water, Barrier |
| Torrent / Frostbinder | Shards, Chilled resets, held ice: finish what is Wet | Wet into Chilled, shards stuck in enemies, Fracture thresholds |
| Cinder / Firebrand | Sweet Spot shapes up close, and orbs | Distance, Sweet Spots, orbs, standing on fire (`docs/decisions/combat/2026-11-15-firebrand-rework.md`) |
| Cinder / Pyromancer | Fire walls, Feed, Burning and Combustible | Fire, channeled fire, Burning, Burn stacks (`docs/decisions/combat/2026-11-15-pyromancer-rework.md`) |
| Verdant / Mender | Heals, Cleanse and buffs for allies | Healing, Cleanse, buffs |
| Verdant / Thornweaver | Brambles and vines: Restrain and hold the ground | Brambles, Restrained |
| Tremor / Earthshaper | Rubble and stone: shape the grid, harden allies | Rubble, buffs |
| Tremor / Quakebreaker | Quakes and Fracture: break the ground and the casters on it | Fracture, area, charge |

The blurbs also name jobs with no skill yet, because the effect isn't built: Sentinel's intercepts (Challenge is its taunt), Assassin's stealth, Skirmisher's vaults and shoves, Pathfinder's Overwatch, Tempest's updrafts, Tremor's pillars. Windwalker and Frostbinder have the fewest skills (owner's second archetypes of 2026-11-07), so they come first when the Mage line's set is redone. A skill for one of these needs the effect first ("The rules", rule 4).

### 2. It asks the player one question

Before the numbers, write the question the skill asks. If the answer is always "the nearest enemy", the skill is a weapon attack. The questions below are common ones, as examples; any real choice counts.

| Question | Example |
|---|---|
| Where do I stand? | Backstab: behind the target, for the Dagger's condition |
| Who do I hit? | Death Mark: which enemy the party should finish |
| How close are my allies? | Flame Arc: it burns them too |
| Where will they be later? | Pyre Burst: it lands 6 ticks after it is cast |
| What ground is there? | Static Field: everyone in the water joined to the tile |
| What did we set up? | Glacial Spike: was the target made Wet first? |

### 3. Setup and payoff

A setup skill makes the target or the ground ready; a payoff spends it. Each school should have at least one of each, and the pairs are named in the skill's notes.

The table shows the pairs in the game today, as examples, not the only ways. A setup can be any status, surface, stack, position or buff a later action reads, and a payoff is anything that reads it. A new status or surface (`docs/combat/status_design.md`) makes new pairs possible.

| Setup | Payoff | Through |
|---|---|---|
| Drench, Frost Dart, Steam Burst, water ground | Glacial Spike, Storm Surge (x1.5 against Wet) | Wet |
| Water ground | Static Field (hits everyone in joined water) | The ground |
| Oil Flask | Flame Arc, Pyre Burst, any fire | Fire races through oil |
| Death Mark, Anchor Smash, Shield Bash | Any attack | Exposed: Advantage |
| Snare Shot, Thorn Lash, Vine Snare, Mudslide, Shockwave Slam | Any attack | Restrained: Advantage |
| Any damaging skill (stacks) | The skills in `SkillCatalog.CONSUMERS` | Armor Shred or Fracture: tiers 2 and 3 |

- **A payoff across disciplines is good.** It makes two units of the party plan together.
- **A payoff with no setup in reach is dead.** If only a class that can't learn the setup can learn the payoff, change one of them.

### 4. The power budget

A skill gets power from some levers and pays with others. Add a power lever, add a cost lever. The table lists the levers the game has today. A new lever is fine if it is a real gain or a real cost the player can see.

| Power | Cost |
|---|---|
| Bigger dice | More AP (2, rarely 3) |
| Area (radius 1 or 2) | Energy (0 to 3) |
| Range | Longer cooldown (up to 4) |
| A status, and its turns | More memory (up to 3) |
| Leaving ground | A charge, so the target can walk out |
| Spending stacks for a tier | A save instead of an attack, or lower accuracy |
| No roll (sure hit) | Hitting allies too |
| Being an instant | A weapon group it needs, or a position |

The catalog's own pattern, read on 2026-11-07. It is a starting point for a new skill's numbers, observed and not a limit: a skill may break it if its cost or condition pays for it.

| Kind | Energy | Memory | Cooldown | Dice |
|---|---|---|---|---|
| Rank 1 | 0, sometimes 1 | 1 | 1 or 2 | 1d4 to 2d6 |
| Rank 2 | 1 to 3 | 2 or 3 | 2 to 4 | 1d8 to 3d8, or a status or area |
| 3 Energy (Headshot, Pyre Burst, Rending Quake) | 3 | 3 | 4 | The biggest in their discipline |
| Hybrid | 1 or 2 | 2 | 3 | Rank 2 size, plus a cross-school effect |
| Instant | 0 or 1 | 1 | 2 or 3 | 1d6 to 1d8, or a refill or buff |
| Personal | 0 | 1 | 1 or 2 | A rank 1 skill with one twist |
| AP 1 | 0 or 1 | 1 | 1 to 3 | 1d4 to 1d6: setup, not damage |

### 5. Pick the roll

| Roll | Use it for | Why |
|---|---|---|
| Attack (d20 against AC) | One target, most physical skills | It reads AC, the weapon's condition and the forecast's hit chance. It can miss |
| Save (the target's d20) | Areas and big magic | A passed save still takes half, so an area never misses everyone. A met condition makes the save worse |
| Sure hit | Small setup and support: 1d4 to 1d6, statuses, heals, buffs | It is the setup's reliability. Never on a big hit |

### 6. Charge is a cost the enemy can see

- **Charge a skill that hits big or wide,** or one that should give the enemy time to answer. Today's charged skills wait about 5 to 8 ticks (Gale Lance 5, Storm Surge 5, Pyre Burst 6, Steam Burst 6, Static Field 7, Glacial Spike 8, Rending Quake 8). Briar Trap's 4 is a trap's delay.
- **A tile lock** hits whoever stands there when it lands. **A unit lock** follows the unit and is cancelled if it dies.
- **The lock shows on the board,** so the enemy can walk out. A charged skill is a puzzle about where they will be, not a slower attack.

### 7. Allies are in the way

- Areas and shapes hit everyone in them, allies too. The card says so ("Allies and the caster are caught too" on fire).
- That is a cost, not a bug: it makes where the party stands a decision (criteria T1).
- A status rider may land on enemies only ("Enemies hit are Restrained"). Say it on the card.

### 8. Build-variety tests

Adapted from `docs/inventory/item_design.md` rule 6. A rank 2, hybrid or 3-Energy skill must pass all of them. A rank 1 skill may be a plain tool, but must touch one other system. The tests are the rule; the Passes and Fails columns are one example each.

| Test | What it means for a skill | Passes | Fails |
|---|---|---|---|
| It changes a decision | Where you stand, who you hit or when you act | Backstab wants you behind | Skirmish Cut: a cut for damage |
| It touches another system | The ground, stacks, a status, the weapon's condition, or an ally | Static Field reads joined water | A bigger number with nothing else |
| It plays differently per weapon | A physical skill reads the wielded weapon's condition and matchup, so two families use it differently | Leaping Strike with a Spear or an Axe | One that ignores the weapon |
| It pairs | It is a setup or a payoff (guideline 3) | Drench and Glacial Spike | A skill that sets up nothing and spends nothing |
| Nothing is strictly better | It beats its neighbours somewhere, by cost, range, area or roll | Aimed Shot (cheap, 8 range) against Headshot (3 Energy, 2d8) | Same cost, more damage |
| It has a cost | Guideline 4: a power lever paid with a cost lever | Pyre Burst: 3 Energy, a charge, and allies burn | A big area for 0 Energy and cooldown 1 |
| The enemy can see it | Its lock, its ground and its status show on the board and in the forecast | Pyre Burst's locked tile | A hidden effect |
| The AI can use it | `ai_brain.gd` can score it, so enemies with it play it | Every catalog skill today | An effect the brain can't score |

### 9. The card

- One sentence, with `{dmg}` for the damage and the game's own terms, such as Armor Shred, Fracture, Wet, Exposed, Restrained and the surface names.
- Name the status and its turns: "Restrained for 1 turn".
- Say who it catches: "every unit within 1 tile", "enemies hit", "allies and the caster are caught too".
- Put only numbers on the card that the code holds (`SkillDef`), so they can't drift.

### 10. Power budget

The player is underpowered on purpose, and a skill is one of the pieces a combination is built from (`docs/direction/power_budget.md`). So:

- **Alone, a skill is about a weapon attack's worth for its AP.** A rank 1 skill that deals damage lands near a weapon hit for 2 AP (about 1d8+1 at T1). A rank 2 or 3-Energy skill may deal more only with the costs in guideline 4: Energy, a charge, a longer cooldown, a save, or allies in the way.
- **Its power comes from what it sets up or pays off** (guideline 3), not from its dice. A payoff's bonus counts toward the ceilings in `power_budget.md` rule 2 together with every item that adds to the same hit.
- **It never skips a mechanic** (`power_budget.md` rule 3): no damage straight to HP, no sure hit on big dice, no tier 3 status without 5 stacks or a combination, no Energy made without hitting.
- **A skill with an item hook** (Ember Edge, Spellsurge Crown, Overwound Spring, Spectrum Prism...) is checked with that item in its worst case, as in `power_budget.md` rule 5.
- **Numbers to start from:** the catalog pattern in guideline 4 and the scale table in `docs/combat/stats_design.md` section 6.

## Skill ideas

| Idea | In the game's terms | Verdict |
|---|---|---|
| Delay | A hit pushes the target's next turn later on the charge timeline, by a number of ticks | Fits: turn order is already the charge timeline. As a status it is Delayed (`docs/combat/status_design.md`) |
| Action Advance | An ally's next turn comes sooner, by a number of ticks | Fits. It needs a limit, such as "not past the caster's own next turn", or two units can loop |
| Swap | Trade places with an ally or an enemy in range | Fits: it puts a unit onto ground, so it meets the surfaces. It is movement, not a teleport, if it needs a clear line |
| Pull (Hook) | Drag a unit 1 or more tiles toward you | Fits: the reverse of the Mace's push, using the same bump rule. Pulling onto fire meets the ground |
| Consume | Spend a surface under the target or yourself for an effect, such as fire for the next skill's damage | Fits: it uses the ground and a skill |
| Anchor | The skill works only while you stand on a given surface | Fits, as the skill's own condition. Magic's Advantage already reads the target's ground, so make this the caster's |
| Hit-and-run (Pivot) | After the attack, a free walk of up to 3 tiles away | Fits as a skill or a T3 weapon effect. The Dagger's form already lets it walk away without an opportunity attack. "Behind full cover" needs cover, which the game doesn't have |

Not built and already listed in `docs/combat/skills.md`: Taunt and intercept, stealth, Overwatch, updrafts, leaps as skills. "Shove and knock off ledges" is undecided in the roadmap, so Pull and Swap off a ledge wait for that answer.

## Adding a skill

1. **Write its row** in `SkillCatalog._rows()` (`scripts/skills/skill_catalog.gd`): discipline, archetype, requirements, dice, AP, Energy, cooldown, memory, effect sentence, and its extras.
2. **Check rule 5:** what it costs that its neighbours don't, and which system it touches.
3. **A new effect** needs a `SkillDef` field, its rule in the Battle, its forecast line, AI scoring and a test.
4. **A spell with aim steps or tiers** is a `SpellDef` with a behaviour: `docs/combat/spell_system.md`, "Adding a spell".
5. **Read the card** on the hotbar and in the Skills tab.
