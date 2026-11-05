extends RefCounted
## The HUD palette, warm to sit with the scenery's parchment and brown ink: the only place HUD colours are defined.
## The theme (tactics_theme.tres) mirrors INK / PANEL / INK_LIGHT; keep them in sync if you change them.
##
## Eight core tokens, plus three meter colours so Magic Barrier / Armor Shred / Fracture
## stay tellable apart from the health bar.

# --- core ---
## Screen background / empty track behind a bar.
const BG := Color("d8ceb0")
## Panel and text-box fill.
const PANEL := Color("f8f2df")
## Text, borders, and the "selected" fill.
const INK := Color("2f2620")
## Secondary text, disabled borders.
const INK_LIGHT := Color("85755f")
const HP_GREEN := Color("5d9e4a")
const HP_YELLOW := Color("e0b040")
const HP_RED := Color("c0492f")
## Player side, aiming outline, magic barrier.
const ACCENT := Color("3f6f96")

# --- meters ---
## Two colours, the same on every screen: a pool and the stacks that wear it down share one. Armor and Shred grey, Barrier and Fracture violet.
const MAGIC_BARRIER := Color("7a5c96")
const PHYSICAL_ARMOR := Color("8f8878")
const ARMOR_SHRED := PHYSICAL_ARMOR
const FRACTURE := MAGIC_BARRIER
## Dark gray for every "this would be spent / lost" preview: movement tiles, AP, and the damage an attack would deal.
const SPENT_PREVIEW := Color("5f5548")
## Filled part of a bar that is switched off (bar locked: text playing, window open, not the player's input).
const DISABLED_FILL := Color("b5ab94")
const MOVE_PREVIEW := SPENT_PREVIEW

## HP bar turns yellow at or below this share of max, red at or below the next.
const HP_YELLOW_AT := 0.5
const HP_RED_AT := 0.2

## Pokemon-style health colour: green above half, yellow down to a fifth, red below that.
static func hp_color(ratio: float) -> Color:
	if ratio <= HP_RED_AT:
		return HP_RED
	if ratio <= HP_YELLOW_AT:
		return HP_YELLOW
	return HP_GREEN
