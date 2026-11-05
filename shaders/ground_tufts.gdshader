shader_type spatial;
render_mode specular_disabled;
// Ground of the GBC watercolor look: the flat per-tile colour (instance COLOR, an sRGB value) with sparse "v" grass marks on a loose world-space
// grid, so they stay on the ground when the camera moves. Each grid cell holds one mark or nothing; about 80% of the ground stays empty.

uniform float tuft_shade = 0.55;     // the ground's own colour, darker: one step below it after the filter
uniform float grid_size = 0.75;      // world units per mark cell
uniform float texel = 0.055;         // world size of one mark pixel
uniform float density : hint_range(0.0, 1.0) = 0.3;
uniform float virtual_height = 340.0;   // the watercolor pass height
uniform float shadow_checker = 0.2;     // how much sun the light cells of a shadow's checker get

uniform vec4 ground_color;              // the scene's two tile colours, as ground_paint.gd paints them
uniform vec4 road_color;
uniform float bleed_width = 0.2;     // how far, in tiles, each colour dithers into the other

// Where a prop stands, the tile dithers one step darker around its base. ground_paint.gd bakes the mask: 1 at the base, 0 at the end of its reach.
uniform sampler2D prop_mask : hint_default_black, filter_linear, repeat_disable;
uniform vec2 prop_mask_tiles = vec2(1.0);   // the map size in tiles, which the mask covers
uniform float prop_dither_strength = 0.7;   // share of dark pixels at the prop's base
uniform float prop_shade = 0.55;            // the tile's own colour, darker: one step below it after the filter

const float BAYER[16] = float[16](
	 0.0,  8.0,  2.0, 10.0,
	12.0,  4.0, 14.0,  6.0,
	 3.0, 11.0,  1.0,  9.0,
	15.0,  7.0, 13.0,  5.0);

varying vec3 world_pos;
varying vec2 tile_pos;
varying vec4 bleed_sides;

float hash12(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	tile_pos = VERTEX.xz;
	bleed_sides = INSTANCE_CUSTOM;
}

// The ordered threshold of one chunky pixel.
float bayer_at(vec2 frag) {
	ivec2 p = ivec2(mod(frag, 4.0));
	return (BAYER[p.y * 4 + p.x] + 0.5) / 16.0;
}

// Where a tile touches the other colour, the two dither into each other: an ordered fade, half and half at the shared edge, so both tiles meet seamlessly.
vec3 bled_tile_color(vec3 tile, vec2 frag) {
	float near = 1.0e9;
	if (bleed_sides.r > 0.5) {
		near = min(near, tile_pos.y + 0.5);
	}
	if (bleed_sides.g > 0.5) {
		near = min(near, 0.5 - tile_pos.x);
	}
	if (bleed_sides.b > 0.5) {
		near = min(near, 0.5 - tile_pos.y);
	}
	if (bleed_sides.a > 0.5) {
		near = min(near, tile_pos.x + 0.5);
	}
	if (near >= bleed_width) {
		return tile;
	}
	float reach = 0.5 * (1.0 - near / bleed_width);
	float road_share = distance(tile, road_color.rgb) < 0.02 ? 1.0 - reach : reach;
	return bayer_at(frag) < road_share ? road_color.rgb : ground_color.rgb;
}

void fragment() {
	float pixel = max(floor(VIEWPORT_SIZE.y / virtual_height + 0.5), 1.0);
	vec2 frag = floor(FRAGCOORD.xy / pixel);
	vec3 tile = bled_tile_color(COLOR.rgb, frag);
	vec3 col = mix(tile / 12.92, pow((tile + 0.055) / 1.055, vec3(2.4)), step(0.04045, tile));
	// Only on green ground: roads and stone stay flat.
	if (tile.g > tile.r * 1.05 && tile.g > tile.b * 1.3) {
		vec2 cell = floor(world_pos.xz / grid_size);
		if (hash12(cell) < density) {
			vec2 jitter = vec2(hash12(cell + 17.0), hash12(cell + 41.0)) * (grid_size - texel * 3.0);
			ivec2 t = ivec2(floor((world_pos.xz - cell * grid_size - jitter) / texel));
			// . . .   the v, three marks across two rows
			// X . X
			// . X .
			if ((t.y == 0 && (t.x == 0 || t.x == 2)) || (t.y == 1 && t.x == 1)) {
				col *= tuft_shade;
			}
		}
	}
	float prop_share = texture(prop_mask, (world_pos.xz + 0.5) / prop_mask_tiles).r * prop_dither_strength;
	if (bayer_at(frag) < prop_share) {
		col *= prop_shade;
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
}

// Cast shadows: every other chunky pixel of a shadow lets a little sun through, which lands one step above the shadow after the filter. Cells match
// gbc_watercolor.gdshader, so every shadow on the ground is the same even checker, whatever the tile's colour.
void light() {
	float cell = max(floor(VIEWPORT_SIZE.y / virtual_height + 0.5), 1.0);
	vec2 id = floor(FRAGCOORD.xy / cell);
	float sun = ATTENUATION > 0.5 ? 1.0 : (mod(id.x + id.y, 2.0) < 0.5 ? shadow_checker : 0.0);
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * sun * LIGHT_COLOR / PI;
}
