shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Ink for the GBC watercolor look: a full-screen quad (scripts/battle/gbc_ink.gd, a child of the camera) that finds silhouettes in the depth
// buffer and draws them one chunky pixel wide in a fixed warm brown, on the nearer side only. Interior creases get a faint line of the same ink.
//
// Depth only, so it works in the Compatibility renderer. Drawn inside the 3D pass; gbc_watercolor.gdshader runs after it and keeps the ink.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform float virtual_height = 340.0;                 // the watercolor pass height: lines are whole chunky pixels so they survive it
// Debug widths (model_preview.gd), by what the stage's unit mask says a pixel is: black = terrain, green = prop, red or white =
// unit. Widths are screen pixels, 0 = no line. Off (by_kind false) = the game: one chunky pixel everywhere, in `ink`.
uniform bool by_kind = false;
uniform sampler2D unit_mask : filter_nearest, repeat_disable;
uniform float tile_px = 5.0;
uniform float prop_px = 3.0;
uniform float unit_px = 3.0;
uniform vec4 tile_ink : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 unit_ink : source_color = vec4(0.271, 0.231, 0.184, 1.0);   // the preview's backdrop brown
uniform vec4 prop_ink : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// A prop's line goes round its silhouette only (owner, 2026-11-27: a line at every block step made a forest a web of white):
// where it meets what is not a prop, or stands this far (world units) in front of another prop. False = every depth step.
uniform bool prop_silhouette = true;
uniform float prop_gap = 0.6;
// No lines on a ground effect (owner): where `effect_map` marks the cell, whatever stands above the cell's ground takes none,
// and the ground keeps only its edges. One texel a cell: red = an effect, green = the height level.
uniform bool use_effect_map = false;
uniform sampler2D effect_map : filter_nearest, repeat_disable;
uniform float level_step = 0.5;
uniform float silhouette_threshold = 0.008;           // relative depth jump that counts as an outline
uniform float ledge_depth = 2.5;                      // depth jump, in world units, up to which the colour check below applies
uniform float color_threshold = 0.05;                 // scene colour difference that makes a short depth jump worth a line
uniform float crease_threshold = 0.012;              // relative 1 / depth kink that counts as an inner line (wall corners, battlements)
uniform float crease_strength : hint_range(0.0, 1.0) = 0.4;   // other corners stay faint: dark washes, not ink
uniform float contact_threshold = 0.0025;            // the same kink where a wall meets the ground, which bends the depth only a little
uniform float contact_strength : hint_range(0.0, 1.0) = 1.0;  // the line where a wall stands on the ground
uniform vec4 ink : source_color = vec4(0.271, 0.231, 0.184, 1.0);     // #453b2f

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);   // QuadMesh 1x1 -> the whole screen
}

vec3 view_pos(vec2 uv, mat4 inv_proj) {
	float d = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 v = inv_proj * vec4(ndc, 1.0);
	return v.xyz / v.w;
}

// Standing on the ground: going one way stays nearly level, going the other way climbs. "Nearly", because from the wall's side of the corner the
// level way still starts with a bit of wall.
bool stands_on_ground(vec3 level_way, vec3 climb_way) {
	return abs(level_way.y) < 0.25 * length(level_way) && abs(climb_way.y) > 0.5 * length(climb_way);
}

void fragment() {
	float cell = max(floor(VIEWPORT_SIZE.y / virtual_height + 0.5), 1.0);
	vec2 uv = SCREEN_UV;
	float width = cell;
	bool unit = false;
	bool prop = false;
	if (by_kind) {
		vec3 m = textureLod(unit_mask, uv, 0.0).rgb;
		unit = m.r > 0.5;
		prop = !unit && m.g > 0.5;
		width = unit ? unit_px : (prop ? prop_px : tile_px);
	}
	vec2 px = max(width, 1.0) / VIEWPORT_SIZE;

	vec3 vc = view_pos(uv, INV_PROJECTION_MATRIX);
	vec3 vl = view_pos(uv - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 vr = view_pos(uv + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 vd = view_pos(uv - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	vec3 vu = view_pos(uv + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float c = -vc.z;
	float l = -vl.z;
	float r = -vr.z;
	float d = -vd.z;
	float u = -vu.z;
	float far_n = l;
	vec2 far_uv = uv - vec2(px.x, 0.0);
	if (r > far_n) {
		far_n = r;
		far_uv = uv + vec2(px.x, 0.0);
	}
	if (d > far_n) {
		far_n = d;
		far_uv = uv - vec2(0.0, px.y);
	}
	if (u > far_n) {
		far_n = u;
		far_uv = uv + vec2(0.0, px.y);
	}
	float near_n = min(min(l, r), min(d, u));
	// A short jump needs the two sides to look different too: the back edge of a ledge between two tiles of one colour has nothing to separate.
	// A long one is always a line, so a tower stays outlined against a wall of the same stone.
	bool jump = (far_n - c) / c > silhouette_threshold;
	float sil = 0.0;
	if (jump) {
		sil = far_n - c > ledge_depth ? 1.0 : step(color_threshold, distance(texture(screen_tex, uv).rgb, texture(screen_tex, far_uv).rgb));
	}
	// Crease: second difference of 1 / depth, relative to the centre. Skipped at a depth jump on either side.
	float ic = 1.0 / c;
	float lap_x = 1.0 / l + 1.0 / r - 2.0 * ic;
	float lap_y = 1.0 / d + 1.0 / u - 2.0 * ic;
	float lap = abs(lap_x) + abs(lap_y);
	// A wall standing on the ground gets real ink, or it melts into a floor of the same colour. Other corners stay faint.
	mat3 to_world = mat3(INV_VIEW_MATRIX);
	vec3 tl = to_world * (vl - vc);
	vec3 tr = to_world * (vr - vc);
	vec3 td = to_world * (vd - vc);
	vec3 tu = to_world * (vu - vc);
	bool contact = lap_x + lap_y > 0.0 && (stands_on_ground(tl, tr) || stands_on_ground(tr, tl) || stands_on_ground(td, tu) || stands_on_ground(tu, td));
	float crease = step(contact ? contact_threshold : crease_threshold, lap / ic) * (contact ? contact_strength : crease_strength);
	crease = jump ? 0.0 : crease * step(c * (1.0 - silhouette_threshold), near_n);
	ALBEDO = ink.rgb;
	ALPHA = max(sil, crease);
	if (by_kind) {
		if (width < 0.5) {
			ALPHA = 0.0;
		} else if (unit || prop) {
			ALBEDO = unit ? unit_ink.rgb : prop_ink.rgb;
			ALPHA = float(jump);   // the whole rim, whatever the colours behind it; no creases, which would fill a small figure with ink
			if (prop && jump && prop_silhouette && far_n - c <= prop_gap) {
				// Any neighbour that is not a prop: the mask is half size, so the one deepest neighbour alone can miss the edge.
				float inside = min(min(textureLod(unit_mask, uv - vec2(px.x, 0.0), 0.0).g, textureLod(unit_mask, uv + vec2(px.x, 0.0), 0.0).g),
						min(textureLod(unit_mask, uv - vec2(0.0, px.y), 0.0).g, textureLod(unit_mask, uv + vec2(0.0, px.y), 0.0).g));
				ALPHA = float(inside < 0.5);
			}
		} else {
			vec3 world = (INV_VIEW_MATRIX * vec4(vc, 1.0)).xyz;
			ivec2 at = ivec2(floor(world.xz + 0.5));
			ivec2 size = textureSize(effect_map, 0);
			vec2 e = use_effect_map && at.x >= 0 && at.y >= 0 && at.x < size.x && at.y < size.y ? texelFetch(effect_map, at, 0).rg : vec2(0.0);
			ALBEDO = tile_ink.rgb;
			if (e.r > 0.5) {
				ALPHA = world.y > floor(e.g * 255.0 + 0.5) * level_step + 0.04 ? 0.0 : sil;
			}
			// The line round a prop's foot goes too (a ground pixel beside a prop), or it would thicken the prop's rim.
			if (textureLod(unit_mask, uv - vec2(px.x, 0.0), 0.0).g + textureLod(unit_mask, uv + vec2(px.x, 0.0), 0.0).g
					+ textureLod(unit_mask, uv - vec2(0.0, px.y), 0.0).g + textureLod(unit_mask, uv + vec2(0.0, px.y), 0.0).g > 0.5) {
				ALPHA = sil;
			}
			// No tile line right beside a unit: it would run along the unit's rim.
			vec2 two = 2.0 * px;
			if (max(max(textureLod(unit_mask, uv - vec2(two.x, 0.0), 0.0).r, textureLod(unit_mask, uv + vec2(two.x, 0.0), 0.0).r),
					max(textureLod(unit_mask, uv - vec2(0.0, two.y), 0.0).r, textureLod(unit_mask, uv + vec2(0.0, two.y), 0.0).r)) > 0.5) {
				ALPHA = 0.0;
			}
		}
	}
}
