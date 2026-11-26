extends RefCounted
## Every balance number for the Dual-Pool Ablative Defense / Threshold / Cascading Status system.
## Change numbers here only; unit.gd contains no magic values.

## Hits feed an impact pool (after the armor/barrier resist). One stack is earned per full
## THRESHOLD_FRACTION of max Core Health in the pool, never less than STACK_IMPACT_MIN or more than STACK_IMPACT_MAX.
## Leftover progress below one threshold stays across hits, but is wiped when that unit starts its turn.
## A stack type the unit gained none of since its last turn is lost entirely at that turn's start (docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md).
const THRESHOLD_FRACTION := 0.12
const STACK_IMPACT_MIN := 3.0
const STACK_IMPACT_MAX := 8.0
## Float safety margin so 3.0 / 3.0000000000000004 still counts as one full threshold.
const THRESHOLD_EPSILON := 0.000001
const MAX_STACKS := 5

# --- Reactions ---------------------------------------------------------------
## Paid to activate a reaction, on top of the instant's own cost and any walking.
const REACTION_AP := 1.0
## What an AI reaction must be worth, position change included, to be worth interrupting for.
const AI_REACTION_MIN_VALUE := 4.0
## What a stat buff from an instant is worth to the AI, per target, when it has no such buff yet.
const AI_BUFF_VALUE := 6.0

## Timed stat buffs: status id -> {Ability.Stat: bonus to the mod}. Read by Unit.mod. Turns come from the skill.
const BUFF_MODS := {
	&"battle_hymn": {0: 2, 1: 2, 3: 2},   # STR, DEX, INT
}

## Armor (physical) and Barrier (magic) are resistance in points (docs/decisions/combat/2026-11-13-armor-barrier-as-resistance.md).
## A hit is cut by A / (A + RESIST_K); negative points raise it by A / (RESIST_K - A). Unit.resistance.
const RESIST_K := 15.0   # owner 2026-11-13: 30 left Armor too weak
## Armor Up / Barrier Up: a skill's, plate's or item's temporary points. One of each per unit; the higher wins (Unit.add_defense_buff).
const STATUS_ARMOR_UP := &"armor_up"
const STATUS_BARRIER_UP := &"barrier_up"
const DEFENSE_BUFF_TURNS := 2
## Dented I (Sunder Bolt): Armor points down.
const STATUS_DENTED := &"dented_1"
const DENTED_POINTS := 4
## Seam Strike: damage per Armor point the target is below its own.
const SEAM_PER_POINT := 0.05
## Siphon: the most Barrier Up it gives.
const SIPHON_MAX := 6

# --- Hit chance / Advantage ---------------------------------------------------
## Hit chance: Ability.accuracy + DEX mod * ACCURACY_PER_DEX - (target AC above AC_BASE) * HIT_PENALTY_PER_AC, in percent.
## A miss deals 0 damage and adds 0 Armor Shred / Fracture. Armor never changes hit chance; AC does.
const ACCURACY_PER_DEX := 2
const AC_BASE := 10
const HIT_PENALTY_PER_AC := 3
const HIT_CHANCE_MIN := 5
const HIT_CHANCE_MAX := 95
## A push that something blocks: this much damage instead of the move.
const PUSH_BUMP_DAMAGE := 3
## The chance of a crit, in percent: a natural 20 on the attack's d20 (Rules.resolve_attack).
const CRIT_ROLL := 5

## Statuses read by Rules.get_roll_mode. Set them with Unit.statuses[id] = turns.
const STATUS_EXPOSED := &"exposed"
const STATUS_RESTRAINED := &"restrained"
const STATUS_OBSCURED := &"obscured"
## Item actives. Still: no stacks and no bad statuses. Reflect: melee attackers are hit back. Both end on the unit's next turn.
const STATUS_STILL := &"still"
const STATUS_REFLECT := &"reflect"
## An item's on-hit: Armor points are down while it lasts (Unit.resist_points).
const STATUS_RUSTED := &"rusted"
## Attacking a target with any of these = Advantage. stun / silence come from Broken.
const ADV_VS_STATUSES: Array[StringName] = [&"exposed", &"restrained", &"stun", &"silence", &"frozen_3", &"snared_1", &"snared_2", &"snared_3"]
## Flat hit bonuses for position, in percent. Position no longer gives Advantage (weapon conditions do).
## The ground: fire's damage on entry and at turn start, and how long water and smoke's statuses last once you leave.
## What Cleanse removes.
const BAD_STATUSES: Array[StringName] = [&"exposed", &"restrained", &"wet", &"obscured", &"stun", &"silence", &"movement_cripple", &"cast_cripple", &"rusted", &"challenged",
	&"slow_1", &"slow_3", &"vulnerable_1", &"vulnerable_2", &"vulnerable_3", &"challenged_2", &"challenged_3",
	&"dragging_1", &"dragging_2", &"dragging_3", &"stiff_neck_1", &"stiff_neck_2", &"flat_footed_1", &"flat_footed_2",
	&"winded_1", &"winded_2", &"sighted_1", &"sighted_2", &"sighted_3", &"suppressed_1", &"suppressed_2", &"suppressed_3",
	&"rattled_1", &"rattled_2", &"rattled_3", &"spooked_1", &"spooked_2", &"spooked_3",
	&"conductive_1", &"conductive_2", &"linked_1", &"linked_2", &"reverb_1", &"reverb_2", &"held_1", &"held_2",
	&"chilled_1", &"chilled_2", &"frozen_3", &"brittle_1", &"brittle_2",
	&"transfixed_1", &"transfixed_2", &"transfixed_3", &"washed_out_1", &"washed_out_2", &"blinded",
	&"burning_1", &"burning_2", &"engulfed_3", &"spreading_1", &"spreading_2", &"scorched_1", &"scorched_2",
	&"wilted_1", &"wilted_2", &"snared_1", &"snared_2", &"snared_3", &"disarmed_1", &"disarmed_2", &"tangled_1", &"tangled_2",
	&"petrified_1", &"petrified_2", &"petrified_3", &"sunk_1", &"sunk_2",
	&"rooted", &"dented_1", &"headwind", &"kindled", &"combustible"]
## Permanent death (docs/decisions/party/2026-11-02-death-that-matters.md): own turns on the counter, and what a rescue costs and restores.
const DOWN_TURNS := 3
const RESCUE_AP := 2.0
const RESCUE_HP_RATIO := 0.25
const FIRE_DICE := "1d6"
const GROUND_STATUS_TURNS := 1
const AI_MAX_ACTIONS := 4   # move-and-act rounds an AI unit takes per turn, if it can pay
const HIT_BONUS_BEHIND := 10
const HIT_BONUS_HIGH_GROUND := 5
## A d12 can't step up a size, so Advantage adds this instead.
const STEP_BONUS_D12 := 2

# --- Skill slots ------------------------------------------------------------
## Learned skills and spells a unit can hold at once. UnitData.skill_slots overrides it per unit.
const DEFAULT_SKILL_SLOTS := 4

# --- Skills -----------------------------------------------------------------
## Statuses used by skills. exposed / restrained are read by Rules.get_roll_mode; wet is read by SkillDef.vs_status.
const STATUS_WET := &"wet"

# --- Scaling grades ---------------------------------------------------------
## Flat damage per point of stat mod, by Ability.Grade (index 0 = NONE). Damage bonus = floor(mod * this).
const GRADE_MULTIPLIER: Array[float] = [0.0, 0.25, 0.5, 0.75, 1.0, 1.5, 2.0]
const GRADE_LETTERS: Array[String] = ["-", "E", "D", "C", "B", "A", "S"]

static func grade_multiplier(grade: int) -> float:
	return GRADE_MULTIPLIER[clampi(grade, 0, GRADE_MULTIPLIER.size() - 1)]

static func grade_letter(grade: int) -> String:
	return GRADE_LETTERS[clampi(grade, 0, GRADE_LETTERS.size() - 1)]

# --- Stat effects (only positive mods count; a negative mod is the same as 0) ---
## STR (attacker): Shred bonus. Physical impact the hit feeds Armor Shred is x(1 + mod * this).
const SHRED_PER_STR := 0.10
## DEX (attacker): Pierce. Bonus damage of this fraction of a physical hit, added after Armor, so Armor never cuts it.
const PIERCE_PER_DEX := 0.05
## INT (attacker): Magic Pen. Bonus damage of this fraction of a magic hit, added after Barrier, so Barrier never cuts it.
const MAGIC_PEN_PER_INT := 0.05
## Pierce and Magic Pen never exceed this fraction.
const PEN_MAX := 0.5
## WIS (defender): Resolve. Impact taken (both pools) is x(1 - mod * this), so stacks build slower.
const RESOLVE_PER_WIS := 0.05
const RESOLVE_MAX := 0.5
## CON (defender): Fracture bonus. The magical impact needed per Fracture stack is x(1 + mod * this).
const FRACTURE_THRESHOLD_PER_CON := 0.08
const FRACTURE_THRESHOLD_BONUS_MAX := 0.5

# --- Action Points ----------------------------------------------------------
## docs/decisions/combat/2026-11-03-ap-energy-economy.md. Attacks, walking and bonus actions all spend AP, in whole points.
## Spells can be cast at Tier 1 (Base), 2 or 3: a higher tier costs more Energy, never more AP.
const AP_MAX := 5.0
## AP recovered at the start of each unit's own turn (capped at the unit's max): one point can carry over.
const AP_REGEN := 4.0
## Default cost of any weapon attack, skill or spell. An Ability can override it with ap_cost.
const AP_ATTACK_COST := 2.0
## Dash, Jump, Disengage, and skills that deal no real damage.
const AP_BONUS_COST := 1.0
const AP_OPPORTUNITY_COST := 1.0
## Swapping Primary and Secondary, and moving an item between slots, mid-battle.
const AP_SWAP_COST := 1.0
const AP_ITEM_MOVE_COST := 1.0
## Walking: AP_WALK_PER_MOVE of a unit's Move stat, in tiles, per AP. So 2 AP is a full Move's walk.
const AP_WALK_PER_MOVE := 0.5
const JUMP_TILES := 2
const JUMP_EXTRA_HEIGHT := 1

# --- Energy -----------------------------------------------------------------
## Pips a unit can make and hold. The Borrow slot holds one passed pip on top of these.
const BATTERY_SLOTS := 4
## Pips a unit yields before it is Drained, until its own turn starts.
const YIELD_MAX := 3
## Falling with this many pips explodes. BIG uses the larger dice and radius.
const RUPTURE_MIN_PIPS := 2
const RUPTURE_BIG_PIPS := 4
const RUPTURE_DICE := "1d8"
const RUPTURE_RADIUS := 1
const RUPTURE_BIG_DICE := "2d8"
const RUPTURE_BIG_RADIUS := 2
## What each Overcharge tier above Base adds to a spell's Energy cost.
const ENERGY_PER_TIER := 1

## The most turns a skill can wait, whatever raised it.
const COOLDOWN_MAX := 4

## Stacks a skill that consumes them spends for Tier 3 Broken and Tier 2 Crippled. Fewer than the Crippled cost: Tier 1 Weakened, for free.
const TIER3_STACK_COST := 5
const TIER2_STACK_COST := 3
## Added to the skill's own cooldown by the tier it landed, by Unit.StatusTier (NONE, WEAKENED, CRIPPLED, BROKEN).
const TIER_COOLDOWN_EXTRA: Array[int] = [0, 0, 1, 2]

## ON = damage is first scaled by (1 - resistance), so Weakened's lowered resistance raises damage taken.
const APPLY_RESISTANCE_IN_TAKE_DAMAGE := true

## The cut Armor or Barrier points make, as a fraction: damage taken = amount * (1 - cut). The curve never reaches this.
const RESISTANCE_MAX := 0.9

# --- Power budget ceilings (docs/direction/power_budget.md rule 2) ------------
## Flat damage items and item effects add to one hit, worn flat damage included. Never more than the hit itself, so it at most doubles.
const BONUS_FLAT_MAX := 8
## Damage percent item effects add to one hit.
const BONUS_PERCENT_MAX := 0.5
## How much item effects and their statuses may cut one hit a unit takes.
const DAMAGE_CUT_MAX := 0.4
## AP item effects may give back or save a unit in one of its turns: refunds, Rally, cheaper attacks, free walking.
const ITEM_AP_PER_TURN := 1.0
## A stat mod, from every source: unit data, growth, items and buffs.
const MOD_MAX := 10
const RESISTANCE_MIN := -0.5

## Tier 1 Weakened: points the OTHER type loses (physical status -> Barrier).
const WEAKENED_POINTS := 4

## Effect ids and durations. Statuses tick at the start of the unit's own turn, so 2 = through its next turn. Read by Unit and Battle._begin_turn.
const EFFECT_TIER3 := {0: &"stun", 1: &"silence"}          # keyed by StatusCategory
const EFFECT_TIER2 := {0: &"movement_cripple", 1: &"cast_cripple"}
const TIER3_TURNS := 2
## What the player reads for a negative status id: its name with its tier as a numeral (docs/combat/status_design.md, rule 1).
const STATUS_NAMES := {
	&"weakened": "Weakened I", &"dented_1": "Dented I", &"armor_up": "Armor Up", &"barrier_up": "Barrier Up", &"rusted": "Rusted I", &"wet": "Wet I", &"obscured": "Obscured I", &"exposed": "Exposed I",
	&"restrained": "Restrained I", &"challenged": "Challenged I", &"movement_cripple": "Slow II", &"cast_cripple": "Strained II",
	&"stun": "Stunned III", &"silence": "Silenced III",
	&"slow_1": "Slow I", &"slow_3": "Slow III", &"vulnerable_1": "Vulnerable I", &"vulnerable_2": "Vulnerable II", &"vulnerable_3": "Vulnerable III",
	&"challenged_2": "Challenged II", &"challenged_3": "Challenged III",
	&"dragging_1": "Dragging I", &"dragging_2": "Dragging II", &"dragging_3": "Dragging III",
	&"stiff_neck_1": "Stiff Neck I", &"stiff_neck_2": "Stiff Neck II", &"flat_footed_1": "Flat-Footed I", &"flat_footed_2": "Flat-Footed II",
	&"winded_1": "Winded I", &"winded_2": "Winded II",
	&"sighted_1": "Sighted I", &"sighted_2": "Sighted II", &"sighted_3": "Sighted III",
	&"suppressed_1": "Suppressed I", &"suppressed_2": "Suppressed II", &"suppressed_3": "Suppressed III",
	&"rattled_1": "Rattled I", &"rattled_2": "Rattled II", &"rattled_3": "Rattled III",
	&"spooked_1": "Spooked I", &"spooked_2": "Spooked II", &"spooked_3": "Spooked III",
	&"conductive_1": "Conductive I", &"conductive_2": "Conductive II", &"reverb_1": "Reverb I", &"reverb_2": "Reverb II", &"linked_1": "Linked I", &"linked_2": "Linked II",
	&"held_1": "Held I", &"held_2": "Held II",
	&"chilled_1": "Chilled I", &"chilled_2": "Chilled II", &"frozen_3": "Frozen III", &"brittle_1": "Brittle I", &"brittle_2": "Brittle II", &"frost_shell": "Frost Shell",
	&"transfixed_1": "Transfixed I", &"transfixed_2": "Transfixed II", &"transfixed_3": "Transfixed III",
	&"washed_out_1": "Washed Out I", &"washed_out_2": "Washed Out II",
	&"burning_1": "Burning I", &"burning_2": "Burning II", &"engulfed_3": "Engulfed III",
	&"spreading_1": "Spreading I", &"spreading_2": "Spreading II", &"scorched_1": "Scorched I", &"scorched_2": "Scorched II",
	&"wilted_1": "Wilted I", &"wilted_2": "Wilted II",
	&"snared_1": "Snared I", &"snared_2": "Snared II", &"snared_3": "Snared III", &"disarmed_1": "Disarmed I", &"disarmed_2": "Disarmed II",
	&"tangled_1": "Tangled I", &"tangled_2": "Tangled II",
	&"petrified_1": "Petrified I", &"petrified_2": "Petrified II", &"petrified_3": "Petrified III", &"sunk_1": "Sunk I", &"sunk_2": "Sunk II",
	&"rooted": "Rooted",
	&"tailwind": "Tailwind", &"headwind": "Headwind", &"airborne": "Airborne", &"barrage": "Barrage", &"kindled": "Kindled", &"combustible": "Combustible",
}

# --- Tiered statuses (docs/combat/status_design.md rule 2, docs/decisions/combat/2026-11-11-skill-tiers-and-tiered-statuses.md) ---
## One status id per tier, grouped by family: id -> [family, tier]. Slow II keeps today's Slowed id.
## A status of a family never stacks with itself: the same or a lower tier does nothing, a higher tier replaces it (Unit.add_status).
const STATUS_FAMILY := {
	&"slow_1": [&"slow", 1], &"movement_cripple": [&"slow", 2], &"slow_3": [&"slow", 3],
	&"vulnerable_1": [&"vulnerable", 1], &"vulnerable_2": [&"vulnerable", 2], &"vulnerable_3": [&"vulnerable", 3],
	&"challenged": [&"challenged", 1], &"challenged_2": [&"challenged", 2], &"challenged_3": [&"challenged", 3],
	&"dragging_1": [&"dragging", 1], &"dragging_2": [&"dragging", 2], &"dragging_3": [&"dragging", 3],
	&"stiff_neck_1": [&"stiff_neck", 1], &"stiff_neck_2": [&"stiff_neck", 2],
	&"flat_footed_1": [&"flat_footed", 1], &"flat_footed_2": [&"flat_footed", 2],
	&"winded_1": [&"winded", 1], &"winded_2": [&"winded", 2],
	&"sighted_1": [&"sighted", 1], &"sighted_2": [&"sighted", 2], &"sighted_3": [&"sighted", 3],
	&"suppressed_1": [&"suppressed", 1], &"suppressed_2": [&"suppressed", 2], &"suppressed_3": [&"suppressed", 3],
	&"rattled_1": [&"rattled", 1], &"rattled_2": [&"rattled", 2], &"rattled_3": [&"rattled", 3],
	&"spooked_1": [&"spooked", 1], &"spooked_2": [&"spooked", 2], &"spooked_3": [&"spooked", 3],
	&"conductive_1": [&"conductive", 1], &"conductive_2": [&"conductive", 2], &"reverb_1": [&"reverb", 1], &"reverb_2": [&"reverb", 2],
	&"linked_1": [&"linked", 1], &"linked_2": [&"linked", 2],
	&"held_1": [&"held", 1], &"held_2": [&"held", 2],
	&"chilled_1": [&"chilled", 1], &"chilled_2": [&"chilled", 2], &"frozen_3": [&"chilled", 3],
	&"brittle_1": [&"brittle", 1], &"brittle_2": [&"brittle", 2],
	&"transfixed_1": [&"transfixed", 1], &"transfixed_2": [&"transfixed", 2], &"transfixed_3": [&"transfixed", 3],
	&"washed_out_1": [&"washed_out", 1], &"washed_out_2": [&"washed_out", 2],
	&"burning_1": [&"burning", 1], &"burning_2": [&"burning", 2], &"engulfed_3": [&"burning", 3],
	&"spreading_1": [&"spreading", 1], &"spreading_2": [&"spreading", 2],
	&"scorched_1": [&"scorched", 1], &"scorched_2": [&"scorched", 2],
	&"wilted_1": [&"wilted", 1], &"wilted_2": [&"wilted", 2],
	&"snared_1": [&"snared", 1], &"snared_2": [&"snared", 2], &"snared_3": [&"snared", 3],
	&"disarmed_1": [&"disarmed", 1], &"disarmed_2": [&"disarmed", 2], &"tangled_1": [&"tangled", 1], &"tangled_2": [&"tangled", 2],
	&"petrified_1": [&"petrified", 1], &"petrified_2": [&"petrified", 2], &"petrified_3": [&"petrified", 3],
	&"sunk_1": [&"sunk", 1], &"sunk_2": [&"sunk", 2],
	&"dented_1": [&"dented", 1],
}
## What a stun-resistant unit (a boss) gets instead of a tier 3 status.
const BOSS_VERSION := {&"slow_3": &"movement_cripple", &"vulnerable_3": &"vulnerable_2", &"challenged_3": &"challenged_2", &"dragging_3": &"dragging_2",
		&"suppressed_3": &"suppressed_2", &"rattled_3": &"rattled_2", &"spooked_3": &"spooked_2", &"frozen_3": &"chilled_2",
		&"transfixed_3": &"transfixed_2", &"engulfed_3": &"burning_2", &"snared_3": &"snared_2", &"petrified_3": &"petrified_2"}
## Dragging I / II / III: its next turn comes this many ticks later (CT is pushed back at once).
const DRAG_TICKS := {&"dragging_1": 10, &"dragging_2": 20, &"dragging_3": 40}
## The Assassin's statuses (docs/backlog/statuses.md). Concealed: a unit that starts its turn in Smoke walks without drawing
## opportunity attacks until it attacks or its turn ends. Lurking: in Smoke it meets its weapon's Advantage condition.
const STATUS_CONCEALED := &"concealed"
const STATUS_LURKING := &"lurking"
## The Skirmisher's (docs/backlog/statuses.md). Elusive: attacks against it have Disadvantage. Winded I / II: its next turn starts
## with this much less AP.
const STATUS_ELUSIVE := &"elusive"
const WINDED_AP := {&"winded_1": 1.0, &"winded_2": 2.0}
## Keep the Beat and Call the Cue together bring one unit's turn at most this many ticks sooner before its next turn (owner).
const TEMPO_TICKS_MAX := 10
## The Deadeye's (docs/backlog/statuses.md). Sighted I-III: attacks on it get this much more to hit. Suppressed I: its attacks get
## SUPPRESSED_HIT less (II: Disadvantage, III: it can't attack). Rattled I: its Instants roll one die step less (II: one Instant
## a round, today's rule for everyone; III: none). Planted: its shots reach farther until it walks. Spotter: a Deadeye's shots
## at enemies within SPOTTER_RANGE of it hit more often.
const SIGHTED_HIT := {&"sighted_1": 10, &"sighted_2": 20, &"sighted_3": 30}
const SUPPRESSED_HIT := 15
const STATUS_PLANTED := &"planted"
const STATUS_SPOTTER := &"spotter"
const SPOTTER_RANGE := 2
## Planted lasts until its holder walks: this many of its turns stand in for "until".
const UNTIL_WALKS := 99
## The Pathfinder's (docs/backlog/statuses.md). Spooked I / II: at its turn start it steps this many tiles away from the one that
## spooked it, free; III: it spends its whole walk going away. Long Eye: its Crossbow uses the Bow's maximum-range condition.
const SPOOKED_TILES := {&"spooked_1": 1, &"spooked_2": 2}
const STATUS_LONG_EYE := &"long_eye"
## Intercept guards allies within this many tiles of the Pathfinder.
const INTERCEPT_RANGE := 5
## The Thunderer's (docs/backlog/statuses.md). Conductive I / II: lightning that hits it also hits each enemy within this many tiles.
## Linked I / II: damage to it also deals this share to the enemy it is tied to. Insulated: lightning passes it by.
const CONDUCTIVE_REACH := {&"conductive_1": 1, &"conductive_2": 2}
const LINKED_SHARE := {&"linked_1": 0.25, &"linked_2": 0.5}
## The Thunderer rework (docs/decisions/combat/2026-11-15-thunderer-rework.md). Reverb I / II: the next lightning hit rings again
## this many ticks later, for this share.
const REVERB_SHARE := {&"reverb_1": 0.5, &"reverb_2": 1.0}
const REVERB_TICKS := 10
const PATH_LEGS := 3   # Trident, Winding Bolt
const REBOUND_TILES := 3
const STORM_CELL_REACH := 2
const WIRE_REACH := 2
const WIRE_SNAP := 6
const PICKET_REACH := 5
const PICKET_SNAP := 6
const CLAP_BURST_TICKS := 5
const STATUS_INSULATED := &"insulated"
## A Pulse on the timeline: Rolling Thunder moves one tile each.
const PULSE_TICKS := 10
## The owner's Tremor additions of 2026-11-15 (docs/decisions/combat/2026-11-15-tremor-additions.md).
const SLAB_RIDE_TILES := 3   # out, then back
const SLAB_RIDE_STEP := 2    # ticks a tile
const SLAB_RIDE_TAKEN := 0.5
const FAULT_ARMOR_DICE := "1d6"
## The owner's Ranger additions of 2026-11-15 (docs/decisions/combat/2026-11-15-ranger-additions.md).
const PREY_TICKS := 9
const PREY_EVERY := 3
const PREY_STRAY_REACH := 3
const PREY_DASH := 5
const BARBED_TICKS := 12
const STATUS_BARRAGE := &"barrage"
const BARRAGE_SHARE := 0.5
const BARRAGE_DEFAULT := 4
## The Firebrand, the duelist mage (docs/decisions/combat/2026-11-15-firebrand-rework.md).
const SWEET_STEPS := 2   # a Sweet Spot hit: two die steps up
const ORB_HP := 3
const NOVA_DICE := "1d8"
const ORB_THROW_REACH := 4
const SPRAY_TICKS := 3   # Fanning Flames, Crossfire
const ROAST_TICKS := 6
const CAUTERIZE_REACH := 3
const STATUS_KINDLED := &"kindled"
## The Pyromancer rework (docs/decisions/combat/2026-11-15-pyromancer-rework.md).
const FEED_REACH := 2
const BURN_STACK_MAX := 5
const STATUS_COMBUSTIBLE := &"combustible"
const COMBUSTIBLE_TURNS := 99   # until it explodes
const COMBUST_DICE := "1d8"
const PURSUIT_REACH := 3
const COOK_REACH := 4
const RAY_COUNT := 3
const RAY_SPREAD := 2
## The Verdant rework (docs/decisions/combat/2026-11-15-verdant-rework.md).
const SEED_MAX := 3
const SEED_TICKS := 30
const SPROUT_REACH := 3
const SPROUT_TICKS := 2
const TAPROOT_TICKS := 8
const TAPROOT_REACH := 2
const SAP_TICKS := 6
const SAP_HEAL_DICE := "1d4"
const VINE_TILES := 4
const HARVEST_TILES := 4
const HOLD_RELEASE_AP := 1.0
const MIRROR_AP := 1.0
const KINDRED_REACH := 4
const KINDRED_DICE := "1d4"
const KINDRED_ARMOR := 2
const LEAF_POOL_DICE := "1d4"
## The Tidecaller's (docs/backlog/statuses.md). Held I: each tile it walks out of water costs one more; Held II: it can't leave
## the water. Hardwater: its Barrier cuts physical hits when higher than its Armor. Tidal Focus: its next spell has Advantage against Wet I.
## Siphon: its damage to Wet I enemies gives its nearest ally that much Barrier Up.
const STATUS_HARDWATER := &"hardwater"
const STATUS_TIDAL_FOCUS := &"tidal_focus"
const STATUS_SIPHON := &"siphon"
## Phantom Tide: this share of the HP a unit with Phantom loses stays as grey Phantom Health. A damaging hit on its own turn turns
## it into real HP; a turn with no hit shatters it.
const STATUS_PHANTOM := &"phantom"
const PHANTOM_SHARE := 0.5
## The Frostbinder's (docs/backlog/statuses.md). Chilled I / II: AC this much lower. Frozen III: loses its next turn, and attacks
## against it have Advantage. Brittle I / II: the next physical hit on it deals this much more. Encased: no damage from the next
## hit before its next turn, and it skips that turn.
const CHILLED_AC := {&"chilled_1": 2, &"chilled_2": 4}
const BRITTLE_MULT := {&"brittle_1": 0.25, &"brittle_2": 0.5}
const STATUS_FROZEN := &"frozen_3"
const STATUS_ENCASED := &"encased"
## Frost Shell: an ally in a shell with its own HP (its item_state shell_hp). It heals this at every unit's turn start.
const STATUS_FROST_SHELL := &"frost_shell"
const FROST_SHELL_HEAL := "1d4"
## The Firebrand's (docs/backlog/statuses.md). Blinded: an ally that faced the Firebrand when its light landed; its attacks have
## Disadvantage until it turns. Shaded Eyes: it can't be Blinded.
const STATUS_BLINDED := &"blinded"
const STATUS_SHADED := &"shaded_eyes"
## The Pyromancer's (docs/backlog/statuses.md). Burning I / II: this much fire damage at its turn start. Engulfed III: loses its
## next turn and takes ENGULFED_DICE. Spreading I / II: at its turn start its Burning spreads to 1 / every unit next to it.
## Scorched I / II: fire damage on it this much more. Fireproof: no fire damage. Burnt Out: its caster can't cast fire.
const BURNING_DAMAGE := {&"burning_1": 1, &"burning_2": 2}
const ENGULFED_DICE := "1d6"
const SCORCHED_MULT := {&"scorched_1": 0.25, &"scorched_2": 0.5}
const STATUS_FIREPROOF := &"fireproof"
const STATUS_BURNT_OUT := &"burnt_out"
const STATUS_FIREBREAK := &"firebreak"
## The Mender's (docs/backlog/statuses.md). Wilted I / II: healing it receives is halved / nothing. Healing: HP at each of its
## next turn starts. Lifebond: its hits restore HP to it. Ward Seed: it can't gain a tier I bad status. Empowered: its next tiered
## skill counts one tier higher. Pollen: its next hit is die steps up.
const WILTED_MULT := {&"wilted_1": 0.5, &"wilted_2": 0.0}
const STATUS_HEALING := &"healing"
const STATUS_LIFEBOND := &"lifebond"
const STATUS_WARD_SEED := &"ward_seed"
const STATUS_EMPOWERED := &"empowered"
const STATUS_POLLEN := &"pollen"
const GROVE_DICE := "1d4"
## The Thornweaver's (docs/backlog/statuses.md). Snared I: Restrained I. II: and it can't walk. III: it loses its next turn.
## Disarmed I / II: its weapon attacks and skills are a die step down / can't be used. Tangled I / II: when it walks, the unit it
## is tied to is dragged 1 / 2 tiles after it. Briar Ward: brambles don't Restrain it or stop its walk.
const STATUS_BRIAR_WARD := &"briar_ward"
const TANGLE_DRAG := {&"tangled_1": 1, &"tangled_2": 2}
## The Earthshaper's (docs/backlog/statuses.md). Petrified I: each AP walks 1 tile less. II: it can't walk. III: it loses its next
## turn and takes half damage until then. Sunk I / II: it counts 1 / 2 height levels lower. Ironhide: +2 AC. Earth Mantle is an
## Armor Up now (SkillDef.armor_buff_share). Stoneform: half damage, and it can't walk.
const SUNK_LEVELS := {&"sunk_1": 1, &"sunk_2": 2}
const STATUS_IRONHIDE := &"ironhide"
const IRONHIDE_AC := 2
const STATUS_STONEFORM := &"stoneform"
## Stone ground: stone (walls) blocks walking and sight; raised ground and stone stand one level higher.
const STONE_GROUND: Array[StringName] = [&"stone", &"raised"]
const SURFACE_HEIGHT := {&"raised": 1, &"stone": 1}
## The Tremor rework (docs/decisions/combat/2026-11-12-tremor-rework.md). Tremor Pulse's tremor is the Quakebreaker's ground: the
## tiles within TREMOR_RADIUS of the caster, moving with it. Rooted (Calcify): it can't walk through its next turn. Burrowed (Dive):
## underground, it can't be targeted and its turns pass. Hourglass (Hourglass Armor): its next big physical hit lands over 6 ticks.
const TREMOR_DICE := "1d4"
const TREMOR_RADIUS := 2
const STATUS_ROOTED := &"rooted"
## The Windwalker's wind statuses (docs/decisions/combat/2026-11-14-windwalker-rework.md). They last through the unit's next turn.
const STATUS_TAILWIND := &"tailwind"
const STATUS_HEADWIND := &"headwind"
const STATUS_AIRBORNE := &"airborne"
const WIND_STATUS_TURNS := 2
const HEADWIND_RANGE := 2
const AIRBORNE_JUMP := 99   # Airborne walks over any height
const STATUS_BURROWED := &"burrowed"
const STATUS_HOURGLASS := &"hourglass"
## Boulder: tiles a Pulse (it rolls one tile every PULSE_TICKS / BOULDER_STEP ticks), most tiles.
const BOULDER_STEP := 3
const BOULDER_MAX := 9
## Bedrock Knock's ring damage on a unit stepping onto it.
const KNOCK_DICE := "1d4"
## Challenged II and III: damage to anyone but the challenger is cut this much (DAMAGE_CUT_MAX). Challenged I keeps its own cut.
const CHALLENGED_CUT := {&"challenged_2": 0.40, &"challenged_3": 0.40}
## Positive statuses of the Sentinel backlog (docs/backlog/statuses.md). Guarded: + Armor and Barrier points.
## Mending (Shore Up) is an Armor Up now.
const STATUS_GUARDED := &"guarded"
const GUARDED_POINTS := 4
## Slow I: each AP walks this many tiles less, never below one tile.
const SLOW1_TILES := 1.0
## Vulnerable I / II / III: damage taken from every hit, added to the hit's damage percent (BONUS_PERCENT_MAX holds).
const VULNERABLE_PERCENT := {&"vulnerable_1": 0.10, &"vulnerable_2": 0.20, &"vulnerable_3": 0.30}
## How long a stack payoff's status lasts: statuses tick at the unit's own turn start, so 2 = through its next turn.
const PAYOFF_STATUS_TURNS := 2

## The family a status id belongs to, or &"" when it has no tiers.
static func status_family(id: StringName) -> StringName:
	return STATUS_FAMILY[id][0] if STATUS_FAMILY.has(id) else &""

## Any negative status id's tier, its numeral: a family's tier, 3 for Stunned / Silenced, 2 for Slow II / Strained II, else 1.
static func status_tier_any(id: StringName) -> int:
	if STATUS_FAMILY.has(id):
		return int(STATUS_FAMILY[id][1])
	if EFFECT_TIER3.values().has(id):
		return 3
	if EFFECT_TIER2.values().has(id):
		return 2
	return 1

## A status id's tier within its family: 1-3, or 0 when it has no tiers.
static func status_tier(id: StringName) -> int:
	return int(STATUS_FAMILY[id][1]) if STATUS_FAMILY.has(id) else 0
## What the player reads for an effect id the stacks land.
const EFFECT_NAMES := {&"weakened": STATUS_NAMES[&"weakened"], &"movement_cripple": STATUS_NAMES[&"movement_cripple"], &"cast_cripple": STATUS_NAMES[&"cast_cripple"], &"stun": STATUS_NAMES[&"stun"], &"silence": STATUS_NAMES[&"silence"]}

## A status id's name for the player: the tiered name, else the id capitalised (positive statuses have no tier).
static func status_name(id: StringName) -> String:
	return String(STATUS_NAMES.get(id, String(id).capitalize()))
## Strained: every ability costs this much more.
const STRAINED_AP := 1.0
## A stun-resistant unit (the boss) loses this much AP instead of its turn.
const STUN_RESIST_AP_LOSS := 2.0
const TIER2_TURNS := 2
