shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Sun shadow map, written once per bake (scripts/battle/sun_shadow.gd): a full-screen quad in front of the sun camera turns the depth
// buffer into colour, distance from the sun camera over [near, far] packed into 24 bits of RGB. The Compatibility renderer cannot hand
// a depth buffer to another viewport, so it travels as colour. Compatibility writes an unshaded ALBEDO into the viewport as it is
// (checked 2026-11-21), so the bytes come out as packed.

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform float near_plane = 0.5;
uniform float far_plane = 160.0;

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);   // QuadMesh 1x1 -> the whole viewport
}

void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, d);
#endif
	vec4 v = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	float z = clamp((-v.z / v.w - near_plane) / (far_plane - near_plane), 0.0, 1.0);
	// 24-bit pack: whole steps of 1/255 per channel, so each byte holds one digit.
	float a = floor(z * 255.0);
	float b = floor(fract(z * 255.0) * 255.0);
	float c = floor(fract(z * 65025.0) * 255.0);
	ALBEDO = vec3(a, b, c) / 255.0;
}
