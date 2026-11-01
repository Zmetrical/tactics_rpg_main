shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back;
// Step 7c: smoke puffs. One MultiMesh of voxel cubes; instance transform = emitter position, INSTANCE_CUSTOM =
// (phase 0..1, speed factor, size factor, kind 0 chimney / 1 fire). A puff climbs, leans along the wind, grows, changes colour and fades
// over `life` seconds, then starts again (alpha is 0 at the jump). Its centre snaps to the voxel grid so it moves in voxel steps.
uniform float life = 3.4;
uniform float rise = 1.5;
uniform vec2 wind = vec2(0.8, 0.6);
uniform float drift = 0.8;
uniform float wobble = 0.10;
uniform float size_from = 0.7;
uniform float size_to = 1.9;
uniform float alpha_max = 0.6;
uniform float voxel = 0.25;
uniform vec4 chimney_from : source_color = vec4(0.96, 0.95, 0.93, 1.0);
uniform vec4 chimney_to : source_color = vec4(0.79, 0.79, 0.82, 1.0);
uniform vec4 fire_ember : source_color = vec4(1.0, 0.63, 0.25, 1.0);
uniform vec4 fire_from : source_color = vec4(0.55, 0.53, 0.51, 1.0);
uniform vec4 fire_to : source_color = vec4(0.77, 0.76, 0.75, 1.0);

varying vec4 v_col;

void vertex() {
	float phase = INSTANCE_CUSTOM.x;
	float spd = INSTANCE_CUSTOM.y;
	float sz = INSTANCE_CUSTOM.z;
	float is_fire = INSTANCE_CUSTOM.w;
	float t = fract(TIME / life * spd + phase);
	vec3 origin = MODEL_MATRIX[3].xyz;
	float a = phase * 40.0;
	vec3 off = vec3(
		wind.x * drift * t + sin(t * 8.0 + a) * wobble * t,
		rise * t,
		wind.y * drift * t + cos(t * 7.0 + a) * wobble * t);
	vec3 centre = floor((origin + off) / voxel) * voxel + vec3(0.5 * voxel);
	float s = mix(size_from, size_to, t) * sz;
	VERTEX = VERTEX * s + (centre - origin);
	vec3 c_chimney = mix(chimney_from.rgb, chimney_to.rgb, t);
	vec3 c_fire = mix(fire_ember.rgb, fire_from.rgb, smoothstep(0.0, 0.2, t));
	c_fire = mix(c_fire, fire_to.rgb, smoothstep(0.2, 1.0, t));
	vec3 c = mix(c_chimney, c_fire, step(0.5, is_fire));
	float shade = 0.82 + 0.18 * NORMAL.y;
	float alpha = alpha_max * smoothstep(0.0, 0.1, t) * (1.0 - smoothstep(0.5, 1.0, t));
	v_col = vec4(c * shade, alpha);
}

void fragment() {
	ALBEDO = v_col.rgb;
	ALPHA = v_col.a;
}
