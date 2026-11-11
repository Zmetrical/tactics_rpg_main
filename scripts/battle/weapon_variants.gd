extends RefCounted
## Tier 3 items that play differently with each weapon (docs/inventory/item_design.md rule 5, "Weapon-variant items").
## Three layers: a core that works with any weapon, one line per weapon group, and a short twist for some families.
## Each item is one ItemPassive whose id is a key of CARDS. The numbers sit in the code beside the words in CARDS, so the card says what the code does.
## Static, like ItemEffects: Battle, Rules and Unit call in. What an item remembers in a fight is kept in Unit.item_state.

const Ability = preload("res://scripts/battle/ability.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

enum Group { NONE, LIGHT, HEAVY, RANGED, STAFF }
const GROUP_OF := {Weapons.Type.SWORD: Group.LIGHT, Weapons.Type.SPEAR: Group.LIGHT, Weapons.Type.DAGGER: Group.LIGHT,
		Weapons.Type.AXE: Group.HEAVY, Weapons.Type.MACE: Group.HEAVY, Weapons.Type.BOW: Group.RANGED, Weapons.Type.CROSSBOW: Group.RANGED,
		Weapons.Type.STAFF: Group.STAFF}
const GROUP_NAMES := {Group.LIGHT: "Light melee", Group.HEAVY: "Heavy melee", Group.RANGED: "Ranged", Group.STAFF: "Staff"}
const GROUP_FAMILIES := {Group.LIGHT: [Weapons.Type.SWORD, Weapons.Type.SPEAR, Weapons.Type.DAGGER], Group.HEAVY: [Weapons.Type.AXE, Weapons.Type.MACE],
		Group.RANGED: [Weapons.Type.BOW, Weapons.Type.CROSSBOW], Group.STAFF: [Weapons.Type.STAFF]}

const FURY := &"fury_engine"
const REAPER := &"reapers_meter"
const COIL := &"stormcoil"
const EMBER := &"ember_edge"
const TWIN := &"twinstrike"
const CLEAVER := &"cleaver_teeth"
const BRAZIER := &"radiant_brazier"
const SUNDER := &"sundering_chain"
const SURGE := &"spellsurge_crown"
const ANVIL := &"anvil_plate"
const CHALLENGE := &"challengers_mark"
const RAMPART := &"rampart_ledger"
const SPITE := &"spite_plate"
const STANDFAST := &"standfast_greaves"
const GUARDIAN := &"guardians_pledge"
const GRUDGE := &"grudgekeeper"
const GATE := &"gatekeepers_chain"
const LODESTONE := &"lodestone_aegis"
const SHIELDWALL := &"shieldwall_standard"
const SPRING := &"overwound_spring"
const SPILL := &"spillway_cup"
const SMOLDER := &"smolderglass"
const LONGSHOT := &"longshot_prism"
const GROUNDREAD := &"groundreaders_lens"
const REPRISAL := &"reprisal_veil"
const QUICK := &"quickwhisper_locket"
const SPECTRUM := &"spectrum_prism"
const CONCORD := &"concord_thurible"
const SHATTER := &"shatterbell"
const OVERFLOW := &"overflow_phial"
const WINDSTEP := &"windstep_boots"
const OPENER := &"openers_gauntlet"
const SANDGLASS := &"sandglass_rivet"
const WIDE := &"wide_chalice"
const DROVER := &"drovers_crook"
const LANTERN := &"watchmans_lantern"
const HORN := &"hunting_horn"
const PENNANT := &"spite_pennant"
const OATH := &"oathbond_cord"
const COURIER := &"couriers_satchel"

## Every card: the core, then per group its line and, per family, the twist. "condition" = the family's own Advantage position.
const CARDS := {
	FURY: {"core": "Each attack that lands on the same enemy as your last one gives a Focus stack: +2 damage against it, up to +8. Hitting another enemy, or dropping it, starts again. The target shows as Focused.",
		Group.LIGHT: ["Your first landed hit each turn gives 2 stacks.", {0: "3 when your condition is met."}],
		Group.HEAVY: ["A hit gives 2 stacks when your condition is met.", {}],
		Group.RANGED: ["Hitting another enemy keeps half your stacks.", {}],
		Group.STAFF: ["Stacks come from landed spells only.", {0: "2 stacks when your condition is met."}]},
	REAPER: {"core": "Each enemy you drop gives +1 damage until the battle ends, up to +4. Your first drop each turn gives back 1 AP. Going Down loses every stack.",
		Group.LIGHT: ["Each drop gives +1 Move this turn.", {Weapons.Type.SPEAR: "Also +1 reach this turn.", Weapons.Type.DAGGER: "You are also Obscured I until your next turn."}],
		Group.HEAVY: ["Each drop adds 1 Armor Shred to the enemy nearest the victim.", {Weapons.Type.AXE: "2 Armor Shred when your condition is met.", Weapons.Type.MACE: "That enemy is also pushed 1 tile."}],
		Group.RANGED: ["At 3 stacks, +1 range.", {Weapons.Type.BOW: "At 3 stacks, also +10% accuracy.", Weapons.Type.CROSSBOW: "At 3 stacks, you can fire after moving, once per turn."}],
		Group.STAFF: ["Each stack also gives +5% charge speed.", {}]},
	COIL: {"core": "Every third attack that lands stores a charge, up to 2. A landed hit with another enemy within 3 tiles of its target spends one: it arcs to up to 3 of them for 5 magic damage each.",
		Group.LIGHT: ["As the core.", {Weapons.Type.SPEAR: "Arcs reach 4 tiles.", Weapons.Type.DAGGER: "An attack from behind counts as two."}],
		Group.HEAVY: ["Every second attack that lands stores a charge.", {Weapons.Type.AXE: "Arcs hit every enemy within 2 tiles.", Weapons.Type.MACE: "Each arc pushes its target 1 tile."}],
		Group.RANGED: ["Arcs reach 4 tiles but deal 4.", {0: "An attack when your condition is met counts as two."}],
		Group.STAFF: ["Counts landed spells, deals 6, and the targets become Wet I.", {0: "A Tempest staff's arcs deal +3 to Wet I targets."}]},
	EMBER: {"core": "After you use a skill or spell, your next weapon attack this turn deals +6. Once per turn.",
		Group.LIGHT: ["That attack costs 1 less AP.", {Weapons.Type.SWORD: "It deals +2 more.", Weapons.Type.SPEAR: "It gets +1 reach.", Weapons.Type.DAGGER: "Your condition counts as met."}],
		Group.HEAVY: ["That attack adds 1 Armor Shred.", {Weapons.Type.AXE: "2 Armor Shred when your condition is met.", Weapons.Type.MACE: "It also pushes 1 more tile."}],
		Group.RANGED: ["That attack gets +2 range.", {Weapons.Type.BOW: "It ignores Disadvantage from adjacent enemies.", Weapons.Type.CROSSBOW: "It can fire after moving."}],
		Group.STAFF: ["Instead, your next spell this turn deals +6 and adds 1 Fracture.", {0: "+2 more when your condition is met."}]},
	TWIN: {"core": "After you walk 2 or more tiles, your first weapon attack this turn repeats once, free, at 60%.",
		Group.LIGHT: ["The repeat can't miss.", {Weapons.Type.SWORD: "It repeats on the same target.", Weapons.Type.SPEAR: "It repeats on a different enemy in reach.", Weapons.Type.DAGGER: "It counts as from behind."}],
		Group.HEAVY: ["The repeat deals 50% and hits more than one enemy.", {Weapons.Type.AXE: "It hits every enemy next to you.", Weapons.Type.MACE: "It hits the target and the enemies next to it, and pushes 1 more tile."}],
		Group.RANGED: ["The repeat is a second shot, at 40%.", {Weapons.Type.BOW: "It also repeats when you fire at maximum range.", Weapons.Type.CROSSBOW: "It repeats when you have not moved, instead of after walking."}],
		Group.STAFF: ["The repeat is an echo at 50% on an enemy next to the target.", {0: "The echo leaves your school's ground there."}]},
	CLEAVER: {"core": "Your weapon attacks also hit another enemy next to the target, for 40%. Allies are never hit.",
		Group.LIGHT: ["Cleaves up to 2 other enemies.", {Weapons.Type.SWORD: "Up to 2 enemies next to the target.", Weapons.Type.SPEAR: "Instead, the enemy just past the end of your line, at 50%.", Weapons.Type.DAGGER: "Instead, one enemy next to both you and the target."}],
		Group.HEAVY: ["Hits around you instead of around the target.", {Weapons.Type.AXE: "Every enemy next to you.", Weapons.Type.MACE: "30% to every enemy next to you, and pushes them 1 tile."}],
		Group.RANGED: ["Hits past the target.", {Weapons.Type.BOW: "Pierces to the enemy directly behind it.", Weapons.Type.CROSSBOW: "Bursts on every enemy within 1 tile of it."}],
		Group.STAFF: ["Your basic spell splashes to every enemy next to the target.", {}]},
	BRAZIER: {"core": "Aura 2: enemies within 2 tiles take 3 magic damage at the start of their turn.",
		Group.LIGHT: ["Radius 2, 3 damage.", {Weapons.Type.SPEAR: "Radius 3, 2 damage.", Weapons.Type.DAGGER: "Radius 1, 5 damage."}],
		Group.HEAVY: ["Radius 1, 5 damage.", {Weapons.Type.AXE: "+1 per other enemy in the aura, up to +3.", Weapons.Type.MACE: "+2 to an enemy whose back is blocked."}],
		Group.RANGED: ["Radius 3, 2 damage.", {Weapons.Type.BOW: "+2 to an enemy at your maximum range.", Weapons.Type.CROSSBOW: "+2 to an enemy below you."}],
		Group.STAFF: ["Radius 2, 3 damage. Enemies in it take +1 from your spells.", {0: "+2 instead when your condition is met."}]},
	SUNDER: {"core": "Each landed hit gives the target -1 AC, up to -4, for 2 of its turns. Everyone hits it more often.",
		Group.LIGHT: ["Your first landed hit each turn gives 2 stacks.", {0: "3 when your condition is met."}],
		Group.HEAVY: ["The cap is -5.", {Weapons.Type.AXE: "A hit also gives 1 stack to every other enemy next to you.", Weapons.Type.MACE: "2 stacks when your condition is met."}],
		Group.RANGED: ["Stacks last 3 turns.", {0: "2 stacks when your condition is met."}],
		Group.STAFF: ["Instead, each stack lowers the target's saves by 1.", {0: "2 stacks when your condition is met."}]},
	SURGE: {"core": "A skill or spell that costs 2 or more Energy deals +25%. A tier counts toward its cost.",
		Group.LIGHT: ["After such a skill, your next weapon attack this turn deals +2.", {}],
		Group.HEAVY: ["After such a skill, your next weapon attack this turn deals +2.", {}],
		Group.RANGED: ["Your skills get +1 range.", {}],
		Group.STAFF: ["As the core.", {0: "+35% instead when your condition is met."}]},
	ANVIL: {"core": "Your weapon attacks deal +1 per 6 Physical Armor you have left, up to +3. Opportunity attacks don't count.",
		Group.LIGHT: ["Up to +4, and opportunity attacks count.", {Weapons.Type.SWORD: "+1 more when your condition is met."}],
		Group.HEAVY: ["+1 per 5 armor, up to +4.", {Weapons.Type.AXE: "+1 more when your condition is met.", Weapons.Type.MACE: "At +3 or more, the attack pushes 1 tile."}],
		Group.RANGED: ["Only your first attack each turn, but +1 per 4 armor, up to +4.", {Weapons.Type.BOW: "+1 more when your condition is met."}],
		Group.STAFF: ["Your spells read Magic Barrier instead: +1 per 6, up to +3.", {0: "+1 more when your condition is met."}]},
	CHALLENGE: {"core": "An enemy your melee weapon attack hits is Challenged I until the end of its next turn: it deals 25% less to anyone but you, and enemies favour you as a target. One Challenge at a time.",
		Group.LIGHT: ["30% less instead.", {Weapons.Type.SWORD: "It lasts a turn longer when your condition is met."}],
		Group.HEAVY: ["A Challenged I enemy can't have Advantage against you.", {Weapons.Type.AXE: "Also Challenges an enemy next to you when your condition is met.", Weapons.Type.MACE: "The attack pushes the target 1 tile."}],
		Group.RANGED: ["Works at range, for 20% less.", {Weapons.Type.BOW: "30% less when your condition is met."}],
		Group.STAFF: ["Your spells Challenge too.", {0: "30% less when your condition is met."}]},
	RAMPART: {"core": "At your turn start, gain a Rampart stack if an enemy is next to you, up to 4. With no enemy that close, lose them all. Your first landed weapon attack each turn spends them for 3 Physical Armor each, up to your max.",
		Group.LIGHT: ["Enemies within 2 tiles count.", {Weapons.Type.SWORD: "4 armor a stack when your condition is met.", Weapons.Type.SPEAR: "Enemies within 3 tiles count."}],
		Group.HEAVY: ["2 stacks when 2 or more enemies are next to you, up to 5.", {Weapons.Type.AXE: "4 armor a stack when your condition is met.", Weapons.Type.MACE: "At 3 or more stacks, the attack pushes 1 tile."}],
		Group.RANGED: ["Enemies within 3 tiles count, up to 3 stacks.", {Weapons.Type.BOW: "One more stack's worth when your condition is met."}],
		Group.STAFF: ["Your spells spend them instead, for 2 Magic Barrier each.", {0: "One more stack's worth when your condition is met."}]},
	SPITE: {"core": "An enemy that hits you with a melee attack gains 1 Armor Shred, once per enemy per turn. Opportunity attacks don't count.",
		Group.LIGHT: ["Opportunity attacks count.", {Weapons.Type.SWORD: "2 Armor Shred when your condition is met.", Weapons.Type.SPEAR: "Enemies hitting from 2 tiles count."}],
		Group.HEAVY: ["2 Armor Shred instead.", {Weapons.Type.AXE: "Every other enemy next to you gains 1 too.", Weapons.Type.MACE: "The attacker is pushed 1 tile."}],
		Group.RANGED: ["Ranged hits on you count too.", {Weapons.Type.BOW: "1 more when your condition is met."}],
		Group.STAFF: ["Enemy spells that hit you give the caster 1 Fracture.", {0: "2 Fracture when your condition is met."}]},
	STANDFAST: {"core": "Until you walk on your turn, you are Braced: you take 15% less damage and can't be pushed. It comes back at your next turn start.",
		Group.LIGHT: ["20% less instead.", {Weapons.Type.SWORD: "25% when your condition is met.", Weapons.Type.SPEAR: "Your opportunity attacks deal +2 while Braced."}],
		Group.HEAVY: ["20% less instead.", {Weapons.Type.AXE: "25% when your condition is met.", Weapons.Type.MACE: "The first enemy that hits you in melee each round is pushed 1 tile."}],
		Group.RANGED: ["+1 range while Braced.", {Weapons.Type.BOW: "20% less when your condition is met."}],
		Group.STAFF: ["Spells you cast while Braced deal +2.", {0: "+2 more when your condition is met."}]},
	GUARDIAN: {"core": "When an enemy's melee attack hits an ally next to you, you take 40% of the damage and the ally 60%. Your share hits your own Armor first.",
		Group.LIGHT: ["Allies within 2 tiles.", {Weapons.Type.SPEAR: "Allies within 3 tiles."}],
		Group.HEAVY: ["You take half.", {Weapons.Type.MACE: "The attacker is pushed 1 tile."}],
		Group.RANGED: ["Ranged hits on the ally count too: you take 30% of them.", {}],
		Group.STAFF: ["Enemy spells on the ally count too: you take 30% of them.", {}]},
	GRUDGE: {"core": "At your turn start, gain +2 damage for each Armor Shred or Fracture stack enemies put on you since your last turn, up to +6, until your turn ends.",
		Group.LIGHT: ["Up to +4.", {Weapons.Type.DAGGER: "+1 more from behind."}],
		Group.HEAVY: ["Only your first landed hit each turn, but up to +8.", {Weapons.Type.AXE: "+2 more when your condition is met.", Weapons.Type.MACE: "At +4 or more, that hit pushes 1 tile."}],
		Group.RANGED: ["Only your first shot each turn.", {Weapons.Type.BOW: "+2 more when your condition is met."}],
		Group.STAFF: ["Only your first spell each turn, up to +4.", {0: "+2 more when your condition is met."}]},
	GATE: {"core": "An opportunity attack you land deals +2 and leaves the target Slow II until its next turn starts.",
		Group.LIGHT: ["An enemy that steps next to you also draws it.", {Weapons.Type.SPEAR: "It reaches 2 tiles."}],
		Group.HEAVY: ["Slow II lasts through its next turn.", {Weapons.Type.AXE: "It hits every enemy next to you.", Weapons.Type.MACE: "It pushes the target 1 tile."}],
		Group.RANGED: ["An enemy that walks to 2 tiles from you draws a shot, once a round.", {}],
		Group.STAFF: ["Your spells deal +2 to Slow II enemies.", {0: "+2 more when your condition is met."}]},
	LODESTONE: {"core": "When an enemy uses a skill or spell on you or your tile, restore 4 Magic Barrier. The first enemy skill or spell to hit you each round deals 20% less.",
		Group.LIGHT: ["Also restore 3 Physical Armor.", {Weapons.Type.SWORD: "2 more of each when your condition is met."}],
		Group.HEAVY: ["30% less instead.", {Weapons.Type.AXE: "Skills and spells on allies next to you count too."}],
		Group.RANGED: ["Restore 6 Magic Barrier.", {Weapons.Type.BOW: "2 more when your condition is met."}],
		Group.STAFF: ["Restore 6, and your next spell deals +2.", {0: "+2 more when your condition is met."}]},
	SHIELDWALL: {"core": "When you use a skill or spell, allies within 2 tiles restore 4 Physical Armor and you restore 2, up to max.",
		Group.LIGHT: ["Radius 3.", {Weapons.Type.SWORD: "2 more when your condition is met.", Weapons.Type.SPEAR: "Radius 4."}],
		Group.HEAVY: ["6 Physical Armor.", {Weapons.Type.AXE: "Allies next to you restore 3 more."}],
		Group.RANGED: ["Radius 4.", {Weapons.Type.BOW: "2 more when your condition is met."}],
		Group.STAFF: ["Restores Magic Barrier instead, to the 2 nearest allies.", {0: "2 more when your condition is met."}]},
	SPRING: {"core": "When you start a charged skill or spell, you may wind it up (WIND, or K): 3 more ticks for +30% damage. Any damage you take while it charges removes the bonus, but the ticks stay.",
		Group.LIGHT: ["2 more ticks for +25% instead.", {Weapons.Type.DAGGER: "You are Obscured I while it charges."}],
		Group.STAFF: ["As the core.", {0: "+40% instead when your condition is met."}]},
	SPILL: {"core": "When your skill or spell drops an enemy, the damage past its HP, up to 10, hits the nearest other unit within 3 tiles. That can be an ally.",
		Group.LIGHT: ["A weapon attack's drop spills too, up to 6, on enemies only.", {}],
		Group.STAFF: ["The spill also leaves your school's ground on that tile.", {0: "Up to 14 when your condition is met."}]},
	SMOLDER: {"core": "A skill or spell that damages an enemy Torments it: 4% of its max HP (at least 2) as magic damage at the start of its next 2 turns. Being Wet I ends it.",
		Group.LIGHT: ["Your first landed weapon attack each turn Torments too, for 3% (at least 1).", {}],
		Group.STAFF: ["As the core.", {0: "6% when your condition is met."}]},
	LONGSHOT: {"core": "Skills and spells deal +20% to targets 4 or more tiles away, and 20% less within 2.",
		Group.LIGHT: ["Within 2 tiles, skills deal only 10% less, and weapon attacks deal +10%.", {}],
		Group.STAFF: ["As the core.", {0: "+1 skill range when your condition is met."}]},
	GROUNDREAD: {"core": "Your magic's condition is met when your school's ground is on the target's tile or any tile next to it.",
		Group.LIGHT: ["Your weapon's condition is also met when the target stands on one of your schools' ground.", {}],
		Group.STAFF: ["Your own tile's ground counts too.", {}]},
	REPRISAL: {"core": "Each hit your Magic Barrier fully absorbs gives a Ward stack, up to 3. Your next skill or spell spends them all for +2 damage each. A hit that reaches your HP clears them.",
		Group.LIGHT: ["Physical hits your Physical Armor fully absorbs count too.", {}],
		Group.STAFF: ["Each stack spent also restores 1 Magic Barrier.", {}]},
	QUICK: {"core": "Your Instants cost 1 less AP as reactions, and 1 more on your own turn.",
		Group.LIGHT: ["Your opportunity attacks deal +3.", {}],
		Group.STAFF: ["A reaction that lands leaves your school's ground on the target's tile.", {0: "Also on the tiles next to it when your condition is met."}]},
	SPECTRUM: {"core": "A skill or spell of a school you haven't used this turn deals +4. One of a school you already used this turn deals 20% less.",
		Group.LIGHT: ["A weapon attack counts as its own school.", {}],
		Group.STAFF: ["Your basic spell counts as your staff's school.", {0: "+6 instead when your condition is met."}]},
	CONCORD: {"core": "When your skill or item active heals, restores or cleanses an ally within 3 tiles, you and that ally each deal +2 on your next skill or spell, until your next turn.",
		Group.LIGHT: ["The bonus applies to weapon attacks too.", {}],
		Group.STAFF: ["As the core.", {0: "+3 when your condition is met."}]},
	SHATTER: {"core": "A skill or spell that lands on an enemy with 3 or more Fracture spends 3 of them: every other enemy within 1 tile of it takes 6 magic damage and gains 1 Fracture.",
		Group.LIGHT: ["As the core.", {Weapons.Type.DAGGER: "A Dagger attack from behind sets it off at 2 stacks."}],
		Group.STAFF: ["On a Tempest staff it reaches 2 tiles.", {}]},
	OVERFLOW: {"core": "When a pip would be lost to a full Battery, your next skill or spell deals +3 instead, stacking to +9. Going Down with this item makes your Rupture 1 tile wider.",
		Group.LIGHT: ["A pip lost this way also gives +1 Move this turn.", {}],
		Group.STAFF: ["As the core.", {0: "+4 a stack when your condition is met."}]},
	WINDSTEP: {"core": "After you use a skill or spell, your next 2 tiles of walking this turn cost no AP, if the walk ends farther from the nearest enemy than it began.",
		Group.LIGHT: ["The walk must end next to an enemy instead.", {}],
		Group.STAFF: ["As the core.", {}]},
	OPENER: {"core": "Your landed weapon attack Sets the target until your next turn: the first ally attack on it has Advantage, the first two when your condition was met. Your weapon attacks deal 3 less.",
		Group.LIGHT: ["Always the first two, condition or not.", {}],
		Group.HEAVY: ["Sets every enemy the attack hit.", {}],
		Group.RANGED: ["That ally attack also ignores Disadvantage from an adjacent enemy.", {}],
		Group.STAFF: ["Your spells Set instead, and the first ally spell makes the target save with Disadvantage.", {}]},
	SANDGLASS: {"core": "Your landed weapon attack lowers the target's SPD by 2 until its next turn starts, so it acts later.",
		Group.LIGHT: ["Your first landed hit each turn lowers it by 3.", {0: "4 when your condition is met."}],
		Group.HEAVY: ["Every other enemy the attack hit loses 1 too.", {}],
		Group.RANGED: ["A target at your maximum range loses 3.", {}],
		Group.STAFF: ["Your spells do it instead, only when they land.", {0: "3 when your condition is met."}]},
	WIDE: {"core": "Your area skills and spells get +1 radius, and allies inside take no damage from them. They deal 3 less.",
		Group.LIGHT: ["Your Spear line passes through allies without hurting them.", {}],
		Group.HEAVY: ["Your Axe swing spares allies.", {}],
		Group.RANGED: ["Your Crossbow bolt passes through allies. A Bow's skills get +1 range.", {}],
		Group.STAFF: ["As the core.", {}]},
	DROVER: {"core": "Your landed weapon attack pulls the target 1 tile toward you after the damage, if the tile is free.",
		Group.LIGHT: ["As the core.", {}],
		Group.HEAVY: ["As the core.", {Weapons.Type.AXE: "Pulls every enemy the swing hit."}],
		Group.RANGED: ["Pulls 2 tiles.", {}],
		Group.STAFF: ["Your basic spell pulls the target onto your school's ground next to it, if there is some.", {}]},
	LANTERN: {"core": "Aura 2: when an enemy uses a skill or spell on you or an ally in the aura, that unit restores 4 Armor (physical) or 4 Barrier (magic) first. Once a round per unit.",
		Group.LIGHT: ["Radius 2, 4.", {}],
		Group.HEAVY: ["Radius 1, 8.", {}],
		Group.RANGED: ["Radius 3, 3.", {}],
		Group.STAFF: ["Radius 2: 6 Barrier and 2 Armor.", {}]},
	HORN: {"core": "The first enemy you hit each turn is Hunted until your next turn. Allies' hits on it deal +1 for each hit already landed on it, up to +3. An action that hits several counts once. Your weapon attacks deal 2 less.",
		Group.LIGHT: ["Your own hit counts as 2.", {}],
		Group.HEAVY: ["Up to +4.", {}],
		Group.RANGED: ["Allies get +1 range against the Hunted.", {}],
		Group.STAFF: ["Allies' spells on it deal +1 more.", {}]},
	PENNANT: {"core": "Aura 2: when an enemy skill puts a bad status on you or an ally in the aura, that unit's next weapon attack deals +2. Still blocks the status, so it never fires.",
		Group.LIGHT: ["That attack also costs 1 less AP.", {}],
		Group.HEAVY: ["That attack also adds 1 Armor Shred.", {}],
		Group.RANGED: ["That attack also gets +2 range.", {}],
		Group.STAFF: ["Instead, the unit's next spell charges 10% faster.", {}]},
	OATH: {"core": "When an enemy's landed hit damages an ally next to you, you take 25% of it, of the same type, and the ally takes the rest.",
		Group.LIGHT: ["Allies next to you.", {}],
		Group.HEAVY: ["Allies within 2.", {}],
		Group.RANGED: ["Allies within 3.", {}],
		Group.STAFF: ["Magic damage only, but 40%.", {}]},
	COURIER: {"core": "When you Pass Energy to an ally, it starts its next turn with +1 AP, up to its max.",
		Group.LIGHT: ["It also gets +1 Move that turn.", {}],
		Group.HEAVY: ["It also restores 4 Armor at once.", {}],
		Group.RANGED: ["Its next weapon attack also gets +1 range.", {}],
		Group.STAFF: ["As the core.", {}]},
}

## The unit an echo is resolving for: its condition counts as met (Rules.weapon_condition), and a light weapon's echo can't miss (Rules.resolve_attack).
## The tag of the _resolve now running ("" own action, "cast", "reaction" for an opportunity attack, "cleave", "echo").
static var tag_now := ""
static var echo_unit: Object = null
static var echo_sure := false
static var echo_condition := false
static var echo_push := 0

# --- Who is holding what -------------------------------------------------------------------------------------

static func has(u: Unit, id: StringName) -> bool:
	if u == null:
		return false
	for p in u.item_passives:
		if p.id == id:
			return true
	return false

static func family(u: Unit) -> int:
	var w = u.weapon_for(null)
	return w.weapon_type if w != null else Weapons.Type.NONE

static func group(u: Unit) -> int:
	return GROUP_OF.get(family(u), Group.NONE)

static func is_weapon_attack(u: Unit, a: Ability) -> bool:
	var w = u.weapon_for(a)
	return w != null and a != null and w.ability == a

static func is_skill(a: Ability) -> bool:
	return a.get("skill_id") != null or a.get("spell_id") != null

## A magic blow: a spell or a staff's basic spell. An item's active is never one.
static func is_spell(a: Ability) -> bool:
	return a.damage_type == Ability.DamageType.MAGICAL and a.item_effect == &""

static func _cond(battle: Object, u: Unit, target: Unit, a: Ability) -> bool:
	return target != null and Rules.weapon_condition(u, target, a, battle.units if battle != null else []) != ""

static func _stacks(u: Unit, key: StringName) -> int:
	return int(u.item_state.get(key, 0))

static func _enemies(battle: Object, u: Unit) -> Array:
	var out: Array = []
	for e: Unit in battle.units:
		if e.side != u.side and e.is_alive() and not e.is_down():
			out.append(e)
	return out

static func _primed(u: Unit) -> bool:
	return has(u, EMBER) and u.item_state.has(&"ember")

## What spends a lit Ember Edge: a weapon attack, or on a staff any spell.
static func _ember_consumer(u: Unit, a: Ability) -> bool:
	return is_spell(a) if group(u) == Group.STAFF else is_weapon_attack(u, a)

# --- Card ----------------------------------------------------------------------------------------------------

## The card's lines: the core, then the live group line and twist. `weapon_type` -1 shows every group, for the catalog.
static func card_lines(id: StringName, weapon_type: int = -1) -> Array[String]:
	var card: Dictionary = CARDS[id]
	var lines: Array[String] = [card["core"]]
	var groups: Array = [GROUP_OF.get(weapon_type, Group.NONE)] if weapon_type >= 0 else [Group.LIGHT, Group.HEAVY, Group.RANGED, Group.STAFF]
	for g: int in groups:
		if not card.has(g):
			continue
		var row: Array = card[g]
		var line := "%s: %s" % [GROUP_NAMES[g], row[0]]
		var twists: Dictionary = row[1]
		if twists.has(0):
			line += " " + String(twists[0])
		elif weapon_type >= 0 and twists.has(weapon_type):
			line += " " + String(twists[weapon_type])
		elif weapon_type < 0:
			for fam: int in GROUP_FAMILIES[g]:
				if twists.has(fam):
					line += " %s: %s" % [Weapons.type_name(fam), twists[fam]]
		lines.append(line)
	return lines

# --- Damage --------------------------------------------------------------------------------------------------

## What a blow on an enemy deals after these items: stacks, a primed Ember Edge, the Crown, a Brazier on a staff. Battle._resolve calls it per victim.
## `amount` is already scaled for a cleave or an echo; `scale` is that fraction, so the flat bonuses shrink with it. `tier` is the cast's tier.
static func damage(battle: Object, user: Unit, v: Unit, a: Ability, amount: int, scale := 1.0, tier := 1) -> int:
	if user == null or amount <= 0 or v.side == user.side:
		return amount
	var g := group(user)
	var weapon_attack := is_weapon_attack(user, a)
	var spell := is_spell(a)
	var add := 0
	var mult := 1.0
	var mage := _mage_damage(battle, user, v, a)
	add += int(mage[0])
	mult += float(mage[1])
	if has(user, FURY) and _focused_on(user, v):
		add += 2 * _stacks(user, &"fury")
	if has(user, REAPER):
		add += _stacks(user, &"reaper")
	if _primed(user) and _ember_consumer(user, a):
		if g == Group.STAFF:
			add += 6 + (2 if _cond(battle, user, v, a) else 0)
		else:
			add += 6 + (2 if family(user) == Weapons.Type.SWORD else 0)
	if has(user, SURGE):
		if not weapon_attack and (is_skill(a) or spell) and _big_cast(a, tier):
			mult += 0.35 if g == Group.STAFF and _cond(battle, user, v, a) else 0.25
		elif weapon_attack and user.item_state.has(&"surge_lit"):
			add += 2
	if has(user, BRAZIER) and g == Group.STAFF and spell and Grid.distance(user.cell, v.cell) <= _brazier(battle, user, v)[0]:
		add += 2 if _cond(battle, user, v, a) else 1
	add += _tank_damage(battle, user, v, a)
	add += _support_damage(user, v, a)
	mult += float(Tuning.VULNERABLE_PERCENT.get(v.status_in(&"vulnerable"), 0.0))   # counts toward BONUS_PERCENT_MAX
	# Power budget: the bonus at most doubles the hit and stays under BONUS_FLAT_MAX with worn flat damage; percent under BONUS_PERCENT_MAX.
	var room := mini(Tuning.BONUS_FLAT_MAX - maxi(user.gear_damage, 0), roundi(amount / maxf(scale, 0.01)))
	if add > room:
		add = maxi(room, 0)
	mult = minf(mult, 1.0 + Tuning.BONUS_PERCENT_MAX)
	return maxi(roundi((amount + add * scale) * mult), 0)

## Spellsurge Crown: the cast's Energy cost, its tier included and before any discount, is 2 or more.
static func _big_cast(a: Ability, tier: int) -> bool:
	return a.energy_cost_for_tier(tier) >= 2

## Focus Engine: `v` is the enemy `user`'s stacks are on.
static func _focused_on(user: Unit, v: Unit) -> bool:
	return user.item_state.get(&"focus_target") == v

# --- A landed hit --------------------------------------------------------------------------------------------

## A blow by `user` landed on enemy `v` and did damage (ItemEffects.on_landed_hit). Rows for what the fight should show.
## `main`: the blow is the unit's own action, not a cleave or an echo, which build no stacks. `primary`: `v` is that action's
## target, so an action that hits several enemies counts once for the counters (Focus, Stormcoil).
static func on_hit(battle: Object, user: Unit, v: Unit, a: Ability, main := true, primary := true) -> Array:
	var rows: Array = []
	if user.item_passives.is_empty() or not main:
		return rows
	var g := group(user)
	var fam := family(user)
	var c := _cond(battle, user, v, a)
	var spell := is_spell(a)
	var dropped := not v.is_alive() or v.is_down()
	if has(user, FURY) and primary and (g != Group.STAFF or spell):
		_focus(user, v, g, c, dropped)
	if has(user, SUNDER) and v.is_alive():
		var n := 1
		match g:
			Group.LIGHT:
				if not user.item_state.has(&"sunder_first"):
					user.item_state[&"sunder_first"] = true
					n = 3 if c else 2
			Group.HEAVY:
				n = 2 if fam == Weapons.Type.MACE and c else 1
			Group.RANGED, Group.STAFF:
				n = 2 if c else 1
		var cap := 5 if g == Group.HEAVY else 4
		var turns := 3 if g == Group.RANGED else 2
		_sunder(v, n, cap, turns, g == Group.STAFF and spell)
		if fam == Weapons.Type.AXE:
			for e: Unit in _enemies(battle, user):
				if e != v and Grid.distance(e.cell, user.cell) == 1:
					_sunder(e, 1, cap, turns, false)
	if _primed(user) and _ember_consumer(user, a) and v.is_alive():
		if g == Group.HEAVY:
			v.add_shred(2 if fam == Weapons.Type.AXE and c else 1)
		elif g == Group.STAFF:
			_add_fracture(v, 1)
	if has(user, COIL) and primary and (g != Group.STAFF or spell):
		var every := 2 if g == Group.HEAVY else 3
		var double := g == Group.RANGED and c or fam == Weapons.Type.DAGGER and Rules.is_behind(user, v)
		var hits := _stacks(user, &"coil") + (2 if double else 1)
		var charges := _stacks(user, &"coil_charges")
		while hits >= every and charges < COIL_MAX:
			hits -= every
			charges += 1
		if charges >= COIL_MAX:
			hits = 0
		if charges > 0 and not _arc_targets(battle, user, v).is_empty():
			charges -= 1
			rows.append_array(_arcs(battle, user, v))
		user.item_state[&"coil"] = hits
		user.item_state[&"coil_charges"] = charges
	if has(user, REAPER) and dropped:
		rows.append_array(_reap(battle, user, v, a))
	rows.append_array(_tank_on_hit(battle, user, v, a, primary))
	rows.append_array(_mage_on_hit(battle, user, v, a, primary))
	rows.append_array(_support_on_hit(battle, user, v, a, primary))
	return rows

const FOCUS_MAX := 4
const COIL_MAX := 2
const REAPER_MAX := 4

## Focus Engine: a landed hit on the focused enemy adds stacks; on another enemy it starts again (ranged keeps half). A drop ends it.
static func _focus(user: Unit, v: Unit, g: int, c: bool, dropped: bool) -> void:
	var stacks := _stacks(user, &"fury")
	var last: Variant = user.item_state.get(&"focus_target")
	if last != v:
		if last is Unit and is_instance_valid(last):
			(last as Unit).item_state.erase(&"focused")
		stacks = stacks / 2 if g == Group.RANGED else 0
	var gain := 1
	match g:
		Group.LIGHT:
			if not user.item_state.has(&"fury_first"):
				user.item_state[&"fury_first"] = true
				gain = 3 if c else 2
		Group.HEAVY, Group.STAFF:
			gain = 2 if c else 1
	if dropped:
		user.item_state.erase(&"focus_target")
		user.item_state[&"fury"] = 0
		v.item_state.erase(&"focused")
		return
	stacks = mini(stacks + gain, FOCUS_MAX)
	user.item_state[&"focus_target"] = v
	user.item_state[&"fury"] = stacks
	v.item_state[&"focused"] = stacks

static func _sunder(v: Unit, n: int, cap: int, turns: int, saves: bool) -> void:
	if v.has_status(Tuning.STATUS_STILL):
		return
	var key := &"sunder_save" if saves else &"sunder_ac"
	v.item_state[key] = mini(_stacks(v, key) + n, cap)
	v.item_state[&"sunder_turns"] = maxi(_stacks(v, &"sunder_turns"), turns)

static func _add_fracture(v: Unit, stacks: int) -> void:
	if v.has_status(Tuning.STATUS_STILL):
		return
	v.fracture_stacks = mini(v.fracture_stacks + stacks, Tuning.MAX_STACKS)
	v.fracture_fed = true

## Who Stormcoil's arcs from `v` would hit, nearest enemy first.
static func _arc_targets(battle: Object, user: Unit, v: Unit) -> Array:
	var fam := family(user)
	var reach := 4 if fam == Weapons.Type.SPEAR or group(user) == Group.RANGED else 3
	var most := 3
	if fam == Weapons.Type.AXE:
		reach = 2
		most = 99
	var near: Array = []
	for e: Unit in _enemies(battle, user):
		if e != v and Grid.distance(e.cell, v.cell) <= reach:
			near.append(e)
	near.sort_custom(func(x: Unit, y: Unit) -> bool: return Grid.distance(x.cell, v.cell) < Grid.distance(y.cell, v.cell))
	return near.slice(0, most)

## Stormcoil's arcs from the target, spending one stored charge.
static func _arcs(battle: Object, user: Unit, v: Unit) -> Array:
	var rows: Array = []
	var g := group(user)
	var fam := family(user)
	var dmg := 4 if g == Group.RANGED else (6 if g == Group.STAFF else 5)
	var near := _arc_targets(battle, user, v)
	var tempest := g == Group.STAFF and user.weapon_for(null).school == &"tempest"
	if not near.is_empty():
		battle.log_message.emit("%s's Stormcoil arcs" % user.unit_name)
	for e: Unit in near:
		var row: Dictionary = battle._apply_damage(null, e, dmg + (3 if tempest and e.has_status(Tuning.STATUS_WET) else 0), {}, Ability.DamageType.MAGICAL)
		row["tier_word"] = "ARC"
		rows.append(row)
		if g == Group.STAFF and e.is_alive():
			e.add_status(Tuning.STATUS_WET, Tuning.GROUND_STATUS_TURNS)
		if fam == Weapons.Type.MACE and e.is_alive():
			var bump: Dictionary = battle._push(user, e, row)
			if not bump.is_empty():
				rows.append(bump)
	return rows

## Reaper's Meter: a drop.
static func _reap(battle: Object, user: Unit, v: Unit, a: Ability) -> Array:
	var rows: Array = []
	user.item_state[&"reaper"] = mini(_stacks(user, &"reaper") + 1, REAPER_MAX)
	battle.log_message.emit("%s's Reaper's Meter: %d" % [user.unit_name, _stacks(user, &"reaper")])
	if not user.item_state.has(&"reap_ap") and ap_room(user) >= 1.0:
		user.item_state[&"reap_ap"] = true
		user.ap = minf(user.ap + 1.0, user.max_ap)
		note_ap(user, 1.0)
	var fam := family(user)
	match group(user):
		Group.LIGHT:
			user.item_state[&"reap_move"] = _stacks(user, &"reap_move") + 1
			if fam == Weapons.Type.SPEAR:
				user.item_state[&"reap_reach"] = 1
			elif fam == Weapons.Type.DAGGER:
				user.add_status(Tuning.STATUS_OBSCURED, 1)
		Group.HEAVY:
			var nearest: Unit = null
			for e: Unit in _enemies(battle, user):
				if e != v and (nearest == null or Grid.distance(e.cell, v.cell) < Grid.distance(nearest.cell, v.cell)):
					nearest = e
			if nearest != null:
				nearest.add_shred(2 if fam == Weapons.Type.AXE and _cond(battle, user, v, a) else 1)
				if fam == Weapons.Type.MACE:
					var row := {"unit": nearest, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": nearest.hp, "report": {}}
					var bump: Dictionary = battle._push(user, nearest, row)
					rows.append(bump if not bump.is_empty() else row)
	return rows

# --- After an action -----------------------------------------------------------------------------------------

## Battle._resolve, once a player's or enemy's own action is done (not a reaction, a cleave or an echo): Ember Edge, Cleaver Teeth, Twinstrike.
static func after_action(battle: Object, user: Unit, a: Ability, victims: Array, cell: Vector2i, tier := 1) -> void:
	if _stacks(user, &"concord") > 0 and (_magic_act(user, a) or user.item_state.has(&"concord_weapon") and is_weapon_attack(user, a)):
		user.item_state.erase(&"concord")
		user.item_state.erase(&"concord_weapon")
	if user.item_state.has(&"pennant") and (is_weapon_attack(user, a) if int(user.item_state[&"pennant"]) != Group.STAFF else is_spell(a)):
		user.item_state.erase(&"pennant")
		user.item_state.erase(&"pennant_seen")
	if is_weapon_attack(user, a):
		user.item_state.erase(&"courier_range")
	if user.item_passives.is_empty() or not user.is_alive() or battle.state == battle.State.ENDED:
		return
	_mage_after(battle, user, a, cell)
	var weapon_attack := is_weapon_attack(user, a)
	var g := group(user)
	if has(user, SURGE) and (g == Group.LIGHT or g == Group.HEAVY):
		if weapon_attack:
			user.item_state.erase(&"surge_lit")
		elif is_skill(a) and _big_cast(a, tier):
			user.item_state[&"surge_lit"] = true
	if has(user, SHIELDWALL) and not weapon_attack and (is_skill(a) or is_spell(a)):
		_shieldwall(battle, user, cell)
	if weapon_attack:
		user.item_state[&"anvil_used"] = true
	if has(user, GRUDGE) and _stacks(user, &"grudge") > 0 and (g == Group.RANGED and weapon_attack or g == Group.STAFF and is_spell(a)):
		user.item_state[&"grudge_used"] = true
	if is_spell(a):
		user.item_state.erase(&"lode_spell")
	if has(user, EMBER):
		if user.item_state.has(&"ember") and _ember_consumer(user, a):
			user.item_state.erase(&"ember")
			user.item_state[&"ember_used"] = true
		elif not weapon_attack and is_skill(a) and not user.item_state.has(&"ember_used"):
			user.item_state[&"ember"] = true
			battle.log_message.emit("%s's Ember Edge is lit" % user.unit_name)
	if not weapon_attack:
		return
	if family(user) == Weapons.Type.CROSSBOW and user.moved:
		user.item_state[&"reap_xbow_used"] = true
	var target: Unit = battle.unit_at(cell)
	if target == null or target.side == user.side:
		target = null
		for v: Unit in victims:
			if v.side != user.side:
				target = v
				break
	if target == null:
		return
	if has(user, CLEAVER):
		_cleave(battle, user, a, victims, target, cell)
	var first := not user.item_state.has(&"attacked")
	user.item_state[&"attacked"] = true
	if has(user, TWIN) and first and battle.state != battle.State.ENDED:
		_twin(battle, user, a, target, cell)

static func _cleave(battle: Object, user: Unit, a: Ability, victims: Array, target: Unit, cell: Vector2i) -> void:
	var picked := cleave_targets(_enemies(battle, user), user, a, victims, cell)
	var extra: Array = picked[0]
	if extra.is_empty():
		return
	var scales := {}
	for e: Unit in extra:
		scales[e] = picked[1]
	battle.log_message.emit("%s's Cleaver Teeth bite on" % user.unit_name)
	battle._resolve(user, a, extra, cell, "cleave", scales)

## [the enemies Cleaver Teeth would hit, their share]. `enemies`: the living hostiles; `victims`: who the attack already hit.
static func cleave_targets(enemies: Array, user: Unit, a: Ability, victims: Array, cell: Vector2i) -> Array:
	var fam := family(user)
	var dir := (cell - user.cell).clampi(-1, 1)
	var extra: Array = []
	var scale := 0.4
	var pool: Array = []
	for e: Unit in enemies:
		if not victims.has(e):
			pool.append(e)
	var next_to := func(c: Vector2i, most: int) -> Array:
		var out: Array = []
		for e: Unit in pool:
			if Grid.distance(e.cell, c) == 1 and out.size() < most:
				out.append(e)
		return out
	var at := func(c: Vector2i) -> Array:
		var out: Array = []
		for e: Unit in pool:
			if e.cell == c:
				out.append(e)
		return out
	match fam:
		Weapons.Type.SWORD:
			extra = next_to.call(cell, 2)
		Weapons.Type.SPEAR:
			extra = at.call(user.cell + dir * (Rules.range_of(user, a) + 1))   # the line already hits every tile up to its range
			scale = 0.5
		Weapons.Type.DAGGER:
			for e: Unit in pool:
				if Grid.distance(e.cell, cell) == 1 and Grid.distance(e.cell, user.cell) == 1:
					extra = [e]
					break
		Weapons.Type.AXE:
			extra = next_to.call(user.cell, 99)
		Weapons.Type.MACE:
			extra = next_to.call(user.cell, 99)
			scale = 0.3
		Weapons.Type.BOW:
			extra = at.call(cell + dir)
		Weapons.Type.CROSSBOW:
			for e: Unit in pool:
				if Grid.distance(e.cell, cell) <= 1:
					extra.append(e)
		Weapons.Type.STAFF:
			extra = next_to.call(cell, 99)
		_:
			extra = next_to.call(cell, 1)
	return [extra, scale]

static func _twin(battle: Object, user: Unit, a: Ability, target: Unit, cell: Vector2i) -> void:
	var fam := family(user)
	var g := group(user)
	var go := _stacks(user, &"walked") >= 2
	if fam == Weapons.Type.BOW:
		go = go or Grid.distance(user.cell, cell) >= Rules.range_of(user, a)
	elif fam == Weapons.Type.CROSSBOW:
		go = not user.moved
	if not go:
		return
	var list: Array = []
	var scale := 0.5 if g == Group.HEAVY or g == Group.STAFF else (0.4 if g == Group.RANGED else 0.6)
	var alive := target.is_alive() and not target.is_down()
	match fam:
		Weapons.Type.SPEAR:
			for e: Unit in _enemies(battle, user):
				if e != target and Rules.legal_aim(user, a, user.cell, e.cell, true):
					list = [e]
					break
			if list.is_empty() and alive:
				list = [target]
		Weapons.Type.AXE:
			for e: Unit in _enemies(battle, user):
				if Grid.distance(e.cell, user.cell) == 1:
					list.append(e)
		Weapons.Type.MACE:
			if alive:
				list.append(target)
			for e: Unit in _enemies(battle, user):
				if e != target and Grid.distance(e.cell, target.cell) == 1:
					list.append(e)
		Weapons.Type.STAFF:
			for e: Unit in _enemies(battle, user):
				if e != target and Grid.distance(e.cell, cell) == 1:
					list = [e]
					break
		_:
			if alive:
				list = [target]
	if list.is_empty():
		return
	var scales := {}
	for e: Unit in list:
		scales[e] = scale
	echo_unit = user
	echo_sure = g == Group.LIGHT
	echo_condition = fam == Weapons.Type.DAGGER
	echo_push = 1 if fam == Weapons.Type.MACE else 0
	battle.log_message.emit("%s strikes again" % user.unit_name)
	var aim: Vector2i = list[0].cell
	battle._resolve(user, a, list, aim, "echo", scales)
	echo_unit = null
	echo_sure = false
	echo_condition = false
	echo_push = 0
	if fam == Weapons.Type.STAFF:
		var ground: Array = Weapons.SCHOOL_GROUND.get(user.weapon_for(a).school, [])
		if not ground.is_empty():
			battle.field.apply(ground[0], [aim])
			battle._ground_changed()

# --- A unit's own turn ---------------------------------------------------------------------------------------

## Battle._begin_turn, once the unit's turn state is reset: its sunder stacks tick down, and enemy Braziers burn it. Rows for ground_hurt.
static func on_turn_start(battle: Object, unit: Unit) -> Array:
	var rows: Array = []
	_tank_turn_start(battle, unit)
	_support_turn_start(battle, unit)
	rows.append_array(_mage_turn_start(battle, unit))
	if unit.item_state.has(&"sunder_turns"):
		var left := _stacks(unit, &"sunder_turns") - 1
		if left <= 0:
			for key: StringName in [&"sunder_turns", &"sunder_ac", &"sunder_save"]:
				unit.item_state.erase(key)
		else:
			unit.item_state[&"sunder_turns"] = left
	var best := 0
	for w: Unit in battle.units:
		if w.side == unit.side or not w.is_alive() or w.is_down() or not has(w, BRAZIER):
			continue
		var aura := _brazier(battle, w, unit)
		if Grid.distance(w.cell, unit.cell) <= aura[0]:
			best = maxi(best, aura[1])
	if best > 0:
		battle.log_message.emit("%s is scorched by a Radiant Brazier" % unit.unit_name)
		var row: Dictionary = battle._apply_damage(null, unit, best, {}, Ability.DamageType.MAGICAL)
		row["tier_word"] = "BRAZIER"
		rows.append(row)
	return rows

## [radius, damage] of `w`'s Brazier on `unit`.
static func _brazier(battle: Object, w: Unit, unit: Unit) -> Array:
	var radius := 2
	var dmg := 3
	match family(w):
		Weapons.Type.SPEAR:
			radius = 3
			dmg = 2
		Weapons.Type.DAGGER:
			radius = 1
			dmg = 5
		Weapons.Type.AXE, Weapons.Type.MACE:
			radius = 1
			dmg = 5
		Weapons.Type.BOW, Weapons.Type.CROSSBOW:
			radius = 3
			dmg = 2
	match family(w):
		Weapons.Type.AXE:
			var others := 0
			for e: Unit in _enemies(battle, w):
				if e != unit and Grid.distance(e.cell, w.cell) <= radius:
					others += 1
			dmg += mini(others, 3)
		Weapons.Type.MACE:
			if Rules.back_blocked(w, unit, battle.units):
				dmg += 2
		Weapons.Type.BOW:
			var bow = w.weapon_for(null)
			if bow.ability != null and Grid.distance(w.cell, unit.cell) >= Rules.range_of(w, bow.ability):
				dmg += 2
		Weapons.Type.CROSSBOW:
			if unit.height < w.height:
				dmg += 2
	return [radius, dmg]

## Unit.pay_walk: tiles walked this turn, for Twinstrike Bracer.
static func on_walk(u: Unit, tiles: int) -> void:
	if u.item_passives.is_empty():
		return
	u.item_state[&"walked"] = _stacks(u, &"walked") + tiles

## Unit.go_down: Reaper's Meter loses every stack.
static func on_down(u: Unit) -> void:
	u.item_state.erase(&"reaper")

# --- Numbers Rules and Unit read -----------------------------------------------------------------------------

static func range_bonus(u: Unit, a: Ability) -> int:
	if u == null or a == null:
		return 0
	var bonus := 0
	if is_weapon_attack(u, a):
		if int(u.item_state.get(&"pennant", -1)) == Group.RANGED:
			bonus += 2
		bonus += _stacks(u, &"courier_range")
	if has(u, WIDE) and family(u) == Weapons.Type.BOW and is_skill(a) and not is_weapon_attack(u, a):
		bonus += 1
	if u.item_passives.is_empty():
		return bonus
	var fam := family(u)
	if is_weapon_attack(u, a):
		if has(u, REAPER):
			bonus += _stacks(u, &"reap_reach")
			if group(u) == Group.RANGED and _stacks(u, &"reaper") >= 3:
				bonus += 1
		if _primed(u):
			if fam == Weapons.Type.SPEAR:
				bonus += 1
			elif group(u) == Group.RANGED:
				bonus += 2
	elif has(u, SURGE) and group(u) == Group.RANGED and is_skill(a):
		bonus += 1
	if braced(u) and group(u) == Group.RANGED and is_weapon_attack(u, a):
		bonus += 1
	return bonus

## Percent points to hit: Reaper's Meter on a Bow, Sundering Chain stacks on the target.
static func accuracy(attacker: Unit, target: Unit) -> int:
	var total := 0
	if attacker != null and has(attacker, REAPER) and _stacks(attacker, &"reaper") >= 3 and family(attacker) == Weapons.Type.BOW:
		total += 10
	if target != null:
		total += 5 * _stacks(target, &"sunder_ac")
	return total

static func save_penalty(target: Unit) -> int:
	return _stacks(target, &"sunder_save") if target != null else 0

static func ap_discount(u: Unit, a: Ability) -> float:
	var off := 1.0 if _primed(u) and group(u) == Group.LIGHT and is_weapon_attack(u, a) else 0.0
	if int(u.item_state.get(&"pennant", -1)) == Group.LIGHT and is_weapon_attack(u, a):
		off += 1.0
	off -= instant_shift(u, a)
	return minf(off, ap_room(u)) if off > 0.0 else off

## Power budget: AP item effects can still give `u` this turn (Tuning.ITEM_AP_PER_TURN, less what they already gave).
static func ap_room(u: Unit) -> float:
	return maxf(Tuning.ITEM_AP_PER_TURN - float(u.item_state.get(&"ap_given", 0.0)), 0.0)

static func note_ap(u: Unit, n: float) -> void:
	u.item_state[&"ap_given"] = float(u.item_state.get(&"ap_given", 0.0)) + n

static func move_bonus(u: Unit) -> int:
	return _stacks(u, &"reap_move") + _stacks(u, &"overflow_move") + _stacks(u, &"courier_move_now")

static func charge_bonus(u: Unit) -> float:
	var bonus := 0.05 * _stacks(u, &"reaper") if has(u, REAPER) and group(u) == Group.STAFF else 0.0
	if int(u.item_state.get(&"pennant", -1)) == Group.STAFF:
		bonus += 0.1
	return bonus

static func extra_push(u: Unit, a: Ability) -> int:
	var extra := echo_push if echo_unit == u else 0
	if _primed(u) and family(u) == Weapons.Type.MACE and is_weapon_attack(u, a):
		extra += 1
	return extra

## A Crossbow that may shoot after moving: a primed Ember Edge, or Reaper's Meter at 3 stacks once a turn.
static func may_fire_after_moving(u: Unit, a: Ability) -> bool:
	if family(u) != Weapons.Type.CROSSBOW or not is_weapon_attack(u, a):
		return false
	return _primed(u) or has(u, REAPER) and _stacks(u, &"reaper") >= 3 and not u.item_state.has(&"reap_xbow_used")

static func ignores_adjacent_disadvantage(u: Unit, a: Ability) -> bool:
	return _primed(u) and family(u) == Weapons.Type.BOW and is_weapon_attack(u, a)

## A reason the family's condition counts as met without its position: an echo from behind, or a primed Ember Edge on a Dagger. "" otherwise.
static func forced_condition(u: Unit, a: Ability) -> String:
	if u.has_status(Tuning.STATUS_LURKING) and u.standing_on == &"smoke" and a.damage_type == Ability.DamageType.PHYSICAL:
		return "Lurk: in Smoke"
	if echo_unit == u and echo_condition:
		return "the repeat counts as from behind"
	if _primed(u) and family(u) == Weapons.Type.DAGGER and is_weapon_attack(u, a):
		return "Ember Edge"
	return ""

static func sure_hit(u: Unit) -> bool:
	return echo_unit == u and echo_sure

# --- Forecast ------------------------------------------------------------------------------------------------

## `units`: everyone in the fight, for Cleaver Teeth's targets.
static func forecast_lines(attacker: Unit, target: Unit, a: Ability, units: Array = []) -> Array[String]:
	var lines: Array[String] = []
	var hostile := target != null and attacker.side != target.side
	if has(attacker, FURY) and hostile:
		if _focused_on(attacker, target):
			lines.append("Focus: +%d damage (Focused x%d)" % [2 * _stacks(attacker, &"fury"), _stacks(attacker, &"fury")])
		elif _stacks(attacker, &"fury") > 0:
			lines.append("Focus: a new target starts again")
	if has(attacker, REAPER) and _stacks(attacker, &"reaper") > 0:
		lines.append("Reaper's Meter: +%d damage" % _stacks(attacker, &"reaper"))
	if _primed(attacker) and _ember_consumer(attacker, a):
		lines.append("Ember Edge: +6 damage")
	if has(attacker, COIL):
		lines.append("Stormcoil: %d charge%s, %d/%d to the next" % [_stacks(attacker, &"coil_charges"), "" if _stacks(attacker, &"coil_charges") == 1 else "s",
				_stacks(attacker, &"coil"), 2 if group(attacker) == Group.HEAVY else 3])
	if has(attacker, SURGE):
		if not is_weapon_attack(attacker, a) and (is_skill(a) or is_spell(a)) and _big_cast(a, 1):
			lines.append("Spellsurge Crown: +25%")
		elif is_weapon_attack(attacker, a) and attacker.item_state.has(&"surge_lit"):
			lines.append("Spellsurge Crown: +2 damage")
	if has(attacker, CLEAVER) and hostile and is_weapon_attack(attacker, a) and not units.is_empty():
		var enemies: Array = []
		for e: Unit in units:
			if e.side != attacker.side and e.is_alive() and not e.is_down():
				enemies.append(e)
		var picked := cleave_targets(enemies, attacker, a, [target], target.cell)
		if not (picked[0] as Array).is_empty():
			var names: Array[String] = []
			for e: Unit in picked[0]:
				names.append(e.unit_name)
			lines.append("Cleaver Teeth: also %s for %d%%" % [", ".join(names), roundi(100 * float(picked[1]))])
	if hostile:
		var anvil := anvil_bonus(null, attacker, target, a)
		if anvil > 0:
			lines.append("Anvil Plate: +%d (%d %s)" % [anvil, attacker.magic_barrier if group(attacker) == Group.STAFF else attacker.physical_armor, "Barrier" if group(attacker) == Group.STAFF else "armor"])
		if has(attacker, GRUDGE) and _stacks(attacker, &"grudge") > 0 and not attacker.item_state.has(&"grudge_used"):
			lines.append("Grudgekeeper: +%d" % _stacks(attacker, &"grudge"))
		var by := challenger_of(attacker)
		if by != null and by != target:
			lines.append("Challenged I by %s: less damage" % by.unit_name)
		if braced(target):
			lines.append("Target is Braced: less damage, can't be pushed")
		if has(target, LODESTONE) and (is_skill(a) or is_spell(a)) and not is_weapon_attack(attacker, a) and not target.item_state.has(&"lode_hit"):
			lines.append("Lodestone Aegis: the first skill this round deals less")
		if not units.is_empty():
			var cover := guard_line(units, attacker, target, a)
			if cover != "":
				lines.append(cover)
	if target != null and hostile:
		lines.append_array(_support_lines(attacker, target, a, units))
	if target != null and _stacks(target, &"sunder_ac") > 0:
		lines.append("Sundered: -%d AC" % _stacks(target, &"sunder_ac"))
	if target != null and _stacks(target, &"sunder_save") > 0:
		lines.append("Sundered: -%d to saves" % _stacks(target, &"sunder_save"))
	return lines

# --- Tank items (2026-11-07) ---------------------------------------------------------------------------------
# docs/inventory/item_design.md "Tank items". Same three layers as the items above.

## The wearer's own condition against `other`, read with the wielded weapon's attack (for "when your condition is met" on items that fire when hit).
static func _cond_vs(battle: Object, u: Unit, other: Unit) -> bool:
	var w = u.weapon_for(null)
	return w != null and w.ability != null and other != null and _cond(battle, u, other, w.ability)

static func is_melee_blow(attacker: Unit, victim: Unit, a: Ability) -> bool:
	return a != null and not is_spell(a) and Grid.distance(attacker.cell, victim.cell) <= 1

## Anvil Plate's bonus on this blow: +1 per N of the pool left, capped. 0 when it doesn't apply.
static func anvil_bonus(battle: Object, u: Unit, v: Unit, a: Ability) -> int:
	if not has(u, ANVIL) or a == null:
		return 0
	var g := group(u)
	var fam := family(u)
	var staff := g == Group.STAFF
	if staff and not is_spell(a) or not staff and not is_weapon_attack(u, a):
		return 0
	if tag_now == "reaction" and g != Group.LIGHT:
		return 0
	if g == Group.RANGED and u.item_state.has(&"anvil_used"):
		return 0
	var per := 6
	var cap := 3
	match g:
		Group.LIGHT:
			cap = 4
		Group.HEAVY:
			per = 5
			cap = 4
		Group.RANGED:
			per = 4
			cap = 4
	var pool := u.magic_barrier if staff else u.physical_armor
	var bonus := mini(pool / per, cap)
	if bonus > 0 and (staff or fam in [Weapons.Type.SWORD, Weapons.Type.AXE, Weapons.Type.BOW]) and _cond(battle, u, v, a):
		bonus += 1
	return bonus

## Grudgekeeper's bonus on this blow, while it is live this turn.
static func grudge_bonus(battle: Object, u: Unit, v: Unit, a: Ability) -> int:
	if not has(u, GRUDGE) or _stacks(u, &"grudge") <= 0 or u.item_state.has(&"grudge_used") or battle != null and battle.current != u:
		return 0
	var g := group(u)
	match g:
		Group.RANGED:
			if not is_weapon_attack(u, a):
				return 0
		Group.STAFF:
			if not is_spell(a):
				return 0
	var bonus := _stacks(u, &"grudge")
	match family(u):
		Weapons.Type.DAGGER:
			if Rules.is_behind(u, v):
				bonus += 1
		Weapons.Type.AXE, Weapons.Type.BOW, Weapons.Type.STAFF:
			if _cond(battle, u, v, a):
				bonus += 2
	return bonus

static func _grudge_cap(u: Unit) -> int:
	match group(u):
		Group.LIGHT, Group.STAFF:
			return 4
		Group.HEAVY:
			return 8
	return 6

## Standfast Greaves: no walk since the wearer's own turn began.
static func braced(u: Unit) -> bool:
	return u != null and has(u, STANDFAST) and not u.moved and u.is_alive() and not u.is_down()

## What the tank items add to a blow `u` deals to enemy `v`, before Spellsurge's multiplier. Called from damage().
static func _tank_damage(battle: Object, u: Unit, v: Unit, a: Ability) -> int:
	var add := anvil_bonus(battle, u, v, a) + grudge_bonus(battle, u, v, a)
	var spell := is_spell(a)
	if tag_now == "reaction":
		if has(u, GATE):
			add += 2
		if braced(u) and family(u) == Weapons.Type.SPEAR:
			add += 2
	if spell and braced(u) and group(u) == Group.STAFF:
		add += 2 + (2 if _cond(battle, u, v, a) else 0)
	if spell and has(u, GATE) and group(u) == Group.STAFF and v.has_status(Tuning.EFFECT_TIER2[Unit.StatusCategory.PHYSICAL]):
		add += 2 + (2 if _cond(battle, u, v, a) else 0)
	if spell and has(u, LODESTONE) and u.item_state.has(&"lode_spell"):
		add += int(u.item_state[&"lode_spell"])
	return add

## A landed blow by `u` on enemy `v`: Challenger's Mark, Rampart Ledger, Gatekeeper's Chain, the "first" bonuses. Called from on_hit().
static func _tank_on_hit(battle: Object, u: Unit, v: Unit, a: Ability, primary: bool) -> Array:
	var rows: Array = []
	var g := group(u)
	var fam := family(u)
	var spell := is_spell(a)
	var weapon_attack := is_weapon_attack(u, a)
	var alive := v.is_alive() and not v.is_down()
	if has(u, GRUDGE) and _stacks(u, &"grudge") > 0 and g == Group.HEAVY and primary:
		if fam == Weapons.Type.MACE and grudge_bonus(battle, u, v, a) >= 4 and alive:
			_shove(battle, u, v, rows)
		u.item_state[&"grudge_used"] = true
	if has(u, CHALLENGE) and primary and alive:
		var melee := weapon_attack and Grid.distance(u.cell, v.cell) <= 1
		if melee or weapon_attack and g == Group.RANGED or spell and g == Group.STAFF:
			_challenge(battle, u, [v], fam == Weapons.Type.SWORD and _cond(battle, u, v, a))
			if fam == Weapons.Type.AXE and _cond(battle, u, v, a):
				for e: Unit in _enemies(battle, u):
					if e != v and Grid.distance(e.cell, u.cell) == 1:
						_challenge(battle, u, [v, e], false)
						break
			if fam == Weapons.Type.MACE and alive:
				_shove(battle, u, v, rows)
	if has(u, RAMPART) and primary and _stacks(u, &"rampart") > 0 and not u.item_state.has(&"rampart_spent"):
		var spends := spell if g == Group.STAFF else weapon_attack
		if spends:
			var n := _stacks(u, &"rampart")
			var c := _cond(battle, u, v, a)
			var worth := n + (1 if c and (g == Group.STAFF or fam == Weapons.Type.BOW) else 0)
			var per := 2 if g == Group.STAFF else (4 if c and fam in [Weapons.Type.SWORD, Weapons.Type.AXE] else 3)
			if g == Group.STAFF:
				u.magic_barrier = mini(u.magic_barrier + worth * per, u.max_magic_barrier)
			else:
				u.physical_armor = mini(u.physical_armor + worth * per, u.max_physical_armor)
			battle.log_message.emit("%s's Rampart Ledger: %d %s back" % [u.unit_name, worth * per, "Barrier" if g == Group.STAFF else "Armor"])
			if fam == Weapons.Type.MACE and n >= 3 and alive:
				_shove(battle, u, v, rows)
			u.item_state.erase(&"rampart")
			u.item_state[&"rampart_spent"] = true
	if has(u, GATE) and tag_now == "reaction" and alive:
		var slow: StringName = Tuning.EFFECT_TIER2[Unit.StatusCategory.PHYSICAL]
		if v.add_status(slow, 2 if g == Group.HEAVY else 1):
			battle.log_message.emit("%s is Slow II by Gatekeeper's Chain" % v.unit_name)
		if fam == Weapons.Type.MACE:
			_shove(battle, u, v, rows)
	if has(u, ANVIL) and fam == Weapons.Type.MACE and primary and alive and anvil_bonus(battle, u, v, a) >= 3:
		_shove(battle, u, v, rows)
	return rows

static func _shove(battle: Object, u: Unit, v: Unit, rows: Array) -> void:
	if unpushable(v):
		return
	var row := {"unit": v, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": v.hp, "report": {}}
	var bump: Dictionary = battle._push(u, v, row)
	rows.append(bump if not bump.is_empty() else row)

## Challenger's Mark: `targets` become Challenged by `u`, replacing whoever it Challenged before.
static func _challenge(battle: Object, u: Unit, targets: Array, longer: bool) -> void:
	var old: Array = u.item_state.get(&"challenging", [])
	for e in old:
		if is_instance_valid(e) and not targets.has(e) and (e as Unit).item_state.get(&"challenged_by") == u:
			(e as Unit).item_state.erase(&"challenged_by")
			var held := (e as Unit).status_in(&"challenged")
			if held != &"":
				(e as Unit).statuses.erase(held)
	for e: Unit in targets:
		e.item_state.erase(&"challenge_cut")
		if e.add_status(&"challenged", 3 if longer else 2):
			e.item_state[&"challenged_by"] = u
	u.item_state[&"challenging"] = targets
	battle.log_message.emit("%s Challenges %s" % [u.unit_name, ", ".join(targets.map(func(e: Unit) -> String: return e.unit_name))])

## A stack payoff's Challenged I to III from `u` on `e` (docs/backlog/statuses.md). It replaces another challenger's
## Challenged only at a higher tier, the challenger with it. -> whether it landed.
static func challenge_tier(u: Unit, e: Unit, id: StringName, turns: int) -> bool:
	if not e.add_status(id, turns):
		return false
	e.item_state.erase(&"challenge_cut")
	e.item_state[&"challenged_by"] = u
	var list: Array = u.item_state.get_or_add(&"challenging", [])
	if not list.has(e):
		list.append(e)
	return true

## The unit that Challenged `attacker`, if the Challenge still holds.
static func challenger_of(attacker: Unit) -> Unit:
	if attacker == null or attacker.status_in(&"challenged") == &"":
		return null
	var by: Variant = attacker.item_state.get(&"challenged_by")
	if by is Unit and is_instance_valid(by) and (by as Unit).is_alive() and not (by as Unit).is_down():
		return by
	return null

static func _challenge_cut(battle: Object, by: Unit) -> float:
	var g := group(by)
	var cut := 0.25
	match g:
		Group.LIGHT:
			cut = 0.3
		Group.RANGED:
			cut = 0.2
	return cut

## Rules.get_roll_mode: a heavy-melee Challenger's target can't have Advantage against it.
static func blocks_advantage(attacker: Unit, target: Unit) -> bool:
	var by := challenger_of(attacker)
	return by != null and by == target and group(by) == Group.HEAVY

## Battle._push: a Braced unit can't be pushed.
static func unpushable(v: Unit) -> bool:
	return braced(v)

## What `victim`'s side takes off a blow from `attacker`, after the attacker's own items. Called from Battle._resolve.
static func incoming(battle: Object, attacker: Unit, victim: Unit, a: Ability, amount: int) -> int:
	if attacker == null or amount <= 0 or attacker.side == victim.side:
		return amount
	var mult := 1.0
	var by := challenger_of(attacker)
	if by != null and by != victim:
		var cut := float(attacker.item_state.get(&"challenge_cut", _challenge_cut(battle, by)))   # the Challenge skill stores its own 25%
		cut = maxf(cut, float(Tuning.CHALLENGED_CUT.get(attacker.status_in(&"challenged"), 0.0)))   # Challenged II and III
		if family(by) == Weapons.Type.BOW and _cond_vs(battle, by, attacker) or group(by) == Group.STAFF and _cond_vs(battle, by, attacker):
			cut += 0.1 if group(by) == Group.RANGED else 0.05
		mult -= cut
	if braced(victim):
		var cut := 0.15
		var g := group(victim)
		var fam := family(victim)
		if g == Group.LIGHT or g == Group.HEAVY:
			cut = 0.2
		if fam in [Weapons.Type.SWORD, Weapons.Type.AXE, Weapons.Type.BOW] and _cond_vs(battle, victim, attacker):
			cut += 0.05
		mult -= cut
	if has(victim, LODESTONE) and (is_skill(a) or is_spell(a)) and not is_weapon_attack(attacker, a) and not victim.item_state.has(&"lode_hit"):
		victim.item_state[&"lode_hit"] = true
		mult -= 0.3 if group(victim) == Group.HEAVY else 0.2
	return maxi(roundi(amount * maxf(mult, 1.0 - Tuning.DAMAGE_CUT_MAX)), 0)   # power budget: DAMAGE_CUT_MAX

## Guardian's Pledge: [the ally who takes a share of this blow on `victim`, that share], or [] when nobody covers it.
static func guard(battle: Object, attacker: Unit, victim: Unit, a: Ability) -> Array:
	if attacker == null or attacker.side == victim.side or a == null:
		return []
	var melee := is_melee_blow(attacker, victim, a)
	for w: Unit in battle.units:
		if w == victim or w.side != victim.side or not w.is_alive() or w.is_down() or not has(w, GUARDIAN):
			continue
		var g := group(w)
		var reach := 3 if family(w) == Weapons.Type.SPEAR else (2 if g == Group.LIGHT else 1)
		if Grid.distance(w.cell, victim.cell) > reach:
			continue
		if melee:
			return [w, 0.5 if g == Group.HEAVY else 0.4]
		if g == Group.RANGED and not is_spell(a) or g == Group.STAFF and is_spell(a):
			return [w, 0.3]
	for w: Unit in battle.units:
		if w == victim or w.side != victim.side or not w.is_alive() or w.is_down() or not has(w, OATH):
			continue
		var g := group(w)
		if Grid.distance(w.cell, victim.cell) > (2 if g == Group.HEAVY else (3 if g == Group.RANGED else 1)):
			continue
		if g == Group.STAFF:
			if a.damage_type == Ability.DamageType.MAGICAL:
				return [w, 0.4]
			continue
		return [w, 0.25]
	return []

## A blow by `attacker` hurt `victim`: Spite Plate, Grudgekeeper's count, Standfast and Guardian pushes. Rows for the fight to show.
static func on_hurt(battle: Object, attacker: Unit, victim: Unit, a: Ability, report: Dictionary) -> Array:
	var rows: Array = []
	if attacker == null or attacker.side == victim.side or victim.item_passives.is_empty():
		return rows
	_mage_hurt(victim, a, report)
	if has(victim, GRUDGE):
		victim.item_state[&"grudge_pending"] = _stacks(victim, &"grudge_pending") + int(report.get("stacks_gained", 0))
	var g := group(victim)
	var fam := family(victim)
	if has(victim, SPITE) and attacker.is_alive() and not attacker.item_state.has(&"spited"):
		var reach := 2 if fam == Weapons.Type.SPEAR else 1
		var close := not is_spell(a) and Grid.distance(attacker.cell, victim.cell) <= reach
		var counts := close and (tag_now != "reaction" or g == Group.LIGHT)
		if g == Group.RANGED and not is_spell(a):
			counts = true
		if counts:
			var n := 2 if g == Group.HEAVY else 1
			if (fam == Weapons.Type.SWORD or fam == Weapons.Type.BOW) and _cond_vs(battle, victim, attacker):
				n += 1
			attacker.add_shred(n)
			attacker.item_state[&"spited"] = true
			battle.log_message.emit("%s's Spite Plate: %s gains %d Armor Shred" % [victim.unit_name, attacker.unit_name, n])
			if fam == Weapons.Type.AXE:
				for e: Unit in _enemies(battle, victim):
					if e != attacker and Grid.distance(e.cell, victim.cell) == 1:
						e.add_shred(1)
			if fam == Weapons.Type.MACE:
				_shove(battle, victim, attacker, rows)
		elif g == Group.STAFF and is_spell(a):
			_add_fracture(attacker, 2 if _cond_vs(battle, victim, attacker) else 1)
			attacker.item_state[&"spited"] = true
	if braced(victim) and fam == Weapons.Type.MACE and is_melee_blow(attacker, victim, a) and not victim.item_state.has(&"stand_pushed") and attacker.is_alive():
		victim.item_state[&"stand_pushed"] = true
		_shove(battle, victim, attacker, rows)
	return rows

## Guardian's Pledge on a heavy Mace: the attacker is pushed off the guarded ally.
static func guard_push(battle: Object, guardian: Unit, attacker: Unit) -> Array:
	var rows: Array = []
	if family(guardian) == Weapons.Type.MACE and attacker.is_alive() and Grid.distance(guardian.cell, attacker.cell) == 1:
		_shove(battle, guardian, attacker, rows)
	return rows

## Battle: an enemy committed `a` aimed at `cell`. Lodestone Aegis on whoever it is aimed at.
static func on_committed(battle: Object, user: Unit, a: Ability, cell: Vector2i) -> void:
	if not (is_skill(a) or is_spell(a)) or is_weapon_attack(user, a) or a.get("heals") == true:
		return
	_lantern(battle, user, a, cell)
	for w: Unit in battle.units:
		if w.side == user.side or not w.is_alive() or w.is_down() or not has(w, LODESTONE):
			continue
		var aimed: Unit = battle.unit_at(cell)
		var hit := w.cell == cell or aimed == w
		if not hit and family(w) == Weapons.Type.AXE and aimed != null and aimed.side == w.side and Grid.distance(aimed.cell, w.cell) == 1:
			hit = true
		if not hit:
			continue
		var g := group(w)
		var c := _cond_vs(battle, w, user)
		var barrier := 6 if g == Group.RANGED or g == Group.STAFF else 4
		var armor := 3 if g == Group.LIGHT else 0
		if c and family(w) in [Weapons.Type.SWORD, Weapons.Type.BOW]:
			barrier += 2
			armor += 2 if armor > 0 else 0
		w.magic_barrier = mini(w.magic_barrier + barrier, w.max_magic_barrier)
		w.physical_armor = mini(w.physical_armor + armor, w.max_physical_armor)
		if g == Group.STAFF:
			w.item_state[&"lode_spell"] = 2 + (2 if c else 0)
		battle.log_message.emit("%s's Lodestone Aegis draws %d Barrier" % [w.unit_name, barrier])

## Shieldwall Standard: a skill or spell restores the pools around the user.
static func _shieldwall(battle: Object, u: Unit, cell: Vector2i) -> void:
	var g := group(u)
	var fam := family(u)
	var target: Unit = battle.unit_at(cell)
	var c := target != null and target.side != u.side and _cond_vs(battle, u, target)
	var radius := 4 if fam == Weapons.Type.SPEAR or g == Group.RANGED else (3 if g == Group.LIGHT else 2)
	var amount := 6 if g == Group.HEAVY else 4
	if c and fam in [Weapons.Type.SWORD, Weapons.Type.BOW, Weapons.Type.STAFF]:
		amount += 2
	var allies: Array = []
	for a: Unit in battle.units:
		if a != u and a.side == u.side and a.is_alive() and not a.is_down() and Grid.distance(a.cell, u.cell) <= radius:
			allies.append(a)
	if g == Group.STAFF:
		allies.sort_custom(func(x: Unit, y: Unit) -> bool: return Grid.distance(x.cell, u.cell) < Grid.distance(y.cell, u.cell))
		allies = allies.slice(0, 2)
	for a: Unit in allies:
		var extra := 3 if fam == Weapons.Type.AXE and Grid.distance(a.cell, u.cell) == 1 else 0
		_refill(a, amount + extra, g == Group.STAFF)
	_refill(u, 2, g == Group.STAFF)
	battle.log_message.emit("%s's Shieldwall Standard steadies %d allies" % [u.unit_name, allies.size()])

static func _refill(u: Unit, n: int, barrier: bool) -> void:
	if barrier:
		u.magic_barrier = mini(u.magic_barrier + n, u.max_magic_barrier)
	else:
		u.physical_armor = mini(u.physical_armor + n, u.max_physical_armor)

## Battle._begin_turn for `unit` itself: Rampart Ledger stacks and Grudgekeeper's bonus.
static func _tank_turn_start(battle: Object, unit: Unit) -> void:
	if has(unit, RAMPART):
		var g := group(unit)
		var reach := 3 if family(unit) == Weapons.Type.SPEAR or g == Group.RANGED else (2 if g == Group.LIGHT else 1)
		var near := 0
		var adjacent := 0
		for e: Unit in _enemies(battle, unit):
			var d := Grid.distance(e.cell, unit.cell)
			if d <= reach:
				near += 1
			if d == 1:
				adjacent += 1
		if near == 0:
			unit.item_state.erase(&"rampart")
		else:
			var cap := 5 if g == Group.HEAVY else (3 if g == Group.RANGED else 4)
			var gain := 2 if g == Group.HEAVY and adjacent >= 2 else 1
			unit.item_state[&"rampart"] = mini(_stacks(unit, &"rampart") + gain, cap)
	if has(unit, GRUDGE):
		unit.item_state[&"grudge"] = mini(2 * _stacks(unit, &"grudge_pending"), _grudge_cap(unit))
		unit.item_state.erase(&"grudge_pending")
	unit.item_state.erase(&"lode_hit")
	unit.item_state.erase(&"stand_pushed")

## Gatekeeper's Chain: the attack an opportunity uses when the unit has no plain melee attack (a Spear's reach, a ranged shot).
static func opportunity_ability(u: Unit) -> Ability:
	if not has(u, GATE):
		return null
	var w = u.weapon_for(null)
	if w == null or w.ability == null:
		return null
	if family(u) == Weapons.Type.SPEAR or group(u) == Group.RANGED:
		return w.ability
	return null

## Gatekeeper's Chain: more ways for a step to draw `reactor`'s opportunity attack. The plain one is leaving its side.
static func provokes(reactor: Unit, from_cell: Vector2i, to_cell: Vector2i) -> bool:
	if not has(reactor, GATE):
		return false
	var before := Grid.distance(reactor.cell, from_cell)
	var after := Grid.distance(reactor.cell, to_cell)
	match group(reactor):
		Group.LIGHT:
			if family(reactor) == Weapons.Type.SPEAR and before <= 2 and after > 2:
				return true
			return before > 1 and after == 1
		Group.RANGED:
			return after == 2 and before > 2 and not reactor.item_state.has(&"gate_shot")
	return false

## Gatekeeper's Chain on an Axe: who an opportunity attack hits.
static func opportunity_victims(battle: Object, reactor: Unit, mover: Unit) -> Array:
	var out: Array = [mover]
	if has(reactor, GATE) and family(reactor) == Weapons.Type.AXE:
		for e: Unit in _enemies(battle, reactor):
			if e != mover and Grid.distance(e.cell, reactor.cell) == 1:
				out.append(e)
	if has(reactor, GATE) and group(reactor) == Group.RANGED:
		reactor.item_state[&"gate_shot"] = true
	return out

## Guardian's Pledge, for the forecast: "Bram takes 40%".
static func guard_line(units: Array, attacker: Unit, target: Unit, a: Ability) -> String:
	for w: Unit in units:
		if w == target or w.side != target.side or not w.is_alive() or w.is_down() or not has(w, GUARDIAN):
			continue
		var g := group(w)
		var reach := 3 if family(w) == Weapons.Type.SPEAR else (2 if g == Group.LIGHT else 1)
		if Grid.distance(w.cell, target.cell) > reach:
			continue
		var share := 0.0
		if is_melee_blow(attacker, target, a):
			share = 0.5 if g == Group.HEAVY else 0.4
		elif g == Group.RANGED and not is_spell(a) or g == Group.STAFF and is_spell(a):
			share = 0.3
		if share > 0.0:
			return "Guardian's Pledge: %s takes %d%%" % [w.unit_name, roundi(share * 100)]
	for w: Unit in units:
		if w == target or w.side != target.side or not w.is_alive() or w.is_down() or not has(w, OATH):
			continue
		var g := group(w)
		if Grid.distance(w.cell, target.cell) <= (2 if g == Group.HEAVY else (3 if g == Group.RANGED else 1)):
			if g != Group.STAFF:
				return "Oathbond: %s takes 25%%" % w.unit_name
			if a.damage_type == Ability.DamageType.MAGICAL:
				return "Oathbond: %s takes 40%%" % w.unit_name
	return ""

# --- Mage items (2026-11-07) ---------------------------------------------------------------------------------
# docs/inventory/item_design.md "Mage items". Same layers; most only have staff (S) and light-melee (L) lines.

## The battle now running, for rules that need the ground around a tile (Groundreader's Lens, Longshot Prism's reach).
static var current_battle: Object = null

## A skill or spell, not a weapon attack: what most mage items read.
static func _magic_act(u: Unit, a: Ability) -> bool:
	return a != null and not is_weapon_attack(u, a) and (is_skill(a) or is_spell(a))

## The school an action counts as for Spectrum Prism, or &"" when it counts as none.
static func _school_tag(u: Unit, a: Ability) -> StringName:
	var own: Variant = a.get("discipline")
	if own != null and own != &"":
		return own
	var sch: Variant = a.get("school")
	if a.get("spell_id") != null and sch != null and String(sch) != "":
		return StringName(String(sch).to_lower())
	if is_weapon_attack(u, a):
		if group(u) == Group.STAFF:
			return u.weapon_for(a).school
		if group(u) == Group.LIGHT:
			return StringName("weapon_%d" % family(u))
	return &""

## The magic schools `u` can stand on: its staff's, and those of the disciplines it has ranks in.
static func _schools(u: Unit) -> Array:
	var out: Array = []
	var w = u.weapon_for(null)
	if w != null and w.school != &"":
		out.append(w.school)
	for d: StringName in u.discipline_ranks.keys():
		if Weapons.SCHOOL_GROUND.has(d) and not out.has(d):
			out.append(d)
	return out

## Rules.weapon_condition, magic: Groundreader's Lens reads the ground next to the target, and on a staff the caster's own tile.
static func ground_near(attacker: Unit, target: Unit, school: StringName) -> String:
	if not has(attacker, GROUNDREAD) or current_battle == null:
		return ""
	var grounds: Array = Weapons.SCHOOL_GROUND.get(school, [])
	if grounds.is_empty():
		return ""
	var cells: Array = [target.cell]
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		cells.append(target.cell + d)
	if group(attacker) == Group.STAFF:
		cells.append(attacker.cell)
	for c: Vector2i in cells:
		if grounds.has(current_battle.field.surface_at(c)):
			return "Groundreader's Lens"
	return ""

## Rules.weapon_condition, physical: on light melee, Groundreader's Lens also meets it when the target stands on one of your schools' ground.
static func ground_weapon(attacker: Unit, target: Unit) -> String:
	if not has(attacker, GROUNDREAD) or group(attacker) != Group.LIGHT or target.standing_on == &"":
		return ""
	for school in _schools(attacker):
		if Weapons.SCHOOL_GROUND.get(school, []).has(target.standing_on):
			return "Groundreader's Lens"
	return ""

## Longshot Prism's distance factor for a blow from `u` on `v`.
static func _longshot(battle: Object, u: Unit, v: Unit, a: Ability) -> float:
	if not has(u, LONGSHOT):
		return 0.0
	var d := Grid.distance(u.cell, v.cell)
	var light := group(u) == Group.LIGHT
	if _magic_act(u, a):
		if d >= 4:
			return 0.2
		if d <= 2:
			return -0.1 if light else -0.2
	elif light and is_weapon_attack(u, a) and d <= 2:
		return 0.1
	return 0.0

## Rules.legal_aim: Longshot Prism on a staff gives +1 skill range when the target at `aim` meets the condition.
static func aim_range_bonus(u: Unit, a: Ability, aim: Vector2i) -> int:
	if current_battle == null or u == null:
		return 0
	var t: Unit = current_battle.unit_at(aim)
	if t == null or t.side == u.side:
		return 0
	var bonus := 0
	var by: Variant = t.item_state.get(HUNT_KEY)
	if _valid(by) and (by as Unit).side == u.side and by != u and group(by) == Group.RANGED:
		bonus += 1
	if has(u, LONGSHOT) and group(u) == Group.STAFF and _magic_act(u, a) and _cond(current_battle, u, t, a):
		bonus += 1
	return bonus

## The mage items' flat and percent changes to a blow from `u` on enemy `v`: [add, mult change]. Called from damage().
static func _mage_damage(battle: Object, u: Unit, v: Unit, a: Ability) -> Array:
	var add := 0
	var mult := 0.0
	var g := group(u)
	var magic := _magic_act(u, a)
	var c := _cond(battle, u, v, a)
	if has(u, SPRING) and tag_now == "cast" and u.item_state.has(&"wound"):
		mult += float(u.item_state[&"wound"]) + (0.1 if g == Group.STAFF and c else 0.0)
	mult += _longshot(battle, u, v, a)
	if has(u, REPRISAL) and magic:
		add += 2 * _stacks(u, &"ward")
	if has(u, QUICK) and tag_now == "reaction" and g == Group.LIGHT:
		add += 3
	if has(u, SPECTRUM):
		var school := _school_tag(u, a)
		if school != &"":
			var used: Array = u.item_state.get(&"schools_used", [])
			if used.has(school):
				mult -= 0.2
			else:
				add += 6 if g == Group.STAFF and c else 4
	var concord := _stacks(u, &"concord")
	if concord > 0 and (magic or u.item_state.has(&"concord_weapon") and is_weapon_attack(u, a)):
		add += concord
	if has(u, OVERFLOW) and magic and _stacks(u, &"overflow") > 0:
		var n := _stacks(u, &"overflow")
		add += n * (4 if g == Group.STAFF and c else 3)
	return [add, mult]

## The mage items on a landed blow by `u` on enemy `v`: Torment, Shatterbell. Called from on_hit().
static func _mage_on_hit(battle: Object, u: Unit, v: Unit, a: Ability, primary: bool) -> Array:
	var rows: Array = []
	var g := group(u)
	var magic := _magic_act(u, a)
	var alive := v.is_alive() and not v.is_down()
	if has(u, SMOLDER) and alive:
		var light_first := g == Group.LIGHT and is_weapon_attack(u, a) and primary and not u.item_state.has(&"torment_first")
		if magic or light_first:
			var share := 0.03 if light_first and not magic else (0.06 if g == Group.STAFF and _cond(battle, u, v, a) else 0.04)
			var least := 1 if light_first and not magic else 2
			v.item_state[&"torment"] = maxi(_stacks(v, &"torment"), maxi(roundi(v.max_hp * share), least))
			v.item_state[&"torment_turns"] = 2
			if light_first:
				u.item_state[&"torment_first"] = true
			battle.log_message.emit("%s is Tormented" % v.unit_name)
	if has(u, SHATTER) and alive:
		var dagger := family(u) == Weapons.Type.DAGGER and is_weapon_attack(u, a) and Rules.is_behind(u, v)
		var need := 2 if dagger else 3
		if (magic or dagger) and v.fracture_stacks >= need:
			v.fracture_stacks -= need
			var reach := 2 if g == Group.STAFF and u.weapon_for(null).school == &"tempest" else 1
			battle.log_message.emit("%s's Shatterbell rings" % u.unit_name)
			for e: Unit in _enemies(battle, u):
				if e != v and Grid.distance(e.cell, v.cell) <= reach:
					var row: Dictionary = battle._apply_damage(null, e, 6, {}, Ability.DamageType.MAGICAL)
					row["tier_word"] = "SHATTER"
					rows.append(row)
					if e.is_alive():
						_add_fracture(e, 1)
	if has(u, QUICK) and u.reacting and g == Group.STAFF and current_battle != null:
		var ground: Array = Weapons.SCHOOL_GROUND.get(u.weapon_for(null).school, [])
		if not ground.is_empty():
			var cells: Array = [v.cell]
			if _cond(battle, u, v, a):
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					cells.append(v.cell + d)
			battle.field.apply(ground[0], cells)
			battle._ground_changed()
	return rows

## Spillway Cup: `v` was dropped by `u`'s blow, `overkill` past its HP. Rows for the spill.
static func spill(battle: Object, u: Unit, v: Unit, a: Ability, overkill: int) -> Array:
	var rows: Array = []
	if not has(u, SPILL) or overkill <= 0 or tag_now == "cleave" or tag_now == "echo":
		return rows
	var g := group(u)
	var magic := _magic_act(u, a)
	var weapon_drop := g == Group.LIGHT and is_weapon_attack(u, a)
	if not magic and not weapon_drop:
		return rows
	var cap := 6 if weapon_drop and not magic else (14 if g == Group.STAFF and _cond(battle, u, v, a) else 10)
	var best: Unit = null
	for w: Unit in battle.units:
		if w == v or w == u or not w.is_alive() or w.is_down() or Grid.distance(w.cell, v.cell) > 3:
			continue
		if weapon_drop and not magic and w.side == u.side:
			continue
		if best == null or Grid.distance(w.cell, v.cell) < Grid.distance(best.cell, v.cell):
			best = w
	if best == null:
		return rows
	battle.log_message.emit("%s's Spillway Cup spills onto %s" % [u.unit_name, best.unit_name])
	var row: Dictionary = battle._apply_damage(u, best, mini(overkill, cap), {}, a.damage_type)
	row["tier_word"] = "SPILL"
	rows.append(row)
	if g == Group.STAFF:
		var ground: Array = Weapons.SCHOOL_GROUND.get(u.weapon_for(null).school, [])
		if not ground.is_empty():
			battle.field.apply(ground[0], [best.cell])
			battle._ground_changed()
	return rows

## The mage items once `u`'s own action is done. Called from after_action().
static func _mage_after(battle: Object, u: Unit, a: Ability, cell: Vector2i) -> void:
	var magic := _magic_act(u, a)
	if has(u, SPECTRUM):
		var school := _school_tag(u, a)
		if school != &"":
			var used: Array = u.item_state.get(&"schools_used", []).duplicate()
			if not used.has(school):
				used.append(school)
			u.item_state[&"schools_used"] = used
	if magic:
		if has(u, REPRISAL) and _stacks(u, &"ward") > 0:
			if group(u) == Group.STAFF:
				u.magic_barrier = mini(u.magic_barrier + _stacks(u, &"ward"), u.max_magic_barrier)
			u.item_state.erase(&"ward")
		u.item_state.erase(&"overflow")
		if has(u, WINDSTEP) and not u.item_state.has(&"windstep_used"):
			u.item_state[&"windstep"] = 2
	if a.is_charged():
		u.item_state.erase(&"wound")
	if magic and a.get("heals") == true:
		var helped: Array = []
		var t: Unit = battle.unit_at(cell)
		if t != null:
			helped.append(t)
		on_support(battle, u, a, helped)

## Concord Thurible: `u`'s skill or item active healed, restored or cleansed `allies`.
static func on_support(battle: Object, u: Unit, a: Ability, allies: Array) -> void:
	if not has(u, CONCORD):
		return
	var real: bool = a.get("cleanses") == true or int(a.get("restores_armor")) > 0 or int(a.get("restores_barrier")) > 0 \
			or a.damage_dice != "" and a.get("heals") == true or a.item_effect in [&"heal", &"restore_armor", &"restore_barrier", &"cleanse"]
	if not real:
		return
	for ally: Unit in allies:
		if ally == u or ally.side != u.side or Grid.distance(ally.cell, u.cell) > 3:
			continue
		var n := 3 if group(u) == Group.STAFF and _cond(battle, u, ally, a) else 2
		for who: Unit in [u, ally]:
			who.item_state[&"concord"] = n
			who.item_state[&"concord_from"] = u
			if group(u) == Group.LIGHT:
				who.item_state[&"concord_weapon"] = true
		battle.log_message.emit("%s's Concord Thurible: %s and %s deal +%d" % [u.unit_name, u.unit_name, ally.unit_name, n])
		return

## The mage items when `victim` is hurt by `attacker`. Called from on_hurt().
static func _mage_hurt(victim: Unit, a: Ability, report: Dictionary) -> void:
	if has(victim, SPRING) and victim.item_state.has(&"wound") and current_battle != null and current_battle.is_charging(victim):
		victim.item_state.erase(&"wound")
		current_battle.log_message.emit("%s's Overwound Spring slips" % victim.unit_name)
	if has(victim, REPRISAL):
		var magical := a != null and a.damage_type == Ability.DamageType.MAGICAL
		var counts := magical or group(victim) == Group.LIGHT
		if int(report.get("to_core", 0)) > 0:
			victim.item_state.erase(&"ward")
		elif counts and int(report.get("to_defense", 0)) > 0:
			victim.item_state[&"ward"] = mini(_stacks(victim, &"ward") + 1, 3)

## Overwound Spring's wind-up choice (the WIND button and the K key while aiming a charged cast). It stays as set
## for the battle. Enemies choose for themselves in extra_ticks.
static func can_wind(u: Unit) -> bool:
	return u != null and has(u, SPRING)

static func wind_on(u: Unit) -> bool:
	return u != null and bool(u.item_state.get(&"wind_choice", false))

static func set_wind(u: Unit, on: bool) -> void:
	if u != null:
		u.item_state[&"wind_choice"] = on

## An enemy winds up only when no hostile stands within 3 tiles, since a hit while charging loses the bonus.
static func _ai_winds(u: Unit) -> bool:
	if current_battle == null:
		return false
	for e: Unit in _enemies(current_battle, u):
		if Grid.distance(e.cell, u.cell) <= 3:
			return false
	return true

## Battle._commit_cast: extra ticks Overwound Spring adds, and the bonus it winds. Only when the caster chose to wind up.
static func extra_ticks(u: Unit, a: Ability) -> int:
	if not has(u, SPRING) or not _magic_act(u, a):
		return 0
	var winds := wind_on(u) if u.side == Unit.Side.PLAYER else _ai_winds(u)
	if not winds:
		u.item_state.erase(&"wound")
		return 0
	var light := group(u) == Group.LIGHT
	u.item_state[&"wound"] = 0.25 if light else 0.3
	if family(u) == Weapons.Type.DAGGER:
		u.add_status(Tuning.STATUS_OBSCURED, 1)
	return 2 if light else 3

## Battle._earn_energy: a pip was lost to a full Battery.
static func on_pip_lost(u: Unit) -> void:
	if not has(u, OVERFLOW):
		return
	u.item_state[&"overflow"] = mini(_stacks(u, &"overflow") + 1, 3)
	if group(u) == Group.LIGHT:
		u.item_state[&"overflow_move"] = _stacks(u, &"overflow_move") + 1

## Battle._rupture: Overflow Phial makes its wearer's Rupture 1 tile wider.
static func rupture_radius_bonus(u: Unit) -> int:
	return 1 if has(u, OVERFLOW) else 0

## Battle.move_unit: tiles of this walk that cost no AP (Windstep Boots).
static func free_walk_tiles(battle: Object, u: Unit, dest: Vector2i) -> int:
	var free := _stacks(u, &"windstep")
	if free <= 0:
		return 0
	var enemies := _enemies(battle, u)
	if enemies.is_empty():
		return 0
	var near_from := 999
	var near_to := 999
	for e: Unit in enemies:
		near_from = mini(near_from, Grid.distance(e.cell, u.cell))
		near_to = mini(near_to, Grid.distance(e.cell, dest))
	var ok := near_to == 1 if group(u) == Group.LIGHT else near_to > near_from
	if not ok or ap_room(u) < 1.0:
		return 0
	note_ap(u, 1.0)
	u.item_state.erase(&"windstep")
	u.item_state[&"windstep_used"] = true
	return free

## Unit.ap_cost_of: Quickwhisper Locket makes Instants 1 cheaper as reactions and 1 dearer on the unit's own turn.
static func instant_shift(u: Unit, a: Ability) -> float:
	if not has(u, QUICK) or a.get("instant") != true:
		return 0.0
	var own_turn: bool = current_battle != null and current_battle.current == u and not u.reacting
	return 1.0 if own_turn else -1.0

## Battle._begin_turn for `unit` itself: Torment burns it, and the wearer's Concord bonus on allies runs out.
static func _mage_turn_start(battle: Object, unit: Unit) -> Array:
	var rows: Array = []
	for w: Unit in battle.units:
		if w.item_state.get(&"concord_from") == unit:
			w.item_state.erase(&"concord")
			w.item_state.erase(&"concord_weapon")
			w.item_state.erase(&"concord_from")
	if _stacks(unit, &"torment_turns") > 0:
		if unit.has_status(Tuning.STATUS_WET):
			unit.item_state.erase(&"torment")
			unit.item_state.erase(&"torment_turns")
			battle.log_message.emit("The water puts out %s's Torment" % unit.unit_name)
		else:
			var row: Dictionary = battle._apply_damage(null, unit, _stacks(unit, &"torment"), {}, Ability.DamageType.MAGICAL)
			row["tier_word"] = "TORMENT"
			rows.append(row)
			var left := _stacks(unit, &"torment_turns") - 1
			if left <= 0:
				unit.item_state.erase(&"torment")
				unit.item_state.erase(&"torment_turns")
			else:
				unit.item_state[&"torment_turns"] = left
	return rows

# --- Support items (2026-11-07) ------------------------------------------------------------------------------
# docs/inventory/item_design.md "Support items". Most of their effects land on allies, so these hooks run for every unit.

const SET_KEY := &"set_by"
const HUNT_KEY := &"hunted_by"

static func _valid(x: Variant) -> bool:
	return x is Unit and is_instance_valid(x) and (x as Unit).is_alive() and not (x as Unit).is_down()

## Opener's Gauntlet: `target` is Set by an ally of `attacker`, with attacks left on it.
static func set_by_ally(attacker: Unit, target: Unit) -> Unit:
	if attacker == null or target == null or int(target.item_state.get(&"set_left", 0)) <= 0:
		return null
	var by: Variant = target.item_state.get(SET_KEY)
	if _valid(by) and (by as Unit).side == attacker.side and by != attacker:
		return by
	return null

## Rules.get_roll_mode: the first ally attack on a Set target has Advantage.
static func set_advantage(attacker: Unit, target: Unit) -> bool:
	return set_by_ally(attacker, target) != null

## Rules.get_roll_mode: on a ranged setter, that attack ignores Disadvantage from an adjacent enemy.
static func set_clears_adjacent(attacker: Unit, target: Unit) -> bool:
	var by := set_by_ally(attacker, target)
	return by != null and group(by) == Group.RANGED

## Rules.save_mode: on a staff setter, the first ally spell makes the Set target save with Disadvantage.
static func set_save_disadvantage(attacker: Unit, target: Unit, a: Ability) -> bool:
	var by := set_by_ally(attacker, target)
	return by != null and group(by) == Group.STAFF and is_spell(a)

## Hunting Horn's bonus for `u` hitting `v`, or 0.
static func hunted_bonus(u: Unit, v: Unit, a: Ability) -> int:
	var by: Variant = v.item_state.get(HUNT_KEY)
	if not _valid(by) or (by as Unit).side != u.side or by == u:
		return 0
	var cap := 4 if group(by) == Group.HEAVY else 3
	var bonus := mini(_stacks(v, &"hunted_hits"), cap)
	if group(by) == Group.STAFF and is_spell(a):
		bonus += 1
	return bonus

## The support items' change to a blow `u` deals to enemy `v`. Runs for every attacker. Called from damage().
static func _support_damage(u: Unit, v: Unit, a: Ability) -> int:
	var add := 0
	var weapon_attack := is_weapon_attack(u, a)
	if weapon_attack:
		if has(u, OPENER):
			add -= 3
		if has(u, HORN):
			add -= 2
		if u.item_state.has(&"pennant"):
			add += 2
	add += hunted_bonus(u, v, a)
	if has(u, WIDE) and a.area_radius > 0 and _magic_act(u, a):
		add -= 3
	return add

## Battle._resolve, for every victim of a unit's own action, hit or miss: Set is spent, Hunted counts, Spite Pennant's Shred.
static func on_attacked(battle: Object, u: Unit, v: Unit, a: Ability, landed: bool, primary: bool) -> Array:
	var rows: Array = []
	if v.side == u.side:
		return rows
	if set_by_ally(u, v) != null:
		var left := int(v.item_state[&"set_left"]) - 1
		if left <= 0:
			v.item_state.erase(&"set_left")
			v.item_state.erase(SET_KEY)
		else:
			v.item_state[&"set_left"] = left
	if not landed:
		return rows
	var by: Variant = v.item_state.get(HUNT_KEY)
	if primary and _valid(by) and (by as Unit).side == u.side:
		v.item_state[&"hunted_hits"] = _stacks(v, &"hunted_hits") + (2 if by == u and group(u) == Group.LIGHT else 1)
	if u.item_state.has(&"pennant") and is_weapon_attack(u, a) and int(u.item_state[&"pennant"]) == Group.HEAVY and v.is_alive():
		v.add_shred(1)
	return rows

## The support items on a landed blow by a wearer. Called from on_hit().
static func _support_on_hit(battle: Object, u: Unit, v: Unit, a: Ability, primary: bool) -> Array:
	var rows: Array = []
	var g := group(u)
	var fam := family(u)
	var alive := v.is_alive() and not v.is_down()
	var counts := is_spell(a) if g == Group.STAFF else is_weapon_attack(u, a)
	var c := _cond(battle, u, v, a)
	if has(u, OPENER) and alive and counts and (primary or g == Group.HEAVY):
		v.item_state[SET_KEY] = u
		v.item_state[&"set_left"] = 2 if g == Group.LIGHT or c else 1
	if has(u, HORN) and alive and primary and is_weapon_attack(u, a) and not u.item_state.has(&"horn_first"):
		u.item_state[&"horn_first"] = true
		for e: Unit in battle.units:
			if e.item_state.get(HUNT_KEY) == u:
				e.item_state.erase(HUNT_KEY)
				e.item_state.erase(&"hunted_hits")
		v.item_state[HUNT_KEY] = u
		v.item_state[&"hunted_hits"] = 0
		battle.log_message.emit("%s is Hunted" % v.unit_name)
	if has(u, SANDGLASS) and alive and counts:
		var n := 2
		match g:
			Group.LIGHT:
				if primary and not u.item_state.has(&"sand_first"):
					u.item_state[&"sand_first"] = true
					n = 4 if c else 3
			Group.HEAVY:
				n = 2 if primary else 1
			Group.RANGED:
				if Grid.distance(u.cell, v.cell) >= Rules.range_of(u, a):
					n = 3
			Group.STAFF:
				n = 3 if c else 2
		if primary or g == Group.HEAVY:
			_slow_spd(v, n)
	if has(u, DROVER) and alive and is_weapon_attack(u, a) and (primary or fam == Weapons.Type.AXE):
		_pull(battle, u, v, 2 if g == Group.RANGED else 1, rows)
	return rows

## Sandglass Rivet: SPD down until the unit's next turn starts. A second hit keeps the bigger cut.
static func _slow_spd(v: Unit, n: int) -> void:
	var had := _stacks(v, &"spd_down")
	var want := mini(maxi(had, n), v.spd + had - 1)
	if want > had:
		v.spd -= want - had
		v.item_state[&"spd_down"] = want

## Drover's Crook: `v` steps toward `u`, a tile at a time, while the tile is free. A staff pulls onto its school's ground beside it if any.
static func _pull(battle: Object, u: Unit, v: Unit, tiles: int, rows: Array) -> void:
	if unpushable(v):
		return
	var from := v.cell
	var from_h := v.height
	if group(u) == Group.STAFF:
		var ground: Array = Weapons.SCHOOL_GROUND.get(u.weapon_for(null).school, [])
		var best := Vector2i(-999, -999)
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var t := v.cell + d
			if _free(battle, t, u) and ground.has(battle.field.surface_at(t)) and (best.x == -999 or Grid.distance(t, u.cell) < Grid.distance(best, u.cell)):
				best = t
		if best.x != -999:
			_step(battle, v, best)
	if v.cell == from:
		for i in tiles:
			var d := u.cell - v.cell
			var step := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
			var to := v.cell + step
			if step == Vector2i.ZERO or not _free(battle, to, u):
				break
			_step(battle, v, to)
	if v.cell != from:
		battle.log_message.emit("%s is pulled in" % v.unit_name)
		rows.append({"unit": v, "amount": 0, "effect": true, "info": {}, "died": false, "hp_after": v.hp, "report": {},
				"pushed_from": from, "pushed_height": from_h})

static func _free(battle: Object, c: Vector2i, u: Unit) -> bool:
	return c != u.cell and battle.grid.has_tile(c) and not battle.grid.walls.has(c) and battle.unit_at(c) == null and battle.down_at(c) == null

static func _step(battle: Object, v: Unit, to: Vector2i) -> void:
	v.cell = to
	v.height = battle.grid.height_at(to)
	battle._sync_follow_casts(v)
	battle._enter_ground(v)

## Battle: an enemy committed `a` at `cell`. Watchman's Lantern refills the unit it is aimed at, once a round per unit.
static func _lantern(battle: Object, user: Unit, a: Ability, cell: Vector2i) -> void:
	var t: Unit = battle.unit_at(cell)
	if t == null or t.side == user.side or t.item_state.has(&"lantern_used"):
		return
	for w: Unit in battle.units:
		if w.side != t.side or not w.is_alive() or w.is_down() or not has(w, LANTERN):
			continue
		var g := group(w)
		var radius := 1 if g == Group.HEAVY else (3 if g == Group.RANGED else 2)
		if Grid.distance(w.cell, t.cell) > radius:
			continue
		var n := 8 if g == Group.HEAVY else (3 if g == Group.RANGED else 4)
		if g == Group.STAFF:
			_refill(t, 6, true)
			_refill(t, 2, false)
		else:
			_refill(t, n, a.damage_type == Ability.DamageType.MAGICAL)
		t.item_state[&"lantern_used"] = true
		battle.log_message.emit("%s's Watchman's Lantern steadies %s" % [w.unit_name, t.unit_name])
		return

## Battle._apply_skill_status / _consume_stacks: an enemy skill put bad status `id` on `victim`. Spite Pennant.
static func on_status(battle: Object, attacker: Unit, victim: Unit, id: StringName) -> void:
	if attacker == null or attacker.side == victim.side or not Tuning.BAD_STATUSES.has(id) or not victim.has_status(id):
		return
	for w: Unit in battle.units:
		if w.side == victim.side and w.is_alive() and not w.is_down() and has(w, PENNANT) and Grid.distance(w.cell, victim.cell) <= 2:
			victim.item_state[&"pennant"] = group(w)
			victim.item_state.erase(&"pennant_seen")
			battle.log_message.emit("%s's Spite Pennant: %s's next attack deals +2" % [w.unit_name, victim.unit_name])
			return

## Battle.pass_energy: Courier's Satchel on the passer.
static func on_pass(battle: Object, from: Unit, to: Unit) -> void:
	if not has(from, COURIER):
		return
	to.item_state[&"rally_ap"] = _stacks(to, &"rally_ap") + 1
	match group(from):
		Group.LIGHT:
			to.item_state[&"courier_move"] = 1
		Group.HEAVY:
			_refill(to, 4, false)
		Group.RANGED:
			to.item_state[&"courier_range"] = 1
	battle.log_message.emit("%s's Courier's Satchel: %s starts its next turn with +1 AP" % [from.unit_name, to.unit_name])

## Battle._begin_turn for `unit`: its Set, Hunted and SPD cut run out when their owner's or its own turn comes.
static func _support_turn_start(battle: Object, unit: Unit) -> void:
	for e: Unit in battle.units:
		if e.item_state.get(SET_KEY) == unit:
			e.item_state.erase(SET_KEY)
			e.item_state.erase(&"set_left")
		if e.item_state.get(HUNT_KEY) == unit:
			e.item_state.erase(HUNT_KEY)
			e.item_state.erase(&"hunted_hits")
	if unit.item_state.has(&"spd_down"):
		unit.spd += _stacks(unit, &"spd_down")
		unit.item_state.erase(&"spd_down")
	if unit.item_state.has(&"pennant"):
		if unit.item_state.has(&"pennant_seen"):
			unit.item_state.erase(&"pennant")
			unit.item_state.erase(&"pennant_seen")
		else:
			unit.item_state[&"pennant_seen"] = true
	if unit.item_state.has(&"courier_move"):
		unit.item_state.erase(&"courier_move")
		unit.item_state[&"courier_move_now"] = 1

## Battle._base_victims: Wide Chalice's +1 radius on area skills and spells.
static func area_bonus(u: Unit, a: Ability) -> int:
	return 1 if has(u, WIDE) and a.area_radius > 0 and _magic_act(u, a) else 0

## Battle._base_victims: Wide Chalice keeps `who` out of `u`'s area or shape.
static func spares(u: Unit, a: Ability, who: Unit) -> bool:
	if not has(u, WIDE) or who.side != u.side or who == u:
		return false
	if a.area_radius > 0 and _magic_act(u, a):
		return true
	if not is_weapon_attack(u, a):
		return false
	match family(u):
		Weapons.Type.SPEAR:
			return group(u) == Group.LIGHT
		Weapons.Type.AXE:
			return true
		Weapons.Type.CROSSBOW:
			return true
	return false

## Support items' forecast lines for `attacker` on `target`.
static func _support_lines(attacker: Unit, target: Unit, a: Ability, units: Array) -> Array[String]:
	var lines: Array[String] = []
	if set_advantage(attacker, target):
		lines.append("Set by %s: Advantage" % (set_by_ally(attacker, target) as Unit).unit_name)
	var hunt := hunted_bonus(attacker, target, a)
	if hunt > 0:
		lines.append("Hunted: +%d" % hunt)
	if has(attacker, DROVER) and is_weapon_attack(attacker, a):
		lines.append("Drover's Crook: pulls %d" % (2 if group(attacker) == Group.RANGED else 1))
	if has(attacker, WIDE) and (a.area_radius > 0 and _magic_act(attacker, a) or is_weapon_attack(attacker, a) and family(attacker) in [Weapons.Type.SPEAR, Weapons.Type.AXE, Weapons.Type.CROSSBOW]):
		lines.append("Wide Chalice: allies are spared")
	if (is_skill(a) or is_spell(a)) and not is_weapon_attack(attacker, a) and not target.item_state.has(&"lantern_used"):
		for w: Unit in units:
			if w.side == target.side and w.is_alive() and not w.is_down() and has(w, LANTERN):
				var g := group(w)
				if Grid.distance(w.cell, target.cell) <= (1 if g == Group.HEAVY else (3 if g == Group.RANGED else 2)):
					lines.append("Lantern: +%d %s first" % [8 if g == Group.HEAVY else (3 if g == Group.RANGED else (6 if g == Group.STAFF else 4)),
							"Barrier" if a.damage_type == Ability.DamageType.MAGICAL or g == Group.STAFF else "Armor"])
					break
	return lines
