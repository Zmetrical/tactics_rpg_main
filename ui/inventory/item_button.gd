extends Button
## A bag row: just the item name. Kind (one-handed, ring, ...), properties and the ability it grants
## are in the hover tooltip card, the same card style the hotbar's gear slots use.

const AbilityText = preload("res://ui/shared/ability_text.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")

var _tip := {}

func setup(item: Item) -> void:
	text = item.display_name
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	_tip = tip_for(item)
	tooltip_text = item.display_name

static func tip_for(item: Item) -> Dictionary:
	return ItemText.tooltip(item)

func _make_custom_tooltip(_for_text: String) -> Object:
	return TooltipCard.build(_tip)
