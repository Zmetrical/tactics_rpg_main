extends RefCounted
## Every learnable skill, as data. Two per archetype to start (a rank 1 skill and a rank 2 skill).
## Add one by appending a row to ROWS. Numbers are first-pass: tune them here.
##
## Only mechanics the engine already has are used: damage dice / type, scaling, area, charge time,
## cooldown, and the status riders on SkillDef (exposed / restrained / wet). Effects the engine can't do yet
## (leaps, taunts, stealth, terrain, pushes) are listed in docs/combat/skills.md, not promised in the tooltips.

const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Ability = preload("res://scripts/battle/ability.gd")
const Discipline = preload("res://scripts/skills/discipline.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

const P := Ability.DamageType.PHYSICAL
const M := Ability.DamageType.MAGICAL
const ATK := Ability.Roll.ATTACK
const SAVE := Ability.Roll.SAVE
const AUTO := Ability.Roll.AUTO
const STR := Ability.Stat.STR
const DEX := Ability.Stat.DEX
const CON := Ability.Stat.CON
const INT := Ability.Stat.INT
const WIS := Ability.Stat.WIS

## Weapons a physical skill can be used with (extras "weapons"). Magical skills need none.
const MELEE: Array[int] = [Weapons.Type.SWORD, Weapons.Type.SPEAR, Weapons.Type.AXE, Weapons.Type.MACE]
const BLADES: Array[int] = [Weapons.Type.DAGGER, Weapons.Type.SWORD]
const LIGHT: Array[int] = [Weapons.Type.DAGGER, Weapons.Type.BOW, Weapons.Type.CROSSBOW]
const SHOTS: Array[int] = [Weapons.Type.BOW, Weapons.Type.CROSSBOW]

## The skills that cash in Armor Shred / Fracture for a status tier. Everything else only builds them.
const CONSUMERS: Array[StringName] = [&"anchor_smash", &"break_open", &"skullsplitter", &"backstab", &"headshot", &"gale_lance", &"glacial_spike", &"pyre_burst", &"vine_snare", &"rending_quake", &"opening_slash", &"flash"]

## id, name, discipline (primary), archetype, req_rank (rank in the primary discipline), roll, stat, save_stat, damage_type, dice, grade (Ability.Grade),
## range, area, charge_speed, cooldown, ap, extras{}  (extras "mem" = memory slots taken, 1..3; default 1). The grade column is ignored: damage scales with the wielded weapon's grade (Rules.scaling_bonus).
static func _rows() -> Array:
	return [
		# --- Warrior / Vanguard (STR). The Warrior line's set of 2026-11-07: docs/combat/skill_design.md ---
		[&"lunge", "Lunge", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d8", 4, 3, 0, 0, 2, 2.0,
			{"weapons": MELEE, "effect": "Strikes an enemy up to 3 tiles away for {dmg}. Builds Armor Shred. A Restrained I target takes 25% more.",
			 "vs": &"restrained", "vs_mult": 1.25}],
		[&"hamstring", "Hamstring", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d4", 3, 1, 0, 0, 2, 1.0,
			{"weapons": MELEE, "effect": "Cuts at the legs for {dmg}. The target is Restrained I for 1 turn, so attacks against it have Advantage.",
			 "status": &"restrained", "turns": 1}],
		[&"shockwave_slam", "Shockwave Slam", &"warrior", &"vanguard", 2, SAVE, STR, DEX, P, "2d6", 3, 2, 1, 0, 3, 2.0,
			{"energy": 2, "weapons": MELEE, "mem": 2, "effect": "Deals {dmg} to every unit within 1 tile of the target. Enemies hit are Restrained I for 1 turn.",
			 "status": &"restrained", "turns": 1}],
		[&"pounce", "Pounce", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "1d8", 4, 1, 0, 0, 3, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "leaps": true,
			 "effect": "Leaps to a free tile next to an enemy up to Move - 1 tiles away, over units and gaps, with no opportunity attacks, then strikes for {dmg}. Builds Armor Shred."}],
		[&"break_open", "Break Open", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "1d4", 3, 1, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "effect": "Cracks the guard for {dmg}. Spends every Armor Shred on the target: 1-2 for Vulnerable I, 3-4 for Slow II, 5 for Stunned III.",
			 "stacks": [[1, &"vulnerable_1"], [3, &"movement_cripple"], [5, &"stun"]]}],
		[&"haymaker", "Haymaker", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "2d6", 4, 1, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "accuracy": 60, "effect": "A huge swing for {dmg}."}],
		[&"run_down", "Run Down", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "1d10", 4, 3, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "effect": "Hunts an enemy up to 3 tiles away for {dmg}. A Slow II target takes 40% more.",
			 "vs": &"movement_cripple", "vs_mult": 1.4}],
		[&"skullsplitter", "Skullsplitter", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "2d8", 5, 1, 0, 0, 4, 2.0,
			{"energy": 3, "weapons": MELEE, "mem": 3, "accuracy": 65, "effect": "A devastating blow for {dmg}. Spends every Armor Shred on the target: 1-2 for Vulnerable I, 3-4 for Vulnerable II, 5 for Vulnerable III.",
			 "stacks": [[1, &"vulnerable_1"], [3, &"vulnerable_2"], [5, &"vulnerable_3"]]}],
		# --- Warrior / Sentinel (STR) ---
		[&"shove", "Shove", &"warrior", &"sentinel", 1, ATK, STR, DEX, P, "1d6", 3, 1, 0, 0, 2, 2.0,
			{"weapons": MELEE, "push": 1, "effect": "Shoves the target 1 tile straight back for {dmg}. If it can't move, it takes 3 more."}],
		[&"anchor_smash", "Anchor Smash", &"warrior", &"sentinel", 2, ATK, STR, DEX, P, "1d10", 4, 1, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "effect": "A crushing blow for {dmg}. The target is Exposed I for 1 turn. Spends Shred on a status: [Consume].",
			 "status": &"exposed", "turns": 1}],
		[&"stagger", "Stagger", &"warrior", &"sentinel", 2, ATK, STR, DEX, P, "1d6", 3, 1, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "spd_down": 3,
			 "effect": "A jarring blow for {dmg}. The target's SPD is 3 lower until its next turn starts, so it acts later."}],
		[&"pin_down", "Pin Down", &"warrior", &"sentinel", 2, ATK, CON, DEX, P, "1d6", 4, 1, 0, 0, 3, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "status": &"restrained", "turns": 2,
			 "effect": "Pins the target under your weight for {dmg}. It is Restrained I for 2 turns, so attacks against it have Advantage. Damage scales with CON."}],
		[&"punish", "Punish", &"warrior", &"sentinel", 2, ATK, STR, DEX, P, "1d10", 4, 1, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "effect": "Punishes an opening for {dmg}. An Exposed I target takes 25% more.", "vs": &"exposed", "vs_mult": 1.25}],
		[&"challenge", "Challenge", &"warrior", &"sentinel", 2, AUTO, STR, DEX, P, "", 0, 3, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "challenges": true,
			 "effect": "An enemy within 3 tiles is Challenged I until the end of its next turn: it deals 25% less to anyone but you, and enemies favour you as a target. One Challenge at a time."}],
		[&"take_the_place", "Take the Place", &"warrior", &"sentinel", 2, AUTO, STR, DEX, P, "", 0, 3, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "swaps": true, "effect": "Swaps places with an ally within 3 tiles in a clear line. Neither draws opportunity attacks."}],
		# --- Rogue / Assassin (DEX) ---
		[&"backstab", "Backstab", &"rogue", &"assassin", 1, ATK, DEX, DEX, P, "2d6", 4, 1, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": BLADES, "effect": "A precise strike for {dmg}. Your weapon's Advantage condition applies."}],
		[&"death_mark", "Death Mark", &"rogue", &"assassin", 2, ATK, DEX, DEX, P, "1d4", 2, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": LIGHT, "mem": 2, "effect": "Marks an enemy up to 4 tiles away for {dmg}. The target is Exposed I for 2 turns, so attacks against it have Advantage.",
			 "status": &"exposed", "turns": 2}],
		# --- Rogue / Skirmisher (DEX) ---
		[&"skirmish_cut", "Skirmish Cut", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 3, 1, 0, 0, 1, 2.0,
			{"weapons": BLADES, "effect": "A quick cut for {dmg}."}],
		[&"sidearm_shot", "Sidearm Shot", &"rogue", &"skirmisher", 2, ATK, DEX, DEX, P, "1d6", 4, 4, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": LIGHT, "mem": 2, "effect": "A mid-range shot for {dmg}.", "accuracy": 70}],
		# --- Ranger / Deadeye (DEX) ---
		[&"aimed_shot", "Aimed Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d10", 5, 8, 0, 0, 2, 2.0,
			{"weapons": SHOTS, "effect": "A steady shot up to 8 tiles for {dmg}. Your weapon's Advantage condition applies."}],
		[&"headshot", "Headshot", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "2d8", 5, 7, 0, 0, 4, 2.0,
			{"energy": 3, "weapons": SHOTS, "mem": 3, "effect": "A devastating shot for {dmg}.", "accuracy": 65}],
		# --- Ranger / Pathfinder (DEX) ---
		[&"snare_shot", "Snare Shot", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d4", 2, 6, 0, 0, 2, 2.0,
			{"weapons": SHOTS, "effect": "A pinning shot for {dmg}. The target is Restrained I for 1 turn.", "status": &"restrained", "turns": 1}],
		[&"briar_trap", "Briar Trap", &"ranger", &"pathfinder", 2, SAVE, DEX, DEX, P, "1d8", 3, 5, 1, 25, 3, 2.0,
			{"energy": 1, "weapons": LIGHT, "mem": 2, "effect": "Lay a trap on a tile. It springs after a short delay, dealing {dmg} to every unit within 1 tile, who are then Restrained I for 1 turn.",
			 "status": &"restrained", "turns": 1}],
		[&"oil_flask", "Oil Flask", &"ranger", &"pathfinder", 1, AUTO, DEX, DEX, P, "1d4", 2, 5, 1, 0, 2, 1.0,
			{"weapons": LIGHT, "ground": &"oil", "effect": "Throws oil over every tile within 1 of the target for {dmg}. Oil slows, and fire races through it."}],
		# --- Tempest (INT) ---
		[&"gale_lance", "Gale Lance", &"tempest", &"windwalker", 1, SAVE, INT, DEX, M, "2d6", 4, 9, 0, 20, 1, 2.0,
			{"energy": 1, "ground": &"wind", "effect": "A long-range lance of wind for {dmg}."}],
		[&"static_field", "Static Field", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d8", 3, 7, 1, 16, 2, 2.0,
			{"energy": 1, "ground": &"lightning", "mem": 2, "effect": "Charges a tile, then deals {dmg} to every unit within 1 tile, and to every unit in water joined to it."}],
		# --- Torrent (INT) ---
		[&"drench", "Drench", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "1d4", 2, 6, 0, 0, 1, 1.0,
			{"ground": &"water", "effect": "Soaks an enemy for {dmg} and leaves water on its tile. Wet I for 2 turns.", "status": &"wet", "turns": 2}],
		[&"glacial_spike", "Glacial Spike", &"torrent", &"frostbinder", 2, SAVE, INT, DEX, M, "3d8", 5, 6, 0, 14, 3, 2.0,
			{"energy": 2, "ground": &"cold", "mem": 3, "effect": "Hurls a spike of ice for {dmg}. A Wet I target takes 50% more, which shatters Magic Barrier.",
			 "vs": &"wet", "vs_mult": 1.5}],
		# --- Cinder (INT) ---
		[&"flame_arc", "Flame Arc", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "2d6", 3, 2, 1, 0, 1, 2.0,
			{"ground": &"fire", "effect": "A sweep of flame within 2 tiles, dealing {dmg} to every unit within 1 tile of the target, and leaving fire. Allies and the caster are caught too."}],
		[&"pyre_burst", "Pyre Burst", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "3d6", 4, 3, 2, 18, 4, 2.0,
			{"energy": 3, "ground": &"fire", "mem": 3, "effect": "Ignites a tile, then deals {dmg} to every unit within 2 tiles. Allies and the caster are caught too."}],
		# --- Verdant (WIS) ---
		[&"thorn_lash", "Thorn Lash", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"effect": "A whip of thorns for {dmg}. The target is Restrained I for 1 turn.", "status": &"restrained", "turns": 1}],
		[&"vine_snare", "Vine Snare", &"verdant", &"thornweaver", 2, SAVE, WIS, STR, M, "1d8", 3, 5, 1, 0, 3, 2.0,
			{"energy": 2, "ground": &"brambles", "mem": 2, "effect": "Vines burst up under every unit within 1 tile, dealing {dmg} and Restraining enemies for 2 turns.",
			 "status": &"restrained", "turns": 2}],
		[&"mend", "Mend", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "heals": true, "effect": "Restores {dmg} HP to an ally within 4 tiles."}],
		[&"cleanse", "Cleanse", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "1d4", 3, 4, 0, 0, 3, 2.0,
			{"energy": 2, "heals": true, "cleanses": true, "mem": 2, "effect": "Restores {dmg} HP to an ally within 4 tiles and removes Exposed I, Restrained I, Wet I, Obscured I, Stunned III and Silenced III."}],
		# --- Tremor (WIS) ---
		[&"seismic_jolt", "Seismic Jolt", &"tremor", &"quakebreaker", 1, AUTO, WIS, CON, M, "2d4", 3, 6, 1, 0, 1, 2.0,
			{"effect": "A jolt through the ground, dealing {dmg} to every unit within 1 tile. Magical damage builds Fracture."}],
		[&"rending_quake", "Rending Quake", &"tremor", &"quakebreaker", 2, SAVE, WIS, CON, M, "2d6", 4, 5, 2, 14, 4, 2.0,
			{"energy": 3, "ground": &"rubble", "mem": 3, "effect": "A localized quake that lands after a short delay, dealing {dmg} to every unit within 2 tiles. Heavy Fracture."}],
		# --- Personal: one named recruit each (data/run/recruits.gd) ---
		[&"shield_bash", "Shield Bash", &"warrior", &"sentinel", 1, ATK, STR, DEX, P, "1d8", 3, 1, 0, 0, 2, 2.0,
			{"personal": "Bram", "weapons": MELEE, "effect": "Bram's bash for {dmg}. The target is Exposed I for 1 turn.", "status": &"exposed", "turns": 1}],
		[&"wide_cut", "Wide Cut", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d6", 3, 1, 0, 0, 2, 2.0,
			{"personal": "Hild", "weapons": MELEE, "push": 2, "effect": "Hild drives the target 2 tiles straight back for {dmg}. If it can't move the full way, it takes 3 more."}],
		[&"quick_shot", "Quick Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d6", 3, 6, 0, 0, 1, 2.0,
			{"personal": "Wren", "weapons": SHOTS, "effect": "Wren's fast shot for {dmg}."}],
		[&"low_stab", "Low Stab", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d8", 3, 1, 0, 0, 1, 2.0,
			{"personal": "Tam", "weapons": BLADES, "effect": "Tam's low strike for {dmg}."}],
		[&"cinder_dart", "Cinder Dart", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "1d4", 3, 6, 0, 0, 1, 2.0,
			{"personal": "Sera", "effect": "Sera's dart of fire for {dmg}."}],
		[&"frost_dart", "Frost Dart", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "1d4", 3, 6, 0, 0, 1, 2.0,
			{"personal": "Odo", "status": &"wet", "turns": 1, "effect": "Odo's dart of cold for {dmg}. Wet I for 1 turn."}],
		[&"soft_mend", "Soft Mend", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "1d6", 3, 3, 0, 0, 2, 1.0,
			{"personal": "Lume", "heals": true, "effect": "Lume restores {dmg} HP to an ally within 3 tiles."}],
		[&"stone_fist", "Stone Fist", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, M, "1d8", 3, 1, 0, 0, 2, 2.0,
			{"personal": "Garth", "ground": &"rubble", "effect": "Garth's blow for {dmg}, leaving rubble."}],
		[&"hook_cut", "Hook Cut", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d8", 3, 2, 0, 0, 2, 2.0,
			{"personal": "Bracken", "weapons": MELEE, "pull": 1, "effect": "Bracken's hooked cut for {dmg}. The enemy is pulled 1 tile toward you, if the tile is free."}],
		[&"snap_shot", "Snap Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d4", 3, 5, 0, 0, 1, 1.0,
			{"personal": "Ness", "weapons": SHOTS, "effect": "Ness's light shot for {dmg}."}],
		[&"ember_lash", "Ember Lash", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "1d6", 3, 3, 0, 0, 2, 2.0,
			{"personal": "Ivo", "ground": &"fire", "effect": "Ivo's lash for {dmg}, leaving fire."}],
		[&"thorn_touch", "Thorn Touch", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d4", 3, 2, 0, 0, 2, 1.0,
			{"personal": "Mor", "ground": &"brambles", "effect": "Mor's touch for {dmg}, leaving brambles."}],
		# --- Hybrids: need ranks in several disciplines (cross-school). Primary discipline sets the stat. ---
		[&"steam_burst", "Steam Burst", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "2d8", 4, 5, 1, 18, 3, 2.0,
			{"energy": 2, "ground": &"smoke", "mem": 2, "effect": "Fire meets water: scalds every unit within 1 tile of a charged tile for {dmg}. Wet I for 1 turn.",
			 "req": {&"cinder": 2, &"torrent": 1}, "status": &"wet", "turns": 1}],
		[&"storm_surge", "Storm Surge", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "2d6", 4, 7, 0, 20, 3, 2.0,
			{"energy": 2, "mem": 2, "effect": "Lightning through water: strikes one target for {dmg}. A Wet I target takes 50% more.",
			 "req": {&"tempest": 2, &"torrent": 1}, "vs": &"wet", "vs_mult": 1.5}],
		[&"mudslide", "Mudslide", &"tremor", &"earthshaper", 1, SAVE, WIS, STR, M, "1d8", 3, 5, 1, 0, 3, 2.0,
			{"energy": 2, "mem": 2, "effect": "Earth and water: a surge of mud dealing {dmg} to every unit within 1 tile. Enemies hit are Restrained I for 1 turn.",
			 "req": {&"tremor": 2, &"torrent": 1}, "status": &"restrained", "turns": 1}],
		[&"thorn_volley", "Thorn Volley", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d8", 4, 6, 0, 0, 3, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "effect": "A shot wrapped in vines for {dmg}. The target is Restrained I for 1 turn.",
			 "req": {&"ranger": 2, &"verdant": 1}, "status": &"restrained", "turns": 1}],
		# --- Instants: usable as reactions (docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md) ---
		[&"opening_slash", "Opening Slash", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 3, 1, 0, 0, 2, 2.0,
			{"instant": true, "weapons": BLADES, "effect": "[Instant] A cut into an opening for {dmg}. Spends Shred on a status: [Consume]."}],
		[&"pin_shot", "Pin Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"instant": true, "weapons": SHOTS, "effect": "[Instant] A fast shot up to 5 tiles for {dmg}."}],
		[&"spark", "Spark", &"tempest", &"thunderer", 1, AUTO, INT, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"instant": true, "energy": 1, "effect": "[Instant] A snap of lightning up to 4 tiles for {dmg}."}],
		[&"flash", "Flash", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"instant": true, "energy": 1, "effect": "[Instant] A burst of flame up to 4 tiles for {dmg}. Spends Fracture on a status: [Consume]."}],
		[&"counter_cut", "Counter Cut", &"warrior", &"sentinel", 1, ATK, STR, DEX, P, "1d6", 3, 1, 0, 0, 2, 2.0,
			{"instant": true, "weapons": MELEE, "effect": "[Instant] A quick answering blow for {dmg}."}],
		[&"ice_shard", "Ice Shard", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"instant": true, "effect": "[Instant] A shard of ice up to 4 tiles for {dmg}."}],
		[&"thorn_flick", "Thorn Flick", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d6", 3, 3, 0, 0, 2, 2.0,
			{"instant": true, "effect": "[Instant] A flick of thorns up to 3 tiles for {dmg}."}],
		[&"ground_snap", "Ground Snap", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, M, "1d6", 3, 3, 0, 0, 2, 2.0,
			{"instant": true, "effect": "[Instant] The ground snaps under an enemy up to 3 tiles away for {dmg}."}],
		[&"brace", "Brace", &"warrior", &"sentinel", 1, AUTO, CON, DEX, P, "", 0, 2, 0, 0, 3, 2.0,
			{"instant": true, "energy": 1, "weapons": MELEE, "heals": true, "restore_armor": 6, "effect": "[Instant] An ally within 2 tiles restores 6 Armor, up to its max."}],
		[&"water_ward", "Water Ward", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 2.0,
			{"instant": true, "energy": 1, "heals": true, "restore_barrier": 6, "effect": "[Instant] An ally within 4 tiles restores 6 Barrier, up to its max."}],
		[&"battle_hymn", "Battle Hymn", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 0, 4, 0, 0, 3, 2.0,
			{"instant": true, "energy": 1, "heals": true, "status": &"battle_hymn", "turns": 2, "effect": "[Instant] An ally within 4 tiles has +2 STR, DEX and INT mods through its next turn."}],
		[&"stone_skin", "Stone Skin", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, M, "", 0, 4, 0, 0, 3, 2.0,
			{"instant": true, "energy": 1, "heals": true, "status": &"stone_skin", "turns": 2, "effect": "[Instant] An ally within 4 tiles has +2 CON and WIS mods through its next turn."}],
	]

static var _cache: Array[SkillDef] = []

static func all() -> Array[SkillDef]:
	if _cache.is_empty():
		for r: Array in _rows():
			_cache.append(_build(r))
	return _cache

## Old ids kept working for saves and unit data: Leaping Strike became Lunge (2026-11-07). Iron Rebuke was cut, so by_id gives null.
const RENAMED := {&"leaping_strike": &"lunge"}

static func by_id(id: StringName) -> SkillDef:
	id = RENAMED.get(id, id)
	for s in all():
		if s.skill_id == id:
			return s
	return null

static func in_discipline(discipline: StringName) -> Array[SkillDef]:
	var out: Array[SkillDef] = []
	for s in all():
		if s.discipline == discipline:
			out.append(s)
	return out

static func in_archetype(discipline: StringName, archetype: StringName) -> Array[SkillDef]:
	var out: Array[SkillDef] = []
	for s in in_discipline(discipline):
		if s.archetype == archetype:
			out.append(s)
	return out

static func _build(r: Array) -> SkillDef:
	var extras: Dictionary = r[16]
	var s := SkillDef.new()
	s.skill_id = r[0]
	s.display_name = r[1]
	s.discipline = r[2]
	s.archetype = r[3]
	s.school = Discipline.display_name(s.discipline)
	s.subschool = Discipline.archetype_name(s.discipline, s.archetype)
	# "req" in extras overrides the single requirement: {discipline: rank, ...}. The unit needs all of them.
	s.requirements = extras.get("req", {s.discipline: int(r[4])})
	if s.requirements.size() > 1:
		var names: Array[String] = []
		for d: StringName in s.requirements.keys():
			names.append(Discipline.display_name(d))
		s.school = " + ".join(names)
		s.subschool = "Hybrid"
	s.roll = r[5]
	s.stat = r[6]
	s.save_stat = r[7]
	s.damage_type = r[8]
	s.damage_dice = r[9]
	s.scaling_grade = r[10]
	s.range_tiles = r[11]
	s.area_radius = r[12]
	s.charge_speed = r[13]
	s.cooldown_turns = r[14]
	s.ap_cost = r[15]
	s.energy_cost = int(extras.get("energy", 0))
	s.slot_level = 0
	s.required_weapons.assign(extras.get("weapons", []))
	s.ground = extras.get("ground", &"")
	s.personal_to = extras.get("personal", "")
	s.heals = extras.get("heals", false)
	s.cleanses = extras.get("cleanses", false)
	s.instant = extras.get("instant", false)
	s.restores_armor = int(extras.get("restore_armor", 0))
	s.restores_barrier = int(extras.get("restore_barrier", 0))
	s.push_tiles = int(extras.get("push", 0))
	s.pull_tiles = int(extras.get("pull", 0))
	s.spd_down = int(extras.get("spd_down", 0))
	s.challenges = bool(extras.get("challenges", false))
	s.swaps = bool(extras.get("swaps", false))
	s.leaps = bool(extras.get("leaps", false))
	s.memory_cost = clampi(int(extras.get("mem", 1)), 1, 3)
	s.accuracy = int(extras.get("accuracy", 75))
	s.effect_text = String(extras.get("effect", ""))
	s.apply_status = extras.get("status", &"")
	s.consumes_stacks = CONSUMERS.has(r[0])
	s.apply_status_turns = int(extras.get("turns", 1))
	s.vs_status = extras.get("vs", &"")
	s.vs_status_mult = float(extras.get("vs_mult", 1.0))
	# Tiers: "tiers" {property: [Base, T2, T3]} and "tier_text" [Base, T2, T3]. Either one makes the skill tiered.
	s.tier_values = extras.get("tiers", {})
	s.tier_text.assign(extras.get("tier_text", []))
	if not s.tier_values.is_empty() or not s.tier_text.is_empty():
		s.max_tier = 3
	for key: String in s.tier_values.keys():
		s.set(key, s.tier_values[key][0])
	# Stack payoffs: "stacks" [[lowest count, status id], ...], and "needs" stacks to aim, kept unless "spends_needed".
	s.stack_table = extras.get("stacks", [])
	if not s.stack_table.is_empty():
		s.consumes_stacks = true
	s.needs_stacks = int(extras.get("needs", 0))
	s.spends_needed_stacks = bool(extras.get("spends_needed", false))
	return s
