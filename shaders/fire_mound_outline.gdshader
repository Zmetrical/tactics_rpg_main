shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// The outline of burning ground's mound cubes (fire_mound.gdshader's next pass): each cube again a little bigger, back faces
// only, in the ink's brown, moving with its cube (fire_mound.gdshaderinc).
#include "res://shaders/fire_mound.gdshaderinc"

uniform float width = 0.011;
uniform vec4 ink : source_color = vec4(0.271, 0.231, 0.184, 1.0);   // #453b2f, gbc_ink.gdshader's

void vertex() {
	vec2 seed = floor(NODE_POSITION_WORLD.xz * 3.0);
	VERTEX += NORMAL * width;
	fire_move(VERTEX, INSTANCE_CUSTOM, seed);
}

void fragment() {
	ALBEDO = ink.rgb;
}
