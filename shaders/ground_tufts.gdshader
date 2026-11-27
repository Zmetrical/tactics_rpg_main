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

// Pattern from a tile sheet (art migration test, scripts/tools/model_preview.gd "Pack tiles"): the tile keeps its painted colour and takes only
// the sheet tile's light and dark, as its luminance over the rect's mean. Off by default. Rects in 16 px tiles: (x, y, width, height).
uniform bool detail_on = false;
uniform sampler2D detail_atlas : source_color, filter_nearest, repeat_disable;
uniform ivec4 detail_grass_rect = ivec4(0, 0, 1, 1);
uniform ivec4 detail_road_rect = ivec4(0, 0, 1, 1);
uniform float detail_grass_mean = 0.5;   // linear luminance of the rect's tiles, measured once in model_preview.gd
uniform float detail_road_mean = 0.5;
uniform float detail_strength = 1.0;
// Cells under a preview tile (stage_3d.gd set_highlights): drawn flat in the ground's colour, or the tile's tint took the pattern's light and dark and
// the watercolor pass broke it into speckles. One texel a cell, red = flat.
uniform bool use_flat_cells = false;
uniform sampler2D flat_cells : filter_nearest, repeat_disable;

// Auto-tiling (model_preview.gd, from the tiles picked in its "Tile picker" tool), one set for the ground and one for the road. Each tile
// is four 8 px quarters; a quarter looks at its two sides and the corner between them and takes the same quarter of the middle, edge,
// outer or inner corner tile. auto_tiles: 13 for the ground, then 13 for the road, each middle, edges N S W E, outer corners
// NW NE SW SE, inner corners NW NE SW SE, as (column, row) in 16 px tiles.
uniform bool auto_ground_on = false;
uniform bool auto_road_on = false;
uniform sampler2D auto_ground_atlas : source_color, filter_nearest, repeat_disable;
uniform sampler2D auto_road_atlas : source_color, filter_nearest, repeat_disable;
uniform ivec2 auto_tiles[52];
// Sets 2 and 3: two more grounds, for tiles painted alt_color_a / alt_color_b (a tile's own surface, ground_paint.gd).
uniform bool auto_a_on = false;
uniform bool auto_b_on = false;
uniform sampler2D auto_a_atlas : source_color, filter_nearest, repeat_disable;
uniform sampler2D auto_b_atlas : source_color, filter_nearest, repeat_disable;
uniform vec4 alt_color_a = vec4(-1.0);
uniform vec4 alt_color_b = vec4(-1.0);
uniform ivec2 auto_extra[32];        // other middle tiles (flowers), 8 for the ground then 8 for the road
uniform ivec4 auto_extra_count = ivec4(0);   // by set
uniform float auto_extra_share = 0.12;       // share of the middle cells that show one
uniform sampler2D auto_mask : filter_nearest, repeat_disable;   // one texel per map cell: bits N E S W NE SE SW NW = that neighbour is the same surface
uniform vec4 auto_mean = vec4(0.5);          // linear luminance of each middle tile, by set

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

// Which sheet tile this pixel reads: set 0 = the ground, 1 = the road.
ivec2 auto_tile(int set, vec2 cellw, ivec2 q) {
	int m = int(texelFetch(auto_mask, ivec2(cellw), 0).r * 255.0 + 0.5);
	bool east = q.x >= 8;
	bool south = q.y >= 8;
	bool h = (m & (east ? 2 : 8)) != 0;
	bool v = (m & (south ? 4 : 1)) != 0;
	bool d = (m & (south ? (east ? 32 : 64) : (east ? 16 : 128))) != 0;
	int corner = (south ? 2 : 0) + (east ? 1 : 0);
	int base = set * 13;
	if (!h && !v) {
		return auto_tiles[base + 5 + corner];
	} else if (!v) {
		return auto_tiles[base + (south ? 2 : 1)];
	} else if (!h) {
		return auto_tiles[base + (east ? 4 : 3)];
	} else if (!d) {
		return auto_tiles[base + 9 + corner];
	}
	int extras = auto_extra_count[set];
	if (extras > 0 && hash12(cellw + 3.3) < auto_extra_share) {
		return auto_extra[set * 8 + int(hash12(cellw + 5.9) * float(extras))];
	}
	return auto_tiles[base];
}

void fragment() {
	float pixel = max(floor(VIEWPORT_SIZE.y / virtual_height + 0.5), 1.0);
	vec2 frag = floor(FRAGCOORD.xy / pixel);
	bool is_road = distance(COLOR.rgb, road_color.rgb) < 0.02;
	int set = is_road ? 1 : distance(COLOR.rgb, alt_color_a.rgb) < 0.02 ? 2 : distance(COLOR.rgb, alt_color_b.rgb) < 0.02 ? 3 : 0;
	bool auto_tiled = detail_on && (set == 1 ? auto_road_on : set == 2 ? auto_a_on : set == 3 ? auto_b_on : auto_ground_on);
	vec3 tile = auto_tiled ? COLOR.rgb : bled_tile_color(COLOR.rgb, frag);   // auto tiles draw their own edge
	vec3 col = mix(tile / 12.92, pow((tile + 0.055) / 1.055, vec3(2.4)), step(0.04045, tile));
	bool green = tile.g > tile.r * 1.05 && tile.g > tile.b * 1.3;
	vec2 cellw = floor(world_pos.xz + 0.5);
	ivec2 at = ivec2(cellw);
	ivec2 cells = textureSize(flat_cells, 0);
	bool plain = use_flat_cells && at.x >= 0 && at.y >= 0 && at.x < cells.x && at.y < cells.y && texelFetch(flat_cells, at, 0).r > 0.5;
	if (plain) {
		// One colour under every preview tile, road or grass: the tint over them mixed into different colours (owner).
		vec3 base = ground_color.rgb;
		col = mix(base / 12.92, pow((base + 0.055) / 1.055, vec3(2.4)), step(0.04045, base));
	} else if (auto_tiled) {
		ivec2 q = clamp(ivec2(floor((tile_pos + 0.5) * 16.0)), ivec2(0), ivec2(15));
		ivec2 sheet_px = auto_tile(set, cellw, q) * 16 + q;
		vec3 d = set == 1 ? texelFetch(auto_road_atlas, sheet_px, 0).rgb : set == 2 ? texelFetch(auto_a_atlas, sheet_px, 0).rgb
				: set == 3 ? texelFetch(auto_b_atlas, sheet_px, 0).rgb : texelFetch(auto_ground_atlas, sheet_px, 0).rgb;
		float mean = auto_mean[set];
		col *= mix(1.0, dot(d, vec3(0.2126, 0.7152, 0.0722)) / mean, detail_strength);
	} else if (detail_on) {
		ivec4 r = green ? detail_grass_rect : detail_road_rect;
		ivec2 pick = ivec2(int(hash12(cellw + 1.7) * float(r.z)), int(hash12(cellw + 9.1) * float(r.w)));
		ivec2 q = clamp(ivec2(floor((tile_pos + 0.5) * 16.0)), ivec2(0), ivec2(15));
		vec3 d = texelFetch(detail_atlas, (r.xy + pick) * 16 + q, 0).rgb;
		float lum = dot(d, vec3(0.2126, 0.7152, 0.0722));
		col *= mix(1.0, lum / (green ? detail_grass_mean : detail_road_mean), detail_strength);
	}
	// Only on green ground: roads and stone stay flat. The sheet's pattern replaces the marks.
	if (green && !detail_on) {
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
