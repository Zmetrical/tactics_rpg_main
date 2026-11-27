// Structures for the redesigned maps (docs/superpowers/specs/2026-11-27-map-redesign-design.md): bridge, ruin, tower,
// mountain, water, castle and village pieces in Blockbench units (16 = 1 tile, 8 = one height level), centred on x / z, feet at y = 0. Painted and exported by
// kit_builder.js. Run through the Blockbench MCP's execute_script: read both files, new Function each, call this one with
// kit_builder's build. Output: art/kit/props/map/<name>.gltf and workflow/art/sources/props/map/<name>.bbmodel.
// `sheet: true` builds all pieces side by side in one open project to look at, and writes nothing.
const half = v => Math.round(v * 2) / 2;

function piece(fill) {
	const out = [];
	// box from its lower corner and size
	const B = (mat, x, y, z, w, h, d, rot) => {
		const f = [half(x), half(y), half(z)];
		out.push([mat, f, [f[0] + Math.round(w), f[1] + Math.round(h), f[2] + Math.round(d)], rot]);
	};
	// box centred on x / z
	const C = (mat, mx, y, mz, w, h, d, rot) => B(mat, mx - Math.round(w) / 2, y, mz - Math.round(d) / 2, w, h, d, rot);
	// half-circle of voussoirs over (cx, cy), each one cube turned a 22.5 degree step
	const arc = (cx, cy, r, thick, depth, from = 0, to = 180) => {
		const len = Math.round(2 * r * Math.tan(Math.PI / 16)) + 1;
		for (let a = from; a <= to; a += 22.5) {
			const rad = a * Math.PI / 180;
			// the end voussoirs sit half a step up so they do not hang under the springing
			const l = a === 0 || a === 180 ? Math.ceil(len / 2) : len, up = a === 0 || a === 180 ? len / 4 : 0;
			C('stone', cx - r * Math.cos(rad), cy + r * Math.sin(rad) + up - thick / 2, 0, l, thick, depth + ((a / 22.5) % 2), [0, 0, 90 - a]);
		}
	};
	// wall above an arch: columns from the ring's middle up to `top(x)`
	const spandrel = (cx, cy, r, x0, x1, depth, top) => {
		for (let x = x0; x < x1; x += 4) {
			const dx = Math.min(Math.abs(x - cx), Math.abs(x + 4 - cx)), y = cy + Math.round(Math.sqrt(Math.max(0, r * r - dx * dx)));
			if (top(x) > y) B('stone', x, y, -depth / 2, 4, top(x) - y, depth);
		}
	};
	// ivy: a leaf clump on a lip with a ragged hanging card under it
	const ivy = (x, y, z, w) => { C('leaf', x, y - 2, z, Math.min(w, 5), 3, 3); };   // a tuft only: hanging strips read as flags (owner)
	const rubble = list => { for (const [x, z, s] of list) C('rock', x, 0, z, s, Math.max(2, s - 2), s - 1); };
	fill({ B, C, arc, spandrel, ivy, rubble });
	return out;
}

// a ruined wall one tile wide: column heights left to right (4 texels each)
const brokenWall = (heights, extra) => piece(k => {
	heights.forEach((h, i) => { k.B('stone', -8 + i * 4, 0, -3, 4, h, 6); k.B('stone', -8 + i * 4, h, -2, 4, 2, 4); });
	k.B('stone', -8, 0, -4, 16, 4, 8);
	extra(k);
});

// octagonal tower body, 2 tiles across: two crossed boxes and the same pair turned 45 degrees
const drum = (k, y, h, r) => {
	const side = Math.round(r * 0.83);
	k.C('stone', 0, y, 0, r * 2, h, side);
	k.C('stone', 0, y + 0.5, 0, side, h - 1, r * 2);
	k.C('stone', 0, y, 0, r * 2 - 1, h - 1, side, [0, 45, 0]);   // tops half a texel apart, or they flicker
	k.C('stone', 0, y + 0.5, 0, side, h - 2, r * 2 - 1, [0, 45, 0]);
};

const PIECES = {
	// 3 tiles long, 2 wide, walking surface at 3 levels (24)
	bridge_arch: piece(k => {
		for (const s of [-1, 1]) {
			k.C('stone', s * 20, 0, 0, 8, 22, 30);
			k.C('stone', s * 20, 0, 0, 10, 4, 34);
			for (const z of [-1, 1]) k.C('rock', s * 20, 0, z * 18, 6, 10, 6, [0, 45, 0]);   // cutwater
		}
		k.arc(0, 4, 16, 4, 30);
		k.spandrel(0, 4, 17, -16, 16, 28, () => 22);
		k.C('stone', 0, 22, 0, 48, 2, 32);
		k.ivy(-18, 22, 16, 8, 9); k.ivy(11, 22, -16, 6, 6);
	}),
	// one deck tile and its edge pieces
	bridge_deck: piece(k => { k.C('stone', 0, 0, 0, 16, 4, 16); k.C('stone', 0, 4, 0, 16, 2, 16); }),
	bridge_parapet: piece(k => {
		for (const s of [-1, 1]) k.C('stone', s * 6, 0, 0, 4, 10, 4);
		k.C('stone', 0, 0, 0, 8, 7, 2); k.C('stone', 0, 7, 0, 8, 2, 4);
		for (const s of [-1, 1]) k.C('stone', s * 6, 10, 0, 5, 2, 5);
	}),
	// the span that fell: deck stops in a jagged lip
	bridge_broken: piece(k => {
		k.C('stone', -18, 0, 0, 12, 22, 30); k.C('stone', -18, 0, 0, 14, 4, 34);
		k.arc(0, 4, 16, 4, 30, 0, 45);
		[[-12, 22, 18], [-8, 22, 14], [-4, 22, 20], [0, 22, 8]].forEach(([x, top, z], i) => k.B('stone', x, 14 + i * 2, -z / 2, 4, top - 14 - i * 2, z + 6));
		k.C('stone', -10, 22, 0, 28, 2, 32);
		k.rubble([[8, -6, 8], [14, 5, 6], [3, 9, 5], [19, -9, 4]]);
		k.ivy(-4, 22, 14, 8, 11);
	}),
	broken_wall_low: brokenWall([14, 10, 12, 6], k => k.rubble([[5, 7, 5], [-3, 8, 3]])),
	broken_wall_mid: brokenWall([32, 28, 20, 24], k => {
		k.C('soot', -2, 12, 3, 2, 10, 1); k.C('soot', -2, 12, -3, 2, 10, 1);   // arrow slit
		k.ivy(-5, 30, 3, 7, 14);
	}),
	broken_wall_high: piece(k => {
		// a tall wall with an arched window: jambs, ring, and a jagged head
		for (const s of [-1, 1]) { k.C('stone', s * 6, 0, 0, 4, 36, 6); }
		k.C('stone', 0, 0, 0, 16, 4, 8); k.C('stone', 0, 4, 0, 8, 12, 6); k.C('stone', 0, 15, 0, 10, 2, 8);
		for (const [x, h] of [[-6, 14], [-2, 9], [2, 4], [6, 2]]) k.C('stone', x, 34, 0, 4, h, 5);
		for (const [x, y, a] of [[-3.5, 28, 45], [0, 30.5, 0], [3.5, 28, -45]]) k.C('stone', x, y, 0, 6, 3, 7, [0, 0, a]);
		k.C('stone', 0, 32, 0, 8, 4, 5);
		k.ivy(6, 34, 3, 5, 18);
		k.rubble([[-6, 7, 4], [4, -7, 5]]);
	}),
	// freestanding gate arch of a lost hall: 3 tiles wide, 1 deep
	great_arch: piece(k => {
		for (const s of [-1, 1]) {
			k.C('stone', s * 19, 0, 0, 10, 26, 10);
			k.C('stone', s * 19, 0, 0, 14, 5, 14);
			k.C('stone', s * 17, 24, 0, 10, 3, 12);
		}
		k.arc(0, 26, 14, 5, 10);
		k.spandrel(0, 26, 15, -24, 24, 8, x => ({ '-24': 52, '-20': 56, '-16': 46, '-12': 48, '-8': 44, '-4': 46, 0: 44, 4: 42, 8: 38, 12: 34, 16: 36, 20: 30 })[x]);
		k.C('stone', -19, 26, 0, 10, 22, 8);
		k.ivy(-20, 50, 4, 8, 20); k.ivy(14, 34, 4, 7, 10);
		k.rubble([[11, 9, 6], [22, -8, 7], [-9, -9, 4]]);
	}),
	// round tower in stackable slices, 2 tiles across, 4 levels (32) a slice
	tower_round_base: piece(k => { drum(k, 0, 6, 16); drum(k, 6, 26, 14); k.C('soot', 0, 6, 14, 8, 14, 1); k.C('plank', 0, 6, 14.5, 6, 12, 1); k.C('stone', 0, 20, 14, 10, 3, 3); }),
	tower_round_mid: piece(k => { drum(k, 0, 32, 14); drum(k, 28, 3, 15); for (const [x, z, w, d] of [[0, 14, 3, 1], [14, 0, 1, 3], [0, -14, 3, 1], [-14, 0, 1, 3]]) k.C('soot', x, 10, z, w, 11, d); k.ivy(-9, 26, 10, 7, 16); }),
	tower_round_top: piece(k => {
		drum(k, 0, 4, 15); drum(k, 4, 4, 16);
		for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4; k.C('stone', Math.cos(a) * 14, 8, Math.sin(a) * 14, 5, 7, 5, i % 2 ? [0, 45, 0] : undefined); }
	}),
	tower_round_ruin: piece(k => {
		drum(k, 0, 8, 14);
		for (const [x, z, h] of [[-9, -9, 26], [0, -12, 20], [9, -9, 14], [-12, 0, 22], [-9, 9, 10]]) k.C('stone', x, 8, z, 8, h, 8, [0, 45, 0]);
		k.rubble([[10, 12, 8], [15, 3, 5], [2, 15, 6]]);
		k.ivy(-12, 28, 4, 6, 14);
	}),
};

// ---------------------------------------------------------------- mountains, water, castle, village and timber

// two roof slabs meeting at a ridge along x, and stepped gable ends under them
const roofOn = (k, mat, wall, len, span, y) => {
	const slab = Math.round(span / 2 * Math.SQRT2) + 3;
	for (const s of [-1, 1]) k.C(mat, 0, y + span / 4 - 1.5, s * span / 4, len + 3 - (s > 0 ? 1 : 0), 3, slab, [s * 45, 0, 0]);
	for (let i = 0; i < 4; i++) for (const e of [-1, 1]) k.C(wall, e * (len / 2 - 1.5), y + i * span / 8, 0, 2, span / 8, Math.round(span * (1 - (i + 0.8) / 4)));
	k.C('bark', 0, y + span / 2 - 1, 0, len + 4, 2, 3);
};
// half-timbered house: stone foot, plaster storeys with beams, a window a storey, steep roof, chimney
const house = (k, len, span, storeys) => {
	k.C('stone', 0, 0, 0, len + 1, 5, span + 1);
	for (let s = 0; s < storeys; s++) {
		const y = 5 + s * 14, j = s;   // each storey juts a texel further out
		k.C('plaster', 0, y, 0, len + j * 2 - 2, 14, span + j * 2 - 2);
		k.C('bark', 0, y + 12, 0, len + j * 2, 2, span + j * 2);
		for (const a of [-1, 1]) for (const b of [-1, 1]) k.C('bark', a * (len / 2 + j - 2), y, b * (span / 2 + j - 2), 3, 12, 3);
		for (const b of [-1, 1]) { k.C('soot', -len / 5, y + 3, b * (span / 2 + j - 1), 5, 7, 1); k.C('soot', len / 5, y + 3, b * (span / 2 + j - 1), 5, 7, 1); }
	}
	k.C('plank', 0, 0, span / 2 + 1, 7, 13, 1);
	const top = 5 + storeys * 14;
	roofOn(k, 'slate', 'plaster', len + storeys * 2 - 2, span + storeys * 2, top);
	k.B('stone', len / 2 - 8, top, -3, 5, span / 2 + 7, 5);
	k.B('stone', len / 2 - 9, top + span / 2 + 7, -4, 7, 2, 7);
};
// plank deck on stilts, `len` along x, walking surface at `h`
const stilts = (k, len, h, rail) => {
	k.C('plank', 0, h - 3, 0, len, 3, 14);
	for (let x = -len / 2 + 3; x <= len / 2 - 3; x += (len - 6) / 2) for (const z of [-1, 1]) {
		k.C('bark', x, 0, z * 5, 3, h - 3, 3);
		if (rail) k.C('bark', x, h, z * 6, 2, 7, 2);
	}
	for (const z of [-1, 1]) { k.C('bark', 0, Math.round(h / 2), z * 5, len - 6, 2, 1); if (rail) k.C('bark', 0, h + 5, z * 6, len - 4, 2, 1); }
};
const fall = (k, h) => {
	k.C('fall', 0, 0, 0, 16, h, 3);
	k.C('fall', -2, 0, 2, 7, h - 2, 1);
	k.C('water', 0, h, -2, 16, 1, 7);
	for (const [x, z, w] of [[-6, 4, 6], [0, 5, 8], [6, 3, 5]]) k.C('foam', x, 0, z, w, 3 + (w % 2), 5);
};
const pine = (k, h) => {
	k.C('bark', 0, 0, 0, 4, h * 0.35, 4);
	for (let i = 0; i < 4; i++) {
		const w = Math.round(22 - i * 5), y = h * 0.22 + i * h * 0.17;
		k.C('leaf', 0, y, 0, w, h * 0.12, w);
		k.C('leaf', 0, y + h * 0.09, 0, w - 4, h * 0.1, w - 4, [0, 45, 0]);
	}
	k.C('leaf', 0, h * 0.9, 0, 4, h * 0.1, 4);
};

Object.assign(PIECES, {
	// 2 tiles wide, 8 levels: the wall of a gorge
	// natural span, walking surface at 3 levels (24)
	boulder_pile: piece(k => { k.C('rock', -3, 0, 0, 11, 9, 10, [0, 22.5, 0]); k.C('rock', 5, 0, 3, 8, 6, 8, [0, -22.5, 0]); k.C('rock', 3, 0, -5, 7, 5, 6); k.C('rock', -1, 8, 1, 6, 5, 6, [0, 45, 0]); }),
	cliff_pine: piece(k => pine(k, 44)),
	cypress: piece(k => { k.C('bark', 0, 0, 0, 3, 8, 3); [[7, 6, 8], [10, 12, 10], [9, 22, 10], [7, 32, 8], [4, 40, 7]].forEach(([w, y, h], i) => k.C('leaf', 0, y, 0, w, h, w, i % 2 ? [0, 45, 0] : undefined)); }),

	waterfall_low: piece(k => fall(k, 8)),
	waterfall_mid: piece(k => fall(k, 24)),
	waterfall_high: piece(k => fall(k, 48)),
	stepping_stones: piece(k => { for (const [x, z, w, a] of [[-4, -4, 6, 22.5], [3, 1, 7, -22.5], [-3, 5, 5, 45]]) k.C('rock', x, 0, z, w, 3, w, [0, a, 0]); }),
	reeds: piece(k => { for (const [x, z, h] of [[-4, -2, 12], [2, 3, 15], [4, -4, 9]]) for (const a of [0, 60, -60]) k.C('blade', x, 0, z, 8, h, 0, [0, a, 0]); }),
	bank_rocks: piece(k => { for (const [x, z, w, h] of [[-5, -2, 7, 5], [1, 1, 5, 3], [6, -1, 4, 4], [-1, 5, 3, 2]]) k.C('rock', x, 0, z, w, h, w - 1, [0, w % 2 ? 22.5 : -22.5, 0]); }),

	// two round arches on three piers, 3 tiles, walk on top at 4 levels (32)
	arcade: piece(k => {
		for (const x of [-21, 0, 21]) { k.C('stone', x, 0, 0, 6, 22, 12); k.C('stone', x, 0, 0, 8, 4, 14); k.C('stone', x, 19, 0, 8, 3, 14); }
		for (const x of [-10.5, 10.5]) { k.arc(x, 20, 9, 3, 12); k.spandrel(x, 20, 9, x - 7.5, x + 8.5, 10, () => 30); }
		for (const x of [-21, 0, 21]) k.B('stone', x - 3, 22, -5, 6, 8, 10);
		k.C('stone', 0, 30, 0, 48, 2, 14);
		k.ivy(-20, 30, 7, 7, 13);
	}),
	// a flight 3 tiles long rising 3 levels (24)
	stair_flight: piece(k => { for (let i = 0; i < 12; i++) k.B('stone', -24 + i * 4, 0, -8, 4, (i + 1) * 2, 16); for (const z of [-9, 7]) for (let i = 0; i < 3; i++) k.B('stone', -24 + i * 16, 0, z, 16, i * 8 + 6, 2); }),
	// 1 tile of curtain wall with a walk at 3 levels (24)
	wall_walk: piece(k => { k.C('stone', 0, 0, 0, 16, 4, 14); k.C('stone', 0, 4, 0, 16, 18, 11); k.C('stone', 0, 22, 0, 16, 2, 15); for (const x of [-4, 4]) k.C('stone', x, 24, 6, 5, 7, 3); k.C('stone', 0, 24, 6, 16, 3, 2); }),
	// the gable of a fallen chapel with its round window
	rose_window: piece(k => {
		for (const s of [-1, 1]) k.C('stone', s * 14, 0, 0, 6, 40, 8);
		k.C('stone', 0, 0, 0, 22, 22, 6);
		for (let a = 0; a < 360; a += 45) k.C('stone', Math.cos(a * Math.PI / 180) * 9, 30 + Math.sin(a * Math.PI / 180) * 9 - 2, 0, 8, 4, 7 + (a % 90 ? 1 : 0), [0, 0, a + 90]);
		for (const a of [0, 45, 90, 135]) k.C('stone', 0, 29, 0, 16, 2, 2 + a / 90, [0, 0, a]);
		for (const [x, y, w, h] of [[-9, 38, 7, 8], [-3, 40, 6, 11], [3, 40, 6, 6], [9, 36, 6, 5]]) k.C('stone', x, y, 0, w, h, 6);
		k.ivy(-14, 40, 4, 6, 18); k.rubble([[8, 8, 6], [-5, 7, 4]]);
	}),
	rubble_slope: piece(k => { for (const [x, y, z, w, a] of [[-4, 0, -3, 10, 22.5], [4, 0, 2, 9, -22.5], [-5, 0, 5, 7, 45], [-3, 6, -3, 8, -22.5], [-5, 11, -4, 6, 22.5], [3, 5, -4, 6, 45]]) k.C('rock', x, y, z, w, w - 3, w - 1, [0, a, 0]); k.B('stone', -8, 0, -8, 5, 22, 5); }),

	// two square towers, a gate arch with the walk above, banners: 6 tiles wide
	gatehouse: piece(k => {
		for (const s of [-1, 1]) {
			k.C('stone', s * 32, 0, 0, 32, 6, 34); k.C('stone', s * 32, 6, 0, 30, 58, 32); k.C('stone', s * 32, 64, 0, 34, 4, 36);
			for (const x of [-12, 0, 12]) for (const z of [-15, 15]) k.C('stone', s * 32 + x, 68, z, 7, 8, 5);
			for (const x of [-14, 14]) k.C('stone', s * 32 + x, 68, 0, 5, 8, 7);
			k.C('soot', s * 32, 40, 16, 4, 12, 1); k.C('banner', s * 32, 16, 17, 10, 22, 1); k.C('bark', s * 32, 38, 17, 14, 2, 2);
		}
		k.arc(0, 18, 14, 5, 26); k.spandrel(0, 18, 15, -17, 19, 22, () => 44);
		k.C('stone', 0, 44, 0, 34, 4, 26);
		for (const x of [-10, 0, 10]) k.C('stone', x, 48, 11, 6, 6, 4);
		for (let x = -10; x <= 10; x += 5) k.C('iron', x, 20, 0, 2, 12, 2);
		k.C('iron', 0, 27, 0, 24, 2, 1);
	}),
	house_small: piece(k => house(k, 30, 24, 1)),
	house_tall: piece(k => house(k, 32, 26, 3)),
	stilt_walkway: piece(k => stilts(k, 32, 16, true)),
	stilt_stair: piece(k => { for (let i = 0; i < 8; i++) k.B('plank', -16 + i * 4, i * 2, -7, 5, 2, 14); for (const z of [-6, 4]) { k.B('bark', 13, 0, z, 3, 14, 2); k.B('bark', -1, 0, z, 3, 7, 2); } }),
	plank_bridge: piece(k => { for (let x = -24; x < 24; x += 6) k.B('plank', x, 22, -8 + ((x / 6) % 2), 5, 2, 15); for (const z of [-7, 5]) { k.B('bark', -24, 19, z, 48, 3, 2); k.B('bark', -24, 24, z, 2, 8, 2); k.B('bark', 22, 24, z, 2, 8, 2); k.B('bark', -23, 30, z, 46, 1, 1); } }),
	fence_run: piece(k => { for (const x of [-7, 7]) k.C('bark', x, 0, 0, 2, 11, 2); for (const y of [4, 8]) k.C('plank', 0, y, 0, 16, 2, 1); }),
});

// ---------------------------------------------------------------- structures: walkable, cut to the grid
// y = 0 is the ground (level 1) under them; a walkable top at level L is at (L - 1) * 8. Anchored on the centre of their
// anchor tile. Nothing may rise above a walkable top except outside its tiles (docs/superpowers/plans/
// 2026-11-27-structures-as-terrain.md).
const gateTower = side => piece(k => {
	k.B('stone', -24, -16, -24, 48, 53, 48); k.B('stone', -26, -16, -26, 52, 20, 52);
	k.B('stone', -25, 33, -25, 50, 3, 50); k.B('stone', -24, 36, -24, 48, 4, 48);
	for (let x = -23; x < 22; x += 11) k.B('stone', x, 36, -28, 7, 11, 4);                      // merlons: north edge
	for (let z = -23; z < 22; z += 11) k.B('stone', side < 0 ? -28 : 24, 36, z, 4, 11, 7);      // and the outer side
	if (side < 0) { k.B('banner', -6, 8, 24, 12, 22, 1); k.B('bark', -8, 30, 24, 16, 2, 2); }
	k.B('soot', side * 14 - 1, 14, 24, 3, 12, 1);
	k.ivy(side * 17, 30, 25, 7, 18);
});

Object.assign(PIECES, {
	s_tower_w: gateTower(-1),
	s_tower_e: gateTower(1),
	// the walk over the gate: tiles x -1..1, z 0..1 from the anchor, top at level 5
	s_gate_deck: piece(k => {
		k.B('stone', -24, 28, -8, 48, 4, 32);
		for (const s of [-1, 1]) { k.B('stone', s < 0 ? -24 : 18, 21, -8, 6, 7, 32); k.B('stone', s < 0 ? -18 : 12, 25, -8, 6, 3, 32); }
		k.B('stone', -24, 28, -11, 48, 8, 3);
		for (let x = -23; x < 22; x += 11) k.B('stone', x, 36, -11, 7, 5, 3);
		k.B('stone', -24, 24, 23, 48, 4, 2);
	}),
	// four steps climbing north: the anchor tile is the highest (level 5), three more run south
	s_gate_stairs: piece(k => { [32, 24, 16, 8].forEach((h, i) => { k.B('stone', -8, -16, -8 + i * 16, 16, h + 14, 16); k.B('stone', -9, h - 2, -8 + i * 16, 18, 2, 16); }); }),
	// against the north edge of the anchor tile, ground to level 6
	s_ladder: piece(k => { for (const x of [-6, 4]) k.B('bark', x, 0, -8, 2, 44, 2); for (let y = 4; y < 42; y += 5) k.B('plank', -5, y, -8, 10, 1, 1); }),
	// 3 x 3 timber house, a flat roof walk at level 3
	s_house: piece(k => {
		k.B('stone', -24, -16, -24, 48, 18, 48); k.B('plaster', -23, 2, -23, 46, 11, 46);
		for (const x of [-24, -2, 20]) for (const z of [-24, 20]) k.B('bark', x, 2, z, 4, 11, 4);
		k.B('bark', -24, 13, -24, 48, 2, 48); k.B('plank', -24, 15, -24, 48, 1, 48);
		k.B('plank', 4, 0, 23, 9, 12, 2); k.B('soot', -15, 4, 23, 7, 7, 1);
	}),
});

// ---------------------------------------------------------------- modular keep kit: one tile each, composed per scene
// m_block<L>: a walkable column whose top is level L (y = 0 is the ground, level 1). m_parapet_* and m_stair_face sit
// on a walkable top (y = 0 is that surface). m_window / m_pier are the hall's tall back wall, scenery.
const column = L => piece(k => {
	const top = (L - 1) * 8;
	k.B('stone', -8, -16, -8, 16, top + 14, 16);
	k.B('stone', -8, top - 2, -8, 16, 2, 16);
	k.B('stone', -9, -2, -9, 18, 4, 18);
});
const parapet = side => piece(k => {
	const along = side === 'n' || side === 's', edge = side === 'n' || side === 'w' ? -9 : 6;
	const B = (a, y, w, h) => along ? k.B('stone', a, y, edge, w, h, 3) : k.B('stone', edge, y, a, 3, h, w);
	B(-8, 0, 16, 3); B(-7, 3, 5, 5); B(2, 3, 5, 5);
});

Object.assign(PIECES, {
	m_block2: column(2), m_block3: column(3), m_block4: column(4), m_block5: column(5),
	m_parapet_n: parapet('n'), m_parapet_s: parapet('s'), m_parapet_w: parapet('w'), m_parapet_e: parapet('e'),
	// three treads down the south face of a block one level above its neighbour
	m_stair_face: piece(k => { [[8, -8, 6], [11, -8, 4], [14, -8, 2]].forEach(([z, y, h]) => k.B('stone', -8, y, z, 16, h, 3)); }),
	// a walkway over the yard: slab to level 4, corbelled under
	m_deck4: piece(k => { k.B('stone', -8, 21, -8, 16, 3, 16); k.B('stone', -8, 18, -6, 4, 3, 12); k.B('stone', 4, 18, -6, 4, 3, 12); k.B('stone', -8, 20, -7, 16, 1, 14); }),
	// where the walkway broke off: a jagged lip to fall from
	m_deck_lip: piece(k => { k.B('stone', -8, 21, -8, 4, 3, 14); k.B('stone', -4, 21, -5, 3, 2, 9); k.B('stone', -8, 18, -6, 3, 3, 12); k.rubble([[2, 3, 6], [5, -4, 4], [-1, -2, 5]]); k.ivy(-6, 20, 7, 5, 9); }),
	// the hall's lancet windows and buttresses, two and a half storeys
	m_window: piece(k => {
		k.B('stone', -8, 0, -3, 4, 46, 6); k.B('stone', 4, 0, -3, 4, 46, 6); k.B('stone', -4, 0, -3, 8, 12, 6);
		k.B('stone', -6, 11, -4, 12, 2, 8);
		for (const s of [-1, 1]) k.C('stone', s * 2.5, 37, 0, 7, 3, 5, [0, 0, -s * 45]);
		k.B('stone', -4, 40, -3, 8, 8, 6); k.B('stone', -8, 46, -3, 7, 7, 6); k.B('stone', 2, 46, -3, 5, 4, 6);
		k.B('stone', -1, 12, -1, 2, 24, 2);
		k.ivy(5, 40, 3, 5, 20);
	}),
	m_pier: piece(k => { k.B('stone', -5, 0, -5, 10, 12, 11); k.B('stone', -4, 12, -4, 8, 24, 9); k.B('stone', -3, 36, -3, 6, 24, 6); for (const [y, w] of [[11, 12], [35, 10], [59, 8]]) k.C('stone', 0, y, 0, w, 3, w); k.C('stone', 0, 62, 0, 4, 7, 4); }),
});

// m_deck2: the same walkway slab one level up from the ground, for a low bridge over water
PIECES.m_deck2 = piece(k => { k.B('stone', -8, 5, -8, 16, 3, 16); k.B('stone', -8, 2, -6, 3, 3, 12); k.B('stone', 5, 2, -6, 3, 3, 12); });

// the hall's own upper floor: walked at level 6 (y = 40), carried on arches that stand on the terrace (level 3, y = 16)
const bay = (w, foot = 16, faces = [3]) => piece(k => {
	const x0 = -8, x1 = w * 16 - 8, mid = (x0 + x1) / 2, r = (x1 - x0) / 2 - 4, cy = 35 - r;
	for (const z of faces) {
	for (const x of [x0, x1 - 4]) { k.B('stone', x, foot, z, 4, 37 - foot, 5); k.B('stone', x - 1, foot, z - 1, 6, 3, 7); k.B('stone', x - 1, cy - 2, z - 1, 6, 2, 7); }
	const len = Math.round(2 * r * Math.tan(Math.PI / 16)) + 1;
	for (let a = 0; a <= 180; a += 22.5) {
		const t = a * Math.PI / 180, end = a === 0 || a === 180;
		k.C('stone', mid - r * Math.cos(t), cy + r * Math.sin(t) - 2 + (end ? len / 4 : 0), z + 3, end ? Math.ceil(len / 2) : len, 3, 5 + ((a / 22.5) % 2), [0, 0, 90 - a]);
	}
	for (let x = x0 + 4; x < x1 - 4; x += 4) { const dx = Math.min(Math.abs(x - mid), Math.abs(x + 4 - mid)), y = cy + Math.round(Math.sqrt(Math.max(0, r * r - dx * dx))); if (37 > y) k.B('stone', x, y, z + 1, 4, 37 - y, 3); }
	k.B('stone', x0, 35, z, x1 - x0, 2, 6);
	}
});
Object.assign(PIECES, {
	m_floor6: piece(k => { k.B('stone', -8, 37, -8, 16, 3, 16); k.B('stone', -8, 34, -2, 16, 3, 4); }),
	m_bay1: bay(1), m_bay2: bay(2),
	// the break: a jagged shelf and the floor's beams bare in the air
	m_break6: piece(k => {
		k.B('stone', -8, 37, -8, 6, 3, 16); k.B('stone', -2, 37, -8, 3, 3, 10); k.B('stone', 1, 38, -8, 3, 2, 5);
		for (const z of [-4, 4]) k.B('bark', -8, 34, z, 15, 3, 2);
		k.B('plank', 2, 24, -1, 2, 12, 5, [0, 0, 22.5]);
	}),
	m_parapet6: piece(k => { k.B('stone', -8, 40, 5, 16, 3, 3); k.B('stone', -7, 43, 5, 5, 6, 3); k.B('stone', 2, 43, 5, 5, 4, 3); }),
	// the fallen span: from the broken edge down to the terrace
	m_slab_down: piece(k => { k.C('stone', 0, 25, 0, 33, 4, 14, [0, 0, 45]); k.C('bark', 1, 22, 0, 30, 2, 3, [0, 0, 45]); k.B('stone', -14, 16, 2, 7, 5, 6); k.B('stone', -9, 16, -7, 5, 3, 5); }),
});

// the free-standing viaduct: arches from the ground, a face on each side
Object.assign(PIECES, {
	m_via1: bay(1, 0, [3, -8]), m_via2: bay(2, 0, [3, -8]),
	// the lord's hall's gable: three tiles of wall, a great pointed window, a stepped top broken on the right
	m_gable: piece(k => {
		for (const x of [-24, 18]) { k.B('stone', x, 0, -6, 6, 80, 9); k.B('stone', x - 1, 0, -7, 8, 8, 11); k.B('stone', x - 1, 44, -7, 8, 3, 11); }
		k.B('stone', -18, 0, -5, 36, 24, 6); k.B('stone', -14, 22, -6, 28, 3, 8);
		for (const x of [-18, 10]) k.B('stone', x, 24, -5, 8, 42, 6);
		for (const s of [-1, 1]) { k.C('stone', s * 5.5, 66, -2, 14, 4, 6, [0, 0, -s * 45]); k.B('stone', s < 0 ? -10 : 5, 70, -5, 5, 8, 6); }
		k.B('stone', -10, 76, -5, 20, 6, 6); k.B('stone', -18, 66, -5, 8, 16, 6); k.B('stone', 10, 66, -5, 8, 16, 6);
		k.B('stone', -1, 24, -3, 2, 52, 2); k.B('stone', -10, 46, -3, 20, 2, 2);
		k.B('stone', -20, 82, -6, 40, 4, 8);
		k.B('stone', -18, 86, -5, 30, 10, 6); k.B('stone', -12, 96, -5, 16, 10, 6); k.B('stone', -7, 106, -5, 7, 8, 6);
		k.C('stone', -21, 80, -2, 5, 22, 5); k.C('stone', -21, 102, -2, 3, 8, 3); k.C('stone', 21, 80, -2, 5, 10, 5);
		k.ivy(15, 70, 1, 5, 20);
	}),
	// a window bay two storeys high, so the hall's back wall stands over its upper floor
	m_window_tall: piece(k => {
		for (const x of [-8, 4]) k.B('stone', x, 0, -3, 4, x < 0 ? 78 : 68, 6);
		k.B('stone', -4, 0, -3, 8, 12, 6); k.B('stone', -6, 11, -4, 12, 2, 8);
		for (const y of [32, 62]) { for (const s of [-1, 1]) k.C('stone', s * 2.5, y, 0, 7, 3, 5, [0, 0, -s * 45]); k.B('stone', -4, y + 3, -3, 8, 5, 6); }
		k.B('stone', -8, 40, -4, 16, 3, 8); k.B('stone', -8, 70, -3, 12, 4, 6); k.B('stone', -8, 78, -3, 5, 6, 6);
	}),
});

// the broken wall standing along a walk's west edge; zero is the walk's top, the segments run along z
Object.assign(PIECES, {
	m_crest_tall: piece(k => {
		for (const z of [-8, 4]) k.B('stone', -8, 0, z, 4, 24, 4);
		k.B('stone', -8, 0, -4, 4, 8, 8); k.B('stone', -9, 7, -5, 6, 2, 10);
		k.B('stone', -8, 20, -4, 4, 6, 8); k.B('stone', -8, 26, -8, 4, 5, 7); k.B('stone', -8, 26, 1, 4, 2, 4);
	}),
	m_crest_mid: piece(k => { k.B('stone', -8, 0, -8, 4, 15, 6); k.B('stone', -8, 0, -2, 4, 11, 5); k.B('stone', -8, 0, 3, 4, 18, 5); k.B('stone', -8, 15, -8, 4, 4, 3); }),
	m_crest_low: piece(k => { k.B('stone', -8, 0, -8, 4, 7, 5); k.B('stone', -8, 0, -3, 4, 3, 6); k.B('stone', -8, 0, 3, 4, 10, 5); k.B('stone', -3, 0, 2, 3, 2, 3); }),
});

// the keep's corner tower, 3 x 3, its top floor stood on (level 6, y = 40); what is left of the storey above rises
// along the back and the east side, the north-west corner open for the stair
Object.assign(PIECES, {
	m_keeptower: piece(k => {
		k.B('stone', -24, -16, -24, 48, 54, 48); k.B('stone', -24, 38, -24, 48, 2, 48);
		k.B('stone', -26, -2, -26, 52, 6, 52); k.B('stone', -25, 34, -25, 50, 3, 50);
		for (const x of [-25, 19]) k.B('stone', x, -2, 19, 6, 36, 6);
		for (const x of [-10, 8]) k.B('soot', x, 20, 23, 2, 10, 2);
		// north wall, two windows, stepped and broken
		k.B('stone', -8, 40, -24, 5, 40, 5); k.B('stone', 5, 40, -24, 6, 52, 5); k.B('stone', 19, 40, -24, 5, 48, 5);
		for (const [x, w] of [[-3, 8], [11, 8]]) { k.B('stone', x, 40, -24, w, 10, 5); k.B('stone', x, 66, -24, w, x < 0 ? 8 : 14, 5); }
		k.B('stone', 5, 92, -24, 4, 7, 5); k.B('stone', -8, 80, -24, 3, 6, 5);
		// east wall, falling toward the front
		k.B('stone', 19, 40, -19, 5, 46, 10); k.B('stone', 19, 40, -9, 5, 30, 10); k.B('stone', 19, 40, 1, 5, 18, 9); k.B('stone', 19, 40, 10, 5, 8, 6);
		// merlons on the front's east corner
		k.B('stone', 9, 40, 20, 5, 6, 4); k.B('stone', 19, 40, 20, 5, 6, 4);
		k.ivy(12, 70, -19, 5, 20);
	}),
});

const NAMES = Object.keys(PIECES);
// Darker than the paint ramps: at full strength the sun and the watercolor pass take these to near paper.
const TONE = { stone: 0.68, rock: 0.68, strata: 0.74, banner: 0.7, slate: 0.72 };

return async function mapKit(build, { sheet = false, only = NAMES } = {}) {
	if (sheet) {
		const all = [];
		only.forEach((name, i) => {
			const dx = (i % 6) * 112 - 280, dz = Math.floor(i / 6) * 96 - 192;
			for (const [mat, f, t, rot] of PIECES[name]) all.push([mat, [f[0] + dx, f[1], f[2] + dz], [t[0] + dx, t[1], t[2] + dz], rot]);
		});
		return build(['map_sheet'], { map_sheet: { cubes: all, keep: true, tone: TONE } });
	}
	return build(only, Object.fromEntries(only.map(n => [n, { cubes: PIECES[n], dir: 'map', tone: TONE }])));
};
