extends SceneTree
## Bakes the icon SVGs in ui/icons/ to hard-edged PNGs beside them (docs/superpowers/specs/2026-11-19-skill-icons-design.md).
## The SVG is the source; the PNG is what the game shows. Every pixel is fully on or off (alpha cut at half), so the glyphs
## are pixel art like the GBC font, with no soft edge to blur when drawn at 2x.
##
## Run after editing an icon:
##   godot --headless --path . --script res://tools/bake_icons.gd

## Every glyph bakes white and is tinted where it shows (a sign in its discipline's colour, gear in ink, parchment on an
## aimed cell's ink face). Ui/shared/icons.gd picks the size.
const DIRS := ["res://ui/icons/signs/", "res://ui/icons/keywords/", "res://ui/icons/skills/", "res://ui/icons/moves/",
		"res://ui/icons/gear/"]
## Extra sizes a 20 px glyph is baked at, each straight from the SVG and cut hard: a hotbar or gear cell (32), a wide
## weapon cell (64). The 2x copy (40, the card's art box) is the 20 px one doubled, pixel for pixel.
const SIZES := []   # none needed now: cells show glyphs at 1x under the key band (owner, 2026-11-19)

func _init() -> void:
	var baked := 0
	for dir: String in DIRS:
		for file in DirAccess.get_files_at(dir):
			if file.get_extension() != "svg":
				continue
			var source := FileAccess.get_file_as_string(dir + file)
			var image := _cut(source, 1.0)
			if image == null:
				push_error("bake_icons: can't read %s" % file)
				continue
			image.save_png(ProjectSettings.globalize_path(dir + file.get_basename() + ".png"))
			if image.get_width() == 20:
				for px: int in SIZES:
					_cut(source, float(px) / 20.0).save_png(ProjectSettings.globalize_path(dir + file.get_basename() + "@%d.png" % px))
			# A 2x copy, nearest-neighbour, for cells with room: a TextureRect shows it 1:1, so its pixels stay whole.
			var double := image.duplicate() as Image
			double.resize(image.get_width() * 2, image.get_height() * 2, Image.INTERPOLATE_NEAREST)
			double.save_png(ProjectSettings.globalize_path(dir + file.get_basename() + "@2x.png"))
			baked += 1
	print("bake_icons: %d icons" % baked)
	quit()

## The SVG rendered at `scale`, every pixel fully on or off, white.
static func _cut(source: String, scale: float) -> Image:
	var image := Image.new()
	if image.load_svg_from_string(source, scale) != OK:
		return null
	image.convert(Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			image.set_pixel(x, y, Color(1, 1, 1, 1.0 if image.get_pixel(x, y).a >= 0.5 else 0.0))
	return image
