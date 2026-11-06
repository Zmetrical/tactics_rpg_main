# Skill design

How to add a skill, what a skill may cost, and what the game already has. How skills are learned and stored is in `docs/combat/skills.md`. This file collects rules decided elsewhere. Where it disagrees with one of these, that file wins:

- `docs/decisions/combat/2026-11-03-ap-energy-economy.md` and `docs/combat/action_points.md`: AP, Energy and cooldowns.
- `docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md`: instants and reactions.
- `docs/decisions/combat/2026-11-02-magic-reads-the-ground.md`: magic's Advantage comes from its school's ground.
- `docs/decisions/combat/2026-11-03-weapon-identity.md`: skills keep their own aim but read the wielded weapon.
- `docs/direction/game_design_criteria.md`, section 5: classes and builds.

The "Skill ideas" section is the owner's idea list of 2026-11-07, sorted by Claude. Its verdicts are proposals, not decisions.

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
