shader_type spatial;
render_mode unshaded, shadows_disabled;
// The cubes of burning ground's mounds: their level's colour (the instance colour), the hot colour on top. The motion is
// fire_mound.gdshaderinc's.
#include "res://shaders/fire_mound.gdshaderinc"

uniform vec4 tip_color : source_color = vec4(0.93, 0.36, 0.04, 1.0);   // dim enough for the watercolor pass's base step

varying vec3 v_color;

void vertex() {
	vec2 seed = floor(NODE_POSITION_WORLD.xz * 3.0);
	float h = fire_move(VERTEX, INSTANCE_CUSTOM, seed);
	v_color = INSTANCE_CUSTOM.y >= h - 1.0 && INSTANCE_CUSTOM.y >= 1.0 ? tip_color.rgb : COLOR.rgb;   // the base never turns tip
}

void fragment() {
	ALBEDO = v_color;
}
