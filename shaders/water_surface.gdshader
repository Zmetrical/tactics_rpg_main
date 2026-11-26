shader_type spatial;
render_mode unshaded, shadows_disabled;
// Water ground, and Torrent's water arriving on a tile (Stage3D.make_water_pool): a sheet of voxel columns that fills the tile,
// so a pool of tiles is one sheet. Each column is a box one unit tall (VERTEX.y -0.5 to 0.5) that this shader stretches to its
// height. INSTANCE_CUSTOM.xy = the column's offset from the tile's middle.
//
// Slow and low on purpose: water ground is ambient and must not pull the eye (docs/ui/motion_rules.md, rule 3).
//  - two swells cross the pool in world space, so tiles side by side share one wave and no seam shows;
//  - the surface moves in whole steps, 0 (trough) to 3 (crest), and each step is a colour: it reads as pixels, not as a blur;
//  - now and then a ring ripple spreads from a point on a tile, a crest with a trough inside it (a drop landing);
//  - a few columns glint for a moment.
// The brightest colour stays under the watercolor pass's paper step (gbc_watercolor.gdshader), so no foam turns to paper.

uniform vec4 trough_color : source_color = vec4(0.10, 0.34, 0.85, 1.0);
uniform vec4 low_color : source_color = vec4(0.17, 0.47, 0.93, 1.0);
uniform vec4 high_color : source_color = vec4(0.25, 0.60, 1.0, 1.0);
uniform vec4 crest_color : source_color = vec4(0.40, 0.74, 1.0, 1.0);
uniform float base_height = 0.02;    // the thinnest the water is: it never shows the ground through
uniform float step_height = 0.025;   // what one step of the surface adds
uniform float side_shade : hint_range(0.0, 1.0) = 0.35;   // how far a column's side is darkened toward the trough colour
uniform float ripple_period = 3.6;   // seconds between one ring and the next, on a tile
uniform float ripple_reach = 0.62;   // how far a ring spreads, in tile widths

varying vec3 v_color;

float water_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// The surface's step for the column at `at` (world), `local` from its tile's middle `centre` (world): 0 to 4 (4 is a ring's crest).
float water_step(vec2 at, vec2 local, vec2 centre) {
	// Mostly the low step, thin bands of the next, the high step only where two swells meet: calm water with lines on it, not confetti.
	float swell = 0.5 + 0.25 * sin(dot(at, vec2(1.5, 0.8)) * 1.5 + TIME * 1.2) + 0.25 * sin(dot(at, vec2(-0.9, 1.7)) * 2.0 - TIME * 0.9);
	float level = step(0.2, swell) + step(0.62, swell) + step(0.88, swell);

	// A ring: born at a point near the middle every few seconds (some beats it stays calm), spreading out, a crest and a trough in.
	float clock = TIME / ripple_period + water_hash(centre);
	float beat = floor(clock);
	float age = fract(clock);
	float live = step(0.4, water_hash(centre * 1.7 + beat * 3.17)) * step(age, 0.85);
	vec2 born = (vec2(water_hash(centre + beat), water_hash(centre.yx + beat * 2.0)) - 0.5) * 0.4;
	float edge = age * ripple_reach;
	float d = length(local - born);
	float crest = step(abs(d - edge), 0.07);
	float trough = step(abs(d - (edge - 0.13)), 0.06) * step(0.1, edge);
	level = mix(level, 0.0, live * trough * (1.0 - crest));
	level = mix(level, 4.0, live * crest);
	return level;
}

void vertex() {
	vec2 centre = NODE_POSITION_WORLD.xz;
	vec2 local = INSTANCE_CUSTOM.xy;
	vec2 at = centre + local;
	float level = water_step(at, local, centre);
	// A glint now and then, on the higher steps only: the column flashes the crest colour, at its own height.
	float glint = step(0.99, water_hash(at * 13.0 + floor(TIME * 4.0))) * step(2.0, level);

	vec3 color = trough_color.rgb;
	color = level >= 1.0 ? low_color.rgb : color;
	color = level >= 2.0 ? high_color.rgb : color;
	color = level >= 3.0 || glint > 0.5 ? crest_color.rgb : color;
	float side = 1.0 - step(0.5, abs(NORMAL.y));
	v_color = mix(color, trough_color.rgb, side * side_shade);

	VERTEX.y = (VERTEX.y + 0.5) * (base_height + level * step_height);
}

void fragment() {
	ALBEDO = v_color;
}
