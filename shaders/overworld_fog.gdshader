// Fog + roads F4: cloud sea over the overworld (option A). One horizontal plane at the cloud top (overworld_fog.gd keeps it under the camera). Each fragment walks the view ray down through a
// height texture (terrain top per cell) to the ground it covers and reads the fog mask there (0 = fogged, 1 = clear), so the clear holes
// sit on the revealed land at any yaw, not shifted by the plane's height. Anything taller than the cloud top (castle summit, spires) is in front
// of the plane and pokes through. Fog thins over the last `thick` units above the ground and stays at most max_alpha (faint silhouette).
// Renderer independent (no depth texture: the project runs on gl_compatibility).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;

uniform sampler2D mask_tex : filter_linear, repeat_disable;
uniform sampler2D height_tex : filter_nearest, repeat_disable;
uniform vec2 mask_pos;        // world xz of the mask's min corner
uniform vec2 mask_size;       // world size of the mask
uniform vec2 height_pos;
uniform vec2 height_size;
uniform vec2 plane_pos;       // world xz of the plane's min corner (edge fade)
uniform vec2 plane_size;
uniform float fog_bottom = 0.0;
uniform float thick = 3.0;
uniform float max_alpha = 0.85;
uniform bool solid = false;   // no thinning at all: fogged land is fully hidden
uniform float virtual_height = 340.0;   // the watercolor pass height
uniform float edge_low = 0.2;           // solid: the mask range drawn as a checker
uniform float edge_high = 0.8;
uniform float edge_fade = 10.0;
uniform vec4 cloud_color : source_color = vec4(0.96, 0.97, 0.98, 1.0);
uniform vec4 shade_color : source_color = vec4(0.77, 0.81, 0.87, 1.0);
uniform float noise_scale = 0.07;
uniform vec2 wind = vec2(0.6, 0.25);
uniform int steps = 24;
uniform int debug_view = 0;   // 1 = mask read at the ground (white = clear), 2 = ground height / 20, 3 = body

varying vec3 wpos;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), u.x), mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.03 + vec2(17.1, 9.2);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 rd = normalize(wpos - CAMERA_POSITION_WORLD);
	float down = max(-rd.y, 0.05);
	float t_max = max(wpos.y - fog_bottom, 0.0) / down;
	vec2 hit = wpos.xz;
	float ground = fog_bottom;
	for (int i = 1; i <= steps; i++) {
		vec3 p = wpos + rd * (t_max * float(i) / float(steps));
		float h = texture(height_tex, (p.xz - height_pos) / height_size).r;
		hit = p.xz;
		ground = p.y;
		if (p.y <= h) {
			ground = h;
			break;
		}
	}
	float clear = texture(mask_tex, (hit - mask_pos) / mask_size).r;
	float body = clamp((wpos.y - ground) / thick, 0.0, 1.0);
	float n = fbm(wpos.xz * noise_scale + wind * TIME * 0.05);
	vec2 e2 = min(wpos.xz - plane_pos, plane_pos + plane_size - wpos.xz);
	float edge = clamp(min(e2.x, e2.y) / edge_fade, 0.0, 1.0);
	ALBEDO = mix(shade_color.rgb, cloud_color.rgb, smoothstep(0.3, 0.75, n));
	ALPHA = (1.0 - clear) * body * mix(0.8, 1.0, n) * max_alpha * edge;
	if (solid) {
		// Paper or nothing, with an even checker where the mask fades, in the watercolor pass's chunky pixels.
		float a = (1.0 - clear) * edge;
		vec2 cell = floor(FRAGCOORD.xy / max(floor(VIEWPORT_SIZE.y / virtual_height + 0.5), 1.0));
		ALPHA = a > edge_high ? 1.0 : (a < edge_low ? 0.0 : (mod(cell.x + cell.y, 2.0) < 0.5 ? 1.0 : 0.0));
	}
	if (debug_view > 0) {
		ALBEDO = vec3(debug_view == 1 ? clear : (debug_view == 2 ? ground / 20.0 : body));
		ALPHA = 1.0;
	}
}
