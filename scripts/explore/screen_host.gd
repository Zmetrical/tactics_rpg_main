extends Node
## Opens run screens as spatial panels beside the world thing they belong to (docs/ui/spatial_ui.md 3): the explore HUD
## tucks away, the camera glides to frame the anchor and the member, the anchor's panel opens beside it and the member's own
## profile panel (ui/hud/unit_panel_3d.tscn) opens on the opposite side, like attacker and target in combat. Closing reverses it
## and hands the party back to exploration. The game rules stay where they are (campfire_logic.gd, ...); this only shows them.
## Built so far: the campfire (4.1). The other screens still open as flat overlays (explore_view.show_overlay).

const SpatialPanel = preload("res://ui/spatial/spatial_panel.gd")
const PanelRig = preload("res://ui/spatial/panel_rig.gd")
const CampfirePage = preload("res://ui/spatial/pages/campfire_page.gd")
const CampfireLogic = preload("res://scripts/run/campfire_logic.gd")
const ShopPage = preload("res://ui/spatial/pages/shop_page.gd")
const RewardPage = preload("res://ui/spatial/pages/reward_page.gd")
const GearPage = preload("res://ui/spatial/pages/gear_page.gd")
const SkillsPage = preload("res://ui/spatial/pages/skills_page.gd")
const StatsPage = preload("res://ui/spatial/pages/stats_page.gd")
const AbilityCard = preload("res://ui/hud/ability_card.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const LOOT_PROP := "res://scenes/explore/props/chest.tscn"
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Rooms = preload("res://scripts/explore/village_rooms.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const TooltipCard = preload("res://ui/hud/tooltip_card.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const UnitView = preload("res://ui/hud/unit_view.gd")
const PROFILE_SCENE := preload("res://ui/hud/unit_panel_3d.tscn")
const GLIDE := 0.35
const ANCHOR_LIFT := 0.9      # the panel sits by the prop's middle, not its foot
const ANCHOR_HALF := 0.6      # half a prop's width in world units: the panel keeps clear of it
const UNIT_HALF := 0.45
const SCREEN_FRAME_W := 316
## The member panels (gear, skills, stats) share one width, the stats page's (owner, 2026-11-18: "follow the stats").
const MEMBER_FRAME_W := 360

signal closed

var view   # explore_view.gd
var _layer: CanvasLayer
var _panel: Control = null     # SpatialPanel
var _page: Control = null
var _profile: Control = null   # UnitPanel3D of the member
var _anchor: Node3D = null
var _kind := &""
var _anchor_unit = null        # the member a panel belongs to (inventory): it hangs beside them
var _gear_k := 0               # units index whose gear is shown
var _loot: Node3D = null       # the spoils' chest, risen beside the party
var _reward_units: Array = []  # the party's own Units (a gain goes into their free slots)
var _reward_node = null        # RunMap.MapNode the spoils are for
var _member := 0               # party index shown opposite
var _fight = null              # a fight's member panels: its Battle (open_in_fight); null while exploring
var _fight_editable = null     # in a fight: the one Unit whose gear and memory may change

func setup(p_view) -> void:
	view = p_view
	_layer = CanvasLayer.new()
	_layer.name = "SpatialScreens"
	_layer.layer = 3
	add_child(_layer)

func is_open() -> bool:
	return _panel != null

## Campfire beside its fire (or whatever prop opened it; the leader when nothing did).
func open_campfire(anchor: Node3D) -> void:
	_begin(anchor)
	_panel.set_middle()   # the shared middle width; owner, 2026-11-18: in the middle, like the hub's menu
	_panel.set_rig(_member_chest, PanelRig.Slot.S)   # layout rule: straight below the member
	_page = CampfirePage.new()
	_page.chosen.connect(_on_campfire)
	_page.member_picked.connect(_show_member)
	_panel.set_head("CAMPFIRE", "C", Palette.ACCENT)
	_panel.set_page(_page)
	await get_tree().process_frame
	await get_tree().process_frame   # the page has its size
	_panel.open()
	_show_member(view.member_index[view.selected] if view.selected < view.member_index.size() else 0)

## Spoils beside a loot chest that rises next to the party: the gold found, then one of the offered items (a boss: all of
## them). `units`: the party's own Units, in party order (as reward_screen.gd live_units).
## `road` = a road fight: its gold is multiplied (Loot.gold_for, road encounters).
func open_reward(units: Array, road := false) -> void:
	var node := RunMap.MapNode.new()   # layer 0, used only when there is no current node (reward_screen.gd)
	if RunState.node_for_encounter() != null:
		node = RunState.node_for_encounter()
	_reward_node = node
	_reward_units = units
	_loot = _spawn_loot()
	_begin(_loot)
	_panel.set_middle()   # owner, 2026-11-18: the spoils in the middle, like the shop
	_panel.set_rig(_member_chest, PanelRig.Slot.S)   # layout rule: straight below the member
	_kind = &"reward"
	var gold := Loot.gold_for(node, RunState.rng, road)
	RunState.gold += gold
	_page = RewardPage.new()
	_page.gold_found = gold
	if node.type == RunMap.NodeType.BOSS:   # the boss keeps its bigger reward: everything, no choice
		for i in Loot.rolls_for(node):
			var item := Loot.roll_item(RunState.rng, node.depth())
			_page.given.append([item, _take(item)])
	elif Loot.rolls_for(node) > 0:
		_page.offer = Loot.offer(RunState.rng, node, RunState.party)
		_page.skip_gold = Loot.skip_gold(node)
	_page.chosen.connect(_on_reward)
	_page.entry_selected.connect(func(item) -> void:
		_show_item(item))
	_panel.set_head("SPOILS", "L", Palette.ACCENT)
	_panel.set_page(_page)
	await get_tree().process_frame
	await get_tree().process_frame
	_panel.open()
	_show_member(view.member_index[view.selected] if view.selected < view.member_index.size() else 0)

func _on_reward(action: StringName, item: Variant) -> void:
	match action:
		&"take":
			var where := _take(item)
			if where == "":
				_page.took(item, "", "No free slot and the bag is full.")
			else:
				Sound.play(&"ui_gold")
				_page.took(item, where)
				_profile_jolt()
		&"skip":
			RunState.gold += Loot.skip_gold(_reward_node)
			Sound.play(&"ui_gold")
			_page.skipped()
		&"leave":
			close()

## Loot.take: the first member with a free slot, else the bag. Returns who got it ("bag"), or "" when there was no room.
func _take(item) -> String:
	if not Loot.take(item, RunState.bag, _reward_units):
		return ""
	for u in _reward_units:
		for slot in u.equipment.ALL_SLOTS:
			if u.equipment.get_item(slot) == item:
				return u.unit_name
	return "bag"

## The chest the spoils come from: on a free cell next to the leader, rising out of the ground like the room did.
func _spawn_loot() -> Node3D:
	var packed := load(LOOT_PROP) as PackedScene
	if packed == null:
		return null
	var chest := packed.instantiate() as Node3D
	var lead = view.units[view.trail.leader]
	var taken := {}
	for u in view.units:
		taken[u.cell] = true
	var cell: Vector2i = view._free_near(lead.cell + Vector2i(1, 0), taken)
	chest.position = Stage3D.cell_to_world(cell, view.grid.height_at(cell))
	view.stage.active_room.dressing_root.add_child(chest)
	var plan := preload("res://scripts/run/build_plan.gd").new()
	plan.origin = chest.position
	plan.props.append(chest)
	var b: Node = view._new_scene_build()
	b.hide_below(plan)
	b.rise(plan)
	b.finished.connect(b.queue_free)
	return chest

# --- Interact tags (4.7): the usable prop in reach says what it is, above itself -----------------------------------------

const TAG_LIFT := 1.6
const TAG_GLYPH_W := 12
const TAG_PAD := 48
var _tag: Control = null
var _tag_node: Node3D = null

## A small tilted tag above `node`: "F  Trader's cart". Same node and text again: nothing changes.
func show_tag(node: Node3D, text: String) -> void:
	if node == _tag_node and _tag != null and _tag.is_open():
		return
	hide_tag()
	if node == null or text == "":
		return
	_tag_node = node
	_tag = SpatialPanel.new()
	_layer.add_child(_tag)
	var label := Label.new()
	label.text = text
	_tag.set_bare(text.length() * TAG_GLYPH_W + TAG_PAD)
	_tag.above = true   # over its prop, like a name plate   # the HUD's pixel font is 12 px a glyph; plus the frame's margins
	_tag.set_head("", "", Palette.ACCENT)
	_tag.set_page(label)
	_tag.track(view.stage.camera, func() -> Vector3:
		return node.global_position + Vector3(0.0, TAG_LIFT, 0.0) if is_instance_valid(node) else Vector3.ZERO, 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	if _tag != null and _tag_node == node:
		_tag.open()

func hide_tag() -> void:
	if _tag != null and is_instance_valid(_tag):
		var t := _tag
		t.close()
		t.closed.connect(t.queue_free)
	_tag = null
	_tag_node = null

# --- Events: the encounter card as a speech panel beside its speaker (4.4) ------------------------------------------------

var _card: Control = null         # explore_content.gd's encounter card (scripts/run/encounter_card.gd), its logic unchanged
var _card_panel: Control = null   # SpatialPanel holding it

## The content's event card lives in a spatial panel: shown, it opens beside the prop that spoke (the one just used, else the
## leader); hidden, it folds away. The director drives the card exactly as before (show_card, show_choice, tumble, hide).
func attach_card(card: Control) -> void:
	if _card_panel != null and is_instance_valid(_card_panel):
		_card_panel.queue_free()   # the last location's card went with it
	_card = card
	_card_panel = SpatialPanel.new()
	_card_panel.forward_keys = true
	_layer.add_child(_card_panel)
	_card_panel.set_middle()   # owner, 2026-11-18: event cards (the hub's menu) in the middle, under what spoke
	_card_panel.set_head("", "!", Palette.ACCENT)
	_card_panel.set_page(card)
	card.make_compact(_card_panel.page_width())
	card.opened.connect(_on_card_opened)
	card.visibility_changed.connect(func() -> void:
		if not card.visible:
			_on_card_closed())

func _on_card_opened() -> void:
	var anchor := view._used_node as Node3D
	# A card about one member (a level-up) hangs beside that member, with their portrait; others beside the prop that spoke.
	var speaker = _card.get_meta(&"speaker") if _card.has_meta(&"speaker") else null
	var who = null
	if speaker != null:
		var k: int = view.member_index.find(RunState.party.find(speaker))
		if k >= 0:
			who = view.units[k]
	if who != null:
		anchor = null
		_card_panel.set_portrait(UnitView.build(who))
	else:
		_card_panel.set_head("", "!", Palette.ACCENT)
	_card_panel.track(view.stage.camera, func() -> Vector3:
		if who != null:
			return view.stage.unit_chest(who)
		if is_instance_valid(anchor):
			return anchor.global_position + Vector3(0.0, ANCHOR_LIFT, 0.0)
		return view.stage.unit_chest(view.units[view.trail.leader]), UNIT_HALF if who != null else ANCHOR_HALF)
	# Layout rule: the card below the member it is about (the leader, unless it names one).
	_card_panel.set_rig(func() -> Vector3: return view.stage.unit_chest(who if who != null else view.units[view.trail.leader]), PanelRig.Slot.S)
	view.battle_view.ui.visible = false
	await _card_panel.relayout()
	if not _card.visible:
		return
	if who != null:
		_frame_rig(view.stage.unit_chest(who))   # member by member, the camera moves to each
	if not _card_panel.is_open():
		_card_panel.open()
		if who == null:
			_frame_rig(view.stage.unit_chest(view.units[view.trail.leader]))

func _on_card_closed() -> void:
	if _panel == null:
		_framed_member = null
	if _card_panel != null and _card_panel.is_open():
		_card_panel.close()
	if _panel == null:
		view.battle_view.ui.visible = true

## Inventory beside the member it belongs to (the selected one): their gear and the party bag. The member's sprite is the
## portrait; switching member moves the panel to them. Works on the exploration Units, copied back to the members on close.
func open_inventory(k: int) -> void:
	_open_member(view.units[clampi(k, 0, view.units.size() - 1)], &"bag")

## Skills beside the member (owner, 2026-11-17: each has its own panel, like the gear one): memory and learned skills;
## a picked skill's card unfolds under the panel. SKL opens it.
func open_skills(k: int) -> void:
	_open_member(view.units[clampi(k, 0, view.units.size() - 1)], &"skills")

## Stats beside the member: HP, Armor, Barrier, the ability mods, AC and the rest. Read only.
func open_stats(k: int) -> void:
	_open_member(view.units[clampi(k, 0, view.units.size() - 1)], &"stats")

## In a fight (owner, 2026-11-17): the same member panels are the fight's bag. `editable_unit` may change its gear (1 AP a
## move, through the battle) and its memory; any other unit's panel is only to look at. Closing hands the fight back.
func open_in_fight(u, kind: StringName, battle, editable_unit) -> void:
	_fight = battle
	_fight_editable = editable_unit
	_open_member(u, kind)

## A member panel (gear, skills, stats) beside unit `u`, the camera on them.
func _open_member(u, kind: StringName) -> void:
	if is_open():
		var fight = _fight
		var who = _fight_editable
		close()
		await closed
		_fight = fight   # moving between a member's panels keeps the fight
		_fight_editable = who
	_begin(null)
	_panel.set_frame_width(MEMBER_FRAME_W)
	_kind = kind
	_anchor_unit = u
	_gear_k = view.units.find(u)
	var editable: bool = _fight == null or u == _fight_editable
	match kind:
		&"skills":
			_page = SkillsPage.new()
			_page.editable = editable
			_page.entry_selected.connect(func(tip: Dictionary) -> void:
				if tip.is_empty():
					_panel.show_card(null)
					return
				# A picked skill previews like an item (owner, 2026-11-18): its own panel on the member's left, its diamond.
				var shown := tip.duplicate()
				shown["display_only"] = true
				shown["compact"] = false   # the full card here: rules and tier pages (owner, 2026-11-18)
				shown["bare"] = true   # the preview panel is its frame
				_panel.show_card(AbilityCard.new(shown), {"letter": String(tip.get("title", "?")).left(1).to_upper(),
						"accent": tip.get("banner", Palette.ACCENT)}))
			_panel.set_head("SKILLS", "", Palette.ACCENT)
		&"stats":
			_page = StatsPage.new()
			_page.entry_selected.connect(func(tip: Dictionary) -> void:   # a status's explanation, as the preview on the left
				if tip.is_empty():
					_panel.show_card(null)
				else:
					_panel.show_card(TooltipCard.build_flat(tip), {"letter": String(tip.get("title", "?")).left(1).to_upper(), "accent": Palette.ACCENT}))
			_panel.set_head("STATS", "", Palette.ACCENT)
		_:
			_page = GearPage.new()
			_page.bag = RunState.bag
			_page.fight = _fight
			_page.editable = editable
			_page.entry_selected.connect(func(item) -> void:
				_show_item(item))
			_panel.set_head("GEAR", "", Palette.ACCENT)
	_page.unit = u
	_panel.set_rig(func() -> Vector3: return view.stage.unit_chest(u), PanelRig.Slot.E)   # layout rule: the member's right; a preview on their left
	_page.chosen.connect(_on_member_page)
	_page.member_cycle.connect(_cycle_gear)
	_panel.set_portrait(UnitView.build(u))
	_panel.set_page(_page)
	await get_tree().process_frame
	await get_tree().process_frame
	_panel.open()
	_frame_rig(view.stage.unit_chest(u), MEMBER_LIFT_PX)

## A member panel's footer: close, or go to one of the other two panels for the same member.
func _on_member_page(action: StringName, _data: Variant) -> void:
	var u = _anchor_unit
	match action:
		&"gear":
			_open_member(u, &"bag")
		&"skills":
			_open_member(u, &"skills")
		&"stats":
			_open_member(u, &"stats")
		_:
			close()

func _cycle_gear(by: int) -> void:
	if _gear_k < 0:
		return   # an enemy's panel: no party to cycle through
	_gear_k = posmod(_gear_k + by, view.units.size())
	_anchor_unit = view.units[_gear_k]
	if "editable" in _page:
		_page.editable = _fight == null or _anchor_unit == _fight_editable
	_page.set_unit(_anchor_unit)
	_panel.set_portrait(UnitView.build(_anchor_unit))
	_panel.relayout()
	_frame_rig(view.stage.unit_chest(_anchor_unit), MEMBER_LIFT_PX)

## Shop beside the trader (the prop that opened it): buy and sell for one member at a time; the item card unfolds under it.
## `only`: item categories sold here (empty: everything). `featured`: the village's one quarter-off deal.
func open_shop(anchor: Node3D, only: Array = [], featured := false) -> void:
	_begin(anchor)
	_panel.set_middle()   # the shared middle width; owner, 2026-11-18: in the middle, like the hub's menu
	_panel.set_rig(_member_chest, PanelRig.Slot.S)   # layout rule: straight below the member
	_kind = &"shop"
	_page = ShopPage.new()
	var node := RunMap.MapNode.new()   # no map node: a shop at layer 0, as shop_screen.gd
	if RunState.node_for_encounter() != null:
		node = RunState.node_for_encounter()
	var stock := ShopLogic.stock(node.depth())
	if not only.is_empty():
		stock.assign(stock.filter(func(i) -> bool: return only.has(i.category)))
	_page.stock = stock
	# Each shop has its own deal: the room's trade tells them apart (both stand on the same location).
	_deal_key = StringName("deal_taken_" + ("shop" if only.is_empty() else "smithy"))
	if featured and not _deal_taken():
		_page.deal = Rooms.deal(stock, view.loc.id, _deal_key)
		if _page.deal != null:
			view.hud.say("Today's deal: %s, a quarter off." % _page.deal.display_name, 4.0)
	_page.chosen.connect(_on_shop)
	_page.member_picked.connect(_show_member)
	_page.entry_selected.connect(func(item) -> void:
		_show_item(item))
	_panel.set_head("TRADER", "T", Palette.ACCENT)
	_panel.set_page(_page)
	await get_tree().process_frame
	await get_tree().process_frame
	_panel.open()
	_show_member(_page.member())

func _on_shop(action: StringName, item: Variant) -> void:
	var unit = RunState.party[_page.member()]
	var gold := RunState.gold
	match action:
		&"buy":
			var off: int = _page.off(item)
			var after := ShopLogic.buy(item, unit, RunState.bag, gold + off)
			if after != gold + off:   # bought: the quarter off was lent for the purchase and stays given
				gold = after
				if off > 0:
					_take_deal()
		&"sell":
			gold = ShopLogic.sell(item, unit, RunState.bag, gold)
		&"leave":
			close()
			return
	if gold != RunState.gold:
		RunState.gold = gold
		Sound.play(&"ui_gold")
		_profile_jolt()
	_page.refresh()

var _deal_key: StringName = &"deal_taken_shop"

func _deal_taken() -> bool:
	return bool(RunState.explore.loc_state.get(view.loc.id, {}).get(_deal_key, false))

func _take_deal() -> void:
	var ls: Dictionary = RunState.explore.loc_state.get(view.loc.id, {})
	ls[_deal_key] = true
	RunState.explore.loc_state[view.loc.id] = ls
	_page.deal = null

## The member the purchase or sale was for answers on their own panel (motion_rules: the change shows where the player looks).
func _profile_jolt() -> void:
	if _profile != null and _profile.has_method(&"feel_jolt"):
		_profile.feel_jolt(2)

func _on_campfire(action: StringName, _data: Variant) -> void:
	match action:
		&"rest":
			var rows := CampfireLogic.rest(RunState.party)
			view.sync_hp()
			_page.show_rested(rows)
			_refresh_profile()
		&"leave":
			close()

# --- Open / close ------------------------------------------------------------------------------------------------------------

func _begin(anchor: Node3D) -> void:
	hide_tag()
	if _panel != null:
		_drop_now()
	_anchor = anchor
	if _fight == null:   # a fight keeps its own mode; exploring, the party waits while the screen is open
		view.mode = view.Mode.TRANSITION
		view.orders.clear()
		view.hud.show_explore(false)       # the explore HUD tucks away
	view.battle_view.ui.visible = false   # and the bottom bars and hover panels: only the screen and its member speak
	_panel = SpatialPanel.new()
	_panel.set_frame_width(SCREEN_FRAME_W)   # wider than a profile: names and prices read in full
	_layer.add_child(_panel)
	_panel.track(view.stage.camera, _anchor_point, ANCHOR_HALF)

## A picked item's card beside the panel, in its own frame with the item's diamond (owner, 2026-11-18, option A); null folds it.
func _show_item(item) -> void:
	if item == null:
		_panel.show_card(null)
		return
	var tip := ItemText.tooltip(item)
	_panel.show_card(TooltipCard.build_flat(tip), {"letter": String(tip.get("title", "?")).left(1).to_upper(), "accent": Palette.ACCENT})

## The camera frames the layout rule's diamond (panel_rig.gd): the member sits RIG_LIFT_PX above the screen's centre, so the
## centre panel below them fits without the diamond being pushed up off the member.
const RIG_LIFT_PX := 130.0
## A member's own panels (gear, skills, stats) have nothing below the member and grow upward, a full skill card ~650 px:
## the member sits this far BELOW the screen's centre so that card fits above them.
const MEMBER_LIFT_PX := -90.0
var _framed_member = null   # Vector3 the camera was aimed for (a rig screen is open); null: none
var _framed_offset := Vector3.ZERO   # the aim point, from the member, with the camera at _framed_yaw
var _framed_yaw := 0.0
var _followed_yaw := 0.0

## A rig screen is open and the camera turns: the aim point turns round the member with it, every frame of the turn, so the
## member and the diamond stay put on screen (PanelRig.home_at). Nothing runs while the camera is still.
func _process(_delta: float) -> void:
	if _framed_member == null or view == null or view.stage == null:
		return
	var yaw: float = view.stage.yaw_degrees
	if is_equal_approx(yaw, _followed_yaw):
		return
	_followed_yaw = yaw
	view.stage.pin_camera_home(PanelRig.home_at(_framed_member, _framed_offset, _framed_yaw, yaw))

func _frame_rig(member: Vector3, lift := RIG_LIFT_PX) -> void:
	_framed_member = member
	_framed_yaw = view.stage.yaw_degrees
	_followed_yaw = _framed_yaw
	_framed_offset = Vector3.ZERO
	var cam: Camera3D = view.stage.camera
	var toward := cam.global_transform.basis.z   # nearer the camera on the ground reads lower on screen
	toward.y = 0.0
	var dy := 0.0
	if toward.length() > 0.01:
		toward = toward.normalized()
		dy = cam.unproject_position(member + toward).y - cam.unproject_position(member).y
	if dy <= 1.0:
		view.stage.set_camera_home(member, true, GLIDE)
		return
	_framed_offset = toward * (lift / dy)
	view.stage.set_camera_home(member + _framed_offset, true, GLIDE)

## The member a run screen is about (layout rule, panel_rig.gd): the one shown, else the leader. The rig's hinge.
func _member_chest() -> Vector3:
	var k: int = view.member_index.find(_member)
	return view.stage.unit_chest(view.units[k] if k >= 0 else view.units[view.trail.leader])

func _anchor_point() -> Vector3:
	if _anchor_unit != null:
		return view.stage.unit_chest(_anchor_unit)
	if is_instance_valid(_anchor):
		return _anchor.global_position + Vector3(0.0, ANCHOR_LIFT, 0.0)
	var lead = view.units[view.trail.leader]
	return view.stage.unit_chest(lead)

## The member's own profile (ui/hud/unit_panel_3d.tscn) over them, on the side away from the anchor's panel, like attacker
## and target in combat; the camera frames the anchor and the member.
func _show_member(party_index: int) -> void:
	_member = party_index
	var k: int = view.member_index.find(party_index)
	if k < 0:
		return   # down or benched: nobody to stand there
	var u = view.units[k]
	if _profile == null:
		_profile = PROFILE_SCENE.instantiate()
		_layer.add_child(_profile)
		_profile.side_mode = _profile.SideMode.OPPOSITE
		_profile.opposite_of = _panel
	_profile.track(view.stage.camera, func() -> Vector3: return view.stage.unit_chest(u), UNIT_HALF)
	_profile.set_rig(_member_chest, PanelRig.Slot.E)   # layout rule: the member's right, level with the preview on their left
	var v := UnitView.build(u)
	v["max_ap"] = 0.0   # outside a fight, as exploration's own panel
	_profile.set_view(v)
	_profile.show_panel()
	_frame_rig(view.stage.unit_chest(u))

func _refresh_profile() -> void:
	var k: int = view.member_index.find(_member)
	if _profile != null and k >= 0:
		var v := UnitView.build(view.units[k])
		v["max_ap"] = 0.0
		_profile.set_view(v, true)   # bars slide to the new value

## Panels fold back, the camera eases home over the leader, the HUD returns and the party is the player's again.
func close() -> void:
	if _panel == null:
		return
	_framed_member = null
	if _profile != null:
		_profile.hide_panel()
	var p := _panel
	await p.close()
	_drop_now()
	if _fight != null:
		# A fight's bag closes: the fight carries on where it was, its HUD back, the camera on the acting unit.
		var fight = _fight
		_fight = null
		_fight_editable = null
		_kind = &""
		_anchor_unit = null
		view.battle_view.ui.visible = true
		if fight.current != null:
			view.stage.set_camera_home(view.stage.unit_chest(fight.current), true, GLIDE)
		view.battle_view.member_panels_closed()
		closed.emit()
		return
	if _kind == &"shop":
		view._rebuild_party()   # the members' gear changed: fresh units where the party stands (nothing visible moves)
	elif _kind == &"bag" or _kind == &"skills":
		view._sync_worn()       # the Units' gear and memory back to the members (as the equipment window's close did)
	elif _kind == &"reward":
		view._sync_worn()       # the gains went into the party's own Units: copy them back to the members
		_drop_loot()
	_kind = &""
	_anchor_unit = null
	var lead = view.units[view.trail.leader]
	view.stage.set_camera_home(view.stage.cell_top(lead.cell), true, GLIDE)
	view.sync_hp()
	view.hud.show_explore(true)
	view.battle_view.ui.visible = true
	view.mode = view.Mode.EXPLORE
	closed.emit()

## The chest sinks back into the ground and goes.
func _drop_loot() -> void:
	var chest := _loot
	_loot = null
	if chest == null or not is_instance_valid(chest):
		return
	var plan := preload("res://scripts/run/build_plan.gd").new()
	plan.origin = chest.position
	plan.props.append(chest)
	var b: Node = view._new_scene_build()
	b.sink(plan)
	await b.finished
	b.queue_free()
	if is_instance_valid(chest):
		chest.queue_free()

func _drop_now() -> void:
	if _panel != null and is_instance_valid(_panel):
		_panel.queue_free()
	if _profile != null and is_instance_valid(_profile):
		_profile.queue_free()
	_panel = null
	_profile = null
	_page = null
