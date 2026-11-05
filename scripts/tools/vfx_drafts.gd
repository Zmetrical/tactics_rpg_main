extends SceneTree
## godot --headless --path . -s res://scripts/tools/vfx_drafts.gd  Draws drafts of one effect and writes them to records/vfx/<effect>/:
## a PNG strip per draft, a contact sheet, and index.html, which plays them over a real unit. Pick one, refine it, then it can go in the game.
##
## How a frame is made: every effect paints LIGHT, a number from 0 to 1 per pixel, on the same pixel grid as the sprites. The light then becomes colour through a ramp of a few
## shades, with an ordered dither between neighbouring shades, so glow falls off without any blur. Motion comes from simulating it at 24 frames a second, not from a few drawn poses.

const Palette = preload("res://ui/theme/gbc_palette.gd")

const EFFECT := "sword_hit"
const OUT := "res://records/vfx/%s/" % EFFECT
const S := 96          # frame size in sprite pixels: the blow is meant to be bigger than the unit
const FPS := 24
const UNIT_SHEET := "res://art/units/Adv_Adv_demo_goblin_green.png"
const UNIT_FRAME := 32
const UNIT_AT := Vector2i(32, 36)
const GRASS := Color("d0dc78")     # about the grass on the map
const DUSK := Color("2a2438")      # a dark backdrop, to judge the glow against
const CHEST := Vector2(48.0, 54.0) # where the blow lands
const SHEET_SCALE := 2
const SHEET_COLS := 8

## Ramps, darkest first. The dark end is what stands the effect up on bright grass.
const STEEL: Array[Color] = [Color("203878"), Palette.ACCENT, Color("78a8f0"), Color("c8e4fc"), Palette.PANEL]
const HOT: Array[Color] = [Color("8c2818"), Palette.HP_RED, Palette.ARMOR_SHRED, Palette.HP_YELLOW, Color("fff4c0"), Palette.PANEL]
const INKY: Array[Color] = [Palette.INK, Palette.SPENT_PREVIEW, Palette.INK_LIGHT, Palette.BG, Palette.PANEL]
const VIOLET: Array[Color] = [Color("382068"), Palette.FRACTURE, Color("b890f0"), Color("e8d8fc"), Palette.PANEL]
const DUST_RAMP: Array[Color] = [Palette.INK_LIGHT, Palette.BG, Palette.PANEL]

const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for old: String in DirAccess.get_files_at(ProjectSettings.globalize_path(OUT)):
		if old.begins_with("draft_"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(OUT + old))
	var drafts := [
		["A", "Steel crescent", "A big sweep, white-hot on its outer edge, an echo inside it, sparks off the head.", _sweep(STEEL, 1)],
		["B", "Forge crescent", "The same cut as hot metal. Warm against the grass, and the loudest.", _sweep(HOT, 2)],
		["C", "Ink crescent", "White edge into grey and ink, the colours of your HUD. No hue of its own.", _sweep(INKY, 3)],
		["D", "Two cuts", "A cut and a quick return the other way: a combo in one hit.", _two_cuts(STEEL)],
		["E", "Cut and burst", "The crescent, then light bursts from the chest as the blow lands. Cause and effect both shown.", _cut_and_burst(HOT)],
		["F", "Low sweep", "A wide flat arc, as if it lies on the tile. Sits in the map's perspective.", _low_sweep(STEEL)],
		["G", "Thread", "A very fast thin cut that lingers as a thread, in a wide dithered glow. The quietest.", _thread(VIOLET)],
		["H", "Burst only", "No blade: a shock of light, rays, sparks and dust on the ground. For crits or heavy weapons.", _burst_only(HOT)],
	]
	var unit := _unit_sprite()
	var cards := PackedStringArray()
	var sheet := Image.create_empty(SHEET_COLS * S * SHEET_SCALE, drafts.size() * S * SHEET_SCALE, false, Image.FORMAT_RGBA8)
	sheet.fill(Palette.BG)
	for row in drafts.size():
		var d: Array = drafts[row]
		var frames: Array = d[3]
		var strip := Image.create_empty(frames.size() * S, S, false, Image.FORMAT_RGBA8)
		for i in frames.size():
			strip.blit_rect(frames[i], Rect2i(0, 0, S, S), Vector2i(i * S, 0))
		for col in SHEET_COLS:
			var at: int = col * (frames.size() - 1) / (SHEET_COLS - 1)
			var shot := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
			shot.fill(GRASS)
			shot.blend_rect(unit, Rect2i(0, 0, UNIT_FRAME, UNIT_FRAME), UNIT_AT)
			shot.blend_rect(frames[at], Rect2i(0, 0, S, S), Vector2i.ZERO)
			shot.resize(S * SHEET_SCALE, S * SHEET_SCALE, Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(shot, Rect2i(0, 0, S * SHEET_SCALE, S * SHEET_SCALE), Vector2i(col * S * SHEET_SCALE, row * S * SHEET_SCALE))
		strip.save_png(ProjectSettings.globalize_path(OUT + "draft_%s.png" % String(d[0]).to_lower()))
		cards.append('{"id":"%s","name":"%s","note":"%s","frames":%d,"src":"data:image/png;base64,%s"}' % [d[0], d[1], d[2], frames.size(), Marshalls.raw_to_base64(strip.save_png_to_buffer())])
	sheet.save_png(ProjectSettings.globalize_path(OUT + "contact_sheet.png"))
	_write_page(cards, unit)
	print("vfx drafts: %d drafts in %s" % [drafts.size(), ProjectSettings.globalize_path(OUT)])
	quit(0)

func _unit_sprite() -> Image:
	var sheet := Image.load_from_file(ProjectSettings.globalize_path(UNIT_SHEET))
	sheet.convert(Image.FORMAT_RGBA8)
	var out := Image.create_empty(UNIT_FRAME, UNIT_FRAME, false, Image.FORMAT_RGBA8)
	for row in sheet.get_height() / UNIT_FRAME:
		var at := Rect2i(UNIT_FRAME, row * UNIT_FRAME, UNIT_FRAME, UNIT_FRAME)
		if not sheet.get_region(at).is_invisible():
			out.blit_rect(sheet, at, Vector2i.ZERO)
			return out
	return out

# --- Light field --------------------------------------------------------------------------------------

func _field() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(S * S)
	return f

func _add(f: PackedFloat32Array, x: int, y: int, value: float) -> void:
	if x >= 0 and y >= 0 and x < S and y < S:
		f[y * S + x] = maxf(f[y * S + x], value)

## Light into pixels: the ramp's shades, dithered where the light falls between two of them.
func _shade(f: PackedFloat32Array, ramp: Array[Color]) -> Image:
	var img := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	var n := ramp.size()
	for y in S:
		for x in S:
			var light := f[y * S + x]
			if light <= 0.0:
				continue
			var at := clampf(light, 0.0, 1.0) * float(n)
			var step := floori(at)
			if at - float(step) > (float(BAYER[(y % 4) * 4 + x % 4]) + 0.5) / 16.0:
				step += 1
			if step > 0:
				img.set_pixel(x, y, ramp[mini(step, n) - 1])
	return img

## One crescent of light. Angles in degrees, y down. `squash` flattens it into the map's perspective. head and tail run 0..1 along the arc. The outer edge is the brightest.
func _crescent(f: PackedFloat32Array, center: Vector2, radius: float, from_deg: float, to_deg: float, head: float, tail: float, width: float, power: float, squash := 1.0) -> void:
	if head <= tail or width <= 0.0:
		return
	var span := to_deg - from_deg
	var reach := ceili(radius + 4.0)
	for y in range(maxi(int(center.y) - reach, 0), mini(int(center.y) + reach + 1, S)):
		for x in range(maxi(int(center.x) - reach, 0), mini(int(center.x) + reach + 1, S)):
			var d := Vector2(float(x) - center.x, (float(y) - center.y) / squash)
			var r := d.length()
			var along := fposmod((rad_to_deg(d.angle()) - from_deg) * signf(span), 360.0) / absf(span)
			if along < tail or along > head:
				continue
			var u := (along - tail) / (head - tail)
			var w := width * pow(sin(PI * pow(u, 1.5)), 0.7)   # fattest towards the head, drawn out to a point behind it
			if w < 0.4:
				continue
			var depth := (radius - r) / w   # 0 at the outer edge, 1 at the inner
			var light := 0.0
			if depth >= 0.0 and depth <= 1.0:
				light = lerpf(1.0, 0.34, clampf((depth - 0.22) / 0.78, 0.0, 1.0))
			elif depth < 0.0 and depth > -0.5:
				light = 0.3 * (1.0 + depth * 2.0)       # the glow outside the edge
			elif depth > 1.0 and depth < 1.7:
				light = 0.3 * (1.7 - depth) / 0.7       # and the glow inside it
			if light > 0.0:
				_add(f, x, y, light * power)

## A soft ball of light.
func _glow(f: PackedFloat32Array, at: Vector2, radius: float, power: float, squash := 1.0) -> void:
	var reach := ceili(radius)
	for y in range(int(at.y) - reach, int(at.y) + reach + 1):
		for x in range(int(at.x) - reach, int(at.x) + reach + 1):
			var r := Vector2(float(x) - at.x, (float(y) - at.y) / squash).length() / radius
			if r < 1.0:
				_add(f, x, y, (1.0 - r * r) * power)

## Thin spikes of light out of a point.
func _rays(f: PackedFloat32Array, at: Vector2, count: int, length: float, power: float, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in count:
		var angle := TAU * (float(i) + rng.randf_range(-0.2, 0.2)) / float(count)
		var dir := Vector2(cos(angle), sin(angle))
		var l := length * rng.randf_range(0.55, 1.0)
		for t in ceili(l):
			var p := at + dir * float(t)
			_add(f, roundi(p.x), roundi(p.y), power * (1.0 - float(t) / l))

# --- Sparks: a small simulation, one step a frame -------------------------------------------------

class Spark:
	var at: Vector2
	var vel: Vector2
	var life: float
	var age := 0.0
	var fall: float

func _spark(rng: RandomNumberGenerator, at: Vector2, angle_deg: float, spread: float, speed_min: float, speed_max: float, life: float, fall := 0.04) -> Spark:
	var s := Spark.new()
	var a := deg_to_rad(angle_deg + rng.randf_range(-spread, spread))
	s.at = at
	s.vel = Vector2(cos(a), sin(a)) * rng.randf_range(speed_min, speed_max)
	s.life = life * rng.randf_range(0.6, 1.0)
	s.fall = fall
	return s

func _step_sparks(f: PackedFloat32Array, sparks: Array) -> void:
	for s: Spark in sparks:
		if s.age >= s.life:
			continue
		s.at += s.vel
		s.vel *= 0.9
		s.vel.y += s.fall
		s.age += 1.0
		var light := 1.0 - s.age / s.life * 0.75
		_add(f, roundi(s.at.x), roundi(s.at.y), light)
		if s.vel.length() > 1.0:   # a fast spark is a short streak
			var back := s.at - s.vel.normalized() * 1.2
			_add(f, roundi(back.x), roundi(back.y), light * 0.6)

static func _ease_out(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return 1.0 - (1.0 - c) * (1.0 - c) * (1.0 - c)

static func _ease_in(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return c * c

# --- The drafts --------------------------------------------------------------------------------------

## A crescent's life at time s (0..1): the head snaps round, the tail slides after it, the body thins to a thread.
func _cut(f: PackedFloat32Array, s: float, center: Vector2, radius: float, from_deg: float, to_deg: float, width: float, squash := 1.0, echo := true) -> void:
	var head := _ease_out(s / 0.2)
	var tail := _ease_in((s - 0.1) / 0.8)
	var w := width * lerpf(1.0, 0.18, _ease_in(s * 1.1))
	_crescent(f, center, radius, from_deg, to_deg, head, tail, w, 1.0, squash)
	if echo:
		var late := maxf(s - 0.08, 0.0)
		_crescent(f, center, radius - width - 2.0, from_deg, to_deg, _ease_out(late / 0.2), _ease_in((late - 0.1) / 0.7), w * 0.45, 0.62, squash)

func _head_at(s: float, center: Vector2, radius: float, from_deg: float, to_deg: float, squash := 1.0) -> Vector2:
	var a := deg_to_rad(lerpf(from_deg, to_deg, _ease_out(s / 0.2)))
	return center + Vector2(cos(a), sin(a) * squash) * radius

func _sweep(ramp: Array[Color], seed_value: int) -> Array:
	var out := []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 101
	var center := CHEST + Vector2(-5.0, 0.0)
	var sparks := []
	var count := 16
	for i in count:
		var s := float(i) / float(count - 1)
		var f := _field()
		_cut(f, s, center, 22.0, -125.0, 70.0, 8.0)
		if i <= 4:
			var head := _head_at(s, center, 22.0, -125.0, 70.0)
			var tangent := rad_to_deg(head.angle_to_point(center)) + 90.0
			for _j in 5:
				sparks.append(_spark(rng, head, tangent + 180.0, 45.0, 1.0, 3.2, 10.0))
		_step_sparks(f, sparks)
		out.append(_shade(f, ramp))
	return out

func _two_cuts(ramp: Array[Color]) -> Array:
	var out := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var center := CHEST + Vector2(-4.0, 0.0)
	var other := CHEST + Vector2(4.0, 1.0)
	var sparks := []
	var count := 20
	for i in count:
		var f := _field()
		var s1 := float(i) / 13.0
		var s2 := float(i - 6) / 13.0
		if s1 <= 1.0:
			_cut(f, s1, center, 21.0, -125.0, 65.0, 7.0, 1.0, false)
		if s2 >= 0.0 and s2 <= 1.0:
			_cut(f, s2, other, 21.0, -55.0, -245.0, 7.0, 1.0, false)
		if i <= 3:
			for _j in 4:
				sparks.append(_spark(rng, _head_at(s1, center, 21.0, -125.0, 65.0), 40.0, 50.0, 1.0, 3.0, 9.0))
		if i >= 6 and i <= 9:
			for _j in 4:
				sparks.append(_spark(rng, _head_at(s2, other, 21.0, -55.0, -245.0), 150.0, 50.0, 1.0, 3.0, 9.0))
		_step_sparks(f, sparks)
		out.append(_shade(f, ramp))
	return out

func _cut_and_burst(ramp: Array[Color]) -> Array:
	var out := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 505
	var center := CHEST + Vector2(-5.0, 0.0)
	var sparks := []
	var count := 18
	const LAND := 3
	for i in count:
		var s := float(i) / float(count - 1)
		var f := _field()
		_cut(f, s, center, 22.0, -125.0, 70.0, 8.0, 1.0, false)
		var since := i - LAND
		if since == 0:
			for _j in 26:
				sparks.append(_spark(rng, CHEST, 0.0, 180.0, 1.0, 4.2, 11.0))
		if since >= 0 and since < 7:
			var t := float(since) / 7.0
			_glow(f, CHEST, lerpf(9.0, 3.0, t), lerpf(1.0, 0.45, t))
			_rays(f, CHEST, 8, lerpf(15.0, 8.0, t), lerpf(1.0, 0.4, t), 77)
		_step_sparks(f, sparks)
		out.append(_shade(f, ramp))
	return out

func _low_sweep(ramp: Array[Color]) -> Array:
	var out := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 606
	var center := CHEST + Vector2(0.0, -2.0)
	var sparks := []
	var count := 16
	for i in count:
		var s := float(i) / float(count - 1)
		var f := _field()
		_cut(f, s, center, 27.0, 195.0, -15.0, 8.0, 0.5)
		if i <= 4:
			for _j in 4:
				sparks.append(_spark(rng, _head_at(s, center, 27.0, 195.0, -15.0, 0.5), -60.0, 70.0, 1.0, 3.5, 10.0))
		_step_sparks(f, sparks)
		out.append(_shade(f, ramp))
	return out

func _thread(ramp: Array[Color]) -> Array:
	var out := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 707
	var center := CHEST + Vector2(-7.0, 5.0)
	var sparks := []
	var count := 18
	for i in count:
		var s := float(i) / float(count - 1)
		var f := _field()
		_crescent(f, center, 29.0, -105.0, 15.0, _ease_out(s / 0.1), _ease_in((s - 0.25) / 0.75), lerpf(4.0, 1.2, s), 1.0)
		_crescent(f, center, 27.0, -105.0, 15.0, _ease_out(s / 0.14), _ease_in((s - 0.2) / 0.5), 8.0, 0.3)
		if i <= 2:
			for _j in 8:
				sparks.append(_spark(rng, _head_at(s * 2.0, center, 29.0, -105.0, 15.0), 60.0, 80.0, 0.5, 2.5, 15.0, 0.0))
		_step_sparks(f, sparks)
		out.append(_shade(f, ramp))
	return out

func _burst_only(ramp: Array[Color]) -> Array:
	var out := []
	var rng := RandomNumberGenerator.new()
	rng.seed = 808
	var sparks := []
	var dust := []
	var feet := CHEST + Vector2(0.0, 12.0)
	for _j in 36:
		sparks.append(_spark(rng, CHEST, 0.0, 180.0, 1.4, 5.0, 13.0, 0.05))
	for _j in 14:
		dust.append(_spark(rng, feet, 0.0 if rng.randf() < 0.5 else 180.0, 20.0, 0.6, 2.4, 16.0, -0.02))
	var count := 16
	for i in count:
		var t := float(i) / float(count - 1)
		var f := _field()
		var ring := _ease_out(t * 2.0) * 23.0
		if t < 0.5:
			_crescent(f, CHEST, ring, 0.0, 359.0, 1.0, 0.0, lerpf(5.0, 1.0, t * 2.0), lerpf(0.95, 0.4, t * 2.0))
		if t < 0.45:
			var k := t / 0.45
			_glow(f, CHEST, lerpf(13.0, 4.0, k), lerpf(1.0, 0.5, k))
			_rays(f, CHEST, 12, lerpf(26.0, 12.0, k), lerpf(1.0, 0.45, k), 88)
		_step_sparks(f, sparks)
		var img := _shade(f, ramp)
		var d := _field()
		_step_dust(d, dust)
		img.blend_rect(_shade(d, DUST_RAMP), Rect2i(0, 0, S, S), Vector2i.ZERO)
		out.append(img)
	return out

func _step_dust(f: PackedFloat32Array, dust: Array) -> void:
	for s: Spark in dust:
		if s.age >= s.life:
			continue
		s.at += s.vel
		s.vel *= 0.88
		s.vel.y += s.fall
		s.age += 1.0
		_glow(f, s.at, 1.5 + s.age * 0.28, 0.75 * (1.0 - s.age / s.life))

# --- The page ---------------------------------------------------------------------------------------

func _write_page(cards: PackedStringArray, unit: Image) -> void:
	var unit_src := "data:image/png;base64," + Marshalls.raw_to_base64(unit.save_png_to_buffer())
	var html := """<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>VFX Drafts</title>
<style>
:root{--bg:#f4f0da;--ink:#181820;--mute:#5a5a62;--card:#f8f8f8}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--bg:#20202a;--ink:#f0f0f0;--mute:#b0b0b8;--card:#2c2c38}}
:root[data-theme="dark"]{--bg:#20202a;--ink:#f0f0f0;--mute:#b0b0b8;--card:#2c2c38}
body{margin:0;background:var(--bg);color:var(--ink);font:15px/1.45 ui-monospace,Consolas,monospace;padding:16px}
h1{font-size:20px;margin:0 0 4px}p{margin:0 0 12px;color:var(--mute)}
.bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin-bottom:16px}
button{font:inherit;padding:6px 12px;border:2px solid var(--ink);background:var(--card);color:var(--ink);cursor:pointer}
button[aria-pressed="true"]{background:var(--ink);color:var(--bg)}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:12px}
.card{background:var(--card);border:2px solid var(--ink);padding:10px}
.card h2{font-size:15px;margin:0 0 2px}.card p{font-size:13px;margin:0 0 8px;min-height:3.9em}
canvas{image-rendering:pixelated;display:block;width:288px;height:288px;max-width:100%}
small{color:var(--mute);display:block;margin-top:4px}
</style></head><body>
<h1>Sword hit drafts</h1><p>Your colours on your sprite's pixel grid. The blow spans about 2.5 tiles, so it stays bigger than the unit without hiding its neighbours.</p>
<div class="bar"><span>Speed</span><button data-rate="1" aria-pressed="true">Game speed</button><button data-rate="0.25" aria-pressed="false">Slow</button>
<span>Ground</span><button data-ground="__GRASS__" aria-pressed="true">Grass</button><button data-ground="__DUSK__" aria-pressed="false">Dark</button></div>
<div class="grid" id="grid"></div>
<script>
const FPS=__FPS__,S=__S__,REST=450;const drafts=[__CARDS__];let ground="__GRASS__",rate=1;
const unit=new Image();unit.src="__UNIT__";
for(const b of document.querySelectorAll("button"))b.onclick=()=>{const key=b.dataset.rate?"rate":"ground";if(b.dataset.rate)rate=+b.dataset.rate;else ground=b.dataset.ground;
for(const o of document.querySelectorAll("button"))if((key==="rate")===!!o.dataset.rate)o.setAttribute("aria-pressed",o===b)};
const shown=[];const grid=document.getElementById("grid");
for(const d of drafts){const c=document.createElement("div");c.className="card";
const h=document.createElement("h2");h.textContent=d.id+". "+d.name;const n=document.createElement("p");n.textContent=d.note;
const cv=document.createElement("canvas");cv.width=cv.height=S;const w=document.createElement("small");w.textContent=d.frames+" frames, "+Math.round(d.frames/FPS*1000)+" ms";
c.append(h,n,cv,w);grid.append(c);const img=new Image();img.src=d.src;shown.push({d,img,cv})}
let clock=0,last=performance.now();
function tick(now){clock+=(now-last)*rate;last=now;for(const s of shown){const len=s.d.frames/FPS*1000+REST;const f=Math.floor((clock%len)/1000*FPS);
const g=s.cv.getContext("2d");g.imageSmoothingEnabled=false;g.fillStyle=ground;g.fillRect(0,0,S,S);if(unit.complete)g.drawImage(unit,__UX__,__UY__);
if(f<s.d.frames&&s.img.complete)g.drawImage(s.img,f*S,0,S,S,0,0,S,S)}requestAnimationFrame(tick)}requestAnimationFrame(tick);
</script></body></html>"""
	html = html.replace("__FPS__", str(FPS)).replace("__S__", str(S)).replace("__CARDS__", ",".join(cards)).replace("__GRASS__", "#" + GRASS.to_html(false)).replace("__DUSK__", "#" + DUSK.to_html(false)).replace("__UNIT__", unit_src).replace("__UX__", str(UNIT_AT.x)).replace("__UY__", str(UNIT_AT.y))
	var file := FileAccess.open(ProjectSettings.globalize_path(OUT + "index.html"), FileAccess.WRITE)
	file.store_string(html)
	file.close()
