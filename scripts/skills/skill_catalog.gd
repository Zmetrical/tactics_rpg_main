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
## The Skirmisher's weapons: the Light ones and the Sword. Pinwheel's melee only; Needle Rain's the Bow.
const SKIRMISH: Array[int] = [Weapons.Type.DAGGER, Weapons.Type.SWORD, Weapons.Type.BOW, Weapons.Type.CROSSBOW]
const MELEE_LIGHT: Array[int] = [Weapons.Type.DAGGER, Weapons.Type.SWORD]
const BOWS: Array[int] = [Weapons.Type.BOW]
const CROSSBOWS: Array[int] = [Weapons.Type.CROSSBOW]

## The skills that cash in Armor Shred / Fracture for a status tier. Everything else only builds them.
const CONSUMERS: Array[StringName] = [&"break_open", &"skullsplitter", &"flash"]

## id, name, discipline (primary), archetype, req_rank (rank in the primary discipline), roll, stat, save_stat, damage_type, dice, grade (Ability.Grade),
## range, area, charge_speed, cooldown, ap, extras{}  (extras "mem" = memory slots taken, 1..3; default 1). The grade column is ignored: damage scales with the wielded weapon's grade (Rules.scaling_bonus).
static func _rows() -> Array:
	return [
		# --- Warrior / Vanguard (STR). The Warrior line's set of 2026-11-07: docs/combat/skill_design.md ---
		[&"lunge", "Lunge", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d8", 4, 3, 0, 0, 2, 2.0,
			{"weapons": MELEE, "effect": "Strikes an enemy up to 3 tiles away for {dmg}. Builds Armor Shred. A Restrained I target takes 25% more.",
			 "vs": &"restrained", "vs_mult": 1.25}],
		[&"shockwave_slam", "Shockwave Slam", &"warrior", &"vanguard", 2, SAVE, STR, DEX, P, "2d6", 3, 2, 1, 0, 3, 2.0,
			{"energy": 2, "weapons": MELEE, "mem": 2, "effect": "Deals {dmg} to every unit within 1 tile, allies too. Enemies that fail spend all Shred: Restrained I, or Slow II at 3+.",
			 "stacks": [[1, &"restrained"], [3, &"movement_cripple"]],
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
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
		# Control skills of the Vanguard backlog (docs/backlog/vanguard_skills.md, Part 1). They deal no damage.
		[&"chain_drag", "Chain Drag", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "", 4, 3, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 1, "pull": 5, "needs": 3, "spends_needed": true,
			 "effect": "Needs 3 Armor Shred on the target and spends 3. Pulls the enemy to the tile next to you.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Within 3 tiles", "Within 4 tiles", "Within 5 tiles"]}],
		[&"explosive_breach", "Explosive Breach", &"warrior", &"vanguard", 1, SAVE, STR, STR, P, "", 4, 0, 1, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 1, "around_self": true, "push": 1, "no_bump": true,
			 "effect": "Every enemy next to you makes a STR save or is pushed straight away from you.",
			 "tiers": {"push_tiles": [1, 2, 3]}, "tier_text": ["Pushed 1 tile", "Pushed 2 tiles", "Pushed 3 tiles"]}],
		# --- Warrior / Sentinel (STR). The owner's list of 2026-11-08: docs/backlog/sentinel_skills.md ---
		# Guard
		[&"challenge", "Challenge", &"warrior", &"sentinel", 2, AUTO, STR, DEX, P, "", 0, 0, 1, 0, 3, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "around_self": true, "needs": 3, "spends_needed": true, "status": &"challenged_2", "turns": 2,
			 "effect": "Each enemy near you with 3 or more Armor Shred spends 3 and is Challenged II until your next turn.",
			 "tiers": {"area_radius": [1, 2, 3]}, "tier_text": ["Within 1 tile", "Within 2 tiles", "Within 3 tiles"]}],
		[&"shared_burden", "Shared Burden", &"warrior", &"sentinel", 2, AUTO, CON, DEX, P, "", 0, 2, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "heals": true, "guard": &"burden",
			 "effect": "Until your next turn, you take half of any damage dealt to the ally.",
			 "tiers": {"range_tiles": [2, 3, 4]}, "tier_text": ["An ally within 2 tiles", "Within 3 tiles", "Within 4 tiles"]}],
		[&"shield_wall", "Shield Wall", &"warrior", &"sentinel", 2, AUTO, CON, DEX, P, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "heals": true, "guard": &"wall", "guard_amount": 1,
			 "effect": "Until your next turn: when a physical attack is aimed at an ally next to you, you swap to its tile and take the hit.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["Once", "Twice", "3 times"]}],
		[&"vigil", "Vigil", &"warrior", &"sentinel", 1, AUTO, CON, DEX, P, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 1, "heals": true, "guard": &"vigil", "guard_amount": 2,
			 "effect": "Mark an ally within 4 tiles. Until your next turn, when it is attacked you step next to it, free.",
			 "tiers": {"guard_amount": [2, 3, 4]}, "tier_text": ["Steps up to 2 tiles", "Up to 3 tiles", "Up to 4 tiles"]}],
		# Mobility
		[&"guardian_leap", "Guardian Leap", &"warrior", &"sentinel", 2, AUTO, STR, DEX, P, "", 0, 1, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "heals": true, "leaps": true, "status": &"guarded", "turns": 2,
			 "effect": "Leaps beside an ally with no opportunity attacks. The ally is Guarded through its next turn.",
			 "tiers": {"leap_bonus": [0, 1, 2]}, "tier_text": ["Within Move - 1 tiles", "Within Move tiles", "Within Move + 1 tiles"]}],
		# Restore
		[&"hold_fast", "Hold Fast", &"warrior", &"sentinel", 1, AUTO, CON, DEX, P, "", 0, 0, 1, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 1, "heals": true, "around_self": true, "includes_self": true, "roots": true,
			 "restore_armor_dice": "1d6", "effect": "You and each ally next to you restore Armor, up to max. You can't walk this turn.",
			 "tiers": {"restore_armor_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6 Armor", "1d8 Armor", "1d10 Armor"]}],
		[&"shore_up", "Shore Up", &"warrior", &"sentinel", 2, AUTO, CON, DEX, P, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "heals": true, "roots": true, "status": &"mending", "turns": 2,
			 "effect": "An ally within 4 tiles is Mending for 2 turns: 1d6 Armor at each turn start. You can't walk this turn.",
			 "tiers": {"extra_allies": [0, 1, 2]}, "tier_text": ["1 ally", "Also the most worn ally in range", "Also the 2 most worn"]}],
		# Denial
		[&"watchful_guard", "Watchful Guard", &"warrior", &"sentinel", 1, AUTO, STR, DEX, P, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 1, "heals": true, "guard": &"watch", "guard_amount": 1,
			 "effect": "Until your next turn, your first opportunity attack costs nothing and triggers up to 2 tiles away.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["The first", "The first 2", "The first 3"]}],
		# Weapon strikes: the wielded weapon's dice ("1d6" stands in without one)
		[&"reprisal", "Reprisal", &"warrior", &"sentinel", 2, ATK, STR, DEX, P, "1d6", 4, 0, 0, 0, 3, 2.0,
			{"instant": true, "weapons": MELEE, "mem": 2, "weapon_dice": true, "retaliates": &"ally",
			 "effect": "[Instant] When an enemy hits an ally within your reach, strike it with your weapon for {dmg}.",
			 "tiers": {"die_steps": [0, 1, 2]}, "tier_text": ["Weapon dice", "One step up", "Two steps up"]}],
		[&"counter_cut", "Counter Cut", &"warrior", &"sentinel", 1, ATK, STR, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"instant": true, "weapons": MELEE, "mem": 1, "weapon_dice": true, "retaliates": &"self", "still_bonus": 0.25,
			 "effect": "[Instant] Hit an enemy that just hit you in melee for {dmg}. More if you haven't moved.",
			 "tiers": {"still_bonus": [0.25, 0.35, 0.5]}, "tier_text": ["+25% if still", "+35%", "+50%"]}],
		[&"bastion_blow", "Bastion Blow", &"warrior", &"sentinel", 2, ATK, STR, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": MELEE, "mem": 2, "weapon_dice": true, "armor_from_damage": 6,
			 "effect": "Strikes with your weapon for {dmg}. You restore Armor equal to half the damage dealt.",
			 "tiers": {"armor_from_damage": [6, 8, 10]}, "tier_text": ["At most 6", "At most 8", "At most 10"]}],
		# Stack payoffs
		[&"hamstring", "Hamstring", &"warrior", &"sentinel", 1, ATK, STR, DEX, P, "1d4", 3, 1, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 1, "stacks": [[1, &"slow_1"], [3, &"movement_cripple"], [5, &"slow_3"]],
			 "effect": "Cuts at the legs for {dmg}. Spends every Armor Shred: 1-2 for Slow I, 3-4 for Slow II, 5 for Slow III.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"pin_down", "Pin Down", &"warrior", &"sentinel", 2, ATK, CON, DEX, P, "1d6", 4, 1, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"restrained", 2], [3, &"restrained", 3], [5, &"stun"]],
			 "effect": "Pins the target for {dmg}, scaling with CON. Spends all Shred: Restrained I, for 2 turns at 3, Stunned III at 5.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"taunting_blow", "Taunting Blow", &"warrior", &"sentinel", 2, ATK, STR, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"challenged"], [3, &"challenged_2"], [5, &"challenged_3"]],
			 "effect": "Strikes for {dmg}. Spends every Armor Shred: Challenged I at 1-2, II at 3-4, III at 5.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		# --- Rogue / Assassin (DEX). The owner's ideas of 2026-11-08, tiered 2026-11-11: docs/backlog/assassin_skills.md ---
		[&"smokescreen", "Smokescreen", &"rogue", &"assassin", 2, AUTO, DEX, DEX, P, "", 0, 4, 1, 0, 3, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 2, "ground": &"smoke", "aims_tile": true, "channel_ticks": 20,
			 "effect": "Channel Smoke on a tile and the 4 around it. While it holds you can walk but not strike; acting lets it go.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"vanish", "Vanish", &"rogue", &"assassin", 2, AUTO, DEX, DEX, P, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 2, "moves_user": &"to_smoke", "aims_tile": true,
			 "effect": "Move to a free Smoke tile, with no opportunity attacks.",
			 "tiers": {"range_tiles": [4, 5, 6]}, "tier_text": ["Within 4 tiles", "Within 5 tiles", "Within 6 tiles"]}],
		[&"lurk", "Lurk", &"rogue", &"assassin", 1, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 1, "heals": true, "status": &"lurking", "turns": 2,
			 "effect": "While you stand in Smoke you meet your weapon's Advantage condition.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through your next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"shadowstep", "Shadowstep", &"rogue", &"assassin", 1, AUTO, DEX, DEX, P, "", 0, 3, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 1, "moves_user": &"behind",
			 "effect": "Step to the free tile behind an enemy, with no opportunity attacks.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Enemy within 3", "Within 4", "Within 5"]}],
		[&"slip_the_net", "Slip the Net", &"rogue", &"assassin", 2, AUTO, DEX, DEX, P, "", 0, 2, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "weapons": BLADES, "mem": 2, "moves_user": &"to_tile", "aims_tile": true, "retaliates": &"adjacent",
			 "effect": "[Instant] When an enemy steps next to you, move to a free tile, with no opportunity attacks.",
			 "tiers": {"range_tiles": [2, 3, 4]}, "tier_text": ["Up to 2 tiles", "Up to 3 tiles", "Up to 4 tiles"]}],
		[&"evade", "Evade", &"rogue", &"assassin", 1, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "weapons": BLADES, "mem": 1, "heals": true, "guard": &"evade", "guard_amount": 1,
			 "effect": "[Instant] Until your next turn, a melee attack on you rolls with Disadvantage.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["The next one", "The next 2", "The next 3"]}],
		[&"exploit", "Exploit", &"rogue", &"assassin", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": BLADES, "mem": 1, "weapon_dice": true, "exploit": true,
			 "effect": "Strikes for {dmg}. On a hit against an Exposed I or Restrained I target, 1 AP back, once a turn.",
			 "tiers": {"die_steps": [0, 1, 2]}, "tier_text": ["Weapon dice", "One step up", "Two steps up"]}],
		[&"isolate", "Isolate", &"rogue", &"assassin", 1, ATK, DEX, DEX, P, "", 0, 1, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 1, "isolate_tiles": 1,
			 "effect": "Pulls an adjacent enemy straight away from its nearest ally.",
			 "tiers": {"isolate_tiles": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"seam_strike", "Seam Strike", &"rogue", &"assassin", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": BLADES, "mem": 2, "weapon_dice": true, "seam_max": 0.3,
			 "effect": "Strikes for {dmg}, +1% for each 2% of the target's Armor gone.",
			 "tiers": {"seam_max": [0.3, 0.4, 0.5]}, "tier_text": ["Up to +30%", "Up to +40%", "Up to +50%"]}],
		[&"ambush", "Ambush", &"rogue", &"assassin", 2, ATK, DEX, DEX, P, "1d6", 4, 1, 0, 0, 3, 2.0,
			{"instant": true, "weapons": BLADES, "mem": 2, "weapon_dice": true, "retaliates": &"ambush",
			 "effect": "[Instant] When an enemy steps onto the tile you face, strike it for {dmg}.",
			 "tiers": {"die_steps": [0, 1, 2]}, "tier_text": ["Weapon dice", "One step up", "Two steps up"]}],
		[&"bide", "Bide", &"rogue", &"assassin", 1, AUTO, DEX, DEX, P, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 1, "tempo": &"bide",
			 "effect": "Ends your turn. Your next one comes right after the chosen enemy's.",
			 "tiers": {"range_tiles": [4, 6, 8]}, "tier_text": ["Enemy within 4", "Within 6", "Within 8"]}],
		[&"pass_the_baton", "Pass the Baton", &"rogue", &"assassin", 2, AUTO, DEX, DEX, P, "", 0, 3, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 2, "heals": true, "tempo": &"baton",
			 "effect": "When your turn ends, you and the ally swap places in the turn order.",
			 "tiers": {"range_tiles": [3, 5, 7]}, "tier_text": ["Ally within 3", "Within 5", "Within 7"]}],
		[&"clipped_tendon", "Clipped Tendon", &"rogue", &"assassin", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 1, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"dragging_1"], [3, &"dragging_2"], [5, &"dragging_3"]],
			 "effect": "Strikes for {dmg}. Spends every Armor Shred: Dragging I at 1-2, II at 3-4, III at 5.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"spoil_the_guard", "Spoil the Guard", &"rogue", &"assassin", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": BLADES, "mem": 2, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"stiff_neck_1"], [3, &"stiff_neck_2"]],
			 "effect": "Strikes for {dmg}. Spends every Armor Shred: Stiff Neck I at 1-2, II at 3 or more.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"slip_the_reflex", "Slip the Reflex", &"rogue", &"assassin", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 1, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"flat_footed_1"], [3, &"flat_footed_2"]],
			 "effect": "Strikes for {dmg}. Spends every Armor Shred: Flat-Footed I at 1-2, II at 3 or more.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"pendulum", "Pendulum", &"rogue", &"assassin", 2, ATK, DEX, DEX, P, "1d6", 4, 1, 0, 0, 3, 2.0,
			{"energy": 1, "weapons": BLADES, "mem": 2, "weapon_dice": true, "leaps": true, "leap_reach": 2, "returns": true,
			 "effect": "Darts to a free tile next to the target, strikes for {dmg}, then returns to where you started, free.",
			 "tiers": {"leap_reach": [2, 3, 4]}, "tier_text": ["Up to 2 tiles away", "Up to 3", "Up to 4"]}],
		[&"pivot_throw", "Pivot Throw", &"rogue", &"assassin", 2, ATK, DEX, DEX, P, "", 0, 1, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": BLADES, "mem": 2, "pivots": true,
			 "effect": "Swap tiles with an enemy in a clear straight line; it ends facing away from you.",
			 "tiers": {"range_tiles": [1, 2, 3]}, "tier_text": ["Next to you", "Within 2", "Within 3"]}],
		# --- Rogue / Skirmisher (DEX). The owner's ideas of 2026-11-08, tiered 2026-11-11: docs/backlog/skirmisher_skills.md ---
		[&"flowing_cut", "Flowing Cut", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SKIRMISH, "mem": 1, "weapon_dice": true, "grants_walk": 2,
			 "effect": "Strikes for {dmg}, then you can walk 2 tiles free, with no opportunity attacks this turn.",
			 "tiers": {"grants_walk": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"tumble", "Tumble", &"rogue", &"skirmisher", 1, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": SKIRMISH, "mem": 1, "heals": true, "grants_walk": 2,
			 "effect": "You can walk 2 tiles free, with no opportunity attacks this turn.",
			 "tiers": {"grants_walk": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"nick", "Nick", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 1, 1.0,
			{"weapons": SKIRMISH, "mem": 1, "weapon_dice": true, "damage_scale": 0.5, "adds_shred": 1,
			 "effect": "A quick nick for part of {dmg}. A hit adds 1 Armor Shred.",
			 "tiers": {"damage_scale": [0.5, 0.6, 0.7]}, "tier_text": ["50% of the roll", "60%", "70%"]}],
		[&"pinwheel", "Pinwheel", &"rogue", &"skirmisher", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 1, 0, 2, 2.0,
			{"weapons": MELEE_LIGHT, "mem": 2, "weapon_dice": true, "around_self": true, "enemies_only": true, "damage_scale": 0.6,
			 "effect": "Strikes every enemy next to you for part of {dmg}.",
			 "tiers": {"damage_scale": [0.6, 0.7, 0.8]}, "tier_text": ["60% of the roll", "70%", "80%"]}],
		[&"needle_rain", "Needle Rain", &"rogue", &"skirmisher", 2, SAVE, DEX, DEX, P, "1d6", 4, 6, 1, 25, 3, 2.0,
			{"weapons": BOWS, "mem": 2, "weapon_dice": true, "die_steps": -2, "adds_shred": 1,
			 "effect": "Needles fall on a tile and the 4 around it for {dmg}. Each unit hit gains 1 Armor Shred.",
			 "tiers": {"die_steps": [-2, -1, 0]}, "tier_text": ["Weapon dice two steps down", "One step down", "Weapon dice"]}],
		[&"ricochet_shot", "Ricochet Shot", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SHOTS, "mem": 1, "weapon_dice": true, "ricochet": 0.5,
			 "effect": "Shoots for {dmg}, then the nearest other enemy within 3 of the target takes a share.",
			 "tiers": {"ricochet": [0.5, 0.65, 0.8]}, "tier_text": ["50%", "65%", "80%"]}],
		[&"running_shot", "Running Shot", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SKIRMISH, "mem": 1, "weapon_dice": true, "stride_adv": 3,
			 "effect": "Strikes for {dmg}, with Advantage if you walked enough tiles this turn, in place of your weapon's condition.",
			 "tiers": {"stride_adv": [3, 2, 1]}, "tier_text": ["Stride 3", "Stride 2", "Stride 1"]}],
		[&"build_speed", "Build Speed", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SKIRMISH, "mem": 1, "weapon_dice": true, "stride_bonus_max": 3,
			 "effect": "Strikes for {dmg}, +1 for each tile you walked this turn.",
			 "tiers": {"stride_bonus_max": [3, 4, 5]}, "tier_text": ["At most +3", "At most +4", "At most +5"]}],
		[&"moving_target", "Moving Target", &"rogue", &"skirmisher", 1, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SKIRMISH, "mem": 1, "heals": true, "stride_needed": 3, "status": &"elusive", "turns": 2,
			 "effect": "Needs a Stride this turn. You are Elusive through your next turn: attacks on you have Disadvantage.",
			 "tiers": {"stride_needed": [3, 2, 1]}, "tier_text": ["Stride 3", "Stride 2", "Stride 1"]}],
		[&"change_of_prey", "Change of Prey", &"rogue", &"skirmisher", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SKIRMISH, "mem": 2, "weapon_dice": true, "spread_refund": true,
			 "effect": "Strikes for {dmg}. 1 AP back if it's an enemy you haven't hit this turn, once a turn.",
			 "tiers": {"die_steps": [0, 1, 2]}, "tier_text": ["Weapon dice", "One step up", "Two steps up"]}],
		[&"keep_the_beat", "Keep the Beat", &"rogue", &"skirmisher", 2, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SKIRMISH, "mem": 2, "heals": true, "spread_needed": 2, "hurries": 10,
			 "effect": "Needs a Spread of 2: your next turn comes 10 ticks sooner. 10 ticks at most a round.",
			 "tiers": {"beat_turns": [1, 2, 3]}, "tier_text": ["Your next turn", "Your next 2 turns", "Your next 3 turns"]}],
		[&"call_the_cue", "Call the Cue", &"rogue", &"skirmisher", 2, AUTO, DEX, DEX, P, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SKIRMISH, "mem": 2, "heals": true, "hurries": 10,
			 "effect": "An ally's next turn comes 10 ticks sooner. 10 ticks at most a round.",
			 "tiers": {"range_tiles": [4, 6, 8]}, "tier_text": ["An ally within 4", "Within 6", "Within 8"]}],
		[&"harry", "Harry", &"rogue", &"skirmisher", 2, AUTO, DEX, DEX, P, "", 0, 0, 1, 0, 3, 1.0,
			{"energy": 1, "weapons": SKIRMISH, "mem": 2, "around_self": true, "enemies_only": true,
			 "stacks": [[1, &"slow_1"], [3, &"movement_cripple"]],
			 "effect": "Each enemy near you spends every Armor Shred: Slow I at 1-2, Slow II at 3 or more.",
			 "tiers": {"area_radius": [1, 2, 3]}, "tier_text": ["Radius 1", "Radius 2", "Radius 3"]}],
		[&"knock_the_wind_out", "Knock the Wind Out", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": SKIRMISH, "mem": 1, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"winded_1"], [3, &"winded_2"]],
			 "effect": "Strikes for {dmg}. Spends every Armor Shred: Winded I at 1-2, Winded II at 3 or more.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"scatter_kick", "Scatter Kick", &"rogue", &"skirmisher", 1, ATK, DEX, DEX, P, "", 0, 1, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": SKIRMISH, "mem": 1, "push": 1, "no_bump": true, "scatter": true,
			 "effect": "Kicks an adjacent enemy straight back, then you step into the tile it left.",
			 "tiers": {"push_tiles": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		# --- Ranger / Deadeye (DEX). The owner's ideas of 2026-11-08, tiered 2026-11-11: docs/backlog/deadeye_skills.md ---
		[&"bullseye_line", "Bullseye Line", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "1d6", 4, 12, 0, 0, 3, 2.0,
			{"weapons": CROSSBOWS, "mem": 2, "weapon_dice": true, "sightline": true, "line_share": 0.5,
			 "effect": "Fires down a straight line to the first wall: the first unit takes {dmg}, each behind it a share. Allies too.",
			 "tiers": {"line_share": [0.5, 0.65, 0.8]}, "tier_text": ["50% behind", "65% behind", "80% behind"]}],
		[&"slow_draw", "Slow Draw", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 34, 2, 2.0,
			{"weapons": SHOTS, "mem": 1, "weapon_dice": true, "die_steps": 1,
			 "effect": "Draws, then shoots the tile for {dmg}. The longer the draw, the harder the shot; the tile shows the whole wait.",
			 "tiers": {"charge_speed": [34, 17, 12], "die_steps": [1, 2, 3]}, "tier_text": ["3 ticks, one step up", "6 ticks, two steps up", "9 ticks, three steps up"]}],
		[&"unbroken_aim", "Unbroken Aim", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 1, 2.0,
			{"weapons": SHOTS, "mem": 1, "weapon_dice": true, "quarry_max": 4,
			 "effect": "Shoots for {dmg}, +2 for each shot in a row at the same enemy without walking.",
			 "tiers": {"quarry_max": [4, 6, 8]}, "tier_text": ["At most +4", "At most +6", "At most +8"]}],
		[&"double_nock", "Double Nock", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SHOTS, "mem": 2, "weapon_dice": true, "shots": 2, "damage_scale": 0.5,
			 "effect": "Two shots at one target, each for part of {dmg}. Each builds its own stacks.",
			 "tiers": {"damage_scale": [0.5, 0.6, 0.7]}, "tier_text": ["50% each", "60% each", "70% each"]}],
		[&"sunder_bolt", "Sunder Bolt", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 3, 2.0,
			{"weapons": SHOTS, "mem": 2, "weapon_dice": true, "die_steps": 1, "armor_only": true,
			 "effect": "A heavy shot for {dmg}, only to Physical Armor: what is past it is lost.",
			 "tiers": {"die_steps": [1, 2, 3]}, "tier_text": ["One step up", "Two steps up", "Three steps up"]}],
		[&"snap_interrupt", "Snap Interrupt", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SHOTS, "mem": 1, "weapon_dice": true, "delays_charge": 3,
			 "effect": "Shoots for {dmg}. A target charging a skill lands it later.",
			 "tiers": {"delays_charge": [3, 5, 7]}, "tier_text": ["3 ticks later", "5 ticks later", "7 ticks later"]}],
		[&"sidestep", "Sidestep", &"ranger", &"deadeye", 1, AUTO, DEX, DEX, P, "", 0, 1, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "moves_user": &"sidestep", "aims_tile": true,
			 "effect": "Step to a free tile; it isn't walking, so you stay Settled. Leaving an enemy's side still draws its attack.",
			 "tiers": {"range_tiles": [1, 2, 3]}, "tier_text": ["Next to you", "Within 2", "Within 3"]}],
		[&"plant_your_feet", "Plant Your Feet", &"ranger", &"deadeye", 1, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "heals": true, "planted_range": 2,
			 "effect": "You are Planted: your shots reach farther until you walk.",
			 "tiers": {"planted_range": [2, 3, 4]}, "tier_text": ["+2 range", "+3 range", "+4 range"]}],
		[&"spotters_call", "Spotter's Call", &"ranger", &"deadeye", 2, AUTO, DEX, DEX, P, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "heals": true, "spotter_bonus": 10,
			 "effect": "An ally within 4 is your Spotter through its next turn: your shots near it hit more often.",
			 "tiers": {"spotter_bonus": [10, 15, 20]}, "tier_text": ["+10% to hit", "+15%", "+20%"]}],
		[&"sighted_shot", "Sighted Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"sighted_1"], [3, &"sighted_2"], [5, &"sighted_3"]],
			 "effect": "Shoots for {dmg}. Spends every Armor Shred: Sighted I at 1-2, II at 3-4, III at 5.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"suppressing_fire", "Suppressing Fire", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"suppressed_1"], [3, &"suppressed_2"], [5, &"suppressed_3"]],
			 "effect": "Shoots for {dmg}. Spends every Armor Shred: Suppressed I at 1-2, II at 3-4, III at 5.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"foul_the_reflex", "Foul the Reflex", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"rattled_1"], [3, &"rattled_2"], [5, &"rattled_3"]],
			 "effect": "Shoots for {dmg}. Spends every Armor Shred: Rattled I at 1-2, II at 3-4, III at 5.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		# --- Ranger / Pathfinder (DEX). The owner's ideas of 2026-11-08, tiered 2026-11-11: docs/backlog/pathfinder_skills.md ---
		[&"escape_route", "Escape Route", &"ranger", &"pathfinder", 2, AUTO, DEX, DEX, P, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "moves_user": &"trail", "aims_tile": true,
			 "effect": "Dart to a free tile you walked this turn, with no opportunity attacks.",
			 "tiers": {"range_tiles": [4, 6, 8]}, "tier_text": ["Within 4", "Within 6", "Within 8"]}],
		[&"overtake", "Overtake", &"ranger", &"pathfinder", 1, AUTO, DEX, DEX, P, "", 0, 3, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "moves_user": &"overtake",
			 "effect": "Dart between an enemy Closing In and its ally, with no opportunity attack from it.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Enemy within 3", "Within 4", "Within 5"]}],
		[&"tether", "Tether", &"ranger", &"pathfinder", 2, AUTO, DEX, DEX, P, "", 0, 3, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "heals": true, "guard": &"tether", "guard_amount": 3,
			 "effect": "Until your next turn, when the ally walks, you follow it as far, free.",
			 "tiers": {"guard_amount": [3, 4, 5]}, "tier_text": ["Up to 3 tiles", "Up to 4", "Up to 5"]}],
		[&"trail_runner", "Trail Runner", &"ranger", &"pathfinder", 1, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "heals": true, "guard": &"trail_runner", "guard_amount": 50,
			 "effect": "Until your next turn, allies walking on the tiles you walked pay for only part of them.",
			 "tiers": {"guard_amount": [50, 75, 100]}, "tier_text": ["Half free", "Three quarters free", "All free"]}],
		[&"lend_an_eye", "Lend an Eye", &"ranger", &"pathfinder", 2, AUTO, DEX, DEX, P, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "heals": true, "status": &"long_eye", "turns": 2,
			 "effect": "An ally within 4 has Long Eye: its Crossbow uses the Bow's maximum-range condition.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"drive_back", "Drive Back", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "weapon_dice": true, "drive_tiles": 1,   # weapon_dice for the weapon's range; no dice, so no damage
			 "effect": "Shoot an enemy next to an ally: it is pushed straight away from that ally. No damage.",
			 "tiers": {"drive_tiles": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"interdict_shot", "Interdict Shot", &"ranger", &"pathfinder", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 3, 2.0,
			{"instant": true, "weapons": SHOTS, "mem": 2, "weapon_dice": true, "retaliates": &"closing",
			 "effect": "[Instant] When an enemy ends a walk Closing In on an ally, shoot it for {dmg}.",
			 "tiers": {"die_steps": [0, 1, 2]}, "tier_text": ["Weapon dice", "One step up", "Two steps up"]}],
		[&"disengage_volley", "Disengage Volley", &"ranger", &"pathfinder", 2, ATK, DEX, DEX, P, "1d6", 4, 6, 0, 0, 2, 2.0,
			{"weapons": SHOTS, "mem": 2, "weapon_dice": true, "around_ally": true, "damage_scale": 0.5,
			 "effect": "Aimed at an ally: shoots every enemy next to it, each for part of {dmg}.",
			 "tiers": {"damage_scale": [0.5, 0.6, 0.7]}, "tier_text": ["50% each", "60% each", "70% each"]}],
		[&"hound", "Hound", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"weapons": SHOTS, "mem": 1, "weapon_dice": true, "hound_tiles": 3,
			 "effect": "Shoots for {dmg}, one die step up against an enemy that walked far on its last turn.",
			 "tiers": {"hound_tiles": [3, 2, 1]}, "tier_text": ["Walked 3 tiles", "Walked 2", "Walked 1"]}],
		[&"intercept", "Intercept", &"ranger", &"pathfinder", 2, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "weapons": SHOTS, "mem": 2, "heals": true, "guard": &"intercept", "guard_amount": 20,
			 "effect": "[Instant] Until your next turn, the next ranged attack on an ally within 5 of you deals less.",
			 "tiers": {"guard_amount": [20, 30, 40]}, "tier_text": ["20% less", "30% less", "40% less"]}],
		[&"spooking_shot", "Spooking Shot", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "weapon_dice": true, "die_steps": -1,
			 "stacks": [[1, &"spooked_1"], [3, &"spooked_2"], [5, &"spooked_3"]],
			 "effect": "Shoots for {dmg}. Spends every Armor Shred: Spooked I at 1-2, II at 3-4, III at 5.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		# --- Tempest (INT) ---
		# --- Tempest / Windwalker (INT). The owner's ideas of 2026-11-08 and 09, tiered 2026-11-11: docs/backlog/windwalker_skills.md ---
		[&"nudge", "Nudge", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 3, 0, 0, 1, 1.0,
			{"energy": 0, "mem": 1, "aims_tile": true, "wind": &"nudge", "wind_tiles": 1, "aim_direction": true, "enemy_energy_extra": true,
			 "effect": "Move a unit in the direction you pick. Moving an enemy costs 1 more Energy.",
			 "tiers": {"wind_tiles": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"slipstream", "Slipstream", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "wind": &"slipstream", "wind_tiles": 4, "aim_direction": true,
			 "effect": "An ally glides in the direction you pick, over units and ground, to the farthest free tile.",
			 "tiers": {"wind_tiles": [4, 6, 8]}, "tier_text": ["Up to 4 tiles", "Up to 6", "Up to 8"]}],
		[&"gale_haul", "Gale Haul", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"haul",
			 "effect": "Pull an ally to a free tile beside you, over units and ground.",
			 "tiers": {"range_tiles": [6, 8, 10]}, "tier_text": ["Within 6", "Within 8", "Within 10"]}],
		[&"gust_swap", "Gust Swap", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"swap", "enemy_energy_extra": true,
			 "effect": "The unit aimed at and the next one behind it on the line trade places. 1 more Energy with an enemy.",
			 "tiers": {"range_tiles": [4, 5, 6]}, "tier_text": ["Within 4", "Within 5", "Within 6"]}],
		[&"vortex_draw", "Vortex Draw", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 1, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"vortex",
			 "effect": "Every unit near a tile is pulled 1 tile toward it, allies too.",
			 "tiers": {"area_radius": [1, 2, 3]}, "tier_text": ["Radius 1", "Radius 2", "Radius 3"]}],
		[&"whirl", "Whirl", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"whirl", "wind_tiles": 1,
			 "effect": "Every unit next to a tile steps around it clockwise; their facings turn with them.",
			 "tiers": {"wind_tiles": [1, 2, 3]}, "tier_text": ["One place", "Two places", "Three places"]}],
		[&"cinder_drive", "Cinder Drive", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "wind": &"drive", "wind_tiles": 2, "aim_direction": true,
			 "effect": "Slide the fire, oil, water or smoke on a tile in the direction you pick. It keeps its ticks.",
			 "tiers": {"wind_tiles": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"squall", "Squall", &"tempest", &"windwalker", 1, SAVE, INT, DEX, M, "1d4", 3, 4, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "square": true, "adds_shred": 1,
			 "effect": "{dmg} and 1 Fracture to every unit in a 3x3, allies too.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"sandblast", "Sandblast", &"tempest", &"windwalker", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "hits_armor": true,
			 "effect": "{dmg} that wears down Physical Armor in place of Magic Barrier.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"gust_front", "Gust Front", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 1, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "board_object": &"front", "object_ticks": 3,
			 "effect": "A 5-tile wall of wind beside you sweeps on 1 tile each Pulse, pushing everyone it passes 1 tile.",
			 "tiers": {"object_ticks": [3, 4, 5]}, "tier_text": ["3 Pulses", "4 Pulses", "5 Pulses"]}],
		[&"fogbank", "Fogbank", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"thick_smoke", "channel_ticks": 20, "wall_width": 3,
			 "effect": "Channel a 3-tile wall of thick smoke: nothing can target through it.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"drift_bank", "Drift Bank", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 1, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"smoke", "channel_ticks": 20, "drifts": true,
			 "effect": "Channel smoke on a tile and the 4 around it; it drifts 1 tile with the wind each Pulse.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"thermal", "Thermal", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 4, 1, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"thermal", "channel_ticks": 20,
			 "effect": "Channel rising air on a tile and the 4 around it: units on it count as one height higher.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"wind_wall", "Wind Wall", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"wind_wall", "channel_ticks": 20, "wall_width": 3,
			 "effect": "Channel a 3-tile wall: your enemies can't walk through. Ranged attacks through it have Disadvantage.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"counter_gust", "Counter-Gust", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "heals": true, "guard": &"counter", "guard_amount": 1,
			 "effect": "[Instant] Until your next turn, cancel the next enemy push or pull on an ally within 4.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["The next one", "The next 2", "The next 3"]}],
		[&"redirect", "Redirect", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 3, 1.0,
			{"instant": true, "energy": 1, "mem": 2, "aims_tile": true, "wind": &"redirect", "wind_tiles": 2, "aim_direction": true, "defensive": true,
			 "effect": "[Instant] Move where an enemy's charged skill will land, in the direction you pick.",
			 "tiers": {"wind_tiles": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		# --- Tempest / Thunderer (INT). The owner's ideas of 2026-11-08 and 09, tiered 2026-11-11: docs/backlog/thunderer_skills.md ---
		[&"arc_jump", "Arc Jump", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "arc_jumps": 3,
			 "effect": "A bolt for {dmg} that jumps to the nearest other unit within 2, again and again, each for half. Allies count.",
			 "tiers": {"arc_jumps": [3, 4, 5]}, "tier_text": ["3 jumps", "4 jumps", "5 jumps"]}],
		[&"crowd_surge", "Crowd Surge", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 4, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "crowd_steps_max": 2,
			 "effect": "{dmg} to the target and everyone within 1, allies too; one die step up per other enemy beside the target.",
			 "tiers": {"crowd_steps_max": [2, 3, 4]}, "tier_text": ["At most 2 steps", "At most 3", "At most 4"]}],
		[&"bridge", "Bridge", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "2d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bridges": true,
			 "effect": "{dmg} to the target, its nearest fellow within 4, and every unit on the line between, allies too.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"thunder_orb", "Thunder Orb", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "1d4", 3, 5, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "board_object": &"orb", "object_dice": "2d6", "object_ticks": 5,
			 "effect": "An orb down a line hits the first unit for {dmg} and blocks the tile before it. After 5 ticks it flies back to you.",
			 "tiers": {"object_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6 on the way back", "2d8", "2d10"]}],
		[&"thunderhead", "Thunderhead", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "board_object": &"head", "object_dice": "2d6", "object_ticks": 10,
			 "effect": "Hangs over water for 10 ticks. It breaks on every unit in that water when an enemy acts in it, or when it ends.",
			 "tiers": {"object_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"ground_fault", "Ground Fault", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "pool_except_target": true,
			 "effect": "Strike a unit in water: everyone else in that water takes {dmg}, the target nothing.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"smoke_arc", "Smoke Arc", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "smoke_pool": true, "aims_tile": false,
			 "effect": "Lightning runs through smoke: everyone in the smoke joined to the tile takes {dmg}.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"rolling_thunder", "Rolling Thunder", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 1, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "board_object": &"roll", "object_dice": "1d10", "object_ticks": 3,
			 "effect": "Lands beside you after 3 ticks and rolls on 1 tile each Pulse, hitting whoever stands there, allies too.",
			 "tiers": {"object_ticks": [3, 4, 5]}, "tier_text": ["3 tiles", "4 tiles", "5 tiles"]}],
		[&"eyewall", "Eyewall", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "2d6", 3, 5, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "hollow": true,
			 "effect": "{dmg} to every unit within 1 of a tile, but not on it.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"resonance", "Resonance", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "fracture_bonus_max": 4,
			 "effect": "{dmg} to each unit within 1; enemies take +2 per Fracture they carry. None is spent.",
			 "tiers": {"fracture_bonus_max": [4, 6, 8]}, "tier_text": ["At most +4", "At most +6", "At most +8"]}],
		[&"sheet_lightning", "Sheet Lightning", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d4", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "band_width": 3, "adds_shred": 1,
			 "effect": "A band across the target: {dmg} and 1 Fracture to each unit in it, allies too.",
			 "tiers": {"band_width": [3, 5, 7]}, "tier_text": ["3 wide", "5 wide", "7 wide"]}],
		[&"discharge", "Discharge", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "discharges": true,
			 "effect": "{dmg}, a die step up per Charge, then spends them. A turn with no lightning stores 1 Charge, at most 3.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"ball_lightning", "Ball Lightning", &"tempest", &"thunderer", 1, AUTO, INT, DEX, M, "", 0, 3, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "board_object": &"ball", "object_dice": "1d4", "object_ticks": 20,
			 "effect": "An orb on a free tile for 20 ticks: at each enemy's turn start, every unit within 1 of it is struck, allies too.",
			 "tiers": {"object_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"borrowed_lightning", "Borrowed Lightning", &"tempest", &"thunderer", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"arcing", "turns": 2, "arcing_share": 0.5,
			 "effect": "An ally's next weapon strike also hits every other unit in the target's water for a share, allies too.",
			 "tiers": {"arcing_share": [0.5, 0.75, 1.0]}, "tier_text": ["50%", "75%", "100%"]}],
		[&"faraday_veil", "Faraday Veil", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 4, 1, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "insulates": true, "status": &"insulated", "turns": 2,
			 "effect": "Allies near a tile are Insulated through their next turn: lightning passes them by.",
			 "tiers": {"area_radius": [1, 2, 3]}, "tier_text": ["Radius 1", "Radius 2", "Radius 3"]}],
		[&"lightning_rod", "Lightning Rod", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"conductive_1"], [3, &"conductive_2"]],
			 "effect": "{dmg}. Spends every Fracture: Conductive I at 1-2, Conductive II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"linked_current", "Linked Current", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"linked_1"], [3, &"linked_2"]],
			 "effect": "{dmg}. Spends every Fracture: Linked I at 1-2, II at 3 or more, tied to the nearest other enemy.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		# --- Torrent (INT) ---
		# --- Torrent / Tidecaller (INT). The owner's ideas of 2026-11-09, tiered 2026-11-11: docs/backlog/tidecaller_skills.md ---
		[&"tide_pool", "Tide Pool", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"water", "channel_ticks": 20, "channel_shape": &"square2",
			 "effect": "Channel water on a 2x2.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"spring", "Spring", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"water", "channel_ticks": 20, "channel_shape": &"spring",
			 "effect": "Channel water on your tile and the 4 around it. It moves with you as you walk.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"moat", "Moat", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"water", "channel_ticks": 20, "channel_shape": &"moat",
			 "effect": "Channel water on the 4 tiles around a unit, its own tile left dry.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"water_tentacle", "Water Tentacle", &"torrent", &"tidecaller", 1, SAVE, INT, DEX, M, "1d8", 3, 12, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "bound": true, "aim_direction": true, "tentacle": 3,
			 "effect": "Bound. From a tile of your water, a 3-tile line in the direction you pick: {dmg} to each unit on it.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"grasping_tide", "Grasping Tide", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 2, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "wind": &"grasp",
			 "effect": "Bound. Pull an enemy near your water into its nearest free tile, where it gets Wet I.",
			 "tiers": {"range_tiles": [2, 3, 4]}, "tier_text": ["Within 2 of your water", "Within 3", "Within 4"]}],
		[&"wave_crest", "Wave Crest", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "wind": &"crest", "wind_tiles": 1,
			 "effect": "Bound. Every enemy next to your water is pushed away from it.",
			 "tiers": {"wind_tiles": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"whirlpool", "Whirlpool", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "wind": &"whirlpool", "wind_tiles": 1,
			 "effect": "Bound. Every unit in your water near a tile of it is pulled 1 tile toward it.",
			 "tiers": {"wind_tiles": [1, 2, 3]}, "tier_text": ["Within 1", "Within 2", "Within 3"]}],
		[&"spout_lift", "Spout Lift", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "aim_direction": true, "aim_two": true, "wind": &"spout",
			 "effect": "Bound. Click an ally in your water, then another free tile of it: it moves there with no opportunity attacks.",
			 "tiers": {"cooldown_turns": [2, 1, 0]}, "tier_text": ["Cooldown 2", "Cooldown 1", "No cooldown"]}],
		[&"brine_spit", "Brine Spit", &"torrent", &"tidecaller", 1, SAVE, INT, DEX, M, "1d4", 3, 3, 0, 0, 1, 2.0,
			{"energy": 1, "mem": 1, "bound": true, "adds_shred": 1,
			 "effect": "Bound. {dmg} and 1 Fracture to an enemy within 3 of your water.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"shell_rise", "Shell Rise", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "bound": true, "heals": true, "guard": &"shell", "guard_amount": 6,
			 "effect": "[Instant] Bound. The next ally in your water an enemy attacks gains Barrier before the hit.",
			 "tiers": {"guard_amount": [6, 8, 10]}, "tier_text": ["1d6 Barrier", "1d8", "1d10"]}],
		[&"wellspout", "Wellspout", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "water_allies": true, "restore_barrier_dice": "1d4",
			 "effect": "Bound. Every ally in your water restores Barrier, up to its max.",
			 "tiers": {"restore_barrier_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"hardwater", "Hardwater", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "needs_in_water": true, "status": &"hardwater", "turns": 2,
			 "effect": "Bound. An ally in your water has Hardwater: its Magic Barrier soaks physical hits too.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"rinse", "Rinse", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "heals": true, "needs_in_water": true, "rinse": 2,
			 "effect": "Bound. Wash Fracture or Armor Shred stacks off an ally in your water, the larger pile first.",
			 "tiers": {"rinse": [2, 3, 4]}, "tier_text": ["Up to 2", "Up to 3", "Up to 4"]}],
		[&"tidal_focus", "Tidal Focus", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "heals": true, "needs_in_water": true, "status": &"tidal_focus", "turns": 2,
			 "effect": "Bound. An ally in your water: its next spell has Advantage against a Wet I target.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"undertow_hold", "Undertow Hold", &"torrent", &"tidecaller", 2, SAVE, INT, DEX, M, "1d6", 3, 12, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "needs_in_water": true, "stacks": [[1, &"held_1"], [3, &"held_2"]],
			 "effect": "Bound. {dmg} to an enemy in your water. Spends every Fracture: Held I at 1-2, Held II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"saturate", "Saturate", &"torrent", &"tidecaller", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"wet", 2], [3, &"wet", 3]],
			 "effect": "{dmg}. Spends every Fracture: Wet I at 1-2, Wet I for 2 turns at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"siphon", "Siphon", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "status": &"siphon", "turns": 2,
			 "effect": "Your damage to a Wet I enemy restores that much Barrier to your nearest ally.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through your next turn", "Through 2 turns", "Through 3 turns"]}],
		# --- Torrent / Frostbinder (INT). The owner's ideas of 2026-11-09, tiered 2026-11-11: docs/backlog/frostbinder_skills.md ---
		[&"frost_field", "Frost Field", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"ice", "channel_ticks": 20, "channel_shape": &"square2",
			 "effect": "Channel ice on a 2x2.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"freeze_the_pool", "Freeze the Pool", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "", 0, 5, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"ice", "channel_ticks": 20, "channel_shape": &"freeze",
			 "effect": "Channel: the water in a 3x3 is ice, then water again when you stop.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"icicle_burst", "Icicle Burst", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d8", 3, 12, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "bound": true, "aim_own_ice": true,
			 "effect": "Bound. A spike from a tile of your ice: {dmg} to every unit on it and next to it, allies too.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"deep_freeze", "Deep Freeze", &"torrent", &"frostbinder", 2, SAVE, INT, DEX, M, "2d8", 3, 12, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "needs_on_ice": true, "needs_wet": true,
			 "effect": "Bound. {dmg} to an enemy on your ice that is Wet I.",
			 "tiers": {"damage_dice": ["2d8", "2d10", "2d12"]}, "tier_text": ["2d8", "2d10", "2d12"]}],
		[&"cold_snap", "Cold Snap", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "1d6", 3, 12, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "bound": true, "retaliates": &"cold_snap",
			 "effect": "[Instant] Bound. When an enemy steps onto your ice, a spike hits it for {dmg}.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"ice_block", "Ice Block", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "aim_own_ice": true, "board_object": &"block", "wind_tiles": 1,
			 "effect": "Bound. A block on a tile of your ice: nobody walks through until your channel ends.",
			 "tiers": {"wind_tiles": [1, 2, 3]}, "tier_text": ["1 block", "2 blocks", "3 blocks"]}],
		[&"glide", "Glide", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "moves_user": &"glide", "wind_tiles": 4,
			 "effect": "Bound. Standing on your ice, slide along it in a straight line, with no opportunity attacks.",
			 "tiers": {"wind_tiles": [4, 6, 8]}, "tier_text": ["Up to 4 tiles", "Up to 6", "Up to 8"]}],
		[&"glaze", "Glaze", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "", 0, 2, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "glazes": true,
			 "effect": "Bound. Your ice spreads under an enemy near it: Torrent spells meet their condition against it.",
			 "tiers": {"range_tiles": [2, 3, 4]}, "tier_text": ["Within 2 of your ice", "Within 3", "Within 4"]}],
		[&"flash_freeze", "Flash Freeze", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "consumes_wet_steps": 2,
			 "effect": "{dmg}. A Wet I target loses Wet I and takes it two die steps up.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"absolute_zero", "Absolute Zero", &"torrent", &"frostbinder", 2, SAVE, INT, DEX, M, "3d10", 3, 6, 0, 13, 4, 2.0,
			{"energy": 2, "mem": 3, "needs_wet": true,
			 "effect": "Lands 8 ticks later: {dmg}, only if the target is Wet I then. Else nothing.",
			 "tiers": {"damage_dice": ["3d10", "3d12", "4d12"]}, "tier_text": ["3d10", "3d12", "4d12"]}],
		[&"shatterpoint", "Shatterpoint", &"torrent", &"frostbinder", 2, SAVE, INT, DEX, M, "1d8", 3, 5, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "shatters": true,
			 "effect": "Shatter an ice tile: {dmg} to every unit on it and next to it, and the ice turns to water.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"cold_read", "Cold Read", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "reads_still": true,
			 "effect": "{dmg}, one die step up against a target that didn't walk on its last turn.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"needle_volley", "Needle Volley", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d4", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "shots": 3, "adds_shred": 1,
			 "effect": "Three needles of {dmg} at one target, each adding 1 Fracture.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4 each", "1d6 each", "1d8 each"]}],
		[&"frostbite_mark", "Frostbite Mark", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "", 0, 5, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "frostbite_steps": 1,
			 "effect": "Mark a target: the next hit on it before its next turn, from anyone, is one die step up.",
			 "tiers": {"frostbite_steps": [1, 2, 3]}, "tier_text": ["One step", "Two steps", "Three steps"]}],
		[&"freeze_solid", "Freeze Solid", &"torrent", &"frostbinder", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"chilled_1"], [3, &"chilled_2"], [5, &"frozen_3"]],
			 "effect": "{dmg}. Spends every Fracture: Chilled I at 1-2, Chilled II at 3-4, Frozen III at 5.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"brittle", "Brittle", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"brittle_1"], [3, &"brittle_2"]],
			 "effect": "{dmg}. Spends every Fracture: Brittle I at 1-2, Brittle II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"encase", "Encase", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "", 0, 3, 0, 0, 3, 1.0,
			{"instant": true, "energy": 1, "mem": 2, "heals": true, "status": &"encased", "turns": 2,
			 "effect": "[Instant] An ally takes no damage from the next hit before its next turn, and skips that turn.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Within 3", "Within 4", "Within 5"]}],
		[&"iceshatter", "Iceshatter", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "1d4", 3, 5, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 2, "retaliates": &"assist",
			 "effect": "[Instant] When an ally hits a Wet I enemy, add a shard for {dmg}.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		# --- Cinder (INT) ---
		# --- Cinder / Firebrand (INT). The owner's ideas of 2026-11-09, tiered 2026-11-11: docs/backlog/firebrand_skills.md ---
		[&"halo", "Halo", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"light", "channel_ticks": 20, "channel_shape": &"spring",
			 "effect": "Channel light on your tile and the 4 around it. It moves with you; nobody in it can be Obscured.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"lighthouse", "Lighthouse", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "", 0, 1, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"light", "channel_ticks": 20, "channel_shape": &"beam",
			 "effect": "Channel a 5-tile beam of light toward a tile beside you. It turns 90 degrees clockwise at each of your turn starts.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"corona_lash", "Corona Lash", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d8", 3, 2, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "bound": true,
			 "effect": "Bound. A ray from your light hits a unit within 2 of it for {dmg}.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"solar_flare", "Solar Flare", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "1d8", 3, 0, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "flare": true,
			 "effect": "Bound. {dmg} to every enemy in your light that faces you.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"glint", "Glint", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "1d4", 3, 12, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "bound": true, "retaliates": &"glint",
			 "effect": "[Instant] Bound. When an enemy in your light turns to face you, it takes {dmg}.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"glare", "Glare", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d10", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1,
			 "effect": "A beam of light at one enemy for {dmg}.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"noon_beam", "Noon Beam", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "1d10", 3, 5, 0, 25, 2, 2.0,
			{"energy": 1, "mem": 2, "beam_line": 5, "facing_steps": 1,
			 "effect": "Lands 4 ticks later on a 5-tile line from you: {dmg} to each unit on it, a die step up on those facing you.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"eclipse", "Eclipse", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "3d8", 3, 0, 3, 13, 4, 2.0,
			{"energy": 2, "mem": 3, "facing_only": true,
			 "effect": "Lands 8 ticks later: {dmg} to every enemy within 3 of where you cast it that faces you.",
			 "tiers": {"damage_dice": ["3d8", "3d10", "3d12"]}, "tier_text": ["3d8", "3d10", "3d12"]}],
		[&"dazzle_turn", "Dazzle Turn", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 0, 0, 2, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "dazzles": true,
			 "effect": "Every enemy near you turns to face you.",
			 "tiers": {"area_radius": [2, 3, 4]}, "tier_text": ["Within 2", "Within 3", "Within 4"]}],
		[&"moth_to_flame", "Moth to Flame", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "needs_facing": true, "pull": 2,
			 "effect": "Pull an enemy that faces you toward you.",
			 "tiers": {"pull_tiles": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"afterimage", "Afterimage", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 0, 2, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "moves_user": &"to_tile",
			 "effect": "Dart to a free tile with no opportunity attacks; enemies facing your old tile keep facing it.",
			 "tiers": {"range_tiles": [2, 3, 4]}, "tier_text": ["Within 2", "Within 3", "Within 4"]}],
		[&"dispel_the_shadows", "Dispel the Shadows", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 0, 4, 1, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "dispels": true,
			 "effect": "Clears the smoke in a square, and ends Obscured I and Concealed on everyone in it.",
			 "tiers": {"area_radius": [1, 2, 3]}, "tier_text": ["3x3", "5x5", "7x7"]}],
		[&"shaded_eyes", "Shaded Eyes", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 0, 0, 2, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "around_self": true, "status": &"shaded_eyes", "turns": 2,
			 "effect": "Allies near you can't be Blinded by your light, through your next turn.",
			 "tiers": {"area_radius": [2, 3, 4]}, "tier_text": ["Within 2", "Within 3", "Within 4"]}],
		[&"radiant_ward", "Radiant Ward", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "guard": &"ward", "guard_amount": 1,
			 "effect": "Until your next turn, a melee attack on you from an enemy facing you has Disadvantage.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["The next one", "The next 2", "The next 3"]}],
		[&"pincer_light", "Pincer Light", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "guard": &"pincer", "guard_amount": 1,
			 "effect": "Until your next turn, allies' hits from behind an enemy that faces you are die steps up.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["One step", "Two steps", "Three steps"]}],
		[&"warm_glow", "Warm Glow", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "guard": &"glow", "guard_amount": 1,
			 "effect": "At your next turn start, restore HP for each enemy facing you.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["1 HP each", "2 HP each", "3 HP each"]}],
		[&"transfix", "Transfix", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"transfixed_1"], [3, &"transfixed_2"], [5, &"transfixed_3"]],
			 "effect": "{dmg}. Spends every Fracture: Transfixed I at 1-2, II at 3-4, III at 5.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"overexposure", "Overexposure", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"washed_out_1"], [3, &"washed_out_2"]],
			 "effect": "{dmg}. Spends every Fracture: Washed Out I at 1-2, Washed Out II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		# --- Cinder / Pyromancer (INT). The owner's ideas of 2026-11-09, tiered 2026-11-12: docs/backlog/pyromancer_skills.md ---
		[&"wildfire", "Wildfire", &"cinder", &"pyromancer", 2, AUTO, INT, DEX, M, "", 0, 4, 1, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"fire", "channel_ticks": 20, "spreads": true,
			 "effect": "Channel fire on a tile and the 4 around it. Each Pulse it spreads 1 tile into oil and brambles beside it.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"wall_of_flame", "Wall of Flame", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"fire", "channel_ticks": 20, "wall_width": 3,
			 "effect": "Channel a 3-tile wall of fire.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"fuel_line", "Fuel Line", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 0, 1, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"oil", "channel_ticks": 20, "channel_shape": &"line4",
			 "effect": "Channel oil on the 4 tiles in a line from you, toward a tile beside you. Fire races down it.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"flare_lash", "Flare Lash", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "1d8", 3, 2, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "bound": true,
			 "effect": "Bound. A whip of flame hits a unit within 2 of your fire for {dmg}.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"flame_burst", "Flame Burst", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d8", 3, 12, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "aim_own_fire": true,
			 "effect": "Bound. A tile of your fire erupts: {dmg} to every unit on it and next to it, allies too.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"backdraft_jet", "Backdraft Jet", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "1d6", 3, 12, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "bound": true, "retaliates": &"backdraft",
			 "effect": "[Instant] Bound. When an enemy steps next to your fire, a jet hits it for {dmg}.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"ember_step", "Ember Step", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "moves_user": &"to_own_fire",
			 "effect": "Bound. Move to a free tile of your fire, with no opportunity attacks.",
			 "tiers": {"range_tiles": [4, 6, 8]}, "tier_text": ["Within 4", "Within 6", "Within 8"]}],
		[&"combust", "Combust", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "combusts": true,
			 "effect": "{dmg}. A Burning target loses its Burning and takes it a die step up per step of it.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"flashover", "Flashover", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d8", 3, 0, 3, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "flashover": true,
			 "effect": "Every fire tile within 3 of you flares: {dmg} to each unit on one, then that fire goes out.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"detonate", "Detonate", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "2d6", 3, 4, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "detonates": true,
			 "effect": "The oil in a 3x3 explodes: {dmg} to each unit on it, and the oil is gone.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"cinder_rain", "Cinder Rain", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "1d4", 3, 5, 1, 20, 2, 2.0,
			{"energy": 1, "mem": 1, "square": true, "adds_shred": 1, "lights_area": true,
			 "effect": "Lands 5 ticks later: {dmg} and 1 Fracture to each unit in a 3x3, and its oil and brambles catch fire.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"burnout", "Burnout", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "4d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 3, "burns_out": true,
			 "effect": "{dmg}. Then your channel ends and you can't cast fire on your next turn.",
			 "tiers": {"damage_dice": ["4d8", "4d10", "4d12"]}, "tier_text": ["4d8", "4d10", "4d12"]}],
		[&"contagion", "Contagion", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "contagion": true,
			 "effect": "{dmg}. If it falls while Burning before its next turn, its Burning passes to the nearest other enemy.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"firebreak", "Firebreak", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "heals": true, "status": &"firebreak", "turns": 2,
			 "effect": "Bound. Enemies can't walk through your fire, through your next turn.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Until your next turn", "Until 2 turns", "Until 3 turns"]}],
		[&"fireproof", "Fireproof", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 0, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"fireproof", "turns": 2,
			 "effect": "An ally takes no fire damage, through its next turn.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Within 3", "Within 4", "Within 5"]}],
		[&"ignite", "Ignite", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"burning_1"], [3, &"burning_2"], [5, &"engulfed_3"]],
			 "effect": "{dmg}. Spends every Fracture: Burning I at 1-2, Burning II at 3-4, Engulfed III at 5.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"spreading_burn", "Spreading Burn", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"spreading_1"], [3, &"spreading_2"]],
			 "effect": "{dmg}. Spends every Fracture: Spreading I at 1-2, Spreading II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"scorch", "Scorch", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"scorched_1"], [3, &"scorched_2"]],
			 "effect": "{dmg}. Spends every Fracture: Scorched I at 1-2, Scorched II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		# --- Verdant (WIS) ---
		# --- Verdant / Thornweaver (WIS). The owner's ideas of 2026-11-09, tiered 2026-11-12: docs/backlog/thornweaver_skills.md ---
		[&"bramble_patch", "Bramble Patch", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"brambles", "channel_ticks": 20, "channel_shape": &"square2",
			 "effect": "Channel brambles on a 2x2. Units standing in them are Restrained I, both sides.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"hedge_line", "Hedge Line", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"brambles", "channel_ticks": 20, "channel_shape": &"line4_at", "hedge": true,
			 "effect": "Channel a 4-tile line of brambles from a tile, on away from you. A unit that walks into it ends its move there.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"grasping_roots", "Grasping Roots", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 2, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "pulls_to_brambles": 1,
			 "effect": "Bound. Vines grab a unit within 2 of your brambles and pull it 1 tile into them.",
			 "tiers": {"range_tiles": [2, 3, 4]}, "tier_text": ["Within 2", "Within 3", "Within 4"]}],
		[&"thorn_burst", "Thorn Burst", &"verdant", &"thornweaver", 2, SAVE, WIS, DEX, M, "1d8", 3, 12, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "aim_own_brambles": true,
			 "effect": "Bound. A tile of your brambles bursts: {dmg} to every unit on it and next to it, allies too.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"creeping_vines", "Creeping Vines", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "creeps": 1,
			 "effect": "Bound. Your brambles grow toward a unit within 3 of them.",
			 "tiers": {"creeps": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"barbed_hold", "Barbed Hold", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "instant": true, "bound": true, "heals": true, "guard": &"barbed", "guard_amount": 4,
			 "effect": "[Instant] Bound. Until your next turn, the next enemy to step out of your brambles takes barbs and its move ends.",
			 "tiers": {"guard_amount": [4, 6, 8]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"vine_lasso", "Vine Lasso", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "pulls_to_brambles": 2,
			 "effect": "Pull a unit toward your nearest brambles, or toward you with none down.",
			 "tiers": {"pulls_to_brambles": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"pull_together", "Pull Together", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "pull_together": 3,
			 "effect": "An enemy and the nearest other enemy near it are pulled 1 tile toward each other.",
			 "tiers": {"pull_together": [3, 4, 5]}, "tier_text": ["Within 3 of each other", "Within 4", "Within 5"]}],
		[&"grapple", "Grapple", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 1, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "guard": &"grapple", "guard_amount": 0,
			 "effect": "Hold an enemy next to you: until your next turn neither of you can walk, and it can attack only you.",
			 "tiers": {"guard_amount": [0, 1, 2]}, "tier_text": ["Hold", "Its hits on you a step down", "Two steps down"]}],
		[&"briar_ward", "Briar Ward", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"briar_ward", "turns": 2,
			 "effect": "An ally walks through brambles freely and isn't Restrained by them.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"hold_for_the_party", "Hold for the Party", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "guard": &"hold", "guard_amount": 1,
			 "effect": "Until your next turn, allies' hits on a Restrained enemy are die steps up.",
			 "tiers": {"guard_amount": [1, 2, 3]}, "tier_text": ["One step", "Two steps", "Three steps"]}],
		[&"snag", "Snag", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d4", 3, 4, 0, 0, 1, 2.0,
			{"energy": 0, "mem": 1, "restrained_steps": 1,
			 "effect": "A snag of thorns for {dmg}, a die step up on a Restrained target. Its Base earns a pip of Energy.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"barbs", "Barbs", &"verdant", &"thornweaver", 1, SAVE, WIS, DEX, M, "1d4", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "adds_shred": 1, "shreds_armor": true,
			 "effect": "Thorns for {dmg}. They build Armor Shred, not Fracture, for the party's physical payoffs.",
			 "tiers": {"adds_shred": [1, 2, 3]}, "tier_text": ["1 Armor Shred", "2 Armor Shred", "3 Armor Shred"]}],
		[&"thorn_harvest", "Thorn Harvest", &"verdant", &"thornweaver", 2, SAVE, WIS, DEX, M, "1d8", 3, 0, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "harvest": true,
			 "effect": "Bound. Every unit standing in your brambles takes {dmg}, and those brambles are gone.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"lash_back", "Lash Back", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d6", 3, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "instant": true, "bound": true, "retaliates": &"lash",
			 "effect": "[Instant] Bound. When an enemy hits an ally next to your brambles, a vine lashes it for {dmg}.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"strangling_growth", "Strangling Growth", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "needs_restrained": true, "delays_turn": 5,
			 "effect": "A Restrained enemy's next turn comes later. 10 ticks at most a round.",
			 "tiers": {"delays_turn": [5, 7, 10]}, "tier_text": ["5 ticks", "7 ticks", "10 ticks"]}],
		[&"untangle", "Untangle", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "untangles": true,
			 "effect": "Free an ally from Restrained, Snared and Tangled.",
			 "tiers": {"range_tiles": [4, 5, 6]}, "tier_text": ["Within 4", "Within 5", "Within 6"]}],
		[&"snare", "Snare", &"verdant", &"thornweaver", 1, SAVE, WIS, STR, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"snared_1"], [3, &"snared_2"], [5, &"snared_3"]],
			 "effect": "{dmg}. Spends every Fracture: Snared I at 1-2, Snared II at 3-4, Snared III at 5.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"disarm", "Disarm", &"verdant", &"thornweaver", 2, SAVE, WIS, STR, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"disarmed_1"], [3, &"disarmed_2"]],
			 "effect": "{dmg}. Spends every Fracture: Disarmed I at 1-2, Disarmed II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"vine_link", "Vine Link", &"verdant", &"thornweaver", 2, SAVE, WIS, STR, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"tangled_1"], [3, &"tangled_2"]],
			 "effect": "{dmg}. Spends every Fracture: Tangled I at 1-2, Tangled II at 3 or more, tied to the nearest other enemy.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		# --- Verdant / Mender (WIS). The owner's ideas of 2026-11-09, tiered 2026-11-12: docs/backlog/mender_skills.md ---
		[&"grove", "Grove", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"grove", "channel_ticks": 20, "channel_shape": &"square2",
			 "effect": "Channel a 2x2 Grove. Any unit ending its turn in it restores 1d4 HP, enemies too.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"bloom_burst", "Bloom Burst", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "1d6", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "grove_allies": true,
			 "effect": "Bound. Every ally in your Grove restores {dmg} HP.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"root_mend", "Root Mend", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "instant": true, "bound": true, "heals": true, "guard": &"rootmend", "guard_amount": 6,
			 "effect": "[Instant] Bound. Until your next turn, the next ally in your Grove to drop below half HP restores 1d6 at once.",
			 "tiers": {"guard_amount": [6, 8, 10]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"pollen_lift", "Pollen Lift", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "grove_allies": true, "status": &"pollen", "turns": 2, "buff_amount": 1,
			 "effect": "Bound. Allies in your Grove: their next hit, before their next turn ends, is die steps up.",
			 "tiers": {"buff_amount": [1, 2, 3]}, "tier_text": ["One step", "Two steps", "Three steps"]}],
		[&"triage", "Triage", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "2d4", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "heals": true, "triage": true,
			 "effect": "The ally with the lowest HP within 4 restores {dmg} HP.",
			 "tiers": {"damage_dice": ["2d4", "2d6", "2d8"]}, "tier_text": ["2d4", "2d6", "2d8"]}],
		[&"mend_chain", "Mend Chain", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "heals": true, "heal_jumps": 1,
			 "effect": "An ally restores {dmg} HP. Then it jumps to the nearest other ally within 2 for half.",
			 "tiers": {"heal_jumps": [1, 2, 3]}, "tier_text": ["Once", "Twice", "3 times"]}],
		[&"bud", "Bud", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "2d6", 3, 4, 0, 4, 2, 2.0,
			{"energy": 1, "mem": 1, "heals": true,
			 "effect": "Lands 4 ticks later on a tile: the ally on it restores {dmg} HP. If it moved off, it misses.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"regrowth", "Regrowth", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"healing", "turns": 2, "buff_dice": "1d4",
			 "effect": "An ally gains Healing: it restores HP at the start of each of its next 2 turns.",
			 "tiers": {"buff_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4 a turn", "1d6 a turn", "1d8 a turn"]}],
		[&"graft", "Graft", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "graft": 6,
			 "effect": "Move some of your own HP to an ally. You keep at least 1.",
			 "tiers": {"graft": [6, 8, 10]}, "tier_text": ["Up to 6", "Up to 8", "Up to 10"]}],
		[&"purge", "Purge", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "purges": 1,
			 "effect": "Remove an ally's highest-tier bad statuses.",
			 "tiers": {"purges": [1, 2, 3]}, "tier_text": ["Its highest", "Its 2 highest", "Its 3 highest"]}],
		[&"absorb_affliction", "Absorb Affliction", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "absorbs": 1,
			 "effect": "Take an ally's highest-tier bad statuses onto yourself, one tier lower. A tier I one is gone.",
			 "tiers": {"absorbs": [1, 2, 3]}, "tier_text": ["Its highest", "Its 2 highest", "Its 3 highest"]}],
		[&"ward_seed", "Ward Seed", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"ward_seed", "turns": 2,
			 "effect": "An ally can't gain a tier I bad status.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"rescue_bloom", "Rescue Bloom", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 3, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "heals": true, "rescues": true,
			 "effect": "Stand a Down ally up at 25% HP from a distance, with no flask.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Within 3", "Within 4", "Within 5"]}],
		[&"last_leaf", "Last Leaf", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "instant": true, "heals": true, "guard": &"leaf", "guard_amount": 3, "uses_per_battle": 1,
			 "effect": "[Instant] Until your next turn, the next ally in range that would go Down stays at 1 HP. Once a battle.",
			 "tiers": {"guard_amount": [3, 4, 5]}, "tier_text": ["Allies within 3", "Within 4", "Within 5"]}],
		[&"quickening", "Quickening", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "needs_in_grove": true, "hurries": 5,
			 "effect": "Bound. An ally in your Grove: its next turn comes sooner. 10 ticks at most a round.",
			 "tiers": {"hurries": [5, 7, 10]}, "tier_text": ["5 ticks", "7 ticks", "10 ticks"]}],
		[&"empower", "Empower", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 3, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "status": &"empowered", "turns": 2,
			 "effect": "An ally's next tiered skill counts one tier higher, at the cost of its own.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Within 3", "Within 4", "Within 5"]}],
		[&"extend", "Extend", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "extends_buffs": 1,
			 "effect": "An ally's good statuses each last longer.",
			 "tiers": {"extends_buffs": [1, 2, 3]}, "tier_text": ["1 more turn", "2 more", "3 more"]}],
		[&"lifebond", "Lifebond", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"lifebond", "turns": 2, "buff_amount": 1,
			 "effect": "An ally's hits restore HP to it, through its next turn.",
			 "tiers": {"buff_amount": [1, 2, 3]}, "tier_text": ["1 HP a hit", "2 HP", "3 HP"]}],
		[&"wilt", "Wilt", &"verdant", &"mender", 1, SAVE, WIS, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"wilted_1"], [3, &"wilted_2"]],
			 "effect": "{dmg}. Spends every Fracture: Wilted I at 1-2 (healing it gets is halved), Wilted II at 3 or more (none).",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"thorn_prick", "Thorn Prick", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "1d4", 3, 4, 0, 0, 1, 2.0,
			{"energy": 0, "mem": 1,
			 "effect": "A prick of thorns for {dmg}. Its Base earns a pip of Energy, like a weapon strike.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		# --- Tremor (WIS) ---
		# --- Personal: one named recruit each (data/run/recruits.gd) ---
		[&"pebble_toss", "Pebble Toss", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"personal": "Garth", "ground": &"rubble", "effect": "Garth's toss of rubble for {dmg}, leaving rubble."}],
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
		[&"hook_cut", "Hook Cut", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d8", 3, 2, 0, 0, 2, 2.0,
			{"personal": "Bracken", "weapons": MELEE, "pull": 1, "effect": "Bracken's hooked cut for {dmg}. The enemy is pulled 1 tile toward you, if the tile is free."}],
		[&"snap_shot", "Snap Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d4", 3, 5, 0, 0, 1, 1.0,
			{"personal": "Ness", "weapons": SHOTS, "effect": "Ness's light shot for {dmg}."}],
		[&"ember_lash", "Ember Lash", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "1d6", 3, 3, 0, 0, 2, 2.0,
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
		[&"thorn_volley", "Thorn Volley", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d8", 4, 6, 0, 0, 3, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "effect": "A shot wrapped in vines for {dmg}. The target is Restrained I for 1 turn.",
			 "req": {&"ranger": 2, &"verdant": 1}, "status": &"restrained", "turns": 1}],
		# --- Instants: usable as reactions (docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md) ---
		[&"spark", "Spark", &"tempest", &"thunderer", 1, AUTO, INT, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"instant": true, "energy": 1, "effect": "[Instant] A snap of lightning up to 4 tiles for {dmg}."}],
		[&"flash", "Flash", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"instant": true, "energy": 1, "effect": "[Instant] A burst of flame up to 4 tiles for {dmg}. Spends Fracture on a status: [Consume]."}],
		[&"brace", "Brace", &"warrior", &"sentinel", 1, AUTO, CON, DEX, P, "", 0, 2, 0, 0, 3, 2.0,
			{"instant": true, "energy": 1, "weapons": MELEE, "heals": true, "restore_armor": 6, "effect": "[Instant] An ally within 2 tiles restores 6 Armor, up to its max."}],
		[&"battle_hymn", "Battle Hymn", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 0, 4, 0, 0, 3, 2.0,
			{"instant": true, "energy": 1, "heals": true, "status": &"battle_hymn", "turns": 2, "effect": "[Instant] An ally within 4 tiles has +2 STR, DEX and INT mods through its next turn."}],
		# --- Tremor / Earthshaper (WIS, physical damage that builds Fracture). The owner's rework of 2026-11-12: docs/backlog/earthshaper_skills.md ---
		[&"pebble_shot", "Pebble Shot", &"tremor", &"earthshaper", 1, SAVE, WIS, DEX, P, "1d4", 3, 5, 0, 0, 2, 2.0,
			{"energy": 0, "mem": 1,
			 "effect": "A flung pebble for {dmg}. Its Base earns a pip of Energy, like a weapon strike.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"rock_fall", "Rock Fall", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "2d6", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"rock_fall",
			 "effect": "5 ticks later, a rock hits every unit within 1 of the tile for {dmg}, allies too.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"stone_stomp", "Stone Stomp", &"tremor", &"earthshaper", 1, SAVE, WIS, DEX, P, "1d8", 3, 4, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "tremor_kind": &"stomp",
			 "effect": "{dmg} to a 1x3 line from the tile, straight or diagonal. Leaves rubble.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"fault_spike", "Fault Spike", &"tremor", &"earthshaper", 1, SAVE, WIS, DEX, P, "1d10", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "needs_on_rubble": true,
			 "effect": "A spike erupts into a unit standing on rubble for {dmg}.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"crag_toss", "Crag Toss", &"tremor", &"earthshaper", 1, SAVE, WIS, DEX, P, "1d8", 3, 5, 1, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "square": true, "tremor_kind": &"crag", "tremor_dice2": "1d4",
			 "effect": "{dmg} to every unit within 1 of the tile. If it hits only one, that one takes more.",
			 "tiers": {"tremor_dice2": ["1d4", "1d6", "1d8"]}, "tier_text": ["+1d4", "+1d6", "+1d8"]}],
		[&"boulder", "Boulder", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d6", 3, 1, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"boulder",
			 "effect": "A boulder rolls from beside you, 3 tiles a Pulse, up to 9. It explodes on a unit, a wall or stone, or when you use Boulder again: {dmg} + 1 a tile rolled, wider the further it went. The cooldown starts when it explodes.",
			 "tiers": {"damage_dice": ["1d6", "2d6", "3d6"]}, "tier_text": ["1d6", "2d6", "3d6"]}],
		[&"rock_barrage", "Rock Barrage", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d6", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"barrage",
			 "effect": "4 rocks, 2 ticks apart, each {dmg} within 1 of the tile. The 2x2 under you becomes Worked Ground for good; you can't cast it from Worked Ground.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"countdown_cairns", "Countdown Cairns", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"cairns",
			 "effect": "3 cairns in a line 2 tiles apart, from the tile on away from you. They fire in that order at +3, +6 and +9 ticks: {dmg} within 1 of each.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"millrace", "Millrace", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"millrace",
			 "effect": "A disc rolls round the tiles 2 from the tile, one every 2 ticks for 12 ticks: {dmg} to the unit on its tile. The centre is safe.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"rolling_slab", "Rolling Slab", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "1d8", 3, 1, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"slab",
			 "effect": "A slab rolls from beside you, 1 tile every 3 ticks for 5 tiles: {dmg} to each unit in its way.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"ripple_spike", "Ripple Spike", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "2d6", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"ripple", "tremor_dice2": "1d8",
			 "effect": "+3 ticks: {dmg} on the tile. +6 ticks: the ring around it is hit.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"], "tremor_dice2": ["1d8", "1d10", "1d12"]}, "tier_text": ["2d6 / ring 1d8", "2d8 / 1d10", "2d10 / 1d12"]}],
		[&"raise_ground", "Raise Ground", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"raised", "channel_ticks": 20, "channel_shape": &"square2",
			 "effect": "Channel a 2x2 one height level higher.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"stone_wall", "Stone Wall", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"stone", "channel_ticks": 20, "channel_shape": &"wall2",
			 "effect": "Channel a 2-tile wall of stone: nothing walks or sees through it.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"shove", "Shove", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"shove", "channel_ticks": 20, "channel_shape": &"shove2",
			 "effect": "Channel a 1x2 pointing away from you: every unit on it now, stepping on it or starting its turn on it is shoved 2 tiles that way.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"rockslide", "Rockslide", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "", 3, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "tremor_kind": &"rockslide", "tremor_n": 1,
			 "effect": "Bound. The tile of your stone nearest the aim moves toward it, pushing a unit there 1 tile.",
			 "tiers": {"tremor_n": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"earthen_wall", "Earthen Wall", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "", 3, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"earthen_wall",
			 "effect": "Bound. Your stone moves 1 tile every 3 ticks toward the aim, up to 3 times, pushing units it meets 1 tile.",
			 "tiers": {"damage_dice": ["", "1d4", "1d6"]}, "tier_text": ["Push", "Push and 1d4", "Push and 1d6"]}],
		[&"shrapnel", "Shrapnel", &"tremor", &"earthshaper", 2, SAVE, WIS, DEX, P, "1d8", 3, 12, 1, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "aim_own_stone": true,
			 "effect": "Bound. Break a tile of your stone: {dmg} to every unit next to it, allies too.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"pull_wall", "Pull Wall", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d10", 3, 12, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "aim_own_stone": true, "stone_min": 4, "stone_max": 6, "tremor_kind": &"pull_wall",
			 "effect": "Bound. Break a tile of your stone 4-6 from you: it flies toward you and hits the first enemy on the line for {dmg}.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"push_wall", "Push Wall", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "1d10", 3, 12, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "aim_own_stone": true, "stone_min": 1, "stone_max": 3, "tremor_kind": &"push_wall",
			 "effect": "Bound. Break a tile of your stone 1-3 from you: it flies away from you and hits the first enemy on the line for {dmg}.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"seesaw", "Seesaw", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 4, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"seesaw",
			 "effect": "Bound. A second stone rises on the tile; it and your nearest stone move 1 tile toward each other every 3 ticks until they meet: {dmg} to a unit in the way.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"granite_guard", "Granite Guard", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "restore_armor_dice": "1d6",
			 "effect": "An ally restores Physical Armor, up to max.",
			 "tiers": {"restore_armor_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6 Armor", "1d8 Armor", "1d10 Armor"]}],
		[&"earth_mantle", "Earth Mantle", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "status": &"earth_mantle", "turns": 2, "restore_armor_dice": "1d4",
			 "effect": "Through its next turn, an ally's Physical Armor can go 50% over its max, and it restores some now.",
			 "tiers": {"restore_armor_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4 Armor", "1d6 Armor", "1d8 Armor"]}],
		[&"stoneform", "Stoneform", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 4, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "status": &"stoneform", "turns": 2,
			 "effect": "An ally takes half damage until its next turn, but can't walk on that turn.",
			 "tiers": {"range_tiles": [4, 5, 6]}, "tier_text": ["Within 4", "Within 5", "Within 6"]}],
		[&"ironhide", "Ironhide", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"ironhide", "turns": 2,
			 "effect": "An ally gets +2 AC.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"petrify", "Petrify", &"tremor", &"earthshaper", 1, SAVE, WIS, CON, P, "1d6", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"petrified_1"], [3, &"petrified_2"], [5, &"petrified_3"]],
			 "effect": "{dmg}. Spends every Fracture: Petrified I at 1-2, Petrified II at 3-4, Petrified III at 5.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"sink", "Sink", &"tremor", &"earthshaper", 2, SAVE, WIS, CON, P, "1d6", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"sunk_1"], [3, &"sunk_2"]],
			 "effect": "{dmg}. Spends every Fracture: Sunk I at 1-2, Sunk II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		# --- Tremor / Quakebreaker (WIS, physical damage that builds Fracture). The owner's rework of 2026-11-12: docs/backlog/quakebreaker_skills.md ---
		[&"rattle", "Rattle", &"tremor", &"quakebreaker", 1, SAVE, WIS, CON, P, "1d4", 3, 4, 1, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "square": true, "adds_shred": 1,
			 "effect": "{dmg} and 1 Fracture to every unit in a 3x3, allies too.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"dive", "Dive", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "1d6", 3, 4, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"dive",
			 "effect": "Go underground (no one can target you, you can't act) and burst out on the tile 6 ticks later: {dmg} to every unit next to it.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"heavy_tread", "Heavy Tread", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "1d4", 3, 3, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"tread",
			 "effect": "Dash up to 3 tiles in a line, leaving rubble. At each step, {dmg} to the units on the tile ahead and the two beside it.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"slide", "Slide", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "tremor_kind": &"slide", "tremor_n": 2,
			 "effect": "A unit slides away from you, one tile a tick.",
			 "tiers": {"tremor_n": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"bedrock_knock", "Bedrock Knock", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d4", 3, 0, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "tremor_kind": &"knock",
			 "effect": "A ring 3 from you rises for 6 ticks: {dmg} to a unit on it now or stepping on it. The centre is safe.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"counter_tide", "Counter-Tide", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d8", 3, 6, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "tremor_kind": &"counter_tide",
			 "effect": "A wave runs 6 tiles toward the aim, a tile a tick: {dmg} to each unit it passes. If it meets a wall or stone it runs back for half.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"funnel_wave", "Funnel Wave", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "tremor_kind": &"funnel",
			 "effect": "A wave 3 wide runs 5 tiles toward the aim: {dmg} to each unit in it at +2 ticks. A unit behind a wall or stone is hit at +4 instead.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"fan_quake", "Fan Quake", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d8", 3, 1, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"fan",
			 "effect": "A cone grows toward the aim: 1 out at +2, 2 at +4, 3 at +6 ticks, {dmg} to each unit as it reaches them.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"wavefront", "Wavefront", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"wavefront",
			 "effect": "A ring spreads from the tile: 1 out at +2, 2 at +4, 3 at +6 ticks, {dmg} to each unit it passes over.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"closing_fault", "Closing Fault", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d6", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"closing", "tremor_dice2": "3d6",
			 "effect": "A ring 4 from the tile closes in, a step a tick from +2: {dmg} on each ring, and the centre is hit hardest at +6.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"], "tremor_dice2": ["3d6", "3d8", "3d10"]}, "tier_text": ["1d6 / centre 3d6", "1d8 / 3d8", "1d10 / 3d10"]}],
		[&"resonance_trap", "Resonance Trap", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "tremor_kind": &"resonance",
			 "effect": "Three 1x3 columns 2 tiles apart, from the tile on away from you, at +3, +6 and +9 ticks: {dmg} each.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"creeping_fault", "Creeping Fault", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"creep", "tremor_n": 3,
			 "effect": "A crack grows from the tile 1 tile every 2 ticks, bending toward the nearest unit: {dmg} to the unit on each new tile.",
			 "tiers": {"tremor_n": [3, 4, 5]}, "tier_text": ["3 tiles", "4 tiles", "5 tiles"]}],
		[&"collision_waves", "Collision Waves", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "3d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"collision",
			 "effect": "Two waves meet on the tile at +2 ticks and erupt: {dmg} to every unit within 1.",
			 "tiers": {"damage_dice": ["3d8", "3d10", "3d12"]}, "tier_text": ["3d8", "3d10", "3d12"]}],
		[&"tremor_pulse", "Tremor Pulse", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 0, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"tremor", "channel_ticks": 20, "channel_shape": &"tremor2", "tremor": true,
			 "effect": "Channel your tremor on the tiles within 2 of you, moving with you: each Pulse, 1d4 and 1 Fracture to each enemy on it. Your Bound skills work from it.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"excavation", "Excavation", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "", 3, 6, 0, 0, 4, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"excavation",
			 "effect": "A tunnel from your tile to a free tile in range, past walls and cliffs, for 20 ticks. A unit of your side stepping on one end comes out at the other.",
			 "tiers": {"range_tiles": [6, 8, 10]}, "tier_text": ["Within 6", "Within 8", "Within 10"]}],
		[&"shaft", "Shaft", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "", 3, 2, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"shaft", "channel_ticks": 20,
			 "effect": "A short tunnel from your tile to a tile of another height within 2.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"skew", "Skew", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"skew", "tremor_n": 1,
			 "effect": "Bound. Every charge and wave landing on your tremor shifts toward the side you aim at.",
			 "tiers": {"tremor_n": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"cut_short", "Cut Short", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 12, 0, 0, 4, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"cut_short", "tremor_share": 0.5,
			 "effect": "Bound. Every charge and wave landing on your tremor lands now, weaker.",
			 "tiers": {"tremor_share": [0.5, 0.6, 0.75]}, "tier_text": ["Half", "60%", "75%"]}],
		[&"late_bell", "Late Bell", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "", 3, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "tremor_kind": &"late_bell", "tremor_n": 3,
			 "effect": "Bound. Every charge and wave landing in a 3x3 of your tremor lands later.",
			 "tiers": {"tremor_n": [3, 4, 5]}, "tier_text": ["3 ticks", "4 ticks", "5 ticks"]}],
		[&"echo_quake", "Echo Quake", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 0, 0, 0, 4, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "tremor_kind": &"echo", "tremor_share": 0.5,
			 "effect": "Your last tick sequence's tiles are hit again 6 ticks later, allies too.",
			 "tiers": {"tremor_share": [0.5, 0.75, 1.0]}, "tier_text": ["Half", "75%", "Full"]}],
		[&"grab", "Grab", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "instant": true, "retaliates": &"wave_grab", "tremor_n": 1,
			 "effect": "[Instant] When your wave hits an enemy, pull it toward you.",
			 "tiers": {"tremor_n": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"pillar", "Pillar", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "instant": true, "retaliates": &"wave_pillar", "tremor_n": 20,
			 "effect": "[Instant] When your wave hits an enemy, a stone rises on the tile behind it.",
			 "tiers": {"tremor_n": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"calcify", "Calcify", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "instant": true, "retaliates": &"wave_calcify",
			 "effect": "[Instant] When your wave hits an enemy with Fracture, spend 1: it is Rooted (can't walk) through its next turn.",
			 "tiers": {"damage_dice": ["", "1d4", "1d6"]}, "tier_text": ["Rooted", "Rooted and 1d4", "Rooted and 1d6"]}],
		[&"settle_down", "Settle Down", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "tremor_kind": &"settle", "tremor_n": 2,
			 "effect": "An ally loses Fracture.",
			 "tiers": {"tremor_n": [2, 3, 5]}, "tier_text": ["2 Fracture", "3 Fracture", "All"]}],
		[&"hourglass_armor", "Hourglass Armor", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 4, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "status": &"hourglass", "turns": 2, "tremor_n": 10,
			 "effect": "Until its next turn, an ally's next big physical hit is split in three and lands over 6 ticks.",
			 "tiers": {"tremor_n": [10, 8, 6]}, "tier_text": ["Hits of 10 or more", "8 or more", "6 or more"]}],
	]

static var _cache: Array[SkillDef] = []

static func all() -> Array[SkillDef]:
	if _cache.is_empty():
		for r: Array in _rows():
			_cache.append(_build(r))
	return _cache

## Old ids kept working for saves and unit data: Leaping Strike became Lunge (2026-11-07). Iron Rebuke was cut, so by_id gives null.
const RENAMED := {&"leaping_strike": &"lunge"}
## Cut by the owner on 2026-11-11 (the Sentinel, Assassin, Skirmisher, Deadeye, Pathfinder, Thunderer, Windwalker, Tidecaller, Frostbinder, Firebrand, Pyromancer, Mender and Thornweaver backlogs, and the Tremor rework): by_id gives null, so saves and unit data drop them.
const CUT: Array[StringName] = [&"shove", &"anchor_smash", &"stagger", &"punish", &"take_the_place", &"iron_rebuke", &"backstab", &"death_mark", &"skirmish_cut", &"sidearm_shot", &"opening_slash",
		&"aimed_shot", &"headshot", &"pin_shot", &"snare_shot", &"briar_trap", &"oil_flask", &"static_field", &"gale_lance", &"drench", &"water_ward", &"glacial_spike", &"ice_shard", &"flame_arc", &"pyre_burst", &"mend", &"cleanse", &"thorn_lash", &"vine_snare", &"thorn_flick", &"stone_skin", &"seismic_jolt", &"rending_quake", &"ground_snap", &"fissure", &"quake_zone", &"edge_collapse", &"fault_line", &"epicenter", &"aftershock", &"grind", &"caster_hunter", &"barrier_breaker", &"disrupt", &"groundbreaker", &"upend", &"burrow", &"seismic_lag", &"shared_tremor", &"shatter_focus", &"faultfinder", &"stone_fist", &"mudslide", &"stone_pillar", &"overhang", &"spike_up", &"stone_step", &"shield_slab", &"collapse", &"earthen_lift", &"rift"]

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
	s.push_bumps = not bool(extras.get("no_bump", false))
	s.around_self = bool(extras.get("around_self", false))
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
	s.weapon_dice = bool(extras.get("weapon_dice", false))
	s.die_steps = int(extras.get("die_steps", 0))
	s.leap_bonus = int(extras.get("leap_bonus", 0))
	s.armor_from_damage = int(extras.get("armor_from_damage", 0))
	s.restore_armor_dice = String(extras.get("restore_armor_dice", ""))
	s.includes_self = bool(extras.get("includes_self", false))
	s.roots_user = bool(extras.get("roots", false))
	s.guard = extras.get("guard", &"")
	s.guard_amount = int(extras.get("guard_amount", 0))
	s.retaliates = extras.get("retaliates", &"")
	s.still_bonus = float(extras.get("still_bonus", 0.0))
	s.extra_allies = int(extras.get("extra_allies", 0))
	s.moves_user = extras.get("moves_user", &"")
	s.aims_tile = bool(extras.get("aims_tile", false))
	s.channel_ticks = int(extras.get("channel_ticks", 0))
	s.leap_reach = int(extras.get("leap_reach", 0))
	s.returns = bool(extras.get("returns", false))
	s.exploit = bool(extras.get("exploit", false))
	s.seam_max = float(extras.get("seam_max", 0.0))
	s.isolate_tiles = int(extras.get("isolate_tiles", 0))
	s.pivots = bool(extras.get("pivots", false))
	s.tempo = extras.get("tempo", &"")
	s.grants_walk = int(extras.get("grants_walk", 0))
	s.damage_scale = float(extras.get("damage_scale", 1.0))
	s.adds_shred = int(extras.get("adds_shred", 0))
	s.enemies_only = bool(extras.get("enemies_only", false))
	s.ricochet = float(extras.get("ricochet", 0.0))
	s.stride_adv = int(extras.get("stride_adv", 0))
	s.stride_bonus_max = int(extras.get("stride_bonus_max", 0))
	s.stride_needed = int(extras.get("stride_needed", 0))
	s.spread_refund = bool(extras.get("spread_refund", false))
	s.spread_needed = int(extras.get("spread_needed", 0))
	s.hurries = int(extras.get("hurries", 0))
	s.beat_turns = int(extras.get("beat_turns", 1))
	s.scatter = bool(extras.get("scatter", false))
	s.sightline = bool(extras.get("sightline", false))
	s.line_share = float(extras.get("line_share", 0.5))
	s.quarry_max = int(extras.get("quarry_max", 0))
	s.shots = int(extras.get("shots", 1))
	s.armor_only = bool(extras.get("armor_only", false))
	s.delays_charge = int(extras.get("delays_charge", 0))
	s.planted_range = int(extras.get("planted_range", 0))
	s.spotter_bonus = int(extras.get("spotter_bonus", 0))
	s.drive_tiles = int(extras.get("drive_tiles", 0))
	s.around_ally = bool(extras.get("around_ally", false))
	s.hound_tiles = int(extras.get("hound_tiles", 0))
	s.lightning = s.archetype == &"thunderer" or s.skill_id == &"spark"
	s.arc_jumps = int(extras.get("arc_jumps", 0))
	s.crowd_steps_max = int(extras.get("crowd_steps_max", 0))
	s.bridges = bool(extras.get("bridges", false))
	s.hollow = bool(extras.get("hollow", false))
	s.fracture_bonus_max = int(extras.get("fracture_bonus_max", 0))
	s.band_width = int(extras.get("band_width", 0))
	s.pool_except_target = bool(extras.get("pool_except_target", false))
	s.smoke_pool = bool(extras.get("smoke_pool", false))
	s.discharges = bool(extras.get("discharges", false))
	s.board_object = extras.get("board_object", &"")
	s.object_dice = String(extras.get("object_dice", ""))
	s.object_ticks = int(extras.get("object_ticks", 0))
	s.arcing_share = float(extras.get("arcing_share", 0.0))
	s.insulates = bool(extras.get("insulates", false))
	s.wind = extras.get("wind", &"")
	s.wind_tiles = int(extras.get("wind_tiles", 0))
	s.aim_direction = bool(extras.get("aim_direction", false))
	s.enemy_energy_extra = bool(extras.get("enemy_energy_extra", false))
	s.square = bool(extras.get("square", false))
	s.hits_armor = bool(extras.get("hits_armor", false))
	s.wall_width = int(extras.get("wall_width", 0))
	s.defensive = bool(extras.get("defensive", false))
	s.drifts = bool(extras.get("drifts", false))
	s.bound = bool(extras.get("bound", false))
	s.needs_in_water = bool(extras.get("needs_in_water", false))
	s.channel_shape = extras.get("channel_shape", &"")
	s.tentacle = int(extras.get("tentacle", 0))
	s.water_allies = bool(extras.get("water_allies", false))
	s.restore_barrier_dice = String(extras.get("restore_barrier_dice", ""))
	s.rinse = int(extras.get("rinse", 0))
	s.aim_two = bool(extras.get("aim_two", false))
	s.needs_on_ice = bool(extras.get("needs_on_ice", false))
	s.aim_own_ice = bool(extras.get("aim_own_ice", false))
	s.needs_wet = bool(extras.get("needs_wet", false))
	s.consumes_wet_steps = int(extras.get("consumes_wet_steps", 0))
	s.reads_still = bool(extras.get("reads_still", false))
	s.frostbite_steps = int(extras.get("frostbite_steps", 0))
	s.shatters = bool(extras.get("shatters", false))
	s.glazes = bool(extras.get("glazes", false))
	s.radiant = s.archetype == &"firebrand" and s.personal_to == ""
	s.beam_line = int(extras.get("beam_line", 0))
	s.flare = bool(extras.get("flare", false))
	s.facing_only = bool(extras.get("facing_only", false))
	s.facing_steps = int(extras.get("facing_steps", 0))
	s.needs_facing = bool(extras.get("needs_facing", false))
	s.dazzles = bool(extras.get("dazzles", false))
	s.dispels = bool(extras.get("dispels", false))
	s.fire = s.archetype == &"pyromancer"
	s.aim_own_fire = bool(extras.get("aim_own_fire", false))
	s.combusts = bool(extras.get("combusts", false))
	s.flashover = bool(extras.get("flashover", false))
	s.detonates = bool(extras.get("detonates", false))
	s.lights_area = bool(extras.get("lights_area", false))
	s.burns_out = bool(extras.get("burns_out", false))
	s.contagion = bool(extras.get("contagion", false))
	s.spreads = bool(extras.get("spreads", false))
	s.grove_allies = bool(extras.get("grove_allies", false))
	s.needs_in_grove = bool(extras.get("needs_in_grove", false))
	s.triage = bool(extras.get("triage", false))
	s.heal_jumps = int(extras.get("heal_jumps", 0))
	s.graft = int(extras.get("graft", 0))
	s.purges = int(extras.get("purges", 0))
	s.absorbs = int(extras.get("absorbs", 0))
	s.rescues = bool(extras.get("rescues", false))
	s.extends_buffs = int(extras.get("extends_buffs", 0))
	s.buff_amount = int(extras.get("buff_amount", 0))
	s.buff_dice = String(extras.get("buff_dice", ""))
	s.uses_per_battle = int(extras.get("uses_per_battle", 0))
	s.hedge = bool(extras.get("hedge", false))
	s.aim_own_brambles = bool(extras.get("aim_own_brambles", false))
	s.pulls_to_brambles = int(extras.get("pulls_to_brambles", 0))
	s.pull_together = int(extras.get("pull_together", 0))
	s.creeps = int(extras.get("creeps", 0))
	s.harvest = bool(extras.get("harvest", false))
	s.untangles = bool(extras.get("untangles", false))
	s.delays_turn = int(extras.get("delays_turn", 0))
	s.needs_restrained = bool(extras.get("needs_restrained", false))
	s.restrained_steps = int(extras.get("restrained_steps", 0))
	s.shreds_armor = bool(extras.get("shreds_armor", false))
	s.aim_own_stone = bool(extras.get("aim_own_stone", false))
	s.stone_min = int(extras.get("stone_min", 0))
	s.stone_max = int(extras.get("stone_max", 0))
	s.tremor = bool(extras.get("tremor", false))
	s.tremor_kind = extras.get("tremor_kind", &"")
	s.tremor_n = int(extras.get("tremor_n", 0))
	s.tremor_share = float(extras.get("tremor_share", 0.0))
	s.tremor_dice2 = String(extras.get("tremor_dice2", ""))
	s.needs_on_rubble = bool(extras.get("needs_on_rubble", false))
	s.fracture_physical = s.discipline == &"tremor"   # Tremor: physical damage that builds Fracture
	for key: String in s.tier_values.keys():   # again: these fields were set after the first pass
		s.set(key, s.tier_values[key][0])
	s.needs_stacks = int(extras.get("needs", 0))
	s.spends_needed_stacks = bool(extras.get("spends_needed", false))
	return s
