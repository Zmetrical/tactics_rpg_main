extends RefCounted
## Not used by new runs while data/run/explore_tuning.gd EXPLORE_MODE is on (exploration mode, docs/exploration/exploration_mode.md); kept for the dice board and its tests.
## Movement roll (overworld-board-design-v5.md 5.1). Static, pure: the rng is the only source of chance.
## 1d6, or the dice item's die, plus SPD_BONUS when the party's fastest living member has spd >= SPD_BONUS_THRESHOLD.
## Dice items (Item.board_effect): &"double_die" 2d6, &"short_die" 1d3 (precise landing), &"fixed_die" a chosen 1..6 (`fixed`),
## &"lucky_die" two rolls, the higher kept (the spec's "keep either": the higher is never worse for movement, the card shows both).
const T = preload("res://data/run/board_tuning.gd")

## -> {value, faces: Array[int] (dice rolled), sides, bonus, bonus_text, item, text}. `party` = Array of RunState.PartyMember.
static func roll(effect: StringName, party: Array, rng: RandomNumberGenerator, fixed: int = 0) -> Dictionary:
	var faces: Array[int] = []
	var sides := T.DIE_SIDES
	var base := 0
	match effect:
		&"double_die":
			faces = [rng.randi_range(1, sides), rng.randi_range(1, sides)]
			base = faces[0] + faces[1]
		&"short_die":
			sides = T.SHORT_DIE_SIDES
			faces = [rng.randi_range(1, sides)]
			base = faces[0]
		&"fixed_die":
			faces = [clampi(fixed, 1, sides)]
			base = faces[0]
		&"lucky_die":
			faces = [rng.randi_range(1, sides), rng.randi_range(1, sides)]
			base = maxi(faces[0], faces[1])
		_:
			faces = [rng.randi_range(1, sides)]
			base = faces[0]
	var fast := fastest(party)
	var bonus := 0
	var bonus_text := ""
	if fast != null and fast.unit_data.spd >= T.SPD_BONUS_THRESHOLD:
		bonus = T.SPD_BONUS
		bonus_text = "+%d (%s SPD %d)" % [bonus, fast.unit_data.display_name, fast.unit_data.spd]
	var parts := PackedStringArray()
	for f in faces:
		parts.append(str(f))
	var dice_text := " + ".join(parts) if effect == &"double_die" else (" / ".join(parts) + " (best)" if effect == &"lucky_die" else parts[0])
	var text := dice_text if bonus == 0 else "%s %s" % [dice_text, bonus_text]
	return {"value": base + bonus, "faces": faces, "sides": sides, "bonus": bonus, "bonus_text": bonus_text, "item": effect, "text": text}

## The living member with the highest spd (first in party order on ties), null when everyone is down.
static func fastest(party: Array) -> Object:
	var best: Object = null
	for m in party:
		if m.current_hp <= 0:
			continue
		if best == null or m.unit_data.spd > best.unit_data.spd:
			best = m
	return best
