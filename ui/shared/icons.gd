extends RefCounted
## Skill icons and keyword icons: the one place that says which glyph and colour a skill or a word gets
## (docs/superpowers/specs/2026-11-19-skill-icons-design.md).
##
## Every glyph is a white SVG baked to a hard-edged PNG beside it (tools/bake_icons.gd), tinted here: a skill's art box by
## `modulate`, rules text by BBCode `[img color=..]`. Pixel art like the GBC font: signs are 20 px drawn at 2x.
##   ui/icons/skills/<skill_id>.png   a skill's own glyph (optional), 20 px
##   ui/icons/signs/<archetype>.png   the archetype's sign, used by every skill of it that has no own glyph, 20 px
##   ui/icons/keywords/<name>.png     16 px icons that sit in 16 px text

const Palette = preload("res://ui/theme/gbc_palette.gd")

const SKILLS_DIR := "res://ui/icons/skills/"
const SIGNS_DIR := "res://ui/icons/signs/"
const KEYWORDS_DIR := "res://ui/icons/keywords/"
## Move action glyphs (Dash, Jump, Disengage, Pass), drawn in ink. Gear has no glyphs: it shows its name (owner,
## 2026-11-19: glyphs only for skills and moves).
const MOVES_DIR := "res://ui/icons/moves/"
## Gear glyphs: weapon line glyphs, item and consumable signs (tools/make_item_glyphs.py). Always ink.
const GEAR_DIR := "res://ui/icons/gear/"
const ItemGlyphs = preload("res://ui/shared/item_glyphs.gd")
const MOVE_OPS := [&"dash", &"jump", &"disengage", &"pass"]

## One colour per discipline, both archetypes share it (owner, 2026-11-19). The darker keyword shades, so a sign sits with
## the ink and text on the card instead of glowing over them (owner, 2026-11-19: the bright ones looked out of place).
const DISCIPLINE_COLORS := {
	&"cinder": Color("e0584c"), &"torrent": Color("3a9fb0"), &"tempest": Color("7a6ed0"), &"tremor": Color("7f9f24"),
	&"verdant": Color("3fae78"), &"warrior": Color("c9921a"), &"rogue": Color("c85a8e"), &"ranger": Color("4f84d0"),
}
const ARCHETYPE_DISCIPLINE := {
	&"firebrand": &"cinder", &"pyromancer": &"cinder", &"tidecaller": &"torrent", &"frostbinder": &"torrent",
	&"thunderer": &"tempest", &"windwalker": &"tempest", &"earthshaper": &"tremor", &"quakebreaker": &"tremor",
	&"mender": &"verdant", &"thornweaver": &"verdant", &"vanguard": &"warrior", &"sentinel": &"warrior",
	&"assassin": &"rogue", &"skirmisher": &"rogue", &"deadeye": &"ranger", &"pathfinder": &"ranger",
}
## Spells (scripts/spells) carry a school name, not an archetype.
const SPELL_SCHOOL_ARCHETYPE := {"electric": &"thunderer", "aeromancy": &"thunderer"}

## Keyword text colours. Statuses take their element's colour, a shade darker than the signs so words read on parchment;
## stats keep the HUD's meaning colours (gbc_palette.gd).
const WATER := Color("3a9fb0")
const FIRE := Color("e0584c")
const FROST := Color("5a9ad8")
const STORM := Color("7a6ed0")
const NATURE := Color("3fae78")
const ROGUE := Color("c85a8e")
const GOLD := Color("d9a520")
const OIL := Color("6b5a3a")
const RUBBLE := Color("8a6a45")
const SAP := Color("c9921a")

## Phrases the rules text is scanned for, longest first where one contains another. [regex, icon, colour].
## A status's tier numeral (I, II, III) is coloured with its name. Plain stats are matched only next to a number,
## so "its next turn" stays plain while "2 turns" gets the icon.
const RULES := [
	["Armor Shred", "shred", Palette.PHYSICAL_ARMOR],
	["Shred", "shred", Palette.PHYSICAL_ARMOR],
	["Fracture", "fracture", Palette.MAGIC_BARRIER],
	["Armor(?: Up)?", "armor", Palette.PHYSICAL_ARMOR],
	["Barrier(?: Up)?", "barrier", Palette.MAGIC_BARRIER],
	["Wet(?: I{1,3})?", "wet", WATER],
	["Burning(?: I{1,3})?", "burning", FIRE],
	["(?:Chilled|Frozen)(?: I{1,3})?", "chilled", FROST],
	["Restrained(?: I{1,3})?", "restrained", NATURE],
	["Stunned(?: I{1,3})?", "stunned", STORM],
	["Slow(?: I{1,3})?", "slow", STORM],
	["Vulnerable(?: I{1,3})?", "vulnerable", ROGUE],
	["Exposed(?: I{1,3})?", "exposed", ROGUE],
	# Ground surfaces (Battlefield.LASTS) and the things spells leave on the board. Skill text writes these in lower case
	# too ("leaves water", "a moving storm"), so they match either case. Shards before ice, so "Ice Shard" is one word.
	["(?i:fire tiles?)", "fire_tile", FIRE],
	["(?i:(?:ice )?shards?)", "shard", FROST],
	["(?i:water)", "water", WATER],
	["(?i:ice)", "ice", FROST],
	["(?i:oil)", "oil", OIL],
	["(?i:brambles?)", "brambles", NATURE],
	["(?i:rubble)", "rubble", RUBBLE],
	["(?i:smoke)", "smoke", Palette.INK_LIGHT],
	["(?i:storms?)", "storm", STORM],
	["(?i:tornado(?:es)?)", "tornado", STORM],
	["(?i:orbs?)", "orb", FIRE],
	["(?i:seeds?)", "seed", NATURE],
	["(?i:grove)", "grove", NATURE],
	["(?i:sap)", "sap", SAP],
	["HP", "health", Palette.HP_GREEN],
	["\\d+(?:\\.\\d+)? AP", "ap", Palette.HP_GREEN],
	["\\d+ Energy", "energy", GOLD],
	["\\d+ tiles?", "range", Palette.INK],
	["\\d+ ticks?", "ticks", Palette.INK],
	["\\d+ turns?", "turns", Palette.INK],
]

## The card's stat row captions -> [icon, three-letter label] (AbilityText.stat_rows). The icon alone was too vague
## (owner, 2026-11-19); three letters, like the side buttons, keep the card 320 wide. Resist and Scales get no icon: one
## there would read as Hit or Damage.
const STAT_LABELS := {"Range": ["range", "RNG"], "Radius": ["area", "RAD"], "Hit": ["accuracy", "HIT"], "Resist": ["", "RES"],
		"Charge": ["ticks", "CHG"], "Damage": ["damage", "DMG"], "Scales": ["", "SCL"]}

static var _regex: RegEx = null
static var _cache := {}

## A texture from `path`, or null when there is no such file. Cached: the card asks for the same few many times.
static func _load(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]

## The archetype id an ability belongs to, or &"" (weapon attacks, plain actions).
static func archetype_of(a: Resource) -> StringName:
	if a == null:
		return &""
	var arch: Variant = a.get("archetype")
	if arch != null and StringName(arch) != &"":
		return StringName(arch)
	for field in ["subschool", "school"]:
		var school: Variant = a.get(field)
		if school != null and SPELL_SCHOOL_ARCHETYPE.has(String(school).to_lower()):
			return SPELL_SCHOOL_ARCHETYPE[String(school).to_lower()]
	return &""

## True for a baked glyph (ui/icons/*): white, tinted where it shows. An item's own icon is a picture, shown as it is.
static func is_glyph(texture: Texture2D) -> bool:
	return texture != null and texture.resource_path.begins_with("res://ui/icons/")

## A glyph at a baked size (tools/bake_icons.gd: 32, 64), whole pixels; the texture itself when there is none.
static func sized(texture: Texture2D, px: int) -> Texture2D:
	if not is_glyph(texture):
		return texture
	var base := texture.resource_path.get_basename().get_slice("@", 0)
	var found := _load(base + "@%d.png" % px)
	return found if found != null else texture

## The baked 2x copy of a glyph (tools/bake_icons.gd writes name@2x.png), for a cell with room for it; the glyph itself when
## it has none (an item's own icon).
static func double(texture: Texture2D) -> Texture2D:
	if texture == null or not texture.resource_path.ends_with(".png") or texture.resource_path.ends_with("@2x.png"):
		return texture
	var big := _load(texture.resource_path.trim_suffix(".png") + "@2x.png")
	return big if big != null else texture

## An item's picture: its own icon, else its gear glyph (ui/shared/item_glyphs.gd). Null only for no item.
static func item_icon(item: Resource) -> Texture2D:
	if item == null:
		return null
	var own: Variant = item.get("icon")
	if own != null:
		return own
	# A worn copy (Item.instance) keeps its data file in base_path(); an older copy only its name.
	var path: String = item.call("base_path") if item.has_method("base_path") else item.resource_path
	var glyph: Variant = ItemGlyphs.MAP.get(StringName(path.get_file().get_basename()))
	if glyph == null:
		glyph = ItemGlyphs.BY_NAME.get(String(item.get("display_name")))
	return _load(GEAR_DIR + String(glyph) + ".png") if glyph != null else null

## The skill's own glyph, else its archetype's sign; an ability with no archetype: a move action's glyph, else the glyph
## of the weapon it comes from (`weapon`, when known). Null when none of those.
static func skill_icon(a: Resource, weapon: Resource = null) -> Texture2D:
	if a == null:
		return null
	var id: Variant = a.get("skill_id")
	if id != null and String(id) != "":
		var own := _load(SKILLS_DIR + String(id) + ".png")
		if own != null:
			return own
	var arch := archetype_of(a)
	if arch != &"":
		return sign_icon(arch)
	var op: Variant = a.get("op")
	if op != null and MOVE_OPS.has(StringName(op)):
		return _load(MOVES_DIR + String(op) + ".png")
	return item_icon(weapon)   # a weapon's own picture, when items get art

static func sign_icon(archetype: StringName) -> Texture2D:
	return _load(SIGNS_DIR + String(archetype) + ".png")

## The tint a skill's glyph takes: its discipline's colour; ink for a weapon or move glyph.
static func skill_color(a: Resource) -> Color:
	return archetype_color(archetype_of(a))

static func archetype_color(archetype: StringName) -> Color:
	return DISCIPLINE_COLORS.get(ARCHETYPE_DISCIPLINE.get(archetype, &""), Palette.INK)

static func keyword_icon(name: String) -> Texture2D:
	return _load(KEYWORDS_DIR + name + ".png")

## BBCode for one keyword icon, sized to the text line.
static func img(name: String, color: Color) -> String:
	return "[img color=#%s width=16 height=16]%s[/img]" % [color.to_html(false), KEYWORDS_DIR + name + ".png"]

## Plain rules text -> BBCode for a RichTextLabel: every phrase in RULES gets its icon in front and its colour.
## Square brackets already in the text are escaped first, so the result is safe to feed as BBCode.
static func rich(text: String) -> String:
	if _regex == null:
		var parts: Array[String] = []
		for rule: Array in RULES:
			parts.append("(%s)" % rule[0])
		_regex = RegEx.create_from_string("\\b(?:%s)\\b" % "|".join(parts))
	var safe := text.replace("[", "[lb]")
	var out := ""
	var from := 0
	for m in _regex.search_all(safe):
		var which := 0
		for i in RULES.size():
			if m.get_string(i + 1) != "":
				which = i
				break
		var rule: Array = RULES[which]
		out += safe.substr(from, m.get_start() - from)
		out += "%s[color=#%s]%s[/color]" % [img(rule[1], rule[2]), (rule[2] as Color).to_html(false), m.get_string()]
		from = m.get_end()
	return out + safe.substr(from)
