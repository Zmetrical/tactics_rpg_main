// Burning ground's voxel mounds (Stage3D._fire_mound_mesh), shared by fire_mound.gdshader and fire_mound_outline.gdshader so
// the cube and its outline move as one. INSTANCE_CUSTOM = (mound, level, the mound's resting height in cubes, 0).
// Slow and small on purpose: burning ground is ambient and must not pull the eye (docs/ui/motion_rules.md, rule 3).
//  - each mound's height changes on its own beat: one cube more, now and then one less, never below one;
//  - its upper cubes sway a little side to side;
//  - whichever cube is on top this beat takes the hot colour.
// Each tile uses its own seed (its world position), so a line of fire does not move in step.

uniform float beats_per_second = 2.5;
uniform float sway = 0.012;   // world units, per cube above the base

float fire_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// The mound's height this beat, in cubes.
float fire_height(vec4 c, vec2 seed) {
	float beat = floor(TIME * beats_per_second + fire_hash(vec2(c.x, 9.0) + seed));
	float up = step(0.5, fire_hash(vec2(c.x, 3.0) + seed * 5.0 + beat * 0.61));
	float down = step(0.8, fire_hash(vec2(c.x, 5.0) + seed + beat * 0.37));
	return max(c.z + up - down, 1.0);
}

// Moves VERTEX for this beat: hidden above the height, swayed with height. Returns the height.
float fire_move(inout vec3 vertex, vec4 c, vec2 seed) {
	float h = fire_height(c, seed);
	vertex.x += sin(TIME * 2.2 + c.x * 1.7 + seed.x) * sway * c.y;
	vertex.z += cos(TIME * 1.9 + c.x * 2.3 + seed.y) * sway * 0.6 * c.y;
	if (c.y >= h) {
		vertex = vec3(0.0);
	}
	return h;
}
