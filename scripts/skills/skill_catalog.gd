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
			{"weapons": MELEE, "weapon_rider": true, "effect": "Strikes an enemy up to 3 tiles away for {dmg}. Builds Armor Shred. A Restrained I target takes 25% more. Your weapon adds: Sword 1 more Armor Shred; Spear half to the unit behind; Axe half to one enemy beside; Mace Exposed I for 1 turn.",
			 "vs": &"restrained", "vs_mult": 1.25}],
		[&"shockwave_slam", "Shockwave Slam", &"warrior", &"vanguard", 2, SAVE, STR, DEX, P, "2d6", 3, 2, 1, 0, 3, 2.0,
			{"energy": 2, "weapons": MELEE, "mem": 2, "effect": "Deals {dmg} to every unit within 1 tile, allies too. Enemies that fail spend all Shred: Restrained I, or Slow II at 3+.",
			 "stacks": [[1, &"restrained"], [3, &"movement_cripple"]],
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"pounce", "Pounce", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "1d8", 4, 1, 0, 0, 3, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "leaps": true,
			 "effect": "Leaps to a free tile next to an enemy up to Move - 1 tiles away, over units and gaps, with no opportunity attacks, then strikes for {dmg}. Builds Armor Shred."}],
		[&"break_open", "Break Open", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "1d4", 3, 1, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "weapon_rider": true, "effect": "Cracks the guard for {dmg}. Spends every Armor Shred on the target: 1-2 for Vulnerable I, 3-4 for Slow II, 5 for Stunned III. Your weapon adds: Sword 1 more Armor Shred; Spear half to the unit behind; Axe half to one enemy beside; Mace Exposed I for 1 turn.",
			 "stacks": [[1, &"vulnerable_1"], [3, &"movement_cripple"], [5, &"stun"]]}],
		[&"haymaker", "Haymaker", &"warrior", &"vanguard", 2, ATK, STR, DEX, P, "2d6", 4, 1, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "accuracy": 60, "weapon_rider": true, "effect": "A huge swing for {dmg}. Your weapon adds: Sword 1 more Armor Shred; Spear half to the unit behind; Axe half to one enemy beside; Mace Exposed I for 1 turn."}],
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
			 "armor_buff": 4, "effect": "You and each ally next to you gain Armor Up for 2 turns. You can't walk this turn.",
			 "tiers": {"armor_buff": [4, 5, 6]}, "tier_text": ["+4 Armor", "+5 Armor", "+6 Armor"]}],
		[&"shore_up", "Shore Up", &"warrior", &"sentinel", 2, AUTO, CON, DEX, P, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": MELEE, "mem": 2, "heals": true, "roots": true, "armor_buff": 5, "buff_turns": 3,
			 "effect": "An ally within 4 tiles gains +5 Armor for 3 turns. You can't walk this turn.",
			 "tiers": {"extra_allies": [0, 1, 2]}, "tier_text": ["1 ally", "Also the ally in range with the least Armor", "Also the 2 with the least"]}],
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
			{"weapons": MELEE, "mem": 2, "weapon_dice": true, "armor_from_damage": 3,
			 "effect": "Strikes with your weapon for {dmg}. You gain Armor Up equal to half the damage dealt, for 2 turns.",
			 "tiers": {"armor_from_damage": [3, 4, 5]}, "tier_text": ["At most +3", "At most +4", "At most +5"]}],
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
			 "effect": "Strikes for {dmg}, +5% for each Armor point the target is below its own.",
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
		# The owner's additions of 2026-11-15 (docs/decisions/combat/2026-11-15-ranger-additions.md). Returning Bolt replaces Bullseye Line.
		[&"returning_bolt", "Returning Bolt", &"ranger", &"deadeye", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 0, "weapons": SHOTS, "mem": 3, "weapon_dice": true, "ranger_kind": &"returning", "ranger_share": 0.5,
			 "effect": "Down a line to your maximum range: the first unit takes {dmg}. The bolt flies on and comes back along the line: every unit on it, the first too, takes a share. Allies too.",
			 "tiers": {"ranger_share": [0.5, 0.6, 0.7]}, "tier_text": ["50% back", "60% back", "70% back"]}],
		[&"barrage_stance", "Barrage Stance", &"ranger", &"deadeye", 2, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "aims_tile": true, "ranger_kind": &"barrage", "ranger_n": 4,
			 "effect": "Barrage until you walk: your shots hit up to 4 enemies in the 3-wide lane in front of you, nearest first, each for 50% weapon dice. They can't hit outside it.",
			 "tiers": {"ranger_n": [4, 5, 6]}, "tier_text": ["4 enemies", "5 enemies", "6 enemies"]}],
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
			{"weapons": SHOTS, "mem": 2, "weapon_dice": true, "status": &"dented_1", "turns": 2,
			 "effect": "A heavy shot for {dmg}. A hit leaves the target Dented I: -4 Armor for 2 turns.",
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
		# The owner's additions of 2026-11-15 (docs/decisions/combat/2026-11-15-ranger-additions.md)
		[&"boomerang_shot", "Boomerang Shot", &"ranger", &"pathfinder", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 0, "weapons": BOWS, "mem": 2, "weapon_dice": true, "die_steps": -1, "ranger_kind": &"boomerang",
			 "effect": "Shoots for {dmg}. The shot rebounds to a tile between you. Walk onto it before your turn ends to Catch it: the AP and Energy come back, and the cooldown resets.",
			 "tiers": {"die_steps": [-1, 0, 1]}, "tier_text": ["Weapon dice, one step down", "Weapon dice", "One step up"]}],
		[&"prey_circuit", "Prey Circuit", &"ranger", &"pathfinder", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 4, 2.0,
			{"energy": 2, "weapons": SHOTS, "mem": 3, "weapon_dice": true, "die_steps": 2, "ranger_kind": &"prey", "ranger_dice": "1d4",
			 "effect": "Mark a Prey; channel 9 ticks in its range. Every 3, a stray arrow hits the nearest other enemy within 3 of it for 1d4. Use again: a dash tile within 5 in a line. At the end, dash there, shoving passed enemies 1 tile aside (the first is the new Prey), and shoot the Prey for {dmg}.",
			 "tiers": {"ranger_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["Strays 1d4", "Strays 1d6", "Strays 1d8"]}],
		[&"barbed_tether", "Barbed Tether", &"ranger", &"pathfinder", 2, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "weapon_dice": true, "die_steps": -1, "ranger_kind": &"barbed", "ranger_n": 3,
			 "effect": "Shoots the first enemy in a line for {dmg}, then darts to a free tile 2 from it with no opportunity attacks. It is Barbed for 12 ticks: each of your hits on it builds 1 more Armor Shred, up to 3.",
			 "tiers": {"ranger_n": [3, 4, 5]}, "tier_text": ["Up to 3", "Up to 4", "Up to 5"]}],
		[&"running_fire", "Running Fire", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d6", 4, 0, 0, 0, 2, 2.0,
			{"energy": 1, "weapons": BOWS, "mem": 1, "weapon_dice": true, "damage_scale": 0.5, "ranger_kind": &"running", "ranger_n": 2,
			 "aims_tile": true, "aim_direction": true,
			 "effect": "Click where you run, up to 2 tiles in a line, then the way to shoot. After each tile a shot flies down that line at the first enemy in it, for {dmg}. You shoot the line, not an enemy.",
			 "tiers": {"ranger_n": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"momentum", "Momentum", &"ranger", &"pathfinder", 1, AUTO, DEX, DEX, P, "", 0, 0, 0, 0, 3, 1.0,
			{"energy": 1, "weapons": SHOTS, "mem": 1, "aims_tile": true, "ranger_kind": &"momentum", "ranger_n": 2,
			 "effect": "Until your turn ends, each skill that hits an enemy gives you +1 Move on your next turn, for up to 2 hits.",
			 "tiers": {"ranger_n": [2, 3, 4]}, "tier_text": ["Up to +2", "Up to +3", "Up to +4"]}],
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
		# --- Tempest / Windwalker (INT). Reworked by the owner on 2026-11-14 into storms and Bound skills: docs/backlog/windwalker_skills.md,
		# docs/decisions/combat/2026-11-14-windwalker-rework.md. Storms live in Battle.board_objects (kind &"storm"); Bound skills aim at one.
		[&"nudge", "Nudge", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 3, 0, 0, 1, 1.0,
			{"energy": 0, "mem": 1, "aims_tile": true, "wind": &"nudge", "wind_tiles": 1, "aim_direction": true, "enemy_energy_extra": true,
			 "effect": "Move a unit in the direction you pick. Moving an enemy costs 1 more Energy.",
			 "tiers": {"wind_tiles": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"gale_haul", "Gale Haul", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"haul",
			 "effect": "Pull an ally to a free tile beside you, over units and ground.",
			 "tiers": {"range_tiles": [6, 8, 10]}, "tier_text": ["Within 6", "Within 8", "Within 10"]}],
		[&"whirl", "Whirl", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"whirl", "wind_tiles": 1,
			 "effect": "Every unit next to a tile steps around it clockwise; their facings turn with them.",
			 "tiers": {"wind_tiles": [1, 2, 3]}, "tier_text": ["One place", "Two places", "Three places"]}],
		[&"hurricane", "Hurricane", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "1d4", 0, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm": &"hurricane",
			 "effect": "Plant a storm for 12 ticks. Every 4 ticks it grows a ring (up to 2) and hits every unit inside for {dmg}, allies too.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"tornado", "Tornado", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "1d6", 0, 4, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm": &"tornado", "aim_direction": true,
			 "effect": "Plant a 5-tile tornado and pick its way. Every 4 ticks, 4 times, it steps on and hits every unit it moves over for {dmg}, allies too.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"convergence", "Convergence", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm": &"convergence", "storm_n": 3,
			 "effect": "Two lines of wind leave you at +30 and -30 degrees and meet on the tile after 3 ticks: every unit within 1 is pushed away.",
			 "tiers": {"storm_n": [3, 4, 5]}, "tier_text": ["3 tiles", "4 tiles", "5 tiles"]}],
		[&"rolling_gust", "Rolling Gust", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "1d6", 0, 6, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "storm": &"gust", "storm_n": 6,
			 "effect": "A gust leaves you the way you aim, 1 tile each Pulse for 6 tiles. Each unit it meets takes {dmg} once and is nudged 1 tile on.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"fan_gale", "Fan Gale", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "1d4", 0, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm": &"fan", "storm_n": 4,
			 "effect": "Three gusts leave you at -45, 0 and +45 degrees, 1 tile each Pulse for 4 tiles. Each unit a gust meets takes {dmg} once.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"orbit_guard", "Orbit Guard", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "1d6", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "storm": &"orbit_guard", "storm_n": 3,
			 "effect": "A gust circles you 1 tile away, a step each Pulse for 3 Pulses, moving with you. It hits every unit it steps onto for {dmg}, allies too.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"gust_front", "Gust Front", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 1, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm": &"front", "storm_n": 3,
			 "effect": "A 5-tile line of wind beside you sweeps on 1 tile each Pulse, pushing everyone it passes 1 tile, allies too.",
			 "tiers": {"storm_n": [3, 4, 5]}, "tier_text": ["3 Pulses", "4 Pulses", "5 Pulses"]}],
		[&"return_gust", "Return Gust", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 3, 1.0,
			{"instant": true, "energy": 1, "mem": 2, "retaliates": &"return_gust", "storm_share": 0.5,
			 "effect": "[Reaction] When an enemy ranged attack targets you, you take none of it and the attacker takes a share.",
			 "tiers": {"storm_share": [0.5, 0.75, 1.0]}, "tier_text": ["Half", "Three quarters", "All of it"]}],
		[&"wind_wall", "Wind Wall", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "storm_mod": &"screen", "storm_n": 20,
			 "effect": "[Bound] Aim at a moving storm: it stands up into a 3-tile wall across its way, where it is. Ranged attacks through the wall have Disadvantage, both ways; units walk through it freely.",
			 "tiers": {"storm_n": [20, 30, 40]}, "tier_text": ["Wall for 20 ticks", "30 ticks", "40 ticks"]}],
		[&"drift_bank", "Drift Bank", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "storm_mod": &"drift", "storm_n": 20,
			 "effect": "[Bound] Aim at a moving storm: it bursts into smoke on its tile and the 8 around it, and is gone.",
			 "tiers": {"storm_n": [20, 30, 40]}, "tier_text": ["Smoke for 20 ticks", "30 ticks", "40 ticks"]}],
		[&"clear_the_air", "Clear the Air", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "storm_mod": &"clear", "storm_n": 2,
			 "effect": "[Bound] Aim at a moving storm: it blows out, stripping smoke, Concealed, Lurking, Rubble and Worked Ground from every tile within 2 of it.",
			 "tiers": {"storm_n": [2, 3, 4]}, "tier_text": ["Within 2", "Within 3", "Within 4"]}],
		[&"cage", "Cage", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm_mod": &"cage", "storm_n": 2,
			 "effect": "[Bound] Aim at a moving storm: it closes into a cage on the unit on or beside it, which can't walk while it lasts.",
			 "tiers": {"storm_n": [2, 3, 4]}, "tier_text": ["2 Pulses", "3 Pulses", "4 Pulses"]}],
		[&"counterspin", "Counterspin", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "aims_tile": true, "storm_mod": &"counterspin", "storm_n": 0,
			 "effect": "[Bound, Instant] Reverse a storm's turn: its pulls push, its pushes pull, and its circles turn the other way.",
			 "tiers": {"storm_n": [0, 1, 2]}, "tier_text": ["Same tiles", "+1 tile", "+2 tiles"]}],
		[&"anchor", "Anchor", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm_mod": &"anchor", "storm_n": 2,
			 "effect": "[Bound] Aim at a storm: it stops dealing damage, and every unit it hits is Rooted instead.",
			 "tiers": {"storm_n": [2, 3, 4]}, "tier_text": ["Through its next turn", "Its next 2", "Its next 3"]}],
		[&"surf", "Surf", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm_mod": &"surf", "storm_n": 1,
			 "effect": "[Bound] An ally next to a moving storm: it becomes a wave that carries the ally up to 4 tiles along its way at once, then the ally makes a free attack, +damage for each tile ridden.",
			 "tiers": {"storm_n": [1, 2, 3]}, "tier_text": ["+1 a tile", "+2 a tile", "+3 a tile"]}],
		[&"orbit", "Orbit", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "storm_mod": &"orbit", "storm_n": 3,
			 "effect": "[Bound] Aim at a Tornado: it stops going straight and circles the nearest Hurricane within reach.",
			 "tiers": {"storm_n": [3, 4, 5]}, "tier_text": ["Hurricane within 3", "Within 4", "Within 5"]}],
		[&"hold", "Hold", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 6, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "aims_tile": true, "storm_mod": &"hold", "storm_n": 2,
			 "effect": "[Bound, Instant] A moving storm stills into dead air on its tile and the 8 around it: units there can't be pushed or pulled, and ranged attacks out of it have Disadvantage.",
			 "tiers": {"storm_n": [2, 3, 4]}, "tier_text": ["2 Pulses", "3 Pulses", "4 Pulses"]}],
		[&"veer", "Veer", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "aims_tile": true, "storm_mod": &"veer", "aim_direction": true,
			 "effect": "[Bound, Instant] Turn a moving storm to the way you pick.",
			 "tiers": {"range_tiles": [4, 6, 8]}, "tier_text": ["Within 4", "Within 6", "Within 8"]}],
		[&"tailwind", "Tailwind", &"tempest", &"windwalker", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "wind": &"tailwind", "wind_tiles": 2,
			 "effect": "An ally gets more Move on its next turn only.",
			 "tiers": {"wind_tiles": [2, 3, 4]}, "tier_text": ["+2 Move", "+3 Move", "+4 Move"]}],
		[&"headwind", "Headwind", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 5, 1, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"headwind",
			 "effect": "Enemies near a tile get -2 range on their ranged attacks until the end of their next turn.",
			 "tiers": {"area_radius": [1, 2, 3]}, "tier_text": ["Radius 1", "Radius 2", "Radius 3"]}],
		[&"wind_glide", "Glide", &"tempest", &"windwalker", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "wind": &"glide", "wind_tiles": 4,
			 "effect": "An ally is Airborne until its next turn ends: that turn it walks up to its tiles over units and ground, and melee can't hit it.",
			 "tiers": {"wind_tiles": [4, 5, 6]}, "tier_text": ["Up to 4 tiles", "Up to 5", "Up to 6"]}],
		# --- Tempest / Thunderer (INT). Reworked 2026-11-15: docs/backlog/thunderer_skills.md, "Rework" ---
		# Long range
		[&"far_bolt", "Far Bolt", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d8", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "far_max": 3,
			 "effect": "{dmg}, +1 for each tile past 2 the bolt travels, at most +3.",
			 "tiers": {"far_max": [3, 4, 6]}, "tier_text": ["At most +3", "At most +4", "At most +6"]}],
		[&"storm_cell", "Storm Cell", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 7, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "board_object": &"cell", "object_dice": "1d6", "object_ticks": 30,
			 "effect": "Mark a unit's tile and channel 30 ticks. Each Pulse a bolt falls on the unit nearest the mark within 2 of it, allies too.",
			 "tiers": {"object_ticks": [30, 40, 50]}, "tier_text": ["30 ticks", "40 ticks", "50 ticks"]}],
		[&"carom", "Carom", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "carom_tiles": 8, "carom_bounces": 2,
			 "effect": "A line in any of 8 directions that bounces off walls and the map edge, up to 2 bounces and 8 tiles: {dmg} once to every unit on the way, allies too.",
			 "tiers": {"carom_tiles": [8, 10, 12]}, "tier_text": ["8 tiles", "10 tiles", "12 tiles"]}],
		# Path
		[&"trident", "Trident", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "2d6", 3, 18, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "path_leg": 3, "path_first": true,
			 "effect": "Draw a path of 3 straight legs, up to 3 tiles each. The first unit it meets takes {dmg}.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"winding_bolt", "Winding Bolt", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 30, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "path_leg": 3,
			 "effect": "Draw a path of 3 straight legs, up to 3 tiles each, in any of 8 directions. Every unit on it takes {dmg} once, allies too.",
			 "tiers": {"path_leg": [3, 4, 5]}, "tier_text": ["Legs of 3", "Legs of 4", "Legs of 5"]}],
		# Fork / Area
		[&"forked_lightning", "Forked Lightning", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "fork_depth": 2,
			 "effect": "{dmg} to the target. It forks into a fan behind it, away from you, 1 wider each side a row, at most 5 wide: {dmg} to each unit in it, allies too.",
			 "tiers": {"fork_depth": [2, 3, 4]}, "tier_text": ["2 rows", "3 rows", "4 rows"]}],
		[&"eyewall", "Eyewall", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "2d6", 3, 5, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "hollow": true,
			 "effect": "{dmg} to every unit within 1 of a tile, but not on it.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		# Chain
		[&"arc_jump", "Arc Jump", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "arc_jumps": 3,
			 "effect": "A bolt for {dmg} that jumps to the nearest other unit within 2, again and again, each for half. Allies count.",
			 "tiers": {"arc_jumps": [3, 4, 5]}, "tier_text": ["3 jumps", "4 jumps", "5 jumps"]}],
		[&"bridge", "Bridge", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "2d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bridges": true,
			 "effect": "{dmg} to the target, its nearest fellow within 4, and every unit on the line between, allies too.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"crescendo", "Crescendo", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d4", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "arc_jumps": 3, "crescendo": true,
			 "effect": "A bolt for {dmg} that jumps to the nearest other unit within 2, again and again, each jump one die step up. Allies count.",
			 "tiers": {"arc_jumps": [3, 4, 5]}, "tier_text": ["3 jumps", "4 jumps", "5 jumps"]}],
		[&"live_wire", "Live Wire", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "board_object": &"wire", "object_dice": "1d4", "object_ticks": 30, "wire_end": "2d6",
			 "effect": "Wire an enemy and channel 30 ticks. Each Pulse the wire grows a link to the nearest unwired unit within 2 of the last, allies too, and every linked unit takes 1d4. It snaps past 6 tiles from you. When the channel ends, the last link takes 2d6; if that lands, this cooldown is 1 turn shorter.",
			 "tiers": {"object_ticks": [30, 40, 50]}, "tier_text": ["30 ticks", "40 ticks", "50 ticks"]}],
		# Bounce
		[&"rebound", "Rebound", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aim_direction": true, "aim_two": true, "rebound_share": 1.5,
			 "effect": "A bolt at any unit, ally too, for {dmg}. Click its exit beside it: left, right or straight on. It flies 3 tiles and hits the first unit for 150% of the roll, allies too, never you.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"thunder_orb", "Thunder Orb", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "1d4", 3, 5, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "board_object": &"orb", "object_dice": "2d6", "object_ticks": 5,
			 "effect": "An orb down a line hits the first unit for {dmg} and blocks the tile before it. After 5 ticks it flies back to you.",
			 "tiers": {"object_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6 on the way back", "2d8", "2d10"]}],
		# Tick
		[&"thunderclap", "Thunderclap", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "2d8", 3, 5, 0, 20, 3, 2.0,
			{"energy": 1, "mem": 2, "locks_on": true, "clap_reach": 2, "clap_burst": "1d6",
			 "effect": "Locks on a unit. 5 ticks later it takes {dmg}, and every other unit within 2 takes half that roll, allies too. A Conductive enemy it struck bursts 5 ticks later for 1d6 to every unit within 1.",
			 "tiers": {"damage_dice": ["2d8", "2d10", "2d12"]}, "tier_text": ["2d8", "2d10", "2d12"]}],
		[&"rolling_thunder", "Rolling Thunder", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 1, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "board_object": &"roll", "object_dice": "1d10", "object_ticks": 3,
			 "effect": "Lands beside you after 3 ticks and rolls on 1 tile each Pulse, hitting whoever stands there, allies too.",
			 "tiers": {"object_ticks": [3, 4, 5]}, "tier_text": ["3 tiles", "4 tiles", "5 tiles"]}],
		# Friendly fire
		[&"picket_line", "Picket Line", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 5, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "aim_direction": true, "aim_two": true, "board_object": &"picket", "object_dice": "1d6", "object_ticks": 20,
			 "effect": "Aim at an ally, then a second ally within 5 of it. For 20 ticks, at the start of each enemy's turn, every unit on the line between them takes 1d6, allies too. The line follows them and snaps past 6 tiles apart.",
			 "tiers": {"object_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"faraday_veil", "Faraday Veil", &"tempest", &"thunderer", 2, AUTO, INT, DEX, M, "", 0, 4, 1, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "insulates": true, "status": &"insulated", "turns": 2,
			 "effect": "Allies near a tile are Insulated through their next turn: lightning passes them by.",
			 "tiers": {"area_radius": [1, 2, 3]}, "tier_text": ["Radius 1", "Radius 2", "Radius 3"]}],
		# Fracture payoff
		[&"lightning_rod", "Lightning Rod", &"tempest", &"thunderer", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "stacks": [[1, &"conductive_1"], [3, &"conductive_2"]],
			 "effect": "{dmg}. Spends every Fracture: Conductive I at 1-2, Conductive II at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"linked_current", "Linked Current", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"linked_1"], [3, &"linked_2"]],
			 "effect": "{dmg}. Spends every Fracture: Linked I at 1-2, II at 3 or more, tied to the nearest other enemy.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"tuning_fork", "Tuning Fork", &"tempest", &"thunderer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"reverb_1"], [3, &"reverb_2"]],
			 "effect": "{dmg}. Spends every Fracture: Reverb I at 1-2, Reverb II at 3 or more.",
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
		# Light attacks: unbound, leave water the caster then holds. Heavy attacks: Bound, tick sequences, enemies only.
		[&"stream_beam", "Stream Beam", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"stream_beam",
			 "effect": "A line of water 5 tiles away from you pierces every enemy on it: {dmg} to the first, a quarter less to each one behind. Leaves water on the line.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"splash", "Splash", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"splash",
			 "effect": "A cupped splash round the tile, open toward you: {dmg} to every enemy on the tile and the 2 beside it and the 2 curled back toward you. The tile in front of it is safe. Leaves water.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"whirlpool", "Whirlpool", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "tremor_kind": &"whirlpool",
			 "effect": "Water twirls round the tile, one tile a tick for 8 ticks: {dmg} to each enemy it passes. The centre is safe. Leaves water on the tile and the 8 round it.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"waterspout", "Waterspout", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "1d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"waterspout",
			 "effect": "Bound. Over a 4x4, 4 tiles picked at random are struck at +2, +4, +6 and +8 ticks: {dmg} to each enemy on them. The other 12 are safe. Leaves water.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"tsunami", "Tsunami", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "1d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"tsunami",
			 "effect": "Bound. A wave 6 wide and 3 deep rolls away from you from the tile, a row every 2 ticks: {dmg} to each enemy it meets once, and it scoops them along with it. Leaves water.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"wave_collision", "Wave Collision", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "1d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"wave_collision",
			 "effect": "Bound. Two waves 7 long and 3 deep close on the tile from either side, scooping every enemy toward the middle, and meet at +8 ticks: {dmg} on the way, half as much again in the middle. Leaves water.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"brine_spit", "Brine Spit", &"torrent", &"tidecaller", 1, SAVE, INT, DEX, M, "1d4", 3, 3, 0, 0, 1, 2.0,
			{"energy": 1, "mem": 1, "bound": true, "adds_shred": 1,
			 "effect": "Bound. {dmg} and 1 Fracture to an enemy within 3 of your water.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"shell_rise", "Shell Rise", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 1, "bound": true, "heals": true, "guard": &"shell", "guard_amount": 4,
			 "effect": "[Instant] Bound. The next ally in your water an enemy attacks gains Barrier Up for 2 turns before the hit.",
			 "tiers": {"guard_amount": [4, 5, 6]}, "tier_text": ["+4 Barrier", "+5 Barrier", "+6 Barrier"]}],
		[&"wellspout", "Wellspout", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "water_allies": true, "barrier_buff": 3,
			 "effect": "Bound. Every ally in your water gains Barrier Up for 2 turns.",
			 "tiers": {"barrier_buff": [3, 4, 5]}, "tier_text": ["+3 Barrier", "+4 Barrier", "+5 Barrier"]}],
		[&"hardwater", "Hardwater", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "needs_in_water": true, "status": &"hardwater", "turns": 2,
			 "effect": "Bound. An ally in your water has Hardwater: its Barrier cuts physical hits when it is higher than its Armor.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"phantom_tide", "Phantom Tide", &"torrent", &"tidecaller", 2, AUTO, INT, DEX, M, "", 0, 12, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "needs_in_water": true, "status": &"phantom", "turns": 2,
			 "effect": "Bound. An ally in your water has Phantom: half the HP it loses stays as grey Phantom Health. If it hurts an enemy on its next turn, that becomes real HP; if it does not, the Phantom is lost.",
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
			 "effect": "Your damage to a Wet I enemy gives your nearest ally that much Barrier Up, at most +6, for 2 turns.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through your next turn", "Through 2 turns", "Through 3 turns"]}],
		# --- Torrent / Frostbinder (INT). The owner's ideas of 2026-11-09, tiered 2026-11-11: docs/backlog/frostbinder_skills.md ---
		[&"flash_freeze", "Flash Freeze", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "consumes_wet_steps": 2,
			 "effect": "{dmg}. A Wet I target loses Wet I and takes it two die steps up.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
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
			{"instant": true, "energy": 1, "mem": 2, "retaliates": &"assist", "shard": &"splash", "shatter_dice": "1d4",
			 "effect": "[Instant] Shard. When an ally hits a Wet I enemy, add a shard for {dmg}. It sticks, and shatters on the enemies next to it.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		# --- The Frostbinder rework of 2026-11-12: shards, Chilled resets, held skills, channels (docs/decisions/combat/2026-11-12-frostbinder-rework.md) ---
		[&"ice_shard", "Ice Shard", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "shard": &"spray", "shatter_dice": "1d4", "frost_n": 3,
			 "effect": "Shard. {dmg} to an enemy; it shatters in all 8 directions, 3 tiles each, 1d4 to the first enemy on each.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"cross_shatter", "Cross Shatter", &"torrent", &"frostbinder", 2, SAVE, INT, DEX, M, "1d8", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "shard": &"cross", "shatter_dice": "1d6",
			 "effect": "Shard. {dmg} to an enemy; shards fly up, down, left and right until a wall or an enemy: 1d6 to it.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"], "shatter_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d8 / 1d6", "1d10 / 1d8", "1d12 / 1d10"]}],
		[&"saltire_shatter", "Saltire Shatter", &"torrent", &"frostbinder", 2, SAVE, INT, DEX, M, "1d8", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "shard": &"saltire", "shatter_dice": "1d6",
			 "effect": "Shard. {dmg} to an enemy; shards fly along the 4 diagonals until a wall or an enemy: 1d6 to it.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"], "shatter_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d8 / 1d6", "1d10 / 1d8", "1d12 / 1d10"]}],
		[&"shard_burst", "Shard Burst", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "1d4", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "frost_kind": &"burst",
			 "effect": "Shard. Detonates every shard stuck in an enemy: {dmg} each to it, and the same to every enemy next to it.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4 each", "1d6 each", "1d8 each"]}],
		[&"hanging_spear", "Hanging Spear", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "1d10", 3, 8, 0, 0, 3, 2.0,
			{"instant": true, "energy": 2, "mem": 2, "frost_kind": &"spear",
			 "effect": "[Held] A spear hangs on a line from you, 3 tiles, +1 every 2 ticks (up to 8). Release: 1 AP, on a 3-Fracture hit, or your turn. {dmg} to each enemy on it.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"hanging_hail", "Hanging Hail", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "instant": true, "frost_kind": &"hail",
			 "effect": "[Held] Hail over an enemy, +1d4 every 2 ticks (up to +4d4). Release: 1 AP, on a 3-Fracture hit, or your turn. {dmg} plus that.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6 +", "1d8 +", "1d10 +"]}],
		[&"sleeper_shard", "Sleeper Shard", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "instant": true, "frost_kind": &"sleeper", "shatter_dice": "1d4",
			 "effect": "[Held] Shard in an enemy, +1d4 every 2 ticks (up to +3d4). Release: 1 AP, on a 3-Fracture hit, or its turn. {dmg} plus that; shatters next to it.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6 +", "1d8 +", "1d10 +"]}],
		[&"winter_heart", "Winter Heart", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "1d6", 3, 5, 0, 0, 3, 2.0,
			{"energy": 2, "mem": 2, "frost_kind": &"heart",
			 "effect": "Channel cold on a tile: 1x1, then 2x2 at +3 ticks, then 3x3 at +6, up to 9 ticks. Every 3 ticks, {dmg} to each enemy in it; Wet I enemies are Chilled.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"ice_stream", "Ice Stream", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 3, 2.0,
			{"energy": 2, "mem": 2, "frost_kind": &"stream",
			 "effect": "Channel a stream from you, 8 tiles the way you aim, up to 12 ticks. Every 4 ticks, {dmg} to every enemy on it; Wet I enemies are Chilled.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"long_icicle", "Long Icicle", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d8", 3, 10, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "shard": &"splash", "shatter_dice": "1d4", "far_tiles": 6,
			 "effect": "Shard. {dmg} to an enemy up to 10 tiles away, one die step up from 6 tiles or more. It shatters on the enemies next to it.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"splitting_shard", "Splitting Shard", &"torrent", &"frostbinder", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "shard": &"split", "shatter_dice": "1d6",
			 "effect": "Shard. {dmg} to an enemy; it splits onto the 4 tiles diagonal to it: 1d6 to each enemy there.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"], "shatter_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d8 / 1d6", "1d10 / 1d8", "1d12 / 1d10"]}],
		[&"pendulum_shard", "Pendulum Shard", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "1d10", 3, 2, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "instant": true, "frost_kind": &"pendulum",
			 "effect": "[Held] A blade hangs 2 tiles from you: a row of 3, +2 wide every 4 ticks (up to 7). Release: 1 AP, on a 3-Fracture hit, or your turn. {dmg} to each enemy in it.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"numbing_tether", "Numbing Tether", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "1d4", 3, 6, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "frost_kind": &"tether",
			 "effect": "Channel a tether to an enemy, up to 12 ticks: {dmg} every 3 ticks, and it chills a Wet I enemy. Breaks past 6 tiles. Its hits can release your held skills.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"spread_the_frost", "Spread the Frost", &"torrent", &"frostbinder", 1, AUTO, INT, DEX, M, "", 0, 5, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "frost_kind": &"spread", "frost_n": 1,
			 "effect": "Spend a Chilled enemy's Chilled: every Wet I enemy next to it is Chilled I.",
			 "tiers": {"frost_n": [1, 2, 3]}, "tier_text": ["Next to it", "Within 2", "Within 3"]}],
		[&"frost_shell", "Frost Shell", &"torrent", &"frostbinder", 2, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "status": &"frost_shell", "turns": 2, "frost_kind": &"shell", "frost_n": 8,
			 "effect": "Encase an ally in a shell with its own HP until its next turn, which it skips: it can't be targeted from range, and it heals 1d4 at the start of every unit's turn.",
			 "tiers": {"frost_n": [8, 12, 16]}, "tier_text": ["8 HP", "12 HP", "16 HP"]}],
		# --- Cinder (INT) ---
		# --- Cinder / Firebrand (INT). The duelist mage, reworked 2026-11-15: docs/backlog/firebrand_skills.md, "Rework" ---
		[&"conjure_aura_orb", "Conjure Aura Orb", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 3, 3, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "duel": &"aura_orb", "duel_dice": "1d4",
			 "effect": "Your Aura Orb on a free tile within 3: 3 HP, it blocks its tile and loses 1 HP every 10 ticks. Each Pulse it flashes the 4 tiles beside it, 1d4 to enemies there. A Firebrand spell through it detonates it: a Nova, 1d8 to every enemy within 1.",
			 "tiers": {"duel_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["Aura 1d4", "Aura 1d6", "Aura 1d8"]}],
		[&"conjure_nova_orb", "Conjure Nova Orb", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "duel": &"nova_orb", "duel_n": 3,
			 "effect": "Your Nova Orb on a free tile within 3: 3 HP, it blocks its tile and loses 1 HP every 10 ticks. Your Sweet Spot spells aimed nearer it than you start from it. A spell through it costs it 1 HP; it never explodes.",
			 "tiers": {"duel_n": [3, 4, 5]}, "tier_text": ["3 HP", "4 HP", "5 HP"]}],
		[&"orb_throw", "Orb Throw", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "aim_direction": true, "aim_two": true, "duel": &"throw",
			 "effect": "Click your orb, then a free tile within 4 of it: the orb flies there and stays. {dmg} to every enemy within 1 of where it lands.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"recall", "Recall", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "duel": &"recall",
			 "effect": "Your orb flies back to you along the line: {dmg} to every enemy on the way. It stops beside you, or is gone if there is no room.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"twin_orbs", "Twin Orbs", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "", 3, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "duel": &"twin", "duel_n": 2,
			 "effect": "A second Nova Orb on a free tile within 2 of yours, until your turn ends: either can be a spell's origin.",
			 "tiers": {"duel_n": [2, 3, 4]}, "tier_text": ["Within 2", "Within 3", "Within 4"]}],
		[&"light_step", "Light Step", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "duel": &"step",
			 "effect": "You and your orb within 4 trade places, with no opportunity attacks.",
			 "tiers": {"range_tiles": [4, 5, 6]}, "tier_text": ["Within 4", "Within 5", "Within 6"]}],
		[&"pincer_spray", "Pincer Spray", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "duel": &"pincer", "sweet": true,
			 "effect": "A V of two 3-tile arms opening ahead: {dmg} to each enemy on it. The two tips are Sweet Spots.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"flame_sweep", "Flame Sweep", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "duel": &"sweep", "sweet": true,
			 "effect": "A fan ahead, 2 rows, 3 then 5 wide: {dmg} to each enemy in it. Row 2 is the Sweet Spot.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"corner_flare", "Corner Flare", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "duel": &"corner", "sweet": true, "aim_direction": true,
			 "effect": "Click the corner 2 tiles ahead, then the side: an L of 4 tiles, {dmg} to each enemy on it. The corner is the Sweet Spot.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"hollow_ring", "Hollow Ring", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "1d4", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "duel": &"ring", "sweet": true,
			 "effect": "A square ring 2 out, corners and all; the inside is empty. {dmg} to each enemy on it, and the whole ring is the Sweet Spot.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"crescent", "Crescent", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "duel": &"crescent", "sweet": true,
			 "effect": "A 5-tile arc 2 away, bowed ahead: {dmg} to each enemy on it. The middle 3 are Sweet Spots.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"catherine_wheel", "Catherine Wheel", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "1d4", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "duel": &"wheel", "sweet": true,
			 "effect": "A 3-tile spoke turns clockwise over 4 Strikes, 45 degrees a Strike, a tick apart: {dmg} to each enemy it sweeps. Its tip is the Sweet Spot.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"boomerang_arc", "Boomerang Arc", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "duel": &"boomerang", "sweet": true,
			 "effect": "A hairpin: Strike 1 goes straight out 3 tiles, Strike 2 comes back on the line to its right, a tick apart: {dmg} to each enemy on them. The far end of each is a Sweet Spot.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"spiral_lick", "Spiral Lick", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "duel": &"spiral", "sweet": true,
			 "effect": "A flame spirals out ahead over 4 Strikes, a tile a tick: {dmg} to an enemy on each. The last tile is the Sweet Spot.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"slow_roast", "Slow Roast", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "2d8", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "duel": &"roast", "sweet": true,
			 "effect": "6 ticks later, the oven: a 3x3 block centred 3 ahead, {dmg} to each enemy in it. Its middle is the Sweet Spot.",
			 "tiers": {"damage_dice": ["2d8", "2d10", "2d12"]}, "tier_text": ["2d8", "2d10", "2d12"]}],
		[&"fanning_flames", "Fanning Flames", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "duel": &"fanning", "sweet": true,
			 "effect": "3 ticks later, a fork from 2 ahead: three 3-tile prongs, straight and both diagonals, {dmg} to each enemy on them. The tips are Sweet Spots.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"crossfire", "Crossfire", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "1d8", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "duel": &"crossfire", "sweet": true,
			 "effect": "3 ticks later, a 4-tile line ahead of you and one from your orb across it, together (either orb, the one nearer your aim): {dmg} to each enemy on them. The tile where they cross is the Sweet Spot.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"closing_nova", "Closing Nova", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "duel": &"closing",
			 "effect": "Detonates your Aura Orb as a Nova ring: at radius 3, then 2, then 1, a Pulse apart, {dmg} to each enemy on it.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"flicker_lines", "Flicker Lines", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 3, 8, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "duel": &"flicker", "duel_dice": "1d4",
			 "effect": "While your Aura Orb lives, its Aura is a line 2 each way through it, across, then along, then across again each Pulse: 1d4 to enemies on it.",
			 "tiers": {"duel_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"wheel_nova", "Wheel Nova", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "1d6", 3, 8, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "duel": &"wheel_nova",
			 "effect": "While your Nova Orb lives, a half-ring 2 round it turns 45 degrees each Pulse: {dmg} to each enemy it sweeps.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"pyre_rush", "Pyre Rush", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d6", 3, 3, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "duel": &"rush", "duel_n": 3,
			 "effect": "Dash up to 3 tiles in a straight line, over units, to a free tile, with no opportunity attacks: {dmg} to each enemy you cross.",
			 "tiers": {"duel_n": [3, 4, 5], "range_tiles": [3, 4, 5]}, "tier_text": ["3 tiles", "4 tiles", "5 tiles"]}],
		[&"flare_hop", "Flare Hop", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "duel": &"hop",
			 "effect": "Leap to a free tile within 3, over units and walls, with no opportunity attacks.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Within 3", "Within 4", "Within 5"]}],
		[&"flame_veil", "Flame Veil", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "barrier_buff": 4, "buff_turns": 2,
			 "effect": "You have +4 Barrier until your next turn.",
			 "tiers": {"barrier_buff": [4, 6, 8]}, "tier_text": ["+4 Barrier", "+6", "+8"]}],
		[&"decoy_orb", "Decoy Orb", &"cinder", &"firebrand", 2, AUTO, INT, DEX, M, "", 3, 8, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "duel": &"decoy", "duel_n": 1,
			 "effect": "Until your next turn, the next hit aimed at you lands on your orb instead, and it loses 1 HP.",
			 "tiers": {"duel_n": [1, 2, 3]}, "tier_text": ["Next hit", "Next 2 hits", "Next 3 hits"]}],
		[&"cauterize", "Cauterize", &"cinder", &"firebrand", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "duel": &"cauterize",
			 "effect": "{dmg}. Spends every Fracture on it: the ally within 3 of you with the most bad statuses ends its worst at 1-2, all of them at 3 or more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"kindle", "Kindle", &"cinder", &"firebrand", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "stacks": [[1, &"kindled", 2], [3, &"kindled", 3]],
			 "effect": "{dmg}. Spends every Fracture: Kindled through its next turn at 1-2, its next 2 at 3 or more. Kindled counts as standing on fire for your Advantage.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		# --- Cinder / Pyromancer (INT). Reworked 2026-11-15, Feed is its Bound: docs/backlog/pyromancer_skills.md, "Rework" ---
		# Ground
		[&"wall_of_flame", "Wall of Flame", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 0, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"fire", "channel_ticks": 20, "wall_width": 3,
			 "effect": "Channel a 3-tile wall of fire.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"gauntlet", "Gauntlet", &"cinder", &"pyromancer", 2, AUTO, INT, DEX, M, "", 3, 4, 0, 0, 3, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "ground": &"fire", "channel_ticks": 20, "channel_shape": &"gauntlet",
			 "effect": "Channel two parallel 3-tile walls of fire pointing away from you, a 1-tile lane between them.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"slag_line", "Slag Line", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "ground": &"fire", "channel_ticks": 20, "channel_shape": &"slag",
			 "effect": "Channel a diagonal line of 5 fire tiles across the tile.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		[&"brimstone_arc", "Brimstone Arc", &"cinder", &"pyromancer", 2, AUTO, INT, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "ground": &"fire", "channel_ticks": 20, "channel_shape": &"brimstone",
			 "effect": "Channel a half-ring of 5 fire tiles 2 behind the tile, away from you.",
			 "tiers": {"channel_ticks": [20, 30, 40]}, "tier_text": ["20 ticks", "30 ticks", "40 ticks"]}],
		# Bound: Feed. Usable while you channel; a tile of your fire within 2 of you goes out and the skill works from it.
		[&"flame_burst", "Flame Burst", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d8", 3, 2, 1, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "feeds": true, "pyro": &"burst",
			 "effect": "Feed. A tile of your fire within 2 of you erupts and goes out: {dmg} to every unit on it and next to it, allies too.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"ember_pursuit", "Ember Pursuit", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "bound": true, "feeds": true, "pyro": &"pursuit",
			 "effect": "Feed. {dmg} to a unit within 4 of the fed tile. If it is Burning, the blast jumps once to each other Burning enemy within 3 of it.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"pyre_lance", "Pyre Lance", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d8", 3, 7, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "feeds": true, "pyro": &"lance",
			 "effect": "Feed. A straight line of 5 tiles starting 2 from the fed tile, toward the aim: {dmg} to each unit on it, allies too.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		# Damage
		[&"fireball", "Fireball", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d6", 3, 5, 2, 0, 3, 2.0,
			{"energy": 2, "mem": 2,
			 "effect": "Every unit within 2 of the tile, allies too: {dmg}.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"pillar_strike", "Pillar Strike", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "pyro": &"pillar",
			 "effect": "A plus of 5 tiles, allies too: {dmg}, the centre one die step up.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"scorching_rays", "Scorching Rays", &"cinder", &"pyromancer", 1, SAVE, INT, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "pyro": &"rays",
			 "effect": "Click 3 tiles within 2 of the first, one after another; the same tile again stacks: {dmg} to the unit on each.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"hellring", "Hellring", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d8", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "pyro": &"hellring",
			 "effect": "Every tile exactly 2 from the tile, allies too: {dmg}. The centre is safe.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"dragons_breath", "Dragon's Breath", &"cinder", &"pyromancer", 2, SAVE, INT, DEX, M, "1d8", 3, 8, 0, 0, 3, 2.0,
			{"energy": 2, "mem": 2, "pyro": &"breath",
			 "effect": "A cone that starts 3 tiles out: rows 3, 4 and 5 ahead, 3, 5 and 7 wide, {dmg} to each unit, allies too. The first two rows are empty.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		# Ignite
		[&"cook_off", "Cook Off", &"cinder", &"pyromancer", 2, AUTO, INT, DEX, M, "1d6", 3, 0, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "pyro": &"cook",
			 "effect": "Every Burning enemy within 4 of you takes {dmg} for each step of its Burning.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"necrofire", "Necrofire", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 3, 5, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "pyro": &"necro", "pyro_n": 2,
			 "effect": "A Burning unit's Burning goes one step up: Burning I to II, II to Engulfed III.",
			 "tiers": {"pyro_n": [2, 3, 4]}, "tier_text": ["Through its next turn", "Its next 2", "Its next 3"]}],
		# Utility
		[&"fire_slide", "Fire Slide", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 3, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "pyro": &"slide",
			 "effect": "Slide along a straight line of your fire, up to 6 tiles, to its far end, with no opportunity attacks.",
			 "tiers": {"range_tiles": [6, 8, 10]}, "tier_text": ["Up to 6", "Up to 8", "Up to 10"]}],
		[&"ember_shield", "Ember Shield", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "pyro": &"shield", "pyro_n": 6,
			 "effect": "Barrier equal to your fire tiles, at most 6, until your next turn.",
			 "tiers": {"pyro_n": [6, 8, 10]}, "tier_text": ["At most 6", "At most 8", "At most 10"]}],
		[&"smoulder_escape", "Smoulder Escape", &"cinder", &"pyromancer", 2, AUTO, INT, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 2, "bound": true, "heals": true, "retaliates": &"smoulder",
			 "effect": "[Instant] When a melee attack targets you, you jump to your nearest fire tile within 4 first, and it misses.",
			 "tiers": {"range_tiles": [4, 5, 6]}, "tier_text": ["Within 4", "Within 5", "Within 6"]}],
		# Stack payoffs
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
		[&"vine_lasso", "Vine Lasso", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "pulls_to_brambles": 2,
			 "effect": "Pull a unit toward your nearest brambles, or toward you with none down.",
			 "tiers": {"pulls_to_brambles": [2, 3, 4]}, "tier_text": ["2 tiles", "3 tiles", "4 tiles"]}],
		[&"lash_back", "Lash Back", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d6", 3, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "instant": true, "bound": true, "retaliates": &"lash",
			 "effect": "[Instant] Bound. When an enemy hits an ally next to your brambles, a vine lashes it for {dmg}.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		# The owner's rework of 2026-11-15 (docs/decisions/combat/2026-11-15-verdant-rework.md)
		[&"pitcher_bloom", "Pitcher Bloom", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "1d4", 3, 1, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "verdant": &"pitcher", "verdant_n": 3,
			 "effect": "Swallow an adjacent Restrained enemy (spending it): it leaves the board, takes {dmg} at each of its turns, +1 for each Fracture it carried, and loses them. Use again (1 AP) to spit it onto a free tile within 3. A boss is spat out after 1 turn.",
			 "tiers": {"verdant_n": [3, 4, 5]}, "tier_text": ["Spit within 3", "Within 4", "Within 5"]}],
		[&"leash", "Leash", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "verdant": &"leash",
			 "effect": "Link to an enemy within 3. At the end of its next turn, if it is still within 3, the tether snaps and spends every Fracture: Snared I at 1-2, II at 3-4, III at 5. Two Leashes on it snap together for Snared III.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Within 3", "Within 4", "Within 5"]}],
		[&"mirror_thorn", "Mirror Thorn", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "verdant": &"mirror",
			 "effect": "Link to an ally until your next turn: your next Hedge Line, Thorn Burst or Bramble Patch also lands from its tile, same offset and direction, at half damage, for 1 AP more.",
			 "tiers": {"range_tiles": [4, 5, 6]}, "tier_text": ["Within 4", "Within 5", "Within 6"]}],
		[&"sow_seed", "Sow Seed", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 1, 1.0,
			{"energy": 0, "mem": 1, "aims_tile": true, "verdant": &"seed", "verdant_n": 30,
			 "effect": "Drop a Seed on a free tile: 30 ticks, anyone can walk over it, at most 3.",
			 "tiers": {"verdant_n": [30, 40, 50]}, "tier_text": ["30 ticks", "40 ticks", "50 ticks"]}],
		[&"sprout", "Sprout", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "1d4", 3, 3, 0, 0, 2, 1.0,
			{"instant": true, "energy": 1, "mem": 2, "verdant": &"sprout", "retaliates": &"sprout",
			 "effect": "[Instant] When an enemy takes damage from you, or is pushed or pulled, each of your Seeds within 3 of it blooms and beams {dmg} at it 2 ticks later; the Seeds wither.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"mass_sprout", "Mass Sprout", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 1, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "verdant": &"mass_sprout", "verdant_n": 2,
			 "effect": "Every Seed of yours blooms at once: 2 to every enemy within 1 of it; the Seeds wither.",
			 "tiers": {"verdant_n": [2, 3, 4]}, "tier_text": ["2 each", "3 each", "4 each"]}],
		[&"taproot", "Taproot", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "verdant": &"taproot",
			 "effect": "Mark an enemy's tile, a circle of radius 2, for 8 ticks. When the time ends, or the moment it steps outside, it is yanked back to the mark and takes {dmg}.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"sap_blob", "Sap Blob", &"verdant", &"thornweaver", 2, SAVE, WIS, DEX, M, "1d4", 3, 3, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "verdant": &"sap", "verdant_dice": "1d8",
			 "effect": "{dmg} to a unit. Sap stays on its tile and bursts at +6 ticks: 1d8 to every unit within 1, allies too, and each enemy hit has its walk cut. Step on the Sap first and it bursts at once, this cooldown resets, and you restore 1d4 if it hit an enemy.",
			 "tiers": {"verdant_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["Burst 1d8", "Burst 1d10", "Burst 1d12"]}],
		[&"reaching_vine", "Reaching Vine", &"verdant", &"thornweaver", 2, SAVE, WIS, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "verdant": &"vine",
			 "effect": "A vine along a line of 4: {dmg} to each enemy on it, and their walks are cut. If it crosses your Sap, you charge to the Sap, dragging them with you; if not, you are reeled to the farthest enemy it hit.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"spore_burst", "Spore Burst", &"verdant", &"thornweaver", 1, SAVE, WIS, DEX, M, "1d6", 3, 5, 0, 0, 2, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "verdant": &"spore",
			 "effect": "A spore blob flies down a line and bursts on the first unit: {dmg} to it and every unit next to it, allies too. Enemies hit have their walks cut; it clears smoke and Obscured from them.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"rescue_vine", "Rescue Vine", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 5, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "verdant": &"rescue", "verdant_n": 3,
			 "effect": "An ally within 5 is pulled 3 tiles toward you, with no opportunity attacks.",
			 "tiers": {"verdant_n": [3, 4, 5]}, "tier_text": ["3 tiles", "4 tiles", "5 tiles"]}],
		[&"bramble_bloom", "Bramble Bloom", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d4", 3, 12, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "verdant": &"bloom",
			 "effect": "Bound. A tile of your brambles flowers: a unit that ends its turn on it takes {dmg}, both sides.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"overgrowth", "Overgrowth", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "verdant": &"overgrowth", "verdant_n": 1,
			 "effect": "Bound. All your brambles spread 1 tile in every direction, onto open tiles.",
			 "tiers": {"verdant_n": [1, 2, 3]}, "tier_text": ["1 tile", "2 tiles", "3 tiles"]}],
		[&"parasite_seed", "Parasite Seed", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "1d6", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "verdant": &"parasite",
			 "effect": "A Seed on an enemy until the end of its next turn: the first time it takes damage, the Seed blooms for {dmg} more.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"burrow_step", "Burrow Step", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "", 3, 6, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "verdant": &"burrow",
			 "effect": "Swap places with one of your Seeds, with no opportunity attacks.",
			 "tiers": {"range_tiles": [6, 8, 10]}, "tier_text": ["Within 6", "Within 8", "Within 10"]}],
		[&"harvest", "Harvest", &"verdant", &"thornweaver", 2, AUTO, WIS, DEX, M, "1d6", 3, 4, 0, 0, 4, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "verdant": &"harvest",
			 "effect": "Bound. Every tile of your brambles and Seed of yours in a line of 4 is used up: each deals {dmg} to the units next to it. Your Bound cooldowns reset.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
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
		[&"pollen_lift", "Pollen Lift", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 0, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "heals": true, "grove_allies": true, "status": &"pollen", "turns": 2, "buff_amount": 1,
			 "effect": "Bound. Allies in your Grove: their next hit, before their next turn ends, is die steps up.",
			 "tiers": {"buff_amount": [1, 2, 3]}, "tier_text": ["One step", "Two steps", "Three steps"]}],
		[&"graft", "Graft", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "graft": 6,
			 "effect": "Move some of your own HP to an ally. You keep at least 1.",
			 "tiers": {"graft": [6, 8, 10]}, "tier_text": ["Up to 6", "Up to 8", "Up to 10"]}],
		[&"ward_seed", "Ward Seed", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "status": &"ward_seed", "turns": 2,
			 "effect": "An ally can't gain a tier I bad status.",
			 "tiers": {"apply_status_turns": [2, 3, 4]}, "tier_text": ["Through its next turn", "Through 2 turns", "Through 3 turns"]}],
		[&"extend", "Extend", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "extends_buffs": 1,
			 "effect": "An ally's good statuses each last longer.",
			 "tiers": {"extends_buffs": [1, 2, 3]}, "tier_text": ["1 more turn", "2 more", "3 more"]}],
		# The owner's rework of 2026-11-15 (docs/decisions/combat/2026-11-15-verdant-rework.md)
		[&"cocoon", "Cocoon", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "1d4", 3, 1, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "verdant": &"cocoon", "verdant_n": 3,
			 "effect": "An adjacent ally goes into a cocoon: off the board, it can't be hurt or targeted, restores {dmg} at each of its turn starts and can't act. Use again (1 AP) to place it on a free tile within 3.",
			 "tiers": {"verdant_n": [3, 4, 5]}, "tier_text": ["Place within 3", "Within 4", "Within 5"]}],
		[&"kindred_link", "Kindred Link", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "1d6", 3, 4, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "verdant": &"kindred",
			 "effect": "An ally restores {dmg} and is linked to you until your next turn: while within 4 of you it restores 1d4 at each of its turn starts, and you have +2 Armor. Your other heals heal it for half.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"moonglow", "Moonglow", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 0, 3, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "heals": true, "around_self": true, "includes_self": true, "status": &"healing", "turns": 2, "buff_dice": "1d4",
			 "effect": "Every ally within 3, you included, gains Healing: it restores 1d4 at the start of each of its next 2 turns.",
			 "tiers": {"buff_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"leaf_leap", "Leaf Leap", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "1d6", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "verdant": &"leap",
			 "effect": "Leap up to 3 tiles, with no opportunity attacks. You restore {dmg}, allies within 1 of where you land 1d4, and the nearest ally within 3 is pulled 2 tiles toward you. Channeling your Grove, you don't leap: the pulse comes from your tile.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Leap 3", "Leap 4", "Leap 5"]}],
		[&"grove_drift", "Grove Drift", &"verdant", &"mender", 2, AUTO, WIS, DEX, M, "", 3, 3, 0, 0, 2, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "verdant": &"drift",
			 "effect": "Bound. Move your Grove up to 3 tiles; it keeps its remaining duration.",
			 "tiers": {"range_tiles": [3, 4, 5]}, "tier_text": ["Up to 3", "Up to 4", "Up to 5"]}],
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
			{"personal": "Hild", "weapons": MELEE, "push": 2, "effect": "Hild drives the target 2 tiles straight back for {dmg}. Stopped short by a wall or a unit, it takes 3 more."}],
		[&"quick_shot", "Quick Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d6", 3, 6, 0, 0, 1, 2.0,
			{"personal": "Wren", "weapons": SHOTS, "effect": "Wren's fast shot for {dmg}."}],
		[&"low_stab", "Low Stab", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d8", 3, 1, 0, 0, 1, 2.0,
			{"personal": "Tam", "weapons": BLADES, "effect": "Tam's low strike for {dmg}."}],
		[&"frost_dart", "Frost Dart", &"torrent", &"tidecaller", 1, AUTO, INT, DEX, M, "1d4", 3, 6, 0, 0, 1, 2.0,
			{"personal": "Odo", "status": &"wet", "turns": 1, "effect": "Odo's dart of cold for {dmg}. Wet I for 1 turn."}],
		[&"hook_cut", "Hook Cut", &"warrior", &"vanguard", 1, ATK, STR, DEX, P, "1d8", 3, 2, 0, 0, 2, 2.0,
			{"personal": "Bracken", "weapons": MELEE, "pull": 1, "effect": "Bracken's hooked cut for {dmg}. The enemy is pulled 1 tile toward you, if the tile is free."}],
		[&"snap_shot", "Snap Shot", &"ranger", &"deadeye", 1, ATK, DEX, DEX, P, "1d4", 3, 5, 0, 0, 1, 1.0,
			{"personal": "Ness", "weapons": SHOTS, "effect": "Ness's light shot for {dmg}."}],
		[&"seed_spit", "Seed Spit", &"verdant", &"thornweaver", 1, AUTO, WIS, DEX, M, "1d4", 3, 5, 0, 0, 2, 2.0,
			{"personal": "Mor", "verdant": &"seed_spit", "effect": "Mor spits a seed for {dmg}; a Seed of Mor's drops on a free tile beside the target."}],
		[&"dewdrop", "Dewdrop", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "1d4", 3, 4, 0, 0, 2, 1.0,
			{"personal": "Lume", "heals": true, "status": &"healing", "turns": 1, "buff_dice": "1d4", "effect": "Lume's drop of dew: an ally restores {dmg} now and 1d4 more at its next turn start."}],
		[&"kindling_dart", "Kindling Dart", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "1d4", 3, 6, 0, 0, 1, 2.0,
			{"personal": "Sera", "burn_stack": 1, "effect": "Sera's dart of fire for {dmg}. The target gains a Burn stack, Burning or not."}],
		[&"cinder_snap", "Cinder Snap", &"cinder", &"pyromancer", 1, AUTO, INT, DEX, M, "1d6", 3, 3, 0, 0, 2, 2.0,
			{"personal": "Ivo", "pyro": &"snap", "effect": "Ivo's lash for {dmg}, one die step up on a target standing on fire."}],
		# --- Hybrids: need ranks in several disciplines (cross-school). Primary discipline sets the stat. ---
		[&"thorn_volley", "Thorn Volley", &"ranger", &"pathfinder", 1, ATK, DEX, DEX, P, "1d8", 4, 6, 0, 0, 3, 2.0,
			{"energy": 1, "weapons": SHOTS, "mem": 2, "effect": "A shot wrapped in vines for {dmg}. The target is Restrained I for 1 turn.",
			 "req": {&"ranger": 2, &"verdant": 1}, "status": &"restrained", "turns": 1}],
		# --- Instants: usable as reactions (docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md) ---
		[&"flash", "Flash", &"cinder", &"firebrand", 1, AUTO, INT, DEX, M, "1d8", 3, 4, 0, 0, 2, 2.0,
			{"instant": true, "energy": 1, "effect": "[Instant] A burst of flame up to 4 tiles for {dmg}. Spends Fracture on a status: [Consume]."}],
		[&"swift_bloom", "Swift Bloom", &"verdant", &"mender", 1, AUTO, WIS, DEX, M, "1d6", 3, 4, 0, 0, 2, 2.0,
			{"instant": true, "energy": 1, "heals": true, "effect": "[Instant] An ally within 4 tiles restores {dmg}."}],
		[&"brace", "Brace", &"warrior", &"sentinel", 1, AUTO, CON, DEX, P, "", 0, 2, 0, 0, 3, 2.0,
			{"instant": true, "energy": 1, "weapons": MELEE, "heals": true, "armor_buff": 6, "effect": "[Instant] An ally within 2 tiles gains +6 Armor for 2 turns."}],
		# --- Tremor / Earthshaper (WIS, physical damage that builds Fracture). The owner's rework of 2026-11-12: docs/backlog/earthshaper_skills.md ---
		[&"pebble_shot", "Pebble Shot", &"tremor", &"earthshaper", 1, SAVE, WIS, DEX, P, "1d4", 3, 5, 0, 0, 2, 2.0,
			{"energy": 0, "mem": 1,
			 "effect": "A flung pebble for {dmg}. Its Base earns a pip of Energy, like a weapon strike.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"rock_fall", "Rock Fall", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "2d6", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"rock_fall",
			 "effect": "5 ticks later, a rock hits the tile and its 4 corners for {dmg}, allies too. The 4 sides are safe.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"stone_stomp", "Stone Stomp", &"tremor", &"earthshaper", 1, SAVE, WIS, DEX, P, "1d8", 3, 4, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "tremor_kind": &"stomp",
			 "effect": "{dmg} to a 1x3 row across you, centred on the tile (it turns with a diagonal aim). Leaves rubble.",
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
			 "effect": "4 rocks, 2 ticks apart, each {dmg}: a plus on the tile, then its corners, then a plus, then corners. The 2x2 under you becomes Worked Ground for good; you can't cast it from Worked Ground.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"countdown_cairns", "Countdown Cairns", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"cairns",
			 "effect": "3 cairns in a line 2 tiles apart, from the tile on away from you. They fire in that order at +3, +6 and +9 ticks: {dmg} on each cairn and the 4 tiles beside it.",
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
			 "effect": "+3 ticks: {dmg} on the tile. +6 ticks: its 4 corners are hit; the sides are safe.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"], "tremor_dice2": ["1d8", "1d10", "1d12"]}, "tier_text": ["2d6 / ring 1d8", "2d8 / 1d10", "2d10 / 1d12"]}],
		# The owner's additions of 2026-11-15 (docs/decisions/combat/2026-11-15-tremor-additions.md)
		[&"stone_storm", "Stone Storm", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d4", 3, 0, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"stone_storm",
			 "effect": "Channel 10 ticks. Stones whirl round you at +2, +4, +6, +8 and +10: {dmg} to every unit within 1 of you, allies too. You are Still while you channel.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
		[&"slab_ride", "Slab Ride", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d6", 3, 1, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "aims_tile": true, "tremor_kind": &"slab_ride",
			 "effect": "A slab carries you 3 tiles in a line and back, a tile every 2 ticks, over walls and units: {dmg} once to each unit passed, allies too. Riding, you are Still, take half damage and can't act. Use again, free, to step off; the slab runs on.",
			 "tiers": {"damage_dice": ["1d6", "1d8", "1d10"]}, "tier_text": ["1d6", "1d8", "1d10"]}],
		[&"upthrust", "Upthrust", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"upthrust",
			 "effect": "+4 ticks: the ground bursts on a tile and the 4 beside it, {dmg} to each unit, allies too. The corners are safe. Units beside the centre are thrown 1 tile out. Riding Slab Ride, it bursts under the slab at +2.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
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
			 "effect": "Channel a 1x2 across you, not reaching away: every unit on it now, stepping on it or starting its turn on it is shoved 2 tiles that way.",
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
		[&"push_pull_wall", "Push-Pull Wall", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d10", 3, 12, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "aim_own_stone": true, "stone_min": 1, "stone_max": 6, "tremor_kind": &"push_pull_wall",
			 "effect": "Bound. Break a tile of your stone 1-6 from you: from 1-3 away it flies away from you, from 4-6 away it flies toward you. It hits the first enemy on the line for {dmg}.",
			 "tiers": {"damage_dice": ["1d10", "1d12", "2d8"]}, "tier_text": ["1d10", "1d12", "2d8"]}],
		[&"seesaw", "Seesaw", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 4, 1.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "tremor_kind": &"seesaw",
			 "effect": "Bound. A second stone rises on the tile; it and your nearest stone move 1 tile toward each other every 3 ticks until they meet: {dmg} to a unit in the way.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"granite_guard", "Granite Guard", &"tremor", &"earthshaper", 1, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 1, "heals": true, "armor_buff": 4,
			 "effect": "An ally gains Armor Up for 2 turns.",
			 "tiers": {"armor_buff": [4, 5, 6]}, "tier_text": ["+4 Armor", "+5 Armor", "+6 Armor"]}],
		[&"earth_mantle", "Earth Mantle", &"tremor", &"earthshaper", 2, AUTO, WIS, DEX, P, "", 3, 4, 0, 0, 3, 1.0,
			{"energy": 1, "mem": 2, "heals": true, "armor_buff": 3, "armor_buff_share": 0.5,
			 "effect": "Through its next turn, an ally's Armor rises by half its own Armor.",
			 "tiers": {"armor_buff": [3, 4, 5]}, "tier_text": ["At least +3", "At least +4", "At least +5"]}],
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
		[&"fan_quake", "Fan Quake", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d8", 3, 1, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"fan",
			 "effect": "A cone grows toward the aim: 1 out at +2, 2 at +4, 3 at +6 ticks, {dmg} to each unit as it reaches them. The middle lane past the first row is a safe gap.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"wavefront", "Wavefront", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "1d8", 3, 5, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "aims_tile": true, "tremor_kind": &"wavefront",
			 "effect": "A ring spreads from the tile: 1 out at +2, 2 at +4, 3 at +6 ticks, {dmg} to each unit it passes over. The four straight lanes from the tile are safe past the first ring.",
			 "tiers": {"damage_dice": ["1d8", "1d10", "1d12"]}, "tier_text": ["1d8", "1d10", "1d12"]}],
		[&"closing_fault", "Closing Fault", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d6", 3, 5, 0, 0, 4, 2.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "tremor_kind": &"closing", "tremor_dice2": "3d6",
			 "effect": "A ring 4 from the tile closes in, a step a tick from +2: {dmg} on each ring, and the centre is hit hardest at +6. The ring 2 from the centre is skipped: stand on it and you are safe.",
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
			 "effect": "Two waves meet on the tile at +2 ticks and erupt in a plus: {dmg} to the tile and the 4 beside it. The corners are safe.",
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
		# The owner's additions of 2026-11-15 (docs/decisions/combat/2026-11-15-tremor-additions.md)
		[&"fault_field", "Fault Field", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "", 3, 0, 0, 0, 4, 1.0,
			{"energy": 2, "mem": 2, "aims_tile": true, "ground": &"fault", "channel_ticks": 30, "channel_shape": &"fault3", "fault_field": true,
			 "effect": "Channel a field within 3 of you, fixed where cast, for 30 ticks. You are Anchored (nothing can push or pull you) and restore 1d6 lost Armor. An enemy's walk ends the first time it steps onto or off the field. Only your death breaks it. Your Bound skills work from it.",
			 "tiers": {"channel_ticks": [30, 40, 50]}, "tier_text": ["30 ticks", "40 ticks", "50 ticks"]}],
		[&"thump", "Thump", &"tremor", &"quakebreaker", 1, AUTO, WIS, DEX, P, "2d6", 3, 12, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 1, "bound": true, "aims_tile": true, "tremor_kind": &"thump",
			 "effect": "On a tile of your field. +2 ticks: {dmg} to every unit on the tile and the 4 beside it, allies too. The corners are safe.",
			 "tiers": {"damage_dice": ["2d6", "2d8", "2d10"]}, "tier_text": ["2d6", "2d8", "2d10"]}],
		[&"drag_fault", "Drag Fault", &"tremor", &"quakebreaker", 2, AUTO, WIS, DEX, P, "1d4", 3, 12, 0, 0, 3, 2.0,
			{"energy": 1, "mem": 2, "bound": true, "aims_tile": true, "aim_direction": true, "tremor_kind": &"drag_fault",
			 "effect": "A 3-tile crack from a tile of your field, the way you click. It pulses at +2, +4 and +6 ticks: {dmg} to every unit on it each pulse, allies too.",
			 "tiers": {"damage_dice": ["1d4", "1d6", "1d8"]}, "tier_text": ["1d4", "1d6", "1d8"]}],
	]

static var _cache: Array[SkillDef] = []

static func all() -> Array[SkillDef]:
	if _cache.is_empty():
		for r: Array in _rows():
			_cache.append(_build(r))
	return _cache

## Old ids kept working for saves and unit data: Leaping Strike became Lunge (2026-11-07). Iron Rebuke was cut, so by_id gives null.
const RENAMED := {&"leaping_strike": &"lunge"}
## Cut by the owner on 2026-11-11 (the Sentinel, Assassin, Skirmisher, Deadeye, Pathfinder, Thunderer, Windwalker, Tidecaller, Frostbinder, Firebrand, Pyromancer, Mender and Thornweaver backlogs, and the Tremor rework, the Windwalker rework of 2026-11-14, the Thunderer rework of 2026-11-15 and Returning Bolt, 2026-11-15): by_id gives null, so saves and unit data drop them.
const CUT: Array[StringName] = [&"shove", &"anchor_smash", &"stagger", &"punish", &"take_the_place", &"iron_rebuke", &"backstab", &"death_mark", &"skirmish_cut", &"sidearm_shot", &"opening_slash",
		&"aimed_shot", &"headshot", &"pin_shot", &"snare_shot", &"briar_trap", &"oil_flask", &"static_field", &"gale_lance", &"drench", &"water_ward", &"glacial_spike", &"frost_field", &"freeze_the_pool", &"icicle_burst", &"deep_freeze", &"cold_snap", &"ice_block", &"glide", &"glaze", &"shatterpoint", &"absolute_zero", &"cold_read", &"needle_volley", &"frostbite_mark", &"flame_arc", &"pyre_burst", &"mend", &"cleanse", &"thorn_lash", &"vine_snare", &"thorn_flick", &"stone_skin", &"seismic_jolt", &"rending_quake", &"ground_snap", &"fissure", &"quake_zone", &"edge_collapse", &"fault_line", &"epicenter", &"aftershock", &"grind", &"caster_hunter", &"barrier_breaker", &"disrupt", &"groundbreaker", &"upend", &"burrow", &"seismic_lag", &"shared_tremor", &"shatter_focus", &"faultfinder", &"stone_fist", &"mudslide", &"stone_pillar", &"overhang", &"spike_up", &"stone_step", &"shield_slab", &"collapse", &"earthen_lift", &"rift", &"funnel_wave",
		&"slipstream", &"gust_swap", &"vortex_draw", &"cinder_drive", &"squall", &"sandblast", &"fogbank", &"thermal", &"counter_gust", &"redirect",
		&"bullseye_line",
		&"barbed_hold", &"pull_together", &"grapple", &"briar_ward", &"hold_for_the_party", &"snag", &"barbs", &"thorn_harvest", &"strangling_growth", &"untangle", &"thorn_touch", &"root_mend", &"triage", &"mend_chain", &"bud", &"regrowth", &"purge", &"absorb_affliction", &"rescue_bloom", &"last_leaf", &"quickening", &"empower", &"lifebond", &"soft_mend", &"battle_hymn",
		&"wildfire", &"fuel_line", &"flare_lash", &"backdraft_jet", &"ember_step", &"combust", &"flashover", &"detonate", &"cinder_rain", &"burnout", &"contagion", &"firebreak", &"fireproof", &"cinder_dart", &"ember_lash", &"steam_burst",
		&"halo", &"lighthouse", &"corona_lash", &"solar_flare", &"glint", &"glare", &"noon_beam", &"eclipse", &"dazzle_turn", &"moth_to_flame", &"afterimage", &"dispel_the_shadows", &"shaded_eyes", &"radiant_ward", &"pincer_light", &"warm_glow", &"transfix", &"overexposure",
		&"crowd_surge", &"thunderhead", &"ground_fault", &"smoke_arc", &"resonance", &"sheet_lightning", &"discharge", &"ball_lightning", &"borrowed_lightning", &"spark", &"storm_surge"]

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
	s.armor_buff = int(extras.get("armor_buff", 0))
	s.barrier_buff = int(extras.get("barrier_buff", 0))
	s.buff_turns = int(extras.get("buff_turns", 0))
	s.armor_buff_share = float(extras.get("armor_buff_share", 0.0))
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
	s.weapon_rider = extras.get("weapon_rider", false) == true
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
	s.ranger_kind = extras.get("ranger_kind", &"")
	s.ranger_n = int(extras.get("ranger_n", 0))
	s.ranger_share = float(extras.get("ranger_share", 0.0))
	s.ranger_dice = String(extras.get("ranger_dice", ""))
	s.quarry_max = int(extras.get("quarry_max", 0))
	s.shots = int(extras.get("shots", 1))
	s.delays_charge = int(extras.get("delays_charge", 0))
	s.planted_range = int(extras.get("planted_range", 0))
	s.spotter_bonus = int(extras.get("spotter_bonus", 0))
	s.drive_tiles = int(extras.get("drive_tiles", 0))
	s.around_ally = bool(extras.get("around_ally", false))
	s.hound_tiles = int(extras.get("hound_tiles", 0))
	s.lightning = s.archetype == &"thunderer"
	s.arc_jumps = int(extras.get("arc_jumps", 0))
	s.bridges = bool(extras.get("bridges", false))
	s.hollow = bool(extras.get("hollow", false))
	s.board_object = extras.get("board_object", &"")
	s.object_dice = String(extras.get("object_dice", ""))
	s.object_ticks = int(extras.get("object_ticks", 0))
	s.insulates = bool(extras.get("insulates", false))
	s.fault_field = bool(extras.get("fault_field", false))
	s.far_max = int(extras.get("far_max", 0))
	s.carom_tiles = int(extras.get("carom_tiles", 0))
	s.carom_bounces = int(extras.get("carom_bounces", 0))
	s.path_leg = int(extras.get("path_leg", 0))
	s.path_first = bool(extras.get("path_first", false))
	s.fork_depth = int(extras.get("fork_depth", 0))
	s.crescendo = bool(extras.get("crescendo", false))
	s.wire_end = String(extras.get("wire_end", ""))
	s.rebound_share = float(extras.get("rebound_share", 0.0))
	s.locks_on = bool(extras.get("locks_on", false))
	s.clap_reach = int(extras.get("clap_reach", 0))
	s.clap_burst = String(extras.get("clap_burst", ""))
	s.wind = extras.get("wind", &"")
	s.wind_tiles = int(extras.get("wind_tiles", 0))
	s.aim_direction = bool(extras.get("aim_direction", false))
	s.enemy_energy_extra = bool(extras.get("enemy_energy_extra", false))
	s.square = bool(extras.get("square", false))
	s.wall_width = int(extras.get("wall_width", 0))
	s.defensive = bool(extras.get("defensive", false))
	s.storm = extras.get("storm", &"")
	s.storm_mod = extras.get("storm_mod", &"")
	s.storm_n = int(extras.get("storm_n", 0))
	s.storm_share = float(extras.get("storm_share", 0.0))
	s.bound = bool(extras.get("bound", false))
	s.needs_in_water = bool(extras.get("needs_in_water", false))
	s.channel_shape = extras.get("channel_shape", &"")
	s.tentacle = int(extras.get("tentacle", 0))
	s.water_allies = bool(extras.get("water_allies", false))
	s.rinse = int(extras.get("rinse", 0))
	s.aim_two = bool(extras.get("aim_two", false))
	s.needs_wet = bool(extras.get("needs_wet", false))
	s.consumes_wet_steps = int(extras.get("consumes_wet_steps", 0))
	s.shard = extras.get("shard", &"")
	s.shatter_dice = String(extras.get("shatter_dice", ""))
	s.frost_kind = extras.get("frost_kind", &"")
	s.frost_n = int(extras.get("frost_n", 0))
	s.far_tiles = int(extras.get("far_tiles", 0))
	s.radiant = s.archetype == &"firebrand" and s.personal_to == ""
	s.duel = extras.get("duel", &"")
	s.pyro = extras.get("pyro", &"")
	s.verdant = extras.get("verdant", &"")
	s.verdant_n = int(extras.get("verdant_n", 0))
	s.verdant_dice = String(extras.get("verdant_dice", ""))
	s.pyro_n = int(extras.get("pyro_n", 0))
	s.feeds = bool(extras.get("feeds", false))
	s.burn_stack = int(extras.get("burn_stack", 0))
	s.sweet = bool(extras.get("sweet", false))
	s.duel_n = int(extras.get("duel_n", 0))
	s.duel_dice = String(extras.get("duel_dice", ""))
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
