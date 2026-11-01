shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Coloured lineart for the 3D view: a full-screen quad (scripts/run/colored_lineart.gd, a child of the camera) that finds edges in the depth
// buffer and draws each line in the colour of the surface it sits on, darker and more saturated, never black.
//
//   SILHOUETTE  linear depth jumps between neighbours. Drawn only on the nearer side, so the line takes the colour of the object in front.
//   CREASE      1 / depth is linear across any flat face on screen, so its second difference is 0 there and spikes where two faces meet
//               (voxel steps, ledges, wall corners). Divided by the centre value so it does not grow or fade with distance.
//   COLOUR      optional: a jump in scene colour (grass meeting rock). Off by default, voxel colour noise would outline every voxel.
//
// Depth only, no normal buffer: works in the Compatibility renderer. Drawn with the lowest render priority so it runs before the
// other transparent passes (fog of war cloud): hidden terrain does not get lines through the fog.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform float line_px = 1.0;                         // line width in screen pixels (in PS1 cells when virtual_height > 0)
uniform float virtual_height = 0.0;                  // PS1 pass height: lines are widened to whole chunky pixels so they survive it. 0 = native
uniform float silhouette_threshold = 0.04;           // relative depth jump that counts as an outline
uniform float crease_threshold = 0.02;               // relative 1/depth kink that counts as an inner line
uniform float crease_strength : hint_range(0.0, 1.0) = 0.7;
uniform float color_threshold = 0.18;                // scene colour jump that counts as a line
uniform float color_strength : hint_range(0.0, 1.0) = 0.0;
uniform float line_darken : hint_range(0.0, 1.0) = 0.55;   // line = surface colour * this
uniform float line_saturation = 1.5;                 // >1 = richer than the surface
uniform vec4 line_hue : source_color = vec4(0.55, 0.38, 0.42, 1.0);  // warm brown-rose pull, as in hand-inked pastel art
uniform float line_hue_mix : hint_range(0.0, 1.0) = 0.25;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float fade_start = 200.0;                    // lines thin out with distance (camera units)
uniform float fade_end = 400.0;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);   // QuadMesh 1x1 -> the whole screen
}

float linear_depth(vec2 uv, mat4 inv_proj) {
	float d = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 v = inv_proj * vec4(ndc, 1.0);
	return -v.z / v.w;
}

void fragment() {
	float cell = 1.0;
	if (virtual_height > 0.0) {
		cell = max(floor(VIEWPORT_SIZE.y / virtual_height + 0.5), 1.0);
	}
	vec2 px = line_px * cell / VIEWPORT_SIZE;
	vec2 uv = SCREEN_UV;

	float c = linear_depth(uv, INV_PROJECTION_MATRIX);
	float l = linear_depth(uv - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float r = linear_depth(uv + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float d = linear_depth(uv - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float u = linear_depth(uv + vec2(0.0, px.y), INV_PROJECTION_MATRIX);

	// Silhouette: only where this pixel is in front of a neighbour.
	float far_n = max(max(l, r), max(d, u));
	float sil = step(silhouette_threshold, (far_n - c) / c);

	// Crease: second difference of 1 / depth, relative to the centre.
	float ic = 1.0 / c;
	float lap = abs(1.0 / l + 1.0 / r - 2.0 * ic) + abs(1.0 / d + 1.0 / u - 2.0 * ic);
	float crease = step(crease_threshold, lap / ic) * crease_strength;
	// A crease next to a silhouette is the silhouette's far side: skip it (it would be coloured by the background).
	float near_n = min(min(l, r), min(d, u));
	crease *= step(c * (1.0 - silhouette_threshold), near_n);

	vec3 scene = texture(screen_tex, uv).rgb;
	float edge = max(sil, crease);
	if (color_strength > 0.0) {
		vec3 sl = texture(screen_tex, uv - vec2(px.x, 0.0)).rgb;
		vec3 sd = texture(screen_tex, uv - vec2(0.0, px.y)).rgb;
		float dc = max(length(scene - sl), length(scene - sd));
		edge = max(edge, step(color_threshold, dc) * color_strength);
	}
	edge *= 1.0 - smoothstep(fade_start, fade_end, c);

	vec3 ink = scene * line_darken;
	ink = mix(vec3(dot(ink, vec3(0.299, 0.587, 0.114))), ink, line_saturation);
	vec3 hue = line_hue.rgb / max(dot(line_hue.rgb, vec3(0.299, 0.587, 0.114)), 0.001);
	ink = mix(ink, ink * hue, line_hue_mix);
	ALBEDO = clamp(ink, 0.0, 1.0);
	ALPHA = edge * opacity;
}
