extends RefCounted
## Wording and slot data for the Status section of the equipment window: one icon per status effect on a unit
## (Unit.statuses) plus its Armor Shred and Fracture stacks. Plain data, same shape the hotbar slots take.

const Palette = preload("res://ui/theme/gbc_palette.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")

## id -> {name, short, text}. Unknown ids still show, with a capitalised name.
const INFO := {
	&"exposed": {"name": "Exposed I", "short": "EXPO", "text": "Attacks against this unit have Advantage."},
	&"restrained": {"name": "Restrained I", "short": "RSTR", "text": "Attacks against this unit have Advantage."},
	&"obscured": {"name": "Obscured I", "short": "OBSC", "text": "Attacks against this unit have Disadvantage."},
	&"rusted": {"name": "Rusted I", "short": "RUST", "text": "An item's hits have lowered this unit's Armor while this lasts."},
	&"dented_1": {"name": "Dented I", "short": "DNT1", "text": "-4 Armor."},
	&"armor_up": {"name": "Armor Up", "short": "ARM+", "text": "Armor raised by a skill, plate or item. Only the highest Armor Up counts."},
	&"barrier_up": {"name": "Barrier Up", "short": "BAR+", "text": "Barrier raised by a skill, plate or item. Only the highest Barrier Up counts."},
	&"still": {"name": "Still", "short": "STIL", "text": "Gains no stacks and no bad statuses until its next turn."},
	&"reflect": {"name": "Spines", "short": "SPIN", "text": "Melee attackers are hurt by a share of the damage they deal, until its next turn."},
	&"wet": {"name": "Wet I", "short": "WET", "text": "Soaked. Some water and ice skills hit it harder."},
	&"stun": {"name": "Stunned III", "short": "STUN", "text": "Broken from Armor Shred. Loses its next turn, and attacks against it have Advantage until then. A boss loses AP instead."},
	&"silence": {"name": "Silenced III", "short": "SILN", "text": "Broken from Fracture. No magic on its next turn, and attacks against it have Advantage."},
	&"movement_cripple": {"name": "Slow II", "short": "SLOW", "text": "Crippled from Armor Shred. Each AP walks half as far on its next turn."},
	&"slow_1": {"name": "Slow I", "short": "SLW1", "text": "Each AP walks 1 tile less on its next turn, never below 1."},
	&"slow_3": {"name": "Slow III", "short": "SLW3", "text": "Can't walk or use Mobility skills on its next turn. It can still attack, and others can still move it. A boss gets Slow II instead."},
	&"vulnerable_1": {"name": "Vulnerable I", "short": "VUL1", "text": "Takes 10% more damage from every hit."},
	&"vulnerable_2": {"name": "Vulnerable II", "short": "VUL2", "text": "Takes 20% more damage from every hit."},
	&"vulnerable_3": {"name": "Vulnerable III", "short": "VUL3", "text": "Takes 30% more damage from every hit. A boss gets Vulnerable II instead."},
	&"cast_cripple": {"name": "Strained II", "short": "STRN", "text": "Crippled from Fracture. Abilities cost 1 more AP on its next turn."},
	&"battle_hymn": {"name": "Battle Hymn", "short": "HYMN", "text": "STR, DEX and INT mods are 2 higher."},
	&"challenged": {"name": "Challenged I", "short": "CHAL", "text": "Challenger's Mark: deals less damage to anyone but the unit that Challenged it."},
	&"challenged_2": {"name": "Challenged II", "short": "CHL2", "text": "Deals 40% less to anyone but the unit that Challenged it."},
	&"challenged_3": {"name": "Challenged III", "short": "CHL3", "text": "Can attack only the unit that Challenged it on its next turn. A boss gets Challenged II instead."},
	&"dragging_1": {"name": "Dragging I", "short": "DRG1", "text": "Its next turn came 10 ticks later."},
	&"dragging_2": {"name": "Dragging II", "short": "DRG2", "text": "Its next turn came 20 ticks later."},
	&"dragging_3": {"name": "Dragging III", "short": "DRG3", "text": "Its next turn came 40 ticks later. A boss gets Dragging II instead."},
	&"stiff_neck_1": {"name": "Stiff Neck I", "short": "STF1", "text": "It turns at most once on its next turn."},
	&"stiff_neck_2": {"name": "Stiff Neck II", "short": "STF2", "text": "It can't turn on its next turn."},
	&"flat_footed_1": {"name": "Flat-Footed I", "short": "FLT1", "text": "It makes no opportunity attacks on its next turn."},
	&"flat_footed_2": {"name": "Flat-Footed II", "short": "FLT2", "text": "It makes no reactions at all: no opportunity attacks, no Instants."},
	&"concealed": {"name": "Concealed", "short": "CNCL", "text": "Started its turn in Smoke: its walking draws no opportunity attacks until it attacks or its turn ends."},
	&"lurking": {"name": "Lurking", "short": "LURK", "text": "While it stands in Smoke it meets its weapon's Advantage condition."},
	&"winded_1": {"name": "Winded I", "short": "WND1", "text": "Starts its next turn with 1 AP less."},
	&"winded_2": {"name": "Winded II", "short": "WND2", "text": "Starts its next turn with 2 AP less."},
	&"elusive": {"name": "Elusive", "short": "ELUS", "text": "Attacks against it have Disadvantage."},
	&"sighted_1": {"name": "Sighted I", "short": "SGT1", "text": "Attacks against it get +10% to hit."},
	&"sighted_2": {"name": "Sighted II", "short": "SGT2", "text": "Attacks against it get +20% to hit."},
	&"sighted_3": {"name": "Sighted III", "short": "SGT3", "text": "Attacks against it get +30% to hit."},
	&"suppressed_1": {"name": "Suppressed I", "short": "SUP1", "text": "Its attacks get -15% to hit on its next turn."},
	&"suppressed_2": {"name": "Suppressed II", "short": "SUP2", "text": "Its attacks have Disadvantage on its next turn."},
	&"suppressed_3": {"name": "Suppressed III", "short": "SUP3", "text": "It can't attack on its next turn. A boss gets Suppressed II instead."},
	&"rattled_1": {"name": "Rattled I", "short": "RTL1", "text": "Its Instants roll one damage step less."},
	&"rattled_2": {"name": "Rattled II", "short": "RTL2", "text": "It can use only one Instant a round."},
	&"rattled_3": {"name": "Rattled III", "short": "RTL3", "text": "It can't use Instants until its next turn. A boss gets Rattled II instead."},
	&"planted": {"name": "Planted", "short": "PLNT", "text": "Its shots reach farther until it walks."},
	&"spotter": {"name": "Spotter", "short": "SPOT", "text": "A Deadeye's shots at enemies near it hit more often."},
	&"spooked_1": {"name": "Spooked I", "short": "SPK1", "text": "At its next turn start it steps 1 tile away from the one that spooked it."},
	&"spooked_2": {"name": "Spooked II", "short": "SPK2", "text": "At its next turn start it steps 2 tiles away from the one that spooked it."},
	&"spooked_3": {"name": "Spooked III", "short": "SPK3", "text": "It spends its whole walk going away on its next turn, but can still act. A boss gets Spooked II instead."},
	&"long_eye": {"name": "Long Eye", "short": "LEYE", "text": "Its Crossbow uses the Bow's maximum-range condition in place of its own."},
	&"conductive_1": {"name": "Conductive I", "short": "CND1", "text": "Lightning that hits it also hits each enemy within 1 of it."},
	&"conductive_2": {"name": "Conductive II", "short": "CND2", "text": "Lightning that hits it also hits each enemy within 2 of it."},
	&"linked_1": {"name": "Linked I", "short": "LNK1", "text": "Damage to it also deals 25% to the enemy it is tied to."},
	&"linked_2": {"name": "Linked II", "short": "LNK2", "text": "Damage to it also deals 50% to the enemy it is tied to."},
	&"insulated": {"name": "Insulated", "short": "INSL", "text": "Lightning passes it by, even in water."},
	&"reverb_1": {"name": "Reverb I", "short": "RVB1", "text": "The next lightning hit on it rings again 10 ticks later, for half."},
	&"reverb_2": {"name": "Reverb II", "short": "RVB2", "text": "The next lightning hit on it rings again 10 ticks later, in full."},
	&"held_1": {"name": "Held I", "short": "HLD1", "text": "Each tile it walks out of water costs one more."},
	&"held_2": {"name": "Held II", "short": "HLD2", "text": "It can't leave the water on its next turn."},
	&"hardwater": {"name": "Hardwater", "short": "HRDW", "text": "Physical hits are cut by its Barrier when that is higher than its Armor."},
	&"phantom": {"name": "Phantom", "short": "PHNT", "text": "Half the HP it loses stays as grey Phantom Health. If it hurts an enemy on its next turn, that becomes real HP; if not, it is lost."},
	&"tidal_focus": {"name": "Tidal Focus", "short": "TDFC", "text": "Its next spell has Advantage against a Wet I target."},
	&"siphon": {"name": "Siphon", "short": "SIPH", "text": "Its damage to Wet I enemies gives its nearest ally that much Barrier Up, at most +6."},
	&"chilled_1": {"name": "Chilled I", "short": "CLD1", "text": "Its AC counts 2 lower."},
	&"chilled_2": {"name": "Chilled II", "short": "CLD2", "text": "Its AC counts 4 lower."},
	&"frozen_3": {"name": "Frozen III", "short": "FRZ3", "text": "Loses its next turn, and attacks against it have Advantage. A boss gets Chilled II instead."},
	&"brittle_1": {"name": "Brittle I", "short": "BRT1", "text": "The next physical hit on it deals 25% more."},
	&"brittle_2": {"name": "Brittle II", "short": "BRT2", "text": "The next physical hit on it deals 50% more."},
	&"encased": {"name": "Encased", "short": "ENCS", "text": "Takes no damage from the next hit before its next turn, and skips that turn."},
	&"frost_shell": {"name": "Frost Shell", "short": "SHEL", "text": "In a shell with its own HP: it can't be targeted from range, heals 1d4 at the start of every unit's turn, and skips its next turn."},
	&"transfixed_1": {"name": "Transfixed I", "short": "TRF1", "text": "At its turn start it turns to face the Firebrand."},
	&"transfixed_2": {"name": "Transfixed II", "short": "TRF2", "text": "It turns to face the Firebrand and can't turn away on its turn."},
	&"transfixed_3": {"name": "Transfixed III", "short": "TRF3", "text": "It loses its next turn, staring. A boss gets Transfixed II instead."},
	&"washed_out_1": {"name": "Washed Out I", "short": "WSH1", "text": "It can't get Advantage from its position."},
	&"washed_out_2": {"name": "Washed Out II", "short": "WSH2", "text": "It can't get Advantage at all."},
	&"blinded": {"name": "Blinded", "short": "BLND", "text": "It faced an ally Firebrand's light: its attacks have Disadvantage until it turns."},
	&"shaded_eyes": {"name": "Shaded Eyes", "short": "SHDE", "text": "It can't be Blinded by the Firebrand's light."},
	&"burning_1": {"name": "Burning I", "short": "BRN1", "text": "Takes 1 fire damage at its turn start."},
	&"burning_2": {"name": "Burning II", "short": "BRN2", "text": "Takes 2 fire damage at its turn start."},
	&"engulfed_3": {"name": "Engulfed III", "short": "ENG3", "text": "Loses its next turn and takes 1d6. A boss gets Burning II instead."},
	&"spreading_1": {"name": "Spreading I", "short": "SPR1", "text": "At its turn start its Burning spreads to one unit next to it."},
	&"spreading_2": {"name": "Spreading II", "short": "SPR2", "text": "At its turn start its Burning spreads to every unit next to it."},
	&"scorched_1": {"name": "Scorched I", "short": "SCR1", "text": "Fire damage on it is 25% higher."},
	&"scorched_2": {"name": "Scorched II", "short": "SCR2", "text": "Fire damage on it is 50% higher."},
	&"fireproof": {"name": "Fireproof", "short": "FPRF", "text": "Takes no fire damage."},
	&"firebreak": {"name": "Firebreak", "short": "FBRK", "text": "Enemies can't walk through its channeled fire."},
	&"burnt_out": {"name": "Burnt Out", "short": "BOUT", "text": "It can't cast fire this turn."},
	&"wilted_1": {"name": "Wilted I", "short": "WLT1", "text": "Healing it receives is halved."},
	&"wilted_2": {"name": "Wilted II", "short": "WLT2", "text": "Healing it receives does nothing."},
	&"healing": {"name": "Healing", "short": "HEAL", "text": "Restores HP at the start of each of its turns."},
	&"lifebond": {"name": "Lifebond", "short": "LFBD", "text": "Its hits restore HP to it."},
	&"ward_seed": {"name": "Ward Seed", "short": "WSED", "text": "It can't gain a tier I bad status."},
	&"empowered": {"name": "Empowered", "short": "EMPW", "text": "Its next tiered skill counts one tier higher, at the cost of its own."},
	&"pollen": {"name": "Pollen", "short": "POLN", "text": "Its next hit is die steps up."},
	&"snared_1": {"name": "Snared I", "short": "SNR1", "text": "Restrained I: attacks on it have Advantage."},
	&"snared_2": {"name": "Snared II", "short": "SNR2", "text": "Restrained I, and it can't walk."},
	&"snared_3": {"name": "Snared III", "short": "SNR3", "text": "Bound fast: it loses its next turn."},
	&"disarmed_1": {"name": "Disarmed I", "short": "DSA1", "text": "Its weapon attacks and weapon skills are a die step down."},
	&"disarmed_2": {"name": "Disarmed II", "short": "DSA2", "text": "It can't use weapon attacks or weapon skills."},
	&"tangled_1": {"name": "Tangled I", "short": "TNG1", "text": "When it walks, the unit it is tied to is dragged 1 tile after it."},
	&"tangled_2": {"name": "Tangled II", "short": "TNG2", "text": "When it walks, the unit it is tied to is dragged 2 tiles after it."},
	&"briar_ward": {"name": "Briar Ward", "short": "BRWD", "text": "Brambles don't Restrain it or stop its walk."},
	&"petrified_1": {"name": "Petrified I", "short": "PTR1", "text": "Each AP walks 1 tile less."},
	&"petrified_2": {"name": "Petrified II", "short": "PTR2", "text": "It can't walk."},
	&"petrified_3": {"name": "Petrified III", "short": "PTR3", "text": "Turned to stone: it loses its next turn and takes half damage until then."},
	&"sunk_1": {"name": "Sunk I", "short": "SNK1", "text": "It counts as standing 1 height level lower."},
	&"sunk_2": {"name": "Sunk II", "short": "SNK2", "text": "It counts as standing 2 height levels lower."},
	&"ironhide": {"name": "Ironhide", "short": "IRON", "text": "+2 AC."},
	&"stoneform": {"name": "Stoneform", "short": "STFM", "text": "Takes half damage, and can't walk."},
	&"rooted": {"name": "Rooted", "short": "ROOT", "text": "Its feet are stone: it can't walk."},
	&"tailwind": {"name": "Tailwind", "short": "TAIL", "text": "The wind at its back: more Move this turn."},
	&"headwind": {"name": "Headwind", "short": "HEAD", "text": "Wind in its face: its ranged attacks reach 2 tiles less."},
	&"combustible": {"name": "Combustible", "short": "CMBS", "text": "The next fire hit on it explodes round it, radius 1, growing to 3 with its turns."},
	&"kindled": {"name": "Kindled", "short": "KNDL", "text": "It counts as standing on fire for a Firebrand's Advantage."},
	&"barrage": {"name": "Barrage", "short": "BRG", "text": "Its shots hit several enemies in the lane in front of it, each for half, until it walks."},
	&"airborne": {"name": "Airborne", "short": "AIR", "text": "Carried on the wind: it walks over units and ground, and melee can't hit it."},
	&"burrowed": {"name": "Burrowed", "short": "BURR", "text": "Underground: it can't be targeted and can't act."},
	&"hourglass": {"name": "Hourglass Armor", "short": "HGLS", "text": "Its next big physical hit lands slowly, over 6 ticks."},
	&"guarded": {"name": "Guarded", "short": "GURD", "text": "+4 Armor and +4 Barrier."},
}

static func _turns(n: int) -> String:
	return "%d turn%s left" % [n, "" if n == 1 else "s"]

static func _color_for(id: StringName) -> Color:
	match id:
		&"wet":
			return Palette.ACCENT
		&"obscured":
			return Palette.INK_LIGHT
	return Palette.HP_RED

## One slot row per thing worth showing, in a stable order: stacks first, then status effects by id.
## Row keys match HotbarSlot.set_data: id, short, usable, cooldown (the number drawn in the corner), tip. `accent` is extra.
static func entries(u: Unit) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if u.armor_shred_stacks > 0:
		out.append(_stack_row(out.size(), "Armor Shred", "SHRD", u.armor_shred_stacks, Palette.ARMOR_SHRED,
			"Physical hits have worn this unit down. It keeps them only while hits keep adding more. A skill that consumes Shred spends 3 to Cripple or 5 to Break."))
	if u.fracture_stacks > 0:
		out.append(_stack_row(out.size(), "Fracture", "FRAC", u.fracture_stacks, Palette.FRACTURE,
			"Magical hits have cracked this unit. It keeps them only while hits keep adding more. A skill that consumes Fracture spends 3 to Cripple or 5 to Break."))
	var ids: Array = u.statuses.keys()
	ids.sort()
	for id: StringName in ids:
		var turns := int(u.statuses[id])
		if turns <= 0:
			continue
		var info: Dictionary = INFO.get(id, {"name": String(id).capitalize(), "short": String(id).substr(0, 4).to_upper(), "text": ""})
		if id == &"armor_up" or id == &"barrier_up":   # the points it gives right now
			info = info.duplicate()
			info["text"] = "+%d %s. %s" % [u.defense_buff(id == &"armor_up"), "Armor" if id == &"armor_up" else "Barrier", info["text"]]
		out.append({
			"id": out.size(), "short": info["short"], "usable": true, "cooldown": turns, "accent": _color_for(id),
			"tip": {"title": info["name"], "subtitle": "STATUS", "body": info["text"], "footer": [_turns(turns)]},
		})
	if WeaponVariants.braced(u):
		out.append({
			"id": out.size(), "short": "BRCD", "usable": true, "cooldown": 0, "accent": Palette.ACCENT,
			"tip": {"title": "Braced", "subtitle": "ITEM", "body": "Standfast Greaves: hasn't walked this turn, so it takes less damage and can't be pushed.", "footer": []},
		})
	for row: Array in ITEM_STATES:
		var raw: Variant = u.item_state.get(row[0])
		var n := 0 if raw == null else (1 if raw is Object else (int(raw) if not raw is bool else (1 if raw else 0)))
		if n <= 0:
			continue
		out.append({
			"id": out.size(), "short": row[2], "usable": true, "cooldown": n, "accent": Palette.ACCENT,
			"tip": {"title": row[1], "subtitle": "ITEM", "body": row[3], "footer": []},
		})
	return out

## What a weapon-variant item has built on this unit (Unit.item_state): key, name, short name, text. The corner number is the count.
const ITEM_STATES := [
	[&"focused", "Focused", "FOCS", "An enemy's Focus Engine is on this unit: each hit in a row from it deals 2 more per stack."],
	[&"fury", "Focus", "FOCU", "Focus Engine stacks: +2 damage each against the Focused enemy."],
	[&"reaper", "Reaper's Meter", "REAP", "+1 damage each, until the battle ends. Lost on going Down."],
	[&"coil_charges", "Stormcoil", "COIL", "Stored charges. A landed hit with another enemy near its target arcs."],
	[&"ember", "Ember Edge lit", "EMBR", "The next weapon attack this turn deals +6."],
	[&"surge_lit", "Spellsurge", "SURG", "The next weapon attack this turn deals +2."],
	[&"sunder_ac", "Sundered", "SUND", "-1 AC per stack: everyone hits this unit more often."],
	[&"rampart", "Rampart", "RAMP", "Rampart Ledger stacks: the first landed weapon attack this turn turns them into Armor Up."],
	[&"ward", "Ward", "WARD", "Reprisal Veil: the next skill or spell deals +2 a stack. A hit to HP clears them."],
	[&"torment", "Tormented", "TORM", "Smolderglass: takes this much magic damage at its turn start. Being Wet ends it."],
	[&"overflow", "Overflow", "OVFL", "Overflow Phial: the next skill or spell deals +3 a stack."],
	[&"concord", "Concord", "CONC", "Concord Thurible: the next skill or spell deals this much more."],
	[&"windstep", "Windstep", "WIND", "Windstep Boots: tiles of walking that cost no AP this turn, if the walk ends in the right place."],
	[&"set_left", "Set", "SET", "Opener's Gauntlet: the next ally attack on this unit has Advantage. The number is how many are left."],
	[&"hunted_hits", "Hunted", "HUNT", "Hunting Horn: allies' hits on this unit deal +1 for each hit already landed on it."],
	[&"spd_down", "SPD down", "SPD-", "Sandglass Rivet: SPD is this much lower until its next turn starts."],
	[&"pennant", "Spite", "SPIT", "Spite Pennant: the next weapon attack deals +2."],
	[&"grudge", "Grudge", "GRDG", "Grudgekeeper: extra damage this turn from the stacks enemies put on this unit."],
]

static func _stack_row(index: int, title: String, short: String, stacks: int, color: Color, text: String) -> Dictionary:
	return {
		"id": index, "short": short, "usable": true, "cooldown": stacks, "accent": color,
		"tip": {"title": title, "subtitle": "STACKS", "body": text, "footer": ["%d stack%s" % [stacks, "" if stacks == 1 else "s"]]},
	}
