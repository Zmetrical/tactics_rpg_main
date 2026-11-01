extends RefCounted
## EVENT spaces (overworld-board-design-v5.md 4.1 / 6.1): a starter table; the full event and quest content list is a content task (18).
## Each event: title, text, options. An option either asks a pick-one check (stat, dc_bonus over the depth DC) with a pass / fail outcome,
## or is a plain choice (no check) with one outcome. Outcomes: {gold: int (x depth scale), heal: float (fraction, living members),
## hurt: float (fraction, everyone rolls `save` first when given), item: rarity bonus (Loot.roll_item), text: String}.
## Picked per space by a hash of the run seed and the space id, so a space always holds the same event.

const EVENTS: Array[Dictionary] = [
	{
		"title": "Overturned Cart",
		"text": "A merchant's cart lies on its side across the road, wheels still turning. Something heavy is pinned beneath it.",
		"options": [
			{"label": "Lift it", "stat": &"str", "dc_bonus": 0,
				"pass": {"gold": 14, "item": 0, "text": "The cart rolls back on its wheels. The merchant pays you well and presses a parcel into your hands."},
				"fail": {"text": "It will not budge. You leave the merchant cursing the road."}},
			{"label": "Leave it", "plain": {"text": "You step around the wreck and press on."}},
		],
	},
	{
		"title": "Wounded Pilgrim",
		"text": "A pilgrim sits against a milestone, bandages soaked through. She asks for help in a whisper.",
		"options": [
			{"label": "Tend the wound", "stat": &"wis", "dc_bonus": -1,
				"pass": {"heal": 0.2, "text": "She steadies, then lays a hand on each of you and murmurs a blessing. You feel lighter."},
				"fail": {"text": "The wound is beyond you. She thanks you anyway and limps on."}},
			{"label": "Share supplies", "plain": {"gold": -6, "heal": 0.1, "text": "You give what you can spare. Her prayer follows you down the road."}},
		],
	},
	{
		"title": "Riddle Stone",
		"text": "A standing stone is carved with a question in an old tongue. A hollow at its foot holds something that glints.",
		"options": [
			{"label": "Read the riddle", "stat": &"int", "dc_bonus": 1,
				"pass": {"item": 1, "text": "The answer comes to you. The hollow opens wider and gives up its treasure."},
				"fail": {"hurt": 0.1, "save": &"con", "text": "The stone hums angrily. A jolt runs through everyone standing near it."}},
			{"label": "Walk past", "plain": {"text": "Some questions are best left unanswered."}},
		],
	},
	{
		"title": "Frayed Rope Bridge",
		"text": "The road crosses a gully on a rope bridge that has seen better years. Planks are missing.",
		"options": [
			{"label": "Cross carefully", "plain": {"hurt": 0.12, "save": &"dex", "text": "You cross one at a time, gripping the ropes."}},
			{"label": "Scout a ford", "stat": &"wis", "dc_bonus": 0,
				"pass": {"gold": 8, "text": "A shallow crossing downstream, and a dropped purse in the reeds."},
				"fail": {"hurt": 0.12, "save": &"dex", "text": "No ford. You end up on the bridge after all, tired and late."}},
		],
	},
	{
		"title": "Locked Strongbox",
		"text": "Half buried in the verge: an iron strongbox with a rusted lock.",
		"options": [
			{"label": "Pick the lock", "stat": &"dex", "dc_bonus": 0,
				"pass": {"gold": 18, "text": "The lock clicks. Coins, old but good."},
				"fail": {"text": "The pick snaps in the lock. The box keeps its secrets."}},
			{"label": "Smash it", "stat": &"str", "dc_bonus": 2,
				"pass": {"gold": 12, "text": "The hinges give. Some of the coins went flying into the grass."},
				"fail": {"text": "Bruised knuckles and a dented box."}},
		],
	},
	{
		"title": "Abandoned Campsite",
		"text": "A cold fire ring, a torn bedroll, packs left in a hurry. Whoever camped here did not finish breakfast.",
		"options": [
			{"label": "Search the packs", "stat": &"wis", "dc_bonus": -2,
				"pass": {"item": 0, "text": "Tucked under a bedroll: something worth keeping."},
				"fail": {"hurt": 0.08, "save": &"dex", "text": "A snare was set in the packs. Someone did not want them touched."}},
			{"label": "Rest a moment", "plain": {"heal": 0.08, "text": "You sit by the cold ring a while and catch your breath."}},
		],
	},
]
