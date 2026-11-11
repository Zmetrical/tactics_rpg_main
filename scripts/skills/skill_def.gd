extends "res://scripts/battle/ability.gd"
## A learnable class skill. It is an Ability (cost, range, dice, hotbar, tooltips all keep working) plus the
## learning requirement: a rank in one or more disciplines ("Requires 2 Rogue", or "Requires 2 Cinder, 1 Torrent").
##
## `school` / `subschool` (read by the tooltip) are filled from discipline / archetype, so the card subtitle
## shows e.g. "ROGUE . ASSASSIN" with no UI change.

const Discipline = preload("res://scripts/skills/discipline.gd")
const AbilityBase = preload("res://scripts/battle/ability.gd")

## Weapon families (Weapons.Type) this skill can be used with. Empty = none needed.
var required_weapons: Array[int] = []
## What this leaves on the ground where it lands (Battlefield.apply): fire, water, cold, oil, brambles, rubble, smoke, wind, lightning.
var ground: StringName = &""
## Healing: damage_dice restores HP on an ally. Cleanses also removes CombatTuning.BAD_STATUSES.
## Only the named recruit who owns this skill can learn it (data/run/recruits.gd). Empty = anyone.
var personal_to := ""
var heals := false
var cleanses := false
## Support instants, aimed at an ally like healing. Restores Physical Armor / Magic Barrier, up to the ally's max.
var restores_armor := 0
var restores_barrier := 0
## Riders on a victim that was hit and survived (Battle._skill_riders): tiles pushed straight back (a blocked push bumps for
## PUSH_BUMP_DAMAGE), tiles pulled toward the user, SPD lost until its next turn starts, and Challenged (WeaponVariants).
var push_tiles := 0
var pull_tiles := 0
var spd_down := 0
var challenges := false
## A push that something blocks stops the unit early. True: it takes the bump (PUSH_BUMP_DAMAGE) too. False: no bump,
## for skills that don't say so (docs/backlog/vanguard_skills.md, "Rules for all control skills").
var push_bumps := true
## The area is centred on the user, who is not in it: aimed at its own tile (Explosive Breach).
var around_self := false
## Swaps places with the ally aimed at, in a clear straight line, with no opportunity attacks (Battle._swap).
var swaps := false
## Leaps to the free tile next to the target nearest the user, up to Move - 1 tiles, over units and gaps, then strikes (Battle._leap_tile).
var leaps := false
## Key into Discipline.DEFS.
@export var discipline: StringName = &""
## Key into that discipline's archetypes.
@export var archetype: StringName = &""
## Stable id, used by the catalog and saves.
@export var skill_id: StringName = &""
## Discipline id -> minimum rank. The unit needs ALL of them. `discipline` (above) is the primary one: it sets the
## stat and the school label. Empty = 1 rank in `discipline`.
@export var requirements: Dictionary = {}
@export var school: String = ""
@export var subschool: String = ""

## Optional status this skill puts on every victim it damages (Unit.statuses id -> turns). "" = none.
## Ids Rules already reads: exposed, restrained, obscured. `wet` is read by `vs_status` below.
@export var apply_status: StringName = &""
## Spends the target's Armor Shred (physical) or Fracture (magical) on a status tier when it lands: Battle._consume_stacks.
@export var consumes_stacks := false
@export var apply_status_turns: int = 1
## Optional rider: victims that have this status take their damage multiplied by `vs_status_mult`.
@export var vs_status: StringName = &""
@export var vs_status_mult: float = 1.0

## --- Tiers (docs/decisions/combat/2026-11-11-skill-tiers-and-tiered-statuses.md) ---
## Base, Tier 2, Tier 3, picked while aiming. Each tier costs ENERGY_PER_TIER more Energy and raises the numbers in `tier_values`.
var max_tier := 1
## Property name -> one value per tier, Base first ({"pull_tiles": [3, 4, 5]}). The Base value is also the property's own value.
var tier_values: Dictionary = {}
## One short line per tier, Base first, for the tooltip.
var tier_text: Array[String] = []
## On a copy from at_tier(): its tier and the skill it was made from. Cooldowns and memory belong to the source (Unit.root_of).
var tier := 1
var tier_source: AbilityBase = null

## --- Stack payoffs (docs/backlog/vanguard_skills.md, "What the stacks buy") ---
## Rows of [lowest stack count, status id], lowest first. When set, the skill spends every Armor Shred (physical) or
## Fracture (magical) stack on a target that survives and lands the status of the highest row the count reaches
## (Battle._consume_stacks). Empty = the shared cascade, if `consumes_stacks`.
var stack_table: Array = []
## The target needs at least this many stacks for the skill to be aimed at it. Kept unless `spends_needed_stacks`.
var needs_stacks := 0
var spends_needed_stacks := false

## --- Sentinel batch (docs/decisions/combat/2026-11-11-sentinel-skills.md) ---
## Rolls the wielded weapon's dice and bonus in place of `damage_dice`, `die_steps` steps up (+2 sides each) or down (Rules.dice_of).
var weapon_dice := false
var die_steps := 0
## Leaps (`leaps`) this many tiles farther than Move - 1.
var leap_bonus := 0
## The user restores Armor equal to half the damage it dealt, at most this much (Bastion Blow). 0 = none.
var armor_from_damage := 0
## Each unit hit restores this much Armor, up to its max (Hold Fast). "" = none.
var restore_armor_dice := ""
## around_self: the user is in its own area too (Hold Fast).
var includes_self := false
## The user can't walk for the rest of this turn (Hold Fast, Shore Up).
var roots_user := false
## A guard the user keeps until its next turn (Battle._set_guard): &"burden", &"wall", &"vigil" or &"watch", and its number.
var guard: StringName = &""
var guard_amount := 0
## An Instant that answers a hit (Battle hit windows): &"self" when the user was hit in melee (Counter Cut), &"ally" when an
## ally within its weapon's reach was (Reprisal). It can only be aimed at the attacker.
var retaliates: StringName = &""
## The +% a retaliation deals when the user hasn't moved this turn (Counter Cut).
var still_bonus := 0.0
## A support skill aimed at an ally also reaches this many more allies within its range, the most worn first (Shore Up).
var extra_allies := 0

## --- Assassin batch (docs/decisions/combat/2026-11-11-assassin-skills.md) ---
## Moves the user instead of hitting (Battle._use_move_skill): &"to_smoke" (Vanish), &"behind" (Shadowstep), &"to_tile" (Slip the Net).
var moves_user: StringName = &""
## Aimed at a tile, which may be empty (Vanish, Slip the Net, Smokescreen).
var aims_tile := false
## Channels its `ground` for this many ticks: it lasts while the user channels (Battle channels). 0 = plain ground.
var channel_ticks := 0
## Pendulum: walks up to this many tiles to a free tile next to the target, strikes, then returns. 0 = none.
var leap_reach := 0
var returns := false
## On a hit against an Exposed I or Restrained I target: 1 AP back, once a turn (Exploit).
var exploit := false
## Seam Strike: +1% damage for each 2% of the target's Physical Armor gone, up to this fraction.
var seam_max := 0.0
## Isolate: tiles the target is moved straight away from its nearest ally.
var isolate_tiles := 0
## Pivot Throw: swap tiles with the target, which ends facing away from the user.
var pivots := false
## Tempo: &"bide" (your next turn comes right after the chosen enemy's) or &"baton" (swap turn-order places with an ally).
var tempo: StringName = &""

## --- Skirmisher batch (docs/decisions/combat/2026-11-11-skirmisher-skills.md) ---
## Free tiles of walking it gives the user this turn, with no opportunity attacks for the rest of it (Flowing Cut, Tumble).
var grants_walk := 0
## The damage is this share of the roll (Nick, Pinwheel). 1 = all of it.
var damage_scale := 1.0
## Armor Shred each unit it hits gains on top (Nick, Needle Rain).
var adds_shred := 0
## around_self: enemies only (Pinwheel, Harry).
var enemies_only := false
## Ricochet Shot: the nearest other enemy within 3 of the target is hit too, for this share. 0 = none.
var ricochet := 0.0
## Running Shot: Advantage when the user's Stride is at least this, in place of the weapon's condition. 0 = none.
var stride_adv := 0
## Build Speed: +1 damage per tile of Stride, at most this. 0 = none.
var stride_bonus_max := 0
## Moving Target: usable only with at least this Stride. 0 = none.
var stride_needed := 0
## Change of Prey: 1 AP back when the target is an enemy the user hasn't hit this turn, once a turn.
var spread_refund := false
## Keep the Beat: usable only with at least this Spread. 0 = none.
var spread_needed := 0
## Keep the Beat (the user), Call the Cue (the ally): the next turn comes this many ticks sooner (Unit.hurry).
var hurries := 0
## Keep the Beat: how many of the user's next turns come sooner, the first now and one more as each turn ends.
var beat_turns := 1
## Scatter Kick: after the push, the user steps into the tile the target left.
var scatter := false

## --- Deadeye batch (docs/decisions/combat/2026-11-11-deadeye-skills.md) ---
## Bullseye Line: fires down the Sightline toward the aim; every unit on it is hit, those behind the first for `line_share`.
var sightline := false
var line_share := 0.5
## Unbroken Aim: +2 for each shot in a row at the Quarry while Settled, at most this. 0 = none.
var quarry_max := 0
## Double Nock: how many times it shoots its one target.
var shots := 1
## Sunder Bolt: its damage reaches only Physical Armor.
var armor_only := false
## Snap Interrupt: a charging target's charge lands this many ticks later.
var delays_charge := 0
## Plant Your Feet: Planted, for this much range on your shots, until you walk.
var planted_range := 0
## Spotter's Call: the ally becomes your Spotter: your shots at enemies within 2 of it get this much more to hit.
var spotter_bonus := 0

## --- Pathfinder batch (docs/decisions/combat/2026-11-11-pathfinder-skills.md) ---
## Drive Back: the target is pushed this many tiles straight away from the ally next to it.
var drive_tiles := 0
## Disengage Volley: aimed at an ally, it hits every enemy next to that ally.
var around_ally := false
## Hound: one die step up against an enemy whose Stride on its last turn was at least this. 0 = none.
var hound_tiles := 0

## --- Thunderer batch (docs/decisions/combat/2026-11-11-thunderer-skills.md) ---
## Lightning: every Thunderer skill and Spark. Insulated, Conductive and Charge read it.
var lightning := false
## Arc Jump: after the target, it jumps to the nearest other unit within 2, this many times, each for half.
var arc_jumps := 0
## Crowd Surge: one die step up per other enemy within 1 of the target, at most this.
var crowd_steps_max := 0
## Bridge: the target and the nearest other enemy within 4 of it, and every unit on the line between.
var bridges := false
## Eyewall: the area skips its center tile.
var hollow := false
## Resonance: +2 per Fracture on each enemy hit, at most this. 0 = none.
var fracture_bonus_max := 0
## Sheet Lightning: a band this wide across the target, crosswise to the caster. 0 = none.
var band_width := 0
## Ground Fault: every other unit in the target's water; the target none. Smoke Arc: every unit in the aimed smoke.
var pool_except_target := false
var smoke_pool := false
## Discharge: one die step up per Charge, then spends them.
var discharges := false
## Board objects (Battle.board_objects): &"orb" (Thunder Orb), &"head" (Thunderhead), &"roll" (Rolling Thunder), &"ball" (Ball Lightning).
var board_object: StringName = &""
## Their dice: the orb's return hit, the head's and the roll's and the ball's every hit.
var object_dice := ""
## Their life in ticks (the orb's out-time, the head's hold, the ball's stay), or the roll's length in tiles.
var object_ticks := 0
## Borrowed Lightning: the ally's next weapon strike also hits every other unit in the target's water for this share.
var arcing_share := 0.0
## Faraday Veil: allies within the area are Insulated.
var insulates := false

## --- Windwalker batch (docs/decisions/combat/2026-11-11-windwalker-skills.md) ---
## The wind's move (Battle._use_wind_skill): &"nudge", &"slipstream", &"haul", &"swap", &"vortex", &"whirl", &"drive",
## &"redirect". `wind_tiles` is its number: tiles moved, glide, places turned, or the shift.
var wind: StringName = &""
var wind_tiles := 0
## After the target, a second click on a tile beside it picks the direction (BattleView, Battle.use_ability's `dir`).
var aim_direction := false
## One more Energy when an enemy is moved (Nudge, Gust Swap).
var enemy_energy_extra := false
## The area is a square (3x3 at radius 1), not a diamond (Squall).
var square := false
## Magic that wears down Physical Armor in place of Magic Barrier (Sandblast).
var hits_armor := false
## A channeled wall this many tiles wide, crosswise to the line from the caster (Fogbank, Wind Wall). 0 = the area.
var wall_width := 0
## A defensive Instant that heals nobody: it fits the hit side's stack windows (Redirect).
var defensive := false
## Drift Bank: its channeled smoke drifts one tile along the Wind Heading each Pulse.
var drifts := false

## --- Tidecaller batch (docs/decisions/combat/2026-11-11-tidecaller-skills.md) ---
## Bound: used only while the caster channels water, from a tile of it (range counts from the nearest), without breaking it.
var bound := false
## The target must stand in the caster's own channeled water.
var needs_in_water := false
## How a channel lays its water: &"square2" (Tide Pool), &"spring" (around the caster, moving with it), &"moat" (around an ally).
var channel_shape: StringName = &""
## Water Tentacle: a line this long from the aimed water tile in the chosen direction.
var tentacle := 0
## Wellspout: every ally in the caster's water restores this much Barrier.
var water_allies := false
var restore_barrier_dice := ""
## Rinse: washes up to this many stacks off the ally.
var rinse := 0
## The second click may be any tile, not only one beside the target (Spout Lift). Its offset is Battle.use_ability's `dir`.
var aim_two := false

## --- Frostbinder batch (docs/decisions/combat/2026-11-11-frostbinder-skills.md) ---
## The target must stand on the caster's own channeled ice (Deep Freeze); the aimed tile must be its ice (Icicle Burst, Ice Block).
var needs_on_ice := false
var aim_own_ice := false
## The target must be Wet I: refused at use, and a charged one does nothing if it isn't when it lands (Absolute Zero).
var needs_wet := false
## Flash Freeze: a Wet I target loses Wet I and takes the hit this many die steps up.
var consumes_wet_steps := 0
## Cold Read: one die step up against a target that didn't walk on its last turn.
var reads_still := false
## Frostbite Mark: the next hit on the target before its next turn is this many die steps up. 0 = none.
var frostbite_steps := 0
## Shatterpoint: the ice in its area turns to water.
var shatters := false
## Glaze: the caster's ice spreads under the target.
var glazes := false

## --- Firebrand batch (docs/decisions/combat/2026-11-11-firebrand-skills.md) ---
## Radiance: every Firebrand skill. Its condition is a target facing the caster (glare); it skips allies, and Blinds an ally in
## its area that faces the caster.
var radiant := false
## Noon Beam: a line from the caster toward the aim this many tiles long; every unit on it is hit.
var beam_line := 0
## Solar Flare: every enemy in the caster's light that faces it. Eclipse: only enemies facing the caster are hit.
var flare := false
var facing_only := false
## Noon Beam: targets facing the caster take it this many die steps up.
var facing_steps := 0
## Moth to Flame: the target must face the caster.
var needs_facing := false
## Dazzle Turn: every enemy within the area turns to face the caster.
var dazzles := false
## Dispel the Shadows: clears smoke in its square area, and Obscured I and Concealed on everyone in it.
var dispels := false

## --- Pyromancer batch (docs/decisions/combat/2026-11-12-pyromancer-skills.md) ---
## Fire: every Pyromancer skill. Fireproof stops it, Scorched raises it, Burnt Out forbids it.
var fire := false
## The aimed tile must be the caster's own channeled fire (Flame Burst).
var aim_own_fire := false
## Combust: a Burning target loses its Burning for a die step per step of it.
var combusts := false
## Flashover: every fire tile within its radius of the caster flares (units on them are hit), then goes out.
var flashover := false
## Detonate: the oil in its square explodes (units on it are hit), then is gone.
var detonates := false
## Cinder Rain: the oil and brambles in its square catch fire.
var lights_area := false
## Burnout: afterwards the caster's channel ends and it can't cast fire on its next turn.
var burns_out := false
## Contagion: if the target falls while Burning before its next turn, its Burning passes on.
var contagion := false
## Wildfire: its channeled fire spreads into oil and brambles beside it each Pulse.
var spreads := false

## --- Mender batch (docs/decisions/combat/2026-11-12-mender-skills.md) ---
## Every ally standing in the caster's own Grove (Bloom Burst, Pollen Lift). The target must stand in it (Quickening).
var grove_allies := false
var needs_in_grove := false
## Triage: heals the ally with the lowest HP in range, wherever it is aimed.
var triage := false
## Mend Chain: after the ally, the heal jumps this many times to the nearest other ally within 2, for half.
var heal_jumps := 0
## Graft: moves up to this much of the caster's own HP to the ally.
var graft := 0
## Purge: removes this many of the ally's highest-tier bad statuses. Absorb Affliction: moves them onto the caster, a tier lower.
var purges := 0
var absorbs := 0
## Rescue Bloom: stands a Down ally up from range.
var rescues := false
## Extend: the ally's good statuses each last this many more turns.
var extends_buffs := 0
## Lifebond, Pollen Lift, Regrowth: their number (HP per hit, die steps, the Healing dice) rides on the status.
var buff_amount := 0
var buff_dice := ""

## --- Thornweaver batch (docs/decisions/combat/2026-11-12-thornweaver-skills.md) ---
## Hedge Line: a walk into its brambles ends there. Thorn Burst: aimed at a tile of the caster's own brambles.
var hedge := false
var aim_own_brambles := false
## Grasping Roots, Vine Lasso: the target is pulled up to this many tiles toward the caster's nearest brambles.
var pulls_to_brambles := 0
## Pull Together: the target and the nearest other unit of its side within this many tiles are pulled 1 tile toward each other.
var pull_together := 0
## Creeping Vines: the caster's brambles grow this many tiles toward the target.
var creeps := 0
## Thorn Harvest: hits every unit on the caster's brambles, then those brambles are gone.
var harvest := false
## Untangle: frees an ally of Restrained, Snared and Tangled.
var untangles := false
## Strangling Growth: a Restrained target's next turn comes this many ticks later. needs_restrained: only at a Restrained target.
var delays_turn := 0
var needs_restrained := false
## Snag: die steps up against a Restrained target.
var restrained_steps := 0
## Barbs: a magic skill whose stacks are Armor Shred, not Fracture.
var shreds_armor := false

## --- Earthshaper batch (docs/decisions/combat/2026-11-12-earthshaper-skills.md) ---
## Shrapnel: aimed at a tile of the caster's stone, which breaks.
var aim_own_stone := false
## Rockslide: units on the caster's raised ground slide this many tiles, toward the aimed tile's side.
var rockslide := 0
## Boulder: the first unit on the line toward the aim is hit and pushed 1 tile.
var boulder := false
## Collapse: the target's tile sinks one level for this many ticks.
var sinks_tile := 0
## Earthen Lift: the ally steps to a free tile beside it, which rises one level for this many ticks.
var lifts := 0
## Rift: units within 1 of a 4-tile line from the caster are pushed this many tiles away from it.
var rift := 0

## --- Quakebreaker batch (docs/decisions/combat/2026-11-12-quakebreaker-skills.md) ---
## Fault Line: every unit on a 5-tile line from the caster toward the aim. quake_mark: the caster remembers the tiles for Aftershock.
var quake_line := false
var quake_mark := false
## Aftershock: the caster's last quake again, at this share of its dice.
var aftershock := 0.0
## Edge Collapse: units within this many tiles of the caster's Fissure are pulled 1 tile onto it.
var edge_pull := 0
## Seismic Lag: every enemy in the caster's Quake zone.
var quake_enemies := false
## Tremor Pulse: a channel that hits enemies near the caster each Pulse.
var tremor := false
## Caster Hunter: die steps up on a unit that cast a spell since its last turn. Barrier Breaker: doubled on Magic Barrier, no further.
var hunts_casters := 0
var barrier_breaker := false
## Groundbreaker: channeled tiles within this square radius of the aim are torn up.
var breaks_ground := 0
## Upend: only at an enemy on higher ground; it is thrown 1 tile down.
var upends := false

## The skill as used at `t` (1 = Base): this skill itself at Base, else a copy with that tier's numbers in place.
func at_tier(t: int) -> AbilityBase:
	var src = tier_source if tier_source != null else self   # untyped: this script can't name its own class
	t = clampi(t, 1, maxi(int(src.max_tier), 1))
	if t == 1:
		return src
	var copy = _copy_of(src)
	for key: String in src.tier_values.keys():
		var row: Array = src.tier_values[key]
		copy.set(key, row[mini(t, row.size()) - 1])
	copy.tier = t
	copy.tier_source = src
	return copy

## A copy of this skill (at its own tier) rolling `dice` instead: Crowd Surge and Discharge step their dice up per use.
func with_dice(dice: String) -> AbilityBase:
	var src = tier_source if tier_source != null else self
	var copy = _copy_of(self)
	copy.damage_dice = dice
	copy.tier_source = src
	return copy

static func _copy_of(src) -> AbilityBase:
	var copy = (src.get_script() as Script).new()
	for p: Dictionary in src.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			copy.set(p["name"], src.get(p["name"]))
	copy.resource_name = src.resource_name
	return copy

## The requirements that apply, never empty.
func all_requirements() -> Dictionary:
	return requirements if not requirements.is_empty() else {discipline: 1}

func is_hybrid() -> bool:
	return all_requirements().size() > 1

## "Requires 2 Rogue" or "Requires 2 Cinder, 1 Torrent".
func requirement_text() -> String:
	var parts: Array[String] = []
	var reqs := all_requirements()
	for id: StringName in reqs.keys():
		parts.append("%d %s" % [int(reqs[id]), Discipline.display_name(id)])
	return "Requires " + ", ".join(parts)
