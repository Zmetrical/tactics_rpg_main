extends Button
## A stash row: just the item name, or a grey blank. Kind, properties and the ability it grants
## are in the hover tooltip card, the same card style the hotbar's gear slots use.

const AbilityText = preload("res://ui/shared/ability_text.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")

## The item this row shows; null for an empty row.
var item: Item = null
var _tip := {}

func setup(p_item: Item) -> void:
	item = p_item
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	disabled = item == null
	if item == null:
		text = "-"
		_tip = {}
		tooltip_text = ""
		return
	text = item.display_name if item.count <= 1 else "%s x%d" % [item.display_name, item.count]
	_tip = tip_for(item)
	tooltip_text = item.display_name

static func tip_for(p_item: Item) -> Dictionary:
	return ItemText.tooltip(p_item)

func _make_custom_tooltip(_for_text: String) -> Object:
	return TooltipCard.build(_tip) if not _tip.is_empty() else null
