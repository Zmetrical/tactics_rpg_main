shader_type spatial;
render_mode unshaded;
// Step 7c: overworld chunk shader. Same look as the plain vertex-colour material, plus
//  - the cross-section clip of the slice debug view (clip_z, local z), and
//  - cheap animation of the voxels the mesher tags in UV.x: 1 = WATER, 2 = FALL (waterfall sheet), 3 = FOAM.
// Everything is a function of the voxel cell and TIME: no textures, no per-frame script, no extra draw call. Steps are quantised to voxels.
// Cel look: the vertex colours already carry the face light, so shaded faces (sides, bottoms) are only hue-shifted toward
// shadow_tint at the same brightness: shadows go cool and coloured instead of grey. The outlines are a separate pass (colored_lineart.gdshader).
uniform float clip_z = 1.0e9;
uniform float anim_on : hint_range(0.0, 1.0) = 1.0;
uniform float voxel = 0.25;
uniform float wave_speed = 1.4;
uniform float wave_amp = 0.07;
uniform float sparkle_rate = 3.0;
uniform float sparkle_density = 0.03;
uniform float sparkle_mix = 0.5;
uniform float fall_speed = 9.0;
uniform float fall_period = 5.0;
uniform float fall_duty = 0.38;
uniform float fall_amp = 0.22;
uniform float foam_rate = 4.0;
uniform float foam_dip = 0.10;
uniform vec4 shadow_tint : source_color = vec4(0.62, 0.56, 0.86, 1.0);  // hue of the shaded faces (only its hue counts)
uniform float shadow_hue_mix : hint_range(0.0, 1.0) = 0.6;              // 0 = plain grey shade
uniform float pastel_lift : hint_range(0.0, 1.0) = 0.0;                 // mixes every colour toward white
uniform bool wash_grass = false;
uniform vec4 wash_grass_color : source_color = vec4(0.596, 0.835, 0.337, 1.0);   // #98d556, WASH_GRASS in ground_paint.gd

varying vec3 local_pos;
varying vec3 local_nrm;
varying float kind;

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	local_pos = VERTEX;
	local_nrm = NORMAL;
	kind = UV.x;
}

void fragment() {
	if (local_pos.z > clip_z - 0.0005) {
		discard;
	}
	vec3 col = COLOR.rgb;
	if (kind < 0.5) {
		float k = (1.0 - local_nrm.y) * 0.5;   // top 0, side 0.5, bottom 1
		vec3 tint = shadow_tint.rgb / max(dot(shadow_tint.rgb, vec3(0.299, 0.587, 0.114)), 0.001);
		col *= mix(vec3(1.0), tint, k * shadow_hue_mix);
		// Watercolor look: green tops are one flat grass, the colour the exploration scenes paint, so the filter puts both on the same step.
		if (wash_grass && local_nrm.y > 0.5 && col.g > col.r * 1.02 && col.g > col.b * 1.15) {
			col = wash_grass_color.rgb;
		}
	}
	col = mix(col, vec3(1.0), pastel_lift);
	if (anim_on > 0.5 && kind > 0.5) {
		// The voxel that owns this face: step half a hair inside along the normal.
		vec3 cell = floor(local_pos / voxel - local_nrm * 0.02);
		int k = int(kind + 0.5);
		if (k == 1 && local_nrm.y > 0.5) {
			float h = hash13(vec3(cell.x, 3.0, cell.z));
			float w = sin(dot(cell.xz, vec2(0.55, 0.35)) + TIME * wave_speed + h * 2.0) * 0.5 + 0.5;
			w = floor(w * 3.0) / 3.0;
			col *= 1.0 + (w - 0.5) * 2.0 * wave_amp;
			float s = hash13(vec3(cell.x, floor(TIME * sparkle_rate), cell.z));
			if (s > 1.0 - sparkle_density) {
				col = mix(col, vec3(1.0), sparkle_mix);
			}
		} else if (k == 2) {
			float hc = hash13(vec3(cell.x, 7.0, cell.z));
			float s = floor(cell.y + TIME * fall_speed * (0.75 + 0.5 * hc));
			float lit = step(fract(s / fall_period + hc), fall_duty);
			col = col * (1.0 - fall_amp * 0.5) + (vec3(1.0) - col) * lit * fall_amp;
		} else if (k == 3) {
			float f = hash13(vec3(cell.x + cell.y * 17.0, floor(TIME * foam_rate), cell.z));
			col *= 1.0 - foam_dip * step(0.65, f);
		}
	}
	ALBEDO = col;
}
