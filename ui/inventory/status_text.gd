extends RefCounted
## Wording and slot data for the Status section of the equipment window: one icon per status effect on a unit
## (Unit.statuses) plus its Armor Shred and Fracture stacks. Plain data, same shape the hotbar slots take.

const Palette = preload("res://ui/theme/gbc_palette.gd")
const Unit = preload("res://scripts/battle/unit.gd")

## id -> {name, short, text}. Unknown ids still show, with a capitalised name.
const INFO := {
	&"exposed": {"name": "Exposed", "short": "EXPO", "text": "Attacks against this unit have Advantage."},
	&"restrained": {"name": "Restrained", "short": "RSTR", "text": "Attacks against this unit have Advantage."},
	&"obscured": {"name": "Obscured", "short": "OBSC", "text": "Attacks against this unit have Disadvantage."},
	&"rusted": {"name": "Rusted", "short": "RUST", "text": "An item's hits have lowered this unit's physical resist while this lasts."},
	&"still": {"name": "Still", "short": "STIL", "text": "Gains no stacks and no bad statuses until its next turn."},
	&"reflect": {"name": "Spines", "short": "SPIN", "text": "Melee attackers are hurt by a share of the damage they deal, until its next turn."},
	&"wet": {"name": "Wet", "short": "WET", "text": "Soaked. Some water and ice skills hit it harder."},
	&"stun": {"name": "Stunned", "short": "STUN", "text": "Broken from Armor Shred. Loses its next turn, and attacks against it have Advantage until then. A boss loses AP instead."},
	&"silence": {"name": "Silenced", "short": "SILN", "text": "Broken from Fracture. No magic on its next turn, and attacks against it have Advantage."},
	&"movement_cripple": {"name": "Slowed", "short": "SLOW", "text": "Crippled from Armor Shred. Each AP walks half as far on its next turn."},
	&"cast_cripple": {"name": "Strained", "short": "STRN", "text": "Crippled from Fracture. Abilities cost 1 more AP on its next turn."},
	&"battle_hymn": {"name": "Battle Hymn", "short": "HYMN", "text": "STR, DEX and INT mods are 2 higher."},
	&"stone_skin": {"name": "Stone Skin", "short": "SKIN", "text": "CON and WIS mods are 2 higher."},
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
		out.append({
			"id": out.size(), "short": info["short"], "usable": true, "cooldown": turns, "accent": _color_for(id),
			"tip": {"title": info["name"], "subtitle": "STATUS", "body": info["text"], "footer": [_turns(turns)]},
		})
	return out

static func _stack_row(index: int, title: String, short: String, stacks: int, color: Color, text: String) -> Dictionary:
	return {
		"id": index, "short": short, "usable": true, "cooldown": stacks, "accent": color,
		"tip": {"title": title, "subtitle": "STACKS", "body": text, "footer": ["%d stack%s" % [stacks, "" if stacks == 1 else "s"]]},
	}
