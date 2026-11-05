extends Node
## Autoload "TooltipMotion". Every tooltip in the game slides out from the cursor, like a tab, plain text and cards alike:
## it watches for Godot's tooltip popup instead of asking each control to take part.
## The popup is moved, not its contents: contents moved inside it would be cut off at its edge.

const SLIDE := 14       # pixels it starts nearer the cursor
const TIME := 0.12      # short: rule 1 of docs/ui/motion_rules.md, a hover answers at once

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	if node is PopupPanel:
		_slide.call_deferred(node)   # deferred: Godot places the popup just after adding it

## Godot's tooltip is a plain PopupPanel, told apart by its theme variation.
static func is_tooltip(node: Node) -> bool:
	return node is PopupPanel and (node as Window).theme_type_variation == &"TooltipPanel"

func _slide(popup: Window) -> void:
	if not is_instance_valid(popup) or not popup.visible or not is_tooltip(popup):
		return
	var home := popup.position
	var cursor := get_tree().root.get_mouse_position()
	var below := float(home.y) + float(popup.size.y) * 0.5 > cursor.y
	popup.position = home + Vector2i(0, -SLIDE if below else SLIDE)
	var t := popup.create_tween()
	t.set_ignore_time_scale(true)
	t.tween_property(popup, "position", home, TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	popup.set_meta(&"slide", t)
	popup.set_meta(&"slide_home", home)

## Ends a slide at once, for whoever is about to move the popup itself.
static func settle(popup: Window) -> void:
	if popup.has_meta(&"slide"):
		var t: Tween = popup.get_meta(&"slide")
		if t.is_valid() and t.is_running():
			t.kill()
			popup.position = popup.get_meta(&"slide_home")
