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
## Armor Up / Barrier Up points each unit it reaches gains (Unit.add_defense_buff), aimed at an ally like healing.
var armor_buff := 0
var barrier_buff := 0
## Turns those buffs last. 0 = Tuning.DEFENSE_BUFF_TURNS.
var buff_turns := 0
## Earth Mantle: the Armor buff is at least this share of the ally's own Armor.
var armor_buff_share := 0.0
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
## The user gains Armor Up equal to half the damage it dealt, at most this much (Bastion Blow). 0 = none.
var armor_from_damage := 0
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
## Seam Strike: +5% damage for each Armor point the target is below its own (Unit.resist_lost), up to this fraction.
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
## The Vanguard's skills that change with the weapon (docs/decisions/combat/2026-11-16-vanguard-conjuration.md): on a hit, the
## wielder's melee family adds its rider (Battle._weapon_rider).
var weapon_rider := false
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
## The owner's Ranger additions of 2026-11-15 (docs/decisions/combat/2026-11-15-ranger-additions.md): &"boomerang", &"prey",
## &"barbed", &"running", &"momentum" (Pathfinder), &"returning", &"barrage" (Deadeye). Battle._use_ranger runs them.
var ranger_kind: StringName = &""
## Barbed Tether's extra Shred, Running Fire's tiles, Momentum's hits, Barrage Stance's enemies.
var ranger_n := 0
## Returning Bolt's share on the way back.
var ranger_share := 0.0
## Prey Circuit's stray arrows.
var ranger_dice := ""
## Unbroken Aim: +2 for each shot in a row at the Quarry while Settled, at most this. 0 = none.
var quarry_max := 0
## Double Nock: how many times it shoots its one target.
var shots := 1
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

## --- Thunderer (docs/decisions/combat/2026-11-11-thunderer-skills.md, reworked 2026-11-15: 2026-11-15-thunderer-rework.md) ---
## Lightning: every Thunderer skill. Insulated, Conductive and Reverb read it.
var lightning := false
## Arc Jump, Crescendo: after the target, it jumps to the nearest other unit within 2, this many times.
var arc_jumps := 0
## Crescendo: each jump rolls one die step up, not half.
var crescendo := false
## Bridge: the target and the nearest other enemy within 4 of it, and every unit on the line between.
var bridges := false
## Eyewall: the area skips its center tile.
var hollow := false
## Board objects (Battle.board_objects): &"orb" (Thunder Orb), &"roll" (Rolling Thunder), &"cell" (Storm Cell),
## &"wire" (Live Wire), &"picket" (Picket Line).
var board_object: StringName = &""
## Their dice: the orb's return hit, the roll's, the cell's bolts, the wire's links, the picket line's.
var object_dice := ""
## Their life in ticks (the orb's out-time, the cell's and wire's channel, the picket line's), or the roll's length in tiles.
var object_ticks := 0
## Faraday Veil: allies within the area are Insulated.
var insulates := false
## Far Bolt: +1 for each tile past 2 to the target, at most this. 0 = none.
var far_max := 0
## Carom: a line of this many tiles in all, bouncing off walls and the map edge up to carom_bounces times.
var carom_tiles := 0
var carom_bounces := 0
## Trident, Winding Bolt: path aim, 3 straight legs of up to this many tiles in any of 8 directions (Battle.aim_path).
var path_leg := 0
## Trident: the path stops on the first unit it meets.
var path_first := false
## Forked Lightning: the fan's rows behind the target, 3 wide then 5 (never wider).
var fork_depth := 0
## Live Wire: the last link's hit when the channel ends.
var wire_end := ""
## Rebound: the exit hit, as a share of the roll.
var rebound_share := 0.0
## Thunderclap: always locks on the unit aimed at; every other unit within clap_reach takes half; a Conductive enemy
## struck bursts later for clap_burst to every unit within 1.
var locks_on := false
var clap_reach := 0
var clap_burst := ""

## --- Windwalker (docs/decisions/combat/2026-11-11-windwalker-skills.md, reworked 2026-11-14: 2026-11-14-windwalker-rework.md) ---
## The wind's move (Battle._use_wind_skill): &"nudge", &"haul", &"whirl", and the Tidecaller's &"grasp" and &"crest";
## the wind statuses &"tailwind", &"headwind", &"glide". `wind_tiles` is its number: tiles moved, places turned, Move, glide tiles.
var wind: StringName = &""
var wind_tiles := 0
## After the target, a second click on a tile beside it picks the direction (BattleView, Battle.use_ability's `dir`).
var aim_direction := false
## One more Energy when an enemy is moved (Nudge).
var enemy_energy_extra := false
## The area is a square (3x3 at radius 1), not a diamond.
var square := false
## A channeled wall this many tiles wide, crosswise to the line from the caster. 0 = the area.
var wall_width := 0
## A defensive Instant that heals nobody: it fits the hit side's stack windows.
var defensive := false
## A storm this skill plants (Battle._use_storm): &"hurricane", &"tornado", &"convergence", &"gust" (Rolling Gust),
## &"fan" (Fan Gale), &"orbit_guard", &"front" (Gust Front).
var storm: StringName = &""
## A Bound skill on a storm (Battle._use_storm_mod): &"screen" (Wind Wall), &"drift" (Drift Bank), &"clear" (Clear the Air),
## &"cage", &"counterspin", &"anchor", &"surf", &"orbit", &"hold", &"veer".
var storm_mod: StringName = &""
## The storm's or the Bound skill's number: tiles, Pulses, push, width, smoke ticks, Rooted turns, bonus a tile or reach.
var storm_n := 0
## Return Gust: the share of the blocked hit sent back to the attacker.
var storm_share := 0.0

## --- Tidecaller batch (docs/decisions/combat/2026-11-11-tidecaller-skills.md) ---
## Bound: used only while the caster channels water, from a tile of it (range counts from the nearest), without breaking it.
var bound := false
## The target must stand in the caster's own channeled water.
var needs_in_water := false
## How a channel lays its water: &"square2" (Tide Pool), &"spring" (around the caster, moving with it), &"moat" (around an ally).
var channel_shape: StringName = &""
## Water Tentacle: a line this long from the aimed water tile in the chosen direction.
var tentacle := 0
## Wellspout: every ally in the caster's water gains the skill's Barrier Up.
var water_allies := false
## Rinse: washes up to this many stacks off the ally.
var rinse := 0
## The second click may be any tile, not only one beside the target (Spout Lift). Its offset is Battle.use_ability's `dir`.
var aim_two := false

## --- Frostbinder batch (docs/decisions/combat/2026-11-11-frostbinder-skills.md) ---
## The target must be Wet I: refused at use, and a charged one does nothing if it isn't when it lands (Absolute Zero).
var needs_wet := false
## Flash Freeze: a Wet I target loses Wet I and takes the hit this many die steps up.
var consumes_wet_steps := 0
## --- Frostbinder rework (docs/decisions/combat/2026-11-12-frostbinder-rework.md) ---
## A shard attack: its main hit resets its cooldown on a Chilled enemy, spending the Chilled, then it shatters: &"spray" (8 ways,
## frost_n tiles), &"cross" / &"saltire" (4 ways to a wall or an enemy), &"splash" (the enemies next to the target).
## Shards that hit an enemy stick in it; the shatter chills the Wet I enemies it hits.
var shard: StringName = &""
var shatter_dice := ""
## Skills with their own behaviour (Battle._use_frost): &"burst" (Shard Burst), &"spear" / &"hail" / &"sleeper" (held),
## &"heart" / &"stream" (channels), &"spread" (Spread the Frost), &"shell" (Frost Shell, as a status rider).
var frost_kind: StringName = &""
## Ice Shard: shatter reach. Spread the Frost: reach. Frost Shell: the shell's HP.
var frost_n := 0
## Long Icicle: one die step up against a target this many tiles away or more. 0 = none.
var far_tiles := 0

## --- Firebrand (the duelist mage, reworked 2026-11-15: docs/decisions/combat/2026-11-15-firebrand-rework.md) ---
## Every Firebrand skill: its Advantage is a target standing on fire (or Kindled), and its spells skip allies.
var radiant := false
## What it does (Battle._use_firebrand): the orbs (&"aura_orb", &"nova_orb", &"throw", &"recall", &"twin", &"step", &"decoy"),
## the sprays (&"pincer", &"sweep", &"corner", &"ring", &"crescent", &"wheel", &"boomerang", &"spiral", &"roast", &"fanning",
## &"crossfire"), the orb-bound spells (&"closing", &"flicker", &"wheel_nova"), the moves (&"rush", &"hop") and &"cauterize".
var duel: StringName = &""
## A Sweet Spot spell: a unit on its Sweet Spot takes it two die steps up; it can start from a Nova Orb.
var sweet := false
## A count: the Nova Orb's HP, Twin Orbs' reach, Pyre Rush's tiles, Decoy Orb's hits.
var duel_n := 0
## The Aura Orb's and Flicker Lines' dice.
var duel_dice := ""

## --- Pyromancer batch (docs/decisions/combat/2026-11-12-pyromancer-skills.md, reworked 2026-11-15: 2026-11-15-pyromancer-rework.md) ---
## The rework's shapes and uses (Battle._fire_shape, Battle._use_pyro): &"burst", &"pursuit", &"lance" (Feed), &"pillar", &"rays",
## &"hellring", &"breath", &"cook", &"necro", &"slide", &"shield", &"snap" (Ivo's).
var pyro: StringName = &""
## Necrofire's turns, Ember Shield's most Barrier.
var pyro_n := 0
## Feed: usable while you channel; a tile of your fire within 2 goes out and the skill works from it.
var feeds := false
## Kindling Dart: Burn stacks it adds.
var burn_stack := 0

## --- Verdant rework (docs/decisions/combat/2026-11-15-verdant-rework.md): what it does (Battle._use_verdant): the Thornweaver's
## &"pitcher", &"leash", &"mirror", &"seed", &"sprout", &"mass_sprout", &"taproot", &"sap", &"vine", &"spore", &"rescue", &"bloom",
## &"overgrowth", &"parasite", &"burrow", &"harvest", &"seed_spit"; the Mender's &"cocoon", &"kindred", &"leap", &"drift".
var verdant: StringName = &""
## A count: spit or place range, Seed ticks, Mass Sprout's damage, Rescue Vine's tiles, Overgrowth's spread.
var verdant_n := 0
## Sap Blob's burst.
var verdant_dice := ""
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

## --- Tremor rework (docs/decisions/combat/2026-11-12-tremor-rework.md) ---
## Tremor's damage is physical but builds Fracture (set for every Tremor skill by the catalog).
var fracture_physical := false
## Shrapnel, Push-Pull Wall: aimed at a tile of the caster's stone; stone_min / stone_max: how far that stone may be from it.
var aim_own_stone := false
var stone_min := 0
var stone_max := 0
## Tremor Pulse: a channel that hits enemies on the caster's tremor each Pulse.
var tremor := false
## A Tremor skill with its own behaviour (Battle._use_tremor): a tick sequence, a moving stone, a tunnel, a charge modifier.
var tremor_kind: StringName = &""
## Fault Field: its channel anchors the caster, restores lost Armor, ends enemy walks at its edge and only death breaks it.
var fault_field := false
## Its tiered number (tiles, ticks, stacks, threshold), its tiered share, and a second dice (Ripple Spike's ring, Closing Fault's
## centre, Crag Toss's lone-target bonus).
var tremor_n := 0
var tremor_share := 0.0
var tremor_dice2 := ""
## Fault Spike: only at a unit standing on rubble.
var needs_on_rubble := false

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
