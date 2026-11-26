shader_type canvas_item;
// GBC watercolor finish for the 3D view. A full-screen pass below the HUD, on the stage's own layer.
//
//   1. LOW RES     the screen is point-sampled to chunky pixels. Cells are a whole number of screen pixels, the same formula as gbc_ink.gdshader.
//   2. MATERIAL    the Compatibility renderer has no material buffer, so each pixel finds the nearest material by hue (brightness removed).
//                  A hue far from every material keeps its own colour at the ramp's brightness: a red tile stays red instead of turning roof.
//   3. VALUE       brightness relative to that material's base brightness picks the step, so a lit roof and a lit wall both reach the paper.
//   4. DITHER      thresholds are shifted by a checker in the shadow steps and a crosshatch in the light steps, only inside a narrow band
//                  around each threshold, so a dither never spreads across a flat surface.
//
// Ink lines arrive already drawn (gbc_ink.gdshader) and are kept as they are. ground_paint.gd paints the ground on a known hue and step.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D unit_mask : filter_nearest, repeat_disable;   // white where a unit is visible: units stay at full resolution
uniform bool use_unit_mask = false;
uniform bool debug_mask = false;
uniform float paper_luma = 0.88;       // rendered brightness that is paper for any material
uniform bool palette_on = true;   // debug switches (model_preview.gd): the colour ramps, and the cream paper highlights
uniform bool paper_on = true;
uniform float unit_saturation = 0.8;  // units keep their art but sit a little closer to the muted world
// Figurines: 3D models whose mask copy is red (a sprite unit's is white). They get the wash's pixels, brightness steps and
// crosshatch, but on their own colours: no ramp, no paper (model_preview.gd).
uniform float figure_step = 0.09;     // brightness step, in luma
uniform float figure_band = 0.30;     // how far from a step's edge the crosshatch reaches, in steps
uniform float virtual_height = 340.0;
// Pixel jitter (stage_3d.gd _snap_camera): the camera only moves in whole low-res pixels, so every edge keeps its pixels; the
// finished picture is then slid by what was left over (snap_shift, in low-res pixels), so the motion stays smooth.
// cam_cell: the camera's whole-pixel position, so the wash's checker / dither patterns stay on the world, not the screen.
uniform vec2 snap_shift = vec2(0.0);
uniform vec2 cam_cell = vec2(0.0);
// Steps, as brightness over the material's base: deep | shade | base | light | highlight | paper.
uniform float deep_below = 0.20;
uniform float shade_below = 0.72;
uniform float base_below = 1.04;
uniform float light_below = 1.28;
uniform float checker_width = 0.035;   // half width of the checker band
uniform float hatch_width = 0.07;      // half width of the crosshatch band
uniform float hue_near = 0.30;         // hue distance that still counts fully as the material
uniform float hue_far = 0.60;          // from here on the pixel leans fully to its own hue
uniform float own_hue_max = 0.45;      // how far that lean goes
uniform float deep_lift = 0.40;       // the deep step leans toward the shade step: dark, never near black
uniform float detail_strength = 0.6;   // how much of the surface's own shading survives inside a step
// Tilt-shift (trial): blur by screen height away from a sharp band, BEFORE the wash and pixel step, so far and near ground soften.
// tilt_blur_px = 0: off. Units are never blurred.
uniform float tilt_blur_px = 0.0;
uniform float tilt_center = 0.52;      // screen y of the sharp band (0 top, 1 bottom)
uniform float tilt_half = 0.16;        // half the band's height
uniform float tilt_falloff = 0.30;     // past the band until full blur

const int RAMP_COUNT = 8;
const vec3 RAMPS[40] = vec3[40](
	vec3(0.204, 0.275, 0.192), vec3(0.459, 0.537, 0.200), vec3(0.659, 0.784, 0.416), vec3(0.863, 0.910, 0.498), vec3(0.937, 0.973, 0.812),   // grass
	vec3(0.141, 0.188, 0.161), vec3(0.247, 0.416, 0.227), vec3(0.482, 0.659, 0.439), vec3(0.639, 0.741, 0.431), vec3(0.812, 0.851, 0.627),   // foliage, muted: units are the loudest colour on screen
	vec3(0.271, 0.231, 0.184), vec3(0.620, 0.498, 0.290), vec3(0.753, 0.663, 0.498), vec3(0.851, 0.824, 0.690), vec3(0.902, 0.878, 0.769),   // path
	vec3(0.227, 0.227, 0.204), vec3(0.486, 0.478, 0.408), vec3(0.659, 0.651, 0.565), vec3(0.796, 0.788, 0.678), vec3(0.863, 0.851, 0.761),   // stone
	vec3(0.290, 0.165, 0.110), vec3(0.620, 0.290, 0.196), vec3(0.831, 0.478, 0.306), vec3(0.933, 0.643, 0.455), vec3(0.973, 0.839, 0.690),   // roof
	vec3(0.180, 0.149, 0.125), vec3(0.318, 0.278, 0.251), vec3(0.478, 0.384, 0.282), vec3(0.620, 0.498, 0.290), vec3(0.753, 0.663, 0.498),   // wood
	vec3(0.122, 0.227, 0.267), vec3(0.227, 0.478, 0.541), vec3(0.498, 0.753, 0.769), vec3(0.635, 0.843, 0.804), vec3(0.894, 0.957, 0.933),   // water
	vec3(0.180, 0.141, 0.251), vec3(0.337, 0.267, 0.478), vec3(0.549, 0.455, 0.722), vec3(0.769, 0.706, 0.878), vec3(0.925, 0.902, 0.965));  // cloth
// What each material looks like in the unfiltered render, not in its ramp: Synty foliage is a dull olive, the painted ground a bright lime.
// Hue as (red / green, blue / green), the same at any brightness.
const vec2 HUE_KEYS[8] = vec2[8](vec2(0.70, 0.35), vec2(0.95, 0.62), vec2(1.12, 0.60), vec2(1.02, 0.92), vec2(1.55, 0.60), vec2(1.25, 0.80), vec2(0.50, 1.12), vec2(1.20, 1.50));
// deep | shade | base | light | highlight | paper: the middle of each step, and how much the pale ones are dimmed.
const float STEP_CENTER[6] = float[6](0.12, 0.46, 0.88, 1.16, 1.36, 1.60);
const float STEP_DIM[6] = float[6](1.0, 1.0, 1.0, 0.97, 0.93, 0.93);
const float DETAIL_STEP = 0.04;
// The rendered brightness of each material's base step.
const float BASE_LUMA[8] = float[8](0.60, 0.46, 0.58, 0.55, 0.43, 0.42, 0.50, 0.30);
// Where each material reaches the paper. Foliage never does. Path and stone only at the road's brightness, so rocks stay below it.
const float PAPER_ABOVE[8] = float[8](1.45, 99.0, 1.55, 1.55, 1.45, 1.45, 1.45, 1.45);
const vec3 INK = vec3(0.271, 0.231, 0.184);     // #453b2f
const vec3 PAPER = vec3(0.961, 0.933, 0.820);   // #f5eed1
const vec3 POP = vec3(0.965, 0.961, 0.863);     // #f6f5dc
const vec3 LUMA = vec3(0.299, 0.587, 0.114);

// 4x4 crosshatch: one diagonal fills first, then the other, then the gaps.
// The render at `uv`, blurred by `amount` (0..1) of tilt_blur_px: a 3x3 Gaussian-ish kernel at a wide step, as the old tilt-shift.
vec3 tilt_sample(sampler2D tex, vec2 uv, vec2 texel, float amount) {
	if (amount < 0.02) {
		return textureLod(tex, uv, 0.0).rgb;
	}
	vec2 s = texel * tilt_blur_px * amount;
	vec3 sum = textureLod(tex, uv, 0.0).rgb * 4.0;
	sum += textureLod(tex, uv + vec2(s.x, 0.0), 0.0).rgb * 2.0;
	sum += textureLod(tex, uv - vec2(s.x, 0.0), 0.0).rgb * 2.0;
	sum += textureLod(tex, uv + vec2(0.0, s.y), 0.0).rgb * 2.0;
	sum += textureLod(tex, uv - vec2(0.0, s.y), 0.0).rgb * 2.0;
	sum += textureLod(tex, uv + s, 0.0).rgb;
	sum += textureLod(tex, uv - s, 0.0).rgb;
	sum += textureLod(tex, uv + vec2(s.x, -s.y), 0.0).rgb;
	sum += textureLod(tex, uv + vec2(-s.x, s.y), 0.0).rgb;
	return sum / 16.0;
}

const float HATCH[16] = float[16](
	 0.0, 10.0, 14.0,  4.0,
	11.0,  2.0,  6.0, 15.0,
	13.0,  7.0,  3.0, 12.0,
	 5.0,  8.0,  9.0,  1.0);

vec3 wash(vec3 c, vec2 cell_id) {
	if (!palette_on) {
		return c;
	}
	if (distance(c, INK) < 0.035) {
		return INK;
	}
	if (distance(c, PAPER) < 0.02) {
		return PAPER;   // the backdrop
	}
	float l = max(dot(c, LUMA), 0.02);
	if (paper_on && l > 0.955) {
		return POP;
	}
	vec2 hue = vec2(c.r, c.b) / max(c.g, 0.02);
	int ramp = 0;
	float best = 1.0e9;
	for (int i = 0; i < RAMP_COUNT; i++) {
		float d = distance(hue, HUE_KEYS[i]);
		if (d < best) {
			best = d;
			ramp = i;
		}
	}
	float raw = l / BASE_LUMA[ramp];
	float rel = raw;
	int value_step;
	if (rel < shade_below + checker_width) {
		rel += mod(cell_id.x + cell_id.y, 2.0) < 0.5 ? checker_width : -checker_width;
		value_step = rel < deep_below ? 0 : (rel < shade_below ? 1 : 2);
	} else {
		ivec2 p = ivec2(mod(cell_id, 4.0));
		rel += ((HATCH[p.y * 4 + p.x] + 0.5) / 16.0 - 0.5) * 2.0 * hatch_width;
		// Past paper_luma it is paper whatever the hue picked: the road's pale yellow is close to foliage, and no leaf is this bright.
		value_step = paper_on && (rel >= PAPER_ABOVE[ramp] || l > paper_luma) ? 5 : (rel < base_below ? 2 : (rel < light_below ? 3 : 4));
	}
	vec3 step_col;
	if (value_step == 5) {
		step_col = PAPER;
	} else if (value_step == 0) {
		step_col = mix(RAMPS[ramp * 5], RAMPS[ramp * 5 + 1], deep_lift);
	} else {
		step_col = RAMPS[ramp * 5 + value_step];
	}
	// Detail: small shifts inside the step, so carved stone and panels stay readable. A flat surface gets one shift and stays flat.
	// The pale steps only shift darker: nothing goes brighter than its step.
	float detail = clamp(1.0 + detail_strength * (raw / STEP_CENTER[value_step] - 1.0), 0.84, value_step >= 3 ? 1.0 : 1.16);
	step_col *= round(detail / DETAIL_STEP) * DETAIL_STEP * STEP_DIM[value_step];
	// Off every material: leans to the pixel's own hue at the same brightness as the step, never all the way, so a pure red stays in the palette's family.
	vec3 own = c / l * dot(step_col, LUMA);
	return mix(step_col, clamp(own, 0.0, 1.0), own_hue_max * smoothstep(hue_near, hue_far, best));
}

// A figurine's pixel: its brightness snapped to steps, crosshatched only near a step's edge as the wash does, its own hue kept.
vec3 figure_wash(vec3 c, vec2 cell_id) {
	if (distance(c, INK) < 0.035) {
		return INK;   // its outline: solid, not stepped or crosshatched
	}
	float l = max(dot(c, LUMA), 0.02);
	ivec2 p = ivec2(mod(cell_id, 4.0));
	float hatch = (HATCH[p.y * 4 + p.x] + 0.5) / 16.0 - 0.5;
	float s = floor(l / figure_step + 0.5 + hatch * 2.0 * figure_band) * figure_step;
	vec3 col = clamp(c / l * max(s, figure_step * 0.5), 0.0, 1.0);
	return mix(vec3(dot(col, LUMA)), col, unit_saturation);
}

void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	float cell = max(floor(res.y / virtual_height + 0.5), 1.0);
	vec2 px = SCREEN_UV * res + snap_shift * cell;   // the slide: this screen pixel shows the snapped picture this far over
	vec2 suv = px / res;
	vec2 cell_id = floor(px / cell);
	vec2 uv = (cell_id + 0.5) * cell / res;
	vec2 world_cell = cell_id + cam_cell;
	vec3 col;
	vec3 cell_mask = use_unit_mask ? textureLod(unit_mask, uv, 0.0).rgb : vec3(0.0);
	if (cell_mask.r > 0.5 && cell_mask.g < 0.5) {
		col = figure_wash(textureLod(screen_tex, uv, 0.0).rgb, world_cell);   // a red mask: a figurine, at the wash's pixel size
	} else if (use_unit_mask && textureLod(unit_mask, suv, 0.0).g > 0.5 && textureLod(unit_mask, suv, 0.0).r > 0.5) {
		col = textureLod(screen_tex, suv, 0.0).rgb;   // a unit (a white mask)
		col = mix(vec3(dot(col, LUMA)), col, unit_saturation);
	} else if (use_unit_mask && cell_mask.r > 0.5 && cell_mask.g > 0.5) {
		// Ground beside a unit: its own pixel, washed. The cell's sample would leak the unit's colour round it, and left raw it
		// showed as a lime fringe.
		col = wash(textureLod(screen_tex, suv, 0.0).rgb, world_cell);
	} else {
		float tilt = tilt_blur_px > 0.0 ? smoothstep(0.0, tilt_falloff, max(abs(SCREEN_UV.y - tilt_center) - tilt_half, 0.0)) : 0.0;
		col = wash(tilt_sample(screen_tex, uv, SCREEN_PIXEL_SIZE, tilt), world_cell);
	}
	if (debug_mask) {
		col = vec3(textureLod(unit_mask, suv, 0.0).r);
	}
	COLOR = vec4(col, 1.0);
}
