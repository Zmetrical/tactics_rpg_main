shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Stable sun shadows (docs/decisions/2026-11-21-stable-sun-shadows.md): a full-screen quad, child of the stage camera, that finds each
// pixel's world point from the depth buffer and looks it up in the baked sun shadow map (sun_shadow_depth.gdshader). The map's texels
// are fixed in the world, so shadow edges never crawl. In shadow it draws the picture again with the sun's share of the light taken out;
// elsewhere it draws nothing.
//
// gbc_watercolor.gdshader reads a material from its hue, and a sunlit road or pale roof only reads right because it is paper bright
// (its own hue sits near foliage). Darkened, it would turn green, so a paper-bright pixel in shadow takes the path's hue: warm and brown.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D shadow_map : repeat_disable, filter_nearest;
uniform sampler2D unit_mask : filter_nearest, repeat_disable;   // white where a unit is: units are never darkened (decision record)
uniform bool use_unit_mask = false;
uniform float amount = 0.0;            // how much of the sun's light a shadow takes (sun_shadow.gd strength); 0 until the first bake
uniform mat4 world_to_light;           // the sun camera's view
uniform float half_size = 32.0;        // half the map's width, in world units
uniform float texel = 0.03;            // one map texel, in world units
uniform float near_plane = 0.5;
uniform float far_plane = 160.0;
uniform vec3 to_sun = vec3(0.0, 1.0, 0.0);   // world direction toward the sun
uniform vec3 sun_light = vec3(1.0);    // colour * energy, linear
uniform vec3 ambient = vec3(0.3);      // colour * energy, linear
// Bias, in world units: the point steps off its surface toward the light and the camera before the lookup, and must be this much
// deeper than the map to count as shadowed. Too small and a roof shadows itself in blotches; too big and shadows detach from feet.
uniform float normal_offset = 0.1;
uniform float depth_bias = 0.08;
uniform float paper_luma = 0.88;       // gbc_watercolor.gdshader's: from here a lit pixel is paper
uniform vec3 path_hue = vec3(1.12, 1.0, 0.60);   // gbc_watercolor.gdshader HUE_KEYS[2] (path) as a colour, green = 1
uniform bool debug_tint = false;       // shadow in red

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);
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

void fragment() {
	ALBEDO = vec3(1.0);
	ALPHA = 0.0;
	float d = texture(depth_tex, SCREEN_UV).r;
	bool sky = d >= 0.99999;
	bool unit = use_unit_mask && texture(unit_mask, SCREEN_UV).r > 0.5;
	if (amount > 0.0 && !sky && !unit) {
		vec3 world = (INV_VIEW_MATRIX * vec4(view_pos(SCREEN_UV, INV_PROJECTION_MATRIX), 1.0)).xyz;
		vec3 n = normalize(cross(dFdx(world), dFdy(world)));
		if (dot(n, INV_VIEW_MATRIX[2].xyz) < 0.0) {
			n = -n;   // the face the camera sees
		}
		float ndl = dot(n, to_sun);
		if (ndl > 0.02) {   // a face turned from the sun is already dark: the sun never lit it
			vec3 lp = (world_to_light * vec4(world + n * max(normal_offset, texel * 2.0), 1.0)).xyz;
			vec2 uv = vec2(0.5 + lp.x / (2.0 * half_size), 0.5 - lp.y / (2.0 * half_size));
			if (all(greaterThanEqual(uv, vec2(0.0))) && all(lessThanEqual(uv, vec2(1.0)))) {
				vec3 enc = texture(shadow_map, uv).rgb;
				float stored = dot(round(enc * 255.0), vec3(1.0 / 255.0, 1.0 / 65025.0, 1.0 / 16581375.0));
				float here = (-lp.z - near_plane) / (far_plane - near_plane);
				if (here > stored + max(depth_bias, texel * 2.0) / (far_plane - near_plane)) {
					// Lit = ambient part + sun part; in shadow only the ambient part is left. Compatibility adds the shadowed sun's pass onto
					// the stored (sRGB) picture, so both parts are in sRGB: each light term is bent the same way first.
					vec3 a = pow(ambient, vec3(1.0 / 2.2));
					vec3 s = pow(sun_light * ndl, vec3(1.0 / 2.2));
					vec3 ratio = mix(vec3(1.0), a / max(a + s, vec3(0.001)), amount);
					vec3 c = texture(screen_tex, SCREEN_UV).rgb;
					vec3 shaded = c * ratio;
					if (dot(c, LUMA) > paper_luma) {
						shaded = path_hue * (dot(shaded, LUMA) / dot(path_hue, LUMA));
					}
					ALBEDO = debug_tint ? vec3(1.0, 0.25, 0.25) : shaded;
					ALPHA = 1.0;
				}
			}
		}
	}
}
