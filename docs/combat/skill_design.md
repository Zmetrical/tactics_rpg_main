# Skill design

How to design a skill, what a skill may cost, and every skill the game has. How skills are learned and stored is in `docs/combat/skills.md`. This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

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

- **Only a stack payoff puts a negative status on,** in every archetype. Every other skill may read a status (Lunge's bonus against Restrained), but never puts one on. A payoff's statuses are set by how many stacks it spends, in a stack table on its row. The ground and items still put statuses on as before (water makes Wet, an item's hits make Rusted). A skill that wants a status without stacks lays the ground that gives it. Buffs on allies are positive statuses and are not limited.
- **A skill does what its idea says, and no more.** Don't add a rider, a bonus or a second effect to make it worth its cost. A plain skill is fine; the player is underpowered on purpose (`docs/direction/power_budget.md`).
- **A tier upgrades one thing.** Each tiered skill names the one number its tiers raise: its damage, or its tiles, targets, range or reach. Kinetic Blast's tiers raise the share the units behind take, not that and the area too. Tier 3 adds nothing tier 2 lacks except a bigger number of the same thing.
- **A tier never changes the status.** The stacks spent decide it, never the tier, so a tier never buys a Stun.
- **Tier costs:** +1 Energy a tier. A weapon strike's Base costs 0 Energy and earns Energy like a weapon attack; its tiers cost 1 and 2 and earn none.

## Skill categories

Owner's criteria of 2026-11-07. Every skill has **one category**, which is its job, and any number of **tags**, which say how it is delivered. An archetype's identity is the mix of categories its skills come from.

### Categories

| Category | Its job | Examples | Pays with |
|---|---|---|---|
| **Weapon strike** | Damage through the wielded weapon: its dice, form and condition, plus a twist | Lunge, Haymaker, Kinetic Blast | AP and cooldown, 0 Energy; earns Energy |
| **Spell** | Magic damage with its own dice, reading the ground | Flame Arc, Glacial Spike | AP and Energy |
| **Displacement** | Moves other units, mostly enemies: push, pull, drag, throw, shove, or an ally into place | Chain Drag, Explosive Breach, Hip Toss, Anchor Toss | Energy, tiers |
| ~~Impairment~~ | **Retired 2026-11-08** (rule 7): putting a bad status on is a stack payoff's job. Its skills become stack payoffs, or lay ground that gives the status | Was: Hamstring, Stagger, Death Mark | |
| **Stack payoff** | Spends Armor Shred or Fracture for a status, by its stack table (rule 7) | Break Open, Skullsplitter, Haymaker | Cooldown, and the stacks it spends |
| **Ground** | Makes, changes or uses a surface; traps | Oil Flask, Drench, Briar Trap | Energy |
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

| Discipline / archetype | Its job | What it plays with | Built today |
|---|---|---|---|
| Warrior / Vanguard | Go in first: reach a target, hit an area, start the Armor Shred | Reach, area, Restrained, leaps, Slowed | Lunge, Hamstring, Shockwave Slam, Pounce, Break Open, Haymaker, Run Down, Skullsplitter |
| Warrior / Sentinel | Hold a tile: answer attacks, open the enemy for allies, refill an ally's Armor | CON, Exposed, Armor, pushes, Challenged, turn order | Shove, Anchor Smash, Stagger, Pin Down, Punish, Challenge, Take the Place, Counter Cut, Brace |
| Rogue / Assassin | Burst one target from the right spot | The weapon's condition, Exposed | Backstab, Death Mark |
| Rogue / Skirmisher | Cheap hits that keep the unit moving | Low cost, short cooldown, the Dagger's walk-away | Skirmish Cut, Sidearm Shot, Opening Slash |
| Ranger / Deadeye | Hit hard from far away | Range, height, the Bow and Crossbow conditions | Aimed Shot, Headshot, Pin Shot |
| Ranger / Pathfinder | Control the grid: where enemies can stand and walk | Traps, oil, Restrained | Snare Shot, Briar Trap, Oil Flask |
| Tempest / Thunderer | Lightning through water, and chains of it | Lightning, water, charge | Static Field, Spark, Storm Surge |
| Tempest / Windwalker | Wind and smoke: pushes, moving, the longest reach | Wind, smoke, range | Gale Lance |
| Torrent / Tidecaller | Soak targets Wet, shield allies with Barrier | Wet, water, Barrier | Drench, Water Ward, Frost Dart |
| Torrent / Frostbinder | Ice and cold: finish what is Wet | Cold, ice, payoffs against Wet | Glacial Spike, Ice Shard |
| Cinder / Firebrand | Close-range fire: sweeping arcs and flame around you | Fire, area, allies in the way | Flame Arc, Flash, Ember Lash |
| Cinder / Pyromancer | Fire on the ground: through oil, spreading, burning tiles | Fire, oil, charge | Pyre Burst, Cinder Dart, Steam Burst |
| Verdant / Mender | Heals, Cleanse and buffs for allies | Healing, Cleanse, buffs | Mend, Cleanse, Battle Hymn, Soft Mend |
| Verdant / Thornweaver | Brambles and vines: Restrain and hold the ground | Brambles, Restrained | Thorn Lash, Vine Snare, Thorn Flick, Thorn Touch |
| Tremor / Earthshaper | Rubble and stone: shape the grid, harden allies | Rubble, buffs | Stone Skin, Stone Fist, Mudslide |
| Tremor / Quakebreaker | Quakes and Fracture: break the ground and the casters on it | Fracture, area, charge | Seismic Jolt, Rending Quake, Ground Snap |

The blurbs also name jobs with no skill yet, because the effect isn't built: Sentinel's intercepts (Challenge is its taunt), Assassin's stealth, Skirmisher's vaults and shoves, Pathfinder's Overwatch, Tempest's updrafts, Tremor's pillars. Windwalker and Frostbinder have the fewest skills (owner's second archetypes of 2026-11-07), so they come first when the Mage line's set is redone. A skill for one of these needs the effect first ("The rules", rule 4).

### 2. It asks the player one question

Before the numbers, write the question the skill asks. If the answer is always "the nearest enemy", the skill is a weapon attack. The questions below are common ones, as examples; any real choice counts.

| Question | Example |
|---|---|
| Where do I stand? | Backstab: behind the target, for the Dagger's condition |
| Who do I hit? | Death Mark: which enemy the party should finish |
| How close are my allies? | Flame Arc: it burns them too |
| Where will they be later? | Briar Trap: it springs a few ticks after it is laid |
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
| The enemy can see it | Its lock, its ground and its status show on the board and in the forecast | Briar Trap's tile | A hidden effect |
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

### Where the catalog falls short today

Read against this guide on 2026-11-07, to fix when skills are next tuned:
- **Only damage, with no question:** Skirmish Cut, Sidearm Shot, Headshot, Quick Shot, Low Stab, Snap Shot, Cinder Dart, and the damage instants (Pin Shot, Spark, Counter Cut, Ice Shard, Thorn Flick, Ground Snap). Haymaker is a plain big hit on purpose: its question is "do I have Advantage?" They read the weapon's condition, but nothing else asks a question.
- **Put a status on without being a stack payoff (rule 7, 2026-11-08):** Hamstring, Shockwave Slam, Pin Down, Shield Bash (Restrained or Exposed); Death Mark (Exposed); Snare Shot, Briar Trap, Thorn Volley (Restrained); Drench, Frost Dart, Steam Burst (Wet); Thorn Lash, Mudslide (Restrained). Each becomes a stack payoff, lays ground that gives the status (Drench making water, as the ground already makes Wet), or loses the status. Anchor Smash and Vine Snare already spend stacks.
- **Fixed in the Warrior rework (2026-11-07):** Leaping Strike became Lunge (a Restrained payoff), Iron Rebuke was cut, Pounce really leaps, and the Sentinel got Challenge and Take the Place as protector skills.

## Skills in the game

Every skill in `SkillCatalog._rows()` (`scripts/skills/skill_catalog.gd`), read from the code on 2026-11-07, after the Fighter line's rework (`docs/decisions/combat/2026-11-07-warrior-skills.md`). When this list and the code disagree, the code wins: fix this list. Numbers are first-pass values.

How to read the columns:
- **Needs:** the discipline ranks to learn it, then a named recruit for a personal skill, then the weapons it needs wielded. MELEE is Sword, Spear, Axe or Mace. BLADES is Dagger or Sword. LIGHT is Dagger, Bow or Crossbow. SHOTS is Bow or Crossbow. Magic needs no weapon.
- **Area:** the radius around the target tile. 0 is the target alone.
- **Lands:** "now", or the ticks a charged skill waits (ceil(100 / charge speed)).
- **Roll:** Attack is d20 against AC with the named stat. Save is the target's save with the named stat; a passed save halves the damage. Sure hit has no roll.
- **Consumes stacks:** the skill spends Armor Shred or Fracture for a status tier (`SkillCatalog.CONSUMERS`). Every other damaging skill only builds stacks.
- **Riders** (Fighter line, `SkillDef`): `push_tiles` pushes straight back (a blocked push bumps for 3), `pull_tiles` pulls toward the user, `spd_down` lowers SPD until the target's next turn starts, `challenges` puts on Challenged, `swaps` trades tiles with an ally in a clear line, `leaps` lands next to the target first. They land only on a hit that wasn't missed or saved.
- **Instant:** also usable as a reaction, at 1 AP more.

### Warrior / Vanguard (STR)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Lunge | 1 Warrior, MELEE | 2 | 0 | 2 | 1 | 3 | 0 | now | Attack (STR) | 1d8 phys | Strikes an enemy up to 3 tiles away for damage. Builds Armor Shred. A Restrained target takes 25% more. |
| Hamstring | 1 Warrior, MELEE | 1 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d4 phys | Cuts at the legs for damage. The target is Restrained for 1 turn, so attacks against it have Advantage. |
| Shockwave Slam | 2 Warrior, MELEE | 2 | 2 | 3 | 2 | 2 | 1 | now | Save (DEX) | 2d6 phys | Deals damage to every unit within 1 tile of the target. Enemies hit are Restrained for 1 turn. |
| Pounce | 2 Warrior, MELEE | 2 | 1 | 3 | 2 | 1 | 0 | now | Attack (STR) | 1d8 phys | Leaps to a free tile next to an enemy up to Move - 1 tiles away, over units and gaps, with no opportunity attacks, then strikes for damage. Builds Armor Shred. |
| Break Open | 2 Warrior, MELEE | 1 | 1 | 3 | 2 | 1 | 0 | now | Attack (STR) | 1d4 phys | Cracks the guard for damage. Spends Shred on a status: consume. |
| Haymaker | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 2d6 phys | Accuracy 60. A huge swing for damage. |
| Run Down | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 3 | 0 | now | Attack (STR) | 1d10 phys | Hunts an enemy up to 3 tiles away for damage. A Slowed target takes 40% more. |
| Skullsplitter | 2 Warrior, MELEE | 2 | 3 | 4 | 3 | 1 | 0 | now | Attack (STR) | 2d8 phys | Accuracy 65. A devastating blow for damage. Spends Shred on a status: consume. |

### Warrior / Sentinel (STR)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Shove | 1 Warrior, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d6 phys | Shoves the target 1 tile straight back for damage. If it can't move, it takes 3 more. |
| Anchor Smash | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 1d10 phys | A crushing blow for damage. The target is Exposed for 1 turn. Spends Shred on a status: consume. |
| Stagger | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 1d6 phys | A jarring blow for damage. The target's SPD is 3 lower until its next turn starts, so it acts later. |
| Pin Down | 2 Warrior, MELEE | 2 | 1 | 3 | 2 | 1 | 0 | now | Attack (CON) | 1d6 phys | Pins the target under your weight for damage. It is Restrained for 2 turns, so attacks against it have Advantage. Damage scales with CON. |
| Punish | 2 Warrior, MELEE | 2 | 1 | 2 | 2 | 1 | 0 | now | Attack (STR) | 1d10 phys | Punishes an opening for damage. An Exposed target takes 25% more. |
| Challenge | 2 Warrior, MELEE | 1 | 1 | 3 | 2 | 3 | 0 | now | Sure hit |  | An enemy within 3 tiles is Challenged until the end of its next turn: it deals 25% less to anyone but you, and enemies favour you as a target. One Challenge at a time. |
| Take the Place | 2 Warrior, MELEE | 1 | 1 | 3 | 2 | 3 | 0 | now | Sure hit |  | Swaps places with an ally within 3 tiles in a clear line. Neither draws opportunity attacks. |

### Rogue / Assassin (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Backstab | 1 Rogue, BLADES | 2 | 1 | 2 | 1 | 1 | 0 | now | Attack (DEX) | 2d6 phys | A precise strike for damage. Your weapon's Advantage condition applies. |
| Death Mark | 2 Rogue, LIGHT | 1 | 1 | 3 | 2 | 4 | 0 | now | Attack (DEX) | 1d4 phys | Marks an enemy up to 4 tiles away for damage. The target is Exposed for 2 turns, so attacks against it have Advantage. |

### Rogue / Skirmisher (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Skirmish Cut | 1 Rogue, BLADES | 2 | 0 | 1 | 1 | 1 | 0 | now | Attack (DEX) | 1d6 phys | A quick cut for damage. |
| Sidearm Shot | 2 Rogue, LIGHT | 2 | 1 | 2 | 2 | 4 | 0 | now | Attack (DEX) | 1d6 phys | Accuracy 70. A mid-range shot for damage. |

### Ranger / Deadeye (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Aimed Shot | 1 Ranger, SHOTS | 2 | 0 | 2 | 1 | 8 | 0 | now | Attack (DEX) | 1d10 phys | A steady shot up to 8 tiles for damage. Your weapon's Advantage condition applies. |
| Headshot | 2 Ranger, SHOTS | 2 | 3 | 4 | 3 | 7 | 0 | now | Attack (DEX) | 2d8 phys | Accuracy 65. A devastating shot for damage. |

### Ranger / Pathfinder (DEX)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Snare Shot | 1 Ranger, SHOTS | 2 | 0 | 2 | 1 | 6 | 0 | now | Attack (DEX) | 1d4 phys | A pinning shot for damage. The target is Restrained for 1 turn. |
| Briar Trap | 2 Ranger, LIGHT | 2 | 1 | 3 | 2 | 5 | 1 | 4 ticks | Save (DEX) | 1d8 phys | Lay a trap on a tile. It springs after a short delay, dealing damage to every unit within 1 tile, who are then Restrained for 1 turn. |
| Oil Flask | 1 Ranger, LIGHT | 1 | 0 | 2 | 1 | 5 | 1 | now | Sure hit | 1d4 phys | Leaves oil. Throws oil over every tile within 1 of the target for damage. Oil slows, and fire races through it. |

### Tempest (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Gale Lance | 1 Tempest | 2 | 1 | 1 | 1 | 9 | 0 | 5 ticks | Save (DEX) | 2d6 magic | Leaves wind. A long-range lance of wind for damage. |
| Static Field | 2 Tempest | 2 | 1 | 2 | 2 | 7 | 1 | 7 ticks | Save (DEX) | 1d8 magic | Leaves lightning. Charges a tile, then deals damage to every unit within 1 tile, and to every unit in water joined to it. |

### Torrent (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Drench | 1 Torrent | 1 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Leaves water. Soaks an enemy for damage and leaves water on its tile. Wet for 2 turns. |
| Glacial Spike | 2 Torrent | 2 | 2 | 3 | 3 | 6 | 0 | 8 ticks | Save (DEX) | 3d8 magic | Leaves cold. Hurls a spike of ice for damage. A Wet target takes 50% more, which shatters Magic Barrier. |

### Cinder (INT)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Flame Arc | 1 Cinder | 2 | 0 | 1 | 1 | 2 | 1 | now | Save (DEX) | 2d6 magic | Leaves fire. A sweep of flame within 2 tiles, dealing damage to every unit within 1 tile of the target, and leaving fire. Allies and the caster are caught too. |
| Pyre Burst | 2 Cinder | 2 | 3 | 4 | 3 | 3 | 2 | 6 ticks | Save (DEX) | 3d6 magic | Leaves fire. Ignites a tile, then deals damage to every unit within 2 tiles. Allies and the caster are caught too. |

### Verdant (WIS)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Thorn Lash | 1 Verdant | 2 | 0 | 2 | 1 | 4 | 0 | now | Sure hit | 1d6 magic | A whip of thorns for damage. The target is Restrained for 1 turn. |
| Vine Snare | 2 Verdant | 2 | 2 | 3 | 2 | 5 | 1 | now | Save (STR) | 1d8 magic | Leaves brambles. Vines burst up under every unit within 1 tile, dealing damage and Restraining enemies for 2 turns. |
| Mend | 1 Verdant | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Restores damage HP to an ally within 4 tiles. |
| Cleanse | 2 Verdant | 2 | 2 | 3 | 2 | 4 | 0 | now | Sure hit | 1d4 magic | Restores damage HP to an ally within 4 tiles and removes Exposed, Restrained, Wet, Obscured, Stunned and Silenced. |

### Tremor (WIS)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Seismic Jolt | 1 Tremor | 2 | 0 | 1 | 1 | 6 | 1 | now | Sure hit | 2d4 magic | A jolt through the ground, dealing damage to every unit within 1 tile. Magical damage builds Fracture. |
| Rending Quake | 2 Tremor | 2 | 3 | 4 | 3 | 5 | 2 | 8 ticks | Save (CON) | 2d6 magic | Leaves rubble. A localized quake that lands after a short delay, dealing damage to every unit within 2 tiles. Heavy Fracture. |

### Personal (one named recruit each, `data/run/recruits.gd`)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Shield Bash | 1 Warrior, Bram only, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d8 phys | Bram's bash for damage. The target is Exposed for 1 turn. |
| Wide Cut | 1 Warrior, Hild only, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d6 phys | Hild drives the target 2 tiles straight back for damage. If it can't move the full way, it takes 3 more. |
| Quick Shot | 1 Ranger, Wren only, SHOTS | 2 | 0 | 1 | 1 | 6 | 0 | now | Attack (DEX) | 1d6 phys | Wren's fast shot for damage. |
| Low Stab | 1 Ranger, Tam only, BLADES | 2 | 0 | 1 | 1 | 1 | 0 | now | Attack (DEX) | 1d8 phys | Tam's low strike for damage. |
| Cinder Dart | 1 Cinder, Sera only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Sera's dart of fire for damage. |
| Frost Dart | 1 Torrent, Odo only | 2 | 0 | 1 | 1 | 6 | 0 | now | Sure hit | 1d4 magic | Odo's dart of cold for damage. Wet for 1 turn. |
| Soft Mend | 1 Verdant, Lume only | 1 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Lume restores damage HP to an ally within 3 tiles. |
| Stone Fist | 1 Tremor, Garth only | 2 | 0 | 2 | 1 | 1 | 0 | now | Sure hit | 1d8 magic | Leaves rubble. Garth's blow for damage, leaving rubble. |
| Hook Cut | 1 Warrior, Bracken only, MELEE | 2 | 0 | 2 | 1 | 2 | 0 | now | Attack (STR) | 1d8 phys | Bracken's hooked cut for damage. The enemy is pulled 1 tile toward you, if the tile is free. |
| Snap Shot | 1 Ranger, Ness only, SHOTS | 1 | 0 | 1 | 1 | 5 | 0 | now | Attack (DEX) | 1d4 phys | Ness's light shot for damage. |
| Ember Lash | 1 Cinder, Ivo only | 2 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Leaves fire. Ivo's lash for damage, leaving fire. |
| Thorn Touch | 1 Verdant, Mor only | 1 | 0 | 2 | 1 | 2 | 0 | now | Sure hit | 1d4 magic | Leaves brambles. Mor's touch for damage, leaving brambles. |

### Hybrids (ranks in two disciplines; the first sets the stat)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Steam Burst | 2 Cinder, 1 Torrent | 2 | 2 | 3 | 2 | 5 | 1 | 6 ticks | Save (DEX) | 2d8 magic | Leaves smoke. Fire meets water: scalds every unit within 1 tile of a charged tile for damage. Wet for 1 turn. |
| Storm Surge | 2 Tempest, 1 Torrent | 2 | 2 | 3 | 2 | 7 | 0 | 5 ticks | Save (DEX) | 2d6 magic | Lightning through water: strikes one target for damage. A Wet target takes 50% more. |
| Mudslide | 2 Tremor, 1 Torrent | 2 | 2 | 3 | 2 | 5 | 1 | now | Save (STR) | 1d8 magic | Earth and water: a surge of mud dealing damage to every unit within 1 tile. Enemies hit are Restrained for 1 turn. |
| Thorn Volley | 2 Ranger, 1 Verdant, SHOTS | 2 | 1 | 3 | 2 | 6 | 0 | now | Attack (DEX) | 1d8 phys | A shot wrapped in vines for damage. The target is Restrained for 1 turn. |

### Instants (also reactions)

| Skill | Needs | AP | Energy | Cooldown | Memory | Range | Area | Lands | Roll | Damage | Effect |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Opening Slash | 1 Rogue, BLADES | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (DEX) | 1d6 phys | Instant. A cut into an opening for damage. Spends Shred on a status: consume. |
| Pin Shot | 1 Ranger, SHOTS | 2 | 0 | 2 | 1 | 5 | 0 | now | Attack (DEX) | 1d6 phys | Instant. A fast shot up to 5 tiles for damage. |
| Spark | 1 Tempest | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Instant. A snap of lightning up to 4 tiles for damage. |
| Flash | 1 Cinder | 2 | 1 | 2 | 1 | 4 | 0 | now | Sure hit | 1d8 magic | Instant. A burst of flame up to 4 tiles for damage. Spends Fracture on a status: consume. |
| Counter Cut | 1 Warrior, MELEE | 2 | 0 | 2 | 1 | 1 | 0 | now | Attack (STR) | 1d6 phys | Instant. A quick answering blow for damage. |
| Ice Shard | 1 Torrent | 2 | 0 | 2 | 1 | 4 | 0 | now | Sure hit | 1d6 magic | Instant. A shard of ice up to 4 tiles for damage. |
| Thorn Flick | 1 Verdant | 2 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Instant. A flick of thorns up to 3 tiles for damage. |
| Ground Snap | 1 Tremor | 2 | 0 | 2 | 1 | 3 | 0 | now | Sure hit | 1d6 magic | Instant. The ground snaps under an enemy up to 3 tiles away for damage. |
| Brace | 1 Warrior, MELEE | 2 | 1 | 3 | 1 | 2 | 0 | now | Sure hit |  | Instant. An ally within 2 tiles restores 6 Armor, up to its max. |
| Water Ward | 1 Torrent | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles restores 6 Barrier, up to its max. |
| Battle Hymn | 1 Verdant | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles has +2 STR, DEX and INT mods through its next turn. |
| Stone Skin | 1 Tremor | 2 | 1 | 3 | 1 | 4 | 0 | now | Sure hit |  | Instant. An ally within 4 tiles has +2 CON and WIS mods through its next turn. |

### Not in the catalog

The full list of actions a unit has outside the skill catalog.

| Action | Rule | Where |
|---|---|---|
| Weapon attack | Each family's own attack and form | `docs/combat/weapon_design.md` |
| Staff basic spell | A free basic spell of the staff's school, range 4. Costs no Energy, and earns it | `Weapons.STRIKES` |
| Dash | 1 AP. Run in a straight line, up to Move tiles, once a turn. Draws opportunity attacks | `scripts/battle/opportunities.gd` `MOVE_TEXT` |
| Jump | 1 AP. Leap up to 2 tiles over units, gaps and ground, and one level higher than walking. Draws no opportunity attacks | Same |
| Disengage | 1 AP. No opportunity attacks against you for the rest of the turn | Same |
| Pass Energy | 0 AP. Give a pip to an ally anywhere, into its Borrow slot | Same |
| Scene opportunity | 2 AP, from beside the object, at most one per scene. Enemies use them too | `docs/features.md`, "Ground" |
| Item actives | The item's own AP and cooldown | `docs/inventory/item_design.md` |
| Aeromancy sample spells | Chain Arc, Thunder, Bolt, Surge. Off in real play | `docs/combat/spell_system.md` |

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
